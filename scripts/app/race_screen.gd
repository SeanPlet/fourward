class_name RaceScreen
extends Node3D
## The race screen of the greybox race (scenes/race/race_screen.tscn; docs/plans/PHASE_01.md
## section 4.4). It draws the course and the temporary rigged racer (`RacerVisual`, task
## `01-placeholder-racer-rig`) from simulation state and sends inputs; it never writes
## simulation state (R6). Its script lives in scripts/app because scripts/race is a simulation
## folder and holds no node script (docs/ARCHITECTURE.md section 1.4).
##
## The screen owns the input sampler and the simulation driver of its race. One rendered
## frame: the driver advances first (it has the lower process priority), then `refresh_view`
## draws the racer, the camera and the moving proxies between the states of the last two
## ticks. The frame time moves the race in the driver alone; the screen hands the frame
## interval to the follow camera, whose smoothing needs it and which writes no state (R6).
##
## A race is restarted without a new process: `start_race` takes a new `RaceSimulation` and
## reuses every node, so the node count does not grow from race to race.
## Temporary: the placeholder racer is replaced by the four athletes of Phase 07; the countdown
## text and the restart button are replaced by task `01-hud-shell`.

## Emitted when a race has started, and in the first `refresh_view` after its last tick.
signal race_started(race_number: int)
signal race_ended(race_number: int)

## The match, the racer slot and the seed of the playable race. Phase 01 draws from no random
## stream, and matches come with Phase 05.
const LOCAL_MATCH_ID: int = 1
const LOCAL_SLOT: int = 0
const LOCAL_RACE_SEED: int = 20261224
## The driver processes before the screen and its other children.
const DRIVER_PRIORITY: int = -10
## How long "GO" stays after the countdown, in seconds of race time.
const GO_SECONDS: float = 1.0
const TEXT_GO: String = "GO"
const TEXT_FINISH: String = "FINISH"
const TEXT_TIME_LIMIT: String = "TIME LIMIT"
const TEXT_RESTART: String = "RESTART"

## The typed context of the shell. Set before the screen enters the tree.
var context: AppContext = null
## False: the screen shows no restart button after a race (the scripted runs start the next
## race themselves).
var offer_restart: bool = true

var _visuals: CourseVisuals = null
var _racer: RacerVisual = null
var _camera: FollowCamera = null
var _sampler: RaceInputSampler = null
var _driver: SimulationDriver = null
var _countdown: Label = null
var _result: Label = null
var _restart: Button = null
var _simulation: RaceSimulation = null
var _setup: RaceSetup = null
var _bus: RaceEventBus = RaceEventBus.new()
var _player: InputScriptPlayer = null
var _slot: int = LOCAL_SLOT
var _race_number: int = 0
var _race_over: bool = true
var _end_pending: bool = false


func _ready() -> void:
	if context == null:
		push_error("RaceScreen: the shell must set the context before the screen enters the tree")
		return
	_visuals = CourseVisuals.new()
	_visuals.name = "CourseVisuals"
	add_child(_visuals)
	_visuals.build(context.course, context.simulation_config)
	_racer = RacerVisual.new()
	_racer.name = "Racer"
	add_child(_racer)
	_camera = FollowCamera.new()
	_camera.name = "Camera"
	_camera.configure(context.camera_config, context.course)
	add_child(_camera)
	_camera.current = true
	_add_light_and_sky()
	_sampler = RaceInputSampler.new()
	_sampler.name = "InputSampler"
	add_child(_sampler)
	_sampler.configure(context.input_settings, context.simulation_config,
			context.input_contexts)
	_driver = SimulationDriver.new()
	_driver.name = "SimulationDriver"
	_driver.process_priority = DRIVER_PRIORITY
	add_child(_driver)
	_driver.tick_completed.connect(_on_tick_completed)
	_add_overlay()


func _process(delta: float) -> void:
	# While an owner advances the driver itself, the frame time of the engine moves nothing:
	# that owner hands its own interval to `refresh_view`.
	refresh_view(delta if _driver != null and _driver.auto_advance else 0.0)


