extends "res://tests/harness/suite.gd"
## The view criteria V1 to V7 of docs/plans/PHASE_01.md section 4.3 on the Phase 03 course (task
## 03-route-visuals-camera; TD-063; MASTER 6: the camera "smoothly follows curves and branches";
## 03: "track visibility at max boost"): on the U05 S-curve, the forks, the rails of the elevated
## branch, the merges, the drop of R04 and the F01 swing, at 12 and 18 m/s, with the frame
## intervals 1/60, 1/120 and 1/165 s and the seeded irregular sequence of
## tests/camera/camera_kit.gd; V2, V5 and V7 also while a boost and an Overdrive widen the view.
## V7 measures the standing hazards of the course: every window whose states have a hazard ahead
## must have frames that measured one, and every line in every sequence and schedule must have
## some (as tests/camera/test_stable_view.gd on the greybox course). A route change through a
## connector is no cut; the placement after the major hit of R04 still is one (KI-050). With the
## avoidance on, the camera touches no collider of the course and the avoidance never pulls it in
## (V6, KI-048). The lines, windows and measures are those of tests/camera/route_view_kit.gd.
##
## The default run records the technical line (V1: its pinned finish, both branches, no hit, its
## rails and every window; the hazard tables of V7 against the proxies of the course) and
## measures the placement at 12 m/s; V2, V5 and V7 on the lines, and every other sequence and
## criterion, are tests of the long run (`LONG_TESTS`; docs/TESTING_GUIDE.md section 5), because
## the default run has no room left (KI-066). The default run still shows what these lines cross
## on the fixture courses of tests/camera/test_route_camera.gd: a fork without a cut or a step, a
## rail landing and a drop without a step, and the place of the racer in the picture on a curve
## (V2).

const Kit := preload("res://tests/camera/camera_kit.gd")
const View := preload("res://tests/camera/route_view_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")

const LONG_TESTS: PackedStringArray = [
	"test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th",
	"test_v2_v5_and_v7_hold_on_every_window_at_12_and_18_mps_in_the_four_sequences",
	"test_v3_jumps_slides_and_lane_changes_of_the_windows_settle_as_on_the_straight",
	"test_v4_the_camera_path_does_not_depend_on_the_frame_interval_across_routes",
	"test_v2_v5_and_v7_hold_during_boost_and_overdrive_on_every_window",
	"test_v5_the_placement_cuts_once_at_both_speeds_in_the_four_sequences",
	"test_v6_with_the_avoidance_on_the_camera_touches_no_collider_and_is_never_pulled_in",
]
## V2 and V4 as in tests/camera/test_stable_view.gd (the limits of the plan).
const BAND_X_MIN: float = 0.35
const BAND_X_MAX: float = 0.65
const BAND_Y_MIN: float = 0.55
const BAND_Y_MAX: float = 0.85
const AIR_MARGIN: float = 0.1
const PATH_POSITION_M: float = 0.05
const PATH_ANGLE_DEGREES: float = 0.5
## V6 as in tests/camera/test_camera_avoidance.gd: the free sphere around the camera.
const FREE_RADIUS_M: float = 0.2
const PHYSICS_FRAMES: int = 2
## The node keeps its transform in single precision: a place this near to the model's is its place.
const SAME_PLACE_M: float = 0.0005
## The pins of the committed scripts at 60 ticks per second (tests/app/test_scripted_race_runs.gd,
## tests/track_generation/test_route_runs.gd): the tick of the finish.
const FINISH_TICKS: Dictionary[String, int] = {View.TECHNICAL: 3386, View.SAFE: 3594}

var _root: Node3D = null


func get_timeout_msec() -> int:
	return 120000


func tear_down() -> void:
	if _root != null:
		_root.free()
		_root = null


