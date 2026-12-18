extends Control
## PLAN-00 planning probe (evidence only, not game code).
##
## Verifies the command forms that the Phase 00 plan puts into acceptance criteria for a SCENE target
## (session 1 verified only `-s` script targets):
##   tools/dev/godot --headless res://development/autonomy/evidence/PLAN-00/probe_scene.tscn -- --smoke-frames=120
##   tools/dev/capture res://development/autonomy/evidence/PLAN-00/probe_scene.tscn --resolution 1920x1080 \
##       -- --smoke-frames=120 --capture=res://development/autonomy/evidence/PLAN-00/probe_scene_1080p.png
## It prints one marker line (PROBE_SCENE_OK ...) and quits with exit code 0.

var _smoke_frames: int = 0
var _capture_path: String = ""
var _frame: int = 0
var _finishing: bool = false


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--smoke-frames="):
			_smoke_frames = int(arg.trim_prefix("--smoke-frames="))
		elif arg.begins_with("--capture="):
			_capture_path = arg.trim_prefix("--capture=")


func _process(_delta: float) -> void:
	_frame += 1
	if _smoke_frames > 0 and _frame >= _smoke_frames and not _finishing:
		_finishing = true
		_finish()


func _finish() -> void:
	var headless: bool = DisplayServer.get_name() == "headless"
	var capture_state: String = "not_requested"
	if _capture_path != "":
		if headless:
			capture_state = "skipped_headless"
		else:
			await RenderingServer.frame_post_draw
			var img: Image = get_viewport().get_texture().get_image()
			if img != null and not img.is_empty():
				var err: Error = img.save_png(_capture_path)
				capture_state = "saved_%dx%d" % [img.get_width(), img.get_height()] if err == OK else "save_error_%d" % err
			else:
				capture_state = "empty_image"
	var vp_size: Vector2i = get_viewport().get_visible_rect().size
	var root_size: Vector2i = get_tree().root.size
	print("PROBE_SCENE_OK frames=%d display=%s driver=%s method=%s root=%dx%d visible_rect=%dx%d capture=%s" % [
		_frame, DisplayServer.get_name(), RenderingServer.get_current_rendering_driver_name(),
		RenderingServer.get_current_rendering_method(), root_size.x, root_size.y, vp_size.x, vp_size.y,
		capture_state])
	get_tree().quit(0)
