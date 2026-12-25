extends "res://tests/harness/suite.gd"
## Self-tests of the runner: quiet nested runs on the fixtures of `tests/harness/fixtures/`.
## A nested run prints nothing and has its own report and its own error capture, so a deliberately
## failing fixture never fails this run. The two fixtures that make the engine print an error
## marker (script error, parse error) are not used here: they run only with `-- --self-test-errors`.

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const AsyncFixture := preload("res://tests/harness/fixtures/fixture_async.gd")

const FIXTURES: String = "res://tests/harness/fixtures/"
const FAILING: String = "fixture_failing.gd"
## The formats of the time lines (docs/TESTING_GUIDE.md section 2). The duration line keeps the
## format that the supervisor and earlier evidence read.
const SUITE_TIME_PATTERN: String = "^TEST_SUITE_TIME (res://\\S+\\.gd) msec=(\\d+)$"
const SLOWEST_PATTERN: String = "^TESTS_SLOWEST rank=(\\d+) msec=(\\d+) suite=(res://\\S+\\.gd)$"
const DURATION_PATTERN: String = "^TESTS_DURATION run_msec=\\d+ since_engine_start_msec=\\d+$"

var _runner: Runner = null
var _report: Report = null


func test_a_passing_suite_gives_exit_code_0() -> void:
	await _run_fixtures(["fixture_passing.gd"])
	check_eq(_report.test_count(), 2, "tests")
	check_eq(_report.failed_count(), 0, "failed")
	check_eq(_report.count_with_status(CaseRecord.Status.PASSED), 2, "passed")
	check_eq(_report.exit_code(), 0, "exit code")
	check_eq(_last_line(), "TESTS_SUMMARY suites=1 tests=2 failed=0")


func test_a_failed_check_gives_one_line_with_suite_and_test_name_and_exit_code_1() -> void:
	await _run_fixtures([FAILING], "::test_fails_a_check_on_purpose")
	check_eq(_report.test_count(), 1, "tests")
	check_eq(_report.failed_count(), 1, "failed")
	check_eq(_report.exit_code(), 1, "exit code")
	check_eq(_lines_starting_with("TEST_FAIL ").size(), 1, "TEST_FAIL lines")
	check_eq(_line_with("TEST_FAIL "), "TEST_FAIL " + FIXTURES + FAILING
			+ "::test_fails_a_check_on_purpose -- deliberate failure: "
			+ "expected <5> (int) but got <4> (int)")
	check_eq(_last_line(), "TESTS_SUMMARY suites=1 tests=1 failed=1")


func test_further_failures_of_one_test_get_their_own_lines() -> void:
	await _run_fixtures([FAILING], "::test_fails_two_checks_on_purpose")
	check_eq(_report.failed_count(), 1, "one failed test, whatever the number of failed checks")
	check_eq(_lines_starting_with("TEST_FAIL ").size(), 1, "TEST_FAIL lines")
	check_eq(_lines_starting_with("TEST_FAIL_MORE ").size(), 1, "TEST_FAIL_MORE lines")
	check_contains(_line_with("TEST_FAIL "), "first deliberate failure")
	check_contains(_line_with("TEST_FAIL_MORE "), "second deliberate failure")


func test_one_failed_test_fails_a_run_whose_other_tests_pass() -> void:
	await _run_fixtures(["fixture_passing.gd", "fixture_no_check.gd"])
	check_eq(_report.count_with_status(CaseRecord.Status.PASSED), 2, "passed")
	check_eq(_report.count_with_status(CaseRecord.Status.FAILED), 1, "failed tests")
	check_eq(_report.exit_code(), 1, "exit code")
	check_eq(_last_line(), "TESTS_SUMMARY suites=2 tests=3 failed=1")
	check_contains(_line_with("TEST_SUITE " + FIXTURES + "fixture_no_check.gd"), "tests=1 failed=1")


func test_awaitable_tests_set_up_and_tear_down_are_awaited() -> void:
	AsyncFixture.tear_downs_completed = 0
	await _run_fixtures(["fixture_async.gd"])
	check_eq(_report.test_count(), 2, "tests")
	check_eq(_report.failed_count(), 0, "failed")
	check_eq(AsyncFixture.tear_downs_completed, 2, "completed tear-downs")
	var record: CaseRecord = _report.find_record("test_checks_after_three_frames")
	if check_not_null(record, "record of the awaiting test"):
		check_eq(record.checks, 1, "the check made after the awaits was counted")
		check_eq(record.status(), CaseRecord.Status.PASSED)


