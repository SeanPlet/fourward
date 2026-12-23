extends SceneTree
## Independent reviewer check for REV-00-performance-baseline.
## Reads the raw benchmark result files of task 00-performance-baseline, recomputes the
## aggregates by nearest rank and looks for each recomputed cell in the two performance
## documents. Read-only for everything outside this reviewer folder.

const EV: String = "res://development/autonomy/evidence/00-performance-baseline"
const OUT: String = "res://development/autonomy/evidence/REV-00-performance-baseline/recomputed.md"
const REPORT: String = "res://docs/PERFORMANCE_REPORT.md"
const BUDGETS: String = "res://docs/PERFORMANCE_BUDGETS.md"
const BUDGET_FILE: String = "res://resources/benchmark/budget_phase00_greybox_scene.json"
const DASH: String = "–"
const SHARE: float = 4.165

var _lines: PackedStringArray = PackedStringArray()
var _problems: PackedStringArray = PackedStringArray()
var _runs: Dictionary = {}
var _report_text: String = ""
var _budgets_text: String = ""
var _cells_checked: int = 0
var _cells_found: int = 0


func _init() -> void:
	_report_text = FileAccess.get_file_as_string(REPORT)
	_budgets_text = FileAccess.get_file_as_string(BUDGETS)
	_read_folder("bench")
	_read_folder("bench_exported")
	_read_folder("bench_exported_setting_off")
	_integrity()
	_overlap()
	_index_listing("bench")
	_index_listing("bench_exported")
	_index_listing("bench_exported_setting_off")
	_tables()
	_budget_values()
	_special_claims()
	_say("")
	_say("CELLS checked=%d found_in_documents=%d" % [_cells_checked, _cells_found])
	_say("PROBLEMS %d" % _problems.size())
	for problem: String in _problems:
		_say("PROBLEM " + problem)
	var file: FileAccess = FileAccess.open(OUT, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(_lines) + "\n")
		file.close()
	quit(0 if _problems.is_empty() else 1)


func _say(line: String) -> void:
	_lines.append(line)
	print(line)


func _read_folder(folder: String) -> void:
	var dir_path: String = EV + "/" + folder
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		_problems.append("cannot open " + dir_path)
		return
	var count: int = 0
	var files: PackedStringArray = dir.get_files()
	files.sort()
	for file_name: String in files:
		if not file_name.ends_with(".json"):
			continue
		var text: String = FileAccess.get_file_as_string(dir_path + "/" + file_name)
		var parsed: Variant = JSON.parse_string(text)
		if not (parsed is Dictionary):
			_problems.append("not a JSON object: " + folder + "/" + file_name)
			continue
		var record: Dictionary = parsed
		record["_folder"] = folder
		record["_file"] = file_name
		_runs[file_name.trim_suffix(".json")] = record
		count += 1
	_say("FOLDER %s json_files=%d" % [folder, count])


func _value(record: Dictionary, path: String) -> Variant:
	var current: Variant = record
	for key: String in path.split("."):
		if current is Dictionary and (current as Dictionary).has(key):
			current = (current as Dictionary)[key]
		else:
			return null
	return current


func _number(record: Dictionary, path: String) -> float:
	var value: Variant = _value(record, path)
	if value == null:
		_problems.append("missing %s in %s" % [path, str(record.get("_file"))])
		return NAN
	return float(value)


func _is_exported(record: Dictionary) -> bool:
	return str(record.get("_folder")) != "bench"


