extends SceneTree
## Evidence script of task 01-input-latency-tick-rate (pattern of
## development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd). The exported
## build writes its result files with a relative `--out` into the folder of its executable inside
## the git-ignored `builds/` (TD-020, TD-027 item 3). This script copies them byte for byte into
## the evidence folder: the latency and cost results (`export_*.json`) into `latency/`, the
## results of the hand-over checks (`handover_*.json`) into `handover/`. It prints for each file
## its size, whether the copy is identical (bytes and SHA-256) and the facts that say which build
## wrote it. It reads and writes inside this repository only.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/copy_exported_results.gd

const SOURCE: String = "res://builds/fourward_latency/results"
const EV: String = "res://development/autonomy/evidence/01-input-latency-tick-rate"
const FACTS: PackedStringArray = [
	"schema", "condition.build", "condition.mode", "condition.tick_rate", "condition.fps_cap",
	"condition.viewport", "condition.vsync", "valid_measurement", "context.engine_build_type",
	"context.is_debug_build", "context.is_editor_build", "run.out",
]


func _initialize() -> void:
	var files: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(SOURCE):
		if file.ends_with(".json") or file.ends_with(".jsonl"):
			files.append(file)
	files.sort()
	print("SOURCE %s files=%d" % [SOURCE, files.size()])
	var failed: int = 0
	for file: String in files:
		if not _copy(file):
			failed += 1
	print("COPY_EXPORTED_RESULTS files=%d failed=%d" % [files.size(), failed])
	quit(0 if failed == 0 and not files.is_empty() else 1)


func _target(file: String) -> String:
	return EV + ("/handover" if file.begins_with("handover_") else "/latency")


## Copies one file and prints its facts. False if the copy is not byte-identical.
func _copy(file: String) -> bool:
	var source_path: String = "%s/%s" % [SOURCE, file]
	var target: String = _target(file)
	var target_path: String = "%s/%s" % [target, file]
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(source_path)
	DirAccess.make_dir_recursive_absolute(target)
	var out: FileAccess = FileAccess.open(target_path, FileAccess.WRITE)
	if out == null or bytes.is_empty():
		print("COPY_FAILED %s" % file)
		return false
	out.store_buffer(bytes)
	out.close()
	var copy: PackedByteArray = FileAccess.get_file_as_bytes(target_path)
	var same_hash: bool = FileAccess.get_sha256(source_path) == FileAccess.get_sha256(target_path)
	var facts: PackedStringArray = PackedStringArray()
	var parser: JSON = JSON.new()
	if file.ends_with(".jsonl"):
		facts.append("lines=%d" % copy.get_string_from_utf8().strip_edges().split("\n").size())
	elif parser.parse(copy.get_string_from_utf8()) == OK and parser.data is Dictionary:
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
