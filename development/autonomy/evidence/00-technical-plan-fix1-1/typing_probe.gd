extends SceneTree
## Evidence probe of task 00-technical-plan-fix1-1. Not game code.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan-fix1-1/typing_probe.gd
##
## It compiles the source text of the two scripts of this folder (phase_tables_probe.gd and itself) at the
## project's warning levels and with debug/gdscript/warnings/untyped_declaration at level 2, the level that
## TD-012 decides. A control source with one untyped variable must fail at level 2.
## Settings are changed in memory only; ProjectSettings.save() is never called.
## It writes no file, reads nothing outside res:// and prints no path outside res://.

const FOLDER: String = "res://development/autonomy/evidence/00-technical-plan-fix1-1/"
const SCRIPTS: Array[String] = ["phase_tables_probe.gd", "typing_probe.gd"]
const KEY_UNTYPED: String = "debug/gdscript/warnings/untyped_declaration"


func _initialize() -> void:
	_run()


func _compiles(source: String) -> bool:
	var script: GDScript = GDScript.new()
	script.source_code = source
	return script.reload() == OK


func _set_and_wait(setting: String, value: Variant) -> void:
	ProjectSettings.set_setting(setting, value)
	await process_frame


func _run() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("TYPING_PROBE engine=", version["string"])
	var original: int = ProjectSettings.get_setting(KEY_UNTYPED)
	var sources: Array[String] = []
	var at_project: Array[bool] = []
	for file_name: String in SCRIPTS:
		var source: String = FileAccess.get_file_as_string(FOLDER + file_name)
		sources.append(source)
		at_project.append(source != "" and _compiles(source))
	await _set_and_wait(KEY_UNTYPED, 2)
	var all_ok: bool = true
	for index: int in SCRIPTS.size():
		var at_two: bool = sources[index] != "" and _compiles(sources[index])
		print("SCRIPT name=", SCRIPTS[index], " source_chars=", sources[index].length(),
				" compiles_at_project_levels=", at_project[index], " compiles_with_untyped_declaration_2=", at_two)
		all_ok = all_ok and at_project[index] and at_two
	# Control: one untyped variable must not compile while the warning is an error.
	Engine.print_error_messages = false
	var control: bool = _compiles("extends RefCounted\nvar x = 1\n")
	Engine.print_error_messages = true
	await _set_and_wait(KEY_UNTYPED, original)
	print("CONTROL untyped_source compiles_with_untyped_declaration_2=", control)
	if all_ok and not control:
		print("TYPING_PROBE_OK project_untyped_level=", original)
		quit(0)
	else:
		print("TYPING_PROBE_FAILED")
		quit(1)
