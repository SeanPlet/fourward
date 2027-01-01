class_name BenchStressCorridor
extends BenchCorridor
## The representative stress corridor of Phase 01 (docs/BENCHMARKING.md section 16; 05 "build
## representative corridor stress scene with fake skyline and crowd tiers"; 09 gate process
## step 1). A performance prototype built with the techniques of 09, not the art of Phase 08:
## every capture of it is labelled PROTOTYPE with temporary assets.
##
## The course is `resources/maps/stress_corridor_course.tres`, cut into segments of one view
## (`BenchPreset.view_length_m`); each segment holds the counts of one view
## (docs/ART_ASSET_PLAN.md section 13.4). Layers, as on the greybox corridor: `track` (tier A:
## `CourseVisuals` without the moving proxies, railings, gantries, hazard marks, tokens),
## `facades` (tier B), `crowd` (tier B near crowd, tier C far crowd cards), `skyline` (tier C:
## towers in two depth layers and the far plane), `train` (tier A: the moving proxies, rails,
## windows), `racers` (four rigged racers) and `fx` (capped). The race, the follow camera and
## the HUD are `BenchStressActors`; `--simulation` and `--hud` switch the race and the HUD off.
## Each layer and each segment draws from its own random stream: switching a layer off never
## changes another layer.

const SCENARIO_NAME: String = "stress_corridor"
const CAMERA_FAR_M: float = 1000.0
const SEGMENTS_BEHIND: int = 1
const LABEL_TEXT: String = ("PROTOTYPE | TEMPORARY ASSETS: performance prototype of the stress"
		+ " corridor, placeholder racers, not production art")
## Where the label of a capture stands: the top band between the rank panel and the race
## panel of the HUD (shares of the viewport), and its font size at a height of 1080 pixels.
const LABEL_LEFT_SHARE: float = 0.22
const LABEL_TOP_SHARE: float = 0.004
const LABEL_FONT_PX_AT_1080: float = 19.0
const STRESS_TIERS: Dictionary = {
	"track": "A", "facades": "B", "crowd": "B (near crowd), C (far crowd cards)",
	"skyline": "C", "train": "A", "racers": "A", "fx": "A (cosmetic, capped)",
}

var simulation_enabled: bool = true
var hud_enabled: bool = true
## The FLOW effects and the feedback cues (task 02-phase02-performance; `--flow-fx`, `--audio`).
var flow_effects_enabled: bool = false
var audio_enabled: bool = false
## The parts of Phase 02 that are not drawn (`--phase02-off`, task 02-phase02-performance-fix1-2).
var phase02_off: PackedStringArray = PackedStringArray()
## The two other diagnostics of that task (`--part-costs`, `--phase02-toggle`; section 16.14).
var part_costs: bool = false
var phase02_toggle: PackedStringArray = PackedStringArray()
var race: BenchStressRace = null
var scenery: SceneryKit = null
var track_visuals: CourseVisuals = null
var train_visuals: CourseVisuals = null
var track_kit: CorridorTrack = null
var stress_actors: BenchStressActors = null
var first_segment: int = 0
var last_segment: int = 0
var last_skyline_segment: int = 0

var _counts: Dictionary = {}
var _particles_at_build: int = 0
var _particles_at_end: int = -1
## The particle total, sampled at every advance of the run up to the end of the measured
## interval: its smallest and largest value and the number of samples.
var _particles_min: int = -1
var _particles_max: int = -1
var _particle_samples: int = 0
var _sampling_particles: bool = true
var _hazard_error_at_end: float = -1.0
var _label: Label = null


