extends SceneTree
## Reviewer probe of REV-00-technical-plan (session 3). Not game code.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-technical-plan/rev_plan_facts_probe.gd
##
## Independent repeat of the facts that TD-010 and TD-012 hand to task 00-executable-baseline
## (assumptions A-013 to A-016 and A-018 to A-020 of docs/TECHNICAL_PLAN.md).
## Project settings are changed in memory only; ProjectSettings.save() is never called. The only file written is
## rev_settings_order.godot in the reviewer's own evidence folder (ProjectSettings.save_custom).
## It reads nothing outside res://.

const WARN_PREFIX: String = "debug/gdscript/warnings/"
const OWN_DIR: String = "res://development/autonomy/evidence/REV-00-technical-plan/"
const BUILDER_DIR: String = "res://development/autonomy/evidence/00-technical-plan/"
const NEW_LINES: PackedStringArray = [
	"[debug]",
	"gdscript/warnings/untyped_declaration=2",
	"window/size/viewport_width=1920",
	"window/size/viewport_height=1080",
]
const BUILDER_RANDI: PackedInt64Array = [3284266460, 1371474074, 905945173, 1969867918]


func _initialize() -> void:
	_run()


func _compiles(source: String) -> bool:
	var script: GDScript = GDScript.new()
	script.source_code = source
	return script.reload() == OK


func _set_and_wait(setting: String, value: Variant) -> void:
	ProjectSettings.set_setting(setting, value)
	await process_frame


func _non_empty_lines(text: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for raw_line: String in text.split("\n"):
		var line: String = raw_line.trim_suffix("\r")
		if line.strip_edges() != "":
			result.append(line)
	return result


func _run() -> void:
	var version: Dictionary = Engine.get_version_info()
	print("REV_PLAN_FACTS_PROBE engine=", version["string"])
	# Expected parse errors are not printed, so the output has no error marker.
	Engine.print_error_messages = false

	# A-013: the levels of a warning setting.
	var key_untyped: String = WARN_PREFIX + "untyped_declaration"
	var levels: PackedStringArray = PackedStringArray()
	for info: Dictionary in ProjectSettings.get_property_list():
		var setting_name: String = info["name"]
		if setting_name.begins_with(WARN_PREFIX) and int(info["type"]) == TYPE_INT:
			levels.append(setting_name)
			if setting_name == key_untyped:
				print("HINT untyped_declaration hint_string=", info["hint_string"], " project_value=",
						ProjectSettings.get_setting(setting_name))
	print("LEVEL_SETTINGS count=", levels.size())

	# A-015: which single warning, raised to 2, makes new_script.gd fail?
	var new_script_source: String = FileAccess.get_file_as_string("res://new_script.gd")
	var baseline: bool = _compiles(new_script_source)
	var failing: PackedStringArray = PackedStringArray()
	for setting_name: String in levels:
		var original_level: int = ProjectSettings.get_setting(setting_name)
		await _set_and_wait(setting_name, 2)
		if not _compiles(new_script_source):
			failing.append(setting_name.trim_prefix(WARN_PREFIX))
		await _set_and_wait(setting_name, original_level)
	print("NEW_SCRIPT compiles_at_project_levels=", baseline, " fails_when_raised_to_2=", failing)

	# A-014 and A-016: the untyped control, new_script.gd and the builder's scripts at untyped_declaration = 2.
	var control_at_project_level: bool = _compiles("extends RefCounted\nvar x = 1\n")
	await _set_and_wait(key_untyped, 2)
	print("CONTROL untyped_source compiles_at_project_level=", control_at_project_level, " compiles_at_2=",
			_compiles("extends RefCounted\nvar x = 1\n"))
	print("NEW_SCRIPT compiles_with_untyped_declaration_2=", _compiles(new_script_source))
	for file_name: String in ["plan_probe.gd", "interface_probe.gd", "api_names_probe.gd", "own_scripts_probe.gd"]:
		print("BUILDER_SCRIPT ", file_name, " compiles_with_untyped_declaration_2=",
				_compiles(FileAccess.get_file_as_string(BUILDER_DIR + file_name)))

	# A-018: where does the engine write the three keys of TD-010 and TD-012?
	ProjectSettings.set_setting("display/window/size/viewport_width", 1920)
	ProjectSettings.set_setting("display/window/size/viewport_height", 1080)
	var own_file: String = OWN_DIR + "rev_settings_order.godot"
	var save_error: Error = ProjectSettings.save_custom(own_file)
	var own_text: String = FileAccess.get_file_as_string(own_file)
	var builder_text: String = FileAccess.get_file_as_string(BUILDER_DIR + "settings_order_probe.godot")
	var saved: PackedStringArray = _non_empty_lines(own_text)
	print("SAVE_CUSTOM error=", save_error, " non_empty_lines=", saved.size(), " equals_builder_file=",
			own_text == builder_text)
	print("ORDER application=", saved.find("[application]"), " debug=", saved.find("[debug]"), " untyped=",
			saved.find(NEW_LINES[1]), " display=", saved.find("[display]"), " width=", saved.find(NEW_LINES[2]),
			" height=", saved.find(NEW_LINES[3]), " stretch_mode=", saved.find("window/stretch/mode=\"canvas_items\""),
			" stretch_aspect=", saved.find("window/stretch/aspect=\"expand\""), " gui=", saved.find("[gui]"))
	var kept: PackedStringArray = PackedStringArray()
	for line: String in saved:
		if not NEW_LINES.has(line):
			kept.append(line)
	var original: PackedStringArray = _non_empty_lines(FileAccess.get_file_as_string("res://project.godot"))
	print("ADDITIVE project_godot_non_empty_lines=", original.size(),
			" saved_file_without_the_four_new_lines_equals_project_godot=", kept == original)

	# A-019 and A-020 (and one more run toward A-021).
	var big_float: float = 16777217.0
	var big_vector: Vector3 = Vector3(16777217.0, 0.0, 0.0)
	print("NUMBERS scalar_float_keeps_16777217=", big_float != 16777216.0, " vector3_component_keeps_16777217=",
			big_vector.x != 16777216.0)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20261219
	var values: PackedInt64Array = PackedInt64Array()
	for index: int in 4:
		values.append(rng.randi())
	print("RNG seed=20261219 first_randi=", values, " equals_values_logged_by_builder=", values == BUILDER_RANDI)

	print("REV_PLAN_FACTS_PROBE_END")
	quit(0)
