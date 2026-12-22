class_name BenchKit
extends RefCounted
## Building kit of the greybox corridor: shared unit meshes, shared materials and shapes, the
## seeded random streams, and the manifest from which the composition hash is taken.
## Greybox only: primitive meshes and flat colours, no production art.

const SEED_MASK: int = 0x7FFFFFFF
const MILLIMETRES: float = 1000.0
## Lane geometry of 01_FLOW_AND_MOVEMENT.md: five lanes of 2.2 m.
const LANE_COUNT: int = 5
const LANE_WIDTH_M: float = 2.2
const TRACK_HALF_WIDTH_M: float = 5.5

var unit_box: BoxMesh = BoxMesh.new()
var unit_cylinder: CylinderMesh = CylinderMesh.new()
var unit_sphere: SphereMesh = SphereMesh.new()
## Low-poly spectator figure, about 1.65 m tall.
var figure: CapsuleMesh = CapsuleMesh.new()

var _materials: Dictionary[String, StandardMaterial3D] = {}
var _box_shapes: Dictionary[Vector3i, BoxShape3D] = {}
## Layer name -> one line per placed instance.
var _manifest: Dictionary[String, Array] = {}


func _init() -> void:
	unit_cylinder.top_radius = 0.5
	unit_cylinder.bottom_radius = 0.5
	unit_cylinder.height = 1.0
	unit_cylinder.radial_segments = 8
	unit_cylinder.rings = 1
	unit_sphere.radius = 0.5
	unit_sphere.height = 1.0
	unit_sphere.radial_segments = 12
	unit_sphere.rings = 6
	figure.radius = 0.22
	figure.height = 1.65
	figure.radial_segments = 8
	figure.rings = 2


## Lateral position of the centre of a lane; lane 0 is the leftmost of the five.
static func lane_x(lane: int) -> float:
	return (float(lane) - float(LANE_COUNT - 1) * 0.5) * LANE_WIDTH_M


## A whole number below 2^31 derived from the seed and the given values. Project-owned and
## overflow-free, so that it does not depend on an engine hash (docs/TECHNICAL_PLAN.md TD-003).
static func mix_seed(composition_seed: int, values: PackedInt64Array) -> int:
	var mixed: int = composition_seed & SEED_MASK
	mixed = mixed ^ ((composition_seed >> 31) & SEED_MASK)
	for value: int in values:
		mixed = ((mixed ^ (value & SEED_MASK)) * 1103515245 + 12345) & SEED_MASK
		mixed = mixed ^ (mixed >> 15)
	mixed = (mixed * 1103515245 + 12345) & SEED_MASK
	return mixed ^ (mixed >> 13)


## A random stream of its own for one purpose (layer, block content, part).
static func stream(composition_seed: int, values: PackedInt64Array) -> RandomNumberGenerator:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = mix_seed(composition_seed, values)
	return generator


## The shared material with this key; it is created on first use.
func material(
		key: String, color: Color, emission_energy: float = 0.0, unshaded: bool = false
) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key]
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
	_materials[key] = made
	return made


## A material whose colour comes from the instance colour of a MultiMesh.
func instance_colored_material(key: String, unshaded: bool = false) -> StandardMaterial3D:
	var made: StandardMaterial3D = material(key, Color.WHITE, 0.0, unshaded)
	made.vertex_color_use_as_albedo = true
	# Instance colours are given like albedo colours (sRGB); without this they look washed out.
	made.vertex_color_is_srgb = true
	return made


## An additive, unshaded billboard material for particles.
func particle_material(key: String, color: Color, billboard: bool) -> StandardMaterial3D:
	var made: StandardMaterial3D = material(key, color, 0.0, true)
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	made.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	made.vertex_color_use_as_albedo = true
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	if billboard:
		made.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	return made


## Adds one mesh instance and writes it into the manifest of `layer`.
func add_mesh(
		parent: Node3D, layer: String, kind: String, mesh: Mesh, size: Vector3,
		center: Vector3, surface: Material, casts_shadow: bool = true
) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = surface
	instance.scale = size
	instance.position = center
	if not casts_shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	note(layer, kind, center, size)
	return instance


func add_box(
		parent: Node3D, layer: String, kind: String, size: Vector3, center: Vector3,
		surface: Material, casts_shadow: bool = true
) -> MeshInstance3D:
	return add_mesh(parent, layer, kind, unit_box, size, center, surface, casts_shadow)


## Adds a box collision shape to a body. Shapes of equal size are shared.
func add_box_collider(
		body: CollisionObject3D, size: Vector3, center: Vector3,
		rotation: Vector3 = Vector3.ZERO
) -> void:
	var key: Vector3i = Vector3i((size * MILLIMETRES).round())
	if not _box_shapes.has(key):
		var shape: BoxShape3D = BoxShape3D.new()
		shape.size = size
		_box_shapes[key] = shape
	var shape_node: CollisionShape3D = CollisionShape3D.new()
	shape_node.shape = _box_shapes[key]
	shape_node.position = center
	shape_node.rotation = rotation
	body.add_child(shape_node)


## Adds one MultiMesh that draws `mesh` at every transform. Each instance is written into the
## manifest. With `colors`, each instance gets its own colour.
func add_multimesh(
		parent: Node3D, layer: String, kind: String, mesh: Mesh, surface: Material,
		transforms: Array[Transform3D], colors: PackedColorArray = PackedColorArray(),
		casts_shadow: bool = true
) -> MultiMeshInstance3D:
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = not colors.is_empty()
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index: int in transforms.size():
		multimesh.set_instance_transform(index, transforms[index])
		var variant: int = 0
		if multimesh.use_colors:
			multimesh.set_instance_color(index, colors[index])
			variant = colors[index].to_rgba32()
		note(layer, kind, transforms[index].origin, transforms[index].basis.get_scale(), variant)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	instance.material_override = surface
	if not casts_shadow:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


## Writes one placed instance into the manifest, in whole millimetres.
func note(layer: String, kind: String, center: Vector3, size: Vector3, variant: int = 0) -> void:
	if not _manifest.has(layer):
		_manifest[layer] = []
	var where: Vector3i = Vector3i((center * MILLIMETRES).round())
	var extent: Vector3i = Vector3i((size * MILLIMETRES).round())
	_manifest[layer].append("%s %d %d %d %d %d %d %d" % [
			kind, where.x, where.y, where.z, extent.x, extent.y, extent.z, variant])


## Number of instances placed in a layer.
func instance_count(layer: String) -> int:
	return _manifest[layer].size() if _manifest.has(layer) else 0


## SHA-256 of the manifest of one layer; the empty text for a layer without instances.
func layer_hash(layer: String) -> String:
	if not _manifest.has(layer):
		return ""
	return "\n".join(PackedStringArray(_manifest[layer])).sha256_text()


## SHA-256 over the layer hashes: equal for equal seed, preset, density and layers.
func composition_hash(layers: PackedStringArray) -> String:
	var lines: PackedStringArray = PackedStringArray()
	for layer: String in layers:
		lines.append("%s=%s" % [layer, layer_hash(layer)])
	return "\n".join(lines).sha256_text()


func material_count() -> int:
	return _materials.size()
