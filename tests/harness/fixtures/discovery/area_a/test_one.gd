extends "res://tests/harness/suite.gd"
## Fixture tree of the discovery self-test: `<root>/<area>/test_*.gd` is a suite.


func test_is_found() -> void:
	check(true, "found one folder level below the root")
