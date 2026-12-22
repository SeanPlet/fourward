extends SceneTree
## Evidence script of task 00-executable-baseline: SHA-256 and size of the original project files
## in the working tree, for the expected values of tests/project/test_original_files.gd.
## Run only after `git diff d8ccdcf -- <these files>` has printed nothing.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/original_files_probe.gd

const FILES: PackedStringArray = [
	"res://icon.svg",
	"res://icon.svg.import",
	"res://new_script.gd",
	"res://new_script.gd.uid",
	"res://.editorconfig",
	"res://project.godot",
]


func _initialize() -> void:
	for path: String in FILES:
		var exists: bool = FileAccess.file_exists(path)
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path) if exists else PackedByteArray()
		var carriage_returns: int = bytes.count(13)
		print("ORIGINAL_FILE path=%s exists=%s bytes=%d carriage_returns=%d sha256=%s" % [
				path, exists, bytes.size(), carriage_returns,
				FileAccess.get_sha256(path) if exists else "<none>"])
	print("ORIGINAL_FILES_PROBE_DONE")
	quit(0)
