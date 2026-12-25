extends SceneTree
## Evidence script of task 01-performance-baseline: a control experiment for the growth of the
## engine allocator (`Performance.MEMORY_STATIC`) over the races of the `races_debug` runs.
##
## During its measured interval the benchmark recorder (`scripts/benchmark/bench_recorder.gd`)
## keeps every frame sample in memory (`frame_times_usec`: PackedInt64Array; `_render_cpu_ms`,
## `_render_gpu_ms`: PackedFloat64Array) and, every 0.25 s, one value of each of its 14 snapshot
## series (an `Array` each) and the race index of the snapshot (PackedInt32Array). That storage
## grows with the length of the run, so it is part of the static memory that the per-race record
## reads. This script appends exactly as many elements of the same types, in the same order, as
## each recorded race of the four `races_debug` result files holds (its `frames` and its
## `snapshots`; the snapshots are spread evenly over the frames of their race, the last one at
## the last frame), reads `Performance.MEMORY_STATIC` where the recorder reads it inside the last
## snapshot of each race, and prints the growth from race 1 beside the growth that the run
## recorded. The difference is the growth that the recorder's own storage does not explain.
## It needs a debug build (the static monitor reads 0 in a release build): the editor binary.
## It reads the four result files and writes only `memory_replay/instrument_memory_replay.json`.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/instrument_memory_replay.gd

const EV: String = "res://development/autonomy/evidence/01-performance-baseline"
const OUT: String = EV + "/memory_replay/instrument_memory_replay.json"
const RUNS: PackedStringArray = [
	"races_debug_cold1", "races_debug_warm1", "races_debug_warm2", "races_debug_warm3",
]


func _initialize() -> void:
	if not OS.is_debug_build():
		print("REPLAY_FAILED the static memory monitor needs a debug build")
		quit(1)
		return
	var runs: Array[Dictionary] = []
	var failed: int = 0
	for run_name: String in RUNS:
		var result: Dictionary = BenchResult.load_file("%s/bench_debug/%s.json" % [EV, run_name])
		var per_race: Variant = BenchResult.lookup(result, "races.per_race")
		if result.has("load_error") or not (per_race is Array):
			print("REPLAY_FAILED %s: no per-race record" % run_name)
			failed += 1
			continue
		runs.append(_compare(run_name, per_race as Array))
	var report: Dictionary = {
		"schema": "fourward.evidence.memory_replay/1",
		"engine": str(Engine.get_version_info().get("string", "")),
		"is_debug_build": OS.is_debug_build(),
		"is_editor_build": OS.has_feature("editor"),
		"method": "appends the recorder's per-frame and per-snapshot elements of each recorded race"
				+ " and reads Performance.MEMORY_STATIC inside the last snapshot of each race",
		"runs": runs,
	}
	DirAccess.make_dir_recursive_absolute(OUT.get_base_dir())
	var out: FileAccess = FileAccess.open(OUT, FileAccess.WRITE)
	out.store_string(JSON.stringify(report, "\t", false) + "\n")
	out.close()
	print("REPLAY_DONE runs=%d failed=%d out=%s" % [runs.size(), failed, OUT])
	quit(0 if failed == 0 else 1)


## One run: the replayed static memory at the last snapshot of each race beside the recorded
## `static_memory_bytes.last` of that race, both as growth from race 1.
func _compare(run_name: String, per_race: Array) -> Dictionary:
	var replayed: PackedFloat64Array = _replay(per_race)
	var races: Array[Dictionary] = []
	var first_recorded: float = BenchResult.number(per_race[0], "static_memory_bytes.last")
	for index: int in per_race.size():
		var record: Dictionary = per_race[index]
		var recorded: float = BenchResult.number(record, "static_memory_bytes.last")
		var recorded_growth: float = recorded - first_recorded
		var replay_growth: float = replayed[index] - replayed[0]
		races.append({
			"race": int(record["race"]),
			"complete": record["complete"] == true,
			"frames": int(record["frames"]),
			"snapshots": int(record["snapshots"]),
			"recorded_static_last_bytes": int(recorded),
			"recorded_growth_from_race_1_bytes": int(recorded_growth),
			"replayed_growth_from_race_1_bytes": int(replay_growth),
			"unexplained_bytes": int(recorded_growth - replay_growth),
		})
		print("REPLAY %s race=%d frames=%d snapshots=%d recorded_growth=%d replayed_growth=%d"
				% [run_name, int(record["race"]), int(record["frames"]), int(record["snapshots"]),
				int(recorded_growth), int(replay_growth)]
				+ " unexplained=%d" % int(recorded_growth - replay_growth))
	return {"run": run_name, "races": races}


## Appends the recorder's elements race by race; returns the static memory read inside the last
## snapshot of each race. The arrays are fresh for each run, as the recorder of a run is.
func _replay(per_race: Array) -> PackedFloat64Array:
	var frame_times: PackedInt64Array = PackedInt64Array()
	var render_cpu: PackedFloat64Array = PackedFloat64Array()
	var render_gpu: PackedFloat64Array = PackedFloat64Array()
	var series: Array[Array] = []
	var names: Array = BenchRecorder.SNAPSHOT_MONITORS.keys()
	for _name: Variant in names:
		series.append([])
	var static_index: int = names.find("static_memory_bytes")
	var snapshot_races: PackedInt32Array = PackedInt32Array()
	var readings: PackedFloat64Array = PackedFloat64Array()
	for entry: Variant in per_race:
		var record: Dictionary = entry
		var race_frames: int = int(record["frames"])
		var snapshots: int = maxi(int(record["snapshots"]), 1)
		var appended: int = 0
		var reading: float = NAN
		for snapshot: int in snapshots:
			var until: int = roundi(float(snapshot + 1) * float(race_frames) / float(snapshots))
			while appended < until:
				frame_times.append(1500)
				render_cpu.append(0.45)
				render_gpu.append(0.9)
				appended += 1
			for index: int in series.size():
				var value: float = 1.0
				if index == static_index:
					reading = Performance.get_monitor(Performance.MEMORY_STATIC)
					value = reading
				series[index].append(value)
			snapshot_races.append(int(record["race"]))
		while appended < race_frames:
			frame_times.append(1500)
			render_cpu.append(0.45)
			render_gpu.append(0.9)
			appended += 1
		readings.append(reading)
	return readings
