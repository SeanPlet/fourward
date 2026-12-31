extends RefCounted
## The judge of rules C1 to C5 and C7 of docs/plans/PHASE_03.md section 4.2 and the independent
## observer of rule C6 (task 03-traversal-validation), for any course with or without branches.
## Used by tests/track_generation/test_checkpoint_guards.gd (placed windows and a small seeded
## sample) and by the tool tests/track_generation/traversal_guards.gd (whole seeded races).
## Bound by path: `preload("res://tests/track_generation/gate_judge.gd")`.
##
## The judge knows the course only as numbers of its data: the gates (route 0: every checkpoint,
## then the finish gate; a branch: `gate_stages` and `gate_s`), the connectors (from route and
## point, to route and point), the anchors and the lengths of the routes. From them it computes on
## its own the stage in which a racer enters each branch, the stage of every position and the
## mapped progress of every position: on route 0 the position, on a branch linear between its own
## knots (0 m, the progress of its fork point), (each gate, the position of that gate on route 0),
## (its length, the progress of the point that its merge or drop joins). It never asks
## `RouteGraph`, `RouteNetwork`, `RaceProgressTracker` or the race for a stage or a progress.
##
## After every tick (`observe`) it reads, of every racer, the route, the position, the stage, the
## checkpoints, the finish, the mapped progress, the paid keys and whether it grinds, and checks:
## - C1, C5: its observer advances the stage of a racer only when the movement of the tick along
##   the route that the racer is on goes from before the gate of its stage on that route to the
##   gate or beyond (on a tick that changes the route: the old route up to the connector point,
##   then the new route from the connector end); the gate of the last stage finishes the racer.
##   The stage, the checkpoints, the entry tick of the stage and the finish of the race are the
##   observer's in every tick, and a finished racer has passed every checkpoint.
## - C2: a racer changes its route only through a connector of the data, from before its point to
##   its end or beyond, the two ends of that connector lie in one stage, and no tick moves a racer
##   along its route by more than the speed cap allows.
## - C3: the paid keys of a racer only grow, none is paid twice; a gate crossed on a rail counts
##   like one crossed on foot (counted in `counts["grind_gates"]`).
## - C4: a fall puts the racer on an anchor of the data, on its route, that a racer of its stage
##   may use, at or behind its progress; neither a hit nor a fall changes the stage, the
##   checkpoints or the paid keys.
## - C7: the mapped progress of the race is the judge's; along a route it never falls and rises by
##   at most the steepest piece times the movement; across a route change it is continuous (the
##   two ends of the connector have one progress), so it rises by the progress of the movement
##   before and after the point; the ranking is the order of TD-005 by the judge's stages, entry
##   ticks, finishes and progress.

## A numerical tolerance in metres or in shares, not an acceptance tolerance.
const TOLERANCE: float = 0.000000001
const NO_GATE: float = INF
const SLOTS: int = RaceState.MAX_RACERS
## Violations kept as text; every one is counted in `violation_count`.
const KEPT: int = 24

## Why the judge could not read the course (a branch without its fork or exit); empty if none.
var problems: PackedStringArray = PackedStringArray()
## Every violation, by its rule: "C1: tick 12, slot 0: ...".
var violations: PackedStringArray = PackedStringArray()
var violation_count: int = 0
## Tallies of what the windows and races did: "ticks", "gate <route> <stage>", "change <index>",
## "falls", "hits", "grind_gates", "grind_ticks", "finishes", "merge_ties", "rankings".
var counts: Dictionary[String, int] = {}

