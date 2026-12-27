extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Runs the default run quietly, as
## tests/run_all.gd does (since session 4 with the held data files of tests/harness/data_hold.gd,
## as run_all.gd holds them in a run without a filter), and prints only the failures, the
## slowest suites (`--top=<n>`, default 15) and the duration and summary lines: a short
## measurement between changes. The supervisor's check stays tools/dev/run_tests; the runs that
## the task reports are runs of it.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/quick_run.gd -- --top=40

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const DataHold := preload("res://tests/harness/data_hold.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	var top: int = 15
	var roots: PackedStringArray = DataHold.ROOTS
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--top="):
			top = int(argument.trim_prefix("--top="))
		elif argument.begins_with("--roots="):
			# An experiment: hold only the files below these folders (comma-separated).
			roots = PackedStringArray(argument.trim_prefix("--roots=").split(",", false))
	await process_frame
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	runner.hold_paths = DataHold.find_files(roots)
	var report: Report = await runner.run(Runner.discover())
	for line: String in runner.lines:
		if line.begins_with("TEST_FAIL") or line.begins_with("TESTS_HELD"):
			print(line)
	for line: String in report.slowest_lines(top):
		print(line)
	print("QUICK_RUN run_msec=%d held_back=%d %s" % [Report.to_msec(report.run_usec),
			report.long_held_back, report.summary_line()])
	quit(report.exit_code())
