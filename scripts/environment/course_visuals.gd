class_name CourseVisuals
extends Node3D
## Greybox visuals of a course, built from the course data and from nothing else (09 tier A,
## greybox; docs/ARCHITECTURE.md section 2.3, "Environment"): the surface with its gaps cut
## out, lane lines, edges, a start line, a gate at every checkpoint and at the finish, and one
## visual per collision proxy. Temporary: Phase 08 replaces all of it by the kit of Metro
## Madness.
##
## Collision is decided by the proxies and never by these meshes (TD-004). So that what is
## seen is what is hit, the mesh bounds of a proxy visual are the box of its proxy;
## tests/environment/test_course_visuals.gd compares the two. A gap is drawn as a pit with the
## footprint of its proxy. Each kind has its own silhouette: a low wide bar (low barricade), a
## slab that hangs above the lane (overhead sign), a tall box (full blocker), a tall box with
## a gable (the blocker on a schedule) and a pit (gap).
##
## Every world position comes from `RaceCourse.centerline_transform` and `RaceCourse.to_world`.
## The box of a moving proxy is read from a `HazardField` of the same proxies and tick rate,
## so the visual follows the schedule that the race uses.
##
## The posts and the beam of every gate also get a physics collider on the layer of solid
## scenery (`COLLIDER_LAYERS`). These colliders serve the collision avoidance of the follow
## camera and nothing else (layer rule R8): no race rule reads them. Hazards get none on
## purpose: the camera stands above them and looks over them, and a blocker in the lane
## beside the racer must not push the camera.
##
## Every marked launch of the course (`SkillOpportunitySet.launches`; docs/TECHNICAL_PLAN.md
## TD-050) is drawn from its data as well: its ramp as one wedge per lane, whose top face is the
## surface of `LaunchRamp` (the route surface at the start, the lip height at the lip) and whose
## vertical back face at the lip is the drop back to the route surface; its eligible landing
## surface (the marked drop) as one flat marking per lane on the route surface. The movement
## reads the ramp from the data and never from the wedge; neither gets a collider, for the reason
## of the hazards.
##
## A course with branches, heading knots, elevation or rails (`RoutePieces.applies_to`; the Phase 03
## course) is drawn from the pieces of `RoutePieces` instead of the boxes of the static part (task
## 03-route-visuals-camera; TD-063): every route with its curve and its elevation, its supports, its
## gates, the dividers of its connectors, the rails with their transfer cues and the arrows of the
## branch previews. One `MeshInstance3D` per batch holds the twelve triangles of each of its pieces,
## whose corners are those of `RoutePieces.corners`. Every solid piece (the posts and beams of the
## gates, the walls of a narrow branch, the supports, and the surface of an elevated deck) gets a
## convex collider with the same eight corners in `TierAColliders`, for the camera alone (R8). The
## proxies, the marked launches and the moving part are drawn as on every other course. A straight,
## level course of one route (the greybox course, the stress corridor) is drawn as before.

## The surface starts this far behind the start line, so that the camera has ground under it.
const RUN_IN_M: float = 24.0
## The longest piece of surface, line and edge: each piece gets its own centreline frame.
const SEGMENT_M: float = 20.0
const SURFACE_THICKNESS_M: float = 0.3
const LINE_WIDTH_M: float = 0.08
const LINE_HEIGHT_M: float = 0.01
const EDGE_WIDTH_M: float = 0.3
const EDGE_HEIGHT_M: float = 0.2
const STRIPE_LENGTH_M: float = 0.6
const STRIPE_HEIGHT_M: float = 0.02
const GATE_POST_M: float = 0.4
const GATE_SIDE_GAP_M: float = 0.6
## The beam of a gate lies above the camera of MASTER 6 (4 to 5 m above the surface).
const GATE_CLEARANCE_M: float = 6.0
const GATE_BEAM_M: float = 0.5
const PIT_DEPTH_M: float = 3.0
## The share of the height of a moving blocker that is a box; the rest is its gable.
const MOVING_BODY_SHARE: float = 2.0 / 3.0
const PROXY_NODE_PREFIX: String = "proxy_"
const ROOF_NODE_NAME: String = "roof"
## The wedge of a ramp in a lane is named `ramp_<ramp id>_<lane>`, the marking of a landing
## surface in a lane `landing_<landing id>_<lane>`.
const RAMP_NODE_PREFIX: String = "ramp_"
const LANDING_NODE_PREFIX: String = "landing_"
## The marking of a landing surface lies on the route surface, below the top of the lane lines.
const LANDING_MARK_HEIGHT_M: float = 0.005
## The body that holds the colliders of the solid scenery, and its physics layers as bits:
## layer 2, the layer that the follow camera avoids (`FollowCameraConfig.collision_mask`).
const COLLIDER_NODE_NAME: String = "TierAColliders"
const COLLIDER_LAYERS: int = 2

