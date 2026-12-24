class_name RaceInputSampler
extends Node
## Device input to one `InputFrame` per tick: the controller half of "PlayerController"
## (docs/ARCHITECTURE.md sections 2.2 and 2.4; docs/TECHNICAL_PLAN.md TD-037). It moves nothing.
##
## The sampler takes input events as they arrive and keeps, per action, the sources that are
## down and the number of presses that no tick has used yet. `sample` is called once for every
## tick that is stepped: it uses at most one kept press of each action, so a press shorter
## than a tick reaches exactly one frame and two presses inside one rendered frame reach two
## consecutive ticks. A press is one source (a key, a button, one direction of an axis) going
## down; a key echo is none. An axis goes down at the dead zone and up only below the release
## level, so noise inside the dead zone presses nothing and noise across it never presses
## twice. Only the eight actions of `FRAME_ACTIONS` have a bit; `standings` and `options` are
## interface inputs and leave as signals.
##
## In the `MENU` context the sampler takes no event and every frame is empty.

## Emitted in the race context when the first source of `standings` goes down and when the
## last one goes up.
signal standings_changed(shown: bool)
## Emitted in the race context for every press of `options`.
signal options_requested

## The actions that have a bit in an `InputFrame`, by their name in the input map (TD-035).
const FRAME_ACTIONS: Dictionary[StringName, int] = {
	&"lane_left": InputFrame.LANE_LEFT,
	&"lane_right": InputFrame.LANE_RIGHT,
	&"jump": InputFrame.JUMP,
	&"jump_context": InputFrame.JUMP_CONTEXT,
	&"slide": InputFrame.SLIDE,
	&"powerstep": InputFrame.POWERSTEP,
	&"boost": InputFrame.BOOST,
	&"active_card": InputFrame.ACTIVE_CARD,
}
const ACTION_STANDINGS: StringName = &"standings"
const ACTION_OPTIONS: StringName = &"options"
const LANE_BITS: int = InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT

const _KIND_KEY: int = 1
const _KIND_LOGICAL_KEY: int = 2
const _KIND_BUTTON: int = 3
const _KIND_AXIS: int = 4
const _KIND_SHIFT: int = 48
const _DEVICE_SHIFT: int = 32

var _settings: InputSettings = InputSettings.new()
var _contexts: InputContextState = null
var _repeat_delay_ticks: int = 0
var _repeat_interval_ticks: int = 1
## The names of the actions: the frame actions in the order of their bits, then the two
## interface actions. An action is named by its place in this list everywhere below.
var _actions: Array[StringName] = []
var _bits: PackedInt32Array = PackedInt32Array()
var _standings_index: int = -1
var _options_index: int = -1
## Binding id (kind and code, without a device) to the actions that it presses.
var _bindings: Dictionary[int, PackedInt32Array] = {}
## Per action: the sources that are down, by source id (kind, device and code).
var _down: Array[Dictionary] = []
## Per action: presses that no tick has used yet.
var _pending: PackedInt32Array = PackedInt32Array()
## Per action: ticks until a held lane action presses again; 0 while no repeat is waiting.
var _repeat_left: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	for action: StringName in FRAME_ACTIONS:
		_actions.append(action)
		_bits.append(FRAME_ACTIONS[action])
	_standings_index = _actions.size()
	_actions.append(ACTION_STANDINGS)
	_bits.append(0)
	_options_index = _actions.size()
	_actions.append(ACTION_OPTIONS)
	_bits.append(0)
	for index: int in _actions.size():
		_down.append({})
		_pending.append(0)
		_repeat_left.append(0)


func _ready() -> void:
	if _bindings.is_empty():
		rebuild_bindings()


func _input(event: InputEvent) -> void:
	if handle_event(event):
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# A window that loses the focus no longer gets the release of a key.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		release_all()


## Gives the sampler its settings, the tick settings that turn the repeat times into ticks,
## and the context state that it follows. Everything that was down or kept is forgotten.
func configure(settings: InputSettings, simulation: SimulationConfig,
		contexts: InputContextState) -> void:
	_settings = settings if settings != null else InputSettings.new()
	if _contexts != null and _contexts.changed.is_connected(_on_context_changed):
		_contexts.changed.disconnect(_on_context_changed)
	_contexts = contexts
	if _contexts != null:
		_contexts.changed.connect(_on_context_changed)
	_repeat_delay_ticks = 0
	if _settings.is_lane_repeat_on() and simulation != null:
		_repeat_delay_ticks = simulation.seconds_to_ticks(_settings.lane_repeat_delay_seconds)
		_repeat_interval_ticks = simulation.seconds_to_ticks(
				_settings.lane_repeat_interval_seconds)
	release_all()
	rebuild_bindings()


## Reads the events of the ten actions from the input map of the engine. Call it again after
## a binding has changed (the rebinding of Phase 10).
func rebuild_bindings() -> void:
	_bindings.clear()
	for index: int in _actions.size():
		if not InputMap.has_action(_actions[index]):
			continue
		for event: InputEvent in InputMap.action_get_events(_actions[index]):
			var binding: int = _binding_of(event)
			if binding == 0:
				continue
			var bound: PackedInt32Array = _bindings.get(binding, PackedInt32Array())
			if not bound.has(index):
				bound.append(index)
			_bindings[binding] = bound


## True while the race context is active: only then events are taken and frames are filled.
func is_active() -> bool:
	return _contexts == null or _contexts.is_race()


