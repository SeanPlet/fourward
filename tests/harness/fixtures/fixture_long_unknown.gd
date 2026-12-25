extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: `LONG_TESTS` names a test that the suite does not have,
## so the suite fails to load instead of running that test in the default run unnoticed.

const LONG_TESTS: PackedStringArray = ["test_that_does_not_exist"]


func test_runs_in_every_run() -> void:
	check(true, "a test of the default run")
