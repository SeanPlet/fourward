extends "res://tests/harness/suite.gd"
## The slipstream in the canonical bytes (task 03-slipstream; docs/FLOW_SYSTEM.md section 21;
## docs/TECHNICAL_PLAN.md TD-059), guard D6 of docs/plans/PHASE_03.md section 4.4, at 60 and 120
## ticks per second: the bytes of `DraftState`; the version and the size of a race with rivals
## and of a race of one racer, whose bytes did not change; what `RaceSimulation.restore`
## refuses; a restore and a replay inside an encounter, which pay nothing twice; and the finish.
## The rules of the draft: tests/flow/test_slipstream_rules.gd and test_slipstream_guards.gd.

const Draft := preload("res://tests/flow/draft_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const NONE: int = DraftState.Verdict.NONE
const IN_RANGE: int = DraftState.Verdict.IN_RANGE
## The bytes of one `DraftState`: five `s64` and one `u8`.
const DRAFT_BYTES: int = 41
## The bytes of a snapshot of a race of one racer, as before the slipstream (version 7), and of
## a race of two: two racers of 451 bytes, one more slot of 8 bytes in the ranking and two
## `DraftState`s.
const SOLO_BYTES: int = 512
const PAIR_BYTES: int = 1053
const SOLO: PackedInt32Array = [0]
## `DraftState`s that `read_from` takes and refuses: `draft_ticks`, `accrual`, `encounter_flow`,
## `outside_ticks`, `points_total`, `verdict`.
const READABLE: Array[Array] = [
	[0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 7, 0], [3, 0, 0, 0, 0, 1], [40, 2, 1, 0, 1, 1],
	[0, 0, 5, 60, 5, 0], [0, 0, 5, 60, 5, 2], [0, 0, 0, 0, 0, 3], [0, 0, 12, 0, 12, 4],
]
const UNREADABLE: Array[Array] = [
	[-1, 0, 0, 0, 0, 1, "negative draft ticks"], [1, -1, 0, 0, 0, 1, "a negative accrual"],
	[0, 0, -1, 0, 0, 0, "a negative encounter"], [0, 0, 1, -1, 1, 0, "negative ticks outside"],
	[0, 0, 0, 0, -1, 0, "negative points"], [0, 0, 2, 0, 1, 0, "more in the encounter than paid"],
	[0, 0, 0, 0, 0, 5, "a verdict that does not exist"],
	[3, 0, 0, 0, 0, 0, "a draft without a rival in range"], [3, 0, 0, 0, 0, 4, "a draft at a wall"],
	[0, 0, 0, 0, 0, 1, "a rival in range without a draft"],
	[0, 0, 0, 4, 0, 0, "ticks outside without an encounter"],
	[3, 0, 1, 4, 1, 1, "ticks outside during a draft"],
	[0, 5, 0, 0, 0, 0, "accrual without a draft"],
]


func test_a_draft_state_is_41_bytes_round_trips_and_refuses_what_no_step_reaches() -> void:
	check_eq(DraftState.BYTE_SIZE, DRAFT_BYTES, "the documented size")
	for case: Array in READABLE:
		var bytes: PackedByteArray = _draft_bytes(case)
		check_eq(bytes.size(), DRAFT_BYTES, "five s64 and one u8, %s" % [case])
		var draft: DraftState = DraftState.new()
		var reader: CanonicalReader = CanonicalReader.new(bytes)
		check(draft.read_from(reader) and reader.is_at_end(), "read to the end, %s" % [case])
		check_eq([draft.draft_ticks, draft.accrual, draft.encounter_flow, draft.outside_ticks,
				draft.points_total, int(draft.verdict)], case, "every field")
		var writer: CanonicalWriter = CanonicalWriter.new()
		draft.write_to(writer)
		check_eq(writer.to_bytes(), bytes, "written again as read, %s" % [case])
		var copy: DraftState = DraftState.new()
		copy.copy_from(draft)
		writer = CanonicalWriter.new()
		copy.write_to(writer)
		check_eq(writer.to_bytes(), bytes, "a copy has the same bytes, %s" % [case])
		check_eq(draft.is_idle(), case == READABLE[0] or case == READABLE[1],
				"idle is nothing open, whatever the race has paid, %s" % [case])
		draft.clear()
		check(draft.is_idle() and draft.points_total == case[4],
				"cleared: idle, and the points of the race stay, %s" % [case])
		check(not DraftState.new().read_from(CanonicalReader.new(bytes.slice(0, DRAFT_BYTES - 1))),
				"bytes that end early are refused, %s" % [case])
	for case: Array in UNREADABLE:
		check(not DraftState.new().read_from(CanonicalReader.new(_draft_bytes(case))),
				"refused: %s" % case[6])


func test_a_race_with_rivals_has_version_8_and_a_race_of_one_racer_keeps_version_7() -> void:
	check_eq([RaceSimulation.SNAPSHOT_VERSION, RaceSimulation.SOLO_SNAPSHOT_VERSION], [8, 7],
			"the two versions")
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		var pair: RaceSimulation = Draft.pair(rate, 5.0)
		check_eq(pair.snapshot().size(), PAIR_BYTES, "the size of a race of two, %s" % note)
		Kit.step_idle(pair, Draft.DELAY[rate] + Draft.POINT[rate] + 4)
		var bytes: PackedByteArray = pair.snapshot()
		check_eq(CanonicalReader.new(bytes).read_s32(), 8, "a race of two starts with 8, %s" % note)
		check_eq(bytes.size(), PAIR_BYTES + 16, "one paid key and its group more, %s" % note)
		# The bytes end with the slipstream of each racer, in the order of the racers.
		var state: RaceState = Kit.read_state(pair)
		var cut: int = bytes.size() - 2 * DRAFT_BYTES
		var tail: CanonicalReader = CanonicalReader.new(bytes.slice(cut))
		for index: int in 2:
			var draft: DraftState = DraftState.new()
			var written: DraftState = state.racers[index].draft
			check(draft.read_from(tail), "the slipstream of racer %d is read, %s" % [index, note])
			check_eq([draft.draft_ticks, draft.accrual, draft.encounter_flow, draft.outside_ticks,
					draft.points_total, int(draft.verdict)], [written.draft_ticks, written.accrual,
					written.encounter_flow, written.outside_ticks, written.points_total,
					int(written.verdict)], "as the state holds it, racer %d, %s" % [index, note])
		check(tail.is_at_end(), "and nothing follows, %s" % note)
		check_eq([state.racers[0].draft.draft_ticks, state.racers[0].draft.accrual,
				state.racers[0].draft.encounter_flow, state.racers[1].draft.is_idle()],
				[Draft.DELAY[rate] + Draft.POINT[rate] + 4, 12, 1, true],
				"the racer behind is in an encounter, %s" % note)
		check_eq(pair.restore(bytes), OK, "the race takes its bytes, %s" % note)
		for label: int in [1, 6, 7, 9]:
			check_eq(pair.restore(_labelled(state, label)), ERR_INVALID_DATA,
					"the label %d is refused for a race of two, %s" % [label, note])
		check_eq(pair.restore(_labelled(state, 7).slice(0, cut)), ERR_INVALID_DATA,
				"the layout of version 7, without the slipstream, is refused, %s" % note)
		check_eq(pair.restore(bytes.slice(0, cut)), ERR_INVALID_DATA,
				"and so are bytes of version 8 that end before it, %s" % note)
		check_eq(pair.snapshot(), bytes, "the race is as it was, %s" % note)
		var solo: RaceSimulation = Draft.race(rate, SOLO)
		Kit.step_idle(solo, 5)
		var solo_bytes: PackedByteArray = solo.snapshot()
		var solo_state: RaceState = Kit.read_state(solo)
		check_eq(CanonicalReader.new(solo_bytes).read_s32(), 7,
				"a race of one starts with 7, %s" % note)
		check_eq(solo_bytes.size(), SOLO_BYTES, "its size, as before the slipstream, %s" % note)
		check_eq(solo_bytes, _labelled(solo_state, 7),
				"the version and the state, no more, %s" % note)
		check_eq(solo.restore(solo_bytes), OK, "the race takes its bytes, %s" % note)
		for label: int in [6, 8]:
			check_eq(solo.restore(_labelled(solo_state, label)), ERR_INVALID_DATA,
					"the label %d is refused for a race of one, %s" % [label, note])


func test_restore_refuses_a_slipstream_that_the_rule_cannot_reach_in_the_race() -> void:
	for rate: int in Draft.RATES:
		var delay: int = Draft.DELAY[rate]
		var renewal: int = Draft.RENEWAL[rate]
		# After 1000 racing ticks, then after the one racing tick that the race has stepped:
		# `draft_ticks`, `accrual`, `encounter_flow`, `outside_ticks`, `points_total`, `verdict`,
		# the racing ticks, and true if the race takes the state.
		var cases: Array[Array] = [
			[0, 0, 12, 0, 12, NONE, 1000, true], [0, 0, 13, 0, 13, NONE, 1000, false],
			[0, 0, 1, renewal - 1, 1, NONE, 1000, true], [0, 0, 1, renewal, 1, NONE, 1000, false],
			[delay + 1, rate - 1, 0, 0, 0, IN_RANGE, 1000, true],
			[delay + 1, rate, 0, 0, 0, IN_RANGE, 1000, false],
			[delay + 1, 3, 0, 0, 0, IN_RANGE, 1000, true],
			[delay, 3, 0, 0, 0, IN_RANGE, 1000, false],
			[delay + 1, 0, 12, 0, 12, IN_RANGE, 1000, true],
			[delay + 1, 3, 12, 0, 12, IN_RANGE, 1000, false],
			[1000, 0, 0, 0, 0, IN_RANGE, 1000, true], [1001, 0, 0, 0, 0, IN_RANGE, 1000, false],
			[1, 0, 0, 0, 0, IN_RANGE, 1, true], [2, 0, 0, 0, 0, IN_RANGE, 1, false],
			[0, 0, 1, 1, 1, NONE, 1, true], [0, 0, 1, 2, 1, NONE, 1, false],
		]
		var simulation: RaceSimulation = Draft.pair(rate, 50.0)
		var start: PackedByteArray = simulation.snapshot()
		for case: Array in cases:
			var note: String = "%s at %d ticks per second" % [case, rate]
			check_eq(simulation.restore(start), OK, "back to the start, %s" % note)
			var state: RaceState = Kit.read_state(simulation)
			state.tick = state.start_tick + int(case[6])
			var draft: DraftState = state.racers[0].draft
			draft.draft_ticks = case[0]
			draft.accrual = case[1]
			draft.encounter_flow = case[2]
			draft.outside_ticks = case[3]
			draft.points_total = case[4]
			draft.verdict = case[5]
			check_eq(Kit.write_state(simulation, state), OK if case[7] else ERR_INVALID_DATA,
					"restore, %s" % note)
			if not case[7]:
				check_eq(simulation.snapshot(), start,
						"a refused restore changes nothing, %s" % note)


func test_d6_a_restore_and_a_replay_inside_an_encounter_pay_nothing_twice() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		# The middle: one point is paid and seven ticks of the second are earned.
		var middle: int = Draft.DELAY[rate] + Draft.POINT[rate] + 7
		var rest: int = 2 * Draft.POINT[rate]
		var simulation: RaceSimulation = Draft.pair(rate, 5.0)
		var start: PackedByteArray = simulation.snapshot()
		var before: PackedStringArray = _trace(simulation, middle)
		var bytes: PackedByteArray = simulation.snapshot()
		var early: DraftState = FlowKit.racer(simulation, 0).draft
		check_eq([early.draft_ticks, early.accrual, early.encounter_flow, early.points_total],
				[middle, 21, 1, 1], "the snapshot lies inside an encounter, %s" % note)
		var after: PackedStringArray = _trace(simulation, rest)
		check_eq(FlowKit.racer(simulation, 0).flow.meter, 3, "three points in all, %s" % note)
		# The race takes its own snapshot again and goes on.
		check_eq(simulation.restore(bytes), OK, "the race goes back, %s" % note)
		check_eq(_trace(simulation, rest), after, "the same bytes and events again, %s" % note)
		var again: RacerState = FlowKit.racer(simulation, 0)
		check_eq([again.flow.meter, again.flow.ledger_keys.size(), again.draft.points_total],
				[3, 3, 3], "and three points, not five, %s" % note)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_GRANTED).size(), 3,
				"three grants in the log, %s" % note)
		# Another race of the same set-up takes the snapshot.
		var other: RaceSimulation = Draft.pair(rate, 50.0)
		check_eq(other.restore(bytes), OK, "another race takes the snapshot, %s" % note)
		check_eq(_trace(other, rest), after, "and goes on in the same way, %s" % note)
		check_eq(FlowKit.racer(other, 0).flow.meter, 3, "to three points, %s" % note)
		# A replay from the start meets the snapshot to the byte.
		var replay: RaceSimulation = Draft.pair(rate, 50.0)
		check_eq(replay.restore(start), OK, "a replay starts, %s" % note)
		check_eq(_trace(replay, middle), before, "the replay up to the snapshot, %s" % note)
		check_eq(replay.snapshot(), bytes, "has the bytes of the snapshot, %s" % note)
		check_eq(_trace(replay, rest), after, "and the same rest, %s" % note)
		# A slipstream that is rolled back alone, with the FLOW of the racer kept, decides the
		# points 2 and 3 again: their keys are in the ledger, so each is refused and pays nothing.
		var mixed: RaceState = Kit.read_state(simulation)
		mixed.racers[0].draft.copy_from(early)
		check_eq(Kit.write_state(simulation, mixed), OK,
				"the slipstream alone goes back, %s" % note)
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, rest)
		var racer: RacerState = FlowKit.racer(simulation, 0)
		check_eq(seen["points"], PackedInt32Array(), "no point is paid twice, %s" % note)
		check_eq([racer.flow.meter, racer.flow.ledger_keys.size(), racer.draft.points_total],
				[3, 3, 3], "the meter and the ledger stay, %s" % note)
		check_eq(FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
				SkillLog.REASON_DUPLICATE).size(), 2, "two duplicates in the log, %s" % note)
		seen = Draft.run(simulation, 0, Draft.POINT[rate])
		check_eq(seen["paid"], 1, "the fourth point is new and pays, %s" % note)


