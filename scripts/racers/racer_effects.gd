class_name RacerEffects
extends Node3D
## Draws the FLOW effects of one racer (`RacerEffectsModel`; task 02-flow-hud-feedback; TD-053):
## one `MultiMeshInstance3D` per shape, each with as many instances as the cap of its effect, made
## once in `configure`. The sparks, streaks and bands hold each particle as it was born, from the
## instance data of the model (`RacerEffectsModel.write_instances`), and their shaders move and
## fade it by the race time of the drawn moment, which is handed to them once per frame (`now`;
## assets/effects/racer_effect_spark.gdshader, racer_effect_fade.gdshader): a buffer is handed
## over only in a frame in which a particle of it was born or died (KI-071). The pips are placed
## instance by instance. The sparks of the three tiers have three shapes
## (a square, a triangle, a diamond), the lit pips the shape of their tier and the unlit pips a
## ring, so a tier differs by shape as well as by colour (01: "tier colour plus shape/label
## communicates state"). The streaks of a trail and the accent band of an Overdrive lie flat
## behind the shoes. Colours are names of the palette of the theme; the accent is the colour of
## the athlete. Unshaded, without shadows. TEMPORARY: the effects of Phase 09 replace these
## shapes; nothing here is final art.
##
## It reads copies of state through its model and writes nothing (R6). The node stands at the
## origin of the world: every instance is placed in world coordinates.
##
## Two layouts (task 03-traversal-feedback; KI-071): `PER_SHAPE` is the layout of Phase 02 above,
## nine multimeshes by node name, which the benchmark harness of scripts/benchmark reads by those
## names; it stays the default until the performance task of Phase 03 moves the harness. `MERGED`
## draws the same instances with three multimeshes: "Sparks" (every spark, the shape of an
## instance chosen by the drawing from one mesh of all shapes, `merged_mesh`), "Pips" (the lit and
## the unlit pips) and "Streaks" (the streaks of the trail, then the bands of an Overdrive over
## them, the order in which the renderer drew the two multimeshes of `PER_SHAPE`). The race screen
## uses `MERGED`. The layout is set before the first `configure`.
##
## The grind sparks of a rail (task 03-traversal-feedback; TD-064) are drawn in the layout `MERGED`
## only, by "Sparks" after the sparks of the tiers, as pink stars (the shape `GRIND_SHAPE` of the
## merged spark mesh, `grind_spark_mesh`); `PER_SHAPE` keeps the nine multimeshes of Phase 02 and
## draws none.

enum Layout { PER_SHAPE, MERGED }

const SPARK_NAMES: PackedStringArray = ["SparksTier1", "SparksTier2", "SparksTier3"]
const PIP_NAMES: PackedStringArray = ["PipsTier1", "PipsTier2", "PipsTier3"]
## The parts of the layout `PER_SHAPE` by node name, as `get_drawn_count` also counts them in the
## layout `MERGED`.
const PART_NAMES: PackedStringArray = [
	"SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1", "PipsTier2", "PipsTier3",
	"PipsUnlit", "Trail", "Accent",
]
## The three multimeshes of the layout `MERGED`.
const MERGED_NAMES: PackedStringArray = ["Sparks", "Pips", "Streaks"]
## The grind sparks as a part of "Sparks" (`get_drawn_count`), and their shape in the merged spark
## mesh, after the three tier shapes.
const GRIND_PART: String = "GrindSparks"
const GRIND_SHAPE: int = 3
const SPARK_SHADER: Shader = preload("res://assets/effects/racer_effect_spark.gdshader")
const FADE_SHADER: Shader = preload("res://assets/effects/racer_effect_fade.gdshader")
const MERGED_SPARK_SHADER: Shader = preload(
		"res://assets/effects/racer_effect_spark_merged.gdshader")
const MERGED_PIP_SHADER: Shader = preload("res://assets/effects/racer_effect_pip_merged.gdshader")
## The shape of the ring of an unlit pip in the merged pip mesh, after the three tier shapes.
const RING_SHAPE: int = 3
## In the layout `MERGED` the alpha of the instance colour of a spark holds the index of its shape
## in steps of this share (racer_effect_spark_merged.gdshader).
const SHAPE_ALPHA_STEP: float = 0.25

