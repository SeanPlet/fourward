extends SceneTree
## Evidence script of task 02-phase02-performance-fix1-2, the third repair campaign (R22 of COMMANDS.md
## section 6.2), written by `make_tools3.gd` of this folder from the script of the second repair campaign
## (`../02-phase02-performance-fix1-1/check_runs.gd`, whose output stays in `tables2.md` there) with the
## edits of `tools3_edits.txt`; rules R1 to R14 of EV3/COMMANDS.md section 7, R16 to R21 of the earlier
## repair and R22 apply. It reads the 140 result files of `bench3/` (exported release build
## `perf_phase02_fix3`) and the 4 of `bench3_debug/` (exported debug build), each copied byte for byte
## from its build folder; checks every run against the conditions of its configuration and against the
## others (one machine record, no overlap in time); checks that section 7 of COMMANDS.md quotes each
## command and each `BENCH_RESULT` line exactly once (preflight lines are quoted as `PREFLIGHT_RESULT`);
## checks the FLOW record of each run (no hit, effects constant, every FLOW effect at its cap by R17, the
## recorder inside its reserve, one end hash per configuration); checks the close points of R22 item 6
## against the block-1 medians; applies R5 to R11 with R18, R19 and R22; prints the verdict of R20; and
## writes the tables of the entry 3 addendum of docs/PERFORMANCE_REPORT.md and of section 9 of
## docs/PERFORMANCE_BUDGETS.md into `tables3.md`. Once the addendum is composed from it, every table row
## of it and of that section must be a row of `tables3.md`. It reads files of this repository only and
## writes nothing but `tables3.md`.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/check_runs.gd

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
## The first campaign (its tables are quoted as superseded).
const EV3: String = "res://development/autonomy/evidence/02-phase02-performance"
const EV2: String = "res://development/autonomy/evidence/01-performance-baseline"
const REPORT: String = "res://docs/PERFORMANCE_REPORT.md"
const BUDGETS_DOC: String = "res://docs/PERFORMANCE_BUDGETS.md"
## R22: this campaign is reported in a dated addendum after entry 3 (entry 3 itself is not rewritten).
const ENTRY_HEADING: String = "# Entry 3 addendum"
const NEXT_ENTRY_HEADING: String = "# Entry 4"
const SECTION_HEADING: String = "## 9."
const NEXT_SECTION_HEADING: String = "## 10."
const BUDGET_FILE: String = "res://resources/benchmark/budget_phase01_stress_corridor.json"
const PHASE02_BUDGET: String = "res://resources/benchmark/budget_phase02_flow_additions.json"
const TARGETS_09: String = "res://resources/benchmark/budget_09_reference_targets.json"
const STEP_LOG: String = EV + "/step_cost3.log"
const STEP_LOG_01: String = "res://development/autonomy/evidence/01-race-simulation/step_cost.log"
## R22 item 3: the folders of this campaign; item 4: the log section whose lines are paired with them.
const BENCH: String = "bench3"
const BENCH_DEBUG: String = "bench3_debug"
const LOG_SECTION: String = "## 7. "
const TABLES: String = "tables3.md"
const RELEASE_BUILD: String = "tools/dev/run_build builds/perf_phase02_fix3/perf_phase02_fix3.exe"
const DEBUG_BUILD: String = "tools/dev/run_build builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe"
## R17: the effects and tunables of the FLOW race of the repair (COMMANDS.md section 2).
const STRESS_EFFECTS: String = "res://resources/benchmark/stress_racer_effects.tres"
const STRESS_FLOW: String = "res://resources/benchmark/stress_flow_config.tres"
## R18: the density of `races_d<bd>`, which must be the budget density that R7 decides.
const RACES_BD: float = 4.0
const ENGINE: String = "4.8-stable (official)"
const FRAME_MS: float = 8.33
const A041_SHARE_MS: float = 4.165
const STATIC_TOLERANCE_BYTES: float = 4194304.0
const ENTRY2_STATIC_GROWTH: float = 4445596.0
const NODE_TOLERANCE: float = 10.0
const HAZARD_TOLERANCE_M: float = 0.001
## Nodes of the HUD shell of Phase 01 (entry 2 section 5.2, the HUD step).
const HUD_SHELL_NODES: float = 61.0
const MIB: float = 1.0 / 1048576.0
const KINDS: PackedStringArray = ["cold1", "warm1", "warm2", "warm3"]
## R22 item 6 (COMMANDS.md section 6.2): the close points of this campaign, the points judged by R9
## items 1 to 3 whose block-1 median warm p99 lies from 3.669 to 4.661 ms (section 7.1); each has six
## more warm runs, `_warm4` to `_warm9` (blocks 2 and 3), and is decided by the median of all nine.
## `_check_close_points` derives the list again from the files and reports any difference.
const CLOSE_POINTS: PackedStringArray = ["density_1_scale2", "density_0p5_scale2", "density_2_scale2",
		"density_4_scale2"]
const EXTRA_KINDS: PackedStringArray = ["warm4", "warm5", "warm6", "warm7", "warm8", "warm9"]
const BLOCK1_WARM: PackedStringArray = ["warm1", "warm2", "warm3"]
const CLOSE_LOW_MS: float = 3.669
const CLOSE_HIGH_MS: float = 4.661
const ALL_LAYERS: String = "track,facades,crowd,skyline,train,racers,fx"
const SCENERY: String = "track,facades,crowd,skyline,train"
const FLOW_PRESET: String = "stress_flow"
const P01_PRESET: String = "stress_representative"
## The sweeps of the third repair campaign (R7 with R22 item 7): at render scale 2.0 density 8 is the
## first point that does not stay inside and is not close (COMMANDS.md section 7.1.20); at render scale
## 1.0 the sweep runs up to density 8, the last density run at render scale 2.0.
const SWEEP: PackedFloat64Array = [0.5, 1.0, 2.0, 4.0, 8.0]
const DENSITY_HASHES: Dictionary = {
	"0p5": "1d31deb282f3", "1": "9ce9234277b4", "2": "bd729efc1507", "4": "ac8c13d58936",
	"8": "fcabf82d8622",
}
## [configuration, layers ("" = all seven and no `--layers`), simulation, HUD, FLOW effects, cues,
## composition hash].
const LAYER_STEPS: Array = [
	["layers_1_track", "track", false, false, false, false, "802bc7782097"],
	["layers_2_facades", "track,facades", false, false, false, false, "6a8ae9196e84"],
	["layers_3_crowd", "track,facades,crowd", false, false, false, false, "e0e40e0cf9b0"],
	["layers_4_skyline", "track,facades,crowd,skyline", false, false, false, false, "e5216a9ade66"],
	["layers_5_train", SCENERY, false, false, false, false, "1e488058c75a"],
	["layers_6_racers", SCENERY + ",racers", false, false, false, false, "1021291a7f0b"],
	["layers_7_simulation", SCENERY + ",racers", true, false, false, false, "1021291a7f0b"],
	["layers_8_hud", SCENERY + ",racers", true, true, false, false, "1021291a7f0b"],
	["layers_9_fx", "", true, true, false, false, "9ce9234277b4"],
	["layers_10_flow_fx", "", true, true, true, false, "9ce9234277b4"],
]
const EFFECTS: PackedStringArray = ["SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1",
		"PipsTier2", "PipsTier3", "PipsUnlit", "Trail", "Accent"]
const FLOW_COUNTS: PackedStringArray = ["flow_grants", "perfect_actions", "powerstep_qualified",
		"mini_turbos", "boosts", "overdrives"]
