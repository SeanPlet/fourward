# Performance report

Dated entries, one per measurement campaign, oldest first. Each entry is tied to a commit, names its hardware
and configuration, and lists what it could not verify. An entry is never rewritten to improve a number: a later
campaign adds a new entry and compares with the earlier one. The budgets that the entries are compared against
are in `docs/PERFORMANCE_BUDGETS.md`; the method is `docs/BENCHMARKING.md`.

Section numbers restart in every entry. `docs/PERFORMANCE_BUDGETS.md` cites the sections of entry 1.
Its section 8 (the Phase 01 derivation, 2026-12-25) cites the sections of entry 2, and its section 9 (the
quantities that Phase 02 adds, 2026-12-26) cites the sections of entry 3.

---

# Entry 1 (2026-12-23): Phase 00 baseline of the greybox corridor

## 1. Scope of this entry

- **Date and commit.** Measured and written on 2026-12-23 by task `00-performance-baseline`. `git rev-parse HEAD`
  gave `6642d28b538f9547ae8e7031bd4db47acf7cea5e` during all runs. **The working tree also held this task's
  uncommitted files.** While the runs were made these were, growing as the task went on: the evidence folder,
  the row A-041 of `docs/TECHNICAL_PLAN.md`, `export_presets.cfg` and, by the time of the last block of
  exported-build runs (section 11.5), `docs/PERFORMANCE_BUDGETS.md`,
  `resources/benchmark/budget_phase00_greybox_scene.json` and one added test in
  `tests/benchmark/test_bench_tools.gd`. Written after the last run: this report, the updates of
  `docs/BENCHMARKING.md`, `docs/KNOWN_ISSUES.md`, `docs/TECHNICAL_PLAN.md` and `docs/DEVELOPMENT_STATUS.md`, and
  the suite `tests/benchmark/test_bench_export.gd`. The supervisor's own ledger files under
  `development/autonomy/` were modified as well. No file of the benchmark harness, no scene and no line of
  `project.godot` differed from the commit.
- **What was measured.** The greybox stress corridor of the benchmark harness (`docs/BENCHMARKING.md` section 7):
  primitive meshes in flat colours, no textures, four capsules in place of the athletes, no gameplay, no UI, no
  audio, no networking. One machine, the reference PC (section 2). All sweeps ran on the **editor binary (build
  type `debug`)**; an **exported release build** ran five configurations and three diagnostics (section 11).
- **What this entry does not say.** It does not say that the game meets a target of 09. There is no game yet.
  Every conclusion below is limited to the greybox corridor on the reference PC with the build that its table
  names. The lower-spec target of 09 is unverified (section 14).
- **Runs.** 113 runs, each a process of its own: 78 with the editor binary (3 cold, 75 warm) and 35 with the
  exported build (2 cold, 33 warm). Every run ended with exit status 0 and `valid=true` at its first attempt. No
  run failed, none was invalid, none was repeated, none was dropped. Every result file is kept and indexed:
  `EV/bench/INDEX.md` (78 files), `EV/bench_exported/INDEX.md` (29 files) and
  `EV/bench_exported_setting_off/INDEX.md` (6 files).
- **How to read a cell.** `median (min–max)` over the warm runs of one configuration; the median is taken by
  nearest rank, so it is always a measured run. Cold runs stand in tables of their own. Numbers of the two
  builds never share a table (TD-020).

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_00.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry
of `development/autonomy/DECISIONS.md`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **EV** is
`development/autonomy/evidence/00-performance-baseline`; **the log** is `EV/COMMANDS.md`; **the tables** is
`EV/tables.md`, written by `EV/check_runs.gd` from the result files. Every table of sections 2 to 12 is copied
from it row by row, and the script checks that each row stands here unchanged. The **unreserved share** is
4.165 ms: one half of the 8.33 ms frame of 09 (A-041; `docs/PERFORMANCE_BUDGETS.md` section 4).

