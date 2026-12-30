extends "res://tests/harness/suite.gd"
## The grind of a racer in the canonical bytes (task 03-rail-grinding; docs/TECHNICAL_PLAN.md
## TD-058; version 7, `RaceSimulation.SOLO_SNAPSHOT_VERSION` since TD-059, of the races of one
## racer of this suite; row C3 of docs/plans/PHASE_03.md section 4.2): the
## bytes of `GrindState` and what `read_from` refuses, what `RaceSimulation.restore` refuses of a
## grind that does not fit the course or the motion, and a replay and a restore inside a window
## with a grind, a transfer and a hop: the same bytes, the same events and no second payment.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

const GRIND: StringName = SkillActionValidator.OUTCOME_RAIL_GRIND
const TRANSITION: StringName = SkillActionValidator.OUTCOME_ROUTE_TRANSITION
const NONE: int = GrindState.NONE
## The fields of `GrindState` in the order of its bytes: rail, transfer, entry tick, exit rail,
## exit kind, jump tick, transition.
const FIELDS: int = 7
## The exit kinds, short.
const END: int = GrindState.EXIT_END
const HOP: int = GrindState.EXIT_HOP
## The mode argument of `_refuse` that leaves the mode of the racer as it is.
const SAME_MODE: int = -1
## The states of `_unreachable`, each by what is wrong with it.
const UNREACHABLE_NAMES: PackedStringArray = [
	"a rail below NONE", "a transfer below NONE", "an entry tick below NONE",
	"an exit rail below NONE", "an exit kind below 0", "a jump tick below NONE",
	"a transition below NONE", "a transfer without a rail", "an exit kind that does not exist",
	"an exit rail without its kind", "an exit kind without its rail",
	"a rail while the exit from another is undecided", "an entry tick without a rail",
	"a rail without its entry tick", "an undecided exit without its entry tick",
]


func get_timeout_msec() -> int:
	return 20000


func test_the_grind_state_is_fifty_six_bytes_and_reads_back_what_a_step_makes() -> void:
	check_eq(GrindState.BYTES, 8 * FIELDS, "seven fields of eight bytes")
	check(GrindState.new().is_idle() and not GrindState.new().is_grinding(),
			"a new state is idle")
	var idle: PackedInt64Array = _reachable()[0]
	for values: PackedInt64Array in _reachable():
		var bytes: PackedByteArray = _bytes(values)
		check_eq(bytes.size(), GrindState.BYTES, "the bytes of %s" % values)
		var read: GrindState = GrindState.new()
		check(read.read_from(CanonicalReader.new(bytes)), "it reads %s" % values)
		check_eq(_values(read), values, "and holds what was written")
		var writer: CanonicalWriter = CanonicalWriter.new()
		read.write_to(writer)
		check_eq(writer.to_bytes(), bytes, "and writes the same bytes, %s" % values)
		var copy: GrindState = GrindState.new()
		copy.copy_from(read)
		check_eq(_values(copy), values, "a copy holds the same, %s" % values)
		check_eq(read.is_grinding(), values[0] != NONE, "is_grinding of %s" % values)
		copy.clear()
		check_eq(_values(copy), idle, "clear leaves the state of a new racer")


func test_read_from_refuses_a_state_that_no_step_makes_and_changes_nothing() -> void:
	var unreachable: Array[PackedInt64Array] = _unreachable()
	check_eq(unreachable.size(), UNREACHABLE_NAMES.size(), "a name per case")
	var kept: PackedInt64Array = _reachable()[3]
	for index: int in unreachable.size():
		var state: GrindState = GrindState.new()
		state.read_from(CanonicalReader.new(_bytes(kept)))
		check(not state.read_from(CanonicalReader.new(_bytes(unreachable[index]))),
				"refused: %s" % UNREACHABLE_NAMES[index])
		check_eq(_values(state), kept, "and the state is unchanged: %s" % UNREACHABLE_NAMES[index])
	var short: GrindState = GrindState.new()
	check(not short.read_from(CanonicalReader.new(_bytes(kept).slice(0, GrindState.BYTES - 1))),
			"bytes that end early are refused")
	check_eq(_values(short), _reachable()[0], "and change nothing")