func build(
		preset: BenchPreset, layers: PackedStringArray, density: float, composition_seed: int
) -> void:
	_preset = preset
	_layers = layers
	_density = density
	_seed = composition_seed
	race = BenchStressRace.load_from(preset.race_path)
	var course: RaceCourse = race.course
	scenery = SceneryKit.new(course)
	block_length = preset.view_length_m
	loop_length = course.route_length_m
	first_segment = -SEGMENTS_BEHIND
	last_segment = ceili(course.route_length_m / block_length) - 1
	last_skyline_segment = ceili((course.route_length_m + CAMERA_FAR_M) / block_length) - 1
	blocks_built = last_segment - first_segment + 1
	_counts = counts_of(preset, density)
	_build_stress_base()
	if layers.has("track"):
		var root: Node3D = SceneryKit.add_holder(self, "track")
		track_visuals = CourseVisuals.new()
		track_visuals.name = "course"
		track_visuals.build_moving = false
		SceneryKit.mark_tier(track_visuals, "A")
		root.add_child(track_visuals)
		# The branch previews of a course of `RoutePieces` are drawn as arrows (task
		# 03-phase03-performance; empty on the races of Phase 01 and Phase 02).
		track_visuals.build(course, race.simulation, race.previews)
		track_kit = CorridorTrack.new(scenery)
		track_kit.note_course(track_visuals, "track", block_length)
		_each_segment(root, "track", first_segment, last_segment)
		track_kit.build_gantries(root, block_length)
	for layer: String in ["facades", "crowd"]:
		if layers.has(layer):
			_each_segment(SceneryKit.add_holder(self, layer), layer, first_segment, last_segment)
	if layers.has("skyline"):
		var sky_root: Node3D = SceneryKit.add_holder(self, "skyline")
		_each_segment(sky_root, "skyline", first_segment, last_skyline_segment)
		CorridorSkyline.new(scenery).build_far_plane(sky_root,
				float(first_segment) * block_length - 200.0,
				float(last_skyline_segment + 1) * block_length + 200.0)
	if layers.has("train"):
		var train_root: Node3D = SceneryKit.add_holder(self, "train")
		train_visuals = CourseVisuals.new()
		train_visuals.name = "course_moving"
		train_visuals.build_static = false
		SceneryKit.mark_tier(train_visuals, "A")
		train_root.add_child(train_visuals)
		train_visuals.build(course, race.simulation)
		var train_kit: CorridorTrack = CorridorTrack.new(scenery) if track_kit == null else (
				track_kit)
		train_kit.note_course(train_visuals, "train", block_length)
		train_kit.build_train(train_root, train_visuals, block_length)
	stress_actors = BenchStressActors.new()
	stress_actors.name = "actors"
	SceneryKit.mark_tier(stress_actors, "A")
	add_child(stress_actors)
	var tokens: CorridorTrack = track_kit
	if tokens == null and layers.has("fx"):
		tokens = _planned_tokens()
	stress_actors.flow_effects_enabled = flow_effects_enabled
	stress_actors.audio_enabled = audio_enabled
	stress_actors.phase02_off = phase02_off
	stress_actors.part_costs = part_costs
	stress_actors.phase02_toggle = phase02_toggle
	stress_actors.track_visuals = track_visuals
	stress_actors.build(race, preset, layers, simulation_enabled, hud_enabled, train_visuals,
			tokens, CAMERA_FAR_M)
	_note_actors()
	_particles_at_build = stress_actors.particle_total()
	stress_actors.advance_to(0.0)
	_sample_particles()


## The counts of one view for the builders: the six scenery counts multiplied by the density,
## and the fixed counts of the preset.
static func counts_of(preset: BenchPreset, density: float) -> Dictionary:
	var counts: Dictionary = {}
	for count_name: String in BenchPreset.SCENERY_COUNTS:
		counts[count_name] = preset.scaled(count_name, density)
	counts["crowd_groups"] = preset.crowd_groups
	counts["skyline_depth_layers"] = preset.skyline_depth_layers
	return counts


func advance_to(seconds: float) -> void:
	stress_actors.advance_to(seconds)
	if _sampling_particles:
		_sample_particles()


func _sample_particles() -> void:
	var total: int = stress_actors.particle_total()
	_particles_min = total if _particle_samples == 0 else mini(_particles_min, total)
	_particles_max = total if _particle_samples == 0 else maxi(_particles_max, total)
	_particle_samples += 1


func scenario_name() -> String:
	return SCENARIO_NAME


## The tick at whose end the state hash is taken: warm-up and duration on the tick clock.
func set_interval(warmup_seconds: float, duration_seconds: float) -> void:
	stress_actors.set_hash_target(roundi((warmup_seconds + duration_seconds)
			* float(race.simulation.ticks_per_second)))
	if part_costs:
		stress_actors.reserve_part_costs(duration_seconds)


## The races begun since the build: the race of the build is the first (task
## 01-performance-baseline; the per-race record of `BenchRecorder.races_record`).
func races_begun() -> int:
	return stress_actors.races_begun()


