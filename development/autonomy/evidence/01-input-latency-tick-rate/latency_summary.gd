extends SceneTree
## Evidence script of task 01-input-latency-tick-rate: one line per result file of the latency
## folder (the rows of latency/INDEX.md) and, per action, in how many presses the drawn racer
## changed in the frame of the start tick (lag 0) or a later frame (lag 1, 2+). Reads, writes
## nothing.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd

const FOLDER: String = "res://development/autonomy/evidence/01-input-latency-tick-rate/latency/"


func _initialize() -> void:
	var names: PackedStringArray = DirAccess.get_files_at(FOLDER)
	names.sort()
	for file_name: String in names:
		if file_name.ends_with(".json"):
			_summarize(file_name)
	quit(0)


func _summarize(file_name: String) -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(FOLDER + file_name)) != OK:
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
	for sample: Dictionary in result["samples"]:
		if int(sample["drawn_frame"]) < 0 or int(sample["start_frame"]) < 0:
			continue
		var lag: int = mini(int(sample["drawn_frame"]) - int(sample["start_frame"]), 2)
		var action: String = sample["action"]
		if not lags.has(action):
			lags[action] = [0, 0, 0]
		lags[action][lag] += 1
	var parts: PackedStringArray = PackedStringArray()
	for action: String in lags:
		parts.append("%s=%s" % [action, str(lags[action])])
	print("  LAGS(0,1,2+) %s" % " ".join(parts))
