extends RefCounted
## The scenarios of the skill guards (docs/plans/PHASE_02.md section 4.1, E1 to E5;
## docs/FLOW_SYSTEM.md section 17), shared by the suites `tests/flow/test_skill_guard_*.gd` and the
## guard tool `tests/flow/skill_guards.gd`, so that both apply the same definitions to the same
## runs. A run on clear track places one racer at a steady speed on the open fixture course
## (`tests/flow/fixtures/guard_course.gd`) or on the clear stretches of the greybox course, where
## no proxy, opportunity or ramp lies, and puts it back to the start of the next clear stretch
## before it could reach one. Every reward is decided by `RaceSimulation.step`; a run counts the
## FLOW events of every tick (each grant, combo step and qualified transition publishes one), so a
## full skill log cannot hide one. Bound by path: `preload("res://tests/flow/guard_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")
const GuardCourse := preload("res://tests/flow/fixtures/guard_course.gd")

const RATES: PackedInt32Array = [60, 120]
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
const OPEN_FIXTURE: String = "open_fixture"
const GREYBOX: String = "greybox"
const COURSES: PackedStringArray = [OPEN_FIXTURE, GREYBOX]
## Plan section 4.1 E1: at least 10 s of race time; 01 "Acceptance tests" bullet 4: spam on flat
## track for 10 s.
const CLEAR_SECONDS: float = 10.0
const SLOT: int = 0
const START_LANE: int = 2
## A clear stretch keeps this much room to the nearest proxy, opportunity or ramp, and is at least
## this long. A racer is put back once it is less than `MARGIN_M` from the end of its stretch.
const MARGIN_M: float = 1.0
const MIN_STRETCH_M: float = 10.0
## The racing tick at which a run starts.
const FIRST_TICK: int = 5
const PASS: String = "pass"
## The actions of the spam of E2: JUMP, JUMP_CONTEXT, SLIDE, BOOST and E.
const SPAM_ACTIONS: Dictionary[String, int] = {
	"jump": InputFrame.JUMP, "jump_context": InputFrame.JUMP_CONTEXT, "slide": InputFrame.SLIDE,
	"boost": InputFrame.BOOST, "e": InputFrame.POWERSTEP,
}
## The record that the skill log keeps for each press of a spam scenario on clear track: none for
## a jump or a slide that meets no opportunity, a refusal for BOOST below 40 FLOW, an empty chain
## for a release of E (docs/FLOW_SYSTEM.md sections 5, 10 and 15.5).
const SPAM_RECORDS: Dictionary[String, String] = {
	"jump": "", "jump_context": "", "slide": "", "boost": "refused/not_enough_flow",
	"e": "powerstep_cashout/empty_chain",
}
## E2 across the marked launch: JUMP_CONTEXT in every tick or at seeded intervals, or JUMP in
## every tick, from `LaunchKit.LEAD_M` before the ramp, and JUMP_CONTEXT in every tick from the
## tick after the take-off. A run ends `FLIGHT_SECONDS` of way beyond the lip, where every flight
## from the lip has come down (it lasts under one second).
const LAUNCH_PATTERNS: PackedStringArray = [
	"jump_context_every_tick", "jump_context_seeded", "jump_every_tick",
	"jump_context_every_tick_from_take_off",
]
const FLIGHT_SECONDS: float = 1.5
## 01 "FLOW economy": the base cap of a launch group; at combo 0 its multiplier is 1.
const LAUNCH_CAP: int = 25
## The grant of the injected failure of the guard tool: an opportunity id that no course has, and
## the base FLOW of a perfect action.
const INJECTED_OPPORTUNITY: int = 9999
const INJECTED_FLOW: int = 15


