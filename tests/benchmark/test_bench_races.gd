extends "res://tests/harness/suite.gd"
## The per-race record of the benchmark recorder (`BenchRecorder.races_record`, added by task
## 01-performance-baseline; docs/BENCHMARKING.md section 16.11): frames are segmented by the race
## that was noted before them, the start window is the first second of a race, snapshots belong to
## the race in progress, and only races that were measured whole count as complete. The frames are
## fed with times of the test's own; the expected numbers are written out by hand.

const TOLERANCE: float = 0.0000001


func test_frames_and_snapshots_are_split_by_race() -> void:
	var recorder: BenchRecorder = _started_recorder()
	recorder.note_race_start(1, 0.0, true)
	# Race 1: 250, 260, 240, 250 and 700 ms; ends at 1.7 s.
	# Snapshots at 0.25, 0.51, 0.75, 1.0 and 1.7 s.
	var now: int = 0
	for delta: int in [250000, 260000, 240000, 250000, 700000]:
		now += delta
		recorder.add_measured_frame(delta, now)
	recorder.note_race_start(2, 1.7, true)
	# Race 2: 40, 10 and 10 ms; the snapshot due at 1.75 s falls in it.
	for delta: int in [40000, 10000, 10000]:
		now += delta
		recorder.add_measured_frame(delta, now)
	recorder.note_race_start(3, 1.76, true)
	now += 5000
	recorder.add_measured_frame(5000, now)
	recorder.end_measure(now)
	var record: Dictionary = recorder.races_record()
	recorder.stop()
	check_eq(record["noted"], 3, "three races were noted")
	check_eq(record["complete"], 2, "races 1 and 2 were measured whole; race 3 was still running")
	check_eq(record["first_complete"], 1, "first complete race")
	check_eq(record["last_complete"], 2, "last complete race")
	var races: Array = record["per_race"]
	var first: Dictionary = races[0]
	check_eq(first["first_sample"], 0, "race 1 begins with the first sample")
	check_eq(first["frames"], 5, "race 1 frames")
	check_near(float(first["seconds"]), 1.7, TOLERANCE, "race 1 lasts 1.7 s")
	check_near(float(first["frame_time_ms"]["mean"]), 340.0, TOLERANCE, "1700 ms / 5")
	check_near(float(first["frame_time_ms"]["max"]), 700.0, TOLERANCE, "largest frame of race 1")
	check_eq(first["frame_time_ms"]["hitches_over_50_ms"], 5, "every frame of race 1 is over 50 ms")
	check_near(float(first["first_frame_ms"]), 250.0, TOLERANCE, "first frame of race 1")
	check_eq(first["start_window_frames"], 4,
			"frames that begin inside the first second: at 0, 0.25, 0.51 and 0.75 s; not at 1.0 s")
	check_near(float(first["start_window_max_ms"]), 260.0, TOLERANCE,
			"the 700 ms frame begins at 1.0 s and is outside the start window")
	check_eq(first["snapshots"], 5, "snapshots at 0.25, 0.51, 0.75, 1.0 and 1.7 s")
	check(bool(first["complete"]), "race 1 is complete")
	var second: Dictionary = races[1]
	check_eq(second["first_sample"], 5, "race 2 begins with the sixth sample")
	check_eq(second["frames"], 3, "race 2 frames")
	check_near(float(second["frame_time_ms"]["mean"]), 20.0, TOLERANCE, "60 ms / 3")
	check_eq(second["frame_time_ms"]["hitches_over_33_ms"], 1, "the 40 ms frame")
	check_eq(second["frame_time_ms"]["hitches_over_50_ms"], 0, "no frame over 50 ms")
	check_eq(second["start_window_frames"], 3, "the whole of race 2 lies in its first second")
	check_near(float(second["start_window_max_ms"]), 40.0, TOLERANCE, "longest frame of race 2")
	check_eq(second["snapshots"], 1, "the snapshot at 1.75 s")
	var third: Dictionary = races[2]
	check_eq(third["frames"], 1, "race 3 frames")
	check_eq(third["snapshots"], 1, "the snapshot at the end of the interval")
	check(not bool(third["complete"]), "race 3 did not end inside the interval")
	var growth: Dictionary = record["growth_first_to_last_complete"]
	for series: String in BenchRecorder.RACE_SERIES:
		check_not_null(first[series]["max"], "race 1 has a %s snapshot" % series)
		check_eq(second[series]["max"], second[series]["last"],
				"one snapshot in race 2: its largest is its last (%s)" % series)
		for key: String in ["max", "last"]:
			check_eq(growth["%s_%s" % [series, key]],
					int(second[series][key]) - int(first[series][key]),
					"growth of %s %s from race 1 to race 2" % [series, key])


