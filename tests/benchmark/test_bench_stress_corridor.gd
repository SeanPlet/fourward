extends "res://tests/harness/suite.gd"
## The stress corridor of the benchmark harness (task 01-stress-corridor; docs/BENCHMARKING.md
## section 16): the counts of one view of the presets (docs/ART_ASSET_PLAN.md section 13.4), the
## density and the seed, layers that do not change each other, the race of four on the real
## simulation at the speed cap, the moving hazard on the tick schedule, the switches of the race
## and the HUD, the capped effects, and a whole run through the benchmark scene.
##
## Kept short (docs/TESTING_GUIDE.md: the default run stays under 60 s): the representative
## corridor is built once for the cases that read it; the race runs a few seconds only.

const BenchmarkScript := preload("res://scripts/benchmark/benchmark.gd")
const SCENE_PATH: String = "res://scenes/benchmark/benchmark.tscn"
const SEED: int = 20261222
const OTHER_SEED: int = 7
## Counts of one view: fronts left and right, overhead structures, banners, tree crowns,
## spectators, skyline towers (the six scenery counts of the preset), then the fixed counts:
## crowd groups, far crowd cards, skyline depth layers, train cars, trains, racers, boot trails,
## ground streaks, token glows.
const REPRESENTATIVE_SIX: Array[int] = [8, 8, 2, 6, 10, 25, 12]
const HEAVY_SIX: Array[int] = [16, 16, 4, 12, 20, 50, 24]
## `--density=0.4`: 3.2, 0.8, 2.4, 4, 10 and 4.8, rounded.
const DENSITY: float = 0.4
const DENSITY_SIX: Array[int] = [3, 3, 1, 2, 4, 10, 5]
const FIXED: Array[int] = [2, 2, 2, 3, 1, 4, 4, 1, 1]
const FRAME_SECONDS: float = 1.0 / 60.0
## The users of the shared representative corridor; after the last of them it is freed.
const SHARED_USERS: int = 5
## The state hash of the race of four after 6 s (tick 360 at 60 ticks per second) on the train
## layer with `SEED` (task 03-phase03-performance, KI-066): the default run checks one run of the
## race against it, the long run a second run in the same process.
const RACE_HASH: String = "03504e247c7d902b"
## Held back from the default run (docs/TESTING_GUIDE.md section 5 rule 5): the second run of the
## race in one process; the default run shows its hash by `RACE_HASH` in
## test_the_race_runs_on_the_simulation_at_the_speed_cap.
const LONG_TESTS: PackedStringArray = ["test_a_second_run_of_the_race_gives_the_same_state_hash"]

static var _shared: BenchStressCorridor = null
static var _shared_requests: int = 0

var _owned: Array[Node] = []
var _scene: BenchmarkScript = null
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	for node: Node in _owned:
		if is_instance_valid(node):
			node.free()
	_owned.clear()
	if _shared_requests >= SHARED_USERS and _shared != null:
		if is_instance_valid(_shared):
			_shared.free()
		_shared = null


## Task 01-renderer-repeat: the last line of the capture label names the rendering method and
## driver, the build type and the engine (no corridor is built for it).
func test_the_capture_label_names_the_configuration_and_the_build() -> void:
	var line: String = BenchStressCorridor.configuration_label()
	check(line.begins_with("renderer %s/%s | " % [RenderingServer.get_current_rendering_method(),
			RenderingServer.get_current_rendering_driver_name()]), "method and driver: %s" % line)
	check(line.contains("| editor binary, debug |"), "build type of the test run: %s" % line)
	check(line.ends_with("engine %s" % str(Engine.get_version_info().get("string", ""))),
			"engine version: %s" % line)


func test_the_representative_preset_gives_the_counts_of_one_view() -> void:
	var corridor: BenchStressCorridor = _representative()
	var view: Dictionary = corridor.per_view()
	check_eq(_six(view), REPRESENTATIVE_SIX, "scenery counts of one view")
	check_eq(_fixed(view), FIXED, "fixed counts of one view")
	check_eq(view["skyline_towers_by_layer"], {"skyline_tower_0": 6, "skyline_tower_1": 6},
			"towers per depth layer")
	check(view["uniform"], "every segment holds the counts of one view")
	var composition: Dictionary = corridor.composition_record()
	check_eq(composition["per_view"], view, "the result stores the counts of one view")
	check_eq(composition["corridor"]["name"], BenchStressCorridor.SCENARIO_NAME, "corridor name")
	check_eq(composition["corridor"]["camera_far_m"], BenchStressCorridor.CAMERA_FAR_M,
			"the bounded far range of the camera")
	check_near(corridor.stress_actors.camera.far, BenchStressCorridor.CAMERA_FAR_M, 0.001,
			"far range of the follow camera")


