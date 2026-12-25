extends "res://tests/harness/suite.gd"
## The Powerstep chain (01 "Powerstep — signature drift mechanic", the Powerstep row of "Perfect
## actions", "FLOW economy", "Boost and Overdrive"; 06 experiment 2; docs/FLOW_SYSTEM.md section
## 15; TD-049; plan sections 4.1 E3 and E5 and 4.4) at 60 and at 120 ticks per second, played on
## the courses of tests/flow/powerstep_kit.gd: the tiers of one to four qualified transitions and
## their mini-turbos, the chain gap, a hit, the lockout and a release while a mini-turbo runs,
## the shared reward group with the perfect dodge and the edges of the challenge window, one
## reward per hazard after a respawn, a recovery and a restore with a replay, and the variant
## `flow_only`. The values of 01 and TD-049 are written out here, not read from the data.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const PowerstepKit := preload("res://tests/flow/powerstep_kit.gd")

## 01 "Powerstep": the tiers of 1, 2 and 3 qualified transitions, the gap of a chain, the lockout
## after a mini-turbo and the FLOW of a transition; 01 "Perfect actions": a perfect dodge.
const TIER_MULTIPLIERS: PackedFloat64Array = [1.08, 1.15, 1.25]
const TIER_SECONDS: PackedFloat64Array = [0.8, 1.2, 1.8]
const TIER_TAGS: Array[StringName] = [&"powerstep", &"hyperstep", &"gold_step"]
const GAP_SECONDS: float = 1.8
const LOCKOUT_SECONDS: float = 1.5
const POWERSTEP_FLOW: int = 10
const PERFECT_FLOW: int = 15
## TD-049: the challenge window and the FLOW of a `flow_only` cashout of each tier.
const CHALLENGE_SECONDS: float = 0.4
const FLOW_ONLY_FLOW: PackedInt32Array = [8, 24, 60]
## Long enough for every run of these tests; each ends earlier by its own rule.
const RUN_SECONDS: int = 12

## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
## The restore and the replay: the default run shows them in the guard suite of task
## 02-skill-gate-suites, tests/flow/test_skill_guard_repeat.gd (E3 on the open fixture course and on
## the greybox course, at both speeds and rates: the dodge with E held, a perfect dodge and a
## qualified Powerstep in one reward group, restored to its start, to the tick after its press and
## to the tick after its grant and replayed gives the hash of the first pass in every tick, the
## meter and the paid keys of one payment, and one paying record of each outcome).
const LONG_TESTS: PackedStringArray = [
	"test_a_restore_and_a_replay_qualify_and_pay_nothing_twice",
]


func get_timeout_msec() -> int:
	return 120000


func test_one_to_four_qualified_transitions_give_the_tiers_and_mini_turbos_of_01() -> void:
	var course: RaceCourse = PowerstepKit.chain_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var approach: Dictionary = PowerstepKit.setup(course, rate, 12.0)
		var simulation: RaceSimulation = approach["simulation"]
		var config: SimulationConfig = approach["config"]
		var economy: FlowEconomy = approach["economy"]
		var params: MovementParams = approach["params"]
		var lead: int = PowerstepKit.granted_lead(approach)
		var leads: PackedInt32Array = PackedInt32Array([lead, lead, lead, lead])
		# E held through the four blockers, with a snapshot two ticks after the commitment of the
		# skid of each transition is over; each tier is cashed out from its snapshot.
		var delay: int = economy.commitment_ticks() + 2
		var chain: Dictionary = PowerstepKit.run(approach, leads, 0, 0, 0, RUN_SECONDS * rate,
				true, 0, delay)
		var qualified: Array[RaceEvent] = Kit.events_of(chain["events"],
				RaceEvents.POWERSTEP_QUALIFIED)
		var snapshots: Array[PackedByteArray] = chain["snapshots"]
		if (not check_eq(qualified.size(), 4, "four qualified transitions, %s" % note)
				or not check_eq(snapshots.size(), 4, "a snapshot after each, %s" % note)):
			continue
		var gap: int = config.seconds_to_ticks(GAP_SECONDS)
		for index: int in qualified.size():
			var tier: int = mini(index + 1, 3)
			check_eq(int(qualified[index].magnitude), tier, "the charge after transition %d, %s"
					% [index + 1, note])
			check_eq(qualified[index].context_tags, [TIER_TAGS[tier - 1]],
					"the tier tag after transition %d, %s" % [index + 1, note])
			if index > 0:
				check(qualified[index].tick - qualified[index - 1].tick <= gap,
						"transition %d within 1.8 s of the one before, %s" % [index + 1, note])
		var records: Array[SkillLogEntry] = PowerstepKit.powerstep_records(simulation)
		check_eq(PowerstepKit.reasons(records), PackedStringArray(["granted", "granted",
				"granted", "granted"]), "four distinct opportunities, each granted, %s" % note)
		for record: SkillLogEntry in records:
			check_eq(record.flow_change, POWERSTEP_FLOW * record.multiplier,
					"+10 base FLOW per transition, %s" % note)
		for count: int in [1, 2, 3, 4]:
			_check_tier_cashout(approach, snapshots[count - 1], count, leads, params)


