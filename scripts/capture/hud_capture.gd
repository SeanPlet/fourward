extends Node
## Capture fixture of the race HUD (scenes/capture/hud_capture.tscn; task 01-hud-shell;
## docs/VISUAL_REFERENCE_MAP.md sections 3.3, 3.4 and 4). It builds the real application shell
## with the real race screen and its HUD, and plays races in it whose racers are all driven by
## recorded input scripts, tick by tick (no AI): the shown racer by its own script, each rival
## by the script of its slot (`RaceScreen.start_race`). At planned ticks it checks that the HUD
## shows the state of that tick, measures where its panels stand on the canvas, and saves the
## picture of the window. Comparison sheets place the four-racer race beside the approved
## live-race picture and beside the live-race pictures of pitch pages 2 and 6.
##
## Every picture is labelled as an in-engine capture with temporary assets: such captures are
## valid for mechanics gates only (13 section 3). The races of the shots are fixed (scripts,
## slots and seeds), and their ticks are found by a first pass over a race of the same set-up
## with fixed rules, so the same scripts give the same ticks in every run.
##
## User arguments (after `--`):
##   --out-dir=<res path>   folder of the pictures (required)
##   --cmp-dir=<res path>   folder of the comparison sheets (required)
##   --commit=<text>        the commit that the labels name; default `unknown`
##   --log=<res path>       a text file that receives every line of the run; the lines of the
##                          shots are then written there only and not printed
##   --shots=<states>       only these shots, by state, joined by commas; default all
## One line per shot starts with HUD_CAPTURE_SHOT, one per comparison with
## HUD_CAPTURE_COMPARISON and the last line with HUD_CAPTURE_RESULT. Exit code 0 only if every
## check held and every file was saved. A headless run draws nothing: it checks the shots,
## saves no picture and says so. A window wider than 16:9 is the ultrawide layout check of
## docs/VISUAL_REFERENCE_MAP.md 4.1: its pictures are named `uw_...` and it makes no comparison.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const PITCH_FOLDER: String = "res://Fourward_Development_Pack_V5_3/references/approved_pitch/"
const TASK_ID: String = "01-hud-shell"
const SUBJECT: String = "race-hud"
const ARG_OUT_DIR: String = "out-dir"
const ARG_CMP_DIR: String = "cmp-dir"
const ARG_COMMIT: String = "commit"
const ARG_LOG: String = "log"
const ARG_SHOTS: String = "shots"
const DEFAULT_COMMIT: String = "unknown"
const RES_PREFIX: String = "res://"
const HEADLESS_DISPLAY: String = "headless"
const LABEL_TEXT: String = ("IN-ENGINE | TEMPORARY ASSETS: placeholder racer and athletes,"
		+ " greybox course, engine font | not production art")
## A name of 24 characters (08 section 7: "long labels").
const LONG_NAME: String = "MAXIMILIANA-ALEXANDRA XV"
## Frames that are drawn after the state was set and before the image is taken.
const SETTLE_FRAMES: int = 2
## The aspect of the base layout; a window wider than this is the ultrawide layout check.
const BASE_ASPECT: float = 16.0 / 9.0
const ASPECT_TOLERANCE: float = 0.01
const ULTRAWIDE_PREFIX: String = "uw_"
## The centre corridor that no HUD control may cover, except the countdown (shares of the
## canvas; the layout rule of the task).
const CENTRE: Rect2 = Rect2(0.25, 0.20, 0.5, 0.6)
## A finish time of an event and one computed from its tick and fraction may differ by the
## rounding of one millisecond.
const FINISH_TOLERANCE_MS: int = 1

## What the state of a tick must show for a shot (`rule`).
const RULE_COUNTDOWN: StringName = &"countdown"
const RULE_RACE_TIME: StringName = &"race-time"
const RULE_PLACE_CHANGE: StringName = &"place-change"
const RULE_RECOVERY: StringName = &"recovery"
const RULE_ENDED: StringName = &"ended"

