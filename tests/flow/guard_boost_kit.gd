extends RefCounted
## E5 of docs/plans/PHASE_02.md section 4.1 (gate criterion G1; docs/FLOW_SYSTEM.md section 17):
## Shift below 40 FLOW, a cashout of an empty chain and a second cashout inside 1.5 s change
## neither speed nor FLOW. Each scenario is a pair of runs from the same bytes of a placed race of
## tests/flow/guard_kit.gd, on the open fixture course or on the clear stretches of the greybox
## course: the run with the press or the releases, and a control run that is the same but for
## them. A pair passes if the forward speed is equal in every tick, the FLOW events that change
## the meter (grant, loss, the spend of a boost or an Overdrive) are the same in both and none
## grants or spends anything, no boost, Overdrive or cashout starts, and the skill log of the run
## holds the refusal of every press or release with its reason, in order. Before a pair of a
## second cashout the racer earns a real first cashout: E held, a dodge of the dodge opportunity of
## the course inside the challenge window of a Powerstep and outside the perfect window, E released
## in the tick after its qualified transition. The chains of the second releases are put into the
## racer by a restore (one qualified transition on that opportunity, E down in the tick before), in
## both runs of the pair alike. Shared by tests/flow/test_skill_guard_boost.gd and the guard tool
## tests/flow/skill_guards.gd. Bound by path: `preload("res://tests/flow/guard_boost_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")
const Guard := preload("res://tests/flow/guard_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const PowerstepKit := preload("res://tests/flow/powerstep_kit.gd")

const BOOST_AT_0: String = "e5_boost_at_0"
const BOOST_AT_39: String = "e5_boost_at_39"
const EMPTY_CHAIN: String = "e5_empty_chain"
const EMPTY_CHAIN_AFTER_WEAVE: String = "e5_empty_chain_after_weave"
const SECOND_CASHOUT: String = "e5_second_cashout"
const SECOND_CASHOUT_FLOW_ONLY: String = "e5_second_cashout_flow_only"
const SCENARIOS: PackedStringArray = [
	BOOST_AT_0, BOOST_AT_39, EMPTY_CHAIN, EMPTY_CHAIN_AFTER_WEAVE, SECOND_CASHOUT,
	SECOND_CASHOUT_FLOW_ONLY,
]
## 01 "Boost and Overdrive": below this meter a press of Shift is refused.
const BOOST_THRESHOLD: int = 40
## 01 "Powerstep": the mini-turbo of tier 1 and the lockout of a cashout.
const TURBO_SECONDS: float = 0.8
const LOCKOUT_SECONDS: float = 1.5
## The dodge opportunity of each course (lane 2, both lanes beside it free) that the first cashout
## of a second-cashout pair qualifies on.
const DODGE_OF: Dictionary[String, int] = {Guard.OPEN_FIXTURE: 12, Guard.GREYBOX: 82}
const LANE: int = 2
## The racer of a first cashout starts this far before the near face of the blocker (before its
## approach trigger at every speed and rate).
const PLACE_AHEAD_M: float = 14.0
## The first cashout is over this many seconds after its placement at the latest.
const APPROACH_SECONDS: float = 4.0
## The events that change the meter (docs/FLOW_SYSTEM.md section 9).
const METER_EVENTS: Array[StringName] = [
	RaceEvents.FLOW_GRANTED, RaceEvents.FLOW_LOST, RaceEvents.BOOST_STARTED,
	RaceEvents.OVERDRIVE_STARTED,
]


## One run of a pair: its speed after every tick, the FLOW events that change the meter, the
## records of the pair and the counts of the events that start a speed source.
class PairSide extends RefCounted:
	var run: Guard.Run = Guard.Run.new()
	var speeds: PackedFloat64Array = PackedFloat64Array()
	## "<tick>:<type>:<amount>" of each `flow_granted`, `flow_lost`, `boost_started` and
	## `overdrive_started`: every change of the meter publishes one (docs/FLOW_SYSTEM.md 9).
	var meter_changes: PackedStringArray = PackedStringArray()
	## The reasons of the records with the outcome of the scenario, in their order.
	var refusals: PackedStringArray = PackedStringArray()
	var cashouts: int = 0
	var boosts: int = 0
	## The tick of each `chain_expired` and its tag.
	var expired: PackedStringArray = PackedStringArray()
	var final_hash: int = 0
	var problem: String = ""


## The scenarios that this course runs (every course runs all of them).
static func scenarios() -> PackedStringArray:
	return SCENARIOS.duplicate()


## Plays the pair of a scenario on a course at a rate and a speed. `seconds` is the race time of
## the pairs of presses and releases on clear track (a second cashout lasts until its lockout is
## over). Returns the facts of the run and its verdict.
static func run_scenario(scenario: String, course_name: String, rate: int, speed: float,
		seconds: float, seed_value: int) -> Guard.Run:
	var flow_only: bool = scenario == SECOND_CASHOUT_FLOW_ONLY
	var race: Guard.PlacedRace = Guard.clear_race_of(course_name, rate, speed, flow_only)
	if race == null:
		return _failed(scenario, course_name, rate, speed, seed_value,
				"the race could not be set up")
	var simulation: RaceSimulation = race.simulation
	var params: MovementParams = simulation.get_params()
	var config: SimulationConfig = Kit.load_simulation(rate)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = seed_value
	var ticks: int = roundi(seconds * float(rate))
	var lane_change: int = params.lane_change_ticks
	var from: PackedByteArray = race.placed
	var chain_id: int = DODGE_OF[course_name]
	var chains: PackedInt32Array = PackedInt32Array()
	var outcome: StringName = SkillLog.OUTCOME_CASHOUT
	var test: Array[PackedInt32Array] = []
	var control: Array[PackedInt32Array] = []
	var expected: PackedStringArray = PackedStringArray()
	var compare_hash: bool = true
	match scenario:
		BOOST_AT_0, BOOST_AT_39:
			var meter: int = 0 if scenario == BOOST_AT_0 else BOOST_THRESHOLD - 1
			from = _with_meter(race, meter)
			outcome = SkillLog.OUTCOME_REFUSED
			test = _seeded_presses(ticks, InputFrame.BOOST, lane_change, random)
			control = _nothing(ticks)
			for index: int in ticks:
				if test[0][index] != 0:
					expected.append(String(SkillLog.REASON_NOT_ENOUGH_FLOW))
		EMPTY_CHAIN:
			test = _seeded_holds(ticks, lane_change, random)
			control = _nothing(ticks)
			for index: int in releases_of(test[0], test[1]):
				expected.append(String(SkillLog.REASON_EMPTY_CHAIN))
		EMPTY_CHAIN_AFTER_WEAVE:
			# Two rounds of the weave at least (a plain one and one of double changes), each
			# ending with the release of E.
			ticks = maxi(ticks, 16 * lane_change + 1)
			test = Guard.clear_inputs("e1_weave_e_held", ticks, lane_change, random)
			control = [test[0].duplicate(), _all(ticks, InputFrame.POWERSTEP)]
			for index: int in releases_of(test[0], test[1]):
				expected.append(String(SkillLog.REASON_EMPTY_CHAIN))
		SECOND_CASHOUT, SECOND_CASHOUT_FLOW_ONLY:
			var first: Dictionary = first_cashout(race, course_name, speed)
			if first.is_empty():
				return _failed(scenario, course_name, rate, speed, seed_value,
						"no first cashout")
			from = first["bytes"]
			compare_hash = false
			var turbo: int = config.seconds_to_ticks(TURBO_SECONDS)
			var lockout: int = config.seconds_to_ticks(LOCKOUT_SECONDS)
			# Offsets from the tick after the first cashout: the mini-turbo runs in the first
			# `turbo - 1` of them, the lockout follows (TD-049); without a mini-turbo the lockout
			# starts at the cashout (FLOW_ONLY).
			if flow_only:
				chains = PackedInt32Array([0, lockout - 1])
				expected = PackedStringArray([SkillLog.REASON_LOCKOUT, SkillLog.REASON_LOCKOUT])
				ticks = lockout + 1
			else:
				chains = PackedInt32Array([0, turbo - 2, turbo - 1, turbo + lockout - 2])
				expected = PackedStringArray([SkillLog.REASON_MINI_TURBO_ACTIVE,
						SkillLog.REASON_MINI_TURBO_ACTIVE, SkillLog.REASON_LOCKOUT,
						SkillLog.REASON_LOCKOUT])
				ticks = turbo + lockout
			var held: PackedInt32Array = _all(ticks, InputFrame.POWERSTEP)
			control = [PackedInt32Array(_nothing(ticks)[0]), held.duplicate()]
			for offset: int in chains:
				held[offset] = 0
			test = [PackedInt32Array(_nothing(ticks)[0]), held]
	var pressing: PairSide = play_side(race, from, test, chains, chain_id, outcome, speed)
	var plain: PairSide = play_side(race, from, control, chains, chain_id, outcome, speed)
	var run: Guard.Run = judge_pair(pressing, plain, expected, compare_hash)
	run.scenario = scenario
	run.course = course_name
	run.rate = rate
	run.speed = speed
	run.seeds = PackedInt64Array([seed_value])
	run.ticks = pressing.speeds.size()
	run.seconds = float(run.ticks) * params.tick_seconds
	return run


## The releases of E in the inputs, by the rule of docs/FLOW_SYSTEM.md section 15.5: E down in
## the tick before and up now or pressed again, or pressed and up in the same tick. Returns the
## indexes of the release ticks.
static func releases_of(pressed: PackedInt32Array, held: PackedInt32Array) -> PackedInt32Array:
	var found: PackedInt32Array = PackedInt32Array()
	var down: bool = false
	for index: int in pressed.size():
		var is_held: bool = (held[index] & InputFrame.POWERSTEP) != 0
		var is_pressed: bool = (pressed[index] & InputFrame.POWERSTEP) != 0
		if (down and (is_pressed or not is_held)) or (not down and is_pressed and not is_held):
			found.append(index)
		down = is_held
	return found


## Plays one run of a pair from `from`: `inputs` holds the pressed and the held bits of each tick;
## at the start of each tick of `chains` (offsets) a chain of one transition qualified on
## `chain_id` in the tick before, with E down, is put into the racer by a restore. On clear track
## the racer is put back to the start of the next clear stretch as in `Guard.run_clear`.
static func play_side(race: Guard.PlacedRace, from: PackedByteArray,
		inputs: Array[PackedInt32Array], chains: PackedInt32Array, chain_id: int,
		outcome: StringName, speed: float) -> PairSide:
	var side: PairSide = PairSide.new()
	var simulation: RaceSimulation = race.simulation
	if simulation.restore(from) != OK:
		side.problem = "the race could not be restored"
		return side
	var first_tick: int = simulation.get_tick()
	var params: MovementParams = simulation.get_params()
	var stretches: Array[PackedFloat64Array] = race.stretches
	var racer: RacerState = RacerState.new()
	simulation.copy_racer_to(Guard.SLOT, racer)
	var stretch: int = stretch_of(stretches, racer.motion.s)
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var room: float = Guard.MARGIN_M + speed * params.tick_seconds
	var pressed: PackedInt32Array = inputs[0]
	var held: PackedInt32Array = inputs[1]
	for index: int in pressed.size():
		if chains.has(index) and put_chain(simulation, chain_id) != OK:
			side.problem = "a chain could not be put in at offset %d" % index
			return side
		frame.tick = simulation.get_tick()
		frame.pressed = pressed[index]
		frame.held = held[index]
		var events: Array[RaceEvent] = simulation.step(frames)
		Guard.count_events(side.run, events)
		for event: RaceEvent in events:
			if METER_EVENTS.has(event.type):
				side.meter_changes.append("%d:%s:%d" % [event.tick, event.type,
						int(event.magnitude)])
				if (event.type == RaceEvents.BOOST_STARTED
						or event.type == RaceEvents.OVERDRIVE_STARTED):
					side.boosts += 1
			elif event.type == RaceEvents.POWERSTEP_CASHOUT:
				side.cashouts += 1
			elif event.type == RaceEvents.CHAIN_EXPIRED:
				side.expired.append("%d:%s" % [event.tick - first_tick,
						",".join(PackedStringArray(event.context_tags))])
		simulation.copy_racer_to(Guard.SLOT, racer)
		side.speeds.append(racer.motion.forward_speed)
		if stretch >= 0 and racer.motion.s + room >= stretches[stretch][1]:
			stretch = (stretch + 1) % stretches.size()
			side.run.placements += 1
			PerfectKit.place(simulation, race.course, stretches[stretch][0],
					params.nearest_lane(racer.motion.lateral), speed,
					simulation.get_tick() - simulation.get_start_tick())
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.tick >= first_tick and entry.outcome == outcome:
			side.refusals.append(String(entry.reason))
	Guard.read_flow(side.run, simulation)
	# The hash of the state with E up: whether E is down in the last tick is part of the state
	# and differs between the runs of a pair by design.
	var state: RaceState = Kit.read_state(simulation)
	state.racers[0].flow.powerstep.modifier_held = false
	side.final_hash = hash(Kit.snapshot_of(state))
	return side


## The verdict of a pair (plan section 4.1 E5): equal speed in every tick, the same meter
## changes and none of them a grant or a spend, no boost, Overdrive or cashout in either run, the
## refusals of `expected` in the run and none in the control run, the same meter at the end and,
## if `compare_hash`, the same state.
static func judge_pair(pressing: PairSide, plain: PairSide, expected: PackedStringArray,
		compare_hash: bool) -> Guard.Run:
	var run: Guard.Run = pressing.run
	var reasons: PackedStringArray = PackedStringArray()
	for problem: String in [pressing.problem, plain.problem]:
		if problem != "":
			reasons.append(problem)
	var differing: int = absi(pressing.speeds.size() - plain.speeds.size())
	for index: int in mini(pressing.speeds.size(), plain.speeds.size()):
		differing += 1 if pressing.speeds[index] != plain.speeds[index] else 0
	if differing != 0:
		reasons.append("speed differs in %d ticks" % differing)
	if pressing.meter_changes != plain.meter_changes:
		reasons.append("meter changes %s against %s" % [pressing.meter_changes,
				plain.meter_changes])
	if (run.flow_granted != 0 or plain.run.flow_granted != 0
			or pressing.boosts + plain.boosts != 0):
		reasons.append("granted %d and %d, boosts %d" % [run.flow_granted,
				plain.run.flow_granted, pressing.boosts + plain.boosts])
	if pressing.cashouts + plain.cashouts != 0:
		reasons.append("cashouts %d and %d" % [pressing.cashouts, plain.cashouts])
	if pressing.refusals != expected:
		reasons.append("records %s, expected %s" % [pressing.refusals, expected])
	if not plain.refusals.is_empty():
		reasons.append("records of the control run %s" % [plain.refusals])
	if run.meter != plain.run.meter or run.harms + plain.run.harms != 0:
		reasons.append("meter %d and %d, harms %d" % [run.meter, plain.run.meter,
				run.harms + plain.run.harms])
	if compare_hash and pressing.final_hash != plain.final_hash:
		reasons.append("the state differs at the end")
	run.presses = expected.size()
	run.facts = {
		"refusals": Array(pressing.refusals), "speed_ticks_differing": differing,
		"meter_changes": pressing.meter_changes.size(),
		"chains_consumed": Array(pressing.expired),
		"control_chains_expired": Array(plain.expired),
		"same_state": pressing.final_hash == plain.final_hash,
	}
	run.verdict = Guard.PASS if reasons.is_empty() else "fail: " + ", ".join(reasons)
	return run


## A real first cashout on the dodge opportunity of the course: the racer placed
## `PLACE_AHEAD_M` before its blocker in lane 2 at `speed` with E held, the dodge pressed towards
## its first target lane once the last safe initiation by the formula of the tests
## (`PowerstepKit.lead_of`) lies `PowerstepKit`'s granted lead ahead (inside the challenge window,
## outside the perfect window), E released in the tick after the qualified transition. Then the
## racer is put at the start of the next clear stretch in its lane, in the same tick. Returns
## `bytes` (the race after that) and `release` (the race tick of the cashout); empty if there was
## no cashout or a hit.
static func first_cashout(race: Guard.PlacedRace, course_name: String,
		speed: float) -> Dictionary:
	var simulation: RaceSimulation = race.simulation
	var course: RaceCourse = race.course
	var params: MovementParams = simulation.get_params()
	var config: SimulationConfig = Kit.load_simulation(params.ticks_per_second)
	var opportunity: SkillOpportunity = PerfectKit.opportunity_of(course, DODGE_OF[course_name])
	var proxy: CollisionProxy = PerfectKit.proxy_of(course, opportunity.id)
	if (simulation.restore(race.placed) != OK
			or PerfectKit.place(simulation, course, proxy.s_min - PLACE_AHEAD_M, LANE, speed,
			Guard.FIRST_TICK, 0) != OK):
		return {}
	var window: int = config.seconds_to_ticks(PowerstepKit.WINDOW_SECONDS)
	var challenge: int = config.seconds_to_ticks(PowerstepKit.CHALLENGE_SECONDS)
	@warning_ignore("integer_division")
	var lead: int = (window + challenge) / 2
	var press: int = PerfectKit.press_of(opportunity, LANE)
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	var racer: RacerState = RacerState.new()
	var dodged: bool = false
	var release: int = -1
	for index: int in roundi(APPROACH_SECONDS * float(params.ticks_per_second)):
		simulation.copy_racer_to(Guard.SLOT, racer)
		var tick: int = simulation.get_tick()
		frame.tick = tick
		frame.pressed = 0
		frame.held = 0 if tick == release else InputFrame.POWERSTEP
		if not dodged and PowerstepKit.lead_of(proxy, params, racer.motion.s,
				racer.motion.forward_speed) <= lead:
			frame.pressed = press
			dodged = true
		var cashed: bool = false
		for event: RaceEvent in simulation.step(frames):
			match event.type:
				RaceEvents.HIT, RaceEvents.FELL:
					return {}
				RaceEvents.POWERSTEP_QUALIFIED:
					if release < 0:
						release = event.tick + 1
				RaceEvents.POWERSTEP_CASHOUT:
					cashed = true
		if tick == release:
			if not cashed:
				return {}
			simulation.copy_racer_to(Guard.SLOT, racer)
			var next: int = stretch_of(race.stretches, racer.motion.s)
			if (next < 0 or PerfectKit.place(simulation, course, race.stretches[next][0],
					params.nearest_lane(racer.motion.lateral), speed,
					simulation.get_tick() - simulation.get_start_tick()) != OK):
				return {}
			return {"bytes": simulation.snapshot(), "release": release}
	return {}


## The index of the clear stretch that holds `s`, or else of the first one beyond it (the first
## one if none lies beyond); -1 without stretches.
static func stretch_of(stretches: Array[PackedFloat64Array], s: float) -> int:
	if stretches.is_empty():
		return -1
	for index: int in stretches.size():
		if s < stretches[index][1] - Guard.MARGIN_M:
			return index
	return 0


## Puts a chain of one transition into the racer through a restore: qualified on `chain_id` in
## the tick before the current one, E down in that tick; the rest of its FLOW state stays.
static func put_chain(simulation: RaceSimulation, chain_id: int) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	var powerstep: PowerstepState = state.racers[0].flow.powerstep
	powerstep.chain_count = 1
	powerstep.charge = 1
	powerstep.last_qualified_tick = state.tick - 1
	powerstep.last_qualified_id = chain_id
	powerstep.modifier_held = true
	return Kit.write_state(simulation, state)


## The placed race with `meter` FLOW, as bytes.
static func _with_meter(race: Guard.PlacedRace, meter: int) -> PackedByteArray:
	if race.simulation.restore(race.placed) != OK:
		return race.placed
	var state: RaceState = Kit.read_state(race.simulation)
	state.racers[0].flow.meter = meter
	return Kit.snapshot_of(state)


## `action` pressed at seeded intervals of 0 to one lane change of ticks, from the first tick.
static func _seeded_presses(ticks: int, action: int, lane_change: int,
		random: RandomNumberGenerator) -> Array[PackedInt32Array]:
	var pressed: PackedInt32Array = PackedInt32Array()
	var held: PackedInt32Array = PackedInt32Array()
	pressed.resize(ticks)
	held.resize(ticks)
	var gap: int = 0
	for index: int in ticks:
		if gap > 0:
			gap -= 1
			continue
		pressed[index] = action
		gap = random.randi_range(0, lane_change)
	return [pressed, held]


## E pressed and held for a seeded 1 to `lane_change` ticks, then up for a seeded 1 to
## `lane_change` ticks, again and again; one hold in four is a tap (pressed, not held).
static func _seeded_holds(ticks: int, lane_change: int,
		random: RandomNumberGenerator) -> Array[PackedInt32Array]:
	var pressed: PackedInt32Array = PackedInt32Array()
	var held: PackedInt32Array = PackedInt32Array()
	pressed.resize(ticks)
	held.resize(ticks)
	var index: int = 0
	while index < ticks:
		pressed[index] = InputFrame.POWERSTEP
		var hold: int = 0 if random.randi_range(0, 3) == 0 else random.randi_range(1, lane_change)
		for offset: int in hold:
			if index + offset < ticks:
				held[index + offset] = InputFrame.POWERSTEP
		index += maxi(hold, 1) + random.randi_range(1, lane_change)
	return [pressed, held]


static func _nothing(ticks: int) -> Array[PackedInt32Array]:
	var pressed: PackedInt32Array = PackedInt32Array()
	var held: PackedInt32Array = PackedInt32Array()
	pressed.resize(ticks)
	held.resize(ticks)
	return [pressed, held]


static func _all(ticks: int, bits: int) -> PackedInt32Array:
	var all: PackedInt32Array = PackedInt32Array()
	all.resize(ticks)
	all.fill(bits)
	return all


static func _failed(scenario: String, course_name: String, rate: int, speed: float,
		seed_value: int, why: String) -> Guard.Run:
	var run: Guard.Run = Guard.Run.new()
	run.scenario = scenario
	run.course = course_name
	run.rate = rate
	run.speed = speed
	run.seeds = PackedInt64Array([seed_value])
	run.verdict = "fail: " + why
	return run
