class_name BenchCorridor
extends Node3D
## The seeded greybox stress corridor of the benchmark (docs/BENCHMARKING.md section 7).
##
## Layers, with their tier of 09_PERFORMANCE_AND_ENVIRONMENT.md: `track` (A), `facades` (B),
## `crowd` (B), `skyline` (C), and, built by `BenchActors`, `train` (A), `racers` (A) and `fx`.
## One directional light with shadows and an environment are the base of every run.
##
## The corridor is a row of blocks along -Z. One block holds the counts that the preset gives
## "per view". Block `b` has the content of block `b mod loop_blocks`, so the corridor repeats
## and the camera can loop over it for any duration. Each layer and each block content draws
## from its own random stream: switching a layer off never changes another layer.
## Greybox only: primitive meshes and flat colours; no production art, UI or gameplay.

const BLOCKS_BEHIND: int = 1
const STATIC_LAYERS: PackedStringArray = ["track", "facades", "crowd", "skyline"]
const TIERS: Dictionary = {
	"track": "A", "facades": "B", "crowd": "B", "skyline": "C", "train": "A", "racers": "A",
	"fx": "A (cosmetic, capped)",
}
const APRON_WIDTH_M: float = 420.0
const BARRIER_SEGMENT_M: float = 20.0
## Barrier and ramp stand in the one lane that no racer uses.
const OBSTACLE_LANE: int = 1
const FACADE_FRONT_X_M: float = 19.5
const FACADE_DEPTH_M: float = 4.0
const FACADE_TINTS: PackedColorArray = [
	Color(0.63, 0.6, 0.57), Color(0.5, 0.55, 0.62), Color(0.68, 0.56, 0.5), Color(0.47, 0.5, 0.5),
]
const BANNER_TINTS: PackedColorArray = [
	Color(0.95, 0.3, 0.45), Color(0.2, 0.75, 0.95), Color(0.98, 0.8, 0.2),
]
const TREE_TINTS: PackedColorArray = [Color(0.96, 0.62, 0.76), Color(0.35, 0.62, 0.38)]
const CROWD_TINTS: PackedColorArray = [
	Color(0.9, 0.3, 0.3), Color(0.3, 0.5, 0.9), Color(0.95, 0.85, 0.35), Color(0.9, 0.9, 0.9),
	Color(0.35, 0.75, 0.5), Color(0.6, 0.4, 0.8),
]
const STAND_INNER_LEFT_M: float = 7.5
const STAND_INNER_RIGHT_M: float = 10.5
const STAND_ROWS: int = 3
const STAND_ROW_DEPTH_M: float = 1.0
const STAND_ROW_RISE_M: float = 0.5
const SEAT_SPACING_M: float = 0.7
## A stand is split into MultiMesh chunks of this length, so that each chunk is culled alone.
const CROWD_CHUNK_M: float = 20.0
## Where the stands of a block begin, as a fraction of the free length of the block: the first
## group at this fraction, the others spread evenly behind it, each moved by a seeded jitter.
## The camera then passes a stand of every group once per block, whatever the seed.
const STAND_FIRST_ANCHOR: float = 0.8
const STAND_ANCHOR_JITTER: float = 0.03
const FOG_DENSITY: float = 0.0015

var kit: BenchKit = BenchKit.new()
var environment: Environment = null
var sun: DirectionalLight3D = null
var actors: BenchActors = null
var block_length: float = 0.0
var loop_length: float = 0.0
var blocks_built: int = 0

var _preset: BenchPreset = null
var _layers: PackedStringArray = PackedStringArray()
var _density: float = 1.0
var _seed: int = 0


## Builds the corridor. Call it once, on a node that is inside the tree or not.
func build(
		preset: BenchPreset, layers: PackedStringArray, density: float, composition_seed: int
) -> void:
	_preset = preset
	_layers = layers
	_density = density
	_seed = composition_seed
	block_length = preset.view_length_m
	loop_length = block_length * float(preset.loop_blocks)
	var blocks_ahead: int = ceili(BenchActors.CAMERA_FAR_M / block_length)
	blocks_built = BLOCKS_BEHIND + preset.loop_blocks + blocks_ahead
	_build_base()
	for layer: String in STATIC_LAYERS:
		if not layers.has(layer):
			continue
		var layer_root: Node3D = _add_holder(self, layer)
		for block: int in range(-BLOCKS_BEHIND, blocks_built - BLOCKS_BEHIND):
			var holder: Node3D = _add_holder(layer_root, "block_%d" % (block + BLOCKS_BEHIND))
			holder.position = Vector3(0.0, 0.0, -float(block) * block_length)
			_build_block(layer, holder, posmod(block, preset.loop_blocks))
	actors = BenchActors.new()
	actors.name = "actors"
	add_child(actors)
	var near_z: float = float(BLOCKS_BEHIND) * block_length
	var far_z: float = -float(blocks_built - BLOCKS_BEHIND) * block_length
	actors.build(kit, preset, layers, loop_length, near_z, far_z)
	actors.advance_to(0.0)


