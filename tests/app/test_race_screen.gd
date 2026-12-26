extends "res://tests/harness/suite.gd"
## The race screen (scenes/race/race_screen.tscn with scripts/app/race_screen.gd) inside the
## real application shell, and L2 of docs/plans/PHASE_01.md section 4.2 on it: a press is in
## the `InputFrame` of the first tick stepped after the frame that received it, and the lane
## change, jump or slide starts in that tick; the menu context produces no action; standings
## and options never set a bit.
##
## Events are injected the way a device sends them (tests/input/input_kit.gd). The driver is
## advanced by the test, one tick per call and with no wall clock: no test waits on a frame.
## Tick counts come from `SimulationConfig` and from the state; none is written here.

const InputKit := preload("res://tests/input/input_kit.gd")
const RaceKit := preload("res://tests/race/race_kit.gd")

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SCRIPT_PATH: String = "res://resources/maps/greybox_scripts/clean_01.tres"
## Race time before a press: the racer is on its way and far from the first hazard.
const RUN_UP_SECONDS: float = 0.5
const ALL_ACTIONS: Array[StringName] = [
	&"lane_left", &"lane_right", &"jump", &"jump_context", &"slide", &"powerstep", &"boost",
	&"active_card", &"standings", &"options",
]

var _shell: GameManager = null
var _screen: RaceScreen = null
var _driver: SimulationDriver = null
var _config: SimulationConfig = null
var _started: PackedInt32Array = PackedInt32Array()
var _ended: PackedInt32Array = PackedInt32Array()


func set_up() -> void:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	_shell = scene.instantiate() as GameManager
	_shell.user_args = UserArgs.new()
	_shell.embedded = true
	_shell.debug_build_check = func() -> bool: return false
	scene_tree().root.add_child(_shell)
	_screen = _shell.get_race_screen()
	_driver = _screen.get_driver()
	_driver.auto_advance = false
	_config = _screen.get_simulation_config()
	_screen.race_started.connect(func(number: int) -> void: _started.append(number))
	_screen.race_ended.connect(func(number: int) -> void: _ended.append(number))


func tear_down() -> void:
	InputKit.release_actions(ALL_ACTIONS)
	if _shell != null:
		_shell.free()
		_shell = null


## KI-064 (task 02-flow-hud-feedback): the shell loads the FLOW data file once, and the playable
## race and the scripted runs take that copy.
func test_the_races_take_the_flow_data_file() -> void:
	var context: AppContext = _shell.get_context()
	if not check_not_null(context.flow_config, "the shell loads the FLOW tunables"):
		return
	check_eq(context.flow_config.resource_path, GameManager.FLOW_CONFIG_PATH, "from the data file")
	check_eq(_screen.start_local_race(), OK, "the playable race starts")
	check(_screen.get_setup().flow == context.flow_config, "the playable race takes it")
	var recording: RaceInputScript = load(
			"res://resources/maps/greybox_scripts/clean_01.tres") as RaceInputScript
	check(ScriptedRaceRuns.setup_for(recording, context).flow == context.flow_config,
			"a scripted run takes it")


