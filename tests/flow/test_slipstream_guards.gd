extends "res://tests/harness/suite.gd"
## The exploit guards of the slipstream (task 03-slipstream; 01 "Slipstream / overtaking";
## docs/FLOW_SYSTEM.md section 21; docs/TECHNICAL_PLAN.md TD-059), guards D2 and D3 of
## docs/plans/PHASE_03.md section 4.4, in races of rivals at 60 and 120 ticks per second:
## D2 no new encounter before 2 s outside the eligible range, and two leaders who swap for 60 s
##    earn at most 12 FLOW per encounter so separated;
## D3 nothing across routes at the same track-local place, across levels, through a solid proxy
##    between the two, or behind a hazard.
## The accrual, the passive path and the order of the slots: tests/flow/test_slipstream_rules.gd;
## the bytes, restore and replay: tests/flow/test_slipstream_snapshots.gd.

const Draft := preload("res://tests/flow/draft_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

const NONE: int = DraftState.Verdict.NONE
const IN_RANGE: int = DraftState.Verdict.IN_RANGE
const OTHER_ROUTE: int = DraftState.Verdict.OTHER_ROUTE
const OTHER_LEVEL: int = DraftState.Verdict.OTHER_LEVEL
const WALL: int = DraftState.Verdict.WALL
## D2, the loop of the leaders: the stints of one round. In each, the racer of the slot
## `LOOP_BEHIND` runs 5 m behind the other for `LOOP_HALF_SECONDS` half seconds, then the two
## swap. `LOOP_PAID` is the FLOW that the stint pays the racer behind, `LOOP_ENCOUNTER` the FLOW
## of its open encounter at the end of the stint:
## - slot 0 drafts for 5 s: 12 FLOW after 4.5 s, the cap;
## - slot 1 drafts for 1.5 s: 3 FLOW. Slot 0 was outside the range for 1.5 s only;
## - slot 0 drafts for 5 s again: nothing, it is the same encounter and that is at its cap;
## - slot 1 drafts for 2.5 s, a new encounter after 5 s outside: 6 FLOW. Slot 0 was outside for
##   2.5 s, so its next stint, the first of the next round, is a new encounter.
const LOOP_BEHIND: PackedInt32Array = [0, 1, 0, 1]
const LOOP_HALF_SECONDS: PackedInt32Array = [10, 3, 10, 5]
const LOOP_PAID: PackedInt32Array = [12, 3, 0, 6]
const LOOP_ENCOUNTER: PackedInt32Array = [12, 3, 12, 6]
## The loop lasts 60 s: four rounds of 14 s and 4 s of a fifth, in which slot 0 earns 10 FLOW.
const LOOP_SECONDS: int = 60
const LOOP_LAST_PAID: int = 10
## One round of the loop: its four stints, in which every kind of stint occurs once.
const LOOP_ROUND_SECONDS: int = 14
## What a loop gives in the end, by its length in seconds: its stints; the FLOW of the two
## slots; the drafts that started for each; the drafts that ended at the cap (slot 0), by the
## swap after 1.5 s and by the swap after 2.5 s (slot 1), and all of them. The last draft of a
## round ends with the swap that starts the next round, which a loop of one round does not make.
const LOOP_TOTALS: Dictionary[int, Array] = {
	14: [4, [12, 9], [1, 2], [1, 1, 0, 2]],
	60: [17, [58, 36], [5, 8], [4, 4, 4, 12]],
}
## The loop of a minute steps 3600 ticks of a pair at 60 ticks per second and 7200 at 120, a
## whole race in length: both run in the long run (`tools/dev/run_tests -- --long`). The default
## run shows the statement with one round of the same loop at 60 ticks per second, the test
## above them, and the renewal to the tick at both rates with
## `test_d2_an_encounter_is_renewed_after_two_seconds_outside_the_range_and_no_tick_earlier`.
const LONG_TESTS: PackedStringArray = [
	"test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_60",
	"test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_120",
]


func test_d2_an_encounter_is_renewed_after_two_seconds_outside_the_range_and_no_tick_earlier(
		) -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		# The start is a restored state, a third of a second before the cap: a draft of 5 m
		# that has paid 11 points (tests/flow/test_slipstream_rules.gd runs an encounter from
		# its first tick to its cap).
		var simulation: RaceSimulation = Draft.pair(rate, 5.0)
		var state: RaceState = Kit.read_state(simulation)
		state.tick += 1000
		state.racers[0].draft.draft_ticks = Draft.DELAY[rate] + 11 * Draft.POINT[rate]
		state.racers[0].draft.encounter_flow = 11
		state.racers[0].draft.points_total = 11
		state.racers[0].draft.verdict = DraftState.Verdict.IN_RANGE
		check_eq(Kit.write_state(simulation, state), OK, "a draft before its cap, %s" % note)
		var first_tick: int = simulation.get_tick()
		var capped_tick: int = Draft.POINT[rate]
		var first: int = Draft.DELAY[rate] + Draft.POINT[rate]
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, capped_tick)
		check_eq(seen["marks"], PackedStringArray(["%d draft_ended capped 12" % capped_tick]),
				"the encounter is at its cap, %s" % note)
		var capped: PackedByteArray = simulation.snapshot()
		# One tick less than 2 s outside the range: the encounter is still open, and a draft that
		# comes back to it earns nothing, because it holds its 12 FLOW.
		check_eq(Draft.set_gap(simulation, 50.0), OK, "the rival leaves, %s" % note)
		seen = Draft.run(simulation, 0, Draft.RENEWAL[rate] - 1)
		check_eq(seen["marks"], PackedStringArray(), "no event outside the range, %s" % note)
		var draft: DraftState = FlowKit.racer(simulation, 0).draft
		check_eq([draft.encounter_flow, draft.outside_ticks, int(draft.verdict)],
				[12, Draft.RENEWAL[rate] - 1, NONE], "one tick before the renewal, %s" % note)
		check_eq(Draft.set_gap(simulation, 5.0), OK, "the rival is back, %s" % note)
		seen = Draft.run(simulation, 0, first)
		check_eq(seen["points"], PackedInt32Array(), "no point of a new encounter, %s" % note)
		check_eq(seen["marks"], PackedStringArray(), "and no draft that starts, %s" % note)
		var racer: RacerState = FlowKit.racer(simulation, 0)
		check_eq([racer.flow.meter, racer.draft.encounter_flow, racer.draft.outside_ticks,
				racer.draft.points_total], [1, 12, 0, 12], "the old encounter, %s" % note)
		var log: Array[SkillLogEntry] = simulation.get_skill_log()
		var last: SkillLogEntry = log[log.size() - 1]
		check_eq("%s/%s" % [last.outcome, last.reason], "draft/capped",
				"the draft that came back is recorded as capped, %s" % note)
		var outside: int = Draft.RENEWAL[rate] - 1
		check_eq(last.tick, first_tick + capped_tick + outside + Draft.DELAY[rate] - 1,
				"in the tick in which it would have started, %s" % note)
		# 2 s outside the range: the encounter is closed, and the next draft opens a new one.
		check_eq(simulation.restore(capped), OK, "back to the cap, %s" % note)
		check_eq(Draft.set_gap(simulation, 50.0), OK, "the rival leaves again, %s" % note)
		Draft.run(simulation, 0, Draft.RENEWAL[rate])
		draft = FlowKit.racer(simulation, 0).draft
		check(draft.is_idle(), "after 2 s nothing is open, %s" % note)
		check_eq(draft.points_total, 12, "the points of the race stay counted, %s" % note)
		check_eq(Draft.set_gap(simulation, 5.0), OK, "the rival is back again, %s" % note)
		seen = Draft.run(simulation, 0, first)
		check_eq(seen["marks"],
				PackedStringArray(["%d draft_started started 0" % Draft.DELAY[rate]]),
				"a new encounter starts, %s" % note)
		check_eq(seen["points"], PackedInt32Array([first]), "and pays its first point, %s" % note)
		racer = FlowKit.racer(simulation, 0)
		check_eq([racer.flow.meter, racer.draft.encounter_flow, racer.draft.points_total],
				[2, 1, 13], "the thirteenth point of the race, %s" % note)
		check_eq(racer.flow.ledger_keys, PackedInt64Array([
			FlowKit.key(0, 12, SlipstreamJudge.ACTION_CODE),
			FlowKit.key(0, 13, SlipstreamJudge.ACTION_CODE),
		]), "with the next key, %s" % note)