## Moves everything that moves to its place at this scenario time.
func advance_to(seconds: float) -> void:
	actors.advance_to(seconds)


## The name of the scenario in `run.scenario` of a result.
func scenario_name() -> String:
	return "greybox_corridor"


## The warm-up and the duration of the run, before its first frame. Unused here.
func set_interval(_warmup_seconds: float, _duration_seconds: float) -> void:
	pass


## Called once when the measured interval is over, at this scenario time. The greybox corridor
## has nothing to finish.
func on_measure_end(_seconds: float) -> void:
	pass


## Called once when the measured interval begins, at this scenario time (task
## 02-phase02-performance). The greybox corridor has nothing to start.
func on_measure_begin(_seconds: float) -> void:
	pass


## The number of races begun since the build (added by task 01-performance-baseline for the
## per-race record of a result). The greybox corridor has no race: 0.
func races_begun() -> int:
	return 0


## Shows the scenario frozen at this time for the capture. The greybox corridor is a pure
## function of time, so it is the same as `advance_to`.
func freeze_at(seconds: float) -> void:
	advance_to(seconds)


## Records that a corridor adds to a result at the top level (key -> record); none here.
func extra_record() -> Dictionary:
	return {}


## The composition record of a result: what was asked for, what was placed (manifest, hash) and
## what the built tree contains (census).
func composition_record() -> Dictionary:
	var instances: Dictionary = {}
	var hashes: Dictionary = {}
	for layer: String in BenchArgs.LAYERS:
		instances[layer] = kit.instance_count(layer)
		hashes[layer] = kit.layer_hash(layer)
	var record: Dictionary = {
		"hash": kit.composition_hash(BenchArgs.LAYERS),
		"seed": _seed,
		"density": _density,
		"layers": Array(_layers),
		"preset": _preset.describe(),
		"instances_per_layer": instances,
		"layer_hashes": hashes,
		"tiers": TIERS,
		"corridor": {
			"lane_count": BenchKit.LANE_COUNT,
			"lane_width_m": BenchKit.LANE_WIDTH_M,
			"block_length_m": block_length,
			"loop_blocks": _preset.loop_blocks,
			"loop_length_m": loop_length,
			"blocks_built": blocks_built,
			"camera_far_m": BenchActors.CAMERA_FAR_M,
			"speed_m_per_s": BenchActors.SPEED_M_PER_S,
		},
	}
	record.merge(BenchCensus.count(self))
	return record


func _build_base() -> void:
	var sky_material: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.24, 0.44, 0.8)
	sky_material.sky_horizon_color = Color(0.72, 0.8, 0.9)
	sky_material.ground_horizon_color = Color(0.72, 0.8, 0.9)
	sky_material.ground_bottom_color = Color(0.3, 0.33, 0.36)
	var sky: Sky = Sky.new()
	sky.sky_material = sky_material
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.72, 0.8, 0.9)
	environment.fog_density = FOG_DENSITY
	var world: WorldEnvironment = WorldEnvironment.new()
	world.name = "environment"
	world.environment = environment
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.name = "sun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)


func _add_holder(parent: Node3D, holder_name: String) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = holder_name
	parent.add_child(holder)
	return holder


func _build_block(layer: String, holder: Node3D, content: int) -> void:
	var generator: RandomNumberGenerator = BenchKit.stream(
			_seed, [BenchArgs.LAYERS.find(layer), content])
	match layer:
		"track":
			_build_track(holder, generator)
		"facades":
			_build_facades(holder, generator)
		"crowd":
			_build_crowd(holder, generator)
		"skyline":
			_build_skyline(holder, generator)


