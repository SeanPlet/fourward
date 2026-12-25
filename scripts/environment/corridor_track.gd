class_name CorridorTrack
extends RefCounted
## Tier A details of a corridor course (09, "playable corridor"), around the greybox visuals of
## `CourseVisuals`: railings on both route edges, a gantry (scenes/track_segments/
## corridor_gantry.tscn) over every checkpoint and the finish, warning marks that make the
## silhouette of each hazard kind readable (stripes on a low barricade, a duck band on an
## overhead sign, a band on a blocker, warning strips before and after a gap), one token per
## segment, and the rails and lit windows of the train-like blocker. Collision is decided by the
## proxies of the course and never by these meshes (TD-004); the gantries carry colliders on
## the layer of solid scenery for the collision avoidance of the follow camera only.
## TEMPORARY performance-prototype content (task 01-stress-corridor), not the art of Phase 08.

const GANTRY_SCENE_PATH: String = "res://scenes/track_segments/corridor_gantry.tscn"
const GANTRY_BANNER_NODE: NodePath = ^"Banner"
const KIND_GANTRY: String = "gantry"
const KIND_TOKEN: String = "token"
const KIND_TRAIN_CAR: String = "train_car"
## The railing stands just outside the edge of the track and inside the gate posts.
const RAILING_OFFSET_M: float = 0.3
const RAILING_BAY_M: float = 4.0
const RAILING_HEIGHT_M: float = 1.1
const RAILING_RANGE_M: float = 340.0
const DETAIL_RANGE_M: float = 420.0
const TOKEN_HEIGHT_M: float = 1.1
const TOKEN_SIZE_M: Vector3 = Vector3(0.9, 0.12, 0.9)
## A token keeps this distance along the course from every proxy in its lane.
const TOKEN_CLEARANCE_M: float = 12.0
const TOKEN_LANES: PackedInt32Array = [0, 1, 2, 3]
const RAIL_HALF_GAUGE_M: float = 0.72
const RAILING_COLOR: Color = Color(0.92, 0.92, 0.95)
const BOARD_COLORS: PackedColorArray = [Color(0.93, 0.32, 0.62), Color(0.98, 0.95, 0.97)]
const STRIPE_COLOR: Color = Color(0.98, 0.97, 0.95)
const WARNING_COLOR: Color = Color(1.0, 0.82, 0.1)
const CHECKPOINT_BANNER: Color = Color(0.55, 0.3, 0.88)
const FINISH_BANNER: Color = Color(0.92, 0.26, 0.58)
const WINDOW_COLOR: Color = Color(1.0, 0.84, 0.55)
const TRAIN_STRIPE_COLOR: Color = Color(0.2, 0.75, 1.0)

var _kit: SceneryKit = null
var _course: RaceCourse = null
var _proxies: Array[CollisionProxy] = []
## World position and `s` of each token, in rising `s`.
var token_points: Array[Vector3] = []
var token_s: PackedFloat64Array = PackedFloat64Array()


func _init(kit: SceneryKit) -> void:
	_kit = kit
	_course = kit.get_course()
	_proxies = _course.build_proxies()


## Railings, hazard marks and the token of one segment from `s0` to `s0 + length` (track layer).
func build_segment(holder: Node3D, segment: int, s0: float, length: float,
		generator: RandomNumberGenerator) -> void:
	var layer: String = "track"
	var tier_a: Node3D = SceneryKit.add_holder(holder, "tier_A", "A")
	var from_s: float = maxf(s0, -CourseVisuals.RUN_IN_M)
	var to_s: float = minf(s0 + length, _course.route_length_m)
	if to_s - from_s > 0.5:
		_add_railings(tier_a, layer, segment, from_s, to_s)
	_add_hazard_marks(tier_a, layer, segment, s0, length)
	_add_token(tier_a, layer, segment, s0, length, generator)


## A gantry over every checkpoint and over the finish (track layer).
func build_gantries(holder: Node3D, segment_length: float) -> void:
	var tier_a: Node3D = SceneryKit.add_holder(holder, "gantries", "A")
	var scene: PackedScene = load(GANTRY_SCENE_PATH) as PackedScene
	var gates: PackedFloat64Array = _course.checkpoints.duplicate()
	gates.append(_course.finish_s)
	for index: int in gates.size():
		var gate: float = gates[index]
		var gantry: Node3D = scene.instantiate() as Node3D
		gantry.name = "gantry_%d" % index
		var frame: Transform3D = _course.centerline_transform(0, gate)
		gantry.transform = Transform3D(frame.basis, _course.to_world(0, gate, 0.0, 0.0))
		var finish: bool = index == gates.size() - 1
		var banner: MeshInstance3D = gantry.get_node(GANTRY_BANNER_NODE) as MeshInstance3D
		banner.material_override = _gantry_banner(finish)
		tier_a.add_child(gantry)
		_kit.note("track", floori(gate / segment_length), KIND_GANTRY, gantry.transform,
				1 if finish else 0)


