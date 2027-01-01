extends "res://tests/harness/suite.gd"
## The comparison tool and the index tool of the benchmark harness
## (scripts/benchmark/bench_compare.gd, bench_index.gd and the entry scripts in
## scripts/benchmark/tools/). The logic is called directly, on synthetic results that hold every
## required value; the tests that need files write them into a work folder and remove it.
## The exit status of the real tool processes is shown by logged commands (docs/BENCHMARKING.md).

const Fixture := preload("res://tests/benchmark/bench_fixture.gd")

const TOLERANCE: float = 0.0000001
const TOOL_FOLDER: String = "res://scripts/benchmark/tools"
const TOOL_SCRIPTS: PackedStringArray = [
	"compare_results.gd", "index_results.gd", "record_stress_traversal.gd",
]
const SHIPPED_BUDGET: String = "res://resources/benchmark/budget_09_reference_targets.json"
## The measured budgets of task 00-performance-baseline (docs/PERFORMANCE_BUDGETS.md section 5).
const SCENE_BUDGET: String = "res://resources/benchmark/budget_phase00_greybox_scene.json"
const SCENE_BUDGET_METRICS: PackedStringArray = [
	"frame_time_ms.p99", "render_counts.draw_calls.mean", "render_counts.draw_calls.max",
	"render_counts.primitives.mean", "render_counts.primitives.max",
	"render_counts.objects.mean", "composition.distinct_materials", "composition.mesh_surfaces",
	"memory.texture_bytes.max", "memory.video_bytes.max", "composition.lights",
	"composition.shadow_casting_lights", "composition.particle_emitters",
	"composition.particle_count", "nodes.count.max", "colliders.collision_shapes",
	"colliders.physics_bodies",
]
const MAX_COLUMNS: int = 100
const SNAKE_CASE_CHARACTERS: String = "abcdefghijklmnopqrstuvwxyz0123456789_"


func tear_down() -> void:
	Fixture.remove_work_folder()


func test_a_delta_is_b_minus_a_with_its_percentage() -> void:
	var result_a: Dictionary = Fixture.synthetic_result()
	var result_b: Dictionary = Fixture.synthetic_result({
		"frame_time_ms.mean": 3.0, "render_counts.draw_calls.mean": 150.0,
		"frame_time_ms.hitches_over_33_ms": 2, "render_gpu_ms.mean": null,
	})
	var rows: Array[Dictionary] = BenchCompare.delta_rows(result_a, result_b)
	check_eq(rows.size(), BenchCompare.METRICS.size(), "one row per metric")
	var mean: Dictionary = _row(rows, "frame_time_ms.mean")
	check_eq(mean.get("unit"), "ms", "unit of the mean frame time")
	check_near(float(mean.get("a", NAN)), 2.0, TOLERANCE, "a")
	check_near(float(mean.get("b", NAN)), 3.0, TOLERANCE, "b")
	check_near(float(mean.get("delta", NAN)), 1.0, TOLERANCE, "delta = b - a")
	check_near(float(mean.get("percent", NAN)), 50.0, TOLERANCE, "delta in percent of a")
	var draw_calls: Dictionary = _row(rows, "render_counts.draw_calls.mean")
	check_near(float(draw_calls.get("delta", NAN)), -150.0, TOLERANCE, "a falling value")
	check_near(float(draw_calls.get("percent", NAN)), -50.0, TOLERANCE, "minus 50 percent")
	var hitches: Dictionary = _row(rows, "frame_time_ms.hitches_over_33_ms")
	check_near(float(hitches.get("delta", NAN)), 2.0, TOLERANCE, "delta from zero")
	check(is_nan(float(hitches.get("percent", 0.0))), "no percentage of zero")
	var gpu: Dictionary = _row(rows, "render_gpu_ms.mean")
	check(is_nan(float(gpu.get("b", 0.0))), "a value that b does not hold")
	check(is_nan(float(gpu.get("delta", 0.0))), "no delta without both values")
	var lines: PackedStringArray = BenchCompare.delta_table(rows)
	check_eq(lines.size(), rows.size() + 2, "a header, a rule and one line per metric")
	for line: String in lines:
		check_eq(line.length(), lines[0].length(), "aligned line: %s" % line)
	check_eq(_cells(lines, "frame_time_ms.mean "), PackedStringArray([
			"frame_time_ms.mean", "ms", "2", "3", "+1", "+50"]), "the line of the mean")
	check_eq(_cells(lines, "render_counts.draw_calls.mean "), PackedStringArray([
			"render_counts.draw_calls.mean", "calls", "300", "150", "-150", "-50"]), "draw calls")
	check_eq(_cells(lines, "render_gpu_ms.mean "), PackedStringArray([
			"render_gpu_ms.mean", "ms", "0.8", "-", "-", "-"]), "a missing value")


