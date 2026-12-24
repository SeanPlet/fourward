extends "res://tests/harness/suite.gd"
## The camera model of the follow camera (scripts/camera/follow_camera_model.gd), stepped
## directly, and the two parts that it is built from. V1 of docs/plans/PHASE_01.md section 4.3
## on the data file; the rest pose; the rules by which the model cuts; a frame without time;
## the reduced-motion flag; and V7 for every hazard of the greybox course from every pose
## that the camera can take. `DampedSpring` is compared with the closed form of a critically
## damped spring and `ViewProjection` with the projection of an engine camera, so what
## tests/camera/test_stable_view.gd measures on the model is what the camera node shows.
##
## V7 from every pose: the camera stands behind the racer at a fixed distance and never turns,
## so where a point lies in the picture depends on three numbers alone: how far the camera
## stands from the centreline, how far above its rest height, and how far ahead the point is.
## Both springs give a weighted mean of past targets (no overshoot), so the first stays between
## `lateral_follow_share` times the two outer lane centres and the second between the slide
## drop and `jump_follow_share` times the apex of a normal jump. The points that the picture
## holds are a convex set and the place of the camera enters linearly: a hazard that lies
## inside the frame from the corners of those ranges, 2 m and 27 m ahead, lies inside from
## every pose and at every distance between.

const Kit := preload("res://tests/camera/camera_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")

## V1: the ranges of MASTER section 6, (least, most).
const RANGES: Dictionary[String, Vector2] = {
	"distance_behind_m": Vector2(7.0, 9.0),
	"height_above_m": Vector2(4.0, 5.0),
	"vertical_fov_degrees": Vector2(60.0, 65.0),
	"pitch_down_degrees": Vector2(15.0, 22.0),
}
const TOLERANCE: float = 0.000001
## Rounding of a value that is computed twice in 64-bit numbers.
const EXACT: float = 0.000000000001
const RACER_S: float = 100.0
## The size of the viewport in which the engine camera is asked where a point lies.
const VIEW_SIZE: Vector2i = Vector2i(1920, 1080)
## What a pixel position of the engine (32-bit numbers) may differ by.
const PIXEL_TOLERANCE: float = 0.05

var _nodes: Array[Node] = []


func tear_down() -> void:
	for node: Node in _nodes:
		node.free()
	_nodes.clear()


func test_v1_the_four_pack_values_start_inside_the_ranges_of_master_6_and_are_data() -> void:
	var data: FollowCameraConfig = load(FollowCamera.CONFIG_PATH) as FollowCameraConfig
	if not check_not_null(data, "%s is a FollowCameraConfig" % FollowCamera.CONFIG_PATH):
		return
	var sources: Dictionary[String, FollowCameraConfig] = {
		"the data file": data, "the script defaults": FollowCameraConfig.new(),
	}
	for source: String in sources:
		var config: FollowCameraConfig = sources[source]
		for value_name: String in RANGES:
			var value: float = config.get(value_name)
			check(value >= RANGES[value_name].x and value <= RANGES[value_name].y,
					"%s: %s is %s, the range of MASTER 6 is %s to %s" % [source, value_name, value,
					RANGES[value_name].x, RANGES[value_name].y])
		check_eq(config.problems(), PackedStringArray(), "%s: problems" % source)
	# The model shows these values and no others.
	var course: RaceCourse = RaceKit.load_course()
	var model: FollowCameraModel = FollowCameraModel.new(data, course)
	model.advance(0, RACER_S, 0.0, 0.0, 0.0, false, 0.0)
	check_eq(model.get_config(), data, "config of the model")
	check_near(model.get_fov(), data.vertical_fov_degrees, EXACT, "field of view of the model")
	check_near(RACER_S - model.get_camera_s(), data.distance_behind_m, EXACT, "metres behind")
	check_near(model.get_camera_height(), data.height_above_m, EXACT, "metres above")


