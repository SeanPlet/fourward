extends RefCounted
## Helpers of the benchmark suites (not a suite): a synthetic result that holds every required
## value, and a work folder for the tests that need files. The name of the folder ends with
## `.tmp`, which the repository ignores; every test that uses it removes it again.

const WORK_FOLDER: String = "res://tests/benchmark/work.tmp"
const ALL_LAYERS: Array[String] = [
	"track", "facades", "crowd", "skyline", "train", "racers", "fx",
]


## Sets the value at a dotted path and creates the dictionaries on the way.
static func set_at(holder: Dictionary, path: String, value: Variant) -> void:
	var parts: PackedStringArray = path.split(".")
	var current: Dictionary = holder
	for index: int in parts.size() - 1:
		if typeof(current.get(parts[index])) != TYPE_DICTIONARY:
			current[parts[index]] = {}
		current = current[parts[index]]
	current[parts[parts.size() - 1]] = value


## A complete result that no run measured: every required path holds a value, it is marked as
## a valid rendering measurement and `overrides` (dotted path -> value) are applied last.
static func synthetic_result(overrides: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {}
	for path: String in BenchResult.REQUIRED:
		set_at(result, path, 1)
	for path: String in BenchResult.NETWORK_RATES:
		set_at(result, path, null)
	var defaults: Dictionary = {
		"schema": BenchResult.SCHEMA,
		"valid_render_measurement": true,
		"invalid_reasons": [],
		"network.status": BenchResult.NOT_APPLICABLE,
		"run.started_utc": "2026-12-22T10:00:00",
		"run.warmup_seconds": 5.0,
		"run.duration_seconds": 20.0,
		"run.capture": {"requested": false},
		"frame_time_ms.samples": 1000,
		"frame_time_ms.mean": 2.0,
		"frame_time_ms.median": 2.0,
		"frame_time_ms.p95": 2.5,
		"frame_time_ms.p99": 3.0,
		"frame_time_ms.max": 4.0,
		"frame_time_ms.mean_fps": 500.0,
		"frame_time_ms.one_percent_low_fps": 300.0,
		"frame_time_ms.hitches_over_33_ms": 0,
		"frame_time_ms.hitches_over_50_ms": 0,
		"render_cpu_ms.mean": 0.5,
		"render_gpu_ms.mean": 0.8,
		"render_counts.draw_calls.mean": 300.0,
		"render_counts.primitives.mean": 60000.0,
		"composition.hash": "0123456789abcdef0123456789abcdef",
		"context.cpu_name": "Test CPU",
		"context.cpu_logical_cores": 12,
		"context.ram_bytes": 34359738368,
		"context.os_name": "TestOS",
		"context.os_version": "1.0",
		"context.gpu_name": "Test GPU",
		"context.gpu_driver_version": "1.2.3",
		"context.engine_version": "4.8-stable",
		"context.engine_build_type": "debug",
		"context.rendering_method": "forward_plus",
		"context.rendering_driver": "d3d12",
		"context.root_viewport_size": [1920, 1080],
		"context.vsync_mode": "disabled",
		"context.max_fps": 0,
		"context.quality.name": "high",
		"context.quality.provisional": true,
		"context.quality.not_available": [],
		"context.render_scale.requested": 1.0,
		"context.render_scale.applied": 1.0,
		"context.preset": "representative",
		"context.layers": ALL_LAYERS.duplicate(),
		"context.density": 1.0,
		"context.seed": 20261222,
		"context.run_kind": "warm",
		"context.label": "synthetic",
		"context.user_args": [],
	}
	for path: String in defaults:
		set_at(result, path, defaults[path])
	for path: String in overrides:
		set_at(result, path, overrides[path])
	return result


## A synthetic result as a headless run would mark it.
static func invalid_result(overrides: Dictionary = {}) -> Dictionary:
	var result: Dictionary = synthetic_result(overrides)
	result["valid_render_measurement"] = false
	result["invalid_reasons"] = ["headless display server: nothing is rendered"]
	return result


## Creates the empty work folder.
static func make_work_folder() -> void:
	remove_work_folder()
	DirAccess.make_dir_recursive_absolute(WORK_FOLDER)


## Removes the work folder with the files in it.
static func remove_work_folder() -> void:
	if not DirAccess.dir_exists_absolute(WORK_FOLDER):
		return
	for file: String in DirAccess.get_files_at(WORK_FOLDER):
		DirAccess.remove_absolute(WORK_FOLDER.path_join(file))
	DirAccess.remove_absolute(WORK_FOLDER)


static func work_path(file: String) -> String:
	return WORK_FOLDER.path_join(file)


## Writes a text file into the work folder and returns its path.
static func write_text(file: String, text: String) -> String:
	var path: String = work_path(file)
	var handle: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if handle != null:
		handle.store_string(text)
		handle.close()
	return path


## Writes a result or a budget as JSON into the work folder and returns its path.
static func write_json(file: String, content: Dictionary) -> String:
	return write_text(file, JSON.stringify(content, "\t", false))
