extends RefCounted
## Base class of every test suite (docs/TESTING_GUIDE.md).
##
## A suite is a file `tests/<area>/test_<name>.gd` that starts with
##     extends "res://tests/harness/suite.gd"
## Every method whose name starts with `test_` is one test. It takes no argument, may use `await`,
## and reports through the check functions below, never through `assert()` or `push_error()`.
## Each test runs on a fresh instance of the suite: `set_up()`, the test, `tear_down()`.

const CaseRecord := preload("res://tests/harness/case_record.gd")
const EngineErrorCapture := preload("res://tests/harness/engine_error_capture.gd")

const DEFAULT_TIMEOUT_MSEC: int = 5000
const MAX_VALUE_TEXT: int = 160

var _record: CaseRecord = null
var _tree: SceneTree = null
var _capture: EngineErrorCapture = null


## Called by the runner before `set_up()`. Not for use in tests.
func bind_case(tree: SceneTree, record: CaseRecord, capture: EngineErrorCapture) -> void:
	_tree = tree
	_record = record
	_capture = capture


## Time limit of one test of this suite, including `set_up()` and `tear_down()`.
## Override it to change the limit.
func get_timeout_msec() -> int:
	return DEFAULT_TIMEOUT_MSEC


## Runs before each test. Override it; it may use `await`.
func set_up() -> void:
	pass


## Runs after each test, also after a failed one, but not when the test timed out.
## Override it; it may use `await`.
func tear_down() -> void:
	pass


## The scene tree of the test run, for tests that need nodes or frames.
func scene_tree() -> SceneTree:
	return _tree


## Waits `count` process frames. Headless runs make about 145 frames per second: step logic directly
## wherever that is possible, and wait on frames only for what needs the scene tree.
func wait_frames(count: int) -> void:
	for index: int in count:
		await _tree.process_frame


## Marks the test as not run (for example: it needs a window and the run is headless).
## It is then reported as skipped, never as passed. Return from the test after calling it.
func skip(reason: String) -> void:
	_record.mark_skipped(reason)


func fail(message: String) -> void:
	_record.add_check(false, message)


func check(condition: bool, message: String = "") -> bool:
	_record.add_check(condition, message if message != "" else "condition is false")
	return condition


## Same type and same value. `String` and `StringName` count as one type; `int` and `float` do not.
## The failure texts below are built only for a check that fails: a passing check costs no
## formatting of its values (a suite that makes many checks would spend seconds on it).
func check_eq(actual: Variant, expected: Variant, message: String = "") -> bool:
	var passed: bool = values_match(actual, expected)
	var text: String = ""
	if not passed:
		text = "expected %s but got %s" % [describe(expected), describe(actual)]
	_record.add_check(passed, _with_note(text, message) if not passed else "")
	return passed


func check_ne(actual: Variant, unexpected: Variant, message: String = "") -> bool:
	var passed: bool = not values_match(actual, unexpected)
	var text: String = ""
	if not passed:
		text = "expected a value other than %s" % describe(unexpected)
	_record.add_check(passed, _with_note(text, message) if not passed else "")
	return passed


func check_near(actual: float, expected: float, tolerance: float, message: String = "") -> bool:
	var passed: bool = absf(actual - expected) <= tolerance
	var text: String = ""
	if not passed:
		text = "expected %s within %s but got %s" % [expected, tolerance, actual]
	_record.add_check(passed, _with_note(text, message) if not passed else "")
	return passed


func check_null(value: Variant, message: String = "") -> bool:
	var passed: bool = value == null
	var text: String = "" if passed else "expected null but got %s" % describe(value)
	_record.add_check(passed, _with_note(text, message) if not passed else "")
	return passed


func check_not_null(value: Variant, message: String = "") -> bool:
	var passed: bool = value != null
	_record.add_check(passed, _with_note("expected a value but got null", message)
			if not passed else "")
	return passed


func check_contains(text: String, fragment: String, message: String = "") -> bool:
	var passed: bool = text.contains(fragment)
	var failure: String = ""
	if not passed:
		failure = "expected %s to contain %s" % [describe(text), describe(fragment)]
	_record.add_check(passed, _with_note(failure, message) if not passed else "")
	return passed


## Returns the engine errors logged since the test began (or since the last call) and forgets them.
## A test that provokes an engine error on purpose takes it here and checks it; an error that is
## not taken fails the test.
func take_engine_errors() -> PackedStringArray:
	return _capture.drain_errors()


static func values_match(actual: Variant, expected: Variant) -> bool:
	var actual_type: int = typeof(actual)
	var expected_type: int = typeof(expected)
	if actual_type == expected_type:
		return actual == expected
	if _is_text_type(actual_type) and _is_text_type(expected_type):
		return str(actual) == str(expected)
	return false


static func describe(value: Variant) -> String:
	var text: String = str(value)
	if text.length() > MAX_VALUE_TEXT:
		text = text.substr(0, MAX_VALUE_TEXT) + "..."
	return "<%s> (%s)" % [text, type_string(typeof(value))]


static func _is_text_type(type: int) -> bool:
	return type == TYPE_STRING or type == TYPE_STRING_NAME


func _with_note(text: String, note: String) -> String:
	return text if note == "" else "%s: %s" % [note, text]
