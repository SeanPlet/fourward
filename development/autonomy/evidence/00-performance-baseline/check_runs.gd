extends SceneTree
## Evidence script of task 00-performance-baseline. It reads the 78 result files of `bench/`
## (editor binary) and the 16 of `bench_exported/` (exported release build), checks each one
## against the conditions of its run, checks that no two runs overlapped and that the log quotes
## each run exactly, and writes the tables of `docs/PERFORMANCE_BUDGETS.md` and
## `docs/PERFORMANCE_REPORT.md` into `tables.md`. Once the budget file and the two documents
## exist, it checks the limits of the budget file against the runs they come from and checks
## that every table row stands in its document unchanged.
## It reads files of this repository only and writes `tables.md` and nothing else.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd

const EV: String = "res://development/autonomy/evidence/00-performance-baseline"
const BUDGET_FILE: String = "res://resources/benchmark/budget_phase00_greybox_scene.json"
const DOCUMENTS: Dictionary = {
	"budgets": "res://docs/PERFORMANCE_BUDGETS.md", "report": "res://docs/PERFORMANCE_REPORT.md",
}
## A-041: one half of the 8.33 ms frame budget of 09 is the unreserved share.
const UNRESERVED_MS: float = 4.165
const SAFETY_STOP_BYTES: float = 8589934592.0
const SEED: float = 20261222.0
const MIB: float = 1048576.0
const CAPTURE: String = (
		"tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution %dx%d --disable-vsync")
const RUN_BUILD: String = (
		"tools/dev/run_build builds/fourward_bench.exe --resolution %dx%d --disable-vsync")
## The baseline configuration was run in three blocks; it is one configuration (rule 7).
const BASELINE: Array = ["quality_high", "layers_7_fx", "baseline_repeat"]
const BUDGET_SCALE_1: Array = ["density_4_scale1"]
const BUDGET_BOTH_SCALES: Array = ["density_4_scale1", "density_4_scale2"]
## The exported build ran its two configurations at density 1 in three blocks (rule 7).
const EXPORTED_SCALE_1: Array = [
	"exported_high", "exported_setting_on_scale1", "exported_setting_on_again_scale1"]
const EXPORTED_SCALE_2: Array = [
	"exported_proxy_scale2", "exported_setting_on_scale2", "exported_setting_on_again_scale2"]
const MACHINE: PackedStringArray = [
	"context.cpu_name", "context.cpu_logical_cores", "context.ram_bytes", "context.os_name",
	"context.os_version", "context.gpu_name", "context.gpu_vendor", "context.gpu_api_version",
	"context.gpu_driver_name", "context.gpu_driver_version", "context.screen_size",
	"context.screen_refresh_hz", "context.display_server", "context.physics_ticks_per_second",
]
## Column title -> [dotted path, number pattern, factor].
const COLUMN: Dictionary = {
	"Frame mean ms": ["frame_time_ms.mean", "%.4f", 1.0],
	"Median ms": ["frame_time_ms.median", "%.3f", 1.0],
	"p95 ms": ["frame_time_ms.p95", "%.3f", 1.0],
	"p99 ms": ["frame_time_ms.p99", "%.3f", 1.0],
	"Max ms": ["frame_time_ms.max", "%.3f", 1.0],
	"1 % low FPS": ["frame_time_ms.one_percent_low_fps", "%.2f", 1.0],
	"Hitches over 33 ms": ["frame_time_ms.hitches_over_33_ms", "%.0f", 1.0],
	"Hitches over 50 ms": ["frame_time_ms.hitches_over_50_ms", "%.0f", 1.0],
	"Render CPU ms": ["render_cpu_ms.mean", "%.4f", 1.0],
	"Render GPU ms": ["render_gpu_ms.mean", "%.4f", 1.0],
	"Draw calls": ["render_counts.draw_calls.mean", "%.0f", 1.0],
	"Primitives": ["render_counts.primitives.mean", "%.0f", 1.0],
	"Objects in frame": ["render_counts.objects.mean", "%.0f", 1.0],
	"Nodes": ["nodes.count.max", "%.0f", 1.0],
	"Video memory MiB": ["memory.video_bytes.max", "%.1f", 1.0 / 1048576.0],
	"Texture memory MiB": ["memory.texture_bytes.max", "%.1f", 1.0 / 1048576.0],
	"Static memory MiB": ["memory.static_bytes.max", "%.1f", 1.0 / 1048576.0],
}
## [quantity, dotted path, true if the value depends on the render scale].
const BUDGET_ROWS: Array[Array] = [
	["Draw calls in a frame: mean of a run", "render_counts.draw_calls.mean", false],
	["Draw calls in a frame: highest snapshot", "render_counts.draw_calls.max", false],
	["Primitives in a frame: mean of a run", "render_counts.primitives.mean", false],
	["Primitives in a frame: highest snapshot", "render_counts.primitives.max", false],
	["Objects in a frame: mean of a run", "render_counts.objects.mean", false],
	["Distinct materials", "composition.distinct_materials", false],
	["Mesh surfaces", "composition.mesh_surfaces", false],
	["Texture memory, bytes", "memory.texture_bytes.max", true],
	["Video memory, bytes", "memory.video_bytes.max", true],
	["Lights", "composition.lights", false],
	["Shadow-casting lights", "composition.shadow_casting_lights", false],
	["Particle emitters", "composition.particle_emitters", false],
	["Particles: sum of the emitter amounts", "composition.particle_count", false],
	["Nodes in the scene tree: highest snapshot", "nodes.count.max", false],
	["Collision shapes", "colliders.collision_shapes", false],
	["Physics bodies", "colliders.physics_bodies", false],
]
## The 09 metric list for one configuration: [metric, dotted path, pattern, factor].
const METRIC_LIST: Array[Array] = [
	["Frame time: mean, ms", "frame_time_ms.mean", "%.4f", 1.0],
	["Frame time: median, ms", "frame_time_ms.median", "%.3f", 1.0],
	["Frame time: 95th percentile, ms", "frame_time_ms.p95", "%.3f", 1.0],
	["Frame time: 99th percentile, ms", "frame_time_ms.p99", "%.3f", 1.0],
	["Frame time: maximum, ms", "frame_time_ms.max", "%.3f", 1.0],
	["Mean FPS", "frame_time_ms.mean_fps", "%.2f", 1.0],
	["1 % low FPS", "frame_time_ms.one_percent_low_fps", "%.2f", 1.0],
	["Hitches over 33 ms, frames", "frame_time_ms.hitches_over_33_ms", "%.0f", 1.0],
	["Hitches over 50 ms, frames", "frame_time_ms.hitches_over_50_ms", "%.0f", 1.0],
	["Render CPU time: mean of a run, ms", "render_cpu_ms.mean", "%.4f", 1.0],
	["Render CPU time: 95th percentile of a run, ms", "render_cpu_ms.p95", "%.3f", 1.0],
	["Render GPU time: mean of a run, ms", "render_gpu_ms.mean", "%.4f", 1.0],
	["Render GPU time: 95th percentile of a run, ms", "render_gpu_ms.p95", "%.3f", 1.0],
	["Physics time monitor: highest snapshot, ms", "physics.time_ms.max", "%.3f", 1.0],
	["Process time monitor: highest snapshot, ms", "process_time_monitor_ms.max", "%.3f", 1.0],
	["Draw calls in a frame: mean of a run", "render_counts.draw_calls.mean", "%.0f", 1.0],
	["Primitives in a frame: mean of a run", "render_counts.primitives.mean", "%.0f", 1.0],
	["Objects in a frame: mean of a run", "render_counts.objects.mean", "%.0f", 1.0],
	["Nodes in the scene tree", "nodes.count.max", "%.0f", 1.0],
	["Collision shapes", "colliders.collision_shapes", "%.0f", 1.0],
	["Physics bodies", "colliders.physics_bodies", "%.0f", 1.0],
	["Active physics objects: highest snapshot", "colliders.active_objects_max", "%.0f", 1.0],
	["Static memory (RAM of the engine allocator): highest snapshot, MiB",
		"memory.static_bytes.max", "%.1f", 1.0 / 1048576.0],
	["Static memory: peak, MiB", "memory.static_peak_bytes", "%.1f", 1.0 / 1048576.0],
	["Video memory (VRAM as the engine reports it), MiB", "memory.video_bytes.max", "%.1f",
		1.0 / 1048576.0],
	["Texture memory, MiB", "memory.texture_bytes.max", "%.1f", 1.0 / 1048576.0],
	["Buffer memory, MiB", "memory.buffer_bytes.max", "%.1f", 1.0 / 1048576.0],
	["Pipeline compilations inside the measured interval",
		"pipeline_compilations.during_measurement.total", "%.0f", 1.0],
	["Frames measured", "frame_time_ms.samples", "%.0f", 1.0],
]

