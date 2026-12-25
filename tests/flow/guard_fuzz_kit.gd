extends RefCounted
## E4 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17):
## seeded fuzz. A random sequence presses, in each tick, nothing (one tick in two), one of the
## actions LANE_LEFT, LANE_RIGHT, JUMP, JUMP_CONTEXT, SLIDE, BOOST and E (a press of E is a tap),
## or two of them, and turns the hold of E over one tick in ten; every draw comes from one seeded
## stream. On clear track (`Guard.run_clear`) a sequence of 5 s gives FLOW 0, combo 0, charge 0
## and no grant (`Guard.judge_zero`). On the whole course a run of such inputs, which meets
## hazards, recovers and respawns, grants at most the bound of the opportunities it reached:
## `GROUP_CAP` for every distinct reward group whose approach trigger (a hazard) or ramp start (a
## launch) the racer reached at least once, plus under the cashout variant `FLOW_ONLY`
## `FLOW_ONLY_CASHOUT_MAX` for every distinct dodge opportunity reached (a cashout needs a chain,
## and every link of a chain is a qualified transition on its own dodge opportunity). Shared by
## tests/flow/test_skill_guard_fuzz.gd (a small sample) and the guard tool
## tests/flow/skill_guards.gd (2,000 sequences per rate and the course runs).
## Bound by path: `preload("res://tests/flow/guard_fuzz_kit.gd")`.

