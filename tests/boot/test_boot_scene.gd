extends "res://tests/harness/suite.gd"
## Tests of the boot scene (scenes/boot/boot.tscn with scripts/boot/boot.gd), the engineering
## placeholder that is the main scene since Phase 00 and hands over since Phase 01
## (docs/TECHNICAL_PLAN.md TD-036). The scene is instantiated inside the test run and its smoke
## run is stepped directly with `advance_one_frame()`: no test waits on frames.
## How the scene looks is not tested here; that is judged on a rendered capture.

const BootScript := preload("res://scripts/boot/boot.gd")

const BOOT_SCENE_PATH: String = "res://scenes/boot/boot.tscn"
const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const RACE_SCREEN_PATH: String = "res://scenes/race/race_screen.tscn"
const BENCHMARK_SCENE_PATH: String = "res://scenes/benchmark/benchmark.tscn"
const MAIN_SCENE_SETTING: String = "application/run/main_scene"
const KNOWN_TARGETS: String = "(--run=<target> knows: benchmark, latency, race)"
const LATENCY_SCENE_PATH: String = "res://scenes/benchmark/latency_probe.tscn"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
## The placeholder is seen with a smoke run: without any argument the scene hands over.
const PLACEHOLDER_RUN: PackedStringArray = ["--smoke-frames=5"]
const LINES: String = "Center/Lines/"
## A placeholder holds nothing but text on a background.
const ALLOWED_NODE_CLASSES: PackedStringArray = [
	"Control", "ColorRect", "CenterContainer", "VBoxContainer", "Label",
]

var _boot: BootScript = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	_free_boot()


func test_the_main_scene_setting_points_to_an_existing_scene() -> void:
	var main_scene: String = str(ProjectSettings.get_setting(MAIN_SCENE_SETTING, ""))
	check_eq(main_scene, BOOT_SCENE_PATH, MAIN_SCENE_SETTING)
	if not check(FileAccess.file_exists(main_scene), "the file %s exists" % main_scene):
		return
	var scene: PackedScene = load(main_scene) as PackedScene
	if check_not_null(scene, "the main scene loads as a PackedScene"):
		check(scene.can_instantiate(), "the main scene can be instantiated")


func test_the_scene_instantiates_and_shows_the_placeholder_texts() -> void:
	if not _start_boot(PLACEHOLDER_RUN):
		return
	check_null(_boot.get_target(), "a smoke run hands over to nothing")
	check((_boot.get_node("Center") as Control).visible, "the texts are shown")
	check(_boot.get_script() == BootScript, "the root node runs scripts/boot/boot.gd")
	check(_boot.is_node_ready(), "the node is ready when add_child returns")
	check_eq(_label_text("PlaceholderBadge"), "ENGINEERING PLACEHOLDER")
	check_contains(_label_text("PlaceholderNote"), "Not production UI")
	check_contains(_label_text("PlaceholderNote"), "not the splash screen")
	var project_name: String = str(ProjectSettings.get_setting("application/config/name"))
	check_eq(_label_text("ProjectName"), project_name)
	check_eq(_label_text("ProjectName"), "Fourward")
	var version: Dictionary = Engine.get_version_info()
	check_eq(_label_text("EngineVersion"), "Engine: Godot %s" % str(version["string"]))
	check_eq(_label_text("Renderer"), "Renderer: %s on %s" % [
			RenderingServer.get_current_rendering_method(),
			RenderingServer.get_current_rendering_driver_name()])
	check_contains(_label_text("Display"), "Display server: %s " % DisplayServer.get_name())


func test_the_scene_is_only_text_on_a_background() -> void:
	if not _start_boot(PLACEHOLDER_RUN):
		return
	var nodes: Array[Node] = [_boot]
	var visited: int = 0
	while nodes.size() > 0:
		var node: Node = nodes.pop_back()
		visited += 1
		nodes.append_array(node.get_children())
		check(ALLOWED_NODE_CLASSES.has(node.get_class()),
				"%s is a %s, which a placeholder does not need" % [node.name, node.get_class()])
		if node != _boot:
			check_null(node.get_script(), "%s has no script" % node.name)
	check_eq(visited, 10, "nodes in the boot scene")


