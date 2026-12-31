extends RefCounted
## E3 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17;
## 01 "Prevent double-dipping"): the same hazard approached again after a recovery of each kind
## or a respawn, and the same ticks replayed after a snapshot restore, give no second reward for
## any source. One run per course, rate and speed, on the placed race of tests/flow/guard_kit.gd,
## with E held in every tick:
## 1. a first pass pays each source once: the dodge of the blocker at its last safe initiation (a
##    perfect dodge and a qualified Powerstep in one reward group), the slide under the sign at
##    its last safe initiation (a perfect slide), and the marked launch with JUMP_CONTEXT in the
##    first tick of the trick window and in the tick of contact (a trick and a perfect landing).
##    Each pass starts with a placement before its hazard (`PerfectKit.place`, which keeps FLOW,
##    the paid keys and the skill attempts);
## 2. `e3_replay_after_restore`: each first pass is restored to its start, to the tick after its
##    first press and to the tick after its grant, and replayed with the same inputs: every
##    replayed tick has the state hash of the first pass (the bytes of the two states are
##    compared, which the hash is made of), and the meter, the paid keys and the paying records of
##    the log are those of one payment;
## 3. `e3_repeat_after_recovery`: a minor hit, a major hit and a fall in turn, each real (the
##    racer runs into a proxy of that kind or into a gap), stepped on until its recovery and its
##    protection are over, and then a pass of each source again with the same presses: each is a
##    `duplicate` for every outcome of its source, with no grant, no qualified transition, no
##    perfect action and no combo step, and with the meter and the paid keys as before it. On
##    the open fixture course the respawn of the fall puts the racer before the ramp, and it flies
##    over the launch again by itself first. Every crash halves the meter once (plan section 4.3).
## A respawn can come back to a ramp only: no proxy may lie between a gap and its anchor
## (KI-042), so a hazard is approached again through a placement. Shared by
## tests/flow/test_skill_guard_repeat.gd and the guard tool tests/flow/skill_guards.gd.
## Bound by path: `preload("res://tests/flow/guard_repeat_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const Guard := preload("res://tests/flow/guard_kit.gd")
const GuardCourse := preload("res://tests/flow/fixtures/guard_course.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")

const REPLAY: String = "e3_replay_after_restore"
const REPEAT: String = "e3_repeat_after_recovery"
const SCENARIOS: PackedStringArray = [REPLAY, REPEAT]
const DODGE: String = "dodge"
const SLIDE: String = "slide"
const LAUNCH: String = "launch"
const SOURCES: PackedStringArray = [DODGE, SLIDE, LAUNCH]
const MINOR: String = "minor"
const MAJOR: String = "major"
const FALL: String = "fall"
const KINDS: PackedStringArray = [MINOR, MAJOR, FALL]
## The opportunity of the dodge and of the slide of each course, in lane 2.
const OPPORTUNITY_OF: Dictionary[String, Dictionary] = {
	Guard.OPEN_FIXTURE: {DODGE: GuardCourse.BLOCKER_ID, SLIDE: GuardCourse.SIGN_ID},
	Guard.GREYBOX: {DODGE: 82, SLIDE: 42},
}
## The proxy that a crash of each kind runs into in lane 2: a sign or a low barricade (minor), the
## scheduled blocker (major), a gap (fall).
const CRASH_OF: Dictionary[String, Dictionary] = {
	Guard.OPEN_FIXTURE: {MINOR: GuardCourse.SIGN_ID, MAJOR: GuardCourse.SCHEDULED_ID,
			FALL: GuardCourse.GAP_ID},
	Guard.GREYBOX: {MINOR: 12, MAJOR: 202, FALL: 142},
}
## The harm event and its tag of each kind.
const HARM_OF: Dictionary[String, StringName] = {
	MINOR: RaceEvents.HIT, MAJOR: RaceEvents.HIT, FALL: RaceEvents.FELL,
}
## The outcomes of the records of a pass of each source.
const OUTCOMES: Dictionary[String, Array] = {
	DODGE: [&"perfect_dodge", &"powerstep"],
	SLIDE: [&"perfect_slide"],
	LAUNCH: [&"trick", &"perfect_landing"],
}
## The reasons of the records that pay (a Powerstep shares the group of the perfect dodge of its
## hazard), and of a record of a second pass.
const PAID_REASONS: Array[StringName] = [&"granted", &"shared"]
const DUPLICATE: StringName = &"duplicate"
const LANE: int = 2
const E: int = InputFrame.POWERSTEP
## A crash starts this far before the near face of its proxy.
const CRASH_LEAD_M: float = 6.0
## The longest waits: for the harm of a crash, for the end of its recovery and protection, and
## for a take-off.
const HARM_LIMIT_SECONDS: float = 3.0
const RECOVERY_LIMIT_SECONDS: float = 5.0
const TAKE_OFF_LIMIT_SECONDS: float = 3.0
## A pass runs on for this many ticks after the clearance tick of its hazard or after the tick in
## which its launch closed.
const AFTER_TICKS: int = 2


