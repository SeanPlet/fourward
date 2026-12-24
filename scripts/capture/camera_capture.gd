extends Node
## Capture fixture of the follow camera (scenes/capture/camera_capture.tscn; docs/TECHNICAL_PLAN.md
## TD-014 and TD-038; docs/VISUAL_REFERENCE_MAP.md section 4). It builds the real application
## shell with the real race screen and plays recorded input scripts in it, tick by tick. At
## fixed ticks it saves what the follow camera of the screen shows: single pictures, two
## contact sheets (a jump and a lane change, twelve frames each) and one side-by-side picture
## that compares the framing with the approved live-race picture of the design pack.
##
## Every picture is labelled as temporary greybox content: such captures are valid for
## mechanics gates only (13 section 3). The comparison is about framing only: where the racer
## stands in the picture, where the horizon lies and how much of the way ahead is seen.
##
## The ticks are found by a first pass over a race of the same set-up and script, with fixed
## rules (`shows`, `offset` and `middle` of a shot): the same script gives the same ticks.
## The fixture then advances the driver of the screen itself, one tick per call, and hands the
## tick interval to the screen, so the camera lives through the same time as the race. At each
## planned tick it measures where the racer and the horizon lie in the picture
## (`ViewProjection`), checks the state that is drawn, waits for the frame and saves it.
##
## User arguments (after `--`):
##   --out-dir=<res path>   folder of the pictures and the contact sheets (required)
##   --cmp-dir=<res path>   folder of the comparison (required)
##   --commit=<text>        the commit that the label of the comparison names; default `unknown`
##   --log=<res path>       a text file that receives every line of the run; the lines of the
##                          frames are then written there only and not printed
## One line per frame starts with CAMERA_CAPTURE_SHOT, one per contact sheet with
## CAMERA_CAPTURE_SHEET, the line of the comparison with CAMERA_CAPTURE_COMPARISON and the
## last line with CAMERA_CAPTURE_RESULT. Exit code 0 only if every check held and every file
## was saved. A headless run draws nothing: it checks the states, saves no picture and says so.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const PACK_FOLDER: String = "res://Fourward_Development_Pack_V5_3/"
const REFERENCE_FILE: String = "17_live_race.png"
const REFERENCE_PATH: String = PACK_FOLDER + "references/approved_pitch/" + REFERENCE_FILE
const REFERENCE_SLUG: String = "17-live-race"
const TASK_ID: String = "01-follow-camera"
const SUBJECT: String = "follow-camera"
const ARG_OUT_DIR: String = "out-dir"
const ARG_CMP_DIR: String = "cmp-dir"
const ARG_COMMIT: String = "commit"
const ARG_LOG: String = "log"
const DEFAULT_COMMIT: String = "unknown"
const RES_PREFIX: String = "res://"
const HEADLESS_DISPLAY: String = "headless"
## Since task 01-placeholder-racer-rig the race screen draws the temporary rigged racer.
const LABEL_TEXT: String = "TEMPORARY ASSET: placeholder racer and greybox course blocks"
const LABEL_NOTE: String = "not production art"
## Frames that are drawn after the state was set and before the image is taken.
const SETTLE_FRAMES: int = 2
## The share of the base speed that counts as running.
const RUNNING_SPEED_SHARE: float = 0.99
## A point this far ahead of the camera, at its own height, lies on the horizon of the picture.
const FAR_AWAY_M: float = 1.0e6

## What a state must show for a shot (`shows`).
const RULE_RUNNING: StringName = &"running"
const RULE_JUMP_APEX: StringName = &"jump-apex"
const RULE_SLIDE: StringName = &"slide"
const RULE_LANE_CHANGE: StringName = &"lane-change"
const RULE_AIRBORNE: StringName = &"airborne"
const RULE_CHANGING_LANE: StringName = &"changing-lane"
const RULE_RECOVERY: StringName = &"recovery"

