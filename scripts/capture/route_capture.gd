extends Node
## Capture fixture of the Phase 03 course (scenes/capture/route_capture.tscn; task
## 03-route-visuals-camera; docs/TECHNICAL_PLAN.md TD-014, TD-011 tier A and TD-063;
## docs/VISUAL_REFERENCE_MAP.md sections 4 and 5, C08 and E02). It builds the real application
## shell with `--course=phase03`, so the real race screen draws the course as temporary greybox from
## its data (`CourseVisuals`), and plays the committed scripts of task 03-route-runs in it, tick by
## tick: the technical line (the arrows of the first branch preview, the split, the elevated
## branch, a rail grind, the transfer, the drop of R04, the risky shortcut, and the route display
## of the debug module) and the safe line (the U05 S-curve, the first bend of the main route, and
## the F01 swing of the main route beside the shortcut). A third race stands the racer 10 m before
## the standing major blocker of R04 in its lane, without a press: it shows the major hit and the
## safe placement in the lane beside it, the one shot whose way has a cut of the camera (KI-050).
## The shot of the preview also checks that every arrow of that preview lies wholly inside the
## frame of the picture (`arrows=` of its line, per preview). That count is a projection: it does
## not test whether something in front of an arrow hides it; the picture shows that (CAPTURES.md).
##
## The ticks are found by a first pass over a race of the same set-up, with fixed rules (`shows`):
## the same script gives the same ticks in every run. The first pass keeps, per shot, the first
## tick that its rule accepts and the ticks after it while the rule holds (at most
## `MAX_WAIT_SECONDS`). A shot is taken at the first of those ticks at which no drawn hazard box
## lies on a line of sight from the camera to the racer (hazards have no collider for the camera,
## TD-038 item 6; KI-051), so that each picture shows its racer. At that tick the fixture measures
## where the racer and the horizon lie in the picture, checks the drawn state, waits for the frame
## and saves it. With `--cmp-dir` it saves one comparison sheet per reference, pitch page 8 and
## 01_player_perspective.png, beside the split and the elevated branch: first greybox evidence
## only, C08 and E02 stay Phase 08 acceptance. Every picture is labelled in-engine as temporary
## greybox: valid for mechanics gates only (13 section 3).
##
## User arguments (after `--`):
##   --out-dir=<res path>   folder of the pictures (required)
##   --cmp-dir=<res path>   folder of the comparison sheets (none without it)
##   --commit=<text>        the commit that the labels name; default `unknown`
## One line per shot starts with ROUTE_CAPTURE_SHOT, one per sheet with ROUTE_CAPTURE_COMPARISON
## and the last line with ROUTE_CAPTURE_RESULT. Exit code 0 only if every check held and every file
## was saved. A headless run draws nothing: it checks the states, saves no picture and says so.

## Emitted once, when the run is over or was refused.
signal run_finished(exit_code: int, report_line: String)

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const COURSE_ARGUMENT: String = "--course=" + ScriptedRaceRuns.PHASE03_COURSE_NAME
const SCRIPT_FOLDER: String = ScriptedRaceRuns.PHASE03_SCRIPT_FOLDER
const PACK_FOLDER: String = "res://Fourward_Development_Pack_V5_3/references/"
## The references of the comparison sheets (docs/VISUAL_REFERENCE_MAP.md, C08 and E02).
const REFERENCES: Array[Dictionary] = [
	{"file": "page-08.png", "path": PACK_FOLDER + "approved_pitch/page-08.png", "slug": "page-08",
		"note": "Pitch page 8, approved primary: Metro branches, technical routes and signage."
		+ "\nCompared: the whole page beside the split and the elevated branch; the part\n"
		+ "compared is its route diagram (MAIN TRACK / SAFE, ROOFTOP / TECHNICAL,\n"
		+ "SHORTCUT / HIGH RISK) and the picture of the track between the trains."},
	{"file": "01_player_perspective.png", "path": PACK_FOLDER + "01_player_perspective.png",
		"slug": "01-player-perspective",
		"note": "Pack reference 01, historical: city and branching track, the core visual\n"
		+ "reference of 03 for track and route design, a second opinion for branch\n"
		+ "readability: a rear camera on a runner, a ramp to an upper route at the left."},
]
const TASK_ID: String = "03-route-visuals-camera"
const SUBJECT: String = "phase03"
const ARG_OUT_DIR: String = "out-dir"
const ARG_CMP_DIR: String = "cmp-dir"
const ARG_COMMIT: String = "commit"
const DEFAULT_COMMIT: String = "unknown"
const RES_PREFIX: String = "res://"
const HEADLESS_DISPLAY: String = "headless"
const LABEL_TEXT: String = "TEMPORARY GREYBOX: Phase 03 course drawn from data, placeholder racer"
const LABEL_NOTE: String = "not production art"
const ULTRAWIDE_PREFIX: String = "uw_"
const DEBUG_SHOW_METHOD: StringName = &"set_collision_display_visible"
## Frames that are drawn after the state was set and before the image is taken.
const SETTLE_FRAMES: int = 2
## A point this far ahead of the camera, at its own height, lies on the horizon of the picture.
const FAR_AWAY_M: float = 1.0e6

