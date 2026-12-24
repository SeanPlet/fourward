extends "res://tests/harness/suite.gd"
## V6 of docs/plans/PHASE_01.md section 4.3: with collision avoidance on, the camera is never
## inside tier A geometry of the test fixtures. The suite puts the camera node (`FollowCamera`)
## into the scene tree with three colliders on the physics layer that it avoids, and steps
## frames; every frame makes the Jolt queries of the camera, and the suite asks Jolt again
## whether a sphere around the camera touches anything.
##
## The fixtures, beside and above a racer that runs in the outer right lane:
## - a wall beside the track, flush with its edge: the camera never comes near it, and it
##   must not move the camera at all;
## - a wall that stands in the lane beside the racer: the rest place of the camera lies
##   inside it;
## - an overhead structure across the track whose underside is lower than the camera stands.
## A control run with the avoidance switched off shows that the camera does go through the
## last two, so the fixtures test what they are meant to test.
##
## "Never inside" is measured twice, per frame: the distance from the camera to every fixture
## box, computed from the boxes, must be at least `FREE_RADIUS_M`, a sphere that holds the near
## plane of the camera; and a Jolt sphere of that radius at the camera must touch no collider.
## Rule R8: these queries serve the presentation. The simulation has no part in this suite.

const Kit := preload("res://tests/camera/camera_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const EDGE_WALL: String = "the wall beside the track"
const LANE_WALL: String = "the wall in the lane beside the racer"
const OVERHEAD: String = "the overhead structure"
## The fixture boxes in track-local metres: along the route, from its centreline, above it.
const FIXTURES: Array[Dictionary] = [
	{"name": EDGE_WALL, "s": Vector2(10.0, 30.0), "lateral": Vector2(5.5, 6.1),
		"height": Vector2(0.0, 6.0)},
	{"name": LANE_WALL, "s": Vector2(50.0, 65.0), "lateral": Vector2(1.1, 3.3),
		"height": Vector2(0.0, 6.0)},
	{"name": OVERHEAD, "s": Vector2(105.0, 109.0), "lateral": Vector2(-6.1, 6.1),
		"height": Vector2(3.4, 6.0)},
]
## The racer runs in this lane from the start of the route to `RUN_END_S`.
const RACER_LANE: int = 4
const RUN_END_S: float = 150.0
## Up to here along the route only the wall beside the track is near the camera.
const EDGE_ZONE_END_S: float = 45.0
## The sphere around the camera that must stay free. It holds the near plane of the camera
## at every aspect ratio up to 21:9, and it is smaller than the sphere that the avoidance
## keeps free (`avoidance_radius_m`), so the rounding of a query cannot fail the test.
const FREE_RADIUS_M: float = 0.2
const WIDEST_ASPECT: float = 2560.0 / 1080.0
## How far the two measurements of "inside" may disagree near the surface of a box.
const AGREEMENT_M: float = 0.05
const TOLERANCE: float = 0.0001
const PHYSICS_FRAMES: int = 2

var _config: FollowCameraConfig = null
var _course: RaceCourse = null
var _tick: float = 0.0
var _root: Node3D = null
var _camera: FollowCamera = null
var _boxes: Dictionary[String, AABB] = {}
var _shell: GameManager = null


## What one run of the racer past the fixtures shows.
class Run extends RefCounted:
	var frames: int = 0
	## Frames in which the free sphere of the camera reached into a box, per fixture, from the
	## boxes; and frames in which the Jolt sphere touched a collider.
	var inside: Dictionary[String, int] = {}
	var touching_frames: int = 0
	## Frames in which the two disagree by more than `AGREEMENT_M`.
	var disagreements: int = 0
	var nearest_m: float = INF
	## The smallest share of the avoidance: while only the wall beside the track is near, and
	## over the whole run; and the share in the last frame.
	var edge_zone_share: float = INF
	var smallest_share: float = INF
	var last_share: float = 0.0
	## The largest distance of the camera from the line between the focus point and the place
	## that the model wants, and frames in which the camera did not look where the model looks.
	var off_line_m: float = 0.0
	var turned_frames: int = 0


func get_timeout_msec() -> int:
	return 20000


func tear_down() -> void:
	if _root != null:
		_root.free()
		_root = null
	if _shell != null:
		_shell.free()
		_shell = null


func test_v6_the_camera_is_never_inside_a_fixture_while_the_racer_runs_past() -> void:
	await _build()
	var total_frames: int = 0
	for speed: float in Kit.SPEEDS:
		for sequence: String in Kit.SEQUENCES:
			var run: Run = _run(speed, sequence, true)
			var note: String = "%s m/s, %s" % [speed, sequence]
			total_frames += run.frames
			check(run.frames > 100, "%s: %d frames" % [note, run.frames])
			for fixture: String in _boxes:
				check_eq(run.inside[fixture], 0, "%s: frames with the camera inside %s"
						% [note, fixture])
			check_eq(run.touching_frames, 0, "%s: frames in which Jolt finds a collider at the"
					% note + " camera")
			check(run.nearest_m >= FREE_RADIUS_M, "%s: the camera keeps %.3f m from every box"
					% [note, run.nearest_m])
			check_eq(run.edge_zone_share, 1.0, "%s: share beside the wall at the track edge"
					% note)
			check(run.smallest_share < 0.9 and run.smallest_share > 0.2,
					"%s: the avoidance pulled the camera in to the share %.3f"
					% [note, run.smallest_share])
			check(run.last_share > 0.99, "%s: the camera is back at its distance in the end: %.4f"
					% [note, run.last_share])
			check(run.off_line_m <= TOLERANCE, ("%s: the camera stays on the line from the"
					+ " racer to its rest place (%.6f m off)") % [note, run.off_line_m])
			check_eq(run.turned_frames, 0, "%s: frames with another direction of view" % note)
	check(total_frames > 5000, "frames stepped with Jolt queries: %d" % total_frames)


func test_without_the_avoidance_the_camera_goes_through_two_of_the_fixtures() -> void:
	await _build()
	for speed: float in Kit.SPEEDS:
		var run: Run = _run(speed, Kit.SEQUENCE_60, false)
		var note: String = "avoidance off, %s m/s" % speed
		check_eq(run.inside[EDGE_WALL], 0, "%s: frames inside %s" % [note, EDGE_WALL])
		check(run.inside[LANE_WALL] > 10, "%s: %d frames inside %s"
				% [note, run.inside[LANE_WALL], LANE_WALL])
		check(run.inside[OVERHEAD] > 3, "%s: %d frames inside %s"
				% [note, run.inside[OVERHEAD], OVERHEAD])
		check(run.touching_frames > 13, "%s: Jolt finds a collider at the camera in %d frames"
				% [note, run.touching_frames])
		check_eq(run.disagreements, 0, "%s: frames in which Jolt and the boxes disagree" % note)
		check_eq(run.smallest_share, 1.0, "%s: no query moved the camera" % note)
		check(run.off_line_m <= TOLERANCE, "%s: the camera stands where its model stands" % note)


func test_the_share_drops_at_once_returns_with_its_rate_and_a_cut_takes_the_free_place() -> void:
	await _build()
	var avoidance: FollowCameraAvoidance = FollowCameraAvoidance.new(_config)
	var space: PhysicsDirectSpaceState3D = _camera.get_world_3d().direct_space_state
	var lateral: float = _course.lane_center(RACER_LANE)
	# A line under the open sky, and a line that the overhead structure crosses.
	var free_focus: Vector3 = _course.to_world(0, 90.0, lateral, 1.5)
	var free_wanted: Vector3 = _course.to_world(0, 82.8, lateral, 4.5)
	var focus: Vector3 = _course.to_world(0, 111.0, lateral, 1.5)
	var wanted: Vector3 = _course.to_world(0, 103.8, lateral, 4.5)
	check_eq(avoidance.get_share(), 1.0, "share before the first query")
	check(avoidance.resolve(space, free_focus, free_wanted, 0.1, false).is_equal_approx(
			free_wanted), "nothing in the way: the camera stands where it wants to")
	check_eq(avoidance.get_free_share(), 1.0, "free share of an open line")
	var held: Vector3 = avoidance.resolve(space, focus, wanted, 0.0, false)
	var blocked: float = avoidance.get_share()
	check(blocked > 0.4 and blocked < 0.6, "the structure cuts the line at the share %.3f"
			% blocked)
	check_eq(blocked, avoidance.get_free_share(), "the share drops to the free share at once")
	check(held.is_equal_approx(focus + (wanted - focus) * blocked), "the place on the line")
	check(held.y + _config.avoidance_radius_m <= 3.4 + 0.05,
			"the camera stays under the structure: %.3f m high" % held.y)
	# The line is free again: the camera moves out with `avoidance_release_rate`.
	avoidance.resolve(space, free_focus, free_wanted, 0.1, false)
	var wanted_share: float = 1.0 - (1.0 - blocked) * exp(-_config.avoidance_release_rate * 0.1)
	check_near(avoidance.get_share(), wanted_share, 0.000001, "share 0.1 s after the release")
	check_eq(avoidance.get_free_share(), 1.0, "free share after the release")
	for seconds: float in [0.0, -1.0, NAN, INF]:
		avoidance.resolve(space, free_focus, free_wanted, seconds, false)
	check_near(avoidance.get_share(), wanted_share, 0.000001,
			"a frame without a usable time does not move the camera out")
	avoidance.resolve(space, free_focus, free_wanted, 0.0, true)
	check_eq(avoidance.get_share(), 1.0, "a cut takes the free place at once")
	avoidance.resolve(space, focus, wanted, 0.0, false)
	avoidance.reset()
	check(avoidance.get_share() == 1.0 and avoidance.get_free_share() == 1.0,
			"a reset forgets the obstacle")
	# A focus point that lies inside a collider: the answer is still a place on the line.
	var inside: Vector3 = _course.to_world(0, 57.0, 2.2, 1.5)
	var answer: Vector3 = avoidance.resolve(space, inside, inside + Vector3(0.0, 3.0, 7.2), 0.0,
			false)
	check(answer.is_finite() and avoidance.get_share() >= 0.0 and avoidance.get_share() <= 1.0,
			"a focus point inside a collider gives the share %s" % avoidance.get_share())


func test_the_free_sphere_holds_the_near_plane_and_lies_inside_the_avoidance_sphere() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var half_height: float = FollowCamera.NEAR_M * ViewProjection.tan_half(
			config.vertical_fov_degrees)
	for aspect: float in [Kit.ASPECT, WIDEST_ASPECT]:
		var corner: float = Vector3(half_height * aspect, half_height, FollowCamera.NEAR_M).length()
		check(corner < FREE_RADIUS_M, "at the aspect ratio %.3f the corners of the near plane"
				% aspect + " lie %.4f m from the camera" % corner)
	check(FREE_RADIUS_M < config.avoidance_radius_m, "the avoidance keeps %s m free"
			% config.avoidance_radius_m)


func test_a_camera_outside_the_tree_or_without_a_model_makes_no_query() -> void:
	var config: FollowCameraConfig = Kit.load_config()
	var course: RaceCourse = RaceKit.load_course()
	var camera: FollowCamera = FollowCamera.new()
	camera.follow_states(_state(10.0), _state(10.2), 0.5, 1.0 / 60.0, 1.0 / 60.0)
	check(camera.transform.is_equal_approx(Transform3D.IDENTITY),
			"a camera that was not configured stays where it is")
	check_null(camera.get_model(), "model before configure")
	check_null(camera.get_avoidance(), "avoidance before configure")
	camera.reset()
	camera.reduced_motion = true
	camera.configure(config, course)
	check(camera.get_model().reduced_motion, "the flag reaches a model that is made later")
	camera.reduced_motion = false
	check(not camera.get_model().reduced_motion, "and a model that exists")
	check(camera.avoidance_enabled, "the avoidance is on by default")
	camera.follow_states(_state(10.0), _state(10.2), 0.5, 1.0 / 60.0, 1.0 / 60.0)
	check(camera.transform.is_equal_approx(camera.get_model().get_transform()),
			"outside the tree the camera stands where its model stands")
	check_eq(camera.get_avoidance().get_share(), 1.0, "share without a query")
	check_near(camera.fov, config.vertical_fov_degrees, TOLERANCE, "field of view of the node")
	check_eq(camera.get_config(), config, "config of the node")
	camera.free()


func test_the_camera_of_the_race_screen_asks_jolt_and_passes_under_the_gates() -> void:
	# The real race screen: the gates of the greybox course are its tier A colliders. The
	# camera passes under their beams with its full distance; a camera that is made to stand
	# as high as a beam is pulled in, which shows that the camera of the screen makes the query.
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	_shell = scene.instantiate() as GameManager
	_shell.user_args = UserArgs.new()
	_shell.embedded = true
	_shell.debug_build_check = func() -> bool: return false
	scene_tree().root.add_child(_shell)
	var screen: RaceScreen = _shell.get_race_screen()
	if not check_not_null(screen, "the shell shows the race screen"):
		return
	screen.get_driver().auto_advance = false
	for frame: int in PHYSICS_FRAMES:
		await scene_tree().physics_frame
	var course: RaceCourse = screen.get_course()
	var camera: FollowCamera = screen.get_camera()
	var gate_s: float = course.checkpoints[0]
	var beam: Vector3 = course.to_world(0, gate_s, 0.0, CourseVisuals.GATE_CLEARANCE_M
			+ 0.5 * CourseVisuals.GATE_BEAM_M)
	var point: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
	point.position = beam
	point.collision_mask = camera.get_config().collision_mask
	var found: Array[Dictionary] = camera.get_world_3d().direct_space_state.intersect_point(point)
	if check_eq(found.size(), 1, "colliders that Jolt finds in the beam of the first gate"):
		check(found[0]["collider"] == screen.get_visuals().collider_body(),
				"the collider is the body of the course visuals")
	check(camera.avoidance_enabled, "the avoidance of the screen camera is on")
	var tick: float = screen.get_simulation_config().tick_seconds()
	var smallest: float = _pass_gate(camera, gate_s, tick)
	check_eq(smallest, 1.0, "share of the screen camera under the beam of the first gate")
	var high: FollowCameraConfig = camera.get_config().duplicate() as FollowCameraConfig
	high.height_above_m = CourseVisuals.GATE_CLEARANCE_M + 0.5 * CourseVisuals.GATE_BEAM_M
	camera.configure(high, course)
	smallest = _pass_gate(camera, gate_s, tick)
	check(smallest < 0.95, "a camera at the height of the beam is pulled in to the share %.3f"
			% smallest)


## The smallest share of the avoidance while a racer runs through a gate in the middle lane.
func _pass_gate(camera: FollowCamera, gate_s: float, tick: float) -> float:
	var smallest: float = INF
	var step: float = 12.0 * tick
	var s: float = gate_s - 5.0
	camera.reset()
	while s < gate_s + 20.0:
		camera.follow_states(_state(s), _state(s + step), 1.0, tick, tick)
		smallest = minf(smallest, camera.get_avoidance().get_share())
		s += step
	return smallest


## Builds the fixtures and the camera in the scene tree and lets Jolt take them in.
func _build() -> void:
	_config = Kit.load_config()
	_course = RaceKit.load_course()
	_tick = RaceKit.load_simulation().tick_seconds()
	_root = Node3D.new()
	scene_tree().root.add_child(_root)
	for fixture: Dictionary in FIXTURES:
		var along: Vector2 = fixture["s"]
		var across: Vector2 = fixture["lateral"]
		var up: Vector2 = fixture["height"]
		var s_mid: float = 0.5 * (along.x + along.y)
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = Vector3(across.y - across.x, up.y - up.x, along.y - along.x)
		var collider: CollisionShape3D = CollisionShape3D.new()
		collider.shape = shape
		var body: StaticBody3D = StaticBody3D.new()
		body.collision_layer = _config.collision_mask
		body.collision_mask = 0
		body.add_child(collider)
		body.transform = Transform3D(_course.centerline_transform(0, s_mid).basis,
				_course.to_world(0, s_mid, 0.5 * (across.x + across.y), 0.5 * (up.x + up.y)))
		_root.add_child(body)
		_boxes[str(fixture["name"])] = body.transform * AABB(-0.5 * shape.size, shape.size)
	_camera = FollowCamera.new()
	_camera.configure(_config, _course)
	_root.add_child(_camera)
	for frame: int in PHYSICS_FRAMES:
		await scene_tree().physics_frame


## One run of the racer from the start of the route to `RUN_END_S` at a speed, drawn with a
## frame sequence and the arithmetic of the simulation driver.
func _run(speed: float, sequence: String, avoidance_on: bool) -> Run:
	var run: Run = Run.new()
	for fixture: String in _boxes:
		run.inside[fixture] = 0
	_camera.avoidance_enabled = avoidance_on
	_camera.reset()
	var model: FollowCameraModel = _camera.get_model()
	var avoidance: FollowCameraAvoidance = _camera.get_avoidance()
	var space: PhysicsDirectSpaceState3D = _camera.get_world_3d().direct_space_state
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = FREE_RADIUS_M
	var probe: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	probe.shape = sphere
	probe.collision_mask = _config.collision_mask
	var lateral: float = _course.lane_center(RACER_LANE)
	var previous: MotionState = _state(0.0)
	var current: MotionState = _state(0.0)
	previous.lateral = lateral
	current.lateral = lateral
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = Kit.IRREGULAR_SEED
	var accumulator: float = 0.0
	var tick: int = 1
	var delta: float = 0.0
	while true:
		previous.s = float(tick - 1) * _tick * speed
		current.s = float(tick) * _tick * speed
		if current.s > RUN_END_S:
			break
		_camera.follow_states(previous, current, clampf(accumulator / _tick, 0.0, 1.0), _tick,
				delta)
		var place: Vector3 = _camera.global_position
		var nearest: float = INF
		for fixture: String in _boxes:
			var box: AABB = _boxes[fixture]
			var distance: float = place.distance_to(place.clamp(box.position, box.end))
			nearest = minf(nearest, distance)
			if distance < FREE_RADIUS_M:
				run.inside[fixture] += 1
		probe.transform = Transform3D(Basis.IDENTITY, place)
		var touching: bool = not space.intersect_shape(probe, 1).is_empty()
		if touching:
			run.touching_frames += 1
		if ((touching and nearest > FREE_RADIUS_M + AGREEMENT_M)
				or (not touching and nearest < FREE_RADIUS_M - AGREEMENT_M)):
			run.disagreements += 1
		var share: float = avoidance.get_share()
		var wanted: Transform3D = model.get_transform()
		var focus: Vector3 = model.get_focus_point()
		run.off_line_m = maxf(run.off_line_m, place.distance_to(focus + (wanted.origin - focus)
				* share))
		if not _camera.global_transform.basis.is_equal_approx(wanted.basis):
			run.turned_frames += 1
		run.frames += 1
		run.nearest_m = minf(run.nearest_m, nearest)
		run.smallest_share = minf(run.smallest_share, share)
		run.last_share = share
		if current.s < EDGE_ZONE_END_S:
			run.edge_zone_share = minf(run.edge_zone_share, share)
		delta = Kit.next_interval(sequence, generator)
		accumulator += delta
		var due: int = floori(accumulator / _tick + SimulationDriver.TICK_EPSILON)
		accumulator = maxf(0.0, accumulator - float(due) * _tick)
		tick += due
	return run


## A racer that runs on the ground of route 0, on its centreline.
func _state(s: float) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.s = s
	return motion
