extends RefCounted
## Finds, loads and runs test suites and reports the result (docs/TESTING_GUIDE.md).
## Harness scripts are bound by path, not by `class_name`, so that the test entry point does not
## depend on the editor's class cache.

const Suite := preload("res://tests/harness/suite.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")
const Report := preload("res://tests/harness/report.gd")
const EngineErrorCapture := preload("res://tests/harness/engine_error_capture.gd")
const DataHold := preload("res://tests/harness/data_hold.gd")

const TESTS_ROOT: String = "res://tests"
const SUITE_FILE_PREFIX: String = "test_"
const TEST_METHOD_PREFIX: String = "test_"
const DEFAULT_DRAIN_FRAMES: int = 1
## The constant of a suite that names its tests of the long run (docs/TESTING_GUIDE.md section 5).
const LONG_TESTS_CONSTANT: String = "LONG_TESTS"

## Only tests whose `<suite path>::<test method>` contains this text run. Empty: all.
var filter: String = ""
## The long run (`-- --long`): also the tests that a suite lists in its constant `LONG_TESTS`.
## Without it they are held back, and the run says how many (`TESTS_LONG`).
var long_run: bool = false
## A quiet run prints nothing; its lines are still collected in `lines` (used by the self-tests).
var quiet: bool = false
## Frames waited after the last test of each suite before its suite objects are released. A check
## that a coroutine makes after its test is over (a missing `await`) is seen until then; releasing
## a suite object cancels the coroutines of that object that are still waiting, without a trace.
var drain_frames: int = DEFAULT_DRAIN_FRAMES
## Data files and scenes that the run loads at its start and holds to its end (`DataHold`; task
## 03-test-time-budget). Empty: none. A held file that a test changed in place fails the run.
var hold_paths: PackedStringArray = PackedStringArray()
## Every line this run reported, in order.
var lines: PackedStringArray = PackedStringArray()
var capture: EngineErrorCapture = EngineErrorCapture.new()

var _tree: SceneTree = null


func _init(tree: SceneTree) -> void:
	_tree = tree


## Suites are the files `tests/<area>/test_*.gd`, one folder level below `tests/`, in sorted order.
## A folder that holds a `.gdignore` file is not searched.
static func discover(root: String = TESTS_ROOT) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var areas: PackedStringArray = DirAccess.get_directories_at(root)
	areas.sort()
	for area: String in areas:
		var folder: String = root.path_join(area)
		if FileAccess.file_exists(folder.path_join(".gdignore")):
			continue
		var files: PackedStringArray = DirAccess.get_files_at(folder)
		files.sort()
		for file: String in files:
			if file.begins_with(SUITE_FILE_PREFIX) and file.ends_with(".gd"):
				found.append(folder.path_join(file))
	return found


## Runs the given suites one after the other. Call it with `await`.
func run(suite_paths: PackedStringArray) -> Report:
	var report: Report = Report.new()
	var started_usec: int = Time.get_ticks_usec()
	OS.add_logger(capture)
	# Inside the time of the run: holding the files costs their first load.
	var data_hold: DataHold = null
	if not hold_paths.is_empty():
		data_hold = DataHold.new()
		for path: String in data_hold.hold(hold_paths):
			report.run_problems.append("the data file %s to be held does not load" % path)
		_collect_outside_errors(report, "while the data files were loaded")
	for path: String in suite_paths:
		await _run_suite(path, report)
	_collect_outside_errors(report, "after the last test")
	if data_hold != null:
		var changed: PackedStringArray = data_hold.changed_paths()
		for path: String in changed:
			report.run_problems.append("the held data file %s was changed in place during the run"
					% path)
		_emit("TESTS_HELD files=%d changed=%d" % [data_hold.held_count(), changed.size()])
		data_hold.release()
	OS.remove_logger(capture)
	report.engine_warnings = capture.warning_count()
	for line: String in report.slowest_lines(Report.SLOWEST_COUNT):
		_emit(line)
	if report.long_held_back + report.long_included > 0:
		_emit(report.long_line())
	if report.test_count() == 0 and report.failed_count() == 0:
		report.run_problems.append("no test was selected")
	for problem: String in report.run_problems:
		_emit("TEST_FAIL <run>::<harness> -- %s" % problem)
	if not quiet:  # MUTATION PROBE (to the next blank line)
		_probe_lines.append(_probe_line("<run>", PackedInt64Array(), 0)
				+ " frames=%d" % Engine.get_process_frames())
		var probe_file: FileAccess = FileAccess.open(
				"res://development/autonomy/evidence/03-slipstream/%s.txt" % (
				"probe_filtered" if filter != "" else "whole_run_probe_after"), FileAccess.WRITE)
		for probe_line: String in _probe_lines:
			probe_file.store_line(probe_line)
		probe_file.close()

	report.run_usec = Time.get_ticks_usec() - started_usec
	_emit("TESTS_DURATION run_msec=%d since_engine_start_msec=%d"
			% [_to_msec(report.run_usec), Time.get_ticks_msec()])
	_emit("TESTS_INFO passed=%d skipped=%d engine_warnings=%d filter=%s" % [
			report.count_with_status(CaseRecord.Status.PASSED),
			report.count_with_status(CaseRecord.Status.SKIPPED),
			report.engine_warnings, filter if filter != "" else "<none>"])
	_emit(report.summary_line())
	return report


