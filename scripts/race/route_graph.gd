class_name RouteGraph
extends RefCounted
## The route graph of a course (docs/plans/PHASE_03.md section 4.5; docs/TECHNICAL_PLAN.md TD-057):
## its routes, the connectors between them, the gates of every route and the mapped progress that
## gives positions on different routes one scale. Built once from a `RaceCourse`; nothing writes
## to it afterwards. `problems()` names every defect; the other functions are for a course without
## problems.
##
## Mapped progress is metres of the main route: on route 0 it is the position itself. On a branch
## it is piecewise linear between its progress anchors, the knots (0 m, progress of its fork),
## (position of each of its gates, position of that gate on route 0) and (its length, progress of
## the point that its merge or drop joins), so it rises along every route and has the same value
## on both sides of every fork and merge. A branch is active at a gate whose progress lies between
## the progress of its two ends, and it must have a position for exactly those gates. The stage of
## a position is the stage in which a racer enters its route plus the gates of the route at or
## before the position; a connector must join two positions of the same stage.

## Metres that connector ends, gates, proxies, anchors and skill spans keep from each other along
## a route, so that no tick that changes the route also crosses a gate or meets a proxy.
const CONNECTOR_CLEARANCE_M: float = 1.0
## Heights of two surfaces that differ by less than this are equal (a numerical tolerance).
const ELEVATION_TOLERANCE_M: float = 0.000000001
## The lanes of a branch (plan section 4.5).
const MIN_BRANCH_LANES: int = 2
const MAX_BRANCH_LANES: int = 5
## The position of a gate on a route that does not have it.
const NO_GATE: float = INF

var _course: RaceCourse = null
var _problems: PackedStringArray = PackedStringArray()
var _route_count: int = 1
var _lanes: PackedInt32Array = PackedInt32Array()
var _lengths: PackedFloat64Array = PackedFloat64Array()
## The positions on route 0 of the gates: every checkpoint, then the finish gate.
var _course_gates: PackedFloat64Array = PackedFloat64Array()
## Per route: the fork into it and the merge or drop out of it (indices of the connectors), -1.
var _entries: PackedInt32Array = PackedInt32Array()
var _exits: PackedInt32Array = PackedInt32Array()
var _entry_stages: PackedInt32Array = PackedInt32Array()
## Per route, per stage: the position of the gate that ends the stage, or `NO_GATE`.
var _gates: Array[PackedFloat64Array] = []
## Per route: the knots of its mapped progress.
var _knot_s: Array[PackedFloat64Array] = []
var _knot_p: Array[PackedFloat64Array] = []


func _init(course: RaceCourse) -> void:
	_course = course
	_course_gates = course.checkpoints.duplicate()
	_course_gates.append(course.finish_s)
	_route_count = course.routes.size() + 1
	for route: int in _route_count:
		_lanes.append(course.lane_count if route == 0 else _branch_lanes(route))
		_lengths.append(course.route_length_m if route == 0 else _branch_length(route))
		_entries.append(-1)
		_exits.append(-1)
		_entry_stages.append(0)
		var none: PackedFloat64Array = PackedFloat64Array()
		none.resize(_course_gates.size())
		none.fill(NO_GATE)
		_gates.append(_course_gates.duplicate() if route == 0 else none)
		_knot_s.append(PackedFloat64Array())
		_knot_p.append(PackedFloat64Array())
	_problems.append_array(_route_problems())
	if not _problems.is_empty():
		return
	_problems.append_array(_connector_problems())
	if not _problems.is_empty():
		return
	_problems.append_array(_elevation_problems())
	_problems.append_array(_overlap_problems())
	_problems.append_array(_stage_problems())


## Reasons why the routes and connectors of the course cannot be raced. Empty when they can.
func problems() -> PackedStringArray:
	return _problems.duplicate()


func route_count() -> int:
	return _route_count


func lane_count(route_id: int) -> int:
	return _lanes[route_id] if route_id >= 0 and route_id < _route_count else 0


## The length of a route: of route 0 the length of the course surface.
func length(route_id: int) -> float:
	return _lengths[route_id] if route_id >= 0 and route_id < _route_count else 0.0


func stage_count() -> int:
	return _course_gates.size()


## Per stage, the position on the route of the gate that ends it, or `NO_GATE`.
func gates_of(route_id: int) -> PackedFloat64Array:
	return _gates[route_id]


