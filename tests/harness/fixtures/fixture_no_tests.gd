extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: a suite without any `test_` method.
## The runner must report it as a suite that failed to load, not pass it silently.


func helper_that_is_not_a_test() -> void:
	pass
