extends SceneTree
## Evidence script of task 00-executable-baseline: what a failed `assert()` does in this engine
## build, as the reason for the rule "no assert() to report a test failure"
## (docs/TESTING_GUIDE.md). The script error block in its output is intended.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/assert_probe.gd

const REACHED_THE_END: int = 7


## Collects what the engine logs while the probe runs.
class Collector:
	extends Logger

	var entries: PackedStringArray = PackedStringArray()

	func _log_error(function: String, _file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		entries.append("type=%d function=%s line=%d code=<%s> rationale=<%s>"
				% [error_type, function, line, code, rationale])


func _initialize() -> void:
	var collector: Collector = Collector.new()
	var engine: Dictionary = Engine.get_version_info()
	print("ASSERT_PROBE engine=%s debug_build=%s" % [engine["string"], OS.is_debug_build()])
	OS.add_logger(collector)
	print("ASSERT_PROBE_BEGIN (the error text up to ASSERT_PROBE_END is intended)")
	var returned: int = _function_with_a_failing_assert()
	print("ASSERT_PROBE_END")
	OS.remove_logger(collector)
	print("ASSERT_PROBE the caller went on; returned=%d (%d would mean that the function ran on"
			% [returned, REACHED_THE_END] + " after its assert)")
	for entry: String in collector.entries:
		print("  LOG_ERROR %s" % entry)
	print("ASSERT_PROBE_DONE logged=%d" % collector.entries.size())
	quit(0)


func _function_with_a_failing_assert() -> int:
	assert(1 + 1 == 3, "deliberate assert of the probe")
	return REACHED_THE_END