const CENSUS_PARTS: PackedStringArray = ["hud_feedback", "hud_layer", "flow_effects", "audio", "total"]
const MACHINE: PackedStringArray = [
	"context.cpu_name", "context.cpu_logical_cores", "context.ram_bytes", "context.os_name",
	"context.os_version", "context.gpu_name", "context.gpu_vendor", "context.gpu_api_version",
	"context.gpu_driver_name", "context.gpu_driver_version", "context.screen_size",
	"context.screen_refresh_hz", "context.display_server",
]
## [entry 3 configuration, entry 2 configuration].
const ENTRY2_PAIRS: Array = [
	["baseline", "baseline"], ["p01_composition", "baseline"], ["layers_1_track", "layers_1_track"],
	["layers_2_facades", "layers_2_facades"], ["layers_3_crowd", "layers_3_crowd"],
	["layers_4_skyline", "layers_4_skyline"], ["layers_5_train", "layers_5_train"],
	["layers_6_racers", "layers_6_racers"], ["layers_7_simulation", "layers_7_simulation"],
	["layers_8_hud", "layers_8_hud"], ["layers_9_fx", "baseline"],
	["quality_medium", "quality_medium"], ["quality_low", "quality_low"], ["res_720p", "res_720p"],
	["density_0p5_scale1", "density_0p5_scale1"], ["density_2_scale1", "density_2_scale1"],
	["density_4_scale1", "density_4_scale1"], ["density_8_scale1", "density_8_scale1"],
	["density_0p5_scale2", "density_0p5_scale2"], ["density_1_scale2", "density_1_scale2"],
	["density_2_scale2", "density_2_scale2"], ["density_4_scale2", "density_4_scale2"],
	["density_8_scale2", "density_8_scale2"],
	# The Phase 01 composition at density 4 beside entry 2's density 4 (also the source of the entry-2
	# row of the R19 tables).
	["d4_p01_composition", "density_4_scale1"],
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
## Configurations judged against the Phase 01 budget file (R9 item 5), [id, carries the FLOW items].
const ACCOUNTED: Array = [["p01_composition", false], ["baseline", true], ["density_4_scale1", true]]
## The configurations of rule R19 (COMMANDS.md section 3; the method of R15 of the first campaign),
## whose files are in `bench/` and whose commands write `results/<name>.json` like every other run.
const R15_IDS: PackedStringArray = ["d4_p01_composition", "d4_layers_9_fx", "d4_layers_10_flow_fx"]
## [title, path, pattern, factor] of the metric list of 09 for `baseline`.
const BASELINE_METRICS: Array = [
	["Frame time: mean, ms", "frame_time_ms.mean", "%.4f", 1.0],
	["Frame time: median, ms", "frame_time_ms.median", "%.3f", 1.0],
	["Frame time: 95th percentile, ms", "frame_time_ms.p95", "%.3f", 1.0],
	["Frame time: 99th percentile, ms", "frame_time_ms.p99", "%.3f", 1.0],
	["Frame time: maximum, ms", "frame_time_ms.max", "%.3f", 1.0],
	["Mean FPS", "frame_time_ms.mean_fps", "%.2f", 1.0],
	["1 % low FPS: 1000 / mean of the slowest 1 % of the frame times",
		"frame_time_ms.one_percent_low_fps", "%.2f", 1.0],
	["Frames in the slowest 1 %", "frame_time_ms.one_percent_low_samples", "%.0f", 1.0],
	["Hitches over 33 ms, frames", "frame_time_ms.hitches_over_33_ms", "%.0f", 1.0],
	["Hitches over 50 ms, frames", "frame_time_ms.hitches_over_50_ms", "%.0f", 1.0],
	["CPU, main thread: process time monitor, highest snapshot, ms", "process_time_monitor_ms.max",
		"%.3f", 1.0],
	["CPU, rendering: render CPU time of the root viewport, mean of a run, ms",
		"render_cpu_ms.mean", "%.4f", 1.0],
	["CPU, rendering: 95th percentile of a run, ms", "render_cpu_ms.p95", "%.3f", 1.0],
	["GPU: render GPU time of the root viewport, mean of a run, ms", "render_gpu_ms.mean", "%.4f",
		1.0],
	["GPU: 95th percentile of a run, ms", "render_gpu_ms.p95", "%.3f", 1.0],
	["Physics time monitor: highest snapshot, ms", "physics.time_ms.max", "%.3f", 1.0],
	["Simulation ticks per second", "simulation.ticks_per_second", "%.0f", 1.0],
	["Simulation step inside a rendered frame: mean per tick, us", "simulation.step_usec.mean_usec",
		"%.2f", 1.0],
	["Simulation step: 99th percentile per tick, us", "simulation.step_usec.p99_usec", "%.0f", 1.0],
	["Simulation step: mean per drawn frame, us", "simulation.step_usec.mean_per_frame_usec", "%.3f",
		1.0],
	["Draw calls in a frame: mean of a run", "render_counts.draw_calls.mean", "%.0f", 1.0],
	["Draw calls in a frame: highest snapshot", "render_counts.draw_calls.max", "%.0f", 1.0],
	["Visible primitives (engine monitor): mean of a run", "render_counts.primitives.mean", "%.0f",
		1.0],
	["Visible primitives: highest snapshot", "render_counts.primitives.max", "%.0f", 1.0],
	["Objects in a frame: mean of a run", "render_counts.objects.mean", "%.0f", 1.0],
	["Nodes in the scene tree: highest snapshot", "nodes.count.max", "%.0f", 1.0],
	["Engine objects: highest snapshot", "nodes.objects.max", "%.0f", 1.0],
	["Collision shapes", "colliders.collision_shapes", "%.0f", 1.0],
	["Physics bodies", "colliders.physics_bodies", "%.0f", 1.0],
	["Active colliders: active physics objects, highest snapshot", "colliders.active_objects_max",
		"%.0f", 1.0],
	["Collision pairs: highest snapshot", "colliders.collision_pairs_max", "%.0f", 1.0],
	["RAM: static memory of the engine allocator, highest snapshot, MiB", "memory.static_bytes.max",
		"%.1f", MIB],
	["VRAM: video memory as the engine reports it, highest snapshot, MiB", "memory.video_bytes.max",
		"%.1f", MIB],
	["Texture memory, MiB", "memory.texture_bytes.max", "%.1f", MIB],
	["Buffer memory, MiB", "memory.buffer_bytes.max", "%.1f", MIB],
	["Audio voices playing at once: highest", "audio.voices_max", "%.0f", 1.0],
	["Pipeline compilations inside the measured interval",
		"pipeline_compilations.during_measurement.total", "%.0f", 1.0],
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
var _entry2: Dictionary = {}
var _cost: float = NAN
var _bound: float = NAN
var _share: float = A041_SHARE_MS
var _unreserved: float = A041_SHARE_MS
var _recommended: String = ""
var _end_1: Dictionary = {}
var _end_2: Dictionary = {}
var _budget_density: float = -1.0
var _v2: Dictionary = {}
## R18: the largest values of the six 20 s warm runs and of the three warm race runs at the budget
## density, kept apart beside `_v2` (the largest of all nine).
var _v2_20s: Dictionary = {}
var _v2_races: Dictionary = {}
## R22 item 7: the largest values of the extra warm runs of a close point at the budget density, shown
## beside the budget (NAN when the budget density has no close point).
var _v2_extra: Dictionary = {}
## R20: the breaches of R9 items 1 to 4 and of R19 (empty: none).
var _gate_breaches: PackedStringArray = PackedStringArray()
var _accounting: Array[Dictionary] = []
## R15 item 2 (the breaches of `d4_p01_composition`) and item 3 (those of `density_4_scale1`).
var _r15_p01: Array[Dictionary] = []
var _r15_d4: Array[Dictionary] = []
## The pair of consecutive runs with the smallest gap (`_check_timeline`; display only).
var _min_gap_pair: String = ""


func _initialize() -> void:
	var in_section: bool = false
	for line: String in FileAccess.get_file_as_string(EV + "/COMMANDS.md").split("\n"):
		if line.begins_with("## "):
			in_section = line.begins_with(LOG_SECTION)
		if in_section:
			_log.append(line.strip_edges(false, true))
	_build_configs()
	for config: Dictionary in _configs:
		_warm[config["id"]] = []
		for kind: String in _kinds(config["id"]):
			_files += 1
			_read_run(config, kind)
		if not _cold.has(config["id"]) or (_warm[config["id"]] as Array).size() < _kinds(
				config["id"]).size() - 1:
			_problems.append("%s: fewer than one cold and %d valid warm runs" % [config["id"],
					_kinds(config["id"]).size() - 1])
	_read_entry2()
	var min_gap: float = _check_timeline()
	if _problems.is_empty():
		_check_hashes()
		_decide()
	var tables: PackedStringArray = _tables() if _problems.is_empty() else PackedStringArray()
	if not tables.is_empty():
		var out: FileAccess = FileAccess.open(EV.path_join(TABLES), FileAccess.WRITE)
		out.store_string("\n".join(tables) + "\n")
		out.close()
		_check_phase02_file()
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
		print("RUN_GAP_SMALLEST %s" % _min_gap_pair)
	print("RUN_INTEGRITY files=%d problems=%d not_counted=%d log_result_lines=%d/%d" % [
			_files, _problems.size(), _invalid.size(), _log_results, _files]
			+ " log_commands=%d/%d same_machine_record=%d/%d min_gap_between_runs_s=%.3f" % [
			_log_commands, _files, _machine_same, _files, min_gap])
	print("CHECK_RUNS_OK" if _problems.is_empty() else "CHECK_RUNS_FAILED")
	quit(0 if _problems.is_empty() else 1)


func _build_configs() -> void:
	var on: Array = [true, true, true, true]
	_add_config("baseline", FLOW_PRESET, "", ALL_LAYERS, on, "high", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"])
	_add_config("p01_composition", P01_PRESET, "", ALL_LAYERS, [true, true, false, false], "high",
			"1920x1080", 1.0, 1.0, DENSITY_HASHES["1"])
	for step: Array in LAYER_STEPS:
		var parts: PackedStringArray = PackedStringArray()
		if not str(step[1]).is_empty():
			parts.append("--layers=%s" % step[1])
		for flag: Array in [[step[2], "--simulation=off"], [step[3], "--hud=off"],
				[step[4], "--flow-fx=off"], [step[5], "--audio=off"]]:
			if not flag[0]:
				parts.append(flag[1])
		var layers: String = ALL_LAYERS if str(step[1]).is_empty() else str(step[1])
		_add_config(step[0], FLOW_PRESET, " ".join(parts), layers, [step[2], step[3], step[4], step[5]],
				"high", "1920x1080", 1.0, 1.0, step[6])
	_add_config("quality_medium", FLOW_PRESET, "", ALL_LAYERS, on, "medium", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"])
	_add_config("quality_low", FLOW_PRESET, "", ALL_LAYERS, on, "low", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"])
	_add_config("res_720p", FLOW_PRESET, "", ALL_LAYERS, on, "high", "1280x720", 1.0, 1.0,
			DENSITY_HASHES["1"])
	for scale: float in [2.0, 1.0]:
		for density: float in SWEEP:
			if density == 1.0 and scale == 1.0:
				continue
			var extra: String = "" if density == 1.0 else "--density=%s" % _density_label(density)
			if scale == 2.0:
				extra = ("%s --render-scale=2.0" % extra).strip_edges()
			_add_config(_sweep_id(density, scale), FLOW_PRESET, extra, ALL_LAYERS, on, "high",
					"1920x1080", density, scale, DENSITY_HASHES[_density_text(density)])
	_add_config("races", FLOW_PRESET, "", ALL_LAYERS, on, "high", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"], 0.0, 330.0)
	_add_config("races_debug", FLOW_PRESET, "", ALL_LAYERS, on, "high", "1920x1080", 1.0, 1.0,
			DENSITY_HASHES["1"], 0.0, 330.0, true)
	# R18: the race runs at the budget density (checked against R7 in `_decide`).
	_add_config("races_d%s" % _density_text(RACES_BD), FLOW_PRESET,
			"--density=%s" % _density_label(RACES_BD), ALL_LAYERS, on, "high", "1920x1080", RACES_BD,
			1.0, DENSITY_HASHES[_density_text(RACES_BD)], 0.0, 330.0)
	# Rule R19 (COMMANDS.md section 3), in this order.
	_add_config("d4_p01_composition", P01_PRESET, "--density=4", ALL_LAYERS,
			[true, true, false, false], "high", "1920x1080", 4.0, 1.0, DENSITY_HASHES["4"])
	_add_config("d4_layers_9_fx", FLOW_PRESET, "--density=4 --flow-fx=off --audio=off", ALL_LAYERS,
			[true, true, false, false], "high", "1920x1080", 4.0, 1.0, DENSITY_HASHES["4"])
	_add_config("d4_layers_10_flow_fx", FLOW_PRESET, "--density=4 --audio=off", ALL_LAYERS,
			[true, true, true, false], "high", "1920x1080", 4.0, 1.0, DENSITY_HASHES["4"])


func _add_config(id: String, preset: String, extra: String, layers: String, switches: Array,
		quality: String, res: String, density: float, scale: float, hash_prefix: String,
		warmup: float = 5.0, duration: float = 20.0, debug: bool = false) -> void:
	_configs.append({
		"id": id, "preset": preset, "extra": extra, "layers": layers, "sim": switches[0],
		"hud": switches[1], "flow_fx": switches[2], "audio": switches[3], "quality": quality,
		"res": res, "density": density, "scale": scale, "hash": hash_prefix, "warmup": warmup,
		"duration": duration, "debug": debug, "r15": R15_IDS.has(id),
	})


static func _density_text(density: float) -> String:
	return "0p5" if density == 0.5 else "%d" % roundi(density)


static func _density_label(density: float) -> String:
	return "0.5" if density == 0.5 else "%d" % roundi(density)


static func _sweep_id(density: float, scale: float) -> String:
	if density == 1.0:
		return "baseline" if scale == 1.0 else "density_1_scale2"
	return "density_%s_scale%d" % [_density_text(density), roundi(scale)]


func _args(config: Dictionary, kind: String, name: String) -> String:
	var parts: PackedStringArray = ["--preset=%s" % config["preset"]]
	if not str(config["extra"]).is_empty():
		parts.append(str(config["extra"]))
	parts.append("--quality=%s --seed=20261222 --warmup=%d --duration=%d --run-kind=%s --label=%s" % [
			config["quality"], roundi(config["warmup"]), roundi(config["duration"]), kind.left(4),
			name])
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


static func _on(flag: bool) -> String:
	return "on" if flag else "off"


func _read_run(config: Dictionary, kind: String) -> void:
	var name: String = "%s_%s" % [config["id"], kind]
	var folder: String = BENCH_DEBUG if config["debug"] else BENCH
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
	_check_record(config, name, result)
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
		"context.quality.name": config["quality"], "context.preset": config["preset"],
		"context.run_kind": kind.left(4), "context.label": name, "context.engine_version": ENGINE,
		"context.engine_build_type": "debug" if debug else "release",
		"context.is_debug_build": "true" if debug else "false", "context.is_editor_build": "false",
		"context.simulation": _on(config["sim"]), "context.hud": _on(config["hud"]),
		"context.flow_fx": _on(config["flow_fx"]), "context.audio": _on(config["audio"]),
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


## The record of FLOW, effects, cues and the recorder that the task demands of every run.
func _check_record(config: Dictionary, name: String, result: Dictionary) -> void:
	if BenchResult.lookup(result, "recorder_storage.within_reserve") != true:
		_problems.append("%s: the recorder went beyond its reserve (KI-061)" % name)
	if config["sim"]:
		for path: String in ["simulation.hits", "simulation.falls"]:
			if BenchResult.number(result, path) != 0.0:
				_problems.append("%s: %s is %s" % [name, path, BenchResult.number(result, path)])
	if config["sim"] and config["preset"] == FLOW_PRESET:
		for slot: int in 4:
			if not BenchResult.has_path(result, "flow.per_racer.%d.run.flow_grants" % slot):
				_problems.append("%s: no FLOW record of racer %d" % [name, slot])
	if config["flow_fx"]:
		if BenchResult.lookup(result, "flow_effects.constant") != true:
			_problems.append("%s: the FLOW effects did not keep their instances" % name)
		for effect: String in EFFECTS:
			var path: String = "flow_effects.effects.%s." % effect
			var at_cap: float = BenchResult.number(result, path + "cap_per_racer") * BenchResult.number(
					result, "flow_effects.racers")
			if BenchResult.number(result, path + "instances_at_end") != at_cap \
					or BenchResult.number(result, path + "instances_at_build") != at_cap:
				_problems.append("%s: effect %s is not at its cap" % [name, effect])
			# R17: what the four racers can show at once was drawn, inside the measured interval too.
			var drawable: float = BenchResult.number(result, path + "drawable_all_racers")
			if not (drawable > 0.0) \
					or BenchResult.number(result, path + "drawn_max_all_racers") != drawable \
					or not (BenchResult.number(result, path + "measured_frames_at_cap_all_racers") > 0.0):
				_problems.append("%s: R17: effect %s was not drawn at its cap" % [name, effect])
		if BenchResult.text(result, "flow_effects.config") != STRESS_EFFECTS:
			_problems.append("%s: R17: the FLOW effects are not those of %s" % [name, STRESS_EFFECTS])
	if config["sim"] and config["preset"] == FLOW_PRESET \
			and BenchResult.text(result, "flow.tunables") != STRESS_FLOW:
		_problems.append("%s: the FLOW race does not run with %s" % [name, STRESS_FLOW])
	if config["audio"] and (BenchResult.lookup(result, "audio.enabled") != true
			or BenchResult.number(result, "audio.voices_max") > BenchResult.number(result, "audio.voice_cap")
			or not (BenchResult.lookup(result, "audio.configure_problems") as Array).is_empty()):
		_problems.append("%s: the cues did not run inside their voice cap" % name)
	var error: float = BenchResult.number(result, "simulation.hazard_visual_error_m")
	if config["layers"].contains("train") and not (error >= 0.0 and error <= HAZARD_TOLERANCE_M):
		_problems.append("%s: hazard error %s m (KI-062)" % [name, error])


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
## Session 5 (display only): the pair with the smallest gap is printed as RUN_GAP_SMALLEST.
func _check_timeline() -> float:
	_timeline.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["ready"]) < int(b["ready"]))
	var min_gap: float = INF
	for index: int in range(1, _timeline.size()):
		var gap: float = float(_timeline[index]["start"]) - float(_timeline[index - 1]["end"])
		if gap < min_gap:
			_min_gap_pair = ("gap_s=%.3f earlier=%s earlier_started_utc=%s earlier_end_computed=%.3f"
					+ " later=%s later_started_utc=%s later_start_computed=%.3f"
					+ " started_utc_resolution_s=1") % [gap, _timeline[index - 1]["name"],
					_timeline[index - 1]["started"], float(_timeline[index - 1]["end"]),
					_timeline[index]["name"], _timeline[index]["started"],
					float(_timeline[index]["start"])]
		min_gap = minf(min_gap, gap)
		if gap < -1.0:
			_problems.append("%s overlaps %s by %.1f s" % [
					_timeline[index]["name"], _timeline[index - 1]["name"], -gap])
	return min_gap


## One end state hash per configuration: runs with the same seed and the same ticks end alike.
func _check_hashes() -> void:
	for config: Dictionary in _configs:
		if not config["sim"]:
			continue
		var hashes: Dictionary = {}
		for run: Dictionary in _race_runs(config["id"]):
			hashes[BenchResult.text(run, "simulation.state_hash")] = true
		if hashes.size() != 1:
			_problems.append("%s: %d end hashes" % [config["id"], hashes.size()])


func _read_entry2() -> void:
	for pair: Array in ENTRY2_PAIRS:
		var id: String = pair[1]
		if _entry2.has(id):
			continue
		var runs: Array = []
		for number: int in [1, 2, 3]:
			var name: String = "%s_warm%d" % [id, number]
			var result: Dictionary = BenchResult.load_file("%s/bench/%s.json" % [EV2, name])
			if result.has("load_error") or not BenchResult.is_valid_measurement(result) \
					or BenchResult.text(result, "context.engine_build_type") != "release" \
					or BenchResult.text(result, "context.run_kind") != "warm":
				_problems.append("entry 2 %s: not a valid warm run of the exported release build" % name)
				continue
			runs.append(result)
		_entry2[id] = runs


func _values(runs: Array, path: String, factor: float = 1.0) -> PackedFloat64Array:
	var values: PackedFloat64Array = PackedFloat64Array()
	for run: Dictionary in runs:
		values.append(BenchResult.number(run, path) * factor)
	return values


func _med(id: String, path: String, factor: float = 1.0) -> float:
	return BenchStats.median_of(_values(_warm[id], path, factor))


func _med2(id: String, path: String, factor: float = 1.0) -> float:
	return BenchStats.median_of(_values(_entry2[id], path, factor))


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


static func _range(values: PackedFloat64Array, pattern: String) -> String:
	if _low(values) == _high(values):
		return pattern % _low(values)
	return "%s–%s" % [pattern % _low(values), pattern % _high(values)]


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


func _race_runs(id: String) -> Array:
	var runs: Array = []
	if _cold.has(id):
		runs.append(_cold[id])
	runs.append_array(_warm[id])
	return runs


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
	_check_close_points()
	_end_2 = _sweep_end(2.0, SWEEP, 64.0)
	_end_1 = _sweep_end(1.0, SWEEP, SWEEP[SWEEP.size() - 1])
	if float(_end_1["last_inside"]) > 0.0 and float(_end_2["last_inside"]) > 0.0:
		_budget_density = minf(float(_end_1["last_inside"]), float(_end_2["last_inside"]))
	# A budget density below 4 is the breach of R9 item 3 (judged in `_gate`), not a fault of the data;
	# only a sweep without any density inside at both render scales leaves R18 without its runs.
	if _budget_density <= 0.0:
		_problems.append("R7: no density stays inside at both render scales")
	if _budget_density != RACES_BD:
		_problems.append("R18: %s ran at density %s, the budget density is %s" % [_races_bd(),
				_density_label(RACES_BD), _density_label(_budget_density)])
	# R18: the six 20 s warm runs and the three warm race runs at the budget density; the budget is
	# the largest value of all nine. By R22 item 7 the six are the block-1 runs; the extra warm runs of
	# a close point at the budget density are shown beside them (`_v2_extra`), not used for the budget.
	for row: Array in _phase02_rows():
		var runs: Array = _block1(_sweep_id(_budget_density, 1.0))
		runs.append_array(_block1(_sweep_id(_budget_density, 2.0)))
		var extra: Array = _extra(_sweep_id(_budget_density, 1.0))
		extra.append_array(_extra(_sweep_id(_budget_density, 2.0)))
		_v2_20s[row[1]] = _high(_values(runs, row[1]))
		_v2_races[row[1]] = _high(_values(_warm[_races_bd()], row[1]))
		_v2[row[1]] = maxf(float(_v2_20s[row[1]]), float(_v2_races[row[1]]))
		_v2_extra[row[1]] = _high(_values(extra, row[1])) if not extra.is_empty() else NAN
	_account()
	print("DECISION R6 cost_ms=%.3f bound_ms=%.3f reserved_share_ms=%.3f unreserved_ms=%.3f outcome=%s" % [
			_cost, _bound, _share, _unreserved, "confirmed" if _cost <= A041_SHARE_MS else "raised"])
	print("DECISION R5 recommended=%s" % _recommended)
	print("DECISION R7 scale1_last_inside=%s scale1_first_exceeding=%s scale2_last_inside=%s" % [
			_density_label(_end_1["last_inside"]), _density_label(_end_1["first_exceeding"]),
			_density_label(_end_2["last_inside"])]
			+ " scale2_first_exceeding=%s budget_density=%s" % [
			_density_label(_end_2["first_exceeding"]), _density_label(_budget_density)])
	for row: Array in _phase02_rows():
		print("BUDGET_V2 %s=%s largest_20s=%s largest_races=%s largest_extra_warm=%s" % [row[1],
				BenchResult.number_text(_v2[row[1]]), BenchResult.number_text(_v2_20s[row[1]]),
				BenchResult.number_text(_v2_races[row[1]]), BenchResult.number_text(_v2_extra[row[1]])])
	var unaccounted: int = 0
	for item: Dictionary in _accounting:
		if not item["accounted"]:
			unaccounted += 1
	print("DECISION R9_5 tool_breaches=%d not_accounted_for=%d" % [_accounting.size(), unaccounted])
	_account_r15()
	var open_p01: int = _open(_r15_p01)
	var open_d4: int = _open(_r15_d4)
	print("DECISION R19 d4_p01_composition_breaches=%d not_accounted_for=%d" % [_r15_p01.size(),
			open_p01] + " density_4_scale1_breaches=%d not_accounted_for=%d outcome=%s" % [
			_r15_d4.size(), open_d4, _r15_outcome()])
	_gate()


## R20: the gate of Phase 02 (G6), for the prototype corridor on the reference PC and the exported
## release build only. R17 is checked per run (`_check_record`; any miss is a PROBLEM); R9 items 1
## to 4 here; R19 by `_r15_outcome`; the Phase 02 file (R18) by the comparison tool, whose BREACH
## lines are recorded in COMMANDS.md, not here.
func _gate() -> void:
	var breaches: PackedStringArray = PackedStringArray()
	if _med("baseline", "frame_time_ms.p99") > _unreserved:
		breaches.append("R9.1 baseline")
	if _med("p01_composition", "frame_time_ms.p99") > _unreserved:
		breaches.append("R9.2 p01_composition")
	for scale: float in [1.0, 2.0]:
		for density: float in SWEEP:
			if density <= 4.0 and _med(_sweep_id(density, scale), "frame_time_ms.p99") > _unreserved:
				breaches.append("R9.3 %s" % _sweep_id(density, scale))
	if _med("baseline", "frame_time_ms.mean") > FRAME_MS \
			or _med("baseline", "frame_time_ms.one_percent_low_fps") < 90.0:
		breaches.append("R9.4 baseline")
	if _r15_outcome() != "no_phase01_quantity_grew":
		breaches.append("R19 a Phase 01 quantity grew")
	_gate_breaches = breaches
	print("DECISION R20 gate=%s r9_items_1_to_4_and_r19_breaches=%s (R17: see PROBLEM lines; the" % [
			"blocked" if not breaches.is_empty() else "passed_unless_the_phase02_file_breaches",
			"none" if breaches.is_empty() else ",".join(breaches)]
			+ " Phase 02 file: the comparison tool of R18)")


## R18: the configuration of the race runs at the budget density (`races_d4` in this campaign).
static func _races_bd() -> String:
	return "races_d%s" % _density_text(RACES_BD)


## R7 at one render scale: the points must stop at the first one that exceeds, or at `last`.
func _sweep_end(scale: float, points: PackedFloat64Array, last: float) -> Dictionary:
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
	if exceeding < 0.0 and points[points.size() - 1] != last:
		_problems.append("R7: the sweep at render scale %.1f stopped early" % scale)
	return {"last_inside": last_inside, "first_exceeding": exceeding}


## R22 item 6: the runs of a configuration, the extra warm runs of a close point included.
static func _kinds(id: String) -> PackedStringArray:
	var kinds: PackedStringArray = KINDS.duplicate()
	if CLOSE_POINTS.has(id):
		kinds.append_array(EXTRA_KINDS)
	return kinds


## R22 items 6 and 7: the block-1 warm runs of a configuration (`_warm1` to `_warm3`), the runs that
## decide whether a point is close and the runs that R18 names.
func _block1(id: String) -> Array:
	var runs: Array = []
	for run: Dictionary in _warm[id]:
		if BLOCK1_WARM.has(str(_names[run]).trim_prefix(id + "_")):
			runs.append(run)
	return runs


## R22 item 6: the extra warm runs of a close point (`_warm4` to `_warm9`; none for any other point).
func _extra(id: String) -> Array:
	var runs: Array = []
	for run: Dictionary in _warm[id]:
		if EXTRA_KINDS.has(str(_names[run]).trim_prefix(id + "_")):
			runs.append(run)
	return runs


## R22 item 6: every point judged by R9 items 1 to 3 is close exactly when the median of its block-1
## warm p99 lies from 3.669 to 4.661 ms; a close point is decided by the median of all its warm p99
## (`_med` reads every warm run of a configuration, the extra ones included).
func _check_close_points() -> void:
	var judged: PackedStringArray = ["baseline", "p01_composition"]
	for scale: float in [1.0, 2.0]:
		for density: float in SWEEP:
			if density <= 4.0 and not judged.has(_sweep_id(density, scale)):
				judged.append(_sweep_id(density, scale))
	for id: String in judged:
		var block1: float = BenchStats.median_of(_values(_block1(id), "frame_time_ms.p99"))
		var close: bool = block1 >= CLOSE_LOW_MS and block1 <= CLOSE_HIGH_MS
		if close != CLOSE_POINTS.has(id):
			_problems.append("R22: %s has a block-1 median warm p99 of %.3f ms (close %s), the list says %s"
					% [id, block1, str(close), str(CLOSE_POINTS.has(id))])
		var all: float = _med(id, "frame_time_ms.p99")
		print(("DECISION R22 point=%s block1_median_ms=%.3f close=%s warm_runs=%d median_of_all_ms=%.3f"
				+ " verdict=%s") % [id, block1, str(close), (_warm[id] as Array).size(), all,
				"inside" if all <= _unreserved else "outside"])


## R8: the quantities that Phase 02 adds, [title, path].
static func _phase02_rows() -> Array:
	var rows: Array = [
		["FLOW effects: nodes", "flow_effects.nodes"],
		["FLOW effects: MultiMesh instances of all effects", "flow_effects.instances"],
	]
	for effect: String in EFFECTS:
		rows.append(["FLOW effect `%s`: instances at the end of the run" % effect,
				"flow_effects.effects.%s.instances_at_end" % effect])
	rows.append_array([
		["FLOW effects: MultiMeshes", "phase02_additions.flow_effects.multimeshes"],
		["FLOW effects: mesh surfaces", "phase02_additions.flow_effects.mesh_surfaces"],
		["FLOW effects: distinct materials", "phase02_additions.flow_effects.distinct_materials"],
		["HUD layer: nodes", "phase02_additions.hud_layer.nodes"],
		["HUD feedback (callouts, boost overlay, offscreen markers): nodes",
			"phase02_additions.hud_feedback.nodes"],
		["Cues: nodes (the AudioManager and its voices)", "phase02_additions.audio.nodes"],
		["Cues: voice cap", "audio.voice_cap"],
		["Cues: voices playing at once, highest", "audio.voices_max"],
		["All additions: nodes", "phase02_additions.total.nodes"],
		["All additions: MultiMesh instances", "phase02_additions.total.multimesh_instances"],
		["All additions: mesh surfaces", "phase02_additions.total.mesh_surfaces"],
		["All additions: distinct materials", "phase02_additions.total.distinct_materials"],
	])
	return rows


## R9 item 5: what the comparison tool reports for the Phase 01 file, and the Phase 02 additions of
## the same row.
func _account() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	if budget.has("load_error"):
		_problems.append("Phase 01 budget file: %s" % budget["load_error"])
		return
	for item: Array in ACCOUNTED:
		for run: Dictionary in _warm[item[0]]:
			for bound: Dictionary in BenchCompare.check_budget(run, budget)["rows"]:
				if str(bound["status"]) == "ok":
					continue
				var metric: String = bound["metric"]
				var additions: float = _additions(item[0], item[1], run, metric)
				var rest: float = float(bound["value"]) - additions
				_accounting.append({
					"id": item[0], "run": _names[run], "metric": metric, "limit": float(bound["limit"]),
					"value": float(bound["value"]), "additions": additions, "rest": rest,
					"accounted": is_finite(rest) and rest <= float(bound["limit"]) + 0.0000001,
				})


func _additions(id: String, flow: bool, run: Dictionary, metric: String) -> float:
	if metric == "frame_time_ms.p99":
		return 0.0
	var total: String = "phase02_additions.total."
	if metric == "nodes.count.max":
		return BenchResult.number(run, total + "nodes") + BenchResult.number(run,
				"phase02_additions.hud_layer.nodes") - HUD_SHELL_NODES - BenchResult.number(run,
				"phase02_additions.hud_feedback.nodes")
	if metric.begins_with("composition.") or metric.begins_with("colliders."):
		return BenchResult.number(run, total + metric.get_slice(".", 1), 0.0)
	var hud: float = _hud_growth(metric)
	if not flow:
		return hud
	return _med("baseline", metric) - _med("layers_9_fx", metric) + hud


## The growth of the HUD step from entry 2 to entry 3 (medians of `layers_8_hud` − `layers_7_simulation`).
func _hud_growth(metric: String) -> float:
	return (_med("layers_8_hud", metric) - _med("layers_7_simulation", metric)) - (
			_med2("layers_8_hud", metric) - _med2("layers_7_simulation", metric))


## R15 (COMMANDS.md section 13). Item 2: each tool breach of the Phase 01 file by a warm run of
## `d4_p01_composition`, accounted for exactly as a run of `p01_composition` in R9 item 5. Item 3: each
## tool breach by a warm run of `density_4_scale1`, less the additions measured at density 4 (the FLOW
## race, the FLOW effects and the cues as differences of the medians, and the HUD growth of R9 item 5).
func _account_r15() -> void:
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	if budget.has("load_error"):
		return
	for run: Dictionary in _warm["d4_p01_composition"]:
		for bound: Dictionary in BenchCompare.check_budget(run, budget)["rows"]:
			if str(bound["status"]) != "ok":
				_r15_p01.append(_accounted_item("d4_p01_composition", run, bound,
						_additions("d4_p01_composition", false, run, str(bound["metric"]))))
	# Item 3: the breaches of `density_4_scale1`, run in this campaign.
	for run: Dictionary in _warm.get("density_4_scale1", []):
		for bound: Dictionary in BenchCompare.check_budget(run, budget)["rows"]:
			if str(bound["status"]) == "ok":
				continue
			var metric: String = bound["metric"]
			var parts: Dictionary = _r15_parts(metric)
			var item: Dictionary = _accounted_item("density_4_scale1", run, bound,
					float(parts["race"]) + float(parts["flow_fx"]) + float(parts["cues"])
					+ float(parts["hud"]))
			item.merge(parts)
			_r15_d4.append(item)


## The additions of R15 item 3 for one metric, by item.
func _r15_parts(metric: String) -> Dictionary:
	if metric == "frame_time_ms.p99":
		return {"race": 0.0, "flow_fx": 0.0, "cues": 0.0, "hud": 0.0}
	return {
		"race": _med("d4_layers_9_fx", metric) - _med("d4_p01_composition", metric),
		"flow_fx": _med("d4_layers_10_flow_fx", metric) - _med("d4_layers_9_fx", metric),
		"cues": _med("density_4_scale1", metric) - _med("d4_layers_10_flow_fx", metric),
		"hud": _hud_growth(metric),
	}


func _accounted_item(id: String, run: Dictionary, bound: Dictionary, additions: float) -> Dictionary:
	var rest: float = float(bound["value"]) - additions
	return {
		"id": id, "run": _names[run], "metric": str(bound["metric"]), "limit": float(bound["limit"]),
		"value": float(bound["value"]), "additions": additions, "rest": rest,
		"accounted": is_finite(rest) and rest <= float(bound["limit"]) + 0.0000001,
	}


static func _open(items: Array[Dictionary]) -> int:
	var count: int = 0
	for item: Dictionary in items:
		if not item["accounted"]:
			count += 1
	return count


## R15 item 4: the five rows count as accounted for only if no breach of item 2 or item 3 is open.
func _r15_outcome() -> String:
	if _open(_r15_p01) == 0 and _open(_r15_d4) == 0:
		return "no_phase01_quantity_grew"
	return "breach_stands"


func _tables() -> PackedStringArray:
	var lines: PackedStringArray = [
		"# Tables of task 02-phase02-performance-fix1-2 (the third repair campaign, R22, of the entry 3 addendum)",
		"",
		"Written by `check_runs.gd` from the 140 result files of `bench3/` (exported release build",
		"`builds/perf_phase02_fix3/perf_phase02_fix3.exe`; the 12 runs of rule R19 and the 24 extra warm runs",
		"of the close points of rule R22 among them) and the 4 of `bench3_debug/` (exported debug build",
		"`builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`, the labelled memory source), the warm",
		"result files of entry 2 in `../01-performance-baseline/bench/`, `step_cost3.log` of this folder and",
		"the `step_cost.log` of Phase 01. Those of the earlier repair campaigns stay in",
		"`../02-phase02-performance-fix1-1/tables.md` and `tables2.md`. Do not edit by hand. Each warm cell is",
		"`median (min–max)` of the warm runs of one configuration (nearest rank, so a measured value; nine runs",
		"for each close point of R22, three for every other configuration); cold runs stand in tables of their",
		"own; the only numbers of the editor binary are those of the table labelled \"headless editor binary\".",
		"MiB = bytes / 1048576. The unreserved share in force is %.3f ms (rules R3 and R6)." % _unreserved,
	]
	_hardware_table(lines)
	_baseline_table(lines)
	_flow_tables(lines)
	_decision_table(lines)
	_layer_tables(lines)
	_quality_table(lines)
	_resolution_table(lines)
	_sweep_tables(lines)
	_cold_table(lines)
	_budget_tables(lines)
	_race_tables(lines)
	_debug_tables(lines)
	_hitch_table(lines)
	_hazard_table(lines)
	_simulation_tables(lines)
	_entry2_tables(lines)
	return lines


func _hardware_table(lines: PackedStringArray) -> void:
	var first: Dictionary = (_warm["baseline"] as Array)[0]
	var counts: Dictionary = {"release": 0, "debug": 0, "small": 0}
	for result: Dictionary in _all:
		var build: String = BenchResult.text(result, "context.engine_build_type")
		if counts.has(build):
			counts[build] = int(counts[build]) + 1
		if _size_text(BenchResult.lookup(result, "context.root_viewport_size")) == "1280x720":
			counts["small"] = int(counts["small"]) + 1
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
		["Display", "%s at %s Hz" % [_size_text(BenchResult.lookup(first, "context.screen_size")),
				BenchResult.text(first, "context.screen_refresh_hz")],
				"`context.screen_size`, `context.screen_refresh_hz`"],
		["Godot version and build type, exported release build (%d files)" % counts["release"],
				"%s; build type `release`; `OS.is_debug_build()` false; editor build false" % ENGINE,
				"`context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build`"],
		["Godot version and build type, exported debug build (%d files)" % counts["debug"],
				"%s; build type `debug`; `OS.is_debug_build()` true; editor build false" % ENGINE,
				"the same four paths"],
		["Renderer and driver", "%s on %s, API %s" % [BenchResult.text(first, "context.rendering_method"),
				BenchResult.text(first, "context.rendering_driver"),
				BenchResult.text(first, "context.gpu_api_version")],
				"`context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version`"],
		["Audio driver of the cues", BenchResult.text(first, "audio.driver"), "`audio.driver`"],
		["Resolution", "root viewport and window 1920x1080, windowed; 1280x720 in the %d `res_720p` runs"
				% counts["small"], "`context.root_viewport_size`, `context.window_size`, `context.window_mode`"],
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
			"recorded as \"%s\"" % BenchResult.text(first, "network.status")])))