## Task 02-flow-hud-feedback: the screen hands the FLOW state of its racer to the camera (the
## widening of an Overdrive) and to the HUD (speed lines, the flash), a confirmed hit of its racer
## to the camera shake, the reduced flags to the camera, the effects and the HUD, and a rival
## outside the view to the offscreen indicators. FLOW and the place of the rival are set through
## a restore of the race (test entry point); the hit is a real one, in the start lane.
func test_the_screen_hands_the_feedback_of_phase_02_to_the_camera_and_the_hud() -> void:
	var context: AppContext = _shell.get_context()
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = RaceScreen.LOCAL_MATCH_ID
	race_setup.race_id = _screen.get_race_number() + 1
	race_setup.race_seed = RaceScreen.LOCAL_RACE_SEED
	race_setup.first_event_id = _screen.get_event_bus().last_event_id() + 1
	race_setup.config = context.simulation_config
	race_setup.movement = context.movement_config
	race_setup.course = context.course
	race_setup.flow = context.flow_config
	race_setup.racer_slots = PackedInt32Array([0, 1])
	if not check_eq(_screen.start_race(race_setup), OK, "a race of two racers starts"):
		return
	var hits: PackedInt32Array = PackedInt32Array()
	_screen.get_event_bus().event_confirmed.connect(func(event: RaceEvent) -> void:
			if event.type == RaceEvents.HIT and event.actor_slot == 0:
				hits.append(event.tick))
	_run_up()
	var tick: float = _config.tick_seconds()
	_screen.refresh_view(tick)
	var hud: RaceHud = _screen.get_hud()
	var markers: HudOffscreenMarkers = hud.get_markers()
	check_eq(markers.get_shown_markers().size(), 0, "the rival beside the racer is in the view")
	# The rival 25 m back: behind the camera, so its indicator stands on the bottom edge.
	var simulation: RaceSimulation = _driver.get_simulation()
	var state: RaceState = RaceKit.read_state(simulation)
	state.racer_of_slot(1).motion.s -= 25.0
	state.racer_of_slot(0).flow.meter = 100
	check_eq(RaceKit.write_state(simulation, state), OK, "restore with the rival back and 100 FLOW")
	InputKit.inject(InputKit.key(KEY_SHIFT, true))
	_step_ticks(1)
	InputKit.inject(InputKit.key(KEY_SHIFT, false))
	_step_ticks(1)
	_screen.refresh_view(tick)
	var shown: Array[HudOffscreenMarker] = markers.get_shown_markers()
	if check_eq(shown.size(), 1, "one indicator for the rival behind"):
		check(shown[0].get_fill() == hud.get_roster().color_of(1), "in the colour of its athlete")
		check(shown[0].get_center().y > 0.8 * markers.size.y and shown[0].get_direction().y > 0.0,
				"on the bottom edge, pointing down: %s" % shown[0].get_center())
	var overlay: HudBoostOverlay = hud.get_boost_overlay()
	check(_motion_flow().boost.kind == BoostState.Kind.OVERDRIVE, "the press started an Overdrive")
	check(overlay.is_running() and overlay.get_flash().visible, "speed lines and the flash run")
	var camera: FollowCamera = _screen.get_camera()
	var config: FollowCameraConfig = camera.get_config()
	for index: int in _config.seconds_to_ticks(1.2):
		_step_ticks(1)
		_screen.refresh_view(tick)
	check(camera.fov > config.vertical_fov_degrees + 0.9 * config.overdrive_fov_degrees
			and camera.fov <= config.vertical_fov_degrees + config.overdrive_fov_degrees + 0.000001,
			"the Overdrive widens the view to %.4f degrees" % camera.fov)
	check(not overlay.get_flash().visible, "the flash is brief")
	# On along the start lane to its first hazard: a real hit shakes the camera.
	var limit: int = _config.seconds_to_ticks(20.0)
	while hits.is_empty() and limit > 0:
		limit -= _step_ticks(1)
	if not check(not hits.is_empty(), "the racer hits the hazard of its lane"):
		return
	_step_ticks(2)
	_screen.refresh_view(tick)
	# Task 02-flow-audio-cues: the screen made the AudioManager, which heard the confirmed events of
	# its bus: the Overdrive and the hit of the local racer each began their cue.
	var audio: AudioManager = _screen.get_audio()
	if check(audio != null and audio.get_parent() == _screen, "the screen holds the audio"):
		check_eq(audio.get_voice_cap(), AudioCueSet.load_default().voice_cap, "voices of the audio")
		check_eq(audio.get_count_of("overdrive"), 1, "the Overdrive cue")
		check_eq(audio.get_count_of("hit"), hits.size(), "a cue for each hit of the racer")
	var model: FollowCameraModel = camera.get_model()
	check(model.get_shake_offset() != Vector2.ZERO, "the hit shakes the camera")
	context.reduced_effects = true
	_screen.refresh_view(tick)
	check(model.get_shake_offset() == Vector2.ZERO and camera.reduced_effects,
			"no shake with reduced effects")
	check(overlay.is_reduced() and not overlay.is_running(), "no speed lines with reduced effects")
	check(_screen.get_effects().is_reduced_effects(), "the effects are reduced")
	context.reduced_effects = false
	context.reduced_motion = true
	_screen.refresh_view(tick)
	check(model.get_shake_offset() == Vector2.ZERO and overlay.is_reduced()
			and _screen.get_effects().is_reduced_effects(), "reduced motion takes them away too")


