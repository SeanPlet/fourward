extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: a test without `await` that blocks for longer than its limit.
## The runner cannot interrupt it; it reports the overrun when the test returns.

const LIMIT_MSEC: int = 1
const BLOCK_USEC: int = 3000


func get_timeout_msec() -> int:
	return LIMIT_MSEC


func test_blocks_longer_than_its_limit() -> void:
	var started_usec: int = Time.get_ticks_usec()
	while Time.get_ticks_usec() - started_usec < BLOCK_USEC:
		pass
	check(true, "the check itself passes")