func _flow_tables(lines: PackedStringArray) -> void:
	var slots: String = "racers 0 / 1 / 2 / 3"
	_header(lines, "FLOW events per racer and the end of the simulation, `baseline` and the race runs",
			PackedStringArray(["Run", "Build", "Measured s", "FLOW grants (%s)" % slots,
			"Perfect actions", "Powerstep qualified", "Mini-turbos", "Boosts", "Overdrives",
			"Hits", "Falls", "Hash tick", "End state hash"]))
	for id: String in ["baseline", "races", "races_debug"]:
		for run: Dictionary in _race_runs(id):
			var cells: PackedStringArray = ["`%s`" % _names[run],
					BenchResult.text(run, "context.engine_build_type"),
					"%.3f" % BenchResult.number(run, "measured.seconds")]
			for count: String in FLOW_COUNTS:
				var per: PackedStringArray = PackedStringArray()
				for slot: int in 4:
					per.append("%d" % roundi(BenchResult.number(run, "flow.per_racer.%d.run.%s" % [slot,
							count])))
				cells.append(" / ".join(per))
			cells.append_array(PackedStringArray([
					"%d" % roundi(BenchResult.number(run, "simulation.hits")),
					"%d" % roundi(BenchResult.number(run, "simulation.falls")),
					"%d" % roundi(BenchResult.number(run, "simulation.hash_tick")),
					"`%s`" % BenchResult.text(run, "simulation.state_hash")]))
			lines.append(_row(cells))
	_header(lines, "End state hash by configuration (every run with the simulation on, cold and warm)",
			PackedStringArray(["Configuration", "Preset", "Runs", "Hash tick", "Distinct end hashes",
			"End state hash"]))
	for config: Dictionary in _configs:
		if not config["sim"]:
			continue
		var runs: Array = _race_runs(config["id"])
		var hashes: Dictionary = {}
		var ticks: Dictionary = {}
		for run: Dictionary in runs:
			hashes[BenchResult.text(run, "simulation.state_hash")] = true
			ticks["%d" % roundi(BenchResult.number(run, "simulation.hash_tick"))] = true
		var hash_texts: PackedStringArray = PackedStringArray()
		for key: Variant in hashes.keys():
			hash_texts.append("`%s`" % key)
		lines.append(_row(PackedStringArray(["`%s`" % config["id"], "`%s`" % config["preset"],
				str(runs.size()), ", ".join(PackedStringArray(ticks.keys())), str(hashes.size()),
				", ".join(hash_texts)])))
	var with_fx: Array = []
	var with_audio: Array = []
	for config: Dictionary in _configs:
		if config["flow_fx"]:
			with_fx.append_array(_race_runs(config["id"]))
		if config["audio"]:
			with_audio.append(config)
	_header(lines, "The FLOW effects at their caps (all %d runs with the FLOW effects on, both builds)"
			% with_fx.size(), PackedStringArray(["Effect", "Cap per racer", "Instances at build",
			"Instances at the end of the run", "Drawn at once, all racers: highest of any run",
			"Constant in every run"]))
	for effect: String in EFFECTS:
		var path: String = "flow_effects.effects.%s." % effect
		lines.append(_row(PackedStringArray(["`%s`" % effect,
				_range(_values(with_fx, path + "cap_per_racer"), "%.0f"),
				_range(_values(with_fx, path + "instances_at_build"), "%.0f"),
				_range(_values(with_fx, path + "instances_at_end"), "%.0f"),
				"%.0f" % _high(_values(with_fx, path + "drawn_max_all_racers")), "yes"])))
	lines.append(_row(PackedStringArray(["All effects (`flow_effects.instances`, nodes `flow_effects.nodes`)",
			"–", _range(_values(with_fx, "flow_effects.instances"), "%.0f"),
			_range(_values(with_fx, "flow_effects.instances"), "%.0f"),
			"nodes %s" % _range(_values(with_fx, "flow_effects.nodes"), "%.0f"), "yes"])))
	_header(lines, "The cues (every configuration with the cues on, cold and warm runs, both builds)",
			PackedStringArray(["Configuration", "Runs", "Driver", "Voice cap", "Voices at once: highest",
			"Cues played", "Cues dropped: highest"]))
	for config: Dictionary in with_audio:
		var runs: Array = _race_runs(config["id"])
		var drivers: Dictionary = {}
		for run: Dictionary in runs:
			drivers[BenchResult.text(run, "audio.driver")] = true
		lines.append(_row(PackedStringArray(["`%s`" % config["id"], str(runs.size()),
				", ".join(PackedStringArray(drivers.keys())), _range(_values(runs, "audio.voice_cap"), "%.0f"),
				"%.0f" % _high(_values(runs, "audio.voices_max")),
				_range(_values(runs, "audio.cues_played"), "%.0f"),
				"%.0f" % _high(_values(runs, "audio.cues_dropped"))])))
	_header(lines, "Census of the Phase 02 additions, warm runs (`phase02_additions`)", PackedStringArray([
			"Configuration", "Part", "Nodes", "MultiMeshes", "MultiMesh instances", "Mesh surfaces",
			"Distinct materials"]))
	for id: String in ["p01_composition", "layers_8_hud", "layers_9_fx", "layers_10_flow_fx", "baseline"]:
		for part: String in CENSUS_PARTS:
			var cells: PackedStringArray = ["`%s`" % id, "`%s`" % part]
			for field: String in ["nodes", "multimeshes", "multimesh_instances", "mesh_surfaces",
					"distinct_materials"]:
				cells.append(_range(_values(_warm[id], "phase02_additions.%s.%s" % [part, field]), "%.0f"))
			lines.append(_row(cells))


