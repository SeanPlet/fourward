extends "res://tests/harness/suite.gd"
## Snapshot, restore and replay on the routes of the fixture course of tests/race/route_kit.gd
## (task 03-route-graph; docs/TECHNICAL_PLAN.md TD-004, TD-006 and TD-057), at 60 and 120 ticks per
## second and at 12 and 18 m/s: four racers are written on to the routes so that three quarters of
## a second hold a fall on a branch, a drop, a fork taken during a lane change and a merge crossed
## in the air; a snapshot of that window, restored into another race and replayed with the same
## inputs, gives the events of every tick and, at the end of the window, the bytes and the hash of
## the first run again, from the start of the window and from the tick before and the tick after
## every route change and the fall. The replay from the start is compared with the bytes of the
## first run after every tick: equal bytes are equal hashes (`RaceSimulation.state_hash` hashes
## the bytes of `snapshot`, byte by byte in GDScript, which is why the suite does not take the
## hash of every replayed tick). The bytes have version 8 (TD-058: the grind of each racer follows
## its launch; TD-059: the races of this suite have rivals, so the slipstream of each racer
## follows the ranking) and hold the mapped progress; the layouts of versions 5 to 7 and a route
## that the course does not have are refused.
## (tests/flow/test_flow_state.gd refuses the layouts of versions 1 to 6 under every label on a
## course of one route.)

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

const SLOTS: PackedInt32Array = [0, 1, 2, 3]
## Race time of the window that is recorded and replayed.
const WINDOW_SECONDS: float = 0.75
## Slot 0 stands on route 1 this far before its gap.
const BEFORE_GAP_M: float = 1.0
## Steps of a tick at the base speed that the other racers stand before their connector: slot 1
## before the drop of route 2, slot 2 before the fork of route 3, slot 3 before the merge of
## route 1; and the ticks of the window in which slot 2 presses LANE_RIGHT and slot 3 JUMP.
const DROP_LEAD: int = 6
const FORK_LEAD: int = 10
const MERGE_LEAD: int = 14
const LANE_PRESS_AT: int = 2
const JUMP_PRESS_AT: int = 12


func test_a_restored_race_replays_every_tick_on_branches_and_across_route_changes() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = placed_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var ticks: int = roundi(WINDOW_SECONDS / simulation.get_params().tick_seconds)
			# The bytes of the state before each tick of the window and, last, after the window.
			var snapshots: Array[PackedByteArray] = []
			var texts: PackedStringArray = PackedStringArray()
			# The ticks of the window from which the replay starts: its first, and the tick of
			# every route change and of every fall with the tick after it.
			var from_ticks: PackedInt32Array = [0]
			var connectors: PackedInt32Array = [-1, -1, -1, -1]
			var falls: int = 0
			var racer: RacerState = RacerState.new()
			var routes: PackedInt32Array = PackedInt32Array()
			for slot: int in SLOTS:
				simulation.copy_racer_to(slot, racer)
				routes.append(racer.motion.route_id)
			var changing_at_the_fork: bool = false
			for index: int in ticks:
				snapshots.append(simulation.snapshot())
				var events: Array[RaceEvent] = simulation.step(inputs_at(simulation, index))
				texts.append(events_text(events))
				var marked: bool = not Kit.events_of(events, RaceEvents.FELL).is_empty()
				falls += 1 if marked else 0
				for slot: int in SLOTS:
					simulation.copy_racer_to(slot, racer)
					if racer.motion.route_id != routes[slot]:
						connectors[slot] = Routes.connector_between(routes[slot],
								racer.motion.route_id)
						routes[slot] = racer.motion.route_id
						marked = true
						if slot == 2:
							changing_at_the_fork = racer.motion.is_changing_lane()
				if marked:
					for from: int in [index, index + 1]:
						if from < ticks and not from_ticks.has(from):
							from_ticks.append(from)
			snapshots.append(simulation.snapshot())
			var end_hash: int = simulation.state_hash()
			# The window held what it is for.
			check_eq(falls, 1, "falls in the window (slot 0 on route 1), %s" % note)
			check_eq(connectors, PackedInt32Array([-1, Routes.DROP_2, Routes.FORK_3,
					Routes.MERGE_1]), "the connector that each slot took, %s" % note)
			check(changing_at_the_fork, "slot 2 took its fork during a lane change, %s" % note)
			check(from_ticks.size() >= 8, "ticks from which the replay starts: %s, %s"
					% [from_ticks, note])
			# Another race of the same set-up takes each snapshot and goes on from it.
			var fresh: RaceSimulation = Routes.make_race(rate, speed, SLOTS)
			var refused: int = 0
			var wrong_states: int = 0
			var wrong_events: int = 0
			var wrong_ends: int = 0
			var replayed: int = 0
			for from: int in from_ticks:
				refused += 1 if fresh.restore(snapshots[from]) != OK else 0
				wrong_states += 1 if fresh.snapshot() != snapshots[from] else 0
				for index: int in range(from, ticks):
					var events: Array[RaceEvent] = fresh.step(inputs_at(fresh, index))
					wrong_events += 1 if events_text(events) != texts[index] else 0
					# The replay of the whole window is compared after every tick.
					if from == 0 and fresh.snapshot() != snapshots[index + 1]:
						wrong_states += 1
					replayed += 1
				if fresh.snapshot() != snapshots[ticks] or fresh.state_hash() != end_hash:
					wrong_ends += 1
			check_eq(refused, 0, "snapshots of the window that were refused, %s" % note)
			check_eq(wrong_states, 0, "restored or replayed states with other bytes, %s" % note)
			check_eq(wrong_events, 0, "replayed ticks with other events, %s" % note)
			check_eq(wrong_ends, 0, "replays that end in other bytes or another hash, %s" % note)
			check(replayed > ticks, "ticks replayed: %d, %s" % [replayed, note])


