extends SceneTree
## Evidence script of task 01-input-latency-tick-rate: one line per result file of the latency
## folder (the rows of latency/INDEX.md) and, per action, in how many presses the drawn racer
## changed in the frame of the start tick (lag 0) or a later frame (lag 1, 2+). Where the samples
## hold the interpolation fraction of the start frame, a FRACTION line counts the lane changes
## by lag and by a start frame drawn at fraction exactly 0. Reads, writes nothing.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd
## `-- --folder=trials/` reads the subfolder `latency/trials/` instead.

const FOLDER: String = "res://development/autonomy/evidence/01-input-latency-tick-rate/latency/"


var _markdown: bool = false


func _initialize() -> void:
	var folder: String = FOLDER
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--folder="):
			folder = FOLDER + argument.trim_prefix("--folder=")
		elif argument == "--markdown":
			_markdown = true
		elif argument.begins_with("--pool="):
			_pool(folder, argument.trim_prefix("--pool=").split(","))
			quit(0)
			return
	var names: PackedStringArray = DirAccess.get_files_at(folder)
	names.sort()
	if _markdown:
		print("| File | Build | Ticks/s | Cap | Valid | Presses | p50 ms | p95 ms | p99 ms | Max ms"
				+ " | L2 exceptions | Lost / doubled | L3 (p99 <= 33.3 ms) | Mean FPS |")
		print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
	for file_name: String in names:
		if not file_name.ends_with(".json"):
			continue
		if _markdown:
			_markdown_row(folder, file_name)
		else:
			_summarize(folder, file_name)
	quit(0)


## One row of latency/INDEX.md, read from the file; cost files get their own columns.
func _markdown_row(folder: String, file_name: String) -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(folder + file_name)) != OK:
		print("| `%s` | not JSON |" % file_name)
		return
	var result: Dictionary = parser.data
	var condition: Dictionary = result.get("condition", {})
	var head: String = "| `%s` | %s | %d | %s | %s" % [file_name, condition.get("build"),
			int(condition.get("tick_rate")), _cap_text(int(condition.get("fps_cap"))),
			"yes" if result.get("valid_measurement") else "no: " + "; ".join(
			PackedStringArray(result.get("invalid_reasons", [])))]
	if result.has("cost"):
		var cost: Dictionary = result["cost"]
		print("%s | cost: %d frames | step median %s us, p99 %s us, max %s us | share median %s, p99 %s"
				% [head, int(cost["step_usec"]["samples"]), str(cost["step_usec"]["median"]),
				str(cost["step_usec"]["p99"]), str(cost["step_usec"]["max"]),
				str(cost["step_share_of_frame_at_120"]["median"]),
				str(cost["step_share_of_frame_at_120"]["p99"])]
				+ " | restore+replay median %s us, p99 %s us, max %s us | share median %s, p99 %s"
				% [str(cost["restore_and_replay_usec"]["median"]),
				str(cost["restore_and_replay_usec"]["p99"]),
				str(cost["restore_and_replay_usec"]["max"]),
				str(cost["restore_and_replay_share_of_frame_at_120"]["median"]),
				str(cost["restore_and_replay_share_of_frame_at_120"]["p99"])]
				+ " | wrong replays %d | | | %s |" % [int(cost["wrong_replays"]),
				str(result["frames"]["frame_times_ms"]["mean_fps"])])
		return
	var total: Dictionary = result["breakdown_ms"]["total_with_allowance"]
	var l3: Dictionary = result["l3"]
	print("%s | %d | %s | %s | %s | %s | %d | %d / %d | %s | %s |" % [head, int(total["samples"]),
			str(total["median"]), str(total["p95"]), str(total["p99"]), str(total["max"]),
			(result["l2"]["exceptions"] as Array).size(), int(result["l1"]["lost"]),
			int(result["l1"]["doubled"]),
			("meets" if l3["meets"] else "does not meet") + (" (binding)" if l3["binding"]
			else " (recorded)"), str(result["frames"]["frame_times_ms"]["mean_fps"])])


## `-- --pool=a.json,b.json`: the statistics of `total_with_allowance` over the samples of the
## files together (`LatencyStats`, nearest rank), and the L3 verdict on them.
func _pool(folder: String, names: PackedStringArray) -> void:
	var samples: Array = []
	for file_name: String in names:
		var parser: JSON = JSON.new()
		if parser.parse(FileAccess.get_file_as_string(folder + file_name)) != OK:
			print("POOL %s not JSON" % file_name)
			return
		var result: Dictionary = parser.data
		for sample: Dictionary in result["samples"]:
			# JSON numbers come back as floats; the statistics take whole microseconds.
			var typed: Dictionary = {}
			for key: String in LatencyStats.REQUIRED_KEYS:
				typed[key] = int(sample.get(key, LatencyStats.NOT_OBSERVED))
			samples.append(typed)
	var summary: Dictionary = LatencyStats.summarize_usec(LatencyStats.stage_values(samples,
			"total_with_allowance"))
	print("POOL files=%s %s l3_meets=%s" % [",".join(names), str(summary),
			str(LatencyStats.meets_l3(summary))])


static func _cap_text(cap: int) -> String:
	return "uncapped" if cap == 0 else str(cap)


