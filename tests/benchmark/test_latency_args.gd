extends "res://tests/harness/suite.gd"
## The arguments of the latency instrument (scripts/benchmark/latency_args.gd): defaults, every
## argument, inclusive limits, refused forms and the recorded form of an output path.


func _args(tokens: Array[String]) -> LatencyArgs:
	return LatencyArgs.new(UserArgs.new(PackedStringArray(tokens)))


func test_the_defaults_are_those_of_plan_section_4_2() -> void:
	var args: LatencyArgs = _args([])
	check(args.is_valid(), "no argument is a valid run")
	check_eq(args.tick_rate, LatencyArgs.TICK_RATE_FROM_DATA, "the rate of the data file")
	check_eq(args.effective_tick_rate(60), 60, "the data rate is used")
	check_eq(args.fps_cap, 120, "frame cap 120, the condition of L3")
	check_eq(args.injections, 300, "300 presses, the minimum of a condition")
	check_eq(LatencyArgs.CONDITION_MINIMUM, 300, "plan section 4.2: at least 300 injections")
	check_eq(args.inject_mode, LatencyArgs.INJECT_THREAD, "injected from a thread")
	check_eq(args.out_path, "", "no result file unless asked for")
	check_eq(args.cap_interval_usec(), 8333, "1 / 120 s in whole microseconds")
	check_eq(args.mode, LatencyArgs.MODE_LATENCY, "the presses, not the cost mode")
	check_eq(args.cost_frames, 1200, "frames of the cost mode")


func test_every_argument_is_read() -> void:
	var args: LatencyArgs = _args(["--tick-rate=120", "--fps-cap=0", "--injections=450",
			"--seed=7", "--inject=main", "--warmup=0", "--max-seconds=10", "--label=a.b-c_1",
			"--out=results/x.json", "--mode=cost", "--cost-frames=600"])
	check(args.is_valid(), "valid: %s" % "; ".join(args.problems))
	check_eq(args.tick_rate, 120, "tick rate")
	check_eq(args.effective_tick_rate(60), 120, "the argument wins over the data")
	check_eq(args.fps_cap, 0, "uncapped")
	check_eq(args.cap_interval_usec(), 0, "an uncapped run has no fixed interval")
	check_eq(args.injections, 450, "injections")
	check_eq(args.seed_value, 7, "seed")
	check_eq(args.inject_mode, LatencyArgs.INJECT_MAIN, "main thread")
	check_eq(args.warmup_seconds, 0.0, "warm-up")
	check_eq(args.max_seconds, 10.0, "guard")
	check_eq(args.label, "a.b-c_1", "label")
	check_eq(args.out_path, "results/x.json", "the path as given")
	check(args.recorded.has("--out=<outside-res>/x.json"), "a path outside res:// keeps its name")
	check(args.recorded.has("--tick-rate=120"), "the arguments are recorded")
	check_eq(args.mode, LatencyArgs.MODE_COST, "mode")
	check_eq(args.cost_frames, 600, "frames of the cost mode")


func test_the_limits_are_inclusive() -> void:
	var low: LatencyArgs = _args(["--tick-rate=1", "--fps-cap=0", "--injections=1",
			"--warmup=0", "--max-seconds=10", "--cost-frames=60"])
	check(low.is_valid(), "lowest values: %s" % "; ".join(low.problems))
	var high: LatencyArgs = _args(["--tick-rate=480", "--fps-cap=1000", "--injections=5000",
			"--warmup=60", "--max-seconds=3600", "--cost-frames=100000"])
	check(high.is_valid(), "highest values: %s" % "; ".join(high.problems))


func test_each_refused_form_names_its_reason() -> void:
	var cases: Dictionary[String, String] = {
		"--tick-rate=0": "--tick-rate needs a whole number from 1 to 480, got 0",
		"--tick-rate=481": "--tick-rate needs a whole number from 1 to 480, got 481",
		"--tick-rate=sixty": "--tick-rate needs a whole number, got \"sixty\"",
		"--fps-cap=-1": "--fps-cap needs a whole number from 0 to 1000, got -1",
		"--injections=0": "--injections needs a whole number from 1 to 5000, got 0",
		"--warmup=61": "--warmup needs a number from 0 to 60",
		"--max-seconds=5": "--max-seconds needs a number from 10 to 3600",
		"--inject=gpu": "--inject needs one of thread|main, got \"gpu\"",
		"--mode=feel": "--mode needs one of latency|cost, got \"feel\"",
		"--cost-frames=59": "--cost-frames needs a whole number from 60 to 100000, got 59",
		"--label=a b": "--label needs 1 to 64 characters",
		"--out=x.txt": "--out needs a path that ends with .json",
		"--out=../x.json": "has no \"..\"",
		"--bogus=1": "unknown argument: --bogus",
		"stray": "unexpected argument: stray",
	}
	for token: String in cases:
		var args: LatencyArgs = _args([token])
		check(not args.is_valid(), "%s is refused" % token)
		check_contains("; ".join(args.problems), cases[token], token)


func test_a_repeated_argument_is_refused() -> void:
	var args: LatencyArgs = _args(["--fps-cap=60", "--fps-cap=120"])
	check(not args.is_valid(), "given twice")
	check_contains("; ".join(args.problems), "argument given twice: --fps-cap", "named")
