extends "res://tests/harness/suite.gd"
## Proxy against mesh (docs/TECHNICAL_PLAN.md TD-004; task `01-playable-race-loop`): the greybox
## visuals of the course are built from the course data, and the bounds of the mesh of every
## hazard are the box of its collision proxy, so what is seen is what is hit. The box comes
## from a `HazardField` that the test builds itself from `RaceCourse.build_proxies`. The ramp
## and the marked drop of the launch (TD-050) are compared with the launch data in the same way.
##
## Tolerance: `TOLERANCE_M`. The meshes hold 32-bit numbers; at 720 m along the course one step
## of such a number is 0.00006 m.

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const CAMERA_CONFIG_PATH: String = "res://resources/camera/follow_camera_config.tres"
const TOLERANCE_M: float = 0.002
## The proposed rate and the recorded alternative (docs/TECHNICAL_PLAN.md TD-002 item 7).
const RATES: PackedInt32Array = [60, 120]
const ALL_KINDS: Array[StringName] = [
	CollisionProxy.TAG_LOW, CollisionProxy.TAG_OVERHEAD, CollisionProxy.TAG_BLOCKS,
	CourseVisuals.KIND_GAP, CourseVisuals.KIND_MOVING,
]

var _course: RaceCourse = null
var _config: SimulationConfig = null
var _proxies: Array[CollisionProxy] = []
var _field: HazardField = null
var _visuals: CourseVisuals = null


func tear_down() -> void:
	if _visuals != null:
		_visuals.free()
		_visuals = null


func test_the_straight_course_maps_track_local_to_world_as_the_comparison_assumes() -> void:
	_build(RATES[0])
	var world: Vector3 = _course.to_world(0, 10.0, 2.0, 3.0)
	check(world.is_equal_approx(Vector3(2.0, 3.0, -10.0)),
			"s 10, lateral 2, height 3 lies at x 2, y 3, z -10; got %s" % world)
	var far: Vector3 = _course.to_world(0, 700.0, -4.4, 0.0)
	check(far.is_equal_approx(Vector3(-4.4, 0.0, -700.0)), "the far end of the course: %s" % far)


func test_every_proxy_has_a_visual_whose_mesh_bounds_are_its_box() -> void:
	for rate: int in RATES:
		_build(rate)
		check_eq(_proxies.size(), 70, "proxies of the greybox course")
		check_eq(_visuals.proxy_count(), _proxies.size(), "visuals at %d Hz" % rate)
		var seen: Dictionary[StringName, int] = {}
		for index: int in _proxies.size():
			var proxy: CollisionProxy = _proxies[index]
			var kind: StringName = CourseVisuals.kind_of(proxy)
			seen[kind] = seen.get(kind, 0) + 1
			_check_bounds(index, 0, "%d Hz, proxy %d (%s)" % [rate, proxy.id, kind])
		for kind: StringName in ALL_KINDS:
			check(seen.get(kind, 0) > 0, "the course has a hazard of the kind %s" % kind)
		check_eq(seen.size(), ALL_KINDS.size(), "kinds of hazards")


func test_the_scheduled_blocker_has_the_box_of_its_proxy_along_its_schedule() -> void:
	for rate: int in RATES:
		_build(rate)
		var moving: int = 0
		for index: int in _proxies.size():
			var schedule: ProxySchedule = _proxies[index].schedule
			if schedule == null:
				continue
			moving += 1
			var start: int = schedule.start_tick(_config)
			var travel: int = schedule.travel_ticks(_config)
			check(travel >= 2, "the schedule lasts at least two ticks at %d Hz" % rate)
			check_ne(_field.box_at(index, start), _field.box_at(index, start + travel),
					"the box of proxy %d moves along its schedule" % _proxies[index].id)
			var ticks: PackedInt32Array = [
				0, start, start + travel / 2, start + travel, start + travel + travel / 2,
			]
			for tick: int in ticks:
				_visuals.set_race_tick(tick, tick, 0.0)
				_check_bounds(index, tick, "%d Hz, proxy %d at race tick %d"
						% [rate, _proxies[index].id, tick])
			# Between two ticks the visual lies between the two boxes.
			var half_way: int = start + travel / 2
			_visuals.set_race_tick(half_way, half_way + 1, 0.5)
			var before: PackedFloat64Array = _field.box_at(index, half_way)
			var after: PackedFloat64Array = _field.box_at(index, half_way + 1)
			var between: PackedFloat64Array = PackedFloat64Array()
			for bound: int in HazardField.BOUND_COUNT:
				between.append(0.5 * (before[bound] + after[bound]))
			_check_box(_visuals.proxy_node(_proxies[index].id), between, false,
					"%d Hz, half-way between two ticks" % rate)
		check(moving >= 1, "the course has a blocker on a schedule")


