extends RefCounted
## Helper of the suites of the marked launch (docs/FLOW_SYSTEM.md section 16; TD-050): a race of
## one racer at a steady speed placed before the ramp of the greybox course or of a fixture course,
## the take-off found by stepping, the windows by the formulas of 01 (not by the code of the
## judge), presses at race ticks and the records of the launch in the skill log. Bound by path:
## `preload("res://tests/flow/launch_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const RATES: PackedInt32Array = [60, 120]
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const SLOT: int = 0
## 01 "Perfect actions": the trick window, the landing window and their base FLOW; 01 "FLOW
## economy": the launch group cap and the per-hazard cap.
const TRICK_SECONDS: float = 0.30
const LANDING_SECONDS: float = 0.15
const TRICK_FLOW: int = 10
const LANDING_FLOW: int = 15
const LAUNCH_CAP: int = 25
const GROUP_CAP: int = 40
## TD-050: the share of the forward speed that a landing on the eligible surface keeps without a
## perfect landing.
const PENALTY_FACTOR: float = 0.85
## The ids of the launch of the greybox course.
const GREYBOX_TRICK: int = 1001
const GREYBOX_LANDING: int = 1002
const GREYBOX_GROUP: int = 1000
## The fixture launch: a ramp in the middle lane of an open course, its landing surface over every
## lane.
const FIXTURE_TRICK: int = 501
const FIXTURE_LANDING: int = 502
const FIXTURE_GROUP: int = 500
const FIXTURE_LANE: int = 2
const FIXTURE_RAMP_START: float = 100.0
const FIXTURE_LIP: float = 106.0
## A racer is placed this far before the start of the ramp (clear of the blocker of row 620 of
## the greybox course at both speeds).
const LEAD_M: float = 10.0
## The racing tick at which the racer is placed.
const PLACE_TICK: int = 5
## Ticks that a run goes on after the launch closed, at most.
const LIMIT_SECONDS: float = 4.0


## The greybox course as the data holds it.
static func greybox() -> RaceCourse:
	return Kit.load_course()


## An open course of 600 m with the fixture launch: trick offset `offset_seconds`, landing
## surface from `landing_from` to 160 m. `rows` and `cells` place hazards.
static func fixture(offset_seconds: float = 0.05, landing_from: float = FIXTURE_LIP,
		rows: PackedFloat64Array = PackedFloat64Array(),
		cells: PackedStringArray = PackedStringArray()) -> RaceCourse:
	var course: RaceCourse = Kit.load_open_course(PackedFloat64Array([250.0, 400.0]), 600.0)
	course.row_s = rows
	course.row_cells = cells
	var ramp: LaunchRamp = LaunchRamp.new()
	ramp.id = FIXTURE_TRICK
	ramp.lanes = PackedInt32Array([FIXTURE_LANE])
	ramp.start_s = FIXTURE_RAMP_START
	ramp.lip_s = FIXTURE_LIP
	ramp.lip_height_m = 0.8
	ramp.launch_speed_mps = 10.0
	var launch: LaunchOpportunity = LaunchOpportunity.new()
	launch.ramp = ramp
	launch.landing_id = FIXTURE_LANDING
	launch.landing_lanes = PackedInt32Array([0, 1, 2, 3, 4])
	launch.landing_start_s = landing_from
	launch.landing_end_s = 160.0
	launch.trick_offset_seconds = offset_seconds
	launch.group_id = FIXTURE_GROUP
	var opportunity_set: SkillOpportunitySet = SkillOpportunitySet.new()
	opportunity_set.course_id = course.course_id
	var launches: Array[LaunchOpportunity] = [launch]
	opportunity_set.launches = launches
	course.opportunity_set = opportunity_set
	return course


static func launch_of(course: RaceCourse) -> LaunchOpportunity:
	return course.opportunity_set.launches[0]


## A race of slot 0 on `course` at the steady speed `speed`, its racer placed `LEAD_M` before the
## ramp in `lane` (the lane of the ramp if negative) with `meter` FLOW and `combo` qualifying
## events. Null if the set-up or the placement fails.
static func race_before_ramp(rate: int, speed: float, course: RaceCourse, lane: int = -1,
		meter: int = 0, combo: int = 0) -> RaceSimulation:
	var simulation: RaceSimulation = PerfectKit.race(rate, speed, course)
	if simulation == null:
		return null
	var ramp: LaunchRamp = launch_of(course).ramp
	var placed_lane: int = lane if lane >= 0 else ramp.lanes[0]
	if PerfectKit.place(simulation, course, ramp.start_s - LEAD_M, placed_lane, speed,
			PLACE_TICK, meter) != OK:
		return null
	if combo > 0:
		var state: RaceState = Kit.read_state(simulation)
		state.racers[0].flow.combo_count = combo
		state.racers[0].flow.grace_ticks_left = 100000
		if Kit.write_state(simulation, state) != OK:
			return null
	return simulation


