extends SceneTree
## Reviewer probe of REV-00-executable-baseline. It only reads and prints; it writes no file.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-executable-baseline/review_probe.gd
## 1. Byte size, carriage returns and SHA-256 of the six original project files.
## 2. Pixel size of the builder's captures and of the reviewer's capture, and whether the two
##    1080p captures hold the same pixels.
## 3. Whether the builder's evidence scripts compile at the project's warning levels
##    (`untyped_declaration` is an error). `load()` compiles a script and does not run it.
## 4. A control: an untyped declaration must fail to compile (its error block is intended).

const BUILDER: String = "res://development/autonomy/evidence/00-executable-baseline/"
const REVIEW: String = "res://development/autonomy/evidence/REV-00-executable-baseline/"
const TYPING_SETTING: String = "debug/gdscript/warnings/untyped_declaration"
const ORIGINAL_FILES: PackedStringArray = [
	"res://icon.svg",
	"res://icon.svg.import",
	"res://new_script.gd",
	"res://new_script.gd.uid",
	"res://.editorconfig",
	"res://project.godot",
]
const EVIDENCE_SCRIPTS: PackedStringArray = [
	"assert_probe.gd",
	"build_boot_scene.gd",
	"capture_check.gd",
	"coroutine_release_probe.gd",
	"harness_behaviour_probe.gd",
	"original_files_probe.gd",
	"settings_order_check.gd",
]


func _initialize() -> void:
	print("REVIEW_PROBE engine=%s %s=%s" % [
			str(Engine.get_version_info().get("string", "unknown")), TYPING_SETTING,
			str(ProjectSettings.get_setting(TYPING_SETTING))])
	for path: String in ORIGINAL_FILES:
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
		print("ORIGINAL path=%s bytes=%d carriage_returns=%d sha256=%s"
				% [path, bytes.size(), bytes.count(13), FileAccess.get_sha256(path)])
	var builder_1080: Image = _describe_image(BUILDER + "boot_1080p.png")
	_describe_image(BUILDER + "boot_720p.png")
	var review_1080: Image = _describe_image(REVIEW + "boot_1080p_review.png")
	if builder_1080 != null and review_1080 != null:
		print("CAPTURES_1080P same_size=%s same_pixels=%s" % [
				str(builder_1080.get_size() == review_1080.get_size()),
				str(builder_1080.get_data() == review_1080.get_data())])
	var compiled: int = 0
	for script_name: String in EVIDENCE_SCRIPTS:
		var script: GDScript = load(BUILDER + script_name) as GDScript
		var usable: bool = script != null and script.can_instantiate()
		if usable:
			compiled += 1
		print("EVIDENCE_SCRIPT name=%s loaded=%s compiles=%s"
				% [script_name, str(script != null), str(usable)])
	print("EVIDENCE_SCRIPTS compiled=%d of=%d" % [compiled, EVIDENCE_SCRIPTS.size()])
	print("CONTROL_BEGIN (the error text up to CONTROL_END is intended)")
	var control: GDScript = GDScript.new()
	control.source_code = "extends RefCounted\nvar untyped = 1\n"
	var control_error: Error = control.reload()
	print("CONTROL_END untyped_control_compiles=%s (%s)"
			% [str(control_error == OK), error_string(control_error)])
	print("REVIEW_PROBE_DONE")
	quit(0)


func _describe_image(path: String) -> Image:
	if not FileAccess.file_exists(path):
		print("IMAGE path=%s exists=false" % path)
		return null
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var image: Image = Image.new()
	var load_error: Error = image.load_png_from_buffer(bytes)
	if load_error != OK:
		print("IMAGE path=%s exists=true decode=%s" % [path, error_string(load_error)])
		return null
	print("IMAGE path=%s size=%dx%d bytes=%d sha256=%s" % [
			path, image.get_width(), image.get_height(), bytes.size(), FileAccess.get_sha256(path)])
	return image
