extends "res://tests/harness/suite.gd"
## The race events of Phase 01 (docs/TECHNICAL_PLAN.md TD-033; 07 "RaceEvent fields"):
## `race_started`, `checkpoint_passed`, `hit`, `fell`, `recovered`, `finished` and `race_ended`.
## Each is published in its tick, the ids rise by one from `RaceSetup.first_event_id`, and the
## events of one tick come in the order of `RaceEvents.ORDER`, inside a type by racer slot.
##
## A clean race and a minor hit are natural races. The major hit, the fall and the tick that
## holds all seven types start from a state that is written into the race through `restore`
## (`Kit.write_state`), so that the suite does not run half a course to reach them.

const Kit := preload("res://tests/race/race_kit.gd")

const FIRST_ID: int = 300
## Proxies of the greybox course: the low barricade of the first row in the middle lane, the
## gap, and the scheduled blocker, which is the one proxy with a major impact.
const LOW_BARRICADE_ID: int = 12
const GAP_ID: int = 142
const SCHEDULED_BLOCKER_ID: int = 202
## Where the racer of the major hit and the racer of the fall are put: a short way before the
## reach of the scheduled blocker, and at the recovery anchor before the gap.
const BEFORE_BLOCKER_S: float = 395.0
const BEFORE_GAP_S: float = 291.0
const GAP_ANCHOR_S: float = 290.0
const GAP_NEAR_EDGE_S: float = 297.5
## How long each of the three scenarios is stepped.
const MINOR_SECONDS: float = 5.0
const MAJOR_SECONDS: float = 3.5
const FALL_SECONDS: float = 3.0
## The built course of the tick that holds every type: a checkpoint, a low barricade in lane 1,
## a gap in lane 2 with its anchor, and the finish gate.
const BUILT_CHECKPOINT_S: float = 40.0
const BUILT_BARRICADE_S: float = 60.0
const BUILT_GAP_S: float = 70.0
const BUILT_ANCHOR_S: float = 64.0
const BUILT_FINISH_S: float = 100.0
const BUILT_BARRICADE_ID: int = 11
const BUILT_GAP_ID: int = 22
const TOLERANCE: float = 0.000000001


## Two clean races over the whole course, one at each rate.
func get_timeout_msec() -> int:
	return 30000


