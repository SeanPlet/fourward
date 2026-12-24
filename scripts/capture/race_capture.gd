extends Node
## Capture fixture of the greybox race (scenes/capture/race_capture.tscn; docs/TECHNICAL_PLAN.md
## TD-014; docs/VISUAL_REFERENCE_MAP.md section 4). It builds the real application shell with
## the real race screen, plays one recorded input script in it tick by tick and saves the
## viewport at fixed ticks. Every image carries a label that says that it shows temporary
## greybox stand-ins: such captures are valid for mechanics gates only (13 section 3).
##
## The ticks are found by a first pass over a race of the same set-up and script, with fixed
## rules (`matches`): the same script gives the same ticks in every run. The fixture then
## advances the driver of the screen itself, one tick per call and without a frame time of the
## engine, to each of those ticks, checks that the state it draws is the named one, waits for
## the frame to be drawn and saves it. The racer is drawn at the state of the named tick.
##
## User arguments (after `--`):
##   --out-dir=<res path>   folder of the PNG files (required)
##   --script=<name>        recorded script of the course; default `clean_01`
## One line per shot starts with RACE_CAPTURE_SHOT, the last line with RACE_CAPTURE_RESULT.
## Exit code 0 only if every state check held and every image was saved. A headless run draws
## nothing: it checks the states, saves no image and says so in its result line.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const DEFAULT_SCRIPT: String = "clean_01"
const ARG_OUT_DIR: String = "out-dir"
const ARG_SCRIPT: String = "script"
const OUT_DIR_PREFIX: String = "res://"
const HEADLESS_DISPLAY: String = "headless"
const SUBJECT: String = "greybox-race"
## Since task 01-placeholder-racer-rig the race screen draws the temporary rigged racer.
const LABEL_TEXT: String = "TEMPORARY ASSET: placeholder racer and greybox course blocks"
const LABEL_NOTE: String = "not production art"
## Frames that are drawn after the state was set and before the image is taken.
const SETTLE_FRAMES: int = 2
## A hazard is shown once its near face is at most this far ahead of the racer.
const HAZARD_DISTANCE_M: float = 12.0
## The share of the base speed that counts as running.
const RUNNING_SPEED_SHARE: float = 0.99
const DEBUG_SHOW_METHOD: StringName = &"set_collision_display_visible"

const STATE_COUNTDOWN: StringName = &"countdown"
const STATE_RUNNING: StringName = &"running"
const STATE_JUMP: StringName = &"jump"
const STATE_SLIDE: StringName = &"slide"
const STATE_LANE_CHANGE: StringName = &"lane-change"
const STATE_FINISH: StringName = &"finish"
## The shots in the order of their ids: the name of the state in the file name, the rule that
## finds the tick, the kind of hazard for a hazard shot, and whether the collision display of
## the debug module is on.
const SHOTS: Array[Dictionary] = [
	{"id": "g01", "state": "countdown", "rule": STATE_COUNTDOWN},
	{"id": "g02", "state": "running", "rule": STATE_RUNNING},
	{"id": "g03", "state": "jump", "rule": STATE_JUMP},
	{"id": "g04", "state": "slide", "rule": STATE_SLIDE},
	{"id": "g05", "state": "lane-change", "rule": STATE_LANE_CHANGE},
	{"id": "g06", "state": "hazard-low-barricade", "kind": CollisionProxy.TAG_LOW},
	{"id": "g07", "state": "hazard-overhead-sign", "kind": CollisionProxy.TAG_OVERHEAD},
	{"id": "g08", "state": "hazard-full-blocker", "kind": CollisionProxy.TAG_BLOCKS},
	{"id": "g09", "state": "hazard-gap", "kind": CourseVisuals.KIND_GAP},
	{"id": "g10", "state": "hazard-scheduled-blocker", "kind": CourseVisuals.KIND_MOVING},
	{"id": "g11", "state": "finish", "rule": STATE_FINISH},
	{"id": "g12", "state": "collision-display", "rule": STATE_JUMP, "collision": true},
]

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded fixture prints nothing and never quits the engine.
var embedded: bool = false