## Takes one input event. Returns true if the event belongs to an action of the sampler and
## the race context is active: the caller then marks it as handled.
func handle_event(event: InputEvent) -> bool:
	if not is_active():
		return false
	if event is InputEventKey:
		var key: InputEventKey = event
		var physical: PackedInt32Array = _bindings.get(
				_binding_id(_KIND_KEY, key.physical_keycode), PackedInt32Array())
		var logical: PackedInt32Array = _bindings.get(
				_binding_id(_KIND_LOGICAL_KEY, key.keycode), PackedInt32Array())
		if physical.is_empty() and logical.is_empty():
			return false
		if not key.echo:
			# One key is one source, also for an action that is bound to it in both ways.
			var bound_keys: PackedInt32Array = physical.duplicate()
			for index: int in logical:
				if not bound_keys.has(index):
					bound_keys.append(index)
			var code: int = (key.physical_keycode if key.physical_keycode != KEY_NONE
					else key.keycode)
			_set_source(bound_keys, _source_id(_KIND_KEY, key.device, code), key.pressed)
		return true
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		var bound: PackedInt32Array = _bindings.get(
				_binding_id(_KIND_BUTTON, button.button_index), PackedInt32Array())
		if bound.is_empty():
			return false
		_set_source(bound, _source_id(_KIND_BUTTON, button.device, button.button_index),
				button.pressed)
		return true
	if event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		var taken: bool = false
		for direction: int in [-1, 1]:
			var code: int = _axis_code(motion.axis, direction)
			var bound: PackedInt32Array = _bindings.get(_binding_id(_KIND_AXIS, code),
					PackedInt32Array())
			if bound.is_empty():
				continue
			taken = true
			var source: int = _source_id(_KIND_AXIS, motion.device, code)
			var deflection: float = motion.axis_value * float(direction)
			var is_down: bool = _down[bound[0]].has(source)
			if not is_down and deflection >= _settings.stick_dead_zone:
				_set_source(bound, source, true)
			elif is_down and deflection < _settings.stick_release_level():
				_set_source(bound, source, false)
		return taken
	return false


## The input of the local racer for one tick. Each call uses at most one kept press of every
## action, so it is called exactly once per stepped tick. Empty outside the race context.
func sample(tick: int) -> InputFrame:
	var frame: InputFrame = InputFrame.create(tick)
	if not is_active():
		return frame
	for index: int in _standings_index:
		var bit: int = _bits[index]
		var is_down: bool = not _down[index].is_empty()
		if is_down:
			frame.held |= bit
		if _pending[index] > 0:
			_pending[index] -= 1
			frame.pressed |= bit
			_repeat_left[index] = _repeat_delay_ticks if (bit & LANE_BITS) != 0 else 0
		elif is_down and _repeat_left[index] > 0:
			_repeat_left[index] -= 1
			if _repeat_left[index] == 0:
				frame.pressed |= bit
				_repeat_left[index] = _repeat_interval_ticks
		elif not is_down:
			_repeat_left[index] = 0
	return frame


## Puts the input of the local racer for a tick at the place of its slot in a list that
## `RaceSimulation.step` takes; the list grows if it is too short.
func write_frame(tick: int, slot: int, inputs: Array[InputFrame]) -> void:
	while inputs.size() <= slot:
		inputs.append(null)
	inputs[slot] = sample(tick)


## The presses of an action that no tick has used yet.
func pending_presses(action: StringName) -> int:
	var index: int = _actions.find(action)
	return _pending[index] if index >= 0 else 0


## Forgets every source that is down and every kept press.
func release_all() -> void:
	var standings_shown: bool = not _down[_standings_index].is_empty()
	for index: int in _actions.size():
		_down[index].clear()
		_pending[index] = 0
		_repeat_left[index] = 0
	if standings_shown:
		standings_changed.emit(false)


func _on_context_changed(_context: InputContextState.Context) -> void:
	release_all()


## Moves one source of the given actions down or up. A source that goes down is one press.
func _set_source(bound: PackedInt32Array, source: int, pressed: bool) -> void:
	for index: int in bound:
		var sources: Dictionary = _down[index]
		if pressed:
			if sources.has(source):
				continue
			sources[source] = true
			if index == _standings_index:
				if sources.size() == 1:
					standings_changed.emit(true)
			elif index == _options_index:
				options_requested.emit()
			else:
				_pending[index] += 1
		elif sources.erase(source):
			if index == _standings_index and sources.is_empty():
				standings_changed.emit(false)


## What an event of the input map is bound to, without its device; 0 for an event of a kind
## that the sampler does not read.
func _binding_of(event: InputEvent) -> int:
	if event is InputEventKey:
		var key: InputEventKey = event
		if key.physical_keycode != KEY_NONE:
			return _binding_id(_KIND_KEY, key.physical_keycode)
		if key.keycode != KEY_NONE:
			return _binding_id(_KIND_LOGICAL_KEY, key.keycode)
	elif event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		return _binding_id(_KIND_BUTTON, button.button_index)
	elif event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		if motion.axis_value != 0.0:
			return _binding_id(_KIND_AXIS,
					_axis_code(motion.axis, 1 if motion.axis_value > 0.0 else -1))
	return 0


static func _axis_code(axis: int, direction: int) -> int:
	return axis * 2 + (1 if direction > 0 else 0)


static func _binding_id(kind: int, code: int) -> int:
	return (kind << _KIND_SHIFT) | code


## Devices are numbered from 0; -1 stands for an event without a device.
static func _source_id(kind: int, device: int, code: int) -> int:
	return (kind << _KIND_SHIFT) | ((device + 1) << _DEVICE_SHIFT) | code