## The races, in this order: the recorded script of each, and for the placement the script whose
## set-up (seed, slot, speed) it takes without a press.
const PASS_TECHNICAL: int = 0
const PASS_SAFE: int = 1
const PASS_PLACEMENT: int = 2
const PASSES: Array[Dictionary] = [
	{"name": "route_technical", "script": "route_technical"},
	{"name": "route_safe", "script": "route_safe"},
	{"name": "placement", "script": "route_safe", "placed": true},
]
const RULE_SPLIT: StringName = &"split"
const RULE_DECK: StringName = &"deck"
const RULE_GRIND: StringName = &"grind"
const RULE_TRANSFER: StringName = &"transfer"
const RULE_DROP: StringName = &"drop"
const RULE_SHORTCUT: StringName = &"shortcut"
const RULE_SWING: StringName = &"swing"
const RULE_S_CURVE: StringName = &"s-curve"
const RULE_PREVIEW: StringName = &"preview"
const RULE_MAJOR: StringName = &"major-hit"
const RULE_PLACED: StringName = &"placed"
## The shots in the order of their ids: the name of the state in the file name, the race, the rule
## of `shows`; `collision`: the route display of the debug module is on; `cut`: the camera cuts in
## exactly one frame on the way to the shot (on the way to any other shot in none); `arrows`: every
## arrow of the branch preview of the rule lies wholly inside the frame (`_arrows_in_view`).
const SHOTS: Array[Dictionary] = [
	{"id": "p01", "state": "route-split", "pass": PASS_TECHNICAL, "rule": RULE_SPLIT},
	{"id": "p02", "state": "elevated-branch", "pass": PASS_TECHNICAL, "rule": RULE_DECK},
	{"id": "p03", "state": "rail-grind", "pass": PASS_TECHNICAL, "rule": RULE_GRIND},
	{"id": "p04", "state": "rail-transfer", "pass": PASS_TECHNICAL, "rule": RULE_TRANSFER},
	{"id": "p05", "state": "drop", "pass": PASS_TECHNICAL, "rule": RULE_DROP},
	{"id": "p06", "state": "risky-shortcut", "pass": PASS_TECHNICAL, "rule": RULE_SHORTCUT},
	{"id": "p07", "state": "route-display", "pass": PASS_TECHNICAL, "rule": RULE_DECK,
		"collision": true},
	{"id": "p08", "state": "f01-swing", "pass": PASS_SAFE, "rule": RULE_SWING},
	{"id": "p09", "state": "major-hit", "pass": PASS_PLACEMENT, "rule": RULE_MAJOR},
	{"id": "p10", "state": "placement", "pass": PASS_PLACEMENT, "rule": RULE_PLACED, "cut": true},
	{"id": "p11", "state": "s-curve", "pass": PASS_SAFE, "rule": RULE_S_CURVE},
	{"id": "p12", "state": "branch-preview", "pass": PASS_TECHNICAL, "rule": RULE_PREVIEW,
		"arrows": true},
]
## The shots beside the references: the split (C08) and the view from the elevated branch (E02).
const COMPARED_SHOTS: PackedStringArray = ["p01", "p02"]
## The places of the rules, in metres: before the point of the first fork, into the deck of the
## elevated branch, along a rail, before the lip of the marked drop, into the F01 swing (behind the
## point of the second fork), along the risky shortcut, into the U05 S-curve (behind the knot
## where the first bend of the main route begins, up to the knot where it is straight again), and
## the stretch before the marker of the first branch preview of the main route from which its
## arrows lie ahead of the racer.
const SPLIT_LEAD_M: float = 12.0
const DECK_INTO_M: float = 2.0
const GRIND_INTO_M: float = 4.0
const DROP_LEAD_M: float = 6.0
const SWING_INTO_M: float = 20.0
const SHORTCUT_INTO_M: float = 16.0
const S_CURVE_INTO_M: float = 15.0
const PREVIEW_LEAD_M: float = 10.0
const PREVIEW_NEAR_M: float = 5.0
## A heading of the centreline knots below this is straight.
const STRAIGHT_EPSILON_DEG: float = 0.001
## An arrow counts as shown only up to this depth in front of the camera: further away its head
## (1.2 m wide) is drawn narrower than 0.025 of the picture height (vertical field of view 62
## degrees; 27 pixels at 1080), a speck rather than a shape to read.
const ARROW_VIEW_M: float = 40.0
const ELEVATED_ROUTE: int = 1
const SHORTCUT_ROUTE: int = 2
const DECK_EPSILON_M: float = 0.001
## The placement: metres before the near face of the standing major blocker, in its lane.
const PLACEMENT_LEAD_M: float = 10.0
const PLACEMENT_LANE: int = 2
## The lines of sight go from the camera to the centre and the eight corners of the racer's drawn
## box, the corners moved inwards to this share of the half sizes (and of the height above the
## feet), so that the whole racer is seen and not only a part of it.
const SIGHT_INSET: float = 0.9
## The longest time that a shot waits inside its rule for a clear view of the racer.
const MAX_WAIT_SECONDS: float = 4.0

## The layout of a comparison sheet in pixels: 1920 wide at every window size, panels of 960 x 540
## (docs/VISUAL_REFERENCE_MAP.md section 4.5).
const PANEL_SIZE: Vector2i = Vector2i(960, 540)
const CMP_HEADER_PX: int = 68
const CMP_LABEL_PX: int = 34
const CMP_FOOTER_PX: int = 68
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
var _shell: GameManager = null
var _screen: RaceScreen = null
var _course: RaceCourse = null
var _recordings: Array[RaceInputScript] = []
var _setups: Array[RaceSetup] = []
var _params: MovementParams = null
var _tick_seconds: float = 0.0
var _label: Label = null
var _plan: Array[Dictionary] = []
var _records: Array[Dictionary] = []
var _panels: Dictionary[String, Image] = {}
var _grab_problem: String = ""
var _saved: int = 0
var _failed_checks: int = 0
var _finished: bool = false
## The places of the rules on the course (`_read_course`).
var _split_s: float = 0.0
var _deck_s: float = 0.0
var _deck_m: float = 0.0
var _lip_s: float = 0.0
var _swing_s: float = 0.0
var _s_curve_s: float = 0.0
var _s_curve_end_s: float = 0.0
## The first branch preview of the main route: its index in the previews of the course, its
## marker, and the lanes of the route that its fork leaves (one arrow each).
var _preview: int = -1
var _preview_s: float = 0.0
var _preview_lanes: int = 0
var _major: CollisionProxy = null
var _rail_starts: Dictionary[int, float] = {}
## The ids of the proxies whose drawn boxes can hide the racer (every proxy but the pits).
var _sight_ids: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	var problems: PackedStringArray = _read_arguments()
	if problems.is_empty():
		problems = _build()
	if not problems.is_empty():
		_finish(1, "ROUTE_CAPTURE_FAILED %s" % "; ".join(problems))
		return
	_run()


