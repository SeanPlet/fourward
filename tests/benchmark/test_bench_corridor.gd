extends "res://tests/harness/suite.gd"
## The greybox stress corridor of the benchmark (scripts/benchmark/bench_corridor.gd,
## bench_actors.gd, bench_kit.gd, bench_preset.gd, bench_quality_profile.gd): determinism by
## seed, the seven layers and their toggles, the density, the data files, the camera of MASTER
## section 6 and the motion by time. Corridors are built outside the scene tree and stepped
## directly; how the corridor looks is judged on a rendered capture, not here.

const SEED: int = 20261222
const TOLERANCE: float = 0.0001
const SEEDED_LAYERS: PackedStringArray = ["track", "facades", "crowd", "skyline"]
const UNSEEDED_LAYERS: PackedStringArray = ["train", "racers", "fx"]
const CENSUS_KEYS: PackedStringArray = [
	"nodes", "mesh_instances", "multimeshes", "multimesh_instances", "mesh_surfaces",
	"distinct_meshes", "distinct_materials", "lights", "shadow_casting_lights",
	"particle_emitters", "particle_count", "collision_shapes", "physics_bodies",
]

var _built: Array[BenchCorridor] = []


func tear_down() -> void:
	for corridor: BenchCorridor in _built:
		corridor.free()
	_built.clear()


func test_the_same_seed_and_preset_give_the_same_composition() -> void:
	var first: Dictionary = _build(_preset("representative")).composition_record()
	var second: Dictionary = _build(_preset("representative")).composition_record()
	check_eq(str(first["hash"]).length(), 64, "the hash is a SHA-256 text")
	check_eq(second["hash"], first["hash"], "composition hash")
	check_eq(second["instances_per_layer"], first["instances_per_layer"], "instances per layer")
	check_eq(second["layer_hashes"], first["layer_hashes"], "layer hashes")
	for key: String in CENSUS_KEYS:
		check_eq(second[key], first[key], key)
	var instances: Dictionary = first["instances_per_layer"]
	for layer: String in BenchArgs.LAYERS:
		check(int(instances[layer]) > 0, "layer %s has instances" % layer)


func test_another_seed_changes_the_hash_but_not_the_counts() -> void:
	var preset: BenchPreset = _preset("representative")
	var first: Dictionary = _build(preset, BenchArgs.LAYERS, 1.0, SEED).composition_record()
	var other: Dictionary = _build(preset, BenchArgs.LAYERS, 1.0, SEED + 1).composition_record()
	check_ne(other["hash"], first["hash"], "composition hash")
	var first_hashes: Dictionary = first["layer_hashes"]
	var other_hashes: Dictionary = other["layer_hashes"]
	for layer: String in SEEDED_LAYERS:
		check_ne(other_hashes[layer], first_hashes[layer], "hash of the seeded layer %s" % layer)
	for layer: String in UNSEEDED_LAYERS:
		check_eq(other_hashes[layer], first_hashes[layer], "hash of %s, which has no random part"
				% layer)
	check_eq(other["instances_per_layer"], first["instances_per_layer"], "instances per layer")
	check_eq(other["seed"], SEED + 1, "the seed in the record")