func test_a_test_that_outlives_its_limit_times_out() -> void:
	var started_msec: int = Time.get_ticks_msec()
	await _run_fixtures(["fixture_timeout.gd"])
	var elapsed_msec: int = Time.get_ticks_msec() - started_msec
	check_eq(_report.failed_count(), 1, "failed")
	check_eq(_report.exit_code(), 1, "exit code")
	check(elapsed_msec < 3000, "the runner stopped waiting (it took %d ms)" % elapsed_msec)
	var record: CaseRecord = _report.find_record("test_waits_far_longer_than_its_limit")
	if check_not_null(record, "record of the test"):
		check(record.abandoned, "the record is marked abandoned")
		check_eq(record.failures.size(), 1, "failures")
		check_contains(record.failures[0], "timed out")
		check_contains(record.failures[0], "(limit 40 ms)")
	check_contains(_line_with("TEST_FAIL "), "::test_waits_far_longer_than_its_limit -- timed out")


func test_a_blocking_test_over_its_limit_fails() -> void:
	await _run_fixtures(["fixture_slow_sync.gd"])
	check_eq(_report.failed_count(), 1, "failed")
	var record: CaseRecord = _report.find_record("test_blocks_longer_than_its_limit")
	if check_not_null(record, "record of the test"):
		check(not record.abandoned, "the test did finish")
		check_eq(record.checks, 1, "its check was counted")
		check_contains(record.failures[0], "over its limit of 1 ms")


func test_a_test_without_a_check_fails() -> void:
	await _run_fixtures(["fixture_no_check.gd"])
	check_eq(_report.failed_count(), 1, "failed")
	check_contains(_line_with("TEST_FAIL "), "::test_makes_no_check -- the test made no check")


func test_a_skipped_test_is_neither_passed_nor_failed() -> void:
	await _run_fixtures(["fixture_skip.gd"])
	check_eq(_report.test_count(), 2, "tests")
	check_eq(_report.count_with_status(CaseRecord.Status.SKIPPED), 1, "skipped")
	check_eq(_report.count_with_status(CaseRecord.Status.PASSED), 1, "passed")
	check_eq(_report.failed_count(), 0, "failed")
	check_eq(_report.exit_code(), 0, "exit code")
	check_contains(_line_with("TEST_SKIP "), "::test_is_skipped -- deliberate skip of fixture_skip")
	check_contains(_line_with("TESTS_INFO "), "passed=1 skipped=1 ")


func test_a_check_after_the_test_is_over_fails_the_run() -> void:
	await _run_fixtures(["fixture_late_check.gd"], "", 2)
	check_eq(_report.test_count(), 1, "tests")
	check_eq(_report.failed_count(), 1, "failed")
	check_eq(_report.exit_code(), 1, "exit code")
	var record: CaseRecord = _report.find_record("test_forgets_to_await")
	if check_not_null(record, "record of the test"):
		check_eq(record.checks, 1, "checks made in time")
		check_eq(record.late_checks, 1, "late checks")
	check_contains(_line_with("TEST_FAIL "), "::test_forgets_to_await -- 1 check(s) ran after the")
	check_contains(_line_with("TEST_SUITE "), "tests=1 failed=1 skipped=0")


func test_an_engine_error_logged_during_a_test_fails_that_test() -> void:
	await _run_fixtures(["fixture_engine_error.gd"])
	check_eq(_report.test_count(), 3, "tests")
	check_eq(_report.failed_count(), 1, "failed")
	check_eq(_report.engine_warnings, 1, "warnings are counted")
	var left_behind: CaseRecord = _report.find_record("test_leaves_a_logged_error_behind")
	if check_not_null(left_behind, "record of the test that leaves the error behind"):
		check_eq(left_behind.status(), CaseRecord.Status.FAILED)
		check_contains(left_behind.failures[0], "logged during the test: engine error: synthetic")
	var taken: CaseRecord = _report.find_record("test_takes_the_error_it_provoked")
	if check_not_null(taken, "record of the test that takes its error"):
		check_eq(taken.status(), CaseRecord.Status.PASSED)
	var warned: CaseRecord = _report.find_record("test_a_warning_fails_nothing")
	if check_not_null(warned, "record of the test that logs a warning"):
		check_eq(warned.status(), CaseRecord.Status.PASSED)