func test_differing_conditions_are_named() -> void:
	var result_a: Dictionary = Fixture.synthetic_result()
	var result_b: Dictionary = Fixture.synthetic_result({
		"context.preset": "heavy", "context.layers": ["track"],
		"context.render_scale.applied": 2.0, "context.label": "other",
	})
	check_eq(BenchCompare.condition_differences(result_a, result_b), PackedStringArray([
		"render_scale: 1 -> 2", "preset: representative -> heavy",
		"layers: track,facades,crowd,skyline,train,racers,fx -> track",
	]), "differences")
	check_eq(BenchCompare.condition_differences(result_a, result_a).size(), 0, "the same run")
	check_contains(BenchCompare.describe(result_b), "preset=heavy layers=track ")
	check_contains(BenchCompare.describe(result_a), " viewport=1920x1080 ")
	check_contains(BenchCompare.describe(result_a), " layers=all ")


func test_a_budget_is_checked_before_it_is_used() -> void:
	var good: Dictionary = _budget([{"metric": "frame_time_ms.mean", "max": 8.33}])
	check_eq(BenchCompare.budget_problems(good).size(), 0, "a usable budget")
	_check_budget_problem({"schema": "something"}, "schema is \"something\"")
	_check_budget_problem({"schema": BenchCompare.BUDGET_SCHEMA, "limits": []}, "has no name")
	_check_budget_problem({"schema": BenchCompare.BUDGET_SCHEMA, "name": "x"}, "no list of limits")
	_check_budget_problem(_budget([]), "the list of limits is empty")
	_check_budget_problem(_budget(["fast"]), "limit 0 is not an object")
	_check_budget_problem(_budget([{"max": 1}]), "limit 0 names no metric")
	_check_budget_problem(_budget([{"metric": "a.b"}]), "limit 0 has neither max nor min")
	_check_budget_problem(_budget([good["limits"][0], {"metric": "a.b", "max": "fast"}]),
			"limit 1: max is not a number")


func test_a_result_is_checked_against_each_limit() -> void:
	var result: Dictionary = Fixture.synthetic_result({
		"frame_time_ms.mean": 8.0, "frame_time_ms.one_percent_low_fps": 95.0,
		"render_counts.draw_calls.max": 500, "frame_time_ms.p99": 3.0,
	})
	var budget: Dictionary = _budget([
		{"metric": "frame_time_ms.mean", "max": 8.33},
		{"metric": "frame_time_ms.one_percent_low_fps", "min": 90},
		{"metric": "render_counts.draw_calls.max", "max": 500},
		{"metric": "frame_time_ms.p99", "max": 2.0, "min": 1.0},
		{"metric": "no.such.metric", "max": 1},
	])
	var outcome: Dictionary = BenchCompare.check_budget(result, budget)
	var rows: Array[Dictionary] = outcome["rows"]
	check_eq(outcome["limits"], 6, "bounds checked: one per max and per min")
	check_eq(outcome["breaches"], 2, "breaches: p99 above its max, and the missing metric")
	check_eq(_statuses(rows), PackedStringArray(["ok", "ok", "ok", "BREACH", "ok", "MISSING"]),
			"status per bound")
	check_near(float(rows[0]["headroom"]), 0.33, TOLERANCE, "headroom below a max")
	check_near(float(rows[1]["headroom"]), 5.0, TOLERANCE, "headroom above a min")
	check_near(float(rows[2]["headroom"]), 0.0, TOLERANCE, "a value equal to its limit is inside")
	check_near(float(rows[3]["headroom"]), -1.0, TOLERANCE, "a breach has negative headroom")
	var lines: PackedStringArray = BenchCompare.budget_table(rows)
	check_eq(_cells(lines, "frame_time_ms.p99 "), PackedStringArray([
			"frame_time_ms.p99", "max", "2", "3", "-1", "BREACH"]), "the line of the breach")
	check_eq(_cells(lines, "frame_time_ms.mean "), PackedStringArray([
			"frame_time_ms.mean", "max", "8.33", "8", "+0.33", "ok"]), "a line inside the budget")
	var unmeasured: Dictionary = BenchCompare.check_budget(Fixture.invalid_result(), budget)
	var unmeasured_rows: Array[Dictionary] = unmeasured["rows"]
	check_eq(unmeasured["breaches"], 6, "an invalid measurement breaches every bound")
	for row: Dictionary in unmeasured_rows:
		check_eq(row["status"], "NOT MEASURED", "status of %s" % str(row["metric"]))
		check(is_nan(float(row["value"])), "no value of an invalid measurement is shown")