func test_the_representative_preset_holds_the_estimate_and_heavy_doubles_the_scenery() -> void:
	var representative: BenchPreset = _preset("representative")
	var heavy: BenchPreset = _preset("heavy")
	# docs/ART_ASSET_PLAN.md section 13.4.
	check_eq(representative.facade_fronts_per_side, 8, "building fronts per side")
	check_eq(representative.overhead_structures, 2, "overhead structures")
	check_eq(representative.banner_surfaces, 6, "banner or flag surfaces")
	check_eq(representative.tree_crowns, 10, "tree crowns")
	check_eq(representative.crowd_spectators, 25, "spectators")
	check_eq(representative.crowd_groups, 2, "crowd groups")
	check_eq(representative.skyline_towers, 12, "skyline towers")
	check_eq(representative.skyline_depth_layers, 2, "skyline depth layers")
	check_eq(representative.train_cars, 3, "train cars")
	check_eq(representative.track_barriers, 1, "barriers in view")
	check_eq(representative.track_ramps, 1, "ramps in view")
	check_eq(representative.track_tokens, 1, "tokens in view")
	for count_name: String in BenchPreset.SCENERY_COUNTS:
		check_eq(int(heavy.get(count_name)), 2 * int(representative.get(count_name)),
				"heavy %s is twice the representative value" % count_name)
	for other: String in [
		"view_length_m", "loop_blocks", "crowd_groups", "skyline_depth_layers", "track_barriers",
		"track_ramps", "track_tokens", "train_cars", "fx_trail_particles", "fx_spark_particles",
		"fx_streak_particles", "fx_particle_cap",
	]:
		check_eq(heavy.get(other), representative.get(other), "%s is the same in both" % other)
	var doubled: Dictionary = _build(representative, BenchArgs.LAYERS, 2.0).composition_record()
	var heavy_record: Dictionary = _build(heavy).composition_record()
	check_eq(doubled["hash"], heavy_record["hash"],
			"--density=2 on the representative preset builds the heavy corridor")


func test_each_layer_can_be_switched_off_without_changing_another() -> void:
	var preset: BenchPreset = _preset("representative")
	var full: Dictionary = _build(preset).composition_record()
	var full_hashes: Dictionary = full["layer_hashes"]
	for layer: String in BenchArgs.LAYERS:
		var enabled: PackedStringArray = BenchArgs.LAYERS.duplicate()
		enabled.remove_at(enabled.find(layer))
		var record: Dictionary = _build(preset, enabled).composition_record()
		var instances: Dictionary = record["instances_per_layer"]
		var hashes: Dictionary = record["layer_hashes"]
		check_eq(instances[layer], 0, "instances of %s when it is off" % layer)
		check_eq(hashes[layer], "", "hash of %s when it is off" % layer)
		check_ne(record["hash"], full["hash"], "composition hash without %s" % layer)
		check_eq(record["layers"], Array(enabled), "layers in the record without %s" % layer)
		for other: String in enabled:
			check_eq(hashes[other], full_hashes[other], "hash of %s without %s" % [other, layer])


func test_a_track_only_corridor_holds_the_track_and_the_base() -> void:
	var corridor: BenchCorridor = _build(_preset("representative"), PackedStringArray(["track"]))
	var record: Dictionary = corridor.composition_record()
	var instances: Dictionary = record["instances_per_layer"]
	for layer: String in BenchArgs.LAYERS:
		if layer == "track":
			check(int(instances[layer]) > 0, "track instances")
		else:
			check_eq(instances[layer], 0, "instances of %s" % layer)
	check_eq(record["physics_bodies"], corridor.blocks_built, "one static body per track block")
	check_eq(record["collision_shapes"], corridor.blocks_built * 19,
			"per block: 1 slab, 16 barrier segments, 1 obstacle, 1 ramp")
	check_eq(record["particle_emitters"], 0, "particle emitters")
	check_eq(record["multimeshes"], 0, "MultiMesh nodes")
	check_eq(record["lights"], 1, "the directional light of the base")
	check_eq(record["shadow_casting_lights"], 1, "it casts shadows")
	check_not_null(corridor.environment, "the environment of the base")
	check_not_null(corridor.actors.camera, "the camera")
	check_null(corridor.actors.train, "no train")
	check_not_null(corridor.get_node_or_null("track"), "the track layer node")
	for layer: String in ["facades", "crowd", "skyline"]:
		check_null(corridor.get_node_or_null(layer), "no node of the layer %s" % layer)