## Tier A: five lanes, lane lines, barriers with static collision, one barrier obstacle, one
## ramp and one token per view.
func _build_track(holder: Node3D, generator: RandomNumberGenerator) -> void:
	var half_width: float = BenchKit.TRACK_HALF_WIDTH_M
	var mid_z: float = -block_length * 0.5
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "collision"
	holder.add_child(body)
	kit.add_box(holder, "track", "apron", Vector3(APRON_WIDTH_M, 0.4, block_length),
			Vector3(0.0, -0.45, mid_z), kit.material("apron", Color(0.36, 0.38, 0.4)), false)
	var slab_size: Vector3 = Vector3(half_width * 2.0 + 1.2, 0.4, block_length)
	var slab_center: Vector3 = Vector3(0.0, -0.2, mid_z)
	kit.add_box(holder, "track", "slab", slab_size, slab_center,
			kit.material("asphalt", Color(0.2, 0.21, 0.24)), false)
	kit.add_box_collider(body, slab_size, slab_center)
	var paint: StandardMaterial3D = kit.material("lane_paint", Color(0.92, 0.92, 0.88))
	for line: int in BenchKit.LANE_COUNT + 1:
		var line_x: float = -half_width + BenchKit.LANE_WIDTH_M * float(line)
		kit.add_box(holder, "track", "lane_line", Vector3(0.12, 0.02, block_length),
				Vector3(line_x, 0.01, mid_z), paint, false)
	var barrier_surface: StandardMaterial3D = kit.material("barrier", Color(0.78, 0.8, 0.84))
	var segments: int = maxi(roundi(block_length / BARRIER_SEGMENT_M), 1)
	var segment_length: float = block_length / float(segments)
	for side: float in [-1.0, 1.0]:
		for segment: int in segments:
			var size: Vector3 = Vector3(0.3, 1.0, segment_length - 0.1)
			var center: Vector3 = Vector3(
					side * (half_width + 0.45), 0.5, -(float(segment) + 0.5) * segment_length)
			kit.add_box(holder, "track", "barrier", size, center, barrier_surface)
			kit.add_box_collider(body, size, center)
	var obstacle_x: float = BenchKit.lane_x(OBSTACLE_LANE)
	var obstacle_surface: StandardMaterial3D = kit.material("obstacle", Color(0.9, 0.25, 0.2))
	for index: int in _preset.track_barriers:
		var size: Vector3 = Vector3(BenchKit.LANE_WIDTH_M * 0.9, 0.9, 0.4)
		var center: Vector3 = Vector3(
				obstacle_x, 0.45, -generator.randf_range(8.0, block_length - 8.0))
		kit.add_box(holder, "track", "obstacle_barrier", size, center, obstacle_surface)
		kit.add_box_collider(body, size, center)
	var ramp_surface: StandardMaterial3D = kit.material("ramp", Color(0.95, 0.6, 0.15))
	var ramp_tilt: Vector3 = Vector3(deg_to_rad(14.0), 0.0, 0.0)
	for index: int in _preset.track_ramps:
		var size: Vector3 = Vector3(BenchKit.LANE_WIDTH_M * 0.9, 0.15, 4.0)
		var center: Vector3 = Vector3(
				obstacle_x, 0.55, -generator.randf_range(8.0, block_length - 8.0))
		var ramp: MeshInstance3D = kit.add_box(
				holder, "track", "ramp", size, center, ramp_surface)
		ramp.rotation = ramp_tilt
		kit.add_box_collider(body, size, center, ramp_tilt)
	var token_surface: StandardMaterial3D = kit.material("token", Color(1.0, 0.85, 0.2), 2.5)
	for index: int in _preset.track_tokens:
		var lane: int = generator.randi_range(0, BenchKit.LANE_COUNT - 1)
		var center: Vector3 = Vector3(
				BenchKit.lane_x(lane), 1.0, -generator.randf_range(8.0, block_length - 8.0))
		kit.add_mesh(holder, "track", "token", kit.unit_sphere, Vector3(0.7, 0.7, 0.7),
				center, token_surface, false)


