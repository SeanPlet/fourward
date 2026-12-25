extends SceneTree
## Evidence script of task 01-performance-baseline (pattern of
## development/autonomy/evidence/01-renderer-repeat/check_runs.gd). It reads the 100 result files of
## `bench/` (exported release build) and the 4 of `bench_debug/` (exported debug build), each copied
## byte for byte from its build folder; checks every run against the conditions of its
## configuration (rules R1 to R4 of COMMANDS.md section 2) and against the others (one machine
## record, no overlap in time); checks that COMMANDS.md quotes each command and each `BENCH_RESULT`
## line exactly once; applies the rules R5 to R11; and writes the tables of entry 2 of
## docs/PERFORMANCE_REPORT.md and of section 8 of docs/PERFORMANCE_BUDGETS.md into `tables.md`.
## Once entry 2 exists, every row of `tables.md` must stand in it, and every table row of entry 2
## and of that section must be a row of `tables.md`. It reads files of this repository only and
## writes nothing but `tables.md`.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/check_runs.gd

const EV: String = "res://development/autonomy/evidence/01-performance-baseline"
const EV1: String = "res://development/autonomy/evidence/00-performance-baseline"
const REPORT: String = "res://docs/PERFORMANCE_REPORT.md"
const BUDGETS_DOC: String = "res://docs/PERFORMANCE_BUDGETS.md"
const ENTRY_HEADING: String = "# Entry 2"
const NEXT_ENTRY_HEADING: String = "# Entry 3"
const SECTION_HEADING: String = "## 8."
const NEXT_SECTION_HEADING: String = "## 9."
const BUDGET_FILE: String = "res://resources/benchmark/budget_phase01_stress_corridor.json"
const PHASE00_BUDGET: String = "res://resources/benchmark/budget_phase00_greybox_scene.json"
const TARGETS_09: String = "res://resources/benchmark/budget_09_reference_targets.json"
const REPLAY: String = EV + "/memory_replay/instrument_memory_replay.json"
const RELEASE_BUILD: String = "tools/dev/run_build builds/perf_baseline/perf_baseline.exe"
const DEBUG_BUILD: String = "tools/dev/run_build builds/perf_baseline_debug/perf_baseline_debug.exe"
const ENGINE: String = "4.8-stable (official)"
const FRAME_MS: float = 8.33
const A041_SHARE_MS: float = 4.165
const STATIC_TOLERANCE_BYTES: float = 4194304.0
const NODE_TOLERANCE: float = 10.0
const HAZARD_TOLERANCE_M: float = 0.001
const MIB: float = 1.0 / 1048576.0
const KINDS: PackedStringArray = ["cold1", "warm1", "warm2", "warm3"]
const ALL_LAYERS: String = "track,facades,crowd,skyline,train,racers,fx"
const SCENERY: String = "track,facades,crowd,skyline,train"
const SWEEP_1: PackedFloat64Array = [0.5, 1.0, 2.0, 4.0, 8.0, 16.0, 32.0, 64.0]
const SWEEP_2: PackedFloat64Array = [0.5, 1.0, 2.0, 4.0, 8.0]
const DENSITY_HASHES: Dictionary = {
	"0p5": "1d31deb282f3", "1": "9ce9234277b4", "2": "bd729efc1507", "4": "ac8c13d58936",
	"8": "fcabf82d8622", "16": "ef00fddd470c", "32": "65d1b9244330", "64": "b93650db00cd",
}
## [configuration, layers, simulation on, HUD on, composition hash].
const LAYER_STEPS: Array = [
	["layers_1_track", "track", false, false, "802bc7782097"],
	["layers_2_facades", "track,facades", false, false, "6a8ae9196e84"],
	["layers_3_crowd", "track,facades,crowd", false, false, "e0e40e0cf9b0"],
	["layers_4_skyline", "track,facades,crowd,skyline", false, false, "e5216a9ade66"],
	["layers_5_train", SCENERY, false, false, "1e488058c75a"],
	["layers_6_racers", SCENERY + ",racers", false, false, "1021291a7f0b"],
	["layers_7_simulation", SCENERY + ",racers", true, false, "1021291a7f0b"],
	["layers_8_hud", SCENERY + ",racers", true, true, "1021291a7f0b"],
]
const MACHINE: PackedStringArray = [
	"context.cpu_name", "context.cpu_logical_cores", "context.ram_bytes", "context.os_name",
	"context.os_version", "context.gpu_name", "context.gpu_vendor", "context.gpu_api_version",
	"context.gpu_driver_name", "context.gpu_driver_version", "context.screen_size",
	"context.screen_refresh_hz", "context.display_server",
]
## [entry 2 configuration, entry 1 configuration of `bench_exported/`, all quantities].
const ENTRY1_PAIRS: Array = [
	["baseline", "exported_high", true],
	["density_1_scale2", "exported_proxy_scale2", false],
	["density_4_scale1", "exported_density_4_scale1", false],
	["density_4_scale2", "exported_density_4_scale2", false],
	["density_8_scale2", "exported_density_8_scale2", false],
]
## [title, path, pattern, factor].
const COMPARED: Array = [
	["p99 ms", "frame_time_ms.p99", "%.3f", 1.0],
	["Frame mean ms", "frame_time_ms.mean", "%.4f", 1.0],
	["Render GPU ms", "render_gpu_ms.mean", "%.4f", 1.0],
	["1 % low FPS", "frame_time_ms.one_percent_low_fps", "%.2f", 1.0],
	["Render CPU ms", "render_cpu_ms.mean", "%.4f", 1.0],
	["Draw calls", "render_counts.draw_calls.mean", "%.0f", 1.0],
	["Primitives", "render_counts.primitives.mean", "%.0f", 1.0],
	["Objects in frame", "render_counts.objects.mean", "%.0f", 1.0],
	["Nodes", "nodes.count.max", "%.0f", 1.0],
	["Video memory MiB", "memory.video_bytes.max", "%.1f", MIB],
]
## [title, path, a memory value (render scale 1.0 only), varied by the Phase 00 sweep].
const BUDGET_ROWS: Array = [
	["Draw calls in a frame: mean of a run", "render_counts.draw_calls.mean", false, true],
	["Draw calls in a frame: highest snapshot", "render_counts.draw_calls.max", false, true],
	["Primitives in a frame: mean of a run", "render_counts.primitives.mean", false, true],
	["Primitives in a frame: highest snapshot", "render_counts.primitives.max", false, true],
	["Objects in a frame: mean of a run", "render_counts.objects.mean", false, true],
	["Distinct materials", "composition.distinct_materials", false, false],
	["Mesh surfaces", "composition.mesh_surfaces", false, true],
	["Texture memory, bytes", "memory.texture_bytes.max", true, false],
	["Video memory, bytes", "memory.video_bytes.max", true, true],
	["Lights", "composition.lights", false, false],
	["Shadow-casting lights", "composition.shadow_casting_lights", false, false],
	["Particle emitters", "composition.particle_emitters", false, false],
	["Particles: sum of the emitter amounts", "composition.particle_count", false, false],
	["Nodes in the scene tree: highest snapshot", "nodes.count.max", false, true],
	["Collision shapes", "colliders.collision_shapes", false, false],
	["Physics bodies", "colliders.physics_bodies", false, false],
]
## [title, path, pattern, factor] of the metric list of 09 for `baseline`.
const BASELINE_METRICS: Array = [
	["Frame time: mean, ms", "frame_time_ms.mean", "%.4f", 1.0],
	["Frame time: median, ms", "frame_time_ms.median", "%.3f", 1.0],
	["Frame time: 95th percentile, ms", "frame_time_ms.p95", "%.3f", 1.0],
	["Frame time: 99th percentile, ms", "frame_time_ms.p99", "%.3f", 1.0],
	["Frame time: maximum, ms", "frame_time_ms.max", "%.3f", 1.0],
	["Mean FPS", "frame_time_ms.mean_fps", "%.2f", 1.0],
	["1 % low FPS: 1000 / mean of the slowest 1 % of the frame times", "frame_time_ms.one_percent_low_fps",
		"%.2f", 1.0],
	["Frames in the slowest 1 %", "frame_time_ms.one_percent_low_samples", "%.0f", 1.0],
	["Hitches over 33 ms, frames", "frame_time_ms.hitches_over_33_ms", "%.0f", 1.0],
	["Hitches over 50 ms, frames", "frame_time_ms.hitches_over_50_ms", "%.0f", 1.0],
	["CPU, main thread: process time monitor, highest snapshot, ms", "process_time_monitor_ms.max",
		"%.3f", 1.0],
	["CPU, rendering: render CPU time of the root viewport, mean of a run, ms", "render_cpu_ms.mean",
		"%.4f", 1.0],
	["CPU, rendering: 95th percentile of a run, ms", "render_cpu_ms.p95", "%.3f", 1.0],
	["GPU: render GPU time of the root viewport, mean of a run, ms", "render_gpu_ms.mean", "%.4f", 1.0],
	["GPU: 95th percentile of a run, ms", "render_gpu_ms.p95", "%.3f", 1.0],
	["Physics time monitor: highest snapshot, ms", "physics.time_ms.max", "%.3f", 1.0],
	["Simulation ticks per second", "simulation.ticks_per_second", "%.0f", 1.0],
	["Draw calls in a frame: mean of a run", "render_counts.draw_calls.mean", "%.0f", 1.0],
	["Draw calls in a frame: highest snapshot", "render_counts.draw_calls.max", "%.0f", 1.0],
	["Visible primitives (engine monitor): mean of a run", "render_counts.primitives.mean", "%.0f", 1.0],
	["Visible primitives: highest snapshot", "render_counts.primitives.max", "%.0f", 1.0],
	["Objects in a frame: mean of a run", "render_counts.objects.mean", "%.0f", 1.0],
	["Nodes in the scene tree: highest snapshot", "nodes.count.max", "%.0f", 1.0],
	["Engine objects: highest snapshot", "nodes.objects.max", "%.0f", 1.0],
	["Collision shapes", "colliders.collision_shapes", "%.0f", 1.0],
	["Physics bodies", "colliders.physics_bodies", "%.0f", 1.0],
	["Active colliders: active physics objects, highest snapshot", "colliders.active_objects_max", "%.0f",
		1.0],
	["Collision pairs: highest snapshot", "colliders.collision_pairs_max", "%.0f", 1.0],
	["RAM: static memory of the engine allocator, highest snapshot, MiB", "memory.static_bytes.max",
		"%.1f", MIB],
	["VRAM: video memory as the engine reports it, highest snapshot, MiB", "memory.video_bytes.max",
		"%.1f", MIB],
	["Texture memory, MiB", "memory.texture_bytes.max", "%.1f", MIB],
	["Buffer memory, MiB", "memory.buffer_bytes.max", "%.1f", MIB],
	["Pipeline compilations inside the measured interval", "pipeline_compilations.during_measurement.total",
		"%.0f", 1.0],
	["Frames measured", "frame_time_ms.samples", "%.0f", 1.0],
]

