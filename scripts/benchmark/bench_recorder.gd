class_name BenchRecorder
extends RefCounted
## Collects the samples of one benchmark run and turns them into the metric records of a
## result (docs/BENCHMARKING.md sections 3 and 4).
##
## Every frame of the measured interval: the frame time, which the runner takes from
## `Time.get_ticks_usec()`, and the render times of the root viewport. Every 0.25 s of the
## measured interval: one snapshot of the `Performance` monitors, so that the cost of reading
## them does not grow with the frame rate.
## `Performance.TIME_PROCESS` and `TIME_PHYSICS_PROCESS` are maxima over the last second, not
## frame times; they are stored as such.

const SNAPSHOT_INTERVAL_USEC: int = 250000
const PIPELINE_MONITORS: Dictionary = {
	"canvas": Performance.PIPELINE_COMPILATIONS_CANVAS,
	"mesh": Performance.PIPELINE_COMPILATIONS_MESH,
	"surface": Performance.PIPELINE_COMPILATIONS_SURFACE,
	"draw": Performance.PIPELINE_COMPILATIONS_DRAW,
	"specialization": Performance.PIPELINE_COMPILATIONS_SPECIALIZATION,
}
## Snapshot series: name -> [monitor, factor].
const SNAPSHOT_MONITORS: Dictionary = {
	"draw_calls": [Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME, 1.0],
	"primitives": [Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME, 1.0],
	"objects": [Performance.RENDER_TOTAL_OBJECTS_IN_FRAME, 1.0],
	"process_time_ms": [Performance.TIME_PROCESS, 1000.0],
	"physics_time_ms": [Performance.TIME_PHYSICS_PROCESS, 1000.0],
	"physics_active_objects": [Performance.PHYSICS_3D_ACTIVE_OBJECTS, 1.0],
	"physics_collision_pairs": [Performance.PHYSICS_3D_COLLISION_PAIRS, 1.0],
	"physics_islands": [Performance.PHYSICS_3D_ISLAND_COUNT, 1.0],
	"node_count": [Performance.OBJECT_NODE_COUNT, 1.0],
	"object_count": [Performance.OBJECT_COUNT, 1.0],
	"static_memory_bytes": [Performance.MEMORY_STATIC, 1.0],
	"video_memory_bytes": [Performance.RENDER_VIDEO_MEM_USED, 1.0],
	"texture_memory_bytes": [Performance.RENDER_TEXTURE_MEM_USED, 1.0],
	"buffer_memory_bytes": [Performance.RENDER_BUFFER_MEM_USED, 1.0],
}
## Growth check (task 01-stress-corridor): window length and the stated tolerances.
const GROWTH_WINDOW_SECONDS: float = 10.0
const GROWTH_NODE_TOLERANCE: int = 10
const GROWTH_STATIC_TOLERANCE_BYTES: int = 4194304
const MONITOR_NOTE: String = (
		"Performance monitor: the maximum over the last second, sampled every 0.25 s."
		+ " It is not a per-frame time.")
## Per-race record (task 01-performance-baseline): the start window of a race is its first
## second; the four snapshot series kept per race.
const RACE_START_WINDOW_SECONDS: float = 1.0
const RACE_SERIES: PackedStringArray = [
	"static_memory_bytes", "video_memory_bytes", "node_count", "object_count",
]

var frame_times_usec: PackedInt64Array = PackedInt64Array()

var _viewport: RID = RID()
var _render_cpu_ms: PackedFloat64Array = PackedFloat64Array()
var _render_gpu_ms: PackedFloat64Array = PackedFloat64Array()
## Series name -> Array of float samples.
var _series: Dictionary[String, Array] = {}
var _warmup_frames: int = 0
var _first_frame_usec: int = -1
var _worst_warmup_usec: int = 0
var _pipelines_at_start: Dictionary = {}
var _pipelines_at_measure: Dictionary = {}
var _pipelines_at_end: Dictionary = {}
var _measure_start_usec: int = 0
var _measure_end_usec: int = 0
var _next_snapshot_usec: int = 0
var _frames_drawn_at_measure: int = 0
var _frames_drawn: int = 0
var _physics_ticks_at_measure: int = 0
var _physics_ticks: int = 0
var _frames_without_draw: int = 0
var _unfocused_snapshots: int = 0
var _focused_at_measure: bool = false
var _focused_at_end: bool = false
## The races of the measured interval: one record per race in the order they were noted.
var _races: Array[Dictionary] = []
## The race index of each snapshot (0 when no race was noted).
var _snapshot_races: PackedInt32Array = PackedInt32Array()


## Call when the scene is ready: starts the render-time measurement of the viewport.
func start(viewport: RID) -> void:
	_viewport = viewport
	RenderingServer.viewport_set_measure_render_time(_viewport, true)
	_pipelines_at_start = _pipeline_counts()
	for series: String in SNAPSHOT_MONITORS:
		_series[series] = []