const BATCH_SURFACE: StringName = &"surface"
const BATCH_LINES: StringName = &"lane_lines"
const BATCH_EDGES: StringName = &"edges"
const BATCH_START: StringName = &"start_line"
const BATCH_CHECKPOINTS: StringName = &"checkpoints"
const BATCH_FINISH: StringName = &"finish_gate"
const BATCH_FINISH_DARK: StringName = &"finish_squares"
const KIND_GAP: StringName = &"gap"
const KIND_MOVING: StringName = &"moving"
const KIND_RAMP: StringName = &"ramp"
const KIND_LANDING: StringName = &"landing"
## The colour keys of the two arrows of a branch preview.
const ARROW_STAY: StringName = &"arrow_stay"
const ARROW_BRANCH: StringName = &"arrow_branch"
const COLORS: Dictionary[StringName, Color] = {
	BATCH_SURFACE: Color(0.34, 0.35, 0.38),
	BATCH_LINES: Color(0.78, 0.79, 0.8),
	BATCH_EDGES: Color(0.16, 0.17, 0.2),
	BATCH_START: Color(0.92, 0.92, 0.92),
	BATCH_CHECKPOINTS: Color(0.1, 0.75, 0.9),
	BATCH_FINISH: Color(0.95, 0.95, 0.95),
	BATCH_FINISH_DARK: Color(0.06, 0.06, 0.07),
	CollisionProxy.TAG_LOW: Color(0.96, 0.55, 0.08),
	CollisionProxy.TAG_OVERHEAD: Color(0.18, 0.42, 0.95),
	CollisionProxy.TAG_BLOCKS: Color(0.85, 0.14, 0.14),
	KIND_MOVING: Color(0.72, 0.2, 0.88),
	KIND_GAP: Color(0.05, 0.04, 0.06),
	KIND_RAMP: Color(0.12, 0.74, 0.42),
	KIND_LANDING: Color(0.62, 0.9, 0.36),
	RoutePieces.BATCH_WALLS: Color(0.46, 0.44, 0.52),
	RoutePieces.BATCH_DIVIDERS: Color(0.95, 0.78, 0.12),
	RoutePieces.BATCH_SUPPORTS: Color(0.27, 0.28, 0.31),
	RoutePieces.BATCH_RAILS: Color(0.86, 0.88, 0.92),
	RoutePieces.BATCH_RAIL_POSTS: Color(0.36, 0.37, 0.4),
	RoutePieces.BATCH_TRANSFERS: Color(0.15, 0.85, 0.95),
	RoutePieces.BATCH_DROPS: Color(0.95, 0.35, 0.1),
	ARROW_STAY: Color(0.93, 0.93, 0.9),
	ARROW_BRANCH: Color(1.0, 0.72, 0.1),
}
## Batches that lie flat on the surface and throw no shadow.
const FLAT_BATCHES: Array[StringName] = [
	BATCH_SURFACE, BATCH_LINES, BATCH_START, BATCH_FINISH_DARK, RoutePieces.BATCH_DROPS,
	RoutePieces.BATCH_LANDINGS,
]
## The batches of pieces that take the colour of another key: the wedges and the markings of the
## launches on a course of `RoutePieces` look like those of a straight, level course.
const PIECE_COLOR_KEYS: Dictionary[StringName, StringName] = {
	RoutePieces.BATCH_RAMPS: KIND_RAMP,
	RoutePieces.BATCH_LANDINGS: KIND_LANDING,
}
## The arrows of the branch previews (`RoutePieces.arrows`): `preview_<preview>_<lane>`, flat on the
## surface. A lane that stays gets a straight arrow with one head, a lane that the fork takes an
## arrow with two heads, turned by `ARROW_TURN_DEG` towards the branch.
const ARROW_NODE_PREFIX: String = "preview_"
const ARROW_LIFT_M: float = 0.015
const ARROW_TURN_DEG: float = 30.0
## The outline of the arrows in metres across (x) and forward (y) of their lane, as triangles.
const ARROW_SHAFT_HALF_M: float = 0.18
const ARROW_HEAD_HALF_M: float = 0.6
const ARROW_TAIL_M: float = -1.6
const ARROW_HEAD_M: float = 0.5
const ARROW_TIP_M: float = 1.6
## The second head of a branch arrow has its base this far behind the base of the first, and its
## tip this far before it.
const ARROW_SECOND_HEAD_M: float = 1.0
const ARROW_HEAD_GAP_M: float = 0.1

## What `build` draws: the static part (surface, lines, edges, start line and gates with their
## colliders, and every proxy that stands still) and the moving part (every proxy on a schedule).
## Both by default. A caller that shows the two parts as layers of their own builds two visuals,
## one with each part (the stress corridor of the benchmark, docs/BENCHMARKING.md section 16).
var build_static: bool = true
var build_moving: bool = true