## Tier B: shallow building shells with shared materials, overhead structures, banners and
## trees. No collision, no script.
func _build_facades(holder: Node3D, generator: RandomNumberGenerator) -> void:
	var fronts: int = _preset.scaled("facade_fronts_per_side", _density)
	var window_surface: StandardMaterial3D = kit.material(
			"facade_windows", Color(1.0, 0.88, 0.6), 1.2)
	var trim_surface: StandardMaterial3D = kit.material("facade_trim", Color(0.2, 0.2, 0.23))
	for side: float in [-1.0, 1.0]:
		for index: int in fronts:
			var slot: float = block_length / float(fronts)
			var width: float = slot * 0.92
			var height: float = generator.randf_range(12.0, 28.0)
			var tint: int = generator.randi_range(0, FACADE_TINTS.size() - 1)
			var front_z: float = -(float(index) + 0.5) * slot
			var shell_x: float = side * (FACADE_FRONT_X_M + FACADE_DEPTH_M * 0.5)
			kit.add_box(holder, "facades", "shell", Vector3(FACADE_DEPTH_M, height, width),
					Vector3(shell_x, height * 0.5, front_z),
					kit.material("facade_%d" % tint, FACADE_TINTS[tint]))
			for band: int in 2:
				kit.add_box(holder, "facades", "window_band", Vector3(0.1, 1.2, width * 0.85),
						Vector3(side * (FACADE_FRONT_X_M - 0.05),
						height * float(band + 1) / 3.0, front_z), window_surface, false)
			kit.add_box(holder, "facades", "roof_trim",
					Vector3(FACADE_DEPTH_M + 0.4, 0.5, width),
					Vector3(shell_x, height + 0.25, front_z), trim_surface)
	var steel: StandardMaterial3D = kit.material("steel", Color(0.4, 0.42, 0.46))
	for index: int in _preset.scaled("overhead_structures", _density):
		var gantry_z: float = -generator.randf_range(10.0, block_length - 10.0)
		var tint: int = generator.randi_range(0, BANNER_TINTS.size() - 1)
		for side: float in [-1.0, 1.0]:
			kit.add_box(holder, "facades", "gantry_post", Vector3(0.5, 7.5, 0.5),
					Vector3(side * 6.6, 3.75, gantry_z), steel)
		kit.add_box(holder, "facades", "gantry_beam", Vector3(13.7, 0.6, 0.6),
				Vector3(0.0, 7.8, gantry_z), steel)
		kit.add_box(holder, "facades", "gantry_banner", Vector3(8.0, 1.6, 0.15),
				Vector3(0.0, 6.6, gantry_z),
				kit.material("banner_%d" % tint, BANNER_TINTS[tint], 0.8), false)
	for index: int in _preset.scaled("banner_surfaces", _density):
		var side: float = -1.0 if generator.randf() < 0.5 else 1.0
		var banner_z: float = -generator.randf_range(4.0, block_length - 4.0)
		var tint: int = generator.randi_range(0, BANNER_TINTS.size() - 1)
		kit.add_box(holder, "facades", "banner_pole", Vector3(0.12, 4.0, 0.12),
				Vector3(side * 6.25, 2.0, banner_z), steel)
		kit.add_box(holder, "facades", "banner", Vector3(0.08, 1.4, 3.0),
				Vector3(side * 6.25, 3.6, banner_z),
				kit.material("banner_%d" % tint, BANNER_TINTS[tint], 0.8), false)
	var trunks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	var crown_colors: PackedColorArray = PackedColorArray()
	for index: int in _preset.scaled("tree_crowns", _density):
		var side: float = -1.0 if generator.randf() < 0.5 else 1.0
		var tree_x: float = side * (17.3 + generator.randf())
		var tree_z: float = -generator.randf_range(2.0, block_length - 2.0)
		var radius: float = generator.randf_range(1.6, 2.6)
		trunks.append(Transform3D(
				Basis.from_scale(Vector3(0.35, 3.0, 0.35)), Vector3(tree_x, 1.5, tree_z)))
		crowns.append(Transform3D(Basis.from_scale(Vector3.ONE * radius * 2.0),
				Vector3(tree_x, 3.0 + radius * 0.8, tree_z)))
		crown_colors.append(TREE_TINTS[generator.randi_range(0, TREE_TINTS.size() - 1)])
	if not trunks.is_empty():
		kit.add_multimesh(holder, "facades", "tree_trunk", kit.unit_cylinder,
				kit.material("tree_trunk", Color(0.35, 0.25, 0.2)), trunks)
		kit.add_multimesh(holder, "facades", "tree_crown", kit.unit_sphere,
				kit.instance_colored_material("tree_crown"), crowns, crown_colors)