func test_each_kind_of_hazard_has_its_own_shape_and_colour() -> void:
	_build(RATES[0])
	var bounds: Dictionary[StringName, AABB] = {}
	var nodes: Dictionary[StringName, MeshInstance3D] = {}
	for proxy: CollisionProxy in _proxies:
		var kind: StringName = CourseVisuals.kind_of(proxy)
		if not nodes.has(kind):
			nodes[kind] = _visuals.proxy_node(proxy.id)
			bounds[kind] = _world_bounds(nodes[kind])
	if not check_eq(nodes.size(), ALL_KINDS.size(), "kinds with a visual"):
		return
	var colours: Dictionary[Color, StringName] = {}
	for kind: StringName in ALL_KINDS:
		var material: StandardMaterial3D = nodes[kind].mesh.surface_get_material(0)
		if check_not_null(material, "the visual of %s has a material" % kind):
			check(not colours.has(material.albedo_color), "%s has a colour of its own" % kind)
			colours[material.albedo_color] = kind
	var low: AABB = bounds[CollisionProxy.TAG_LOW]
	var overhead: AABB = bounds[CollisionProxy.TAG_OVERHEAD]
	var blocker: AABB = bounds[CollisionProxy.TAG_BLOCKS]
	var gap: AABB = bounds[CourseVisuals.KIND_GAP]
	check_near(low.position.y, 0.0, TOLERANCE_M, "a low barricade stands on the surface")
	check_near(blocker.position.y, 0.0, TOLERANCE_M, "a full blocker stands on the surface")
	check(low.end.y < 0.75 * blocker.end.y, "a low barricade is lower than a full blocker")
	check(overhead.position.y > low.end.y, "an overhead sign hangs above what a slide passes")
	check(gap.end.y <= TOLERANCE_M, "a gap is drawn below the surface")
	check(gap.position.y < -1.0, "a gap is drawn as a pit")
	check((nodes[CourseVisuals.KIND_GAP].mesh as BoxMesh).flip_faces, "a pit is seen from inside")
	var roof: MeshInstance3D = (nodes[CourseVisuals.KIND_MOVING].get_node_or_null(
			CourseVisuals.ROOF_NODE_NAME) as MeshInstance3D)
	if check_not_null(roof, "the blocker on a schedule has a gable"):
		check(roof.mesh is PrismMesh, "the gable is a prism")
	for kind: StringName in [CollisionProxy.TAG_LOW, CollisionProxy.TAG_OVERHEAD,
			CollisionProxy.TAG_BLOCKS, CourseVisuals.KIND_GAP]:
		check_eq(nodes[kind].get_child_count(), 0, "%s is one box" % kind)


func test_the_ground_and_the_gates_are_built_from_the_course_data() -> void:
	_build(RATES[0])
	check_eq(_visuals.get_course(), _course, "course of the visuals")
	check(_visuals.batch_size(CourseVisuals.BATCH_SURFACE) > 0, "surface boxes")
	check(_visuals.batch_size(CourseVisuals.BATCH_LINES) > 0, "lane line boxes")
	check(_visuals.batch_size(CourseVisuals.BATCH_EDGES) > 0, "edge boxes")
	check_eq(_visuals.batch_size(CourseVisuals.BATCH_START), 1, "start line")
	check(_course.checkpoints.size() >= 2, "the course has checkpoints")
	check_eq(_visuals.batch_size(CourseVisuals.BATCH_CHECKPOINTS), 4 * _course.checkpoints.size(),
			"two posts, a beam and a stripe per checkpoint")
	check_eq(_visuals.batch_size(CourseVisuals.BATCH_FINISH), 4, "boxes of the finish gate")
	check_eq(_visuals.batch_size(CourseVisuals.BATCH_FINISH_DARK), 2 * _course.lane_count,
			"dark squares of the finish stripe")


