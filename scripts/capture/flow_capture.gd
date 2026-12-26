extends "res://scripts/capture/hud_capture.gd"
## Capture fixture of the FLOW feedback (scenes/capture/flow_capture.tscn; task
## 02-flow-hud-feedback; docs/VISUAL_REFERENCE_MAP.md sections 3.3 (C05, C06, C07), 3.4 and 4).
## It extends the fixture of the race HUD (scripts/capture/hud_capture.gd: the real shell, the
## plan of the shots by a first headless pass, the pictures, the comparison sheets, the label and
## the log) with the races, shots and checks of the FLOW loop: the FLOW panel bound to the FLOW of
## the state (empty, below 40, READY, a running boost, OVERDRIVE READY, a running Overdrive), each
## skill callout of a confirmed event, the Powerstep sparks and pips of the tiers 1, 2 and 3 (Gold
## Step), the trails, the speed lines, the field of view of the camera and the offscreen
## indicators of the rivals, with reduced effects off and, for two states, on.
##
## Every race is a real race of the race screen, driven by recorded scripts tick by tick (no AI):
## - `skilled`: the skilled script of task 02-skilled-vs-safe (slot 0, BLAZE) against three clean
##   scripts. Its meter never reaches 100, so at race second 30 three grants of 40 FLOW are handed
##   to the economy through its test entry point (`RaceSimulation.submit_skill_event`; the label of
##   each later picture says so), and the next BOOST press of the script starts an Overdrive.
## - `chain`: the chain course of the Powerstep suites (tests/flow/powerstep_kit.gd), saved as
##   capture data with its script (scenes/capture/flow_capture_chain_*.tres, written by
##   development/autonomy/evidence/02-flow-hud-feedback/make_chain_capture.gd): no three dodge
##   rows of the greybox course lie within the chain gap of 1.8 s, so it has no Gold Step. A shell
##   with `GameManager.course_override` races and draws that course.
## Each race is played a second time with reduced effects (`AppContext.reduced_effects`).
##
## Arguments and output as in hud_capture.gd; the lines start with FLOW_CAPTURE_SHOT,
## FLOW_CAPTURE_COMPARISON, FLOW_CAPTURE_RESULT and FLOW_CAPTURE_FAILED.

const FLOW_TASK_ID: String = "02-flow-hud-feedback"
const FLOW_SUBJECT: String = "flow-hud"
const FLOW_LABEL_TEXT: String = ("IN-ENGINE | TEMPORARY ASSETS: placeholder racer, greybox,"
		+ " engine font, first effects | not final art")
const FLOW_FAILED: String = "FLOW_CAPTURE_FAILED"
const HUD_FAILED: String = "HUD_CAPTURE_FAILED"
const CHAIN_COURSE_PATH: String = "res://scenes/capture/flow_capture_chain_course.tres"
const CHAIN_SCRIPT_PATH: String = "res://scenes/capture/flow_capture_chain_script.tres"
const CHAIN: String = "chain"
## The fill of the skilled race: at this race time, one grant of `FILL_FLOW` for each of the
## opportunities `FILL_OPPORTUNITIES` (ids that no course has) with the action `FILL_ACTION`.
const FILL_SECONDS: float = 30.0
const FILL_OPPORTUNITIES: PackedInt32Array = [9101, 9102, 9103]
const FILL_FLOW: int = 40
const FILL_ACTION: int = 1

## What the state of a tick must show for a shot, besides RULE_RACE_TIME of the HUD fixture
## (with `empty`: before the first grant of the local racer).
const RULE_FLOW_BELOW: StringName = &"flow-below-boost"
const RULE_FLOW_READY: StringName = &"flow-ready"
const RULE_BOOST: StringName = &"boost"
const RULE_CALLOUT: StringName = &"callout"
const RULE_CHARGE: StringName = &"charge"
const RULE_OVERDRIVE_READY: StringName = &"overdrive-ready"
const RULE_OVERDRIVE: StringName = &"overdrive"