func test_a_lane_press_is_in_the_frame_of_the_next_tick_and_the_change_starts_in_it() -> void:
	_run_up()
	var lane: int = _motion().lane_to
	check(not _motion().is_changing_lane(), "the racer runs in its lane before the press")
	var frame: InputFrame = _press_and_step(InputKit.key(KEY_A, true))
	check_eq(frame.pressed, InputFrame.LANE_LEFT, "pressed bits of the frame")
	check(_motion().is_changing_lane(), "the lane change has started in that tick")
	check_eq(_motion().lane_from, lane, "lane that the racer leaves")
	check_eq(_motion().lane_to, lane - 1, "lane to the left")
	check_eq(_motion().lane_change_ticks_done, 1, "ticks of the lane change")
	check_eq(_next_frame().pressed, 0, "the press is in one frame only")
	# The other side, on the controller: the D-pad.
	_step_ticks(_screen.get_simulation().get_params().lane_change_ticks)
	check(not _motion().is_changing_lane(), "the lane change is over")
	frame = _press_and_step(InputKit.button(JOY_BUTTON_DPAD_RIGHT, true))
	check_eq(frame.pressed, InputFrame.LANE_RIGHT, "pressed bits of the frame (D-pad right)")
	check_eq(_motion().lane_to, lane, "lane to the right")
	check(_motion().is_changing_lane(), "the lane change to the right has started")


func test_a_jump_press_is_in_the_frame_of_the_next_tick_and_the_jump_starts_in_it() -> void:
	_run_up()
	check_eq(_motion().mode, MotionState.Mode.GROUNDED, "mode before the press")
	var frame: InputFrame = _press_and_step(InputKit.key(KEY_W, true))
	check_eq(frame.pressed, InputFrame.JUMP, "pressed bits of the frame")
	check_eq(_motion().mode, MotionState.Mode.AIRBORNE, "the jump has started in that tick")
	check(_motion().height > 0.0, "the racer has left the ground")


func test_the_contextual_jump_and_the_slide_start_in_the_tick_of_their_press() -> void:
	_run_up()
	var frame: InputFrame = _press_and_step(InputKit.key(KEY_S, true))
	check_eq(frame.pressed, InputFrame.SLIDE, "pressed bits of the frame (S)")
	check_eq(_motion().mode, MotionState.Mode.SLIDING, "the slide has started in that tick")
	check(_motion().low_profile, "the racer is low")
	InputKit.inject(InputKit.key(KEY_S, false))
	_step_ticks(_screen.get_simulation().get_params().slide_ticks + 1)
	check_eq(_motion().mode, MotionState.Mode.GROUNDED, "the slide is over")
	frame = _press_and_step(InputKit.key(KEY_SPACE, true))
	check_eq(frame.pressed, InputFrame.JUMP_CONTEXT, "pressed bits of the frame (Space)")
	check_eq(_motion().mode, MotionState.Mode.AIRBORNE, "Space starts a jump in that tick")


