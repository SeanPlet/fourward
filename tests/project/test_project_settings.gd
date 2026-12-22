extends "res://tests/harness/suite.gd"
## Preservation tests of `project.godot` (gate criterion "Existing project preserved";
## docs/plans/PHASE_00.md section 7.2). The original project is commit `d8ccdcf`: its ten settings
## keep their values, its 37 lines stay in the file in their order, and every setting that was
## added since is named by a decision (`TD-nnn`) of docs/TECHNICAL_PLAN.md.
## A task that changes an original setting by a recorded decision changes this suite with it.

const PROJECT_FILE: String = "res://project.godot"
const DECISIONS_FILE: String = "res://docs/TECHNICAL_PLAN.md"
const DECISION_HEADING: String = "### TD-"
const NEW_SCRIPT: String = "res://new_script.gd"

const ORIGINAL_KEYS: PackedStringArray = [
	"application/config/name",
	"application/config/features",
	"application/config/icon",
	"display/window/stretch/mode",
	"display/window/stretch/aspect",
	"gui/common/auto_focus_strategy",
	"input_devices/joypads/ignore_joypad_on_unfocused_application",
	"physics/3d/physics_engine",
	"rendering/rendering_device/driver.windows",
	"rendering/lights_and_shadows/multi_bounce_occlusion/enabled",
]

## `project.godot` of commit `d8ccdcf`, line by line.
const ORIGINAL_LINES: PackedStringArray = [
	"; Engine configuration file.",
	"; It's best edited using the editor UI and not directly,",
	"; since the parameters that go here are not all obvious.",
	";",
	"; Format:",
	";   [section] ; section goes between []",
	";   param=value ; assign values to parameters",
	"",
	"config_version=5",
	"",
	"[application]",
	"",
	"config/name=\"Fourward\"",
	"config/features=PackedStringArray(\"4.8\", \"Forward Plus\")",
	"config/icon=\"res://icon.svg\"",
	"",
	"[display]",
	"",
	"window/stretch/mode=\"canvas_items\"",
	"window/stretch/aspect=\"expand\"",
	"",
	"[gui]",
	"",
	"common/auto_focus_strategy=1",
	"",
	"[input_devices]",
	"",
	"joypads/ignore_joypad_on_unfocused_application=true",
	"",
	"[physics]",
	"",
	"3d/physics_engine=\"Jolt Physics\"",
	"",
	"[rendering]",
	"",
	"rendering_device/driver.windows=\"d3d12\"",
	"lights_and_shadows/multi_bounce_occlusion/enabled=true",
]


func test_the_ten_original_settings_keep_their_values() -> void:
	check_eq(ORIGINAL_KEYS.size(), 10, "original settings")
	check_eq(_setting("application/config/name"), "Fourward")
	var features: Variant = _setting("application/config/features")
	if check_eq(typeof(features), TYPE_PACKED_STRING_ARRAY, "type of config/features"):
		var feature_list: PackedStringArray = features
		check(feature_list.has("4.8"), "config/features contains 4.8")
		check(feature_list.has("Forward Plus"), "config/features contains Forward Plus")
	check_eq(_setting("application/config/icon"), "res://icon.svg")
	check_eq(_setting("display/window/stretch/mode"), "canvas_items")
	check_eq(_setting("display/window/stretch/aspect"), "expand")
	check_eq(_setting("gui/common/auto_focus_strategy"), 1)
	check_eq(_setting("input_devices/joypads/ignore_joypad_on_unfocused_application"), true)
	check_eq(_setting("physics/3d/physics_engine"), "Jolt Physics")
	check_eq(_setting("rendering/rendering_device/driver.windows"), "d3d12")
	check_eq(_setting("rendering/lights_and_shadows/multi_bounce_occlusion/enabled"), true)


func test_the_original_lines_are_still_in_the_file_in_their_order() -> void:
	check_eq(ORIGINAL_LINES.size(), 37, "original lines")
	var next_original: int = 0
	for line: String in _lines_of(PROJECT_FILE):
		if next_original < ORIGINAL_LINES.size() and line == ORIGINAL_LINES[next_original]:
			next_original += 1
	if next_original < ORIGINAL_LINES.size():
		fail("original line %d is missing or out of order: %s"
				% [next_original + 1, ORIGINAL_LINES[next_original]])
	check_eq(next_original, ORIGINAL_LINES.size(), "original lines found in order")


func test_the_decided_additions_have_their_values() -> void:
	check_eq(_setting("application/run/main_scene"), "res://scenes/boot/boot.tscn", "TD-021")
	check_eq(_setting("display/window/size/viewport_width"), 1920, "TD-010")
	check_eq(_setting("display/window/size/viewport_height"), 1080, "TD-010")
	check_eq(_setting("debug/gdscript/warnings/untyped_declaration"), 2, "TD-012")


func test_no_warning_that_new_script_triggers_is_an_error() -> void:
	# `new_script.gd` cannot be edited and has an unused parameter (TD-012 item 2).
	check_eq(_setting("debug/gdscript/warnings/unused_parameter"), 1, "level of unused_parameter")
	var script: GDScript = load(NEW_SCRIPT) as GDScript
	for error: String in take_engine_errors():
		fail("loading %s logged: %s" % [NEW_SCRIPT, error])
	if check_not_null(script, "%s loads as a script" % NEW_SCRIPT):
		check(script.can_instantiate(), "%s compiles" % NEW_SCRIPT)


func test_every_added_setting_is_named_by_a_decision() -> void:
	var config: ConfigFile = ConfigFile.new()
	if not check_eq(config.load(PROJECT_FILE), OK, "loading %s" % PROJECT_FILE):
		return
	var decisions: String = _text_of_the_decisions()
	check(decisions.length() > 0, "%s has sections that start with ### TD-" % DECISIONS_FILE)
	var originals_found: int = 0
	for section: String in config.get_sections():
		for key: String in config.get_section_keys(section):
			var setting: String = "%s/%s" % [section, key]
			if section == "":
				check_eq(key, "config_version", "the only line outside a section")
			elif ORIGINAL_KEYS.has(setting):
				originals_found += 1
			else:
				# Named as `section/key` or as `section/key=value`, in backticks.
				var named: bool = (decisions.contains("`%s`" % setting)
						or decisions.contains("`%s=" % setting))
				check(named, "the added setting %s is named in a TD entry of %s"
						% [setting, DECISIONS_FILE])
	check_eq(originals_found, ORIGINAL_KEYS.size(), "original settings found in the file")


func _setting(setting: String) -> Variant:
	check(ProjectSettings.has_setting(setting), "the setting %s exists" % setting)
	return ProjectSettings.get_setting(setting)


func _lines_of(path: String) -> PackedStringArray:
	check(FileAccess.file_exists(path), "the file %s exists" % path)
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	for index: int in lines.size():
		lines[index] = lines[index].trim_suffix("\r")
	return lines


## The text of the sections of the decision register (`### TD-nnn ...` up to the next heading).
func _text_of_the_decisions() -> String:
	var kept: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for line: String in _lines_of(DECISIONS_FILE):
		if line.begins_with("#"):
			inside = line.begins_with(DECISION_HEADING)
		if inside:
			kept.append(line)
	return "\n".join(kept)
