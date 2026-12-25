extends "res://tests/harness/suite.gd"
## Reward groups, caps and the ledger of 01 "FLOW economy" and "Prevent double-dipping"
## (docs/FLOW_SYSTEM.md sections 3 and 4): a reward group pays once and at most 40 after the
## multiplier, a launch group at most 25 base; the meter stops at 100 and a full meter still steps
## the combo; a paid key never pays again; every refusal is logged with its reason. Every case at
## 60 and at 120 ticks per second.

const FlowKit := preload("res://tests/flow/flow_kit.gd")

## The bases of three grants of one hazard group (Powerstep and perfect dodges) and of one launch
## group (trick, landing, and one more).
const HAZARD_BASES: PackedInt32Array = [15, 10, 15]
const LAUNCH_BASES: PackedInt32Array = [10, 15, 10]


func test_a_hazard_group_pays_its_highest_base_once_and_steps_the_combo_once() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		economy.begin(1, 0)
		# A Powerstep (10) and then a perfect dodge (15) of one hazard: 10, then the 5 above it.
		check_eq(economy.grant(flow, FlowKit.hazard(0, 1, 10, 7)), 10, "first grant, %s" % note)
		check_eq(economy.grant(flow, FlowKit.hazard(0, 2, 15, 7)), 5, "second grant, %s" % note)
		check_eq(flow.meter, 15, "the group paid its highest base, %s" % note)
		check_eq(flow.combo_count, 1, "one combo step for the group, %s" % note)
		check_eq(economy.get_log().entries().back().reason, SkillLog.REASON_SHARED,
				"the second grant is logged as shared, %s" % note)
		# The other order: 15, then 10 pays nothing; still one step.
		var other: FlowComponent = FlowComponent.new()
		check_eq(economy.grant(other, FlowKit.hazard(0, 3, 15, 8)), 15, "15 first, %s" % note)
		check_eq(economy.grant(other, FlowKit.hazard(0, 4, 10, 8)), 0, "then 10 pays 0, %s" % note)
		check_eq(other.meter, 15, "15 in all, %s" % note)
		check_eq(other.combo_count, 1, "one combo step, %s" % note)
		var group: RewardGroup = other.group_of(8)
		check(group != null and group.credited_flow == 15 and group.multiplier == 1,
				"the group holds its credit and its multiplier, %s" % note)


func test_a_group_never_pays_more_than_40_after_the_multiplier() -> void:
	for rate: int in FlowKit.RATES:
		var economy: FlowEconomy = FlowKit.economy(rate)
		economy.begin(1, 0)
		for prior: int in 15:
			var tier: int = FlowKit.TIERS[prior]
			var note: String = "after %d prior events at %d ticks per second" % [prior, rate]
			var hazard: FlowComponent = _with_combo(prior)
			var paid: int = 0
			for index: int in HAZARD_BASES.size():
				paid += economy.grant(hazard, FlowKit.hazard(0, 10 + index, HAZARD_BASES[index], 1))
			check_eq(paid, mini(15 * tier, 40), "a hazard group of 15, 10, 15, %s" % note)
			check_eq(hazard.combo_count, prior + 1, "one step for the hazard group, %s" % note)
			var launch: FlowComponent = _with_combo(prior)
			paid = 0
			for index: int in LAUNCH_BASES.size():
				paid += economy.grant(launch, FlowKit.launch(0, 20 + index, LAUNCH_BASES[index], 2))
			check_eq(paid, mini(25 * tier, 40), "a launch group of 10, 15, 10, %s" % note)
			check_eq(launch.combo_count, prior + 1, "one step for the launch group, %s" % note)
		# At x5 a single base-15 grant is cut to 40, and the next one of its group pays 0.
		var flow: FlowComponent = _with_combo(12)
		check_eq(economy.grant(flow, FlowKit.hazard(0, 30, 15, 3)), 40, "75 capped at 40")
		check_eq(economy.get_log().entries().back().reason, SkillLog.REASON_CAPPED,
				"logged as capped at %d ticks per second" % rate)
		check_eq(economy.grant(flow, FlowKit.hazard(0, 31, 15, 3)), 0, "the cap is spent")
		check_eq(flow.meter, 40, "40 in all at %d ticks per second" % rate)