const Guard := preload("res://tests/flow/guard_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const CLEAR_SCENARIO: String = "e4_clear_random"
const COURSE_SCENARIO: String = "e4_course_random"
const CLEAR_SECONDS: float = 5.0
const ACTIONS: PackedInt32Array = [
	InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT, InputFrame.JUMP, InputFrame.JUMP_CONTEXT,
	InputFrame.SLIDE, InputFrame.BOOST, InputFrame.POWERSTEP,
]
## 01 "FLOW economy": the total of one reward group after the multiplier (a hazard, with its
## Powerstep, and a launch alike); docs/FLOW_SYSTEM.md 15.6: the FLOW of a cashout of the highest
## tier of the variant `FLOW_ONLY`.
const GROUP_CAP: int = 40
const FLOW_ONLY_CASHOUT_MAX: int = 60


## The pressed and held bits of a random sequence of `ticks` ticks (see the head of the file).
static func random_inputs(ticks: int, random: RandomNumberGenerator) -> Array[PackedInt32Array]:
	var pressed: PackedInt32Array = PackedInt32Array()
	var held: PackedInt32Array = PackedInt32Array()
	pressed.resize(ticks)
	held.resize(ticks)
	var down: bool = false
	for index: int in ticks:
		pressed[index] = random_press(random)
		if random.randi_range(0, 9) == 0:
			down = not down
		held[index] = InputFrame.POWERSTEP if down else 0
	return [pressed, held]


## The press of one random tick: nothing, one action or two.
static func random_press(random: RandomNumberGenerator) -> int:
	var roll: int = random.randi_range(0, 15)
	if roll < ACTIONS.size():
		return ACTIONS[roll]
	if roll == ACTIONS.size():
		return (ACTIONS[random.randi_range(0, ACTIONS.size() - 1)]
				| ACTIONS[random.randi_range(0, ACTIONS.size() - 1)])
	return 0


## One random sequence of `CLEAR_SECONDS` on the clear track of a course, judged by
## `Guard.judge_zero`.
static func run_clear_sequence(course_name: String, rate: int, speed: float,
		seed_value: int) -> Guard.Run:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = seed_value
	var inputs: Array[PackedInt32Array] = random_inputs(roundi(CLEAR_SECONDS * float(rate)),
			random)
	var run: Guard.Run = Guard.run_clear(CLEAR_SCENARIO, course_name, rate, speed, inputs,
			PackedInt64Array([seed_value]))
	Guard.judge_zero(run, CLEAR_SECONDS)
	return run


## One random run over a course: the racer at `speed` from the start of the first clear stretch
## (or from `from_s` in lane 2 if above 0), with the default cashout variant or `FLOW_ONLY`, for
## at most `seconds` of race time or until it finishes. Its verdict: the FLOW granted (the sum of
## its `flow_granted` events) is at most the bound of the opportunities it reached. Like
## `Guard.run_clear` it counts the lane changes and the records of the skill log (`reasons`).
static func run_course(course_name: String, rate: int, speed: float, flow_only: bool,
		seconds: float, from_s: float, seed_value: int) -> Guard.Run:
	var run: Guard.Run = Guard.Run.new()
	run.scenario = COURSE_SCENARIO + ("_flow_only" if flow_only else "")
	run.course = course_name
	run.rate = rate
	run.speed = speed
	run.seeds = PackedInt64Array([seed_value])
	var race: Guard.PlacedRace = Guard.clear_race_of(course_name, rate, speed, flow_only)
	if race == null:
		run.verdict = "fail: the race could not be set up"
		return run
	var simulation: RaceSimulation = race.simulation
	var course: RaceCourse = race.course
	if from_s > 0.0 and PerfectKit.place(simulation, course, from_s, Guard.START_LANE, speed,
			Guard.FIRST_TICK) != OK:
		run.verdict = "fail: the racer could not be placed"
		return run
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = seed_value
	var dropped: int = simulation.get_skill_log_dropped()
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var racer: RacerState = RacerState.new()
	simulation.copy_racer_to(Guard.SLOT, racer)
	var first_s: float = racer.motion.s
	var max_s: float = first_s
	var lane_to: int = racer.motion.lane_to
	var down: bool = false
	var finished: bool = false
	var cashouts: int = 0
	for index: int in roundi(seconds * float(rate)):
		frame.tick = simulation.get_tick()
		frame.pressed = random_press(random)
		if random.randi_range(0, 9) == 0:
			down = not down
		frame.held = InputFrame.POWERSTEP if down else 0
		run.presses += 1 if frame.pressed != 0 else 0
		var events: Array[RaceEvent] = simulation.step(frames)
		Guard.count_events(run, events)
		# A lane change is a new target lane in a tick without a hit, a fall or a recovery, which
		# may move the racer to another lane themselves.
		var moved: bool = false
		for event: RaceEvent in events:
			if event.type == RaceEvents.POWERSTEP_CASHOUT:
				cashouts += 1
			elif event.type in [RaceEvents.HIT, RaceEvents.FELL, RaceEvents.RECOVERED]:
				moved = true
		run.ticks += 1
		simulation.copy_racer_to(Guard.SLOT, racer)
		if racer.motion.lane_to != lane_to:
			run.lane_changes += 0 if moved else 1
			lane_to = racer.motion.lane_to
		max_s = maxf(max_s, racer.motion.s)
		if racer.finished or simulation.get_phase() == RaceState.Phase.ENDED:
			finished = racer.finished
			break
	run.seconds = float(run.ticks) * simulation.get_params().tick_seconds
	Guard.read_flow(run, simulation)
	Guard.read_log(run, simulation, dropped)
	var reached: Dictionary = reached_of(course, max_s)
	run.bound = bound_of(reached, flow_only)
	run.facts = {
		"from_s": first_s, "max_s": max_s, "finished": finished, "cashouts": cashouts,
		"groups_reached": reached["groups"].size(), "dodges_reached": reached["dodges"],
		"cashout_variant": "flow_only" if flow_only else "default",
	}
	run.verdict = Guard.PASS
	if run.flow_granted > run.bound:
		run.verdict = "fail: granted %d over the bound %d" % [run.flow_granted, run.bound]
	return run


## The distinct reward groups (`groups`, ids) and dodge opportunities (`dodges`, a count) of the
## course whose approach trigger or ramp start lies at or before `max_s`.
static func reached_of(course: RaceCourse, max_s: float) -> Dictionary:
	var groups: Dictionary = {}
	var dodges: int = 0
	if course.opportunity_set != null:
		for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
			if max_s >= opportunity.approach_s:
				groups[opportunity.group_id] = true
				dodges += 1 if opportunity.action == SkillOpportunity.Action.DODGE else 0
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			if max_s >= launch.ramp.start_s:
				groups[launch.group_id] = true
	return {"groups": groups, "dodges": dodges}


## The bound of E4 for the opportunities reached under a cashout variant.
static func bound_of(reached: Dictionary, flow_only: bool) -> int:
	var bound: int = GROUP_CAP * (reached["groups"] as Dictionary).size()
	if flow_only:
		bound += FLOW_ONLY_CASHOUT_MAX * int(reached["dodges"])
	return bound