## A release of E from the snapshot of the `count`-th transition: one cashout of its tier on the
## tick of the release, and a mini-turbo of the multiplier and the duration of 01 that drives the
## eased speed of the movement from that tick on, and then ends.
func _check_tier_cashout(approach: Dictionary, snapshot: PackedByteArray, count: int,
		leads: PackedInt32Array, params: MovementParams) -> void:
	var simulation: RaceSimulation = approach["simulation"]
	var config: SimulationConfig = approach["config"]
	var tier: int = mini(count, 3)
	var ticks: int = config.seconds_to_ticks(TIER_SECONDS[tier - 1])
	var note: String = "a release after %d transitions at %d ticks per second" % [count,
			int(approach["rate"])]
	if not check_eq(simulation.restore(snapshot), OK, "restored, %s" % note):
		return
	var release: int = simulation.get_tick()
	var branch: Dictionary = PowerstepKit.run(approach, leads, 0, 0, 0, ticks + 6, false)
	var events: Array[RaceEvent] = branch["events"]
	var cashouts: Array[RaceEvent] = Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT)
	if check_eq(cashouts.size(), 1, "one cashout, %s" % note):
		check_eq(cashouts[0].tick, release, "on the tick of the release, %s" % note)
		check_eq(int(cashouts[0].magnitude), tier, "of tier %d, %s" % [tier, note])
		check_eq(cashouts[0].context_tags, [SkillLog.REASON_MINI_TURBO, TIER_TAGS[tier - 1]],
				"tagged with its variant and its tier, %s" % note)
	var ended: Array[RaceEvent] = Kit.events_of(events, RaceEvents.MINI_TURBO_ENDED)
	if check_eq(ended.size(), 1, "one mini-turbo ends, %s" % note):
		check_eq(ended[0].tick, release + ticks - 1, "after %d ticks, %s" % [ticks, note])
		check_eq(ended[0].context_tags, [FlowEconomy.CAUSE_EXPIRED], "it expired, %s" % note)
	var record: SkillLogEntry = _last_record(simulation, SkillLog.OUTCOME_CASHOUT)
	check_eq(String(record.reason), String(SkillLog.REASON_MINI_TURBO), "the record, %s" % note)
	check_eq(record.tier, tier, "the tier of the record, %s" % note)
	check_eq(record.turbo_multiplier, TIER_MULTIPLIERS[tier - 1], "x%s, %s"
			% [TIER_MULTIPLIERS[tier - 1], note])
	check_eq(record.turbo_ticks, ticks, "for %d ticks, %s" % [ticks, note])
	var speeds: PackedFloat64Array = branch["speeds"]
	check_eq(PowerstepKit.off_eased(speeds, 0, ticks, 1.0, TIER_MULTIPLIERS[tier - 1], params),
			0, "ticks off the eased approach to x%s for %d ticks, then x1, %s"
			% [TIER_MULTIPLIERS[tier - 1], ticks, note])
	check(speeds[ticks] > params.base_speed, "the mini-turbo raises the speed, %s" % note)
	check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_QUALIFIED).size()
			+ Kit.events_of(events, RaceEvents.HIT).size(), 0,
			"no transition and no hit after the release, %s" % note)
	var powerstep: PowerstepState = PowerstepKit.powerstep(simulation)
	check(powerstep.chain_count == 0 and powerstep.charge == 0 and powerstep.turbo_tier == 0,
			"no chain and no mini-turbo afterwards, %s" % note)