func test_the_shipped_budget_holds_the_targets_of_09_unmodified() -> void:
	var budget: Dictionary = BenchCompare.load_budget(SHIPPED_BUDGET)
	if not check(not budget.has("load_error"), "it loads: %s" % str(budget.get("load_error", ""))):
		return
	check_eq(budget.get("provisional"), true, "marked provisional")
	var limits: Array = budget["limits"]
	check_eq(limits.size(), 2, "limits")
	var mean_fps: Dictionary = limits[0]
	var low_fps: Dictionary = limits[1]
	check_eq(mean_fps.get("metric"), "frame_time_ms.mean_fps", "first metric")
	check_near(float(mean_fps.get("min", NAN)), 120.0, TOLERANCE, "120 FPS")
	check_near(1000.0 / 120.0, 8.33, 0.005, "120 FPS is the 8.33 ms frame of 09")
	check_eq(low_fps.get("metric"), "frame_time_ms.one_percent_low_fps", "second metric")
	check_near(float(low_fps.get("min", NAN)), 90.0, TOLERANCE, "1% low of at least 90 FPS")
	var on_target: Dictionary = Fixture.synthetic_result({
		"frame_time_ms.mean_fps": 120.0, "frame_time_ms.one_percent_low_fps": 90.0,
	})
	check_eq(BenchCompare.check_budget(on_target, budget)["breaches"], 0, "exactly on target")
	var below: Dictionary = Fixture.synthetic_result({
		"frame_time_ms.mean_fps": 119.99, "frame_time_ms.one_percent_low_fps": 90.0,
	})
	check_eq(BenchCompare.check_budget(below, budget)["breaches"], 1, "just below 120 FPS")


func test_the_measured_scene_budget_is_provisional_and_holds_upper_limits_only() -> void:
	var budget: Dictionary = BenchCompare.load_budget(SCENE_BUDGET)
	if not check(not budget.has("load_error"), "it loads: %s" % str(budget.get("load_error", ""))):
		return
	check_eq(budget.get("provisional"), true, "marked provisional")
	var limits: Array = budget["limits"]
	var metrics: PackedStringArray = PackedStringArray()
	for entry: Variant in limits:
		var limit: Dictionary = entry
		var metric: String = str(limit.get("metric"))
		check(not metrics.has(metric), "%s is limited once" % metric)
		metrics.append(metric)
		check(limit.has("max") and not limit.has("min"), "%s has an upper limit only" % metric)
	check_eq(metrics.size(), SCENE_BUDGET_METRICS.size(), "limits")
	for metric: String in SCENE_BUDGET_METRICS:
		check(metrics.has(metric), "it limits %s" % metric)
	var frame: Dictionary = limits[0]
	check_eq(frame.get("metric"), "frame_time_ms.p99", "first metric")
	check_near(float(frame.get("max", NAN)), 8.33 / 2.0, TOLERANCE,
			"one half of the 8.33 ms frame of 09 is unreserved (A-041)")
	var rows: Array[Dictionary] = BenchCompare.check_budget(
			Fixture.synthetic_result(), budget)["rows"]
	check_eq(rows.size(), limits.size(), "one row per limit")
	for row: Dictionary in rows:
		check(str(row["status"]) != "MISSING", "a result holds %s" % row["metric"])
	var outcome: Dictionary = BenchCompare.check_budget(Fixture.invalid_result(), budget)
	check_eq(outcome["breaches"], limits.size(), "a headless result breaches every limit")


