extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests (tests/harness/test_runner.gd): two tests that pass.
## Fixtures are not suites of the default run: their file names do not start with `test_`.


func test_passes() -> void:
	check(true, "a true condition")


func test_passes_too() -> void:
	check_eq(1 + 1, 2)
