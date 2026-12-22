extends "res://tests/harness/suite.gd"
## The user arguments of the benchmark scene (scripts/benchmark/bench_args.gd): the defaults,
## every argument of the fixed interface (docs/plans/PHASE_00.md section 7.4), what is refused,
## and that a path outside `res://` is never stored with its folder.


func test_without_arguments_the_defaults_of_the_interface_apply() -> void:
	var args: BenchArgs = _parse([])
	check(args.is_valid(), "no problem: %s" % str(args.problems))
	check_eq(args.preset, "representative", "preset")
	check_eq(args.layers, PackedStringArray([
			"track", "facades", "crowd", "skyline", "train", "racers", "fx"]), "layers: all")
	check_eq(args.density, 1.0, "density")
	check_eq(args.quality, "high", "quality")
	check_eq(args.render_scale, 1.0, "render scale")
	check_eq(args.composition_seed, BenchArgs.DEFAULT_SEED, "seed: the fixed default")
	check_eq(args.composition_seed, 20261222, "the default seed")
	check_eq(args.warmup_seconds, 5.0, "warm-up seconds")
	check_eq(args.duration_seconds, 20.0, "measured seconds")
	check_eq(args.run_kind, "unspecified", "run kind without --run-kind")
	check_eq(args.label, "", "label")
	check_eq(args.out_path, "", "result path")
	check_eq(args.capture_path, "", "capture path")
	check(not args.raw_samples, "no raw samples")
	check_eq(args.recorded.size(), 0, "recorded arguments")


func test_every_argument_of_the_interface_is_read() -> void:
	var given: PackedStringArray = [
		"--preset=heavy", "--layers=fx,track,crowd", "--density=2.5", "--quality=low",
		"--render-scale=2.0", "--seed=7", "--warmup=1.5", "--duration=3", "--run-kind=cold",
		"--label=run-1_a.b", "--out=res://bench/out.json", "--capture=res://bench/shot.png",
		"--raw-samples",
	]
	var args: BenchArgs = _parse(given)
	check(args.is_valid(), "no problem: %s" % str(args.problems))
	check_eq(args.preset, "heavy", "preset")
	check_eq(args.layers, PackedStringArray(["track", "crowd", "fx"]),
			"layers in the fixed order, whatever the order given")
	check(args.has_layer("crowd") and not args.has_layer("train"), "has_layer")
	check_eq(args.density, 2.5, "density")
	check_eq(args.quality, "low", "quality")
	check_eq(args.render_scale, 2.0, "render scale")
	check_eq(args.composition_seed, 7, "seed")
	check_eq(args.warmup_seconds, 1.5, "warm-up seconds")
	check_eq(args.duration_seconds, 3.0, "measured seconds")
	check_eq(args.run_kind, "cold", "run kind")
	check_eq(args.label, "run-1_a.b", "label")
	check_eq(args.out_path, "res://bench/out.json", "result path")
	check_eq(args.capture_path, "res://bench/shot.png", "capture path")
	check(args.raw_samples, "raw samples")
	check_eq(args.recorded, given, "recorded arguments: as given, paths inside res:// unchanged")


func test_the_known_arguments_are_exactly_those_of_the_interface() -> void:
	var expected: PackedStringArray = [
		"preset", "layers", "density", "quality", "render-scale", "seed", "warmup", "duration",
		"run-kind", "label", "out", "capture", "raw-samples",
	]
	check_eq(BenchArgs.KNOWN, expected, "argument names")
	check_eq(BenchArgs.LAYERS, PackedStringArray([
			"track", "facades", "crowd", "skyline", "train", "racers", "fx"]), "layer names")
	check_eq(BenchArgs.QUALITIES, PackedStringArray(["high", "medium", "low"]), "qualities")
	check_eq(BenchArgs.RUN_KINDS, PackedStringArray(["cold", "warm"]), "run kinds")


func test_the_limits_of_the_number_arguments_are_inclusive() -> void:
	var args: BenchArgs = _parse(["--density=0", "--render-scale=0.25", "--warmup=0"])
	check(args.is_valid(), "lowest values: %s" % str(args.problems))
	check_eq(args.density, 0.0, "density 0 (no scenery)")
	check_eq(args.render_scale, 0.25, "lowest render scale")
	check_eq(args.warmup_seconds, 0.0, "no warm-up")
	check(_parse(["--density=64", "--duration=3600"]).is_valid(), "highest values")
	check(_parse(["--seed=-5"]).is_valid(), "a negative seed")
	check_eq(_parse(["--seed=-5"]).composition_seed, -5, "the negative seed")