func test_an_engine_error_outside_any_test_fails_the_run() -> void:
	_runner = Runner.new(scene_tree())
	_runner.quiet = true
	_runner.drain_frames = 0
	_runner.capture.record(Logger.ERROR_TYPE_ERROR, "self_test", "self_test.gd", 1,
			"synthetic error before the first suite", "")
	_report = await _runner.run([FIXTURES + "fixture_passing.gd"])
	check_eq(_report.count_with_status(CaseRecord.Status.FAILED), 0, "failed tests")
	check_eq(_report.run_problems.size(), 1, "problems of the run")
	check_eq(_report.exit_code(), 1, "exit code")
	check_contains(_line_with("TEST_FAIL <run>::<harness>"), "synthetic error before the first")
	check_eq(_last_line(), "TESTS_SUMMARY suites=1 tests=2 failed=1")


func test_a_script_that_is_not_a_suite_fails_to_load() -> void:
	await _run_fixtures(["fixture_not_a_suite.gd"])
	_check_one_load_failure("fixture_not_a_suite.gd",
			"it does not extend res://tests/harness/suite.gd")


func test_a_missing_suite_file_fails_to_load() -> void:
	await _run_fixtures(["fixture_that_does_not_exist.gd"])
	_check_one_load_failure("fixture_that_does_not_exist.gd", "file not found")


func test_a_suite_without_a_test_method_fails_to_load() -> void:
	await _run_fixtures(["fixture_no_tests.gd"])
	_check_one_load_failure("fixture_no_tests.gd", "it has no method whose name starts with test_")


func test_a_suite_that_fails_to_load_fails_a_run_whose_tests_all_pass() -> void:
	await _run_fixtures(["fixture_passing.gd", "fixture_not_a_suite.gd"])
	check_eq(_report.count_with_status(CaseRecord.Status.PASSED), 2, "passed tests")
	check_eq(_report.count_with_status(CaseRecord.Status.FAILED), 0, "failed tests")
	check_eq(_report.load_failure_paths.size(), 1, "suites that failed to load")
	check_eq(_report.failed_count(), 1, "the load failure counts as one failure")
	check_eq(_report.exit_code(), 1, "exit code")
	check_eq(_last_line(), "TESTS_SUMMARY suites=2 tests=2 failed=1")


func test_the_filter_selects_by_suite_path_and_test_name() -> void:
	var both: PackedStringArray = ["fixture_passing.gd", "fixture_skip.gd"]
	await _run_fixtures(both, "fixture_passing.gd::test_passes_too")
	check_eq(_report.test_count(), 1, "tests for a full name")
	check_eq(_report.suite_paths.size(), 1, "suites for a full name")
	check_not_null(_report.find_record("test_passes_too"), "the named test ran")
	check_contains(_line_with("TESTS_INFO "), "filter=fixture_passing.gd::test_passes_too")
	await _run_fixtures(both, "fixture_skip")
	check_eq(_report.test_count(), 2, "tests for a suite name")
	await _run_fixtures(both, "test_passes")
	check_eq(_report.test_count(), 3, "tests for a part of a test name")
	check_eq(_report.suite_paths.size(), 2, "suites for a part of a test name")
	check_eq(_report.exit_code(), 0, "exit code")


func test_a_filter_that_selects_nothing_fails_the_run() -> void:
	await _run_fixtures(["fixture_passing.gd"], "no_test_has_this_name")
	check_eq(_report.test_count(), 0, "tests")
	check_eq(_report.failed_count(), 1, "failed")
	check_eq(_report.exit_code(), 1, "exit code")
	check_contains(_line_with("TEST_FAIL "), "<run>::<harness> -- no test was selected")
	check_eq(_last_line(), "TESTS_SUMMARY suites=0 tests=0 failed=1")


func test_a_run_without_suites_fails() -> void:
	await _run_fixtures([])
	check_eq(_report.exit_code(), 1, "exit code")
	check_eq(_last_line(), "TESTS_SUMMARY suites=0 tests=0 failed=1")


