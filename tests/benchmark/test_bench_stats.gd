extends "res://tests/harness/suite.gd"
## Statistics of the benchmark harness (scripts/benchmark/bench_stats.gd) against fixtures that
## were computed by hand from the definitions of docs/plans/PHASE_00.md section 7.4:
## percentiles by nearest rank on the sorted samples, `sorted[ceil(p * N) - 1]`; 1% low FPS =
## 1000 / mean of the slowest `ceil(0.01 * N)` frame times in ms; hitches strictly above 33 ms
## and 50 ms. The expected numbers below are written out, never computed by the code under test.

const TOLERANCE: float = 0.0000001


func test_twenty_samples_match_the_hand_computed_statistics() -> void:
	# Sorted: 4 ms x10, 5 ms x5, 8 ms x2, 10 ms, 40 ms, 60 ms. Sum 191 ms, N = 20.
	var summary: Dictionary = BenchStats.summarize_frame_times(_twenty_samples())
	check_eq(summary["samples"], 20, "samples")
	_check_number(summary, "mean", 9.55, "191 ms / 20")
	_check_number(summary, "median", 4.0, "rank ceil(0.5 * 20) = 10, the tenth sample")
	_check_number(summary, "p95", 40.0, "rank ceil(0.95 * 20) = 19")
	_check_number(summary, "p99", 60.0, "rank ceil(0.99 * 20) = 20")
	_check_number(summary, "max", 60.0, "largest sample")
	_check_number(summary, "min", 4.0, "smallest sample")
	_check_number(summary, "mean_fps", 104.71, "1000 / 9.55 = 104.712, to two decimals")
	check_eq(summary["one_percent_low_samples"], 1, "ceil(0.01 * 20) slowest samples")
	_check_number(summary, "one_percent_low_fps", 16.67, "1000 / 60 ms = 16.667")
	check_eq(summary["hitches_over_33_ms"], 2, "40 ms and 60 ms")
	check_eq(summary["hitches_over_50_ms"], 1, "60 ms")


func test_two_hundred_samples_match_the_hand_computed_statistics() -> void:
	# 0.1 ms, 0.2 ms, ... 20.0 ms, given in falling order. Sum = 0.1 * 200 * 201 / 2 = 2010 ms.
	var samples: PackedInt64Array = PackedInt64Array()
	for step: int in range(200, 0, -1):
		samples.append(step * 100)
	var summary: Dictionary = BenchStats.summarize_frame_times(samples)
	check_eq(summary["samples"], 200, "samples")
	_check_number(summary, "mean", 10.05, "2010 ms / 200")
	_check_number(summary, "median", 10.0, "rank ceil(0.5 * 200) = 100")
	_check_number(summary, "p95", 19.0, "rank ceil(0.95 * 200) = 190")
	_check_number(summary, "p99", 19.8, "rank ceil(0.99 * 200) = 198")
	_check_number(summary, "max", 20.0, "largest sample")
	_check_number(summary, "min", 0.1, "smallest sample")
	_check_number(summary, "mean_fps", 99.5, "1000 / 10.05 = 99.502")
	check_eq(summary["one_percent_low_samples"], 2, "ceil(0.01 * 200) slowest samples")
	_check_number(summary, "one_percent_low_fps", 50.13, "1000 / ((20.0 + 19.9) / 2) = 50.125")
	check_eq(summary["hitches_over_33_ms"], 0, "no sample above 33 ms")
	check_eq(summary["hitches_over_50_ms"], 0, "no sample above 50 ms")


func test_the_one_percent_low_rounds_the_sample_count_up() -> void:
	# N = 101: 99 samples of 2 ms, one of 4 ms, one of 10 ms. ceil(0.01 * 101) = 2 slowest.
	var samples: PackedInt64Array = PackedInt64Array([10000, 4000])
	for index: int in 99:
		samples.append(2000)
	var summary: Dictionary = BenchStats.summarize_frame_times(samples)
	check_eq(summary["one_percent_low_samples"], 2, "ceil(1.01)")
	_check_number(summary, "one_percent_low_fps", 142.86, "1000 / ((10 + 4) / 2) = 142.857")
	_check_number(summary, "p99", 4.0, "rank ceil(0.99 * 101) = 100: the second largest")
	_check_number(summary, "p95", 2.0, "rank ceil(0.95 * 101) = 96")
	_check_number(summary, "median", 2.0, "rank ceil(0.5 * 101) = 51")
	_check_number(summary, "mean", 2.099, "212 ms / 101 = 2.09901")
	_check_number(summary, "max", 10.0, "largest sample")