var _problems: PackedStringArray = PackedStringArray()
## Run name (file name without extension) -> result.
var _runs: Dictionary = {}
var _timeline: Array[Dictionary] = []
var _log: PackedStringArray = PackedStringArray()
var _machine: String = ""
var _files: int = 0
var _log_results: int = 0
var _log_commands: int = 0
var _unfocused: int = 0
var _hitches: int = 0
var _compiled_in_measurement: int = 0
var _peak_static: float = 0.0
var _peak_video: float = 0.0
var _exported_static: float = 0.0
var _worst_frame: float = 0.0
var _worst_frame_run: String = ""
## Field name -> number of runs whose logged text differs from the regenerated text while the
## two are the same number.
var _text_differences: Dictionary = {}


func _initialize() -> void:
	for line: String in FileAccess.get_file_as_string(EV + "/COMMANDS.md").split("\n"):
		_log.append(line.strip_edges(false, true))
	var editor: int = _read_folder(EV + "/bench", _editor_groups())
	var exported: int = _read_folder(EV + "/bench_exported", _exported_groups())
	exported += _read_folder(EV + "/bench_exported_setting_off", _setting_off_groups())
	var min_gap: float = _check_timeline()
	var sections: Array[Dictionary] = _sections()
	var text: PackedStringArray = [
		"# Tables of task 00-performance-baseline",
		"",
		"Written by `check_runs.gd` from the result files of `bench/` (editor binary) and",
		"`bench_exported/` (exported release build). Do not edit by hand: run the script.",
		"A warm cell is `median (min–max)` over the warm runs of one configuration; the median",
		"is taken by nearest rank (`BenchStats.median_of`), so it is a measured value. Memory in",
		"MiB is bytes divided by 1048576. Numbers of the two builds never share a table.",
	]
	for section: Dictionary in sections:
		text.append_array(PackedStringArray(["", "## %s" % section["title"], ""]))
		text.append("Documents: %s." % ", ".join(PackedStringArray(section["documents"])))
		text.append("")
		text.append_array(section["lines"])
	var out: FileAccess = FileAccess.open(EV + "/tables.md", FileAccess.WRITE)
	out.store_string("\n".join(text) + "\n")
	out.close()
	_check_budget_file()
	_check_documents(sections)
	for problem: String in _problems:
		print("PROBLEM %s" % problem)
	var only_numbers: PackedStringArray = PackedStringArray()
	for key: String in _text_differences:
		only_numbers.append("%s:%d" % [key, _text_differences[key]])
	print("HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY %s" % (
			"none" if only_numbers.is_empty() else ",".join(only_numbers)))
	if not _timeline.is_empty():
		print("RUN_WINDOW first_scene_ready_utc=%s last_scene_ready_utc=%s" % [
				_timeline[0]["started"], _timeline[_timeline.size() - 1]["started"]])
	print("MACHINE %s" % _machine)
	print("SAFETY_STOP peak_static_bytes=%d peak_video_bytes=%d limit_bytes=%d" % [
			int(_peak_static), int(_peak_video), int(SAFETY_STOP_BYTES)])
	print("EXPORTED_STATIC_MEMORY highest_static_bytes_in_any_exported_run=%d" % int(
			_exported_static))
	print("WORST_FRAME run=%s max_ms=%.3f" % [_worst_frame_run, _worst_frame])
	print("RUN_INTEGRITY files=%d editor=%d exported=%d problems=%d" % [
			_files, editor, exported, _problems.size()]
			+ " log_result_lines=%d/%d log_commands=%d/%d" % [
			_log_results, _files, _log_commands, _files]
			+ " min_gap_between_runs_s=%.3f unfocused_runs=%d runs_with_hitch_over_33ms=%d" % [
			min_gap, _unfocused, _hitches]
			+ " runs_compiling_in_measurement=%d" % _compiled_in_measurement)
	print("CHECK_RUNS_OK" if _problems.is_empty() else "CHECK_RUNS_FAILED")
	quit(0 if _problems.is_empty() else 1)


func _group(name: String, overrides: Dictionary = {}) -> Dictionary:
	var group: Dictionary = {
		"name": name, "preset": "representative", "layers": 7, "density": 1.0, "quality": "high",
		"scale": 1.0, "width": 1920, "height": 1080, "cold": 0, "warm": 3, "exported": false,
		"out": "",
	}
	group.merge(overrides, true)
	return group