## Starts the playable race: the local racer in slot 0, driven by the input sampler. The race
## id counts up and the event ids go on where the race before stopped (07).
func start_local_race() -> Error:
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = LOCAL_MATCH_ID
	race_setup.race_id = _race_number + 1
	race_setup.race_seed = LOCAL_RACE_SEED
	race_setup.first_event_id = _bus.last_event_id() + 1
	race_setup.config = context.simulation_config
	race_setup.movement = context.movement_config
	race_setup.course = context.course
	race_setup.racer_slots = PackedInt32Array([LOCAL_SLOT])
	return start_race(race_setup)


## Starts a race from a set-up. With `recording` the racer of that script is shown and driven
## by the script, tick by tick; without it the first racer of the set-up is driven by the
## input sampler. Returns the error of `RaceSimulation.setup`; the race before then stays.
func start_race(race_setup: RaceSetup, recording: RaceInputScript = null) -> Error:
	var simulation: RaceSimulation = RaceSimulation.new()
	var error: Error = simulation.setup(race_setup)
	if error != OK:
		return error
	_simulation = simulation
	_setup = race_setup
	_player = null
	_slot = race_setup.racer_slots[0]
	if recording != null:
		_player = InputScriptPlayer.new(recording, race_setup.config, simulation.get_start_tick())
		_slot = recording.slot
	# One bus serves the races whose event ids go on; a set-up that starts again gets a new one.
	if race_setup.first_event_id <= _bus.last_event_id():
		_bus = RaceEventBus.new()
	_race_number += 1
	_race_over = false
	_end_pending = false
	_racer.configure(simulation.get_params())
	_racer.set_variant(_slot)
	_camera.reset()
	_sampler.release_all()
	_driver.start(simulation, race_setup.config, _provide_inputs, _bus)
	_restart.visible = false
	context.input_contexts.set_context(InputContextState.Context.RACE)
	refresh_view()
	race_started.emit(_race_number)
	return OK


## Draws the frame: the racer between the states of the last two ticks, the camera behind it,
## the moving proxies at the same moment, and the texts. `_process` calls it once per frame,
## after the driver; an owner that advances the driver itself calls it after `advance`, with
## the interval that it advanced by. `frame_seconds` is the time since the frame before: the
## smoothing of the camera runs on it. Without it the camera keeps its place behind the racer
## and its smoothing stands still.
func refresh_view(frame_seconds: float = 0.0) -> void:
	if _simulation == null:
		return
	var previous: RaceState = _driver.get_previous_state()
	var current: RaceState = _driver.get_current_state()
	var fraction: float = _driver.get_interpolation_fraction()
	var before: RacerState = previous.racer_of_slot(_slot)
	var now: RacerState = current.racer_of_slot(_slot)
	if before != null and now != null:
		_racer.show_racer(context.course, before, now, current.tick, fraction)
		_camera.reduced_motion = context.reduced_motion
		_camera.follow_states(before.motion, now.motion, fraction, _setup.config.tick_seconds(),
				frame_seconds)
	_visuals.set_race_tick(previous.tick - previous.start_tick,
			current.tick - current.start_tick, fraction)
	_show_text(_countdown, countdown_text(current, context.simulation_config))
	_show_text(_result, result_text(current, _slot, context.simulation_config))
	if _end_pending:
		_end_pending = false
		_finish_race()


## The text of the countdown for a state: the seconds that are left as a whole number, "GO"
## for the first second of the race, nothing after it, and "FINISH" once the race has ended.
static func countdown_text(state: RaceState, simulation: SimulationConfig) -> String:
	if state.phase == RaceState.Phase.ENDED:
		return TEXT_FINISH
	var left: int = state.start_tick - state.tick
	if left > 0:
		return str(ceili(float(left) / float(simulation.ticks_per_second)))
	if -left < simulation.seconds_to_ticks(GO_SECONDS):
		return TEXT_GO
	return ""


