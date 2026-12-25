extends SceneTree
## Evidence script of task 01-renderer-repeat. Supplementary condition D, outside TD-017: the 16
## result files of `supplementary/` (`--preset=stress_heavy --render-scale=2.0 --quality=medium`,
## exported release build). It checks each run as `check_runs.gd` does (method, driver, viewport,
## VSync, frame cap, valid measurement, seed, preset, quality, render scale, build type, the
## command and the `BENCH_RESULT` line quoted once in COMMANDS.md), compares the listed settings
## that each run recorded, and writes `supplementary_tables.md`. It writes nothing else.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/supplementary_tables.gd

const EV: String = "res://development/autonomy/evidence/01-renderer-repeat"
const BUILD: String = "tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe"
const ARGS: String = "--preset=stress_heavy --render-scale=2.0 --quality=medium --seed=20261222 --warmup=5 --duration=20"
const KINDS: PackedStringArray = ["cold1", "warm1", "warm2", "warm3"]
const NUMBERS: Dictionary = {
	"context.max_fps": 0.0, "context.seed": 20261222.0, "context.render_scale.applied": 2.0,
	"run.warmup_seconds": 5.0, "run.duration_seconds": 20.0,
}
const CANDIDATES: Array[Dictionary] = [
	{"id": "forward_plus_d3d12", "title": "Forward+ on D3D12 (incumbent)", "method": "forward_plus",
		"driver": "d3d12", "flags": ""},
	{"id": "mobile_d3d12", "title": "Mobile on D3D12", "method": "mobile", "driver": "d3d12",
		"flags": "--rendering-method mobile "},
	{"id": "forward_plus_vulkan", "title": "Forward+ on Vulkan", "method": "forward_plus",
		"driver": "vulkan", "flags": "--rendering-driver vulkan "},
	{"id": "compatibility_opengl", "title": "Compatibility on OpenGL",
		"method": "gl_compatibility", "driver": "opengl3",
		"flags": "--rendering-driver opengl3 --rendering-method gl_compatibility "},
]

var _problems: PackedStringArray = PackedStringArray()
var _log: PackedStringArray = PackedStringArray()
var _warm: Dictionary = {}
var _settings: Dictionary = {}


func _initialize() -> void:
	for line: String in FileAccess.get_file_as_string(EV + "/COMMANDS.md").split("\n"):
		_log.append(line.strip_edges(false, true))
	for candidate: Dictionary in CANDIDATES:
		_warm[candidate["id"]] = []
		for kind: String in KINDS:
			_read(candidate, kind)
	var lines: PackedStringArray = [
		"# Supplementary condition D of task 01-renderer-repeat (outside TD-017)",
		"",
		"Written by `supplementary_tables.gd` from the 16 files of `supplementary/`. Do not edit by",
		"hand. **Exported release build** `builds/renderer_repeat/renderer_repeat.exe`;",
		"`--preset=stress_heavy --render-scale=2.0 --quality=medium`. Cells are `median (min–max)` of",
		"the three warm runs (nearest rank). Not a condition of TD-017 and not part of its test.",
		"",
		"## Warm runs, exported release build",
		"",
		"| Configuration | p99 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | `not_available` | p99 median minus incumbent, ms | Ranges overlap with the incumbent |",
		"|---|---|---|---|---|---|---|---|---|---|",
	]
	var base: PackedFloat64Array = _values(_warm[CANDIDATES[0]["id"]], "frame_time_ms.p99")
	for candidate: Dictionary in CANDIDATES:
		var warm: Array = _warm[candidate["id"]]
		var p99: PackedFloat64Array = _values(warm, "frame_time_ms.p99")
		var difference: String = "–"
		var overlap: String = "–"
		if candidate["id"] != CANDIDATES[0]["id"]:
			difference = "%+.3f" % (BenchStats.median_of(p99) - BenchStats.median_of(base))
			overlap = "yes" if maxf(_low(p99), _low(base)) <= minf(_high(p99), _high(base)) else "no"
		var missing: PackedStringArray = PackedStringArray()
		for run: Dictionary in warm:
			var text: String = str(BenchResult.lookup(run, "context.quality.not_available"))
			if not missing.has(text):
				missing.append(text)
		lines.append("| %s |" % " | ".join(PackedStringArray([str(candidate["title"]),
				_spread(p99, "%.3f"), _spread(_values(warm, "frame_time_ms.mean"), "%.4f"),
				_spread(_values(warm, "frame_time_ms.one_percent_low_fps"), "%.2f"),
				_spread(_values(warm, "render_cpu_ms.mean"), "%.4f"),
				_spread(_values(warm, "render_gpu_ms.mean"), "%.4f"),
				_spread(_values(warm, "render_counts.draw_calls.mean"), "%.0f"),
				"; ".join(missing), difference, overlap])))
	lines.append_array(PackedStringArray(["",
			"## The listed settings that each configuration recorded (`context.quality`)", "",
			"| Configuration | Recorded settings (identical in its four runs) |", "|---|---|"]))
	var reference: String = str(_settings.get(CANDIDATES[0]["id"], ""))
	var differing: int = 0
	for candidate: Dictionary in CANDIDATES:
		var text: String = str(_settings.get(candidate["id"], ""))
		if text != reference:
			differing += 1
		lines.append("| %s | `%s` |" % [candidate["title"], text])
	lines.append("")
	lines.append("Configurations whose recorded settings differ from the incumbent's: %d." % differing)
	var out: FileAccess = FileAccess.open(EV + "/supplementary_tables.md", FileAccess.WRITE)
	out.store_string("\n".join(lines) + "\n")
	out.close()
	for problem: String in _problems:
		print("PROBLEM %s" % problem)
	print("SUPPLEMENTARY files=16 problems=%d configurations_with_other_settings=%d" % [
			_problems.size(), differing])
	print("SUPPLEMENTARY_OK" if _problems.is_empty() else "SUPPLEMENTARY_FAILED")
	quit(0 if _problems.is_empty() else 1)