## One pass of a source: the bytes before it, its presses by offset, the bytes of the state after
## each tick (first passes), its events and records, and what it found and left.
class Pass extends RefCounted:
	var source: String = ""
	var first_tick: int = 0
	var count: int = 0
	var presses: Dictionary = {}
	## The bytes of `RaceSimulation.snapshot()` after each tick of a first pass. A replay compares
	## its ticks with them byte by byte: equal bytes have equal state hashes, and no hash has to be
	## computed for either side (task 03-slipstream; the hash of a state is its bytes hashed).
	var states: Array[PackedByteArray] = []
	var events: Array[RaceEvent] = []
	## The offsets after which a replay starts, and the bytes of the race before each of them.
	var marks: PackedInt32Array = PackedInt32Array()
	var marked: Dictionary = {}
	var meter_before: int = 0
	var meter_after: int = 0
	var keys_before: int = 0
	var keys_after: int = 0
	var problem: String = ""


## Runs both scenarios on a course at a rate and a speed. Returns the judged runs of `REPLAY` and
## of `REPEAT`, in that order.
static func run_course(course_name: String, rate: int, speed: float,
		seed_value: int) -> Array[Guard.Run]:
	var replay: Guard.Run = _new_run(REPLAY, course_name, rate, speed, seed_value)
	var repeat: Guard.Run = _new_run(REPEAT, course_name, rate, speed, seed_value)
	var runs: Array[Guard.Run] = [replay, repeat]
	var race: Guard.PlacedRace = Guard.clear_race_of(course_name, rate, speed)
	if race == null:
		for run: Guard.Run in runs:
			run.verdict = "fail: the race could not be set up"
		return runs
	var simulation: RaceSimulation = race.simulation
	var start_tick: int = simulation.get_tick()
	var replay_problems: PackedStringArray = PackedStringArray()
	var repeat_problems: PackedStringArray = PackedStringArray()
	# 1. The first passes.
	var firsts: Array[Pass] = []
	var first_flow: Dictionary = {}
	for source: String in SOURCES:
		var first: Pass = _pass(race, course_name, source, speed, true)
		firsts.append(first)
		first_flow[source] = first.meter_after - first.meter_before
		replay_problems.append_array(_first_problems(simulation, first))
	replay.bound = firsts[firsts.size() - 1].meter_after
	# 2. The replays after a restore.
	var differing: Dictionary = {}
	for first: Pass in firsts:
		var counts: PackedInt32Array = PackedInt32Array()
		for mark: int in first.marks:
			var problem: String = _replay(simulation, first, mark)
			counts.append(0 if problem == "" else 1)
			if problem != "":
				replay_problems.append("%s replayed from %d: %s" % [first.source, mark, problem])
		differing[first.source] = Array(counts)
	Guard.read_flow(replay, simulation)
	replay.ticks = simulation.get_tick() - start_tick
	replay.facts = {"first_flow": first_flow, "replays_failing": differing}
	# 3. The repeats after each recovery kind.
	var crashes: Dictionary = {}
	var passes: Dictionary = {}
	for kind: String in KINDS:
		var crash: Dictionary = _crash(race, course_name, kind, speed)
		var again: Array[Pass] = []
		if crash.has("respawn_pass"):
			again.append(crash["respawn_pass"])
			crash.erase("respawn_pass")
		crashes[kind] = crash
		if crash.has("problem"):
			repeat_problems.append("%s: %s" % [kind, crash["problem"]])
			continue
		for source: String in SOURCES:
			again.append(_pass(race, course_name, source, speed, false))
		var reasons: Array = []
		for second: Pass in again:
			Guard.count_events(repeat, second.events)
			reasons.append(Array(_pass_reasons(simulation, second)))
			for problem: String in _repeat_problems(simulation, second):
				repeat_problems.append("%s, %s again: %s" % [kind, second.source, problem])
		passes[kind] = reasons
	Guard.read_flow(repeat, simulation)
	repeat.ticks = simulation.get_tick() - start_tick
	repeat.facts = {"crashes": crashes, "passes_again": passes}
	repeat.bound = 0
	for run: Guard.Run in runs:
		run.seconds = float(run.ticks) * simulation.get_params().tick_seconds
	replay.verdict = _verdict(replay_problems)
	repeat.verdict = _verdict(repeat_problems)
	return runs


