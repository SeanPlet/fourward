extends SceneTree
## Review script of REV-00-renderer-selection: an independent re-derivation.
## It parses the result files of the reviewed task with the engine's JSON parser only (no class
## of the project and no code of the builder), applies TD-017 item 3 to each of the 48 files,
## checks the internal consistency of every file, compares the log and the index with the
## files, recomputes every table of docs/RENDERER_DECISION.md and compares it cell by cell.
## It reads the builder's files and writes one report into the reviewer's own folder.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-renderer-selection/verify_runs.gd

const EV: String = "res://development/autonomy/evidence/00-renderer-selection"
const OWN: String = "res://development/autonomy/evidence/REV-00-renderer-selection"
const DOC: String = "res://docs/RENDERER_DECISION.md"
const DASH: String = "–"
const MATERIAL_MS: float = 0.83
const SCENE: String = "res://scenes/benchmark/benchmark.tscn"
const KINDS: PackedStringArray = ["cold1", "warm1", "warm2", "warm3"]
const CANDIDATES: Array[Dictionary] = [
	{"id": "forward_plus_d3d12", "title": "Forward+ on D3D12 (incumbent)",
		"method": "forward_plus", "driver": "d3d12",
		"command": "tools/dev/capture " + SCENE + " --resolution 1920x1080 --disable-vsync"},
	{"id": "mobile_d3d12", "title": "Mobile on D3D12", "method": "mobile", "driver": "d3d12",
		"command": "tools/dev/capture " + SCENE
				+ " --rendering-method mobile --resolution 1920x1080 --disable-vsync"},
	{"id": "forward_plus_vulkan", "title": "Forward+ on Vulkan", "method": "forward_plus",
		"driver": "vulkan", "command": "tools/dev/godot --rendering-driver vulkan " + SCENE
				+ " --resolution 1920x1080 --disable-vsync"},
	{"id": "compatibility_opengl", "title": "Compatibility on OpenGL",
		"method": "gl_compatibility", "driver": "opengl3",
		"command": "tools/dev/godot --rendering-driver opengl3 --rendering-method"
				+ " gl_compatibility " + SCENE + " --resolution 1920x1080 --disable-vsync"},
]
const CONDITIONS: Array[Dictionary] = [
	{"id": "a_representative", "letter": "A", "preset": "representative", "scale": 1.0,
		"section": "### 4.1"},
	{"id": "b_heavy", "letter": "B", "preset": "heavy", "scale": 1.0, "section": "### 4.2"},
	{"id": "c_heavy_scale2", "letter": "C", "preset": "heavy", "scale": 2.0,
		"section": "### 4.3"},
]
## Columns of the warm tables: [dotted path, factor, tolerance of the printed cell].
const WARM_COLUMNS: Array[Array] = [
	["frame_time_ms.mean", 1.0, 0.000051],
	["frame_time_ms.p95", 1.0, 0.00051],
	["frame_time_ms.p99", 1.0, 0.00051],
	["frame_time_ms.one_percent_low_fps", 1.0, 0.0051],
	["render_cpu_ms.mean", 1.0, 0.000051],
	["render_gpu_ms.mean", 1.0, 0.000051],
	["render_counts.draw_calls.mean", 1.0, 0.5],
	["memory.video_bytes.mean", 1.0 / 1048576.0, 0.051],
]

var _problems: PackedStringArray = PackedStringArray()
var _report: PackedStringArray = PackedStringArray()
var _checks: int = 0
## Run name -> parsed result.
var _runs: Dictionary = {}


func _initialize() -> void:
	_load_runs()
	_check_files_one_by_one()
	_check_same_machine_and_composition()
	_check_timeline()
	_check_log()
	_check_index()
	var rows: Array[Dictionary] = _document_rows()
	_check_warm_tables(rows)
	_check_cold_table(rows)
	_check_not_available(rows)
	_check_item_5_and_6(rows)
	_check_supplementary(rows)
	for problem: String in _problems:
		_say("PROBLEM %s" % problem)
	_say("REVIEW_VERIFY checks=%d problems=%d" % [_checks, _problems.size()])
	_say("REVIEW_VERIFY_OK" if _problems.is_empty() else "REVIEW_VERIFY_FAILED")
	var out: FileAccess = FileAccess.open(OWN + "/verify_runs_output.txt", FileAccess.WRITE)
	if out != null:
		out.store_string("\n".join(_report) + "\n")
		out.close()
	quit(0 if _problems.is_empty() else 1)


func _say(text: String) -> void:
	print(text)
	_report.append(text)