func test_the_track_has_five_lanes_of_2_2_metres_with_static_collision() -> void:
	check_eq(BenchKit.LANE_COUNT, 5, "lanes")
	check_near(BenchKit.LANE_WIDTH_M, 2.2, TOLERANCE, "lane width")
	check_near(BenchKit.TRACK_HALF_WIDTH_M, 5.5, TOLERANCE, "half of 5 x 2.2 m")
	check_near(BenchKit.lane_x(0), -4.4, TOLERANCE, "centre of the leftmost lane")
	check_near(BenchKit.lane_x(2), 0.0, TOLERANCE, "centre of the middle lane")
	check_near(BenchKit.lane_x(4), 4.4, TOLERANCE, "centre of the rightmost lane")
	var corridor: BenchCorridor = _build(_preset("representative"))
	var record: Dictionary = corridor.composition_record()
	check_eq(record["physics_bodies"], 13, "8 track bodies, 4 racers, 1 train")
	check_eq(record["collision_shapes"], 159, "8 x 19 track shapes, 4 racers, 3 train cars")
	var body: StaticBody3D = corridor.get_node_or_null("track/block_0/collision") as StaticBody3D
	if check_not_null(body, "the static body of a track block"):
		check_eq(body.get_child_count(), 19, "its collision shapes")
		check(body.get_child(0) is CollisionShape3D, "a child of the body is a collision shape")
	check_not_null(corridor.actors.train as AnimatableBody3D, "the train is a collision body")


func test_scenery_of_tier_b_and_c_has_no_collision_and_no_script() -> void:
	var corridor: BenchCorridor = _build(_preset("representative"))
	for layer: String in ["facades", "crowd", "skyline"]:
		var root: Node = corridor.get_node_or_null(layer)
		if not check_not_null(root, "the node of the layer %s" % layer):
			continue
		var pending: Array[Node] = [root]
		var visited: int = 0
		var offending: int = 0
		while not pending.is_empty():
			var node: Node = pending.pop_back()
			pending.append_array(node.get_children())
			visited += 1
			if node is CollisionObject3D or node is CollisionShape3D or node.get_script() != null:
				offending += 1
		check(visited > corridor.blocks_built, "nodes of %s: %d" % [layer, visited])
		check_eq(offending, 0, "nodes of %s with collision or a script" % layer)
	check_eq(BenchCorridor.TIERS["track"], "A", "tier of the track")
	check_eq(BenchCorridor.TIERS["facades"], "B", "tier of the facades")
	check_eq(BenchCorridor.TIERS["crowd"], "B", "tier of the crowd")
	check_eq(BenchCorridor.TIERS["skyline"], "C", "tier of the skyline")


func test_the_crowd_is_drawn_by_multimesh_chunks_and_scales_with_the_density() -> void:
	var preset: BenchPreset = _preset("representative")
	var corridor: BenchCorridor = _build(preset, PackedStringArray(["crowd"]), 8.0)
	var record: Dictionary = corridor.composition_record()
	# 25 x 8 = 200 spectators per block in 2 stands. A stand of 100 in 3 rows is 34 seats or
	# 23.8 m long: two chunks of at most 20 m.
	check_eq(record["multimesh_instances"], 200 * corridor.blocks_built, "spectators")
	check_eq(record["multimeshes"], 4 * corridor.blocks_built, "two chunks per stand")
	check_eq(record["physics_bodies"], 0, "no physics for the crowd")
	var normal: Dictionary = _build(preset, PackedStringArray(["crowd"])).composition_record()
	check_eq(normal["multimesh_instances"], 25 * corridor.blocks_built, "spectators at density 1")
	check_eq(normal["multimeshes"], 2 * corridor.blocks_built, "one chunk per short stand")


func test_the_density_scales_the_scenery_and_nothing_else() -> void:
	var preset: BenchPreset = _preset("representative")
	check_eq(preset.scaled("crowd_spectators", 1.0), 25, "density 1")
	check_eq(preset.scaled("crowd_spectators", 2.0), 50, "density 2")
	check_eq(preset.scaled("crowd_spectators", 0.5), 13, "density 0.5: 12.5 rounds to 13")
	check_eq(preset.scaled("crowd_spectators", 0.0), 0, "density 0")
	var full: Dictionary = _build(preset).composition_record()
	var empty: Dictionary = _build(preset, BenchArgs.LAYERS, 0.0).composition_record()
	var full_instances: Dictionary = full["instances_per_layer"]
	var empty_instances: Dictionary = empty["instances_per_layer"]
	for layer: String in ["facades", "crowd", "skyline"]:
		check_eq(empty_instances[layer], 0, "instances of %s at density 0" % layer)
	for layer: String in ["track", "train", "racers", "fx"]:
		check_eq(empty_instances[layer], full_instances[layer],
				"instances of %s do not depend on the density" % layer)
	check_eq(empty["density"], 0.0, "the density in the record")