func test_discovery_finds_only_test_files_one_folder_below_the_root() -> void:
	var root: String = FIXTURES + "discovery"
	var found: PackedStringArray = Runner.discover(root)
	check_eq(found, PackedStringArray([root + "/area_a/test_one.gd", root + "/area_b/test_two.gd"]))
	_runner = Runner.new(scene_tree())
	_runner.quiet = true
	_runner.drain_frames = 0
	_report = await _runner.run(found)
	check_eq(_last_line(), "TESTS_SUMMARY suites=2 tests=2 failed=0")


func test_discovery_of_the_real_tree_finds_this_suite_and_no_fixture() -> void:
	var found: PackedStringArray = Runner.discover()
	check(found.has("res://tests/harness/test_runner.gd"), "this suite is found")
	check(found.has("res://tests/harness/test_suite_checks.gd"), "the suite of the checks is found")
	var sorted: PackedStringArray = found.duplicate()
	sorted.sort()
	check_eq(found, sorted, "the suites are in sorted order")
	for path: String in found:
		var parts: PackedStringArray = path.trim_prefix("res://tests/").split("/")
		check_eq(parts.size(), 2, "%s lies one folder below res://tests" % path)
		var file: String = path.get_file()
		check(file.begins_with("test_") and file.ends_with(".gd"), "%s is test_*.gd" % path)


func test_tests_run_while_the_root_window_is_inside_the_tree() -> void:
	check_not_null(scene_tree(), "the scene tree of the run")
	check(scene_tree().root.is_inside_tree(), "a node added to the root is ready at once")


func test_the_last_lines_of_a_run_are_duration_info_and_summary() -> void:
	await _run_fixtures(["fixture_passing.gd"])
	var count: int = _runner.lines.size()
	var suite: String = FIXTURES + "fixture_passing.gd"
	if check_eq(count, 6, "suite, its time, the slowest list, duration, info and summary"):
		check_eq(_runner.lines[count - 6], "TEST_SUITE " + suite + " tests=2 failed=0 skipped=0")
		var time: RegExMatch = _match(SUITE_TIME_PATTERN, _runner.lines[count - 5])
		if check_not_null(time, "the time line of the suite: " + _runner.lines[count - 5]):
			check_eq(time.get_string(1), suite, "the time line names the suite")
			check_eq(_runner.lines[count - 4], "TESTS_SLOWEST rank=1 msec=%s suite=%s"
					% [time.get_string(2), suite], "the list of the slowest suites")
		check_not_null(_match(DURATION_PATTERN, _runner.lines[count - 3]),
				"duration line: " + _runner.lines[count - 3])
		check_eq(_runner.lines[count - 2],
				"TESTS_INFO passed=2 skipped=0 engine_warnings=0 filter=<none>")
		check_eq(_runner.lines[count - 1], _report.summary_line())
		check_eq(_runner.lines[count - 1], "TESTS_SUMMARY suites=1 tests=2 failed=0")


func test_each_suite_that_ran_a_test_reports_its_duration_after_its_suite_line() -> void:
	var names: PackedStringArray = ["fixture_passing.gd", "fixture_not_a_suite.gd",
			"fixture_async.gd", "fixture_skip.gd"]
	await _run_fixtures(names)
	var suite_lines: PackedStringArray = _lines_starting_with("TEST_SUITE ")
	var time_lines: PackedStringArray = _lines_starting_with("TEST_SUITE_TIME ")
	check_eq(suite_lines.size(), 3, "the suite that failed to load has no TEST_SUITE line")
	check_eq(time_lines.size(), 3, "nor a time line")
	var timed: PackedStringArray = PackedStringArray()
	for index: int in _runner.lines.size():
		var time: RegExMatch = _match(SUITE_TIME_PATTERN, _runner.lines[index])
		if time == null:
			continue
		timed.append(time.get_string(1))
		check(index > 0 and _runner.lines[index - 1].begins_with(
				"TEST_SUITE %s tests=" % time.get_string(1)),
				"the time line of %s follows its TEST_SUITE line" % time.get_string(1))
		var position: int = _report.timed_suite_paths.find(time.get_string(1))
		if check(position >= 0, "the report holds the time of %s" % time.get_string(1)):
			check_eq(int(time.get_string(2)), Report.to_msec(_report.timed_suite_usec[position]),
					"the printed milliseconds are those of the report")
	check_eq(timed, PackedStringArray([FIXTURES + "fixture_passing.gd",
			FIXTURES + "fixture_async.gd", FIXTURES + "fixture_skip.gd"]), "suites in run order")
	check_eq(_report.timed_suite_paths, timed, "the report keeps them in the same order")
	for line: String in time_lines:
		check_not_null(_match(SUITE_TIME_PATTERN, line), "format of " + line)