func is_finished() -> bool:
	return _finished


## The shots with the ticks that the first pass found, in the order in which they are taken:
## `first_tick` the first tick whose state the rule accepts (-1 if the race never shows the state),
## `last_tick` the last one of the ticks after it that the rule accepts without a gap (at most
## `MAX_WAIT_SECONDS` later), and `tick` the tick whose state is drawn in the picture (the first of
## them with a clear view, set while the shots are taken).
func get_plan() -> Array[Dictionary]:
	return _plan


## What was measured at each shot, in the order of the plan.
func get_records() -> Array[Dictionary]:
	return _records


func get_shell() -> GameManager:
	return _shell


func get_race_screen() -> RaceScreen:
	return _screen


## True if the state of a race is the one that a shot of `SHOTS` names.
func shows(shot: Dictionary, state: RaceState) -> bool:
	var racer: RacerState = state.racer_of_slot(_recordings[shot["pass"]].slot)
	if racer == null or state.phase != RaceState.Phase.RACING or state.tick <= state.start_tick:
		return false
	var motion: MotionState = racer.motion
	match shot["rule"]:
		RULE_SPLIT:
			return (motion.route_id == 0 and motion.s >= _split_s - SPLIT_LEAD_M
					and motion.s <= _split_s)
		RULE_DECK:
			var route: CourseRoute = _course.routes[ELEVATED_ROUTE - 1]
			return (motion.route_id == ELEVATED_ROUTE and motion.mode == MotionState.Mode.GROUNDED
					and motion.s >= _deck_s + DECK_INTO_M and CourseRoute.profile_at(
					route.elevation_s, route.elevation_m, motion.s) >= _deck_m - DECK_EPSILON_M)
		RULE_GRIND:
			return (motion.mode == MotionState.Mode.GRINDING
					and _rail_starts.has(racer.grind.rail_id)
					and motion.s >= _rail_starts[racer.grind.rail_id] + GRIND_INTO_M)
		RULE_TRANSFER:
			return racer.grind.transfer_id != GrindState.NONE and motion.vertical_speed <= 0.0
		RULE_DROP:
			return motion.route_id == 0 and motion.s >= _lip_s - DROP_LEAD_M and motion.s < _lip_s
		RULE_SHORTCUT:
			return motion.route_id == SHORTCUT_ROUTE and motion.s >= SHORTCUT_INTO_M
		RULE_SWING:
			return motion.route_id == 0 and motion.s >= _swing_s
		RULE_S_CURVE:
			return (motion.route_id == 0 and motion.s >= _s_curve_s
					and motion.s <= _s_curve_end_s)
		RULE_PREVIEW:
			return (_preview >= 0 and motion.route_id == 0
					and motion.s >= _preview_s - PREVIEW_LEAD_M
					and motion.s <= _preview_s - PREVIEW_NEAR_M)
		RULE_MAJOR:
			return motion.recovery == MotionState.Recovery.MAJOR
		RULE_PLACED:
			return (motion.recovery == MotionState.Recovery.NONE and _major != null
					and motion.route_id == _major.route_id and motion.s >= _major.s_min - 1.0
					and absf(motion.lateral - _course.lane_center_on(0, PLACEMENT_LANE))
					> 0.5 * _course.lane_width_m)
	return false


func _read_arguments() -> PackedStringArray:
	var problems: PackedStringArray = user_args.problems()
	for unknown: String in user_args.unknown_names([ARG_OUT_DIR, ARG_CMP_DIR, ARG_COMMIT]):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	_out_dir = user_args.get_text(ARG_OUT_DIR)
	_check_path(ARG_OUT_DIR, _out_dir, problems)
	_cmp_dir = user_args.get_text(ARG_CMP_DIR)
	if user_args.has(ARG_CMP_DIR):
		_check_path(ARG_CMP_DIR, _cmp_dir, problems)
	_commit = user_args.get_text(ARG_COMMIT, DEFAULT_COMMIT)
	return problems


func _check_path(argument: String, path: String, problems: PackedStringArray) -> void:
	if (not path.begins_with(RES_PREFIX) or path.length() <= RES_PREFIX.length()
			or path.contains("..")):
		problems.append("--%s needs a folder inside the project (res://...), got \"%s\""
				% [argument, path])


