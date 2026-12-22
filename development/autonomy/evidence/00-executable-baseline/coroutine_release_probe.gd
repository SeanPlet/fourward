extends SceneTree
## Evidence script of task 00-executable-baseline: what happens to a coroutine that is waiting on
## a signal when the last reference to its RefCounted object is dropped. The test runner relies on
## the answer: it keeps the suite object of a finished test alive until the suite is over, so that
## a check made by a forgotten coroutine is still seen (docs/TECHNICAL_PLAN.md A-039).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/coroutine_release_probe.gd

const FRAMES_TO_WAIT: int = 5
const TIMER_SEC: float = 0.02


## Counts what the engine logs while the probe runs.
class ErrorCounter:
	extends Logger

	var errors: int = 0

	func _log_error(_function: String, _file: String, _line: int, _code: String,
			_rationale: String, _editor_notify: bool, _error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		errors += 1


## An object with two coroutines. It writes what happens to it into a shared list.
class Waiter:
	extends RefCounted

	var _label: String = ""
	var _events: PackedStringArray = PackedStringArray()
	var _sink: Array[PackedStringArray] = []

	func _init(label: String, sink: Array[PackedStringArray]) -> void:
		_label = label
		_sink = sink

	func wait_for_frame(tree: SceneTree) -> void:
		_note("started")
		await tree.process_frame
		_note("resumed")

	func wait_for_timer(tree: SceneTree, seconds: float) -> void:
		_note("started")
		await tree.create_timer(seconds).timeout
		_note("resumed")

	func _notification(what: int) -> void:
		# No method of the object can be called while it is being deleted (the first version of
		# this probe called `_note` here and the engine logged a script error), so the entry is
		# written through the member variables directly.
		if what == NOTIFICATION_PREDELETE:
			_sink[0].append("%s:freed" % _label)

	func _note(event: String) -> void:
		_sink[0].append("%s:%s" % [_label, event])


func _initialize() -> void:
	_main()


func _main() -> void:
	var counter: ErrorCounter = ErrorCounter.new()
	OS.add_logger(counter)
	var sink: Array[PackedStringArray] = [PackedStringArray()]
	var engine: Dictionary = Engine.get_version_info()
	print("COROUTINE_PROBE engine=%s display=%s" % [engine["string"], DisplayServer.get_name()])

	# A: the reference is kept while the coroutine waits for the next frame.
	var kept: Waiter = Waiter.new("A_kept_frame", sink)
	kept.wait_for_frame(self)
	# B: the last reference is dropped while the coroutine waits for the next frame.
	var dropped_frame: Waiter = Waiter.new("B_dropped_frame", sink)
	dropped_frame.wait_for_frame(self)
	var references_b: int = dropped_frame.get_reference_count()
	dropped_frame = null
	# C: the last reference is dropped while the coroutine waits for a timer.
	var dropped_timer: Waiter = Waiter.new("C_dropped_timer", sink)
	dropped_timer.wait_for_timer(self, TIMER_SEC)
	var references_c: int = dropped_timer.get_reference_count()
	dropped_timer = null
	# D: the reference is kept while the coroutine waits for the same kind of timer.
	var kept_timer: Waiter = Waiter.new("D_kept_timer", sink)
	kept_timer.wait_for_timer(self, TIMER_SEC)

	print("COROUTINE_PROBE references_while_waiting B=%d C=%d" % [references_b, references_c])
	print("COROUTINE_PROBE at_once events=%s errors=%d" % [str(sink[0]), counter.errors])
	for index: int in FRAMES_TO_WAIT:
		await process_frame
	var timer_started_msec: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - timer_started_msec < 200:
		await process_frame
	print("COROUTINE_PROBE later events=%s errors=%d" % [str(sink[0]), counter.errors])

	var events: PackedStringArray = sink[0]
	print("COROUTINE_PROBE A_kept_frame resumed=%s" % events.has("A_kept_frame:resumed"))
	print("COROUTINE_PROBE B_dropped_frame freed=%s resumed=%s"
			% [events.has("B_dropped_frame:freed"), events.has("B_dropped_frame:resumed")])
	print("COROUTINE_PROBE C_dropped_timer freed=%s resumed=%s"
			% [events.has("C_dropped_timer:freed"), events.has("C_dropped_timer:resumed")])
	print("COROUTINE_PROBE D_kept_timer resumed=%s" % events.has("D_kept_timer:resumed"))
	OS.remove_logger(counter)
	print("COROUTINE_PROBE_DONE engine_errors_logged=%d" % counter.errors)
	kept = null
	kept_timer = null
	quit(0)