func test_the_catalogue_holds_the_twenty_eight_types_in_the_order_of_a_tick() -> void:
	# The seven of Phase 01, then the eight that task 02-flow-meter-boost appended (TD-047), the
	# one of task 02-perfect-dodge-slide (TD-048), the five of task 02-powerstep-chain (TD-049),
	# the two of task 02-trick-landing (TD-050), the three of task 03-rail-grinding (TD-058) and
	# the two of task 03-slipstream (TD-059): appended, so that no earlier type changes its place.
	var expected: PackedStringArray = [
		"race_started", "checkpoint_passed", "hit", "fell", "recovered", "finished", "race_ended",
		"flow_granted", "combo_changed", "combo_expired", "boost_started", "boost_ended",
		"overdrive_started", "overdrive_ended", "flow_lost", "perfect_action", "skid_started",
		"powerstep_qualified", "powerstep_cashout", "chain_expired", "mini_turbo_ended",
		"skill_missed", "landing_penalty", "transfer_started", "grind_ended", "grind_started",
		"draft_started", "draft_ended",
	]
	var order: PackedStringArray = PackedStringArray()
	for type: StringName in RaceEvents.ORDER:
		order.append(String(type))
	check_eq(order, expected, "the types of Phase 01, 02 and 03 in the order of one tick")
	check_eq(order.size(), 28, "twenty-eight types")
	# The FLOW types follow the order of `FlowChange.Kind`, which the race maps them by.
	check_eq(RaceEvents.FLOW_TYPES.size(), FlowChange.Kind.size(), "a type per FLOW change")
	for kind: int in FlowChange.Kind.values():
		check_eq(RaceEvents.order_of(RaceEvents.FLOW_TYPES[kind]), 7 + kind,
				"place of the type of the FLOW change %d" % kind)
	for index: int in expected.size():
		check_eq(RaceEvents.order_of(StringName(expected[index])), index, "place of %s"
				% expected[index])
	check_eq(RaceEvents.order_of(&"overtake"), -1, "a type that the catalogue does not hold")
	check_eq(RaceEvents.order_of(&""), -1, "no type")
	var tags: Array[StringName] = [RaceEvents.TAG_MINOR, RaceEvents.TAG_MAJOR, RaceEvents.TAG_FALL,
			RaceEvents.TAG_ALL_FINISHED, RaceEvents.TAG_TIME_LIMIT]
	for index: int in tags.size():
		check(tags[index] != &"" and tags.find(tags[index]) == index, "the tag %s stands once"
				% tags[index])
	# The checks of this suite find an order that is wrong.
	var race_setup: RaceSetup = Kit.make_setup(Kit.RATES[0], PackedInt32Array([0, 1]))
	var swapped: Array[RaceEvent] = [
		built_event(race_setup, 1, 10, RaceEvents.HIT, 1),
		built_event(race_setup, 2, 10, RaceEvents.CHECKPOINT_PASSED, 0),
	]
	check_eq(sequence_problems(swapped, race_setup).size(), 1, "a type out of its order is found")
	var by_slot: Array[RaceEvent] = [
		built_event(race_setup, 1, 10, RaceEvents.HIT, 1),
		built_event(race_setup, 3, 10, RaceEvents.HIT, 0),
	]
	check_eq(sequence_problems(by_slot, race_setup).size(), 2, "a wrong id and a wrong slot order")
	var back: Array[RaceEvent] = [
		built_event(race_setup, 1, 10, RaceEvents.HIT, 1),
		built_event(race_setup, 2, 9, RaceEvents.HIT, 1),
	]
	check_eq(sequence_problems(back, race_setup).size(), 1, "a tick that goes back is found")


func test_a_clean_race_publishes_its_start_its_checkpoints_its_finish_and_its_end() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var recording: RaceInputScript = Kit.load_recording(Kit.CLEAN_SCRIPTS[0])
		var race_setup: RaceSetup = Kit.setup_for(recording, rate)
		race_setup.first_event_id = FIRST_ID
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var course: RaceCourse = race_setup.course
		var start_tick: int = simulation.get_start_tick()
		var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
				start_tick)
		var inputs: Array[InputFrame] = []
		var all_events: Array[RaceEvent] = []
		var view: RaceState = RaceState.new()
		# The motion of the racer after each tick (task 03-test-time-budget: `copy_racer_to`, a
		# fraction of `copy_state_to`; the whole state is copied once, after the race).
		var moved: RacerState = RacerState.new()
		var s_before: float = 0.0
		var wrong_ticks: PackedStringArray = PackedStringArray()
		var last_tick: int = start_tick + simulation.get_limit_ticks()
		while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
			var tick: int = simulation.get_tick()
			player.write_frame(tick, inputs)
			var events: Array[RaceEvent] = simulation.step(inputs)
			simulation.copy_racer_to(recording.slot, moved)
			var s_after: float = moved.motion.s
			for event: RaceEvent in events:
				# A gate event belongs to the tick whose movement crossed the gate.
				var gate: float = -1.0
				if event.type == RaceEvents.CHECKPOINT_PASSED:
					gate = course.checkpoints[roundi(event.magnitude) - 1]
				elif event.type == RaceEvents.FINISHED:
					gate = course.finish_s
				var crossed: bool = s_before < gate and s_after >= gate
				if event.tick != tick or (gate >= 0.0 and not crossed):
					wrong_ticks.append("%s in tick %d" % [event.type, tick])
			s_before = s_after
			all_events.append_array(events)
		simulation.copy_state_to(view)
		check_eq(event_types(all_events), PackedStringArray(["race_started", "checkpoint_passed",
				"checkpoint_passed", "checkpoint_passed", "finished", "race_ended"]),
				"the events of a clean race, %s" % note)
		check_eq(wrong_ticks, PackedStringArray(), "events outside their tick, %s" % note)
		check_eq(sequence_problems(all_events, race_setup), PackedStringArray(),
				"ids and order of the events, %s" % note)
		if all_events.size() != 6:
			continue
		var racer: RacerState = view.racers[0]
		check_eq(all_events[0].event_id, FIRST_ID, "the id of the first event, %s" % note)
		check_eq(all_events[0].tick, start_tick, "race_started in the first racing tick, %s" % note)
		check_eq(all_events[0].actor_slot, -1, "race_started has no actor, %s" % note)
		for number: int in range(1, 4):
			var passed: RaceEvent = all_events[number]
			check_eq(passed.magnitude, float(number), "number of checkpoint %d, %s"
					% [number, note])
			check_eq(passed.actor_slot, recording.slot, "its actor, %s" % note)
			check_eq(passed.place_after, 1, "its place, %s" % note)
			check(passed.tick > all_events[number - 1].tick, "it comes later than the event before")
		var finish: RaceEvent = all_events[4]
		check_eq(finish.tick, racer.finish_tick, "finished in the finish tick, %s" % note)
		check_eq(finish.actor_slot, recording.slot, "actor of the finish, %s" % note)
		check_eq(finish.place_after, 1, "place of the finish, %s" % note)
		check_near(finish.magnitude, (float(racer.finish_tick - start_tick)
				+ racer.finish_fraction) * race_setup.config.tick_seconds(), TOLERANCE,
				"race time of the finish in seconds, %s" % note)
		var ended: RaceEvent = all_events[5]
		check_eq(ended.tick, finish.tick, "race_ended in the tick of the last finish, %s" % note)
		check_eq(ended.actor_slot, -1, "race_ended has no actor, %s" % note)
		check_eq(ended.context_tags, [RaceEvents.TAG_ALL_FINISHED] as Array[StringName],
				"why the race ended, %s" % note)
		check_eq(view.next_event_id, FIRST_ID + all_events.size(), "the id of the next event")
		check_eq(Kit.step_idle(simulation, 2).size(), 0, "no event after the end, %s" % note)