func test_d2_leaders_who_swap_for_one_round_earn_twelve_per_separated_encounter_at_60() -> void:
	_swap_loop(60, LOOP_ROUND_SECONDS)


func test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_60() -> void:
	_swap_loop(60, LOOP_SECONDS)


func test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_120() -> void:
	_swap_loop(120, LOOP_SECONDS)


func test_d3_a_rival_on_another_route_at_the_same_track_local_place_gives_nothing() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		var first: int = Draft.DELAY[rate] + Draft.POINT[rate]
		var simulation: RaceSimulation = Routes.make_race(rate, Draft.SPEED, Draft.PAIR)
		if not check_not_null(simulation, "the race on the route fixture, %s" % note):
			continue
		# The racer on the main route at 30 m, 1.1 m from its centreline; the rival 5 m further
		# along route 1, the branch that left the main route at 24 m, in the lane that lies
		# 1.1 m from the centreline of that route: one place by the numbers, two routes.
		var state: RaceState = Kit.read_state(simulation)
		Routes.place(state.racers[0], 0, 30.0, 2, Draft.SPEED, 0)
		state.racers[0].motion.lateral = Routes.lane_center(1, 1)
		Routes.place(state.racers[1], 1, 35.0, 1, Draft.SPEED, 0)
		check_eq(Kit.write_state(simulation, state), OK, "the two are placed, %s" % note)
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, first)
		state = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		check_eq([racer.motion.route_id, state.racers[1].motion.route_id], [0, 1],
				"each is still on its route, %s" % note)
		check_near(state.racers[1].motion.s - racer.motion.s, 5.0, Routes.TOLERANCE,
				"5 m apart by the numbers, %s" % note)
		check_eq(state.racers[1].motion.lateral, racer.motion.lateral,
				"at one lateral offset, %s" % note)
		check_eq(seen["points"], PackedInt32Array(), "no point, %s" % note)
		check_eq(seen["marks"], PackedStringArray(), "no draft, %s" % note)
		check_eq(racer.flow.meter, 0, "no FLOW, %s" % note)
		check_eq([racer.draft.draft_ticks, int(racer.draft.verdict)], [0, OTHER_ROUTE],
				"the verdict, %s" % note)
		check_eq(Draft.records(simulation, 0), PackedStringArray(["draft/other_route"]),
				"one record with the reason, %s" % note)
		# The same numbers with the rival on the route of the racer: a draft.
		Routes.place(racer, 0, 30.0, 2, Draft.SPEED, 0)
		racer.motion.lateral = Routes.lane_center(1, 1)
		Routes.place(state.racers[1], 0, 35.0, 2, Draft.SPEED, 0)
		state.racers[1].motion.lateral = Routes.lane_center(1, 1)
		check_eq(Kit.write_state(simulation, state), OK, "both on the main route, %s" % note)
		seen = Draft.run(simulation, 0, first)
		check_eq(seen["points"], PackedInt32Array([first]), "on one route it pays, %s" % note)
		check_eq(Draft.records(simulation, 0), PackedStringArray(["draft/other_route",
				"draft/started", "granted/paid"]), "the records, %s" % note)


