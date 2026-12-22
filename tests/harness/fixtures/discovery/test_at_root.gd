extends "res://tests/harness/suite.gd"
## Fixture tree of the discovery self-test: directly in the root, not in an area folder,
## so discovery must leave it out.


func test_is_not_found() -> void:
	check(true, "never discovered")