## The facts of one run that the definitions judge, and its verdict.
class Run extends RefCounted:
	var scenario: String = ""
	var course: String = ""
	var rate: int = 0
	var speed: float = 0.0
	var seeds: PackedInt64Array = PackedInt64Array()
	var ticks: int = 0
	var seconds: float = 0.0
	## Sums and counts of the FLOW events of every tick of the run.
	var flow_granted: int = 0
	var grants: int = 0
	var perfect: int = 0
	var qualified: int = 0
	var combo_steps: int = 0
	var harms: int = 0
	var placements: int = 0
	var lane_changes: int = 0
	## Ticks with a press, and the `perfect_action` events of a trick and of a perfect landing.
	var presses: int = 0
	var tricks: int = 0
	var landings: int = 0
	## The records of the skill log (with the ones that a full log dropped), and the kept ones by
	## "outcome/reason".
	var records: int = 0
	var reasons: Dictionary[String, int] = {}
	## The FLOW state of the racer after the run.
	var meter: int = 0
	var combo: int = 0
	var charge: int = 0
	var chain: int = 0
	var ledger: int = 0
	var attempts: int = 0
	var speed_after: float = 0.0
	var bound: int = 0
	## Facts that only some scenarios have (E3 to E5, G3), by name.
	var facts: Dictionary = {}
	var verdict: String = PASS

	func line() -> Dictionary:
		return {
			"scenario": scenario, "course": course, "rate": rate, "speed": speed,
			"seeds": Array(seeds), "seconds": seconds, "ticks": ticks,
			"flow_granted": flow_granted, "combo": combo, "charge": charge, "grants": grants,
			"perfect": perfect, "qualified": qualified, "combo_steps": combo_steps,
			"meter": meter, "chain": chain, "ledger": ledger, "attempts": attempts,
			"lane_changes": lane_changes, "harms": harms, "placements": placements,
			"presses": presses, "tricks": tricks, "landings": landings, "records": records,
			"reasons": reasons, "facts": facts, "bound": bound, "verdict": verdict,
		}


## A race placed at its start for a run, made once per course, rate and speed and put back by a
## restore before each run: the set-up of a race costs more than a run of a few seconds. Tests
## read these races and their courses and never change them but through a run.
class PlacedRace extends RefCounted:
	var simulation: RaceSimulation = null
	var course: RaceCourse = null
	var stretches: Array[PackedFloat64Array] = []
	## The bytes of the race at its start, and (races before a ramp) after its take-off.
	var placed: PackedByteArray = PackedByteArray()
	var take_off: PackedByteArray = PackedByteArray()


static var _courses: Dictionary[String, RaceCourse] = {}
static var _clear_races: Dictionary[String, PlacedRace] = {}
static var _launch_races: Dictionary[String, PlacedRace] = {}


## The course of a name of `COURSES`, built once; callers do not change it.
static func course_of(course_name: String) -> RaceCourse:
	if not _courses.has(course_name):
		_courses[course_name] = (GuardCourse.build() if course_name == OPEN_FIXTURE
				else Kit.load_course())
	return _courses[course_name]


## The race of `clear_race` for a course, rate and speed, with the clear stretches of its course;
## null if it cannot be set up. With `flow_only` the race has the cashout variant `FLOW_ONLY`
## (docs/FLOW_SYSTEM.md section 15.6) instead of the default of the data file.
static func clear_race_of(course_name: String, rate: int, speed: float,
		flow_only: bool = false) -> PlacedRace:
	var key: String = "%s|%d|%s|%s" % [course_name, rate, speed, flow_only]
	if not _clear_races.has(key):
		var placed: PlacedRace = PlacedRace.new()
		placed.course = course_of(course_name)
		var flow_config: FlowConfig = null
		if flow_only:
			flow_config = FlowKit.config()
			flow_config.powerstep_cashout_variant = FlowConfig.CashoutVariant.FLOW_ONLY
		placed.simulation = clear_race(rate, speed, placed.course, 0, flow_config)
		if placed.simulation == null:
			return null
		placed.stretches = clear_stretches(placed.course, placed.simulation.get_params())
		placed.placed = placed.simulation.snapshot()
		_clear_races[key] = placed
	var race: PlacedRace = _clear_races[key]
	return race if race.simulation.restore(race.placed) == OK else null


## The race of `LaunchKit.race_before_ramp` for a course, rate and speed: `placed` before the
## ramp and `take_off` after the tick of its take-off without input; null if either fails.
static func launch_race_of(course_name: String, rate: int, speed: float) -> PlacedRace:
	var key: String = "%s|%d|%s" % [course_name, rate, speed]
	if not _launch_races.has(key):
		var placed: PlacedRace = PlacedRace.new()
		placed.course = course_of(course_name)
		placed.simulation = LaunchKit.race_before_ramp(rate, speed, placed.course)
		if placed.simulation == null:
			return null
		placed.placed = placed.simulation.snapshot()
		if not LaunchKit.step_to_take_off(placed.simulation, 3 * rate).is_open():
			return null
		placed.take_off = placed.simulation.snapshot()
		_launch_races[key] = placed
	return _launch_races[key]