## The races that are played, in this order: the recorded script, and whether the reduced
## motion flag of the context is set.
const PASSES: Array[Dictionary] = [
	{"script": "clean_01", "reduced": false},
	{"script": "recovery_minor", "reduced": false},
	{"script": "recovery_major", "reduced": false},
	{"script": "recovery_fall", "reduced": false},
	{"script": "clean_01", "reduced": true},
]
## The shots in the order of their ids: the name of the state in the file name, the race and
## the rule that finds the tick: the first tick whose state shows the rule, moved by `offset`
## ticks, or with `middle` the middle one of the first run of ticks that show it. `cut`: the
## camera cuts in exactly one frame on the way to the shot (on the way to any other shot in
## none). `frames` and `step`: a contact sheet of that many frames, `step` ticks apart, the
## first one at the tick of the shot.
## The screen draws a racer that was put back along the route at its new place at once, so
## the last state that is drawn before a fall ends lies two ticks before the first tick of
## the recovery, and the camera cuts in the frame between the two.
const SHOTS: Array[Dictionary] = [
	{"id": "k01", "state": "running", "pass": 0, "rule": RULE_RUNNING},
	{"id": "k02", "state": "jump-apex", "pass": 0, "rule": RULE_JUMP_APEX},
	{"id": "k03", "state": "slide", "pass": 0, "rule": RULE_SLIDE},
	{"id": "k04", "state": "lane-change", "pass": 0, "rule": RULE_LANE_CHANGE},
	{"id": "k05", "state": "recovery-minor", "pass": 1, "rule": RULE_RECOVERY,
			"recovery": MotionState.Recovery.MINOR, "middle": true},
	{"id": "k06", "state": "recovery-major", "pass": 2, "rule": RULE_RECOVERY,
			"recovery": MotionState.Recovery.MAJOR, "middle": true},
	{"id": "k07", "state": "recovery-fall-drop", "pass": 3, "rule": RULE_RECOVERY,
			"recovery": MotionState.Recovery.FALL, "offset": -2},
	{"id": "k08", "state": "recovery-fall-respawn", "pass": 3, "rule": RULE_RECOVERY,
			"recovery": MotionState.Recovery.FALL, "cut": true},
	{"id": "k09", "state": "jump-apex-reduced-motion", "pass": 4, "rule": RULE_JUMP_APEX},
	{"id": "k10", "state": "jump", "pass": 0, "rule": RULE_AIRBORNE, "offset": -1,
			"frames": 12, "step": 6},
	{"id": "k11", "state": "lane-change", "pass": 0, "rule": RULE_CHANGING_LANE,
			"offset": -1, "frames": 12, "step": 4},
	{"id": "k12", "state": "recovery-major-hit", "pass": 2, "rule": RULE_RECOVERY,
			"recovery": MotionState.Recovery.MAJOR},
]
## The shot whose picture stands beside the reference in the comparison.
const COMPARED_SHOT: String = "k01"
## Where the reference shows its athlete and its horizon, by eye (docs/VISUAL_REFERENCE_MAP.md
## section 2.2): shares of the width and of the height of the picture.
const REFERENCE_ATHLETE: Rect2 = Rect2(0.47, 0.48, 0.13, 0.41)
const REFERENCE_HORIZON_Y: float = 0.40

## The layout of a contact sheet and of the comparison, in pixels. Both are 1920 wide at
## every window size: a panel of the comparison is 960 wide (VISUAL_REFERENCE_MAP 4.5).
const SHEET_COLUMNS: int = 4
const CELL_SIZE: Vector2i = Vector2i(480, 270)
const SHEET_HEADER_PX: int = 64
const PANEL_SIZE: Vector2i = Vector2i(960, 540)
const CMP_HEADER_PX: int = 68
## The strip of text above the two panels, and the one above their marked copies.
const CMP_LABEL_PX: int = 34
const CMP_MARKS_LABEL_PX: int = 100
const CMP_FOOTER_PX: int = 68
const BACKGROUND_COLOR: Color = Color(0.08, 0.08, 0.1)
const TEXT_COLOR: Color = Color(1.0, 0.86, 0.2)
const PLAIN_TEXT_COLOR: Color = Color(0.95, 0.95, 0.95)
const OUTLINE_COLOR: Color = Color(0.05, 0.05, 0.05)
const MARK_COLOR: Color = Color(1.0, 0.9, 0.1)

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded fixture prints nothing and never quits the engine.
var embedded: bool = false

var _out_dir: String = ""
var _cmp_dir: String = ""
var _commit: String = DEFAULT_COMMIT
var _log_path: String = ""
var _log_lines: PackedStringArray = PackedStringArray()
var _shell: GameManager = null
var _screen: RaceScreen = null
var _recordings: Array[RaceInputScript] = []
var _setups: Array[RaceSetup] = []
var _params: Array[MovementParams] = []
var _tick_seconds: float = 0.0
var _label: Label = null
var _plan: Array[Dictionary] = []
var _records: Array[Dictionary] = []
var _cells: Dictionary[String, Array] = {}
var _compared_image: Image = null
var _compared_record: Dictionary = {}
var _grab_problem: String = ""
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
		_finish(1, "CAMERA_CAPTURE_FAILED %s" % "; ".join(problems))
		return
	_run()


func is_finished() -> bool:
	return _finished


## The shots with the ticks that the first pass found: the entries of `SHOTS`, each with
## `tick` (the number of ticks stepped when its state, or the first frame of its contact
## sheet, is drawn; -1 if the race of its script never shows it).
func get_plan() -> Array[Dictionary]:
	return _plan


## What the fixture measured at each frame, in the order in which they were taken: `id`,
## `frame`, `tick`, `check` (the state that was drawn is the planned one), `cuts` (the frames
## in which the camera cut on the way from the frame before), `lift`,
## `camera_lateral`, `share` (collision avoidance), `racer` (Rect2 of the racer in shares of
## the picture), `feet_y`, `horizon_y`, and the fields of the motion that was drawn.
func get_records() -> Array[Dictionary]:
	return _records


## The real shell that the fixture built, and its race screen.
func get_shell() -> GameManager:
	return _shell


func get_race_screen() -> RaceScreen:
	return _screen