func test_a_gold_step_at_the_speed_cap_and_a_release_while_its_mini_turbo_runs() -> void:
	var course: RaceCourse = PowerstepKit.chain_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at 18 m/s and %d ticks per second" % rate
		var approach: Dictionary = PowerstepKit.setup(course, rate, 18.0)
		var simulation: RaceSimulation = approach["simulation"]
		var config: SimulationConfig = approach["config"]
		var params: MovementParams = approach["params"]
		var lead: int = PowerstepKit.granted_lead(approach)
		var leads: PackedInt32Array = PackedInt32Array([lead, lead, lead, lead])
		var gold: Dictionary = PowerstepKit.run(approach, leads, 3, 1, 1, RUN_SECONDS * rate)
		var qualified: Array[RaceEvent] = Kit.events_of(gold["events"],
				RaceEvents.POWERSTEP_QUALIFIED)
		if not check_eq(qualified.size(), 3, "three qualified transitions, %s" % note):
			continue
		for index: int in 3:
			check_eq(int(qualified[index].magnitude), index + 1,
					"the charge after transition %d, %s" % [index + 1, note])
		var release: int = gold["release"]
		var ticks: int = config.seconds_to_ticks(TIER_SECONDS[2])
		var cashouts: Array[RaceEvent] = Kit.events_of(gold["events"], RaceEvents.POWERSTEP_CASHOUT)
		if check_eq(cashouts.size(), 1, "one cashout, %s" % note):
			check_eq(cashouts[0].tick, release, "on the tick of the release, %s" % note)
			check_eq(cashouts[0].context_tags, [SkillLog.REASON_MINI_TURBO, TIER_TAGS[2]],
					"a Gold Step, %s" % note)
		# E held again: the fourth transition qualifies while the Gold Step runs; its release is
		# refused and consumes the chain, and the running mini-turbo goes on unchanged.
		var again: Dictionary = PowerstepKit.run(approach, leads, 1, 1, ticks, RUN_SECONDS * rate)
		var refused: int = again["release"]
		var fourth: PackedInt64Array = again["qualified"]
		if not check_eq(fourth.size(), 1, "the fourth transition qualifies, %s" % note):
			continue
		check(refused < release + ticks - 1, "its release comes while the Gold Step runs, %s"
				% note)
		var events: Array[RaceEvent] = again["events"]
		check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT).size(), 0,
				"no second cashout, %s" % note)
		_check_consumed(events, refused, SkillLog.REASON_MINI_TURBO_ACTIVE, 1, note)
		check_eq(String(_last_record(simulation, SkillLog.OUTCOME_CASHOUT).reason),
				String(SkillLog.REASON_MINI_TURBO_ACTIVE), "the refusal is recorded, %s" % note)
		var all: Array[RaceEvent] = []
		all.append_array(gold["events"])
		all.append_array(events)
		var ended: Array[RaceEvent] = Kit.events_of(all, RaceEvents.MINI_TURBO_ENDED)
		if check_eq(ended.size(), 1, "one mini-turbo ran, %s" % note):
			check_eq(ended[0].tick, release + ticks - 1, "it ran its own ticks, %s" % note)
		var highest: float = 0.0
		for speeds: PackedFloat64Array in [gold["speeds"], again["speeds"]]:
			for speed: float in speeds:
				highest = maxf(highest, speed)
		check(highest <= params.speed_cap, "never above 18 m/s: %s, %s" % [highest, note])


func test_a_chain_lives_1_8_s_and_one_tick_more_discards_it_and_its_charge() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var approach: Dictionary = PowerstepKit.setup(course, rate, 12.0)
		var simulation: RaceSimulation = approach["simulation"]
		var config: SimulationConfig = approach["config"]
		var economy: FlowEconomy = approach["economy"]
		var gap: int = config.seconds_to_ticks(GAP_SECONDS)
		check_eq(economy.chain_gap_ticks(), gap, "the gap in ticks, %s" % note)
		# E held from the transition up to the start of tick Q + G.
		var held: Dictionary = PowerstepKit.run(approach,
				PackedInt32Array([PowerstepKit.granted_lead(approach)]), 1, gap, 0,
				RUN_SECONDS * rate)
		var qualified: PackedInt64Array = held["qualified"]
		if not check_eq(qualified.size(), 1, "one qualified transition, %s" % note):
			continue
		var at_gap: int = qualified[0] + gap
		check_eq(simulation.get_tick(), at_gap, "the race stands at tick Q + G, %s" % note)
		var before: PackedByteArray = simulation.snapshot()
		# Released in tick Q + G: cashed out, and the chain and its charge consumed in that tick.
		var events: Array[RaceEvent] = PowerstepKit.play(simulation, 1, {}, 0)
		var cashouts: Array[RaceEvent] = Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT)
		check(cashouts.size() == 1 and int(cashouts[0].magnitude) == 1,
				"a release 1.8 s after the transition cashes it out, %s" % note)
		var powerstep: PowerstepState = PowerstepKit.powerstep(simulation)
		check(powerstep.chain_count == 0 and powerstep.charge == 0,
				"the release consumes the chain and its charge on its tick, %s" % note)
		check(powerstep.turbo_tier == 1
				and powerstep.turbo_ticks_left == config.seconds_to_ticks(TIER_SECONDS[0]) - 1,
				"the mini-turbo runs from that tick, %s" % note)
		# Held one tick more: the chain expires in tick Q + G + 1; a later release gives nothing.
		check_eq(simulation.restore(before), OK, "restored, %s" % note)
		events = PowerstepKit.play(simulation, 2, {}, 2)
		var expired: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHAIN_EXPIRED)
		if check_eq(expired.size(), 1, "the chain expires once, %s" % note):
			check_eq(expired[0].tick, at_gap + 1, "in tick Q + G + 1, %s" % note)
			check_eq(expired[0].context_tags, [SkillLog.REASON_GAP], "for its gap, %s" % note)
			check_eq(int(expired[0].magnitude), 1, "with its charge, %s" % note)
		check_eq(String(_last_record(simulation, SkillLog.OUTCOME_CHAIN_EXPIRED).reason),
				String(SkillLog.REASON_GAP), "the expiry is recorded, %s" % note)
		powerstep = PowerstepKit.powerstep(simulation)
		check(powerstep.chain_count == 0 and powerstep.charge == 0, "no charge left, %s" % note)
		events = PowerstepKit.play(simulation, 3, {}, 0)
		check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT).size(), 0,
				"a later release gives no cashout, %s" % note)
		check_eq(String(_last_record(simulation, SkillLog.OUTCOME_CASHOUT).reason),
				String(SkillLog.REASON_EMPTY_CHAIN), "it finds an empty chain, %s" % note)
		var flow: FlowComponent = FlowKit.racer(simulation).flow
		check(flow.powerstep.turbo_tier == 0 and flow.meter == POWERSTEP_FLOW,
				"no mini-turbo and no FLOW from it, %s" % note)


