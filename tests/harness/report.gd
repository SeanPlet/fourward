extends RefCounted
## Results of one test run and the numbers of its summary line.

const CaseRecord := preload("res://tests/harness/case_record.gd")

var records: Array[CaseRecord] = []
## Suites that ran at least one test or failed to load.
var suite_paths: PackedStringArray = PackedStringArray()
## Suites that could not be loaded: path and reason at the same index.
var load_failure_paths: PackedStringArray = PackedStringArray()
var load_failure_reasons: PackedStringArray = PackedStringArray()
## Problems of the run itself (an engine error outside a test, no test selected).
var run_problems: PackedStringArray = PackedStringArray()
var engine_warnings: int = 0
var run_usec: int = 0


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


## 0 only if nothing failed and at least one test ran.
func exit_code() -> int:
	return 0 if failed_count() == 0 and test_count() > 0 else 1
