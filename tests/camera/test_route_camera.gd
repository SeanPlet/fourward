extends "res://tests/harness/suite.gd"
## The follow camera on courses with routes, heights and curves (TD-063; task
## 03-route-visuals-camera), stepped directly on small fixture courses: a fork is followed without a
## cut or a step and a route that no connector leads to still cuts (V5); a ramp is followed rigidly;
## a landing on a rail and a drop through a connector move the camera without a step; on a curve the
## racer keeps the place in the picture that it has on a straight (V2), and the camera looks along
## the chord to the point `FollowCameraModel.LOOK_AHEAD_M` ahead. The Phase 03 course itself is
## measured by tests/camera/test_route_view.gd.

const Kit := preload("res://tests/camera/camera_kit.gd")

const TICK: float = 1.0 / 60.0
const SPEED: float = 12.0
const FORK_S: float = 50.0
const BRANCH_LENGTH: float = 100.0
const DECK_M: float = 3.0
const RAIL_M: float = 0.8
const EXACT: float = 0.000001
## No frame moves the camera vertically by more than this: the spring at its fastest moves about
## 0.03 m in a frame of half a tick, a step of the support would move it by the whole step.
const VERTICAL_STEP_M: float = 0.05


func test_a_fork_is_followed_without_a_cut_or_a_step() -> void:
	var course: RaceCourse = _course(0.0, false)
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), course)
	var shift: float = course.lane_center_on(1, 0) - course.lane_center_on(0, 2)
	var previous: MotionState = _state(0, FORK_S - 3.0, course.lane_center_on(0, 3), 0.0,
			MotionState.Mode.GROUNDED)
	model.follow_states(previous, previous, 1.0, TICK, TICK)
	var last: Vector3 = model.get_transform().origin
	var cuts: int = 0
	var along: float = 0.0
	var side: float = 0.0
	for tick: int in 90:
		var current: MotionState = _state(previous.route_id, previous.s + SPEED * TICK,
				previous.lateral, 0.0, MotionState.Mode.GROUNDED)
		if current.route_id == 0 and current.s >= FORK_S:
			current.route_id = 1
			current.s -= FORK_S
			current.lateral += shift
		for part: int in 2:
			model.follow_states(previous, current, 0.5 * float(part + 1), TICK, 0.5 * TICK)
			cuts += 1 if model.was_cut() else 0
			var origin: Vector3 = model.get_transform().origin
			along = maxf(along, last.z - origin.z)
			side = maxf(side, absf(origin.x - last.x) + absf(origin.y - last.y))
			last = origin
		previous = current
	check_eq(cuts, 0, "cuts at the fork")
	# The pair of states that crosses the connector is drawn at its later state, as the stand-in
	# draws it, so one frame may move by one tick of travel; never by more. Across, the camera
	# goes smoothly to its share of the distance from the centreline of the branch.
	check(along <= SPEED * TICK + EXACT,
			"the camera moves at most one tick of travel in a frame: %s m" % along)
	check(side <= VERTICAL_STEP_M, "largest move across in a frame: %s m" % side)
	check_eq(int(model.get_camera_place()[0]), 1, "the camera stands on the branch at the end")


func test_a_route_that_no_connector_leads_to_is_a_placement_and_cuts() -> void:
	var course: RaceCourse = _course(0.0, false)
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), course)
	var before: MotionState = _state(0, FORK_S + 10.0, 0.0, 0.0, MotionState.Mode.GROUNDED)
	var after: MotionState = _state(0, FORK_S + 10.2, 0.0, 0.0, MotionState.Mode.GROUNDED)
	model.follow_states(before, before, 1.0, TICK, TICK)
	model.follow_states(before, after, 1.0, TICK, TICK)
	check(not model.was_cut(), "a step along the route does not cut")
	# Beyond the point of the fork no connector leads from route 0 to the branch.
	var placed: MotionState = _state(1, 30.0, 0.0, 0.0, MotionState.Mode.GROUNDED)
	model.follow_states(after, placed, 0.5, TICK, TICK)
	check(model.was_cut(), "the branch behind its fork is a placement")
	check_near(model.get_camera_s(), 30.0 - Kit.load_config().distance_behind_m, EXACT,
			"the camera stands behind the new place")