## The races, in this order: `shown` is the script of the racer that the screen shows (the
## local racer of the HUD), `rivals` the scripts of the other racers, each driving the racer
## of its own slot; `long_name` gives the shown racer the name of 24 characters. Every script
## of a race was recorded at the same speed. In the races of four the local racer is ECHO
## (slot 3), as in the approved picture (docs/VISUAL_REFERENCE_MAP.md 4.2).
const PASSES: Array[Dictionary] = [
	{"name": "one-racer", "shown": "clean_01", "rivals": []},
	{"name": "two-racers", "shown": "clean_05", "rivals": ["clean_01"]},
	{"name": "four-racers", "shown": "clean_09",
			"rivals": ["recovery_minor", "clean_05", "clean_07"]},
	{"name": "four-racers-long-name", "shown": "clean_09",
			"rivals": ["recovery_minor", "clean_05", "clean_07"], "long_name": true},
	{"name": "four-racers-recovery", "shown": "recovery_major",
			"rivals": ["clean_05", "clean_07", "clean_09"]},
]
## The shots, by state (unique; the state of the file name), with the catalogue id of the
## file name (docs/VISUAL_REFERENCE_MAP.md 3.3 and 3.4), the race and the rule that finds the
## tick: the first tick whose state shows the rule, moved by `offset` ticks and by
## `after_seconds`, or with `middle` the middle one of the first run of ticks that show it.
## RULE_COUNTDOWN: the countdown value `value` (0 is GO). RULE_RACE_TIME: `seconds` after the
## start. RULE_PLACE_CHANGE: the first change of the place of the local racer after the
## start (the rank swap). RULE_RECOVERY: a major recovery of the local racer. RULE_ENDED: the
## end of the race.
const SHOTS: Array[Dictionary] = [
	{"state": "countdown-3", "catalogue": "c04", "pass": 2, "rule": RULE_COUNTDOWN, "value": 3},
	{"state": "go", "catalogue": "c04", "pass": 2, "rule": RULE_COUNTDOWN, "value": 0,
			"after_seconds": 0.25},
	{"state": "one-racer", "catalogue": "c05", "pass": 0, "rule": RULE_RACE_TIME,
			"seconds": 10.0},
	{"state": "two-racers", "catalogue": "c05", "pass": 1, "rule": RULE_RACE_TIME,
			"seconds": 10.0},
	{"state": "four-racers-before-swap", "catalogue": "c05", "pass": 2,
			"rule": RULE_PLACE_CHANGE, "offset": -1},
	{"state": "four-racers-after-swap", "catalogue": "c05", "pass": 2,
			"rule": RULE_PLACE_CHANGE, "after_seconds": 0.5},
	{"state": "long-name", "catalogue": "c05", "pass": 3, "rule": RULE_RACE_TIME,
			"seconds": 10.0},
	{"state": "recovery-major", "catalogue": "c05", "pass": 4, "rule": RULE_RECOVERY,
			"middle": true},
	{"state": "finish", "catalogue": "c05", "pass": 2, "rule": RULE_ENDED},
]
## The shot that stands beside the references in the comparison sheets.
const COMPARED_STATE: String = "four-racers-after-swap"
## The references of the comparison sheets. A pitch page holds the live-race picture inside
## its layout: `inside` is a point of that picture, from which the picture is found
## (`picture_rect`), and only the picture is compared, at its own aspect ratio.
const REFERENCES: Array[Dictionary] = [
	{"file": "17_live_race.png", "slug": "17-live-race", "part": "the whole picture"},
	{"file": "page-02.png", "slug": "page-02", "part": "the live-race picture with its HUD",
			"inside": Vector2i(520, 360)},
	{"file": "page-06.png", "slug": "page-06", "part": "the live-race picture with its HUD",
			"inside": Vector2i(560, 370)},
]
## The page background of pitch pages 2 to 12, flat (docs/VISUAL_REFERENCE_MAP.md 6.1:
## #101320), the largest channel difference that still counts as background, and the run of
## background pixels that ends the picture.
const PAGE_BACKGROUND: Color = Color(16.0 / 255.0, 19.0 / 255.0, 32.0 / 255.0)
const BACKGROUND_TOLERANCE: float = 4.0 / 255.0
const BACKGROUND_RUN: int = 6
## What a comparison sheet lists under its panels: every difference from the reference that
## is known, with the phase that owns it (docs/plans/PHASE_01.md; task 01-hud-shell).
const DIFFERENCES: PackedStringArray = [
	"Portraits in the rows and athlete emblems: Phase 07. Rival athletes are not drawn in the"
			+ " world yet (Phase 07 athletes; the rivals run on recorded scripts, not drawn).",
	"Display type: the engine font in a bold italic variation stands in for the licensed"
			+ " font (KI-008). Final HUD art, textures and motion polish: Phase 09.",
	"FLOW: empty state with unlit segments, no value, combo or readiness text until Phase 02"
			+ " gives FLOW a source. Module icon and cooldown: Phase 06 (slot hidden).",
	"Scenery, crowd, trains, banners and lighting of Metro Madness: Phase 08 (greybox here).",
	"Example values of the art are replaced by real state (VISUAL_REFERENCE_MAP 5): RACE n,"
			+ " not LAP 1/3; real race time; real km/h (12 m/s = 043); point-to-point progress.",
]

## The layout of a comparison sheet, in pixels: two panels of 960x540 side by side (4.5).
const PANEL_SIZE: Vector2i = Vector2i(960, 540)
const CMP_HEADER_PX: int = 72
const CMP_LABEL_PX: int = 64
const CMP_FOOTER_LINE_PX: int = 32
const CMP_FOOTER_TOP_PX: int = 12
const BACKGROUND_COLOR: Color = Color(0.08, 0.08, 0.1)
const TEXT_COLOR: Color = Color(1.0, 0.86, 0.2)
const PLAIN_TEXT_COLOR: Color = Color(0.95, 0.95, 0.95)
const OUTLINE_COLOR: Color = Color(0.05, 0.05, 0.05)

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded fixture prints nothing and never quits the engine.
var embedded: bool = false

var _out_dir: String = ""
var _cmp_dir: String = ""
var _commit: String = DEFAULT_COMMIT
var _log_path: String = ""
var _wanted: PackedStringArray = PackedStringArray()
var _log_lines: PackedStringArray = PackedStringArray()
var _shell: GameManager = null
var _screen: RaceScreen = null
var _roster: HudRoster = null
var _shown: Array[RaceInputScript] = []
var _rivals: Array[Array] = []
var _setups: Array[RaceSetup] = []
var _tick_seconds: float = 0.0
var _label: Label = null
var _plan: Array[Dictionary] = []
var _records: Array[Dictionary] = []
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
		_finish(1, "HUD_CAPTURE_FAILED %s" % "; ".join(problems))
		return
	_run()