func _decision_table(lines: PackedStringArray) -> void:
	_header(lines, "The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build",
			PackedStringArray(["Rule", "What it judges", "Measured", "Outcome"]))
	var profiles: String = "`high` %.3f ms, `medium` %.3f ms, `low` %.3f ms" % [
			_med("baseline", "frame_time_ms.p99"), _med("quality_medium", "frame_time_ms.p99"),
			_med("quality_low", "frame_time_ms.p99")]
	lines.append(_row(PackedStringArray(["R5", "The highest profile whose median warm p99 is at most the unreserved share",
			profiles, "recommended profile `%s`; the sweep runs on it" % _recommended])))
	var outcome: String = (
			"at most %.3f ms: the reserved share of A-053 stands; the unreserved share in force stays %.3f ms; %.3f ms of the share stay an unverified reserve"
			% [A041_SHARE_MS, _unreserved, _share - _cost])
	if _cost > A041_SHARE_MS:
		outcome = "above %.3f ms: the reserved share is raised to %.3f ms" % [A041_SHARE_MS, _share]
	lines.append(_row(PackedStringArray(["R6", "The cost of the reserved items with FLOW: median warm p99 of `baseline` minus `layers_5_train`",
			"%.3f ms (bound from the spreads %.3f ms)" % [_cost, _bound], outcome])))
	for scale: float in [1.0, 2.0]:
		var end: Dictionary = _end_1 if scale == 1.0 else _end_2
		var last: float = SWEEP[SWEEP.size() - 1]
		var measured: String = "density %s: %.3f ms" % [_density_label(last),
				_med(_sweep_id(last, scale), "frame_time_ms.p99")]
		var result_text: String = "every point inside, up to density %s, the last density run at render scale 2.0" % (
				_density_label(last))
		if float(end["first_exceeding"]) > 0.0:
			var inside: float = end["last_inside"]
			measured = "density %s: %.3f ms inside; density %s: %.3f ms" % [_density_label(inside),
					_med(_sweep_id(inside, scale), "frame_time_ms.p99"),
					_density_label(end["first_exceeding"]),
					_med(_sweep_id(end["first_exceeding"], scale), "frame_time_ms.p99")]
			result_text = "the sweep at render scale %.1f ends at density %s, the first point that exceeds" % [
					scale, _density_label(end["first_exceeding"])]
		lines.append(_row(PackedStringArray(["R7, render scale %.1f" % scale,
				"Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share",
				measured, result_text])))
	lines.append(_row(PackedStringArray(["R7, budget density", "The highest density at which it and every lower point stay inside at both render scales",
			"render scale 1.0 up to %s, render scale 2.0 up to %s" % [_density_label(_end_1["last_inside"]),
			_density_label(_end_2["last_inside"])], "**budget density %s**" % _density_label(_budget_density)])))
	for id: String in CLOSE_POINTS:
		var block1: float = BenchStats.median_of(_values(_block1(id), "frame_time_ms.p99"))
		lines.append(_row(PackedStringArray(["R22 (6), `%s`" % id,
				"A close point (block-1 median warm p99 from %.3f to %.3f ms) is decided by the median of all its nine warm p99 values"
				% [CLOSE_LOW_MS, CLOSE_HIGH_MS],
				"block 1: %.3f ms; all nine: %s" % [block1, _cell(id, "frame_time_ms.p99", "%.3f")],
				_against(_med(id, "frame_time_ms.p99"))])))
	for item: Array in [["R9 (1)", "baseline"], ["R9 (2)", "p01_composition"]]:
		var p99: float = _med(item[1], "frame_time_ms.p99")
		lines.append(_row(PackedStringArray([item[0], "`%s` stays inside the unreserved share" % item[1],
				"%.3f ms" % p99, "inside" if p99 <= _unreserved else "**breach**"])))
	var worst: float = 0.0
	for density: float in SWEEP:
		if density <= 4.0:
			for scale: float in [1.0, 2.0]:
				worst = maxf(worst, _med(_sweep_id(density, scale), "frame_time_ms.p99"))
	lines.append(_row(PackedStringArray(["R9 (3)", "Every sweep point at density 4 or below stays inside at both render scales",
			"highest median %.3f ms" % worst, "inside" if worst <= _unreserved else "**breach**"])))
	var mean: float = _med("baseline", "frame_time_ms.mean")
	var low: float = _med("baseline", "frame_time_ms.one_percent_low_fps")
	lines.append(_row(PackedStringArray(["R9 (4)",
			"`baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians",
			"mean %.4f ms, 1 %% low %.2f FPS" % [mean, low],
			("inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target"
			if mean <= FRAME_MS and low >= 90.0 else "**breach**")])))
	var unaccounted: int = 0
	for item: Dictionary in _accounting:
		if not item["accounted"]:
			unaccounted += 1
	lines.append(_row(PackedStringArray(["R9 (5)", "Tool breaches of `budget_phase01_stress_corridor.json` by the warm runs of `p01_composition`, `baseline` and `density_4_scale1`, less the Phase 02 additions of the same row measured at density 1 (generated beside R19 by the unchanged method; the verdict is that of R19, item 4)",
			"%d breaches reported by the tool; %d not accounted for" % [_accounting.size(), unaccounted],
			"every breach accounted for by the additions" if unaccounted == 0 else "**breach of a Phase 01 quantity**"])))
	var r15_outcome: String = "**a breach of a Phase 01 quantity stands**"
	if _r15_outcome() == "no_phase01_quantity_grew" and not _warm.has("density_4_scale1"):
		# Session 9 (display only; the verdict is `_r15_outcome`): this campaign has no
		# `density_4_scale1`, so only item 2 has runs to judge.
		r15_outcome = "item 2: no Phase 01 quantity of the Phase 01 composition grew at density 4 (every breach accounted for); item 3: no run to judge"
	elif _r15_outcome() == "no_phase01_quantity_grew":
		r15_outcome = (
				"no Phase 01 quantity grew at density 4: the %d rows of R9 (5) not accounted for are the per-frame cost of the Phase 02 items at density 4, accounted for by the additions measured there"
				% unaccounted)
	lines.append(_row(PackedStringArray(["R19 (section 3; replaces R9 (5))", "The Phase 01 composition at density 4 against `budget_phase01_stress_corridor.json`, as `p01_composition` in R9 (5) (item 2), and the breaches of `density_4_scale1` less the additions measured at density 4 (item 3)",
			"`d4_p01_composition`: %d breaches reported by the tool, %d not accounted for; `density_4_scale1`: %d breaches reported by the tool, %d not accounted for by the additions measured at density 4"
			% [_r15_p01.size(), _open(_r15_p01), _r15_d4.size(), _open(_r15_d4)], r15_outcome])))
	lines.append(_row(PackedStringArray(["R17", "Every FLOW effect drawn at what the four racers can show at once, inside the measured interval, in every run with the FLOW effects on",
			"checked per run (a miss stops the tables)", "every effect at its cap in every such run"])))
	lines.append(_row(PackedStringArray(["R20", "The performance regression gate of Phase 02 (G6): R17, R9 (1) to (4), R19 and the Phase 02 file (R18, comparison tool)",
			"breaches: %s" % ("none" if _gate_breaches.is_empty() else ", ".join(_gate_breaches)),
			"**blocked**" if not _gate_breaches.is_empty()
			else "passed for this table; the Phase 02 file is judged by the comparison tool"])))
	var nodes: float = 0.0
	for run: Dictionary in _race_runs("races"):
		for key: String in ["node_count_max", "node_count_last"]:
			nodes = maxf(nodes, absf(BenchResult.number(run, "races.growth_first_to_last_complete." + key)))
	lines.append(_row(PackedStringArray(["R10, release", "Node growth from the first to the last complete race, largest of the four runs",
			"%d nodes" % roundi(nodes), "inside %d nodes" % roundi(NODE_TOLERANCE) if nodes <= NODE_TOLERANCE
			else "**beyond the tolerance**"])))
	var growth: PackedFloat64Array = _values(_race_runs("races_debug"),
			"races.growth_first_to_last_complete.static_memory_bytes_last")
	lines.append(_row(PackedStringArray(["R10, debug build (KI-061)", "Static memory growth from the first to the last complete race (last snapshot), read directly, against 4 MiB",
			"%s to %s bytes in the four runs (entry 2: %s bytes)" % [_grouped(_low(growth)), _grouped(_high(growth)),
			_grouped(ENTRY2_STATIC_GROWTH)], "inside 4 MiB" if _high(growth) <= STATIC_TOLERANCE_BYTES
			else "**beyond 4 MiB**"])))


