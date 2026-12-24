class_name EngineErrorLog
extends Logger
## Collects the errors that the engine logs while it is registered with `OS.add_logger`. The
## scripted race runs use it for "the engine logs no error" of a clean finish
## (docs/plans/PHASE_01.md section 4.1). Warnings are counted and are no errors. The engine may
## call a logger from any thread, hence the mutex.

var _mutex: Mutex = Mutex.new()
var _errors: PackedStringArray = PackedStringArray()
var _warning_count: int = 0


func _log_error(function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	var text: String = rationale if rationale != "" else code
	_mutex.lock()
	if error_type == ERROR_TYPE_WARNING:
		_warning_count += 1
	else:
		_errors.append("%s (%s:%d in %s)" % [text, file, line, function])
	_mutex.unlock()


## The errors logged since the last call; they are forgotten.
func drain_errors() -> PackedStringArray:
	_mutex.lock()
	var drained: PackedStringArray = _errors.duplicate()
	_errors.clear()
	_mutex.unlock()
	return drained


func warning_count() -> int:
	_mutex.lock()
	var count: int = _warning_count
	_mutex.unlock()
	return count