func is_finished() -> bool:
	return _finished


## The shots that are taken, with the ticks that the first pass found: the entries of `SHOTS`,
## each with `tick` (the tick whose state the HUD shows in the picture; -1 if the race never
## shows the rule of the shot).
func get_plan() -> Array[Dictionary]:
	return _plan


## What the fixture measured at each shot, in the order in which they were taken: `state`,
## `tick`, `check`, `problems`, the texts that the HUD showed (`rank`, `rows`, `race`, `time`,
## `speed`, `countdown`, `end`), the panel rects on the canvas (`rects`), `canvas`,
## `smallest_text_px` (on the screen) and `file`.
func get_records() -> Array[Dictionary]:
	return _records


## The real shell that the fixture built, and its race screen.
func get_shell() -> GameManager:
	return _shell


func get_race_screen() -> RaceScreen:
	return _screen


## The rect of the live-race picture on a pitch page: from the point `inside` of it, outward
## along its row and its column, up to the first run of `BACKGROUND_RUN` pixels of the flat
## page background.
static func picture_rect(page: Image, inside: Vector2i) -> Rect2i:
	var left: int = _edge(page, inside, Vector2i.LEFT)
	var right: int = _edge(page, inside, Vector2i.RIGHT)
	var top: int = _edge(page, inside, Vector2i.UP)
	var bottom: int = _edge(page, inside, Vector2i.DOWN)
	return Rect2i(left, top, right - left + 1, bottom - top + 1)


## The last pixel of the picture from `inside` in `direction`, as x for a row, y for a column.
static func _edge(page: Image, inside: Vector2i, direction: Vector2i) -> int:
	var bounds: Rect2i = Rect2i(Vector2i.ZERO, page.get_size())
	var at: Vector2i = inside
	var last_inside: Vector2i = inside
	var run: int = 0
	while bounds.has_point(at):
		if _is_background(page.get_pixelv(at)):
			run += 1
			if run >= BACKGROUND_RUN:
				break
		else:
			run = 0
			last_inside = at
		at += direction
	return last_inside.x if direction.x != 0 else last_inside.y


static func _is_background(color: Color) -> bool:
	return (absf(color.r - PAGE_BACKGROUND.r) <= BACKGROUND_TOLERANCE
			and absf(color.g - PAGE_BACKGROUND.g) <= BACKGROUND_TOLERANCE
			and absf(color.b - PAGE_BACKGROUND.b) <= BACKGROUND_TOLERANCE)


func _read_arguments() -> PackedStringArray:
	var problems: PackedStringArray = user_args.problems()
	var known: PackedStringArray = [ARG_OUT_DIR, ARG_CMP_DIR, ARG_COMMIT, ARG_LOG, ARG_SHOTS]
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
	var states: PackedStringArray = PackedStringArray()
	for shot: Dictionary in SHOTS:
		states.append(shot["state"])
	_wanted = states
	if user_args.has(ARG_SHOTS):
		_wanted = PackedStringArray()
		for state: String in user_args.get_text(ARG_SHOTS).split(",", false):
			if not states.has(state):
				problems.append("unknown shot: %s" % state)
			elif not _wanted.has(state):
				_wanted.append(state)
		if _wanted.is_empty() and problems.is_empty():
			problems.append("--%s names no shot" % ARG_SHOTS)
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


## Builds the shell, loads the scripts of the races and plans the shots.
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
	_roster = _screen.get_hud().get_roster()
	var context: AppContext = _shell.get_context()
	for entry: Dictionary in PASSES:
		var shown: RaceInputScript = _load_script(entry["shown"])
		if shown == null:
			return PackedStringArray(["the recorded script %s does not load" % entry["shown"]])
		var rivals: Array[RaceInputScript] = []
		var slots: Array[int] = [shown.slot]
		for script_name: String in entry["rivals"]:
			var rival: RaceInputScript = _load_script(script_name)
			if rival == null:
				return PackedStringArray(["the recorded script %s does not load" % script_name])
			rivals.append(rival)
			slots.append(rival.slot)
		slots.sort()
		var race_setup: RaceSetup = ScriptedRaceRuns.setup_for(shown, context)
		race_setup.racer_slots = PackedInt32Array(slots)
		_shown.append(shown)
		_rivals.append(rivals)
		_setups.append(race_setup)
	_tick_seconds = context.simulation_config.tick_seconds()
	_plan = _plan_shots()
	# From here on the fixture advances the race: the frame time of the engine moves nothing.
	_screen.get_driver().auto_advance = false
	_add_label()
	return PackedStringArray()


func _load_script(script_name: String) -> RaceInputScript:
	return load(SCRIPT_FOLDER + script_name + ".tres") as RaceInputScript


## The first pass: a race of the set-up and scripts of each race that has a wanted shot,
## stepped until every such shot has its tick.
func _plan_shots() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for shot: Dictionary in SHOTS:
		if not _wanted.has(shot["state"]):
			continue
		var planned: Dictionary = shot.duplicate()
		planned["tick"] = -1
		planned["from"] = -1
		planned["from_place"] = -1
		plan.append(planned)
	for pass_index: int in PASSES.size():
		_plan_pass(pass_index, plan)
	return plan


