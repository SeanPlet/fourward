extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: awaitable tests, and awaitable set-up and tear-down.

## Counts the completed tear-downs of all instances; the self-test resets and reads it.
static var tear_downs_completed: int = 0

var _frames_seen: int = 0
var _set_up_done: bool = false


func set_up() -> void:
	await scene_tree().process_frame
	_set_up_done = true


func tear_down() -> void:
	await scene_tree().process_frame
	tear_downs_completed += 1


func test_checks_after_three_frames() -> void:
	scene_tree().process_frame.connect(_count_frame)
	await wait_frames(3)
	scene_tree().process_frame.disconnect(_count_frame)
	check_eq(_frames_seen, 3, "frames seen while the test waited")


func test_runs_after_the_awaited_set_up() -> void:
	check(_set_up_done, "set_up() was awaited before the test began")
	await scene_tree().process_frame
	check(true, "a check after an await still belongs to the test")


func _count_frame() -> void:
	_frames_seen += 1