func test_heavy_doubles_the_six_scenery_counts_and_nothing_else() -> void:
	var heavy: BenchStressCorridor = _build("stress_heavy", BenchArgs.LAYERS, 1.0, SEED)
	var view: Dictionary = heavy.per_view()
	check_eq(_six(view), HEAVY_SIX, "heavy: scenery counts of one view")
	check_eq(_fixed(view), FIXED, "heavy: fixed counts of one view")
	var doubled: Array[int] = []
	for count: int in _six(_representative().per_view()):
		doubled.append(2 * count)
	check_eq(_six(view), doubled, "heavy is twice representative")
	check_eq(heavy.stress_actors.particle_total(), _representative().stress_actors.particle_total(),
			"the effects are not scaled")


func test_density_scales_the_same_six_counts() -> void:
	var scaled: BenchStressCorridor = _build("stress_representative", BenchArgs.LAYERS, DENSITY,
			SEED)
	var view: Dictionary = scaled.per_view()
	check_eq(_six(view), DENSITY_SIX, "--density=%s: scenery counts of one view" % DENSITY)
	check_eq(_fixed(view), FIXED, "--density=%s: fixed counts of one view" % DENSITY)


func test_the_seed_decides_the_hash_and_not_the_counts() -> void:
	var first: Dictionary = _representative().composition_record()
	var again: Dictionary = _build("stress_representative", BenchArgs.LAYERS, 1.0,
			SEED).composition_record()
	check_eq(again["hash"], first["hash"], "the same seed gives the same hash")
	check_eq(again["layer_hashes"], first["layer_hashes"], "and the same layers")
	var other: Dictionary = _build("stress_representative", BenchArgs.LAYERS, 1.0,
			OTHER_SEED).composition_record()
	check_ne(other["hash"], first["hash"], "another seed gives another hash")
	check_eq(_six(other["per_view"]), _six(first["per_view"]), "with the same scenery counts")
	check_eq(other["instances_per_layer"], first["instances_per_layer"], "and the same instances")


func test_switching_a_layer_off_leaves_the_other_layers_unchanged() -> void:
	var full: Dictionary = _representative().composition_record()
	# Each of the seven layers alone holds what it holds among all seven, so no layer depends on
	# another being on (the effects ride on slot anchors and plan the tokens themselves).
	for layer: String in BenchArgs.LAYERS:
		var alone: Dictionary = _build("stress_representative", PackedStringArray([layer]), 1.0,
				SEED).composition_record()
		check_eq(alone["layer_hashes"][layer], full["layer_hashes"][layer],
				"%s alone is the same as among all layers" % layer)
		check_eq(alone["instances_per_layer"][layer], full["instances_per_layer"][layer],
				"instances of %s alone" % layer)
		_free_owned()
	var layers: PackedStringArray = BenchArgs.LAYERS.duplicate()
	layers.remove_at(layers.find("racers"))
	var without: Dictionary = _build("stress_representative", layers, 1.0,
			SEED).composition_record()
	for layer: String in BenchArgs.LAYERS:
		if layer == "racers":
			check_eq(without["layer_hashes"][layer], "", "racers are off")
			check_eq(without["instances_per_layer"][layer], 0, "no racer")
		else:
			check_eq(without["layer_hashes"][layer], full["layer_hashes"][layer],
					"%s is the same with the racers off" % layer)


func test_the_race_runs_on_the_simulation_at_the_speed_cap() -> void:
	check_eq(_race_hash(), RACE_HASH, "the race gives its pinned state hash")


func test_a_second_run_of_the_race_gives_the_same_state_hash() -> void:
	var first: String = _race_hash()
	check_eq(_race_hash(), first, "the same race gives the same state hash twice")
	check_eq(first, RACE_HASH, "and it is the pinned hash")


func test_the_moving_hazard_follows_the_tick_schedule() -> void:
	var corridor: BenchStressCorridor = _build("stress_representative",
			PackedStringArray(["train"]), 1.0, SEED)
	var train: MeshInstance3D = _first_moving_node(corridor)
	if not check_not_null(train, "the train has a moving car"):
		return
	var seconds: float = 0.0
	var last_z: float = train.position.z
	for at: float in [3.5, 6.0, 10.0]:
		_advance(corridor, seconds, at)
		seconds = at
		var error: float = corridor.stress_actors.hazard_error_m()
		check(error >= 0.0 and error <= BenchStressActors.HAZARD_TOLERANCE_M,
				"at %s s the car is drawn %s m from its proxy" % [at, error])
		check(train.position.z < last_z, "the car moves on along the course by %s s" % at)
		last_z = train.position.z


