extends RefCounted
## The recording pilot of tests/race/record_scripts.gd: it presses the actions that take one
## racer through a hand-authored course, so that its presses can be stored as a recorded input
## script (docs/plans/PHASE_01.md section 8, risk P12). It is a test tool, not an AI racer
## (Phase 04): it knows every proxy of the course, reads the state of its racer directly, and
## is never part of a race that a player runs.
##
## Per tick it looks at the next proxy in the lane of its racer. A full blocker (and the
## scheduled one, over its whole reach) is avoided by a lane change, decided
## `LANE_LEAD_SECONDS` before the racer would reach it. A low barricade and a gap are jumped,
## an overhead sign is slid under, or, with the share `dodge_share`, avoided by a lane change
## too. On a free stretch the pilot moves towards `home_lane`, or changes lane, jumps or
## slides for no reason with the shares `wander_share` and `hop_share`. The proxies of
## `ignored` do not exist for it: a recovery scenario runs into them.

const LANE_LEAD_SECONDS: float = 0.67
const JUMP_LEAD_SECONDS: float = 0.30
const SLIDE_LEAD_SECONDS: float = 0.35
## A lane can be entered if no proxy stands in it from `BEHIND_M` behind the racer to this
## many seconds ahead of it, and crossed if none stands in it `CROSS_SECONDS` ahead.
const ENTER_SECONDS: float = 0.9
const CROSS_SECONDS: float = 0.45
const BEHIND_M: float = 1.0
## A jump or slide for no reason needs this many free seconds ahead.
const HOP_FREE_SECONDS: float = 1.6
## The pilot draws once per stretch of this length whether it does something for no reason.
const STYLE_SEGMENT_M: float = 20.0
## Below this speed the leads are computed as if the racer had it.
const MIN_SPEED_MPS: float = 1.0

enum Answer { JUMP, SLIDE, DODGE }

var dodge_share: float = 0.0
var wander_share: float = 0.0
var hop_share: float = 0.0
## The lane that the pilot returns to on a free stretch; -1 for none.
var home_lane: int = -1
var ignored: PackedInt32Array = PackedInt32Array()

var _params: MovementParams = null
## Per proxy: `id`, `lane`, `kind`, and `start`, `end` and `center` along the route.
var _hazards: Array[Dictionary] = []
## The same values in the same order, one typed list per field (task 03-test-time-budget: the
## searches of every tick read these instead of the dictionaries of `_hazards`).
var _ids: PackedInt64Array = PackedInt64Array()
var _lanes: PackedInt32Array = PackedInt32Array()
var _kinds: Array[StringName] = []
var _starts: PackedFloat64Array = PackedFloat64Array()
var _ends: PackedFloat64Array = PackedFloat64Array()
var _centers: PackedFloat64Array = PackedFloat64Array()
## Per place of the typed lists: the largest `_ends` of that place and of every place before it.
## It never falls, so `_first_reaching` finds by a binary search where a scan of the lists may
## start (task 03-segment-templates: the searches of every tick no longer read every proxy that
## lies behind the racer).
var _ends_so_far: PackedFloat64Array = PackedFloat64Array()
var _answers: Dictionary[int, Answer] = {}
var _cleared: Dictionary[int, bool] = {}
var _generator: RandomNumberGenerator = RandomNumberGenerator.new()
var _segment: int = -1


func _init(course: RaceCourse, params: MovementParams, pilot_seed: int) -> void:
	_params = params
	_generator.seed = pilot_seed
	for proxy: CollisionProxy in course.build_proxies():
		_hazards.append({
			"id": proxy.id,
			"lane": params.nearest_lane(0.5 * (proxy.lateral_min + proxy.lateral_max)),
			"kind": proxy.kind_tag(),
			"start": RaceCourse.reach_start(proxy),
			"end": RaceCourse.reach_end(proxy),
			"center": 0.5 * (proxy.s_min + proxy.s_max),
		})
	_hazards.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["start"] != second["start"]:
			return float(first["start"]) < float(second["start"])
		return int(first["id"]) < int(second["id"]))
	for hazard: Dictionary in _hazards:
		_ids.append(int(hazard["id"]))
		_lanes.append(int(hazard["lane"]))
		_kinds.append(hazard["kind"])
		_starts.append(float(hazard["start"]))
		_ends.append(float(hazard["end"]))
		_centers.append(float(hazard["center"]))
		var last: int = _ends_so_far.size() - 1
		_ends_so_far.append(float(hazard["end"]) if last < 0
				else maxf(_ends_so_far[last], float(hazard["end"])))


## Forgets every answer of an earlier run and starts the random stream again: the pilot then
## drives another run on the same course exactly as a new pilot with that seed would.
func restart(pilot_seed: int) -> void:
	_generator.seed = pilot_seed
	_answers.clear()
	_cleared.clear()
	_segment = -1