func test_a_ramp_is_followed_rigidly() -> void:
	var course: RaceCourse = _course(0.0, false)
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), course)
	var previous: MotionState = _state(0, 10.0, 0.0, 0.0, MotionState.Mode.GROUNDED)
	model.follow_states(previous, previous, 1.0, TICK, TICK)
	for tick: int in 30:
		var current: MotionState = _state(0, previous.s + SPEED * TICK, 0.0,
				RAIL_M * float(tick + 1) / 30.0, MotionState.Mode.GROUNDED)
		model.follow_states(previous, current, 0.5, TICK, TICK)
		check_near(model.get_lift(), lerpf(previous.height, current.height, 0.5), EXACT,
				"tick %d: the camera rises with the ramp" % tick)
		previous = current
	check_near(model.get_support(), RAIL_M - 0.5 * RAIL_M / 30.0, EXACT, "support at the top")


func test_a_landing_on_a_rail_moves_the_camera_without_a_step() -> void:
	var course: RaceCourse = _course(0.0, false)
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), course)
	var heights: PackedFloat64Array = PackedFloat64Array()
	for tick: int in 24:
		heights.append(1.4 * sin(PI * float(tick + 1) / 30.0))
	var previous: MotionState = _state(0, 10.0, 0.0, 0.0, MotionState.Mode.GROUNDED)
	model.follow_states(previous, previous, 1.0, TICK, TICK)
	var last: float = model.get_transform().origin.y
	var worst: float = 0.0
	for tick: int in 90:
		var mode: MotionState.Mode = MotionState.Mode.AIRBORNE
		var height: float = RAIL_M
		if tick < heights.size() and (heights[tick] > RAIL_M or tick < 12):
			height = heights[tick]
		else:
			mode = MotionState.Mode.GRINDING
		var current: MotionState = _state(0, previous.s + SPEED * TICK, 0.0, height, mode)
		for part: int in 2:
			model.follow_states(previous, current, 0.5 * float(part + 1), TICK, 0.5 * TICK)
			var y: float = model.get_transform().origin.y
			worst = maxf(worst, absf(y - last))
			last = y
		previous = current
	check(worst <= VERTICAL_STEP_M, "largest vertical move in a frame: %s m" % worst)
	check_near(model.get_support(), RAIL_M, EXACT, "the rail is the support")
	check_near(model.get_lift(), RAIL_M, Kit.SETTLED_M, "the camera has settled on the rail")


func test_a_drop_through_a_connector_keeps_the_camera_in_the_world() -> void:
	var course: RaceCourse = _course(DECK_M, false)
	var model: FollowCameraModel = FollowCameraModel.new(Kit.load_config(), course)
	var drop: RouteConnector = course.connectors[1]
	var shift: float = course.lane_center_on(0, 2) - course.lane_center_on(1, 0)
	var previous: MotionState = _state(1, drop.from_s - 3.0, course.lane_center_on(1, 1), 0.0,
			MotionState.Mode.GROUNDED)
	model.follow_states(previous, previous, 1.0, TICK, TICK)
	var last: Vector3 = model.get_transform().origin
	var cuts: int = 0
	var worst: float = 0.0
	var fall: float = 0.0
	for tick: int in 90:
		var current: MotionState = _state(previous.route_id, previous.s + SPEED * TICK,
				previous.lateral, previous.height, previous.mode)
		if current.route_id == 1 and current.s >= drop.from_s:
			current.route_id = 0
			current.s = drop.to_s + (current.s - drop.from_s)
			current.lateral += shift
			current.height += DECK_M
			current.mode = MotionState.Mode.AIRBORNE
		if current.route_id == 0 and current.mode == MotionState.Mode.AIRBORNE:
			fall += 9.81 * TICK
			current.height = maxf(current.height - fall * TICK, 0.0)
			if current.height == 0.0:
				current.mode = MotionState.Mode.GROUNDED
		for part: int in 2:
			model.follow_states(previous, current, 0.5 * float(part + 1), TICK, 0.5 * TICK)
			cuts += 1 if model.was_cut() else 0
			var origin: Vector3 = model.get_transform().origin
			worst = maxf(worst, absf(origin.y - last.y))
			last = origin
		previous = current
	check_eq(cuts, 0, "cuts at the drop")
	check(worst <= VERTICAL_STEP_M + 9.81 * 1.5 * 0.5 * TICK,
			"largest vertical move in a frame: %s m" % worst)
	check_near(last.y, Kit.load_config().height_above_m, Kit.SETTLED_M,
			"the camera stands at its rest height over the lower route after the fall")


