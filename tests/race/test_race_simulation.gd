extends "res://tests/harness/suite.gd"
## `RaceSimulation` as the authority of one race (docs/ARCHITECTURE.md section 4.6;
## docs/TECHNICAL_PLAN.md TD-033): the set-up for one to four racers and the set-ups that it
## refuses, the countdown, the state that a caller gets as a copy, the inputs that count, the
## hard limit, racers that do not block each other and have their own speed, the racer that has
## finished, and the bytes that `restore` refuses.
##
## Progress, ranking and the finish are in tests/race/test_race_progress.gd, the events in
## tests/race/test_race_events.gd, hashes and replay in tests/race/test_race_determinism.gd.

const Kit := preload("res://tests/race/race_kit.gd")

## A limit that a racer without input does not finish the greybox course in.
const SHORT_LIMIT_SECONDS: float = 8.0
## How long the four racers of the overlap test share one place: past the first row of hazards,
## through the hit of all four at 3.53 s of race time, their recovery and their protection,
## which is over before 5 s (docs/TESTING_GUIDE.md section 9.6, saving 2; the run of task
## 02-test-time-budget, `shared_seconds_probe.gd` of its evidence). 9.0 s before that task.
const SHARED_SECONDS: float = 6.0
## The same race in the long run, as long as before that task: it also holds the second hit of
## all four, at 8.65 s, in the row at 100 m.
const LONG_SHARED_SECONDS: float = 9.0
## The speed scales (`RaceSetup.speed_scales`, which replaced `speed_multipliers` with the same
## meaning in task 02-flow-meter-boost, TD-045) of the racers of the speed test, slowest first;
## the last one would exceed the speed cap.
const SPEED_SCALES: PackedFloat64Array = [0.5, 1.0, 1.25, 2.0]
const SPEED_TEST_SECONDS: float = 6.0
## Racers so slow that none of them reaches the finish gate of the greybox course within the
## limit of the data file, fastest first: half the base speed covers 660 m in 110 s.
const SLOW_SCALES: PackedFloat64Array = [0.5, 0.4, 0.3, 0.2]
## How long a finished racer is given presses.
const RUN_OUT_SECONDS: float = 4.0
const PRESSES: PackedInt32Array = [
	InputFrame.LANE_LEFT, InputFrame.JUMP, InputFrame.SLIDE, InputFrame.JUMP_CONTEXT,
	InputFrame.LANE_RIGHT | InputFrame.SLIDE,
]
## Where the phase stands in the bytes of a snapshot: after the version (s32) and the match
## id, the race id and the tick (s64 each).
const PHASE_OFFSET: int = 28
## The states that `restore` must refuse (`broken_state`).
const BROKEN_STATES: PackedStringArray = [
	"another match", "another race", "another countdown", "a negative tick",
	"a negative event id", "one racer less", "one racer more", "another slot",
	"a stage beyond the last", "a negative stage", "a ranking with one racer twice",
	"a ranking with a slot that is not in the race", "a ranking of another length",
	"the countdown phase after the first racing tick", "the racing phase inside the countdown",
	"the ended phase before the start",
]


## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md sections
## 5 and 9.6, saving 3). The slow racers step the 110 s of the data file. The default run shows
## the limit by two tests of this suite: the same end at a short limit
##   test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished
## and the ticks of the limit of the data file
##   test_the_countdown_and_the_limit_follow_the_data_of_the_course
## and tests/data/test_course_data.gd holds its 110 s. The race of four in one place for
## `LONG_SHARED_SECONDS` (saving 2): the default run has it for `SHARED_SECONDS`.
const LONG_TESTS: PackedStringArray = [
	"test_slow_racers_without_input_meet_the_limit_of_the_data_file",
	"test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits",
]


## The limit test and the overlap test compare states after every tick of some seconds.
func get_timeout_msec() -> int:
	return 30000


func test_a_race_is_set_up_for_one_to_four_racers() -> void:
	var slot_sets: Array[PackedInt32Array] = [
		PackedInt32Array([0]), PackedInt32Array([0, 1]), PackedInt32Array([1, 3]),
		PackedInt32Array([0, 1, 2]), PackedInt32Array([0, 1, 2, 3]),
	]
	for rate: int in Kit.RATES:
		for slots: PackedInt32Array in slot_sets:
			var note: String = "slots %s at %d ticks per second" % [slots, rate]
			var race_setup: RaceSetup = Kit.make_setup(rate, slots)
			race_setup.first_event_id = 500
			var simulation: RaceSimulation = RaceSimulation.new()
			check_eq(simulation.setup(race_setup), OK, "the set-up is taken, %s" % note)
			check_eq(simulation.get_setup_problems(), PackedStringArray(), "problems, %s" % note)
			var course: RaceCourse = race_setup.course
			var config: SimulationConfig = race_setup.config
			var start_tick: int = config.seconds_to_ticks(course.countdown_seconds)
			check_eq(simulation.get_tick(), 0, "the first tick is tick 0, %s" % note)
			check_eq(simulation.get_start_tick(), start_tick, "the countdown in ticks, %s" % note)
			check_eq(simulation.get_limit_ticks(), config.seconds_to_ticks(
					course.time_limit_seconds), "the hard limit in ticks, %s" % note)
			check_eq(simulation.get_params().ticks_per_second, rate, "rate of the tunables")
			var state: RaceState = Kit.read_state(simulation)
			check_eq(state.match_id, Kit.MATCH_ID, "match id, %s" % note)
			check_eq(state.race_id, Kit.RACE_ID, "race id, %s" % note)
			check_eq(state.tick, 0, "tick of the state, %s" % note)
			check_eq(state.phase, RaceState.Phase.COUNTDOWN, "phase, %s" % note)
			check_eq(state.start_tick, start_tick, "start tick of the state, %s" % note)
			check_eq(state.next_event_id, 500, "the id of the first event, %s" % note)
			check_eq(state.racers.size(), slots.size(), "racers, %s" % note)
			check_eq(state.ranking, slots, "ranking before the start: slot order, %s" % note)
			var lanes: Dictionary[int, bool] = {}
			for index: int in state.racers.size():
				var racer: RacerState = state.racers[index]
				var motion: MotionState = racer.motion
				check_eq(racer.slot, slots[index], "slot of racer %d, %s" % [index, note])
				var lane: int = course.start_lanes[racer.slot]
				lanes[lane] = true
				check(motion.lane_from == lane and motion.lane_to == lane,
						"slot %d stands in its start lane %d, %s" % [racer.slot, lane, note])
				check_eq(motion.lateral, course.lane_center(lane), "its lateral place, %s" % note)
				check(motion.s == 0.0 and motion.height == 0.0 and motion.forward_speed == 0.0,
						"slot %d is at rest on the start line, %s" % [racer.slot, note])
				check_eq(motion.mode, MotionState.Mode.GROUNDED, "its mode, %s" % note)
				check(racer.stage_index == 0 and racer.stage_progress == 0.0
						and racer.checkpoints_passed == 0 and racer.stage_entry_tick == 0,
						"slot %d has no progress, %s" % [racer.slot, note])
				check(not racer.finished and not racer.did_not_finish
						and racer.finish_tick == RacerState.NO_TICK,
						"slot %d has not finished, %s" % [racer.slot, note])
				check(state.racer_of_slot(racer.slot) == racer, "the racer of slot %d"
						% racer.slot)
				check_eq(state.place_of(racer.slot), index + 1, "its place, %s" % note)
			check_eq(lanes.size(), slots.size(), "every racer has a lane of its own, %s" % note)
			for slot: int in RaceState.MAX_RACERS:
				if not slots.has(slot):
					check_null(state.racer_of_slot(slot), "no racer of slot %d, %s" % [slot, note])
					check_eq(state.place_of(slot), 0, "no place of slot %d, %s" % [slot, note])