func _expect(condition: bool, text: String) -> void:
	_checks += 1
	if not condition:
		_problems.append(text)


func _at(data: Variant, path: String) -> Variant:
	var current: Variant = data
	for part: String in path.split("."):
		if not (current is Dictionary):
			return null
		var holder: Dictionary = current
		if not holder.has(part):
			return null
		current = holder[part]
	return current


func _num(data: Variant, path: String) -> float:
	var value: Variant = _at(data, path)
	if value is float or value is int:
		return float(value)
	return NAN


func _text(data: Variant, path: String) -> String:
	var value: Variant = _at(data, path)
	return "<missing>" if value == null else str(value)


func _is_size(data: Variant, path: String, width: int, height: int) -> bool:
	var value: Variant = _at(data, path)
	if not (value is Array):
		return false
	var list: Array = value
	return list.size() == 2 and int(list[0]) == width and int(list[1]) == height


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		var result: Dictionary = parsed
		return result
	return {}


func _run_name(candidate: Dictionary, condition: Dictionary, kind: String) -> String:
	return "%s_%s_%s" % [candidate["id"], condition["id"], kind]


func _load_runs() -> void:
	var expected: PackedStringArray = PackedStringArray()
	for candidate: Dictionary in CANDIDATES:
		for condition: Dictionary in CONDITIONS:
			for kind: String in KINDS:
				var run_name: String = _run_name(candidate, condition, kind)
				expected.append(run_name + ".json")
				var run: Dictionary = _read_json("%s/bench/%s.json" % [EV, run_name])
				_expect(not run.is_empty(), "%s: file missing or not a JSON object" % run_name)
				_runs[run_name] = run
	var found: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(EV + "/bench"):
		if file.ends_with(".json"):
			found.append(file)
	_expect(found.size() == 48, "bench/ holds %d JSON files, expected 48" % found.size())
	for file: String in found:
		_expect(expected.has(file), "bench/ holds an unexpected result file: %s" % file)
	_say("FILES json_in_bench=%d expected_names_present=%d" % [found.size(), _runs.size()])


## TD-017 item 3 and the conditions of item 2, and the internal consistency of each file.
func _check_files_one_by_one() -> void:
	var valid: int = 0
	for candidate: Dictionary in CANDIDATES:
		for condition: Dictionary in CONDITIONS:
			for kind: String in KINDS:
				var run_name: String = _run_name(candidate, condition, kind)
				var run: Dictionary = _runs[run_name]
				var before: int = _problems.size()
				_expect(_at(run, "valid_render_measurement") == true,
						"%s: valid_render_measurement is not true" % run_name)
				var reasons: Variant = _at(run, "invalid_reasons")
				_expect(reasons is Array and (reasons as Array).is_empty(),
						"%s: invalid_reasons is not empty" % run_name)
				var texts: Dictionary = {
					"context.rendering_method": candidate["method"],
					"context.rendering_driver": candidate["driver"],
					"context.vsync_mode": "disabled",
					"context.window_mode": "windowed",
					"context.display_server": "Windows",
					"context.quality.name": "high",
					"context.preset": condition["preset"],
					"context.run_kind": kind.left(4),
					"context.label": run_name,
					"run.scenario": "greybox_corridor",
				}
				for path: String in texts:
					_expect(_text(run, path) == str(texts[path]),
							"%s: %s is %s" % [run_name, path, _text(run, path)])
				var numbers: Dictionary = {
					"context.max_fps": 0.0, "context.seed": 20261222.0,
					"context.density": 1.0, "context.render_scale.applied": condition["scale"],
					"context.render_scale.requested": condition["scale"],
					"run.warmup_seconds": 5.0, "run.duration_seconds": 20.0,
					"measured.frames_without_draw": 0.0,
					"frame_time_ms.hitches_over_33_ms": 0.0,
					"pipeline_compilations.during_measurement.total": 0.0,
					"context.window_focus.unfocused_snapshots": 0.0,
				}
				for path: String in numbers:
					_expect(is_equal_approx(_num(run, path), float(numbers[path])),
							"%s: %s is %s" % [run_name, path, _text(run, path)])
				_expect(_is_size(run, "context.root_viewport_size", 1920, 1080),
						"%s: root viewport is %s" % [
								run_name, _text(run, "context.root_viewport_size")])
				_expect(_is_size(run, "context.window_size", 1920, 1080),
						"%s: window is %s" % [run_name, _text(run, "context.window_size")])
				var scaled: int = 2 if is_equal_approx(float(condition["scale"]), 2.0) else 1
				_expect(_is_size(run, "context.render_3d_size", 1920 * scaled, 1080 * scaled),
						"%s: 3D size is %s" % [run_name, _text(run, "context.render_3d_size")])
				_expect(_at(run, "context.window_focus.at_measure_start") == true
						and _at(run, "context.window_focus.at_measure_end") == true,
						"%s: the window had no focus at the start or the end" % run_name)
				_check_consistency(run_name, run)
				if _problems.size() == before:
					valid += 1
	_say("ITEM_3 files_passing_validity_conditions_and_consistency=%d of 48" % valid)