## 2. Hardware and configuration

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, editor binary (78 files) | 4.8-stable (steam); build type `debug`; `OS.is_debug_build()` true; editor build true | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
| Godot version and build type, exported build (35 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | the same four paths |
| Renderer and driver | forward_plus on d3d12, API 12_0 | `context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version` |
| Resolution | root viewport and window 1920x1080, windowed; 1280x720 in the three `res_720p` runs | `context.root_viewport_size`, `context.window_size`, `context.window_mode` |
| VSync and frame cap | VSync disabled; `Engine.max_fps` 0 (no cap) | `context.vsync_mode`, `context.max_fps` |
| Physics ticks per second | 60 | `context.physics_ticks_per_second` |
| Seed, warm-up, measured interval | 20261222; 5 s; 20 s | `context.seed`, `run.warmup_seconds`, `run.duration_seconds` |

- The record is the same in all 113 result files (`check_runs.gd` compares them).
- The renderer is the one selected by `docs/RENDERER_DECISION.md`: Forward+ on D3D12, the project configuration.
- **The GPU is far above midrange** (TD-015). A frame time measured here says little about typical hardware.
  The CPU is a six-core part of 2017.
- Uncapped runs with VSync off are for comparison only (09); they are not shipping settings.
- Quality profile: `high` unless a table names another. The three profiles are provisional
  (`docs/BENCHMARKING.md` section 6.1); each result records its fourteen settings under `context.quality`.

## 3. Method

The method is `docs/BENCHMARKING.md`: definitions in section 3, the procedure in section 5, the aggregation rule
in section 5.5, the tools in section 9, the limits of corridor and instrument in section 11, exported builds in
section 12. In short:

- **One process per run**, started one after the other, never in parallel. Editor binary:
  `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --preset=<preset> [--layers=<list>] [--density=<n>] [--render-scale=2.0] --quality=<profile> --seed=20261222 --warmup=5 --duration=20 --run-kind=<warm or cold> --label=<name> --out=res://development/autonomy/evidence/00-performance-baseline/bench/<name>.json`.
  The exported build is started through `tools/dev/run_build` (section 11). The log quotes each of the 113
  commands with its `BENCH_RESULT` line.
- **A 5 s warm-up outside every statistic, then 20 s measured.** Frame time is the difference of
  `Time.get_ticks_usec()` between consecutive process frames; percentiles by nearest rank; 1 % low FPS is
  1000 / (mean of the slowest 1 % of the frame times in ms); hitches are frames above 33 ms and above 50 ms.
  Render CPU ms and render GPU ms are the measured render times of the root viewport; they overlap in time and
  are never added, to each other or to the frame time.
- **Rules written before the measurements** (the log, section 2; none was changed after a later number was
  seen): the unreserved share and what "stays inside" means (median of the warm p99 frame times at most
  4.165 ms); the recommended profile is the highest of `high`, `medium`, `low` whose representative preset stays
  inside; the density sweep doubles from 0.5 and ends with the first point that exceeds, at render scale 1.0
  and again at 2.0; the budget density is the highest that stays inside at both; nothing is interpolated or
  extrapolated; no run is dropped.
- **Order of the editor-binary runs:** quality profiles (per profile one cold run, then three warm runs),
  layers, 1280x720, the proxy, the density sweep, and at the end three more warm runs of the baseline
  configuration to show a drift. All 113 scenes became ready between 03:48:27 and 05:17:53 UTC on 2026-12-23.
- **Checks on every result file** (`check_runs.gd`, last run in the log, section 17): rendering method and
  driver, viewport size, VSync, frame cap, seed, warm-up and duration, preset, layers, density, profile and
  render scale as its command says; `valid_render_measurement` true; the window had the focus in every run
  (`unfocused_runs=0`); no two runs overlapped in time; no run compiled a pipeline inside its measured interval;
  no run had a frame above 33 ms inside its measured interval (the worst measured frame of all runs is
  8.933 ms, in `density_32_scale1_warm1`); each command and each result line stands exactly once in the log.
- **Captures:** `EV/captures/quality_high.png`, `quality_medium.png` and `quality_low.png` (one per profile, the
  same scenario moment; opened and described in the log, section 13). They show the greybox composition; they
  are not evidence of art quality.

## 4. The baseline configuration

Representative preset, all seven layers, density 1, profile `high`, 1920x1080, render scale 1.0, editor binary.
It was run in three blocks (with the profiles, at the end of the layer runs, at the end of the session) and is
one configuration with nine warm runs.

### 4.1 The metric list of 09

| Metric | Path in the result | Median (min–max) of 9 warm runs |
|---|---|---|
| Frame time: mean, ms | `frame_time_ms.mean` | 1.4263 (1.3874–1.4358) |
| Frame time: median, ms | `frame_time_ms.median` | 1.383 (1.367–1.388) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 1.699 (1.637–1.724) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 2.006 (1.836–2.179) |
| Frame time: maximum, ms | `frame_time_ms.max` | 3.297 (2.960–3.820) |
| Mean FPS | `frame_time_ms.mean_fps` | 701.09 (696.47–720.77) |
| 1 % low FPS | `frame_time_ms.one_percent_low_fps` | 422.11 (411.90–476.20) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| Render CPU time: mean of a run, ms | `render_cpu_ms.mean` | 0.5043 (0.4732–0.5087) |
| Render CPU time: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.574 (0.546–0.589) |
| Render GPU time: mean of a run, ms | `render_gpu_ms.mean` | 0.8530 (0.8105–0.8564) |
| Render GPU time: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.877 (0.827–0.881) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.297 (0.275–0.462) |
| Process time monitor: highest snapshot, ms | `process_time_monitor_ms.max` | 3.125 (2.687–3.296) |
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 308 (307–308) |
| Primitives in a frame: mean of a run | `render_counts.primitives.mean` | 58872 (58866–58873) |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 683 (683–683) |
| Nodes in the scene tree | `nodes.count.max` | 1225 (1225–1225) |
| Collision shapes | `colliders.collision_shapes` | 159 (159–159) |
| Physics bodies | `colliders.physics_bodies` | 13 (13–13) |
| Active physics objects: highest snapshot | `colliders.active_objects_max` | 0 (0–0) |
| Static memory (RAM of the engine allocator): highest snapshot, MiB | `memory.static_bytes.max` | 130.8 (130.8–130.8) |
| Static memory: peak, MiB | `memory.static_peak_bytes` | 130.9 (130.9–144.6) |
| Video memory (VRAM as the engine reports it), MiB | `memory.video_bytes.max` | 360.1 (360.1–360.1) |
| Texture memory, MiB | `memory.texture_bytes.max` | 315.1 (315.1–315.1) |
| Buffer memory, MiB | `memory.buffer_bytes.max` | 26.7 (26.7–26.7) |
| Pipeline compilations inside the measured interval | `pipeline_compilations.during_measurement.total` | 0 (0–0) |
| Frames measured | `frame_time_ms.samples` | 14022 (13930–14416) |
| Network rates | `network.status` | not applicable in Phase 00 |

The greybox corridor has a median p99 frame time of 2.006 ms, which is 2.159 ms inside the unreserved share.
That is a statement about scenery made of primitives. The physics numbers are those of an almost idle physics
step (no active object), and "RAM" and "VRAM" are what the engine reports, not the memory of the process or of
the driver (`docs/BENCHMARKING.md` section 11).

### 4.2 The three blocks

| Block | Scene ready, UTC | Warm runs | Frame mean ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|---|---|---|
| `quality_high_warm1` to `_warm3` | 03:50:11 to 03:51:04 | 3 | 1.4306 (1.3962–1.4309) | 1.700 (1.660–1.710) | 2.110 (1.882–2.128) | 416.64 (411.90–472.47) | 0.5055 (0.4806–0.5081) | 0.8194 (0.8105–0.8240) |
| `layers_7_fx_warm1` to `_warm3` | 04:03:52 to 04:04:45 | 3 | 1.4285 (1.4263–1.4358) | 1.704 (1.699–1.724) | 2.082 (2.002–2.179) | 422.11 (419.59–443.22) | 0.5046 (0.5043–0.5087) | 0.8562 (0.8552–0.8564) |
| `baseline_repeat_warm1` to `_warm3` | 04:27:21 to 04:28:14 | 3 | 1.4023 (1.3874–1.4242) | 1.674 (1.637–1.690) | 1.979 (1.836–2.006) | 447.57 (421.15–476.20) | 0.4819 (0.4732–0.5026) | 0.8530 (0.8383–0.8549) |

The frame time did not rise over the 38 minutes of the editor-binary runs: the last block is the fastest. The
mean render GPU time is 0.03 to 0.04 ms higher in the two later blocks than in the first. The p99 of single
runs lies between 1.836 and 2.179 ms: differences of about 0.3 ms between p99 values at render scale 1.0 are
inside the spread of one configuration.

### 4.3 Against the earlier measurement of the same configurations

There is no earlier gate. Task `00-renderer-selection` measured three of these configurations with the same
command form, seed and durations about five hours earlier, between 22:59 and 23:17 UTC on 2026-12-22
(`docs/RENDERER_DECISION.md`, Forward+ on D3D12, three warm runs each). Its medians beside the ones of this
entry:

- Representative preset: p99 1.978 ms (1.953–1.998) there, 2.006 ms (1.836–2.179) here; mean 1.4230 ms there,
  1.4263 ms here.
- Heavy preset: p99 1.990 ms (1.914–2.315) there, 2.278 ms (1.999–2.281) here; mean 1.4894 ms there, 1.5493 ms
  here.
- Heavy preset at render scale 2.0: p99 3.833 ms (3.822–3.853) there, 3.936 ms (3.914–3.936) here; mean
  3.0833 ms there, 3.1979 ms here.

The same configuration measured in two sessions differs by up to 0.29 ms in the median p99 at render scale
1.0 (ranges overlap) and by 0.10 ms under the proxy (ranges do not overlap). Section 13 names what this means
for the margin of the budget density.

## 5. Quality profiles, warm runs

| Profile | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Hitches over 50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | 9 | 1.4263 (1.3874–1.4358) | 1.383 (1.367–1.388) | 1.699 (1.637–1.724) | 2.006 (1.836–2.179) | inside (2.159 ms to spare) | 3.297 (2.960–3.820) | 422.11 (411.90–476.20) | 0 (0–0) | 0 (0–0) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 360.1 (360.1–360.1) |
| `medium` | 3 | 1.2664 (1.2636–1.2710) | 1.248 (1.235–1.248) | 1.526 (1.525–1.547) | 1.809 (1.772–1.907) | inside (2.356 ms to spare) | 2.756 (2.674–3.720) | 504.06 (463.91–505.55) | 0 (0–0) | 0 (0–0) | 0.4442 (0.4420–0.4540) | 0.5278 (0.5266–0.5282) | 247 (247–247) | 45109 (45108–45109) | 228.4 (228.4–228.4) |
| `low` | 3 | 1.2338 (1.2216–1.2395) | 1.212 (1.205–1.214) | 1.485 (1.453–1.490) | 1.800 (1.763–1.827) | inside (2.365 ms to spare) | 2.874 (2.796–3.128) | 504.52 (481.14–505.46) | 0 (0–0) | 0 (0–0) | 0.4833 (0.4813–0.4910) | 0.3295 (0.3293–0.3328) | 232 (232–232) | 40576 (40576–40578) | 128.3 (128.3–128.3) |

- **Recommended profile: `high`.** By the rule fixed before the runs it is the highest profile whose
  representative preset stays inside the unreserved share. All three stay inside. "Recommended" is a result
  for the greybox corridor on this machine; whether `high` is "visually faithful" in the sense of 09 cannot be
  judged before production art exists.
- The profiles differ in GPU time (0.85, 0.53, 0.33 ms) and in video memory (360, 228, 128 MiB) far more than
  in frame time (1.43, 1.27, 1.23 ms mean): at render scale 1.0 the frame of this corridor is not limited by
  the GPU (section 10).
- `low` has **more** render CPU time than `medium` (0.4833 against 0.4442 ms) with fewer draw calls. The cause
  is not known.
- The primitives monitor reads 58,872, 45,109 and 40,576 for the same composition: it counts the primitives of
  every pass (shadow splits, depth pre-pass), not the triangles of the meshes in view. Its exact unit is
  unverified (section 14).
- Running `low` on the reference PC is not a lower-spec result (D-025).

## 6. Cold runs, separately

One cold run per profile, started with the engine flag `--clear-shader-cache` before the warm runs of that
profile. Cold runs are never aggregated with warm runs.

| Profile | Cold run | Scene ready ms: cold / warm median | Composition build ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p95 ms | Cold p99 ms | Cold max ms | Cold 1 % low FPS | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `quality_high_cold1.json` | 867 / 835 | 51.6 / 51.2 | 48.7 / 47.8 | 30.6 / 31.3 | 37 / 37 | 0 | 1.4259 | 1.696 | 2.057 | 3.471 | 418.05 | 0 |
| `medium` | `quality_medium_cold1.json` | 832 / 828 | 49.1 / 49.5 | 36.0 / 34.9 | 26.9 / 25.7 | 28 / 28 | 0 | 1.2623 | 1.535 | 1.841 | 2.994 | 492.96 | 0 |
| `low` | `quality_low_cold1.json` | 833 / 833 | 50.1 / 51.3 | 30.8 / 30.1 | 24.4 / 34.0 | 21 / 21 | 0 | 1.2380 | 1.466 | 1.717 | 2.476 | 524.24 | 0 |

- **On the editor binary a run with the flag does not differ from a warm run.** The scene is ready after 0.83
  to 0.87 s in both, the first frame takes 30 to 49 ms in both, and both compile the same number of pipelines
  before the measured interval (37, 28 and 21). No run, cold or warm, compiled a pipeline inside its measured
  interval, and none had a frame above 33 ms inside it.
- **This does not show that a first start is free.** The flag clears the shader cache of the engine; the GPU
  driver keeps a cache of its own that a worker cannot clear (`docs/BENCHMARKING.md` section 5.3). The one
  genuine first start that this task observed, the first start of the benchmark scene in the exported build,
  had a first frame of 2110.9 ms (section 11.4). A cold start in the sense of a player's first launch is
  therefore **not measured repeatably** by this protocol.
- The cold runs of the exported build are in section 11.4.

## 7. Layer by layer

Representative preset, `--layers` cumulative, profile `high`, three warm runs per row; the last row is the
baseline configuration.

| Layers | Nodes built | Mesh instances | MultiMesh instances | Particles | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `track` | 395 | 216 | 0 | 0 | 3 | 0.9134 (0.9043–0.9322) | 1.368 (1.340–1.400) | 668.69 (662.18–697.98) | 0.1993 (0.1969–0.2013) | 0.7087 (0.7007–0.7182) | 61 (61–61) | 2432 (2432–2432) | 152 (152–152) |
| + `facades` | 1092 | 888 | 160 | 0 | 3 | 1.1378 (1.1375–1.1457) | 1.559 (1.555–1.687) | 573.83 (539.86–589.80) | 0.3829 (0.3792–0.3836) | 0.8347 (0.8297–0.8387) | 243 (243–243) | 28807 (28801–28807) | 594 (594–594) |
| + `crowd` | 1165 | 936 | 360 | 0 | 3 | 1.1798 (1.1763–1.1803) | 1.638 (1.621–1.660) | 509.33 (474.68–545.00) | 0.4058 (0.4050–0.4129) | 0.8500 (0.8472–0.8505) | 266 (266–266) | 49701 (49701–49702) | 639 (639–639) |
| + `skyline` | 1190 | 936 | 456 | 0 | 3 | 1.2048 (1.1978–1.2076) | 1.709 (1.600–1.849) | 489.82 (437.24–561.50) | 0.4187 (0.4164–0.4188) | 0.8524 (0.8515–0.8541) | 276 (276–276) | 50416 (50416–50416) | 649 (649–649) |
| + `train` | 1202 | 943 | 456 | 0 | 3 | 1.2558 (1.2542–1.2641) | 1.764 (1.726–1.771) | 483.94 (480.60–516.78) | 0.4328 (0.4312–0.4337) | 0.8528 (0.8522–0.8537) | 283 (283–283) | 50518 (50518–50518) | 658 (658–658) |
| + `racers` | 1214 | 947 | 456 | 0 | 3 | 1.2824 (1.2784–1.2866) | 1.762 (1.750–1.847) | 502.74 (457.63–510.57) | 0.4458 (0.4447–0.4484) | 0.8578 (0.8563–0.8585) | 299 (299–299) | 58169 (58164–58169) | 674 (674–674) |
| + `fx` | 1223 | 947 | 456 | 352 | 9 | 1.4263 (1.3874–1.4358) | 2.006 (1.836–2.179) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 683 (683–683) |

What each layer adds (differences of the medians above):

| Layer added | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|
| `facades` | +0.2244 | +0.191 | +0.1836 | +0.1260 | +182 | +26375 | +442 |
| `crowd` | +0.0420 | +0.079 | +0.0229 | +0.0153 | +23 | +20894 | +45 |
| `skyline` | +0.0250 | +0.071 | +0.0129 | +0.0024 | +10 | +715 | +10 |
| `train` | +0.0510 | +0.055 | +0.0141 | +0.0004 | +7 | +102 | +9 |
| `racers` | +0.0266 | -0.002 | +0.0130 | +0.0050 | +16 | +7651 | +16 |
| `fx` | +0.1439 | +0.244 | +0.0585 | -0.0048 | +9 | +703 | +9 |

- **The track layer alone already has a frame of 0.91 ms and 0.71 ms of GPU time**, with 61 draw calls and
  2,432 primitives. With so little geometry most of this is presumably the fixed cost of the `high` profile at
  1920x1080 (its full-screen passes) and of the engine loop; no run isolates it. The other six layers together
  add 0.51 ms of frame time and 0.14 ms of GPU time.
- **`facades` is the most expensive layer** (+0.22 ms, +182 draw calls, +442 objects): it adds 672 mesh
  instances. `crowd` adds almost as many primitives (+20,894) with 23 draw calls and +0.04 ms, because its
  figures are instanced (MultiMesh). Frame time follows the number of objects and draw calls more than the
  number of primitives.
- **`fx` costs 0.14 ms of frame time and 0.24 ms of p99 for nine emitters with 352 particles**, the second
  largest step, although it adds only 0.06 ms of render CPU time and no render GPU time. Most of its cost lies
  outside both render-time counters and is not attributed by this instrument (section 13).
- The p99 column is noisier than the mean: `racers` shows -0.002 ms. Differences below about 0.1 ms in p99
  between rows of three runs are not results.

## 8. 1280x720 and 1920x1080, and the four-times-pixel proxy

**Render scale 2.0 renders the 3D buffers of the 1920x1080 viewport at 3840x2160, four times the pixels. It is
a GPU-load proxy. It is not lower-spec hardware, not a 4K display and not a prediction for any other machine.**

| Root viewport and render scale | 3D pixels | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB | Texture memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | 3 | 1.3947 (1.3786–1.3977) | 1.364 (1.355–1.369) | 1.658 (1.630–1.662) | 1.945 (1.866–1.949) | 443.39 (435.84–469.97) | 0.4946 (0.4893–0.4947) | 0.4525 (0.4516–0.4531) | 220.3 (220.3–220.3) | 187.5 (187.5–187.5) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | 9 | 1.4263 (1.3874–1.4358) | 1.383 (1.367–1.388) | 1.699 (1.637–1.724) | 2.006 (1.836–2.179) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 360.1 (360.1–360.1) | 315.1 (315.1–315.1) |
| 1920x1080, render scale 2.0 (GPU-load proxy) | 3840x2160 = 8,294,400 | 3 | 3.1251 (3.0980–3.1258) | 3.072 (3.044–3.072) | 3.607 (3.587–3.612) | 3.839 (3.791–3.839) | 253.75 (252.91–257.05) | 0.5221 (0.5204–0.5356) | 2.6787 (2.6504–2.6795) | 1112.1 (1112.1–1112.1) | 999.7 (999.7–999.7) |

The proxy on both presets:

| Preset | Render scale | Warm runs | Frame mean ms | p95 ms | p99 ms | Against 4.165 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `representative` | 1.0 | 9 | 1.4263 (1.3874–1.4358) | 1.699 (1.637–1.724) | 2.006 (1.836–2.179) | inside (2.159 ms to spare) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 360.1 (360.1–360.1) |
| `representative` | 2.0 (GPU-load proxy) | 3 | 3.1251 (3.0980–3.1258) | 3.607 (3.587–3.612) | 3.839 (3.791–3.839) | inside (0.326 ms to spare) | 253.75 (252.91–257.05) | 0.5221 (0.5204–0.5356) | 2.6787 (2.6504–2.6795) | 308 (308–308) | 58868 (58867–58873) | 1112.1 (1112.1–1112.1) |
| `heavy` | 1.0 | 3 | 1.5493 (1.5256–1.5556) | 1.836 (1.791–1.848) | 2.278 (1.999–2.281) | inside (1.887 ms to spare) | 398.13 (397.12–444.00) | 0.5791 (0.5434–0.5813) | 0.8806 (0.8801–0.8851) | 361 (361–361) | 109287 (109286–109287) | 360.1 (360.1–360.1) |
| `heavy` | 2.0 (GPU-load proxy) | 3 | 3.1979 (3.1963–3.2101) | 3.694 (3.690–3.712) | 3.936 (3.914–3.936) | inside (0.229 ms to spare) | 248.41 (247.38–248.43) | 0.6142 (0.6028–0.6161) | 2.7501 (2.7490–2.7561) | 361 (361–361) | 109287 (109287–109287) | 1112.1 (1112.1–1112.1) |

- From 1280x720 to 1920x1080 the pixels grow 2.25 times and the render GPU time by 0.40 ms, but the frame time
  by 0.03 ms.
- Under the proxy the render GPU time triples (0.85 to 2.68 ms), the frame time more than doubles (1.43 to
  3.13 ms), and the video memory that the engine reports grows from 360 to 1112 MiB.
- Both presets stay inside the unreserved share under the proxy, the representative preset with 0.326 ms to
  spare and the heavy preset with 0.229 ms. The heavy preset has the composition of the representative preset
  at `--density=2` (the same composition hash).

## 9. Density sweep

Representative preset, profile `high`. `--density` multiplies the six scenery counts of the preset (facade
fronts, overhead structures, banners, tree crowns, spectators, skyline towers) and nothing else. Three warm
runs per point. The point at density 1 is the baseline configuration (render scale 1.0) and the proxy
configuration (render scale 2.0).

**Safety stops, stated before the sweep** (the log, section 2): density 64, the largest value that the harness
accepts ("capacity not reached" if that point still stays inside); a run that has not ended after 10 minutes;
a run that reports more than 8 GiB of static memory or of video memory; two failures at one point. **None was
reached.** The largest values in any run were 262,371,944 bytes of static memory and 1,167,118,336 bytes of
video memory.

Render scale 1.0:

| Density | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | 3 | 1.856 (1.770–1.901) | inside (2.309 ms to spare) | 1.2843 (1.2778–1.2851) | 460.15 (442.81–496.35) | 0.4094 (0.4075–0.4133) | 0.8471 (0.8465–0.8495) | 271 (271–271) | 35002 (35001–35003) | 480 (480–480) | 889 (889–889) | 360.1 (360.1–360.1) |
| 1 | 9 | 2.006 (1.836–2.179) | inside (2.159 ms to spare) | 1.4263 (1.3874–1.4358) | 422.11 (411.90–476.20) | 0.5043 (0.4732–0.5087) | 0.8530 (0.8105–0.8564) | 308 (307–308) | 58872 (58866–58873) | 683 (683–683) | 1225 (1225–1225) | 360.1 (360.1–360.1) |
| 2 | 3 | 2.330 (1.984–2.390) | inside (1.835 ms to spare) | 1.5531 (1.5132–1.5536) | 384.08 (376.31–433.88) | 0.5759 (0.5424–0.5838) | 0.8822 (0.8819–0.8846) | 361 (361–361) | 109287 (109286–109287) | 1084 (1084–1084) | 1897 (1897–1897) | 360.1 (360.1–360.1) |
| 4 | 3 | 2.318 (2.255–2.647) | inside (1.847 ms to spare) | 1.6994 (1.6876–1.7348) | 378.25 (345.23–381.50) | 0.6720 (0.6651–0.7161) | 0.9411 (0.9391–0.9447) | 397 (397–397) | 209810 (209809–209811) | 1887 (1887–1887) | 3241 (3241–3241) | 360.1 (360.1–360.1) |
| 8 | 3 | 2.551 (2.507–2.848) | inside (1.614 ms to spare) | 1.9877 (1.9627–2.0248) | 348.47 (319.41–366.54) | 0.9078 (0.9031–0.9701) | 1.0094 (1.0091–1.0149) | 434 (434–434) | 414803 (414803–414850) | 3503 (3503–3503) | 5945 (5945–5945) | 361.1 (361.1–361.1) |
| 16 | 3 | 3.386 (3.199–3.615) | inside (0.779 ms to spare) | 2.6238 (2.6033–2.6654) | 253.71 (252.84–285.89) | 1.4249 (1.4194–1.5036) | 1.2239 (1.2214–1.2271) | 466 (466–466) | 822309 (822307–822734) | 6715 (6715–6715) | 11337 (11337–11337) | 363.8 (363.8–363.8) |
| 32 | 3 | 5.028 (4.978–5.109) | **exceeds** (by 0.863 ms) | 3.9620 (3.9419–3.9624) | 173.69 (167.14–177.35) | 2.6090 (2.5992–2.6182) | 1.5918 (1.5880–1.5918) | 505 (505–505) | 1635198 (1635195–1635572) | 13153 (13153–13153) | 22121 (22121–22121) | 369.0 (369.0–369.0) |

Render scale 2.0, the GPU-load proxy:

| Density | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | 3 | 3.813 (3.785–3.831) | inside (0.352 ms to spare) | 3.0952 (3.0916–3.1016) | 255.17 (255.15–256.86) | 0.4172 (0.4156–0.4174) | 2.6428 (2.6386–2.6472) | 271 (271–271) | 35003 (35002–35003) | 480 (480–480) | 889 (889–889) | 1112.1 (1112.1–1112.1) |
| 1 | 3 | 3.839 (3.791–3.839) | inside (0.326 ms to spare) | 3.1251 (3.0980–3.1258) | 253.75 (252.91–257.05) | 0.5221 (0.5204–0.5356) | 2.6787 (2.6504–2.6795) | 308 (308–308) | 58868 (58867–58873) | 683 (683–683) | 1225 (1225–1225) | 1112.1 (1112.1–1112.1) |
| 2 | 3 | 3.924 (3.915–3.955) | inside (0.241 ms to spare) | 3.1975 (3.1916–3.2153) | 247.87 (245.61–248.43) | 0.6049 (0.6027–0.6183) | 2.7493 (2.7490–2.7598) | 361 (361–361) | 109287 (109286–109288) | 1084 (1084–1084) | 1897 (1897–1897) | 1112.1 (1112.1–1112.1) |
| 4 | 3 | 4.043 (4.038–4.064) | inside (0.122 ms to spare) | 3.3451 (3.3335–3.3495) | 239.72 (238.75–241.21) | 0.7397 (0.7390–0.7535) | 2.8783 (2.8762–2.8844) | 397 (397–397) | 209809 (209809–209810) | 1887 (1887–1887) | 3241 (3241–3241) | 1112.1 (1112.1–1112.1) |
| 8 | 3 | 4.253 (4.169–4.258) | **exceeds** (by 0.088 ms) | 3.5160 (3.4789–3.5399) | 229.47 (229.22–232.89) | 0.9921 (0.9606–1.0023) | 3.0488 (3.0296–3.0606) | 434 (433–434) | 414803 (414800–414851) | 3503 (3502–3503) | 5945 (5945–5945) | 1113.1 (1113.1–1113.1) |

The budget density:

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 1.856 (1.770–1.901) | 3.813 (3.785–3.831) | **yes** |
| 1 | 2.006 (1.836–2.179) | 3.839 (3.791–3.839) | **yes** |
| 2 | 2.330 (1.984–2.390) | 3.924 (3.915–3.955) | **yes** |
| 4 | 2.318 (2.255–2.647) | 4.043 (4.038–4.064) | **yes** |
| 8 | 2.551 (2.507–2.848) | 4.253 (4.169–4.258) | no |
| 16 | 3.386 (3.199–3.615) | not run | not established: not run at render scale 2.0 |
| 32 | 5.028 (4.978–5.109) | not run | no |

- **The limit was reached at both render scales**: at density 32 at render scale 1.0 and at density 8 at render
  scale 2.0. The result is therefore not "capacity not reached".
- **The budget density is 4**, the highest density that stays inside at both. It is set by the proxy: at
  render scale 1.0 the same density has 1.847 ms to spare, and the limit lies between densities 16 and 32.
- **The margin under the proxy is small.** Density 4 stays inside by 0.122 ms and density 8 exceeds by
  0.088 ms. All three runs at density 4 are inside (highest 4.064 ms) and all three at density 8 are above
  (lowest 4.169 ms), so within this session the verdict is the same for every run. Section 13 says why it is
  still a narrow result.
- At render scale 1.0 the p99 is not monotonic (2.330 ms at density 2, 2.318 ms at density 4) while the mean
  is (1.5531, 1.6994): the p99 of three runs carries a spread of 0.3 to 0.4 ms there.
- Draw calls grow slowly with density (308 at density 1, 505 at density 32) because the scenery is instanced;
  primitives grow from 58,872 to 1,635,198 and the objects in a frame from 683 to 13,153.
- Density 16 was not run at render scale 2.0: by the rule the sweep of a render scale ends with its first
  point that exceeds.

## 10. CPU or GPU: what limits the frame in each regime

The harness reads two render times of the root viewport and the frame time. It cannot split CPU time between
threads, and no profiler was available (section 14). The argument below rests on how the frame time responds
when pixels, settings or scenery change.

| Step | Frame mean ms: from, to (difference) | Render CPU ms: from, to (difference) | Render GPU ms: from, to (difference) |
|---|---|---|---|
| 1280x720 to 1920x1080 (2.25 times the pixels), density 1 | 1.3947, 1.4263 (+0.0316) | 0.4946, 0.5043 (+0.0097) | 0.4525, 0.8530 (+0.4005) |
| Render scale 1.0 to 2.0 (4 times the pixels), density 1 | 1.4263, 3.1251 (+1.6988) | 0.5043, 0.5221 (+0.0178) | 0.8530, 2.6787 (+1.8257) |
| Render scale 1.0 to 2.0, density 4 | 1.6994, 3.3451 (+1.6457) | 0.6720, 0.7397 (+0.0677) | 0.9411, 2.8783 (+1.9372) |
| Render scale 1.0 to 2.0, density 8 | 1.9877, 3.5160 (+1.5283) | 0.9078, 0.9921 (+0.0843) | 1.0094, 3.0488 (+2.0394) |
| Profile `high` to `medium`, 1920x1080 | 1.4263, 1.2664 (-0.1599) | 0.5043, 0.4442 (-0.0601) | 0.8530, 0.5278 (-0.3252) |
| Profile `high` to `low`, 1920x1080 | 1.4263, 1.2338 (-0.1925) | 0.5043, 0.4833 (-0.0210) | 0.8530, 0.3295 (-0.5235) |
| Layers: `track` alone to all seven | 0.9134, 1.4263 (+0.5129) | 0.1993, 0.5043 (+0.3050) | 0.7087, 0.8530 (+0.1443) |
| Density 1 to 4, render scale 1.0 | 1.4263, 1.6994 (+0.2731) | 0.5043, 0.6720 (+0.1677) | 0.8530, 0.9411 (+0.0881) |
| Density 4 to 32, render scale 1.0 | 1.6994, 3.9620 (+2.2626) | 0.6720, 2.6090 (+1.9370) | 0.9411, 1.5918 (+0.6507) |
| Density 1 to 8, render scale 2.0 | 3.1251, 3.5160 (+0.3909) | 0.5221, 0.9921 (+0.4700) | 2.6787, 3.0488 (+0.3701) |

**Regime 1: the representative composition at 1920x1080 and render scale 1.0 is limited by the CPU side, not
by the GPU.**

- 2.25 times the pixels (1280x720 to 1920x1080) add 0.40 ms of render GPU time and 0.03 ms of frame time. A
  frame that was waiting for the GPU would have grown with the GPU time.
- The `low` profile takes 0.52 ms off the render GPU time and 0.19 ms off the frame.
- Adding the six scenery layers to the track adds 0.51 ms of frame time with 0.31 ms of render CPU time and
  0.14 ms of render GPU time: the frame follows the CPU-side cost of more objects and draw calls.
- Of the 1.43 ms frame, 0.50 ms is render CPU time. The rest of the CPU side (the engine loop outside the
  viewport render, presentation, the measuring itself) is not split further by this instrument.

**Regime 2: under the four-times-pixel proxy the frame is limited by the GPU.**

- Four times the pixels add 1.83 ms of render GPU time and 1.70 ms of frame time at density 1, with 0.02 ms
  more render CPU time. The same holds at densities 4 and 8.
- At every density of the sweep at render scale 2.0 the mean frame time lies 0.45 to 0.47 ms above the mean
  render GPU time (0.4524, 0.4464, 0.4482, 0.4668 and 0.4672 ms at densities 0.5 to 8): the frame follows the
  GPU time with a constant offset. At render scale 1.0 the same difference grows from 0.44 ms at density 0.5
  to 2.37 ms at density 32, so there the frame does not follow the GPU time.
- From density 1 to 8 under the proxy the frame grows by 0.39 ms and the render GPU time by 0.37 ms.

**Regime 3: at high density and render scale 1.0 the frame is limited by the CPU.**

- From density 4 to 32 the frame grows by 2.26 ms, the render CPU time by 1.94 ms and the render GPU time by
  0.65 ms. At density 32 the render CPU time is 2.61 ms of a 3.96 ms frame, with 13,153 objects in the frame
  and only 505 draw calls: the cost is per object on the CPU (culling and instance handling), not per draw
  call and not per pixel.

**What sets the budget.** The budget density (4) is the point where the GPU-bound regime of the proxy reaches
the unreserved share. On this machine at render scale 1.0 a density four times as high (16) still stays inside
and one eight times as high (32) exceeds, in the CPU-bound regime. A weaker GPU moves the first limit; a
weaker CPU moves the second. Neither was measured on other hardware.

## 11. The exported release build

09 asks to "benchmark actual exported builds, not solely the editor". TD-020 takes gate numbers from an
exported release build once an export works. Status: **an export works and a worker can run the build; the
exported build was measured at five configurations; every sweep above exists on the editor binary only.**

### 11.1 The export

- `export_presets.cfg` has one preset, named `Windows Desktop`, without credentials and without an absolute
  path. An empty `builds/.gdignore` keeps the editor from importing the output folder; `builds/` is git-ignored.
  A suite of three tests (`tests/benchmark/test_bench_export.gd`) keeps the preset name and fails on an
  absolute path, a user folder, an e-mail address or a filled credential key in the file; a control with such
  values made it fail (the log, section 17.4).
- `tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe` ended with exit
  status 0 ("savepack", 102 steps, no error and no warning). The complete output is `EV/export_attempt.log`.
  It produced `builds/fourward_bench.exe` (104,544,768 bytes) and `builds/fourward_bench.pck` (260,988 bytes),
  with the official 4.8.stable release template (D-022). KI-001 (export templates) is thereby a verified fact.
- The export did not change `project.godot` (`git diff HEAD -- project.godot` is empty).
- The list of stored files holds nothing from `development/`, `Fourward_Development_Pack_V5_3/`,
  `scripts/benchmark/tools/` or `builds/`, the four folders with a `.gdignore` (A-029 verified). It does hold
  `tests/**` and `new_script.gd`: a shipping preset needs exclusion filters (section 13).
- The wrapper `tools/dev/export` was **not** run: the call `tools/dev/export release "Windows Desktop" bench_p00`
  was denied by the permission rules of the session (the log, section 14.2). The only export of this task is the
  engine command above, which the task definition prescribes.

### 11.2 Starting the build

- The exported program was started through the wrapper `tools/dev/run_build` only (D-022), never by another
  route. The task definition was written when no such wrapper existed and expected this benchmark to stay
  blocked; D-022 added the wrapper, so the benchmark could be run.
- **A release template refuses a scene path on its command line**: "ERROR: Scene path was specified on the
  command line, but this Godot binary was compiled without support for path overrides. Aborting." (exit status
  1). The command form that `docs/BENCHMARKING.md` section 12 had announced does not work.
