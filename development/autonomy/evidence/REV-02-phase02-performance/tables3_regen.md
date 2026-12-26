# Tables of task 02-phase02-performance-fix1-2 (the third repair campaign, R22, of the entry 3 addendum)

Written by `check_runs.gd` from the 140 result files of `bench3/` (exported release build
`builds/perf_phase02_fix3/perf_phase02_fix3.exe`; the 12 runs of rule R19 and the 24 extra warm runs
of the close points of rule R22 among them) and the 4 of `bench3_debug/` (exported debug build
`builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`, the labelled memory source), the warm
result files of entry 2 in `../01-performance-baseline/bench/`, `step_cost3.log` of this folder and
the `step_cost.log` of Phase 01. Those of the earlier repair campaigns stay in
`../02-phase02-performance-fix1-1/tables.md` and `tables2.md`. Do not edit by hand. Each warm cell is
`median (min–max)` of the warm runs of one configuration (nearest rank, so a measured value; nine runs
for each close point of R22, three for every other configuration); cold runs stand in tables of their
own; the only numbers of the editor binary are those of the table labelled "headless editor binary".
MiB = bytes / 1048576. The unreserved share in force is 4.165 ms (rules R3 and R6).

## Hardware and configuration (the same record in all 144 result files)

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

## The metric list of 09: `baseline`, warm runs, exported release build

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

## FLOW events per racer and the end of the simulation, `baseline` and the race runs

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

## End state hash by configuration (every run with the simulation on, cold and warm)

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

## The FLOW effects at their caps (all 96 runs with the FLOW effects on, both builds)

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

## The cues (every configuration with the cues on, cold and warm runs, both builds)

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

## Census of the Phase 02 additions, warm runs (`phase02_additions`)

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

## The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build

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

## Layer by layer, warm runs, exported release build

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

## What each step adds (differences of the medians above), exported release build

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

## The cost of the reserved items (R6), exported release build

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

## Quality profiles, warm runs, exported release build

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 1.9289 (1.9282–1.9429) | 1.853 (1.847–1.857) | 2.618 (2.600–2.651) | 2.995 (2.974–3.095) | inside (1.170 ms to spare) | 5.329 (5.252–5.813) | 302.64 (287.08–304.98) | 0 (0–0) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 279 (278–279) | 62592 (62592–62592) | 384.4 (384.4–384.4) |
| `medium` | `quality_medium` | 3 | 1.7065 (1.7029–1.7121) | 1.627 (1.626–1.635) | 2.378 (2.353–2.381) | 2.739 (2.676–2.742) | inside (1.426 ms to spare) | 4.682 (4.623–4.974) | 331.35 (328.29–333.75) | 0 (0–0) | 0.4274 (0.4269–0.4303) | 0.6024 (0.6010–0.6034) | 239 (239–239) | 46724 (46724–46724) | 252.6 (252.6–252.6) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.5972 (1.5680–1.6116) | 1.512 (1.495–1.522) | 2.260 (2.212–2.280) | 2.710 (2.558–2.726) | inside (1.455 ms to spare) | 5.058 (4.592–5.374) | 320.64 (319.65–354.53) | 0 (0–0) | 0.3834 (0.3747–0.3865) | 0.4242 (0.4211–0.4253) | 213 (213–213) | 37939 (37939–37939) | 152.6 (152.6–152.6) |

## 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 1.9307 (1.9245–1.9349) | 2.997 (2.973–3.121) | 301.73 (278.16–303.73) | 0.5149 (0.5124–0.5201) | 0.5633 (0.5630–0.5634) | 245.5 (245.5–245.5) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 1.9289 (1.9282–1.9429) | 2.995 (2.974–3.095) | 302.64 (287.08–304.98) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 384.4 (384.4–384.4) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 9 | 3.2052 (3.1328–3.3197) | 3.955 (3.841–4.122) | 240.05 (233.57–244.65) | 0.5201 (0.5167–0.5365) | 2.7575 (2.6888–2.8129) | 1136.3 (1136.3–1136.3) |

## Density sweep (R7): median warm p99, exported release build

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.056 (3.037–3.120) | 3.920 (3.892–3.998) | **yes** |
| 1 | 2.995 (2.974–3.095) | 3.955 (3.841–4.122) | **yes** |
| 2 | 3.054 (3.015–3.243) | 4.015 (3.982–4.063) | **yes** |
| 4 | 3.067 (3.058–3.108) | 4.091 (4.031–4.320) | **yes** |
| 8 | 3.058 (3.007–3.118) | 4.245 (4.236–4.267) | no |