## The numbers of one file must fit each other: a fabricated or edited value would not.
func _check_consistency(run_name: String, run: Dictionary) -> void:
	var samples: float = _num(run, "frame_time_ms.samples")
	_expect(is_equal_approx(samples, _num(run, "measured.frames")) and samples > 1000.0,
			"%s: samples and measured frames differ" % run_name)
	var counts: Variant = _at(run, "frame_time_histogram.counts")
	var total: float = 0.0
	if counts is Array:
		for count: Variant in (counts as Array):
			total += float(count)
	_expect(is_equal_approx(total, samples), "%s: histogram sum %s, samples %s" % [
			run_name, total, samples])
	var seconds: float = _num(run, "measured.seconds")
	var from_mean: float = _num(run, "frame_time_ms.mean") * samples / 1000.0
	_expect(absf(from_mean - seconds) <= 0.0015 and seconds >= 20.0 and seconds < 20.02,
			"%s: mean x samples = %.4f s, measured %.4f s" % [run_name, from_mean, seconds])
	var low: float = _num(run, "frame_time_ms.min")
	var median: float = _num(run, "frame_time_ms.median")
	var p95: float = _num(run, "frame_time_ms.p95")
	var p99: float = _num(run, "frame_time_ms.p99")
	var high: float = _num(run, "frame_time_ms.max")
	_expect(low <= median and median <= p95 and p95 <= p99 and p99 <= high,
			"%s: percentiles are not in order" % run_name)
	var one_percent: float = _num(run, "frame_time_ms.one_percent_low_fps")
	_expect(one_percent <= 1000.0 / p99 * 1.001 and one_percent >= 1000.0 / high * 0.999,
			"%s: 1 %% low %s does not lie between 1000/max and 1000/p99" % [
					run_name, one_percent])
	_expect(is_equal_approx(_num(run, "frame_time_ms.one_percent_low_samples"),
			ceilf(0.01 * samples)), "%s: wrong number of 1 %% low samples" % run_name)
	_expect(is_equal_approx(_num(run, "frame_time_ms.mean_fps"),
			snappedf(1000.0 / _num(run, "frame_time_ms.mean"), 0.01))
			or absf(_num(run, "frame_time_ms.mean_fps")
			- 1000.0 / _num(run, "frame_time_ms.mean")) < 0.05,
			"%s: mean FPS does not fit the mean" % run_name)
	_expect(_num(run, "render_gpu_ms.mean") > 0.0 and _num(run, "render_cpu_ms.mean") > 0.0
			and _num(run, "render_counts.draw_calls.min") > 0.0,
			"%s: a render metric is zero" % run_name)
	_expect(_num(run, "render_gpu_ms.mean") < _num(run, "frame_time_ms.mean")
			and _num(run, "render_cpu_ms.mean") < _num(run, "frame_time_ms.mean"),
			"%s: a render time is above the mean frame time" % run_name)


func _check_same_machine_and_composition() -> void:
	var machine_paths: PackedStringArray = [
		"context.cpu_name", "context.cpu_logical_cores", "context.ram_bytes",
		"context.os_version", "context.gpu_name", "context.gpu_driver_version",
		"context.engine_version", "context.engine_build_type", "context.is_editor_build",
		"context.is_debug_build", "context.screen_refresh_hz", "context.screen_size",
		"context.physics_ticks_per_second",
	]
	var first: Dictionary = _runs[_run_name(CANDIDATES[0], CONDITIONS[0], KINDS[0])]
	var machine: PackedStringArray = PackedStringArray()
	for path: String in machine_paths:
		machine.append("%s=%s" % [path.get_slice(".", 1), _text(first, path)])
		for run_name: String in _runs:
			_expect(_text(_runs[run_name], path) == _text(first, path),
					"%s: %s differs from the first file" % [run_name, path])
	_say("MACHINE %s" % " | ".join(machine))
	for condition: Dictionary in CONDITIONS:
		var hashes: PackedStringArray = PackedStringArray()
		for candidate: Dictionary in CANDIDATES:
			for kind: String in KINDS:
				var text: String = _text(
						_runs[_run_name(candidate, condition, kind)], "composition.hash")
				if not hashes.has(text):
					hashes.append(text)
		_expect(hashes.size() == 1, "condition %s: %d composition hashes" % [
				condition["letter"], hashes.size()])
		_say("COMPOSITION condition=%s hash=%s" % [
				condition["letter"], ",".join(hashes).left(12)])