## Writes what a `CourseVisuals` drew into the manifest of `layer`: every box of its static
## batches and every proxy visual, so that the hash of the layer covers the course.
func note_course(visuals: CourseVisuals, layer: String, segment_length: float) -> void:
	var batches: Array[StringName] = [
		CourseVisuals.BATCH_SURFACE, CourseVisuals.BATCH_LINES, CourseVisuals.BATCH_EDGES,
		CourseVisuals.BATCH_START, CourseVisuals.BATCH_CHECKPOINTS, CourseVisuals.BATCH_FINISH,
		CourseVisuals.BATCH_FINISH_DARK,
	]
	for batch: StringName in batches:
		for box: AABB in visuals.batch_boxes(batch):
			var center: Vector3 = box.get_center()
			_kit.note(layer, floori(-center.z / segment_length), String(batch),
					Transform3D(Basis.from_scale(box.size), center))
	for proxy: CollisionProxy in _proxies:
		var node: MeshInstance3D = visuals.proxy_node(proxy.id)
		if node == null:
			continue
		var size: Vector3 = Vector3(proxy.lateral_max - proxy.lateral_min,
				proxy.height_max - proxy.height_min, proxy.s_max - proxy.s_min)
		var mid_s: float = 0.5 * (proxy.s_min + proxy.s_max)
		var kind: String = KIND_TRAIN_CAR if proxy.schedule != null else (
				"proxy_%s" % CourseVisuals.kind_of(proxy))
		_kit.note(layer, floori(mid_s / segment_length), kind,
				Transform3D(Basis.from_scale(size), node.position), proxy.id)


## The train layer around the moving proxies of `visuals`: rails along the reach of each car,
## in pieces per segment, and lit windows and a stripe on each car (they move with the car).
func build_train(holder: Node3D, visuals: CourseVisuals, segment_length: float) -> void:
	var layer: String = "train"
	var tier_a: Node3D = SceneryKit.add_holder(holder, "tier_A", "A")
	var reach_from: float = INF
	var reach_to: float = -INF
	var lateral: float = 0.0
	for proxy: CollisionProxy in _proxies:
		if proxy.schedule == null:
			continue
		var node: MeshInstance3D = visuals.proxy_node(proxy.id)
		if node == null:
			continue
		reach_from = minf(reach_from, proxy.s_min + minf(proxy.schedule.delta_s, 0.0))
		reach_to = maxf(reach_to, proxy.s_max + maxf(proxy.schedule.delta_s, 0.0))
		lateral = 0.5 * (proxy.lateral_min + proxy.lateral_max)
		_add_car_details(node, proxy, segment_length)
	if reach_to <= reach_from:
		return
	var first: int = floori(reach_from / segment_length)
	var last: int = floori(reach_to / segment_length)
	for segment: int in range(first, last + 1):
		var from_s: float = maxf(reach_from, float(segment) * segment_length)
		var to_s: float = minf(reach_to, float(segment + 1) * segment_length)
		if to_s - from_s < 0.5:
			continue
		var rails: Array[Transform3D] = []
		for offset: float in [-RAIL_HALF_GAUGE_M, RAIL_HALF_GAUGE_M]:
			rails.append(_kit.place_centered(0.5 * (from_s + to_s), lateral + offset, 0.0,
					Vector3(0.08, 0.06, to_s - from_s)))
		_kit.add_multimesh(tier_a, layer, segment, "rail", _kit.unit_box,
				_kit.material("rail", Color(0.72, 0.72, 0.78)), rails, PackedColorArray(), false,
				RAILING_RANGE_M)


## The `s` of the next token at or after `s`, or INF.
func next_token_s(s: float) -> float:
	for value: float in token_s:
		if value >= s:
			return value
	return INF


