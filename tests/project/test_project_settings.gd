extends "res://tests/harness/suite.gd"
## Preservation tests of `project.godot` (gate criterion "Existing project preserved";
## docs/plans/PHASE_00.md section 7.2). The original project is commit `d8ccdcf`: its ten settings
## keep their values, its 37 lines stay in the file in their order, and every setting that was
## added since is added by a decision (`TD-nnn`) of docs/TECHNICAL_PLAN.md: an entry that merely
## mentions a key does not decide it (KI-038). The input map of TD-035 is asserted here too.
## A task that changes an original setting by a recorded decision changes this suite with it.

const PROJECT_FILE: String = "res://project.godot"
const DECISIONS_FILE: String = "res://docs/TECHNICAL_PLAN.md"
const DECISION_HEADING: String = "### TD-"
const NEW_SCRIPT: String = "res://new_script.gd"
## The words of the sentence by which a `TD` entry adds a key (TD-035 item 6; KI-038).
const ADDED_MARKER: String = "**added** to `project.godot`"
const ADDED_KEY_PATTERN: String = "^([a-z0-9_]+(?:/[a-z0-9_.]+)+)(?:=.*)?$"
## The actions of 01 "Inputs", in the order of the section `[input]` (TD-035).
const INPUT_ACTIONS: PackedStringArray = [
	"lane_left", "lane_right", "jump", "jump_context", "slide", "powerstep", "boost",
	"active_card", "standings", "options",
]
const INPUT_DEAD_ZONE: float = 0.5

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


func test_every_added_setting_is_added_by_a_decision() -> void:
	var config: ConfigFile = ConfigFile.new()
	if not check_eq(config.load(PROJECT_FILE), OK, "loading %s" % PROJECT_FILE):
		return
	var decisions: String = _text_of_the_decisions()
	check(decisions.length() > 0, "%s has sections that start with ### TD-" % DECISIONS_FILE)
	var decided: PackedStringArray = added_keys(decisions)
	var originals_found: int = 0
	var additions_found: int = 0
	for section: String in config.get_sections():
		for key: String in config.get_section_keys(section):
			var setting: String = "%s/%s" % [section, key]
			if section == "":
				check_eq(key, "config_version", "the only line outside a section")
			elif ORIGINAL_KEYS.has(setting):
				originals_found += 1
			else:
				additions_found += 1
				check(decided.has(setting), "the added setting %s is added by a TD entry of %s"
						% [setting, DECISIONS_FILE])
	check_eq(originals_found, ORIGINAL_KEYS.size(), "original settings found in the file")
	check_eq(additions_found, 4 + INPUT_ACTIONS.size(),
			"added settings: TD-010 (2), TD-012, TD-021 and the input map of TD-035")
	for setting: String in decided:
		check(not ORIGINAL_KEYS.has(setting), "no entry adds the original key %s" % setting)


func test_a_key_counts_only_where_an_entry_adds_it() -> void:
	# KI-038: the sentence with the words "added to project.godot" decides, nothing else.
	var marker: String = ADDED_MARKER
	var entry: String = "\n".join(PackedStringArray([
		"### TD-900 An example",
		"- `physics/common/example_rate` is **not** changed, and `gui/theme/custom` is named.",
		"- Two keys are %s by task `00-example`:" % marker,
		"  `display/window/example_width=1920` and `rendering/driver.example`, the second with",
		"  the value `\"res://a/b.tscn\"`. In the file the line is `window/example_width=1920`,",
		"  and `debug/example/left_alone` stays as it is.",
		"- One key is %s: `input/example_jump`." % marker,
	]))
	check_eq(added_keys(entry), PackedStringArray(["display/window/example_width",
			"rendering/driver.example", "input/example_jump"]),
			"the keys of the two adding sentences, without their values")
	check_eq(added_keys("`input/jump` is mentioned. Nothing is added."), PackedStringArray(),
			"a text without the adding sentence")
	var decisions: String = _text_of_the_decisions()
	var decided: PackedStringArray = added_keys(decisions)
	for mentioned: String in ["physics/common/physics_ticks_per_second",
			"debug/gdscript/warnings/unused_parameter"]:
		check_contains(decisions, "`%s`" % mentioned, "the register names the key")
		check(not decided.has(mentioned), "%s is named by an entry and not added by it"
				% mentioned)
	for added: String in ["application/run/main_scene", "display/window/size/viewport_width",
			"display/window/size/viewport_height", "debug/gdscript/warnings/untyped_declaration"]:
		check(decided.has(added), "%s is added by an entry" % added)


