extends "res://tests/harness/suite.gd"
## Progress along the stages of a course (docs/TECHNICAL_PLAN.md TD-005 and TD-033; 03
## "Progress and finish"; 04 on how a race ends): checkpoints in order, the mapped progress
## inside a stage, the live ranking with its tie rule, the finish with its tick and its
## fraction inside the tick, and the finish order.
##
## Where a test needs a racer at a place that no input reaches quickly, or at one that no
## input reaches at all (beyond a checkpoint that it did not cross), it writes that state into
## the race through `restore` (`Kit.write_state`). The expected ranking is computed by
## `Kit.expected_ranking` from positions and gates alone, without the ranking code.

const Kit := preload("res://tests/race/race_kit.gd")

## A course without hazards: three checkpoints and the finish gate, 60 m apart.
const OPEN_CHECKPOINTS: PackedFloat64Array = [60.0, 120.0, 180.0]
const OPEN_FINISH: float = 240.0
## Long enough for a racer at the base speed to run from the first stage over the finish gate.
const SHORT_LIMIT_SECONDS: float = 16.0
## The shares of a tick after which the racers of the finish tests reach the gate.
const SHARES: PackedFloat64Array = [0.125, 0.5, 0.875]
const TOLERANCE: float = 0.000000001
## The speed scales of the racers of the ranking test (`RaceSetup.speed_scales`, which replaced
## `speed_multipliers` with the same meaning, TD-045): the slowest starts ahead, the fastest
## behind.
const MULTIPLIERS: PackedFloat64Array = [0.7, 1.0, 1.2, 1.5]
const STAGGER_M: PackedFloat64Array = [45.0, 30.0, 15.0, 0.0]
## The racers of the ranking test on the greybox course. Slot 0 gets no input: it runs into the
## hazards of its lane and falls into the gap. The slots 1 to 3 are driven by recorded input
## scripts at three speeds; a script fits the speed it was recorded at, so the racers beside
## the one at 1.0 press at the wrong places and take hits.
const COURSE_SCRIPTS: PackedStringArray = ["clean_05", "clean_07", "clean_09"]
const COURSE_MULTIPLIERS: PackedFloat64Array = [1.0, 0.95, 1.0, 1.05]
## Race time of that test: past the gap and the recovery of the racer that falls into it.
const COURSE_SECONDS: float = 36.0


## The ranking test compares the ranking after every tick of a race of four.
func get_timeout_msec() -> int:
	return 30000


func test_the_mapped_progress_is_the_share_of_the_stage_that_lies_behind() -> void:
	var course: RaceCourse = Kit.load_course()
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	check_eq(tracker.stage_count(), 4, "stages of the greybox course")
	check_eq(tracker.stage_start_s(0), 0.0, "the first stage starts at the start")
	check_eq(tracker.gate_s(0), 190.0, "the first stage ends at the first checkpoint")
	check_eq(tracker.stage_start_s(1), 190.0, "the second stage starts there")
	check_eq(tracker.gate_s(3), 720.0, "the last stage ends at the finish gate")
	check_eq(tracker.stage_progress(0, 95.0), 0.5, "half of the first stage")
	check_eq(tracker.stage_progress(1, 280.0), 0.5, "half of the second stage")
	check_eq(tracker.stage_progress(3, 720.0), 1.0, "on the finish gate")
	# A recovery may put a racer behind the start of its stage; it then has no progress in it.
	check_eq(tracker.stage_progress(1, 100.0), 0.0, "behind the start of the stage")
	check_eq(tracker.stage_progress(0, 500.0), 1.0, "beyond the gate of the stage")
	for stage: int in tracker.stage_count():
		check_eq(tracker.gate_s(stage), course.gate_s(stage), "gate %d of the course" % stage)


func test_a_gate_is_crossed_from_before_it_to_it_or_beyond() -> void:
	var none: float = RaceProgressTracker.NO_CROSSING
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 99.0, 101.0), 0.5, "through the gate")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 99.5, 101.5), 0.25, "a quarter in")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 98.0, 100.0), 1.0,
			"a movement that ends on the gate has crossed it")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 100.0, 102.0), none,
			"a movement that starts on the gate crossed it in the tick before")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 97.0, 99.0), none, "before the gate")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 101.0, 103.0), none, "beyond it")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 101.0, 99.0), none, "backwards")
	check_eq(RaceProgressTracker.crossing_fraction(100.0, 99.0, 99.0), none, "at rest")