func test_a_hit_discards_the_chain_and_its_charge_and_a_later_release_gives_nothing() -> void:
	var course: RaceCourse = PowerstepKit.chain_course()
	var second: CollisionProxy = PerfectKit.proxy_of(course, PowerstepKit.CHAIN[1])
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var approach: Dictionary = PowerstepKit.setup(course, rate, 12.0)
		var simulation: RaceSimulation = approach["simulation"]
		var params: MovementParams = approach["params"]
		var step: float = 12.0 * params.tick_seconds
		var limit: int = ceili((second.s_min - float(approach["s0"])) / step) + 10
		# The first blocker qualifies; the second is dodged three ticks after its last safe
		# initiation, E still held, and hit.
		var result: Dictionary = PowerstepKit.run(approach,
				PackedInt32Array([PowerstepKit.granted_lead(approach), -3]), 0, 0, 0, limit)
		var events: Array[RaceEvent] = result["events"]
		var hits: Array[RaceEvent] = Kit.events_of(events, RaceEvents.HIT)
		if (not check_eq(PackedInt64Array(result["qualified"]).size(), 1,
				"the first transition qualifies, %s" % note)
				or not check_eq(hits.size(), 1, "the second blocker is hit, %s" % note)):
			continue
		var expired: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHAIN_EXPIRED)
		if check_eq(expired.size(), 1, "the chain is discarded once, %s" % note):
			check_eq(expired[0].tick, hits[0].tick, "in the tick of the hit, %s" % note)
			check(expired[0].context_tags.size() == 1 and [SkillLog.REASON_MINOR,
					SkillLog.REASON_MAJOR].has(expired[0].context_tags[0]),
					"for the recovery of the hit: %s, %s" % [expired[0].context_tags, note])
			check_eq(int(expired[0].magnitude), 1, "with its charge, %s" % note)
		check_eq(PowerstepKit.reasons(PowerstepKit.powerstep_records(simulation)),
				PackedStringArray(["granted", "hit"]), "the records, %s" % note)
		var powerstep: PowerstepState = PowerstepKit.powerstep(simulation)
		check(powerstep.chain_count == 0 and powerstep.charge == 0, "no charge left, %s" % note)
		events = PowerstepKit.play(simulation, 2, {}, 0)
		check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT).size(), 0,
				"a release after the hit gives no cashout, %s" % note)
		check_eq(String(_last_record(simulation, SkillLog.OUTCOME_CASHOUT).reason),
				String(SkillLog.REASON_EMPTY_CHAIN), "it finds an empty chain, %s" % note)
		check_eq(PowerstepKit.powerstep(simulation).turbo_tier, 0, "no mini-turbo, %s" % note)


func test_a_release_inside_the_lockout_gives_no_mini_turbo_and_the_first_free_tick_does() -> void:
	var chain_course: RaceCourse = PowerstepKit.chain_course()
	var fixture: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var approach: Dictionary = PowerstepKit.setup(chain_course, rate, 12.0)
		var simulation: RaceSimulation = approach["simulation"]
		var config: SimulationConfig = approach["config"]
		var economy: FlowEconomy = approach["economy"]
		var turbo: int = config.seconds_to_ticks(TIER_SECONDS[0])
		var lockout: int = config.seconds_to_ticks(LOCKOUT_SECONDS)
		check_eq(economy.lockout_ticks(), lockout, "the lockout in ticks, %s" % note)
		var lead: int = PowerstepKit.granted_lead(approach)
		var leads: PackedInt32Array = PackedInt32Array([lead, lead, lead, lead])
		# The first transition is cashed out a tick later; E is held again, and the second one
		# qualifies after its mini-turbo, inside the lockout: its release is refused.
		var first: Dictionary = PowerstepKit.run(approach, leads, 1, 1, 1, RUN_SECONDS * rate)
		var release: int = first["release"]
		var second: Dictionary = PowerstepKit.run(approach, leads, 1, 1, 2, RUN_SECONDS * rate)
		var refused: int = second["release"]
		if not check_eq(PackedInt64Array(second["qualified"]).size(), 1,
				"the second transition qualifies, %s" % note):
			continue
		check(refused > release + turbo - 1 and refused < release + turbo + lockout,
				"its release comes after the mini-turbo and inside the lockout, %s" % note)
		var all: Array[RaceEvent] = []
		all.append_array(first["events"])
		all.append_array(second["events"])
		check_eq(Kit.events_of(all, RaceEvents.POWERSTEP_CASHOUT).size(), 1,
				"one cashout, %s" % note)
		var ended: Array[RaceEvent] = Kit.events_of(all, RaceEvents.MINI_TURBO_ENDED)
		check(ended.size() == 1 and ended[0].tick == release + turbo - 1,
				"one mini-turbo of its own ticks, %s" % note)
		_check_consumed(second["events"], refused, SkillLog.REASON_LOCKOUT, 1, note)
		var record: SkillLogEntry = _last_record(simulation, SkillLog.OUTCOME_CASHOUT)
		check(record.reason == SkillLog.REASON_LOCKOUT and record.tick == refused
				and record.tier == 1, "the refusal is recorded with its tier, %s" % note)
		var flow: FlowComponent = FlowKit.racer(simulation).flow
		check(flow.meter == 2 * POWERSTEP_FLOW and flow.powerstep.turbo_tier == 0,
				"the refused release changes neither FLOW nor speed: %d FLOW, %s"
				% [flow.meter, note])
		var speeds: PackedFloat64Array = second["speeds"]
		check(speeds[speeds.size() - 1] <= 12.0, "no mini-turbo speed, %s" % note)
		_check_lockout_edge(fixture, rate, lead, turbo, lockout)