## One EXC line per L2 exception of a latency result: the sample's action, its ticks, the racer's
## mode and recovery when the edge tick began (where the file records them) and the notes.
func _print_exceptions(result: Dictionary) -> void:
	var by_index: Dictionary = {}
	for sample: Dictionary in result["samples"]:
		by_index[int(sample["index"])] = sample
	for exception: Dictionary in result["l2"]["exceptions"]:
		var sample: Dictionary = by_index.get(int(exception["index"]), {})
		print("  EXC index=%d action=%s race=%s next_tick=%s edge_tick=%s start_tick=%s"
				% [int(exception["index"]), str(sample.get("action", "?")),
				str(sample.get("race", "?")), str(sample.get("next_tick", "?")),
				str(sample.get("edge_tick", "?")), str(sample.get("start_tick", "?"))]
				+ " mode_at_edge=%s recovery_at_edge=%s reason=\"%s\" notes=%s"
				% [str(sample.get("mode_at_edge", "<not recorded>")),
				str(sample.get("recovery_at_edge", "<not recorded>")), str(exception["reason"]),
				str(exception.get("notes", []))])
	var times: Dictionary = result["frames"]["frame_times_ms"]
	print("  FRAMES samples=%s max_ms=%s hitches_over_33_ms=%s hitches_over_50_ms=%s ticks_per_frame=%s"
			% [str(times.get("samples")), str(times.get("max")), str(times.get("hitches_over_33_ms")),
			str(times.get("hitches_over_50_ms")), str(result["frames"].get("ticks_per_frame"))])
	var coverage: Dictionary = result.get("phase_coverage", {})
	print("  PHASE frame_phase_tenths=%s tick_phase_tenths=%s" % [
			str(coverage.get("frame_phase_tenths")), str(coverage.get("tick_phase_tenths"))])
	var l1: Dictionary = result["l1"]
	print("  L1 injected=%s lost=%s doubled=%s stray_arrivals=%s; L2 presses=%s kept=%s exceptions=%d"
			% [str(l1.get("presses_injected")), str(l1.get("lost")), str(l1.get("doubled")),
			str(l1.get("stray_arrivals")), str(result["l2"].get("presses")),
			str(result["l2"].get("kept")), (result["l2"]["exceptions"] as Array).size()])


func _summarize(folder: String, file_name: String) -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(folder + file_name)) != OK:
		print("SUMMARY %s not JSON" % file_name)
		return
	var result: Dictionary = parser.data
	var condition: Dictionary = result.get("condition", {})
	var line: String = "SUMMARY %s build=%s mode=%s tps=%s cap=%s valid=%s" % [file_name,
			condition.get("build"), condition.get("mode"), str(condition.get("tick_rate")),
			str(condition.get("fps_cap")), str(result.get("valid_measurement"))]
	if result.has("cost"):
		var cost: Dictionary = result["cost"]
		line += " step_us=%s/%s/%s replay_us=%s/%s/%s share_step=%s share_replay=%s wrong=%s" % [
				str(cost["step_usec"]["median"]), str(cost["step_usec"]["p99"]),
				str(cost["step_usec"]["max"]), str(cost["restore_and_replay_usec"]["median"]),
				str(cost["restore_and_replay_usec"]["p99"]),
				str(cost["restore_and_replay_usec"]["max"]),
				str(cost["step_share_of_frame_at_120"]),
				str(cost["restore_and_replay_share_of_frame_at_120"]), str(cost["wrong_replays"])]
		print(line)
		return
	var total: Dictionary = result["breakdown_ms"]["total_with_allowance"]
	line += " n=%s p50=%s p95=%s p99=%s max=%s l2_exc=%d lost=%s doubled=%s fps=%s" % [
			str(total["samples"]), str(total["median"]), str(total["p95"]), str(total["p99"]),
			str(total["max"]), (result["l2"]["exceptions"] as Array).size(),
			str(result["l1"]["lost"]), str(result["l1"]["doubled"]),
			str(result["frames"]["frame_times_ms"]["mean_fps"])]
	print(line)
	var lags: Dictionary = {}
	# Lane changes: [lag 0, lag 1, lag 2+] for a start frame at fraction 0 and above 0.
	var lane_lags: Dictionary = {"zero": [0, 0, 0], "above": [0, 0, 0]}
	var with_fraction: bool = false
	for sample: Dictionary in result["samples"]:
		if int(sample["drawn_frame"]) < 0 or int(sample["start_frame"]) < 0:
			continue
		var lag: int = mini(int(sample["drawn_frame"]) - int(sample["start_frame"]), 2)
		var action: String = sample["action"]
		if not lags.has(action):
			lags[action] = [0, 0, 0]
		lags[action][lag] += 1
		if sample.has("start_fraction") and action.begins_with("lane_"):
			with_fraction = true
			var fraction: float = sample["start_fraction"]
			lane_lags["zero" if fraction == 0.0 else "above"][lag] += 1
	var parts: PackedStringArray = PackedStringArray()
	for action: String in lags:
		parts.append("%s=%s" % [action, str(lags[action])])
	print("  LAGS(0,1,2+) %s" % " ".join(parts))
	_print_exceptions(result)
	if with_fraction:
		var frames: Dictionary = result["frames"]
		print("  FRACTION lane start_fraction==0 lags=%s start_fraction>0 lags=%s race_frames=%s at_zero=%s"
				% [str(lane_lags["zero"]), str(lane_lags["above"]),
				str(frames.get("race_frames_drawn")), str(frames.get("race_frames_at_fraction_zero"))])
		if frames.has("process_delta"):
			var deltas: Dictionary = frames["process_delta"]
			print("  DELTA frames=%s distinct=%s most_frequent=%s" % [str(deltas["frames"]),
					str(deltas["distinct"]), str(deltas["most_frequent"])])
