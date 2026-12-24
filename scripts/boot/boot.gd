extends Control
## Engineering boot placeholder: the main scene since Phase 00 (docs/TECHNICAL_PLAN.md TD-021),
## and since Phase 01 the entry that hands over (TD-036; docs/plans/PHASE_01.md section 4.4).
## It shows what the engine reports and proves that the project starts. It is NOT production UI and
## NOT the splash screen of the specification; it contains no gameplay.
##
## User arguments (after `--` on the engine command line; docs/TESTING_GUIDE.md):
##   (none)                     hand over to the application shell, which starts the greybox race
##   --run=<target>             hand over to a registered target (`RUN_TARGETS`: `race`, the
##                              application shell; `benchmark`, the benchmark scene; `latency`,
##                              the latency instrument). Every other argument goes to the target
##                              untouched and is judged by it
##   --smoke-frames=<n>         stay the placeholder: run n process frames, print one line that
##                              starts with BOOT_OK and quit with exit code 0
##   --capture=<res path>.png   with --smoke-frames: save the viewport to this file before quitting
##                              (skipped in a headless run, which draws nothing)
## A wrong argument, an unknown target, or a capture that cannot be saved, prints one line that
## starts with BOOT_FAILED and quits with exit code 1.
##
## A target is a scene whose root has the members `user_args` and `embedded` and the signal
## `run_finished(exit_code, report_line)`. It becomes a child of this node, which hides its own
## texts: the main scene stays this one, in the editor and in an exported build alike, and no
## scene is changed through the scene tree (TD-008).

## Emitted once when a smoke run is over or the arguments were wrong, and when a target that
## this scene handed over to has finished.
signal run_finished(exit_code: int, report_line: String)

const ARG_SMOKE_FRAMES: String = "smoke-frames"
const ARG_CAPTURE: String = "capture"
const ARG_RUN: String = "run"
const TARGET_RACE: String = "race"
const TARGET_BENCHMARK: String = "benchmark"
const TARGET_LATENCY: String = "latency"
## The registered targets of `--run=<target>`, each with its scene. Without any argument the
## scene hands over to `DEFAULT_TARGET`.
const RUN_TARGETS: Dictionary[String, String] = {
	TARGET_BENCHMARK: "res://scenes/benchmark/benchmark.tscn",
	TARGET_LATENCY: "res://scenes/benchmark/latency_probe.tscn",
	TARGET_RACE: "res://scenes/app/game_manager.tscn",
}
const DEFAULT_TARGET: String = TARGET_RACE
const TARGET_NODE_NAME: String = "Target"
const HEADLESS_DISPLAY: String = "headless"
const CAPTURE_NONE: String = "none"
const CAPTURE_SKIPPED_HEADLESS: String = "skipped-headless"
const CAPTURE_PATH_PREFIX: String = "res://"
const CAPTURE_PATH_SUFFIX: String = ".png"

## The arguments to use instead of the command line. Tests set it before the node enters the tree.
var user_args: UserArgs = null
## An embedded node reports through `run_finished` only: it prints nothing and never quits the
## engine. Tests set it before the node enters the tree.
var embedded: bool = false

var _smoke_frames: int = 0
var _capture_path: String = ""
## Pixel size of the image that `--capture` saved; zero until then.
var _capture_size: Vector2i = Vector2i.ZERO
var _frames_done: int = 0
var _finished: bool = false
## The scene that this one handed over to, or null.
var _target: Node = null
var _target_name: String = ""

@onready var _background: ColorRect = $Background
@onready var _center: CenterContainer = $Center
@onready var _project_name: Label = $Center/Lines/ProjectName
@onready var _engine_version: Label = $Center/Lines/EngineVersion
@onready var _renderer: Label = $Center/Lines/Renderer
@onready var _display: Label = $Center/Lines/Display


func _ready() -> void:
	_show_engine_facts()
	get_viewport().size_changed.connect(_show_display_facts)
	if user_args == null:
		user_args = UserArgs.new(OS.get_cmdline_user_args())
	if user_args.has(ARG_RUN) or user_args.tokens().is_empty():
		set_process(false)
		var problem: String = _hand_over()
		if problem != "":
			_finish(1, "BOOT_FAILED %s" % problem)
		return
	var problems: PackedStringArray = _read_arguments()
	if problems.size() > 0:
		_finish(1, "BOOT_FAILED %s" % "; ".join(problems))
		return
	set_process(_smoke_frames > 0)


func _process(_delta: float) -> void:
	advance_one_frame()


## One frame of a smoke run. `_process` calls it once per frame; tests call it directly instead of
## waiting on frames. It does nothing without `--smoke-frames` and after the run is over.
func advance_one_frame() -> void:
	if _finished or _smoke_frames <= 0:
		return
	_frames_done += 1
	if _frames_done >= _smoke_frames:
		_complete_smoke_run()


func get_frames_done() -> int:
	return _frames_done


func is_finished() -> bool:
	return _finished


## The scene that this one handed over to, or null: the placeholder is then what is shown.
func get_target() -> Node:
	return _target


## The registered name of that scene ("race", "benchmark"), or "".
func get_target_name() -> String:
	return _target_name


## True for a path that `--capture` accepts: a PNG file inside the project.
static func is_capture_path(path: String) -> bool:
	return (path.begins_with(CAPTURE_PATH_PREFIX) and path.ends_with(CAPTURE_PATH_SUFFIX)
			and path.length() > CAPTURE_PATH_PREFIX.length() + CAPTURE_PATH_SUFFIX.length()
			and not path.contains(".."))


