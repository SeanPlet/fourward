extends SceneTree
## Test entry point (docs/TESTING_GUIDE.md).
##   tools/dev/run_tests                        every suite tests/<area>/test_*.gd
##   tools/dev/run_tests -- --filter=<text>     only tests whose name contains <text>; the name
##                                              of a test is `<suite path>::<test method>`
##   tools/dev/run_tests -- --self-test-fail    also the deliberately failing fixture
##                                              (proves the non-zero exit code)
##   tools/dev/run_tests -- --self-test-errors  also the fixtures with a script error and with a
##                                              parse error (their error lines are intended)
##   tools/dev/run_tests -- --long              the long run: also the tests that a suite names
##                                              in its constant `LONG_TESTS` (whole-race checks
##                                              moved out of the default run; TESTING_GUIDE 5)
## Each suite prints `TEST_SUITE` and then `TEST_SUITE_TIME <suite path> msec=<n>`; after the
## suites come the ten slowest (`TESTS_SLOWEST rank=<n> msec=<n> suite=<path>`) and, if a
## selected suite has tests of the long run, `TESTS_LONG held_back=<n> included=<n>`.
## The last line is `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>`. The exit code is 0 only if
## nothing failed and at least one test ran.

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")
const DataHold := preload("res://tests/harness/data_hold.gd")

const ARG_FILTER: String = "filter"
const ARG_SELF_TEST_FAIL: String = "self-test-fail"
const ARG_SELF_TEST_ERRORS: String = "self-test-errors"
const ARG_LONG: String = "long"
const FAILING_FIXTURES: PackedStringArray = ["res://tests/harness/fixtures/fixture_failing.gd"]
const ERROR_FIXTURES: PackedStringArray = [
	"res://tests/harness/fixtures/fixture_script_error.gd",
	"res://tests/harness/fixtures/broken/fixture_parse_error.gd",
]


func _initialize() -> void:
	_main()


func _main() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var usage_errors: PackedStringArray = arguments.problems()
	var known: PackedStringArray = [ARG_FILTER, ARG_SELF_TEST_FAIL, ARG_SELF_TEST_ERRORS, ARG_LONG]
	for unknown: String in arguments.unknown_names(known):
		usage_errors.append("unknown argument: --%s" % unknown)
	for stray: String in arguments.positional():
		usage_errors.append("unexpected argument: %s" % stray)
	if arguments.has(ARG_FILTER) and arguments.get_text(ARG_FILTER) == "":
		usage_errors.append("--filter needs a text: --filter=<text>")
	if usage_errors.size() > 0:
		for usage_error: String in usage_errors:
			print("TEST_FAIL <run>::<arguments> -- %s" % usage_error)
		print("TESTS_SUMMARY suites=0 tests=0 failed=%d" % usage_errors.size())
		quit(1)
		return

	# The run starts with the first process frame, so that the root window is inside the tree:
	# a node that a test adds to the root must be ready when `add_child` returns.
	await process_frame
	var suite_paths: PackedStringArray = Runner.discover()
	if arguments.has(ARG_SELF_TEST_FAIL):
		suite_paths.append_array(FAILING_FIXTURES)
	if arguments.has(ARG_SELF_TEST_ERRORS):
		suite_paths.append_array(ERROR_FIXTURES)
	var runner: Runner = Runner.new(self)
	runner.filter = arguments.get_text(ARG_FILTER)
	runner.long_run = arguments.has(ARG_LONG)
	# A run of every suite holds the data files and scenes from its start to its end, so that a
	# `load` of one does not parse it again (task 03-test-time-budget; TESTING_GUIDE section 5).
	if not arguments.has(ARG_FILTER):
		runner.hold_paths = DataHold.find_files()
	var report: Report = await runner.run(suite_paths)
	quit(report.exit_code())
