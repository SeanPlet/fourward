extends SceneTree
## Reviewer script of REV-01-input-latency-tick-rate. Reads the result files of task
## 01-input-latency-tick-rate and recomputes from the raw samples, without the classes of the
## instrument: nearest-rank statistics of the total, L1, L2 (strict and as listed), timing order,
## phase coverage, delay spread, lag of the drawn frame, and the cost shares. Writes only its own
## output file inside the reviewer's evidence folder (line by line, flushed).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-input-latency-tick-rate/verify_latency.gd

const SOURCE: String = "res://development/autonomy/evidence/01-input-latency-tick-rate/latency/"
const OUT: String = "res://development/autonomy/evidence/REV-01-input-latency-tick-rate/verify_output.txt"
const TARGET_MS: float = 33.3

var _out: FileAccess = null
var _totals_by_file: Dictionary = {}
var _sum_attempted: int = 0
var _sum_exceptions: int = 0


func _initialize() -> void:
	_out = FileAccess.open(OUT, FileAccess.WRITE)
	var names: PackedStringArray = DirAccess.get_files_at(SOURCE)
	names.sort()
	for file_name: String in names:
		if file_name.ends_with(".json"):
			_check(SOURCE, file_name)
	var trials: PackedStringArray = DirAccess.get_files_at(SOURCE + "trials/")
	trials.sort()
	for file_name: String in trials:
		if file_name.ends_with(".json"):
			_check(SOURCE + "trials/", file_name)
	_pool("60", "export_60tps_cap120.json", "export_60tps_cap120_r2.json")
	_pool("120", "export_120tps_cap120.json", "export_120tps_cap120_r2.json")
	_emit("ALL_LATENCY_FILES attempted=%d l2_exceptions=%d" % [_sum_attempted, _sum_exceptions])
	_out.close()
	quit(0)


func _pool(rate: String, first: String, second: String) -> void:
	var pooled: PackedInt64Array = PackedInt64Array()
	for file_name: String in [first, second]:
		if _totals_by_file.has(file_name):
			var values: PackedInt64Array = _totals_by_file[file_name]
			pooled.append_array(values)
	_emit("POOL tps=%s files=%s,%s %s" % [rate, first, second, _stats_text(pooled)])


func _emit(line: String) -> void:
	print(line)
	_out.store_line(line)
	_out.flush()


static func _rank_index(count: int, per_mille: int) -> int:
	var rank: int = ceili(float(per_mille) * float(count) / 1000.0 - 0.0000001)
	return clampi(rank, 1, count) - 1


static func _stats_text(values: PackedInt64Array) -> String:
	if values.is_empty():
		return "n=0"
	var sorted: PackedInt64Array = values.duplicate()
	sorted.sort()
	var count: int = sorted.size()
	var over: int = 0
	for value: int in sorted:
		over += 1 if float(value) / 1000.0 > TARGET_MS else 0
	var p99: float = float(sorted[_rank_index(count, 990)]) / 1000.0
	return "n=%d p50=%.3f p95=%.3f p99=%.3f max=%.3f min=%.3f over_33.3=%d l3_meets=%s" % [count,
			float(sorted[_rank_index(count, 500)]) / 1000.0,
			float(sorted[_rank_index(count, 950)]) / 1000.0, p99,
			float(sorted[count - 1]) / 1000.0, float(sorted[0]) / 1000.0, over,
			str(p99 <= TARGET_MS)]


static func _int(sample: Dictionary, key: String) -> int:
	var value: Variant = sample.get(key, -1)
	if value == null:
		return -1
	return int(value)


func _check(folder: String, file_name: String) -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(folder + file_name)) != OK:
		_emit("FILE %s not JSON" % file_name)
		return
	var result: Dictionary = parser.data
	var condition: Dictionary = result.get("condition", {})
	var context: Dictionary = result.get("context", {})
	var run: Dictionary = result.get("run", {})
	var missing: PackedStringArray = PackedStringArray()
	for key: String in ["build", "mode", "tick_rate", "fps_cap", "viewport", "vsync", "seed",
			"injections", "inject"]:
		if not condition.has(key):
			missing.append(key)
	_emit(("FILE %s valid=%s reasons=%s build=%s mode=%s tps=%s cap=%s viewport=%s"
			+ " vsync=%s inject=%s seed=%s injections=%s engine_build_type=%s is_debug=%s"
			+ " engine=%s started_utc=%s seconds=%s focus_losses=%s missing=%s") % [
			file_name, str(result.get("valid_measurement")),
			str(result.get("invalid_reasons")), str(condition.get("build")),
			str(condition.get("mode")), str(condition.get("tick_rate")),
			str(condition.get("fps_cap")), str(condition.get("viewport")),
			str(condition.get("vsync")), str(condition.get("inject")), str(condition.get("seed")),
			str(condition.get("injections")), str(context.get("engine_build_type")),
			str(context.get("is_debug_build")), str(context.get("engine_version")),
			str(run.get("started_utc")), str(run.get("seconds")), str(run.get("focus_losses")),
			str(missing)])
	if result.has("cost"):
		_check_cost(result)
		return
	if not result.has("samples"):
		_emit("  NO_SAMPLES")
		return
	_check_latency(file_name, result, condition)


