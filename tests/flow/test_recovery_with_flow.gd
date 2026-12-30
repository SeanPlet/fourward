extends "res://tests/harness/suite.gd"
## G3 of docs/plans/PHASE_02.md section 4.3, collision recovery with FLOW (docs/FLOW_SYSTEM.md
## section 17.3; TD-046), at 60 and at 120 ticks per second. On the open fixture course of the skill
## guards (tests/flow/fixtures/guard_course.gd) a racer runs into the sign (a minor hit), the
## scheduled blocker (a major hit) and the gap (a fall) with 81 FLOW, a combo of 4, a Powerstep
## chain of two transitions and a running boost with a mini-turbo, or a running Overdrive, put in
## by a restore one tick before the harm: in the tick of the harm the combo becomes 0, the meter
## keeps floor(81 / 2) = 40, the boost or the Overdrive ends, the chain and its charge are
## discarded and a mini-turbo ends; nothing more is deducted and nothing hits again until the
## recovery and its protection are over. A fall after a paid launch respawns the racer at the
## anchor before the ramp with its checkpoints as they were; the launch flown again pays nothing,
## and the racer finishes after every checkpoint. The recovery script with skill actions of the
## greybox course (`recovery_skill`, tests/flow/guard_recovery_kit.gd) reaches a validated finish
## at its pinned hash. tests/flow/test_flow_crash.gd shows the same deductions in the three
## recovery scripts of Phase 01, whose suites stay unchanged.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Guard := preload("res://tests/flow/guard_kit.gd")
const GuardCourse := preload("res://tests/flow/fixtures/guard_course.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")
const RecoveryKit := preload("res://tests/flow/guard_recovery_kit.gd")

const SPEED: float = 12.0
const LANE: int = 2
const METER: int = 81
const KEPT: int = 40
const COMBO: int = 4
const CHAIN: int = 2
const ACTIVE_TICKS: int = 50
const TURBO_TICKS: int = 30
## 01 "Boost and Overdrive" and "Powerstep": the cooldown of a boost and the lockout of a
## mini-turbo.
const COOLDOWN_SECONDS: float = 0.5
const LOCKOUT_SECONDS: float = 1.5
## The racer starts this far before the near face of the proxy of a crash.
const CRASH_LEAD_M: float = 6.0
const HARM_LIMIT_SECONDS: float = 3.0
const RECOVERY_LIMIT_SECONDS: float = 6.0
## From the landing of the second flight (about 620 m) to the finish at 760 m takes about 12 s at
## 12 m/s; the run stops at the finish.
const FINISH_LIMIT_SECONDS: float = 20.0
## The proxy of each kind of crash on the fixture course, in the middle lane.
const CRASH_OF: Dictionary[StringName, int] = {
	&"minor": GuardCourse.SIGN_ID, &"major": GuardCourse.SCHEDULED_ID,
	&"fall": GuardCourse.GAP_ID,
}
## The variants of what runs at the crash: a boost with a mini-turbo of tier 1, or an Overdrive.
const BOOST_AND_TURBO: String = "boost_and_mini_turbo"
const OVERDRIVE: String = "overdrive"
## The hash at the finish of `recovery_skill`, and its finish tick and fraction, per rate. Pinned
## by task 02-skill-gate-suites from the run of tests/flow/record_skill_recovery.gd (COMMANDS.md of
## its evidence folder). Re-pinning: as in tests/race/test_recorded_scripts.gd (TESTING_GUIDE 9.3).
## Re-pinned by task 03-route-graph: the mapped progress of each racer, snapshot version 6
## (TD-057; before: 60 "277fac59d9caaccb", 120 "663faa43474a5ca7"); the finishes stay.
## Re-pinned by task 03-rail-grinding: the grind of each racer, snapshot version 7 (TD-058;
## before: 60 "61913ac744d19124", 120 "6ff830e5f25e40e7"); the finishes stay.
const PINNED: Dictionary[int, String] = {60: "014ad36894ff356d", 120: "5bec4588e1eccb08"}
const FINISHES: Dictionary[int, Array] = {
	60: [3932, 0.537312303927584], 120: [7864, 0.06528869961810749],
}

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
## The second run of each recovery script: the default run plays each once per rate against its
## pinned hash at the finish, whose bytes hold the finish tick and the fraction
## (tests/race/test_recorded_scripts.gd for the three of Phase 01, the test above for
## `recovery_skill`), and the guard tool tests/flow/skill_guards.gd logs both runs of all four at
## both rates.
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_of_each_recovery_script_gives_the_same_hashes",
]