## KI-062 (task 02-phase02-performance): when the race steps a tick after the measured interval,
## the moving hazard is still checked at the drawn moment of the last measured frame.
func test_the_hazard_is_checked_before_the_ticks_after_the_interval() -> void:
	var corridor: BenchStressCorridor = _build("stress_representative",
			PackedStringArray(["train"]), 1.0, SEED)
	corridor.set_interval(0.0, 0.5)
	# 29 frames of 1/60 s: the clock stands before the 30th tick, which the hash needs.
	_advance(corridor, 0.0, 29.0 * FRAME_SECONDS + 0.001)
	corridor.on_measure_end(0.5)
	var record: Dictionary = corridor.extra_record()["simulation"]
	check(int(record["ticks_after_interval"]) >= 1, "a tick was stepped after the interval: %s"
			% record["ticks_after_interval"])
	check(float(record["hazard_visual_error_m"]) <= BenchStressActors.HAZARD_TOLERANCE_M,
			"the car was checked before that tick: %s m" % record["hazard_visual_error_m"])
	check_eq(record["hazard_checked"], "before the ticks stepped after the measured interval",
			"the record says when")


func test_the_switches_turn_the_race_and_the_hud_off() -> void:
	check_null(_representative().stress_actors.hud, "--hud=off builds no HUD")
	var corridor: BenchStressCorridor = _build("stress_representative",
			PackedStringArray(["racers"]), 1.0, SEED, false, true)
	check_not_null(corridor.stress_actors.hud, "--hud=on builds the HUD")
	_advance(corridor, 0.0, 5.0)
	var record: Dictionary = corridor.extra_record()["simulation"]
	check_eq(record["enabled"], false, "--simulation=off: no simulation")
	var state: RaceState = corridor.stress_actors.get_race_state()
	for racer: RacerState in state.racers:
		check_near(racer.motion.s, 18.0 * 2.0, 0.31, "the stand-in of racer %d runs at 18 m/s"
				% racer.slot)
		check_eq(racer.motion.lane_to, corridor.race.course.start_lanes[racer.slot],
				"in its start lane")


func test_the_effects_have_fixed_amounts_within_the_cap() -> void:
	var corridor: BenchStressCorridor = _representative()
	var effects: Dictionary = corridor.stress_actors.effects_record()
	var before: int = corridor.stress_actors.particle_total()
	check_eq(effects["emitters_built"], 10, "four trails, four spark emitters, streaks, glow")
	check_eq(effects["particles_built"], effects["particles_configured"], "built as configured")
	check(before <= int(effects["cap"]), "%d particles within the cap %s"
			% [before, effects["cap"]])
	check_eq(effects["per_emitter"], {"trail": 48, "sparks": 24, "streaks": 64, "token_glow": 24},
			"amounts of the preset below the cap")
	corridor.freeze_at(6.0)
	check_eq(corridor.stress_actors.particle_total(), before, "the amounts do not change")


func test_the_switch_arguments_are_read_and_refused_for_the_greybox() -> void:
	var args: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray(["--simulation=off",
			"--hud=on"])))
	check(args.is_valid(), "the switches are known: %s" % str(args.problems))
	check(not args.simulation_on and args.hud_on and args.switches_given, "values of the switches")
	var wrong: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray(["--hud=maybe"])))
	check(not wrong.is_valid(), "a switch takes on or off only")
	var plain: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray()))
	check(plain.simulation_on and plain.hud_on and not plain.switches_given, "both on by default")
	_start(PackedStringArray(["--preset=representative", "--hud=off"]))
	check_eq(_exit_code, 1, "a switch with the greybox preset is refused")
	check_contains(_report_line, "apply to a stress preset only", "the reason is printed")


func test_a_stress_run_through_the_benchmark_scene_records_race_and_switches() -> void:
	if not _start(PackedStringArray(["--preset=stress_representative", "--layers=track,train",
			"--simulation=off", "--hud=off", "--warmup=0.2", "--duration=0.5", "--seed=5"])):
		return
	var now: int = 1000000
	for frame: int in 50:
		_scene.step_frame(now)
		now += 16667
	if not check(_scene.is_finished(), "the run is over"):
		return
	check_eq(_exit_code, 0, "exit code: %s" % _report_line)
	var result: Dictionary = _scene.get_result()
	check_eq(result["run"]["scenario"], BenchStressCorridor.SCENARIO_NAME, "scenario")
	check_eq(result["context"]["simulation"], "off", "the switch of the race is recorded")
	check_eq(result["context"]["hud"], "off", "the switch of the HUD is recorded")
	check_eq(result["simulation"]["enabled"], false, "the race record says off")
	for key: String in ["effects", "growth"]:
		check(result.has(key), "the result has %s" % key)
	check(result["memory"].has("process_probe"), "the result has the memory probe")
	check_eq(result["composition"]["layers"], ["track", "train"], "layers of the run")