func test_a_set_up_with_a_problem_is_refused_and_the_race_stays_unusable() -> void:
	var rate: int = Kit.RATES[0]
	var good: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1]))
	var good_race: RaceSimulation = Kit.make_race(good)
	if not check_not_null(good_race, "the unchanged set-up is taken"):
		return
	var snapshot: PackedByteArray = good_race.snapshot()
	for label: String in bad_setup_labels():
		var bad: RaceSetup = bad_setup(rate, label)
		var simulation: RaceSimulation = RaceSimulation.new()
		check_eq(simulation.setup(bad), ERR_INVALID_PARAMETER, "a set-up with %s" % label)
		check(not simulation.get_setup_problems().is_empty(),
				"the problem is named for %s: %s" % [label, simulation.get_setup_problems()])
		check_eq(Kit.step_idle(simulation, 3).size(), 0, "no event of a race with %s" % label)
		check_eq(simulation.get_tick(), 0, "no tick of a race with %s" % label)
		check_eq(simulation.restore(snapshot), ERR_UNCONFIGURED,
				"no state is taken by a race with %s" % label)
	var never: RaceSimulation = RaceSimulation.new()
	check_eq(never.setup(null), ERR_INVALID_PARAMETER, "no set-up at all")
	check_eq(never.get_setup_problems(), PackedStringArray(["the set-up is missing"]),
			"the problem of no set-up")
	check_eq(RaceSimulation.new().restore(snapshot), ERR_UNCONFIGURED,
			"a race that was never set up takes no state")
	check_eq(Kit.step_idle(RaceSimulation.new(), 2).size(), 0, "nor does it step")
	# A race that ran, was then given a set-up with a problem, and then a good one again.
	Kit.step_idle(good_race, 5)
	check_eq(good_race.setup(bad_setup(rate, "no course")), ERR_INVALID_PARAMETER,
			"a bad set-up for a race that ran")
	var tick: int = good_race.get_tick()
	Kit.step_idle(good_race, 3)
	check_eq(good_race.get_tick(), tick, "it does not step any more")
	check_eq(good_race.setup(good), OK, "a good set-up again")
	check_eq(good_race.get_setup_problems(), PackedStringArray(), "its problems are gone")
	check_eq(good_race.get_tick(), 0, "it starts at tick 0 again")
	Kit.step_idle(good_race, 3)
	check_eq(good_race.get_tick(), 3, "and steps")


func test_the_countdown_moves_nobody_and_drops_every_press() -> void:
	var no_inputs: Array[InputFrame] = []
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var slots: PackedInt32Array = PackedInt32Array([0, 1])
		var pressed_race: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		var quiet_race: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		var start_tick: int = pressed_race.get_start_tick()
		check(start_tick > PRESSES.size(), "the countdown has %d ticks, %s" % [start_tick, note])
		var at_rest: PackedByteArray = racers_bytes(pressed_race)
		var events_seen: int = 0
		var wrong_phases: int = 0
		for tick: int in start_tick:
			# Every countdown tick presses something for both racers, the last one too.
			var bits: int = PRESSES[tick % PRESSES.size()]
			var inputs: Array[InputFrame] = [
				InputFrame.create(tick, bits, bits), InputFrame.create(tick, bits, bits),
			]
			events_seen += pressed_race.step(inputs).size()
			quiet_race.step(no_inputs)
			var counting: RaceState = Kit.read_state(pressed_race)
			if counting.phase != RaceState.Phase.COUNTDOWN or counting.tick != tick + 1:
				wrong_phases += 1
		check_eq(events_seen, 0, "events of the countdown, %s" % note)
		check_eq(wrong_phases, 0, "countdown ticks with another phase or tick, %s" % note)
		check_eq(pressed_race.get_tick(), start_tick, "the next tick is the start tick, %s" % note)
		check(racers_bytes(pressed_race) == at_rest,
				"nobody has moved and no press was kept, %s" % note)
		check_eq(pressed_race.state_hash(), quiet_race.state_hash(),
				"the countdown with presses equals the one without, %s" % note)
		# The tick with the number of the start tick is the first racing tick.
		var events: Array[RaceEvent] = Kit.step_idle(pressed_race, 1)
		Kit.step_idle(quiet_race, 1)
		check_eq(events.size(), 1, "events of the first racing tick, %s" % note)
		if events.size() == 1:
			check_eq(events[0].type, RaceEvents.RACE_STARTED, "its type, %s" % note)
			check_eq(events[0].tick, start_tick, "its tick, %s" % note)
			check_eq(events[0].actor_slot, -1, "it has no actor, %s" % note)
		var state: RaceState = Kit.read_state(pressed_race)
		check_eq(state.phase, RaceState.Phase.RACING, "phase after it, %s" % note)
		for racer: RacerState in state.racers:
			var motion: MotionState = racer.motion
			check(motion.s > 0.0 and motion.forward_speed > 0.0,
					"slot %d moves in the first racing tick, %s" % [racer.slot, note])
			check(motion.mode == MotionState.Mode.GROUNDED and not motion.is_changing_lane()
					and motion.jump_buffer_ticks_left == 0 and motion.slide_buffer_ticks_left == 0,
					"slot %d does nothing that the countdown pressed, %s" % [racer.slot, note])
		check_eq(pressed_race.state_hash(), quiet_race.state_hash(),
				"the first racing tick is the same in both races, %s" % note)
		# A press of the first racing tick itself acts.
		var third: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		Kit.skip_countdown(third)
		var jump: Array[InputFrame] = [InputFrame.create(start_tick, InputFrame.JUMP)]
		third.step(jump)
		var jumping: RaceState = Kit.read_state(third)
		check_eq(jumping.racers[0].motion.mode, MotionState.Mode.AIRBORNE,
				"a press of the first racing tick starts a jump, %s" % note)
		check_eq(jumping.racers[1].motion.mode, MotionState.Mode.GROUNDED,
				"the other racer stays on the ground, %s" % note)


