extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: a test that returns without making any check.
## Such a test proves nothing, so the runner reports it as failed.


func test_makes_no_check() -> void:
	pass
