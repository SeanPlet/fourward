extends SceneTree
## Evidence script of task 00-executable-baseline: lets the engine write the current project
## settings with its own writer (ProjectSettings.save_custom) into this folder and compares the
## result with the hand-edited res://project.godot, line by line. Equal files mean that every
## added key stands where the engine itself puts it (docs/TECHNICAL_PLAN.md A-018).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/settings_order_check.gd

const PROJECT_FILE: String = "res://project.godot"
const ENGINE_WRITTEN: String = "res://development/autonomy/evidence/00-executable-baseline/settings_order_check.godot"


func _initialize() -> void:
	var save_error: Error = ProjectSettings.save_custom(ENGINE_WRITTEN)
	print("SETTINGS_ORDER save_custom=%s" % error_string(save_error))
	var current: String = FileAccess.get_file_as_string(PROJECT_FILE)
	var written: String = FileAccess.get_file_as_string(ENGINE_WRITTEN)
	print("SETTINGS_ORDER project_godot bytes=%d sha256=%s"
			% [current.to_utf8_buffer().size(), FileAccess.get_sha256(PROJECT_FILE)])
	print("SETTINGS_ORDER engine_written bytes=%d sha256=%s"
			% [written.to_utf8_buffer().size(), FileAccess.get_sha256(ENGINE_WRITTEN)])
	var current_lines: PackedStringArray = current.split("\n")
	var written_lines: PackedStringArray = written.split("\n")
	var differences: int = 0
	for index: int in maxi(current_lines.size(), written_lines.size()):
		var ours: String = current_lines[index] if index < current_lines.size() else "<no line>"
		var theirs: String = written_lines[index] if index < written_lines.size() else "<no line>"
		if ours != theirs:
			differences += 1
			print("SETTINGS_ORDER line %d differs: project.godot=<%s> engine=<%s>" % [index + 1, ours, theirs])
	print("SETTINGS_ORDER lines project_godot=%d engine_written=%d differing=%d identical=%s"
			% [current_lines.size(), written_lines.size(), differences, current == written])
	quit(0 if save_error == OK and current == written else 1)
