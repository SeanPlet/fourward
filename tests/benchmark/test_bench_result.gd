extends "res://tests/harness/suite.gd"
## The result of a benchmark run (scripts/benchmark/benchmark.gd, bench_recorder.gd,
## bench_result.gd, bench_context.gd): its JSON schema, the validity flag of a headless run, the
## arguments that reach it, what a wrong argument does, and that it holds no personal data.
## The scene is instantiated inside the test run as an embedded node and stepped through
## `step_frame` with times that the test chooses: no test waits for a real benchmark duration,
## and no number here is a rendering measurement.

const BenchmarkScript := preload("res://scripts/benchmark/benchmark.gd")
const Fixture := preload("res://tests/benchmark/bench_fixture.gd")

const SCENE_PATH: String = "res://scenes/benchmark/benchmark.tscn"
const START_USEC: int = 5000000
const TOLERANCE: float = 0.0000001
const SHORT_RUN: PackedStringArray = ["--warmup=0.1", "--duration=0.5"]
## No script of the harness may call these: identity, environment, or a place outside res://.
const FORBIDDEN_CALLS: PackedStringArray = [
	"get_unique_id", "get_environment", "has_environment", "get_user_data_dir",
	"get_executable_path", "get_data_dir", "get_config_dir", "get_cache_dir", "get_system_dir",
	"get_cmdline_args", "get_model_name", "get_locale", "get_local_addresses",
]

var _scene: BenchmarkScript = null
var _finish_count: int = 0
var _exit_code: int = -1
var _report_line: String = ""


func tear_down() -> void:
	_free_scene()
	Fixture.remove_work_folder()


func test_a_stepped_run_gives_a_complete_result() -> void:
	if not _start(SHORT_RUN + PackedStringArray(["--label=unit", "--run-kind=warm"])):
		return
	check(not _scene.is_finished(), "the run is not over before a frame was stepped")
	check_eq(_scene.get_result().size(), 0, "no result before the run is over")
	var end_usec: int = _step(_frame_times())
	check(_scene.is_finished(), "the run is over")
	check_eq(_finish_count, 1, "run_finished emissions")
	check_eq(_exit_code, 0, "exit code")
	check(_report_line.begins_with("BENCH_RESULT "), "start of: %s" % _report_line)
	check(not _report_line.contains("\n"), "the report is one line")
	var result: Dictionary = _scene.get_result()
	var problems: PackedStringArray = BenchResult.problems_of(result)
	check_eq(problems.size(), 0, "problems of the result: %s" % str(problems))
	# The first frame of 4 ms, then the warm-up: 25 frames of 4 ms. Measured: 4 ms x100, 40 ms,
	# 60 ms = 0.5 s in 102 frames.
	_check_number(result, "startup.warmup_frames", 25.0)
	_check_number(result, "startup.first_frame_ms", 4.0)
	_check_number(result, "startup.worst_warmup_frame_ms", 4.0)
	_check_number(result, "measured.seconds", 0.5)
	_check_number(result, "measured.frames", 102.0)
	_check_number(result, "frame_time_ms.samples", 102.0)
	_check_number(result, "frame_time_ms.mean", 4.902)
	_check_number(result, "frame_time_ms.median", 4.0)
	_check_number(result, "frame_time_ms.p95", 4.0)
	_check_number(result, "frame_time_ms.p99", 40.0)
	_check_number(result, "frame_time_ms.max", 60.0)
	_check_number(result, "frame_time_ms.mean_fps", 204.0)
	_check_number(result, "frame_time_ms.one_percent_low_fps", 20.0)
	_check_number(result, "frame_time_ms.hitches_over_33_ms", 2.0)
	_check_number(result, "frame_time_ms.hitches_over_50_ms", 1.0)
	var counts: Array = BenchResult.lookup(result, "frame_time_histogram.counts")
	var counted: int = 0
	for count: int in counts:
		counted += count
	check_eq(counted, 102, "frames in the histogram")
	check_eq(BenchResult.text(result, "run.scene"), SCENE_PATH, "scene")
	_check_number(result, "run.warmup_seconds", 0.1)
	_check_number(result, "run.duration_seconds", 0.5)
	check_eq(BenchResult.lookup(result, "run.capture.requested"), false, "no capture requested")
	check_eq(BenchResult.text(result, "context.run_kind"), "warm", "run kind")
	check_eq(BenchResult.text(result, "context.label"), "unit", "label")
	check_eq(BenchResult.text(result, "context.preset"), "representative", "preset")
	_check_number(result, "context.seed", float(BenchArgs.DEFAULT_SEED))
	_check_number(result, "context.density", 1.0)
	_check_number(result, "context.max_fps", 0.0)
	_check_number(result, "composition.corridor.speed_m_per_s", 18.0)
	check_eq(BenchResult.text(result, "composition.hash").length(), 64, "composition hash")
	check_eq(BenchResult.text(result, "context.engine_build_type"),
			"debug" if OS.is_debug_build() else "release", "build type")
	check(not result.has("raw_samples"), "no raw samples without --raw-samples")
	_scene.step_frame(end_usec + 4000)
	check_eq(_finish_count, 1, "run_finished emissions after a further frame")


