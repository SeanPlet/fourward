extends "res://tests/harness/suite.gd"
## The rewards of the rails through the race on the fixture course of tests/race/rail_kit.gd (task
## 03-rail-grinding; docs/FLOW_SYSTEM.md section 20; docs/TECHNICAL_PLAN.md TD-058; 01 "Perfect
## actions": "Rail grind ... 10", "Perfect route transition ... 20"; row C3 of
## docs/plans/PHASE_03.md section 4.2), at 60 and 120 ticks per second and at 12 and 18 m/s: what
## is paid, once per id, with the combo, the cap of a group and the full meter of
## docs/FLOW_SYSTEM.md, and the reason of every outcome in the skill log.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

const GRIND: StringName = SkillActionValidator.OUTCOME_RAIL_GRIND
const TRANSITION: StringName = SkillActionValidator.OUTCOME_ROUTE_TRANSITION
const ACTION: StringName = RaceEvents.PERFECT_ACTION
## 01 "FLOW economy": "Per-hazard total FLOW after multiplier capped at 40".
const GROUP_CAP: int = 40


func get_timeout_msec() -> int:
	return 20000


func test_a_clean_grind_pays_ten_once_per_rail() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var key: int = _key(Rails.RAIL_C, GrindRail.ACTION_CODE)
			Rails.put_on_rail(simulation, Rails.RAIL_C, Rails.C_END - 1.0, speed)
			var entry_tick: int = simulation.get_tick() - 1
			var events: Array[RaceEvent] = Rails.step_until(simulation, RaceEvents.GRIND_ENDED, 60)
			check_eq(Rails.tagged(events, ACTION, Rails.RAIL_C, GRIND).size(), 1,
					"perfect_action with the tag rail_grind, %s" % note)
			var records: Array[SkillLogEntry] = Rails.records(simulation, GRIND, Rails.RAIL_C)
			if check_eq(records.size(), 1, "one record, %s" % note):
				var record: SkillLogEntry = records[0]
				check_eq(record.reason, SkillActionValidator.REASON_GRANTED, "granted, %s" % note)
				check(record.base_flow == Rails.GRIND_FLOW and record.multiplier == 1
						and record.flow_change == Rails.GRIND_FLOW,
						"10 base at x1 pays 10, %s" % note)
				check(record.meter_after == Rails.GRIND_FLOW and record.combo_after == 1,
						"the meter and the combo after it, %s" % note)
				check(record.key == key and record.group_id == Rails.RAIL_C
						and record.slot == 0 and record.start_tick == entry_tick
						and record.tick == simulation.get_tick() - 1,
						"its key, its group and its ticks, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.flow.meter == Rails.GRIND_FLOW and racer.flow.has_key(key),
					"the meter holds 10 and the ledger the key, %s" % note)
			# The same rail again: the ledger refuses a second payment.
			Rails.put_on_rail(simulation, Rails.RAIL_C, Rails.C_END - 1.0, speed)
			events = Rails.step_until(simulation, RaceEvents.GRIND_ENDED, 60)
			check(Kit.events_of(events, ACTION).is_empty()
					and Kit.events_of(events, RaceEvents.FLOW_GRANTED).is_empty(),
					"no payment the second time, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_C), "granted,duplicate",
					"the records of the rail, %s" % note)
			check_eq(Rails.records(simulation, GRIND, Rails.RAIL_C)[1].flow_change, 0,
					"the duplicate pays nothing, %s" % note)
			check_eq(Rails.racer(simulation).flow.meter, Rails.GRIND_FLOW,
					"the meter is as before, %s" % note)


