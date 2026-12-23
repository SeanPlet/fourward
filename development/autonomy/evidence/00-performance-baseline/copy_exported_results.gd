extends SceneTree
## Evidence script of task 00-performance-baseline. The exported build writes its result files
## into the git-ignored `builds/` folder (TD-020). This script copies them byte for byte into
## `bench_exported/` of the evidence folder and prints the facts of each file that say which build
## wrote it. It reads and writes inside this repository only.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd

## The exported build resolves a relative `--out` against the folder of its executable
## (`builds/`). The seven runs of session 2 were started with `--out=builds/results/<file>` and
## are in `builds/builds/results/`; the nine runs of session 3 were started with
## `--out=results/<file>` and are in `builds/results/`.
const SOURCES: PackedStringArray = ["res://builds/builds/results", "res://builds/results"]
const TARGET: String = "res://development/autonomy/evidence/00-performance-baseline/bench_exported"
const FACTS: PackedStringArray = [
	"context.engine_version", "context.engine_build_type", "context.is_debug_build",
	"context.is_editor_build", "context.rendering_method", "context.rendering_driver",
	"context.vsync_mode", "context.max_fps", "run.out",
]


func _initialize() -> void:
	var failed: int = 0
	var copied: int = 0
	if DirAccess.make_dir_recursive_absolute(TARGET) != OK:
		failed += 1
	for source: String in SOURCES:
		var files: PackedStringArray = PackedStringArray()
		for file: String in DirAccess.get_files_at(source):
			if file.ends_with(".json"):
				files.append(file)
		files.sort()
		print("SOURCE %s files=%d" % [source, files.size()])
		for file: String in files:
			copied += 1
			if not _copy(source, file):
				failed += 1
	print("COPY_EXPORTED_RESULTS files=%d failed=%d" % [copied, failed])
	quit(0 if failed == 0 and copied > 0 else 1)


## Copies one file and prints its facts. False if the copy is not byte-identical.
func _copy(source: String, file: String) -> bool:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [source, file])
	var out: FileAccess = FileAccess.open("%s/%s" % [TARGET, file], FileAccess.WRITE)
	if out == null or bytes.is_empty():
		print("COPY_FAILED %s" % file)
		return false
	out.store_buffer(bytes)
	out.close()
	var copy: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [TARGET, file])
	var result: Dictionary = BenchResult.load_file("%s/%s" % [TARGET, file])
	var facts: PackedStringArray = PackedStringArray()
	for path: String in FACTS:
		facts.append("%s=%s" % [path.get_slice(".", 1), BenchResult.text(result, path)])
	print("COPIED %s bytes=%d identical=%s %s" % [
			file, bytes.size(), str(copy == bytes), " ".join(facts)])
	return copy == bytes