func test_the_state_handed_to_a_caller_is_a_copy() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		var control: RaceSimulation = Kit.make_race(race_setup)
		var second_ticks: int = race_setup.config.seconds_to_ticks(1.0)
		for race: RaceSimulation in [simulation, control]:
			Kit.skip_countdown(race)
			Kit.step_idle(race, second_ticks)
		var hash_before: int = simulation.state_hash()
		var bytes_before: PackedByteArray = simulation.snapshot()
		var copy: RaceState = RaceState.new()
		simulation.copy_state_to(copy)
		var copied: PackedByteArray = copy.to_bytes()
		check_eq(copy.tick, simulation.get_tick(), "tick of the copy, %s" % note)
		check_eq(copy.racers.size(), 3, "racers of the copy, %s" % note)
		# The caller changes every part of what it was given.
		copy.match_id += 76
		copy.tick += 100
		copy.phase = RaceState.Phase.ENDED
		copy.start_tick = 0
		copy.next_event_id = 0
		copy.racers[0].motion.s += 50.0
		copy.racers[0].motion.lane_to = 0
		copy.racers[0].motion.forward_speed = 0.0
		copy.racers[1].finished = true
		copy.racers[1].stage_index = 3
		copy.racers[1].slot = 3
		copy.racers.pop_back()
		copy.ranking[0] = 3
		copy.ranking.append(0)
		check(copy.to_bytes() != copied, "the copy was changed, %s" % note)
		check_eq(simulation.state_hash(), hash_before,
				"the hash of the simulation after the copy was changed, %s" % note)
		check(simulation.snapshot() == bytes_before, "and its snapshot, %s" % note)
		var again: RaceState = Kit.read_state(simulation)
		check(again.to_bytes() == copied, "a second copy holds the state as it was, %s" % note)
		# A state object that is used again takes the whole state again.
		simulation.copy_state_to(copy)
		check(copy.to_bytes() == copied, "the changed object holds the state again, %s" % note)
		# The race goes on as a race whose state nobody was given.
		Kit.step_idle(simulation, second_ticks)
		Kit.step_idle(control, second_ticks)
		check_eq(simulation.state_hash(), control.state_hash(),
				"the race goes on as one whose copies nobody changed, %s" % note)
		check(again.to_bytes() == copied, "a copy does not follow the race, %s" % note)
		check_eq(again.tick + second_ticks, simulation.get_tick(), "ticks since, %s" % note)
		# The problems of a set-up are a copy too.
		var bad: RaceSimulation = RaceSimulation.new()
		bad.setup(null)
		bad.get_setup_problems().append("added by the caller")
		check_eq(bad.get_setup_problems().size(), 1, "the list of problems is a copy")


func test_a_change_of_the_set_up_after_the_set_up_does_not_reach_the_race() -> void:
	# The race and its control of both rates are stepped side by side (`Kit.run_side_by_side`;
	# task 03-traversal-validation: the time of the default run), each keeping its events and its
	# snapshot after every tick; they are compared tick by tick after all four have run.
	var runs: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		var slots: PackedInt32Array = PackedInt32Array([0, 1])
		var race_setup: RaceSetup = Kit.make_setup(rate, slots)
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		var control: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		var ticks: int = (simulation.get_start_tick()
				+ race_setup.config.seconds_to_ticks(SHORT_LIMIT_SECONDS))
		change_everything(race_setup)
		runs.append({"race": simulation, "ticks": ticks})
		runs.append({"race": control, "ticks": ticks})
	Kit.run_side_by_side(func(index: int) -> void: _step_with_rare_jumps(runs[index]),
			runs.size())
	for rate_index: int in Kit.RATES.size():
		var note: String = "at %d ticks per second" % Kit.RATES[rate_index]
		var changed: Dictionary = runs[2 * rate_index]
		var untouched: Dictionary = runs[2 * rate_index + 1]
		var ticks: int = changed["ticks"]
		var counts: PackedInt32Array = changed["counts"]
		var firsts: PackedInt64Array = changed["first_ids"]
		var snapshots: Array[PackedByteArray] = changed["snapshots"]
		var control_counts: PackedInt32Array = untouched["counts"]
		var control_firsts: PackedInt64Array = untouched["first_ids"]
		var control_snapshots: Array[PackedByteArray] = untouched["snapshots"]
		var differing: int = 0
		var events: int = 0
		for index: int in ticks:
			if index >= counts.size() or index >= control_counts.size():
				differing += 1
				continue
			events += counts[index]
			if counts[index] != control_counts[index] or firsts[index] != control_firsts[index]:
				differing += 1
			if snapshots[index] != control_snapshots[index]:
				differing += 1
		check_eq(differing, 0, "ticks that differ from a race with an untouched set-up, %s" % note)
		check(events >= 3, "the race had events: %d, %s" % [events, note])
		check_eq((changed["race"] as RaceSimulation).get_tick(), ticks,
				"the race ran its %d ticks, %s" % [ticks, note])


## Steps the race of `run` for its ticks with a JUMP of slot 0 in every 97th tick and keeps per
## tick the number of its events, the id of the first one (-1 if none) and its snapshot. No check
## here: it runs beside the other races of the test.
static func _step_with_rare_jumps(run: Dictionary) -> void:
	var simulation: RaceSimulation = run["race"]
	var counts: PackedInt32Array = PackedInt32Array()
	var first_ids: PackedInt64Array = PackedInt64Array()
	var snapshots: Array[PackedByteArray] = []
	for index: int in int(run["ticks"]):
		var tick: int = simulation.get_tick()
		var bits: int = InputFrame.JUMP if index % 97 == 0 else 0
		var inputs: Array[InputFrame] = [InputFrame.create(tick, bits), null]
		var of_tick: Array[RaceEvent] = simulation.step(inputs)
		counts.append(of_tick.size())
		first_ids.append(of_tick[0].event_id if not of_tick.is_empty() else -1)
		snapshots.append(simulation.snapshot())
	run["counts"] = counts
	run["first_ids"] = first_ids
	run["snapshots"] = snapshots


## Changes everything that a race was built from (the set-up of the test above).
static func change_everything(race_setup: RaceSetup) -> void:
	race_setup.movement.base_speed_mps = 3.0
	race_setup.movement.jump_apex_m = 0.2
	race_setup.movement.minor_recovery_seconds = 3.0
	race_setup.config.ticks_per_second = 30
	race_setup.course.countdown_seconds = 9.0
	race_setup.course.time_limit_seconds = 1.0
	race_setup.course.finish_s = 20.0
	race_setup.course.checkpoints = PackedFloat64Array([5.0, 10.0])
	race_setup.course.row_s = PackedFloat64Array()
	race_setup.course.row_cells = PackedStringArray()
	race_setup.course.opportunity_set = null
	race_setup.course.anchors.clear()
	race_setup.course.start_lanes = PackedInt32Array([4, 4, 4, 4])
	race_setup.racer_slots = PackedInt32Array([3])
	race_setup.speed_scales = PackedFloat64Array([0.0])
	race_setup.first_event_id = 900
	race_setup.match_id = 9