func test_d3_a_rival_on_another_level_gives_nothing() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		var first: int = Draft.DELAY[rate] + Draft.POINT[rate]
		# The rival 5 m ahead in the lane of the racer, and 30 m above the ground in a fall.
		var simulation: RaceSimulation = Draft.pair(rate, 5.0)
		var state: RaceState = Kit.read_state(simulation)
		state.racers[1].motion.mode = MotionState.Mode.AIRBORNE
		state.racers[1].motion.height = 30.0
		check_eq(Kit.write_state(simulation, state), OK, "the rival is in the air, %s" % note)
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, first)
		state = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		var gap: float = state.racers[1].motion.s - racer.motion.s
		check(state.racers[1].motion.height > 5.0 and racer.motion.height == 0.0,
				"the rival is still far above the racer, %s" % note)
		check(gap >= Draft.MIN_GAP and gap <= Draft.MAX_GAP and state.racers[1].motion.lateral
				== racer.motion.lateral, "and inside the gap and the lateral tolerance, %s" % note)
		check_eq(seen["points"], PackedInt32Array(), "no point, %s" % note)
		check_eq(seen["marks"], PackedStringArray(), "no draft, %s" % note)
		check_eq(racer.flow.meter, 0, "no FLOW, %s" % note)
		check_eq([racer.draft.draft_ticks, int(racer.draft.verdict)], [0, OTHER_LEVEL],
				"the verdict, %s" % note)
		check_eq(Draft.records(simulation, 0), PackedStringArray(["draft/other_level"]),
				"one record with the reason, %s" % note)
		# The same two on one level: a draft.
		state.racers[1].motion.mode = MotionState.Mode.GROUNDED
		state.racers[1].motion.height = 0.0
		state.racers[1].motion.vertical_speed = 0.0
		check_eq(Kit.write_state(simulation, state), OK, "the rival is on the ground, %s" % note)
		seen = Draft.run(simulation, 0, first)
		check_eq(seen["points"], PackedInt32Array([first]), "on one level it pays, %s" % note)