- The main scene of the build runs: `tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --smoke-frames=120`
  printed `BOOT_OK frames=120 drawn=119 ... driver=d3d12 method=forward_plus root=1920x1080`.
- **The benchmark scene is reached through `override.cfg` beside the executable**, with the one setting
  `application/run/main_scene="res://scenes/benchmark/benchmark.tscn"`. The file is in the git-ignored
  `builds/` folder; `project.godot` and the pack are unchanged. Command form:
  `tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- <benchmark arguments> --out=results/<name>.json`.
- **A relative `--out` is resolved against the folder of the executable**, not against the folder from which
  the wrapper was started. The first seven runs, started with `--out=builds/results/<name>.json`, wrote into
  `builds/builds/results/`. Nothing was written outside the repository.
- `EV/copy_exported_results.gd` copied all result files and captures byte for byte into the evidence folder
  (38 files, each reported `identical=true`).
- Each result records the build that wrote it: engine `4.8-stable (official)`, build type `release`,
  `OS.is_debug_build()` false (A-034 verified), editor build false.

### 11.3 Warm runs

| Density | Render scale | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB | Static memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1.0 | 9 | 1.3914 (1.3708–1.4086) | 1.366 (1.345–1.383) | 1.647 (1.629–1.667) | 1.888 (1.833–1.915) | inside (2.277 ms to spare) | 3.402 (3.013–3.638) | 468.43 (432.97–502.00) | 0.4624 (0.4559–0.4645) | 0.8265 (0.8092–0.8498) | 308 (307–308) | 58873 (58867–58874) | 360.1 (360.1–360.1) | 0.0 (0.0–0.0) |
| 1 | 2.0 (GPU-load proxy) | 9 | 3.1281 (3.0767–3.1455) | 3.063 (3.008–3.078) | 3.639 (3.579–3.662) | 3.903 (3.843–3.946) | inside (0.262 ms to spare) | 4.445 (4.380–4.628) | 247.94 (245.36–249.64) | 0.5116 (0.5071–0.5157) | 2.6812 (2.6331–2.6952) | 307 (307–308) | 58872 (58851–58874) | 1112.1 (1112.1–1112.1) | 0.0 (0.0–0.0) |
| 4 | 1.0 | 3 | 1.6852 (1.6789–1.6874) | 1.666 (1.657–1.667) | 1.964 (1.962–1.971) | 2.199 (2.175–2.220) | inside (1.966 ms to spare) | 4.108 (3.915–4.108) | 398.89 (390.41–402.15) | 0.6515 (0.6513–0.6515) | 0.9066 (0.8990–0.9128) | 397 (397–397) | 209809 (209808–209810) | 360.1 (360.1–360.1) | 0.0 (0.0–0.0) |
| 4 | 2.0 (GPU-load proxy) | 3 | 3.3003 (3.2789–3.3213) | 3.239 (3.216–3.259) | 3.789 (3.781–3.826) | 4.073 (4.047–4.078) | inside (0.092 ms to spare) | 4.464 (4.463–4.634) | 237.87 (236.38–240.93) | 0.7300 (0.7250–0.7380) | 2.8446 (2.8268–2.8614) | 397 (397–397) | 209810 (209807–209811) | 1112.1 (1112.1–1112.1) | 0.0 (0.0–0.0) |
| 8 | 2.0 (GPU-load proxy) | 3 | 3.5094 (3.4977–3.5410) | 3.447 (3.432–3.471) | 4.018 (4.008–4.068) | 4.300 (4.254–4.300) | **exceeds** (by 0.135 ms) | 4.925 (4.812–5.012) | 225.87 (222.10–225.91) | 0.9820 (0.9636–0.9946) | 3.0475 (3.0403–3.0571) | 434 (434–434) | 414803 (414800–414849) | 1113.1 (1113.1–1113.1) | 0.0 (0.0–0.0) |

All rows: representative preset, profile `high`, 1920x1080 root viewport. The two rows at density 1 hold nine
warm runs in three blocks (section 11.5).

- **The budget density is confirmed on the exported build.** By a rule written before these runs (the log,
  section 8.1: the check can confirm or lower the budget density, never raise it), density 4 stays inside at
  both render scales (2.199 and 4.073 ms) and density 8 exceeds under the proxy (4.300 ms). The margin under
  the proxy is 0.092 ms.
- The numbers of the release build lie close to those of the editor binary for the same five configurations
  (for example a mean frame of 1.3914 ms against 1.4263 ms at density 1, and a p99 of 4.073 ms against
  4.043 ms at density 4 under the proxy). The differences are of the size of the differences between sessions
  (section 4.3); no speed difference between the builds is concluded.
- **The release build reports 0 for the static memory** (`memory.static_bytes.max` and
  `memory.static_peak_bytes` in all 35 files). The RAM of the engine allocator cannot be measured on an
  exported release build with this instrument (section 13).
- Not run on the exported build: the layers, the profiles `medium` and `low`, 1280x720, the heavy preset, and
  the densities 0.5, 2, 16 and 32. Where both builds ran, the video memory is equal, and the mean draw calls
  and primitives agree to within a few counts (the snapshot effect that `docs/BENCHMARKING.md` section 11
  describes).

### 11.4 Cold runs

| Profile | Cold run | Scene ready ms: cold / warm median | Composition build ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p95 ms | Cold p99 ms | Cold max ms | Cold 1 % low FPS | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `exported_high_cold1.json` | 741 / 732 | 48.0 / 43.4 | 2110.9 / 48.5 | 44.4 / 28.2 | 37 / 37 | 0 | 1.4605 | 1.841 | 2.337 | 3.519 | 395.98 | 0 |
| `high` | `exported_high_repeat_cold1.json` | 717 / 732 | 42.9 / 43.4 | 49.4 / 48.5 | 22.3 / 28.2 | 37 / 37 | 0 | 1.3942 | 1.649 | 1.885 | 3.345 | 462.20 | 0 |

- `exported_high_cold1` was the first start ever of the benchmark scene in an exported build, and it had the
  flag `--clear-shader-cache`. Its first frame took **2110.9 ms** against a warm median of 48.5 ms. All of it
  lay before the measured interval: the run has no hitch and no compilation inside the interval.
- `exported_high_repeat_cold1` was started with the same flag after all other runs. Its first frame took
  49.4 ms. **The flag does not bring the 2.1 s back.** They were a cost of the first start (or of something
  else that happened once); a run with the flag is not a first start. This matches section 6.
- A first start cannot be repeated by a worker, so its cost is one observation, not a measurement with a
  spread.

### 11.5 The blocks at density 1, and one project setting switched off (diagnostic)

`project.godot` holds the original setting `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true`
(KI-019), whose cost was unknown. The harness has no switch for it and `project.godot` must not change; an
exported build reads `override.cfg`, so the setting was switched off for one block of runs. The diagnostic is
outside the protocol of section 3: it changes no budget and no table above. Its rules were written before its
runs (the log, sections 14.1, 14.2 and 14.4). The six runs with the setting off are kept in a folder of their
own (`EV/bench_exported_setting_off/`), because a result file does not record a project setting.

| Render scale | `multi_bounce_occlusion` | Runs | Scene ready, UTC | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|---|---|---|---|
| 1.0 | on (first block) | `exported_high_warm1` to `_warm3` | 04:34:44 to 04:35:36 | 3 | 1.3914 (1.3708–1.4086) | 1.874 (1.840–1.888) | 483.30 (474.48–488.84) | 0.4612 (0.4559–0.4645) | 0.8280 (0.8205–0.8321) |
| 1.0 | on | `exported_setting_on_scale1_warm1` to `_warm3` | 05:09:14 to 05:10:11 | 3 | 1.3998 (1.3898–1.4012) | 1.889 (1.874–1.915) | 449.53 (432.97–464.32) | 0.4632 (0.4605–0.4642) | 0.8186 (0.8092–0.8239) |
| 1.0 | **off** | `exported_setting_off_scale1_warm1` to `_warm3` | 05:12:05 to 05:12:59 | 3 | 1.3907 (1.3891–1.4491) | 1.976 (1.916–2.477) | 432.25 (353.25–452.53) | 0.4653 (0.4616–0.4974) | 0.8374 (0.8255–0.8412) |
| 1.0 | on again | `exported_setting_on_again_scale1_warm1` to `_warm3` | 05:15:15 to 05:16:08 | 3 | 1.3887 (1.3803–1.3956) | 1.895 (1.833–1.915) | 468.43 (445.21–502.00) | 0.4624 (0.4604–0.4634) | 0.8415 (0.8265–0.8498) |
| 2.0 (GPU-load proxy) | on (first block) | `exported_proxy_scale2_warm1` to `_warm3` | 04:36:03 to 04:36:55 | 3 | 3.1304 (3.1281–3.1455) | 3.903 (3.903–3.916) | 247.94 (245.90–248.16) | 0.5122 (0.5117–0.5125) | 2.6812 (2.6778–2.6952) |
| 2.0 (GPU-load proxy) | on | `exported_setting_on_scale2_warm1` to `_warm3` | 05:10:38 to 05:11:31 | 3 | 3.0962 (3.0767–3.1135) | 3.850 (3.843–3.871) | 249.47 (248.97–249.64) | 0.5096 (0.5071–0.5110) | 2.6518 (2.6331–2.6660) |
| 2.0 (GPU-load proxy) | **off** | `exported_setting_off_scale2_warm1` to `_warm3` | 05:13:26 to 05:14:19 | 3 | 3.1299 (3.1221–3.1326) | 3.897 (3.887–3.911) | 246.48 (246.05–249.03) | 0.5108 (0.5092–0.5126) | 2.6805 (2.6750–2.6831) |
| 2.0 (GPU-load proxy) | on again | `exported_setting_on_again_scale2_warm1` to `_warm3` | 05:16:34 to 05:17:27 | 3 | 3.1355 (3.1271–3.1388) | 3.915 (3.900–3.946) | 246.10 (245.36–247.64) | 0.5116 (0.5087–0.5157) | 2.6866 (2.6855–2.6901) |

- **No cost is attributed to the setting.** At both render scales the block with the setting off lies between
  the block before it and the block after it, both with the setting on. The mean render GPU time rose over
  the eighteen consecutive runs, whatever the setting, by about 0.04 ms at render scale 1.0 and 0.06 ms at
  render scale 2.0. A comparison of two consecutive blocks alone would have named that drift a cost of the
  setting, which is why a third block was run before any reading.
- **The drift is the resolution of this diagnostic and of every small comparison in this entry**: blocks of
  one configuration, run minutes apart, differ by 0.02 to 0.06 ms in mean render GPU time.
- **The override did act.** Three captures of the same scenario moment were compared pixel by pixel
  (`EV/capture_diff.gd`; the log, section 16): the two captures with the setting on differ in 0.807 % of their
  pixels, nearly all of them on the particle squares; the capture with the setting off differs from either in
  15.0 %. Of the
  2,056,859 pixels that are equal in both on-captures, 296,555 differ with the setting off (the same count
  with the roles exchanged gives 2,215 and 800). They lie on the scenery: along the inner faces of the lane
  barriers, at the foot of the facades, on the tree crowns and the spectator figures
  (`EV/captures/difference_setting_off_against_on.png`). 148,312 of them differ by one step of 255, 98,407 by
  two to seven steps, 49,836 by eight or more (a class that also holds particles of the off-run); 248,774 are
  darker with the setting off.
- So the setting changes the picture of this scene slightly, and on the `high` profile its cost here is below
  what this diagnostic can resolve. Its cost with production materials, on other profiles and in the editor
  binary is not measured. The setting stays as it is: changing it needs a recorded decision (KI-019).
- One run with the setting off (`exported_setting_off_scale1_warm1`) has a p99 of 2.477 ms where its
  neighbours have 1.916 and 1.976 ms. Nothing in its output explains it. It is kept.

## 12. The representative composition against each budget

The budgets and their derivation are in `docs/PERFORMANCE_BUDGETS.md` section 5. A budget is the largest value
that any warm run at density 4 recorded; the representative composition is density 1.