func test_the_tool_compares_two_result_files_with_exit_code_0() -> void:
	Fixture.make_work_folder()
	var path_a: String = Fixture.write_json("a.json", Fixture.synthetic_result())
	var path_b: String = Fixture.write_json("b.json", Fixture.synthetic_result({
		"frame_time_ms.mean": 3.0, "context.preset": "heavy",
	}))
	var outcome: Dictionary = BenchCompare.run(["--a=" + path_a, "--b=" + path_b])
	var lines: PackedStringArray = outcome["lines"]
	check_eq(outcome["exit_code"], 0, "exit code: %s" % str(lines))
	check_eq(lines[0], "BENCH_COMPARE a=%s b=%s" % [path_a, path_b], "first line")
	check(lines.has("condition differs: preset: representative -> heavy"), "the differing preset")
	check_eq(_cells(lines, "frame_time_ms.mean "), PackedStringArray([
			"frame_time_ms.mean", "ms", "2", "3", "+1", "+50"]), "the line of the mean")
	check_eq(lines[lines.size() - 1], "BENCH_COMPARE_OK metrics=%d condition_differences=1"
			% BenchCompare.METRICS.size(), "last line")


func test_the_tool_exits_with_1_on_a_budget_breach() -> void:
	Fixture.make_work_folder()
	var result_path: String = Fixture.write_json("result.json", Fixture.synthetic_result())
	var inside: Dictionary = BenchCompare.run([
		"--result=" + result_path, "--budget=" + SHIPPED_BUDGET,
	])
	var inside_lines: PackedStringArray = inside["lines"]
	check_eq(inside["exit_code"], 0, "inside the budget: %s" % str(inside_lines))
	check_eq(inside_lines[inside_lines.size() - 1], "BENCH_BUDGET_OK limits=2 breaches=0",
			"last line")
	var strict_path: String = Fixture.write_json("strict.json", _budget([
		{"metric": "frame_time_ms.mean_fps", "min": 1000},
		{"metric": "frame_time_ms.p99", "max": 16.0},
	]))
	var breach: Dictionary = BenchCompare.run([
		"--result=" + result_path, "--budget=" + strict_path,
	])
	var breach_lines: PackedStringArray = breach["lines"]
	check_eq(breach["exit_code"], 1, "a breach: %s" % str(breach_lines))
	check_eq(breach_lines[breach_lines.size() - 1], "BENCH_BUDGET_BREACH limits=2 breaches=1",
			"last line")
	check_eq(_cells(breach_lines, "frame_time_ms.mean_fps "), PackedStringArray([
			"frame_time_ms.mean_fps", "min", "1000", "500", "-500", "BREACH"]), "the breach")
	var headless_path: String = Fixture.write_json("headless.json", Fixture.invalid_result())
	var unmeasured: Dictionary = BenchCompare.run([
		"--result=" + headless_path, "--budget=" + SHIPPED_BUDGET,
	])
	var unmeasured_lines: PackedStringArray = unmeasured["lines"]
	check_eq(unmeasured["exit_code"], 1, "an invalid measurement never passes a budget")
	check(_any_contains(unmeasured_lines, "is not a valid rendering measurement"), "the reason")
	check_eq(unmeasured_lines[unmeasured_lines.size() - 1],
			"BENCH_BUDGET_BREACH limits=2 breaches=2", "last line")