func test_the_tracker_counts_every_gate_of_one_movement_in_order() -> void:
	# No tick of a race crosses two gates (they lie at least 1 m apart, a racer moves 0.3 m
	# at most), but the tracker does not depend on that.
	var course: RaceCourse = Kit.load_open_course(PackedFloat64Array([10.0, 11.0]), 12.0)
	check_eq(course.problems(), PackedStringArray(), "problems of the course")
	var tracker: RaceProgressTracker = RaceProgressTracker.new(course)
	var racer: RacerState = RacerState.new()
	racer.motion.s = 11.5
	check_eq(tracker.advance(racer, 9.5, 77), 2, "gates crossed from 9.5 m to 11.5 m")
	check_eq(racer.stage_index, 2, "stage after two checkpoints")
	check_eq(racer.checkpoints_passed, 2, "checkpoints passed")
	check_eq(racer.stage_entry_tick, 77, "tick of entering the stage")
	check_eq(racer.stage_progress, 0.5, "progress inside the last stage")
	check(not racer.finished, "the finish gate lies ahead")
	racer.motion.s = 12.5
	check_eq(tracker.advance(racer, 11.5, 78), 1, "gates crossed from 11.5 m to 12.5 m")
	check(racer.finished, "the racer has finished")
	check_eq(racer.finish_tick, 78, "finish tick")
	check_eq(racer.finish_fraction, 0.5, "fraction of the finish tick")
	check_eq(racer.checkpoints_passed, 2, "the finish gate is no checkpoint")
	racer.motion.s = 13.5
	check_eq(tracker.advance(racer, 12.5, 79), 0, "a finished racer crosses nothing")
	check_eq(racer.finish_tick, 78, "its finish tick stays")
	# One movement over both checkpoints and the finish gate.
	var fast: RacerState = RacerState.new()
	fast.motion.s = 13.0
	check_eq(tracker.advance(fast, 9.0, 5), 3, "gates crossed from 9 m to 13 m")
	check(fast.finished and fast.checkpoints_passed == 2, "two checkpoints, then the finish")
	check_eq(fast.finish_fraction, 0.75, "the finish gate after three quarters of the way")


func test_checkpoints_passed_in_order_advance_the_stage_and_lead_to_the_finish() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = open_setup(rate, PackedInt32Array([0]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var course: RaceCourse = race_setup.course
		var step: float = step_length(simulation)
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 1)
		for gate: int in course.stage_count():
			# Half a step before the gate of its stage, at the base speed.
			var state: RaceState = Kit.read_state(simulation)
			var racer: RacerState = state.racers[0]
			check_eq(racer.stage_index, gate, "stage before gate %d, %s" % [gate, note])
			racer.motion.s = course.gate_s(gate) - 0.5 * step
			racer.motion.forward_speed = simulation.get_params().base_speed
			check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
			var tick: int = simulation.get_tick()
			var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
			racer = Kit.read_state(simulation).racers[0]
			if gate < course.stage_count() - 1:
				check_eq(event_types(events), PackedStringArray(["checkpoint_passed"]),
						"events of the tick that crosses gate %d, %s" % [gate, note])
				check_eq(events[0].magnitude, float(gate + 1), "number of the checkpoint")
				check_eq(events[0].tick, tick, "tick of the event")
				check_eq(racer.stage_index, gate + 1, "stage behind gate %d, %s" % [gate, note])
				check_eq(racer.checkpoints_passed, gate + 1, "checkpoints passed, %s" % note)
				check_eq(racer.stage_entry_tick, tick, "tick of entering the stage, %s" % note)
				check(not racer.finished, "not finished behind gate %d" % gate)
			else:
				check_eq(event_types(events), PackedStringArray(["finished", "race_ended"]),
						"events of the tick that crosses the finish gate, %s" % note)
				check(racer.finished and not racer.did_not_finish, "finished, %s" % note)
				check_eq(racer.finish_tick, tick, "finish tick, %s" % note)
				check_eq(racer.checkpoints_passed, course.checkpoints.size(),
						"every checkpoint was passed, %s" % note)


func test_a_racer_beyond_a_checkpoint_that_it_did_not_cross_cannot_finish() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = open_setup(rate, PackedInt32Array([0]))
		race_setup.course.time_limit_seconds = SHORT_LIMIT_SECONDS
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var course: RaceCourse = race_setup.course
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 1)
		# 5 m beyond the first checkpoint, in the first stage: no step of a race leads here.
		var state: RaceState = Kit.read_state(simulation)
		state.racers[0].motion.s = course.gate_s(0) + 5.0
		state.racers[0].motion.forward_speed = simulation.get_params().base_speed
		check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
		var events: Array[RaceEvent] = []
		var beyond_finish_tick: int = -1
		while Kit.events_of(events, RaceEvents.RACE_ENDED).is_empty():
			events.append_array(Kit.step_idle(simulation, 1))
			var now: RacerState = Kit.read_state(simulation).racers[0]
			if beyond_finish_tick < 0 and now.motion.s > course.finish_s:
				beyond_finish_tick = simulation.get_tick() - 1
				check(not now.finished, "beyond the finish gate and not finished, %s" % note)
			if simulation.get_tick() > simulation.get_start_tick() + simulation.get_limit_ticks():
				fail("the race did not end at its limit, %s" % note)
				break
		check(beyond_finish_tick > 0, "the racer ran over every gate: tick %d, %s"
				% [beyond_finish_tick, note])
		check_eq(event_types(events), PackedStringArray(["race_ended"]),
				"no checkpoint and no finish on the way, %s" % note)
		check_eq(events[events.size() - 1].context_tags,
				[RaceEvents.TAG_TIME_LIMIT] as Array[StringName], "why the race ended, %s" % note)
		var racer: RacerState = Kit.read_state(simulation).racers[0]
		check(racer.motion.s > course.finish_s, "it stands at %s m, %s" % [racer.motion.s, note])
		check_eq(racer.stage_index, 0, "its stage, %s" % note)
		check_eq(racer.checkpoints_passed, 0, "its checkpoints, %s" % note)
		check(not racer.finished and racer.did_not_finish, "marked as not finished, %s" % note)
		check_eq(racer.finish_tick, RacerState.NO_TICK, "no finish tick, %s" % note)
		# The gate of a later stage does not count for a racer of an earlier one either.
		var second: RaceSimulation = Kit.make_race(race_setup)
		Kit.skip_countdown(second)
		Kit.step_idle(second, 1)
		state = Kit.read_state(second)
		state.racers[0].motion.s = course.gate_s(1) - 0.5 * step_length(second)
		state.racers[0].motion.forward_speed = second.get_params().base_speed
		check_eq(Kit.write_state(second, state), OK, "the state is taken, %s" % note)
		check_eq(Kit.step_idle(second, 1).size(), 0,
				"no event when a racer of stage 0 crosses the second checkpoint, %s" % note)
		check_eq(Kit.read_state(second).racers[0].stage_index, 0, "it stays in stage 0, %s" % note)