## One race of four on the train layer for 6 s, with its checks; returns its state hash.
func _race_hash() -> String:
	var corridor: BenchStressCorridor = _build("stress_representative",
			PackedStringArray(["train"]), 1.0, SEED)
	corridor.set_interval(3.0, 3.0)
	_advance(corridor, 0.0, 6.0)
	corridor.on_measure_end(6.0)
	var record: Dictionary = corridor.extra_record()["simulation"]
	check(record["enabled"], "the race runs on the simulation")
	check_eq(record["ticks_per_second"], 60, "tick rate of the simulation")
	check_eq(record["hash_tick"], 360, "the hash is taken after 6 s at 60 ticks per second")
	check(int(record["ticks_stepped"]) >= 360, "ticks stepped: %s" % record["ticks_stepped"])
	check_eq(record["hits"], 0, "no hit")
	check_eq(record["falls"], 0, "no fall")
	check_eq(record["scripts"], PackedStringArray(["stress_0", "stress_1", "stress_2",
			"stress_3"]), "four recorded scripts")
	check_eq(String(record["state_hash"]).length(), 16, "a state hash is recorded")
	var state: RaceState = corridor.stress_actors.get_race_state()
	check_eq(state.phase, RaceState.Phase.RACING, "the race is on after the countdown")
	check_eq(state.racers.size(), 4, "four racers")
	for racer: RacerState in state.racers:
		check_near(racer.motion.forward_speed, 18.0, 0.0001,
				"racer %d runs at the speed cap" % racer.slot)
	var hash_text: String = String(record["state_hash"])
	_free_owned()
	return hash_text


## The representative corridor shared by several cases (all layers, race on, HUD off).
func _representative() -> BenchStressCorridor:
	_shared_requests += 1
	if _shared != null and is_instance_valid(_shared):
		return _shared
	_shared = _make("stress_representative", BenchArgs.LAYERS, 1.0, SEED, true, false)
	return _shared


## A corridor of this case, freed after it.
func _build(preset_name: String, layers: PackedStringArray, density: float,
		composition_seed: int, simulation: bool = true, hud: bool = false) -> BenchStressCorridor:
	var corridor: BenchStressCorridor = _make(preset_name, layers, density, composition_seed,
			simulation, hud)
	_owned.append(corridor)
	return corridor


func _make(preset_name: String, layers: PackedStringArray, density: float,
		composition_seed: int, simulation: bool, hud: bool) -> BenchStressCorridor:
	var corridor: BenchStressCorridor = BenchStressCorridor.new()
	corridor.simulation_enabled = simulation
	corridor.hud_enabled = hud
	scene_tree().root.add_child(corridor)
	corridor.build(BenchPreset.load_named(preset_name), layers, density, composition_seed)
	return corridor


func _free_owned() -> void:
	for node: Node in _owned:
		if is_instance_valid(node):
			node.free()
	_owned.clear()


## Moves the corridor from `from` to `to` seconds in frames of 1/60 s.
func _advance(corridor: BenchStressCorridor, from: float, to: float) -> void:
	var at: float = from
	while at < to - 0.0001:
		at = minf(at + FRAME_SECONDS, to)
		corridor.advance_to(at)


func _six(view: Dictionary) -> Array[int]:
	var counts: Array[int] = []
	for key: String in ["facade_fronts_left", "facade_fronts_right", "overhead_structures",
			"banner_surfaces", "tree_crowns", "spectators", "skyline_towers"]:
		counts.append(int(view[key]))
	return counts


func _fixed(view: Dictionary) -> Array[int]:
	var counts: Array[int] = []
	for key: String in ["crowd_groups", "far_crowd_cards", "skyline_depth_layers", "train_cars",
			"train_count", "racers", "boot_trails", "ground_streaks", "token_glows"]:
		counts.append(int(view[key]))
	return counts


func _first_moving_node(corridor: BenchStressCorridor) -> MeshInstance3D:
	for proxy: CollisionProxy in corridor.race.course.build_proxies():
		if proxy.schedule != null:
			return corridor.train_visuals.proxy_node(proxy.id)
	return null


func _start(arguments: PackedStringArray) -> bool:
	_exit_code = -1
	_report_line = ""
	var node: Node = (load(SCENE_PATH) as PackedScene).instantiate()
	_scene = node as BenchmarkScript
	if _scene == null:
		node.free()
		fail("the root node of %s does not run benchmark.gd" % SCENE_PATH)
		return false
	_scene.user_args = UserArgs.new(arguments)
	_scene.embedded = true
	_scene.run_finished.connect(_on_run_finished)
	scene_tree().root.add_child(_scene)
	_scene.set_process(false)
	_owned.append(_scene)
	return true


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_exit_code = exit_code
	_report_line = report_line