func test_a_long_first_frame_does_not_shorten_the_warm_up() -> void:
	# A first frame of 3 s (a cold start that compiles its shaders) against a warm-up of 0.1 s.
	if not _start(SHORT_RUN):
		return
	_step(_frame_times(3000000))
	check(_scene.is_finished(), "the run is over")
	var result: Dictionary = _scene.get_result()
	_check_number(result, "startup.first_frame_ms", 3000.0)
	_check_number(result, "startup.warmup_frames", 25.0)
	_check_number(result, "startup.worst_warmup_frame_ms", 4.0)
	_check_number(result, "measured.seconds", 0.5)
	_check_number(result, "measured.frames", 102.0)
	_check_number(result, "frame_time_ms.max", 60.0)
	_check_number(result, "frame_time_ms.p99", 40.0)


func test_the_scenario_clock_starts_when_the_first_frame_is_over() -> void:
	if not _start(SHORT_RUN):
		return
	var actors: BenchActors = _scene.get_corridor().actors
	_scene.step_frame(START_USEC)
	check_near(actors.scenario_seconds, 0.0, TOLERANCE, "scenario time in the first frame")
	_scene.step_frame(START_USEC + 3000000)
	check_near(actors.scenario_seconds, 0.0, TOLERANCE, "scenario time after a first frame of 3 s")
	_scene.step_frame(START_USEC + 3050000)
	check_near(actors.scenario_seconds, 0.05, TOLERANCE, "scenario time 50 ms later")
	check_near(actors.camera.position.z, -18.0 * 0.05 + BenchActors.CAMERA_BEHIND_M, 0.0001,
			"the camera has moved 18 m/s x 0.05 s")


func test_without_a_warm_up_the_measurement_starts_after_the_first_frame() -> void:
	if not _start(["--warmup=0", "--duration=0.5"]):
		return
	var times: PackedInt64Array = PackedInt64Array([2000000])
	for index: int in 100:
		times.append(4000)
	times.append(40000)
	times.append(60000)
	_step(times)
	check(_scene.is_finished(), "the run is over")
	var result: Dictionary = _scene.get_result()
	check_eq(BenchResult.problems_of(result).size(), 0, "the result is complete")
	_check_number(result, "startup.first_frame_ms", 2000.0)
	_check_number(result, "startup.warmup_frames", 0.0)
	_check_number(result, "startup.worst_warmup_frame_ms", 0.0)
	_check_number(result, "measured.frames", 102.0)
	_check_number(result, "frame_time_ms.max", 60.0)


func test_a_headless_run_is_never_a_valid_rendering_measurement() -> void:
	if DisplayServer.get_name() != BenchContext.HEADLESS_DISPLAY:
		skip("needs a headless run")
		return
	var result: Dictionary = _run(SHORT_RUN)
	check(BenchContext.is_headless(), "the harness sees the headless display server")
	check_eq(result.get("valid_render_measurement"), false, "valid_render_measurement")
	check(not BenchResult.is_valid_measurement(result), "is_valid_measurement")
	var reasons: Array = result.get("invalid_reasons", [])
	check_eq(reasons.size(), 1, "reasons: %s" % str(reasons))
	check_contains(BenchResult.invalid_reason(result), "headless display server")
	check_contains(_report_line, " valid=false ")
	check_contains(_report_line, " reason=\"headless display server: nothing is rendered\" ")
	for name_of_number: String in ["mean_ms", "p99_ms", "low1_fps", "cpu_ms", "gpu_ms"]:
		check_contains(_report_line, " %s=- " % name_of_number)
	check_eq(BenchResult.text(result, "context.display_server"), "headless", "display server")
	check_eq(BenchResult.problems_of(result).size(), 0, "an invalid result is still complete")