func _plan_pass(pass_index: int, plan: Array[Dictionary]) -> void:
	var open: Array[Dictionary] = []
	for planned: Dictionary in plan:
		if planned["pass"] == pass_index:
			open.append(planned)
	if open.is_empty():
		return
	var race_setup: RaceSetup = _setups[pass_index]
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		return
	var players: Array[InputScriptPlayer] = _players_of(pass_index, simulation.get_start_tick())
	var slot: int = _shown[pass_index].slot
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks() + 1
	var left: int = open.size() - _settle(open, state, slot)
	while left > 0 and state.phase != RaceState.Phase.ENDED and simulation.get_tick() <= last_tick:
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_state_to(state)
		left -= _settle(open, state, slot)


func _players_of(pass_index: int, start_tick: int) -> Array[InputScriptPlayer]:
	var config: SimulationConfig = _setups[pass_index].config
	var players: Array[InputScriptPlayer] = [
			InputScriptPlayer.new(_shown[pass_index], config, start_tick)]
	for rival: RaceInputScript in _rivals[pass_index]:
		players.append(InputScriptPlayer.new(rival, config, start_tick))
	return players


## Gives the shots that the state settles their tick. Returns how many were settled.
func _settle(open: Array[Dictionary], state: RaceState, slot: int) -> int:
	var settled: int = 0
	for planned: Dictionary in open:
		if planned["tick"] >= 0:
			continue
		var tick: int = _picked_tick(planned, state, slot)
		if tick >= 0:
			planned["tick"] = tick
			settled += 1
	return settled


## The tick of a shot once the state of a race settles it, else -1.
func _picked_tick(planned: Dictionary, state: RaceState, slot: int) -> int:
	var config: SimulationConfig = _setups[planned["pass"]].config
	var after: int = int(planned.get("offset", 0))
	# Only a shot that names a time moves by it: `seconds_to_ticks` gives at least one tick.
	if planned.has("after_seconds"):
		after += config.seconds_to_ticks(float(planned["after_seconds"]))
	if planned["rule"] == RULE_PLACE_CHANGE and state.tick <= state.start_tick:
		planned["from_place"] = state.place_of(slot)
		return -1
	var shown: bool = shows(planned, state, slot)
	if planned.get("middle", false):
		var from: int = planned["from"]
		if shown:
			if from < 0:
				planned["from"] = state.tick
			return -1
		@warning_ignore("integer_division")
		return (from + state.tick - 1) / 2 if from >= 0 else -1
	return state.tick + after if shown else -1


## True if a state shows what the rule of a shot names, for the racer of `slot`.
func shows(planned: Dictionary, state: RaceState, slot: int) -> bool:
	var config: SimulationConfig = _setups[planned["pass"]].config
	var racer: RacerState = state.racer_of_slot(slot)
	match planned["rule"]:
		RULE_COUNTDOWN:
			var go_ticks: int = config.seconds_to_ticks(_screen.get_hud().get_config().go_seconds)
			return HudFormat.countdown_value(state, config.ticks_per_second,
					go_ticks) == int(planned["value"])
		RULE_RACE_TIME:
			return (state.phase == RaceState.Phase.RACING and state.tick - state.start_tick
					== config.seconds_to_ticks(float(planned["seconds"])))
		RULE_PLACE_CHANGE:
			return (state.tick > state.start_tick and int(planned["from_place"]) > 0
					and state.place_of(slot) != int(planned["from_place"]))
		RULE_RECOVERY:
			return racer != null and racer.motion.recovery == MotionState.Recovery.MAJOR
		RULE_ENDED:
			return state.phase == RaceState.Phase.ENDED
	return false


## The shots of one race, in the order of their ticks.
func _stops_of(pass_index: int) -> Array[Dictionary]:
	var stops: Array[Dictionary] = []
	for planned: Dictionary in _plan:
		if planned["pass"] == pass_index:
			stops.append(planned)
	stops.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["tick"] != second["tick"]:
			return first["tick"] < second["tick"]
		return first["state"] < second["state"])
	return stops


