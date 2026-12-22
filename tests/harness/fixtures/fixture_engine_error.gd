extends "res://tests/harness/suite.gd"
## Fixture of the harness self-tests: an engine error that is logged while a test runs.
## The entries are written straight into the capture of the run, so the engine prints nothing.

const ERROR_TEXT: String = "synthetic engine error of fixture_engine_error.gd"


func test_leaves_a_logged_error_behind() -> void:
	check(true, "the check passes; the logged error must still fail the test")
	_log_synthetic_error()


func test_takes_the_error_it_provoked() -> void:
	_log_synthetic_error()
	var errors: PackedStringArray = take_engine_errors()
	check_eq(errors.size(), 1, "errors taken")
	if errors.size() == 1:
		check_contains(errors[0], ERROR_TEXT)


func test_a_warning_fails_nothing() -> void:
	_capture.record(Logger.ERROR_TYPE_WARNING, "fixture_function", "fixture_file.gd", 7,
			"synthetic warning", "")
	check(true, "a warning is only counted")


func _log_synthetic_error() -> void:
	_capture.record(Logger.ERROR_TYPE_ERROR, "fixture_function", "fixture_file.gd", 12,
			ERROR_TEXT, "")