func test_a_launch_group_never_pays_more_than_25_base() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		economy.begin(1, 0)
		# A trick (10) and its perfect landing (15): 25 together; a third grant pays nothing.
		check_eq(economy.grant(flow, FlowKit.launch(0, 1, 10, 5)), 10, "the trick, %s" % note)
		check_eq(economy.grant(flow, FlowKit.launch(0, 2, 15, 5)), 15, "the landing, %s" % note)
		check_eq(economy.grant(flow, FlowKit.launch(0, 3, 10, 5)), 0, "a third grant, %s" % note)
		check_eq(economy.get_log().entries().back().reason, SkillLog.REASON_CAPPED,
				"the third is logged as capped, %s" % note)
		check_eq(flow.meter, 25, "25 base in all, %s" % note)
		check_eq(flow.combo_count, 1, "one combo step, %s" % note)
		# A single base above the cap is cut to it.
		var big: FlowComponent = FlowComponent.new()
		check_eq(economy.grant(big, FlowKit.launch(0, 4, 30, 6)), 25, "base 30 cut to 25, %s"
				% note)
		# At x2 the cap of 25 base is 50, and the group cap of 40 comes first.
		var doubled: FlowComponent = _with_combo(3)
		check_eq(economy.grant(doubled, FlowKit.launch(0, 5, 10, 9)), 20, "the trick at x2")
		check_eq(economy.grant(doubled, FlowKit.launch(0, 6, 15, 9)), 20, "the landing at x2")
		check_eq(doubled.meter, 40, "the group cap of 40 at x2, %s" % note)


func test_the_meter_stops_at_100_and_a_full_meter_still_steps_the_combo() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		flow.meter = 95
		economy.begin(1, 0)
		check_eq(economy.grant(flow, FlowKit.hazard(0, 1, 10)), 5, "clipped at 100, %s" % note)
		check_eq(economy.get_log().entries().back().reason, SkillLog.REASON_METER_FULL,
				"logged as meter_full, %s" % note)
		check_eq(flow.meter, 100, "the meter is full, %s" % note)
		check_eq(flow.combo_count, 1, "the combo stepped, %s" % note)
		economy.begin(2, 0)
		check_eq(economy.grant(flow, FlowKit.hazard(0, 2, 15)), 0, "nothing at 100, %s" % note)
		check_eq(flow.meter, 100, "never above 100, %s" % note)
		check_eq(flow.combo_count, 2, "combo progress at a full meter, %s" % note)
		check_eq(flow.grace_ticks_left, economy.grace_ticks(), "the grace restarted, %s" % note)
		check(flow.has_key(FlowKit.key(0, 2)), "the opportunity is used up, %s" % note)
		var entry: SkillLogEntry = economy.get_log().entries().back()
		check(entry.outcome == SkillLog.OUTCOME_GRANTED and entry.reason
				== SkillLog.REASON_METER_FULL and entry.flow_change == 0,
				"a grant of 0 at a full meter is logged, %s" % note)
		check_eq(economy.grant(flow, FlowKit.passive(0, 3, 2)), 0, "a token at 100, %s" % note)
		check_eq(flow.combo_count, 2, "a token never steps the combo, %s" % note)


func test_a_key_in_the_ledger_pays_nothing_and_is_logged_as_duplicate() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		economy.begin(1, 0)
		check_eq(economy.grant(flow, FlowKit.hazard(0, 1, 15)), 15, "paid once, %s" % note)
		economy.begin(9, 0)
		# The same key again, in its own group and in another one, skill and passive.
		var again: Array[SkillEvent] = [FlowKit.hazard(0, 1, 15), FlowKit.hazard(0, 1, 15, 44),
				FlowKit.launch(0, 1, 10, 45), FlowKit.passive(0, 1, 2)]
		for event: SkillEvent in again:
			check_eq(economy.grant(flow, event), 0, "a paid key pays nothing, %s" % note)
			var entry: SkillLogEntry = economy.get_log().entries().back()
			check(entry.outcome == SkillLog.OUTCOME_REFUSED
					and entry.reason == SkillLog.REASON_DUPLICATE and entry.key == event.key
					and entry.tick == 9 and entry.flow_change == 0,
					"refused as duplicate with its key and tick, %s" % note)
		check_eq(flow.meter, 15, "the meter did not change, %s" % note)
		check_eq(flow.combo_count, 1, "the combo did not change, %s" % note)
		check_eq(flow.ledger_keys.size(), 1, "one entry in the ledger, %s" % note)


