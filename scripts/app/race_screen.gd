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
##
## The HUD of the race (`RaceHud`, scenes/ui/race_hud.tscn; task `01-hud-shell`) lies on the
## canvas layer "Overlay". It gets a copy of the state of the last tick and the confirmed events
## of the race, and it holds the restart button of the end of the race.
## The audio of the race (`AudioManager`, task `02-flow-audio-cues`) is a child of the screen: it
## hears the confirmed events of the bus of each race and gets the state copy and the frame time
## of each frame from `refresh_view`, like the HUD; it writes no state (R6).
## Temporary: the placeholder racer is replaced by the four athletes of Phase 07; rivals are
## driven by recorded scripts only (capture fixtures) and are not drawn in the world.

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
## The offscreen indicator of a rival points at this height above its feet (about its chest), and
## stands this share of the width and of the height inside the edges: the margin of the theme
## (32 px of 1920 and of 1080) plus half an indicator.
const MARKER_HEIGHT_M: float = 1.0
const MARKER_INSET: Vector2 = Vector2(0.025, 0.045)

## The typed context of the shell. Set before the screen enters the tree.
var context: AppContext = null
## False: the screen shows no restart button after a race (the scripted runs start the next
## race themselves).
var offer_restart: bool = true

var _visuals: CourseVisuals = null
var _racer: RacerVisual = null
var _effects: RacerEffects = null
var _camera: FollowCamera = null
var _sampler: RaceInputSampler = null
var _driver: SimulationDriver = null
var _hud: RaceHud = null
var _audio: AudioManager = null
var _simulation: RaceSimulation = null
var _setup: RaceSetup = null
var _bus: RaceEventBus = RaceEventBus.new()
var _player: InputScriptPlayer = null
var _rival_players: Array[InputScriptPlayer] = []
var _slot: int = LOCAL_SLOT
var _race_number: int = 0
var _race_over: bool = true
var _end_pending: bool = false
## The bus whose confirmed `hit` events of the shown racer shake the camera.
var _watched_bus: RaceEventBus = null
var _rival_slots: PackedInt32Array = PackedInt32Array()
var _placements: Array[OffscreenIndicators.Placement] = []
var _marker_places: PackedVector3Array = PackedVector3Array()


func _ready() -> void:
	if context == null:
		push_error("RaceScreen: the shell must set the context before the screen enters the tree")
		return
	_visuals = CourseVisuals.new()
	_visuals.name = "CourseVisuals"
	add_child(_visuals)
	_visuals.build(context.course, context.simulation_config, context.branch_previews)
	_racer = RacerVisual.new()
	_racer.name = "Racer"
	add_child(_racer)
	_effects = RacerEffects.new()
	_effects.name = "RacerEffects"
	# Three multimeshes for the effects of the racer (task 03-traversal-feedback; KI-071).
	_effects.layout = RacerEffects.Layout.MERGED
	add_child(_effects)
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
	_audio = AudioManager.new()
	_audio.name = "Audio"
	add_child(_audio)
	for problem: String in _audio.configure(AudioCueSet.load_default(), context.flow_config):
		push_error("RaceScreen: the feedback cues cannot play: %s" % problem)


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
	race_setup.flow = context.flow_config
	race_setup.racer_slots = PackedInt32Array([LOCAL_SLOT])
	return start_race(race_setup)


