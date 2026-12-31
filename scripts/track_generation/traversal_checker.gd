class_name TraversalChecker
extends RefCounted
## The first reachability checker (03 "Segment data and assembly": "reachability simulation at
## baseline movement (ground/air/slide states and transition limits), conservative timing buffers
## at speed cap ... safe spawn recovery validation"; docs/plans/PHASE_03.md section 4.3, rules I1,
## I2 and I6; task 03-traversal-validation; docs/TRACK_SEGMENT_GUIDE.md section 10). Layer S: no
## node, no clock, no file. Its probes move with `TraversalProbe`, the movement and collision code
## of the race with rails, launch ramps and the landing penalty.
##
## The hazard rows of every route are taken in order. For each row the checker builds the states
## that stand for every racer that has passed what lies before the row on any path (the reachable
## set of route, lane, mode and timers) and proves for each a continuation through the row with
## baseline movement only: lane changes with the queue cap, JUMP, SLIDE and the buffers; no E, no
## Shift, no card, no JUMP_CONTEXT.
##
## - What lies before a row are lines: the line of a row (the first place where the body of a
##   racer is past its reach) and of the events after which a racer may not be free yet: the end of
##   a rail, the lip of a marked launch and a drop. An action that a racer started before a line
##   ends within a bound: `lateral_bound_ticks` (a lane change and the one that waits behind it),
##   `vertical_bound_ticks` (a jump and the one that a kept press starts on its landing) and the
##   slide bound (a slide and the one that a kept press starts at its end). The states after an
##   event are found by probes that the real code steps through it (`_event_line`).
## - From the line of a row, free starts (on the ground in the centre of a lane, at the base
##   speed, nothing running) in every lane, from where the lateral bound has run out, stand for
##   every state; where the room to the row is shorter than the vertical or the slide bound and the
##   row has a cell that such a state decides, the states that the bound leaves open are added
##   (`_vertical_starts`). After an event, the free starts begin where every probe is free; where a
##   probe of a rail end or a drop is not free before the row, its states are added in every lane.
## - Racers on a rail at the start of a proof (`Start.GRIND`), racers placed at a recovery anchor
##   after a fall with their protection (`Start.ANCHOR`, rule I6) and the start grid before the
##   first row of route 0 (`Start.GRID`) are starts of their own.
##
## A continuation is a plan: a target lane reached by lane presses as early as the queue cap
## allows, and at most one JUMP or SLIDE, pressed in every tick from a trigger position until it
## starts. A plan counts only if it clears the row from `PHASES` offsets of the start position, a
## third of the travel of one tick apart (the conservative timing buffer: where a racer is at a
## tick depends on its history); a plan without a press from a free start is the same at every
## offset and is stepped once. Every proven plan is a safe path (`paths`) that
## tests/track_generation replays in `RaceSimulation`.

## Offsets of the start position per proof, in thirds of the travel of one tick.
const PHASES: int = 3
## The most room that a proof starts with before the earliest contact with its row, in seconds:
## more than the four lane changes across five lanes and a jump.
const MAX_LEAD_SECONDS: float = 1.0
## Where a proof that crosses a connector starts beyond its end, in metres.
const CONNECTOR_START_M: float = 0.5
## How long an event probe is followed until it is free, in seconds.
const SETTLE_LIMIT_SECONDS: float = 4.0
const EPSILON: float = 0.000001
## The kinds of the cells of a row, by the shape in the cell.
enum Cell { FREE, LOW, HIGH, WALL, GAP }
## The kinds of start states.
enum Start { GRID, FREE, AIRBORNE, SLIDING, GRIND, EVENT, ANCHOR }
## A plan's action besides its lane presses.
enum Action { NONE, JUMP, SLIDE }
## The kinds of lines.
enum Line { ROW, RAIL_END, LAUNCH, DROP }

## Every reason why a row has no proven continuation; empty when every row has one.
var problems: PackedStringArray = PackedStringArray()
## One entry per proven start class: route, row (`row_key`), lane, start_kind, phases, target,
## action, trigger, `start` (the motion bytes of the start of phase 0), `rail` (the rail id of a
## start on a rail, or -1), `presses` (the bits of each tick of phase 0), `end` (the motion bytes
## after the last of them) and `end_s`.
var paths: Array[Dictionary] = []
var rows_checked: int = 0
var classes_checked: int = 0

