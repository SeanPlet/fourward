extends SceneTree
## Evidence script of task 02-phase02-performance-fix1-2 (the pattern of
## development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd, which stays
## as it is). The exported builds write their result files with a relative `--out` into the
## `results/` folder of their build, inside the git-ignored `builds/`. This script copies them byte
## for byte into this evidence folder and prints, for each file, its size, whether the copy is
## identical (bytes and SHA-256) and the facts that say which build and configuration wrote it.
## A source folder that does not exist yet is reported and skipped.
## User arguments: `--only=<target folder>` copies one source alone; `--new` copies only the files
## that are missing in the target or differ from it (the others are counted as `unchanged`).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/copy_results.gd [-- --only=diag_gpu02] [--new]

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
## [source folder, file extension, target folder below EV].
const SOURCES: Array[Array] = [
	# The diagnostic build of this task (COMMANDS.md sections 1 to 3): no table reads them.
	["res://builds/diag_gpu02/results/diag_gpu02", ".json", "diag_gpu02"],
	["res://builds/diag_gpu02b/results/diag_gpu02b", ".json", "diag_gpu02b"],
	["res://builds/diag_gpu02b/results/diag_gpu02b", ".png", "diag_gpu02b_captures"],
	# The third repair campaign (rule R22 of COMMANDS.md), if it is run.
	["res://builds/perf_phase02_fix3/results", ".json", "bench3"],
	["res://builds/perf_phase02_fix3/results", ".png", "captures3"],
	["res://builds/perf_phase02_fix3_debug/results", ".json", "bench3_debug"],
	["res://builds/perf_phase02_fix3/results/preflight", ".json", "preflight3"],
	["res://builds/perf_phase02_fix3_debug/results/preflight", ".json", "preflight3"],
]
const FACTS: PackedStringArray = [
	"run.started_utc", "valid_render_measurement", "context.engine_build_type",
	"context.is_debug_build", "context.is_editor_build", "context.preset", "context.run_kind",
	"context.density", "context.render_scale", "context.flow_fx", "context.audio",
	"context.phase02_off", "flow_effects.config", "simulation.hits", "simulation.state_hash",
]


func _initialize() -> void:
	var total: int = 0
	var failed: int = 0
	var unchanged: int = 0
	var only: String = ""
	var only_new: bool = false
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			only = argument.trim_prefix("--only=")
		elif argument == "--new":
			only_new = true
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
		var target: String = EV.path_join(str(source[2]))
		for file: String in files:
			total += 1
			if only_new and _same(folder.path_join(file), target.path_join(file)):
				unchanged += 1
				continue
			if not _copy(folder, file, target):
				failed += 1
	print("COPY_RESULTS files=%d copied=%d unchanged=%d failed=%d" % [total,
			total - unchanged - failed, unchanged, failed])
	quit(0 if failed == 0 and total > 0 else 1)


## True when the target exists and has the SHA-256 of the source.
static func _same(source_path: String, target_path: String) -> bool:
	return FileAccess.file_exists(target_path) and (
			FileAccess.get_sha256(source_path) == FileAccess.get_sha256(target_path))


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
			facts.append("effects_at_cap=%s" % _effects_at_cap(parser.data))
	print("COPIED %s bytes=%d identical=%s sha256_equal=%s %s" % [file, bytes.size(),
			str(copy == bytes), str(same_hash), " ".join(facts)])
	return copy == bytes and same_hash


## Rule R17: how many of the FLOW effects of a result reached what the racers can show at once,
## in the run and inside its measured interval ("9/9"), or "-" without FLOW effects.
static func _effects_at_cap(data: Dictionary) -> String:
	var effects: Variant = _value(data, "flow_effects.effects")
	if not (effects is Dictionary):
		return "-"
	var reached: int = 0
	for name_of: String in (effects as Dictionary):
		var effect: Dictionary = (effects as Dictionary)[name_of]
		if (int(effect.get("drawn_max_all_racers", -1)) == int(effect.get("drawable_all_racers", -2))
				and int(effect.get("measured_frames_at_cap_all_racers", 0)) > 0):
			reached += 1
	return "%d/%d" % [reached, (effects as Dictionary).size()]


static func _value(data: Dictionary, path: String) -> Variant:
	var node: Variant = data
	for part: String in path.split("."):
		if not (node is Dictionary) or not (node as Dictionary).has(part):
			return "<missing>"
		node = (node as Dictionary)[part]
	return node