func test_a_snapshot_of_racers_on_branches_has_version_8_and_holds_the_mapped_progress() -> void:
	check_eq(RaceSimulation.SNAPSHOT_VERSION, 8, "the version of the layout")
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = placed_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			Kit.step_idle(simulation, 1)
			var bytes: PackedByteArray = simulation.snapshot()
			check_eq(CanonicalReader.new(bytes).read_s32(), 8, "the bytes start with 8, %s" % note)
			var fresh: RaceSimulation = Routes.make_race(rate, speed, SLOTS)
			check_eq(fresh.restore(bytes), OK, "a race of the same set-up takes it, %s" % note)
			check_eq(fresh.snapshot(), bytes, "equal bytes, %s" % note)
			check_eq(fresh.state_hash(), simulation.state_hash(), "equal hashes, %s" % note)
			var state: RaceState = Kit.read_state(simulation)
			var back: RaceState = Kit.read_state(fresh)
			var on_branches: int = 0
			for index: int in state.racers.size():
				var motion: MotionState = back.racers[index].motion
				on_branches += 1 if motion.route_id != 0 else 0
				check_eq(motion.route_id, state.racers[index].motion.route_id,
						"route of slot %d, %s" % [index, note])
				check_eq(motion.s, state.racers[index].motion.s, "position, %s" % note)
				check_eq(back.racers[index].mapped_progress, state.racers[index].mapped_progress,
						"mapped progress of slot %d, %s" % [index, note])
				check_near(back.racers[index].mapped_progress,
						Routes.reference_progress(motion.route_id, motion.s), Routes.TOLERANCE,
						"it is the progress of the tables, %s" % note)
			check_eq(on_branches, 3, "racers on branches, %s" % note)
			# The mapped progress is part of the bytes: another value is another state.
			state.racers[0].mapped_progress += 1.0
			check_eq(Kit.write_state(fresh, state), OK, "a changed mapped progress, %s" % note)
			check_ne(fresh.state_hash(), simulation.state_hash(), "changes the hash, %s" % note)
			check_eq(Kit.read_state(fresh).racers[0].mapped_progress,
					state.racers[0].mapped_progress, "and is read back, %s" % note)


func test_restore_refuses_the_layouts_of_versions_5_to_7_and_an_unknown_route() -> void:
	for rate: int in Kit.RATES:
		var note: String = "%d ticks/s" % rate
		var simulation: RaceSimulation = placed_race(rate, Routes.SPEEDS[0])
		if not check_not_null(simulation, "the race is set up, %s" % note):
			continue
		Kit.step_idle(simulation, 1)
		var hash_before: int = simulation.state_hash()
		var state: RaceState = Kit.read_state(simulation)
		# The writer of this suite gives the bytes of the race when it writes the layout of now.
		check_eq(layout_bytes(state, 8, 8), simulation.snapshot(), "the layout of version 8, %s"
				% note)
		# Version 5 (TD-050): every racer without its mapped progress. Version 6 (TD-057): every
		# racer without its grind. Version 7 (TD-058): a race with rivals without the slipstream
		# of each racer. No conversion exists.
		for layout: int in [5, 6, 7]:
			for label: int in [5, 6, 7, 8]:
				check_eq(simulation.restore(layout_bytes(state, layout, label)), ERR_INVALID_DATA,
						"the layout of version %d labelled %d is refused, %s"
						% [layout, label, note])
		for label: int in [5, 6, 7]:
			check_eq(simulation.restore(layout_bytes(state, 8, label)), ERR_INVALID_DATA,
					"the layout of version 8 labelled %d is refused, %s" % [label, note])
		# A racer on a route that the course does not have.
		for route: int in [Routes.ROUTE_COUNT, -1]:
			var changed: RaceState = Kit.read_state(simulation)
			changed.racers[1].motion.route_id = route
			check_eq(Kit.write_state(simulation, changed), ERR_INVALID_DATA,
					"route %d is refused, %s" % [route, note])
		check_eq(simulation.state_hash(), hash_before, "the state is unchanged, %s" % note)
		# The greybox course has the main route alone.
		var greybox: RaceSimulation = Kit.make_race(Kit.make_setup(rate, PackedInt32Array([0])))
		var single: RaceState = Kit.read_state(greybox)
		check_eq(Kit.write_state(greybox, single), OK, "its own state is taken, %s" % note)
		single.racers[0].motion.route_id = 1
		check_eq(Kit.write_state(greybox, single), ERR_INVALID_DATA,
				"route 1 is refused on a course of one route, %s" % note)