func test_d3_a_solid_proxy_between_the_two_and_a_hazard_ahead_give_nothing() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		var first: int = Draft.DELAY[rate] + Draft.POINT[rate]
		var simulation: RaceSimulation = Draft.walled_race(rate)
		if not check_not_null(simulation, "the race with the blocker, %s" % note):
			continue
		var start: PackedByteArray = simulation.snapshot()
		# The racer 3 m before the blocker, its rival 6.5 m ahead of it, beyond the blocker.
		check_eq(_place_walkers(simulation, Draft.WALL_S - 3.0, 6.5, 0.0), OK, "placed, %s" % note)
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, first)
		var state: RaceState = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		check(racer.motion.s < Draft.WALL_S - 0.5 and state.racers[1].motion.s > Draft.WALL_S + 0.5,
				"the blocker is still between the two, %s" % note)
		check_eq(racer.motion.recovery, MotionState.Recovery.NONE, "nobody hit it, %s" % note)
		check_eq(seen["points"], PackedInt32Array(), "no point through the wall, %s" % note)
		check_eq(seen["marks"], PackedStringArray(), "no draft, %s" % note)
		check_eq(racer.flow.meter, 0, "no FLOW, %s" % note)
		check_eq([racer.draft.draft_ticks, int(racer.draft.verdict)], [0, WALL],
				"the verdict, %s" % note)
		check_eq(Draft.records(simulation, 0), PackedStringArray(["draft/wall"]),
				"one record with the reason, %s" % note)
		# The same two one lane to the left: the blocker stands beside the line between them.
		check_eq(simulation.restore(start), OK, "back to the start, %s" % note)
		check_eq(_place_walkers(simulation, Draft.WALL_S - 3.0, 6.5, -2.2), OK, "placed, %s" % note)
		seen = Draft.run(simulation, 0, first)
		check_eq(seen["points"], PackedInt32Array([first]), "beside the wall it pays, %s" % note)
		# A hazard is no source: the racer 5 m behind the blocker, its rival 50 m ahead.
		check_eq(simulation.restore(start), OK, "back to the start again, %s" % note)
		check_eq(_place_walkers(simulation, Draft.WALL_S - 5.0, 50.0, 0.0), OK, "placed, %s" % note)
		seen = Draft.run(simulation, 0, first)
		racer = FlowKit.racer(simulation, 0)
		var behind: float = Draft.WALL_S - 0.5 - racer.motion.s
		check(behind >= Draft.MIN_GAP and behind <= Draft.MAX_GAP,
				"the racer is 2 m to 8 m behind the blocker, %s" % note)
		check_eq(seen["points"], PackedInt32Array(), "no point behind a hazard, %s" % note)
		check_eq(seen["marks"], PackedStringArray(), "no draft, %s" % note)
		check_eq(racer.flow.meter, 0, "no FLOW, %s" % note)
		check(racer.draft.is_idle(), "nothing open, %s" % note)
		check_eq(simulation.get_skill_log().size(), 0, "no record, %s" % note)