## The races, in this order (see the top of the file). `shown` is a script name of the greybox
## scripts or a path; `fill` adds the fill of the meter; `reduced` sets reduced effects.
## The fill has races of its own: the Overdrive moves the racer ahead of the presses of its script,
## which then miss the marked launch of the trick and the landing.
const FLOW_PASSES: Array[Dictionary] = [
	{"name": "skilled", "shown": "skill_skilled", "rivals": ["clean_05", "clean_07", "clean_09"]},
	{"name": "skilled-fill", "shown": "skill_skilled",
			"rivals": ["clean_05", "clean_07", "clean_09"], "fill": true},
	{"name": "skilled-fill-reduced", "shown": "skill_skilled",
			"rivals": ["clean_05", "clean_07", "clean_09"], "fill": true, "reduced": true},
	{"name": "chain", "shown": CHAIN_SCRIPT_PATH, "rivals": ["clean_05", "clean_07", "clean_09"],
			"course": CHAIN},
	{"name": "chain-reduced", "shown": CHAIN_SCRIPT_PATH,
			"rivals": ["clean_05", "clean_07", "clean_09"], "course": CHAIN, "reduced": true},
]
## The shots, as in hud_capture.gd: the first tick whose state shows the rule, moved by `offset`
## ticks and `after_seconds`. RULE_CALLOUT: the state after the tick of a confirmed event of the
## local racer that shows the callout `kind`. RULE_CHARGE: the charge `value` of the chain.
const FLOW_SHOTS: Array[Dictionary] = [
	{"state": "flow-empty", "catalogue": "c05", "pass": 0, "rule": RULE_RACE_TIME,
			"seconds": 2.0, "empty": true},
	{"state": "flow-below-40", "catalogue": "c05", "pass": 0, "rule": RULE_FLOW_BELOW,
			"after_seconds": 0.3},
	{"state": "flow-ready", "catalogue": "c05", "pass": 0, "rule": RULE_FLOW_READY},
	{"state": "boost-active", "catalogue": "c05", "pass": 0, "rule": RULE_BOOST,
			"after_seconds": 0.5},
	{"state": "callout-perfect-dodge", "catalogue": "c05", "pass": 0, "rule": RULE_CALLOUT,
			"kind": HudCalloutModel.Kind.PERFECT_DODGE, "offset": 6},
	{"state": "callout-perfect-slide", "catalogue": "c05", "pass": 0, "rule": RULE_CALLOUT,
			"kind": HudCalloutModel.Kind.PERFECT_SLIDE, "offset": 6},
	{"state": "callout-trick", "catalogue": "c05", "pass": 0, "rule": RULE_CALLOUT,
			"kind": HudCalloutModel.Kind.TRICK, "offset": 6},
	{"state": "callout-clean-landing", "catalogue": "c05", "pass": 0, "rule": RULE_CALLOUT,
			"kind": HudCalloutModel.Kind.CLEAN_LANDING, "offset": 6},
	{"state": "overdrive-ready", "catalogue": "c07", "pass": 1, "rule": RULE_OVERDRIVE_READY,
			"offset": 2},
	{"state": "overdrive-active", "catalogue": "c07", "pass": 1, "rule": RULE_OVERDRIVE,
			"after_seconds": 0.5},
	{"state": "overdrive-active-reduced", "catalogue": "c07", "pass": 2, "rule": RULE_OVERDRIVE,
			"after_seconds": 0.5},
	{"state": "powerstep-tier-1", "catalogue": "c06", "pass": 3, "rule": RULE_CHARGE, "value": 1,
			"after_seconds": 0.2},
	{"state": "powerstep-tier-2", "catalogue": "c06", "pass": 3, "rule": RULE_CHARGE, "value": 2,
			"after_seconds": 0.2},
	{"state": "gold-step", "catalogue": "c06", "pass": 3, "rule": RULE_CHARGE, "value": 3,
			"after_seconds": 0.2},
	{"state": "gold-step-reduced", "catalogue": "c06", "pass": 4, "rule": RULE_CHARGE,
			"value": 3, "after_seconds": 0.2},
]
## The comparison sheets: the shot of `state` beside a reference. A pitch page of the live race
## (2, 6) is compared by its picture (`inside`); page 7 is placed whole (VISUAL_REFERENCE_MAP 4.5)
## and `part` names what is compared.
const FLOW_COMPARISONS: Array[Dictionary] = [
	{"state": "flow-ready", "file": "17_live_race.png", "slug": "17-live-race",
			"part": "the whole picture"},
	{"state": "flow-ready", "file": "page-02.png", "slug": "page-02",
			"part": "the live-race picture with its HUD", "inside": Vector2i(520, 360)},
	{"state": "flow-ready", "file": "page-06.png", "slug": "page-06",
			"part": "the live-race picture with its HUD", "inside": Vector2i(560, 370)},
	{"state": "gold-step", "file": "page-07.png", "slug": "page-07",
			"part": "the whole page; compared: the POWERSTEP panel and the reward callouts"},
	{"state": "overdrive-ready", "file": "page-07.png", "slug": "page-07",
			"part": ("the whole page; compared: the FLOW panel"
					+ " (FLOW x3, 100 / 100, OVERDRIVE READY)")},
	{"state": "overdrive-active", "file": "page-06.png", "slug": "page-06",
			"part": "the live-race picture with its HUD", "inside": Vector2i(560, 370)},
]
## The known differences of every sheet, each with the phase that owns it.
const COMMON_DIFFERENCES: PackedStringArray = [
	"Athlete models, poses, portraits and emblems: Phase 07. Rivals are not drawn in the world yet"
			+ " (recorded scripts); the offscreen indicators show them.",
	"Display type: the engine font stands in for the licensed font (KI-008). Final HUD art and the"
			+ " final sparks, trails, speed lines and flash: Phase 09 (first shapes here).",
	"Scenery, crowd, trains, banners and lighting of Metro Madness: Phase 08 (greybox here). Module"
			+ " icon and cooldown: Phase 06 (slot hidden).",
	"Real state instead of the example values of the art (VISUAL_REFERENCE_MAP 5): RACE n, time,"
			+ " km/h, FLOW; 10 segments with the READY mark after 4 (item 8).",
]

var _chain_course: RaceCourse = null
var _shell_course: RaceCourse = null
var _pass_problem: String = ""
var _fill_at: int = -1
var _filled_at: int = -1
var _plan_events: Array[RaceEvent] = []
var _plan_granted: bool = false
var _compared_images: Dictionary[String, Image] = {}
var _compared_records: Dictionary[String, Dictionary] = {}


## The course of the chain races.
func get_chain_course() -> RaceCourse:
	return _chain_course


