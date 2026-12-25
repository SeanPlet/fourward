class_name SceneryKit
extends RefCounted
## Shared parts of the scenery of a corridor course (09, the three environment tiers): unit
## meshes, shared materials, the generated detail textures, the tier mark of every built holder,
## and the manifest of every placed instance. Performance-prototype content built with the
## techniques of 09 (shared materials, MultiMesh chunks per segment, visibility ranges); it is
## TEMPORARY and not the art of Phase 08.
##
## The manifest has one line per placed instance, by layer, in whole millimetres, and a count per
## segment and kind, so that what one view holds can be read back (docs/ART_ASSET_PLAN.md
## section 13.4). A headless run keeps no MultiMesh instance buffer, so counts, hashes and the
## extent of each MultiMesh chunk come from here and not from the engine.
##
## Every position is given along the course: `s` (metres along route 0), `lateral` (metres to
## the right of the centreline) and `height`, turned into the world by `RaceCourse.to_world`.

## The meta key that marks a holder, and everything below it, with its tier: "A", "B" or "C".
const TIER_META: StringName = &"scenery_tier"
const MILLIMETRES: float = 1000.0
const TIERS: PackedStringArray = ["A", "B", "C"]

var unit_box: BoxMesh = BoxMesh.new()
var unit_cylinder: CylinderMesh = CylinderMesh.new()
var unit_sphere: SphereMesh = SphereMesh.new()
## A vertical card of 1 m x 1 m that faces +Z, its origin at the centre of its lower edge.
var unit_card: QuadMesh = QuadMesh.new()
var textures: SceneryTextures = SceneryTextures.new()

var _course: RaceCourse = null
var _materials: Dictionary[String, Material] = {}
var _meshes: Dictionary[String, Mesh] = {}
## Layer -> one line per placed instance.
var _lines: Dictionary[String, PackedStringArray] = {}
## Layer -> "segment|kind" -> number of instances.
var _counts: Dictionary[String, Dictionary] = {}
## One record per MultiMesh: layer, segment, kind, tier, node, s_min, s_max, instances.
var _chunks: Array[Dictionary] = []


func _init(course: RaceCourse) -> void:
	_course = course
	unit_cylinder.top_radius = 0.5
	unit_cylinder.bottom_radius = 0.5
	unit_cylinder.height = 1.0
	unit_cylinder.radial_segments = 8
	unit_cylinder.rings = 1
	unit_sphere.radius = 0.5
	unit_sphere.height = 1.0
	unit_sphere.radial_segments = 10
	unit_sphere.rings = 5
	unit_card.size = Vector2.ONE
	unit_card.center_offset = Vector3(0.0, 0.5, 0.0)


func get_course() -> RaceCourse:
	return _course


## A whole number below 2^31 from a seed and a list of values: project-owned and overflow-free,
## so that it does not depend on an engine hash (docs/TECHNICAL_PLAN.md TD-003).
static func mix_seed(composition_seed: int, values: PackedInt64Array) -> int:
	var mask: int = 0x7FFFFFFF
	var mixed: int = composition_seed & mask
	mixed = mixed ^ ((composition_seed >> 31) & mask)
	for value: int in values:
		mixed = ((mixed ^ (value & mask)) * 1103515245 + 12345) & mask
		mixed = mixed ^ (mixed >> 15)
	mixed = (mixed * 1103515245 + 12345) & mask
	return mixed ^ (mixed >> 13)


## A random stream of its own for one purpose (layer, segment).
static func stream(composition_seed: int, values: PackedInt64Array) -> RandomNumberGenerator:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = mix_seed(composition_seed, values)
	return generator


## Marks a node and everything below it with a tier.
static func mark_tier(node: Node, tier: String) -> void:
	node.set_meta(TIER_META, tier)


## The tier of a node: its own mark or the mark of the nearest marked parent; "" if none.
static func tier_of(node: Node) -> String:
	var current: Node = node
	while current != null:
		if current.has_meta(TIER_META):
			return str(current.get_meta(TIER_META))
		current = current.get_parent()
	return ""


