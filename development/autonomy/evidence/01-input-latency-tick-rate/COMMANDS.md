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

## 2. Experiment: injection from a thread (session 2, 2026-12-24)

`thread_inject_probe.gd` in this folder (rendered, writes nothing; frame cap 120, VSync off). Part A
injects 60 presses with `Input.parse_input_event` from a second `Thread` at seeded delays of 3 to 21 ms
(seed 20261224), part B 10 presses from the main thread inside `_process`. Rendered run on the unlocked
desktop:

```
$ tools/dev/godot -s res://development/autonomy/evidence/01-input-latency-tick-rate/thread_inject_probe.gd --resolution 1920x1080
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

THREAD_INJECT_PROBE use_accumulated_input=true agile_flushing=false fps_cap=120
PART thread injected=60 received=60 duplicates=0 on_main_thread=60 wait_us_min=140 wait_us_median=3539 wait_us_max=8270 frames_later_min=1 frames_later_max=1 arrived_before_handling_process=60 phase_tenths=[3, 5, 4, 3, 7, 10, 10, 9, 3, 6]
PART main injected=10 received=10 duplicates=0 on_main_thread=10 wait_us_min=8084 wait_us_median=8352 wait_us_max=8355 frames_later_min=1 frames_later_max=1 arrived_before_handling_process=10 phase_tenths=[10, 0, 0, 0, 0, 0, 0, 0, 0, 0]
```

What the pinned engine does, as observed (plan section 3 item 8):

- `Input.parse_input_event` may be called from a second thread: all 60 presses arrived, none twice, and
  every one reached `_input` **on the main thread** (`on_main_thread=60`). With
  `Input.use_accumulated_input` on (the default) the call only buffers the event.
- A buffered event reaches `_input` in the next main-loop iteration, before the `_process` of that frame
  (`frames_later` 1 for every press, `arrived_before_handling_process=60`).
- Injections from the thread fall over the whole frame interval (`phase_tenths`: every tenth of the
  8.33 ms interval holds 3 to 10 of the 60 presses), and the wait until the frame that reads them ranges
  from 0.14 ms to 8.27 ms: **the thread spreads the presses over the frame phase.**
- Injections from the main thread all fall into the first tenth of the frame and always wait a whole
  frame interval (8.08 to 8.36 ms): they cannot be spread over the frame phase.

Decision for the instrument (task item 2): it injects from a thread at seeded times (`--inject=thread`,
the default). No allowance is added to those samples (`allowance_usec` 0). The mode `--inject=main` stays
for comparison; its samples carry the full frame interval of the condition as the labelled allowance.

## 3. Session 2: the instrument, the boot target, the debug read-out and their suites

Files: `scripts/benchmark/latency_probe.gd` (+ `scenes/benchmark/latency_probe.tscn`),
`latency_injector.gd`, `latency_cost.gd`, `LatencyArgs` (`--mode`, `--cost-frames`),
`scripts/boot/boot.gd` (target `latency`), `scripts/app/game_manager.gd`
(`simulation_config_override`), `scripts/debug/state_readout.gd`, `scripts/debug/debug_tools.gd` (F4),
suites `tests/boot/test_boot_scene.gd` (2 new tests), `tests/benchmark/test_latency_args.gd`,
`tests/benchmark/test_latency_probe.gd`, `tests/debug/test_state_readout.gd`.

```
$ tools/dev/import
[...]
[   0% ] update_scripts_classes | GameManager
[  12% ] update_scripts_classes | LatencyArgs
[  25% ] update_scripts_classes | LatencyCost
[  37% ] update_scripts_classes | LatencyInjector
[  50% ] update_scripts_classes | LatencyProbe
[...]
$ tools/dev/run_tests -- --filter=tests/boot
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TESTS_DURATION run_msec=3729 since_engine_start_msec=3913
TESTS_SUMMARY suites=1 tests=17 failed=0
```