func test_v1_the_camera_of_the_phase03_course_is_the_data_and_the_lines_are_the_runs() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	check(config.distance_behind_m >= 7.0 and config.distance_behind_m <= 9.0
			and config.height_above_m >= 4.0 and config.height_above_m <= 5.0
			and config.vertical_fov_degrees >= 60.0 and config.vertical_fov_degrees <= 65.0
			and config.pitch_down_degrees >= 15.0 and config.pitch_down_degrees <= 22.0,
			"the four values of MASTER 6 lie in their ranges: %s m, %s m, %s and %s degrees"
			% [config.distance_behind_m, config.height_above_m, config.vertical_fov_degrees,
			config.pitch_down_degrees])
	check_eq(View.moving_hazards(), 0, "the Phase 03 course has no moving hazard")
	var technical: Kit.Recording = View.line(View.TECHNICAL)
	check_eq(technical.problems, PackedStringArray(), "the technical line")
	var facts: Dictionary = View.line_facts(View.TECHNICAL)
	check_eq(facts.get("finish_tick", -1), FINISH_TICKS[View.TECHNICAL],
			"the technical line finishes at its pinned tick")
	check_eq(facts.get("routes", PackedInt32Array()), PackedInt32Array([0, 1, 0, 2, 0]),
			"it takes both branches")
	check_eq(facts.get("hits", -1), 0, "it is hit nowhere")
	check(int(facts.get("grinds", 0)) >= 2, "it rides the rails: %s grind starts"
			% facts.get("grinds", 0))
	for window: Array in View.TECHNICAL_WINDOWS:
		check(technical.windows.has(window[0]), "the technical line has the window %s" % window[0])
	# V7 reads the standing hazards of every route: its tables hold each of them by its near face.
	var expected: Dictionary[int, PackedFloat64Array] = {}
	for route: int in View.course().route_count():
		expected[route] = PackedFloat64Array()
	for proxy: CollisionProxy in View.course().build_proxies():
		if proxy.schedule == null:
			var faces: PackedFloat64Array = expected[proxy.route_id]
			faces.append(proxy.s_min)
			expected[proxy.route_id] = faces
	for route: int in expected:
		var faces: PackedFloat64Array = expected[route]
		faces.sort()
		var kept: PackedFloat64Array = View.hazard_places(route)
		check(faces.size() > 0 and kept == faces,
				("route %d: the hazard table of V7 holds %d near faces, the route %d standing"
				+ " proxies") % [route, kept.size(), faces.size()])


func test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th() -> void:
	var hazard_frames: int = 0
	for window: Array in View.TECHNICAL_WINDOWS:
		hazard_frames += _check_view(View.TECHNICAL, window[0], Kit.SEQUENCE_60, "").hazard_frames
	check(hazard_frames > 0, "%s, %s: frames with a hazard ahead" % [View.TECHNICAL,
			Kit.SEQUENCE_60])


func test_the_placement_at_the_major_blocker_still_cuts_at_12_mps() -> void:
	_check_placement(View.PLACEMENT_12, Kit.SEQUENCE_60)


func test_v2_v5_and_v7_hold_on_every_window_at_12_and_18_mps_in_the_four_sequences() -> void:
	for name: String in View.LINES:
		var source: Kit.Recording = View.line(name)
		if not check_eq(source.problems, PackedStringArray(), "%s: the line" % name):
			continue
		# Every window of the course has standing hazards ahead of its states (V7 is measured).
		for window: Array in View.windows_of(name):
			check(View.hazard_states(name, window[0]) > 0, "%s, %s: %d states with a hazard ahead"
					% [name, window[0], View.hazard_states(name, window[0])])
		for sequence: String in Kit.SEQUENCES:
			var hazard_frames: int = 0
			for window: Array in View.windows_of(name):
				hazard_frames += _check_view(name, window[0], sequence, "").hazard_frames
			check(hazard_frames > 0, "%s, %s: frames with a hazard ahead" % [name, sequence])
	for name: String in [View.SAFE, View.SAFE_CAP, View.TECHNICAL_CAP]:
		var facts: Dictionary = View.line_facts(name)
		check_eq(facts.get("hits", -1), 0, "%s: it is hit nowhere" % name)
		if FINISH_TICKS.has(name):
			check_eq(facts.get("finish_tick", -1), FINISH_TICKS[name], "%s: finish tick" % name)
	check_eq(View.line_facts(View.TECHNICAL_CAP).get("routes", PackedInt32Array()),
			PackedInt32Array([0, 1, 0, 2, 0]), "the technical line at 18 m/s takes both branches")