func _integrity() -> void:
	var editor: int = 0
	var exported: int = 0
	var cold: int = 0
	var warm: int = 0
	var machine_keys: PackedStringArray = [
		"cpu_name", "cpu_logical_cores", "ram_bytes", "os_name", "os_version", "gpu_name",
		"gpu_api_version", "gpu_driver_name", "gpu_driver_version", "screen_size",
		"screen_refresh_hz", "rendering_method", "rendering_driver", "window_mode",
		"vsync_mode", "max_fps", "physics_ticks_per_second", "seed",
	]
	var reference: Dictionary = {}
	var worst_frame: float = 0.0
	var worst_name: String = ""
	var peak_static: float = 0.0
	var peak_video: float = 0.0
	var exported_static: float = 0.0
	var first_start: String = "9999"
	var last_start: String = ""
	for name: String in _runs:
		var record: Dictionary = _runs[name]
		var context: Dictionary = record["context"]
		if _is_exported(record):
			exported += 1
			if str(context["engine_build_type"]) != "release" or bool(context["is_debug_build"]) \
					or bool(context["is_editor_build"]):
				_problems.append(name + ": exported run is not a release build record")
			if str(context["engine_version"]) != "4.8-stable (official)":
				_problems.append(name + ": engine_version " + str(context["engine_version"]))
			exported_static = maxf(exported_static, _number(record, "memory.static_bytes.max"))
			exported_static = maxf(exported_static, _number(record, "memory.static_peak_bytes"))
		else:
			editor += 1
			if str(context["engine_build_type"]) != "debug" or not bool(context["is_debug_build"]) \
					or not bool(context["is_editor_build"]):
				_problems.append(name + ": editor run is not a debug editor record")
			if str(context["engine_version"]) != "4.8-stable (steam)":
				_problems.append(name + ": engine_version " + str(context["engine_version"]))
		if str(context["run_kind"]) == "cold":
			cold += 1
		elif str(context["run_kind"]) == "warm":
			warm += 1
		else:
			_problems.append(name + ": run kind " + str(context["run_kind"]))
		if not bool(record["valid_render_measurement"]):
			_problems.append(name + ": not a valid render measurement")
		if str(context["label"]) != name:
			_problems.append(name + ": label differs: " + str(context["label"]))
		if reference.is_empty():
			for key: String in machine_keys:
				reference[key] = context[key]
		for key: String in machine_keys:
			if str(context[key]) != str(reference[key]):
				_problems.append("%s: context.%s differs: %s" % [name, key, str(context[key])])
		var expect_720: bool = name.begins_with("res_720p")
		var size: Array = context["root_viewport_size"]
		var want: Array = [1280, 720] if expect_720 else [1920, 1080]
		if int(size[0]) != int(want[0]) or int(size[1]) != int(want[1]):
			_problems.append(name + ": root viewport " + str(size))
		var window: Array = context["window_size"]
		if int(window[0]) != int(want[0]) or int(window[1]) != int(want[1]):
			_problems.append(name + ": window size " + str(window))
		if _number(record, "run.warmup_seconds") != 5.0 \
				or _number(record, "run.duration_seconds") != 20.0:
			_problems.append(name + ": warm-up or duration differs")
		if _number(record, "measured.seconds") < 20.0 or _number(record, "measured.seconds") > 20.1:
			_problems.append(name + ": measured seconds " + str(_number(record, "measured.seconds")))
		var focus: Dictionary = context["window_focus"]
		if not bool(focus["at_measure_start"]) or not bool(focus["at_measure_end"]) \
				or int(focus["unfocused_snapshots"]) != 0:
			_problems.append(name + ": window lost the focus")
		if _number(record, "frame_time_ms.hitches_over_33_ms") != 0.0:
			_problems.append(name + ": hitch over 33 ms in the measured interval")
		if _number(record, "pipeline_compilations.during_measurement.total") != 0.0:
			_problems.append(name + ": pipeline compiled in the measured interval")
		if _number(record, "measured.frames_without_draw") != 0.0:
			_problems.append(name + ": frames without draw")
		var scale_want: float = 2.0 if name.contains("scale2") else 1.0
		if _number(record, "context.render_scale.applied") != scale_want:
			_problems.append(name + ": render scale applied " + str(context["render_scale"]))
		var frame_max: float = _number(record, "frame_time_ms.max")
		if frame_max > worst_frame:
			worst_frame = frame_max
			worst_name = name
		peak_static = maxf(peak_static, _number(record, "memory.static_peak_bytes"))
		peak_static = maxf(peak_static, _number(record, "memory.static_bytes.max"))
		peak_video = maxf(peak_video, _number(record, "memory.video_bytes.max"))
		var started: String = str(_value(record, "run.started_utc"))
		if started < first_start:
			first_start = started
		if started > last_start:
			last_start = started
	_say("INTEGRITY files=%d editor=%d exported=%d cold=%d warm=%d" % [
			_runs.size(), editor, exported, cold, warm])
	_say("MACHINE " + JSON.stringify(reference))
	_say("WORST_FRAME run=%s max_ms=%.3f" % [worst_name, worst_frame])
	_say("PEAKS static_bytes=%d video_bytes=%d exported_static_bytes=%d" % [
			int(peak_static), int(peak_video), int(exported_static)])
	_say("RUN_WINDOW first=%s last=%s" % [first_start, last_start])