func test_the_rest_pose_is_behind_and_above_the_racer_pitched_down_without_roll() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var course: RaceCourse = RaceKit.load_course()
	var model: FollowCameraModel = FollowCameraModel.new(config, course)
	for lane: int in course.lane_count:
		var lateral: float = course.lane_center(lane)
		model.reset()
		model.advance(0, RACER_S, lateral, 0.0, 0.0, false, 0.0)
		check(model.was_cut(), "lane %d: the first frame after a reset is a cut" % lane)
		var wanted: Vector3 = course.to_world(0, RACER_S - config.distance_behind_m,
				lateral * config.lateral_follow_share, config.height_above_m)
		check(model.get_transform().origin.is_equal_approx(wanted),
				"lane %d: the camera stands at %s, wanted %s" % [lane,
				model.get_transform().origin, wanted])
		check_near(model.get_lift(), 0.0, EXACT, "lane %d: lift at rest" % lane)
		check(model.get_focus_point().is_equal_approx(course.to_world(0, RACER_S, lateral,
				config.focus_height_m)), "lane %d: the focus point lies above the feet" % lane)
	var frame: Transform3D = course.centerline_transform(0, RACER_S)
	var basis: Basis = model.get_transform().basis
	var forward: Vector3 = -basis.z
	var pitch: float = rad_to_deg(asin(clampf(-forward.dot(frame.basis.y), -1.0, 1.0)))
	check_near(pitch, config.pitch_down_degrees, 0.0001, "pitch down in degrees")
	check(forward.dot(-frame.basis.z) > 0.9, "the camera looks along the route")
	check_near(forward.dot(frame.basis.x), 0.0, TOLERANCE, "the camera does not look sideways")
	check_near(basis.x.dot(frame.basis.y), 0.0, TOLERANCE, "the camera does not roll")
	check(basis.is_equal_approx(basis.orthonormalized()), "the basis has no scale")
	check_near(model.get_fov(), config.vertical_fov_degrees, EXACT, "field of view")
	check_eq(model.get_route_id(), 0, "route of the camera")


func test_the_model_cuts_on_its_first_frame_and_when_the_racer_was_put_somewhere() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var model: FollowCameraModel = FollowCameraModel.new(config, RaceKit.load_course())
	var frame: float = 1.0 / 60.0
	var share: float = config.lateral_follow_share
	model.advance(0, 50.0, 0.0, 0.0, 0.0, false, frame)
	check(model.was_cut(), "the first frame is a cut")
	model.advance(0, 50.2, 0.0, 0.0, 0.0, false, frame)
	check(not model.was_cut(), "a racer that runs on is followed")
	# A lane change: 2.2 m in 0.16 s is 13.75 m/s at most, well below the placement speed.
	model.advance(0, 50.4, 0.22, 0.0, 0.0, false, frame)
	check(not model.was_cut(), "a racer that changes its lane is followed")
	check(model.get_camera_lateral() > 0.0 and model.get_camera_lateral() < 0.22 * share,
			"the camera is on its way across: %s" % model.get_camera_lateral())
	model.advance(0, 50.6, 0.22, 0.0, 0.0, true, frame)
	check(model.was_cut(), "a racer that is called placed is cut to")
	check_near(model.get_camera_lateral(), 0.22 * share, EXACT, "at rest across after the cut")
	model.advance(1, 50.8, 0.22, 0.0, 0.0, false, frame)
	check(model.was_cut(), "another route is cut to")
	model.advance(1, 51.0, 0.22, 0.0, 0.0, false, frame)
	check(not model.was_cut(), "the frame after a cut follows again")
	model.advance(1, 41.0, 0.22, 0.0, 0.0, false, frame)
	check(model.was_cut(), "a racer that was put back along the route is cut to")
	check_near(model.get_camera_s(), 41.0 - config.distance_behind_m, EXACT, "behind it again")
	model.advance(1, 41.0 - 0.5 * FollowCameraModel.BACKWARD_EPSILON_M, 0.22, 0.0, 0.0, false,
			frame)
	check(not model.was_cut(), "rounding along the route is no placement")
	# Sideways faster than `placement_lateral_speed_mps`: the safe placement after a crash.
	var limit: float = config.placement_lateral_speed_mps * frame
	model.advance(1, 41.2, 0.22 + 0.9 * limit, 0.0, 0.0, false, frame)
	check(not model.was_cut(), "sideways at 0.9 of the placement speed is followed")
	var placed_lateral: float = 0.22 + 0.9 * limit + 1.1 * limit
	model.advance(1, 41.4, placed_lateral, 1.0, 0.0, false, frame)
	check(model.was_cut(), "sideways at 1.1 of the placement speed is cut to")
	check_near(model.get_camera_lateral(), placed_lateral * share, EXACT, "across after the cut")
	check_near(model.get_lift(), config.jump_follow_share, EXACT,
			"a cut takes the height that belongs to the racer at once")