func test_without_arguments_the_scene_hands_over_to_the_race_screen() -> void:
	if not _start_boot([]):
		return
	check_eq(_boot.get_target_name(), "race", "target")
	var shell: GameManager = _boot.get_target() as GameManager
	if not check_not_null(shell, "the target is the application shell"):
		return
	check_eq(shell.scene_file_path, SHELL_SCENE_PATH, "scene of the shell")
	check(shell.get_parent() == _boot, "the shell is a child of the boot node")
	check(shell.embedded, "an embedded boot scene embeds its target")
	check_eq(shell.user_args.tokens(), PackedStringArray(), "arguments of the shell")
	var screen: RaceScreen = shell.get_race_screen()
	if not check_not_null(screen, "the shell shows the race screen"):
		return
	check_eq(screen.scene_file_path, RACE_SCREEN_PATH, "scene of the screen")
	check(screen.is_inside_tree(), "the race screen is in the tree")
	check(screen.get_driver().is_running(), "the greybox race is running")
	check_eq(screen.get_race_number(), 1, "races started")
	check_eq(screen.get_course().course_id, &"greybox_01", "course")
	check(not (_boot.get_node("Background") as Control).visible, "the background is hidden")
	check(not (_boot.get_node("Center") as Control).visible, "the texts are hidden")
	check(not _boot.is_processing(), "the placeholder counts no frame")
	for index: int in 50:
		_boot.advance_one_frame()
	check_eq(_boot.get_frames_done(), 0, "frames counted")
	check_eq(_finish_count, 0, "run_finished emissions")
	check(not _boot.is_finished(), "the scene is not finished")
	check_eq(str(ProjectSettings.get_setting(MAIN_SCENE_SETTING, "")), BOOT_SCENE_PATH,
			"the main scene is still the boot scene")
	check(scene_tree().current_scene != shell, "no scene was changed through the scene tree")


func test_run_race_hands_over_to_the_shell() -> void:
	if not _start_boot(["--run=race"]):
		return
	check_eq(_boot.get_target_name(), "race", "target")
	var shell: GameManager = _boot.get_target() as GameManager
	if not check_not_null(shell, "the target is the application shell"):
		return
	check_eq(shell.user_args.tokens(), PackedStringArray(), "--run itself is not passed on")
	check_not_null(shell.get_race_screen(), "the shell shows the race screen")
	check_eq(_finish_count, 0, "run_finished emissions")


func test_the_arguments_of_a_target_pass_through_untouched() -> void:
	# The shell refuses this number: its own line and its exit code come back through the boot
	# scene, which has judged nothing but --run.
	if not _start_boot(["--run=race", "--script-runs=0", "--out=res://x.jsonl"]):
		return
	var shell: GameManager = _boot.get_target() as GameManager
	if not check_not_null(shell, "the target is the application shell"):
		return
	check_eq(shell.user_args.tokens(), PackedStringArray(["--script-runs=0",
			"--out=res://x.jsonl"]), "arguments of the shell, in their order")
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 1, "exit code")
	check_eq(_report_line, "SHELL_FAILED --script-runs needs a whole number from 1 to 10, got 0",
			"report line of the shell")
	check(_boot.is_finished(), "the boot scene is finished with its target")
	check_null(shell.get_race_screen(), "a refused shell shows no screen")


func test_run_benchmark_hands_over_to_the_benchmark_scene() -> void:
	if not _start_boot(["--run=benchmark", "--warmup=0.1", "--duration=0.5", "--label=handover"]):
		return
	check_eq(_boot.get_target_name(), "benchmark", "target")
	var target: Node = _boot.get_target()
	if not check_not_null(target, "the boot scene has a target"):
		return
	check_eq(target.scene_file_path, BENCHMARK_SCENE_PATH, "scene of the target")
	check(target.get_parent() == _boot, "the benchmark is a child of the boot node")
	check_eq(_finish_count, 0, "run_finished emissions before a frame")
	# The run is stepped with times of the test, as the benchmark suites do.
	target.set_process(false)
	var now_usec: int = 5000000
	target.call(&"step_frame", now_usec)
	for frame: int in 400:
		if _finish_count > 0:
			break
		now_usec += 4000
		target.call(&"step_frame", now_usec)
	check_eq(_finish_count, 1, "run_finished emissions, passed on by the boot scene")
	check_eq(_exit_code, 0, "exit code of: %s" % _report_line)
	check(_report_line.begins_with("BENCH_RESULT "), "report line: %s" % _report_line)
	var result: Dictionary = target.call(&"get_result")
	var context: Dictionary = result.get("context", {})
	check_eq(context.get("label"), "handover", "the label reached the benchmark")
	var recorded: String = str(context.get("user_args"))
	check(not recorded.contains("run=benchmark"),
			"--run is not among the arguments of the benchmark: %s" % recorded)


func test_an_argument_that_the_benchmark_refuses_comes_back_as_its_error() -> void:
	if not _start_boot(["--run=benchmark", "--bogus"]):
		return
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 1, "exit code")
	check_eq(_report_line, "BENCH_ERROR unknown argument: --bogus", "report line")