## Builds the shell on the Phase 03 course, loads the scripts and plans the shots.
func _build() -> PackedStringArray:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	_shell = scene.instantiate() as GameManager if scene != null else null
	if _shell == null:
		return PackedStringArray(["%s is not the application shell" % SHELL_SCENE_PATH])
	_shell.user_args = UserArgs.new(PackedStringArray([COURSE_ARGUMENT]))
	_shell.embedded = true
	_shell.name = "Shell"
	add_child(_shell)
	_screen = _shell.get_race_screen()
	if _screen == null or _shell.is_finished():
		return PackedStringArray(["the shell did not show the race screen on the Phase 03 course"])
	var context: AppContext = _shell.get_context()
	_course = context.course
	_tick_seconds = context.simulation_config.tick_seconds()
	for entry: Dictionary in PASSES:
		var recording: RaceInputScript = (load(SCRIPT_FOLDER + entry["script"] + ".tres")
				as RaceInputScript)
		if recording == null:
			return PackedStringArray(["the recorded script %s does not load" % entry["script"]])
		if entry.get("placed", false):
			recording = _without_presses(recording)
		_recordings.append(recording)
		_setups.append(ScriptedRaceRuns.setup_for(recording, context))
	_params = MovementParams.new(_setups[0].movement, _setups[0].config)
	var problems: PackedStringArray = _read_course()
	if not problems.is_empty():
		return problems
	_plan = _plan_shots()
	# From here on the fixture advances the races: the frame time of the engine moves nothing.
	_screen.get_driver().auto_advance = false
	_add_label()
	return PackedStringArray()


## A script with the seed, slot and speed of `recording` and no press.
func _without_presses(recording: RaceInputScript) -> RaceInputScript:
	var empty: RaceInputScript = RaceInputScript.new()
	empty.script_id = &"placement"
	empty.course_id = recording.course_id
	empty.slot = recording.slot
	empty.race_seed = recording.race_seed
	empty.recorded_speed_mps = recording.recorded_speed_mps
	return empty


## The places of the rules, from the data of the course. Returns what the course lacks.
func _read_course() -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var forks: PackedFloat64Array = PackedFloat64Array()
	for connector: RouteConnector in _course.connectors:
		if (connector != null and connector.kind == RouteConnector.Kind.FORK
				and connector.from_route == 0):
			forks.append(connector.from_s)
	forks.sort()
	if forks.size() < 2 or _course.routes.size() < SHORTCUT_ROUTE:
		problems.append("the course has no two forks from the main route")
		return problems
	_split_s = forks[0]
	_swing_s = forks[1] + SWING_INTO_M
	# The U05 S-curve: the first bend of the main route, from the knot before its first turned
	# heading to the next knot after it (straight again).
	var bend: int = -1
	for index: int in _course.centerline_heading_deg.size():
		if absf(_course.centerline_heading_deg[index]) > STRAIGHT_EPSILON_DEG:
			bend = index
			break
	if bend < 1 or bend + 1 >= _course.centerline_s.size():
		problems.append("the main route has no bend")
	else:
		_s_curve_s = _course.centerline_s[bend - 1] + S_CURVE_INTO_M
		_s_curve_end_s = _course.centerline_s[bend + 1]
	var previews: Array[BranchPreview] = _shell.get_context().branch_previews
	for index: int in previews.size():
		var preview: BranchPreview = previews[index]
		if (preview == null or preview.connector < 0
				or preview.connector >= _course.connectors.size()):
			continue
		var fork: RouteConnector = _course.connectors[preview.connector]
		if (fork != null and fork.kind == RouteConnector.Kind.FORK and fork.from_route == 0
				and (_preview < 0 or preview.marker_s < _preview_s)):
			_preview = index
			_preview_s = preview.marker_s
			_preview_lanes = _course.lane_count_on(fork.from_route)
	if _preview < 0:
		problems.append("the course has no branch preview on the main route")
	var elevated: CourseRoute = _course.routes[ELEVATED_ROUTE - 1]
	for index: int in elevated.elevation_m.size():
		if elevated.elevation_m[index] > _deck_m + DECK_EPSILON_M:
			_deck_m = elevated.elevation_m[index]
			_deck_s = elevated.elevation_s[index]
	if _deck_m <= 0.0:
		problems.append("the branch %d has no deck" % ELEVATED_ROUTE)
	if _course.opportunity_set == null or _course.opportunity_set.launches.is_empty():
		problems.append("the course has no marked drop")
	else:
		_lip_s = _course.opportunity_set.launches[0].ramp.lip_s
	for rail: GrindRail in _course.rails:
		if rail != null:
			_rail_starts[rail.id] = rail.start_s
	for proxy: CollisionProxy in _course.build_proxies():
		if proxy.is_major() and proxy.schedule == null:
			_major = proxy
		if not proxy.is_gap():
			_sight_ids.append(proxy.id)
	if _major == null:
		problems.append("the course has no standing major hazard")
	return problems


## The first pass: a race of the same set-up per pass, stepped until every shot of the pass has the
## first tick whose state its rule accepts and the end of the ticks after it that the rule accepts.
func _plan_shots() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for shot: Dictionary in SHOTS:
		var planned: Dictionary = shot.duplicate()
		planned["first_tick"] = -1
		planned["last_tick"] = -1
		planned["closed"] = false
		plan.append(planned)
	for pass_index: int in PASSES.size():
		_plan_pass(pass_index, plan)
	for planned: Dictionary in plan:
		planned["tick"] = planned["first_tick"]
	plan.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["pass"] != second["pass"]:
			return first["pass"] < second["pass"]
		if first["first_tick"] != second["first_tick"]:
			return first["first_tick"] < second["first_tick"]
		return first["id"] < second["id"])
	return plan