var _log: PackedStringArray = PackedStringArray()
var _configs: Array[Dictionary] = []
var _cold: Dictionary = {}
var _warm: Dictionary = {}
var _all: Array[Dictionary] = []
var _names: Dictionary = {}
var _problems: PackedStringArray = PackedStringArray()
var _invalid: PackedStringArray = PackedStringArray()
var _timeline: Array[Dictionary] = []
var _files: int = 0
var _log_results: int = 0
var _log_commands: int = 0
var _text_differences: Dictionary = {}
var _diagnosis_printed: bool = false
var _machine: String = ""
var _machine_same: int = 0
var _entry1: Dictionary = {}
var _replay: Dictionary = {}
var _phase00: Dictionary = {}
var _cost: float = NAN
var _bound: float = NAN
var _share: float = A041_SHARE_MS
var _unreserved: float = A041_SHARE_MS
var _recommended: String = ""
var _end_1: Dictionary = {}
var _end_2: Dictionary = {}
var _budget_density: float = -1.0
var _v1: Dictionary = {}


func _initialize() -> void:
	for line: String in FileAccess.get_file_as_string(EV + "/COMMANDS.md").split("\n"):
		_log.append(line.strip_edges(false, true))
	_build_configs()
	for config: Dictionary in _configs:
		_warm[config["id"]] = []
		for kind: String in KINDS:
			_files += 1
			_read_run(config, kind)
		if not _cold.has(config["id"]) or (_warm[config["id"]] as Array).size() < 3:
			_problems.append("%s: fewer than one cold and three valid warm runs" % config["id"])
	_read_entry1()
	_read_replay()
	var phase00: Dictionary = BenchCompare.load_budget(PHASE00_BUDGET)
	if phase00.has("load_error"):
		_problems.append("Phase 00 budget file: %s" % phase00["load_error"])
	else:
		for entry: Variant in phase00["limits"]:
			_phase00[str((entry as Dictionary)["metric"])] = float((entry as Dictionary)["max"])
	var min_gap: float = _check_timeline()
	if _problems.is_empty():
		_decide()
	var tables: PackedStringArray = _tables() if _problems.is_empty() else PackedStringArray()
	if not tables.is_empty():
		var out: FileAccess = FileAccess.open(EV + "/tables.md", FileAccess.WRITE)
		out.store_string("\n".join(tables) + "\n")
		out.close()
		_check_budget_file()
		_check_document(tables)
	for problem: String in _problems:
		print("PROBLEM %s" % problem)
	for reason: String in _invalid:
		print("NOT_COUNTED %s" % reason)
	var only_numbers: PackedStringArray = PackedStringArray()
	for key: String in _text_differences:
		only_numbers.append("%s:%d" % [key, _text_differences[key]])
	print("HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY %s" % (
			"none" if only_numbers.is_empty() else ",".join(only_numbers)))
	if not _timeline.is_empty():
		print("RUN_WINDOW first_scene_ready_utc=%s last_scene_ready_utc=%s" % [
				_timeline[0]["started"], _timeline[_timeline.size() - 1]["started"]])
	print("RUN_INTEGRITY files=%d problems=%d not_counted=%d log_result_lines=%d/%d" % [
			_files, _problems.size(), _invalid.size(), _log_results, _files]
			+ " log_commands=%d/%d same_machine_record=%d/%d min_gap_between_runs_s=%.3f" % [
			_log_commands, _files, _machine_same, _files, min_gap])
	print("CHECK_RUNS_OK" if _problems.is_empty() else "CHECK_RUNS_FAILED")
	quit(0 if _problems.is_empty() else 1)