func _editor_groups() -> Array[Dictionary]:
	var groups: Array[Dictionary] = [
		_group("quality_high", {"cold": 1}),
		_group("quality_medium", {"cold": 1, "quality": "medium"}),
		_group("quality_low", {"cold": 1, "quality": "low"}),
	]
	for count: int in range(1, 8):
		groups.append(_group(
				"layers_%d_%s" % [count, BenchArgs.LAYERS[count - 1]], {"layers": count}))
	groups.append(_group("res_720p", {"width": 1280, "height": 720}))
	groups.append(_group("proxy_representative_scale2", {"scale": 2.0}))
	groups.append(_group("proxy_heavy_scale2", {"preset": "heavy", "scale": 2.0}))
	groups.append(_group("heavy_scale1", {"preset": "heavy"}))
	for density: Array in [[0.5, "0p5"], [2.0, "2"], [4.0, "4"], [8.0, "8"], [16.0, "16"],
			[32.0, "32"]]:
		groups.append(_group("density_%s_scale1" % density[1], {"density": density[0]}))
	for density: Array in [[0.5, "0p5"], [2.0, "2"], [4.0, "4"], [8.0, "8"]]:
		groups.append(_group(
				"density_%s_scale2" % density[1], {"density": density[0], "scale": 2.0}))
	groups.append(_group("baseline_repeat"))
	return groups


## `out` is the folder that the command of a run named in `--out`; the result file itself
## records the path without its folder.
func _exported_groups() -> Array[Dictionary]:
	var groups: Array[Dictionary] = [
		_group("exported_high", {"cold": 1, "exported": true, "out": "builds/results"}),
		_group("exported_proxy_scale2", {"scale": 2.0, "exported": true, "out": "builds/results"}),
		_group("exported_density_4_scale1", {"density": 4.0, "exported": true, "out": "results"}),
		_group("exported_density_4_scale2",
				{"density": 4.0, "scale": 2.0, "exported": true, "out": "results"}),
		_group("exported_density_8_scale2",
				{"density": 8.0, "scale": 2.0, "exported": true, "out": "results"}),
		_group("exported_high_repeat",
				{"cold": 1, "warm": 0, "exported": true, "out": "results"}),
	]
	for block: String in ["exported_setting_on", "exported_setting_on_again"]:
		groups.append(_group(block + "_scale1", {"exported": true, "out": "results"}))
		groups.append(_group(block + "_scale2",
				{"scale": 2.0, "exported": true, "out": "results"}))
	return groups


## The runs of COMMANDS.md section 14 with one project setting switched off through
## `builds/override.cfg`. A result does not record that setting: the folder keeps them apart.
func _setting_off_groups() -> Array[Dictionary]:
	var groups: Array[Dictionary] = [
		_group("exported_setting_off_scale1", {"exported": true, "out": "results"}),
		_group("exported_setting_off_scale2",
				{"scale": 2.0, "exported": true, "out": "results"}),
	]
	return groups


## Reads every result file of a folder and checks it against the group that expects it.
## Returns the number of result files found.
func _read_folder(folder: String, groups: Array[Dictionary]) -> int:
	var expected: Dictionary = {}
	for group: Dictionary in groups:
		for index: int in int(group["cold"]):
			expected["%s_cold%d" % [group["name"], index + 1]] = [group, "cold"]
		for index: int in int(group["warm"]):
			expected["%s_warm%d" % [group["name"], index + 1]] = [group, "warm"]
	var found: PackedStringArray = PackedStringArray()
	var keys: Dictionary = {}
	for entry: Dictionary in BenchIndex.collect(folder):
		var name: String = str(entry["file"]).get_basename()
		found.append(name)
		if str(entry["problem"]) != "":
			_problems.append("%s: %s" % [name, entry["problem"]])
			continue
		if not expected.has(name):
			_problems.append("%s: a result file that no run of the log explains" % name)
			continue
		var pair: Array = expected[name]
		var result: Dictionary = entry["result"]
		_check_run(name, result, pair[0], str(pair[1]))
		if str(pair[1]) == "warm":
			keys[BenchIndex.configuration_key(result)] = true
	for name: String in expected:
		if not found.has(name):
			_problems.append("%s: the result file is missing" % name)
	print("FOLDER %s files=%d expected=%d warm_configurations=%d" % [
			folder.trim_prefix(EV + "/"), found.size(), expected.size(), keys.size()])
	return found.size()


func _check_run(name: String, result: Dictionary, group: Dictionary, kind: String) -> void:
	_files += 1
	_runs[name] = result
	for problem: String in BenchResult.problems_of(result):
		_problems.append("%s: %s" % [name, problem])
	if not BenchResult.is_valid_measurement(result):
		_problems.append("%s: not a valid rendering measurement" % name)
	var exported: bool = group["exported"]
	var texts: Dictionary = {
		"context.rendering_method": "forward_plus", "context.rendering_driver": "d3d12",
		"context.vsync_mode": "disabled", "context.window_mode": "windowed",
		"context.quality.name": group["quality"], "context.preset": group["preset"],
		"context.run_kind": kind, "context.label": name, "run.scenario": "greybox_corridor",
		"context.engine_version": "4.8-stable (official)" if exported else "4.8-stable (steam)",
		"context.engine_build_type": "release" if exported else "debug",
		"context.is_debug_build": "false" if exported else "true",
		"context.is_editor_build": "false" if exported else "true",
	}
	for path: String in texts:
		if BenchResult.text(result, path) != str(texts[path]):
			_problems.append("%s: %s is %s" % [name, path, BenchResult.text(result, path)])
	var numbers: Dictionary = {
		"context.max_fps": 0.0, "context.seed": SEED, "composition.seed": SEED,
		"context.density": group["density"], "context.render_scale.applied": group["scale"],
		"context.render_scale.requested": group["scale"], "run.warmup_seconds": 5.0,
		"run.duration_seconds": 20.0, "measured.frames_without_draw": 0.0,
	}
	for path: String in numbers:
		if not is_equal_approx(BenchResult.number(result, path), float(numbers[path])):
			_problems.append("%s: %s is %s" % [name, path, BenchResult.number(result, path)])
	var width: int = group["width"]
	var height: int = group["height"]
	var scale: float = group["scale"]
	var sizes: Dictionary = {
		"context.root_viewport_size": [width, height], "context.window_size": [width, height],
		"context.render_3d_size": [roundi(width * scale), roundi(height * scale)],
	}
	for path: String in sizes:
		var size: Variant = BenchResult.lookup(result, path)
		var wanted: Array = sizes[path]
		if typeof(size) != TYPE_ARRAY or (size as Array).size() != 2 \
				or int((size as Array)[0]) != int(wanted[0]) \
				or int((size as Array)[1]) != int(wanted[1]):
			_problems.append("%s: %s is %s" % [name, path, size])
	var layers: PackedStringArray = PackedStringArray()
	for layer: Variant in BenchResult.lookup(result, "context.layers"):
		layers.append(str(layer))
	if layers != BenchArgs.LAYERS.slice(0, int(group["layers"])):
		_problems.append("%s: layers are %s" % [name, ",".join(layers)])
	var machine: PackedStringArray = PackedStringArray()
	for path: String in MACHINE:
		machine.append("%s=%s" % [path.get_slice(".", 1), BenchResult.text(result, path)])
	if _machine == "":
		_machine = " ".join(machine)
	elif _machine != " ".join(machine):
		_problems.append("%s: another machine record: %s" % [name, " ".join(machine)])
	var static_peak: float = BenchResult.number(result, "memory.static_peak_bytes")
	var video: float = BenchResult.number(result, "memory.video_bytes.max")
	_peak_static = maxf(_peak_static, static_peak)
	_peak_video = maxf(_peak_video, video)
	if static_peak > SAFETY_STOP_BYTES or video > SAFETY_STOP_BYTES:
		_problems.append("%s: memory above the safety stop of rule 5" % name)
	if exported:
		_exported_static = maxf(
				_exported_static, BenchResult.number(result, "memory.static_bytes.max"))
	if BenchResult.lookup(result, "context.window_focus.at_measure_start") != true \
			or BenchResult.lookup(result, "context.window_focus.at_measure_end") != true \
			or BenchResult.number(result, "context.window_focus.unfocused_snapshots") > 0.0:
		_unfocused += 1
		_problems.append("%s: the window did not have the focus for the whole run" % name)
	if BenchResult.number(result, "frame_time_ms.hitches_over_33_ms") > 0.0:
		_hitches += 1
	if BenchResult.number(result, "pipeline_compilations.during_measurement.total") > 0.0:
		_compiled_in_measurement += 1
	if BenchResult.number(result, "frame_time_ms.max") > _worst_frame:
		_worst_frame = BenchResult.number(result, "frame_time_ms.max")
		_worst_frame_run = name
	var ready: int = Time.get_unix_time_from_datetime_string(
			BenchResult.text(result, "run.started_utc"))
	_timeline.append({
		"name": name, "ready": ready, "started": BenchResult.text(result, "run.started_utc"),
		"start": float(ready)
				- BenchResult.number(result, "startup.time_to_scene_ready_ms") / 1000.0,
		"end": float(ready) + BenchResult.number(result, "startup.first_frame_ms") / 1000.0
				+ 5.0 + BenchResult.number(result, "measured.seconds"),
	})
	_check_logged_headline(name, result)
	var user_args: PackedStringArray = PackedStringArray()
	for argument: Variant in BenchResult.lookup(result, "context.user_args"):
		var written: String = str(argument)
		if exported and written.begins_with("--out="):
			written = "--out=%s/%s.json" % [group["out"], name]
		if exported and written.begins_with("--capture="):
			written = "--capture=%s/%s.png" % [group["out"], name]
		user_args.append(written)
	var engine: String = (RUN_BUILD if exported else CAPTURE) % [width, height]
	if kind == "cold":
		engine += " --clear-shader-cache"
	if _log.count("$ %s -- %s" % [engine, " ".join(user_args)]) == 1:
		_log_commands += 1
	else:
		_problems.append("%s: its command is not exactly once in COMMANDS.md" % name)