func test_a_minor_hit_publishes_hit_and_then_recovered() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		# Slot 0 starts in the middle lane and runs into the low barricade of the first row.
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var params: MovementParams = simulation.get_params()
		var motions: Dictionary[int, MotionState] = {}
		Kit.skip_countdown(simulation)
		var events: Array[RaceEvent] = idle_events(simulation,
				race_setup.config.seconds_to_ticks(MINOR_SECONDS), motions)
		check_eq(event_types(events), PackedStringArray(["race_started", "hit", "recovered"]),
				"events of the first seconds without input, %s" % note)
		check_eq(sequence_problems(events, race_setup), PackedStringArray(),
				"ids and order of the events, %s" % note)
		check_harm(events, motions, RaceEvents.HIT, LOW_BARRICADE_ID,
				[RaceEvents.TAG_MINOR, CollisionProxy.TAG_LOW] as Array[StringName],
				MotionState.Recovery.MINOR, params.minor_recovery_ticks, params, note)
		# A minor hit does not stop the racer: it has passed the barricade.
		var racer: RacerState = Kit.read_state(simulation).racers[0]
		check(racer.motion.s > race_setup.course.row_s[0] + 1.0,
				"the racer ran on to %s m, %s" % [racer.motion.s, note])


func test_a_major_hit_publishes_hit_and_then_recovered() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var params: MovementParams = simulation.get_params()
		# In the lane of the scheduled blocker, which comes towards the racer.
		place_runner(simulation, race_setup.course, BEFORE_BLOCKER_S)
		var motions: Dictionary[int, MotionState] = {}
		var events: Array[RaceEvent] = idle_events(simulation,
				race_setup.config.seconds_to_ticks(MAJOR_SECONDS), motions)
		check_eq(event_types(events), PackedStringArray(["race_started", "hit", "recovered"]),
				"events of the seconds before and after the crash, %s" % note)
		check_eq(sequence_problems(events, race_setup), PackedStringArray(),
				"ids and order of the events, %s" % note)
		check_harm(events, motions, RaceEvents.HIT, SCHEDULED_BLOCKER_ID,
				[RaceEvents.TAG_MAJOR, CollisionProxy.TAG_BLOCKS] as Array[StringName],
				MotionState.Recovery.MAJOR, params.major_recovery_ticks, params, note)
		var hits: Array[RaceEvent] = Kit.events_of(events, RaceEvents.HIT)
		if hits.size() == 1:
			var crashed: MotionState = motions[hits[0].event_id]
			check_eq(crashed.mode, MotionState.Mode.RECOVERING, "the racer waits, %s" % note)
			check_eq(crashed.forward_speed, 0.0, "at rest, %s" % note)
			check(crashed.s > BEFORE_BLOCKER_S and crashed.s < race_setup.course.gate_s(2),
					"it stopped at %s m, before the next checkpoint, %s" % [crashed.s, note])