## A race of four on the fixture course with its racers written on to the routes: slot 0 on
## route 1 before its gap, slot 1 at the end of route 2, slot 2 on the main route before the fork
## of route 3, slot 3 at the end of route 1.
func placed_race(rate: int, speed: float) -> RaceSimulation:
	var simulation: RaceSimulation = Routes.make_race(rate, speed, SLOTS)
	if simulation == null:
		return null
	var step: float = speed * simulation.get_params().tick_seconds
	var state: RaceState = Kit.read_state(simulation)
	put(state.racers[0], 1, Routes.GAP_1_S - Routes.GAP_HALF_LENGTH_M - BEFORE_GAP_M, 0, speed)
	put(state.racers[1], 2, Routes.CONNECTOR_FROM_S[Routes.DROP_2]
			- (float(DROP_LEAD) - 0.5) * step, 1, speed)
	put(state.racers[2], 0, Routes.CONNECTOR_FROM_S[Routes.FORK_3]
			- (float(FORK_LEAD) - 0.5) * step, 0, speed)
	put(state.racers[3], 1, Routes.CONNECTOR_FROM_S[Routes.MERGE_1]
			- (float(MERGE_LEAD) - 0.5) * step, 1, speed)
	if Kit.write_state(simulation, state) != OK:
		return null
	return simulation


## A racer on a route, in the stage of its place by the gates of the route.
func put(racer: RacerState, route: int, s: float, lane: int, speed: float) -> void:
	Routes.place(racer, route, s, lane, speed,
			mini(Routes.reference_stage(route, s), Routes.STAGES - 1))


## The inputs of tick `index` of the window: slot 2 changes to the lane on its right before its
## fork, slot 3 jumps before its merge.
func inputs_at(simulation: RaceSimulation, index: int) -> Array[InputFrame]:
	var tick: int = simulation.get_tick()
	var inputs: Array[InputFrame] = [null, null,
		InputFrame.create(tick, InputFrame.LANE_RIGHT if index == LANE_PRESS_AT else 0),
		InputFrame.create(tick, InputFrame.JUMP if index == JUMP_PRESS_AT else 0),
	]
	return inputs


## The events of one tick as text: id, type, actor, place and magnitude of each.
func events_text(events: Array[RaceEvent]) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for event: RaceEvent in events:
		parts.append("%d %s %d %d %s" % [event.event_id, event.type, event.actor_slot,
				event.place_after, event.magnitude])
	return "; ".join(parts)


## The bytes of a snapshot of `state` with the version field `label`, in the layout of version 8
## (a race with rivals: the slipstream of each racer follows the ranking, TD-059), of version 7,
## which has none, of version 6, which also has no grind behind the launch, or of version 5,
## which also has no mapped progress behind the progress inside the stage.
func layout_bytes(state: RaceState, layout: int, label: int) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(label)
	writer.write_s64(state.match_id)
	writer.write_s64(state.race_id)
	writer.write_s64(state.tick)
	writer.write_u8(state.phase)
	writer.write_s64(state.start_tick)
	writer.write_s64(state.next_event_id)
	writer.write_s32(state.racers.size())
	for racer: RacerState in state.racers:
		writer.write_s64(racer.slot)
		racer.motion.write_to(writer)
		writer.write_s64(racer.stage_index)
		writer.write_f64(racer.stage_progress)
		if layout >= 6:
			writer.write_f64(racer.mapped_progress)
		writer.write_s64(racer.stage_entry_tick)
		writer.write_s64(racer.checkpoints_passed)
		writer.write_bool(racer.finished)
		writer.write_s64(racer.finish_tick)
		writer.write_f64(racer.finish_fraction)
		writer.write_bool(racer.did_not_finish)
		racer.flow.write_to(writer)
		racer.skills.write_to(writer)
		racer.launch.write_to(writer)
		if layout >= 7:
			racer.grind.write_to(writer)
	writer.write_s32(state.ranking.size())
	for slot: int in state.ranking:
		writer.write_s64(slot)
	if layout >= 8:
		for racer: RacerState in state.racers:
			racer.draft.write_to(writer)
	return writer.to_bytes()