func test_the_finish_has_the_tick_and_the_fraction_of_the_hand_computed_crossing() -> void:
	# A racer at the base speed of 12 m/s moves 0.2 m in a tick of 1/60 s (0.1 m at 120
	# ticks per second). Placed the share q of that step before the finish gate, it reaches
	# the gate after the share q of the tick: the fraction is q, and its race time is the
	# number of racing ticks before this one plus q, times the length of a tick.
	for rate: int in Kit.RATES:
		for share: float in SHARES:
			var note: String = "share %s at %d ticks per second" % [share, rate]
			var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
			var simulation: RaceSimulation = Kit.make_race(race_setup)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			var step: float = step_length(simulation)
			check_eq(step, 12.0 / float(rate), "metres per tick at the base speed, %s" % note)
			Kit.skip_countdown(simulation)
			Kit.step_idle(simulation, 3)
			var state: RaceState = Kit.read_state(simulation)
			var racer: RacerState = state.racers[0]
			racer.stage_index = race_setup.course.stage_count() - 1
			racer.checkpoints_passed = race_setup.course.checkpoints.size()
			racer.motion.s = race_setup.course.finish_s - share * step
			racer.motion.forward_speed = params.base_speed
			check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
			var tick: int = simulation.get_tick()
			check_eq(tick, simulation.get_start_tick() + 3, "the tick of the crossing, %s" % note)
			var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
			check_eq(event_types(events), PackedStringArray(["finished", "race_ended"]),
					"events of the finish tick, %s" % note)
			racer = Kit.read_state(simulation).racers[0]
			check(racer.finished, "finished, %s" % note)
			check_eq(racer.finish_tick, tick, "finish tick, %s" % note)
			check_near(racer.finish_fraction, share, TOLERANCE, "finish fraction, %s" % note)
			check(racer.finish_fraction > 0.0 and racer.finish_fraction <= 1.0,
					"the fraction lies above 0 and at most at 1, %s" % note)
			check_eq(racer.stage_progress, 1.0, "progress of a finished racer, %s" % note)
			if events.size() == 2:
				var finish: RaceEvent = events[0]
				check_eq(finish.tick, tick, "tick of the event, %s" % note)
				check_eq(finish.actor_slot, 0, "actor of the event, %s" % note)
				check_eq(finish.place_after, 1, "place of the event, %s" % note)
				check_near(finish.magnitude, (3.0 + share) / float(rate), TOLERANCE,
						"race time in seconds, %s" % note)


