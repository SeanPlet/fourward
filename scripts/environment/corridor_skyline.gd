class_name CorridorSkyline
extends RefCounted
## Tier C of a corridor course (09, "distant scenery"): towers in depth layers as low-poly
## silhouettes whose colour moves towards the haze with distance (atmospheric perspective), a
## bounded far plane (a ground card of fixed size under everything, and a bounded camera far
## range that the caller sets), and the sky with its haze. One MultiMesh per segment and depth
## layer; no collider, no script, no simulation (rule R11). TEMPORARY prototype content (task
## 01-stress-corridor), not the art of Phase 08.

const COUNT_KEYS: PackedStringArray = ["skyline_towers", "skyline_depth_layers"]
const KIND_TOWER_PREFIX: String = "skyline_tower_"
const KIND_FAR_PLANE: String = "far_plane"
## Distance of the first depth layer from the centreline (just behind the facades and the
## sidewalks of tier B), and how much farther each next one is. Seen along the straight
## corridor, the towers rise above the facades towards the vanishing point.
const LAYER_LATERAL_M: float = 42.0
const LAYER_STEP_M: float = 90.0
const LAYER_SPREAD_M: float = 60.0
const TOWER_WIDTH_MIN_M: float = 16.0
const TOWER_WIDTH_MAX_M: float = 34.0
const TOWER_HEIGHT_M: float = 42.0
const TOWER_HEIGHT_STEP_M: float = 48.0
const TOWER_HEIGHT_SPREAD_M: float = 60.0
## The far plane: a ground card this wide, and this far beyond both ends of the built segments.
const FAR_PLANE_WIDTH_M: float = 2400.0
const FAR_PLANE_HEIGHT_M: float = -0.4
const FAR_PLANE_COLOR: Color = Color(0.5, 0.46, 0.54)
## Haze: the colour of the horizon and of the fog; the share of it in each depth layer
## (atmospheric perspective: the farther layer is lighter and bluer, the nearer one keeps its
## colour).
const HAZE_COLOR: Color = Color(0.86, 0.8, 0.9)
const LAYER_HAZE: PackedFloat32Array = [0.15, 0.45, 0.6]
const FOG_DENSITY: float = 0.0012
const TOWER_TINTS: PackedColorArray = [
	Color(0.62, 0.42, 0.66), Color(0.44, 0.46, 0.74), Color(0.36, 0.56, 0.72),
	Color(0.74, 0.5, 0.56), Color(0.5, 0.4, 0.62),
]
const SKY_TOP: Color = Color(0.3, 0.5, 0.92)
const SKY_HORIZON: Color = Color(0.9, 0.84, 0.9)
const GROUND_BOTTOM: Color = Color(0.42, 0.38, 0.46)
## The radiance map of the sky: 128 instead of the engine default of 256. Every surface of the
## scenery is rough (roughness 0.8 to 0.9: no sharp reflection shows the sky), and the smaller
## map frees texture memory for the generated detail textures of the scenery
## (docs/BENCHMARKING.md section 16).
const RADIANCE_SIZE: Sky.RadianceSize = Sky.RADIANCE_SIZE_128

var _kit: SceneryKit = null


func _init(kit: SceneryKit) -> void:
	_kit = kit


## The towers of one segment from `s0` to `s0 + length`, below `holder` (tier C).
func build_segment(holder: Node3D, segment: int, s0: float, length: float, counts: Dictionary,
		generator: RandomNumberGenerator) -> void:
	var tier_c: Node3D = SceneryKit.add_holder(holder, "tier_C", "C")
	var towers: int = int(counts["skyline_towers"])
	var depth_layers: int = maxi(int(counts["skyline_depth_layers"]), 1)
	for depth: int in depth_layers:
		@warning_ignore("integer_division")
		var in_layer: int = towers / depth_layers + (1 if depth < towers % depth_layers else 0)
		var placed: Array[Transform3D] = []
		var tints: PackedColorArray = PackedColorArray()
		var haze: float = LAYER_HAZE[mini(depth, LAYER_HAZE.size() - 1)]
		for index: int in in_layer:
			var side: float = -1.0 if generator.randf() < 0.5 else 1.0
			var width: float = generator.randf_range(TOWER_WIDTH_MIN_M, TOWER_WIDTH_MAX_M)
			var height: float = (TOWER_HEIGHT_M + TOWER_HEIGHT_STEP_M * float(depth)
					+ generator.randf_range(0.0, TOWER_HEIGHT_SPREAD_M))
			var across: float = side * (LAYER_LATERAL_M + LAYER_STEP_M * float(depth)
					+ generator.randf_range(0.0, LAYER_SPREAD_M))
			var at: float = s0 + generator.randf() * length
			placed.append(_kit.place_centered(at, across, -2.0,
					Vector3(generator.randf_range(14.0, 30.0), height, width)))
			var tint: Color = TOWER_TINTS[generator.randi_range(0, TOWER_TINTS.size() - 1)]
			tints.append(tint.lerp(HAZE_COLOR, haze))
		if placed.is_empty():
			continue
		_kit.add_multimesh(tier_c, "skyline", segment, KIND_TOWER_PREFIX + str(depth),
				_kit.unit_box, _tower(), placed, tints, false)


## The bounded far plane: one ground card under the corridor from `s_from` to `s_to`.
func build_far_plane(holder: Node3D, s_from: float, s_to: float) -> void:
	var tier_c: Node3D = SceneryKit.add_holder(holder, "far_plane", "C")
	var length: float = s_to - s_from
	var size: Vector3 = Vector3(FAR_PLANE_WIDTH_M, 0.1, length)
	var plane: MeshInstance3D = _kit.add_mesh(tier_c, "skyline", -1, KIND_FAR_PLANE,
			_kit.unit_box, _kit.place_centered(s_from + 0.5 * length, 0.0,
			FAR_PLANE_HEIGHT_M - 0.1, size), _kit.material("far_plane", FAR_PLANE_COLOR), false)
	plane.name = "ground"


## The environment of the corridor: a sky of the pitch palette and an exponential haze whose
## colour is the colour of the horizon, so that the far layers fade into the sky.
static func make_environment() -> Environment:
	var sky_material: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = SKY_TOP
	sky_material.sky_horizon_color = SKY_HORIZON
	sky_material.ground_horizon_color = SKY_HORIZON
	sky_material.ground_bottom_color = GROUND_BOTTOM
	var sky: Sky = Sky.new()
	sky.sky_material = sky_material
	sky.radiance_size = RADIANCE_SIZE
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = HAZE_COLOR
	environment.fog_density = FOG_DENSITY
	environment.fog_sky_affect = 0.0
	return environment


func _tower() -> Material:
	return _kit.material("skyline", Color.WHITE, 0.0, false, true)
