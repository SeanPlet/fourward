extends RefCounted
## Helper of the suites of the perfect dodge and the perfect slide (docs/FLOW_SYSTEM.md section 14;
## TD-048): a fixture course with a full blocker, an overhead sign and a scheduled blocker, a race
## of one racer at a steady speed, a racer placed by restore, the last safe initiation by the
## formula of the tests (not by the code of the validator), and the sweep of one action by the
## movement integrator on a field of the proxies of one opportunity. Bound by path:
## `preload("res://tests/flow/perfect_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const Author := preload("res://tests/flow/opportunity_author.gd")

const RATES: PackedInt32Array = [60, 120]
const SLOT: int = 0
## 01 "Perfect actions": the perfect window.
const WINDOW_SECONDS: float = 0.20
## The fixture course: a full blocker (opportunity 12), an overhead sign (22) and the scheduled
## blocker of the greybox course (32), each in the middle lane with both lanes beside it free.
const FIXTURE_ROW_S: PackedFloat64Array = [60.0, 120.0, 200.0]
const FIXTURE_CELLS: PackedStringArray = ["..B..", "..O..", "..T.."]
const BLOCKER: int = 12
const OVERHEAD: int = 22
const TRAIN: int = 32
const MIDDLE_LANE: int = 2
## The share of a tick by which every computed meeting misses a tick boundary.
const OFFSET: float = 0.37
## The racing tick at which a placed racer stands on a fixture course without a moving proxy.
const FIRST_TICK: int = 5
## Ticks after the start of its schedule at which a racer is placed before the scheduled blocker.
const SCHEDULE_LEAD: int = 5


## The fixture course with its opportunities, derived by the authoring rules.
static func fixture_course() -> RaceCourse:
	var course: RaceCourse = Kit.load_open_course(PackedFloat64Array([250.0, 400.0]), 600.0)
	course.row_s = FIXTURE_ROW_S.duplicate()
	course.row_cells = FIXTURE_CELLS.duplicate()
	course.opportunity_set = opportunity_set_of(course)
	return course


static func opportunity_set_of(course: RaceCourse) -> SkillOpportunitySet:
	var opportunity_set: SkillOpportunitySet = SkillOpportunitySet.new()
	opportunity_set.course_id = course.course_id
	opportunity_set.opportunities = Author.derive(course)
	return opportunity_set


## A race of slot 0 on `course` at the steady speed `speed` (the base speed times the speed scale
## of the set-up), through its countdown and its first racing tick.
static func race(rate: int, speed: float, course: RaceCourse) -> RaceSimulation:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([SLOT]))
	race_setup.course = course
	race_setup.speed_scales = PackedFloat64Array([speed / race_setup.movement.base_speed_mps])
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation != null:
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 1)
	return simulation


static func params_of(rate: int) -> MovementParams:
	return MovementParams.new(Kit.load_movement(), Kit.load_simulation(rate))


## One approach of an opportunity of `course` (in the middle lane): a race at `speed` whose racer
## is placed so that the last safe initiation by the formula lies the window plus two ticks
## ahead (`lead` plus two ticks if `lead` is not negative), with `meter` FLOW. Keys:
## `simulation`, `placed` (its snapshot), `opportunity`, `course`, `speed`, `s0`,
## `tick0` (the racing tick of the place), `step` (metres per tick), `window`, `last` (the last
## safe initiation, ticks after `tick0`), `clearance` (the tick after `tick0` that reaches the
## clearance boundary), `origin` (the race tick of `tick0`) and `press`.
static func approach(course: RaceCourse, rate: int, speed: float, opportunity_id: int,
		meter: int = 0, lead: int = -1) -> Dictionary:
	var config: SimulationConfig = Kit.load_simulation(rate)
	var params: MovementParams = params_of(rate)
	var window: int = config.seconds_to_ticks(WINDOW_SECONDS)
	var ahead: int = lead if lead >= 0 else window
	var proxy: CollisionProxy = proxy_of(course, opportunity_id)
	var opportunity: SkillOpportunity = opportunity_of(course, opportunity_id)
	var step: float = speed * params.tick_seconds
	var half_length: float = 0.5 * params.racer_length
	var clear: float = (0.0 if opportunity.action == SkillOpportunity.Action.SLIDE
			else lateral_clear_ticks(proxy, params))
	var tick0: int = FIRST_TICK
	if proxy.schedule != null:
		tick0 = proxy.schedule.start_tick(config) + SCHEDULE_LEAD
	var s0: float = start_for_entry(proxy, config, float(ahead + 2) + clear + OFFSET, step,
			tick0, half_length)
	var simulation: RaceSimulation = race(rate, speed, course)
	place(simulation, course, s0, MIDDLE_LANE, speed, tick0, meter)
	return {
		"simulation": simulation, "placed": simulation.snapshot(), "opportunity": opportunity,
		"course": course, "speed": speed, "s0": s0, "tick0": tick0, "step": step, "window": window,
		"last": last_safe(proxy, params, config, opportunity.action, s0, step, tick0),
		"clearance": clearance_tick(opportunity.clearance_s, s0, step, half_length),
		"origin": simulation.get_start_tick() + tick0, "press": press_of(opportunity, MIDDLE_LANE),
	}