func _read(candidate: Dictionary, kind: String) -> void:
	var name: String = "%s_d_heavy_scale2_medium_%s" % [candidate["id"], kind]
	var result: Dictionary = BenchResult.load_file("%s/supplementary/%s.json" % [EV, name])
	if result.has("load_error"):
		_problems.append("%s: %s" % [name, result["load_error"]])
		return
	var expected: Dictionary = {
		"context.rendering_method": candidate["method"], "context.rendering_driver": candidate["driver"],
		"context.vsync_mode": "disabled", "context.quality.name": "medium",
		"context.preset": "stress_heavy", "context.run_kind": kind.left(4), "context.label": name,
		"context.engine_build_type": "release", "context.is_editor_build": "false",
		"valid_render_measurement": "true",
	}
	var size: Variant = BenchResult.lookup(result, "context.root_viewport_size")
	if not (size is Array) or (size as Array).size() != 2 or int((size as Array)[0]) != 1920 \
			or int((size as Array)[1]) != 1080:
		_problems.append("%s: root viewport is %s" % [name, str(size)])
	for path: String in expected:
		if BenchResult.text(result, path) != str(expected[path]):
			_problems.append("%s: %s is %s" % [name, path, BenchResult.text(result, path)])
	for path: String in NUMBERS:
		if not is_equal_approx(BenchResult.number(result, path), float(NUMBERS[path])):
			_problems.append("%s: %s is %s" % [name, path, BenchResult.number(result, path)])
	var quality: Variant = (BenchResult.lookup(result, "context.quality") as Dictionary).duplicate(true)
	var settings: String = JSON.stringify(quality, "", true)
	if _settings.has(candidate["id"]) and _settings[candidate["id"]] != settings:
		_problems.append("%s: settings differ from its other runs" % name)
	_settings[candidate["id"]] = settings
	var engine: String = "%s %s--resolution 1920x1080 --disable-vsync%s" % [BUILD, candidate["flags"],
			" --clear-shader-cache" if kind == "cold1" else ""]
	var command: String = "$ %s -- --run=benchmark %s --run-kind=%s --label=%s --out=results/supplementary/%s.json" % [
			engine, ARGS, kind.left(4), name, name]
	if _log.count(command) != 1:
		_problems.append("%s: its command is not exactly once in COMMANDS.md" % name)
	var logged: int = 0
	for line: String in _log:
		if line.begins_with("BENCH_RESULT ") and line.contains(" label=%s " % name) \
				and line.contains(" p99_ms=%s " % str(BenchResult.lookup(result, "frame_time_ms.p99"))):
			logged += 1
	if logged != 1:
		_problems.append("%s: %d matching BENCH_RESULT lines in COMMANDS.md, expected 1" % [name, logged])
	if kind != "cold1":
		var warm: Array = _warm[candidate["id"]]
		warm.append(result)


func _values(runs: Array, path: String) -> PackedFloat64Array:
	var values: PackedFloat64Array = PackedFloat64Array()
	for run: Dictionary in runs:
		values.append(BenchResult.number(run, path))
	return values


func _low(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[0]


func _high(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[sorted.size() - 1]


func _spread(values: PackedFloat64Array, pattern: String) -> String:
	return "%s (%s–%s)" % [pattern % BenchStats.median_of(values), pattern % _low(values),
			pattern % _high(values)]
