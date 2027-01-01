class_name GameManager
extends Node
## The application shell (scenes/app/game_manager.tscn; docs/ARCHITECTURE.md section 2.2;
## docs/TECHNICAL_PLAN.md TD-008 and TD-036), as far as one race needs it: it builds the typed
## context, owns the `SceneTransitionManager`, loads the debug module in a debug build and
## shows the race screen. It holds no race state and decides no gameplay result. No autoload
## exists (R10): the boot scene starts the shell, and a screen gets the context from it.
##
## User arguments (after `--`; the boot scene passes them on, docs/TESTING_GUIDE.md):
##   (none)                    the playable greybox race
##   --course=<name>           the course of the race: `greybox` (the default, the hand-authored
##                             greybox course) or `phase03` (the Phase 03 course of Metro Madness,
##                             assembled from its segments, drawn as temporary greybox; task
##                             03-route-visuals-camera)
##   --script-runs=<n>         the scripted mode of the race screen: that many recorded clean
##                             scripts of the course, one race after another in one process;
##                             1 to 10 on the greybox course, 1 to 2 on the Phase 03 course
##                             (`ScriptedRaceRuns.run_limit`)
##   --out=<file>.jsonl        with --script-runs: the log, one JSON line per race
## The shell prints one line that starts with SHELL_READY. A wrong argument, or data that does
## not load, prints one line that starts with SHELL_FAILED and quits with exit code 1. The
## scripted runs end with one line that starts with RACE_RUNS_SUMMARY and quit with exit code
## 0 only if every race was a clean finish and the node count did not grow.

## Emitted once: when the arguments were refused, or when the scripted runs are over.
signal run_finished(exit_code: int, report_line: String)

const RACE_SCREEN_PATH: String = "res://scenes/race/race_screen.tscn"
## The one path into the tools layer that presentation code holds (layer rule R9, TD-014): the
## debug module is loaded by this path, and only where `debug_build_check` says so.
const DEBUG_TOOLS_PATH: String = "res://scenes/debug/debug_tools.tscn"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
## The FLOW tunables of every race (KI-064).
const FLOW_CONFIG_PATH: String = "res://resources/flow/flow_config.tres"
const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
## The Phase 03 course: its ordered segments and the templates they name (TD-060), joined by
## `TrackAssembler.assemble` when the shell starts.
const PHASE03_LAYOUT_PATH: String = "res://resources/maps/phase03_course.tres"
const SEGMENT_REGISTRY_PATH: String = "res://resources/maps/segments/registry.tres"
## The names of `--course`, the first of them the default.
const COURSE_GREYBOX: String = "greybox"
const COURSE_PHASE03: String = ScriptedRaceRuns.PHASE03_COURSE_NAME
const COURSE_NAMES: PackedStringArray = [COURSE_GREYBOX, COURSE_PHASE03]
const ARG_COURSE: String = "course"
const ARG_SCRIPT_RUNS: String = "script-runs"
const ARG_OUT: String = "out"
const OUT_SUFFIX: String = ".jsonl"
const DEBUG_ATTACH_METHOD: StringName = &"attach"
const MODE_LOCAL: String = "local"
const MODE_SCRIPTED: String = "scripted"

## The arguments to use instead of the command line. Set before the node enters the tree.
var user_args: UserArgs = null
## An embedded shell reports through `run_finished` only: it prints nothing and never quits
## the engine. Tests and capture fixtures set it before the node enters the tree.
var embedded: bool = false
## Says whether this is a debug build. A test puts its own answer here before the node enters
## the tree; the latency instrument puts `false` here so that both builds run the same nodes.
var debug_build_check: Callable = Callable(OS, &"is_debug_build")
## Tick settings to use instead of the data file, or null. Set before the node enters the tree
## by the latency instrument (scripts/benchmark/latency_probe.gd), which runs the race at the
## tick rate of its argument on a copy and never changes the data file.
var simulation_config_override: SimulationConfig = null
## A course to use instead of the data file, or null. Set before the node enters the tree by a
## capture fixture that shows a state the greybox course cannot reach (the Gold Step of task
## 02-flow-hud-feedback: no three dodge rows of the greybox course lie within the 1.8 s gap of a
## Powerstep chain); the race screen draws and races this course.
var course_override: RaceCourse = null