## Prints `TEST_SUITE` and, after it, `TEST_SUITE_TIME` for a suite that ran at least one test.
func _run_suite(path: String, report: Report) -> void:
	var started_usec: int = Time.get_ticks_usec()
	var probe_before: PackedInt64Array = SimHash.probe.duplicate()  # MUTATION PROBE
	var script: GDScript = _load_suite(path, report)
	if script == null:
		return
	var selected: PackedStringArray = PackedStringArray()
	var declared: PackedStringArray = PackedStringArray()
	var long_tests: PackedStringArray = PackedStringArray()
	var listed: Variant = script.get_script_constant_map().get(LONG_TESTS_CONSTANT, null)
	if listed != null and typeof(listed) != TYPE_PACKED_STRING_ARRAY:
		_load_failure(report, path, "%s is not a PackedStringArray" % LONG_TESTS_CONSTANT)
		return
	if listed != null:
		long_tests = PackedStringArray(listed)
	var held_back: int = 0
	var included: int = 0
	for info: Dictionary in script.get_script_method_list():
		var method_name: String = str(info["name"])
		if not method_name.begins_with(TEST_METHOD_PREFIX) or declared.has(method_name):
			continue
		declared.append(method_name)
		if filter != "" and not (path + "::" + method_name).contains(filter):
			continue
		if long_tests.has(method_name):
			if not long_run:
				held_back += 1
				continue
			included += 1
		selected.append(method_name)
	if declared.is_empty():
		_load_failure(report, path, "it has no method whose name starts with test_")
		return
	for long_name: String in long_tests:
		if not declared.has(long_name):
			_load_failure(report, path, "%s names %s, which is no test of the suite"
					% [LONG_TESTS_CONSTANT, long_name])
			return
	report.long_held_back += held_back
	report.long_included += included
	if selected.is_empty():
		return
	report.suite_paths.append(path)
	var records: Array[CaseRecord] = []
	# The suite objects of the finished tests live until the suite is over (see `drain_frames`).
	var finished_instances: Array[Suite] = []
	for method_name: String in selected:
		records.append(await _run_case(script, path, method_name, report, finished_instances))
	for index: int in drain_frames:
		await _tree.process_frame
	finished_instances.clear()
	var failed: int = 0
	var skipped: int = 0
	for record: CaseRecord in records:
		if record.late_checks > 0:
			_emit("TEST_FAIL %s -- %d check(s) ran after the test had finished (a missing await?)"
					% [record.full_name(), record.late_checks])
		match record.status():
			CaseRecord.Status.FAILED:
				failed += 1
			CaseRecord.Status.SKIPPED:
				skipped += 1
	_emit("TEST_SUITE %s tests=%d failed=%d skipped=%d" % [path, selected.size(), failed, skipped])
	var suite_usec: int = Time.get_ticks_usec() - started_usec
	report.add_suite_time(path, suite_usec)
	_emit(Report.suite_time_line(path, suite_usec))
	_probe_lines.append(_probe_line(path, probe_before, suite_usec))  # MUTATION PROBE


var _probe_lines: PackedStringArray = PackedStringArray()  # MUTATION PROBE


func _probe_line(path: String, before: PackedInt64Array, usec: int) -> String:  # MUTATION PROBE
	var now: PackedInt64Array = SimHash.probe.duplicate()
	if not before.is_empty():
		for index: int in now.size():
			now[index] -= before[index]
	return ("PROBE %s suite_usec=%d hash=%d/%d/%d solo_step=%d/%d multi_step=%d/%d snap=%d/%d"
			+ " restore=%d/%d copy=%d/%d setup=%d/%d observe=%d/%d state_hash=%d") % [path, usec,
			now[0], now[1], now[2], now[3], now[4], now[18], now[19], now[5], now[6], now[7],
			now[8], now[9], now[10], now[11], now[12], now[13], now[14], now[17]]