func test_the_slowest_suites_stand_between_the_suites_and_the_duration_line() -> void:
	await _run_fixtures(["fixture_passing.gd", "fixture_async.gd", "fixture_skip.gd"])
	var slowest: PackedStringArray = _lines_starting_with("TESTS_SLOWEST ")
	check_eq(slowest.size(), 3, "one line per suite when fewer than ten ran")
	if slowest.is_empty():
		return
	var first_slowest: int = _runner.lines.find(slowest[0])
	var last_time: int = -1
	for index: int in _runner.lines.size():
		if _runner.lines[index].begins_with("TEST_SUITE"):
			last_time = index
	check_eq(first_slowest, last_time + 1, "the list follows the last line of a suite")
	check(_runner.lines[first_slowest + slowest.size()].begins_with("TESTS_DURATION "),
			"the duration line follows the list")
	var previous_msec: int = -1
	var listed: PackedStringArray = PackedStringArray()
	for rank: int in slowest.size():
		var entry: RegExMatch = _match(SLOWEST_PATTERN, slowest[rank])
		if not check_not_null(entry, "format of " + slowest[rank]):
			continue
		check_eq(int(entry.get_string(1)), rank + 1, "ranks count from 1")
		var msec: int = int(entry.get_string(2))
		check(previous_msec < 0 or msec <= previous_msec, "the slowest first: " + slowest[rank])
		previous_msec = msec
		listed.append(entry.get_string(3))
		check(_runner.lines.has("TEST_SUITE_TIME %s msec=%d" % [entry.get_string(3), msec]),
				"the listed time is the time line of " + entry.get_string(3))
	listed.sort()
	var expected: PackedStringArray = _report.timed_suite_paths.duplicate()
	expected.sort()
	check_eq(listed, expected, "every suite that ran is listed once")
	check_not_null(_match(DURATION_PATTERN, _line_with("TESTS_DURATION ")), "duration format")
	check_eq(_line_with("TESTS_INFO "),
			"TESTS_INFO passed=5 skipped=1 engine_warnings=0 filter=<none>", "info format")
	check_eq(_last_line(), "TESTS_SUMMARY suites=3 tests=6 failed=0", "summary format")


func test_the_list_of_the_slowest_holds_ten_suites_slowest_first_ties_by_path() -> void:
	var report: Report = Report.new()
	var usec: PackedInt64Array = [5000, 120000, 999, 7000, 120000, 64000, 1500, 30000, 2000, 2999,
			88000, 4000]
	for index: int in usec.size():
		report.add_suite_time("res://tests/area/test_%02d.gd" % index, usec[index])
	var lines: PackedStringArray = report.slowest_lines()
	check_eq(Report.SLOWEST_COUNT, 10, "the run lists ten suites")
	check_eq(lines, PackedStringArray([
		"TESTS_SLOWEST rank=1 msec=120 suite=res://tests/area/test_01.gd",
		"TESTS_SLOWEST rank=2 msec=120 suite=res://tests/area/test_04.gd",
		"TESTS_SLOWEST rank=3 msec=88 suite=res://tests/area/test_10.gd",
		"TESTS_SLOWEST rank=4 msec=64 suite=res://tests/area/test_05.gd",
		"TESTS_SLOWEST rank=5 msec=30 suite=res://tests/area/test_07.gd",
		"TESTS_SLOWEST rank=6 msec=7 suite=res://tests/area/test_03.gd",
		"TESTS_SLOWEST rank=7 msec=5 suite=res://tests/area/test_00.gd",
		"TESTS_SLOWEST rank=8 msec=4 suite=res://tests/area/test_11.gd",
		"TESTS_SLOWEST rank=9 msec=2 suite=res://tests/area/test_09.gd",
		"TESTS_SLOWEST rank=10 msec=2 suite=res://tests/area/test_08.gd",
	]), "ten lines; equal microseconds in path order; milliseconds rounded down")
	check_eq(report.slowest_lines(0), PackedStringArray(), "a list of none")
	check_eq(Report.new().slowest_lines(), PackedStringArray(), "a run without a suite lists none")
	check_eq(Report.suite_time_line("res://tests/area/test_00.gd", 1999),
			"TEST_SUITE_TIME res://tests/area/test_00.gd msec=1", "the line of one suite")


