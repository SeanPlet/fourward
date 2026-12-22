extends SceneTree
## Evidence script of task 00-benchmark-harness: checks the result files, the captures and the
## texts of this task against its acceptance criteria and prints what it finds. It reads files
## of the repository only (paths below `res://`), renders nothing and writes nothing.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-benchmark-harness/evidence_check.gd
## Exit code 0 if every check holds, else 1. `BenchResult` is found through the class cache, so
## `tools/dev/import` has to run first.

const FOLDER: String = "res://development/autonomy/evidence/00-benchmark-harness"
const BENCH: String = FOLDER + "/bench"
const SMOKE: String = "smoke_representative.json"
const REPEATS: PackedStringArray = [
	"smoke_representative_repeat.json", "smoke_representative_repeat_2.json",
]
const TRACK_ONLY: String = "smoke_track_only.json"
const HEADLESS: String = "headless_invalid.json"
const RAW: String = "args_raw_samples.json"
const INDEX: String = "INDEX.md"
const EXPECTED_EVIDENCE: PackedStringArray = [
	"COMMANDS.md", "api_checks.md", "run_tests.log", "gpu_profile_excerpt.log",
	"bench/smoke_representative.json", "bench/smoke_representative.png",
	"bench/smoke_representative_repeat.json", "bench/smoke_track_only.json", "bench/INDEX.md",
]
const CAPTURE_SIZE: Vector2i = Vector2i(1920, 1080)
## Values that the acceptance criteria name one by one; each is printed.
const NAMED_VALUES: PackedStringArray = [
	"valid_render_measurement", "context.root_viewport_size", "context.vsync_mode",
	"context.max_fps", "frame_time_ms.mean", "frame_time_ms.median", "frame_time_ms.p95",
	"frame_time_ms.p99", "frame_time_ms.max", "frame_time_ms.one_percent_low_fps",
	"frame_time_ms.hitches_over_33_ms", "frame_time_ms.hitches_over_50_ms",
	"render_cpu_ms.mean", "render_gpu_ms.mean", "physics.time_ms.max",
	"render_counts.draw_calls.mean", "render_counts.primitives.mean", "nodes.count.max",
	"colliders.collision_shapes", "colliders.physics_bodies", "colliders.active_objects_max",
	"colliders.collision_pairs_max", "memory.static_bytes.max", "memory.video_bytes.max",
	"memory.texture_bytes.max", "memory.buffer_bytes.max",
	"pipeline_compilations.during_warmup.total", "pipeline_compilations.during_measurement.total",
	"pipeline_compilations.total_at_end.total", "network.status",
]
const RECORDS: PackedStringArray = ["startup", "composition", "context", "network"]
## Other folders whose texts are scanned for personal data (not recursive).
const SCANNED_FOLDERS: PackedStringArray = [
	"res://scripts/benchmark", "res://scripts/benchmark/tools", "res://scenes/benchmark",
	"res://resources/benchmark", "res://tests/benchmark",
]
const SCANNED_FILES: PackedStringArray = [
	"res://docs/BENCHMARKING.md", "res://development/autonomy/handovers/00-benchmark-harness.md",
]
const TEXT_EXTENSIONS: PackedStringArray = ["md", "log", "json", "gd", "tres", "tscn"]
## Address schemes that are no folder of a machine.
const SCHEMES: PackedStringArray = ["res://", "user://", "uid://", "https://", "http://"]
## Invented paths that the unit tests use to show that a result never stores a folder outside
## `res://`: a drive letter D with the folder `private` or `results`. They name no real folder.
## They are put together from two parts here, so that this script does not contain what it
## looks for.
const TEST_PATHS: PackedStringArray = [
	"D" + ":/private", "D" + ":/results", "D" + ":\\\\private", "D" + ":\\\\results",
]
## Name -> pattern of what no text of this task may contain.
const FORBIDDEN: Dictionary = {
	"a path with a drive letter": "[A-Za-z]:[\\\\/]",
	"a user or home folder": "[\\\\/](Users|home)[\\\\/]",
	"an e-mail address": "[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)*\\.[A-Za-z]{2,}",
	"an environment variable": "%[A-Z][A-Z0-9_]+%",
}
const SAMPLE_COLUMNS: int = 48
const SAMPLE_ROWS: int = 27

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	_check_expected_files()
	_check_captures()
	var smoke: Dictionary = BenchResult.load_file(BENCH.path_join(SMOKE))
	_check_smoke(smoke)
	_check_repeats(smoke)
	_check_track_only(smoke)
	_check_headless()
	_check_every_result()
	_check_raw_samples()
	_check_index()
	_check_privacy()
	print("EVIDENCE_CHECK_%s checks=%d failures=%d"
			% ["OK" if _failures == 0 else "FAILED", _checks, _failures])
	quit(0 if _failures == 0 else 1)


