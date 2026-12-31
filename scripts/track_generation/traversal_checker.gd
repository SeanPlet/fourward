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
##   racer is past its reach), the place where the racers of the start grid have their full
##   speed, and the events after which a racer may not be free yet: the end of a rail, the lip of
##   a marked launch and a drop. An action that a racer started before a line ends within a
##   bound: `lateral_bound_ticks` (a lane change and the one that waits behind it),
##   `vertical_bound_ticks` (a jump and the one that a kept press starts on its landing) and the
##   slide bound (a slide and the one that a kept press starts at its end). The states after an
##   event are found by probes that the real code steps through it (`_follow`).
## - From the line of a row or of the grid, free starts (on the ground in the centre of a lane,
##   at the base speed, nothing running) in every lane, from where the lateral bound has run out,
##   stand for every state; where the room to the row is shorter than the vertical or the slide
##   bound and the row has a cell that such a state decides, the states that the bound leaves
##   open are added (`_vertical_starts`). After an event, the free starts begin where every probe
##   is free; where a probe of a rail end or a drop is not free before the row, its states are
##   added in every lane. A row closer to the start than the grid line gets the racers of the
##   grid at rest (`Start.GRID`).
## - Racers on a rail at the start of a proof (`Start.GRIND`) and racers placed at a recovery
##   anchor after a fall with their protection (`Start.ANCHOR`, rule I6) are starts of their own.
##
## A continuation is a plan: a target lane reached by lane presses as early as the queue cap
## allows, and at most one JUMP or SLIDE, pressed in every tick from a trigger position until it
## starts. A plan counts only if it clears the row from `PHASES` offsets of the start position, a
## third of the travel of one tick apart (the conservative timing buffer: where a racer is at a
## tick depends on its history). Two shortcuts keep the proofs short, and neither proves less:
## a free racer runs on free, so a plan from a free start begins as late as its lane presses
## and its trigger allow (`_late_start`), and the whole lead is tried only if no late plan
## clears the row; a plan without a press that keeps a racer in the centre of a lane that no
## proxy of the row reaches is the same at every offset and is stepped once. A racer placed at
## an anchor that runs free without a press before the free starts begin is covered by them.
## Every proven plan is a safe path (`paths`) that tests/track_generation replays in
## `RaceSimulation`.

## Offsets of the start position per proof, in thirds of the travel of one tick.
const PHASES: int = 3
## The most room that a proof starts with before the earliest contact with its row, in seconds:
## more than the four lane changes across five lanes and a jump.
const MAX_LEAD_SECONDS: float = 1.0
## The ticks that a late start keeps before its lane presses must have ended and before the
## trigger of its action.
const SPARE_TICKS: int = 4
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
enum Line { ROW, RAIL_END, LAUNCH, DROP, GRID }

## Every reason why a row has no proven continuation; empty when every row has one.
var problems: PackedStringArray = PackedStringArray()
## One entry per proven start class: route, row (`row_key`), lane, start_kind, phases, target,
## action, trigger, `start` (the motion bytes of the start of phase 0), `rail` (the rail id of a
## start on a rail, or -1), `tick` (the tick of the probe at the start), `presses` (the bits of
## each tick of phase 0), `end` (the motion bytes after the last of them) and `end_s`.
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


## The ticks within which every slide that a racer started before a line, and the one that a
## kept press starts at its end, has ended.
func slide_bound_ticks() -> int:
	return _slide_bound


func get_probe() -> TraversalProbe:
	return _probe


## The integrator steps of the checker so far.
func steps() -> int:
	return _probe.steps


## The rows of the course in the order of their routes and positions (copies).
func rows() -> Array[Dictionary]:
	return _rows.duplicate(true)