func test_v3_jumps_slides_and_lane_changes_of_the_windows_settle_as_on_the_straight() -> void:
	var counts: Dictionary[String, int] = {"jumps": 0, "landings": 0, "slides": 0, "lanes": 0}
	for name: String in View.LINES:
		for window: Array in View.windows_of(name):
			for sequence: String in Kit.SEQUENCES:
				var note: String = "%s, %s, %s" % [name, window[0], sequence]
				var motion: View.RouteMotion = View.measure_motion(View.replay(name, window[0],
						sequence))
				counts["jumps"] += motion.jumps
				counts["landings"] += motion.landings
				counts["slides"] += motion.slides
				counts["lanes"] += motion.lane_changes
				check(motion.jump_share <= View.JUMP_SHARE_LIMIT + View.LIMIT_EPSILON,
						"%s: in %d jumps the camera rose by %.3f of the height of the racer"
						% [note, motion.jumps, motion.jump_share])
				check(motion.landing_overshoot <= View.LANDING_OVERSHOOT_M + View.LIMIT_EPSILON
						and motion.landing_rest <= Kit.SETTLED_M,
						"%s: %d landings: %.4f m below the rest, %.4f m from it after 0.5 s"
						% [note, motion.landings, motion.landing_overshoot, motion.landing_rest])
				check(motion.slide_change <= View.SLIDE_CHANGE_M + View.LIMIT_EPSILON,
						"%s: %d slides change the height by %.4f m" % [note, motion.slides,
						motion.slide_change])
				check(motion.lane_overshoot <= View.LANE_OVERSHOOT_M + View.LIMIT_EPSILON
						and motion.lane_rest <= Kit.SETTLED_M,
						"%s: %d lane changes: %.4f m past the place, %.4f m from it after 0.5 s"
						% [note, motion.lane_changes, motion.lane_overshoot, motion.lane_rest])
	check(counts["jumps"] > 0 and counts["landings"] > 0 and counts["slides"] > 0
			and counts["lanes"] > 0, "events measured in the windows: %s" % str(counts))


func test_v4_the_camera_path_does_not_depend_on_the_frame_interval_across_routes() -> void:
	for name: String in View.LINES:
		for window: Array in View.windows_of(name):
			var reference: Kit.Replay = View.replay(name, window[0], Kit.SEQUENCE_120)
			for sequence: String in Kit.SEQUENCES:
				if sequence == Kit.SEQUENCE_120:
					continue
				var facts: Kit.PathFacts = Kit._measure_path(View.replay(name, window[0],
						sequence), reference)
				check(facts.frames > 0 and facts.position_m <= PATH_POSITION_M
						and facts.angle_degrees <= PATH_ANGLE_DEGREES,
						"%s, %s, %s against 1/120 s: %.4f m (at %.3f s) and %.4f degrees, %d frames"
						% [name, window[0], sequence, facts.position_m, facts.worst_seconds,
						facts.angle_degrees, facts.frames])


## As in tests/camera/test_boost_view.gd, V2, V5 and V7 with the widening are measured in the
## frames of 1/60 s and of the irregular sequence.
func test_v2_v5_and_v7_hold_during_boost_and_overdrive_on_every_window() -> void:
	var widened: Dictionary[String, int] = {"ground": 0, "air": 0, "rail": 0, "overdrive": 0}
	for name: String in View.LINES:
		check(int(View.line_facts(name).get("boost_states", 0)) > 0 or name == View.SAFE
				or name == View.SAFE_CAP, "%s: the race boosts in %s states" % [name,
				View.line_facts(name).get("boost_states", 0)])
		for sequence: String in [Kit.SEQUENCE_60, Kit.SEQUENCE_IRREGULAR]:
			for schedule: String in View.SCHEDULES:
				var hazard_frames: int = 0
				for window: Array in View.windows_of(name):
					var facts: View.RouteView = _check_view(name, window[0], sequence, schedule)
					widened["ground"] += facts.widened_ground
					widened["air"] += facts.widened_air
					widened["rail"] += facts.widened_rail
					widened["overdrive"] += facts.widened_overdrive
					hazard_frames += facts.hazard_frames
				check(hazard_frames > 0, "%s, %s, %s: frames with a hazard ahead" % [name, sequence,
						schedule])
	check(widened["ground"] > 0 and widened["air"] > 0 and widened["rail"] > 0
			and widened["overdrive"] > 0, "widened frames measured: %s" % str(widened))