## One pass of `source` at `speed`: the racer is placed before its hazard in lane 2 (the dodge and
## the slide: as `PerfectKit.approach` places it, the last safe initiation the perfect window plus
## two ticks ahead) or `LaunchKit.LEAD_M` before the ramp in its lane, with its FLOW, paid keys and
## attempts kept, in the current racing tick; then it is stepped with E held. With `marking` the
## state hash of every tick and the bytes before each mark are kept.
static func _pass(race: Guard.PlacedRace, course_name: String, source: String, speed: float,
		marking: bool) -> Pass:
	var simulation: RaceSimulation = race.simulation
	var course: RaceCourse = race.course
	var params: MovementParams = simulation.get_params()
	var config: SimulationConfig = Kit.load_simulation(params.ticks_per_second)
	var one: Pass = Pass.new()
	one.source = source
	var racing_tick: int = simulation.get_tick() - simulation.get_start_tick()
	var placed: Error = OK
	if source == LAUNCH:
		var ramp: LaunchRamp = LaunchKit.launch_of(course).ramp
		placed = PerfectKit.place(simulation, course, ramp.start_s - LaunchKit.LEAD_M,
				ramp.lanes[0], speed, racing_tick)
		one.count = roundi((TAKE_OFF_LIMIT_SECONDS + LaunchKit.LIMIT_SECONDS)
				* float(params.ticks_per_second))
	else:
		var geometry: Dictionary = approach_of(course, config, params, speed,
				OPPORTUNITY_OF[course_name][source])
		placed = PerfectKit.place(simulation, course, geometry["s0"], LANE, speed, racing_tick)
		one.presses = {int(geometry["last"]): int(geometry["press"])}
		one.count = int(geometry["clearance"]) + 1 + AFTER_TICKS
		one.marks = PackedInt32Array([0, int(geometry["last"]) + 1,
				int(geometry["clearance"]) + 1])
	if placed != OK:
		one.problem = "the racer could not be placed"
		return one
	_play(simulation, course, one, marking, source == LAUNCH)
	return one


## The place and the ticks of an approach of an opportunity on a racer at a steady `speed`, by
## the formulas of `PerfectKit.approach` for a proxy that does not move: `s0`, `last` (the last
## safe initiation, ticks after the placement), `clearance` (the tick that reaches the clearance
## boundary) and `press`.
static func approach_of(course: RaceCourse, config: SimulationConfig, params: MovementParams,
		speed: float, opportunity_id: int) -> Dictionary:
	var proxy: CollisionProxy = PerfectKit.proxy_of(course, opportunity_id)
	var opportunity: SkillOpportunity = PerfectKit.opportunity_of(course, opportunity_id)
	var window: int = config.seconds_to_ticks(PerfectKit.WINDOW_SECONDS)
	var step: float = speed * params.tick_seconds
	var half_length: float = 0.5 * params.racer_length
	var clear: float = (0.0 if opportunity.action == SkillOpportunity.Action.SLIDE
			else PerfectKit.lateral_clear_ticks(proxy, params))
	var s0: float = PerfectKit.start_for_entry(proxy, config, float(window + 2) + clear
			+ PerfectKit.OFFSET, step, 0, half_length)
	return {
		"s0": s0,
		"last": PerfectKit.last_safe(proxy, params, config, opportunity.action, s0, step, 0),
		"clearance": PerfectKit.clearance_tick(opportunity.clearance_s, s0, step, half_length),
		"press": PerfectKit.press_of(opportunity, LANE),
	}


