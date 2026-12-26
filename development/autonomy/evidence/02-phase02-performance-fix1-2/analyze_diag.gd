extends SceneTree
## Evidence script of task 02-phase02-performance-fix1-2 (diagnosis of KI-071; enters no table of
## entry 3). Reads the result files of one folder of this evidence folder (default `diag_gpu02`),
## written with `--raw-samples`, and prints for each run, in the order of `run.started_utc`:
## - the frame time (p99 recomputed from the raw samples with BenchStats, as the result file does),
##   the render CPU and GPU times (mean, p99);
## - the frames above the limit of R9 item 3 (4.165 ms) and, for them, the mean render GPU time and
##   render CPU time at each lag -3..3 (sample i+k for a slow frame i) minus the run's mean: a tail
##   that comes from the GPU shows a GPU excess near the frame excess at one lag;
## - the correlation of the frame time with the GPU time at each lag -3..3;
## - the frame time minus the GPU time at the best lag (median and p99): the part of the frame that
##   the GPU time of the viewport does not explain.
## Then, per configuration (label `gpu02_<cfg>_r<n>`): the median over its runs of p99, mean, GPU
## mean and CPU mean, and the difference of each run from the `all` run of the same round.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/analyze_diag.gd [-- --folder=diag_gpu02] [--limit=4.165]

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
const LAGS: PackedInt32Array = [-3, -2, -1, 0, 1, 2, 3]

var _limit_ms: float = 4.165
var _snapshots_only: bool = false
## `--toggle`: only the runs of `--phase02-toggle`, one TOGGLE line each (`_toggle_line`).
var _toggle_only: bool = false
## Samples skipped at the start of each block of a toggle run (the render times of a frame are read a
## few frames after it is drawn).
const TOGGLE_SKIP: int = 8


func _initialize() -> void:
	var folder: String = "diag_gpu02"
	var prefix: String = "gpu02_"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--folder="):
			folder = argument.trim_prefix("--folder=")
		elif argument.begins_with("--limit="):
			_limit_ms = float(argument.trim_prefix("--limit="))
		elif argument.begins_with("--prefix="):
			prefix = argument.trim_prefix("--prefix=")
		elif argument == "--snapshots-only":
			_snapshots_only = true
		elif argument == "--toggle":
			_toggle_only = true
	var path: String = EV.path_join(folder)
	var runs: Array[Dictionary] = []
	for file: String in DirAccess.get_files_at(path):
		if not file.ends_with(".json"):
			continue
		var parser: JSON = JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path.path_join(file))) != OK:
			print("ANALYZE_ERROR cannot parse %s" % file)
			continue
		var data: Dictionary = parser.data
		var run: Dictionary = _analyse(file.get_basename(), data)
		if not run.is_empty():
			runs.append(run)
	runs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["started"]) < str(b["started"]))
	print("ANALYZE folder=%s runs=%d limit_ms=%.3f" % [folder, runs.size(), _limit_ms])
	if not _snapshots_only and not _toggle_only:
		for run: Dictionary in runs:
			print(run["line"])
		_per_config(runs, prefix)
	quit(0 if runs.size() > 0 else 1)