var _course: RaceCourse = null
var _field: HazardField = null
var _proxies: Array[CollisionProxy] = []
## Per batch: the transform of each of its unit boxes. Kept after the build for `batch_boxes`.
var _batches: Dictionary[StringName, Array] = {}
var _batch_nodes: Dictionary[StringName, MultiMeshInstance3D] = {}
var _proxy_nodes: Dictionary[int, MeshInstance3D] = {}
## The wedges of the ramps and the markings of the landing surfaces, by their node names.
var _launch_nodes: Dictionary[String, MeshInstance3D] = {}
var _materials: Dictionary[StringName, StandardMaterial3D] = {}
var _meshes: Dictionary[String, Mesh] = {}
## The proxies that move: their visual, their index in the field, and how far the origin of
## the visual lies above the bottom of the box.
var _moving_nodes: Array[MeshInstance3D] = []
var _moving_indices: PackedInt32Array = PackedInt32Array()
var _moving_lifts: PackedFloat64Array = PackedFloat64Array()
## The body of the colliders of the solid scenery, and its boxes as scaled unit boxes.
var _collider_body: StaticBody3D = null
var _collider_boxes: Array[Transform3D] = []
## A course of `RoutePieces`: its pieces, the node of each batch, the arrows of its previews by
## their node names, and the corners of every convex collider.
var _route_pieces: RoutePieces = null
var _piece_nodes: Dictionary[StringName, MeshInstance3D] = {}
var _arrow_nodes: Dictionary[String, MeshInstance3D] = {}
var _collider_points: Array[PackedVector3Array] = []


## Builds the visuals of a course for one tick rate. What a call before it built is removed.
## `previews` are the branch previews of the assembly of the course (`CourseAssembly.previews`),
## drawn as arrows on a course of `RoutePieces`; a course without an assembly has none.
func build(course: RaceCourse, simulation: SimulationConfig,
		previews: Array[BranchPreview] = []) -> void:
	_clear()
	_course = course
	_proxies = course.build_proxies()
	_field = HazardField.new(_proxies, simulation)
	if build_static:
		_collider_body = StaticBody3D.new()
		_collider_body.name = COLLIDER_NODE_NAME
		_collider_body.collision_layer = COLLIDER_LAYERS
		_collider_body.collision_mask = 0
		add_child(_collider_body)
		var holes: Array[CollisionProxy] = []
		for proxy: CollisionProxy in _proxies:
			# A gap that moves cannot be cut out of a surface that stands still.
			if proxy.is_gap() and proxy.schedule == null:
				holes.append(proxy)
		if RoutePieces.applies_to(course):
			_route_pieces = RoutePieces.new()
			_route_pieces.build(course, holes, previews)
			_commit_pieces()
			_add_arrows()
		else:
			_add_ground(holes)
			_add_gates()
			_commit_batches()
			# On a course of pieces the launches are pieces that follow the slope and the heading
			# of their route (`RoutePieces.BATCH_RAMPS`, `BATCH_LANDINGS`).
			_add_launches()
	for index: int in _proxies.size():
		var moving: bool = _proxies[index].schedule != null
		if (build_moving and moving) or (build_static and not moving):
			_add_proxy(_proxies[index], index)


func get_course() -> RaceCourse:
	return _course


## The number of proxies that have a visual.
func proxy_count() -> int:
	return _proxy_nodes.size()


## The visual of the proxy with the given id, or null. Its mesh, and for a moving blocker the
## mesh of its child `roof`, fill the box of the proxy.
func proxy_node(proxy_id: int) -> MeshInstance3D:
	return _proxy_nodes.get(proxy_id, null)


## The wedge of the ramp with the given id in one of its lanes, or null. Its mesh is a
## `PrismMesh` whose bounds are the box of the ramp in that lane. A straight, level course only:
## on a course of `RoutePieces` the wedges are the pieces of `RoutePieces.BATCH_RAMPS`.
func ramp_node(ramp_id: int, lane: int) -> MeshInstance3D:
	return _launch_nodes.get("%s%d_%d" % [RAMP_NODE_PREFIX, ramp_id, lane], null)


## The marking of the landing surface with the given id in one of its lanes, or null. A straight,
## level course only (on a course of pieces: `RoutePieces.BATCH_LANDINGS`).
func landing_node(landing_id: int, lane: int) -> MeshInstance3D:
	return _launch_nodes.get("%s%d_%d" % [LANDING_NODE_PREFIX, landing_id, lane], null)


## The number of wedges and markings of the marked launches of a straight, level course.
func launch_node_count() -> int:
	return _launch_nodes.size()