func _overlap() -> void:
	var entries: Array[Dictionary] = []
	for name: String in _runs:
		var record: Dictionary = _runs[name]
		var start: int = Time.get_unix_time_from_datetime_string(
				str(_value(record, "run.started_utc")))
		entries.append({"name": name, "start": start,
				"length": 5.0 + _number(record, "measured.seconds")})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["start"]) < int(b["start"]))
	var smallest: float = 1.0e9
	var smallest_pair: String = ""
	for index: int in range(1, entries.size()):
		var previous: Dictionary = entries[index - 1]
		var current: Dictionary = entries[index]
		var step: float = float(int(current["start"]) - int(previous["start"]))
		if step < smallest:
			smallest = step
			smallest_pair = "%s -> %s" % [str(previous["name"]), str(current["name"])]
		# The stamp has a resolution of one second, so one second of slack is allowed.
		if step + 1.0 < float(previous["length"]):
			_problems.append("runs overlap: %s then %s, %d s apart" % [
					str(previous["name"]), str(current["name"]), int(step)])
	_say("OVERLAP smallest_distance_between_scene_ready_stamps_s=%d pair=%s" % [
			int(smallest), smallest_pair])


func _index_listing(folder: String) -> void:
	var text: String = FileAccess.get_file_as_string(EV + "/" + folder + "/INDEX.md")
	var listed: int = 0
	var total: int = 0
	for name: String in _runs:
		var record: Dictionary = _runs[name]
		if str(record["_folder"]) != folder:
			continue
		total += 1
		if text.contains("| `%s.json` |" % name):
			listed += 1
		else:
			_problems.append("%s/INDEX.md does not list %s.json" % [folder, name])
	_say("INDEX %s lists=%d of=%d" % [folder, listed, total])


func _warm(prefixes: PackedStringArray) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for prefix: String in prefixes:
		for number: int in range(1, 10):
			var name: String = "%s_warm%d" % [prefix, number]
			if _runs.has(name):
				found.append(_runs[name])
	return found


func _values(records: Array[Dictionary], path: String) -> Array[float]:
	var values: Array[float] = []
	for record: Dictionary in records:
		values.append(_number(record, path))
	values.sort()
	return values


func _median(sorted_values: Array[float]) -> float:
	return sorted_values[int(ceil(0.5 * sorted_values.size())) - 1]


func _fixed(value: float, decimals: int) -> String:
	return ("%." + str(decimals) + "f") % value


func _cell(records: Array[Dictionary], path: String, decimals: int, divide: float = 1.0) -> String:
	var values: Array[float] = _values(records, path)
	if values.is_empty():
		return "no runs"
	return "%s (%s%s%s)" % [_fixed(_median(values) / divide, decimals),
			_fixed(values[0] / divide, decimals), DASH,
			_fixed(values[values.size() - 1] / divide, decimals)]


func _check_cell(label: String, cell: String, in_budgets: bool = false) -> void:
	_cells_checked += 1
	var found: bool = _report_text.contains(cell)
	if in_budgets:
		found = found and _budgets_text.contains(cell)
	if found:
		_cells_found += 1
	else:
		_problems.append("cell not found in the document(s): %s = %s" % [label, cell])
	_say("  %-46s %s %s" % [label, cell, "found" if found else "NOT FOUND"])


func _row(title: String, prefixes: PackedStringArray, expect_runs: int, p99_in_budgets: bool) -> void:
	var records: Array[Dictionary] = _warm(prefixes)
	_say("ROW %s warm_runs=%d" % [title, records.size()])
	if records.size() != expect_runs:
		_problems.append("%s: %d warm runs, expected %d" % [title, records.size(), expect_runs])
	if records.size() < 3:
		_problems.append("%s: fewer than three warm runs" % title)
		return
	_check_cell("frame mean ms", _cell(records, "frame_time_ms.mean", 4))
	_check_cell("p99 ms", _cell(records, "frame_time_ms.p99", 3), p99_in_budgets)
	_check_cell("1 % low FPS", _cell(records, "frame_time_ms.one_percent_low_fps", 2))
	_check_cell("render CPU ms", _cell(records, "render_cpu_ms.mean", 4))
	_check_cell("render GPU ms", _cell(records, "render_gpu_ms.mean", 4))
	_check_cell("draw calls", _cell(records, "render_counts.draw_calls.mean", 0))
	_check_cell("primitives", _cell(records, "render_counts.primitives.mean", 0))
	var p99: float = _median(_values(records, "frame_time_ms.p99"))
	_say("  p99 median against %.3f ms: %s (%.3f ms)" % [SHARE,
			"inside" if p99 <= SHARE else "EXCEEDS", absf(SHARE - p99)])