func test_a_draft_ends_when_its_rival_finishes_and_a_finished_racer_holds_no_slipstream() -> void:
	for rate: int in Draft.RATES:
		var note: String = "at %d ticks per second" % rate
		# The rival crosses the finish 5 cm into the tick `crossing`, two ticks after the first
		# point of the racer 7 m behind it, who needs 7/12 s more.
		var crossing: int = Draft.DELAY[rate] + Draft.POINT[rate] + 2
		var rival_s: float = Draft.COURSE_M + 0.05 - Draft.SPEED * float(crossing) / float(rate)
		var simulation: RaceSimulation = _near_the_finish(rate, rival_s - 7.0, rival_s)
		if not check_not_null(simulation, "the two are placed, %s" % note):
			continue
		var seen: Dictionary[String, Variant] = Draft.run(simulation, 0, crossing)
		var state: RaceState = Kit.read_state(simulation)
		check_eq([state.racers[1].finished, state.racers[0].finished], [true, false],
				"the rival has finished, %s" % note)
		check_eq(seen["marks"], PackedStringArray(["%d draft_started started 0" % Draft.DELAY[rate],
				"%d draft_ended out_of_range 1" % crossing]),
				"the draft ends with the race of the rival, %s" % note)
		# The rival runs out ahead of the racer, who closes 3.6 m of the 7 m in the next 0.3 s:
		# the second point of an unbroken draft would be due then. A finished rival is no source.
		var more: Dictionary[String, Variant] = Draft.run(simulation, 0, 7 * rate / 12)
		state = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		check_eq(racer.finished, true, "the racer has finished, %s" % note)
		check_eq(more["points"], PackedInt32Array(), "no point behind a finished rival, %s" % note)
		check_eq(more["marks"], PackedStringArray(), "and no draft, %s" % note)
		check_eq([racer.flow.meter, racer.draft.points_total, racer.draft.is_idle(),
				state.racers[1].draft.is_idle()], [1, 1, true, true],
				"finished racers hold no slipstream, %s" % note)
		check_eq(Kit.write_state(simulation, state), OK,
				"the ended race takes its state, %s" % note)
		racer.draft.encounter_flow = 1
		check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA,
				"but no finished racer with an open encounter, %s" % note)
		# A draft that runs when its racer finishes ends with the reason `finished`. With the
		# data values no race gets there: the rival, 2 m or more ahead, finishes first. So the
		# state is a restored one: 5 cm before the finish, 5 ticks into a started draft.
		var crafted: RaceSimulation = _near_the_finish(rate, Draft.COURSE_M - 0.05,
				Draft.COURSE_M - 50.0)
		state = Kit.read_state(crafted)
		state.tick += 1000
		state.racers[0].draft.draft_ticks = Draft.DELAY[rate] + 5
		state.racers[0].draft.accrual = 15
		state.racers[0].draft.verdict = DraftState.Verdict.IN_RANGE
		check_eq(Kit.write_state(crafted, state), OK, "a racer in a draft at the line, %s" % note)
		seen = Draft.run(crafted, 0, 1)
		check_eq(seen["marks"], PackedStringArray(["1 draft_ended finished 0"]),
				"the draft ends with the finish, %s" % note)
		racer = FlowKit.racer(crafted, 0)
		check(racer.finished and racer.draft.is_idle(), "and nothing stays open, %s" % note)
		check_eq(Draft.records(crafted, 0), PackedStringArray(["draft/finished"]),
				"one record with the reason, %s" % note)