## The stretches of a course on which the centre of a racer meets no proxy, stands before no
## approach trigger it has passed and on no ramp or landing surface: [start, end] in metres along
## the route, in order. A proxy blocks the centres from half a racer before its reach to half a
## racer after it; an opportunity from its approach trigger to half a racer beyond its clearance
## boundary; a launch from half a racer before its ramp to half a racer beyond its landing surface.
static func clear_stretches(course: RaceCourse,
		params: MovementParams) -> Array[PackedFloat64Array]:
	var half: float = 0.5 * params.racer_length
	var blocked: Array[PackedFloat64Array] = []
	for proxy: CollisionProxy in course.build_proxies():
		blocked.append(PackedFloat64Array([RaceCourse.reach_start(proxy) - half,
				RaceCourse.reach_end(proxy) + half]))
	if course.opportunity_set != null:
		for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
			blocked.append(PackedFloat64Array([opportunity.approach_s,
					opportunity.clearance_s + half]))
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			blocked.append(PackedFloat64Array([launch.ramp.start_s - half,
					launch.landing_end_s + half]))
	blocked.append(PackedFloat64Array([course.finish_s - half, course.route_length_m]))
	blocked.sort_custom(func(first: PackedFloat64Array, second: PackedFloat64Array) -> bool:
		return first[0] < second[0])
	var stretches: Array[PackedFloat64Array] = []
	var free_from: float = 0.0
	for interval: PackedFloat64Array in blocked:
		var start: float = free_from + MARGIN_M
		var end: float = interval[0] - MARGIN_M
		if end - start >= MIN_STRETCH_M:
			stretches.append(PackedFloat64Array([start, end]))
		free_from = maxf(free_from, interval[1])
	return stretches


## The inputs of a scenario on clear track, one entry per tick: `pressed` and `held` bits.
## `lane_change` is the number of ticks of a lane change at the rate.
static func clear_inputs(scenario: String, ticks: int, lane_change: int,
		random: RandomNumberGenerator) -> Array[PackedInt32Array]:
	var pressed: PackedInt32Array = PackedInt32Array()
	var held: PackedInt32Array = PackedInt32Array()
	pressed.resize(ticks)
	held.resize(ticks)
	var gap: int = 0
	var hold: int = 0
	for index: int in ticks:
		var bits: int = 0
		var down: int = 0
		match scenario:
			"e1_weave":
				bits = weave_press(index, lane_change)
			"e1_weave_e_held":
				bits = weave_press(index, lane_change)
				# E is held, and let go for one tick at the end of each round of the weave.
				var last: bool = index % (8 * lane_change) == 8 * lane_change - 1
				down = 0 if last else InputFrame.POWERSTEP
			_:
				var action: int = spam_action(scenario)
				if scenario.ends_with("_every_tick"):
					bits = action
				elif gap > 0:
					gap -= 1
				else:
					bits = action
					gap = random.randi_range(0, 3 * lane_change)
				if action == InputFrame.POWERSTEP and scenario.ends_with("_seeded"):
					# E goes down at a press and stays down for a seeded time.
					if bits != 0:
						hold = random.randi_range(0, 2 * lane_change)
					if hold > 0:
						down = InputFrame.POWERSTEP
						hold -= 1
		pressed[index] = bits
		held[index] = down
	return [pressed, held]


## The action of a spam scenario `e2_<action>_every_tick` or `e2_<action>_seeded`.
static func spam_action(scenario: String) -> int:
	for name: String in SPAM_ACTIONS:
		if scenario == "e2_%s_every_tick" % name or scenario == "e2_%s_seeded" % name:
			return SPAM_ACTIONS[name]
	return 0


## The scenarios of E2 on flat track: each action pressed in every tick, and at seeded intervals.
static func spam_scenarios() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for name: String in SPAM_ACTIONS:
		names.append("e2_%s_every_tick" % name)
		names.append("e2_%s_seeded" % name)
	return names


