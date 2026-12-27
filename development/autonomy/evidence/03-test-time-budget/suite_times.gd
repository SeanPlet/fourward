extends SceneTree
## Evidence tool of task 03-test-time-budget (not a suite). The tool of task 02-test-time-budget
## (development/autonomy/evidence/02-test-time-budget/test_times.gd) for the default run as
## tests/run_all.gd makes it since this task, with the data files and scenes held
## (tests/harness/data_hold.gd): every test with its duration, the slowest first
## (`TEST_TIME msec=<n> <suite>::<test>`), then every suite with its duration
## (`SUITE_TIME msec=<n> <suite>`, the time of its `TEST_SUITE_TIME` line), the 20 slowest suites,
## the `TESTS_HELD` line and the line `TEST_TIMES ...`, written to `--out=res://<file>`.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/suite_times.gd -- --out=res://development/autonomy/evidence/03-test-time-budget/test_times_after.txt

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")
const DataHold := preload("res://tests/harness/data_hold.gd")

const OUT_PREFIX: String = "--out="


func _initialize() -> void:
	_main()


func _main() -> void:
	var out_path: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with(OUT_PREFIX):
			out_path = argument.trim_prefix(OUT_PREFIX)
	if not out_path.begins_with("res://") or out_path.contains(".."):
		print("TEST_TIMES_FAILED --out=res://<file> is required")
		quit(2)
		return
	await process_frame
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	runner.hold_paths = DataHold.find_files()
	var report: Report = await runner.run(Runner.discover())
	var order: Array[int] = []
	for index: int in report.records.size():
		order.append(index)
	order.sort_custom(func(left: int, right: int) -> bool:
		var a: CaseRecord = report.records[left]
		var b: CaseRecord = report.records[right]
		if a.duration_usec != b.duration_usec:
			return a.duration_usec > b.duration_usec
		return a.full_name() < b.full_name())
	var lines: PackedStringArray = PackedStringArray()
	var total_usec: int = 0
	for index: int in order:
		var record: CaseRecord = report.records[index]
		total_usec += record.duration_usec
		lines.append("TEST_TIME msec=%d %s" % [Report.to_msec(record.duration_usec),
				record.full_name()])
	var suite_total_usec: int = 0
	for index: int in report.timed_suite_paths.size():
		suite_total_usec += report.timed_suite_usec[index]
		lines.append("SUITE_TIME msec=%d %s" % [Report.to_msec(report.timed_suite_usec[index]),
				report.timed_suite_paths[index]])
	for line: String in report.slowest_lines(20):
		lines.append(line)
	for line: String in runner.lines:
		if line.begins_with("TESTS_HELD") or line.begins_with("TEST_FAIL"):
			lines.append(line)
	lines.append("TEST_TIMES tests=%d sum_of_tests_msec=%d sum_of_suites_msec=%d run_msec=%d %s" % [
			report.records.size(), Report.to_msec(total_usec), Report.to_msec(suite_total_usec),
			Report.to_msec(report.run_usec), report.summary_line()])
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("TEST_TIMES_FAILED cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	for line: String in lines.slice(lines.size() - 24):
		print(line)
	quit(report.exit_code())