func test_the_network_rates_are_present_as_not_applicable() -> void:
	var result: Dictionary = _run(SHORT_RUN)
	# KI-062 (task 02-phase02-performance): the status names the phase that adds networking.
	check_eq(BenchResult.text(result, "network.status"),
			"not applicable before Phase 05: no networking exists yet", "status")
	for path: String in BenchResult.NETWORK_RATES:
		check(BenchResult.has_path(result, path), "%s is present" % path)
		check_null(BenchResult.lookup(result, path), "%s holds no number" % path)
	# A file written before the change, with the status of Phase 00, is still complete.
	var earlier: Dictionary = result.duplicate(true)
	earlier["network"]["status"] = "not applicable in Phase 00"
	check_eq(BenchResult.problems_of(earlier).size(), 0, "the earlier status is valid")
	earlier["network"]["status"] = "measured"
	check_eq(BenchResult.problems_of(earlier).size(), 1, "another status is a problem")


func test_the_arguments_reach_the_result() -> void:
	var given: PackedStringArray = SHORT_RUN + PackedStringArray([
		"--layers=racers,track", "--density=0.5", "--quality=medium", "--seed=5",
		"--label=sweep-1", "--run-kind=cold", "--raw-samples",
	])
	var result: Dictionary = _run(given)
	check_eq(BenchResult.lookup(result, "context.layers"), ["track", "racers"], "layers")
	_check_number(result, "context.density", 0.5)
	_check_number(result, "context.seed", 5.0)
	check_eq(BenchResult.text(result, "context.quality.name"), "medium", "quality")
	check_eq(BenchResult.lookup(result, "context.quality.provisional"), true, "provisional")
	# The medium profile switches on MSAA, debanding and glow: every renderer offers them.
	check_eq(BenchResult.lookup(result, "context.quality.not_available"), [],
			"settings of the profile that the renderer does not offer")
	check_eq(BenchResult.text(result, "context.run_kind"), "cold", "run kind")
	check_eq(BenchResult.text(result, "context.label"), "sweep-1", "label")
	check_eq(BenchResult.lookup(result, "context.user_args"), Array(given), "user arguments")
	_check_number(result, "composition.instances_per_layer.facades", 0.0)
	_check_number(result, "composition.instances_per_layer.racers", 4.0)
	var raw: Variant = BenchResult.lookup(result, "raw_samples.frame_time_usec")
	if check(typeof(raw) == TYPE_ARRAY, "raw frame times with --raw-samples"):
		var raw_times: Array = raw
		check_eq(raw_times.size(), 102, "raw frame times")
		check_eq(raw_times[0], 4000, "the first raw frame time in microseconds")
	check_contains(_report_line, " layers=track,racers ")
	check_contains(_report_line, " run_kind=cold ")
	check_contains(_report_line, " label=sweep-1 ")


func test_the_run_applies_its_conditions_and_puts_them_back() -> void:
	var root: Window = scene_tree().root
	var before: Dictionary = _conditions(root)
	var given: PackedStringArray = SHORT_RUN + PackedStringArray([
		"--quality=low", "--render-scale=0.5",
	])
	if not _start(given):
		return
	check_eq(Engine.max_fps, 0, "max_fps during the run")
	check_near(root.scaling_3d_scale, 0.5, TOLERANCE, "render scale of the root viewport")
	check_eq(root.screen_space_aa, Viewport.SCREEN_SPACE_AA_FXAA, "the low profile is applied")
	_step(_frame_times())
	var result: Dictionary = _scene.get_result()
	check_eq(BenchResult.text(result, "context.quality.name"), "low", "quality in the result")
	_check_number(result, "context.render_scale.requested", 0.5)
	_check_number(result, "context.render_scale.applied", 0.5)
	check_eq(BenchResult.text(result, "context.vsync_mode"),
			BenchContext.vsync_name(DisplayServer.window_get_vsync_mode()), "VSync mode")
	_free_scene()
	check_eq(_conditions(root), before, "conditions after the embedded scene is freed")