func test_the_ground_and_the_gate_boxes_lie_where_the_course_has_them() -> void:
	# The boxes are read from `CourseVisuals.batch_boxes`: the transforms that the visuals handed
	# to each `MultiMesh`. A headless run keeps no instance buffer (every transform that
	# `MultiMesh.get_instance_transform` gave back in the run of 2026-12-24 was the identity).
	_build(RATES[0])
	for batch: StringName in [CourseVisuals.BATCH_SURFACE, CourseVisuals.BATCH_LINES,
			CourseVisuals.BATCH_EDGES, CourseVisuals.BATCH_START, CourseVisuals.BATCH_CHECKPOINTS,
			CourseVisuals.BATCH_FINISH, CourseVisuals.BATCH_FINISH_DARK]:
		check_eq(_visuals.batch_boxes(batch).size(), _visuals.batch_size(batch),
				"boxes of the batch %s" % batch)
	check_eq(_visuals.batch_boxes(&"no_such_batch").size(), 0, "boxes of an unknown batch")
	# The stripes of the gates lie where the course has its gates.
	var gate_boxes: Array[AABB] = _visuals.batch_boxes(CourseVisuals.BATCH_CHECKPOINTS)
	for gate_s: float in _course.checkpoints:
		check(_count_holding(gate_boxes, Vector3(0.0, 0.01, -gate_s)) >= 1,
				"a checkpoint stripe lies at s %s" % gate_s)
	var finish_boxes: Array[AABB] = _visuals.batch_boxes(CourseVisuals.BATCH_FINISH)
	check(_count_holding(finish_boxes, Vector3(0.0, 0.01, -_course.finish_s)) >= 1,
			"the finish stripe lies at s %s" % _course.finish_s)
	check(_count_holding(finish_boxes, Vector3(0.0, CourseVisuals.GATE_CLEARANCE_M + 0.1,
			-_course.finish_s)) >= 1, "the beam of the finish gate lies above the camera")
	check_eq(_count_holding(_visuals.batch_boxes(CourseVisuals.BATCH_START),
			Vector3(0.0, 0.01, 0.0)), 1, "the start line lies at s 0")
	# Lane lines lie between the lanes and edges outside the outer lanes.
	var half_width: float = 0.5 * float(_course.lane_count) * _course.lane_width_m
	var lines: Array[AABB] = _visuals.batch_boxes(CourseVisuals.BATCH_LINES)
	for line: int in range(1, _course.lane_count):
		var lateral: float = -half_width + float(line) * _course.lane_width_m
		check_eq(_count_holding(lines, Vector3(lateral, 0.005, -1.0)), 1,
				"a lane line lies %s m from the centreline" % lateral)
	check_eq(_count_holding(lines, Vector3(0.5 * _course.lane_width_m - half_width, 0.005, -1.0)),
			0, "no lane line in the middle of a lane")
	var edges: Array[AABB] = _visuals.batch_boxes(CourseVisuals.BATCH_EDGES)
	for side: float in [-1.0, 1.0]:
		check_eq(_count_holding(edges, Vector3(side * (half_width + 0.1), 0.1, -1.0)), 1,
				"an edge lies outside the outer lane (side %s)" % side)
	# The surface is cut out where a gap is, and nowhere else at that place.
	var surface: Array[AABB] = _visuals.batch_boxes(CourseVisuals.BATCH_SURFACE)
	var gaps: int = 0
	for proxy: CollisionProxy in _proxies:
		if not proxy.is_gap() or proxy.schedule != null:
			continue
		gaps += 1
		var s_mid: float = 0.5 * (proxy.s_min + proxy.s_max)
		var lateral_mid: float = 0.5 * (proxy.lateral_min + proxy.lateral_max)
		check_eq(_count_holding(surface, Vector3(lateral_mid, -0.1, -s_mid)), 0,
				"no surface inside the gap of proxy %d" % proxy.id)
		check_eq(_count_holding(surface, Vector3(lateral_mid, -0.1, -(proxy.s_min - 0.5))), 1,
				"surface before the gap of proxy %d" % proxy.id)
		check_eq(_count_holding(surface, Vector3(lateral_mid, -0.1, -(proxy.s_max + 0.5))), 1,
				"surface after the gap of proxy %d" % proxy.id)
	check(gaps >= 1, "the course has a gap")
	check_eq(_count_holding(surface, Vector3(0.0, -0.1, -1.0)), 1, "surface at the start")


