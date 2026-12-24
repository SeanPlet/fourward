class_name CorridorScenery
extends RefCounted
## Tier B of a corridor course (09, "near scenery"), one segment at a time: shallow facade shells
## with a shared material and a generated window texture, awnings and roof trims, overhead
## structures, banners and flags, trees, spectator stands with a near crowd of instanced low-poly
## figures (shader-driven variation), and the far crowd of the same stands as grouped cards
## (tier C). Everything is drawn by MultiMesh chunks that lie inside one segment, with visibility
## ranges; nothing has a collider, a script, AI or replication (rule R11 of docs/ARCHITECTURE.md).
## TEMPORARY performance-prototype content (task 01-stress-corridor), not the art of Phase 08.
##
## The counts of one segment are the counts of one view (docs/ART_ASSET_PLAN.md section 13.4),
## given by the caller in a Dictionary with the keys of `COUNT_KEYS`.

const COUNT_KEYS: PackedStringArray = [
	"facade_fronts_per_side", "overhead_structures", "banner_surfaces", "tree_crowns",
	"crowd_spectators", "crowd_groups",
]
## The kinds of the manifest that the counts of a view are read from.
const KIND_FACADE_LEFT: String = "facade_front_left"
const KIND_FACADE_RIGHT: String = "facade_front_right"
const KIND_OVERHEAD: String = "overhead_structure"
const KIND_BANNER: String = "banner_surface"
const KIND_TREE_CROWN: String = "tree_crown"
const KIND_SPECTATOR: String = "spectator"
const KIND_CROWD_CARD: String = "crowd_card"

const FACADE_FRONT_M: float = 18.0
const FACADE_DEPTH_M: float = 5.0
const FACADE_HEIGHT_MIN_M: float = 10.0
const FACADE_HEIGHT_MAX_M: float = 26.0
const AWNING_HEIGHT_M: float = 3.0
const SIDEWALK_INNER_M: float = 5.8
const SIDEWALK_OUTER_M: float = 27.0
const SIDEWALK_TOP_M: float = 0.08
const SIDEWALK_BOTTOM_M: float = -0.3
const OVERHEAD_POST_M: float = 7.0
const OVERHEAD_BEAM_M: float = 8.0
const BANNER_POLE_M: float = 12.3
const TREE_LATERAL_MIN_M: float = 13.6
const TREE_LATERAL_MAX_M: float = 15.4
const STAND_INNER_M: float = 8.0
const STAND_ROWS: int = 3
const STAND_ROW_DEPTH_M: float = 1.0
const STAND_ROW_RISE_M: float = 0.5
const SEAT_SPACING_M: float = 0.7
## Where the stand of each group begins, as a share of the free length of the segment; the
## groups are spread evenly behind the first, each moved by a seeded jitter.
const STAND_FIRST_ANCHOR: float = 0.9
const STAND_ANCHOR_JITTER: float = 0.03
## Overhead structures keep this distance from every gate of the course.
const GATE_CLEARANCE_M: float = 14.0
## Visibility ranges, metres from the camera.
const FACADE_RANGE_M: float = 620.0
const TREE_RANGE_M: float = 380.0
const STAND_RANGE_M: float = 340.0
## The figures are drawn up to this distance and the cards of the far crowd beyond it.
const CROWD_SWITCH_M: float = 130.0
const CARD_RANGE_M: float = 620.0

const FACADE_TINTS: PackedColorArray = [
	Color(0.9, 0.52, 0.64), Color(0.6, 0.5, 0.86), Color(0.95, 0.66, 0.44),
	Color(0.42, 0.7, 0.7), Color(0.48, 0.58, 0.88), Color(0.86, 0.76, 0.58),
]
const AWNING_TINTS: PackedColorArray = [
	Color(0.9, 0.2, 0.55), Color(0.2, 0.7, 0.9), Color(0.98, 0.78, 0.2), Color(0.55, 0.3, 0.85),
]
const TRIM_COLOR: Color = Color(0.26, 0.22, 0.32)
const BANNER_TINTS: PackedColorArray = [
	Color(0.62, 0.3, 0.9), Color(0.92, 0.25, 0.6), Color(0.15, 0.7, 0.95), Color(0.98, 0.8, 0.2),
]
const TREE_TINTS: PackedColorArray = [Color(0.97, 0.7, 0.82), Color(0.42, 0.66, 0.4)]
const CROWD_TINTS: PackedColorArray = [
	Color(0.94, 0.27, 0.27), Color(0.66, 0.33, 0.97), Color(0.98, 0.8, 0.08),
	Color(0.22, 0.74, 0.97), Color(0.95, 0.95, 0.95), Color(0.98, 0.45, 0.7),
	Color(0.3, 0.8, 0.5),
]
const SIDEWALK_COLOR: Color = Color(0.62, 0.58, 0.66)
const STAND_COLOR: Color = Color(0.5, 0.48, 0.58)
const CROWD_SHADER_PATH: String = "res://assets/environments/stress_corridor/crowd_figure.gdshader"
const FIGURE_HEIGHT_M: float = 1.68