func _analyse(label: String, data: Dictionary) -> Dictionary:
	var raw: Variant = data.get("raw_samples")
	if not (raw is Dictionary):
		print("ANALYZE_SKIP %s has no raw_samples" % label)
		return {}
	var frames: PackedInt64Array = PackedInt64Array((raw as Dictionary)["frame_time_usec"])
	var cpu: PackedFloat64Array = PackedFloat64Array((raw as Dictionary)["render_cpu_ms"])
	var gpu: PackedFloat64Array = PackedFloat64Array((raw as Dictionary)["render_gpu_ms"])
	var count: int = frames.size()
	var frame_ms: PackedFloat64Array = PackedFloat64Array()
	frame_ms.resize(count)
	for i: int in count:
		frame_ms[i] = float(frames[i]) / 1000.0
	var summary: Dictionary = BenchStats.summarize_frame_times(frames)
	var gpu_summary: Dictionary = BenchStats.summarize_values(gpu)
	var cpu_summary: Dictionary = BenchStats.summarize_values(cpu)
	var frame_mean: float = _mean(frame_ms)
	var gpu_mean: float = _mean(gpu)
	var cpu_mean: float = _mean(cpu)
	var slow: PackedInt32Array = PackedInt32Array()
	for i: int in count:
		if frame_ms[i] > _limit_ms:
			slow.append(i)
	var gpu_excess: PackedStringArray = PackedStringArray()
	var cpu_excess: PackedStringArray = PackedStringArray()
	var correlations: PackedStringArray = PackedStringArray()
	var best_lag: int = 0
	var best_corr: float = -2.0
	for lag: int in LAGS:
		gpu_excess.append("%+.3f" % (_mean_at(gpu, slow, lag) - gpu_mean))
		cpu_excess.append("%+.3f" % (_mean_at(cpu, slow, lag) - cpu_mean))
		var corr: float = _correlation(frame_ms, gpu, lag)
		correlations.append("%+.2f" % corr)
		if corr > best_corr:
			best_corr = corr
			best_lag = lag
	var residual: PackedFloat64Array = PackedFloat64Array()
	for i: int in count:
		var j: int = i + best_lag
		if j >= 0 and j < count:
			residual.append(frame_ms[i] - gpu[j])
	var residual_summary: Dictionary = BenchStats.summarize_values(residual)
	var run_info: Dictionary = data.get("run", {})
	if _toggle_only:
		var toggle: Variant = data.get("phase02_toggle")
		if toggle is Dictionary:
			print(_toggle_line(label, toggle as Dictionary, frame_ms, gpu, cpu))
			return {"label": label, "started": "", "line": "", "toggle": true}
		return {}
	print(_snapshot_line(label, frame_ms, frame_mean, int(summary["one_percent_low_samples"])))
	var line: String = ("RUN %s started=%s frames=%d mean=%.4f p99=%.3f max=%.3f gpu_mean=%.4f"
			+ " gpu_p95=%.3f cpu_mean=%.4f cpu_p95=%.3f over_limit=%d share=%.4f"
			+ " tail_frame_excess=%+.3f tail_gpu_excess[-3..3]=%s tail_cpu_excess[-3..3]=%s"
			+ " corr_frame_gpu[-3..3]=%s best_lag=%d frame_minus_gpu_median=%.3f"
			+ " frame_minus_gpu_p95=%.3f") % [
				label, str(run_info.get("started_utc", "?")), count, frame_mean,
				float(summary["p99"]), float(summary["max"]), gpu_mean,
				float(gpu_summary["p95"]), cpu_mean, float(cpu_summary["p95"]), slow.size(),
				float(slow.size()) / maxf(float(count), 1.0),
				_mean_at(frame_ms, slow, 0) - frame_mean, ",".join(gpu_excess),
				",".join(cpu_excess), ",".join(correlations), best_lag,
				float(residual_summary["median"]), float(residual_summary["p95"])]
	return {
		"label": label, "started": str(run_info.get("started_utc", "")), "line": line,
		"p99": float(summary["p99"]), "mean": frame_mean, "gpu": gpu_mean, "cpu": cpu_mean,
	}