func test_the_gates_have_colliders_for_the_camera_and_the_hazards_have_none() -> void:
	# Solid scenery (09 tier A) has colliders on the physics layer that the follow camera
	# avoids; they serve the camera alone (layer rule R8). Hazards have none.
	_build(RATES[0])
	var camera: FollowCameraConfig = load(CAMERA_CONFIG_PATH) as FollowCameraConfig
	var movement: MovementConfig = load(MOVEMENT_CONFIG_PATH) as MovementConfig
	var body: StaticBody3D = _visuals.collider_body()
	if not check(camera != null and movement != null and body != null,
			"the tunables load and the visuals have a collider body"):
		return
	check_eq(body.name, StringName(CourseVisuals.COLLIDER_NODE_NAME), "name of the body")
	check_eq(body.collision_layer, CourseVisuals.COLLIDER_LAYERS, "layers of the body")
	check_eq(body.collision_mask, 0, "the body looks for nothing itself")
	check_eq(camera.collision_mask & body.collision_layer, CourseVisuals.COLLIDER_LAYERS,
			"the camera avoids the layer of the body")
	var gates: int = _course.checkpoints.size() + 1
	var boxes: Array[AABB] = _visuals.collider_boxes()
	check_eq(boxes.size(), 3 * gates, "two posts and a beam per gate")
	check_eq(body.get_child_count(), boxes.size(), "collision shapes of the body")
	var drawn: Array[AABB] = _visuals.batch_boxes(CourseVisuals.BATCH_CHECKPOINTS)
	drawn.append_array(_visuals.batch_boxes(CourseVisuals.BATCH_FINISH))
	var half_width: float = 0.5 * float(_course.lane_count) * _course.lane_width_m
	# The highest place of the camera and of the sphere that it keeps free around itself.
	var camera_top: float = (camera.height_above_m + camera.jump_follow_share
			* movement.jump_apex_m + camera.avoidance_radius_m)
	var beams: int = 0
	for index: int in boxes.size():
		var box: AABB = boxes[index]
		var shape: CollisionShape3D = body.get_child(index) as CollisionShape3D
		var as_drawn: int = 0
		for mesh_box: AABB in drawn:
			if mesh_box.is_equal_approx(box):
				as_drawn += 1
		check_eq(as_drawn, 1, "collider %d is the box of one gate part that is drawn" % index)
		if check(shape != null and shape.shape is BoxShape3D, "collider %d is a box" % index):
			check((shape.global_transform * AABB(-0.5 * (shape.shape as BoxShape3D).size,
					(shape.shape as BoxShape3D).size)).is_equal_approx(box),
					"the shape of collider %d fills its box" % index)
		if box.position.x < half_width and box.end.x > -half_width:
			beams += 1
			check(box.position.y > camera_top, ("the beam of collider %d starts %s m above the"
					+ " surface, the camera reaches %s m") % [index, box.position.y, camera_top])
		else:
			check(absf(box.get_center().x) - 0.5 * box.size.x > half_width,
					"the post of collider %d stands outside the track" % index)
	check_eq(beams, gates, "beams across the track")
	for proxy: CollisionProxy in _proxies:
		var centre: Vector3 = _course.to_world(proxy.route_id, 0.5 * (proxy.s_min + proxy.s_max),
				0.5 * (proxy.lateral_min + proxy.lateral_max),
				0.5 * (proxy.height_min + proxy.height_max))
		if _count_holding(boxes, centre) > 0:
			fail("the hazard of proxy %d lies inside a collider of the camera" % proxy.id)
	_visuals.build(_course, _config)
	check_eq(_visuals.collider_boxes().size(), 3 * gates, "colliders after a second build")
	check_eq(_visuals.collider_body().get_child_count(), 3 * gates, "shapes after it")