func test_the_camera_follows_the_lane_centre_like_the_game_camera() -> void:
	# MASTER section 6: 7 to 9 m behind, 4 to 5 m above, vertical FOV 60 to 65 degrees,
	# pitched 15 to 22 degrees down.
	check(BenchActors.CAMERA_BEHIND_M >= 7.0 and BenchActors.CAMERA_BEHIND_M <= 9.0,
			"metres behind: %s" % BenchActors.CAMERA_BEHIND_M)
	check(BenchActors.CAMERA_ABOVE_M >= 4.0 and BenchActors.CAMERA_ABOVE_M <= 5.0,
			"metres above: %s" % BenchActors.CAMERA_ABOVE_M)
	check(BenchActors.CAMERA_FOV_DEGREES >= 60.0 and BenchActors.CAMERA_FOV_DEGREES <= 65.0,
			"vertical FOV: %s" % BenchActors.CAMERA_FOV_DEGREES)
	check(BenchActors.CAMERA_PITCH_DEGREES <= -15.0 and BenchActors.CAMERA_PITCH_DEGREES >= -22.0,
			"pitch: %s" % BenchActors.CAMERA_PITCH_DEGREES)
	var corridor: BenchCorridor = _build(_preset("representative"))
	var camera: Camera3D = corridor.actors.camera
	check_near(camera.fov, BenchActors.CAMERA_FOV_DEGREES, TOLERANCE, "the FOV of the camera")
	check_eq(camera.keep_aspect, Camera3D.KEEP_HEIGHT, "the FOV is the vertical one")
	check_near(camera.rotation_degrees.x, BenchActors.CAMERA_PITCH_DEGREES, TOLERANCE, "pitch")
	check_near(camera.rotation_degrees.y, 0.0, TOLERANCE, "it looks along the track")
	corridor.advance_to(2.0)
	check_near(camera.position.x, BenchKit.lane_x(2), TOLERANCE, "over the centre lane")
	check_near(camera.position.y, BenchActors.CAMERA_ABOVE_M, TOLERANCE, "height")
	check_near(camera.position.z, -36.0 + BenchActors.CAMERA_BEHIND_M, TOLERANCE,
			"behind the reference point, which is 36 m along after 2 s")


func test_everything_moves_as_a_function_of_time_at_the_speed_cap() -> void:
	check_near(BenchActors.SPEED_M_PER_S, 18.0, TOLERANCE, "the speed cap of 01")
	var corridor: BenchCorridor = _build(_preset("representative"))
	var actors: BenchActors = corridor.actors
	check_near(actors.reference_distance(1.0), 18.0, TOLERANCE, "metres after 1 s")
	check_near(actors.reference_distance(10.0), 180.0, TOLERANCE, "metres after 10 s")
	# One jump and 160 small steps end in the same place: the frame rate changes nothing.
	corridor.advance_to(2.5)
	var direct: Array[Vector3] = _positions(actors)
	corridor.advance_to(0.0)
	for step: int in 161:
		corridor.advance_to(float(step) / 64.0)
	check_eq(_positions(actors), direct, "positions after 2.5 s, stepped and direct")
	for index: int in actors.slots.size():
		check_near(actors.slots[index].position.x,
				BenchKit.lane_x(BenchActors.RACER_LANES[index]), TOLERANCE,
				"racer %d stays in its lane" % index)
	corridor.advance_to(1.0)
	var train_z: float = actors.train.position.z
	var racer_z: float = actors.slots[0].position.z
	corridor.advance_to(2.0)
	check_near(actors.train.position.z - train_z, BenchActors.TRAIN_SPEED_M_PER_S, TOLERANCE,
			"the train runs against the direction of travel")
	check_near(actors.slots[0].position.z - racer_z, -18.0, TOLERANCE, "racer 0 runs at 18 m/s")