var _probe: TraversalProbe = null
var _course: RaceCourse = null
var _params: MovementParams = null
var _rows: Array[Dictionary] = []
var _lines: Array[Dictionary] = []
var _lateral_bound: int = 0
var _vertical_bound: int = 0
var _slide_bound: int = 0
## Racers on open ground `k` ticks after the tick of a press: of JUMP, of JUMP kept so that it
## jumps again on the landing, of SLIDE, and of SLIDE kept so that it slides again at the end.
var _jump: Array[MotionState] = []
var _rejump: Array[MotionState] = []
var _slide: Array[MotionState] = []
var _reslide: Array[MotionState] = []


func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig,
		flow: FlowConfig = null) -> void:
	_course = course
	_probe = TraversalProbe.new(course, movement, simulation, flow)
	_params = _probe.params
	_lateral_bound = (1 + _params.max_queued_lane_shifts) * _params.lane_change_ticks
	_vertical_bound = _params.jump_air_ticks + _params.jump_buffer_ticks
	_slide_bound = _params.slide_ticks + _params.slide_buffer_ticks
	_rows = _collect_rows(_probe.proxies)
	_jump = _pressed_states(InputFrame.JUMP, false, 2 * _params.jump_air_ticks + 2)
	_rejump = _pressed_states(InputFrame.JUMP, true, 2 * _params.jump_air_ticks + 2)
	_slide = _pressed_states(InputFrame.SLIDE, false, 2 * _params.slide_ticks + 2)
	_reslide = _pressed_states(InputFrame.SLIDE, true, 2 * _params.slide_ticks + 2)
	_lines = _collect_lines()


## The ticks within which every lane change that a racer started before a line has ended.
func lateral_bound_ticks() -> int:
	return _lateral_bound


## The ticks within which every jump that a racer started before a line, and the one that a kept
## press starts on its landing, has ended.
func vertical_bound_ticks() -> int:
	return _vertical_bound


func get_probe() -> TraversalProbe:
	return _probe


## The integrator steps of the checker so far.
func steps() -> int:
	return _probe.steps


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


func _check_row(row: Dictionary) -> void:
	rows_checked += 1
	var key: String = row_key(row["route"], row["row"])
	var from_s: float = row["from_s"]
	for start: Dictionary in starts_for(row):
		classes_checked += 1
		var plan: Dictionary = _solve(row, start)
		if not plan.is_empty():
			paths.append(plan)
			continue
		var kind: int = start["kind"]
		if kind == Start.ANCHOR:
			problems.append("I6: the anchor of route %d at %.2f m in lane %d has no safe continuation"
					% [int(row["route"]), float(start["anchor_s"]), int(start["lane"])]
					+ " through %s at %.2f m" % [key, from_s])
		elif kind == Start.GRID or _solvable_alone(row):
			problems.append(("I2: %s at %.2f m cannot be completed after %s: no baseline"
					+ " continuation from %s") % [key, from_s, start.get("after", "the start"),
					_describe(start)])
		else:
			problems.append(("I1: %s at %.2f m is unsolvable with baseline movement: no lane"
					+ " change, jump or slide clears it from a free racer in any lane")
					% [key, from_s])
			return


