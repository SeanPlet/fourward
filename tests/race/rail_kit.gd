extends RefCounted
## Helper of the rail suites (tests/race/test_rail_*.gd) and of the tool
## tests/race/rail_windows_tool.gd (task 03-rail-grinding; docs/plans/PHASE_03.md section 4.4;
## docs/TECHNICAL_PLAN.md TD-058; 01 "Begin with two rails and one transition in greybox"): a
## fixture course with rails, one rail transfer and one technical connector, what the tests know
## of it on their own, and racers placed on it.
## Bound by path: `preload("res://tests/race/rail_kit.gd")`.
##
## The fixture course. Route 0: five lanes, 220 m, checkpoints at 60 m and 120 m, the finish gate
## at 180 m.
##   Rail A (701) runs 0.8 m above lane 1 from 30 m to 80 m, so gate 0 lies under it; its entry
##     volume is 30 m to 34 m.
##   Rail B (702) runs 0.8 m above lane 2 from 40 m to 100 m, over a gap in lane 2 from 89.5 m to
##     94.5 m whose anchor stands at 86 m in lane 3.
##   The transfer 711 leads from A to B; its window opens at 50 m.
##   Rail C (703) lies on the surface of lane 0 from 150 m to 170 m: a route entry from the ground.
##   A marked launch (trick 501, landing 502) has its ramp in lane 4 from 8 m to 12 m.
##   Route 1 (2 lanes, 32 m) forks from the lanes 3 and 4 at 110 m through a technical connector
##     (transition 721) and merges on to them at 142 m. It has gate 1 at 10 m, a gap in lane 0 from
##     3.5 m to 8.5 m and an anchor at 2 m in lane 1.
## `build(true)` adds a full blocker in lane 1 at 82 m, behind the end of rail A.

const Kit := preload("res://tests/race/race_kit.gd")

const COURSE_ID: StringName = &"rail_fixture_course"
## The base speed and the speed cap of the tunables (01): every rail test runs at both.
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const LANE_WIDTH: float = 2.2
const LANES: PackedInt32Array = [5, 2]
const CHECKPOINTS: PackedFloat64Array = [60.0, 120.0]
const FINISH_S: float = 180.0
const RAIL_A: int = 701
const RAIL_B: int = 702
const RAIL_C: int = 703
const TRANSFER: int = 711
const TRANSITION: int = 721
const TRICK: int = 501
const LANDING: int = 502
const LAUNCH_GROUP: int = 500
const A_LANE: int = 1
const A_START: float = 30.0
const A_END: float = 80.0
const A_ENTRY: float = 32.0
const B_LANE: int = 2
const B_START: float = 40.0
const B_END: float = 100.0
const B_ENTRY: float = 42.0
const C_LANE: int = 0
const C_START: float = 150.0
const C_END: float = 170.0
const C_ENTRY: float = 152.0
const RAIL_HEIGHT: float = 0.8
const TRANSFER_S: float = 50.0
const GAP_S: float = 92.0
const GAP_HALF_LENGTH_M: float = 2.5
const ANCHOR_S: float = 86.0
const ANCHOR_LANE: int = 3
const BLOCKER_S: float = 82.0
const FORK_S: float = 110.0
const MERGE_S: float = 142.0
const BRANCH_LENGTH: float = 32.0
const BRANCH_GATE_S: float = 10.0
const BRANCH_GAP_S: float = 6.0
const BRANCH_ANCHOR_S: float = 2.0
## The plan values of TD-058, as the tests know them (tests/data/test_rail_defaults.gd checks the
## data against the table of the decision).
const S_TOLERANCE: float = 2.0
const LATERAL_TOLERANCE: float = 0.55
const HEIGHT_TOLERANCE: float = 0.3
const MIN_ENTRY_SPEED: float = 9.0
const RAIL_CAP: float = 18.0
const WINDOW_SECONDS: float = 0.3
## 01 "Perfect actions": the base FLOW of a rail grind and of a perfect route transition.
const GRIND_FLOW: int = 10
const TRANSITION_FLOW: int = 20
const NONE: int = GrindState.NONE
## A distance in metres that is far above the rounding of a position and far below a tick.
const EPSILON: float = 0.000000001
## More ticks than the line of `play_line` lasts at either rate and speed.
const LINE_LIMIT_TICKS: int = 4000
## Where the racer of `play_window` hops off rail B: its hop comes down before the gap.
const HOP_S: float = 70.0