var _kit: SceneryKit = null
var _gates: PackedFloat64Array = PackedFloat64Array()


func _init(kit: SceneryKit) -> void:
	_kit = kit
	var course: RaceCourse = kit.get_course()
	_gates = course.checkpoints.duplicate()
	_gates.append(course.finish_s)


## The facades layer of one segment from `s0` to `s0 + length`, below `holder` (tier B).
func build_facades(holder: Node3D, segment: int, s0: float, length: float, counts: Dictionary,
		generator: RandomNumberGenerator) -> void:
	var layer: String = "facades"
	var tier_b: Node3D = SceneryKit.add_holder(holder, "tier_B", "B")
	_add_sidewalks(tier_b, layer, segment, s0, length)
	_add_fronts(tier_b, layer, segment, s0, length, int(counts["facade_fronts_per_side"]),
			generator)
	var steel: Array[Transform3D] = []
	var steel_kinds: PackedStringArray = PackedStringArray()
	var cards: Array[Transform3D] = []
	var card_colors: PackedColorArray = PackedColorArray()
	var card_kinds: PackedStringArray = PackedStringArray()
	for index: int in int(counts["overhead_structures"]):
		var at: float = _clear_of_gates(s0 + generator.randf_range(15.0, length - 15.0), s0,
				length)
		for side: float in [-1.0, 1.0]:
			steel.append(_kit.place_centered(at, side * OVERHEAD_POST_M, 0.0,
					Vector3(0.5, OVERHEAD_BEAM_M + 0.7, 0.5)))
			steel_kinds.append("overhead_post")
		steel.append(_kit.place_centered(at, 0.0, OVERHEAD_BEAM_M,
				Vector3(2.0 * OVERHEAD_POST_M + 0.5, 0.7, 0.7)))
		steel_kinds.append(KIND_OVERHEAD)
		cards.append(_kit.place(at + 0.4, 0.0, OVERHEAD_BEAM_M - 1.9, Vector3(9.0, 1.8, 1.0)))
		card_colors.append(BANNER_TINTS[generator.randi_range(0, BANNER_TINTS.size() - 1)])
		card_kinds.append("overhead_panel")
	for index: int in int(counts["banner_surfaces"]):
		var side: float = -1.0 if generator.randf() < 0.5 else 1.0
		var at: float = s0 + generator.randf_range(4.0, length - 4.0)
		steel.append(_kit.place_centered(at, side * BANNER_POLE_M, 0.0, Vector3(0.14, 7.0, 0.14)))
		steel_kinds.append("banner_pole")
		cards.append(_kit.place(at - 0.8, side * (BANNER_POLE_M - 0.1), 3.6,
				Vector3(1.5, 2.8, 1.0), -side * 0.5 * PI))
		card_colors.append(BANNER_TINTS[generator.randi_range(0, BANNER_TINTS.size() - 1)])
		card_kinds.append(KIND_BANNER)
	if not steel.is_empty():
		_kit.add_multimesh(tier_b, layer, segment, "steel", _kit.unit_box, _steel(), steel,
				PackedColorArray(), true, FACADE_RANGE_M, 0.0, PackedColorArray(), steel_kinds)
	if not cards.is_empty():
		_kit.add_multimesh(tier_b, layer, segment, "banners", _kit.unit_card, _banner(), cards,
				card_colors, false, FACADE_RANGE_M, 0.0, PackedColorArray(), card_kinds)
	_add_trees(tier_b, layer, segment, s0, length, int(counts["tree_crowns"]), generator)