func _check(what: String, holds: bool, detail: String = "") -> void:
	_checks += 1
	if not holds:
		_failures += 1
	var line: String = "CHECK %s %s" % ["ok    " if holds else "FAILED", what]
	print(line if detail == "" else "%s: %s" % [line, detail])


func _check_expected_files() -> void:
	print("== The evidence files that the task lists")
	for file: String in EXPECTED_EVIDENCE:
		var path: String = FOLDER.path_join(file)
		var exists: bool = FileAccess.file_exists(path)
		var bytes: int = FileAccess.get_file_as_bytes(path).size() if exists else 0
		_check("%s exists and is not empty" % file, exists and bytes > 0, "%d bytes" % bytes)


func _check_captures() -> void:
	print("== Captures of bench/")
	for file: String in _files_of(BENCH, ["png"]):
		var image: Image = Image.load_from_file(BENCH.path_join(file))
		if image == null or image.is_empty():
			_check("%s is an image" % file, false)
			continue
		var size: Vector2i = image.get_size()
		var colours: Dictionary[int, bool] = {}
		for row: int in SAMPLE_ROWS:
			for column: int in SAMPLE_COLUMNS:
				@warning_ignore("integer_division")
				var x: int = (column * 2 + 1) * size.x / (SAMPLE_COLUMNS * 2)
				@warning_ignore("integer_division")
				var y: int = (row * 2 + 1) * size.y / (SAMPLE_ROWS * 2)
				colours[image.get_pixel(x, y).to_rgba32()] = true
		_check("%s is %dx%d" % [file, CAPTURE_SIZE.x, CAPTURE_SIZE.y], size == CAPTURE_SIZE,
				"size %dx%d, %d different colours at %d sample points"
				% [size.x, size.y, colours.size(), SAMPLE_COLUMNS * SAMPLE_ROWS])
		_check("%s is not a blank picture" % file, colours.size() > 50)


func _check_smoke(smoke: Dictionary) -> void:
	print("== %s: the values that the acceptance criteria name" % SMOKE)
	if smoke.has("load_error"):
		_check("%s loads" % SMOKE, false, str(smoke["load_error"]))
		return
	var problems: PackedStringArray = BenchResult.problems_of(smoke)
	_check("%d required values are present and not null" % BenchResult.REQUIRED.size(),
			problems.is_empty(), "; ".join(problems))
	for path: String in NAMED_VALUES:
		var value: Variant = BenchResult.lookup(smoke, path)
		_check(path, value != null, JSON.stringify(value))
	for record: String in RECORDS:
		var value: Variant = BenchResult.lookup(smoke, record)
		var keys: Array = []
		if typeof(value) == TYPE_DICTIONARY:
			var holder: Dictionary = value
			keys = holder.keys()
		_check("record %s" % record, not keys.is_empty(), "%d keys: %s"
				% [keys.size(), ", ".join(PackedStringArray(keys))])
	_check("root viewport is 1920x1080", _size_at(smoke, "context.root_viewport_size")
			== Vector2i(1920, 1080))
	_check("VSync is off", BenchResult.text(smoke, "context.vsync_mode") == "disabled")
	_check("max_fps is 0", BenchResult.number(smoke, "context.max_fps") == 0.0)
	_check("valid_render_measurement is true", BenchResult.is_valid_measurement(smoke))
	_check("network rates are present as not applicable",
			BenchResult.text(smoke, "network.status") == BenchResult.NOT_APPLICABLE
			and BenchResult.has_path(smoke, "network.send_rate_bytes_per_second")
			and BenchResult.has_path(smoke, "network.receive_rate_bytes_per_second"),
			JSON.stringify(BenchResult.lookup(smoke, "network")))
	_check("the capture was saved at 1920x1080", _size_at(smoke, "run.capture.size")
			== CAPTURE_SIZE and BenchResult.lookup(smoke, "run.capture.saved") == true)


