extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: a coroutine that is called without `await`, so that its check
## arrives one frame after the test is over. The runner reports such a check as a failure.


func test_forgets_to_await() -> void:
	check(true, "a check inside the test")
	_check_one_frame_later()


func _check_one_frame_later() -> void:
	await scene_tree().process_frame
	check(true, "this check arrives after the test is over")