func test_the_fraction_is_the_share_of_the_way_of_the_tick_while_the_speed_changes() -> void:
	# A racer at rest 1 mm before the finish gate: in its first tick it gains the speed v1 of
	# the eased start and moves v1 / 2 times the tick length (TD-028 item 4), so the gate is
	# reached after 0.001 m of that way.
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var params: MovementParams = simulation.get_params()
		Kit.skip_countdown(simulation)
		var state: RaceState = Kit.read_state(simulation)
		var racer: RacerState = state.racers[0]
		racer.stage_index = race_setup.course.stage_count() - 1
		racer.checkpoints_passed = race_setup.course.checkpoints.size()
		racer.motion.s = race_setup.course.finish_s - 0.001
		check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
		var first_speed: float = maxf(params.base_speed * params.ease_fraction,
				params.min_speed_step)
		var way: float = 0.5 * first_speed * params.tick_seconds
		check(way > 0.001, "the first tick moves the racer %s m, %s" % [way, note])
		var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		check_eq(event_types(events), PackedStringArray(["race_started", "finished",
				"race_ended"]), "events of the first racing tick, %s" % note)
		racer = Kit.read_state(simulation).racers[0]
		check_near(racer.finish_fraction, 0.001 / way, 0.000001, "finish fraction, %s" % note)
		check_eq(racer.finish_tick, simulation.get_start_tick(), "finish tick, %s" % note)


func test_the_ranking_is_the_order_by_stage_and_progress_at_every_tick() -> void:
	# The races of the two rates are set up here, stepped side by side (`Kit.run_side_by_side`;
	# task 03-traversal-validation: the time of the default run) and judged after both have run.
	var races: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = open_setup(rate, PackedInt32Array([0, 1, 2, 3]))
		race_setup.speed_scales = MULTIPLIERS
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		races.append({"note": note, "simulation": simulation, "course": race_setup.course,
				"tracker": RaceProgressTracker.new(race_setup.course)})
	Kit.run_side_by_side(func(index: int) -> void:
			_run_staggered_race(races[index]), races.size())
	for race: Dictionary in races:
		var note: String = race["note"]
		var state: RaceState = race["state"]
		var mismatches: PackedStringArray = race["mismatches"]
		var seen: Dictionary = race["seen"]
		var finish_slots: PackedInt32Array = race["finish_slots"]
		var finish_places: PackedInt32Array = race["finish_places"]
		var finish_ticks: PackedInt64Array = race["finish_ticks"]
		var event_ticks: PackedInt64Array = race["event_ticks"]
		var stage_leads: int = race["stage_leads"]
		check_eq(race["written"], OK, "the state is taken, %s" % note)
		for index: int in finish_slots.size():
			check_eq(finish_ticks[index], event_ticks[index],
					"finish tick of slot %d, %s" % [finish_slots[index], note])
		for mismatch: String in mismatches.slice(0, 5):
			fail("%s, %s" % [mismatch, note])
		check_eq(mismatches.size(), 0, "ticks whose ranking is not the expected order, %s" % note)
		check(race["ended"], "the race ended before its limit, %s" % note)
		check(seen.size() >= 5, "different rankings in the race: %d (%s), %s"
				% [seen.size(), str(seen.keys()), note])
		check(stage_leads > 0, "ticks in which the stage decided against the progress: %d, %s"
				% [stage_leads, note])
		# The finish order is the order of finish tick and fraction, and it is the last ranking.
		check_eq(finish_slots, PackedInt32Array([3, 2, 1, 0]), "slots in finish order, %s" % note)
		check_eq(finish_places, PackedInt32Array([1, 2, 3, 4]), "their places, %s" % note)
		check_eq(state.ranking, finish_slots, "the last ranking, %s" % note)
		var previous_tick: int = -1
		for slot: int in finish_slots:
			var racer: RacerState = state.racer_of_slot(slot)
			check(racer.finished and racer.finish_tick > previous_tick,
					"slot %d finished in tick %d, after the racer before it, %s"
					% [slot, racer.finish_tick, note])
			previous_tick = racer.finish_tick
		# The winner stopped behind the gate long ago; the ranking does not follow positions.
		check(state.racer_of_slot(0).motion.s > state.racer_of_slot(3).motion.s
				or state.racer_of_slot(3).motion.forward_speed == 0.0,
				"the winner has run out, %s" % note)