func test_a_wrong_argument_ends_the_run_with_bench_error_and_exit_code_1() -> void:
	_check_refused(["--bogus"], "BENCH_ERROR unknown argument: --bogus")
	_check_refused(["--preset=no_such_preset"], "BENCH_ERROR unknown preset \"no_such_preset\"")
	_check_refused(["--duration=0"], "BENCH_ERROR --duration needs a number above 0")
	_check_refused(["--layers=track,roads"], "BENCH_ERROR --layers: unknown layer \"roads\"")
	_check_refused(["--quality=ultra", "--seed=x"], "BENCH_ERROR ")


func test_a_result_holds_no_path_outside_the_project() -> void:
	if DisplayServer.get_name() != BenchContext.HEADLESS_DISPLAY:
		skip("needs a headless run: a rendered run would write the capture file")
		return
	var result: Dictionary = _run(SHORT_RUN + PackedStringArray([
		"--capture=D:/private/folder/shot.png",
	]))
	var text: String = JSON.stringify(result)
	check_contains(text, "<outside-res>/shot.png")
	check(not text.contains("private"), "no folder of a path outside res://")
	var without_project_paths: String = text.replace("res://", "")
	check(not without_project_paths.contains(":/"), "no drive or scheme other than res://")
	check(not without_project_paths.contains(":\\"), "no drive path with backslashes")
	check(not text.contains("user://"), "no user data path")
	check_eq(BenchResult.lookup(result, "run.capture.saved"), false, "no capture was written")


func test_the_harness_reads_no_identity_and_nothing_outside_the_project() -> void:
	var folders: PackedStringArray = ["res://scripts/benchmark", "res://scripts/benchmark/tools"]
	var scanned: int = 0
	var findings: PackedStringArray = PackedStringArray()
	for folder: String in folders:
		for file: String in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			scanned += 1
			var source: String = FileAccess.get_file_as_string(folder.path_join(file))
			for call: String in FORBIDDEN_CALLS:
				if source.contains(call + "("):
					findings.append("%s calls %s" % [file, call])
	check(scanned >= 16, "scripts scanned: %d" % scanned)
	check_eq(findings.size(), 0, "findings: %s" % str(findings))


func test_a_result_survives_its_json_file() -> void:
	var result: Dictionary = _run(SHORT_RUN)
	Fixture.make_work_folder()
	var path: String = Fixture.work_path("result.json")
	check_eq(BenchResult.save(result, path), "", "save reports no problem")
	var loaded: Dictionary = BenchResult.load_file(path)
	check(not loaded.has("load_error"), "the file loads: %s" % str(loaded.get("load_error", "")))
	var problems: PackedStringArray = BenchResult.problems_of(loaded)
	check_eq(problems.size(), 0, "problems of the loaded result: %s" % str(problems))
	check_near(BenchResult.number(loaded, "frame_time_ms.p99"), 40.0, TOLERANCE, "loaded p99")
	check_eq(BenchResult.text(loaded, "composition.hash"),
			BenchResult.text(result, "composition.hash"), "hash after loading")
	var size: int = FileAccess.get_file_as_string(path).length()
	check(size > 2000 and size < 40000,
			"a result without raw samples is small: %d characters" % size)
	check_eq(BenchResult.load_file(Fixture.work_path("missing.json")).get("load_error"),
			"file not found", "a missing file")
	var broken: Dictionary = BenchResult.load_file(Fixture.write_text("broken.json", "{ not json"))
	check_contains(str(broken.get("load_error", "")), "not JSON")
	var list: Dictionary = BenchResult.load_file(Fixture.write_text("list.json", "[1, 2]"))
	check_eq(list.get("load_error"), "the JSON document is not an object", "a JSON list")


