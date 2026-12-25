extends SceneTree
## Evidence script of task 01-renderer-repeat (adapted from
## development/autonomy/evidence/00-renderer-selection/check_runs.gd). It reads the 48 result files
## of `bench/` (copied byte for byte from the exported release build), checks each one against the
## rule of TD-017 item 3 and the intended conditions of the task, checks that no two runs overlapped
## and that COMMANDS.md quotes each command and each `BENCH_RESULT` line exactly once, and writes
## the tables of the addendum of the decision document (`decision_tables.md`). Once the addendum
## exists (a heading that begins with `## 15.`), every table row must stand unchanged below it.
## It reads files of this repository only and writes nothing but `decision_tables.md`.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/check_runs.gd

const EV: String = "res://development/autonomy/evidence/01-renderer-repeat"
const DOC: String = "res://docs/RENDERER_DECISION.md"
const ADDENDUM_HEADING: String = "## 15."
const BUILD: String = "tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe"
const WINDOW: String = "--resolution 1920x1080 --disable-vsync"
const COMMON: String = "--quality=high --seed=20261222 --warmup=5 --duration=20"
const BUILD_TYPE: String = "exported release build"
const MATERIAL_MS: float = 0.83
const STATE_HASH: String = "6bd225caf6707e06"
const KINDS: PackedStringArray = ["cold1", "warm1", "warm2", "warm3"]
const CANDIDATES: Array[Dictionary] = [
	{"id": "forward_plus_d3d12", "title": "Forward+ on D3D12 (incumbent)",
		"method": "forward_plus", "driver": "d3d12", "flags": ""},
	{"id": "mobile_d3d12", "title": "Mobile on D3D12", "method": "mobile", "driver": "d3d12",
		"flags": "--rendering-method mobile "},
	{"id": "forward_plus_vulkan", "title": "Forward+ on Vulkan", "method": "forward_plus",
		"driver": "vulkan", "flags": "--rendering-driver vulkan "},
	{"id": "compatibility_opengl", "title": "Compatibility on OpenGL",
		"method": "gl_compatibility", "driver": "opengl3",
		"flags": "--rendering-driver opengl3 --rendering-method gl_compatibility "},
]
const CONDITIONS: Array[Dictionary] = [
	{"id": "a_representative", "letter": "A", "preset": "stress_representative", "scale": 1.0,
		"args": "--preset=stress_representative", "hash": "9ce9234277b4",
		"title": "Condition A: `--preset=stress_representative`"},
	{"id": "b_heavy", "letter": "B", "preset": "stress_heavy", "scale": 1.0,
		"args": "--preset=stress_heavy", "hash": "bd729efc1507",
		"title": "Condition B: `--preset=stress_heavy`"},
	{"id": "c_heavy_scale2", "letter": "C", "preset": "stress_heavy", "scale": 2.0,
		"args": "--preset=stress_heavy --render-scale=2.0", "hash": "bd729efc1507",
		"title": "Condition C: `--preset=stress_heavy --render-scale=2.0` (GPU-load proxy)"},
]
## Column title -> [dotted path, factor, number pattern].
const COLUMNS: Dictionary = {
	"Frame mean ms": ["frame_time_ms.mean", 1.0, "%.4f"],
	"p95 ms": ["frame_time_ms.p95", 1.0, "%.3f"],
	"p99 ms": ["frame_time_ms.p99", 1.0, "%.3f"],
	"1 % low FPS": ["frame_time_ms.one_percent_low_fps", 1.0, "%.2f"],
	"Render CPU ms": ["render_cpu_ms.mean", 1.0, "%.4f"],
	"Render GPU ms": ["render_gpu_ms.mean", 1.0, "%.4f"],
	"Draw calls": ["render_counts.draw_calls.mean", 1.0, "%.0f"],
	"Video memory MiB": ["memory.video_bytes.mean", 1.0 / 1048576.0, "%.1f"],
}