## The action bits that the pilot presses in the tick that comes, from the state of its racer
## after the tick before.
func decide(motion: MotionState) -> int:
	if motion.recovery_ticks_left > 0 or motion.mode == MotionState.Mode.RECOVERING:
		return 0
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	var lane: int = motion.lane_to
	var half_length: float = 0.5 * _params.racer_length
	var next: int = _next_in_lane(lane, motion.s)
	if next >= 0 and _starts[next] - (motion.s + half_length) <= speed * LANE_LEAD_SECONDS:
		return _answer(next, motion, speed)
	if motion.is_changing_lane() or motion.mode != MotionState.Mode.GROUNDED:
		return 0
	if home_lane >= 0 and lane != home_lane:
		var toward: int = lane + (1 if home_lane > lane else -1)
		return _lane_bits(lane, toward) if _is_free(toward, motion.s, speed * ENTER_SECONDS) else 0
	var segment: int = floori(motion.s / STYLE_SEGMENT_M)
	if segment == _segment:
		return 0
	_segment = segment
	var draw: float = _generator.randf()
	if draw < wander_share:
		var side: int = 1 if _generator.randi_range(0, 1) == 1 else -1
		for candidate: int in [lane + side, lane - side]:
			if _is_free(candidate, motion.s, speed * ENTER_SECONDS):
				return _lane_bits(lane, candidate)
		return 0
	if draw < wander_share + hop_share and _is_free(lane, motion.s, speed * HOP_FREE_SECONDS):
		return InputFrame.JUMP if _generator.randi_range(0, 1) == 1 else InputFrame.SLIDE
	return 0


## What the pilot presses for the proxy that its racer comes up to, the one at `next` in the
## typed lists.
func _answer(next: int, motion: MotionState, speed: float) -> int:
	var id: int = _ids[next]
	var lane: int = motion.lane_to
	var kind: StringName = _kinds[next]
	var target: int = _nearest_free_lane(lane, motion.s, speed)
	if not _answers.has(id):
		var action: Answer = Answer.SLIDE if kind == CollisionProxy.TAG_OVERHEAD else Answer.JUMP
		if kind == CollisionProxy.TAG_BLOCKS:
			action = Answer.DODGE
		elif absi(target - lane) == 1 and _generator.randf() < dodge_share:
			action = Answer.DODGE
		_answers[id] = action
	var answer: Answer = _answers[id]
	if answer == Answer.DODGE:
		if motion.is_changing_lane() or target < 0:
			return 0
		return _lane_bits(lane, target)
	if motion.mode != MotionState.Mode.GROUNDED:
		return 0
	var lead: float = JUMP_LEAD_SECONDS if answer == Answer.JUMP else SLIDE_LEAD_SECONDS
	if _centers[next] - motion.s > speed * lead:
		return 0
	_cleared[id] = true
	return InputFrame.JUMP if answer == Answer.JUMP else InputFrame.SLIDE


## The place in the typed lists of the first proxy of a lane that the racer has not passed and
## that the pilot has not answered yet; -1 if there is none. (Before task 03-test-time-budget
## the dictionary of that proxy, or an empty one; the same proxy, found by the same comparisons.)
## The scan starts at `_first_reaching`: no place before it can be the answer.
func _next_in_lane(lane: int, s: float) -> int:
	var behind: float = s - 0.5 * _params.racer_length
	for index: int in range(_first_reaching(behind), _ids.size()):
		if _lanes[index] == lane and _ends[index] > behind:
			var id: int = _ids[index]
			if not ignored.has(id) and not _cleared.has(id):
				return index
	return -1


## The first place of the typed lists whose proxy, or one before it, ends beyond `behind`: every
## place before it holds a proxy with `_ends <= behind`, which no search of the pilot looks for.
func _first_reaching(behind: float) -> int:
	return _ends_so_far.bsearch(behind, false)


## True if the lane exists and no proxy stands in it from just behind the racer to `ahead`
## metres ahead of it. The scan starts at `_first_reaching` and ends at the first proxy that
## starts at or beyond the front: the lists are in the order of the starts, so no later proxy
## starts before it.
func _is_free(lane: int, s: float, ahead: float) -> bool:
	if not _params.is_lane(lane):
		return false
	var behind: float = s - BEHIND_M
	var front: float = s + ahead
	for index: int in range(_first_reaching(behind), _ids.size()):
		if _starts[index] >= front:
			break
		if (_lanes[index] == lane and _ends[index] > behind
				and not ignored.has(_ids[index])):
			return false
	return true


## The nearest lane that can be entered, with every lane on the way crossable; of two at the
## same distance the one towards the home lane, or one drawn. -1 if there is none.
func _nearest_free_lane(lane: int, s: float, speed: float) -> int:
	var first_side: int = 1 if _generator.randi_range(0, 1) == 1 else -1
	if home_lane >= 0 and home_lane != lane:
		first_side = 1 if home_lane > lane else -1
	for distance: int in range(1, _params.lane_count):
		for side: int in [first_side, -first_side]:
			var candidate: int = lane + side * distance
			if not _is_free(candidate, s, speed * ENTER_SECONDS):
				continue
			var crossable: bool = true
			for between: int in range(1, distance):
				crossable = crossable and _is_free(lane + side * between, s, speed * CROSS_SECONDS)
			if crossable:
				return candidate
	return -1


func _lane_bits(from: int, to: int) -> int:
	return InputFrame.LANE_RIGHT if to > from else InputFrame.LANE_LEFT