## The log must quote the `BENCH_RESULT` line of a run exactly once. The line is regenerated
## from the stored result and compared with the logged one field by field: as text, and where
## the texts differ, as numbers. A result read back from JSON prints a whole number with a
## decimal point where the run printed it without one; `_text_differences` names the fields
## that are equal only as numbers.
func _check_logged_headline(name: String, result: Dictionary) -> void:
	var regenerated: String = BenchResult.headline(result)
	var logged: PackedStringArray = PackedStringArray()
	for line: String in _log:
		if line.begins_with("BENCH_RESULT ") and line.contains(" label=%s " % name):
			logged.append(line)
	if logged.size() != 1:
		_problems.append("%s: %d BENCH_RESULT lines in COMMANDS.md, expected 1" % [
				name, logged.size()])
		return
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


## The smallest gap in seconds between the end of a run and the engine start of the next one,
## over the runs of both builds. Start times have a resolution of one second, so only a gap
## below -1 s counts as an overlap.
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


## The warm runs of the named groups, in the order of the names.
func _runs_of(groups: Array) -> Array[Dictionary]:
	var runs: Array[Dictionary] = []
	for group: String in groups:
		for index: int in 3:
			var name: String = "%s_warm%d" % [group, index + 1]
			if _runs.has(name):
				runs.append(_runs[name])
			else:
				_problems.append("%s: needed for a table and missing" % name)
	return runs


## The warm runs of one configuration: the named groups must share the configuration key of
## the index tool, so that a table cell never aggregates over two configurations.
func _warm(groups: Array) -> Array[Dictionary]:
	var runs: Array[Dictionary] = _runs_of(groups)
	var keys: Dictionary = {}
	for run: Dictionary in runs:
		keys[BenchIndex.configuration_key(run)] = true
	if keys.size() > 1:
		_problems.append("%s: the runs are not one configuration" % ",".join(
				PackedStringArray(groups)))
	return runs


func _values(runs: Array[Dictionary], path: String, factor: float = 1.0) -> PackedFloat64Array:
	var values: PackedFloat64Array = PackedFloat64Array()
	for run: Dictionary in runs:
		values.append(BenchResult.number(run, path) * factor)
	return values


func _median(groups: Array, path: String) -> float:
	return BenchStats.median_of(_values(_warm(groups), path))