func test_a_wall_is_a_solid_proxy_of_the_route_that_the_line_between_the_two_meets() -> void:
	# Boxes 1 m long and 2 m wide around the centreline: a blocker at 10 m, a low barricade at
	# 30 m, an overhead sign at 50 m and a gap at 70 m of route 0, a blocker at 90 m of route 1,
	# and at 110 m of route 0 a blocker that moves one lane to the right in the second second.
	var moving: CollisionProxy = _box(6, 0, 110.0, CollisionProxy.TAG_BLOCKS)
	moving.schedule = ProxySchedule.new()
	moving.schedule.start_seconds = 1.0
	moving.schedule.travel_seconds = 1.0
	moving.schedule.delta_lateral = 2.2
	var proxies: Array[CollisionProxy] = [
		_box(1, 0, 10.0, CollisionProxy.TAG_BLOCKS), _box(2, 0, 30.0, CollisionProxy.TAG_LOW),
		_box(3, 0, 50.0, CollisionProxy.TAG_OVERHEAD), _box(4, 0, 70.0, CollisionProxy.TAG_GAP),
		_box(5, 1, 90.0, CollisionProxy.TAG_BLOCKS), moving,
	]
	# Where the racer is (metres along, metres across), where its rival is, their route, the tick
	# at whose end the judge looks, and the verdict.
	var cases: Array[Array] = [
		[7.5, 0.0, 12.5, 0.0, 0, 1, WALL, "a blocker between the two"],
		[27.5, 0.0, 32.5, 0.0, 0, 1, WALL, "a low barricade between the two"],
		[47.5, 0.0, 52.5, 0.0, 0, 1, WALL, "an overhead sign between the two"],
		[67.5, 0.0, 72.5, 0.0, 0, 1, IN_RANGE, "a gap is no wall"],
		[87.5, 0.0, 92.5, 0.0, 0, 1, IN_RANGE, "a blocker of another route"],
		[87.5, 0.0, 92.5, 0.0, 1, 1, WALL, "the blocker of route 1 on route 1"],
		[7.5, 0.0, 12.5, 0.0, 1, 1, IN_RANGE, "the blocker of route 0 seen from route 1"],
		[7.5, 2.2, 12.5, 2.2, 0, 1, IN_RANGE, "the blocker one lane beside the two"],
		[7.5, 1.0, 12.5, 1.0, 0, 1, IN_RANGE, "the line along the side of the blocker"],
		[7.5, 0.99, 12.5, 0.99, 0, 1, WALL, "the line 1 cm inside that side"],
		[5.5, 0.0, 9.5, 0.0, 0, 1, IN_RANGE, "the rival at the near face of the blocker"],
		[10.5, 0.0, 14.5, 0.0, 0, 1, IN_RANGE, "the racer at the far face of the blocker"],
		[7.5, 0.0, 10.0, 0.0, 0, 1, WALL, "the line ends inside the blocker"],
		[7.5, -1.4, 12.5, -0.6, 0, 1, WALL, "a slanted line that cuts a corner"],
		[8.5, -1.4, 13.5, -0.6, 0, 1, IN_RANGE, "a slanted line that passes the corner"],
		[107.5, 0.0, 112.5, 0.0, 0, 60, WALL, "the moving blocker before it moves"],
		[107.5, 0.0, 112.5, 0.0, 0, 120, IN_RANGE, "the lane that it has left"],
		[107.5, 2.2, 112.5, 2.2, 0, 60, IN_RANGE, "the lane that it has not reached"],
		[107.5, 2.2, 112.5, 2.2, 0, 120, WALL, "the moving blocker where it has arrived"],
	]
	var judge: SlipstreamJudge = Draft.judge(60, proxies)
	for case: Array in cases:
		var racer: MotionState = Draft.motion_at(case[0], case[1], 0.0, case[4])
		var rival: MotionState = Draft.motion_at(case[2], case[3], 0.0, case[4])
		var sources: Array[MotionState] = [racer, rival]
		check_eq(int(judge.verdict_among(racer, sources, case[5])), int(case[6]), String(case[7]))