## The edge of the lockout of a mini-turbo cashed out on the fixture course: a chain put in at the
## start of the last tick of the lockout is refused when E is released in it; one put in a tick
## later is cashed out.
func _check_lockout_edge(course: RaceCourse, rate: int, lead: int, turbo: int,
		lockout: int) -> void:
	var note: String = "the edge of the lockout at %d ticks per second" % rate
	var approach: Dictionary = PowerstepKit.setup(course, rate, 12.0)
	var simulation: RaceSimulation = approach["simulation"]
	var cashed: Dictionary = PowerstepKit.run(approach, PackedInt32Array([lead]), 1, 1, 1,
			RUN_SECONDS * rate)
	var release: int = cashed["release"]
	if not check(release != PowerstepKit.NO_TICK, "a cashout, %s" % note):
		return
	var last_locked: int = release + turbo + lockout - 1
	PowerstepKit.play(simulation, last_locked - simulation.get_tick(), {}, 0)
	var at_last: PackedByteArray = simulation.snapshot()
	check_eq(PowerstepKit.set_powerstep(simulation, 1, last_locked - 1, PerfectKit.BLOCKER, 0, 0,
			true), OK, "a chain put in, %s" % note)
	var events: Array[RaceEvent] = PowerstepKit.play(simulation, 1, {}, 0)
	check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT).size(), 0,
			"refused in the last tick of the lockout, %s" % note)
	_check_consumed(events, last_locked, SkillLog.REASON_LOCKOUT, 1, note)
	check_eq(simulation.restore(at_last), OK, "restored, %s" % note)
	PowerstepKit.play(simulation, 1, {}, 0)
	check_eq(PowerstepKit.set_powerstep(simulation, 1, last_locked, PerfectKit.BLOCKER, 0, 0,
			true), OK, "a chain put in a tick later, %s" % note)
	events = PowerstepKit.play(simulation, 1, {}, 0)
	var cashouts: Array[RaceEvent] = Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT)
	check(cashouts.size() == 1 and cashouts[0].tick == last_locked + 1,
			"cashed out in the first tick after the lockout, %s" % note)


func test_a_perfect_dodge_and_a_powerstep_of_one_hazard_share_one_reward_group() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var challenge: int = Kit.load_simulation(rate).seconds_to_ticks(CHALLENGE_SECONDS)
		var approach: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0,
				challenge)
		var simulation: RaceSimulation = approach["simulation"]
		var last: int = approach["last"]
		var window: int = approach["window"]
		var origin: int = approach["origin"]
		var clearance: int = approach["clearance"]
		var press: int = approach["press"]
		check(last - challenge >= 0, "the challenge window lies ahead, at %d" % rate)
		var cases: Array[Dictionary] = [
			{"name": "a perfect dodge with E held", "offset": last, "held": true,
				"dodge": ["granted"], "powerstep": ["shared"], "meter": PERFECT_FLOW, "charge": 1,
				"keys": 2},
			{"name": "E held, one tick before the perfect window", "offset": last - window,
				"held": true, "dodge": ["outside_window"], "powerstep": ["granted"],
				"meter": POWERSTEP_FLOW, "charge": 1, "keys": 1},
			{"name": "E held, in the first tick of the challenge window",
				"offset": last - challenge + 1, "held": true, "dodge": ["outside_window"],
				"powerstep": ["granted"], "meter": POWERSTEP_FLOW, "charge": 1, "keys": 1},
			{"name": "E held, one tick before the challenge window", "offset": last - challenge,
				"held": true, "dodge": ["outside_window"], "powerstep": ["outside_window"],
				"meter": 0, "charge": 0, "keys": 0},
			{"name": "a perfect dodge without E", "offset": last, "held": false,
				"dodge": ["granted"], "powerstep": [], "meter": PERFECT_FLOW, "charge": 0,
				"keys": 1},
		]
		for entry: Dictionary in cases:
			var note: String = "%s at %d ticks per second" % [entry["name"], rate]
			var charge: int = entry["charge"]
			var meter: int = entry["meter"]
			check_eq(simulation.restore(approach["placed"]), OK, "restored, %s" % note)
			var count: int = clearance + 3
			var events: Array[RaceEvent] = PowerstepKit.play(simulation, count,
					{int(entry["offset"]): press}, count if bool(entry["held"]) else 0)
			check_eq(PowerstepKit.reasons(PerfectKit.perfect_records(simulation)),
					PackedStringArray(entry["dodge"]), "the dodge, %s" % note)
			var records: Array[SkillLogEntry] = PowerstepKit.powerstep_records(simulation)
			check_eq(PowerstepKit.reasons(records), PackedStringArray(entry["powerstep"]),
					"the Powerstep, %s" % note)
			var flow: FlowComponent = FlowKit.racer(simulation).flow
			check_eq(flow.meter, meter, "the highest base is paid once, %s" % note)
			check_eq(flow.combo_count, 1 if meter > 0 else 0, "one combo step, %s" % note)
			check_eq(flow.powerstep.charge, charge, "the charge, %s" % note)
			check_eq(flow.ledger_keys.size(), int(entry["keys"]), "the paid keys, %s" % note)
			check_eq(flow.groups.size(), 1 if meter > 0 else 0, "one reward group, %s" % note)
			var qualified: Array[RaceEvent] = Kit.events_of(events, RaceEvents.POWERSTEP_QUALIFIED)
			check_eq(qualified.size(), charge, "qualified events, %s" % note)
			# The commitment of the skid may bring the clearance tick one tick later than at the
			# steady speed: the Powerstep is decided in the tick that resolves the dodge.
			var dodge_tick: int = PerfectKit.perfect_records(simulation)[0].tick
			check(dodge_tick >= origin + clearance, "the dodge resolves at the clearance, %s"
					% note)
			for event: RaceEvent in qualified:
				check_eq(event.tick, dodge_tick, "in the tick of the dodge, %s" % note)
			for record: SkillLogEntry in records:
				var paid: int = POWERSTEP_FLOW if record.reason == &"granted" else 0
				check_eq(record.flow_change, paid, "the FLOW of the Powerstep record, %s" % note)


