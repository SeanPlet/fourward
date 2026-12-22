extends SceneTree
## Evidence probe of task 00-technical-plan. Not game code.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd
##
## It compiles the source text of this task's own evidence scripts twice: at the project's warning levels and
## with debug/gdscript/warnings/untyped_declaration at level 2, the level that TD-012 decides. This shows that
## the scripts stay runnable after task 00-executable-baseline has applied TD-012.
## A control with one untyped variable must fail at level 2: it shows that the raised level is in force while
## the scripts are compiled. untyped_fixture.gd is left out on purpose: it is the untyped control of plan_probe.gd.
## Project settings are changed in memory only; ProjectSettings.save() is never called.
## It reads nothing outside res:// and prints no path outside res://.

const EVIDENCE_DIR: String = "res://development/autonomy/evidence/00-technical-plan/"
const KEY_UNTYPED: String = "debug/gdscript/warnings/untyped_declaration"
const SCRIPT_FILES: Array[String] = [
	"plan_probe.gd",
	"interface_probe.gd",
	"api_names_probe.gd",
	"own_scripts_probe.gd",
]
const CONTROL_SOURCE: String = "extends RefCounted\nvar x = 1\n"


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
	print("OWN_SCRIPTS_PROBE engine=", version["string"])
	var original_level: int = ProjectSettings.get_setting(KEY_UNTYPED)

	var sources: Array[String] = []
	var at_project_levels: Array[bool] = []
	for file_name: String in SCRIPT_FILES:
		var source: String = FileAccess.get_file_as_string(EVIDENCE_DIR + file_name)
		sources.append(source)
		at_project_levels.append(source != "" and _compiles(source))

	await _set_and_wait(KEY_UNTYPED, 2)
	var all_compile: bool = true
	for index: int in SCRIPT_FILES.size():
		var with_untyped_error: bool = sources[index] != "" and _compiles(sources[index])
		print("SCRIPT name=", SCRIPT_FILES[index], " source_chars=", sources[index].length(),
				" compiles_at_project_levels=", at_project_levels[index],
				" compiles_with_untyped_declaration_2=", with_untyped_error)
		all_compile = all_compile and at_project_levels[index] and with_untyped_error

	# Control: an untyped variable must be refused while the level is 2. Its error text is not printed.
	Engine.print_error_messages = false
	var control_compiles: bool = _compiles(CONTROL_SOURCE)
	Engine.print_error_messages = true
	await _set_and_wait(KEY_UNTYPED, original_level)
	print("CONTROL untyped_source compiles_with_untyped_declaration_2=", control_compiles)

	if all_compile and not control_compiles:
		print("OWN_SCRIPTS_PROBE_OK project_untyped_level=", original_level)
		quit(0)
	else:
		print("OWN_SCRIPTS_PROBE_FAILED")
		quit(1)
