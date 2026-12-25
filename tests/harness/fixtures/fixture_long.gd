extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: one test of the default run and one of the long run.
## The runner holds the second one back unless it runs with `long_run` (`-- --long`).

const LONG_TESTS: PackedStringArray = ["test_runs_only_in_the_long_run"]


func test_runs_in_every_run() -> void:
	check(true, "a test of the default run")


func test_runs_only_in_the_long_run() -> void:
	check(true, "a test of the long run")