## A new empty holder below `parent`, marked with `tier` when one is given.
static func add_holder(parent: Node, holder_name: String, tier: String = "") -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = holder_name
	if tier != "":
		mark_tier(holder, tier)
	parent.add_child(holder)
	return holder


## The transform of a box or card of `size` (across, up, along) whose base centre stands at
## (`s`, `lateral`, `height`), turned by `yaw` radians about the vertical axis.
func place(s: float, lateral: float, height: float, size: Vector3, yaw: float = 0.0) -> Transform3D:
	var frame: Transform3D = _course.centerline_transform(0, s)
	var basis: Basis = frame.basis * Basis(Vector3.UP, yaw) * Basis.from_scale(size)
	return Transform3D(basis, _course.to_world(0, s, lateral, height))


## The same as `place`, for a unit mesh whose origin is its centre (box, sphere, cylinder):
## the centre is lifted by half the height.
func place_centered(s: float, lateral: float, height: float, size: Vector3,
		yaw: float = 0.0) -> Transform3D:
	return place(s, lateral, height + 0.5 * size.y, size, yaw)


## The shared opaque material with this key, made on first use.
func material(key: String, color: Color, emission_energy: float = 0.0,
		unshaded: bool = false, instance_colored: bool = false) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var made: StandardMaterial3D = StandardMaterial3D.new()
	made.resource_name = key
	made.albedo_color = color
	made.roughness = 0.85
	if emission_energy > 0.0:
		made.emission_enabled = true
		made.emission = color
		made.emission_energy_multiplier = emission_energy
	if unshaded:
		made.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if instance_colored:
		made.vertex_color_use_as_albedo = true
		# Instance colours are given like albedo colours (sRGB).
		made.vertex_color_is_srgb = true
	_materials[key] = made
	return made


## A material made elsewhere (a textured or a shader material), kept under its key.
func keep_material(key: String, made: Material) -> Material:
	if not _materials.has(key):
		made.resource_name = key
		_materials[key] = made
	return _materials[key]


func has_material(key: String) -> bool:
	return _materials.has(key)


func get_material(key: String) -> Material:
	return _materials.get(key, null)


## A mesh made elsewhere, kept under its key.
func keep_mesh(key: String, made: Mesh) -> Mesh:
	if not _meshes.has(key):
		_meshes[key] = made
	return _meshes[key]


func get_mesh(key: String) -> Mesh:
	return _meshes.get(key, null)


func material_count() -> int:
	return _materials.size()


## One MultiMesh that draws `mesh` at every transform, below `parent`, written into the manifest
## of `layer` and `segment`. `colors` gives each instance its own colour, `custom` its custom
## data (read by a shader). A visibility range end of 0 means none.
## `instance_kinds`, when given, names the kind of each instance for the manifest (one
## MultiMesh can draw several kinds that share mesh and material).
func add_multimesh(parent: Node3D, layer: String, segment: int, kind: String, mesh: Mesh,
		surface: Material, transforms: Array[Transform3D],
		colors: PackedColorArray = PackedColorArray(), casts_shadow: bool = true,
		visibility_end: float = 0.0, visibility_begin: float = 0.0,
		custom: PackedColorArray = PackedColorArray(),
		instance_kinds: PackedStringArray = PackedStringArray()) -> MultiMeshInstance3D:
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = not colors.is_empty()
	multimesh.use_custom_data = not custom.is_empty()
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	var s_min: float = INF
	var s_max: float = -INF
	for index: int in transforms.size():
		multimesh.set_instance_transform(index, transforms[index])
		var variant: int = 0
		if multimesh.use_colors:
			multimesh.set_instance_color(index, colors[index])
			variant = colors[index].to_rgba32()
		if multimesh.use_custom_data:
			multimesh.set_instance_custom_data(index, custom[index])
		var instance_kind: String = kind
		if index < instance_kinds.size():
			instance_kind = instance_kinds[index]
		note(layer, segment, instance_kind, transforms[index], variant)
		var reach: Vector2 = _s_reach(transforms[index], mesh)
		s_min = minf(s_min, reach.x)
		s_max = maxf(s_max, reach.y)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "%s_%d" % [kind, _chunks.size()]
	instance.multimesh = multimesh
	instance.material_override = surface
	if not casts_shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set_visibility(instance, visibility_begin, visibility_end)
	parent.add_child(instance)
	_chunks.append({
		"layer": layer, "segment": segment, "kind": kind, "node": instance,
		"tier": tier_of(parent), "s_min": s_min, "s_max": s_max,
		"instances": transforms.size(),
	})
	return instance