## Set before the first `configure`; a later change takes effect in no built node.
var layout: Layout = Layout.PER_SHAPE
var _model: RacerEffectsModel = RacerEffectsModel.new()
var _config: RacerEffectsConfig = null
var _sparks: Array[MultiMesh] = []
var _pips_lit: Array[MultiMesh] = []
var _pips_unlit: MultiMesh = null
var _trail: MultiMesh = null
var _accent: MultiMesh = null
var _tier_colors: Array[Color] = []
## The colour of a trail by `RacerEffectsModel.TrailSource` (`source_color`).
var _source_colors: Array[Color] = []
## The colours of the palette of the theme, read in `configure` (no colour is written here).
var _boost_color: Color
var _overdrive_color: Color
var _unlit_color: Color
var _grind_color: Color
var _built: bool = false
## One material for the sparks of the three tiers, one for the streaks and the bands.
var _spark_material: ShaderMaterial = null
var _fade_material: ShaderMaterial = null
## The race time handed to the materials last, and the versions of the instance data handed over
## last (-1: none yet).
var _drawn_now: float = RacerEffectsModel.NO_TIME
var _spark_versions: PackedInt32Array = PackedInt32Array([-1, -1, -1])
var _trail_version: int = -1
var _accent_version: int = -1
var _grind_version: int = -1
## The counts of drawn pips handed to the multimeshes (lit pips by tier, then the unlit ones).
var _pip_counts: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
## The layout `MERGED`: its three multimeshes, the shape handed to each pip instance last (-1:
## none), the drawn pips handed over last, and the drawn instances of each part of `PART_NAMES`.
var _merged_sparks: MultiMesh = null
var _merged_pips: MultiMesh = null
var _merged_streaks: MultiMesh = null
var _merged_pip_shapes: PackedInt32Array = PackedInt32Array([-1, -1, -1])
var _merged_pips_drawn: int = 0
var _part_counts: Dictionary[String, int] = {}
## The instance data handed to "Sparks" and "Streaks" last (`get_merged_buffer`).
var _merged_buffers: Dictionary[String, PackedFloat32Array] = {}


## Builds the instances once and takes the seed and the athlete colour of the racer; a later call
## keeps the instances and starts the effects again.
func configure(config: RacerEffectsConfig, racer_seed: int, accent: Color) -> void:
	_config = config
	_model.configure(config, racer_seed, accent)
	_tier_colors.clear()
	for color_name: StringName in config.tier_colors:
		_tier_colors.append(UiTheme.color(color_name))
	_boost_color = UiTheme.color(config.boost_color)
	_overdrive_color = UiTheme.color(config.overdrive_color)
	_unlit_color = UiTheme.color(config.unlit_color)
	_grind_color = UiTheme.color(config.grind_spark_color)
	_source_colors.clear()
	for source: int in RacerEffectsModel.TrailSource.size():
		_source_colors.append(source_color(source as RacerEffectsModel.TrailSource))
	if not _built:
		_build(config)
	_spark_material.set_shader_parameter(&"life", config.spark_seconds)
	_spark_material.set_shader_parameter(&"gravity", config.spark_gravity_mps2)
	_spark_material.set_shader_parameter(&"reference_age", _model.get_spark_reference_age())
	_fade_material.set_shader_parameter(&"life", config.trail_seconds)
	# The shader moves a spark from where it was born: the bounds of the multimesh, made from the
	# places of birth, grow by the farthest it can fly in its life.
	var reach: float = (config.spark_speed_mps * config.spark_seconds
			+ 0.5 * config.spark_gravity_mps2 * config.spark_seconds * config.spark_seconds)
	if _merged_sparks != null:
		# "Sparks" also draws the grind sparks, which may leave the rail faster.
		var grind_reach: float = (config.grind_spark_speed_mps * config.spark_seconds
				+ 0.5 * config.spark_gravity_mps2 * config.spark_seconds * config.spark_seconds)
		(get_node(MERGED_NAMES[0]) as GeometryInstance3D).extra_cull_margin = maxf(reach,
				grind_reach)
		# The colours and shapes of the pips are handed over again with the next frame.
		_merged_pip_shapes.fill(-1)
		return
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		(get_node(SPARK_NAMES[tier]) as GeometryInstance3D).extra_cull_margin = reach
		# The colour of the lit pips of a tier is the colour of that tier.
		for index: int in RacerEffectsConfig.PIP_COUNT:
			_pips_lit[tier].set_instance_color(index, _tier_colors[tier])
	for index: int in RacerEffectsConfig.PIP_COUNT:
		_pips_unlit.set_instance_color(index, _unlit_color)


