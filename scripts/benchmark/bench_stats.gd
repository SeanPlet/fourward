class_name BenchStats
extends RefCounted
## Statistics of the benchmark harness (docs/BENCHMARKING.md section 3; the definitions are those
## of docs/plans/PHASE_00.md section 7.4). Pure functions on sample arrays: no engine state.
##
## Frame times are whole microseconds (differences of `Time.get_ticks_usec()`); results are in
## milliseconds. Percentiles use the nearest rank on the sorted samples: `sorted[ceil(p * N) - 1]`.
## The rank is computed with whole numbers (p in thousandths), so that no rounding of `p * N` can
## shift it by one.

## A frame is a hitch when it is longer than these limits (strictly above).
const HITCH_33_USEC: int = 33000
const HITCH_50_USEC: int = 50000
## Inclusive upper bounds of the histogram bins in microseconds. One more bin holds the rest.
## The last three bins together are the hitches over 33 ms, the last two those over 50 ms.
const HISTOGRAM_BOUNDS_USEC: PackedInt64Array = [
	500, 1000, 2000, 4000, 6000, 8333, 11111, 16667, 25000, 33000, 50000, 100000,
]
const MS_STEP: float = 0.0001
const FPS_STEP: float = 0.01


## Index of the nearest-rank percentile in a sorted array of `count` samples (count >= 1).
## `per_mille` is the percentile in thousandths: 500 is the median, 990 the 99th percentile.
static func nearest_rank_index(count: int, per_mille: int) -> int:
	@warning_ignore("integer_division")
	var rank: int = (per_mille * count + 999) / 1000
	return clampi(rank, 1, count) - 1


## Size of the slowest one percent: ceil(0.01 * N).
static func slowest_count(count: int) -> int:
	@warning_ignore("integer_division")
	var slowest: int = (count + 99) / 100
	return slowest


## Mean, median, p95, p99, max and min in milliseconds, the 1% low FPS and the hitch counts.
## 1% low FPS = 1000 / (mean of the slowest ceil(0.01 * N) frame times in ms).
## Without samples every statistic is null.
static func summarize_frame_times(frame_times_usec: PackedInt64Array) -> Dictionary:
	var count: int = frame_times_usec.size()
	var summary: Dictionary = {
		"samples": count, "mean": null, "median": null, "p95": null, "p99": null,
		"max": null, "min": null, "mean_fps": null, "one_percent_low_fps": null,
		"one_percent_low_samples": 0, "hitches_over_33_ms": null, "hitches_over_50_ms": null,
	}
	if count == 0:
		return summary
	var sorted: PackedInt64Array = frame_times_usec.duplicate()
	sorted.sort()
	var total: int = 0
	var over_33: int = 0
	var over_50: int = 0
	for value: int in sorted:
		total += value
		if value > HITCH_33_USEC:
			over_33 += 1
		if value > HITCH_50_USEC:
			over_50 += 1
	var slowest: int = slowest_count(count)
	var slowest_total: int = 0
	for index: int in range(count - slowest, count):
		slowest_total += sorted[index]
	var mean_usec: float = float(total) / float(count)
	var slowest_mean_usec: float = float(slowest_total) / float(slowest)
	summary["mean"] = snappedf(mean_usec / 1000.0, MS_STEP)
	summary["median"] = usec_to_ms(sorted[nearest_rank_index(count, 500)])
	summary["p95"] = usec_to_ms(sorted[nearest_rank_index(count, 950)])
	summary["p99"] = usec_to_ms(sorted[nearest_rank_index(count, 990)])
	summary["max"] = usec_to_ms(sorted[count - 1])
	summary["min"] = usec_to_ms(sorted[0])
	if mean_usec > 0.0:
		summary["mean_fps"] = snappedf(1000000.0 / mean_usec, FPS_STEP)
	if slowest_mean_usec > 0.0:
		summary["one_percent_low_fps"] = snappedf(1000000.0 / slowest_mean_usec, FPS_STEP)
	summary["one_percent_low_samples"] = slowest
	summary["hitches_over_33_ms"] = over_33
	summary["hitches_over_50_ms"] = over_50
	return summary


## Coarse histogram of frame times: `counts[i]` frames are at most `upper_bounds_ms[i]` long and
## longer than the bound before; the last count holds the frames above the last bound.
static func histogram(frame_times_usec: PackedInt64Array) -> Dictionary:
	var counts: Array[int] = []
	counts.resize(HISTOGRAM_BOUNDS_USEC.size() + 1)
	counts.fill(0)
	for value: int in frame_times_usec:
		counts[HISTOGRAM_BOUNDS_USEC.bsearch(value)] += 1
	var bounds_ms: Array[float] = []
	for bound: int in HISTOGRAM_BOUNDS_USEC:
		bounds_ms.append(usec_to_ms(bound))
	return {"upper_bounds_ms": bounds_ms, "counts": counts}


## Mean, median (nearest rank), p95, max and min of any series, rounded to `step`.
## Without samples every statistic is null.
static func summarize_values(values: PackedFloat64Array, step: float = MS_STEP) -> Dictionary:
	var count: int = values.size()
	var summary: Dictionary = {
		"samples": count, "mean": null, "median": null, "p95": null, "max": null, "min": null,
	}
	if count == 0:
		return summary
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	var total: float = 0.0
	for value: float in sorted:
		total += value
	summary["mean"] = snappedf(total / float(count), step)
	summary["median"] = snappedf(sorted[nearest_rank_index(count, 500)], step)
	summary["p95"] = snappedf(sorted[nearest_rank_index(count, 950)], step)
	summary["max"] = snappedf(sorted[count - 1], step)
	summary["min"] = snappedf(sorted[0], step)
	return summary


## Median by nearest rank, for the aggregation of repeated runs. Needs at least one value.
static func median_of(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[nearest_rank_index(sorted.size(), 500)]


static func usec_to_ms(usec: int) -> float:
	return snappedf(float(usec) / 1000.0, MS_STEP)