func test_follow_states_cuts_to_the_state_after_a_placement_and_follows_otherwise() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var course: RaceCourse = RaceKit.load_course()
	var tick: float = RaceKit.load_simulation().tick_seconds()
	var share: float = config.lateral_follow_share
	var model: FollowCameraModel = FollowCameraModel.new(config, course)
	var lane: float = course.lane_width_m
	model.follow_states(_state(60.0, 0.0), _state(60.2, 0.0), 0.5, tick, 0.5 * tick)
	check(model.was_cut(), "the first frame is a cut")
	check_near(model.get_camera_s(), 60.1 - config.distance_behind_m, EXACT,
			"the racer is taken between the two states")
	# One tick of a lane change: followed, and the camera is on its way.
	var step: float = lane / 10.0
	model.follow_states(_state(60.2, 0.0), _state(60.4, step), 0.5, tick, tick)
	check(not model.was_cut(), "a tick of a lane change is followed")
	check(model.get_camera_lateral() > 0.0 and model.get_camera_lateral() < 0.5 * step * share,
			"the camera lags behind the racer: %s" % model.get_camera_lateral())
	# The safe placement: a whole lane within one tick. The racer is drawn at the new place at
	# once, whatever the fraction, and the camera stands at rest behind it.
	model.follow_states(_state(60.4, step), _state(60.4, step + lane), 0.25, tick, 0.75 * tick)
	check(model.was_cut(), "a placement across the route is a cut")
	check_near(model.get_camera_lateral(), (step + lane) * share, EXACT, "across after the cut")
	check_near(model.get_camera_s(), 60.4 - config.distance_behind_m, EXACT, "along after it")
	# The fall: back along the route.
	model.follow_states(_state(60.4, step + lane), _state(30.0, 0.0), 0.1, tick, tick)
	check(model.was_cut(), "a placement back along the route is a cut")
	check_near(model.get_camera_s(), 30.0 - config.distance_behind_m, EXACT, "behind the anchor")
	check_near(model.get_camera_lateral(), 0.0, EXACT, "at rest behind the anchor")
	# Another route.
	var elsewhere: MotionState = _state(31.0, 0.0)
	elsewhere.route_id = 1
	model.follow_states(_state(30.0, 0.0), elsewhere, 0.5, tick, tick)
	check(model.was_cut(), "a step to another route is a cut")
	check_eq(model.get_route_id(), 1, "route of the camera after it")


func test_a_frame_that_crosses_a_tick_is_followed_as_two_frames_would_be() -> void:
	# The racer starts a lane change and a jump at a tick boundary. One camera gets a frame
	# that reaches from the middle of the tick before into the middle of the tick after; the
	# other gets two frames that meet at the boundary.
	var config: FollowCameraConfig = Kit.load_config()
	var tick: float = RaceKit.load_simulation().tick_seconds()
	var before: MotionState = _state(80.0, 0.0)
	var boundary: MotionState = _state(80.2, 0.0)
	var after: MotionState = _state(80.4, 0.22)
	after.height = 0.15
	var long_frame: FollowCameraModel = FollowCameraModel.new(config, RaceKit.load_course())
	var short_frames: FollowCameraModel = FollowCameraModel.new(config, RaceKit.load_course())
	for model: FollowCameraModel in [long_frame, short_frames]:
		model.follow_states(before, boundary, 0.0, tick, 0.0)
		model.follow_states(before, boundary, 0.5, tick, 0.5 * tick)
	long_frame.follow_states(boundary, after, 0.5, tick, tick)
	short_frames.follow_states(boundary, after, 0.0, tick, 0.5 * tick)
	short_frames.follow_states(boundary, after, 0.5, tick, 0.5 * tick)
	check(not long_frame.was_cut() and not short_frames.was_cut(), "no frame is a cut")
	check(long_frame.get_camera_lateral() > 0.0 and long_frame.get_lift() > 0.0,
			"the camera has started to follow across and up")
	check_near(long_frame.get_camera_lateral(), short_frames.get_camera_lateral(), EXACT,
			"metres from the centreline")
	check_near(long_frame.get_lift(), short_frames.get_lift(), EXACT, "metres above the rest")
	check_near(long_frame.get_camera_s(), short_frames.get_camera_s(), EXACT, "metres along")