func _tables() -> void:
	var baseline: PackedStringArray = ["quality_high", "layers_7_fx", "baseline_repeat"]
	_say("")
	_say("== Editor binary ==")
	_row("baseline (density 1, scale 1.0, high)", baseline, 9, true)
	_row("profile medium", ["quality_medium"], 3, false)
	_row("profile low", ["quality_low"], 3, false)
	_row("layers track", ["layers_1_track"], 3, false)
	_row("layers +facades", ["layers_2_facades"], 3, false)
	_row("layers +crowd", ["layers_3_crowd"], 3, false)
	_row("layers +skyline", ["layers_4_skyline"], 3, false)
	_row("layers +train", ["layers_5_train"], 3, false)
	_row("layers +racers", ["layers_6_racers"], 3, false)
	_row("1280x720", ["res_720p"], 3, false)
	_row("proxy representative scale 2.0", ["proxy_representative_scale2"], 3, true)
	_row("heavy scale 1.0", ["heavy_scale1"], 3, false)
	_row("proxy heavy scale 2.0", ["proxy_heavy_scale2"], 3, false)
	for density: String in ["0p5", "2", "4", "8", "16", "32"]:
		_row("density %s scale 1.0" % density, ["density_%s_scale1" % density], 3, true)
	for density: String in ["0p5", "2", "4", "8"]:
		_row("density %s scale 2.0" % density, ["density_%s_scale2" % density], 3, true)
	for density: String in ["16", "32", "64"]:
		if _runs.has("density_%s_scale2_warm1" % density):
			_problems.append("unexpected run at density %s and render scale 2.0" % density)
	_say("")
	_say("== Exported release build ==")
	_row("exported density 1 scale 1.0", ["exported_high", "exported_setting_on_scale1",
			"exported_setting_on_again_scale1"], 9, false)
	_row("exported density 1 scale 2.0", ["exported_proxy_scale2", "exported_setting_on_scale2",
			"exported_setting_on_again_scale2"], 9, false)
	_row("exported density 4 scale 1.0", ["exported_density_4_scale1"], 3, false)
	_row("exported density 4 scale 2.0", ["exported_density_4_scale2"], 3, false)
	_row("exported density 8 scale 2.0", ["exported_density_8_scale2"], 3, false)
	_row("exported setting off scale 1.0", ["exported_setting_off_scale1"], 3, false)
	_row("exported setting off scale 2.0", ["exported_setting_off_scale2"], 3, false)
	_say("")
	_say("== Cold runs (single runs, never aggregated) ==")
	for name: String in ["quality_high_cold1", "quality_medium_cold1", "quality_low_cold1",
			"exported_high_cold1", "exported_high_repeat_cold1"]:
		if not _runs.has(name):
			_problems.append("cold run missing: " + name)
			continue
		var record: Dictionary = _runs[name]
		_say("COLD %s ready_ms=%d first_frame_ms=%.1f worst_warmup_ms=%.1f compiled_before=%d mean=%.4f p99=%.3f" % [
				name, int(_number(record, "startup.time_to_scene_ready_ms")),
				_number(record, "startup.first_frame_ms"),
				_number(record, "startup.worst_warmup_frame_ms"),
				int(_number(record, "pipeline_compilations.during_warmup.total")),
				_number(record, "frame_time_ms.mean"), _number(record, "frame_time_ms.p99")])
		var cold_cells: String = "| %s | %s | %s |" % [_fixed(_number(record, "frame_time_ms.mean"), 4),
				_fixed(_number(record, "frame_time_ms.p95"), 3),
				_fixed(_number(record, "frame_time_ms.p99"), 3)]
		_check_cell("cold mean | p95 | p99 of " + name, cold_cells)