## Steps a pass from where the racer stands, with E held: `count` ticks with its presses, or (a
## launch) until `AFTER_TICKS` after the tick in which the launch closed, with JUMP_CONTEXT in the
## first tick of the trick window and in the tick of contact by `LaunchKit.windows` once the launch
## is open (the presses and the marks after them are added to the pass then).
static func _play(simulation: RaceSimulation, course: RaceCourse, one: Pass, marking: bool,
		flying: bool) -> void:
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	one.first_tick = simulation.get_tick()
	one.meter_before = state.racers[0].flow.meter
	one.keys_before = state.racers[0].flow.ledger_keys.size()
	if flying:
		one.marks = PackedInt32Array([0])
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var opened: bool = false
	var closed_at: int = -1
	var rate: int = simulation.get_params().ticks_per_second
	for offset: int in one.count:
		if marking and one.marks.has(offset):
			one.marked[offset] = simulation.snapshot()
		frame.tick = simulation.get_tick()
		frame.pressed = int(one.presses.get(offset, 0))
		frame.held = E
		one.events.append_array(simulation.step(frames))
		if marking:
			one.states.append(simulation.snapshot())
		if not flying:
			continue
		simulation.copy_state_to(state)
		var launch: LaunchState = state.racers[0].launch
		if not opened and launch.is_open():
			opened = true
			var windows: Dictionary = LaunchKit.windows(rate, launch.take_off_tick,
					LaunchKit.launch_of(course), state.racers[0].motion)
			var trick: int = int(windows["trick_first"]) - one.first_tick
			var contact: int = int(windows["landing_last"]) - one.first_tick
			one.presses[trick] = InputFrame.JUMP_CONTEXT
			one.presses[contact] = InputFrame.JUMP_CONTEXT
			one.marks.append(trick + 1)
			one.marks.append(contact + 1)
		elif opened and not launch.is_open() and closed_at < 0:
			closed_at = offset
		if closed_at >= 0 and offset >= closed_at + AFTER_TICKS:
			one.count = offset + 1
			break
	if flying and closed_at < 0:
		one.problem = "the launch did not open and close: opened %s" % opened
	simulation.copy_state_to(state)
	one.meter_after = state.racers[0].flow.meter
	one.keys_after = state.racers[0].flow.ledger_keys.size()


## Restores the bytes before `mark` of a first pass and replays its inputs to its end. Returns
## the problems found, empty if every tick has the bytes of the state of the first pass (and so
## its state hash) and the meter, the paid keys and the paying records are those of the first pass.
static func _replay(simulation: RaceSimulation, first: Pass, mark: int) -> String:
	if not first.marked.has(mark) or simulation.restore(first.marked[mark]) != OK:
		return "no bytes to restore"
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var differing: int = 0
	for offset: int in range(mark, first.count):
		frame.tick = simulation.get_tick()
		frame.pressed = int(first.presses.get(offset, 0))
		frame.held = E
		simulation.step(frames)
		differing += 1 if simulation.snapshot() != first.states[maxi(0, offset - 1)] else 0  # MUTATION
	var flow: FlowComponent = Kit.read_state(simulation).racers[0].flow
	var problems: PackedStringArray = PackedStringArray()
	if differing != 0:
		problems.append("%d ticks with another hash" % differing)
	if flow.meter != first.meter_after or flow.ledger_keys.size() != first.keys_after:
		problems.append("meter %d keys %d against %d and %d" % [flow.meter,
				flow.ledger_keys.size(), first.meter_after, first.keys_after])
	var paying: Dictionary = _paying(simulation, first)
	for outcome: StringName in OUTCOMES[first.source]:
		if paying.get(outcome, 0) != 1:
			problems.append("paying records of %s: %s" % [outcome, paying])
	return ", ".join(problems)


