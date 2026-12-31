extends "res://tests/harness/suite.gd"
## How the movement takes a racer across the connectors of the fixture course of
## tests/race/route_kit.gd (task 03-route-graph; docs/plans/PHASE_03.md section 4.5;
## docs/TECHNICAL_PLAN.md TD-057), at 60 and 120 ticks per second and at 12 and 18 m/s: a fork by
## the lane of the racer, a merge with its lane map, a drop with the height of its step and the
## landing on the route below, lane changes that stop at the edges of the route of the racer, and a
## minor hit, a major hit and a fall with their recoveries on a branch.
##
## A racer is written where a test needs it through `restore` (`put`): half a step of the base
## speed before a connector, so that the next tick crosses it.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

const ONE: PackedInt32Array = [0]
## A press at the edge of a route: the route, the lane, and the press that leads off the route.
const EDGE_ROUTES: PackedInt32Array = [0, 0, 1, 1, 2, 2, 3, 3]
const EDGE_LANES: PackedInt32Array = [0, 4, 0, 1, 0, 2, 0, 1]
const EDGE_BITS: PackedInt32Array = [
	InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT,
	InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT, InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT,
]
## World positions are single precision: a numerical tolerance in metres.
const WORLD_TOLERANCE: float = 0.0001
## Race seconds after which the two racers of the recovery test have long left route 1.
const RECOVERY_SECONDS: int = 14


func test_a_fork_takes_each_lane_of_its_range_and_leaves_the_others_on_their_route() -> void:
	var course: RaceCourse = Routes.build()
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up"):
				continue
			var step: float = step_length(simulation)
			for fork: int in [Routes.FORK_1, Routes.FORK_2, Routes.FORK_3]:
				for lane: int in Routes.LANES[0]:
					cross_fork(simulation, course, fork, lane, step,
							"lane %d at connector %d, %d ticks/s, %s m/s"
							% [lane, fork, rate, speed])


func test_a_racer_that_changes_lane_at_a_fork_goes_where_its_change_leads() -> void:
	var course: RaceCourse = Routes.build()
	var point: float = Routes.CONNECTOR_FROM_S[Routes.FORK_1]
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var change_ticks: int = simulation.get_params().lane_change_ticks
			var step: float = step_length(simulation)
			# Into the range: from lane 2 to lane 3, pressed in the tick that crosses the fork.
			put(simulation, 0, point - 0.5 * step, 2)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			var motion: MotionState = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 1, "a change into lane 3 leads on to route 1, %s" % note)
			check_eq(motion.lane_to, 0, "it leads to lane 0 of route 1, %s" % note)
			check_eq(motion.lane_from, -1, "from a lane that route 1 does not have, %s" % note)
			for done: int in range(1, change_ticks + 1):
				# The change goes on where it was: the place in the world of a change on route 0.
				var across: float = Routes.LANE_WIDTH * float(done) / float(change_ticks)
				var world: Vector3 = course.to_world(1, motion.s, motion.lateral, 0.0)
				check_near(world.x, Routes.lane_center(0, 2) + across, WORLD_TOLERANCE,
						"world x after %d ticks of the change, %s" % [done, note])
				if done < change_ticks:
					Kit.step_idle(simulation, 1)
					motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 1, "still on route 1, %s" % note)
			check_eq(motion.lane_from, 0, "the change ends in lane 0, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(1, 0), "on its centre, %s" % note)
			# Out of the range: from lane 3 to lane 2.
			put(simulation, 0, point - 0.5 * step, 3)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_LEFT)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 0, "a change out of lane 3 stays on route 0, %s" % note)
			check_eq(motion.lane_to, 2, "it leads to lane 2, %s" % note)
			Kit.step_idle(simulation, change_ticks - 1)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 0, "on route 0 after the change, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(0, 2), "in lane 2, %s" % note)