var _out_dir: String = ""
var _script_name: String = DEFAULT_SCRIPT
var _shell: GameManager = null
var _screen: RaceScreen = null
var _recording: RaceInputScript = null
var _setup: RaceSetup = null
var _proxies: Array[CollisionProxy] = []
var _field: HazardField = null
var _params: MovementParams = null
var _label: Label = null
var _plan: Array[Dictionary] = []
var _saved: int = 0
var _failed_checks: int = 0
var _finished: bool = false


func _ready() -> void:
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	var problems: PackedStringArray = _read_arguments()
	if problems.is_empty():
		problems = _build()
	if not problems.is_empty():
		_finish(1, "RACE_CAPTURE_FAILED %s" % "; ".join(problems))
		return
	_run()


func is_finished() -> bool:
	return _finished


## The shots with the ticks that the first pass found: the entries of `SHOTS`, each with
## `tick` (the number of ticks stepped when the state is drawn; -1 if the race of the script
## never shows the state), in the order in which they are taken.
func get_plan() -> Array[Dictionary]:
	return _plan


## The real shell that the fixture built, and its race screen.
func get_shell() -> GameManager:
	return _shell


func get_race_screen() -> RaceScreen:
	return _screen


## True if the state of a race is the one that a shot of `SHOTS` names.
func matches(shot: Dictionary, state: RaceState) -> bool:
	var racer: RacerState = state.racer_of_slot(_recording.slot)
	if racer == null:
		return false
	var motion: MotionState = racer.motion
	var racing: bool = state.phase == RaceState.Phase.RACING and state.tick > state.start_tick
	if shot.has("kind"):
		return racing and _hazard_ahead(shot["kind"], state, motion)
	match shot["rule"]:
		STATE_COUNTDOWN:
			return state.phase == RaceState.Phase.COUNTDOWN and state.tick * 2 >= state.start_tick
		STATE_RUNNING:
			return (racing and motion.mode == MotionState.Mode.GROUNDED
					and not motion.is_changing_lane()
					and motion.forward_speed >= RUNNING_SPEED_SHARE * _params.base_speed)
		STATE_JUMP:
			return (racing and motion.mode == MotionState.Mode.AIRBORNE
					and motion.vertical_speed <= 0.0)
		STATE_SLIDE:
			return (racing and motion.mode == MotionState.Mode.SLIDING
					and motion.slide_ticks_left * 2 <= _params.slide_ticks)
		STATE_LANE_CHANGE:
			return (racing and motion.is_changing_lane()
					and motion.lane_change_ticks_done * 2 >= _params.lane_change_ticks)
		STATE_FINISH:
			return state.phase == RaceState.Phase.ENDED
	return false


func _read_arguments() -> PackedStringArray:
	var problems: PackedStringArray = user_args.problems()
	for unknown: String in user_args.unknown_names([ARG_OUT_DIR, ARG_SCRIPT]):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	_out_dir = user_args.get_text(ARG_OUT_DIR)
	if (not _out_dir.begins_with(OUT_DIR_PREFIX) or _out_dir.length() <= OUT_DIR_PREFIX.length()
			or _out_dir.contains("..")):
		problems.append("--%s needs a folder inside the project (res://...), got \"%s\""
				% [ARG_OUT_DIR, _out_dir])
	_script_name = user_args.get_text(ARG_SCRIPT, DEFAULT_SCRIPT)
	if not ResourceLoader.exists(SCRIPT_FOLDER + _script_name + ".tres"):
		problems.append("--%s: no recorded script %s" % [ARG_SCRIPT, _script_name])
	return problems