## The kind of visual that a proxy gets: `gap`, `moving`, or the kind tag of a solid proxy
## that stands still (`low`, `overhead`, `blocks`).
static func kind_of(proxy: CollisionProxy) -> StringName:
	if proxy.is_gap():
		return KIND_GAP
	if proxy.schedule != null:
		return KIND_MOVING
	return proxy.kind_tag()


## The number of boxes of one batch of static geometry (`BATCH_SURFACE` and the others).
func batch_size(batch: StringName) -> int:
	var node: MultiMeshInstance3D = _batch_nodes.get(batch, null)
	return node.multimesh.instance_count if node != null else 0


## The world box of every instance of one batch of static geometry, from the transforms that
## were handed to its `MultiMesh`; empty for a batch that the course does not have. A headless
## run keeps no instance buffer, so a test reads the boxes here and not back from the engine.
func batch_boxes(batch: StringName) -> Array[AABB]:
	var boxes: Array[AABB] = []
	var unit: AABB = AABB(Vector3(-0.5, -0.5, -0.5), Vector3.ONE)
	var to_world: Transform3D = global_transform if is_inside_tree() else transform
	var placed_boxes: Array = _batches.get(batch, [])
	for placed: Transform3D in placed_boxes:
		boxes.append(to_world * placed * unit)
	return boxes


## The body that holds the colliders of the solid scenery; null before the first build.
func collider_body() -> StaticBody3D:
	return _collider_body


## The world box of every collider of the solid scenery: the posts and the beam of each gate. On a
## course of `RoutePieces` the box around the corners of each convex collider.
func collider_boxes() -> Array[AABB]:
	var boxes: Array[AABB] = []
	var unit: AABB = AABB(Vector3(-0.5, -0.5, -0.5), Vector3.ONE)
	var to_world: Transform3D = global_transform if is_inside_tree() else transform
	for placed: Transform3D in _collider_boxes:
		boxes.append(to_world * placed * unit)
	for points: PackedVector3Array in _collider_points:
		var box: AABB = AABB(points[0], Vector3.ZERO)
		for point: Vector3 in points:
			box = box.expand(point)
		boxes.append(to_world * box)
	return boxes


## The pieces of a course of `RoutePieces`, or null for a straight, level course of one route.
func route_pieces() -> RoutePieces:
	return _route_pieces


## The node of one batch of pieces, or null. Its mesh holds the twelve triangles of each piece of
## the batch, in the order of `RoutePieces.pieces_of`: 36 vertices per piece.
func piece_node(batch: StringName) -> MeshInstance3D:
	return _piece_nodes.get(batch, null)


## The arrow of a branch preview on one lane, or null.
func arrow_node(preview: int, lane: int) -> MeshInstance3D:
	return _arrow_nodes.get("%s%d_%d" % [ARROW_NODE_PREFIX, preview, lane], null)


func arrow_count() -> int:
	return _arrow_nodes.size()


## The corners of every convex collider of a course of `RoutePieces`, in the order of the batches
## and their pieces: each the eight corners of its solid piece.
func collider_points() -> Array[PackedVector3Array]:
	return _collider_points


## The 36 vertices of the twelve triangles of a piece with these corners (`RoutePieces.corners`),
## appended with their outward normals: each face is wound clockwise seen from outside, the front
## face of the engine.
static func append_piece_triangles(corners: PackedVector3Array, vertices: PackedVector3Array,
		normals: PackedVector3Array) -> void:
	var centre: Vector3 = Vector3.ZERO
	for corner: Vector3 in corners:
		centre += corner
	centre /= float(corners.size())
	for face: int in 6:
		var quad: PackedVector3Array = PackedVector3Array()
		for index: int in 4:
			quad.append(corners[RoutePieces.FACE_CORNERS[4 * face + index]])
		var turn: Vector3 = (quad[2] - quad[0]).cross(quad[3] - quad[1])
		var outward: Vector3 = 0.25 * (quad[0] + quad[1] + quad[2] + quad[3]) - centre
		var counter_clockwise: bool = turn.dot(outward) > 0.0
		var normal: Vector3 = turn.normalized() * (1.0 if counter_clockwise else -1.0)
		var order: PackedInt32Array = ([0, 2, 1, 0, 3, 2] if counter_clockwise
				else [0, 1, 2, 0, 2, 3])
		for index: int in order:
			vertices.append(quad[index])
			normals.append(normal)


## Puts every moving proxy where its schedule has it between two race ticks: a race tick is
## `RaceState.tick - RaceState.start_tick` of the state before the last one and of the last
## one, and `fraction` is the interpolation fraction of the driver.
func set_race_tick(previous_race_tick: int, current_race_tick: int, fraction: float) -> void:
	for place: int in _moving_nodes.size():
		_place(_moving_nodes[place], _moving_indices[place], _moving_lifts[place],
				previous_race_tick, current_race_tick, fraction)