func test_v5_the_placement_cuts_once_at_both_speeds_in_the_four_sequences() -> void:
	for name: String in View.PLACEMENTS:
		for sequence: String in Kit.SEQUENCES:
			_check_placement(name, sequence)


func test_v6_with_the_avoidance_on_the_camera_touches_no_collider_and_is_never_pulled_in() -> void:
	var simulation: SimulationConfig = RaceKit.load_simulation()
	var config: FollowCameraConfig = Kit.load_config()
	_root = Node3D.new()
	scene_tree().root.add_child(_root)
	var visuals: CourseVisuals = CourseVisuals.new()
	_root.add_child(visuals)
	visuals.build(View.course(), simulation, View.previews())
	check(visuals.collider_points().size() > 0, "the course has %d colliders"
			% visuals.collider_points().size())
	var camera: FollowCamera = FollowCamera.new()
	camera.configure(config, View.course())
	_root.add_child(camera)
	for frame: int in PHYSICS_FRAMES:
		await scene_tree().physics_frame
	var space: PhysicsDirectSpaceState3D = camera.get_world_3d().direct_space_state
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = FREE_RADIUS_M
	var probe: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	probe.shape = sphere
	probe.collision_mask = config.collision_mask
	var total: int = 0
	for name: String in View.LINES:
		var source: Kit.Recording = View.line(name)
		for window: Array in View.windows_of(name):
			for sequence: String in Kit.SEQUENCES:
				var frames: Kit.Replay = View.replay(name, window[0], sequence)
				camera.reset()
				var touching: int = 0
				var smallest: float = INF
				var turned: int = 0
				var farthest: float = 0.0
				for index: int in frames.size():
					var tick: int = frames.ticks[index]
					var delta: float = 0.0 if index == 0 else (frames.times[index]
							- frames.times[index - 1])
					camera.follow_states(source.states[tick - 1], source.states[tick],
							frames.fractions[index], source.tick_seconds, delta)
					probe.transform = Transform3D(Basis.IDENTITY, camera.global_position)
					if not space.intersect_shape(probe, 1).is_empty():
						touching += 1
					smallest = minf(smallest, camera.get_avoidance().get_share())
					# Where the model of the node wants the camera: the avoidance moved it if not.
					var wanted: Transform3D = camera.get_model().get_transform()
					var off: float = camera.global_position.distance_to(wanted.origin)
					farthest = maxf(farthest, off)
					if off > SAME_PLACE_M or not camera.global_transform.basis.is_equal_approx(
							wanted.basis):
						turned += 1
				total += frames.size()
				var note: String = "%s, %s, %s" % [name, window[0], sequence]
				check_eq(touching, 0, "%s: frames in which Jolt finds a collider at the camera"
						% note)
				check_eq(smallest, 1.0, "%s: the smallest share of the avoidance (KI-048)" % note)
				check_eq(turned, 0, "%s: frames in which the camera is not where the model is"
						% note + " (largest distance %.6f m)" % farthest)
	check(total > 10000, "frames stepped with Jolt queries: %d" % total)