## Switches the render-time measurement off again.
func stop() -> void:
	if _viewport.is_valid():
		RenderingServer.viewport_set_measure_render_time(_viewport, false)


## The time of the first frame: from the first process callback to the second. It is start-up
## and counts neither as a warm-up frame nor as a measured one.
func note_first_frame(delta_usec: int) -> void:
	_first_frame_usec = delta_usec


func add_warmup_frame(delta_usec: int) -> void:
	_warmup_frames += 1
	_worst_warmup_usec = maxi(_worst_warmup_usec, delta_usec)


func begin_measure(now_usec: int) -> void:
	_measure_start_usec = now_usec
	_next_snapshot_usec = now_usec + SNAPSHOT_INTERVAL_USEC
	_pipelines_at_measure = _pipeline_counts()
	_frames_drawn_at_measure = Engine.get_frames_drawn()
	_physics_ticks_at_measure = Engine.get_physics_frames()
	_focused_at_measure = DisplayServer.window_is_focused()


func add_measured_frame(delta_usec: int, now_usec: int) -> void:
	frame_times_usec.append(delta_usec)
	_render_cpu_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(_viewport)
			+ RenderingServer.get_frame_setup_time_cpu())
	_render_gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(_viewport))
	if not DisplayServer.window_can_draw():
		_frames_without_draw += 1
	if now_usec >= _next_snapshot_usec:
		_take_snapshot()
		while _next_snapshot_usec <= now_usec:
			_next_snapshot_usec += SNAPSHOT_INTERVAL_USEC


## A race begins (or is in progress when the measured interval begins). Its first frame sample
## is the next one: the work of a restart is done in the process callback that notes it, so it
## lands in the frame time that the next callback records. `race_index` counts from 1;
## `begun_seconds` is the scenario time at which the race began; `from_start` is true when the
## race began at or after the start of the measured interval, so that all of it is measured.
func note_race_start(race_index: int, begun_seconds: float, from_start: bool) -> void:
	_races.append({
		"race": race_index,
		"begun_seconds": begun_seconds,
		"from_start": from_start,
		"first_sample": frame_times_usec.size(),
	})


func end_measure(now_usec: int) -> void:
	_measure_end_usec = now_usec
	_take_snapshot()
	_pipelines_at_end = _pipeline_counts()
	_frames_drawn = Engine.get_frames_drawn() - _frames_drawn_at_measure
	_physics_ticks = Engine.get_physics_frames() - _physics_ticks_at_measure
	_focused_at_end = DisplayServer.window_is_focused()


## Why the run is not a rendering measurement; empty if it is one.
func invalid_reasons() -> PackedStringArray:
	var reasons: PackedStringArray = PackedStringArray()
	if BenchContext.is_headless():
		reasons.append("headless display server: nothing is rendered")
		return reasons
	var frames: int = frame_times_usec.size()
	if frames == 0:
		reasons.append("no frame was measured")
	if _frames_without_draw > 0:
		reasons.append("the window could not draw in %d of %d measured frames"
				% [_frames_without_draw, frames])
	if _frames_drawn <= 0:
		reasons.append("the engine drew no frame in the measured interval")
	var draw_calls: Dictionary = _summary("draw_calls", 1.0)
	if draw_calls["max"] == null or float(draw_calls["max"]) <= 0.0:
		reasons.append("no draw call was recorded: the window drew nothing")
	return reasons


## The start-up part that the recorder knows: the first frame, the frames of the warm-up that
## follows it, and the pipeline compilations from the ready scene to the measured interval.
func startup_record() -> Dictionary:
	return {
		"first_frame_ms": BenchStats.usec_to_ms(maxi(_first_frame_usec, 0)),
		"warmup_frames": _warmup_frames,
		"worst_warmup_frame_ms": BenchStats.usec_to_ms(_worst_warmup_usec),
		"pipeline_compilations_during_warmup": _pipeline_difference(
				_pipelines_at_start, _pipelines_at_measure),
	}


func window_focus_record() -> Dictionary:
	return {
		"at_measure_start": _focused_at_measure,
		"at_measure_end": _focused_at_end,
		"unfocused_snapshots": _unfocused_snapshots,
	}


