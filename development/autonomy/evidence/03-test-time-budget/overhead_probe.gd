extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Runs the default run quietly, as
## tests/run_all.gd does, and prints for each suite its time outside its tests (the load of the
## suite script and what it loads, the frames after its last test): the twenty-five largest, the
## sum over all suites, and the time of the run outside every suite.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/overhead_probe.gd

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	var report: Report = await runner.run(Runner.discover())
	var tests_usec: Dictionary[String, int] = {}
	for record: CaseRecord in report.records:
		tests_usec[record.suite_path] = tests_usec.get(record.suite_path, 0) + record.duration_usec
	var outside: Dictionary[String, int] = {}
	var suites_usec: int = 0
	var outside_sum: int = 0
	for index: int in report.timed_suite_paths.size():
		var path: String = report.timed_suite_paths[index]
		var spent: int = report.timed_suite_usec[index]
		suites_usec += spent
		outside[path] = spent - tests_usec.get(path, 0)
		outside_sum += outside[path]
	var order: Array = outside.keys()
	order.sort_custom(func(left: String, right: String) -> bool:
		return outside[left] > outside[right])
	for path: String in order.slice(0, 25):
		print("OUTSIDE_TESTS msec=%d tests_msec=%d %s" % [outside[path] / 1000,
				tests_usec.get(path, 0) / 1000, path])
	print("OVERHEAD_PROBE run_msec=%d suites_msec=%d outside_tests_msec=%d between_suites_msec=%d %s"
			% [Report.to_msec(report.run_usec), suites_usec / 1000, outside_sum / 1000,
			(report.run_usec - suites_usec) / 1000, report.summary_line()])
	# Only while race_kit.gd carries the counters of a measurement (removed after it).
	var race_kit: Object = RaceKit
	if race_kit.get("probe_count") != null:
		print("MAKE_RACE count=%s usec=%s by_caller=%s" % [race_kit.get("probe_count"),
				race_kit.get("probe_usec"), race_kit.get("probe_by_caller")])
	quit(report.exit_code())
