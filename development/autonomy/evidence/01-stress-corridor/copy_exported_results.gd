extends SceneTree
## Evidence script of task 01-stress-corridor (pattern of
## development/autonomy/evidence/01-input-latency-tick-rate/copy_exported_results.gd). The
## exported builds write their result files with a relative `--out` into the folder of their
## executable inside the git-ignored `builds/` (TD-020, TD-042). This script copies them byte for
## byte into the evidence folder: the release build into `bench_export/`, the debug build into
## `bench_export_debug/`. It prints for each file its size, whether the copy is identical (bytes
## and SHA-256) and the facts that say which build wrote it. It reads and writes inside this
## repository only.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-stress-corridor/copy_exported_results.gd

const EV: String = "res://development/autonomy/evidence/01-stress-corridor"
const SOURCES: Dictionary = {
	"res://builds/stress_release/results": "bench_export",
	"res://builds/stress_debug/results": "bench_export_debug",
}
const FACTS: PackedStringArray = [
	"valid_render_measurement", "context.preset", "context.engine_build_type",
	"context.is_debug_build", "context.is_editor_build", "context.root_viewport_size",
	"composition.hash", "simulation.state_hash", "memory.process_probe.process_memory_source",
	"memory.process_probe.figures.os_static_memory_usage", "run.out",
]


func _initialize() -> void:
	var total: int = 0
	var failed: int = 0
	for source: String in SOURCES:
		var files: PackedStringArray = PackedStringArray()
		for file: String in DirAccess.get_files_at(source):
			if file.ends_with(".json"):
				files.append(file)
		files.sort()
		print("SOURCE %s files=%d" % [source, files.size()])
		for file: String in files:
			total += 1
			if not _copy(source, file, EV.path_join(SOURCES[source])):
				failed += 1
	print("COPY_EXPORTED_RESULTS files=%d failed=%d" % [total, failed])
	quit(0 if failed == 0 and total > 0 else 1)


## Copies one file and prints its facts. False if the copy is not byte-identical.
func _copy(source: String, file: String, target: String) -> bool:
	var source_path: String = source.path_join(file)
	var target_path: String = target.path_join(file)
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(source_path)
	DirAccess.make_dir_recursive_absolute(target)
	var out: FileAccess = FileAccess.open(target_path, FileAccess.WRITE)
	if out == null or bytes.is_empty():
		print("COPY_FAILED %s" % source_path)
		return false
	out.store_buffer(bytes)
	out.close()
	var copy: PackedByteArray = FileAccess.get_file_as_bytes(target_path)
	var same_hash: bool = FileAccess.get_sha256(source_path) == FileAccess.get_sha256(target_path)
	var facts: PackedStringArray = PackedStringArray()
	var parser: JSON = JSON.new()
	if parser.parse(copy.get_string_from_utf8()) == OK and parser.data is Dictionary:
		for path: String in FACTS:
			facts.append("%s=%s" % [path, str(_value(parser.data, path))])
	print("COPIED %s to=%s bytes=%d identical=%s sha256_equal=%s %s" % [file,
			target.trim_prefix(EV + "/"), bytes.size(), str(copy == bytes), str(same_hash),
			" ".join(facts)])
	return copy == bytes and same_hash


static func _value(data: Dictionary, path: String) -> Variant:
	var node: Variant = data
	for part: String in path.split("."):
		if not (node is Dictionary) or not (node as Dictionary).has(part):
			return "<missing>"
		node = (node as Dictionary)[part]
	return node
