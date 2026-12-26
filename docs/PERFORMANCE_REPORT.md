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

# Entry 3 (2026-12-26): Phase 02 performance of the stress corridor with FLOW on the exported release build

_Dated note (2026-12-26, task `02-phase02-performance-fix1-2`): a third repair campaign measured every configuration
of this entry again on new builds. Its numbers and its verdict stand in the **entry 3 addendum** at the end of this
file and replace those of this entry where they differ: gate G6 is not passed there either (by R19 item 3), and the
breach of R9 item 3 of section 4.6 below is not seen there._

## 1. Scope of this entry

- **Date and commit.** Measured and written on 2026-12-26 by task `02-phase02-performance-fix1-1`, the repair of
  task `02-phase02-performance` after its independent review (`development/autonomy/reviews/REV-02-phase02-performance-1.json`,
  findings REV-02-PERF-1 to -5), for gate criterion G6 of the plan. `git rev-parse HEAD` gave
  `0f4f098661e720d166e7da1e10c9f52aaa86adb9` during all runs and while this entry was written. **The working tree
  also held the uncommitted files of both tasks.** During all runs: the additions of task `02-phase02-performance`
  to the benchmark harness (`scripts/benchmark/`: `benchmark.gd`, `bench_args.gd`, `bench_census.gd`,
  `bench_corridor.gd`, `bench_index.gd`, `bench_preset.gd`, `bench_recorder.gd`, `bench_result.gd`,
  `bench_stress_actors.gd`, `bench_stress_corridor.gd`, `bench_stress_race.gd`), the data of the FLOW corridor
  (`resources/benchmark/preset_stress_flow.tres` and `stress_flow_race.tres`,
  `resources/maps/stress_corridor_opportunities.tres`, `resources/maps/stress_scripts/stress_flow_0.tres` to
  `stress_flow_3.tres`, and `resources/maps/stress_corridor_course.tres`, which refers to the opportunities), their
  tools and suites under `tests/benchmark/`, `tests/flow/skill_run_pilot.gd` and the FLOW workloads of
  `tests/race/step_cost.gd`; and the changes of this repair, all made before the export of the builds measured
  here: the benchmark tunables `resources/benchmark/stress_flow_config.tres` and `stress_racer_effects.tres` (new),
  the FLOW race `stress_flow_race.tres` that names them, the field `effects` of `bench_stress_race.gd`, the record
  of the effects at their caps in `bench_stress_actors.gd`, the four scripts recorded again, the pilot mode
  `CHAIN_THROUGH` and the boost plan of `tests/flow/skill_run_pilot.gd`, the recorder
  `tests/benchmark/record_stress_flow_scripts.gd`, the suite `tests/benchmark/test_bench_flow_corridor.gd` (the log,
  sections 1 and 2), and the change of the FLOW effects of KI-071: `scripts/racers/racer_effects.gd` and
  `scripts/racers/racer_effects_model.gd`, with the check added to `tests/racers/test_racer_effects.gd` and the
  probe `tests/racers/probe_effects_cost.gd` (the log, section 11). Changed after the last rendered run: the
  evidence tools of EV, `resources/benchmark/budget_phase02_flow_additions.json` with its suite
  `tests/benchmark/test_bench_budget_phase02.gd`, this entry, section 9 of `docs/PERFORMANCE_BUDGETS.md`, and the
  updates of `docs/BENCHMARKING.md`, `docs/KNOWN_ISSUES.md`, `docs/TESTING_GUIDE.md` and
  `docs/DEVELOPMENT_STATUS.md`. The supervisor's own ledger files under `development/autonomy/` were modified as
  well. `project.godot` and `export_presets.cfg` did not differ from the commit. Both builds of this entry were
  exported after the last change of the harness, the game and their data and before the first measured run of
  their campaign; no script, scene or resource that the builds load changed after the export (the log, section
  13.0; rules R16 item 2 and R21 item 2).
- **This entry replaces two earlier versions of entry 3, neither of them committed.** The review found that the
  first campaign's FLOW effects never reached their caps (no spark or pip of tier 2 or 3 was drawn;
  REV-02-PERF-3), that its limit of voices at once came from 20 s runs only and was breached by its own race runs
  (REV-02-PERF-1), and that its verdict on the Phase 01 file rested on a rule written after the outcome it judged
  (REV-02-PERF-2). The repair changed the FLOW race of the corridor so that every effect reaches its cap, wrote its
  rules R16 to R20 before its export and its first run, and measured every configuration (the first repair
  campaign: gate blocked, KI-071). It then made the update of the FLOW effects cheaper (KI-071; section 3), wrote
  rule R21 before a new export, and measured every configuration again on new builds (**the second repair
  campaign**). **Every table and every number of sections 2 to 13 comes from the second repair campaign.** Section
  1.1 lists the headline numbers of the two earlier campaigns as superseded; their result files stay unchanged.
- **What was measured.** The stress corridor of the benchmark harness with FLOW (preset `stress_flow`;
  `docs/BENCHMARKING.md` section 16.13): every count of `stress_representative`, the corridor of entry 2 (tier A
  track kit with the moving hazard, tier B facades, overhead structures, banners, trees and the near crowd, tier C
  crowd cards and a skyline in two depth layers, four placeholder racers on a temporary rig (TD-039), the follow
  camera, the HUD of this commit and the capped effects of Phase 01), and the items of Phase 02. The four racers
  run the real `RaceSimulation` with FLOW at 60 ticks per second through `SimulationDriver`, on four recorded
  scripts that earn FLOW and use perfect actions, Powerstep chains up to charge 3, mini-turbos, boosts and an
  Overdrive at the 26 opportunities authored on the course. The FLOW race uses benchmark tunables kept under
  `resources/benchmark/` (section 4.3): a longer Powerstep chain gap, so that the dodges of the course chain, and
  faster effect clocks, so that every pool can fill; the caps of the effects and every other value are the shipped
  ones, and the game's own data (`resources/flow/flow_config.tres`, `assets/effects/racer_effects.tres`) is not
  changed. So the FLOW effects of task `02-flow-hud-feedback` are drawn at what the four racers can show at once,
  in every tier, inside the measured interval of every run with the effects on (rule R17, section 4.3): sparks and
  pips in three tiers, unlit pips, trails and accents, with the boost field of view and shake, callouts, speed
  lines and flash and offscreen markers. The cues of task `02-flow-audio-cues` play through the audio driver of the
  desktop. It is a performance prototype with temporary assets: no AI, no card effects, no networking, no final
  athletes, no production art. One machine, the reference PC (section 2). **Every gate number comes from the
  exported release build** (TD-020); the exported debug build ran one configuration, as the labelled memory source
  (KI-027). The editor binary ran the tools and `tests/race/step_cost.gd`, whose numbers stand in one table
  labelled "headless editor binary" (section 5.4).
- **The outcome: the performance gate of Phase 02 is recorded as blocked** (rule R20; section 4.6). With every
  FLOW effect at its cap, density 1 at render scale 2.0 (the GPU-load proxy) does not stay inside the unreserved
  share: median warm p99 4.221 ms against 4.165 ms, all three warm runs above it (R9 item 3). At render scale 1.0
  every point stays inside, and no Phase 01 quantity grew (R9 item 5, R19). Nothing was relaxed to pass: no limit,
  budget, target or count of the corridor changed.
- **What this entry does not say.** It does not say that the game meets a target of 09. Every statement below is
  limited to the prototype corridor, the reference PC and the build type that its table names. The lower-spec
  and midrange targets of 09 are unverified (section 15).
- **Runs.** 96 measured runs, each a process of its own: 92 on the exported release build (23 configurations,
  each with one cold run and three warm runs: the 19 of rule R4 that the sweeps of R7 called for, `races_d0p5` of
  rule R18 and the 3 of rule R19) and 4 on the exported debug build (`races_debug`: one cold run, three warm
  runs). Every run ended with exit status 0 and `valid=true` at its first attempt. No run failed, none was invalid,
  none was repeated, none was dropped (`RUN_INTEGRITY files=96 ... not_counted=0 log_result_lines=96/96
  log_commands=96/96`, the log section 14). Every result file is kept and indexed:
  `EV/bench2/INDEX.md` (92 files) and `EV/bench2_debug/INDEX.md` (4 files). Two preflight runs of 3 s
  (`EV/preflight2/`) checked both builds before the first measured run; six runs of a diagnostic build
  (`EV/diag_ki071/`, the log section 11.4) tested the change of KI-071 before the campaign. Neither are
  measurements of the plan, and they enter no table.
- **How to read a cell.** `median (min–max)` over the warm runs of one configuration; the median is taken by
  nearest rank, so it is always a measured run. Cold runs stand in tables of their own. Release and debug numbers
  stand in tables of their own, except the lists of facts that hold in both builds (the FLOW events, the end
  hashes, the effects at their caps and the cues, section 4) and two lists of instrument facts (sections 11.5 and
  12); their rows or titles name the build.

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_02.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry
of `development/autonomy/DECISIONS.md`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **EV** is
`development/autonomy/evidence/02-phase02-performance-fix1-1` (this repair); **EV3** is
`development/autonomy/evidence/02-phase02-performance` (the first campaign); **EV2** is
`development/autonomy/evidence/01-performance-baseline` (entry 2); **the log** is `EV/COMMANDS.md`; **R1** to
**R14** are the rules of `EV3/COMMANDS.md` section 7, written before the first campaign's export; **R16** to
**R20** are the rules of the log, section 3, written before the first repair campaign's export (R19 replaces R9
item 5 and R15 of the first campaign); **R21** is the rule of the log, section 12, written before this campaign's
export and its first measured run; **the tables** is `EV/tables2.md`, written by `EV/check_runs.gd` from the result
files. Every table of sections 2 to 13 is copied from it unchanged by `EV/compose_docs.gd`, and `check_runs.gd`
checks that every table row of this entry and of section 9 of `docs/PERFORMANCE_BUDGETS.md` is one of its rows
(`DOCUMENT_CHECK`, the log section 14). The **unreserved share** is 4.165 ms: one half of the 8.33 ms frame of 09
(A-041, confirmed by the measured cost of the reserved items in A-053 and again in section 5.3).

### 1.1 The earlier campaigns (superseded)

Kept for the record only; no number of them enters a table of this entry.

- **The first campaign** (`EV3/tables.md`; 116 runs on `builds/perf_phase02/perf_phase02.exe`): its FLOW race
  chained no Powerstep beyond charge 1 and ran the shipped effect clocks, so its FLOW effects drew at most 72 of
  the 96 sparks of tier 1, no spark or pip of tier 2 or 3 and 26 of the 80 accents. With that lighter stress it
  measured a `baseline` p99 of 3.000 ms, a cost of the FLOW effects of +0.307 ms of p99, a cost of the reserved
  items of 1.310 ms, a budget density of 4 (density 4 at render scale 2.0 inside by 0.034 ms), a limit of 4 voices
  at once that its own race runs exceeded (5), and five breaches of the Phase 01 file at density 4 that its rule R9
  item 5 did not account for and that R15, written after that count, did.
- **The first repair campaign** (`EV/tables.md`; 108 runs on `builds/perf_phase02_fix/perf_phase02_fix.exe` and 4
  on its debug build, the log sections 3 to 10; the code before the change of KI-071): every effect at its cap (R17), a `baseline` p99 of
  3.475 ms, a cost of the FLOW effects of +0.645 ms of p99 (+0.4429 ms of mean frame time), a cost of the reserved
  items of 1.783 ms, a budget density of 2 (density 2 at render scale 2.0 inside by 0.069 ms, density 4 above by
  0.037 ms: a breach of R9 item 3), and one breach of the Phase 01 file by a run at density 4 that R19 did not
  account for (the p99 of `density_4_scale1_warm2`, 4.305 ms). Its gate was recorded as blocked (KI-071). Its
  result files stay in `EV/bench/` and `EV/bench_debug/`.

## 2. Hardware and configuration

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, exported release build (92 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
| Godot version and build type, exported debug build (4 files) | 4.8-stable (official); build type `debug`; `OS.is_debug_build()` true; editor build false | the same four paths |
| Renderer and driver | forward_plus on d3d12, API 12_0 | `context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version` |
| Audio driver of the cues | WASAPI | `audio.driver` |
| Resolution | root viewport and window 1920x1080, windowed; 1280x720 in the 4 `res_720p` runs | `context.root_viewport_size`, `context.window_size`, `context.window_mode` |
| VSync and frame cap | VSync disabled; `Engine.max_fps` 0 (no cap) | `context.vsync_mode`, `context.max_fps` |
| Ticks per second | 60: engine physics and the race simulation (TD-041) | `context.physics_ticks_per_second`, `simulation.ticks_per_second` |
| Seed, warm-up, measured interval | 20261222; 5 s and 20 s; 0 s and 330 s in the 8 race runs | `context.seed`, `run.warmup_seconds`, `run.duration_seconds` |

- The record is the same in all 96 result files (`check_runs.gd` compares them: `same_machine_record=96/96`).
- **Renderer:** Forward+ on D3D12, the project configuration (TD-043). **Tick rate:** 60 ticks per second
  (TD-041).
- **The GPU is far above midrange** (TD-015); a frame time measured here says little about typical hardware.
  The CPU is a six-core part of 2017.
- Uncapped runs with VSync off are for comparison only (09); they are not shipping settings.
- Quality profile: `high` unless a table names another (provisional profiles, `docs/BENCHMARKING.md` section
  6.1); each result records its settings under `context.quality`.
- **The cues** play through WASAPI, the audio driver of the desktop, in every run with the cues on
  (`audio.driver`). What a person hears is not judged by this entry (KI-007).
- **The builds.** `builds/perf_phase02_fix2/perf_phase02_fix2.exe` (release) and
  `builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe` (debug) were exported from the `Windows Desktop`
  preset with the official 4.8.stable templates by the engine command of A-042 (`tools/dev/godot --headless
  --export-release "Windows Desktop" builds/perf_phase02_fix2/perf_phase02_fix2.exe`, and `--export-debug` for the
  debug build; the log section 13.0). The wrapper `tools/dev/export` was denied by the permission rules of the
  session (KI-030). Both builds are started with `tools/dev/run_build` through the boot hand-over (`--
  --run=benchmark`, TD-042), without an `override.cfg`. The folder `builds/` is not committed; every result file
  was copied into EV and compared with its source by SHA-256 (the log section 13.3).

## 3. Method

The method is `docs/BENCHMARKING.md`: definitions in section 3, the procedure in section 5, the aggregation rule
in section 5.5, the tools in section 9, exported builds in section 12, the stress corridor in section 16 and its
FLOW layers in section 16.13. In short:

- **One process per run**, started one after the other, never two at a time:
  `tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --run=benchmark --preset=stress_flow [<arguments of the configuration>] --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=<cold or warm> --label=<name> --out=results/<name>.json`.
  The cold run of a configuration adds `--clear-shader-cache` and comes before its three warm runs. The log quotes
  each of the 96 commands with its `BENCH_RESULT` line (section 13.1).
- **A 5 s warm-up outside every statistic, then 20 s measured**; the race runs measure 330 s from scenario time
  0 (section 11). Frame time is the difference of `Time.get_ticks_usec()` between consecutive process frames;
  percentiles by nearest rank; 1 % low FPS is 1000 / (mean of the slowest 1 % of the frame times in ms); hitches
  are frames above 33 ms and above 50 ms. Render CPU ms and render GPU ms are the measured render times of the
  root viewport; they overlap in time and are never added, to each other or to the frame time.
- **Rules written before the measurements.** R1 to R14 of the first campaign apply unless the repair's rules
  change them: build and conditions (R1), runs and aggregation (R2), the limit in force and what "stays inside"
  means: the median of the warm p99 frame times is at most the limit (R3), the configurations (R4), the
  recommended profile (R5), the reserved items (R6), the density sweep (R7), the quantities that Phase 02 adds
  (R8), regression and breach (R9), the races and KI-061 (R10), the simulation cost (R11), the comparisons (R12),
  the hardware statement (R13) and the moving-hazard check (R14). The repair's rules (the log, section 3), written
  before its first export and its first measured run: **R16** the campaign (new builds, every configuration
  measured again, files and order); **R17** every FLOW effect at its cap in every run with the effects on, or the
  campaign is repeated; **R18** the budgets of the quantities that Phase 02 adds from the warm runs at the budget
  density *including* full races at it (`races_d<bd>`); **R19** the Phase 01 quantities judged at density 4 with
  the additions measured at density 4 (replacing R9 item 5 and R15; the table of R9 item 5 is generated beside it
  unchanged); **R20** the gate. **R21** (the log, section 12), written after the change of KI-071 and before this
  campaign's export: because code of the game changed after the first repair campaign's export, both builds are
  exported again and every run is repeated (R16 item 2), into new folders (`bench2/`, `bench2_debug/`,
  `preflight2/`, `captures2/`), each run logged once in section 13 of the log; R1 to R20 apply unchanged; the
  Phase 02 budget file is derived again by R18 from this campaign; the verdict of R20 rests on this campaign alone.
  No rule was written or changed after a number that it judges was seen.
- **The FLOW race of the repair** (the log, sections 1 and 2). The pilot that recorded the scripts
  (`tests/flow/skill_run_pilot.gd`) gained the mode `CHAIN_THROUGH` (a dodge chains into the next planned dodge
  within the chain gap; the slides planned between them are run inside the chain) and a boost plan (`[100, 0]`:
  the first spend is an Overdrive at a full meter, the later ones boosts); its defaults are unchanged. The recorder
  `tests/benchmark/record_stress_flow_scripts.gd` recorded the four scripts with the benchmark tunables, checked
  that each finishes clean alone and together at 60 and 120 ticks per second with a repeatable end hash, and drew
  the FLOW effects of the race of four as the benchmark does (8 frames per tick): all nine effects reach what the
  four racers can show at once inside the measured interval (`EFFECTS_CHECK_SUMMARY ... effects=9 at_cap=9`; a
  headless model check, not a measurement; the log section 2.2).
- **The change of KI-071** (the log, section 11). The update of the FLOW effects hands each MultiMesh of sparks,
  streaks and bands one instance buffer per frame (`MultiMesh.buffer`) instead of two calls of the rendering
  server per instance; emission, clocks, pools, caps and every value of the effects are unchanged. What is drawn is
  unchanged: a rendered probe on the editor binary (`tests/racers/probe_effects_cost.gd`, not a suite) hashed the
  drawn counts, the instance data and the bounds of every multimesh at four frames, equal before and after the
  change, and `tests/racers/test_racer_effects.gd` checks the written data float for float against the values that
  were drawn before. The probe read the update of the four racers at 244.0 µs per frame on the mean instead of
  569.1 µs (editor binary; a probe, not a number of a table). A diagnostic build of the change (`EV/diag_ki071/`,
  in no table) read density 4 at 4.064 ms under the proxy and at 3.247 ms at render scale 1.0; on that evidence R21
  was written and this campaign run.
- **The new layers.** `--flow-fx` builds and feeds the FLOW effects of the four racers and the FLOW feedback of
  the HUD; `--audio` builds the cues. Both are on in the preset `stress_flow` and off in every other preset, so
  every existing preset, argument and metric keeps its meaning (`docs/BENCHMARKING.md` section 16.13). The
  default Phase 00 composition keeps its hash: a headless probe of the default preset on the tree of this entry
  reads `d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad`, with the simulation, the HUD, the FLOW
  effects and the cues `not_built` (`EV/probe/probe_default2.json`, the log section 14; a probe, not a
  measurement).
- **Order** (R16 item 5, R21 item 5): `baseline`, `p01_composition`, the ten layer configurations,
  `quality_medium`, `quality_low`, `res_720p`, `density_1_scale2`, the sweep at render scale 2.0, the sweep at
  render scale 1.0, the three configurations of R19 (`d4_p01_composition`, `d4_layers_9_fx`,
  `d4_layers_10_flow_fx`), `races`, `races_d0p5`, `races_debug`, then the step cost of R11 (a). All 96 scenes
  became ready between 12:27:05 and 14:20:06 UTC on 2026-12-26 (`RUN_WINDOW`, the log section 14).
- **Checks on every result file** (`check_runs.gd`): rendering method and driver, VSync, frame cap, ticks per
  second, profile, preset, layers, the switches `--simulation`, `--hud`, `--flow-fx` and `--audio`, density,
  applied render scale, viewport and window size, seed, warm-up, duration, label, run kind and build type as the
  configuration says; `valid_render_measurement` true; the window had the focus at the start and at the end of
  the measured interval and in every snapshot; the same machine record in all files; no two runs overlapped in
  time beyond the 1 s tolerance of the check (the smallest gap between the computed end of one run and the
  computed start of the next is -0.222 s, from `density_0p5_scale2_warm2` to `_warm3`, whose scene-ready times
  `run.started_utc` are recorded to the whole second, 13:07:37 and 13:08:03: each computed time can lie up to 1 s
  before the true one, which is why the check tolerates 1 s; `RUN_GAP_SMALLEST`, the log section 14); each
  command and each `BENCH_RESULT` line stands
  exactly once in section 13 of the log; and, where the items run, the FLOW record (no hit, no fall, one end hash
  per configuration, the benchmark tunables and effects), the effects constant at their caps and drawn at what the
  racers can show (R17), the driver of the cues and the recorder inside its reserve (KI-061). No 20 s run had a
  frame above 33 ms in its measured interval (section 11.5).
- **Capture:** `EV/captures2/baseline.png`, taken by `baseline_warm3` after its measured interval (`--capture`;
  it changes no number). It shows the corridor at scenario time 6.0 s (tick 360; race clock 00:03.000) at
  1920x1080: the followed racer, Echo, in fourth place with its trail and sparks drawn behind it, the standings,
  the empty FLOW panel, the speed (065 km/h), the race progress and the label "PROTOTYPE | TEMPORARY ASSETS:
  performance prototype of the stress corridor, placeholder racers, not production art | ... | preset
  stress_flow | ... | simulation on | HUD on | FLOW fx on | audio on | ... | renderer forward_plus/d3d12 |
  exported build, release | engine 4.8-stable (official)". It shows the prototype composition; it is not
  evidence of art quality.

## 4. The baseline configuration

Preset `stress_flow`, all seven layers, simulation, HUD, FLOW effects and cues on, density 1, profile `high`,
1920x1080, render scale 1.0, exported release build: the warm runs `baseline_warm1` to `_warm3` (the cold run
`baseline_cold1` stands in section 9).

### 4.1 The metric list of 09

| Metric | Path in the result | Median (min–max) of 3 warm runs |
|---|---|---|
| Frame time: mean, ms | `frame_time_ms.mean` | 2.0217 (2.0196–2.0465) |
| Frame time: median, ms | `frame_time_ms.median` | 1.961 (1.953–1.969) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 2.763 (2.741–2.824) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 3.193 (3.100–3.294) |
| Frame time: maximum, ms | `frame_time_ms.max` | 5.224 (5.067–8.307) |
| Mean FPS | `frame_time_ms.mean_fps` | 494.64 (488.65–495.16) |
| 1 % low FPS: 1000 / mean of the slowest 1 % of the frame times | `frame_time_ms.one_percent_low_fps` | 278.24 (259.96–285.00) |
| Frames in the slowest 1 % | `frame_time_ms.one_percent_low_samples` | 99 (98–100) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| CPU, main thread: process time monitor, highest snapshot, ms | `process_time_monitor_ms.max` | 5.104 (4.786–8.250) |
| CPU, rendering: render CPU time of the root viewport, mean of a run, ms | `render_cpu_ms.mean` | 0.5164 (0.5141–0.5277) |
| CPU, rendering: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.682 (0.675–0.695) |
| GPU: render GPU time of the root viewport, mean of a run, ms | `render_gpu_ms.mean` | 0.8911 (0.8873–0.8930) |
| GPU: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.907 (0.903–0.908) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.083 (0.065–0.156) |
| Simulation ticks per second | `simulation.ticks_per_second` | 60 (60–60) |
| Simulation step inside a rendered frame: mean per tick, us | `simulation.step_usec.mean_usec` | 204.06 (202.17–204.11) |
| Simulation step: 99th percentile per tick, us | `simulation.step_usec.p99_usec` | 408 (391–466) |
| Simulation step: mean per drawn frame, us | `simulation.step_usec.mean_per_frame_usec` | 24.758 (24.496–25.056) |
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 278 (278–278) |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 304 (304–304) |
| Visible primitives (engine monitor): mean of a run | `render_counts.primitives.mean` | 62590 (62590–62590) |
| Visible primitives: highest snapshot | `render_counts.primitives.max` | 71050 (71050–71050) |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 404 (404–404) |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 566 (566–566) |
| Engine objects: highest snapshot | `nodes.objects.max` | 3217 (3217–3217) |
| Collision shapes | `colliders.collision_shapes` | 12 (12–12) |
| Physics bodies | `colliders.physics_bodies` | 4 (4–4) |
| Active colliders: active physics objects, highest snapshot | `colliders.active_objects_max` | 0 (0–0) |
| Collision pairs: highest snapshot | `colliders.collision_pairs_max` | 0 (0–0) |
| RAM: static memory of the engine allocator, highest snapshot, MiB | `memory.static_bytes.max` | 0.0 (0.0–0.0); a release build reports 0 (KI-027): the memory source is the debug build |
| VRAM: video memory as the engine reports it, highest snapshot, MiB | `memory.video_bytes.max` | 385.2 (385.2–385.2) |
| Texture memory, MiB | `memory.texture_bytes.max` | 296.6 (296.6–296.6) |
| Buffer memory, MiB | `memory.buffer_bytes.max` | 29.1 (29.1–29.1) |
| Audio voices playing at once: highest | `audio.voices_max` | 4 (4–4) |
| Pipeline compilations inside the measured interval | `pipeline_compilations.during_measurement.total` | 2 (2–2) |
| Frames measured | `frame_time_ms.samples` | 9893 (9773–9904) |
| Network rates | `network.status` | recorded as "not applicable before Phase 05: no networking exists yet" |

- **CPU and GPU time.** The process time monitor is a per-second maximum of the engine monitor; the render CPU
  and GPU times are the measured render times of the root viewport. No platform profiler was available
  (KI-006); every value is the engine's own.
- **RAM.** The release build reports 0 for the engine allocator (KI-027). The memory of the process per race
  comes from the exported debug build, in tables labelled so (section 11.3).
- **Colliders.** The racers run on the project's own simulation (TD-004); no collider was active in the physics
  engine and no collision pair was found in any snapshot.
- **Rows that entry 2 did not have:** the voices of the cues playing at once (section 4.4) and the simulation step
  inside rendered frames (section 5.4).
- **Pipeline compilations inside the measured interval: 2 in each warm `baseline` run.** In the cold runs (section
  9) every configuration with the FLOW effects compiled 2 pipelines inside its measured interval (`quality_low`:
  1) and every configuration without them 0; entry 2 had none in its `baseline` runs. No frame of these runs
  reached 33 ms (the longest frame of the warm `baseline` runs is 5.067 to 8.307 ms). Which draw compiles them
  after the 5 s warm-up was not examined (section 14).
- **Network rates** are not applicable before Phase 05; the result files say so in those words.

### 4.2 The FLOW race and the end of the simulation

| Run | Build | Measured s | FLOW grants (racers 0 / 1 / 2 / 3) | Perfect actions | Powerstep qualified | Mini-turbos | Boosts | Overdrives | Hits | Falls | Hash tick | End state hash |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `baseline_cold1` | release | 20.001 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm1` | release | 20.002 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm2` | release | 20.001 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm3` | release | 20.000 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `races_cold1` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm1` | release | 330.002 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm2` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm3` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_cold1` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm1` | debug | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm2` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm3` | debug | 330.002 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |

| Configuration | Preset | Runs | Hash tick | Distinct end hashes | End state hash |
|---|---|---|---|---|---|
| `baseline` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `layers_7_simulation` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `layers_8_hud` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `quality_medium` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `quality_low` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `res_720p` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_0p5_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_1_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_0p5_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `races` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_debug` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_d0p5` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `d4_p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `d4_layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `d4_layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |

- **The racers run the FLOW economy, all four on the same timeline.** In every 20 s run each racer earns 9 grants
  of FLOW (for 6 perfect actions and 3 qualified Powersteps), reaches Powerstep charge 1, 2 and 3 at race ticks
  561, 933 and 1066 and starts an Overdrive at tick 1070, all inside the measured interval (ticks 300 to 1500);
  its boosts and its mini-turbo come later in the race. Per complete race the scripts give each racer 25 grants,
  16 perfect actions, 9 qualified Powersteps, 1 mini-turbo, 4 boosts and 1 Overdrive (the log section 2.2); in
  the 330 s of a race run (five complete races and the start of a sixth) each racer earns 129 grants and makes 5
  mini-turbos, 20 boosts and 5 Overdrives. No run had a hit or a fall.
- **The end state hash is the same in every run of a configuration**, cold and warm, in both builds: one
  distinct hash per configuration. Every 20 s configuration of `stress_flow` with the simulation ends at tick
  1500 with `6269d44a609a07bb`, whatever its density, profile, viewport, render scale, HUD, FLOW effects or cues:
  the simulation reads none of them. The race runs end at tick 19800 with `1a1bcb1655b9c436` in the release and
  the debug build and at density 1 and 0.5. A race of four with FLOW lasts 3802 ticks (63.37 s) at 60 ticks per
  second (`TOGETHER 60/s ... ticks=3802`, the log section 2.2). These are the hashes of the first repair campaign:
  the change of KI-071 changed no state of the simulation.
- **The Phase 01 race** (`p01_composition`, `d4_p01_composition`) ends with `0df40f960ff48989`, as in the first
  campaign: the repair did not change it.
- The composition hash of `stress_flow` is that of `stress_representative` (`9ce9234277b4...` at density 1): the
  FLOW effects and the cues are counted in `phase02_additions` (section 4.5), not in the composition hash.

### 4.3 The FLOW effects at their caps

| Effect | Cap per racer | Instances at build | Instances at the end of the run | Drawn at once, all racers: highest of any run | Constant in every run |
|---|---|---|---|---|---|
| `SparksTier1` | 24 | 96 | 96 | 96 | yes |
| `SparksTier2` | 24 | 96 | 96 | 96 | yes |
| `SparksTier3` | 24 | 96 | 96 | 96 | yes |
| `PipsTier1` | 3 | 12 | 12 | 4 | yes |
| `PipsTier2` | 3 | 12 | 12 | 8 | yes |
| `PipsTier3` | 3 | 12 | 12 | 12 | yes |
| `PipsUnlit` | 3 | 12 | 12 | 12 | yes |
| `Trail` | 20 | 80 | 80 | 80 | yes |
| `Accent` | 20 | 80 | 80 | 80 | yes |
| All effects (`flow_effects.instances`, nodes `flow_effects.nodes`) | – | 496 | 496 | nodes 40 | yes |

- The 48 runs are the four runs of each of the 12 configurations with the FLOW effects on (44 release runs and the
  4 debug runs). Each effect is a set of MultiMesh instances built at its cap for every racer when the corridor
  is built; the instance count at the build equals the count at the end of every run (`flow_effects.constant`
  true in all 48): **the particle total of each effect is constant at its cap**, 496 instances on 40 nodes for
  the four racers.
- **Every effect is drawn at what the four racers can show at once, in every one of the 48 runs (R17).** What they
  can show is every instance of an effect (24 sparks per tier, 20 trail and 20 accent instances, 3 unlit pips per
  racer), except the lit pips: a Powerstep charge of N lights N pips, in the MultiMesh of tier N
  (`RacerEffects._draw_pips`), so the four racers can show 4 pips of tier 1, 8 of tier 2 and 12 of tier 3. Each
  result records per effect `drawable_all_racers`, `drawn_max_all_racers` (the largest sum over the four racers in
  one drawn frame) and `measured_frames_at_cap_all_racers` (the drawn frames of the measured interval at that
  sum); `check_runs.gd` requires the two first to be equal and the third above 0 in every run with the effects
  on, and writes no table otherwise. "Drawn at once" in the table above is the largest of these sums.
- **What sets the tier** (a correction of the first campaign's entry, REV-02-PERF-4): the tier of the sparks and
  of the lit pips is the Powerstep charge of the racer (`scripts/racers/racer_effects_model.gd`, the function that
  returns the spark tier; at least 1 in a skid), which counts the qualified transitions of a chain, at most 3. The
  combo tier plays no part in it.
- **How the repair reaches the caps** (the log, sections 1 and 2). The dodges of the course lie 40 m or more apart,
  further than the shipped chain gap of 1.8 s carries, so the benchmark tunables
  `resources/benchmark/stress_flow_config.tres` differ from `resources/flow/flow_config.tres` only by
  `powerstep_chain_gap_seconds` 11.0. With the shipped effect clocks a pool cannot fill: at most 18 of 24 sparks
  (60 per second, alive 0.3 s) and 13 of 20 accents (one every 0.033 s, alive 0.4 s) per racer. So
  `resources/benchmark/stress_racer_effects.tres` differs from `assets/effects/racer_effects.tres` only by
  `spark_rate_hz` and `spark_idle_rate_hz` 100 (shipped 60 and 12) and `trail_interval_seconds` 0.016 (shipped
  0.033); the caps (24 sparks, 20 trail, 20 accent, 6 sparks in the reduced mode) are the shipped ones
  (`tests/benchmark/test_bench_flow_corridor.gd` checks both differences). The cost measured here is therefore the
  cost of the effects at their caps, which the shipped clocks do not reach.
- The boost field of view and shake, the callouts, the speed lines and flash and the offscreen markers are not
  instanced effects; they run whenever the FLOW events feed them (from `layers_10_flow_fx` on, section 5).

### 4.4 The cues

| Configuration | Runs | Driver | Voice cap | Voices at once: highest | Cues played | Cues dropped: highest |
|---|---|---|---|---|---|---|
| `baseline` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `quality_medium` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `quality_low` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `res_720p` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_0p5_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_1_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_0p5_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `races` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_debug` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_d0p5` | 4 | WASAPI | 8 | 5 | 232 | 0 |

- The 10 configurations with the cues on play the same cues in every run, because the FLOW events that trigger
  them come from the simulation: 15 cues in a 20 s run with at most 4 voices at once, 232 cues in a race run of
  330 s (at density 1 and 0.5, in both builds) with at most 5 voices at once, of the cap of 8. No cue was dropped
  in any run.
- **The budget of voices at once is 5** (rule R18: the largest value of the warm runs at the budget density,
  which include the race runs `races_d0p5`; section 10.3). The limit of 4 of the first campaign came from 20 s
  runs only and is superseded (REV-02-PERF-1; KI-070).

### 4.5 The census of the Phase 02 additions

| Configuration | Part | Nodes | MultiMeshes | MultiMesh instances | Mesh surfaces | Distinct materials |
|---|---|---|---|---|---|---|
| `p01_composition` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `p01_composition` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `p01_composition` | `flow_effects` | 0 | 0 | 0 | 0 | 0 |
| `p01_composition` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `p01_composition` | `total` | 28 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `flow_effects` | 0 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `total` | 28 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `flow_effects` | 0 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `total` | 28 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `flow_effects` | 40 | 36 | 496 | 36 | 36 |
| `layers_10_flow_fx` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `total` | 68 | 36 | 496 | 36 | 36 |
| `baseline` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `baseline` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `baseline` | `flow_effects` | 40 | 36 | 496 | 36 | 36 |
| `baseline` | `audio` | 9 | 0 | 0 | 0 | 0 |
| `baseline` | `total` | 77 | 36 | 496 | 36 | 36 |

- **The HUD layer has 96 nodes** in every configuration with the HUD, against 61 nodes of the HUD shell of entry 2
  (section 5.2 there). 28 of them are the feedback of task `02-flow-hud-feedback` (callouts, boost overlay,
  offscreen markers), which the race HUD builds in every race, also in the Phase 01 composition where no FLOW
  event occurs.
- **The FLOW effects add 40 nodes**, 36 MultiMeshes with 496 instances, 36 mesh surfaces and 36 distinct
  materials; **the cues add 9 nodes** (the AudioManager and its voices). The total (77 nodes in `baseline`) is the
  feedback, the effects and the cues; the HUD layer is listed beside it and is not added to it.

### 4.6 The rules applied, and the gate

| Rule | What it judges | Measured | Outcome |
|---|---|---|---|
| R5 | The highest profile whose median warm p99 is at most the unreserved share | `high` 3.193 ms, `medium` 2.959 ms, `low` 2.728 ms | recommended profile `high`; the sweep runs on it |
| R6 | The cost of the reserved items with FLOW: median warm p99 of `baseline` minus `layers_5_train` | 1.579 ms (bound from the spreads 1.691 ms) | at most 4.165 ms: the reserved share of A-053 stands; the unreserved share in force stays 4.165 ms; 2.586 ms of the share stay an unverified reserve |
| R7, render scale 1.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 1: 3.193 ms | every point inside, up to density 1, the last density run at render scale 2.0 |
| R7, render scale 2.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 0.5: 4.094 ms inside; density 1: 4.221 ms | the sweep at render scale 2.0 ends at density 1, the first point that exceeds |
| R7, budget density | The highest density at which it and every lower point stay inside at both render scales | render scale 1.0 up to 1, render scale 2.0 up to 0.5 | **budget density 0.5** |
| R9 (1) | `baseline` stays inside the unreserved share | 3.193 ms | inside |
| R9 (2) | `p01_composition` stays inside the unreserved share | 2.686 ms | inside |
| R9 (3) | Every sweep point at density 4 or below stays inside at both render scales | highest median 4.221 ms | **breach** |
| R9 (4) | `baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians | mean 2.0217 ms, 1 % low 278.24 FPS | inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target |
| R9 (5) | Tool breaches of `budget_phase01_stress_corridor.json` by the warm runs of `p01_composition` and `baseline`, less the Phase 02 additions of the same row (`density_4_scale1` was not run: R7 ended the sweeps at density 1) | 30 breaches reported by the tool; 0 not accounted for | every breach accounted for by the additions |
| R19 (section 3; replaces R9 (5)) | The Phase 01 composition at density 4 against `budget_phase01_stress_corridor.json`, as `p01_composition` in R9 (5) (item 2), and the breaches of `density_4_scale1` less the additions measured at density 4 (item 3) | `d4_p01_composition`: 18 breaches reported by the tool, 0 not accounted for; `density_4_scale1`: not run in this campaign (R7 ended the sweeps at density 1), so item 3 has no run to judge | item 2: no Phase 01 quantity of the Phase 01 composition grew at density 4 (every breach accounted for); item 3: no run to judge |
| R17 | Every FLOW effect drawn at what the four racers can show at once, inside the measured interval, in every run with the FLOW effects on | checked per run (a miss stops the tables) | every effect at its cap in every such run |
| R20 | The performance regression gate of Phase 02 (G6): R17, R9 (1) to (4), R19 and the Phase 02 file (R18, comparison tool) | breaches: R9.3 density_1_scale2 | **blocked** |
| R10, release | Node growth from the first to the last complete race, largest of the four runs | 0 nodes | inside 10 nodes |
| R10, debug build (KI-061) | Static memory growth from the first to the last complete race (last snapshot), read directly, against 4 MiB | 15,608 to 15,776 bytes in the four runs (entry 2: 4,445,596 bytes) | inside 4 MiB |

**The performance regression gate of Phase 02 (G6) is recorded as blocked** (R20), for the prototype corridor on
the reference PC and the exported release build. One rule written before the runs gives a breach:

1. **R9 item 3.** Density 1 at render scale 2.0 (the GPU-load proxy, `density_1_scale2`) does not stay inside the
   unreserved share: median warm p99 4.221 ms (4.184 to 4.222 ms) against 4.165 ms, by 0.056 ms (section 8). With
   every FLOW effect at its cap the budget density of the FLOW corridor falls to 0.5, below the 4 of the Phase 01
   corridor: under the proxy the items of Phase 02 take part of the scenery budget of Phase 01. Under the proxy the
   frame waits for the GPU (render GPU time 2.8333 ms of a mean frame of 3.3403 ms). The change of KI-071 made the
   FLOW effects cheaper on the CPU side (at render scale 1.0 they cost +0.381 ms of p99 instead of +0.645 ms, and
   `baseline` reads 3.193 instead of 3.475 ms); that does not reach the proxy, and the proxy points of this
   campaign read more render GPU time than those of the first repair campaign at the same densities (section 8.1).
2. **R19 gives no breach.** All 18 breaches of the Phase 01 file by the Phase 01 composition at density 4
   (`d4_p01_composition`, item 2) are accounted for by its own census and the growth of the HUD: no Phase 01
   quantity of the Phase 01 composition grew. Item 3 has no run to judge: `density_4_scale1` was not run in this
   campaign, because R7 ended the sweeps at density 1 (R21 item 5). The FLOW configurations at density 4 that R19
   names (`d4_layers_9_fx`, `d4_layers_10_flow_fx`) were run and stand in section 10.2.

Items 1, 2 and 4 of R9 are inside: `baseline` (3.193 ms) and the Phase 01 composition at this commit (2.686 ms)
stay inside the unreserved share, and the medians of `baseline` are inside both reference-PC numbers of 09 (for
this corridor, on this PC and build; not a statement that the game meets a target). R17 holds in every run with
the FLOW effects on, and no warm run of R18 breaches the Phase 02 file (section 10.1). By R9 and R20 a breach is
fixed inside the scope and measured again, or the gate is recorded as blocked. This repair did the first once (the
change of KI-071, measured again by this campaign): the breach of R9 item 3 moved from density 4 to density 1
under the proxy, and the breach of R19 did not recur. The gate is recorded as blocked; section 14 item 1 names the
follow-up. **No limit, budget, target or count of the corridor was changed.**

Two findings of the first campaign stand resolved beside the rules: **KI-061** (last row: the recorder's storage
is made before the first frame, and the static memory of the debug build grows by 15,608 to 15,776 bytes from
race 1 to race 5, read directly; section 11.3) and **KI-062** (section 12).

## 5. Layer by layer, and the cost of the reserved items

09, step 2 of the benchmark process: the scenery layers one by one (track, facades, crowd, skyline, the moving
hazard), then the reserved items one by one (the four racers, the simulation, the HUD, the effects of Phase 01,
the FLOW effects, the cues). `layers_5_train` is all scenery with no reserved item; `baseline` is all of it. With
`--simulation=off` the racers move on the kinematic stand-in of the harness instead of the race simulation; with
`--flow-fx=off` no FLOW effect is built and the HUD's callouts and boost overlay are not fed (its FLOW panel is,
whenever the simulation and the HUD run); with `--audio=off` no cue is built (`docs/BENCHMARKING.md` sections
16.4 and 16.13).