## The states of the reachable set that stand for every racer before `row`, as starts of proofs.
func starts_for(row: Dictionary) -> Array[Dictionary]:
	var route: int = row["route"]
	var travel: float = _probe.travel()
	var contact: float = _contact_s(row)
	var starts: Array[Dictionary] = []
	var before: Array[Dictionary] = _lines_before(route, contact, 0)
	if before.is_empty():
		if route != 0:
			problems.append("I1: %s at %.2f m is reached from no line and not from the start grid"
					% [row_key(route, row["row"]), float(row["from_s"])])
			return starts
		var seen: PackedInt32Array = PackedInt32Array()
		for lane: int in _course.start_lanes:
			if seen.has(lane):
				continue
			seen.append(lane)
			var grid: TraversalProbe.Racer = _probe.free_racer(0, lane, 0.0, 0.0)
			starts.append({"kind": Start.GRID, "lane": lane, "racer": grid, "phases": 1})
		starts.append_array(_anchor_starts(row))
		return starts
	var start_s: float = contact - MAX_LEAD_SECONDS * _params.base_speed
	for entry: Dictionary in before:
		var room: float = entry["room"]
		var line: Dictionary = entry["line"]
		if room < float(_lateral_bound) * travel:
			problems.append(("I2: %s at %.2f m lies %.2f m after %s, less than the %.2f m in which"
					+ " a lane change and the one queued behind it end") % [row_key(route,
					row["row"]), float(row["from_s"]), room, line["name"],
					float(_lateral_bound) * travel])
			return []
		start_s = maxf(start_s, contact - room + float(_lateral_bound) * travel)
		if int(line["kind"]) != Line.ROW:
			var settle_at: float = contact - room + float(line["settle_s"]) - float(line["s"])
			if settle_at <= contact:
				start_s = maxf(start_s, settle_at)
	start_s = _clamp_to_route(route, start_s, contact)
	for lane: int in _course.lane_count_on(route):
		var free: TraversalProbe.Racer = _probe.free_racer(route, lane, start_s,
				_params.base_speed)
		starts.append({"kind": Start.FREE, "lane": lane, "racer": free, "phases": PHASES})
	for entry: Dictionary in before:
		var line: Dictionary = entry["line"]
		var line_at: float = contact - float(entry["room"])
		if int(line["kind"]) == Line.ROW:
			starts.append_array(_vertical_starts(row, route, start_s, line_at, line["name"]))
			continue
		var settle_at: float = line_at + float(line["settle_s"]) - float(line["s"])
		if settle_at <= contact:
			continue
		if int(line["kind"]) == Line.LAUNCH or int(line["route"]) != route:
			problems.append("I1: the states after %s are not free before %s at %.2f m" % [
					line["name"], row_key(route, row["row"]), float(row["from_s"])])
			return []
		starts.append_array(_event_starts(line, route, start_s))
	starts.append_array(_grind_starts(route, start_s))
	starts.append_array(_anchor_starts(row))
	for start: Dictionary in starts:
		start["after"] = (before[0]["line"] as Dictionary)["name"]
	return starts


## True if the row has a plan from a free start in some lane with the whole lead before it.
func _solvable_alone(row: Dictionary) -> bool:
	var route: int = row["route"]
	var start_s: float = _clamp_to_route(route,
			_contact_s(row) - MAX_LEAD_SECONDS * _params.base_speed, _contact_s(row))
	for lane: int in _course.lane_count_on(route):
		var start: Dictionary = {"kind": Start.FREE, "lane": lane, "phases": PHASES,
				"racer": _probe.free_racer(route, lane, start_s, _params.base_speed)}
		if not _solve(row, start).is_empty():
			return true
	return false


## The first proven plan for a start, or an empty Dictionary.
func _solve(row: Dictionary, start: Dictionary) -> Dictionary:
	var cells: PackedInt32Array = row["cells"]
	var from_lane: int = start["lane"]
	var order: Array[int] = []
	for distance: int in cells.size():
		for lane: int in [from_lane - distance, from_lane + distance]:
			if lane >= 0 and lane < cells.size() and not order.has(lane):
				order.append(lane)
	for lane: int in order:
		if cells[lane] == Cell.WALL:
			continue
		for candidate: Dictionary in _candidates(row, cells[lane]):
			var proof: Dictionary = _prove(row, start, lane, candidate["action"],
					candidate["trigger"])
			if not proof.is_empty():
				proof["route"] = int(row["route"])
				proof["row"] = row_key(row["route"], row["row"])
				proof["lane"] = from_lane
				proof["start_kind"] = start["kind"]
				return proof
	return {}