## Start times have a resolution of one second. A run lasts 5 s + 20 s after its scene is
## ready, so two runs whose scenes were ready less than 25 s apart would have overlapped.
func _check_timeline() -> void:
	var times: Array[int] = []
	var names: Dictionary = {}
	for run_name: String in _runs:
		var ready: int = Time.get_unix_time_from_datetime_string(
				_text(_runs[run_name], "run.started_utc"))
		_expect(not names.has(ready), "%s: same start second as %s" % [
				run_name, str(names.get(ready, ""))])
		names[ready] = run_name
		times.append(ready)
	times.sort()
	var smallest: int = 1 << 30
	var largest: int = 0
	var pair: String = ""
	for index: int in range(1, times.size()):
		var gap: int = times[index] - times[index - 1]
		largest = maxi(largest, gap)
		if gap < smallest:
			smallest = gap
			pair = "%s -> %s" % [names[times[index - 1]], names[times[index]]]
	_expect(smallest >= 25, "two runs were ready only %d s apart: %s" % [smallest, pair])
	_say("TIMELINE first=%s last=%s smallest_distance_s=%d (%s) largest_distance_s=%d" % [
			_text(_runs[names[times[0]]], "run.started_utc"),
			_text(_runs[names[times[times.size() - 1]]], "run.started_utc"),
			smallest, pair, largest])
	var order: PackedStringArray = PackedStringArray()
	for index: int in range(0, times.size(), 4):
		order.append(str(names[times[index]]).trim_suffix("_cold1"))
	_say("ORDER_OF_BLOCKS %s" % " > ".join(order))
	for index: int in times.size():
		var expected_kind: String = KINDS[index % 4]
		_expect(str(names[times[index]]).ends_with(expected_kind),
				"run %d in time order is %s, expected a %s" % [
						index, names[times[index]], expected_kind])


## Every run has exactly one command and one BENCH_RESULT line in the log; the command is the
## command form of its candidate, carries --clear-shader-cache exactly when the run is cold,
## and its user arguments are those that the file recorded.
func _check_log() -> void:
	var lines: PackedStringArray = PackedStringArray()
	for raw: String in FileAccess.get_file_as_string(EV + "/COMMANDS.md").split("\n"):
		lines.append(raw.strip_edges())
	var commands_ok: int = 0
	var results_ok: int = 0
	for candidate: Dictionary in CANDIDATES:
		for condition: Dictionary in CONDITIONS:
			for kind: String in KINDS:
				var run_name: String = _run_name(candidate, condition, kind)
				var run: Dictionary = _runs[run_name]
				var commands: PackedStringArray = PackedStringArray()
				var results: PackedStringArray = PackedStringArray()
				for line: String in lines:
					if line.begins_with("$ ") and (line + " ").contains(
							"--label=%s " % run_name):
						commands.append(line)
					elif line.begins_with("BENCH_RESULT ") and line.contains(
							" label=%s " % run_name):
						results.append(line)
				var user_args: PackedStringArray = PackedStringArray()
				var recorded: Variant = _at(run, "context.user_args")
				if recorded is Array:
					for argument: Variant in (recorded as Array):
						user_args.append(str(argument))
				var expected: String = "$ " + str(candidate["command"])
				if kind == "cold1":
					expected += " --clear-shader-cache"
				expected += " -- " + " ".join(user_args)
				var command_ok: bool = commands.size() == 1 and commands[0] == expected
				_expect(command_ok, "%s: command in the log is not the expected one" % run_name)
				if command_ok:
					commands_ok += 1
				_expect(results.size() == 1, "%s: %d BENCH_RESULT lines in the log" % [
						run_name, results.size()])
				if results.size() != 1:
					continue
				var fields: Dictionary = {}
				for field: String in results[0].split(" "):
					if field.contains("="):
						fields[field.get_slice("=", 0)] = field.get_slice("=", 1)
				var before: int = _problems.size()
				_expect(str(fields.get("valid", "")) == "true"
						and str(fields.get("renderer", "")) == "%s/%s" % [
								candidate["method"], candidate["driver"]]
						and str(fields.get("viewport", "")) == "1920x1080"
						and str(fields.get("run_kind", "")) == kind.left(4),
						"%s: logged line names another renderer, viewport or kind" % run_name)
				var pairs: Dictionary = {
					"frames": "measured.frames", "mean_ms": "frame_time_ms.mean",
					"median_ms": "frame_time_ms.median", "p95_ms": "frame_time_ms.p95",
					"p99_ms": "frame_time_ms.p99", "max_ms": "frame_time_ms.max",
					"low1_fps": "frame_time_ms.one_percent_low_fps",
					"cpu_ms": "render_cpu_ms.mean", "gpu_ms": "render_gpu_ms.mean",
					"draw_calls": "render_counts.draw_calls.mean",
					"primitives": "render_counts.primitives.mean",
				}
				for key: String in pairs:
					_expect(absf(str(fields.get(key, "nan")).to_float()
							- _num(run, str(pairs[key]))) < 0.00001,
							"%s: logged %s=%s, the file has %s" % [
									run_name, key, fields.get(key, "?"),
									_text(run, str(pairs[key]))])
				if _problems.size() == before:
					results_ok += 1
	_say("LOG commands_exactly_as_expected=%d of 48 result_lines_equal_to_files=%d of 48" % [
			commands_ok, results_ok])


