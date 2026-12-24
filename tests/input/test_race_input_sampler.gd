extends "res://tests/harness/suite.gd"
## The input sampler (scripts/input/race_input_sampler.gd): device input to one `InputFrame`
## per tick. L1 of docs/plans/PHASE_01.md section 4.2 with injected events: no press is lost or
## doubled, a press shorter than one tick reaches exactly one frame, two presses inside one
## rendered frame reach two consecutive ticks, and stick noise presses nothing. The events are
## injected through the engine (tests/input/input_kit.gd) and reach the sampler in its `_input`.
## "One rendered frame" is the time between two calls of `sample`: nothing here waits on frames.

const Keys := preload("res://tests/input/input_kit.gd")

const ALL_ACTIONS: Array[StringName] = [
	&"lane_left", &"lane_right", &"jump", &"jump_context", &"slide", &"powerstep", &"boost",
	&"active_card", &"standings", &"options",
]
## The events that 01 "Inputs" gives the eight actions of an `InputFrame` (TD-035).
const FRAME_BINDINGS: int = 21
## Injected axis events of each noise test, one per tick.
const NOISE_TICKS: int = 240

var _sampler: RaceInputSampler = null
var _simulation: SimulationConfig = SimulationConfig.new()
var _tick: int = 100
var _standings: Array[bool] = []
var _options: int = 0


func tear_down() -> void:
	Keys.release_actions(ALL_ACTIONS)
	if _sampler != null:
		_sampler.free()
		_sampler = null


func test_a_press_shorter_than_one_tick_reaches_exactly_one_frame() -> void:
	_start()
	Keys.tap(KEY_A)
	check_eq(_sampler.pending_presses(&"lane_left"), 1, "presses kept after the key went up")
	var first: InputFrame = _next()
	check_eq(first.pressed, InputFrame.LANE_LEFT, "pressed bits of the first tick after it")
	check_eq(first.held, 0, "held bits: the key is up again when the tick is sampled")
	check_eq(first.tick, _tick - 1, "the frame carries the tick it was sampled for")
	for index: int in 5:
		var later: InputFrame = _next()
		check_eq(later.pressed, 0, "pressed bits of later tick %d" % index)
		check_eq(later.held, 0, "held bits of later tick %d" % index)


func test_a_press_waits_for_the_next_tick_however_late_it_is_stepped() -> void:
	# Frames that step no tick sample nothing: the press is kept until a tick uses it.
	_start()
	Keys.inject(Keys.key(KEY_SPACE, true))
	Keys.inject(Keys.key(KEY_SPACE, false))
	check_eq(_sampler.pending_presses(&"jump_context"), 1, "kept across frames without a tick")
	check_eq(_next().pressed, InputFrame.JUMP_CONTEXT, "the tick that is stepped at last")
	check_eq(_sampler.pending_presses(&"jump_context"), 0, "nothing is kept after it was used")


func test_two_presses_inside_one_frame_reach_two_consecutive_ticks() -> void:
	_start()
	Keys.tap(KEY_D)
	Keys.tap(KEY_D)
	check_eq(_sampler.pending_presses(&"lane_right"), 2, "presses kept")
	check_eq(_next().pressed, InputFrame.LANE_RIGHT, "first tick")
	check_eq(_next().pressed, InputFrame.LANE_RIGHT, "second tick")
	check_eq(_next().pressed, 0, "third tick")
	# Three presses and a held key: three edges, and the key counts as down from the first tick.
	Keys.tap(KEY_D)
	Keys.tap(KEY_D)
	Keys.inject(Keys.key(KEY_D, true))
	var pressed_ticks: int = 0
	for index: int in 10:
		var frame: InputFrame = _next()
		pressed_ticks += 1 if frame.has_pressed(InputFrame.LANE_RIGHT) else 0
		check(frame.is_held(InputFrame.LANE_RIGHT), "held in tick %d" % index)
	check_eq(pressed_ticks, 3, "edges of three presses")


