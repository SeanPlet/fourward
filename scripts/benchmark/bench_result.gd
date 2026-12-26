class_name BenchResult
extends RefCounted
## The result file of a benchmark run: schema, required values, reading, writing and the
## headline line (docs/BENCHMARKING.md section 4). A result is a Dictionary that is stored as
## JSON; values are addressed by dotted paths such as `frame_time_ms.p99`.

const SCHEMA: String = "fourward.benchmark.result/1"
## The `network.status` of the result files written before task 02-phase02-performance; still
## a valid status, so that every earlier file stays complete.
const NOT_APPLICABLE: String = "not applicable in Phase 00"
## The `network.status` written since task 02-phase02-performance (KI-062): it names the phase
## that adds networking.
const NOT_APPLICABLE_BEFORE_NETWORKING: String = (
		"not applicable before Phase 05: no networking exists yet")
## Every status that a complete result may hold.
const NETWORK_STATUSES: PackedStringArray = [NOT_APPLICABLE, NOT_APPLICABLE_BEFORE_NETWORKING]
## Every result holds a value that is not null at each of these paths.
const REQUIRED: PackedStringArray = [
	"schema", "valid_render_measurement", "invalid_reasons",
	"run.started_utc", "run.scenario", "run.scene", "run.warmup_seconds",
	"run.duration_seconds", "run.capture.requested",
	"measured.seconds", "measured.frames", "measured.frames_drawn", "measured.snapshots",
	"frame_time_ms.samples", "frame_time_ms.mean", "frame_time_ms.median", "frame_time_ms.p95",
	"frame_time_ms.p99", "frame_time_ms.max", "frame_time_ms.min",
	"frame_time_ms.one_percent_low_fps", "frame_time_ms.hitches_over_33_ms",
	"frame_time_ms.hitches_over_50_ms",
	"frame_time_histogram.upper_bounds_ms", "frame_time_histogram.counts",
	"render_cpu_ms.mean", "render_cpu_ms.median", "render_cpu_ms.p95", "render_cpu_ms.max",
	"render_gpu_ms.mean", "render_gpu_ms.median", "render_gpu_ms.p95", "render_gpu_ms.max",
	"physics.time_ms.mean", "physics.time_ms.max", "physics.ticks", "physics.ticks_per_second",
	"physics.active_objects.max", "physics.collision_pairs.max",
	"process_time_monitor_ms.max",
	"render_counts.draw_calls.mean", "render_counts.draw_calls.max",
	"render_counts.primitives.mean", "render_counts.primitives.max",
	"render_counts.objects.mean",
	"nodes.count.max", "nodes.objects.max",
	"colliders.collision_shapes", "colliders.physics_bodies", "colliders.active_objects_max",
	"colliders.collision_pairs_max",
	"memory.static_bytes.max", "memory.static_peak_bytes", "memory.video_bytes.max",
	"memory.texture_bytes.max", "memory.buffer_bytes.max",
	"pipeline_compilations.during_warmup.total",
	"pipeline_compilations.during_measurement.total", "pipeline_compilations.total_at_end.total",
	"startup.time_to_scene_ready_ms", "startup.composition_build_ms",
	"startup.first_frame_at_ms", "startup.first_frame_ms", "startup.warmup_frames",
	"startup.worst_warmup_frame_ms", "startup.pipeline_compilations_during_warmup.total",
	"composition.hash", "composition.seed", "composition.density", "composition.layers",
	"composition.preset.name", "composition.instances_per_layer", "composition.layer_hashes",
	"composition.tiers", "composition.corridor.loop_length_m", "composition.nodes",
	"composition.mesh_instances", "composition.multimeshes", "composition.multimesh_instances",
	"composition.mesh_surfaces", "composition.distinct_materials", "composition.lights",
	"composition.shadow_casting_lights", "composition.particle_emitters",
	"composition.particle_count", "composition.collision_shapes", "composition.physics_bodies",
	"context.cpu_name", "context.cpu_logical_cores", "context.ram_bytes", "context.os_name",
	"context.os_version", "context.gpu_name", "context.gpu_driver_version",
	"context.engine_version", "context.engine_build_type", "context.is_debug_build",
	"context.rendering_method", "context.rendering_driver", "context.display_server",
	"context.window_size", "context.root_viewport_size", "context.screen_refresh_hz",
	"context.vsync_mode", "context.max_fps", "context.window_focus.at_measure_start",
	"context.window_focus.at_measure_end", "context.quality.name",
	"context.quality.provisional", "context.quality.viewport", "context.quality.environment",
	"context.quality.not_available", "context.quality.directional_shadow",
	"context.render_scale.requested",
	"context.render_scale.applied", "context.preset", "context.layers", "context.density",
	"context.seed", "context.run_kind", "context.label", "context.user_args",
	"network.status",
]
## The network rates exist in every result and stay null until networking exists.
const NETWORK_RATES: PackedStringArray = [
	"network.send_rate_bytes_per_second", "network.receive_rate_bytes_per_second",
]