func test_the_tool_refuses_what_it_cannot_compare_with_exit_code_2() -> void:
	Fixture.make_work_folder()
	var good: String = Fixture.write_json("good.json", Fixture.synthetic_result())
	var headless: String = Fixture.write_json("headless.json", Fixture.invalid_result())
	var missing: String = Fixture.work_path("missing.json")
	_check_compare_refused([], "usage: --a=")
	_check_compare_refused(["--a=" + good], "usage: --a=")
	_check_compare_refused(["--a=" + good, "--b=" + good, "--budget=" + SHIPPED_BUDGET], "usage:")
	_check_compare_refused(["--bogus"], "unknown argument: --bogus")
	_check_compare_refused(["--a=" + good, "--b=" + good, "stray"], "unexpected argument: stray")
	_check_compare_refused(["--a=" + missing, "--b=" + good], "missing.json: file not found")
	_check_compare_refused(["--a=" + good, "--b=" + headless],
			"headless.json is not a valid rendering measurement (headless display server")
	_check_compare_refused(["--a=" + SHIPPED_BUDGET, "--b=" + good], "not a benchmark result")
	_check_compare_refused(["--result=" + good, "--budget=" + good], "schema is")
	_check_compare_refused(["--result=" + good, "--budget=" + missing], "file not found")


func test_the_index_lists_every_file_and_aggregates_only_valid_warm_runs() -> void:
	var entries: Array[Dictionary] = _index_entries()
	check_eq(BenchIndex.count(entries), {"valid": 5, "invalid": 1, "unreadable": 2}, "counts")
	var records: Array[Dictionary] = BenchIndex.aggregate(entries)
	check_eq(records.size(), 2, "configurations with a valid warm run")
	if records.size() != 2:
		return
	check_eq(records[0]["runs"], 3, "warm runs of the first configuration")
	check_eq(records[0]["files"], PackedStringArray([
			"a_warm1.json", "a_warm2.json", "a_warm3.json"]), "its files: no cold or invalid run")
	var metrics: Dictionary = records[0]["metrics"]
	_check_spread(metrics, "Mean ms", 3.0, 2.0, 4.0)
	_check_spread(metrics, "p99 ms", 5.0, 3.0, 9.0)
	check(not metrics.has("Frames"), "the frame count is not aggregated")
	check_eq(records[1]["runs"], 1, "warm runs of the heavy configuration")
	entries.append(BenchIndex.entry_of("a_warm4.json", Fixture.synthetic_result({
		"frame_time_ms.mean": 10.0, "frame_time_ms.p99": 20.0,
	})))
	var four: Dictionary = BenchIndex.aggregate(entries)[0]["metrics"]
	_check_spread(four, "Mean ms", 3.0, 2.0, 10.0)
	var relabelled: Dictionary = Fixture.synthetic_result({"context.label": "x"})
	var same: String = BenchIndex.configuration_key(relabelled)
	check_eq(same, BenchIndex.configuration_key(Fixture.synthetic_result()),
			"the label is not part of a configuration")
	for path: String in [
		"context.preset", "context.density", "context.quality.name", "context.seed",
		"context.render_scale.applied", "context.rendering_driver", "context.gpu_name",
		"context.engine_build_type", "run.duration_seconds", "context.root_viewport_size",
	]:
		check_ne(BenchIndex.configuration_key(Fixture.synthetic_result({path: "other"})), same,
				"%s is part of a configuration" % path)
	for path: String in ["context.simulation", "context.hud"]:
		var off: Dictionary = Fixture.synthetic_result({path: "off"})
		check_ne(BenchIndex.configuration_key(off), same, "%s off is another configuration" % path)
		check_eq(BenchIndex.configuration_key(Fixture.synthetic_result({path: "on"})), same,
				"%s on keeps the key of a result without the switch" % path)
		check(BenchIndex.layers_cell(off).ends_with(" off"), "the layers cell names %s" % path)
	check_eq(BenchIndex.layers_cell(Fixture.synthetic_result()), "all", "no switch: no suffix")
	check_eq(BenchIndex.layers_cell(Fixture.synthetic_result({"context.hud": "off"})),
			"all; HUD off", "the layers cell of a run with the HUD off")