func _build_configs() -> void:
	_add_config("baseline", "", ALL_LAYERS, true, true, "high", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"])
	for step: Array in LAYER_STEPS:
		var extra: String = "--layers=%s" % step[1]
		if not step[2]:
			extra += " --simulation=off"
		if not step[3]:
			extra += " --hud=off"
		_add_config(step[0], extra, step[1], step[2], step[3], "high", "1920x1080", 1.0, 1.0, step[4])
	_add_config("quality_medium", "", ALL_LAYERS, true, true, "medium", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"])
	_add_config("quality_low", "", ALL_LAYERS, true, true, "low", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"])
	_add_config("res_720p", "", ALL_LAYERS, true, true, "high", "1280x720", 1.0, 1.0,
			DENSITY_HASHES["1"])
	for scale: float in [1.0, 2.0]:
		var points: PackedFloat64Array = SWEEP_1 if scale == 1.0 else SWEEP_2
		for density: float in points:
			if density == 1.0 and scale == 1.0:
				continue
			var extra: String = "" if density == 1.0 else "--density=%s" % _density_arg(density)
			if scale == 2.0:
				extra = ("%s --render-scale=2.0" % extra).strip_edges()
			_add_config(_sweep_id(density, scale), extra, ALL_LAYERS, true, true, "high", "1920x1080",
					density, scale, DENSITY_HASHES[_density_text(density)])
	_add_config("races", "", ALL_LAYERS, true, true, "high", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"], 0.0, 330.0)
	_add_config("races_debug", "", ALL_LAYERS, true, true, "high", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"], 0.0, 330.0, true)


func _add_config(id: String, extra: String, layers: String, sim: bool, hud: bool, quality: String,
		res: String, density: float, scale: float, hash_prefix: String, warmup: float = 5.0,
		duration: float = 20.0, debug: bool = false) -> void:
	_configs.append({
		"id": id, "extra": extra, "layers": layers, "sim": sim, "hud": hud, "quality": quality,
		"res": res, "density": density, "scale": scale, "hash": hash_prefix, "warmup": warmup,
		"duration": duration, "debug": debug,
	})


static func _density_text(density: float) -> String:
	return "0p5" if density == 0.5 else "%d" % roundi(density)


static func _density_arg(density: float) -> String:
	return "0.5" if density == 0.5 else "%d" % roundi(density)


static func _density_label(density: float) -> String:
	return "0.5" if density == 0.5 else "%d" % roundi(density)


static func _sweep_id(density: float, scale: float) -> String:
	if density == 1.0:
		return "baseline" if scale == 1.0 else "density_1_scale2"
	return "density_%s_scale%d" % [_density_text(density), roundi(scale)]


func _args(config: Dictionary, kind: String, name: String) -> String:
	var parts: PackedStringArray = ["--preset=stress_representative"]
	if not str(config["extra"]).is_empty():
		parts.append(str(config["extra"]))
	parts.append("--quality=%s --seed=20261222 --warmup=%d --duration=%d --run-kind=%s --label=%s" % [
			config["quality"], roundi(config["warmup"]), roundi(config["duration"]), kind.left(4), name])
	return " ".join(parts)


static func _capture(config: Dictionary, kind: String) -> String:
	return " --capture=results/baseline.png" if config["id"] == "baseline" and kind == "warm3" else ""


func _command(config: Dictionary, kind: String, name: String) -> String:
	var engine: String = "%s --resolution %s --disable-vsync" % [
			DEBUG_BUILD if config["debug"] else RELEASE_BUILD, config["res"]]
	if kind == "cold1":
		engine += " --clear-shader-cache"
	return "$ %s -- --run=benchmark %s --out=results/%s.json%s" % [engine, _args(config, kind, name),
			name, _capture(config, kind)]


static func _size_text(value: Variant) -> String:
	if not (value is Array) or (value as Array).size() != 2:
		return "-"
	return "%dx%d" % [int((value as Array)[0]), int((value as Array)[1])]


func _read_run(config: Dictionary, kind: String) -> void:
	var name: String = "%s_%s" % [config["id"], kind]
	var folder: String = "bench_debug" if config["debug"] else "bench"
	var result: Dictionary = BenchResult.load_file("%s/%s/%s.json" % [EV, folder, name])
	if result.has("load_error"):
		_problems.append("%s: %s" % [name, result["load_error"]])
		return
	_names[result] = name
	var reasons: PackedStringArray = _reasons(config, kind, name, result)
	if reasons.is_empty():
		if kind == "cold1":
			_cold[config["id"]] = result
		else:
			(_warm[config["id"]] as Array).append(result)
	else:
		_invalid.append("%s: %s" % [name, "; ".join(reasons)])
	_all.append(result)
	var machine: PackedStringArray = PackedStringArray()
	for path: String in MACHINE:
		machine.append(BenchResult.text(result, path))
	var record: String = "|".join(machine)
	if _machine.is_empty():
		_machine = record
	if record == _machine:
		_machine_same += 1
	else:
		_problems.append("%s: its machine record differs from the first file" % name)
	var ready: int = Time.get_unix_time_from_datetime_string(
			BenchResult.text(result, "run.started_utc"))
	_timeline.append({
		"name": name, "ready": ready, "started": BenchResult.text(result, "run.started_utc"),
		"start": float(ready) - BenchResult.number(result, "startup.time_to_scene_ready_ms") / 1000.0,
		"end": float(ready) + BenchResult.number(result, "startup.first_frame_ms") / 1000.0
				+ BenchResult.number(result, "run.warmup_seconds")
				+ BenchResult.number(result, "measured.seconds"),
	})
	_check_logged_headline(name, result)
	if _log.count(_command(config, kind, name)) == 1:
		_log_commands += 1
	else:
		_problems.append("%s: its command is not exactly once in COMMANDS.md" % name)


func _reasons(config: Dictionary, kind: String, name: String, result: Dictionary) -> PackedStringArray:
	var reasons: PackedStringArray = PackedStringArray()
	var debug: bool = config["debug"]
	var expected: Dictionary = {
		"context.rendering_method": "forward_plus", "context.rendering_driver": "d3d12",
		"context.vsync_mode": "disabled", "context.window_mode": "windowed",
		"context.quality.name": config["quality"], "context.preset": "stress_representative",
		"context.run_kind": kind.left(4), "context.label": name, "context.engine_version": ENGINE,
		"context.engine_build_type": "debug" if debug else "release",
		"context.is_debug_build": "true" if debug else "false", "context.is_editor_build": "false",
		"context.simulation": "on" if config["sim"] else "off",
		"context.hud": "on" if config["hud"] else "off",
	}
	for path: String in expected:
		if BenchResult.text(result, path) != str(expected[path]):
			reasons.append("%s is %s" % [path, BenchResult.text(result, path)])
	var numbers: Dictionary = {
		"context.max_fps": 0.0, "context.seed": 20261222.0, "context.density": config["density"],
		"context.render_scale.applied": config["scale"], "run.warmup_seconds": config["warmup"],
		"run.duration_seconds": config["duration"], "context.physics_ticks_per_second": 60.0,
		"simulation.ticks_per_second": 60.0,
	}
	for path: String in numbers:
		if not is_equal_approx(BenchResult.number(result, path), float(numbers[path])):
			reasons.append("%s is %s" % [path, BenchResult.number(result, path)])
	var layers: Variant = BenchResult.lookup(result, "context.layers")
	var layer_text: String = ",".join(PackedStringArray(layers as Array)) if layers is Array else ""
	if layer_text != str(config["layers"]):
		reasons.append("layers are %s" % layer_text)
	for path: String in ["context.root_viewport_size", "context.window_size"]:
		if _size_text(BenchResult.lookup(result, path)) != str(config["res"]):
			reasons.append("%s is %s" % [path, _size_text(BenchResult.lookup(result, path))])
	if not BenchResult.is_valid_measurement(result):
		reasons.append("not a valid rendering measurement")
	if not BenchResult.text(result, "composition.hash").begins_with(str(config["hash"])):
		reasons.append("composition hash is %s" % BenchResult.text(result, "composition.hash").left(12))
	if BenchResult.lookup(result, "context.window_focus.at_measure_start") != true \
			or BenchResult.lookup(result, "context.window_focus.at_measure_end") != true \
			or BenchResult.number(result, "context.window_focus.unfocused_snapshots") != 0.0:
		reasons.append("the window did not keep the focus")
	var user_args: PackedStringArray = PackedStringArray()
	var recorded: Variant = BenchResult.lookup(result, "context.user_args")
	if recorded is Array:
		for argument: Variant in recorded:
			user_args.append(str(argument))
	var expected_args: String = "%s --out=<outside-res>/%s.json%s" % [_args(config, kind, name), name,
			_capture(config, kind).replace("results/", "<outside-res>/")]
	if " ".join(user_args) != expected_args:
		reasons.append("user arguments are %s" % " ".join(user_args))
	if not _capture(config, kind).is_empty() and BenchResult.lookup(result, "run.capture.saved") != true:
		reasons.append("its capture was not saved")
	return reasons


## The log must quote the `BENCH_RESULT` line of a run exactly once; it is regenerated from the
## stored result and compared field by field, as text and, where the texts differ, as numbers.
func _check_logged_headline(name: String, result: Dictionary) -> void:
	var regenerated: String = BenchResult.headline(result)
	var logged: PackedStringArray = PackedStringArray()
	for line: String in _log:
		if line.begins_with("BENCH_RESULT ") and line.contains(" label=%s " % name):
			logged.append(line)
	if logged.size() != 1:
		_problems.append("%s: %d BENCH_RESULT lines in COMMANDS.md, expected 1" % [name, logged.size()])
		return
	if not _diagnosis_printed and logged[0] != regenerated:
		_diagnosis_printed = true
		print("HEADLINE_DIAGNOSIS logged      %s" % logged[0])
		print("HEADLINE_DIAGNOSIS regenerated %s" % regenerated)
	var logged_fields: PackedStringArray = logged[0].split(" ")
	var new_fields: PackedStringArray = regenerated.split(" ")
	if logged_fields.size() != new_fields.size():
		_problems.append("%s: logged line has %d fields, the result gives %d" % [
				name, logged_fields.size(), new_fields.size()])
		return
	for index: int in logged_fields.size():
		if logged_fields[index] == new_fields[index]:
			continue
		var key: String = logged_fields[index].get_slice("=", 0)
		var logged_value: String = logged_fields[index].trim_prefix(key + "=")
		var new_value: String = new_fields[index].trim_prefix(key + "=")
		if new_fields[index].get_slice("=", 0) == key and logged_value.is_valid_float() \
				and new_value.is_valid_float() and float(logged_value) == float(new_value):
			_text_differences[key] = int(_text_differences.get(key, 0)) + 1
			continue
		_problems.append("%s: field %s is logged as %s, the result gives %s" % [
				name, key, logged_value, new_value])
		return
	_log_results += 1


## The smallest gap in seconds between the end of a run and the engine start of the next one.
## Start times have a resolution of one second, so only a gap below -1 s counts as an overlap.
func _check_timeline() -> float:
	_timeline.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["ready"]) < int(b["ready"]))
	var min_gap: float = INF
	for index: int in range(1, _timeline.size()):
		var gap: float = float(_timeline[index]["start"]) - float(_timeline[index - 1]["end"])
		min_gap = minf(min_gap, gap)
		if gap < -1.0:
			_problems.append("%s overlaps %s by %.1f s" % [
					_timeline[index]["name"], _timeline[index - 1]["name"], -gap])
	return min_gap


func _read_entry1() -> void:
	for pair: Array in ENTRY1_PAIRS:
		var runs: Array = []
		for number: int in [1, 2, 3]:
			var name: String = "%s_warm%d" % [pair[1], number]
			var result: Dictionary = BenchResult.load_file("%s/bench_exported/%s.json" % [EV1, name])
			if result.has("load_error") or not BenchResult.is_valid_measurement(result) \
					or BenchResult.text(result, "context.engine_build_type") != "release" \
					or BenchResult.text(result, "context.run_kind") != "warm":
				_problems.append("entry 1 %s: not a valid warm run of the exported release build" % name)
				continue
			runs.append(result)
		_entry1[pair[1]] = runs


func _read_replay() -> void:
	var data: Dictionary = BenchResult.load_file(REPLAY)
	if data.has("load_error"):
		_problems.append("replay: %s" % data["load_error"])
		return
	for run: Variant in data.get("runs", []):
		var races: Dictionary = {}
		for race: Variant in (run as Dictionary).get("races", []):
			races[int((race as Dictionary)["race"])] = race
		_replay[str((run as Dictionary)["run"])] = races


func _values(runs: Array, path: String, factor: float = 1.0) -> PackedFloat64Array:
	var values: PackedFloat64Array = PackedFloat64Array()
	for run: Dictionary in runs:
		values.append(BenchResult.number(run, path) * factor)
	return values


func _med(id: String, path: String, factor: float = 1.0) -> float:
	return BenchStats.median_of(_values(_warm[id], path, factor))


static func _low(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[0]


static func _high(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[sorted.size() - 1]


static func _spread(values: PackedFloat64Array, pattern: String) -> String:
	if values.is_empty():
		return "no run"
	return "%s (%s–%s)" % [pattern % BenchStats.median_of(values), pattern % _low(values),
			pattern % _high(values)]


func _cell(id: String, path: String, pattern: String, factor: float = 1.0) -> String:
	return _spread(_values(_warm[id], path, factor), pattern)


static func _row(cells: PackedStringArray) -> String:
	return "| %s |" % " | ".join(cells)


static func _rule(columns: int) -> String:
	return "|" + "---|".repeat(columns)


static func _grouped(value: float) -> String:
	var digits: String = "%d" % absi(roundi(value))
	var out: String = ""
	while digits.length() > 3:
		out = "," + digits.right(3) + out
		digits = digits.left(digits.length() - 3)
	return ("-" if roundi(value) < 0 else "") + digits + out


static func _signed(value: float, pattern: String) -> String:
	return ("+" if value >= 0.0 else "") + pattern % value


static func _bytes(value: float) -> String:
	return "%s (%.1f MiB)" % [_grouped(value), value * MIB]


func _against(p99: float) -> String:
	if p99 <= _unreserved:
		return "inside (%.3f ms to spare)" % (_unreserved - p99)
	return "**exceeds by %.3f ms**" % (p99 - _unreserved)


func _header(lines: PackedStringArray, title: String, titles: PackedStringArray) -> void:
	lines.append_array(PackedStringArray(["", "## %s" % title, ""]))
	lines.append(_row(titles))
	lines.append(_rule(titles.size()))


func _decide() -> void:
	_cost = _med("baseline", "frame_time_ms.p99") - _med("layers_5_train", "frame_time_ms.p99")
	_bound = _high(_values(_warm["baseline"], "frame_time_ms.p99")) - _low(
			_values(_warm["layers_5_train"], "frame_time_ms.p99"))
	if _cost > A041_SHARE_MS:
		_share = ceilf(_cost * 1000.0) / 1000.0
		_unreserved = FRAME_MS - _share
	for profile: Array in [["high", "baseline"], ["medium", "quality_medium"], ["low", "quality_low"]]:
		if _recommended.is_empty() and _med(profile[1], "frame_time_ms.p99") <= _unreserved:
			_recommended = profile[0]
	if _recommended != "high":
		_problems.append("R5: the recommended profile is %s; the sweep ran on high" % _recommended)
	_end_1 = _sweep_end(1.0, SWEEP_1)
	_end_2 = _sweep_end(2.0, SWEEP_2)
	if float(_end_1["last_inside"]) > 0.0 and float(_end_2["last_inside"]) > 0.0:
		_budget_density = minf(float(_end_1["last_inside"]), float(_end_2["last_inside"]))
	if _budget_density < 1.0:
		_problems.append("R9: the budget density is %s, below 1" % _budget_density)
	for row: Array in BUDGET_ROWS:
		_v1[row[1]] = _budget_value(row[1], row[2])
	print("DECISION R6 cost_ms=%.3f bound_ms=%.3f reserved_share_ms=%.3f unreserved_ms=%.3f outcome=%s" % [
			_cost, _bound, _share, _unreserved,
			"confirmed" if _cost <= A041_SHARE_MS else "raised"])
	print("DECISION R5 recommended=%s" % _recommended)
	print("DECISION R7 scale1_last_inside=%s scale1_first_exceeding=%s scale2_last_inside=%s" % [
			_density_label(_end_1["last_inside"]), _density_label(_end_1["first_exceeding"]),
			_density_label(_end_2["last_inside"])]
			+ " scale2_first_exceeding=%s budget_density=%s" % [
			_density_label(_end_2["first_exceeding"]), _density_label(_budget_density)])
	for row: Array in BUDGET_ROWS:
		print("BUDGET_V1 %s=%s" % [row[1], BenchResult.number_text(_v1[row[1]])])


## R7 at one render scale: the points must stop at the first one that exceeds, or at density 64.
func _sweep_end(scale: float, points: PackedFloat64Array) -> Dictionary:
	var last_inside: float = -1.0
	var exceeding: float = -1.0
	for index: int in points.size():
		var p99: float = _med(_sweep_id(points[index], scale), "frame_time_ms.p99")
		if p99 <= _unreserved and exceeding < 0.0:
			last_inside = points[index]
		elif exceeding < 0.0:
			exceeding = points[index]
			if index != points.size() - 1:
				_problems.append("R7: the sweep at render scale %.1f went on after density %s" % [
						scale, _density_label(exceeding)])
	if exceeding < 0.0 and points[points.size() - 1] != 64.0:
		_problems.append("R7: the sweep at render scale %.1f stopped early" % scale)
	return {"last_inside": last_inside, "first_exceeding": exceeding}


## R8: the largest value of a quantity that any warm run at the budget density recorded (memory
## values from render scale 1.0 only).
func _budget_value(path: String, memory: bool) -> float:
	var runs: Array = (_warm[_sweep_id(_budget_density, 1.0)] as Array).duplicate()
	if not memory:
		runs.append_array(_warm[_sweep_id(_budget_density, 2.0)])
	return _high(_values(runs, path))


func _largest(id: String, path: String) -> float:
	return _high(_values(_warm[id], path))


func _tables() -> PackedStringArray:
	var lines: PackedStringArray = [
		"# Tables of task 01-performance-baseline",
		"",
		"Written by `check_runs.gd` from the 100 result files of `bench/` (exported release build",
		"`builds/perf_baseline/perf_baseline.exe`) and the 4 of `bench_debug/` (exported debug build",
		"`builds/perf_baseline_debug/perf_baseline_debug.exe`, the labelled memory source), the five result",
		"sets of entry 1 in `../00-performance-baseline/bench_exported/` and `memory_replay/`. Do not edit by",
		"hand. Each warm cell is `median (min–max)` of the warm runs of one configuration (nearest rank, so a",
		"measured value); cold runs stand in tables of their own; no number of the editor binary is here.",
		"MiB = bytes / 1048576. The unreserved share in force is %.3f ms (rules R3 and R6)." % _unreserved,
	]
	_hardware_table(lines)
	_baseline_table(lines)
	_decision_table(lines)
	_layer_tables(lines)
	_quality_table(lines)
	_resolution_table(lines)
	_sweep_tables(lines)
	_cold_table(lines)
	_budget_tables(lines)
	_race_tables(lines, "races", "exported release build")
	_debug_tables(lines)
	_hitch_table(lines)
	_hazard_table(lines)
	_entry1_table(lines)
	return lines


func _hardware_table(lines: PackedStringArray) -> void:
	var first: Dictionary = (_warm["baseline"] as Array)[0]
	var release_files: int = 0
	var debug_files: int = 0
	var small: int = 0
	for result: Dictionary in _all:
		if BenchResult.text(result, "context.engine_build_type") == "release":
			release_files += 1
		elif BenchResult.text(result, "context.engine_build_type") == "debug":
			debug_files += 1
		if _size_text(BenchResult.lookup(result, "context.root_viewport_size")) == "1280x720":
			small += 1
	var screen: Variant = BenchResult.lookup(first, "context.screen_size")
	_header(lines, "Hardware and configuration (the same record in all %d result files)" % _all.size(),
			PackedStringArray(["Item", "Recorded value", "Path in the result file"]))
	var ram: float = BenchResult.number(first, "context.ram_bytes")
	for cells: Array in [
		["CPU", "%s, %d logical cores" % [BenchResult.text(first, "context.cpu_name"),
				roundi(BenchResult.number(first, "context.cpu_logical_cores"))],
				"`context.cpu_name`, `context.cpu_logical_cores`"],
		["RAM", "%s bytes (%.1f GiB)" % [_grouped(ram), ram / 1073741824.0], "`context.ram_bytes`"],
		["OS and build", "%s %s" % [BenchResult.text(first, "context.os_name"),
				BenchResult.text(first, "context.os_version")], "`context.os_name`, `context.os_version`"],
		["GPU", BenchResult.text(first, "context.gpu_name"), "`context.gpu_name`"],
		["GPU driver", "%s %s" % [BenchResult.text(first, "context.gpu_driver_name"),
				BenchResult.text(first, "context.gpu_driver_version")],
				"`context.gpu_driver_name`, `context.gpu_driver_version`"],
		["Display", "%s at %s Hz" % [_size_text(screen), BenchResult.text(first, "context.screen_refresh_hz")],
				"`context.screen_size`, `context.screen_refresh_hz`"],
		["Godot version and build type, exported release build (%d files)" % release_files,
				"%s; build type `release`; `OS.is_debug_build()` false; editor build false" % ENGINE,
				"`context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build`"],
		["Godot version and build type, exported debug build (%d files)" % debug_files,
				"%s; build type `debug`; `OS.is_debug_build()` true; editor build false" % ENGINE,
				"the same four paths"],
		["Renderer and driver", "%s on %s, API %s" % [BenchResult.text(first, "context.rendering_method"),
				BenchResult.text(first, "context.rendering_driver"),
				BenchResult.text(first, "context.gpu_api_version")],
				"`context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version`"],
		["Resolution", "root viewport and window 1920x1080, windowed; 1280x720 in the %d `res_720p` runs" % small,
				"`context.root_viewport_size`, `context.window_size`, `context.window_mode`"],
		["VSync and frame cap", "VSync disabled; `Engine.max_fps` 0 (no cap)",
				"`context.vsync_mode`, `context.max_fps`"],
		["Ticks per second", "60: engine physics and the race simulation (TD-041)",
				"`context.physics_ticks_per_second`, `simulation.ticks_per_second`"],
		["Seed, warm-up, measured interval", "20261222; 5 s and 20 s; 0 s and 330 s in the 8 race runs",
				"`context.seed`, `run.warmup_seconds`, `run.duration_seconds`"],
	]:
		lines.append(_row(PackedStringArray(cells)))


func _baseline_table(lines: PackedStringArray) -> void:
	var count: int = (_warm["baseline"] as Array).size()
	_header(lines, "The metric list of 09: `baseline`, warm runs, exported release build",
			PackedStringArray(["Metric", "Path in the result", "Median (min–max) of %d warm runs" % count]))
	for metric: Array in BASELINE_METRICS:
		var cell: String = _cell("baseline", metric[1], metric[2], metric[3])
		if metric[1] == "memory.static_bytes.max":
			cell += "; a release build reports 0 (KI-027): the memory source is the debug build"
		lines.append(_row(PackedStringArray([metric[0], "`%s`" % metric[1], cell])))
	var first: Dictionary = (_warm["baseline"] as Array)[0]
	lines.append(_row(PackedStringArray(["Network rates", "`network.status`",
			"recorded as \"%s\": no networking exists before Phase 05" % BenchResult.text(first,
			"network.status")])))


func _decision_table(lines: PackedStringArray) -> void:
	_header(lines, "The rules of the log applied (COMMANDS.md section 2), exported release build",
			PackedStringArray(["Rule", "What it judges", "Measured", "Outcome"]))
	var profiles: String = "`high` %.3f ms, `medium` %.3f ms, `low` %.3f ms" % [
			_med("baseline", "frame_time_ms.p99"), _med("quality_medium", "frame_time_ms.p99"),
			_med("quality_low", "frame_time_ms.p99")]
	lines.append(_row(PackedStringArray(["R5", "The highest profile whose median warm p99 is at most the unreserved share",
			profiles, "recommended profile `%s`; the sweep runs on it" % _recommended])))
	var outcome: String = (
			"at most %.3f ms: the reserved share of one half is confirmed (A-053); the unreserved share in force stays %.3f ms; %.3f ms of the share stay an unverified reserve"
			% [A041_SHARE_MS, _unreserved, _share - _cost])
	if _cost > A041_SHARE_MS:
		outcome = "above %.3f ms: the reserved share is raised to %.3f ms (A-053)" % [A041_SHARE_MS, _share]
	lines.append(_row(PackedStringArray(["R6", "The cost of the four reserved items: median warm p99 of `baseline` minus `layers_5_train`",
			"%.3f ms (bound from the spreads %.3f ms)" % [_cost, _bound], outcome])))
	for scale: float in [1.0, 2.0]:
		var end: Dictionary = _end_1 if scale == 1.0 else _end_2
		var points: PackedFloat64Array = SWEEP_1 if scale == 1.0 else SWEEP_2
		var last: float = points[points.size() - 1]
		var measured: String = "density %s: %.3f ms" % [_density_label(last),
				_med(_sweep_id(last, scale), "frame_time_ms.p99")]
		var result_text: String = "capacity not reached at render scale %.1f" % scale
		if float(end["first_exceeding"]) > 0.0:
			var inside: float = end["last_inside"]
			measured = "density %s: %.3f ms inside; density %s: %.3f ms" % [_density_label(inside),
					_med(_sweep_id(inside, scale), "frame_time_ms.p99"),
					_density_label(end["first_exceeding"]),
					_med(_sweep_id(end["first_exceeding"], scale), "frame_time_ms.p99")]
			result_text = "the sweep at render scale %.1f ends at density %s, the first point that exceeds" % [
					scale, _density_label(end["first_exceeding"])]
		lines.append(_row(PackedStringArray(["R7, render scale %.1f" % scale,
				"Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share (or density 64)",
				measured, result_text])))
	lines.append(_row(PackedStringArray(["R7, budget density", "The highest density at which it and every lower point stay inside at both render scales",
			"render scale 1.0 up to %s, render scale 2.0 up to %s" % [_density_label(_end_1["last_inside"]),
			_density_label(_end_2["last_inside"])], "**budget density %s**" % _density_label(_budget_density)])))
	lines.append(_row(PackedStringArray(["R9 (1)", "`baseline` stays inside the unreserved share",
			"%.3f ms" % _med("baseline", "frame_time_ms.p99"),
			"inside" if _med("baseline", "frame_time_ms.p99") <= _unreserved else "**breach**"])))
	lines.append(_row(PackedStringArray(["R9 (2)", "The budget density is at least 1",
			_density_label(_budget_density), "yes" if _budget_density >= 1.0 else "**breach**"])))
	var mean: float = _med("baseline", "frame_time_ms.mean")
	var low: float = _med("baseline", "frame_time_ms.one_percent_low_fps")
	lines.append(_row(PackedStringArray(["R9 (3)",
			"`baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians",
			"mean %.4f ms, 1 %% low %.2f FPS" % [mean, low],
			("inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target"
			if mean <= FRAME_MS and low >= 90.0 else "**breach**")])))
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	var check_text: String = "not checked: the budget file does not exist yet"
	var check_outcome: String = "open"
	if not budget.has("load_error"):
		var inside: int = 0
		for run: Dictionary in _warm["baseline"]:
			if int(BenchCompare.check_budget(run, budget)["breaches"]) == 0:
				inside += 1
		check_text = "%d of %d warm `baseline` runs inside all %d limits" % [inside,
				(_warm["baseline"] as Array).size(), (budget["limits"] as Array).size()]
		check_outcome = "no breach" if inside == (_warm["baseline"] as Array).size() else "**breach**"
	lines.append(_row(PackedStringArray(["R9 (4)", "Representative results against `budget_phase01_stress_corridor.json`",
			check_text, check_outcome])))
	var nodes: float = 0.0
	var objects: float = 0.0
	for run: Dictionary in _race_runs("races"):
		for key: String in ["node_count_max", "node_count_last"]:
			nodes = maxf(nodes, absf(BenchResult.number(run, "races.growth_first_to_last_complete." + key)))
		for key: String in ["object_count_max", "object_count_last"]:
			objects = maxf(objects, absf(BenchResult.number(run, "races.growth_first_to_last_complete." + key)))
	lines.append(_row(PackedStringArray(["R10, release", "Node and object growth from the first to the last complete race, largest of the four runs",
			"nodes %d, objects %d" % [roundi(nodes), roundi(objects)],
			"inside %d nodes" % roundi(NODE_TOLERANCE) if nodes <= NODE_TOLERANCE else "**beyond the tolerance**"])))
	var growth: PackedFloat64Array = PackedFloat64Array()
	var unexplained: PackedFloat64Array = PackedFloat64Array()
	var replayed: PackedFloat64Array = PackedFloat64Array()
	for run: Dictionary in _race_runs("races_debug"):
		growth.append(BenchResult.number(run, "races.growth_first_to_last_complete.static_memory_bytes_last"))
		var last: int = int(BenchResult.number(run, "races.last_complete"))
		var replay: Dictionary = (_replay.get(_names[run], {}) as Dictionary).get(last, {})
		replayed.append(float(replay.get("replayed_growth_from_race_1_bytes", NAN)))
		unexplained.append(float(replay.get("unexplained_bytes", NAN)))
	var beyond: bool = _high(growth) > STATIC_TOLERANCE_BYTES
	lines.append(_row(PackedStringArray(["R10, debug build", "Static memory growth from the first to the last complete race (last snapshot), against 4 MiB",
			"%s to %s bytes in the four runs" % [_grouped(_low(growth)), _grouped(_high(growth))],
			("**beyond 4 MiB: recorded as a defect of the instrument (KI-061)**; the recorder's own storage, replayed, grows by %s to %s bytes; %s to %s bytes are left"
			% [_grouped(_low(replayed)), _grouped(_high(replayed)), _grouped(_low(unexplained)),
			_grouped(_high(unexplained))]) if beyond else "inside 4 MiB"])))


func _race_runs(id: String) -> Array:
	var runs: Array = []
	if _cold.has(id):
		runs.append(_cold[id])
	runs.append_array(_warm[id])
	return runs


func _layer_tables(lines: PackedStringArray) -> void:
	var ids: PackedStringArray = PackedStringArray()
	for step: Array in LAYER_STEPS:
		ids.append(step[0])
	ids.append("baseline")
	_header(lines, "Layer by layer, warm runs, exported release build", PackedStringArray([
			"Configuration", "Layers", "Simulation", "HUD", "Nodes built", "Mesh instances",
			"MultiMesh instances", "Particles", "Warm runs", "Frame mean ms", "p99 ms", "1 % low FPS",
			"Render CPU ms", "Render GPU ms", "Draw calls", "Primitives", "Objects in frame"]))
	for id: String in ids:
		var first: Dictionary = (_warm[id] as Array)[0]
		var layers: Variant = BenchResult.lookup(first, "context.layers")
		lines.append(_row(PackedStringArray(["`%s`" % id, "`%s`" % ",".join(PackedStringArray(layers as Array)),
				BenchResult.text(first, "context.simulation"), BenchResult.text(first, "context.hud"),
				"%d" % roundi(BenchResult.number(first, "composition.nodes")),
				"%d" % roundi(BenchResult.number(first, "composition.mesh_instances")),
				"%d" % roundi(BenchResult.number(first, "composition.multimesh_instances")),
				"%d" % roundi(BenchResult.number(first, "composition.particle_count")),
				str((_warm[id] as Array).size()), _cell(id, "frame_time_ms.mean", "%.4f"),
				_cell(id, "frame_time_ms.p99", "%.3f"), _cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
				_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
				_cell(id, "render_counts.draw_calls.mean", "%.0f"),
				_cell(id, "render_counts.primitives.mean", "%.0f"),
				_cell(id, "render_counts.objects.mean", "%.0f")])))
	var columns: Array = [["frame_time_ms.mean", "%.4f"], ["frame_time_ms.p99", "%.3f"],
			["render_cpu_ms.mean", "%.4f"], ["render_gpu_ms.mean", "%.4f"],
			["render_counts.draw_calls.mean", "%.0f"], ["render_counts.primitives.mean", "%.0f"],
			["render_counts.objects.mean", "%.0f"], ["nodes.count.max", "%.0f"]]
	_header(lines, "What each step adds (differences of the medians above), exported release build",
			PackedStringArray(["Step", "Frame mean ms", "p99 ms", "Render CPU ms", "Render GPU ms",
			"Draw calls", "Primitives", "Objects in frame", "Nodes"]))
	var names: PackedStringArray = ["+ `facades`", "+ `crowd`", "+ `skyline`", "+ `train`",
			"+ `racers` (on the kinematic stand-in)", "+ the simulation", "+ the HUD shell",
			"+ `fx` (= `baseline`)"]
	for index: int in range(1, ids.size()):
		var cells: PackedStringArray = [names[index - 1]]
		for column: Array in columns:
			cells.append(_signed(_med(ids[index], column[0]) - _med(ids[index - 1], column[0]), column[1]))
		lines.append(_row(cells))
	var first_base: Dictionary = (_warm["baseline"] as Array)[0]
	var items: Array = [
		["The four placeholder racers (on the kinematic stand-in)", "layers_6_racers", "layers_5_train"],
		["The simulation (the race of four, stepped)", "layers_7_simulation", "layers_6_racers"],
		["The HUD shell", "layers_8_hud", "layers_7_simulation"],
		["The effects (%d emitters, %d particles)" % [
				roundi(BenchResult.number(first_base, "composition.particle_emitters")),
				roundi(BenchResult.number(first_base, "composition.particle_count"))],
				"baseline", "layers_8_hud"],
		["**All four reserved items (R6)**", "baseline", "layers_5_train"],
	]
	_header(lines, "The cost of the reserved items (R6), exported release build", PackedStringArray([
			"Reserved item", "Medians compared", "p99 ms", "Frame mean ms", "Render CPU ms",
			"Render GPU ms"]))
	for item: Array in items:
		var cells: PackedStringArray = [item[0], "`%s` − `%s`" % [item[1], item[2]]]
		for column: Array in [["frame_time_ms.p99", "%.3f"], ["frame_time_ms.mean", "%.4f"],
				["render_cpu_ms.mean", "%.4f"], ["render_gpu_ms.mean", "%.4f"]]:
			cells.append(_signed(_med(item[1], column[0]) - _med(item[2], column[0]), column[1]))
		lines.append(_row(cells))
	lines.append(_row(PackedStringArray(["Bound from the spreads (R6)",
			"largest `baseline` p99 − smallest `layers_5_train` p99", _signed(_bound, "%.3f"), "–", "–",
			"–"])))


func _quality_table(lines: PackedStringArray) -> void:
	_header(lines, "Quality profiles, warm runs, exported release build", PackedStringArray([
			"Profile", "Configuration", "Warm runs", "Frame mean ms", "Median ms", "p95 ms", "p99 ms",
			"Against %.3f ms" % _unreserved, "Max ms", "1 % low FPS", "Hitches over 33 ms",
			"Hitches over 50 ms", "Render CPU ms", "Render GPU ms", "Draw calls", "Primitives",
			"Video memory MiB"]))
	for profile: Array in [["`high`", "baseline"], ["`medium`", "quality_medium"],
			["`low` (the labelled proxy for the lower-spec target, on the reference PC)", "quality_low"]]:
		var id: String = profile[1]
		lines.append(_row(PackedStringArray([profile[0], "`%s`" % id, str((_warm[id] as Array).size()),
				_cell(id, "frame_time_ms.mean", "%.4f"), _cell(id, "frame_time_ms.median", "%.3f"),
				_cell(id, "frame_time_ms.p95", "%.3f"), _cell(id, "frame_time_ms.p99", "%.3f"),
				_against(_med(id, "frame_time_ms.p99")), _cell(id, "frame_time_ms.max", "%.3f"),
				_cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
				_cell(id, "frame_time_ms.hitches_over_33_ms", "%.0f"),
				_cell(id, "frame_time_ms.hitches_over_50_ms", "%.0f"),
				_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
				_cell(id, "render_counts.draw_calls.mean", "%.0f"),
				_cell(id, "render_counts.primitives.mean", "%.0f"),
				_cell(id, "memory.video_bytes.max", "%.1f", MIB)])))


func _resolution_table(lines: PackedStringArray) -> void:
	_header(lines, "1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build",
			PackedStringArray(["Root viewport and render scale", "3D pixels", "Configuration", "Warm runs",
			"Frame mean ms", "Median ms", "p95 ms", "p99 ms", "1 % low FPS", "Render CPU ms",
			"Render GPU ms", "Video memory MiB", "Texture memory MiB"]))
	for item: Array in [["1280x720, render scale 1.0", "res_720p"], ["1920x1080, render scale 1.0", "baseline"],
			["1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware)", "density_1_scale2"]]:
		var id: String = item[1]
		var size: Variant = BenchResult.lookup((_warm[id] as Array)[0], "context.render_3d_size")
		var pixels: int = int((size as Array)[0]) * int((size as Array)[1]) if size is Array else 0
		lines.append(_row(PackedStringArray([item[0], "%s = %s" % [_size_text(size), _grouped(pixels)],
				"`%s`" % id, str((_warm[id] as Array).size()), _cell(id, "frame_time_ms.mean", "%.4f"),
				_cell(id, "frame_time_ms.median", "%.3f"), _cell(id, "frame_time_ms.p95", "%.3f"),
				_cell(id, "frame_time_ms.p99", "%.3f"), _cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
				_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
				_cell(id, "memory.video_bytes.max", "%.1f", MIB),
				_cell(id, "memory.texture_bytes.max", "%.1f", MIB)])))


func _sweep_tables(lines: PackedStringArray) -> void:
	_header(lines, "Density sweep (R7): median warm p99, exported release build", PackedStringArray([
			"Density", "p99 ms at render scale 1.0", "p99 ms at render scale 2.0 (GPU-load proxy)",
			"Inside %.3f ms at both" % _unreserved]))
	for density: float in SWEEP_1:
		var at_1: float = _med(_sweep_id(density, 1.0), "frame_time_ms.p99")
		var cell_2: String = "not run: the sweep at render scale 2.0 ended at density %s" % _density_label(
				_end_2["first_exceeding"])
		var both: String = "not established: not run at render scale 2.0"
		if SWEEP_2.has(density):
			var at_2: float = _med(_sweep_id(density, 2.0), "frame_time_ms.p99")
			cell_2 = _cell(_sweep_id(density, 2.0), "frame_time_ms.p99", "%.3f")
			both = "**yes**" if at_1 <= _unreserved and at_2 <= _unreserved else "no"
		elif at_1 > _unreserved:
			both = "no"
		lines.append(_row(PackedStringArray([_density_label(density),
				_cell(_sweep_id(density, 1.0), "frame_time_ms.p99", "%.3f"), cell_2, both])))
	for scale: float in [1.0, 2.0]:
		_header(lines, "Density sweep at render scale %.1f%s, warm runs, exported release build" % [scale,
				" (GPU-load proxy)" if scale == 2.0 else ""], PackedStringArray(["Density", "Configuration",
				"Warm runs", "p99 ms", "Against %.3f ms" % _unreserved, "Frame mean ms", "1 % low FPS",
				"Render CPU ms", "Render GPU ms", "Draw calls", "Primitives", "Objects in frame", "Nodes",
				"Video memory MiB"]))
		for density: float in (SWEEP_1 if scale == 1.0 else SWEEP_2):
			var id: String = _sweep_id(density, scale)
			lines.append(_row(PackedStringArray([_density_label(density), "`%s`" % id,
					str((_warm[id] as Array).size()), _cell(id, "frame_time_ms.p99", "%.3f"),
					_against(_med(id, "frame_time_ms.p99")), _cell(id, "frame_time_ms.mean", "%.4f"),
					_cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
					_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
					_cell(id, "render_counts.draw_calls.mean", "%.0f"),
					_cell(id, "render_counts.primitives.mean", "%.0f"),
					_cell(id, "render_counts.objects.mean", "%.0f"), _cell(id, "nodes.count.max", "%.0f"),
					_cell(id, "memory.video_bytes.max", "%.1f", MIB)])))


func _cold_table(lines: PackedStringArray) -> void:
	_header(lines, "Cold runs, separately, exported release build (one per configuration, before its warm runs)",
			PackedStringArray(["Configuration", "Scene ready ms: cold / warm median",
			"Composition build ms: cold / warm median", "First frame ms: cold / warm median",
			"Worst warm-up frame ms: cold / warm median",
			"Pipeline compilations before the measured interval: cold / warm median",
			"Compilations inside the measured interval: cold", "Cold frame mean ms", "Cold p99 ms",
			"Cold max ms", "Cold 1 % low FPS", "Cold hitches over 33 ms"]))
	var pairs: Array = [["startup.time_to_scene_ready_ms", "%.0f"], ["startup.composition_build_ms", "%.1f"],
			["startup.first_frame_ms", "%.1f"], ["startup.worst_warmup_frame_ms", "%.1f"],
			["pipeline_compilations.during_warmup.total", "%.0f"]]
	for config: Dictionary in _configs:
		var id: String = config["id"]
		if id.begins_with("races"):
			continue
		var cold: Dictionary = _cold[id]
		var cells: PackedStringArray = ["`%s`" % id]
		for pair: Array in pairs:
			cells.append("%s / %s" % [pair[1] % BenchResult.number(cold, pair[0]),
					pair[1] % _med(id, pair[0])])
		cells.append("%.0f" % BenchResult.number(cold, "pipeline_compilations.during_measurement.total"))
		cells.append("%.4f" % BenchResult.number(cold, "frame_time_ms.mean"))
		cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.p99"))
		cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.max"))
		cells.append("%.2f" % BenchResult.number(cold, "frame_time_ms.one_percent_low_fps"))
		cells.append("%.0f" % BenchResult.number(cold, "frame_time_ms.hitches_over_33_ms"))
		lines.append(_row(cells))


func _budget_tables(lines: PackedStringArray) -> void:
	var at_1: String = _sweep_id(_budget_density, 1.0)
	var at_2: String = _sweep_id(_budget_density, 2.0)
	_header(lines, "The scene budgets (R8): Phase 00 values kept, Phase 01 values at the budget density %s" % (
			_density_label(_budget_density)), PackedStringArray(["Quantity", "Path in the result",
			"Phase 00 budget, section 5.2 (kept)", "Phase 01 value: largest of the warm runs at density %s" % (
			_density_label(_budget_density)), "Outcome", "Representative composition: density 1",
			"Representative as a share of the Phase 01 value", "Changes with `--density` in the Phase 01 sweep"]))
	for row: Array in BUDGET_ROWS:
		var path: String = row[1]
		var v0: float = float(_phase00.get(path, NAN))
		var v1: float = _v1[path]
		var representative: float = _largest("baseline", path)
		var varied: bool = false
		for density: float in SWEEP_1:
			if _largest(_sweep_id(density, 1.0), path) != _largest("baseline", path):
				varied = true
		var outcome: String = "confirmed" if v1 >= v0 else "refined"
		if not row[3]:
			outcome += "; first measured budget"
		lines.append(_row(PackedStringArray([row[0], "`%s`" % path, _bytes(v0) if row[2] else _grouped(v0),
				_bytes(v1) if row[2] else _grouped(v1), outcome,
				_bytes(representative) if row[2] else _grouped(representative),
				"%d %%" % roundi(100.0 * representative / v1) if v1 > 0.0 else "–",
				"yes" if varied else "no"])))
	_header(lines, "Memory by render scale (the budget is the column at render scale 1.0), exported release build",
			PackedStringArray(["Path in the result", "Density %s at render scale 1.0: the budget" % _density_label(
			_budget_density), "Density %s at render scale 2.0: the proxy, not a budget" % _density_label(
			_budget_density), "Density 1 at render scale 1.0", "Density 1 at render scale 2.0"]))
	for path: String in ["memory.video_bytes.max", "memory.texture_bytes.max", "memory.buffer_bytes.max"]:
		lines.append(_row(PackedStringArray(["`%s`" % path, _bytes(_largest(at_1, path)),
				_bytes(_largest(at_2, path)), _bytes(_largest("baseline", path)),
				_bytes(_largest("density_1_scale2", path))])))
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	if budget.has("load_error"):
		return
	var targets: Dictionary = BenchCompare.load_budget(TARGETS_09)
	_header(lines, "Runs against the budget files, exported release build", PackedStringArray([
			"Runs", "Budget file", "Runs checked", "Runs inside every limit", "Limits breached"]))
	for check: Array in [["`baseline` warm runs", "baseline", budget, "`budget_phase01_stress_corridor.json`"],
			["`%s` warm runs" % at_1, at_1, budget, "`budget_phase01_stress_corridor.json`"],
			["`%s` warm runs (render scale 2.0)" % at_2, at_2, budget, "`budget_phase01_stress_corridor.json`"],
			["`baseline` warm runs", "baseline", targets, "`budget_09_reference_targets.json`"]]:
		var inside: int = 0
		var breached: PackedStringArray = PackedStringArray()
		for run: Dictionary in _warm[check[1]]:
			var outcome: Dictionary = BenchCompare.check_budget(run, check[2])
			if int(outcome["breaches"]) == 0:
				inside += 1
			for bound: Dictionary in outcome["rows"]:
				if str(bound["status"]) != "ok" and not breached.has("`%s`" % bound["metric"]):
					breached.append("`%s`" % bound["metric"])
		lines.append(_row(PackedStringArray([check[0], check[3], str((_warm[check[1]] as Array).size()),
				str(inside), "none" if breached.is_empty() else ", ".join(breached)])))


func _race_tables(lines: PackedStringArray, id: String, build: String) -> void:
	for part: Array in [["warm runs", _warm[id]], ["cold run", [_cold[id]]]]:
		var runs: Array = part[1]
		_header(lines, "Race runs, whole run, %s, %s" % [part[0], build], PackedStringArray(["Run", "Frames",
				"Measured s", "Races noted", "Complete races", "Frame mean ms", "p99 ms", "Max ms",
				"Hitches over 33 ms", "Hitches over 50 ms", "Pipeline compilations inside the measured interval",
				"Scene ready ms", "Start-up first frame ms", "Ticks stepped after the interval"]))
		for run: Dictionary in runs:
			lines.append(_row(PackedStringArray(["`%s`" % _names[run],
					"%d" % roundi(BenchResult.number(run, "frame_time_ms.samples")),
					"%.3f" % BenchResult.number(run, "measured.seconds"),
					"%d" % roundi(BenchResult.number(run, "races.noted")),
					"%d" % roundi(BenchResult.number(run, "races.complete")),
					"%.4f" % BenchResult.number(run, "frame_time_ms.mean"),
					"%.3f" % BenchResult.number(run, "frame_time_ms.p99"),
					"%.3f" % BenchResult.number(run, "frame_time_ms.max"),
					"%d" % roundi(BenchResult.number(run, "frame_time_ms.hitches_over_33_ms")),
					"%d" % roundi(BenchResult.number(run, "frame_time_ms.hitches_over_50_ms")),
					"%d" % roundi(BenchResult.number(run, "pipeline_compilations.during_measurement.total")),
					"%d" % roundi(BenchResult.number(run, "startup.time_to_scene_ready_ms")),
					"%.3f" % BenchResult.number(run, "startup.first_frame_ms"),
					"%d" % roundi(BenchResult.number(run, "simulation.ticks_after_interval"))])))
		_header(lines, "Per race: start, restarts and hitches, %s, %s" % [part[0], build], PackedStringArray([
				"Run", "Race", "Begun at s", "Measured from its start", "Complete", "Frames", "Frame mean ms",
				"p99 ms", "Max ms", "Hitches over 33 ms", "Hitches over 50 ms", "First frame ms",
				"Longest frame in its first 1.0 s, ms", "Video memory: largest snapshot, MiB",
				"Nodes: largest snapshot", "Objects: largest snapshot"]))
		for run: Dictionary in runs:
			for race: Dictionary in BenchResult.lookup(run, "races.per_race"):
				lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d" % int(race["race"]),
						"%.3f" % float(race["begun_seconds"]), "yes" if race["from_start"] == true else "no",
						"yes" if race["complete"] == true else "no", "%d" % int(race["frames"]),
						"%.4f" % BenchResult.number(race, "frame_time_ms.mean"),
						"%.3f" % BenchResult.number(race, "frame_time_ms.p99"),
						"%.3f" % BenchResult.number(race, "frame_time_ms.max"),
						"%d" % roundi(BenchResult.number(race, "frame_time_ms.hitches_over_33_ms")),
						"%d" % roundi(BenchResult.number(race, "frame_time_ms.hitches_over_50_ms")),
						"%.3f" % float(race["first_frame_ms"]), "%.3f" % float(race["start_window_max_ms"]),
						"%.1f" % (BenchResult.number(race, "video_memory_bytes.max") * MIB),
						"%d" % roundi(BenchResult.number(race, "node_count.max")),
						"%d" % roundi(BenchResult.number(race, "object_count.max"))])))
		_header(lines, "Growth from the first to the last complete race, %s, %s" % [part[0], build],
				PackedStringArray(["Run", "First and last complete race",
				"Video memory growth: largest / last snapshot, bytes", "Node growth: largest / last snapshot",
				"Object growth: largest / last snapshot", "Static memory growth: largest / last snapshot, bytes",
				"Within 10 nodes"]))
		for run: Dictionary in runs:
			var growth: String = "races.growth_first_to_last_complete."
			var nodes: float = maxf(absf(BenchResult.number(run, growth + "node_count_max")),
					absf(BenchResult.number(run, growth + "node_count_last")))
			lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d and %d" % [
					roundi(BenchResult.number(run, "races.first_complete")),
					roundi(BenchResult.number(run, "races.last_complete"))],
					"%s / %s" % [_grouped(BenchResult.number(run, growth + "video_memory_bytes_max")),
					_grouped(BenchResult.number(run, growth + "video_memory_bytes_last"))],
					"%d / %d" % [roundi(BenchResult.number(run, growth + "node_count_max")),
					roundi(BenchResult.number(run, growth + "node_count_last"))],
					"%d / %d" % [roundi(BenchResult.number(run, growth + "object_count_max")),
					roundi(BenchResult.number(run, growth + "object_count_last"))],
					"%s / %s" % [_grouped(BenchResult.number(run, growth + "static_memory_bytes_max")),
					_grouped(BenchResult.number(run, growth + "static_memory_bytes_last"))],
					"yes" if nodes <= NODE_TOLERANCE else "**no**"])))