var _course: RaceCourse = null
var _route_count: int = 1
var _stage_count: int = 1
var _course_gates: PackedFloat64Array = PackedFloat64Array()
## Per route, per stage: the position of the gate that ends the stage on that route, or NO_GATE.
var _gates: Array[PackedFloat64Array] = []
var _entry_stages: PackedInt32Array = PackedInt32Array()
var _knot_s: Array[PackedFloat64Array] = []
var _knot_p: Array[PackedFloat64Array] = []
var _max_slope: float = 1.0
var _max_step: float = 0.0
## The connectors as numbers: their kind (`RouteConnector.Kind`), from route and point, to route
## and end.
var _kinds: PackedInt32Array = PackedInt32Array()
var _from_route: PackedInt32Array = PackedInt32Array()
var _from_s: PackedFloat64Array = PackedFloat64Array()
var _to_route: PackedInt32Array = PackedInt32Array()
var _to_s: PackedFloat64Array = PackedFloat64Array()
## The observer, per slot.
var _stage: PackedInt32Array = PackedInt32Array()
var _finished: PackedByteArray = PackedByteArray()
var _entry_tick: PackedInt64Array = PackedInt64Array()
var _finish_tick: PackedInt64Array = PackedInt64Array()
var _finish_fraction: PackedFloat64Array = PackedFloat64Array()
var _progress: PackedFloat64Array = PackedFloat64Array()
var _watched: PackedByteArray = PackedByteArray()


## A judge of `course` for a race with the movement `params` (the speed cap and the tick).
func _init(course: RaceCourse, params: MovementParams) -> void:
	_course = course
	_course_gates = course.checkpoints.duplicate()
	_course_gates.append(course.finish_s)
	_stage_count = _course_gates.size()
	_route_count = 1 + course.routes.size()
	_max_step = params.speed_cap * params.tick_seconds
	for connector: RouteConnector in course.connectors:
		_kinds.append(connector.kind)
		_from_route.append(connector.from_route)
		_from_s.append(connector.from_s)
		_to_route.append(connector.to_route)
		_to_s.append(connector.to_s)
	_read_routes()
	_stage.resize(SLOTS)
	_finished.resize(SLOTS)
	_entry_tick.resize(SLOTS)
	_finish_tick.resize(SLOTS)
	_finish_fraction.resize(SLOTS)
	_progress.resize(SLOTS)
	_watched.resize(SLOTS)


## The gates, entry stages and knots of every route, in the order of the routes: a fork leads
## from a route listed before the branch, so its stage and progress are known when it is read.
func _read_routes() -> void:
	var main_gates: PackedFloat64Array = _course_gates.duplicate()
	_gates.append(main_gates)
	_entry_stages.append(0)
	_knot_s.append(PackedFloat64Array([0.0, 1.0]))
	_knot_p.append(PackedFloat64Array([0.0, 1.0]))
	for index: int in _course.routes.size():
		var route_id: int = index + 1
		var route: CourseRoute = _course.routes[index]
		var gates: PackedFloat64Array = PackedFloat64Array()
		gates.resize(_stage_count)
		gates.fill(NO_GATE)
		for gate: int in mini(route.gate_stages.size(), route.gate_s.size()):
			if route.gate_stages[gate] >= 0 and route.gate_stages[gate] < _stage_count:
				gates[route.gate_stages[gate]] = route.gate_s[gate]
		_gates.append(gates)
		var fork: int = -1
		var exit: int = -1
		for connector: int in _from_route.size():
			var is_fork: bool = _kinds[connector] == RouteConnector.Kind.FORK
			if is_fork and _to_route[connector] == route_id:
				fork = connector
			elif not is_fork and _from_route[connector] == route_id:
				exit = connector
		if fork < 0 or exit < 0:
			problems.append("route %d has no fork into it or no exit out of it" % route_id)
			_entry_stages.append(0)
			_knot_s.append(PackedFloat64Array([0.0, route.length_m]))
			_knot_p.append(PackedFloat64Array([0.0, route.length_m]))
			continue
		_entry_stages.append(stage_at(_from_route[fork], _from_s[fork]))
		var knots_s: PackedFloat64Array = PackedFloat64Array([0.0])
		var knots_p: PackedFloat64Array = PackedFloat64Array([progress_of(_from_route[fork],
				_from_s[fork])])
		for stage: int in _stage_count:
			if gates[stage] != NO_GATE:
				knots_s.append(gates[stage])
				knots_p.append(_course_gates[stage])
		knots_s.append(route.length_m)
		knots_p.append(progress_of(_to_route[exit], _to_s[exit]) if _to_route[exit] < route_id
				else route.length_m)
		_knot_s.append(knots_s)
		_knot_p.append(knots_p)
		for knot: int in range(1, knots_s.size()):
			var along: float = knots_s[knot] - knots_s[knot - 1]
			if along > 0.0:
				_max_slope = maxf(_max_slope, (knots_p[knot] - knots_p[knot - 1]) / along)


