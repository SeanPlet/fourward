extends SceneTree
## Evidence script of task 02-phase02-performance-fix1-1 (the pattern of
## development/autonomy/evidence/02-phase02-performance/copy_exported_results.gd; rule R16 item 4 of
## COMMANDS.md section 3). The exported builds `builds/perf_phase02_fix/perf_phase02_fix.exe`
## (release) and `builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe` (debug, the labelled
## memory source of KI-027 and KI-061) write their result files and captures with a relative
## `--out` / `--capture` into the `results/` folder of their build, inside the git-ignored
## `builds/` (TD-020, TD-042 item 3). This script copies them byte for byte into this evidence
## folder: the release runs into `bench/`, its captures into `captures/`, the debug runs into
## `bench_debug/`, the preflight runs of both into `preflight/` and the diagnostic runs of the
## release build into `diag/` (a source folder that does not exist yet is reported and skipped). For each file it prints its size, whether the copy is
## identical (bytes and SHA-256) and the facts that say which build and configuration wrote it. It
## reads and writes inside this repository.
## User arguments: `--only=<target folder>` copies one source alone; `--new` copies only the files
## that are missing in the target or differ from it (the others are counted as `unchanged`).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd [-- --only=bench] [--new]

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-1"
const RELEASE: String = "res://builds/perf_phase02_fix/results"
const DEBUG: String = "res://builds/perf_phase02_fix_debug/results"
## Session 7 (COMMANDS.md sections 11 and 12): the diagnostic build of the KI-071 change and the
## builds of the second repair campaign (R21).
const DIAG_KI071: String = "res://builds/diag_ki071/results/diag_ki071"
const RELEASE2: String = "res://builds/perf_phase02_fix2/results"
const DEBUG2: String = "res://builds/perf_phase02_fix2_debug/results"
## [source folder, file extension, target folder below EV].
const SOURCES: Array[Array] = [
	[RELEASE, ".json", "bench"],
	[RELEASE, ".png", "captures"],
	[DEBUG, ".json", "bench_debug"],
	[RELEASE + "/preflight", ".json", "preflight"],
	[DEBUG + "/preflight", ".json", "preflight"],
	# Diagnostic runs (COMMANDS.md section 5.18): kept as evidence, they enter no table.
	[RELEASE + "/diag", ".json", "diag"],
	# Diagnostic runs of the KI-071 change (COMMANDS.md section 11): no table either.
	[DIAG_KI071, ".json", "diag_ki071"],
	# The second repair campaign (R21 of COMMANDS.md section 12).
	[RELEASE2, ".json", "bench2"],
	[RELEASE2, ".png", "captures2"],
	[DEBUG2, ".json", "bench2_debug"],
	[RELEASE2 + "/preflight", ".json", "preflight2"],
	[DEBUG2 + "/preflight", ".json", "preflight2"],
]
const FACTS: PackedStringArray = [
	"valid_render_measurement", "context.engine_build_type", "context.is_debug_build",
	"context.is_editor_build", "context.rendering_method", "context.rendering_driver",
	"context.preset", "context.run_kind", "context.density", "context.flow_fx", "context.audio",
	"audio.driver", "flow.tunables", "flow_effects.config", "flow_effects.constant",
	"simulation.hits", "simulation.state_hash", "recorder_storage.within_reserve",
	"races.complete",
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
	print("COPY_EXPORTED_RESULTS files=%d copied=%d unchanged=%d failed=%d" % [total,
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