func get_timeout_msec() -> int:
	return 60000


func test_a_crash_of_each_kind_with_flow_combo_chain_and_a_boost_deducts_once() -> void:
	for rate: int in Guard.RATES:
		for kind: StringName in CRASH_OF:
			for variant: String in [BOOST_AND_TURBO, OVERDRIVE]:
				_check_crash(rate, kind, variant)


func test_a_respawn_reopens_no_paid_launch_and_skips_no_checkpoint() -> void:
	for rate: int in Guard.RATES:
		_check_respawn(rate)


func test_the_recovery_script_with_skill_actions_reaches_a_validated_finish() -> void:
	var recording: RaceInputScript = Kit.load_recording(RecoveryKit.SKILL_SCRIPT)
	if not check_not_null(recording, "the script %s" % RecoveryKit.SKILL_SCRIPT):
		return
	check_eq(recording.problems(), PackedStringArray(), "problems of the script")
	for rate: int in Guard.RATES:
		var note: String = "%s at %d ticks per second" % [RecoveryKit.SKILL_SCRIPT, rate]
		var facts: Dictionary = RecoveryKit.play_script(recording, rate)
		check_eq(take_engine_errors().size(), 0, "engine errors, %s" % note)
		check_eq(RecoveryKit.script_problems(RecoveryKit.SKILL_SCRIPT, facts),
				PackedStringArray(), "why %s is not a validated finish" % note)
		var summary: Dictionary = facts["summary"]
		check_eq(summary["final_hash"], PINNED[rate], "pinned hash at the finish, %s" % note)
		check_eq(summary["finish_tick"], FINISHES[rate][0], "the finish tick, %s" % note)
		check_eq(summary["finish_fraction"], FINISHES[rate][1], "the finish fraction, %s" % note)


## The long run (`LONG_TESTS`): a second race of each of the four recovery scripts gives the state
## hashes of the first at both rates, and each race is a validated finish.
func test_a_second_run_of_each_recovery_script_gives_the_same_hashes() -> void:
	for rate: int in Guard.RATES:
		for script_name: String in RecoveryKit.SCRIPTS:
			var note: String = "%s at %d ticks per second" % [script_name, rate]
			var recording: RaceInputScript = Kit.load_recording(script_name)
			var facts: Dictionary = RecoveryKit.play_script(recording, rate)
			var repeat: PackedInt64Array = RecoveryKit.repeat_hashes(recording, rate)
			check_eq(take_engine_errors().size(), 0, "engine errors, %s" % note)
			check_eq(RecoveryKit.script_problems(script_name, facts), PackedStringArray(),
					"why %s is not a validated finish" % note)
			var hashes: PackedInt64Array = facts["hashes"]
			check(hashes.size() >= 2 and hashes == repeat,
					"the second run gives the same %d hashes, %s" % [hashes.size(), note])