## The crowd layer of one segment: the stands and their near crowd (tier B), and the far crowd
## of the same stands as cards (tier C). Each group is one MultiMesh chunk inside the segment.
func build_crowd(holder: Node3D, segment: int, s0: float, length: float, counts: Dictionary,
		generator: RandomNumberGenerator) -> void:
	var layer: String = "crowd"
	var tier_b: Node3D = SceneryKit.add_holder(holder, "tier_B", "B")
	var tier_c: Node3D = SceneryKit.add_holder(holder, "tier_C", "C")
	var spectators: int = int(counts["crowd_spectators"])
	var groups: int = maxi(int(counts["crowd_groups"]), 1)
	var seats_limit: int = maxi(floori((length - 10.0) / SEAT_SPACING_M), 1)
	var rows_of_stands: Array[Transform3D] = []
	for group: int in groups:
		@warning_ignore("integer_division")
		var in_group: int = spectators / groups + (1 if group < spectators % groups else 0)
		if in_group == 0:
			continue
		var side: float = -1.0 if group % 2 == 0 else 1.0
		var rows: int = maxi(STAND_ROWS, ceili(float(in_group) / float(seats_limit)))
		var seats_per_row: int = ceili(float(in_group) / float(rows))
		var stand_length: float = maxf(float(seats_per_row) * SEAT_SPACING_M + 1.0, 6.0)
		var free_length: float = maxf(length - stand_length - 4.0, 0.0)
		var anchor: float = fposmod(STAND_FIRST_ANCHOR - float(group) / float(groups), 1.0)
		anchor += generator.randf_range(-STAND_ANCHOR_JITTER, STAND_ANCHOR_JITTER)
		var start_s: float = s0 + 2.0 + clampf(anchor, 0.0, 1.0) * free_length
		for row: int in rows:
			var rise: float = STAND_ROW_RISE_M * float(row + 1)
			rows_of_stands.append(_kit.place_centered(start_s + 0.5 * stand_length,
					side * (STAND_INNER_M + STAND_ROW_DEPTH_M * (float(row) + 0.5)), 0.0,
					Vector3(STAND_ROW_DEPTH_M, rise, stand_length)))
		var figures: Array[Transform3D] = []
		var shirts: PackedColorArray = PackedColorArray()
		var custom: PackedColorArray = PackedColorArray()
		# The seats are centred on the stand.
		var first_seat_s: float = (start_s + 0.5 * (stand_length
				- float(seats_per_row - 1) * SEAT_SPACING_M))
		for index: int in in_group:
			var row: int = index % rows
			@warning_ignore("integer_division")
			var seat: int = index / rows
			var stature: float = generator.randf_range(0.92, 1.08)
			var seat_s: float = (first_seat_s + float(seat) * SEAT_SPACING_M
					+ generator.randf_range(-0.1, 0.1))
			var facing: float = -side * 0.5 * PI + generator.randf_range(-0.3, 0.3)
			figures.append(_kit.place(seat_s,
					side * (STAND_INNER_M + STAND_ROW_DEPTH_M * (float(row) + 0.5)),
					STAND_ROW_RISE_M * float(row + 1), Vector3(1.0, stature, 1.0), facing))
			shirts.append(CROWD_TINTS[generator.randi_range(0, CROWD_TINTS.size() - 1)])
			custom.append(Color(generator.randf(), generator.randf_range(0.3, 1.0),
					generator.randf(), 0.0))
		_kit.add_multimesh(tier_b, layer, segment, KIND_SPECTATOR, _figure_mesh(), _crowd(),
				figures, shirts, false, CROWD_SWITCH_M, 0.0, custom)
		# The far crowd of this stand: one card across the stand, facing the oncoming camera.
		var card_width: float = STAND_ROW_DEPTH_M * float(rows) + 0.4
		var card: Array[Transform3D] = [_kit.place(start_s - 0.2,
				side * (STAND_INNER_M + 0.5 * card_width - 0.2), 0.0,
				Vector3(card_width, STAND_ROW_RISE_M * float(rows) + FIGURE_HEIGHT_M, 1.0))]
		_kit.add_multimesh(tier_c, layer, segment, KIND_CROWD_CARD, _kit.unit_card,
				_crowd_card(), card, PackedColorArray(), false, CARD_RANGE_M, CROWD_SWITCH_M)
	if not rows_of_stands.is_empty():
		var tints: PackedColorArray = PackedColorArray()
		for index: int in rows_of_stands.size():
			tints.append(STAND_COLOR)
		_kit.add_multimesh(tier_b, layer, segment, "stand_row", _kit.unit_box, _concrete(),
				rows_of_stands, tints, true, STAND_RANGE_M)


