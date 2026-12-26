extends SceneTree
## Reviewer reproduction for REV-02-phase02-performance (session 2). Runs the builder's tables script of
## the second repair campaign (entry 3 body), development/autonomy/evidence/02-phase02-performance-fix1-1/
## check_runs.gd, from its own source with three textual changes only: it extends RefCounted, it writes its
## tables to tables2_regen.md of this folder instead of the builder's tables2.md, and its final quit()
## becomes an exit code read here. Every other file is only read.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-phase02-performance/regen_tables2.gd

const SOURCE: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd"
const OUT: String = "res://development/autonomy/evidence/REV-02-phase02-performance/tables2_regen.md"


func _initialize() -> void:
	var text: String = FileAccess.get_file_as_string(SOURCE)
	var replacements: Array = [
		["extends SceneTree", "extends RefCounted"],
		["FileAccess.open(EV.path_join(TABLES), FileAccess.WRITE)",
				"FileAccess.open(\"%s\", FileAccess.WRITE)" % OUT],
		["\tquit(0 if _problems.is_empty() else 1)", "\texit_code = 0 if _problems.is_empty() else 1"],
	]
	for pair: Array in replacements:
		var count: int = text.count(str(pair[0]))
		if count != 1:
			printerr("REGEN_FAIL pattern found %d times: %s" % [count, pair[0]])
			quit(2)
			return
		text = text.replace(str(pair[0]), str(pair[1]))
	text += "\n\nvar exit_code: int = -1\n"
	var script: GDScript = GDScript.new()
	script.source_code = text
	var error: Error = script.reload()
	if error != OK:
		printerr("REGEN_FAIL compile error %s" % error_string(error))
		quit(3)
		return
	var runner: Object = script.new()
	runner.call("_initialize")
	var code: int = int(runner.get("exit_code"))
	print("REGEN_DONE exit_code=%d out=%s" % [code, OUT])
	quit(code)
