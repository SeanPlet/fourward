# Command log of task 01-input-latency-tick-rate

Every command was run from the repository root by the worker; outputs are quoted as printed (terminal
colour codes removed). Exit status 0 unless stated.

## 1. Session 1 (2026-12-24): reading, the offline API reference, the first two modules

### 1.1 Offline API reference

```
$ tools/dev/godot_docs
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
Loading docs...
[... one line per doc folder ...]
Generating new docs...
Deleting docs cache...
```

`Input.parse_input_event(event: InputEvent) -> void`, `Input.flush_buffered_events() -> void`, the member
`Input.use_accumulated_input` and the signals `RenderingServer.frame_post_draw` / `frame_pre_draw` exist
(`.godot/engine_docs/doc/classes/Input.xml` lines 36, 351, 492; `RenderingServer.xml` lines 3891, 3895).
The reference has no descriptions (KI-025): what they do across threads is confirmed by experiment
(section 2).

### 1.2 `LatencyArgs` and `LatencyStats` with their suites

Files: `scripts/benchmark/latency_args.gd`, `scripts/benchmark/latency_stats.gd`,
`tests/benchmark/test_latency_args.gd`, `tests/benchmark/test_latency_stats.gd`.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[   0% ] update_scripts_classes | LatencyArgs
[  20% ] update_scripts_classes | LatencyStats
[ DONE ] update_scripts_classes
[...]
[ DONE ] loading_editor_layout
```

First run of the benchmark suites: one failure in the new suite (the message printed `0.0 to 60.0`,
the test expected `0 to 60`):

```
$ tools/dev/run_tests -- --filter=tests/benchmark
TEST_FAIL res://tests/benchmark/test_latency_args.gd::test_each_refused_form_names_its_reason -- --warmup=61: expected <--warmup needs a number from 0.0 to 60.0, got "61"> (String) to contain <--warmup needs a number from 0 to 60> (String)
TEST_FAIL_MORE res://tests/benchmark/test_latency_args.gd::test_each_refused_form_names_its_reason -- --max-seconds=5: expected <--max-seconds needs a number from 10.0 to 3600.0, got "5"> (String) to contain <--max-seconds needs a number from 10 to 3600> (String)
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=1 skipped=0
TESTS_SUMMARY suites=8 tests=84 failed=1
```

Exit status 1. Fix: the limits are written with `BenchResult.number_text`. Repeat:

```
$ tools/dev/run_tests -- --filter=tests/benchmark
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=4582 since_engine_start_msec=4769
TESTS_INFO passed=84 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=8 tests=84 failed=0
```

### 1.3 Full default run at the end of session 1

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
[... 80 suites, each failed=0 ...]
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
[...]
TESTS_DURATION run_msec=54771 since_engine_start_msec=54953
TESTS_INFO passed=673 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=80 tests=673 failed=0
```

The three `ERROR:` blocks of the output are the deliberate probe errors of
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one), whose tests
pass. No `SCRIPT ERROR:` and no `Parse Error:` line. The default run takes 54.8 s of the 60 s of TD-022:
the suites this task still adds must stay small.

## 2. Experiment: injection from a thread (written, **not run yet**)

`thread_inject_probe.gd` in this folder (rendered, writes nothing). To be run in session 2 with
`tools/dev/godot -s res://development/autonomy/evidence/01-input-latency-tick-rate/thread_inject_probe.gd --resolution 1920x1080`
and its output logged here before the instrument relies on it (plan section 3 item 8).