func _cells_of(line: String) -> PackedStringArray:
	var cells: PackedStringArray = PackedStringArray()
	var parts: PackedStringArray = line.strip_edges().split("|")
	for index: int in range(1, parts.size() - 1):
		cells.append(parts[index].strip_edges())
	return cells


## bench/INDEX.md lists every run file with candidate, condition, kind, validity and numbers.
func _check_index() -> void:
	var file_rows: Dictionary = {}
	var rows_with_a_file: int = 0
	for raw: String in FileAccess.get_file_as_string(EV + "/bench/INDEX.md").split("\n"):
		if not raw.begins_with("| `"):
			continue
		var cells: PackedStringArray = _cells_of(raw)
		if cells.size() == 27 and cells[0].ends_with(".json`"):
			rows_with_a_file += 1
			file_rows[cells[0].trim_prefix("`").trim_suffix(".json`")] = cells
	_expect(rows_with_a_file == 48, "INDEX.md has %d run rows, expected 48" % rows_with_a_file)
	var equal: int = 0
	for candidate: Dictionary in CANDIDATES:
		for condition: Dictionary in CONDITIONS:
			for kind: String in KINDS:
				var run_name: String = _run_name(candidate, condition, kind)
				var run: Dictionary = _runs[run_name]
				_expect(file_rows.has(run_name), "INDEX.md does not list %s" % run_name)
				if not file_rows.has(run_name):
					continue
				var cells: PackedStringArray = file_rows[run_name]
				var before: int = _problems.size()
				_expect(cells[4] == "%s / %s" % [candidate["method"], candidate["driver"]]
						and cells[5] == "1920x1080" and cells[6] == str(condition["preset"])
						and is_equal_approx(cells[10].to_float(), float(condition["scale"]))
						and cells[11] == kind.left(4) and cells[12] == "valid"
						and cells[9].begins_with("high"),
						"INDEX.md row of %s names other conditions" % run_name)
				var columns: Dictionary = {
					13: "measured.frames", 14: "frame_time_ms.mean", 15: "frame_time_ms.median",
					16: "frame_time_ms.p95", 17: "frame_time_ms.p99", 18: "frame_time_ms.max",
					19: "frame_time_ms.one_percent_low_fps", 22: "render_cpu_ms.mean",
					23: "render_gpu_ms.mean", 24: "render_counts.draw_calls.mean",
					25: "render_counts.primitives.mean",
				}
				for column: int in columns:
					_expect(absf(cells[column].to_float() - _num(run, str(columns[column])))
							< 0.00001, "INDEX.md row of %s: column %d is %s, the file has %s" % [
									run_name, column, cells[column],
									_text(run, str(columns[column]))])
				if _problems.size() == before:
					equal += 1
	_say("INDEX run_rows=%d rows_equal_to_their_files=%d of 48" % [rows_with_a_file, equal])


## Every table row of the decision document, with the heading it stands under.
func _document_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var section: String = ""
	for raw: String in FileAccess.get_file_as_string(DOC).split("\n"):
		var line: String = raw.strip_edges()
		if line.begins_with("#"):
			section = line
		elif line.begins_with("**Item "):
			section = line.get_slice(",", 0)
		elif line.begins_with("|") and not line.begins_with("|---"):
			rows.append({"section": section, "cells": _cells_of(line)})
	return rows