func test_a_fall_pays_nothing_and_leaves_the_rail_unpaid_for_a_later_clean_grind() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var key: int = _key(Rails.RAIL_B, GrindRail.ACTION_CODE)
			var events: Array[RaceEvent] = _hop_into_the_gap(simulation, speed)
			check_eq(Kit.events_of(events, RaceEvents.FELL).size(), 1, "it falls, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty()
					and Kit.events_of(events, RaceEvents.FLOW_GRANTED).is_empty(),
					"nothing is paid, %s" % note)
			var records: Array[SkillLogEntry] = Rails.records(simulation, GRIND, Rails.RAIL_B)
			if check_eq(records.size(), 1, "one record, %s" % note):
				check(records[0].reason == SkillActionValidator.REASON_FELL
						and records[0].flow_change == 0 and records[0].multiplier == 0,
						"with the reason fell and no payment, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.flow.meter == 0 and not racer.flow.has_key(key),
					"the meter is empty and the ledger has no key of the rail, %s" % note)
			# A later grind of that rail to its end is its first payment.
			Rails.put_on_rail(simulation, Rails.RAIL_B, Rails.B_END - 1.0, speed)
			events = Rails.step_until(simulation, ACTION, 120)
			check_eq(Rails.tagged(events, ACTION, Rails.RAIL_B, GRIND).size(), 1,
					"the clean exit is paid, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_B), "fell,granted",
					"the records of the rail, %s" % note)
			check_eq(Rails.racer(simulation).flow.meter, Rails.GRIND_FLOW,
					"the meter holds 10, %s" % note)


func test_a_transfer_pays_the_rail_and_twenty_for_the_transition_once() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var press_tick: int = simulation.get_tick()
			var events: Array[RaceEvent] = _transfer(simulation, speed)
			check_eq(Rails.tagged(events, ACTION, Rails.TRANSFER, TRANSITION).size(), 1,
					"perfect_action with the tag route_transition, %s" % note)
			var records: Array[SkillLogEntry] = Rails.records(simulation, TRANSITION,
					Rails.TRANSFER)
			if check_eq(records.size(), 1, "one record of the transfer, %s" % note):
				var record: SkillLogEntry = records[0]
				check_eq(record.reason, SkillActionValidator.REASON_GRANTED, "granted, %s" % note)
				check(record.base_flow == Rails.TRANSITION_FLOW and record.multiplier == 1
						and record.flow_change == Rails.TRANSITION_FLOW,
						"20 base at x1 pays 20, %s" % note)
				check(record.key == _key(Rails.TRANSFER, RailTransfer.ACTION_CODE)
						and record.group_id == Rails.TRANSFER and record.start_tick == press_tick,
						"its key, its group and the tick of the press, %s" % note)
				check(record.meter_after == Rails.GRIND_FLOW + Rails.TRANSITION_FLOW
						and record.combo_after == 2, "the meter and the combo after it, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted",
					"the rail that it left is paid, %s" % note)
			# The same transfer again: neither id is paid twice.
			events = _transfer(simulation, speed)
			check(Kit.events_of(events, ACTION).is_empty()
					and Kit.events_of(events, RaceEvents.FLOW_GRANTED).is_empty(),
					"no payment the second time, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER), "granted,duplicate",
					"the records of the transfer, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted,duplicate",
					"the records of the rail, %s" % note)
			check_eq(Rails.racer(simulation).flow.meter, Rails.GRIND_FLOW + Rails.TRANSITION_FLOW,
					"the meter is as before, %s" % note)