func _clear() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.free()
	_batches.clear()
	_batch_nodes.clear()
	_collider_body = null
	_collider_boxes.clear()
	_route_pieces = null
	_piece_nodes.clear()
	_arrow_nodes.clear()
	_collider_points.clear()
	_proxy_nodes.clear()
	_launch_nodes.clear()
	_moving_nodes.clear()
	_moving_indices = PackedInt32Array()
	_moving_lifts = PackedFloat64Array()


func _half_width() -> float:
	return 0.5 * float(_course.lane_count) * _course.lane_width_m


## Surface, lane lines and edges, in pieces that end at every hole and after `SEGMENT_M`.
func _add_ground(holes: Array[CollisionProxy]) -> void:
	var half_width: float = _half_width()
	var cuts: Array[float] = [-RUN_IN_M, _course.route_length_m]
	var at: float = -RUN_IN_M + SEGMENT_M
	while at < _course.route_length_m:
		cuts.append(at)
		at += SEGMENT_M
	for hole: CollisionProxy in holes:
		for bound: float in [hole.s_min, hole.s_max]:
			if bound > -RUN_IN_M and bound < _course.route_length_m:
				cuts.append(bound)
	cuts.sort()
	for place: int in cuts.size() - 1:
		var s0: float = cuts[place]
		var s1: float = cuts[place + 1]
		if s1 - s0 < 0.000001:
			continue
		var s_mid: float = 0.5 * (s0 + s1)
		var across: Array[float] = [-half_width, half_width]
		for hole: CollisionProxy in holes:
			if hole.s_min < s_mid and s_mid < hole.s_max:
				across.append(clampf(hole.lateral_min, -half_width, half_width))
				across.append(clampf(hole.lateral_max, -half_width, half_width))
		across.sort()
		for strip: int in across.size() - 1:
			var lateral0: float = across[strip]
			var lateral1: float = across[strip + 1]
			if lateral1 - lateral0 < 0.000001:
				continue
			if _in_hole(holes, s_mid, 0.5 * (lateral0 + lateral1)):
				continue
			_add_box(BATCH_SURFACE, s0, s1, lateral0, lateral1, -SURFACE_THICKNESS_M, 0.0)
		for line: int in range(1, _course.lane_count):
			var lateral: float = -half_width + float(line) * _course.lane_width_m
			if not _in_hole(holes, s_mid, lateral):
				_add_box(BATCH_LINES, s0, s1, lateral - 0.5 * LINE_WIDTH_M,
						lateral + 0.5 * LINE_WIDTH_M, 0.0, LINE_HEIGHT_M)
		_add_box(BATCH_EDGES, s0, s1, -half_width - EDGE_WIDTH_M, -half_width,
				-SURFACE_THICKNESS_M, EDGE_HEIGHT_M)
		_add_box(BATCH_EDGES, s0, s1, half_width, half_width + EDGE_WIDTH_M,
				-SURFACE_THICKNESS_M, EDGE_HEIGHT_M)


## True if the point lies strictly inside the footprint of a hole.
func _in_hole(holes: Array[CollisionProxy], s: float, lateral: float) -> bool:
	for hole: CollisionProxy in holes:
		if (s > hole.s_min and s < hole.s_max and lateral > hole.lateral_min
				and lateral < hole.lateral_max):
			return true
	return false


## The start line, a gate at every checkpoint, and the finish gate with its squares.
func _add_gates() -> void:
	var half_width: float = _half_width()
	_add_box(BATCH_START, -0.5 * STRIPE_LENGTH_M, 0.5 * STRIPE_LENGTH_M, -half_width, half_width,
			0.0, STRIPE_HEIGHT_M)
	for gate_s: float in _course.checkpoints:
		_add_gate(BATCH_CHECKPOINTS, gate_s)
	_add_gate(BATCH_FINISH, _course.finish_s)
	# Two rows of squares on the finish stripe, half a lane wide each.
	var square: float = 0.5 * _course.lane_width_m
	for row: int in 2:
		var s0: float = _course.finish_s + (float(row) - 1.0) * 0.5 * STRIPE_LENGTH_M
		for column: int in 2 * _course.lane_count:
			if (row + column) % 2 == 0:
				continue
			var lateral0: float = -half_width + float(column) * square
			_add_box(BATCH_FINISH_DARK, s0, s0 + 0.5 * STRIPE_LENGTH_M, lateral0,
					lateral0 + square, STRIPE_HEIGHT_M, 2.0 * STRIPE_HEIGHT_M)