func test_the_corridor_repeats_so_that_any_duration_is_valid() -> void:
	var corridor: BenchCorridor = _build(_preset("representative"))
	var actors: BenchActors = corridor.actors
	check_eq(corridor.blocks_built, 8, "blocks built")
	check_near(corridor.block_length, 160.0, TOLERANCE, "block length")
	check_near(corridor.loop_length, 480.0, TOLERANCE, "loop length")
	var ahead: float = float(corridor.blocks_built - BenchCorridor.BLOCKS_BEHIND)
	ahead *= corridor.block_length
	check(ahead >= corridor.loop_length + BenchActors.CAMERA_FAR_M,
			"built ahead of the start: %s m, needed: loop + far plane" % ahead)
	var loop_seconds: float = corridor.loop_length / BenchActors.SPEED_M_PER_S
	check_near(actors.reference_distance(loop_seconds + 1.0), 18.0, 0.001, "wrapped distance")
	check_near(actors.reference_distance(3600.0), fposmod(18.0 * 3600.0, 480.0), 0.001,
			"distance after an hour")
	for layer: String in BenchCorridor.STATIC_LAYERS:
		var first: Node3D = corridor.get_node_or_null("%s/block_1" % layer) as Node3D
		var repeat: Node3D = corridor.get_node_or_null("%s/block_4" % layer) as Node3D
		if not check(first != null and repeat != null, "blocks 1 and 4 of %s exist" % layer):
			continue
		check_near(repeat.position.z - first.position.z, -corridor.loop_length, TOLERANCE,
				"block 4 of %s lies one loop ahead of block 1" % layer)
		var same: bool = repeat.get_child_count() == first.get_child_count()
		for index: int in mini(first.get_child_count(), repeat.get_child_count()):
			var original: Node3D = first.get_child(index) as Node3D
			var copy: Node3D = repeat.get_child(index) as Node3D
			if original == null or copy == null or original.get_class() != copy.get_class():
				same = false
			elif not original.transform.is_equal_approx(copy.transform):
				same = false
		check(same, "block 4 of %s holds the content of block 1 (%d nodes)"
				% [layer, first.get_child_count()])


func test_the_four_racers_are_capsules_in_the_athlete_colours() -> void:
	check_eq(BenchActors.RACER_COLORS, PackedStringArray([
			"#EF4444", "#A855F7", "#FACC15", "#38BDF8"]), "athlete colours of MASTER section 5")
	var corridor: BenchCorridor = _build(_preset("representative"), PackedStringArray(["racers"]))
	check_eq(corridor.actors.slots.size(), 4, "racer positions")
	var record: Dictionary = corridor.composition_record()
	check_eq(record["physics_bodies"], 4, "racer bodies")
	check_eq(record["mesh_instances"], 4, "racer meshes")
	for index: int in corridor.actors.slots.size():
		var body: Node = corridor.actors.slots[index].get_node_or_null("racer")
		if not check(body is AnimatableBody3D, "racer %d has a collision body" % index):
			continue
		var drawn: MeshInstance3D = null
		for child: Node in body.get_children():
			if child is MeshInstance3D:
				drawn = child
		if not check_not_null(drawn, "racer %d has a mesh" % index):
			continue
		check(drawn.mesh is CapsuleMesh, "racer %d is a capsule" % index)
		var surface: StandardMaterial3D = drawn.material_override as StandardMaterial3D
		if check_not_null(surface, "racer %d has a material" % index):
			check(surface.albedo_color.is_equal_approx(Color(BenchActors.RACER_COLORS[index])),
					"racer %d is %s" % [index, BenchActors.RACER_COLORS[index]])