## Builds the shell, starts the race of the script on its screen and plans the shots.
func _build() -> PackedStringArray:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	_shell = scene.instantiate() as GameManager if scene != null else null
	if _shell == null:
		return PackedStringArray(["%s is not the application shell" % SHELL_SCENE_PATH])
	_shell.user_args = UserArgs.new()
	_shell.embedded = true
	_shell.name = "Shell"
	add_child(_shell)
	_screen = _shell.get_race_screen()
	if _screen == null or _shell.is_finished():
		return PackedStringArray(["the shell did not show the race screen"])
	_recording = load(SCRIPT_FOLDER + _script_name + ".tres") as RaceInputScript
	if _recording == null:
		return PackedStringArray(["the recorded script %s does not load" % _script_name])
	var context: AppContext = _shell.get_context()
	_setup = ScriptedRaceRuns.setup_for(_recording, context)
	_proxies = context.course.build_proxies()
	_field = HazardField.new(_proxies, context.simulation_config)
	_params = MovementParams.new(_setup.movement, _setup.config)
	_plan = _plan_shots()
	# From here on the fixture advances the race: the frame time of the engine moves nothing.
	_screen.get_driver().auto_advance = false
	if _screen.start_race(_setup, _recording) != OK:
		return PackedStringArray(["the race of %s cannot be set up" % _script_name])
	_add_label()
	return PackedStringArray()


## The first pass: a race of the same set-up and script, stepped to its end; each shot gets
## the first tick whose state its rule accepts.
func _plan_shots() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for shot: Dictionary in SHOTS:
		var planned: Dictionary = shot.duplicate()
		planned["tick"] = -1
		plan.append(planned)
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(_setup) != OK:
		return plan
	var player: InputScriptPlayer = InputScriptPlayer.new(_recording, _setup.config,
			simulation.get_start_tick())
	var state: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	var open: int = plan.size()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while open > 0 and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_state_to(state)
		for planned: Dictionary in plan:
			if planned["tick"] < 0 and matches(planned, state):
				planned["tick"] = state.tick
				open -= 1
		if state.phase == RaceState.Phase.ENDED:
			break
	plan.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["tick"] != second["tick"]:
			return first["tick"] < second["tick"]
		return first["id"] < second["id"])
	return plan


## True if a proxy of the kind lies ahead of the racer, at most `HAZARD_DISTANCE_M` away.
func _hazard_ahead(kind: StringName, state: RaceState, motion: MotionState) -> bool:
	var race_tick: int = state.tick - state.start_tick
	for index: int in _proxies.size():
		if CourseVisuals.kind_of(_proxies[index]) != kind:
			continue
		var ahead: float = _field.bound_at(index, HazardField.S_MIN, race_tick) - motion.s
		if ahead > 0.0 and ahead <= HAZARD_DISTANCE_M:
			return true
	return false