func _per_config(runs: Array[Dictionary], prefix: String) -> void:
	var configs: Dictionary[String, Array] = {}
	var by_round: Dictionary[String, Dictionary] = {}
	for run: Dictionary in runs:
		var label: String = str(run["label"]).trim_prefix(prefix)
		var cut: int = label.rfind("_r")
		if cut < 0:
			continue
		var config: String = label.substr(0, cut)
		var round_name: String = label.substr(cut + 1)
		if not configs.has(config):
			configs[config] = []
		configs[config].append(run)
		if not by_round.has(round_name):
			by_round[round_name] = {}
		by_round[round_name][config] = run
	var names: Array = configs.keys()
	names.sort()
	for config: String in names:
		var p99s: PackedFloat64Array = PackedFloat64Array()
		var means: PackedFloat64Array = PackedFloat64Array()
		var gpus: PackedFloat64Array = PackedFloat64Array()
		var cpus: PackedFloat64Array = PackedFloat64Array()
		var deltas: PackedStringArray = PackedStringArray()
		for run: Dictionary in configs[config]:
			p99s.append(float(run["p99"]))
			means.append(float(run["mean"]))
			gpus.append(float(run["gpu"]))
			cpus.append(float(run["cpu"]))
			var label: String = str(run["label"]).trim_prefix(prefix)
			var round_name: String = label.substr(label.rfind("_r") + 1)
			var reference: Dictionary = by_round[round_name].get("all", {})
			if not reference.is_empty():
				deltas.append("%s:p99%+.3f/gpu%+.4f/cpu%+.4f" % [round_name,
						float(run["p99"]) - float(reference["p99"]),
						float(run["gpu"]) - float(reference["gpu"]),
						float(run["cpu"]) - float(reference["cpu"])])
		print("CONFIG %s runs=%d p99_median=%.3f mean_median=%.4f gpu_median=%.4f cpu_median=%.4f"
				% [config, p99s.size(), BenchStats.median_of(p99s), BenchStats.median_of(means),
				BenchStats.median_of(gpus), BenchStats.median_of(cpus)]
				+ " vs_all_same_round=%s" % ",".join(deltas))


## BenchRecorder takes a monitor snapshot in the callback of frame i when the time since the start
## of the measured interval (the sum of the frame times up to i) first reaches the next multiple of
## 0.25 s; its cost lands in the frame time of sample i + 1. This line gives the mean frame time of
## the samples at offsets -1..+2 from those samples (minus the run mean), how many of the frames
## above the limit and of the slowest 1 % (the p99 set) are snapshot samples at offset 0, and the
## same share for an offset of 0.125 s (a control: the same count of frames half a period later).
func _snapshot_line(label: String, frame_ms: PackedFloat64Array, frame_mean: float,
		slowest: int) -> String:
	var marks: PackedInt32Array = _period_marks(frame_ms, 250.0, 0.0)
	var control: PackedInt32Array = _period_marks(frame_ms, 250.0, 125.0)
	var excess: PackedStringArray = PackedStringArray()
	for offset: int in [-1, 0, 1, 2]:
		excess.append("%+.3f" % (_mean_at(frame_ms, marks, offset) - frame_mean))
	var order: Array = range(frame_ms.size())
	order.sort_custom(func(a: int, b: int) -> bool: return frame_ms[a] > frame_ms[b])
	var slow_set: Dictionary = {}
	var over: Dictionary = {}
	for k: int in mini(slowest, order.size()):
		slow_set[int(order[k])] = true
	for i: int in frame_ms.size():
		if frame_ms[i] > _limit_ms:
			over[i] = true
	return ("SNAPSHOTS %s marks=%d excess_at[-1,0,+1,+2]=%s over_limit=%d over_limit_at_mark=%d"
			+ " slowest=%d slowest_at_mark=%d slowest_at_control=%d control_excess=%+.3f") % [
				label, marks.size(), ",".join(excess), over.size(), _count_in(marks, over),
				slow_set.size(), _count_in(marks, slow_set), _count_in(control, slow_set),
				_mean_at(frame_ms, control, 0) - frame_mean]


