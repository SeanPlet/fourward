extends "res://tests/harness/suite.gd"
## The slipstream as passive FLOW (task 03-slipstream; 01 "Slipstream / overtaking";
## docs/FLOW_SYSTEM.md section 21; docs/TECHNICAL_PLAN.md TD-059), guards D1, D4 and D5 of
## docs/plans/PHASE_03.md section 4.4, in races of rivals at 60 and 120 ticks per second:
## D1 no FLOW in the first 0.5 s of a draft, then 3 FLOW per second and exactly 12 per continuous
##    encounter, with both sides of each bound of the range (gaps of 2 m and 8 m, a lateral offset
##    of 0.8 m);
## D4 a draft changes neither the combo nor its grace nor the speed, and a full meter gets nothing;
## D5 every assignment of the roles to the slots gives each role the same FLOW in the same ticks.
## The renewal, the routes, the levels and the walls: tests/flow/test_slipstream_guards.gd; the
## bytes, restore and replay: tests/flow/test_slipstream_snapshots.gd.

const Draft := preload("res://tests/flow/draft_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const NONE: int = DraftState.Verdict.NONE
const IN_RANGE: int = DraftState.Verdict.IN_RANGE
const OTHER_ROUTE: int = DraftState.Verdict.OTHER_ROUTE
const OTHER_LEVEL: int = DraftState.Verdict.OTHER_LEVEL
## What the judge says of a rival `gap` metres ahead, `lateral` metres beside and `height` metres
## above a racer at the origin: each bound, and the next number on its far side.
const BOUNDS: Array[Array] = [
	[2.0, 0.0, 0.0, IN_RANGE], [1.9999999999999998, 0.0, 0.0, NONE],
	[8.0, 0.0, 0.0, IN_RANGE], [8.000000000000002, 0.0, 0.0, NONE],
	[5.0, 0.8, 0.0, IN_RANGE], [5.0, 0.8000000000000002, 0.0, NONE],
	[5.0, -0.8, 0.0, IN_RANGE], [5.0, -0.8000000000000002, 0.0, NONE],
	[5.0, 0.0, 1.8, IN_RANGE], [5.0, 0.0, 1.8000000000000003, OTHER_LEVEL],
	[5.0, 0.0, -1.8, IN_RANGE], [5.0, 0.0, -1.8000000000000003, OTHER_LEVEL],
	[0.0, 0.0, 0.0, NONE], [-5.0, 0.0, 0.0, NONE],
]
## The pairs of the race test of the bounds: the gap, the lateral offset, and true if the racer
## behind drafts. The far side of a bound lies `Draft.EPSILON` beyond it.
const RACE_BOUNDS: Array[Array] = [
	[2.0, 0.0, true], [2.0 - Draft.EPSILON, 0.0, false],
	[8.0, 0.0, true], [8.0 + Draft.EPSILON, 0.0, false],
	[5.0, 0.8, true], [5.0, 0.8 + Draft.EPSILON, false],
	[5.0, -0.8, true], [5.0, -0.8 - Draft.EPSILON, false],
]
## D5: where the leader, the chaser and the third start, and the speed scale of each. The third
## runs 4 m behind the chaser at its speed; the chaser closes in on the leader from 8.5 m.
const ROLE_S: PackedFloat64Array = [270.0, 261.5, 257.5]
const ROLE_SCALES: PackedFloat64Array = [1.0, 1.05, 1.05]
const ASSIGNMENTS: Array[PackedInt32Array] = [
	[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0],
]
const TRIO: PackedInt32Array = [0, 1, 2]


func get_timeout_msec() -> int:
	return 20000


func test_each_bound_of_the_range_belongs_to_it_and_the_next_number_does_not() -> void:
	var judge: SlipstreamJudge = Draft.judge(60)
	var behind: MotionState = Draft.motion_at(0.0)
	for case: Array in BOUNDS:
		var rival: MotionState = Draft.motion_at(case[0], case[1], case[2])
		var sources: Array[MotionState] = [behind, rival]
		check_eq(int(judge.verdict_among(behind, sources, 1)), int(case[3]),
				"gap %s, lateral %s, height %s" % [case[0], case[1], case[2]])
	check(1.9999999999999998 < 2.0 and 8.000000000000002 > 8.0 and 0.8000000000000002 > 0.8
			and 1.8000000000000003 > 1.8, "the far sides are other numbers than the bounds")
	# Only a rival on the route of the racer counts, and one rival in range is enough, whatever
	# stands beside it in the list and wherever.
	var elsewhere: MotionState = Draft.motion_at(5.0, 0.0, 0.0, 1)
	var above: MotionState = Draft.motion_at(5.0, 0.0, 9.0)
	var ahead: MotionState = Draft.motion_at(5.0)
	var orders: Array[Array] = [[elsewhere, above, ahead], [ahead, above, elsewhere],
			[above, ahead, elsewhere]]
	for order: Array in orders:
		var sources: Array[MotionState] = []
		sources.assign(order)
		check_eq(int(judge.verdict_among(behind, sources, 1)), IN_RANGE, "one rival in range")
		sources.erase(ahead)
		check_eq(int(judge.verdict_among(behind, sources, 1)), OTHER_LEVEL,
				"the rival that came furthest names the reason")
		sources.erase(above)
		check_eq(int(judge.verdict_among(behind, sources, 1)), OTHER_ROUTE, "another route")


func test_d1_a_draft_pays_nothing_for_half_a_second_then_three_per_second_and_twelve() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		# On the lower bound of the gap and on the bound of the lateral offset.
		var simulation: RaceSimulation = Draft.pair(rate, Draft.MIN_GAP, Draft.LATERAL)
		if not check_not_null(simulation, "the pair is placed, %s" % note):
			continue
		var capped_tick: int = Draft.DELAY[rate] + Draft.CAP * Draft.POINT[rate]
		var ticks: int = capped_tick + 3 * Draft.POINT[rate]
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, ticks)
		check_eq(seen["points"], Draft.point_ticks(rate, Draft.CAP),
				"the ticks of the twelve points, %s" % note)
		check_eq(seen["points"][0], rate / 2 + rate / 3,
				"the first point 0.5 s and a third of a second into the draft, %s" % note)
		check_eq(seen["paid"], 12, "exactly 12 FLOW, %s" % note)
		check_eq(seen["marks"], PackedStringArray([
			"%d draft_started started 0" % Draft.DELAY[rate],
			"%d draft_ended capped 12" % capped_tick,
		]), "the draft starts after 0.5 s and ends at the cap, %s" % note)
		var state: RaceState = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		check_eq(racer.flow.meter, 12, "the meter, %s" % note)
		check_eq(state.racers[1].flow.meter, 0, "the rival ahead earns nothing, %s" % note)
		check(state.racers[1].draft.is_idle(), "and drafts nobody, %s" % note)
		check_eq([racer.draft.draft_ticks, racer.draft.accrual, racer.draft.encounter_flow,
				racer.draft.outside_ticks, racer.draft.points_total, int(racer.draft.verdict)],
				[ticks, 0, 12, 0, 12, IN_RANGE], "the draft state, %s" % note)
		check_eq(state.racers[1].motion.s - racer.motion.s, Draft.MIN_GAP,
				"the gap is still 2 m to the bit, %s" % note)
		check_eq(state.racers[1].motion.lateral - racer.motion.lateral, Draft.LATERAL,
				"and the lateral offset 0.8 m, %s" % note)
		var expected: PackedStringArray = PackedStringArray(["draft/started"])
		var keys: PackedInt64Array = PackedInt64Array()
		for number: int in range(1, Draft.CAP + 1):
			expected.append("granted/paid")
			keys.append(FlowKit.key(0, number, SlipstreamJudge.ACTION_CODE))
		expected.append("draft/capped")
		check_eq(Draft.records(simulation, 0), expected, "the records of the log, %s" % note)
		check_eq(Draft.records(simulation, 1), PackedStringArray(), "none of the rival, %s" % note)
		check_eq(racer.flow.ledger_keys, keys, "one key per point, numbered from 1, %s" % note)
		for entry: SkillLogEntry in FlowKit.records(simulation, SkillLog.OUTCOME_GRANTED):
			check(entry.base_flow == 1 and entry.multiplier == 1 and entry.flow_change == 1
					and entry.group_id == FlowComponent.NO_GROUP,
					"a point is a passive grant of 1 FLOW, %s" % note)