func _check_repeats(smoke: Dictionary) -> void:
	print("== Repeats with the same seed and preset")
	var first: Variant = BenchResult.lookup(smoke, "composition")
	if typeof(first) != TYPE_DICTIONARY:
		_check("%s has a composition record" % SMOKE, false)
		return
	var composition: Dictionary = first
	for file: String in REPEATS:
		var repeat: Dictionary = BenchResult.load_file(BENCH.path_join(file))
		var second: Variant = BenchResult.lookup(repeat, "composition")
		if typeof(second) != TYPE_DICTIONARY:
			_check("%s has a composition record" % file, false)
			continue
		var other: Dictionary = second
		_check("%s: same composition hash" % file,
				str(composition["hash"]) == str(other.get("hash")) and str(other["hash"]) != "",
				str(other.get("hash")))
		var different: PackedStringArray = PackedStringArray()
		var compared: PackedStringArray = PackedStringArray()
		for key: String in composition:
			var same: bool = JSON.stringify(composition[key]) == JSON.stringify(other.get(key))
			if typeof(composition[key]) == TYPE_DICTIONARY or typeof(composition[key]) == TYPE_ARRAY:
				compared.append(key)
			else:
				compared.append("%s=%s" % [key, JSON.stringify(other.get(key))])
			if not same:
				different.append(key)
		for key: String in other:
			if not composition.has(key):
				different.append(key)
		_check("%s: all %d entries of the composition record are identical"
				% [file, composition.size()], different.is_empty(),
				"different: %s" % ", ".join(different) if not different.is_empty()
				else ", ".join(compared))


func _check_track_only(smoke: Dictionary) -> void:
	print("== %s against %s" % [TRACK_ONLY, SMOKE])
	var track: Dictionary = BenchResult.load_file(BENCH.path_join(TRACK_ONLY))
	_check("the track-only run is a valid measurement of the layer track alone",
			BenchResult.is_valid_measurement(track)
			and BenchResult.layers_text(track) == "track", BenchResult.layers_text(track))
	for path: String in [
		"render_counts.draw_calls.mean", "render_counts.draw_calls.max",
		"render_counts.primitives.mean", "render_counts.primitives.max",
	]:
		var full: float = BenchResult.number(smoke, path)
		var less: float = BenchResult.number(track, path)
		_check("fewer %s" % path, less < full, "%s against %s"
				% [BenchResult.number_text(less), BenchResult.number_text(full)])


func _check_headless() -> void:
	print("== %s" % HEADLESS)
	var headless: Dictionary = BenchResult.load_file(BENCH.path_join(HEADLESS))
	_check("valid_render_measurement is false",
			BenchResult.lookup(headless, "valid_render_measurement") == false)
	_check("a reason is given", BenchResult.invalid_reason(headless) != ""
			and BenchResult.invalid_reason(headless) != "no reason recorded",
			BenchResult.invalid_reason(headless))
	_check("display server is headless",
			BenchResult.text(headless, "context.display_server") == "headless")
	var headline: String = BenchResult.headline(headless)
	_check("its headline shows no number", headline.contains("valid=false")
			and headline.contains("mean_ms=- ") and headline.contains("draw_calls=- "))


