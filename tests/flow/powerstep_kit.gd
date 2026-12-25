extends RefCounted
## Helper of the Powerstep suites (docs/FLOW_SYSTEM.md section 15; TD-049). Two courses: the
## fixture course of tests/flow/perfect_kit.gd (the full blocker of opportunity 12 at 60 m, then
## 60 m of clear track beside it), and the chain course: four full blockers 16 m apart in
## alternating lanes (opportunities 12, 23, 32 and 43), which the zigzag 2-3-2-3-2 dodges one
## after the other, less than 1.8 s apart at every speed of 12 to 18 m/s, with clear track after
## the last. A race of one racer at a steady speed is placed before the first blocker through a
## restore. `run` holds E, starts each dodge a given number of ticks before its last safe
## initiation by the formula of the tests (not by the code of the validator) and releases E after
## a given number of qualified transitions. Bound by path:
## `preload("res://tests/flow/powerstep_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const RATES: PackedInt32Array = [60, 120]
const SLOT: int = 0
const START_LANE: int = 2
const CHAIN_ROW_S: PackedFloat64Array = [60.0, 76.0, 92.0, 108.0]
const CHAIN_CELLS: PackedStringArray = ["..B..", "...B.", "..B..", "...B."]
## The blockers of the chain course in their order, and the lane that the zigzag dodges each
## into.
const CHAIN: PackedInt32Array = [12, 23, 32, 43]
const TARGETS: PackedInt32Array = [3, 2, 3, 2]
## The racer is placed this far before the near face of the first blocker: before its approach
## trigger (12 m), so that every tick of its challenge window lies ahead at every speed and rate.
const PLACE_AHEAD_M: float = 14.0
## The value of `lead_of` once the front of the racer has passed the near face.
const PASSED: int = -1000000
const NO_TICK: int = -1


## The chain course with its opportunities, derived by the authoring rules.
static func chain_course() -> RaceCourse:
	var course: RaceCourse = Kit.load_open_course(PackedFloat64Array([250.0, 400.0]), 600.0)
	course.row_s = CHAIN_ROW_S.duplicate()
	course.row_cells = CHAIN_CELLS.duplicate()
	course.opportunity_set = PerfectKit.opportunity_set_of(course)
	return course


## A race of one racer at the steady speed `speed` on `course`, with the FLOW tunables (null:
## the data file), placed in the start lane `PLACE_AHEAD_M` before the near face of blocker 12
## at racing tick `PerfectKit.FIRST_TICK`. Keys: `simulation`, `placed` (its snapshot),
## `course`, `rate`, `speed`, `params`, `config` (the tick settings), `flow` (the FLOW tunables
## of the race), `economy` (an economy of the same tunables and rate, for its tick counts), `s0`.
static func setup(course: RaceCourse, rate: int, speed: float,
		flow_config: FlowConfig = null) -> Dictionary:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([SLOT]))
	race_setup.course = course
	race_setup.speed_scales = PackedFloat64Array([speed / race_setup.movement.base_speed_mps])
	var used: FlowConfig = flow_config if flow_config != null else FlowKit.config()
	race_setup.flow = used
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var s0: float = PerfectKit.proxy_of(course, CHAIN[0]).s_min - PLACE_AHEAD_M
	PerfectKit.place(simulation, course, s0, START_LANE, speed, PerfectKit.FIRST_TICK, 0)
	return {
		"simulation": simulation, "placed": simulation.snapshot(), "course": course,
		"rate": rate, "speed": speed, "params": simulation.get_params(),
		"config": race_setup.config, "flow": used,
		"economy": FlowEconomy.new(used, race_setup.config, Kit.RACE_ID), "s0": s0,
	}


## The last safe initiation of a dodge out of a blocker that does not move, as ticks from now,
## for a racer at `s` that runs at `speed` held constant: the formula of
## tests/flow/perfect_kit.gd (`last_safe`) in closed form. `PASSED` once the front of the racer
## is at or beyond the near face.
static func lead_of(proxy: CollisionProxy, params: MovementParams, s: float,
		speed: float) -> int:
	var step: float = speed * params.tick_seconds
	var front: float = s + 0.5 * params.racer_length
	if step <= 0.0 or front >= proxy.s_min:
		return PASSED
	return floori((proxy.s_min - front) / step
			- PerfectKit.lateral_clear_ticks(proxy, params))


