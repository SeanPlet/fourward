extends "res://tests/harness/suite.gd"
## Fixture with a run-time script error. It runs only with `-- --self-test-errors`, because the
## engine prints a script error marker for it, which the supervisor's test check must never see
## in the default run. It proves that a script error fails the test it happens in.


func test_runs_into_a_script_error() -> void:
	check(true, "a check before the error")
	var nothing: Object = null
	# Deliberate: calling a method on null is a run-time script error.
	nothing.call(&"anything")
	check(true, "never reached: the engine leaves the function at the error")