func test_an_input_for_another_tick_or_for_a_slot_without_a_racer_is_no_input() -> void:
	var jump: int = InputFrame.JUMP
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var slots: PackedInt32Array = PackedInt32Array([1, 2])
		var simulation: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		var control: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		for race: RaceSimulation in [simulation, control]:
			Kit.skip_countdown(race)
			Kit.step_idle(race, 2)
		# Slot 0 has no racer; the frames of the slots 1 and 2 belong to other ticks; slot 3
		# has no racer either.
		var tick: int = simulation.get_tick()
		var strangers: Array[InputFrame] = [
			InputFrame.create(tick, jump), InputFrame.create(tick - 1, jump),
			InputFrame.create(tick + 1, jump), InputFrame.create(tick, jump),
		]
		simulation.step(strangers)
		Kit.step_idle(control, 1)
		check_eq(simulation.state_hash(), control.state_hash(),
				"frames of other ticks and of slots without a racer change nothing, %s" % note)
		# No frame for slot 1, and a list that ends before slot 2.
		var short_list: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), jump), null]
		simulation.step(short_list)
		Kit.step_idle(control, 1)
		check_eq(simulation.state_hash(), control.state_hash(),
				"null and a list that is too short are no input, %s" % note)
		# What is held does not act; only a press does. The one exception is E, the Powerstep
		# modifier (01 "Inputs"; TD-049): the state keeps whether it is down, because its release
		# is what a cashout reads. Held with every other action, it changes nothing else.
		tick = simulation.get_tick()
		var held: Array[InputFrame] = [
			null, InputFrame.create(tick, 0, InputFrame.ALL_ACTIONS),
			InputFrame.create(tick, 0, InputFrame.ALL_ACTIONS),
		]
		simulation.step(held)
		Kit.step_idle(control, 1)
		var after_held: RaceState = Kit.read_state(simulation)
		var modifiers: int = 0
		for racer: RacerState in after_held.racers:
			modifiers += 1 if racer.flow.powerstep.modifier_held else 0
			racer.flow.powerstep.modifier_held = false
		check_eq(modifiers, slots.size(), "E is kept as held for each racer, %s" % note)
		check_eq(Kit.snapshot_of(after_held), control.snapshot(),
				"held actions without a press change nothing else, %s" % note)
		check_eq(Kit.write_state(simulation, after_held), OK, "E is put up again, %s" % note)
		check_eq(simulation.state_hash(), control.state_hash(),
				"the two races are equal again, %s" % note)
		# The frame of the simulated tick at the place of the slot is the input of that racer.
		tick = simulation.get_tick()
		var own: Array[InputFrame] = [null, InputFrame.create(tick, jump)]
		simulation.step(own)
		var state: RaceState = Kit.read_state(simulation)
		check_eq(state.racers[0].motion.mode, MotionState.Mode.AIRBORNE,
				"the racer of slot 1 jumps, %s" % note)
		check_eq(state.racers[1].motion.mode, MotionState.Mode.GROUNDED,
				"the racer of slot 2 does not, %s" % note)


func test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished() -> void:
	# The races of the two rates run to their limit side by side (`Kit.run_side_by_side`; task
	# 03-traversal-validation: the time of the default run); the checks come after both.
	var runs: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]))
		race_setup.course.time_limit_seconds = SHORT_LIMIT_SECONDS
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var limit: int = race_setup.config.seconds_to_ticks(SHORT_LIMIT_SECONDS)
		var start_tick: int = simulation.get_start_tick()
		check_eq(simulation.get_limit_ticks(), limit, "the limit in ticks, %s" % note)
		runs.append({"note": note, "race": simulation, "course": race_setup.course,
				"limit": limit, "start_tick": start_tick, "last_tick": start_tick + limit - 1})
	Kit.run_side_by_side(func(index: int) -> void: _run_to_the_limit(runs[index]), runs.size())
	for run: Dictionary in runs:
		var note: String = run["note"]
		var simulation: RaceSimulation = run["race"]
		var course: RaceCourse = run["course"]
		var limit: int = run["limit"]
		var start_tick: int = run["start_tick"]
		var last_tick: int = run["last_tick"]
		var ended_at: int = run["ended_at"]
		var last_events: Array[RaceEvent] = run["last_events"]
		var wrong_rankings: int = run["wrong_rankings"]
		var early_marks: int = run["early_marks"]
		var state: RaceState = run["state"]
		check_eq(ended_at, last_tick, "the race ends in the last tick of the limit, %s" % note)
		check_eq(early_marks, 0, "racers marked before the end, %s" % note)
		check_eq(wrong_rankings, 0, "ticks whose ranking is not the order of progress, %s" % note)
		check_eq(last_events.size(), 1, "events of the last tick, %s" % note)
		if last_events.size() == 1:
			var ended: RaceEvent = last_events[0]
			check_eq(ended.type, RaceEvents.RACE_ENDED, "type of the last event, %s" % note)
			check_eq(ended.tick, last_tick, "its tick, %s" % note)
			check_eq(ended.actor_slot, -1, "it has no actor, %s" % note)
			check_eq(ended.context_tags, [RaceEvents.TAG_TIME_LIMIT] as Array[StringName],
					"why the race ended, %s" % note)
		check_eq(state.phase, RaceState.Phase.ENDED, "phase after the limit, %s" % note)
		check_eq(state.tick, start_tick + limit, "ticks stepped, %s" % note)
		for racer: RacerState in state.racers:
			check(not racer.finished and racer.did_not_finish
					and racer.finish_tick == RacerState.NO_TICK,
					"slot %d is marked as not finished, %s" % [racer.slot, note])
			check(racer.motion.s > 0.0 and racer.motion.s < course.finish_s,
					"slot %d stands at %s m, before the finish gate, %s"
					% [racer.slot, racer.motion.s, note])
		# Everyone is ranked, by stage and then by progress.
		var ranked: PackedInt32Array = state.ranking.duplicate()
		ranked.sort()
		check_eq(ranked, PackedInt32Array([0, 1, 2, 3]), "every racer is ranked once, %s" % note)
		check_eq(state.ranking, Kit.expected_ranking(state, course), "the last ranking, %s" % note)
		for place: int in range(1, state.ranking.size()):
			var ahead: RacerState = state.racer_of_slot(state.ranking[place - 1])
			var behind: RacerState = state.racer_of_slot(state.ranking[place])
			check(ahead.stage_index > behind.stage_index
					or (ahead.stage_index == behind.stage_index
					and ahead.stage_progress >= behind.stage_progress),
					"place %d is not behind place %d, %s" % [place, place + 1, note])
		# After the end a step changes nothing, with or without presses.
		var hash_at_end: int = simulation.state_hash()
		var late: Array[InputFrame] = []
		for slot: int in RaceState.MAX_RACERS:
			late.append(InputFrame.create(simulation.get_tick(), InputFrame.JUMP))
		check_eq(simulation.step(late).size(), 0, "events of a step after the end, %s" % note)
		check_eq(Kit.step_idle(simulation, 3).size(), 0, "nor of later ones, %s" % note)
		check_eq(simulation.get_tick(), start_tick + limit, "the tick stays, %s" % note)
		check_eq(simulation.state_hash(), hash_at_end, "the state stays, %s" % note)


## Steps the race of `run` without input until it ends (at most five ticks past the last tick of
## its limit) and keeps what the checks read: the tick of the end, the events of the last tick,
## the ticks with a ranking other than the order of progress, the marks before the end and the
## last state. No check here: it runs beside the race of the other rate.
static func _run_to_the_limit(run: Dictionary) -> void:
	var simulation: RaceSimulation = run["race"]
	var course: RaceCourse = run["course"]
	var last_tick: int = run["last_tick"]
	var ended_at: int = -1
	var last_events: Array[RaceEvent] = []
	var wrong_rankings: int = 0
	var early_marks: int = 0
	var state: RaceState = Kit.read_state(simulation)
	while simulation.get_tick() <= last_tick + 5:
		var tick: int = simulation.get_tick()
		last_events = Kit.step_idle(simulation, 1)
		state = Kit.read_state(simulation)
		if state.ranking != Kit.expected_ranking(state, course):
			wrong_rankings += 1
		if not Kit.events_of(last_events, RaceEvents.RACE_ENDED).is_empty():
			ended_at = tick
			break
		for racer: RacerState in state.racers:
			if racer.did_not_finish or state.phase == RaceState.Phase.ENDED:
				early_marks += 1
	run["ended_at"] = ended_at
	run["last_events"] = last_events
	run["wrong_rankings"] = wrong_rankings
	run["early_marks"] = early_marks
	run["state"] = state


