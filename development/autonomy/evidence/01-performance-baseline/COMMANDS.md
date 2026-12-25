# 01-performance-baseline: commands and their real output

Task `01-performance-baseline` (Phase 01, task 11 of `docs/plans/PHASE_01.md`). Every command is run from the
repository root, one per tool call, one rendered run at a time; the exit status is 0 unless stated. Long
outputs are shortened only where `...` stands, and never inside a `BENCH_RESULT` line.

## Session 1 (2026-12-25)

Repository HEAD `e98fd6108978` on `dev/fourward-autonomy`. Working tree at the start: only the three
supervisor ledgers were modified (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`).

### 1.1 The per-race record (harness addition, before any export)

The harness recorded no per-race data (only `simulation.races` and the `growth` windows). Additive change,
no existing path changes its meaning (TD-014 item 4):

- `scripts/benchmark/bench_corridor.gd`: `races_begun()` (0 for the greybox corridor).
- `scripts/benchmark/bench_stress_actors.gd`, `bench_stress_corridor.gd`: `races_begun()` (the races begun
  since the build, the race of the build counted).
- `scripts/benchmark/benchmark.gd`: after each `advance_to` of the warm-up and the measured interval it notes a
  race that began; at the start of the measured interval it notes the race in progress (`from_start` true only
  if that race began at or after the start of the interval); the result gains the key `races` when a race was
  noted (stress corridor only).
- `scripts/benchmark/bench_recorder.gd`: `note_race_start`, the race index of every snapshot, `races_record()`
  (per race: frames, seconds, the frame-time statistics of `docs/BENCHMARKING.md` section 3.2 over its
  samples, its first frame, the longest frame that begins inside its first 1.0 s, snapshots, largest and last
  snapshot of static memory, video memory, nodes and objects; `complete` when it began at or after the start
  of the interval and a later race began inside it; growth from the first to the last complete race).
- `tests/benchmark/test_bench_races.gd` (3 tests, hand-computed frames and windows).

`tools/dev/import` — exit 0. Output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`,
`first_scan_filesystem` `[ DONE ]`, `update_scripts_classes` with `BenchCorridor`, `BenchRecorder`,
`BenchStressActors`, `BenchStressCorridor` `[ DONE ]`, `loading_editor_layout` `[ DONE ]`. No `SCRIPT ERROR:`
or `Parse Error:` line.

`tools/dev/run_tests -- --filter=tests/benchmark` — exit 0:

```
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=6107 since_engine_start_msec=6297
TESTS_INFO passed=102 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=11 tests=102 failed=0
```

## Session 2 (2026-12-25)

Repository HEAD `e98fd6108978`; the working tree holds the changes of section 1.1 (`git status`: the five
harness scripts modified, `tests/benchmark/test_bench_races.gd` untracked, the three supervisor ledgers).

### 1.2 Import and the full default test run

`tools/dev/import` — exit 0; the same banner and `[ DONE ]` steps as in section 1.1; no `SCRIPT ERROR:` or
`Parse Error:` line.

`tools/dev/run_tests` (first attempt) — **exit 1**: one failure of the hygiene suite, in the new test file:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/benchmark/test_bench_races.gd:14 has 102 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_DURATION run_msec=57488 since_engine_start_msec=57704
TESTS_INFO passed=698 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=85 tests=699 failed=1
```

Fix: the comment of line 14 is split into two lines (no code change). `tools/dev/run_tests` (second
attempt) — exit 0. The only `ERROR:` lines are the three expected probe errors of
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one), which those tests
provoke on purpose and which earlier tasks' logs show as well; every suite reports `failed=0`:

```
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=57180 since_engine_start_msec=57367
TESTS_INFO passed=699 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=85 tests=699 failed=0
```

The default run takes 57.2 s with the new suite (57.4 s before it in task `01-stress-corridor`; KI-059): the
three tests of the per-race record add well under 0.1 s.

### 1.3 The exported builds and the preflight

The wrapper `tools/dev/export` was not called (denied to three earlier tasks, KI-030); the engine command of
A-042 is used (`docs/BENCHMARKING.md` section 12 step 1). After writing `builds/perf_baseline/README.txt` and
`builds/perf_baseline_debug/README.txt` (folders of their own, TD-042 item 2; no `override.cfg`):

`tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_baseline/perf_baseline.exe` — exit 0;
63.4 KB of output, kept by the tool outside the repository (reading it back was denied, so only its first lines
are quoted): the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem` `[ DONE ]`,
`savepack | Started Packing (102 steps)`, `Storing File:
res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`,
`res://assets/characters/placeholder_racer.glb.import`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`,
`res://resources/benchmark/budget_09_reference_targets.json`,
`res://resources/benchmark/budget_phase00_greybox_scene.json`, the presets.

`tools/dev/godot --headless --export-debug "Windows Desktop" builds/perf_baseline_debug/perf_baseline_debug.exe`
— exit 0; 63.4 KB of output kept outside the repository; the same first lines.

Files written (Glob `builds/perf_baseline*/**`): `perf_baseline.exe`, `perf_baseline.pck`, `README.txt`;
`perf_baseline_debug.exe`, `perf_baseline_debug.console.exe`, `perf_baseline_debug.pck`, `README.txt`.

`git diff HEAD -- project.godot export_presets.cfg` — exit 0, no output (both unchanged).

Both builds hold the harness of section 1.1; no harness code changes after this export.

Preflight (not measurements; their files are in `preflight/` and enter no table):

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_release --out=results/preflight/preflight_release.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_release preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1534 mean_ms=1.9565 median_ms=1.597 p95_ms=3.055 p99_ms=6.029 max_ms=49.173 low1_fps=64.03 hitch33=1 hitch50=0 cpu_ms=0.5306 gpu_ms=1.0213 draw_calls=264.0 primitives=54266.0 hash=9ce9234277b4 out=<outside-res>/preflight_release.json
```

$ tools/dev/run_build builds/perf_baseline_debug/perf_baseline_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_debug --out=results/preflight/preflight_debug.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_debug preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1452 mean_ms=2.0666 median_ms=1.654 p95_ms=3.103 p99_ms=5.611 max_ms=50.314 low1_fps=44.12 hitch33=1 hitch50=1 cpu_ms=0.5384 gpu_ms=1.0306 draw_calls=264.0 primitives=54266.0 hash=9ce9234277b4 out=<outside-res>/preflight_debug.json
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/copy_exported_results.gd -- --only=preflight`
— exit 0:

```
SOURCE res://builds/perf_baseline/results/preflight *.json files=1 -> preflight
COPIED preflight_release.json bytes=14029 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_representative run_kind=warm races.complete=0.0
SOURCE res://builds/perf_baseline_debug/results/preflight *.json files=1 -> preflight
COPIED preflight_debug.json bytes=14146 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_representative run_kind=warm races.complete=0.0
COPY_EXPORTED_RESULTS files=2 copied=2 unchanged=0 failed=0
```

Both files hold the key `races` (one race noted, `from_start` true, 0 complete in 3 s, as intended). In the
debug file `races.per_race[0].static_memory_bytes` is `{max 150727073, last 150512129}`; in the release file it
reads 0 (KI-027): the debug build is the memory source of the race table.

## 2. The rules, written before the first measured run

Written on 2026-12-25 before any run of section 3 was started. They apply `docs/PERFORMANCE_BUDGETS.md`
sections 3, 5.1, 5.2, 6 and 7, `docs/BENCHMARKING.md` section 5 and 09 ("Benchmark and gate process") to the
stress corridor; nothing below changes a target, a budget of section 5.2 or the method.

**R1 Build and conditions.** Every gate number comes from `builds/perf_baseline/perf_baseline.exe`, the exported
release build (`Windows Desktop` preset, official 4.8.stable release template; TD-020), started with
`tools/dev/run_build` through the boot hand-over (TD-042): Forward+ on D3D12 (TD-043), 60 ticks per second
(TD-041), root viewport and window 1920x1080 windowed, VSync off, `Engine.max_fps` 0, seed 20261222, the `high`
profile, density 1, render scale 1.0, warm-up 5 s and 20 s measured, unless a configuration below states
otherwise. Each result records its build type (`context.engine_build_type`, `is_debug_build`,
`is_editor_build`). `builds/perf_baseline_debug/perf_baseline_debug.exe` (exported debug build) is used for one
thing only: the memory of the process per race (KI-027); its numbers stand in tables of their own, labelled.
No editor-binary run enters entry 2; should one be needed, it stands in a separate labelled table.

**R2 Runs.** Each configuration: one cold run first (`--clear-shader-cache` before the `--`,
`--run-kind=cold`), then three warm runs (`--run-kind=warm`); each run is a process of its own; one run per
tool call, never two at a time. File name = label = `<configuration>_<cold1|warm1|warm2|warm3>`. A
configuration's number is the nearest-rank median of its valid warm runs with the min–max spread
(`docs/BENCHMARKING.md` section 5.5); cold runs stand apart. A run that is not valid (`valid=false`, the window
lost focus, a condition other than intended) keeps its file, is listed as not counted, and the configuration
gets one more warm run (`_warm4`, ...). Two failed runs at one configuration stop it; it is then reported as not
established.

**R3 The limit in force.** The unreserved share is 4.165 ms (A-041, `docs/PERFORMANCE_BUDGETS.md` section 4)
unless R6 changes it. A configuration **stays inside** a frame-time limit when the median of its warm p99 frame
times is at most the limit (section 3 of that document).

**R4 Configurations (09 step 2 and the task's items 1 to 3).** All with `--preset=stress_representative`:

| Configuration | Arguments beside the common ones | What it is |
|---|---|---|
| `baseline` | none (all seven layers, `--simulation` and `--hud` on) | The representative corridor: the baseline (item 1); density 1 of the sweep at render scale 1.0 |
| `layers_1_track` | `--layers=track --simulation=off --hud=off` | Scenery layer 1 |
| `layers_2_facades` | `--layers=track,facades --simulation=off --hud=off` | + facades |
| `layers_3_crowd` | `--layers=track,facades,crowd --simulation=off --hud=off` | + crowd |
| `layers_4_skyline` | `--layers=track,facades,crowd,skyline --simulation=off --hud=off` | + skyline |
| `layers_5_train` | `--layers=track,facades,crowd,skyline,train --simulation=off --hud=off` | + moving hazard: **all scenery, no reserved item** |
| `layers_6_racers` | `--layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off` | + four placeholder racers (on the kinematic stand-in) |
| `layers_7_simulation` | `--layers=track,facades,crowd,skyline,train,racers --hud=off` | + the simulation |
| `layers_8_hud` | `--layers=track,facades,crowd,skyline,train,racers` | + the HUD shell; `baseline` adds the effects |
| `quality_medium` | `--quality=medium` | Profile `medium` |
| `quality_low` | `--quality=low` | Profile `low`; **the labelled proxy for the lower-spec target on the reference PC** (item 6) |
| `res_720p` | engine flag `--resolution 1280x720` instead of 1920x1080 | 1280x720 |
| `density_1_scale2` | `--render-scale=2.0` | The render-scale 2.0 proxy (four times the pixels; a GPU-load proxy, not lower-spec hardware); density 1 of the sweep at render scale 2.0 |
| `density_<d>_scale1` | `--density=<d>` | Sweep point at render scale 1.0 (`0p5` for 0.5) |
| `density_<d>_scale2` | `--density=<d> --render-scale=2.0` | Sweep point at render scale 2.0 |
| `races` | `--warmup=0 --duration=330` | Item 5: race 1 from its countdown, five complete races in one process (release build) |
| `races_debug` | `--warmup=0 --duration=330`, on the debug build | Item 5: the memory of the process per race (labelled memory source, KI-027) |

Common arguments: `--quality=high` (unless stated) `--seed=20261222 --warmup=5 --duration=20` (unless stated)
`--run-kind=<cold|warm> --label=<name> --out=results/<name>.json`. The third warm run of `baseline` adds
`--capture=results/baseline.png` (taken after the measured interval; it changes no number). Order: `baseline`,
the eight layer configurations, `quality_medium`, `quality_low`, `res_720p`, `density_1_scale2`, the sweep at
render scale 1.0, the sweep at render scale 2.0, `races`, `races_debug`.

**R5 Recommended profile.** The highest of `high`, `medium`, `low` whose configuration (`baseline`,
`quality_medium`, `quality_low`) stays inside the unreserved share in force. The sweep runs on it (if that is
not `high`, the sweep arguments add its `--quality`).

**R6 The reserved share (A-041 -> the new entry A-053).** The measured cost of the four reserved items of the
corridor (four placeholder racers, the simulation, the HUD shell, the effects) is the median warm p99 of
`baseline` minus that of `layers_5_train` (all scenery, no reserved item); the same difference of the mean
frame time, of the render CPU time and of the render GPU time is reported beside it, and as the bound from the
spreads (largest `baseline` p99 minus smallest `layers_5_train` p99). Per item: racers = `layers_6_racers` −
`layers_5_train`, simulation = `layers_7_simulation` − `layers_6_racers`, HUD = `layers_8_hud` −
`layers_7_simulation`, effects = `baseline` − `layers_8_hud` (differences of medians, reported as measured,
negative values not clamped; p99 is not additive, so the four items need not sum to the total). Decision:
- measured cost (p99 difference) **at most 4.165 ms**: A-053 **confirms** the reserved share of one half
  (4.165 ms); the rest of it (4.165 ms minus the measured cost) stays an unverified planning reserve for the
  items that do not exist yet (audio, card effects, networking, the final athletes). The share is **not
  lowered** in Phase 01: three of the six items of A-041 and the final athletes are not measured.
- measured cost **above 4.165 ms**: A-053 **raises** the reserved share to the measured cost (rounded up to
  0.001 ms); the unreserved share becomes 8.33 ms minus it, and every judgement below uses the new value.
The decision is made from the layer runs before the sweep is judged.

**R7 The density sweep (`docs/PERFORMANCE_BUDGETS.md` sections 5.1 and 6).** On the recommended profile, on the
representative corridor with the reserved items running (all seven layers, simulation and HUD on: section 6 as
written; this judges scenery plus the measured items against the scenery's share, the stricter reading),
`--density` doubled from 0.5 (0.5, 1, 2, 4, 8, 16, 32, 64) at render scale 1.0 and again at render scale 2.0,
one cold and three warm runs per point. The density-1 points are `baseline` and `density_1_scale2`. At each
render scale the sweep ends with the first point that does not stay inside the unreserved share in force
(that point is run in full and reported), or after density 64 (then "capacity not reached" at that scale).
The **budget density** is the highest density at which this point and every lower point stay inside at both
render scales. If density 0.5 does not stay inside at a render scale there is no budget point (R9).
Safety stops: density 64 is the last point; two failed runs at one point stop the sweep at that render scale
(the point is "not established"); a run that does not finish inside the 10 min limit of its tool call, or a
result with `memory.video_bytes.max` above 8 GiB, counts as failed.

**R8 The budgets (sections 5.2 and 6 of that document).** For each row of the table of section 5.2, the Phase 01
value V1 is the largest value that any warm run at the budget density recorded: the three warm runs at render
scale 1.0 and the three at render scale 2.0 for the counts, the three at render scale 1.0 for the memory values
(section 5.2's rule); nothing is interpolated or extrapolated. Against the section 5.2 value V0:
- **confirmed** when V1 >= V0 (the budget point of the Phase 01 corridor holds at least the Phase 00 budget
  inside the share in force);
- **refined** when V1 < V0.
In both cases the Phase 01 corridor budget of the row is V1, the counted value of this derivation (section 6:
"the new counted values replace the old ones ... upward or downward"); the new dated section states V0 beside
it (kept), V1, the outcome and the result files. The rows that the Phase 00 sweep did not vary (distinct
materials, texture memory, lights, shadow-casting lights, particle emitters, particles, collision shapes,
physics bodies) get V1 as their **first measured budget**, stated with whether the Phase 01 sweep varied them
(a value that is the same at every density means "this many were present in every run inside the share", not a
capacity). The budget file `resources/benchmark/budget_phase01_stress_corridor.json` holds the unreserved share
in force as the limit of `frame_time_ms.p99` and V1 of every row. Section 5.2 and the Phase 00 file stay
unchanged.

**R9 No relaxation (section 7 of that document).** A breach is: `baseline` does not stay inside the unreserved
share in force; the budget density is below 1 (the representative composition is above its budget point, at
either render scale); the median of `baseline` misses a target of 09 for the reference PC (mean frame time at
most 8.33 ms, 1 % low at least 90 FPS); or the comparison tool reports a breach of a representative result
against the Phase 01 budget file. A breach is fixed inside the task's scope where possible (and measured again
by these rules), or the performance gate is recorded as **blocked** with its evidence and the task does not
report complete. No limit, budget or target is changed to pass.

**R10 Races (item 5).** `races` on the release build, one cold and three warm runs: with `--warmup=0` the
measured interval begins at scenario time 0, so race 1 is measured from its countdown (`from_start` true);
a race of four lasts 3794 ticks (63.23 s) and starts again in place, so in 330 s races 1 to 5 are complete and
race 6 begins at about 316.2 s. Definitions:
- **full race**: race 1, from its first measured frame to the frame before race 2 begins;
- **start stall**: `startup.time_to_scene_ready_ms`, `startup.first_frame_ms` (the first frame, outside every
  interval) and the longest frame that begins inside the first 1.0 s of race 1 (`start_window_max_ms`);
- **restart stall**: for races 2 to 6, the longest frame that begins inside the first 1.0 s of the race
  (`races.per_race[i].start_window_max_ms`) and its first frame (`first_frame_ms`);
- **hitches**: frames over 33 ms and over 50 ms per race and over the run;
- **memory per race**: the largest and the last snapshot of video memory, nodes and objects per race (release),
  and of the engine allocator `static_memory_bytes` from `races_debug` on the debug build (the memory source of
  task `01-stress-corridor`, KI-027); one cold and three warm runs as well;
- **growth**: the value of the last complete race minus that of the first complete race, for the largest and
  for the last snapshot (`races.growth_first_to_last_complete`); judged against the tolerances of
  `docs/BENCHMARKING.md` section 16.5 (10 nodes, 4 MiB of static memory). Growth beyond them is recorded as a
  defect (a known issue), not excused.
These runs include the start-up of the scene, so their whole-run statistics stand in the race tables only and
never stand beside the steady-state runs.

**R11 Comparison with entry 1.** With `scripts/benchmark/tools/compare_results.gd`: a warm `baseline` run of
entry 2 against the warm exported baseline of entry 1
(`development/autonomy/evidence/00-performance-baseline/bench_exported/exported_high_warm2.json`; both release
builds: the differences come from the changed scene) and against the warm editor-binary baseline of entry 1
(`.../00-performance-baseline/bench/quality_high_warm2.json`; scene and build both differ). The medians of both
entries are compared in a table generated by `check_runs.gd`. The run chosen from each set is the second warm
run, fixed here before the runs.

**R12 Hardware statement.** The reference PC is the only machine (D-025). The lower-spec target and a midrange
PC stay unverified; the `quality_low` runs are labelled "proxy on the reference PC". Platform profilers
(PIX, Nsight, RenderDoc) are not available (KI-006); the numbers are the engine's own monitors.

## 3. The measured runs (exported release build unless stated)

Each `$` line is the exact command; the block under it is the `BENCH_RESULT` line it printed. Every run below
exited 0 and printed, before that line, the banner `Godot Engine v4.8.stable.official.6b1d9928d -
https://godotengine.org` and the device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce
RTX 3080 Ti`, and nothing else, unless a deviation is stated at the run.

### 3.1 `baseline`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=baseline_cold1 --out=results/baseline_cold1.json

```
BENCH_RESULT valid=true label=baseline_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12367 mean_ms=1.6174 median_ms=1.55 p95_ms=2.188 p99_ms=2.492 max_ms=3.59 low1_fps=375.0 hitch33=0 hitch50=0 cpu_ms=0.4597 gpu_ms=0.8744 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm1 --out=results/baseline_warm1.json

```
BENCH_RESULT valid=true label=baseline_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12424 mean_ms=1.61 median_ms=1.546 p95_ms=2.202 p99_ms=2.497 max_ms=3.954 low1_fps=365.1 hitch33=0 hitch50=0 cpu_ms=0.4583 gpu_ms=0.8816 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm2 --out=results/baseline_warm2.json

```
BENCH_RESULT valid=true label=baseline_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12270 mean_ms=1.63 median_ms=1.558 p95_ms=2.217 p99_ms=2.562 max_ms=4.547 low1_fps=346.78 hitch33=0 hitch50=0 cpu_ms=0.4637 gpu_ms=0.8864 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm3 --out=results/baseline_warm3.json --capture=results/baseline.png

```
BENCH_RESULT valid=true label=baseline_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12233 mean_ms=1.635 median_ms=1.557 p95_ms=2.214 p99_ms=2.599 max_ms=4.266 low1_fps=333.56 hitch33=0 hitch50=0 cpu_ms=0.4667 gpu_ms=0.8898 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm3.json
```

### 3.2 `layers_1_track`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_1_track_cold1 --out=results/layers_1_track_cold1.json

```
BENCH_RESULT valid=true label=layers_1_track_cold1 preset=stress_representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=23777 mean_ms=0.8412 median_ms=0.811 p95_ms=1.073 p99_ms=1.227 max_ms=2.19 low1_fps=740.15 hitch33=0 hitch50=0 cpu_ms=0.1956 gpu_ms=0.6064 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm1 --out=results/layers_1_track_warm1.json

```
BENCH_RESULT valid=true label=layers_1_track_warm1 preset=stress_representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23823 mean_ms=0.8395 median_ms=0.81 p95_ms=1.08 p99_ms=1.24 max_ms=2.19 low1_fps=731.24 hitch33=0 hitch50=0 cpu_ms=0.1955 gpu_ms=0.6107 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm2 --out=results/layers_1_track_warm2.json

```
BENCH_RESULT valid=true label=layers_1_track_warm2 preset=stress_representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23581 mean_ms=0.8482 median_ms=0.812 p95_ms=1.105 p99_ms=1.281 max_ms=3.093 low1_fps=651.94 hitch33=0 hitch50=0 cpu_ms=0.1978 gpu_ms=0.6112 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm3 --out=results/layers_1_track_warm3.json

```
BENCH_RESULT valid=true label=layers_1_track_warm3 preset=stress_representative layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23730 mean_ms=0.8428 median_ms=0.811 p95_ms=1.089 p99_ms=1.282 max_ms=2.14 low1_fps=695.8 hitch33=0 hitch50=0 cpu_ms=0.1959 gpu_ms=0.6092 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm3.json
```

### 3.3 `layers_2_facades`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_2_facades_cold1 --out=results/layers_2_facades_cold1.json

```
BENCH_RESULT valid=true label=layers_2_facades_cold1 preset=stress_representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19743 mean_ms=1.013 median_ms=0.973 p95_ms=1.359 p99_ms=1.481 max_ms=2.025 low1_fps=632.06 hitch33=0 hitch50=0 cpu_ms=0.2426 gpu_ms=0.7955 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm1 --out=results/layers_2_facades_warm1.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm1 preset=stress_representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19471 mean_ms=1.0272 median_ms=0.983 p95_ms=1.385 p99_ms=1.551 max_ms=2.54 low1_fps=583.7 hitch33=0 hitch50=0 cpu_ms=0.2398 gpu_ms=0.8006 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm2 --out=results/layers_2_facades_warm2.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm2 preset=stress_representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19435 mean_ms=1.0291 median_ms=0.987 p95_ms=1.383 p99_ms=1.514 max_ms=2.252 low1_fps=603.32 hitch33=0 hitch50=0 cpu_ms=0.2406 gpu_ms=0.8049 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm3 --out=results/layers_2_facades_warm3.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm3 preset=stress_representative layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19403 mean_ms=1.0308 median_ms=0.988 p95_ms=1.393 p99_ms=1.539 max_ms=2.227 low1_fps=600.61 hitch33=0 hitch50=0 cpu_ms=0.2399 gpu_ms=0.8059 draw_calls=102.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm3.json
```

### 3.4 `layers_3_crowd`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_3_crowd_cold1 --out=results/layers_3_crowd_cold1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_cold1 preset=stress_representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19300 mean_ms=1.0363 median_ms=0.994 p95_ms=1.374 p99_ms=1.506 max_ms=2.365 low1_fps=608.07 hitch33=0 hitch50=0 cpu_ms=0.2591 gpu_ms=0.8024 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm1 --out=results/layers_3_crowd_warm1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm1 preset=stress_representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19248 mean_ms=1.0391 median_ms=0.992 p95_ms=1.391 p99_ms=1.614 max_ms=2.812 low1_fps=541.78 hitch33=0 hitch50=0 cpu_ms=0.2577 gpu_ms=0.8101 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm2 --out=results/layers_3_crowd_warm2.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm2 preset=stress_representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19130 mean_ms=1.0455 median_ms=1.0 p95_ms=1.4 p99_ms=1.555 max_ms=2.797 low1_fps=580.92 hitch33=0 hitch50=0 cpu_ms=0.2566 gpu_ms=0.8136 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm3 --out=results/layers_3_crowd_warm3.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm3 preset=stress_representative layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19192 mean_ms=1.0421 median_ms=1.001 p95_ms=1.395 p99_ms=1.545 max_ms=2.22 low1_fps=589.37 hitch33=0 hitch50=0 cpu_ms=0.2558 gpu_ms=0.8169 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm3.json
```

### 3.5 `layers_4_skyline`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_4_skyline_cold1 --out=results/layers_4_skyline_cold1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_cold1 preset=stress_representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18790 mean_ms=1.0644 median_ms=1.024 p95_ms=1.395 p99_ms=1.523 max_ms=2.285 low1_fps=607.03 hitch33=0 hitch50=0 cpu_ms=0.2733 gpu_ms=0.8362 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm1 --out=results/layers_4_skyline_warm1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm1 preset=stress_representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18627 mean_ms=1.0737 median_ms=1.029 p95_ms=1.417 p99_ms=1.563 max_ms=2.454 low1_fps=575.72 hitch33=0 hitch50=0 cpu_ms=0.2734 gpu_ms=0.8415 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm2 --out=results/layers_4_skyline_warm2.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm2 preset=stress_representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18586 mean_ms=1.0761 median_ms=1.033 p95_ms=1.423 p99_ms=1.573 max_ms=2.416 low1_fps=569.79 hitch33=0 hitch50=0 cpu_ms=0.274 gpu_ms=0.8488 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm3 --out=results/layers_4_skyline_warm3.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm3 preset=stress_representative layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18449 mean_ms=1.0841 median_ms=1.039 p95_ms=1.431 p99_ms=1.599 max_ms=2.414 low1_fps=568.14 hitch33=0 hitch50=0 cpu_ms=0.2735 gpu_ms=0.8481 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm3.json
```

### 3.6 `layers_5_train`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_5_train_cold1 --out=results/layers_5_train_cold1.json

```
BENCH_RESULT valid=true label=layers_5_train_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18099 mean_ms=1.1051 median_ms=1.072 p95_ms=1.393 p99_ms=1.536 max_ms=2.454 low1_fps=590.5 hitch33=0 hitch50=0 cpu_ms=0.2942 gpu_ms=0.8433 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm1 --out=results/layers_5_train_warm1.json

```
BENCH_RESULT valid=true label=layers_5_train_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17904 mean_ms=1.1171 median_ms=1.08 p95_ms=1.419 p99_ms=1.6 max_ms=2.657 low1_fps=555.41 hitch33=0 hitch50=0 cpu_ms=0.2954 gpu_ms=0.8495 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm2 --out=results/layers_5_train_warm2.json

```
BENCH_RESULT valid=true label=layers_5_train_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17862 mean_ms=1.1197 median_ms=1.081 p95_ms=1.418 p99_ms=1.588 max_ms=2.72 low1_fps=572.88 hitch33=0 hitch50=0 cpu_ms=0.2964 gpu_ms=0.8531 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm3 --out=results/layers_5_train_warm3.json

```
BENCH_RESULT valid=true label=layers_5_train_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17843 mean_ms=1.1209 median_ms=1.081 p95_ms=1.427 p99_ms=1.619 max_ms=3.148 low1_fps=530.58 hitch33=0 hitch50=0 cpu_ms=0.2959 gpu_ms=0.853 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm3.json
```

### 3.7 `layers_6_racers`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_6_racers_cold1 --out=results/layers_6_racers_cold1.json

```
BENCH_RESULT valid=true label=layers_6_racers_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14867 mean_ms=1.3453 median_ms=1.327 p95_ms=1.629 p99_ms=1.861 max_ms=3.333 low1_fps=461.44 hitch33=0 hitch50=0 cpu_ms=0.375 gpu_ms=0.8813 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm1 --out=results/layers_6_racers_warm1.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14731 mean_ms=1.3577 median_ms=1.331 p95_ms=1.654 p99_ms=2.041 max_ms=3.818 low1_fps=407.51 hitch33=0 hitch50=0 cpu_ms=0.3811 gpu_ms=0.8856 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm2 --out=results/layers_6_racers_warm2.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14806 mean_ms=1.3508 median_ms=1.328 p95_ms=1.643 p99_ms=1.89 max_ms=3.114 low1_fps=469.52 hitch33=0 hitch50=0 cpu_ms=0.3776 gpu_ms=0.89 draw_calls=211.0 primitives=58294.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm3 --out=results/layers_6_racers_warm3.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14769 mean_ms=1.3543 median_ms=1.327 p95_ms=1.655 p99_ms=1.998 max_ms=3.196 low1_fps=431.46 hitch33=0 hitch50=0 cpu_ms=0.3791 gpu_ms=0.889 draw_calls=211.0 primitives=58294.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm3.json
```

### 3.8 `layers_7_simulation`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_7_simulation_cold1 --out=results/layers_7_simulation_cold1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14740 mean_ms=1.3569 median_ms=1.326 p95_ms=1.661 p99_ms=1.916 max_ms=3.199 low1_fps=466.35 hitch33=0 hitch50=0 cpu_ms=0.38 gpu_ms=0.8834 draw_calls=211.0 primitives=58296.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm1 --out=results/layers_7_simulation_warm1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14666 mean_ms=1.3637 median_ms=1.326 p95_ms=1.673 p99_ms=2.0 max_ms=3.418 low1_fps=410.92 hitch33=0 hitch50=0 cpu_ms=0.381 gpu_ms=0.8875 draw_calls=211.0 primitives=58296.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm2 --out=results/layers_7_simulation_warm2.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14868 mean_ms=1.3452 median_ms=1.313 p95_ms=1.654 p99_ms=1.9 max_ms=2.899 low1_fps=473.0 hitch33=0 hitch50=0 cpu_ms=0.3677 gpu_ms=0.8894 draw_calls=211.0 primitives=58296.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --hud=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm3 --out=results/layers_7_simulation_warm3.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14472 mean_ms=1.3821 median_ms=1.324 p95_ms=1.791 p99_ms=2.302 max_ms=3.382 low1_fps=378.8 hitch33=0 hitch50=0 cpu_ms=0.384 gpu_ms=0.89 draw_calls=211.0 primitives=58296.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm3.json
```

### 3.9 `layers_8_hud`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_8_hud_cold1 --out=results/layers_8_hud_cold1.json

```
BENCH_RESULT valid=true label=layers_8_hud_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=13350 mean_ms=1.4982 median_ms=1.431 p95_ms=2.065 p99_ms=2.376 max_ms=4.129 low1_fps=379.3 hitch33=0 hitch50=0 cpu_ms=0.4381 gpu_ms=0.8848 draw_calls=254.0 primitives=59830.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm1 --out=results/layers_8_hud_warm1.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13213 mean_ms=1.5137 median_ms=1.441 p95_ms=2.081 p99_ms=2.487 max_ms=4.584 low1_fps=355.96 hitch33=0 hitch50=0 cpu_ms=0.4408 gpu_ms=0.886 draw_calls=254.0 primitives=59830.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm2 --out=results/layers_8_hud_warm2.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13260 mean_ms=1.5084 median_ms=1.442 p95_ms=2.059 p99_ms=2.401 max_ms=4.304 low1_fps=375.77 hitch33=0 hitch50=0 cpu_ms=0.4379 gpu_ms=0.8886 draw_calls=254.0 primitives=59830.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --layers=track,facades,crowd,skyline,train,racers --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm3 --out=results/layers_8_hud_warm3.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13263 mean_ms=1.508 median_ms=1.44 p95_ms=2.072 p99_ms=2.431 max_ms=4.272 low1_fps=371.36 hitch33=0 hitch50=0 cpu_ms=0.4397 gpu_ms=0.889 draw_calls=254.0 primitives=59830.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm3.json
```

**R6 applied (from the logged p99 values; `check_runs.gd` recomputes it from the files):** `baseline` median
warm p99 2.562 ms minus `layers_5_train` 1.600 ms = **0.962 ms** (spread bound 2.599 − 1.588 = 1.011 ms), at
most 4.165 ms: the reserved share of one half is **confirmed** (A-053); the unreserved share in force for the
sweep stays **4.165 ms**.

### 3.10 `quality_medium`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_medium_cold1 --out=results/quality_medium_cold1.json

```
BENCH_RESULT valid=true label=quality_medium_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14153 mean_ms=1.4132 median_ms=1.355 p95_ms=1.958 p99_ms=2.231 max_ms=3.643 low1_fps=410.46 hitch33=0 hitch50=0 cpu_ms=0.3807 gpu_ms=0.5961 draw_calls=224.0 primitives=44689.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm1 --out=results/quality_medium_warm1.json

```
BENCH_RESULT valid=true label=quality_medium_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14054 mean_ms=1.4232 median_ms=1.355 p95_ms=1.996 p99_ms=2.371 max_ms=4.396 low1_fps=367.91 hitch33=0 hitch50=0 cpu_ms=0.3832 gpu_ms=0.5977 draw_calls=224.0 primitives=44690.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm2 --out=results/quality_medium_warm2.json

```
BENCH_RESULT valid=true label=quality_medium_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14015 mean_ms=1.4272 median_ms=1.36 p95_ms=1.985 p99_ms=2.323 max_ms=3.843 low1_fps=382.57 hitch33=0 hitch50=0 cpu_ms=0.3868 gpu_ms=0.5975 draw_calls=224.0 primitives=44690.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm3 --out=results/quality_medium_warm3.json

```
BENCH_RESULT valid=true label=quality_medium_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14186 mean_ms=1.4099 median_ms=1.35 p95_ms=1.948 p99_ms=2.239 max_ms=3.421 low1_fps=410.9 hitch33=0 hitch50=0 cpu_ms=0.381 gpu_ms=0.5988 draw_calls=224.0 primitives=44689.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm3.json
```

### 3.11 `quality_low` (the labelled proxy for the lower-spec target, on the reference PC)

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_low_cold1 --out=results/quality_low_cold1.json

```
BENCH_RESULT valid=true label=quality_low_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=15367 mean_ms=1.3016 median_ms=1.241 p95_ms=1.854 p99_ms=2.13 max_ms=3.839 low1_fps=427.14 hitch33=0 hitch50=0 cpu_ms=0.3449 gpu_ms=0.3802 draw_calls=198.0 primitives=35902.0 hash=9ce9234277b4 out=<outside-res>/quality_low_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm1 --out=results/quality_low_warm1.json

```
BENCH_RESULT valid=true label=quality_low_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15331 mean_ms=1.3046 median_ms=1.243 p95_ms=1.872 p99_ms=2.209 max_ms=3.689 low1_fps=411.77 hitch33=0 hitch50=0 cpu_ms=0.3463 gpu_ms=0.3804 draw_calls=198.0 primitives=35902.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm2 --out=results/quality_low_warm2.json

```
BENCH_RESULT valid=true label=quality_low_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15364 mean_ms=1.3018 median_ms=1.245 p95_ms=1.848 p99_ms=2.104 max_ms=3.752 low1_fps=437.76 hitch33=0 hitch50=0 cpu_ms=0.3456 gpu_ms=0.3801 draw_calls=198.0 primitives=35902.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm3 --out=results/quality_low_warm3.json

```
BENCH_RESULT valid=true label=quality_low_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=15362 mean_ms=1.302 median_ms=1.245 p95_ms=1.831 p99_ms=2.152 max_ms=3.74 low1_fps=407.02 hitch33=0 hitch50=0 cpu_ms=0.3425 gpu_ms=0.3801 draw_calls=198.0 primitives=35902.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm3.json
```

**R5 applied:** `baseline` (`high`) stays inside 4.165 ms (median warm p99 2.562 ms), so the recommended
profile is `high`; the sweep runs on `high`.

### 3.12 `res_720p`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1280x720 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=res_720p_cold1 --out=results/res_720p_cold1.json

```
BENCH_RESULT valid=true label=res_720p_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1280x720 frames=12071 mean_ms=1.6569 median_ms=1.57 p95_ms=2.246 p99_ms=2.698 max_ms=4.776 low1_fps=325.22 hitch33=0 hitch50=0 cpu_ms=0.4786 gpu_ms=0.5185 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/res_720p_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm1 --out=results/res_720p_warm1.json

```
BENCH_RESULT valid=true label=res_720p_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=12334 mean_ms=1.6216 median_ms=1.55 p95_ms=2.214 p99_ms=2.541 max_ms=4.859 low1_fps=350.53 hitch33=0 hitch50=0 cpu_ms=0.4734 gpu_ms=0.5194 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm2 --out=results/res_720p_warm2.json

```
BENCH_RESULT valid=true label=res_720p_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=12365 mean_ms=1.6175 median_ms=1.548 p95_ms=2.219 p99_ms=2.546 max_ms=3.886 low1_fps=360.89 hitch33=0 hitch50=0 cpu_ms=0.4717 gpu_ms=0.5196 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm3 --out=results/res_720p_warm3.json

```
BENCH_RESULT valid=true label=res_720p_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=12181 mean_ms=1.642 median_ms=1.556 p95_ms=2.285 p99_ms=2.786 max_ms=4.56 low1_fps=315.3 hitch33=0 hitch50=0 cpu_ms=0.4769 gpu_ms=0.5182 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm3.json
```

### 3.13 `density_1_scale2` (the render-scale 2.0 proxy; density 1 of the sweep at render scale 2.0)

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_1_scale2_cold1 --out=results/density_1_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_1_scale2_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6300 mean_ms=3.1749 median_ms=3.097 p95_ms=3.656 p99_ms=3.897 max_ms=4.658 low1_fps=248.19 hitch33=0 hitch50=0 cpu_ms=0.4715 gpu_ms=2.71 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm1 --out=results/density_1_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6273 mean_ms=3.1887 median_ms=3.109 p95_ms=3.684 p99_ms=3.958 max_ms=4.914 low1_fps=243.04 hitch33=0 hitch50=0 cpu_ms=0.4694 gpu_ms=2.7217 draw_calls=264.0 primitives=60568.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm2 --out=results/density_1_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6255 mean_ms=3.1978 median_ms=3.116 p95_ms=3.695 p99_ms=3.942 max_ms=4.853 low1_fps=245.75 hitch33=0 hitch50=0 cpu_ms=0.47 gpu_ms=2.7282 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm3 --out=results/density_1_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6256 mean_ms=3.1973 median_ms=3.117 p95_ms=3.678 p99_ms=3.92 max_ms=4.359 low1_fps=246.62 hitch33=0 hitch50=0 cpu_ms=0.4698 gpu_ms=2.7301 draw_calls=264.0 primitives=60583.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm3.json
```

### 3.14 `density_0p5_scale1`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale1_cold1 --out=results/density_0p5_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12186 mean_ms=1.6413 median_ms=1.556 p95_ms=2.254 p99_ms=2.722 max_ms=4.535 low1_fps=319.44 hitch33=0 hitch50=0 cpu_ms=0.4683 gpu_ms=0.8734 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm1 --out=results/density_0p5_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12298 mean_ms=1.6263 median_ms=1.561 p95_ms=2.202 p99_ms=2.532 max_ms=3.36 low1_fps=368.77 hitch33=0 hitch50=0 cpu_ms=0.4634 gpu_ms=0.8773 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm2 --out=results/density_0p5_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12370 mean_ms=1.617 median_ms=1.548 p95_ms=2.198 p99_ms=2.555 max_ms=4.268 low1_fps=349.84 hitch33=0 hitch50=0 cpu_ms=0.4577 gpu_ms=0.8787 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm3 --out=results/density_0p5_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12265 mean_ms=1.6308 median_ms=1.561 p95_ms=2.205 p99_ms=2.545 max_ms=3.771 low1_fps=364.98 hitch33=0 hitch50=0 cpu_ms=0.4654 gpu_ms=0.8772 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm3.json
```

### 3.15 `density_2_scale1`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale1_cold1 --out=results/density_2_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12326 mean_ms=1.6226 median_ms=1.555 p95_ms=2.209 p99_ms=2.538 max_ms=3.706 low1_fps=360.22 hitch33=0 hitch50=0 cpu_ms=0.4596 gpu_ms=0.9161 draw_calls=267.0 primitives=79293.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm1 --out=results/density_2_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12130 mean_ms=1.6488 median_ms=1.563 p95_ms=2.272 p99_ms=2.689 max_ms=4.652 low1_fps=326.04 hitch33=0 hitch50=0 cpu_ms=0.4668 gpu_ms=0.9186 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm2 --out=results/density_2_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12342 mean_ms=1.6206 median_ms=1.555 p95_ms=2.187 p99_ms=2.497 max_ms=3.928 low1_fps=362.74 hitch33=0 hitch50=0 cpu_ms=0.4573 gpu_ms=0.9188 draw_calls=267.0 primitives=79298.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm3 --out=results/density_2_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12289 mean_ms=1.6276 median_ms=1.556 p95_ms=2.234 p99_ms=2.553 max_ms=3.945 low1_fps=362.83 hitch33=0 hitch50=0 cpu_ms=0.4636 gpu_ms=0.9187 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm3.json
```

### 3.16 `density_4_scale1`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale1_cold1 --out=results/density_4_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12167 mean_ms=1.6439 median_ms=1.563 p95_ms=2.26 p99_ms=2.754 max_ms=5.047 low1_fps=311.27 hitch33=0 hitch50=0 cpu_ms=0.4639 gpu_ms=0.9523 draw_calls=267.0 primitives=116470.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm1 --out=results/density_4_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12306 mean_ms=1.6254 median_ms=1.556 p95_ms=2.237 p99_ms=2.561 max_ms=4.728 low1_fps=340.01 hitch33=0 hitch50=0 cpu_ms=0.4611 gpu_ms=0.955 draw_calls=267.0 primitives=116470.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm2 --out=results/density_4_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12215 mean_ms=1.6374 median_ms=1.564 p95_ms=2.214 p99_ms=2.575 max_ms=4.848 low1_fps=348.43 hitch33=0 hitch50=0 cpu_ms=0.462 gpu_ms=0.957 draw_calls=267.0 primitives=116470.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm3 --out=results/density_4_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11631 mean_ms=1.7196 median_ms=1.607 p95_ms=2.425 p99_ms=3.123 max_ms=6.048 low1_fps=280.92 hitch33=0 hitch50=0 cpu_ms=0.4838 gpu_ms=0.9563 draw_calls=267.0 primitives=116470.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm3.json
```

### 3.17 `density_8_scale1`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_8_scale1_cold1 --out=results/density_8_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_8_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12231 mean_ms=1.6354 median_ms=1.563 p95_ms=2.208 p99_ms=2.526 max_ms=3.813 low1_fps=364.99 hitch33=0 hitch50=0 cpu_ms=0.4619 gpu_ms=1.0327 draw_calls=268.0 primitives=192554.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm1 --out=results/density_8_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12173 mean_ms=1.6431 median_ms=1.566 p95_ms=2.206 p99_ms=2.572 max_ms=4.388 low1_fps=355.68 hitch33=0 hitch50=0 cpu_ms=0.4671 gpu_ms=1.0387 draw_calls=268.0 primitives=192535.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm2 --out=results/density_8_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12188 mean_ms=1.6411 median_ms=1.571 p95_ms=2.201 p99_ms=2.515 max_ms=4.072 low1_fps=362.84 hitch33=0 hitch50=0 cpu_ms=0.4655 gpu_ms=1.0421 draw_calls=268.0 primitives=192554.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm3 --out=results/density_8_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12209 mean_ms=1.6383 median_ms=1.569 p95_ms=2.196 p99_ms=2.496 max_ms=3.625 low1_fps=371.67 hitch33=0 hitch50=0 cpu_ms=0.4649 gpu_ms=1.0419 draw_calls=268.0 primitives=192556.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm3.json
```

### 3.18 `density_16_scale1`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_16_scale1_cold1 --out=results/density_16_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_16_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12088 mean_ms=1.6546 median_ms=1.574 p95_ms=2.224 p99_ms=2.49 max_ms=3.794 low1_fps=368.41 hitch33=0 hitch50=0 cpu_ms=0.4632 gpu_ms=1.1905 draw_calls=269.0 primitives=344163.0 hash=ef00fddd470c out=<outside-res>/density_16_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_16_scale1_warm1 --out=results/density_16_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_16_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11924 mean_ms=1.6773 median_ms=1.582 p95_ms=2.27 p99_ms=2.738 max_ms=4.531 low1_fps=312.67 hitch33=0 hitch50=0 cpu_ms=0.4642 gpu_ms=1.1927 draw_calls=269.0 primitives=344476.0 hash=ef00fddd470c out=<outside-res>/density_16_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_16_scale1_warm2 --out=results/density_16_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_16_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11973 mean_ms=1.6706 median_ms=1.585 p95_ms=2.249 p99_ms=2.599 max_ms=4.175 low1_fps=349.27 hitch33=0 hitch50=0 cpu_ms=0.4653 gpu_ms=1.1986 draw_calls=269.0 primitives=344400.0 hash=ef00fddd470c out=<outside-res>/density_16_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=16 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_16_scale1_warm3 --out=results/density_16_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_16_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=16.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12049 mean_ms=1.66 median_ms=1.58 p95_ms=2.228 p99_ms=2.52 max_ms=3.991 low1_fps=356.92 hitch33=0 hitch50=0 cpu_ms=0.4643 gpu_ms=1.2035 draw_calls=269.0 primitives=344400.0 hash=ef00fddd470c out=<outside-res>/density_16_scale1_warm3.json
```

### 3.19 `density_32_scale1`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_32_scale1_cold1 --out=results/density_32_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_32_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11171 mean_ms=1.7904 median_ms=1.703 p95_ms=2.296 p99_ms=2.563 max_ms=3.922 low1_fps=351.84 hitch33=0 hitch50=0 cpu_ms=0.46 gpu_ms=1.4352 draw_calls=270.0 primitives=656520.0 hash=65d1b9244330 out=<outside-res>/density_32_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_32_scale1_warm1 --out=results/density_32_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_32_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11099 mean_ms=1.8021 median_ms=1.708 p95_ms=2.333 p99_ms=2.626 max_ms=4.286 low1_fps=354.71 hitch33=0 hitch50=0 cpu_ms=0.4596 gpu_ms=1.4442 draw_calls=270.0 primitives=656046.0 hash=65d1b9244330 out=<outside-res>/density_32_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_32_scale1_warm2 --out=results/density_32_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_32_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11082 mean_ms=1.8049 median_ms=1.719 p95_ms=2.305 p99_ms=2.582 max_ms=4.122 low1_fps=350.48 hitch33=0 hitch50=0 cpu_ms=0.4591 gpu_ms=1.4515 draw_calls=270.0 primitives=656046.0 hash=65d1b9244330 out=<outside-res>/density_32_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=32 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_32_scale1_warm3 --out=results/density_32_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_32_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=32.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11032 mean_ms=1.8129 median_ms=1.725 p95_ms=2.315 p99_ms=2.625 max_ms=5.215 low1_fps=332.93 hitch33=0 hitch50=0 cpu_ms=0.4581 gpu_ms=1.455 draw_calls=270.0 primitives=656846.0 hash=65d1b9244330 out=<outside-res>/density_32_scale1_warm3.json
```

### 3.20 `density_64_scale1` (the last point of R7 at render scale 1.0)

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=64 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_64_scale1_cold1 --out=results/density_64_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_64_scale1_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=64.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=8772 mean_ms=2.2802 median_ms=2.234 p95_ms=2.72 p99_ms=3.0 max_ms=4.226 low1_fps=308.83 hitch33=0 hitch50=0 cpu_ms=0.4615 gpu_ms=1.8933 draw_calls=271.0 primitives=1284533.0 hash=b93650db00cd out=<outside-res>/density_64_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=64 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_64_scale1_warm1 --out=results/density_64_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_64_scale1_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=64.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8804 mean_ms=2.2719 median_ms=2.225 p95_ms=2.704 p99_ms=2.903 max_ms=4.195 low1_fps=326.6 hitch33=0 hitch50=0 cpu_ms=0.4583 gpu_ms=1.8878 draw_calls=271.0 primitives=1284532.0 hash=b93650db00cd out=<outside-res>/density_64_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=64 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_64_scale1_warm2 --out=results/density_64_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_64_scale1_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=64.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8729 mean_ms=2.2913 median_ms=2.247 p95_ms=2.72 p99_ms=2.976 max_ms=4.787 low1_fps=308.03 hitch33=0 hitch50=0 cpu_ms=0.461 gpu_ms=1.9031 draw_calls=271.0 primitives=1284532.0 hash=b93650db00cd out=<outside-res>/density_64_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=64 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_64_scale1_warm3 --out=results/density_64_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_64_scale1_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=64.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8697 mean_ms=2.2997 median_ms=2.249 p95_ms=2.732 p99_ms=3.024 max_ms=4.775 low1_fps=304.64 hitch33=0 hitch50=0 cpu_ms=0.4626 gpu_ms=1.9098 draw_calls=271.0 primitives=1284532.0 hash=b93650db00cd out=<outside-res>/density_64_scale1_warm3.json
```

**R7 at render scale 1.0:** every point from 0.5 to 64 stays inside 4.165 ms (density 64: median warm p99
2.976 ms). The sweep at render scale 1.0 ends at its last point: **capacity not reached at render scale 1.0**.

### 3.21 `density_0p5_scale2`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale2_cold1 --out=results/density_0p5_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6387 mean_ms=3.1317 median_ms=3.053 p95_ms=3.62 p99_ms=3.858 max_ms=4.309 low1_fps=250.72 hitch33=0 hitch50=0 cpu_ms=0.4744 gpu_ms=2.6676 draw_calls=264.0 primitives=51250.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm1 --out=results/density_0p5_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6363 mean_ms=3.1437 median_ms=3.064 p95_ms=3.642 p99_ms=3.901 max_ms=5.047 low1_fps=244.04 hitch33=0 hitch50=0 cpu_ms=0.4789 gpu_ms=2.6836 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm2 --out=results/density_0p5_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6365 mean_ms=3.1422 median_ms=3.059 p95_ms=3.634 p99_ms=3.879 max_ms=5.922 low1_fps=243.57 hitch33=0 hitch50=0 cpu_ms=0.4807 gpu_ms=2.6874 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm3 --out=results/density_0p5_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6379 mean_ms=3.1356 median_ms=3.057 p95_ms=3.635 p99_ms=3.897 max_ms=4.483 low1_fps=247.03 hitch33=0 hitch50=0 cpu_ms=0.4719 gpu_ms=2.6698 draw_calls=264.0 primitives=51245.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm3.json
```

### 3.22 `density_2_scale2`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale2_cold1 --out=results/density_2_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale2_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6190 mean_ms=3.2314 median_ms=3.154 p95_ms=3.708 p99_ms=3.95 max_ms=4.309 low1_fps=246.67 hitch33=0 hitch50=0 cpu_ms=0.4694 gpu_ms=2.7643 draw_calls=267.0 primitives=79259.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm1 --out=results/density_2_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6152 mean_ms=3.2511 median_ms=3.171 p95_ms=3.727 p99_ms=3.966 max_ms=4.744 low1_fps=242.63 hitch33=0 hitch50=0 cpu_ms=0.471 gpu_ms=2.7764 draw_calls=267.0 primitives=79298.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm2 --out=results/density_2_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6144 mean_ms=3.2554 median_ms=3.177 p95_ms=3.748 p99_ms=3.983 max_ms=4.556 low1_fps=242.44 hitch33=0 hitch50=0 cpu_ms=0.4685 gpu_ms=2.7824 draw_calls=267.0 primitives=79264.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm3 --out=results/density_2_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6108 mean_ms=3.2747 median_ms=3.195 p95_ms=3.774 p99_ms=4.014 max_ms=5.388 low1_fps=238.79 hitch33=0 hitch50=0 cpu_ms=0.4729 gpu_ms=2.7958 draw_calls=267.0 primitives=79259.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm3.json
```

### 3.23 `density_4_scale2`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale2_cold1 --out=results/density_4_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale2_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6043 mean_ms=3.3098 median_ms=3.231 p95_ms=3.779 p99_ms=4.031 max_ms=4.597 low1_fps=240.98 hitch33=0 hitch50=0 cpu_ms=0.4746 gpu_ms=2.8323 draw_calls=267.0 primitives=116552.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm1 --out=results/density_4_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6024 mean_ms=3.3206 median_ms=3.246 p95_ms=3.774 p99_ms=4.0 max_ms=4.445 low1_fps=243.16 hitch33=0 hitch50=0 cpu_ms=0.4673 gpu_ms=2.8407 draw_calls=267.0 primitives=116470.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm2 --out=results/density_4_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5996 mean_ms=3.3356 median_ms=3.255 p95_ms=3.826 p99_ms=4.082 max_ms=4.762 low1_fps=237.52 hitch33=0 hitch50=0 cpu_ms=0.4789 gpu_ms=2.8574 draw_calls=267.0 primitives=116552.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm3 --out=results/density_4_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5988 mean_ms=3.3404 median_ms=3.266 p95_ms=3.806 p99_ms=4.091 max_ms=4.698 low1_fps=235.88 hitch33=0 hitch50=0 cpu_ms=0.4701 gpu_ms=2.8594 draw_calls=267.0 primitives=116470.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm3.json
```

### 3.24 `density_8_scale2`

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_8_scale2_cold1 --out=results/density_8_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_8_scale2_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=5809 mean_ms=3.4431 median_ms=3.362 p95_ms=3.919 p99_ms=4.189 max_ms=4.559 low1_fps=231.54 hitch33=0 hitch50=0 cpu_ms=0.4729 gpu_ms=2.9595 draw_calls=268.0 primitives=192459.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm1 --out=results/density_8_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5809 mean_ms=3.4431 median_ms=3.363 p95_ms=3.914 p99_ms=4.136 max_ms=4.412 low1_fps=236.91 hitch33=0 hitch50=0 cpu_ms=0.4776 gpu_ms=2.96 draw_calls=268.0 primitives=192454.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm2 --out=results/density_8_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5788 mean_ms=3.4555 median_ms=3.376 p95_ms=3.931 p99_ms=4.167 max_ms=4.629 low1_fps=233.08 hitch33=0 hitch50=0 cpu_ms=0.4739 gpu_ms=2.9705 draw_calls=268.0 primitives=192455.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm3 --out=results/density_8_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5772 mean_ms=3.4656 median_ms=3.384 p95_ms=3.947 p99_ms=4.199 max_ms=4.974 low1_fps=230.17 hitch33=0 hitch50=0 cpu_ms=0.4783 gpu_ms=2.982 draw_calls=268.0 primitives=192452.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm3.json
```

**R7 at render scale 2.0:** density 0.5, 1, 2 and 4 stay inside 4.165 ms (median warm p99 3.897, 3.942, 3.983,
4.082 ms); density 8 does not (4.167 ms, 0.002 ms above the limit; the rule of R3 is applied as written). The
sweep at render scale 2.0 ends at density 8. **Budget density (R7): 4** — the highest density at which it and
every lower point stay inside at both render scales. No safety stop was hit.

### 3.25 `races` (release build; R10)

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_cold1 --out=results/races_cold1.json

```
BENCH_RESULT valid=true label=races_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=211533 mean_ms=1.56 median_ms=1.5 p95_ms=2.16 p99_ms=2.524 max_ms=28.2 low1_fps=347.45 hitch33=0 hitch50=0 cpu_ms=0.4369 gpu_ms=0.9022 draw_calls=239.0 primitives=57817.0 hash=9ce9234277b4 out=<outside-res>/races_cold1.json
```

Check of the per-race record in the written file (Grep of `"noted"|"complete"|"start_window_max_ms"|
"begun_seconds"|"first_frame_ms"` in `builds/perf_baseline/results/races_cold1.json`): `noted` 6, `complete` 5;
races begun at 0.0, 63.253335, 126.503608, 189.754676, 253.004801 and 316.255387 s; races 1 to 5 `complete`
true, race 6 false; `start_window_max_ms` 28.2, 5.926, 5.779, 5.906, 5.372, 4.938; the start-up first frame
`startup.first_frame_ms` 50.921. The tables of entry 2 take these values from the files by `check_runs.gd`.

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm1 --out=results/races_warm1.json

```
BENCH_RESULT valid=true label=races_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=211374 mean_ms=1.5612 median_ms=1.5 p95_ms=2.171 p99_ms=2.537 max_ms=26.919 low1_fps=347.42 hitch33=0 hitch50=0 cpu_ms=0.4354 gpu_ms=0.9046 draw_calls=239.0 primitives=57820.0 hash=9ce9234277b4 out=<outside-res>/races_warm1.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm2 --out=results/races_warm2.json

```
BENCH_RESULT valid=true label=races_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=211649 mean_ms=1.5592 median_ms=1.501 p95_ms=2.152 p99_ms=2.517 max_ms=28.926 low1_fps=349.08 hitch33=0 hitch50=0 cpu_ms=0.4363 gpu_ms=0.9067 draw_calls=239.0 primitives=57821.0 hash=9ce9234277b4 out=<outside-res>/races_warm2.json
```

$ tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm3 --out=results/races_warm3.json

```
BENCH_RESULT valid=true label=races_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=212218 mean_ms=1.555 median_ms=1.494 p95_ms=2.143 p99_ms=2.514 max_ms=39.422 low1_fps=349.09 hitch33=1 hitch50=0 cpu_ms=0.432 gpu_ms=0.9085 draw_calls=239.0 primitives=57822.0 hash=9ce9234277b4 out=<outside-res>/races_warm3.json
```

### 3.26 `races_debug` (exported debug build: the labelled memory source of R10, KI-027)

$ tools/dev/run_build builds/perf_baseline_debug/perf_baseline_debug.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_debug_cold1 --out=results/races_debug_cold1.json

```
BENCH_RESULT valid=true label=races_debug_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=200081 mean_ms=1.6493 median_ms=1.584 p95_ms=2.328 p99_ms=2.717 max_ms=36.508 low1_fps=327.34 hitch33=1 hitch50=0 cpu_ms=0.4562 gpu_ms=0.9016 draw_calls=239.0 primitives=57818.0 hash=9ce9234277b4 out=<outside-res>/races_debug_cold1.json
```

Session 3 (2026-12-25) continues here with the same builds (no export, no harness change in between).

$ tools/dev/run_build builds/perf_baseline_debug/perf_baseline_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm1 --out=results/races_debug_warm1.json

```
BENCH_RESULT valid=true label=races_debug_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=199266 mean_ms=1.6561 median_ms=1.586 p95_ms=2.341 p99_ms=2.772 max_ms=23.854 low1_fps=314.04 hitch33=0 hitch50=0 cpu_ms=0.4556 gpu_ms=0.8951 draw_calls=239.0 primitives=57821.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm1.json
```

$ tools/dev/run_build builds/perf_baseline_debug/perf_baseline_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm2 --out=results/races_debug_warm2.json

```
BENCH_RESULT valid=true label=races_debug_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=198334 mean_ms=1.6639 median_ms=1.593 p95_ms=2.348 p99_ms=2.783 max_ms=31.54 low1_fps=314.11 hitch33=0 hitch50=0 cpu_ms=0.4577 gpu_ms=0.8997 draw_calls=239.0 primitives=57819.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm2.json
```

$ tools/dev/run_build builds/perf_baseline_debug/perf_baseline_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm3 --out=results/races_debug_warm3.json

```
BENCH_RESULT valid=true label=races_debug_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=200243 mean_ms=1.648 median_ms=1.583 p95_ms=2.326 p99_ms=2.711 max_ms=26.463 low1_fps=327.26 hitch33=0 hitch50=0 cpu_ms=0.4557 gpu_ms=0.9001 draw_calls=239.0 primitives=57818.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm3.json
```

All runs of R4 are done; every run printed `valid=true`, none had to be repeated.

## 4. Copy and index (session 3)

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/copy_exported_results.gd`
— exit 0 (the script exits 1 if any copy is not byte-identical or nothing was found). Its 30.9 KB of output was
kept by the tool outside the repository and is not read back (reading such a file was denied, section 1.3);
its first lines:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_baseline/results *.json files=100 -> bench
COPIED baseline_cold1.json bytes=14033 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_representative run_kind=cold races.complete=0.0
COPIED baseline_warm1.json bytes=14036 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_representative run_kind=warm races.complete=0.0
...
```

The second call checks every copy against its source by SHA-256 and copies nothing (all 107 unchanged):

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/copy_exported_results.gd -- --new`
— exit 0:

```
SOURCE res://builds/perf_baseline/results *.json files=100 -> bench
SOURCE res://builds/perf_baseline/results *.png files=1 -> captures
SOURCE res://builds/perf_baseline_debug/results *.json files=4 -> bench_debug
SOURCE res://builds/perf_baseline/results/preflight *.json files=1 -> preflight
SOURCE res://builds/perf_baseline_debug/results/preflight *.json files=1 -> preflight
COPY_EXPORTED_RESULTS files=107 copied=0 unchanged=107 failed=0
```

100 release files = 25 configurations of R4 (all but `races_debug`) times one cold and three warm runs; 4 debug
files = `races_debug`. The build type, renderer and validity of each file are checked again by `check_runs.gd`
(section 5).

`tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/01-performance-baseline/bench`
— exit 0:

```
BENCH_INDEX_OK files=100 valid=100 invalid=0 unreadable=0 warm_configurations=25 out=res://development/autonomy/evidence/01-performance-baseline/bench/INDEX.md
```

`tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/01-performance-baseline/bench_debug`
— exit 0:

```
BENCH_INDEX_OK files=4 valid=4 invalid=0 unreadable=0 warm_configurations=1 out=res://development/autonomy/evidence/01-performance-baseline/bench_debug/INDEX.md
```

## 5. What grows from race to race: a control experiment (session 3)

Reading the four `races_debug` files (`races.growth_first_to_last_complete`) gave the same static-memory growth
from race 1 to race 5 in all four runs: **4,445,596 bytes, above the 4 MiB tolerance (4,194,304 bytes) of R10**,
with node and object counts constant (growth 0) and video memory +131,072 bytes. Per race (warm1, `last`
snapshot): 151,572,905, 152,949,441, 154,176,865, 155,836,621, 156,018,501 and 156,019,233 bytes in race 6 —
steps of +1.38, +1.23, +1.66 and +0.18 MB, then flat. Identical steps in four runs with different frame counts
point to the capacity steps of growing arrays. The benchmark recorder keeps every frame sample of the measured
interval (`frame_times_usec`, `_render_cpu_ms`, `_render_gpu_ms`: 24 bytes per frame) and one value of 14 series
per 0.25 s snapshot, so its own storage grows with the run. That is a hypothesis until measured; the control
experiment `instrument_memory_replay.gd` (this folder) appends exactly the recorder's elements, race by race,
for the frames and snapshots each race recorded, and reads the static monitor where the recorder reads it:

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/instrument_memory_replay.gd`
— exit 0 (editor binary, a debug build: the monitor reads 0 in a release build; headless is right here because
the experiment allocates arrays and renders nothing):

```
REPLAY races_debug_cold1 race=1 frames=38304 snapshots=253 recorded_growth=0 replayed_growth=0 unexplained=0
REPLAY races_debug_cold1 race=2 frames=38359 snapshots=253 recorded_growth=1376536 replayed_growth=1363268 unexplained=13268
REPLAY races_debug_cold1 race=3 frames=38500 snapshots=253 recorded_growth=2603960 replayed_growth=2590008 unexplained=13952
REPLAY races_debug_cold1 race=4 frames=38333 snapshots=253 recorded_growth=4263716 replayed_growth=4249064 unexplained=14652
REPLAY races_debug_cold1 race=5 frames=38456 snapshots=253 recorded_growth=4445596 replayed_growth=4430300 unexplained=15296
REPLAY races_debug_cold1 race=6 frames=8129 snapshots=56 recorded_growth=4446328 replayed_growth=4430300 unexplained=16028
REPLAY races_debug_warm1 race=1 frames=38315 snapshots=253 recorded_growth=0 replayed_growth=0 unexplained=0
REPLAY races_debug_warm1 race=2 frames=38432 snapshots=253 recorded_growth=1376536 replayed_growth=1363268 unexplained=13268
REPLAY races_debug_warm1 race=3 frames=37547 snapshots=253 recorded_growth=2603960 replayed_growth=2590008 unexplained=13952
REPLAY races_debug_warm1 race=4 frames=38426 snapshots=253 recorded_growth=4263716 replayed_growth=4249064 unexplained=14652
REPLAY races_debug_warm1 race=5 frames=38381 snapshots=253 recorded_growth=4445596 replayed_growth=4430300 unexplained=15296
REPLAY races_debug_warm1 race=6 frames=8165 snapshots=56 recorded_growth=4446328 replayed_growth=4430300 unexplained=16028
REPLAY races_debug_warm2 race=1 frames=38294 snapshots=253 recorded_growth=0 replayed_growth=0 unexplained=0
REPLAY races_debug_warm2 race=2 frames=38279 snapshots=253 recorded_growth=1376536 replayed_growth=1363268 unexplained=13268
REPLAY races_debug_warm2 race=3 frames=38392 snapshots=253 recorded_growth=2603960 replayed_growth=2590008 unexplained=13952
REPLAY races_debug_warm2 race=4 frames=37045 snapshots=253 recorded_growth=4263716 replayed_growth=4249064 unexplained=14652
REPLAY races_debug_warm2 race=5 frames=38239 snapshots=253 recorded_growth=4445596 replayed_growth=4430300 unexplained=15296
REPLAY races_debug_warm2 race=6 frames=8085 snapshots=56 recorded_growth=4446328 replayed_growth=4430300 unexplained=16028
REPLAY races_debug_warm3 race=1 frames=38483 snapshots=253 recorded_growth=0 replayed_growth=0 unexplained=0
REPLAY races_debug_warm3 race=2 frames=38595 snapshots=253 recorded_growth=1376536 replayed_growth=1363268 unexplained=13268
REPLAY races_debug_warm3 race=3 frames=38274 snapshots=253 recorded_growth=2603960 replayed_growth=2590008 unexplained=13952
REPLAY races_debug_warm3 race=4 frames=38241 snapshots=253 recorded_growth=4263716 replayed_growth=4249064 unexplained=14652
REPLAY races_debug_warm3 race=5 frames=38514 snapshots=253 recorded_growth=4445596 replayed_growth=4430300 unexplained=15296
REPLAY races_debug_warm3 race=6 frames=8136 snapshots=56 recorded_growth=4446328 replayed_growth=4430300 unexplained=16028
REPLAY_DONE runs=4 failed=0 out=res://development/autonomy/evidence/01-performance-baseline/memory_replay/instrument_memory_replay.json
```

Reading: the recorder's own storage, replayed alone, grows by 4,430,300 of the 4,445,596 bytes, in the same steps
as the runs. What it does not explain is 15,296 bytes from race 1 to race 5 (13,268 bytes at the first restart,
then 644 to 700 bytes per race), the same in all four runs. By R10 the recorded growth is beyond the tolerance
and is recorded as a defect: a defect of the instrument (its per-race memory record includes its own sample
storage), not excused and entered in `docs/KNOWN_ISSUES.md`; the 15,296 bytes that are left are the growth that
the corridor's process shows beside the instrument, inside the tolerance. The replay runs on the editor binary,
not on the exported debug template (both are debug builds of 4.8.stable; its allocator counts are not checked
against the template), and it spreads the snapshots evenly over the frames of a race.

A second, separate observation from the same reading: `simulation.hazard_visual_error_m` is 0.166674 m in race
runs (tolerance 0.001 m) where `simulation.ticks_after_interval` is 1. `BenchStressCorridor.on_measure_end` calls
`finish_interval()`, which steps the missing tick, before it measures the error, so the drawn train is compared
with a state one tick ahead: the train moves 600 m in 60 s (`resources/maps/stress_corridor_course.tres`), 0.1667 m
per tick at 60 ticks per second. `check_runs.gd` (section 6) lists the error and the extra ticks of every run.

## 6. Checks, decisions and tables (session 3)

`check_runs.gd` (this folder) checks every run against its configuration (R1 to R4), the log, the timeline and
the machine record, applies R5 to R11 and writes `tables.md`. First run (before the budget file and entry 2):

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/check_runs.gd` — exit 0:

```
HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 ... hitch33=0 hitch50=0 ...
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=baseline_cold1 ... hitch33=0.0 hitch50=0.0 ...
DECISION R6 cost_ms=0.962 bound_ms=1.011 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=64 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
BUDGET_V1 render_counts.draw_calls.mean=267
BUDGET_V1 render_counts.draw_calls.max=285
BUDGET_V1 render_counts.primitives.mean=116552
BUDGET_V1 render_counts.primitives.max=135392
BUDGET_V1 render_counts.objects.mean=346
BUDGET_V1 composition.distinct_materials=55
BUDGET_V1 composition.mesh_surfaces=268
BUDGET_V1 memory.texture_bytes.max=310738944
BUDGET_V1 memory.video_bytes.max=394166272
BUDGET_V1 composition.lights=1
BUDGET_V1 composition.shadow_casting_lights=1
BUDGET_V1 composition.particle_emitters=10
BUDGET_V1 composition.particle_count=376
BUDGET_V1 nodes.count.max=482
BUDGET_V1 colliders.collision_shapes=12
BUDGET_V1 colliders.physics_bodies=4
BUDGET_FILE_CHECK skipped: file not found
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 2 yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:104,hitch50:104
RUN_WINDOW first_scene_ready_utc=2026-12-25T02:57:31 last_scene_ready_utc=2026-12-25T04:36:29
RUN_INTEGRITY files=104 problems=0 not_counted=0 log_result_lines=104/104 log_commands=104/104 same_machine_record=104/104 min_gap_between_runs_s=2.942
CHECK_RUNS_OK
```

(The two diagnosis lines are shortened at `...` only; the one difference is that a whole number read back from
JSON prints with a decimal point, counted by `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY`.) Against section 5.2 (V0):
refined (V1 < V0) are draw calls mean 267 / 397 and highest 285 / 414, primitives mean 116,552 / 209,811 and
highest 135,392 / 236,420, objects in a frame 346 / 1,887, mesh surfaces 268 / 3,020, texture memory
310,738,944 / 330,371,072, nodes 482 / 3,241, collision shapes 12 / 159, physics bodies 4 / 13; confirmed
(V1 >= V0) are materials 55 / 38, video memory 394,166,272 / 377,622,528, lights 1 / 1, shadow-casting lights
1 / 1, emitters 10 / 9, particles 376 / 352. The script states the outcome per row in `tables.md`.

## Session 4 (2026-12-25)

Repository HEAD `e98fd6108978`; the working tree holds the changes of sessions 1 to 3 (`git status` at the start:
the five harness scripts modified, `tests/benchmark/test_bench_races.gd` and this folder untracked, the three
supervisor ledgers modified).

### 7.1 The Phase 01 budget file and the test of its form

Written: `resources/benchmark/budget_phase01_stress_corridor.json` (schema `fourward.benchmark.budget/1`, name
"Phase 01 stress corridor scene budgets", `provisional` true, 17 upper limits in the order of the Phase 00 file:
`frame_time_ms.p99` max 4.165, the unreserved share in force (R6), then the 16 values `BUDGET_V1` of section 6)
and `tests/benchmark/test_bench_budget_phase01.gd` (4 tests: it loads, is usable and provisional and names its
derivation; it limits the rows of the Phase 00 file in their order with upper limits only, and the Phase 00 file
keeps its 17 limits; the frame-time limit is one half of 8.33 ms and every other limit is a whole positive count
with a note; a synthetic result has every metric and an invalid result breaches every limit). The Phase 00 file
is unchanged.

`tools/dev/import` — exit 0; the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem`
`[ DONE ]`, `loading_editor_layout` `[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests -- --filter=tests/benchmark` — exit 0:

```
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=6117 since_engine_start_msec=6297
TESTS_INFO passed=106 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=12 tests=106 failed=0
```

### 7.2 `check_runs.gd` with the budget file (second run)

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/check_runs.gd` — exit 0.
The output equals that of section 6 line for line (the same `DECISION` and `BUDGET_V1` lines, the same
`RUN_INTEGRITY` line) except one line:

```
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 provisional=true
```

`tables.md` now also holds the rows "R9 (4)" (3 of 3 warm `baseline` runs inside all 17 limits) and the table
"Runs against the budget files".

### 7.3 The comparison tool against the budget files

`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json`
— exit 0:

```
BENCH_BUDGET result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json budget=res://resources/benchmark/budget_phase01_stress_corridor.json
budget: Phase 01 stress corridor scene budgets (provisional)
result: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165      2.562    +1.603      ok
render_counts.draw_calls.mean            max 267        264        +3      ok
render_counts.draw_calls.max             max 285        277        +8      ok
render_counts.primitives.mean         max 116552      60582    +55970      ok
render_counts.primitives.max          max 135392      68500    +66892      ok
render_counts.objects.mean               max 346        343        +3      ok
composition.distinct_materials            max 55         55         0      ok
composition.mesh_surfaces                max 268        268         0      ok
memory.texture_bytes.max           max 310738944  310738944         0      ok
memory.video_bytes.max             max 394166272  394166272         0      ok
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters             max 10         10         0      ok
composition.particle_count               max 376        376         0      ok
nodes.count.max                          max 482        482         0      ok
colliders.collision_shapes                max 12         12         0      ok
colliders.physics_bodies                   max 4          4         0      ok
BENCH_BUDGET_OK limits=17 breaches=0
```

`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --budget=res://resources/benchmark/budget_09_reference_targets.json`
— exit 0:

```
BENCH_BUDGET result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json budget=res://resources/benchmark/budget_09_reference_targets.json
budget: 09 reference-PC frame-time targets (provisional)
result: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
metric                               limit   value  headroom  status
---------------------------------  -------  ------  --------  ------
frame_time_ms.mean_fps             min 120  613.49   +493.49      ok
frame_time_ms.one_percent_low_fps   min 90  346.78   +256.78      ok
BENCH_BUDGET_OK limits=2 breaches=0
```

Zero headroom in 12 rows is expected: the representative composition holds the same materials, surfaces, lights,
emitters, nodes and colliders at every density (they do not change with `--density`), and its memory equals that
of density 4 at render scale 1.0. These limits are what was present, not a capacity (R8).

### 7.4 The comparison tool: entry 2 against entry 1 (R11)

`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/00-performance-baseline/bench_exported/exported_high_warm2.json --b=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json`
— exit 0 (both exported release builds of the official 4.8.stable template; the scene differs):

```
BENCH_COMPARE a=res://development/autonomy/evidence/00-performance-baseline/bench_exported/exported_high_warm2.json b=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json
a: label=exported_high_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=14199 hash=d95c160cd165
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
condition differs: preset: representative -> stress_representative
condition differs: composition_hash: d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad -> 9ce9234277b45d79eb1ff3ff5b938c49cef72abd9157ff6d0a56c8992b1614ff
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms     1.4086       1.63      +0.2214   +15.72
frame_time_ms.median                                    ms      1.383      1.558       +0.175   +12.65
frame_time_ms.p95                                       ms      1.667      2.217        +0.55   +32.99
frame_time_ms.p99                                       ms      1.888      2.562       +0.674    +35.7
frame_time_ms.max                                       ms       3.07      4.547       +1.477   +48.11
frame_time_ms.mean_fps                                 FPS     709.95     613.49       -96.46   -13.59
frame_time_ms.one_percent_low_fps                      FPS     474.48     346.78       -127.7   -26.91
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4645     0.4637      -0.0008    -0.17
render_cpu_ms.p95                                       ms      0.539      0.576       +0.037    +6.86
render_gpu_ms.mean                                      ms      0.828     0.8864      +0.0584    +7.05
render_gpu_ms.p95                                       ms      0.842      0.901       +0.059    +7.01
physics.time_ms.max                                     ms      0.311      0.048       -0.263   -84.57
render_counts.draw_calls.mean                        calls        308        264          -44   -14.29
render_counts.draw_calls.max                         calls        324        277          -47   -14.51
render_counts.primitives.mean                   primitives      58874      60582        +1708     +2.9
render_counts.primitives.max                    primitives      64856      68500        +3644    +5.62
render_counts.objects.mean                         objects        683        343         -340   -49.78
nodes.count.max                                      nodes       1225        482         -743   -60.65
colliders.collision_shapes                          shapes        159         12         -147   -92.45
colliders.physics_bodies                            bodies         13          4           -9   -69.23
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  377622528  394166272    +16543744    +4.38
memory.texture_bytes.max                             bytes  330371072  310738944    -19632128    -5.94
memory.buffer_bytes.max                              bytes   28031960   30453828     +2421868    +8.64
pipeline_compilations.during_warmup.total        pipelines         37         74          +37     +100
pipeline_compilations.during_measurement.total   pipelines          0          0            0        -
startup.composition_build_ms                            ms     43.853    107.224      +63.371  +144.51
startup.first_frame_ms                                  ms     45.888     51.497       +5.609   +12.22
startup.worst_warmup_frame_ms                           ms      29.42      22.94        -6.48   -22.03
BENCH_COMPARE_OK metrics=31 condition_differences=2
```

`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm2.json --b=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json`
— exit 0 (entry 1's editor-binary baseline, a debug build of the Steam 4.8.stable, against the exported release
build of entry 2: scene and build both differ):

```
BENCH_COMPARE a=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm2.json b=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json
a: label=quality_high_warm2 renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=13981 hash=d95c160cd165
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
condition differs: engine: 4.8-stable (steam) -> 4.8-stable (official)
condition differs: build: debug -> release
condition differs: preset: representative -> stress_representative
condition differs: composition_hash: d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad -> 9ce9234277b45d79eb1ff3ff5b938c49cef72abd9157ff6d0a56c8992b1614ff
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms     1.4306       1.63      +0.1994   +13.94
frame_time_ms.median                                    ms      1.384      1.558       +0.174   +12.57
frame_time_ms.p95                                       ms       1.71      2.217       +0.507   +29.65
frame_time_ms.p99                                       ms      2.128      2.562       +0.434   +20.39
frame_time_ms.max                                       ms      3.372      4.547       +1.175   +34.85
frame_time_ms.mean_fps                                 FPS     698.99     613.49        -85.5   -12.23
frame_time_ms.one_percent_low_fps                      FPS      411.9     346.78       -65.12   -15.81
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.5081     0.4637      -0.0444    -8.74
render_cpu_ms.p95                                       ms      0.584      0.576       -0.008    -1.37
render_gpu_ms.mean                                      ms     0.8194     0.8864       +0.067    +8.18
render_gpu_ms.p95                                       ms      0.834      0.901       +0.067    +8.03
physics.time_ms.max                                     ms      0.284      0.048       -0.236    -83.1
render_counts.draw_calls.mean                        calls        308        264          -44   -14.29
render_counts.draw_calls.max                         calls        324        277          -47   -14.51
render_counts.primitives.mean                   primitives      58867      60582        +1715    +2.91
render_counts.primitives.max                    primitives      64856      68500        +3644    +5.62
render_counts.objects.mean                         objects        683        343         -340   -49.78
nodes.count.max                                      nodes       1225        482         -743   -60.65
colliders.collision_shapes                          shapes        159         12         -147   -92.45
colliders.physics_bodies                            bodies         13          4           -9   -69.23
memory.static_bytes.max                              bytes  137133380          0   -137133380     -100
memory.video_bytes.max                               bytes  377622528  394166272    +16543744    +4.38
memory.texture_bytes.max                             bytes  330371072  310738944    -19632128    -5.94
memory.buffer_bytes.max                              bytes   28031960   30453828     +2421868    +8.64
pipeline_compilations.during_warmup.total        pipelines         37         74          +37     +100
pipeline_compilations.during_measurement.total   pipelines          0          0            0        -
startup.composition_build_ms                            ms     48.188    107.224      +59.036  +122.51
startup.first_frame_ms                                  ms     47.288     51.497       +4.209     +8.9
startup.worst_warmup_frame_ms                           ms     31.807      22.94       -8.867   -27.88
BENCH_COMPARE_OK metrics=31 condition_differences=4
```

Reading (R11): in the first comparison only the scene differs (same release template, same machine, same
conditions), so each delta there is the effect of the changed scene, within the run-to-run spread of one run per
side; the medians of three runs per side are in the table "Entry 2 against entry 1" of `tables.md`. In the second
the build differs as well. `memory.static_bytes.max` reads 0 in every release build (KI-027), so its -100 % in the
second comparison is the build, not the scene; the physics time falls in both comparisons, so it comes from the
scene (12 collision shapes and 4 bodies instead of 159 and 13). No editor-binary number enters a table of entry 2.

### 7.5 The documents and the document check

Written: `docs/PERFORMANCE_REPORT.md` entry 2 (sections 1 to 15; every table copied row by row from `tables.md`;
the open issues and the unverified items are lists, so that every table row of the entry is a row of
`tables.md`), the dated note of KI-036 below the table of entry 1 section 14 (no other line of entry 1
changed), one added line in the preamble; `docs/PERFORMANCE_BUDGETS.md` section 8 (appended after section 7;
sections 1 to 7 unchanged).

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/check_runs.gd` — exit 0
(third run). The output equals that of section 7.2 line for line except the document check:

```
DOCUMENT_CHECK tables_rows=271 found_in_entry_2=271 document_rows=318 budgets_section_lines=167 rows_not_in_tables=0
...
RUN_INTEGRITY files=104 problems=0 not_counted=0 log_result_lines=104/104 log_commands=104/104 same_machine_record=104/104 min_gap_between_runs_s=2.942
CHECK_RUNS_OK
```

Every one of the 271 table rows of `tables.md` (header rows included) stands in entry 2 unchanged, and none of
the 318 table rows of entry 2 (271) and of section 8 of the budgets document (47) is missing from `tables.md`.

### 7.6 The documents written after section 7.5 (session 4, logged here in session 5)

- `docs/TECHNICAL_PLAN.md`: A-053 appended after A-052 (supersedes A-041: the reserved items that exist cost
  0.962 ms of p99, bound 1.011 ms; the share of one half is confirmed; the 3.203 ms left stay an unverified
  planning reserve; the targets of 09 unchanged); the row A-041 gains " **Superseded by A-053**" at its end (the
  one changed line); one added sentence below the paragraph that names A-041.
- `docs/BENCHMARKING.md`: the row `races` in the table of section 4 and the bullet "Addition of task
  `01-performance-baseline`"; the new sections 16.11 (the per-race record) and 16.12 (the Phase 01 budget file)
  at the end of the file. Added lines only.

## Session 5 (2026-12-25)

Repository HEAD `e98fd6108978`. `git status --short` at the start: `development/autonomy/HANDOVER.md`,
`RUN_LOG.jsonl` and `tasks.json` (supervisor files), `docs/BENCHMARKING.md`, `docs/PERFORMANCE_BUDGETS.md`,
`docs/PERFORMANCE_REPORT.md`, `docs/TECHNICAL_PLAN.md` and the five harness scripts modified; this folder, the
handover, the budget file and the two new suites (with their `.uid` files) untracked. That is the state that the
handover of session 4 describes.

### 8.1 The documents of session 5

- `docs/KNOWN_ISSUES.md`: a dated note at the end of the header notes (count after the task: 6 BLOCKED, 9
  UNVERIFIED, 32 OPEN, 15 resolved, 62 entries). KI-036 moved from section D to section E (resolved by the dated
  note of entry 1; the review record read in session 3); the introduction of section D names it with KI-037.
  One sentence each in KI-022 (the rendered runs of this task), KI-029 (the Phase 01 margin: density 4 inside
  by 0.083 ms, density 8 beyond by 0.002 ms), KI-043 (39.422 and 36.508 ms, both in the first second of race 1;
  restarts at most 6.483 ms), KI-058 (the texture row refined to 310,738,944 bytes, a first measured budget
  without capacity) and KI-059 (the default run of section 8.2); KI-023 gains what entry 2 section 11 measures
  and keeps network rates, the championship and the scene changes open. New in section C: KI-061 (the per-race
  memory record holds the recorder's own storage) and KI-062 (the moving-hazard check one tick ahead, and the
  Phase 00 text of `network.status`). Counted with Grep (`^\| KI-\d+ \|` per section): A 6, B 9, C 28, D 4, E 15.
- `docs/ARCHITECTURE.md` section 5: the task in the state line, one sentence below it, and the per-race record
  and the Phase 01 budget file in the row "Benchmark harness".
- `docs/TESTING_GUIDE.md`: a dated header note, a note under the table of section 1 (the default run of section
  8.2) and the new section 15 (the two suites of this task).
- `docs/DEVELOPMENT_STATUS.md`: the paragraph "Since the eleventh row below" and the row of this task in the
  Phase 01 task log.

The baseline capture `captures/baseline.png` (run `baseline_warm3`) was opened: a 1920x1080 frame of the stress
corridor at tick 360 with the four placeholder racers, the HUD shell and the label lines "PROTOTYPE | TEMPORARY
ASSETS ..." and "renderer forward_plus/d3d12 | exported build, release | engine 4.8-stable (official)".

### 8.2 Import and the full default test run

`tools/dev/import` — exit 0; the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem`
`[ DONE ]`, `loading_editor_layout` `[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests` — exit 0. The only `ERROR:` blocks are the three deliberate probes of
`tests/app/test_scripted_race_runs.gd` (two: "probe error of the error log test", "probe error after the log was
removed") and `tests/racers/test_racer_visual.gd` (one: the missing model scene `no_such_racer.tscn`); every
suite reports `failed=0`. The lines of the suites that read the edited documents, of the benchmark folder and
the end of the run, in the order printed:

```
...
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
...
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
...
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
...
TESTS_DURATION run_msec=57729 since_engine_start_msec=57922
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

The suites that read `docs/ARCHITECTURE.md` and `docs/TECHNICAL_PLAN.md` (architecture, data, project) pass
with the edited documents. 86 suites and 703 tests: 84 and 696 before the task (task `01-renderer-repeat`), plus
`test_bench_races.gd` (3) and `test_bench_budget_phase01.gd` (4). 57.7 s of the 60 s limit (KI-059).

### 8.3 `check_runs.gd` (fourth run)

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/check_runs.gd` — exit 0.
Its output equals that of section 7.5: the two `HEADLINE_DIAGNOSIS` lines of `baseline_cold1`, then

```
DECISION R6 cost_ms=0.962 bound_ms=1.011 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=64 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
BUDGET_V1 render_counts.draw_calls.mean=267
BUDGET_V1 render_counts.draw_calls.max=285
BUDGET_V1 render_counts.primitives.mean=116552
BUDGET_V1 render_counts.primitives.max=135392
BUDGET_V1 render_counts.objects.mean=346
BUDGET_V1 composition.distinct_materials=55
BUDGET_V1 composition.mesh_surfaces=268
BUDGET_V1 memory.texture_bytes.max=310738944
BUDGET_V1 memory.video_bytes.max=394166272
BUDGET_V1 composition.lights=1
BUDGET_V1 composition.shadow_casting_lights=1
BUDGET_V1 composition.particle_emitters=10
BUDGET_V1 composition.particle_count=376
BUDGET_V1 nodes.count.max=482
BUDGET_V1 colliders.collision_shapes=12
BUDGET_V1 colliders.physics_bodies=4
BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 provisional=true
DOCUMENT_CHECK tables_rows=271 found_in_entry_2=271 document_rows=318 budgets_section_lines=167 rows_not_in_tables=0
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:104,hitch50:104
RUN_WINDOW first_scene_ready_utc=2026-12-25T02:57:31 last_scene_ready_utc=2026-12-25T04:36:29
RUN_INTEGRITY files=104 problems=0 not_counted=0 log_result_lines=104/104 log_commands=104/104 same_machine_record=104/104 min_gap_between_runs_s=2.942
CHECK_RUNS_OK
```

### 8.4 What the task changed outside its evidence

`git diff HEAD -- project.godot export_presets.cfg` — exit 0, no output: both files are unchanged.

`git diff HEAD --numstat` (run after the test run of section 8.2, before the sentence of KI-059 and the edits of
`docs/TESTING_GUIDE.md` and `docs/DEVELOPMENT_STATUS.md`, which needed its numbers) — exit 0:

```
1	1	development/autonomy/HANDOVER.md
43	0	development/autonomy/RUN_LOG.jsonl
297	6	development/autonomy/tasks.json
4	3	docs/ARCHITECTURE.md
38	0	docs/BENCHMARKING.md
22	8	docs/KNOWN_ISSUES.md
167	0	docs/PERFORMANCE_BUDGETS.md
794	0	docs/PERFORMANCE_REPORT.md
4	1	docs/TECHNICAL_PLAN.md
6	0	scripts/benchmark/bench_corridor.gd
115	0	scripts/benchmark/bench_recorder.gd
6	0	scripts/benchmark/bench_stress_actors.gd
6	0	scripts/benchmark/bench_stress_corridor.gd
29	1	scripts/benchmark/benchmark.gd
```

The three files under `development/autonomy/` other than this folder and the handover are the supervisor's.
`docs/PERFORMANCE_BUDGETS.md` and `docs/PERFORMANCE_REPORT.md` have added lines only: sections 1 to 7 of the
budgets (the targets of section 1 and the budgets of section 5.2 among them) and entry 1 of the report are
unchanged; the KI-036 note and the preamble line are additions. The one removed line of
`docs/TECHNICAL_PLAN.md` is the row A-041, which gains its note (section 7.6); the eight of
`docs/KNOWN_ISSUES.md` at that moment are the rows KI-022, KI-023, KI-029, KI-036 (moved to section E), KI-043
and KI-058 and two lines of the introduction of section D. The final count of every file is in section 8.5.

### 8.5 Final verification (after every document of the task)

`tools/dev/import` — exit 0; the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem`
`[ DONE ]`, `loading_editor_layout` `[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests` — exit 0; the same three deliberate probe `ERROR:` blocks as in section 8.2 and no other;
every one of the 86 `TEST_SUITE` lines ends `failed=0 skipped=0`; no `SCRIPT ERROR:` or `Parse Error:` line. The
end of the run:

```
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
...
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=57132 since_engine_start_msec=57318
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

`git diff HEAD -- project.godot export_presets.cfg` — exit 0, no output.

`git diff HEAD --numstat` — exit 0:

```
1	1	development/autonomy/HANDOVER.md
43	0	development/autonomy/RUN_LOG.jsonl
297	6	development/autonomy/tasks.json
4	3	docs/ARCHITECTURE.md
38	0	docs/BENCHMARKING.md
19	0	docs/DEVELOPMENT_STATUS.md
23	9	docs/KNOWN_ISSUES.md
167	0	docs/PERFORMANCE_BUDGETS.md
794	0	docs/PERFORMANCE_REPORT.md
4	1	docs/TECHNICAL_PLAN.md
32	0	docs/TESTING_GUIDE.md
6	0	scripts/benchmark/bench_corridor.gd
115	0	scripts/benchmark/bench_recorder.gd
6	0	scripts/benchmark/bench_stress_actors.gd
6	0	scripts/benchmark/bench_stress_corridor.gd
29	1	scripts/benchmark/benchmark.gd
```

The ninth removed line of `docs/KNOWN_ISSUES.md` is the row KI-059 (its sentence of section 8.1). The removed
line of `scripts/benchmark/benchmark.gd` is the `advance_to` call of the measured phase, which now keeps the
scenario time in a variable for the race watch (section 1.1).

`git status --short --untracked-files=all` — exit 0: the 16 modified files above; untracked: this folder
(`COMMANDS.md`, `tables.md`, `check_runs.gd`, `copy_exported_results.gd`, `instrument_memory_replay.gd`,
`bench/` with `INDEX.md` and 100 result files, `bench_debug/` with `INDEX.md` and 4, `preflight/` with 2,
`captures/baseline.png`, `memory_replay/instrument_memory_replay.json`), the handover,
`resources/benchmark/budget_phase01_stress_corridor.json`, `tests/benchmark/test_bench_budget_phase01.gd` and
`tests/benchmark/test_bench_races.gd` with their `.uid` files. Nothing else; the builds stay in the git-ignored
`builds/`.