func _add_sidewalks(tier_b: Node3D, layer: String, segment: int, s0: float,
		length: float) -> void:
	var ground: Array[Transform3D] = []
	var tints: PackedColorArray = PackedColorArray()
	var width: float = SIDEWALK_OUTER_M - SIDEWALK_INNER_M
	for side: float in [-1.0, 1.0]:
		ground.append(_kit.place_centered(s0 + 0.5 * length,
				side * (SIDEWALK_INNER_M + 0.5 * width), SIDEWALK_BOTTOM_M,
				Vector3(width, SIDEWALK_TOP_M - SIDEWALK_BOTTOM_M, length)))
		tints.append(SIDEWALK_COLOR)
	_kit.add_multimesh(tier_b, layer, segment, "sidewalk", _kit.unit_box, _concrete(), ground,
			tints, false, FACADE_RANGE_M)


func _add_fronts(tier_b: Node3D, layer: String, segment: int, s0: float, length: float,
		fronts: int, generator: RandomNumberGenerator) -> void:
	if fronts <= 0:
		return
	var shells: Array[Transform3D] = []
	var shell_tints: PackedColorArray = PackedColorArray()
	var shell_kinds: PackedStringArray = PackedStringArray()
	var trims: Array[Transform3D] = []
	var trim_tints: PackedColorArray = PackedColorArray()
	var trim_kinds: PackedStringArray = PackedStringArray()
	var slot: float = length / float(fronts)
	for side: float in [-1.0, 1.0]:
		for index: int in fronts:
			var width: float = slot * generator.randf_range(0.84, 0.97)
			var height: float = generator.randf_range(FACADE_HEIGHT_MIN_M, FACADE_HEIGHT_MAX_M)
			var at: float = s0 + (float(index) + 0.5) * slot
			var across: float = side * (FACADE_FRONT_M + 0.5 * FACADE_DEPTH_M)
			shells.append(_kit.place_centered(at, across, 0.0,
					Vector3(FACADE_DEPTH_M, height, width)))
			shell_tints.append(FACADE_TINTS[generator.randi_range(0, FACADE_TINTS.size() - 1)])
			shell_kinds.append(KIND_FACADE_LEFT if side < 0.0 else KIND_FACADE_RIGHT)
			trims.append(_kit.place_centered(at, across, height,
					Vector3(FACADE_DEPTH_M + 0.4, 0.6, width)))
			trim_tints.append(TRIM_COLOR)
			trim_kinds.append("roof_trim")
			trims.append(_kit.place_centered(at, side * (FACADE_FRONT_M - 0.8), AWNING_HEIGHT_M,
					Vector3(1.6, 0.25, width * generator.randf_range(0.5, 0.8))))
			trim_tints.append(AWNING_TINTS[generator.randi_range(0, AWNING_TINTS.size() - 1)])
			trim_kinds.append("awning")
	_kit.add_multimesh(tier_b, layer, segment, "facade_shell", _kit.unit_box, _facade(), shells,
			shell_tints, true, FACADE_RANGE_M, 0.0, PackedColorArray(), shell_kinds)
	_kit.add_multimesh(tier_b, layer, segment, "facade_trim", _kit.unit_box, _trim(), trims,
			trim_tints, false, FACADE_RANGE_M, 0.0, PackedColorArray(), trim_kinds)


func _add_trees(tier_b: Node3D, layer: String, segment: int, s0: float, length: float,
		crowns_wanted: int, generator: RandomNumberGenerator) -> void:
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var crown_tints: PackedColorArray = PackedColorArray()
	for index: int in crowns_wanted:
		var side: float = -1.0 if generator.randf() < 0.5 else 1.0
		var across: float = side * generator.randf_range(TREE_LATERAL_MIN_M, TREE_LATERAL_MAX_M)
		var at: float = s0 + generator.randf_range(3.0, length - 3.0)
		var radius: float = generator.randf_range(1.6, 2.4)
		trunks.append(_kit.place_centered(at, across, 0.0, Vector3(0.35, 3.2, 0.35)))
		crowns.append(_kit.place_centered(at, across, 2.6, Vector3.ONE * radius * 2.0))
		crown_tints.append(TREE_TINTS[generator.randi_range(0, TREE_TINTS.size() - 1)])
	if trunks.is_empty():
		return
	_kit.add_multimesh(tier_b, layer, segment, "tree_trunk", _kit.unit_cylinder,
			_kit.material("tree_trunk", Color(0.36, 0.26, 0.24)), trunks, PackedColorArray(),
			false, TREE_RANGE_M)
	_kit.add_multimesh(tier_b, layer, segment, KIND_TREE_CROWN, _kit.unit_sphere,
			_kit.material("tree_crown", Color.WHITE, 0.0, false, true), crowns, crown_tints,
			true, TREE_RANGE_M)