func test_an_incomplete_result_is_recognised() -> void:
	var complete: PackedStringArray = BenchResult.problems_of(Fixture.synthetic_result())
	check_eq(complete.size(), 0, "the synthetic result is complete: %s" % str(complete))
	check_eq(BenchResult.problems_of(Fixture.invalid_result()).size(), 0, "an invalid complete one")
	_check_problem({"schema": "something/2"}, "schema is \"something/2\"")
	_check_problem({"frame_time_ms.p99": null}, "missing value: frame_time_ms.p99")
	_check_problem({"context.gpu_name": null}, "missing value: context.gpu_name")
	_check_problem({"valid_render_measurement": false}, "an invalid measurement gives no reason")
	_check_problem({"valid_render_measurement": "yes"}, "valid_render_measurement is not true")
	_check_problem({"invalid_reasons": ["x"]}, "a valid measurement lists reasons")
	_check_problem({"network.status": "measured"}, "network.status is not")
	var no_rate: Dictionary = Fixture.synthetic_result()
	var network: Dictionary = no_rate["network"]
	network.erase("send_rate_bytes_per_second")
	check(BenchResult.problems_of(no_rate).has(
			"missing entry: network.send_rate_bytes_per_second"), "a missing network rate")
	check_eq(BenchResult.problems_of({}).size(), 1, "an empty dictionary has the wrong schema")


func test_values_are_read_by_dotted_paths() -> void:
	var holder: Dictionary = {"a": {"b": {"c": 3}}, "nothing": null, "name": "x"}
	check_eq(BenchResult.lookup(holder, "a.b.c"), 3, "a nested value")
	check_null(BenchResult.lookup(holder, "a.x.c"), "a missing part")
	check_null(BenchResult.lookup(holder, "a.b.c.d"), "a path through a number")
	check(BenchResult.has_path(holder, "nothing"), "a key whose value is null exists")
	check(BenchResult.has_path(holder, "a.b.c"), "a nested key exists")
	check(not BenchResult.has_path(holder, "a.b.z"), "a missing nested key")
	check(not BenchResult.has_path(holder, "missing"), "a missing key")
	check_near(BenchResult.number(holder, "a.b.c"), 3.0, TOLERANCE, "a number")
	check(is_nan(BenchResult.number(holder, "name")), "a text is not a number")
	check_near(BenchResult.number(holder, "nothing", -1.0), -1.0, TOLERANCE, "the fallback")
	check_eq(BenchResult.text(holder, "a.b.c"), "3", "a number as text")
	check_eq(BenchResult.text(holder, "nothing"), "", "null as text")


func test_numbers_are_printed_without_trailing_zeros() -> void:
	check_eq(BenchResult.number_text(308.0), "308", "a whole number")
	check_eq(BenchResult.number_text(1.4333), "1.4333", "four decimals")
	check_eq(BenchResult.number_text(2.5), "2.5", "one decimal")
	check_eq(BenchResult.number_text(-3.1), "-3.1", "a negative number")
	check_eq(BenchResult.number_text(0.00004), "0", "below the last decimal")
	check_eq(BenchResult.number_text(-0.00004), "0", "no negative zero")
	check_eq(BenchResult.number_text(1234.56789, 2), "1234.57", "two decimals")
	check_eq(BenchResult.number_text(100.0, 0), "100", "no decimals keeps the zeros of 100")
	check_eq(BenchResult.number_text(NAN), "-", "not a number")
	check_eq(BenchResult.number_text(INF), "-", "infinite")


func test_the_headline_is_one_line_with_the_headline_numbers() -> void:
	var line: String = BenchResult.headline(Fixture.synthetic_result({
		"context.label": "abc", "run.out": "res://bench/x.json",
	}))
	var expected: String = (
			"BENCH_RESULT valid=true label=abc preset=representative"
			+ " layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high"
			+ " render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080"
			+ " frames=1000 mean_ms=2.0 median_ms=2.0 p95_ms=2.5 p99_ms=3.0 max_ms=4.0"
			+ " low1_fps=300.0 hitch33=0 hitch50=0 cpu_ms=0.5 gpu_ms=0.8 draw_calls=300.0"
			+ " primitives=60000.0 hash=0123456789ab out=res://bench/x.json")
	check_eq(line, expected, "headline")
	# A result that is no rendering measurement: the reason, and no number shown as measured.
	var invalid: String = BenchResult.headline(Fixture.invalid_result({"context.label": ""}))
	var expected_invalid: String = (
			"BENCH_RESULT valid=false reason=\"headless display server: nothing is rendered\""
			+ " label=- preset=representative"
			+ " layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high"
			+ " render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080"
			+ " frames=1000 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=-"
			+ " hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=-"
			+ " hash=0123456789ab out=-")
	check_eq(invalid, expected_invalid, "headline of an invalid result")
	check(not invalid.contains("\n"), "the headline of an invalid result is one line")