## A run of `--phase02-toggle`: sample k belongs to block floor(k / block_frames), hidden when the
## block is odd. Each hidden block is compared with the mean of the shown blocks before and after it,
## over the samples of a block after the first TOGGLE_SKIP; the line gives the mean difference
## (hidden minus shown) of the render GPU time, the render CPU time and the frame time, each with
## its standard error over the pairs, and the shown and hidden means of the GPU time.
func _toggle_line(label: String, toggle: Dictionary, frame_ms: PackedFloat64Array,
		gpu: PackedFloat64Array, cpu: PackedFloat64Array) -> String:
	var block: int = int(toggle.get("block_frames", 64))
	@warning_ignore("integer_division")
	var blocks: int = frame_ms.size() / block
	var means: Array[PackedFloat64Array] = []
	for series: PackedFloat64Array in [gpu, cpu, frame_ms]:
		var per_block: PackedFloat64Array = PackedFloat64Array()
		for b: int in blocks:
			var total: float = 0.0
			for k: int in range(b * block + TOGGLE_SKIP, (b + 1) * block):
				total += series[k]
			per_block.append(total / float(block - TOGGLE_SKIP))
		means.append(per_block)
	var parts: PackedStringArray = PackedStringArray()
	var shown_gpu: PackedFloat64Array = PackedFloat64Array()
	var hidden_gpu: PackedFloat64Array = PackedFloat64Array()
	for series: int in 3:
		var diffs: PackedFloat64Array = PackedFloat64Array()
		for b: int in range(1, blocks - 1, 2):
			var shown: float = 0.5 * (means[series][b - 1] + means[series][b + 1])
			diffs.append(means[series][b] - shown)
			if series == 0:
				shown_gpu.append(shown)
				hidden_gpu.append(means[series][b])
		var mean: float = _mean(diffs)
		var spread: float = 0.0
		for value: float in diffs:
			spread += (value - mean) * (value - mean)
		var error: float = sqrt(spread / float(maxi(diffs.size() - 1, 1))) / sqrt(
				float(maxi(diffs.size(), 1)))
		parts.append("%s_hidden_minus_shown=%+.4f(se %.4f)" % [["gpu", "cpu", "frame"][series],
				mean, error])
	return "TOGGLE %s parts=%s pairs=%d %s gpu_shown=%.4f gpu_hidden=%.4f" % [label,
			",".join(PackedStringArray(toggle.get("parts", []))), shown_gpu.size(), " ".join(parts),
			_mean(shown_gpu), _mean(hidden_gpu)]


## The samples i + 1 after the first sample i whose running sum of frame times reaches
## `phase_ms` + k * `period_ms` (k = 1, 2, ...).
static func _period_marks(frame_ms: PackedFloat64Array, period_ms: float,
		phase_ms: float) -> PackedInt32Array:
	var marks: PackedInt32Array = PackedInt32Array()
	var elapsed: float = 0.0
	var next: float = period_ms + phase_ms
	for i: int in frame_ms.size():
		elapsed += frame_ms[i]
		if elapsed >= next:
			if i + 1 < frame_ms.size():
				marks.append(i + 1)
			while next <= elapsed:
				next += period_ms
	return marks


static func _count_in(marks: PackedInt32Array, chosen: Dictionary) -> int:
	var found: int = 0
	for mark: int in marks:
		if chosen.has(mark):
			found += 1
	return found


static func _mean(values: PackedFloat64Array) -> float:
	if values.is_empty():
		return 0.0
	var total: float = 0.0
	for value: float in values:
		total += value
	return total / float(values.size())


static func _mean_at(values: PackedFloat64Array, indices: PackedInt32Array, lag: int) -> float:
	var total: float = 0.0
	var used: int = 0
	for i: int in indices:
		var j: int = i + lag
		if j >= 0 and j < values.size():
			total += values[j]
			used += 1
	return total / float(used) if used > 0 else 0.0


static func _correlation(a: PackedFloat64Array, b: PackedFloat64Array, lag: int) -> float:
	var xs: PackedFloat64Array = PackedFloat64Array()
	var ys: PackedFloat64Array = PackedFloat64Array()
	for i: int in a.size():
		var j: int = i + lag
		if j >= 0 and j < b.size():
			xs.append(a[i])
			ys.append(b[j])
	var mx: float = _mean(xs)
	var my: float = _mean(ys)
	var sxy: float = 0.0
	var sxx: float = 0.0
	var syy: float = 0.0
	for k: int in xs.size():
		sxy += (xs[k] - mx) * (ys[k] - my)
		sxx += (xs[k] - mx) * (xs[k] - mx)
		syy += (ys[k] - my) * (ys[k] - my)
	return sxy / sqrt(sxx * syy) if sxx > 0.0 and syy > 0.0 else 0.0
