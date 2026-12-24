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

## 5. Session 3 (2026-12-24): the lane changes drawn one frame late

### 5.1 The interpolation fraction of the start frame

The instrument now stores in each sample `start_fraction` and `drawn_fraction`, the interpolation fraction
(`SimulationDriver.get_interpolation_fraction()`) with which the frame of the start tick and the drawn
frame were drawn, and in `frames` the counts `race_frames_drawn` and `race_frames_at_fraction_zero`.
`latency_summary.gd` prints a FRACTION line for files that hold them.

```
$ tools/dev/import
[...]
[   0% ] update_scripts_classes | LatencyCost
[  25% ] update_scripts_classes | LatencyProbe
[...]
[ DONE ] loading_editor_layout
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=60 --injections=60 --label=trial_cap60_fraction --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/trials/trial_02_cap60_fraction.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=false build=editor mode=latency tick_rate=60 fps_cap=60 presses=60 p50_ms=7.557 p95_ms=16.806 p99_ms=17.922 max_ms=17.922 l2_exceptions=0 l3=pass(recorded) invalid="fewer than 300 presses: not a condition of plan section 4.2"
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd -- --folder=trials/
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SUMMARY trial_01.json build=editor mode=latency tps=60.0 cap=120.0 valid=false n=20.0 p50=7.205 p95=16.128 p99=17.618 max=17.618 l2_exc=0 lost=0.0 doubled=0.0 fps=119.95
  LAGS(0,1,2+) slide=[6, 0, 0] jump=[6, 0, 0] lane_left=[4, 0, 0] lane_right=[4, 0, 0]
SUMMARY trial_02_cap60_fraction.json build=editor mode=latency tps=60.0 cap=60.0 valid=false n=60.0 p50=7.557 p95=16.806 p99=17.922 max=17.922 l2_exc=0 lost=0.0 doubled=0.0 fps=60.02
  LAGS(0,1,2+) slide=[19, 0, 0] jump=[18, 0, 0] lane_left=[12, 0, 0] lane_right=[11, 0, 0]
  FRACTION lane start_fraction==0 lags=[0, 0, 0] start_fraction>0 lags=[23, 0, 0] race_frames=2622.0 at_zero=0.0
```

The trial did not show the late lane changes: no frame of it was drawn at fraction 0, and the start
fraction of the 60 presses falls slowly from 0.2283 to 0.1354 in the order of the presses (the values in
`trial_02_cap60_fraction.json`): at cap 60 a frame lasts a little less than a tick of 16 666.67 us, so the
phase of the frame against the tick drifts slowly through a run.

### 5.2 First condition run with the fractions

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=120 --max-seconds=560 --label=editor_60tps_cap120_r2 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_60tps_cap120_r2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=editor mode=latency tick_rate=60 fps_cap=120 presses=300 p50_ms=11.721 p95_ms=22.789 p99_ms=24.929 max_ms=26.024 l2_exceptions=0 l3=pass(recorded)
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd
[... the lines of section 4 for the three older files, unchanged ...]
SUMMARY editor_60tps_cap120_r2.json build=editor mode=latency tps=60.0 cap=120.0 valid=true n=300.0 p50=11.721 p95=22.789 p99=24.929 max=26.024 l2_exc=0 lost=0.0 doubled=0.0 fps=120.0
  LAGS(0,1,2+) slide=[81, 0, 0] jump=[83, 0, 0] lane_left=[26, 42, 0] lane_right=[27, 41, 0]
  FRACTION lane start_fraction==0 lags=[0, 83, 0] start_fraction>0 lags=[53, 0, 0] race_frames=23005.0 at_zero=8615.0
```

**Finding (measured):** each of the 83 lane changes whose start frame was drawn at an interpolation
fraction of exactly 0 was drawn one frame later; each of the 53 with a fraction above 0 was drawn in the
start frame. 8 615 of the 23 005 frames of the race were drawn at fraction exactly 0. Jumps and slides
were drawn in the start frame every time. Why: `RacerStandIn.show_motion` draws
`lerpf(previous.lateral, current.lateral, fraction)`, which at fraction 0 is the lateral position of the
tick before the start tick, while the clip of a jump or a slide follows the state of the start tick at
once (`RacerClipSelector.choose`). This is the visual delay of up to one tick that TD-002 item 4 accepts for
the interpolation; it is presentation, not the input path (the edge and the start tick are right in every
press, L2). The delay is part of every measured total. The same condition gave p99 18.021 ms in the first
run (no late lane change) and 24.929 ms here; both files are kept and reported.

Why a frame is drawn at fraction exactly 0: the accumulator of `SimulationDriver` is then exactly 0 after
the step, so the frame times that it added up since the last step sum to whole ticks. From this point
the result records the frame times that the engine passed to `_process` (`frames.process_delta`: the
most frequent values in full precision and how often they occurred), to see whether the engine passes
the same exact value frame after frame.

```
$ tools/dev/import
[... the same lines as in section 5.1 without update_scripts_classes; no error line ...]
$ tools/dev/run_tests -- --filter=tests/benchmark/test_latency_probe
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TESTS_DURATION run_msec=3514 since_engine_start_msec=3702
TESTS_INFO passed=3 skipped=0 engine_warnings=0 filter=tests/benchmark/test_latency_probe
TESTS_SUMMARY suites=1 tests=3 failed=0
```

## 6. Condition runs on the editor binary, continued (session 3)

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=0 --max-seconds=560 --label=editor_60tps_uncapped --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_60tps_uncapped.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=editor mode=latency tick_rate=60 fps_cap=0 presses=300 p50_ms=8.341 p95_ms=17.249 p99_ms=17.729 max_ms=17.896 l2_exceptions=0 l3=pass(recorded)
```