## The beginning of the measured interval: the step times of the race are counted from here.
func on_measure_begin(_seconds: float) -> void:
	stress_actors.begin_measure()


## The end of the measured interval. The moving hazard is checked first, at the drawn moment of
## the last measured frame: `finish_interval` may step a tick more, after which the race state is
## one tick ahead of the drawing (KI-062, fixed by task 02-phase02-performance).
func on_measure_end(_seconds: float) -> void:
	_hazard_error_at_end = stress_actors.hazard_error_m()
	stress_actors.end_measure()
	stress_actors.finish_interval()
	_particles_at_end = stress_actors.particle_total()
	_sample_particles()
	_sampling_particles = false


func freeze_at(seconds: float) -> void:
	stress_actors.freeze_at(seconds)
	if _label == null:
		var layer: CanvasLayer = CanvasLayer.new()
		layer.name = "capture_label"
		layer.layer = 10
		add_child(layer)
		_label = Label.new()
		# Placed in canvas units (the canvas may be stretched from a base size); the label
		# names the size of the window, which is the size of the picture.
		var view: Vector2 = get_viewport().get_visible_rect().size
		_label.text = capture_label_text(seconds, get_tree().root.size)
		_label.position = Vector2(LABEL_LEFT_SHARE * view.x, LABEL_TOP_SHARE * view.y)
		var font_px: int = maxi(roundi(LABEL_FONT_PX_AT_1080 * view.y / 1080.0), 10)
		_label.add_theme_font_size_override(&"font_size", font_px)
		_label.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.2))
		_label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.05, 0.05))
		_label.add_theme_constant_override(&"outline_size", maxi(roundi(font_px * 0.35), 4))
		layer.add_child(_label)


## The four lines of the capture label: the temporary-asset note, what was built, the moment,
## seed and size of the picture, and the configuration that drew it.
func capture_label_text(seconds: float, view: Vector2i) -> String:
	return ("%s\n01-stress-corridor | preset %s | layers %s | simulation %s | HUD %s"
			+ " | FLOW fx %s | audio %s\n%s\n%s") % [
			LABEL_TEXT, _preset.preset_name, ",".join(_layers),
			"on" if simulation_enabled else "off", "on" if hud_enabled else "off",
			"on" if flow_effects_enabled else "off", "on" if audio_enabled else "off",
			"seed %d | race seed %d | scenario %.1f s = tick %d | %dx%d" % [_seed,
			race.race_seed, seconds, roundi(seconds * float(race.simulation.ticks_per_second)),
			view.x, view.y], configuration_label()]


## The last line of the capture label (added by task 01-renderer-repeat): the rendering method
## and driver that drew the picture, the build type and the engine, so that the captures of
## several configurations and builds are told apart by the picture itself.
static func configuration_label() -> String:
	return "renderer %s/%s | %s, %s | engine %s" % [
			RenderingServer.get_current_rendering_method(),
			RenderingServer.get_current_rendering_driver_name(),
			"editor binary" if OS.has_feature("editor") else "exported build",
			"debug" if OS.is_debug_build() else "release",
			str(Engine.get_version_info().get("string", ""))]


func extra_record() -> Dictionary:
	var effects: Dictionary = stress_actors.effects_record()
	effects["particles_at_build"] = _particles_at_build
	effects["particles_at_measure_end"] = _particles_at_end
	effects["particles_min_over_run"] = _particles_min
	effects["particles_max_over_run"] = _particles_max
	effects["particle_samples"] = _particle_samples
	effects["constant"] = (_particles_min == _particles_at_build
			and _particles_max == _particles_at_build
			and (_particles_at_end < 0 or _particles_at_end == _particles_at_build))
	var simulation: Dictionary = stress_actors.simulation_record()
	simulation["hazard_visual_error_m"] = snappedf(_hazard_error_at_end, 0.000001)
	simulation["hazard_tolerance_m"] = BenchStressActors.HAZARD_TOLERANCE_M
	# Added by task 02-phase02-performance (docs/BENCHMARKING.md section 16.13).
	simulation["hazard_checked"] = "before the ticks stepped after the measured interval"
	var record: Dictionary = {
		"simulation": simulation, "effects": effects, "flow": stress_actors.flow_record(),
		"flow_effects": stress_actors.flow_effects_record(), "audio": stress_actors.audio_record(),
		"phase02_additions": stress_actors.phase02_additions_record(),
	}
	# Added by task 02-phase02-performance-fix1-2, only for a run of the diagnostic (section 16.14).
	if not phase02_off.is_empty():
		record["phase02_off"] = stress_actors.phase02_off_record()
	if part_costs:
		record["part_costs"] = stress_actors.part_costs_record()
	if not phase02_toggle.is_empty():
		record["phase02_toggle"] = stress_actors.phase02_toggle_record()
	# Added by task 03-phase03-performance (section 16.15): the check only on a course with rails or
	# branches; the additions of Phase 03 that the composition holds in every run.
	if stress_actors.is_traversal():
		record["phase03_check"] = stress_actors.phase03_check_record()
	record["phase03_additions"] = stress_actors.phase03_additions_record(self)
	return record