func test_a_merge_puts_every_lane_of_a_branch_on_the_lane_of_its_map() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up"):
				continue
			var step: float = step_length(simulation)
			for merge: int in [Routes.MERGE_1, Routes.MERGE_3]:
				var branch: int = Routes.CONNECTOR_FROM_ROUTE[merge]
				var from_s: float = Routes.CONNECTOR_FROM_S[merge] - 0.5 * step
				for lane: int in Routes.LANES[branch]:
					var note: String = ("lane %d at connector %d, %d ticks/s, %s m/s"
							% [lane, merge, rate, speed])
					var stage: int = put(simulation, branch, from_s, lane)
					var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
					var racer: RacerState = Routes.racer_of(simulation, 0)
					var motion: MotionState = racer.motion
					var expected_lane: int = lane + Routes.CONNECTOR_TARGET_LANE[merge]
					check_eq(events.size(), 0, "no event, %s" % note)
					check_eq(motion.route_id, 0, "on the main route, %s" % note)
					check_near(motion.s, Routes.CONNECTOR_TO_S[merge] + 0.5 * step,
							Routes.TOLERANCE, "position, %s" % note)
					check_eq(motion.lane_from, expected_lane, "lane, %s" % note)
					check_eq(motion.lane_to, expected_lane, "lane that it moves to, %s" % note)
					check_near(motion.lateral, Routes.lane_center(0, expected_lane),
							Routes.TOLERANCE, "on the centre of its lane, %s" % note)
					check_eq(motion.mode, MotionState.Mode.GROUNDED, "on the ground, %s" % note)
					check_eq(motion.height, 0.0, "height, %s" % note)
					check_eq(racer.stage_index, stage, "the stage stays, %s" % note)
					check(not racer.finished, "not finished, %s" % note)
					# Half the step at the progress of the branch, half at the one of route 0.
					var gained: float = (Routes.reference_slope(branch, from_s) + 1.0) * 0.5 * step
					check_near(racer.mapped_progress - Routes.reference_progress(branch, from_s),
							gained, Routes.TOLERANCE, "progress of the tick, %s" % note)


func test_a_drop_lifts_the_racer_by_the_height_of_the_step_and_it_lands_below() -> void:
	var end_s: float = Routes.CONNECTOR_FROM_S[Routes.DROP_2]
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up"):
				continue
			var params: MovementParams = simulation.get_params()
			var step: float = step_length(simulation)
			# The ticks of a fall from rest through the height of the step: g t^2 / 2.
			var air_ticks: int = 1
			while fallen(params, air_ticks) < Routes.DROP_HEIGHT_M - Routes.TOLERANCE:
				air_ticks += 1
			for lane: int in Routes.LANES[2]:
				var note: String = "lane %d, %d ticks/s, %s m/s" % [lane, rate, speed]
				var stage: int = put(simulation, 2, end_s - 0.5 * step, lane)
				var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
				var racer: RacerState = Routes.racer_of(simulation, 0)
				var motion: MotionState = racer.motion
				check_eq(motion.route_id, 0, "on the main route, %s" % note)
				check_near(motion.s, Routes.CONNECTOR_TO_S[Routes.DROP_2] + 0.5 * step,
						Routes.TOLERANCE, "position, %s" % note)
				check_eq(motion.lane_to, lane, "lane, %s" % note)
				check_near(motion.lateral, Routes.lane_center(0, lane), Routes.TOLERANCE,
						"on the centre of its lane, %s" % note)
				check_near(motion.height, Routes.DROP_HEIGHT_M, Routes.TOLERANCE,
						"height above the main route, %s" % note)
				check_eq(motion.mode, MotionState.Mode.AIRBORNE, "in the air, %s" % note)
				check_eq(motion.vertical_speed, 0.0, "it starts to fall from rest, %s" % note)
				check_eq(racer.stage_index, stage, "the stage stays, %s" % note)
				var off_the_curve: int = 0
				for tick: int in range(1, air_ticks + 1):
					events.append_array(Kit.step_idle(simulation, 1))
					motion = Routes.racer_of(simulation, 0).motion
					if tick < air_ticks and (motion.mode != MotionState.Mode.AIRBORNE
							or absf(motion.height - (Routes.DROP_HEIGHT_M - fallen(params, tick)))
							> Routes.TOLERANCE):
						off_the_curve += 1
				check_eq(off_the_curve, 0, "ticks of the fall off its parabola, %s" % note)
				check_eq(motion.mode, MotionState.Mode.GROUNDED,
						"it has landed after %d ticks, %s" % [air_ticks, note])
				check_eq(motion.height, 0.0, "on the surface, %s" % note)
				check_eq(motion.route_id, 0, "of the main route, %s" % note)
				check_near(motion.s, Routes.CONNECTOR_TO_S[Routes.DROP_2]
						+ (0.5 + float(air_ticks)) * step, 0.000001, "it ran on, %s" % note)
				check_eq(events.size(), 0, "no hit and no fall, %s" % note)