## Steps the race without input until the launch of its racer is open. Returns the launch (a
## copy; NONE fields if it did not open within `limit_ticks`).
static func step_to_take_off(simulation: RaceSimulation, limit_ticks: int) -> LaunchState:
	var no_inputs: Array[InputFrame] = []
	for index: int in limit_ticks:
		simulation.step(no_inputs)
		var launch: LaunchState = launch_now(simulation)
		if launch.is_open():
			return launch
	return LaunchState.new()


## A copy of the launch of the racer.
static func launch_now(simulation: RaceSimulation) -> LaunchState:
	var copy: LaunchState = LaunchState.new()
	copy.copy_from(Kit.read_state(simulation).racers[0].launch)
	return copy


static func motion_now(simulation: RaceSimulation) -> MotionState:
	return Kit.read_state(simulation).racers[0].motion


## The windows of a launch that took off in race tick `take_off`, by 01 and the formula of the
## integrator's air step (`contact` is computed here, not read from the judge): `trick_first`,
## `trick_last`, `landing_first`, `landing_last` (the contact tick), as race ticks.
static func windows(rate: int, take_off: int, launch: LaunchOpportunity,
		motion_after_take_off: MotionState) -> Dictionary:
	var config: SimulationConfig = Kit.load_simulation(rate)
	var params: MovementParams = PerfectKit.params_of(rate)
	var offset: int = config.seconds_to_ticks(launch.trick_offset_seconds)
	var trick: int = config.seconds_to_ticks(TRICK_SECONDS)
	var landing: int = config.seconds_to_ticks(LANDING_SECONDS)
	var contact: int = contact_tick(params, take_off, motion_after_take_off.height,
			motion_after_take_off.vertical_speed)
	return {
		"trick_first": take_off + offset, "trick_last": take_off + offset + trick - 1,
		"landing_first": contact - landing + 1, "landing_last": contact, "contact": contact,
		"trick_ticks": trick, "landing_ticks": landing, "offset": offset,
	}


## The tick in which a racer in the air after tick `tick` comes down on the route surface: the
## first tick whose end height lies at or below it while it falls (the air step of the
## integrator, written out here).
static func contact_tick(params: MovementParams, tick: int, height: float, speed: float) -> int:
	var h: float = height
	var v: float = speed
	for ahead: int in range(1, 100000):
		var start: float = h
		h += v * params.tick_seconds - params.gravity_height_step
		v -= params.gravity_speed_step
		if v <= 0.0 and start >= 0.0 and h <= MovementIntegrator.LANDING_TOLERANCE:
			return tick + ahead
	return -1


## Steps the race with the presses of `presses` (race tick -> bits) until the launch has closed
## and `after` more ticks have passed, at most `LIMIT_SECONDS`. Returns the events, the ticks in
## which the racer was harmed (`harm`), and the meter before each step (`meters`).
static func fly(simulation: RaceSimulation, presses: Dictionary, after: int = 1) -> Dictionary:
	var events: Array[RaceEvent] = []
	var meters: PackedInt32Array = PackedInt32Array()
	var limit: int = roundi(LIMIT_SECONDS * float(PerfectKit.params_of(60).ticks_per_second)) * 2
	var closed_at: int = -1
	for index: int in limit:
		var tick: int = simulation.get_tick()
		meters.append(Kit.read_state(simulation).racers[0].flow.meter)
		var inputs: Array[InputFrame] = [InputFrame.create(tick, presses.get(tick, 0))]
		events.append_array(simulation.step(inputs))
		if closed_at < 0 and not launch_now(simulation).is_open():
			closed_at = tick
		if closed_at >= 0 and tick >= closed_at + after:
			break
	return {"events": events, "meters": meters, "closed_at": closed_at}


## The records of the launch in the skill log (outcomes `trick`, `perfect_landing`,
## `landing_penalty`), in their order.
static func records(simulation: RaceSimulation) -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.outcome in [SkillActionValidator.OUTCOME_TRICK,
				SkillActionValidator.OUTCOME_PERFECT_LANDING,
				SkillActionValidator.OUTCOME_LANDING_PENALTY]:
			found.append(entry)
	return found


## The records with an outcome, and a reason if given.
static func records_of(simulation: RaceSimulation, outcome: StringName,
		reason: StringName = &"") -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for entry: SkillLogEntry in records(simulation):
		if entry.outcome == outcome and (reason == &"" or entry.reason == reason):
			found.append(entry)
	return found


## The FLOW that the records of the launch paid.
static func paid(simulation: RaceSimulation) -> int:
	var total: int = 0
	for entry: SkillLogEntry in records(simulation):
		total += entry.flow_change
	return total


## The `perfect_action` events with a tag.
static func perfect_events(events: Array[RaceEvent], tag: StringName) -> Array[RaceEvent]:
	var found: Array[RaceEvent] = []
	for event: RaceEvent in Kit.events_of(events, RaceEvents.PERFECT_ACTION):
		if event.context_tags.has(tag):
			found.append(event)
	return found