## Frame times in microseconds: the first frame, 25 warm-up frames of 4 ms (0.1 s), then the
## measured interval of 0.5 s: 4 ms x100, 40 ms, 60 ms.
func _frame_times(first_frame_usec: int = 4000) -> PackedInt64Array:
	var times: PackedInt64Array = PackedInt64Array([first_frame_usec])
	for index: int in 125:
		times.append(4000)
	times.append(40000)
	times.append(60000)
	return times


## Instantiates the benchmark scene as an embedded node with the given arguments. It then
## advances only through `_step`. Returns false, after a failed check, if that is not possible.
func _start(arguments: PackedStringArray) -> bool:
	_free_scene()
	_finish_count = 0
	_exit_code = -1
	_report_line = ""
	var scene: PackedScene = load(SCENE_PATH) as PackedScene
	if not check_not_null(scene, "%s loads as a PackedScene" % SCENE_PATH):
		return false
	var node: Node = scene.instantiate()
	_scene = node as BenchmarkScript
	if _scene == null:
		node.free()
		fail("the root node of %s does not run scripts/benchmark/benchmark.gd" % SCENE_PATH)
		return false
	_scene.user_args = UserArgs.new(arguments)
	_scene.embedded = true
	_scene.run_finished.connect(_on_run_finished)
	scene_tree().root.add_child(_scene)
	_scene.set_process(false)
	return true


## The first frame, then one frame per given frame time. Returns the time of the last frame.
func _step(frame_times_usec: PackedInt64Array) -> int:
	var now: int = START_USEC
	_scene.step_frame(now)
	for frame_time: int in frame_times_usec:
		now += frame_time
		_scene.step_frame(now)
	return now


## A whole short run; the result is empty (after a failed check) if it did not finish.
func _run(arguments: PackedStringArray) -> Dictionary:
	if not _start(arguments):
		return {}
	_step(_frame_times())
	check(_scene.is_finished(), "the run with %s is over" % str(arguments))
	check_eq(_exit_code, 0, "exit code of the run with %s: %s" % [str(arguments), _report_line])
	return _scene.get_result()


func _free_scene() -> void:
	if _scene != null:
		_scene.free()
		_scene = null


func _conditions(root: Window) -> Dictionary:
	return {
		"max_fps": Engine.max_fps, "vsync": DisplayServer.window_get_vsync_mode(),
		"scaling_3d_scale": root.scaling_3d_scale, "msaa_3d": root.msaa_3d,
		"screen_space_aa": root.screen_space_aa, "use_taa": root.use_taa,
		"use_debanding": root.use_debanding,
	}


func _check_refused(arguments: PackedStringArray, expected_start: String) -> void:
	var note: String = "arguments %s" % str(arguments)
	var max_fps_before: int = Engine.max_fps
	if not _start(arguments):
		return
	check_eq(_finish_count, 1, "%s: run_finished emissions" % note)
	check_eq(_exit_code, 1, "%s: exit code" % note)
	check(_report_line.begins_with(expected_start), "%s: start of <%s>" % [note, _report_line])
	check(not _report_line.contains("\n"), "%s: the report is one line" % note)
	check(_scene.is_finished(), "%s: the run is over" % note)
	check_eq(_scene.get_result().size(), 0, "%s: no result" % note)
	check_null(_scene.get_corridor(), "%s: nothing was built" % note)
	check_eq(Engine.max_fps, max_fps_before, "%s: max_fps is untouched" % note)


func _check_number(result: Dictionary, path: String, expected: float) -> void:
	var value: float = BenchResult.number(result, path)
	if is_nan(value):
		fail("%s holds no number" % path)
		return
	check_near(value, expected, TOLERANCE, path)


func _check_problem(overrides: Dictionary, expected_fragment: String) -> void:
	var problems: PackedStringArray = BenchResult.problems_of(Fixture.synthetic_result(overrides))
	var found: bool = false
	for problem: String in problems:
		if problem.contains(expected_fragment):
			found = true
	check(found, "a problem contains <%s>; problems: %s" % [expected_fragment, str(problems)])


func _on_run_finished(exit_code: int, report_line: String) -> void:
	_finish_count += 1
	_exit_code = exit_code
	_report_line = report_line