## The text under "FINISH": the race time of the racer, or that the time limit ended the race.
static func result_text(state: RaceState, slot: int, simulation: SimulationConfig) -> String:
	if state.phase != RaceState.Phase.ENDED:
		return ""
	var racer: RacerState = state.racer_of_slot(slot)
	if racer == null or not racer.finished:
		return TEXT_TIME_LIMIT
	var seconds: float = ((float(racer.finish_tick - state.start_tick) + racer.finish_fraction)
			* simulation.tick_seconds())
	return "%.2f s" % seconds


func get_driver() -> SimulationDriver:
	return _driver


func get_sampler() -> RaceInputSampler:
	return _sampler


## The race that is shown, and its set-up; null before the first race.
func get_simulation() -> RaceSimulation:
	return _simulation


func get_setup() -> RaceSetup:
	return _setup


func get_course() -> RaceCourse:
	return context.course


func get_simulation_config() -> SimulationConfig:
	return context.simulation_config


## The slot of the racer that the screen shows.
func get_racer_slot() -> int:
	return _slot


func get_visuals() -> CourseVisuals:
	return _visuals


func get_racer() -> RacerStandIn:
	return _racer


## The same racer with the type of what it draws: the placeholder racer on its rig.
func get_racer_visual() -> RacerVisual:
	return _racer


func get_camera() -> FollowCamera:
	return _camera


## The bus on which the events of the race that is shown are published.
func get_event_bus() -> RaceEventBus:
	return _bus


## The number of races that were started on this screen.
func get_race_number() -> int:
	return _race_number


## True before the first race and from the end of a race to the start of the next one.
func is_race_over() -> bool:
	return _race_over


func get_countdown_text() -> String:
	return _countdown.text


func get_result_text() -> String:
	return _result.text


func get_restart_button() -> Button:
	return _restart


func _provide_inputs(tick: int, inputs: Array[InputFrame]) -> void:
	if _player != null:
		_player.write_frame(tick, inputs)
	else:
		_sampler.write_frame(tick, _slot, inputs)


func _on_tick_completed(_tick: int) -> void:
	if not _race_over and _driver.get_current_state().phase == RaceState.Phase.ENDED:
		_race_over = true
		_end_pending = true


func _finish_race() -> void:
	context.input_contexts.set_context(InputContextState.Context.MENU)
	if offer_restart:
		_restart.visible = true
		_restart.grab_focus()
	race_ended.emit(_race_number)


func _on_restart_pressed() -> void:
	start_local_race()


func _show_text(label: Label, text: String) -> void:
	if label.text != text:
		label.text = text


func _add_light_and_sky() -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52.0, -38.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	add_child(sun)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.56, 0.69, 0.84)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.81, 0.88)
	environment.ambient_light_energy = 0.55
	var world: WorldEnvironment = WorldEnvironment.new()
	world.name = "Sky"
	world.environment = environment
	add_child(world)


func _add_overlay() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "Overlay"
	add_child(layer)
	var frame: Control = Control.new()
	frame.name = "Frame"
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(frame)
	_countdown = _make_label("Countdown", 0.1, 150)
	frame.add_child(_countdown)
	_result = _make_label("Result", 0.28, 64)
	frame.add_child(_result)
	_restart = Button.new()
	_restart.name = "Restart"
	_restart.text = TEXT_RESTART
	_restart.anchor_left = 0.5
	_restart.anchor_right = 0.5
	_restart.anchor_top = 0.4
	_restart.anchor_bottom = 0.4
	_restart.offset_left = -220.0
	_restart.offset_right = 220.0
	_restart.offset_bottom = 96.0
	_restart.add_theme_font_size_override(&"font_size", 44)
	_restart.visible = false
	_restart.pressed.connect(_on_restart_pressed)
	frame.add_child(_restart)


## A line of text across the screen whose top lies at a share of the screen height.
func _make_label(label_name: String, top_share: float, font_size: int) -> Label:
	var label: Label = Label.new()
	label.name = label_name
	label.anchor_left = 0.0
	label.anchor_right = 1.0
	label.anchor_top = top_share
	label.anchor_bottom = top_share
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", Color(1.0, 1.0, 1.0))
	label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.06, 0.08))
	label.add_theme_constant_override(&"outline_size", 14)
	return label