## True if the motion of a racer, `race_tick` ticks after the start of its race, shows what
## the rule of a shot of `SHOTS` names.
func shows(shot: Dictionary, motion: MotionState, race_tick: int) -> bool:
	var pass_index: int = shot["pass"]
	var params: MovementParams = _params[pass_index]
	match shot["rule"]:
		RULE_RUNNING:
			# After the text "GO" of the HUD has gone: it would stand in the forward view.
			var config: SimulationConfig = _setups[pass_index].config
			return (motion.mode == MotionState.Mode.GROUNDED and not motion.is_changing_lane()
					and motion.forward_speed >= RUNNING_SPEED_SHARE * params.base_speed
					and race_tick >= config.seconds_to_ticks(HudConfig.load_default().go_seconds))
		RULE_JUMP_APEX:
			return motion.mode == MotionState.Mode.AIRBORNE and motion.vertical_speed <= 0.0
		RULE_SLIDE:
			return (motion.mode == MotionState.Mode.SLIDING
					and motion.slide_ticks_left * 2 <= params.slide_ticks)
		RULE_LANE_CHANGE:
			return (motion.is_changing_lane()
					and motion.lane_change_ticks_done * 2 >= params.lane_change_ticks)
		RULE_AIRBORNE:
			return motion.mode == MotionState.Mode.AIRBORNE
		RULE_CHANGING_LANE:
			return motion.is_changing_lane()
		RULE_RECOVERY:
			return motion.recovery == shot["recovery"]
	return false


func _read_arguments() -> PackedStringArray:
	var problems: PackedStringArray = user_args.problems()
	var known: PackedStringArray = [ARG_OUT_DIR, ARG_CMP_DIR, ARG_COMMIT, ARG_LOG]
	for unknown: String in user_args.unknown_names(known):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	_out_dir = user_args.get_text(ARG_OUT_DIR)
	_cmp_dir = user_args.get_text(ARG_CMP_DIR)
	_commit = user_args.get_text(ARG_COMMIT, DEFAULT_COMMIT)
	_log_path = user_args.get_text(ARG_LOG)
	_check_path(ARG_OUT_DIR, "folder", _out_dir, problems)
	_check_path(ARG_CMP_DIR, "folder", _cmp_dir, problems)
	if _log_path != "" and not _check_path(ARG_LOG, "file", _log_path, problems):
		# A path that was refused is never written: the run ends without a log.
		_log_path = ""
	return problems


## True if a path of an argument lies inside the project; else its problem is appended.
func _check_path(argument: String, kind: String, path: String,
		problems: PackedStringArray) -> bool:
	if (not path.begins_with(RES_PREFIX) or path.length() <= RES_PREFIX.length()
			or path.contains("..")):
		problems.append("--%s needs a %s inside the project (res://...), got \"%s\""
				% [argument, kind, path])
		return false
	return true


## Builds the shell, loads the scripts of the passes and plans the shots.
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
	var context: AppContext = _shell.get_context()
	for entry: Dictionary in PASSES:
		var script_name: String = entry["script"]
		var recording: RaceInputScript = (load(SCRIPT_FOLDER + script_name + ".tres")
				as RaceInputScript)
		if recording == null:
			return PackedStringArray(["the recorded script %s does not load" % script_name])
		var race_setup: RaceSetup = ScriptedRaceRuns.setup_for(recording, context)
		_recordings.append(recording)
		_setups.append(race_setup)
		_params.append(MovementParams.new(race_setup.movement, race_setup.config))
	_tick_seconds = context.simulation_config.tick_seconds()
	_plan = _plan_shots()
	# From here on the fixture advances the race: the frame time of the engine moves nothing.
	_screen.get_driver().auto_advance = false
	_add_label()
	return PackedStringArray()


## The first pass: a race of the set-up and script of each pass, stepped until every shot of
## the pass has its tick.
func _plan_shots() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for shot: Dictionary in SHOTS:
		var planned: Dictionary = shot.duplicate()
		planned["tick"] = -1
		planned["from"] = -1
		plan.append(planned)
	for pass_index: int in PASSES.size():
		_plan_pass(pass_index, plan)
	return plan


func _plan_pass(pass_index: int, plan: Array[Dictionary]) -> void:
	var open: Array[Dictionary] = []
	for planned: Dictionary in plan:
		if planned["pass"] == pass_index:
			open.append(planned)
	var recording: RaceInputScript = _recordings[pass_index]
	var race_setup: RaceSetup = _setups[pass_index]
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		return
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var state: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var left: int = open.size()
	while left > 0 and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_state_to(state)
		if state.phase == RaceState.Phase.ENDED:
			break
		var racer: RacerState = state.racer_of_slot(recording.slot)
		if racer == null:
			break
		if state.phase != RaceState.Phase.RACING or state.tick <= state.start_tick:
			continue
		for planned: Dictionary in open:
			if planned["tick"] >= 0:
				continue
			var tick: int = _picked_tick(planned, racer.motion, state)
			if tick >= 0:
				planned["tick"] = tick
				left -= 1