func test_a_frame_without_time_keeps_the_place_behind_the_racer_and_moves_no_spring() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var model: FollowCameraModel = FollowCameraModel.new(config, RaceKit.load_course())
	var frame: float = 1.0 / 60.0
	model.advance(0, 20.0, 0.0, 0.0, 0.0, false, frame)
	model.advance(0, 20.2, 0.22, 0.2, 0.0, false, frame)
	var lateral: float = model.get_camera_lateral()
	var lift: float = model.get_lift()
	check(lateral > 0.0 and lift > 0.0, "the camera is on its way: %s across, %s up"
			% [lateral, lift])
	for seconds: float in [0.0, -1.0, NAN, INF]:
		model.advance(0, 20.7, 0.22, 0.6, 0.0, false, seconds)
		check(not model.was_cut(), "a frame of %s s is no cut" % seconds)
		check_near(model.get_camera_s(), 20.7 - config.distance_behind_m, EXACT,
				"a frame of %s s: the camera keeps its distance behind the racer" % seconds)
		check_eq(model.get_camera_lateral(), lateral, "a frame of %s s: across" % seconds)
		check_eq(model.get_lift(), lift, "a frame of %s s: lift" % seconds)
		check(model.get_transform().is_finite(), "a frame of %s s: a finite transform" % seconds)
	# The smoothing goes on from where it stood.
	model.advance(0, 20.9, 0.22, 0.6, 0.0, false, frame)
	check(model.get_camera_lateral() > lateral and model.get_lift() > lift,
			"the next frame with time moves the camera on")
	# A racer that is somewhere else across the route without time was put there.
	model.advance(0, 20.9, 0.5, 0.6, 0.0, false, 0.0)
	check(model.was_cut(), "a sideways move without time is a cut")


func test_reduced_motion_takes_the_jump_follow_and_the_slide_drop_and_nothing_else() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var apex: float = RaceKit.load_movement().jump_apex_m
	var normal: FollowCameraModel = FollowCameraModel.new(config, RaceKit.load_course())
	var reduced: FollowCameraModel = FollowCameraModel.new(config, RaceKit.load_course())
	reduced.reduced_motion = true
	check(not normal.reduced_motion, "the flag is off by default")
	var frame: float = 1.0 / 120.0
	for model: FollowCameraModel in [normal, reduced]:
		model.advance(0, 10.0, 2.2, 0.0, 0.0, false, frame)
		for index: int in 240:
			model.advance(0, 10.0 + 0.1 * float(index + 1), 2.2, apex, 0.0, false, frame)
	check_near(normal.get_lift(), config.jump_follow_share * apex, 0.001,
			"without the flag the camera rises with a racer that stays up")
	check_eq(reduced.get_lift(), 0.0, "with the flag the camera keeps its height")
	check_eq(reduced.get_camera_height(), config.height_above_m, "height with the flag")
	check_eq(reduced.get_camera_lateral(), normal.get_camera_lateral(),
			"the camera follows across the route with the flag as without it")
	check_eq(reduced.get_camera_s(), normal.get_camera_s(), "and along the route")
	check_eq(reduced.get_fov(), normal.get_fov(), "the field of view is the same")
	for model: FollowCameraModel in [normal, reduced]:
		for index: int in 240:
			model.advance(0, 40.0 + 0.1 * float(index), 2.2, 0.0, 1.0, false, frame)
	check_near(normal.get_lift(), -config.slide_drop_m, 0.001,
			"without the flag the camera sinks with a racer that stays low")
	check_eq(reduced.get_lift(), 0.0, "with the flag it does not")
	# The flag can be set while the camera runs: the height returns through the smoothing.
	normal.reduced_motion = true
	normal.advance(0, 70.0, 2.2, 0.0, 1.0, false, frame)
	check(normal.get_lift() < 0.0 and normal.get_lift() > -config.slide_drop_m,
			"after the flag was set the camera is on its way back: %s" % normal.get_lift())