func test_a_fall_publishes_fell_and_then_recovered_and_respects_the_stage() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0]))
		var course: RaceCourse = race_setup.course
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var params: MovementParams = simulation.get_params()
		# In the lane of the gap, in the stage that the gap lies in, and without a jump.
		place_runner(simulation, course, BEFORE_GAP_S)
		var motions: Dictionary[int, MotionState] = {}
		var events: Array[RaceEvent] = idle_events(simulation,
				race_setup.config.seconds_to_ticks(FALL_SECONDS), motions)
		check_eq(event_types(events), PackedStringArray(["race_started", "fell", "recovered"]),
				"events of the seconds before and after the fall, %s" % note)
		check_eq(sequence_problems(events, race_setup), PackedStringArray(),
				"ids and order of the events, %s" % note)
		check_harm(events, motions, RaceEvents.FELL, GAP_ID, [] as Array[StringName],
				MotionState.Recovery.FALL, params.fall_recovery_ticks, params, note)
		var falls: Array[RaceEvent] = Kit.events_of(events, RaceEvents.FELL)
		if falls.size() == 1:
			# The racer is put at the anchor behind the gap: behind where it lost the ground and
			# before the gate of its stage.
			var fallen: MotionState = motions[falls[0].event_id]
			check_eq(fallen.s, GAP_ANCHOR_S, "the place after the fall, %s" % note)
			check_eq(fallen.mode, MotionState.Mode.RECOVERING, "the racer waits there, %s" % note)
			check(fallen.s <= fallen.ground_lost_s and fallen.ground_lost_s <= GAP_NEAR_EDGE_S,
					"not ahead of %s m, where it lost the ground, %s"
					% [fallen.ground_lost_s, note])
			check(fallen.s < course.gate_s(1), "not beyond the next checkpoint, %s" % note)
		var racer: RacerState = Kit.read_state(simulation).racers[0]
		check_eq(racer.stage_index, 1, "the stage of the racer stays, %s" % note)
		check(racer.motion.s > GAP_ANCHOR_S, "it runs on from the anchor, %s" % note)
		# A racer that stands beyond the gate of its stage, which no step leads to, is not
		# put at an anchor beyond that gate: the anchors at 195 m and 290 m are not its own.
		var second: RaceSimulation = Kit.make_race(race_setup)
		place_runner(second, course, BEFORE_GAP_S, 0)
		var second_motions: Dictionary[int, MotionState] = {}
		var second_events: Array[RaceEvent] = idle_events(second,
				race_setup.config.seconds_to_ticks(FALL_SECONDS), second_motions)
		var second_falls: Array[RaceEvent] = Kit.events_of(second_events, RaceEvents.FELL)
		check_eq(second_falls.size(), 1, "falls of the racer of stage 0, %s" % note)
		if second_falls.size() == 1:
			var placed: MotionState = second_motions[second_falls[0].event_id]
			check(placed.s > GAP_ANCHOR_S and placed.s <= GAP_NEAR_EDGE_S,
					"it is put where it lost the ground, at %s m, %s" % [placed.s, note])
			check_eq(placed.s, placed.ground_lost_s, "exactly there, %s" % note)