func test_a_racer_in_the_air_at_a_drop_keeps_its_flight_and_gains_the_height() -> void:
	var end_s: float = Routes.CONNECTOR_FROM_S[Routes.DROP_2]
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# A jump two ticks before the tick that crosses the end of route 2.
			put(simulation, 2, end_s - 2.5 * step_length(simulation), 1)
			Routes.step_pressed(simulation, 0, InputFrame.JUMP)
			Kit.step_idle(simulation, 1)
			var before: MotionState = Routes.racer_of(simulation, 0).motion
			check_eq(before.route_id, 2, "still on route 2, %s" % note)
			check(before.mode == MotionState.Mode.AIRBORNE and before.height > 0.0,
					"in the air at %s m, %s" % [before.height, note])
			var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
			var after: MotionState = Routes.racer_of(simulation, 0).motion
			check_eq(after.route_id, 0, "on the main route, %s" % note)
			check_near(after.height, before.height + before.vertical_speed * params.tick_seconds
					- params.gravity_height_step + Routes.DROP_HEIGHT_M, Routes.TOLERANCE,
					"the height of its flight and of the step, %s" % note)
			check_near(after.vertical_speed, before.vertical_speed - params.gravity_speed_step,
					Routes.TOLERANCE, "its vertical speed goes on, %s" % note)
			check_eq(after.mode, MotionState.Mode.AIRBORNE, "in the air, %s" % note)
			var ticks: int = 0
			while after.mode == MotionState.Mode.AIRBORNE and ticks < 3 * rate:
				events.append_array(Kit.step_idle(simulation, 1))
				after = Routes.racer_of(simulation, 0).motion
				ticks += 1
			check_eq(after.mode, MotionState.Mode.GROUNDED, "it has landed, %s" % note)
			check_eq(after.route_id, 0, "on the main route, %s" % note)
			check_eq(after.height, 0.0, "on its surface, %s" % note)
			check(ticks > params.jump_air_ticks, "after %d ticks, longer than a jump of %d, %s"
					% [ticks, params.jump_air_ticks, note])
			check_eq(events.size(), 0, "no hit and no fall, %s" % note)