func gate_on(route_id: int, stage: int) -> float:
	return _gates[route_id][stage]


## The stage in which a racer enters the route: 0 for route 0.
func entry_stage(route_id: int) -> int:
	return _entry_stages[route_id]


## The stage of a position on a route by the gates of that route (see the class description).
func stage_at(route_id: int, s: float) -> int:
	var stage: int = _entry_stages[route_id]
	for gate: float in _gates[route_id]:
		if gate != NO_GATE and gate <= s:
			stage += 1
	return stage


## The mapped progress of a position, in metres of the main route.
func mapped_progress(route_id: int, s: float) -> float:
	if route_id <= 0 or route_id >= _route_count:
		return s
	return CourseRoute.profile_at(_knot_s[route_id], _knot_p[route_id], s)


## The knots of the mapped progress of a route (copies): positions, and their progress.
func progress_knots_s(route_id: int) -> PackedFloat64Array:
	return _knot_s[route_id].duplicate()


func progress_knots_p(route_id: int) -> PackedFloat64Array:
	return _knot_p[route_id].duplicate()


## The height of the surface of a route at `s` (its elevation profile).
func elevation(route_id: int, s: float) -> float:
	if route_id == 0:
		return CourseRoute.profile_at(_course.elevation_s, _course.elevation_m, s)
	var route: CourseRoute = _course.routes[route_id - 1]
	return CourseRoute.profile_at(route.elevation_s, route.elevation_m, s)


## True if a racer of `stage` may be placed at the anchor (TD-005): an anchor of route 0, or of a
## branch with the gate of the stage, that does not lie beyond that gate; on a branch without it,
## an anchor whose mapped progress does not lie beyond the gate on route 0.
func anchor_usable(anchor: RecoveryAnchor, stage: int) -> bool:
	var route: int = anchor.route_id
	if route == 0:
		return anchor.s <= _course_gates[stage]
	if route < 0 or route >= _route_count:
		return false
	var gate: float = _gates[route][stage]
	if gate != NO_GATE:
		return anchor.s <= gate
	return mapped_progress(route, anchor.s) <= _course_gates[stage]


## The network that the movement reads: the lanes of every route and the connectors with the
## heights of their drops.
func build_network() -> RouteNetwork:
	var heights: PackedFloat64Array = PackedFloat64Array()
	for connector: RouteConnector in _course.connectors:
		heights.append(_drop_height(connector) if connector.kind == RouteConnector.Kind.DROP
				else 0.0)
	return RouteNetwork.new(_lanes, _course.lane_width_m, _course.connectors, heights)


## Where the connectors meet a route: the positions of their ends on it, with their indices.
func connector_ends(route_id: int) -> Dictionary[int, float]:
	var ends: Dictionary[int, float] = {}
	for index: int in _course.connectors.size():
		var connector: RouteConnector = _course.connectors[index]
		if connector.from_route == route_id:
			ends[index] = connector.from_s
		elif connector.to_route == route_id:
			ends[index] = connector.to_s
	return ends


