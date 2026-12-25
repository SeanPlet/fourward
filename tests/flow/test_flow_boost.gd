extends "res://tests/harness/suite.gd"
## Boost and Overdrive of 01 "Boost and Overdrive" (docs/FLOW_SYSTEM.md section 5) through the
## BOOST bit of the input, in a race on a course without hazards, at 60 and at 120 ticks per
## second: nothing below 40; 40 to 99 spend 40 for x1.20 during seconds_to_ticks(1.5) ticks and
## keep the combo; 100 spends 100 for x1.25 during seconds_to_ticks(1.8) ticks and resets the
## combo; a press during a boost, an Overdrive or the cooldown of 0.5 s changes nothing, is logged
## with its reason and never extends a duration.

const FlowKit := preload("res://tests/flow/flow_kit.gd")


func test_boost_at_39_flow_changes_nothing() -> void:
	for rate: int in FlowKit.RATES:
		var note: String = "at %d ticks per second" % rate
		var pressed: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		var idle: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		FlowKit.set_flow(pressed, 0, 39, 2)
		FlowKit.set_flow(idle, 0, 39, 2)
		var events: Array[RaceEvent] = FlowKit.step_pressed(pressed, 0, InputFrame.BOOST)
		FlowKit.Kit.step_idle(idle, 1)
		check_eq(FlowKit.types(events), PackedStringArray(), "no event, %s" % note)
		var refused: Array[SkillLogEntry] = FlowKit.records(pressed, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_NOT_ENOUGH_FLOW)
		check_eq(refused.size(), 1, "logged as not_enough_flow, %s" % note)
		for tick: int in 20:
			FlowKit.Kit.step_idle(pressed, 1)
			FlowKit.Kit.step_idle(idle, 1)
		check_eq(pressed.state_hash(), idle.state_hash(), "the same race as without the press, %s"
				% note)
		var flow: FlowComponent = FlowKit.racer(pressed).flow
		check(flow.meter == 39 and flow.combo_count == 2 and not flow.boost.is_active(),
				"FLOW, combo and boost unchanged, %s" % note)


func test_boost_at_40_and_at_99_spends_40_for_its_duration_and_keeps_the_combo() -> void:
	for rate: int in FlowKit.RATES:
		var simulation_config: SimulationConfig = FlowKit.Kit.load_simulation(rate)
		var boost_ticks: int = simulation_config.seconds_to_ticks(1.5)
		var cooldown_ticks: int = simulation_config.seconds_to_ticks(0.5)
		for meter: int in [40, 99]:
			var note: String = "at %d FLOW and %d ticks per second" % [meter, rate]
			var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
			FlowKit.set_flow(simulation, 0, meter, 4)
			var start: int = simulation.get_tick()
			var events: Array[RaceEvent] = FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
			var started: Array[RaceEvent] = FlowKit.Kit.events_of(events, RaceEvents.BOOST_STARTED)
			check_eq(FlowKit.types(events), PackedStringArray(["boost_started"]), "events, %s"
					% note)
			if started.size() == 1:
				check_eq(started[0].magnitude, 40.0, "40 spent, %s" % note)
				check_eq(started[0].context_tags, [&"boost"], "tag, %s" % note)
			var flow: FlowComponent = FlowKit.racer(simulation).flow
			check_eq(flow.meter, meter - 40, "the meter after the spend, %s" % note)
			check_eq(flow.combo_count, 4, "the combo is kept, %s" % note)
			check_eq(flow.boost.kind, BoostState.Kind.BOOST, "a normal boost runs, %s" % note)
			check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_ACTIVATED,
					SkillLog.REASON_BOOST).size(), 1, "logged as a boost, %s" % note)
			# The boost drives the movement in `boost_ticks` ticks: its first and its last.
			var later: Array[RaceEvent] = FlowKit.Kit.step_idle(simulation, boost_ticks - 1)
			var ended: Array[RaceEvent] = FlowKit.Kit.events_of(later, RaceEvents.BOOST_ENDED)
			check_eq(ended.size(), 1, "the boost ended once, %s" % note)
			if ended.size() == 1:
				check_eq(ended[0].tick, start + boost_ticks - 1, "its last tick, %s" % note)
				check_eq(ended[0].context_tags, [&"expired"], "it ran out, %s" % note)
			flow = FlowKit.racer(simulation).flow
			check(flow.boost.kind == BoostState.Kind.NONE and flow.boost.cooldown_ticks_left
					== cooldown_ticks, "the cooldown of 0.5 s follows, %s" % note)
			check_eq(flow.combo_count, 4, "the combo is still kept, %s" % note)
			check_eq(flow.meter, meter - 40, "nothing more was spent, %s" % note)


func test_boost_at_100_starts_overdrive_which_spends_100_and_resets_the_combo() -> void:
	for rate: int in FlowKit.RATES:
		var overdrive_ticks: int = FlowKit.Kit.load_simulation(rate).seconds_to_ticks(1.8)
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		FlowKit.set_flow(simulation, 0, 100, 5)
		var start: int = simulation.get_tick()
		var events: Array[RaceEvent] = FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
		check_eq(FlowKit.types(events), PackedStringArray(["combo_changed", "overdrive_started"]),
				"the events in the order of the catalogue, %s" % note)
		if events.size() == 2:
			check(events[0].magnitude == 0.0 and events[0].context_tags == [&"overdrive"],
					"the combo is reset by Overdrive, %s" % note)
			check(events[1].magnitude == 100.0 and events[1].context_tags == [&"overdrive"],
					"100 spent, %s" % note)
			check(events[0].event_id < events[1].event_id, "increasing ids, %s" % note)
		var flow: FlowComponent = FlowKit.racer(simulation).flow
		check(flow.meter == 0 and flow.combo_count == 0 and flow.grace_ticks_left == 0,
				"meter and combo are 0, %s" % note)
		check_eq(flow.boost.kind, BoostState.Kind.OVERDRIVE, "Overdrive runs, %s" % note)
		var later: Array[RaceEvent] = FlowKit.Kit.step_idle(simulation, overdrive_ticks - 1)
		var ended: Array[RaceEvent] = FlowKit.Kit.events_of(later, RaceEvents.OVERDRIVE_ENDED)
		check_eq(ended.size(), 1, "Overdrive ended once, %s" % note)
		if ended.size() == 1:
			check_eq(ended[0].tick, start + overdrive_ticks - 1, "its last tick, %s" % note)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_ACTIVATED,
				SkillLog.REASON_OVERDRIVE).size(), 1, "logged as Overdrive, %s" % note)


