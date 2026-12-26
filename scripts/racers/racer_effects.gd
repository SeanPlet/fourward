class_name RacerEffects
extends Node3D
## Draws the FLOW effects of one racer (`RacerEffectsModel`; task 02-flow-hud-feedback; TD-053):
## one `MultiMeshInstance3D` per shape, each with as many instances as the cap of its effect, made
## once in `configure` and only filled per frame: the sparks, streaks and bands by one buffer per
## multimesh from the instance data of the model (`RacerEffectsModel.write_instances`; KI-071),
## the pips instance by instance. The sparks of the three tiers have three shapes
## (a square, a triangle, a diamond), the lit pips the shape of their tier and the unlit pips a
## ring, so a tier differs by shape as well as by colour (01: "tier colour plus shape/label
## communicates state"). The streaks of a trail and the accent band of an Overdrive lie flat
## behind the shoes. Colours are names of the palette of the theme; the accent is the colour of
## the athlete. Unshaded, without shadows. TEMPORARY: the effects of Phase 09 replace these
## shapes; nothing here is final art.
##
## It reads copies of state through its model and writes nothing (R6). The node stands at the
## origin of the world: every instance is placed in world coordinates.

const SPARK_NAMES: PackedStringArray = ["SparksTier1", "SparksTier2", "SparksTier3"]
const PIP_NAMES: PackedStringArray = ["PipsTier1", "PipsTier2", "PipsTier3"]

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
var _built: bool = false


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
	_source_colors.clear()
	for source: int in RacerEffectsModel.TrailSource.size():
		_source_colors.append(source_color(source as RacerEffectsModel.TrailSource))
	if _built:
		return
	_built = true
	var shapes: Array[Mesh] = tier_meshes()
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		_sparks.append(_add_instances(SPARK_NAMES[tier], shapes[tier], config.spark_cap))
		_pips_lit.append(_add_instances(PIP_NAMES[tier], shapes[tier],
				RacerEffectsConfig.PIP_COUNT))
	var ring: TorusMesh = TorusMesh.new()
	ring.inner_radius = 0.3
	ring.outer_radius = 0.5
	ring.rings = 12
	ring.ring_segments = 6
	_pips_unlit = _add_instances("PipsUnlit", ring, RacerEffectsConfig.PIP_COUNT)
	var streak: PlaneMesh = PlaneMesh.new()
	streak.size = Vector2.ONE
	_trail = _add_instances("Trail", streak, config.trail_cap)
	_accent = _add_instances("Accent", streak, config.accent_cap)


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


## The instances that are drawn of a multimesh by its node name; -1 for no such node.
func get_drawn_count(node_name: String) -> int:
	var holder: MultiMeshInstance3D = get_node_or_null(node_name) as MultiMeshInstance3D
	if holder == null or holder.multimesh == null:
		return -1
	return holder.multimesh.visible_instance_count


## The number of instances of a multimesh (its cap) by its node name; -1 for no such node.
func get_instance_cap(node_name: String) -> int:
	var holder: MultiMeshInstance3D = get_node_or_null(node_name) as MultiMeshInstance3D
	if holder == null or holder.multimesh == null:
		return -1
	return holder.multimesh.instance_count


## Fills the instances from the model. A pool without a live particle is skipped, and a count is
## handed to the multimesh only when it changed: a frame without effects costs next to nothing.
## The sparks, streaks and bands are written by the model (`RacerEffectsModel.write_instances`)
## and handed over as one buffer per multimesh that draws any (KI-071: two calls of the rendering
## server per instance and frame cost about 0.4 ms of each frame with four racers at their caps).
func _draw_model() -> void:
	if not _built:
		return
	_model.write_instances(_tier_colors, _source_colors)
	for tier: int in RacerEffectsConfig.TIER_COUNT:
		var drawn: int = _model.get_sparks_written(tier + 1)
		if drawn > 0:
			_sparks[tier].buffer = _model.get_spark_data(tier + 1)
		_show_count(_sparks[tier], drawn)
	_draw_pips()
	var streaks: int = _model.get_trail_written()
	if streaks > 0:
		_trail.buffer = _model.get_trail_data()
	_show_count(_trail, streaks)
	var bands: int = _model.get_accent_written()
	if bands > 0:
		_accent.buffer = _model.get_accent_data()
	_show_count(_accent, bands)


func _draw_pips() -> void:
	if not _model.are_pips_shown():
		for shape: int in RacerEffectsConfig.TIER_COUNT:
			_show_count(_pips_lit[shape], 0)
		_show_count(_pips_unlit, 0)
		return
	var lit: int = _model.get_lit_pips()
	var tier: int = clampi(lit, 1, RacerEffectsConfig.TIER_COUNT) - 1
	var pip_basis: Basis = Basis.from_scale(Vector3.ONE * _config.pip_size_m)
	var unlit: int = 0
	for shape: int in RacerEffectsConfig.TIER_COUNT:
		_show_count(_pips_lit[shape], lit if shape == tier else 0)
	for index: int in RacerEffectsConfig.PIP_COUNT:
		var place: Transform3D = _model.get_pip_place(index)
		var transform_of: Transform3D = Transform3D(place.basis * pip_basis, place.origin)
		if index < lit:
			_pips_lit[tier].set_instance_transform(index, transform_of)
			_pips_lit[tier].set_instance_color(index, _tier_colors[tier])
		else:
			_pips_unlit.set_instance_transform(unlit, transform_of)
			_pips_unlit.set_instance_color(unlit, _unlit_color)
			unlit += 1
	_show_count(_pips_unlit, unlit)


static func _show_count(multimesh: MultiMesh, count: int) -> void:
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


func _add_instances(node_name: String, mesh: Mesh, count: int) -> MultiMesh:
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = count
	multimesh.visible_instance_count = 0
	# One instance written through its own call: the rendering server then keeps the data on the
	# CPU as well, and bounds the multimesh by its drawn instances after a whole buffer is handed
	# over, as after the calls per instance (without it, by all its instances).
	if count > 0:
		multimesh.set_instance_color(0, Color(0.0, 0.0, 0.0, 0.0))
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var holder: MultiMeshInstance3D = MultiMeshInstance3D.new()
	holder.name = node_name
	holder.multimesh = multimesh
	holder.material_override = material
	holder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(holder)
	return multimesh


static func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, clampf(alpha, 0.0, 1.0))
