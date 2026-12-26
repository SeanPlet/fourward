extends "res://tests/harness/suite.gd"
## Tests of the application shell (scenes/app/game_manager.tscn with
## scripts/app/game_manager.gd; docs/TECHNICAL_PLAN.md TD-008, TD-014 and TD-036): the typed
## context, the one screen, the arguments, and the debug module, which the shell loads by path
## and only where its debug-build check says so. The check is injected: `OS.is_debug_build()`
## is true in every test run, so the release answer cannot be seen without it.
##
## This file names no class of scripts/debug (layer rule R9): the module is a plain `Node`.

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const RACE_SCREEN_PATH: String = "res://scenes/race/race_screen.tscn"
const DEBUG_SCENE_FOLDER: String = "res://scenes/debug/"
const DEBUG_SCRIPT_FOLDER: String = "res://scripts/debug/"
const TOGETHER: String = "--script-runs=<n> and --out=<file>.jsonl are given together or not at all"
const CHAIN_COURSE_PATH: String = "res://scenes/capture/flow_capture_chain_course.tres"

var _shell: GameManager = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	_free_shell()


func test_the_shell_builds_the_typed_context_and_shows_the_race_screen() -> void:
	if not _start_shell([], false):
		return
	var context: AppContext = _shell.get_context()
	if not check_not_null(context, "the shell has a context"):
		return
	check(context.user_args == _shell.user_args, "the arguments of the shell")
	check(context.simulation_config == load(GameManager.SIMULATION_CONFIG_PATH),
			"the tick settings are the data file")
	check(context.movement_config == load(GameManager.MOVEMENT_CONFIG_PATH),
			"the movement tunables are the data file")
	check(context.course == load(GameManager.COURSE_PATH), "the course is the data file")
	check_eq(context.course.course_id, &"greybox_01", "course")
	check_not_null(context.input_settings, "input settings")
	check_not_null(context.input_contexts, "input contexts")
	var transitions: SceneTransitionManager = context.transitions
	if not check_not_null(transitions, "the context holds the screen swapper"):
		return
	check(transitions.get_parent() == _shell, "the screen swapper is a child of the shell")
	var screen: RaceScreen = _shell.get_race_screen()
	if not check_not_null(screen, "the shell shows the race screen"):
		return
	check(transitions.get_screen() == screen, "the screen that is shown")
	check(screen.get_parent() == transitions, "the screen is a child of the screen swapper")
	check_eq(screen.scene_file_path, RACE_SCREEN_PATH, "scene of the screen")
	check(screen.context == context, "the screen got the context of the shell")
	check(screen.offer_restart, "the playable race offers a restart")
	check_eq(screen.get_race_number(), 1, "races started")
	check(screen.get_driver().is_running(), "the race is running")
	check(context.input_contexts.is_race(), "the race context is active")
	check_null(_shell.get_scripted_runs(), "no scripted runs in the playable race")
	check(not _shell.is_finished(), "the shell is not finished")
	check_eq(_shell.get_exit_code(), -1, "exit code before the end")
	check_eq(_finish_count, 0, "run_finished emissions")
	check(scene_tree().current_scene != _shell, "no scene was changed through the scene tree")


func test_the_debug_module_is_loaded_only_where_the_check_says_debug_build() -> void:
	# The answer of a release build: no module, and nothing of the debug folders in the tree.
	if not _start_shell([], false):
		return
	check_null(_shell.get_context().debug_tools, "no debug module without a debug build")
	check_eq(_debug_nodes(_shell), PackedStringArray(), "nodes of the debug folders (release)")
	var nodes_without: int = _count_nodes(_shell)
	# The answer of a debug build: the module, loaded from the one path that the shell holds.
	if not _start_shell([], true):
		return
	var tools: Node = _shell.get_context().debug_tools
	if not check_not_null(tools, "the debug module is loaded in a debug build"):
		return
	check_eq(tools.scene_file_path, GameManager.DEBUG_TOOLS_PATH, "scene of the debug module")
	check(GameManager.DEBUG_TOOLS_PATH.begins_with(DEBUG_SCENE_FOLDER), "the path is a debug scene")
	check(tools.get_parent() == _shell, "the module is a child of the shell")
	check(_debug_nodes(_shell).size() >= 1, "nodes of the debug folders (debug build)")
	check(_count_nodes(_shell) > nodes_without, "the module adds nodes")
	for method: StringName in [&"attach", &"set_collision_display_visible",
			&"is_collision_display_visible", &"get_collision_display"]:
		check(tools.has_method(method), "the module has the method %s" % method)
	check_eq(tools.call(&"is_collision_display_visible"), false,
			"the collision display starts hidden")
	check_not_null(_shell.get_race_screen(), "the race screen is shown beside the module")


func test_the_default_check_is_the_debug_build_question_of_the_engine() -> void:
	var shell: GameManager = GameManager.new()
	check(shell.debug_build_check.is_valid(), "the default check can be called")
	check(shell.debug_build_check.get_object() == OS, "the default check asks OS")
	check_eq(shell.debug_build_check.get_method(), &"is_debug_build", "method of the check")
	check_eq(shell.debug_build_check.call(), OS.is_debug_build(), "answer of the check")
	shell.free()


func test_an_invalid_check_loads_no_debug_module() -> void:
	if not _start_shell([], true, false):
		return
	_shell.debug_build_check = Callable()
	scene_tree().root.add_child(_shell)
	check_null(_shell.get_context().debug_tools, "no module without a check")
	check_not_null(_shell.get_race_screen(), "the race screen is shown all the same")