## One crash of `kind` on the fixture course at `rate` with the FLOW state of `variant` put in one
## tick before the harm.
func _check_crash(rate: int, kind: StringName, variant: String) -> void:
	var note: String = "%s with %s at %d ticks per second" % [kind, variant, rate]
	var race: Guard.PlacedRace = Guard.clear_race_of(Guard.OPEN_FIXTURE, rate, SPEED)
	if not check(race != null, "the race is set up, %s" % note):
		return
	var simulation: RaceSimulation = race.simulation
	var config: SimulationConfig = Kit.load_simulation(rate)
	var start: PackedByteArray = _placed_before(race, CRASH_OF[kind])
	var harm_offset: int = _harm_offset(simulation, start, rate)
	if not check(harm_offset > 0, "the racer runs into proxy %d, %s" % [CRASH_OF[kind], note]):
		return
	check_eq(simulation.restore(start), OK, "restored, %s" % note)
	_step(simulation, harm_offset, 0)
	var checkpoints: int = FlowKit.racer(simulation).checkpoints_passed
	_put_flow(simulation, variant)
	var events: Array[RaceEvent] = _step(simulation, 1, 0)
	var harm: StringName = RaceEvents.FELL if kind == &"fall" else RaceEvents.HIT
	var ended: String = "overdrive_ended" if variant == OVERDRIVE else "boost_ended"
	var expected: PackedStringArray = PackedStringArray([String(harm), "combo_changed", ended,
			"flow_lost", "chain_expired"])
	if variant == BOOST_AND_TURBO:
		expected.append("mini_turbo_ended")
	check_eq(FlowKit.types(events), expected, "the events of the tick in catalogue order, %s"
			% note)
	for event: RaceEvent in events:
		if event.type != harm:
			check_eq(event.context_tags, [kind], "%s is tagged %s, %s" % [event.type, kind, note])
	var lost: Array[RaceEvent] = Kit.events_of(events, RaceEvents.FLOW_LOST)
	check(lost.size() == 1 and lost[0].magnitude == float(METER - KEPT), "41 FLOW lost, %s" % note)
	var racer: RacerState = FlowKit.racer(simulation)
	var flow: FlowComponent = racer.flow
	check_eq(flow.meter, KEPT, "the meter keeps floor(81 / 2), %s" % note)
	check(flow.combo_count == 0 and flow.grace_ticks_left == 0, "the combo is 0, %s" % note)
	check(flow.boost.kind == BoostState.Kind.NONE and flow.boost.ticks_left == 0
			and flow.boost.cooldown_ticks_left == config.seconds_to_ticks(COOLDOWN_SECONDS),
			"the boost or the Overdrive ended and its cooldown started, %s" % note)
	var powerstep: PowerstepState = flow.powerstep
	check(powerstep.chain_count == 0 and powerstep.charge == 0
			and powerstep.last_qualified_tick == PowerstepState.NONE
			and powerstep.turbo_tier == 0 and powerstep.turbo_ticks_left == 0,
			"the chain, its charge and the mini-turbo are gone, %s" % note)
	if variant == BOOST_AND_TURBO:
		check_eq(powerstep.lockout_ticks_left, config.seconds_to_ticks(LOCKOUT_SECONDS),
				"the lockout of the ended mini-turbo started, %s" % note)
	check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_CRASH, kind).size(), 1,
			"one crash record with its kind, %s" % note)
	if kind == &"fall":
		check(racer.motion.s == GuardCourse.ANCHOR_S and racer.checkpoints_passed == checkpoints,
				"the respawn at the anchor keeps the checkpoints: %s m, %d, %s"
				% [racer.motion.s, racer.checkpoints_passed, note])
	# On until the recovery and its protection are over: no hit, no fall, no second deduction.
	var after: Array[RaceEvent] = _until_unprotected(simulation, rate)
	check_eq(Kit.events_of(after, RaceEvents.HIT).size() + Kit.events_of(after, RaceEvents.FELL)
			.size(), 0, "protection prevents a repeated hit, %s" % note)
	check_eq(Kit.events_of(after, RaceEvents.FLOW_LOST).size(), 0, "no second deduction, %s"
			% note)
	check_eq(Kit.events_of(after, RaceEvents.RECOVERED).size(), 1, "the recovery ended, %s"
			% note)
	check(not FlowKit.racer(simulation).motion.is_protected(), "the protection is over, %s"
			% note)
	check_eq(FlowKit.racer(simulation).flow.meter, KEPT, "still 40 FLOW, %s" % note)
	check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_CRASH).size(), 1,
			"one crash per recovery, %s" % note)