func _find_row(rows: Array[Dictionary], section_prefix: String, first: String,
		second: String = "") -> PackedStringArray:
	for row: Dictionary in rows:
		var section: String = row["section"]
		var cells: PackedStringArray = row["cells"]
		if not section.begins_with(section_prefix) or cells.is_empty() or cells[0] != first:
			continue
		if second != "" and (cells.size() < 2 or cells[1] != second):
			continue
		return cells
	return PackedStringArray()


func _floats_in(cell: String) -> PackedFloat64Array:
	var cleaned: String = cell.replace("(", " ").replace(")", " ").replace(DASH, " ")
	return cleaned.replace("/", " ").replace("*", " ").split_floats(" ", false)


func _same(cell: String, expected: PackedFloat64Array, tolerance: float, what: String) -> bool:
	var found: PackedFloat64Array = _floats_in(cell)
	var ok: bool = found.size() == expected.size()
	if ok:
		for index: int in found.size():
			if absf(found[index] - expected[index]) > tolerance:
				ok = false
	_expect(ok, "%s: the document has '%s', the files give %s" % [what, cell, str(expected)])
	return ok


func _warm_values(candidate: Dictionary, condition: Dictionary, path: String,
		factor: float = 1.0) -> PackedFloat64Array:
	var values: PackedFloat64Array = PackedFloat64Array()
	for kind: String in KINDS:
		if kind.begins_with("warm"):
			values.append(_num(_runs[_run_name(candidate, condition, kind)], path) * factor)
	return values


## Median by nearest rank, sorted[ceil(0.5 * N) - 1], then the lowest and the highest value.
func _spread(values: PackedFloat64Array) -> PackedFloat64Array:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	var rank: int = maxi(ceili(0.5 * float(sorted.size())), 1)
	return PackedFloat64Array([sorted[rank - 1], sorted[0], sorted[sorted.size() - 1]])


func _check_warm_tables(rows: Array[Dictionary]) -> void:
	var cells_equal: int = 0
	var cells_total: int = 0
	for condition: Dictionary in CONDITIONS:
		for candidate: Dictionary in CANDIDATES:
			var what: String = "section %s, %s" % [condition["section"], candidate["title"]]
			var cells: PackedStringArray = _find_row(
					rows, str(condition["section"]), str(candidate["title"]))
			_expect(cells.size() == 10, "%s: row not found or not 10 cells" % what)
			if cells.size() != 10:
				continue
			for index: int in WARM_COLUMNS.size():
				var column: Array = WARM_COLUMNS[index]
				cells_total += 1
				if _same(cells[index + 1], _spread(_warm_values(candidate, condition,
						str(column[0]), float(column[1]))), float(column[2]),
						"%s, column %d" % [what, index + 1]):
					cells_equal += 1
			_expect(cells[9] == "3", "%s: warm runs cell is %s" % [what, cells[9]])
	_say("WARM_TABLES cells_equal_to_recomputed_values=%d of %d" % [cells_equal, cells_total])


func _check_cold_table(rows: Array[Dictionary]) -> void:
	var pairs: Array[Array] = [
		["startup.time_to_scene_ready_ms", 0.5], ["startup.first_frame_ms", 0.051],
		["startup.worst_warmup_frame_ms", 0.051],
		["pipeline_compilations.during_warmup.total", 0.001],
	]
	var singles: Array[Array] = [
		["pipeline_compilations.during_measurement.total", 0.001],
		["frame_time_ms.p99", 0.00051], ["frame_time_ms.max", 0.00051],
		["frame_time_ms.hitches_over_33_ms", 0.001],
	]
	var cells_equal: int = 0
	var cells_total: int = 0
	for condition: Dictionary in CONDITIONS:
		for candidate: Dictionary in CANDIDATES:
			var what: String = "cold table, %s %s" % [condition["letter"], candidate["title"]]
			var cells: PackedStringArray = _find_row(
					rows, "## 5.", str(condition["letter"]), str(candidate["title"]))
			_expect(cells.size() == 10, "%s: row not found or not 10 cells" % what)
			if cells.size() != 10:
				continue
			var cold: Dictionary = _runs[_run_name(candidate, condition, "cold1")]
			for index: int in pairs.size():
				var pair: Array = pairs[index]
				var expected: PackedFloat64Array = PackedFloat64Array([
					_num(cold, str(pair[0])),
					_spread(_warm_values(candidate, condition, str(pair[0])))[0],
				])
				cells_total += 1
				if _same(cells[index + 2], expected, float(pair[1]),
						"%s, column %d" % [what, index + 2]):
					cells_equal += 1
			for index: int in singles.size():
				var single: Array = singles[index]
				cells_total += 1
				if _same(cells[index + 6], PackedFloat64Array([_num(cold, str(single[0]))]),
						float(single[1]), "%s, column %d" % [what, index + 6]):
					cells_equal += 1
	_say("COLD_TABLE cells_equal_to_recomputed_values=%d of %d" % [cells_equal, cells_total])