func test_a_press_between_two_frames_waits_for_the_next_tick_and_no_longer() -> void:
	_run_up()
	# A frame that is shorter than a tick steps nothing: the press is kept, not lost.
	InputKit.tap(KEY_W)
	check_eq(_driver.advance(0.25 * _config.tick_seconds()), 0, "ticks of a quarter-tick frame")
	check_eq(_screen.get_sampler().pending_presses(&"jump"), 1, "the press is kept")
	check_eq(_motion().mode, MotionState.Mode.GROUNDED, "nothing has moved yet")
	var tick: int = _driver.get_simulation().get_tick()
	check_eq(_driver.advance(0.75 * _config.tick_seconds()), 1, "ticks of the frame after it")
	var frame: InputFrame = _driver.get_tick_inputs()[_screen.get_racer_slot()]
	check_eq(frame.tick, tick, "the frame is the one of the first tick stepped")
	check_eq(frame.pressed, InputFrame.JUMP, "pressed bits of that frame")
	check_eq(frame.held, 0, "the key was up again when the tick was sampled")
	check_eq(_motion().mode, MotionState.Mode.AIRBORNE, "the jump has started in that tick")


func test_the_menu_context_produces_no_action() -> void:
	_run_up()
	_shell.get_context().input_contexts.set_context(InputContextState.Context.MENU)
	for code: Key in [KEY_W, KEY_A, KEY_S, KEY_SPACE, KEY_SHIFT, KEY_E, KEY_Q]:
		InputKit.inject(InputKit.key(code, true))
	InputKit.inject(InputKit.button(JOY_BUTTON_A, true))
	var frame: InputFrame = _next_frame()
	check_eq(frame.pressed, 0, "pressed bits in the menu context")
	check_eq(frame.held, 0, "held bits in the menu context")
	check_eq(_motion().mode, MotionState.Mode.GROUNDED, "no jump and no slide")
	check(not _motion().is_changing_lane(), "no lane change")
	# Back in the race the keys that went down in the menu still press nothing.
	_shell.get_context().input_contexts.set_context(InputContextState.Context.RACE)
	frame = _next_frame()
	check_eq(frame.pressed, 0, "pressed bits after the menu")
	check_eq(frame.held, 0, "held bits after the menu")


func test_standings_and_options_never_set_a_bit_of_the_frame() -> void:
	_run_up()
	var shown: Array[bool] = []
	var requests: Array[int] = []
	_screen.get_sampler().standings_changed.connect(func(on: bool) -> void: shown.append(on))
	_screen.get_sampler().options_requested.connect(func() -> void: requests.append(1))
	InputKit.inject(InputKit.key(KEY_TAB, true))
	InputKit.inject(InputKit.key(KEY_ESCAPE, true))
	InputKit.inject(InputKit.button(JOY_BUTTON_Y, true))
	InputKit.inject(InputKit.button(JOY_BUTTON_START, true))
	var frame: InputFrame = _next_frame()
	check_eq(frame.pressed, 0, "pressed bits")
	check_eq(frame.held, 0, "held bits")
	check_eq(shown.size(), 1, "standings_changed emissions: one for two sources")
	check(shown.size() == 1 and shown[0], "the standings action left as a signal")
	check_eq(requests.size(), 2, "the options action left as a signal, once per press")
	check_eq(_motion().mode, MotionState.Mode.GROUNDED, "the racer runs on")