func _layer_tables(lines: PackedStringArray) -> void:
	var ids: PackedStringArray = PackedStringArray()
	for step: Array in LAYER_STEPS:
		ids.append(step[0])
	ids.append("baseline")
	_header(lines, "Layer by layer, warm runs, exported release build", PackedStringArray([
			"Configuration", "Layers", "Simulation", "HUD", "FLOW effects", "Cues", "Nodes built",
			"Warm runs", "Frame mean ms", "p99 ms", "1 % low FPS", "Render CPU ms", "Render GPU ms",
			"Draw calls", "Primitives", "Objects in frame"]))
	for id: String in ids:
		var first: Dictionary = (_warm[id] as Array)[0]
		lines.append(_row(PackedStringArray(["`%s`" % id, "`%s`" % BenchResult.layers_text(first),
				BenchResult.text(first, "context.simulation"), BenchResult.text(first, "context.hud"),
				BenchResult.text(first, "context.flow_fx"), BenchResult.text(first, "context.audio"),
				"%d" % roundi(BenchResult.number(first, "composition.nodes")),
				str((_warm[id] as Array).size()), _cell(id, "frame_time_ms.mean", "%.4f"),
				_cell(id, "frame_time_ms.p99", "%.3f"), _cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
				_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
				_cell(id, "render_counts.draw_calls.mean", "%.0f"),
				_cell(id, "render_counts.primitives.mean", "%.0f"),
				_cell(id, "render_counts.objects.mean", "%.0f")])))
	var columns: Array = [["frame_time_ms.mean", "%.4f"], ["frame_time_ms.p99", "%.3f"],
			["render_cpu_ms.mean", "%.4f"], ["render_gpu_ms.mean", "%.4f"],
			["render_counts.draw_calls.mean", "%.0f"], ["render_counts.primitives.mean", "%.0f"],
			["render_counts.objects.mean", "%.0f"], ["nodes.count.max", "%.0f"],
			["memory.video_bytes.max", "%.0f"]]
	_header(lines, "What each step adds (differences of the medians above), exported release build",
			PackedStringArray(["Step", "Frame mean ms", "p99 ms", "Render CPU ms", "Render GPU ms",
			"Draw calls", "Primitives", "Objects in frame", "Nodes", "Video memory bytes"]))
	var names: PackedStringArray = ["+ `facades`", "+ `crowd`", "+ `skyline`", "+ `train`",
			"+ `racers` (on the kinematic stand-in)", "+ the simulation (the FLOW race of four)",
			"+ the HUD (its FLOW panel fed)", "+ `fx` (the capped effects of Phase 01)",
			"+ the FLOW effects", "+ the cues (= `baseline`)"]
	for index: int in range(1, ids.size()):
		var cells: PackedStringArray = [names[index - 1]]
		for column: Array in columns:
			cells.append(_signed(_med(ids[index], column[0]) - _med(ids[index - 1], column[0]), column[1]))
		lines.append(_row(cells))
	var items: Array = [
		["The four placeholder racers (on the kinematic stand-in)", "layers_6_racers", "layers_5_train"],
		["The simulation with FLOW (the race of four, stepped)", "layers_7_simulation", "layers_6_racers"],
		["The HUD of this commit", "layers_8_hud", "layers_7_simulation"],
		["The capped effects of Phase 01", "layers_9_fx", "layers_8_hud"],
		["The FLOW effects", "layers_10_flow_fx", "layers_9_fx"],
		["The cues", "baseline", "layers_10_flow_fx"],
		["**All reserved items (R6)**", "baseline", "layers_5_train"],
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
			"Render CPU ms", "Render GPU ms", "Draw calls", "Primitives", "Video memory MiB"]))
	for profile: Array in [["`high`", "baseline"], ["`medium`", "quality_medium"],
			["`low` (the labelled proxy for the lower-spec target, on the reference PC)", "quality_low"]]:
		var id: String = profile[1]
		lines.append(_row(PackedStringArray([profile[0], "`%s`" % id, str((_warm[id] as Array).size()),
				_cell(id, "frame_time_ms.mean", "%.4f"), _cell(id, "frame_time_ms.median", "%.3f"),
				_cell(id, "frame_time_ms.p95", "%.3f"), _cell(id, "frame_time_ms.p99", "%.3f"),
				_against(_med(id, "frame_time_ms.p99")), _cell(id, "frame_time_ms.max", "%.3f"),
				_cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
				_cell(id, "frame_time_ms.hitches_over_33_ms", "%.0f"),
				_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
				_cell(id, "render_counts.draw_calls.mean", "%.0f"),
				_cell(id, "render_counts.primitives.mean", "%.0f"),
				_cell(id, "memory.video_bytes.max", "%.1f", MIB)])))


