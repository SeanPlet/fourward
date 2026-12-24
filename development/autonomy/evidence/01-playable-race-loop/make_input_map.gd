extends SceneTree
## Evidence tool of task 01-playable-race-loop (docs/TECHNICAL_PLAN.md TD-035).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/make_input_map.gd
## 1. Builds the ten input actions of 01 "Inputs" with their default events, hands them to the
##    engine as project settings and lets the engine's own serialiser write them
##    (`ProjectSettings.save_custom`). The `[input]` section of that file is printed and stored
##    as `input_section.txt`; its lines are the lines that the task adds to `project.godot`.
## 2. Probes how an injected input event reaches a node in a headless run (KI-025): through
##    `Input.parse_input_event` and through `Viewport.push_input`.

const FOLDER: String = "res://development/autonomy/evidence/01-playable-race-loop/"
const GENERATED: String = FOLDER + "input_map_generated.godot"
const SECTION_FILE: String = FOLDER + "input_section.txt"
const DEAD_ZONE: float = 0.5
const ALL_DEVICES: int = -1


class Probe extends Node:
	var seen: int = 0
	var unhandled: int = 0

	func _input(_event: InputEvent) -> void:
		seen += 1

	func _unhandled_input(_event: InputEvent) -> void:
		unhandled += 1


func _initialize() -> void:
	_main()


func _main() -> void:
	var actions: Array[Array] = [
		["lane_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0),
				_button(JOY_BUTTON_DPAD_LEFT)]],
		["lane_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0),
				_button(JOY_BUTTON_DPAD_RIGHT)]],
		["jump", [_key(KEY_W), _key(KEY_UP)]],
		["jump_context", [_key(KEY_SPACE), _button(JOY_BUTTON_A)]],
		["slide", [_key(KEY_S), _key(KEY_DOWN), _button(JOY_BUTTON_B)]],
		["powerstep", [_key(KEY_E), _button(JOY_BUTTON_LEFT_SHOULDER)]],
		["boost", [_key(KEY_SHIFT), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)]],
		["active_card", [_key(KEY_Q), _button(JOY_BUTTON_X)]],
		["standings", [_key(KEY_TAB), _button(JOY_BUTTON_Y)]],
		["options", [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)]],
	]
	var order: int = 100000
	for action: Array in actions:
		var setting: String = "input/%s" % str(action[0])
		ProjectSettings.set_setting(setting, {"deadzone": DEAD_ZONE, "events": action[1]})
		ProjectSettings.set_order(setting, order)
		order += 1
	var save_error: Error = ProjectSettings.save_custom(GENERATED)
	print("INPUT_MAP save_custom=%s file=%s" % [error_string(save_error), GENERATED])
	var kept: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for line: String in FileAccess.get_file_as_string(GENERATED).split("\n"):
		line = line.trim_suffix("\r")
		if line.begins_with("["):
			inside = line == "[input]"
		if inside:
			kept.append(line)
	while kept.size() > 0 and kept[kept.size() - 1] == "":
		kept.remove_at(kept.size() - 1)
	var section: FileAccess = FileAccess.open(SECTION_FILE, FileAccess.WRITE)
	section.store_string("\n".join(kept) + "\n")
	section.close()
	print("INPUT_MAP section_lines=%d actions=%d" % [kept.size(), actions.size()])
	print("INPUT_SECTION_BEGIN")
	for line: String in kept:
		print(line)
	print("INPUT_SECTION_END")
	await _probe_dispatch()
	quit(0 if save_error == OK else 1)


func _probe_dispatch() -> void:
	await process_frame
	var probe: Probe = Probe.new()
	root.add_child(probe)
	var press: InputEventKey = _key(KEY_A)
	press.pressed = true
	Input.parse_input_event(press)
	print("DISPATCH_PROBE display=%s after_parse_input_event seen=%d unhandled=%d"
			% [DisplayServer.get_name(), probe.seen, probe.unhandled])
	Input.flush_buffered_events()
	print("DISPATCH_PROBE after_flush seen=%d unhandled=%d" % [probe.seen, probe.unhandled])
	await process_frame
	await process_frame
	print("DISPATCH_PROBE after_two_frames seen=%d unhandled=%d" % [probe.seen, probe.unhandled])
	var before: int = probe.seen
	root.push_input(press)
	print("DISPATCH_PROBE after_push_input seen=%d unhandled=%d"
			% [probe.seen - before, probe.unhandled])
	var release: InputEventKey = _key(KEY_A)
	Input.parse_input_event(release)
	await process_frame
	print("DISPATCH_PROBE is_using_accumulated_input=%s" % Input.use_accumulated_input)
	probe.free()


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.device = ALL_DEVICES
	event.physical_keycode = code
	return event


func _button(index: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = ALL_DEVICES
	event.button_index = index
	return event


func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.device = ALL_DEVICES
	event.axis = axis
	event.axis_value = value
	return event