func _check_cost(result: Dictionary) -> void:
	var cost: Dictionary = result["cost"]
	var rate: float = float(result["condition"]["tick_rate"])
	var frame_usec: float = 1000000.0 / 120.0
	var per_frame: float = rate / 120.0
	var step: Dictionary = cost["step_usec"]
	var replay: Dictionary = cost["restore_and_replay_usec"]
	_emit(("  COST step median=%s p99=%s max=%s n=%s share median=%.4f p99=%.4f max=%.4f"
			+ " | replay median=%s p99=%s max=%s n=%s share median=%.4f p99=%.4f max=%.4f"
			+ " wrong=%s replay_ticks=%s racers=%s") % [
			str(step["median"]), str(step["p99"]), str(step["max"]), str(step["samples"]),
			float(step["median"]) * per_frame / frame_usec,
			float(step["p99"]) * per_frame / frame_usec,
			float(step["max"]) * per_frame / frame_usec,
			str(replay["median"]), str(replay["p99"]), str(replay["max"]),
			str(replay["samples"]), float(replay["median"]) / frame_usec,
			float(replay["p99"]) / frame_usec, float(replay["max"]) / frame_usec,
			str(cost["wrong_replays"]), str(cost["replay_ticks"]), str(cost["racers"])])
	var stored_step: Dictionary = cost["step_share_of_frame_at_120"]
	var stored_replay: Dictionary = cost["restore_and_replay_share_of_frame_at_120"]
	_emit("  COST_STORED step_share median=%s p99=%s max=%s replay_share median=%s p99=%s max=%s"
			% [str(stored_step["median"]), str(stored_step["p99"]), str(stored_step["max"]),
			str(stored_replay["median"]), str(stored_replay["p99"]), str(stored_replay["max"])])