First rendered trial on the editor binary (20 presses; fewer than 300, so not a condition; the file is
kept as `latency/trials/trial_01.json`):

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --injections=20 --label=trial --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/trials/trial_01.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=false build=editor mode=latency tick_rate=60 fps_cap=120 presses=20 p50_ms=7.205 p95_ms=16.128 p99_ms=17.618 max_ms=17.618 l2_exceptions=0 l3=pass(recorded) invalid="fewer than 300 presses: not a condition of plan section 4.2"
```

After the read-out and the suites, `tools/dev/import` (adds `DebugTools`, `StateReadout`), then the full
default run: one failure, three lines over the 100 columns of `tests/hygiene/test_scripts.gd`:

```
$ tools/dev/run_tests
[... 82 suites ...]
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/benchmark/latency_cost.gd:59 has 103 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE [...] res://tests/benchmark/test_latency_probe.gd:27 has 101 columns [...]
TEST_FAIL_MORE [...] res://tests/benchmark/test_latency_probe.gd:67 has 102 columns [...]
TESTS_DURATION run_msec=54763 since_engine_start_msec=54949
TESTS_INFO passed=678 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=82 tests=679 failed=1
```

Exit status 1. The three lines were wrapped; then:

```
$ tools/dev/run_tests -- --filter=tests/hygiene
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=7 failed=0
```

## 4. Condition runs on the editor binary (session 2, in progress)

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=120 --max-seconds=560 --label=editor_60tps_cap120 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_60tps_cap120.json
LATENCY_RESULT valid=true build=editor mode=latency tick_rate=60 fps_cap=120 presses=300 p50_ms=9.722 p95_ms=17.442 p99_ms=18.021 max_ms=18.511 l2_exceptions=0 l3=pass(recorded)
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=60 --max-seconds=560 --label=editor_60tps_cap60 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_60tps_cap60.json
LATENCY_RESULT valid=true build=editor mode=latency tick_rate=60 fps_cap=60 presses=300 p50_ms=9.22 p95_ms=17.017 p99_ms=18.223 max_ms=18.499 l2_exceptions=2 l3=pass(recorded)
```

(Each run also printed the two engine lines `Godot Engine v4.8.stable.steam.6b1d9928d - ...` and
`D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`.) The two exceptions of
the cap-60 run (samples 215, 250): edge in the right tick, the action did not start, and the drawn racer
changed before. The instrument was then extended to record the racer's mode and recovery when the edge
tick begins (`mode_at_edge`, `recovery_at_edge`, `scheduled_tick`). These two files come from the version
before that and are kept; the re-runs carry the suffix `_r2`.

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=60 --max-seconds=560 --label=editor_60tps_cap60_r2 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_60tps_cap60_r2.json
LATENCY_RESULT valid=true build=editor mode=latency tick_rate=60 fps_cap=60 presses=300 p50_ms=12.984 p95_ms=29.979 p99_ms=34.181 max_ms=34.345 l2_exceptions=3 l3=fail(recorded)
```

The three exceptions of `_r2` (samples 110, 151, 223) each carry the note `the racer was not calm when the
edge tick began (GROUNDED, recovery MINOR)`: a minor hit landed during the seeded injection delay, and 01
starts no action in a recovery. The edge was in the first tick after the arrival every time.

Per-action summary (`latency_summary.gd` in this folder):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd
SUMMARY editor_60tps_cap120.json build=editor mode=latency tps=60.0 cap=120.0 valid=true n=300.0 p50=9.722 p95=17.442 p99=18.021 max=18.511 l2_exc=0 lost=0.0 doubled=0.0 fps=120.0
  LAGS(0,1,2+) slide=[81, 0, 0] jump=[83, 0, 0] lane_left=[68, 0, 0] lane_right=[68, 0, 0]
SUMMARY editor_60tps_cap60.json build=editor mode=latency tps=60.0 cap=60.0 valid=true n=300.0 p50=9.22 p95=17.017 p99=18.223 max=18.499 l2_exc=2 lost=0.0 doubled=0.0 fps=60.0
  LAGS(0,1,2+) slide=[77, 0, 0] jump=[79, 0, 0] lane_left=[74, 0, 0] lane_right=[70, 0, 0]
SUMMARY editor_60tps_cap60_r2.json build=editor mode=latency tps=60.0 cap=60.0 valid=true n=300.0 p50=12.984 p95=29.979 p99=34.181 max=34.345 l2_exc=3 lost=0.0 doubled=0.0 fps=60.01
  LAGS(0,1,2+) slide=[81, 0, 0] jump=[76, 0, 0] lane_left=[27, 44, 0] lane_right=[25, 47, 0]
```

Lag = drawn frame minus the frame of the start tick. In `_r2` the lane changes (only they) were drawn one
frame late in 91 of 143 presses; in the first cap-60 run and at cap 120, never. Under investigation (see
the handover): jumps and slides change the clip at once, while a lane change shows only through the
interpolated lateral position, which depends on the interpolation fraction of the frame.