func _plan_pass(pass_index: int, plan: Array[Dictionary]) -> void:
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(_setups[pass_index]) != OK:
		return
	var player: InputScriptPlayer = InputScriptPlayer.new(_recordings[pass_index],
			_setups[pass_index].config, simulation.get_start_tick())
	var state: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	var open: int = 0
	for planned: Dictionary in plan:
		open += 1 if planned["pass"] == pass_index else 0
	var to_place: bool = PASSES[pass_index].get("placed", false)
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var wait_ticks: int = ceili(MAX_WAIT_SECONDS / _tick_seconds)
	while open > 0 and simulation.get_tick() < last_tick:
		player.write_frame(simulation.get_tick(), inputs)
		simulation.step(inputs)
		simulation.copy_state_to(state)
		if to_place and _is_racing(state):
			to_place = false
			if simulation.restore(_placed_bytes(state, pass_index)) != OK:
				return
			continue
		for planned: Dictionary in plan:
			if planned["pass"] != pass_index or planned["closed"]:
				continue
			var accepted: bool = shows(planned, state)
			if planned["first_tick"] < 0:
				if accepted:
					planned["first_tick"] = state.tick
					planned["last_tick"] = state.tick
			elif accepted and state.tick - planned["first_tick"] <= wait_ticks:
				planned["last_tick"] = state.tick
			else:
				planned["closed"] = true
				open -= 1
		if state.phase == RaceState.Phase.ENDED:
			break


static func _is_racing(state: RaceState) -> bool:
	return state.phase == RaceState.Phase.RACING and state.tick > state.start_tick


## The bytes of a snapshot of `state` with the racer of the pass `PLACEMENT_LEAD_M` before the
## standing major blocker in its lane, at its speed (the placement of tests/flow/launch_kit.gd).
func _placed_bytes(state: RaceState, pass_index: int) -> PackedByteArray:
	var racer: RacerState = state.racer_of_slot(_recordings[pass_index].slot)
	var motion: MotionState = MotionState.new()
	motion.route_id = _major.route_id
	motion.s = _major.s_min - PLACEMENT_LEAD_M
	motion.lateral = _course.lane_center_on(_major.route_id, PLACEMENT_LANE)
	motion.lane_from = PLACEMENT_LANE
	motion.lane_to = PLACEMENT_LANE
	motion.forward_speed = racer.motion.forward_speed
	racer.motion = motion
	var stage: int = 0
	while stage < _course.checkpoints.size() and _course.checkpoints[stage] <= motion.s:
		stage += 1
	racer.stage_index = stage
	racer.checkpoints_passed = stage
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(RaceSimulation.snapshot_version_of(state.racers.size()))
	state.write_to(writer)
	return writer.to_bytes()


func _run() -> void:
	var headless: bool = DisplayServer.get_name() == HEADLESS_DISPLAY
	var size: Vector2i = get_tree().root.size
	var driver: SimulationDriver = _screen.get_driver()
	for pass_index: int in PASSES.size():
		if _screen.start_race(_setups[pass_index], _recordings[pass_index]) != OK:
			_finish(1, "ROUTE_CAPTURE_FAILED the race of %s cannot be set up"
					% PASSES[pass_index]["name"])
			return
		if PASSES[pass_index].get("placed", false):
			_advance_until_racing()
			var state: RaceState = RaceState.new()
			state.copy_from(driver.get_current_state())
			if driver.get_simulation().restore(_placed_bytes(state, pass_index)) != OK:
				_finish(1, "ROUTE_CAPTURE_FAILED the placement cannot be restored")
				return
			# The first frames after the restore draw the state before it: the camera starts anew
			# at the placed racer, so only the cut of the placement counts on the way to the shots.
			_screen.get_camera().reset()
			_advance_ticks(2)
			_screen.get_camera().reset()
			_advance_ticks(1)
		for planned: Dictionary in _plan:
			if planned["pass"] != pass_index:
				continue
			if planned["first_tick"] < 0:
				_failed_checks += 1
				_say("ROUTE_CAPTURE_SHOT id=%s state=%s tick=none check=failed file=none"
						% [planned["id"], planned["state"]])
				continue
			# A shot whose ticks an earlier shot of its rule has entered starts at the drawn tick.
			planned["tick"] = maxi(planned["first_tick"], driver.get_previous_state().tick)
			var cuts: int = _advance_to(planned["tick"])
			while (_hiding_proxy() >= 0 and planned["tick"] < planned["last_tick"]
					and driver.is_running()):
				planned["tick"] += 1
				cuts += _advance_to(planned["tick"])
			var debug_tools: Node = _shell.get_context().debug_tools
			var collision: bool = planned.get("collision", false)
			if debug_tools != null and debug_tools.has_method(DEBUG_SHOW_METHOD):
				debug_tools.call(DEBUG_SHOW_METHOD, collision)
			_screen.refresh_view()
			var record: Dictionary = _measure(planned, size, cuts,
					not collision or debug_tools != null)
			_records.append(record)
			if not record["check"]:
				_failed_checks += 1
			var file: String = "skipped-headless"
			if not headless:
				_label.text = _label_text(record)
				var image: Image = await _grab()
				file = _keep(image, record, size)
			record["file"] = file
			_say(_shot_line(record))
		var tools: Node = _shell.get_context().debug_tools
		if tools != null and tools.has_method(DEBUG_SHOW_METHOD):
			tools.call(DEBUG_SHOW_METHOD, false)
	var sheets: int = 0
	if _cmp_dir != "":
		for reference: Dictionary in REFERENCES:
			sheets += 1
			var sheet_file: String = "skipped-headless"
			if not headless:
				sheet_file = await _save_comparison(reference, size)
			_say("ROUTE_CAPTURE_COMPARISON shots=%s reference=%s file=%s" % [
					",".join(COMPARED_SHOTS), reference["file"], sheet_file])
	var wanted: int = SHOTS.size() + sheets
	var report: String = ("ROUTE_CAPTURE_RESULT shots=%d comparisons=%d saved=%d of=%d"
			+ " failed_checks=%d size=%dx%d display=%s driver=%s method=%s tick_rate=%d course=%s"
			+ " %s commit=%s out_dir=%s cmp_dir=%s") % [_records.size(), sheets, _saved, wanted,
			_failed_checks, size.x, size.y, DisplayServer.get_name(),
			RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(),
			_shell.get_context().simulation_config.ticks_per_second, _course.course_id,
			_camera_text().replace(" ", "_"), _commit, _out_dir, _cmp_dir]
	_finish(0 if _failed_checks == 0 and (headless or _saved == wanted) else 1, report)