func test_the_same_hazard_after_a_respawn_or_a_recovery_qualifies_no_second_time() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var challenge: int = Kit.load_simulation(rate).seconds_to_ticks(CHALLENGE_SECONDS)
		var approach: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0,
				challenge)
		var simulation: RaceSimulation = approach["simulation"]
		var last: int = approach["last"]
		var press: int = approach["press"]
		# Qualified and perfect; then the racer is put back before the blocker (a respawn) and
		# dodges it in the window again with E held.
		_run_held(approach, {last: press})
		var events: Array[RaceEvent] = _again_held(approach, {last: press})
		_check_duplicate(simulation, events, PERFECT_FLOW, 1, 2, "after a respawn, %s" % note)
		# Too late with E held: a hit, then the same hazard after the recovery.
		events = _run_held(approach, {last + 1: press})
		check_eq(PowerstepKit.reasons(PowerstepKit.powerstep_records(simulation)),
				PackedStringArray(["hit"]), "a skid into the blocker is a hit, %s" % note)
		check_eq(Kit.events_of(events, RaceEvents.HIT).size(), 1, "it hits, %s" % note)
		PowerstepKit.play(simulation, 3 * rate, {}, 0)
		events = _again_held(approach, {last: press})
		_check_duplicate(simulation, events, 0, 0, 0, "after the recovery, %s" % note)


func test_a_restore_and_a_replay_qualify_and_pay_nothing_twice() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var approach: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0)
		var simulation: RaceSimulation = approach["simulation"]
		var last: int = approach["last"]
		var press: int = approach["press"]
		var count: int = int(approach["clearance"]) + 3
		check_eq(simulation.restore(approach["placed"]), OK, "restored, %s" % note)
		var snapshots: Array[PackedByteArray] = []
		var hashes: PackedInt64Array = PackedInt64Array()
		for offset: int in count:
			snapshots.append(simulation.snapshot())
			PowerstepKit.play(simulation, 1, {0: press} if offset == last else {}, 1)
			hashes.append(simulation.state_hash())
		var flow: FlowComponent = FlowKit.racer(simulation).flow
		var paid: PackedInt64Array = flow.ledger_keys
		check(paid.size() == 2 and flow.meter == PERFECT_FLOW and flow.powerstep.charge == 1,
				"a perfect dodge and a Powerstep in one group, %s" % note)
		for from: int in [0, last, last + 2, count - 3, count - 2]:
			check_eq(simulation.restore(snapshots[from]), OK, "restore to %d, %s" % [from, note])
			var differences: int = 0
			for offset: int in range(from, count):
				PowerstepKit.play(simulation, 1, {0: press} if offset == last else {}, 1)
				differences += 1 if simulation.state_hash() != hashes[offset] else 0
			check_eq(differences, 0, "hashes that differ after a restore to %d, %s" % [from, note])
			flow = FlowKit.racer(simulation).flow
			check(flow.meter == PERFECT_FLOW and flow.ledger_keys == paid
					and flow.powerstep.charge == 1, "paid and charged once, %s" % note)
			check_eq(PowerstepKit.reasons(PowerstepKit.powerstep_records(simulation)),
					PackedStringArray(["shared"]), "one Powerstep record after a restore to %d, %s"
					% [from, note])