var _problems: PackedStringArray = PackedStringArray()
var _cold: Dictionary = {}
var _warm: Dictionary = {}
## "<candidate>|<condition>" -> [valid cold runs, valid warm runs].
var _valid: Dictionary = {}
var _invalid: PackedStringArray = PackedStringArray()
var _timeline: Array[Dictionary] = []
var _log: PackedStringArray = PackedStringArray()
var _log_results: int = 0
var _log_commands: int = 0
var _unfocused: int = 0
var _hitches: int = 0
var _compiled_in_measurement: int = 0
var _same_state_hash: int = 0
var _constant_particles: int = 0
var _diagnosis_printed: bool = false
## Field name -> number of runs whose logged text differs from the regenerated text while the
## two are the same number.
var _text_differences: Dictionary = {}


func _initialize() -> void:
	for line: String in FileAccess.get_file_as_string(EV + "/COMMANDS.md").split("\n"):
		_log.append(line.strip_edges(false, true))
	var files: int = 0
	for candidate: Dictionary in CANDIDATES:
		for condition: Dictionary in CONDITIONS:
			var key: String = "%s|%s" % [candidate["id"], condition["id"]]
			_warm[key] = []
			_valid[key] = [0, 0]
			for kind: String in KINDS:
				files += 1
				_read_run(candidate, condition, kind, key)
	var min_gap: float = _check_timeline()
	var tables: PackedStringArray = _tables()
	var out: FileAccess = FileAccess.open(EV + "/decision_tables.md", FileAccess.WRITE)
	out.store_string("\n".join(tables) + "\n")
	out.close()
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
	print("RUN_INTEGRITY files=%d problems=%d not_counted=%d" % [files, _problems.size(),
			_invalid.size()]
			+ " log_result_lines=%d/%d log_commands=%d/%d" % [_log_results, files, _log_commands,
			files]
			+ " min_gap_between_runs_s=%.3f unfocused_runs=%d runs_with_hitch_over_33ms=%d" % [
			min_gap, _unfocused, _hitches]
			+ " runs_compiling_in_measurement=%d state_hash_%s=%d/%d constant_particles=%d/%d" % [
			_compiled_in_measurement, STATE_HASH, _same_state_hash, files, _constant_particles,
			files])
	print("CHECK_RUNS_OK" if _problems.is_empty() else "CHECK_RUNS_FAILED")
	quit(0 if _problems.is_empty() else 1)