func test_d1_both_sides_of_each_bound_decide_a_race() -> void:
	for rate: int in Draft.RATES:
		var first: int = Draft.DELAY[rate] + Draft.POINT[rate]
		for case: Array in RACE_BOUNDS:
			var gap: float = case[0]
			var lateral: float = case[1]
			var note: String = "gap %.10f m, lateral %.10f m, %d ticks/s" % [gap, lateral, rate]
			var simulation: RaceSimulation = Draft.pair(rate, gap, lateral)
			if not check_not_null(simulation, "the pair is placed, %s" % note):
				continue
			var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, first)
			var state: RaceState = Kit.read_state(simulation)
			check_eq(state.racers[1].motion.s - state.racers[0].motion.s, gap,
					"the gap stayed to the bit, %s" % note)
			check_eq(state.racers[1].motion.lateral, lateral, "the lateral stayed, %s" % note)
			if case[2]:
				check_eq(seen["points"], PackedInt32Array([first]), "the first point, %s" % note)
				check_eq(state.racers[0].flow.meter, 1, "1 FLOW, %s" % note)
			else:
				check_eq(seen["points"], PackedInt32Array(), "no point, %s" % note)
				check_eq(seen["marks"], PackedStringArray(), "no draft, %s" % note)
				check_eq(state.racers[0].flow.meter, 0, "no FLOW, %s" % note)
				check(state.racers[0].draft.is_idle(), "nothing open, %s" % note)
				check_eq(simulation.get_skill_log().size(), 0, "no record, %s" % note)