func test_v7_every_hazard_and_the_surface_ahead_lie_inside_the_frame_from_every_pose() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var course: RaceCourse = RaceKit.load_course()
	var simulation: SimulationConfig = RaceKit.load_simulation()
	var apex: float = RaceKit.load_movement().jump_apex_m
	var proxies: Array[CollisionProxy] = course.build_proxies()
	var field: HazardField = HazardField.new(proxies, simulation)
	var model: FollowCameraModel = FollowCameraModel.new(config, course)
	var tan_half_fov: float = ViewProjection.tan_half(config.vertical_fov_degrees)
	var outer: float = course.lane_center(course.lane_count - 1)
	check(outer > 0.0 and is_equal_approx(course.lane_center(0), -outer),
			"the outer lanes lie %s m from the centreline" % outer)
	# The corners of the poses: (metres of the racer from the centreline, its height, its low
	# share). The first two give the highest camera, the last two the lowest.
	var poses: Array[Vector3] = [
		Vector3(-outer, apex, 0.0), Vector3(outer, apex, 0.0),
		Vector3(-outer, 0.0, 1.0), Vector3(outer, 0.0, 1.0),
	]
	var lifts: PackedFloat64Array = PackedFloat64Array()
	var kinds: Dictionary[StringName, int] = {}
	var boxes: int = 0
	var worst_hazard: float = INF
	var worst_surface: float = INF
	var outside: PackedStringArray = PackedStringArray()
	for index: int in proxies.size():
		var proxy: CollisionProxy = proxies[index]
		var kind: StringName = CourseVisuals.kind_of(proxy)
		kinds[kind] = kinds.get(kind, 0) + 1
		# A proxy on a schedule: where it starts, half-way, and where it turns.
		var ticks: PackedInt32Array = PackedInt32Array([0])
		if proxy.schedule != null:
			var start: int = proxy.schedule.start_tick(simulation)
			var travel: int = proxy.schedule.travel_ticks(simulation)
			ticks = PackedInt32Array([start, start + (travel >> 1), start + travel])
		for tick: int in ticks:
			var box: PackedFloat64Array = field.box_at(index, tick)
			var corners: PackedVector3Array = Kit.box_corners(course, box[HazardField.S_MIN],
					box[HazardField.S_MAX], box[HazardField.LATERAL_MIN],
					box[HazardField.LATERAL_MAX], 0.0, maxf(box[HazardField.HEIGHT_MAX], 0.0))
			boxes += 1
			for ahead: float in [Kit.HAZARD_NEAR_M, Kit.HAZARD_FAR_M]:
				var racer_s: float = box[HazardField.S_MIN] - ahead
				for pose: Vector3 in poses:
					model.advance(0, racer_s, pose.x, pose.y, pose.z, true, 0.0)
					var margins: Vector2 = Kit.edge_margins(ViewProjection.view_of(
							model.get_transform()), tan_half_fov, corners)
					var margin: float = minf(margins.x, margins.y)
					worst_hazard = minf(worst_hazard, margin)
					if margin < 0.0 and outside.size() < 5:
						outside.append("proxy %d (%s) %s m ahead, pose %s: margin %.4f"
								% [proxy.id, kind, ahead, pose, margin])
	for pose: Vector3 in poses:
		model.advance(0, RACER_S, pose.x, pose.y, pose.z, true, 0.0)
		lifts.append(model.get_lift())
		check_near(model.get_camera_lateral(), pose.x * config.lateral_follow_share, EXACT,
				"pose %s: metres from the centreline" % pose)
		var margins: Vector2 = Kit.edge_margins(ViewProjection.view_of(model.get_transform()),
				tan_half_fov, Kit.surface_corners(course, RACER_S))
		worst_surface = minf(worst_surface, minf(margins.x, margins.y))
	check_near(lifts[0], config.jump_follow_share * apex, EXACT, "the highest camera")
	check_near(lifts[3], -config.slide_drop_m, EXACT, "the lowest camera")
	check_eq(proxies.size(), 70, "hazards of the greybox course")
	check(boxes > proxies.size(), "the hazard on a schedule is measured along its way")
	for kind: StringName in [CollisionProxy.TAG_LOW, CollisionProxy.TAG_OVERHEAD,
			CollisionProxy.TAG_BLOCKS, CourseVisuals.KIND_GAP, CourseVisuals.KIND_MOVING]:
		check(kinds.get(kind, 0) > 0, "the course has a hazard of the kind %s" % kind)
	check(outside.is_empty(), "hazards outside the frame: %s" % "; ".join(outside))
	check(worst_hazard >= 0.0, ("every hazard lies inside the frame 2 m and 27 m ahead from"
			+ " every pose: smallest margin %.4f over %d boxes") % [worst_hazard, boxes])
	check(worst_surface >= 0.0, ("the surface 10 m to 80 m ahead lies inside the frame from"
			+ " every pose: smallest margin %.4f") % worst_surface)