func _read_run(candidate: Dictionary, condition: Dictionary, kind: String, key: String) -> void:
	var name: String = "%s_%s_%s" % [candidate["id"], condition["id"], kind]
	var result: Dictionary = BenchResult.load_file("%s/bench/%s.json" % [EV, name])
	if result.has("load_error"):
		_problems.append("%s: %s" % [name, result["load_error"]])
		return
	var reasons: PackedStringArray = PackedStringArray()
	var size: Variant = BenchResult.lookup(result, "context.root_viewport_size")
	var expected: Dictionary = {
		"context.rendering_method": candidate["method"],
		"context.rendering_driver": candidate["driver"],
		"context.vsync_mode": "disabled", "context.quality.name": "high",
		"context.preset": condition["preset"], "context.run_kind": kind.left(4),
		"context.label": name, "context.engine_build_type": "release",
		"context.is_debug_build": "false", "context.is_editor_build": "false",
	}
	for path: String in expected:
		if BenchResult.text(result, path) != str(expected[path]):
			reasons.append("%s is %s" % [path, BenchResult.text(result, path)])
	var numbers: Dictionary = {
		"context.max_fps": 0.0, "context.seed": 20261222.0, "context.density": 1.0,
		"context.render_scale.applied": condition["scale"], "run.warmup_seconds": 5.0,
		"run.duration_seconds": 20.0,
	}
	for path: String in numbers:
		if not is_equal_approx(BenchResult.number(result, path), float(numbers[path])):
			reasons.append("%s is %s" % [path, BenchResult.number(result, path)])
	if not BenchResult.is_valid_measurement(result):
		reasons.append("not a valid rendering measurement")
	if not (size is Array) or (size as Array).size() != 2 or int((size as Array)[0]) != 1920 \
			or int((size as Array)[1]) != 1080:
		reasons.append("root viewport is %s" % str(size))
	if not BenchResult.text(result, "composition.hash").begins_with(str(condition["hash"])):
		reasons.append("composition hash is %s" % BenchResult.text(result, "composition.hash"))
	var capture: String = ""
	if condition["letter"] == "A" and kind == "warm3":
		capture = " --capture=results/%s.png" % candidate["id"]
		if BenchResult.lookup(result, "run.capture.saved") != true:
			_problems.append("%s: its capture was not saved" % name)
	var user_args: PackedStringArray = PackedStringArray()
	for argument: Variant in BenchResult.lookup(result, "context.user_args"):
		user_args.append(str(argument))
	var args: String = "%s %s --run-kind=%s --label=%s" % [condition["args"], COMMON,
			kind.left(4), name]
	var recorded: String = "%s --out=<outside-res>/%s.json%s" % [args, name,
			capture.replace("results/", "<outside-res>/")]
	if " ".join(user_args) != recorded:
		reasons.append("user arguments are %s" % " ".join(user_args))
	if reasons.is_empty():
		var counts: Array = _valid[key]
		counts[0 if kind == "cold1" else 1] += 1
	else:
		_invalid.append("%s: %s" % [name, "; ".join(reasons)])
	if BenchResult.lookup(result, "context.window_focus.at_measure_start") != true \
			or BenchResult.lookup(result, "context.window_focus.at_measure_end") != true \
			or BenchResult.number(result, "context.window_focus.unfocused_snapshots") > 0.0:
		_unfocused += 1
	if BenchResult.number(result, "frame_time_ms.hitches_over_33_ms") > 0.0:
		_hitches += 1
	if BenchResult.number(result, "pipeline_compilations.during_measurement.total") > 0.0:
		_compiled_in_measurement += 1
	if BenchResult.text(result, "simulation.state_hash") == STATE_HASH:
		_same_state_hash += 1
	if BenchResult.number(result, "effects.particles_min_over_run") == 376.0 \
			and BenchResult.number(result, "effects.particles_max_over_run") == 376.0:
		_constant_particles += 1
	var ready: int = Time.get_unix_time_from_datetime_string(
			BenchResult.text(result, "run.started_utc"))
	_timeline.append({
		"name": name, "ready": ready, "started": BenchResult.text(result, "run.started_utc"),
		"start": float(ready) - BenchResult.number(result, "startup.time_to_scene_ready_ms") / 1000.0,
		"end": float(ready) + BenchResult.number(result, "startup.first_frame_ms") / 1000.0
				+ 5.0 + BenchResult.number(result, "measured.seconds"),
	})
	_check_logged_headline(name, result)
	var engine: String = "%s %s%s" % [BUILD, candidate["flags"], WINDOW]
	if kind == "cold1":
		engine += " --clear-shader-cache"
	var command: String = "$ %s -- --run=benchmark %s --out=results/%s.json%s" % [engine, args,
			name, capture]
	if _log.count(command) == 1:
		_log_commands += 1
	else:
		_problems.append("%s: its command is not exactly once in COMMANDS.md" % name)
	if kind == "cold1":
		_cold[key] = result
	else:
		var warm: Array = _warm[key]
		warm.append(result)


## The log must quote the `BENCH_RESULT` line of a run exactly once. The line is regenerated
## from the stored result and compared with the logged one field by field: as text, and where
## the texts differ, as numbers (a whole number read back from JSON prints with a decimal point).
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
## The largest gap (the session boundary) is printed with its two runs.
func _check_timeline() -> float:
	_timeline.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["ready"]) < int(b["ready"]))
	var min_gap: float = INF
	var max_gap: float = -INF
	var max_pair: String = ""
	for index: int in range(1, _timeline.size()):
		var gap: float = float(_timeline[index]["start"]) - float(_timeline[index - 1]["end"])
		min_gap = minf(min_gap, gap)
		if gap > max_gap:
			max_gap = gap
			max_pair = "%s -> %s" % [_timeline[index - 1]["name"], _timeline[index]["name"]]
		if gap < -1.0:
			_problems.append("%s overlaps %s by %.1f s" % [
					_timeline[index]["name"], _timeline[index - 1]["name"], -gap])
	print("LARGEST_GAP_BETWEEN_RUNS_S %.1f %s" % [max_gap, max_pair])
	return min_gap