## The stage of a position on a route: the stage in which a racer enters the route, and one more
## for every gate of the route at or before the position.
func stage_at(route: int, s: float) -> int:
	var stage: int = _entry_stages[route]
	for gate: float in _gates[route]:
		if gate != NO_GATE and gate <= s:
			stage += 1
	return stage


## The mapped progress of a position by the judge's knots, in metres of route 0.
func progress_of(route: int, s: float) -> float:
	if route == 0:
		return s
	var knots_s: PackedFloat64Array = _knot_s[route]
	var knots_p: PackedFloat64Array = _knot_p[route]
	if s <= knots_s[0]:
		return knots_p[0]
	for knot: int in range(1, knots_s.size()):
		if s < knots_s[knot]:
			var share: float = (s - knots_s[knot - 1]) / (knots_s[knot] - knots_s[knot - 1])
			return knots_p[knot - 1] + (knots_p[knot] - knots_p[knot - 1]) * share
	return knots_p[knots_p.size() - 1]


func get_course() -> RaceCourse:
	return _course


## The position of the gate of `stage` on `route`, or NO_GATE.
func gate_on(route: int, stage: int) -> float:
	return _gates[route][stage]


func route_count() -> int:
	return _route_count


func stage_count() -> int:
	return _stage_count


## The gate of `stage` on route 0.
func course_gate(stage: int) -> float:
	return _course_gates[stage]


## True if a racer of `stage` may be placed at `anchor` (the judge's reading of TD-005 and C4): an
## anchor of route 0 or of a branch with the gate of the stage, not beyond that gate; on a branch
## without it, an anchor whose progress does not lie beyond the gate on route 0.
func anchor_usable(anchor: RecoveryAnchor, stage: int) -> bool:
	var route: int = anchor.route_id
	if route < 0 or route >= _route_count:
		return false
	var gate: float = _gates[route][stage]
	if gate != NO_GATE:
		return anchor.s <= gate
	return progress_of(route, anchor.s) <= _course_gates[stage]


## Takes the racers of `state` as they are placed: the observer starts from their stages, entry
## ticks and positions. Call before the first `observe` of a window or a race.
func start(state: RaceState) -> void:
	_watched.fill(0)
	for racer: RacerState in state.racers:
		var slot: int = racer.slot
		_watched[slot] = 1
		_stage[slot] = racer.stage_index
		_finished[slot] = 1 if racer.finished else 0
		_entry_tick[slot] = racer.stage_entry_tick
		_finish_tick[slot] = racer.finish_tick
		_finish_fraction[slot] = racer.finish_fraction
		_progress[slot] = progress_of(racer.motion.route_id, racer.motion.s)


## Judges the tick `tick` that took the race from `before` to `after` with the events `events`.
func observe(tick: int, before: RaceState, after: RaceState, events: Array[RaceEvent]) -> void:
	_count("ticks")
	var fell: PackedByteArray = PackedByteArray()
	var hit: PackedByteArray = PackedByteArray()
	fell.resize(SLOTS)
	hit.resize(SLOTS)
	for event: RaceEvent in events:
		if event.actor_slot < 0 or event.actor_slot >= SLOTS:
			continue
		if event.type == RaceEvents.FELL:
			fell[event.actor_slot] = 1
		elif event.type == RaceEvents.HIT:
			hit[event.actor_slot] = 1
	var changed: PackedInt32Array = PackedInt32Array()
	for index: int in after.racers.size():
		var was: RacerState = before.racers[index]
		var now: RacerState = after.racers[index]
		if _watched[now.slot] == 0 or _finished[now.slot] != 0:
			continue
		if now.motion.route_id != was.motion.route_id:
			changed.append(index)
		_judge(tick, was, now, fell[now.slot] != 0, hit[now.slot] != 0)
	_count_merge_ties(before, after, changed)
	_judge_ranking(tick, after)