func test_d4_a_draft_changes_neither_the_combo_nor_its_grace_nor_the_speed() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		# The same racer twice: 5 m behind a rival, and with the rival 50 m ahead. Its combo of 2
		# runs out during the draft.
		var drafting: RaceSimulation = Draft.pair(rate, 5.0)
		var alone: RaceSimulation = Draft.pair(rate, 50.0)
		for simulation: RaceSimulation in [drafting, alone]:
			check_eq(FlowKit.set_flow(simulation, 0, 20, 2, 3 * Draft.DELAY[rate]), OK,
					"a combo with 1.5 s of grace, %s" % note)
		var with_rival: RaceState = RaceState.new()
		var without: RaceState = RaceState.new()
		var differing: int = 0
		var graced: int = 0
		for number: int in Draft.DELAY[rate] + (Draft.CAP + 1) * Draft.POINT[rate]:
			Kit.step_idle(drafting, 1)
			Kit.step_idle(alone, 1)
			drafting.copy_state_to(with_rival)
			alone.copy_state_to(without)
			var racer: RacerState = with_rival.racers[0]
			var twin: RacerState = without.racers[0]
			graced += 1 if racer.flow.grace_ticks_left > 0 else 0
			if (racer.flow.combo_count != twin.flow.combo_count
					or racer.flow.grace_ticks_left != twin.flow.grace_ticks_left
					or racer.motion.s != twin.motion.s
					or racer.motion.forward_speed != twin.motion.forward_speed):
				differing += 1
		check_eq(differing, 0, "ticks in which combo, grace, position or speed differ, %s" % note)
		check_eq(graced, 3 * Draft.DELAY[rate] - 1, "the grace ran out on time, %s" % note)
		check_eq(with_rival.racers[0].flow.meter, 32, "the draft paid its 12, %s" % note)
		check_eq(without.racers[0].flow.meter, 20, "the twin earned nothing, %s" % note)
		check_eq(with_rival.racers[0].flow.combo_count, 0, "the combo expired, %s" % note)
		check_eq(FlowKit.records(drafting, SkillLog.OUTCOME_COMBO_EXPIRED).size(), 1,
				"one expiry in the log, %s" % note)


func test_d4_a_full_meter_gets_nothing() -> void:
	for rate: int in Draft.RATES:
		for meter: int in [100, 95]:
			var note: String = "a meter of %d at %d ticks per second" % [meter, rate]
			var simulation: RaceSimulation = Draft.pair(rate, 5.0)
			check_eq(FlowKit.set_flow(simulation, 0, meter, 0), OK, "the meter is set, %s" % note)
			var seen: Dictionary[String, Variant] = Draft.run(simulation, 0,
					Draft.DELAY[rate] + (Draft.CAP + 2) * Draft.POINT[rate])
			var racer: RacerState = FlowKit.racer(simulation, 0)
			check_eq(seen["paid"], 100 - meter, "FLOW paid, %s" % note)
			check_eq(racer.flow.meter, 100, "the meter ends full, %s" % note)
			# The points that the full meter cut off belong to the encounter: it is over at 12.
			check_eq(seen["points"], Draft.point_ticks(rate, Draft.CAP), "twelve points, %s" % note)
			check_eq(racer.draft.encounter_flow, 12, "the encounter is at its cap, %s" % note)
			check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_GRANTED,
					SkillLog.REASON_METER_FULL).size(), 12 - (100 - meter),
					"records with the reason meter_full, %s" % note)
			check_eq(racer.flow.combo_count, 0, "no combo, %s" % note)