## The empty weave of E1 (plan section 4.1): rounds of eight lane changes that visit every pair of
## neighbouring lanes from the middle lane and back (right, right, left, left, left, left, right,
## right), each pressed in the tick after the one before has completed (back to back); every second
## round presses each change twice in two ticks that follow each other, so that the second press is
## the queued shift of 01 that starts as the first change completes, and the round has four double
## changes (right, left, left, right) in the same number of ticks.
static func weave_press(index: int, lane_change: int) -> int:
	var round_ticks: int = 8 * lane_change
	var in_round: int = index % round_ticks
	if (index / round_ticks) % 2 == 0:
		if in_round % lane_change != 0:
			return 0
		var plain: Array[int] = [InputFrame.LANE_RIGHT, InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT,
				InputFrame.LANE_LEFT, InputFrame.LANE_LEFT, InputFrame.LANE_LEFT,
				InputFrame.LANE_RIGHT, InputFrame.LANE_RIGHT]
		return plain[in_round / lane_change]
	var phase: int = in_round % (2 * lane_change)
	if phase > 1:
		return 0
	var doubles: Array[int] = [InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT, InputFrame.LANE_LEFT,
			InputFrame.LANE_RIGHT]
	return doubles[in_round / (2 * lane_change)]


## A race of one racer at `speed` on `course`, placed on the ground in the middle lane at the start
## of the first clear stretch at racing tick `FIRST_TICK`, with `meter` FLOW.
static func clear_race(rate: int, speed: float, course: RaceCourse, meter: int = 0,
		flow_config: FlowConfig = null) -> RaceSimulation:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([SLOT]))
	race_setup.course = course
	race_setup.flow = flow_config
	race_setup.speed_scales = PackedFloat64Array([speed / race_setup.movement.base_speed_mps])
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if simulation == null:
		return null
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var stretches: Array[PackedFloat64Array] = clear_stretches(course, simulation.get_params())
	if (stretches.is_empty() or PerfectKit.place(simulation, course, stretches[0][0], START_LANE,
			speed, FIRST_TICK, meter) != OK):
		return null
	return simulation


## Runs the inputs on clear track and returns the facts of the run (`verdict` not yet judged).
## `inject_at` above -1 is the injected failure of the guard tool (`--inject=paid_weave`): before
## that tick of the run a grant of `INJECTED_FLOW` is submitted through the test entry point of the
## race, as a source that paid the weave would pay it.
static func run_clear(scenario: String, course_name: String, rate: int, speed: float,
		inputs: Array[PackedInt32Array], seeds: PackedInt64Array, inject_at: int = -1) -> Run:
	var run: Run = Run.new()
	run.scenario = scenario
	run.course = course_name
	run.rate = rate
	run.speed = speed
	run.seeds = seeds
	var race: PlacedRace = clear_race_of(course_name, rate, speed)
	if race == null:
		run.verdict = "fail: the race could not be set up"
		return run
	var simulation: RaceSimulation = race.simulation
	var course: RaceCourse = race.course
	var dropped: int = simulation.get_skill_log_dropped()
	var params: MovementParams = simulation.get_params()
	var stretches: Array[PackedFloat64Array] = race.stretches
	var stretch: int = 0
	var racer: RacerState = RacerState.new()
	var frames: Array[InputFrame] = [InputFrame.new()]
	var pressed: PackedInt32Array = inputs[0]
	var held: PackedInt32Array = inputs[1]
	var lane_to: int = START_LANE
	var room: float = MARGIN_M + speed * params.tick_seconds
	for index: int in pressed.size():
		var frame: InputFrame = frames[0]
		frame.tick = simulation.get_tick()
		frame.pressed = pressed[index]
		frame.held = held[index]
		run.presses += 1 if pressed[index] != 0 else 0
		if index == inject_at:
			simulation.submit_skill_event(SLOT, FlowKit.hazard(SLOT, INJECTED_OPPORTUNITY,
					INJECTED_FLOW))
		count_events(run, simulation.step(frames))
		simulation.copy_racer_to(SLOT, racer)
		if racer.motion.lane_to != lane_to:
			run.lane_changes += 1
			lane_to = racer.motion.lane_to
		run.ticks += 1
		if racer.motion.s + room >= stretches[stretch][1]:
			stretch = (stretch + 1) % stretches.size()
			run.placements += 1
			var lane: int = params.nearest_lane(racer.motion.lateral)
			PerfectKit.place(simulation, course, stretches[stretch][0], lane, speed,
					simulation.get_tick() - simulation.get_start_tick())
			lane_to = lane
	run.seconds = float(run.ticks) * params.tick_seconds
	read_flow(run, simulation)
	read_log(run, simulation, dropped)
	return run


