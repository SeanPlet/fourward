extends "res://tests/harness/suite.gd"
## Fixture tree of the discovery self-test: the folder holds a `.gdignore` file,
## so discovery must leave it out.


func test_is_not_found() -> void:
	check(true, "never discovered")
