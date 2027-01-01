extends SceneTree
## Captures of the traversal feedback of task 03-traversal-feedback (evidence fixture, not a test):
## the real application shell with `--course=phase03` plays the committed technical script
## (route_technical) tick by tick, and the real race screen draws it with the temporary greybox of
## the course. Shots: `grind` (the 40th tick on the first rail: sparks and lean), `grind_callout`,
## `rail_transfer` and `route_transition` (6 ticks after the first callout of each kind came from
## its confirmed event), and `draft`: a second race of two racers on the open greybox course, the
## local racer 5 m behind its rival at the same speed, 45 ticks after the placement (its draft
## started at tick 30 and accrues). Each picture is labelled in-engine: PROTOTYPE, temporary
## greybox and placeholder racers, valid for mechanics gates only (13 section 3).
## Run: tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd
##      --resolution <W>x<H> -- --size=<W>x<H>
## Prints `TRAVERSAL_SHOT` lines and `TRAVERSAL_CAPTURE_DONE`.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const DraftKit := preload("res://tests/flow/draft_kit.gd")

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const EV: String = "res://development/autonomy/evidence/03-traversal-feedback"
const TECHNICAL_PATH: String = "res://resources/maps/phase03_scripts/route_technical.tres"
const GRIND_TICK: int = 40
const CALLOUT_DELAY_TICKS: int = 6
const DRAFT_TICKS: int = 45
const LIMIT_TICKS: int = 4200
const LABEL: String = ("PROTOTYPE | TEMPORARY GREYBOX, PLACEHOLDER RACERS | task"
		+ " 03-traversal-feedback: %s | mechanics evidence only, not production art")
const CALLOUT_SHOTS: Dictionary[int, String] = {
	HudCalloutModel.Kind.GRIND: "grind_callout",
	HudCalloutModel.Kind.RAIL_TRANSFER: "rail_transfer",
	HudCalloutModel.Kind.ROUTE_TRANSITION: "route_transition",
}

var _size: String = "unsized"
var _shell: GameManager = null
var _screen: RaceScreen = null
var _tick_seconds: float = 1.0 / 60.0
var _label: Label = null
var _stage: String = "build"
var _grind_ticks: int = 0
var _last_serial: int = 0
var _due: Dictionary[String, int] = {}
var _taken: Dictionary[String, bool] = {}
var _pending: String = ""
var _ticks: int = 0
var _saved: int = 0


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--size="):
			_size = argument.trim_prefix("--size=")


func _process(_delta: float) -> bool:
	if not _pending.is_empty():
		_save(_pending)
		_pending = ""
	match _stage:
		"build":
			_build()
		"technical":
			_step_technical()
		"draft":
			_step_draft()
		"done":
			print("TRAVERSAL_CAPTURE_DONE size=%s saved=%d shots=%s" % [_size, _saved,
					str(_taken.keys())])
			return true
	return false


func _build() -> void:
	_shell = (load(SHELL_SCENE_PATH) as PackedScene).instantiate() as GameManager
	_shell.user_args = UserArgs.new(PackedStringArray(["--course="
			+ ScriptedRaceRuns.PHASE03_COURSE_NAME]))
	_shell.embedded = true
	root.add_child(_shell)
	_screen = _shell.get_race_screen()
	var context: AppContext = _shell.get_context()
	_tick_seconds = context.simulation_config.tick_seconds()
	var recording: RaceInputScript = load(TECHNICAL_PATH) as RaceInputScript
	_screen.start_race(ScriptedRaceRuns.setup_for(recording, context), recording)
	_screen.get_driver().auto_advance = false
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	root.add_child(layer)
	_label = Label.new()
	_label.position = Vector2(12.0, 4.0)
	_label.add_theme_font_size_override(&"font_size", 18)
	layer.add_child(_label)
	_stage = "technical"