func test_slow_racers_without_input_meet_the_limit_of_the_data_file() -> void:
	# The course of the data file with its own limit (04: 110 s). At the base speed a race
	# without input finishes on it, because a minor hit does not stop a racer (the step-cost
	# tool prints that race). Racers at half the base speed and less cannot reach the gate.
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]))
		race_setup.speed_scales = SLOW_SCALES
		var course: RaceCourse = race_setup.course
		var data: RaceCourse = load(Kit.COURSE_PATH) as RaceCourse
		check_eq(course.time_limit_seconds, data.time_limit_seconds, "the limit of the data file")
		check(race_setup.movement.base_speed_mps * SLOW_SCALES[0] * course.time_limit_seconds
				< course.finish_s, "the fastest racer cannot reach the finish gate, %s" % note)
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var limit: int = race_setup.config.seconds_to_ticks(course.time_limit_seconds)
		var start_tick: int = simulation.get_start_tick()
		check_eq(simulation.get_limit_ticks(), limit, "the limit in ticks, %s" % note)
		# Every tick but the last one of the limit.
		var events: Array[RaceEvent] = Kit.step_idle(simulation, start_tick + limit - 1)
		check_eq(simulation.get_tick(), start_tick + limit - 1, "ticks before the last, %s" % note)
		check(Kit.events_of(events, RaceEvents.RACE_ENDED).is_empty()
				and Kit.events_of(events, RaceEvents.FINISHED).is_empty(),
				"nobody finishes and nothing ends before the last tick of the limit, %s" % note)
		check(not Kit.events_of(events, RaceEvents.HIT).is_empty(),
				"the racers ran into hazards on their way, %s" % note)
		var before: RaceState = Kit.read_state(simulation)
		check_eq(before.phase, RaceState.Phase.RACING, "phase before the last tick, %s" % note)
		for racer: RacerState in before.racers:
			check(not racer.did_not_finish, "slot %d is not marked yet, %s" % [racer.slot, note])
		var last_events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		var ended: Array[RaceEvent] = Kit.events_of(last_events, RaceEvents.RACE_ENDED)
		if check_eq(ended.size(), 1, "the last tick of the limit ends the race, %s" % note):
			check_eq(ended[0].tick, start_tick + limit - 1, "tick of the end, %s" % note)
			check_eq(ended[0].context_tags, [RaceEvents.TAG_TIME_LIMIT] as Array[StringName],
					"why the race ended, %s" % note)
			check_eq(ended[0].event_id, last_events[last_events.size() - 1].event_id,
					"race_ended is the last event of its tick, %s" % note)
		var state: RaceState = Kit.read_state(simulation)
		check_eq(state.phase, RaceState.Phase.ENDED, "phase after the limit, %s" % note)
		check_eq(race_setup.config.ticks_to_seconds(state.tick - state.start_tick),
				course.time_limit_seconds, "race time at the end in seconds, %s" % note)
		var previous_s: float = course.finish_s
		for racer: RacerState in state.racers:
			check(not racer.finished and racer.did_not_finish
					and racer.finish_tick == RacerState.NO_TICK,
					"slot %d is marked as not finished, %s" % [racer.slot, note])
			check(racer.motion.s > 0.0 and racer.motion.s < previous_s,
					"slot %d stands at %s m, behind the faster racers and the gate, %s"
					% [racer.slot, racer.motion.s, note])
			previous_s = racer.motion.s
		check_eq(state.ranking, Kit.expected_ranking(state, course),
				"the ranking is the order of stage and progress, %s" % note)
		check_eq(state.ranking, PackedInt32Array([0, 1, 2, 3]), "the faster racer is ahead, %s"
				% note)
		check_eq(Kit.step_idle(simulation, 2).size(), 0, "events after the end, %s" % note)


func test_the_countdown_and_the_limit_follow_the_data_of_the_course() -> void:
	# Other countdowns and limits than the data file has: seconds of the countdown, of the limit.
	var other_durations: Array[PackedFloat64Array] = [
		PackedFloat64Array([1.5, 2.0]), PackedFloat64Array([0.25, 0.5]),
	]
	for rate: int in Kit.RATES:
		for durations: PackedFloat64Array in other_durations:
			var note: String = "countdown %s s, limit %s s, at %d ticks per second" % [
					durations[0], durations[1], rate]
			var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 3]))
			race_setup.course.countdown_seconds = durations[0]
			race_setup.course.time_limit_seconds = durations[1]
			var simulation: RaceSimulation = Kit.make_race(race_setup)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var start_tick: int = race_setup.config.seconds_to_ticks(durations[0])
			var limit: int = race_setup.config.seconds_to_ticks(durations[1])
			check_eq(simulation.get_start_tick(), start_tick, "ticks of the countdown, %s" % note)
			check_eq(simulation.get_limit_ticks(), limit, "ticks of the limit, %s" % note)
			var events: Array[RaceEvent] = Kit.step_idle(simulation, start_tick + limit + 3)
			check_eq(events.size(), 2, "events of the whole race, %s" % note)
			if events.size() == 2:
				check_eq(events[0].type, RaceEvents.RACE_STARTED, "the first event, %s" % note)
				check_eq(events[0].tick, start_tick, "the tick of the start, %s" % note)
				check_eq(events[1].type, RaceEvents.RACE_ENDED, "the last event, %s" % note)
				check_eq(events[1].tick, start_tick + limit - 1, "the tick of the end, %s" % note)
			check_eq(simulation.get_tick(), start_tick + limit, "ticks of the race, %s" % note)
		# The data file gives the race its countdown and its limit, in seconds.
		var plain: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
		var from_data: RaceSimulation = Kit.make_race(plain)
		check_eq(plain.config.ticks_to_seconds(from_data.get_start_tick()),
				plain.course.countdown_seconds, "seconds of the countdown of the data file")
		check_eq(plain.config.ticks_to_seconds(from_data.get_limit_ticks()),
				plain.course.time_limit_seconds, "seconds of the limit of the data file")


func test_four_racers_whose_bodies_overlap_each_run_as_they_do_alone() -> void:
	var results: Array[Dictionary] = check_shared_races(SHARED_SECONDS)
	check_eq(results.size(), Kit.RATES.size(), "races of four in one place, one per rate")
	for result: Dictionary in results:
		var end: RaceState = result["end"]
		# The shorter run holds the hit of all four, their recovery and their protection.
		for racer: RacerState in end.racers:
			check(racer.motion.recovery == MotionState.Recovery.NONE
					and not racer.motion.is_protected(),
					"slot %d is neither recovering nor protected at the end, at %d ticks per second"
					% [racer.slot, result["rate"]])