func test_the_ramp_and_the_marked_drop_are_drawn_from_the_launch_data() -> void:
	# The marked launch (docs/TECHNICAL_PLAN.md TD-050): in each lane of the ramp a wedge with the
	# bounds of the ramp there, whose top face is the surface that the movement follows and whose
	# back face is the drop at the lip; over each lane of the eligible landing surface a marking on
	# the route surface with the bounds of that surface. Neither gets a collider for the camera.
	_build(RATES[0])
	var launches: Array[LaunchOpportunity] = _course.opportunity_set.launches
	if not check_eq(launches.size(), 1, "marked launches of the greybox course"):
		return
	var nodes: int = 0
	for launch: LaunchOpportunity in launches:
		var ramp: LaunchRamp = launch.ramp
		for lane: int in ramp.lanes:
			nodes += 1
			var note: String = "ramp %d, lane %d" % [ramp.id, lane]
			var wedge: MeshInstance3D = _visuals.ramp_node(ramp.id, lane)
			if not check_not_null(wedge, "%s: a wedge" % note):
				continue
			_check_box(wedge, _lane_box(lane, ramp.start_s, ramp.lip_s, 0.0, ramp.lip_height_m),
					false, note)
			if check(wedge.mesh is PrismMesh, "%s: the wedge is a prism" % note):
				_check_wedge(wedge, ramp, note)
			_check_colour(wedge, CourseVisuals.KIND_RAMP, note)
		for lane: int in launch.landing_lanes:
			nodes += 1
			var note: String = "landing surface %d, lane %d" % [launch.landing_id, lane]
			var mark: MeshInstance3D = _visuals.landing_node(launch.landing_id, lane)
			if not check_not_null(mark, "%s: a marking" % note):
				continue
			_check_box(mark, _lane_box(lane, launch.landing_start_s, launch.landing_end_s, 0.0,
					CourseVisuals.LANDING_MARK_HEIGHT_M), false, note)
			check(_world_bounds(mark).end.y < CourseVisuals.LINE_HEIGHT_M,
					"%s: the marking lies below the top of the lane lines" % note)
			_check_colour(mark, CourseVisuals.KIND_LANDING, note)
	check_eq(_visuals.launch_node_count(), nodes, "wedges and markings of the launches")
	check(_visuals.ramp_node(launches[0].ramp.id, 4) == null and _visuals.landing_node(
			launches[0].landing_id, 5) == null, "no wedge or marking outside the lanes of the data")
	check_eq(_visuals.collider_boxes().size(), 3 * (_course.checkpoints.size() + 1),
			"colliders for the camera: the gates alone, none for the launch")
	# Their colours differ from each other and from every kind of hazard.
	var colours: Array[Color] = []
	for kind: StringName in ALL_KINDS:
		colours.append(CourseVisuals.COLORS[kind])
	for kind: StringName in [CourseVisuals.KIND_RAMP, CourseVisuals.KIND_LANDING]:
		check(not colours.has(CourseVisuals.COLORS[kind]), "%s has a colour of its own" % kind)
		colours.append(CourseVisuals.COLORS[kind])


func test_a_second_build_replaces_the_first() -> void:
	_build(RATES[0])
	var children: int = _visuals.get_child_count()
	var launch_nodes: int = _visuals.launch_node_count()
	_visuals.build(_course, _config)
	check_eq(_visuals.get_child_count(), children, "children after a second build")
	check_eq(_visuals.proxy_count(), _proxies.size(), "visuals after a second build")
	check(launch_nodes > 0 and _visuals.launch_node_count() == launch_nodes,
			"wedges and markings after a second build: %d" % _visuals.launch_node_count())
	_check_bounds(0, 0, "the first proxy after a second build")


## Builds the field of the test and the visuals, in the tree, for one tick rate.
func _build(rate: int) -> void:
	tear_down()
	_course = load(COURSE_PATH) as RaceCourse
	_config = (load(SIMULATION_CONFIG_PATH) as SimulationConfig).duplicate() as SimulationConfig
	_config.ticks_per_second = rate
	_proxies = _course.build_proxies()
	_field = HazardField.new(_proxies, _config)
	_visuals = CourseVisuals.new()
	scene_tree().root.add_child(_visuals)
	_visuals.build(_course, _config)


## Compares the visual of a proxy with the box that the field gives the proxy at a race tick.
func _check_bounds(index: int, race_tick: int, note: String) -> void:
	var proxy: CollisionProxy = _proxies[index]
	var node: MeshInstance3D = _visuals.proxy_node(proxy.id)
	if not check_not_null(node, "%s: the proxy has a visual" % note):
		return
	_check_box(node, _field.box_at(index, race_tick), proxy.is_gap(), note)