## The judge of one racer in one tick.
func _judge(tick: int, was: RacerState, now: RacerState, fell: bool, hit: bool) -> void:
	var slot: int = now.slot
	var route: int = now.motion.route_id
	var progress_before: float = _progress[slot]
	var progress: float = progress_of(route, now.motion.s)
	_progress[slot] = progress
	if absf(now.mapped_progress - progress) > TOLERANCE * maxf(1.0, absf(progress)):
		_violate("C7", tick, slot, "mapped progress %s, by the gates %s"
				% [now.mapped_progress, progress])
	if was.grind.is_grinding() or now.grind.is_grinding():
		_count("grind_ticks")
	if fell:
		_judge_fall(tick, was, now, progress_before, progress)
	elif route != was.motion.route_id:
		_judge_change(tick, was, now, progress_before, progress)
	else:
		var moved: float = now.motion.s - was.motion.s
		var gained: float = progress - progress_before
		if moved < -TOLERANCE or gained < -TOLERANCE or gained > _max_slope * moved + TOLERANCE:
			_violate("C7", tick, slot, "%s m along route %d, progress %s m" % [moved, route,
					gained])
		if moved > _max_step + TOLERANCE:
			_violate("C2", tick, slot, "%s m along route %d in one tick, more than %s m"
					% [moved, route, _max_step])
		_observe(tick, slot, route, was.motion.s, now.motion.s, now)
	if hit:
		_count("hits")
		if route != was.motion.route_id:
			_violate("C4", tick, slot, "a hit moved the racer from route %d to route %d"
					% [was.motion.route_id, route])
	if (fell or hit) and (now.stage_index != was.stage_index
			or now.checkpoints_passed != was.checkpoints_passed):
		_violate("C4", tick, slot, "a crash changed stage %d to %d" % [was.stage_index,
				now.stage_index])
	_judge_keys(tick, was, now)
	var finished: bool = _finished[slot] != 0
	if now.stage_index != _stage[slot] or now.finished != finished:
		_violate("C1", tick, slot, "stage %d, finished %s; by the gates stage %d, finished %s"
				% [now.stage_index, now.finished, _stage[slot], finished])
	elif not finished and (now.checkpoints_passed != _stage[slot]
			or now.stage_entry_tick != _entry_tick[slot]):
		_violate("C1", tick, slot, "checkpoints %d, entry tick %d; by the gates %d and %d"
				% [now.checkpoints_passed, now.stage_entry_tick, _stage[slot], _entry_tick[slot]])
	elif finished and (now.checkpoints_passed != _stage_count - 1
			or now.finish_tick != _finish_tick[slot]):
		_violate("C5", tick, slot, "finished in tick %d with %d checkpoints; by the gates in %d"
				% [now.finish_tick, now.checkpoints_passed, _finish_tick[slot]])


## The observer of C1 and C5 on one route: the movement from `s0` to `s1` along `route` crosses
## the gate of the stage of the racer, then perhaps the next one.
func _observe(tick: int, slot: int, route: int, s0: float, s1: float, now: RacerState) -> void:
	while _finished[slot] == 0:
		var stage: int = _stage[slot]
		var gate: float = _gates[route][stage]
		if not (s0 < gate and s1 >= gate):
			return
		_count("gate %d %d" % [route, stage])
		if now.grind.is_grinding():
			_count("grind_gates")
		if stage == _stage_count - 1:
			_finished[slot] = 1
			_finish_tick[slot] = tick
			_finish_fraction[slot] = (gate - s0) / (s1 - s0)
			_count("finishes")
		else:
			_stage[slot] = stage + 1
			_entry_tick[slot] = tick