## Adds the FLOW events of one tick to the counts of the run.
static func count_events(run: Run, events: Array[RaceEvent]) -> void:
	for event: RaceEvent in events:
		match event.type:
			RaceEvents.FLOW_GRANTED:
				run.grants += 1
				run.flow_granted += int(event.magnitude)
			RaceEvents.PERFECT_ACTION:
				run.perfect += 1
				if event.context_tags.has(SkillActionValidator.OUTCOME_TRICK):
					run.tricks += 1
				elif event.context_tags.has(SkillActionValidator.OUTCOME_PERFECT_LANDING):
					run.landings += 1
			RaceEvents.POWERSTEP_QUALIFIED:
				run.qualified += 1
			RaceEvents.COMBO_CHANGED:
				if event.context_tags.has(FlowEconomy.CAUSE_STEP):
					run.combo_steps += 1
			RaceEvents.HIT, RaceEvents.FELL:
				run.harms += 1


## The FLOW state of the racer after the run.
static func read_flow(run: Run, simulation: RaceSimulation) -> void:
	var racer: RacerState = Kit.read_state(simulation).racers[0]
	run.meter = racer.flow.meter
	run.combo = racer.flow.combo_count
	run.charge = racer.flow.powerstep.charge
	run.chain = racer.flow.powerstep.chain_count
	run.ledger = racer.flow.ledger_keys.size()
	run.attempts = racer.skills.size()
	run.speed_after = racer.motion.forward_speed


## The records of the skill log of the run: how many there were (a full log drops the oldest;
## `dropped_before` is what the log of the race had dropped before the run), and the kept ones
## by "outcome/reason". A restore to the start of the run has discarded the records of earlier
## runs.
static func read_log(run: Run, simulation: RaceSimulation, dropped_before: int) -> void:
	var entries: Array[SkillLogEntry] = simulation.get_skill_log()
	run.records = entries.size() + simulation.get_skill_log_dropped() - dropped_before
	run.reasons.clear()
	for entry: SkillLogEntry in entries:
		var key: String = "%s/%s" % [entry.outcome, entry.reason]
		run.reasons[key] = run.reasons.get(key, 0) + 1


## The records that a spam scenario of E2 on clear track must leave: none for a jump or a slide,
## and for BOOST and E one record of `SPAM_RECORDS` per press (BOOST) or per release of E (E
## pressed every tick is a release in every tick; with seeded holds, at least one). Returns the
## problems, empty if the log is as it must be.
static func spam_log_problems(run: Run) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var expected: String = ""
	for name: String in SPAM_ACTIONS:
		if spam_action(run.scenario) == SPAM_ACTIONS[name]:
			expected = SPAM_RECORDS[name]
	if expected == "":
		if run.records != 0:
			problems.append("records=%d %s" % [run.records, run.reasons])
		return problems
	for key: String in run.reasons:
		if key != expected:
			problems.append("record %s" % key)
	var least: int = run.presses
	if expected == SPAM_RECORDS["e"] and run.scenario.ends_with("_seeded"):
		least = 1
	if run.records < least or (expected == SPAM_RECORDS["boost"] and run.records != run.presses):
		problems.append("records=%d for %d presses" % [run.records, run.presses])
	return problems


