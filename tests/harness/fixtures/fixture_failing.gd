extends "res://tests/harness/suite.gd"
## Deliberately failing fixture. It runs in a printed run only with `-- --self-test-fail` and proves
## that a failure gives a `TEST_FAIL` line with suite and test name and a non-zero exit code.
## The second test prints one engine `ERROR:` line on purpose (never a script error marker).


func test_fails_a_check_on_purpose() -> void:
	check_eq(2 + 2, 5, "deliberate failure")


func test_fails_two_checks_on_purpose() -> void:
	check(false, "first deliberate failure")
	check_eq("lane", "rail", "second deliberate failure")


func test_logs_an_engine_error_on_purpose() -> void:
	check(true, "the check passes; the logged engine error must still fail the test")
	push_error("deliberate engine error of fixture_failing.gd")


func test_passes_beside_the_failures() -> void:
	check(true, "a passing test in a failing suite")