func _debug_tables(lines: PackedStringArray) -> void:
	for part: Array in [["warm runs", _warm["races_debug"]], ["cold run", [_cold["races_debug"]]]]:
		var runs: Array = part[1]
		_header(lines, "Memory per race, %s, exported debug build (the memory source, KI-027; not a gate number)" % (
				part[0]), PackedStringArray(["Run", "Race", "Complete", "Frames", "Snapshots",
				"Static memory: largest snapshot, bytes", "Static memory: last snapshot, bytes",
				"Growth of the last snapshot from race 1, bytes",
				"The recorder's own storage, replayed: growth from race 1, bytes",
				"Not explained by the recorder, bytes", "Video memory: largest snapshot, MiB",
				"Nodes: largest snapshot", "Objects: largest snapshot"]))
		for run: Dictionary in runs:
			var per_race: Array = BenchResult.lookup(run, "races.per_race")
			var first_last: float = BenchResult.number(per_race[0], "static_memory_bytes.last")
			for race: Dictionary in per_race:
				var replay: Dictionary = (_replay.get(_names[run], {}) as Dictionary).get(int(race["race"]), {})
				var last: float = BenchResult.number(race, "static_memory_bytes.last")
				if int(replay.get("recorded_static_last_bytes", -1)) != roundi(last):
					_problems.append("%s race %d: the replay file does not hold its static memory" % [
							_names[run], int(race["race"])])
				lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d" % int(race["race"]),
						"yes" if race["complete"] == true else "no", "%d" % int(race["frames"]),
						"%d" % int(race["snapshots"]),
						_grouped(BenchResult.number(race, "static_memory_bytes.max")), _grouped(last),
						_grouped(last - first_last),
						_grouped(float(replay.get("replayed_growth_from_race_1_bytes", NAN))),
						_grouped(float(replay.get("unexplained_bytes", NAN))),
						"%.1f" % (BenchResult.number(race, "video_memory_bytes.max") * MIB),
						"%d" % roundi(BenchResult.number(race, "node_count.max")),
						"%d" % roundi(BenchResult.number(race, "object_count.max"))])))
		_header(lines, "Growth from the first to the last complete race, %s, exported debug build" % part[0],
				PackedStringArray(["Run", "First and last complete race",
				"Static memory growth: largest / last snapshot, bytes", "Against 4 MiB (4,194,304 bytes)",
				"The recorder's own storage, replayed, bytes", "Not explained by the recorder, bytes",
				"Node growth: largest / last snapshot", "Object growth: largest / last snapshot",
				"Video memory growth: largest / last snapshot, bytes"]))
		for run: Dictionary in runs:
			var growth: String = "races.growth_first_to_last_complete."
			var last_complete: int = roundi(BenchResult.number(run, "races.last_complete"))
			var replay: Dictionary = (_replay.get(_names[run], {}) as Dictionary).get(last_complete, {})
			var static_last: float = BenchResult.number(run, growth + "static_memory_bytes_last")
			lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d and %d" % [
					roundi(BenchResult.number(run, "races.first_complete")), last_complete],
					"%s / %s" % [_grouped(BenchResult.number(run, growth + "static_memory_bytes_max")),
					_grouped(static_last)],
					"**beyond, by %s bytes**" % _grouped(static_last - STATIC_TOLERANCE_BYTES)
					if static_last > STATIC_TOLERANCE_BYTES else "inside",
					_grouped(float(replay.get("replayed_growth_from_race_1_bytes", NAN))),
					_grouped(float(replay.get("unexplained_bytes", NAN))),
					"%d / %d" % [roundi(BenchResult.number(run, growth + "node_count_max")),
					roundi(BenchResult.number(run, growth + "node_count_last"))],
					"%d / %d" % [roundi(BenchResult.number(run, growth + "object_count_max")),
					roundi(BenchResult.number(run, growth + "object_count_last"))],
					"%s / %s" % [_grouped(BenchResult.number(run, growth + "video_memory_bytes_max")),
					_grouped(BenchResult.number(run, growth + "video_memory_bytes_last"))]])))