## Two posts outside the edges, a beam above the camera, and a stripe across the lanes.
func _add_gate(batch: StringName, gate_s: float) -> void:
	var half_width: float = _half_width()
	var s0: float = gate_s - 0.5 * GATE_POST_M
	var s1: float = gate_s + 0.5 * GATE_POST_M
	var inner: float = half_width + EDGE_WIDTH_M + GATE_SIDE_GAP_M
	var outer: float = inner + GATE_POST_M
	var top: float = GATE_CLEARANCE_M + GATE_BEAM_M
	_add_box(batch, s0, s1, -outer, -inner, 0.0, top, true)
	_add_box(batch, s0, s1, inner, outer, 0.0, top, true)
	_add_box(batch, s0, s1, -inner, inner, GATE_CLEARANCE_M, top, true)
	_add_box(batch, gate_s - 0.5 * STRIPE_LENGTH_M, gate_s + 0.5 * STRIPE_LENGTH_M, -half_width,
			half_width, 0.0, STRIPE_HEIGHT_M)


## One box of static geometry, given in track-local metres of route 0. A `solid` box also
## gets a collider for the camera.
func _add_box(batch: StringName, s0: float, s1: float, lateral0: float, lateral1: float,
		height0: float, height1: float, solid: bool = false) -> void:
	var s_mid: float = 0.5 * (s0 + s1)
	var frame: Transform3D = _course.centerline_transform(0, s_mid)
	var origin: Vector3 = _course.to_world(0, s_mid, 0.5 * (lateral0 + lateral1),
			0.5 * (height0 + height1))
	var size: Vector3 = Vector3(lateral1 - lateral0, height1 - height0, s1 - s0)
	var scaled: Basis = Basis(frame.basis.x * size.x, frame.basis.y * size.y,
			frame.basis.z * size.z)
	if not _batches.has(batch):
		_batches[batch] = []
	_batches[batch].append(Transform3D(scaled, origin))
	if solid:
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = size
		var collider: CollisionShape3D = CollisionShape3D.new()
		collider.shape = shape
		collider.transform = Transform3D(frame.basis, origin)
		_collider_body.add_child(collider)
		_collider_boxes.append(Transform3D(scaled, origin))


## One `MultiMeshInstance3D` per batch: a unit box per entry, scaled by its transform.
func _commit_batches() -> void:
	for batch: StringName in _batches:
		var transforms: Array = _batches[batch]
		var unit: BoxMesh = BoxMesh.new()
		unit.size = Vector3.ONE
		unit.material = _material(batch)
		var multimesh: MultiMesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = unit
		multimesh.instance_count = transforms.size()
		for index: int in transforms.size():
			var placed: Transform3D = transforms[index]
			multimesh.set_instance_transform(index, placed)
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.name = String(batch)
		node.multimesh = multimesh
		if FLAT_BATCHES.has(batch):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_batch_nodes[batch] = node


## One `MeshInstance3D` per batch of the pieces of `RoutePieces`, and a convex collider for each
## solid piece.
func _commit_pieces() -> void:
	# The frame of every piece end, taken once for all batches (`RoutePieces.corners`).
	var known: Dictionary[int, Dictionary] = {}
	for batch: StringName in _route_pieces.batches():
		var vertices: PackedVector3Array = PackedVector3Array()
		var normals: PackedVector3Array = PackedVector3Array()
		for piece: PackedFloat64Array in _route_pieces.pieces_of(batch):
			var corners: PackedVector3Array = RoutePieces.corners(_course, piece, known)
			append_piece_triangles(corners, vertices, normals)
			if piece[RoutePieces.SOLID] > 0.5:
				var shape: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
				shape.points = corners
				var collider: CollisionShape3D = CollisionShape3D.new()
				collider.shape = shape
				_collider_body.add_child(collider)
				_collider_points.append(corners)
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, _material(PIECE_COLOR_KEYS.get(batch, batch)))
		var node: MeshInstance3D = MeshInstance3D.new()
		node.name = String(batch)
		node.mesh = mesh
		if FLAT_BATCHES.has(batch):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_piece_nodes[batch] = node


## The arrows of the branch previews, flat on the surface of their lanes.
func _add_arrows() -> void:
	for arrow: Dictionary in _route_pieces.arrows():
		var branch: bool = arrow["branch"]
		var route_id: int = arrow["route"]
		var s: float = arrow["s"]
		var lane: int = arrow["lane"]
		var node: MeshInstance3D = MeshInstance3D.new()
		node.name = "%s%d_%d" % [ARROW_NODE_PREFIX, int(arrow["preview"]), lane]
		node.mesh = _arrow_mesh(branch)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var frame: Transform3D = _course.centerline_transform(route_id, s)
		node.transform = Transform3D(frame.basis * Basis(Vector3.UP,
				-float(int(arrow["turn"])) * deg_to_rad(ARROW_TURN_DEG)),
				_course.to_world(route_id, s, _course.lane_center_on(route_id, lane), ARROW_LIFT_M))
		add_child(node)
		_arrow_nodes[String(node.name)] = node