## The value at a dotted path, or null if a part of the path is missing.
static func lookup(result: Dictionary, path: String) -> Variant:
	var current: Variant = result
	for part: String in path.split("."):
		if typeof(current) != TYPE_DICTIONARY:
			return null
		var holder: Dictionary = current
		if not holder.has(part):
			return null
		current = holder[part]
	return current


## True if the path exists, also when its value is null.
static func has_path(result: Dictionary, path: String) -> bool:
	var parent_path: String = path.get_basename() if path.contains(".") else ""
	var parent: Variant = result if parent_path == "" else lookup(result, parent_path)
	if typeof(parent) != TYPE_DICTIONARY:
		return false
	var holder: Dictionary = parent
	return holder.has(path.get_extension() if path.contains(".") else path)


## The number at a path, or `fallback` if there is none.
static func number(result: Dictionary, path: String, fallback: float = NAN) -> float:
	var value: Variant = lookup(result, path)
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return float(value)
	return fallback


## The text at a path; the empty text if there is none.
static func text(result: Dictionary, path: String) -> String:
	var value: Variant = lookup(result, path)
	return "" if value == null else str(value)


static func is_valid_measurement(result: Dictionary) -> bool:
	return lookup(result, "valid_render_measurement") == true


## Why a result is not a rendering measurement, as one text; empty for a valid one.
static func invalid_reason(result: Dictionary) -> String:
	if is_valid_measurement(result):
		return ""
	var reasons: Variant = lookup(result, "invalid_reasons")
	if typeof(reasons) != TYPE_ARRAY:
		return "no reason recorded"
	var reason_list: Array = reasons
	if reason_list.is_empty():
		return "no reason recorded"
	return "; ".join(PackedStringArray(reason_list))


## A number as the tools print it: at most `decimals` decimals, no trailing zeros, and `-` for a
## value that is not a finite number.
static func number_text(value: float, decimals: int = 4) -> String:
	if not is_finite(value):
		return "-"
	var written: String = ("%." + str(decimals) + "f") % value
	if written.contains("."):
		written = written.rstrip("0").rstrip(".")
	return "0" if written == "-0" else written


## The enabled layers of a result as one text: `all` for the seven layers, else the list.
static func layers_text(result: Dictionary) -> String:
	var layers: Variant = lookup(result, "context.layers")
	if typeof(layers) != TYPE_ARRAY:
		return "-"
	var layer_list: Array = layers
	if layer_list.size() == BenchArgs.LAYERS.size():
		return "all"
	return ",".join(PackedStringArray(layer_list)) if not layer_list.is_empty() else "none"