func _check_not_available(rows: Array[Dictionary]) -> void:
	for candidate: Dictionary in CANDIDATES:
		var seen: PackedStringArray = PackedStringArray()
		for condition: Dictionary in CONDITIONS:
			for kind: String in KINDS:
				var listed: Variant = _at(_runs[_run_name(candidate, condition, kind)],
						"context.quality.not_available")
				_expect(listed is Array, "%s: not_available is missing" % candidate["id"])
				if listed is Array:
					for entry: Variant in (listed as Array):
						if not seen.has(str(entry)):
							seen.append(str(entry))
		var quoted: PackedStringArray = PackedStringArray()
		for entry: String in seen:
			quoted.append("\"%s\"" % entry)
		var expected: String = "[%s]" % ", ".join(quoted)
		var cells: PackedStringArray = _find_row(rows, "### 6.1", str(candidate["title"]))
		_expect(cells.size() == 2 and cells[1] == expected,
				"section 6.1, %s: the files give %s" % [candidate["title"], expected])
		_say("NOT_AVAILABLE %s %s" % [candidate["id"], expected])


func _overlap(a: PackedFloat64Array, b: PackedFloat64Array) -> bool:
	return maxf(a[1], b[1]) <= minf(a[2], b[2])


func _letters(letters: PackedStringArray) -> String:
	return "none" if letters.is_empty() else ", ".join(letters)


## TD-017 items 5 and 6, recomputed, and compared with the two tables of section 10.
func _check_item_5_and_6(rows: Array[Dictionary]) -> void:
	var incumbent: Dictionary = CANDIDATES[0]
	var rows_equal: int = 0
	for candidate: Dictionary in CANDIDATES.slice(1):
		var wins: PackedStringArray = PackedStringArray()
		var losses: PackedStringArray = PackedStringArray()
		var leads: PackedStringArray = PackedStringArray()
		var low_holds: bool = true
		for condition: Dictionary in CONDITIONS:
			var own: PackedFloat64Array = _spread(
					_warm_values(candidate, condition, "frame_time_ms.p99"))
			var base: PackedFloat64Array = _spread(
					_warm_values(incumbent, condition, "frame_time_ms.p99"))
			var own_low: float = _spread(_warm_values(
					candidate, condition, "frame_time_ms.one_percent_low_fps"))[0]
			var base_low: float = _spread(_warm_values(
					incumbent, condition, "frame_time_ms.one_percent_low_fps"))[0]
			var difference: float = own[0] - base[0]
			var apart: bool = absf(difference) >= MATERIAL_MS
			var overlap: bool = _overlap(own, base)
			var material: bool = apart and not overlap
			var leader: String = "candidate" if difference < 0.0 else "incumbent"
			if leader == "candidate":
				leads.append(str(condition["letter"]))
			if material and leader == "candidate":
				wins.append(str(condition["letter"]))
				if own_low < base_low:
					low_holds = false
			elif material:
				losses.append(str(condition["letter"]))
			var material_text: String = "no"
			if material:
				material_text = "**yes, for the %s**" % leader
			_say("ITEM_5 %s %s p99=%.3f (%.3f%s%.3f) incumbent=%.3f (%.3f%s%.3f)" % [
					condition["letter"], candidate["id"], own[0], own[1], DASH, own[2],
					base[0], base[1], DASH, base[2]]
					+ " difference=%+.3f apart=%s overlap=%s material=%s low1=%.2f/%.2f" % [
					difference, apart, overlap, material, own_low, base_low])
			var what: String = "item 5, %s %s" % [condition["letter"], candidate["title"]]
			var cells: PackedStringArray = _find_row(
					rows, "**Item 5", str(condition["letter"]), str(candidate["title"]))
			_expect(cells.size() == 10, "%s: row not found or not 10 cells" % what)
			if cells.size() != 10:
				continue
			var before: int = _problems.size()
			_same(cells[2], own, 0.00051, what + ", candidate p99")
			_same(cells[3], base, 0.00051, what + ", incumbent p99")
			_same(cells[4], PackedFloat64Array([difference]), 0.00051, what + ", difference")
			_expect(cells[5] == ("yes" if apart else "no"), what + ": 'apart' cell differs")
			_expect(cells[6] == ("yes" if overlap else "no"), what + ": 'overlap' cell differs")
			_expect(cells[7] == material_text, what + ": 'material' cell differs")
			_expect(cells[8] == leader, what + ": 'lower p99 median' cell differs")
			_same(cells[9], PackedFloat64Array([own_low, base_low]), 0.0051, what + ", 1 % low")
			if _problems.size() == before:
				rows_equal += 1
		var measured: bool = not wins.is_empty() and losses.is_empty() and low_holds
		var low_text: String = "no material advantage"
		if not wins.is_empty():
			low_text = "yes" if low_holds else "no"
		var expected: PackedStringArray = [
			str(candidate["title"]), "1 + 3 / 1 + 3 / 1 + 3", "yes", _letters(wins),
			_letters(losses), low_text, "**yes**" if measured else "no", _letters(leads),
		]
		var six: PackedStringArray = _find_row(rows, "**Item 6", str(candidate["title"]))
		_expect(six == expected, "item 6, %s: the document has %s, the files give %s" % [
				candidate["title"], str(six), str(expected)])
		_say("ITEM_6 %s material_advantage_in=%s incumbent_material_advantage_in=%s" % [
				candidate["id"], _letters(wins), _letters(losses)]
				+ " low1_not_lower=%s four_measured_conditions=%s leads_in=%s" % [
				low_text, measured, _letters(leads)])
	_say("ITEM_5_TABLE rows_equal_to_recomputed_values=%d of 9" % rows_equal)