func test_run_latency_starts_the_race_at_the_rate_of_its_argument() -> void:
	var data_rate: int = (load(SIMULATION_CONFIG_PATH) as SimulationConfig).ticks_per_second
	var other_rate: int = 120 if data_rate != 120 else 60
	var max_fps_before: int = Engine.max_fps
	if not _start_boot(["--run=latency", "--tick-rate=%d" % other_rate, "--fps-cap=90"]):
		return
	check_eq(_boot.get_target_name(), "latency", "target")
	var target: Node = _boot.get_target()
	if not check_not_null(target, "the boot scene has a target"):
		return
	check_eq(target.scene_file_path, LATENCY_SCENE_PATH, "scene of the target")
	check_eq(_finish_count, 0, "run_finished emissions: %s" % _report_line)
	check_eq(Engine.max_fps, 90, "the frame cap of the argument")
	var shell: GameManager = target.call(&"get_shell") as GameManager
	if not check_not_null(shell, "the instrument runs the application shell"):
		return
	check_eq(shell.get_context().simulation_config.ticks_per_second, other_rate,
			"tick rate of the race")
	check_eq((load(SIMULATION_CONFIG_PATH) as SimulationConfig).ticks_per_second, data_rate,
			"the data file keeps its rate")
	check_null(shell.get_context().debug_tools, "no debug module in the instrument")
	check(shell.get_race_screen().get_driver().is_running(), "the greybox race is running")
	_free_boot()
	check_eq(Engine.max_fps, max_fps_before, "an embedded instrument puts the frame cap back")


func test_an_argument_that_the_latency_instrument_refuses_comes_back_as_its_error() -> void:
	if not _start_boot(["--run=latency", "--bogus"]):
		return
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 1, "exit code")
	check_eq(_report_line, "LATENCY_ERROR unknown argument: --bogus", "report line")


func test_an_unknown_target_finishes_at_once_with_exit_code_1() -> void:
	_check_refused(["--run=bogus"], "unknown target: bogus %s" % KNOWN_TARGETS)
	check_null(_boot.get_target(), "no target after a refused hand-over")
	check((_boot.get_node("Center") as Control).visible, "the placeholder stays")
	_check_refused(["--run=bogus", "--smoke-frames=3"], "unknown target: bogus %s" % KNOWN_TARGETS)
	_check_refused(["--run"], "unknown target:  %s" % KNOWN_TARGETS)
	_check_refused(["--run=Race"], "unknown target: Race %s" % KNOWN_TARGETS)
	_check_refused(["--run=race", "--run=benchmark"], "argument given twice: --run")


func test_a_smoke_run_finishes_after_the_requested_frames_with_exit_code_0() -> void:
	if not _start_boot(["--smoke-frames=3"]):
		return
	check(_boot.is_processing(), "frames are counted")
	_boot.advance_one_frame()
	_boot.advance_one_frame()
	check_eq(_finish_count, 0, "run_finished emissions after two of three frames")
	_boot.advance_one_frame()
	check_eq(_finish_count, 1, "run_finished emissions after three frames")
	check_eq(_exit_code, 0, "exit code")
	check(_boot.is_finished(), "the scene is finished")
	check(not _boot.is_processing(), "no further frame is counted")
	_boot.advance_one_frame()
	check_eq(_finish_count, 1, "run_finished emissions after a further frame")
	check_eq(_boot.get_frames_done(), 3, "frames counted")


func test_the_result_line_reports_what_the_engine_reports() -> void:
	if not _start_boot(["--smoke-frames=1"]):
		return
	_boot.advance_one_frame()
	var root_size: Vector2i = scene_tree().root.size
	var driver: String = RenderingServer.get_current_rendering_driver_name()
	check(_report_line.begins_with("BOOT_OK frames=1 drawn="), "start of: %s" % _report_line)
	check_contains(_report_line, " display=%s " % DisplayServer.get_name())
	check_contains(_report_line, " driver=%s " % driver)
	check_contains(_report_line, " method=%s " % RenderingServer.get_current_rendering_method())
	check_contains(_report_line, " root=%dx%d " % [root_size.x, root_size.y])
	var canvas_size: Vector2 = scene_tree().root.get_visible_rect().size
	check_contains(_report_line, " canvas=%dx%d " % [roundi(canvas_size.x), roundi(canvas_size.y)])
	check_contains(_report_line, " canvas_scale=%.4f "
			% scene_tree().root.get_stretch_transform().get_scale().x)
	# A size is reported only for an image that was really saved.
	check(not _report_line.contains("capture_size="), "no capture size without a capture")
	check(_report_line.ends_with(" capture=none"), "end of the line: %s" % _report_line)
	check(not _report_line.contains("\n"), "the result is one line")