func _load_suite(path: String, report: Report) -> GDScript:
	_collect_outside_errors(report, "before loading %s" % path)
	if not ResourceLoader.exists(path):
		return _load_failure(report, path, "file not found")
	var resource: Resource = ResourceLoader.load(path)
	var errors: PackedStringArray = capture.drain_errors()
	if errors.size() > 0:
		return _load_failure(report, path, "the engine reported %d error(s), first: %s"
				% [errors.size(), errors[0]])
	var script: GDScript = resource as GDScript
	if script == null:
		return _load_failure(report, path, "it is not a GDScript")
	if not script.can_instantiate():
		return _load_failure(report, path, "the script cannot be instantiated")
	var base: Script = script.get_base_script()
	while base != null and base != Suite:
		base = base.get_base_script()
	if base == null:
		return _load_failure(report, path, "it does not extend res://tests/harness/suite.gd")
	return script


## Records a suite that could not be loaded. It counts as one failure. Returns null.
func _load_failure(report: Report, path: String, reason: String) -> GDScript:
	if not report.suite_paths.has(path):
		report.suite_paths.append(path)
	report.load_failure_paths.append(path)
	report.load_failure_reasons.append(reason)
	_emit("TEST_FAIL %s::<load> -- suite failed to load: %s" % [path, reason])
	return null


## Runs one test on a fresh suite object and adds the object of a test that finished to
## `finished_instances`. After a time-out the runner only stops waiting: the engine offers no way
## to cancel the test, so it may go on later; nothing it then reports is counted (`abandoned`).
func _run_case(script: GDScript, path: String, method_name: String, report: Report,
		finished_instances: Array[Suite]) -> CaseRecord:
	_collect_outside_errors(report, "before %s::%s" % [path, method_name])
	var record: CaseRecord = CaseRecord.new(path, method_name)
	report.records.append(record)
	var instance: Suite = script.new() as Suite
	if instance == null:
		record.add_failure("the suite could not be instantiated")
	else:
		instance.bind_case(_tree, record, capture)
		var limit_usec: int = maxi(1, instance.get_timeout_msec()) * 1000
		var done: Array[bool] = [false]
		var started_usec: int = Time.get_ticks_usec()
		# Not awaited: the call returns at the first suspension of the test, or when it is over.
		_drive_case(instance, method_name, done)
		while not done[0] and Time.get_ticks_usec() - started_usec < limit_usec:
			await _tree.process_frame
		record.duration_usec = Time.get_ticks_usec() - started_usec
		if not done[0]:
			record.abandoned = true
			record.add_failure("timed out: not finished after %d ms (limit %d ms)"
					% [_to_msec(record.duration_usec), _to_msec(limit_usec)])
		else:
			finished_instances.append(instance)
			if record.duration_usec > limit_usec:
				record.add_failure("took %d ms, over its limit of %d ms"
						% [_to_msec(record.duration_usec), _to_msec(limit_usec)])
	for error: String in capture.drain_errors():
		record.add_failure("logged during the test: %s" % error)
	if record.failures.is_empty() and record.checks == 0 and not record.skipped:
		record.add_failure("the test made no check")
	record.closed = true
	if record.failures.size() > 0:
		_emit("TEST_FAIL %s -- %s" % [record.full_name(), record.failures[0]])
		for index: int in range(1, record.failures.size()):
			_emit("TEST_FAIL_MORE %s -- %s" % [record.full_name(), record.failures[index]])
	elif record.skipped:
		_emit("TEST_SKIP %s -- %s" % [record.full_name(), record.skip_reason])
	return record


## One test: set-up, the test method, tear-down. `Object.call` is used so that each of the three
## may be a plain method or a coroutine.
func _drive_case(instance: Suite, method_name: String, done: Array[bool]) -> void:
	await instance.call(&"set_up")
	await instance.call(StringName(method_name))
	await instance.call(&"tear_down")
	done[0] = true


## An engine error that no test and no suite load caused still fails the run.
func _collect_outside_errors(report: Report, where: String) -> void:
	for error: String in capture.drain_errors():
		report.run_problems.append("logged outside a test (%s): %s" % [where, error])


func _emit(line: String) -> void:
	lines.append(line)
	if not quiet:
		print(line)


func _to_msec(usec: int) -> int:
	return int(float(usec) / 1000.0)