func test_a_racer_that_comes_down_in_the_tick_of_a_connector_takes_it_and_lands_beyond() -> void:
	# The last tick of a jump ends below the surface before the landing puts the racer on it. A
	# racer that crosses a connector in that tick is on the new route like any other: after a
	# fork and a merge it has landed there, after a drop it falls on to the route below.
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			var step: float = step_length(simulation)
			for connector: int in [Routes.FORK_1, Routes.MERGE_1, Routes.DROP_2]:
				var where: String = "connector %d, %s" % [connector, note]
				var from_route: int = Routes.CONNECTOR_FROM_ROUTE[connector]
				var to_route: int = Routes.CONNECTOR_TO_ROUTE[connector]
				var lane: int = Routes.CONNECTOR_FIRST_LANE[connector]
				var stage: int = put_coming_down(simulation, from_route,
						Routes.CONNECTOR_FROM_S[connector] - 0.5 * step, lane, 1.0)
				var before: MotionState = Routes.racer_of(simulation, 0).motion
				var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
				var racer: RacerState = Routes.racer_of(simulation, 0)
				var motion: MotionState = racer.motion
				check_eq(motion.route_id, to_route, "on the route of the connector, %s" % where)
				check_near(motion.s, Routes.CONNECTOR_TO_S[connector] + 0.5 * step,
						Routes.TOLERANCE, "position, %s" % where)
				check_eq(motion.lane_to, Routes.CONNECTOR_TARGET_LANE[connector],
						"lane, %s" % where)
				check_eq(racer.stage_index, stage, "the stage stays, %s" % where)
				if connector == Routes.DROP_2:
					# Its flight goes on from the height of the step.
					check_eq(motion.mode, MotionState.Mode.AIRBORNE, "in the air, %s" % where)
					check_near(motion.height, Routes.DROP_HEIGHT_M + before.height
							+ before.vertical_speed * params.tick_seconds
							- params.gravity_height_step, Routes.TOLERANCE,
							"the height of its flight and of the step, %s" % where)
					var ticks: int = 0
					while motion.mode == MotionState.Mode.AIRBORNE and ticks < rate:
						events.append_array(Kit.step_idle(simulation, 1))
						motion = Routes.racer_of(simulation, 0).motion
						ticks += 1
					check_eq(motion.route_id, 0, "it comes down on the main route, %s" % where)
				check_eq(motion.mode, MotionState.Mode.GROUNDED, "it has landed, %s" % where)
				check_eq(motion.height, 0.0, "on the surface, %s" % where)
				check_eq(events.size(), 0, "no hit and no fall, %s" % where)
			# A racer that is already below the surface, falling where it lost the ground, takes
			# no connector: at the end of route 1 it falls back to the anchor of that route.
			var end_s: float = Routes.CONNECTOR_FROM_S[Routes.MERGE_1]
			put_coming_down(simulation, 1, end_s - 0.5 * step, 0, -1.0)
			var fallen_events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
			var fallen_racer: MotionState = Routes.racer_of(simulation, 0).motion
			if check_eq(fallen_events.size(), 1, "one event below the surface, %s" % note):
				check_eq(fallen_events[0].type, RaceEvents.FELL, "a fall, %s" % note)
			check_eq(fallen_racer.route_id, 1, "it stays on route 1, %s" % note)
			check_eq(fallen_racer.s, Routes.ANCHOR_1_S, "at its anchor, %s" % note)


func test_a_lane_change_stops_at_the_edges_of_the_route_of_the_racer() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var change_ticks: int = simulation.get_params().lane_change_ticks
			for index: int in EDGE_ROUTES.size():
				var route: int = EDGE_ROUTES[index]
				var lane: int = EDGE_LANES[index]
				put(simulation, route, 2.0, lane)
				Routes.step_pressed(simulation, 0, EDGE_BITS[index])
				var moved: int = 0
				for tick: int in change_ticks:
					var edge: MotionState = Routes.racer_of(simulation, 0).motion
					if edge.lane_to != lane or edge.lateral != Routes.lane_center(route, lane):
						moved += 1
					Kit.step_idle(simulation, 1)
				check_eq(moved, 0, "ticks off lane %d of route %d after a press off it, %s"
						% [lane, route, note])
			# Inwards the change runs and ends on the centre of a lane of the route.
			put(simulation, 1, 2.0, 0)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			Kit.step_idle(simulation, change_ticks - 1)
			var motion: MotionState = Routes.racer_of(simulation, 0).motion
			check_eq(motion.lane_from, 1, "from lane 0 to lane 1 of route 1, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(1, 1), "on its centre, %s" % note)
			put(simulation, 2, 2.0, 2)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_LEFT)
			Kit.step_idle(simulation, change_ticks - 1)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.lane_from, 1, "from lane 2 to lane 1 of route 2, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(2, 1), "on its centre, %s" % note)
			# A second press, which a wider route would queue, is dropped at the edge.
			put(simulation, 1, 2.0, 0)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			check_eq(Routes.racer_of(simulation, 0).motion.queued_shift_count, 0,
					"no change is queued beyond lane 1 of route 1, %s" % note)
			Kit.step_idle(simulation, 2 * change_ticks)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.lane_to, 1, "the racer stays in lane 1, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(1, 1), "on its centre, %s" % note)
			put(simulation, 0, 2.0, 0)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			check_eq(Routes.racer_of(simulation, 0).motion.queued_shift_count, 1,
					"the same presses queue a change on the main route, %s" % note)


