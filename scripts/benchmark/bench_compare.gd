class_name BenchCompare
extends RefCounted
## Comparison of benchmark results (docs/BENCHMARKING.md section 9): two result files against
## each other, or one result file against a machine-readable budget file.
## The entry script `scripts/benchmark/tools/compare_results.gd` only prints what `run` returns.
##
## A result that is not a valid rendering measurement is never compared as one: between two
## results it is refused, against a budget it counts as a breach of every limit.

const BUDGET_SCHEMA: String = "fourward.benchmark.budget/1"
const EXIT_OK: int = 0
const EXIT_BREACH: int = 1
const EXIT_ERROR: int = 2
const KNOWN: PackedStringArray = ["a", "b", "result", "budget"]
const USAGE: String = (
		"usage: --a=<result.json> --b=<result.json>  or  --result=<result.json>"
		+ " --budget=<budget.json>")
## The rows of the delta table: dotted path of the metric -> unit.
const METRICS: Dictionary = {
	"frame_time_ms.mean": "ms",
	"frame_time_ms.median": "ms",
	"frame_time_ms.p95": "ms",
	"frame_time_ms.p99": "ms",
	"frame_time_ms.max": "ms",
	"frame_time_ms.mean_fps": "FPS",
	"frame_time_ms.one_percent_low_fps": "FPS",
	"frame_time_ms.hitches_over_33_ms": "frames",
	"frame_time_ms.hitches_over_50_ms": "frames",
	"render_cpu_ms.mean": "ms",
	"render_cpu_ms.p95": "ms",
	"render_gpu_ms.mean": "ms",
	"render_gpu_ms.p95": "ms",
	"physics.time_ms.max": "ms",
	"render_counts.draw_calls.mean": "calls",
	"render_counts.draw_calls.max": "calls",
	"render_counts.primitives.mean": "primitives",
	"render_counts.primitives.max": "primitives",
	"render_counts.objects.mean": "objects",
	"nodes.count.max": "nodes",
	"colliders.collision_shapes": "shapes",
	"colliders.physics_bodies": "bodies",
	"memory.static_bytes.max": "bytes",
	"memory.video_bytes.max": "bytes",
	"memory.texture_bytes.max": "bytes",
	"memory.buffer_bytes.max": "bytes",
	"pipeline_compilations.during_warmup.total": "pipelines",
	"pipeline_compilations.during_measurement.total": "pipelines",
	"startup.composition_build_ms": "ms",
	"startup.first_frame_ms": "ms",
	"startup.worst_warmup_frame_ms": "ms",
}
## The conditions of a run. A delta means little where one of them differs, so the comparison
## names each difference. Dotted path -> name in the output.
const CONDITIONS: Dictionary = {
	"context.cpu_name": "cpu",
	"context.gpu_name": "gpu",
	"context.gpu_driver_version": "gpu_driver",
	"context.os_version": "os_version",
	"context.engine_version": "engine",
	"context.engine_build_type": "build",
	"context.rendering_method": "rendering_method",
	"context.rendering_driver": "rendering_driver",
	"context.root_viewport_size": "viewport",
	"context.vsync_mode": "vsync",
	"context.max_fps": "max_fps",
	"context.quality.name": "quality",
	"context.render_scale.applied": "render_scale",
	"context.preset": "preset",
	"context.layers": "layers",
	"context.density": "density",
	"context.seed": "seed",
	"composition.hash": "composition_hash",
	"context.run_kind": "run_kind",
	"run.warmup_seconds": "warmup_seconds",
	"run.duration_seconds": "duration_seconds",
}


## The tool itself: reads the files that the arguments name and returns
## `{"exit_code": int, "lines": PackedStringArray}`. Exit code 0: compared, or inside the
## budget; 1: budget breach; 2: wrong arguments, unreadable file or a refused comparison.
static func run(arguments: PackedStringArray) -> Dictionary:
	var args: UserArgs = UserArgs.new(arguments)
	var problems: PackedStringArray = args.problems()
	for unknown: String in args.unknown_names(KNOWN):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in args.positional():
		problems.append("unexpected argument: %s" % stray)
	var two_results: bool = args.has("a") and args.has("b")
	var with_budget: bool = args.has("result") and args.has("budget")
	var mixed: bool = (
			(args.has("a") or args.has("b")) and (args.has("result") or args.has("budget")))
	if not problems.is_empty() or mixed or two_results == with_budget:
		problems.append(USAGE)
		return _refused("; ".join(problems))
	if two_results:
		return _run_two_results(args.get_text("a"), args.get_text("b"))
	return _run_budget(args.get_text("result"), args.get_text("budget"))