## The long run (`LONG_TESTS`): the same race for `LONG_SHARED_SECONDS`, through two hits.
func test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits() -> void:
	var results: Array[Dictionary] = check_shared_races(LONG_SHARED_SECONDS)
	check_eq(results.size(), Kit.RATES.size(), "races of four in one place, one per rate")
	for result: Dictionary in results:
		var hit_ticks: Array[PackedInt32Array] = result["hit_ticks"]
		check(hit_ticks.size() >= 2, "ticks with a hit: %d, at %d ticks per second"
				% [hit_ticks.size(), result["rate"]])


## Four racers in one place for `seconds` of race time at each rate, each compared after every
## tick with a race of its own. The race of four and the four races alone of both rates are
## stepped side by side (`Kit.run_side_by_side`; task 03-traversal-validation: the time of the
## default run), each keeping the bytes of its racers after every tick; the comparisons and the
## checks come after. Returns per rate, in the order of `Kit.RATES`, the rate (`rate`), the last
## state (`end`) and the slots of each tick with a hit (`hit_ticks`).
func check_shared_races(seconds: float) -> Array[Dictionary]:
	var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
	var setups: Array[RaceSetup] = []
	var parts: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		var race_setup: RaceSetup = Kit.make_setup(rate, slots)
		var joint: RaceSimulation = Kit.make_race(race_setup)
		var start_tick: int = joint.get_start_tick()
		var ticks: int = start_tick + race_setup.config.seconds_to_ticks(seconds)
		setups.append(race_setup)
		parts.append({"race": joint, "joint": true, "slots": slots, "start_tick": start_tick,
				"ticks": ticks})
		for slot: int in slots:
			parts.append({"race": Kit.make_race(Kit.make_setup(rate, PackedInt32Array([slot]))),
					"joint": false, "slots": slots, "start_tick": start_tick, "ticks": ticks})
	Kit.run_side_by_side(func(index: int) -> void: _step_shared_part(parts[index]), parts.size())
	var results: Array[Dictionary] = []
	var per_rate: int = 1 + slots.size()
	for rate_index: int in Kit.RATES.size():
		var rate: int = Kit.RATES[rate_index]
		var note: String = "at %d ticks per second" % rate
		var joint: Dictionary = parts[rate_index * per_rate]
		var start_tick: int = joint["start_tick"]
		var racing_ticks: int = int(joint["ticks"]) - start_tick
		var joint_bytes: Array = joint["bytes"]
		var joint_ticks: PackedInt64Array = joint["seen_ticks"]
		var same_places: PackedByteArray = joint["same_place"]
		var differences: PackedStringArray = PackedStringArray()
		var shared_ticks: int = 0
		for index: int in joint_bytes.size():
			var tick: int = joint_ticks[index]
			for place: int in slots.size():
				var alone: Dictionary = parts[rate_index * per_rate + 1 + place]
				var alone_ticks: PackedInt64Array = alone["seen_ticks"]
				var alone_bytes: Array = alone["bytes"]
				if (index >= alone_bytes.size() or alone_ticks[index] != tick
						or joint_bytes[index][place] != alone_bytes[index][0]):
					differences.append("tick %d, slot %d" % [tick, slots[place]])
			if tick >= start_tick and same_places[index] == 1:
				shared_ticks += 1
		var hit_ticks: Array[PackedInt32Array] = joint["hit_ticks"]
		for difference: String in differences.slice(0, 5):
			fail("a racer differs from its race alone: %s, %s" % [difference, note])
		check_eq(differences.size(), 0, "racer states that differ from the race alone, %s" % note)
		check(shared_ticks * 10 > racing_ticks * 9,
				"ticks in which the four racers share one place: %d of %d, %s"
				% [shared_ticks, racing_ticks, note])
		# The first row of the course hits all four of them in one tick, and stops nobody.
		check(hit_ticks.size() >= 1, "ticks with a hit: %d, %s" % [hit_ticks.size(), note])
		if hit_ticks.size() >= 1:
			check_eq(hit_ticks[0], slots, "the racers that the first row hit, %s" % note)
		var end: RaceState = joint["end"]
		var metres: float = end.racers[0].motion.s
		check(metres > setups[rate_index].course.row_s[0], "they ran on: %s m, %s"
				% [metres, note])
		check_eq(end.ranking, slots, "equal progress: ranked in slot order, %s" % note)
		results.append({"rate": rate, "end": end, "hit_ticks": hit_ticks})
	return results


## Steps one race of the overlap test (the race of four, or one racer alone, which reads the
## frame of its own slot from the same list) for its ticks with the presses of `gathering_press`.
## Keeps the tick and the bytes of each racer after every tick; the race of four also the slots
## hit in each tick, whether all four share one place, and its last state. No check here.
static func _step_shared_part(part: Dictionary) -> void:
	var race: RaceSimulation = part["race"]
	var slots: PackedInt32Array = part["slots"]
	var start_tick: int = part["start_tick"]
	var joint: bool = part["joint"]
	var bytes: Array[Array] = []
	var seen_ticks: PackedInt64Array = PackedInt64Array()
	var same_place: PackedByteArray = PackedByteArray()
	var hit_ticks: Array[PackedInt32Array] = []
	# One state which every tick is copied into (`copy_state_to` copies the whole state; task
	# 03-test-time-budget).
	var state: RaceState = RaceState.new()
	for index: int in int(part["ticks"]):
		var tick: int = race.get_tick()
		# In the first two racing ticks the racers of the slots 1, 2 and 3 are sent into the
		# middle lane, where the racer of slot 0 runs: four bodies in one place.
		var inputs: Array[InputFrame] = []
		for slot: int in slots:
			inputs.append(InputFrame.create(tick, gathering_press(slot, tick - start_tick)))
		var events: Array[RaceEvent] = race.step(inputs)
		race.copy_state_to(state)
		seen_ticks.append(tick)
		var of_tick: Array[PackedByteArray] = []
		for racer: RacerState in state.racers:
			of_tick.append(racer_bytes(racer))
		bytes.append(of_tick)
		if not joint:
			continue
		var hits: Array[RaceEvent] = Kit.events_of(events, RaceEvents.HIT)
		if not hits.is_empty():
			var hit_slots: PackedInt32Array = PackedInt32Array()
			for hit: RaceEvent in hits:
				hit_slots.append(hit.actor_slot)
			hit_ticks.append(hit_slots)
		var same: bool = true
		for racer: RacerState in state.racers:
			var there: MotionState = state.racers[0].motion
			same = same and racer.motion.s == there.s and racer.motion.lateral == there.lateral
		same_place.append(1 if same else 0)
	part["bytes"] = bytes
	part["seen_ticks"] = seen_ticks
	part["same_place"] = same_place
	part["hit_ticks"] = hit_ticks
	if joint:
		part["end"] = Kit.read_state(race)