func _run() -> void:
	var headless: bool = DisplayServer.get_name() == HEADLESS_DISPLAY
	var size: Vector2i = get_tree().root.size
	var ultrawide: bool = (size.y > 0
			and float(size.x) / float(size.y) > BASE_ASPECT + ASPECT_TOLERANCE)
	for pass_index: int in PASSES.size():
		var stops: Array[Dictionary] = _stops_of(pass_index)
		if stops.is_empty():
			continue
		if not _start_pass(pass_index):
			_finish(1, "HUD_CAPTURE_FAILED the race %s cannot be set up"
					% PASSES[pass_index]["name"])
			return
		for planned: Dictionary in stops:
			if planned["tick"] < 0:
				_failed_checks += 1
				_say("HUD_CAPTURE_SHOT state=%s tick=none check=failed file=none"
						% planned["state"])
				continue
			_advance_to(planned["tick"])
			var record: Dictionary = _measure(planned, size)
			var file: String = "skipped-headless"
			if not headless:
				_label.text = _label_text(record, size)
				var image: Image = await _grab()
				# The panels are measured again as they were drawn: containers lay out their
				# children in the frames before the picture.
				_measure_layout(record, size)
				file = _keep(image, record, size, ultrawide)
			record["file"] = file
			_records.append(record)
			if not record["check"]:
				_failed_checks += 1
			_say(_shot_line(record), true)
	var comparisons: int = 0
	if not ultrawide and _wanted.has(COMPARED_STATE):
		for reference: Dictionary in REFERENCES:
			comparisons += 1
			var file: String = "skipped-headless"
			var part: String = "-"
			if not headless:
				var outcome: Dictionary = await _save_comparison(reference, size)
				file = outcome["file"]
				part = outcome["part"]
			_say("HUD_CAPTURE_COMPARISON shot=%s reference=%s part=%s file=%s"
					% [COMPARED_STATE, reference["file"], part, file])
	var wanted: int = _plan.size() + comparisons
	var report: String = ("HUD_CAPTURE_RESULT shots=%d comparisons=%d saved=%d of=%d"
			+ " failed_checks=%d size=%dx%d canvas=%s ultrawide=%s display=%s driver=%s"
			+ " method=%s tick_rate=%d commit=%s out_dir=%s cmp_dir=%s") % [
			_records.size(), comparisons, _saved, wanted, _failed_checks, size.x, size.y,
			_canvas_text(), ultrawide, DisplayServer.get_name(),
			RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(),
			_shell.get_context().simulation_config.ticks_per_second, _commit, _out_dir, _cmp_dir]
	var complete: bool = _records.size() == _plan.size()
	_finish(0 if _failed_checks == 0 and complete and (headless or _saved == wanted) else 1,
			report)


## Starts a race on the screen with the roster of its pass.
func _start_pass(pass_index: int) -> bool:
	var roster: HudRoster = _roster
	if PASSES[pass_index].get("long_name", false):
		roster = _roster.with_name(_shown[pass_index].slot, LONG_NAME)
	_screen.get_hud().set_roster(roster)
	var rivals: Array[RaceInputScript] = []
	rivals.assign(_rivals[pass_index])
	return _screen.start_race(_setups[pass_index], _shown[pass_index], rivals) == OK


## Steps the race of the screen until the HUD shows the state of `tick` (the HUD shows the
## state of the last tick; the racer is drawn between the last two). Each step hands the tick
## interval to the screen, so the camera and the rows of the HUD live through the same time as
## the race.
func _advance_to(tick: int) -> void:
	var driver: SimulationDriver = _screen.get_driver()
	while driver.is_running() and driver.get_current_state().tick < tick:
		driver.advance(_tick_seconds)
		_screen.refresh_view(_tick_seconds)


## What the HUD shows now, measured on its real nodes, against what the state of the tick
## says it must show.
func _measure(planned: Dictionary, size: Vector2i) -> Dictionary:
	var pass_index: int = planned["pass"]
	var config: SimulationConfig = _setups[pass_index].config
	var tps: int = config.ticks_per_second
	var hud: RaceHud = _screen.get_hud()
	var hud_config: HudConfig = hud.get_config()
	var state: RaceState = _screen.get_driver().get_current_state()
	var slot: int = _screen.get_racer_slot()
	var racer: RacerState = state.racer_of_slot(slot)
	var problems: PackedStringArray = PackedStringArray()
	var rank_panel: HudRankPanel = hud.get_rank_panel()
	var race_panel: HudRacePanel = hud.get_race_panel()
	var speed_panel: HudSpeedPanel = hud.get_speed_panel()
	var end_panel: HudEndPanel = hud.get_end_panel()
	var countdown: String = hud.get_countdown().text if hud.get_countdown().visible else ""
	var expected_countdown: String = HudFormat.countdown_text(HudFormat.countdown_value(state,
			tps, config.seconds_to_ticks(hud_config.go_seconds)))
	_expect(problems, "tick", state.tick, planned["tick"])
	_expect(problems, "rule", shows(planned, state, slot),
			int(planned.get("offset", 0)) >= 0)
	_expect(problems, "rank", rank_panel.get_rank_text(), HudFormat.rank_text(
			state.place_of(slot), state.racers.size()))
	_expect(problems, "rows", rank_panel.get_row_order(), state.ranking)
	for index: int in state.ranking.size():
		var row: HudRankRow = rank_panel.get_row(state.ranking[index])
		_expect(problems, "row %d place" % state.ranking[index], row.get_place_text(),
				str(index + 1))
		_expect(problems, "row %d local" % state.ranking[index], row.is_local(),
				state.ranking[index] == slot)
	_expect(problems, "race", race_panel.get_race_text(), HudFormat.race_text(state.race_id))
	var time_ms: int = hud.get_view_model().get_time_ms()
	var expected_ms: int = HudFormat.time_ms(state.tick - state.start_tick, tps)
	if racer != null and racer.finished:
		expected_ms = HudFormat.time_ms(racer.finish_tick - state.start_tick, tps,
				racer.finish_fraction)
	if absi(time_ms - expected_ms) > (FINISH_TOLERANCE_MS if racer.finished else 0):
		problems.append("time: shows %d ms, the state says %d ms" % [time_ms, expected_ms])
	_expect(problems, "time text", race_panel.get_time_text(), HudFormat.time_text_ms(time_ms))
	# The progress bar shows the mapped progress (task 03-traversal-feedback).
	_expect(problems, "progress", race_panel.get_progress_bar().get_progress(),
			HudFormat.mapped_share(_shell.get_context().course, racer.mapped_progress))
	_expect(problems, "speed", speed_panel.get_speed_text(), HudFormat.speed_text(
			HudFormat.kmh(racer.motion.forward_speed), hud_config.speed_digits))
	_expect(problems, "countdown", countdown, expected_countdown)
	_expect(problems, "end shown", end_panel.visible, state.phase == RaceState.Phase.ENDED)
	_expect(problems, "module slot hidden", speed_panel.get_module_slot().is_visible_in_tree(),
			false)
	# The FLOW panel shows the FLOW of the state (task 02-flow-hud-feedback), or its empty state.
	var flow_model: FlowViewModel = hud.get_flow_model()
	_expect(problems, "flow value", flow_model.get_value(),
			null if flow_model.is_empty() else racer.flow.meter)
	_expect(problems, "flow text", hud.get_flow_panel().get_value_text(),
			flow_model.get_value_text())
	var end_text: String = ""
	if end_panel.visible:
		end_text = (end_panel.get_title_text() + " " + end_panel.get_time_text()).strip_edges()
	var names: PackedStringArray = PackedStringArray()
	for ranked: int in state.ranking:
		names.append(rank_panel.get_row(ranked).get_name_text())
		_expect(problems, "name of slot %d" % ranked, rank_panel.get_row(ranked).get_name_text(),
				hud.get_roster().name_of(ranked))
	var record: Dictionary = {
		"state": planned["state"], "catalogue": planned["catalogue"], "pass": pass_index,
		"tick": state.tick, "race_tick": state.tick - state.start_tick, "slot": slot,
		"seed": _setups[pass_index].race_seed, "racers": state.racers.size(),
		"rank": rank_panel.get_rank_text(), "rows": state.ranking.duplicate(), "names": names,
		"race": race_panel.get_race_text(), "time": race_panel.get_time_text(),
		"progress": race_panel.get_progress_bar().get_progress(),
		"speed": speed_panel.get_speed_text(), "countdown": countdown, "end": end_text,
		"recovery": racer.motion.recovery, "text_problems": problems, "file": "",
	}
	_measure_layout(record, size)
	return record


