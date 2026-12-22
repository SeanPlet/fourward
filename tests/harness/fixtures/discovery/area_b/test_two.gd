extends "res://tests/harness/suite.gd"
## Fixture tree of the discovery self-test: a suite in a second area folder.


func test_is_found_too() -> void:
	check(true, "found in the second area")
