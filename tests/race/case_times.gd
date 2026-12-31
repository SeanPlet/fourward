extends SceneTree
## Headless time of each test of one suite (task 03-segment-templates; docs/TESTING_GUIDE.md
## section 5: the default run must stay under 60 s, and a suite prints only its total):
##   tools/dev/godot --headless -s res://tests/race/case_times.gd --
##       --suite=res://tests/race/test_race_progress.gd
## Prints `CASE_TIME msec=<n> checks=<n> failed=<n> test=<name>` for every test, in the order of
## the suite, and then `CASE_TIMES suite=<path> tests=<n> failed=<n> msec=<sum>`. Each test runs as
## the runner runs it (a fresh suite object, `set_up`, the test, `tear_down`), but without the time
## limit, without the long-run rule (the tests of `LONG_TESTS` are measured too) and without the
## held data files of a whole run: a `load` in a test parses its file. The numbers say where the
## time of a suite goes and nothing else; the verdict on a test is that of tools/dev/run_tests.
## The first test of a suite pays what the suite caches for the others.

const Suite := preload("res://tests/harness/suite.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")
const EngineErrorCapture := preload("res://tests/harness/engine_error_capture.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const ARG_SUITE: String = "suite"
const TEST_PREFIX: String = "test_"


func _initialize() -> void:
	_main()


func _main() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var path: String = arguments.get_text(ARG_SUITE)
	# The first process frame puts the root window into the tree, as in tests/run_all.gd.
	await process_frame
	var script: GDScript = (load(path) as GDScript) if ResourceLoader.exists(path) else null
	if script == null or not (script.new() is Suite):
		print("CASE_TIMES_FAIL --%s=<path> must name a suite: got '%s'" % [ARG_SUITE, path])
		quit(1)
		return
	var capture: EngineErrorCapture = EngineErrorCapture.new()
	OS.add_logger(capture)
	var seen: PackedStringArray = PackedStringArray()
	# The suite objects live to the end, as the runner keeps them to the end of their suite.
	var finished: Array[Suite] = []
	var total_usec: int = 0
	var failed: int = 0
	for info: Dictionary in script.get_script_method_list():
		var method_name: String = str(info["name"])
		if not method_name.begins_with(TEST_PREFIX) or seen.has(method_name):
			continue
		seen.append(method_name)
		var record: CaseRecord = CaseRecord.new(path, method_name)
		var instance: Suite = script.new() as Suite
		instance.bind_case(self, record, capture)
		var began: int = Time.get_ticks_usec()
		await instance.call(&"set_up")
		await instance.call(StringName(method_name))
		await instance.call(&"tear_down")
		var usec: int = Time.get_ticks_usec() - began
		for error: String in capture.drain_errors():
			record.add_failure("logged during the test: %s" % error)
		finished.append(instance)
		total_usec += usec
		failed += 1 if not record.failures.is_empty() else 0
		print("CASE_TIME msec=%d checks=%d failed=%d test=%s" % [usec / 1000, record.checks,
				record.failures.size(), method_name])
		for failure: String in record.failures:
			print("CASE_TIME_FAIL %s -- %s" % [method_name, failure])
	OS.remove_logger(capture)
	print("CASE_TIMES suite=%s tests=%d failed=%d msec=%d" % [path, seen.size(), failed,
			total_usec / 1000])
	quit(0)