func test_a_hop_during_a_transfer_pays_the_rail_at_its_landing_and_not_the_transfer() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var transfer_key: int = _key(Rails.TRANSFER, RailTransfer.ACTION_CODE)
			Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.TRANSFER_S, speed)
			var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_RIGHT)
			check_eq(Rails.tagged(events, RaceEvents.TRANSFER_STARTED, Rails.TRANSFER,
					GrindJudge.TAG_RIGHT).size(), 1, "the transfer starts, %s" % note)
			# The hop in the next tick, inside the lane change of the transfer: the condition of
			# the transition (the arrival on the other rail) is not met.
			events = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_ENDED, Rails.RAIL_A,
					GrindJudge.TAG_HOP).size(), 1, "the hop ends the grind, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty()
					and Kit.events_of(events, RaceEvents.FLOW_GRANTED).is_empty(),
					"nothing is paid at the hop, %s" % note)
			var records: Array[SkillLogEntry] = Rails.records(simulation, TRANSITION,
					Rails.TRANSFER)
			if check_eq(records.size(), 1, "one record of the transfer, %s" % note):
				check(records[0].reason == SkillActionValidator.REASON_NOT_CLEARED
						and records[0].flow_change == 0 and records[0].multiplier == 0,
						"with the reason not_cleared and no payment, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.motion.mode == MotionState.Mode.AIRBORNE
					and racer.grind.rail_id == Rails.NONE and racer.grind.transfer_id == Rails.NONE
					and racer.grind.exit_rail_id == Rails.RAIL_A,
					"it is in the air, on no rail, with the exit from rail A undecided, %s" % note)
			# It comes down on the ground of the lane of rail B, behind the entry volume of that
			# rail: a clean exit of rail A.
			events = Rails.step_until(simulation, ACTION, 120)
			check_eq(Rails.tagged(events, ACTION, Rails.RAIL_A, GRIND).size(), 1,
					"the rail is paid at the landing, %s" % note)
			check(Rails.tagged(events, ACTION, Rails.TRANSFER, TRANSITION).is_empty()
					and Kit.events_of(events, RaceEvents.GRIND_STARTED).is_empty(),
					"no transition is paid and it snapped on to no rail, %s" % note)
			racer = Rails.racer(simulation)
			check(racer.motion.mode == MotionState.Mode.GROUNDED
					and racer.motion.lane_from == Rails.B_LANE
					and racer.motion.lane_to == Rails.B_LANE and racer.grind.is_idle(),
					"it landed in the lane of rail B with nothing open, %s" % note)
			check(racer.flow.meter == Rails.GRIND_FLOW and not racer.flow.has_key(transfer_key),
					"the meter holds 10 and the ledger no key of the transfer, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted",
					"the record of the rail, %s" % note)
			# The transfer was not paid, so a later transfer that completes is its first payment;
			# the rail is paid already.
			events = _transfer(simulation, speed)
			check_eq(Rails.tagged(events, ACTION, Rails.TRANSFER, TRANSITION).size(), 1,
					"a later transfer is paid, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER), "not_cleared,granted",
					"the records of the transfer, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted,duplicate",
					"the records of the rail, %s" % note)
			check_eq(Rails.racer(simulation).flow.meter, Rails.GRIND_FLOW + Rails.TRANSITION_FLOW,
					"the meter holds 30, %s" % note)


func test_the_combo_the_cap_of_a_group_and_the_full_meter_hold() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			# Six prior events: x3. The rail pays 30; the transition would pay 60 and its group
			# is capped at 40.
			Rails.set_flow(simulation, 0, 6)
			_transfer(simulation, speed)
			var rail: Array[SkillLogEntry] = Rails.records(simulation, GRIND, Rails.RAIL_A)
			var transfer: Array[SkillLogEntry] = Rails.records(simulation, TRANSITION,
					Rails.TRANSFER)
			if check(rail.size() == 1 and transfer.size() == 1, "one record each, %s" % note):
				check(rail[0].multiplier == 3 and rail[0].flow_change == 3 * Rails.GRIND_FLOW,
						"the rail pays 10 x 3, %s" % note)
				check(transfer[0].multiplier == 3 and transfer[0].flow_change == GROUP_CAP
						and transfer[0].reason == SkillActionValidator.REASON_GRANTED,
						"the transition pays the cap of its group, 40, %s" % note)
				check(transfer[0].meter_after == 3 * Rails.GRIND_FLOW + GROUP_CAP
						and transfer[0].combo_after == 8, "the meter and the combo, %s" % note)
			# A full meter: the grind counts for the combo and pays nothing.
			Rails.put_on_rail(simulation, Rails.RAIL_C, Rails.C_END - 1.0, speed)
			Rails.set_flow(simulation, 100, 0)
			var events: Array[RaceEvent] = Rails.step_until(simulation, RaceEvents.GRIND_ENDED, 60)
			check_eq(Rails.tagged(events, ACTION, Rails.RAIL_C, GRIND).size(), 1,
					"the grind is a perfect action, %s" % note)
			var full: Array[SkillLogEntry] = Rails.records(simulation, GRIND, Rails.RAIL_C)
			if check_eq(full.size(), 1, "one record, %s" % note):
				check(full[0].reason == SkillActionValidator.REASON_METER_FULL_COMBO_ONLY
						and full[0].flow_change == 0 and full[0].meter_after == 100
						and full[0].combo_after == 1,
						"meter_full_combo_only: no FLOW, the combo steps, %s" % note)