func _advance_until_racing() -> void:
	var driver: SimulationDriver = _screen.get_driver()
	while driver.is_running() and not _is_racing(driver.get_current_state()):
		driver.advance(_tick_seconds)
		_screen.refresh_view(_tick_seconds)


func _advance_ticks(count: int) -> void:
	var driver: SimulationDriver = _screen.get_driver()
	for step: int in count:
		if driver.is_running():
			driver.advance(_tick_seconds)
			_screen.refresh_view(_tick_seconds)


## Steps the race of the screen until the state of `tick` is the one that is drawn: one tick more
## than the named one, because at fraction 0 the screen draws the state before the last one. The
## camera gets the interval of every tick. Returns the number of frames in which the camera cut.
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


## What the screen draws now, measured on its real nodes: the motion of the racer, the state of
## the camera, and where the racer and the horizon lie in the picture.
func _measure(planned: Dictionary, size: Vector2i, cuts: int, display_ok: bool) -> Dictionary:
	var pass_index: int = planned["pass"]
	var driver: SimulationDriver = _screen.get_driver()
	var drawn: RaceState = (driver.get_previous_state() if driver.is_running()
			else driver.get_current_state())
	var racer_state: RacerState = drawn.racer_of_slot(_recordings[pass_index].slot)
	var motion: MotionState = racer_state.motion
	var camera: FollowCamera = _screen.get_camera()
	var racer: RacerStandIn = _screen.get_racer()
	var aspect: float = float(size.x) / float(size.y) if size.y > 0 else 16.0 / 9.0
	var view: Transform3D = ViewProjection.view_of(camera.global_transform)
	var tan_half: float = ViewProjection.tan_half(camera.fov)
	var bounds: Rect2 = ViewProjection.place_bounds(view * racer.global_transform, tan_half,
			aspect, _body_corners(racer))
	var margins: Vector2 = ViewProjection.edge_margins(bounds)
	var level: Vector3 = -camera.global_basis.z
	level.y = 0.0
	var horizon: Vector3 = ViewProjection.place(view, tan_half, aspect,
			camera.global_position + level.normalized() * FAR_AWAY_M)
	var hidden_by: int = _hiding_proxy()
	var arrows: PackedInt32Array = _arrows_in_view(view, tan_half, aspect)
	var arrows_ok: bool = (not planned.get("arrows", false) or (_preview >= 0
			and _preview_lanes > 0 and arrows[_preview] == _preview_lanes))
	var state_ok: bool = (drawn.tick == planned["tick"] and shows(planned, drawn)
			and is_equal_approx(racer.get_drawn_s(), motion.s)
			and margins.x >= 0.0 and margins.y >= 0.0 and display_ok and hidden_by < 0
			and cuts == (1 if planned.get("cut", false) else 0) and arrows_ok)
	return {
		"id": planned["id"], "state": planned["state"], "tick": planned["tick"],
		"first_tick": planned["first_tick"], "last_tick": planned["last_tick"],
		"hidden_by": hidden_by,
		"race_tick": drawn.tick - drawn.start_tick, "script": PASSES[pass_index]["name"],
		"seed": _recordings[pass_index].race_seed, "check": state_ok, "route": motion.route_id,
		"s": motion.s, "lateral": motion.lateral, "height": motion.height, "mode": motion.mode,
		"recovery": motion.recovery, "rail": racer_state.grind.rail_id, "cuts": cuts,
		"lift": camera.get_model().get_lift(), "share": camera.get_avoidance().get_share(),
		"racer": bounds, "horizon_y": horizon.y, "collision": planned.get("collision", false),
		"arrows": arrows, "file": "",
	}


## The arrows of each branch preview of the course that lie wholly inside the frame of the picture
## and near enough to be read: every corner of the box of the arrow's mesh in front of the camera,
## inside the viewport and at most `ARROW_VIEW_M` deep. A projection only: an arrow behind a lip or
## a hazard counts as well.
func _arrows_in_view(view: Transform3D, tan_half: float, aspect: float) -> PackedInt32Array:
	var visuals: CourseVisuals = _screen.get_visuals()
	var previews: Array[BranchPreview] = _shell.get_context().branch_previews
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(previews.size())
	counts.fill(0)
	for index: int in previews.size():
		var preview: BranchPreview = previews[index]
		if (preview == null or preview.connector < 0
				or preview.connector >= _course.connectors.size()
				or _course.connectors[preview.connector] == null):
			continue
		for lane: int in _course.lane_count_on(_course.connectors[preview.connector].from_route):
			var node: MeshInstance3D = visuals.arrow_node(index, lane)
			if node == null or node.mesh == null or not node.is_visible_in_tree():
				continue
			var box: AABB = node.mesh.get_aabb()
			var to_view: Transform3D = view * node.global_transform
			var corners: PackedVector3Array = PackedVector3Array()
			var deepest: float = 0.0
			for corner: int in 8:
				corners.append(box.get_endpoint(corner))
				deepest = maxf(deepest, -(to_view * corners[corner]).z)
			var margins: Vector2 = ViewProjection.edge_margins(ViewProjection.place_bounds(
					to_view, tan_half, aspect, corners))
			if margins.x >= 0.0 and margins.y >= 0.0 and deepest <= ARROW_VIEW_M:
				counts[index] += 1
	return counts


