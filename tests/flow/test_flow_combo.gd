extends "res://tests/harness/suite.gd"
## The combo of 01 "FLOW economy" (docs/FLOW_SYSTEM.md section 2): the multiplier is the tier
## before the increment, the cap is data, the grace is race time and passive gain never changes
## the combo. Every case at 60 and at 120 ticks per second.

const FlowKit := preload("res://tests/flow/flow_kit.gd")


func test_each_tier_multiplies_by_the_combo_before_the_increment() -> void:
	for rate: int in FlowKit.RATES:
		for base: int in [10, 15]:
			var economy: FlowEconomy = FlowKit.economy(rate)
			var flow: FlowComponent = FlowComponent.new()
			economy.begin(1, 0)
			# Fifteen qualifying events in fifteen reward groups: the prior events are real.
			for prior: int in 15:
				flow.meter = 0
				var paid: int = economy.grant(flow, FlowKit.hazard(0, 100 + prior, base))
				var tier: int = FlowKit.TIERS[prior]
				var note: String = "base %d after %d prior events at %d ticks per second" % [
						base, prior, rate]
				check_eq(paid, mini(base * tier, 40), "paid, %s (group cap 40)" % note)
				check_eq(flow.combo_count, prior + 1, "combo after the grant, %s" % note)
				var entry: SkillLogEntry = economy.get_log().entries().back()
				check_eq(entry.multiplier, tier, "multiplier in the log, %s" % note)
				check_eq(economy.tier_multiplier(prior), tier, "tier, %s" % note)


func test_at_combo_3_a_perfect_slide_adds_30() -> void:
	# 01: "Example: at combo 3, a perfect slide adds 30 FLOW before opportunity cap."
	for rate: int in FlowKit.RATES:
		var economy: FlowEconomy = FlowKit.economy(rate)
		var flow: FlowComponent = FlowComponent.new()
		economy.begin(1, 0)
		for opportunity: int in 3:
			economy.grant(flow, FlowKit.hazard(0, opportunity, 1))
		check_eq(flow.combo_count, 3, "combo 3, at %d ticks per second" % rate)
		var before: int = flow.meter
		check_eq(economy.grant(flow, FlowKit.hazard(0, 50, 15)), 30, "a base-15 grant pays 30")
		check_eq(flow.meter - before, 30, "the meter rose by 30, at %d ticks per second" % rate)


func test_the_cap_set_to_x3_and_to_x2_by_data_stops_the_multiplier_there() -> void:
	for cap: int in [3, 2]:
		var data: FlowConfig = FlowKit.config()
		data.combo_multiplier_cap = cap
		check_eq(data.problems(), PackedStringArray(), "a cap of x%d is valid data" % cap)
		for rate: int in FlowKit.RATES:
			var economy: FlowEconomy = FlowKit.economy(rate, data)
			var flow: FlowComponent = FlowComponent.new()
			economy.begin(1, 0)
			for prior: int in 15:
				flow.meter = 0
				var paid: int = economy.grant(flow, FlowKit.hazard(0, 200 + prior, 10))
				var tier: int = mini(FlowKit.TIERS[prior], cap)
				check_eq(paid, 10 * tier, "cap x%d after %d prior events at %d ticks per second"
						% [cap, prior, rate])


func test_the_combo_expires_exactly_after_its_grace_and_not_one_tick_earlier() -> void:
	for rate: int in FlowKit.RATES:
		var grace: int = FlowKit.Kit.load_simulation(rate).seconds_to_ticks(5.0)
		var note: String = "at %d ticks per second" % rate
		# Three races from the same qualifying event: no further grant, a grant in the last tick
		# of the grace, a grant in the tick of the expiry.
		for later: int in [0, grace - 1, grace]:
			var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
			var granted_at: int = simulation.get_tick()
			simulation.submit_skill_event(0, FlowKit.hazard(0, 1, 10))
			FlowKit.Kit.step_idle(simulation, 1)
			check_eq(FlowKit.racer(simulation).flow.combo_count, 1, "combo 1, %s" % note)
			FlowKit.Kit.step_idle(simulation, grace - 2)
			if later == grace - 1:
				simulation.submit_skill_event(0, FlowKit.hazard(0, 2, 10))
			var events: Array[RaceEvent] = FlowKit.Kit.step_idle(simulation, 1)
			check_eq(simulation.get_tick() - 1, granted_at + grace - 1, "last tick of the grace")
			check_eq(FlowKit.Kit.events_of(events, RaceEvents.COMBO_EXPIRED).size(), 0,
					"no expiry one tick early, %s" % note)
			if later == grace:
				simulation.submit_skill_event(0, FlowKit.hazard(0, 3, 10))
			events = FlowKit.Kit.step_idle(simulation, 1)
			var expired: Array[RaceEvent] = FlowKit.Kit.events_of(events, RaceEvents.COMBO_EXPIRED)
			var combo: int = FlowKit.racer(simulation).flow.combo_count
			if later == grace - 1:
				check_eq(expired.size(), 0, "a grant in the last tick of the grace renews it")
				check_eq(combo, 2, "the combo went on, %s" % note)
			else:
				check_eq(expired.size(), 1, "the expiry exactly %d ticks after the event, %s"
						% [grace, note])
				if expired.size() == 1:
					check_eq(expired[0].tick, granted_at + grace, "tick of the expiry, %s" % note)
					check_eq(expired[0].magnitude, 1.0, "the combo that expired, %s" % note)
				check_eq(combo, 1 if later == grace else 0,
						"a grant in the tick of the expiry starts a new combo, %s" % note)
			if later == grace:
				var entry: SkillLogEntry = FlowKit.records(simulation,
						SkillLog.OUTCOME_GRANTED).back()
				check_eq(entry.multiplier, 1, "it finds the combo expired, %s" % note)


func test_passive_gain_never_changes_the_combo_or_its_grace() -> void:
	for rate: int in FlowKit.RATES:
		var economy: FlowEconomy = FlowKit.economy(rate)
		for combo: int in [0, 4, 12]:
			var flow: FlowComponent = FlowComponent.new()
			flow.combo_count = combo
			flow.grace_ticks_left = 7 if combo > 0 else 0
			economy.begin(1, 0)
			var paid: int = economy.grant(flow, economy.token_event(FlowKit.key(0, 9)))
			var note: String = "combo %d at %d ticks per second" % [combo, rate]
			check_eq(paid, 2, "a token pays its 2 FLOW unmultiplied, %s" % note)
			check_eq(flow.combo_count, combo, "the combo stays, %s" % note)
			check_eq(flow.grace_ticks_left, 7 if combo > 0 else 0, "the grace stays, %s" % note)
			for change: FlowChange in economy.changes():
				check(change.kind == FlowChange.Kind.GRANTED, "only a grant, %s" % note)