## A launch paid in full, then a fall into the gap beyond it with FLOW, a combo, a chain and a
## boost: the respawn puts the racer before the ramp with the checkpoints it had, the launch flown
## again with the same presses is a duplicate of each outcome, and the race ends with a finish
## after every checkpoint.
func _check_respawn(rate: int) -> void:
	var note: String = "at %d ticks per second" % rate
	var race: Guard.PlacedRace = Guard.clear_race_of(Guard.OPEN_FIXTURE, rate, SPEED)
	if not check(race != null, "the race is set up, %s" % note):
		return
	var simulation: RaceSimulation = race.simulation
	var course: RaceCourse = race.course
	var launch: LaunchOpportunity = LaunchKit.launch_of(course)
	var racing_tick: int = simulation.get_tick() - simulation.get_start_tick()
	check_eq(PerfectKit.place(simulation, course, launch.ramp.start_s - LaunchKit.LEAD_M, LANE,
			SPEED, racing_tick), OK, "placed before the ramp, %s" % note)
	var first: Dictionary = _fly(simulation, course, rate)
	check(first["closed"] and first["paid"] == LaunchKit.LAUNCH_CAP,
			"the first flight pays the trick and the landing: %s, %s" % [first, note])
	var meter: int = FlowKit.racer(simulation).flow.meter
	var keys: PackedInt64Array = FlowKit.racer(simulation).flow.ledger_keys
	# The fall, with FLOW, a combo, a chain and a boost put in one tick before it.
	var start: PackedByteArray = _placed_before(race, GuardCourse.GAP_ID)
	var harm_offset: int = _harm_offset(simulation, start, rate)
	if not check(harm_offset > 0, "the racer falls into the gap, %s" % note):
		return
	check_eq(simulation.restore(start), OK, "restored, %s" % note)
	_step(simulation, harm_offset, 0)
	var before: RacerState = FlowKit.racer(simulation)
	_put_flow(simulation, BOOST_AND_TURBO)
	var events: Array[RaceEvent] = _step(simulation, 1, 0)
	var after: RacerState = FlowKit.racer(simulation)
	check_eq(Kit.events_of(events, RaceEvents.FELL).size(), 1, "the fall, %s" % note)
	check(after.motion.s == GuardCourse.ANCHOR_S and after.motion.s < launch.ramp.start_s,
			"the respawn is before the paid ramp: %s m, %s" % [after.motion.s, note])
	check(after.checkpoints_passed == before.checkpoints_passed
			and after.stage_index == before.stage_index
			and after.checkpoints_passed == course.checkpoints.size(),
			"the respawn keeps the checkpoints: %d of %d, %s"
			% [after.checkpoints_passed, course.checkpoints.size(), note])
	check(after.flow.meter == KEPT and after.flow.combo_count == 0
			and after.flow.powerstep.charge == 0 and not after.flow.boost.is_active(),
			"the deductions of the fall, %s" % note)
	check_eq(after.flow.ledger_keys, keys, "the paid keys stay, %s" % note)
	# The launch again, with the presses of the first flight.
	var again: Dictionary = _fly(simulation, course, rate)
	check(again["closed"] and again["paid"] == 0 and again["harms"] == 0,
			"the launch after the respawn pays nothing: %s, %s" % [again, note])
	for outcome: StringName in [SkillActionValidator.OUTCOME_TRICK,
			SkillActionValidator.OUTCOME_PERFECT_LANDING]:
		check_eq(LaunchKit.records_of(simulation, outcome,
				SkillActionValidator.REASON_DUPLICATE).size(), 1,
				"%s is a duplicate after the respawn, %s" % [outcome, note])
	var flow: FlowComponent = FlowKit.racer(simulation).flow
	check(flow.meter == KEPT and flow.ledger_keys == keys,
			"meter %d and paid keys unchanged (%d FLOW before the fall), %s"
			% [flow.meter, meter, note])
	# On to the finish, over the gap in another lane.
	var rest: Array[RaceEvent] = _step(simulation, 1, InputFrame.LANE_LEFT)
	rest.append_array(_step(simulation, roundi(FINISH_LIMIT_SECONDS * float(rate)), 0, true))
	var racer: RacerState = FlowKit.racer(simulation)
	check(racer.finished and racer.checkpoints_passed == course.checkpoints.size(),
			"the racer finishes after every checkpoint: %s, %d, %s"
			% [racer.finished, racer.checkpoints_passed, note])
	check_eq(Kit.events_of(rest, RaceEvents.HIT).size() + Kit.events_of(rest, RaceEvents.FELL)
			.size(), 0, "no harm on the way to the finish, %s" % note)


## The bytes of the race with the racer `CRASH_LEAD_M` before the near face of a proxy in the
## middle lane at `SPEED`, with its FLOW, paid keys and attempts as they are.
func _placed_before(race: Guard.PlacedRace, proxy_id: int) -> PackedByteArray:
	var simulation: RaceSimulation = race.simulation
	var params: MovementParams = simulation.get_params()
	var config: SimulationConfig = Kit.load_simulation(params.ticks_per_second)
	var racing_tick: int = simulation.get_tick() - simulation.get_start_tick()
	var proxy: CollisionProxy = PerfectKit.proxy_of(race.course, proxy_id)
	var face: float = PerfectKit.near_face(proxy, config, racing_tick)
	PerfectKit.place(simulation, race.course, face - 0.5 * params.racer_length - CRASH_LEAD_M,
			LANE, SPEED, racing_tick)
	return simulation.snapshot()


