extends SceneTree
## Measuring tool of task 03-traversal-validation (evidence only, not a test): runs the given
## suites with the real runner, quietly, and prints the time of each test, slowest first.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- res://tests/race/test_race_simulation.gd [...]
## Exits with the exit code of the run.

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var paths: PackedStringArray = PackedStringArray()
	for argument: String in OS.get_cmdline_user_args():
		paths.append(argument)
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	var report: Report = await runner.run(paths)
	var records: Array[CaseRecord] = report.records.duplicate()
	records.sort_custom(func(first: CaseRecord, second: CaseRecord) -> bool:
			return first.duration_usec > second.duration_usec)
	for record: CaseRecord in records:
		print("CASE_TIME msec=%d failures=%d %s" % [record.duration_usec / 1000,
				record.failures.size(), record.full_name()])
	for line: String in runner.lines:
		if line.begins_with("TEST_SUITE_TIME") or line.begins_with("TEST_FAIL"):
			print(line)
	print("CASE_TIMES_SUMMARY run_msec=%d failed=%d" % [report.run_usec / 1000,
			report.failed_count()])
	quit(report.exit_code())