## Puts the racer on the ground in the centre of `lane` at `s`, running at `speed`, at the start of
## racing tick `racing_tick`, in the stage of `s`, with `meter` FLOW (its meter as it is if
## `meter` is negative) and its other FLOW and its skill attempts kept.
static func place(simulation: RaceSimulation, course: RaceCourse, s: float, lane: int,
		speed: float, racing_tick: int, meter: int = -1) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	state.tick = state.start_tick + racing_tick
	var racer: RacerState = state.racers[0]
	var motion: MotionState = MotionState.new()
	motion.route_id = racer.motion.route_id
	motion.s = s
	motion.lateral = course.lane_center(lane)
	motion.lane_from = lane
	motion.lane_to = lane
	motion.forward_speed = speed
	racer.motion = motion
	var stage: int = 0
	while stage < course.checkpoints.size() and course.checkpoints[stage] <= s:
		stage += 1
	racer.stage_index = stage
	racer.checkpoints_passed = stage
	if meter >= 0:
		racer.flow.meter = meter
	return Kit.write_state(simulation, state)


static func proxy_of(course: RaceCourse, proxy_id: int) -> CollisionProxy:
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.id == proxy_id:
			return proxy
	return null


static func opportunity_of(course: RaceCourse, opportunity_id: int) -> SkillOpportunity:
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		if opportunity.id == opportunity_id:
			return opportunity
	return null


## The near face of a proxy along the route at the start of racing tick `tick`, by the schedule
## of 01 and TD-031 as the tests read it: at rest until the tick of its start, then one share of
## its displacement more per tick of its way, back again when it returns.
static func near_face(proxy: CollisionProxy, simulation: SimulationConfig, tick: int) -> float:
	var schedule: ProxySchedule = proxy.schedule
	if schedule == null:
		return proxy.s_min
	var rate: float = float(simulation.ticks_per_second)
	var start: int = maxi(0, roundi(schedule.start_seconds * rate))
	var way: int = maxi(1, roundi(schedule.travel_seconds * rate))
	var elapsed: int = maxi(0, tick - start)
	var share: float = minf(1.0, float(elapsed) / float(way))
	if schedule.returns:
		var phase: int = elapsed % (2 * way)
		share = float(mini(phase, 2 * way - phase)) / float(way)
	return proxy.s_min + schedule.delta_s * share


## When the front of a racer that is at `s0` at the start of racing tick `tick0` and runs
## `step` metres per tick first passes the near face of the proxy, in ticks after `tick0`; both
## move in a straight line within a tick. -1 if not within `limit` ticks.
static func entry_ticks(proxy: CollisionProxy, simulation: SimulationConfig, s0: float,
		step: float, tick0: int, half_length: float, limit: int) -> float:
	for k: int in limit:
		var gap0: float = near_face(proxy, simulation, tick0 + k) - (s0 + half_length + step * k)
		var gap1: float = (near_face(proxy, simulation, tick0 + k + 1)
				- (s0 + half_length + step * (k + 1)))
		if gap0 > 0.0 and gap1 <= 0.0:
			return float(k) + gap0 / (gap0 - gap1)
	return -1.0


## The ticks from its start that a lane change needs to carry the racer volume out of the lateral
## reach of a proxy that stands centred on the lane: the lane change moves one lane width in
## `lane_change_ticks` at a steady rate (01 "Baseline movement").
static func lateral_clear_ticks(proxy: CollisionProxy, params: MovementParams) -> float:
	var reach: float = 0.5 * (proxy.lateral_max - proxy.lateral_min) + 0.5 * params.racer_width
	return reach / params.lane_width * float(params.lane_change_ticks)


## The last safe initiation by the formula of the tests (01 "Perfect actions"), in ticks after
## `tick0`: for a dodge, the last start whose lane change has left the lateral reach of the
## blocker when the front of the racer meets its near face; for a slide, the last start that is
## low in the tick of that meeting (a slide is low from its first tick on).
static func last_safe(proxy: CollisionProxy, params: MovementParams,
		simulation: SimulationConfig, action: SkillOpportunity.Action, s0: float, step: float,
		tick0: int) -> int:
	var entry: float = entry_ticks(proxy, simulation, s0, step, tick0, 0.5 * params.racer_length,
			100000)
	if entry < 0.0:
		return -1
	if action == SkillOpportunity.Action.SLIDE:
		return floori(entry)
	return floori(entry - lateral_clear_ticks(proxy, params))