func test_wrong_arguments_are_refused_with_a_reason() -> void:
	_check_refused(["--bogus"], "unknown argument: --bogus")
	_check_refused(["--presets=heavy"], "unknown argument: --presets")
	_check_refused(["stray"], "unexpected argument: stray")
	_check_refused(["--seed=1", "--seed=2"], "argument given twice: --seed")
	_check_refused(["--preset=no_such_preset"], "unknown preset \"no_such_preset\"")
	_check_refused(["--preset=../heavy"], "--preset needs a name of [a-z0-9_]")
	_check_refused(["--preset="], "--preset needs a name of [a-z0-9_]")
	_check_refused(["--layers=track,roads"], "--layers: unknown layer \"roads\"")
	_check_refused(["--layers="], "--layers: unknown layer \"\"")
	_check_refused(["--layers=track,track"], "--layers: track twice")
	_check_refused(["--density=-1"], "--density needs a number from 0.0 to 64.0, got \"-1\"")
	_check_refused(["--density=65"], "--density needs a number from 0.0 to 64.0")
	_check_refused(["--density=lots"], "--density needs a number, got \"lots\"")
	_check_refused(["--density"], "--density needs a number, got \"\"")
	_check_refused(["--quality=ultra"], "--quality needs one of high|medium|low, got \"ultra\"")
	_check_refused(["--render-scale=0.1"], "--render-scale needs a number from 0.25 to 2.0")
	_check_refused(["--render-scale=4"], "--render-scale needs a number from 0.25 to 2.0")
	_check_refused(["--seed=abc"], "--seed needs a whole number, got \"abc\"")
	_check_refused(["--seed=1.5"], "--seed needs a whole number, got \"1.5\"")
	_check_refused(["--warmup=-1"], "--warmup needs a number from 0.0 to 3600.0")
	_check_refused(["--duration=0"], "--duration needs a number above 0")
	_check_refused(["--duration=-2"], "--duration needs a number from 0.0 to 3600.0")
	_check_refused(["--duration=1e400"], "--duration needs a number")
	_check_refused(["--run-kind=hot"], "--run-kind needs one of cold|warm, got \"hot\"")
	_check_refused(["--label=two words"], "--label needs 1 to 64 characters")
	_check_refused(["--label="], "--label needs 1 to 64 characters")
	_check_refused(["--label=" + "x".repeat(65)], "--label needs 1 to 64 characters")
	_check_refused(["--out=res://bench/out.txt"], "--out needs a path that ends with .json")
	_check_refused(["--out=res://bench/.json"], "--out needs a path that ends with .json")
	_check_refused(["--out=res://bench/../../out.json"], "--out needs a path that ends with")
	_check_refused(["--capture=res://bench/shot.jpg"], "--capture needs a path that ends with .png")
	_check_refused(["--raw-samples=yes"], "--raw-samples takes no value")


func test_several_wrong_arguments_are_all_reported() -> void:
	var args: BenchArgs = _parse(["--bogus", "--quality=ultra", "--seed=abc"])
	check(not args.is_valid(), "the arguments are refused")
	check_eq(args.problems.size(), 3, "problems: %s" % str(args.problems))


func test_a_refused_value_leaves_the_default() -> void:
	var args: BenchArgs = _parse(["--density=-1", "--quality=ultra", "--out=res://x.txt"])
	check_eq(args.density, 1.0, "density")
	check_eq(args.quality, "high", "quality")
	check_eq(args.out_path, "", "result path")


func test_output_paths_may_lie_outside_the_project_but_never_climb() -> void:
	check(BenchArgs.is_output_path("res://bench/a.json", ".json"), "inside the project")
	check(BenchArgs.is_output_path("user://a.json", ".json"), "user data (exported builds)")
	check(BenchArgs.is_output_path("builds/bench/a.json", ".json"), "relative (exported builds)")
	check(BenchArgs.is_output_path("D:/results/a.json", ".json"), "absolute")
	check(BenchArgs.is_output_path("D:\\results\\a.json", ".json"), "absolute with backslashes")
	check(not BenchArgs.is_output_path("res://bench/a.png", ".json"), "another extension")
	check(not BenchArgs.is_output_path("res://bench/.json", ".json"), "no file name")
	check(not BenchArgs.is_output_path("res://a/../b.json", ".json"), "a path that climbs")
	check(not BenchArgs.is_output_path("", ".json"), "the empty text")


func test_a_path_outside_the_project_is_recorded_without_its_folder() -> void:
	check_eq(BenchArgs.recorded_path("res://bench/a.json"), "res://bench/a.json", "inside res://")
	check_eq(BenchArgs.recorded_path("D:/private/folder/a.json"), "<outside-res>/a.json",
			"an absolute path")
	check_eq(BenchArgs.recorded_path("D:\\private\\folder\\a.json"), "<outside-res>/a.json",
			"an absolute path with backslashes")
	check_eq(BenchArgs.recorded_path("user://runs/a.json"), "<outside-res>/a.json", "user data")
	check_eq(BenchArgs.recorded_path("builds/bench/a.json"), "<outside-res>/a.json", "relative")
	var args: BenchArgs = _parse([
		"--label=x", "--out=D:/private/folder/a.json", "--capture=user://shots/b.png",
	])
	check(args.is_valid(), "no problem: %s" % str(args.problems))
	check_eq(args.out_path, "D:/private/folder/a.json", "the run still writes where it was told")
	check_eq(args.recorded, PackedStringArray([
			"--label=x", "--out=<outside-res>/a.json", "--capture=<outside-res>/b.png"]),
			"recorded arguments")
	for recorded: String in args.recorded:
		check(not recorded.contains("private"), "no folder name in: %s" % recorded)


func test_a_refused_path_is_reported_without_its_folder() -> void:
	var args: BenchArgs = _parse(["--out=D:/private/folder/a.txt"])
	check_eq(args.problems.size(), 1, "problems")
	if args.problems.size() == 1:
		check_contains(args.problems[0], "<outside-res>/a.txt")
		check(not args.problems[0].contains("private"), "no folder name in the reason")


func _parse(arguments: PackedStringArray) -> BenchArgs:
	return BenchArgs.new(UserArgs.new(arguments))


func _check_refused(arguments: PackedStringArray, expected_fragment: String) -> void:
	var args: BenchArgs = _parse(arguments)
	var note: String = "arguments %s" % str(arguments)
	check(not args.is_valid(), "%s are refused" % note)
	var found: bool = false
	for problem: String in args.problems:
		if problem.contains(expected_fragment):
			found = true
	check(found, "%s: a problem contains <%s>; problems: %s"
			% [note, expected_fragment, str(args.problems)])