func _add_railings(tier_a: Node3D, layer: String, segment: int, from_s: float,
		to_s: float) -> void:
	var half_width: float = 0.5 * float(_course.lane_count) * _course.lane_width_m
	var across: float = half_width + CourseVisuals.EDGE_WIDTH_M + RAILING_OFFSET_M
	var parts: Array[Transform3D] = []
	var tints: PackedColorArray = PackedColorArray()
	var kinds: PackedStringArray = PackedStringArray()
	var length: float = to_s - from_s
	var bays: int = maxi(roundi(length / RAILING_BAY_M), 1)
	var bay: float = length / float(bays)
	for side: float in [-1.0, 1.0]:
		var lateral: float = side * across
		for height: float in [RAILING_HEIGHT_M - 0.05, 0.62]:
			parts.append(_kit.place_centered(from_s + 0.5 * length, lateral, height - 0.035,
					Vector3(0.07, 0.07, length)))
			tints.append(RAILING_COLOR)
			kinds.append("railing_rail")
		for index: int in bays + 1:
			parts.append(_kit.place_centered(from_s + float(index) * bay, lateral, 0.0,
					Vector3(0.08, RAILING_HEIGHT_M, 0.08)))
			tints.append(RAILING_COLOR)
			kinds.append("railing_post")
		for index: int in bays:
			parts.append(_kit.place_centered(from_s + (float(index) + 0.5) * bay,
					lateral + side * 0.03, 0.08, Vector3(0.04, 0.44, bay - 0.2)))
			tints.append(BOARD_COLORS[posmod(index + segment, BOARD_COLORS.size())])
			kinds.append("railing_board")
	_kit.add_multimesh(tier_a, layer, segment, "railing", _kit.unit_box,
			_kit.material("railing", Color.WHITE, 0.0, false, true), parts, tints, true,
			RAILING_RANGE_M, 0.0, PackedColorArray(), kinds)


func _add_hazard_marks(tier_a: Node3D, layer: String, segment: int, s0: float,
		length: float) -> void:
	var marks: Array[Transform3D] = []
	var tints: PackedColorArray = PackedColorArray()
	var kinds: PackedStringArray = PackedStringArray()
	for proxy: CollisionProxy in _proxies:
		if proxy.schedule != null or proxy.s_min < s0 or proxy.s_min >= s0 + length:
			continue
		var width: float = proxy.lateral_max - proxy.lateral_min
		var mid: float = 0.5 * (proxy.lateral_min + proxy.lateral_max)
		# The face that the racers run at is the one at `s_min`.
		var front: float = proxy.s_min - 0.012
		var kind: StringName = CourseVisuals.kind_of(proxy)
		if kind == CollisionProxy.TAG_LOW:
			for offset: float in [-0.3 * width, 0.0, 0.3 * width]:
				marks.append(_kit.place_centered(front, mid + offset, proxy.height_min,
						Vector3(0.22, proxy.height_max - proxy.height_min, 0.02)))
				tints.append(STRIPE_COLOR)
				kinds.append("stripe")
		elif kind == CollisionProxy.TAG_OVERHEAD:
			marks.append(_kit.place_centered(front, mid, proxy.height_min,
					Vector3(width, 0.14, 0.02)))
			tints.append(WARNING_COLOR)
			kinds.append("duck_band")
			for offset: float in [-0.4 * width, 0.4 * width]:
				marks.append(_kit.place_centered(0.5 * (proxy.s_min + proxy.s_max),
						mid + offset, proxy.height_max, Vector3(0.08, 0.8, 0.08)))
				tints.append(Color(0.2, 0.2, 0.24))
				kinds.append("strap")
		elif kind == CollisionProxy.TAG_BLOCKS:
			marks.append(_kit.place_centered(front, mid, 1.3, Vector3(width, 0.32, 0.02)))
			tints.append(WARNING_COLOR)
			kinds.append("warning_band")
		elif kind == CourseVisuals.KIND_GAP:
			for edge: float in [proxy.s_min - 0.5, proxy.s_max + 0.5]:
				marks.append(_kit.place_centered(edge, mid, 0.0, Vector3(width, 0.025, 0.5)))
				tints.append(WARNING_COLOR)
				kinds.append("gap_strip")
	if marks.is_empty():
		return
	_kit.add_multimesh(tier_a, layer, segment, "hazard_marks", _kit.unit_box,
			_kit.material("hazard_mark", Color.WHITE, 0.0, false, true), marks, tints, false,
			DETAIL_RANGE_M, 0.0, PackedColorArray(), kinds)


## The token of one segment without its mesh: only `token_points` and `token_s` grow, so that
## the glow of the effects finds the tokens when the track itself is not built. The token is
## the only random draw of a segment of the track, so the same stream gives the same token as
## `build_segment`.
func plan_token(s0: float, length: float, generator: RandomNumberGenerator) -> void:
	var place: Dictionary = _token_place(s0, length, generator)
	if not place.is_empty():
		token_points.append(place["center"])
		token_s.append(place["s"])