func test_the_racer_and_the_camera_are_drawn_between_the_last_two_ticks() -> void:
	_run_up()
	var hash_before: int = _driver.get_simulation().state_hash()
	check_eq(_driver.advance(1.5 * _config.tick_seconds()), 1, "ticks of a frame of 1.5 ticks")
	check_near(_driver.get_interpolation_fraction(), 0.5, 0.000001, "fraction")
	var hash_stepped: int = _driver.get_simulation().state_hash()
	check_ne(hash_stepped, hash_before, "the tick changed the state")
	_screen.refresh_view()
	var before: MotionState = _driver.get_previous_state().racer_of_slot(0).motion
	var now: MotionState = _driver.get_current_state().racer_of_slot(0).motion
	check(now.s > before.s, "the racer moved in the tick")
	var racer: RacerStandIn = _screen.get_racer()
	check_near(racer.get_drawn_s(), 0.5 * (before.s + now.s), 0.000001, "drawn half-way (s)")
	var course: RaceCourse = _screen.get_course()
	var wanted: Vector3 = course.to_world(0, racer.get_drawn_s(), racer.get_drawn_lateral(),
			racer.get_drawn_height())
	check(racer.global_position.is_equal_approx(wanted), "the racer stands where the centreline"
			+ " function puts it: %s, wanted %s" % [racer.global_position, wanted])
	# The racer of the screen is the temporary rigged racer of task 01-placeholder-racer-rig:
	# the model is drawn, in the colour of the slot, and it runs.
	var visual: RacerVisual = _screen.get_racer_visual()
	check(visual == racer, "get_racer and get_racer_visual give the one racer")
	check(visual.is_model_shown(), "the model is drawn; problems: %s"
			% ", ".join(visual.get_model_problems()))
	check_eq(visual.get_variant(), _screen.get_racer_slot(), "colour variant of the slot")
	check_eq(visual.get_drawn_clip(), RacerClipSelector.RUN, "clip of the running racer")
	var camera: FollowCamera = _screen.get_camera()
	check(camera.current, "the follow camera is the current camera")
	check(camera.get_config() == _shell.get_context().camera_config,
			"the camera has the tunables of the context")
	# The racer runs straight in the middle lane: the camera is at rest behind and above it.
	var config: FollowCameraConfig = camera.get_config()
	var behind: Vector3 = course.to_world(0, racer.get_drawn_s() - config.distance_behind_m,
			racer.get_drawn_lateral() * config.lateral_follow_share, config.height_above_m)
	check(camera.global_position.is_equal_approx(behind), "the camera stands behind the racer:"
			+ " %s, wanted %s" % [camera.global_position, behind])
	check_near(camera.fov, config.vertical_fov_degrees, 0.000001, "field of view of the node")
	# Drawing reads the state and writes none of it (layer rule R6).
	check_eq(_driver.get_simulation().state_hash(), hash_stepped, "state hash after drawing")


func test_the_camera_runs_on_the_interval_that_the_owner_of_the_driver_hands_over() -> void:
	_run_up()
	_screen.refresh_view(_config.tick_seconds())
	var camera: FollowCamera = _screen.get_camera()
	var model: FollowCameraModel = camera.get_model()
	check_near(model.get_camera_lateral(), 0.0, 0.000001, "at rest behind the middle lane")
	# A lane change: the racer moves at once, the camera follows smoothly and only with time.
	InputKit.inject(InputKit.key(KEY_D, true))
	var ticks: int = _screen.get_simulation().get_params().lane_change_ticks
	for index: int in ticks:
		_driver.advance(_config.tick_seconds())
		_screen.refresh_view(_config.tick_seconds())
		check(not model.was_cut(), "a lane change is no cut (tick %d)" % index)
	var target: float = _motion().lateral * camera.get_config().lateral_follow_share
	check(_motion().lateral > 2.0, "the racer is in the next lane: %s" % _motion().lateral)
	check(model.get_camera_lateral() > 0.2 and model.get_camera_lateral() < target,
			"the camera is on its way: %s of %s" % [model.get_camera_lateral(), target])
	var on_the_way: Transform3D = camera.global_transform
	# A frame without time, as `_process` gives it while the test owns the driver: nothing moves.
	_screen.refresh_view()
	_screen.refresh_view(0.0)
	check(camera.global_transform.is_equal_approx(on_the_way), "a frame without time moves nothing")
	for index: int in _config.seconds_to_ticks(0.5):
		_driver.advance(_config.tick_seconds())
		_screen.refresh_view(_config.tick_seconds())
	check_near(model.get_camera_lateral(), target, 0.02, "settled half a second later")
	# The preference of the context reaches the camera with the next frame.
	check(not camera.reduced_motion, "reduced motion is off by default")
	_shell.get_context().reduced_motion = true
	_screen.refresh_view()
	check(camera.reduced_motion and model.reduced_motion, "reduced motion reaches the model")
	# A new race starts with a cut: the camera does not glide over from the race before.
	check_eq(_screen.start_local_race(), OK, "start of the next race")
	check(model.was_cut(), "the first frame of a race is a cut")
	check_near(model.get_camera_lateral(), 0.0, 0.000001, "at rest behind the start lane")