var _context: AppContext = null
var _transitions: SceneTransitionManager = null
var _race_screen: RaceScreen = null
var _scripted_runs: ScriptedRaceRuns = null
var _course_name: String = COURSE_GREYBOX
var _script_runs: int = 0
var _out_path: String = ""
var _finished: bool = false
var _exit_code: int = -1


func _ready() -> void:
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	var problems: PackedStringArray = _read_arguments()
	if problems.is_empty():
		problems = _build_context()
	if not problems.is_empty():
		_finish(1, "SHELL_FAILED %s" % "; ".join(problems))
		return
	_transitions = SceneTransitionManager.new()
	_transitions.name = "Screens"
	add_child(_transitions)
	_context.transitions = _transitions
	# Before the first screen: the module then sees every screen that is shown.
	_context.debug_tools = _load_debug_tools()
	var problem: String = _show_race()
	if problem != "":
		_finish(1, "SHELL_FAILED %s" % problem)
		return
	if not embedded:
		print("SHELL_READY screen=race mode=%s debug_tools=%s tick_rate=%d course=%s" % [
				MODE_SCRIPTED if _script_runs > 0 else MODE_LOCAL,
				"loaded" if _context.debug_tools != null else "none",
				_context.simulation_config.ticks_per_second, _context.course.course_id])


## The typed context that every screen gets; null if the arguments were refused.
func get_context() -> AppContext:
	return _context


## The race screen, or null before it is shown.
func get_race_screen() -> RaceScreen:
	return _race_screen


## The scripted runs, or null in the playable race.
func get_scripted_runs() -> ScriptedRaceRuns:
	return _scripted_runs


## True once `run_finished` was emitted.
func is_finished() -> bool:
	return _finished


## The exit code that `run_finished` carried; -1 before it.
func get_exit_code() -> int:
	return _exit_code


func _read_arguments() -> PackedStringArray:
	var runs_requested: bool = user_args.has(ARG_SCRIPT_RUNS)
	var runs: int = user_args.get_int(ARG_SCRIPT_RUNS, 0)
	var course_name: String = user_args.get_text(ARG_COURSE, COURSE_GREYBOX)
	var problems: PackedStringArray = user_args.problems()
	for unknown: String in user_args.unknown_names([ARG_COURSE, ARG_SCRIPT_RUNS, ARG_OUT]):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	if not COURSE_NAMES.has(course_name):
		problems.append("--%s needs one of %s, got \"%s\"" % [ARG_COURSE,
				", ".join(COURSE_NAMES), course_name])
		course_name = COURSE_GREYBOX
	var limit: int = ScriptedRaceRuns.run_limit(course_name)
	if (runs_requested and user_args.get_text(ARG_SCRIPT_RUNS).is_valid_int()
			and (runs < 1 or runs > limit)):
		problems.append("--%s needs a whole number from 1 to %d, got %d"
				% [ARG_SCRIPT_RUNS, limit, runs])
	var out_path: String = user_args.get_text(ARG_OUT)
	if runs_requested != user_args.has(ARG_OUT):
		problems.append("--%s=<n> and --%s=<file>%s are given together or not at all"
				% [ARG_SCRIPT_RUNS, ARG_OUT, OUT_SUFFIX])
	elif runs_requested and (not out_path.ends_with(OUT_SUFFIX)
			or out_path.length() <= OUT_SUFFIX.length() or out_path.contains("..")):
		problems.append("--%s needs a path that ends with %s, got \"%s\""
				% [ARG_OUT, OUT_SUFFIX, out_path])
	if problems.is_empty():
		_course_name = course_name
		_script_runs = runs
		_out_path = out_path
	return problems