func test_a_queued_lane_change_that_would_leave_the_branch_is_dropped_at_its_fork() -> void:
	var point: float = Routes.CONNECTOR_FROM_S[Routes.FORK_1]
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var change_ticks: int = simulation.get_params().lane_change_ticks
			var step: float = step_length(simulation)
			check(change_ticks > 3, "a lane change outlasts the three ticks to the fork")
			# From lane 4 to lane 3 with one more change to the left queued: on the main route
			# the queue leads to lane 2, which route 1 does not have.
			put(simulation, 0, point - 2.5 * step, 4)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_LEFT)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_LEFT)
			var motion: MotionState = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 0, "before the fork, %s" % note)
			check_eq(motion.queued_shift_count, 1, "one change is queued, %s" % note)
			Kit.step_idle(simulation, 1)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 1, "the change into lane 3 leads on to route 1, %s" % note)
			check_eq(motion.lane_from, 1, "from lane 1 of route 1, %s" % note)
			check_eq(motion.lane_to, 0, "to lane 0, %s" % note)
			check_eq(motion.queued_shift_count, 0, "the queued change is dropped, %s" % note)
			check_eq(motion.queued_shift_bits, 0, "with its bits, %s" % note)
			Kit.step_idle(simulation, 2 * change_ticks)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.lane_from, 0, "the racer is in lane 0, %s" % note)
			check_eq(motion.lane_to, 0, "and stays there, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(1, 0), "on its centre, %s" % note)
			# A queued change that stays on route 1 is kept: from lane 3 to lane 4 and back.
			put(simulation, 0, point - 2.5 * step, 3)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_RIGHT)
			Routes.step_pressed(simulation, 0, InputFrame.LANE_LEFT)
			Kit.step_idle(simulation, 1)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.route_id, 1, "the change into lane 4 leads on to route 1, %s" % note)
			check_eq(motion.lane_to, 1, "to lane 1, %s" % note)
			check_eq(motion.queued_shift_count, 1, "the queued change is kept, %s" % note)
			Kit.step_idle(simulation, 2 * change_ticks)
			motion = Routes.racer_of(simulation, 0).motion
			check_eq(motion.lane_from, 0, "it led back to lane 0, %s" % note)
			check_eq(motion.lateral, Routes.lane_center(1, 0), "on its centre, %s" % note)