## Everything that keeps a Dictionary from being a complete result; empty for a complete one.
static func problems_of(result: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if text(result, "schema") != SCHEMA:
		problems.append("schema is \"%s\", expected \"%s\"" % [text(result, "schema"), SCHEMA])
		return problems
	for path: String in REQUIRED:
		if lookup(result, path) == null:
			problems.append("missing value: %s" % path)
	for path: String in NETWORK_RATES:
		if not has_path(result, path):
			problems.append("missing entry: %s" % path)
	if not NETWORK_STATUSES.has(text(result, "network.status")):
		problems.append("network.status is not \"%s\"" % "\" or \"".join(NETWORK_STATUSES))
	var valid: Variant = lookup(result, "valid_render_measurement")
	var reasons: Variant = lookup(result, "invalid_reasons")
	if typeof(valid) != TYPE_BOOL:
		problems.append("valid_render_measurement is not true or false")
	elif typeof(reasons) != TYPE_ARRAY:
		problems.append("invalid_reasons is not a list")
	else:
		var reason_list: Array = reasons
		if valid == reason_list.is_empty():
			pass
		elif valid:
			problems.append("a valid measurement lists reasons for being invalid")
		else:
			problems.append("an invalid measurement gives no reason")
	return problems


## Writes the result as JSON. Returns the empty text on success, else the reason.
static func save(result: Dictionary, path: String) -> String:
	var folder: String = path.get_base_dir()
	if folder != "" and not DirAccess.dir_exists_absolute(folder):
		var folder_error: Error = DirAccess.make_dir_recursive_absolute(folder)
		if folder_error != OK:
			return "cannot create the folder of %s (%s)" % [
					BenchArgs.recorded_path(path), error_string(folder_error)]
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return "cannot write %s (%s)" % [
				BenchArgs.recorded_path(path), error_string(FileAccess.get_open_error())]
	file.store_string(JSON.stringify(result, "\t", false) + "\n")
	file.close()
	return ""


## Reads a JSON file that holds one object. On failure the Dictionary has the single key
## `load_error`. It does not check the schema: use `problems_of`.
static func load_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"load_error": "file not found"}
	var parser: JSON = JSON.new()
	var parse_error: Error = parser.parse(FileAccess.get_file_as_string(path))
	if parse_error != OK:
		return {"load_error": "not JSON (line %d: %s)" % [
				parser.get_error_line(), parser.get_error_message()]}
	if typeof(parser.data) != TYPE_DICTIONARY:
		return {"load_error": "the JSON document is not an object"}
	var loaded: Dictionary = parser.data
	return loaded


## The one line that the benchmark scene prints: the headline numbers of a result.
## A result that is not a valid rendering measurement gives its reason instead: its numbers
## are printed as `-`, so that the line never presents them as a measurement.
static func headline(result: Dictionary) -> String:
	var layers: Variant = lookup(result, "context.layers")
	var layer_list: Array = layers if typeof(layers) == TYPE_ARRAY else []
	var viewport: Variant = lookup(result, "context.root_viewport_size")
	var size: Array = viewport if typeof(viewport) == TYPE_ARRAY else [0, 0]
	var valid: bool = is_valid_measurement(result)
	var parts: PackedStringArray = ["BENCH_RESULT", "valid=%s" % str(valid).to_lower()]
	if not valid:
		parts.append("reason=\"%s\"" % invalid_reason(result).replace("\"", "'"))
	parts.append_array(PackedStringArray([
		"label=%s" % _or_dash(text(result, "context.label")),
		"preset=%s" % text(result, "context.preset"),
		"layers=%s" % ",".join(PackedStringArray(layer_list)),
		"density=%s" % text(result, "context.density"),
		"quality=%s" % text(result, "context.quality.name"),
		"render_scale=%s" % text(result, "context.render_scale.applied"),
		"run_kind=%s" % text(result, "context.run_kind"),
		"renderer=%s/%s" % [
			text(result, "context.rendering_method"), text(result, "context.rendering_driver")],
		"viewport=%dx%d" % [int(size[0]), int(size[1])],
		"frames=%d" % int(number(result, "frame_time_ms.samples", 0.0)),
	]))
	for item: PackedStringArray in [
		["mean_ms", "frame_time_ms.mean"], ["median_ms", "frame_time_ms.median"],
		["p95_ms", "frame_time_ms.p95"], ["p99_ms", "frame_time_ms.p99"],
		["max_ms", "frame_time_ms.max"], ["low1_fps", "frame_time_ms.one_percent_low_fps"],
		["hitch33", "frame_time_ms.hitches_over_33_ms"],
		["hitch50", "frame_time_ms.hitches_over_50_ms"],
		["cpu_ms", "render_cpu_ms.mean"], ["gpu_ms", "render_gpu_ms.mean"],
		["draw_calls", "render_counts.draw_calls.mean"],
		["primitives", "render_counts.primitives.mean"],
	]:
		parts.append("%s=%s" % [item[0], _or_dash(text(result, item[1])) if valid else "-"])
	parts.append("hash=%s" % text(result, "composition.hash").substr(0, 12))
	parts.append("out=%s" % _or_dash(text(result, "run.out")))
	return " ".join(parts)


static func _or_dash(value: String) -> String:
	return "-" if value == "" else value