## The outline of an arrow as triangles in metres across (x) and forward (y) of its lane: a shaft
## and one head, or for a lane that the fork takes a shorter shaft and two heads one behind the
## other.
static func arrow_outline(branch: bool) -> PackedVector2Array:
	var shaft_end: float = ARROW_HEAD_M - ARROW_SECOND_HEAD_M if branch else ARROW_HEAD_M
	var points: PackedVector2Array = PackedVector2Array([
		Vector2(-ARROW_SHAFT_HALF_M, ARROW_TAIL_M), Vector2(ARROW_SHAFT_HALF_M, ARROW_TAIL_M),
		Vector2(ARROW_SHAFT_HALF_M, shaft_end),
		Vector2(-ARROW_SHAFT_HALF_M, ARROW_TAIL_M), Vector2(ARROW_SHAFT_HALF_M, shaft_end),
		Vector2(-ARROW_SHAFT_HALF_M, shaft_end),
	])
	var bases: PackedFloat64Array = PackedFloat64Array([ARROW_HEAD_M])
	if branch:
		bases = PackedFloat64Array([ARROW_HEAD_M - ARROW_SECOND_HEAD_M, ARROW_HEAD_M])
	for base: float in bases:
		var tip: float = base + ARROW_TIP_M - ARROW_HEAD_M
		if branch and base < ARROW_HEAD_M:
			tip = ARROW_HEAD_M - ARROW_HEAD_GAP_M
		points.append_array([Vector2(-ARROW_HEAD_HALF_M, base), Vector2(ARROW_HEAD_HALF_M, base),
				Vector2(0.0, tip)])
	return points


## The flat mesh of an arrow (`arrow_outline`, forward along -z), wound clockwise seen from above.
func _arrow_mesh(branch: bool) -> Mesh:
	var key: String = "arrow|%s" % branch
	if not _meshes.has(key):
		var outline: PackedVector2Array = arrow_outline(branch)
		var vertices: PackedVector3Array = PackedVector3Array()
		var normals: PackedVector3Array = PackedVector3Array()
		for first: int in range(0, outline.size(), 3):
			var a: Vector3 = Vector3(outline[first].x, 0.0, -outline[first].y)
			var b: Vector3 = Vector3(outline[first + 1].x, 0.0, -outline[first + 1].y)
			var c: Vector3 = Vector3(outline[first + 2].x, 0.0, -outline[first + 2].y)
			if (b - a).cross(c - a).y > 0.0:
				var swap: Vector3 = b
				b = c
				c = swap
			vertices.append_array([a, b, c])
			normals.append_array([Vector3.UP, Vector3.UP, Vector3.UP])
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		var mesh: ArrayMesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, _material(ARROW_BRANCH if branch else ARROW_STAY))
		_meshes[key] = mesh
	return _meshes[key]


## The wedges of the ramps and the markings of the landing surfaces of the marked launches of a
## straight, level course, where a prism on the level frame of the middle of a ramp is its solid.
## A lane is the stretch of `lane_width_m` around its centre: the movement puts a racer on a ramp
## while the lane nearest to its centre is one of the lanes of the ramp.
func _add_launches() -> void:
	if _course.opportunity_set == null:
		return
	for launch: LaunchOpportunity in _course.opportunity_set.launches:
		if launch == null or launch.ramp == null:
			continue
		var ramp: LaunchRamp = launch.ramp
		var ramp_length: float = ramp.lip_s - ramp.start_s
		for lane: int in ramp.lanes:
			var wedge: MeshInstance3D = _add_launch_node(
					"%s%d_%d" % [RAMP_NODE_PREFIX, ramp.id, lane],
					_wedge_mesh(Vector3(ramp_length, ramp.lip_height_m, _course.lane_width_m)))
			# The prism rises along its own x axis, towards its far end; a quarter turn about the
			# up axis of the centreline frame points that axis along the route, to the lip.
			var s_mid: float = 0.5 * (ramp.start_s + ramp.lip_s)
			wedge.transform = Transform3D(_course.centerline_transform(ramp.route_id, s_mid).basis
					* Basis(Vector3.UP, 0.5 * PI), _course.to_world(ramp.route_id, s_mid,
					_course.lane_center(lane), 0.5 * ramp.lip_height_m))
		var landing_length: float = launch.landing_end_s - launch.landing_start_s
		var landing_mid: float = 0.5 * (launch.landing_start_s + launch.landing_end_s)
		for lane: int in launch.landing_lanes:
			var mark: MeshInstance3D = _add_launch_node("%s%d_%d" % [LANDING_NODE_PREFIX,
					launch.landing_id, lane], _box_mesh(KIND_LANDING, Vector3(_course.lane_width_m,
					LANDING_MARK_HEIGHT_M, landing_length), false))
			mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mark.transform = Transform3D(_course.centerline_transform(ramp.route_id,
					landing_mid).basis, _course.to_world(ramp.route_id, landing_mid,
					_course.lane_center(lane), 0.5 * LANDING_MARK_HEIGHT_M))