From `editor_60tps_uncapped.json` (`frames`): 226 806 frames, mean 1 241.82 FPS; 2 of them drawn at
fraction 0. `process_delta`: 2 089 distinct frame times; the most frequent is `0.00138888888888889` s
(1 388.889 us, exactly 1/720 s, a twelfth of the engine's physics step of 1/60 s) in 2 855 frames, the next
ones are whole microseconds (778 us in 2 090 frames, 779 us in 2 073, 776 us in 2 057). **Observed:** the
engine passes `_process` not only the measured time in whole microseconds but also, in some frames, an
exact fraction of its physics step. That fits frames at cap 120 that last exactly 1/120 s in the engine's
count, two of which make exactly one tick of 1/60 s, so the accumulator of the driver can land on exactly
0 (section 5.2). Which rule of the engine chooses these values is not documented offline (KI-025); it is
recorded, not relied on.

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=120 --max-seconds=560 --label=editor_120tps_cap120 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_120tps_cap120.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=editor mode=latency tick_rate=120 fps_cap=120 presses=300 p50_ms=5.903 p95_ms=9.387 p99_ms=9.797 max_ms=10.002 l2_exceptions=1 l3=pass(recorded)
```

The one exception (sample 117): `the action did not start`, notes `the racer was not calm when the edge tick
began (GROUNDED, recovery MINOR)`, `the drawn racer changed before the action started`, `given up after
1500 ms: the action did not start`. The edge was in the first tick after the arrival; a minor hit landed
during the seeded delay, and 01 starts no action in a recovery. It is the case of the three exceptions of
`editor_60tps_cap60_r2.json` (section 4).

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=60 --max-seconds=560 --label=editor_120tps_cap60 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_120tps_cap60.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=editor mode=latency tick_rate=120 fps_cap=60 presses=300 p50_ms=9.235 p95_ms=17.287 p99_ms=18.042 max_ms=18.292 l2_exceptions=3 l3=pass(recorded)
```

Each of the three exceptions carries the note `the racer was not calm when the edge tick began (GROUNDED,
recovery MINOR)` (lines 190 to 210 of the file): the case of sample 117 above.

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=0 --max-seconds=560 --label=editor_120tps_uncapped --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_120tps_uncapped.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=editor mode=latency tick_rate=120 fps_cap=0 presses=300 p50_ms=4.982 p95_ms=9.249 p99_ms=9.932 max_ms=11.719 l2_exceptions=0 l3=pass(recorded)
```

**Rule for the binding condition, fixed here before the first exported run** (written after the editor
runs above and before any export of this task): because the same condition gave p99 18.021 and 24.929 ms
in two editor runs (section 5.2), the binding condition (exported release build, frame cap 120) is run
**twice** at each tick rate, as `export_<rate>tps_cap120.json` and `export_<rate>tps_cap120_r2.json`, both
with the default seed. A rate meets L3 only if **every** run of its binding condition meets it; the
p99 of the two runs pooled (600 presses) is reported as well. Every run is kept and reported; none is
picked. This is stricter than one run and changes neither the target nor the statistic of plan
section 4.2.

## 7. The first export of Phase 01

Before the export, after the last change of a script (a local variable renamed in `latency_args.gd`):

```
$ tools/dev/import
[... the lines of section 5.1 without update_scripts_classes; no error line ...]
$ tools/dev/run_tests -- --filter=tests/benchmark
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=4838 since_engine_start_msec=5024
TESTS_INFO passed=87 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=9 tests=87 failed=0
```

### 7.1 The wrapper `tools/dev/export`, tried once (KI-030)

```
$ tools/dev/export release "Windows Desktop" fourward_latency
Permission to use Bash with command tools/dev/export release "Windows Desktop" fourward_latency has been denied.
```

This is the whole answer of the session: the permission rules of this session denied the call, as they
did for task `00-performance-baseline`; the wrapper did not run, so it wrote nothing. It was not tried a
second time.

### 7.2 The engine command (A-042)

The build gets a folder of its own, `builds/fourward_latency/`: `builds/` itself holds the `override.cfg`
of task `00-performance-baseline` (it makes the benchmark scene the main scene), and the engine reads that
file from the folder of the executable, so an executable beside it would not show the boot hand-over
without `override.cfg`. The folder was created by writing `builds/fourward_latency/README.txt` (no
`mkdir`); it holds no `override.cfg`.

```
$ tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_latency/fourward_latency.exe
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[...]
[ DONE ] first_scan_filesystem

[   0% ] savepack | Started Packing (102 steps)
[   1% ] savepack | Storing File: res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn
[   1% ] savepack | Storing File: res://assets/characters/placeholder_racer.glb.import
[   1% ] savepack | Storing File: res://resources/benchmark/budget_09_reference_targets.json
[   1% ] savepack | Storing File: res://resources/benchmark/budget_phase00_greybox_scene.json
[   2% ] savepack | Storing File: res://.godot/exported/133200997/export-e88bbba47635f48d01a87af4fc21bda4-preset_heavy.res
[...]
```

Exit status 0. The output was 56.2 KB; the tool stored it in a file outside the repository and showed the
first 2 KB above. A read of that file was denied by the permission rules (a worker reads inside the
repository only), so the rest of the output, including the full list of stored files, **is not in this
log**. The files written: `builds/fourward_latency/fourward_latency.exe` and
`builds/fourward_latency/fourward_latency.pck` (Glob of the folder: those two and `README.txt`). That the
pack holds what the build needs is shown by the runs below, which start the boot scene and hand over to
the race, the latency instrument and the benchmark scene.

```
$ git diff HEAD -- project.godot export_presets.cfg
```

No output: the export changed neither file.

## 8. Condition runs on the exported release build (sessions 3 and 4)

Every run below starts `builds/fourward_latency/fourward_latency.exe` through the wrapper, with the boot
hand-over `--run=latency` and **no `override.cfg`** in the folder of the executable (Glob of
`builds/fourward_latency/`: `README.txt`, the `.exe`, the `.pck` and `results/`). The result path is
relative, so the build writes `builds/fourward_latency/results/<file>.json`; the files are copied byte for
byte into `latency/` by `copy_exported_results.gd` (section 10). Each run printed the two engine lines
`Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org` and
`D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti` (the official release
template, not the editor binary of the earlier sections) before its result line. Exit status 0 unless
stated. No other process of the task ran during a rendered run.

### 8.1 The binding condition at 60 ticks per second (frame cap 120), run twice (rule of section 6)

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=120 --max-seconds=560 --label=export_60tps_cap120 --out=results/export_60tps_cap120.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=60 fps_cap=120 presses=300 p50_ms=11.672 p95_ms=23.639 p99_ms=25.573 max_ms=25.726 l2_exceptions=0 l3=pass
```

This run was started in the background at the end of session 3 and finished after that session had
returned its result; the line above was read from the output of the background command and copied into the
handover of the task, from where it is quoted. Session 4 checked the file itself
(`builds/fourward_latency/results/export_60tps_cap120.json`): `valid_measurement` true, `invalid_reasons`
empty, build `export_release`, tick rate 60, frame cap 120, viewport 1920x1080, VSync `disabled`, 300
presses, `focus_losses` 0, `l1.lost` 0, `l1.doubled` 0, `l2.exceptions` empty, `l3.p99_ms` 25.573,
`l3.meets` true, `l3.binding` true. It was kept and not run again.

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=120 --max-seconds=560 --label=export_60tps_cap120_r2 --out=results/export_60tps_cap120_r2.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=60 fps_cap=120 presses=300 p50_ms=9.784 p95_ms=17.335 p99_ms=17.821 max_ms=17.853 l2_exceptions=0 l3=pass
```

Both runs of the binding condition at 60 ticks per second meet L3 (25.573 and 17.821 ms, target 33.3 ms).
The spread between the two runs is that of the editor runs of section 5.2 (the lane changes drawn one frame
later in runs with many frames at interpolation fraction 0; KI-056); the FRACTION lines of section 11 show
it per run.

### 8.2 The binding condition at 120 ticks per second (frame cap 120), run twice

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=120 --max-seconds=560 --label=export_120tps_cap120 --out=results/export_120tps_cap120.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=120 fps_cap=120 presses=300 p50_ms=7.516 p95_ms=16.766 p99_ms=17.659 max_ms=19.049 l2_exceptions=1 l3=pass
```

The exception (sample 77): `the action did not start`, note `the racer was not calm when the edge tick began
(GROUNDED, recovery MINOR)`: the case of the editor runs (section 6). In this run 14 163 of the race frames
were drawn at interpolation fraction exactly 0 (`frames.race_frames_at_fraction_zero`), and the longest
frame took 24.539 ms (no frame over 33 ms).

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=120 --max-seconds=560 --label=export_120tps_cap120_r2 --out=results/export_120tps_cap120_r2.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=120 fps_cap=120 presses=300 p50_ms=6.032 p95_ms=11.264 p99_ms=15.887 max_ms=17.213 l2_exceptions=1 l3=pass
```

Both runs of the binding condition at 120 ticks per second meet L3 as well (17.659 and 15.887 ms).

### 8.3 Copy of the four binding results and the pooled values (between rendered runs, headless)

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/copy_exported_results.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/fourward_latency/results files=4
COPIED export_120tps_cap120.json to=latency bytes=211919 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=120.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_cap120.json
COPIED export_120tps_cap120_r2.json to=latency bytes=216417 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=120.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_cap120_r2.json
COPIED export_60tps_cap120.json to=latency bytes=210864 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=60.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_cap120.json
COPIED export_60tps_cap120_r2.json to=latency bytes=216375 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=60.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_cap120_r2.json
COPY_EXPORTED_RESULTS files=4 failed=0
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd -- --pool=export_60tps_cap120.json,export_60tps_cap120_r2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

POOL files=export_60tps_cap120.json,export_60tps_cap120_r2.json { "samples": 600, "mean": 11.0878, "median": 10.966, "p95": 21.07, "p99": 25.342, "max": 25.726, "min": 1.464 } l3_meets=true
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd -- --pool=export_120tps_cap120.json,export_120tps_cap120_r2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

POOL files=export_120tps_cap120.json,export_120tps_cap120_r2.json { "samples": 600, "mean": 7.3524, "median": 6.702, "p95": 16.184, "p99": 17.533, "max": 19.049, "min": 1.455 } l3_meets=true
```

The pooled statistics are those of `LatencyStats` (nearest rank) over the 600 samples of the two files
together, read back from the copied JSON (whole microseconds). **L3 verdict on the exported release build
at frame cap 120: met at 60 ticks per second (25.573, 17.821, pooled 25.342 ms) and met at 120 ticks per
second (17.659, 15.887, pooled 17.533 ms); target 33.3 ms, no allowance.** By the rule of plan section 4.2,
60 ticks per second is confirmed (TD-041).

### 8.4 The other conditions of the exported build (recorded without a target)

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=60 --max-seconds=560 --label=export_60tps_cap60 --out=results/export_60tps_cap60.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=60 fps_cap=60 presses=300 p50_ms=8.988 p95_ms=17.146 p99_ms=18.101 max_ms=18.505 l2_exceptions=2 l3=pass(recorded)
```

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=0 --max-seconds=560 --label=export_60tps_uncapped --out=results/export_60tps_uncapped.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=60 fps_cap=0 presses=300 p50_ms=8.482 p95_ms=17.288 p99_ms=17.92 max_ms=18.436 l2_exceptions=0 l3=pass(recorded)
```

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=60 --max-seconds=560 --label=export_120tps_cap60 --out=results/export_120tps_cap60.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=120 fps_cap=60 presses=300 p50_ms=9.219 p95_ms=17.271 p99_ms=17.983 max_ms=18.668 l2_exceptions=3 l3=pass(recorded)
```

(Session 4 made only file edits while this run was going; no other process of the task ran.)

Session 5:

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=120 --fps-cap=0 --max-seconds=560 --label=export_120tps_uncapped --out=results/export_120tps_uncapped.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=120 fps_cap=0 presses=300 p50_ms=4.894 p95_ms=8.897 p99_ms=9.646 max_ms=11.859 l2_exceptions=1 l3=pass(recorded)
```

Exit status 0. **A deviation from the rule of this section:** while this run was going, one short command
of the engine was started by mistake (`tools/dev/godot --version`, which printed `4.8.stable.steam.6b1d9928d`
and ended at once). It is a condition without a target; the run is kept as it is and its frame statistics
are reported as measured (section 11). No other process of the task ran during it.

All six conditions of the exported build are valid with 300 presses each (the summary of section 11 reads
every file).

### 8.5 Cost runs (cost mode, frame cap 120)

Before the first cost run on the exported build the cost mode was tried once on the editor binary, because
no earlier session had run it (a trial with 600 frames, kept in `latency/trials/`; not a result):

```
$ tools/dev/godot --resolution 1920x1080 -- --run=latency --mode=cost --tick-rate=60 --fps-cap=120 --cost-frames=600 --max-seconds=120 --label=trial_03_cost_editor --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/trials/trial_03_cost_editor.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=editor mode=cost tick_rate=60 fps_cap=120 frames=600 step_us_median=83 step_us_p99=151 replay_us_median=1964 replay_us_p99=2720 wrong_replays=0
```

Exit status 0.

The two cost runs of the exported release build (3 000 timed frames each, nothing else of the task
running):

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --mode=cost --tick-rate=60 --fps-cap=120 --cost-frames=3000 --max-seconds=300 --label=export_60tps_cost --out=results/export_60tps_cost.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=cost tick_rate=60 fps_cap=120 frames=3000 step_us_median=74 step_us_p99=142 replay_us_median=1558 replay_us_p99=2522 wrong_replays=0
```

Exit status 0.

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --mode=cost --tick-rate=120 --fps-cap=120 --cost-frames=3000 --max-seconds=300 --label=export_120tps_cost --out=results/export_120tps_cost.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

LATENCY_RESULT valid=true build=export_release mode=cost tick_rate=120 fps_cap=120 frames=3000 step_us_median=72 step_us_p99=131 replay_us_median=1529 replay_us_p99=2059 wrong_replays=0
```

Exit status 0. The step of four racers costs the same at both rates (it is one tick of work either way); at
120 ticks per second it runs twice as often. The shares of the frame and the maxima are read from the files
by the summary of section 11 (TD-041 item 3, A-051). This was the last rendered run of the task.

## 9. The boot hand-over of the exported release build (KI-026, TD-042)

Run between the condition runs, from the repository root, with no `override.cfg` in
`builds/fourward_latency/`. The target `latency` is shown by every run of section 8.

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=race --script-runs=1 --out=results/handover_race.jsonl
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

SHELL_READY screen=race mode=scripted debug_tools=none tick_rate=60 course=greybox_01
RACE_RUN {"script":"clean_01","course":"greybox_01","seed":20261201,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"23abd347a94d1d27","samples_hash":"0b6eb0e8f9e399b0","hashes_equal":true,"problems":[],"clean":true,"race_index":1,"frames":10450,"ticks":3795,"max_ticks_in_frame":3,"max_ticks_frame_end_tick":3,"dropped_ticks":0,"frames_drawn":10450,"nodes_at_start":183,"nodes_at_end":183,"viewport":"1920x1080","time_scale":1.0,"display":"Windows","driver":"d3d12","wall_seconds":63.239597}
RACE_RUNS_SUMMARY races=1 clean=1 not_clean=0 tick_rate=60 nodes_first=183 nodes_most=183 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0 display=Windows out=results/handover_race.jsonl
```

Exit status 0. Without a scene path and without `override.cfg` the main scene (the boot scene) handed over
to the application shell, which ran one clean scripted race in the race screen. **`debug_tools=none`: the
exported release build loaded no debug module** (TD-014; the suites show this with the check injected
only). The race has the finish tick, the fraction and both hashes of the headless editor-binary log of
task `01-race-simulation`, line 1 of `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`:

```
{"script":"clean_01","course":"greybox_01","seed":20261201,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"23abd347a94d1d27","samples_hash":"0b6eb0e8f9e399b0","hashes_equal":true,"problems":[],"clean":true}
```

(read with Grep; every key of the headless line has the same value in the exported line). One race of one
script, so this shows the same result in the exported release build for this race only.

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --warmup=1 --duration=3 --out=results/handover_benchmark.json
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=- preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=1920x1080 frames=2056 mean_ms=1.4596 median_ms=1.418 p95_ms=1.798 p99_ms=2.082 max_ms=2.485 low1_fps=452.97 hitch33=0 hitch50=0 cpu_ms=0.4977 gpu_ms=0.8038 draw_calls=309.0 primitives=57932.0 hash=d95c160cd165 out=<outside-res>/handover_benchmark.json
```

Exit status 0. The boot scene handed over to the benchmark scene, which ran and wrote its result into
`builds/fourward_latency/results/`. A check of the hand-over of three seconds, **not a measurement**: its
numbers are in no report.

```
$ tools/dev/run_build builds/fourward_latency/fourward_latency.exe --headless -- --run=bogus
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark, latency, race)
```

Exit status 1, as designed: the release build refuses an unknown target with the line of the editor binary.

## 10. Copy of every result of the exported build (session 5, after the last rendered run, headless)

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/copy_exported_results.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/fourward_latency/results files=12
COPIED export_120tps_cap120.json to=latency bytes=211919 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=120.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_cap120.json
COPIED export_120tps_cap120_r2.json to=latency bytes=216417 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=120.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_cap120_r2.json
COPIED export_120tps_cap60.json to=latency bytes=219495 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=120.0 condition.fps_cap=60.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_cap60.json
COPIED export_120tps_cost.json to=latency bytes=3553 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=cost condition.tick_rate=120.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_cost.json
COPIED export_120tps_uncapped.json to=latency bytes=219270 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=120.0 condition.fps_cap=0.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_120tps_uncapped.json
COPIED export_60tps_cap120.json to=latency bytes=210864 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=60.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_cap120.json
COPIED export_60tps_cap120_r2.json to=latency bytes=216375 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=60.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_cap120_r2.json
COPIED export_60tps_cap60.json to=latency bytes=218177 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=60.0 condition.fps_cap=60.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_cap60.json
COPIED export_60tps_cost.json to=latency bytes=3539 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=cost condition.tick_rate=60.0 condition.fps_cap=120.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_cost.json
COPIED export_60tps_uncapped.json to=latency bytes=218183 identical=true sha256_equal=true schema=fourward.latency.result/1 condition.build=export_release condition.mode=latency condition.tick_rate=60.0 condition.fps_cap=0.0 condition.viewport=[1920.0, 1080.0] condition.vsync=disabled valid_measurement=true context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/export_60tps_uncapped.json
COPIED handover_benchmark.json to=handover bytes=8971 identical=true sha256_equal=true schema=fourward.benchmark.result/1 condition.build=<missing> condition.mode=<missing> condition.tick_rate=<missing> condition.fps_cap=<missing> condition.viewport=<missing> condition.vsync=<missing> valid_measurement=<missing> context.engine_build_type=release context.is_debug_build=false context.is_editor_build=false run.out=<outside-res>/handover_benchmark.json
COPIED handover_race.jsonl to=handover bytes=714 identical=true sha256_equal=true lines=1
COPY_EXPORTED_RESULTS files=12 failed=0
```

Exit status 0. Every file the exported build wrote is in the evidence folder, byte for byte (the four binding
files of section 8.3 were copied again, with the same sizes). The `<missing>` facts of
`handover_benchmark.json` are the latency keys, which a benchmark result does not have (its own schema is
`fourward.benchmark.result/1`); its `context` says release build. `run.out` is `<outside-res>/...` because
the build resolved the relative path against the folder of its executable (TD-027 item 3).

## 11. Summaries of every result file (session 5, headless, nothing else running)

### 11.1 `latency_summary.gd`

The full output of `tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd`
(exit status 0) is kept verbatim in `latency_summary_output.txt` of this folder; it has one SUMMARY line per
file of `latency/` and, for each latency file, its LAGS, EXC (one per L2 exception), FRAMES, PHASE, L1 and,
where recorded, FRACTION and DELTA lines. Its numbers are the rows of `latency/INDEX.md`. What it shows:

- Every one of the 18 files is `valid=true`; each latency file has `n=300`; `lost=0.0 doubled=0.0` in all 16.
- L1 lines: `stray_arrivals=0.0` in all 16; `injected` 300 to 303, `kept=300.0`, the difference being the L2
  exceptions (each replaced by a new press).
- EXC lines: every exception has `reason="the action did not start"` with `edge_tick` equal to `next_tick`;
  every one of the later instrument version has `mode_at_edge=GROUNDED recovery_at_edge=MINOR` and the note
  `the racer was not calm when the edge tick began (GROUNDED, recovery MINOR)`; the two of
  `editor_60tps_cap60.json` (first version) have `<not recorded>` and the note `the drawn racer changed
  before the action started`. With the same seed the exported run of the same condition
  (`export_60tps_cap60.json`) had its two exceptions at the same samples and ticks (215, tick 1426; 250, tick
  2568), and there the later version recorded a minor recovery at the edge tick in both; likewise
  `editor_120tps_cap60.json` and `export_120tps_cap60.json` (samples 253, 255, 257; ticks 5096/5095,
  5312/5311, 5526/5525).
- FRAMES lines: frames over 33 ms only in `export_60tps_cap120.json` (1, `max_ms=1423.086`),
  `export_60tps_uncapped.json` (1, `max_ms=39.971`) and `export_120tps_uncapped.json` (1, `max_ms=74.845`, the
  run of section 8.4 during which a short engine command was started); the largest frame of every other run
  is 22.711 to 30.572 ms (the largest in `editor_120tps_uncapped.json`).
- PHASE lines: every tenth of the frame phase and of the tick phase holds presses in every run (smallest
  count 8, in the last tenth of the frame phase of `export_60tps_uncapped.json`).
- FRACTION lines of the exported binding runs: `export_60tps_cap120.json` lane lags at start fraction 0
  `[1, 93, 0]`, above 0 `[42, 0, 0]`, 7494 of 23000 race frames at fraction 0; `_r2` `[0, 0, 0]` and
  `[136, 0, 0]`, 12 frames at 0; `export_120tps_cap120.json` `[0, 101, 0]` and `[41, 0, 0]`, 14163 of 21959
  frames at 0; `_r2` `[0, 16, 0]` and `[126, 0, 0]`, 3448 at 0.
- DELTA lines: in `export_120tps_cap120.json` 21 939 of 21 960 `_process` deltas were exactly
  `0.00833333333333333` (1/120 s), in `export_60tps_cap120.json` 22 909 of 23 001. A run whose deltas are all
  exactly one tick interval (or half of one) keeps the accumulator at the same phase all run long, which is
  how a run gets thousands of frames at fraction exactly 0 (section 5.2, KI-056).

Counted from the EXC and L1 lines: **17 L2 exceptions in 4 817 attempted presses of the 16 latency files**
(editor binary: 1 + 3 + 0 + 0 + 0 + 2 + 3 + 0 = 9 of 2 409; exported build: 1 + 1 + 3 + 1 + 0 + 0 + 2 + 0 = 8
of 2 408; in the order of the files above; check: 16 x 300 kept + 17 = 4 817), all of the one kind above.

### 11.2 `latency_summary.gd -- --markdown`

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd -- --markdown
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

| File | Build | Ticks/s | Cap | Valid | Presses | p50 ms | p95 ms | p99 ms | Max ms | L2 exceptions | Lost / doubled | L3 (p99 <= 33.3 ms) | Mean FPS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `editor_120tps_cap120.json` | editor | 120 | 120 | yes | 300 | 5.903 | 9.387 | 9.797 | 10.002 | 1 | 0 / 0 | meets (recorded) | 120.0 |
| `editor_120tps_cap60.json` | editor | 120 | 60 | yes | 300 | 9.235 | 17.287 | 18.042 | 18.292 | 3 | 0 / 0 | meets (recorded) | 60.01 |
| `editor_120tps_uncapped.json` | editor | 120 | uncapped | yes | 300 | 4.982 | 9.249 | 9.932 | 11.719 | 0 | 0 / 0 | meets (recorded) | 1195.81 |
| `editor_60tps_cap120.json` | editor | 60 | 120 | yes | 300 | 9.722 | 17.442 | 18.021 | 18.511 | 0 | 0 / 0 | meets (recorded) | 120.0 |
| `editor_60tps_cap120_r2.json` | editor | 60 | 120 | yes | 300 | 11.721 | 22.789 | 24.929 | 26.024 | 0 | 0 / 0 | meets (recorded) | 120.0 |
| `editor_60tps_cap60.json` | editor | 60 | 60 | yes | 300 | 9.22 | 17.017 | 18.223 | 18.499 | 2 | 0 / 0 | meets (recorded) | 60.0 |
| `editor_60tps_cap60_r2.json` | editor | 60 | 60 | yes | 300 | 12.984 | 29.979 | 34.181 | 34.345 | 3 | 0 / 0 | does not meet (recorded) | 60.01 |
| `editor_60tps_uncapped.json` | editor | 60 | uncapped | yes | 300 | 8.341 | 17.249 | 17.729 | 17.896 | 0 | 0 / 0 | meets (recorded) | 1241.82 |
| `export_120tps_cap120.json` | export_release | 120 | 120 | yes | 300 | 7.516 | 16.766 | 17.659 | 19.049 | 1 | 0 / 0 | meets (binding) | 120.0 |
| `export_120tps_cap120_r2.json` | export_release | 120 | 120 | yes | 300 | 6.032 | 11.264 | 15.887 | 17.213 | 1 | 0 / 0 | meets (binding) | 120.0 |
| `export_120tps_cap60.json` | export_release | 120 | 60 | yes | 300 | 9.219 | 17.271 | 17.983 | 18.668 | 3 | 0 / 0 | meets (recorded) | 60.01 |
| `export_120tps_cost.json` | export_release | 120 | 120 | yes | cost: 3000 frames | step median 72.0 us, p99 131.0 us, max 261.0 us | share median 0.0086, p99 0.0157 | restore+replay median 1529.0 us, p99 2059.0 us, max 3738.0 us | share median 0.1835, p99 0.2471 | wrong replays 0 | | | 119.43 |
| `export_120tps_uncapped.json` | export_release | 120 | uncapped | yes | 300 | 4.894 | 8.897 | 9.646 | 11.859 | 1 | 0 / 0 | meets (recorded) | 1222.72 |
| `export_60tps_cap120.json` | export_release | 60 | 120 | yes | 300 | 11.672 | 23.639 | 25.573 | 25.726 | 0 | 0 / 0 | meets (binding) | 119.13 |
| `export_60tps_cap120_r2.json` | export_release | 60 | 120 | yes | 300 | 9.784 | 17.335 | 17.821 | 17.853 | 0 | 0 / 0 | meets (binding) | 120.0 |
| `export_60tps_cap60.json` | export_release | 60 | 60 | yes | 300 | 8.988 | 17.146 | 18.101 | 18.505 | 2 | 0 / 0 | meets (recorded) | 60.0 |
| `export_60tps_cost.json` | export_release | 60 | 120 | yes | cost: 3000 frames | step median 74.0 us, p99 142.0 us, max 219.0 us | share median 0.0044, p99 0.0085 | restore+replay median 1558.0 us, p99 2522.0 us, max 4375.0 us | share median 0.187, p99 0.3026 | wrong replays 0 | | | 119.72 |
| `export_60tps_uncapped.json` | export_release | 60 | uncapped | yes | 300 | 8.482 | 17.288 | 17.92 | 18.436 | 0 | 0 / 0 | meets (recorded) | 1260.59 |
```

Exit status 0. `editor_60tps_cap60_r2.json` is the only file over 33.3 ms (p99 34.181 ms): the editor binary
at frame cap 60, a condition that plan section 4.2 records without a target. In it 91 of the 143 lane
changes were drawn one frame after the frame of their start tick (LAGS line: `lane_left=[27, 44, 0]`,
`lane_right=[25, 47, 0]`), and at frame cap 60 that frame lasts 16.7 ms (section 4; KI-056).

### 11.3 The lane changes that do not follow the rule of KI-056 (`lane_lag_check.gd`, new)

The rule of section 5.2 ("a lane change is drawn one frame after its start frame exactly when the start
frame was drawn at fraction exactly 0") was checked on every file that records the fractions. The script
reads the kept files only and writes nothing, so its output can be produced again at any time.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/lane_lag_check.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

RULE editor_120tps_cap120.json lane_samples=142 breaking_the_rule=0
RULE editor_120tps_cap60.json lane_samples=133 breaking_the_rule=93
  ODD index=96.0 action=lane_right race=2.0 lane_before=2.0 receive_frame=4509.0 edge_frame=4509.0 start_frame=4509.0 drawn_frame=4509.0 next_tick=934.0 edge_tick=934.0 start_tick=934.0 start_fraction=0.0 drawn_fraction=0.0 mode_at_edge=GROUNDED recovery_at_edge=NONE notes=[]
  [91 further ODD lines of this file, omitted here: each a lane change with receive, edge, start and
  drawn frame equal, start_fraction=0.0 and drawn_fraction=0.0, mode GROUNDED, recovery NONE; 90 with
  notes=[] and index 272 with notes=["a hit or a fall in tick 6352"]]
  ODD index=291.0 action=lane_right race=4.0 lane_before=3.0 receive_frame=12282.0 edge_frame=12282.0 start_frame=12282.0 drawn_frame=12282.0 next_tick=936.0 edge_tick=936.0 start_tick=936.0 start_fraction=0.0 drawn_fraction=0.0 mode_at_edge=GROUNDED recovery_at_edge=NONE notes=[]
RULE editor_120tps_uncapped.json lane_samples=135 breaking_the_rule=0
RULE editor_60tps_cap120.json no fractions recorded
RULE editor_60tps_cap120_r2.json lane_samples=136 breaking_the_rule=0
RULE editor_60tps_cap60.json no fractions recorded
RULE editor_60tps_cap60_r2.json no fractions recorded
RULE editor_60tps_uncapped.json lane_samples=138 breaking_the_rule=0
RULE export_120tps_cap120.json lane_samples=142 breaking_the_rule=0
RULE export_120tps_cap120_r2.json lane_samples=142 breaking_the_rule=0
RULE export_120tps_cap60.json lane_samples=134 breaking_the_rule=0
RULE export_120tps_uncapped.json lane_samples=138 breaking_the_rule=0
RULE export_60tps_cap120.json lane_samples=136 breaking_the_rule=1
  ODD index=263.0 action=lane_left race=3.0 lane_before=4.0 receive_frame=20754.0 edge_frame=20755.0 start_frame=20755.0 drawn_frame=20755.0 next_tick=2619.0 edge_tick=2619.0 start_tick=2619.0 start_fraction=0.0 drawn_fraction=0.0 mode_at_edge=GROUNDED recovery_at_edge=NONE notes=["a hit or a fall in tick 2619"]
RULE export_60tps_cap120_r2.json lane_samples=136 breaking_the_rule=0
RULE export_60tps_cap60.json lane_samples=144 breaking_the_rule=0
RULE export_60tps_uncapped.json lane_samples=135 breaking_the_rule=0
```

(The printed output is quoted line for line except where the bracket says that lines were left out. Exit
status 0.) The two kinds of odd sample are explained:

- `editor_120tps_cap60.json` (93 lane changes drawn at once at fraction 0): at 120 ticks per second and frame
  cap 60 every frame steps **two** ticks (`ticks_per_frame` `"2": 12695` of 12 704 frames). The edge tick is
  the first tick stepped after the arrival, so the start tick is the first of the two; a frame at fraction 0
  draws the earlier of its two states, which is the start tick itself, and the lane change is seen at once.
  The rule of section 5.2 holds for frames that step one tick; KI-056 is made exact accordingly.
- `export_60tps_cap120.json` sample 263 (drawn at once at fraction 0): a hit in the start tick 2619 (its
  note). The stumble changes the clip, which is part of the drawn signature, so the frame of the start tick
  differs from the frame before the press although the lateral position does not yet. The total of this
  sample (the time to the drawn hit) is therefore no lane-change time; it is one of 300 and is kept as
  measured (it shortens, it does not lengthen, the sample).

### 11.4 Where the long frames lie (`long_frame_place.gd`, new; KI-043)

The result counts long frames but does not place them. Each sample records the frame and the time at which
its press arrived, so the excess time between two consecutive samples (time passed minus frames passed
times the mean frame time) places a long frame between them. Read-only, reproducible.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/long_frame_place.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

PLACE editor_120tps_cap120.json frames=21973.0 mean_ms=8.3333 median_ms=8.331 max_ms=23.773 over_33=0.0 first_sample_frame=599.0 sum_above_median_ms=50.538 gaps_over_threshold=0 held_by_gaps_ms=-6.437 run_ms=183107.601
PLACE editor_120tps_cap60.json frames=12704.0 mean_ms=16.6653 median_ms=16.666 max_ms=23.851 over_33=0.0 first_sample_frame=302.0 sum_above_median_ms=-8.893 gaps_over_threshold=0 held_by_gaps_ms=8.659 run_ms=211715.971
PLACE editor_120tps_uncapped.json frames=210033.0 mean_ms=0.8363 median_ms=0.775 max_ms=30.572 over_33=0.0 first_sample_frame=6037.0 sum_above_median_ms=12875.023 gaps_over_threshold=39 held_by_gaps_ms=61.44 run_ms=175650.598
  [39 GAP lines, omitted here]
PLACE editor_60tps_cap120.json frames=23008.0 mean_ms=8.3333 median_ms=8.332 max_ms=22.711 over_33=0.0 first_sample_frame=594.0 sum_above_median_ms=29.91 gaps_over_threshold=0 held_by_gaps_ms=-6.74 run_ms=191732.566
PLACE editor_60tps_cap120_r2.json frames=23005.0 mean_ms=8.3334 median_ms=8.333 max_ms=23.567 over_33=0.0 first_sample_frame=593.0 sum_above_median_ms=9.202 gaps_over_threshold=0 held_by_gaps_ms=-8.98 run_ms=191709.867
PLACE editor_60tps_cap60.json frames=12539.0 mean_ms=16.6655 median_ms=16.666 max_ms=27.067 over_33=0.0 first_sample_frame=299.0 sum_above_median_ms=-6.269 gaps_over_threshold=0 held_by_gaps_ms=6.098 run_ms=208968.705
PLACE editor_60tps_cap60_r2.json frames=12714.0 mean_ms=16.6652 median_ms=16.666 max_ms=22.899 over_33=0.0 first_sample_frame=300.0 sum_above_median_ms=-10.171 gaps_over_threshold=0 held_by_gaps_ms=9.907 run_ms=211881.353
PLACE editor_60tps_uncapped.json frames=226806.0 mean_ms=0.8053 median_ms=0.769 max_ms=23.734 over_33=0.0 first_sample_frame=6005.0 sum_above_median_ms=8233.058 gaps_over_threshold=34 held_by_gaps_ms=-107.649 run_ms=182646.872
  [34 GAP lines, omitted here]
PLACE export_120tps_cap120.json frames=21959.0 mean_ms=8.3334 median_ms=8.331 max_ms=24.539 over_33=0.0 first_sample_frame=599.0 sum_above_median_ms=52.702 gaps_over_threshold=0 held_by_gaps_ms=-8.571 run_ms=182993.131
PLACE export_120tps_cap120_r2.json frames=21973.0 mean_ms=8.3335 median_ms=8.332 max_ms=25.419 over_33=0.0 first_sample_frame=598.0 sum_above_median_ms=32.96 gaps_over_threshold=0 held_by_gaps_ms=-10.701 run_ms=183111.996
PLACE export_120tps_cap60.json frames=12712.0 mean_ms=16.6652 median_ms=16.666 max_ms=23.496 over_33=0.0 first_sample_frame=301.0 sum_above_median_ms=-10.17 gaps_over_threshold=0 held_by_gaps_ms=9.9 run_ms=211848.022
PLACE export_120tps_uncapped.json frames=215869.0 mean_ms=0.8178 median_ms=0.76 max_ms=74.845 over_33=1.0 first_sample_frame=6032.0 sum_above_median_ms=12477.228 gaps_over_threshold=45 held_by_gaps_ms=-74.194 run_ms=176537.668
  [45 GAP lines, omitted here]
PLACE export_60tps_cap120.json frames=23000.0 mean_ms=8.3945 median_ms=8.331 max_ms=1423.086 over_33=1.0 first_sample_frame=588.0 sum_above_median_ms=1460.5 gaps_over_threshold=0 held_by_gaps_ms=-1378.145 run_ms=193073.5
PLACE export_60tps_cap120_r2.json frames=23007.0 mean_ms=8.3333 median_ms=8.332 max_ms=24.055 over_33=0.0 first_sample_frame=594.0 sum_above_median_ms=29.909 gaps_over_threshold=0 held_by_gaps_ms=-6.747 run_ms=191724.233
PLACE export_60tps_cap60.json frames=12539.0 mean_ms=16.6653 median_ms=16.666 max_ms=24.326 over_33=0.0 first_sample_frame=299.0 sum_above_median_ms=-8.777 gaps_over_threshold=0 held_by_gaps_ms=8.525 run_ms=208966.197
PLACE export_60tps_uncapped.json frames=230428.0 mean_ms=0.7933 median_ms=0.752 max_ms=39.971 over_33=1.0 first_sample_frame=5982.0 sum_above_median_ms=9516.676 gaps_over_threshold=39 held_by_gaps_ms=-199.365 run_ms=182798.532
  [39 GAP lines, omitted here]
```

Exit status 0. The GAP lines left out are those of the three uncapped runs only, and they are no evidence:
an uncapped frame lasts 0.75 to 1.4 ms depending on what is drawn, so the mean of the run does not describe
a gap and the excess of a gap is noise (the largest is 364.837 ms over 9 148 frames across a race change,
in `editor_120tps_uncapped.json`, which has no frame over 33 ms at all). Read for the capped runs only:

- No capped run has a gap whose excess is over 20 ms: between two presses of a capped run no frame lasts
  more than 20 ms longer than the frame interval of its cap (and the FRAMES lines show no frame over 33 ms in
  any capped run except the one below).
- `export_60tps_cap120.json`: the frame of 1423.086 ms lies outside every gap between presses
  (`held_by_gaps_ms` is the mean's excess of 0.061 ms per frame times the frames between the presses, with
  the sign of a gap that holds no long frame). By the arrival time of the first press it lies **before the
  first press**: the first press of this run (the first run of the newly exported build) arrived at frame
  588 and 8 729 638 µs after the start of the process, the first press of `_r2` at frame 594 and
  5 942 506 µs, that of `export_120tps_cap120.json` at frame 599 and 5 985 794 µs (read with Grep from the
  first sample of each file). So the run spent 2.8 s more before its first press, 1.42 s of it in one frame
  during the start of the race, the countdown or the warm-up. Why the first start of the build had this
  frame was not measured (a first build of pipelines or caches would fit, and is not shown).

## 12. The rounding of the durations of 01 to ticks (TD-002 item 5; session 5, headless)

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/rounding_table.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

DATA ticks_per_second=60 (not changed: each rate below is a copy)
ROW tps=60 movement.lane_change_seconds seconds=0.16 ticks_exact=9.6 ticks=10 effective_s=0.16667 error_ms=6.667 error_pct=4.17
ROW tps=60 movement.slide_seconds seconds=0.7 ticks_exact=42.0 ticks=42 effective_s=0.7 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.jump_buffer_seconds seconds=0.1 ticks_exact=6.0 ticks=6 effective_s=0.1 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.slide_buffer_seconds seconds=0.1 ticks_exact=6.0 ticks=6 effective_s=0.1 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.coyote_seconds seconds=0.08 ticks_exact=4.8 ticks=5 effective_s=0.08333 error_ms=3.333 error_pct=4.17
ROW tps=60 movement.jump_air_seconds seconds=0.6 ticks_exact=36.0 ticks=36 effective_s=0.6 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.minor_recovery_seconds seconds=0.35 ticks_exact=21.0 ticks=21 effective_s=0.35 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.major_recovery_seconds seconds=1.2 ticks_exact=72.0 ticks=72 effective_s=1.2 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.fall_recovery_seconds seconds=1.5 ticks_exact=90.0 ticks=90 effective_s=1.5 error_ms=0.0 error_pct=0.0
ROW tps=60 movement.recovery_protection_seconds seconds=0.75 ticks_exact=45.0 ticks=45 effective_s=0.75 error_ms=0.0 error_pct=0.0
ROW tps=60 input.lane_repeat_interval_seconds seconds=0.2 ticks_exact=12.0 ticks=12 effective_s=0.2 error_ms=0.0 error_pct=0.0
ROW tps=60 input.lane_repeat_delay_seconds seconds=0.0 (0 = no repeat; not converted)
ROW tps=120 movement.lane_change_seconds seconds=0.16 ticks_exact=19.2 ticks=19 effective_s=0.15833 error_ms=-1.667 error_pct=-1.04
ROW tps=120 movement.slide_seconds seconds=0.7 ticks_exact=84.0 ticks=84 effective_s=0.7 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.jump_buffer_seconds seconds=0.1 ticks_exact=12.0 ticks=12 effective_s=0.1 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.slide_buffer_seconds seconds=0.1 ticks_exact=12.0 ticks=12 effective_s=0.1 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.coyote_seconds seconds=0.08 ticks_exact=9.6 ticks=10 effective_s=0.08333 error_ms=3.333 error_pct=4.17
ROW tps=120 movement.jump_air_seconds seconds=0.6 ticks_exact=72.0 ticks=72 effective_s=0.6 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.minor_recovery_seconds seconds=0.35 ticks_exact=42.0 ticks=42 effective_s=0.35 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.major_recovery_seconds seconds=1.2 ticks_exact=144.0 ticks=144 effective_s=1.2 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.fall_recovery_seconds seconds=1.5 ticks_exact=180.0 ticks=180 effective_s=1.5 error_ms=0.0 error_pct=0.0
ROW tps=120 movement.recovery_protection_seconds seconds=0.75 ticks_exact=90.0 ticks=90 effective_s=0.75 error_ms=0.0 error_pct=0.0
ROW tps=120 input.lane_repeat_interval_seconds seconds=0.2 ticks_exact=24.0 ticks=24 effective_s=0.2 error_ms=0.0 error_pct=0.0
ROW tps=120 input.lane_repeat_delay_seconds seconds=0.0 (0 = no repeat; not converted)
```

Exit status 0. Two of the durations of 01 are not whole ticks: the lane change (0.16 s: 10 ticks = 0.1667 s at
60, 19 ticks = 0.1583 s at 120) and the coyote time (0.08 s: 5 ticks = 0.0833 s at 60, 10 ticks = 0.0833 s
at 120). Every other duration is exact at both rates.

## 13. Final checks (session 5, after the last change of code or data; nothing else running)

No script under `scripts/`, `scenes/` or `tests/` and no data file changed in sessions 4 and 5 except
`tests/data/test_simulation_defaults.gd` (session 4: its row cites TD-041 item 1); session 5 added the
evidence scripts `lane_lag_check.gd` and `long_frame_place.gd` (outside the scanned roots), and both
sessions changed documents. The exported build therefore holds the game code (`scripts/`, `scenes/`,
`resources/`) that these checks test; its pack, which has no filters (KI-031), holds the earlier text of
that one test file.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

Exit status 0 (the terminal colour codes of the progress lines are left out above). No `SCRIPT ERROR:` and
no `Parse Error:` line.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
ERROR: probe error of the error log test
   at: push_error (core/variant/variant_utility.cpp:1024)
   [GDScript backtrace of 6 frames: test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:190) and the runner]
ERROR: probe error after the log was removed
   at: push_error (core/variant/variant_utility.cpp:1024)
   [GDScript backtrace of 6 frames: the same test (res://tests/app/test_scripted_race_runs.gd:198) and the runner]
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_hud_capture.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/input/test_input_contexts.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead
   at: push_error (core/variant/variant_utility.cpp:1024)
   [GDScript backtrace of 7 frames: configure (res://scripts/racers/racer_visual.gd:58), test_without_a_model_the_box_is_drawn_and_the_reason_logged (res://tests/racers/test_racer_visual.gd:141) and the runner]
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=55652 since_engine_start_msec=55844
TESTS_INFO passed=679 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=82 tests=679 failed=0
```

Exit status 0, 55.7 s of the 60 s that the plan allows (the backtraces of the three `ERROR:` blocks are
shortened in brackets above; every other line is as printed). The three `ERROR:` blocks are the intended
probes of `tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one), as in
every default run since those suites exist. No `SCRIPT ERROR:` and no `Parse Error:` line.

```
$ git diff HEAD -- project.godot export_presets.cfg
```

No output: neither file differs from HEAD at the end of the task.