## Section 6.3 (outside the protocol): the eight runs of the supplementary condition D.
func _check_supplementary(rows: Array[Dictionary]) -> void:
	var titles: Dictionary = {
		"forward_plus_d3d12": "Forward+ on D3D12", "mobile_d3d12": "Mobile on D3D12"}
	var medians: Dictionary = {}
	for id: String in titles:
		var p99: PackedFloat64Array = PackedFloat64Array()
		var mean: PackedFloat64Array = PackedFloat64Array()
		var gpu: PackedFloat64Array = PackedFloat64Array()
		for kind: String in KINDS:
			var run_name: String = "supp_%s_d_heavy_scale2_medium_%s" % [id, kind]
			var run: Dictionary = _read_json("%s/supplementary/%s.json" % [EV, run_name])
			var listed: Variant = _at(run, "context.quality.not_available")
			_expect(_at(run, "valid_render_measurement") == true
					and _text(run, "context.rendering_method") == id.get_slice("_d3d12", 0)
					and _text(run, "context.rendering_driver") == "d3d12"
					and _text(run, "context.quality.name") == "medium"
					and _text(run, "context.preset") == "heavy"
					and is_equal_approx(_num(run, "context.render_scale.applied"), 2.0)
					and _is_size(run, "context.root_viewport_size", 1920, 1080)
					and _text(run, "context.vsync_mode") == "disabled"
					and is_equal_approx(_num(run, "context.max_fps"), 0.0)
					and _at(run, "context.quality.environment.ssao_enabled") == false
					and listed is Array and (listed as Array).is_empty(),
					"%s: not the conditions that section 6.3 names" % run_name)
			if kind.begins_with("warm"):
				p99.append(_num(run, "frame_time_ms.p99"))
				mean.append(_num(run, "frame_time_ms.mean"))
				gpu.append(_num(run, "render_gpu_ms.mean"))
		var cells: PackedStringArray = _find_row(rows, "### 6.3", str(titles[id]))
		_expect(cells.size() == 4, "section 6.3, %s: row not found" % titles[id])
		if cells.size() == 4:
			_same(cells[1], _spread(p99), 0.00051, "section 6.3, %s, p99" % titles[id])
			_same(cells[2], PackedFloat64Array([_spread(mean)[0]]), 0.000051,
					"section 6.3, %s, mean" % titles[id])
			_same(cells[3], PackedFloat64Array([_spread(gpu)[0]]), 0.000051,
					"section 6.3, %s, GPU" % titles[id])
		medians[id] = _spread(p99)
		_say("SUPPLEMENTARY_D %s p99=%s" % [id, str(_spread(p99))])
	var forward: PackedFloat64Array = medians["forward_plus_d3d12"]
	var mobile: PackedFloat64Array = medians["mobile_d3d12"]
	_expect(absf((forward[0] - mobile[0]) - 0.550) < 0.00051 and not _overlap(forward, mobile),
			"section 6.3: the lead of Mobile is not 0.550 ms with ranges apart")
	_say("SUPPLEMENTARY_D lead_of_mobile_ms=%.3f ranges_overlap=%s" % [
			forward[0] - mobile[0], _overlap(forward, mobile)])