func _hitch_table(lines: PackedStringArray) -> void:
	_header(lines, "Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)",
			PackedStringArray(["Run", "Build", "Frames over 33 ms", "Frames over 50 ms", "Longest frame ms",
			"Race of the longest frame", "Inside the first 1.0 s of that race"]))
	for result: Dictionary in _all:
		if BenchResult.number(result, "frame_time_ms.hitches_over_33_ms") <= 0.0:
			continue
		var longest: float = BenchResult.number(result, "frame_time_ms.max")
		var race_text: String = "–"
		var in_window: String = "–"
		for race: Dictionary in BenchResult.lookup(result, "races.per_race"):
			if is_equal_approx(BenchResult.number(race, "frame_time_ms.max"), longest):
				race_text = "%d" % int(race["race"])
				in_window = "yes" if is_equal_approx(float(race["start_window_max_ms"]), longest) else "no"
		lines.append(_row(PackedStringArray(["`%s`" % _names[result],
				BenchResult.text(result, "context.engine_build_type"),
				"%d" % roundi(BenchResult.number(result, "frame_time_ms.hitches_over_33_ms")),
				"%d" % roundi(BenchResult.number(result, "frame_time_ms.hitches_over_50_ms")),
				"%.3f" % longest, race_text, in_window])))


func _hazard_table(lines: PackedStringArray) -> void:
	var groups: Dictionary = {}
	for result: Dictionary in _all:
		var error: float = BenchResult.number(result, "simulation.hazard_visual_error_m")
		if not is_finite(error) or error < 0.0:
			continue
		var key: String = "simulation off (kinematic stand-in)"
		if BenchResult.lookup(result, "simulation.enabled") == true:
			key = "simulation on, %d" % roundi(BenchResult.number(result, "simulation.ticks_after_interval"))
		if not groups.has(key):
			groups[key] = PackedFloat64Array()
		var values: PackedFloat64Array = groups[key]
		values.append(error)
		groups[key] = values
	_header(lines, "The moving-hazard check of the instrument (KI-062), both builds", PackedStringArray([
			"Simulation and ticks stepped after the measured interval", "Runs",
			"`simulation.hazard_visual_error_m`: min–max", "Within 0.001 m"]))
	var keys: Array = groups.keys()
	keys.sort()
	for key: Variant in keys:
		var values: PackedFloat64Array = groups[key]
		lines.append(_row(PackedStringArray([str(key), str(values.size()), "%.6f–%.6f" % [_low(values),
				_high(values)], "yes" if _high(values) <= HAZARD_TOLERANCE_M else "no"])))