func _lowest(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[0]


func _highest(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[sorted.size() - 1]


func _spread(values: PackedFloat64Array, pattern: String) -> String:
	return "%s (%s–%s)" % [pattern % BenchStats.median_of(values), pattern % _lowest(values),
			pattern % _highest(values)]


## A whole number with a comma between groups of three digits.
func _grouped(value: float) -> String:
	var digits: String = str(int(roundf(value)))
	var written: String = ""
	for index: int in digits.length():
		if index > 0 and (digits.length() - index) % 3 == 0:
			written += ","
		written += digits[index]
	return written


func _row(cells: PackedStringArray) -> String:
	return "| %s |" % " | ".join(cells)


func _rule(columns: int) -> String:
	return "|" + "---|".repeat(columns)


## `inside` or `exceeds`, by rule 2: the median of the warm p99 frame times against 4.165 ms.
func _verdict(p99: float) -> String:
	if p99 <= UNRESERVED_MS:
		return "inside (%.3f ms to spare)" % (UNRESERVED_MS - p99)
	return "**exceeds** (by %.3f ms)" % (p99 - UNRESERVED_MS)


## A table with one row per configuration. A row is [lead cells, group names]. A column title
## of `COLUMN` gives `median (min–max)`; the title `Against 4.165 ms` gives the verdict.
func _table(lead: Array, rows: Array[Array], columns: Array) -> PackedStringArray:
	var titles: PackedStringArray = PackedStringArray(lead)
	titles.append("Warm runs")
	titles.append_array(PackedStringArray(columns))
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for row: Array in rows:
		var groups: Array = row[1]
		var runs: Array[Dictionary] = _warm(groups)
		var cells: PackedStringArray = PackedStringArray(row[0] as Array)
		cells.append(str(runs.size()))
		for title: String in columns:
			if title == "Against 4.165 ms":
				cells.append(_verdict(BenchStats.median_of(_values(runs, "frame_time_ms.p99"))))
				continue
			var column: Array = COLUMN[title]
			cells.append(_spread(_values(runs, column[0], column[2]), column[1]))
		lines.append(_row(cells))
	return lines


func _section(title: String, documents: Array, lines: PackedStringArray) -> Dictionary:
	return {"title": title, "documents": documents, "lines": lines}


func _sections() -> Array[Dictionary]:
	var both: Array = ["budgets", "report"]
	var report: Array = ["report"]
	var sections: Array[Dictionary] = [
		_section("T1 Reference PC and run conditions, as the result files record them", both,
				_machine_table()),
		_section("T2 Quality profiles, warm runs (editor binary)", report, _profile_table()),
		_section("T3 The three blocks of the baseline configuration (editor binary)", report,
				_block_table()),
		_section("T4 Cold runs beside the warm medians (editor binary)", report,
				_cold_table(["quality_high", "quality_medium", "quality_low"],
				[BASELINE, ["quality_medium"], ["quality_low"]], ["high", "medium", "low"])),
		_section("T5 Layers, cumulative (editor binary)", report, _layer_table()),
		_section("T6 What each layer adds: differences of the medians of T5", report,
				_layer_delta_table()),
		_section("T7 Resolution and render scale (editor binary)", report, _resolution_table()),
		_section("T8 The four-times-pixel proxy on both presets (editor binary)", report,
				_proxy_table()),
		_section("T9 Density sweep at render scale 1.0 (editor binary)", report,
				_density_table(1)),
		_section("T10 Density sweep at render scale 2.0, the GPU-load proxy (editor binary)",
				report, _density_table(2)),
		_section("T11 The budget density (editor binary)", both, _budget_density_table()),
		_section("T12 Scene budgets and the representative composition (editor binary)", both,
				_budget_table()),
		_section("T13 Memory at the budget density by render scale (editor binary)", both,
				_budget_memory_table()),
		_section("T14 Response of the frame to pixels, settings and scenery (editor binary)",
				report, _response_table()),
		_section("T15 The metric list of 09 for the baseline configuration (editor binary)",
				report, _metric_table(BASELINE)),
		_section("T16 Exported release build, warm runs", report, _exported_table()),
		_section("T17 Exported release build, the cold runs beside the warm median", report,
				_cold_table(["exported_high", "exported_high_repeat"],
				[EXPORTED_SCALE_1, EXPORTED_SCALE_1], ["high", "high"])),
		_section("T18 Exported release build at density 1: the blocks in run order, one of"
				+ " them with one project setting off", report, _exported_block_table()),
	]
	return sections


func _fact(item: String, value: String, paths: String) -> String:
	return _row(PackedStringArray([item, value, paths]))


## The record that is the same in every file; `_check_run` has compared all of them.
func _machine_table() -> PackedStringArray:
	var any: Dictionary = _runs["quality_high_warm1"]
	var exported: Dictionary = _runs["exported_high_warm1"]
	var screen: Array = BenchResult.lookup(any, "context.screen_size")
	var ram: float = BenchResult.number(any, "context.ram_bytes")
	var lines: PackedStringArray = [
		_row(PackedStringArray(["Item", "Recorded value", "Path in the result file"])), _rule(3),
		_fact("CPU", "%s, %d logical cores" % [BenchResult.text(any, "context.cpu_name"),
				int(BenchResult.number(any, "context.cpu_logical_cores"))],
				"`context.cpu_name`, `context.cpu_logical_cores`"),
		_fact("RAM", "%s bytes (%.1f GiB)" % [_grouped(ram), ram / 1073741824.0],
				"`context.ram_bytes`"),
		_fact("OS and build", "%s %s" % [BenchResult.text(any, "context.os_name"),
				BenchResult.text(any, "context.os_version")],
				"`context.os_name`, `context.os_version`"),
		_fact("GPU", BenchResult.text(any, "context.gpu_name"), "`context.gpu_name`"),
		_fact("GPU driver", "%s %s" % [BenchResult.text(any, "context.gpu_driver_name"),
				BenchResult.text(any, "context.gpu_driver_version")],
				"`context.gpu_driver_name`, `context.gpu_driver_version`"),
		_fact("Display", "%dx%d at %s Hz" % [int(screen[0]), int(screen[1]),
				BenchResult.text(any, "context.screen_refresh_hz")],
				"`context.screen_size`, `context.screen_refresh_hz`"),
		_fact("Godot version and build type, editor binary (78 files)",
				_engine_text(any), "`context.engine_version`, `context.engine_build_type`,"
				+ " `context.is_debug_build`, `context.is_editor_build`"),
		_fact("Godot version and build type, exported build (%d files)" % _exported_count(),
				_engine_text(exported), "the same four paths"),
		_fact("Renderer and driver", "%s on %s, API %s" % [
				BenchResult.text(any, "context.rendering_method"),
				BenchResult.text(any, "context.rendering_driver"),
				BenchResult.text(any, "context.gpu_api_version")],
				"`context.rendering_method`, `context.rendering_driver`,"
				+ " `context.gpu_api_version`"),
		_fact("Resolution", "root viewport and window 1920x1080, %s; 1280x720 in the three"
				% BenchResult.text(any, "context.window_mode") + " `res_720p` runs",
				"`context.root_viewport_size`, `context.window_size`, `context.window_mode`"),
		_fact("VSync and frame cap", "VSync %s; `Engine.max_fps` %d (no cap)" % [
				BenchResult.text(any, "context.vsync_mode"),
				int(BenchResult.number(any, "context.max_fps"))],
				"`context.vsync_mode`, `context.max_fps`"),
		_fact("Physics ticks per second", "%d" % int(BenchResult.number(
				any, "context.physics_ticks_per_second")), "`context.physics_ticks_per_second`"),
		_fact("Seed, warm-up, measured interval", "%d; %d s; %d s" % [
				int(BenchResult.number(any, "context.seed")),
				int(BenchResult.number(any, "run.warmup_seconds")),
				int(BenchResult.number(any, "run.duration_seconds"))],
				"`context.seed`, `run.warmup_seconds`, `run.duration_seconds`"),
	]
	return lines


## The number of result files of the exported build, over both of its folders.
func _exported_count() -> int:
	var count: int = 0
	for name: String in _runs:
		if name.begins_with("exported_"):
			count += 1
	return count


## The blocks of the exported build at density 1 in the order of their runs, with the block
## that had one project setting switched off (COMMANDS.md section 14).
func _exported_block_table() -> PackedStringArray:
	var rows: Array[Array] = []
	for scale: Array in [["1.0", "exported_high", "_scale1"],
			["2.0 (GPU-load proxy)", "exported_proxy_scale2", "_scale2"]]:
		var suffix: String = scale[2]
		for block: Array in [[scale[1], "on (first block)"],
				["exported_setting_on" + suffix, "on"],
				["exported_setting_off" + suffix, "**off**"],
				["exported_setting_on_again" + suffix, "on again"]]:
			var group: String = block[0]
			var first: Dictionary = _runs["%s_warm1" % group]
			var last: Dictionary = _runs["%s_warm3" % group]
			rows.append([[str(scale[0]), str(block[1]), "`%s_warm1` to `_warm3`" % group,
					"%s to %s" % [
					BenchResult.text(first, "run.started_utc").get_slice("T", 1),
					BenchResult.text(last, "run.started_utc").get_slice("T", 1)]], [group]])
	return _table(["Render scale", "`multi_bounce_occlusion`", "Runs", "Scene ready, UTC"],
			rows, ["Frame mean ms", "p99 ms", "1 % low FPS", "Render CPU ms", "Render GPU ms"])


func _engine_text(result: Dictionary) -> String:
	return "%s; build type `%s`; `OS.is_debug_build()` %s; editor build %s" % [
		BenchResult.text(result, "context.engine_version"),
		BenchResult.text(result, "context.engine_build_type"),
		BenchResult.text(result, "context.is_debug_build"),
		BenchResult.text(result, "context.is_editor_build"),
	]


func _profile_table() -> PackedStringArray:
	var rows: Array[Array] = [
		[["`high`"], BASELINE], [["`medium`"], ["quality_medium"]], [["`low`"], ["quality_low"]],
	]
	return _table(["Profile"], rows, ["Frame mean ms", "Median ms", "p95 ms", "p99 ms",
			"Against 4.165 ms", "Max ms", "1 % low FPS", "Hitches over 33 ms",
			"Hitches over 50 ms", "Render CPU ms", "Render GPU ms", "Draw calls", "Primitives",
			"Video memory MiB"])


func _block_table() -> PackedStringArray:
	var rows: Array[Array] = []
	for group: String in BASELINE:
		var first: Dictionary = _runs["%s_warm1" % group]
		var last: Dictionary = _runs["%s_warm3" % group]
		rows.append([["`%s_warm1` to `_warm3`" % group, "%s to %s" % [
				BenchResult.text(first, "run.started_utc").get_slice("T", 1),
				BenchResult.text(last, "run.started_utc").get_slice("T", 1)]], [group]])
	return _table(["Block", "Scene ready, UTC"], rows, ["Frame mean ms", "p95 ms", "p99 ms",
			"1 % low FPS", "Render CPU ms", "Render GPU ms"])


## One row per cold run: its start-up record beside the median of the warm runs.
func _cold_table(cold_groups: Array, warm_groups: Array, names: Array) -> PackedStringArray:
	var pairs: Dictionary = {
		"Scene ready ms": ["startup.time_to_scene_ready_ms", "%.0f"],
		"Composition build ms": ["startup.composition_build_ms", "%.1f"],
		"First frame ms": ["startup.first_frame_ms", "%.1f"],
		"Worst warm-up frame ms": ["startup.worst_warmup_frame_ms", "%.1f"],
		"Pipeline compilations before the measured interval": [
			"pipeline_compilations.during_warmup.total", "%.0f"],
	}
	var titles: PackedStringArray = ["Profile", "Cold run"]
	for title: String in pairs:
		titles.append("%s: cold / warm median" % title)
	titles.append_array(PackedStringArray([
		"Compilations inside the measured interval: cold", "Cold frame mean ms", "Cold p95 ms",
		"Cold p99 ms", "Cold max ms", "Cold 1 % low FPS", "Cold hitches over 33 ms",
	]))
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for index: int in cold_groups.size():
		var name: String = "%s_cold1" % cold_groups[index]
		var cold: Dictionary = _runs.get(name, {})
		var groups: Array = warm_groups[index]
		var warm: Array[Dictionary] = _warm(groups)
		var cells: PackedStringArray = ["`%s`" % names[index], "`%s.json`" % name]
		for title: String in pairs:
			var pair: Array = pairs[title]
			var pattern: String = pair[1]
			cells.append("%s / %s" % [pattern % BenchResult.number(cold, pair[0]),
					pattern % BenchStats.median_of(_values(warm, pair[0]))])
		cells.append("%.0f" % BenchResult.number(
				cold, "pipeline_compilations.during_measurement.total"))
		cells.append("%.4f" % BenchResult.number(cold, "frame_time_ms.mean"))
		cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.p95"))
		cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.p99"))
		cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.max"))
		cells.append("%.2f" % BenchResult.number(cold, "frame_time_ms.one_percent_low_fps"))
		cells.append("%.0f" % BenchResult.number(cold, "frame_time_ms.hitches_over_33_ms"))
		lines.append(_row(cells))
	return lines


## The group of each cumulative layer step; the last step is the baseline configuration.
func _layer_groups(count: int) -> Array:
	if count == 7:
		return BASELINE
	return ["layers_%d_%s" % [count, BenchArgs.LAYERS[count - 1]]]


func _layer_table() -> PackedStringArray:
	var rows: Array[Array] = []
	for count: int in range(1, 8):
		var groups: Array = _layer_groups(count)
		var first: Dictionary = _warm(groups)[0]
		var label: String = "`track`" if count == 1 else "+ `%s`" % BenchArgs.LAYERS[count - 1]
		rows.append([[label, "%d" % int(BenchResult.number(first, "composition.nodes")),
				"%d" % int(BenchResult.number(first, "composition.mesh_instances")),
				"%d" % int(BenchResult.number(first, "composition.multimesh_instances")),
				"%d" % int(BenchResult.number(first, "composition.particle_count"))], groups])
	return _table(["Layers", "Nodes built", "Mesh instances", "MultiMesh instances",
			"Particles"], rows, ["Frame mean ms", "p99 ms", "1 % low FPS", "Render CPU ms",
			"Render GPU ms", "Draw calls", "Primitives", "Objects in frame"])


func _layer_delta_table() -> PackedStringArray:
	var paths: Dictionary = {
		"Frame mean ms": ["frame_time_ms.mean", "%+.4f"], "p99 ms": ["frame_time_ms.p99", "%+.3f"],
		"Render CPU ms": ["render_cpu_ms.mean", "%+.4f"],
		"Render GPU ms": ["render_gpu_ms.mean", "%+.4f"],
		"Draw calls": ["render_counts.draw_calls.mean", "%+.0f"],
		"Primitives": ["render_counts.primitives.mean", "%+.0f"],
		"Objects in frame": ["render_counts.objects.mean", "%+.0f"],
	}
	var titles: PackedStringArray = ["Layer added"]
	titles.append_array(PackedStringArray(paths.keys()))
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for count: int in range(2, 8):
		var cells: PackedStringArray = ["`%s`" % BenchArgs.LAYERS[count - 1]]
		for title: String in paths:
			var pair: Array = paths[title]
			var pattern: String = pair[1]
			cells.append(pattern % (_median(_layer_groups(count), pair[0])
					- _median(_layer_groups(count - 1), pair[0])))
		lines.append(_row(cells))
	return lines


func _pixels(groups: Array) -> String:
	var size: Array = BenchResult.lookup(_warm(groups)[0], "context.render_3d_size")
	return "%dx%d = %s" % [int(size[0]), int(size[1]), _grouped(float(size[0]) * float(size[1]))]


func _resolution_table() -> PackedStringArray:
	var scale_2: Array = ["proxy_representative_scale2"]
	var rows: Array[Array] = [
		[["1280x720, render scale 1.0", _pixels(["res_720p"])], ["res_720p"]],
		[["1920x1080, render scale 1.0", _pixels(BASELINE)], BASELINE],
		[["1920x1080, render scale 2.0 (GPU-load proxy)", _pixels(scale_2)], scale_2],
	]
	return _table(["Root viewport and render scale", "3D pixels"], rows, ["Frame mean ms",
			"Median ms", "p95 ms", "p99 ms", "1 % low FPS", "Render CPU ms", "Render GPU ms",
			"Video memory MiB", "Texture memory MiB"])


func _proxy_table() -> PackedStringArray:
	var rows: Array[Array] = [
		[["`representative`", "1.0"], BASELINE],
		[["`representative`", "2.0 (GPU-load proxy)"], ["proxy_representative_scale2"]],
		[["`heavy`", "1.0"], ["heavy_scale1"]],
		[["`heavy`", "2.0 (GPU-load proxy)"], ["proxy_heavy_scale2"]],
	]
	return _table(["Preset", "Render scale"], rows, ["Frame mean ms", "p95 ms", "p99 ms",
			"Against 4.165 ms", "1 % low FPS", "Render CPU ms", "Render GPU ms", "Draw calls",
			"Primitives", "Video memory MiB"])


## Density text -> groups, for one render scale. Density 1 is the baseline configuration at
## render scale 1.0 and the proxy configuration at render scale 2.0 (rule 4).
func _density_groups(scale: int) -> Dictionary:
	if scale == 1:
		return {
			"0.5": ["density_0p5_scale1"], "1": BASELINE, "2": ["density_2_scale1"],
			"4": ["density_4_scale1"], "8": ["density_8_scale1"], "16": ["density_16_scale1"],
			"32": ["density_32_scale1"],
		}
	return {
		"0.5": ["density_0p5_scale2"], "1": ["proxy_representative_scale2"],
		"2": ["density_2_scale2"], "4": ["density_4_scale2"], "8": ["density_8_scale2"],
	}


func _density_table(scale: int) -> PackedStringArray:
	var rows: Array[Array] = []
	var groups: Dictionary = _density_groups(scale)
	for density: String in groups:
		rows.append([[density], groups[density]])
	return _table(["Density"], rows, ["p99 ms", "Against 4.165 ms", "Frame mean ms",
			"1 % low FPS", "Render CPU ms", "Render GPU ms", "Draw calls", "Primitives",
			"Objects in frame", "Nodes", "Video memory MiB"])


func _budget_density_table() -> PackedStringArray:
	var titles: PackedStringArray = [
		"Density", "p99 ms at render scale 1.0", "p99 ms at render scale 2.0 (GPU-load proxy)",
		"Inside 4.165 ms at both",
	]
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	var scale_1: Dictionary = _density_groups(1)
	var scale_2: Dictionary = _density_groups(2)
	for density: String in scale_1:
		var first: PackedFloat64Array = _values(_warm(scale_1[density]), "frame_time_ms.p99")
		var cells: PackedStringArray = [density, _spread(first, "%.3f")]
		var inside: bool = BenchStats.median_of(first) <= UNRESERVED_MS
		if scale_2.has(density):
			var second: PackedFloat64Array = _values(_warm(scale_2[density]), "frame_time_ms.p99")
			cells.append(_spread(second, "%.3f"))
			inside = inside and BenchStats.median_of(second) <= UNRESERVED_MS
			cells.append("**yes**" if inside else "no")
		else:
			cells.append("not run")
			cells.append("no" if not inside else "not established: not run at render scale 2.0")
		lines.append(_row(cells))
	return lines


## The limit of a budget row: the largest value that any warm run at the budget density
## recorded. A value that depends on the render scale is taken from render scale 1.0 only;
## every other value is taken over the runs of both render scales (two configurations, which
## is why this reads the runs without the one-configuration check of `_warm`).
func _budget_value(row: Array) -> float:
	var groups: Array = BUDGET_SCALE_1 if row[2] else BUDGET_BOTH_SCALES
	return _highest(_values(_runs_of(groups), row[1]))


func _budget_text(row: Array, value: float) -> String:
	if row[2]:
		return "%s (%.1f MiB)" % [_grouped(value), value / MIB]
	return _grouped(value)


func _budget_table() -> PackedStringArray:
	var titles: PackedStringArray = [
		"Quantity", "Path in the result", "Provisional budget: density 4",
		"Representative composition: density 1", "Representative as a share of the budget",
		"Changes with `--density`",
	]
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for row: Array in BUDGET_ROWS:
		var budget: float = _budget_value(row)
		var representative: float = _highest(_values(_warm(BASELINE), row[1]))
		var sparse: float = _highest(_values(_warm(["density_0p5_scale1"]), row[1]))
		var dense: float = _highest(_values(_warm(["density_32_scale1"]), row[1]))
		lines.append(_row(PackedStringArray([
			str(row[0]), "`%s`" % row[1], _budget_text(row, budget),
			_budget_text(row, representative), "%.0f %%" % (representative / budget * 100.0),
			"yes" if not is_equal_approx(sparse, dense) else "no",
		])))
	return lines


func _budget_memory_table() -> PackedStringArray:
	var titles: PackedStringArray = [
		"Path in the result", "Density 4 at render scale 1.0: the budget",
		"Density 4 at render scale 2.0: the proxy, not a budget",
		"Density 1 at render scale 1.0", "Density 1 at render scale 2.0",
	]
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for path: String in ["memory.video_bytes.max", "memory.texture_bytes.max",
			"memory.buffer_bytes.max", "memory.static_bytes.max"]:
		var cells: PackedStringArray = ["`%s`" % path]
		for groups: Array in [["density_4_scale1"], ["density_4_scale2"], BASELINE,
				["proxy_representative_scale2"]]:
			var value: float = _highest(_values(_warm(groups), path))
			cells.append("%s (%.1f MiB)" % [_grouped(value), value / MIB])
		lines.append(_row(cells))
	return lines


func _response_table() -> PackedStringArray:
	var steps: Array[Array] = [
		["1280x720 to 1920x1080 (2.25 times the pixels), density 1", ["res_720p"], BASELINE],
		["Render scale 1.0 to 2.0 (4 times the pixels), density 1", BASELINE,
			["proxy_representative_scale2"]],
		["Render scale 1.0 to 2.0, density 4", ["density_4_scale1"], ["density_4_scale2"]],
		["Render scale 1.0 to 2.0, density 8", ["density_8_scale1"], ["density_8_scale2"]],
		["Profile `high` to `medium`, 1920x1080", BASELINE, ["quality_medium"]],
		["Profile `high` to `low`, 1920x1080", BASELINE, ["quality_low"]],
		["Layers: `track` alone to all seven", ["layers_1_track"], BASELINE],
		["Density 1 to 4, render scale 1.0", BASELINE, ["density_4_scale1"]],
		["Density 4 to 32, render scale 1.0", ["density_4_scale1"], ["density_32_scale1"]],
		["Density 1 to 8, render scale 2.0", ["proxy_representative_scale2"],
			["density_8_scale2"]],
	]
	var paths: Dictionary = {
		"Frame mean ms": "frame_time_ms.mean", "Render CPU ms": "render_cpu_ms.mean",
		"Render GPU ms": "render_gpu_ms.mean",
	}
	var titles: PackedStringArray = ["Step"]
	for title: String in paths:
		titles.append("%s: from, to (difference)" % title)
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for step: Array in steps:
		var cells: PackedStringArray = [str(step[0])]
		for title: String in paths:
			var from: float = _median(step[1], paths[title])
			var to: float = _median(step[2], paths[title])
			cells.append("%.4f, %.4f (%+.4f)" % [from, to, to - from])
		lines.append(_row(cells))
	return lines


func _metric_table(groups: Array) -> PackedStringArray:
	var runs: Array[Dictionary] = _warm(groups)
	var titles: PackedStringArray = [
		"Metric", "Path in the result", "Median (min–max) of %d warm runs" % runs.size(),
	]
	var lines: PackedStringArray = [_row(titles), _rule(titles.size())]
	for metric: Array in METRIC_LIST:
		lines.append(_row(PackedStringArray([str(metric[0]), "`%s`" % metric[1],
				_spread(_values(runs, metric[1], metric[3]), metric[2])])))
	lines.append(_row(PackedStringArray(["Network rates", "`network.status`",
			BenchResult.text(runs[0], "network.status")])))
	return lines


func _exported_table() -> PackedStringArray:
	var rows: Array[Array] = [
		[["1", "1.0"], EXPORTED_SCALE_1],
		[["1", "2.0 (GPU-load proxy)"], EXPORTED_SCALE_2],
		[["4", "1.0"], ["exported_density_4_scale1"]],
		[["4", "2.0 (GPU-load proxy)"], ["exported_density_4_scale2"]],
		[["8", "2.0 (GPU-load proxy)"], ["exported_density_8_scale2"]],
	]
	return _table(["Density", "Render scale"], rows, ["Frame mean ms", "Median ms", "p95 ms",
			"p99 ms", "Against 4.165 ms", "Max ms", "1 % low FPS", "Render CPU ms",
			"Render GPU ms", "Draw calls", "Primitives", "Video memory MiB",
			"Static memory MiB"])


## Once the budget file exists: its limits must be exactly the values of `BUDGET_ROWS` plus the
## unreserved share for the p99 frame time, and every run at the budget density at render
## scale 1.0 and every run of the baseline configuration must be inside it.
func _check_budget_file() -> void:
	if not FileAccess.file_exists(BUDGET_FILE):
		print("BUDGET_FILE_CHECK skipped: %s does not exist yet" % BUDGET_FILE)
		return
	var budget: Dictionary = BenchCompare.load_budget(BUDGET_FILE)
	if budget.has("load_error"):
		_problems.append("budget file: %s" % budget["load_error"])
		return
	var expected: Dictionary = {"frame_time_ms.p99": UNRESERVED_MS}
	for row: Array in BUDGET_ROWS:
		expected[row[1]] = _budget_value(row)
	var limits: Array = budget["limits"]
	var equal: int = 0
	for entry: Variant in limits:
		var limit: Dictionary = entry
		var metric: String = str(limit["metric"])
		if not expected.has(metric) or not limit.has("max") or limit.has("min"):
			_problems.append("budget file: unexpected limit on %s" % metric)
		elif not is_equal_approx(float(limit["max"]), float(expected[metric])):
			_problems.append("budget file: %s is %s, the runs give %s" % [
					metric, limit["max"], expected[metric]])
		else:
			equal += 1
	if limits.size() != expected.size():
		_problems.append("budget file: %d limits, expected %d" % [limits.size(), expected.size()])
	if budget.get("provisional") != true:
		_problems.append("budget file: not marked provisional")
	var inside: int = 0
	var checked: int = 0
	var groups: Array = BASELINE + BUDGET_SCALE_1
	for run: Dictionary in _runs_of(groups):
		checked += 1
		if int(BenchCompare.check_budget(run, budget)["breaches"]) == 0:
			inside += 1
		else:
			_problems.append("budget file: %s breaches it" % BenchResult.text(run, "context.label"))
	var proxy_breaches: PackedStringArray = PackedStringArray()
	for run: Dictionary in _warm(["density_4_scale2"]):
		for row: Dictionary in BenchCompare.check_budget(run, budget)["rows"]:
			if str(row["status"]) != "ok" and not proxy_breaches.has(str(row["metric"])):
				proxy_breaches.append(str(row["metric"]))
	print("BUDGET_FILE_CHECK limits=%d equal_to_the_runs=%d runs_inside=%d/%d" % [
			limits.size(), equal, inside, checked]
			+ " limits_breached_by_the_runs_at_render_scale_2=%s" % (
			"none" if proxy_breaches.is_empty() else ",".join(proxy_breaches)))


## Once a document exists: every table row written for it must stand in it unchanged.
func _check_documents(sections: Array[Dictionary]) -> void:
	for key: String in DOCUMENTS:
		var path: String = DOCUMENTS[key]
		if not FileAccess.file_exists(path):
			print("DOCUMENT_CHECK %s skipped: the file does not exist yet" % key)
			continue
		var document: PackedStringArray = PackedStringArray()
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			document.append(line.strip_edges(false, true))
		var rows: int = 0
		var found: int = 0
		for section: Dictionary in sections:
			if not (section["documents"] as Array).has(key):
				continue
			for line: String in section["lines"]:
				rows += 1
				if document.has(line):
					found += 1
				else:
					_problems.append("row missing in %s: %s" % [path.get_file(), line.left(90)])
		print("DOCUMENT_CHECK %s table_rows=%d found_unchanged=%d" % [key, rows, found])