func _resolution_table(lines: PackedStringArray) -> void:
	_header(lines, "1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build",
			PackedStringArray(["Root viewport and render scale", "3D pixels", "Configuration", "Warm runs",
			"Frame mean ms", "p99 ms", "1 % low FPS", "Render CPU ms", "Render GPU ms", "Video memory MiB"]))
	for item: Array in [["1280x720, render scale 1.0", "res_720p"], ["1920x1080, render scale 1.0", "baseline"],
			["1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware)", "density_1_scale2"]]:
		var id: String = item[1]
		var size: Variant = BenchResult.lookup((_warm[id] as Array)[0], "context.render_3d_size")
		var pixels: int = int((size as Array)[0]) * int((size as Array)[1]) if size is Array else 0
		lines.append(_row(PackedStringArray([item[0], "%s = %s" % [_size_text(size), _grouped(pixels)],
				"`%s`" % id, str((_warm[id] as Array).size()), _cell(id, "frame_time_ms.mean", "%.4f"),
				_cell(id, "frame_time_ms.p99", "%.3f"), _cell(id, "frame_time_ms.one_percent_low_fps", "%.2f"),
				_cell(id, "render_cpu_ms.mean", "%.4f"), _cell(id, "render_gpu_ms.mean", "%.4f"),
				_cell(id, "memory.video_bytes.max", "%.1f", MIB)])))


func _sweep_tables(lines: PackedStringArray) -> void:
	_header(lines, "Density sweep (R7): median warm p99, exported release build", PackedStringArray([
			"Density", "p99 ms at render scale 1.0", "p99 ms at render scale 2.0 (GPU-load proxy)",
			"Inside %.3f ms at both" % _unreserved]))
	for density: float in SWEEP:
		var at_1: float = _med(_sweep_id(density, 1.0), "frame_time_ms.p99")
		var at_2: float = _med(_sweep_id(density, 2.0), "frame_time_ms.p99")
		lines.append(_row(PackedStringArray([_density_label(density),
				_cell(_sweep_id(density, 1.0), "frame_time_ms.p99", "%.3f"),
				_cell(_sweep_id(density, 2.0), "frame_time_ms.p99", "%.3f"),
				"**yes**" if at_1 <= _unreserved and at_2 <= _unreserved else "no"])))
	for scale: float in [1.0, 2.0]:
		_header(lines, "Density sweep at render scale %.1f%s, warm runs, exported release build" % [scale,
				" (GPU-load proxy)" if scale == 2.0 else ""], PackedStringArray(["Density", "Configuration",
				"p99 ms", "Against %.3f ms" % _unreserved, "Frame mean ms", "Render CPU ms",
				"Render GPU ms", "Draw calls", "Primitives", "Objects in frame", "Nodes", "Video memory MiB"]))
		for density: float in SWEEP:
			var id: String = _sweep_id(density, scale)
			lines.append(_row(PackedStringArray([_density_label(density), "`%s`" % id,
					_cell(id, "frame_time_ms.p99", "%.3f"), _against(_med(id, "frame_time_ms.p99")),
					_cell(id, "frame_time_ms.mean", "%.4f"), _cell(id, "render_cpu_ms.mean", "%.4f"),
					_cell(id, "render_gpu_ms.mean", "%.4f"), _cell(id, "render_counts.draw_calls.mean", "%.0f"),
					_cell(id, "render_counts.primitives.mean", "%.0f"),
					_cell(id, "render_counts.objects.mean", "%.0f"), _cell(id, "nodes.count.max", "%.0f"),
					_cell(id, "memory.video_bytes.max", "%.1f", MIB)])))


func _cold_table(lines: PackedStringArray) -> void:
	_header(lines, "Cold runs, separately, exported release build (one per configuration, before its warm runs)",
			PackedStringArray(["Configuration", "Scene ready ms: cold / warm median",
			"First frame ms: cold / warm median", "Worst warm-up frame ms: cold / warm median",
			"Pipeline compilations before the measured interval: cold / warm median",
			"Compilations inside the measured interval: cold", "Cold frame mean ms", "Cold p99 ms",
			"Cold max ms", "Cold hitches over 33 ms"]))
	var pairs: Array = [["startup.time_to_scene_ready_ms", "%.0f"], ["startup.first_frame_ms", "%.1f"],
			["startup.worst_warmup_frame_ms", "%.1f"], ["pipeline_compilations.during_warmup.total", "%.0f"]]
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
		cells.append("%.0f" % BenchResult.number(cold, "frame_time_ms.hitches_over_33_ms"))
		lines.append(_row(cells))


func _budget_tables(lines: PackedStringArray) -> void:
	_header(lines, "R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row",
			PackedStringArray(["Run", "Limit", "Limit value", "Value", "Phase 02 additions of the row",
			"Value − additions", "Accounted for"]))
	for item: Dictionary in _accounting:
		var metric: String = item["metric"]
		lines.append(_row(PackedStringArray(["`%s`" % item["run"], "`%s`" % metric,
				_shown(item["limit"], metric), _shown(item["value"], metric),
				_added(item["additions"], metric), _shown(item["rest"], metric),
				"yes" if item["accounted"] else "**no**"])))
	_r15_tables(lines)
	var at_1: String = _sweep_id(_budget_density, 1.0)
	var at_2: String = _sweep_id(_budget_density, 2.0)
	_header(lines, "The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density %s"
			% _density_label(_budget_density), PackedStringArray(["Quantity", "Path in the result",
			"First measured budget: largest of the nine warm runs of `%s`, `%s` and `%s`" % [at_1, at_2,
			_races_bd()],
			"Largest of the six 20 s runs", "Largest of the three race runs (330 s)",
			"Largest of the extra warm runs of a close point at the budget density (R22, beside)",
			"`baseline` (density 1)", "`races` (density 1)", "The same in every warm run of the sweep"]))
	for row: Array in _phase02_rows():
		var path: String = row[1]
		var same: bool = true
		for density: float in SWEEP:
			for scale: float in [1.0, 2.0]:
				for value: float in _values(_warm[_sweep_id(density, scale)], path):
					if value != _v2[path]:
						same = false
		lines.append(_row(PackedStringArray([row[0], "`%s`" % path, "%.0f" % _v2[path],
				"%.0f" % _v2_20s[path], "%.0f" % _v2_races[path],
				"%.0f" % _v2_extra[path] if is_finite(float(_v2_extra[path])) else "none",
				_range(_values(_warm["baseline"], path), "%.0f"),
				_range(_values(_warm["races"], path), "%.0f"), "yes" if same else "no"])))
	var checks: Array = []
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	var targets: Dictionary = BenchCompare.load_budget(TARGETS_09)
	var phase02: Dictionary = BenchCompare.load_budget(PHASE02_BUDGET)
	# R12 (b) and R19 item 2: the Phase 01 file on the Phase 01 composition at density 1 and 4 and on
	# `baseline` and on density 4 of the FLOW corridor at both render scales (every warm run, R22 item 7).
	for id: String in ["p01_composition", "d4_p01_composition", "baseline", "density_4_scale1",
			"density_4_scale2"]:
		checks.append(["`%s` warm runs" % id, id, budget, "`budget_phase01_stress_corridor.json`"])
	checks.append(["`baseline` warm runs", "baseline", targets, "`budget_09_reference_targets.json`"])
	if not phase02.has("load_error"):
		# R18 (R12 (d) widened): the file on the warm runs of `baseline`, of the budget density and of
		# both race configurations.
		for id: String in ["baseline", at_1, at_2, "races", _races_bd()]:
			checks.append(["`%s` warm runs" % id, id, phase02, "`budget_phase02_flow_additions.json`"])
	_header(lines, "Runs against the budget files (the tool's own verdict), exported release build",
			PackedStringArray(["Runs", "Budget file", "Runs checked", "Runs inside every limit",
			"Limits breached"]))
	for check: Array in checks:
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


