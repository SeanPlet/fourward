extends SceneTree
## Evidence script of task 00-performance-baseline. The exported build writes its result files to
## `builds/results/`, which is git-ignored (TD-020). This script copies them byte for byte into
## `bench_exported/` of the evidence folder and prints the facts of each file that say which build
## wrote it. It reads and writes inside this repository only.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd

## The exported build resolves the relative `--out=builds/results/<file>` against the folder of its
## executable (`builds/`), so the files are in `builds/builds/results/`.
const SOURCE: String = "res://builds/builds/results"
const TARGET: String = "res://development/autonomy/evidence/00-performance-baseline/bench_exported"
const FACTS: PackedStringArray = [
	"context.engine_version", "context.engine_build_type", "context.is_debug_build",
	"context.is_editor_build", "context.rendering_method", "context.rendering_driver",
	"context.vsync_mode", "context.max_fps", "run.out",
]


func _initialize() -> void:
	var files: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(SOURCE):
		if file.ends_with(".json"):
			files.append(file)
	files.sort()
	var failed: int = 0
	if DirAccess.make_dir_recursive_absolute(TARGET) != OK:
		failed += 1
	for file: String in files:
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [SOURCE, file])
		var out: FileAccess = FileAccess.open("%s/%s" % [TARGET, file], FileAccess.WRITE)
		if out == null or bytes.is_empty():
			failed += 1
			print("COPY_FAILED %s" % file)
			continue
		out.store_buffer(bytes)
		out.close()
		var copy: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [TARGET, file])
		var result: Dictionary = BenchResult.load_file("%s/%s" % [TARGET, file])
		var facts: PackedStringArray = PackedStringArray()
		for path: String in FACTS:
			facts.append("%s=%s" % [path.get_slice(".", 1), BenchResult.text(result, path)])
		if copy != bytes:
			failed += 1
		print("COPIED %s bytes=%d identical=%s %s" % [
				file, bytes.size(), str(copy == bytes), " ".join(facts)])
	print("COPY_EXPORTED_RESULTS files=%d failed=%d" % [files.size(), failed])
	quit(0 if failed == 0 and not files.is_empty() else 1)
