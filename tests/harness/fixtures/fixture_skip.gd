extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: one test that is skipped and one that passes.
## A skipped test is reported as not run: it is neither passed nor failed.


func test_is_skipped() -> void:
	skip("deliberate skip of fixture_skip.gd")


func test_passes_beside_the_skip() -> void:
	check(true, "a passing test in the same suite")