## Reasons why a stretch from `from_s` to `to_s` of a route (a proxy, a ramp, a skill span) comes
## nearer than `CONNECTOR_CLEARANCE_M` to the end of a connector; `what` names the stretch.
func clearance_problems(route_id: int, from_s: float, to_s: float,
		what: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var ends: Dictionary[int, float] = connector_ends(route_id)
	for index: int in ends:
		if (to_s > ends[index] - CONNECTOR_CLEARANCE_M
				and from_s < ends[index] + CONNECTOR_CLEARANCE_M):
			found.append("%s lies less than %s m from connector %d"
					% [what, CONNECTOR_CLEARANCE_M, index])
	return found


func _branch_lanes(route_id: int) -> int:
	var route: CourseRoute = _course.routes[route_id - 1]
	return route.lane_count if route != null else 0


func _branch_length(route_id: int) -> float:
	var route: CourseRoute = _course.routes[route_id - 1]
	return route.length_m if route != null else 0.0


func _route_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	found.append_array(profile_problems(0, _course.elevation_s, _course.elevation_m))
	for route_id: int in range(1, _route_count):
		var route: CourseRoute = _course.routes[route_id - 1]
		if route == null:
			found.append("route %d is missing" % route_id)
			continue
		if not is_finite(route.length_m) or route.length_m < 2.0 * CONNECTOR_CLEARANCE_M:
			found.append("route %d must be at least %s m long"
					% [route_id, 2.0 * CONNECTOR_CLEARANCE_M])
		if route.lane_count < MIN_BRANCH_LANES or route.lane_count > MAX_BRANCH_LANES:
			found.append("route %d must have %d to %d lanes"
					% [route_id, MIN_BRANCH_LANES, MAX_BRANCH_LANES])
		if route.gate_stages.size() != route.gate_s.size():
			found.append("route %d needs one position for each gate it names" % route_id)
		for value: float in route.gate_s:
			if not is_finite(value):
				found.append("every gate of route %d must be a finite number" % route_id)
		found.append_array(profile_problems(route_id, route.elevation_s, route.elevation_m))
	return found


## Reasons why the elevation profile of a route is not a profile: one height per knot, finite
## numbers, knots in order, and no step (two knots at one position with different heights).
static func profile_problems(route_id: int, knots_s: PackedFloat64Array,
		knots_m: PackedFloat64Array) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if knots_s.size() != knots_m.size():
		found.append("the elevation profile of route %d needs one height per knot" % route_id)
		return found
	for index: int in knots_s.size():
		if not is_finite(knots_s[index]) or not is_finite(knots_m[index]):
			found.append("the elevation profile of route %d must hold finite numbers" % route_id)
			return found
		if index == 0:
			continue
		if knots_s[index] < knots_s[index - 1]:
			found.append("the elevation knots of route %d must be in order" % route_id)
		elif (knots_s[index] == knots_s[index - 1]
				and absf(knots_m[index] - knots_m[index - 1]) > ELEVATION_TOLERANCE_M):
			found.append("route %d has an elevation step without a connector at %s m"
					% [route_id, knots_s[index]])
	return found


func _connector_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in _course.connectors.size():
		var connector: RouteConnector = _course.connectors[index]
		if connector == null:
			found.append("connector %d is missing" % index)
			continue
		var from: int = connector.from_route
		var to: int = connector.to_route
		if (from < 0 or from >= _route_count or to < 0 or to >= _route_count or from == to
				or not is_finite(connector.from_s) or not is_finite(connector.to_s)):
			found.append("connector %d must join two routes of the course at finite positions"
					% index)
			continue
		for problem: String in connector.lane_map_problems(_lanes[from], _lanes[to]):
			found.append("connector %d: %s" % [index, problem])
		if connector.kind == RouteConnector.Kind.FORK:
			if to <= from:
				found.append("connector %d must fork from a route listed before its branch" % index)
			if connector.to_s != 0.0:
				found.append("connector %d must fork on to the start of route %d" % [index, to])
			if connector.from_s <= 0.0 or connector.from_s >= _lengths[from]:
				found.append("connector %d must fork inside route %d" % [index, from])
			if _entries[to] >= 0:
				found.append("route %d must have exactly one fork into it" % to)
			_entries[to] = index
		else:
			if to >= from:
				found.append("connector %d must join a route listed before its branch" % index)
			if connector.from_s != _lengths[from]:
				found.append("connector %d must leave route %d at its end" % [index, from])
			if connector.to_s <= 0.0 or connector.to_s >= _lengths[to]:
				found.append("connector %d must join route %d inside it" % [index, to])
			if _exits[from] >= 0:
				found.append("route %d must have exactly one merge or drop out of it" % from)
			_exits[from] = index
	for route_id: int in range(1, _route_count):
		if _entries[route_id] < 0:
			found.append("route %d must have exactly one fork into it" % route_id)
		if _exits[route_id] < 0:
			found.append("route %d must have exactly one merge or drop out of it" % route_id)
	return found


## A fork and a merge join surfaces of one height; a drop ends above the route it drops to.
func _elevation_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in _course.connectors.size():
		var connector: RouteConnector = _course.connectors[index]
		var step: float = _drop_height(connector)
		if connector.kind == RouteConnector.Kind.DROP:
			if step <= ELEVATION_TOLERANCE_M:
				found.append("connector %d: a drop must end above the route that it drops to"
						% index)
		elif absf(step) > ELEVATION_TOLERANCE_M:
			found.append(("connector %d joins surfaces %s m apart in height: an elevation step"
					+ " without a connector that drops") % [index, step])
	return found


## How far the start of a connector lies above its end.
func _drop_height(connector: RouteConnector) -> float:
	return (elevation(connector.from_route, connector.from_s)
			- elevation(connector.to_route, connector.to_s))


## No two connector ends on a route lie nearer than the clearance to each other.
func _overlap_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for route_id: int in _route_count:
		var ends: Dictionary[int, float] = connector_ends(route_id)
		var indices: Array[int] = ends.keys()
		for first: int in indices.size():
			for second: int in range(first + 1, indices.size()):
				if absf(ends[indices[first]] - ends[indices[second]]) < CONNECTOR_CLEARANCE_M:
					found.append("connectors %d and %d are overlapping connectors on route %d"
							% [indices[first], indices[second], route_id])
	return found


## The stages of the routes in the order of their ids (a fork and a merge join a route listed
## before): the stage in which a racer enters each branch, its active gates, its knots of mapped
## progress, and the stage at both ends of every merge and drop.
func _stage_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	found.append_array(_gate_clearance_problems(0))
	_knot_s[0] = PackedFloat64Array([0.0, _lengths[0]])
	_knot_p[0] = PackedFloat64Array([0.0, _lengths[0]])
	for route_id: int in range(1, _route_count):
		var route: CourseRoute = _course.routes[route_id - 1]
		var fork: RouteConnector = _course.connectors[_entries[route_id]]
		var leave: RouteConnector = _course.connectors[_exits[route_id]]
		var entry_p: float = mapped_progress(fork.from_route, fork.from_s)
		var exit_p: float = mapped_progress(leave.to_route, leave.to_s)
		_entry_stages[route_id] = stage_at(fork.from_route, fork.from_s)
		var knots_s: PackedFloat64Array = PackedFloat64Array([0.0])
		var knots_p: PackedFloat64Array = PackedFloat64Array([entry_p])
		var listed: Dictionary[int, float] = {}
		var gates: PackedFloat64Array = _gates[route_id]
		for index: int in route.gate_stages.size():
			var stage: int = route.gate_stages[index]
			if stage < 0 or stage >= _course_gates.size() or listed.has(stage):
				found.append("route %d names gate %d, which the course does not have once"
						% [route_id, stage])
				continue
			listed[stage] = route.gate_s[index]
			gates[stage] = route.gate_s[index]
		_gates[route_id] = gates
		for stage: int in _course_gates.size():
			var active: bool = entry_p < _course_gates[stage] and _course_gates[stage] < exit_p
			if active and not listed.has(stage):
				found.append(("route %d is active at gate %d but has no position for it: a gate"
						+ " missing on an active route") % [route_id, stage])
			elif listed.has(stage):
				knots_s.append(listed[stage])
				knots_p.append(_course_gates[stage])
		knots_s.append(_lengths[route_id])
		knots_p.append(exit_p)
		for index: int in range(1, knots_s.size()):
			if knots_s[index] <= knots_s[index - 1] or knots_p[index] <= knots_p[index - 1]:
				found.append(("the mapped progress of route %d must rise along it: its gates and"
						+ " ends must lie in the order of their progress") % route_id)
				break
		_knot_s[route_id] = knots_s
		_knot_p[route_id] = knots_p
		found.append_array(_gate_clearance_problems(route_id))
		var end_stage: int = stage_at(route_id, _lengths[route_id])
		var joined_stage: int = stage_at(leave.to_route, leave.to_s)
		if end_stage != joined_stage:
			found.append(("connector %d leads into another stage: stage %d at the end of route"
					+ " %d, stage %d where it joins route %d")
					% [_exits[route_id], end_stage, route_id, joined_stage, leave.to_route])
	return found


## Every gate of a route keeps the clearance from every connector end on it.
func _gate_clearance_problems(route_id: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var ends: Dictionary[int, float] = connector_ends(route_id)
	if route_id > 0:
		ends[-1] = 0.0
		ends[-2] = _lengths[route_id]
	for stage: int in _course_gates.size():
		var gate: float = _gates[route_id][stage]
		if gate == NO_GATE:
			continue
		for index: int in ends:
			if absf(gate - ends[index]) < CONNECTOR_CLEARANCE_M:
				found.append("gate %d of route %d lies less than %s m from a connector end"
						% [stage, route_id, CONNECTOR_CLEARANCE_M])
				break
	return found