| Quantity | Path in the result | Provisional budget: density 4 | Representative composition: density 1 | Representative as a share of the budget | Changes with `--density` |
|---|---|---|---|---|---|
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 397 | 308 | 78 % | yes |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 414 | 324 | 78 % | yes |
| Primitives in a frame: mean of a run | `render_counts.primitives.mean` | 209,811 | 58,873 | 28 % | yes |
| Primitives in a frame: highest snapshot | `render_counts.primitives.max` | 236,420 | 64,856 | 27 % | yes |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 1,887 | 683 | 36 % | yes |
| Distinct materials | `composition.distinct_materials` | 38 | 38 | 100 % | no |
| Mesh surfaces | `composition.mesh_surfaces` | 3,020 | 1,004 | 33 % | yes |
| Texture memory, bytes | `memory.texture_bytes.max` | 330,371,072 (315.1 MiB) | 330,371,072 (315.1 MiB) | 100 % | no |
| Video memory, bytes | `memory.video_bytes.max` | 377,622,528 (360.1 MiB) | 377,622,528 (360.1 MiB) | 100 % | yes |
| Lights | `composition.lights` | 1 | 1 | 100 % | no |
| Shadow-casting lights | `composition.shadow_casting_lights` | 1 | 1 | 100 % | no |
| Particle emitters | `composition.particle_emitters` | 9 | 9 | 100 % | no |
| Particles: sum of the emitter amounts | `composition.particle_count` | 352 | 352 | 100 % | no |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 3,241 | 1,225 | 38 % | yes |
| Collision shapes | `colliders.collision_shapes` | 159 | 159 | 100 % | no |
| Physics bodies | `colliders.physics_bodies` | 13 | 13 | 100 % | no |

Memory by render scale (the budget is the column at render scale 1.0; the proxy changes the render targets):

| Path in the result | Density 4 at render scale 1.0: the budget | Density 4 at render scale 2.0: the proxy, not a budget | Density 1 at render scale 1.0 | Density 1 at render scale 2.0 |
|---|---|---|---|---|
| `memory.video_bytes.max` | 377,622,528 (360.1 MiB) | 1,166,069,760 (1112.1 MiB) | 377,622,528 (360.1 MiB) | 1,166,069,760 (1112.1 MiB) |
| `memory.texture_bytes.max` | 330,371,072 (315.1 MiB) | 1,048,301,568 (999.7 MiB) | 330,371,072 (315.1 MiB) | 1,048,301,568 (999.7 MiB) |
| `memory.buffer_bytes.max` | 28,115,672 (26.8 MiB) | 98,618,072 (94.0 MiB) | 28,031,960 (26.7 MiB) | 98,534,360 (94.0 MiB) |
| `memory.static_bytes.max` | 147,628,168 (140.8 MiB) | 147,531,548 (140.7 MiB) | 137,134,780 (130.8 MiB) | 136,891,496 (130.5 MiB) |

- **The representative composition is inside every budget.** Where `--density` changes a quantity it uses 27
  to 78 % of the budget: draw calls 78 %, objects in a frame 36 %, primitives 28 %, nodes 38 %.
- **A row with "no" in the last column was not varied by the sweep.** Its budget equals the representative
  value because the same number was present in every run that stayed inside. No capacity was established for
  materials, texture memory, lights, shadow-casting lights, particles or colliders; "100 %" does not mean that
  a limit was reached.
- The p99 frame time against the unreserved share of 4.165 ms: the representative composition has 2.006 ms at
  render scale 1.0 and 3.839 ms under the proxy; the budget density has 2.318 ms and 4.043 ms.