func test_the_input_map_has_the_ten_actions_of_01_with_their_defaults() -> void:
	# 01 "Inputs"; docs/TECHNICAL_PLAN.md TD-035.
	var expected: Dictionary[String, PackedStringArray] = {
		"lane_left": [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0),
				_button(JOY_BUTTON_DPAD_LEFT)],
		"lane_right": [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0),
				_button(JOY_BUTTON_DPAD_RIGHT)],
		"jump": [_key(KEY_W), _key(KEY_UP)],
		"jump_context": [_key(KEY_SPACE), _button(JOY_BUTTON_A)],
		"slide": [_key(KEY_S), _key(KEY_DOWN), _button(JOY_BUTTON_B)],
		"powerstep": [_key(KEY_E), _button(JOY_BUTTON_LEFT_SHOULDER)],
		"boost": [_key(KEY_SHIFT), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"active_card": [_key(KEY_Q), _button(JOY_BUTTON_X)],
		"standings": [_key(KEY_TAB), _button(JOY_BUTTON_Y)],
		"options": [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)],
	}
	check_eq(PackedStringArray(expected.keys()), INPUT_ACTIONS, "the ten actions of 01")
	var config: ConfigFile = ConfigFile.new()
	if not check_eq(config.load(PROJECT_FILE), OK, "loading %s" % PROJECT_FILE):
		return
	check_eq(config.get_section_keys("input"), INPUT_ACTIONS, "the keys of the section [input]")
	for action: String in INPUT_ACTIONS:
		var value: Variant = _setting("input/%s" % action)
		if not check_eq(typeof(value), TYPE_DICTIONARY, "type of input/%s" % action):
			continue
		var entry: Dictionary = value
		check_eq(entry.get("deadzone"), INPUT_DEAD_ZONE, "dead zone of %s" % action)
		var described: PackedStringArray = PackedStringArray()
		var events: Array = entry.get("events", [])
		for event: Variant in events:
			described.append(_describe_event(event as InputEvent))
		check_eq(described, expected[action], "default events of %s" % action)
		if check(InputMap.has_action(action), "the engine knows the action %s" % action):
			check_eq(InputMap.action_get_events(action).size(), expected[action].size(),
					"events of %s in the input map of the engine" % action)


## The keys that the decision register adds to `project.godot`: every `section/key` or
## `section/key=value` in backticks inside a sentence that holds `ADDED_MARKER`. Such a
## sentence ends at the first full stop outside backticks that white space follows.
static func added_keys(decisions: String) -> PackedStringArray:
	var keys: PackedStringArray = PackedStringArray()
	var key_pattern: RegEx = RegEx.create_from_string(ADDED_KEY_PATTERN)
	var length: int = decisions.length()
	var at: int = decisions.find(ADDED_MARKER)
	while at >= 0:
		var index: int = at + ADDED_MARKER.length()
		var span_start: int = -1
		while index < length:
			var character: String = decisions[index]
			if character == "`":
				if span_start >= 0:
					var hit: RegExMatch = key_pattern.search(
							decisions.substr(span_start, index - span_start))
					if hit != null and not keys.has(hit.get_string(1)):
						keys.append(hit.get_string(1))
					span_start = -1
				else:
					span_start = index + 1
			elif (character == "." and span_start < 0
					and (index + 1 >= length or " \n\r\t".contains(decisions[index + 1]))):
				break
			index += 1
		at = decisions.find(ADDED_MARKER, index)
	return keys


func _key(code: Key) -> String:
	return "key:%d" % code


func _button(index: JoyButton) -> String:
	return "button:%d" % index


func _axis(axis: JoyAxis, value: float) -> String:
	return "axis:%d:%d" % [axis, roundi(value)]


## One event of the input map as text: its kind and what it is bound to, for every device.
func _describe_event(event: InputEvent) -> String:
	if event == null:
		return "<no event>"
	var device: String = "" if event.device == -1 else "@device%d" % event.device
	if event is InputEventKey:
		var key: InputEventKey = event
		if key.keycode != KEY_NONE or key.key_label != KEY_NONE:
			return "key with a logical code"
		return _key(key.physical_keycode) + device
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		return _button(button.button_index) + device
	if event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		return _axis(motion.axis, motion.axis_value) + device
	return event.get_class()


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