func test_restore_refuses_a_grind_that_does_not_fit_the_course_or_the_motion() -> void:
	for rate: int in Kit.RATES:
		var note: String = "%d ticks/s" % rate
		var simulation: RaceSimulation = Rails.make_race(rate, 12.0)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		Rails.put_on_rail(simulation, Rails.RAIL_A, 45.0, 12.0)
		var tick: int = simulation.get_tick()
		# What a restore takes: the racer on its rail, in a transfer, and in the air after a hop
		# with an open transition.
		var state: RaceState = Kit.read_state(simulation)
		check_eq(Kit.write_state(simulation, state), OK, "a racer on rail A, %s" % note)
		state.racers[0].grind.jump_tick = tick - 1
		check_eq(Kit.write_state(simulation, state), OK, "that jumped one tick ago, %s" % note)
		_refuse(simulation, SAME_MODE, [], "a jump in the tick of the snapshot, %s" % note,
				[5, tick])
		_refuse(simulation, SAME_MODE, [], "an entry in the tick of the snapshot, %s" % note,
				[2, tick])
		# The mode of the motion and the rail of the grind belong together.
		_refuse(simulation, SAME_MODE, [0, NONE, 2, NONE], "it grinds on no rail, %s" % note)
		_refuse(simulation, MotionState.Mode.GROUNDED, [],
				"it is on a rail and does not grind, %s" % note)
		# The ids are the ones of the course, and of the route of the racer.
		_refuse(simulation, SAME_MODE, [0, 799], "a rail that the course does not have, %s" % note)
		_refuse(simulation, SAME_MODE, [1, 799], "a transfer that it does not have, %s" % note)
		_refuse(simulation, SAME_MODE, [0, Rails.RAIL_B, 1, Rails.TRANSFER],
				"a transfer that leaves another rail, %s" % note)
		_refuse(simulation, SAME_MODE, [6, 799], "a transition that it does not have, %s" % note)
		_refuse(simulation, MotionState.Mode.AIRBORNE,
				[0, NONE, 3, 799, 4, GrindState.EXIT_HOP],
				"an undecided exit from a rail that it does not have, %s" % note)
		state = Kit.read_state(simulation)
		state.racers[0].motion.route_id = 1
		check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA,
				"a rail of another route than the one of the racer, %s" % note)
		# Accepted: a transfer of its rail, and an undecided exit with an open transition.
		state = Kit.read_state(simulation)
		state.racers[0].grind.transfer_id = Rails.TRANSFER
		check_eq(Kit.write_state(simulation, state), OK, "in the transfer of its rail, %s" % note)
		state.racers[0].motion.mode = MotionState.Mode.AIRBORNE
		state.racers[0].grind.rail_id = NONE
		state.racers[0].grind.transfer_id = NONE
		state.racers[0].grind.exit_rail_id = Rails.RAIL_A
		state.racers[0].grind.exit_kind = GrindState.EXIT_HOP
		state.racers[0].grind.transition_id = Rails.TRANSITION
		check_eq(Kit.write_state(simulation, state), OK,
				"in the air after a hop with an open transition, %s" % note)


func test_a_refused_restore_leaves_the_race_as_it_was_and_an_older_layout_is_refused() -> void:
	var simulation: RaceSimulation = Rails.make_race(60, 12.0)
	if not check_not_null(simulation, "the race is set up"):
		return
	Rails.put_on_rail(simulation, Rails.RAIL_A, 45.0, 12.0)
	var before: PackedByteArray = simulation.snapshot()
	var state: RaceState = Kit.read_state(simulation)
	state.racers[0].grind.rail_id = 799
	check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA, "a rail that does not exist")
	check_eq(simulation.snapshot(), before, "the race is as it was")
	# The same bytes under the number of the layout before the grind joined them.
	var writer: CanonicalWriter = CanonicalWriter.new()
	# The race of this test has one racer: its bytes keep version 7 (TD-059).
	writer.write_s32(RaceSimulation.SOLO_SNAPSHOT_VERSION - 1)
	var older: PackedByteArray = writer.to_bytes()
	older.append_array(before.slice(older.size()))
	check_eq(RaceSimulation.SOLO_SNAPSHOT_VERSION, 7, "the layout with the grind is version 7")
	check_eq(CanonicalReader.new(before).read_s32(), 7, "the bytes of the race start with 7")
	check_eq(simulation.restore(older), ERR_INVALID_DATA, "version 6 is refused")
	check_eq(simulation.restore(before), OK, "version 7 is taken")
	# The grind is part of the bytes: a state that differs in it alone has other bytes.
	state = Kit.read_state(simulation)
	state.racers[0].grind.jump_tick = 0
	check_ne(Kit.snapshot_of(state), before, "another jump tick gives other bytes")
	check_eq(Kit.snapshot_of(state).size(), before.size(), "of the same size")


