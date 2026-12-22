extends "res://tests/harness/suite.gd"
## Fixture tree of the discovery self-test: two folder levels below the root,
## so discovery must leave it out.


func test_is_not_found() -> void:
	check(true, "never discovered")