## The fixture course. `rail_cap` is the speed cap of rail A; with `blocker` a full blocker stands
## in lane 1 behind the end of rail A.
static func build(blocker: bool = false, rail_cap: float = RAIL_CAP) -> RaceCourse:
	var course: RaceCourse = Kit.load_open_course(CHECKPOINTS.duplicate(), FINISH_S)
	course.course_id = COURSE_ID
	course.countdown_seconds = 0.5
	course.time_limit_seconds = 60.0
	course.row_s = PackedFloat64Array([GAP_S])
	course.row_cells = PackedStringArray(["..G.."])
	if blocker:
		course.row_s = PackedFloat64Array([BLOCKER_S, GAP_S])
		course.row_cells = PackedStringArray([".B...", "..G.."])
	var rail_a: GrindRail = GrindRail.create(RAIL_A, RAIL_A, 0, A_LANE, A_START, A_END, A_ENTRY,
			RAIL_HEIGHT)
	rail_a.speed_cap_mps = rail_cap
	var rails: Array[GrindRail] = [
		rail_a,
		GrindRail.create(RAIL_B, RAIL_B, 0, B_LANE, B_START, B_END, B_ENTRY, RAIL_HEIGHT),
		GrindRail.create(RAIL_C, RAIL_C, 0, C_LANE, C_START, C_END, C_ENTRY, 0.0),
	]
	course.rails = rails
	var transfers: Array[RailTransfer] = [
		RailTransfer.create(TRANSFER, TRANSFER, RAIL_A, RAIL_B, TRANSFER_S),
	]
	course.rail_transfers = transfers
	var branch: CourseRoute = CourseRoute.create(BRANCH_LENGTH, LANES[1], PackedInt32Array([1]),
			PackedFloat64Array([BRANCH_GATE_S]))
	branch.row_s = PackedFloat64Array([BRANCH_GAP_S])
	branch.row_cells = PackedStringArray(["G."])
	var routes: Array[CourseRoute] = [branch]
	course.routes = routes
	var fork: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, FORK_S, 1, 0.0,
			PackedInt32Array([3, 4]), PackedInt32Array([0, 1]))
	fork.technical = true
	fork.transition_id = TRANSITION
	fork.transition_group_id = TRANSITION
	var connectors: Array[RouteConnector] = [
		fork,
		RouteConnector.create(RouteConnector.Kind.MERGE, 1, BRANCH_LENGTH, 0, MERGE_S,
				PackedInt32Array([0, 1]), PackedInt32Array([3, 4])),
	]
	course.connectors = connectors
	var anchors: Array[RecoveryAnchor] = [
		RecoveryAnchor.create(0, ANCHOR_S, ANCHOR_LANE),
		RecoveryAnchor.create(1, BRANCH_ANCHOR_S, 1),
	]
	course.anchors = anchors
	var ramp: LaunchRamp = LaunchRamp.new()
	ramp.id = TRICK
	ramp.lanes = PackedInt32Array([4])
	ramp.start_s = 8.0
	ramp.lip_s = 12.0
	ramp.lip_height_m = 0.8
	ramp.launch_speed_mps = 10.0
	var launch: LaunchOpportunity = LaunchOpportunity.new()
	launch.ramp = ramp
	launch.landing_id = LANDING
	launch.landing_lanes = PackedInt32Array([4])
	launch.landing_start_s = 12.0
	launch.landing_end_s = 28.0
	launch.trick_offset_seconds = 0.05
	launch.group_id = LAUNCH_GROUP
	var opportunity_set: SkillOpportunitySet = SkillOpportunitySet.new()
	opportunity_set.course_id = course.course_id
	var launches: Array[LaunchOpportunity] = [launch]
	opportunity_set.launches = launches
	course.opportunity_set = opportunity_set
	return course


## The set-up of a race of slot 0 on a course at a tick rate and a base speed; `scale` scales the
## base speed of the racer (`RaceSetup.speed_scales`).
static func make_setup(rate: int, speed: float, course: RaceCourse,
		scale: float = 1.0) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]), speed)
	race_setup.course = course
	if scale != 1.0:
		race_setup.speed_scales = PackedFloat64Array([scale])
	return race_setup


## A race of slot 0 on the fixture course (or on `course`) after its countdown and its first racing
## tick, or null if the set-up has a problem: a test then writes the racer where it needs it.
static func make_race(rate: int, speed: float, course: RaceCourse = null,
		scale: float = 1.0) -> RaceSimulation:
	var simulation: RaceSimulation = Kit.make_race(make_setup(rate, speed,
			course if course != null else build(), scale))
	if simulation != null:
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 1)
	return simulation


## Metres from the centreline of a route to the centre of one of its lanes.
static func lane_center(route: int, lane: int) -> float:
	return (float(lane) - 0.5 * float(LANES[route] - 1)) * LANE_WIDTH


## The stage of a position on the main route by its gates.
static func stage_at(s: float) -> int:
	var stage: int = 0
	for gate: float in CHECKPOINTS:
		if gate <= s:
			stage += 1
	return stage