func _check_latency(file_name: String, result: Dictionary, condition: Dictionary) -> void:
	var samples: Array = result["samples"]
	var rate: int = int(condition["tick_rate"])
	var cap: int = int(condition["fps_cap"])
	var tick_usec: int = roundi(1000000.0 / float(rate))
	var cap_usec: int = 0 if cap <= 0 else roundi(1000000.0 / float(cap))
	var span: int = 2 * maxi(tick_usec, cap_usec)
	var totals: PackedInt64Array = PackedInt64Array()
	var complete: int = 0
	var never_injected: int = 0
	var lost: int = 0
	var doubled: int = 0
	var order_errors: int = 0
	var nonzero_allowance: int = 0
	var delay_max: int = 0
	var late_inject_max: int = 0
	var frame_bins: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	var tick_bins: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	var lag_text: PackedStringArray = PackedStringArray()
	var lag_counts: Dictionary = {}
	var max_by_action: Dictionary = {}
	var edge_same_frame: int = 0
	var edge_later_frame: int = 0
	var exceptions: PackedStringArray = PackedStringArray()
	var strict_ok: int = 0
	for sample: Dictionary in samples:
		var inject: int = _int(sample, "inject_usec")
		var receive: int = _int(sample, "receive_usec")
		var edge_step: int = _int(sample, "edge_step_usec")
		var drawn: int = _int(sample, "drawn_usec")
		var next_tick: int = _int(sample, "next_tick")
		var edge_tick: int = _int(sample, "edge_tick")
		var start_tick: int = _int(sample, "start_tick")
		var allowance: int = _int(sample, "allowance_usec")
		var edges: int = _int(sample, "edges")
		var action: String = str(sample.get("action", "?"))
		var delay: int = _int(sample, "delay_usec")
		delay_max = maxi(delay_max, delay)
		if allowance != 0:
			nonzero_allowance += 1
		if inject == -1:
			never_injected += 1
		else:
			lost += 1 if edges == 0 else 0
			doubled += 1 if edges > 1 else 0
			var scheduled: int = _int(sample, "scheduled_usec")
			if scheduled >= 0 and delay >= 0:
				late_inject_max = maxi(late_inject_max, inject - (scheduled + delay))
		var problem: String = ""
		if edge_tick == -1:
			problem = "no edge"
		elif edge_tick != next_tick:
			problem = "edge %d != next %d" % [edge_tick, next_tick]
		elif start_tick == -1:
			problem = "did not start"
		elif start_tick != edge_tick:
			problem = "start %d != edge %d" % [start_tick, edge_tick]
		if problem == "":
			strict_ok += 1
		else:
			exceptions.append("idx=%d action=%s %s edge_tick=%d mode=%s recovery=%s notes=%s" % [
					_int(sample, "index"), action, problem, edge_tick,
					str(sample.get("mode_at_edge", "<none>")),
					str(sample.get("recovery_at_edge", "<none>")), str(sample.get("notes", []))])
		var is_complete: bool = (inject != -1 and receive != -1 and edge_step != -1
				and drawn != -1 and next_tick != -1 and edge_tick != -1 and start_tick != -1)
		if not is_complete:
			continue
		complete += 1
		if not (inject <= receive and receive <= edge_step and edge_step <= drawn):
			order_errors += 1
		var receive_frame: int = _int(sample, "receive_frame")
		var edge_frame: int = _int(sample, "edge_frame")
		var start_frame: int = _int(sample, "start_frame")
		var drawn_frame: int = _int(sample, "drawn_frame")
		if not (receive_frame <= edge_frame and edge_frame <= start_frame
				and start_frame <= drawn_frame):
			order_errors += 1
		if edge_frame == receive_frame:
			edge_same_frame += 1
		else:
			edge_later_frame += 1
		var total: int = drawn - inject + allowance
		totals.append(total)
		max_by_action[action] = maxi(int(max_by_action.get(action, 0)), total)
		var lag: int = mini(drawn_frame - start_frame, 2)
		var lag_key: String = "%s:%d" % [action, lag]
		lag_counts[lag_key] = int(lag_counts.get(lag_key, 0)) + 1
		var frame_phase: float = float(sample.get("frame_phase", -1.0))
		var tick_phase: float = float(sample.get("tick_phase", -1.0))
		if frame_phase >= 0.0:
			frame_bins[clampi(floori(frame_phase * 10.0), 0, 9)] += 1
		if tick_phase >= 0.0:
			tick_bins[clampi(floori(tick_phase * 10.0), 0, 9)] += 1
	_totals_by_file[file_name] = totals
	var stored: Dictionary = result["breakdown_ms"]["total_with_allowance"]
	_emit("  RECOMPUTED %s" % _stats_text(totals))
	_emit("  STORED n=%s p50=%s p95=%s p99=%s max=%s" % [str(stored["samples"]),
			str(stored["median"]), str(stored["p95"]), str(stored["p99"]), str(stored["max"])])
	_emit(("  L1 attempted=%d never_injected=%d lost=%d doubled=%d (stored lost=%s doubled=%s"
			+ " stray=%s) complete=%d") % [samples.size(), never_injected, lost, doubled,
			str(result["l1"]["lost"]), str(result["l1"]["doubled"]),
			str(result["l1"]["stray_arrivals"]), complete])
	_emit("  L2 strict_ok=%d exceptions=%d (stored %d)" % [strict_ok, exceptions.size(),
			(result["l2"]["exceptions"] as Array).size()])
	for line: String in exceptions:
		_emit("    EXC %s" % line)
	_emit(("  ORDER errors=%d allowance_nonzero=%d delay_max=%d span=%d late_inject_max_us=%d"
			+ " edge_in_receive_frame=%d edge_in_later_frame=%d") % [order_errors,
			nonzero_allowance, delay_max, span, late_inject_max, edge_same_frame,
			edge_later_frame])
	_emit("  PHASE complete-sample frame_tenths=%s tick_tenths=%s" % [str(Array(frame_bins)),
			str(Array(tick_bins))])
	var keys: Array = lag_counts.keys()
	keys.sort()
	for key: Variant in keys:
		lag_text.append("%s=%d" % [str(key), int(lag_counts[key])])
	var max_text: PackedStringArray = PackedStringArray()
	for action: Variant in max_by_action:
		max_text.append("%s=%.3f" % [str(action), float(max_by_action[action]) / 1000.0])
	_emit("  LAGS %s | MAX_MS %s" % [" ".join(lag_text), " ".join(max_text)])
	if not file_name.begins_with("trial"):
		_sum_attempted += samples.size()
		_sum_exceptions += exceptions.size()