func _entry1_table(lines: PackedStringArray) -> void:
	_header(lines, "Entry 2 against entry 1, both exported release builds, warm runs (R11)", PackedStringArray([
			"Configuration: entry 2 / entry 1", "Quantity", "Entry 1: greybox corridor",
			"Entry 2: stress corridor", "Entry 2 minus entry 1 (medians)"]))
	for pair: Array in ENTRY1_PAIRS:
		var old_runs: Array = _entry1[pair[1]]
		var quantities: Array = COMPARED if pair[2] else COMPARED.slice(0, 3)
		for quantity: Array in quantities:
			var old_values: PackedFloat64Array = _values(old_runs, quantity[1], quantity[3])
			var new_values: PackedFloat64Array = _values(_warm[pair[0]], quantity[1], quantity[3])
			lines.append(_row(PackedStringArray(["`%s` / `%s`" % [pair[0], pair[1]], quantity[0],
					_spread(old_values, quantity[2]), _spread(new_values, quantity[2]),
					_signed(BenchStats.median_of(new_values) - BenchStats.median_of(old_values), quantity[2])])))


## Once the budget file exists: its form and that each limit equals the value of the runs.
func _check_budget_file() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	if budget.has("load_error"):
		print("BUDGET_FILE_CHECK skipped: %s" % budget["load_error"])
		return
	var limits: Dictionary = {}
	for entry: Variant in budget["limits"]:
		limits[str((entry as Dictionary)["metric"])] = float((entry as Dictionary).get("max", NAN))
	var equal: int = 0
	if is_equal_approx(float(limits.get("frame_time_ms.p99", NAN)), _unreserved):
		equal += 1
	else:
		_problems.append("budget file: frame_time_ms.p99 is not the unreserved share")
	for row: Array in BUDGET_ROWS:
		if is_equal_approx(float(limits.get(row[1], NAN)), float(_v1[row[1]])):
			equal += 1
		else:
			_problems.append("budget file: %s is %s, the runs give %s" % [row[1], limits.get(row[1]),
					_v1[row[1]]])
	if limits.size() != BUDGET_ROWS.size() + 1:
		_problems.append("budget file: %d limits, expected %d" % [limits.size(), BUDGET_ROWS.size() + 1])
	print("BUDGET_FILE_CHECK limits=%d equal_to_the_runs=%d provisional=%s" % [limits.size(), equal,
			str(budget.get("provisional"))])