## Plays the race of `approach` from its current state, at most `limit` ticks. The blockers of
## `CHAIN` are dodged in their order into `TARGETS`: blocker i in the first tick in which its
## last safe initiation by `lead_of` is at most `leads[i]` ticks away (`leads` may be shorter
## than `CHAIN`: the blockers beyond it are not dodged). E is held from the first tick (if
## `hold`) until the release: `release_delay` ticks (at least 1) after the tick of the
## `release_after`-th `powerstep_qualified` event; no release if `release_after` is 0 or less.
## The run ends `after_release` ticks after the release tick. Every tick also presses `extra`.
## Returns `events`, the race ticks `qualified` of the qualified transitions, `release` (the
## race tick of the release, or `NO_TICK`) and `presses` (the race tick of each dodge).
static func run(approach: Dictionary, leads: PackedInt32Array, release_after: int,
		release_delay: int, after_release: int, limit: int, hold: bool = true,
		extra: int = 0) -> Dictionary:
	var simulation: RaceSimulation = approach["simulation"]
	var course: RaceCourse = approach["course"]
	var params: MovementParams = simulation.get_params()
	var proxies: Array[CollisionProxy] = []
	for index: int in leads.size():
		proxies.append(PerfectKit.proxy_of(course, CHAIN[index]))
	var racer: RacerState = RacerState.new()
	var next: int = 0
	var qualified: PackedInt64Array = PackedInt64Array()
	var presses: PackedInt64Array = PackedInt64Array()
	var release: int = NO_TICK
	var events: Array[RaceEvent] = []
	var inputs: Array[InputFrame] = [null]
	for index: int in limit:
		var tick: int = simulation.get_tick()
		if release != NO_TICK and tick >= release + after_release:
			break
		simulation.copy_racer_to(SLOT, racer)
		var pressed: int = extra
		var motion: MotionState = racer.motion
		while next < proxies.size():
			var lead: int = lead_of(proxies[next], params, motion.s, motion.forward_speed)
			if lead == PASSED:
				next += 1
				continue
			if lead <= leads[next] and not motion.is_changing_lane():
				pressed |= (InputFrame.LANE_RIGHT if TARGETS[next] > motion.lane_to
						else InputFrame.LANE_LEFT)
				presses.append(tick)
				next += 1
			break
		var down: bool = hold and (release == NO_TICK or tick < release)
		inputs[0] = InputFrame.create(tick, pressed, InputFrame.POWERSTEP if down else 0)
		var stepped: Array[RaceEvent] = simulation.step(inputs)
		for event: RaceEvent in stepped:
			if event.type == RaceEvents.POWERSTEP_QUALIFIED:
				qualified.append(event.tick)
				if qualified.size() == release_after:
					release = event.tick + maxi(1, release_delay)
		events.append_array(stepped)
	return {"events": events, "qualified": qualified, "release": release, "presses": presses}


## Steps the race `count` ticks with E held in the ticks before the offset `held_until`
## (offsets from now), pressing `presses[offset]` (int to int) in a tick. Returns the events.
static func play(simulation: RaceSimulation, count: int, presses: Dictionary,
		held_until: int) -> Array[RaceEvent]:
	var events: Array[RaceEvent] = []
	var inputs: Array[InputFrame] = [null]
	for offset: int in count:
		var pressed: int = presses.get(offset, 0)
		var held: int = InputFrame.POWERSTEP if offset < held_until else 0
		inputs[0] = InputFrame.create(simulation.get_tick(), pressed, held)
		events.append_array(simulation.step(inputs))
	return events


## The Powerstep records of the validator in the skill log, in their order.
static func powerstep_records(simulation: RaceSimulation) -> Array[SkillLogEntry]:
	return FlowKit.records(simulation, SkillActionValidator.OUTCOME_POWERSTEP)


## The reasons of records, in their order.
static func reasons(records: Array[SkillLogEntry]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for record: SkillLogEntry in records:
		found.append(String(record.reason))
	return found


## The Powerstep state of the racer after the last step.
static func powerstep(simulation: RaceSimulation) -> PowerstepState:
	return FlowKit.racer(simulation).flow.powerstep


## Puts a Powerstep state into the racer through a restore: a chain of `chain` transitions whose
## last one qualified in race tick `last_tick` on `last_id` (none if `chain` is 0), and a
## mini-turbo of `tier` with `turbo_ticks` to go (none if 0). Returns the error of the restore.
static func set_powerstep(simulation: RaceSimulation, chain: int, last_tick: int,
		last_id: int, tier: int = 0, turbo_ticks: int = 0, held: bool = false,
		meter: int = -1) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	var powerstep_state: PowerstepState = state.racers[0].flow.powerstep
	powerstep_state.chain_count = chain
	powerstep_state.charge = mini(chain, 3)
	powerstep_state.last_qualified_tick = last_tick if chain > 0 else PowerstepState.NONE
	powerstep_state.last_qualified_id = last_id if chain > 0 else PowerstepState.NONE
	powerstep_state.turbo_tier = tier
	powerstep_state.turbo_ticks_left = turbo_ticks if tier > 0 else 0
	powerstep_state.lockout_ticks_left = 0
	powerstep_state.modifier_held = held
	if meter >= 0:
		state.racers[0].flow.meter = meter
	return Kit.write_state(simulation, state)