## The metric records of the measured interval.
func metrics(raw_samples: bool) -> Dictionary:
	var measured_usec: int = _measure_end_usec - _measure_start_usec
	var record: Dictionary = {
		"measured": {
			"seconds": snappedf(float(measured_usec) / 1000000.0, 0.000001),
			"frames": frame_times_usec.size(),
			"frames_drawn": _frames_drawn,
			"frames_without_draw": _frames_without_draw,
			"snapshots": _series["draw_calls"].size(),
			"snapshot_interval_seconds": float(SNAPSHOT_INTERVAL_USEC) / 1000000.0,
		},
		"frame_time_ms": BenchStats.summarize_frame_times(frame_times_usec),
		"frame_time_histogram": BenchStats.histogram(frame_times_usec),
		"render_cpu_ms": BenchStats.summarize_values(_render_cpu_ms),
		"render_gpu_ms": BenchStats.summarize_values(_render_gpu_ms),
		"physics": {
			"time_ms": _summary("physics_time_ms", BenchStats.MS_STEP),
			"time_note": MONITOR_NOTE,
			"ticks": _physics_ticks,
			"ticks_per_second": Engine.physics_ticks_per_second,
			"active_objects": _summary("physics_active_objects", 1.0),
			"collision_pairs": _summary("physics_collision_pairs", 1.0),
			"islands": _summary("physics_islands", 1.0),
		},
		"process_time_monitor_ms": _summary("process_time_ms", BenchStats.MS_STEP),
		"process_time_monitor_note": MONITOR_NOTE,
		"render_counts": {
			"draw_calls": _summary("draw_calls", 1.0),
			"primitives": _summary("primitives", 1.0),
			"objects": _summary("objects", 1.0),
		},
		"nodes": {
			"count": _summary("node_count", 1.0),
			"objects": _summary("object_count", 1.0),
		},
		"memory": {
			"static_bytes": _summary("static_memory_bytes", 1.0),
			"static_peak_bytes": OS.get_static_memory_peak_usage(),
			"video_bytes": _summary("video_memory_bytes", 1.0),
			"texture_bytes": _summary("texture_memory_bytes", 1.0),
			"buffer_bytes": _summary("buffer_memory_bytes", 1.0),
		},
		"pipeline_compilations": {
			"during_warmup": _pipeline_difference(_pipelines_at_start, _pipelines_at_measure),
			"during_measurement": _pipeline_difference(_pipelines_at_measure, _pipelines_at_end),
			"total_at_end": _pipelines_at_end,
		},
	}
	record["render_cpu_ms"]["definition"] = (
			"viewport_get_measured_render_time_cpu + get_frame_setup_time_cpu, per frame")
	record["render_gpu_ms"]["definition"] = "viewport_get_measured_render_time_gpu, per frame"
	if raw_samples:
		record["raw_samples"] = {
			"frame_time_usec": Array(frame_times_usec),
			"render_cpu_ms": _rounded(_render_cpu_ms),
			"render_gpu_ms": _rounded(_render_gpu_ms),
		}
	return record


## Growth of the node count and of the static memory between the first and the last
## `GROWTH_WINDOW_SECONDS` of the measured interval: the largest snapshot of each window
## (task 01-stress-corridor; docs/BENCHMARKING.md section 16.5). The tolerance is stated in the
## record. A run shorter than two windows has overlapping windows and says so.
func growth_record() -> Dictionary:
	var window: int = roundi(GROWTH_WINDOW_SECONDS * 1000000.0 / float(SNAPSHOT_INTERVAL_USEC))
	var record: Dictionary = {
		"window_seconds": GROWTH_WINDOW_SECONDS,
		"snapshots": _series["node_count"].size(),
		"windows_overlap": _series["node_count"].size() < 2 * window,
		"tolerance": {
			"nodes": GROWTH_NODE_TOLERANCE,
			"static_bytes": GROWTH_STATIC_TOLERANCE_BYTES,
		},
	}
	for series: String in ["node_count", "static_memory_bytes"]:
		var samples: Array = _series[series]
		var size: int = mini(window, samples.size())
		var first: float = -INF
		var last: float = -INF
		for index: int in size:
			first = maxf(first, float(samples[index]))
			last = maxf(last, float(samples[samples.size() - 1 - index]))
		var growth: Variant = null if size == 0 else roundi(last - first)
		record[series] = {
			"first_window_max": null if size == 0 else roundi(first),
			"last_window_max": null if size == 0 else roundi(last),
			"growth": growth,
		}
	var node_growth: Variant = record["node_count"]["growth"]
	var static_growth: Variant = record["static_memory_bytes"]["growth"]
	record["nodes_within_tolerance"] = (node_growth != null
			and int(node_growth) <= GROWTH_NODE_TOLERANCE)
	record["static_within_tolerance"] = (static_growth != null
			and int(static_growth) <= GROWTH_STATIC_TOLERANCE_BYTES)
	return record