### 5.1 The configurations

| Configuration | Layers | Simulation | HUD | FLOW effects | Cues | Nodes built | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `layers_1_track` | `track` | off | off | off | off | 134 | 3 | 0.8473 (0.8463–0.8549) | 1.264 (1.254–1.275) | 714.41 (704.27–733.55) | 0.1964 (0.1948–0.1995) | 0.6230 (0.6147–0.6253) | 62 (62–62) | 28567 (28567–28567) | 94 (94–94) |
| `layers_2_facades` | `track,facades` | off | off | off | off | 207 | 3 | 1.0450 (1.0428–1.0524) | 1.579 (1.546–1.685) | 565.52 (538.94–581.66) | 0.2445 (0.2411–0.2482) | 0.8144 (0.8060–0.8203) | 103 (103–103) | 44079 (44079–44079) | 135 (135–135) |
| `layers_3_crowd` | `track,facades,crowd` | off | off | off | off | 272 | 3 | 1.0368 (1.0313–1.0420) | 1.532 (1.486–1.566) | 586.52 (547.58–630.83) | 0.2579 (0.2560–0.2581) | 0.8098 (0.8050–0.8182) | 116 (116–116) | 45700 (45700–45700) | 148 (148–148) |
| `layers_4_skyline` | `track,facades,crowd,skyline` | off | off | off | off | 335 | 3 | 1.0908 (1.0796–1.0919) | 1.576 (1.573–1.603) | 575.89 (558.00–591.79) | 0.2749 (0.2741–0.2771) | 0.8546 (0.8479–0.8583) | 131 (131–131) | 46760 (46760–46760) | 164 (164–164) |
| `layers_5_train` | `track,facades,crowd,skyline,train` | off | off | off | off | 355 | 3 | 1.1267 (1.1245–1.1268) | 1.614 (1.603–1.631) | 544.13 (536.31–549.38) | 0.2959 (0.2947–0.2985) | 0.8606 (0.8546–0.8649) | 147 (147–147) | 47024 (47024–47024) | 186 (186–186) |
| `layers_6_racers` | `track,facades,crowd,skyline,train,racers` | off | off | off | off | 391 | 3 | 1.3638 (1.3598–1.3679) | 1.997 (1.977–2.000) | 419.98 (416.03–422.71) | 0.3795 (0.3789–0.3802) | 0.8998 (0.8938–0.9038) | 211 (211–211) | 58288 (58287–58288) | 250 (250–250) |
| `layers_7_simulation` | `track,facades,crowd,skyline,train,racers` | on | off | off | off | 391 | 3 | 1.3773 (1.3734–1.3779) | 2.140 (2.085–2.150) | 393.11 (392.81–396.57) | 0.3800 (0.3799–0.3852) | 0.9049 (0.8966–0.9057) | 211 (211–211) | 58253 (58253–58253) | 250 (250–250) |
| `layers_8_hud` | `track,facades,crowd,skyline,train,racers` | on | on | off | off | 487 | 3 | 1.5404 (1.5219–1.5453) | 2.512 (2.432–2.598) | 347.43 (339.17–375.82) | 0.4439 (0.4388–0.4445) | 0.8966 (0.8931–0.8995) | 257 (257–257) | 59835 (59835–59835) | 347 (347–347) |
| `layers_9_fx` | `all` | on | on | off | off | 501 | 3 | 1.6722 (1.6546–1.6781) | 2.718 (2.653–2.772) | 332.61 (322.59–336.56) | 0.4693 (0.4682–0.4740) | 0.9009 (0.8967–0.9036) | 267 (267–267) | 60587 (60587–60587) | 357 (357–357) |
| `layers_10_flow_fx` | `all` | on | on | on | off | 541 | 3 | 2.0055 (1.9945–2.0205) | 3.099 (3.076–3.369) | 282.12 (251.11–292.26) | 0.5144 (0.5093–0.5200) | 0.8986 (0.8942–0.8998) | 278 (278–278) | 62590 (62590–62590) | 404 (404–404) |
| `baseline` | `all` | on | on | on | on | 550 | 3 | 2.0217 (2.0196–2.0465) | 3.193 (3.100–3.294) | 278.24 (259.96–285.00) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 278 (278–278) | 62590 (62590–62590) | 404 (404–404) |

### 5.2 What each step adds

| Step | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory bytes |
|---|---|---|---|---|---|---|---|---|---|
| + `facades` | +0.1977 | +0.315 | +0.0481 | +0.1914 | +41 | +15512 | +41 | +73 | +4571136 |
| + `crowd` | -0.0082 | -0.047 | +0.0134 | -0.0046 | +13 | +1621 | +13 | +65 | +2842624 |
| + `skyline` | +0.0540 | +0.044 | +0.0170 | +0.0448 | +15 | +1060 | +16 | +63 | +2097152 |
| + `train` | +0.0359 | +0.038 | +0.0210 | +0.0060 | +16 | +264 | +22 | +20 | +983040 |
| + `racers` (on the kinematic stand-in) | +0.2371 | +0.383 | +0.0836 | +0.0392 | +64 | +11264 | +64 | +40 | +4718592 |
| + the simulation (the FLOW race of four) | +0.0135 | +0.143 | +0.0005 | +0.0051 | +0 | -35 | +0 | +0 | +0 |
| + the HUD (its FLOW panel fed) | +0.1631 | +0.372 | +0.0639 | -0.0083 | +46 | +1582 | +97 | +96 | +30543872 |
| + `fx` (the capped effects of Phase 01) | +0.1318 | +0.206 | +0.0254 | +0.0043 | +10 | +752 | +10 | +14 | +4390912 |
| + the FLOW effects | +0.3333 | +0.381 | +0.0451 | -0.0023 | +11 | +2003 | +47 | +40 | +9568256 |
| + the cues (= `baseline`) | +0.0162 | +0.094 | +0.0020 | -0.0075 | +0 | +0 | +0 | +9 | +0 |

### 5.3 The cost of the reserved items (R6)

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.383 | +0.2371 | +0.0836 | +0.0392 |
| The simulation with FLOW (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | +0.143 | +0.0135 | +0.0005 | +0.0051 |
| The HUD of this commit | `layers_8_hud` − `layers_7_simulation` | +0.372 | +0.1631 | +0.0639 | -0.0083 |
| The capped effects of Phase 01 | `layers_9_fx` − `layers_8_hud` | +0.206 | +0.1318 | +0.0254 | +0.0043 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | +0.381 | +0.3333 | +0.0451 | -0.0023 |
| The cues | `baseline` − `layers_10_flow_fx` | +0.094 | +0.0162 | +0.0020 | -0.0075 |
| **All reserved items (R6)** | `baseline` − `layers_5_train` | +1.579 | +0.8950 | +0.2205 | +0.0305 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.691 | – | – | – |

How to read it:

- **The reserved items with FLOW cost 1.579 ms of p99** (0.8950 ms of mean frame time); the bound from the spreads
  is 1.691 ms. Both are below the 4.165 ms that A-041 reserves, so by R6 **the reserved share of A-053 stands**:
  4.165 ms reserved, 4.165 ms unreserved. The 2.586 ms of the share that the measured items leave stay an
  unverified planning reserve for card effects, networking and the final athletes. The frame-time targets of 09
  are unchanged.
- **The FLOW effects at their caps** add +0.381 ms of p99 and +0.3333 ms of mean frame time, the largest mean of
  any item (the first repair campaign, before the change of KI-071: +0.645 and +0.4429 ms). They add 11 draw calls,
  47 objects in a frame, 40 nodes and 9,568,256 bytes of video memory, +0.0451 ms of render CPU time and no render
  GPU time at render scale 1.0: most of their cost lies outside the measured render times of the viewport, on the
  main thread; where exactly was not profiled (KI-006).
- **The four racers** add +0.383 ms of p99 and +0.2371 ms of mean frame time (entry 2: +0.398 and +0.2346 ms).
- **The HUD of this commit** adds +0.372 ms of p99 and +0.1631 ms of mean frame time (entry 2: +0.431 and +0.1447
  ms), with its FLOW panel fed: +0.0639 ms of render CPU time, no render GPU time, 46 draw calls, 97 objects in a
  frame, 96 nodes and 30,543,872 bytes of video memory.
- **The simulation with FLOW adds +0.143 ms of p99 and +0.0135 ms of mean frame time** (section 5.4 has its cost
  per tick).
- **The cues add +0.094 ms of p99 and +0.0162 ms of mean frame time**, 9 nodes, no draw call and no video memory.
- The differences are differences of medians of three runs; the spread of each configuration stands in section
  5.1 (`layers_10_flow_fx`: 3.076 to 3.369 ms). Steps of a few hundredths of a millisecond are not resolved by
  three runs.

### 5.4 The simulation inside rendered frames, and its step and replay cost

**Inside rendered frames, exported release build (R11 b).** `simulation.step_usec` times every tick that the
driver steps inside a drawn frame:

| Run | Ticks timed | Frames | Mean per tick, us | 99th percentile per tick, us | Longest tick, us | Mean per drawn frame, us |
|---|---|---|---|---|---|---|
| `layers_7_simulation_warm1` | 1200 | 14522 | 205.44 | 434 | 902 | 16.976 |
| `layers_7_simulation_warm2` | 1200 | 14563 | 202.13 | 385 | 632 | 16.656 |
| `layers_7_simulation_warm3` | 1200 | 14515 | 203.32 | 388 | 950 | 16.809 |
| `baseline_warm1` | 1200 | 9904 | 202.17 | 408 | 926 | 24.496 |
| `baseline_warm2` | 1200 | 9893 | 204.11 | 391 | 926 | 24.758 |
| `baseline_warm3` | 1200 | 9773 | 204.06 | 466 | 922 | 25.056 |
| p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians) | – | – | – | +0.143 ms | – | – |

- One tick of the four racers with FLOW took 202.13 to 205.44 µs on average (1.2 % of the 16.67 ms tick), with a
  99th percentile of 385 to 466 µs and a longest tick of 632 to 950 µs. Spread over the drawn frames that is
  16.656 to 25.056 µs per frame; `baseline` has more per frame because it draws fewer frames per second.

**Headless editor binary (R11 a; not frame times, not the exported build).** `tests/race/step_cost.gd`, run once
after the rendered runs with nothing else running (the log section 13.2, `EV/step_cost2.log`), beside the Phase
01 numbers of `development/autonomy/evidence/01-race-simulation/step_cost.log`:

| Line | Workload | Racers | Rate | Steps per run: Phase 01 / entry 3 | Phase 01 log (`01-race-simulation`): median (min–max) | Entry 3: median (min–max) | Entry 3 median as a share of the tick interval |
|---|---|---|---|---|---|---|---|
| `STEP_COST` | `solo_scripted` | 1 | 60 | 3615 / 3615 | 20.97 us (18.44–21.57) | 22.26 us (21.86–24.09) | 0.13 % |
| `STEP_COST` | `four_scripted` | 4 | 60 | 3615 / 3615 | 71.09 us (67.84–73.24) | 80.43 us (76.72–85.20) | 0.48 % |
| `STEP_COST` | `four_no_input` | 4 | 60 | 3935 / 3935 | 65.51 us (61.05–73.11) | 69.19 us (67.16–71.56) | 0.42 % |
| `STEP_COST` | `solo_scripted` | 1 | 120 | 7230 / 7230 | 21.24 us (20.56–21.68) | 21.15 us (20.88–22.40) | 0.25 % |
| `STEP_COST` | `four_scripted` | 4 | 120 | 7230 / 7230 | 68.54 us (67.31–69.51) | 81.26 us (79.53–82.30) | 0.98 % |
| `STEP_COST` | `four_no_input` | 4 | 120 | 7867 / 7867 | 69.12 us (67.47–70.60) | 72.72 us (71.97–74.22) | 0.87 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 60 | snapshot bytes 282 / 448 | 698 us (p95 835, max 1039) | 753 us (p95 1311, max 1684), wrong replays 0 | 0.15 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 60 | snapshot bytes 969 / 1633 | 2320 us (p95 2845, max 4302) | 2779 us (p95 3814, max 4999), wrong replays 0 | 0.56 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 120 | snapshot bytes 282 / 448 | 700 us (p95 830, max 1073) | 736 us (p95 1131, max 2134), wrong replays 0 | 0.29 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 120 | snapshot bytes 969 / 1633 | 2343 us (p95 2755, max 4291) | 2962 us (p95 5528, max 13084), wrong replays 0 | 1.18 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 60 | – / 3622 | – (no such workload in Phase 01) | 43.57 us (39.82–45.89) | 0.26 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 60 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1510 us (p95 2904, max 4526), wrong replays 0 | 0.30 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 60 | – / 3622 | – (no such workload in Phase 01) | 158.47 us (140.83–164.89) | 0.95 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 60 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5354 us (p95 11806, max 13048), wrong replays 0 | 1.07 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 120 | – / 7243 | – (no such workload in Phase 01) | 37.77 us (37.17–41.22) | 0.45 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 120 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1488 us (p95 2769, max 3498), wrong replays 0 | 0.60 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 120 | – / 7243 | – (no such workload in Phase 01) | 158.35 us (149.95–166.89) | 1.90 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 120 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5876 us (p95 11649, max 15243), wrong replays 0 | 2.35 % of one tick per replayed tick |