func test_the_index_text_shows_invalid_runs_without_their_numbers() -> void:
	var text: String = BenchIndex.build_markdown("res://bench", _index_entries())
	var lines: PackedStringArray = text.split("\n")
	check_contains(text, "Folder: `res://bench`.")
	check_contains(text,
			"Result files: 8. Valid rendering measurements: 5. Invalid: 1. Unreadable: 2.")
	check_contains(text, "- **E1**: Test CPU, 12 logical cores, 32 GiB RAM; TestOS 1.0; Test GPU,"
			+ " driver 1.2.3; Godot 4.8-stable, debug build")
	check(not text.contains("**E2**"), "one machine and engine build")
	for file: String in [
		"a_warm1.json", "a_warm2.json", "a_warm3.json", "b_cold.json", "c_heavy.json",
		"d_headless.json", "e_broken.json", "f_budget.json",
	]:
		check(_line_starting(lines, "| `%s` |" % file) != "", "a run row for %s" % file)
	var headless: String = _line_starting(lines, "| `d_headless.json` |")
	check_contains(headless, "**INVALID**: headless display server: nothing is rendered")
	check(not headless.contains("6.9"), "no number of the invalid run: %s" % headless)
	check_contains(_line_starting(lines, "| `e_broken.json` |"), "**UNREADABLE**: not JSON")
	check_contains(_line_starting(lines, "| `f_budget.json` |"),
			"**UNREADABLE**: not a benchmark result")
	var warm: String = _line_starting(lines, "| `a_warm1.json` |")
	check_contains(warm, "| synthetic | 2026-12-22T10:00:00 | E1 | forward_plus / d3d12 |"
			+ " 1920x1080 | representative | all | 1 | high (provisional) | 1 | warm | valid |"
			+ " 1000 | 2 | 2 | 2.5 | 3 |")
	check_contains(_line_starting(lines, "| `b_cold.json` |"), "| cold | valid |")
	var first: String = _line_starting(lines, "| E1 | forward_plus | d3d12 | 1920x1080 |"
			+ " representative |")
	check_contains(first, "| 3 | 3 (2–4) |")
	check_contains(first, "| 5 (3–9) |")
	check_contains(first, "| `a_warm1.json`, `a_warm2.json`, `a_warm3.json` |")
	check(not first.contains("50"), "the cold run is not in the warm aggregate: %s" % first)
	check_contains(_line_starting(lines, "| E1 | forward_plus | d3d12 | 1920x1080 | heavy |"),
			"| 1 (needs 3) | 6 (6–6) |")
	var header_cells: int = 0
	for line: String in lines:
		if line.begins_with("| File |") or line.begins_with("| Env |"):
			header_cells = line.count("|")
		elif line.begins_with("|"):
			check_eq(line.count("|"), header_cells, "cells of the row: %s" % line.substr(0, 60))
	var outside: String = BenchIndex.build_markdown("D:/private/bench", _index_entries())
	check_contains(outside, "Folder: `<outside-res>/bench`.")
	check(not outside.contains("private"), "no folder outside res:// in the index")


