class_name TraversalChecker
extends RefCounted
## The first reachability checker (03 "Segment data and assembly": "reachability simulation at
## baseline movement (ground/air/slide states and transition limits), conservative timing buffers
## at speed cap"; docs/plans/PHASE_03.md section 4.3, rule I1; task 03-traversal-validation). Layer
## S: no node, no clock, no file. It reads a course without problems and the tunables, and moves
## its probes with the real movement and collision code of the race: `MovementIntegrator` with the
## `HazardField`, the `RouteNetwork` and the ramps of the course.
##
## The hazard rows of every route are taken in order. For each row the checker builds the states
## that a racer can be in once it has passed the row before it on any path through the course
## (the reachable set of route, lane, mode and timers), and proves for each of them a continuation
## through the row with baseline movement only: lane changes with the queue cap, JUMP, SLIDE and
## the buffers; no E, no Shift, no card, no JUMP_CONTEXT. How the set is built:
##
## - Every action that a racer started before the line of the row before (the first place where
##   its body is past that row) ends within a bound: `lateral_bound_ticks` (a lane change and the
##   one that may wait behind it) and `vertical_bound_ticks` (a jump and the one that a kept press
##   starts on its landing). A slide binds nothing: a sliding racer can jump in every tick as one on
##   the ground does, and its low volume lies inside the standing one.
## - Where the room from that line to the row is at least the bound, every reachable state can be
##   free (on the ground, in the centre of a lane, without a running action or a kept press) in some
##   lane at the end of the bound without meeting a proxy, so the free state in each lane of the
##   route there stands for all of them. Else the airborne states that the bound leaves open are
##   added, unless every cell of the row is free or a solid proxy that no height of a racer clears,
##   which no vertical state changes.
## - The first row of route 0 is met from the start grid: the racers at rest in their start lanes.
##
## A continuation is a plan: a target lane reached by lane presses as early as the queue cap
## allows, and at most one JUMP or SLIDE pressed where the racer reaches a trigger position. A plan
## counts only if it clears the row from `PHASES` offsets of the start position, a third of the
## travel of one tick apart (the position of a racer at a tick depends on its history: route
## lengths, a landing penalty, a recovery): the conservative timing buffer. The safe paths that the
## checker reports can be replayed in `RaceSimulation` (`paths`).

## Offsets of the start position per proof, in thirds of the travel of one tick.
const PHASES: int = 3
## The most room that a proof starts with before the earliest contact with its row, in seconds:
## more than four lane changes, a jump and the reaction to them.
const MAX_LEAD_SECONDS: float = 1.2
## Where a proof that crosses a connector starts beyond its end, in metres.
const CONNECTOR_START_M: float = 0.5
## The kinds of the cells of a row, by the shape in the cell.
enum Cell { FREE, LOW, HIGH, WALL, GAP }
## The kinds of start states.
enum Start { GRID, FREE, AIRBORNE }
## A plan's action besides its lane presses.
enum Action { NONE, JUMP, SLIDE }

## Every reason why a row has no proven continuation; empty when every row has one.
var problems: PackedStringArray = PackedStringArray()
## One entry per proven start class: route, row (`row_key`), lane, start kind, phase count,
## target lane, action, trigger, `start` (the bytes of the start state of phase 0), `presses` (the
## bits pressed in each tick of phase 0) and `end_s`.
var paths: Array[Dictionary] = []
## Counters for the reports: rows, classes and integrator steps.
var rows_checked: int = 0
var classes_checked: int = 0
var steps: int = 0

var _course: RaceCourse = null
var _params: MovementParams = null
var _integrator: MovementIntegrator = null
var _hazards: HazardField = null
var _graph: RouteGraph = null
var _ground: GroundProfile = null
var _report: StepReport = StepReport.new()
var _no_anchors: Array[RecoveryAnchor] = []
var _input: InputFrame = InputFrame.new()
## The rows of the course: one Dictionary per row with route, row, from_s, to_s, cells (a
## `Cell` per lane), tops and bottoms (the height range of the proxy in each lane).
var _rows: Array[Dictionary] = []
var _lateral_bound: int = 0
var _vertical_bound: int = 0


