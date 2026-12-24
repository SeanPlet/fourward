extends "res://tests/harness/suite.gd"
## The two input contexts (scripts/input/input_context_state.gd; docs/TECHNICAL_PLAN.md TD-037;
## risk TR-15; docs/KNOWN_ISSUES.md KI-017): Space is the contextual jump of 01 and also the
## accept key of the interface. In the menu context the sampler takes nothing and Space presses
## the focused control; in the race context the sampler takes the event, marks it as handled,
## and the control is not pressed.
##
## The events are injected the way a device sends them, with a real `Button` in the tree.

const InputKit := preload("res://tests/input/input_kit.gd")

const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const ALL_ACTIONS: Array[StringName] = [
	&"lane_left", &"lane_right", &"jump", &"jump_context", &"slide", &"powerstep", &"boost",
	&"active_card", &"standings", &"options",
]

var _contexts: InputContextState = null
var _sampler: RaceInputSampler = null
var _button: Button = null
var _button_presses: int = 0


func set_up() -> void:
	_contexts = InputContextState.new()
	_sampler = RaceInputSampler.new()
	scene_tree().root.add_child(_sampler)
	_sampler.configure(InputSettings.new(), load(SIMULATION_CONFIG_PATH) as SimulationConfig,
			_contexts)
	_button = Button.new()
	_button.text = "A control of the interface"
	scene_tree().root.add_child(_button)
	_button.pressed.connect(func() -> void: _button_presses += 1)
	_button.grab_focus()


func tear_down() -> void:
	InputKit.release_actions(ALL_ACTIONS)
	if _button != null:
		_button.free()
		_button = null
	if _sampler != null:
		_sampler.free()
		_sampler = null


func test_a_new_context_state_starts_in_the_menu() -> void:
	var changes: Array[int] = []
	_contexts.changed.connect(func(now: InputContextState.Context) -> void: changes.append(now))
	check_eq(_contexts.get_context(), InputContextState.Context.MENU, "context at the start")
	check(not _contexts.is_race(), "not the race context")
	check(not _sampler.is_active(), "the sampler is not active in the menu")
	_contexts.set_context(InputContextState.Context.MENU)
	check_eq(changes.size(), 0, "changed is not emitted for the context that is active")
	_contexts.set_context(InputContextState.Context.RACE)
	check(_contexts.is_race(), "the race context")
	check(_sampler.is_active(), "the sampler is active in the race")
	_contexts.set_context(InputContextState.Context.RACE)
	_contexts.set_context(InputContextState.Context.MENU)
	var expected: Array[int] = [InputContextState.Context.RACE, InputContextState.Context.MENU]
	check_eq(changes, expected, "changed emissions")


func test_in_the_menu_space_presses_the_focused_control_and_no_jump() -> void:
	check(_button.has_focus(), "the control has the focus")
	InputKit.tap(KEY_SPACE)
	check_eq(_button_presses, 1, "presses of the control")
	check_eq(_sampler.pending_presses(&"jump_context"), 0, "kept presses of the contextual jump")
	var frame: InputFrame = _sampler.sample(0)
	check_eq(frame.pressed, 0, "pressed bits of a frame in the menu")
	check_eq(frame.held, 0, "held bits of a frame in the menu")
	# The controller: A is the contextual jump of a race; in the menu it is no jump either.
	# (Whether A presses a control depends on the `ui_accept` events of the run: the map of a
	# script run holds keys only, so nothing is claimed about it here.)
	InputKit.inject(InputKit.button(JOY_BUTTON_A, true))
	InputKit.inject(InputKit.button(JOY_BUTTON_A, false))
	check_eq(_sampler.pending_presses(&"jump_context"), 0, "kept presses after controller A")
	check(not _sampler.handle_event(InputKit.key(KEY_W, true)), "the sampler takes no event")
	check_eq(_sampler.sample(1).pressed, 0, "pressed bits after a jump key in the menu")


func test_in_the_race_space_is_a_jump_and_presses_no_control() -> void:
	_contexts.set_context(InputContextState.Context.RACE)
	check(_button.has_focus(), "the control still has the focus")
	InputKit.tap(KEY_SPACE)
	check_eq(_button_presses, 0, "presses of the control")
	check_eq(_sampler.pending_presses(&"jump_context"), 1, "kept presses of the contextual jump")
	var frame: InputFrame = _sampler.sample(0)
	check_eq(frame.pressed, InputFrame.JUMP_CONTEXT, "pressed bits of the frame")
	InputKit.inject(InputKit.button(JOY_BUTTON_A, true))
	InputKit.inject(InputKit.button(JOY_BUTTON_A, false))
	check_eq(_button_presses, 0, "presses of the control after controller A")
	check_eq(_sampler.sample(1).pressed, InputFrame.JUMP_CONTEXT, "controller A is a jump")
	# A key that belongs to no action of the race still reaches the interface.
	InputKit.tap(KEY_ENTER)
	check_eq(_button_presses, 1, "Enter is no race action and presses the control")


func test_a_change_of_context_forgets_what_was_down_and_kept() -> void:
	_contexts.set_context(InputContextState.Context.RACE)
	InputKit.inject(InputKit.key(KEY_SHIFT, true))
	InputKit.tap(KEY_W)
	check_eq(_sampler.pending_presses(&"jump"), 1, "kept presses before the change")
	_contexts.set_context(InputContextState.Context.MENU)
	check_eq(_sampler.pending_presses(&"jump"), 0, "kept presses in the menu")
	_contexts.set_context(InputContextState.Context.RACE)
	var frame: InputFrame = _sampler.sample(0)
	check_eq(frame.pressed, 0, "a press from before the menu is not played after it")
	check_eq(frame.held, 0, "a key that went down before the menu is not held after it")