func test_every_racer_has_its_own_speed() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
		var race_setup: RaceSetup = Kit.make_setup(rate, slots)
		race_setup.course = Kit.load_open_course(PackedFloat64Array([60.0, 120.0, 180.0]), 240.0)
		race_setup.speed_scales = SPEED_SCALES
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var ticks: int = race_setup.config.seconds_to_ticks(SPEED_TEST_SECONDS)
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, ticks)
		var params: MovementParams = simulation.get_params()
		var state: RaceState = Kit.read_state(simulation)
		for index: int in slots.size():
			var racer: RacerState = state.racers[index]
			check_eq(racer.motion.forward_speed,
					minf(params.base_speed * SPEED_SCALES[index], params.speed_cap),
					"speed of slot %d with the speed scale %s, %s"
					% [racer.slot, SPEED_SCALES[index], note])
			if index > 0:
				check(racer.motion.s > state.racers[index - 1].motion.s,
						"slot %d is ahead of slot %d, %s" % [racer.slot, racer.slot - 1, note])
			# Alone with the same speed scale it runs exactly the same race.
			var solo_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([slots[index]]))
			solo_setup.course = race_setup.course
			solo_setup.speed_scales = PackedFloat64Array([SPEED_SCALES[index]])
			var solo: RaceSimulation = Kit.make_race(solo_setup)
			Kit.skip_countdown(solo)
			Kit.step_idle(solo, ticks)
			check(racer_bytes(Kit.read_state(solo).racers[0]) == racer_bytes(racer),
					"slot %d runs as it does alone, %s" % [racer.slot, note])
		check_eq(state.racers[3].motion.forward_speed, params.speed_cap,
				"the fastest racer runs at the speed cap, %s" % note)
		check_eq(state.ranking, PackedInt32Array([3, 2, 1, 0]), "the faster, the better, %s" % note)


func test_a_finished_racer_takes_no_input_and_stops_before_the_end_of_the_route() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1]))
		# Slot 0 runs at the speed cap. Slot 1 never leaves the start, so the race goes on.
		race_setup.speed_scales = PackedFloat64Array([1.5, 0.0])
		var course: RaceCourse = race_setup.course
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		var control: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var params: MovementParams = simulation.get_params()
		for race: RaceSimulation in [simulation, control]:
			Kit.skip_countdown(race)
			Kit.step_idle(race, 1)
			var before: RaceState = Kit.read_state(race)
			var runner: RacerState = before.racers[0]
			runner.stage_index = course.stage_count() - 1
			runner.checkpoints_passed = course.checkpoints.size()
			runner.motion.s = course.finish_s - 0.5 * params.speed_cap * params.tick_seconds
			runner.motion.forward_speed = params.speed_cap
			check_eq(Kit.write_state(race, before), OK, "the state is taken, %s" % note)
		var finish_tick: int = simulation.get_tick()
		var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		Kit.step_idle(control, 1)
		check_eq(events.size(), 1, "events of the finish tick, %s" % note)
		if events.size() == 1:
			check_eq(events[0].type, RaceEvents.FINISHED, "the event, %s" % note)
		var lane: int = Kit.read_state(simulation).racers[0].motion.lane_from
		var ticks: int = race_setup.config.seconds_to_ticks(RUN_OUT_SECONDS)
		var acted: int = 0
		var later_events: int = 0
		for index: int in ticks:
			var tick: int = simulation.get_tick()
			var bits: int = PRESSES[index % PRESSES.size()]
			var inputs: Array[InputFrame] = [InputFrame.create(tick, bits, bits)]
			later_events += simulation.step(inputs).size()
			Kit.step_idle(control, 1)
			var motion: MotionState = Kit.read_state(simulation).racers[0].motion
			if (motion.mode != MotionState.Mode.GROUNDED or motion.lane_to != lane
					or motion.lane_from != lane or motion.low_profile or motion.height != 0.0
					or motion.jump_buffer_ticks_left != 0 or motion.slide_buffer_ticks_left != 0):
				acted += 1
		check_eq(acted, 0, "ticks in which the finished racer acted on a press, %s" % note)
		check_eq(later_events, 0, "events after the finish, %s" % note)
		check_eq(simulation.state_hash(), control.state_hash(),
				"with presses it runs out as it does without, %s" % note)
		var state: RaceState = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		check(racer.finished and racer.finish_tick == finish_tick and not racer.did_not_finish,
				"it stays finished in tick %d, %s" % [finish_tick, note])
		check_eq(racer.motion.forward_speed, 0.0, "it has stopped, %s" % note)
		check(racer.motion.s > course.finish_s and racer.motion.s < course.route_length_m,
				"it stands at %s m, between the finish gate and the end of the route, %s"
				% [racer.motion.s, note])
		check_eq(state.phase, RaceState.Phase.RACING, "the race of the other racer goes on")
		check_eq(state.ranking, PackedInt32Array([0, 1]), "the ranking, %s" % note)


func test_a_snapshot_is_the_version_and_the_canonical_bytes_of_the_state() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
		var first: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		var second: RaceSimulation = Kit.make_race(Kit.make_setup(rate, slots))
		for race: RaceSimulation in [first, second]:
			Kit.skip_countdown(race)
			var jump: Array[InputFrame] = [InputFrame.create(race.get_tick(), InputFrame.JUMP)]
			race.step(jump)
			Kit.step_idle(race, 40)
		var bytes: PackedByteArray = first.snapshot()
		check(bytes == second.snapshot(), "equal races give equal bytes, %s" % note)
		check_eq(first.state_hash(), second.state_hash(), "and equal hashes, %s" % note)
		check_eq(first.state_hash(), SimHash.hash_bytes(bytes),
				"the hash is the project hash of the snapshot, %s" % note)
		var reader: CanonicalReader = CanonicalReader.new(bytes)
		check_eq(reader.read_s32(), RaceSimulation.SNAPSHOT_VERSION,
				"the bytes start with the version, %s" % note)
		var state: RaceState = RaceState.new()
		check(state.read_from(reader), "the state is read from the bytes, %s" % note)
		check(reader.is_at_end() and not reader.has_error(), "to their end, %s" % note)
		check(state.to_bytes() == Kit.read_state(first).to_bytes(),
				"the bytes hold the state that a caller is given, %s" % note)
		check(Kit.snapshot_of(state) == bytes, "the same bytes again, %s" % note)
		Kit.step_idle(second, 1)
		check(second.snapshot() != bytes, "one tick later: other bytes, %s" % note)
		check_ne(second.state_hash(), first.state_hash(), "and another hash, %s" % note)