func test_wrong_arguments_end_the_shell_with_exit_code_1() -> void:
	_check_refused(["--bogus"], "unknown argument: --bogus")
	_check_refused(["stray"], "unexpected argument: stray")
	_check_refused(["--script-runs=3"], TOGETHER)
	_check_refused(["--out=res://x.jsonl"], TOGETHER)
	_check_refused(["--script-runs=0", "--out=res://x.jsonl"],
			"--script-runs needs a whole number from 1 to 10, got 0")
	_check_refused(["--script-runs=11", "--out=res://x.jsonl"],
			"--script-runs needs a whole number from 1 to 10, got 11")
	_check_refused(["--script-runs=abc", "--out=res://x.jsonl"],
			"--script-runs needs a whole number, got \"abc\"")
	_check_refused(["--script-runs=2", "--out=x.txt"],
			"--out needs a path that ends with .jsonl, got \"x.txt\"")
	_check_refused(["--script-runs=2", "--out=.jsonl"],
			"--out needs a path that ends with .jsonl, got \".jsonl\"")
	_check_refused(["--script-runs=2", "--out=res://a/../x.jsonl"],
			"--out needs a path that ends with .jsonl, got \"res://a/../x.jsonl\"")
	_check_refused(["--script-runs=1", "--script-runs=2", "--out=res://x.jsonl"],
			"argument given twice: --script-runs")


func test_a_refused_shell_writes_no_file() -> void:
	var path: String = "res://tests/app/never_written.jsonl"
	_check_refused(["--script-runs=0", "--out=" + path],
			"--script-runs needs a whole number from 1 to 10, got 0")
	check(not FileAccess.file_exists(path), "no log file was written")


## The seam of the FLOW capture fixture (`GameManager.course_override`; task 02-flow-hud-feedback):
## a shell given a course builds its context with it and races and draws that course; without it
## the shell takes the data file (the first test).
func test_a_course_override_is_the_course_of_the_context_and_of_the_race() -> void:
	var course: RaceCourse = load(CHAIN_COURSE_PATH) as RaceCourse
	if not check_not_null(course, "%s loads as a RaceCourse" % CHAIN_COURSE_PATH):
		return
	if not _start_shell([], false, false):
		return
	_shell.course_override = course
	scene_tree().root.add_child(_shell)
	var context: AppContext = _shell.get_context()
	if not check_not_null(context, "the shell has a context"):
		return
	check(context.course == course, "the course of the context is the override")
	check_eq(context.course.course_id, &"flow_capture_chain", "course")
	var screen: RaceScreen = _shell.get_race_screen()
	if not check_not_null(screen, "the shell shows the race screen"):
		return
	check(screen.get_course() == course, "the race screen races the override")
	check(screen.get_driver().is_running(), "the race is running")


## Instantiates the shell as an embedded node whose debug-build check gives the stated answer.
## With `add` false the caller adds it to the tree itself.
func _start_shell(arguments: PackedStringArray, is_debug_build: bool, add: bool = true) -> bool:
	_free_shell()
	_finish_count = 0
	_exit_code = -1
	_report_line = ""
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	if not check_not_null(scene, "%s loads as a PackedScene" % SHELL_SCENE_PATH):
		return false
	var node: Node = scene.instantiate()
	_shell = node as GameManager
	if _shell == null:
		node.free()
		fail("the root node of %s is not the application shell" % SHELL_SCENE_PATH)
		return false
	_shell.user_args = UserArgs.new(arguments)
	_shell.embedded = true
	_shell.debug_build_check = func() -> bool: return is_debug_build
	_shell.run_finished.connect(_on_run_finished)
	if add:
		scene_tree().root.add_child(_shell)
	return true


func _free_shell() -> void:
	if _shell != null:
		_shell.free()
		_shell = null


func _check_refused(arguments: PackedStringArray, expected_reason: String) -> void:
	var note: String = "arguments %s" % str(arguments)
	if not _start_shell(arguments, false):
		return
	check_eq(_finish_count, 1, "%s: run_finished emissions" % note)
	check_eq(_exit_code, 1, "%s: exit code" % note)
	check_eq(_report_line, "SHELL_FAILED %s" % expected_reason, note)
	check(_shell.is_finished(), "%s: the shell is finished" % note)
	check_eq(_shell.get_exit_code(), 1, "%s: exit code of the shell" % note)
	check_null(_shell.get_context(), "%s: a refused shell builds no context" % note)
	check_null(_shell.get_race_screen(), "%s: a refused shell shows no screen" % note)
	check_eq(_shell.get_child_count(), 0, "%s: children of a refused shell" % note)


## The nodes below `top` whose scene or script lies in a debug folder, as text.
func _debug_nodes(top: Node) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var nodes: Array[Node] = [top]
	while nodes.size() > 0:
		var node: Node = nodes.pop_back()
		nodes.append_array(node.get_children())
		var script: Script = node.get_script() as Script
		var script_path: String = script.resource_path if script != null else ""
		if (node.scene_file_path.begins_with(DEBUG_SCENE_FOLDER)
				or script_path.begins_with(DEBUG_SCRIPT_FOLDER)):
			found.append("%s (%s)" % [node.name, node.get_class()])
	return found


func _count_nodes(top: Node) -> int:
	var count: int = 0
	var nodes: Array[Node] = [top]
	while nodes.size() > 0:
		var node: Node = nodes.pop_back()
		count += 1
		nodes.append_array(node.get_children())
	return count


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