## Measures the panels of the HUD on the canvas and checks the layout rule; completes
## `problems` and `check` of the record.
func _measure_layout(record: Dictionary, size: Vector2i) -> void:
	var hud: RaceHud = _screen.get_hud()
	var rects: Dictionary[String, Rect2] = _panel_rects(hud)
	var problems: PackedStringArray = (record["text_problems"] as PackedStringArray).duplicate()
	problems.append_array(_layout_problems(rects, str(record["countdown"]) != ""))
	record["rects"] = rects
	record["canvas"] = _canvas_size()
	record["smallest_text_px"] = _smallest_text_px(hud, size)
	record["smallest_font_size"] = _smallest_font_size(hud)
	record["problems"] = problems
	record["check"] = problems.is_empty()


func _expect(problems: PackedStringArray, what: String, shown: Variant,
		wanted: Variant) -> void:
	if shown != wanted:
		problems.append("%s: shows %s, the state says %s" % [what, str(shown), str(wanted)])


## The rects of the visible panels of the HUD on the canvas, by name.
func _panel_rects(hud: RaceHud) -> Dictionary[String, Rect2]:
	var rects: Dictionary[String, Rect2] = {}
	var panels: Dictionary[StringName, Control] = hud.get_panels()
	for key: StringName in panels:
		if panels[key].is_visible_in_tree():
			rects[str(key)] = panels[key].get_global_rect()
	return rects


## The layout rule of the task on the canvas of the window: the four corner panels in their
## corners at the margin of the theme, no panel over another one, and none in the centre
## corridor except the countdown while it shows.
func _layout_problems(rects: Dictionary[String, Rect2], counting: bool) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var canvas: Vector2 = _canvas_size()
	var margin: float = float(UiTheme.measure(&"margin"))
	var corners: Dictionary[String, Vector2] = {
		"rank": Vector2(margin, margin), "race": Vector2(canvas.x - margin, margin),
		"flow": Vector2(margin, canvas.y - margin), "speed": canvas - Vector2(margin, margin),
	}
	for key: String in corners:
		if not rects.has(key):
			problems.append("%s panel not shown" % key)
			continue
		var rect: Rect2 = rects[key]
		var corner: Vector2 = corners[key]
		var x: float = rect.position.x if key == "rank" or key == "flow" else rect.end.x
		var y: float = rect.position.y if key == "rank" or key == "race" else rect.end.y
		if not Vector2(x, y).is_equal_approx(corner):
			problems.append("%s panel at %s, its corner is %s" % [key, str(rect), str(corner)])
	var centre: Rect2 = Rect2(CENTRE.position * canvas, CENTRE.size * canvas)
	var keys: Array = rects.keys()
	for index: int in keys.size():
		var key: String = str(keys[index])
		if key == "countdown":
			if not counting:
				problems.append("the countdown is shown without a value")
			continue
		if rects[key].intersects(centre):
			problems.append("%s panel in the centre corridor: %s" % [key, str(rects[key])])
		for other: int in range(index + 1, keys.size()):
			var other_key: String = str(keys[other])
			if other_key != "countdown" and rects[key].intersects(rects[other_key]):
				problems.append("%s and %s overlap" % [key, other_key])
	return problems


