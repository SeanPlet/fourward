# Tables of task 01-performance-baseline

Written by `check_runs.gd` from the 100 result files of `bench/` (exported release build
`builds/perf_baseline/perf_baseline.exe`) and the 4 of `bench_debug/` (exported debug build
`builds/perf_baseline_debug/perf_baseline_debug.exe`, the labelled memory source), the five result
sets of entry 1 in `../00-performance-baseline/bench_exported/` and `memory_replay/`. Do not edit by
hand. Each warm cell is `median (min–max)` of the warm runs of one configuration (nearest rank, so a
measured value); cold runs stand in tables of their own; no number of the editor binary is here.
MiB = bytes / 1048576. The unreserved share in force is 4.165 ms (rules R3 and R6).

## Hardware and configuration (the same record in all 104 result files)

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

## The metric list of 09: `baseline`, warm runs, exported release build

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

## The rules of the log applied (COMMANDS.md section 2), exported release build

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

## Layer by layer, warm runs, exported release build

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

## What each step adds (differences of the medians above), exported release build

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

## The cost of the reserved items (R6), exported release build

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.398 | +0.2346 | +0.0832 | +0.0360 |
| The simulation (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | +0.002 | +0.0094 | +0.0019 | +0.0004 |
| The HUD shell | `layers_8_hud` − `layers_7_simulation` | +0.431 | +0.1447 | +0.0587 | -0.0008 |
| The effects (10 emitters, 376 particles) | `baseline` − `layers_8_hud` | +0.131 | +0.1216 | +0.0240 | -0.0022 |
| **All four reserved items (R6)** | `baseline` − `layers_5_train` | +0.962 | +0.5103 | +0.1678 | +0.0334 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.011 | – | – | – |

## Quality profiles, warm runs, exported release build

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Hitches over 50 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 1.6300 (1.6100–1.6350) | 1.557 (1.546–1.558) | 2.214 (2.202–2.217) | 2.562 (2.497–2.599) | inside (1.603 ms to spare) | 4.266 (3.954–4.547) | 346.78 (333.56–365.10) | 0 (0–0) | 0 (0–0) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 60582 (60582–60582) | 375.9 (375.9–375.9) |
| `medium` | `quality_medium` | 3 | 1.4232 (1.4099–1.4272) | 1.355 (1.350–1.360) | 1.985 (1.948–1.996) | 2.323 (2.239–2.371) | inside (1.842 ms to spare) | 3.843 (3.421–4.396) | 382.57 (367.91–410.90) | 0 (0–0) | 0 (0–0) | 0.3832 (0.3810–0.3868) | 0.5977 (0.5975–0.5988) | 224 (224–224) | 44690 (44689–44690) | 244.1 (244.1–244.1) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.3020 (1.3018–1.3046) | 1.245 (1.243–1.245) | 1.848 (1.831–1.872) | 2.152 (2.104–2.209) | inside (2.013 ms to spare) | 3.740 (3.689–3.752) | 411.77 (407.02–437.76) | 0 (0–0) | 0 (0–0) | 0.3456 (0.3425–0.3463) | 0.3801 (0.3801–0.3804) | 198 (198–198) | 35902 (35902–35902) | 144.1 (144.1–144.1) |

## 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB | Texture memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 1.6216 (1.6175–1.6420) | 1.550 (1.548–1.556) | 2.219 (2.214–2.285) | 2.546 (2.541–2.786) | 350.53 (315.30–360.89) | 0.4734 (0.4717–0.4769) | 0.5194 (0.5182–0.5196) | 237.0 (237.0–237.0) | 165.4 (165.4–165.4) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 1.6300 (1.6100–1.6350) | 1.557 (1.546–1.558) | 2.214 (2.202–2.217) | 2.562 (2.497–2.599) | 346.78 (333.56–365.10) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 375.9 (375.9–375.9) | 296.3 (296.3–296.3) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 3 | 3.1973 (3.1887–3.1978) | 3.116 (3.109–3.117) | 3.684 (3.678–3.695) | 3.942 (3.920–3.958) | 245.75 (243.04–246.62) | 0.4698 (0.4694–0.4700) | 2.7282 (2.7217–2.7301) | 1127.8 (1127.8–1127.8) | 981.0 (981.0–981.0) |

## Density sweep (R7): median warm p99, exported release build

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

## Density sweep at render scale 1.0, warm runs, exported release build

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

## Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build

| Density | Configuration | Warm runs | p99 ms | Against 4.165 ms | Frame mean ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 3 | 3.897 (3.879–3.901) | inside (0.268 ms to spare) | 3.1422 (3.1356–3.1437) | 244.04 (243.57–247.03) | 0.4789 (0.4719–0.4807) | 2.6836 (2.6698–2.6874) | 264 (264–264) | 51245 (51245–51245) | 343 (343–343) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 1 | `density_1_scale2` | 3 | 3.942 (3.920–3.958) | inside (0.223 ms to spare) | 3.1973 (3.1887–3.1978) | 245.75 (243.04–246.62) | 0.4698 (0.4694–0.4700) | 2.7282 (2.7217–2.7301) | 264 (264–264) | 60582 (60568–60583) | 343 (343–343) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 2 | `density_2_scale2` | 3 | 3.983 (3.966–4.014) | inside (0.182 ms to spare) | 3.2554 (3.2511–3.2747) | 242.44 (238.79–242.63) | 0.4710 (0.4685–0.4729) | 2.7824 (2.7764–2.7958) | 267 (267–267) | 79264 (79259–79298) | 346 (346–346) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 4 | `density_4_scale2` | 3 | 4.082 (4.000–4.091) | inside (0.083 ms to spare) | 3.3356 (3.3206–3.3404) | 237.52 (235.88–243.16) | 0.4701 (0.4673–0.4789) | 2.8574 (2.8407–2.8594) | 267 (267–267) | 116470 (116470–116552) | 346 (346–346) | 482 (482–482) | 1127.8 (1127.8–1127.8) |
| 8 | `density_8_scale2` | 3 | 4.167 (4.136–4.199) | **exceeds by 0.002 ms** | 3.4555 (3.4431–3.4656) | 233.08 (230.17–236.91) | 0.4776 (0.4739–0.4783) | 2.9705 (2.9600–2.9820) | 268 (268–268) | 192454 (192452–192455) | 347 (347–347) | 482 (482–482) | 1127.8 (1127.8–1127.8) |

## Cold runs, separately, exported release build (one per configuration, before its warm runs)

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

## The scene budgets (R8): Phase 00 values kept, Phase 01 values at the budget density 4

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

## Memory by render scale (the budget is the column at render scale 1.0), exported release build

| Path in the result | Density 4 at render scale 1.0: the budget | Density 4 at render scale 2.0: the proxy, not a budget | Density 1 at render scale 1.0 | Density 1 at render scale 2.0 |
|---|---|---|---|---|
| `memory.video_bytes.max` | 394,166,272 (375.9 MiB) | 1,182,613,504 (1127.8 MiB) | 394,166,272 (375.9 MiB) | 1,182,613,504 (1127.8 MiB) |
| `memory.texture_bytes.max` | 310,738,944 (296.3 MiB) | 1,028,669,440 (981.0 MiB) | 310,738,944 (296.3 MiB) | 1,028,669,440 (981.0 MiB) |
| `memory.buffer_bytes.max` | 30,663,108 (29.2 MiB) | 101,165,508 (96.5 MiB) | 30,453,828 (29.0 MiB) | 100,956,228 (96.3 MiB) |

## Runs against the budget files, exported release build

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 3 | none |
| `density_4_scale1` warm runs | `budget_phase01_stress_corridor.json` | 3 | 3 | none |
| `density_4_scale2` warm runs (render scale 2.0) | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.texture_bytes.max`, `memory.video_bytes.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |

## Race runs, whole run, warm runs, exported release build

| Run | Frames | Measured s | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Pipeline compilations inside the measured interval | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 211374 | 330.000 | 6 | 5 | 1.5612 | 2.537 | 26.919 | 0 | 0 | 0 | 986 | 50.982 | 1 |
| `races_warm2` | 211649 | 330.001 | 6 | 5 | 1.5592 | 2.517 | 28.926 | 0 | 0 | 0 | 980 | 51.759 | 1 |
| `races_warm3` | 212218 | 330.001 | 6 | 5 | 1.5550 | 2.514 | 39.422 | 1 | 0 | 0 | 981 | 51.053 | 1 |

## Per race: start, restarts and hitches, warm runs, exported release build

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

## Growth from the first to the last complete race, warm runs, exported release build

| Run | First and last complete race | Video memory growth: largest / last snapshot, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Static memory growth: largest / last snapshot, bytes | Within 10 nodes |
|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |
| `races_warm2` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |
| `races_warm3` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |

## Race runs, whole run, cold run, exported release build

| Run | Frames | Measured s | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Pipeline compilations inside the measured interval | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 211533 | 330.001 | 6 | 5 | 1.5600 | 2.524 | 28.200 | 0 | 0 | 0 | 982 | 50.921 | 1 |

## Per race: start, restarts and hitches, cold run, exported release build

| Run | Race | Begun at s | Measured from its start | Complete | Frames | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | First frame ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | yes | 40667 | 1.5554 | 2.476 | 28.200 | 0 | 0 | 6.343 | 28.200 | 375.4 | 482 | 2631 |
| `races_cold1` | 2 | 63.253 | yes | yes | 40520 | 1.5610 | 2.527 | 5.926 | 0 | 0 | 5.926 | 5.926 | 375.5 | 482 | 2631 |
| `races_cold1` | 3 | 126.504 | yes | yes | 40619 | 1.5572 | 2.515 | 5.779 | 0 | 0 | 5.779 | 5.779 | 375.5 | 482 | 2631 |
| `races_cold1` | 4 | 189.755 | yes | yes | 40547 | 1.5599 | 2.544 | 5.906 | 0 | 0 | 5.906 | 5.906 | 375.5 | 482 | 2631 |
| `races_cold1` | 5 | 253.005 | yes | yes | 40602 | 1.5578 | 2.571 | 6.748 | 0 | 0 | 5.372 | 5.372 | 375.5 | 482 | 2631 |
| `races_cold1` | 6 | 316.255 | yes | no | 8578 | 1.6024 | 2.560 | 4.938 | 0 | 0 | 4.938 | 4.938 | 375.5 | 482 | 2631 |

## Growth from the first to the last complete race, cold run, exported release build

| Run | First and last complete race | Video memory growth: largest / last snapshot, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Static memory growth: largest / last snapshot, bytes | Within 10 nodes |
|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 131,072 / 131,072 | 0 / 0 | 0 / 0 | 0 / 0 | yes |

## Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)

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

## Growth from the first to the last complete race, warm runs, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | The recorder's own storage, replayed, bytes | Not explained by the recorder, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes |
|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |
| `races_debug_warm2` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |
| `races_debug_warm3` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |

## Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Snapshots | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | The recorder's own storage, replayed: growth from race 1, bytes | Not explained by the recorder, bytes | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 38304 | 253 | 151,572,905 | 151,572,905 | 0 | 0 | 0 | 375.4 | 482 | 2631 |
| `races_debug_cold1` | 2 | yes | 38359 | 253 | 152,949,441 | 152,949,441 | 1,376,536 | 1,363,268 | 13,268 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 3 | yes | 38500 | 253 | 154,176,865 | 154,176,865 | 2,603,960 | 2,590,008 | 13,952 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 4 | yes | 38333 | 253 | 155,836,621 | 155,836,621 | 4,263,716 | 4,249,064 | 14,652 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 5 | yes | 38456 | 253 | 156,018,501 | 156,018,501 | 4,445,596 | 4,430,300 | 15,296 | 375.5 | 482 | 2631 |
| `races_debug_cold1` | 6 | no | 8129 | 56 | 156,019,481 | 156,019,233 | 4,446,328 | 4,430,300 | 16,028 | 375.5 | 482 | 2631 |

## Growth from the first to the last complete race, cold run, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | The recorder's own storage, replayed, bytes | Not explained by the recorder, bytes | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes |
|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 4,445,596 / 4,445,596 | **beyond, by 251,292 bytes** | 4,430,300 | 15,296 | 0 / 0 | 0 / 0 | 131,072 / 131,072 |

## Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_warm3` | release | 1 | 0 | 39.422 | 1 | yes |
| `races_debug_cold1` | debug | 1 | 0 | 36.508 | 1 | yes |

## The moving-hazard check of the instrument (KI-062), both builds

| Simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| simulation off (kinematic stand-in) | 8 | 0.000001–0.000015 | yes |
| simulation on, 0 | 71 | 0.000000–0.000015 | yes |
| simulation on, 1 | 9 | 0.166661–0.166674 | no |

## Entry 2 against entry 1, both exported release builds, warm runs (R11)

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