## The per-race record of the measured interval (task 01-performance-baseline; docs/BENCHMARKING.md
## section 16.11): for every noted race its frames (the frame-time statistics of section 3.2 over
## its samples), the longest frame of its first `RACE_START_WINDOW_SECONDS` (the frames that begin
## inside that second) and its first frame, and the largest and the last snapshot of the four
## `RACE_SERIES`. A race is complete when all of it was measured: it began at or after the start
## of the interval and a later race began inside it. The growth compares the first and the last
## complete race. Empty when no race was noted (the greybox corridor).
func races_record() -> Dictionary:
	if _races.is_empty():
		return {}
	var records: Array[Dictionary] = []
	var complete: Array[Dictionary] = []
	for position: int in _races.size():
		var race: Dictionary = _races[position]
		var first: int = int(race["first_sample"])
		var end: int = frame_times_usec.size()
		if position + 1 < _races.size():
			end = int(_races[position + 1]["first_sample"])
		var samples: PackedInt64Array = frame_times_usec.slice(first, end)
		var window_usec: int = roundi(RACE_START_WINDOW_SECONDS * 1000000.0)
		var elapsed: int = 0
		var window_max: int = 0
		var window_frames: int = 0
		for sample: int in samples:
			if elapsed >= window_usec:
				break
			window_max = maxi(window_max, sample)
			window_frames += 1
			elapsed += sample
		var record: Dictionary = {
			"race": race["race"],
			"begun_seconds": snappedf(float(race["begun_seconds"]), 0.000001),
			"from_start": race["from_start"],
			"complete": bool(race["from_start"]) and position + 1 < _races.size(),
			"first_sample": first,
			"frames": samples.size(),
			"seconds": snappedf(float(_sum(samples)) / 1000000.0, 0.000001),
			"frame_time_ms": BenchStats.summarize_frame_times(samples),
			"first_frame_ms": null if samples.is_empty() else BenchStats.usec_to_ms(samples[0]),
			"start_window_seconds": RACE_START_WINDOW_SECONDS,
			"start_window_frames": window_frames,
			"start_window_max_ms": null if samples.is_empty() else BenchStats.usec_to_ms(
					window_max),
			"snapshots": _snapshot_races.count(int(race["race"])),
		}
		for series: String in RACE_SERIES:
			record[series] = _race_series(series, int(race["race"]))
		records.append(record)
		if record["complete"]:
			complete.append(record)
	var growth: Dictionary = {}
	if complete.size() >= 2:
		for series: String in RACE_SERIES:
			for key: String in ["max", "last"]:
				var before: Variant = complete[0][series][key]
				var after: Variant = complete[complete.size() - 1][series][key]
				growth["%s_%s" % [series, key]] = null if before == null or after == null else (
						roundi(float(after) - float(before)))
	return {
		"start_window_seconds": RACE_START_WINDOW_SECONDS,
		"noted": records.size(),
		"complete": complete.size(),
		"first_complete": null if complete.is_empty() else complete[0]["race"],
		"last_complete": null if complete.is_empty() else complete[complete.size() - 1]["race"],
		"growth_first_to_last_complete": growth,
		"per_race": records,
	}


## The largest and the last snapshot of one series inside one race (null without a snapshot).
func _race_series(series: String, race: int) -> Dictionary:
	var samples: Array = _series[series]
	var largest: Variant = null
	var last: Variant = null
	for index: int in mini(samples.size(), _snapshot_races.size()):
		if _snapshot_races[index] != race:
			continue
		var value: int = roundi(float(samples[index]))
		largest = value if largest == null else maxi(int(largest), value)
		last = value
	return {"max": largest, "last": last}


static func _sum(samples: PackedInt64Array) -> int:
	var total: int = 0
	for sample: int in samples:
		total += sample
	return total


func _take_snapshot() -> void:
	for series: String in SNAPSHOT_MONITORS:
		var source: Array = SNAPSHOT_MONITORS[series]
		var monitor: Performance.Monitor = source[0]
		var factor: float = source[1]
		_series[series].append(Performance.get_monitor(monitor) * factor)
	_snapshot_races.append(0 if _races.is_empty() else int(_races.back()["race"]))
	if not DisplayServer.window_is_focused():
		_unfocused_snapshots += 1


func _summary(series: String, step: float) -> Dictionary:
	var samples: Array = _series.get(series, [])
	return BenchStats.summarize_values(PackedFloat64Array(samples), step)


func _pipeline_counts() -> Dictionary:
	var counts: Dictionary = {}
	var total: int = 0
	for kind: String in PIPELINE_MONITORS:
		var monitor: Performance.Monitor = PIPELINE_MONITORS[kind]
		var value: int = roundi(Performance.get_monitor(monitor))
		counts[kind] = value
		total += value
	counts["total"] = total
	return counts


func _pipeline_difference(earlier: Dictionary, later: Dictionary) -> Dictionary:
	var difference: Dictionary = {}
	for kind: String in later:
		difference[kind] = int(later[kind]) - int(earlier.get(kind, 0))
	return difference


func _rounded(values: PackedFloat64Array) -> Array[float]:
	var rounded: Array[float] = []
	for value: float in values:
		rounded.append(snappedf(value, BenchStats.MS_STEP))
	return rounded