## The tick of a shot once the state of a race settles it, else -1.
func _picked_tick(planned: Dictionary, motion: MotionState, state: RaceState) -> int:
	var shown: bool = shows(planned, motion, state.tick - state.start_tick)
	if planned.get("middle", false):
		var from: int = planned["from"]
		if shown:
			if from < 0:
				planned["from"] = state.tick
			return -1
		@warning_ignore("integer_division")
		return (from + state.tick - 1) / 2 if from >= 0 else -1
	return state.tick + int(planned.get("offset", 0)) if shown else -1


## The frames of one pass in the order in which they are taken: `shot` (the entry of the
## plan), `frame` (0 for a single picture) and `tick`.
func _stops_of(pass_index: int) -> Array[Dictionary]:
	var stops: Array[Dictionary] = []
	for planned: Dictionary in _plan:
		if planned["pass"] != pass_index:
			continue
		var first_tick: int = planned["tick"]
		var step: int = planned.get("step", 0)
		for frame: int in int(planned.get("frames", 1)):
			stops.append({"shot": planned, "frame": frame,
					"tick": first_tick + frame * step if first_tick >= 0 else -1})
	stops.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["tick"] != second["tick"]:
			return first["tick"] < second["tick"]
		if first["shot"]["id"] != second["shot"]["id"]:
			return first["shot"]["id"] < second["shot"]["id"]
		return first["frame"] < second["frame"])
	return stops


func _run() -> void:
	var headless: bool = DisplayServer.get_name() == HEADLESS_DISPLAY
	var size: Vector2i = get_tree().root.size
	var sheets: int = 0
	for pass_index: int in PASSES.size():
		_shell.get_context().reduced_motion = PASSES[pass_index]["reduced"]
		if _screen.start_race(_setups[pass_index], _recordings[pass_index]) != OK:
			_finish(1, "CAMERA_CAPTURE_FAILED the race of %s cannot be set up"
					% PASSES[pass_index]["script"])
			return
		for stop: Dictionary in _stops_of(pass_index):
			var shot: Dictionary = stop["shot"]
			if stop["tick"] < 0:
				_failed_checks += 1
				_say("CAMERA_CAPTURE_SHOT id=%s state=%s frame=%d tick=none check=failed file=none"
						% [shot["id"], shot["state"], stop["frame"]])
				continue
			var cuts: int = _advance_to(stop["tick"])
			var record: Dictionary = _measure(stop, size, cuts)
			_records.append(record)
			if not record["check"]:
				_failed_checks += 1
			var file: String = "skipped-headless"
			if not headless:
				_label.text = _label_text(record)
				var image: Image = await _grab()
				file = _keep(image, record, size)
			record["file"] = file
			_say(_shot_line(record), true)
		for planned: Dictionary in _plan:
			if planned["pass"] != pass_index or not planned.has("frames"):
				continue
			sheets += 1
			var sheet_file: String = "skipped-headless"
			if not headless:
				sheet_file = await _save_sheet(planned, size)
			_say("CAMERA_CAPTURE_SHEET id=%s state=%s frames=%d step_ticks=%d first_tick=%d file=%s"
					% [planned["id"], planned["state"], planned["frames"], planned["step"],
					planned["tick"], sheet_file])
	var comparison_file: String = "skipped-headless"
	if not headless:
		comparison_file = await _save_comparison(size)
	_say("CAMERA_CAPTURE_COMPARISON shot=%s reference=%s file=%s" % [COMPARED_SHOT,
			REFERENCE_FILE, comparison_file])
	var singles: int = SHOTS.size() - sheets
	var wanted: int = singles + sheets + 1
	var camera: FollowCameraConfig = _screen.get_camera().get_config()
	var report: String = ("CAMERA_CAPTURE_RESULT shots=%d sheets=%d comparisons=1 frames=%d"
			+ " saved=%d of=%d failed_checks=%d size=%dx%d display=%s driver=%s method=%s"
			+ " tick_rate=%d camera=behind:%.1f,above:%.1f,fov:%.1f,pitch:%.1f commit=%s"
			+ " out_dir=%s cmp_dir=%s") % [
			singles, sheets, _records.size(), _saved, wanted, _failed_checks, size.x, size.y,
			DisplayServer.get_name(), RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(),
			_shell.get_context().simulation_config.ticks_per_second, camera.distance_behind_m,
			camera.height_above_m, camera.vertical_fov_degrees, camera.pitch_down_degrees,
			_commit, _out_dir, _cmp_dir]
	_finish(0 if _failed_checks == 0 and (headless or _saved == wanted) else 1, report)


## Steps the race of the screen until the state of `tick` is the one that is drawn: one tick
## more than the named one, because at fraction 0 the screen draws the state before the last
## one. The camera gets the interval of every tick, not only of the ticks that are captured.
## Returns the number of these frames in which the camera cut.
func _advance_to(tick: int) -> int:
	var driver: SimulationDriver = _screen.get_driver()
	var model: FollowCameraModel = _screen.get_camera().get_model()
	var cuts: int = 0
	while driver.is_running() and driver.get_current_state().tick <= tick:
		driver.advance(_tick_seconds)
		_screen.refresh_view(_tick_seconds)
		if model.was_cut():
			cuts += 1
	return cuts


