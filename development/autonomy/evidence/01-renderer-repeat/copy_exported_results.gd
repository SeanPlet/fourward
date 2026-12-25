extends SceneTree
## Evidence script of task 01-renderer-repeat (pattern of
## development/autonomy/evidence/01-stress-corridor/copy_exported_results.gd). The exported release
## build `builds/renderer_repeat/renderer_repeat.exe` writes its result files and captures with a
## relative `--out` / `--capture` into `builds/renderer_repeat/results/`, inside the git-ignored
## `builds/` (TD-020, TD-042 item 3). This script copies them byte for byte into the evidence
## folder: the 48 runs of the protocol into `bench/`, the four captures into `captures/`, the
## preflight runs into `preflight/` and the runs of supplementary condition D into
## `supplementary/` (a source folder that does not exist yet is reported and skipped). For each
## file it prints its size, whether the copy is identical (bytes and SHA-256) and the facts that say
## which build and configuration wrote it. It reads and writes inside this repository only.
## The optional user argument `--only=<target folder>` copies one of the four sources alone.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-renderer-repeat/copy_exported_results.gd [-- --only=supplementary]

const EV: String = "res://development/autonomy/evidence/01-renderer-repeat"
const RESULTS: String = "res://builds/renderer_repeat/results"
## [source folder, file extension, target folder below EV].
const SOURCES: Array[Array] = [
	[RESULTS, ".json", "bench"],
	[RESULTS, ".png", "captures"],
	[RESULTS + "/preflight", ".json", "preflight"],
	[RESULTS + "/supplementary", ".json", "supplementary"],
]
const FACTS: PackedStringArray = [
	"valid_render_measurement", "context.engine_build_type", "context.is_debug_build",
	"context.is_editor_build", "context.rendering_method", "context.rendering_driver",
	"context.preset", "context.run_kind",
]


func _initialize() -> void:
	var total: int = 0
	var failed: int = 0
	var only: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			only = argument.trim_prefix("--only=")
	for source: Array in SOURCES:
		if not only.is_empty() and str(source[2]) != only:
			continue
		var folder: String = str(source[0])
		if not DirAccess.dir_exists_absolute(folder):
			print("SOURCE %s missing (skipped)" % folder)
			continue
		var files: PackedStringArray = PackedStringArray()
		for file: String in DirAccess.get_files_at(folder):
			if file.ends_with(str(source[1])):
				files.append(file)
		files.sort()
		print("SOURCE %s *%s files=%d -> %s" % [folder, source[1], files.size(), source[2]])
		for file: String in files:
			total += 1
			if not _copy(folder, file, EV.path_join(str(source[2]))):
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
	if file.ends_with(".json"):
		var parser: JSON = JSON.new()
		if parser.parse(copy.get_string_from_utf8()) == OK and parser.data is Dictionary:
			for path: String in FACTS:
				facts.append("%s=%s" % [path.trim_prefix("context."), str(_value(parser.data, path))])
	print("COPIED %s bytes=%d identical=%s sha256_equal=%s %s" % [file, bytes.size(),
			str(copy == bytes), str(same_hash), " ".join(facts)])
	return copy == bytes and same_hash


static func _value(data: Dictionary, path: String) -> Variant:
	var node: Variant = data
	for part: String in path.split("."):
		if not (node is Dictionary) or not (node as Dictionary).has(part):
			return "<missing>"
		node = (node as Dictionary)[part]
	return node