## Starts a race from a set-up. With `recording` the racer of that script is shown and driven
## by the script, tick by tick; without it the first racer of the set-up is driven by the
## input sampler. Each script of `rivals` drives the racer of its slot (no AI: capture
## fixtures race against recorded scripts). Returns the error of `RaceSimulation.setup`, or
## `ERR_INVALID_PARAMETER` for a rival whose slot is not in the set-up or is the shown one;
## the race before then stays.
func start_race(race_setup: RaceSetup, recording: RaceInputScript = null,
		rivals: Array[RaceInputScript] = []) -> Error:
	var simulation: RaceSimulation = RaceSimulation.new()
	var error: Error = simulation.setup(race_setup)
	if error != OK:
		return error
	var shown_slot: int = recording.slot if recording != null else race_setup.racer_slots[0]
	var rival_slots: PackedInt32Array = PackedInt32Array()
	for rival: RaceInputScript in rivals:
		if (rival == null or not race_setup.racer_slots.has(rival.slot)
				or rival.slot == shown_slot or rival_slots.has(rival.slot)):
			return ERR_INVALID_PARAMETER
		rival_slots.append(rival.slot)
	_simulation = simulation
	_setup = race_setup
	_player = null
	_slot = shown_slot
	if recording != null:
		_player = InputScriptPlayer.new(recording, race_setup.config, simulation.get_start_tick())
	_rival_players.clear()
	for rival: RaceInputScript in rivals:
		_rival_players.append(InputScriptPlayer.new(rival, race_setup.config,
				simulation.get_start_tick()))
	# One bus serves the races whose event ids go on; a set-up that starts again gets a new one.
	if race_setup.first_event_id <= _bus.last_event_id():
		_bus = RaceEventBus.new()
	_race_number += 1
	_race_over = false
	_end_pending = false
	_racer.configure(simulation.get_params())
	_racer.set_variant(_slot)
	# The effects of the shown racer: seeded by the race and the slot, the accent of an Overdrive
	# in the colour of its athlete (task 02-flow-hud-feedback).
	_effects.configure(RacerEffectsConfig.load_default(), race_setup.race_seed + _slot,
			RacerVisual.variant_color(_slot))
	_camera.reset()
	_watch_bus(_bus)
	_sampler.release_all()
	_driver.start(simulation, race_setup.config, _provide_inputs, _bus)
	_hud.begin_race(_bus, _slot, race_setup.race_id)
	_audio.begin_race(_bus, _slot, race_setup.race_id)
	context.input_contexts.set_context(InputContextState.Context.RACE)
	refresh_view()
	race_started.emit(_race_number)
	return OK


## Draws the frame: the racer between the states of the last two ticks, the camera behind it,
## the moving proxies at the same moment, and the HUD of the last tick (it shows confirmed
## state only and is not drawn between ticks). `_process` calls it once per frame,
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
	# Reduced motion and reduced effects each take away the shake, the flashes, the speed lines
	# and the effects that are not needed to read the race (MASTER 14; task 02-flow-hud-feedback).
	var reduced: bool = context.reduced_effects or context.reduced_motion
	if before != null and now != null:
		_racer.show_racer(context.course, before, now, current.tick, fraction)
		_effects.set_reduced_effects(reduced)
		_effects.show_frame((float(previous.tick - previous.start_tick) + fraction)
				* _setup.config.tick_seconds(), _racer.transform, now.motion, now.flow)
		_camera.reduced_motion = context.reduced_motion
		_camera.reduced_effects = reduced
		_camera.follow_racers(before, now, previous.tick, fraction, _setup.config.tick_seconds(),
				frame_seconds)
	_visuals.set_race_tick(previous.tick - previous.start_tick,
			current.tick - current.start_tick, fraction)
	_hud.set_reduced_motion(context.reduced_motion)
	_hud.set_reduced_effects(context.reduced_effects)
	_hud.show_state(current)
	_hud.advance(frame_seconds)
	_audio.show_state(current)
	_audio.advance(frame_seconds)
	_show_markers(previous, current, fraction)
	if _end_pending:
		_end_pending = false
		_finish_race()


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


## The FLOW effects of the shown racer (sparks, pips, trails).
func get_effects() -> RacerEffects:
	return _effects


## The bus on which the events of the race that is shown are published.
func get_event_bus() -> RaceEventBus:
	return _bus


## The number of races that were started on this screen.
func get_race_number() -> int:
	return _race_number


## True before the first race and from the end of a race to the start of the next one.
func is_race_over() -> bool:
	return _race_over


## The HUD of the race.
func get_hud() -> RaceHud:
	return _hud


## The audio of the race: the feedback cues (task 02-flow-audio-cues).
func get_audio() -> AudioManager:
	return _audio


## The centred countdown text of the HUD: 3, 2, 1, GO, or empty.
func get_countdown_text() -> String:
	return _hud.get_countdown().text


## The end of the race as the HUD shows it, "FINISH 01:03.250" or "TIME LIMIT"; empty while
## the race runs.
func get_result_text() -> String:
	var end: HudEndPanel = _hud.get_end_panel()
	if not end.visible:
		return ""
	return end.get_title_text() if end.get_time_text() == "" else "%s %s" % [
			end.get_title_text(), end.get_time_text()]


