extends "res://tests/harness/suite.gd"
## Tests of the boot scene (scenes/boot/boot.tscn with scripts/boot/boot.gd), the engineering
## placeholder that is the main scene of Phase 00. The scene is instantiated inside the test run
## and its smoke run is stepped directly with `advance_one_frame()`: no test waits on frames.
## How the scene looks is not tested here; that is judged on a rendered capture.

const BootScript := preload("res://scripts/boot/boot.gd")

const BOOT_SCENE_PATH: String = "res://scenes/boot/boot.tscn"
const MAIN_SCENE_SETTING: String = "application/run/main_scene"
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
	if not _start_boot([]):
		return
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
	if not _start_boot([]):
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


func test_without_arguments_the_scene_stays_open() -> void:
	if not _start_boot([]):
		return
	check(not _boot.is_processing(), "no frame is counted")
	for index: int in 500:
		_boot.advance_one_frame()
	check_eq(_finish_count, 0, "run_finished emissions")
	check(not _boot.is_finished(), "the scene is not finished")
	check_eq(_boot.get_frames_done(), 0, "frames counted")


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