## The lines of the course: kind, route, s, name and, for an event or the grid, `settle_s`.
func lines() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for line: Dictionary in _lines:
		var copy: Dictionary = line.duplicate()
		copy.erase("probes")
		found.append(copy)
	return found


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
	var starts: Array[Dictionary] = starts_for(row)
	var free_from: float = INF
	for start: Dictionary in starts:
		if int(start["kind"]) == Start.FREE:
			free_from = minf(free_from, (start["racer"] as TraversalProbe.Racer).motion.s)
	for start: Dictionary in starts:
		classes_checked += 1
		var kind: int = start["kind"]
		var plan: Dictionary = {}
		if kind == Start.ANCHOR:
			plan = _run_free_from_anchor(row, start, free_from)
		if plan.is_empty():
			plan = _solve(row, start)
		if not plan.is_empty():
			plan["route"] = int(row["route"])
			plan["row"] = key
			plan["lane"] = int(start["lane"])
			plan["start_kind"] = kind
			paths.append(plan)
			continue
		if kind == Start.ANCHOR:
			problems.append(("I6: the anchor of route %d at %.2f m in lane %d has no safe"
					+ " continuation through %s at %.2f m") % [int(row["route"]),
					float(start["anchor_s"]), int(start["lane"]), key, from_s])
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
	var lateral_room: float = float(_lateral_bound) * travel
	var starts: Array[Dictionary] = []
	var before: Array[Dictionary] = _lines_before(route, contact, 0)
	if before.is_empty():
		# Before the grid line of route 0 only the racers of the grid themselves.
		if route == 0:
			return _grid_starts(row)
		problems.append("I1: %s at %.2f m is reached from no line and not from the start grid"
				% [row_key(route, row["row"]), float(row["from_s"])])
		return starts
	var start_s: float = contact - MAX_LEAD_SECONDS * _params.base_speed
	var from_grid: bool = false
	for entry: Dictionary in before:
		var room: float = entry["room"]
		var line: Dictionary = entry["line"]
		var kind: int = line["kind"]
		if kind == Line.GRID and room < lateral_room:
			from_grid = true
			continue
		if room < lateral_room:
			problems.append(("I2: %s at %.2f m lies %.2f m after %s, less than the %.2f m in which"
					+ " a lane change and the one queued behind it end") % [row_key(route,
					row["row"]), float(row["from_s"]), room, line["name"], lateral_room])
			return []
		start_s = maxf(start_s, contact - room + lateral_room)
		if kind != Line.ROW and kind != Line.GRID:
			var settle_at: float = contact - room + float(line["settle_s"]) - float(line["s"])
			if settle_at <= contact:
				start_s = maxf(start_s, settle_at)
	if from_grid:
		if route != 0 or before.size() > 1:
			problems.append("I2: %s at %.2f m lies too close to the start grid on a path that"
					% [row_key(route, row["row"]), float(row["from_s"])]
					+ " also comes from another line")
			return []
		return _grid_starts(row)
	start_s = _clamp_to_route(route, start_s, contact)
	for lane: int in _course.lane_count_on(route):
		var free: TraversalProbe.Racer = _probe.free_racer(route, lane, start_s,
				_params.base_speed)
		starts.append({"kind": Start.FREE, "lane": lane, "racer": free, "phases": PHASES})
	for entry: Dictionary in before:
		var line: Dictionary = entry["line"]
		var kind: int = line["kind"]
		var line_at: float = contact - float(entry["room"])
		if kind == Line.ROW or kind == Line.GRID:
			starts.append_array(_vertical_starts(row, route, start_s, line_at, line["name"]))
			continue
		var settle_at: float = line_at + float(line["settle_s"]) - float(line["s"])
		if settle_at <= contact:
			continue
		if kind == Line.LAUNCH or int(line["route"]) != route:
			problems.append("I1: the states after %s are not free before %s at %.2f m" % [
					line["name"], row_key(route, row["row"]), float(row["from_s"])])
			return []
		starts.append_array(_event_starts(line, route, start_s))
	starts.append_array(_grind_starts(route, start_s))
	starts.append_array(_anchor_starts(row))
	for start: Dictionary in starts:
		if not start.has("after"):
			start["after"] = (before[0]["line"] as Dictionary)["name"]
	return starts


## Where the reachable set before a contact at `contact` on `route` is free, as the free starts of
## `starts_for` stand for it: the lateral bound beyond the last line of every path that reaches
## the contact. INF if no line lies before it (only the racers of the start grid) or a path has
## less room than the lateral bound. Rule I3 asks an authored window to open there or later.
func free_from(route: int, contact: float) -> float:
	var before: Array[Dictionary] = _lines_before(route, contact, 0)
	if before.is_empty():
		return INF
	var lateral_room: float = float(_lateral_bound) * _probe.travel()
	var start_s: float = -INF
	for entry: Dictionary in before:
		if float(entry["room"]) < lateral_room:
			return INF
		start_s = maxf(start_s, contact - float(entry["room"]) + lateral_room)
	return _clamp_to_route(route, start_s, contact)