func test_one_tick_publishes_all_seven_types_in_their_order() -> void:
	for rate: int in Kit.RATES:
		var note: String = "at %d ticks per second" % rate
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]))
		race_setup.first_event_id = FIRST_ID
		var course: RaceCourse = Kit.load_open_course(PackedFloat64Array([BUILT_CHECKPOINT_S]),
				BUILT_FINISH_S)
		course.start_lanes = PackedInt32Array([0, 1, 2, 3])
		course.row_s = PackedFloat64Array([BUILT_BARRICADE_S, BUILT_GAP_S])
		course.row_cells = PackedStringArray([".L...", "..G.."])
		course.anchors = [RecoveryAnchor.create(0, BUILT_ANCHOR_S, 2)]
		# The hard limit is one tick: the first racing tick is also the last.
		course.time_limit_seconds = race_setup.config.tick_seconds()
		race_setup.course = course
		check_eq(course.problems(), PackedStringArray(), "problems of the built course, %s" % note)
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		var params: MovementParams = simulation.get_params()
		check_eq(simulation.get_limit_ticks(), 1, "ticks of the limit, %s" % note)
		Kit.skip_countdown(simulation)
		var state: RaceState = Kit.read_state(simulation)
		var step: float = params.base_speed * params.tick_seconds
		for racer: RacerState in state.racers:
			racer.motion.forward_speed = params.base_speed
		# Slot 0: a quarter of a step before the checkpoint, in the last tick of a minor recovery.
		var slot_0: MotionState = state.racers[0].motion
		slot_0.s = BUILT_CHECKPOINT_S - 0.25 * step
		slot_0.recovery = MotionState.Recovery.MINOR
		slot_0.recovery_ticks_left = 1
		slot_0.spent_proxy_id = BUILT_BARRICADE_ID
		# Slot 1: its front half a step before the low barricade of its lane.
		var barricade_face: float = BUILT_BARRICADE_S - 0.2
		state.racers[1].motion.s = barricade_face - 0.5 * params.racer_length - 0.5 * step
		# Slot 2: over the gap of its lane, down at the surface, with no coyote time left.
		var slot_2: RacerState = state.racers[2]
		slot_2.stage_index = 1
		slot_2.checkpoints_passed = 1
		slot_2.motion.s = BUILT_GAP_S
		slot_2.motion.mode = MotionState.Mode.AIRBORNE
		# Slot 3: half a step before the finish gate, in the last stage.
		var slot_3: RacerState = state.racers[3]
		slot_3.stage_index = 1
		slot_3.checkpoints_passed = 1
		slot_3.motion.s = BUILT_FINISH_S - 0.5 * step
		check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
		var tick: int = simulation.get_tick()
		check_eq(tick, simulation.get_start_tick(), "the tick is the first racing tick, %s" % note)
		var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		check_eq(event_types(events), PackedStringArray(["race_started", "checkpoint_passed",
				"hit", "fell", "recovered", "finished", "race_ended"]),
				"the events of the tick: every type once, in the order of the catalogue, %s" % note)
		check_eq(event_slots(events), PackedInt32Array([-1, 0, 1, 2, 0, 3, -1]),
				"their actors, %s" % note)
		check_eq(sequence_problems(events, race_setup), PackedStringArray(),
				"ids and order of the events, %s" % note)
		if events.size() != 7:
			continue
		for index: int in events.size():
			check_eq(events[index].tick, tick, "tick of event %d, %s" % [index, note])
			check_eq(events[index].event_id, FIRST_ID + index, "id of event %d, %s" % [index, note])
		check_eq(events[1].magnitude, 1.0, "the number of the checkpoint, %s" % note)
		check_eq(events[2].magnitude, float(BUILT_BARRICADE_ID), "the proxy of the hit, %s" % note)
		check_eq(events[2].context_tags, [RaceEvents.TAG_MINOR, CollisionProxy.TAG_LOW]
				as Array[StringName], "tags of the hit, %s" % note)
		check_eq(events[3].magnitude, float(BUILT_GAP_ID), "the gap of the fall, %s" % note)
		check_eq(events[4].magnitude, float(BUILT_BARRICADE_ID),
				"the proxy that caused the recovery, %s" % note)
		check_eq(events[4].context_tags, [RaceEvents.TAG_MINOR] as Array[StringName],
				"the recovery that ended, %s" % note)
		check_near(events[5].magnitude, 0.5 * params.tick_seconds, TOLERANCE,
				"race time of the finish: half a tick, %s" % note)
		check_eq(events[6].context_tags, [RaceEvents.TAG_TIME_LIMIT] as Array[StringName],
				"why the race ended, %s" % note)
		# The places are the ones after the tick: the finisher, then the racers of the last
		# stage by their progress (the fallen one stands at its anchor), then the one of stage 0.
		state = Kit.read_state(simulation)
		check_eq(state.ranking, PackedInt32Array([3, 2, 0, 1]), "ranking after the tick, %s" % note)
		check_eq(state.ranking, Kit.expected_ranking(state, course), "it is the order by progress")
		check_eq(events[1].place_after, 3, "place of slot 0 after its checkpoint, %s" % note)
		check_eq(events[5].place_after, 1, "place of the finisher, %s" % note)
		check_eq(state.racers[2].motion.s, BUILT_ANCHOR_S, "slot 2 stands at its anchor, %s" % note)
		check_eq(state.phase, RaceState.Phase.ENDED, "the race has ended, %s" % note)
		check_eq(state.next_event_id, FIRST_ID + 7, "the id of the next event, %s" % note)
		check(state.racers[3].finished and not state.racers[3].did_not_finish,
				"slot 3 has finished, %s" % note)
		for index: int in 3:
			check(state.racers[index].did_not_finish, "slot %d has not, %s" % [index, note])