func test_the_particle_emitters_are_capped() -> void:
	var preset: BenchPreset = _preset("representative")
	var record: Dictionary = _build(preset, PackedStringArray(["fx"])).composition_record()
	check_eq(record["particle_emitters"], 9, "a trail and sparks per racer, and the streaks")
	check_eq(record["particle_count"], 4 * (48 + 24) + 64, "particles of the preset")
	check(int(record["particle_count"]) <= preset.fx_particle_cap, "inside the cap of the preset")
	var tight: BenchPreset = preset.duplicate() as BenchPreset
	tight.fx_particle_cap = 16
	var capped: Dictionary = _build(tight, PackedStringArray(["fx"])).composition_record()
	check_eq(capped["particle_emitters"], 9, "emitters under a tight cap")
	check(int(capped["particle_count"]) <= 16,
			"particles under a cap of 16: %s" % str(capped["particle_count"]))
	check_eq(preset.fx_particle_cap, 512, "the data file is not changed by the copy")


func test_presets_and_quality_profiles_are_data_files() -> void:
	for preset_name: String in ["representative", "heavy"]:
		check(FileAccess.file_exists(BenchPreset.path_of(preset_name)),
				"%s exists" % BenchPreset.path_of(preset_name))
		var preset: BenchPreset = BenchPreset.load_named(preset_name)
		if check_not_null(preset, "the preset %s loads" % preset_name):
			check_eq(preset.preset_name, preset_name, "its name")
	check_null(BenchPreset.load_named("no_such_preset"), "an unknown preset")
	for profile_name: String in BenchArgs.QUALITIES:
		var profile: BenchQualityProfile = BenchQualityProfile.load_named(profile_name)
		if not check_not_null(profile, "the quality profile %s loads" % profile_name):
			continue
		check_eq(profile.profile_name, profile_name, "its name")
		check(profile.provisional, "%s is marked provisional" % profile_name)
		check_contains(profile.description, "PROVISIONAL")
	check_null(BenchQualityProfile.load_named("ultra"), "an unknown quality profile")


func test_a_quality_profile_changes_exactly_the_listed_settings() -> void:
	var viewport: SubViewport = SubViewport.new()
	var environment: Environment = Environment.new()
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	var remembered: Dictionary = BenchQualityProfile.remember(viewport)
	var low: BenchQualityProfile = BenchQualityProfile.load_named("low")
	var applied: Dictionary = low.apply(viewport, environment, sun)
	check_eq(applied["name"], "low", "name in the record")
	check_eq(applied["provisional"], true, "provisional in the record")
	var viewport_record: Dictionary = applied["viewport"]
	var environment_record: Dictionary = applied["environment"]
	var shadow_record: Dictionary = applied["directional_shadow"]
	check_eq(PackedStringArray(viewport_record.keys()), BenchQualityProfile.VIEWPORT_SETTINGS,
			"viewport settings in the record")
	check_eq(PackedStringArray(environment_record.keys()),
			BenchQualityProfile.ENVIRONMENT_SETTINGS, "environment settings in the record")
	check_eq(shadow_record.size(), 5, "directional shadow settings in the record")
	check_eq(viewport.msaa_3d, Viewport.MSAA_DISABLED, "low: no MSAA")
	check_eq(viewport.screen_space_aa, Viewport.SCREEN_SPACE_AA_FXAA, "low: FXAA")
	check(not environment.glow_enabled and not environment.ssao_enabled, "low: no glow, no SSAO")
	check(sun.shadow_enabled, "low keeps the shadow (09: contact cues stay at low settings)")
	check_near(sun.directional_shadow_max_distance, 60.0, TOLERANCE, "low: shadow distance")
	BenchQualityProfile.load_named("high").apply(viewport, environment, sun)
	check_eq(viewport.msaa_3d, Viewport.MSAA_4X, "high: MSAA 4x")
	check(environment.glow_enabled and environment.ssao_enabled, "high: glow and SSAO")
	check_eq(sun.directional_shadow_mode, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
			"high: four shadow splits")
	BenchQualityProfile.restore(viewport, remembered)
	check_eq(viewport.msaa_3d, Viewport.MSAA_DISABLED, "restored MSAA")
	check_eq(viewport.screen_space_aa, Viewport.SCREEN_SPACE_AA_DISABLED, "restored screen AA")
	viewport.free()
	sun.free()