func test_the_flow_only_variant_grants_flow_instead_of_a_mini_turbo() -> void:
	var flow_only: FlowConfig = FlowKit.config()
	flow_only.powerstep_cashout_variant = FlowConfig.CashoutVariant.FLOW_ONLY
	check_eq(flow_only.problems(), PackedStringArray(), "the variant is valid data")
	var fixture: RaceCourse = PerfectKit.fixture_course()
	var chain_course: RaceCourse = PowerstepKit.chain_course()
	for rate: int in PowerstepKit.RATES:
		var note: String = "flow_only at %d ticks per second" % rate
		var approach: Dictionary = PowerstepKit.setup(fixture, rate, 12.0, flow_only)
		var simulation: RaceSimulation = approach["simulation"]
		var config: SimulationConfig = approach["config"]
		var lockout: int = config.seconds_to_ticks(LOCKOUT_SECONDS)
		var lead: int = PowerstepKit.granted_lead(approach)
		# Tier 1: E released a tick after the transition.
		var held: Dictionary = PowerstepKit.run(approach, PackedInt32Array([lead]), 1, 1, 0,
				RUN_SECONDS * rate)
		var release: int = held["release"]
		if not check_eq(simulation.get_tick(), release, "the race stands at the release, %s"
				% note):
			continue
		var before: PackedByteArray = simulation.snapshot()
		var events: Array[RaceEvent] = PowerstepKit.play(simulation, 1, {}, 0)
		_check_flow_cashout(simulation, events, 1, POWERSTEP_FLOW + FLOW_ONLY_FLOW[0], note)
		var flow: FlowComponent = FlowKit.racer(simulation).flow
		check(flow.powerstep.lockout_ticks_left == lockout and flow.combo_count == 1,
				"the lockout starts at the cashout, which steps no combo, %s" % note)
		var after: int = simulation.state_hash()
		check_eq(simulation.restore(before), OK, "restored, %s" % note)
		PowerstepKit.play(simulation, 1, {}, 0)
		check(simulation.state_hash() == after and FlowKit.racer(simulation).flow.meter
				== POWERSTEP_FLOW + FLOW_ONLY_FLOW[0], "a replay pays the cashout once, %s" % note)
		# The lockout: a chain put in at the start of tick R + K is refused, a tick later it pays.
		PowerstepKit.play(simulation, lockout - 1, {}, 0)
		var at_last: PackedByteArray = simulation.snapshot()
		var last_locked: int = simulation.get_tick()
		check_eq(last_locked, release + lockout, "the last tick of the lockout, %s" % note)
		PowerstepKit.set_powerstep(simulation, 1, last_locked - 1, PerfectKit.TRAIN, 0, 0, true)
		events = PowerstepKit.play(simulation, 1, {}, 0)
		check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT).size(), 0,
				"refused in the lockout, %s" % note)
		_check_consumed(events, last_locked, SkillLog.REASON_LOCKOUT, 1, note)
		check_eq(simulation.restore(at_last), OK, "restored, %s" % note)
		PowerstepKit.play(simulation, 1, {}, 0)
		PowerstepKit.set_powerstep(simulation, 1, last_locked, PerfectKit.TRAIN, 0, 0, true)
		events = PowerstepKit.play(simulation, 1, {}, 0)
		_check_flow_cashout(simulation, events, 1, POWERSTEP_FLOW + 2 * FLOW_ONLY_FLOW[0],
				"after the lockout, %s" % note)
		# Tier 2: a chain of two put in at the place of the racer.
		check_eq(simulation.restore(approach["placed"]), OK, "restored, %s" % note)
		PowerstepKit.set_powerstep(simulation, 2, simulation.get_tick() - 1, PerfectKit.BLOCKER, 0,
				0, true, 0)
		events = PowerstepKit.play(simulation, 1, {}, 0)
		_check_flow_cashout(simulation, events, 2, FLOW_ONLY_FLOW[1], "tier 2, %s" % note)
		# Tier 3, played on the chain course: three transitions of 10, then 60.
		var three: Dictionary = PowerstepKit.setup(chain_course, rate, 12.0, flow_only)
		var lead_leads: PackedInt32Array = PackedInt32Array([lead, lead, lead, lead])
		var gold: Dictionary = PowerstepKit.run(three, lead_leads, 3, 1, 1, RUN_SECONDS * rate)
		events = gold["events"]
		var cashed: Array[RaceEvent] = []
		for event: RaceEvent in events:
			if event.tick == int(gold["release"]):
				cashed.append(event)
		_check_flow_cashout(three["simulation"], cashed, 3,
				3 * POWERSTEP_FLOW + FLOW_ONLY_FLOW[2], "tier 3, %s" % note)
		var highest: float = 0.0
		for speed: float in PackedFloat64Array(gold["speeds"]):
			highest = maxf(highest, speed)
		check(highest <= 12.0, "no mini-turbo speed: %s m/s, %s" % [highest, note])