func test_no_press_is_doubled_by_a_held_key_or_a_key_echo() -> void:
	_start()
	Keys.inject(Keys.key(KEY_W, true))
	var pressed_ticks: int = 0
	var held_ticks: int = 0
	var ticks: int = _simulation.seconds_to_ticks(1.0)
	for index: int in ticks:
		# The operating system repeats a held key as echo events; some send a second "down".
		Keys.inject(Keys.key(KEY_W, true, true))
		if index % 7 == 0:
			Keys.inject(Keys.key(KEY_W, true))
		var frame: InputFrame = _next()
		pressed_ticks += 1 if frame.has_pressed(InputFrame.JUMP) else 0
		held_ticks += 1 if frame.is_held(InputFrame.JUMP) else 0
	check_eq(pressed_ticks, 1, "ticks with the press edge while the key stayed down")
	check_eq(held_ticks, ticks, "ticks in which the key counts as down")
	Keys.inject(Keys.key(KEY_W, false))
	var after: InputFrame = _next()
	check_eq(after.pressed, 0, "pressed bits after the release")
	check_eq(after.held, 0, "held bits after the release")


func test_a_lane_action_does_not_repeat_unless_the_setting_asks_for_it() -> void:
	_start()
	Keys.inject(Keys.key(KEY_A, true))
	var pressed_ticks: int = 0
	for index: int in _simulation.seconds_to_ticks(3.0):
		pressed_ticks += 1 if _next().has_pressed(InputFrame.LANE_LEFT) else 0
	check_eq(pressed_ticks, 1, "one press, one lane: the repeat is off by default")


func test_the_lane_repeat_follows_its_two_settings() -> void:
	var settings: InputSettings = InputSettings.new()
	settings.lane_repeat_delay_seconds = 0.3
	settings.lane_repeat_interval_seconds = 0.1
	_start(settings)
	var delay: int = _simulation.seconds_to_ticks(settings.lane_repeat_delay_seconds)
	var interval: int = _simulation.seconds_to_ticks(settings.lane_repeat_interval_seconds)
	Keys.inject(Keys.key(KEY_A, true))
	Keys.inject(Keys.key(KEY_S, true))
	var lane_ticks: PackedInt32Array = PackedInt32Array()
	var slide_ticks: PackedInt32Array = PackedInt32Array()
	for index: int in delay + 3 * interval + 1:
		var frame: InputFrame = _next()
		if frame.has_pressed(InputFrame.LANE_LEFT):
			lane_ticks.append(index)
		if frame.has_pressed(InputFrame.SLIDE):
			slide_ticks.append(index)
	check_eq(lane_ticks, PackedInt32Array([0, delay, delay + interval, delay + 2 * interval,
			delay + 3 * interval]), "ticks with a lane press: the first, then the repeats")
	check_eq(slide_ticks, PackedInt32Array([0]), "an action that is no lane action never repeats")
	Keys.inject(Keys.key(KEY_A, false))
	var after_release: int = 0
	for index: int in delay + 2 * interval:
		after_release += 1 if _next().has_pressed(InputFrame.LANE_LEFT) else 0
	check_eq(after_release, 0, "lane presses after the key went up")


func test_axis_noise_inside_the_dead_zone_presses_nothing() -> void:
	_start()
	var dead_zone: float = InputSettings.new().stick_dead_zone
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = 20261224
	var pressed_bits: int = 0
	var held_bits: int = 0
	for index: int in NOISE_TICKS:
		# Noise up to just under the dead zone, to both sides.
		var value: float = generator.randf_range(-0.999, 0.999) * dead_zone
		Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, value))
		var frame: InputFrame = _next()
		pressed_bits |= frame.pressed
		held_bits |= frame.held
	check_eq(pressed_bits, 0, "pressed bits of %d ticks of stick noise" % NOISE_TICKS)
	check_eq(held_bits, 0, "held bits of %d ticks of stick noise" % NOISE_TICKS)
	check_eq(_sampler.pending_presses(&"lane_left") + _sampler.pending_presses(&"lane_right"), 0,
			"presses kept")