func test_a_minor_hit_a_major_hit_and_a_fall_on_a_branch_recover_on_that_branch() -> void:
	var course: RaceCourse = Routes.build()
	var low_id: int = course.proxy_id_on(1, 0, 0)
	var major_id: int = course.proxy_id_on(1, 1, 1)
	var gap_id: int = course.proxy_id_on(1, 2, 0)
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed,
					PackedInt32Array([0, 1]))
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var params: MovementParams = simulation.get_params()
			# Slot 0 in lane 0 meets the low barricade and the gap, slot 1 in lane 1 the blocker.
			var state: RaceState = Kit.read_state(simulation)
			Routes.place(state.racers[0], 1, 2.0, 0, speed, 0)
			Routes.place(state.racers[1], 1, 2.0, 1, speed, 0)
			check_eq(Kit.write_state(simulation, state), OK, "the state is taken, %s" % note)
			var racers: Array[RacerState] = [RacerState.new(), RacerState.new()]
			var seen: Array[PackedStringArray] = [PackedStringArray(), PackedStringArray()]
			var last_ticks: PackedInt32Array = [0, 0]
			var progress: PackedFloat64Array = [0.0, 0.0]
			var merged: int = 0
			var limit: int = simulation.get_tick() + RECOVERY_SECONDS * rate
			while merged < 2 and simulation.get_tick() < limit:
				var tick: int = simulation.get_tick()
				var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
				merged = 0
				for slot: int in 2:
					simulation.copy_racer_to(slot, racers[slot])
					merged += 1 if racers[slot].motion.route_id == 0 else 0
				for event: RaceEvent in events:
					# Since task 03-slipstream a racer that waits in its recovery 2 to 8 m behind
					# the other one is in its slipstream (TD-059; tests/flow/test_slipstream_*.gd
					# judge the draft). This test judges the hits and the recoveries: the two
					# draft types are left out of its lists.
					if (event.type == RaceEvents.DRAFT_STARTED
							or event.type == RaceEvents.DRAFT_ENDED):
						continue
					var slot: int = event.actor_slot
					var racer: RacerState = racers[slot]
					var motion: MotionState = racer.motion
					var where: String = "slot %d, %s" % [slot, note]
					var label: String = String(event.type)
					for tag: StringName in event.context_tags:
						label += " " + String(tag)
					seen[slot].append(label)
					check_eq(motion.route_id, 1, "'%s' on route 1, %s" % [label, where])
					match label:
						"hit minor low":
							check_eq(event.magnitude, float(low_id), "the proxy, %s" % where)
							check(motion.mode != MotionState.Mode.RECOVERING
									and motion.forward_speed > 0.0, "it stumbles on, %s" % where)
						"hit major blocks":
							check_eq(event.magnitude, float(major_id), "the proxy, %s" % where)
							check_eq(motion.forward_speed, 0.0, "it stops, %s" % where)
							check_near(motion.s, Routes.MAJOR_S - 0.5 - 0.5 * params.racer_length,
									0.000001, "with its front on the blocker, %s" % where)
						"recovered minor":
							check_eq(tick - last_ticks[slot], params.minor_recovery_ticks,
									"ticks of the minor recovery, %s" % where)
						"recovered major":
							check_eq(tick - last_ticks[slot], params.major_recovery_ticks,
									"ticks of the major recovery, %s" % where)
							# Lane 1 is blocked; route 1 has one other lane.
							check_eq(motion.lane_to, 0, "it stands up in lane 0, %s" % where)
							check_eq(motion.lateral, Routes.lane_center(1, 0),
									"on the centre of lane 0 of route 1, %s" % where)
						"fell":
							check_eq(event.magnitude, float(gap_id), "the gap, %s" % where)
							check_eq(motion.s, Routes.ANCHOR_1_S, "at the anchor, %s" % where)
							check_eq(motion.lane_to, 0, "in its lane, %s" % where)
							check_eq(motion.lateral, Routes.lane_center(1, 0),
									"on the centre of lane 0 of route 1, %s" % where)
							check_eq(racer.stage_index, 0, "the stage stays, %s" % where)
							check_near(racer.mapped_progress,
									Routes.reference_progress(1, Routes.ANCHOR_1_S),
									Routes.TOLERANCE, "progress of the anchor, %s" % where)
							check(racer.mapped_progress < progress[slot],
									"behind the progress before the fall, %s" % where)
						"recovered fall":
							check_eq(tick - last_ticks[slot], params.fall_recovery_ticks,
									"ticks of the fall recovery, %s" % where)
						"checkpoint_passed":
							check_eq(event.magnitude, 1.0, "the first checkpoint, %s" % where)
							check_eq(racer.stage_index, 1, "the next stage, %s" % where)
					last_ticks[slot] = tick
				for slot: int in 2:
					progress[slot] = racers[slot].mapped_progress
			check_eq(seen[0], PackedStringArray(["hit minor low", "recovered minor", "fell",
					"recovered fall", "checkpoint_passed"]), "events of slot 0, %s" % note)
			check_eq(seen[1], PackedStringArray(["hit major blocks", "recovered major", "fell",
					"recovered fall", "checkpoint_passed"]), "events of slot 1, %s" % note)
			for slot: int in 2:
				check_eq(racers[slot].motion.route_id, 0, "slot %d merged, %s" % [slot, note])
				check_eq(racers[slot].motion.lane_to, 3, "on to lane 3, %s" % note)
				check_eq(racers[slot].stage_index, 1, "in stage 1, %s" % note)