func _step_technical() -> void:
	_advance()
	var hud: RaceHud = _screen.get_hud()
	var model: HudCalloutModel = hud.get_callout_model()
	var newest: int = _last_serial
	for index: int in model.get_count():
		if model.get_serial(index) > _last_serial:
			newest = maxi(newest, model.get_serial(index))
			var shot: String = CALLOUT_SHOTS.get(model.get_kind(index), "")
			if not shot.is_empty() and not _due.has(shot):
				_due[shot] = _ticks + CALLOUT_DELAY_TICKS
	_last_serial = newest
	var state: RaceState = _screen.get_driver().get_current_state()
	var racer: RacerState = state.racer_of_slot(_screen.get_racer_slot())
	if racer.motion.mode == MotionState.Mode.GRINDING and not _due.has("grind"):
		_grind_ticks += 1
		if _grind_ticks >= GRIND_TICK:
			_due["grind"] = _ticks
	for shot: String in _due:
		if _due[shot] == _ticks and not _taken.has(shot):
			_shoot(shot, racer)
			return
	if (_taken.size() >= 4 or _ticks > LIMIT_TICKS
			or state.phase == RaceState.Phase.ENDED):
		_begin_draft()


func _begin_draft() -> void:
	var setup: RaceSetup = Kit.make_setup(60, DraftKit.PAIR)
	setup.course = Kit.load_open_course(PackedFloat64Array([DraftKit.COURSE_M / 3.0,
			DraftKit.COURSE_M * 2.0 / 3.0]), DraftKit.COURSE_M)
	setup.flow = FlowKit.config()
	_screen.start_race(setup)
	_screen.get_driver().auto_advance = false
	var simulation: RaceSimulation = _screen.get_driver().get_simulation()
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var state: RaceState = Kit.read_state(simulation)
	DraftKit.put(state, 0, DraftKit.BEHIND_S)
	DraftKit.put(state, 1, DraftKit.BEHIND_S + 5.0)
	var error: Error = Kit.write_state(simulation, state)
	print("TRAVERSAL_DRAFT placed error=%d local_slot=%d" % [error, _screen.get_racer_slot()])
	_ticks = 0
	_stage = "draft"


func _step_draft() -> void:
	_advance()
	if _ticks == DRAFT_TICKS:
		var state: RaceState = _screen.get_driver().get_current_state()
		_shoot("draft", state.racer_of_slot(_screen.get_racer_slot()))
	elif _ticks > DRAFT_TICKS:
		_stage = "done"


func _advance() -> void:
	_screen.get_driver().advance(_tick_seconds)
	_screen.refresh_view(_tick_seconds)
	_ticks += 1


func _shoot(shot: String, racer: RacerState) -> void:
	_taken[shot] = true
	_label.text = LABEL % shot
	_pending = shot
	var hud: RaceHud = _screen.get_hud()
	var rows: PackedStringArray = PackedStringArray()
	for row: HudCalloutRow in hud.get_callouts().get_shown_rows():
		rows.append("%s %s" % [row.get_label_text(), row.get_amount_text()])
	print(("TRAVERSAL_SHOT size=%s shot=%s tick=%d route=%d s=%.2f mode=%s rail=%d transfer=%d"
			+ " roll_deg=%.2f draft_shown=%s draft_ticks=%d callouts=%s") % [
			_size, shot, _ticks, racer.motion.route_id, racer.motion.s,
			MotionState.Mode.keys()[racer.motion.mode], racer.grind.rail_id,
			racer.grind.transfer_id, rad_to_deg(_screen.get_racer_visual().get_drawn_roll()),
			hud.get_draft_indicator().is_shown(), racer.draft.draft_ticks, str(rows)])


func _save(shot: String) -> void:
	var folder: String = "%s/captures/traversal_%s" % [EV, _size]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var image: Image = root.get_texture().get_image()
	var path: String = "%s/%s.png" % [folder, shot]
	var error: Error = image.save_png(path)
	_saved += 1 if error == OK else 0
	print("TRAVERSAL_SAVED size=%s shot=%s image=%dx%d error=%d path=%s" % [_size, shot,
			image.get_width(), image.get_height(), error, path])
