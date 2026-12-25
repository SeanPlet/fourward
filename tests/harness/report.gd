extends RefCounted
## Results of one test run and the numbers of its summary line.

const CaseRecord := preload("res://tests/harness/case_record.gd")

## Number of suites that the end of a run lists as the slowest.
const SLOWEST_COUNT: int = 10

var records: Array[CaseRecord] = []
## Suites that ran at least one test or failed to load.
var suite_paths: PackedStringArray = PackedStringArray()
## Suites that ran at least one test, and the duration of each at the same index: from the start of
## its load to its `TEST_SUITE` line, in microseconds.
var timed_suite_paths: PackedStringArray = PackedStringArray()
var timed_suite_usec: PackedInt64Array = PackedInt64Array()
## Suites that could not be loaded: path and reason at the same index.
var load_failure_paths: PackedStringArray = PackedStringArray()
var load_failure_reasons: PackedStringArray = PackedStringArray()
## Problems of the run itself (an engine error outside a test, no test selected).
var run_problems: PackedStringArray = PackedStringArray()
var engine_warnings: int = 0
var run_usec: int = 0
## Tests of the long run (`LONG_TESTS` of their suite) that the filter selected: held back by a
## run without `--long`, or run by a run with it.
var long_held_back: int = 0
var long_included: int = 0


func test_count() -> int:
	return records.size()


func count_with_status(status: CaseRecord.Status) -> int:
	var count: int = 0
	for record: CaseRecord in records:
		if record.status() == status:
			count += 1
	return count


## Failed tests, suites that failed to load and problems of the run.
func failed_count() -> int:
	return (count_with_status(CaseRecord.Status.FAILED) + load_failure_paths.size()
			+ run_problems.size())


func find_record(test_name: String) -> CaseRecord:
	for record: CaseRecord in records:
		if record.test_name == test_name:
			return record
	return null


func summary_line() -> String:
	return "TESTS_SUMMARY suites=%d tests=%d failed=%d" % [
			suite_paths.size(), test_count(), failed_count()]


func add_suite_time(path: String, usec: int) -> void:
	timed_suite_paths.append(path)
	timed_suite_usec.append(usec)


## `TEST_SUITE_TIME <suite path> msec=<n>`: the line after the `TEST_SUITE` line of a suite.
static func suite_time_line(path: String, usec: int) -> String:
	return "TEST_SUITE_TIME %s msec=%d" % [path, to_msec(usec)]


## Indices into `timed_suite_paths` of at most `count` suites, the slowest first; suites of equal
## duration in the order of their paths.
func slowest_suites(count: int) -> PackedInt32Array:
	var order: Array[int] = []
	for index: int in timed_suite_paths.size():
		order.append(index)
	order.sort_custom(func(left: int, right: int) -> bool:
		if timed_suite_usec[left] != timed_suite_usec[right]:
			return timed_suite_usec[left] > timed_suite_usec[right]
		return timed_suite_paths[left] < timed_suite_paths[right])
	var chosen: PackedInt32Array = PackedInt32Array()
	for index: int in order.slice(0, maxi(0, count)):
		chosen.append(index)
	return chosen


## `TESTS_SLOWEST rank=<n> msec=<n> suite=<suite path>`, one line per suite of `slowest_suites`.
func slowest_lines(count: int = SLOWEST_COUNT) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var rank: int = 0
	for index: int in slowest_suites(count):
		rank += 1
		found.append("TESTS_SLOWEST rank=%d msec=%d suite=%s"
				% [rank, to_msec(timed_suite_usec[index]), timed_suite_paths[index]])
	return found


## `TESTS_LONG held_back=<n> included=<n>`: printed before `TESTS_DURATION` when a selected
## suite has tests of the long run.
func long_line() -> String:
	return "TESTS_LONG held_back=%d included=%d" % [long_held_back, long_included]


## Whole milliseconds of a duration in microseconds, rounded down.
static func to_msec(usec: int) -> int:
	return int(float(usec) / 1000.0)


## 0 only if nothing failed and at least one test ran.
func exit_code() -> int:
	return 0 if failed_count() == 0 and test_count() > 0 else 1