## A gap is a footprint: its visual is compared along and across the route only.
func _check_box(node: MeshInstance3D, box: PackedFloat64Array, footprint_only: bool,
		note: String) -> void:
	var bounds: AABB = _world_bounds(node)
	var problems: PackedStringArray = PackedStringArray()
	_compare(problems, "s_min", -bounds.end.z, box[HazardField.S_MIN])
	_compare(problems, "s_max", -bounds.position.z, box[HazardField.S_MAX])
	_compare(problems, "lateral_min", bounds.position.x, box[HazardField.LATERAL_MIN])
	_compare(problems, "lateral_max", bounds.end.x, box[HazardField.LATERAL_MAX])
	if not footprint_only:
		_compare(problems, "height_min", bounds.position.y, box[HazardField.HEIGHT_MIN])
		_compare(problems, "height_max", bounds.end.y, box[HazardField.HEIGHT_MAX])
	check(problems.is_empty(), "%s: %s" % [note, "; ".join(problems)])


## The box of one lane from `s0` to `s1` and from `height0` to `height1`, with the bounds of
## `HazardField`. A lane is the stretch of the lane width around its centre.
func _lane_box(lane: int, s0: float, s1: float, height0: float,
		height1: float) -> PackedFloat64Array:
	var box: PackedFloat64Array = PackedFloat64Array()
	box.resize(HazardField.BOUND_COUNT)
	var center: float = _course.lane_center(lane)
	box[HazardField.S_MIN] = s0
	box[HazardField.S_MAX] = s1
	box[HazardField.LATERAL_MIN] = center - 0.5 * _course.lane_width_m
	box[HazardField.LATERAL_MAX] = center + 0.5 * _course.lane_width_m
	box[HazardField.HEIGHT_MIN] = height0
	box[HazardField.HEIGHT_MAX] = height1
	return box


## The wedge against the surface of its ramp: no corner of its mesh lies above the surface of the
## ramp (`LaunchRamp.surface_height`), and it has corners at the foot of the ramp, at the foot of
## the drop and at the lip, so its top face is that surface and its back face the drop.
func _check_wedge(wedge: MeshInstance3D, ramp: LaunchRamp, note: String) -> void:
	var arrays: Array = (wedge.mesh as PrimitiveMesh).get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if not check(vertices.size() >= 6, "%s: corners of the mesh: %d" % [note, vertices.size()]):
		return
	var above: int = 0
	var foot: int = 0
	var drop_foot: int = 0
	var lip: int = 0
	for vertex: Vector3 in vertices:
		var world: Vector3 = wedge.global_transform * vertex
		var s: float = -world.z
		if world.y > ramp.surface_height(s) + TOLERANCE_M:
			above += 1
		var at_start: bool = absf(s - ramp.start_s) <= TOLERANCE_M
		var at_lip: bool = absf(s - ramp.lip_s) <= TOLERANCE_M
		if at_start and absf(world.y) <= TOLERANCE_M:
			foot += 1
		if at_lip and absf(world.y) <= TOLERANCE_M:
			drop_foot += 1
		if at_lip and absf(world.y - ramp.lip_height_m) <= TOLERANCE_M:
			lip += 1
	check_eq(above, 0, "%s: corners above the surface of the ramp" % note)
	check(foot > 0 and drop_foot > 0 and lip > 0, ("%s: corners at the foot of the ramp (%d), at"
			+ " the foot of the drop (%d) and at the lip (%d)") % [note, foot, drop_foot, lip])


func _check_colour(node: MeshInstance3D, kind: StringName, note: String) -> void:
	var material: StandardMaterial3D = node.mesh.surface_get_material(0)
	if check_not_null(material, "%s: a material" % note):
		check_eq(material.albedo_color, CourseVisuals.COLORS[kind], "%s: colour" % note)


func _compare(problems: PackedStringArray, bound: String, drawn: float, wanted: float) -> void:
	if absf(drawn - wanted) > TOLERANCE_M:
		problems.append("%s is drawn at %s, the proxy has %s" % [bound, drawn, wanted])


## The world bounds of the mesh of a visual and of the meshes of its children.
func _world_bounds(node: MeshInstance3D) -> AABB:
	var bounds: AABB = node.global_transform * node.mesh.get_aabb()
	for child: Node in node.get_children():
		var part: MeshInstance3D = child as MeshInstance3D
		if part != null and part.mesh != null:
			bounds = bounds.merge(part.global_transform * part.mesh.get_aabb())
	return bounds


func _count_holding(boxes: Array[AABB], point: Vector3) -> int:
	var count: int = 0
	for box: AABB in boxes:
		if box.has_point(point):
			count += 1
	return count