func test_a_racer_beyond_the_end_of_a_branch_has_no_ground_and_falls_back_on_to_it() -> void:
	# No step leads there: the merge takes every racer at the end of route 1. Written there, a
	# racer finds no ground and its fall puts it at the anchor of route 1, behind gate 0, which it
	# then runs over a second time without passing it again.
	for rate: int in Kit.RATES:
		for speed: float in Routes.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Routes.make_race(rate, speed, ONE)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var stage: int = put(simulation, 1, Routes.LENGTHS[1] + 0.5, 0)
			check_eq(stage, 1, "beyond gate 0 of route 1, %s" % note)
			var events: Array[RaceEvent] = []
			var ticks: int = 0
			while Kit.events_of(events, RaceEvents.FELL).is_empty() and ticks < rate:
				events.append_array(Kit.step_idle(simulation, 1))
				ticks += 1
			var racer: RacerState = Routes.racer_of(simulation, 0)
			if check_eq(events.size(), 1, "one event, %s" % note):
				check_eq(events[0].type, RaceEvents.FELL, "a fall, %s" % note)
				check_eq(events[0].magnitude, float(StepReport.NONE), "by no proxy, %s" % note)
			check_eq(racer.motion.route_id, 1, "it stays on route 1, %s" % note)
			check_eq(racer.motion.s, Routes.ANCHOR_1_S, "at its anchor, %s" % note)
			check_eq(racer.stage_index, 1, "in its stage, %s" % note)
			check_eq(racer.stage_progress, 0.0, "behind the start of that stage, %s" % note)
			events.clear()
			ticks = 0
			while racer.motion.route_id == 1 and ticks < RECOVERY_SECONDS * rate:
				events.append_array(Kit.step_idle(simulation, 1))
				simulation.copy_racer_to(0, racer)
				ticks += 1
			check_eq(racer.motion.route_id, 0, "it merged, %s" % note)
			check_eq(Kit.events_of(events, RaceEvents.CHECKPOINT_PASSED).size(), 0,
					"gate 0 is not passed a second time, %s" % note)
			check_eq(racer.stage_index, 1, "the stage stays, %s" % note)
			check_eq(racer.checkpoints_passed, 1, "and the checkpoints, %s" % note)