func test_axis_noise_around_the_dead_zone_never_repeats_a_lane_press() -> void:
	_start()
	var settings: InputSettings = InputSettings.new()
	var dead_zone: float = settings.stick_dead_zone
	# The player pushes the stick to the dead zone: one press.
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, dead_zone + 0.02))
	check_eq(_next().pressed, InputFrame.LANE_RIGHT, "the push past the dead zone")
	# The stick then trembles around the dead zone: the noise presses nothing.
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = 7
	var noise_presses: int = 0
	var held_ticks: int = 0
	for index: int in NOISE_TICKS:
		Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, dead_zone + generator.randf_range(-0.1, 0.1)))
		var frame: InputFrame = _next()
		noise_presses += 1 if frame.pressed != 0 else 0
		held_ticks += 1 if frame.is_held(InputFrame.LANE_RIGHT) else 0
	check_eq(noise_presses, 0, "lane presses of %d ticks of noise around the dead zone"
			% NOISE_TICKS)
	check_eq(held_ticks, NOISE_TICKS, "the direction stays down above the release level")
	# Back to the centre and out again is a second press.
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, settings.stick_release_level() - 0.01))
	check_eq(_next().held, 0, "below the release level the direction is up")
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, dead_zone))
	check_eq(_next().pressed, InputFrame.LANE_RIGHT, "a second push presses again")
	# A flick from one side to the other presses the other lane once.
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, -1.0))
	var flick: InputFrame = _next()
	check_eq(flick.pressed, InputFrame.LANE_LEFT, "the flick to the left")
	check_eq(flick.held, InputFrame.LANE_LEFT, "only the left direction is down after it")


func test_the_dead_zone_is_a_setting() -> void:
	var settings: InputSettings = InputSettings.new()
	settings.stick_dead_zone = 0.8
	settings.stick_release_ratio = 0.5
	_start(settings)
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, 0.7))
	check_eq(_next().pressed, 0, "a deflection of 0.7 with a dead zone of 0.8")
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, 0.85))
	check_eq(_next().pressed, InputFrame.LANE_RIGHT, "a deflection of 0.85")
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, 0.45))
	check_eq(_next().held, InputFrame.LANE_RIGHT, "still down above the release level of 0.4")
	Keys.inject(Keys.axis(JOY_AXIS_LEFT_X, 0.35))
	check_eq(_next().held, 0, "up below the release level")
	check_eq(InputSettings.new().problems(), PackedStringArray(), "problems of the defaults")
	settings.stick_dead_zone = 1.5
	settings.lane_repeat_interval_seconds = 0.0
	check_eq(settings.problems().size(), 2, "problems of a dead zone of 1.5 and an interval of 0")


func test_every_default_binding_sets_the_bit_of_its_action_and_no_other() -> void:
	_start()
	var bindings: int = 0
	for action: StringName in RaceInputSampler.FRAME_ACTIONS:
		var bit: int = RaceInputSampler.FRAME_ACTIONS[action]
		for binding: InputEvent in InputMap.action_get_events(action):
			bindings += 1
			var note: String = "%s by %s" % [action, binding.as_text()]
			Keys.inject(Keys.from_binding(binding, true))
			var down: InputFrame = _next()
			check_eq(down.pressed, bit, "%s: pressed bits" % note)
			check_eq(down.held, bit, "%s: held bits" % note)
			Keys.inject(Keys.from_binding(binding, false))
			var up: InputFrame = _next()
			check_eq(up.pressed, 0, "%s: pressed bits after the release" % note)
			check_eq(up.held, 0, "%s: held bits after the release" % note)
	check_eq(bindings, FRAME_BINDINGS, "bindings of the eight actions that were tried")


func test_actions_pressed_together_share_one_frame() -> void:
	_start()
	Keys.inject(Keys.key(KEY_E, true))
	Keys.inject(Keys.key(KEY_D, true))
	Keys.inject(Keys.button(JOY_BUTTON_A, true))
	var frame: InputFrame = _next()
	var expected: int = InputFrame.POWERSTEP | InputFrame.LANE_RIGHT | InputFrame.JUMP_CONTEXT
	check_eq(frame.pressed, expected, "pressed bits")
	check_eq(frame.held, expected, "held bits")
	Keys.inject(Keys.key(KEY_D, false))
	Keys.inject(Keys.button(JOY_BUTTON_A, false))
	var later: InputFrame = _next()
	check_eq(later.pressed, 0, "pressed bits of the next tick")
	check_eq(later.held, InputFrame.POWERSTEP, "the modifier stays down")


func test_two_sources_of_one_action_are_two_presses_and_one_hold() -> void:
	_start()
	Keys.inject(Keys.key(KEY_A, true))
	Keys.inject(Keys.key(KEY_LEFT, true))
	check_eq(_next().pressed, InputFrame.LANE_LEFT, "first tick")
	check_eq(_next().pressed, InputFrame.LANE_LEFT, "second tick")
	Keys.inject(Keys.key(KEY_A, false))
	var one_left: InputFrame = _next()
	check_eq(one_left.pressed, 0, "letting go of one of two keys presses nothing")
	check_eq(one_left.held, InputFrame.LANE_LEFT, "the action stays down while one key is down")
	Keys.inject(Keys.key(KEY_LEFT, false))
	check_eq(_next().held, 0, "both keys up")