func composition_record() -> Dictionary:
	var instances: Dictionary = {}
	var hashes: Dictionary = {}
	for layer: String in BenchArgs.LAYERS:
		instances[layer] = scenery.instance_count(layer)
		hashes[layer] = scenery.layer_hash(layer)
	var lines: PackedStringArray = PackedStringArray()
	for layer: String in BenchArgs.LAYERS:
		lines.append("%s=%s" % [layer, hashes[layer]])
	var record: Dictionary = {
		"hash": "\n".join(lines).sha256_text(),
		"seed": _seed,
		"density": _density,
		"layers": Array(_layers),
		"preset": _preset.describe(),
		"instances_per_layer": instances,
		"layer_hashes": hashes,
		"tiers": STRESS_TIERS,
		"corridor": {
			"name": SCENARIO_NAME,
			"course_id": String(race.course.course_id),
			"lane_count": race.course.lane_count,
			"lane_width_m": race.course.lane_width_m,
			"segment_length_m": block_length,
			"first_segment": first_segment,
			"last_segment": last_segment,
			"last_skyline_segment": last_skyline_segment,
			"loop_length_m": loop_length,
			"route_length_m": race.course.route_length_m,
			"finish_s_m": race.course.finish_s,
			"camera_far_m": CAMERA_FAR_M,
			"speed_m_per_s": race.movement.base_speed_mps,
			"simulation": simulation_enabled,
			"hud": hud_enabled,
			"flow_effects": flow_effects_enabled,
			"audio": audio_enabled,
			"race_path": race.resource_path,
		},
		"per_view": per_view(),
		"generated_textures": Array(scenery.textures.generated_names()),
		"generated_texture_bytes": scenery.textures.generated_bytes(),
	}
	record.merge(BenchCensus.count(self))
	return record


## What one view holds: the counts of segment 0, and whether every segment of the corridor
## holds the same (`uniform`).
func per_view() -> Dictionary:
	var view: Dictionary = _segment_view(0)
	var uniform: bool = true
	for segment: int in range(first_segment, last_segment + 1):
		var other: Dictionary = _segment_view(segment)
		for key: String in ["facade_fronts_left", "facade_fronts_right", "overhead_structures",
				"banner_surfaces", "tree_crowns", "spectators", "crowd_groups"]:
			if other[key] != view[key]:
				uniform = false
		if other["skyline_towers"] != view["skyline_towers"]:
			uniform = false
	view["uniform"] = uniform
	view["train_cars"] = _train_cars()
	view["train_count"] = 1 if _train_cars() > 0 else 0
	view["racers"] = stress_actors.racers.size() if stress_actors != null else 0
	var effects: Dictionary = stress_actors.effects_record() if stress_actors != null else {}
	view["boot_trails"] = int(effects.get("boot_trails", 0)) if _layers.has("fx") else 0
	view["ground_streaks"] = int(effects.get("ground_streaks", 0)) if _layers.has("fx") else 0
	view["token_glows"] = int(effects.get("token_glows", 0)) if _layers.has("fx") else 0
	return view


