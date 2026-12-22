extends RefCounted
## Fixture of the harness self-tests: a script with a `test_` method that does not extend
## `res://tests/harness/suite.gd`. The runner must report it as a suite that failed to load.


func test_would_pass_if_it_ran() -> void:
	pass