func test_the_screen_shows_the_hud_of_its_race_from_its_first_tick() -> void:
	# Texts and values of the HUD are tested in tests/ui; here: the screen shows its race.
	_screen.refresh_view()
	var hud: RaceHud = _screen.get_hud()
	if not check_not_null(hud, "the screen has a HUD"):
		return
	check(hud.is_visible_in_tree(), "the HUD is shown")
	check_eq(_screen.get_countdown_text(), "3", "countdown text of the screen at its first tick")
	check_eq(_screen.get_result_text(), "", "no result at its first tick")
	check_eq(hud.get_rank_panel().get_rank_text(), "1ST / 1", "rank of the one racer")
	check_eq(hud.get_race_panel().get_race_text(), "RACE 1", "race label of the first race")
	check_eq(hud.get_race_panel().get_time_text(), "00:00.000", "time in the countdown")
	check_eq(hud.get_speed_panel().get_speed_text(), "000", "speed in the countdown")
	_run_up()
	_screen.refresh_view()
	check_eq(hud.get_speed_panel().get_speed_text(), HudFormat.speed_text(HudFormat.kmh(
			_motion().forward_speed), hud.get_config().speed_digits), "speed of the racer")
	check_eq(hud.get_race_panel().get_time_text(), HudFormat.time_text(
			_driver.get_current_state().tick - _driver.get_current_state().start_tick,
			_config.ticks_per_second), "time of the race")


func test_a_finished_race_restarts_from_the_button_without_a_new_node() -> void:
	# The race of a recorded script, so that the finish is reached in a known way.
	var recording: RaceInputScript = load(SCRIPT_PATH) as RaceInputScript
	if not check_not_null(recording, "the recorded script loads"):
		return
	var race_setup: RaceSetup = ScriptedRaceRuns.setup_for(recording, _shell.get_context())
	check_eq(_screen.start_race(race_setup, recording), OK, "start of the scripted race")
	check_eq(_started, PackedInt32Array([2]), "race_started since the test began")
	var nodes_at_start: int = scene_tree().get_node_count()
	var limit: int = (_driver.get_simulation().get_start_tick()
			+ _driver.get_simulation().get_limit_ticks())
	var stepped: int = 0
	while _driver.is_running() and stepped < limit:
		stepped += _driver.advance(_config.tick_seconds())
	check(not _driver.is_running(), "the race has ended after %d ticks" % stepped)
	check_eq(_ended, PackedInt32Array(), "race_ended waits for the frame that draws the end")
	_screen.refresh_view()
	_screen.refresh_view()
	check_eq(_ended, PackedInt32Array([2]), "race_ended, once")
	check(_screen.is_race_over(), "the race is over")
	check_eq(_screen.get_countdown_text(), "", "no countdown after the race")
	var end: HudEndPanel = _screen.get_hud().get_end_panel()
	check(end.visible, "the end of the race is shown")
	check_eq(end.get_title_text(), "FINISH", "title after the race")
	check(RegEx.create_from_string("^\\d\\d:\\d\\d\\.\\d\\d\\d$").search(end.get_time_text())
			!= null, "the finish time is shown: %s" % end.get_time_text())
	check_eq(_screen.get_hud().get_race_panel().get_time_text(), end.get_time_text(),
			"the time of the HUD stopped at the finish time")
	var contexts: InputContextState = _shell.get_context().input_contexts
	check(not contexts.is_race(), "the menu context is active after the finish")
	var button: Button = _screen.get_restart_button()
	check(button.visible, "the restart button is shown")
	check(button.has_focus(), "the restart button has the focus")
	check_eq(scene_tree().get_node_count(), nodes_at_start, "nodes at the end of the race")
	# Space is the contextual jump in a race. In the menu it presses the button and nothing else.
	InputKit.tap(KEY_SPACE)
	check_eq(_started, PackedInt32Array([2, 3]), "Space on the focused button starts a race")
	check_eq(_screen.get_race_number(), 3, "races started on this screen")
	check(contexts.is_race(), "the race context is active again")
	check(not button.visible, "the restart button is hidden again")
	check(_driver.is_running(), "the next race is running")
	check_eq(_driver.get_current_state().tick, 0, "the next race starts at its first tick")
	check_eq(_driver.get_current_state().race_id, 3, "race id of the next race")
	check_eq(_screen.get_sampler().pending_presses(&"jump_context"), 0,
			"the press of the button is no jump of the next race")
	var frame: InputFrame = _next_frame()
	check_eq(frame.pressed, 0, "pressed bits of the first tick of the next race")
	check_eq(frame.held, 0, "held bits of the first tick of the next race")
	check_eq(scene_tree().get_node_count(), nodes_at_start, "nodes after the restart")
	check_eq(_ended, PackedInt32Array([2]), "race_ended is not repeated")


