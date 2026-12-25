extends SceneTree
## Evidence tool of task 02-test-time-budget (not a suite, not part of any test run). Runs every
## suite of the default run quietly, in the order of the default run, and lists every test with
## its duration, the slowest first: one line `TEST_TIME msec=<n> <suite path>::<test method>`,
## printed and written to the file of `--out=res://<file>`. Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --out=res://development/autonomy/evidence/02-test-time-budget/<file>.txt
## With `--long` (session 3) it times the long run instead (the tests named in `LONG_TESTS` too).
## Exit code: that of the run (0 only if nothing failed), 2 for a missing or wrong `--out`.

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")
const CaseRecord := preload("res://tests/harness/case_record.gd")

const OUT_PREFIX: String = "--out="
const LONG_ARGUMENT: String = "--long"


func _initialize() -> void:
	_main()


func _main() -> void:
	var out_path: String = ""
	var long_run: bool = false
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with(OUT_PREFIX):
			out_path = argument.trim_prefix(OUT_PREFIX)
		elif argument == LONG_ARGUMENT:
			long_run = true
	if not out_path.begins_with("res://") or out_path.contains(".."):
		print("TEST_TIMES_FAILED --out=res://<file> is required")
		quit(2)
		return
	await process_frame
	var runner: Runner = Runner.new(self)
	runner.quiet = true
	runner.long_run = long_run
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
	for line: String in report.slowest_lines(20):
		lines.append(line)
	lines.append("TEST_TIMES tests=%d sum_of_tests_msec=%d run_msec=%d %s" % [
			report.records.size(), Report.to_msec(total_usec), Report.to_msec(report.run_usec),
			report.summary_line()])
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("TEST_TIMES_FAILED cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	for line: String in lines.slice(0, 60):
		print(line)
	print(lines[lines.size() - 1])
	quit(report.exit_code())