func test_the_tests_of_the_long_run_are_held_back_unless_the_run_is_long() -> void:
	var long_fixture: String = FIXTURES + "fixture_long.gd"
	await _run_fixtures(["fixture_long.gd", "fixture_passing.gd"])
	check_eq(_report.test_count(), 3, "tests of the default run")
	check_null(_report.find_record("test_runs_only_in_the_long_run"), "the long test did not run")
	check_not_null(_report.find_record("test_runs_in_every_run"), "the other test of its suite ran")
	check_eq(_report.exit_code(), 0, "exit code of the default run")
	check_eq(_line_with("TEST_SUITE " + long_fixture),
			"TEST_SUITE %s tests=1 failed=0 skipped=0" % long_fixture, "its suite line")
	var count: int = _runner.lines.size()
	if check(count >= 4, "lines of the default run"):
		check_eq(_runner.lines[count - 4], "TESTS_LONG held_back=1 included=0",
				"the line of the long tests stands before the duration line")
		check_eq(_runner.lines[count - 1], "TESTS_SUMMARY suites=2 tests=3 failed=0")
	await _run_fixtures(["fixture_long.gd", "fixture_passing.gd"], "", 0, true)
	check_eq(_report.test_count(), 4, "tests of the long run")
	check_not_null(_report.find_record("test_runs_only_in_the_long_run"), "the long test ran")
	check_eq(_report.exit_code(), 0, "exit code of the long run")
	check_eq(_line_with("TESTS_LONG "), "TESTS_LONG held_back=0 included=1", "long run")
	check_eq(_last_line(), "TESTS_SUMMARY suites=2 tests=4 failed=0")
	# A filter that selects the long test alone selects nothing without --long.
	await _run_fixtures(["fixture_long.gd"], "test_runs_only_in_the_long_run")
	check_eq(_report.test_count(), 0, "a filtered default run")
	check_eq(_line_with("TESTS_LONG "), "TESTS_LONG held_back=1 included=0", "filtered run")
	check_eq(_report.exit_code(), 1, "no test was selected")
	await _run_fixtures(["fixture_passing.gd"], "", 0, true)
	check_eq(_line_with("TESTS_LONG "), "", "no line when no selected suite has long tests")


func test_a_long_test_that_the_suite_does_not_have_fails_its_load() -> void:
	await _run_fixtures(["fixture_long_unknown.gd"])
	_check_one_load_failure("fixture_long_unknown.gd",
			"LONG_TESTS names test_that_does_not_exist, which is no test of the suite")


func _run_fixtures(names: PackedStringArray, filter_text: String = "", drain: int = 0,
		long: bool = false) -> void:
	_runner = Runner.new(scene_tree())
	_runner.quiet = true
	_runner.filter = filter_text
	_runner.drain_frames = drain
	_runner.long_run = long
	var paths: PackedStringArray = PackedStringArray()
	for fixture_name: String in names:
		paths.append(FIXTURES + fixture_name)
	_report = await _runner.run(paths)


func _check_one_load_failure(fixture_name: String, reason: String) -> void:
	check_eq(_report.test_count(), 0, "tests")
	check_eq(_report.load_failure_paths.size(), 1, "suites that failed to load")
	check_eq(_report.failed_count(), 1, "failed")
	check_eq(_report.exit_code(), 1, "exit code")
	check_eq(_line_with("TEST_FAIL "), "TEST_FAIL %s%s::<load> -- suite failed to load: %s"
			% [FIXTURES, fixture_name, reason])
	check_eq(_last_line(), "TESTS_SUMMARY suites=1 tests=0 failed=1")


func _match(pattern: String, text: String) -> RegExMatch:
	return RegEx.create_from_string(pattern).search(text)


func _last_line() -> String:
	return _runner.lines[_runner.lines.size() - 1] if _runner.lines.size() > 0 else ""


func _line_with(fragment: String) -> String:
	for line: String in _runner.lines:
		if line.contains(fragment):
			return line
	return ""


func _lines_starting_with(prefix: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for line: String in _runner.lines:
		if line.begins_with(prefix):
			found.append(line)
	return found