## The tables of R15 (COMMANDS.md section 13), beside the table of R9 item 5.
func _r15_tables(lines: PackedStringArray) -> void:
	_header(lines, "R19 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5",
			PackedStringArray(["Run", "Limit", "Limit value", "Value", "Phase 02 additions of the row",
			"Value − additions", "Accounted for"]))
	for item: Dictionary in _r15_p01:
		var metric: String = item["metric"]
		lines.append(_row(PackedStringArray(["`%s`" % item["run"], "`%s`" % metric,
				_shown(item["limit"], metric), _shown(item["value"], metric),
				_added(item["additions"], metric), _shown(item["rest"], metric),
				"yes" if item["accounted"] else "**no**"])))
	_header(lines, "R19 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4",
			PackedStringArray(["Run", "Limit", "Limit value", "Value",
			"FLOW race with its FLOW panel fed (`d4_layers_9_fx` − `d4_p01_composition`)",
			"FLOW effects (`d4_layers_10_flow_fx` − `d4_layers_9_fx`)",
			"Cues (`density_4_scale1` − `d4_layers_10_flow_fx`)", "HUD growth (R9 item 5)",
			"Additions at density 4", "Value − additions", "Accounted for"]))
	for item: Dictionary in _r15_d4:
		var metric: String = item["metric"]
		lines.append(_row(PackedStringArray(["`%s`" % item["run"], "`%s`" % metric,
				_shown(item["limit"], metric), _shown(item["value"], metric),
				_added(item["race"], metric), _added(item["flow_fx"], metric),
				_added(item["cues"], metric), _added(item["hud"], metric),
				_added(item["additions"], metric), _shown(item["rest"], metric),
				"yes" if item["accounted"] else "**no**"])))
	var rows: Array = [
		["The FLOW race with its FLOW panel fed", "layers_9_fx", "p01_composition", "d4_layers_9_fx",
			"d4_p01_composition"],
		["The FLOW effects", "layers_10_flow_fx", "layers_9_fx", "d4_layers_10_flow_fx", "d4_layers_9_fx"],
		["The cues", "baseline", "layers_10_flow_fx", "density_4_scale1", "d4_layers_10_flow_fx"],
		["All Phase 02 items of the FLOW corridor", "baseline", "p01_composition", "density_4_scale1",
			"d4_p01_composition"],
	]
	var metrics: Array = [
		["Primitives", "render_counts.primitives.mean", "%.0f"],
		["Objects in frame", "render_counts.objects.mean", "%.0f"],
		["Draw calls", "render_counts.draw_calls.mean", "%.0f"],
		["Highest draw calls", "render_counts.draw_calls.max", "%.0f"],
		["Highest primitives", "render_counts.primitives.max", "%.0f"],
		["p99 ms", "frame_time_ms.p99", "%.3f"],
		["Frame mean ms", "frame_time_ms.mean", "%.4f"],
	]
	var titles: PackedStringArray = ["Item", "Medians compared at density 1", "Medians compared at density 4"]
	for metric: Array in metrics:
		titles.append("%s: density 1 / density 4" % metric[0])
	_header(lines, "What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build",
			titles)
	for row: Array in rows:
		var cells: PackedStringArray = ["%s" % row[0], "`%s` − `%s`" % [row[1], row[2]],
				"`%s` − `%s`" % [row[3], row[4]]]
		for metric: Array in metrics:
			# A density-4 cell needs both configurations (both were run in this campaign).
			var at_4: String = "not run"
			if _warm.has(row[3]) and _warm.has(row[4]):
				at_4 = _signed(_med(row[3], metric[1]) - _med(row[4], metric[1]), metric[2])
			cells.append("%s / %s" % [
					_signed(_med(row[1], metric[1]) - _med(row[2], metric[1]), metric[2]), at_4])
		lines.append(_row(cells))
	var cells_p01: PackedStringArray = ["The Phase 01 composition from entry 2 to entry 3",
			"`p01_composition` − entry 2 `baseline`", "`d4_p01_composition` − entry 2 `density_4_scale1`"]
	for metric: Array in metrics:
		cells_p01.append("%s / %s" % [
				_signed(_med("p01_composition", metric[1]) - _med2("baseline", metric[1]), metric[2]),
				_signed(_med("d4_p01_composition", metric[1]) - _med2("density_4_scale1", metric[1]),
				metric[2])])
	lines.append(_row(cells_p01))
	_header(lines, "The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds",
			PackedStringArray(["Configuration", "Density", "Warm runs", "Frame mean ms", "p99 ms",
			"Render CPU ms", "Render GPU ms", "Draw calls", "Highest draw calls", "Primitives",
			"Highest primitives", "Objects in frame", "Nodes", "Video memory MiB"]))
	var shown: Array = [
		["`p01_composition`", "p01_composition", 1, false], ["`layers_9_fx`", "layers_9_fx", 1, false],
		["`layers_10_flow_fx`", "layers_10_flow_fx", 1, false], ["`baseline`", "baseline", 1, false],
		["entry 2 `baseline`", "baseline", 1, true],
		["`d4_p01_composition`", "d4_p01_composition", 4, false],
		["`d4_layers_9_fx`", "d4_layers_9_fx", 4, false],
		["`d4_layers_10_flow_fx`", "d4_layers_10_flow_fx", 4, false],
		["`density_4_scale1`", "density_4_scale1", 4, false],
		["entry 2 `density_4_scale1`", "density_4_scale1", 4, true],
	]
	for item: Array in shown:
		var runs: Array = _entry2[item[1]] if item[3] else _warm[item[1]]
		var cells: PackedStringArray = [item[0], str(item[2]), str(runs.size())]
		for column: Array in [["frame_time_ms.mean", "%.4f", 1.0], ["frame_time_ms.p99", "%.3f", 1.0],
				["render_cpu_ms.mean", "%.4f", 1.0], ["render_gpu_ms.mean", "%.4f", 1.0],
				["render_counts.draw_calls.mean", "%.0f", 1.0], ["render_counts.draw_calls.max", "%.0f", 1.0],
				["render_counts.primitives.mean", "%.0f", 1.0], ["render_counts.primitives.max", "%.0f", 1.0],
				["render_counts.objects.mean", "%.0f", 1.0], ["nodes.count.max", "%.0f", 1.0],
				["memory.video_bytes.max", "%.1f", MIB]]:
			cells.append(_spread(_values(runs, column[0], column[2]), column[1]))
		lines.append(_row(cells))


static func _amount(value: float, memory: bool) -> String:
	return _grouped(value) if memory else _signed(value, "%.0f")


## A value of an accounting row: a frame time in ms with three decimals, anything else grouped.
## (Session 4 of the repair: the p99 rows had printed 4.305 ms as "4"; no verdict changes.)
static func _shown(value: float, metric: String) -> String:
	return "%.3f" % value if metric.begins_with("frame_time_ms.") else _grouped(value)


## An addition of an accounting row: a frame time in ms, memory in bytes, a count signed.
static func _added(value: float, metric: String) -> String:
	if metric.begins_with("frame_time_ms."):
		return _signed(value, "%.3f")
	return _amount(value, metric.begins_with("memory."))


func _race_tables(lines: PackedStringArray) -> void:
	var build: String = "exported release build"
	for part: Array in [["warm runs", _warm["races"]], ["cold run", [_cold["races"]]]]:
		var runs: Array = part[1]
		_header(lines, "Race runs, whole run, %s, %s" % [part[0], build], PackedStringArray(["Run", "Frames",
				"Races noted", "Complete races", "Frame mean ms", "p99 ms", "Max ms", "Hitches over 33 ms",
				"Hitches over 50 ms", "Scene ready ms", "Start-up first frame ms",
				"Ticks stepped after the interval"]))
		for run: Dictionary in runs:
			lines.append(_row(PackedStringArray(["`%s`" % _names[run],
					"%d" % roundi(BenchResult.number(run, "frame_time_ms.samples")),
					"%d" % roundi(BenchResult.number(run, "races.noted")),
					"%d" % roundi(BenchResult.number(run, "races.complete")),
					"%.4f" % BenchResult.number(run, "frame_time_ms.mean"),
					"%.3f" % BenchResult.number(run, "frame_time_ms.p99"),
					"%.3f" % BenchResult.number(run, "frame_time_ms.max"),
					"%d" % roundi(BenchResult.number(run, "frame_time_ms.hitches_over_33_ms")),
					"%d" % roundi(BenchResult.number(run, "frame_time_ms.hitches_over_50_ms")),
					"%d" % roundi(BenchResult.number(run, "startup.time_to_scene_ready_ms")),
					"%.3f" % BenchResult.number(run, "startup.first_frame_ms"),
					"%d" % roundi(BenchResult.number(run, "simulation.ticks_after_interval"))])))
		_header(lines, "Per race: start, restarts, hitches and memory, %s, %s" % [part[0], build],
				PackedStringArray(["Run", "Race", "Begun at s", "Complete", "Frames", "p99 ms", "Max ms",
				"Hitches over 33 ms", "Hitches over 50 ms", "Longest frame in its first 1.0 s, ms",
				"Video memory: largest snapshot, MiB", "Nodes: largest snapshot", "Objects: largest snapshot"]))
		for run: Dictionary in runs:
			for race: Dictionary in BenchResult.lookup(run, "races.per_race"):
				lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d" % int(race["race"]),
						"%.3f" % float(race["begun_seconds"]), "yes" if race["complete"] == true else "no",
						"%d" % int(race["frames"]), "%.3f" % BenchResult.number(race, "frame_time_ms.p99"),
						"%.3f" % BenchResult.number(race, "frame_time_ms.max"),
						"%d" % roundi(BenchResult.number(race, "frame_time_ms.hitches_over_33_ms")),
						"%d" % roundi(BenchResult.number(race, "frame_time_ms.hitches_over_50_ms")),
						"%.3f" % float(race["start_window_max_ms"]),
						"%.1f" % (BenchResult.number(race, "video_memory_bytes.max") * MIB),
						"%d" % roundi(BenchResult.number(race, "node_count.max")),
						"%d" % roundi(BenchResult.number(race, "object_count.max"))])))
		# Session 7: the growth of the cold run stands apart from that of the warm runs.
		_growth_table(lines, runs, str(part[0]), build)


func _growth_table(lines: PackedStringArray, runs: Array, kind: String, build: String) -> void:
	_header(lines, "Growth from the first to the last complete race, %s, %s" % [kind, build],
			PackedStringArray(["Run", "First and last complete race",
			"Static memory growth: largest / last snapshot, bytes", "Against 4 MiB (4,194,304 bytes)",
			"Node growth: largest / last snapshot", "Object growth: largest / last snapshot",
			"Video memory growth: largest / last snapshot, bytes", "Recorder inside its reserve"]))
	var growth: String = "races.growth_first_to_last_complete."
	for run: Dictionary in runs:
		var static_last: float = BenchResult.number(run, growth + "static_memory_bytes_last")
		lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d and %d" % [
				roundi(BenchResult.number(run, "races.first_complete")),
				roundi(BenchResult.number(run, "races.last_complete"))],
				"%s / %s" % [_grouped(BenchResult.number(run, growth + "static_memory_bytes_max")),
				_grouped(static_last)],
				"inside" if static_last <= STATIC_TOLERANCE_BYTES else "**beyond**",
				"%d / %d" % [roundi(BenchResult.number(run, growth + "node_count_max")),
				roundi(BenchResult.number(run, growth + "node_count_last"))],
				"%d / %d" % [roundi(BenchResult.number(run, growth + "object_count_max")),
				roundi(BenchResult.number(run, growth + "object_count_last"))],
				"%s / %s" % [_grouped(BenchResult.number(run, growth + "video_memory_bytes_max")),
				_grouped(BenchResult.number(run, growth + "video_memory_bytes_last"))],
				"yes" if BenchResult.lookup(run, "recorder_storage.within_reserve") == true else "**no**"])))