func test_the_damped_spring_is_the_closed_form_and_does_not_depend_on_the_frames() -> void:
	# After a step of the target by 1, a critically damped spring that was at rest stands at
	# 1 - (1 + rate * t) * exp(-rate * t) and moves with rate^2 * t * exp(-rate * t).
	for rate: float in [4.0, 10.0, 20.0]:
		for seconds: float in [0.004, 0.05, 0.5, 2.0]:
			var spring: DampedSpring = _stepped_spring()
			spring.follow(1.0, rate, seconds)
			var decay: float = exp(-rate * seconds)
			check_near(spring.position, 1.0 - (1.0 + rate * seconds) * decay, EXACT,
					"position after %s s at rate %s" % [seconds, rate])
			check_near(spring.speed, rate * rate * seconds * decay, EXACT,
					"speed after %s s at rate %s" % [seconds, rate])
	# One frame of half a second, or the same time in frames of any length.
	var whole: DampedSpring = _stepped_spring()
	whole.follow(1.0, 20.0, 0.5)
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = Kit.IRREGULAR_SEED
	var cut: DampedSpring = _stepped_spring()
	var left: float = 0.5
	var highest: float = 0.0
	var frames: int = 0
	while left > 0.0:
		var seconds: float = minf(left, Kit.next_interval(Kit.SEQUENCE_IRREGULAR, generator))
		cut.follow(1.0, 20.0, seconds)
		highest = maxf(highest, cut.position)
		left -= seconds
		frames += 1
	check(frames > 20, "the half second was cut into %d frames" % frames)
	check_near(cut.position, whole.position, EXACT, "position after irregular frames")
	check_near(cut.speed, whole.speed, 0.00000001, "speed after irregular frames")
	check(highest <= 1.0, "no overshoot: the value never passed the target (%s)" % highest)
	# A target that moves evenly: two half frames are one frame, and in the end the value
	# rests 2 * speed / rate behind it.
	var one: DampedSpring = DampedSpring.new()
	var two: DampedSpring = DampedSpring.new()
	one.follow(0.3, 10.0, 0.1)
	two.follow(0.15, 10.0, 0.05)
	two.follow(0.3, 10.0, 0.05)
	check_near(two.position, one.position, EXACT, "two half frames behind a moving target")
	check_near(two.speed, one.speed, EXACT, "speed after two half frames")
	var chaser: DampedSpring = DampedSpring.new()
	for index: int in 600:
		chaser.follow(3.0 * 0.01 * float(index + 1), 10.0, 0.01)
	check_near(chaser.target - chaser.position, 2.0 * 3.0 / 10.0, 0.000001,
			"lag behind a target that moves at 3 per second, rate 10")
	check_near(chaser.speed, 3.0, 0.000001, "speed behind that target")
	# Without time, or without a rate, nothing moves; `snap` puts the value at rest.
	var still: DampedSpring = _stepped_spring()
	for seconds: float in [0.0, -0.1, NAN, INF]:
		still.follow(1.0, 20.0, seconds)
		check(still.position == 0.0 and still.speed == 0.0, "a frame of %s s moves nothing"
				% seconds)
	still.follow(1.0, 0.0, 0.1)
	check_eq(still.position, 0.0, "a rate of zero moves nothing")
	chaser.snap(-2.0)
	check(chaser.position == -2.0 and chaser.speed == 0.0 and chaser.target == -2.0,
			"snap puts the value at rest on the target")