## A race of the pair in the last stage of the open course: the racer of slot 0 at `behind_s`,
## its rival at `rival_s`, both in the middle lane at the base speed. Null if refused.
func _near_the_finish(rate: int, behind_s: float, rival_s: float) -> RaceSimulation:
	var simulation: RaceSimulation = Draft.race(rate, Draft.PAIR)
	var state: RaceState = Kit.read_state(simulation)
	Draft.put(state, 0, behind_s)
	Draft.put(state, 1, rival_s)
	for racer: RacerState in state.racers:
		racer.stage_index = 2
		racer.checkpoints_passed = 2
	return simulation if Kit.write_state(simulation, state) == OK else null


## Steps a race `ticks` ticks without an input. Returns one text per tick: every event of the
## tick with its id, and the bytes of the snapshot after it.
func _trace(simulation: RaceSimulation, ticks: int) -> PackedStringArray:
	var told: PackedStringArray = PackedStringArray()
	var no_inputs: Array[InputFrame] = []
	for index: int in ticks:
		var line: String = ""
		for event: RaceEvent in simulation.step(no_inputs):
			line += "%d %d %s %s %d; " % [event.event_id, event.actor_slot, event.type,
					event.context_tags, int(event.magnitude)]
		told.append(line + simulation.snapshot().hex_encode())
	return told


## The canonical bytes of a `DraftState` with the six values of a case, written field by field.
func _draft_bytes(case: Array) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	for index: int in 5:
		writer.write_s64(case[index])
	writer.write_u8(case[5])
	return writer.to_bytes()


## The bytes of a snapshot that holds a state under another version label.
func _labelled(state: RaceState, label: int) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(label)
	state.write_to(writer)
	return writer.to_bytes()
