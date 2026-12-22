# Commands of task 00-benchmark-harness

Every command was run from the repository root. Each section gives the exact command, its real output (or the
excerpt that is named as one) and the exit status that the tool reported. **This file is not finished: the task
is still in progress (see `development/autonomy/handovers/00-benchmark-harness.md`).**

## Session 2 (2026-12-22)

State of the tree for the three commands below: the eleven class scripts of `scripts/benchmark/`
(`bench_actors`, `bench_args`, `bench_census`, `bench_context`, `bench_corridor`, `bench_kit`, `bench_preset`,
`bench_quality_profile`, `bench_recorder`, `bench_result`, `bench_stats`), `scripts/benchmark/benchmark.gd`,
`scenes/benchmark/benchmark.tscn` and the five data files of `resources/benchmark/` exist. No tool script, no
test of `tests/benchmark/` and no document exists yet.

### 1. Import

Command:

```
tools/dev/import
```

Exit status: 0. Output, excerpt: the block that registers the global classes. The terminal colour escape
sequences of the progress lines are left out; nothing else is changed. The output held no `ERROR`,
`SCRIPT ERROR:` or `Parse Error:` line.

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] update_scripts_classes | Started Registering global classes... (12 steps)
[   0% ] update_scripts_classes |
[   7% ] update_scripts_classes | BenchActors
[  15% ] update_scripts_classes | BenchArgs
[  23% ] update_scripts_classes | BenchCensus
[  30% ] update_scripts_classes | BenchContext
[  38% ] update_scripts_classes | BenchCorridor
[  46% ] update_scripts_classes | BenchKit
[  53% ] update_scripts_classes | BenchPreset
[  61% ] update_scripts_classes | BenchQualityProfile
[  69% ] update_scripts_classes | BenchRecorder
[  76% ] update_scripts_classes | BenchResult
[  84% ] update_scripts_classes | BenchStats
[ DONE ] update_scripts_classes
```

### 2. First headless run of the benchmark scene (a shake-out, not a measurement)

Command:

```
tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=shakeout
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false label=shakeout preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=6.9 median_ms=6.9 p95_ms=7.124 p99_ms=7.136 max_ms=7.161 low1_fps=139.89 hitch33=0 hitch50=0 cpu_ms=0.0 gpu_ms=0.0 draw_calls=0.0 primitives=0.0 hash=44cf883333f4 out=-
```

What it shows: the scene compiles, builds the corridor, runs its phases and quits by itself with one
`BENCH_RESULT` line. The run is headless, so the line says `valid=false`: the numbers are the throttled main
loop of a headless run (about 145 iterations per second) and are **not** a rendering measurement. No `--out`
was given, so no result file was written; the headless run that the acceptance criteria ask for (with a result
file and its reason) is still to be made.

### 3. Tests

Command:

```
tools/dev/run_tests
```

Exit status: 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=627 since_engine_start_msec=808
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=8 tests=70 failed=0
```

What it shows: the eight existing suites still pass with the new scripts in the tree. The hygiene suite loaded
every new script of `scripts/benchmark/` without an engine error (typing rule, tabs, 100 columns, class cache).
**No suite of `tests/benchmark/` exists yet**, so nothing of the benchmark code is unit-tested so far.