## Puts the racer of slot 0 at `s` in its lane at the base speed, in the stage that `s` lies in
## (or in `stage`), while the race stands before its first racing tick.
func place_runner(simulation: RaceSimulation, course: RaceCourse, s: float,
		stage: int = -1) -> void:
	Kit.skip_countdown(simulation)
	var state: RaceState = Kit.read_state(simulation)
	var racer: RacerState = state.racers[0]
	var own_stage: int = 0
	while own_stage < course.checkpoints.size() and course.checkpoints[own_stage] <= s:
		own_stage += 1
	racer.stage_index = own_stage if stage < 0 else stage
	racer.checkpoints_passed = racer.stage_index
	racer.motion.s = s
	racer.motion.forward_speed = simulation.get_params().base_speed
	check_eq(Kit.write_state(simulation, state), OK,
			"the state with the racer at %s m is taken" % s)


## Steps a race without input. Returns its events; `motions` gets, by event id, the motion of
## the actor after the tick of the event.
func idle_events(simulation: RaceSimulation, ticks: int,
		motions: Dictionary[int, MotionState]) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	for index: int in ticks:
		var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
		if events.is_empty():
			continue
		var state: RaceState = Kit.read_state(simulation)
		for event: RaceEvent in events:
			if event.actor_slot >= 0:
				motions[event.event_id] = state.racer_of_slot(event.actor_slot).motion
		all_events.append_array(events)
	return all_events