func test_the_view_projection_is_the_projection_of_the_camera_node() -> void:
	# A `FollowCamera` in a viewport of 1920x1080: where the engine says that a point lies in
	# its picture is where `ViewProjection` puts it.
	var config: FollowCameraConfig = Kit.load_config()
	var course: RaceCourse = RaceKit.load_course()
	var viewport: SubViewport = SubViewport.new()
	viewport.size = VIEW_SIZE
	_nodes.append(viewport)
	var camera: FollowCamera = FollowCamera.new()
	camera.avoidance_enabled = false
	camera.configure(config, course)
	viewport.add_child(camera)
	scene_tree().root.add_child(viewport)
	camera.current = true
	camera.follow_states(_state(RACER_S, 2.2), _state(RACER_S, 2.2), 1.0, 1.0 / 60.0, 0.0)
	check_eq(camera.keep_aspect, Camera3D.KEEP_HEIGHT, "the field of view is the vertical one")
	check_near(camera.fov, config.vertical_fov_degrees, TOLERANCE, "field of view of the node")
	check(camera.global_transform.is_equal_approx(camera.get_model().get_transform()),
			"the node stands where its model stands")
	var size: Vector2 = viewport.get_visible_rect().size
	if not check_eq(size, Vector2(VIEW_SIZE), "size of the viewport of the camera"):
		return
	var aspect: float = size.x / size.y
	var points: Dictionary[String, Vector3] = {
		"the feet of the racer": course.to_world(0, RACER_S, 2.2, 0.0),
		"the head of the racer": course.to_world(0, RACER_S, 2.2, 1.8),
		"the surface 10 m ahead at the left edge": course.to_world(0, RACER_S + 10.0, -5.5, 0.0),
		"the surface 80 m ahead at the right edge": course.to_world(0, RACER_S + 80.0, 5.5, 0.0),
		"a blocker corner 2 m ahead": course.to_world(0, RACER_S + 2.0, -5.4, 3.0),
		"a point outside the picture": course.to_world(0, RACER_S + 1.0, 12.0, 6.0),
	}
	for what: String in points:
		var pixel: Vector2 = camera.unproject_position(points[what])
		var placed: Vector3 = ViewProjection.place_from(camera.global_transform, camera.fov,
				aspect, points[what])
		check(placed.z > 0.0 and not camera.is_position_behind(points[what]),
				"%s lies in front of the camera" % what)
		check(absf(pixel.x - placed.x * size.x) <= PIXEL_TOLERANCE
				and absf(pixel.y - placed.y * size.y) <= PIXEL_TOLERANCE,
				"%s: the engine puts it at pixel %s, ViewProjection at %s" % [what, pixel,
				Vector2(placed.x * size.x, placed.y * size.y)])
	var behind: Vector3 = course.to_world(0, RACER_S - 20.0, 0.0, 1.0)
	check(camera.is_position_behind(behind), "the engine: a point behind the camera")
	var placed_behind: Vector3 = ViewProjection.place_from(camera.global_transform, camera.fov,
			aspect, behind)
	check(placed_behind.z <= 0.0 and placed_behind.x == ViewProjection.BEHIND
			and not ViewProjection.is_inside(placed_behind), "ViewProjection: the same point")