func test_the_index_tool_writes_the_index_file() -> void:
	Fixture.make_work_folder()
	Fixture.write_json("run_1.json", Fixture.synthetic_result({"frame_time_ms.mean": 2.0}))
	Fixture.write_json("run_2.json", Fixture.synthetic_result({"frame_time_ms.mean": 4.0}))
	Fixture.write_json("run_headless.json", Fixture.invalid_result())
	Fixture.write_text("notes.txt", "not a result")
	var index_path: String = Fixture.work_path("INDEX.md")
	var outcome: Dictionary = BenchIndex.run(["--dir=" + Fixture.WORK_FOLDER])
	var lines: PackedStringArray = outcome["lines"]
	check_eq(outcome["exit_code"], 0, "exit code: %s" % str(lines))
	check_eq(lines, PackedStringArray([
		"BENCH_INDEX_OK files=3 valid=2 invalid=1 unreadable=0 warm_configurations=1 out=%s"
				% index_path,
	]), "the one line of the tool")
	if check(FileAccess.file_exists(index_path), "INDEX.md was written into the folder"):
		var text: String = FileAccess.get_file_as_string(index_path)
		for file: String in ["run_1.json", "run_2.json", "run_headless.json"]:
			check_contains(text, "| `%s` |" % file)
		check(not text.contains("notes.txt"), "a file that is not JSON is left out")
		check_contains(text, "| 2 (needs 3) | 2 (2–4) |")
	var other_path: String = Fixture.work_path("other.md")
	var other: Dictionary = BenchIndex.run(["--dir=" + Fixture.WORK_FOLDER, "--out=" + other_path])
	check_eq(other["exit_code"], 0, "exit code with --out")
	check(FileAccess.file_exists(other_path), "the index at the --out path")
	_check_index_refused([], "--dir is missing")
	_check_index_refused(["--bogus"], "unknown argument: --bogus")
	_check_index_refused(["--dir=res://tests/benchmark/no_such_folder"], "folder not found")
	_check_index_refused(["--dir=" + Fixture.WORK_FOLDER, "--out=index.txt"], "ends with .md")
	Fixture.make_work_folder()
	_check_index_refused(["--dir=" + Fixture.WORK_FOLDER], "no result file (*.json)")


func test_the_tool_entry_scripts_follow_the_script_conventions() -> void:
	# docs/TECHNICAL_PLAN.md TD-025: the folder holds a `.gdignore` file, so the hygiene suite
	# leaves it out, and this test applies the same rules to its scripts (the recorder of task
	# 03-phase03-performance is an entry of a kit in tests/benchmark).
	check(FileAccess.file_exists(TOOL_FOLDER.path_join(".gdignore")), "the folder has a .gdignore")
	var found: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(TOOL_FOLDER):
		if file.ends_with(".gd"):
			found.append(file)
	found.sort()
	check_eq(found, TOOL_SCRIPTS, "scripts in the tool folder")
	var silencer: String = "@warning" + "_ignore"
	for file: String in TOOL_SCRIPTS:
		var path: String = TOOL_FOLDER.path_join(file)
		var script: GDScript = load(path) as GDScript
		var errors: PackedStringArray = take_engine_errors()
		check_eq(errors.size(), 0, "%s loads without an engine error: %s" % [file, str(errors)])
		if check_not_null(script, "%s is a GDScript" % file):
			check(script.can_instantiate(), "%s compiles" % file)
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		check_eq(lines[0].trim_suffix("\r"), "extends SceneTree", "%s is an entry script" % file)
		check(lines.size() < 40, "%s holds no logic of its own: %d lines" % [file, lines.size()])
		var findings: PackedStringArray = PackedStringArray()
		for index: int in lines.size():
			var line: String = lines[index].trim_suffix("\r")
			var indentation: String = line.substr(0, line.length() - line.lstrip(" \t").length())
			if indentation.contains(" "):
				findings.append("line %d is indented with spaces" % (index + 1))
			if line.length() + line.count("\t") * 3 > MAX_COLUMNS:
				findings.append("line %d is wider than %d columns" % [index + 1, MAX_COLUMNS])
			if line.contains(silencer) and line.contains("untyped_declaration"):
				findings.append("line %d silences the typing rule" % (index + 1))
		for character: String in file.get_basename():
			if not SNAKE_CASE_CHARACTERS.contains(character):
				findings.append("the file name is not snake_case")
				break
		check_eq(findings.size(), 0, "%s: %s" % [file, str(findings)])


func _budget(limits: Array) -> Dictionary:
	return {"schema": BenchCompare.BUDGET_SCHEMA, "name": "test budget", "limits": limits}


