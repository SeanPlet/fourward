extends SceneTree
## Evidence probe of task 00-executable-baseline (not game code).
## It records the engine behaviour that the test harness is built on:
##   (A) what a Logger registered with OS.add_logger receives for prints, warnings, errors, a run-time
##       script error and the load of a script with a parse error;
##   (B) how "await" treats a plain method and a coroutine that are both called through Object.call;
##   (C) a coroutine that is started without "await" and never finishes (the time-out case);
##   (D) how a failed script load can be recognised;
##   (E) the order of Script.get_script_method_list().
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/harness_behaviour_probe.gd
## The SCRIPT ERROR and ERROR lines between the STEP markers are intended. It reads nothing outside res://.

const EVIDENCE_DIR: String = "res://development/autonomy/evidence/00-executable-baseline/"
const BROKEN_FIXTURE: String = EVIDENCE_DIR + "parse_error_fixture.gd"


class CaptureLogger extends Logger:
	var _mutex: Mutex = Mutex.new()
	var errors: Array[Dictionary] = []
	var messages: Array[Dictionary] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		_mutex.lock()
		errors.append({"function": function, "file": file, "line": line, "code": code,
				"rationale": rationale, "type": error_type, "backtraces": script_backtraces.size()})
		_mutex.unlock()

	func _log_message(message: String, error: bool) -> void:
		_mutex.lock()
		messages.append({"message": message, "error": error})
		_mutex.unlock()

	func error_count() -> int:
		_mutex.lock()
		var count: int = errors.size()
		_mutex.unlock()
		return count

	func message_count() -> int:
		_mutex.lock()
		var count: int = messages.size()
		_mutex.unlock()
		return count


class Emitter extends RefCounted:
	signal fired


class Helper extends RefCounted:
	var tree: SceneTree = null
	var emitter: Emitter = Emitter.new()

	func test_zebra() -> void:
		pass

	func test_alpha() -> void:
		pass

	func sync_method() -> int:
		return 7

	func async_method() -> int:
		await tree.process_frame
		await tree.process_frame
		return 9

	func never_on_emitter() -> void:
		await emitter.fired

	func never_on_timer() -> void:
		await tree.create_timer(3600.0).timeout

	func test_middle() -> void:
		pass


var _logger: CaptureLogger = null


func _initialize() -> void:
	_run()


func _step(label: String, errors_before: int, messages_before: int) -> void:
	# Printed after the step, from the captured data. The logger is still registered, so these
	# prints are captured too; the counts were read before printing.
	var errors_after: int = _logger.error_count()
	var messages_after: int = _logger.message_count()
	print("STEP ", label, " new_errors=", errors_after - errors_before,
			" new_messages=", messages_after - messages_before)
	for index: int in range(errors_before, errors_after):
		var entry: Dictionary = _logger.errors[index]
		print("  LOG_ERROR type=", entry["type"], " function=", entry["function"], " file=", entry["file"],
				" line=", entry["line"], " code=<", entry["code"], "> rationale=<", entry["rationale"],
				"> backtraces=", entry["backtraces"])
	for index: int in range(messages_before, messages_after):
		var entry: Dictionary = _logger.messages[index]
		var text: String = String(entry["message"]).strip_edges()
		if text.length() > 110:
			text = text.substr(0, 110) + "..."
		print("  LOG_MESSAGE error=", entry["error"], " text=<", text, ">")


func _runtime_error() -> int:
	var nothing: Object = null
	nothing.call("anything")
	print("UNREACHABLE: the line after the run-time error ran")
	return 1


func _wrap(target: Object, method: StringName, box: Dictionary) -> void:
	box["result"] = await target.call(method)
	box["done"] = true