## Density sweep at render scale 1.0, warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3.056 (3.037–3.120) | inside (1.109 ms to spare) | 1.9419 (1.9351–1.9476) | 0.5189 (0.5188–0.5206) | 0.8785 (0.8778–0.8793) | 278 (278–278) | 53278 (53278–53278) | 404 (404–404) | 566 (566–566) | 384.4 (384.4–384.4) |
| 1 | `baseline` | 2.995 (2.974–3.095) | inside (1.170 ms to spare) | 1.9289 (1.9282–1.9429) | 0.5153 (0.5151–0.5186) | 0.8915 (0.8868–0.8937) | 279 (278–279) | 62592 (62592–62592) | 404 (404–404) | 566 (566–566) | 384.4 (384.4–384.4) |
| 2 | `density_2_scale1` | 3.054 (3.015–3.243) | inside (1.111 ms to spare) | 1.9309 (1.9227–1.9594) | 0.5131 (0.5095–0.5241) | 0.9236 (0.9206–0.9243) | 281 (281–281) | 81375 (81375–81377) | 407 (407–407) | 566 (566–566) | 384.4 (384.4–384.4) |
| 4 | `density_4_scale1` | 3.067 (3.058–3.108) | inside (1.098 ms to spare) | 1.9384 (1.9320–1.9395) | 0.5134 (0.5126–0.5211) | 0.9611 (0.9584–0.9615) | 282 (282–282) | 118753 (118748–118753) | 407 (407–408) | 566 (566–566) | 384.4 (383.9–384.4) |
| 8 | `density_8_scale1` | 3.058 (3.007–3.118) | inside (1.107 ms to spare) | 1.9319 (1.9235–1.9412) | 0.5090 (0.5086–0.5165) | 1.0399 (1.0379–1.0399) | 282 (282–282) | 194790 (194788–194807) | 408 (408–408) | 566 (566–566) | 384.4 (384.4–384.4) |

## Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 3.920 (3.892–3.998) | inside (0.245 ms to spare) | 3.1602 (3.1353–3.1897) | 0.5210 (0.5174–0.5418) | 2.7129 (2.6968–2.7363) | 278 (278–279) | 53278 (53249–53280) | 404 (404–404) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 1 | `density_1_scale2` | 3.955 (3.841–4.122) | inside (0.210 ms to spare) | 3.2052 (3.1328–3.3197) | 0.5201 (0.5167–0.5365) | 2.7575 (2.6888–2.8129) | 279 (278–279) | 62592 (62592–62595) | 404 (404–405) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 2 | `density_2_scale2` | 4.015 (3.982–4.063) | inside (0.150 ms to spare) | 3.2737 (3.2461–3.2860) | 0.5254 (0.5181–0.5271) | 2.8098 (2.7852–2.8184) | 281 (281–281) | 81375 (81347–81377) | 407 (407–407) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 4 | `density_4_scale2` | 4.091 (4.031–4.320) | inside (0.074 ms to spare) | 3.3424 (3.3171–3.3781) | 0.5225 (0.5190–0.5273) | 2.8686 (2.8467–2.8932) | 282 (282–282) | 118752 (118746–118760) | 407 (407–408) | 566 (566–566) | 1136.3 (1136.3–1136.3) |
| 8 | `density_8_scale2` | 4.245 (4.236–4.267) | **exceeds by 0.080 ms** | 3.4846 (3.4633–3.4890) | 0.5261 (0.5239–0.5283) | 2.9949 (2.9813–3.0035) | 282 (282–282) | 194802 (194790–194807) | 408 (408–408) | 566 (566–566) | 1136.3 (1136.3–1136.3) |

## Cold runs, separately, exported release build (one per configuration, before its warm runs)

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

## R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row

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

## R19 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5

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

## R19 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4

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

## What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build

| Item | Medians compared at density 1 | Medians compared at density 4 | Primitives: density 1 / density 4 | Objects in frame: density 1 / density 4 | Draw calls: density 1 / density 4 | Highest draw calls: density 1 / density 4 | Highest primitives: density 1 / density 4 | p99 ms: density 1 / density 4 | Frame mean ms: density 1 / density 4 |
|---|---|---|---|---|---|---|---|---|---|
| The FLOW race with its FLOW panel fed | `layers_9_fx` − `p01_composition` | `d4_layers_9_fx` − `d4_p01_composition` | -17 / +247 | +13 / +14 | +2 / +2 | +3 / +2 | +38 / +256 | +0.002 / +0.035 | -0.0060 / +0.0010 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | `d4_layers_10_flow_fx` − `d4_layers_9_fx` | +2005 / +2015 | +47 / +47 | +12 / +12 | +23 / +19 | +2490 / +2352 | +0.414 / +0.359 | +0.2638 / +0.3053 |
| The cues | `baseline` − `layers_10_flow_fx` | `density_4_scale1` − `d4_layers_10_flow_fx` | +0 / -1 | +0 / -1 | +0 / +0 | +0 / +0 | +0 / +0 | -0.056 / -0.025 | +0.0030 / -0.0426 |
| All Phase 02 items of the FLOW corridor | `baseline` − `p01_composition` | `density_4_scale1` − `d4_p01_composition` | +1988 / +2261 | +60 / +60 | +14 / +14 | +26 / +21 | +2528 / +2608 | +0.360 / +0.369 | +0.2608 / +0.2637 |
| The Phase 01 composition from entry 2 to entry 3 | `p01_composition` − entry 2 `baseline` | `d4_p01_composition` − entry 2 `density_4_scale1` | +22 / +22 | +1 / +1 | +1 / +1 | +1 / +1 | +22 / +22 | +0.073 / +0.123 | +0.0381 / +0.0373 |

