extends RefCounted
## Result of one test, named `<suite path>::<test method>`.
## The check functions of the suite write into it while the test runs; the runner closes it.

enum Status { PASSED, FAILED, SKIPPED }

var suite_path: String = ""
var test_name: String = ""
## Number of checks made before the test was over.
var checks: int = 0
var failures: PackedStringArray = PackedStringArray()
var skipped: bool = false
var skip_reason: String = ""
var duration_usec: int = 0
## Set by the runner when the test is over.
var closed: bool = false
## Set by the runner when it stopped waiting for the test (time-out).
var abandoned: bool = false
## Checks that arrived after the test was over: a coroutine outlived its test (a missing `await`).
var late_checks: int = 0


func _init(p_suite_path: String = "", p_test_name: String = "") -> void:
	suite_path = p_suite_path
	test_name = p_test_name


func full_name() -> String:
	return suite_path + "::" + test_name


## Called by every check function of the suite.
func add_check(passed: bool, message: String) -> void:
	if closed:
		if not abandoned:
			late_checks += 1
		return
	checks += 1
	if not passed:
		failures.append(message)


## A failure found by the runner (time-out, engine error, no check). It is not a check.
func add_failure(message: String) -> void:
	failures.append(message)


func mark_skipped(reason: String) -> void:
	if closed:
		return
	skipped = true
	skip_reason = reason


func status() -> Status:
	if failures.size() > 0 or late_checks > 0:
		return Status.FAILED
	if skipped:
		return Status.SKIPPED
	return Status.PASSED