## The racers of the start grid at rest, one per start lane, and the anchors before the row.
func _grid_starts(row: Dictionary) -> Array[Dictionary]:
	var starts: Array[Dictionary] = []
	var seen: PackedInt32Array = PackedInt32Array()
	for lane: int in _course.start_lanes:
		if seen.has(lane):
			continue
		seen.append(lane)
		starts.append({"kind": Start.GRID, "lane": lane, "phases": 1, "after": "the start",
				"racer": _probe.free_racer(0, lane, 0.0, 0.0)})
	starts.append_array(_anchor_starts(row))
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


## The first proven plan for a start, or an empty Dictionary. A free start tries late starts
## first and the whole lead only if none of them clears the row.
func _solve(row: Dictionary, start: Dictionary) -> Dictionary:
	var plan: Dictionary = _solve_from(row, start, false)
	if plan.is_empty() and int(start["kind"]) == Start.FREE:
		plan = _solve_from(row, start, true)
	return plan


func _solve_from(row: Dictionary, start: Dictionary, whole_lead: bool) -> Dictionary:
	var cells: PackedInt32Array = row["cells"]
	var clear: PackedByteArray = row["clear"]
	var late: bool = int(start["kind"]) == Start.FREE and not whole_lead
	for lane: int in _lane_order(cells, clear, int(start["lane"])):
		for candidate: Dictionary in _candidates(row, cells[lane], clear[lane] != 0):
			var origin: TraversalProbe.Racer = start["racer"]
			if late:
				origin = _late_start(row, start, lane, candidate)
			var proof: Dictionary = _prove(row, start, origin, lane, candidate["action"],
					candidate["trigger"])
			if not proof.is_empty():
				return proof
	return {}


## The lanes to aim for from `from_lane`: those that no proxy of the row reaches first, each
## group by its distance; a wall is never aimed for.
static func _lane_order(cells: PackedInt32Array, clear: PackedByteArray,
		from_lane: int) -> PackedInt32Array:
	var order: PackedInt32Array = PackedInt32Array()
	for want_clear: bool in [true, false]:
		for distance: int in cells.size():
			for lane: int in [from_lane - distance, from_lane + distance]:
				if (lane < 0 or lane >= cells.size() or order.has(lane)
						or cells[lane] == Cell.WALL or (clear[lane] != 0) != want_clear):
					continue
				order.append(lane)
	return order


## The actions to try for a target lane, the likeliest first.
func _candidates(row: Dictionary, cell: int, clear: bool) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var travel: float = _probe.travel()
	var from_s: float = row["from_s"]
	if clear or cell == Cell.FREE:
		found.append({"action": Action.NONE, "trigger": 0.0})
		return found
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


## A free racer in the lane of `start` as late as the plan allows: its lane presses end
## `SPARE_TICKS` before the earliest contact and its trigger lies `SPARE_TICKS` ahead of it; never
## before the free start itself. A free racer runs on free, so it stands for the free start.
func _late_start(row: Dictionary, start: Dictionary, target: int,
		candidate: Dictionary) -> TraversalProbe.Racer:
	var travel: float = _probe.travel()
	var origin: TraversalProbe.Racer = start["racer"]
	var lane: int = start["lane"]
	var latest: float = _contact_s(row) - float(absi(target - lane) * _params.lane_change_ticks
			+ SPARE_TICKS) * travel
	if int(candidate["action"]) != Action.NONE:
		latest = minf(latest, float(candidate["trigger"]) - float(SPARE_TICKS) * travel)
	if latest <= origin.motion.s:
		return origin
	return _probe.free_racer(origin.motion.route_id, lane, latest, _params.base_speed)