- **With FLOW, a step of the four racers costs 158.47 µs at 60 ticks per second and 158.35 µs at 120** (0.95 % and
  1.90 % of the tick interval); one racer 43.57 and 37.77 µs. A restore and replay of 30 ticks of the four racers
  costs 5354 µs (p95 11806, max 13048) at 60 and 5876 µs (p95 11649, max 15243) at 120 ticks per second; every
  replay ends in the state of the first run (`wrong_replays=0`). The snapshot of four racers is 1633 bytes
  (Phase 01: 969). The FLOW workloads run the FLOW race of the repair: per racer 25 grants, 4 boosts, 1 Overdrive
  and 1 mini-turbo, no hit or fall.
- On the greybox course of Phase 01 (no opportunity) the step of four scripted racers costs 80.43 µs at 60 and
  81.26 µs at 120 ticks per second, against 71.09 and 68.54 µs in Phase 01: about 9 to 13 µs more per step with
  the code of Phase 02.
- These are headless numbers of a debug build of the editor with nothing drawn; they are not compared with the
  cost inside rendered frames above, which is measured differently. No budget of the step cost exists; the cost
  inside the frame is part of the layer step of section 5.3.

## 6. Quality profiles, warm runs

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 2.0217 (2.0196–2.0465) | 1.961 (1.953–1.969) | 2.763 (2.741–2.824) | 3.193 (3.100–3.294) | inside (0.972 ms to spare) | 5.224 (5.067–8.307) | 278.24 (259.96–285.00) | 0 (0–0) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 278 (278–278) | 62590 (62590–62590) | 385.2 (385.2–385.2) |
| `medium` | `quality_medium` | 3 | 1.8038 (1.7999–1.8044) | 1.734 (1.732–1.741) | 2.496 (2.495–2.528) | 2.959 (2.884–3.002) | inside (1.206 ms to spare) | 5.518 (4.903–5.675) | 295.15 (284.72–304.35) | 0 (0–0) | 0.4276 (0.4242–0.4283) | 0.6050 (0.6022–0.6061) | 239 (239–239) | 46722 (46722–46724) | 253.4 (253.4–253.4) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.6691 (1.6646–1.6748) | 1.615 (1.606–1.617) | 2.332 (2.330–2.353) | 2.728 (2.668–2.730) | inside (1.437 ms to spare) | 4.909 (4.698–5.065) | 325.44 (320.94–336.71) | 0 (0–0) | 0.3765 (0.3749–0.3798) | 0.4415 (0.4402–0.4424) | 213 (213–213) | 37935 (37935–37935) | 153.3 (153.3–153.3) |

- All three profiles stay inside the unreserved share; by R5 the recommended profile is `high`, the highest one,
  and the sweep ran on it.
- **`low` on the reference PC is a labelled proxy, not lower-spec hardware.** The lower-spec target of 09 (16.67
  ms, 1 % low of at least 50 FPS on a documented lower-spec configuration) stays **unverified**: no second machine
  exists (D-025, KI-003).
- Against entry 2 each profile has 0.576 to 0.636 ms more p99 (section 13): the FLOW items at their caps cost
  about the same in every profile, on the CPU side.

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 2.0068 (1.9736–2.0274) | 3.163 (3.083–3.259) | 285.52 (260.13–290.42) | 0.5084 (0.5009–0.5150) | 0.5732 (0.5728–0.5770) | 246.2 (246.2–246.2) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 2.0217 (2.0196–2.0465) | 3.193 (3.100–3.294) | 278.24 (259.96–285.00) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 385.2 (385.2–385.2) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 3 | 3.3403 (3.3391–3.3758) | 4.221 (4.184–4.222) | 224.45 (224.38–230.70) | 0.5329 (0.5295–0.5345) | 2.8333 (2.8290–2.8533) | 1137.1 (1137.1–1137.1) |

- **At render scale 1.0 the pixel count does not set the frame time**, as in entry 2: 1280x720 and 1920x1080 have
  the same frame mean within 0.015 ms (2.0068 and 2.0217 ms) while the render GPU time falls from 0.8911 to
  0.5732 ms. At render scale 2.0 (four times the pixels of 1920x1080) the render GPU time is 2.8333 ms and the
  frame mean 3.3403 ms. Read from the engine's own counters (no profiler, KI-006): at render scale 1.0 the frame
  is limited on the CPU side, under the proxy by the GPU.
- Render scale 2.0 is a GPU-load proxy on this machine, not lower-spec hardware (R13).

## 8. Density sweep

R7 applies `docs/PERFORMANCE_BUDGETS.md` sections 5.1 and 6: on the recommended profile `high`, on the FLOW
corridor with every reserved item running (all seven layers, simulation, HUD, FLOW effects at their caps and
cues), `--density` doubled from 0.5 at render scale 2.0 until the first point that does not stay inside, and at
render scale 1.0 up to the last density run at render scale 2.0; one cold and three warm runs per point, each
judged on the median of its warm p99 frame times against 4.165 ms. The density-1 points are `baseline` and
`density_1_scale2`. `--density` scales the six scenery counts of the preset and nothing else.

### 8.1 Summary

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.249 (3.239–3.260) | 4.094 (4.073–4.127) | **yes** |
| 1 | 3.193 (3.100–3.294) | 4.221 (4.184–4.222) | no |

**The budget density of the FLOW corridor is 0.5**, below the 4 of entry 2, by the rule of R7: the highest density
at which that point and every lower point stay inside at both render scales. At render scale 2.0 density 0.5 stays
inside by 0.071 ms and density 1 exceeds by 0.056 ms (all three of its warm runs above 4.165 ms), which ends the
sweep at render scale 2.0. At render scale 1.0 density 0.5 (3.249 ms) and density 1 (3.193 ms) stay inside, and the
sweep there ends at density 1, the last density run at render scale 2.0; density 2 and above were run at neither
render scale in this campaign. **Density 1 at render scale 2.0 is a breach of R9 item 3** (section 4.6). The rule
was applied as written; nothing is interpolated or extrapolated.

**The proxy points read more GPU time than in the first repair campaign** (`EV/tables.md`, superseded; same scene,
counts, drawn effects and end hashes): at density 0.5 a render GPU time of 2.7747 against 2.7435 ms and a p99 of
4.094 against 3.984 ms, at density 1 2.8333 against 2.7763 ms and 4.221 against 4.002 ms; the diagnostic build of
the change, run before this campaign, read 4.064 ms at density 4 there (`EV/diag_ki071/`, in no table). The change
of KI-071 hands the GPU the same instances (section 3). Why the render GPU time under the proxy differs between the
sessions by about as much as the margin of the deciding point was not examined (KI-029): this is a reading of the
engine's counters, not a measured cause, and it changes no verdict.

### 8.2 Render scale 1.0

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3.249 (3.239–3.260) | inside (0.916 ms to spare) | 2.0690 (2.0592–2.0771) | 0.5294 (0.5254–0.5309) | 0.8757 (0.8745–0.8765) | 278 (278–278) | 53277 (53275–53277) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |
| 1 | `baseline` | 3.193 (3.100–3.294) | inside (0.972 ms to spare) | 2.0217 (2.0196–2.0465) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 278 (278–278) | 62590 (62590–62590) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |

### 8.3 Render scale 2.0 (GPU-load proxy)

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 4.094 (4.073–4.127) | inside (0.071 ms to spare) | 3.2759 (3.2496–3.2836) | 0.5336 (0.5295–0.5358) | 2.7747 (2.7545–2.7853) | 278 (278–278) | 53276 (53275–53277) | 404 (404–404) | 566 (566–566) | 1137.1 (1137.1–1137.1) |
| 1 | `density_1_scale2` | 4.221 (4.184–4.222) | **exceeds by 0.056 ms** | 3.3403 (3.3391–3.3758) | 0.5329 (0.5295–0.5345) | 2.8333 (2.8290–2.8533) | 278 (278–278) | 62590 (62588–62591) | 404 (404–404) | 566 (566–566) | 1137.1 (1137.1–1137.1) |

- The scenery is instanced: from density 0.5 to 1 the draw calls (278), the objects in a frame (404) and the nodes
  (566) do not change, while the primitives grow from about 53,280 to 62,590.
- At render scale 1.0 the render GPU time grows from 0.8757 to 0.8911 ms while the p99 stays at 3.249 and 3.193
  ms: the frame is limited on the CPU side there. Under the proxy the render GPU time grows from 2.7747 to 2.8333
  ms and the p99 with it (4.094 to 4.221 ms).

## 9. Cold runs, separately

One cold run per configuration (`--clear-shader-cache`, before its warm runs). The cold numbers enter no
decision.

| Configuration | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p99 ms | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` | 1136 / 1165 | 53.9 / 54.0 | 31.2 / 37.3 | 75 / 75 | 2 | 2.0077 | 3.152 | 5.725 | 0 |
| `p01_composition` | 1163 / 1130 | 53.8 / 51.5 | 24.6 / 34.8 | 74 / 74 | 0 | 1.6543 | 2.691 | 5.784 | 0 |
| `layers_1_track` | 1155 / 1122 | 33.9 / 33.7 | 25.7 / 30.7 | 25 / 25 | 0 | 0.8504 | 1.301 | 2.579 | 0 |
| `layers_2_facades` | 1164 / 1132 | 39.1 / 38.4 | 23.6 / 26.4 | 39 / 39 | 0 | 1.0238 | 1.572 | 2.243 | 0 |
| `layers_3_crowd` | 1160 / 1139 | 42.5 / 39.2 | 40.9 / 29.3 | 55 / 55 | 0 | 1.0218 | 1.479 | 2.311 | 0 |
| `layers_4_skyline` | 1156 / 1134 | 40.8 / 41.4 | 26.6 / 33.8 | 55 / 55 | 0 | 1.0722 | 1.594 | 2.881 | 0 |
| `layers_5_train` | 1149 / 1133 | 40.5 / 42.1 | 32.3 / 31.9 | 55 / 55 | 0 | 1.1187 | 1.617 | 3.201 | 0 |
| `layers_6_racers` | 1149 / 1133 | 44.6 / 44.0 | 48.1 / 29.4 | 64 / 64 | 0 | 1.3599 | 1.883 | 2.944 | 0 |
| `layers_7_simulation` | 1165 / 1143 | 44.8 / 43.4 | 69.0 / 44.0 | 64 / 64 | 0 | 1.4030 | 2.193 | 4.573 | 0 |
| `layers_8_hud` | 1138 / 1123 | 48.5 / 50.0 | 25.3 / 31.1 | 68 / 68 | 0 | 1.5221 | 2.466 | 3.664 | 0 |
| `layers_9_fx` | 1155 / 1143 | 51.3 / 51.7 | 44.0 / 36.1 | 74 / 74 | 0 | 1.6700 | 2.711 | 4.957 | 0 |
| `layers_10_flow_fx` | 1146 / 1139 | 53.8 / 55.4 | 54.5 / 33.5 | 75 / 75 | 2 | 2.0143 | 3.191 | 6.713 | 0 |
| `quality_medium` | 1144 / 1136 | 46.7 / 44.5 | 31.3 / 24.3 | 62 / 62 | 2 | 1.7939 | 2.918 | 4.930 | 0 |
| `quality_low` | 1184 / 1143 | 126.1 / 35.5 | 18.9 / 25.2 | 47 / 47 | 1 | 1.6554 | 2.745 | 4.974 | 0 |
| `res_720p` | 1148 / 1128 | 49.1 / 47.8 | 62.3 / 27.0 | 75 / 75 | 2 | 2.0056 | 3.082 | 5.376 | 0 |
| `density_0p5_scale2` | 1187 / 1142 | 87.9 / 84.9 | 33.3 / 37.8 | 75 / 75 | 2 | 3.2075 | 4.025 | 6.030 | 0 |
| `density_1_scale2` | 1151 / 1148 | 84.1 / 86.8 | 37.5 / 37.2 | 75 / 75 | 2 | 3.2988 | 4.097 | 5.799 | 0 |
| `density_0p5_scale1` | 1296 / 1152 | 53.4 / 53.0 | 26.6 / 27.6 | 75 / 75 | 2 | 2.0522 | 3.232 | 6.150 | 0 |
| `d4_p01_composition` | 1142 / 1154 | 54.8 / 51.7 | 37.9 / 39.1 | 74 / 74 | 0 | 1.6993 | 2.799 | 4.604 | 0 |
| `d4_layers_9_fx` | 1158 / 1147 | 55.2 / 52.6 | 42.2 / 29.0 | 74 / 74 | 0 | 1.6977 | 2.744 | 4.625 | 0 |
| `d4_layers_10_flow_fx` | 1149 / 1134 | 53.0 / 53.3 | 91.5 / 31.2 | 75 / 75 | 2 | 2.0134 | 3.183 | 5.091 | 0 |

- **A cold run compiled as many pipelines before the measured interval as the warm runs** of its configuration.
  `--clear-shader-cache` therefore did not reproduce a first start with an empty driver cache (as in entries 1
  and 2); what a player's first launch costs stays unverified.
- **With the FLOW effects, 2 pipelines are compiled inside the measured interval** (1 in `quality_low`), in the
  cold runs and in the warm runs alike (section 4.1); no cold run had a frame above 33 ms (in the table above the
  longest is 6.713 ms, in `layers_10_flow_fx`; the cold race runs stand in section 11).
- **Every configuration becomes ready later than in entry 2**: warm medians of 1122 to 1165 ms against 957 to 996
  ms there, also `layers_1_track`, whose scene holds no item of Phase 02 (1122 ms). So the delay does not come from
  the Phase 02 items of the scene; its cause was not examined (section 14).
- The longest cold start-up values (first frame 126.1 ms of `quality_low`, worst warm-up frame 91.5 ms of
  `d4_layers_10_flow_fx`) lie before the measured interval.

## 10. The budgets

No budget, target or limit of `docs/PERFORMANCE_BUDGETS.md` sections 1 to 8, of the Phase 00 and Phase 01 files
or of the 09 targets was edited, and no count of the corridor was changed. The budgets in force for the corridor
are `budget_phase01_stress_corridor.json` (the Phase 01 values of `docs/PERFORMANCE_BUDGETS.md` section 8, with
the unreserved share as its frame-time limit) and the 09 numbers of `budget_09_reference_targets.json`. The Phase
01 file holds the counts of the Phase 01 composition with no room for an added item (entry 2 section 14 item 6),
so the tool reports a breach for every item that Phase 02 adds to the scene; R9 item 5 and R19 separate those
additions from the Phase 01 quantities (KI-069). The quantities that Phase 02 adds get their own first measured
budgets by R18 (section 10.3; section 9 of `docs/PERFORMANCE_BUDGETS.md`).

### 10.1 Runs against the budget files

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.video_bytes.max`, `nodes.count.max` |
| `d4_p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.max`, `render_counts.objects.mean`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |
| `baseline` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_0p5_scale1` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_0p5_scale2` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `races` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `races_d0p5` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |

The comparison tool ran on 29 argument lists (R12 (a) to (d) with R18 and R19 item 2), each output with its exit
status in `EV/compare_results2.log` (written by `EV/compare_batch.gd`, which calls the tool's own function
`BenchCompare.run`; the log section 14.3): 20 ended with exit status 0, the 9 runs against the Phase 01 file with
exit status 1, none with 2. Three of them were run again with `compare_results.gd` itself (the log section 14.4):
run 1 printed the same lines, runs 10 and 27 the same verdict, exit status and limits breached.

- **`budget_phase01_stress_corridor.json`**: every warm run of `p01_composition` breaches
  `memory.video_bytes.max` (394,297,344 against 394,166,272 bytes) and `nodes.count.max` (517 against 482), and
  nothing else: the HUD feedback of this commit (section 4.5). Every warm run of `d4_p01_composition` breaches six
  limits and every warm `baseline` run eight, each with `frame_time_ms.p99` inside. The values are those of the
  accounting tables of section 10.2. (`density_4_scale1` and `density_4_scale2`, which R12 (b) also names, were
  not run in this campaign: R7.)
- **`budget_09_reference_targets.json`**: the three warm `baseline` runs give `BENCH_BUDGET_OK limits=2
  breaches=0` with exit status 0 (mean FPS 488.65 to 495.16 against at least 120; 1 % low 259.96 to 285.00 FPS
  against at least 90): inside both numbers, for this corridor on this PC and build.
- **`budget_phase02_flow_additions.json`** (the file of R18, section 10.3): every warm run of `baseline`,
  `density_0p5_scale1`, `density_0p5_scale2`, `races` and `races_d0p5` gives `BENCH_BUDGET_OK limits=23
  breaches=0` with exit status 0. The tool itself on the first warm race run at the budget density:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/races_d0p5_warm1.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/races_d0p5_warm1.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=races_d0p5_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=0.5 quality=high render_scale=1 run_kind=warm frames=169809 hash=1d31deb282f3
metric                                               limit  value  headroom  status
-------------------------------------------------  -------  -----  --------  ------
flow_effects.nodes                                  max 40     40         0      ok
flow_effects.instances                             max 496    496         0      ok
flow_effects.effects.SparksTier1.instances_at_end   max 96     96         0      ok
flow_effects.effects.SparksTier2.instances_at_end   max 96     96         0      ok
flow_effects.effects.SparksTier3.instances_at_end   max 96     96         0      ok
flow_effects.effects.PipsTier1.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsTier2.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsTier3.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsUnlit.instances_at_end     max 12     12         0      ok
flow_effects.effects.Trail.instances_at_end         max 80     80         0      ok
flow_effects.effects.Accent.instances_at_end        max 80     80         0      ok
phase02_additions.flow_effects.multimeshes          max 36     36         0      ok
phase02_additions.flow_effects.mesh_surfaces        max 36     36         0      ok
phase02_additions.flow_effects.distinct_materials   max 36     36         0      ok
phase02_additions.hud_layer.nodes                   max 96     96         0      ok
phase02_additions.hud_feedback.nodes                max 28     28         0      ok
phase02_additions.audio.nodes                        max 9      9         0      ok
audio.voice_cap                                      max 8      8         0      ok
audio.voices_max                                     max 5      5         0      ok
phase02_additions.total.nodes                       max 77     77         0      ok
phase02_additions.total.multimesh_instances        max 496    496         0      ok
phase02_additions.total.mesh_surfaces               max 36     36         0      ok
phase02_additions.total.distinct_materials          max 36     36         0      ok
BENCH_BUDGET_OK limits=23 breaches=0
```

### 10.2 The breaches of the Phase 01 file and their accounting (R9 item 5, R19)

R9 item 5 (written before the first campaign) accounts for a breach of the Phase 01 file by the Phase 02
additions of the same row: a census row by the census of the additions in the same result (and, for nodes, the
growth of the HUD layer beyond its 61 nodes of Phase 01), a per-frame or memory row by the layer differences that
add them, measured at density 1. Accounted for means value − additions ≤ limit. A frame-time row gets no
addition (p99 is not additive). R19 replaces it, and its table stands here unchanged beside that of R19:

| Run | Limit | Limit value | Value | Phase 02 additions of the row | Value − additions | Accounted for |
|---|---|---|---|---|---|---|
| `p01_composition_warm1` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `p01_composition_warm1` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `p01_composition_warm2` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `p01_composition_warm2` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `p01_composition_warm3` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `p01_composition_warm3` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `baseline_warm1` | `render_counts.draw_calls.mean` | 267 | 278 | +14 | 264 | yes |
| `baseline_warm1` | `render_counts.draw_calls.max` | 285 | 304 | +26 | 278 | yes |
| `baseline_warm1` | `render_counts.objects.mean` | 346 | 404 | +61 | 343 | yes |
| `baseline_warm1` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `baseline_warm1` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm1` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 9,699,328 | 394,166,272 | yes |
| `baseline_warm1` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `baseline_warm2` | `render_counts.draw_calls.mean` | 267 | 278 | +14 | 264 | yes |
| `baseline_warm2` | `render_counts.draw_calls.max` | 285 | 304 | +26 | 278 | yes |
| `baseline_warm2` | `render_counts.objects.mean` | 346 | 404 | +61 | 343 | yes |
| `baseline_warm2` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `baseline_warm2` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm2` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 9,699,328 | 394,166,272 | yes |
| `baseline_warm2` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `baseline_warm3` | `render_counts.draw_calls.mean` | 267 | 278 | +14 | 264 | yes |
| `baseline_warm3` | `render_counts.draw_calls.max` | 285 | 304 | +26 | 278 | yes |
| `baseline_warm3` | `render_counts.objects.mean` | 346 | 404 | +61 | 343 | yes |
| `baseline_warm3` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `baseline_warm3` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm3` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 9,699,328 | 394,166,272 | yes |
| `baseline_warm3` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |

R19 (written before the first repair campaign's runs; the log section 3) judges the Phase 01 composition at
density 4 as R9 item 5 judges `p01_composition` (item 2), and the breaches of `density_4_scale1` with the additions
measured at density 4 (item 3; this campaign has no such run, so its table in the tables has no row and is not
shown):

| Run | Limit | Limit value | Value | Phase 02 additions of the row | Value − additions | Accounted for |
|---|---|---|---|---|---|---|
| `d4_p01_composition_warm1` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm1` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm1` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm1` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm1` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `d4_p01_composition_warm1` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `d4_p01_composition_warm2` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm2` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm2` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm2` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm2` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `d4_p01_composition_warm2` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `d4_p01_composition_warm3` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm3` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm3` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm3` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm3` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `d4_p01_composition_warm3` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |

| Item | Medians compared at density 1 | Medians compared at density 4 | Primitives: density 1 / density 4 | Objects in frame: density 1 / density 4 | Draw calls: density 1 / density 4 | Highest draw calls: density 1 / density 4 | Highest primitives: density 1 / density 4 | p99 ms: density 1 / density 4 | Frame mean ms: density 1 / density 4 |
|---|---|---|---|---|---|---|---|---|---|
| The FLOW race with its FLOW panel fed | `layers_9_fx` − `p01_composition` | `d4_layers_9_fx` − `d4_p01_composition` | -17 / +240 | +13 / +14 | +2 / +2 | +3 / +2 | +38 / +256 | +0.032 / +0.184 | +0.0091 / +0.0174 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | `d4_layers_10_flow_fx` − `d4_layers_9_fx` | +2003 / +2018 | +47 / +46 | +11 / +12 | +23 / +19 | +2490 / +2352 | +0.381 / +0.266 | +0.3333 / +0.2839 |
| The cues | `baseline` − `layers_10_flow_fx` | `density_4_scale1` − `d4_layers_10_flow_fx` | +0 / not run | +0 / not run | +0 / not run | +0 / not run | +0 / not run | +0.094 / not run | +0.0162 / not run |
| All Phase 02 items of the FLOW corridor | `baseline` − `p01_composition` | `density_4_scale1` − `d4_p01_composition` | +1986 / not run | +60 / not run | +13 / not run | +26 / not run | +2528 / not run | +0.507 / not run | +0.3586 / not run |
| The Phase 01 composition from entry 2 to entry 3 | `p01_composition` − entry 2 `baseline` | `d4_p01_composition` − entry 2 `density_4_scale1` | +22 / +22 | +1 / +1 | +1 / +1 | +1 / +1 | +22 / +22 | +0.124 / +0.085 | +0.0331 / +0.0555 |

| Configuration | Density | Warm runs | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Highest draw calls | Primitives | Highest primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `p01_composition` | 1 | 3 | 1.6631 (1.6628–1.6737) | 2.686 (2.651–2.752) | 0.4703 (0.4701–0.4706) | 0.8926 (0.8887–0.8939) | 265 (265–265) | 278 (278–278) | 60604 (60604–60604) | 68522 (68522–68522) | 344 (344–344) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_9_fx` | 1 | 3 | 1.6722 (1.6546–1.6781) | 2.718 (2.653–2.772) | 0.4693 (0.4682–0.4740) | 0.9009 (0.8967–0.9036) | 267 (267–267) | 281 (281–281) | 60587 (60587–60587) | 68560 (68560–68560) | 357 (357–357) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_10_flow_fx` | 1 | 3 | 2.0055 (1.9945–2.0205) | 3.099 (3.076–3.369) | 0.5144 (0.5093–0.5200) | 0.8986 (0.8942–0.8998) | 278 (278–278) | 304 (304–304) | 62590 (62590–62590) | 71050 (71050–71050) | 404 (404–404) | 557 (557–557) | 385.2 (385.2–385.2) |
| `baseline` | 1 | 3 | 2.0217 (2.0196–2.0465) | 3.193 (3.100–3.294) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 278 (278–278) | 304 (304–304) | 62590 (62590–62590) | 71050 (71050–71050) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |
| entry 2 `baseline` | 1 | 3 | 1.6300 (1.6100–1.6350) | 2.562 (2.497–2.599) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 277 (277–277) | 60582 (60582–60582) | 68500 (68500–68500) | 343 (343–343) | 482 (482–482) | 375.9 (375.9–375.9) |
| `d4_p01_composition` | 4 | 3 | 1.6929 (1.6891–1.6936) | 2.660 (2.626–2.696) | 0.4766 (0.4747–0.4767) | 0.9594 (0.9573–0.9645) | 268 (268–268) | 286 (286–286) | 116492 (116492–116492) | 135414 (135414–135414) | 347 (347–347) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_9_fx` | 4 | 3 | 1.7103 (1.6962–1.7127) | 2.844 (2.772–2.911) | 0.4805 (0.4757–0.4820) | 0.9637 (0.9611–0.9660) | 270 (270–270) | 288 (288–288) | 116732 (116732–116739) | 135670 (135670–135670) | 361 (361–361) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_10_flow_fx` | 4 | 3 | 1.9942 (1.9852–2.0152) | 3.110 (3.074–3.242) | 0.5113 (0.5047–0.5136) | 0.9602 (0.9577–0.9609) | 282 (282–282) | 307 (307–307) | 118750 (118743–118751) | 138022 (138022–138022) | 407 (407–407) | 557 (557–557) | 385.2 (385.2–385.2) |
| entry 2 `density_4_scale1` | 4 | 3 | 1.6374 (1.6254–1.7196) | 2.575 (2.561–3.123) | 0.4620 (0.4611–0.4838) | 0.9563 (0.9550–0.9570) | 267 (267–267) | 285 (285–285) | 116470 (116470–116470) | 135392 (135392–135392) | 346 (346–346) | 482 (482–482) | 375.9 (375.9–375.9) |

- **R9 item 5** counts 30 breaches, all accounted for: 6 of `p01_composition` (its HUD feedback) and 24 of
  `baseline` (the Phase 02 additions).
- **R19 item 2: no Phase 01 quantity of the Phase 01 composition grew at density 4.** It breaches the Phase 01 file
  only by its census additions and the growth of the HUD (value − additions: draw calls 265 and 283 against 267
  and 285, highest primitives 135,354 against 135,392, objects 333 against 346, video memory 394,166,272 against
  394,166,272 bytes, nodes 482 against 482).
- **R19 item 3** has no run (section 4.6 item 2); the density-4 cells of "The cues" and "All Phase 02 items of the
  FLOW corridor" read "not run".
- **What grows with density:** with their caps reached, the FLOW effects add +2003 mean primitives at density 1
  and +2018 at density 4; the FLOW race with its FLOW panel fed adds -17 and +240: the followed racer moves
  otherwise in the FLOW race than in the Phase 01 race (Powerstep lane changes, boosts, the Overdrive), so the
  follow camera sees the scenery that `--density` scales from other places in the same 20 s. This is read from
  the medians, not measured frame by frame. The p99 that the FLOW effects add is +0.381 ms at density 1 and +0.266
  ms at density 4 at render scale 1.0.
- The Phase 01 composition changed from entry 2 to entry 3 by +22 primitives, +1 object and +1 draw call at
  density 1 and at density 4 (the HUD of this commit), inside the HUD growth of R9 item 5; its p99 by +0.124 and
  +0.085 ms.

### 10.3 The quantities that Phase 02 adds (R18)

| Quantity | Path in the result | First measured budget: largest of the nine warm runs of `density_0p5_scale1`, `density_0p5_scale2` and `races_d0p5` | Largest of the six 20 s runs | Largest of the three race runs (330 s) | `baseline` (density 1) | `races` (density 1) | The same in every warm run of the sweep |
|---|---|---|---|---|---|---|---|
| FLOW effects: nodes | `flow_effects.nodes` | 40 | 40 | 40 | 40 | 40 | yes |
| FLOW effects: MultiMesh instances of all effects | `flow_effects.instances` | 496 | 496 | 496 | 496 | 496 | yes |
| FLOW effect `SparksTier1`: instances at the end of the run | `flow_effects.effects.SparksTier1.instances_at_end` | 96 | 96 | 96 | 96 | 96 | yes |
| FLOW effect `SparksTier2`: instances at the end of the run | `flow_effects.effects.SparksTier2.instances_at_end` | 96 | 96 | 96 | 96 | 96 | yes |
| FLOW effect `SparksTier3`: instances at the end of the run | `flow_effects.effects.SparksTier3.instances_at_end` | 96 | 96 | 96 | 96 | 96 | yes |
| FLOW effect `PipsTier1`: instances at the end of the run | `flow_effects.effects.PipsTier1.instances_at_end` | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `PipsTier2`: instances at the end of the run | `flow_effects.effects.PipsTier2.instances_at_end` | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `PipsTier3`: instances at the end of the run | `flow_effects.effects.PipsTier3.instances_at_end` | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `PipsUnlit`: instances at the end of the run | `flow_effects.effects.PipsUnlit.instances_at_end` | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `Trail`: instances at the end of the run | `flow_effects.effects.Trail.instances_at_end` | 80 | 80 | 80 | 80 | 80 | yes |
| FLOW effect `Accent`: instances at the end of the run | `flow_effects.effects.Accent.instances_at_end` | 80 | 80 | 80 | 80 | 80 | yes |
| FLOW effects: MultiMeshes | `phase02_additions.flow_effects.multimeshes` | 36 | 36 | 36 | 36 | 36 | yes |
| FLOW effects: mesh surfaces | `phase02_additions.flow_effects.mesh_surfaces` | 36 | 36 | 36 | 36 | 36 | yes |
| FLOW effects: distinct materials | `phase02_additions.flow_effects.distinct_materials` | 36 | 36 | 36 | 36 | 36 | yes |
| HUD layer: nodes | `phase02_additions.hud_layer.nodes` | 96 | 96 | 96 | 96 | 96 | yes |
| HUD feedback (callouts, boost overlay, offscreen markers): nodes | `phase02_additions.hud_feedback.nodes` | 28 | 28 | 28 | 28 | 28 | yes |
| Cues: nodes (the AudioManager and its voices) | `phase02_additions.audio.nodes` | 9 | 9 | 9 | 9 | 9 | yes |
| Cues: voice cap | `audio.voice_cap` | 8 | 8 | 8 | 8 | 8 | yes |
| Cues: voices playing at once, highest | `audio.voices_max` | 5 | 4 | 5 | 4 | 5 | no |
| All additions: nodes | `phase02_additions.total.nodes` | 77 | 77 | 77 | 77 | 77 | yes |
| All additions: MultiMesh instances | `phase02_additions.total.multimesh_instances` | 496 | 496 | 496 | 496 | 496 | yes |
| All additions: mesh surfaces | `phase02_additions.total.mesh_surfaces` | 36 | 36 | 36 | 36 | 36 | yes |
| All additions: distinct materials | `phase02_additions.total.distinct_materials` | 36 | 36 | 36 | 36 | 36 | yes |

- By R18 (the rule of `docs/PERFORMANCE_BUDGETS.md` section 6, with the race runs at the budget density added
  before the runs; REV-02-PERF-1) and R21 item 6, the budget of each quantity is the largest value that a warm run
  at the budget density 0.5 of this campaign recorded (`density_0p5_scale1`, `density_0p5_scale2` and
  `races_d0p5`, three runs each), marked "first measured budget"; the largest of the six 20 s runs and that of
  the three race runs stand beside it. Every value but one is the same in every warm run of the sweep and of the
  race runs, so it means "this many were present in every run that stayed inside the share"; **no capacity was
  established for them**.
- **The voices at once:** 4 in every 20 s run and 5 in every race run, at density 1 and 0.5; the budget is 5. The
  limit of 4 of the first campaign, from its 20 s runs at density 4, is superseded (KI-070).
- They are written to `resources/benchmark/budget_phase02_flow_additions.json` (23 limits, provisional; schema
  `fourward.benchmark.budget/1`), with the suite `tests/benchmark/test_bench_budget_phase02.gd`; `check_runs.gd`
  checks that each limit equals the value of the runs (`PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23
  provisional=true`). Every value equals that of the first repair campaign at its budget density 2; the file
  names the runs of this campaign. Section 9 of `docs/PERFORMANCE_BUDGETS.md` records them; its sections 1 to 8,
  the Phase 00 and Phase 01 files and the 09 targets stay unchanged.
- The per-frame cost of the additions (draw calls, primitives, objects in a frame, video and texture memory,
  frame time) is reported as the layer differences of section 5 and the additions of section 10.2, not as a
  budget (KI-069).

## 11. A full race and five consecutive races

R10: `races` on the release build (one cold run, three warm runs) and `races_debug` on the debug build (the
same), each with `--warmup=0 --duration=330`; `races_d0p5` (R18, density 0.5, release) serves the budgets of
section 10.3 and enters this section only through the table of section 11.5. The measured interval begins at
scenario time 0, so race 1 is measured from its countdown. A race of four with FLOW lasts 3802 ticks (63.37 s) and
starts again in place: races 1 to 5 are complete in every run, and race 6 begins at about 316.84 s and is cut by
the end of the interval. Per race the recorder keeps its frames, the longest frame that begins inside its first
1.0 s, and the largest and the last snapshot of static memory, video memory, nodes and objects
(`docs/BENCHMARKING.md` section 16.11). The recorder's storage for the whole interval is made before the first
frame and trimmed at its end (KI-061; `recorder_storage` of each result, last column of the growth tables). The
whole-run statistics include the start-up of the scene and stand in these tables only.

### 11.1 Release build, warm runs

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 170699 | 6 | 5 | 1.9332 | 3.149 | 55.268 | 1 | 1 | 1133 | 54.508 | 1 |
| `races_warm2` | 170214 | 6 | 5 | 1.9387 | 3.155 | 24.599 | 0 | 0 | 1153 | 52.784 | 1 |
| `races_warm3` | 171810 | 6 | 5 | 1.9207 | 3.131 | 43.033 | 1 | 0 | 1151 | 52.109 | 1 |

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 | 0.000 | yes | 32646 | 3.177 | 55.268 | 1 | 1 | 55.268 | 384.7 | 566 | 3519 |
| `races_warm1` | 2 | 63.370 | yes | 32784 | 3.112 | 10.322 | 0 | 0 | 10.322 | 384.8 | 566 | 3521 |
| `races_warm1` | 3 | 126.738 | yes | 32724 | 3.197 | 9.982 | 0 | 0 | 9.982 | 384.8 | 566 | 3519 |
| `races_warm1` | 4 | 190.106 | yes | 32762 | 3.155 | 10.387 | 0 | 0 | 10.387 | 384.8 | 566 | 3521 |
| `races_warm1` | 5 | 253.473 | yes | 32809 | 3.129 | 9.450 | 0 | 0 | 9.450 | 384.8 | 566 | 3519 |
| `races_warm1` | 6 | 316.841 | no | 6974 | 3.165 | 8.317 | 0 | 0 | 8.317 | 384.8 | 566 | 3131 |
| `races_warm2` | 1 | 0.000 | yes | 32790 | 3.114 | 24.599 | 0 | 0 | 24.599 | 384.7 | 566 | 3520 |
| `races_warm2` | 2 | 63.370 | yes | 32602 | 3.162 | 9.779 | 0 | 0 | 9.779 | 384.8 | 566 | 3521 |
| `races_warm2` | 3 | 126.737 | yes | 32826 | 3.140 | 9.747 | 0 | 0 | 9.747 | 384.8 | 566 | 3519 |
| `races_warm2` | 4 | 190.106 | yes | 32405 | 3.198 | 9.748 | 0 | 0 | 9.748 | 384.8 | 566 | 3521 |
| `races_warm2` | 5 | 253.473 | yes | 32811 | 3.118 | 8.340 | 0 | 0 | 8.340 | 384.8 | 566 | 3519 |
| `races_warm2` | 6 | 316.841 | no | 6780 | 3.380 | 9.635 | 0 | 0 | 9.635 | 384.8 | 566 | 3131 |
| `races_warm3` | 1 | 0.000 | yes | 32772 | 3.133 | 43.033 | 1 | 0 | 43.033 | 384.7 | 566 | 3519 |
| `races_warm3` | 2 | 63.370 | yes | 32850 | 3.125 | 9.157 | 0 | 0 | 9.157 | 384.8 | 566 | 3521 |
| `races_warm3` | 3 | 126.737 | yes | 32910 | 3.196 | 9.467 | 0 | 0 | 9.467 | 384.8 | 566 | 3519 |
| `races_warm3` | 4 | 190.104 | yes | 33096 | 3.105 | 8.706 | 0 | 0 | 8.706 | 384.8 | 566 | 3521 |
| `races_warm3` | 5 | 253.472 | yes | 33037 | 3.124 | 9.753 | 0 | 0 | 9.753 | 384.8 | 566 | 3519 |
| `races_warm3` | 6 | 316.840 | no | 7145 | 2.896 | 10.093 | 0 | 0 | 10.093 | 384.8 | 566 | 3131 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_warm2` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_warm3` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

- **The full race (race 1, from its countdown to the frame before race 2):** p99 3.114 to 3.177 ms in the three
  warm runs; its longest frame lies in its first second each time (55.268, 24.599 and 43.033 ms).
- **Hitches:** two frames over 33 ms in the three warm release runs, one each in `races_warm1` (55.268 ms, also
  over 50 ms) and `races_warm3` (43.033 ms), both in the first second of race 1.
- **Start stall:** the scene became ready 1133 to 1153 ms after the start of the process, its first frame took
  52.109 to 54.508 ms (outside the measured interval), and the longest frame of race 1's first second took 24.599
  to 55.268 ms (KI-043).
- **Restart stalls:** races 2 to 6 start again in place. The longest frame of their first second took 8.317 to
  10.387 ms; the longest frame of any of these races was 10.387 ms. No restart is a hitch.
- **Memory per race (release):** video memory 384.7 MiB in race 1 and 384.8 MiB from race 2 on (+131,072 bytes,
  once, as in entry 2); 566 nodes in every race; 3519 to 3521 objects in every complete race. The cut race 6
  holds at most 3131 objects (cause not examined); from race 1 to race 5 neither nodes nor objects grow. Static
  memory reads 0 (KI-027).

### 11.2 Release build, cold run

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 170861 | 6 | 5 | 1.9314 | 3.130 | 31.389 | 0 | 0 | 1150 | 53.455 | 1 |

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | 32787 | 3.101 | 31.389 | 0 | 0 | 31.389 | 384.7 | 566 | 3519 |
| `races_cold1` | 2 | 63.370 | yes | 32705 | 3.204 | 10.155 | 0 | 0 | 10.155 | 384.8 | 566 | 3521 |
| `races_cold1` | 3 | 126.737 | yes | 32813 | 3.121 | 8.776 | 0 | 0 | 8.776 | 384.8 | 566 | 3519 |
| `races_cold1` | 4 | 190.105 | yes | 32666 | 3.154 | 10.388 | 0 | 0 | 10.388 | 384.8 | 566 | 3521 |
| `races_cold1` | 5 | 253.472 | yes | 32836 | 3.116 | 10.024 | 0 | 0 | 10.024 | 384.8 | 566 | 3519 |
| `races_cold1` | 6 | 316.840 | no | 7054 | 2.937 | 10.687 | 0 | 0 | 10.687 | 384.8 | 566 | 3131 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

- The cold run has no frame over 33 ms; its longest, 31.389 ms, lies in the first 1.0 s of race 1.

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 | yes | 30407 | 172,736,716 | 172,734,272 | 0 | 24.444 | 566 | 3519 |
| `races_debug_warm1` | 2 | yes | 30237 | 172,752,012 | 172,747,996 | 13,724 | 11.448 | 566 | 3521 |
| `races_debug_warm1` | 3 | yes | 30438 | 172,751,544 | 172,748,680 | 14,408 | 10.468 | 566 | 3519 |
| `races_debug_warm1` | 4 | yes | 30415 | 172,753,404 | 172,749,388 | 15,116 | 10.598 | 566 | 3521 |
| `races_debug_warm1` | 5 | yes | 30414 | 172,752,912 | 172,750,048 | 15,776 | 9.631 | 566 | 3519 |
| `races_debug_warm1` | 6 | no | 6557 | 172,493,136 | 172,492,960 | -241,312 | 9.038 | 566 | 3131 |
| `races_debug_warm2` | 1 | yes | 30415 | 172,736,812 | 172,734,368 | 0 | 36.427 | 566 | 3520 |
| `races_debug_warm2` | 2 | yes | 30253 | 172,751,940 | 172,747,924 | 13,556 | 11.596 | 566 | 3521 |
| `races_debug_warm2` | 3 | yes | 30387 | 172,751,472 | 172,748,608 | 14,240 | 9.413 | 566 | 3519 |
| `races_debug_warm2` | 4 | yes | 30149 | 172,753,332 | 172,749,316 | 14,948 | 10.839 | 566 | 3521 |
| `races_debug_warm2` | 5 | yes | 30280 | 172,752,840 | 172,749,976 | 15,608 | 9.673 | 566 | 3519 |
| `races_debug_warm2` | 6 | no | 6565 | 172,493,064 | 172,492,888 | -241,480 | 8.971 | 566 | 3131 |
| `races_debug_warm3` | 1 | yes | 30300 | 172,736,716 | 172,734,272 | 0 | 55.512 | 566 | 3519 |
| `races_debug_warm3` | 2 | yes | 30260 | 172,752,012 | 172,747,996 | 13,724 | 10.949 | 566 | 3521 |
| `races_debug_warm3` | 3 | yes | 30502 | 172,751,544 | 172,748,680 | 14,408 | 9.953 | 566 | 3519 |
| `races_debug_warm3` | 4 | yes | 30356 | 172,753,404 | 172,749,388 | 15,116 | 11.066 | 566 | 3521 |
| `races_debug_warm3` | 5 | yes | 30477 | 172,752,912 | 172,750,048 | 15,776 | 9.906 | 566 | 3519 |
| `races_debug_warm3` | 6 | no | 6552 | 172,493,136 | 172,492,960 | -241,312 | 11.127 | 566 | 3131 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm2` | 1 and 5 | 16,028 / 15,608 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm3` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

- **KI-061 stays resolved.** The recorder makes its storage for the whole interval before the first frame and
  trims it at the end, so the memory snapshots of the interval do not hold its growth; every run stayed inside its
  reserve. Read directly, the static memory of the engine allocator grows by **15,776 bytes** from race 1 to race
  5 (last snapshot; 16,196 bytes for the largest snapshot) in three of the four runs and by 15,608 bytes in
  `races_debug_warm2`, in the same steps (13,724 bytes at the first restart, 13,556 in `races_debug_warm2`, then
  684, 708 and 660 bytes per race), **inside the 4 MiB** of `docs/BENCHMARKING.md` section 16.5. Entry 2 recorded
  4,445,596 bytes with the growing storage of the recorder; the corridors of entry 2 and of the repair differ, so
  the numbers belong to two scenes.
- In the cut race 6 the static memory lies 241,312 bytes (241,480 in `races_debug_warm2`) below that of race 1
  (cause not examined); nodes do not grow, and objects behave as in the release build.

### 11.4 Debug build, cold run: memory per race (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 30137 | 172,736,716 | 172,734,272 | 0 | 22.582 | 566 | 3519 |
| `races_debug_cold1` | 2 | yes | 30543 | 172,752,012 | 172,747,996 | 13,724 | 11.205 | 566 | 3521 |
| `races_debug_cold1` | 3 | yes | 30326 | 172,751,544 | 172,748,680 | 14,408 | 9.298 | 566 | 3519 |
| `races_debug_cold1` | 4 | yes | 29351 | 172,753,404 | 172,749,388 | 15,116 | 11.036 | 566 | 3521 |
| `races_debug_cold1` | 5 | yes | 29857 | 172,752,912 | 172,750,048 | 15,776 | 11.031 | 566 | 3519 |
| `races_debug_cold1` | 6 | no | 6575 | 172,493,136 | 172,492,960 | -241,312 | 11.273 | 566 | 3131 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

### 11.5 Every run with a frame over 33 ms

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_warm1` | release | 1 | 1 | 55.268 | 1 | yes |
| `races_warm3` | release | 1 | 0 | 43.033 | 1 | yes |
| `races_debug_warm2` | debug | 1 | 0 | 36.427 | 1 | yes |
| `races_debug_warm3` | debug | 1 | 1 | 55.512 | 1 | yes |
| `races_d0p5_warm1` | release | 1 | 0 | 39.070 | 1 | yes |
| `races_d0p5_warm2` | release | 2 | 0 | 46.200 | 3 | no |

Six runs hold seven frames over 33 ms. Six of them, one per run, lie in the first second of the first race of a
process, where the scene has just been created (KI-043), as the two of entry 2 did; two of these are over 50 ms
(`races_warm1` 55.268 ms and `races_debug_warm3` 55.512 ms, one per build; the first repair campaign had none over
50 ms). **One lies in the middle of a race:** the second frame over 33 ms of `races_d0p5_warm2`, 46.200 ms in race
3, not in its first second (its first frame over 33 ms, 43.386 ms, opens race 1). Its cause was not measured. No
restart and no 20 s run has a frame over 33 ms. No budget in force sets a limit on hitches; they are reported as
findings (KI-043).

## 12. The moving-hazard check of the instrument

| Build, simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| debug build, simulation on, 1 | 4 | 0.000002–0.000007 | yes |
| release build, simulation off (kinematic stand-in) | 8 | 0.000001–0.000015 | yes |
| release build, simulation on, 0 | 59 | 0.000000–0.000015 | yes |
| release build, simulation on, 1 | 8 | 0.000002–0.000007 | yes |
| release build, simulation on, 2 | 1 | 0.000005–0.000005 | yes |

- **KI-062 stays resolved.** `BenchStressCorridor.on_measure_end` reads `hazard_error_m()` before
  `finish_interval()` steps the tick after the interval (`tests/benchmark/test_bench_stress_corridor.gd`,
  `test_the_hazard_is_checked_before_the_ticks_after_the_interval`). All 80 runs with the train drawn are within
  0.001 m, also the 13 that step ticks after the interval (8 release runs and 4 debug runs one tick, 1 release run
  two ticks: 0.000002 to 0.000007 m), where entry 2 read 0.166661 to 0.166674 m for the runs that stepped one tick
  after.
- **KI-063 is resolved for entry 3, and corrected for entry 2 by its dated note.** This table names the build of
  each row. The note after entry 2 (2026-12-26) gives the split of its 88 files (84 release, 4 debug) and the count
  of eleven limits with headroom 0; entry 2 itself is not rewritten.

## 13. Entry 3 against entry 2

R12 (a): the medians of both entries on the exported release build, generated by `check_runs.gd` from the warm
result files of `EV2/bench/` and `EV/bench2/`.

| Configuration: entry 3 / entry 2 | p99 ms: entry 2 | p99 ms: entry 3 | Difference | Frame mean ms: entry 2 | Frame mean ms: entry 3 | Difference | Render GPU ms: entry 2 | Render GPU ms: entry 3 | Difference |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` / `baseline` | 2.562 | 3.193 | +0.631 | 1.6300 | 2.0217 | +0.3917 | 0.8864 | 0.8911 | +0.0047 |
| `p01_composition` / `baseline` | 2.562 | 2.686 | +0.124 | 1.6300 | 1.6631 | +0.0331 | 0.8864 | 0.8926 | +0.0062 |
| `layers_1_track` / `layers_1_track` | 1.281 | 1.264 | -0.017 | 0.8428 | 0.8473 | +0.0045 | 0.6107 | 0.6230 | +0.0123 |
| `layers_2_facades` / `layers_2_facades` | 1.539 | 1.579 | +0.040 | 1.0291 | 1.0450 | +0.0159 | 0.8049 | 0.8144 | +0.0095 |
| `layers_3_crowd` / `layers_3_crowd` | 1.555 | 1.532 | -0.023 | 1.0421 | 1.0368 | -0.0053 | 0.8136 | 0.8098 | -0.0038 |
| `layers_4_skyline` / `layers_4_skyline` | 1.573 | 1.576 | +0.003 | 1.0761 | 1.0908 | +0.0147 | 0.8481 | 0.8546 | +0.0065 |
| `layers_5_train` / `layers_5_train` | 1.600 | 1.614 | +0.014 | 1.1197 | 1.1267 | +0.0070 | 0.8530 | 0.8606 | +0.0076 |
| `layers_6_racers` / `layers_6_racers` | 1.998 | 1.997 | -0.001 | 1.3543 | 1.3638 | +0.0095 | 0.8890 | 0.8998 | +0.0108 |
| `layers_7_simulation` / `layers_7_simulation` | 2.000 | 2.140 | +0.140 | 1.3637 | 1.3773 | +0.0136 | 0.8894 | 0.9049 | +0.0155 |
| `layers_8_hud` / `layers_8_hud` | 2.431 | 2.512 | +0.081 | 1.5084 | 1.5404 | +0.0320 | 0.8886 | 0.8966 | +0.0080 |
| `layers_9_fx` / `baseline` | 2.562 | 2.718 | +0.156 | 1.6300 | 1.6722 | +0.0422 | 0.8864 | 0.9009 | +0.0145 |
| `quality_medium` / `quality_medium` | 2.323 | 2.959 | +0.636 | 1.4232 | 1.8038 | +0.3806 | 0.5977 | 0.6050 | +0.0073 |
| `quality_low` / `quality_low` | 2.152 | 2.728 | +0.576 | 1.3020 | 1.6691 | +0.3671 | 0.3801 | 0.4415 | +0.0614 |
| `res_720p` / `res_720p` | 2.546 | 3.163 | +0.617 | 1.6216 | 2.0068 | +0.3852 | 0.5194 | 0.5732 | +0.0538 |
| `density_0p5_scale1` / `density_0p5_scale1` | 2.545 | 3.249 | +0.704 | 1.6263 | 2.0690 | +0.4427 | 0.8773 | 0.8757 | -0.0016 |
| `density_0p5_scale2` / `density_0p5_scale2` | 3.897 | 4.094 | +0.197 | 3.1422 | 3.2759 | +0.1337 | 2.6836 | 2.7747 | +0.0911 |
| `density_1_scale2` / `density_1_scale2` | 3.942 | 4.221 | +0.279 | 3.1973 | 3.3403 | +0.1430 | 2.7282 | 2.8333 | +0.1051 |
| `d4_p01_composition` / `density_4_scale1` | 2.575 | 2.660 | +0.085 | 1.6374 | 1.6929 | +0.0555 | 0.9563 | 0.9594 | +0.0031 |

| Configuration: entry 3 / entry 2 | Quantity | Entry 2 | Entry 3 | Entry 3 minus entry 2 (medians) |
|---|---|---|---|---|
| `baseline` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 3.193 (3.100–3.294) | +0.631 |
| `baseline` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 2.0217 (2.0196–2.0465) | +0.3917 |
| `baseline` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8911 (0.8873–0.8930) | +0.0047 |
| `baseline` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 278.24 (259.96–285.00) | -68.54 |
| `baseline` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.5164 (0.5141–0.5277) | +0.0527 |
| `baseline` / `baseline` | Draw calls | 264 (264–264) | 278 (278–278) | +14 |
| `baseline` / `baseline` | Primitives | 60582 (60582–60582) | 62590 (62590–62590) | +2008 |
| `baseline` / `baseline` | Objects in frame | 343 (343–343) | 404 (404–404) | +61 |
| `baseline` / `baseline` | Nodes | 482 (482–482) | 566 (566–566) | +84 |
| `baseline` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 385.2 (385.2–385.2) | +9.3 |
| `p01_composition` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 2.686 (2.651–2.752) | +0.124 |
| `p01_composition` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 1.6631 (1.6628–1.6737) | +0.0331 |
| `p01_composition` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8926 (0.8887–0.8939) | +0.0062 |
| `p01_composition` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 329.20 (270.72–338.40) | -17.58 |
| `p01_composition` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.4703 (0.4701–0.4706) | +0.0066 |
| `p01_composition` / `baseline` | Draw calls | 264 (264–264) | 265 (265–265) | +1 |
| `p01_composition` / `baseline` | Primitives | 60582 (60582–60582) | 60604 (60604–60604) | +22 |
| `p01_composition` / `baseline` | Objects in frame | 343 (343–343) | 344 (344–344) | +1 |
| `p01_composition` / `baseline` | Nodes | 482 (482–482) | 517 (517–517) | +35 |
| `p01_composition` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 376.0 (376.0–376.0) | +0.1 |

The comparison tool compared the second warm run of each side, the runs fixed by R12 before the runs (the log
section 14.4; exit status 0):

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/baseline_warm2.json
BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/baseline_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=9893 hash=9ce9234277b4
condition differs: preset: stress_representative -> stress_flow
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63     2.0217      +0.3917   +24.03
frame_time_ms.median                                    ms      1.558      1.961       +0.403   +25.87
frame_time_ms.p95                                       ms      2.217      2.741       +0.524   +23.64
frame_time_ms.p99                                       ms      2.562        3.1       +0.538      +21
frame_time_ms.max                                       ms      4.547      5.224       +0.677   +14.89
frame_time_ms.mean_fps                                 FPS     613.49     494.64      -118.85   -19.37
frame_time_ms.one_percent_low_fps                      FPS     346.78        285       -61.78   -17.82
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.5164      +0.0527   +11.37
render_cpu_ms.p95                                       ms      0.576      0.675       +0.099   +17.19
render_gpu_ms.mean                                      ms     0.8864     0.8911      +0.0047    +0.53
render_gpu_ms.p95                                       ms      0.901      0.907       +0.006    +0.67
physics.time_ms.max                                     ms      0.048      0.065       +0.017   +35.42
render_counts.draw_calls.mean                        calls        264        278          +14     +5.3
render_counts.draw_calls.max                         calls        277        304          +27    +9.75
render_counts.primitives.mean                   primitives      60582      62590        +2008    +3.31
render_counts.primitives.max                    primitives      68500      71050        +2550    +3.72
render_counts.objects.mean                         objects        343        404          +61   +17.78
nodes.count.max                                      nodes        482        566          +84   +17.43
colliders.collision_shapes                          shapes         12         12            0        0
colliders.physics_bodies                            bodies          4          4            0        0
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  394166272  403865600     +9699328    +2.46
memory.texture_bytes.max                             bytes  310738944  311001088      +262144    +0.08
memory.buffer_bytes.max                              bytes   30453828   30524748       +70920    +0.23
pipeline_compilations.during_warmup.total        pipelines         74         75           +1    +1.35
pipeline_compilations.during_measurement.total   pipelines          0          2           +2        -
startup.composition_build_ms                            ms    107.224    231.526     +124.302  +115.93
startup.first_frame_ms                                  ms     51.497     53.953       +2.456    +4.77
startup.worst_warmup_frame_ms                           ms      22.94     49.744      +26.804  +116.84
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

- `EV2/bench/baseline_warm2.json` against `EV/bench2/p01_composition_warm2.json`: `conditions: the same in both
  runs`, `BENCH_COMPARE_OK metrics=31 condition_differences=0`; p99 2.562 to 2.651 ms (+0.089), frame mean 1.63
  to 1.6628 ms, render CPU time 0.4637 to 0.4706 ms, +1 draw call, +22 primitives, +1 object, +35 nodes, +131,072
  bytes of video memory, composition build 107.224 to 103.333 ms (`EV/compare_results2.log`, run 2).
- **The Phase 01 composition costs at this commit about what it cost in entry 2**: +0.124 ms of p99 and +0.0331
  ms of mean frame time in the medians; its additions are the HUD feedback (35 nodes, 1 draw call, 1 object). The
  configurations `layers_1_track` to `layers_6_racers` are within -0.023 to +0.040 ms of p99 of entry 2: no drift
  of the scenery between the two campaigns that three runs resolve. `layers_7_simulation` (+0.140 ms) steps the
  FLOW race instead of the race of Phase 01.
- **The FLOW corridor with its effects at their caps costs +0.631 ms of p99 and +0.3917 ms of mean frame time**
  over the `baseline` of entry 2, with nearly the same render GPU time (+0.0047 ms): the cost of the FLOW items,
  on the CPU side (section 5.3). It has 14 draw calls, 61 objects in a frame, 84 nodes and 9.3 MiB of video memory
  more, two pipeline compilations inside the measured interval, and a composition that takes about 124 ms longer
  to build (231.526 against 107.224 ms in the runs compared).
- At render scale 1.0, where the CPU side limits the frame, every configuration with the FLOW effects and the cues
  is 0.576 to 0.704 ms of p99 above entry 2; under the proxy, where the GPU limits it, +0.197 ms at density 0.5 and
  +0.279 ms at density 1.

## 14. Open issues

Lists, not tables: every table of this entry is a table of `EV/tables2.md`.

1. **The performance gate of Phase 02 is blocked** (section 4.6; R9 item 3; KI-071). Under the proxy at density 1
   the FLOW corridor exceeds the unreserved share by 0.056 ms. The change of KI-071 lowered the CPU cost of the
   FLOW effects; under the proxy the frame waits for the GPU, and its render GPU time differed between the
   campaigns by about the margin (section 8.1). Proposed follow-up: a task that (a) separates the GPU part of the
   FLOW items under the proxy (the transparent particles at four times the pixels, the boost field of view over
   the dense scenery, the overlays) and lowers it inside the scope of the effects, keeping every pinned hash, and
   (b) fixes, before its runs, how many warm runs decide a point whose margin lies within the spread between
   sessions (KI-029); then exports both builds again and repeats every run by these rules. Or the gate review
   decides on the evidence. No limit, budget, target or count is changed in either case.
2. **The FLOW effects at their caps** cost +0.381 ms of p99 at density 1 (section 5.3; +0.645 ms before the change
   of KI-071), on the CPU side outside the measured render times at render scale 1.0. The cost of each effect is
   not separated (one switch for all of them; no profiler, KI-006).
3. **The Phase 01 file has no room for the items of Phase 02** (KI-069; section 10). Its per-frame and census
   limits are breached by every run that holds an item of Phase 02, also by the Phase 01 composition of this
   commit (its HUD feedback). Reading those breaches needs the accounting of R9 item 5 and R19. Proposed
   follow-up: the next derivation of the corridor's scene budgets, with the FLOW items running, by the method of
   `docs/PERFORMANCE_BUDGETS.md` section 6.
4. **The margins at the deciding points are narrow** (KI-029): under the proxy density 0.5 stays inside by 0.071
   ms and density 1 exceeds by 0.056 ms, and the same points read 0.110 to 0.219 ms more p99 than in the first
   repair campaign. A repeat could move the budget density.
5. **The benchmark effect clocks are faster than the shipped ones** (section 4.3), so the drawn counts of this
   entry are the caps, which the shipped clocks do not reach (18 of 24 sparks and 13 of 20 accents per racer).
   What the shipped effects cost in a race is at most what is measured here; it is not measured separately.
6. **Two pipeline compilations inside the measured interval** in every run with the FLOW effects (sections 4.1 and
   9). No frame over 33 ms results; which draw compiles them was not examined. The warm-up of the scene change
   (Phase 09) is the designed place to absorb them.
7. **Every scene becomes ready later than in entry 2** (warm medians 1122 to 1165 ms against 957 to 996 ms;
   section 9), also the track-only scene; the cause was not examined.
8. **The first second of the first race of a process holds the longest frames** (24.599 to 55.268 ms in the warm
   release race runs; two frames over 50 ms, one per build; section 11.5; KI-043), as in entry 2. **One frame over
   33 ms lies in the middle of a race** (`races_d0p5_warm2`, race 3, 46.200 ms); its cause was not measured. No
   restart has a long frame.
9. **No RAM figure in a release build** (KI-027); the debug build is the labelled memory source.

## 15. Unverified, blocked, or not applicable yet

- **The performance gate of Phase 02:** **BLOCKED** (section 4.6; section 14 item 1; KI-071).
- **The game meeting the 120 FPS target of 09** (8.33 ms, 1 % low of at least 90 FPS) on the reference PC: **not
  claimed**. The prototype corridor with FLOW stays inside both numbers on the reference PC with the release build
  (section 4.6, R9 item 4); the finished game has athletes, card effects, networking and production art that this
  corridor does not have.
- **Lower-spec configuration** (stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS): **unverified, external,
  BLOCKED** (EXT1; KI-003). The `low` profile on the reference PC (p99 2.728 ms, section 6) and render scale 2.0
  (section 7) are labelled proxies, not lower-spec hardware.
- **Representative midrange PC:** **unverified, BLOCKED** (EXT1; KI-004; D-025 names the hardware classes as an
  assumption, and no such machine exists).
- **Platform GPU and CPU profilers and the interactive Godot profiler:** **BLOCKED** (KI-006); every value is the
  engine's own monitor or render time.
- **Which part of the FLOW items costs the GPU time under the proxy, and why that time differs between the
  campaigns:** **unverified** (section 8.1).
- **The cause of the frame over 33 ms in the middle of race 3 of `races_d0p5_warm2`:** **unverified** (section
  11.5).
- **Network rates:** **not applicable yet** (Phase 05). **Championship scenario:** **not applicable yet** (Phase
  06; KI-023).
- **Load stalls of the application's scene changes:** **not measurable yet**; the start and restart stalls of
  section 11 are those of this benchmark scene (KI-023).
- **RAM of the process in a release build:** **unverified** (KI-027).
- **Voices at once beyond 5:** **unverified**; another sequence of FLOW events could overlap more cues (the cap is
  8).
- **What the cues sound like to a person:** **unverified** (KI-007); this entry measures their voices, nodes and
  cost only.
- **The unmeasured part of the reserved share** (2.586 ms for card effects, networking and the final athletes):
  **unverified assumption** (A-053). Phases 05, 07 and 09 measure those items.
- **A player's first launch with an empty driver cache:** **unverified** (section 9).
- **Other load on the machine during the runs:** **unverified.** A worker cannot see other processes; every run had
  the focus, and no two runs overlapped beyond the 1 s tolerance of the check (section 3); the runs were started
  one after the other.
- **Whether `high` is the "visually faithful recommended preset" of 09:** **unverified** (the visual gates of
  Phase 08).
- **Export through `tools/dev/export`:** **not run** (denied; KI-030); the engine command of A-042 was used.
- **The units of the render-time values and of the primitives monitor:** **unverified** (KI-025).
- **Independent review of this entry:** **not done yet**: the review of task `02-phase02-performance-fix1-1` and
  the Phase 02 gate.

# Entry 3 addendum (2026-12-26): the third repair campaign of the Phase 02 measurement (D-029), exported release build

## 1. Scope of this addendum

- **Date and commit.** Measured and written on 2026-12-26 by task `02-phase02-performance-fix1-2`, the follow-up
  repair of the Phase 02 performance measurement that decision D-029 (owner delegate) scheduled after task
  `02-phase02-performance-fix1-1` stopped blocked on one breach of gate criterion G6 (KI-071). The runs were made at
  commit `03bc28aa10e0f529f6db56ccdad520eb70d3f15f`: `git rev-parse HEAD` gives it, and `git log` shows that it was
  committed at 2026-12-26T16:09:15Z, with no later commit, before the export of the builds, their preflight runs
  (started 17:22:40 UTC) and the first measured run (scene ready 17:23:19 UTC). **The working tree also held the uncommitted files of the three tasks
  of this measurement**: those that entry 3 section 1 lists, and the changes of this repair, all made before the
  export: the diagnostic arguments `--phase02-off`, `--part-costs` and `--phase02-toggle` of the harness (additions;
  `docs/BENCHMARKING.md` section 16.14), the change of the FLOW effects (`scripts/racers/racer_effects.gd`,
  `scripts/racers/racer_effects_model.gd` and the new shaders `assets/effects/racer_effect_spark.gdshader` and
  `racer_effect_fade.gdshader`) and of the offscreen markers (`scripts/ui/hud_offscreen_markers.gd`,
  `scripts/ui/race_hud.gd`), with their tests (`tests/racers/test_racer_effects.gd`,
  `tests/racers/probe_effects_cost.gd`, `tests/benchmark/test_bench_flow_corridor.gd`). No script, scene or resource
  that the builds load changed after the export (R22 item 2). Changed after the last rendered run: the evidence
  tools of EV, the two counts of distinct materials of `resources/benchmark/budget_phase02_flow_additions.json` (36
  to 24) with the text checks of `tests/benchmark/test_bench_budget_phase02.gd`, this addendum, section 9 of
  `docs/PERFORMANCE_BUDGETS.md`, and the updates of `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md`. The
  supervisor's own ledger files under `development/autonomy/` were modified as well. `project.godot` and
  `export_presets.cfg` did not differ from the commit.
- **What this addendum replaces.** Entry 3 above stays as it was written: it reports the second repair campaign.
  This addendum reports **the third repair campaign**, which measured every configuration again on new builds.
  **Where a number or a verdict of this addendum differs from entry 3, this addendum replaces it.** Every table of
  sections 2 to 13 below comes from the third repair campaign; entry 3 and its first two campaigns are quoted only
  as superseded (section 1.1).
- **What was measured.** The corridor of entry 3 section 1, unchanged: preset `stress_flow`, every count of
  `stress_representative`, the four racers on the real `RaceSimulation` with FLOW at 60 ticks per second on the four
  recorded scripts, the FLOW effects drawn at what the four racers can show at once in every tier (rule R17), the
  FLOW feedback of the HUD, the boost field of view and the cues, with the benchmark tunables of
  `resources/benchmark/`. No cap, count, tunable, script, course or gameplay value changed. It is a performance
  prototype with temporary assets, on one machine, the reference PC (section 2). **Every gate number comes from the
  exported release build** (TD-020); the exported debug build ran one configuration, as the labelled memory source
  (KI-027). The editor binary ran the tools, the diagnostic probes of section 5.5 and `tests/race/step_cost.gd`,
  whose numbers stand in one table labelled "headless editor binary" (section 5.4).
- **What this repair did.** (1) It isolated the cost of each Phase 02 item under the render-scale 2.0 proxy at
  density 1 on two diagnostic builds (section 5.5): drawing all eight drawn items costs 0.0226 ms of render GPU
  time, and the long frames of the proxy were frames that the main thread made long, mostly by the update of the
  FLOW effects (172.8 µs per frame) and the offscreen markers (47.4 µs). (2) It lowered that cost at the root (section
  3): the FLOW effects are animated on the GPU from the data of their birth, and their instances are written only
  when a particle is born or dies; the markers keep their measures. In a probe of the editor binary the update of
  the FLOW effects of four racers fell from 235.1 to 90.8 µs per frame (mean), and the same frames look the same
  (0, 1, 0 and 4 of 921,600 pixels differ). (3) It wrote rule R22, the decision rule for close points, before the
  export. (4) It exported both builds again and repeated every run of the campaign by R16 to R22.
- **The outcome: gate G6 is not passed** (rule R20; section 4.6). **R9 items 1 to 4 have no breach**: the breach of
  the proxy that D-029 scheduled this repair for is not seen (density 1 at render scale 2.0: median of nine warm
  p99 values 3.955 ms against 4.165 ms; in the second repair campaign 4.221 ms), and the budget density is 4, as in
  Phase 01. **R19 item 3 gives one breach**: the sweeps reached density 4 at render scale 1.0 again, and one row of
  `density_4_scale1` is not accounted for by the additions measured at density 4: the highest draw calls of
  `density_4_scale1_warm3`, 311 against the Phase 01 limit 285, of which the additions account for 24, so 287 > 285.
  G6 is recorded as not passed (OPEN, KI-071). Nothing was relaxed to pass: no limit, budget, target, statistic or
  count of the corridor changed.
- **What this addendum does not say.** It does not say that the game meets a target of 09. Every statement below is
  limited to the prototype corridor, the reference PC and the build type that its table names. The lower-spec and
  midrange targets of 09 are unverified (section 15).
- **Runs.** 144 measured runs, each a process of its own: 140 on the exported release build (29 configurations,
  each with one cold run and three warm runs: the 25 of rule R4 that the sweeps of R7 called for, `races_d4` of rule
  R18 and the 3 of rule R19; and 24 extra warm runs, six for each of the four close points of R22, in blocks 2 and
  3) and 4 on the exported debug build (`races_debug`: one cold run, three warm runs). Every run gave `valid=true` at its first
  attempt; no run failed, none was invalid, none was repeated, none was dropped (`RUN_INTEGRITY files=144 problems=0
  not_counted=0 log_result_lines=144/144 log_commands=144/144 same_machine_record=144/144`, the log section 9.4).
  Every result file is kept and indexed: `EV/bench3/INDEX.md` (140 files) and `EV/bench3_debug/INDEX.md` (4 files).
  Two preflight runs of 3 s (`EV/preflight3/`) checked both builds before the first measured run; the diagnostic
  runs of `EV/diag_gpu02/` and `EV/diag_gpu02b/` (section 5.5) came before the change and the rule. Neither are
  measurements of the plan, and they enter no table.
- **How to read a cell.** `median (min–max)` over the warm runs of one configuration (nine for each close point of
  R22, three for every other configuration); the median is taken by nearest rank, so it is always a measured run.
  Cold runs stand in tables of their own. Release and debug numbers stand in tables of their own, except the lists
  of facts that hold in both builds (the FLOW events, the end hashes, the effects at their caps and the cues,
  section 4) and two lists of instrument facts (sections 11.5 and 12); their rows or titles name the build.

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_02.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry of
`development/autonomy/DECISIONS.md`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **EV** is
`development/autonomy/evidence/02-phase02-performance-fix1-2` (this repair); **EVF1** is
`development/autonomy/evidence/02-phase02-performance-fix1-1` (entry 3 and the first repair campaign); **EV3** is
`development/autonomy/evidence/02-phase02-performance` (the first campaign); **EV2** is
`development/autonomy/evidence/01-performance-baseline` (entry 2); **the log** is `EV/COMMANDS.md`; **R1** to **R14**
are the rules of `EV3/COMMANDS.md` section 7, **R16** to **R20** those of `EVF1/COMMANDS.md` section 3 and **R21**
that of its section 12 (entry 3 section 1); **R22** is the rule of the log, section 6.2, written before this
campaign's export and its first measured run; **the tables** is `EV/tables3.md`, written by `EV/check_runs.gd` from
the result files. Every table of sections 2 to 13 is copied from it unchanged by `EV/compose_docs.gd`, and
`check_runs.gd` checks that every table row of this addendum and of section 9 of `docs/PERFORMANCE_BUDGETS.md` is
one of its rows (`DOCUMENT_CHECK`, the log section 9.7). The **unreserved share** is 4.165 ms: one half of the 8.33
ms frame of 09 (A-041, confirmed by the measured cost of the reserved items in A-053 and again in section 5.3).

### 1.1 The earlier campaigns (superseded)

Kept for the record only; no number of them enters a table of this addendum.

- **The first campaign** and **the first repair campaign**: entry 3 section 1.1 (budget density 4 with effects
  that never reached their caps, and budget density 2 with a breach of R9 item 3 at density 4 and one of R19 by the
  p99 of `density_4_scale1_warm2`).
- **The second repair campaign** (entry 3 above; `EVF1/tables2.md`; 92 runs on
  `builds/perf_phase02_fix2/perf_phase02_fix2.exe` and 4 on its debug build, after the first change of KI-071): a
  `baseline` p99 of 3.193 ms, a cost of the FLOW effects of +0.381 ms of p99, a cost of the reserved items of 1.579
  ms, a budget density of 0.5 (density 1 at render scale 2.0 above the share: median warm p99 4.221 ms, 4.184 to
  4.222 ms, a breach of R9 item 3), no breach of R19 (item 3 had no run: R7 ended the sweeps at density 1) and 36
  distinct materials of the FLOW effects. Its gate was recorded as blocked. Its result files stay in `EVF1/bench2/`
  and `EVF1/bench2_debug/`.

## 2. Hardware and configuration

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, exported release build (140 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
| Godot version and build type, exported debug build (4 files) | 4.8-stable (official); build type `debug`; `OS.is_debug_build()` true; editor build false | the same four paths |
| Renderer and driver | forward_plus on d3d12, API 12_0 | `context.rendering_method`, `context.rendering_driver`, `context.gpu_api_version` |
| Audio driver of the cues | WASAPI | `audio.driver` |
| Resolution | root viewport and window 1920x1080, windowed; 1280x720 in the 4 `res_720p` runs | `context.root_viewport_size`, `context.window_size`, `context.window_mode` |
| VSync and frame cap | VSync disabled; `Engine.max_fps` 0 (no cap) | `context.vsync_mode`, `context.max_fps` |
| Ticks per second | 60: engine physics and the race simulation (TD-041) | `context.physics_ticks_per_second`, `simulation.ticks_per_second` |
| Seed, warm-up, measured interval | 20261222; 5 s and 20 s; 0 s and 330 s in the 8 race runs | `context.seed`, `run.warmup_seconds`, `run.duration_seconds` |

One machine record in all 144 result files (`same_machine_record=144/144`). The builds were exported by the engine
command of A-042 (`tools/dev/export` was denied; KI-030): `tools/dev/godot --headless --export-release "Windows
Desktop" builds/perf_phase02_fix3/perf_phase02_fix3.exe` and `--export-debug "Windows Desktop"
builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`, both with exit status 0 (the log section 7.0).

## 3. Method

- **Rules.** R1 to R14, R16 to R20 and R21 apply unchanged (entry 3 section 3). **R22** (the log section 6.2) was
  written in session 4 of this repair, after the change below and before any build of this campaign was exported or
  any run of it measured. It names the builds, folders and log of the campaign and adds the decision rule for close
  points: a point judged by R9 items 1 to 3 is *close* when the median of its first three warm p99 values lies
  within S = 0.496 ms of 4.165 ms (3.669 to 4.661 ms); a close point gets three more warm runs in block 2, right
  after the configurations of R19, and three more in block 3, at the start of a later worker session, and stays
  inside when the median of all nine warm p99 values is at most 4.165 ms. S is the largest difference between two
  worker sessions of the median warm p99 of one configuration on one diagnostic build, measured by a logged script
  before the rule (the configuration `l10` of `diag_gpu02`, `--audio=off` as in `layers_10_flow_fx`: 4.415
  against 3.919 ms; the log section 6.1). R22 changes no limit (4.165 ms), no statistic (the median of the warm p99) and no earlier rule; it was not
  changed after any outcome.
- **The change measured (KI-071, second step; the log section 5).** An instance of a FLOW effect now holds its
  particle as it was born (transform, colour, and as custom data the velocity and the birth time of a spark, or the
  birth time of a streak or band). `racer_effect_spark.gdshader` moves a spark by the same ballistic arithmetic as
  `RacerEffectsModel.spark_position` and fades it; `racer_effect_fade.gdshader` fades streaks and bands. Both are
  unshaded, alpha-blended, drawn on both faces and cast no shadows, as the materials before. Each racer has one
  shader material of each kind, given the drawn race time once per frame. A pool is written only in a frame in which
  one of its particles was born or died; when its ring is full, only the born slots are written; a buffer is handed
  to the renderer only when it changed. The pips keep their material and set their colours once. The offscreen
  markers read their theme measures once and reuse one array of keep-out rectangles. Caps, counts, drawn instances,
  the simulation and every pinned hash are unchanged (sections 4.2 and 4.3).
- **The pictures.** The effects are temporary art. The same four frames of a fixed-step capture (charge 1 skid,
  charge 2 with a boost, charge 3 with the Overdrive and the accent band) were drawn before the change and after it:
  0, 1, 0 and 4 of 921,600 pixels differ (single pixels at the edge of a shape, largest level 214 and 233); the
  drawn counts are the same (the log section 5.3; `EV/captures_before/`, `EV/captures_after3/`,
  `EV/captures_diff/`). No visible change of the FLOW feedback.
- **Order and sessions.** Block 1 in the order of R16 item 5 (sessions 4 and 5 of this repair), block 2 (session 5)
  right after the three configurations of R19, `races` and `races_debug` after it (session 5), block 3 at the start of
  session 6, then `races_d4` and the step cost. The four close points were `density_0p5_scale2`, `density_1_scale2`,
  `density_2_scale2` and `density_4_scale2`; no other point was close. First scene ready 2026-12-26T17:23:19Z, last
  19:52:14Z. The run form, the conditions and the copy of the files are those of entry 3 section 3 with the build
  names of this campaign (the log section 7). The smallest gap between two runs, -0.208 s, lies inside the
  one-second resolution of `run.started_utc` (only a gap below -1 s counts as an overlap).
- **The tables of the rules.** The title of the table of section 4.6 keeps the wording of the earlier tools; in
  this campaign every run stands in section 7 of the log, and the rules in the sections named above.

## 4. The baseline configuration

`baseline` is the FLOW corridor at density 1, render scale 1.0, profile `high`, with every layer, the FLOW effects
and the cues on.

### 4.1 The metric list of 09

| Metric | Path in the result | Median (min–max) of 3 warm runs |
|---|---|---|
| Frame time: mean, ms | `frame_time_ms.mean` | 1.9289 (1.9282–1.9429) |
| Frame time: median, ms | `frame_time_ms.median` | 1.853 (1.847–1.857) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 2.618 (2.600–2.651) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 2.995 (2.974–3.095) |
| Frame time: maximum, ms | `frame_time_ms.max` | 5.329 (5.252–5.813) |
| Mean FPS | `frame_time_ms.mean_fps` | 518.44 (514.69–518.62) |
| 1 % low FPS: 1000 / mean of the slowest 1 % of the frame times | `frame_time_ms.one_percent_low_fps` | 302.64 (287.08–304.98) |
| Frames in the slowest 1 % | `frame_time_ms.one_percent_low_samples` | 104 (103–104) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| CPU, main thread: process time monitor, highest snapshot, ms | `process_time_monitor_ms.max` | 5.284 (5.210–5.710) |
| CPU, rendering: render CPU time of the root viewport, mean of a run, ms | `render_cpu_ms.mean` | 0.5153 (0.5151–0.5186) |
| CPU, rendering: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.687 (0.676–0.698) |
| GPU: render GPU time of the root viewport, mean of a run, ms | `render_gpu_ms.mean` | 0.8915 (0.8868–0.8937) |
| GPU: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.907 (0.903–0.909) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.059 (0.052–0.070) |
| Simulation ticks per second | `simulation.ticks_per_second` | 60 (60–60) |
| Simulation step inside a rendered frame: mean per tick, us | `simulation.step_usec.mean_usec` | 201.13 (198.56–203.99) |
| Simulation step: 99th percentile per tick, us | `simulation.step_usec.p99_usec` | 415 (414–422) |
| Simulation step: mean per drawn frame, us | `simulation.step_usec.mean_per_frame_usec` | 23.266 (22.979–23.777) |
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 279 (278–279) |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 304 (304–304) |
| Visible primitives (engine monitor): mean of a run | `render_counts.primitives.mean` | 62592 (62592–62592) |
| Visible primitives: highest snapshot | `render_counts.primitives.max` | 71050 (71050–71050) |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 404 (404–404) |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 566 (566–566) |
| Engine objects: highest snapshot | `nodes.objects.max` | 3207 (3207–3207) |
| Collision shapes | `colliders.collision_shapes` | 12 (12–12) |
| Physics bodies | `colliders.physics_bodies` | 4 (4–4) |
| Active colliders: active physics objects, highest snapshot | `colliders.active_objects_max` | 0 (0–0) |
| Collision pairs: highest snapshot | `colliders.collision_pairs_max` | 0 (0–0) |
| RAM: static memory of the engine allocator, highest snapshot, MiB | `memory.static_bytes.max` | 0.0 (0.0–0.0); a release build reports 0 (KI-027): the memory source is the debug build |
| VRAM: video memory as the engine reports it, highest snapshot, MiB | `memory.video_bytes.max` | 384.4 (384.4–384.4) |
| Texture memory, MiB | `memory.texture_bytes.max` | 296.6 (296.6–296.6) |
| Buffer memory, MiB | `memory.buffer_bytes.max` | 29.1 (29.1–29.1) |
| Audio voices playing at once: highest | `audio.voices_max` | 4 (4–4) |
| Pipeline compilations inside the measured interval | `pipeline_compilations.during_measurement.total` | 6 (6–6) |
| Frames measured | `frame_time_ms.samples` | 10369 (10295–10374) |
| Network rates | `network.status` | recorded as "not applicable before Phase 05: no networking exists yet" |

### 4.2 The FLOW race and the end of the simulation

| Run | Build | Measured s | FLOW grants (racers 0 / 1 / 2 / 3) | Perfect actions | Powerstep qualified | Mini-turbos | Boosts | Overdrives | Hits | Falls | Hash tick | End state hash |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `baseline_cold1` | release | 20.002 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm1` | release | 20.002 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm2` | release | 20.000 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm3` | release | 20.003 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `races_cold1` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm1` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm2` | release | 330.002 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm3` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_cold1` | debug | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm1` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm2` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm3` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |

| Configuration | Preset | Runs | Hash tick | Distinct end hashes | End state hash |
|---|---|---|---|---|---|
| `baseline` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `layers_7_simulation` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `layers_8_hud` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `quality_medium` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `quality_low` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `res_720p` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_0p5_scale2` | `stress_flow` | 10 | 1500 | 1 | `6269d44a609a07bb` |
| `density_1_scale2` | `stress_flow` | 10 | 1500 | 1 | `6269d44a609a07bb` |
| `density_2_scale2` | `stress_flow` | 10 | 1500 | 1 | `6269d44a609a07bb` |
| `density_4_scale2` | `stress_flow` | 10 | 1500 | 1 | `6269d44a609a07bb` |
| `density_8_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_0p5_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_2_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_4_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_8_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `races` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_debug` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_d4` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `d4_p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `d4_layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `d4_layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |

Each racer earns 9 FLOW grants, 6 perfect actions, 3 qualified Powersteps and 1 Overdrive in a 20 s run, and in a
race run of 330 s 129 FLOW grants, 83 perfect actions, 46 qualified Powersteps, 5 mini-turbos, 20 boosts and 5
Overdrives, the same for the four racers and in both builds; hits 0 and falls 0 in every run. Every configuration has one end state hash in all its runs, cold and warm,
with the same seed: `6269d44a609a07bb` for the FLOW corridor at tick 1500, `0df40f960ff48989` for the Phase 01
composition and `1a1bcb1655b9c436` for the race runs at tick 19800 in both builds, the same hashes as entry 3.

### 4.3 The FLOW effects at their caps

| Effect | Cap per racer | Instances at build | Instances at the end of the run | Drawn at once, all racers: highest of any run | Constant in every run |
|---|---|---|---|---|---|
| `SparksTier1` | 24 | 96 | 96 | 96 | yes |
| `SparksTier2` | 24 | 96 | 96 | 96 | yes |
| `SparksTier3` | 24 | 96 | 96 | 96 | yes |
| `PipsTier1` | 3 | 12 | 12 | 4 | yes |
| `PipsTier2` | 3 | 12 | 12 | 8 | yes |
| `PipsTier3` | 3 | 12 | 12 | 12 | yes |
| `PipsUnlit` | 3 | 12 | 12 | 12 | yes |
| `Trail` | 20 | 80 | 80 | 80 | yes |
| `Accent` | 20 | 80 | 80 | 80 | yes |
| All effects (`flow_effects.instances`, nodes `flow_effects.nodes`) | – | 496 | 496 | nodes 40 | yes |

R17 holds in every one of the 96 runs with the FLOW effects on: every effect reaches what the four racers can show
at once inside the measured interval (the lit pips show the charge, 1, 2 or 3 per racer in tiers 1 to 3, and the
rest of the three are unlit), and the instances of every effect stay constant at their caps.

### 4.4 The cues

| Configuration | Runs | Driver | Voice cap | Voices at once: highest | Cues played | Cues dropped: highest |
|---|---|---|---|---|---|---|
| `baseline` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `quality_medium` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `quality_low` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `res_720p` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_0p5_scale2` | 10 | WASAPI | 8 | 4 | 15 | 0 |
| `density_1_scale2` | 10 | WASAPI | 8 | 4 | 15 | 0 |
| `density_2_scale2` | 10 | WASAPI | 8 | 4 | 15 | 0 |
| `density_4_scale2` | 10 | WASAPI | 8 | 4 | 15 | 0 |
| `density_8_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_0p5_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_2_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_4_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_8_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `races` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_debug` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_d4` | 4 | WASAPI | 8 | 5 | 232 | 0 |

At most 4 voices play at once in a 20 s run and 5 in a race run, against the cap of 8; no cue is dropped.

### 4.5 The census of the Phase 02 additions

| Configuration | Part | Nodes | MultiMeshes | MultiMesh instances | Mesh surfaces | Distinct materials |
|---|---|---|---|---|---|---|
| `p01_composition` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `p01_composition` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `p01_composition` | `flow_effects` | 0 | 0 | 0 | 0 | 0 |
| `p01_composition` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `p01_composition` | `total` | 28 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `flow_effects` | 0 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_8_hud` | `total` | 28 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `flow_effects` | 0 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_9_fx` | `total` | 28 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `flow_effects` | 40 | 36 | 496 | 36 | 24 |
| `layers_10_flow_fx` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `total` | 68 | 36 | 496 | 36 | 24 |
| `baseline` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `baseline` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `baseline` | `flow_effects` | 40 | 36 | 496 | 36 | 24 |
| `baseline` | `audio` | 9 | 0 | 0 | 0 | 0 |
| `baseline` | `total` | 77 | 36 | 496 | 36 | 24 |

The FLOW effects have 24 distinct materials (entry 3: 36): one shader material of the three spark tiers, one of the
trail and the band and one material of each of the four pip effects per racer.

### 4.6 The rules applied, and the gate

| Rule | What it judges | Measured | Outcome |
|---|---|---|---|
| R5 | The highest profile whose median warm p99 is at most the unreserved share | `high` 2.995 ms, `medium` 2.739 ms, `low` 2.710 ms | recommended profile `high`; the sweep runs on it |
| R6 | The cost of the reserved items with FLOW: median warm p99 of `baseline` minus `layers_5_train` | 1.432 ms (bound from the spreads 1.542 ms) | at most 4.165 ms: the reserved share of A-053 stands; the unreserved share in force stays 4.165 ms; 2.733 ms of the share stay an unverified reserve |
| R7, render scale 1.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 8: 3.058 ms | every point inside, up to density 8, the last density run at render scale 2.0 |
| R7, render scale 2.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 4: 4.091 ms inside; density 8: 4.245 ms | the sweep at render scale 2.0 ends at density 8, the first point that exceeds |
| R7, budget density | The highest density at which it and every lower point stay inside at both render scales | render scale 1.0 up to 8, render scale 2.0 up to 4 | **budget density 4** |
| R22 (6), `density_1_scale2` | A close point (block-1 median warm p99 from 3.669 to 4.661 ms) is decided by the median of all its nine warm p99 values | block 1: 3.970 ms; all nine: 3.955 (3.841–4.122) | inside (0.210 ms to spare) |
| R22 (6), `density_0p5_scale2` | A close point (block-1 median warm p99 from 3.669 to 4.661 ms) is decided by the median of all its nine warm p99 values | block 1: 3.920 ms; all nine: 3.920 (3.892–3.998) | inside (0.245 ms to spare) |
| R22 (6), `density_2_scale2` | A close point (block-1 median warm p99 from 3.669 to 4.661 ms) is decided by the median of all its nine warm p99 values | block 1: 4.015 ms; all nine: 4.015 (3.982–4.063) | inside (0.150 ms to spare) |
| R22 (6), `density_4_scale2` | A close point (block-1 median warm p99 from 3.669 to 4.661 ms) is decided by the median of all its nine warm p99 values | block 1: 4.091 ms; all nine: 4.091 (4.031–4.320) | inside (0.074 ms to spare) |
| R9 (1) | `baseline` stays inside the unreserved share | 2.995 ms | inside |
| R9 (2) | `p01_composition` stays inside the unreserved share | 2.635 ms | inside |
| R9 (3) | Every sweep point at density 4 or below stays inside at both render scales | highest median 4.091 ms | inside |
| R9 (4) | `baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians | mean 1.9289 ms, 1 % low 302.64 FPS | inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target |
| R9 (5) | Tool breaches of `budget_phase01_stress_corridor.json` by the warm runs of `p01_composition`, `baseline` and `density_4_scale1`, less the Phase 02 additions of the same row measured at density 1 (generated beside R19 by the unchanged method; the verdict is that of R19, item 4) | 60 breaches reported by the tool; 7 not accounted for | **breach of a Phase 01 quantity** |
| R19 (section 3; replaces R9 (5)) | The Phase 01 composition at density 4 against `budget_phase01_stress_corridor.json`, as `p01_composition` in R9 (5) (item 2), and the breaches of `density_4_scale1` less the additions measured at density 4 (item 3) | `d4_p01_composition`: 18 breaches reported by the tool, 0 not accounted for; `density_4_scale1`: 30 breaches reported by the tool, 1 not accounted for by the additions measured at density 4 | **a breach of a Phase 01 quantity stands** |
| R17 | Every FLOW effect drawn at what the four racers can show at once, inside the measured interval, in every run with the FLOW effects on | checked per run (a miss stops the tables) | every effect at its cap in every such run |
| R20 | The performance regression gate of Phase 02 (G6): R17, R9 (1) to (4), R19 and the Phase 02 file (R18, comparison tool) | breaches: R19 a Phase 01 quantity grew | **blocked** |
| R10, release | Node growth from the first to the last complete race, largest of the four runs | 0 nodes | inside 10 nodes |
| R10, debug build (KI-061) | Static memory growth from the first to the last complete race (last snapshot), read directly, against 4 MiB | 16,920 to 16,920 bytes in the four runs (entry 2: 4,445,596 bytes) | inside 4 MiB |

**The performance regression gate of Phase 02 (G6) is not passed** (R20, `gate=blocked`), for the prototype
corridor on the reference PC and the exported release build. One rule written before the runs gives a breach:

1. **R19 item 3.** Of the 30 breaches of the Phase 01 file by the three warm runs of `density_4_scale1`, 29 are
   accounted for by the additions measured at density 4. One is not: the highest draw calls of
   `density_4_scale1_warm3`, 311 against the limit 285. The additions measured at density 4 (the FLOW race with its
   FLOW panel +2, the FLOW effects +19, the cues +0, the growth of the HUD +3: +24) leave 287, 2 above the limit
   (section 10.2). The two other warm runs read 307 (283 after the additions), as every warm run of
   `d4_layers_10_flow_fx` does. By R19 item 4 a Phase 01 quantity grew, so by R20 the gate is not passed.
2. **R9 items 1 to 4 have no breach.** `baseline` (2.995 ms) and the Phase 01 composition at this commit (2.635 ms)
   stay inside the unreserved share; every sweep point at density 4 or below stays inside at both render scales
   (the four close points by the median of nine: density 0.5 3.920 ms, density 1 3.955 ms, density 2 4.015 ms,
   density 4 4.091 ms at render scale 2.0); the medians of `baseline` are inside both reference-PC numbers of 09
   (for this corridor, on this PC and build; not a statement that the game meets a target). **The breach that D-029
   scheduled this repair for** (R9 item 3, `density_1_scale2` 4.221 ms in the second repair campaign) **is not seen
   in this campaign.**
3. **R9 item 5** applies the additions measured at density 1 to the runs at density 4 and leaves seven rows of
   `density_4_scale1` (primitives and objects, which grow with the density) not accounted for; R19, which replaces
   it, judges them with the additions measured at density 4 and accounts for them. Every breach of the warm runs of
   `p01_composition`, `baseline` and `d4_p01_composition` is accounted for (R19 item 2: 18 breaches, 0 not
   accounted for).

R17 holds in every run with the FLOW effects on, and no warm run of R18 breaches the Phase 02 file (section 10.1).
By R9 and R20 a breach is fixed inside the scope and measured again, or the gate is recorded as blocked. This
repair did the first for the breach of R9 item 3 (sections 3 and 5.5), and its campaign found the breach of R19
item 3; by R22 item 9 the gate is recorded as not passed (OPEN, KI-071), and section 14 item 1 names the next fix.
**No limit, budget, target, statistic or count of the corridor was changed.**

Two findings of the first campaign stay resolved beside the rules: **KI-061** (last row: the static memory of the
debug build grows by 16,920 bytes from race 1 to race 5 in each of the four runs, read directly; section 11.3) and
**KI-062** (section 12).

## 5. Layer by layer, and the cost of the reserved items

Each layer configuration adds one part of the corridor to the one before (entry 3 section 5): the scenery layers
with the simulation, the HUD, the FLOW effects and the cues off, then the simulation, the HUD with its FLOW panel,
the capped effects of Phase 01, the FLOW effects, and the cues (`baseline`).

### 5.1 The configurations

| Configuration | Layers | Simulation | HUD | FLOW effects | Cues | Nodes built | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `layers_1_track` | `track` | off | off | off | off | 134 | 3 | 0.8544 (0.8538–0.8618) | 1.288 (1.274–1.323) | 698.71 (655.46–714.42) | 0.1970 (0.1965–0.1988) | 0.6222 (0.6162–0.6251) | 62 (62–62) | 28567 (28567–28567) | 94 (94–94) |
| `layers_2_facades` | `track,facades` | off | off | off | off | 207 | 3 | 1.0423 (1.0326–1.0432) | 1.527 (1.520–1.556) | 602.22 (581.95–606.85) | 0.2411 (0.2409–0.2415) | 0.8144 (0.8088–0.8187) | 103 (103–103) | 44079 (44079–44079) | 135 (135–135) |
| `layers_3_crowd` | `track,facades,crowd` | off | off | off | off | 272 | 3 | 1.0546 (1.0484–1.0623) | 1.556 (1.550–1.592) | 570.41 (554.75–582.31) | 0.2575 (0.2573–0.2597) | 0.8246 (0.8185–0.8271) | 116 (116–116) | 45700 (45700–45700) | 148 (148–148) |
| `layers_4_skyline` | `track,facades,crowd,skyline` | off | off | off | off | 335 | 3 | 1.0997 (1.0925–1.1158) | 1.644 (1.611–1.706) | 539.33 (522.95–545.69) | 0.2792 (0.2771–0.2875) | 0.8574 (0.8492–0.8616) | 131 (131–131) | 46760 (46760–46760) | 164 (164–164) |
| `layers_5_train` | `track,facades,crowd,skyline,train` | off | off | off | off | 355 | 3 | 1.1198 (1.1173–1.1212) | 1.563 (1.553–1.566) | 580.53 (573.67–580.77) | 0.2991 (0.2976–0.3005) | 0.8409 (0.8349–0.8464) | 147 (147–147) | 47024 (47023–47030) | 186 (186–186) |
| `layers_6_racers` | `track,facades,crowd,skyline,train,racers` | off | off | off | off | 391 | 3 | 1.3774 (1.3616–1.3850) | 1.974 (1.928–2.137) | 421.32 (402.23–438.79) | 0.3839 (0.3754–0.3849) | 0.8875 (0.8828–0.8899) | 211 (211–211) | 58288 (58288–58288) | 250 (250–250) |
| `layers_7_simulation` | `track,facades,crowd,skyline,train,racers` | on | off | off | off | 391 | 3 | 1.3750 (1.3735–1.3845) | 1.965 (1.949–1.996) | 452.83 (442.98–459.39) | 0.3803 (0.3800–0.3807) | 0.8909 (0.8897–0.8947) | 211 (211–211) | 58253 (58253–58253) | 250 (250–250) |
| `layers_8_hud` | `track,facades,crowd,skyline,train,racers` | on | on | off | off | 487 | 3 | 1.5427 (1.5390–1.5499) | 2.485 (2.476–2.534) | 357.10 (350.28–364.20) | 0.4464 (0.4447–0.4483) | 0.8909 (0.8875–0.8937) | 257 (257–257) | 59835 (59835–59835) | 347 (347–347) |
| `layers_9_fx` | `all` | on | on | off | off | 501 | 3 | 1.6621 (1.6553–1.6697) | 2.637 (2.603–2.645) | 349.49 (348.50–349.86) | 0.4683 (0.4659–0.4687) | 0.8979 (0.8969–0.9006) | 267 (267–267) | 60587 (60587–60587) | 357 (357–357) |
| `layers_10_flow_fx` | `all` | on | on | on | off | 541 | 3 | 1.9259 (1.9259–1.9458) | 3.051 (3.002–3.199) | 288.32 (266.92–297.02) | 0.5162 (0.5130–0.5221) | 0.8985 (0.8966–0.8994) | 279 (278–279) | 62592 (62592–62593) | 404 (404–404) |
| `baseline` | `all` | on | on | on | on | 550 | 3 | 1.9289 (1.9282–1.9429) | 2.995 (2.974–3.095) | 302.64 (287.08–304.98) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 279 (278–279) | 62592 (62592–62592) | 404 (404–404) |

### 5.2 What each step adds

| Step | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory bytes |
|---|---|---|---|---|---|---|---|---|---|
| + `facades` | +0.1879 | +0.239 | +0.0441 | +0.1922 | +41 | +15512 | +41 | +73 | +4571136 |
| + `crowd` | +0.0123 | +0.029 | +0.0164 | +0.0102 | +13 | +1621 | +13 | +65 | +2842624 |
| + `skyline` | +0.0451 | +0.088 | +0.0217 | +0.0328 | +15 | +1060 | +16 | +63 | +2097152 |
| + `train` | +0.0201 | -0.081 | +0.0199 | -0.0165 | +16 | +264 | +22 | +20 | +983040 |
| + `racers` (on the kinematic stand-in) | +0.2576 | +0.411 | +0.0848 | +0.0466 | +64 | +11264 | +64 | +40 | +4718592 |
| + the simulation (the FLOW race of four) | -0.0024 | -0.009 | -0.0036 | +0.0034 | +0 | -35 | +0 | +0 | +0 |
| + the HUD (its FLOW panel fed) | +0.1677 | +0.520 | +0.0661 | +0.0000 | +46 | +1582 | +97 | +96 | +30543872 |
| + `fx` (the capped effects of Phase 01) | +0.1194 | +0.152 | +0.0219 | +0.0070 | +10 | +752 | +10 | +14 | +4390912 |
| + the FLOW effects | +0.2638 | +0.414 | +0.0479 | +0.0006 | +12 | +2005 | +47 | +40 | +8781824 |
| + the cues (= `baseline`) | +0.0030 | -0.056 | -0.0009 | -0.0070 | +0 | +0 | +0 | +9 | +0 |

### 5.3 The cost of the reserved items (R6)

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.411 | +0.2576 | +0.0848 | +0.0466 |
| The simulation with FLOW (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | -0.009 | -0.0024 | -0.0036 | +0.0034 |
| The HUD of this commit | `layers_8_hud` − `layers_7_simulation` | +0.520 | +0.1677 | +0.0661 | +0.0000 |
| The capped effects of Phase 01 | `layers_9_fx` − `layers_8_hud` | +0.152 | +0.1194 | +0.0219 | +0.0070 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | +0.414 | +0.2638 | +0.0479 | +0.0006 |
| The cues | `baseline` − `layers_10_flow_fx` | -0.056 | +0.0030 | -0.0009 | -0.0070 |
| **All reserved items (R6)** | `baseline` − `layers_5_train` | +1.432 | +0.8091 | +0.2162 | +0.0506 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.542 | – | – | – |

The measured cost of the reserved items with FLOW is 1.432 ms of p99 (bound from the spreads 1.542 ms): at most
4.165 ms, so the reserved share of A-053 stands and the unreserved share in force stays 4.165 ms; 2.733 ms of the
share stay an unverified reserve for card effects, networking and the final athletes. At render scale 1.0 the step
of the FLOW effects reads +0.414 ms of p99 and +0.2638 ms of mean frame time (entry 3: +0.381 ms of p99). The
switch `--flow-fx` moves the FLOW effects, the camera feedback and the HUD feedback (callouts, boost overlay and
offscreen markers) together; the change of section 3 lowered the update of the effects in the probe of section 5.5,
but the difference of the medians of this step at render scale 1.0 did not fall, and its parts were not measured
separately on the builds of this campaign (section 14 item 2).

### 5.4 The simulation inside rendered frames, and its step and replay cost

| Run | Ticks timed | Frames | Mean per tick, us | 99th percentile per tick, us | Longest tick, us | Mean per drawn frame, us |
|---|---|---|---|---|---|---|
| `layers_7_simulation_warm1` | 1200 | 14547 | 200.76 | 401 | 936 | 16.561 |
| `layers_7_simulation_warm2` | 1200 | 14447 | 202.45 | 376 | 891 | 16.816 |
| `layers_7_simulation_warm3` | 1200 | 14561 | 200.97 | 392 | 640 | 16.562 |
| `baseline_warm1` | 1200 | 10295 | 203.99 | 422 | 818 | 23.777 |
| `baseline_warm2` | 1200 | 10369 | 198.56 | 415 | 892 | 22.979 |
| `baseline_warm3` | 1200 | 10374 | 201.13 | 414 | 895 | 23.266 |
| p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians) | – | – | – | -0.009 ms | – | – |

Inside rendered frames of the exported release build the race of four with FLOW costs about 200 µs per tick (mean)
and 16.6 to 23.8 µs per drawn frame; switching the simulation on changes the p99 frame time by -0.009 ms.

| Line | Workload | Racers | Rate | Steps per run: Phase 01 / entry 3 | Phase 01 log (`01-race-simulation`): median (min–max) | Entry 3: median (min–max) | Entry 3 median as a share of the tick interval |
|---|---|---|---|---|---|---|---|
| `STEP_COST` | `solo_scripted` | 1 | 60 | 3615 / 3615 | 20.97 us (18.44–21.57) | 21.09 us (19.58–22.14) | 0.13 % |
| `STEP_COST` | `four_scripted` | 4 | 60 | 3615 / 3615 | 71.09 us (67.84–73.24) | 80.93 us (76.69–83.97) | 0.49 % |
| `STEP_COST` | `four_no_input` | 4 | 60 | 3935 / 3935 | 65.51 us (61.05–73.11) | 71.00 us (69.40–73.37) | 0.43 % |
| `STEP_COST` | `solo_scripted` | 1 | 120 | 7230 / 7230 | 21.24 us (20.56–21.68) | 20.25 us (19.73–20.80) | 0.24 % |
| `STEP_COST` | `four_scripted` | 4 | 120 | 7230 / 7230 | 68.54 us (67.31–69.51) | 78.11 us (77.23–80.41) | 0.94 % |
| `STEP_COST` | `four_no_input` | 4 | 120 | 7867 / 7867 | 69.12 us (67.47–70.60) | 71.25 us (69.22–73.74) | 0.85 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 60 | snapshot bytes 282 / 448 | 698 us (p95 835, max 1039) | 711 us (p95 1153, max 2811), wrong replays 0 | 0.14 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 60 | snapshot bytes 969 / 1633 | 2320 us (p95 2845, max 4302) | 2773 us (p95 3608, max 4957), wrong replays 0 | 0.55 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 120 | snapshot bytes 282 / 448 | 700 us (p95 830, max 1073) | 706 us (p95 1107, max 2054), wrong replays 0 | 0.28 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 120 | snapshot bytes 969 / 1633 | 2343 us (p95 2755, max 4291) | 2811 us (p95 4308, max 6792), wrong replays 0 | 1.12 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 60 | – / 3622 | – (no such workload in Phase 01) | 39.07 us (37.84–40.24) | 0.23 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 60 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1234 us (p95 2888, max 3501), wrong replays 0 | 0.25 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 60 | – / 3622 | – (no such workload in Phase 01) | 162.69 us (152.74–163.69) | 0.98 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 60 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5181 us (p95 11788, max 19122), wrong replays 0 | 1.04 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 120 | – / 7243 | – (no such workload in Phase 01) | 38.94 us (36.43–40.58) | 0.47 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 120 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1339 us (p95 2855, max 3470), wrong replays 0 | 0.54 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 120 | – / 7243 | – (no such workload in Phase 01) | 154.97 us (149.66–168.39) | 1.86 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 120 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5303 us (p95 11361, max 13147), wrong replays 0 | 2.12 % of one tick per replayed tick |

These are numbers of the headless editor binary (`tests/race/step_cost.gd`, the log section 7.7, `EV/step_cost3.log`),
beside the Phase 01 numbers; they are not frame times and not numbers of the exported build. With FLOW a step of four
racers costs 162.69 µs at 60 ticks per second and 154.97 µs at 120 (0.98 % and 1.86 % of the tick interval); a
replay of 30 ticks after a restore costs 5181 and 5303 µs, with no wrong replay.

### 5.5 The cost of each Phase 02 item under the render-scale 2.0 proxy (diagnostic builds; not gate numbers)

Measured before the change of section 3 and before R22, at density 1, render scale 2.0, profile `high`, 1920x1080, on
two diagnostic exports of the tree of the second repair campaign with the diagnostic arguments
(`builds/diag_gpu02/`, `builds/diag_gpu02b/`; the log sections 1 to 4; `docs/BENCHMARKING.md` section 16.14). The
render GPU time of drawing an item is the mean render GPU time of the frames with the item shown minus that of the
frames with it hidden, inside one run that hides and shows it in blocks of 64 frames (`--phase02-toggle`; ± one
standard error); the main-thread time is the `part_costs` record (`--part-costs`, µs per frame, mean) of one run
with every item against one with `--flow-fx=off --audio=off` (no FLOW effects, HUD feedback, camera feedback or
cues; the FLOW race and its FLOW panel run in both). Lists, not a table of the tables script:

- Sparks of the three tiers: render GPU time 0.0112 ± 0.0045 ms.
- Pips (lit and unlit): 0.0083 ± 0.0042 ms.
- Trail: -0.0002 ± 0.0038 ms. Accent band: -0.0020 ± 0.0043 ms.
- The four FLOW effects together: 0.0183 ± 0.0043 ms; main thread 172.8 µs per frame (341 µs in the slowest 1 % of
  frames).
- FLOW panel: 0.0064 ± 0.0041 ms; its main-thread cost lies inside the HUD update, which reads about the same in
  both runs (18.9 and 4.1 µs against 19.5 and 3.4 µs); the panel is fed in both, so its own cost is not separated.
- Callouts: -0.0007 ± 0.0039 ms. Boost overlay (speed lines, Overdrive flash): -0.0049 ± 0.0037 ms.
- Offscreen markers: -0.0038 ± 0.0032 ms; main thread 47.4 µs.
- The four HUD parts together: 0.0042 ± 0.0042 ms.
- Camera feedback (the boost field of view; not a drawn node, so no toggle run): +0.0328 and -0.0277 ms against
  `all` in two rounds of separate runs (within the drift between runs); main thread 4.7 µs.
- Cues: not drawn; main thread 6.9 µs.
- **All eight drawn items together: 0.0226 ± 0.0045 ms of render GPU time** (about 0.8 % of the 2.7 to 2.85 ms of
  the proxy); main thread 232.4 µs per frame (the sum of the parts 479.4 µs against 247.0 µs in the run with
  `--flow-fx=off --audio=off`).
- The frames of the proxy above 4.165 ms were 1.04 to 1.54 ms above the mean frame of their run, while their render
  GPU time at lags -3 to 3 frames was only -0.07 to +0.37 ms above its mean (in session 1 mostly below +0.06 ms) and
  their render CPU time +0.16 to +0.41 ms at lag +1: the tail of the proxy was made of frames that the main thread
  made long, not by the GPU (the log section 4.1).
- After the change, the probe of the editor binary (`EV/probe_parts.gd`; four racers, every FLOW effect at its cap,
  3000 frames, rendered; the editor binary is a debug build; not a campaign number) gives for the update of the FLOW
  effects 235.1 µs
  per frame before the change and 90.8 µs after it (mean; median 203 and 79 µs, p99 392 and 236 µs, largest 698 and
  400 µs; the log section 5.2).

The proxy point `density_1_scale2` reads 0.266 ms less p99 than in the second repair campaign (3.955 against 4.221
ms) and 0.076 ms less render GPU time (2.7575 against 2.8333 ms). How much of that comes from the change of section 3
and how much from the state of the machine is not separated: the drawing of the items costs about 0.023 ms of GPU
time, and the same diagnostic build read 0.496 ms more median p99 of one configuration in one session than in
another (KI-029).

## 6. Quality profiles, warm runs

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 1.9289 (1.9282–1.9429) | 1.853 (1.847–1.857) | 2.618 (2.600–2.651) | 2.995 (2.974–3.095) | inside (1.170 ms to spare) | 5.329 (5.252–5.813) | 302.64 (287.08–304.98) | 0 (0–0) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 279 (278–279) | 62592 (62592–62592) | 384.4 (384.4–384.4) |
| `medium` | `quality_medium` | 3 | 1.7065 (1.7029–1.7121) | 1.627 (1.626–1.635) | 2.378 (2.353–2.381) | 2.739 (2.676–2.742) | inside (1.426 ms to spare) | 4.682 (4.623–4.974) | 331.35 (328.29–333.75) | 0 (0–0) | 0.4274 (0.4269–0.4303) | 0.6024 (0.6010–0.6034) | 239 (239–239) | 46724 (46724–46724) | 252.6 (252.6–252.6) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.5972 (1.5680–1.6116) | 1.512 (1.495–1.522) | 2.260 (2.212–2.280) | 2.710 (2.558–2.726) | inside (1.455 ms to spare) | 5.058 (4.592–5.374) | 320.64 (319.65–354.53) | 0 (0–0) | 0.3834 (0.3747–0.3865) | 0.4242 (0.4211–0.4253) | 213 (213–213) | 37939 (37939–37939) | 152.6 (152.6–152.6) |

R5: `high` (2.995 ms), `medium` (2.739 ms) and `low` (2.710 ms) all stay inside; `high` is the recommended profile
and the sweeps run on it. `low` on the reference PC is a labelled proxy, not lower-spec hardware.

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 1.9307 (1.9245–1.9349) | 2.997 (2.973–3.121) | 301.73 (278.16–303.73) | 0.5149 (0.5124–0.5201) | 0.5633 (0.5630–0.5634) | 245.5 (245.5–245.5) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 1.9289 (1.9282–1.9429) | 2.995 (2.974–3.095) | 302.64 (287.08–304.98) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 384.4 (384.4–384.4) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 9 | 3.2052 (3.1328–3.3197) | 3.955 (3.841–4.122) | 240.05 (233.57–244.65) | 0.5201 (0.5167–0.5365) | 2.7575 (2.6888–2.8129) | 1136.3 (1136.3–1136.3) |

At 1920x1080 and render scale 1.0 the frame is set by the CPU (render GPU time 0.8915 ms of a mean frame of 1.9289
ms). Under the proxy (four times the 3D pixels; nine warm runs, R22) the frame waits for the GPU: render GPU time
2.7575 ms of a mean frame of 3.2052 ms, p99 3.955 ms.

## 8. Density sweep

R7 on profile `high`: the density doubled from 0.5 at render scale 2.0 until the first point that exceeds the
unreserved share and is not close (R22 item 7), and at render scale 1.0 up to the last density run at render scale
2.0. The points from 0.5 to 4 at render scale 2.0 are close points, each judged on nine warm runs.

### 8.1 Summary

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.056 (3.037–3.120) | 3.920 (3.892–3.998) | **yes** |
| 1 | 2.995 (2.974–3.095) | 3.955 (3.841–4.122) | **yes** |
| 2 | 3.054 (3.015–3.243) | 4.015 (3.982–4.063) | **yes** |
| 4 | 3.067 (3.058–3.108) | 4.091 (4.031–4.320) | **yes** |
| 8 | 3.058 (3.007–3.118) | 4.245 (4.236–4.267) | no |

**The budget density of the FLOW corridor is 4**: at render scale 2.0 every point up to density 4 stays inside
(density 4 by 0.074 ms, by the median of nine; its warm runs range from 4.031 to 4.320 ms) and density 8 exceeds by
0.080 ms; at render scale 1.0 every point up to 8 stays inside. This equals the budget density 4 of the Phase 01
corridor (entry 2). Against entry 2 the proxy points read 0.009 to 0.078 ms more p99 (section 13).

### 8.2 Render scale 1.0

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3.056 (3.037–3.120) | inside (1.109 ms to spare) | 1.9419 (1.9351–1.9476) | 0.5189 (0.5188–0.5206) | 0.8785 (0.8778–0.8793) | 278 (278–278) | 53278 (53278–53278) | 404 (404–404) | 566 (566–566) | 384.4 (384.4–384.4) |
| 1 | `baseline` | 2.995 (2.974–3.095) | inside (1.170 ms to spare) | 1.9289 (1.9282–1.9429) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 279 (278–279) | 62592 (62592–62592) | 404 (404–404) | 566 (566–566) | 384.4 (384.4–384.4) |
| 2 | `density_2_scale1` | 3.054 (3.015–3.243) | inside (1.111 ms to spare) | 1.9309 (1.9227–1.9594) | 0.5131 (0.5095–0.5241) | 0.9236 (0.9206–0.9243) | 281 (281–281) | 81375 (81375–81377) | 407 (407–407) | 566 (566–566) | 384.4 (384.4–384.4) |
| 4 | `density_4_scale1` | 3.067 (3.058–3.108) | inside (1.098 ms to spare) | 1.9384 (1.9320–1.9395) | 0.5134 (0.5126–0.5211) | 0.9611 (0.9584–0.9615) | 282 (282–282) | 118753 (118748–118753) | 407 (407–408) | 566 (566–566) | 384.4 (383.9–384.4) |
| 8 | `density_8_scale1` | 3.058 (3.007–3.118) | inside (1.107 ms to spare) | 1.9319 (1.9235–1.9412) | 0.5090 (0.5086–0.5165) | 1.0399 (1.0379–1.0399) | 282 (282–282) | 194790 (194788–194807) | 408 (408–408) | 566 (566–566) | 384.4 (384.4–384.4) |

### 8.3 Render scale 2.0 (GPU-load proxy)

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 3.920 (3.892–3.998) | inside (0.245 ms to spare) | 3.1602 (3.1353–3.1897) | 0.5210 (0.5174–0.5418) | 2.7129 (2.6968–2.7363) | 278 (278–279) | 53278 (53249–53280) | 404 (404–404) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 1 | `density_1_scale2` | 3.955 (3.841–4.122) | inside (0.210 ms to spare) | 3.2052 (3.1328–3.3197) | 0.5201 (0.5167–0.5365) | 2.7575 (2.6888–2.8129) | 279 (278–279) | 62592 (62592–62595) | 404 (404–405) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 2 | `density_2_scale2` | 4.015 (3.982–4.063) | inside (0.150 ms to spare) | 3.2737 (3.2461–3.2860) | 0.5254 (0.5181–0.5271) | 2.8098 (2.7852–2.8184) | 281 (281–281) | 81375 (81347–81377) | 407 (407–407) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 4 | `density_4_scale2` | 4.091 (4.031–4.320) | inside (0.074 ms to spare) | 3.3424 (3.3171–3.3781) | 0.5225 (0.5190–0.5273) | 2.8686 (2.8467–2.8932) | 282 (282–282) | 118752 (118746–118760) | 407 (407–408) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 8 | `density_8_scale2` | 4.245 (4.236–4.267) | **exceeds by 0.080 ms** | 3.4846 (3.4633–3.4890) | 0.5261 (0.5239–0.5283) | 2.9949 (2.9813–3.0035) | 282 (282–282) | 194802 (194790–194807) | 408 (408–408) | 566 (566–566) | 1136.3 (1136.3–1136.3) |

## 9. Cold runs, separately

One cold run (`--clear-shader-cache`) per configuration of block 1, before its warm runs; the close points have no
extra cold run (R22 item 6).

| Configuration | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p99 ms | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` | 1165 / 1143 | 56.5 / 55.0 | 35.9 / 35.0 | 77 / 77 | 6 | 1.9292 | 2.992 | 4.846 | 0 |
| `p01_composition` | 1146 / 1151 | 50.8 / 51.2 | 22.3 / 24.6 | 74 / 74 | 0 | 1.6700 | 2.679 | 4.961 | 0 |
| `layers_1_track` | 1182 / 1132 | 35.4 / 33.9 | 28.7 / 29.8 | 25 / 25 | 0 | 0.8630 | 1.299 | 2.243 | 0 |
| `layers_2_facades` | 1146 / 1135 | 39.4 / 38.1 | 40.1 / 31.8 | 39 / 39 | 0 | 1.0247 | 1.520 | 2.724 | 0 |
| `layers_3_crowd` | 1150 / 1160 | 40.2 / 40.9 | 25.5 / 28.5 | 55 / 55 | 0 | 1.0358 | 1.526 | 2.823 | 0 |
| `layers_4_skyline` | 1170 / 1132 | 41.9 / 39.7 | 33.4 / 28.6 | 55 / 55 | 0 | 1.0795 | 1.590 | 3.172 | 0 |
| `layers_5_train` | 1196 / 1151 | 41.5 / 42.6 | 39.8 / 22.4 | 55 / 55 | 0 | 1.1189 | 1.648 | 2.582 | 0 |
| `layers_6_racers` | 1173 / 1145 | 43.0 / 44.2 | 28.6 / 40.1 | 64 / 64 | 0 | 1.3626 | 1.918 | 3.072 | 0 |
| `layers_7_simulation` | 1211 / 1144 | 44.7 / 44.2 | 31.1 / 35.4 | 64 / 64 | 0 | 1.3707 | 1.915 | 2.957 | 0 |
| `layers_8_hud` | 1174 / 1165 | 48.2 / 50.8 | 30.6 / 27.4 | 68 / 68 | 0 | 1.5479 | 2.540 | 4.232 | 0 |
| `layers_9_fx` | 1170 / 1146 | 53.1 / 50.9 | 22.0 / 24.1 | 74 / 74 | 0 | 1.6659 | 2.676 | 4.567 | 0 |
| `layers_10_flow_fx` | 1157 / 1156 | 50.8 / 52.3 | 30.5 / 31.3 | 77 / 77 | 6 | 1.9279 | 3.093 | 5.267 | 0 |
| `quality_medium` | 1152 / 1166 | 47.5 / 43.8 | 31.7 / 31.6 | 64 / 64 | 6 | 1.7399 | 2.873 | 5.181 | 0 |
| `quality_low` | 1194 / 1147 | 114.1 / 37.3 | 23.3 / 26.4 | 49 / 49 | 3 | 1.5694 | 2.636 | 4.850 | 0 |
| `res_720p` | 1159 / 1147 | 48.1 / 46.0 | 31.2 / 36.0 | 77 / 77 | 6 | 1.9042 | 2.968 | 5.304 | 0 |
| `density_0p5_scale2` | 1167 / 1157 | 83.5 / 84.8 | 46.7 / 37.9 | 77 / 77 | 6 | 3.1473 | 3.905 | 5.676 | 0 |
| `density_1_scale2` | 1150 / 1147 | 83.7 / 85.5 | 39.5 / 37.7 | 77 / 77 | 6 | 3.1806 | 3.918 | 5.507 | 0 |
| `density_2_scale2` | 1155 / 1153 | 86.0 / 84.3 | 38.4 / 31.8 | 77 / 77 | 6 | 3.2535 | 4.010 | 5.419 | 0 |
| `density_4_scale2` | 1156 / 1163 | 83.9 / 84.4 | 34.0 / 33.9 | 77 / 77 | 6 | 3.3175 | 4.089 | 6.316 | 0 |
| `density_8_scale2` | 1148 / 1137 | 83.8 / 88.0 | 70.9 / 36.4 | 77 / 77 | 6 | 3.4485 | 4.203 | 6.568 | 0 |
| `density_0p5_scale1` | 1178 / 1160 | 55.2 / 55.7 | 30.6 / 28.6 | 77 / 77 | 6 | 1.9296 | 3.045 | 5.295 | 0 |
| `density_2_scale1` | 1190 / 1173 | 54.0 / 54.6 | 31.5 / 31.5 | 77 / 77 | 6 | 1.9429 | 3.024 | 5.645 | 0 |
| `density_4_scale1` | 1149 / 1149 | 56.2 / 52.5 | 37.1 / 26.7 | 77 / 77 | 6 | 1.9516 | 3.236 | 5.454 | 0 |
| `density_8_scale1` | 1155 / 1150 | 54.5 / 54.8 | 36.1 / 34.6 | 77 / 77 | 6 | 1.9410 | 3.166 | 5.275 | 0 |
| `d4_p01_composition` | 1157 / 1140 | 51.3 / 52.5 | 30.3 / 35.4 | 74 / 74 | 0 | 1.6922 | 2.679 | 4.281 | 0 |
| `d4_layers_9_fx` | 1155 / 1144 | 53.2 / 52.8 | 34.8 / 32.1 | 74 / 74 | 0 | 1.6755 | 2.694 | 4.809 | 0 |
| `d4_layers_10_flow_fx` | 1161 / 1133 | 53.4 / 52.3 | 33.7 / 32.3 | 77 / 77 | 6 | 1.9195 | 3.003 | 5.520 | 0 |

No cold run of these configurations has a frame over 33 ms (largest 6.568 ms); the cold race runs stand in section
11. The configurations with the FLOW effects compile 6 pipelines inside the measured interval of their cold runs (3
with `quality_low`), and `baseline` 6 in its warm runs as well (section 4.1; entry 3: 2; section 14 item 6). The
scenes become ready in 1132 to 1173 ms (warm medians; cold 1146 to 1211 ms; entry 2: 957 to 996 ms; entry 3: 1122 to
1165 ms).

## 10. The budgets

The budget files are read by the comparison tool after the runs (`scripts/benchmark/tools/compare_results.gd`);
every comparison of R12 (a) to (d), R18 and R19 item 2 was run on every warm run that it names, the extra warm runs
of R22 included (the log section 9.5: `COMPARE_BATCH runs=47 exit0=26 exit1=21 exit2=0`, every line, command and
exit code in `EV/compare_results3.log`), and three direct runs are quoted in the log section 9.6: entry 2
`baseline_warm2` against this `baseline_warm2` (exit 0, `BENCH_COMPARE_OK metrics=31 condition_differences=1`, the
preset), this `baseline_warm2` against the Phase 01 file (exit 1, `BENCH_BUDGET_BREACH limits=17 breaches=8`, every
breach an addition of Phase 02) and `races_d4_warm1` against the Phase 02 file (exit 0, `BENCH_BUDGET_OK limits=23
breaches=0`).

### 10.1 Runs against the budget files

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.video_bytes.max`, `nodes.count.max` |
| `d4_p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.max`, `render_counts.objects.mean`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `density_4_scale1` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.mean`, `render_counts.primitives.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `density_4_scale2` warm runs | `budget_phase01_stress_corridor.json` | 9 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.mean`, `render_counts.primitives.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max`, `frame_time_ms.p99` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |
| `baseline` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_4_scale1` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_4_scale2` warm runs | `budget_phase02_flow_additions.json` | 9 | 9 | none |
| `races` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `races_d4` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |

The Phase 02 file holds on every warm run of `baseline`, of the budget density (all nine at render scale 2.0) and of
both race configurations; the 09 reference targets hold on every warm run of `baseline`. The Phase 01 file reports
breaches on every run that holds an item of Phase 02, because its limits hold no room for them (KI-069); section
10.2 accounts for them. The p99 of `density_4_scale2_warm6` (4.320 ms) breaches the Phase 01 file's 4.165 ms in that
run alone; the point is judged by R9 item 3 with R22 on the median of its nine warm runs (4.091 ms: inside).

### 10.2 The breaches of the Phase 01 file and their accounting (R9 item 5, R19)

R9 item 5 subtracts the additions of Phase 02 measured at density 1; R19 (which replaces it for the verdict) judges
the Phase 01 composition at density 4 by its own additions (item 2) and the runs of `density_4_scale1` by the
additions measured at density 4 (item 3). Each addition is a difference of medians of warm runs.

| Run | Limit | Limit value | Value | Phase 02 additions of the row | Value − additions | Accounted for |
|---|---|---|---|---|---|---|
| `p01_composition_warm1` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `p01_composition_warm1` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `p01_composition_warm2` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `p01_composition_warm2` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `p01_composition_warm3` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `p01_composition_warm3` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `baseline_warm1` | `render_counts.draw_calls.mean` | 267 | 279 | +15 | 264 | yes |
| `baseline_warm1` | `render_counts.draw_calls.max` | 285 | 304 | +26 | 278 | yes |
| `baseline_warm1` | `render_counts.objects.mean` | 346 | 404 | +61 | 343 | yes |
| `baseline_warm1` | `composition.distinct_materials` | 55 | 79 | +24 | 55 | yes |
| `baseline_warm1` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm1` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 8,912,896 | 394,166,272 | yes |
| `baseline_warm1` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `baseline_warm2` | `render_counts.draw_calls.mean` | 267 | 279 | +15 | 264 | yes |
| `baseline_warm2` | `render_counts.draw_calls.max` | 285 | 304 | +26 | 278 | yes |
| `baseline_warm2` | `render_counts.objects.mean` | 346 | 404 | +61 | 343 | yes |
| `baseline_warm2` | `composition.distinct_materials` | 55 | 79 | +24 | 55 | yes |
| `baseline_warm2` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm2` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 8,912,896 | 394,166,272 | yes |
| `baseline_warm2` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `baseline_warm3` | `render_counts.draw_calls.mean` | 267 | 278 | +15 | 263 | yes |
| `baseline_warm3` | `render_counts.draw_calls.max` | 285 | 304 | +26 | 278 | yes |
| `baseline_warm3` | `render_counts.objects.mean` | 346 | 404 | +61 | 343 | yes |
| `baseline_warm3` | `composition.distinct_materials` | 55 | 79 | +24 | 55 | yes |
| `baseline_warm3` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm3` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 8,912,896 | 394,166,272 | yes |
| `baseline_warm3` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm1` | `render_counts.draw_calls.mean` | 267 | 282 | +15 | 267 | yes |
| `density_4_scale1_warm1` | `render_counts.draw_calls.max` | 285 | 307 | +26 | 281 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.mean` | 116,552 | 118,753 | +2053 | 116,700 | **no** |
| `density_4_scale1_warm1` | `render_counts.primitives.max` | 135,392 | 138,022 | +2550 | 135,472 | **no** |
| `density_4_scale1_warm1` | `render_counts.objects.mean` | 346 | 407 | +61 | 346 | yes |
| `density_4_scale1_warm1` | `composition.distinct_materials` | 55 | 79 | +24 | 55 | yes |
| `density_4_scale1_warm1` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm1` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 8,912,896 | 394,166,272 | yes |
| `density_4_scale1_warm1` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.mean` | 267 | 282 | +15 | 267 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.max` | 285 | 307 | +26 | 281 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.mean` | 116,552 | 118,753 | +2053 | 116,700 | **no** |
| `density_4_scale1_warm2` | `render_counts.primitives.max` | 135,392 | 138,022 | +2550 | 135,472 | **no** |
| `density_4_scale1_warm2` | `render_counts.objects.mean` | 346 | 407 | +61 | 346 | yes |
| `density_4_scale1_warm2` | `composition.distinct_materials` | 55 | 79 | +24 | 55 | yes |
| `density_4_scale1_warm2` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm2` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 8,912,896 | 394,166,272 | yes |
| `density_4_scale1_warm2` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.mean` | 267 | 282 | +15 | 267 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.max` | 285 | 311 | +26 | 285 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.mean` | 116,552 | 118,748 | +2053 | 116,695 | **no** |
| `density_4_scale1_warm3` | `render_counts.primitives.max` | 135,392 | 138,022 | +2550 | 135,472 | **no** |
| `density_4_scale1_warm3` | `render_counts.objects.mean` | 346 | 408 | +61 | 347 | **no** |
| `density_4_scale1_warm3` | `composition.distinct_materials` | 55 | 79 | +24 | 55 | yes |
| `density_4_scale1_warm3` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm3` | `memory.video_bytes.max` | 394,166,272 | 402,554,880 | 8,912,896 | 393,641,984 | yes |
| `density_4_scale1_warm3` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |

| Run | Limit | Limit value | Value | Phase 02 additions of the row | Value − additions | Accounted for |
|---|---|---|---|---|---|---|
| `d4_p01_composition_warm1` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm1` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm1` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm1` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm1` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `d4_p01_composition_warm1` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `d4_p01_composition_warm2` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm2` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm2` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm2` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm2` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `d4_p01_composition_warm2` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `d4_p01_composition_warm3` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm3` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm3` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm3` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm3` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 131,072 | 394,166,272 | yes |
| `d4_p01_composition_warm3` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |

| Run | Limit | Limit value | Value | FLOW race with its FLOW panel fed (`d4_layers_9_fx` − `d4_p01_composition`) | FLOW effects (`d4_layers_10_flow_fx` − `d4_layers_9_fx`) | Cues (`density_4_scale1` − `d4_layers_10_flow_fx`) | HUD growth (R9 item 5) | Additions at density 4 | Value − additions | Accounted for |
|---|---|---|---|---|---|---|---|---|---|---|
| `density_4_scale1_warm1` | `render_counts.draw_calls.mean` | 267 | 282 | +2 | +12 | +0 | +3 | +17 | 265 | yes |
| `density_4_scale1_warm1` | `render_counts.draw_calls.max` | 285 | 307 | +2 | +19 | +0 | +3 | +24 | 283 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.mean` | 116,552 | 118,753 | +247 | +2015 | -1 | +48 | +2309 | 116,444 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.max` | 135,392 | 138,022 | +256 | +2352 | +0 | +60 | +2668 | 135,354 | yes |
| `density_4_scale1_warm1` | `render_counts.objects.mean` | 346 | 407 | +14 | +47 | -1 | +14 | +74 | 333 | yes |
| `density_4_scale1_warm1` | `composition.distinct_materials` | 55 | 79 | +0 | +24 | +0 | +0 | +24 | 55 | yes |
| `density_4_scale1_warm1` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm1` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 0 | 8,781,824 | 0 | 131,072 | 8,912,896 | 394,166,272 | yes |
| `density_4_scale1_warm1` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.mean` | 267 | 282 | +2 | +12 | +0 | +3 | +17 | 265 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.max` | 285 | 307 | +2 | +19 | +0 | +3 | +24 | 283 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.mean` | 116,552 | 118,753 | +247 | +2015 | -1 | +48 | +2309 | 116,444 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.max` | 135,392 | 138,022 | +256 | +2352 | +0 | +60 | +2668 | 135,354 | yes |
| `density_4_scale1_warm2` | `render_counts.objects.mean` | 346 | 407 | +14 | +47 | -1 | +14 | +74 | 333 | yes |
| `density_4_scale1_warm2` | `composition.distinct_materials` | 55 | 79 | +0 | +24 | +0 | +0 | +24 | 55 | yes |
| `density_4_scale1_warm2` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm2` | `memory.video_bytes.max` | 394,166,272 | 403,079,168 | 0 | 8,781,824 | 0 | 131,072 | 8,912,896 | 394,166,272 | yes |
| `density_4_scale1_warm2` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.mean` | 267 | 282 | +2 | +12 | +0 | +3 | +17 | 265 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.max` | 285 | 311 | +2 | +19 | +0 | +3 | +24 | 287 | **no** |
| `density_4_scale1_warm3` | `render_counts.primitives.mean` | 116,552 | 118,748 | +247 | +2015 | -1 | +48 | +2309 | 116,439 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.max` | 135,392 | 138,022 | +256 | +2352 | +0 | +60 | +2668 | 135,354 | yes |
| `density_4_scale1_warm3` | `render_counts.objects.mean` | 346 | 408 | +14 | +47 | -1 | +14 | +74 | 334 | yes |
| `density_4_scale1_warm3` | `composition.distinct_materials` | 55 | 79 | +0 | +24 | +0 | +0 | +24 | 55 | yes |
| `density_4_scale1_warm3` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm3` | `memory.video_bytes.max` | 394,166,272 | 402,554,880 | 0 | 8,781,824 | 0 | 131,072 | 8,912,896 | 393,641,984 | yes |
| `density_4_scale1_warm3` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |

| Item | Medians compared at density 1 | Medians compared at density 4 | Primitives: density 1 / density 4 | Objects in frame: density 1 / density 4 | Draw calls: density 1 / density 4 | Highest draw calls: density 1 / density 4 | Highest primitives: density 1 / density 4 | p99 ms: density 1 / density 4 | Frame mean ms: density 1 / density 4 |
|---|---|---|---|---|---|---|---|---|---|
| The FLOW race with its FLOW panel fed | `layers_9_fx` − `p01_composition` | `d4_layers_9_fx` − `d4_p01_composition` | -17 / +247 | +13 / +14 | +2 / +2 | +3 / +2 | +38 / +256 | +0.002 / +0.035 | -0.0060 / +0.0010 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | `d4_layers_10_flow_fx` − `d4_layers_9_fx` | +2005 / +2015 | +47 / +47 | +12 / +12 | +23 / +19 | +2490 / +2352 | +0.414 / +0.359 | +0.2638 / +0.3053 |
| The cues | `baseline` − `layers_10_flow_fx` | `density_4_scale1` − `d4_layers_10_flow_fx` | +0 / -1 | +0 / -1 | +0 / +0 | +0 / +0 | +0 / +0 | -0.056 / -0.025 | +0.0030 / -0.0426 |
| All Phase 02 items of the FLOW corridor | `baseline` − `p01_composition` | `density_4_scale1` − `d4_p01_composition` | +1988 / +2261 | +60 / +60 | +14 / +14 | +26 / +21 | +2528 / +2608 | +0.360 / +0.369 | +0.2608 / +0.2637 |
| The Phase 01 composition from entry 2 to entry 3 | `p01_composition` − entry 2 `baseline` | `d4_p01_composition` − entry 2 `density_4_scale1` | +22 / +22 | +1 / +1 | +1 / +1 | +1 / +1 | +22 / +22 | +0.073 / +0.123 | +0.0381 / +0.0373 |

| Configuration | Density | Warm runs | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Highest draw calls | Primitives | Highest primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `p01_composition` | 1 | 3 | 1.6681 (1.6471–1.6727) | 2.635 (2.586–2.676) | 0.4681 (0.4630–0.4685) | 0.8935 (0.8932–0.8937) | 265 (265–265) | 278 (278–278) | 60604 (60604–60604) | 68522 (68522–68522) | 344 (344–344) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_9_fx` | 1 | 3 | 1.6621 (1.6553–1.6697) | 2.637 (2.603–2.645) | 0.4683 (0.4659–0.4687) | 0.8979 (0.8969–0.9006) | 267 (267–267) | 281 (281–281) | 60587 (60587–60587) | 68560 (68560–68560) | 357 (357–357) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_10_flow_fx` | 1 | 3 | 1.9259 (1.9259–1.9458) | 3.051 (3.002–3.199) | 0.5162 (0.5130–0.5221) | 0.8985 (0.8966–0.8994) | 279 (278–279) | 304 (304–304) | 62592 (62592–62593) | 71050 (71050–71050) | 404 (404–404) | 557 (557–557) | 384.4 (384.4–384.4) |
| `baseline` | 1 | 3 | 1.9289 (1.9282–1.9429) | 2.995 (2.974–3.095) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 279 (278–279) | 304 (304–304) | 62592 (62592–62592) | 71050 (71050–71050) | 404 (404–404) | 566 (566–566) | 384.4 (384.4–384.4) |
| entry 2 `baseline` | 1 | 3 | 1.6300 (1.6100–1.6350) | 2.562 (2.497–2.599) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 277 (277–277) | 60582 (60582–60582) | 68500 (68500–68500) | 343 (343–343) | 482 (482–482) | 375.9 (375.9–375.9) |
| `d4_p01_composition` | 4 | 3 | 1.6747 (1.6733–1.6929) | 2.698 (2.641–2.729) | 0.4686 (0.4674–0.4731) | 0.9595 (0.9581–0.9600) | 268 (268–268) | 286 (286–286) | 116492 (116492–116492) | 135414 (135414–135414) | 347 (347–347) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_9_fx` | 4 | 3 | 1.6757 (1.6725–1.6758) | 2.733 (2.692–2.735) | 0.4694 (0.4688–0.4730) | 0.9625 (0.9596–0.9644) | 270 (270–270) | 288 (288–288) | 116739 (116739–116739) | 135670 (135670–135670) | 361 (361–361) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_10_flow_fx` | 4 | 3 | 1.9810 (1.9259–1.9851) | 3.092 (3.030–3.424) | 0.5255 (0.5164–0.5331) | 0.9602 (0.9589–0.9606) | 282 (282–282) | 307 (307–307) | 118754 (118753–118762) | 138022 (138022–138022) | 408 (407–408) | 557 (557–557) | 384.4 (384.4–384.4) |
| `density_4_scale1` | 4 | 3 | 1.9384 (1.9320–1.9395) | 3.067 (3.058–3.108) | 0.5134 (0.5126–0.5211) | 0.9611 (0.9584–0.9615) | 282 (282–282) | 307 (307–311) | 118753 (118748–118753) | 138022 (138022–138022) | 407 (407–408) | 566 (566–566) | 384.4 (383.9–384.4) |
| entry 2 `density_4_scale1` | 4 | 3 | 1.6374 (1.6254–1.7196) | 2.575 (2.561–3.123) | 0.4620 (0.4611–0.4838) | 0.9563 (0.9550–0.9570) | 267 (267–267) | 285 (285–285) | 116470 (116470–116470) | 135392 (135392–135392) | 346 (346–346) | 482 (482–482) | 375.9 (375.9–375.9) |

The one row not accounted for is a peak: the highest draw calls of one snapshot of one run (`render_counts.draw_calls.max`
of `density_4_scale1_warm3`, 311; 307 in the other two warm runs and in every warm run of `d4_layers_10_flow_fx`).
The highest draw calls that the FLOW effects add is +23 at density 1 and +19 at density 4 (differences of the
medians of the highest values): which of the 36 multimeshes of the FLOW effects are drawn at the moment of the
highest snapshot changes from run to run. What set the peak of 311 was not examined (section 15).

### 10.3 The quantities that Phase 02 adds (R18)

| Quantity | Path in the result | First measured budget: largest of the nine warm runs of `density_4_scale1`, `density_4_scale2` and `races_d4` | Largest of the six 20 s runs | Largest of the three race runs (330 s) | Largest of the extra warm runs of a close point at the budget density (R22, beside) | `baseline` (density 1) | `races` (density 1) | The same in every warm run of the sweep |
|---|---|---|---|---|---|---|---|---|
| FLOW effects: nodes | `flow_effects.nodes` | 40 | 40 | 40 | 40 | 40 | 40 | yes |
| FLOW effects: MultiMesh instances of all effects | `flow_effects.instances` | 496 | 496 | 496 | 496 | 496 | 496 | yes |
| FLOW effect `SparksTier1`: instances at the end of the run | `flow_effects.effects.SparksTier1.instances_at_end` | 96 | 96 | 96 | 96 | 96 | 96 | yes |
| FLOW effect `SparksTier2`: instances at the end of the run | `flow_effects.effects.SparksTier2.instances_at_end` | 96 | 96 | 96 | 96 | 96 | 96 | yes |
| FLOW effect `SparksTier3`: instances at the end of the run | `flow_effects.effects.SparksTier3.instances_at_end` | 96 | 96 | 96 | 96 | 96 | 96 | yes |
| FLOW effect `PipsTier1`: instances at the end of the run | `flow_effects.effects.PipsTier1.instances_at_end` | 12 | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `PipsTier2`: instances at the end of the run | `flow_effects.effects.PipsTier2.instances_at_end` | 12 | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `PipsTier3`: instances at the end of the run | `flow_effects.effects.PipsTier3.instances_at_end` | 12 | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `PipsUnlit`: instances at the end of the run | `flow_effects.effects.PipsUnlit.instances_at_end` | 12 | 12 | 12 | 12 | 12 | 12 | yes |
| FLOW effect `Trail`: instances at the end of the run | `flow_effects.effects.Trail.instances_at_end` | 80 | 80 | 80 | 80 | 80 | 80 | yes |
| FLOW effect `Accent`: instances at the end of the run | `flow_effects.effects.Accent.instances_at_end` | 80 | 80 | 80 | 80 | 80 | 80 | yes |
| FLOW effects: MultiMeshes | `phase02_additions.flow_effects.multimeshes` | 36 | 36 | 36 | 36 | 36 | 36 | yes |
| FLOW effects: mesh surfaces | `phase02_additions.flow_effects.mesh_surfaces` | 36 | 36 | 36 | 36 | 36 | 36 | yes |
| FLOW effects: distinct materials | `phase02_additions.flow_effects.distinct_materials` | 24 | 24 | 24 | 24 | 24 | 24 | yes |
| HUD layer: nodes | `phase02_additions.hud_layer.nodes` | 96 | 96 | 96 | 96 | 96 | 96 | yes |
| HUD feedback (callouts, boost overlay, offscreen markers): nodes | `phase02_additions.hud_feedback.nodes` | 28 | 28 | 28 | 28 | 28 | 28 | yes |
| Cues: nodes (the AudioManager and its voices) | `phase02_additions.audio.nodes` | 9 | 9 | 9 | 9 | 9 | 9 | yes |
| Cues: voice cap | `audio.voice_cap` | 8 | 8 | 8 | 8 | 8 | 8 | yes |
| Cues: voices playing at once, highest | `audio.voices_max` | 5 | 4 | 5 | 4 | 4 | 5 | no |
| All additions: nodes | `phase02_additions.total.nodes` | 77 | 77 | 77 | 77 | 77 | 77 | yes |
| All additions: MultiMesh instances | `phase02_additions.total.multimesh_instances` | 496 | 496 | 496 | 496 | 496 | 496 | yes |
| All additions: mesh surfaces | `phase02_additions.total.mesh_surfaces` | 36 | 36 | 36 | 36 | 36 | 36 | yes |
| All additions: distinct materials | `phase02_additions.total.distinct_materials` | 24 | 24 | 24 | 24 | 24 | 24 | yes |

R18 derives the budget of each quantity from the nine warm runs at the budget density 4 (`density_4_scale1`, the
first three of `density_4_scale2` and `races_d4`); the six extra warm runs of the close point stand beside them.
`resources/benchmark/budget_phase02_flow_additions.json` holds these 23 values (`PHASE02_FILE_CHECK limits=23
equal_to_the_runs=23 provisional=true`); its two counts of distinct materials fell from 36 to 24 with the change of
section 3, and no limit rose (`docs/PERFORMANCE_BUDGETS.md` section 9).

## 11. A full race and five consecutive races

`races` (330 s, density 1) runs five complete races and the start of a sixth in one process; `races_d4` (R18) runs
the same at the budget density; `races_debug` runs `races` on the debug build, the labelled memory source (KI-027).

### 11.1 Release build, warm runs

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 179352 | 6 | 5 | 1.8400 | 2.981 | 32.655 | 0 | 0 | 1161 | 52.135 | 1 |
| `races_warm2` | 177068 | 6 | 5 | 1.8637 | 3.078 | 29.557 | 0 | 0 | 1150 | 55.232 | 1 |
| `races_warm3` | 175691 | 6 | 5 | 1.8783 | 3.112 | 38.651 | 1 | 0 | 1194 | 53.711 | 1 |

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 | 0.000 | yes | 34305 | 2.991 | 32.655 | 0 | 0 | 32.655 | 383.9 | 566 | 3509 |
| `races_warm1` | 2 | 63.370 | yes | 34459 | 2.969 | 10.206 | 0 | 0 | 10.206 | 384.0 | 566 | 3511 |
| `races_warm1` | 3 | 126.737 | yes | 34418 | 2.997 | 9.962 | 0 | 0 | 9.962 | 384.0 | 566 | 3509 |
| `races_warm1` | 4 | 190.105 | yes | 34427 | 2.961 | 9.224 | 0 | 0 | 9.224 | 384.0 | 566 | 3511 |
| `races_warm1` | 5 | 253.472 | yes | 34608 | 2.983 | 10.560 | 0 | 0 | 10.560 | 384.0 | 566 | 3509 |
| `races_warm1` | 6 | 316.840 | no | 7135 | 2.982 | 9.940 | 0 | 0 | 9.940 | 384.0 | 566 | 3121 |
| `races_warm2` | 1 | 0.000 | yes | 33224 | 3.276 | 29.557 | 0 | 0 | 29.557 | 383.9 | 566 | 3510 |
| `races_warm2` | 2 | 63.370 | yes | 34177 | 3.026 | 10.305 | 0 | 0 | 10.305 | 384.0 | 566 | 3511 |
| `races_warm2` | 3 | 126.737 | yes | 34265 | 3.012 | 9.494 | 0 | 0 | 9.494 | 384.0 | 566 | 3509 |
| `races_warm2` | 4 | 190.104 | yes | 34068 | 3.027 | 9.779 | 0 | 0 | 9.779 | 384.0 | 566 | 3511 |
| `races_warm2` | 5 | 253.471 | yes | 34220 | 3.027 | 9.296 | 0 | 0 | 9.296 | 384.0 | 566 | 3509 |
| `races_warm2` | 6 | 316.840 | no | 7114 | 2.944 | 10.483 | 0 | 0 | 10.483 | 384.0 | 566 | 3121 |
| `races_warm3` | 1 | 0.000 | yes | 33593 | 3.107 | 38.651 | 1 | 0 | 38.651 | 383.9 | 566 | 3509 |
| `races_warm3` | 2 | 63.371 | yes | 33299 | 3.293 | 10.313 | 0 | 0 | 10.313 | 384.0 | 566 | 3511 |
| `races_warm3` | 3 | 126.738 | yes | 33923 | 3.030 | 8.497 | 0 | 0 | 8.497 | 384.0 | 566 | 3509 |
| `races_warm3` | 4 | 190.106 | yes | 33940 | 3.039 | 9.725 | 0 | 0 | 9.725 | 384.0 | 566 | 3511 |
| `races_warm3` | 5 | 253.473 | yes | 33833 | 3.120 | 9.574 | 0 | 0 | 9.574 | 384.0 | 566 | 3509 |
| `races_warm3` | 6 | 316.841 | no | 7103 | 2.888 | 9.297 | 0 | 0 | 9.297 | 384.0 | 566 | 3121 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_warm2` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_warm3` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

In the three warm runs the longest frame of each start of a process (race 1) is 32.655, 29.557 and 38.651 ms; the
longest frame in the first second of every restart (races 2 to 6) is 8.497 to 10.560 ms. Hitches over 33 ms: 0, 0 and 1 (the start of
race 1 of `races_warm3`); over 50 ms: none. From race 1 to race 5 no node is added and the video memory grows by
131,072 bytes; the recorder stays inside its reserve.

### 11.2 Release build, cold run

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 177228 | 6 | 5 | 1.8620 | 3.062 | 78.406 | 1 | 1 | 1155 | 54.649 | 1 |

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | 33712 | 3.151 | 78.406 | 1 | 1 | 78.406 | 383.9 | 566 | 3510 |
| `races_cold1` | 2 | 63.371 | yes | 34012 | 3.053 | 10.186 | 0 | 0 | 10.186 | 384.0 | 566 | 3511 |
| `races_cold1` | 3 | 126.738 | yes | 34034 | 3.078 | 8.416 | 0 | 0 | 8.416 | 384.0 | 566 | 3509 |
| `races_cold1` | 4 | 190.106 | yes | 34086 | 3.056 | 9.087 | 0 | 0 | 9.087 | 384.0 | 566 | 3511 |
| `races_cold1` | 5 | 253.473 | yes | 34268 | 2.993 | 10.156 | 0 | 0 | 10.156 | 384.0 | 566 | 3509 |
| `races_cold1` | 6 | 316.841 | no | 7116 | 2.864 | 9.948 | 0 | 0 | 9.948 | 384.0 | 566 | 3121 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

The cold run (`--clear-shader-cache`) has its longest frame, 78.406 ms, at the start of race 1; its restarts stay at
8.416 to 10.186 ms.

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 | yes | 31931 | 173,285,712 | 173,283,268 | 0 | 24.396 | 566 | 3510 |
| `races_debug_warm1` | 2 | yes | 32031 | 173,302,152 | 173,298,136 | 14,868 | 10.665 | 566 | 3511 |
| `races_debug_warm1` | 3 | yes | 32040 | 173,301,684 | 173,298,820 | 15,552 | 11.415 | 566 | 3509 |
| `races_debug_warm1` | 4 | yes | 31654 | 173,303,544 | 173,299,528 | 16,260 | 9.791 | 566 | 3511 |
| `races_debug_warm1` | 5 | yes | 32153 | 173,303,052 | 173,300,188 | 16,920 | 10.962 | 566 | 3509 |
| `races_debug_warm1` | 6 | no | 6753 | 173,043,276 | 173,043,100 | -240,168 | 9.293 | 566 | 3121 |
| `races_debug_warm2` | 1 | yes | 31714 | 173,285,712 | 173,283,268 | 0 | 23.610 | 566 | 3509 |
| `races_debug_warm2` | 2 | yes | 31371 | 173,302,152 | 173,298,136 | 14,868 | 11.407 | 566 | 3511 |
| `races_debug_warm2` | 3 | yes | 31871 | 173,301,684 | 173,298,820 | 15,552 | 10.766 | 566 | 3509 |
| `races_debug_warm2` | 4 | yes | 31856 | 173,303,544 | 173,299,528 | 16,260 | 11.001 | 566 | 3511 |
| `races_debug_warm2` | 5 | yes | 31721 | 173,303,052 | 173,300,188 | 16,920 | 10.825 | 566 | 3509 |
| `races_debug_warm2` | 6 | no | 6631 | 173,043,276 | 173,043,100 | -240,168 | 11.693 | 566 | 3121 |
| `races_debug_warm3` | 1 | yes | 31937 | 173,285,712 | 173,283,268 | 0 | 24.041 | 566 | 3509 |
| `races_debug_warm3` | 2 | yes | 31842 | 173,302,152 | 173,298,136 | 14,868 | 11.685 | 566 | 3511 |
| `races_debug_warm3` | 3 | yes | 31914 | 173,301,684 | 173,298,820 | 15,552 | 11.227 | 566 | 3510 |
| `races_debug_warm3` | 4 | yes | 32033 | 173,303,544 | 173,299,528 | 16,260 | 10.968 | 566 | 3511 |
| `races_debug_warm3` | 5 | yes | 32067 | 173,303,052 | 173,300,188 | 16,920 | 11.055 | 566 | 3509 |
| `races_debug_warm3` | 6 | no | 6732 | 173,043,276 | 173,043,100 | -240,168 | 11.522 | 566 | 3121 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm2` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm3` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

The static memory of the debug build grows by 16,920 bytes from race 1 to race 5 (last snapshot; largest snapshot
17,340 bytes) in each warm run, inside 4 MiB (R10; entry 2: 4,445,596 bytes, which held the recorder's own storage,
KI-061).

### 11.4 Debug build, cold run: memory per race (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 31953 | 173,285,712 | 173,283,268 | 0 | 28.531 | 566 | 3510 |
| `races_debug_cold1` | 2 | yes | 32009 | 173,302,152 | 173,298,136 | 14,868 | 10.805 | 566 | 3511 |
| `races_debug_cold1` | 3 | yes | 30790 | 173,301,684 | 173,298,820 | 15,552 | 10.005 | 566 | 3509 |
| `races_debug_cold1` | 4 | yes | 31958 | 173,303,544 | 173,299,528 | 16,260 | 10.912 | 566 | 3511 |
| `races_debug_cold1` | 5 | yes | 31796 | 173,303,052 | 173,300,188 | 16,920 | 10.858 | 566 | 3509 |
| `races_debug_cold1` | 6 | no | 6731 | 173,043,276 | 173,043,100 | -240,168 | 10.154 | 566 | 3121 |

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

### 11.5 Every run with a frame over 33 ms

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_cold1` | release | 1 | 1 | 78.406 | 1 | yes |
| `races_warm3` | release | 1 | 0 | 38.651 | 1 | yes |
| `races_d4_cold1` | release | 1 | 0 | 35.693 | 1 | yes |
| `races_d4_warm1` | release | 1 | 1 | 55.143 | 1 | yes |
| `races_d4_warm3` | release | 1 | 1 | 65.325 | 1 | yes |

Every frame over 33 ms of the campaign lies in the first second of race 1 of a race run, the start of the process:
78.406 ms (`races_cold1`), 38.651 ms (`races_warm3`), 35.693 ms (`races_d4_cold1`), 55.143 ms (`races_d4_warm1`) and
65.325 ms (`races_d4_warm3`). No frame over 33 ms lies in the middle of a race or at a restart, and no 20 s run has
one.

## 12. The moving-hazard check of the instrument

| Build, simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| debug build, simulation on, 1 | 4 | 0.000000–0.000006 | yes |
| release build, simulation off (kinematic stand-in) | 8 | 0.000003–0.000014 | yes |
| release build, simulation on, 0 | 107 | 0.000000–0.000015 | yes |
| release build, simulation on, 1 | 9 | 0.000003–0.000012 | yes |

In each of the 128 runs that record the check the drawn moving hazard stays within 0.001 m of the simulated one,
split by build and by the ticks stepped after the measured interval (KI-062; the build column of KI-063).

## 13. Entry 3 against entry 2

Both exported release builds, warm runs, medians; entry 2 is the Phase 01 corridor without FLOW (`p01_composition`
and `d4_p01_composition` are the Phase 01 composition at this commit, compared with entry 2's `baseline` and
`density_4_scale1`).

| Configuration: entry 3 / entry 2 | p99 ms: entry 2 | p99 ms: entry 3 | Difference | Frame mean ms: entry 2 | Frame mean ms: entry 3 | Difference | Render GPU ms: entry 2 | Render GPU ms: entry 3 | Difference |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` / `baseline` | 2.562 | 2.995 | +0.433 | 1.6300 | 1.9289 | +0.2989 | 0.8864 | 0.8915 | +0.0051 |
| `p01_composition` / `baseline` | 2.562 | 2.635 | +0.073 | 1.6300 | 1.6681 | +0.0381 | 0.8864 | 0.8935 | +0.0071 |
| `layers_1_track` / `layers_1_track` | 1.281 | 1.288 | +0.007 | 0.8428 | 0.8544 | +0.0116 | 0.6107 | 0.6222 | +0.0115 |
| `layers_2_facades` / `layers_2_facades` | 1.539 | 1.527 | -0.012 | 1.0291 | 1.0423 | +0.0132 | 0.8049 | 0.8144 | +0.0095 |
| `layers_3_crowd` / `layers_3_crowd` | 1.555 | 1.556 | +0.001 | 1.0421 | 1.0546 | +0.0125 | 0.8136 | 0.8246 | +0.0110 |
| `layers_4_skyline` / `layers_4_skyline` | 1.573 | 1.644 | +0.071 | 1.0761 | 1.0997 | +0.0236 | 0.8481 | 0.8574 | +0.0093 |
| `layers_5_train` / `layers_5_train` | 1.600 | 1.563 | -0.037 | 1.1197 | 1.1198 | +0.0001 | 0.8530 | 0.8409 | -0.0121 |
| `layers_6_racers` / `layers_6_racers` | 1.998 | 1.974 | -0.024 | 1.3543 | 1.3774 | +0.0231 | 0.8890 | 0.8875 | -0.0015 |
| `layers_7_simulation` / `layers_7_simulation` | 2.000 | 1.965 | -0.035 | 1.3637 | 1.3750 | +0.0113 | 0.8894 | 0.8909 | +0.0015 |
| `layers_8_hud` / `layers_8_hud` | 2.431 | 2.485 | +0.054 | 1.5084 | 1.5427 | +0.0343 | 0.8886 | 0.8909 | +0.0023 |
| `layers_9_fx` / `baseline` | 2.562 | 2.637 | +0.075 | 1.6300 | 1.6621 | +0.0321 | 0.8864 | 0.8979 | +0.0115 |
| `quality_medium` / `quality_medium` | 2.323 | 2.739 | +0.416 | 1.4232 | 1.7065 | +0.2833 | 0.5977 | 0.6024 | +0.0047 |
| `quality_low` / `quality_low` | 2.152 | 2.710 | +0.558 | 1.3020 | 1.5972 | +0.2952 | 0.3801 | 0.4242 | +0.0441 |
| `res_720p` / `res_720p` | 2.546 | 2.997 | +0.451 | 1.6216 | 1.9307 | +0.3091 | 0.5194 | 0.5633 | +0.0439 |
| `density_0p5_scale1` / `density_0p5_scale1` | 2.545 | 3.056 | +0.511 | 1.6263 | 1.9419 | +0.3156 | 0.8773 | 0.8785 | +0.0012 |
| `density_2_scale1` / `density_2_scale1` | 2.553 | 3.054 | +0.501 | 1.6276 | 1.9309 | +0.3033 | 0.9187 | 0.9236 | +0.0049 |
| `density_4_scale1` / `density_4_scale1` | 2.575 | 3.067 | +0.492 | 1.6374 | 1.9384 | +0.3010 | 0.9563 | 0.9611 | +0.0048 |
| `density_8_scale1` / `density_8_scale1` | 2.515 | 3.058 | +0.543 | 1.6411 | 1.9319 | +0.2908 | 1.0419 | 1.0399 | -0.0020 |
| `density_0p5_scale2` / `density_0p5_scale2` | 3.897 | 3.920 | +0.023 | 3.1422 | 3.1602 | +0.0180 | 2.6836 | 2.7129 | +0.0293 |
| `density_1_scale2` / `density_1_scale2` | 3.942 | 3.955 | +0.013 | 3.1973 | 3.2052 | +0.0079 | 2.7282 | 2.7575 | +0.0293 |
| `density_2_scale2` / `density_2_scale2` | 3.983 | 4.015 | +0.032 | 3.2554 | 3.2737 | +0.0183 | 2.7824 | 2.8098 | +0.0274 |
| `density_4_scale2` / `density_4_scale2` | 4.082 | 4.091 | +0.009 | 3.3356 | 3.3424 | +0.0068 | 2.8574 | 2.8686 | +0.0112 |
| `density_8_scale2` / `density_8_scale2` | 4.167 | 4.245 | +0.078 | 3.4555 | 3.4846 | +0.0291 | 2.9705 | 2.9949 | +0.0244 |
| `d4_p01_composition` / `density_4_scale1` | 2.575 | 2.698 | +0.123 | 1.6374 | 1.6747 | +0.0373 | 0.9563 | 0.9595 | +0.0032 |

| Configuration: entry 3 / entry 2 | Quantity | Entry 2 | Entry 3 | Entry 3 minus entry 2 (medians) |
|---|---|---|---|---|
| `baseline` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 2.995 (2.974–3.095) | +0.433 |
| `baseline` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 1.9289 (1.9282–1.9429) | +0.2989 |
| `baseline` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8915 (0.8868–0.8937) | +0.0051 |
| `baseline` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 302.64 (287.08–304.98) | -44.14 |
| `baseline` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.5153 (0.5151–0.5186) | +0.0516 |
| `baseline` / `baseline` | Draw calls | 264 (264–264) | 279 (278–279) | +15 |
| `baseline` / `baseline` | Primitives | 60582 (60582–60582) | 62592 (62592–62592) | +2010 |
| `baseline` / `baseline` | Objects in frame | 343 (343–343) | 404 (404–404) | +61 |
| `baseline` / `baseline` | Nodes | 482 (482–482) | 566 (566–566) | +84 |
| `baseline` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 384.4 (384.4–384.4) | +8.5 |
| `p01_composition` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 2.635 (2.586–2.676) | +0.073 |
| `p01_composition` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 1.6681 (1.6471–1.6727) | +0.0381 |
| `p01_composition` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8935 (0.8932–0.8937) | +0.0071 |
| `p01_composition` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 345.44 (342.42–350.66) | -1.34 |
| `p01_composition` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.4681 (0.4630–0.4685) | +0.0044 |
| `p01_composition` / `baseline` | Draw calls | 264 (264–264) | 265 (265–265) | +1 |
| `p01_composition` / `baseline` | Primitives | 60582 (60582–60582) | 60604 (60604–60604) | +22 |
| `p01_composition` / `baseline` | Objects in frame | 343 (343–343) | 344 (344–344) | +1 |
| `p01_composition` / `baseline` | Nodes | 482 (482–482) | 517 (517–517) | +35 |
| `p01_composition` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 376.0 (376.0–376.0) | +0.1 |

At render scale 1.0 the FLOW corridor reads 0.416 to 0.558 ms more p99 than entry 2 (`baseline` +0.433 ms, +0.2989
ms of mean frame time) with almost the same render GPU time (+0.0051 ms at `baseline`); the Phase 01 composition
of this commit reads +0.073 ms (+0.123 ms at density 4). Under the proxy the points read 0.009 to 0.078 ms more p99
and 0.011 to 0.029 ms more render GPU time than in entry 2.

## 14. Open issues

Lists, not tables: every table of this addendum is a table of `EV/tables3.md`.

1. **Gate G6 is not passed** (section 4.6; R19 item 3; KI-071, OPEN, deferred by D-030). One row of `density_4_scale1`
   is not accounted for by the additions measured at density 4: the highest draw calls of one run, 287 after the
   additions against 285. The breach of the proxy (R9 item 3) that this repair was scheduled for is not seen.
   **Next concrete fix:** lower the draw calls of the FLOW effects at their peak, and make them steady: draw the nine
   multimeshes of a racer as fewer (for example the sparks of the three tiers in one multimesh with the tier colour
   per instance, the four pip effects in one, the trail and the band in one: 36 to 12 for the four racers), keeping
   the caps, the drawn instances and the pictures (before/after captures); export both builds again and repeat every
   run by R16 to R22. Or the gate review decides, on this evidence, how R19 item 3 reads a row of a peak snapshot,
   whose additions are differences of medians of the highest values of other runs. No limit, budget, target or count
   is changed in either case.
2. **The step of the FLOW effects at render scale 1.0** reads +0.414 ms of p99 (+0.2638 ms of mean frame time;
   section 5.3), although the update of the effects fell from 235.1 to 90.8 µs per frame in the probe (section 5.5).
   The switch moves the effects, the camera feedback and the HUD feedback together, and their parts were not
   measured on the builds of this campaign (the diagnostics of section 5.5 ran before the change).
3. **The Phase 01 file has no room for the items of Phase 02** (KI-069; section 10). Reading its breaches needs the
   accounting of R9 item 5 and R19. Proposed follow-up: the next derivation of the corridor's scene budgets, with the
   FLOW items running, by the method of `docs/PERFORMANCE_BUDGETS.md` section 6.
4. **The margins at the deciding points are narrow** (KI-029): under the proxy density 4 stays inside by 0.074 ms by
   the median of nine warm runs that range from 4.031 to 4.320 ms; before R22 one diagnostic build read 0.496 ms more
   median p99 in one session than in another. A repeat could move the budget density.
5. **The benchmark effect clocks are faster than the shipped ones** (entry 3 section 4.3), so the drawn counts are
   the caps, which the shipped clocks do not reach. What the shipped effects cost in a race is at most what is
   measured here; it is not measured separately.
6. **Six pipeline compilations inside the measured interval** in the runs with the FLOW effects (two in entry 3;
   section 9). No frame over 33 ms results; which draws compile them, and whether the four more come from the
   shaders of section 3, was not examined. The warm-up of the scene change (Phase 09) is the designed place to
   absorb them.
7. **Every scene becomes ready later than in entry 2** (warm medians 1132 to 1173 ms against 957 to 996 ms; section
   9), also the track-only scene; the cause was not examined.
8. **The first second of the first race of a process holds the longest frames** (29.557 to 38.651 ms in the warm
   release runs of `races`, up to 65.325 ms in those of `races_d4`, 78.406 ms cold; section 11.5; KI-043), as in
   entries 2 and 3. No frame over 33 ms lies in the middle of a race or at a restart in this campaign.
9. **No RAM figure in a release build** (KI-027); the debug build is the labelled memory source.

## 15. Unverified, blocked, or not applicable yet

- **The performance gate of Phase 02:** **NOT PASSED** (section 4.6; section 14 item 1; KI-071, OPEN, deferred).
- **The game meeting the 120 FPS target of 09** (8.33 ms, 1 % low of at least 90 FPS) on the reference PC: **not
  claimed**. The prototype corridor with FLOW stays inside both numbers on the reference PC with the release build
  (R9 item 4); the finished game has athletes, card effects, networking and production art that this corridor does
  not have.
- **Lower-spec configuration** (stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS): **unverified, external,
  BLOCKED** (EXT1; KI-003). The `low` profile on the reference PC (p99 2.710 ms, section 6) and render scale 2.0
  (section 7) are labelled proxies, not lower-spec hardware.
- **Representative midrange PC:** **unverified, BLOCKED** (EXT1; KI-004; D-025 names the hardware classes as an
  assumption, and no such machine exists).
- **Platform GPU and CPU profilers and the interactive Godot profiler:** **BLOCKED** (KI-006); every value is the
  engine's own monitor or render time, and the per-item costs of section 5.5 come from toggles and timers of the
  harness.
- **How much of the change of the proxy point between the second and the third repair campaign comes from the change
  of section 3, and how much from the state of the machine:** **unverified** (section 5.5; KI-029).
- **What set the peak of 311 draw calls of `density_4_scale1_warm3`:** **unverified** (section 10.2).
- **Network rates:** **not applicable yet** (Phase 05). **Championship scenario:** **not applicable yet** (Phase 06;
  KI-023).
- **Load stalls of the application's scene changes:** **not measurable yet**; the start and restart stalls of section
  11 are those of this benchmark scene (KI-023).
- **RAM of the process in a release build:** **unverified** (KI-027).
- **Voices at once beyond 5:** **unverified**; another sequence of FLOW events could overlap more cues (the cap is 8).
- **What the cues sound like to a person:** **unverified** (KI-007).
- **The unmeasured part of the reserved share** (2.733 ms for card effects, networking and the final athletes):
  **unverified assumption** (A-053). Phases 05, 07 and 09 measure those items.
- **A player's first launch with an empty driver cache:** **unverified** (section 9).
- **Other load on the machine during the runs:** **unverified.** A worker cannot see other processes; every run had
  the focus, and no two runs overlapped beyond the 1 s tolerance of the check (section 3); the runs were started one
  after the other.
- **Whether `high` is the "visually faithful recommended preset" of 09:** **unverified** (the visual gates of Phase
  08).
- **Export through `tools/dev/export`:** **not run** (denied; KI-030); the engine command of A-042 was used.
- **The units of the render-time values and of the primitives monitor:** **unverified** (KI-025).
- **Independent review of this addendum:** **not done yet**: the review of task `02-phase02-performance-fix1-2` and
  the Phase 02 gate.
