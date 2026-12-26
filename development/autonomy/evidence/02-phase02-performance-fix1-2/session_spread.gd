extends SceneTree
## Evidence script of task 02-phase02-performance-fix1-2 (rule R22 of COMMANDS.md; enters no table of
## entry 3): the spread between worker sessions of the median warm p99 of one configuration on one
## build, from the diagnostic runs of `diag_gpu02/` (one build, `builds/diag_gpu02/diag_gpu02.exe`;
## sections 2 and 3 of COMMANDS.md), measured before R22 was written.
## Sessions are told apart by the start times of the runs (`run.started_utc`): a gap of more than
## `GAP_SECONDS` between two runs in a row starts a new session. For each configuration
## (`gpu02_<cfg>_r<n>`; the warm-up run `gpu02_warmup` is not one) with runs in two sessions: the
## median of its warm p99 (`frame_time_ms.p99` of the file) in each session and their difference.
## S = the largest of these differences.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/session_spread.gd
## Prints `RUN`, `CONFIG` and one `SPREAD` line; exits 1 when no configuration has runs in two sessions.

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
const FOLDER: String = "diag_gpu02"
const PREFIX: String = "gpu02_"
const GAP_SECONDS: int = 300


func _initialize() -> void:
	var path: String = EV.path_join(FOLDER)
	var runs: Array[Dictionary] = []
	for file: String in DirAccess.get_files_at(path):
		if not file.ends_with(".json"):
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path.path_join(file)))
		if not (data is Dictionary):
			print("SPREAD_ERROR cannot parse %s" % file)
			continue
		var label: String = file.get_basename()
		var started: String = str((data as Dictionary)["run"]["started_utc"])
		runs.append({"label": label, "started": started,
				"seconds": Time.get_unix_time_from_datetime_string(started),
				"p99": float((data as Dictionary)["frame_time_ms"]["p99"]),
				"run_kind": str((data as Dictionary).get("run_kind", ""))})
	runs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["seconds"]) < int(b["seconds"]))
	var session: int = 1
	var previous: int = -1
	var by_config: Dictionary = {}
	for run: Dictionary in runs:
		var seconds: int = int(run["seconds"])
		if previous >= 0 and seconds - previous > GAP_SECONDS:
			session += 1
		previous = seconds
		run["session"] = session
		var label: String = str(run["label"])
		var config: String = label.trim_prefix(PREFIX)
		var cut: int = config.rfind("_r")
		if cut > 0:
			config = config.substr(0, cut)
		print("RUN label=%s started=%s session=%d p99_ms=%.3f" % [label, run["started"], session,
				float(run["p99"])])
		if label == PREFIX + "warmup":
			continue
		if not by_config.has(config):
			by_config[config] = {}
		var sessions: Dictionary = by_config[config]
		if not sessions.has(session):
			sessions[session] = PackedFloat64Array()
		var values: PackedFloat64Array = sessions[session]
		values.append(float(run["p99"]))
		sessions[session] = values
	var largest: float = -1.0
	var largest_config: String = ""
	var configs: Array = by_config.keys()
	configs.sort()
	for config: String in configs:
		var sessions: Dictionary = by_config[config]
		var keys: Array = sessions.keys()
		keys.sort()
		var parts: PackedStringArray = PackedStringArray()
		for key: int in keys:
			var values: PackedFloat64Array = sessions[key]
			parts.append("s%d_median=%.4f(n=%d)" % [key, _median(values), values.size()])
		if keys.size() < 2:
			print("CONFIG %s %s one_session" % [config, " ".join(parts)])
			continue
		var low: float = INF
		var high: float = -INF
		for key: int in keys:
			var median: float = _median(sessions[key])
			low = minf(low, median)
			high = maxf(high, median)
		var difference: float = high - low
		print("CONFIG %s %s difference=%.4f" % [config, " ".join(parts), difference])
		if difference > largest:
			largest = difference
			largest_config = config
	print("SPREAD folder=%s sessions=%d gap_seconds=%d S_ms=%.4f config=%s" % [FOLDER, session,
			GAP_SECONDS, largest, largest_config])
	quit(0 if largest >= 0.0 else 1)


static func _median(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	var count: int = sorted.size()
	if count == 0:
		return NAN
	if count % 2 == 1:
		return sorted[count >> 1]
	return 0.5 * (sorted[(count >> 1) - 1] + sorted[count >> 1])