## Loads the data of the race and builds the context. Returns what did not load.
func _build_context() -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var context: AppContext = AppContext.new()
	context.user_args = user_args
	context.simulation_config = (simulation_config_override if simulation_config_override != null
			else load(SIMULATION_CONFIG_PATH) as SimulationConfig)
	context.movement_config = load(MOVEMENT_CONFIG_PATH) as MovementConfig
	context.course_name = _course_name
	if course_override != null:
		context.course = course_override
	elif _course_name == COURSE_PHASE03:
		problems.append_array(_assemble_phase03(context))
	else:
		context.course = load(COURSE_PATH) as RaceCourse
		if context.course == null:
			problems.append("%s does not load" % COURSE_PATH)
	context.camera_config = load(FollowCamera.CONFIG_PATH) as FollowCameraConfig
	context.flow_config = load(FLOW_CONFIG_PATH) as FlowConfig
	context.input_settings = InputSettings.new()
	context.input_contexts = InputContextState.new()
	if context.simulation_config == null:
		problems.append("%s does not load" % SIMULATION_CONFIG_PATH)
	if context.movement_config == null:
		problems.append("%s does not load" % MOVEMENT_CONFIG_PATH)
	if context.camera_config == null:
		problems.append("%s does not load" % FollowCamera.CONFIG_PATH)
	else:
		for problem: String in context.camera_config.problems():
			problems.append("%s: %s" % [FollowCamera.CONFIG_PATH, problem])
	if context.flow_config == null:
		problems.append("%s does not load" % FLOW_CONFIG_PATH)
	else:
		for problem: String in context.flow_config.problems():
			problems.append("%s: %s" % [FLOW_CONFIG_PATH, problem])
	if problems.is_empty():
		_context = context
	return problems


## The Phase 03 course into `context`: its layout joined with the templates of the registry, and
## the previews of its forks for the race screen. Returns why no race can run on it.
func _assemble_phase03(context: AppContext) -> PackedStringArray:
	var layout: SegmentCourseLayout = load(PHASE03_LAYOUT_PATH) as SegmentCourseLayout
	var registry: SegmentRegistry = load(SEGMENT_REGISTRY_PATH) as SegmentRegistry
	var problems: PackedStringArray = PackedStringArray()
	if layout == null:
		problems.append("%s does not load" % PHASE03_LAYOUT_PATH)
	if registry == null:
		problems.append("%s does not load" % SEGMENT_REGISTRY_PATH)
	if not problems.is_empty():
		return problems
	var assembly: CourseAssembly = TrackAssembler.assemble(layout, registry)
	if not assembly.is_valid():
		for problem: String in assembly.problems:
			problems.append("%s: %s" % [PHASE03_LAYOUT_PATH, problem])
		if problems.is_empty():
			problems.append("%s: the segments cannot be joined" % PHASE03_LAYOUT_PATH)
		return problems
	context.course = assembly.course
	context.branch_previews = assembly.previews
	return problems


## The debug module, loaded by path in a debug build alone (TD-014); null in every other build.
func _load_debug_tools() -> Node:
	var is_debug_build: bool = debug_build_check.is_valid() and debug_build_check.call()
	if not is_debug_build or not ResourceLoader.exists(DEBUG_TOOLS_PATH):
		return null
	var scene: PackedScene = load(DEBUG_TOOLS_PATH) as PackedScene
	if scene == null or not scene.can_instantiate():
		return null
	var tools: Node = scene.instantiate()
	add_child(tools)
	if tools.has_method(DEBUG_ATTACH_METHOD):
		tools.call(DEBUG_ATTACH_METHOD, _context)
	return tools


## Shows the race screen and starts the playable race or the scripted runs. Returns why that
## was not possible, or "".
func _show_race() -> String:
	_race_screen = _transitions.show_scene(RACE_SCREEN_PATH, _prepare_race_screen) as RaceScreen
	if _race_screen == null:
		return "%s is not the race screen" % RACE_SCREEN_PATH
	if _script_runs <= 0:
		var error: Error = _race_screen.start_local_race()
		return "" if error == OK else "the race cannot be set up (%s)" % error_string(error)
	_scripted_runs = ScriptedRaceRuns.new()
	_scripted_runs.name = "ScriptedRaceRuns"
	_scripted_runs.quiet = embedded
	add_child(_scripted_runs)
	_scripted_runs.runs_finished.connect(_finish)
	return _scripted_runs.start(_race_screen, _context, _script_runs, _out_path)


func _prepare_race_screen(screen: Node) -> void:
	var race_screen: RaceScreen = screen as RaceScreen
	if race_screen == null:
		return
	race_screen.context = _context
	race_screen.offer_restart = _script_runs <= 0


func _finish(exit_code: int, report_line: String) -> void:
	if _finished:
		return
	_finished = true
	_exit_code = exit_code
	if not embedded:
		print(report_line)
	run_finished.emit(exit_code, report_line)
	if not embedded:
		get_tree().quit(exit_code)