## The canvas of the window: 1920x1080 for a 16:9 window, wider for a wider one (stretch mode
## `canvas_items`, aspect `expand`).
func _canvas_size() -> Vector2:
	return get_viewport().get_visible_rect().size


func _canvas_text() -> String:
	var canvas: Vector2 = _canvas_size()
	return "%dx%d" % [roundi(canvas.x), roundi(canvas.y)]


## The smallest font size of a visible text of the HUD, in pixels of the window.
func _smallest_text_px(hud: RaceHud, size: Vector2i) -> float:
	var scale: float = float(size.y) / _canvas_size().y if _canvas_size().y > 0.0 else 1.0
	return float(_smallest_font_size(hud)) * scale


## The smallest font size of a visible text of the HUD, in pixels of the canvas (1080 high).
func _smallest_font_size(hud: RaceHud) -> int:
	var smallest: int = 0
	for node: Node in _all_nodes(hud):
		var control: Control = node as Control
		if control == null or not control.is_visible_in_tree():
			continue
		if not (control is Label or control is Button):
			continue
		if (control is Label and (control as Label).text == "") or (control is Button
				and (control as Button).text == ""):
			continue
		var font_size: int = control.get_theme_font_size(&"font_size")
		smallest = font_size if smallest == 0 else mini(smallest, font_size)
	return smallest