## C4: a fall puts the racer at rest on an anchor of the data on its route that its stage may use,
## at or behind its progress.
func _judge_fall(tick: int, was: RacerState, now: RacerState, progress_before: float,
		progress: float) -> void:
	_count("falls")
	var slot: int = now.slot
	var route: int = now.motion.route_id
	var found: RecoveryAnchor = null
	for anchor: RecoveryAnchor in _course.anchors:
		if (anchor != null and anchor.route_id == route and anchor.s == now.motion.s
				and anchor.lane == now.motion.lane_to):
			found = anchor
	if found == null:
		_violate("C4", tick, slot, "a fall put the racer at %s m of route %d in lane %d, on no"
				% [now.motion.s, route, now.motion.lane_to] + " anchor of the data")
	elif not anchor_usable(found, was.stage_index):
		_violate("C4", tick, slot, "the anchor at %s m of route %d is not for stage %d"
				% [found.s, route, was.stage_index])
	if route != was.motion.route_id:
		_violate("C4", tick, slot, "a fall moved the racer from route %d to route %d"
				% [was.motion.route_id, route])
	if progress > progress_before + TOLERANCE:
		_violate("C4", tick, slot, "a fall put the racer ahead: progress %s after %s"
				% [progress, progress_before])


## C2 and C7 across a route change: a connector of the data, from before its point to its end or
## beyond, both ends in one stage, the progress continuous; the gates on both sides observed.
func _judge_change(tick: int, was: RacerState, now: RacerState, progress_before: float,
		progress: float) -> void:
	var slot: int = now.slot
	var from_route: int = was.motion.route_id
	var route: int = now.motion.route_id
	var connector: int = -1
	for index: int in _from_route.size():
		if _from_route[index] == from_route and _to_route[index] == route:
			connector = index
	if connector < 0:
		_violate("C2", tick, slot, "from route %d to route %d without a connector"
				% [from_route, route])
		return
	_count("change %d" % connector)
	var before_point: float = _from_s[connector] - was.motion.s
	var beyond_point: float = now.motion.s - _to_s[connector]
	if before_point < -TOLERANCE or beyond_point < -TOLERANCE:
		_violate("C2", tick, slot, "connector %d taken from %s m before its point to %s m beyond"
				% [connector, before_point, beyond_point] + " its end")
	if before_point + beyond_point > _max_step + TOLERANCE:
		_violate("C2", tick, slot, "connector %d: %s m in one tick, more than %s m"
				% [connector, before_point + beyond_point, _max_step])
	if stage_at(from_route, _from_s[connector]) != stage_at(route, _to_s[connector]):
		_violate("C2", tick, slot, "connector %d joins stage %d to stage %d" % [connector,
				stage_at(from_route, _from_s[connector]), stage_at(route, _to_s[connector])])
	var at_point: float = progress_of(from_route, _from_s[connector])
	var at_end: float = progress_of(route, _to_s[connector])
	var of_movement: float = (at_point - progress_before) + (progress - at_end)
	if (absf(at_point - at_end) > TOLERANCE * maxf(1.0, absf(at_end))
			or progress - progress_before < -TOLERANCE
			or absf((progress - progress_before) - of_movement) > TOLERANCE * maxf(1.0, progress)):
		_violate("C7", tick, slot, "connector %d: progress %s at its point, %s at its end, %s m"
				% [connector, at_point, at_end, progress - progress_before] + " gained")
	_observe(tick, slot, from_route, was.motion.s, _from_s[connector], now)
	_observe(tick, slot, route, _to_s[connector], now.motion.s, now)