## The actions to try for a target lane, the likeliest first.
func _candidates(row: Dictionary, cell: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = [{"action": Action.NONE, "trigger": 0.0}]
	var travel: float = _probe.travel()
	var from_s: float = row["from_s"]
	if cell == Cell.FREE:
		# A free cell needs nothing; a racer still in the air may need to jump a gap beside it.
		return found
	found.clear()
	if cell == Cell.HIGH:
		for back: int in range(1, 9):
			found.append({"action": Action.SLIDE,
					"trigger": from_s - 0.5 * _params.racer_length - float(back) * travel})
		return found
	# A jump whose apex lies over the middle of the cell, then earlier and later ones.
	var apex: float = 0.5 * float(_params.jump_air_ticks) * travel
	var middle: float = 0.5 * (from_s + float(row["to_s"])) - apex
	for step: int in [0, -1, 1, -2, 2, -3, 3, -4, 4, -6, 6, -9, 9]:
		found.append({"action": Action.JUMP, "trigger": middle + float(step) * travel})
	return found


## Steps the plan from every phase of the start. Returns the proof, or an empty Dictionary if the
## plan meets a proxy, falls or leaves the route of the row at one of them.
func _prove(row: Dictionary, start: Dictionary, target: int, action: int,
		trigger: float) -> Dictionary:
	var route: int = row["route"]
	var travel: float = _probe.travel()
	var line: float = _line_s_of(row["to_s"])
	var origin: TraversalProbe.Racer = start["racer"]
	var phases: int = start["phases"]
	if (action == Action.NONE and int(start["kind"]) == Start.FREE
			and target == int(start["lane"])):
		phases = 1
	var press: int = 0
	if action == Action.JUMP:
		press = InputFrame.JUMP
	elif action == Action.SLIDE:
		press = InputFrame.SLIDE
	var started: int = (MovementIntegrator.JUMP_STARTED if action == Action.JUMP
			else MovementIntegrator.SLIDE_STARTED)
	var proof: Dictionary = {}
	for phase: int in phases:
		var racer: TraversalProbe.Racer = origin.duplicate_racer()
		racer.motion.s += float(phase) * travel / float(PHASES)
		var presses: PackedInt32Array = PackedInt32Array()
		var acted: bool = action == Action.NONE
		var limit: int = (ceili((line - racer.motion.s) / travel) * 4
				+ 4 * _params.ticks_per_second)
		var ticks: int = 0
		while racer.motion.s < line or racer.motion.route_id != route:
			if ticks > limit or racer.motion.route_id != route:
				return {}
			var bits: int = _probe.lane_bits(racer.motion, target)
			if not acted and racer.motion.s >= trigger:
				bits |= press
			var events: int = _probe.step(racer, bits)
			ticks += 1
			if phase == 0:
				presses.append(bits)
			if (events & TraversalProbe.HARM) != 0:
				return {}
			acted = acted or (events & started) != 0
		if phase == 0:
			proof = {"phases": phases, "target": target, "action": action, "trigger": trigger,
					"start": origin.motion.to_bytes(), "rail": origin.grind.rail_id,
					"presses": presses, "end": racer.motion.to_bytes(), "end_s": racer.motion.s}
	return proof


## The airborne and sliding states that a short room after the line of a row at `line_at` leaves
## open at `start_s`, in every lane: a jump or a slide pressed at or before the line, and the one
## that a press kept from before the line starts on its landing or at its end.
func _vertical_starts(row: Dictionary, route: int, start_s: float, line_at: float,
		after: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var cells: PackedInt32Array = row["cells"]
	var travel: float = _probe.travel()
	var ahead: int = maxi(0, ceili((start_s - line_at) / travel - EPSILON))
	var sets: Array[Array] = []
	var room_ticks: float = (_contact_s(row) - line_at) / travel
	if _matters(cells, [Cell.LOW, Cell.HIGH, Cell.GAP]) and room_ticks < float(_vertical_bound):
		sets.append([_jump, ahead, Start.AIRBORNE])
		sets.append([_rejump, ahead + _params.jump_air_ticks - _params.jump_buffer_ticks - 1,
				Start.AIRBORNE])
	if _matters(cells, [Cell.HIGH]) and room_ticks < float(_slide_bound):
		sets.append([_slide, ahead, Start.SLIDING])
		sets.append([_reslide, ahead + _params.slide_ticks - _params.slide_buffer_ticks - 1,
				Start.SLIDING])
	for entry: Array in sets:
		var states: Array[MotionState] = entry[0]
		for ticks: int in range(maxi(int(entry[1]), 1), states.size()):
			var state: MotionState = states[ticks]
			if state.mode == MotionState.Mode.GROUNDED:
				continue
			for lane: int in _course.lane_count_on(route):
				var racer: TraversalProbe.Racer = _probe.free_racer(route, lane, start_s,
						_params.base_speed)
				_take_vertical(racer.motion, state)
				found.append({"kind": entry[2], "lane": lane, "racer": racer, "phases": PHASES,
						"ticks": ticks, "after": after})
	return found


## The states of the probes of an event line at `start_s`, moved into every lane of the route.
func _event_starts(line: Dictionary, route: int, start_s: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for sequence: Array in (line["probes"] as Array):
		for index: int in sequence.size():
			var state: TraversalProbe.Racer = sequence[index]
			if state.motion.s < start_s and index + 1 < sequence.size():
				continue
			if _probe.is_settled(state):
				break
			for lane: int in _course.lane_count_on(route):
				var racer: TraversalProbe.Racer = _probe.free_racer(route, lane, state.motion.s,
						state.motion.forward_speed)
				_take_vertical(racer.motion, state.motion)
				found.append({"kind": Start.EVENT, "lane": lane, "racer": racer,
						"phases": PHASES, "ticks": index, "after": line["name"]})
			break
	return found


## Racers that ride a rail of `route` at `start_s`.
func _grind_starts(route: int, start_s: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var rails: RailField = _probe.integrator.get_rails()
	if rails == null:
		return found
	for index: int in rails.rail_count():
		var rail: GrindRail = _course.rail_of(rails.id_at(index))
		if (rails.route_at(index) != route or rail == null
				or start_s < rail.entry_s - rail.entry_s_tolerance_m
				or start_s >= rails.end_s_at(index)):
			continue
		found.append({"kind": Start.GRIND, "lane": rails.lane_at(index),
				"racer": _rail_racer(rails, index, start_s), "phases": PHASES})
	return found


## Racers placed at each anchor of the route of `row` that lies before the line of the row and at
## or beyond the line of the row before it on that route, after the recovery of a fall: at rest,
## on the ground, with the protection (rule I6).
func _anchor_starts(row: Dictionary) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var route: int = row["route"]
	var after_s: float = -INF
	for other: Dictionary in _rows:
		if int(other["route"]) == route and float(other["to_s"]) < float(row["from_s"]):
			after_s = maxf(after_s, _line_s_of(other["to_s"]))
	for anchor: RecoveryAnchor in _course.anchors:
		if (anchor == null or anchor.route_id != route or anchor.s < after_s
				or anchor.s >= _line_s_of(row["to_s"])):
			continue
		var racer: TraversalProbe.Racer = _probe.free_racer(route, anchor.lane, anchor.s, 0.0)
		racer.motion.protection_ticks_left = _params.protection_ticks
		found.append({"kind": Start.ANCHOR, "lane": anchor.lane, "racer": racer, "phases": 1,
				"anchor_s": anchor.s})
	return found


## The last line before `s` on `route` on every path that reaches `route` there, each with the
## metres from it to `s`; empty if no path has a line before `s`.
func _lines_before(route: int, s: float, depth: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var last: Dictionary = {}
	for line: Dictionary in _lines:
		if (int(line["route"]) == route and float(line["s"]) <= s + EPSILON
				and (last.is_empty() or float(line["s"]) > float(last["s"]))):
			last = line
	if not last.is_empty():
		found.append({"room": s - float(last["s"]), "line": last})
	if depth > _course.routes.size():
		return found
	for connector: RouteConnector in _course.connectors:
		if connector == null or connector.to_route != route or connector.to_s > s:
			continue
		if not last.is_empty() and connector.to_s <= float(last["s"]):
			continue
		for entry: Dictionary in _lines_before(connector.from_route, connector.from_s,
				depth + 1):
			found.append({"room": float(entry["room"]) + s - connector.to_s,
					"line": entry["line"]})
	return found


## The lines of the rows and of the events of the course.
func _collect_lines() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for row: Dictionary in _rows:
		found.append({"kind": Line.ROW, "route": row["route"], "s": _line_s_of(row["to_s"]),
				"name": row_key(row["route"], row["row"])})
	var rails: RailField = _probe.integrator.get_rails()
	if rails != null:
		for index: int in rails.rail_count():
			var end_s: float = rails.end_s_at(index)
			var line: Dictionary = _event_line(Line.RAIL_END, rails.route_at(index), end_s,
					"the end of rail %d" % rails.id_at(index))
			var from_s: float = maxf(rails.start_s_at(index),
					end_s - float(_vertical_bound + 2) * _probe.travel())
			_follow(line, _rail_racer(rails, index, from_s), 0, 0.0, 0.0)
			_follow(line, _rail_racer(rails, index, from_s), InputFrame.JUMP,
					end_s - float(_params.jump_buffer_ticks + 1) * _probe.travel(),
					float(line["s"]))
			found.append(line)
	for launch: LaunchOpportunity in _probe.launches:
		var ramp: LaunchRamp = launch.ramp
		var line: Dictionary = _event_line(Line.LAUNCH, ramp.route_id, ramp.lip_s,
				"launch %d" % ramp.id)
		for lane: int in ramp.lanes:
			var from_s: float = maxf(0.0, ramp.start_s - 2.0)
			_follow(line, _probe.free_racer(ramp.route_id, lane, from_s, _params.base_speed), 0,
					0.0, 0.0)
			_follow(line, _probe.free_racer(ramp.route_id, lane, from_s, _params.base_speed),
					InputFrame.JUMP, ramp.lip_s - _probe.travel(), ramp.lip_s)
		found.append(line)
	for connector: RouteConnector in _course.connectors:
		if connector == null or connector.kind != RouteConnector.Kind.DROP:
			continue
		var line: Dictionary = _event_line(Line.DROP, connector.to_route, connector.to_s,
				"the drop at %.2f m of route %d" % [connector.from_s, connector.from_route])
		for lane: int in connector.from_lanes:
			var from_s: float = maxf(0.0, connector.from_s - 2.0)
			_follow(line, _probe.free_racer(connector.from_route, lane, from_s,
					_params.base_speed), 0, 0.0, 0.0)
			_follow(line, _probe.free_racer(connector.from_route, lane, from_s,
					_params.base_speed), InputFrame.JUMP, connector.from_s - _probe.travel(),
					connector.from_s)
		found.append(line)
	return found


func _event_line(kind: int, route: int, at_s: float, name: String) -> Dictionary:
	return {"kind": kind, "route": route, "s": _line_s_of(at_s), "settle_s": -INF,
			"probes": [], "name": name}


## Steps one probe of an event line, pressing `bits` while it is between `press_from` and
## `press_to` and its action has not started, until it is free beyond the line. Records its states
## beyond the line and moves the settle position of the line on. A probe that is hit or falls is
## no state of a racer that passes safely and is left out (rule I5 judges rail exits).
func _follow(line: Dictionary, racer: TraversalProbe.Racer, bits: int, press_from: float,
		press_to: float) -> void:
	var route: int = line["route"]
	var line_s: float = line["s"]
	var states: Array = []
	var pressing: bool = bits != 0
	for tick: int in ceili(SETTLE_LIMIT_SECONDS * float(_params.ticks_per_second)):
		var motion: MotionState = racer.motion
		if motion.route_id == route and motion.s >= line_s:
			if _probe.is_settled(racer):
				line["settle_s"] = maxf(float(line["settle_s"]), motion.s)
				states.append(racer.duplicate_racer())
				(line["probes"] as Array).append(states)
				return
			states.append(racer.duplicate_racer())
		var press: int = 0
		if pressing and motion.s >= press_from and motion.s < press_to:
			press = bits
		var events: int = _probe.step(racer, press)
		if (events & (MovementIntegrator.JUMP_STARTED | MovementIntegrator.SLIDE_STARTED)) != 0:
			pressing = false
		if (events & TraversalProbe.HARM) != 0:
			return
	line["settle_s"] = INF
	(line["probes"] as Array).append(states)


## A racer on the rail at `index` of `rails` at `s`, as a snap leaves it, at the base speed.
func _rail_racer(rails: RailField, index: int, s: float) -> TraversalProbe.Racer:
	var racer: TraversalProbe.Racer = _probe.free_racer(rails.route_at(index),
			rails.lane_at(index), s, minf(_params.base_speed, rails.speed_cap_at(index)))
	racer.motion.lateral = rails.lateral_at(index)
	racer.motion.mode = MotionState.Mode.GRINDING
	racer.motion.height = rails.height_at(index, s)
	racer.grind.rail_id = rails.id_at(index)
	racer.grind.entry_tick = 0
	racer.tick = 1
	return racer


## The states of a racer on open ground in the ticks after a press of `bits`; with `again` the
## press is kept so that it acts once more when the first action ends.
func _pressed_states(bits: int, again: bool, count: int) -> Array[MotionState]:
	var found: Array[MotionState] = []
	var free: MovementIntegrator = MovementIntegrator.new(_params)
	var input: InputFrame = InputFrame.new()
	var state: MotionState = MotionState.new()
	state.reset_to_lane(0, _params.lane_center(0))
	state.forward_speed = _params.base_speed
	var actions: int = 0
	for tick: int in count:
		found.append(_copy(state))
		input.tick = tick
		input.pressed = bits if tick == 0 or (again and actions < 2) else 0
		var events: int = free.step(state, input, 1.0, null)
		_probe.steps += 1
		if (events & (MovementIntegrator.JUMP_STARTED | MovementIntegrator.SLIDE_STARTED)) != 0:
			actions += 1
	return found


## Gives `target` the vertical state of `source`: mode, height, speeds, slide, buffers.
static func _take_vertical(target: MotionState, source: MotionState) -> void:
	target.mode = source.mode
	target.height = source.height
	target.vertical_speed = source.vertical_speed
	target.forward_speed = source.forward_speed
	target.low_profile = source.low_profile
	target.slide_ticks_left = source.slide_ticks_left
	target.jump_buffer_ticks_left = source.jump_buffer_ticks_left
	target.slide_buffer_ticks_left = source.slide_buffer_ticks_left
	target.coyote_ticks_left = source.coyote_ticks_left


static func _copy(state: MotionState) -> MotionState:
	var copy: MotionState = MotionState.new()
	copy.copy_from(state)
	return copy


## True if a cell of the row has one of the kinds.
static func _matters(cells: PackedInt32Array, kinds: Array) -> bool:
	for cell: int in cells:
		if kinds.has(cell):
			return true
	return false


## The earliest position of the racer at which its swept volume can reach the row.
func _contact_s(row: Dictionary) -> float:
	return (float(row["from_s"]) - 0.5 * _params.racer_length
			- _params.speed_cap * _params.tick_seconds)


## The first position at which no part of the body of a racer is beyond `to_s` any more.
func _line_s_of(to_s: float) -> float:
	return to_s + 0.5 * _params.racer_length + _params.speed_cap * _params.tick_seconds


## A start position that lies on `route` and on no stretch that a fork takes away before the
## contact: past the start of a branch and past a fork out of the route.
func _clamp_to_route(route: int, start_s: float, contact: float) -> float:
	var clamped: float = maxf(start_s, 0.0)
	for connector: RouteConnector in _course.connectors:
		if connector == null:
			continue
		if (connector.kind == RouteConnector.Kind.FORK and connector.to_route == route
				and clamped < connector.to_s + CONNECTOR_START_M):
			clamped = connector.to_s + CONNECTOR_START_M
		if (connector.kind == RouteConnector.Kind.FORK and connector.from_route == route
				and connector.from_s >= clamped and connector.from_s < contact):
			clamped = connector.from_s + CONNECTOR_START_M
	return clamped


func _describe(start: Dictionary) -> String:
	var motion: MotionState = (start["racer"] as TraversalProbe.Racer).motion
	match int(start["kind"]):
		Start.GRID:
			return "the start grid in lane %d" % int(start["lane"])
		Start.AIRBORNE:
			return "lane %d in the air %d ticks after a jump, at %.2f m" % [int(start["lane"]),
					int(start["ticks"]), motion.s]
		Start.SLIDING:
			return "lane %d sliding %d ticks after a slide, at %.2f m" % [int(start["lane"]),
					int(start["ticks"]), motion.s]
		Start.GRIND:
			return "the rail over lane %d at %.2f m" % [int(start["lane"]), motion.s]
		Start.EVENT:
			return "lane %d %d ticks beyond %s, at %.2f m" % [int(start["lane"]),
					int(start["ticks"]), start["after"], motion.s]
	return "lane %d free at %.2f m" % [int(start["lane"]), motion.s]


## The rows of the course from its proxies: one per row of each route, in the order of the routes
## and of the positions, with the kind of the proxy in each lane.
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