func test_restore_refuses_bytes_that_are_not_a_snapshot_of_this_race() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 2]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 12)
		var good: PackedByteArray = simulation.snapshot()
		var hash_before: int = simulation.state_hash()
		var refused: Dictionary[String, PackedByteArray] = {}
		refused["no bytes"] = PackedByteArray()
		refused["bytes that end early"] = good.slice(0, good.size() - 1)
		refused["the version alone"] = good.slice(0, 4)
		var longer: PackedByteArray = good.duplicate()
		longer.append(0)
		refused["bytes that go on"] = longer
		var writer: CanonicalWriter = CanonicalWriter.new()
		writer.write_s32(RaceSimulation.SNAPSHOT_VERSION + 1)
		Kit.read_state(simulation).write_to(writer)
		refused["another version"] = writer.to_bytes()
		check_eq(good[PHASE_OFFSET], RaceState.Phase.RACING, "the byte of the phase, %s" % note)
		var no_phase: PackedByteArray = good.duplicate()
		no_phase[PHASE_OFFSET] = RaceState.PHASE_COUNT
		refused["a phase that does not exist"] = no_phase
		for label: String in BROKEN_STATES:
			var broken: RaceState = broken_state(simulation, race_setup.course, label)
			check(Kit.snapshot_of(broken) != good, "the state with %s differs" % label)
			refused[label] = Kit.snapshot_of(broken)
		for label: String in refused:
			check_eq(simulation.restore(refused[label]), ERR_INVALID_DATA,
					"restore of %s, %s" % [label, note])
			check_eq(simulation.state_hash(), hash_before,
					"the state is unchanged after %s, %s" % [label, note])
		check_eq(simulation.get_tick(), simulation.get_start_tick() + 12,
				"the tick stays, %s" % note)
		# The bytes of the race itself are taken, by it and by a new race with the same set-up.
		check_eq(simulation.restore(good), OK, "its own snapshot is taken, %s" % note)
		check_eq(simulation.state_hash(), hash_before, "and gives the same state, %s" % note)
		var fresh: RaceSimulation = Kit.make_race(race_setup)
		check_eq(fresh.restore(good), OK, "a new race takes the snapshot, %s" % note)
		check_eq(fresh.state_hash(), hash_before, "and has the same state, %s" % note)
		check_eq(fresh.get_tick(), simulation.get_tick(), "and the same tick, %s" % note)
		# A race with another set-up does not: other racers.
		var other: RaceSimulation = Kit.make_race(Kit.make_setup(rate, PackedInt32Array([0, 1])))
		var other_hash: int = other.state_hash()
		check_eq(other.restore(good), ERR_INVALID_DATA, "a race of other racers, %s" % note)
		check_eq(other.state_hash(), other_hash, "keeps its state, %s" % note)
		# The first racing tick has the number of the start tick: until it is done the phase
		# is the countdown.
		var edge: RaceState = Kit.read_state(simulation)
		edge.tick = edge.start_tick
		edge.phase = RaceState.Phase.COUNTDOWN
		check_eq(Kit.write_state(simulation, edge), OK,
				"the last state of the countdown is taken, %s" % note)
		edge.tick = edge.start_tick + 1
		check_eq(Kit.write_state(simulation, edge), ERR_INVALID_DATA,
				"the countdown phase one tick later, %s" % note)


## The canonical bytes of every racer of a race, one after another.
func racers_bytes(simulation: RaceSimulation) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	for racer: RacerState in Kit.read_state(simulation).racers:
		racer.write_to(writer)
	return writer.to_bytes()


static func racer_bytes(racer: RacerState) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	racer.write_to(writer)
	return writer.to_bytes()


## What a racer presses to reach the middle lane, where the racer of slot 0 starts: the start
## lanes of the slots 0 to 3 are 2, 1, 3 and 0. The second press of slot 3 is queued.
static func gathering_press(slot: int, racing_tick: int) -> int:
	if racing_tick == 0:
		match slot:
			1, 3:
				return InputFrame.LANE_RIGHT
			2:
				return InputFrame.LANE_LEFT
	if racing_tick == 1 and slot == 3:
		return InputFrame.LANE_RIGHT
	return 0


func bad_setup_labels() -> PackedStringArray:
	return PackedStringArray([
		"no tick settings", "no movement tunables", "no course", "no racer", "five racers",
		"a slot that does not exist", "a negative slot", "slots out of order", "a slot twice",
		"a slot without a start lane", "speed scales for another number of racers",
		"a negative speed scale", "a speed scale that is not a number",
		"FLOW tunables with a problem",
		"other lanes than the tunables", "another lane width than the tunables",
		"a course with a problem", "a tick rate of zero", "a negative match id",
		"a negative race id", "a negative first event id",
	])


## A set-up that differs from a good one in the one thing that the label names.
func bad_setup(rate: int, label: String) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1]))
	match label:
		"no tick settings":
			race_setup.config = null
		"no movement tunables":
			race_setup.movement = null
		"no course":
			race_setup.course = null
		"no racer":
			race_setup.racer_slots = PackedInt32Array()
		"five racers":
			race_setup.racer_slots = PackedInt32Array([0, 1, 2, 3, 4])
		"a slot that does not exist":
			race_setup.racer_slots = PackedInt32Array([0, RaceState.MAX_RACERS])
		"a negative slot":
			race_setup.racer_slots = PackedInt32Array([-1])
		"slots out of order":
			race_setup.racer_slots = PackedInt32Array([1, 0])
		"a slot twice":
			race_setup.racer_slots = PackedInt32Array([1, 1])
		"a slot without a start lane":
			race_setup.course.start_lanes = PackedInt32Array([2, 1])
			race_setup.racer_slots = PackedInt32Array([0, 2])
		"speed scales for another number of racers":
			race_setup.speed_scales = PackedFloat64Array([1.0])
		"a negative speed scale":
			race_setup.speed_scales = PackedFloat64Array([1.0, -0.5])
		"a speed scale that is not a number":
			race_setup.speed_scales = PackedFloat64Array([NAN, 1.0])
		"FLOW tunables with a problem":
			race_setup.flow = FlowConfig.new()
			race_setup.flow.boost_spend_flow = 0
		"other lanes than the tunables":
			race_setup.movement.lane_count = 7
		"another lane width than the tunables":
			race_setup.movement.lane_width_m = 2.5
		"a course with a problem":
			race_setup.course.finish_s = 0.0
		"a tick rate of zero":
			race_setup.config.ticks_per_second = 0
		"a negative match id":
			race_setup.match_id = -1
		"a negative race id":
			race_setup.race_id = -1
		"a negative first event id":
			race_setup.first_event_id = -1
	return race_setup


## The state of a race of the slots 0 and 2, changed in the one thing that the label names.
func broken_state(simulation: RaceSimulation, course: RaceCourse, label: String) -> RaceState:
	var state: RaceState = Kit.read_state(simulation)
	match label:
		"another match":
			state.match_id += 1
		"another race":
			state.race_id += 1
		"another countdown":
			state.start_tick -= 1
		"a negative tick":
			state.tick = -1
			state.phase = RaceState.Phase.COUNTDOWN
		"a negative event id":
			state.next_event_id = -1
		"one racer less":
			state.racers.pop_back()
			state.ranking = PackedInt32Array([0])
		"one racer more":
			var third: RacerState = RacerState.new()
			third.slot = 3
			state.racers.append(third)
			state.ranking.append(3)
		"another slot":
			state.racers[1].slot = 3
			state.ranking = PackedInt32Array([0, 3])
		"a stage beyond the last":
			state.racers[1].stage_index = course.stage_count()
		"a negative stage":
			state.racers[0].stage_index = -1
		"a ranking with one racer twice":
			state.ranking = PackedInt32Array([0, 0])
		"a ranking with a slot that is not in the race":
			state.ranking = PackedInt32Array([0, 1])
		"a ranking of another length":
			state.ranking = PackedInt32Array([0])
		"the countdown phase after the first racing tick":
			state.phase = RaceState.Phase.COUNTDOWN
		"the racing phase inside the countdown":
			state.tick = state.start_tick - 1
		"the ended phase before the start":
			state.tick = 0
			state.phase = RaceState.Phase.ENDED
	return state