## Steps one race of the staggered ranking test through its countdown, puts its racers at their
## staggered places and steps it to its end or its limit, keeping in `race` what the checks read.
## No check here: it runs beside the race of the other rate.
static func _run_staggered_race(race: Dictionary) -> void:
	var simulation: RaceSimulation = race["simulation"]
	var course: RaceCourse = race["course"]
	var tracker: RaceProgressTracker = race["tracker"]
	# Through the countdown nobody moves: four racers with the same progress, in slot order.
	var mismatches: PackedStringArray = PackedStringArray()
	# One state that every tick is copied into (`copy_state_to` copies all of it).
	var view: RaceState = RaceState.new()
	var no_inputs: Array[InputFrame] = []
	for index: int in simulation.get_start_tick():
		simulation.step(no_inputs)
		simulation.copy_state_to(view)
		if view.ranking != PackedInt32Array([0, 1, 2, 3]):
			mismatches.append("countdown tick %d: %s" % [index, view.ranking])
	# The slowest racer starts 45 m ahead, the fastest at the start line.
	var state: RaceState = Kit.read_state(simulation)
	for index: int in state.racers.size():
		state.racers[index].motion.s = STAGGER_M[index]
	race["written"] = Kit.write_state(simulation, state)
	var seen: Dictionary[String, int] = {}
	var finish_slots: PackedInt32Array = PackedInt32Array()
	var finish_places: PackedInt32Array = PackedInt32Array()
	# Per finish: the finish tick of the state of that tick, and the tick of the event.
	var finish_ticks: PackedInt64Array = PackedInt64Array()
	var event_ticks: PackedInt64Array = PackedInt64Array()
	var stage_leads: int = 0
	var ended: bool = false
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while not ended and simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		var events: Array[RaceEvent] = simulation.step(no_inputs)
		simulation.copy_state_to(view)
		state = view
		var expected: PackedInt32Array = Kit.expected_ranking(state, course)
		if state.ranking != expected:
			mismatches.append("tick %d: %s, expected %s" % [tick, state.ranking, expected])
		var ranking_text: String = str(state.ranking)
		seen[ranking_text] = int(seen.get(ranking_text, 0)) + 1
		for racer: RacerState in state.racers:
			if racer.finished:
				continue
			var mapped: float = tracker.stage_progress(racer.stage_index, racer.motion.s)
			if racer.stage_progress != mapped:
				mismatches.append("tick %d: progress of slot %d" % [tick, racer.slot])
		# A racer in a later stage ranks before one that is further along its own stage.
		var leader: RacerState = state.racer_of_slot(state.ranking[0])
		var second: RacerState = state.racer_of_slot(state.ranking[1])
		if (not leader.finished and leader.stage_index > second.stage_index
				and leader.stage_progress < second.stage_progress):
			stage_leads += 1
		for event: RaceEvent in events:
			if event.type == RaceEvents.FINISHED:
				finish_slots.append(event.actor_slot)
				finish_places.append(event.place_after)
				finish_ticks.append(state.racer_of_slot(event.actor_slot).finish_tick)
				event_ticks.append(tick)
			ended = ended or event.type == RaceEvents.RACE_ENDED
	race["state"] = state
	race["mismatches"] = mismatches
	race["seen"] = seen
	race["finish_slots"] = finish_slots
	race["finish_places"] = finish_places
	race["finish_ticks"] = finish_ticks
	race["event_ticks"] = event_ticks
	race["stage_leads"] = stage_leads
	race["ended"] = ended