func test_a_single_sample_is_every_statistic() -> void:
	var summary: Dictionary = BenchStats.summarize_frame_times(PackedInt64Array([7000]))
	check_eq(summary["samples"], 1, "samples")
	for key: String in ["mean", "median", "p95", "p99", "max", "min"]:
		_check_number(summary, key, 7.0, "the one sample")
	_check_number(summary, "one_percent_low_fps", 142.86, "1000 / 7 = 142.857")
	check_eq(summary["one_percent_low_samples"], 1, "ceil(0.01 * 1)")
	check_eq(summary["hitches_over_33_ms"], 0, "hitches over 33 ms")


func test_no_sample_gives_null_and_not_zero() -> void:
	var summary: Dictionary = BenchStats.summarize_frame_times(PackedInt64Array())
	check_eq(summary["samples"], 0, "samples")
	for key: String in [
		"mean", "median", "p95", "p99", "max", "min", "mean_fps", "one_percent_low_fps",
		"hitches_over_33_ms", "hitches_over_50_ms",
	]:
		check(summary.has(key), "the key %s exists" % key)
		check_null(summary[key], "%s without samples" % key)


func test_a_hitch_is_strictly_above_its_limit() -> void:
	var samples: PackedInt64Array = PackedInt64Array([33000, 33001, 50000, 50001, 1000])
	var summary: Dictionary = BenchStats.summarize_frame_times(samples)
	check_eq(summary["hitches_over_33_ms"], 3, "33.001 ms, 50 ms and 50.001 ms; not 33 ms")
	check_eq(summary["hitches_over_50_ms"], 1, "50.001 ms; not 50 ms")


func test_the_input_is_not_changed() -> void:
	var samples: PackedInt64Array = PackedInt64Array([3000, 1000, 2000])
	BenchStats.summarize_frame_times(samples)
	BenchStats.histogram(samples)
	check_eq(samples, PackedInt64Array([3000, 1000, 2000]), "the caller's samples keep their order")


func test_the_nearest_rank_index_is_ceil_p_n_minus_one() -> void:
	check_eq(BenchStats.nearest_rank_index(20, 500), 9, "median of 20")
	check_eq(BenchStats.nearest_rank_index(20, 950), 18, "p95 of 20")
	check_eq(BenchStats.nearest_rank_index(20, 990), 19, "p99 of 20")
	check_eq(BenchStats.nearest_rank_index(100, 990), 98, "p99 of 100: ceil(99) - 1")
	check_eq(BenchStats.nearest_rank_index(100, 950), 94, "p95 of 100: ceil(95) - 1")
	check_eq(BenchStats.nearest_rank_index(100, 500), 49, "median of 100")
	check_eq(BenchStats.nearest_rank_index(3, 500), 1, "median of 3: ceil(1.5) - 1")
	check_eq(BenchStats.nearest_rank_index(4, 500), 1, "median of 4: the lower middle")
	check_eq(BenchStats.nearest_rank_index(1, 990), 0, "one sample")
	check_eq(BenchStats.nearest_rank_index(13954, 990), 13814, "ceil(13814.46) - 1")
	check_eq(BenchStats.nearest_rank_index(7, 1000), 6, "the maximum")
	check_eq(BenchStats.nearest_rank_index(7, 0), 0, "never below the first sample")


func test_the_slowest_count_is_ceil_of_one_percent() -> void:
	check_eq(BenchStats.slowest_count(0), 0, "no sample")
	check_eq(BenchStats.slowest_count(1), 1, "N = 1")
	check_eq(BenchStats.slowest_count(100), 1, "N = 100")
	check_eq(BenchStats.slowest_count(101), 2, "N = 101")
	check_eq(BenchStats.slowest_count(200), 2, "N = 200")
	check_eq(BenchStats.slowest_count(13954), 140, "N = 13954")