func test_a_rail_and_its_transfer_in_one_reward_group_pay_the_highest_base_once() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var course: RaceCourse = Rails.build()
			course.rail_transfers[0].group_id = Rails.RAIL_A
			var simulation: RaceSimulation = Rails.make_race(rate, speed, course)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			_transfer(simulation, speed)
			var transfer: Array[SkillLogEntry] = Rails.records(simulation, TRANSITION,
					Rails.TRANSFER)
			if check_eq(transfer.size(), 1, "one record of the transfer, %s" % note):
				check(transfer[0].flow_change == Rails.TRANSITION_FLOW - Rails.GRIND_FLOW
						and transfer[0].group_id == Rails.RAIL_A,
						"it pays what the group of the rail still owes, 10, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.flow.meter == Rails.TRANSITION_FLOW and racer.flow.combo_count == 1,
					"the group paid its highest base, 20, and stepped the combo once, %s" % note)


func test_a_technical_connector_pays_twenty_for_a_take_off_inside_its_window() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var window: int = Kit.load_simulation(rate).seconds_to_ticks(Rails.WINDOW_SECONDS)
			# The take-off in the first tick of the window, and one tick before it.
			for late: bool in [false, true]:
				var simulation: RaceSimulation = Rails.make_race(rate, speed)
				if not check_not_null(simulation, "the race is set up, %s" % note):
					continue
				var params: MovementParams = simulation.get_params()
				var step: float = speed * params.tick_seconds
				var ticks_before: int = window if late else window - 1
				Rails.put_on_ground(simulation, Rails.FORK_S - (float(ticks_before) + 0.5) * step,
						4, speed)
				var jump_tick: int = simulation.get_tick()
				var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
				events.append_array(Kit.step_idle(simulation, ticks_before - 1))
				check_eq(Rails.racer(simulation).motion.route_id, 0,
						"one tick before the crossing it is on the main route, %s" % note)
				events.append_array(Rails.step(simulation))
				var racer: RacerState = Rails.racer(simulation)
				check(racer.motion.route_id == 1 and racer.motion.mode == MotionState.Mode.AIRBORNE,
						"it crosses the connector in the air, %d ticks after the take-off, %s"
						% [ticks_before, note])
				check_eq(racer.grind.transition_id, Rails.NONE if late else Rails.TRANSITION,
						"the transition that is open, %s" % note)
				var air: int = Rails.air_ticks(params, 0.0, params.jump_speed)
				events.append_array(Kit.step_idle(simulation, air - ticks_before - 1))
				racer = Rails.racer(simulation)
				check(racer.motion.mode == MotionState.Mode.GROUNDED and racer.motion.route_id == 1,
						"it lands on the branch, %s" % note)
				check_eq(Rails.tagged(events, ACTION, Rails.TRANSITION, TRANSITION).size(),
						0 if late else 1, "perfect_action of the transition, %s" % note)
				var records: Array[SkillLogEntry] = Rails.records(simulation, TRANSITION,
						Rails.TRANSITION)
				if not check_eq(records.size(), 1, "one record, %s" % note):
					continue
				check_eq(records[0].start_tick, jump_tick, "it names the take-off, %s" % note)
				if late:
					check(records[0].reason == SkillActionValidator.REASON_OUTSIDE_WINDOW
							and records[0].flow_change == 0 and racer.flow.meter == 0,
							"outside_window: no bonus, %s" % note)
				else:
					check(records[0].reason == SkillActionValidator.REASON_GRANTED
							and records[0].flow_change == Rails.TRANSITION_FLOW
							and records[0].base_flow == Rails.TRANSITION_FLOW
							and records[0].group_id == Rails.TRANSITION
							and records[0].key == _key(Rails.TRANSITION, RailTransfer.ACTION_CODE)
							and racer.flow.meter == Rails.TRANSITION_FLOW,
							"granted: 20 at the landing, %s" % note)
					check(racer.grind.is_idle(), "nothing is open after it, %s" % note)