func test_presses_during_a_boost_and_its_cooldown_change_nothing_and_never_extend_it() -> void:
	for rate: int in FlowKit.RATES:
		var simulation_config: SimulationConfig = FlowKit.Kit.load_simulation(rate)
		var boost_ticks: int = simulation_config.seconds_to_ticks(1.5)
		var cooldown_ticks: int = simulation_config.seconds_to_ticks(0.5)
		var note: String = "at %d ticks per second" % rate
		# The same boost twice: pressed in every tick, and pressed only where it is accepted.
		var spammed: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		var clean: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		FlowKit.set_flow(spammed, 0, 80, 0)
		FlowKit.set_flow(clean, 0, 80, 0)
		var start: int = spammed.get_tick()
		var accepted_again: int = start + boost_ticks + cooldown_ticks
		var started_ticks: PackedInt64Array = PackedInt64Array()
		var differences: int = 0
		var meter_changes: int = 0
		for tick: int in range(start, accepted_again + 1):
			var events: Array[RaceEvent] = FlowKit.step_pressed(spammed, 0, InputFrame.BOOST)
			FlowKit.step_pressed(clean, 0, InputFrame.BOOST if tick == start
					or tick == accepted_again else 0)
			for event: RaceEvent in FlowKit.Kit.events_of(events, RaceEvents.BOOST_STARTED):
				started_ticks.append(event.tick)
			for event: RaceEvent in FlowKit.Kit.events_of(events, RaceEvents.BOOST_ENDED):
				check_eq(event.tick, start + boost_ticks - 1, "no extension, %s" % note)
			var spammed_racer: RacerState = FlowKit.racer(spammed)
			var clean_racer: RacerState = FlowKit.racer(clean)
			if spammed_racer.motion.forward_speed != clean_racer.motion.forward_speed:
				differences += 1
			if tick > start and tick < accepted_again and spammed_racer.flow.meter != 40:
				meter_changes += 1
		check_eq(started_ticks, PackedInt64Array([start, accepted_again]),
				"accepted at the start and once the cooldown is over, %s" % note)
		check_eq(differences, 0, "ticks in which the presses changed the speed, %s" % note)
		check_eq(meter_changes, 0, "ticks in which the presses changed FLOW, %s" % note)
		check_eq(FlowKit.records(spammed, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_BOOST_ACTIVE).size(), boost_ticks - 1,
				"every press during the boost is logged as boost_active, %s" % note)
		check_eq(FlowKit.records(spammed, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_COOLDOWN).size(), cooldown_ticks,
				"every press of the cooldown is logged as cooldown, %s" % note)
		check_eq(FlowKit.racer(spammed).flow.meter, 0, "two boosts spent 80, %s" % note)
		check_eq(spammed.state_hash(), clean.state_hash(), "the same race, %s" % note)


func test_presses_during_overdrive_change_nothing_and_never_extend_it() -> void:
	for rate: int in FlowKit.RATES:
		var simulation_config: SimulationConfig = FlowKit.Kit.load_simulation(rate)
		var overdrive_ticks: int = simulation_config.seconds_to_ticks(1.8)
		var cooldown_ticks: int = simulation_config.seconds_to_ticks(0.5)
		var note: String = "at %d ticks per second" % rate
		var simulation: RaceSimulation = FlowKit.open_race(rate, PackedInt32Array([0]))
		FlowKit.set_flow(simulation, 0, 100, 3)
		var start: int = simulation.get_tick()
		FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
		# Three grants during Overdrive: 45 FLOW, enough for a boost if one could start.
		for opportunity: int in 3:
			simulation.submit_skill_event(0, FlowKit.hazard(0, 10 + opportunity, 15))
		var ended_at: PackedInt64Array = PackedInt64Array()
		for tick: int in range(start + 1, start + overdrive_ticks + cooldown_ticks):
			var events: Array[RaceEvent] = FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
			check_eq(FlowKit.Kit.events_of(events, RaceEvents.BOOST_STARTED).size(), 0,
					"no boost starts, %s" % note)
			for event: RaceEvent in FlowKit.Kit.events_of(events, RaceEvents.OVERDRIVE_ENDED):
				ended_at.append(event.tick)
		check_eq(ended_at, PackedInt64Array([start + overdrive_ticks - 1]),
				"Overdrive ends after its duration, %s" % note)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_OVERDRIVE_ACTIVE).size(), overdrive_ticks - 1,
				"every press during Overdrive is logged as overdrive_active, %s" % note)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_COOLDOWN).size(), cooldown_ticks,
				"every press of the cooldown is logged as cooldown, %s" % note)
		check_eq(FlowKit.racer(simulation).flow.meter, 45, "the grants are kept, %s" % note)
		var events: Array[RaceEvent] = FlowKit.step_pressed(simulation, 0, InputFrame.BOOST)
		check_eq(FlowKit.types(events), PackedStringArray(["boost_started"]),
				"a boost starts once the cooldown is over, %s" % note)