func test_a_course_without_rails_takes_no_grind() -> void:
	var simulation: RaceSimulation = Kit.make_race(Kit.make_setup(60, PackedInt32Array([0])))
	if not check_not_null(simulation, "the race on the greybox course is set up"):
		return
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 2)
	var state: RaceState = Kit.read_state(simulation)
	check_eq(Kit.write_state(simulation, state), OK, "its own state")
	check(state.racers[0].grind.is_idle() and state.racers[0].grind.jump_tick == NONE,
			"nothing of a grind is set there, not even the tick of a jump")
	state.racers[0].grind.jump_tick = 0
	check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA, "a jump tick")
	state = Kit.read_state(simulation)
	state.racers[0].grind.transition_id = Rails.TRANSITION
	check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA, "an open transition")
	state = Kit.read_state(simulation)
	state.racers[0].motion.mode = MotionState.Mode.GRINDING
	check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA, "a racer that grinds")
	state.racers[0].grind.rail_id = Rails.RAIL_A
	state.racers[0].grind.entry_tick = 0
	check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA, "a racer on a rail")


func test_a_replay_and_a_restore_inside_a_grind_a_transfer_and_a_hop_go_on_alike() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var reference: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(reference, "the race is set up, %s" % note):
				continue
			var first_tick: int = reference.get_tick()
			var pressed: PackedInt32Array = PackedInt32Array()
			var events: Array[RaceEvent] = Rails.play_window(reference, speed, pressed)
			var final: PackedByteArray = reference.snapshot()
			check_eq(Rails.reasons(reference, GRIND, Rails.RAIL_A)
					+ "/" + Rails.reasons(reference, TRANSITION, Rails.TRANSFER)
					+ "/" + Rails.reasons(reference, GRIND, Rails.RAIL_B),
					"granted/granted/granted",
					"the window pays two rails and the transfer, %s" % note)
			var paid: int = 2 * Rails.GRIND_FLOW + Rails.TRANSITION_FLOW
			check_eq(Rails.racer(reference).flow.meter, paid, "40 FLOW, %s" % note)
			# Three stops: on rail A before the transfer, inside the transfer, in the air after
			# the hop.
			var transfer_at: int = pressed.find(InputFrame.LANE_RIGHT)
			var hop_at: int = pressed.rfind(InputFrame.JUMP_CONTEXT)
			if not check(transfer_at > 3 and hop_at > transfer_at + 2
					and hop_at + 3 < pressed.size(), "the presses of the window, %s" % note):
				continue
			var stops: PackedInt32Array = [transfer_at - 3, transfer_at + 2, hop_at + 2]
			# The replay of the same presses from the same start, with a restore of its own
			# snapshot at every stop.
			var replayed: RaceSimulation = Rails.make_race(rate, speed)
			Rails.put_before_rail_a(replayed, speed)
			var replayed_events: Array[RaceEvent] = []
			var bytes_at: Array[PackedByteArray] = []
			var done: int = 0
			for stop: int in stops:
				replayed_events.append_array(Rails.replay(replayed, pressed, done, stop))
				done = stop
				var bytes: PackedByteArray = replayed.snapshot()
				bytes_at.append(bytes)
				check_eq(replayed.restore(bytes), OK, "its own snapshot at %d, %s" % [stop, note])
				check_eq(replayed.snapshot(), bytes, "leaves it as it was, %s" % note)
			replayed_events.append_array(Rails.replay(replayed, pressed, done, pressed.size()))
			check_eq(replayed.snapshot(), final, "the replay ends in the same bytes, %s" % note)
			check_eq(Rails.event_texts(replayed_events), Rails.event_texts(events),
					"with the same events, %s" % note)
			check_eq(Rails.reasons(replayed, GRIND, Rails.RAIL_B), "granted",
					"and one payment of rail B, %s" % note)
			check(Rails.racer(replayed).grind.is_idle(),
					"the window ends with nothing open, %s" % note)
			# A new race that takes the snapshot of a stop goes on to the same end.
			var expected: PackedStringArray = [
				"%d/-1/-1" % Rails.RAIL_A, "%d/%d/-1" % [Rails.RAIL_A, Rails.TRANSFER],
				"-1/-1/%d" % Rails.RAIL_B,
			]
			for index: int in stops.size():
				var resumed: RaceSimulation = Rails.make_race(rate, speed)
				check_eq(resumed.restore(bytes_at[index]), OK,
						"the snapshot of stop %d is taken, %s" % [index, note])
				var grind: GrindState = Rails.racer(resumed).grind
				check_eq("%d/%d/%d" % [grind.rail_id, grind.transfer_id, grind.exit_rail_id],
						expected[index], "the grind at stop %d, %s" % [index, note])
				var rest: Array[RaceEvent] = Rails.replay(resumed, pressed, stops[index],
						pressed.size())
				check_eq(resumed.snapshot(), final,
						"from stop %d it ends in the same bytes, %s" % [index, note])
				var later: Array[RaceEvent] = []
				for event: RaceEvent in events:
					if event.tick >= first_tick + stops[index]:
						later.append(event)
				check_eq(Rails.event_texts(rest), Rails.event_texts(later),
						"with the same events, stop %d, %s" % [index, note])
				check_eq(Rails.racer(resumed).flow.meter, paid,
						"and the same 40 FLOW: nothing is paid twice, stop %d, %s" % [index, note])
				check_eq(Rails.reasons(resumed, GRIND, Rails.RAIL_B), "granted",
						"one payment of rail B, stop %d, %s" % [index, note])