func _segment_view(segment: int) -> Dictionary:
	var groups: int = 0
	var cards: int = 0
	for chunk: Dictionary in scenery.chunks():
		if chunk["layer"] == "crowd" and int(chunk["segment"]) == segment:
			if chunk["kind"] == CorridorScenery.KIND_SPECTATOR:
				groups += 1
			elif chunk["kind"] == CorridorScenery.KIND_CROWD_CARD:
				cards += 1
	var towers: Dictionary = {}
	var total_towers: int = 0
	for depth: int in maxi(int(_counts["skyline_depth_layers"]), 1):
		var kind: String = CorridorSkyline.KIND_TOWER_PREFIX + str(depth)
		var in_layer: int = scenery.count_of("skyline", segment, kind)
		towers[kind] = in_layer
		total_towers += in_layer
	var depth_layers: int = 0
	for kind: String in towers:
		if int(towers[kind]) > 0:
			depth_layers += 1
	return {
		"segment": segment,
		"facade_fronts_left": scenery.count_of("facades", segment,
				CorridorScenery.KIND_FACADE_LEFT),
		"facade_fronts_right": scenery.count_of("facades", segment,
				CorridorScenery.KIND_FACADE_RIGHT),
		"overhead_structures": scenery.count_of("facades", segment,
				CorridorScenery.KIND_OVERHEAD),
		"banner_surfaces": scenery.count_of("facades", segment, CorridorScenery.KIND_BANNER),
		"tree_crowns": scenery.count_of("facades", segment, CorridorScenery.KIND_TREE_CROWN),
		"spectators": scenery.count_of("crowd", segment, CorridorScenery.KIND_SPECTATOR),
		"crowd_groups": groups,
		"far_crowd_cards": cards,
		"skyline_towers": total_towers,
		"skyline_towers_by_layer": towers,
		"skyline_depth_layers": depth_layers,
	}


func _train_cars() -> int:
	if train_visuals == null:
		return 0
	var cars: int = 0
	for proxy: CollisionProxy in race.course.build_proxies():
		if proxy.schedule != null and train_visuals.proxy_node(proxy.id) != null:
			cars += 1
	return cars


func _each_segment(root: Node3D, layer: String, from_segment: int, to_segment: int) -> void:
	var layer_index: int = BenchArgs.LAYERS.find(layer)
	var scenery_b: CorridorScenery = CorridorScenery.new(scenery)
	var skyline: CorridorSkyline = CorridorSkyline.new(scenery)
	for segment: int in range(from_segment, to_segment + 1):
		var holder: Node3D = SceneryKit.add_holder(root, "segment_%d" % (segment - from_segment))
		var s0: float = float(segment) * block_length
		var generator: RandomNumberGenerator = SceneryKit.stream(_seed, [layer_index, segment])
		match layer:
			"track":
				track_kit.build_segment(holder, segment, s0, block_length, generator)
			"facades":
				scenery_b.build_facades(holder, segment, s0, block_length, _counts, generator)
			"crowd":
				scenery_b.build_crowd(holder, segment, s0, block_length, _counts, generator)
			"skyline":
				skyline.build_segment(holder, segment, s0, block_length, _counts, generator)


## The tokens of the track without the track (it is switched off): the same streams as
## `_each_segment` give the same tokens, so the glow of the effects stays where it is with the
## track on, and the effects layer does not depend on the track layer.
func _planned_tokens() -> CorridorTrack:
	var planned: CorridorTrack = CorridorTrack.new(scenery)
	var layer_index: int = BenchArgs.LAYERS.find("track")
	for segment: int in range(first_segment, last_segment + 1):
		planned.plan_token(float(segment) * block_length, block_length,
				SceneryKit.stream(_seed, [layer_index, segment]))
	return planned


## The sky, the haze and one directional light with shadows: the base of every run.
func _build_stress_base() -> void:
	environment = CorridorSkyline.make_environment()
	var world: WorldEnvironment = WorldEnvironment.new()
	world.name = "environment"
	world.environment = environment
	add_child(world)
	sun = DirectionalLight3D.new()
	sun.name = "sun"
	sun.rotation_degrees = Vector3(-46.0, -34.0, 0.0)
	# Warm daylight (docs/VISUAL_REFERENCE_MAP.md section 4.2: Metro Madness is warm daylight).
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)


## The racers and the emitters in the manifest: what was placed, not where it moves.
func _note_actors() -> void:
	for visual: RacerVisual in stress_actors.racers:
		scenery.note("racers", 0, "racer_%d" % visual.get_variant(), Transform3D.IDENTITY,
				visual.get_variant())
	for emitter: GPUParticles3D in stress_actors.emitters:
		scenery.note("fx", 0, String(emitter.name), Transform3D(Basis.IDENTITY,
				emitter.position), emitter.amount)