func _run() -> void:
	var driver: SimulationDriver = _screen.get_driver()
	var tick_seconds: float = _setup.config.tick_seconds()
	var headless: bool = DisplayServer.get_name() == HEADLESS_DISPLAY
	var size: Vector2i = get_tree().root.size
	for shot: Dictionary in _plan:
		var tick: int = shot["tick"]
		if tick < 0:
			_failed_checks += 1
			_say("RACE_CAPTURE_SHOT id=%s state=%s tick=none check=failed file=none" % [
					shot["id"], shot["state"]])
			continue
		# One tick more than the named one: at fraction 0 the screen draws the state before the
		# last one. A race that has ended is drawn at its last state.
		while driver.is_running() and driver.get_current_state().tick <= tick:
			driver.advance(tick_seconds)
			# The follow camera lives through the same time as the race: its smoothing gets
			# the interval of every tick, not only the ticks that are captured.
			_screen.refresh_view(tick_seconds)
		var drawn: RaceState = (driver.get_previous_state() if driver.is_running()
				else driver.get_current_state())
		var shows_collision: bool = shot.get("collision", false)
		var debug_tools: Node = _shell.get_context().debug_tools
		if debug_tools != null and debug_tools.has_method(DEBUG_SHOW_METHOD):
			debug_tools.call(DEBUG_SHOW_METHOD, shows_collision)
		_screen.refresh_view()
		var racer: RacerState = drawn.racer_of_slot(_recording.slot)
		var state_ok: bool = (drawn.tick == tick and matches(shot, drawn)
				and is_equal_approx(_screen.get_racer().get_drawn_s(), racer.motion.s)
				and (not shows_collision or debug_tools != null))
		if not state_ok:
			_failed_checks += 1
		_label.text = "%s | %s | %s %s tick %d | %s" % [LABEL_TEXT, LABEL_NOTE, shot["id"],
				shot["state"], tick, _script_name]
		var file: String = "none"
		if headless:
			file = "skipped-headless"
		else:
			var path: String = _out_dir.path_join("%s_%s_%s_%dx%d.png" % [shot["id"], SUBJECT,
					shot["state"], size.x, size.y])
			var problem: String = await _save_capture(path)
			if problem == "":
				_saved += 1
				file = path
			else:
				file = "not-saved(%s)" % problem
		_say(("RACE_CAPTURE_SHOT id=%s state=%s tick=%d race_seconds=%.3f s=%.3f lateral=%.3f"
				+ " height=%.3f mode=%d countdown=\"%s\" result=\"%s\" check=%s file=%s") % [
				shot["id"], shot["state"], tick,
				float(tick - drawn.start_tick) * tick_seconds, racer.motion.s,
				racer.motion.lateral, racer.motion.height, racer.motion.mode,
				_screen.get_countdown_text(), _screen.get_result_text(),
				"ok" if state_ok else "failed", file])
	var camera: FollowCameraConfig = _screen.get_camera().get_config()
	var all_saved: bool = headless or _saved == _plan.size()
	var report: String = ("RACE_CAPTURE_RESULT shots=%d saved=%d failed_checks=%d size=%dx%d"
			+ " display=%s driver=%s method=%s script=%s seed=%d tick_rate=%d"
			+ " camera=behind:%.1f,above:%.1f,fov:%.1f,pitch:%.1f out_dir=%s") % [
			_plan.size(), _saved, _failed_checks, size.x, size.y, DisplayServer.get_name(),
			RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(), _script_name,
			_recording.race_seed, _setup.config.ticks_per_second, camera.distance_behind_m,
			camera.height_above_m, camera.vertical_fov_degrees, camera.pitch_down_degrees,
			_out_dir]
	_finish(0 if _failed_checks == 0 and all_saved else 1, report)


## Saves what the viewport shows once the state that was set has been drawn.
## Returns an empty text on success, else the reason.
func _save_capture(path: String) -> String:
	if not DisplayServer.window_can_draw():
		return "the window cannot draw (a locked desktop or a minimised window?)"
	for frame: int in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		return "the viewport returned no image"
	var folder: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create %s (%s)" % [folder, error_string(folder_error)]
	var save_error: Error = image.save_png(path)
	if save_error != OK:
		return "cannot write %s (%s)" % [path, error_string(save_error)]
	return ""


func _add_label() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "CaptureLabel"
	layer.layer = 100
	add_child(layer)
	_label = Label.new()
	_label.name = "Label"
	_label.anchor_top = 1.0
	_label.anchor_bottom = 1.0
	_label.anchor_right = 1.0
	_label.offset_left = 24.0
	_label.offset_top = -64.0
	_label.offset_bottom = -20.0
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.add_theme_font_size_override(&"font_size", 28)
	_label.add_theme_color_override(&"font_color", Color(1.0, 0.86, 0.2))
	_label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.05, 0.05))
	_label.add_theme_constant_override(&"outline_size", 8)
	layer.add_child(_label)


func _finish(exit_code: int, report_line: String) -> void:
	_finished = true
	_say(report_line)
	run_finished.emit(exit_code, report_line)
	if not embedded:
		get_tree().quit(exit_code)


func _say(text: String) -> void:
	if not embedded:
		print(text)