## A real crash of `kind`: the racer is placed `CRASH_LEAD_M` before the near face of the proxy of
## that kind in lane 2 at `speed`, and stepped with E held until it is hit or falls, and on until
## its recovery and protection are over. On the open fixture course the respawn of a fall puts the
## racer before the ramp, and the launch is flown again as a pass (`respawn_pass`) once the
## recovery is over; on the greybox course a lane change once the recovery is over leads it past
## the gap that is ten metres ahead of the anchor. Returns the facts of the crash, with `problem`
## if it did not happen as stated.
static func _crash(race: Guard.PlacedRace, course_name: String, kind: String,
		speed: float) -> Dictionary:
	var simulation: RaceSimulation = race.simulation
	var course: RaceCourse = race.course
	var params: MovementParams = simulation.get_params()
	var config: SimulationConfig = Kit.load_simulation(params.ticks_per_second)
	var proxy: CollisionProxy = PerfectKit.proxy_of(course, CRASH_OF[course_name][kind])
	var racing_tick: int = simulation.get_tick() - simulation.get_start_tick()
	var face: float = PerfectKit.near_face(proxy, config, racing_tick)
	var facts: Dictionary = {"proxy": proxy.id}
	if PerfectKit.place(simulation, course, face - 0.5 * params.racer_length - CRASH_LEAD_M,
			LANE, speed, racing_tick) != OK:
		facts["problem"] = "the racer could not be placed"
		return facts
	var before: RacerState = Kit.read_state(simulation).racers[0]
	facts["meter_before"] = before.flow.meter
	facts["checkpoints_before"] = before.checkpoints_passed
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var harm: RaceEvent = null
	for index: int in roundi(HARM_LIMIT_SECONDS * float(params.ticks_per_second)):
		frame.tick = simulation.get_tick()
		frame.pressed = 0
		frame.held = E
		for event: RaceEvent in simulation.step(frames):
			if event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				harm = event
		if harm != null:
			break
	if harm == null:
		facts["problem"] = "no hit and no fall"
		return facts
	var after: RacerState = Kit.read_state(simulation).racers[0]
	facts["harm"] = "%s:%s" % [harm.type, ",".join(PackedStringArray(harm.context_tags))]
	facts["meter_after"] = after.flow.meter
	facts["combo_after"] = after.flow.combo_count
	facts["chain_after"] = after.flow.powerstep.chain_count
	facts["checkpoints_after"] = after.checkpoints_passed
	facts["s_after"] = after.motion.s
	var problems: PackedStringArray = PackedStringArray()
	# A hit is tagged with its kind; every crash has one record of the skill log with it.
	var crash_records: int = 0
	for entry: SkillLogEntry in simulation.get_skill_log():
		if (entry.tick == harm.tick and entry.outcome == SkillLog.OUTCOME_CRASH
				and entry.reason == StringName(kind)):
			crash_records += 1
	facts["crash_records"] = crash_records
	if (harm.type != HARM_OF[kind] or crash_records != 1
			or (kind != FALL and not harm.context_tags.has(StringName(kind)))):
		problems.append("the harm is %s with %d crash records" % [facts["harm"], crash_records])
	@warning_ignore("integer_division")
	var halved: int = int(facts["meter_before"]) / 2
	if after.flow.meter != halved or after.flow.combo_count != 0:
		problems.append("meter %d combo %d after the crash" % [after.flow.meter,
				after.flow.combo_count])
	# On until the recovery is over; then the respawn pass or the lane change; then on until the
	# protection is over.
	var racer: RacerState = RacerState.new()
	var waited: int = 0
	var limit: int = roundi(RECOVERY_LIMIT_SECONDS * float(params.ticks_per_second))
	var harms: int = 0
	simulation.copy_racer_to(Guard.SLOT, racer)
	while racer.motion.recovery_ticks_left > 0 and waited < limit:
		harms += _step_held(simulation, frames, 0)
		simulation.copy_racer_to(Guard.SLOT, racer)
		waited += 1
	if kind == FALL and course_name == Guard.OPEN_FIXTURE:
		var ramp: LaunchRamp = LaunchKit.launch_of(course).ramp
		facts["respawn_s"] = racer.motion.s
		if racer.motion.s >= ramp.start_s:
			problems.append("the respawn is not before the ramp: %s m" % racer.motion.s)
		var flight: Pass = Pass.new()
		flight.source = "launch_after_respawn"
		flight.count = roundi((TAKE_OFF_LIMIT_SECONDS + LaunchKit.LIMIT_SECONDS)
				* float(params.ticks_per_second))
		_play(simulation, course, flight, false, true)
		facts["respawn_pass"] = flight
	elif kind == FALL:
		harms += _step_held(simulation, frames, InputFrame.LANE_LEFT)
	simulation.copy_racer_to(Guard.SLOT, racer)
	while racer.motion.is_protected() and waited < limit:
		harms += _step_held(simulation, frames, 0)
		simulation.copy_racer_to(Guard.SLOT, racer)
		waited += 1
	if racer.motion.is_protected():
		problems.append("still protected after %d ticks" % waited)
	facts["harms_after"] = harms
	if harms != 0:
		problems.append("%d hits or falls before the protection was over" % harms)
	var flow: FlowComponent = Kit.read_state(simulation).racers[0].flow
	if flow.meter != halved:
		problems.append("meter %d after the recovery" % flow.meter)
	if not problems.is_empty():
		facts["problem"] = ", ".join(problems)
	return facts