The comparison tool with one representative run against the machine-readable budget file
(`resources/benchmark/budget_phase00_greybox_scene.json`, 17 limits, marked provisional; the log, section 11):

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json
BENCH_BUDGET result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json budget=res://resources/benchmark/budget_phase00_greybox_scene.json
budget: Phase 00 greybox corridor scene budgets (provisional)
result: label=quality_high_warm3 renderer=forward_plus/d3d12 build=debug viewport=1920x1080 preset=representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=13978 hash=d95c160cd165
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165       2.11    +2.055      ok
render_counts.draw_calls.mean            max 397        308       +89      ok
render_counts.draw_calls.max             max 414        324       +90      ok
render_counts.primitives.mean         max 209811      58868   +150943      ok
render_counts.primitives.max          max 236420      64856   +171564      ok
render_counts.objects.mean              max 1887        683     +1204      ok
composition.distinct_materials            max 38         38         0      ok
composition.mesh_surfaces               max 3020       1004     +2016      ok
memory.texture_bytes.max           max 330371072  330371072         0      ok
memory.video_bytes.max             max 377622528  377622528         0      ok
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters              max 9          9         0      ok
composition.particle_count               max 352        352         0      ok
nodes.count.max                         max 3241       1225     +2016      ok
colliders.collision_shapes               max 159        159         0      ok
colliders.physics_bodies                  max 13         13         0      ok
BENCH_BUDGET_OK limits=17 breaches=0
```

Exit status 0. A headroom of 0 marks a quantity that the sweep did not vary. `check_runs.gd` also checks all
nine warm runs of the representative composition and the three runs at density 4 and render scale 1.0 against
the file (`runs_inside=12/12`) and that each of the 17 limits equals the value of the runs. The three runs at
density 4 and render scale 2.0 breach the two memory limits and no other, as intended: the file applies to
render scale 1.0.

## 13. Open issues

| # | Issue | Why it matters | Where it goes |
|---|---|---|---|
| 1 | **The margin that decides the budget density is narrow.** Under the proxy, density 4 stays inside by 0.122 ms (0.092 ms on the exported build) and density 8 exceeds by 0.088 ms (0.135 ms). The heavy preset measured about five hours earlier differed by 0.10 ms in its median p99 under the proxy (section 4.3) | A repeat in another session could put density 4 on the other side of the limit. The rule was applied as written; the budget is provisional for this reason among others | Phase 01 derives the budgets again by the same method on its corridor (`docs/PERFORMANCE_BUDGETS.md` section 6). If density 4 then fails, the budget falls to the next lower measured point; it is never raised without a measurement |
| 2 | The p99 of one configuration at render scale 1.0 spreads by 0.3 to 0.4 ms between runs and sessions (sections 4.2, 4.3 and 9); single runs are slower without a visible cause (`exported_setting_off_scale1_warm1`: 2.477 ms) | Three warm runs resolve p99 differences of about 0.3 ms at best at render scale 1.0. A worker cannot see other load on the machine | Comparisons judge in milliseconds against the frame budget, not in percent (TD-017 item 5). More warm runs where a decision is close |
| 3 | The mean render GPU time drifts by 0.02 to 0.06 ms between blocks of one configuration minutes apart (section 11.5) | Costs below about 0.06 ms cannot be attributed by comparing consecutive blocks | Small comparisons need a block before and a block after (the design of section 11.5) |
| 4 | The `fx` layer (9 emitters, 352 particles) costs 0.14 ms of mean frame time and 0.24 ms of p99, mostly outside both render-time counters (section 7) | Card effects and particles are part of the reserved share; their cost per emitter is larger than their draw calls suggest | Phase 01 and Phase 09 measure particle cost with `--gpu-profile` and a sweep of emitter counts before any particle budget is set |
| 5 | `low` has more render CPU time than `medium` (section 5); cause unknown | The profiles are provisional; a Low preset for the lower-spec target is derived from them later | Examined when the profiles are fixed (Phase 08) |
| 6 | The exported release build reports 0 for static memory (section 11.3) | RAM and memory growth cannot be gated on an exported build with this instrument, and TD-020 takes gate numbers from exported builds | A memory source that works in release builds is needed before the first gate that checks memory growth (Phase 01 names it) |
| 7 | An exported build cannot be given a scene path; the benchmark scene is reached through a hand-written `override.cfg` in the git-ignored `builds/` folder (section 11.2) | The procedure depends on a file that is not committed and that a later worker must write again | Proposed follow-up task: a boot argument of the main scene (or another recorded way) that starts the benchmark scene in an exported build. `docs/BENCHMARKING.md` section 12 documents the present way |
| 8 | The wrapper `tools/dev/export` was denied to this task; the build was exported with the engine command into `builds/fourward_bench.exe`, not into `builds/<name>/<name>.exe` (section 11.1) | A-012 is verified for `tools/dev/run_build` and for the engine export command only | The first task that is permitted to run `tools/dev/export` records it |
| 9 | A first start costs seconds once (2110.9 ms first frame) and cannot be reproduced with `--clear-shader-cache` (sections 6 and 11.4) | 09 asks for the cold first run apart from warm repeats. What a player's first launch costs is observed once, not measured | Stays a stated limit until the owner can clear the driver cache or run on a fresh machine. Shader pre-compilation is a topic of Phase 08 |
| 10 | The pack of the `Windows Desktop` preset holds `tests/**` and `new_script.gd` (section 11.1) | Harmless for a benchmark build; a shipping build should not hold tests | Export filters are set when the packaged build is made (Phase 10) |
| 11 | `multi_bounce_occlusion` is on, changes the picture slightly and has no measurable cost on `high` in this scene (section 11.5) | KI-019 asked for its cost. Its cost with production materials is unknown | Measured again with the first production materials; a change needs a recorded decision |
| 12 | The unit of the primitives monitor is unverified, and it counts all passes (section 5) | 09 asks for a triangle budget; the budget is expressed in this monitor | A count of mesh triangles in view is added to the harness when the first real meshes exist (Phase 01) |

## 14. Unverified, blocked, or not applicable yet

| Item | Status | Reason | What changes it |
|---|---|---|---|
| The game meeting the 120 FPS target of 09 (8.33 ms, 1 % low of at least 90 FPS) on the reference PC | **Not claimed** | Only a greybox corridor was measured. No athletes, gameplay, UI, audio, card effects or networking exist | Measurements of the representative corridor (Phase 01) and of every later gate |
| Lower-spec configuration: stable 60 FPS (16.67 ms), 1 % low of at least 50 FPS | **Unverified, external. BLOCKED** | No second machine exists (KI-003). The `low` profile on the reference PC and render scale 2.0 are not lower-spec hardware | A lower-spec machine and a person who runs the documented benchmark on it |
| Representative midrange PC | **Open. BLOCKED** | The agreement with the owner is open (KI-004). D-025 names hardware classes as an assumption; no such machine exists | The owner agrees the machines; measurements on them |
| Exported build: the full protocol | **Not measured** | The exported build ran the representative preset at `high` at densities 1, 4 and 8 only (five configurations, section 11). Layers, profiles, 1280x720, the heavy preset and the rest of the density sweep exist on the editor binary only | The next gate runs its whole protocol on an exported release build (TD-020) |
| Exported build: export through `tools/dev/export` | **Not run (denied)** | The call was denied by the permission rules of this task's session | A task that is permitted to run it |
| RAM on the exported release build | **Unverified** | Static memory reads 0 in the release build | Open issue 6 |
| Platform GPU and CPU profilers | **BLOCKED** | They need an interactive session, usually an installation and files outside the repository; whether one is installed is unknown (KI-006) | Profiling sessions run by the owner, or an owner-approved wrapper |
| The interactive Godot profiler | **BLOCKED** | It needs the editor window and a person (KI-006). The console flag `--gpu-profile` exists (`docs/BENCHMARKING.md` section 10) and was not run by this task | The same as above |
| Network rates | **Not applicable yet** | No networking exists in Phase 00; every result records `network.status` as not applicable | Phase 05 |
| Full race and championship scenarios | **Not applicable yet** | No gameplay exists (KI-023) | A first race in Phase 01, host and client in Phase 05, a championship in Phase 06 |
| Load stalls and race-to-race memory growth | **Not measurable yet** | The systems that load and unload do not exist; the corridor is loaded all the time and a run lasts 25 s (KI-023) | The owning phases add the measurements |
| A player's first launch (cold start with an empty driver cache) | **Unverified** | Observed once (section 11.4); the cache of the GPU driver cannot be cleared by a worker | Open issue 9 |
| The reserved share of the frame (A-041: one half) | **Unverified assumption** | None of the six reserved items exists, so none was measured | Phase 01 measures the simulation, the placeholder racer and the HUD shell; phases 05, 07 and 09 add the rest |
| The unit of the render-time values and of the primitives monitor | **Unverified** | The offline API reference has no descriptions (KI-025); no independent profiler confirmed them | A profiler session; open issue 12 |
| Other load on the machine during the runs | **Unverified** | A worker cannot see other processes. Every run had the focus and no run overlapped another | Not resolvable unattended; repeats and spreads are the safeguard |
| Whether `high` is the "visually faithful recommended preset" of 09 | **Unverified** | The profiles are provisional and the corridor has no production art | The visual gates of Phase 08 |
| Independent review of this entry | **Not done yet** | The task has not been reviewed | The review of task `00-performance-baseline` and the Phase 00 gate |

_Dated note of 2026-12-25 (task `01-performance-baseline`; KI-036). The last row of the table above is out of
date: `development/autonomy/reviews/REV-00-performance-baseline-1.json` records the verdict **PASS** of the
independent review of task `00-performance-baseline`, recorded at 2026-12-23T06:09:36Z for snapshot
`7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a`. The row is left as it was written; no number of this entry is
affected._

---

# Entry 2 (2026-12-25): Phase 01 baseline of the stress corridor on the exported release build

## 1. Scope of this entry

- **Date and commit.** Measured and written on 2026-12-25 by task `01-performance-baseline` (task 11 of the
  plan). `git rev-parse HEAD` gave `e98fd610897856a86596e2adb1651ac917481be9` during all runs and while this
  entry was written. **The working tree also held this task's uncommitted files.** During all runs: the per-race
  record added to the benchmark harness (`scripts/benchmark/benchmark.gd`, `bench_recorder.gd`,
  `bench_corridor.gd`, `bench_stress_actors.gd`, `bench_stress_corridor.gd`; the log, section 1.1), its suite
  `tests/benchmark/test_bench_races.gd` and the evidence folder. Written after the last run:
  `resources/benchmark/budget_phase01_stress_corridor.json` with its suite
  `tests/benchmark/test_bench_budget_phase01.gd`, this entry, section 8 of `docs/PERFORMANCE_BUDGETS.md` and the
  updates of `docs/TECHNICAL_PLAN.md`, `docs/BENCHMARKING.md`, `docs/KNOWN_ISSUES.md`, `docs/ARCHITECTURE.md`
  and `docs/DEVELOPMENT_STATUS.md`. The supervisor's own ledger files under `development/autonomy/` were modified
  as well. `project.godot` and `export_presets.cfg` did not differ from the commit (the log, section 1.3). Both
  builds were exported after the harness change and before the first measured run; no harness code changed
  after the export.
- **What was measured.** The stress corridor of the benchmark harness (`docs/BENCHMARKING.md` section 16; preset
  `stress_representative`), the representative corridor of the plan: tier A track kit with the moving hazard (a
  train on its tick schedule), tier B facades, overhead structures, banners, trees and the near crowd, tier C
  crowd cards and a skyline in two depth layers, four placeholder racers on a temporary rig (TD-039) running on
  the real `RaceSimulation` at 60 ticks per second through `SimulationDriver` on recorded scripts at 18 m/s, the
  follow camera, the HUD shell, and capped effects (10 emitters, 376 particles). It is a performance prototype
  with temporary assets: no FLOW, no AI, no audio, no card effects, no networking, no final athletes, no
  production art. One machine, the reference PC (section 2). **Every gate number comes from the exported
  release build** (TD-020); the exported debug build ran one configuration, as the labelled memory source
  (KI-027). No run of the editor binary is in this entry.
- **What this entry does not say.** It does not say that the game meets a target of 09. Every statement below
  is limited to the prototype corridor, the reference PC and the build type that its table names. The
  lower-spec target of 09 is unverified (section 15).
- **Runs.** 104 measured runs, each a process of its own: 100 on the exported release build (25
  configurations, each with one cold run and three warm runs) and 4 on the exported debug build (`races_debug`:
  one cold run, three warm runs). Every run ended with exit status 0 and `valid=true` at its first attempt. No
  run failed, none was invalid, none was repeated, none was dropped (`RUN_INTEGRITY files=104 problems=0
  not_counted=0`, the log section 6). Every result file is kept and indexed: `EV/bench/INDEX.md` (100 files)
  and `EV/bench_debug/INDEX.md` (4 files). Two preflight runs of 3 s (`EV/preflight/`) checked both builds before
  the rules were written; they are not measurements and enter no table.
- **How to read a cell.** `median (min–max)` over the warm runs of one configuration; the median is taken by
  nearest rank, so it is always a measured run. Cold runs stand in tables of their own. Release and debug
  numbers stand in tables of their own, except two lists of instrument facts (sections 11.5 and 12) whose rows
  name their build.

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_01.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry
of `development/autonomy/DECISIONS.md`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **EV** is
`development/autonomy/evidence/01-performance-baseline`; **EV1** is
`development/autonomy/evidence/00-performance-baseline` (entry 1); **the log** is `EV/COMMANDS.md`; **R1** to
**R12** are the rules of the log, section 2, written before the first measured run; **the tables** is
`EV/tables.md`, written by `EV/check_runs.gd` from the result files. Every table of sections 2 to 13 is copied
from it row by row, and the script checks that each of its rows stands here unchanged and that every table row
of this entry is one of its rows. The **unreserved share** is 4.165 ms: one half of the 8.33 ms frame of 09
(A-041, confirmed by the measured cost of the reserved items in A-053; section 5).

## 2. Hardware and configuration

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, exported release build (100 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
| Godot version and build type, exported debug build (4 files) | 4.8-stable (official); build type `debug`; `OS.is_debug_build()` true; editor build false | the same four paths |
| Renderer and driver | forward_plus on d3d12, API 12_0 | `context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version` |
| Resolution | root viewport and window 1920x1080, windowed; 1280x720 in the 4 `res_720p` runs | `context.root_viewport_size`, `context.window_size`, `context.window_mode` |
| VSync and frame cap | VSync disabled; `Engine.max_fps` 0 (no cap) | `context.vsync_mode`, `context.max_fps` |
| Ticks per second | 60: engine physics and the race simulation (TD-041) | `context.physics_ticks_per_second`, `simulation.ticks_per_second` |
| Seed, warm-up, measured interval | 20261222; 5 s and 20 s; 0 s and 330 s in the 8 race runs | `context.seed`, `run.warmup_seconds`, `run.duration_seconds` |

- The record is the same in all 104 result files (`check_runs.gd` compares them: `same_machine_record=104/104`).
- **Renderer:** Forward+ on D3D12, the project configuration, which task `01-renderer-repeat` kept after the
  comparison of the four configurations on this corridor (TD-043; `docs/RENDERER_DECISION.md`).
- **Tick rate:** 60 ticks per second, decided by task `01-input-latency-tick-rate` (TD-041).
- **The GPU is far above midrange** (TD-015); a frame time measured here says little about typical hardware.
  The CPU is a six-core part of 2017.
- Uncapped runs with VSync off are for comparison only (09); they are not shipping settings.
- Quality profile: `high` unless a table names another. The three profiles are provisional
  (`docs/BENCHMARKING.md` section 6.1); each result records its settings under `context.quality`.
- **The builds.** `builds/perf_baseline/perf_baseline.exe` (release) and
  `builds/perf_baseline_debug/perf_baseline_debug.exe` (debug) were exported from the `Windows Desktop` preset
  with the official 4.8.stable templates by the engine command of A-042 (`tools/dev/godot --headless
  --export-release "Windows Desktop" builds/perf_baseline/perf_baseline.exe`, and `--export-debug` for the
  debug build; the log section 1.3). The wrapper `tools/dev/export` was not called (KI-030). Both builds are
  started with `tools/dev/run_build` through the boot hand-over (`-- --run=benchmark`, TD-042), without an
  `override.cfg`. The folder `builds/` is not committed; every result file was copied into EV and compared with
  its source by SHA-256 (the log section 4).

## 3. Method

The method is `docs/BENCHMARKING.md`: definitions in section 3, the procedure in section 5, the aggregation rule
in section 5.5, the tools in section 9, exported builds in section 12, the stress corridor in section 16. In
short:

- **One process per run**, started one after the other, never two at a time:
  `tools/dev/run_build builds/perf_baseline/perf_baseline.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --run=benchmark --preset=stress_representative [<arguments of the configuration>] --quality=<profile> --seed=20261222 --warmup=5 --duration=20 --run-kind=<cold or warm> --label=<name> --out=results/<name>.json`.
  The cold run of a configuration adds `--clear-shader-cache` and comes before its three warm runs. The log
  quotes each of the 104 commands with its `BENCH_RESULT` line.
- **A 5 s warm-up outside every statistic, then 20 s measured**; the race runs measure 330 s from scenario
  time 0 (section 11). Frame time is the difference of `Time.get_ticks_usec()` between consecutive process
  frames; percentiles by nearest rank; 1 % low FPS is 1000 / (mean of the slowest 1 % of the frame times in
  ms); hitches are frames above 33 ms and above 50 ms. Render CPU ms and render GPU ms are the measured render
  times of the root viewport; they overlap in time and are never added, to each other or to the frame time.
- **Rules written before the measurements** (the log, section 2; none was changed after a number was seen):
  build and conditions (R1), runs and aggregation (R2), the limit in force and what "stays inside" means: the
  median of the warm p99 frame times is at most the limit (R3), the 26 configurations (R4), the recommended
  profile (R5), the reserved share (R6), the density sweep (R7), the budgets (R8), no relaxation (R9), the races
  (R10), the comparison with entry 1 (R11) and the hardware statement (R12).
- **Order:** `baseline`, the eight layer configurations, `quality_medium`, `quality_low`, `res_720p`,
  `density_1_scale2`, the sweep at render scale 1.0, the sweep at render scale 2.0, `races`, `races_debug`. All
  104 scenes became ready between 02:57:31 and 04:36:29 UTC on 2026-12-25 (`RUN_WINDOW`, the log section 6).
- **Checks on every result file** (`check_runs.gd`; the log sections 6 and 7.2): rendering method and driver,
  VSync, frame cap, ticks per second, profile, preset, layers, the switches `--simulation` and `--hud`, density,
  applied render scale, viewport and window size, seed, warm-up, duration, label, run kind and build type as
  the configuration says; `valid_render_measurement` true; the window had the focus at the start and at the end
  of the measured interval and in every snapshot; the same machine record in all files; no two runs overlapped
  in time (the smallest gap between two runs is 2.942 s); each command and each `BENCH_RESULT` line stands
  exactly once in the log. No run outside the race runs had a frame above 33 ms in its measured interval; the
  two frames above 33 ms of all 104 runs lie in the first second of race 1 of a race run (section 11.5).
- **Capture:** `EV/captures/baseline.png`, taken by `baseline_warm3` after its measured interval (`--capture`;
  it changes no number). It shows the stress corridor at scenario time 6.0 s (tick 360) at 1920x1080 with the
  four placeholder racers, the HUD shell and the label "PROTOTYPE | TEMPORARY ASSETS ... renderer
  forward_plus/d3d12 | exported build, release | engine 4.8-stable (official)". It shows the prototype
  composition; it is not evidence of art quality.

## 4. The baseline configuration

Preset `stress_representative`, all seven layers, simulation and HUD on, density 1, profile `high`, 1920x1080,
render scale 1.0, exported release build: the warm runs `baseline_warm1` to `_warm3` (the cold run
`baseline_cold1` stands in section 9).

### 4.1 The metric list of 09

| Metric | Path in the result | Median (min–max) of 3 warm runs |
|---|---|---|
| Frame time: mean, ms | `frame_time_ms.mean` | 1.6300 (1.6100–1.6350) |
| Frame time: median, ms | `frame_time_ms.median` | 1.557 (1.546–1.558) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 2.214 (2.202–2.217) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 2.562 (2.497–2.599) |
| Frame time: maximum, ms | `frame_time_ms.max` | 4.266 (3.954–4.547) |
| Mean FPS | `frame_time_ms.mean_fps` | 613.49 (611.63–621.13) |
| 1 % low FPS: 1000 / mean of the slowest 1 % of the frame times | `frame_time_ms.one_percent_low_fps` | 346.78 (333.56–365.10) |
| Frames in the slowest 1 % | `frame_time_ms.one_percent_low_samples` | 123 (123–125) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| CPU, main thread: process time monitor, highest snapshot, ms | `process_time_monitor_ms.max` | 4.142 (3.922–4.281) |
| CPU, rendering: render CPU time of the root viewport, mean of a run, ms | `render_cpu_ms.mean` | 0.4637 (0.4583–0.4667) |
| CPU, rendering: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.576 (0.556–0.583) |
| GPU: render GPU time of the root viewport, mean of a run, ms | `render_gpu_ms.mean` | 0.8864 (0.8816–0.8898) |
| GPU: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.901 (0.897–0.905) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.065 (0.048–0.131) |
| Simulation ticks per second | `simulation.ticks_per_second` | 60 (60–60) |
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 264 (264–264) |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 277 (277–277) |
| Visible primitives (engine monitor): mean of a run | `render_counts.primitives.mean` | 60582 (60582–60582) |
| Visible primitives: highest snapshot | `render_counts.primitives.max` | 68500 (68500–68500) |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 343 (343–343) |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 482 (482–482) |
| Engine objects: highest snapshot | `nodes.objects.max` | 2635 (2631–2635) |
| Collision shapes | `colliders.collision_shapes` | 12 (12–12) |
| Physics bodies | `colliders.physics_bodies` | 4 (4–4) |
| Active colliders: active physics objects, highest snapshot | `colliders.active_objects_max` | 0 (0–0) |
| Collision pairs: highest snapshot | `colliders.collision_pairs_max` | 0 (0–0) |
| RAM: static memory of the engine allocator, highest snapshot, MiB | `memory.static_bytes.max` | 0.0 (0.0–0.0); a release build reports 0 (KI-027): the memory source is the debug build |
| VRAM: video memory as the engine reports it, highest snapshot, MiB | `memory.video_bytes.max` | 375.9 (375.9–375.9) |
| Texture memory, MiB | `memory.texture_bytes.max` | 296.3 (296.3–296.3) |
| Buffer memory, MiB | `memory.buffer_bytes.max` | 29.0 (29.0–29.0) |
| Pipeline compilations inside the measured interval | `pipeline_compilations.during_measurement.total` | 0 (0–0) |
| Frames measured | `frame_time_ms.samples` | 12270 (12233–12424) |
| Network rates | `network.status` | recorded as "not applicable in Phase 00": no networking exists before Phase 05 |

- **CPU and GPU time.** The process time monitor is a per-second maximum of the engine monitor; the render CPU
  and GPU times are the measured render times of the root viewport. No platform profiler was available
  (KI-006); every value is the engine's own.
- **RAM.** The release build reports 0 for the engine allocator (KI-027). The memory of the process per race
  comes from the exported debug build, in tables labelled so (section 11.3).
- **Colliders.** The four racers run on the project's own simulation (TD-004); no collider was active in the
  physics engine and no collision pair was found in any snapshot.
- **Network rates** are not applicable before Phase 05. The text in the result files still names Phase 00: it
  is the harness's wording, written before Phase 01; no networking exists in Phase 01 either.

### 4.2 The rules applied

| Rule | What it judges | Measured | Outcome |
|---|---|---|---|
| R5 | The highest profile whose median warm p99 is at most the unreserved share | `high` 2.562 ms, `medium` 2.323 ms, `low` 2.152 ms | recommended profile `high`; the sweep runs on it |
| R6 | The cost of the four reserved items: median warm p99 of `baseline` minus `layers_5_train` | 0.962 ms (bound from the spreads 1.011 ms) | at most 4.165 ms: the reserved share of one half is confirmed (A-053); the unreserved share in force stays 4.165 ms; 3.203 ms of the share stay an unverified reserve |
| R7, render scale 1.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share (or density 64) | density 64: 2.976 ms | capacity not reached at render scale 1.0 |
| R7, render scale 2.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share (or density 64) | density 4: 4.082 ms inside; density 8: 4.167 ms | the sweep at render scale 2.0 ends at density 8, the first point that exceeds |
| R7, budget density | The highest density at which it and every lower point stay inside at both render scales | render scale 1.0 up to 64, render scale 2.0 up to 4 | **budget density 4** |
| R9 (1) | `baseline` stays inside the unreserved share | 2.562 ms | inside |
| R9 (2) | The budget density is at least 1 | 4 | yes |
| R9 (3) | `baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians | mean 1.6300 ms, 1 % low 346.78 FPS | inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target |
| R9 (4) | Representative results against `budget_phase01_stress_corridor.json` | 3 of 3 warm `baseline` runs inside all 17 limits | no breach |
| R10, release | Node and object growth from the first to the last complete race, largest of the four runs | nodes 0, objects 0 | inside 10 nodes |
| R10, debug build | Static memory growth from the first to the last complete race (last snapshot), against 4 MiB | 4,445,596 to 4,445,596 bytes in the four runs | **beyond 4 MiB: recorded as a defect of the instrument (KI-061)**; the recorder's own storage, replayed, grows by 4,430,300 to 4,430,300 bytes; 15,296 to 15,296 bytes are left |

**No breach of R9.** The representative corridor stays inside the unreserved share in force, its budget density
is above 1, its medians are inside both reference-PC numbers of 09, and no representative result breaches the
Phase 01 budget file. The gate is therefore not recorded as blocked for a performance breach; this says nothing
about the finished game. The memory growth of the debug build (last row) is a defect of the instrument, not a
breach of a budget: it is recorded (KI-061) and explained in section 11.3.

## 5. Layer by layer, and the cost of the reserved items

09, step 2 of the benchmark process: the scenery layers one by one (track, facades, crowd, skyline, the moving
hazard), then the reserved items one by one (the four racers, the simulation, the HUD shell, the effects).
`layers_5_train` is all scenery with no reserved item; `baseline` is all of it. With `--simulation=off` the
racers move on the kinematic stand-in of the harness instead of the race simulation (`docs/BENCHMARKING.md`
section 16.4).

### 5.1 The configurations

| Configuration | Layers | Simulation | HUD | Nodes built | Mesh instances | MultiMesh instances | Particles | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `layers_1_track` | `track` | off | off | 134 | 68 | 1735 | 0 | 3 | 0.8428 (0.8395–0.8482) | 1.281 (1.240–1.282) | 695.80 (651.94–731.24) | 0.1959 (0.1955–0.1978) | 0.6107 (0.6092–0.6112) | 62 (62–62) | 28567 (28567–28567) | 94 (94–94) |
| `layers_2_facades` | `track,facades` | off | off | 207 | 68 | 2455 | 0 | 3 | 1.0291 (1.0272–1.0308) | 1.539 (1.514–1.551) | 600.61 (583.70–603.32) | 0.2399 (0.2398–0.2406) | 0.8049 (0.8006–0.8059) | 103 (102–103) | 44079 (44079–44079) | 135 (135–135) |
| `layers_3_crowd` | `track,facades,crowd` | off | off | 272 | 68 | 2719 | 0 | 3 | 1.0421 (1.0391–1.0455) | 1.555 (1.545–1.614) | 580.92 (541.78–589.37) | 0.2566 (0.2558–0.2577) | 0.8136 (0.8101–0.8169) | 116 (116–116) | 45700 (45700–45700) | 148 (148–148) |
| `layers_4_skyline` | `track,facades,crowd,skyline` | off | off | 335 | 69 | 2899 | 0 | 3 | 1.0761 (1.0737–1.0841) | 1.573 (1.563–1.599) | 569.79 (568.14–575.72) | 0.2735 (0.2734–0.2740) | 0.8481 (0.8415–0.8488) | 131 (131–131) | 46760 (46760–46760) | 164 (164–164) |
| `layers_5_train` | `track,facades,crowd,skyline,train` | off | off | 355 | 81 | 2909 | 0 | 3 | 1.1197 (1.1171–1.1209) | 1.600 (1.588–1.619) | 555.41 (530.58–572.88) | 0.2959 (0.2954–0.2964) | 0.8530 (0.8495–0.8531) | 147 (147–147) | 47024 (47024–47024) | 186 (186–186) |
| `layers_6_racers` | `track,facades,crowd,skyline,train,racers` | off | off | 391 | 93 | 2909 | 0 | 3 | 1.3543 (1.3508–1.3577) | 1.998 (1.890–2.041) | 431.46 (407.51–469.52) | 0.3791 (0.3776–0.3811) | 0.8890 (0.8856–0.8900) | 211 (211–211) | 58294 (58288–58294) | 250 (250–250) |
| `layers_7_simulation` | `track,facades,crowd,skyline,train,racers` | on | off | 391 | 93 | 2909 | 0 | 3 | 1.3637 (1.3452–1.3821) | 2.000 (1.900–2.302) | 410.92 (378.80–473.00) | 0.3810 (0.3677–0.3840) | 0.8894 (0.8875–0.8900) | 211 (211–211) | 58296 (58296–58296) | 250 (250–250) |
| `layers_8_hud` | `track,facades,crowd,skyline,train,racers` | on | on | 452 | 93 | 2909 | 0 | 3 | 1.5084 (1.5080–1.5137) | 2.431 (2.401–2.487) | 371.36 (355.96–375.77) | 0.4397 (0.4379–0.4408) | 0.8886 (0.8860–0.8890) | 254 (254–254) | 59830 (59830–59830) | 333 (333–333) |
| `baseline` | `track,facades,crowd,skyline,train,racers,fx` | on | on | 466 | 93 | 2909 | 376 | 3 | 1.6300 (1.6100–1.6350) | 2.562 (2.497–2.599) | 346.78 (333.56–365.10) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 60582 (60582–60582) | 343 (343–343) |

### 5.2 What each step adds

| Step | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes |
|---|---|---|---|---|---|---|---|---|
| + `facades` | +0.1863 | +0.258 | +0.0440 | +0.1942 | +41 | +15512 | +41 | +73 |
| + `crowd` | +0.0130 | +0.016 | +0.0167 | +0.0087 | +13 | +1621 | +13 | +65 |
| + `skyline` | +0.0340 | +0.018 | +0.0169 | +0.0345 | +15 | +1060 | +16 | +63 |
| + `train` | +0.0436 | +0.027 | +0.0224 | +0.0049 | +16 | +264 | +22 | +20 |
| + `racers` (on the kinematic stand-in) | +0.2346 | +0.398 | +0.0832 | +0.0360 | +64 | +11270 | +64 | +40 |
| + the simulation | +0.0094 | +0.002 | +0.0019 | +0.0004 | +0 | +2 | +0 | +0 |
| + the HUD shell | +0.1447 | +0.431 | +0.0587 | -0.0008 | +43 | +1534 | +83 | +61 |
| + `fx` (= `baseline`) | +0.1216 | +0.131 | +0.0240 | -0.0022 | +10 | +752 | +10 | +14 |

### 5.3 The cost of the reserved items (R6)

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.398 | +0.2346 | +0.0832 | +0.0360 |
| The simulation (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | +0.002 | +0.0094 | +0.0019 | +0.0004 |
| The HUD shell | `layers_8_hud` − `layers_7_simulation` | +0.431 | +0.1447 | +0.0587 | -0.0008 |
| The effects (10 emitters, 376 particles) | `baseline` − `layers_8_hud` | +0.131 | +0.1216 | +0.0240 | -0.0022 |
| **All four reserved items (R6)** | `baseline` − `layers_5_train` | +0.962 | +0.5103 | +0.1678 | +0.0334 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.011 | – | – | – |

How to read it:

- **The reserved items that exist cost 0.962 ms of p99** (0.5103 ms of mean frame time); the bound from the
  spreads is 1.011 ms. Both are below the 4.165 ms that A-041 reserves, so by R6 the new assumption **A-053
  confirms the reserved share of one half**: 4.165 ms reserved, 4.165 ms unreserved. It is not lowered: audio,
  card effects, networking and the final athletes do not exist, and the 3.203 ms of the share that the
  measured items leave stay an unverified planning reserve for them. The frame-time targets of 09 are
  unchanged.
- **The four racers and the HUD shell are the large items** (+0.398 and +0.431 ms of p99). The HUD shell adds
  render CPU time (+0.0587 ms) and no render GPU time (-0.0008 ms), and 83 objects in a frame.
- **The simulation adds +0.002 ms of p99 and +0.0094 ms of mean frame time**, well inside the spread of one
  configuration (the p99 of `layers_7_simulation` spreads from 1.900 to 2.302 ms). For comparison, computed
  from A-051 and not measured here: 60 steps of 74 µs per second spread over about 613 frames per second are
  about 0.007 ms per frame.
- **The facades are the costly scenery layer** (+0.258 ms of p99, +0.1942 ms of render GPU time); crowd,
  skyline and the moving hazard add 0.016 to 0.027 ms of p99 each.
- The differences are differences of medians of three runs. Steps below about 0.05 ms of p99 are not resolved
  by three runs (the spreads of the table of section 5.1 are 0.03 to 0.4 ms).

## 6. Quality profiles, warm runs

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Hitches over 50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 1.6300 (1.6100–1.6350) | 1.557 (1.546–1.558) | 2.214 (2.202–2.217) | 2.562 (2.497–2.599) | inside (1.603 ms to spare) | 4.266 (3.954–4.547) | 346.78 (333.56–365.10) | 0 (0–0) | 0 (0–0) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 60582 (60582–60582) | 375.9 (375.9–375.9) |
| `medium` | `quality_medium` | 3 | 1.4232 (1.4099–1.4272) | 1.355 (1.350–1.360) | 1.985 (1.948–1.996) | 2.323 (2.239–2.371) | inside (1.842 ms to spare) | 3.843 (3.421–4.396) | 382.57 (367.91–410.90) | 0 (0–0) | 0 (0–0) | 0.3832 (0.3810–0.3868) | 0.5977 (0.5975–0.5988) | 224 (224–224) | 44690 (44689–44690) | 244.1 (244.1–244.1) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.3020 (1.3018–1.3046) | 1.245 (1.243–1.245) | 1.848 (1.831–1.872) | 2.152 (2.104–2.209) | inside (2.013 ms to spare) | 3.740 (3.689–3.752) | 411.77 (407.02–437.76) | 0 (0–0) | 0 (0–0) | 0.3456 (0.3425–0.3463) | 0.3801 (0.3801–0.3804) | 198 (198–198) | 35902 (35902–35902) | 144.1 (144.1–144.1) |

- All three profiles stay inside the unreserved share; by R5 the recommended profile is `high`, the highest
  one, and the sweep ran on it.
- **`low` on the reference PC is a labelled proxy, not lower-spec hardware.** The lower-spec target of 09
  (16.67 ms, 1 % low of at least 50 FPS on a documented lower-spec configuration) stays **unverified**: no
  second machine exists (D-025, KI-003). The numbers of the `low` row say what this profile costs on an RTX
  3080 Ti, nothing about a GTX 1650 class machine.
- On this corridor `low` has less render CPU time than `medium` (0.3456 and 0.3832 ms); on the greybox corridor
  it had more (entry 1, open issue 5).

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB | Texture memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 1.6216 (1.6175–1.6420) | 1.550 (1.548–1.556) | 2.219 (2.214–2.285) | 2.546 (2.541–2.786) | 350.53 (315.30–360.89) | 0.4734 (0.4717–0.4769) | 0.5194 (0.5182–0.5196) | 237.0 (237.0–237.0) | 165.4 (165.4–165.4) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 1.6300 (1.6100–1.6350) | 1.557 (1.546–1.558) | 2.214 (2.202–2.217) | 2.562 (2.497–2.599) | 346.78 (333.56–365.10) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 375.9 (375.9–375.9) | 296.3 (296.3–296.3) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 3 | 3.1973 (3.1887–3.1978) | 3.116 (3.109–3.117) | 3.684 (3.678–3.695) | 3.942 (3.920–3.958) | 245.75 (243.04–246.62) | 0.4698 (0.4694–0.4700) | 2.7282 (2.7217–2.7301) | 1127.8 (1127.8–1127.8) | 981.0 (981.0–981.0) |

- **At render scale 1.0 the pixel count does not set the frame time.** 1280x720 and 1920x1080 have the same frame
  mean within 0.01 ms (1.6216 and 1.6300 ms) while the render GPU time falls from 0.8864 to 0.5194 ms. At
  render scale 2.0 (four times the pixels of 1920x1080) the render GPU time is 2.7282 ms and the frame mean
  3.1973 ms. Read from the engine's own counters (no profiler, KI-006): at render scale 1.0 the frame is
  limited on the CPU side, under the proxy by the GPU.
- Render scale 2.0 is a GPU-load proxy on this machine, not lower-spec hardware (R12).

## 8. Density sweep

R7 applies `docs/PERFORMANCE_BUDGETS.md` sections 5.1 and 6: on the recommended profile `high`, on the whole
representative corridor with the reserved items running (all seven layers, simulation and HUD on),
`--density` doubled from 0.5 at render scale 1.0 and again at render scale 2.0, one cold and three warm runs
per point, each point judged on the median of its warm p99 frame times against the unreserved share in force
(4.165 ms after R6). The density-1 points are `baseline` and `density_1_scale2`. `--density` scales the six
scenery counts of the preset and nothing else (`docs/BENCHMARKING.md` section 16.8).

### 8.1 Summary

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 2.545 (2.532–2.555) | 3.897 (3.879–3.901) | **yes** |
| 1 | 2.562 (2.497–2.599) | 3.942 (3.920–3.958) | **yes** |
| 2 | 2.553 (2.497–2.689) | 3.983 (3.966–4.014) | **yes** |
| 4 | 2.575 (2.561–3.123) | 4.082 (4.000–4.091) | **yes** |
| 8 | 2.515 (2.496–2.572) | 4.167 (4.136–4.199) | no |
| 16 | 2.599 (2.520–2.738) | not run: the sweep at render scale 2.0 ended at density 8 | not established: not run at render scale 2.0 |
| 32 | 2.625 (2.582–2.626) | not run: the sweep at render scale 2.0 ended at density 8 | not established: not run at render scale 2.0 |
| 64 | 2.976 (2.903–3.024) | not run: the sweep at render scale 2.0 ended at density 8 | not established: not run at render scale 2.0 |

**The budget density is 4**, by the rule of R7 (`docs/PERFORMANCE_BUDGETS.md` section 5.1): the highest density
at which that point and every lower point stay inside at both render scales. At render scale 1.0 every point up
to density 64 stays inside, so the capacity was **not reached** at render scale 1.0 (density 64: 2.976 ms, the
safety stop of R7). At render scale 2.0 density 4 stays inside by 0.083 ms and density 8 exceeds by 0.002 ms,
which ends the sweep there. It is the same budget density as in Phase 00, and the margin is narrow again: the
three runs at density 8 under the proxy spread from 4.136 to 4.199 ms, on both sides of the limit (KI-029). The
rule was applied as written; nothing is interpolated or extrapolated.

### 8.2 Render scale 1.0

| Density | Configuration | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3 | 2.545 (2.532–2.555) | inside (1.620 ms to spare) | 1.6263 (1.6170–1.6308) | 364.98 (349.84–368.77) | 0.4634 (0.4577–0.4654) | 0.8773 (0.8772–0.8787) | 264 (264–264) | 51245 (51245–51245) | 343 (343–343) | 482 (482–482) | 375.9 (375.9–375.9) |
| 1 | `baseline` | 3 | 2.562 (2.497–2.599) | inside (1.603 ms to spare) | 1.6300 (1.6100–1.6350) | 346.78 (333.56–365.10) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 60582 (60582–60582) | 343 (343–343) | 482 (482–482) | 375.9 (375.9–375.9) |
| 2 | `density_2_scale1` | 3 | 2.553 (2.497–2.689) | inside (1.612 ms to spare) | 1.6276 (1.6206–1.6488) | 362.74 (326.04–362.83) | 0.4636 (0.4573–0.4668) | 0.9187 (0.9186–0.9188) | 267 (267–267) | 79264 (79264–79298) | 346 (346–346) | 482 (482–482) | 375.9 (375.9–375.9) |
| 4 | `density_4_scale1` | 3 | 2.575 (2.561–3.123) | inside (1.590 ms to spare) | 1.6374 (1.6254–1.7196) | 340.01 (280.92–348.43) | 0.4620 (0.4611–0.4838) | 0.9563 (0.9550–0.9570) | 267 (267–267) | 116470 (116470–116470) | 346 (346–346) | 482 (482–482) | 375.9 (375.9–375.9) |
| 8 | `density_8_scale1` | 3 | 2.515 (2.496–2.572) | inside (1.650 ms to spare) | 1.6411 (1.6383–1.6431) | 362.84 (355.68–371.67) | 0.4655 (0.4649–0.4671) | 1.0419 (1.0387–1.0421) | 268 (268–268) | 192554 (192535–192556) | 347 (347–347) | 482 (482–482) | 375.9 (375.9–375.9) |
| 16 | `density_16_scale1` | 3 | 2.599 (2.520–2.738) | inside (1.566 ms to spare) | 1.6706 (1.6600–1.6773) | 349.27 (312.67–356.92) | 0.4643 (0.4642–0.4653) | 1.1986 (1.1927–1.2035) | 269 (269–269) | 344400 (344400–344476) | 348 (348–348) | 482 (482–482) | 375.9 (375.9–375.9) |
| 32 | `density_32_scale1` | 3 | 2.625 (2.582–2.626) | inside (1.540 ms to spare) | 1.8049 (1.8021–1.8129) | 350.48 (332.93–354.71) | 0.4591 (0.4581–0.4596) | 1.4515 (1.4442–1.4550) | 270 (270–270) | 656046 (656046–656846) | 349 (349–349) | 482 (482–482) | 375.9 (375.9–375.9) |
| 64 | `density_64_scale1` | 3 | 2.976 (2.903–3.024) | inside (1.189 ms to spare) | 2.2913 (2.2719–2.2997) | 308.03 (304.64–326.60) | 0.4610 (0.4583–0.4626) | 1.9031 (1.8878–1.9098) | 271 (271–271) | 1284532 (1284532–1284532) | 350 (350–350) | 482 (482–482) | 376.4 (376.4–376.4) |

### 8.3 Render scale 2.0 (GPU-load proxy)

| Density | Configuration | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 3 | 3.897 (3.879–3.901) | inside (0.268 ms to spare) | 3.1422 (3.1356–3.1437) | 244.04 (243.57–247.03) | 0.4789 (0.4719–0.4807) | 2.6836 (2.6698–2.6874) | 264 (264–264) | 51245 (51245–51245) | 343 (343–343) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 1 | `density_1_scale2` | 3 | 3.942 (3.920–3.958) | inside (0.223 ms to spare) | 3.1973 (3.1887–3.1978) | 245.75 (243.04–246.62) | 0.4698 (0.4694–0.4700) | 2.7282 (2.7217–2.7301) | 264 (264–264) | 60582 (60568–60583) | 343 (343–343) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 2 | `density_2_scale2` | 3 | 3.983 (3.966–4.014) | inside (0.182 ms to spare) | 3.2554 (3.2511–3.2747) | 242.44 (238.79–242.63) | 0.4710 (0.4685–0.4729) | 2.7824 (2.7764–2.7958) | 267 (267–267) | 79264 (79259–79298) | 346 (346–346) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 4 | `density_4_scale2` | 3 | 4.082 (4.000–4.091) | inside (0.083 ms to spare) | 3.3356 (3.3206–3.3404) | 237.52 (235.88–243.16) | 0.4701 (0.4673–0.4789) | 2.8574 (2.8407–2.8594) | 267 (267–267) | 116470 (116470–116552) | 346 (346–346) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 8 | `density_8_scale2` | 3 | 4.167 (4.136–4.199) | **exceeds by 0.002 ms** | 3.4555 (3.4431–3.4656) | 233.08 (230.17–236.91) | 0.4776 (0.4739–0.4783) | 2.9705 (2.9600–2.9820) | 268 (268–268) | 192454 (192452–192455) | 347 (347–347) | 482 (482–482) | 1127.8 (1127.8–1127.8) |

- The scenery is instanced: from density 0.5 to 64 the draw calls grow from 264 to 271 and the objects in a
  frame from 343 to 350, while the primitives grow from 51,245 to 1,284,532. Nodes (482) and mesh surfaces do
  not change with density on this corridor.
- At render scale 1.0 the p99 stays between 2.515 and 2.625 ms up to density 32 while the render GPU time grows
  from 0.8773 to 1.4515 ms: the frame is limited on the CPU side there (section 7). Under the proxy the render
  GPU time grows with every doubling, and the p99 with it.

## 9. Cold runs, separately

One cold run per configuration (`--clear-shader-cache`, before its warm runs). The cold numbers enter no
decision.

| Configuration | Scene ready ms: cold / warm median | Composition build ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p99 ms | Cold max ms | Cold 1 % low FPS | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `baseline` | 968 / 973 | 103.4 / 103.3 | 51.5 / 50.9 | 23.6 / 33.1 | 74 / 74 | 0 | 1.6174 | 2.492 | 3.590 | 375.00 | 0 |
| `layers_1_track` | 983 / 973 | 36.1 / 34.6 | 38.8 / 35.6 | 36.9 / 33.6 | 25 / 25 | 0 | 0.8412 | 1.227 | 2.190 | 740.15 | 0 |
| `layers_2_facades` | 983 / 967 | 43.1 / 47.8 | 38.9 / 39.1 | 42.2 / 34.7 | 39 / 39 | 0 | 1.0130 | 1.481 | 2.025 | 632.06 | 0 |
| `layers_3_crowd` | 972 / 964 | 54.1 / 53.3 | 40.1 / 39.9 | 63.0 / 23.5 | 55 / 55 | 0 | 1.0363 | 1.506 | 2.365 | 608.07 | 0 |
| `layers_4_skyline` | 979 / 968 | 53.8 / 56.3 | 42.6 / 42.7 | 44.0 / 28.1 | 55 / 55 | 0 | 1.0644 | 1.523 | 2.285 | 607.03 | 0 |
| `layers_5_train` | 975 / 967 | 58.1 / 58.7 | 40.7 / 43.5 | 39.4 / 36.3 | 55 / 55 | 0 | 1.1051 | 1.536 | 2.454 | 590.50 | 0 |
| `layers_6_racers` | 976 / 970 | 70.1 / 70.1 | 43.6 / 45.0 | 34.4 / 30.6 | 64 / 64 | 0 | 1.3453 | 1.861 | 3.333 | 461.44 | 0 |
| `layers_7_simulation` | 973 / 957 | 70.2 / 68.1 | 45.5 / 43.8 | 36.9 / 30.8 | 64 / 64 | 0 | 1.3569 | 1.916 | 3.199 | 466.35 | 0 |
| `layers_8_hud` | 976 / 961 | 77.8 / 77.3 | 48.6 / 49.5 | 36.2 / 27.8 | 68 / 68 | 0 | 1.4982 | 2.376 | 4.129 | 379.30 | 0 |
| `quality_medium` | 992 / 980 | 110.6 / 102.1 | 45.0 / 42.2 | 28.0 / 31.4 | 61 / 61 | 0 | 1.4132 | 2.231 | 3.643 | 410.46 | 0 |
| `quality_low` | 986 / 965 | 103.3 / 102.0 | 104.5 / 34.9 | 20.8 / 26.1 | 46 / 46 | 0 | 1.3016 | 2.130 | 3.839 | 427.14 | 0 |
| `res_720p` | 972 / 970 | 106.0 / 102.7 | 47.3 / 44.9 | 24.9 / 25.8 | 74 / 74 | 0 | 1.6569 | 2.698 | 4.776 | 325.22 | 0 |
| `density_0p5_scale1` | 979 / 973 | 98.0 / 98.4 | 54.5 / 52.7 | 35.7 / 35.4 | 74 / 74 | 0 | 1.6413 | 2.722 | 4.535 | 319.44 | 0 |
| `density_2_scale1` | 973 / 969 | 111.3 / 113.4 | 51.6 / 53.1 | 37.5 / 28.5 | 74 / 74 | 0 | 1.6226 | 2.538 | 3.706 | 360.22 | 0 |
| `density_4_scale1` | 980 / 965 | 133.2 / 126.7 | 51.0 / 52.4 | 35.8 / 37.6 | 74 / 74 | 0 | 1.6439 | 2.754 | 5.047 | 311.27 | 0 |
| `density_8_scale1` | 981 / 983 | 165.1 / 171.7 | 53.6 / 53.3 | 35.5 / 34.5 | 74 / 74 | 0 | 1.6354 | 2.526 | 3.813 | 364.99 | 0 |
| `density_16_scale1` | 985 / 965 | 227.2 / 229.9 | 55.3 / 53.8 | 30.3 / 38.2 | 74 / 74 | 0 | 1.6546 | 2.490 | 3.794 | 368.41 | 0 |
| `density_32_scale1` | 976 / 981 | 385.2 / 383.0 | 54.7 / 53.2 | 26.2 / 31.9 | 74 / 74 | 0 | 1.7904 | 2.563 | 3.922 | 351.84 | 0 |
| `density_64_scale1` | 978 / 965 | 644.7 / 630.7 | 58.1 / 55.7 | 31.5 / 36.3 | 74 / 74 | 0 | 2.2802 | 3.000 | 4.226 | 308.83 | 0 |
| `density_0p5_scale2` | 992 / 996 | 98.6 / 98.2 | 82.6 / 81.8 | 88.0 / 33.5 | 74 / 74 | 0 | 3.1317 | 3.858 | 4.309 | 250.72 | 0 |
| `density_1_scale2` | 981 / 992 | 96.7 / 101.3 | 81.4 / 82.3 | 36.4 / 36.8 | 74 / 74 | 0 | 3.1749 | 3.897 | 4.658 | 248.19 | 0 |
| `density_2_scale2` | 978 / 970 | 111.1 / 112.1 | 81.2 / 81.8 | 24.6 / 38.9 | 74 / 74 | 0 | 3.2314 | 3.950 | 4.309 | 246.67 | 0 |
| `density_4_scale2` | 978 / 973 | 131.0 / 133.2 | 84.4 / 83.1 | 45.1 / 34.5 | 74 / 74 | 0 | 3.3098 | 4.031 | 4.597 | 240.98 | 0 |
| `density_8_scale2` | 981 / 968 | 158.6 / 170.9 | 81.5 / 83.6 | 58.8 / 33.5 | 74 / 74 | 0 | 3.4431 | 4.189 | 4.559 | 231.54 | 0 |

- **A cold run compiled as many pipelines as the warm runs** of its configuration, all of them before the
  measured interval, and none inside it. `--clear-shader-cache` therefore did not reproduce a first start with
  an empty driver cache (as in entry 1, section 6); what a player's first launch costs stays unverified.
- The longest cold start-up values (first frame 104.5 ms of `quality_low`, worst warm-up frame 88.0 ms of
  `density_0p5_scale2`) lie before the measured interval. The race runs have no warm-up: they measure from
  scenario time 0, so the start of race 1 is inside their numbers (section 11).

## 10. The scene budgets

R8 applies `docs/PERFORMANCE_BUDGETS.md` sections 5.2 and 6. The Phase 01 value of a row is the largest value that
any warm run at the budget density recorded (the three runs at render scale 1.0 and the three at 2.0 for the
counts, the three at 1.0 for the memory rows): **confirmed** when it is at or above the Phase 00 budget of
section 5.2, **refined** when it is below; either way it is the counted value of the Phase 01 corridor. The
dated section 8 of `docs/PERFORMANCE_BUDGETS.md` records the outcome with the Phase 00 values kept.

### 10.1 Confirmed or refined

| Quantity | Path in the result | Phase 00 budget, section 5.2 (kept) | Phase 01 value: largest of the warm runs at density 4 | Outcome | Representative composition: density 1 | Representative as a share of the Phase 01 value | Changes with `--density` in the Phase 01 sweep |
|---|---|---|---|---|---|---|---|
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 397 | 267 | refined | 264 | 99 % | yes |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 414 | 285 | refined | 277 | 97 % | yes |
| Primitives in a frame: mean of a run | `render_counts.primitives.mean` | 209,811 | 116,552 | refined | 60,582 | 52 % | yes |
| Primitives in a frame: highest snapshot | `render_counts.primitives.max` | 236,420 | 135,392 | refined | 68,500 | 51 % | yes |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 1,887 | 346 | refined | 343 | 99 % | yes |
| Distinct materials | `composition.distinct_materials` | 38 | 55 | confirmed; first measured budget | 55 | 100 % | no |
| Mesh surfaces | `composition.mesh_surfaces` | 3,020 | 268 | refined | 268 | 100 % | no |
| Texture memory, bytes | `memory.texture_bytes.max` | 330,371,072 (315.1 MiB) | 310,738,944 (296.3 MiB) | refined; first measured budget | 310,738,944 (296.3 MiB) | 100 % | no |
| Video memory, bytes | `memory.video_bytes.max` | 377,622,528 (360.1 MiB) | 394,166,272 (375.9 MiB) | confirmed | 394,166,272 (375.9 MiB) | 100 % | yes |
| Lights | `composition.lights` | 1 | 1 | confirmed; first measured budget | 1 | 100 % | no |
| Shadow-casting lights | `composition.shadow_casting_lights` | 1 | 1 | confirmed; first measured budget | 1 | 100 % | no |
| Particle emitters | `composition.particle_emitters` | 9 | 10 | confirmed; first measured budget | 10 | 100 % | no |
| Particles: sum of the emitter amounts | `composition.particle_count` | 352 | 376 | confirmed; first measured budget | 376 | 100 % | no |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 3,241 | 482 | refined | 482 | 100 % | no |
| Collision shapes | `colliders.collision_shapes` | 159 | 12 | refined; first measured budget | 12 | 100 % | no |
| Physics bodies | `colliders.physics_bodies` | 13 | 4 | refined; first measured budget | 4 | 100 % | no |

- **Result files:** `EV/bench/density_4_scale1_warm1.json` to `_warm3.json` and `density_4_scale2_warm1.json` to
  `_warm3.json` (the memory rows from the three at render scale 1.0); the representative composition:
  `EV/bench/baseline_warm1.json` to `_warm3.json`. All are listed in `EV/bench/INDEX.md`.
- **"First measured budget"** marks the rows that the Phase 00 sweep did not vary. The Phase 01 sweep did not
  vary them either (last column "no"), so each value is "this many were present in every run that stayed
  inside the share": **no capacity was established for them**, and "100 %" does not mean that a limit was
  reached. A second light, more emitters, more materials or a texture need a new measurement by the same
  method before they are inside a budget (KI-058 for textures).
- Mesh surfaces and nodes, which changed with density on the greybox corridor, do not change on this corridor:
  its scenery is placed as instances in chunks whose number does not depend on `--density`.
- The refined counts are lower than the Phase 00 ones because this corridor draws its scenery with fewer and
  larger instanced chunks (343 objects in a frame at density 1, against 683 on the greybox corridor); they are
  the counted values of the Phase 01 corridor, not a tightening chosen by hand.

### 10.2 Memory by render scale

| Path in the result | Density 4 at render scale 1.0: the budget | Density 4 at render scale 2.0: the proxy, not a budget | Density 1 at render scale 1.0 | Density 1 at render scale 2.0 |
|---|---|---|---|---|
| `memory.video_bytes.max` | 394,166,272 (375.9 MiB) | 1,182,613,504 (1127.8 MiB) | 394,166,272 (375.9 MiB) | 1,182,613,504 (1127.8 MiB) |
| `memory.texture_bytes.max` | 310,738,944 (296.3 MiB) | 1,028,669,440 (981.0 MiB) | 310,738,944 (296.3 MiB) | 1,028,669,440 (981.0 MiB) |
| `memory.buffer_bytes.max` | 30,663,108 (29.2 MiB) | 101,165,508 (96.5 MiB) | 30,453,828 (29.0 MiB) | 100,956,228 (96.3 MiB) |

Video memory is what the engine reports, not what the driver holds. Static memory is no budget row: the release
build reports 0 for it (KI-027).

### 10.3 The budget file and the comparison tool

`resources/benchmark/budget_phase01_stress_corridor.json` holds the unreserved share in force (4.165 ms) as the
limit of `frame_time_ms.p99` and the 16 Phase 01 values of section 10.1, marked provisional; the suite
`tests/benchmark/test_bench_budget_phase01.gd` checks its form, and `check_runs.gd` checks that each limit
equals the value of the runs (`BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 provisional=true`, the log
section 7.2). The Phase 00 file stays unchanged.

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 3 | none |
| `density_4_scale1` warm runs | `budget_phase01_stress_corridor.json` | 3 | 3 | none |
| `density_4_scale2` warm runs (render scale 2.0) | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.texture_bytes.max`, `memory.video_bytes.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |

The three runs at render scale 2.0 breach the two memory limits and no other, as intended: the file applies to
render scale 1.0. The comparison tool on the second warm `baseline` run (the log section 7.3), exit status 0:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json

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

Against `budget_09_reference_targets.json` the same run gives `BENCH_BUDGET_OK limits=2 breaches=0`, exit status
0 (mean FPS 613.49 against at least 120; 1 % low 346.78 FPS against at least 90): inside both numbers, for this
corridor on this PC and build. A headroom of 0 marks a quantity that the sweep did not vary, or the memory that
the representative composition shares with density 4.

## 11. A full race and five consecutive races

R10: `races` on the release build (one cold run, three warm runs) and `races_debug` on the debug build (the
same), each with `--warmup=0 --duration=330`. The measured interval begins at scenario time 0, so race 1 is
measured from its countdown. A race of four lasts 3794 ticks (63.23 s) and starts again in place: races 1 to 5
are complete in every run, and race 6 begins at about 316.26 s and is cut by the end of the interval. Per race
the recorder keeps its frames, its first frame, the longest frame that begins inside its first 1.0 s, and the
largest and the last snapshot of static memory, video memory, nodes and objects (`docs/BENCHMARKING.md` section
16.11). The whole-run statistics include the start-up of the scene and stand in these tables only.

### 11.1 Release build, warm runs

| Run | Frames | Measured s | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Pipeline compilations inside the measured interval | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 211374 | 330.000 | 6 | 5 | 1.5612 | 2.537 | 26.919 | 0 | 0 | 0 | 986 | 50.982 | 1 |
| `races_warm2` | 211649 | 330.001 | 6 | 5 | 1.5592 | 2.517 | 28.926 | 0 | 0 | 0 | 980 | 51.759 | 1 |
| `races_warm3` | 212218 | 330.001 | 6 | 5 | 1.5550 | 2.514 | 39.422 | 1 | 0 | 0 | 981 | 51.053 | 1 |

| Run | Race | Begun at s | Measured from its start | Complete | Frames | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | First frame ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 | 0.000 | yes | yes | 40347 | 1.5678 | 2.560 | 26.919 | 0 | 0 | 5.962 | 26.919 | 375.4 | 482 | 2631 |
| `races_warm1` | 2 | 63.255 | yes | yes | 40672 | 1.5551 | 2.518 | 6.367 | 0 | 0 | 6.367 | 6.367 | 375.5 | 482 | 2631 |
| `races_warm1` | 3 | 126.504 | yes | yes | 40682 | 1.5548 | 2.512 | 5.392 | 0 | 0 | 4.851 | 4.851 | 375.5 | 482 | 2631 |
| `races_warm1` | 4 | 189.755 | yes | yes | 40707 | 1.5538 | 2.485 | 5.795 | 0 | 0 | 5.795 | 5.795 | 375.5 | 482 | 2631 |
| `races_warm1` | 5 | 253.005 | yes | yes | 40414 | 1.5651 | 2.577 | 5.200 | 0 | 0 | 5.200 | 5.200 | 375.5 | 482 | 2631 |
| `races_warm1` | 6 | 316.257 | yes | no | 8552 | 1.6070 | 2.679 | 6.169 | 0 | 0 | 5.420 | 5.420 | 375.5 | 482 | 2631 |
| `races_warm2` | 1 | 0.000 | yes | yes | 40613 | 1.5575 | 2.510 | 28.926 | 0 | 0 | 5.949 | 28.926 | 375.4 | 482 | 2631 |
| `races_warm2` | 2 | 63.253 | yes | yes | 40515 | 1.5611 | 2.545 | 5.877 | 0 | 0 | 5.877 | 5.877 | 375.5 | 482 | 2631 |
| `races_warm2` | 3 | 126.503 | yes | yes | 40696 | 1.5542 | 2.508 | 5.264 | 0 | 0 | 5.264 | 5.264 | 375.5 | 482 | 2631 |
| `races_warm2` | 4 | 189.754 | yes | yes | 40745 | 1.5524 | 2.510 | 4.986 | 0 | 0 | 4.986 | 4.986 | 375.5 | 482 | 2631 |
| `races_warm2` | 5 | 253.005 | yes | yes | 40537 | 1.5603 | 2.499 | 5.711 | 0 | 0 | 5.711 | 5.711 | 375.5 | 482 | 2631 |
| `races_warm2` | 6 | 316.256 | yes | no | 8543 | 1.6090 | 2.663 | 6.981 | 0 | 0 | 5.662 | 5.662 | 375.5 | 482 | 2631 |
| `races_warm3` | 1 | 0.000 | yes | yes | 40568 | 1.5592 | 2.534 | 39.422 | 1 | 0 | 5.253 | 39.422 | 375.4 | 482 | 2631 |
| `races_warm3` | 2 | 63.254 | yes | yes | 40916 | 1.5459 | 2.459 | 6.483 | 0 | 0 | 6.483 | 6.483 | 375.5 | 482 | 2631 |
| `races_warm3` | 3 | 126.504 | yes | yes | 40643 | 1.5563 | 2.515 | 5.869 | 0 | 0 | 5.869 | 5.869 | 375.5 | 482 | 2631 |
| `races_warm3` | 4 | 189.755 | yes | yes | 40344 | 1.5678 | 2.579 | 5.751 | 0 | 0 | 5.751 | 5.751 | 375.5 | 482 | 2631 |
| `races_warm3` | 5 | 253.005 | yes | yes | 41113 | 1.5385 | 2.493 | 5.096 | 0 | 0 | 5.096 | 5.096 | 375.5 | 482 | 2631 |
| `races_warm3` | 6 | 316.256 | yes | no | 8634 | 1.5920 | 2.460 | 5.782 | 0 | 0 | 5.782 | 5.782 | 375.5 | 482 | 2631 |

| Run | First and last complete race | Video memory growth: largest / last snapshot, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Static memory growth: largest / last snapshot, bytes | Within 10 nodes |
|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |
| `races_warm2` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |
| `races_warm3` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |

- **The full race (race 1, from its countdown to the frame before race 2):** frame mean 1.5575 to 1.5678 ms
  and p99 2.510 to 2.560 ms in the three warm runs; its longest frame lies in its first second each time
  (26.919, 28.926 and 39.422 ms).
- **Hitches:** one frame over 33 ms in the four release runs (39.422 ms, `races_warm3`, inside the first 1.0 s
  of race 1); none over 50 ms; none in races 2 to 6 of any run.
- **Start stall:** the scene became ready 980 to 986 ms after the start of the process, its first frame took
  50.982 to 51.759 ms (outside the measured interval), and the longest frame of race 1's first second took
  26.919 to 39.422 ms (KI-043).
- **Restart stalls:** races 2 to 6 start again in place. Their first frame took 4.851 to 6.483 ms, and it was
  the longest frame of their first second in every warm run; no restart is a hitch.
- **Memory per race (release):** video memory 375.4 MiB in race 1 and 375.5 MiB from race 2 on (+131,072 bytes,
  once); nodes 482 and objects 2631 in every race: no growth from race 1 to race 5. Static memory reads 0
  (KI-027).

### 11.2 Release build, cold run

| Run | Frames | Measured s | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Pipeline compilations inside the measured interval | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 211533 | 330.001 | 6 | 5 | 1.5600 | 2.524 | 28.200 | 0 | 0 | 0 | 982 | 50.921 | 1 |

| Run | Race | Begun at s | Measured from its start | Complete | Frames | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | First frame ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | yes | 40667 | 1.5554 | 2.476 | 28.200 | 0 | 0 | 6.343 | 28.200 | 375.4 | 482 | 2631 |
| `races_cold1` | 2 | 63.253 | yes | yes | 40520 | 1.5610 | 2.527 | 5.926 | 0 | 0 | 5.926 | 5.926 | 375.5 | 482 | 2631 |
| `races_cold1` | 3 | 126.504 | yes | yes | 40619 | 1.5572 | 2.515 | 5.779 | 0 | 0 | 5.779 | 5.779 | 375.5 | 482 | 2631 |
| `races_cold1` | 4 | 189.755 | yes | yes | 40547 | 1.5599 | 2.544 | 5.906 | 0 | 0 | 5.906 | 5.906 | 375.5 | 482 | 2631 |
| `races_cold1` | 5 | 253.005 | yes | yes | 40602 | 1.5578 | 2.571 | 6.748 | 0 | 0 | 5.372 | 5.372 | 375.5 | 482 | 2631 |
| `races_cold1` | 6 | 316.255 | yes | no | 8578 | 1.6024 | 2.560 | 4.938 | 0 | 0 | 4.938 | 4.938 | 375.5 | 482 | 2631 |

| Run | First and last complete race | Video memory growth: largest / last snapshot, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Static memory growth: largest / last snapshot, bytes | Within 10 nodes |
|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Snapshots | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | The recorder's own storage, replayed: growth from race 1, bytes | Not explained by the recorder, bytes | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 | yes | 38315 | 253 | 151,572,905 | 151,572,905 | 0 | 0 | 0 | 375.4 | 482 | 2631 |
| `races_debug_warm1` | 2 | yes | 38432 | 253 | 152,949,441 | 152,949,441 | 1,376,536 | 1,363,268 | 13,268 | 375.5 | 482 | 2631 |
| `races_debug_warm1` | 3 | yes | 37547 | 253 | 154,176,865 | 154,176,865 | 2,603,960 | 2,590,008 | 13,952 | 375.5 | 482 | 2631 |
| `races_debug_warm1` | 4 | yes | 38426 | 253 | 155,836,621 | 155,836,621 | 4,263,716 | 4,249,064 | 14,652 | 375.5 | 482 | 2631 |
| `races_debug_warm1` | 5 | yes | 38381 | 253 | 156,018,501 | 156,018,501 | 4,445,596 | 4,430,300 | 15,296 | 375.5 | 482 | 2631 |
| `races_debug_warm1` | 6 | no | 8165 | 56 | 156,019,481 | 156,019,233 | 4,446,328 | 4,430,300 | 16,028 | 375.5 | 482 | 2631 |
| `races_debug_warm2` | 1 | yes | 38294 | 253 | 151,572,905 | 151,572,905 | 0 | 0 | 0 | 375.4 | 482 | 2631 |
| `races_debug_warm2` | 2 | yes | 38279 | 253 | 152,949,441 | 152,949,441 | 1,376,536 | 1,363,268 | 13,268 | 375.5 | 482 | 2631 |
| `races_debug_warm2` | 3 | yes | 38392 | 253 | 154,176,865 | 154,176,865 | 2,603,960 | 2,590,008 | 13,952 | 375.5 | 482 | 2631 |
| `races_debug_warm2` | 4 | yes | 37045 | 253 | 155,836,621 | 155,836,621 | 4,263,716 | 4,249,064 | 14,652 | 375.5 | 482 | 2631 |
| `races_debug_warm2` | 5 | yes | 38239 | 253 | 156,018,501 | 156,018,501 | 4,445,596 | 4,430,300 | 15,296 | 375.5 | 482 | 2631 |
| `races_debug_warm2` | 6 | no | 8085 | 56 | 156,019,481 | 156,019,233 | 4,446,328 | 4,430,300 | 16,028 | 375.5 | 482 | 2631 |
| `races_debug_warm3` | 1 | yes | 38483 | 253 | 151,572,905 | 151,572,905 | 0 | 0 | 0 | 375.4 | 482 | 2631 |
| `races_debug_warm3` | 2 | yes | 38595 | 253 | 152,949,441 | 152,949,441 | 1,376,536 | 1,363,268 | 13,268 | 375.5 | 482 | 2631 |
| `races_debug_warm3` | 3 | yes | 38274 | 253 | 154,176,865 | 154,176,865 | 2,603,960 | 2,590,008 | 13,952 | 375.5 | 482 | 2631 |
| `races_debug_warm3` | 4 | yes | 38241 | 253 | 155,836,621 | 155,836,621 | 4,263,716 | 4,249,064 | 14,652 | 375.5 | 482 | 2631 |
| `races_debug_warm3` | 5 | yes | 38514 | 253 | 156,018,501 | 156,018,501 | 4,445,596 | 4,430,300 | 15,296 | 375.5 | 482 | 2631 |
| `races_debug_warm3` | 6 | no | 8136 | 56 | 156,019,481 | 156,019,233 | 4,446,328 | 4,430,300 | 16,028 | 375.5 | 482 | 2631 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | The recorder's own storage, replayed, bytes | Not explained by the recorder, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes |
|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |
| `races_debug_warm2` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |
| `races_debug_warm3` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |

- **The recorded growth is beyond the tolerance**: the static memory of the engine allocator grows by 4,445,596
  bytes from race 1 to race 5, 251,292 bytes beyond the 4 MiB of `docs/BENCHMARKING.md` section 16.5, in the
  same steps in all four runs, and then stays flat in race 6. Nodes and objects do not grow.
- **What grows is mostly the instrument.** The recorder keeps every frame sample of the measured interval (24
  bytes per frame) and one value of 14 series per 0.25 s snapshot, so its own storage grows with the run. The
  control experiment of the log (section 5; `EV/instrument_memory_replay.gd`, result
  `EV/memory_replay/instrument_memory_replay.json`) appends exactly those elements, race by race, and reads the
  monitor where the recorder reads it: its growth is 4,430,300 bytes, in the same steps. **15,296 bytes are not
  explained by the recorder** (13,268 at the first restart, then 644 to 700 bytes per race), inside the
  tolerance.
- By R10 the recorded growth is not excused: it is recorded as a **defect of the instrument (KI-061)**, whose
  per-race memory record includes its own sample storage. The replay ran on the editor binary, a debug build of
  the same engine version, not on the exported debug template; the growth of the corridor without the
  instrument is therefore an estimate (15,296 bytes), and a direct measurement is the follow-up of KI-061.

### 11.4 Debug build, cold run: memory per race (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Snapshots | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | The recorder's own storage, replayed: growth from race 1, bytes | Not explained by the recorder, bytes | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 38304 | 253 | 151,572,905 | 151,572,905 | 0 | 0 | 0 | 375.4 | 482 | 2631 |
| `races_debug_cold1` | 2 | yes | 38359 | 253 | 152,949,441 | 152,949,441 | 1,376,536 | 1,363,268 | 13,268 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 3 | yes | 38500 | 253 | 154,176,865 | 154,176,865 | 2,603,960 | 2,590,008 | 13,952 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 4 | yes | 38333 | 253 | 155,836,621 | 155,836,621 | 4,263,716 | 4,249,064 | 14,652 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 5 | yes | 38456 | 253 | 156,018,501 | 156,018,501 | 4,445,596 | 4,430,300 | 15,296 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 6 | no | 8129 | 56 | 156,019,481 | 156,019,233 | 4,446,328 | 4,430,300 | 16,028 | 375.5 | 482 | 2631 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | The recorder's own storage, replayed, bytes | Not explained by the recorder, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes |
|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |

### 11.5 Every run with a frame over 33 ms

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_warm3` | release | 1 | 0 | 39.422 | 1 | yes |
| `races_debug_cold1` | debug | 1 | 0 | 36.508 | 1 | yes |

Both lie in the first second of the first race of a process, where the scene has just been created (KI-043);
their cause was not measured. The preflight runs are not measurements and are not listed.

## 12. The moving-hazard check of the instrument

| Simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| simulation off (kinematic stand-in) | 8 | 0.000001–0.000015 | yes |
| simulation on, 0 | 71 | 0.000000–0.000015 | yes |
| simulation on, 1 | 9 | 0.166661–0.166674 | no |

The check compares the drawn train with the race state at the end of the measured interval. In the nine runs
that step one tick after the interval (`simulation.ticks_after_interval` 1), `BenchStressCorridor.on_measure_end`
calls `finish_interval()`, which steps that tick, before it measures, so the drawn train is compared with a state
one tick ahead: the train moves 600 m in 60 s, 0.1667 m per tick at 60 ticks per second. The error is the
instrument's order of operations, not a drawing error; the runs without the extra tick are within 0.000015 m.
Recorded as KI-062. The harness was not changed after the builds were exported, so all runs used the same code.

## 13. Entry 2 against entry 1

R11: the medians of both entries on the exported release build (entry 1: `EV1/bench_exported/`, the greybox
corridor; entry 2: the stress corridor), generated by `check_runs.gd`.

| Configuration: entry 2 / entry 1 | Quantity | Entry 1: greybox corridor | Entry 2: stress corridor | Entry 2 minus entry 1 (medians) |
|---|---|---|---|---|
| `baseline` / `exported_high` | p99 ms | 1.874 (1.840–1.888) | 2.562 (2.497–2.599) | +0.688 |
| `baseline` / `exported_high` | Frame mean ms | 1.3914 (1.3708–1.4086) | 1.6300 (1.6100–1.6350) | +0.2386 |
| `baseline` / `exported_high` | Render GPU ms | 0.8280 (0.8205–0.8321) | 0.8864 (0.8816–0.8898) | +0.0584 |
| `baseline` / `exported_high` | 1 % low FPS | 483.30 (474.48–488.84) | 346.78 (333.56–365.10) | -136.52 |
| `baseline` / `exported_high` | Render CPU ms | 0.4612 (0.4559–0.4645) | 0.4637 (0.4583–0.4667) | +0.0025 |
| `baseline` / `exported_high` | Draw calls | 308 (307–308) | 264 (264–264) | -44 |
| `baseline` / `exported_high` | Primitives | 58873 (58872–58874) | 60582 (60582–60582) | +1709 |
| `baseline` / `exported_high` | Objects in frame | 683 (683–683) | 343 (343–343) | -340 |
| `baseline` / `exported_high` | Nodes | 1225 (1225–1225) | 482 (482–482) | -743 |
| `baseline` / `exported_high` | Video memory MiB | 360.1 (360.1–360.1) | 375.9 (375.9–375.9) | +15.8 |
| `density_1_scale2` / `exported_proxy_scale2` | p99 ms | 3.903 (3.903–3.916) | 3.942 (3.920–3.958) | +0.039 |
| `density_1_scale2` / `exported_proxy_scale2` | Frame mean ms | 3.1304 (3.1281–3.1455) | 3.1973 (3.1887–3.1978) | +0.0669 |
| `density_1_scale2` / `exported_proxy_scale2` | Render GPU ms | 2.6812 (2.6778–2.6952) | 2.7282 (2.7217–2.7301) | +0.0470 |
| `density_4_scale1` / `exported_density_4_scale1` | p99 ms | 2.199 (2.175–2.220) | 2.575 (2.561–3.123) | +0.376 |
| `density_4_scale1` / `exported_density_4_scale1` | Frame mean ms | 1.6852 (1.6789–1.6874) | 1.6374 (1.6254–1.7196) | -0.0478 |
| `density_4_scale1` / `exported_density_4_scale1` | Render GPU ms | 0.9066 (0.8990–0.9128) | 0.9563 (0.9550–0.9570) | +0.0497 |
| `density_4_scale2` / `exported_density_4_scale2` | p99 ms | 4.073 (4.047–4.078) | 4.082 (4.000–4.091) | +0.009 |
| `density_4_scale2` / `exported_density_4_scale2` | Frame mean ms | 3.3003 (3.2789–3.3213) | 3.3356 (3.3206–3.3404) | +0.0353 |
| `density_4_scale2` / `exported_density_4_scale2` | Render GPU ms | 2.8446 (2.8268–2.8614) | 2.8574 (2.8407–2.8594) | +0.0128 |
| `density_8_scale2` / `exported_density_8_scale2` | p99 ms | 4.300 (4.254–4.300) | 4.167 (4.136–4.199) | -0.133 |
| `density_8_scale2` / `exported_density_8_scale2` | Frame mean ms | 3.5094 (3.4977–3.5410) | 3.4555 (3.4431–3.4656) | -0.0539 |
| `density_8_scale2` / `exported_density_8_scale2` | Render GPU ms | 3.0475 (3.0403–3.0571) | 2.9705 (2.9600–2.9820) | -0.0770 |

The comparison tool compared the second warm run of each side, the run fixed by R11 before the runs (the log
section 7.4; both exit status 0):

- `EV1/bench_exported/exported_high_warm2.json` against `EV/bench/baseline_warm2.json`:
  `BENCH_COMPARE_OK metrics=31 condition_differences=2`. Both are release builds of the official 4.8.stable
  template on the same machine with the same conditions; the two differences it names are the preset and the
  composition hash. **Every difference of this comparison, and of the table above, comes from the changed
  scene** (and from the drift between sessions two days apart, which one run per side cannot separate).
- `EV1/bench/quality_high_warm2.json` (entry 1's editor binary) against the same run:
  `condition_differences=4`: the engine flavour (`4.8-stable (steam)` to `(official)`), the build (`debug` to
  `release`), the preset and the hash. Here **scene and build both differ.**

What comes from the scene: the stress corridor holds four rigged racers with the simulation, the HUD shell and
effects where the greybox corridor had four capsules and no HUD, and it draws its scenery in fewer instanced
chunks. Its p99 is 0.688 ms higher and its mean 0.2386 ms higher in the medians at density 1, about what the
reserved items cost here (0.962 ms of p99, section 5.3); it has fewer draw calls (-44), objects (-340), nodes
(-743) and colliders (12 shapes and 4 bodies against 159 and 13), and 15.8 MiB more video memory. Under the
proxy the two corridors are within 0.039 ms (density 1) and 0.009 ms (density 4) of p99; at density 8 the
stress corridor is 0.133 ms faster.

What comes from the build, read from the two comparisons (one run each): on the greybox scene the editor-binary
run had a p99 of 2.128 ms where the release run had 1.888 ms, and 0.5081 against 0.4645 ms of render CPU time;
its static memory read 137,133,380 bytes where every release build reads 0 (KI-027), so the -100 % of static
memory in the second comparison is the build, not the scene. No conclusion of this entry rests on an
editor-binary number; entry 1 section 11 compares the two builds on one scene.

## 14. Open issues

Lists, not tables: every table of this entry is a table of `EV/tables.md`.

1. **The margin that decides the budget density is narrow again** (KI-029). Under the proxy density 4 stays
   inside by 0.083 ms and density 8 exceeds by 0.002 ms; the three runs at density 8 spread from 4.136 to
   4.199 ms, on both sides of the limit. A repeat could move the budget density. The rule was applied as
   written; the budgets stay provisional, and the next derivation (with the final athletes and production
   content) uses more warm runs at the deciding points. A budget is never raised without a measurement.
2. **The per-race memory record holds the instrument's own storage** (KI-061; section 11.3). The recorded
   growth of 4,445,596 bytes is beyond the 4 MiB tolerance; 4,430,300 bytes of it are the recorder's sample
   storage by the replay. Proposed follow-up: the recorder pre-sizes or excludes its own buffers in the
   per-race memory record, and `races_debug` is run again on a newly exported debug build.
3. **The hazard check measures one tick ahead in some runs** (KI-062; section 12). Proposed follow-up: measure
   the error before `finish_interval()` steps the extra tick, with a test of a run that steps one; the same
   follow-up can change the text of `network.status`, which still names Phase 00 (section 4.1).
4. **One frame of 39.422 ms (release) and one of 36.508 ms (debug)** lie in the first second of the first race of
   a process (section 11.5; KI-043). No restart has a long frame. Why the first frames of a newly created scene
   are long is not measured; the warm-up of the scene change (Phase 09) is the designed place to absorb them.
5. **No RAM figure in a release build** (KI-027). The debug build is the labelled memory source, and its record
   holds the instrument's storage (item 2).
6. **The rows that no sweep varied have no capacity** (section 10.1): materials, mesh surfaces, texture memory,
   lights, shadow-casting lights, emitters, particles, nodes and colliders are budgeted at what was present, and
   the representative composition has no headroom in twelve of the seventeen limits of the budget file. Any
   added material, light, emitter, texture or node needs a measurement by the same method before it is inside
   a budget (KI-058 for textures).
7. **The HUD shell costs as much p99 as the four racers** (+0.431 ms, section 5.3), on the CPU side (+0.0587 ms
   of render CPU time, no render GPU time). It is measured again when the HUD gets its final art (Phase 09).

## 15. Unverified, blocked, or not applicable yet

- **The game meeting the 120 FPS target of 09** (8.33 ms, 1 % low of at least 90 FPS) on the reference PC:
  **not claimed**. The prototype corridor stays inside both numbers on the reference PC with the release build
  (section 4.2, R9 (3)); the finished game has athletes, FLOW, audio, card effects, networking and production
  art that this corridor does not have.
- **Lower-spec configuration** (stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS): **unverified, external,
  BLOCKED** (KI-003). The `low` profile on the reference PC (p99 2.152 ms, section 6) and render scale 2.0
  (section 7) are labelled proxies, not lower-spec hardware.
- **Representative midrange PC:** **open, BLOCKED** (KI-004; D-025 names the hardware classes as an
  assumption, and no such machine exists).
- **Platform GPU and CPU profilers and the interactive Godot profiler:** **BLOCKED** (KI-006). The console flag
  `--gpu-profile` was not run by this task; every value is the engine's own monitor or render time.
- **Network rates:** **not applicable yet** (Phase 05).
- **Championship scenario:** **not applicable yet** (Phase 06; KI-023).
- **Load stalls of the application's scene changes:** **not measurable yet.** The corridor is built once per
  process and its races restart in place; the start and restart stalls of section 11 are those of this
  benchmark scene. Background loading, warm-up and the loading screen are Phase 09 (KI-023).
- **RAM of the process in a release build:** **unverified** (KI-027).
- **The memory growth of the corridor without the instrument:** **unverified**: estimated at 15,296 bytes from
  race 1 to race 5 by a replay on the editor binary (section 11.3; KI-061).
- **The unmeasured part of the reserved share** (3.203 ms for audio, card effects, networking and the final
  athletes): **unverified assumption** (A-053). Phases 05, 07 and 09 measure those items.
- **A player's first launch with an empty driver cache:** **unverified** (section 9).
- **Other load on the machine during the runs:** **unverified.** A worker cannot see other processes; every run
  had the focus and no run overlapped another.
- **Whether `high` is the "visually faithful recommended preset" of 09:** **unverified** (the visual gates of
  Phase 08).
- **Export through `tools/dev/export`:** **not run** (KI-030); the engine command of A-042 was used.
- **The units of the render-time values and of the primitives monitor:** **unverified** (KI-025; entry 1 open
  issue 12).
- **Independent review of this entry:** **not done yet**: the review of task `01-performance-baseline` and the
  Phase 01 gate.

_Note of 2026-12-26, added by task `02-phase02-performance` (KI-063); the entry above is not rewritten and no
number, table or conclusion of it changes. Two of its statements are wrong. (1) Section 1 ("How to read a
cell") says that the rows of sections 11.5 and 12 name their build; the rows of section 12 do not. Its 88
result files with the train drawn are 84 of the exported release build and 4 of the exported debug build,
pooled. By build (read from the result files of `EV/bench/` and `EV/bench_debug/`, the keys
`simulation.ticks_after_interval` and `simulation.hazard_visual_error_m`;
`development/autonomy/evidence/02-phase02-performance/COMMANDS.md` section 16): release build, simulation off,
8 runs; release build, simulation on, 0 ticks after the interval, 71 runs; release build, simulation on, 1 tick,
5 runs (`density_0p5_scale2_cold1`, `races_cold1`, `races_warm1` to `_warm3`); debug build, simulation on, 1
tick, 4 runs (`races_debug_cold1`, `races_debug_warm1` to `_warm3`). The nine runs that read 0.166661 to
0.166674 m are therefore 5 release and 4 debug runs. (2) Section 14 item 6 says that the representative
composition "has no headroom in twelve of the seventeen limits of the budget file"; the comparison of section
10.3 shows **eleven** limits with headroom 0 and six above 0. Entry 3 splits the same check by build (its
section 12), with the order of the check fixed (KI-062)._

---