## One hit or fall and the end of its recovery: the event of the harm in the tick in which the
## recovery starts, `recovered` exactly the ticks of that recovery later, both with the proxy.
func check_harm(events: Array[RaceEvent], motions: Dictionary[int, MotionState],
		harm_type: StringName, proxy_id: int, harm_tags: Array[StringName],
		recovery: MotionState.Recovery, recovery_ticks: int, params: MovementParams,
		note: String) -> void:
	var harms: Array[RaceEvent] = Kit.events_of(events, harm_type)
	var endings: Array[RaceEvent] = Kit.events_of(events, RaceEvents.RECOVERED)
	var all_harms: int = (Kit.events_of(events, RaceEvents.HIT).size()
			+ Kit.events_of(events, RaceEvents.FELL).size())
	check_eq(harms.size(), 1, "events of the type %s, %s" % [harm_type, note])
	check_eq(all_harms, 1, "hits and falls together: no proxy acts twice, %s" % note)
	check_eq(endings.size(), 1, "recoveries that ended, %s" % note)
	if harms.size() != 1 or endings.size() != 1:
		return
	var harm: RaceEvent = harms[0]
	var ending: RaceEvent = endings[0]
	check_eq(harm.actor_slot, 0, "actor of %s, %s" % [harm_type, note])
	check_eq(harm.magnitude, float(proxy_id), "the proxy of %s, %s" % [harm_type, note])
	check_eq(harm.context_tags, harm_tags, "tags of %s, %s" % [harm_type, note])
	# The event stands in the tick in which the recovery starts: it has all its ticks left.
	var started: MotionState = motions[harm.event_id]
	check_eq(started.recovery, recovery, "the recovery after the tick of %s, %s"
			% [harm_type, note])
	check_eq(started.recovery_ticks_left, recovery_ticks, "its ticks, all still to come, %s" % note)
	check_eq(started.spent_proxy_id, proxy_id, "the proxy that is spent, %s" % note)
	check_eq(ending.tick - harm.tick, recovery_ticks,
			"ticks from %s to recovered, %s" % [harm_type, note])
	check_eq(ending.actor_slot, 0, "actor of recovered, %s" % note)
	check_eq(ending.magnitude, float(proxy_id), "the proxy of recovered, %s" % note)
	var recovery_tag: StringName = RaceEvents.TAG_MINOR
	if recovery == MotionState.Recovery.MAJOR:
		recovery_tag = RaceEvents.TAG_MAJOR
	elif recovery == MotionState.Recovery.FALL:
		recovery_tag = RaceEvents.TAG_FALL
	check_eq(ending.context_tags, [recovery_tag] as Array[StringName],
			"the tag of recovered, %s" % note)
	var ended: MotionState = motions[ending.event_id]
	check_eq(ended.recovery, MotionState.Recovery.NONE, "no recovery after recovered, %s" % note)
	check_eq(ended.recovery_ticks_left, 0, "no tick of it left, %s" % note)
	check_eq(ended.protection_ticks_left, params.protection_ticks,
			"the protection starts with recovered, %s" % note)


## What is wrong with the ids and the order of the events of a race; empty if nothing is. Ids
## rise by one from the first id of the set-up; ticks never go back; inside a tick the types
## follow `RaceEvents.ORDER`, and inside a type the racer slots rise (`finished` follows the
## finish order instead).
func sequence_problems(events: Array[RaceEvent], race_setup: RaceSetup) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in events.size():
		var event: RaceEvent = events[index]
		if event.event_id != race_setup.first_event_id + index:
			found.append("event %d has the id %d" % [index, event.event_id])
		if event.match_id != race_setup.match_id or event.race_id != race_setup.race_id:
			found.append("event %d belongs to another match or race" % index)
		if RaceEvents.order_of(event.type) < 0:
			found.append("event %d has the unknown type '%s'" % [index, event.type])
		if (event.validity != RaceEvent.Validity.CONFIRMED
				or event.visibility != RaceEvent.Visibility.ALL):
			found.append("event %d is not a confirmed event for everyone" % index)
		if index == 0:
			continue
		var previous: RaceEvent = events[index - 1]
		if event.tick < previous.tick:
			found.append("event %d goes back to tick %d" % [index, event.tick])
		elif event.tick == previous.tick:
			var order: int = RaceEvents.order_of(event.type)
			var order_before: int = RaceEvents.order_of(previous.type)
			if order < order_before:
				found.append("event %d: %s after %s in one tick" % [index, event.type,
						previous.type])
			elif (order == order_before and event.type != RaceEvents.FINISHED
					and event.actor_slot <= previous.actor_slot):
				found.append("event %d: slot %d after slot %d in one type" % [index,
						event.actor_slot, previous.actor_slot])
	return found


func built_event(race_setup: RaceSetup, event_id: int, tick: int, type: StringName,
		slot: int) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = event_id
	event.match_id = race_setup.match_id
	event.race_id = race_setup.race_id
	event.tick = tick
	event.type = type
	event.actor_slot = slot
	return event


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