func _build(config: RacerEffectsConfig) -> void:
	_built = true
	_spark_material = ShaderMaterial.new()
	_spark_material.shader = SPARK_SHADER if layout == Layout.PER_SHAPE else MERGED_SPARK_SHADER
	_fade_material = ShaderMaterial.new()
	_fade_material.shader = FADE_SHADER
	if layout == Layout.MERGED:
		_build_merged(config)
		return
	var shapes: Array[Mesh] = tier_meshes()
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		_sparks.append(_add_instances(SPARK_NAMES[tier], shapes[tier], config.spark_cap,
				_spark_material))
		_pips_lit.append(_add_instances(PIP_NAMES[tier], shapes[tier],
				RacerEffectsConfig.PIP_COUNT, null))
	_pips_unlit = _add_instances("PipsUnlit", ring_mesh(), RacerEffectsConfig.PIP_COUNT, null)
	var streak: PlaneMesh = PlaneMesh.new()
	streak.size = Vector2.ONE
	_trail = _add_instances("Trail", streak, config.trail_cap, _fade_material)
	_accent = _add_instances("Accent", streak, config.accent_cap, _fade_material)


## The three multimeshes of the layout `MERGED`, with as many instances as the caps of their parts:
## the sparks (one pool of every tier, `spark_cap`, then the grind sparks, `grind_spark_cap`), the
## pips (three: as many lit as the charge and the others unlit) and the streaks (the streaks of the
## trail, then the bands of an Overdrive).
func _build_merged(config: RacerEffectsConfig) -> void:
	var spark_shapes: Array[Mesh] = tier_meshes()
	spark_shapes.append(grind_spark_mesh())
	_merged_sparks = _add_instances(MERGED_NAMES[0], merged_mesh(spark_shapes),
			config.spark_cap + config.grind_spark_cap, _spark_material)
	var pip_shapes: Array[Mesh] = tier_meshes()
	pip_shapes.append(ring_mesh())
	var pip_material: ShaderMaterial = ShaderMaterial.new()
	pip_material.shader = MERGED_PIP_SHADER
	_merged_pips = _add_instances(MERGED_NAMES[1], merged_mesh(pip_shapes),
			RacerEffectsConfig.PIP_COUNT, pip_material)
	var streak: PlaneMesh = PlaneMesh.new()
	streak.size = Vector2.ONE
	_merged_streaks = _add_instances(MERGED_NAMES[2], streak, config.trail_cap + config.accent_cap,
			_fade_material)


## The ring of an unlit pip at unit size.
static func ring_mesh() -> TorusMesh:
	var ring: TorusMesh = TorusMesh.new()
	ring.inner_radius = 0.3
	ring.outer_radius = 0.5
	ring.rings = 12
	ring.ring_segments = 6
	return ring