func _add_token(tier_a: Node3D, layer: String, segment: int, s0: float, length: float,
		generator: RandomNumberGenerator) -> void:
	var place: Dictionary = _token_place(s0, length, generator)
	if place.is_empty():
		return
	var probe: float = place["s"]
	var center: Vector3 = place["center"]
	var basis: Basis = (_course.centerline_transform(0, probe).basis
			* Basis(Vector3.RIGHT, 0.5 * PI) * Basis.from_scale(TOKEN_SIZE_M))
	_kit.add_mesh(tier_a, layer, segment, KIND_TOKEN, _kit.unit_cylinder,
			Transform3D(basis, center),
			_kit.material("token", Color(1.0, 0.78, 0.18), 1.4), false)
	token_points.append(center)
	token_s.append(probe)


## Where the token of a segment stands: `{"s", "center"}`, or empty when no lane is free.
func _token_place(s0: float, length: float, generator: RandomNumberGenerator) -> Dictionary:
	var at: float = s0 + 0.5 * length + generator.randf_range(-20.0, 20.0)
	var first_lane: int = generator.randi_range(0, TOKEN_LANES.size() - 1)
	for attempt: int in 8:
		var probe: float = at + 7.0 * float(attempt)
		if probe < 10.0 or probe > _course.finish_s - 10.0:
			continue
		for step: int in TOKEN_LANES.size():
			var lane: int = TOKEN_LANES[posmod(first_lane + step, TOKEN_LANES.size())]
			if _lane_free(lane, probe):
				return {
					"s": probe,
					"center": _course.to_world(0, probe, _course.lane_center(lane),
							TOKEN_HEIGHT_M),
				}
	return {}


func _lane_free(lane: int, s: float) -> bool:
	var lateral: float = _course.lane_center(lane)
	for proxy: CollisionProxy in _proxies:
		if lateral < proxy.lateral_min or lateral > proxy.lateral_max:
			continue
		var reach_from: float = proxy.s_min
		var reach_to: float = proxy.s_max
		if proxy.schedule != null:
			reach_from += minf(proxy.schedule.delta_s, 0.0)
			reach_to += maxf(proxy.schedule.delta_s, 0.0)
		if s > reach_from - TOKEN_CLEARANCE_M and s < reach_to + TOKEN_CLEARANCE_M:
			return false
	return true


## Lit windows and a stripe on both sides of one car; children of its visual, so they follow
## the schedule. The origin of the visual is the middle of the box below the gable.
func _add_car_details(node: MeshInstance3D, proxy: CollisionProxy,
		segment_length: float) -> void:
	var width: float = proxy.lateral_max - proxy.lateral_min
	var length: float = proxy.s_max - proxy.s_min
	var body: float = (proxy.height_max - proxy.height_min) * CourseVisuals.MOVING_BODY_SHARE
	var windows: MeshInstance3D = MeshInstance3D.new()
	windows.name = "windows"
	windows.mesh = _kit.unit_box
	windows.material_override = _kit.material("train_windows", WINDOW_COLOR, 1.6)
	windows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	windows.transform = Transform3D(Basis.from_scale(Vector3(width + 0.04, 0.7, length - 1.6)),
			Vector3(0.0, 0.18 * body, 0.0))
	node.add_child(windows)
	var stripe: MeshInstance3D = MeshInstance3D.new()
	stripe.name = "stripe"
	stripe.mesh = _kit.unit_box
	stripe.material_override = _kit.material("train_stripe", TRAIN_STRIPE_COLOR, 0.8)
	stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stripe.transform = Transform3D(Basis.from_scale(Vector3(width + 0.06, 0.22, length - 0.4)),
			Vector3(0.0, -0.3 * body, 0.0))
	node.add_child(stripe)
	for part: MeshInstance3D in [windows, stripe]:
		_kit.note("train", floori(-node.position.z / segment_length), "car_%s" % part.name,
				node.transform * part.transform, proxy.id)


func _gantry_banner(finish: bool) -> Material:
	var key: String = "gantry_banner_finish" if finish else "gantry_banner_checkpoint"
	if _kit.has_material(key):
		return _kit.get_material(key)
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.albedo_texture = _kit.textures.banner()
	made.albedo_color = FINISH_BANNER if finish else CHECKPOINT_BANNER
	made.emission_enabled = true
	made.emission = made.albedo_color
	made.emission_energy_multiplier = 0.35
	made.roughness = 0.9
	return _kit.keep_material(key, made)