## The racer of the race: a copy of its whole state after the last step.
static func racer(simulation: RaceSimulation) -> RacerState:
	return Kit.read_state(simulation).racers[0]


## Writes the racer on to the ground of the main route: in the centre of `lane` at `s`, at `speed`,
## in the stage of that position, with nothing of a rail open. Returns the result of the restore.
static func put_on_ground(simulation: RaceSimulation, s: float, lane: int, speed: float) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	var placed: RacerState = state.racers[0]
	_place(placed, s, lane, speed)
	return Kit.write_state(simulation, state)


## Writes the racer into the air above the main route: at `height` with `vertical_speed`, over the
## centre of `lane` shifted by `lateral_offset`.
static func put_in_air(simulation: RaceSimulation, s: float, lane: int, speed: float,
		height: float, vertical_speed: float, lateral_offset: float = 0.0) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	var placed: RacerState = state.racers[0]
	_place(placed, s, lane, speed)
	placed.motion.mode = MotionState.Mode.AIRBORNE
	placed.motion.height = height
	placed.motion.vertical_speed = vertical_speed
	placed.motion.lateral += lateral_offset
	return Kit.write_state(simulation, state)


## Writes the racer on to a rail of the main route at `s`: grinding at the height and in the lane
## of the rail since the tick before.
static func put_on_rail(simulation: RaceSimulation, rail_id: int, s: float,
		speed: float) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	var placed: RacerState = state.racers[0]
	_place(placed, s, rail_lane(rail_id), speed)
	placed.motion.mode = MotionState.Mode.GRINDING
	placed.motion.height = rail_height(rail_id)
	placed.grind.rail_id = rail_id
	placed.grind.entry_tick = state.tick - 1
	return Kit.write_state(simulation, state)


static func _place(placed: RacerState, s: float, lane: int, speed: float) -> void:
	placed.motion.reset_to_lane(lane, lane_center(0, lane))
	placed.motion.route_id = 0
	placed.motion.s = s
	placed.motion.forward_speed = speed
	placed.stage_index = stage_at(s)
	placed.checkpoints_passed = placed.stage_index
	placed.grind.clear()
	placed.launch.clear()


static func rail_lane(rail_id: int) -> int:
	return A_LANE if rail_id == RAIL_A else (B_LANE if rail_id == RAIL_B else C_LANE)


static func rail_height(rail_id: int) -> float:
	return 0.0 if rail_id == RAIL_C else RAIL_HEIGHT


## The FLOW of the racer: its meter, its combo and a grace that lasts.
static func set_flow(simulation: RaceSimulation, meter: int, combo: int) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	state.racers[0].flow.meter = meter
	state.racers[0].flow.combo_count = combo
	state.racers[0].flow.grace_ticks_left = 600 if combo > 0 else 0
	return Kit.write_state(simulation, state)


## Steps the race one tick with the given bits pressed by the racer. Returns the events.
static func step(simulation: RaceSimulation, bits: int = 0) -> Array[RaceEvent]:
	var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), bits)]
	return simulation.step(inputs)


## Steps the race without input until an event of `type` is published, at most `limit` ticks.
## Returns every event of those ticks; the last tick stepped is the one of the event.
static func step_until(simulation: RaceSimulation, type: StringName,
		limit: int) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	for _tick: int in limit:
		var events: Array[RaceEvent] = step(simulation)
		all_events.append_array(events)
		if not Kit.events_of(events, type).is_empty():
			break
	return all_events


## The events of a type whose magnitude is `id` and whose first tag is `tag`.
static func tagged(events: Array[RaceEvent], type: StringName, id: int,
		tag: StringName) -> Array[RaceEvent]:
	var found: Array[RaceEvent] = []
	for event: RaceEvent in Kit.events_of(events, type):
		if (int(event.magnitude) == id and not event.context_tags.is_empty()
				and event.context_tags[0] == tag):
			found.append(event)
	return found


## The records of the skill log with an outcome of the rails (`rail_grind`, `route_transition`)
## for the opportunity `id`, oldest first.
static func records(simulation: RaceSimulation, outcome: StringName,
		id: int) -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.outcome == outcome and entry.opportunity_id == id:
			found.append(entry)
	return found


## The reasons of those records, oldest first, joined by a comma.
static func reasons(simulation: RaceSimulation, outcome: StringName, id: int) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in records(simulation, outcome, id):
		parts.append(String(entry.reason))
	return ",".join(parts)