func _add_launch_node(node_name: String, mesh: Mesh) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	add_child(node)
	_launch_nodes[node_name] = node
	return node


func _add_proxy(proxy: CollisionProxy, index: int) -> void:
	var kind: StringName = kind_of(proxy)
	var length: float = proxy.s_max - proxy.s_min
	var width: float = proxy.lateral_max - proxy.lateral_min
	var height: float = proxy.height_max - proxy.height_min
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = PROXY_NODE_PREFIX + str(proxy.id)
	var lift: float = 0.5 * height
	if kind == KIND_GAP:
		# A box seen from the inside: floor and walls of a pit below the footprint.
		node.mesh = _box_mesh(kind, Vector3(width, PIT_DEPTH_M, length), true)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lift = -0.5 * PIT_DEPTH_M
	elif kind == KIND_MOVING:
		var body_height: float = height * MOVING_BODY_SHARE
		node.mesh = _box_mesh(kind, Vector3(width, body_height, length), false)
		lift = 0.5 * body_height
		var roof: MeshInstance3D = MeshInstance3D.new()
		roof.name = ROOF_NODE_NAME
		roof.mesh = _roof_mesh(kind, Vector3(width, height - body_height, length))
		roof.position = Vector3(0.0, 0.5 * height, 0.0)
		node.add_child(roof)
	else:
		node.mesh = _box_mesh(kind, Vector3(width, height, length), false)
	add_child(node)
	_proxy_nodes[proxy.id] = node
	_place(node, index, lift, 0, 0, 0.0)
	if proxy.schedule != null:
		_moving_nodes.append(node)
		_moving_indices.append(index)
		_moving_lifts.append(lift)


## Puts the visual of a proxy at the box that the field gives it between two race ticks.
func _place(node: MeshInstance3D, index: int, lift: float, previous_race_tick: int,
		current_race_tick: int, fraction: float) -> void:
	var weight: float = clampf(fraction, 0.0, 1.0)
	var s_mid: float = 0.5 * (_bound(index, HazardField.S_MIN, previous_race_tick,
			current_race_tick, weight) + _bound(index, HazardField.S_MAX, previous_race_tick,
			current_race_tick, weight))
	var lateral_mid: float = 0.5 * (_bound(index, HazardField.LATERAL_MIN, previous_race_tick,
			current_race_tick, weight) + _bound(index, HazardField.LATERAL_MAX,
			previous_race_tick, current_race_tick, weight))
	var bottom: float = _bound(index, HazardField.HEIGHT_MIN, previous_race_tick,
			current_race_tick, weight)
	var route_id: int = _proxies[index].route_id
	var frame: Transform3D = _course.centerline_transform(route_id, s_mid)
	node.transform = Transform3D(frame.basis,
			_course.to_world(route_id, s_mid, lateral_mid, bottom + lift))


func _bound(index: int, bound: int, previous_race_tick: int, current_race_tick: int,
		weight: float) -> float:
	return lerpf(_field.bound_at(index, bound, previous_race_tick),
			_field.bound_at(index, bound, current_race_tick), weight)


func _material(color_key: StringName) -> StandardMaterial3D:
	if not _materials.has(color_key):
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = COLORS.get(color_key, Color(1.0, 0.0, 1.0))
		material.roughness = 0.9
		_materials[color_key] = material
	return _materials[color_key]


## A box mesh of the given size (across, up, along) for a kind; equal boxes share one mesh.
func _box_mesh(kind: StringName, size: Vector3, seen_from_inside: bool) -> Mesh:
	var key: String = "box|%s|%s|%s" % [kind, size, seen_from_inside]
	if not _meshes.has(key):
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = size
		mesh.flip_faces = seen_from_inside
		mesh.material = _material(kind)
		_meshes[key] = mesh
	return _meshes[key]


## A wedge of the given size (along its rise, up, across): a right triangle of the length and the
## height, its top edge straight above the far end of its base (`left_to_right` 1), extruded
## across. Equal wedges share one mesh.
func _wedge_mesh(size: Vector3) -> Mesh:
	var key: String = "wedge|%s" % size
	if not _meshes.has(key):
		var mesh: PrismMesh = PrismMesh.new()
		mesh.size = size
		mesh.left_to_right = 1.0
		mesh.material = _material(KIND_RAMP)
		_meshes[key] = mesh
	return _meshes[key]


## A gable: a triangle across the lane, as long as the box below it.
func _roof_mesh(kind: StringName, size: Vector3) -> Mesh:
	var key: String = "roof|%s|%s" % [kind, size]
	if not _meshes.has(key):
		var mesh: PrismMesh = PrismMesh.new()
		mesh.size = size
		mesh.left_to_right = 0.5
		mesh.material = _material(kind)
		_meshes[key] = mesh
	return _meshes[key]
