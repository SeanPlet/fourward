extends RefCounted
## Helper of the input suites and of the suites that press keys in a race: builds input events
## and injects them the way a device does. Bound by path:
## `preload("res://tests/input/input_kit.gd")`.
##
## `inject` hands the event to the engine with `Input.parse_input_event` and then flushes the
## event buffer, so the event has reached every `_input` when the call returns: a headless run
## dispatches nothing before the flush.

const DEVICE: int = 0
## The device id of a key event (16 in Godot 4.8). A key that is injected with device 0 reaches
## a focused control and is still not `ui_accept` there (probe of 2026-12-24:
## development/autonomy/evidence/01-playable-race-loop/probe_focus_key.gd).
const KEYBOARD_DEVICE: int = InputEvent.DEVICE_ID_KEYBOARD


static func key(code: Key, pressed: bool, echo: bool = false) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.device = KEYBOARD_DEVICE
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	event.echo = echo
	return event


static func button(index: JoyButton, pressed: bool, device: int = DEVICE) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = device
	event.button_index = index
	event.pressed = pressed
	event.pressure = 1.0 if pressed else 0.0
	return event


static func axis(index: JoyAxis, value: float, device: int = DEVICE) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.device = device
	event.axis = index
	event.axis_value = value
	return event


## The event of an input-map entry as a device sends it: down, or up again.
static func from_binding(binding: InputEvent, pressed: bool) -> InputEvent:
	if binding is InputEventKey:
		var bound_key: InputEventKey = binding
		var code: Key = (bound_key.physical_keycode if bound_key.physical_keycode != KEY_NONE
				else bound_key.keycode)
		return key(code, pressed)
	if binding is InputEventJoypadButton:
		var bound_button: InputEventJoypadButton = binding
		return button(bound_button.button_index, pressed)
	if binding is InputEventJoypadMotion:
		var bound_axis: InputEventJoypadMotion = binding
		return axis(bound_axis.axis, signf(bound_axis.axis_value) if pressed else 0.0)
	return null


static func inject(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


## A key that goes down and up again before anything else happens.
static func tap(code: Key) -> void:
	inject(key(code, true))
	inject(key(code, false))


## Lets go of every event of the given actions, so that no test leaves a key down in the engine.
static func release_actions(actions: Array[StringName]) -> void:
	for action: StringName in actions:
		if not InputMap.has_action(action):
			continue
		for binding: InputEvent in InputMap.action_get_events(action):
			var released: InputEvent = from_binding(binding, false)
			if released != null:
				inject(released)