func get_restart_button() -> Button:
	return _hud.get_restart_button()


func _provide_inputs(tick: int, inputs: Array[InputFrame]) -> void:
	if _player != null:
		_player.write_frame(tick, inputs)
	else:
		_sampler.write_frame(tick, _slot, inputs)
	for rival: InputScriptPlayer in _rival_players:
		rival.write_frame(tick, inputs)


## The offscreen indicators of the rivals: each rival between the states of the last two ticks
## like the shown racer, placed in the picture of the camera as it stands in this frame.
func _show_markers(previous: RaceState, current: RaceState, fraction: float) -> void:
	_rival_slots.clear()
	_placements.clear()
	_marker_places.clear()
	var view: Vector2 = get_viewport().get_visible_rect().size
	if view.y <= 0.0:
		return
	var weight: float = clampf(fraction, 0.0, 1.0)
	for racer: RacerState in current.racers:
		if racer.slot == _slot:
			continue
		var before: RacerState = previous.racer_of_slot(racer.slot)
		var place: Vector3 = marker_place(context.course,
				before.motion if before != null else null, racer.motion, weight)
		_rival_slots.append(racer.slot)
		_marker_places.append(place)
		_placements.append(OffscreenIndicators.locate(_camera.global_transform, _camera.fov,
				view.x / view.y, place, MARKER_INSET))
	_hud.show_markers(_rival_slots, _placements)


## Where the offscreen indicator of a rival points: `MARKER_HEIGHT_M` above its feet on its own
## route (`RaceCourse.to_world` of its route, place and height: on a branch, an elevated deck, a
## rail or in the air; task 03-route-visuals-camera), between its states of the last two ticks
## while both lie on one route, and at its later state across a connector.
static func marker_place(course: RaceCourse, before: MotionState, now: MotionState,
		weight: float) -> Vector3:
	var place: Vector3 = course.to_world(now.route_id, now.s, now.lateral,
			maxf(now.height, 0.0) + MARKER_HEIGHT_M)
	if before != null and before.route_id == now.route_id:
		place = place.lerp(course.to_world(now.route_id, before.s, before.lateral,
				maxf(before.height, 0.0) + MARKER_HEIGHT_M), 1.0 - weight)
	return place


## The places at which the offscreen indicators of the rivals pointed in the last frame, in the
## order of the rivals in the state.
func get_marker_places() -> PackedVector3Array:
	return _marker_places


## Follows the confirmed events of `bus`: a hit of the shown racer shakes the camera.
func _watch_bus(bus: RaceEventBus) -> void:
	if _watched_bus == bus:
		return
	if _watched_bus != null and _watched_bus.event_confirmed.is_connected(_on_event_confirmed):
		_watched_bus.event_confirmed.disconnect(_on_event_confirmed)
	_watched_bus = bus
	_watched_bus.event_confirmed.connect(_on_event_confirmed)


## A hit of the shown racer: the state after its tick is the first that shows it.
func _on_event_confirmed(event: RaceEvent) -> void:
	if event.type == RaceEvents.HIT and event.actor_slot == _slot and not _race_over:
		_camera.note_hit(event.tick + 1)


func _on_tick_completed(_tick: int) -> void:
	if not _race_over and _driver.get_current_state().phase == RaceState.Phase.ENDED:
		_race_over = true
		_end_pending = true


func _finish_race() -> void:
	context.input_contexts.set_context(InputContextState.Context.MENU)
	if offer_restart:
		_hud.show_restart(true)
	race_ended.emit(_race_number)


func _on_restart_pressed() -> void:
	start_local_race()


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


## The HUD on the canvas layer "Overlay", with the placeholder athletes of Phase 01.
func _add_overlay() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "Overlay"
	add_child(layer)
	_hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
	_hud.name = "Hud"
	layer.add_child(_hud)
	_hud.configure(context.course, context.simulation_config, HudConfig.load_default(),
			load(HudRoster.PLACEHOLDER_PATH) as HudRoster, context.flow_config)
	_hud.restart_pressed.connect(_on_restart_pressed)