## One mesh that holds every shape of `shapes` (each a `PrimitiveMesh` or an `ArrayMesh` of one
## surface), in its own place: every vertex of shape N carries N in UV2.x, so that the drawing of
## the layout `MERGED` shows the shape of an instance and draws the vertices of the others as one
## point (racer_effect_spark_merged.gdshader, racer_effect_pip_merged.gdshader). The triangles of
## each shape are those of its own mesh.
static func merged_mesh(shapes: Array[Mesh]) -> ArrayMesh:
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var tags: PackedVector2Array = PackedVector2Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for shape: int in shapes.size():
		var arrays: Array = ((shapes[shape] as PrimitiveMesh).get_mesh_arrays()
				if shapes[shape] is PrimitiveMesh else shapes[shape].surface_get_arrays(0))
		var base: int = vertices.size()
		var shape_vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		vertices.append_array(shape_vertices)
		normals.append_array(arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
		for index: int in shape_vertices.size():
			tags.append(Vector2(float(shape), 0.0))
		var shape_indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if shape_indices.is_empty():
			for index: int in shape_vertices.size():
				indices.append(base + index)
		else:
			for index: int in shape_indices:
				indices.append(base + index)
	var surface: Array = []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_TEX_UV2] = tags
	surface[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	return mesh


## The shape of a grind spark at unit size: a star of two thin crossed bars, one across and one up,
## so that it differs by shape from the cube, the prism and the diamond of the tiers.
static func grind_spark_mesh() -> ArrayMesh:
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for bar: Vector3 in [Vector3(1.0, 0.22, 0.22), Vector3(0.22, 1.0, 0.22)]:
		var box: BoxMesh = BoxMesh.new()
		box.size = bar
		var arrays: Array = box.get_mesh_arrays()
		var base: int = vertices.size()
		vertices.append_array(arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		normals.append_array(arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
		for index: int in (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array):
			indices.append(base + index)
	var surface: Array = []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	return mesh


## The meshes of the tiers 1 to 3 at unit size: a cube, a triangular prism, a diamond.
static func tier_meshes() -> Array[Mesh]:
	var cube: BoxMesh = BoxMesh.new()
	var prism: PrismMesh = PrismMesh.new()
	prism.size = Vector3(1.0, 1.0, 0.35)
	var diamond: SphereMesh = SphereMesh.new()
	diamond.radial_segments = 4
	diamond.rings = 2
	return [cube, prism, diamond]


func get_model() -> RacerEffectsModel:
	return _model


func set_reduced_effects(reduced: bool) -> void:
	_model.reduced_effects = reduced


func is_reduced_effects() -> bool:
	return _model.reduced_effects


## A new race: no particle is left from the race before.
func reset() -> void:
	_model.reset()
	_draw_model()


## One frame: the model is advanced to the drawn moment (`RacerEffectsModel.advance`) and the
## instances are filled from it.
func show_frame(drawn_seconds: float, place: Transform3D, motion: MotionState,
		flow: FlowComponent) -> void:
	_model.advance(drawn_seconds, place, motion, flow)
	_draw_model()


## The instances that are drawn of a multimesh by its node name; in the layout `MERGED` also of a
## part by its name in the layout `PER_SHAPE` (`PART_NAMES`: the same instances, drawn by one of
## the three multimeshes); -1 for no such node or part.
func get_drawn_count(node_name: String) -> int:
	var holder: MultiMeshInstance3D = get_node_or_null(node_name) as MultiMeshInstance3D
	if holder == null or holder.multimesh == null:
		if _merged_sparks != null and (PART_NAMES.has(node_name) or node_name == GRIND_PART):
			return _part_counts.get(node_name, 0)
		return -1
	return holder.multimesh.visible_instance_count


## The `MultiMeshInstance3D` nodes of the effects (three in the layout `MERGED`, nine in the
## layout `PER_SHAPE`).
func get_multimesh_nodes() -> Array[MultiMeshInstance3D]:
	var found: Array[MultiMeshInstance3D] = []
	for child: Node in get_children():
		if child is MultiMeshInstance3D:
			found.append(child as MultiMeshInstance3D)
	return found


## The layout `MERGED`: the instance data handed over last to "Sparks" or "Streaks" (the drawn
## instances first, `STRIDE` floats each); empty before the first hand-over and in `PER_SHAPE`.
func get_merged_buffer(node_name: String) -> PackedFloat32Array:
	return _merged_buffers.get(node_name, PackedFloat32Array())


## The number of instances of a multimesh (its cap) by its node name; -1 for no such node.
func get_instance_cap(node_name: String) -> int:
	var holder: MultiMeshInstance3D = get_node_or_null(node_name) as MultiMeshInstance3D
	if holder == null or holder.multimesh == null:
		return -1
	return holder.multimesh.instance_count


## Draws the model at the moment drawn last: the race time goes to the two materials, and the
## instance data of the sparks, streaks and bands (`RacerEffectsModel.write_instances`) are handed
## over, with their counts, only when their version moved since the frame before: in a frame in
## which no particle was born or died, the multimeshes keep what they hold (KI-071: the instance
## data written in every frame cost about 0.15 ms of each frame with four racers at their caps,
## and before them two calls of the rendering server per instance about 0.4 ms).
func _draw_model() -> void:
	if not _built:
		return
	_model.write_instances(_tier_colors, _source_colors)
	var now: float = _model.get_now()
	if is_finite(now) and now != _drawn_now:
		_drawn_now = now
		_spark_material.set_shader_parameter(&"now", now)
		_fade_material.set_shader_parameter(&"now", now)
	if _merged_sparks != null:
		_model.write_grind_instances(_grind_color)
		_draw_merged()
		return
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var version: int = _model.get_spark_version(tier + 1)
		if version != _spark_versions[tier]:
			_spark_versions[tier] = version
			_hand_over(_sparks[tier], _model.get_spark_data(tier + 1),
					_model.get_sparks_written(tier + 1))
	_draw_pips()
	if _model.get_trail_version() != _trail_version:
		_trail_version = _model.get_trail_version()
		_hand_over(_trail, _model.get_trail_data(), _model.get_trail_written())
	if _model.get_accent_version() != _accent_version:
		_accent_version = _model.get_accent_version()
		_hand_over(_accent, _model.get_accent_data(), _model.get_accent_written())


## The pips follow the racer: their places are handed over in every frame that shows them; the
## colours of their instances are set in `configure` (lit: the colour of the tier of the
## multimesh; unlit: the unlit colour).
func _draw_pips() -> void:
	if not _model.are_pips_shown():
		for shape: int in RacerEffectsConfig.TIER_COUNT:
			_show_pips(shape, _pips_lit[shape], 0)
		_show_pips(RacerEffectsConfig.TIER_COUNT, _pips_unlit, 0)
		return
	var lit: int = _model.get_lit_pips()
	var tier: int = clampi(lit, 1, RacerEffectsConfig.TIER_COUNT) - 1
	var pip_basis: Basis = Basis.from_scale(Vector3.ONE * _config.pip_size_m)
	var unlit: int = 0
	for shape: int in RacerEffectsConfig.TIER_COUNT:
		_show_pips(shape, _pips_lit[shape], lit if shape == tier else 0)
	for index: int in RacerEffectsConfig.PIP_COUNT:
		var place: Transform3D = _model.get_pip_place(index)
		var transform_of: Transform3D = Transform3D(place.basis * pip_basis, place.origin)
		if index < lit:
			_pips_lit[tier].set_instance_transform(index, transform_of)
		else:
			_pips_unlit.set_instance_transform(unlit, transform_of)
			unlit += 1
	_show_pips(RacerEffectsConfig.TIER_COUNT, _pips_unlit, unlit)


## The layout `MERGED`: the instance data of the model in three multimeshes. The sparks of the
## tiers 1 to 3 and then the grind sparks are handed over one after the other in one buffer, each
## with the index of its shape in the alpha of its colour, and the streaks of the trail, then the
## bands of an Overdrive, in
## another (a multimesh draws its instances in order: the bands lie over the streaks, as the
## renderer drew the multimeshes "Trail" and "Accent" of `PER_SHAPE`); each buffer only when a
## version of its parts moved, as in the layout `PER_SHAPE`.
func _draw_merged() -> void:
	var sparks_moved: bool = false
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var version: int = _model.get_spark_version(tier + 1)
		if version != _spark_versions[tier]:
			_spark_versions[tier] = version
			sparks_moved = true
	if _model.get_grind_version() != _grind_version:
		_grind_version = _model.get_grind_version()
		sparks_moved = true
	if sparks_moved:
		var stride: int = RacerEffectsModel.STRIDE
		var data: PackedFloat32Array = PackedFloat32Array()
		var count: int = 0
		for tier: int in RacerEffectsConfig.TIER_COUNT:
			var written: int = _model.get_sparks_written(tier + 1)
			_part_counts[SPARK_NAMES[tier]] = written
			if written == 0:
				continue
			data.append_array(_model.get_spark_data(tier + 1).slice(0, written * stride))
			for at: int in range(count, count + written):
				data[at * stride + 15] = SHAPE_ALPHA_STEP * float(tier)
			count += written
		var grind: int = _model.get_grind_written()
		_part_counts[GRIND_PART] = grind
		if grind > 0:
			data.append_array(_model.get_grind_data().slice(0, grind * stride))
			for at: int in range(count, count + grind):
				data[at * stride + 15] = SHAPE_ALPHA_STEP * float(GRIND_SHAPE)
			count += grind
		data.resize(_merged_sparks.instance_count * stride)
		_merged_buffers[MERGED_NAMES[0]] = data
		_hand_over(_merged_sparks, data, count)
	_draw_merged_pips()
	if (_model.get_trail_version() != _trail_version
			or _model.get_accent_version() != _accent_version):
		_trail_version = _model.get_trail_version()
		_accent_version = _model.get_accent_version()
		var stride: int = RacerEffectsModel.STRIDE
		var bands: int = _model.get_accent_written()
		var streaks: int = _model.get_trail_written()
		_part_counts["Accent"] = bands
		_part_counts["Trail"] = streaks
		var data: PackedFloat32Array = _model.get_trail_data().slice(0, streaks * stride)
		data.append_array(_model.get_accent_data().slice(0, bands * stride))
		data.resize(_merged_streaks.instance_count * stride)
		_merged_buffers[MERGED_NAMES[2]] = data
		_hand_over(_merged_streaks, data, bands + streaks)


## The pips of the layout `MERGED`: the three places in every frame that shows them; the colour and
## the shape of an instance only when its shape changed (lit in the shape of the tier of the charge,
## or the ring of an unlit pip).
func _draw_merged_pips() -> void:
	var lit: int = _model.get_lit_pips() if _model.are_pips_shown() else 0
	var tier: int = clampi(lit, 1, RacerEffectsConfig.TIER_COUNT) - 1
	for shape: int in RacerEffectsConfig.TIER_COUNT:
		_part_counts[PIP_NAMES[shape]] = lit if shape == tier else 0
	if not _model.are_pips_shown():
		_part_counts["PipsUnlit"] = 0
		if _merged_pips_drawn != 0:
			_merged_pips_drawn = 0
			_merged_pips.visible_instance_count = 0
		return
	_part_counts["PipsUnlit"] = RacerEffectsConfig.PIP_COUNT - lit
	var pip_basis: Basis = Basis.from_scale(Vector3.ONE * _config.pip_size_m)
	for index: int in RacerEffectsConfig.PIP_COUNT:
		var place: Transform3D = _model.get_pip_place(index)
		_merged_pips.set_instance_transform(index, Transform3D(place.basis * pip_basis,
				place.origin))
		var shape: int = tier if index < lit else RING_SHAPE
		if _merged_pip_shapes[index] != shape:
			_merged_pip_shapes[index] = shape
			_merged_pips.set_instance_color(index, _tier_colors[shape] if shape < RING_SHAPE
					else _unlit_color)
			_merged_pips.set_instance_custom_data(index, Color(float(shape), 0.0, 0.0, 0.0))
	if _merged_pips_drawn != RacerEffectsConfig.PIP_COUNT:
		_merged_pips_drawn = RacerEffectsConfig.PIP_COUNT
		_merged_pips.visible_instance_count = RacerEffectsConfig.PIP_COUNT


## Hands a count of drawn pips to the multimesh `index` (0 to 2: lit, by tier; 3: unlit) when it
## changed.
func _show_pips(index: int, multimesh: MultiMesh, count: int) -> void:
	if _pip_counts[index] != count:
		_pip_counts[index] = count
		multimesh.visible_instance_count = count


static func _hand_over(multimesh: MultiMesh, data: PackedFloat32Array, count: int) -> void:
	if count > 0:
		multimesh.buffer = data
	if multimesh.visible_instance_count != count:
		multimesh.visible_instance_count = count


## The colour of the sparks and the lit pips of a tier (1 to 3).
func tier_color(tier: int) -> Color:
	return _tier_colors[clampi(tier, 1, RacerEffectsConfig.TIER_COUNT) - 1]


## The colour of the trail of a source.
func source_color(source: RacerEffectsModel.TrailSource) -> Color:
	if source == RacerEffectsModel.TrailSource.BOOST:
		return _boost_color
	if source == RacerEffectsModel.TrailSource.OVERDRIVE:
		return _overdrive_color
	var tier: int = source - RacerEffectsModel.TrailSource.TIER_1
	if tier >= 0 and tier < _tier_colors.size():
		return _tier_colors[tier]
	return _unlit_color


## One multimesh of `count` instances under a node of its own. `shader_material` null: the pips,
## drawn by a StandardMaterial3D (unshaded, vertex colour as albedo, alpha, both faces) from their
## transform and colour; otherwise the instances also hold custom data (`RacerEffectsModel.STRIDE`)
## and that material moves and fades them (the same unshaded drawing).
func _add_instances(node_name: String, mesh: Mesh, count: int,
		shader_material: ShaderMaterial) -> MultiMesh:
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = shader_material != null
	multimesh.mesh = mesh
	multimesh.instance_count = count
	multimesh.visible_instance_count = 0
	# One instance written through its own call: the rendering server then keeps the data on the
	# CPU as well, and bounds the multimesh by its drawn instances after a whole buffer is handed
	# over, as after the calls per instance (without it, by all its instances).
	if count > 0:
		multimesh.set_instance_color(0, Color(0.0, 0.0, 0.0, 0.0))
	var material: Material = shader_material
	if shader_material == null:
		var standard: StandardMaterial3D = StandardMaterial3D.new()
		standard.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		standard.vertex_color_use_as_albedo = true
		standard.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		standard.cull_mode = BaseMaterial3D.CULL_DISABLED
		material = standard
	var holder: MultiMeshInstance3D = MultiMeshInstance3D.new()
	holder.name = node_name
	holder.multimesh = multimesh
	holder.material_override = material
	holder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(holder)
	return multimesh