## Steps the plan from every phase of `origin`. Returns the proof, or an empty Dictionary if the
## plan meets a proxy, falls, leaves the route of the row or, under a protection, passes through
## a proxy or over a gap at one of them.
func _prove(row: Dictionary, start: Dictionary, origin: TraversalProbe.Racer, target: int,
		action: int, trigger: float) -> Dictionary:
	var route: int = row["route"]
	var travel: float = _probe.travel()
	var line: float = _line_s_of(row["to_s"])
	var phases: int = start["phases"]
	var clear: PackedByteArray = row["clear"]
	var centre: float = _course.lane_center_on(route, target)
	if (action == Action.NONE and target == int(start["lane"]) and clear[target] != 0
			and not origin.motion.is_changing_lane() and origin.motion.queued_shift_count == 0
			and origin.motion.lateral == centre):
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
		while racer.motion.s < line:
			if presses.size() > limit or racer.motion.route_id != route:
				return {}
			if racer.motion.protection_ticks_left > 0 and _probe.overlaps(racer):
				return {}
			var bits: int = _probe.lane_bits(racer.motion, target)
			# Beyond phase 0 a racer that has acted and stands in the centre of a lane that no
			# proxy of the row reaches, with nothing left to press, is safe for the rest of it.
			if (phase > 0 and acted and bits == 0 and clear[target] != 0
					and not racer.motion.is_changing_lane()
					and racer.motion.queued_shift_count == 0 and racer.motion.lane_to == target
					and racer.motion.lateral == centre):
				break
			if not acted and racer.motion.s >= trigger:
				bits |= press
			var events: int = _probe.step(racer, bits)
			presses.append(bits)
			if (events & TraversalProbe.HARM) != 0:
				return {}
			acted = acted or (events & started) != 0
		if racer.motion.route_id != route:
			return {}
		if phase == 0:
			proof = {"phases": phases, "target": target, "action": action, "trigger": trigger,
					"start": origin.motion.to_bytes(), "rail": origin.grind.rail_id,
					"tick": origin.tick, "presses": presses, "end": racer.motion.to_bytes(),
					"end_s": racer.motion.s}
	return proof


## A racer placed at an anchor that runs without a press until it is free, through no proxy and
## over no gap under its protection, and is free before the free starts of the row begin: the
## free start of its lane stands for it from there. An empty Dictionary if it is not.
func _run_free_from_anchor(row: Dictionary, start: Dictionary, free_from: float) -> Dictionary:
	var origin: TraversalProbe.Racer = start["racer"]
	var racer: TraversalProbe.Racer = origin.duplicate_racer()
	var presses: PackedInt32Array = PackedInt32Array()
	var limit: int = ceili(SETTLE_LIMIT_SECONDS * float(_params.ticks_per_second))
	while not _probe.is_settled(racer):
		if (racer.motion.s >= free_from or presses.size() > limit
				or racer.motion.route_id != int(row["route"])):
			return {}
		if racer.motion.protection_ticks_left > 0 and _probe.overlaps(racer):
			return {}
		var events: int = _probe.step(racer, 0)
		presses.append(0)
		if (events & TraversalProbe.HARM) != 0:
			return {}
	if racer.motion.s > free_from:
		return {}
	return {"phases": 1, "target": int(start["lane"]), "action": Action.NONE, "trigger": 0.0,
			"start": origin.motion.to_bytes(), "rail": -1, "tick": origin.tick,
			"presses": presses, "end": racer.motion.to_bytes(), "end_s": racer.motion.s,
			"covered_by": "the free start of lane %d" % int(start["lane"])}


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
	# A state that two sets hold alike (a jump that a kept press starts on the landing is a jump
	# like the first one once its buffer has run down) is one start.
	var seen: Dictionary[PackedByteArray, bool] = {}
	for entry: Array in sets:
		var states: Array[MotionState] = entry[0]
		for ticks: int in range(maxi(int(entry[1]), 1), states.size()):
			var state: MotionState = states[ticks]
			if state.mode == MotionState.Mode.GROUNDED:
				continue
			var key: PackedByteArray = PackedFloat64Array([state.mode, state.height,
					state.vertical_speed, state.forward_speed, 1 if state.low_profile else 0,
					state.slide_ticks_left, state.jump_buffer_ticks_left,
					state.slide_buffer_ticks_left, state.coyote_ticks_left]).to_byte_array()
			if seen.has(key):
				continue
			seen[key] = true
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
				"racer": _probe.rail_racer(index, start_s), "phases": PHASES})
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
				"anchor_s": anchor.s, "after": "the anchor at %.2f m" % anchor.s})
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


