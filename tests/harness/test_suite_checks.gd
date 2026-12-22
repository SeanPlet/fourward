extends "res://tests/harness/suite.gd"
## Self-tests of the check functions of `suite.gd`. Each test lets a second suite object write into
## a scratch record, so a deliberately failing check never fails this run.

const SuiteScript := preload("res://tests/harness/suite.gd")

var _scratch_record: CaseRecord = null
var _scratch: SuiteScript = null


func set_up() -> void:
	_scratch_record = CaseRecord.new("scratch", "scratch")
	_scratch = SuiteScript.new()
	_scratch.bind_case(scene_tree(), _scratch_record, EngineErrorCapture.new())


func test_check_counts_and_returns_its_condition() -> void:
	check(_scratch.check(true), "a true condition returns true")
	check(not _scratch.check(false, "boom"), "a false condition returns false")
	check_eq(_scratch_record.checks, 2)
	check_eq(_scratch_record.failures.size(), 1)
	check_eq(_scratch_record.failures[0], "boom")
	check_eq(_scratch_record.status(), CaseRecord.Status.FAILED)


func test_fail_records_one_failure() -> void:
	_scratch.fail("deliberate")
	check_eq(_scratch_record.failures.size(), 1)
	check_eq(_scratch_record.failures[0], "deliberate")


func test_check_eq_is_strict_about_types() -> void:
	check(_scratch.check_eq(3, 3), "equal ints")
	check(not _scratch.check_eq(3, 3.0), "an int is not a float")
	check(_scratch.check_eq("lane", &"lane"), "String and StringName count as one type")
	check(_scratch.check_eq([1, 2], [1, 2]), "arrays compare by content")
	check(not _scratch.check_eq("a", "b"), "different texts")
	check_eq(_scratch_record.failures.size(), 2)
	check_eq(_scratch_record.failures[0], "expected <3.0> (float) but got <3> (int)")


func test_check_ne_near_null_and_contains() -> void:
	check(_scratch.check_ne(1, 2), "different values")
	check(not _scratch.check_ne(2, 2), "same values")
	check(_scratch.check_near(1.0, 1.05, 0.1), "inside the tolerance")
	check(not _scratch.check_near(1.0, 1.5, 0.1), "outside the tolerance")
	check(_scratch.check_null(null), "null is null")
	check(not _scratch.check_null(0), "0 is not null")
	check(_scratch.check_not_null(0), "0 is a value")
	check(not _scratch.check_not_null(null), "null is not a value")
	check(_scratch.check_contains("abcdef", "cde"), "fragment present")
	check(not _scratch.check_contains("abcdef", "xyz"), "fragment absent")
	check_eq(_scratch_record.checks, 10)
	check_eq(_scratch_record.failures.size(), 5)


func test_a_note_is_put_in_front_of_the_failure_text() -> void:
	_scratch.check_eq(1, 2, "lane index")
	check_eq(_scratch_record.failures[0], "lane index: expected <2> (int) but got <1> (int)")


func test_skip_marks_the_record_as_not_run() -> void:
	_scratch.skip("needs a window")
	check(_scratch_record.skipped, "skipped flag")
	check_eq(_scratch_record.skip_reason, "needs a window")
	check_eq(_scratch_record.status(), CaseRecord.Status.SKIPPED)


func test_a_check_after_the_test_is_over_counts_as_late() -> void:
	_scratch.check(true)
	_scratch_record.closed = true
	_scratch.check(true)
	_scratch.fail("too late")
	check_eq(_scratch_record.checks, 1)
	check_eq(_scratch_record.late_checks, 2)
	check_eq(_scratch_record.status(), CaseRecord.Status.FAILED)


func test_long_values_are_shortened_in_messages() -> void:
	var text: String = SuiteScript.describe("x".repeat(500))
	check(text.length() < 200, "the description is shortened")
	check_contains(text, "...> (String)")