## One mesh instance, written into the manifest.
func add_mesh(parent: Node3D, layer: String, segment: int, kind: String, mesh: Mesh,
		placed: Transform3D, surface: Material, casts_shadow: bool = true,
		visibility_end: float = 0.0) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = kind
	instance.mesh = mesh
	instance.material_override = surface
	instance.transform = placed
	if not casts_shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set_visibility(instance, 0.0, visibility_end)
	parent.add_child(instance)
	note(layer, segment, kind, placed, 0)
	return instance


## Writes one placed instance into the manifest: its kind, segment, origin and scale in whole
## millimetres, and a variant (its colour).
func note(layer: String, segment: int, kind: String, placed: Transform3D, variant: int = 0) -> void:
	if not _lines.has(layer):
		_lines[layer] = PackedStringArray()
		_counts[layer] = {}
	var where: Vector3i = Vector3i((placed.origin * MILLIMETRES).round())
	var extent: Vector3i = Vector3i((placed.basis.get_scale() * MILLIMETRES).round())
	_lines[layer].append("%s %d %d %d %d %d %d %d %d" % [kind, segment, where.x, where.y,
			where.z, extent.x, extent.y, extent.z, variant])
	var key: String = "%d|%s" % [segment, kind]
	var counts: Dictionary = _counts[layer]
	counts[key] = int(counts.get(key, 0)) + 1


## Number of instances placed in a layer.
func instance_count(layer: String) -> int:
	return _lines[layer].size() if _lines.has(layer) else 0


## Number of instances of one kind in one segment of a layer.
func count_of(layer: String, segment: int, kind: String) -> int:
	if not _counts.has(layer):
		return 0
	return int(_counts[layer].get("%d|%s" % [segment, kind], 0))


## The segments of a layer that hold at least one instance, in rising order.
func segments_of(layer: String) -> PackedInt32Array:
	var found: PackedInt32Array = PackedInt32Array()
	if not _counts.has(layer):
		return found
	for key: String in _counts[layer]:
		var segment: int = int(key.get_slice("|", 0))
		if not found.has(segment):
			found.append(segment)
	found.sort()
	return found


## SHA-256 of the manifest of one layer; the empty text for a layer without instances.
func layer_hash(layer: String) -> String:
	if not _lines.has(layer):
		return ""
	return "\n".join(_lines[layer]).sha256_text()


## Every MultiMesh that was added, with its layer, segment, kind, tier and extent along `s`.
func chunks() -> Array[Dictionary]:
	return _chunks


func _set_visibility(instance: GeometryInstance3D, begin: float, end: float) -> void:
	if end <= 0.0 and begin <= 0.0:
		return
	instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	if begin > 0.0:
		instance.visibility_range_begin = begin
		instance.visibility_range_begin_margin = 0.1 * begin
	if end > 0.0:
		instance.visibility_range_end = end
		instance.visibility_range_end_margin = 0.05 * end


## The reach along `s` of one instance: the box of the mesh moved by the transform. The course is
## straight along -Z (`RaceCourse.to_world`), so `s` is minus the world Z.
func _s_reach(placed: Transform3D, mesh: Mesh) -> Vector2:
	var box: AABB = placed * mesh.get_aabb()
	return Vector2(-box.end.z, -box.position.z)