func _values(runs: Array, path: String, factor: float = 1.0) -> PackedFloat64Array:
	var values: PackedFloat64Array = PackedFloat64Array()
	for run: Dictionary in runs:
		values.append(BenchResult.number(run, path) * factor)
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
	if values.is_empty():
		return "no run"
	return "%s (%s–%s)" % [pattern % BenchStats.median_of(values), pattern % _low(values),
			pattern % _high(values)]


func _row(cells: PackedStringArray) -> String:
	return "| %s |" % " | ".join(cells)


func _rule(columns: int) -> String:
	return "|" + "---|".repeat(columns)


## The test of TD-017 item 5 for one candidate in one condition, against the incumbent.
func _judge(candidate_id: String, condition_id: String) -> Dictionary:
	var base: Array = _warm["%s|%s" % [CANDIDATES[0]["id"], condition_id]]
	var warm: Array = _warm["%s|%s" % [candidate_id, condition_id]]
	var base_p99: PackedFloat64Array = _values(base, "frame_time_ms.p99")
	var p99: PackedFloat64Array = _values(warm, "frame_time_ms.p99")
	var difference: float = BenchStats.median_of(p99) - BenchStats.median_of(base_p99)
	var apart: bool = absf(difference) >= MATERIAL_MS
	var overlap: bool = maxf(_low(p99), _low(base_p99)) <= minf(_high(p99), _high(base_p99))
	var leader: String = "candidate" if difference < 0.0 else "incumbent"
	if is_zero_approx(difference):
		leader = "tie"
	return {
		"p99": p99, "base_p99": base_p99, "difference": difference, "apart": apart,
		"overlap": overlap, "leader": leader, "material": apart and not overlap,
		"low": BenchStats.median_of(_values(warm, "frame_time_ms.one_percent_low_fps")),
		"base_low": BenchStats.median_of(_values(base, "frame_time_ms.one_percent_low_fps")),
	}


func _letters(letters: PackedStringArray) -> String:
	return "none" if letters.is_empty() else ", ".join(letters)


