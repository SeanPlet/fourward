class_name BenchIndex
extends RefCounted
## Index of a folder of benchmark results (docs/BENCHMARKING.md section 9): one row per result
## file and, per configuration, the median and the min-max of the warm runs.
## The entry script `scripts/benchmark/tools/index_results.gd` only prints what `run` returns.
##
## A result that is not a valid rendering measurement is listed as INVALID with its reason; its
## numbers are not shown and it is never aggregated.

const INDEX_FILE: String = "INDEX.md"
const KNOWN: PackedStringArray = ["dir", "out"]
const USAGE: String = "usage: --dir=<folder with result files> [--out=<path>.md]"
const EXIT_OK: int = 0
const EXIT_ERROR: int = 2
const WARM: String = "warm"
## A reported configuration needs this many warm runs (docs/plans/PHASE_00.md section 7.4).
const MIN_WARM_RUNS: int = 3
const NONE: String = "–"
## The headline numbers of a run: column title -> dotted path.
const HEADLINE: Dictionary = {
	"Frames": "frame_time_ms.samples",
	"Mean ms": "frame_time_ms.mean",
	"Median ms": "frame_time_ms.median",
	"p95 ms": "frame_time_ms.p95",
	"p99 ms": "frame_time_ms.p99",
	"Max ms": "frame_time_ms.max",
	"1% low FPS": "frame_time_ms.one_percent_low_fps",
	"Hitches >33 ms": "frame_time_ms.hitches_over_33_ms",
	"Hitches >50 ms": "frame_time_ms.hitches_over_50_ms",
	"Render CPU ms": "render_cpu_ms.mean",
	"Render GPU ms": "render_gpu_ms.mean",
	"Draw calls": "render_counts.draw_calls.mean",
	"Primitives": "render_counts.primitives.mean",
}
## Columns of the run table before the validity column: file, label, start, environment,
## renderer, viewport, preset, layers, density, quality, render scale and run kind.
const RUN_VALIDITY_COLUMN: int = 12
## The columns that are not aggregated over runs.
const NOT_AGGREGATED: PackedStringArray = ["Frames"]
## What identifies the machine and the engine build of a run.
const ENVIRONMENT_PATHS: PackedStringArray = [
	"context.cpu_name", "context.cpu_logical_cores", "context.ram_bytes", "context.os_name",
	"context.os_version", "context.gpu_name", "context.gpu_driver_version",
	"context.engine_version", "context.engine_build_type",
]
## What identifies a configuration, beside the environment: column title -> dotted path.
const CONFIGURATION: Dictionary = {
	"Renderer": "context.rendering_method",
	"Driver": "context.rendering_driver",
	"Viewport": "context.root_viewport_size",
	"Preset": "context.preset",
	"Layers": "context.layers",
	"Density": "context.density",
	"Quality": "context.quality.name",
	"Render scale": "context.render_scale.applied",
	"Seed": "context.seed",
	"Composition": "composition.hash",
	"Warm-up s": "run.warmup_seconds",
	"Measured s": "run.duration_seconds",
}
## The switches of the stress corridor (section 16): name -> dotted path. A run with a switch
## `off` is another configuration and its layers cell says so; a result without them (the
## greybox corridor) or with them `on` keeps the key and the cell it had before.
const SWITCHES: Dictionary = {
	"simulation": "context.simulation",
	"HUD": "context.hud",
	# Added by task 02-phase02-performance (section 16.13): results without them are unchanged.
	"FLOW effects": "context.flow_fx",
	"audio": "context.audio",
}
const SWITCH_OFF: String = "off"


## The tool itself: reads the folder, writes the index and returns
## `{"exit_code": int, "lines": PackedStringArray}`. Exit code 0: index written; 2: wrong
## arguments, no folder, no result file or an index that cannot be written.
static func run(arguments: PackedStringArray) -> Dictionary:
	var args: UserArgs = UserArgs.new(arguments)
	var problems: PackedStringArray = args.problems()
	for unknown: String in args.unknown_names(KNOWN):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in args.positional():
		problems.append("unexpected argument: %s" % stray)
	var folder: String = args.get_text("dir").replace("\\", "/").trim_suffix("/")
	if folder == "":
		problems.append("--dir is missing")
	var out_path: String = args.get_text("out", folder.path_join(INDEX_FILE))
	if not out_path.ends_with(".md"):
		problems.append("--out needs a path that ends with .md")
	if not problems.is_empty():
		problems.append(USAGE)
		return _refused("; ".join(problems))
	if not DirAccess.dir_exists_absolute(folder):
		return _refused("folder not found: %s" % BenchArgs.recorded_path(folder))
	var entries: Array[Dictionary] = collect(folder)
	if entries.is_empty():
		return _refused("no result file (*.json) in %s" % BenchArgs.recorded_path(folder))
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		return _refused("cannot write %s (%s)" % [
				BenchArgs.recorded_path(out_path), error_string(FileAccess.get_open_error())])
	file.store_string(build_markdown(folder, entries))
	file.close()
	var counts: Dictionary = count(entries)
	var line: String = "BENCH_INDEX_OK files=%d valid=%d invalid=%d unreadable=%d" % [
			entries.size(), counts["valid"], counts["invalid"], counts["unreadable"]]
	line += " warm_configurations=%d out=%s" % [
			aggregate(entries).size(), BenchArgs.recorded_path(out_path)]
	return {"exit_code": EXIT_OK, "lines": PackedStringArray([line])}