## The lines of the rows, of the start grid and of the events of the course.
func _collect_lines() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for row: Dictionary in _rows:
		found.append({"kind": Line.ROW, "route": row["route"], "s": _line_s_of(row["to_s"]),
				"name": row_key(row["route"], row["row"])})
	found.append(_grid_line())
	var rails: RailField = _probe.integrator.get_rails()
	if rails != null:
		for index: int in rails.rail_count():
			var end_s: float = rails.end_s_at(index)
			var line: Dictionary = _event_line(Line.RAIL_END, rails.route_at(index), end_s,
					"the end of rail %d" % rails.id_at(index))
			var from_s: float = maxf(rails.start_s_at(index),
					end_s - float(_vertical_bound + 2) * _probe.travel())
			_follow(line, _probe.rail_racer(index, from_s), 0, 0.0, 0.0)
			_follow(line, _probe.rail_racer(index, from_s), InputFrame.JUMP,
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


## The line of the start grid: where every racer of the grid that presses nothing has the base
## speed and is free. Any racer of the grid has that speed there too (the speed of a racer
## without a hit depends on neither its lane nor its mode), so the grid is the line of a row
## there; INF if a racer of the grid is not free within `SETTLE_LIMIT_SECONDS`.
func _grid_line() -> Dictionary:
	var settle_s: float = 0.0
	for lane: int in _course.start_lanes:
		var racer: TraversalProbe.Racer = _probe.free_racer(0, lane, 0.0, 0.0)
		var free: bool = false
		for tick: int in ceili(SETTLE_LIMIT_SECONDS * float(_params.ticks_per_second)):
			if _probe.is_settled(racer):
				free = true
				break
			if (_probe.step(racer, 0) & TraversalProbe.HARM) != 0:
				break
		settle_s = maxf(settle_s, racer.motion.s if free else INF)
	return {"kind": Line.GRID, "route": 0, "s": settle_s, "settle_s": settle_s,
			"name": "the start grid"}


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
		Start.ANCHOR:
			return "the anchor at %.2f m in lane %d" % [float(start["anchor_s"]),
					int(start["lane"])]
	return "lane %d free at %.2f m" % [int(start["lane"]), motion.s]


## The rows of the course from its proxies: one per row of each route, in the order of the routes
## and of the positions, with the kind of the proxy in each lane (`cells`) and, per lane, whether
## no proxy of the row reaches into the width of a racer in the centre of the lane (`clear`).
func _collect_rows(proxies: Array[CollisionProxy]) -> Array[Dictionary]:
	var by_key: Dictionary[int, Dictionary] = {}
	var apex: float = (0.25 * _params.jump_speed * float(_params.jump_air_ticks)
			* _params.tick_seconds)
	var half_width: float = 0.5 * _params.racer_width
	for proxy: CollisionProxy in proxies:
		var route: int = proxy.route_id
		var row: int = (proxy.id - route * RaceCourse.ROUTE_ID_STEP) / RaceCourse.ROW_ID_STEP - 1
		var key: int = route * RaceCourse.ROUTE_ID_STEP + row
		var lanes: int = _course.lane_count_on(route)
		if not by_key.has(key):
			var cells: PackedInt32Array = PackedInt32Array()
			cells.resize(lanes)
			cells.fill(Cell.FREE)
			var clear: PackedByteArray = PackedByteArray()
			clear.resize(lanes)
			clear.fill(1)
			by_key[key] = {"route": route, "row": row, "from_s": RaceCourse.reach_start(proxy),
					"to_s": RaceCourse.reach_end(proxy), "cells": cells, "clear": clear}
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
		var clear: PackedByteArray = entry["clear"]
		for other: int in lanes:
			var center: float = _course.lane_center_on(route, other)
			if (proxy.lateral_max > center - half_width - EPSILON
					and proxy.lateral_min < center + half_width + EPSILON):
				clear[other] = 0
		entry["clear"] = clear
	var keys: Array[int] = by_key.keys()
	keys.sort()
	var found: Array[Dictionary] = []
	for key: int in keys:
		found.append(by_key[key])
	return found
