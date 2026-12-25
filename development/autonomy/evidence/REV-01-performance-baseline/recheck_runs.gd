extends "res://development/autonomy/evidence/01-performance-baseline/check_runs.gd"
## Reviewer script of REV-01-performance-baseline. It runs the same checks as the builder's
## check_runs.gd (all helper functions are inherited unchanged) but writes the regenerated tables
## into the reviewer's evidence folder instead of the builder's, so that no file of the reviewed
## task is touched. The reviewer then compares the two tables files byte for byte.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-performance-baseline/recheck_runs.gd

const REVIEW_OUT: String = "res://development/autonomy/evidence/REV-01-performance-baseline/tables_regenerated.md"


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
		var out: FileAccess = FileAccess.open(REVIEW_OUT, FileAccess.WRITE)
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
	print("REVIEW_TABLES_WRITTEN %s" % REVIEW_OUT)
	print("CHECK_RUNS_OK" if _problems.is_empty() else "CHECK_RUNS_FAILED")
	quit(0 if _problems.is_empty() else 1)