func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig) -> void:
	_course = course
	_params = MovementParams.new(movement, simulation)
	var proxies: Array[CollisionProxy] = course.build_proxies()
	_hazards = HazardField.new(proxies, simulation)
	_graph = RouteGraph.new(course) if not course.routes.is_empty() else null
	_integrator = MovementIntegrator.new(_params,
			_graph.build_network() if _graph != null else null, null)
	_ground = GroundProfile.new()
	var ramps: Array[LaunchRamp] = []
	if course.opportunity_set != null:
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			if launch != null and launch.ramp != null:
				ramps.append(launch.ramp)
	_ground.set_ramps(ramps)
	_lateral_bound = (1 + _params.max_queued_lane_shifts) * _params.lane_change_ticks
	_vertical_bound = _params.jump_air_ticks + _params.jump_buffer_ticks
	_rows = _collect_rows(proxies)


## The ticks within which every lane change that a racer started before a line has ended.
func lateral_bound_ticks() -> int:
	return _lateral_bound


## The ticks within which every jump that a racer started before a line, and the one that a kept
## press starts on its landing, has ended.
func vertical_bound_ticks() -> int:
	return _vertical_bound


## The tunables of the movement as the checker converted them.
func get_params() -> MovementParams:
	return _params


## The rows of the course in the order of their routes and positions (copies).
func rows() -> Array[Dictionary]:
	return _rows.duplicate(true)


## The key of a row in `paths` and in the reasons: "route r row i".
static func row_key(route_id: int, row: int) -> String:
	return "route %d row %d" % [route_id, row]


## Proves every row of every route. Fills `problems` and `paths`.
func check() -> void:
	problems = PackedStringArray()
	paths = []
	for row: Dictionary in _rows:
		_check_row(row)


## The states of the reachable set that stand for every racer before `row`, as starts of proofs.
func starts_for(row: Dictionary) -> Array[Dictionary]:
	var route: int = row["route"]
	var lanes: int = _course.lane_count_on(route)
	var travel: float = _params.base_speed * _params.tick_seconds
	var contact: float = _contact_s(row)
	var starts: Array[Dictionary] = []
	var room: float = _room_before(route, float(row["from_s"]))
	if room == INF and route == 0 and _first_on_route(row):
		var seen: PackedInt32Array = PackedInt32Array()
		for lane: int in _course.start_lanes:
			if seen.has(lane):
				continue
			seen.append(lane)
			var grid: MotionState = MotionState.new()
			grid.reset_to_lane(lane, _course.lane_center_on(0, lane))
			starts.append({"kind": Start.GRID, "lane": lane, "state": grid, "phases": 1})
		return starts
	var bound: int = _lateral_bound
	var vertical_matters: bool = _vertical_matters(row)
	if vertical_matters:
		bound = maxi(_lateral_bound, _vertical_bound)
	var start_s: float = contact - MAX_LEAD_SECONDS * _params.base_speed
	if room != INF:
		start_s = maxf(start_s, contact - room + float(bound) * travel)
	start_s = _clamp_to_route(route, start_s, contact)
	for lane: int in lanes:
		var free: MotionState = MotionState.new()
		free.reset_to_lane(lane, _course.lane_center_on(route, lane))
		free.route_id = route
		free.s = start_s
		free.forward_speed = _params.base_speed
		starts.append({"kind": Start.FREE, "lane": lane, "state": free, "phases": PHASES})
	if room != INF and room < float(_vertical_bound) * travel and vertical_matters:
		starts.append_array(_airborne_starts(route, lanes, contact, room, start_s))
	return starts


func _check_row(row: Dictionary) -> void:
	rows_checked += 1
	for start: Dictionary in starts_for(row):
		classes_checked += 1
		var plan: Dictionary = _solve(row, start)
		if plan.is_empty():
			problems.append(("I1: %s at %.2f m has no safe continuation with baseline movement"
					+ " from %s") % [row_key(row["route"], row["row"]), float(row["from_s"]),
					_describe(start)])
			continue
		paths.append(plan)