## States that a step makes: idle, after a jump, on a rail, in a transfer, after a hop, after an
## end above the surface, with an open transition, and after a hop with an open transition.
func _reachable() -> Array[PackedInt64Array]:
	return [
		PackedInt64Array([NONE, NONE, NONE, NONE, 0, NONE, NONE]),
		PackedInt64Array([NONE, NONE, NONE, NONE, 0, 9, NONE]),
		PackedInt64Array([701, NONE, 5, NONE, 0, 3, NONE]),
		PackedInt64Array([701, 711, 5, NONE, 0, NONE, NONE]),
		PackedInt64Array([NONE, NONE, 5, 701, HOP, 9, NONE]),
		PackedInt64Array([NONE, NONE, 5, 702, END, NONE, NONE]),
		PackedInt64Array([NONE, NONE, NONE, NONE, 0, 9, 721]),
		PackedInt64Array([NONE, NONE, 5, 701, HOP, 9, 721]),
	]


## States that no step makes, in the order of `UNREACHABLE_NAMES`.
func _unreachable() -> Array[PackedInt64Array]:
	return [
		PackedInt64Array([-2, NONE, NONE, NONE, 0, NONE, NONE]),
		PackedInt64Array([701, -2, 5, NONE, 0, NONE, NONE]),
		PackedInt64Array([701, NONE, -2, NONE, 0, NONE, NONE]),
		PackedInt64Array([NONE, NONE, 5, -2, HOP, NONE, NONE]),
		PackedInt64Array([NONE, NONE, NONE, NONE, -1, NONE, NONE]),
		PackedInt64Array([NONE, NONE, NONE, NONE, 0, -2, NONE]),
		PackedInt64Array([NONE, NONE, NONE, NONE, 0, NONE, -2]),
		PackedInt64Array([NONE, 711, NONE, NONE, 0, NONE, NONE]),
		PackedInt64Array([NONE, NONE, 5, 701, 3, NONE, NONE]),
		PackedInt64Array([NONE, NONE, 5, 701, 0, NONE, NONE]),
		PackedInt64Array([NONE, NONE, NONE, NONE, HOP, NONE, NONE]),
		PackedInt64Array([702, NONE, 5, 701, HOP, NONE, NONE]),
		PackedInt64Array([NONE, NONE, 5, NONE, 0, NONE, NONE]),
		PackedInt64Array([701, NONE, NONE, NONE, 0, NONE, NONE]),
		PackedInt64Array([NONE, NONE, NONE, 701, END, NONE, NONE]),
	]


## The bytes of a grind with the given values of its seven fields.
func _bytes(values: PackedInt64Array) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	for value: int in values:
		writer.write_s64(value)
	return writer.to_bytes()


func _values(state: GrindState) -> PackedInt64Array:
	return PackedInt64Array([state.rail_id, state.transfer_id, state.entry_tick,
			state.exit_rail_id, state.exit_kind, state.jump_tick, state.transition_id])


## Checks that the race refuses its own state with the mode `mode` (`SAME_MODE`: unchanged) and
## the grind fields of `changes` (pairs of a field index and a value; `ticks` likewise) set.
func _refuse(simulation: RaceSimulation, mode: int, changes: Array, note: String,
		ticks: Array = []) -> void:
	var state: RaceState = Kit.read_state(simulation)
	var racer: RacerState = state.racers[0]
	if mode != SAME_MODE:
		racer.motion.mode = mode as MotionState.Mode
	var values: PackedInt64Array = _values(racer.grind)
	var pairs: Array = changes + ticks
	for index: int in range(0, pairs.size(), 2):
		values[pairs[index]] = pairs[index + 1]
	racer.grind.rail_id = values[0]
	racer.grind.transfer_id = values[1]
	racer.grind.entry_tick = values[2]
	racer.grind.exit_rail_id = values[3]
	racer.grind.exit_kind = values[4]
	racer.grind.jump_tick = values[5]
	racer.grind.transition_id = values[6]
	check_eq(Kit.write_state(simulation, state), ERR_INVALID_DATA, "refused: %s" % note)