## One row per metric of `METRICS`: `{"metric", "unit", "a", "b", "delta", "percent"}`.
## `delta` is b minus a. A value that a result does not hold is NAN, and so is what depends on it.
static func delta_rows(result_a: Dictionary, result_b: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for metric: String in METRICS:
		var value_a: float = BenchResult.number(result_a, metric)
		var value_b: float = BenchResult.number(result_b, metric)
		var delta: float = value_b - value_a
		var percent: float = NAN
		if is_finite(delta) and value_a != 0.0:
			percent = delta / absf(value_a) * 100.0
		rows.append({
			"metric": metric, "unit": METRICS[metric], "a": value_a, "b": value_b,
			"delta": delta, "percent": percent,
		})
	return rows


## The conditions that differ between two results, as `name: a -> b`.
static func condition_differences(
		result_a: Dictionary, result_b: Dictionary
) -> PackedStringArray:
	var differences: PackedStringArray = PackedStringArray()
	for path: String in CONDITIONS:
		var text_a: String = _condition_text(result_a, path)
		var text_b: String = _condition_text(result_b, path)
		if text_a != text_b:
			differences.append("%s: %s -> %s" % [CONDITIONS[path], text_a, text_b])
	return differences


## The delta table as lines of text with aligned columns.
static func delta_table(rows: Array[Dictionary]) -> PackedStringArray:
	var cells: Array[PackedStringArray] = [
		PackedStringArray(["metric", "unit", "a", "b", "delta (b-a)", "delta %"]),
	]
	for row: Dictionary in rows:
		var delta: float = row["delta"]
		var percent: float = row["percent"]
		cells.append(PackedStringArray([
			str(row["metric"]), str(row["unit"]), BenchResult.number_text(row["a"]),
			BenchResult.number_text(row["b"]), _signed(delta, 4), _signed(percent, 2),
		]))
	return _aligned(cells)


## Everything that keeps a Dictionary from being a budget; empty for a usable one.
## A budget is `{"schema": BUDGET_SCHEMA, "name": text, "limits": [limit, ...]}`; a limit is
## `{"metric": dotted path, "max": number}` or `{"metric": ..., "min": number}` or both.
static func budget_problems(budget: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if str(budget.get("schema", "")) != BUDGET_SCHEMA:
		problems.append("schema is \"%s\", expected \"%s\""
				% [str(budget.get("schema", "")), BUDGET_SCHEMA])
		return problems
	if typeof(budget.get("name")) != TYPE_STRING or str(budget["name"]) == "":
		problems.append("the budget has no name")
	if typeof(budget.get("limits")) != TYPE_ARRAY:
		problems.append("the budget has no list of limits")
		return problems
	var limits: Array = budget["limits"]
	if limits.is_empty():
		problems.append("the list of limits is empty")
	for index: int in limits.size():
		if typeof(limits[index]) != TYPE_DICTIONARY:
			problems.append("limit %d is not an object" % index)
			continue
		var limit: Dictionary = limits[index]
		if typeof(limit.get("metric")) != TYPE_STRING or str(limit["metric"]) == "":
			problems.append("limit %d names no metric" % index)
		if not limit.has("max") and not limit.has("min"):
			problems.append("limit %d has neither max nor min" % index)
		for bound: String in ["max", "min"]:
			if limit.has(bound) and not _is_number(limit[bound]):
				problems.append("limit %d: %s is not a number" % [index, bound])
	return problems


## Checks a result against a budget without problems. Returns `{"rows": Array[Dictionary],
## "limits": int, "breaches": int}`; one row per bound: `{"metric", "bound", "limit", "value",
## "headroom", "status"}`. `headroom` is positive inside the budget. The status is `ok`,
## `BREACH`, `MISSING` (the result holds no number there) or `NOT MEASURED` (the result is not a
## valid rendering measurement); everything but `ok` is a breach. A value equal to its limit is
## inside the budget.
static func check_budget(result: Dictionary, budget: Dictionary) -> Dictionary:
	var rows: Array[Dictionary] = []
	var breaches: int = 0
	var measured: bool = BenchResult.is_valid_measurement(result)
	var limits: Array = budget["limits"]
	for entry: Variant in limits:
		var limit: Dictionary = entry
		var metric: String = str(limit["metric"])
		var value: float = BenchResult.number(result, metric)
		for bound: String in ["max", "min"]:
			if not limit.has(bound):
				continue
			var bound_value: float = float(limit[bound])
			var headroom: float = bound_value - value if bound == "max" else value - bound_value
			var status: String = "ok"
			if not measured:
				status = "NOT MEASURED"
			elif not is_finite(value):
				status = "MISSING"
			elif headroom < 0.0:
				status = "BREACH"
			if status != "ok":
				breaches += 1
			rows.append({
				"metric": metric, "bound": bound, "limit": bound_value,
				"value": value if measured else NAN,
				"headroom": headroom if measured else NAN, "status": status,
			})
	return {"rows": rows, "limits": rows.size(), "breaches": breaches}


## The budget table as lines of text with aligned columns.
static func budget_table(rows: Array[Dictionary]) -> PackedStringArray:
	var cells: Array[PackedStringArray] = [
		PackedStringArray(["metric", "limit", "value", "headroom", "status"]),
	]
	for row: Dictionary in rows:
		var headroom: float = row["headroom"]
		cells.append(PackedStringArray([
			str(row["metric"]),
			"%s %s" % [str(row["bound"]), BenchResult.number_text(row["limit"])],
			BenchResult.number_text(row["value"]), _signed(headroom, 4), str(row["status"]),
		]))
	return _aligned(cells)


## One line that names the conditions of a result.
static func describe(result: Dictionary) -> String:
	var viewport: Variant = BenchResult.lookup(result, "context.root_viewport_size")
	var size: Array = viewport if typeof(viewport) == TYPE_ARRAY else []
	var parts: PackedStringArray = [
		"label=%s" % _or_dash(BenchResult.text(result, "context.label")),
		"renderer=%s/%s" % [
			BenchResult.text(result, "context.rendering_method"),
			BenchResult.text(result, "context.rendering_driver")],
		"build=%s" % BenchResult.text(result, "context.engine_build_type"),
		"viewport=%s" % ("x".join(_texts(size)) if size.size() == 2 else "-"),
		"preset=%s" % BenchResult.text(result, "context.preset"),
		"layers=%s" % BenchResult.layers_text(result),
		"density=%s" % _number_at(result, "context.density"),
		"quality=%s" % BenchResult.text(result, "context.quality.name"),
		"render_scale=%s" % _number_at(result, "context.render_scale.applied"),
		"run_kind=%s" % BenchResult.text(result, "context.run_kind"),
		"frames=%s" % _number_at(result, "frame_time_ms.samples"),
		"hash=%s" % BenchResult.text(result, "composition.hash").substr(0, 12),
	]
	return " ".join(parts)


## Reads a budget file. On failure the Dictionary has the single key `load_error`.
static func load_budget(path: String) -> Dictionary:
	var budget: Dictionary = BenchResult.load_file(path)
	if budget.has("load_error"):
		return budget
	var problems: PackedStringArray = budget_problems(budget)
	if not problems.is_empty():
		return {"load_error": "; ".join(problems)}
	return budget


static func _run_two_results(path_a: String, path_b: String) -> Dictionary:
	var lines: PackedStringArray = PackedStringArray()
	var results: Array[Dictionary] = []
	for path: String in [path_a, path_b]:
		var loaded: Dictionary = _load_result(path)
		if loaded.has("load_error"):
			return _refused("%s: %s" % [BenchArgs.recorded_path(path), loaded["load_error"]])
		if not BenchResult.is_valid_measurement(loaded):
			return _refused("%s is not a valid rendering measurement (%s): it is not compared"
					% [BenchArgs.recorded_path(path), BenchResult.invalid_reason(loaded)])
		results.append(loaded)
	lines.append("BENCH_COMPARE a=%s b=%s"
			% [BenchArgs.recorded_path(path_a), BenchArgs.recorded_path(path_b)])
	lines.append("a: %s" % describe(results[0]))
	lines.append("b: %s" % describe(results[1]))
	var differences: PackedStringArray = condition_differences(results[0], results[1])
	if differences.is_empty():
		lines.append("conditions: the same in both runs")
	for difference: String in differences:
		lines.append("condition differs: %s" % difference)
	var rows: Array[Dictionary] = delta_rows(results[0], results[1])
	lines.append_array(delta_table(rows))
	lines.append("BENCH_COMPARE_OK metrics=%d condition_differences=%d"
			% [rows.size(), differences.size()])
	return {"exit_code": EXIT_OK, "lines": lines}


static func _run_budget(result_path: String, budget_path: String) -> Dictionary:
	var result: Dictionary = _load_result(result_path)
	if result.has("load_error"):
		return _refused("%s: %s" % [BenchArgs.recorded_path(result_path), result["load_error"]])
	var budget: Dictionary = load_budget(budget_path)
	if budget.has("load_error"):
		return _refused("%s: %s" % [BenchArgs.recorded_path(budget_path), budget["load_error"]])
	var lines: PackedStringArray = PackedStringArray()
	lines.append("BENCH_BUDGET result=%s budget=%s"
			% [BenchArgs.recorded_path(result_path), BenchArgs.recorded_path(budget_path)])
	lines.append("budget: %s%s" % [
			str(budget["name"]), " (provisional)" if budget.get("provisional", false) else ""])
	lines.append("result: %s" % describe(result))
	if not BenchResult.is_valid_measurement(result):
		lines.append("the result is not a valid rendering measurement (%s): no value is compared"
				% BenchResult.invalid_reason(result))
	var outcome: Dictionary = check_budget(result, budget)
	var rows: Array[Dictionary] = outcome["rows"]
	lines.append_array(budget_table(rows))
	var breaches: int = outcome["breaches"]
	if breaches > 0:
		lines.append("BENCH_BUDGET_BREACH limits=%d breaches=%d" % [rows.size(), breaches])
		return {"exit_code": EXIT_BREACH, "lines": lines}
	lines.append("BENCH_BUDGET_OK limits=%d breaches=0" % rows.size())
	return {"exit_code": EXIT_OK, "lines": lines}


## A result file whose schema is right. On failure the Dictionary has the key `load_error`.
static func _load_result(path: String) -> Dictionary:
	var loaded: Dictionary = BenchResult.load_file(path)
	if loaded.has("load_error"):
		return loaded
	if BenchResult.text(loaded, "schema") != BenchResult.SCHEMA:
		return {"load_error": "not a benchmark result (schema \"%s\")"
				% BenchResult.text(loaded, "schema")}
	return loaded


static func _refused(reason: String) -> Dictionary:
	return {
		"exit_code": EXIT_ERROR,
		"lines": PackedStringArray(["BENCH_COMPARE_ERROR %s" % reason]),
	}


static func _condition_text(result: Dictionary, path: String) -> String:
	var value: Variant = BenchResult.lookup(result, path)
	if value == null:
		return "-"
	if typeof(value) == TYPE_ARRAY:
		var items: Array = value
		return ",".join(_texts(items))
	if _is_number(value):
		return BenchResult.number_text(float(value), 6)
	return str(value)


static func _texts(values: Array) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for value: Variant in values:
		texts.append(BenchResult.number_text(float(value), 6) if _is_number(value) else str(value))
	return texts


static func _number_at(result: Dictionary, path: String) -> String:
	return BenchResult.number_text(BenchResult.number(result, path), 6)


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT


static func _or_dash(value: String) -> String:
	return "-" if value == "" else value


## A number with its sign, as a delta is printed; `-` for a value that is not finite.
static func _signed(value: float, decimals: int) -> String:
	var written: String = BenchResult.number_text(value, decimals)
	return "+" + written if is_finite(value) and value > 0.0 and written != "0" else written


## Pads the cells of each column to one width: the first column to the left, numbers to the
## right. A line of dashes follows the header.
static func _aligned(cells: Array[PackedStringArray]) -> PackedStringArray:
	var widths: PackedInt32Array = PackedInt32Array()
	widths.resize(cells[0].size())
	for row: PackedStringArray in cells:
		for column: int in row.size():
			widths[column] = maxi(widths[column], row[column].length())
	var lines: PackedStringArray = PackedStringArray()
	for index: int in cells.size():
		var padded: PackedStringArray = PackedStringArray()
		for column: int in cells[index].size():
			var cell: String = cells[index][column]
			padded.append(cell.rpad(widths[column]) if column == 0 else cell.lpad(widths[column]))
		lines.append("  ".join(padded))
		if index == 0:
			var rule: PackedStringArray = PackedStringArray()
			for width: int in widths:
				rule.append("-".repeat(width))
			lines.append("  ".join(rule))
	return lines