## The id of the first hazard whose drawn box crosses a line of sight from the camera to the racer
## (`SIGHT_INSET`), or -1 if every line is clear. The boxes are the meshes of the proxy visuals
## of `CourseVisuals` with their children (the roof of a moving blocker), each tested in its own
## coordinates, so a box that turns with a curve is tested as drawn.
func _hiding_proxy() -> int:
	var eye: Vector3 = _screen.get_camera().global_position
	var racer: RacerStandIn = _screen.get_racer()
	var height: float = racer.get_drawn_body_height()
	var targets: PackedVector3Array = PackedVector3Array([racer.global_transform
			* Vector3(0.0, 0.5 * height, 0.0)])
	for corner: Vector3 in _body_corners(racer):
		var inset: Vector3 = Vector3(corner.x * SIGHT_INSET,
				lerpf(0.5 * height, corner.y, SIGHT_INSET), corner.z * SIGHT_INSET)
		targets.append(racer.global_transform * inset)
	var visuals: CourseVisuals = _screen.get_visuals()
	for proxy_id: int in _sight_ids:
		var node: MeshInstance3D = visuals.proxy_node(proxy_id)
		if node == null or not node.is_visible_in_tree():
			continue
		if _crosses(node, eye, targets):
			return proxy_id
		for child: Node in node.get_children():
			if child is MeshInstance3D and _crosses(child as MeshInstance3D, eye, targets):
				return proxy_id
	return -1


## True if the box of the mesh of `node` crosses a segment from `eye` to one of `targets`.
static func _crosses(node: MeshInstance3D, eye: Vector3, targets: PackedVector3Array) -> bool:
	if node.mesh == null:
		return false
	var box: AABB = node.mesh.get_aabb()
	var inverse: Transform3D = node.global_transform.affine_inverse()
	var local_eye: Vector3 = inverse * eye
	for target: Vector3 in targets:
		if box.intersects_segment(local_eye, inverse * target) != null:
			return true
	return false


## The eight corners of the box of the stand-in racer, in its own coordinates.
func _body_corners(racer: RacerStandIn) -> PackedVector3Array:
	var half_width: float = 0.5 * _params.racer_width
	var half_length: float = 0.5 * _params.racer_length
	var corners: PackedVector3Array = PackedVector3Array()
	for x: float in [-half_width, half_width]:
		for y: float in [0.0, racer.get_drawn_body_height()]:
			for z: float in [-half_length, half_length]:
				corners.append(Vector3(x, y, z))
	return corners


func _shot_line(record: Dictionary) -> String:
	var racer: Rect2 = record["racer"]
	var arrows: PackedStringArray = PackedStringArray()
	for count: int in record["arrows"]:
		arrows.append(str(count))
	return ("ROUTE_CAPTURE_SHOT id=%s state=%s script=%s seed=%d tick=%d first_tick=%d"
			+ " last_tick=%d hidden_by=%d race_seconds=%.3f"
			+ " route=%d s=%.3f lateral=%.3f height=%.3f mode=%d recovery=%d rail=%d cuts=%d"
			+ " lift=%.3f share=%.3f racer_x=%.3f..%.3f racer_y=%.3f..%.3f horizon_y=%.3f"
			+ " arrows=%s route_display=%s check=%s file=%s") % [record["id"], record["state"],
			record["script"], record["seed"], record["tick"], record["first_tick"],
			record["last_tick"], record["hidden_by"],
			float(record["race_tick"]) * _tick_seconds, record["route"], record["s"],
			record["lateral"], record["height"], record["mode"], record["recovery"],
			record["rail"], record["cuts"], record["lift"], record["share"], racer.position.x,
			racer.end.x, racer.position.y, racer.end.y, record["horizon_y"],
			",".join(arrows), record["collision"], "ok" if record["check"] else "failed",
			record["file"]]


## The image of the window once the state that was set has been drawn; null with `_grab_problem`
## if there is none.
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