## C3: the paid keys of the tick before are the first keys of this tick, and none is paid twice.
func _judge_keys(tick: int, was: RacerState, now: RacerState) -> void:
	var before: PackedInt64Array = was.flow.ledger_keys
	var after: PackedInt64Array = now.flow.ledger_keys
	if after.size() < before.size() or after.slice(0, before.size()) != before:
		_violate("C3", tick, now.slot, "the paid keys went from %d to %d, or one was replaced"
				% [before.size(), after.size()])
		return
	for index: int in range(before.size(), after.size()):
		if after.find(after[index]) != index:
			_violate("C3", tick, now.slot, "the key %d is paid twice" % after[index])


## Two racers that change their route in one tick on to the same route: a merge of two routes in
## one tick (C7), counted.
func _count_merge_ties(before: RaceState, after: RaceState, changed: PackedInt32Array) -> void:
	for first: int in changed:
		for index: int in after.racers.size():
			if index == first:
				continue
			var other_was: RacerState = before.racers[index]
			var other: RacerState = after.racers[index]
			var target: int = after.racers[first].motion.route_id
			if (other.motion.route_id == target and other_was.motion.route_id == target
					and not changed.has(index)):
				for connector: int in _from_route.size():
					if (_from_route[connector] == before.racers[first].motion.route_id
							and _to_route[connector] == target
							and other_was.motion.s < _to_s[connector]
							and other.motion.s >= _to_s[connector]):
						_count("merge_ties")


## C7: the ranking of the race is the order of TD-005 by the judge's numbers; where two racers
## are nearer than the tolerance, either order is accepted.
func _judge_ranking(tick: int, after: RaceState) -> void:
	_count("rankings")
	var ranking: PackedInt32Array = after.ranking
	for place: int in range(1, ranking.size()):
		var ahead: int = ranking[place - 1]
		var behind: int = ranking[place]
		if _watched[ahead] == 0 or _watched[behind] == 0:
			continue
		if _ranks_before(behind, ahead):
			_violate("C7", tick, behind, "ranked behind slot %d: ranking %s" % [ahead, ranking])


## True if slot `first` ranks before slot `second` by the judge's numbers beyond the tolerance.
func _ranks_before(first: int, second: int) -> bool:
	var first_done: bool = _finished[first] != 0
	if first_done != (_finished[second] != 0):
		return first_done
	if first_done:
		if _finish_tick[first] != _finish_tick[second]:
			return _finish_tick[first] < _finish_tick[second]
		if absf(_finish_fraction[first] - _finish_fraction[second]) > TOLERANCE:
			return _finish_fraction[first] < _finish_fraction[second]
		if _finish_fraction[first] != _finish_fraction[second]:
			return false
		return first < second
	if _stage[first] != _stage[second]:
		return _stage[first] > _stage[second]
	var first_share: float = _share(first)
	var second_share: float = _share(second)
	if absf(first_share - second_share) > TOLERANCE:
		return first_share > second_share
	if first_share != second_share:
		return false
	if _entry_tick[first] != _entry_tick[second]:
		return _entry_tick[first] < _entry_tick[second]
	return first < second


## The share of its stage that lies behind a racer, 0 to 1, on the scale of route 0.
func _share(slot: int) -> float:
	var stage: int = _stage[slot]
	var from: float = 0.0 if stage == 0 else _course_gates[stage - 1]
	return clampf((_progress[slot] - from) / (_course_gates[stage] - from), 0.0, 1.0)


## The observer's stage and finish of a slot (for the tool and the suites).
func observed_stage(slot: int) -> int:
	return _stage[slot]


func observed_finished(slot: int) -> bool:
	return _finished[slot] != 0


func _count(key: String) -> void:
	counts[key] = counts.get(key, 0) + 1


func _violate(rule: String, tick: int, slot: int, text: String) -> void:
	violation_count += 1
	if violations.size() < KEPT:
		violations.append("%s: tick %d, slot %d: %s" % [rule, tick, slot, text])
