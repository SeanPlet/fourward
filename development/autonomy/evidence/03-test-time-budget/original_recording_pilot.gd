extends RefCounted
## Evidence of task 03-test-time-budget (not a suite, not used by any test): the decision code of
## tests/race/recording_pilot.gd as it stands at HEAD 1706b89 (`git show HEAD:tests/race/
## recording_pilot.gd`), its comments shortened. pilot_probe.gd drives runs with the written-out
## pilot and asks this one in every tick: equal answers show that the change left every decision.

const LANE_LEAD_SECONDS: float = 0.67
const JUMP_LEAD_SECONDS: float = 0.30
const SLIDE_LEAD_SECONDS: float = 0.35
const ENTER_SECONDS: float = 0.9
const CROSS_SECONDS: float = 0.45
const BEHIND_M: float = 1.0
const HOP_FREE_SECONDS: float = 1.6
const STYLE_SEGMENT_M: float = 20.0
const MIN_SPEED_MPS: float = 1.0

enum Answer { JUMP, SLIDE, DODGE }

var dodge_share: float = 0.0
var wander_share: float = 0.0
var hop_share: float = 0.0
var home_lane: int = -1
var ignored: PackedInt32Array = PackedInt32Array()

var _params: MovementParams = null
var _hazards: Array[Dictionary] = []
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


func restart(pilot_seed: int) -> void:
	_generator.seed = pilot_seed
	_answers.clear()
	_cleared.clear()
	_segment = -1


func decide(motion: MotionState) -> int:
	if motion.recovery_ticks_left > 0 or motion.mode == MotionState.Mode.RECOVERING:
		return 0
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	var lane: int = motion.lane_to
	var half_length: float = 0.5 * _params.racer_length
	var next: Dictionary = _next_in_lane(lane, motion.s)
	if (not next.is_empty()
			and float(next["start"]) - (motion.s + half_length) <= speed * LANE_LEAD_SECONDS):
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


func _answer(next: Dictionary, motion: MotionState, speed: float) -> int:
	var id: int = next["id"]
	var lane: int = motion.lane_to
	var kind: StringName = next["kind"]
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
	if float(next["center"]) - motion.s > speed * lead:
		return 0
	_cleared[id] = true
	return InputFrame.JUMP if answer == Answer.JUMP else InputFrame.SLIDE


func _next_in_lane(lane: int, s: float) -> Dictionary:
	for hazard: Dictionary in _hazards:
		var id: int = hazard["id"]
		if (int(hazard["lane"]) == lane and float(hazard["end"]) > s - 0.5 * _params.racer_length
				and not ignored.has(id) and not _cleared.has(id)):
			return hazard
	return {}


func _is_free(lane: int, s: float, ahead: float) -> bool:
	if not _params.is_lane(lane):
		return false
	for hazard: Dictionary in _hazards:
		if (int(hazard["lane"]) == lane and not ignored.has(int(hazard["id"]))
				and float(hazard["end"]) > s - BEHIND_M and float(hazard["start"]) < s + ahead):
			return false
	return true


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