## The tick of a jump from the ground, counted from 1 at the take-off, in which the racer first is
## not rising and passes the height band of a rail `rail_height` metres up, by the air step of the
## movement alone.
static func jump_snap_ticks(params: MovementParams, rail_height: float) -> int:
	var height: float = 0.0
	var vertical: float = params.jump_speed
	var ticks: int = 0
	while ticks < 100000:
		var start: float = height
		height += vertical * params.tick_seconds - params.gravity_height_step
		vertical -= params.gravity_speed_step
		ticks += 1
		if (vertical <= 0.0 and start >= rail_height - HEIGHT_TOLERANCE
				and height <= rail_height + HEIGHT_TOLERANCE):
			break
	return ticks


## Writes the racer on to the ground before rail A so that a jump in the next tick comes down
## over the middle of the entry volume of the rail.
static func put_before_rail_a(simulation: RaceSimulation, speed: float) -> Error:
	var params: MovementParams = simulation.get_params()
	var way: float = float(jump_snap_ticks(params, RAIL_HEIGHT)) * speed * params.tick_seconds
	return put_on_ground(simulation, A_ENTRY - way, A_LANE, speed)


## Plays the line of the fixture to the end of the race: the racer jumps on to rail A, moves across
## to rail B at the transfer, rides B over gate 0 and the gap to its end, and runs on through gate
## 1 to the finish. `pressed` receives the bits of every tick, and `hashes`, if `with_hashes`, the
## state hash after every tick. Returns every event.
static func play_line(simulation: RaceSimulation, speed: float, pressed: PackedInt32Array,
		hashes: PackedInt64Array, with_hashes: bool = false) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	if put_before_rail_a(simulation, speed) != OK:
		return all_events
	var probe: RacerState = RacerState.new()
	var transferred: bool = false
	var bits: int = InputFrame.JUMP_CONTEXT
	for _tick: int in LINE_LIMIT_TICKS:
		pressed.append(bits)
		all_events.append_array(step(simulation, bits))
		if with_hashes:
			hashes.append(simulation.state_hash())
		if simulation.get_phase() == RaceState.Phase.ENDED:
			break
		bits = 0
		simulation.copy_racer_to(0, probe)
		if (not transferred and probe.motion.mode == MotionState.Mode.GRINDING
				and probe.motion.s >= TRANSFER_S):
			bits = InputFrame.LANE_RIGHT
			transferred = true
	return all_events


## Plays a window of the fixture with a grind, a transfer and a hop: the racer jumps on to rail A,
## moves across to rail B at the transfer, hops off B at `HOP_S` and lands before the gap. The
## window ends with the tick of that landing. `pressed` receives the bits of every tick. Returns
## every event.
static func play_window(simulation: RaceSimulation, speed: float,
		pressed: PackedInt32Array) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	if put_before_rail_a(simulation, speed) != OK:
		return all_events
	var probe: RacerState = RacerState.new()
	var transferred: bool = false
	var hopped: bool = false
	var bits: int = InputFrame.JUMP_CONTEXT
	for _tick: int in LINE_LIMIT_TICKS:
		pressed.append(bits)
		all_events.append_array(step(simulation, bits))
		bits = 0
		simulation.copy_racer_to(0, probe)
		if hopped and probe.motion.mode == MotionState.Mode.GROUNDED:
			break
		if probe.motion.mode != MotionState.Mode.GRINDING:
			continue
		if not transferred and probe.motion.s >= TRANSFER_S:
			bits = InputFrame.LANE_RIGHT
			transferred = true
		elif (transferred and not hopped and probe.motion.s >= HOP_S
				and not probe.motion.is_changing_lane()):
			bits = InputFrame.JUMP_CONTEXT
			hopped = true
	return all_events


## Steps the race through the ticks `from` up to, not including, `to` of a list of pressed bits.
## Returns the events.
static func replay(simulation: RaceSimulation, pressed: PackedInt32Array, from: int,
		to: int) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	for index: int in range(from, to):
		all_events.append_array(step(simulation, pressed[index]))
	return all_events


## The types, magnitudes and first tags of events as one text per event, for a comparison.
static func event_texts(events: Array[RaceEvent]) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for event: RaceEvent in events:
		texts.append("%d %s %s %s" % [event.tick, event.type, event.magnitude,
				event.context_tags[0] if not event.context_tags.is_empty() else &""])
	return texts


## The ticks that a racer which leaves a surface `height` metres above the route surface with
## `vertical_speed` stays in the air, by the air step of the movement.
static func air_ticks(params: MovementParams, height: float, vertical_speed: float) -> int:
	var h: float = height
	var v: float = vertical_speed
	var ticks: int = 0
	while ticks < 100000:
		h += v * params.tick_seconds - params.gravity_height_step
		v -= params.gravity_speed_step
		ticks += 1
		if v <= 0.0 and h <= MovementIntegrator.LANDING_TOLERANCE:
			break
	return ticks