## One tick across a fork from the centre of a lane of the main route.
func cross_fork(simulation: RaceSimulation, course: RaceCourse, fork: int, lane: int,
		step: float, note: String) -> void:
	var point: float = Routes.CONNECTOR_FROM_S[fork]
	var branch: int = Routes.CONNECTOR_TO_ROUTE[fork]
	var first: int = Routes.CONNECTOR_FIRST_LANE[fork]
	var taken: bool = lane >= first and lane < first + Routes.CONNECTOR_LANE_COUNT[fork]
	var stage: int = put(simulation, 0, point - 0.5 * step, lane)
	var events: Array[RaceEvent] = Kit.step_idle(simulation, 1)
	var racer: RacerState = Routes.racer_of(simulation, 0)
	var motion: MotionState = racer.motion
	var expected_lane: int = lane
	var expected_s: float = point + 0.5 * step
	if taken:
		expected_lane = lane - first + Routes.CONNECTOR_TARGET_LANE[fork]
		expected_s = 0.5 * step
	check_eq(events.size(), 0, "no event, %s" % note)
	check_eq(motion.route_id, branch if taken else 0, "route, %s" % note)
	check_near(motion.s, expected_s, Routes.TOLERANCE, "position, %s" % note)
	check_eq(motion.lane_from, expected_lane, "lane, %s" % note)
	check_eq(motion.lane_to, expected_lane, "lane that it moves to, %s" % note)
	check_near(motion.lateral, Routes.lane_center(motion.route_id, expected_lane),
			Routes.TOLERANCE, "on the centre of its lane, %s" % note)
	check_eq(motion.mode, MotionState.Mode.GROUNDED, "on the ground, %s" % note)
	check_eq(motion.height, 0.0, "height, %s" % note)
	check_eq(racer.stage_index, stage, "the stage stays, %s" % note)
	check_near(racer.mapped_progress, Routes.reference_progress(motion.route_id, motion.s),
			Routes.TOLERANCE, "mapped progress, %s" % note)
	# The racer keeps its place in the world: where the main route would have it, seen from
	# above (route 2 starts to rise at its fork).
	var world: Vector3 = course.to_world(motion.route_id, motion.s, motion.lateral, 0.0)
	var straight: Vector3 = course.to_world(0, point + 0.5 * step, Routes.lane_center(0, lane),
			0.0)
	check(Vector2(world.x, world.z).distance_to(Vector2(straight.x, straight.z))
			< WORLD_TOLERANCE,
			"place in the world %s, on the main route %s, %s" % [world, straight, note])


## Writes the racer of slot 0 on to a route (`Routes.place`) at the base speed, in the stage of
## that place by the gates of the route (the last stage beyond the finish gate). Returns the stage.
func put(simulation: RaceSimulation, route: int, s: float, lane: int) -> int:
	var state: RaceState = Kit.read_state(simulation)
	var stage: int = mini(Routes.reference_stage(route, s), Routes.STAGES - 1)
	Routes.place(state.racers[0], route, s, lane, simulation.get_params().base_speed, stage)
	if Kit.write_state(simulation, state) != OK:
		fail("the state of route %d at %s m is not taken" % [route, s])
	return stage


## Writes the racer of slot 0 like `put`, in the air and coming down at the speed of the end of a
## jump: `above` times the height that it loses in half a tick over the surface (1.0: the next
## tick takes it through the surface, as the last tick of a jump does; a negative value: it is
## below the surface already, having lost the ground at `s`). Returns the stage.
func put_coming_down(simulation: RaceSimulation, route: int, s: float, lane: int,
		above: float) -> int:
	var stage: int = put(simulation, route, s, lane)
	var params: MovementParams = simulation.get_params()
	var state: RaceState = Kit.read_state(simulation)
	var motion: MotionState = state.racers[0].motion
	motion.mode = MotionState.Mode.AIRBORNE
	motion.vertical_speed = -params.jump_speed
	motion.height = above * 0.5 * params.jump_speed * params.tick_seconds
	motion.ground_lost_s = s
	if Kit.write_state(simulation, state) != OK:
		fail("the state in the air on route %d at %s m is not taken" % [route, s])
	return stage


## Metres that a racer at the base speed moves in one tick.
func step_length(simulation: RaceSimulation) -> float:
	return simulation.get_params().base_speed * simulation.get_params().tick_seconds


## Metres that a body falls from rest in `ticks` ticks.
func fallen(params: MovementParams, ticks: int) -> float:
	var seconds: float = float(ticks) * params.tick_seconds
	return 0.5 * params.gravity * seconds * seconds