func test_the_histogram_counts_each_sample_once_with_inclusive_upper_bounds() -> void:
	var histogram: Dictionary = BenchStats.histogram(_twenty_samples())
	var bounds: Array = histogram["upper_bounds_ms"]
	var counts: Array = histogram["counts"]
	check_eq(bounds.size(), 12, "bounds")
	check_eq(counts.size(), 13, "bins: one per bound and one for the rest")
	check_near(float(bounds[3]), 4.0, TOLERANCE, "fourth bound")
	check_near(float(bounds[5]), 8.333, TOLERANCE, "the 120 FPS bound")
	check_near(float(bounds[9]), 33.0, TOLERANCE, "the first hitch bound")
	check_near(float(bounds[10]), 50.0, TOLERANCE, "the second hitch bound")
	# 4 ms x10 falls into "at most 4 ms"; 5 ms x5 into "at most 6"; 8 ms x2 into "at most
	# 8.333"; 10 ms into "at most 11.111"; 40 ms into "at most 50"; 60 ms into "at most 100".
	var expected: Array[int] = [0, 0, 0, 10, 5, 2, 1, 0, 0, 0, 1, 1, 0]
	check_eq(counts, expected, "counts per bin")
	var edge: Dictionary = BenchStats.histogram(PackedInt64Array([500, 501, 100000, 100001]))
	var edge_expected: Array[int] = [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1]
	check_eq(edge["counts"], edge_expected, "samples on and just above a bound")
	# The last three bins are the hitches over 33 ms, the last two those over 50 ms.
	check_eq(int(counts[10]) + int(counts[11]) + int(counts[12]), 2, "frames above 33 ms")
	check_eq(int(counts[11]) + int(counts[12]), 1, "frames above 50 ms")


func test_value_series_use_the_same_nearest_rank() -> void:
	var summary: Dictionary = BenchStats.summarize_values(
			PackedFloat64Array([3.0, 1.0, 2.0, 10.0]))
	check_eq(summary["samples"], 4, "samples")
	_check_number(summary, "mean", 4.0, "16 / 4")
	_check_number(summary, "median", 2.0, "rank ceil(0.5 * 4) = 2")
	_check_number(summary, "p95", 10.0, "rank ceil(0.95 * 4) = 4")
	_check_number(summary, "max", 10.0, "largest")
	_check_number(summary, "min", 1.0, "smallest")
	var rounded: Dictionary = BenchStats.summarize_values(PackedFloat64Array([1.4, 2.4]), 1.0)
	_check_number(rounded, "mean", 2.0, "1.9 rounded to whole numbers")
	var empty: Dictionary = BenchStats.summarize_values(PackedFloat64Array())
	check_eq(empty["samples"], 0, "samples of an empty series")
	check_null(empty["mean"], "mean of an empty series")
	check_null(empty["max"], "max of an empty series")


func test_the_median_of_runs_is_a_measured_value() -> void:
	check_near(BenchStats.median_of(PackedFloat64Array([5.0, 1.0, 3.0])), 3.0, TOLERANCE,
			"three runs: the middle one")
	check_near(BenchStats.median_of(PackedFloat64Array([4.0, 1.0, 3.0, 2.0])), 2.0, TOLERANCE,
			"four runs: the lower middle, not the mean of two")
	check_near(BenchStats.median_of(PackedFloat64Array([7.5])), 7.5, TOLERANCE, "one run")


func test_microseconds_become_milliseconds() -> void:
	check_near(BenchStats.usec_to_ms(1234), 1.234, TOLERANCE, "1234 usec")
	check_near(BenchStats.usec_to_ms(8333), 8.333, TOLERANCE, "8333 usec")
	check_near(BenchStats.usec_to_ms(0), 0.0, TOLERANCE, "0 usec")


## Twenty frame times in microseconds, not sorted: 4 ms x10, 5 ms x5, 8 ms x2, 10, 40, 60 ms.
func _twenty_samples() -> PackedInt64Array:
	return PackedInt64Array([
		60000, 4000, 5000, 4000, 8000, 4000, 4000, 5000, 40000, 4000,
		4000, 10000, 5000, 4000, 8000, 4000, 5000, 4000, 5000, 4000,
	])


func _check_number(record: Dictionary, key: String, expected: float, note: String) -> void:
	var value: Variant = record.get(key)
	if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
		fail("%s (%s): %s is not a number" % [key, note, describe(value)])
		return
	check_near(float(value), expected, TOLERANCE, "%s (%s)" % [key, note])