func test_the_ranking_follows_scripted_racers_through_hits_and_a_fall_on_the_course() -> void:
	# The races of the two rates are set up here, stepped side by side (`Kit.run_side_by_side`;
	# task 03-traversal-validation: the time of the default run) and judged after both have run.
	var races: Array[Dictionary] = []
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]))
		race_setup.speed_scales = COURSE_MULTIPLIERS
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var players: Array[InputScriptPlayer] = []
		for script_name: String in COURSE_SCRIPTS:
			players.append(InputScriptPlayer.new(Kit.load_recording(script_name),
					race_setup.config, simulation.get_start_tick()))
		var driven: PackedInt32Array = PackedInt32Array()
		for player: InputScriptPlayer in players:
			driven.append(player.get_slot())
		check_eq(driven, PackedInt32Array([1, 2, 3]), "the slots that a script drives, %s" % note)
		races.append({"note": note, "simulation": simulation, "course": race_setup.course,
				"tracker": RaceProgressTracker.new(race_setup.course), "players": players,
				"last_tick": simulation.get_start_tick()
				+ race_setup.config.seconds_to_ticks(COURSE_SECONDS)})
	Kit.run_side_by_side(func(index: int) -> void:
			_run_scripted_course_race(races[index]), races.size())
	for race: Dictionary in races:
		var note: String = race["note"]
		var view: RaceState = race["view"]
		var mismatches: PackedStringArray = race["mismatches"]
		var seen: Dictionary = race["seen"]
		var harmed: Dictionary = race["harmed"]
		var fallen: Dictionary = race["fallen"]
		var falls: int = race["falls"]
		var place_before_fall: int = race["place_before_fall"]
		var worst_place_after_fall: int = race["worst_place_after_fall"]
		for mismatch: String in mismatches.slice(0, 5):
			fail("%s, %s" % [mismatch, note])
		check_eq(mismatches.size(), 0, "ticks whose ranking is not the expected order, %s" % note)
		check_eq(view.phase, RaceState.Phase.RACING, "the race is still on, %s" % note)
		check(int(race["presses"]) >= 20, "presses of the three scripts: %d, %s"
				% [race["presses"], note])
		# The race was one in which the order had something to follow.
		check(int(race["hits"]) >= 4 and harmed.size() >= 3,
				"hits: %d, racers hit or fallen: %d, %s" % [race["hits"], harmed.size(), note])
		check(not harmed.has(2), "the racer at the speed of its script ran clean, %s" % note)
		# The racer without input falls into the gap of its lane; so may one whose script
		# presses at the wrong places. Nothing but a fall moves a racer back.
		check(falls >= 1 and fallen.has(0), "falls into the gap: %d, by the slots %s, %s"
				% [falls, str(fallen.keys()), note])
		check_eq(race["put_back"], falls,
				"ticks that put a racer back are the ticks of the falls, %s" % note)
		check(worst_place_after_fall > place_before_fall and place_before_fall >= 1,
				"the fall cost slot 0 places: from place %d to place %d, %s"
				% [place_before_fall, worst_place_after_fall, note])
		check(seen.size() >= 4, "different rankings in the race: %d (%s), %s"
				% [seen.size(), str(seen.keys()), note])


## Steps one race of the scripted ranking test to its last tick and keeps in `race` what the
## checks read. No check here: it runs beside the race of the other rate.
static func _run_scripted_course_race(race: Dictionary) -> void:
	var simulation: RaceSimulation = race["simulation"]
	var course: RaceCourse = race["course"]
	var tracker: RaceProgressTracker = race["tracker"]
	var players: Array[InputScriptPlayer] = race["players"]
	var last_tick: int = race["last_tick"]
	var inputs: Array[InputFrame] = []
	var view: RaceState = RaceState.new()
	var mismatches: PackedStringArray = PackedStringArray()
	var seen: Dictionary[String, int] = {}
	var harmed: Dictionary[int, bool] = {}
	var fallen: Dictionary[int, bool] = {}
	var presses: int = 0
	var hits: int = 0
	var falls: int = 0
	var put_back: int = 0
	var place_before_fall: int = 0
	var worst_place_after_fall: int = 0
	var previous_s: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
	while simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
			presses += 1 if player.pressed_at(tick) != 0 else 0
		var place_before: int = view.place_of(0)
		var events: Array[RaceEvent] = simulation.step(inputs)
		simulation.copy_state_to(view)
		var expected: PackedInt32Array = Kit.expected_ranking(view, course)
		if view.ranking != expected:
			mismatches.append("tick %d: %s, expected %s" % [tick, view.ranking, expected])
		var ranking_text: String = str(view.ranking)
		seen[ranking_text] = int(seen.get(ranking_text, 0)) + 1
		for index: int in view.racers.size():
			var racer: RacerState = view.racers[index]
			var mapped: float = tracker.stage_progress(racer.stage_index, racer.motion.s)
			if racer.stage_progress != mapped:
				mismatches.append("tick %d: progress of slot %d" % [tick, racer.slot])
			# Only a fall puts a racer back: its place is the one of where it stands now.
			put_back += 1 if racer.motion.s < previous_s[index] else 0
			previous_s[index] = racer.motion.s
		for event: RaceEvent in events:
			if event.type == RaceEvents.HIT:
				hits += 1
				harmed[event.actor_slot] = true
			elif event.type == RaceEvents.FELL:
				falls += 1
				harmed[event.actor_slot] = true
				fallen[event.actor_slot] = true
				if event.actor_slot == 0:
					place_before_fall = place_before
		if fallen.has(0):
			worst_place_after_fall = maxi(worst_place_after_fall, view.place_of(0))
	race["view"] = view
	race["mismatches"] = mismatches
	race["seen"] = seen
	race["harmed"] = harmed
	race["fallen"] = fallen
	race["presses"] = presses
	race["hits"] = hits
	race["falls"] = falls
	race["put_back"] = put_back
	race["place_before_fall"] = place_before_fall
	race["worst_place_after_fall"] = worst_place_after_fall