## Tier B: spectator stands with a crowd of instanced low-poly figures. The crowd of a stand
## is split into MultiMesh chunks along the stand. No physics, no script per spectator.
func _build_crowd(holder: Node3D, generator: RandomNumberGenerator) -> void:
	var spectators: int = _preset.scaled("crowd_spectators", _density)
	var groups: int = maxi(_preset.crowd_groups, 1)
	var stand_surface: StandardMaterial3D = kit.material("stand", Color(0.55, 0.56, 0.6))
	var crowd_surface: StandardMaterial3D = kit.instance_colored_material("crowd")
	var seats_per_row_limit: int = maxi(floori((block_length - 10.0) / SEAT_SPACING_M), 1)
	for group: int in groups:
		@warning_ignore("integer_division")
		var in_group: int = spectators / groups + (1 if group < spectators % groups else 0)
		if in_group == 0:
			continue
		var side: float = -1.0 if group % 2 == 0 else 1.0
		var inner: float = STAND_INNER_LEFT_M if side < 0.0 else STAND_INNER_RIGHT_M
		var rows: int = maxi(STAND_ROWS, ceili(float(in_group) / float(seats_per_row_limit)))
		var seats_per_row: int = ceili(float(in_group) / float(rows))
		var stand_length: float = maxf(float(seats_per_row) * SEAT_SPACING_M + 1.0, 6.0)
		var free_length: float = maxf(block_length - stand_length - 4.0, 0.0)
		var anchor: float = fposmod(STAND_FIRST_ANCHOR - float(group) / float(groups), 1.0)
		anchor += generator.randf_range(-STAND_ANCHOR_JITTER, STAND_ANCHOR_JITTER)
		var start_z: float = -2.0 - clampf(anchor, 0.0, 1.0) * free_length
		for row: int in rows:
			var rise: float = STAND_ROW_RISE_M * float(row + 1)
			kit.add_box(holder, "crowd", "terrace",
					Vector3(STAND_ROW_DEPTH_M, rise, stand_length),
					Vector3(side * (inner + STAND_ROW_DEPTH_M * (float(row) + 0.5)),
					rise * 0.5, start_z - stand_length * 0.5), stand_surface)
		var transforms: Array[Transform3D] = []
		var colors: PackedColorArray = PackedColorArray()
		var current_chunk: int = 0
		for index: int in in_group:
			var row: int = index % rows
			@warning_ignore("integer_division")
			var seat: int = index / rows
			var chunk: int = floori(float(seat) * SEAT_SPACING_M / CROWD_CHUNK_M)
			if chunk != current_chunk:
				kit.add_multimesh(holder, "crowd", "spectator", kit.figure, crowd_surface,
						transforms, colors)
				transforms = []
				colors = PackedColorArray()
				current_chunk = chunk
			var stature: float = generator.randf_range(0.9, 1.1)
			var seat_z: float = (start_z - 0.5 - float(seat) * SEAT_SPACING_M
					+ generator.randf_range(-0.1, 0.1))
			transforms.append(Transform3D(Basis.from_scale(Vector3(1.0, stature, 1.0)), Vector3(
					side * (inner + STAND_ROW_DEPTH_M * (float(row) + 0.5)),
					STAND_ROW_RISE_M * float(row + 1) + kit.figure.height * stature * 0.5,
					seat_z)))
			colors.append(CROWD_TINTS[generator.randi_range(0, CROWD_TINTS.size() - 1)])
		if not transforms.is_empty():
			kit.add_multimesh(holder, "crowd", "spectator", kit.figure, crowd_surface,
					transforms, colors)


## Tier C: distant silhouettes in depth layers, one MultiMesh per block and depth layer.
## Unshaded, no shadows; the fog of the environment gives the atmospheric perspective.
func _build_skyline(holder: Node3D, generator: RandomNumberGenerator) -> void:
	var towers: int = _preset.scaled("skyline_towers", _density)
	var depth_layers: int = maxi(_preset.skyline_depth_layers, 1)
	var surface: StandardMaterial3D = kit.instance_colored_material("skyline", true)
	for depth: int in depth_layers:
		@warning_ignore("integer_division")
		var in_layer: int = towers / depth_layers + (1 if depth < towers % depth_layers else 0)
		var transforms: Array[Transform3D] = []
		var colors: PackedColorArray = PackedColorArray()
		for index: int in in_layer:
			var side: float = -1.0 if generator.randf() < 0.5 else 1.0
			var width: float = generator.randf_range(14.0, 30.0)
			var height: float = 70.0 + 50.0 * float(depth) + generator.randf_range(0.0, 70.0)
			var tower_x: float = side * (60.0 + 60.0 * float(depth)
					+ generator.randf_range(0.0, 45.0))
			var tower_z: float = -generator.randf() * block_length
			var shade: float = 0.2 + 0.14 * float(depth) + generator.randf_range(0.0, 0.06)
			transforms.append(Transform3D(Basis.from_scale(Vector3(width, height, 10.0)),
					Vector3(tower_x, height * 0.5 - 3.0, tower_z)))
			colors.append(Color(shade, shade + 0.06, shade + 0.22))
		if not transforms.is_empty():
			kit.add_multimesh(holder, "skyline", "tower_%d" % depth, kit.unit_box, surface,
					transforms, colors, false)