## The first proven plan for a start, or an empty Dictionary.
func _solve(row: Dictionary, start: Dictionary) -> Dictionary:
	var route: int = row["route"]
	var cells: PackedInt32Array = row["cells"]
	var from_lane: int = start["lane"]
	var order: Array[int] = []
	for distance: int in cells.size():
		for lane: int in [from_lane - distance, from_lane + distance]:
			if lane >= 0 and lane < cells.size() and not order.has(lane):
				order.append(lane)
	for lane: int in order:
		var cell: int = cells[lane]
		if cell == Cell.WALL:
			continue
		for candidate: Dictionary in _candidates(row, lane, cell):
			var proof: Dictionary = _prove(row, start, lane, candidate["action"],
					candidate["trigger"])
			if not proof.is_empty():
				proof["route"] = route
				proof["row"] = row_key(route, row["row"])
				proof["lane"] = from_lane
				proof["start_kind"] = start["kind"]
				return proof
	return {}


## The actions to try for a target lane, the likeliest first.
func _candidates(row: Dictionary, lane: int, cell: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = [{"action": Action.NONE, "trigger": 0.0}]
	if cell == Cell.FREE:
		return found
	found.clear()
	var travel: float = _params.base_speed * _params.tick_seconds
	var half: float = 0.5 * _params.racer_length
	var from_s: float = row["from_s"]
	var to_s: float = row["to_s"]
	if cell == Cell.HIGH:
		for back: int in range(1, 9):
			found.append({"action": Action.SLIDE, "trigger": from_s - half - float(back) * travel})
		return found
	# A jump whose apex lies over the middle of the cell, then earlier and later ones.
	var apex: float = 0.5 * float(_params.jump_air_ticks) * travel
	var middle: float = 0.5 * (from_s + to_s) - apex
	for step: int in [0, -1, 1, -2, 2, -3, 3, -4, 4, -6, 6]:
		found.append({"action": Action.JUMP, "trigger": middle + float(step) * travel})
	return found


## Steps the plan from every phase of the start. Returns the proof, or an empty Dictionary if the
## plan meets a proxy, falls or leaves the route of the row at one of them.
func _prove(row: Dictionary, start: Dictionary, target: int, action: int,
		trigger: float) -> Dictionary:
	var route: int = row["route"]
	var travel: float = _params.base_speed * _params.tick_seconds
	var phases: int = start["phases"]
	var line: float = _line_s(row)
	var proof: Dictionary = {}
	for phase: int in phases:
		var state: MotionState = MotionState.new()
		state.copy_from(start["state"])
		state.s += float(phase) * travel / float(PHASES)
		var presses: PackedInt32Array = PackedInt32Array()
		var acted: bool = action == Action.NONE
		var tick: int = 0
		var limit: int = ceili((line - state.s) / travel) * 4 + 4 * _params.ticks_per_second
		while state.s < line:
			if tick > limit or state.route_id != route:
				return {}
			var bits: int = _lane_bits(state, target)
			if not acted and state.s >= trigger:
				bits |= InputFrame.JUMP if action == Action.JUMP else InputFrame.SLIDE
				acted = true
			_input.tick = tick
			_input.pressed = bits
			var events: int = _integrator.step_on_course(state, _input, 1.0, tick, _hazards,
					_no_anchors, _report, _ground)
			steps += 1
			tick += 1
			if phase == 0:
				presses.append(bits)
			if (events & (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
					| MovementIntegrator.FELL)) != 0:
				return {}
		if phase == 0:
			proof = {"phases": phases, "target": target, "action": action, "trigger": trigger,
					"start": (start["state"] as MotionState).to_bytes(), "presses": presses,
					"end_s": state.s}
	return proof


## The lane press of this tick that moves the racer towards `target`, as early as the queue cap
## allows: none once the change that is running and the one that waits end there.
func _lane_bits(state: MotionState, target: int) -> int:
	var final_lane: int = state.lane_to
	for index: int in state.queued_shift_count:
		final_lane += 1 if (state.queued_shift_bits & (1 << index)) != 0 else -1
	if final_lane == target:
		return 0
	if state.is_changing_lane() and state.queued_shift_count >= _params.max_queued_lane_shifts:
		return 0
	return InputFrame.LANE_RIGHT if target > final_lane else InputFrame.LANE_LEFT


## The airborne states that a short room leaves open before `row`: a jump that started at any tick
## of the bound before the line of the row before and is still in the air at the start, in every
## lane, and the jump that a kept press started on its landing.
func _airborne_starts(route: int, lanes: int, contact: float, room: float,
		start_s: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var travel: float = _params.base_speed * _params.tick_seconds
	var line: float = contact - room
	var ahead: int = maxi(0, roundi((start_s - line) / travel))
	# The press that re-jumps a racer on its landing: in the last tick before the landing, which
	# every kept press reaches.
	var rejump: int = _params.jump_air_ticks - 1
	for lane: int in lanes:
		for started: int in range(1, _params.jump_air_ticks + _params.jump_buffer_ticks + 1):
			# A jump that started `started` ticks before the line, without and with the kept press
			# (only one made at or before the line binds the racer).
			for again: bool in [false, true]:
				if again and started < rejump:
					continue
				var state: MotionState = _jumped(route, lane, started + ahead,
						rejump if again else -1)
				if state.mode != MotionState.Mode.AIRBORNE:
					continue
				state.s = start_s
				found.append({"kind": Start.AIRBORNE, "lane": lane, "state": state,
						"phases": PHASES, "airborne_ticks": started + ahead})
	return found


## A racer on open ground in `lane` of `route` that jumped `ticks` ticks ago; with `rejump_at` at 0
## or more it pressed JUMP again in that tick of its jump.
func _jumped(route: int, lane: int, ticks: int, rejump_at: int) -> MotionState:
	var state: MotionState = MotionState.new()
	state.reset_to_lane(lane, _course.lane_center_on(route, lane))
	state.route_id = route
	state.forward_speed = _params.base_speed
	var free: MovementIntegrator = MovementIntegrator.new(_params)
	var input: InputFrame = InputFrame.new()
	for tick: int in ticks:
		input.tick = tick
		input.pressed = InputFrame.JUMP if tick == 0 or tick == rejump_at else 0
		free.step(state, input, 1.0, null)
		steps += 1
	state.lane_from = lane
	state.lane_to = lane
	state.lateral = _course.lane_center_on(route, lane)
	return state


## True if the vertical state of a racer can decide whether it meets the row: some cell holds a
## gap, or a proxy that a jump or a slide passes.
func _vertical_matters(row: Dictionary) -> bool:
	for cell: int in (row["cells"] as PackedInt32Array):
		if cell != Cell.FREE and cell != Cell.WALL:
			return true
	return false


## The earliest position of the racer at which its swept volume can reach the row.
func _contact_s(row: Dictionary) -> float:
	return (float(row["from_s"]) - 0.5 * _params.racer_length
			- _params.speed_cap * _params.tick_seconds)


## The first position at which no part of the body of a racer is over the row any more.
func _line_s(row: Dictionary) -> float:
	return (float(row["to_s"]) + 0.5 * _params.racer_length
			+ _params.speed_cap * _params.tick_seconds)


## The room before the earliest contact with a row at `from_s` of `route`: from the line of the
## row before it on any path, INF if no row lies before it.
func _room_before(route: int, from_s: float) -> float:
	var contact: float = (from_s - 0.5 * _params.racer_length
			- _params.speed_cap * _params.tick_seconds)
	return _room_to(route, contact, 0)


## The metres from the line of the last row before `s` on `route`, along any path that reaches
## `route` there; INF if there is none.
func _room_to(route: int, s: float, depth: int) -> float:
	var best: float = INF
	var last: float = -INF
	for row: Dictionary in _rows:
		if int(row["route"]) == route and _line_s(row) <= s + 0.000001:
			last = maxf(last, _line_s(row))
	if last > -INF:
		best = s - last
	if _graph == null or depth > _course.routes.size():
		return best
	for connector: RouteConnector in _course.connectors:
		if connector.to_route != route or connector.to_s > s:
			continue
		if last > -INF and connector.to_s <= last:
			continue
		var before: float = _room_to(connector.from_route, connector.from_s, depth + 1)
		if before != INF:
			best = minf(best, before + (s - connector.to_s))
	return best


## A start position that lies on `route` and on no stretch that a fork takes away before the
## contact: past the start of a branch and past a fork out of the route.
func _clamp_to_route(route: int, start_s: float, contact: float) -> float:
	var clamped: float = maxf(start_s, 0.0)
	if _graph == null:
		return clamped
	for connector: RouteConnector in _course.connectors:
		if (connector.kind == RouteConnector.Kind.FORK and connector.to_route == route
				and clamped < connector.to_s + CONNECTOR_START_M):
			clamped = connector.to_s + CONNECTOR_START_M
		if (connector.kind == RouteConnector.Kind.FORK and connector.from_route == route
				and connector.from_s >= clamped and connector.from_s < contact):
			clamped = connector.from_s + CONNECTOR_START_M
	return clamped


func _first_on_route(row: Dictionary) -> bool:
	for other: Dictionary in _rows:
		if int(other["route"]) == int(row["route"]):
			return other == row
	return false


func _describe(start: Dictionary) -> String:
	var state: MotionState = start["state"]
	match int(start["kind"]):
		Start.GRID:
			return "the start grid in lane %d" % int(start["lane"])
		Start.AIRBORNE:
			return "lane %d in the air %d ticks after a jump, at %.2f m" % [int(start["lane"]),
					int(start["airborne_ticks"]), state.s]
	return "lane %d free at %.2f m" % [int(start["lane"]), state.s]


## The rows of the course from its proxies: one per row of each route, in the order of the routes
## and of the positions, with the kind and the height range of the proxy in each lane.
func _collect_rows(proxies: Array[CollisionProxy]) -> Array[Dictionary]:
	var by_key: Dictionary[int, Dictionary] = {}
	var apex: float = (0.25 * _params.jump_speed * float(_params.jump_air_ticks)
			* _params.tick_seconds)
	for proxy: CollisionProxy in proxies:
		var route: int = proxy.route_id
		var row: int = (proxy.id - route * RaceCourse.ROUTE_ID_STEP) / RaceCourse.ROW_ID_STEP - 1
		var key: int = route * RaceCourse.ROUTE_ID_STEP + row
		if not by_key.has(key):
			var cells: PackedInt32Array = PackedInt32Array()
			cells.resize(_course.lane_count_on(route))
			cells.fill(Cell.FREE)
			by_key[key] = {"route": route, "row": row, "from_s": RaceCourse.reach_start(proxy),
					"to_s": RaceCourse.reach_end(proxy), "cells": cells}
		var entry: Dictionary = by_key[key]
		entry["from_s"] = minf(float(entry["from_s"]), RaceCourse.reach_start(proxy))
		entry["to_s"] = maxf(float(entry["to_s"]), RaceCourse.reach_end(proxy))
		var lane: int = (proxy.id - route * RaceCourse.ROUTE_ID_STEP) % RaceCourse.ROW_ID_STEP
		var kind: int = Cell.WALL
		if proxy.is_gap():
			kind = Cell.GAP
		elif proxy.height_min >= _params.sliding_height:
			kind = Cell.HIGH
		elif proxy.height_max < apex:
			kind = Cell.LOW
		# A packed list read from a Dictionary is a copy: it is written back.
		var cells: PackedInt32Array = entry["cells"]
		cells[lane] = kind
		entry["cells"] = cells
	var keys: Array[int] = by_key.keys()
	keys.sort()
	var found: Array[Dictionary] = []
	for key: int in keys:
		found.append(by_key[key])
	return found