func _tables() -> PackedStringArray:
	var lines: PackedStringArray = [
		"# Decision tables of task 01-renderer-repeat",
		"",
		"Written by `check_runs.gd` from the 48 result files of `bench/`. Do not edit by hand.",
		"**Build type of every number below: the %s** `builds/renderer_repeat/renderer_repeat.exe`" % BUILD_TYPE,
		"(engine `4.8-stable (official)`, `is_debug_build` false, `is_editor_build` false); no number",
		"of the editor binary is in this file. Each warm cell is `median (min–max)` of the three warm",
		"runs; the median is taken by nearest rank (`BenchStats.median_of`), so it is a measured value.",
		"Video memory is `memory.video_bytes.mean` divided by 1048576.",
	]
	for condition: Dictionary in CONDITIONS:
		lines.append_array(PackedStringArray(["", "## %s, warm runs, %s" % [condition["title"],
				BUILD_TYPE], ""]))
		var titles: PackedStringArray = ["Candidate"]
		titles.append_array(PackedStringArray(COLUMNS.keys()))
		titles.append("Warm runs")
		lines.append(_row(titles))
		lines.append(_rule(titles.size()))
		for candidate: Dictionary in CANDIDATES:
			var warm: Array = _warm["%s|%s" % [candidate["id"], condition["id"]]]
			var cells: PackedStringArray = [str(candidate["title"])]
			for title: String in COLUMNS:
				var column: Array = COLUMNS[title]
				cells.append(_spread(_values(warm, column[0], column[1]), column[2]))
			cells.append(str(warm.size()))
			lines.append(_row(cells))
	lines.append_array(PackedStringArray(["", "## Cold runs beside the warm medians, %s" % BUILD_TYPE,
			""]))
	var cold_titles: PackedStringArray = [
		"Condition", "Candidate", "Scene ready ms: cold / warm median",
		"First frame ms: cold / warm median", "Worst warm-up frame ms: cold / warm median",
		"Pipeline compilations before the measurement: cold / warm median",
		"Compilations inside the measurement: cold", "Cold p99 ms", "Cold 1 % low FPS",
		"Cold max ms", "Cold hitches over 33 ms",
	]
	lines.append(_row(cold_titles))
	lines.append(_rule(cold_titles.size()))
	var pairs: Dictionary = {
		"startup.time_to_scene_ready_ms": "%.0f", "startup.first_frame_ms": "%.1f",
		"startup.worst_warmup_frame_ms": "%.1f", "pipeline_compilations.during_warmup.total": "%.0f",
	}
	for condition: Dictionary in CONDITIONS:
		for candidate: Dictionary in CANDIDATES:
			var key: String = "%s|%s" % [candidate["id"], condition["id"]]
			var cold: Dictionary = _cold.get(key, {})
			var cells: PackedStringArray = [str(condition["letter"]), str(candidate["title"])]
			for path: String in pairs:
				var pattern: String = pairs[path]
				cells.append("%s / %s" % [pattern % BenchResult.number(cold, path),
						pattern % BenchStats.median_of(_values(_warm[key], path))])
			cells.append("%.0f" % BenchResult.number(
					cold, "pipeline_compilations.during_measurement.total"))
			cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.p99"))
			cells.append("%.2f" % BenchResult.number(cold, "frame_time_ms.one_percent_low_fps"))
			cells.append("%.3f" % BenchResult.number(cold, "frame_time_ms.max"))
			cells.append("%.0f" % BenchResult.number(cold, "frame_time_ms.hitches_over_33_ms"))
			lines.append(_row(cells))
	lines.append_array(PackedStringArray(["",
			"## Settings of the `high` profile that a candidate lacks, %s" % BUILD_TYPE, ""]))
	lines.append(_row(PackedStringArray(["Candidate", "`context.quality.not_available`"])))
	lines.append(_rule(2))
	for candidate: Dictionary in CANDIDATES:
		var seen: PackedStringArray = PackedStringArray()
		for condition: Dictionary in CONDITIONS:
			for run: Dictionary in _warm["%s|%s" % [candidate["id"], condition["id"]]]:
				var text: String = str(BenchResult.lookup(run, "context.quality.not_available"))
				if not seen.has(text):
					seen.append(text)
		lines.append(_row(PackedStringArray([str(candidate["title"]), "; ".join(seen)])))
	lines.append_array(PackedStringArray(["",
			"## TD-017 item 5: each candidate against the incumbent, %s" % BUILD_TYPE, ""]))
	var test_titles: PackedStringArray = [
		"Condition", "Candidate", "p99 ms: median (min–max)", "Incumbent p99 ms: median (min–max)",
		"Candidate minus incumbent, ms", "At least 0.83 ms apart", "Ranges overlap", "Material",
		"Lower p99 median", "1 % low FPS median: candidate / incumbent",
	]
	lines.append(_row(test_titles))
	lines.append(_rule(test_titles.size()))
	for condition: Dictionary in CONDITIONS:
		for candidate: Dictionary in CANDIDATES.slice(1):
			var judged: Dictionary = _judge(candidate["id"], condition["id"])
			var material: String = "no"
			if judged["material"]:
				material = "**yes, for the %s**" % judged["leader"]
			lines.append(_row(PackedStringArray([
				str(condition["letter"]), str(candidate["title"]), _spread(judged["p99"], "%.3f"),
				_spread(judged["base_p99"], "%.3f"), "%+.3f" % judged["difference"],
				"yes" if judged["apart"] else "no", "yes" if judged["overlap"] else "no",
				material, str(judged["leader"]),
				"%.2f / %.2f" % [judged["low"], judged["base_low"]],
			])))
	lines.append_array(PackedStringArray([
		"", "## TD-017 items 3, 4, 6 and 10: what the measurements give per candidate, %s" % BUILD_TYPE,
		"",
		"\"Valid runs\" counts the runs that pass the rule of TD-017 item 3 and carry the intended",
		"conditions (preset, seed, quality, warm-up, duration, render scale, composition hash, build",
		"type, user arguments), as `cold + warm` per condition. The last condition of item 6 (every",
		"capability the approved look needs is shown by evidence) is not a measurement and is not in",
		"this table.",
		"",
	]))
	var six_titles: PackedStringArray = [
		"Candidate", "Valid runs in A / B / C", "Eligible (item 4)",
		"Material advantage over the incumbent in", "The incumbent's material advantage over it in",
		"1 % low FPS median not lower in each condition of its material advantage",
		"The four measured conditions of item 6 hold",
		"Lower p99 median than the incumbent in (item 10)",
	]
	lines.append(_row(six_titles))
	lines.append(_rule(six_titles.size()))
	for candidate: Dictionary in CANDIDATES:
		var is_incumbent: bool = candidate["id"] == CANDIDATES[0]["id"]
		var runs: PackedStringArray = PackedStringArray()
		var eligible: bool = true
		var wins: PackedStringArray = PackedStringArray()
		var losses: PackedStringArray = PackedStringArray()
		var leads: PackedStringArray = PackedStringArray()
		var low_holds: bool = true
		for condition: Dictionary in CONDITIONS:
			var counts: Array = _valid["%s|%s" % [candidate["id"], condition["id"]]]
			runs.append("%d + %d" % [counts[0], counts[1]])
			if int(counts[0]) < 1 or int(counts[1]) < 3:
				eligible = false
			if is_incumbent:
				continue
			var judged: Dictionary = _judge(candidate["id"], condition["id"])
			if judged["leader"] == "candidate":
				leads.append(str(condition["letter"]))
			if judged["material"] and judged["leader"] == "candidate":
				wins.append(str(condition["letter"]))
				if float(judged["low"]) < float(judged["base_low"]):
					low_holds = false
			elif judged["material"] and judged["leader"] == "incumbent":
				losses.append(str(condition["letter"]))
		var cells: PackedStringArray = [str(candidate["title"]), " / ".join(runs),
				"yes" if eligible else "no"]
		if is_incumbent:
			cells.append_array(PackedStringArray(["–", "–", "–", "–", "–"]))
		else:
			var measured: bool = eligible and not wins.is_empty() and losses.is_empty() and low_holds
			var low_text: String = "no material advantage"
			if not wins.is_empty():
				low_text = "yes" if low_holds else "no"
			cells.append_array(PackedStringArray([
				_letters(wins), _letters(losses), low_text,
				"**yes**" if measured else "no", _letters(leads),
			]))
		lines.append(_row(cells))
	lines.append_array(PackedStringArray(["",
			"## TD-017 item 7: warm-run median of p99 in condition B, %s" % BUILD_TYPE, ""]))
	lines.append(_row(PackedStringArray(["Candidate", "Condition B p99 ms: median (min–max)"])))
	lines.append(_rule(2))
	for candidate: Dictionary in CANDIDATES:
		lines.append(_row(PackedStringArray([str(candidate["title"]), _spread(
				_values(_warm["%s|b_heavy" % candidate["id"]], "frame_time_ms.p99"), "%.3f")])))
	return lines


## Once the addendum exists: every table row written above must stand unchanged below its
## first heading (rows of the earlier sections do not count).
func _check_document(tables: PackedStringArray) -> void:
	var document: PackedStringArray = PackedStringArray()
	var inside: bool = false
	if FileAccess.file_exists(DOC):
		for line: String in FileAccess.get_file_as_string(DOC).split("\n"):
			if line.begins_with(ADDENDUM_HEADING):
				inside = true
			if inside:
				document.append(line.strip_edges(false, true))
	if document.is_empty():
		print("DOCUMENT_CHECK skipped: %s has no heading %s yet" % [DOC, ADDENDUM_HEADING])
		return
	var rows: int = 0
	var found: int = 0
	for line: String in tables:
		if not line.begins_with("| "):
			continue
		rows += 1
		if document.has(line):
			found += 1
		else:
			_problems.append("row missing in the addendum: %s" % line.left(80))
	print("DOCUMENT_CHECK table_rows=%d found_unchanged=%d" % [rows, found])