func _check_every_result() -> void:
	print("== Every result file of bench/")
	for file: String in _files_of(BENCH, ["json"]):
		var path: String = BENCH.path_join(file)
		var result: Dictionary = BenchResult.load_file(path)
		var problems: PackedStringArray = BenchResult.problems_of(result)
		var valid: bool = BenchResult.is_valid_measurement(result)
		var counts: Variant = BenchResult.lookup(result, "frame_time_histogram.counts")
		var in_histogram: int = 0
		if typeof(counts) == TYPE_ARRAY:
			var count_list: Array = counts
			for count: Variant in count_list:
				in_histogram += int(count)
		var frames: int = int(BenchResult.number(result, "frame_time_ms.samples", -1.0))
		var conditions: bool = not valid or (
				_size_at(result, "context.root_viewport_size") == Vector2i(1920, 1080)
				and BenchResult.text(result, "context.vsync_mode") == "disabled"
				and BenchResult.number(result, "context.max_fps") == 0.0)
		_check("%s is a complete result" % file,
				problems.is_empty() and in_histogram == frames and conditions,
				"%d bytes, valid=%s, %s/%s, frames=%d, histogram=%d, problems=%d" % [
				FileAccess.get_file_as_bytes(path).size(), str(valid),
				BenchResult.text(result, "context.rendering_method"),
				BenchResult.text(result, "context.rendering_driver"), frames, in_histogram,
				problems.size()])


## Recomputes the statistics of one result from its raw samples with the formulas of
## docs/plans/PHASE_00.md section 7.4, written out here without `BenchStats`.
func _check_raw_samples() -> void:
	print("== %s: statistics recomputed from the raw samples" % RAW)
	var result: Dictionary = BenchResult.load_file(BENCH.path_join(RAW))
	var raw: Variant = BenchResult.lookup(result, "raw_samples.frame_time_usec")
	if typeof(raw) != TYPE_ARRAY:
		_check("raw samples are stored", false)
		return
	var raw_list: Array = raw
	var sorted: PackedFloat64Array = PackedFloat64Array()
	for sample: Variant in raw_list:
		sorted.append(float(sample))
	sorted.sort()
	var count: int = sorted.size()
	_check("one raw sample per measured frame",
			count == int(BenchResult.number(result, "frame_time_ms.samples")), "%d samples" % count)
	if count == 0:
		return
	var total: float = 0.0
	var over_33: int = 0
	var over_50: int = 0
	for sample: float in sorted:
		total += sample
		over_33 += 1 if sample > 33000.0 else 0
		over_50 += 1 if sample > 50000.0 else 0
	var slowest: int = ceili(0.01 * float(count))
	var slowest_total: float = 0.0
	for index: int in range(count - slowest, count):
		slowest_total += sorted[index]
	var expected: Dictionary[String, float] = {
		"mean": total / float(count) / 1000.0,
		"median": sorted[ceili(0.5 * float(count)) - 1] / 1000.0,
		"p95": sorted[ceili(0.95 * float(count)) - 1] / 1000.0,
		"p99": sorted[ceili(0.99 * float(count)) - 1] / 1000.0,
		"max": sorted[count - 1] / 1000.0,
		"one_percent_low_fps": 1000.0 / (slowest_total / float(slowest) / 1000.0),
		"hitches_over_33_ms": float(over_33),
		"hitches_over_50_ms": float(over_50),
	}
	for statistic: String in expected:
		var stored: float = BenchResult.number(result, "frame_time_ms.%s" % statistic)
		var tolerance: float = 0.00501 if statistic == "one_percent_low_fps" else 0.000051
		_check("frame_time_ms.%s" % statistic, absf(stored - expected[statistic]) <= tolerance,
				"stored %s, recomputed %s" % [BenchResult.number_text(stored, 4),
				BenchResult.number_text(expected[statistic], 6)])