func _all_nodes(root: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in root.get_children(true):
		found.append(child)
		found.append_array(_all_nodes(child))
	return found


func _shot_line(record: Dictionary) -> String:
	var rects: PackedStringArray = PackedStringArray()
	var by_name: Dictionary[String, Rect2] = record["rects"]
	for key: String in by_name:
		var rect: Rect2 = by_name[key]
		rects.append("%s:%d,%d,%d,%d" % [key, roundi(rect.position.x), roundi(rect.position.y),
				roundi(rect.size.x), roundi(rect.size.y)])
	var canvas: Vector2 = record["canvas"]
	return ("HUD_CAPTURE_SHOT state=%s race=%s scripts=%s seed=%d tick=%d race_seconds=%.3f"
			+ " racers=%d local_slot=%d rank=\"%s\" rows=%s names=\"%s\" race_label=\"%s\""
			+ " time=%s progress=%.4f speed=%s countdown=\"%s\" end=\"%s\" recovery=%d"
			+ " canvas=%dx%d rects=%s smallest_font=%d smallest_text_px=%.1f check=%s"
			+ " problems=\"%s\" file=%s") % [
			record["state"], PASSES[record["pass"]]["name"], _scripts_text(record["pass"]),
			record["seed"], record["tick"], float(record["race_tick"]) * _tick_seconds,
			record["racers"], record["slot"], record["rank"], str(record["rows"]),
			", ".join(record["names"]), record["race"], record["time"], record["progress"],
			record["speed"], record["countdown"], record["end"], record["recovery"],
			roundi(canvas.x), roundi(canvas.y), ";".join(rects), record["smallest_font_size"],
			record["smallest_text_px"],
			"ok" if record["check"] else "failed", "; ".join(record["problems"]),
			record["file"]]


func _scripts_text(pass_index: int) -> String:
	var names: PackedStringArray = [PASSES[pass_index]["shown"]]
	for rival: String in PASSES[pass_index]["rivals"]:
		names.append(rival)
	return "+".join(names)


## The text at the top of every picture of the window, between the top panels.
func _label_text(record: Dictionary, size: Vector2i) -> String:
	return "%s\n%s %s %s | %s | %dx%d seed %d | tick %d | %s racers: %s" % [LABEL_TEXT,
			TASK_ID, record["catalogue"], record["state"], _commit, size.x, size.y,
			record["seed"], record["tick"], record["racers"], _scripts_text(record["pass"])]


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


## Saves the picture of a shot. Returns what the line of the shot names as its file.
func _keep(image: Image, record: Dictionary, size: Vector2i, ultrawide: bool) -> String:
	if image == null:
		return "not-saved(%s)" % _grab_problem
	var file: String = "%s_%s_%s_%dx%d.png" % [record["catalogue"], SUBJECT, record["state"],
			size.x, size.y]
	if ultrawide:
		file = "%s%s_%s-%s_%dx%d.png" % [ULTRAWIDE_PREFIX, record["catalogue"], SUBJECT,
				record["state"], size.x, size.y]
	var path: String = _out_dir.path_join(file)
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	if record["state"] == COMPARED_STATE:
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


## Builds and saves one comparison sheet: the reference (or the live-race picture of a pitch
## page) beside the capture of `COMPARED_STATE`, both 960x540, and under them the known
## differences with their phases. Returns `file` (the path or `not-saved(reason)`) and
## `part` (the rect of the page that is compared).
func _save_comparison(reference: Dictionary, size: Vector2i) -> Dictionary:
	var outcome: Dictionary = {"file": "", "part": "-"}
	if _compared_image == null:
		outcome["file"] = "not-saved(no picture of %s)" % COMPARED_STATE
		return outcome
	var source_path: String = PITCH_FOLDER + str(reference["file"])
	var source: Image = Image.load_from_file(ProjectSettings.globalize_path(source_path))
	if source == null or source.is_empty():
		outcome["file"] = "not-saved(cannot read %s)" % source_path
		return outcome
	var part: Rect2i = Rect2i(Vector2i.ZERO, source.get_size())
	if reference.has("inside"):
		part = picture_rect(source, reference["inside"])
		var aspect: float = float(part.size.x) / float(maxi(1, part.size.y))
		if 2 * part.size.y < PANEL_SIZE.y or absf(aspect - BASE_ASPECT) > 0.02:
			outcome["file"] = "not-saved(no 16:9 picture found on %s: %s)" % [
					reference["file"], str(part)]
			return outcome
		source = source.get_region(part)
	outcome["part"] = "%d,%d,%dx%d" % [part.position.x, part.position.y, part.size.x,
			part.size.y]
	var reference_panel: Image = _fit_panel(source)
	var footer_px: int = CMP_FOOTER_TOP_PX + (DIFFERENCES.size() + 1) * CMP_FOOTER_LINE_PX
	var layout_size: Vector2i = Vector2i(2 * PANEL_SIZE.x, CMP_HEADER_PX + CMP_LABEL_PX
			+ PANEL_SIZE.y + footer_px)
	var layout: Control = _make_layout(layout_size)
	layout.add_child(_make_text(("HUD COMPARISON (C05, shell of task %s): corner anchors,"
			+ " hierarchy, panel shape, palette, real binding and the clear centre.\nThe in-engine"
			+ " panel shows %s.") % [TASK_ID, LABEL_TEXT], 22, Vector2(12.0, 4.0), TEXT_COLOR))
	var top: float = float(CMP_HEADER_PX)
	var reference_label: String = "REFERENCE (concept art, not in-engine): %s" % reference["file"]
	if reference.has("inside"):
		reference_label += "\n%s: x %d to %d, y %d to %d of the page" % [reference["part"],
				part.position.x, part.end.x - 1, part.position.y, part.end.y - 1]
	else:
		reference_label += "\n%s, %dx%d" % [reference["part"], part.size.x, part.size.y]
	var engine_label: String = ("IN-ENGINE: %s %s %s %dx%d seed %d\n%s at tick %d: %s, %s,"
			+ " %s, %s KM/H") % [TASK_ID, _compared_record["catalogue"], _commit, size.x, size.y,
			_compared_record["seed"], COMPARED_STATE, _compared_record["tick"],
			_compared_record["rank"], _compared_record["race"], _compared_record["time"],
			_compared_record["speed"]]
	layout.add_child(_make_text(reference_label, 20, Vector2(10.0, top + 2.0),
			PLAIN_TEXT_COLOR))
	layout.add_child(_make_text(engine_label, 20, Vector2(float(PANEL_SIZE.x) + 10.0,
			top + 2.0), PLAIN_TEXT_COLOR))
	var row: float = top + float(CMP_LABEL_PX)
	layout.add_child(_make_picture(reference_panel, Vector2(0.0, row)))
	layout.add_child(_make_picture(_compared_image, Vector2(float(PANEL_SIZE.x), row)))
	var lines: PackedStringArray = ["Known differences, each with the phase that owns it:"]
	for difference: String in DIFFERENCES:
		lines.append("- " + difference)
	layout.add_child(_make_text("\n".join(lines), 19, Vector2(12.0, row + float(PANEL_SIZE.y)
			+ float(CMP_FOOTER_TOP_PX)), PLAIN_TEXT_COLOR))
	var image: Image = await _render_layout(layout, layout_size)
	var path: String = _cmp_dir.path_join("cmp_%s_%s_%dx%d.png" % [
			_compared_record["catalogue"], reference["slug"], size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		outcome["file"] = "not-saved(%s)" % problem
		return outcome
	_saved += 1
	outcome["file"] = path
	return outcome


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


## The label of the pictures: at the top centre, between the rank panel and the race panel,
## above the centre corridor, so that it covers no part of the HUD.
func _add_label() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "CaptureLabel"
	layer.layer = 100
	add_child(layer)
	_label = Label.new()
	_label.name = "Label"
	_label.anchor_left = 0.25
	_label.anchor_right = 0.75
	_label.offset_top = 4.0
	_label.offset_bottom = 60.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override(&"font_size", 17)
	_label.add_theme_color_override(&"font_color", TEXT_COLOR)
	_label.add_theme_color_override(&"font_outline_color", OUTLINE_COLOR)
	_label.add_theme_constant_override(&"outline_size", 6)
	layer.add_child(_label)


func _finish(exit_code: int, report_line: String) -> void:
	_finished = true
	_say(report_line)
	var log_problem: String = _write_log()
	if log_problem != "":
		exit_code = 1
		report_line = "HUD_CAPTURE_FAILED %s" % log_problem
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


## Prints a line and keeps it for the file of `--log`. A line of `detail` (one shot) is not
## printed when such a file is written.
func _say(text: String, detail: bool = false) -> void:
	_log_lines.append(text)
	if not embedded and not (detail and _log_path != ""):
		print(text)