## Session 7: the warm runs and the cold run in tables of their own.
func _debug_tables(lines: PackedStringArray) -> void:
	for part: Array in [["warm runs", _warm["races_debug"]], ["cold run", [_cold["races_debug"]]]]:
		_debug_part(lines, part[1], str(part[0]))


func _debug_part(lines: PackedStringArray, runs: Array, kind: String) -> void:
	_header(lines, ("Memory per race, %s, exported debug build (the memory source, KI-027; not a gate"
			+ " number)") % kind,
			PackedStringArray(["Run", "Race", "Complete", "Frames", "Static memory: largest snapshot, bytes",
			"Static memory: last snapshot, bytes", "Growth of the last snapshot from race 1, bytes",
			"Longest frame in its first 1.0 s, ms", "Nodes: largest snapshot", "Objects: largest snapshot"]))
	for run: Dictionary in runs:
		var per_race: Array = BenchResult.lookup(run, "races.per_race")
		var first_last: float = BenchResult.number(per_race[0], "static_memory_bytes.last")
		for race: Dictionary in per_race:
			var last: float = BenchResult.number(race, "static_memory_bytes.last")
			lines.append(_row(PackedStringArray(["`%s`" % _names[run], "%d" % int(race["race"]),
					"yes" if race["complete"] == true else "no", "%d" % int(race["frames"]),
					_grouped(BenchResult.number(race, "static_memory_bytes.max")), _grouped(last),
					_grouped(last - first_last), "%.3f" % float(race["start_window_max_ms"]),
					"%d" % roundi(BenchResult.number(race, "node_count.max")),
					"%d" % roundi(BenchResult.number(race, "object_count.max"))])))
	_growth_table(lines, runs, kind, "exported debug build")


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


## KI-062 and KI-063: the error read before the extra ticks, split by build.
func _hazard_table(lines: PackedStringArray) -> void:
	var groups: Dictionary = {}
	for result: Dictionary in _all:
		var error: float = BenchResult.number(result, "simulation.hazard_visual_error_m")
		if not is_finite(error) or error < 0.0:
			continue
		var key: String = "%s build, simulation off (kinematic stand-in)" % BenchResult.text(result,
				"context.engine_build_type")
		if BenchResult.lookup(result, "simulation.enabled") == true:
			key = "%s build, simulation on, %d" % [BenchResult.text(result, "context.engine_build_type"),
					roundi(BenchResult.number(result, "simulation.ticks_after_interval"))]
		if not groups.has(key):
			groups[key] = PackedFloat64Array()
		var values: PackedFloat64Array = groups[key]
		values.append(error)
		groups[key] = values
	_header(lines, "The moving-hazard check of the instrument (KI-062), split by build (KI-063)",
			PackedStringArray(["Build, simulation and ticks stepped after the measured interval", "Runs",
			"`simulation.hazard_visual_error_m`: min–max", "Within 0.001 m"]))
	var keys: Array = groups.keys()
	keys.sort()
	for key: Variant in keys:
		var values: PackedFloat64Array = groups[key]
		lines.append(_row(PackedStringArray([str(key), str(values.size()), "%.6f–%.6f" % [_low(values),
				_high(values)], "yes" if _high(values) <= HAZARD_TOLERANCE_M else "no"])))


func _simulation_tables(lines: PackedStringArray) -> void:
	_header(lines, "The simulation inside rendered frames (R11 b), warm runs, exported release build",
			PackedStringArray(["Run", "Ticks timed", "Frames", "Mean per tick, us", "99th percentile per tick, us",
			"Longest tick, us", "Mean per drawn frame, us"]))
	var step: String = "simulation.step_usec."
	for id: String in ["layers_7_simulation", "baseline"]:
		for run: Dictionary in _warm[id]:
			lines.append(_row(PackedStringArray(["`%s`" % _names[run],
					"%d" % roundi(BenchResult.number(run, step + "ticks")),
					"%d" % roundi(BenchResult.number(run, step + "frames")),
					"%.2f" % BenchResult.number(run, step + "mean_usec"),
					"%d" % roundi(BenchResult.number(run, step + "p99_usec")),
					"%d" % roundi(BenchResult.number(run, step + "max_usec")),
					"%.3f" % BenchResult.number(run, step + "mean_per_frame_usec")])))
	lines.append(_row(PackedStringArray(["p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians)",
			"–", "–", "–", _signed(_med("layers_7_simulation", "frame_time_ms.p99")
			- _med("layers_6_racers", "frame_time_ms.p99"), "%.3f") + " ms", "–", "–"])))
	var now: Dictionary = _step_lines(STEP_LOG)
	var before: Dictionary = _step_lines(STEP_LOG_01)
	_header(lines, "Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)",
			PackedStringArray(["Line", "Workload", "Racers", "Rate", "Steps per run: Phase 01 / entry 3",
			"Phase 01 log (`01-race-simulation`): median (min–max)", "Entry 3: median (min–max)",
			"Entry 3 median as a share of the tick interval"]))
	for key: String in now:
		var fields: Dictionary = now[key]
		var old: Dictionary = before.get(key, {})
		var interval: float = 1000000.0 / float(fields["rate"])
		if str(fields["line"]) == "STEP_COST":
			lines.append(_row(PackedStringArray(["`STEP_COST`", "`%s`" % fields["workload"], fields["racers"],
					fields["rate"], "%s / %s" % [old.get("steps_per_run", "–"), fields["steps_per_run"]],
					"%s us (%s–%s)" % [old["usec_per_step_median"], old["min"], old["max"]] if not old.is_empty()
					else "– (no such workload in Phase 01)",
					"%s us (%s–%s)" % [fields["usec_per_step_median"], fields["min"], fields["max"]],
					"%.2f %%" % (100.0 * float(fields["usec_per_step_median"]) / interval)])))
		else:
			lines.append(_row(PackedStringArray(["`REPLAY_COST` (restore and %s ticks)" % fields["replay_ticks"],
					"`%s`" % fields["workload"], fields["racers"], fields["rate"],
					"snapshot bytes %s / %s" % [old.get("snapshot_bytes", "–"), fields["snapshot_bytes"]],
					"%s us (p95 %s, max %s)" % [old["restore_and_replay_usec_median"],
					old["restore_and_replay_usec_p95"], old["restore_and_replay_usec_max"]]
					if not old.is_empty() else "– (no such workload in Phase 01)",
					"%s us (p95 %s, max %s), wrong replays %s" % [fields["restore_and_replay_usec_median"],
					fields["restore_and_replay_usec_p95"], fields["restore_and_replay_usec_max"],
					fields["wrong_replays"]],
					"%.2f %% of one tick per replayed tick" % (100.0 * float(fields["restore_and_replay_usec_median"])
					/ float(fields["replay_ticks"]) / interval)])))


## The lines `STEP_COST` and `REPLAY_COST` of a log by workload and rate. A `REPLAY_COST` line
## without a workload is of the greybox scripts; the first value of a repeated key is kept. A
## `min`, `p95` or `max` is also kept under the stem of the `<stem>_median` before it (session 7:
## the `p95` and `max` of `restore_and_replay_usec` follow those of `restore_usec` in a line).
static func _step_lines(path: String) -> Dictionary:
	var lines: Dictionary = {}
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		var name: String = line.get_slice(" ", 0)
		if name != "STEP_COST" and name != "REPLAY_COST":
			continue
		var fields: Dictionary = {"line": name}
		var stem: String = ""
		for token: String in line.split(" "):
			var key: String = token.get_slice("=", 0)
			if not token.contains("="):
				continue
			var value: String = token.trim_prefix(key + "=")
			if key.ends_with("_median"):
				stem = key.trim_suffix("_median")
			elif stem != "" and (key == "min" or key == "p95" or key == "max"):
				fields["%s_%s" % [stem, key]] = value
			if not fields.has(key):
				fields[key] = value
		if not fields.has("rate") or not fields.has("racers"):
			continue
		if not fields.has("workload"):
			fields["workload"] = "solo_scripted" if fields["racers"] == "1" else "four_scripted"
		lines["%s|%s|%s" % [name, fields["workload"], fields["rate"]]] = fields
	return lines


func _entry2_tables(lines: PackedStringArray) -> void:
	_header(lines, "Entry 3 against entry 2, both exported release builds, warm runs (medians)",
			PackedStringArray(["Configuration: entry 3 / entry 2", "p99 ms: entry 2", "p99 ms: entry 3",
			"Difference", "Frame mean ms: entry 2", "Frame mean ms: entry 3", "Difference",
			"Render GPU ms: entry 2", "Render GPU ms: entry 3", "Difference"]))
	for pair: Array in ENTRY2_PAIRS:
		var cells: PackedStringArray = ["`%s` / `%s`" % [pair[0], pair[1]]]
		for quantity: Array in COMPARED.slice(0, 3):
			var old: float = _med2(pair[1], quantity[1])
			var new: float = _med(pair[0], quantity[1])
			cells.append_array(PackedStringArray([quantity[2] % old, quantity[2] % new,
					_signed(new - old, quantity[2])]))
		lines.append(_row(cells))
	_header(lines, "Entry 3 against entry 2, every compared quantity, warm runs, exported release builds",
			PackedStringArray(["Configuration: entry 3 / entry 2", "Quantity", "Entry 2", "Entry 3",
			"Entry 3 minus entry 2 (medians)"]))
	for pair: Array in [["baseline", "baseline"], ["p01_composition", "baseline"]]:
		for quantity: Array in COMPARED:
			var old_values: PackedFloat64Array = _values(_entry2[pair[1]], quantity[1], quantity[3])
			var new_values: PackedFloat64Array = _values(_warm[pair[0]], quantity[1], quantity[3])
			lines.append(_row(PackedStringArray(["`%s` / `%s`" % [pair[0], pair[1]], quantity[0],
					_spread(old_values, quantity[2]), _spread(new_values, quantity[2]),
					_signed(BenchStats.median_of(new_values) - BenchStats.median_of(old_values), quantity[2])])))


## Once the Phase 02 budget file exists: each limit equals the value of the runs (R8).
func _check_phase02_file() -> void:
	var budget: Dictionary = BenchCompare.load_budget(PHASE02_BUDGET)
	if budget.has("load_error"):
		print("PHASE02_FILE_CHECK skipped: %s" % budget["load_error"])
		return
	var limits: Dictionary = {}
	for entry: Variant in budget["limits"]:
		limits[str((entry as Dictionary)["metric"])] = float((entry as Dictionary).get("max", NAN))
	var equal: int = 0
	for row: Array in _phase02_rows():
		if is_equal_approx(float(limits.get(row[1], NAN)), float(_v2[row[1]])):
			equal += 1
		else:
			_problems.append("Phase 02 budget file: %s is %s, the runs give %s" % [row[1],
					limits.get(row[1]), _v2[row[1]]])
	if limits.size() != _phase02_rows().size():
		_problems.append("Phase 02 budget file: %d limits, expected %d" % [limits.size(),
				_phase02_rows().size()])
	print("PHASE02_FILE_CHECK limits=%d equal_to_the_runs=%d provisional=%s" % [limits.size(), equal,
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


## Once entry 3 exists: every table row of entry 3 and of section 9 of the budgets document is a
## row of `tables.md` (the rows of `tables.md` that entry 3 does not show are counted).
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
	var foreign: int = 0
	var document_rows: int = 0
	for line: String in entry + section:
		if not line.begins_with("| ") or line.begins_with("| ---"):
			continue
		document_rows += 1
		if not rows.has(line):
			foreign += 1
			_problems.append("table row of a document not in %s: %s" % [TABLES.get_file(), line.left(90)])
	print("DOCUMENT_CHECK tables_rows=%d found_in_entry_3=%d document_rows=%d" % [rows.size(), found,
			document_rows] + " budgets_section_lines=%d rows_not_in_tables=%d" % [section.size(),
			foreign])