func test_a_setting_that_a_renderer_does_not_offer_is_left_off_and_named() -> void:
	var viewport: SubViewport = SubViewport.new()
	var environment: Environment = Environment.new()
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	var high: BenchQualityProfile = BenchQualityProfile.load_named("high")
	var low: BenchQualityProfile = BenchQualityProfile.load_named("low")
	# Forward+ offers everything: the record names nothing.
	var on_forward: Dictionary = high.apply(viewport, environment, sun, "forward_plus")
	check_eq(on_forward["not_available"], [], "high on forward_plus")
	check(environment.ssao_enabled, "high on forward_plus: SSAO is on")
	# Mobile has no SSAO: it stays off, the record says so, and the rest is applied.
	var on_mobile: Dictionary = high.apply(viewport, environment, sun, "mobile")
	var mobile_environment: Dictionary = on_mobile["environment"]
	check_eq(on_mobile["not_available"], ["ssao_enabled"], "high on mobile")
	check(not environment.ssao_enabled, "high on mobile: SSAO is left off")
	check_eq(mobile_environment["ssao_enabled"], false, "high on mobile: SSAO in the record")
	check(environment.glow_enabled, "high on mobile: glow is on")
	check_eq(viewport.msaa_3d, Viewport.MSAA_4X, "high on mobile: MSAA 4x")
	# Compatibility has SSAO but no screen-space anti-aliasing, which the low profile uses.
	check_eq(high.apply(viewport, environment, sun, "gl_compatibility")["not_available"], [],
			"high on gl_compatibility")
	check(environment.ssao_enabled, "high on gl_compatibility: SSAO is on")
	var low_on_gl: Dictionary = low.apply(viewport, environment, sun, "gl_compatibility")
	var gl_viewport: Dictionary = low_on_gl["viewport"]
	check_eq(low_on_gl["not_available"], ["screen_space_aa"], "low on gl_compatibility")
	check_eq(viewport.screen_space_aa, Viewport.SCREEN_SPACE_AA_DISABLED,
			"low on gl_compatibility: no screen-space anti-aliasing")
	check_eq(gl_viewport["screen_space_aa"], Viewport.SCREEN_SPACE_AA_DISABLED,
			"low on gl_compatibility: screen-space anti-aliasing in the record")
	check_eq(low.apply(viewport, environment, sun, "mobile")["not_available"], [],
			"low on mobile: it switches on nothing that mobile lacks")
	check_eq(viewport.screen_space_aa, Viewport.SCREEN_SPACE_AA_FXAA, "low on mobile: FXAA")
	# A rendering method that the table does not know gets the whole profile.
	check_eq(high.apply(viewport, environment, sun, "some_new_method")["not_available"], [],
			"an unknown rendering method")
	# The table names only settings that a profile can switch on.
	check(not BenchQualityProfile.NOT_AVAILABLE.has("forward_plus"), "forward_plus lacks nothing")
	for method: String in BenchQualityProfile.NOT_AVAILABLE:
		for setting: String in BenchQualityProfile.not_available_on(method):
			check(BenchQualityProfile.VIEWPORT_SETTINGS.has(setting)
					or BenchQualityProfile.ENVIRONMENT_SETTINGS.has(setting),
					"%s lacks %s, which is a setting of a profile" % [method, setting])
	check_eq(BenchQualityProfile.not_available_on("forward_plus").size(), 0, "nothing listed")
	viewport.free()
	sun.free()


func _preset(preset_name: String) -> BenchPreset:
	return BenchPreset.load_named(preset_name)


func _build(
		preset: BenchPreset, layers: PackedStringArray = BenchArgs.LAYERS, density: float = 1.0,
		composition_seed: int = SEED
) -> BenchCorridor:
	var corridor: BenchCorridor = BenchCorridor.new()
	corridor.build(preset, layers, density, composition_seed)
	_built.append(corridor)
	return corridor


func _positions(actors: BenchActors) -> Array[Vector3]:
	var positions: Array[Vector3] = [actors.camera.position, actors.train.position]
	for slot: Node3D in actors.slots:
		positions.append(slot.position)
	return positions