## Hands over to the target of `--run=<target>`, or to the default target when no argument
## was given at all. The target gets every other argument as it was given. Returns why the
## hand-over is not possible, or "".
func _hand_over() -> String:
	var target_name: String = DEFAULT_TARGET
	var passed_on: PackedStringArray = PackedStringArray()
	if user_args.has(ARG_RUN):
		passed_on = user_args.without(ARG_RUN)
		if user_args.tokens().size() - passed_on.size() != 1:
			return "argument given twice: --%s" % ARG_RUN
		target_name = user_args.get_text(ARG_RUN)
	if not RUN_TARGETS.has(target_name):
		return "unknown target: %s (--%s=<target> knows: %s)" % [
				target_name, ARG_RUN, ", ".join(PackedStringArray(RUN_TARGETS.keys()))]
	var scene: PackedScene = load(RUN_TARGETS[target_name]) as PackedScene
	if scene == null or not scene.can_instantiate():
		return "the scene of the target %s does not load" % target_name
	var target: Node = scene.instantiate()
	target.name = TARGET_NODE_NAME
	target.set(&"user_args", UserArgs.new(passed_on))
	target.set(&"embedded", embedded)
	if target.has_signal(&"run_finished"):
		target.connect(&"run_finished", _on_target_finished)
	# The placeholder makes room: its texts would lie over what the target draws.
	_background.visible = false
	_center.visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target = target
	_target_name = target_name
	add_child(target)
	return ""


## A target reports and quits by itself unless it is embedded; this scene passes the news on.
func _on_target_finished(exit_code: int, report_line: String) -> void:
	_finished = true
	run_finished.emit(exit_code, report_line)


func _read_arguments() -> PackedStringArray:
	var smoke_requested: bool = user_args.has(ARG_SMOKE_FRAMES)
	var frames: int = user_args.get_int(ARG_SMOKE_FRAMES, 0)
	var problems: PackedStringArray = user_args.problems()
	for unknown: String in user_args.unknown_names([ARG_SMOKE_FRAMES, ARG_CAPTURE]):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	if smoke_requested and user_args.get_text(ARG_SMOKE_FRAMES).is_valid_int() and frames < 1:
		problems.append("--%s needs a whole number of at least 1, got %d"
				% [ARG_SMOKE_FRAMES, frames])
	if user_args.has(ARG_CAPTURE):
		var path: String = user_args.get_text(ARG_CAPTURE)
		if not smoke_requested:
			problems.append("--%s needs --%s=<n>" % [ARG_CAPTURE, ARG_SMOKE_FRAMES])
		if not is_capture_path(path):
			problems.append("--%s needs a res:// path that ends with .png, got \"%s\""
					% [ARG_CAPTURE, path])
		_capture_path = path
	if problems.is_empty():
		_smoke_frames = frames
	return problems


func _complete_smoke_run() -> void:
	# Set first: the capture below waits until the frame is drawn, and no further frame may count.
	_finished = true
	set_process(false)
	var capture_note: String = CAPTURE_NONE
	if _capture_path != "":
		if DisplayServer.get_name() == HEADLESS_DISPLAY:
			capture_note = CAPTURE_SKIPPED_HEADLESS
		else:
			var capture_problem: String = await _save_capture(_capture_path)
			if capture_problem != "":
				_finish(1, "BOOT_FAILED capture not saved: %s" % capture_problem)
				return
			capture_note = "%s capture_size=%dx%d" % [
					_capture_path, _capture_size.x, _capture_size.y]
	_finish(0, _report_line(capture_note))


## Saves what the viewport shows after the current frame has been drawn.
## Returns an empty text on success, else the reason.
func _save_capture(path: String) -> String:
	if not DisplayServer.window_can_draw():
		return "the window cannot draw (a locked desktop or a minimised window?)"
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		return "the viewport returned no image"
	var folder: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create %s (%s)" % [folder, error_string(folder_error)]
	var save_error: Error = image.save_png(path)
	if save_error != OK:
		return "cannot write %s (%s)" % [path, error_string(save_error)]
	_capture_size = image.get_size()
	return ""


## `root` is the size of the root window in pixels, `canvas` the size of the 2D canvas in canvas
## units and `canvas_scale` the factor between the two. A saved capture adds its own pixel size.
func _report_line(capture_note: String) -> String:
	var root_size: Vector2i = get_tree().root.size
	var canvas_size: Vector2 = get_viewport().get_visible_rect().size
	return ("BOOT_OK frames=%d drawn=%d display=%s driver=%s method=%s root=%dx%d"
			+ " canvas=%dx%d canvas_scale=%.4f capture=%s") % [
			_frames_done, Engine.get_frames_drawn(), DisplayServer.get_name(),
			RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_current_rendering_method(),
			root_size.x, root_size.y, roundi(canvas_size.x), roundi(canvas_size.y),
			get_viewport().get_stretch_transform().get_scale().x, capture_note]


func _finish(exit_code: int, report_line: String) -> void:
	_finished = true
	set_process(false)
	if not embedded:
		print(report_line)
	run_finished.emit(exit_code, report_line)
	if not embedded:
		get_tree().quit(exit_code)


func _show_engine_facts() -> void:
	var version: Dictionary = Engine.get_version_info()
	_project_name.text = str(ProjectSettings.get_setting("application/config/name", ""))
	_engine_version.text = "Engine: Godot %s" % str(version.get("string", "unknown"))
	_renderer.text = "Renderer: %s on %s" % [
			RenderingServer.get_current_rendering_method(),
			RenderingServer.get_current_rendering_driver_name()]
	_show_display_facts()


func _show_display_facts() -> void:
	var root_size: Vector2i = get_tree().root.size
	var canvas_size: Vector2 = get_viewport().get_visible_rect().size
	_display.text = "Display server: %s   Window: %d x %d   2D canvas: %d x %d" % [
			DisplayServer.get_name(), root_size.x, root_size.y,
			roundi(canvas_size.x), roundi(canvas_size.y)]
