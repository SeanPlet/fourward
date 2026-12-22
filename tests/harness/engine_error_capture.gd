extends Logger
## Collects what the engine logs while a test run is active (registered with `OS.add_logger`).
## An engine error, script error or shader error that is logged during a test fails that test;
## warnings are only counted. The engine may call a logger from any thread, hence the mutex.

var _mutex: Mutex = Mutex.new()
var _errors: PackedStringArray = PackedStringArray()
var _warning_count: int = 0


func _log_error(function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	record(error_type, function, file, line, code, rationale)


## Stores one entry. Public so that the self-tests of the harness can add an entry
## without making the engine print an error.
func record(error_type: int, function: String, file: String, line: int, code: String,
		rationale: String) -> void:
	var text: String = rationale if rationale != "" else code
	_mutex.lock()
	if error_type == ERROR_TYPE_WARNING:
		_warning_count += 1
	else:
		_errors.append("%s: %s (%s:%d in %s)"
				% [_type_label(error_type), text, file, line, function])
	_mutex.unlock()


## Returns the errors collected since the last call and forgets them.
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


func _type_label(error_type: int) -> String:
	match error_type:
		ERROR_TYPE_SCRIPT:
			return "script error"
		ERROR_TYPE_SHADER:
			return "shader error"
		_:
			return "engine error"