func test_every_malformed_or_foreign_grant_is_refused_with_its_reason() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		economy.begin(1, 0)
		economy.grant(flow, FlowKit.hazard(0, 1, 10, 3))
		var negative: SkillEvent = FlowKit.hazard(0, 2, -1)
		var no_group: SkillEvent = FlowKit.hazard(0, 3, 10, 0)
		no_group.group_id = -1
		var cases: Dictionary[StringName, Array] = {
			SkillLog.REASON_INVALID: [null, SkillEvent.skill(SkillActionId.INVALID_KEY, 1,
					RewardGroup.Kind.HAZARD, 10), negative, no_group,
					FlowKit.launch(0, 4, 10, 3)],
			SkillLog.REASON_WRONG_RACER: [FlowKit.hazard(1, 5, 10), SkillEvent.skill(
					SkillActionId.create(FlowKit.Kit.RACE_ID + 1, 0, 6, 1).key(), 6,
					RewardGroup.Kind.HAZARD, 10)],
		}
		economy.begin(2, 0)
		for reason: StringName in cases:
			for event: SkillEvent in cases[reason]:
				check_eq(economy.grant(flow, event), 0, "%s pays nothing, %s" % [reason, note])
				var entry: SkillLogEntry = economy.get_log().entries().back()
				check(entry.outcome == SkillLog.OUTCOME_REFUSED and entry.reason == reason,
						"refused as %s, %s" % [reason, note])
		check_eq(flow.meter, 10, "only the first grant paid, %s" % note)
		check_eq(flow.ledger_keys.size(), 1, "no refused key entered the ledger, %s" % note)
		# A full ledger refuses the next new key.
		for opportunity: int in range(100, 100 + FlowComponent.MAX_LEDGER_ENTRIES - 1):
			flow.ledger_keys.append(FlowKit.key(0, opportunity))
			flow.ledger_groups.append(FlowComponent.NO_GROUP)
		check_eq(flow.ledger_keys.size(), FlowComponent.MAX_LEDGER_ENTRIES, "the ledger is full")
		check_eq(economy.grant(flow, FlowKit.hazard(0, 9, 10)), 0, "no room, %s" % note)
		check_eq(economy.get_log().entries().back().reason, SkillLog.REASON_LEDGER_FULL,
				"refused as ledger_full, %s" % note)


func test_the_race_refuses_grants_outside_racing_with_their_reasons() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = FlowKit.Kit.make_setup(rate, PackedInt32Array([0, 2]))
		race_setup.course = FlowKit.Kit.load_open_course(PackedFloat64Array([3.0]), 8.0)
		# Slot 2 runs at half the speed, so it is still racing when slot 0 has finished.
		race_setup.speed_scales = PackedFloat64Array([1.0, 0.5])
		var simulation: RaceSimulation = FlowKit.Kit.make_race(race_setup)
		# In the countdown.
		simulation.submit_skill_event(0, FlowKit.hazard(0, 1, 10))
		FlowKit.Kit.step_idle(simulation, 1)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_NOT_RACING).size(), 1, "refused in the countdown, %s" % note)
		FlowKit.Kit.skip_countdown(simulation)
		# A slot that has no racer, and a racer that exists.
		simulation.submit_skill_event(1, FlowKit.hazard(1, 2, 10))
		simulation.submit_skill_event(2, FlowKit.hazard(2, 3, 10))
		FlowKit.Kit.step_idle(simulation, 1)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_NO_SUCH_RACER).size(), 1, "no such racer, %s" % note)
		check_eq(FlowKit.racer(simulation, 1).flow.meter, 10, "slot 2 was paid, %s" % note)
		# Run until slot 0 has finished; a grant for it is refused, and after the end of the race.
		var guard: int = simulation.get_limit_ticks()
		while not FlowKit.racer(simulation, 0).finished and guard > 0:
			FlowKit.Kit.step_idle(simulation, 1)
			guard -= 1
		simulation.submit_skill_event(0, FlowKit.hazard(0, 4, 10))
		var events: Array[RaceEvent] = FlowKit.Kit.step_idle(simulation, 1)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_FINISHED).size(), 1, "refused after the finish, %s" % note)
		check_eq(FlowKit.Kit.events_of(events, RaceEvents.FLOW_GRANTED).size(), 0,
				"no grant event, %s" % note)
		check(not FlowKit.racer(simulation, 1).finished, "slot 2 still races, %s" % note)
		while not FlowKit.racer(simulation, 1).finished and guard > 0:
			FlowKit.Kit.step_idle(simulation, 1)
			guard -= 1
		simulation.submit_skill_event(2, FlowKit.hazard(2, 5, 10))
		FlowKit.Kit.step_idle(simulation, 1)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_NOT_RACING).size(), 2, "refused after the race ended, %s" % note)
		check_eq(FlowKit.racer(simulation, 0).flow.meter, 0, "slot 0 has no FLOW, %s" % note)


## A FLOW state with this many prior qualifying events and a running grace.
func _with_combo(prior: int) -> FlowComponent:
	var flow: FlowComponent = FlowComponent.new()
	flow.combo_count = prior
	flow.grace_ticks_left = 1000 if prior > 0 else 0
	return flow