func test_on_a_curve_the_racer_keeps_its_place_in_the_picture() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var curved: RaceCourse = _course(0.0, true)
	var straight: RaceCourse = _course(0.0, false)
	var places: Array[Rect2] = []
	for course: RaceCourse in [curved, straight]:
		var model: FollowCameraModel = FollowCameraModel.new(config, course)
		var lateral: float = course.lane_center_on(0, 4)
		var previous: MotionState = _state(0, 60.0, lateral, 0.0, MotionState.Mode.GROUNDED)
		model.follow_states(previous, previous, 1.0, TICK, TICK)
		for tick: int in 30:
			var current: MotionState = _state(0, previous.s + SPEED * TICK, lateral, 0.0,
					MotionState.Mode.GROUNDED)
			model.follow_states(previous, current, 1.0, TICK, TICK)
			previous = current
		var feet: Vector3 = course.to_world(0, previous.s, lateral, 0.0)
		var view: Transform3D = ViewProjection.view_of(model.get_transform())
		places.append(ViewProjection.place_bounds(view, ViewProjection.tan_half(model.get_fov()),
				Kit.ASPECT, PackedVector3Array([feet, feet + Vector3.UP * 1.8])))
		if course == curved:
			var ahead: Vector3 = course.to_world(0, previous.s + model.look_ahead_m, 0.0, 0.0)
			var racer: Vector3 = course.to_world(0, previous.s, 0.0, 0.0)
			var chord: Vector3 = (ahead - racer).normalized()
			var forward: Vector3 = model.get_transform().basis.z * -1.0
			check_near(atan2(forward.x, -forward.z), atan2(chord.x, -chord.z), EXACT,
					"the camera looks along the chord to the point ahead")
	check(places[0].position.is_equal_approx(places[1].position)
			and places[0].end.is_equal_approx(places[1].end),
			"feet and head in the picture on the curve %s and on the straight %s"
			% [places[0], places[1]])


## A fixture course: route 0 of five lanes, a branch of three lanes that forks at `FORK_S` from
## lanes 2 to 4 and, raised by `deck` metres, drops back at its end; `curved` gives route 0 a
## bend of 45 degrees from 40 m to 100 m.
func _course(deck: float, curved: bool) -> RaceCourse:
	var course: RaceCourse = RaceCourse.new()
	course.lane_count = 5
	course.lane_width_m = 2.2
	course.route_length_m = 400.0
	course.finish_s = 380.0
	if curved:
		course.centerline_s = PackedFloat64Array([40.0, 100.0])
		course.centerline_heading_deg = PackedFloat64Array([0.0, 45.0])
	var branch: CourseRoute = CourseRoute.new()
	branch.length_m = BRANCH_LENGTH
	branch.lane_count = 3
	if deck > 0.0:
		branch.elevation_s = PackedFloat64Array([0.0, BRANCH_LENGTH])
		branch.elevation_m = PackedFloat64Array([deck, deck])
	course.routes.append(branch)
	var fork: RouteConnector = RouteConnector.new()
	fork.kind = RouteConnector.Kind.FORK
	fork.from_route = 0
	fork.from_s = FORK_S
	fork.to_route = 1
	fork.to_s = 0.0
	fork.from_lanes = PackedInt32Array([2, 3, 4])
	fork.to_lanes = PackedInt32Array([0, 1, 2])
	course.connectors.append(fork)
	var back: RouteConnector = RouteConnector.new()
	back.kind = RouteConnector.Kind.DROP if deck > 0.0 else RouteConnector.Kind.MERGE
	back.from_route = 1
	back.from_s = BRANCH_LENGTH
	back.to_route = 0
	back.to_s = FORK_S + BRANCH_LENGTH
	back.from_lanes = PackedInt32Array([0, 1, 2])
	back.to_lanes = PackedInt32Array([2, 3, 4])
	course.connectors.append(back)
	return course


static func _state(route_id: int, s: float, lateral: float, height: float,
		mode: MotionState.Mode) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.route_id = route_id
	motion.s = s
	motion.lateral = lateral
	motion.height = height
	motion.mode = mode
	return motion