func test_place_bounds_edge_margins_and_the_horizon_agree_with_place() -> void:
	var camera_transform: Transform3D = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-20.0)),
			Vector3(1.0, 4.0, 2.0))
	var view: Transform3D = ViewProjection.view_of(camera_transform)
	var tan_half_fov: float = ViewProjection.tan_half(62.0)
	check_near(tan_half_fov, tan(deg_to_rad(31.0)), EXACT, "tangent of half the field of view")
	var points: PackedVector3Array = PackedVector3Array([
		Vector3(0.0, 0.0, -8.0), Vector3(3.0, 1.8, -6.0), Vector3(-5.5, 0.0, -30.0),
		Vector3(5.5, 3.0, -12.0), Vector3(1.0, 0.5, -80.0),
	])
	var left: float = INF
	var right: float = -INF
	var top: float = INF
	var bottom: float = -INF
	for point: Vector3 in points:
		var placed: Vector3 = ViewProjection.place(view, tan_half_fov, Kit.ASPECT, point)
		check(placed.z > 0.0, "%s lies in front of the camera" % point)
		check(placed.is_equal_approx(ViewProjection.place_from(camera_transform, 62.0,
				Kit.ASPECT, point)), "place_from is place for %s" % point)
		left = minf(left, placed.x)
		right = maxf(right, placed.x)
		top = minf(top, placed.y)
		bottom = maxf(bottom, placed.y)
	var bounds: Rect2 = ViewProjection.place_bounds(view, tan_half_fov, Kit.ASPECT, points)
	check(bounds.is_equal_approx(Rect2(left, top, right - left, bottom - top)),
			"the bounds %s hold the places of the points" % bounds)
	var margins: Vector2 = ViewProjection.edge_margins(bounds)
	check_near(margins.x, minf(left, 1.0 - right), TOLERANCE, "margin from the left or right")
	check_near(margins.y, minf(top, 1.0 - bottom), TOLERANCE, "margin from the top or bottom")
	check(margins.x > 0.0 and margins.y > 0.0, "every point of the list lies inside: %s" % margins)
	# One point beside the picture: the margin to the side says by how much.
	points.append(Vector3(40.0, 0.0, -10.0))
	var beside: Vector3 = ViewProjection.place(view, tan_half_fov, Kit.ASPECT, points[5])
	var wide: Vector2 = ViewProjection.edge_margins(ViewProjection.place_bounds(view,
			tan_half_fov, Kit.ASPECT, points))
	check(beside.x > 1.0 and not ViewProjection.is_inside(beside), "a point beside the picture")
	check_near(wide.x, 1.0 - beside.x, TOLERANCE, "the margin of a point outside is negative")
	check_near(wide.y, margins.y, TOLERANCE, "its margin from the top and bottom is not")
	# One point behind the camera: no rectangle, and a margin that no test can pass.
	points.append(Vector3(0.0, 4.0, 10.0))
	var none: Vector2 = ViewProjection.edge_margins(ViewProjection.place_bounds(view,
			tan_half_fov, Kit.ASPECT, points))
	check(none.x == -INF and none.y == -INF, "margins with a point behind the camera: %s" % none)
	# `is_inside` with and without margins.
	check(ViewProjection.is_inside(Vector3(0.5, 0.5, 1.0)), "the centre is inside")
	check(ViewProjection.is_inside(Vector3(0.0, 1.0, 1.0)), "the edge counts as inside")
	check(not ViewProjection.is_inside(Vector3(1.01, 0.5, 1.0)), "right of the picture")
	check(not ViewProjection.is_inside(Vector3(0.5, -0.01, 1.0)), "above the picture")
	check(not ViewProjection.is_inside(Vector3(0.5, 0.5, 0.0)), "not in front of the camera")
	check(ViewProjection.is_inside(Vector3(0.2, 0.9, 1.0), 0.1, 0.1), "inside the margins")
	check(not ViewProjection.is_inside(Vector3(0.05, 0.5, 1.0), 0.1, 0.0), "in the side margin")
	check(not ViewProjection.is_inside(Vector3(0.5, 0.95, 1.0), 0.0, 0.1), "in the low margin")
	# The horizon: where a point of a level surface lies that is very far ahead.
	var far: Vector3 = ViewProjection.place(view, tan_half_fov, Kit.ASPECT,
			Vector3(1.0, 0.0, -1000000.0))
	check_near(far.y, ViewProjection.horizon_y(20.0, 62.0), 0.00001, "y share of the horizon")
	check_near(ViewProjection.horizon_y(0.0, 62.0), 0.5, EXACT, "a level camera")


## A racer that runs on the ground of route 0.
func _state(s: float, lateral: float) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.s = s
	motion.lateral = lateral
	return motion


## A spring at rest at 0 whose target has just been put to 1.
func _stepped_spring() -> DampedSpring:
	var spring: DampedSpring = DampedSpring.new()
	spring.snap(0.0)
	spring.target = 1.0
	return spring
