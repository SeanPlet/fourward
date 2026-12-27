extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Runs the tests that a filter selects
## (as `tools/dev/run_tests -- --filter=<text>` does, quietly) and prints the time of each test,
## the slowest first, then the summary: a measurement of one suite between changes.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/filter_times.gd -- --filter=<text> [--long]

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--filter="):
			runner.filter = argument.trim_prefix("--filter=")
		elif argument == "--long":
			runner.long_run = true
	var report: Report = await runner.run(Runner.discover())
	var records: Array[CaseRecord] = report.records.duplicate()
	records.sort_custom(func(left: CaseRecord, right: CaseRecord) -> bool:
		return left.duration_usec > right.duration_usec)
	for line: String in runner.lines:
		if line.begins_with("TEST_FAIL"):
			print(line)
	for record: CaseRecord in records:
		print("FILTER_TIME usec=%d %s" % [record.duration_usec, record.full_name()])
	print("FILTER_TIMES run_msec=%d %s" % [Report.to_msec(report.run_usec), report.summary_line()])
	quit(report.exit_code())