func test_d5_every_assignment_of_the_roles_to_the_slots_gives_each_role_the_same_flow() -> void:
	for rate: int in Draft.RATES:
		var reference: PackedStringArray = PackedStringArray()
		for assignment: PackedInt32Array in ASSIGNMENTS:
			var note: String = "roles in the slots %s at %d ticks per second" % [assignment, rate]
			var scales: PackedFloat64Array = PackedFloat64Array([1.0, 1.0, 1.0])
			for role: int in 3:
				scales[assignment[role]] = ROLE_SCALES[role]
			var simulation: RaceSimulation = Draft.race(rate, TRIO, null, scales)
			var state: RaceState = Kit.read_state(simulation)
			for role: int in 3:
				Draft.put(state, assignment[role], ROLE_S[role], 0.0,
						Draft.SPEED * ROLE_SCALES[role])
			check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
			# Per role: every FLOW and draft event with its tick, then the meter.
			var told: PackedStringArray = PackedStringArray(["", "", ""])
			for number: int in Draft.DELAY[rate] + 5 * Draft.POINT[rate]:
				for event: RaceEvent in Kit.step_idle(simulation, 1):
					var role: int = assignment.find(event.actor_slot)
					told[role] += "%d %s %s %d; " % [number, event.type, event.context_tags,
							int(event.magnitude)]
			state = Kit.read_state(simulation)
			for role: int in 3:
				told[role] += "meter %d" % state.racers[assignment[role]].flow.meter
			if reference.is_empty():
				reference = told
				check_eq(state.racers[assignment[0]].flow.meter, 0, "the leader: 0, %s" % note)
				check(state.racers[assignment[1]].flow.meter >= 1, "the chaser earns, %s" % note)
				check_eq(state.racers[assignment[2]].flow.meter, 5, "the third: 5, %s" % note)
				check(told[1] != told[2], "the chaser and the third differ, %s" % note)
			else:
				check_eq(told, reference, "what each role got, %s" % note)


func test_two_drafts_and_a_grant_of_one_tick_are_published_in_the_order_of_the_slots() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		# Slot 1 leads; the slots 0 and 2 run abreast 5 m behind it, half a metre to each side.
		var simulation: RaceSimulation = Draft.race(rate, TRIO)
		var state: RaceState = Kit.read_state(simulation)
		Draft.put(state, 0, Draft.BEHIND_S, -0.5)
		Draft.put(state, 1, Draft.BEHIND_S + 5.0)
		Draft.put(state, 2, Draft.BEHIND_S, 0.5)
		check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
		var events: Array[RaceEvent] = Kit.step_idle(simulation,
				Draft.DELAY[rate] + Draft.POINT[rate] - 1)
		var started: PackedInt32Array = PackedInt32Array()
		for event: RaceEvent in events:
			check_eq(event.type, RaceEvents.DRAFT_STARTED, "only the two drafts start, %s" % note)
			started.append(event.actor_slot)
		check_eq(started, PackedInt32Array([0, 2]), "in the order of the slots, %s" % note)
		# The tick of the first points, with a grant of the leader decided in the loop of the racers.
		simulation.submit_skill_event(1, FlowKit.passive(1, 77, 2))
		events = Kit.step_idle(simulation, 1)
		var told: PackedStringArray = PackedStringArray()
		for index: int in events.size():
			var event: RaceEvent = events[index]
			told.append("%d %s %s" % [event.actor_slot, event.type, event.context_tags])
			if index > 0:
				check_eq(event.event_id, events[index - 1].event_id + 1, "increasing ids, %s" % note)
		check_eq(told, PackedStringArray([
			"0 flow_granted [&\"paid\", &\"draft\"]", "1 flow_granted [&\"paid\"]",
			"2 flow_granted [&\"paid\", &\"draft\"]",
		]), "the three grants of the tick, %s" % note)
