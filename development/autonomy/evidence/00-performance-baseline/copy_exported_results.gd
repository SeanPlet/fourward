extends SceneTree
## Evidence script of task 00-performance-baseline. The exported build writes its result files
## and captures into the git-ignored `builds/` folder (TD-020). This script copies them byte for
## byte into the evidence folder and prints the facts of each result file that say which build
## wrote it. It reads and writes inside this repository only.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd

## The exported build resolves a relative `--out` against the folder of its executable
## (`builds/`). The seven runs of session 2 were started with `--out=builds/results/<file>` and
## are in `builds/builds/results/`; every later run was started with `--out=results/<file>` and
## is in `builds/results/`.
const SOURCES: PackedStringArray = ["res://builds/builds/results", "res://builds/results"]
const EV: String = "res://development/autonomy/evidence/00-performance-baseline"
## The runs with one project setting switched off (COMMANDS.md section 14) get a folder of
## their own: a result file does not record a project setting, so an index over one folder
## would aggregate them with the runs that had the setting on.
const SETTING_OFF_PREFIX: String = "exported_setting_off_"
const FACTS: PackedStringArray = [
	"context.engine_version", "context.engine_build_type", "context.is_debug_build",
	"context.is_editor_build", "context.rendering_method", "context.rendering_driver",
	"context.vsync_mode", "context.max_fps", "run.out",
]


func _initialize() -> void:
	var failed: int = 0
	var copied: int = 0
	for source: String in SOURCES:
		var files: PackedStringArray = PackedStringArray()
		for file: String in DirAccess.get_files_at(source):
			if file.ends_with(".json") or file.ends_with(".png"):
				files.append(file)
		files.sort()
		print("SOURCE %s files=%d" % [source, files.size()])
		for file: String in files:
			copied += 1
			if not _copy(source, file):
				failed += 1
	print("COPY_EXPORTED_RESULTS files=%d failed=%d" % [copied, failed])
	quit(0 if failed == 0 and copied > 0 else 1)


## The evidence folder of a file: captures, the runs with the setting off, every other run.
func _target(file: String) -> String:
	if file.ends_with(".png"):
		return EV + "/captures"
	if file.begins_with(SETTING_OFF_PREFIX):
		return EV + "/bench_exported_setting_off"
	return EV + "/bench_exported"


## Copies one file and prints its facts. False if the copy is not byte-identical.
func _copy(source: String, file: String) -> bool:
	var target: String = _target(file)
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [source, file])
	DirAccess.make_dir_recursive_absolute(target)
	var out: FileAccess = FileAccess.open("%s/%s" % [target, file], FileAccess.WRITE)
	if out == null or bytes.is_empty():
		print("COPY_FAILED %s" % file)
		return false
	out.store_buffer(bytes)
	out.close()
	var copy: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [target, file])
	var facts: PackedStringArray = PackedStringArray()
	if file.ends_with(".json"):
		var result: Dictionary = BenchResult.load_file("%s/%s" % [target, file])
		for path: String in FACTS:
			facts.append("%s=%s" % [path.get_slice(".", 1), BenchResult.text(result, path)])
	print("COPIED %s to=%s bytes=%d identical=%s %s" % [
			file, target.trim_prefix(EV + "/"), bytes.size(), str(copy == bytes), " ".join(facts)])
	return copy == bytes