## What the screen draws now, measured on its real nodes: the motion of the racer, the state
## of the camera, and where the racer and the horizon lie in the picture.
func _measure(stop: Dictionary, size: Vector2i, cuts: int) -> Dictionary:
	var shot: Dictionary = stop["shot"]
	var pass_index: int = shot["pass"]
	var slot: int = _recordings[pass_index].slot
	var driver: SimulationDriver = _screen.get_driver()
	var drawn: RaceState = (driver.get_previous_state() if driver.is_running()
			else driver.get_current_state())
	var race_tick: int = drawn.tick - drawn.start_tick
	var motion: MotionState = drawn.racer_of_slot(slot).motion
	var camera: FollowCamera = _screen.get_camera()
	var model: FollowCameraModel = camera.get_model()
	var racer: RacerStandIn = _screen.get_racer()
	var aspect: float = float(size.x) / float(size.y) if size.y > 0 else 16.0 / 9.0
	var view: Transform3D = ViewProjection.view_of(camera.global_transform)
	var tan_half: float = ViewProjection.tan_half(camera.fov)
	var bounds: Rect2 = ViewProjection.place_bounds(view * racer.global_transform, tan_half,
			aspect, _body_corners(racer, _params[pass_index]))
	var margins: Vector2 = ViewProjection.edge_margins(bounds)
	var level: Vector3 = -camera.global_basis.z
	level.y = 0.0
	var horizon: Vector3 = ViewProjection.place(view, tan_half, aspect,
			camera.global_position + level.normalized() * FAR_AWAY_M)
	var feet: Vector3 = ViewProjection.place(view, tan_half, aspect, racer.global_position)
	var reduced: bool = PASSES[pass_index]["reduced"]
	var state_ok: bool = (drawn.tick == stop["tick"]
			and is_equal_approx(racer.get_drawn_s(), motion.s)
			and margins.x >= 0.0 and margins.y >= 0.0
			and cuts == (1 if shot.get("cut", false) else 0))
	if stop["frame"] == 0:
		# A shot with an offset below zero shows the state before the one of its rule.
		var shown: bool = shows(shot, motion, race_tick)
		state_ok = state_ok and shown == (int(shot.get("offset", 0)) >= 0)
	if reduced:
		state_ok = state_ok and model.get_lift() == 0.0
	elif shot["rule"] == RULE_JUMP_APEX:
		state_ok = state_ok and model.get_lift() > 0.0
	return {
		"shot": shot, "id": shot["id"], "state": shot["state"], "frame": stop["frame"],
		"tick": stop["tick"], "race_tick": race_tick, "script": PASSES[pass_index]["script"],
		"seed": _recordings[pass_index].race_seed, "reduced": reduced, "check": state_ok,
		"s": motion.s, "lateral": motion.lateral, "height": motion.height, "mode": motion.mode,
		"recovery": motion.recovery, "speed": motion.forward_speed, "cuts": cuts,
		"lift": model.get_lift(), "camera_lateral": model.get_camera_lateral(),
		"share": camera.get_avoidance().get_share(), "racer": bounds, "feet_y": feet.y,
		"horizon_y": horizon.y, "file": "",
	}


## The eight corners of the box of the stand-in racer, in its own coordinates.
func _body_corners(racer: RacerStandIn, params: MovementParams) -> PackedVector3Array:
	var half_width: float = 0.5 * params.racer_width
	var half_length: float = 0.5 * params.racer_length
	var corners: PackedVector3Array = PackedVector3Array()
	for x: float in [-half_width, half_width]:
		for y: float in [0.0, racer.get_drawn_body_height()]:
			for z: float in [-half_length, half_length]:
				corners.append(Vector3(x, y, z))
	return corners


func _shot_line(record: Dictionary) -> String:
	var racer: Rect2 = record["racer"]
	return ("CAMERA_CAPTURE_SHOT id=%s state=%s frame=%d script=%s seed=%d reduced=%s tick=%d"
			+ " race_seconds=%.3f s=%.3f lateral=%.3f height=%.3f speed=%.2f mode=%d"
			+ " recovery=%d cuts=%d camera_lateral=%.3f lift=%.3f share=%.3f"
			+ " racer_x=%.3f..%.3f racer_y=%.3f..%.3f feet_y=%.3f horizon_y=%.3f"
			+ " check=%s file=%s") % [
			record["id"], record["state"], record["frame"], record["script"], record["seed"],
			record["reduced"], record["tick"], float(record["race_tick"]) * _tick_seconds,
			record["s"], record["lateral"], record["height"], record["speed"], record["mode"],
			record["recovery"], record["cuts"], record["camera_lateral"], record["lift"],
			record["share"], racer.position.x, racer.end.x, racer.position.y, racer.end.y,
			record["feet_y"], record["horizon_y"], "ok" if record["check"] else "failed",
			record["file"]]