func test_a_set_up_that_is_refused_leaves_the_race_as_it_was() -> void:
	_step_ticks(3)
	var broken: RaceSetup = RaceSetup.new()
	check_ne(_screen.start_race(broken), OK, "a set-up without data is refused")
	take_engine_errors()
	check_eq(_screen.get_race_number(), 1, "races started")
	check_eq(_started, PackedInt32Array(), "race_started since the test began")
	check(_driver.is_running(), "the race before runs on")
	check_eq(_driver.get_current_state().tick, 3, "tick of the race before")


## Steps the countdown and `RUN_UP_SECONDS` of the race.
func _run_up() -> void:
	var ticks: int = (_driver.get_simulation().get_start_tick()
			+ _config.seconds_to_ticks(RUN_UP_SECONDS))
	check_eq(_step_ticks(ticks), ticks, "ticks of the countdown and the run-up")
	check_eq(_driver.get_current_state().phase, RaceState.Phase.RACING, "phase after the run-up")


## Advances the driver by frames of exactly one tick. Returns the ticks that were stepped.
func _step_ticks(count: int) -> int:
	var stepped: int = 0
	for index: int in count:
		stepped += _driver.advance(_config.tick_seconds())
	return stepped


## Steps one tick and returns the input frame that the tick got for the racer of the screen.
func _next_frame() -> InputFrame:
	var tick: int = _driver.get_simulation().get_tick()
	check_eq(_driver.advance(_config.tick_seconds()), 1, "ticks of one frame")
	var inputs: Array[InputFrame] = _driver.get_tick_inputs()
	var slot: int = _screen.get_racer_slot()
	if not check(slot < inputs.size() and inputs[slot] != null, "the tick got an input frame"):
		return InputFrame.new()
	check_eq(inputs[slot].tick, tick, "the frame belongs to the tick that was stepped")
	return inputs[slot]


## Injects an event and steps the first tick after it.
func _press_and_step(event: InputEvent) -> InputFrame:
	InputKit.inject(event)
	return _next_frame()


func _motion() -> MotionState:
	return _driver.get_current_state().racer_of_slot(_screen.get_racer_slot()).motion


func _motion_flow() -> FlowComponent:
	return _driver.get_current_state().racer_of_slot(_screen.get_racer_slot()).flow
