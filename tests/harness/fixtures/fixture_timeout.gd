extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: a test that is still waiting when its time limit ends.
## The runner stops waiting for it; the timer it waits on never fires during a test run.

const LIMIT_MSEC: int = 40
const NEVER_SEC: float = 3600.0


func get_timeout_msec() -> int:
	return LIMIT_MSEC


func test_waits_far_longer_than_its_limit() -> void:
	check(true, "a check before the wait")
	await scene_tree().create_timer(NEVER_SEC).timeout
	check(true, "never reached during a test run")