func test_standings_and_options_never_set_a_bit_and_leave_as_signals() -> void:
	_start()
	var seen_pressed: int = 0
	var seen_held: int = 0
	for action: StringName in [&"standings", &"options"]:
		for binding: InputEvent in InputMap.action_get_events(action):
			Keys.inject(Keys.from_binding(binding, true))
			var down: InputFrame = _next()
			seen_pressed |= down.pressed
			seen_held |= down.held
			Keys.inject(Keys.from_binding(binding, false))
			var up: InputFrame = _next()
			seen_pressed |= up.pressed
			seen_held |= up.held
	check_eq(seen_pressed, 0, "pressed bits while Tab, Y, Esc and Menu were used")
	check_eq(seen_held, 0, "held bits while Tab, Y, Esc and Menu were used")
	check_eq(_standings, [true, false, true, false] as Array[bool],
			"standings_changed: shown and hidden once per binding")
	check_eq(_options, 2, "options_requested emissions: one per binding")
	check_eq(_sampler.pending_presses(&"standings"), 0, "presses kept for standings")
	check_eq(_sampler.pending_presses(&"options"), 0, "presses kept for options")
	for action: StringName in [&"standings", &"options"]:
		check(not RaceInputSampler.FRAME_ACTIONS.has(action), "%s has no InputFrame bit" % action)


func test_the_sampler_marks_its_events_as_handled_and_leaves_the_others() -> void:
	_start()
	check(_sampler.handle_event(Keys.key(KEY_SPACE, true)), "Space belongs to the sampler")
	check(_sampler.handle_event(Keys.key(KEY_SPACE, true, true)), "so does its echo")
	check(not _sampler.handle_event(Keys.key(KEY_F5, true)), "F5 does not")
	check(not _sampler.handle_event(Keys.button(JOY_BUTTON_RIGHT_STICK, true)),
			"a button without an action does not")
	check(not _sampler.handle_event(Keys.axis(JOY_AXIS_RIGHT_Y, 1.0)),
			"an axis without an action does not")
	check(_sampler.handle_event(Keys.axis(JOY_AXIS_LEFT_X, 0.1)),
			"the lane axis belongs to the sampler at every deflection")
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	check(not _sampler.handle_event(motion), "the mouse does not")


func test_losing_the_window_focus_lets_go_of_everything() -> void:
	_start()
	Keys.inject(Keys.key(KEY_SHIFT, true))
	Keys.inject(Keys.key(KEY_TAB, true))
	Keys.tap(KEY_A)
	_sampler.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var frame: InputFrame = _next()
	check_eq(frame.pressed, 0, "pressed bits after the focus was lost")
	check_eq(frame.held, 0, "held bits after the focus was lost")
	check_eq(_standings, [true, false] as Array[bool], "the standings are hidden again")


func test_write_frame_puts_the_frame_at_the_place_of_the_slot() -> void:
	_start()
	Keys.tap(KEY_S)
	var inputs: Array[InputFrame] = []
	_sampler.write_frame(42, 2, inputs)
	check_eq(inputs.size(), 3, "the list grew to the slot")
	check_null(inputs[0], "no frame for slot 0")
	check_null(inputs[1], "no frame for slot 1")
	if check_not_null(inputs[2], "the frame of slot 2"):
		check_eq(inputs[2].tick, 42, "its tick")
		check_eq(inputs[2].pressed, InputFrame.SLIDE, "its pressed bits")


func _start(settings: InputSettings = null) -> void:
	_sampler = RaceInputSampler.new()
	_sampler.configure(settings, _simulation, null)
	_sampler.standings_changed.connect(_on_standings_changed)
	_sampler.options_requested.connect(_on_options_requested)
	scene_tree().root.add_child(_sampler)


## The frame of the next tick.
func _next() -> InputFrame:
	var frame: InputFrame = _sampler.sample(_tick)
	_tick += 1
	return frame


func _on_standings_changed(shown: bool) -> void:
	_standings.append(shown)


func _on_options_requested() -> void:
	_options += 1