## Moves a place along `s` until it is clear of every gate, inside the segment.
func _clear_of_gates(at: float, s0: float, length: float) -> float:
	for gate: float in _gates:
		if absf(at - gate) < GATE_CLEARANCE_M:
			var moved: float = gate + GATE_CLEARANCE_M if at >= gate else gate - GATE_CLEARANCE_M
			if moved < s0 + 5.0 or moved > s0 + length - 5.0:
				moved = gate - GATE_CLEARANCE_M if at >= gate else gate + GATE_CLEARANCE_M
			return clampf(moved, s0 + 5.0, s0 + length - 5.0)
	return at


func _facade() -> Material:
	if _kit.has_material("facade"):
		return _kit.get_material("facade")
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.albedo_texture = _kit.textures.facade_albedo()
	made.vertex_color_use_as_albedo = true
	made.vertex_color_is_srgb = true
	made.roughness = 0.8
	# The operator ADD adds the emission colour to the texture: black leaves the lit panes alone.
	made.emission_enabled = true
	made.emission = Color.BLACK
	made.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
	made.emission_texture = _kit.textures.facade_emission()
	made.emission_energy_multiplier = 0.8
	made.uv1_triplanar = true
	made.uv1_world_triplanar = true
	var tile: float = 1.0 / SceneryTextures.FACADE_TILE_M
	made.uv1_scale = Vector3(tile, 1.0 / (2.0 * SceneryTextures.FACADE_STOREY_M), tile)
	return _kit.keep_material("facade", made)


func _trim() -> Material:
	return _kit.material("facade_trim", Color.WHITE, 0.0, false, true)


func _concrete() -> Material:
	return _kit.material("concrete", Color.WHITE, 0.0, false, true)


func _steel() -> Material:
	return _kit.material("steel", Color(0.42, 0.42, 0.5))


func _banner() -> Material:
	if _kit.has_material("banner"):
		return _kit.get_material("banner")
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.albedo_texture = _kit.textures.banner()
	made.vertex_color_use_as_albedo = true
	made.vertex_color_is_srgb = true
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	made.roughness = 0.9
	return _kit.keep_material("banner", made)


func _crowd_card() -> Material:
	if _kit.has_material("crowd_card"):
		return _kit.get_material("crowd_card")
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.albedo_texture = _kit.textures.crowd_card()
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	made.alpha_scissor_threshold = 0.5
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	made.roughness = 0.9
	return _kit.keep_material("crowd_card", made)


func _crowd() -> Material:
	if _kit.has_material("crowd"):
		return _kit.get_material("crowd")
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = load(CROWD_SHADER_PATH) as Shader
	return _kit.keep_material("crowd", made)


## A low-poly figure, feet at y = 0 and 1.68 m tall: a six-sided body that is wider at the
## shoulders and a six-sided head. One surface, flat normals; about 50 triangles.
func _figure_mesh() -> Mesh:
	var known: Mesh = _kit.get_mesh("crowd_figure")
	if known != null:
		return known
	var rings: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.16), Vector3(0.0, 0.8, 0.2), Vector3(0.0, 1.3, 0.24),
		Vector3(0.0, 1.4, 0.1), Vector3(0.0, 1.44, 0.12), Vector3(0.0, 1.66, 0.12),
		Vector3(0.0, FIGURE_HEIGHT_M, 0.0),
	]
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides: int = 6
	for ring: int in rings.size() - 1:
		var lower: Vector3 = rings[ring]
		var upper: Vector3 = rings[ring + 1]
		for side: int in sides:
			var a0: float = TAU * float(side) / float(sides)
			var a1: float = TAU * float(side + 1) / float(sides)
			var p00: Vector3 = Vector3(cos(a0) * lower.z, lower.y, sin(a0) * lower.z)
			var p01: Vector3 = Vector3(cos(a1) * lower.z, lower.y, sin(a1) * lower.z)
			var p10: Vector3 = Vector3(cos(a0) * upper.z, upper.y, sin(a0) * upper.z)
			var p11: Vector3 = Vector3(cos(a1) * upper.z, upper.y, sin(a1) * upper.z)
			# Clockwise seen from outside: the front faces of Godot.
			_add_triangle(tool, p00, p11, p10)
			_add_triangle(tool, p00, p01, p11)
	return _kit.keep_mesh("crowd_figure", tool.commit())


## One flat triangle; a degenerate one (the tip of the head) is left out.
func _add_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal: Vector3 = (c - a).cross(b - a).normalized()
	if normal.is_zero_approx():
		return
	for corner: Vector3 in [a, b, c]:
		tool.set_normal(normal)
		tool.add_vertex(corner)