## The differences of the sheets of one catalogue id.
static func differences_of(catalogue: String) -> PackedStringArray:
	var lines: PackedStringArray = COMMON_DIFFERENCES.duplicate()
	match catalogue:
		"c05":
			lines.append("The local racer is BLAZE (slot 0, the skilled script of task"
					+ " 02-skilled-vs-safe), not ECHO in third place as in the art.")
		"c06":
			lines.append("The chain course of the Powerstep tests: no three dodge rows of the"
					+ " greybox course lie within the 1.8 s chain gap of a Gold Step.")
			lines.append("Page 7 shows concept pictures (streaks, baked +15 FLOW and TRICK texts,"
					+ " VISUAL_REFERENCE_MAP 5 item 7); here capped sparks, pips and trails.")
		"c07":
			lines.append("FLOW filled to 100 through the test entry point at race second 30 (the"
					+ " skilled script never reaches 100); its BOOST press starts the Overdrive.")
			lines.append("Page 7 draws 12 segments, gold from the ninth; here 10 segments with the"
					+ " READY mark after 4, all gold at a full meter (item 8).")
	return lines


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
		_log_path = ""
	var states: PackedStringArray = PackedStringArray()
	for shot: Dictionary in FLOW_SHOTS:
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


## Builds the shell of the greybox course, loads the scripts and the chain course, and plans the
## shots.
func _build() -> PackedStringArray:
	_chain_course = load(CHAIN_COURSE_PATH) as RaceCourse
	if _chain_course == null:
		return PackedStringArray(["%s is not a course" % CHAIN_COURSE_PATH])
	var problem: String = _use_shell(null)
	if problem != "":
		return PackedStringArray([problem])
	var context: AppContext = _shell.get_context()
	for entry: Dictionary in FLOW_PASSES:
		var shown: RaceInputScript = _load_named(entry["shown"])
		if shown == null:
			return PackedStringArray(["the recorded script %s does not load" % entry["shown"]])
		var rivals: Array[RaceInputScript] = []
		var slots: Array[int] = [shown.slot]
		for script_name: String in entry["rivals"]:
			var rival: RaceInputScript = _load_named(script_name)
			if rival == null:
				return PackedStringArray(["the recorded script %s does not load" % script_name])
			rivals.append(rival)
			slots.append(rival.slot)
		slots.sort()
		var race_setup: RaceSetup = ScriptedRaceRuns.setup_for(shown, context)
		if entry.get("course", "") == CHAIN:
			race_setup.course = _chain_course
		race_setup.racer_slots = PackedInt32Array(slots)
		_shown.append(shown)
		_rivals.append(rivals)
		_setups.append(race_setup)
	_tick_seconds = context.simulation_config.tick_seconds()
	_plan = _plan_shots()
	_add_label()
	return PackedStringArray()


func _load_named(script_name: String) -> RaceInputScript:
	if script_name.begins_with(RES_PREFIX):
		return load(script_name) as RaceInputScript
	return _load_script(script_name)


## Shows the shell of a course (null: the greybox course of the data file); the shell before is
## freed, so that one camera and one HUD are drawn. Returns why that failed, or "".
func _use_shell(course: RaceCourse) -> String:
	if _shell != null:
		remove_child(_shell)
		_shell.free()
		_shell = null
		_screen = null
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	var shell: GameManager = scene.instantiate() as GameManager if scene != null else null
	if shell == null:
		return "%s is not the application shell" % SHELL_SCENE_PATH
	shell.user_args = UserArgs.new()
	shell.embedded = true
	shell.course_override = course
	shell.name = "Shell"
	add_child(shell)
	_shell = shell
	_shell_course = course
	_screen = shell.get_race_screen()
	if _screen == null or shell.is_finished():
		return "the shell did not show the race screen"
	_roster = _screen.get_hud().get_roster()
	# From here on the fixture advances the race: the frame time of the engine moves nothing.
	_screen.get_driver().auto_advance = false
	return ""


func _plan_shots() -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	for shot: Dictionary in FLOW_SHOTS:
		if not _wanted.has(shot["state"]):
			continue
		var planned: Dictionary = shot.duplicate()
		planned["tick"] = -1
		planned["from"] = -1
		planned["from_place"] = -1
		plan.append(planned)
	for pass_index: int in FLOW_PASSES.size():
		_plan_pass(pass_index, plan)
	return plan


## The first pass of a race: the same set-up, scripts and fill, stepped until every shot of the
## race has its tick. The events of each step decide the callout shots.
func _plan_pass(pass_index: int, plan: Array[Dictionary]) -> void:
	var open: Array[Dictionary] = []
	for planned: Dictionary in plan:
		if planned["pass"] == pass_index:
			open.append(planned)
	if open.is_empty():
		return
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(_setups[pass_index]) != OK:
		return
	var players: Array[InputScriptPlayer] = _players_of(pass_index, simulation.get_start_tick())
	var slot: int = _shown[pass_index].slot
	var fill_tick: int = _fill_tick_of(pass_index, simulation.get_start_tick())
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks() + 1
	_plan_events = []
	_plan_granted = false
	var left: int = open.size() - _settle(open, state, slot)
	while left > 0 and state.phase != RaceState.Phase.ENDED and simulation.get_tick() <= last_tick:
		if simulation.get_tick() == fill_tick:
			_fill(simulation, slot, _setups[pass_index].race_id)
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		_plan_events = simulation.step(inputs)
		for event: RaceEvent in _plan_events:
			if event.type == RaceEvents.FLOW_GRANTED and event.actor_slot == slot:
				_plan_granted = true
		simulation.copy_state_to(state)
		left -= _settle(open, state, slot)
	_plan_events = []


## The tick whose step takes the fill of a race that starts racing at `start_tick`; -1 without.
func _fill_tick_of(pass_index: int, start_tick: int) -> int:
	if not FLOW_PASSES[pass_index].get("fill", false):
		return -1
	return start_tick + _setups[pass_index].config.seconds_to_ticks(FILL_SECONDS)