## The events of a tick with a `flow_only` cashout of `tier`: the cashout with its tags, the grant
## of the FLOW of the tier, no mini-turbo; then the meter.
func _check_flow_cashout(simulation: RaceSimulation, events: Array[RaceEvent], tier: int,
		meter: int, note: String) -> void:
	var cashouts: Array[RaceEvent] = Kit.events_of(events, RaceEvents.POWERSTEP_CASHOUT)
	if check_eq(cashouts.size(), 1, "one cashout, %s" % note):
		check_eq(int(cashouts[0].magnitude), tier, "of tier %d, %s" % [tier, note])
		check_eq(cashouts[0].context_tags, [SkillLog.REASON_FLOW_ONLY, TIER_TAGS[tier - 1]],
				"tagged flow_only and its tier, %s" % note)
	var grants: Array[RaceEvent] = Kit.events_of(events, RaceEvents.FLOW_GRANTED)
	check(grants.size() == 1 and int(grants[0].magnitude) == FLOW_ONLY_FLOW[tier - 1],
			"%d FLOW granted, %s" % [FLOW_ONLY_FLOW[tier - 1], note])
	var flow: FlowComponent = FlowKit.racer(simulation).flow
	check(flow.powerstep.turbo_tier == 0 and flow.powerstep.chain_count == 0,
			"no mini-turbo, and the chain consumed, %s" % note)
	check_eq(flow.meter, meter, "the meter, %s" % note)
	var record: SkillLogEntry = _last_record(simulation, SkillLog.OUTCOME_CASHOUT)
	check(record.reason == SkillLog.REASON_FLOW_ONLY and record.tier == tier
			and record.flow_change == FLOW_ONLY_FLOW[tier - 1] and record.turbo_ticks == 0,
			"the record of the cashout, %s" % note)
	var key: SkillActionId = SkillActionId.from_key(record.key)
	check(key != null and key.action == SkillOpportunity.CASHOUT_ACTION_CODE
			and flow.has_key(record.key), "its key is paid once, %s" % note)


## A refused release with a chain: the chain and its charge are consumed in `tick` with the
## refusal as the tag of its `chain_expired`.
func _check_consumed(events: Array[RaceEvent], tick: int, reason: StringName, charge: int,
		note: String) -> void:
	var expired: Array[RaceEvent] = Kit.events_of(events, RaceEvents.CHAIN_EXPIRED)
	if check_eq(expired.size(), 1, "the refused release consumes the chain, %s" % note):
		check_eq(expired[0].tick, tick, "in the tick of the release, %s" % note)
		check_eq(expired[0].context_tags, [reason], "tagged %s, %s" % [reason, note])
		check_eq(int(expired[0].magnitude), charge, "with its charge, %s" % note)


## Restores the placed race of an approach and plays the clearance tick and three more with E held
## and the presses. Returns the events.
func _run_held(approach: Dictionary, presses: Dictionary) -> Array[RaceEvent]:
	var simulation: RaceSimulation = approach["simulation"]
	check_eq(simulation.restore(approach["placed"]), OK, "the placed race is restored")
	var count: int = int(approach["clearance"]) + 3
	return PowerstepKit.play(simulation, count, presses, count)


## Puts the racer of an approach back to its place, later in the race, with its FLOW, its chain
## and its skill attempts (a respawn before the hazard), and plays the presses with E held.
func _again_held(approach: Dictionary, presses: Dictionary) -> Array[RaceEvent]:
	var simulation: RaceSimulation = approach["simulation"]
	var racing_tick: int = simulation.get_tick() - simulation.get_start_tick() + 1
	check_eq(PerfectKit.place(simulation, approach["course"], approach["s0"],
			PerfectKit.MIDDLE_LANE, approach["speed"], racing_tick), OK, "the racer is put back")
	var count: int = int(approach["clearance"]) + 3
	return PowerstepKit.play(simulation, count, presses, count)


## The second approach of a hazard: the dodge and the Powerstep are duplicates, nothing qualifies
## or is paid again, and the meter, the charge and the paid keys stay.
func _check_duplicate(simulation: RaceSimulation, events: Array[RaceEvent], meter: int,
		charge: int, keys: int, note: String) -> void:
	var dodges: PackedStringArray = PowerstepKit.reasons(PerfectKit.perfect_records(simulation))
	var powersteps: PackedStringArray = PowerstepKit.reasons(
			PowerstepKit.powerstep_records(simulation))
	check(dodges.size() == 2 and dodges[1] == "duplicate", "the dodge is a duplicate: %s, %s"
			% [dodges, note])
	check(powersteps.size() == 2 and powersteps[1] == "duplicate",
			"the Powerstep is a duplicate: %s, %s" % [powersteps, note])
	check_eq(Kit.events_of(events, RaceEvents.POWERSTEP_QUALIFIED).size()
			+ Kit.events_of(events, RaceEvents.FLOW_GRANTED).size(), 0,
			"nothing qualifies or is paid again, %s" % note)
	var flow: FlowComponent = FlowKit.racer(simulation).flow
	check(flow.meter == meter and flow.powerstep.charge == charge
			and flow.ledger_keys.size() == keys, "meter %d, charge %d and %d keys stay, %s"
			% [flow.meter, flow.powerstep.charge, flow.ledger_keys.size(), note])


## The newest record of the skill log with the outcome; an empty record if there is none.
func _last_record(simulation: RaceSimulation, outcome: StringName) -> SkillLogEntry:
	var found: Array[SkillLogEntry] = FlowKit.records(simulation, outcome)
	if found.is_empty():
		return SkillLogEntry.new()
	return found[found.size() - 1]