## The ticks from `start` to the tick of the first hit or fall without input, or -1.
func _harm_offset(simulation: RaceSimulation, start: PackedByteArray, rate: int) -> int:
	if simulation.restore(start) != OK:
		return -1
	for offset: int in roundi(HARM_LIMIT_SECONDS * float(rate)):
		for event: RaceEvent in _step(simulation, 1, 0):
			if event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				return offset
	return -1


## Puts 81 FLOW, a combo of 4 with a long grace and a chain of two transitions (the last one in
## the tick before) into the racer, with a boost and a mini-turbo of tier 1, or an Overdrive; E up.
func _put_flow(simulation: RaceSimulation, variant: String) -> void:
	var state: RaceState = Kit.read_state(simulation)
	var flow: FlowComponent = state.racers[0].flow
	flow.meter = METER
	flow.combo_count = COMBO
	flow.grace_ticks_left = 100000
	flow.boost.kind = (BoostState.Kind.OVERDRIVE if variant == OVERDRIVE
			else BoostState.Kind.BOOST)
	flow.boost.ticks_left = ACTIVE_TICKS
	var powerstep: PowerstepState = flow.powerstep
	powerstep.modifier_held = false
	powerstep.chain_count = CHAIN
	powerstep.charge = CHAIN
	powerstep.last_qualified_tick = state.tick - 1
	powerstep.last_qualified_id = GuardCourse.BLOCKER_ID
	if variant == BOOST_AND_TURBO:
		powerstep.turbo_tier = 1
		powerstep.turbo_ticks_left = TURBO_TICKS
	check_eq(Kit.write_state(simulation, state), OK, "the FLOW state is accepted")


## Steps `count` ticks with `pressed` (E up). With `until_finished` it stops after the tick of the
## finish of the racer. Returns the events.
func _step(simulation: RaceSimulation, count: int, pressed: int,
		until_finished: bool = false) -> Array[RaceEvent]:
	var events: Array[RaceEvent] = []
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	for index: int in count:
		frame.tick = simulation.get_tick()
		frame.pressed = pressed
		var tick_events: Array[RaceEvent] = simulation.step(frames)
		events.append_array(tick_events)
		if until_finished and not Kit.events_of(tick_events, RaceEvents.FINISHED).is_empty():
			break
	return events


## Steps without input until the recovery and the protection of the racer are over.
func _until_unprotected(simulation: RaceSimulation, rate: int) -> Array[RaceEvent]:
	var events: Array[RaceEvent] = []
	var racer: RacerState = RacerState.new()
	for index: int in roundi(RECOVERY_LIMIT_SECONDS * float(rate)):
		events.append_array(_step(simulation, 1, 0))
		simulation.copy_racer_to(Guard.SLOT, racer)
		if not racer.motion.is_protected():
			break
	return events


## Flies the launch from where the racer stands: JUMP_CONTEXT in the first tick of the trick
## window and in the tick of contact (`LaunchKit.windows` once the launch is open), until the tick
## after it closed. Returns `closed`, `paid` (the FLOW of its grants) and `harms`.
func _fly(simulation: RaceSimulation, course: RaceCourse, rate: int) -> Dictionary:
	var presses: Dictionary = {}
	var opened: bool = false
	var closed: bool = false
	var paid: int = 0
	var harms: int = 0
	var state: RaceState = RaceState.new()
	var frame: InputFrame = InputFrame.new()
	var frames: Array[InputFrame] = [frame]
	for index: int in roundi(LaunchKit.LIMIT_SECONDS * float(rate)):
		frame.tick = simulation.get_tick()
		frame.pressed = int(presses.get(frame.tick, 0))
		for event: RaceEvent in simulation.step(frames):
			if event.type == RaceEvents.FLOW_GRANTED:
				paid += roundi(event.magnitude)
			elif event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				harms += 1
		simulation.copy_state_to(state)
		var launch: LaunchState = state.racers[0].launch
		if not opened and launch.is_open():
			opened = true
			var windows: Dictionary = LaunchKit.windows(rate, launch.take_off_tick,
					LaunchKit.launch_of(course), state.racers[0].motion)
			presses[int(windows["trick_first"])] = InputFrame.JUMP_CONTEXT
			presses[int(windows["landing_last"])] = InputFrame.JUMP_CONTEXT
		elif opened and not launch.is_open():
			closed = true
			break
	return {"closed": closed, "paid": paid, "harms": harms}