func test_a_technical_connector_pays_nothing_on_the_ground_or_before_a_fall() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			var step: float = speed * params.tick_seconds
			# On the ground: the connector moves the racer, without a bonus.
			Rails.put_on_ground(simulation, Rails.FORK_S - 1.5 * step, 4, speed)
			var events: Array[RaceEvent] = Kit.step_idle(simulation, 2)
			check_eq(Rails.racer(simulation).motion.route_id, 1, "it is on the branch, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty(), "no perfect_action, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSITION), "not_airborne",
					"the record of the transition, %s" % note)
			# In the air inside the window, from lane 3, so that the jump comes down in the gap
			# of the branch: the open transition closes with the fall.
			var air: int = Rails.air_ticks(params, 0.0, params.jump_speed)
			Rails.put_on_ground(simulation, Rails.FORK_S + Rails.BRANCH_GAP_S - float(air) * step,
					3, speed)
			events = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			events.append_array(Kit.step_idle(simulation, air - 2))
			var flying: RacerState = Rails.racer(simulation)
			check(flying.motion.route_id == 1 and flying.grind.transition_id == Rails.TRANSITION,
					"the transition is open over the branch, %s" % note)
			events.append_array(Rails.step(simulation))
			check_eq(Kit.events_of(events, RaceEvents.FELL).size(), 1, "it falls, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty(), "no perfect_action, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSITION), "not_airborne,fell",
					"the records of the transition, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check(racer.motion.route_id == 1 and racer.motion.s == Rails.BRANCH_ANCHOR_S
					and racer.motion.lateral == Rails.lane_center(1, 1)
					and racer.motion.recovery == MotionState.Recovery.FALL,
					"it recovers at the anchor of the branch, behind the gap, %s" % note)
			check(racer.grind.is_idle() and racer.flow.meter == 0,
					"nothing is open and nothing was paid, %s" % note)


func test_the_finish_closes_an_undecided_exit_unpaid() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			# The finish gate 2 m beyond the end of rail C: a hop from the rail crosses it.
			var course: RaceCourse = Rails.build()
			course.finish_s = Rails.C_END + 2.0
			var simulation: RaceSimulation = Rails.make_race(rate, speed, course)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			Rails.put_on_rail(simulation, Rails.RAIL_C, Rails.C_END - 1.0, speed)
			var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
			events.append_array(Rails.step_until(simulation, RaceEvents.FINISHED, 120))
			check_eq(Kit.events_of(events, RaceEvents.FINISHED).size(), 1,
					"it finishes in the air, %s" % note)
			check(Kit.events_of(events, ACTION).is_empty(), "nothing is paid, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_C), "finished",
					"the record of the rail, %s" % note)
			check(Rails.racer(simulation).grind.is_idle(), "nothing is open, %s" % note)