## One entry per `*.json` file of the folder, sorted by file name:
## `{"file": name, "result": Dictionary, "problem": text}`. `problem` is empty for a result
## file; a file that is not one keeps an empty `result`.
static func collect(folder: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var files: PackedStringArray = DirAccess.get_files_at(folder)
	files.sort()
	for file: String in files:
		if not file.ends_with(".json"):
			continue
		entries.append(entry_of(file, BenchResult.load_file(folder.path_join(file))))
	return entries


## The entry of one loaded file (see `collect`).
static func entry_of(file: String, loaded: Dictionary) -> Dictionary:
	var problem: String = ""
	if loaded.has("load_error"):
		problem = str(loaded["load_error"])
	elif BenchResult.text(loaded, "schema") != BenchResult.SCHEMA:
		problem = "not a benchmark result (schema \"%s\")" % BenchResult.text(loaded, "schema")
	return {"file": file, "result": loaded if problem == "" else {}, "problem": problem}


## How many entries are valid measurements, invalid ones and unreadable files.
static func count(entries: Array[Dictionary]) -> Dictionary:
	var counts: Dictionary = {"valid": 0, "invalid": 0, "unreadable": 0}
	for entry: Dictionary in entries:
		if str(entry["problem"]) != "":
			counts["unreadable"] += 1
		elif BenchResult.is_valid_measurement(entry["result"]):
			counts["valid"] += 1
		else:
			counts["invalid"] += 1
	return counts


## The machine and engine build of a result as one text.
static func environment_of(result: Dictionary) -> String:
	return "%s, %s logical cores, %s GiB RAM; %s %s; %s, driver %s; Godot %s, %s build" % [
		_text_at(result, "context.cpu_name"), _text_at(result, "context.cpu_logical_cores"),
		BenchResult.number_text(BenchResult.number(result, "context.ram_bytes") / 1073741824.0, 1),
		_text_at(result, "context.os_name"), _text_at(result, "context.os_version"),
		_text_at(result, "context.gpu_name"), _text_at(result, "context.gpu_driver_version"),
		_text_at(result, "context.engine_version"),
		_text_at(result, "context.engine_build_type"),
	]


## Two results with the same key were measured under the same conditions.
static func configuration_key(result: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for path: String in ENVIRONMENT_PATHS:
		parts.append(_text_at(result, path))
	for title: String in CONFIGURATION:
		parts.append(_text_at(result, CONFIGURATION[title]))
	for name: String in switches_off(result):
		parts.append("%s=%s" % [name, SWITCH_OFF])
	return "|".join(parts)


## The names of the switches of `SWITCHES` that are off in a result, in table order.
static func switches_off(result: Dictionary) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for name: String in SWITCHES:
		if BenchResult.lookup(result, SWITCHES[name]) == SWITCH_OFF:
			names.append(name)
	return names


## The layers of a result as a table cell, followed by the switches that are off.
static func layers_cell(result: Dictionary) -> String:
	var text: String = BenchResult.layers_text(result)
	for name: String in switches_off(result):
		text += "; %s %s" % [name, SWITCH_OFF]
	return text


## One record per configuration that has at least one valid warm run, in the order of their
## first file: `{"key", "result" (the first run), "files", "runs", "metrics"}`, where `metrics`
## maps a column title of `HEADLINE` to `{"median", "min", "max"}`. The median is taken by
## nearest rank, so it is always a value that one of the runs measured.
static func aggregate(entries: Array[Dictionary]) -> Array[Dictionary]:
	var order: PackedStringArray = PackedStringArray()
	var groups: Dictionary[String, Array] = {}
	for entry: Dictionary in entries:
		if str(entry["problem"]) != "":
			continue
		var result: Dictionary = entry["result"]
		if not BenchResult.is_valid_measurement(result):
			continue
		if BenchResult.text(result, "context.run_kind") != WARM:
			continue
		var key: String = configuration_key(result)
		if not groups.has(key):
			groups[key] = []
			order.append(key)
		groups[key].append(entry)
	var records: Array[Dictionary] = []
	for key: String in order:
		var members: Array = groups[key]
		var files: PackedStringArray = PackedStringArray()
		var metrics: Dictionary = {}
		for member: Dictionary in members:
			files.append(str(member["file"]))
		for title: String in HEADLINE:
			if NOT_AGGREGATED.has(title):
				continue
			var values: PackedFloat64Array = PackedFloat64Array()
			for member: Dictionary in members:
				var value: float = BenchResult.number(member["result"], HEADLINE[title])
				if is_finite(value):
					values.append(value)
			if values.is_empty():
				continue
			var sorted: PackedFloat64Array = values.duplicate()
			sorted.sort()
			metrics[title] = {
				"median": BenchStats.median_of(values), "min": sorted[0],
				"max": sorted[sorted.size() - 1],
			}
		var first: Dictionary = members[0]
		records.append({
			"key": key, "result": first["result"], "files": files, "runs": members.size(),
			"metrics": metrics,
		})
	return records


## The whole index as Markdown text.
static func build_markdown(folder: String, entries: Array[Dictionary]) -> String:
	var counts: Dictionary = count(entries)
	var environments: PackedStringArray = PackedStringArray()
	for entry: Dictionary in entries:
		if str(entry["problem"]) == "":
			var environment: String = environment_of(entry["result"])
			if not environments.has(environment):
				environments.append(environment)
	var lines: PackedStringArray = [
		"# Benchmark run index",
		"",
		"Folder: `%s`. Written by `scripts/benchmark/tools/index_results.gd`"
				% BenchArgs.recorded_path(folder)
				+ " (`docs/BENCHMARKING.md` section 9). Do not edit it by hand: run the tool.",
		"",
		"Result files: %d. Valid rendering measurements: %d. Invalid: %d. Unreadable: %d."
				% [entries.size(), counts["valid"], counts["invalid"], counts["unreadable"]],
		"",
		"## Machines and engine builds",
		"",
	]
	if environments.is_empty():
		lines.append("No readable result file.")
	for index: int in environments.size():
		lines.append("- **E%d**: %s" % [index + 1, _cell(environments[index])])
	lines.append_array(PackedStringArray(["", "## Runs", ""]))
	lines.append("A run marked **INVALID** is not a rendering measurement (for example a headless"
			+ " run). It is listed so that no file is hidden; its numbers are not shown and it is"
			+ " never aggregated.")
	lines.append("")
	var titles: PackedStringArray = [
		"File", "Label", "Started (UTC)", "Env", "Renderer", "Viewport", "Preset", "Layers",
		"Density", "Quality", "Render scale", "Run kind", "Validity",
	]
	titles.append_array(PackedStringArray(HEADLINE.keys()))
	titles.append("Capture")
	lines.append(_row(titles))
	lines.append(_rule(titles.size()))
	for entry: Dictionary in entries:
		lines.append(_row(_run_cells(entry, environments, titles.size())))
	lines.append_array(PackedStringArray(["", "## Warm runs per configuration", ""]))
	lines.append("Each cell is `median (min–max)` over the valid runs of one configuration whose"
			+ " run kind is `warm`. The median is taken by nearest rank on the sorted values"
			+ " (`sorted[ceil(0.5 * N) - 1]`), separately for each column, so it is always a"
			+ " measured value. A configuration is one machine and engine build, renderer and"
			+ " driver, viewport size, preset, layers, density, quality profile, render scale,"
			+ " seed, composition hash, warm-up and measured seconds, and the simulation, HUD,"
			+ " FLOW-effects and audio switches of the stress corridor (named in the layers cell"
			+ " when off). A"
			+ " reported configuration needs at least %d warm runs." % MIN_WARM_RUNS)
	lines.append("")
	var records: Array[Dictionary] = aggregate(entries)
	if records.is_empty():
		lines.append("No valid warm run in this folder.")
	else:
		var aggregate_titles: PackedStringArray = ["Env"]
		aggregate_titles.append_array(PackedStringArray(CONFIGURATION.keys()))
		aggregate_titles.append("Warm runs")
		for title: String in HEADLINE:
			if not NOT_AGGREGATED.has(title):
				aggregate_titles.append(title)
		aggregate_titles.append("Files")
		lines.append(_row(aggregate_titles))
		lines.append(_rule(aggregate_titles.size()))
		for record: Dictionary in records:
			lines.append(_row(_aggregate_cells(record, environments)))
	lines.append("")
	return "\n".join(lines)


static func _run_cells(
		entry: Dictionary, environments: PackedStringArray, columns: int
) -> PackedStringArray:
	var cells: PackedStringArray = ["`%s`" % str(entry["file"])]
	if str(entry["problem"]) != "":
		while cells.size() < RUN_VALIDITY_COLUMN:
			cells.append(NONE)
		cells.append("**UNREADABLE**: %s" % _cell(str(entry["problem"])))
		while cells.size() < columns:
			cells.append(NONE)
		return cells
	var result: Dictionary = entry["result"]
	var valid: bool = BenchResult.is_valid_measurement(result)
	var quality: String = _text_at(result, "context.quality.name")
	if BenchResult.lookup(result, "context.quality.provisional") == true:
		quality += " (provisional)"
	cells.append_array(PackedStringArray([
		_cell(_text_at(result, "context.label")),
		_text_at(result, "run.started_utc"),
		"E%d" % (environments.find(environment_of(result)) + 1),
		"%s / %s" % [_text_at(result, "context.rendering_method"),
				_text_at(result, "context.rendering_driver")],
		_text_at(result, "context.root_viewport_size"),
		_text_at(result, "context.preset"),
		layers_cell(result),
		_text_at(result, "context.density"),
		quality,
		_text_at(result, "context.render_scale.applied"),
		_text_at(result, "context.run_kind"),
	]))
	if valid:
		cells.append("valid")
	else:
		cells.append("**INVALID**: %s" % _cell(BenchResult.invalid_reason(result)))
	for title: String in HEADLINE:
		cells.append(_text_at(result, HEADLINE[title]) if valid else NONE)
	var capture: String = NONE
	if BenchResult.lookup(result, "run.capture.saved") == true:
		capture = "`%s`" % BenchResult.text(result, "run.capture.path").get_file()
	cells.append(capture)
	return cells


static func _aggregate_cells(
		record: Dictionary, environments: PackedStringArray
) -> PackedStringArray:
	var result: Dictionary = record["result"]
	var cells: PackedStringArray = ["E%d" % (environments.find(environment_of(result)) + 1)]
	for title: String in CONFIGURATION:
		var path: String = CONFIGURATION[title]
		if path == "context.layers":
			cells.append(layers_cell(result))
		elif path == "composition.hash":
			cells.append("`%s`" % BenchResult.text(result, path).substr(0, 12))
		else:
			cells.append(_text_at(result, path))
	var runs: int = record["runs"]
	cells.append(str(runs) if runs >= MIN_WARM_RUNS else "%d (needs %d)" % [runs, MIN_WARM_RUNS])
	var metrics: Dictionary = record["metrics"]
	for title: String in HEADLINE:
		if NOT_AGGREGATED.has(title):
			continue
		if not metrics.has(title):
			cells.append(NONE)
			continue
		var spread: Dictionary = metrics[title]
		cells.append("%s (%s–%s)" % [
			BenchResult.number_text(spread["median"]), BenchResult.number_text(spread["min"]),
			BenchResult.number_text(spread["max"])])
	var files: PackedStringArray = record["files"]
	var quoted: PackedStringArray = PackedStringArray()
	for file: String in files:
		quoted.append("`%s`" % file)
	cells.append(", ".join(quoted))
	return cells


## The value at a path as a table cell: numbers without trailing zeros, lists joined with `x`
## (sizes), the dash for nothing.
static func _text_at(result: Dictionary, path: String) -> String:
	var value: Variant = BenchResult.lookup(result, path)
	if value == null:
		return NONE
	match typeof(value):
		TYPE_INT, TYPE_FLOAT:
			return BenchResult.number_text(float(value))
		TYPE_ARRAY:
			var parts: PackedStringArray = PackedStringArray()
			var items: Array = value
			for item: Variant in items:
				var is_number: bool = typeof(item) == TYPE_INT or typeof(item) == TYPE_FLOAT
				parts.append(BenchResult.number_text(float(item)) if is_number else str(item))
			return "x".join(parts)
	var text: String = str(value)
	return NONE if text == "" else text


## A free text made safe for a table cell.
static func _cell(text: String) -> String:
	return text.replace("|", "/").replace("\n", " ")


static func _row(cells: PackedStringArray) -> String:
	return "| %s |" % " | ".join(cells)


static func _rule(columns: int) -> String:
	var cells: PackedStringArray = PackedStringArray()
	for index: int in columns:
		cells.append("---")
	return "|%s|" % "|".join(cells)


static func _refused(reason: String) -> Dictionary:
	return {
		"exit_code": EXIT_ERROR,
		"lines": PackedStringArray(["BENCH_INDEX_ERROR %s" % reason]),
	}