func test_ties_resolve_by_the_tick_of_entering_the_stage_and_then_by_the_slot() -> void:
	# Stage before progress.
	check_eq(order([moving(0, 1, 0.9, 50), moving(3, 2, 0.1, 80)]), PackedInt32Array([3, 0]),
			"a later stage ranks first")
	check_eq(order([moving(0, 2, 0.4, 50), moving(1, 2, 0.6, 80)]), PackedInt32Array([1, 0]),
			"more progress in the same stage ranks first")
	# The documented tie rule: the earlier tick of entering the stage, then the lower slot.
	check_eq(order([moving(0, 2, 0.5, 81), moving(3, 2, 0.5, 80)]), PackedInt32Array([3, 0]),
			"equal progress: the racer that entered the stage earlier")
	check_eq(order([moving(2, 2, 0.5, 80), moving(1, 2, 0.5, 80)]), PackedInt32Array([1, 2]),
			"equal progress and entry tick: the lower slot")
	check_eq(order([moving(3, 0, 0.0, 0), moving(2, 0, 0.0, 0), moving(1, 0, 0.0, 0),
			moving(0, 0, 0.0, 0)]), PackedInt32Array([0, 1, 2, 3]), "four racers at the start")
	# Finished racers: finish tick, then fraction, then slot; and before every other racer.
	check_eq(order([moving(0, 3, 0.99, 10), finisher(1, 900, 0.5)]), PackedInt32Array([1, 0]),
			"a finished racer ranks before one that has not finished")
	check_eq(order([finisher(0, 901, 0.1), finisher(1, 900, 0.9)]), PackedInt32Array([1, 0]),
			"the earlier finish tick")
	check_eq(order([finisher(0, 900, 0.6), finisher(1, 900, 0.4)]), PackedInt32Array([1, 0]),
			"the same tick: the smaller fraction")
	check_eq(order([finisher(2, 900, 0.5), finisher(1, 900, 0.5)]), PackedInt32Array([1, 2]),
			"the same tick and fraction: the lower slot")
	# The rule is an order: nobody is ahead of itself, and of two racers exactly one is ahead.
	var racers: Array[RacerState] = [moving(0, 2, 0.5, 80), moving(1, 2, 0.5, 80),
			moving(2, 1, 0.7, 40), finisher(3, 900, 0.5)]
	for first: RacerState in racers:
		check(not RaceProgressTracker.is_ahead(first, first), "slot %d against itself"
				% first.slot)
		for second: RacerState in racers:
			if first != second:
				check(RaceProgressTracker.is_ahead(first, second)
						!= RaceProgressTracker.is_ahead(second, first),
						"exactly one of the slots %d and %d is ahead" % [first.slot, second.slot])
	check_eq(order(racers), PackedInt32Array([3, 0, 1, 2]), "the four of them")


func test_two_racers_with_equal_progress_rank_by_entry_tick_and_slot_in_a_race() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = open_setup(rate, PackedInt32Array([1, 2]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		Kit.skip_countdown(simulation)
		# Both run at the same speed from the same line: equal progress in every tick.
		var events: Array[RaceEvent] = []
		while Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED).is_empty():
			events = Kit.step_idle(simulation, 1)
			check_eq(Kit.read_state(simulation).ranking, PackedInt32Array([1, 2]),
					"equal progress and entry tick: slot order, %s" % note)
			if simulation.get_tick() > simulation.get_start_tick() + simulation.get_limit_ticks():
				break
		check_eq(event_slots(events), PackedInt32Array([1, 2]),
				"both pass the checkpoint in one tick, in slot order, %s" % note)
		# As if slot 2 had entered this stage one tick earlier.
		var state: RaceState = Kit.read_state(simulation)
		check_eq(state.racers[0].motion.s, state.racers[1].motion.s, "equal positions, %s" % note)
		state.racers[1].stage_entry_tick -= 1
		check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
		events = []
		while Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED).is_empty():
			events = Kit.step_idle(simulation, 1)
			state = Kit.read_state(simulation)
			if state.racers[0].stage_index == 1:
				check_eq(state.ranking, PackedInt32Array([2, 1]),
						"equal progress: the earlier entry tick ranks first, %s" % note)
			if simulation.get_tick() > simulation.get_start_tick() + simulation.get_limit_ticks():
				break
		# Both enter the next stage in the same tick: the slot decides again.
		check_eq(Kit.read_state(simulation).ranking, PackedInt32Array([1, 2]),
				"the next stage, entered in one tick: slot order, %s" % note)