## Queues the grants of the fill for the next step (the test entry point of the economy).
func _fill(simulation: RaceSimulation, slot: int, race_id: int) -> void:
	for opportunity: int in FILL_OPPORTUNITIES:
		var key: int = SkillActionId.create(race_id, slot, opportunity, FILL_ACTION).key()
		simulation.submit_skill_event(slot, SkillEvent.skill(key, opportunity,
				RewardGroup.Kind.HAZARD, FILL_FLOW))


## True if a state of the first pass shows what the rule of a shot names, for the racer of
## `slot`. RULE_CALLOUT reads the events of the step that made the state.
func shows(planned: Dictionary, state: RaceState, slot: int) -> bool:
	var racer: RacerState = state.racer_of_slot(slot)
	if racer == null or state.phase != RaceState.Phase.RACING:
		return false
	var race_setup: RaceSetup = _setups[planned["pass"]]
	var flow: FlowComponent = racer.flow
	var status: FlowViewModel.Status = FlowViewModel.status_of(flow.meter, flow.boost.kind,
			race_setup.flow.boost_threshold_flow, race_setup.flow.overdrive_threshold_flow)
	match planned["rule"]:
		RULE_RACE_TIME:
			return (state.tick - state.start_tick == race_setup.config.seconds_to_ticks(
					float(planned["seconds"])) and not (planned.get("empty", false)
					and _plan_granted))
		RULE_FLOW_BELOW:
			return flow.meter > 0 and status == FlowViewModel.Status.NONE
		RULE_FLOW_READY:
			return status == FlowViewModel.Status.READY
		RULE_BOOST:
			return flow.boost.kind == BoostState.Kind.BOOST
		RULE_OVERDRIVE_READY:
			return status == FlowViewModel.Status.OVERDRIVE_READY
		RULE_OVERDRIVE:
			return flow.boost.kind == BoostState.Kind.OVERDRIVE
		RULE_CHARGE:
			return flow.powerstep.charge == int(planned["value"])
		RULE_CALLOUT:
			for event: RaceEvent in _plan_events:
				if event.actor_slot == slot and HudCalloutModel.kind_of(event) == int(
						planned["kind"]):
					return true
	return false


## True if the screen shows what the rule of a shot names: the state rules on the state of the
## screen, the empty FLOW panel and the callouts on the HUD.
func _screen_shows(planned: Dictionary, state: RaceState, slot: int) -> bool:
	var hud: RaceHud = _screen.get_hud()
	match planned["rule"]:
		RULE_RACE_TIME:
			return (state.tick - state.start_tick == _setups[planned["pass"]].config
					.seconds_to_ticks(float(planned["seconds"])) and (not planned.get("empty",
					false) or hud.get_flow_model().is_empty()))
		RULE_CALLOUT:
			for row: HudCalloutRow in hud.get_callouts().get_shown_rows():
				if row.get_kind() == int(planned["kind"]):
					return true
			return false
	return shows(planned, state, slot)