## The place at the start of racing tick `tick0` from which the front of a racer that runs `step`
## metres per tick meets the near face `entry` ticks later, while the face moves at a steady rate.
static func start_for_entry(proxy: CollisionProxy, simulation: SimulationConfig, entry: float,
		step: float, tick0: int, half_length: float) -> float:
	var face: float = near_face(proxy, simulation, tick0)
	var face_step: float = near_face(proxy, simulation, tick0 + 1) - face
	return face - half_length - (step - face_step) * entry


## The tick, after `tick0`, at whose end the rear of the racer first reaches `clearance_s`.
static func clearance_tick(clearance_s: float, s0: float, step: float, half_length: float) -> int:
	return ceili((clearance_s + half_length - s0) / step) - 1


## The (lane, target lane) pairs of the actions of an opportunity: a slide in each of its lanes
## (its own lane as the target); a dodge from each lane of the hazard into each target lane next
## to it.
static func lane_pairs(opportunity: SkillOpportunity) -> Array[Vector2i]:
	var pairs: Array[Vector2i] = []
	for lane: int in opportunity.lanes:
		if opportunity.action == SkillOpportunity.Action.SLIDE:
			pairs.append(Vector2i(lane, lane))
			continue
		for target: int in opportunity.target_lanes:
			if absi(target - lane) == 1:
				pairs.append(Vector2i(lane, target))
	return pairs


## The press that starts the action of an opportunity from `lane` (a dodge: towards
## `target_lane`, or towards the first of its target lanes if `target_lane` is negative).
static func press_of(opportunity: SkillOpportunity, lane: int, target_lane: int = -1) -> int:
	if opportunity.action == SkillOpportunity.Action.SLIDE:
		return InputFrame.SLIDE
	var target: int = target_lane if target_lane >= 0 else opportunity.target_lanes[0]
	return InputFrame.LANE_RIGHT if target > lane else InputFrame.LANE_LEFT


## Steps the race `count` ticks; `presses` maps a tick offset (int) to the press of that tick
## (int).
static func play(simulation: RaceSimulation, count: int, presses: Dictionary) -> Array[RaceEvent]:
	var events: Array[RaceEvent] = []
	for offset: int in count:
		var pressed: int = presses.get(offset, 0)
		var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), pressed)]
		events.append_array(simulation.step(inputs))
	return events


## The records of the validator in the skill log, in their order.
static func perfect_records(simulation: RaceSimulation) -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for entry: SkillLogEntry in simulation.get_skill_log():
		if SkillActionValidator.OUTCOMES.has(entry.outcome):
			found.append(entry)
	return found


## Runs one action by the movement integrator on `field` from the place of `place`: the press of
## the action (a dodge: towards `target_lane`, as `press_of`) in the tick `start` ticks after
## `tick0`, then no input until the rear of the racer is past the clearance boundary. Returns the
## movement events of all ticks together.
static func sweep(opportunity: SkillOpportunity, field: HazardField, params: MovementParams,
		s0: float, lane: int, speed: float, tick0: int, start: int,
		target_lane: int = -1) -> int:
	var integrator: MovementIntegrator = MovementIntegrator.new(params)
	var motion: MotionState = MotionState.new()
	motion.route_id = opportunity.route_id
	motion.s = s0
	motion.lateral = params.lane_center(lane)
	motion.lane_from = lane
	motion.lane_to = lane
	motion.forward_speed = speed
	var anchors: Array[RecoveryAnchor] = []
	var press: int = press_of(opportunity, lane, target_lane)
	var bits: int = 0
	var tick: int = 0
	var limit: int = start + 20 * params.ticks_per_second
	while motion.s - 0.5 * params.racer_length < opportunity.clearance_s and tick < limit:
		var input: InputFrame = InputFrame.create(tick0 + tick, press if tick == start else 0)
		bits |= integrator.step_on_course(motion, input, speed / params.base_speed, tick0 + tick,
				field, anchors, null)
		tick += 1
	return bits


## A field of the proxies of one opportunity alone.
static func field_of(course: RaceCourse, opportunity: SkillOpportunity,
		simulation: SimulationConfig) -> HazardField:
	var proxies: Array[CollisionProxy] = []
	for proxy: CollisionProxy in course.build_proxies():
		if opportunity.proxy_ids.has(proxy.id):
			proxies.append(proxy)
	return HazardField.new(proxies, simulation)