func test_a_race_that_began_before_the_interval_is_not_complete() -> void:
	var recorder: BenchRecorder = _started_recorder()
	recorder.note_race_start(1, 0.0, false)
	recorder.add_measured_frame(10000, 10000)
	recorder.note_race_start(2, 0.01, true)
	recorder.add_measured_frame(10000, 20000)
	recorder.end_measure(20000)
	var record: Dictionary = recorder.races_record()
	recorder.stop()
	check_eq(record["noted"], 2, "two races were noted")
	check_eq(record["complete"], 0, "race 1 began in the warm-up, race 2 was still running")
	check_null(record["first_complete"], "no complete race")
	check_eq((record["growth_first_to_last_complete"] as Dictionary).size(), 0,
			"no growth without two complete races")


## KI-061 (task 02-phase02-performance): with the storage reserved before the interval, the
## samples are written into it, it is cut to them at the end, and the record is the one of a
## recorder that grew sample by sample; samples beyond the reserve are appended and counted.
func test_reserved_storage_is_used_trimmed_and_counted() -> void:
	var grown: BenchRecorder = _started_recorder()
	var reserved: BenchRecorder = BenchRecorder.new()
	reserved.start(scene_tree().root.get_viewport_rid())
	reserved.reserve(0.002)
	reserved.begin_measure(0)
	var expected_frames: int = (ceili(0.002 * float(BenchRecorder.FRAME_RATE_BOUND))
			+ BenchRecorder.RESERVE_SLACK_FRAMES)
	check_eq(reserved.frame_times_usec.size(), expected_frames,
			"the frame storage is made before the interval")
	var frames: int = reserved.frame_times_usec.size()
	var now: int = 0
	for recorder: BenchRecorder in [grown, reserved]:
		recorder.note_race_start(1, 0.0, true)
	for index: int in frames:
		now += 100
		for recorder: BenchRecorder in [grown, reserved]:
			if index == 3:
				recorder.note_race_start(2, float(now) / 1000000.0, true)
			recorder.add_measured_frame(100, now)
	for recorder: BenchRecorder in [grown, reserved]:
		recorder.end_measure(now)
	var storage: Dictionary = reserved.storage_record()
	check(bool(storage["reserved"]), "the storage was reserved")
	check_eq(storage["frames_used"], frames, "every frame was written")
	check_eq(storage["frames_beyond_reserve"], 0, "the reserve held every frame")
	check_eq(storage["snapshots_beyond_reserve"], 0, "the reserve held every snapshot")
	check(bool(storage["within_reserve"]), "within the reserve")
	check_eq(reserved.frame_times_usec.size(), frames, "the storage is cut to the frames")
	check_eq(reserved.races_record()["per_race"][1]["first_sample"], 3,
			"race 2 begins with the fourth frame written (three were written before it)")
	check_eq(_frame_fields(reserved), _frame_fields(grown),
			"the frames of each race equal those of a recorder without a reserve")
	check(not bool(grown.storage_record()["reserved"]), "nothing reserved without the call")
	var small: BenchRecorder = BenchRecorder.new()
	small.start(scene_tree().root.get_viewport_rid())
	small.reserve(0.0)
	small.begin_measure(0)
	for index: int in BenchRecorder.RESERVE_SLACK_FRAMES + 3:
		small.add_measured_frame(10, 10 * (index + 1))
	small.end_measure(10 * (BenchRecorder.RESERVE_SLACK_FRAMES + 3))
	check_eq(small.storage_record()["frames_beyond_reserve"], 3, "three frames beyond the reserve")
	check(not bool(small.storage_record()["within_reserve"]), "not within the reserve")
	for recorder: BenchRecorder in [grown, reserved, small]:
		recorder.stop()


func test_no_race_gives_no_record() -> void:
	var recorder: BenchRecorder = _started_recorder()
	recorder.add_measured_frame(10000, 10000)
	recorder.end_measure(10000)
	check_eq(recorder.races_record().size(), 0, "the greybox corridor notes no race")
	recorder.stop()


## The frame part of each race of a record, as text (the memory snapshots are read at other
## moments by two recorders and are left out).
func _frame_fields(recorder: BenchRecorder) -> String:
	var parts: Array = []
	for race: Dictionary in recorder.races_record()["per_race"]:
		parts.append([race["first_sample"], race["frames"], race["seconds"], race["frame_time_ms"],
				race["start_window_frames"], race["start_window_max_ms"], race["snapshots"],
				race["complete"]])
	return JSON.stringify(parts)


func _started_recorder() -> BenchRecorder:
	var recorder: BenchRecorder = BenchRecorder.new()
	recorder.start(scene_tree().root.get_viewport_rid())
	recorder.begin_measure(0)
	return recorder