## Three warm runs of one configuration, a cold run of it, a warm run of another preset, a
## headless run, a file that is not JSON and a JSON file that is not a result.
func _index_entries() -> Array[Dictionary]:
	return [
		BenchIndex.entry_of("a_warm1.json", Fixture.synthetic_result({
			"frame_time_ms.mean": 2.0, "frame_time_ms.p99": 3.0})),
		BenchIndex.entry_of("a_warm2.json", Fixture.synthetic_result({
			"frame_time_ms.mean": 4.0, "frame_time_ms.p99": 9.0})),
		BenchIndex.entry_of("a_warm3.json", Fixture.synthetic_result({
			"frame_time_ms.mean": 3.0, "frame_time_ms.p99": 5.0})),
		BenchIndex.entry_of("b_cold.json", Fixture.synthetic_result({
			"frame_time_ms.mean": 50.0, "context.run_kind": "cold"})),
		BenchIndex.entry_of("c_heavy.json", Fixture.synthetic_result({
			"frame_time_ms.mean": 6.0, "context.preset": "heavy"})),
		BenchIndex.entry_of("d_headless.json", Fixture.invalid_result({
			"frame_time_ms.mean": 6.9})),
		BenchIndex.entry_of("e_broken.json", {"load_error": "not JSON (line 0: broken)"}),
		BenchIndex.entry_of("f_budget.json", {"schema": BenchCompare.BUDGET_SCHEMA}),
	]


func _row(rows: Array[Dictionary], metric: String) -> Dictionary:
	for row: Dictionary in rows:
		if str(row["metric"]) == metric:
			return row
	fail("no row for the metric %s" % metric)
	return {}


func _statuses(rows: Array[Dictionary]) -> PackedStringArray:
	var statuses: PackedStringArray = PackedStringArray()
	for row: Dictionary in rows:
		statuses.append(str(row["status"]))
	return statuses


func _line_starting(lines: PackedStringArray, start: String) -> String:
	for line: String in lines:
		if line.begins_with(start):
			return line
	return ""


## The cells of the table line that begins with `start`, split at the spaces.
func _cells(lines: PackedStringArray, start: String) -> PackedStringArray:
	return _line_starting(lines, start).split(" ", false)


func _any_contains(lines: PackedStringArray, fragment: String) -> bool:
	for line: String in lines:
		if line.contains(fragment):
			return true
	return false


func _check_spread(
		metrics: Dictionary, title: String, median: float, lowest: float, highest: float
) -> void:
	if not check(metrics.has(title), "the column %s is aggregated" % title):
		return
	var spread: Dictionary = metrics[title]
	check_near(float(spread["median"]), median, TOLERANCE, "%s: median by nearest rank" % title)
	check_near(float(spread["min"]), lowest, TOLERANCE, "%s: min" % title)
	check_near(float(spread["max"]), highest, TOLERANCE, "%s: max" % title)


func _check_budget_problem(budget: Dictionary, expected_fragment: String) -> void:
	check(_any_contains(BenchCompare.budget_problems(budget), expected_fragment),
			"a problem contains <%s>: %s"
			% [expected_fragment, str(BenchCompare.budget_problems(budget))])


func _check_compare_refused(arguments: PackedStringArray, expected_fragment: String) -> void:
	var outcome: Dictionary = BenchCompare.run(arguments)
	var lines: PackedStringArray = outcome["lines"]
	var note: String = "arguments %s" % str(arguments)
	check_eq(outcome["exit_code"], 2, "%s: exit code" % note)
	check_eq(lines.size(), 1, "%s: one line" % note)
	check(lines[0].begins_with("BENCH_COMPARE_ERROR "), "%s: start of <%s>" % [note, lines[0]])
	check_contains(lines[0], expected_fragment, note)


func _check_index_refused(arguments: PackedStringArray, expected_fragment: String) -> void:
	var outcome: Dictionary = BenchIndex.run(arguments)
	var lines: PackedStringArray = outcome["lines"]
	var note: String = "arguments %s" % str(arguments)
	check_eq(outcome["exit_code"], 2, "%s: exit code" % note)
	check_eq(lines.size(), 1, "%s: one line" % note)
	check(lines[0].begins_with("BENCH_INDEX_ERROR "), "%s: start of <%s>" % [note, lines[0]])
	check_contains(lines[0], expected_fragment, note)