## The loop of the leaders at a tick rate: `seconds` of the stints of `LOOP_BEHIND`, a length
## that `LOOP_TOTALS` holds.
func _swap_loop(rate: int, seconds: int) -> void:
	var note: String = "%d s at %d ticks per second" % [seconds, rate]
	var totals: Array = LOOP_TOTALS[seconds]
	var simulation: RaceSimulation = Draft.pair(rate, 5.0)
	var behind: int = 0
	var left: int = seconds * rate
	var stint: int = 0
	var paid: PackedInt32Array = PackedInt32Array([0, 0])
	var started: PackedInt32Array = PackedInt32Array([0, 0])
	var ended: PackedStringArray = PackedStringArray()
	var most: int = 0
	while left > 0:
		var phase: int = stint % LOOP_BEHIND.size()
		var text: String = "stint %d, %s" % [stint + 1, note]
		if LOOP_BEHIND[phase] != behind:
			check_eq(Draft.swap(simulation), OK, "the leaders swap, %s" % text)
			behind = LOOP_BEHIND[phase]
		var whole: int = LOOP_HALF_SECONDS[phase] * rate / 2
		var ticks: int = mini(left, whole)
		var stint_paid: PackedInt32Array = PackedInt32Array([0, 0])
		for event: RaceEvent in Kit.step_idle(simulation, ticks):
			if event.type == RaceEvents.FLOW_GRANTED:
				stint_paid[event.actor_slot] += int(event.magnitude)
			elif event.type == RaceEvents.DRAFT_STARTED:
				started[event.actor_slot] += 1
			elif event.type == RaceEvents.DRAFT_ENDED:
				ended.append("%d %s %d" % [event.actor_slot, event.context_tags[0],
						int(event.magnitude)])
		left -= ticks
		check_eq(stint_paid[behind], LOOP_PAID[phase] if ticks == whole else LOOP_LAST_PAID,
				"FLOW of the racer behind, %s" % text)
		check_eq(stint_paid[1 - behind], 0, "the leader earns nothing, %s" % text)
		var state: RaceState = Kit.read_state(simulation)
		check_eq(state.racers[behind].draft.encounter_flow,
				LOOP_ENCOUNTER[phase] if ticks == whole else LOOP_LAST_PAID,
				"FLOW of the open encounter, %s" % text)
		most = maxi(most, maxi(state.racers[0].draft.encounter_flow,
				state.racers[1].draft.encounter_flow))
		paid[0] += stint_paid[0]
		paid[1] += stint_paid[1]
		stint += 1
	# In the minute: four rounds of four stints and a last stint.
	check_eq(stint, int(totals[0]), "the stints of the loop, %s" % note)
	check_eq(most, 12, "no encounter held more than 12 FLOW, %s" % note)
	# In the minute slot 0 drafts for 44 of the 60 s and earns 12 per round, 10 in the last 4 s;
	# slot 1 opens a new encounter with every stint.
	check_eq(Array(paid), totals[1], "FLOW of the two in the loop, %s" % note)
	check_eq(Array(started), totals[2], "drafts that started, %s" % note)
	check_eq([ended.count("0 capped 12"), ended.count("1 out_of_range 3"),
			ended.count("1 out_of_range 6"), ended.size()], totals[3],
			"drafts that ended: at the cap, and by the swap, %s" % note)
	var last: RaceState = Kit.read_state(simulation)
	check_eq([last.racers[0].flow.meter, last.racers[1].flow.meter], totals[1],
			"the meters, %s" % note)
	check_eq([last.racers[0].flow.combo_count, last.racers[1].flow.combo_count], [0, 0],
			"no combo, %s" % note)


## Puts the two racers of `Draft.walled_race` on the ground at walking speed: the racer of slot
## 0 at `behind_s`, its rival `gap` metres ahead, both `lateral` metres from the centreline.
func _place_walkers(simulation: RaceSimulation, behind_s: float, gap: float,
		lateral: float) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	Draft.put(state, 0, behind_s, lateral, Draft.WALK_SPEED)
	Draft.put(state, 1, behind_s + gap, lateral, Draft.WALK_SPEED)
	return Kit.write_state(simulation, state)


## A proxy of a route with the box of a full blocker around the centreline at `s` metres.
func _box(id: int, route: int, s: float, tag: StringName) -> CollisionProxy:
	var proxy: CollisionProxy = CollisionProxy.new()
	proxy.id = id
	proxy.route_id = route
	proxy.s_min = s - 0.5
	proxy.s_max = s + 0.5
	proxy.lateral_min = -1.0
	proxy.lateral_max = 1.0
	proxy.height_max = 3.0
	var tags: Array[StringName] = [tag]
	proxy.tags = tags
	return proxy