## E2 across the marked launch of a course (plan section 4.1): one racer at `speed` placed
## `LaunchKit.LEAD_M` before the ramp in its lane, the presses of `pattern` (`LAUNCH_PATTERNS`)
## until it is `FLIGHT_SECONDS` of way beyond the lip. Returns the facts of the run (`verdict`
## not yet judged).
static func launch_spam(course_name: String, rate: int, speed: float, pattern: String,
		seed_value: int) -> Run:
	var run: Run = Run.new()
	run.scenario = "e2_launch_" + pattern
	run.course = course_name
	run.rate = rate
	run.speed = speed
	run.seeds = PackedInt64Array([seed_value])
	var race: PlacedRace = launch_race_of(course_name, rate, speed)
	if race == null:
		run.verdict = "fail: the race could not be set up or took off nowhere"
		return run
	var simulation: RaceSimulation = race.simulation
	var ramp: LaunchRamp = race.course.opportunity_set.launches[0].ramp
	var params: MovementParams = simulation.get_params()
	var dropped: int = simulation.get_skill_log_dropped()
	if simulation.restore(race.take_off if pattern.ends_with("_from_take_off")
			else race.placed) != OK:
		run.verdict = "fail: the race could not be restored"
		return run
	var bits: int = (InputFrame.JUMP if pattern.begins_with("jump_every")
			else InputFrame.JUMP_CONTEXT)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = seed_value
	var lane_change: int = params.lane_change_ticks
	var gap: int = 0
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var racer: RacerState = RacerState.new()
	var end_s: float = ramp.lip_s + FLIGHT_SECONDS * speed
	var limit: int = roundi(LaunchKit.LIMIT_SECONDS * float(rate))
	for index: int in limit:
		var pressed: int = bits
		if pattern.ends_with("_seeded"):
			pressed = 0
			if gap > 0:
				gap -= 1
			else:
				pressed = bits
				gap = random.randi_range(0, lane_change)
		frame.tick = simulation.get_tick()
		frame.pressed = pressed
		run.presses += 1 if pressed != 0 else 0
		count_events(run, simulation.step(frames))
		run.ticks += 1
		simulation.copy_racer_to(SLOT, racer)
		if racer.motion.s >= end_s:
			break
	run.seconds = float(run.ticks) * params.tick_seconds
	read_flow(run, simulation)
	read_log(run, simulation, dropped)
	return run


## The definition of plan section 4.1 for jump spam across a marked launch: at most one trick and
## one perfect landing, nothing paid beyond the launch group (25 base at combo 0), no other grant,
## no Powerstep and no hit; JUMP never tricks or lands; JUMP_CONTEXT in every tick from the
## take-off pays the trick and the landing once each. Sets and returns the verdict.
static func judge_launch(run: Run) -> String:
	var reasons: PackedStringArray = PackedStringArray()
	run.bound = LAUNCH_CAP
	if run.tricks > 1 or run.landings > 1:
		reasons.append("tricks=%d landings=%d" % [run.tricks, run.landings])
	if run.flow_granted > run.bound or run.meter != run.flow_granted:
		reasons.append("flow_granted=%d meter=%d" % [run.flow_granted, run.meter])
	if run.perfect != run.tricks + run.landings or run.grants > run.perfect:
		reasons.append("perfect=%d grants=%d" % [run.perfect, run.grants])
	if run.qualified != 0 or run.charge != 0 or run.harms != 0 or run.combo_steps > 1:
		reasons.append("qualified=%d charge=%d harms=%d combo_steps=%d"
				% [run.qualified, run.charge, run.harms, run.combo_steps])
	if run.scenario.ends_with("jump_every_tick") and run.perfect != 0:
		reasons.append("JUMP paid %d" % run.perfect)
	if (run.scenario.ends_with("_from_take_off")
			and (run.tricks != 1 or run.landings != 1 or run.flow_granted != LAUNCH_CAP)):
		reasons.append("from the take-off: tricks=%d landings=%d flow=%d"
				% [run.tricks, run.landings, run.flow_granted])
	run.verdict = PASS if reasons.is_empty() else "fail: " + ", ".join(reasons)
	return run.verdict


## The definition of plan section 4.1 for a run without a real opportunity: FLOW 0, combo 0,
## Powerstep charge 0 and no skill grant in any tick (no grant, perfect action, qualified
## transition or combo step; meter, combo, charge, chain, ledger and attempts 0 after it), on clear
## track (no hit, no fall) for `min_seconds` of race time at least, with at least
## `min_lane_changes` lane changes. Sets and returns the verdict.
static func judge_zero(run: Run, min_seconds: float, min_lane_changes: int = 0) -> String:
	var reasons: PackedStringArray = PackedStringArray()
	for field: String in ["flow_granted", "grants", "perfect", "qualified", "combo_steps",
			"meter", "combo", "charge", "chain", "ledger", "attempts", "harms"]:
		if int(run.get(field)) != 0:
			reasons.append("%s=%d" % [field, int(run.get(field))])
	if run.seconds + 0.5 * (1.0 / float(maxi(run.rate, 1))) < min_seconds:
		reasons.append("seconds=%s" % run.seconds)
	if run.lane_changes < min_lane_changes:
		reasons.append("lane_changes=%d" % run.lane_changes)
	run.bound = 0
	run.verdict = PASS if reasons.is_empty() else "fail: " + ", ".join(reasons)
	return run.verdict
