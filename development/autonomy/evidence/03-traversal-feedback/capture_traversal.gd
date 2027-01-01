extends SceneTree
## Captures of the traversal feedback of task 03-traversal-feedback (evidence fixture, not a test):
## the real application shell with `--course=phase03` plays the committed technical script
## (route_technical) tick by tick, and the real race screen draws it with the temporary greybox of
## the course. Shots: `grind` (the 40th tick on the first rail: sparks and lean), `grind_callout`,
## `rail_transfer` and `route_transition` (6 ticks after the first callout of each kind came from
## its confirmed event), and `draft`: a second race of two racers on the same Phase 03 course (the
## one the screen draws), both placed in lane 2 of route 0 on the first stretch that holds no
## obstacle and no rail in that lane, the local racer 5 m behind its rival at the same speed, shot
## 120 ticks after the placement: the GO banner has gone (1 s) and the draft, which started at
## tick 30, still accrues (it holds its cap of 12 FLOW at tick 270). The race screen draws the
## local racer only (rivals are not drawn in the world before Phase 07), so the rival that gives
## the draft is not in the picture; the standings show it ahead. Each picture is labelled
## in-engine: PROTOTYPE, temporary greybox and placeholder racers, valid for mechanics gates only
## (13 section 3).
## Run: tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd
##      --resolution <W>x<H> -- --size=<W>x<H>
## Prints `TRAVERSAL_SHOT` lines and `TRAVERSAL_CAPTURE_DONE`.

const Kit := preload("res://tests/race/race_kit.gd")
const DraftKit := preload("res://tests/flow/draft_kit.gd")

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const EV: String = "res://development/autonomy/evidence/03-traversal-feedback"
const TECHNICAL_PATH: String = "res://resources/maps/phase03_scripts/route_technical.tres"
const GRIND_TICK: int = 40
const CALLOUT_DELAY_TICKS: int = 6
const DRAFT_TICKS: int = 120
## The gap of the draft pair, and the stretch ahead of the rival that must stay clear: the way of
## the pair in `DRAFT_TICKS` and more (about 12 m/s for 2 s).
const DRAFT_GAP_M: float = 5.0
const DRAFT_STRETCH_M: float = 40.0
const DRAFT_LANE: int = 2
const DRAFT_FIRST_S: float = 20.0
const DRAFT_STEP_M: float = 5.0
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
	# The course, the rules and the tunables of the shell: the race is simulated on the course
	# that the screen draws.
	var context: AppContext = _shell.get_context()
	var setup: RaceSetup = RaceSetup.new()
	setup.match_id = ScriptedRaceRuns.MATCH_ID
	setup.race_id = ScriptedRaceRuns.RACE_ID + 1
	setup.race_seed = RaceScreen.LOCAL_RACE_SEED
	setup.config = context.simulation_config
	setup.movement = context.movement_config
	setup.course = context.course
	setup.flow = context.flow_config
	setup.racer_slots = DraftKit.PAIR
	var started: Error = _screen.start_race(setup)
	_screen.get_driver().auto_advance = false
	var simulation: RaceSimulation = _screen.get_driver().get_simulation()
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	var behind_s: float = _clear_stretch(context.course)
	var state: RaceState = Kit.read_state(simulation)
	DraftKit.put(state, 0, behind_s)
	DraftKit.put(state, 1, behind_s + DRAFT_GAP_M)
	var error: Error = Kit.write_state(simulation, state)
	print(("TRAVERSAL_DRAFT course=%s started=%d placed=%d local_slot=%d behind_s=%.1f"
			+ " rival_s=%.1f lane=%d") % [context.course.course_id, started, error,
			_screen.get_racer_slot(), behind_s, behind_s + DRAFT_GAP_M, DRAFT_LANE])
	_ticks = 0
	_stage = "draft"


## The first position of route 0, from `DRAFT_FIRST_S` on in steps of `DRAFT_STEP_M`, from which
## the stretch of the pair (2 m behind the racer behind to `DRAFT_STRETCH_M` past the rival)
## holds no obstacle that reaches into `DRAFT_LANE`, no rail of that lane and no connector that
## leaves route 0. -1 if none.
func _clear_stretch(course: RaceCourse) -> float:
	var centre: float = course.lane_center_on(0, DRAFT_LANE)
	var half: float = course.lane_width_m * 0.5
	var proxies: Array[CollisionProxy] = course.build_proxies()
	var s: float = DRAFT_FIRST_S
	while s + DRAFT_GAP_M + DRAFT_STRETCH_M < course.finish_s:
		var from_s: float = s - 2.0
		var to_s: float = s + DRAFT_GAP_M + DRAFT_STRETCH_M
		var clear: bool = true
		for proxy: CollisionProxy in proxies:
			if (proxy.route_id == 0 and proxy.s_max >= from_s and proxy.s_min <= to_s
					and proxy.lateral_max >= centre - half and proxy.lateral_min <= centre + half):
				clear = false
				break
		for rail: GrindRail in course.rails:
			if (rail.route_id == 0 and rail.lane == DRAFT_LANE and rail.end_s >= from_s
					and rail.start_s <= to_s):
				clear = false
		for connector: RouteConnector in course.connectors:
			if connector.from_route == 0 and connector.from_s >= from_s and connector.from_s <= to_s:
				clear = false
		if clear:
			return s
		s += DRAFT_STEP_M
	return -1.0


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
