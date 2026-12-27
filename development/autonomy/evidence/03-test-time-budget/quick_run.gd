extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Runs the default run quietly, as
## tests/run_all.gd does, and prints only the failures, the fifteen slowest suites and the duration
## and summary lines: a short measurement between changes. The supervisor's check stays
## tools/dev/run_tests; the runs that the task reports are runs of it.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/quick_run.gd

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	var report: Report = await runner.run(Runner.discover())
	for line: String in runner.lines:
		if line.begins_with("TEST_FAIL"):
			print(line)
	for line: String in report.slowest_lines(15):
		print(line)
	print("QUICK_RUN run_msec=%d held_back=%d %s" % [Report.to_msec(report.run_usec),
			report.long_held_back, report.summary_line()])
	quit(report.exit_code())