func test_racers_that_finish_in_one_tick_are_ordered_by_fraction_and_then_slot() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = open_setup(rate, PackedInt32Array([0, 1, 2, 3]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var course: RaceCourse = race_setup.course
		var step: float = step_length(simulation)
		Kit.skip_countdown(simulation)
		Kit.step_idle(simulation, 1)
		# In steps of a tick before the finish gate: slot 0 three quarters, the slots 1 and 3
		# a quarter, slot 2 one and a half.
		var before_gate: PackedFloat64Array = [0.75, 0.25, 1.5, 0.25]
		var state: RaceState = Kit.read_state(simulation)
		for index: int in state.racers.size():
			var racer: RacerState = state.racers[index]
			racer.stage_index = course.stage_count() - 1
			racer.checkpoints_passed = course.checkpoints.size()
			racer.motion.s = course.finish_s - before_gate[index] * step
			racer.motion.forward_speed = simulation.get_params().base_speed
		check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
		var tick: int = simulation.get_tick()
		var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		check_eq(event_types(events), PackedStringArray(["finished", "finished", "finished"]),
				"events of the first finish tick, %s" % note)
		check_eq(event_slots(events), PackedInt32Array([1, 3, 0]),
				"finish order: the smaller fraction, then the lower slot, %s" % note)
		var places: PackedInt32Array = PackedInt32Array()
		for event: RaceEvent in events:
			places.append(event.place_after)
			check_eq(event.tick, tick, "tick of the finish of slot %d" % event.actor_slot)
		check_eq(places, PackedInt32Array([1, 2, 3]), "places of the three, %s" % note)
		state = Kit.read_state(simulation)
		check_eq(state.ranking, PackedInt32Array([1, 3, 0, 2]), "ranking after it, %s" % note)
		check_near(state.racers[0].finish_fraction, 0.75, TOLERANCE, "fraction of slot 0")
		check_near(state.racers[1].finish_fraction, 0.25, TOLERANCE, "fraction of slot 1")
		check_eq(state.racers[3].finish_fraction, state.racers[1].finish_fraction,
				"the slots 1 and 3 have the same fraction, %s" % note)
		check_eq(state.phase, RaceState.Phase.RACING, "one racer is still on the way, %s" % note)
		events = Kit.step_idle(simulation, 1)
		check_eq(event_types(events), PackedStringArray(["finished", "race_ended"]),
				"events of the second finish tick, %s" % note)
		check_eq(events[0].actor_slot, 2, "the last finisher, %s" % note)
		check_eq(events[0].place_after, 4, "its place, %s" % note)
		check_eq(events[1].context_tags, [RaceEvents.TAG_ALL_FINISHED] as Array[StringName],
				"why the race ended, %s" % note)
		state = Kit.read_state(simulation)
		check_eq(state.ranking, PackedInt32Array([1, 3, 0, 2]), "the finish order, %s" % note)
		check_eq(state.racers[2].finish_tick, tick + 1, "finish tick of slot 2, %s" % note)
		check_near(state.racers[2].finish_fraction, 0.5, TOLERANCE, "fraction of slot 2")
		check_eq(state.phase, RaceState.Phase.ENDED, "the race has ended, %s" % note)
		for racer: RacerState in state.racers:
			check(racer.finished and not racer.did_not_finish, "slot %d finished" % racer.slot)


## The set-up of a race on a course without hazards.
func open_setup(rate: int, slots: PackedInt32Array) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots)
	race_setup.course = Kit.load_open_course(OPEN_CHECKPOINTS, OPEN_FINISH)
	return race_setup


## Metres that a racer at the base speed moves in one tick.
func step_length(simulation: RaceSimulation) -> float:
	return simulation.get_params().base_speed * simulation.get_params().tick_seconds


func event_types(events: Array[RaceEvent]) -> PackedStringArray:
	var types: PackedStringArray = PackedStringArray()
	for event: RaceEvent in events:
		types.append(String(event.type))
	return types


func event_slots(events: Array[RaceEvent]) -> PackedInt32Array:
	var slots: PackedInt32Array = PackedInt32Array()
	for event: RaceEvent in events:
		slots.append(event.actor_slot)
	return slots


## A racer on its way: slot, stage, mapped progress and the tick in which it entered the stage.
func moving(slot: int, stage: int, progress: float, entry_tick: int) -> RacerState:
	var racer: RacerState = RacerState.new()
	racer.slot = slot
	racer.stage_index = stage
	racer.stage_progress = progress
	racer.stage_entry_tick = entry_tick
	return racer


func finisher(slot: int, tick: int, fraction: float) -> RacerState:
	var racer: RacerState = RacerState.new()
	racer.slot = slot
	racer.finished = true
	racer.finish_tick = tick
	racer.finish_fraction = fraction
	return racer


func order(racers: Array[RacerState]) -> PackedInt32Array:
	return RaceProgressTracker.rank(racers)
