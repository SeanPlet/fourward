extends "res://tests/harness/suite.gd"
## Statistics of the latency instrument (scripts/benchmark/latency_stats.gd) against fixtures
## computed by hand from docs/BENCHMARKING.md section 3.2 (nearest rank, `sorted[ceil(p*N)-1]`).
## The expected numbers are written out, never computed by the code under test.

const TOLERANCE: float = 0.0000001


func _sample(index: int, inject: int, receive: int, step: int, drawn: int,
		allowance: int = 0) -> Dictionary:
	return {
		"index": index, "inject_usec": inject, "receive_usec": receive, "next_tick": 10,
		"edge_tick": 10, "edge_step_usec": step, "start_tick": 10, "drawn_usec": drawn,
		"allowance_usec": allowance,
	}


func test_ten_totals_match_the_hand_computed_statistics() -> void:
	# Totals 4, 4, 4, 4, 5, 5, 5, 6, 8 and 40 ms, given out of order. Sum 85 ms, N = 10.
	var values: PackedInt64Array = PackedInt64Array([5000, 40000, 4000, 6000, 4000, 5000,
			8000, 4000, 5000, 4000])
	var summary: Dictionary = LatencyStats.summarize_usec(values)
	check_eq(summary["samples"], 10, "samples")
	check_near(summary["mean"], 8.5, TOLERANCE, "85 ms / 10")
	check_near(summary["median"], 5.0, TOLERANCE, "rank ceil(0.5 * 10) = 5")
	check_near(summary["p95"], 40.0, TOLERANCE, "rank ceil(0.95 * 10) = 10")
	check_near(summary["p99"], 40.0, TOLERANCE, "rank ceil(0.99 * 10) = 10")
	check_near(summary["max"], 40.0, TOLERANCE, "largest")
	check_near(summary["min"], 4.0, TOLERANCE, "smallest")


func test_three_hundred_totals_give_the_p99_of_rank_297() -> void:
	# 1, 2, ... 300 ms: p99 is rank ceil(0.99 * 300) = 297, p95 rank 285, the median rank 150.
	var values: PackedInt64Array = PackedInt64Array()
	for step: int in range(300, 0, -1):
		values.append(step * 1000)
	var summary: Dictionary = LatencyStats.summarize_usec(values)
	check_near(summary["p99"], 297.0, TOLERANCE, "rank 297")
	check_near(summary["p95"], 285.0, TOLERANCE, "rank 285")
	check_near(summary["median"], 150.0, TOLERANCE, "rank 150")
	check_near(summary["mean"], 150.5, TOLERANCE, "45150 ms / 300")


func test_without_values_every_statistic_is_null() -> void:
	var summary: Dictionary = LatencyStats.summarize_usec(PackedInt64Array())
	check_eq(summary["samples"], 0, "no sample")
	for key: String in ["mean", "median", "p95", "p99", "max", "min"]:
		check_null(summary[key], key)
	check(not LatencyStats.meets_l3(summary), "no sample is no pass")


func test_the_stages_are_differences_of_the_times_of_a_sample() -> void:
	var sample: Dictionary = _sample(0, 1000, 3500, 4200, 12000, 8333)
	check_eq(LatencyStats.stage_usec(sample, "inject_to_receive"), 2500, "3500 - 1000")
	check_eq(LatencyStats.stage_usec(sample, "receive_to_step"), 700, "4200 - 3500")
	check_eq(LatencyStats.stage_usec(sample, "step_to_drawn"), 7800, "12000 - 4200")
	check_eq(LatencyStats.stage_usec(sample, "total"), 11000, "12000 - 1000")
	check_eq(LatencyStats.stage_usec(sample, "total_with_allowance"), 19333, "11000 + 8333")
	var breakdown: Dictionary = LatencyStats.breakdown([sample, _sample(1, 0, 1000, 2000, 5000)])
	check_eq(breakdown.keys().size(), LatencyStats.STAGES.size(), "one summary per stage")
	check_near(breakdown["total"]["max"], 11.0, TOLERANCE, "the larger total")
	check_near(breakdown["total"]["min"], 5.0, TOLERANCE, "the smaller total")


func test_an_incomplete_sample_enters_no_statistic() -> void:
	var missing: Dictionary = _sample(0, 1000, 2000, 3000, LatencyStats.NOT_OBSERVED)
	check(not LatencyStats.is_complete(missing), "the drawn frame was not observed")
	check_eq(LatencyStats.stage_usec(missing, "total"), LatencyStats.NOT_OBSERVED, "no total")
	var values: PackedInt64Array = LatencyStats.stage_values(
			[missing, _sample(1, 0, 1000, 2000, 5000)], "total")
	check_eq(values.size(), 1, "only the complete sample")


func test_l2_is_kept_only_by_the_first_tick_and_a_start_in_it() -> void:
	var kept: Dictionary = _sample(0, 0, 1, 2, 3)
	check_eq(LatencyStats.l2_problem(kept), "", "edge and start in the first tick")
	var late: Dictionary = kept.duplicate()
	late["edge_tick"] = 11
	late["start_tick"] = 11
	check_contains(LatencyStats.l2_problem(late), "edge in tick 11, the first tick after", "late")
	var unstarted: Dictionary = kept.duplicate()
	unstarted["start_tick"] = LatencyStats.NOT_OBSERVED
	check_contains(LatencyStats.l2_problem(unstarted), "did not start", "no start")
	var lost: Dictionary = kept.duplicate()
	lost["edge_tick"] = LatencyStats.NOT_OBSERVED
	check_contains(LatencyStats.l2_problem(lost), "no InputFrame carried the edge", "lost")
	var exceptions: Array[Dictionary] = LatencyStats.l2_exceptions([kept, late, unstarted])
	check_eq(exceptions.size(), 2, "two exceptions")
	check_eq(exceptions[0]["index"], 0, "the index of the sample is kept")


func test_l3_compares_the_p99_with_33_3_ms_inclusive() -> void:
	check_eq(LatencyStats.L3_TARGET_MS, 33.3, "the target of plan section 4.2 is not changed")
	check(LatencyStats.meets_l3({"p99": 33.3}), "equal to the target passes")
	check(not LatencyStats.meets_l3({"p99": 33.3001}), "above it fails")
	check(LatencyStats.meets_l3({"p99": 12.0}), "below it passes")