## The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds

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

## The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 4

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

## Runs against the budget files (the tool's own verdict), exported release build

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

## Race runs, whole run, warm runs, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 179352 | 6 | 5 | 1.8400 | 2.981 | 32.655 | 0 | 0 | 1161 | 52.135 | 1 |
| `races_warm2` | 177068 | 6 | 5 | 1.8637 | 3.078 | 29.557 | 0 | 0 | 1150 | 55.232 | 1 |
| `races_warm3` | 175691 | 6 | 5 | 1.8783 | 3.112 | 38.651 | 1 | 0 | 1194 | 53.711 | 1 |

## Per race: start, restarts, hitches and memory, warm runs, exported release build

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

## Growth from the first to the last complete race, warm runs, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_warm2` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_warm3` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Race runs, whole run, cold run, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 177228 | 6 | 5 | 1.8620 | 3.062 | 78.406 | 1 | 1 | 1155 | 54.649 | 1 |

## Per race: start, restarts, hitches and memory, cold run, exported release build

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | 33712 | 3.151 | 78.406 | 1 | 1 | 78.406 | 383.9 | 566 | 3510 |
| `races_cold1` | 2 | 63.371 | yes | 34012 | 3.053 | 10.186 | 0 | 0 | 10.186 | 384.0 | 566 | 3511 |
| `races_cold1` | 3 | 126.738 | yes | 34034 | 3.078 | 8.416 | 0 | 0 | 8.416 | 384.0 | 566 | 3509 |
| `races_cold1` | 4 | 190.106 | yes | 34086 | 3.056 | 9.087 | 0 | 0 | 9.087 | 384.0 | 566 | 3511 |
| `races_cold1` | 5 | 253.473 | yes | 34268 | 2.993 | 10.156 | 0 | 0 | 10.156 | 384.0 | 566 | 3509 |
| `races_cold1` | 6 | 316.841 | no | 7116 | 2.864 | 9.948 | 0 | 0 | 9.948 | 384.0 | 566 | 3121 |

## Growth from the first to the last complete race, cold run, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

## Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)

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

## Growth from the first to the last complete race, warm runs, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm2` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm3` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 31953 | 173,285,712 | 173,283,268 | 0 | 28.531 | 566 | 3510 |
| `races_debug_cold1` | 2 | yes | 32009 | 173,302,152 | 173,298,136 | 14,868 | 10.805 | 566 | 3511 |
| `races_debug_cold1` | 3 | yes | 30790 | 173,301,684 | 173,298,820 | 15,552 | 10.005 | 566 | 3509 |
| `races_debug_cold1` | 4 | yes | 31958 | 173,303,544 | 173,299,528 | 16,260 | 10.912 | 566 | 3511 |
| `races_debug_cold1` | 5 | yes | 31796 | 173,303,052 | 173,300,188 | 16,920 | 10.858 | 566 | 3509 |
| `races_debug_cold1` | 6 | no | 6731 | 173,043,276 | 173,043,100 | -240,168 | 10.154 | 566 | 3121 |

## Growth from the first to the last complete race, cold run, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 17,340 / 16,920 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

## Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_cold1` | release | 1 | 1 | 78.406 | 1 | yes |
| `races_warm3` | release | 1 | 0 | 38.651 | 1 | yes |
| `races_d4_cold1` | release | 1 | 0 | 35.693 | 1 | yes |
| `races_d4_warm1` | release | 1 | 1 | 55.143 | 1 | yes |
| `races_d4_warm3` | release | 1 | 1 | 65.325 | 1 | yes |

## The moving-hazard check of the instrument (KI-062), split by build (KI-063)

| Build, simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| debug build, simulation on, 1 | 4 | 0.000000–0.000006 | yes |
| release build, simulation off (kinematic stand-in) | 8 | 0.000003–0.000014 | yes |
| release build, simulation on, 0 | 107 | 0.000000–0.000015 | yes |
| release build, simulation on, 1 | 9 | 0.000003–0.000012 | yes |

## The simulation inside rendered frames (R11 b), warm runs, exported release build

| Run | Ticks timed | Frames | Mean per tick, us | 99th percentile per tick, us | Longest tick, us | Mean per drawn frame, us |
|---|---|---|---|---|---|---|
| `layers_7_simulation_warm1` | 1200 | 14547 | 200.76 | 401 | 936 | 16.561 |
| `layers_7_simulation_warm2` | 1200 | 14447 | 202.45 | 376 | 891 | 16.816 |
| `layers_7_simulation_warm3` | 1200 | 14561 | 200.97 | 392 | 640 | 16.562 |
| `baseline_warm1` | 1200 | 10295 | 203.99 | 422 | 818 | 23.777 |
| `baseline_warm2` | 1200 | 10369 | 198.56 | 415 | 892 | 22.979 |
| `baseline_warm3` | 1200 | 10374 | 201.13 | 414 | 895 | 23.266 |
| p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians) | – | – | – | -0.009 ms | – | – |

## Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)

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

## Entry 3 against entry 2, both exported release builds, warm runs (medians)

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

## Entry 3 against entry 2, every compared quantity, warm runs, exported release builds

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