func test_a_paid_id_stays_paid_after_a_respawn_and_after_a_restore() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var change_ticks: int = simulation.get_params().lane_change_ticks
			var rail_key: int = _key(Rails.RAIL_A, GrindRail.ACTION_CODE)
			var transfer_key: int = _key(Rails.TRANSFER, RailTransfer.ACTION_CODE)
			# A snapshot one tick before the payment of the transfer; then the payment.
			Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.TRANSFER_S, speed)
			Rails.step(simulation, InputFrame.LANE_RIGHT)
			Kit.step_idle(simulation, change_ticks - 2)
			var before: PackedByteArray = simulation.snapshot()
			Rails.step(simulation)
			var paid: PackedByteArray = simulation.snapshot()
			check_eq(Rails.racer(simulation).flow.meter, Rails.GRIND_FLOW + Rails.TRANSITION_FLOW,
					"the transfer is paid, %s" % note)
			# Restore to the tick before and step again: the same state, and one payment in the log.
			check_eq(simulation.restore(before), OK, "the snapshot is taken, %s" % note)
			check_eq(Rails.records(simulation, TRANSITION, Rails.TRANSFER).size(), 0,
					"the log dropped the record of the restored tick, %s" % note)
			Rails.step(simulation)
			check_eq(simulation.snapshot(), paid, "the same bytes after the same tick, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER), "granted",
					"one record of the transfer, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted",
					"one record of the rail, %s" % note)
			# A fall and the respawn at the anchor: the crash halves the meter, the ids stay paid.
			_hop_into_the_gap(simulation, speed)
			var fallen: RacerState = Rails.racer(simulation)
			check(fallen.motion.s == Rails.ANCHOR_S and fallen.flow.has_key(rail_key)
					and fallen.flow.has_key(transfer_key),
					"at the anchor the ledger still holds both keys, %s" % note)
			var meter: int = fallen.flow.meter
			check_eq(meter, (Rails.GRIND_FLOW + Rails.TRANSITION_FLOW) / 2,
					"the fall took half of the meter, %s" % note)
			Rails.step_until(simulation, RaceEvents.RECOVERED, 1000)
			var events: Array[RaceEvent] = _transfer(simulation, speed)
			check(Kit.events_of(events, ACTION).is_empty()
					and Kit.events_of(events, RaceEvents.FLOW_GRANTED).is_empty(),
					"after the respawn the same transfer pays nothing, %s" % note)
			check_eq(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER), "granted,duplicate",
					"the records of the transfer, %s" % note)
			check_eq(Rails.reasons(simulation, GRIND, Rails.RAIL_A), "granted,duplicate",
					"the records of the rail, %s" % note)
			check_eq(Rails.racer(simulation).flow.meter, meter, "the meter is as before, %s" % note)
			# A restore of the paid state, and the transfer once more: paid ids stay paid.
			check_eq(simulation.restore(paid), OK, "the paid snapshot is taken, %s" % note)
			events = _transfer(simulation, speed)
			check(Kit.events_of(events, ACTION).is_empty(),
					"after the restore the same transfer pays nothing, %s" % note)
			check(Rails.reasons(simulation, TRANSITION, Rails.TRANSFER).ends_with("duplicate")
					and Rails.reasons(simulation, GRIND, Rails.RAIL_A).ends_with("duplicate"),
					"both records are duplicates, %s" % note)
			check_eq(Rails.racer(simulation).flow.meter, Rails.GRIND_FLOW + Rails.TRANSITION_FLOW,
					"the meter is the one of the snapshot, %s" % note)


## The ledger key of an opportunity of the rails for the racer of the fixture.
func _key(id: int, action_code: int) -> int:
	return SkillActionId.create(Kit.RACE_ID, 0, id, action_code).key()


## Writes the racer on to rail A where the window of the transfer opens, presses towards rail B
## and steps to the tick in which the transfer completes. Returns the events.
func _transfer(simulation: RaceSimulation, speed: float) -> Array[RaceEvent]:
	Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.TRANSFER_S, speed)
	var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_RIGHT)
	events.append_array(Kit.step_idle(simulation, simulation.get_params().lane_change_ticks - 1))
	return events


## Writes the racer on to rail B and hops so that it comes down in the gap under the rail. Returns
## the events up to and with the tick of the fall.
func _hop_into_the_gap(simulation: RaceSimulation, speed: float) -> Array[RaceEvent]:
	var params: MovementParams = simulation.get_params()
	var air: int = Rails.air_ticks(params, Rails.RAIL_HEIGHT, params.jump_speed)
	Rails.put_on_rail(simulation, Rails.RAIL_B,
			Rails.GAP_S - float(air) * speed * params.tick_seconds, speed)
	var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
	events.append_array(Kit.step_idle(simulation, air - 1))
	return events