func _check_index() -> void:
	print("== bench/%s" % INDEX)
	var text: String = FileAccess.get_file_as_string(BENCH.path_join(INDEX))
	var lines: PackedStringArray = text.split("\n")
	for file: String in _files_of(BENCH, ["json"]):
		var row: String = ""
		for line: String in lines:
			if line.begins_with("| `%s` |" % file):
				row = line
		_check("lists %s" % file, row != "")
		if file == HEADLESS:
			var cells: PackedStringArray = row.trim_prefix("| ").trim_suffix(" |").split(" | ")
			var numbers_shown: int = 0
			for column: int in range(BenchIndex.RUN_VALIDITY_COLUMN + 1, cells.size()):
				numbers_shown += 0 if cells[column] == BenchIndex.NONE else 1
			_check("labels %s as invalid and shows no number of it" % file,
					cells.size() > BenchIndex.RUN_VALIDITY_COLUMN + 1 and numbers_shown == 0
					and cells[BenchIndex.RUN_VALIDITY_COLUMN].begins_with("**INVALID**"),
					cells[BenchIndex.RUN_VALIDITY_COLUMN])
	_check("has a table of the warm runs per configuration",
			text.contains("## Warm runs per configuration"))


func _check_privacy() -> void:
	print("== No personal data and no path outside res://")
	for file: String in _files_of(BENCH, ["json"]):
		var text: String = FileAccess.get_file_as_string(BENCH.path_join(file))
		_check("%s holds no user:// path and no backslash" % file,
				not text.contains("user://") and not text.contains("\\\\"),
				"%d res:// paths" % text.count("res://"))
	var paths: PackedStringArray = PackedStringArray()
	for file: String in _files_of(FOLDER, TEXT_EXTENSIONS):
		paths.append(FOLDER.path_join(file))
	for file: String in _files_of(BENCH, TEXT_EXTENSIONS):
		paths.append(BENCH.path_join(file))
	for folder: String in SCANNED_FOLDERS:
		for file: String in _files_of(folder, TEXT_EXTENSIONS):
			paths.append(folder.path_join(file))
	for path: String in SCANNED_FILES:
		if FileAccess.file_exists(path):
			paths.append(path)
		else:
			_check("%s exists" % path, false)
	var patterns: Dictionary[String, RegEx] = {}
	for what: String in FORBIDDEN:
		patterns[what] = RegEx.create_from_string(FORBIDDEN[what])
	var clean: int = 0
	var masked_test_paths: int = 0
	for path: String in paths:
		var text: String = FileAccess.get_file_as_string(path)
		for scheme: String in SCHEMES:
			text = text.replace(scheme, " ")
		for test_path: String in TEST_PATHS:
			masked_test_paths += text.count(test_path)
			text = text.replace(test_path, " ")
		var found: PackedStringArray = PackedStringArray()
		for what: String in patterns:
			for hit: RegExMatch in patterns[what].search_all(text):
				found.append("%s (\"%s\")" % [what, hit.get_string()])
		if found.is_empty():
			clean += 1
		else:
			_check("%s is free of personal data" % path.trim_prefix("res://"), false,
					", ".join(found))
	_check("%d of %d scanned texts hold no drive path, user folder, e-mail address or"
			% [clean, paths.size()] + " environment variable", clean == paths.size(),
			"%d invented paths of the unit tests were left out (see TEST_PATHS)"
			% masked_test_paths)


## The files of a folder that have one of the extensions, sorted by name.
func _files_of(folder: String, extensions: PackedStringArray) -> PackedStringArray:
	var files: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if extensions.has(file.get_extension()):
			files.append(file)
	files.sort()
	return files


## The two numbers at a path as a size; (-1, -1) if there is no such pair.
func _size_at(result: Dictionary, path: String) -> Vector2i:
	var value: Variant = BenchResult.lookup(result, path)
	if typeof(value) != TYPE_ARRAY:
		return Vector2i(-1, -1)
	var pair: Array = value
	if pair.size() != 2:
		return Vector2i(-1, -1)
	return Vector2i(int(pair[0]), int(pair[1]))