func _run() -> void:
	var headless: bool = DisplayServer.get_name() == HEADLESS_DISPLAY
	var size: Vector2i = get_tree().root.size
	var ultrawide: bool = (size.y > 0
			and float(size.x) / float(size.y) > BASE_ASPECT + ASPECT_TOLERANCE)
	for pass_index: int in FLOW_PASSES.size():
		var stops: Array[Dictionary] = _stops_of(pass_index)
		if stops.is_empty():
			continue
		if not _start_pass(pass_index):
			_finish(1, "%s the race %s cannot be set up: %s" % [FLOW_FAILED,
					FLOW_PASSES[pass_index]["name"], _pass_problem])
			return
		for planned: Dictionary in stops:
			if planned["tick"] < 0:
				_failed_checks += 1
				_say("FLOW_CAPTURE_SHOT state=%s tick=none check=failed file=none"
						% planned["state"])
				continue
			_advance_to(planned["tick"])
			var record: Dictionary = _measure(planned, size)
			var file: String = "skipped-headless"
			if headless:
				# Containers lay out their children in the frames after a change: the callouts and
				# the indicators are measured as the next frame would draw them.
				for frame: int in SETTLE_FRAMES:
					await get_tree().process_frame
				_measure_layout(record, size)
			else:
				_label.text = _label_text(record, size)
				var image: Image = await _grab()
				# Measured again as drawn: containers lay out their children before the picture.
				_measure_layout(record, size)
				file = _keep(image, record, size, ultrawide)
			record["file"] = file
			_records.append(record)
			if not record["check"]:
				_failed_checks += 1
			_say(_shot_line(record), true)
	var comparisons: int = 0
	if not ultrawide:
		for comparison: Dictionary in FLOW_COMPARISONS:
			if not _wanted.has(comparison["state"]):
				continue
			comparisons += 1
			var outcome: Dictionary = {"file": "skipped-headless", "part": "-"}
			if not headless:
				outcome = await _save_comparison(comparison, size)
			_say("FLOW_CAPTURE_COMPARISON shot=%s reference=%s part=%s file=%s" % [
					comparison["state"], comparison["file"], outcome["part"], outcome["file"]])
	var wanted: int = _plan.size() + comparisons
	var report: String = ("FLOW_CAPTURE_RESULT shots=%d comparisons=%d saved=%d of=%d"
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


## Starts a race on the shell of its course, with the effects setting of its pass.
func _start_pass(pass_index: int) -> bool:
	var entry: Dictionary = FLOW_PASSES[pass_index]
	var course: RaceCourse = _chain_course if entry.get("course", "") == CHAIN else null
	_pass_problem = ""
	if _shell == null or _shell_course != course:
		_pass_problem = _use_shell(course)
		if _pass_problem != "":
			return false
	_shell.get_context().reduced_effects = bool(entry.get("reduced", false))
	_screen.get_hud().set_roster(_roster)
	var rivals: Array[RaceInputScript] = []
	rivals.assign(_rivals[pass_index])
	var error: Error = _screen.start_race(_setups[pass_index], _shown[pass_index], rivals)
	if error != OK:
		_pass_problem = error_string(error)
		return false
	_fill_at = _fill_tick_of(pass_index, _screen.get_simulation().get_start_tick())
	_filled_at = -1
	return true


## Steps the race of the screen to `tick`, one tick per frame of the tick interval, and hands
## the fill to the race before the step of its tick.
func _advance_to(tick: int) -> void:
	var driver: SimulationDriver = _screen.get_driver()
	var simulation: RaceSimulation = _screen.get_simulation()
	while driver.is_running() and driver.get_current_state().tick < tick:
		if _filled_at < 0 and simulation.get_tick() == _fill_at:
			_fill(simulation, _screen.get_racer_slot(), _screen.get_setup().race_id)
			_filled_at = simulation.get_tick()
		driver.advance(_tick_seconds)
		_screen.refresh_view(_tick_seconds)


## What the HUD, the effects and the camera show now, against what the state of the tick says.
func _measure(planned: Dictionary, size: Vector2i) -> Dictionary:
	var pass_index: int = planned["pass"]
	var flow_config: FlowConfig = _setups[pass_index].flow
	var hud: RaceHud = _screen.get_hud()
	var state: RaceState = _screen.get_driver().get_current_state()
	var slot: int = _screen.get_racer_slot()
	var racer: RacerState = state.racer_of_slot(slot)
	var flow: FlowComponent = racer.flow
	var model: FlowViewModel = hud.get_flow_model()
	var panel: HudFlowPanel = hud.get_flow_panel()
	var reduced: bool = bool(FLOW_PASSES[pass_index].get("reduced", false))
	var problems: PackedStringArray = PackedStringArray()
	_expect(problems, "tick", state.tick, planned["tick"])
	_expect(problems, "rule", _screen_shows(planned, state, slot), true)
	_expect(problems, "reduced effects", _shell.get_context().reduced_effects, reduced)
	if _fill_at >= 0 and state.tick > _fill_at:
		_expect(problems, "fill tick", _filled_at, _fill_at)
	# The FLOW panel shows the FLOW of the state, or its empty state before the first grant.
	var empty: bool = model.is_empty()
	var status: FlowViewModel.Status = FlowViewModel.status_of(flow.meter, flow.boost.kind,
			flow_config.boost_threshold_flow, flow_config.overdrive_threshold_flow)
	var status_key: StringName = FlowViewModel.STATUS_KEYS[status]
	var tier: int = FlowViewModel.tier_of(flow.combo_count, flow_config.combo_tier_starts,
			flow_config.combo_multiplier_cap)
	_expect(problems, "flow value", model.get_value(), null if empty else flow.meter)
	_expect(problems, "flow text", panel.get_value_text(), "" if empty else UiText.format(
			&"HUD_FLOW_VALUE", {"value": flow.meter, "max": flow_config.meter_max_flow}))
	_expect(problems, "flow segments", panel.get_lit_count(), 0 if empty else
			FlowViewModel.lit_of(flow.meter, flow_config.meter_max_flow, panel.get_segment_count()))
	_expect(problems, "flow status", panel.get_status_text(), "" if status_key == &"" else
			UiText.text(status_key))
	_expect(problems, "flow combo", panel.get_combo_text(), "" if flow.combo_count == 0 else
			UiText.format(&"HUD_FLOW_COMBO", {"count": flow.combo_count}))
	_expect(problems, "flow tier", panel.get_tier_text(), "" if flow.combo_count == 0 else
			UiText.format(&"HUD_FLOW_TIER", {"tier": tier}))
	_expect(problems, "gold accent", panel.is_gold_accent(), model.is_full()
			or status == FlowViewModel.Status.OVERDRIVE)
	var record: Dictionary = {
		"state": planned["state"], "catalogue": planned["catalogue"], "pass": pass_index,
		"tick": state.tick, "race_tick": state.tick - state.start_tick, "slot": slot,
		"seed": _setups[pass_index].race_seed, "racers": state.racers.size(),
		"reduced": reduced, "filled": _filled_at >= 0, "empty": empty,
		"flow_value": panel.get_value_text(), "segments": panel.get_lit_count(),
		"status": panel.get_status_text(), "combo": panel.get_combo_text(),
		"tier": panel.get_tier_text(), "gold": panel.is_gold_accent(), "meter": flow.meter,
		"combo_count": flow.combo_count, "boost": BoostState.Kind.keys()[flow.boost.kind],
		"charge": flow.powerstep.charge, "skid": flow.powerstep.skid_ticks_left,
		"rank": hud.get_rank_panel().get_rank_text(),
		"time": hud.get_race_panel().get_time_text(),
		"speed": hud.get_speed_panel().get_speed_text(), "countdown": "",
		"course": _shell.get_context().course.course_id, "file": "",
	}
	_measure_feedback(record)
	problems.append_array(_feedback_problems(planned, record, reduced))
	record["text_problems"] = problems
	_measure_layout(record, size)
	return record


## The callouts, the effects of the racer, the speed lines, the flash, the camera and the
## offscreen indicators as they stand now.
func _measure_feedback(record: Dictionary) -> void:
	var hud: RaceHud = _screen.get_hud()
	var callouts: PackedStringArray = PackedStringArray()
	for row: HudCalloutRow in hud.get_callouts().get_shown_rows():
		callouts.append((row.get_label_text() + " " + row.get_amount_text()).strip_edges())
	record["callouts"] = callouts
	var effects: RacerEffects = _screen.get_effects()
	var effects_model: RacerEffectsModel = effects.get_model()
	var sparks: int = 0
	for node_name: String in RacerEffects.SPARK_NAMES:
		sparks += effects.get_drawn_count(node_name)
	var pips_lit: int = 0
	for node_name: String in RacerEffects.PIP_NAMES:
		pips_lit += effects.get_drawn_count(node_name)
	record["sparks"] = sparks
	record["spark_tier"] = effects_model.get_spark_tier()
	record["pips_lit"] = pips_lit
	record["pips_unlit"] = effects.get_drawn_count("PipsUnlit")
	record["trail"] = effects.get_drawn_count("Trail")
	record["trail_source"] = RacerEffectsModel.TrailSource.keys()[effects_model.get_trail_source()]
	record["accent"] = effects.get_drawn_count("Accent")
	var overlay: HudBoostOverlay = hud.get_boost_overlay()
	@warning_ignore("integer_division")
	record["lines"] = overlay.line_segments().size() / 2
	record["flash"] = overlay.get_flash().visible
	var camera: FollowCamera = _screen.get_camera()
	record["fov"] = camera.fov
	record["fov_offset"] = camera.get_model().get_fov_offset()
	record["shake"] = camera.get_model().get_shake_offset()
	var markers: PackedStringArray = PackedStringArray()
	for marker: HudOffscreenMarker in hud.get_markers().get_shown_markers():
		markers.append(marker.get_name_label().text)
	record["markers"] = markers


## The checks of the effects: caps, reduced effects, and what the rule of the shot shows.
func _feedback_problems(planned: Dictionary, record: Dictionary,
		reduced: bool) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var effects_config: RacerEffectsConfig = _screen.get_effects().get_model().get_config()
	var hud_config: HudConfig = _screen.get_hud().get_config()
	var spark_cap: int = effects_config.reduced_spark_cap if reduced else effects_config.spark_cap
	if int(record["sparks"]) > spark_cap:
		found.append("sparks: %d above the cap %d" % [record["sparks"], spark_cap])
	if int(record["trail"]) > effects_config.trail_cap:
		found.append("trail: %d above the cap %d" % [record["trail"], effects_config.trail_cap])
	if int(record["accent"]) > effects_config.accent_cap:
		found.append("accent: %d above the cap %d" % [record["accent"], effects_config.accent_cap])
	if int(record["lines"]) > hud_config.speed_line_count:
		found.append("speed lines: %d above the cap %d" % [record["lines"],
				hud_config.speed_line_count])
	if reduced:
		_expect(found, "reduced: trail", record["trail"], 0)
		_expect(found, "reduced: accent", record["accent"], 0)
		_expect(found, "reduced: speed lines", record["lines"], 0)
		_expect(found, "reduced: flash", record["flash"], false)
		_expect(found, "reduced: shake", record["shake"], Vector2.ZERO)
	match planned["rule"]:
		RULE_CHARGE:
			var charge: int = int(planned["value"])
			_expect(found, "spark tier", record["spark_tier"], charge)
			_expect(found, "lit pips", record["pips_lit"], charge)
			_expect(found, "unlit pips", record["pips_unlit"],
					RacerEffectsConfig.PIP_COUNT - charge)
			if charge == RacerEffectsConfig.TIER_COUNT:
				_expect(found, "GOLD STEP callout", record["callouts"].has(
						HudCalloutModel.text_of(HudCalloutModel.Kind.GOLD_STEP) + " "
						+ HudCalloutModel.amount_text_of(0)) or _gold_step_shown(), true)
		RULE_BOOST, RULE_OVERDRIVE:
			var overdrive: bool = planned["rule"] == RULE_OVERDRIVE
			_expect(found, "trail source", record["trail_source"], "OVERDRIVE" if overdrive
					else "BOOST")
			if not (float(record["fov_offset"]) > 0.0):
				found.append("the field of view did not widen: %.4f" % record["fov_offset"])
			if not reduced:
				_expect(found, "speed lines", record["lines"], hud_config.speed_line_count)
				if int(record["trail"]) <= 0:
					found.append("no trail is drawn")
				if overdrive and int(record["accent"]) <= 0:
					found.append("no accent of the athlete is drawn")
	return found


func _gold_step_shown() -> bool:
	for row: HudCalloutRow in _screen.get_hud().get_callouts().get_shown_rows():
		if row.get_kind() == HudCalloutModel.Kind.GOLD_STEP:
			return true
	return false


## The layout rule of the HUD fixture, and the callouts and the indicators: no callout over a
## panel or in the centre corridor, no indicator in the centre corridor, no speed line there.
func _measure_layout(record: Dictionary, size: Vector2i) -> void:
	super._measure_layout(record, size)
	var problems: PackedStringArray = (record["problems"] as PackedStringArray).duplicate()
	var canvas: Vector2 = _canvas_size()
	var centre: Rect2 = Rect2(CENTRE.position * canvas, CENTRE.size * canvas)
	var hud: RaceHud = _screen.get_hud()
	var panels: Dictionary[String, Rect2] = record["rects"]
	var callout_rects: Array[Rect2] = []
	for row: HudCalloutRow in hud.get_callouts().get_shown_rows():
		var rect: Rect2 = row.get_global_rect()
		callout_rects.append(rect)
		if rect.intersects(centre):
			problems.append("callout %s in the centre corridor: %s" % [row.get_label_text(),
					str(rect)])
		for key: String in panels:
			if key != "countdown" and rect.intersects(panels[key]):
				problems.append("callout %s over the %s panel" % [row.get_label_text(), key])
	var marker_rects: Array[Rect2] = []
	for marker: HudOffscreenMarker in hud.get_markers().get_shown_markers():
		var rect: Rect2 = marker.get_global_rect().merge(marker.get_name_label().get_global_rect())
		marker_rects.append(rect)
		if rect.intersects(centre):
			problems.append("indicator %s in the centre corridor: %s" % [
					marker.get_name_label().text, str(rect)])
	var overlay: HudBoostOverlay = hud.get_boost_overlay()
	for point: Vector2 in overlay.line_segments():
		if centre.has_point(overlay.get_global_transform() * point):
			problems.append("a speed line reaches into the centre corridor at %s" % str(point))
			break
	record["callout_rects"] = callout_rects
	record["marker_rects"] = marker_rects
	record["problems"] = problems
	record["check"] = problems.is_empty()


func _shot_line(record: Dictionary) -> String:
	var rects: PackedStringArray = PackedStringArray()
	var by_name: Dictionary[String, Rect2] = record["rects"]
	for key: String in by_name:
		rects.append("%s:%s" % [key, _rect_text(by_name[key])])
	var callout_rects: PackedStringArray = PackedStringArray()
	for rect: Rect2 in record.get("callout_rects", []):
		callout_rects.append(_rect_text(rect))
	var canvas: Vector2 = record["canvas"]
	return ("FLOW_CAPTURE_SHOT state=%s catalogue=%s race=%s course=%s scripts=%s seed=%d tick=%d"
			+ " race_seconds=%.3f racers=%d local_slot=%d reduced=%s filled=%s empty=%s"
			+ " flow_value=\"%s\" segments=%d status=\"%s\" combo=\"%s\" tier=\"%s\" gold=%s"
			+ " meter=%d combo_count=%d boost=%s charge=%d skid=%d callouts=\"%s\" sparks=%d"
			+ " spark_tier=%d pips_lit=%d pips_unlit=%d trail=%d trail_source=%s accent=%d"
			+ " lines=%d flash=%s fov=%.3f fov_offset=%.3f shake=%s markers=\"%s\" rank=\"%s\""
			+ " time=%s speed=%s canvas=%dx%d rects=%s callout_rects=%s smallest_font=%d"
			+ " smallest_text_px=%.1f check=%s problems=\"%s\" file=%s") % [
			record["state"], record["catalogue"], FLOW_PASSES[record["pass"]]["name"],
			record["course"], _scripts_text(record["pass"]), record["seed"], record["tick"],
			float(record["race_tick"]) * _tick_seconds, record["racers"], record["slot"],
			record["reduced"], record["filled"], record["empty"], record["flow_value"],
			record["segments"], record["status"], record["combo"], record["tier"], record["gold"],
			record["meter"], record["combo_count"], record["boost"], record["charge"],
			record["skid"], ", ".join(record["callouts"]), record["sparks"], record["spark_tier"],
			record["pips_lit"], record["pips_unlit"], record["trail"], record["trail_source"],
			record["accent"], record["lines"], record["flash"], record["fov"],
			record["fov_offset"], str(record["shake"]), ", ".join(record["markers"]),
			record["rank"], record["time"], record["speed"], roundi(canvas.x), roundi(canvas.y),
			";".join(rects), ";".join(callout_rects), record["smallest_font_size"],
			record["smallest_text_px"], "ok" if record["check"] else "failed",
			"; ".join(record["problems"]), record["file"]]


static func _rect_text(rect: Rect2) -> String:
	return "%d,%d,%d,%d" % [roundi(rect.position.x), roundi(rect.position.y),
			roundi(rect.size.x), roundi(rect.size.y)]


func _scripts_text(pass_index: int) -> String:
	var names: PackedStringArray = [str(FLOW_PASSES[pass_index]["shown"]).get_file()
			.trim_suffix(".tres")]
	for rival: String in FLOW_PASSES[pass_index]["rivals"]:
		names.append(rival)
	return "+".join(names)


## The text at the top of every picture: the label of temporary assets, the shot, and what is
## special about its race.
func _label_text(record: Dictionary, size: Vector2i) -> String:
	var entry: Dictionary = FLOW_PASSES[record["pass"]]
	var notes: PackedStringArray = PackedStringArray()
	if entry.get("course", "") == CHAIN:
		notes.append("chain course of the Powerstep tests")
	if record["filled"]:
		notes.append("FLOW filled through the test entry point at race second %d"
				% roundi(FILL_SECONDS))
	notes.append("reduced effects %s" % ("ON" if record["reduced"] else "off"))
	return "%s\n%s %s %s | %s | %dx%d | seed %d | tick %d | %s + %d rivals\n%s" % [
			FLOW_LABEL_TEXT, FLOW_TASK_ID, record["catalogue"], record["state"], _commit, size.x,
			size.y, record["seed"], record["tick"], str(entry["shown"]).get_file().trim_suffix(
			".tres"), (entry["rivals"] as Array).size(), " | ".join(notes)]


## Saves the picture of a shot and keeps a copy of each shot that a sheet compares.
func _keep(image: Image, record: Dictionary, size: Vector2i, ultrawide: bool) -> String:
	if image == null:
		return "not-saved(%s)" % _grab_problem
	var file: String = "%s_%s_%s_%dx%d.png" % [record["catalogue"], FLOW_SUBJECT,
			record["state"], size.x, size.y]
	if ultrawide:
		file = "%s%s_%s-%s_%dx%d.png" % [ULTRAWIDE_PREFIX, record["catalogue"], FLOW_SUBJECT,
				record["state"], size.x, size.y]
	var path: String = _out_dir.path_join(file)
	var problem: String = _save_png(image, path)
	if problem != "":
		return "not-saved(%s)" % problem
	_saved += 1
	for comparison: Dictionary in FLOW_COMPARISONS:
		if comparison["state"] == record["state"]:
			var panel: Image = image.duplicate() as Image
			panel.convert(Image.FORMAT_RGB8)
			panel.resize(PANEL_SIZE.x, PANEL_SIZE.y, Image.INTERPOLATE_LANCZOS)
			_compared_images[record["state"]] = panel
			_compared_records[record["state"]] = record
			break
	return path


## One comparison sheet: the reference (the picture of a live-race page, or the whole page 7)
## beside the shot, both 960x540, and under them the known differences with their phases.
func _save_comparison(reference: Dictionary, size: Vector2i) -> Dictionary:
	var outcome: Dictionary = {"file": "", "part": "-"}
	var state: String = reference["state"]
	if not _compared_images.has(state):
		outcome["file"] = "not-saved(no picture of %s)" % state
		return outcome
	var record: Dictionary = _compared_records[state]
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
			outcome["file"] = "not-saved(no 16:9 picture found on %s: %s)" % [reference["file"],
					str(part)]
			return outcome
		source = source.get_region(part)
	outcome["part"] = "%d,%d,%dx%d" % [part.position.x, part.position.y, part.size.x,
			part.size.y]
	var catalogue: String = record["catalogue"]
	var differences: PackedStringArray = differences_of(catalogue)
	var footer_px: int = CMP_FOOTER_TOP_PX + (differences.size() + 1) * CMP_FOOTER_LINE_PX
	var layout_size: Vector2i = Vector2i(2 * PANEL_SIZE.x, CMP_HEADER_PX + CMP_LABEL_PX
			+ PANEL_SIZE.y + footer_px)
	var layout: Control = _make_layout(layout_size)
	layout.add_child(_make_text(("FLOW HUD COMPARISON (%s, task %s): binding, states, layout,"
			+ " hierarchy, readability, the clear centre and the effect caps.\nThe in-engine panel"
			+ " shows %s.") % [catalogue.to_upper(), FLOW_TASK_ID, FLOW_LABEL_TEXT], 22,
			Vector2(12.0, 4.0), TEXT_COLOR))
	var top: float = float(CMP_HEADER_PX)
	var reference_label: String = "REFERENCE (concept art, not in-engine): %s" % reference["file"]
	if reference.has("inside"):
		reference_label += "\n%s: x %d to %d, y %d to %d of the page" % [reference["part"],
				part.position.x, part.end.x - 1, part.position.y, part.end.y - 1]
	else:
		reference_label += "\n%s, %dx%d" % [reference["part"], part.size.x, part.size.y]
	var shown: String = record["flow_value"] if record["flow_value"] != "" else "empty"
	var engine_label: String = ("IN-ENGINE: %s %s %s %dx%d seed %d\n%s at tick %d: FLOW %s %s,"
			+ " %s, %s, %s KM/H") % [FLOW_TASK_ID, catalogue, _commit, size.x, size.y,
			record["seed"], state, record["tick"], shown, record["status"], record["rank"],
			record["time"], record["speed"]]
	layout.add_child(_make_text(reference_label, 20, Vector2(10.0, top + 2.0), PLAIN_TEXT_COLOR))
	layout.add_child(_make_text(engine_label, 20, Vector2(float(PANEL_SIZE.x) + 10.0, top + 2.0),
			PLAIN_TEXT_COLOR))
	var row: float = top + float(CMP_LABEL_PX)
	layout.add_child(_make_picture(_fit_panel(source), Vector2(0.0, row)))
	layout.add_child(_make_picture(_compared_images[state], Vector2(float(PANEL_SIZE.x), row)))
	var lines: PackedStringArray = ["Known differences, each with the phase that owns it:"]
	for difference: String in differences:
		lines.append("- " + difference)
	layout.add_child(_make_text("\n".join(lines), 19, Vector2(12.0, row + float(PANEL_SIZE.y)
			+ float(CMP_FOOTER_TOP_PX)), PLAIN_TEXT_COLOR))
	var image: Image = await _render_layout(layout, layout_size)
	var path: String = _cmp_dir.path_join("cmp_%s_%s_%dx%d.png" % [catalogue, reference["slug"],
			size.x, size.y])
	var problem: String = _save_png(image, path)
	if problem != "":
		outcome["file"] = "not-saved(%s)" % problem
		return outcome
	_saved += 1
	outcome["file"] = path
	return outcome


func _finish(exit_code: int, report_line: String) -> void:
	var line: String = report_line.replace(HUD_FAILED, FLOW_FAILED)
	_finished = true
	_say(line)
	var log_problem: String = _write_log()
	if log_problem != "":
		exit_code = 1
		line = "%s %s" % [FLOW_FAILED, log_problem]
		_say(line)
	run_finished.emit(exit_code, line)
	if not embedded:
		get_tree().quit(exit_code)
