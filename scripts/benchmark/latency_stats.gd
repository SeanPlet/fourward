class_name LatencyStats
extends RefCounted
## Statistics of the latency instrument (docs/BENCHMARKING.md section 15; docs/plans/PHASE_01.md
## section 4.2). Pure functions on the samples of a run: no engine state.
##
## One sample is one injected press, a Dictionary with whole microseconds of a steady clock
## (`Time.get_ticks_usec()`) and tick and frame numbers:
##   inject_usec        just before `Input.parse_input_event`
##   receive_usec       when the event reached the game (`_input`), in frame `receive_frame`;
##                      `next_tick` is the tick that the next step simulates at that moment
##   edge_tick          the tick whose `InputFrame` carried the edge; `edge_step_usec` is the end
##                      of its step
##   start_tick         the tick in which the lane change, jump or slide started
##   drawn_usec         end of drawing (`RenderingServer.frame_post_draw`) of the first frame in
##                      which the drawn racer differs from the frame before the press
##   allowance_usec     added to the total where the injection cannot be spread over the frame
##                      phase (plan section 4.2); 0 otherwise
## A value that was not observed is -1. Statistics use the nearest rank of docs/BENCHMARKING.md
## section 3.2 (`BenchStats.nearest_rank_index`) and are stored in milliseconds.

## Plan section 4.2: p99 of the total, with the allowance where it applies, at most this.
const L3_TARGET_MS: float = 33.3
const NOT_OBSERVED: int = -1
## The stages of the breakdown, each the difference of two times of a sample.
const STAGES: PackedStringArray = [
	"inject_to_receive", "receive_to_step", "step_to_drawn", "total", "total_with_allowance",
]
const REQUIRED_KEYS: PackedStringArray = [
	"inject_usec", "receive_usec", "next_tick", "edge_tick", "edge_step_usec", "start_tick",
	"drawn_usec", "allowance_usec",
]


## Mean, median, p95, p99, max and min of whole microseconds, in milliseconds. Without values
## every statistic is null.
static func summarize_usec(values: PackedInt64Array) -> Dictionary:
	var count: int = values.size()
	var summary: Dictionary = {
		"samples": count, "mean": null, "median": null, "p95": null, "p99": null, "max": null,
		"min": null,
	}
	if count == 0:
		return summary
	var sorted: PackedInt64Array = values.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	summary["mean"] = snappedf(float(total) / float(count) / 1000.0, BenchStats.MS_STEP)
	summary["median"] = BenchStats.usec_to_ms(sorted[BenchStats.nearest_rank_index(count, 500)])
	summary["p95"] = BenchStats.usec_to_ms(sorted[BenchStats.nearest_rank_index(count, 950)])
	summary["p99"] = BenchStats.usec_to_ms(sorted[BenchStats.nearest_rank_index(count, 990)])
	summary["max"] = BenchStats.usec_to_ms(sorted[count - 1])
	summary["min"] = BenchStats.usec_to_ms(sorted[0])
	return summary


## The value of one stage of a sample in microseconds, or `NOT_OBSERVED`.
static func stage_usec(sample: Dictionary, stage: String) -> int:
	if not is_complete(sample):
		return NOT_OBSERVED
	var inject: int = sample["inject_usec"]
	var receive: int = sample["receive_usec"]
	var step: int = sample["edge_step_usec"]
	var drawn: int = sample["drawn_usec"]
	match stage:
		"inject_to_receive":
			return receive - inject
		"receive_to_step":
			return step - receive
		"step_to_drawn":
			return drawn - step
		"total":
			return drawn - inject
		"total_with_allowance":
			return drawn - inject + int(sample["allowance_usec"])
	return NOT_OBSERVED


## True if every time and tick of the sample was observed.
static func is_complete(sample: Dictionary) -> bool:
	for key: String in REQUIRED_KEYS:
		if not sample.has(key) or typeof(sample[key]) != TYPE_INT:
			return false
		if key != "allowance_usec" and int(sample[key]) == NOT_OBSERVED:
			return false
	return true


## The values of one stage over the complete samples.
static func stage_values(samples: Array, stage: String) -> PackedInt64Array:
	var values: PackedInt64Array = PackedInt64Array()
	for sample: Dictionary in samples:
		var value: int = stage_usec(sample, stage)
		if value != NOT_OBSERVED:
			values.append(value)
	return values


## The summary of every stage of `STAGES`, by stage.
static func breakdown(samples: Array) -> Dictionary:
	var result: Dictionary = {}
	for stage: String in STAGES:
		result[stage] = summarize_usec(stage_values(samples, stage))
	return result


## Why a sample breaks L2 of plan section 4.2, or "" when it keeps it: the edge is in the
## `InputFrame` of the first tick stepped after the event reached the game, and the action
## starts in that tick.
static func l2_problem(sample: Dictionary) -> String:
	for key: String in ["next_tick", "edge_tick", "start_tick"]:
		if not sample.has(key) or typeof(sample[key]) != TYPE_INT:
			return "%s missing" % key
	var next_tick: int = sample["next_tick"]
	var edge_tick: int = sample["edge_tick"]
	var start_tick: int = sample["start_tick"]
	if edge_tick == NOT_OBSERVED:
		return "no InputFrame carried the edge"
	if edge_tick != next_tick:
		return "edge in tick %d, the first tick after the event was %d" % [edge_tick, next_tick]
	if start_tick == NOT_OBSERVED:
		return "the action did not start"
	if start_tick != edge_tick:
		return "action started in tick %d, edge in tick %d" % [start_tick, edge_tick]
	return ""


## Every sample that breaks L2, as {index, reason}.
static func l2_exceptions(samples: Array) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for index: int in samples.size():
		var sample: Dictionary = samples[index]
		var reason: String = l2_problem(sample)
		if reason != "":
			found.append({"index": int(sample.get("index", index)), "reason": reason})
	return found


## The L3 verdict on a summary of `total_with_allowance`: p99 at most `L3_TARGET_MS`. Null p99
## (no complete sample) is a fail.
static func meets_l3(summary: Dictionary) -> bool:
	var p99: Variant = summary.get("p99")
	return p99 != null and float(p99) <= L3_TARGET_MS