## One tick with E held and `pressed`. Returns the number of hits and falls in it.
static func _step_held(simulation: RaceSimulation, frames: Array[InputFrame], pressed: int) -> int:
	frames[0].tick = simulation.get_tick()
	frames[0].pressed = pressed
	frames[0].held = E
	var harms: int = 0
	for event: RaceEvent in simulation.step(frames):
		if event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
			harms += 1
	return harms


## The problems of a first pass: it must pay each outcome of its source once, without a hit.
static func _first_problems(simulation: RaceSimulation, first: Pass) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if first.problem != "":
		problems.append("%s: %s" % [first.source, first.problem])
		return problems
	var paying: Dictionary = _paying(simulation, first)
	for outcome: StringName in OUTCOMES[first.source]:
		if paying.get(outcome, 0) != 1:
			problems.append("%s pays %s: %s" % [first.source, outcome, paying])
	if first.meter_after <= first.meter_before:
		problems.append("%s paid no FLOW" % first.source)
	if Kit.events_of(first.events, RaceEvents.HIT).size() != 0:
		problems.append("%s hit" % first.source)
	return problems


## The problems of a second pass: a duplicate for every outcome of its source and nothing paid.
static func _repeat_problems(simulation: RaceSimulation, second: Pass) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if second.problem != "":
		problems.append(second.problem)
	var source: String = LAUNCH if second.source == "launch_after_respawn" else second.source
	var counted: Guard.Run = Guard.Run.new()
	Guard.count_events(counted, second.events)
	if (counted.grants + counted.qualified + counted.perfect + counted.combo_steps
			+ counted.harms != 0):
		problems.append("grants %d qualified %d perfect %d combo steps %d harms %d"
				% [counted.grants, counted.qualified, counted.perfect, counted.combo_steps,
				counted.harms])
	if second.meter_after != second.meter_before or second.keys_after != second.keys_before:
		problems.append("meter %d -> %d, keys %d -> %d" % [second.meter_before,
				second.meter_after, second.keys_before, second.keys_after])
	var reasons: PackedStringArray = _pass_reasons(simulation, second)
	for outcome: StringName in OUTCOMES[source]:
		if not reasons.has("%s/%s" % [outcome, DUPLICATE]):
			problems.append("no duplicate of %s: %s" % [outcome, reasons])
		for paid: StringName in PAID_REASONS:
			if reasons.has("%s/%s" % [outcome, paid]):
				problems.append("%s %s again" % [outcome, paid])
	return problems


## The records of the outcomes of the source of a pass from its first tick on, as
## "outcome/reason".
static func _pass_reasons(simulation: RaceSimulation, one: Pass) -> PackedStringArray:
	var source: String = LAUNCH if one.source == "launch_after_respawn" else one.source
	var reasons: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.tick >= one.first_tick and OUTCOMES[source].has(entry.outcome):
			reasons.append("%s/%s" % [entry.outcome, entry.reason])
	return reasons


## The paying records of the outcomes of the source of a pass from its first tick on, counted by
## outcome.
static func _paying(simulation: RaceSimulation, one: Pass) -> Dictionary:
	var counts: Dictionary = {}
	for entry: SkillLogEntry in simulation.get_skill_log():
		if (entry.tick >= one.first_tick and OUTCOMES[one.source].has(entry.outcome)
				and PAID_REASONS.has(entry.reason)):
			counts[entry.outcome] = int(counts.get(entry.outcome, 0)) + 1
	return counts


static func _new_run(scenario: String, course_name: String, rate: int, speed: float,
		seed_value: int) -> Guard.Run:
	var run: Guard.Run = Guard.Run.new()
	run.scenario = scenario
	run.course = course_name
	run.rate = rate
	run.speed = speed
	run.seeds = PackedInt64Array([seed_value])
	return run


static func _verdict(problems: PackedStringArray) -> String:
	return Guard.PASS if problems.is_empty() else "fail: " + ", ".join(problems)