## Saves the picture of a shot and keeps the pictures of the compared shots as panels. Returns what
## the line of the shot names as its file.
func _keep(image: Image, record: Dictionary, size: Vector2i) -> String:
	if image == null:
		return "not-saved(%s)" % _grab_problem
	# A window wider than 16:9 is the layout check of docs/VISUAL_REFERENCE_MAP.md section 4.1,
	# named `uw_...` by section 4.3.
	var path: String = _out_dir.path_join("%s%s_%s_%s_%dx%d.png" % [
			ULTRAWIDE_PREFIX if _is_ultrawide(size) else "", record["id"], SUBJECT,
			record["state"], size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	if COMPARED_SHOTS.has(record["id"]):
		_panels[record["id"]] = _fit_inside(image)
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


## The text at the top of every picture of the window.
func _label_text(record: Dictionary) -> String:
	return "%s | %s\n%s %s tick %d | %s seed %d%s\n%s" % [LABEL_TEXT, LABEL_NOTE, record["id"],
			record["state"], record["tick"], record["script"], record["seed"],
			" | F3 route display" if record["collision"] else "", _camera_text()]


## The record of a compared shot, or an empty one.
func _record_of(id: String) -> Dictionary:
	for record: Dictionary in _records:
		if record["id"] == id:
			return record
	return {}


## Builds and saves the sheet of one reference: the reference beside the split, and its notes with
## the measured framing beside the view from the elevated branch. Returns the path, or
## `not-saved(reason)`.
func _save_comparison(reference: Dictionary, size: Vector2i) -> String:
	for id: String in COMPARED_SHOTS:
		if not _panels.has(id):
			return "not-saved(no picture of %s)" % id
	var source: Image = Image.load_from_file(ProjectSettings.globalize_path(reference["path"]))
	if source == null or source.is_empty():
		return "not-saved(cannot read %s)" % reference["path"]
	var layout_size: Vector2i = Vector2i(2 * PANEL_SIZE.x, CMP_HEADER_PX + 2 * (CMP_LABEL_PX
			+ PANEL_SIZE.y) + CMP_FOOTER_PX)
	var layout: Control = _make_layout(layout_size)
	var ultrawide: bool = _is_ultrawide(size)
	layout.add_child(_make_text(("FIRST GREYBOX EVIDENCE ONLY: route vocabulary and framing beside"
			+ " a reference; C08 and E02 stay Phase 08 acceptance (docs/VISUAL_REFERENCE_MAP.md)."
			+ "\nThe in-engine panels show %s: %s.%s") % [LABEL_TEXT, LABEL_NOTE,
			" Ultrawide window: fitted, a layout check (VRM 4.1)." if ultrawide else ""], 20,
			Vector2(12.0, 6.0), TEXT_COLOR))
	var first_row: float = float(CMP_HEADER_PX + CMP_LABEL_PX)
	var second_row: float = first_row + float(PANEL_SIZE.y + CMP_LABEL_PX)
	var right: float = float(PANEL_SIZE.x)
	layout.add_child(_make_text("REFERENCE (concept art, not in-engine): %s" % reference["file"],
			20, Vector2(10.0, float(CMP_HEADER_PX) + 3.0), PLAIN_TEXT_COLOR))
	layout.add_child(_make_picture(_fit_reference(source), Vector2(0.0, first_row)))
	var notes: PackedStringArray = PackedStringArray([reference["note"], ""])
	for index: int in COMPARED_SHOTS.size():
		var id: String = COMPARED_SHOTS[index]
		var record: Dictionary = _record_of(id)
		var racer: Rect2 = record.get("racer", Rect2())
		layout.add_child(_make_text("IN-ENGINE: %s %s %s %dx%d seed %d" % [TASK_ID, id, _commit,
				size.x, size.y, record.get("seed", 0)], 20, Vector2(right + 10.0,
				(first_row if index == 0 else second_row) - float(CMP_LABEL_PX) + 3.0),
				PLAIN_TEXT_COLOR))
		layout.add_child(_make_picture(_panels[id], Vector2(right,
				first_row if index == 0 else second_row)))
		notes.append(("%s %s (%s, tick %d): route %d at %.1f m, racer x %.1f to %.1f %%, y %.1f"
				+ " to %.1f %%,\nhorizon at %.1f %% from the top (computed from the camera)") % [id,
				record.get("state", ""), record.get("script", ""), record.get("tick", -1),
				record.get("route", -1), record.get("s", 0.0), 100.0 * racer.position.x,
				100.0 * racer.end.x, 100.0 * racer.position.y, 100.0 * racer.end.y,
				100.0 * float(record.get("horizon_y", 0.0))])
	notes.append("")
	notes.append("Not compared: materials, lighting, crowds, trains, signage and the athletes;")
	notes.append("the greybox draws the routes of the data, not the art of the reference.")
	layout.add_child(_make_text("NOTES", 20,
			Vector2(10.0, second_row - float(CMP_LABEL_PX) + 3.0), PLAIN_TEXT_COLOR))
	layout.add_child(_make_text("\n".join(notes), 18, Vector2(12.0, second_row + 8.0),
			PLAIN_TEXT_COLOR))
	layout.add_child(_make_text("%s (starting ranges of MASTER 6)\n%s | %s" % [_camera_text(),
			TASK_ID, _commit], 20, Vector2(12.0, float(layout_size.y - CMP_FOOTER_PX) + 4.0),
			TEXT_COLOR))
	var image: Image = await _render_layout(layout, layout_size)
	var path: String = _cmp_dir.path_join("cmp_%s_%s_%dx%d.png" % ["-".join(COMPARED_SHOTS),
			reference["slug"], size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	return path


## True for a window wider than 16:9 (with one pixel of room).
static func _is_ultrawide(size: Vector2i) -> bool:
	return size.x * 9 > size.y * 16 + 9


## The reference scaled uniformly to the height of a panel; a missing pixel column is padded and an
## extra one cropped at the edges, centred (docs/VISUAL_REFERENCE_MAP.md section 4.5).
func _fit_reference(reference: Image) -> Image:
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


## A capture scaled uniformly into a panel, centred on black: a window of another aspect is
## letterboxed, never stretched or cropped.
func _fit_inside(image: Image) -> Image:
	var scaled: Image = image.duplicate() as Image
	scaled.convert(Image.FORMAT_RGB8)
	var scale: float = minf(float(PANEL_SIZE.x) / float(image.get_width()),
			float(PANEL_SIZE.y) / float(image.get_height()))
	var width: int = mini(roundi(float(image.get_width()) * scale), PANEL_SIZE.x)
	var height: int = mini(roundi(float(image.get_height()) * scale), PANEL_SIZE.y)
	scaled.resize(width, height, Image.INTERPOLATE_LANCZOS)
	var panel: Image = Image.create_empty(PANEL_SIZE.x, PANEL_SIZE.y, false, Image.FORMAT_RGB8)
	panel.fill(Color.BLACK)
	@warning_ignore("integer_division")
	panel.blit_rect(scaled, Rect2i(0, 0, width, height), Vector2i((PANEL_SIZE.x - width) / 2,
			(PANEL_SIZE.y - height) / 2))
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


## Draws a layout once, in a viewport of its own size, and returns the image.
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


## The label of the pictures: at the top centre, between the rank panel and the race panel and
## above the horizon, so that it covers no part of the HUD (as in scripts/capture/hud_capture.gd).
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
	_label.offset_bottom = 84.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override(&"font_size", 17)
	_label.add_theme_color_override(&"font_color", TEXT_COLOR)
	_label.add_theme_color_override(&"font_outline_color", OUTLINE_COLOR)
	_label.add_theme_constant_override(&"outline_size", 6)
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