## The image of the window once the state that was set has been drawn; null with
## `_grab_problem` if there is none.
func _grab() -> Image:
	_grab_problem = ""
	if not DisplayServer.window_can_draw():
		_grab_problem = "the window cannot draw (a locked desktop or a minimised window?)"
		return null
	for frame: int in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		_grab_problem = "the viewport returned no image"
		return null
	return image


## Saves the picture of a single shot, or keeps the frame of a contact sheet as a cell.
## Returns what the line of the shot names as its file.
func _keep(image: Image, record: Dictionary, size: Vector2i) -> String:
	if image == null:
		return "not-saved(%s)" % _grab_problem
	var shot: Dictionary = record["shot"]
	var id: String = shot["id"]
	if shot.has("frames"):
		image.convert(Image.FORMAT_RGB8)
		image.resize(CELL_SIZE.x, CELL_SIZE.y, Image.INTERPOLATE_LANCZOS)
		if not _cells.has(id):
			_cells[id] = []
		_cells[id].append({"image": image, "caption": _cell_caption(record)})
		return "sheet-frame"
	var path: String = _out_dir.path_join("%s_%s_%s_%dx%d.png" % [id, SUBJECT, shot["state"],
			size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	if id == COMPARED_SHOT:
		_compared_image = image.duplicate() as Image
		_compared_image.convert(Image.FORMAT_RGB8)
		_compared_image.resize(PANEL_SIZE.x, PANEL_SIZE.y, Image.INTERPOLATE_LANCZOS)
		_compared_record = record
	return path


## Writes an image as a PNG file. Returns an empty text on success, else the reason.
func _save_png(image: Image, path: String) -> String:
	if image == null or image.is_empty():
		return "no image for %s" % path
	var folder: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create %s (%s)" % [folder, error_string(folder_error)]
	var save_error: Error = image.save_png(path)
	if save_error != OK:
		return "cannot write %s (%s)" % [path, error_string(save_error)]
	return ""


func _camera_text() -> String:
	var camera: FollowCameraConfig = _screen.get_camera().get_config()
	return "follow camera %.1f m behind, %.1f m above, FOV %.1f, pitch %.1f down" % [
			camera.distance_behind_m, camera.height_above_m, camera.vertical_fov_degrees,
			camera.pitch_down_degrees]


## The text at the bottom of every picture of the window.
func _label_text(record: Dictionary) -> String:
	var frame_text: String = ""
	if record["shot"].has("frames"):
		frame_text = " frame %d" % record["frame"]
	return "%s | %s\n%s %s%s tick %d | %s seed %d%s | %s" % [LABEL_TEXT, LABEL_NOTE,
			record["id"], record["state"], frame_text, record["tick"], record["script"],
			record["seed"], " | reduced motion" if record["reduced"] else "", _camera_text()]


## The text of one cell of a contact sheet: the time since the first frame, where the racer
## is and where the camera is (metres across the route and metres up).
func _cell_caption(record: Dictionary) -> String:
	var first_tick: int = record["shot"]["tick"]
	return ("tick %d   t = %.2f s\nracer %+.2f m across, %.2f m up\n"
			+ "camera %+.2f m across, lift %+.2f m") % [record["tick"],
			float(record["tick"] - first_tick) * _tick_seconds, record["lateral"],
			record["height"], record["camera_lateral"], record["lift"]]


## Builds and saves the contact sheet of a shot from the cells that were kept.
## Returns the path, or `not-saved(reason)`.
func _save_sheet(planned: Dictionary, size: Vector2i) -> String:
	var id: String = planned["id"]
	var cells: Array = _cells.get(id, [])
	var frames: int = planned["frames"]
	if cells.size() != frames:
		return "not-saved(%d of %d frames)" % [cells.size(), frames]
	var rows: int = ceili(float(frames) / float(SHEET_COLUMNS))
	var sheet_size: Vector2i = Vector2i(SHEET_COLUMNS * CELL_SIZE.x,
			SHEET_HEADER_PX + rows * CELL_SIZE.y)
	var layout: Control = _make_layout(sheet_size)
	var pass_index: int = planned["pass"]
	var step: int = planned["step"]
	layout.add_child(_make_text(("%s %s, %s: %d frames, every %d ticks (%.3f s) from tick %d"
			+ " | %s seed %d | frames of %dx%d | %s %s\n%s | %s | %s") % [id, SUBJECT,
			planned["state"], frames, step, float(step) * _tick_seconds, planned["tick"],
			PASSES[pass_index]["script"], _recordings[pass_index].race_seed, size.x, size.y,
			TASK_ID, _commit, LABEL_TEXT, LABEL_NOTE, _camera_text()], 20, Vector2(12.0, 4.0),
			TEXT_COLOR))
	for index: int in cells.size():
		@warning_ignore("integer_division")
		var at: Vector2 = Vector2(float((index % SHEET_COLUMNS) * CELL_SIZE.x),
				float(SHEET_HEADER_PX + (index / SHEET_COLUMNS) * CELL_SIZE.y))
		layout.add_child(_make_picture(cells[index]["image"], at))
		layout.add_child(_make_text(cells[index]["caption"], 16, at + Vector2(8.0, 4.0),
				PLAIN_TEXT_COLOR))
	var image: Image = await _render_layout(layout, sheet_size)
	var path: String = _out_dir.path_join("%s_%s_%s_%dx%d_sheet.png" % [id, SUBJECT,
			planned["state"], size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	return path


## Builds and saves the side-by-side picture: the reference beside the capture of
## `COMPARED_SHOT`, and below them the same two with the horizon and the box of the racer
## marked. Returns the path, or `not-saved(reason)`.
func _save_comparison(size: Vector2i) -> String:
	if _compared_image == null:
		return "not-saved(no picture of %s)" % COMPARED_SHOT
	var reference: Image = Image.load_from_file(ProjectSettings.globalize_path(REFERENCE_PATH))
	if reference == null or reference.is_empty():
		return "not-saved(cannot read %s)" % REFERENCE_PATH
	var reference_panel: Image = _fit_panel(reference)
	var layout_size: Vector2i = Vector2i(2 * PANEL_SIZE.x, CMP_HEADER_PX + CMP_LABEL_PX
			+ 2 * PANEL_SIZE.y + CMP_MARKS_LABEL_PX + CMP_FOOTER_PX)
	var layout: Control = _make_layout(layout_size)
	layout.add_child(_make_text(("FRAMING COMPARISON: where the racer stands in the picture,"
			+ " where the horizon lies, how much of the way ahead is seen. Nothing else is"
			+ " compared.\nThe in-engine panels show %s: %s, not final.")
			% [LABEL_TEXT, LABEL_NOTE], 22, Vector2(12.0, 4.0), TEXT_COLOR))
	var racer: Rect2 = _compared_record["racer"]
	var horizon_y: float = _compared_record["horizon_y"]
	var left: float = 0.0
	var right: float = float(PANEL_SIZE.x)
	var first_row: float = float(CMP_HEADER_PX + CMP_LABEL_PX)
	var second_row: float = first_row + float(PANEL_SIZE.y + CMP_MARKS_LABEL_PX)
	var first_text: float = float(CMP_HEADER_PX) + 3.0
	var second_text: float = first_row + float(PANEL_SIZE.y) + 3.0
	var reference_label: String = "REFERENCE (concept art, not in-engine): %s" % REFERENCE_FILE
	var engine_label: String = "IN-ENGINE: %s %s %s %dx%d seed %d" % [TASK_ID, COMPARED_SHOT,
			_commit, size.x, size.y, _compared_record["seed"]]
	layout.add_child(_make_text(reference_label, 20, Vector2(left + 10.0, first_text),
			PLAIN_TEXT_COLOR))
	layout.add_child(_make_text(engine_label, 20, Vector2(right + 10.0, first_text),
			PLAIN_TEXT_COLOR))
	layout.add_child(_make_picture(reference_panel, Vector2(left, first_row)))
	layout.add_child(_make_picture(_compared_image, Vector2(right, first_row)))
	layout.add_child(_make_text(("%s\nmarked by eye (docs/VISUAL_REFERENCE_MAP.md 2.2):\n"
			+ "athlete x %.0f to %.0f %%, y %.0f to %.0f %%; horizon at %.0f %% from the top") % [
			reference_label, 100.0 * REFERENCE_ATHLETE.position.x,
			100.0 * REFERENCE_ATHLETE.end.x, 100.0 * REFERENCE_ATHLETE.position.y,
			100.0 * REFERENCE_ATHLETE.end.y, 100.0 * REFERENCE_HORIZON_Y], 20,
			Vector2(left + 10.0, second_text), PLAIN_TEXT_COLOR))
	layout.add_child(_make_text(("%s\nmeasured from the camera:\nstand-in racer x %.1f to"
			+ " %.1f %%, y %.1f to %.1f %%; horizon at %.1f %% from the top") % [engine_label,
			100.0 * racer.position.x, 100.0 * racer.end.x, 100.0 * racer.position.y,
			100.0 * racer.end.y, 100.0 * horizon_y], 20, Vector2(right + 10.0, second_text),
			PLAIN_TEXT_COLOR))
	layout.add_child(_make_picture(reference_panel, Vector2(left, second_row)))
	layout.add_child(_make_picture(_compared_image, Vector2(right, second_row)))
	_add_marks(layout, Vector2(left, second_row), REFERENCE_ATHLETE, REFERENCE_HORIZON_Y)
	_add_marks(layout, Vector2(right, second_row), racer, horizon_y)
	layout.add_child(_make_text(("%s (starting ranges of MASTER 6: 7 to 9 m behind, 4 to 5 m"
			+ " above, FOV 60 to 65, pitch 15 to 22 down)\n%s tick %d | yellow marks: the"
			+ " horizon and the box around the athlete | reference numbers by eye, in-engine"
			+ " numbers computed") % [_camera_text(), _compared_record["script"],
			_compared_record["tick"]], 20,
			Vector2(12.0, float(layout_size.y - CMP_FOOTER_PX) + 4.0), TEXT_COLOR))
	var image: Image = await _render_layout(layout, layout_size)
	var path: String = _cmp_dir.path_join("cmp_%s_%s_%dx%d.png" % [COMPARED_SHOT,
			REFERENCE_SLUG, size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	return path


## The reference scaled uniformly to the height of a panel; a missing pixel column is padded
## and an extra one cropped at the edges, centred (VISUAL_REFERENCE_MAP 4.5). Never stretched.
func _fit_panel(reference: Image) -> Image:
	var scaled: Image = reference.duplicate() as Image
	scaled.convert(Image.FORMAT_RGB8)
	var width: int = roundi(float(reference.get_width()) * float(PANEL_SIZE.y)
			/ float(reference.get_height()))
	scaled.resize(width, PANEL_SIZE.y, Image.INTERPOLATE_LANCZOS)
	var panel: Image = Image.create_empty(PANEL_SIZE.x, PANEL_SIZE.y, false, Image.FORMAT_RGB8)
	panel.fill(Color.BLACK)
	@warning_ignore("integer_division")
	var source_x: int = maxi(0, (width - PANEL_SIZE.x) / 2)
	@warning_ignore("integer_division")
	var target_x: int = maxi(0, (PANEL_SIZE.x - width) / 2)
	panel.blit_rect(scaled, Rect2i(source_x, 0, mini(width, PANEL_SIZE.x), PANEL_SIZE.y),
			Vector2i(target_x, 0))
	return panel


## A yellow line at the horizon and a yellow box around the athlete, on the panel at `at`.
func _add_marks(layout: Control, at: Vector2, athlete: Rect2, horizon_y: float) -> void:
	var line: ColorRect = ColorRect.new()
	line.color = MARK_COLOR
	line.position = at + Vector2(0.0, horizon_y * float(PANEL_SIZE.y) - 1.0)
	line.size = Vector2(float(PANEL_SIZE.x), 2.0)
	layout.add_child(line)
	var box: ReferenceRect = ReferenceRect.new()
	box.editor_only = false
	box.border_color = MARK_COLOR
	box.border_width = 3.0
	box.position = at + athlete.position * Vector2(PANEL_SIZE)
	box.size = athlete.size * Vector2(PANEL_SIZE)
	layout.add_child(box)


func _make_layout(layout_size: Vector2i) -> Control:
	var layout: Control = Control.new()
	layout.name = "Layout"
	layout.size = Vector2(layout_size)
	var background: ColorRect = ColorRect.new()
	background.color = BACKGROUND_COLOR
	background.size = Vector2(layout_size)
	layout.add_child(background)
	return layout


func _make_picture(image: Image, at: Vector2) -> TextureRect:
	var picture: TextureRect = TextureRect.new()
	picture.texture = ImageTexture.create_from_image(image)
	picture.position = at
	picture.size = Vector2(image.get_size())
	return picture


func _make_text(text: String, font_size: int, at: Vector2, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_color_override(&"font_outline_color", OUTLINE_COLOR)
	label.add_theme_constant_override(&"outline_size", 6)
	return label


## Draws a layout of pictures and texts once, in a viewport of its own size, and returns the
## image. The window of the game is not involved: a sheet is 1920 wide at every window size.
func _render_layout(layout: Control, layout_size: Vector2i) -> Image:
	var viewport: SubViewport = SubViewport.new()
	viewport.name = "LayoutViewport"
	viewport.size = layout_size
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	viewport.add_child(layout)
	for frame: int in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	remove_child(viewport)
	viewport.queue_free()
	return image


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
	_label.offset_top = -92.0
	_label.offset_bottom = -16.0
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	# Small enough for the longest second line (the shot with the reduced motion flag).
	_label.add_theme_font_size_override(&"font_size", 24)
	_label.add_theme_color_override(&"font_color", TEXT_COLOR)
	_label.add_theme_color_override(&"font_outline_color", OUTLINE_COLOR)
	_label.add_theme_constant_override(&"outline_size", 8)
	layer.add_child(_label)


func _finish(exit_code: int, report_line: String) -> void:
	_finished = true
	_say(report_line)
	var log_problem: String = _write_log()
	if log_problem != "":
		exit_code = 1
		report_line = "CAMERA_CAPTURE_FAILED %s" % log_problem
		_say(report_line)
	run_finished.emit(exit_code, report_line)
	if not embedded:
		get_tree().quit(exit_code)


## Writes the lines of the run into the file of `--log`. Returns an empty text on success or
## without such a file, else the reason.
func _write_log() -> String:
	if _log_path == "":
		return ""
	var folder: String = _log_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create %s (%s)" % [folder, error_string(folder_error)]
	var file: FileAccess = FileAccess.open(_log_path, FileAccess.WRITE)
	if file == null:
		return "cannot write %s (%s)" % [_log_path, error_string(FileAccess.get_open_error())]
	file.store_string("\n".join(_log_lines) + "\n")
	file.close()
	return ""


## Prints a line and keeps it for the file of `--log`. A line of `detail` (one frame) is not
## printed when such a file is written.
func _say(text: String, detail: bool = false) -> void:
	_log_lines.append(text)
	if not embedded and not (detail and _log_path != ""):
		print(text)