func test_a_capture_is_skipped_in_a_headless_run() -> void:
	if DisplayServer.get_name() != BootScript.HEADLESS_DISPLAY:
		skip("needs a headless run: a rendered run would write the capture file")
		return
	var capture_path: String = "res://tests/boot/capture_that_is_never_written.png"
	if not _start_boot(["--smoke-frames=2", "--capture=" + capture_path]):
		return
	_boot.advance_one_frame()
	_boot.advance_one_frame()
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code")
	check(_report_line.ends_with(" capture=skipped-headless"), "end of the line: %s" % _report_line)
	check(not FileAccess.file_exists(capture_path), "no capture file was written")


func test_wrong_arguments_finish_at_once_with_exit_code_1() -> void:
	_check_refused(["--bogus"], "unknown argument: --bogus")
	_check_refused(["--smoke-frame=120"], "unknown argument: --smoke-frame")
	_check_refused(["--smoke-frames=abc"], "--smoke-frames needs a whole number, got \"abc\"")
	_check_refused(["--smoke-frames"], "--smoke-frames needs a whole number, got \"\"")
	var too_small: String = "--smoke-frames needs a whole number of at least 1, got "
	_check_refused(["--smoke-frames=0"], too_small + "0")
	_check_refused(["--smoke-frames=-5"], too_small + "-5")
	_check_refused(["--smoke-frames=2", "--smoke-frames=3"], "argument given twice: --smoke-frames")
	_check_refused(["--smoke-frames=2", "stray"], "unexpected argument: stray")
	_check_refused(["--capture=res://shot.png"], "--capture needs --smoke-frames=<n>")
	_check_refused(["--smoke-frames=2", "--capture=shot.png"],
			"--capture needs a res:// path that ends with .png, got \"shot.png\"")
	_check_refused(["--smoke-frames=2", "--capture=user://shot.png"],
			"--capture needs a res:// path that ends with .png, got \"user://shot.png\"")


func test_several_wrong_arguments_are_reported_in_one_line() -> void:
	if not _start_boot(["--bogus", "--smoke-frames=abc"]):
		return
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_report_line, "BOOT_FAILED --smoke-frames needs a whole number, got \"abc\""
			+ "; unknown argument: --bogus")


func test_capture_paths_are_png_files_inside_the_project() -> void:
	check(BootScript.is_capture_path("res://shot.png"), "a file in the project root")
	check(BootScript.is_capture_path("res://evidence/boot/boot_1080p.png"), "a file in a folder")
	check(not BootScript.is_capture_path("res://.png"), "no file name")
	check(not BootScript.is_capture_path("res://shot.jpg"), "not a PNG file")
	check(not BootScript.is_capture_path("user://shot.png"), "outside the project (user data)")
	check(not BootScript.is_capture_path("shot.png"), "a relative path")
	check(not BootScript.is_capture_path("C:/shot.png"), "an absolute path")
	check(not BootScript.is_capture_path("res://a/../../shot.png"), "a path that climbs out")
	check(not BootScript.is_capture_path(""), "the empty text")


## Instantiates the boot scene as an embedded node with the given arguments and adds it to the
## root window. Returns false, after a failed check, if the scene cannot be instantiated.
func _start_boot(arguments: PackedStringArray) -> bool:
	_free_boot()
	_finish_count = 0
	_exit_code = -1
	_report_line = ""
	var scene: PackedScene = load(BOOT_SCENE_PATH) as PackedScene
	if not check_not_null(scene, "%s loads as a PackedScene" % BOOT_SCENE_PATH):
		return false
	var node: Node = scene.instantiate()
	_boot = node as BootScript
	if _boot == null:
		node.free()
		fail("the root node of %s does not run scripts/boot/boot.gd" % BOOT_SCENE_PATH)
		return false
	_boot.user_args = UserArgs.new(arguments)
	_boot.embedded = true
	_boot.run_finished.connect(_on_run_finished)
	scene_tree().root.add_child(_boot)
	return true


func _free_boot() -> void:
	if _boot != null:
		_boot.free()
		_boot = null


func _check_refused(arguments: PackedStringArray, expected_reason: String) -> void:
	var note: String = "arguments %s" % str(arguments)
	if not _start_boot(arguments):
		return
	check_eq(_finish_count, 1, "%s: run_finished emissions" % note)
	check_eq(_exit_code, 1, "%s: exit code" % note)
	check_eq(_report_line, "BOOT_FAILED %s" % expected_reason, note)
	check(_boot.is_finished(), "%s: the scene is finished" % note)
	check(not _boot.is_processing(), "%s: no frame is counted" % note)
	_boot.advance_one_frame()
	check_eq(_finish_count, 1, "%s: run_finished emissions after a frame" % note)


func _label_text(label_name: String) -> String:
	var label: Label = _boot.get_node_or_null(LINES + label_name) as Label
	if not check_not_null(label, "the label %s%s exists" % [LINES, label_name]):
		return ""
	return label.text


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