## V2, V5 and V7 on one replay; returns its facts.
func _check_view(name: String, window: String, sequence: String,
		schedule: String) -> View.RouteView:
	var note: String = "%s, %s, %s%s" % [name, window, sequence,
			"" if schedule == "" else ", " + schedule]
	var facts: View.RouteView = View.view(name, window, sequence, schedule)
	if not check(facts.frames > 0, "%s: frames" % note):
		return facts
	if facts.ground_frames > 0:
		check(facts.ground.position.x >= BAND_X_MIN and facts.ground.end.x <= BAND_X_MAX
				and facts.ground.position.y >= BAND_Y_MIN and facts.ground.end.y <= BAND_Y_MAX,
				"%s: on the ground the racer lies at x %.3f to %.3f and y %.3f to %.3f" % [note,
				facts.ground.position.x, facts.ground.end.x, facts.ground.position.y,
				facts.ground.end.y])
	if facts.rail_frames > 0:
		check(facts.rail.position.x >= BAND_X_MIN and facts.rail.end.x <= BAND_X_MAX
				and facts.rail.position.y >= BAND_Y_MIN and facts.rail.end.y <= BAND_Y_MAX,
				"%s: on a rail the racer lies at x %.3f to %.3f and y %.3f to %.3f" % [note,
				facts.rail.position.x, facts.rail.end.x, facts.rail.position.y, facts.rail.end.y])
	if facts.air_frames > 0:
		check(facts.air_margin >= AIR_MARGIN, "%s: in the air the racer keeps %.3f of the height"
				% [note, facts.air_margin] + " from the nearest edge")
	check_eq(facts.racer_outside_frames, 0, "%s: frames with the racer outside (margin %.3f)"
			% [note, facts.racer_margin])
	check(facts.surface_outside_frames == 0 and facts.hazard_outside_frames == 0,
			"%s: surface outside in %d frames (margin %.3f), hazards in %d of %d (margin %.3f)"
			% [note, facts.surface_outside_frames, facts.surface_margin,
			facts.hazard_outside_frames, facts.hazard_frames, facts.hazard_margin])
	# V7 is not vacuous: where the data puts a hazard ahead of a state, frames measured one.
	var ahead: int = View.hazard_states(name, window)
	if ahead > 0:
		check(facts.hazard_frames > 0 and facts.hazard_boxes >= facts.hazard_frames,
				"%s: %d states with a hazard ahead, %d frames and %d boxes measured" % [note, ahead,
				facts.hazard_frames, facts.hazard_boxes])
	check(facts.cut_frames == 0 and facts.step_frames == 0,
			"%s: %d cuts and %d steps in %d frames, %d across a connector (largest share %.3f)"
			% [note, facts.cut_frames, facts.step_frames, facts.frames, facts.route_change_frames,
			facts.step_share] + "; first problem: %s" % facts.first_problem)
	return facts


## The placement of one line in one sequence: the racer is inside the viewport in every frame,
## the camera cuts exactly once, in the first frame that draws the racer in the lane beside the
## blocker, and stands there at the share of the new place.
func _check_placement(name: String, sequence: String) -> void:
	var source: Kit.Recording = View.line(name)
	var note: String = "%s, %s" % [name, sequence]
	if not check_eq(source.problems, PackedStringArray(), "%s: the line" % note):
		return
	var facts: Dictionary = View.line_facts(name)
	check(absf(float(facts["placed_lateral"]) - float(facts["before_lateral"])) > Kit.PLACED_M,
			"%s: the racer is put sideways, from %s to %s m" % [note, facts["before_lateral"],
			facts["placed_lateral"]])
	var frames: Kit.Replay = View.replay(name, View.WINDOW_PLACEMENT, sequence)
	var view: View.RouteView = View.view(name, View.WINDOW_PLACEMENT, sequence)
	check_eq(view.racer_outside_frames, 0, "%s: frames with the racer outside (margin %.3f)"
			% [note, view.racer_margin])
	var placed: int = source.marks[Kit.MARK_MAJOR_END]
	if not check(view.cut_frames > 0 and view.first_cut > 0, "%s: %d cut frames" % [note,
			view.cut_frames]):
		return
	var cut_tick: int = frames.ticks[view.first_cut]
	check(cut_tick >= placed and frames.ticks[view.first_cut - 1] < placed,
			"%s: the cut is the first frame that draws the placement (tick %d of %d)" % [note,
			cut_tick, placed])
	# Every later frame of the same tick still draws the placement: the model calls it a cut
	# again, and the camera stands where the first one put it (tests/camera/test_stable_view.gd).
	check(view.last_cut - view.first_cut + 1 == view.cut_frames
			and frames.ticks[view.last_cut] == cut_tick,
			"%s: the %d cut frames draw one tick" % [note, view.cut_frames])
	check_near(frames.laterals[view.first_cut],
			source.states[cut_tick].lateral * frames.config.lateral_follow_share,
			Kit.STEP_EPSILON_M, "%s: the camera stands at the share of the new place" % note)