func _budget_values() -> void:
	_say("")
	_say("== Budget values: largest value of any warm run at density 4 ==")
	var both: Array[Dictionary] = _warm(["density_4_scale1", "density_4_scale2"])
	var scale1: Array[Dictionary] = _warm(["density_4_scale1"])
	var representative: Array[Dictionary] = _warm(["quality_high", "layers_7_fx", "baseline_repeat"])
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUDGET_FILE))
	var budget: Dictionary = parsed
	var limits: Array = budget["limits"]
	_say("BUDGET_FILE provisional=%s limits=%d" % [str(budget.get("provisional")), limits.size()])
	for entry: Variant in limits:
		var limit: Dictionary = entry
		var metric: String = str(limit["metric"])
		var maximum: float = float(limit["max"])
		if metric == "frame_time_ms.p99":
			if not is_equal_approx(maximum, 8.33 / 2.0):
				_problems.append("frame-time limit is not one half of 8.33 ms")
			_say("  %-36s limit=%s (one half of 8.33)" % [metric, str(maximum)])
			continue
		var source: Array[Dictionary] = scale1 if metric.begins_with("memory.") else both
		var values: Array[float] = _values(source, metric)
		var highest: float = values[values.size() - 1]
		var rep_values: Array[float] = _values(representative, metric)
		var rep_highest: float = rep_values[rep_values.size() - 1]
		var equal: bool = is_equal_approx(highest, maximum)
		if not equal:
			_problems.append("budget limit %s = %s, the runs give %s" % [metric, str(maximum),
					str(highest)])
		if rep_highest > maximum:
			_problems.append("representative composition breaches " + metric)
		_say("  %-36s limit=%d runs_max=%d representative_max=%d share=%d%% %s" % [metric,
				int(maximum), int(highest), int(rep_highest),
				int(round(100.0 * rep_highest / maximum)), "equal" if equal else "DIFFERENT"])


func _special_claims() -> void:
	_say("")
	_say("== Frame mean minus render GPU mean (medians), render scale 2.0 ==")
	for density: String in ["0p5", "1", "2", "4", "8"]:
		var prefix: String = "proxy_representative_scale2" if density == "1" \
				else "density_%s_scale2" % density
		var records: Array[Dictionary] = _warm([prefix])
		var difference: float = _median(_values(records, "frame_time_ms.mean")) \
				- _median(_values(records, "render_gpu_ms.mean"))
		_say("  density %s: %.4f ms" % [density, difference])
	_say("== The same at render scale 1.0 ==")
	for density: String in ["0p5", "32"]:
		var records: Array[Dictionary] = _warm(["density_%s_scale1" % density])
		var difference: float = _median(_values(records, "frame_time_ms.mean")) \
				- _median(_values(records, "render_gpu_ms.mean"))
		_say("  density %s: %.4f ms" % [density, difference])
	_say("== Composition of the layer rows ==")
	for prefix: String in ["layers_1_track", "layers_2_facades", "layers_3_crowd",
			"layers_4_skyline", "layers_5_train", "layers_6_racers", "layers_7_fx"]:
		var record: Dictionary = _runs[prefix + "_warm1"]
		_say("  %s nodes=%d mesh_instances=%d multimesh_instances=%d particles=%d objects=%s" % [
				prefix, int(_number(record, "composition.nodes")),
				int(_number(record, "composition.mesh_instances")),
				int(_number(record, "composition.multimesh_instances")),
				int(_number(record, "composition.particle_count")),
				_cell(_warm([prefix]), "render_counts.objects.mean", 0)])
	_say("== Composition hashes ==")
	_say("  heavy_scale1      %s" % str(_value(_runs["heavy_scale1_warm1"], "composition.hash")))
	_say("  density_2_scale1  %s" % str(_value(_runs["density_2_scale1_warm1"], "composition.hash")))
	_say("== Counts that the sweep varies, per density at render scale 1.0 (median) ==")
	for density: String in ["0p5", "2", "4", "8", "16", "32"]:
		var records: Array[Dictionary] = _warm(["density_%s_scale1" % density])
		_say("  density %s objects=%s nodes=%s video_MiB=%s" % [density,
				_cell(records, "render_counts.objects.mean", 0),
				_cell(records, "nodes.count.max", 0),
				_cell(records, "memory.video_bytes.max", 1, 1048576.0)])
