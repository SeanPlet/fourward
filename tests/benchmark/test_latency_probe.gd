extends "res://tests/harness/suite.gd"
## The pure parts of the latency instrument (scripts/benchmark/latency_probe.gd and
## latency_cost.gd): when an action counts as started, when the racer is calm enough for a
## press, the statistics of the cost mode, and the line that a run prints. The rendered runs
## themselves are evidence of task 01-input-latency-tick-rate, not suites (plan section 3 item 6).


func test_an_action_starts_with_its_motion() -> void:
	var before: MotionState = MotionState.new()
	before.reset_to_lane(2, 0.0)
	check(LatencyProbe.is_calm(before), "a racer at rest in its lane is calm")
	var lane: MotionState = MotionState.new()
	lane.copy_from(before)
	lane.lane_to = 1
	lane.lateral = -0.22
	check(LatencyProbe.action_started("lane_left", before, lane), "lane change")
	check(not LatencyProbe.is_calm(lane), "a lane change is not calm")
	var jump: MotionState = MotionState.new()
	jump.copy_from(before)
	jump.mode = MotionState.Mode.AIRBORNE
	jump.vertical_speed = 5.0
	check(LatencyProbe.action_started("jump", before, jump), "jump")
	check(not LatencyProbe.action_started("slide", before, jump), "a jump is no slide")
	var falling: MotionState = MotionState.new()
	falling.copy_from(jump)
	falling.vertical_speed = 0.0
	check(not LatencyProbe.action_started("jump", before, falling),
			"running off an edge is no jump")
	var slide: MotionState = MotionState.new()
	slide.copy_from(before)
	slide.mode = MotionState.Mode.SLIDING
	slide.low_profile = true
	check(LatencyProbe.action_started("slide", before, slide), "slide")
	for action: String in ["lane_left", "lane_right", "jump", "slide", "boost"]:
		check(not LatencyProbe.action_started(action, before, before), "%s without motion" % action)
	check(LatencyProbe.physical_key_of(&"jump") != KEY_NONE, "the jump action has a key")
	check_eq(LatencyProbe.physical_key_of(&"no_such_action"), KEY_NONE, "an unknown action")


func test_the_cost_statistics_use_the_nearest_rank() -> void:
	var summary: Dictionary = LatencyCost.summarize(PackedInt64Array([5, 1, 4, 2, 3]))
	check_eq(summary["samples"], 5, "samples")
	check_eq(summary["mean"], 3.0, "mean")
	check_eq(summary["median"], 3, "median")
	check_eq(summary["p95"], 5, "p95")
	check_eq(summary["p99"], 5, "p99")
	check_eq(summary["max"], 5, "max")
	check_eq(summary["min"], 1, "min")
	check_null(LatencyCost.summarize(PackedInt64Array())["p99"], "no sample, no statistic")


func test_the_line_of_a_run_names_its_verdict_and_its_reasons() -> void:
	var total: Dictionary = {"samples": 300, "median": 9.5, "p95": 16.0, "p99": 17.5, "max": 18.0}
	var result: Dictionary = {
		"valid_measurement": false, "invalid_reasons": ["the window lost the focus 1 times"],
		"condition": {"build": "export_release", "mode": "latency", "tick_rate": 60,
				"fps_cap": 120},
		"breakdown_ms": {"total_with_allowance": total},
		"l2": {"exceptions": []},
		"l3": {"meets": true, "binding": true},
	}
	var line: String = LatencyProbe.headline(result)
	check(line.begins_with("LATENCY_RESULT valid=false build=export_release mode=latency"), line)
	check_contains(line, "presses=300 p50_ms=9.5 p95_ms=16.0 p99_ms=17.5 max_ms=18.0", line)
	check_contains(line, "l2_exceptions=0 l3=pass invalid=\"the window lost the focus 1 times\"",
			line)
	(result["l3"] as Dictionary)["binding"] = false
	check_contains(LatencyProbe.headline(result), "l3=pass(recorded)",
			"a verdict that binds nothing")