func _run() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("HARNESS_PROBE engine=", version["string"], " display=", DisplayServer.get_name())

	# (A) Logger.
	_logger = CaptureLogger.new()
	OS.add_logger(_logger)
	var e: int = _logger.error_count()
	var m: int = _logger.message_count()
	print("plain print")
	_step("A1_print", e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	printerr("plain printerr")
	_step("A2_printerr", e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	push_warning("probe warning")
	_step("A3_push_warning", e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	push_error("probe error")
	_step("A4_push_error", e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	var returned: Variant = _runtime_error()
	_step("A5_runtime_script_error returned=" + str(returned), e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	var broken_resource: Resource = ResourceLoader.load(BROKEN_FIXTURE, "", ResourceLoader.CACHE_MODE_IGNORE)
	var broken_script: GDScript = broken_resource as GDScript
	_step("A6_load_parse_error resource_null=" + str(broken_resource == null)
			+ " is_gdscript=" + str(broken_script != null)
			+ " can_instantiate=" + str(broken_script != null and broken_script.can_instantiate()), e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	var missing_path: String = EVIDENCE_DIR + "does_not_exist.gd"
	var missing_exists: bool = ResourceLoader.exists(missing_path)
	var missing_file: bool = FileAccess.file_exists(missing_path)
	_step("A7_missing_file_checks exists=" + str(missing_exists) + " file_exists=" + str(missing_file), e, m)

	e = _logger.error_count()
	m = _logger.message_count()
	var missing_resource: Resource = ResourceLoader.load(missing_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	_step("A8_load_missing_file resource_null=" + str(missing_resource == null), e, m)

	OS.remove_logger(_logger)
	var errors_at_removal: int = _logger.error_count()
	push_warning("after remove_logger")
	print("STEP A9_after_remove_logger captured_after_removal=", _logger.error_count() - errors_at_removal)

	# (B) await on Object.call.
	var helper: Helper = Helper.new()
	helper.tree = self
	var frame_start: int = Engine.get_process_frames()
	var sync_result: Variant = await helper.call("sync_method")
	var frame_after_sync: int = Engine.get_process_frames()
	var async_result: Variant = await helper.call("async_method")
	var frame_after_async: int = Engine.get_process_frames()
	print("STEP B_await sync_result=", sync_result, " frames_waited_sync=", frame_after_sync - frame_start,
			" async_result=", async_result, " frames_waited_async=", frame_after_async - frame_after_sync)

	# (C) coroutine started without await; polling with a deadline.
	var box_sync: Dictionary = {"done": false}
	_wrap(helper, &"sync_method", box_sync)
	print("STEP C1_wrapped_sync done_immediately=", box_sync["done"], " result=", box_sync.get("result"))

	var box_async: Dictionary = {"done": false}
	_wrap(helper, &"async_method", box_async)
	var done_immediately: bool = box_async["done"]
	var polls: int = 0
	while not box_async["done"] and polls < 100:
		await process_frame
		polls += 1
	print("STEP C2_wrapped_async done_immediately=", done_immediately, " done_after_polls=", polls,
			" result=", box_async.get("result"))

	var box_never: Dictionary = {"done": false}
	_wrap(helper, &"never_on_emitter", box_never)
	var deadline_msec: int = Time.get_ticks_msec() + 50
	polls = 0
	while not box_never["done"] and Time.get_ticks_msec() < deadline_msec:
		await process_frame
		polls += 1
	print("STEP C3_never_on_emitter done=", box_never["done"], " polls_in_50_msec=", polls,
			" helper_refcount_while_pending=", helper.get_reference_count())
	# Dropping the emitter frees the pending coroutine state and with it the reference to the helper.
	helper.emitter = null
	print("STEP C3_after_emitter_dropped helper_refcount=", helper.get_reference_count())

	var box_timer: Dictionary = {"done": false}
	_wrap(helper, &"never_on_timer", box_timer)
	await process_frame
	print("STEP C4_never_on_timer done=", box_timer["done"],
			" helper_refcount_while_pending=", helper.get_reference_count(),
			" (left pending on purpose: watch the output after HARNESS_PROBE_DONE)")

	# (D) see A6 to A8. (E) method list order.
	var helper_script: Script = helper.get_script()
	var names: PackedStringArray = PackedStringArray()
	for info: Dictionary in helper_script.get_script_method_list():
		names.append(String(info["name"]))
	print("STEP E_method_list_order=", names)

	print("HARNESS_PROBE_DONE")
	quit(0)
