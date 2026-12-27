extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite, not part of any test run). Runs the
## suites of the default run quietly, as tests/run_all.gd does, and counts the process frames
## (main-loop iterations) that each suite waits. A headless run sleeps about 6.9 ms in each
## iteration (docs/TECHNICAL_PLAN.md A-010), so frames are time that no test spends on its work.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/frame_probe.gd -- [--filter=<text>]
## Prints `FRAME_SUITE frames=<n> msec=<n> <suite path>` for every suite with at least one frame,
## the slowest by frames first, and `FRAME_PROBE frames=<n> run_msec=<n> <summary>`.

const Runner := preload("res://tests/harness/runner.gd")
const Report := preload("res://tests/harness/report.gd")

var _runner: Runner = null
var _frames: int = 0
## Frames by the index of the suite that was running (two report lines per finished suite).
var _by_suite: Dictionary[int, int] = {}


func _initialize() -> void:
	_main()


func _count() -> void:
	_frames += 1
	var index: int = _runner.lines.size() >> 1
	_by_suite[index] = _by_suite.get(index, 0) + 1


func _main() -> void:
	var filter: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--filter="):
			filter = argument.trim_prefix("--filter=")
	print("FRAME_PROBE_START low_processor_usage_mode=%s sleep_usec=%d" % [
			OS.low_processor_usage_mode, OS.low_processor_usage_mode_sleep_usec])
	await process_frame
	_runner = Runner.new(self)
	_runner.quiet = true
	_runner.filter = filter
	process_frame.connect(_count)
	var report: Report = await _runner.run(Runner.discover())
	process_frame.disconnect(_count)
	var order: Array[int] = []
	for index: int in report.timed_suite_paths.size():
		order.append(index)
	order.sort_custom(func(left: int, right: int) -> bool:
		return int(_by_suite.get(left, 0)) > int(_by_suite.get(right, 0)))
	for index: int in order:
		var frames: int = _by_suite.get(index, 0)
		if frames > 0:
			print("FRAME_SUITE frames=%d msec=%d %s" % [frames,
					Report.to_msec(report.timed_suite_usec[index]), report.timed_suite_paths[index]])
	for line: String in _runner.lines:
		if line.begins_with("TEST_FAIL"):
			print(line)
	print("FRAME_PROBE frames=%d run_msec=%d %s" % [_frames, Report.to_msec(report.run_usec),
			report.summary_line()])
	quit(report.exit_code())
