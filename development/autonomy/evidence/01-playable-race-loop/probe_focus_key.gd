extends SceneTree
## Probe of task 01-playable-race-loop (session 5): does an injected key reach a focused Button
## in a headless run, and if not, where does it stop? Run:
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/probe_focus_key.gd
## It prints PROBE lines and quits.

var _frames: int = 0
var _gui_events: int = 0
var _presses: int = 0
var _input_events: int = 0


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	var button: Button = Button.new()
	button.text = "probe"
	root.add_child(button)
	button.gui_input.connect(func(_event: InputEvent) -> void: _gui_events += 1)
	button.pressed.connect(func() -> void: _presses += 1)
	root.window_input.connect(func(_event: InputEvent) -> void: _input_events += 1)
	button.grab_focus()
	print("PROBE display=%s root_visible=%s root_has_focus=%s button_visible_in_tree=%s" % [
			DisplayServer.get_name(), root.visible, root.has_focus(),
			button.is_visible_in_tree()])
	print("PROBE after grab_focus: has_focus=%s owner=%s focus_mode=%d" % [
			button.has_focus(), root.gui_get_focus_owner(), button.focus_mode])
	_tap(KEY_SPACE, false)
	print("PROBE after Space by parse_input_event: window_input=%d gui_input=%d pressed=%d"
			% [_input_events, _gui_events, _presses] + " has_focus=%s owner=%s" % [
			button.has_focus(), root.gui_get_focus_owner()])
	button.grab_focus()
	_tap(KEY_ENTER, true)
	print("PROBE after Enter by push_input: window_input=%d gui_input=%d pressed=%d"
			% [_input_events, _gui_events, _presses] + " has_focus=%s owner=%s" % [
			button.has_focus(), root.gui_get_focus_owner()])
	print("PROBE ui_accept: %s" % str(InputMap.action_get_events(&"ui_accept")))
	var space: InputEventKey = _key(KEY_SPACE, true)
	print("PROBE space is ui_accept: plain=%s exact=%s" % [
			space.is_action(&"ui_accept"), space.is_action(&"ui_accept", true)])
	button.free()
	return true


func _tap(code: Key, by_push: bool) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = _key(code, pressed)
		if by_push:
			root.push_input(event)
		else:
			Input.parse_input_event(event)
			Input.flush_buffered_events()


func _key(code: Key, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.device = 0
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	return event