static func _section(path: String, heading: String, next_heading: String) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var inside: bool = false
	if not FileAccess.file_exists(path):
		return lines
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		if line.begins_with(next_heading):
			inside = false
		elif line.begins_with(heading):
			inside = true
		if inside:
			lines.append(line.strip_edges(false, true))
	return lines


## Once entry 2 exists: every row of `tables.md` stands in it, and every table row of entry 2 and
## of section 8 of the budgets document is a row of `tables.md`.
func _check_document(tables: PackedStringArray) -> void:
	var entry: PackedStringArray = _section(REPORT, ENTRY_HEADING, NEXT_ENTRY_HEADING)
	var section: PackedStringArray = _section(BUDGETS_DOC, SECTION_HEADING, NEXT_SECTION_HEADING)
	if entry.is_empty():
		print("DOCUMENT_CHECK skipped: %s has no heading %s yet" % [REPORT, ENTRY_HEADING])
		return
	var rows: PackedStringArray = PackedStringArray()
	for line: String in tables:
		if line.begins_with("| "):
			rows.append(line)
	var found: int = 0
	for row: String in rows:
		if entry.has(row):
			found += 1
		else:
			_problems.append("row of tables.md missing in entry 2: %s" % row.left(90))
	var foreign: int = 0
	var document_rows: int = 0
	for line: String in entry + section:
		if not line.begins_with("| "):
			continue
		document_rows += 1
		if not rows.has(line):
			foreign += 1
			_problems.append("table row of a document not in tables.md: %s" % line.left(90))
	print("DOCUMENT_CHECK tables_rows=%d found_in_entry_2=%d document_rows=%d" % [rows.size(), found,
			document_rows] + " budgets_section_lines=%d rows_not_in_tables=%d" % [section.size(),
			foreign])
