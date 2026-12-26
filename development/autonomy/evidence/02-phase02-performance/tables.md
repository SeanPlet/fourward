# Tables of task 02-phase02-performance

Written by `check_runs.gd` from the 100 result files of `bench/` (exported release build
`builds/perf_phase02/perf_phase02.exe`), the 12 of `bench_r15/` (the runs of rule R15 on the same
build) and the 4 of `bench_debug/` (exported debug build
`builds/perf_phase02_debug/perf_phase02_debug.exe`, the labelled memory source), the warm result
files of entry 2 in `../01-performance-baseline/bench/` and the two `step_cost.log` files. Do not
edit by hand. Each warm cell is `median (min–max)` of the warm runs of one configuration (nearest
rank, so a measured value); cold runs stand in tables of their own; the only numbers of the editor
binary are those of the table labelled "headless editor binary". MiB = bytes / 1048576. The
unreserved share in force is 4.165 ms (rules R3 and R6).

## Hardware and configuration (the same record in all 116 result files)

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, exported release build (112 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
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
| Frame time: mean, ms | `frame_time_ms.mean` | 1.8973 (1.8876–1.9050) |
| Frame time: median, ms | `frame_time_ms.median` | 1.803 (1.797–1.810) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 2.599 (2.568–2.628) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 3.000 (2.977–3.059) |
| Frame time: maximum, ms | `frame_time_ms.max` | 4.694 (4.676–5.017) |
| Mean FPS | `frame_time_ms.mean_fps` | 527.07 (524.93–529.77) |
| 1 % low FPS: 1000 / mean of the slowest 1 % of the frame times | `frame_time_ms.one_percent_low_fps` | 300.75 (296.74–306.27) |
| Frames in the slowest 1 % | `frame_time_ms.one_percent_low_samples` | 106 (105–106) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| CPU, main thread: process time monitor, highest snapshot, ms | `process_time_monitor_ms.max` | 4.653 (4.602–4.955) |
| CPU, rendering: render CPU time of the root viewport, mean of a run, ms | `render_cpu_ms.mean` | 0.4929 (0.4899–0.4942) |
| CPU, rendering: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.648 (0.644–0.654) |
| GPU: render GPU time of the root viewport, mean of a run, ms | `render_gpu_ms.mean` | 0.8873 (0.8836–0.8893) |
| GPU: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.902 (0.900–0.905) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.080 (0.061–0.097) |
| Simulation ticks per second | `simulation.ticks_per_second` | 60 (60–60) |
| Simulation step inside a rendered frame: mean per tick, us | `simulation.step_usec.mean_usec` | 202.41 (199.67–203.66) |
| Simulation step: 99th percentile per tick, us | `simulation.step_usec.p99_usec` | 379 (367–398) |
| Simulation step: mean per drawn frame, us | `simulation.step_usec.mean_per_frame_usec` | 23.065 (22.726–23.135) |
| Draw calls in a frame: mean of a run | `render_counts.draw_calls.mean` | 271 (271–271) |
| Draw calls in a frame: highest snapshot | `render_counts.draw_calls.max` | 296 (296–298) |
| Visible primitives (engine monitor): mean of a run | `render_counts.primitives.mean` | 60876 (60873–60877) |
| Visible primitives: highest snapshot | `render_counts.primitives.max` | 68754 (68754–68754) |
| Objects in a frame: mean of a run | `render_counts.objects.mean` | 396 (396–396) |
| Nodes in the scene tree: highest snapshot | `nodes.count.max` | 566 (566–566) |
| Engine objects: highest snapshot | `nodes.objects.max` | 3225 (3223–3227) |
| Collision shapes | `colliders.collision_shapes` | 12 (12–12) |
| Physics bodies | `colliders.physics_bodies` | 4 (4–4) |
| Active colliders: active physics objects, highest snapshot | `colliders.active_objects_max` | 0 (0–0) |
| Collision pairs: highest snapshot | `colliders.collision_pairs_max` | 0 (0–0) |
| RAM: static memory of the engine allocator, highest snapshot, MiB | `memory.static_bytes.max` | 0.0 (0.0–0.0); a release build reports 0 (KI-027): the memory source is the debug build |
| VRAM: video memory as the engine reports it, highest snapshot, MiB | `memory.video_bytes.max` | 386.4 (384.9–386.4) |
| Texture memory, MiB | `memory.texture_bytes.max` | 296.6 (296.6–296.6) |
| Buffer memory, MiB | `memory.buffer_bytes.max` | 29.1 (29.1–29.1) |
| Audio voices playing at once: highest | `audio.voices_max` | 4 (3–4) |
| Pipeline compilations inside the measured interval | `pipeline_compilations.during_measurement.total` | 2 (2–2) |
| Frames measured | `frame_time_ms.samples` | 10543 (10499–10596) |
| Network rates | `network.status` | recorded as "not applicable before Phase 05: no networking exists yet" |

## FLOW events per racer and the end of the simulation, `baseline` and the race runs

| Run | Build | Measured s | FLOW grants (racers 0 / 1 / 2 / 3) | Perfect actions | Powerstep qualified | Mini-turbos | Boosts | Overdrives | Hits | Falls | Hash tick | End state hash |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `baseline_cold1` | release | 20.000 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 2 / 2 / 2 / 2 | 3 / 0 / 3 / 0 | 0 / 1 / 0 / 1 | 0 | 0 | 1500 | `028697a037b13db5` |
| `baseline_warm1` | release | 20.003 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 2 / 2 / 2 / 2 | 3 / 0 / 3 / 0 | 0 / 1 / 0 / 1 | 0 | 0 | 1500 | `028697a037b13db5` |
| `baseline_warm2` | release | 20.001 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 2 / 2 / 2 / 2 | 3 / 0 / 3 / 0 | 0 / 1 / 0 / 1 | 0 | 0 | 1500 | `028697a037b13db5` |
| `baseline_warm3` | release | 20.001 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 2 / 2 / 2 / 2 | 3 / 0 / 3 / 0 | 0 / 1 / 0 / 1 | 0 | 0 | 1500 | `028697a037b13db5` |
| `races_cold1` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_warm1` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_warm2` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_warm3` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_debug_cold1` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_debug_warm1` | debug | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_debug_warm2` | debug | 330.002 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |
| `races_debug_warm3` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 41 / 41 / 41 / 41 | 36 / 0 / 36 / 0 | 0 / 10 / 0 / 10 | 0 | 0 | 19800 | `0062ac2eb9f01257` |

## End state hash by configuration (every run with the simulation on, cold and warm)

| Configuration | Preset | Runs | Hash tick | Distinct end hashes | End state hash |
|---|---|---|---|---|---|
| `baseline` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `layers_7_simulation` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `layers_8_hud` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `quality_medium` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `quality_low` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `res_720p` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_0p5_scale2` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_1_scale2` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_2_scale2` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_4_scale2` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_8_scale2` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_0p5_scale1` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_2_scale1` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_4_scale1` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `density_8_scale1` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `races` | `stress_flow` | 4 | 19800 | 1 | `0062ac2eb9f01257` |
| `races_debug` | `stress_flow` | 4 | 19800 | 1 | `0062ac2eb9f01257` |
| `d4_p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `d4_layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |
| `d4_layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `028697a037b13db5` |

## The FLOW effects at their caps (all 68 runs with the FLOW effects on, both builds)

| Effect | Cap per racer | Instances at build | Instances at the end of the run | Drawn at once, all racers: highest of any run | Constant in every run |
|---|---|---|---|---|---|
| `SparksTier1` | 24 | 96 | 96 | 72 | yes |
| `SparksTier2` | 24 | 96 | 96 | 0 | yes |
| `SparksTier3` | 24 | 96 | 96 | 0 | yes |
| `PipsTier1` | 3 | 12 | 12 | 4 | yes |
| `PipsTier2` | 3 | 12 | 12 | 0 | yes |
| `PipsTier3` | 3 | 12 | 12 | 0 | yes |
| `PipsUnlit` | 3 | 12 | 12 | 12 | yes |
| `Trail` | 20 | 80 | 80 | 80 | yes |
| `Accent` | 20 | 80 | 80 | 26 | yes |
| All effects (`flow_effects.instances`, nodes `flow_effects.nodes`) | – | 496 | 496 | nodes 40 | yes |

## The cues (every configuration with the cues on, cold and warm runs, both builds)

| Configuration | Runs | Driver | Voice cap | Voices at once: highest | Cues played | Cues dropped: highest |
|---|---|---|---|---|---|---|
| `baseline` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `quality_medium` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `quality_low` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `res_720p` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_0p5_scale2` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_1_scale2` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_2_scale2` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_4_scale2` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_8_scale2` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_0p5_scale1` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_2_scale1` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_4_scale1` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `density_8_scale1` | 4 | WASAPI | 8 | 4 | 17 | 0 |
| `races` | 4 | WASAPI | 8 | 5 | 248 | 0 |
| `races_debug` | 4 | WASAPI | 8 | 5 | 248 | 0 |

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
| `layers_10_flow_fx` | `flow_effects` | 40 | 36 | 496 | 36 | 36 |
| `layers_10_flow_fx` | `audio` | 0 | 0 | 0 | 0 | 0 |
| `layers_10_flow_fx` | `total` | 68 | 36 | 496 | 36 | 36 |
| `baseline` | `hud_feedback` | 28 | 0 | 0 | 0 | 0 |
| `baseline` | `hud_layer` | 96 | 0 | 0 | 0 | 0 |
| `baseline` | `flow_effects` | 40 | 36 | 496 | 36 | 36 |
| `baseline` | `audio` | 9 | 0 | 0 | 0 | 0 |
| `baseline` | `total` | 77 | 36 | 496 | 36 | 36 |

## The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build

| Rule | What it judges | Measured | Outcome |
|---|---|---|---|
| R5 | The highest profile whose median warm p99 is at most the unreserved share | `high` 3.000 ms, `medium` 2.796 ms, `low` 2.669 ms | recommended profile `high`; the sweep runs on it |
| R6 | The cost of the reserved items with FLOW: median warm p99 of `baseline` minus `layers_5_train` | 1.310 ms (bound from the spreads 1.471 ms) | at most 4.165 ms: the reserved share of A-053 stands; the unreserved share in force stays 4.165 ms; 2.855 ms of the share stay an unverified reserve |
| R7, render scale 1.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 8: 3.133 ms | every point inside, up to density 8, the last density run at render scale 2.0 |
| R7, render scale 2.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 4: 4.131 ms inside; density 8: 4.249 ms | the sweep at render scale 2.0 ends at density 8, the first point that exceeds |
| R7, budget density | The highest density at which it and every lower point stay inside at both render scales | render scale 1.0 up to 8, render scale 2.0 up to 4 | **budget density 4** |
| R9 (1) | `baseline` stays inside the unreserved share | 3.000 ms | inside |
| R9 (2) | `p01_composition` stays inside the unreserved share | 2.584 ms | inside |
| R9 (3) | Every sweep point at density 4 or below stays inside at both render scales | highest median 4.131 ms | inside |
| R9 (4) | `baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians | mean 1.8973 ms, 1 % low 300.75 FPS | inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target |
| R9 (5) | Tool breaches of `budget_phase01_stress_corridor.json` by the warm runs of `p01_composition`, `baseline` and `density_4_scale1`, less the Phase 02 additions of the same row | 60 breaches reported by the tool; 5 not accounted for | **breach of a Phase 01 quantity** |
| R15 (section 13) | The Phase 01 composition at density 4 against `budget_phase01_stress_corridor.json`, as `p01_composition` in R9 (5) (item 2), and the breaches of `density_4_scale1` less the additions measured at density 4 (item 3) | `d4_p01_composition`: 18 breaches reported by the tool, 0 not accounted for; `density_4_scale1`: 30 breaches, 0 not accounted for | no Phase 01 quantity grew at density 4: the 5 rows of R9 (5) not accounted for are the per-frame cost of the Phase 02 items at density 4, accounted for by the additions measured there |
| R10, release | Node growth from the first to the last complete race, largest of the four runs | 0 nodes | inside 10 nodes |
| R10, debug build (KI-061) | Static memory growth from the first to the last complete race (last snapshot), read directly, against 4 MiB | 15,440 to 15,440 bytes in the four runs (entry 2: 4,445,596 bytes) | inside 4 MiB |

## Layer by layer, warm runs, exported release build

| Configuration | Layers | Simulation | HUD | FLOW effects | Cues | Nodes built | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `layers_1_track` | `track` | off | off | off | off | 134 | 3 | 0.8508 (0.8500–0.8510) | 1.288 (1.277–1.297) | 682.70 (680.69–700.43) | 0.1974 (0.1966–0.1985) | 0.6146 (0.6125–0.6158) | 62 (62–62) | 28567 (28567–28567) | 94 (94–94) |
| `layers_2_facades` | `track,facades` | off | off | off | off | 207 | 3 | 1.0325 (1.0277–1.0366) | 1.529 (1.504–1.618) | 603.56 (553.58–627.67) | 0.2382 (0.2382–0.2447) | 0.8086 (0.8065–0.8088) | 102 (102–103) | 44079 (44079–44079) | 135 (135–135) |
| `layers_3_crowd` | `track,facades,crowd` | off | off | off | off | 272 | 3 | 1.0464 (1.0439–1.0477) | 1.537 (1.533–1.607) | 582.35 (540.34–589.25) | 0.2564 (0.2557–0.2594) | 0.8181 (0.8168–0.8187) | 116 (116–116) | 45700 (45700–45700) | 148 (148–148) |
| `layers_4_skyline` | `track,facades,crowd,skyline` | off | off | off | off | 335 | 3 | 1.0786 (1.0675–1.0794) | 1.579 (1.540–1.583) | 567.18 (558.65–608.56) | 0.2742 (0.2727–0.2749) | 0.8434 (0.8383–0.8478) | 131 (131–131) | 46760 (46760–46760) | 164 (164–164) |
| `layers_5_train` | `track,facades,crowd,skyline,train` | off | off | off | off | 355 | 3 | 1.1358 (1.1147–1.1413) | 1.690 (1.588–1.707) | 491.01 (483.88–553.77) | 0.2992 (0.2990–0.3028) | 0.8498 (0.8389–0.8512) | 147 (147–147) | 47024 (47024–47024) | 186 (186–186) |
| `layers_6_racers` | `track,facades,crowd,skyline,train,racers` | off | off | off | off | 391 | 3 | 1.3612 (1.3573–1.3647) | 1.903 (1.899–1.997) | 449.38 (426.33–478.79) | 0.3807 (0.3804–0.3823) | 0.8831 (0.8770–0.8890) | 211 (211–211) | 58288 (58288–58288) | 250 (250–250) |
| `layers_7_simulation` | `track,facades,crowd,skyline,train,racers` | on | off | off | off | 391 | 3 | 1.3739 (1.3616–1.3762) | 1.951 (1.918–2.007) | 457.59 (448.75–466.22) | 0.3814 (0.3806–0.3828) | 0.8906 (0.8869–0.8924) | 211 (211–211) | 58260 (58259–58260) | 250 (250–250) |
| `layers_8_hud` | `track,facades,crowd,skyline,train,racers` | on | on | off | off | 487 | 3 | 1.5382 (1.5362–1.5398) | 2.531 (2.490–2.550) | 350.49 (342.53–359.90) | 0.4445 (0.4441–0.4446) | 0.8885 (0.8846–0.8885) | 257 (257–257) | 59843 (59841–59843) | 347 (347–348) |
| `layers_9_fx` | `all` | on | on | off | off | 501 | 3 | 1.6530 (1.6507–1.6725) | 2.715 (2.651–2.761) | 327.43 (318.46–336.55) | 0.4672 (0.4647–0.4736) | 0.8979 (0.8976–0.8981) | 267 (267–267) | 60595 (60594–60595) | 357 (357–357) |
| `layers_10_flow_fx` | `all` | on | on | on | off | 541 | 3 | 1.9021 (1.8847–1.9033) | 3.022 (3.013–3.089) | 299.84 (286.25–301.77) | 0.4936 (0.4892–0.4941) | 0.8978 (0.8972–0.8985) | 271 (271–271) | 60875 (60875–60880) | 396 (396–396) |
| `baseline` | `all` | on | on | on | on | 550 | 3 | 1.8973 (1.8876–1.9050) | 3.000 (2.977–3.059) | 300.75 (296.74–306.27) | 0.4929 (0.4899–0.4942) | 0.8873 (0.8836–0.8893) | 271 (271–271) | 60876 (60873–60877) | 396 (396–396) |

## What each step adds (differences of the medians above), exported release build

| Step | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory bytes |
|---|---|---|---|---|---|---|---|---|---|
| + `facades` | +0.1817 | +0.241 | +0.0408 | +0.1940 | +40 | +15512 | +41 | +73 | +4571136 |
| + `crowd` | +0.0139 | +0.008 | +0.0182 | +0.0095 | +14 | +1621 | +13 | +65 | +2842624 |
| + `skyline` | +0.0322 | +0.042 | +0.0178 | +0.0253 | +15 | +1060 | +16 | +63 | +2097152 |
| + `train` | +0.0572 | +0.111 | +0.0250 | +0.0064 | +16 | +264 | +22 | +20 | +983040 |
| + `racers` (on the kinematic stand-in) | +0.2254 | +0.213 | +0.0815 | +0.0333 | +64 | +11264 | +64 | +40 | +4718592 |
| + the simulation (the FLOW race of four) | +0.0127 | +0.048 | +0.0007 | +0.0075 | +0 | -28 | +0 | +0 | +0 |
| + the HUD (its FLOW panel fed) | +0.1643 | +0.580 | +0.0631 | -0.0021 | +46 | +1583 | +97 | +96 | +31985664 |
| + `fx` (the capped effects of Phase 01) | +0.1148 | +0.184 | +0.0227 | +0.0094 | +10 | +752 | +10 | +14 | +2949120 |
| + the FLOW effects | +0.2491 | +0.307 | +0.0264 | -0.0001 | +4 | +280 | +39 | +40 | +10878976 |
| + the cues (= `baseline`) | -0.0048 | -0.022 | -0.0007 | -0.0105 | +0 | +1 | +0 | +9 | +0 |

## The cost of the reserved items (R6), exported release build

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.213 | +0.2254 | +0.0815 | +0.0333 |
| The simulation with FLOW (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | +0.048 | +0.0127 | +0.0007 | +0.0075 |
| The HUD of this commit | `layers_8_hud` − `layers_7_simulation` | +0.580 | +0.1643 | +0.0631 | -0.0021 |
| The capped effects of Phase 01 | `layers_9_fx` − `layers_8_hud` | +0.184 | +0.1148 | +0.0227 | +0.0094 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | +0.307 | +0.2491 | +0.0264 | -0.0001 |
| The cues | `baseline` − `layers_10_flow_fx` | -0.022 | -0.0048 | -0.0007 | -0.0105 |
| **All reserved items (R6)** | `baseline` − `layers_5_train` | +1.310 | +0.7615 | +0.1937 | +0.0375 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.471 | – | – | – |

## Quality profiles, warm runs, exported release build

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 1.8973 (1.8876–1.9050) | 1.803 (1.797–1.810) | 2.599 (2.568–2.628) | 3.000 (2.977–3.059) | inside (1.165 ms to spare) | 4.694 (4.676–5.017) | 300.75 (296.74–306.27) | 0 (0–0) | 0.4929 (0.4899–0.4942) | 0.8873 (0.8836–0.8893) | 271 (271–271) | 60876 (60873–60877) | 386.4 (384.9–386.4) |
| `medium` | `quality_medium` | 3 | 1.6934 (1.6803–1.6935) | 1.593 (1.591–1.599) | 2.369 (2.338–2.376) | 2.796 (2.747–2.914) | inside (1.369 ms to spare) | 4.869 (4.730–5.421) | 312.69 (298.42–329.25) | 0 (0–0) | 0.4097 (0.4057–0.4108) | 0.6006 (0.5990–0.6013) | 231 (231–231) | 44997 (44996–45001) | 254.6 (253.1–254.6) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.5671 (1.5630–1.5691) | 1.473 (1.473–1.476) | 2.214 (2.202–2.225) | 2.669 (2.662–2.690) | inside (1.496 ms to spare) | 4.465 (4.393–4.661) | 331.90 (326.44–333.89) | 0 (0–0) | 0.3602 (0.3588–0.3609) | 0.4109 (0.4093–0.4130) | 205 (205–205) | 36209 (36207–36209) | 154.6 (154.6–154.6) |

## 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 1.9075 (1.9064–1.9974) | 3.097 (3.059–3.568) | 282.71 (244.17–288.69) | 0.4944 (0.4942–0.5180) | 0.5456 (0.5452–0.5620) | 247.5 (247.5–247.5) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 1.8973 (1.8876–1.9050) | 3.000 (2.977–3.059) | 300.75 (296.74–306.27) | 0.4929 (0.4899–0.4942) | 0.8873 (0.8836–0.8893) | 386.4 (384.9–386.4) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 3 | 3.1996 (3.1865–3.2045) | 3.927 (3.906–3.945) | 241.96 (240.31–244.14) | 0.4960 (0.4905–0.4986) | 2.7444 (2.7325–2.7472) | 1136.8 (1136.8–1138.3) |

## Density sweep (R7): median warm p99, exported release build

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.062 (3.053–3.159) | 3.915 (3.910–3.953) | **yes** |
| 1 | 3.000 (2.977–3.059) | 3.927 (3.906–3.945) | **yes** |
| 2 | 3.048 (3.025–3.076) | 4.000 (3.999–4.076) | **yes** |
| 4 | 3.011 (3.003–3.093) | 4.131 (4.111–4.144) | **yes** |
| 8 | 3.133 (3.118–3.134) | 4.249 (4.212–4.262) | no |

## Density sweep at render scale 1.0, warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3.062 (3.053–3.159) | inside (1.103 ms to spare) | 1.9072 (1.9012–1.9321) | 0.4944 (0.4926–0.5011) | 0.8757 (0.8754–0.8758) | 271 (271–271) | 51578 (51572–51579) | 396 (396–396) | 566 (566–566) | 384.9 (384.9–384.9) |
| 1 | `baseline` | 3.000 (2.977–3.059) | inside (1.165 ms to spare) | 1.8973 (1.8876–1.9050) | 0.4929 (0.4899–0.4942) | 0.8873 (0.8836–0.8893) | 271 (271–271) | 60876 (60873–60877) | 396 (396–396) | 566 (566–566) | 386.4 (384.9–386.4) |
| 2 | `density_2_scale1` | 3.048 (3.025–3.076) | inside (1.117 ms to spare) | 1.9095 (1.8944–1.9126) | 0.4929 (0.4923–0.5004) | 0.9201 (0.9176–0.9203) | 274 (274–274) | 79647 (79646–79647) | 399 (399–399) | 566 (566–566) | 384.9 (384.9–384.9) |
| 4 | `density_4_scale1` | 3.011 (3.003–3.093) | inside (1.154 ms to spare) | 1.8980 (1.8915–1.9147) | 0.4904 (0.4881–0.4982) | 0.9573 (0.9571–0.9586) | 274 (274–274) | 116897 (116896–116898) | 400 (399–400) | 566 (566–566) | 386.4 (386.4–386.4) |
| 8 | `density_8_scale1` | 3.133 (3.118–3.134) | inside (1.032 ms to spare) | 1.9171 (1.9075–1.9175) | 0.4931 (0.4903–0.4988) | 1.0369 (1.0367–1.0375) | 275 (275–275) | 192991 (192754–192994) | 400 (400–400) | 566 (566–566) | 386.4 (384.9–386.4) |

## Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 3.915 (3.910–3.953) | inside (0.250 ms to spare) | 3.1612 (3.1462–3.1650) | 0.4982 (0.4931–0.5018) | 2.7020 (2.6993–2.7052) | 271 (271–271) | 51579 (51577–51579) | 396 (396–396) | 566 (566–566) | 1136.8 (1136.8–1136.8) |
| 1 | `density_1_scale2` | 3.927 (3.906–3.945) | inside (0.238 ms to spare) | 3.1996 (3.1865–3.2045) | 0.4960 (0.4905–0.4986) | 2.7444 (2.7325–2.7472) | 271 (271–271) | 60878 (60874–60879) | 396 (396–396) | 566 (566–566) | 1136.8 (1136.8–1138.3) |
| 2 | `density_2_scale2` | 4.000 (3.999–4.076) | inside (0.165 ms to spare) | 3.2743 (3.2722–3.2804) | 0.4987 (0.4961–0.5001) | 2.8077 (2.8049–2.8085) | 274 (274–274) | 79643 (79592–79646) | 399 (399–399) | 566 (566–566) | 1138.3 (1136.8–1138.3) |
| 4 | `density_4_scale2` | 4.131 (4.111–4.144) | inside (0.034 ms to spare) | 3.3547 (3.3529–3.3548) | 0.4972 (0.4955–0.5000) | 2.8775 (2.8739–2.8813) | 274 (274–274) | 116896 (116896–116941) | 399 (399–400) | 566 (566–566) | 1138.3 (1136.8–1138.3) |
| 8 | `density_8_scale2` | 4.249 (4.212–4.262) | **exceeds by 0.084 ms** | 3.4944 (3.4846–3.4986) | 0.4981 (0.4962–0.5012) | 3.0057 (2.9972–3.0065) | 275 (275–275) | 192990 (192754–192995) | 400 (400–400) | 566 (566–566) | 1138.3 (1136.8–1138.3) |

## Cold runs, separately, exported release build (one per configuration, before its warm runs)

| Configuration | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p99 ms | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` | 1152 / 1151 | 55.1 / 54.5 | 24.1 / 30.4 | 75 / 75 | 2 | 1.9167 | 3.158 | 5.338 | 0 |
| `p01_composition` | 1141 / 1166 | 51.2 / 51.9 | 36.0 / 29.6 | 74 / 74 | 0 | 1.6562 | 2.662 | 5.112 | 0 |
| `layers_1_track` | 1129 / 1124 | 34.8 / 35.3 | 35.8 / 23.4 | 25 / 25 | 0 | 0.8469 | 1.291 | 1.917 | 0 |
| `layers_2_facades` | 1137 / 1134 | 40.3 / 38.4 | 22.0 / 27.7 | 39 / 39 | 0 | 1.0282 | 1.527 | 2.421 | 0 |
| `layers_3_crowd` | 1125 / 1129 | 41.0 / 39.7 | 33.5 / 32.2 | 55 / 55 | 0 | 1.0532 | 1.556 | 2.268 | 0 |
| `layers_4_skyline` | 1135 / 1123 | 42.5 / 42.7 | 53.3 / 35.1 | 55 / 55 | 0 | 1.0624 | 1.511 | 2.226 | 0 |
| `layers_5_train` | 1119 / 1127 | 42.4 / 42.0 | 31.8 / 26.8 | 55 / 55 | 0 | 1.1235 | 1.617 | 2.785 | 0 |
| `layers_6_racers` | 1137 / 1125 | 42.5 / 42.5 | 25.1 / 31.4 | 64 / 64 | 0 | 1.3742 | 2.137 | 3.360 | 0 |
| `layers_7_simulation` | 1134 / 1140 | 42.8 / 42.7 | 35.0 / 22.4 | 64 / 64 | 0 | 1.3660 | 1.977 | 3.185 | 0 |
| `layers_8_hud` | 1140 / 1125 | 50.1 / 48.2 | 34.3 / 30.8 | 68 / 68 | 0 | 1.5346 | 2.530 | 4.045 | 0 |
| `layers_9_fx` | 1130 / 1128 | 51.2 / 51.2 | 35.9 / 33.0 | 74 / 74 | 0 | 1.6668 | 2.693 | 4.847 | 0 |
| `layers_10_flow_fx` | 1124 / 1128 | 52.0 / 53.0 | 23.7 / 34.7 | 75 / 75 | 2 | 1.8958 | 3.105 | 4.831 | 0 |
| `quality_medium` | 1151 / 1123 | 48.1 / 45.4 | 33.3 / 31.4 | 62 / 62 | 2 | 1.6785 | 2.730 | 4.809 | 0 |
| `quality_low` | 1142 / 1132 | 112.6 / 37.2 | 31.5 / 43.3 | 47 / 47 | 1 | 1.5702 | 2.637 | 4.583 | 0 |
| `res_720p` | 1143 / 1134 | 46.9 / 46.5 | 31.6 / 26.3 | 75 / 75 | 2 | 1.9534 | 3.373 | 5.126 | 0 |
| `density_0p5_scale2` | 1143 / 1121 | 84.0 / 83.3 | 81.2 / 29.8 | 75 / 75 | 2 | 3.1321 | 3.880 | 5.001 | 0 |
| `density_1_scale2` | 1139 / 1144 | 86.4 / 84.4 | 33.8 / 49.6 | 75 / 75 | 2 | 3.1736 | 3.877 | 5.798 | 0 |
| `density_2_scale2` | 1129 / 1145 | 85.1 / 82.8 | 43.5 / 34.5 | 75 / 75 | 2 | 3.2642 | 3.989 | 5.175 | 0 |
| `density_4_scale2` | 1142 / 1115 | 85.6 / 84.8 | 24.3 / 35.3 | 75 / 75 | 2 | 3.3509 | 4.122 | 5.196 | 0 |
| `density_8_scale2` | 1128 / 1126 | 85.2 / 86.3 | 31.7 / 32.0 | 75 / 75 | 2 | 3.4789 | 4.246 | 5.783 | 0 |
| `density_0p5_scale1` | 1145 / 1158 | 54.6 / 53.4 | 34.2 / 27.2 | 75 / 75 | 2 | 1.8994 | 3.033 | 4.909 | 0 |
| `density_2_scale1` | 1167 / 1146 | 53.9 / 53.1 | 33.4 / 32.5 | 75 / 75 | 2 | 1.8990 | 3.018 | 4.911 | 0 |
| `density_4_scale1` | 1120 / 1125 | 53.0 / 53.2 | 26.9 / 26.6 | 75 / 75 | 2 | 1.9086 | 3.053 | 5.102 | 0 |
| `density_8_scale1` | 1136 / 1129 | 54.7 / 56.3 | 40.3 / 28.9 | 75 / 75 | 2 | 1.9135 | 2.973 | 4.993 | 0 |
| `d4_p01_composition` | 1147 / 1130 | 52.2 / 51.3 | 34.2 / 34.4 | 74 / 74 | 0 | 1.6665 | 2.727 | 4.484 | 0 |
| `d4_layers_9_fx` | 1127 / 1144 | 52.9 / 51.1 | 30.5 / 24.7 | 74 / 74 | 0 | 1.6410 | 2.578 | 3.530 | 0 |
| `d4_layers_10_flow_fx` | 1166 / 1144 | 55.8 / 52.9 | 39.0 / 29.4 | 75 / 75 | 2 | 1.9108 | 3.172 | 5.319 | 0 |

## R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row

| Run | Limit | Limit value | Value | Phase 02 additions of the row | Value − additions | Accounted for |
|---|---|---|---|---|---|---|
| `p01_composition_warm1` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 1,572,864 | 392,724,480 | yes |
| `p01_composition_warm1` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `p01_composition_warm2` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 1,572,864 | 392,724,480 | yes |
| `p01_composition_warm2` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `p01_composition_warm3` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 1,572,864 | 392,724,480 | yes |
| `p01_composition_warm3` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `baseline_warm1` | `render_counts.draw_calls.mean` | 267 | 271 | +7 | 264 | yes |
| `baseline_warm1` | `render_counts.draw_calls.max` | 285 | 298 | +19 | 279 | yes |
| `baseline_warm1` | `render_counts.objects.mean` | 346 | 396 | +53 | 343 | yes |
| `baseline_warm1` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `baseline_warm1` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm1` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 12,451,840 | 392,724,480 | yes |
| `baseline_warm1` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `baseline_warm2` | `render_counts.draw_calls.mean` | 267 | 271 | +7 | 264 | yes |
| `baseline_warm2` | `render_counts.draw_calls.max` | 285 | 296 | +19 | 277 | yes |
| `baseline_warm2` | `render_counts.objects.mean` | 346 | 396 | +53 | 343 | yes |
| `baseline_warm2` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `baseline_warm2` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm2` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 12,451,840 | 392,724,480 | yes |
| `baseline_warm2` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `baseline_warm3` | `render_counts.draw_calls.mean` | 267 | 271 | +7 | 264 | yes |
| `baseline_warm3` | `render_counts.draw_calls.max` | 285 | 296 | +19 | 277 | yes |
| `baseline_warm3` | `render_counts.objects.mean` | 346 | 396 | +53 | 343 | yes |
| `baseline_warm3` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `baseline_warm3` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `baseline_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `baseline_warm3` | `memory.video_bytes.max` | 394,166,272 | 403,603,456 | 12,451,840 | 391,151,616 | yes |
| `baseline_warm3` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm1` | `render_counts.draw_calls.mean` | 267 | 274 | +7 | 267 | yes |
| `density_4_scale1_warm1` | `render_counts.draw_calls.max` | 285 | 301 | +19 | 282 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.mean` | 116,552 | 116,898 | +330 | 116,568 | **no** |
| `density_4_scale1_warm1` | `render_counts.primitives.max` | 135,392 | 135,646 | +254 | 135,392 | yes |
| `density_4_scale1_warm1` | `render_counts.objects.mean` | 346 | 400 | +53 | 347 | **no** |
| `density_4_scale1_warm1` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `density_4_scale1_warm1` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm1` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 12,451,840 | 392,724,480 | yes |
| `density_4_scale1_warm1` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.mean` | 267 | 274 | +7 | 267 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.max` | 285 | 299 | +19 | 280 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.mean` | 116,552 | 116,896 | +330 | 116,566 | **no** |
| `density_4_scale1_warm2` | `render_counts.primitives.max` | 135,392 | 135,646 | +254 | 135,392 | yes |
| `density_4_scale1_warm2` | `render_counts.objects.mean` | 346 | 399 | +53 | 346 | yes |
| `density_4_scale1_warm2` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `density_4_scale1_warm2` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm2` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 12,451,840 | 392,724,480 | yes |
| `density_4_scale1_warm2` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.mean` | 267 | 274 | +7 | 267 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.max` | 285 | 301 | +19 | 282 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.mean` | 116,552 | 116,897 | +330 | 116,567 | **no** |
| `density_4_scale1_warm3` | `render_counts.primitives.max` | 135,392 | 135,646 | +254 | 135,392 | yes |
| `density_4_scale1_warm3` | `render_counts.objects.mean` | 346 | 400 | +53 | 347 | **no** |
| `density_4_scale1_warm3` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `density_4_scale1_warm3` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm3` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 12,451,840 | 392,724,480 | yes |
| `density_4_scale1_warm3` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |

## R15 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5

| Run | Limit | Limit value | Value | Phase 02 additions of the row | Value − additions | Accounted for |
|---|---|---|---|---|---|---|
| `d4_p01_composition_warm1` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm1` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm1` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm1` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm1` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 1,572,864 | 392,724,480 | yes |
| `d4_p01_composition_warm1` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `d4_p01_composition_warm2` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm2` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm2` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm2` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm2` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 1,572,864 | 392,724,480 | yes |
| `d4_p01_composition_warm2` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |
| `d4_p01_composition_warm3` | `render_counts.draw_calls.mean` | 267 | 268 | +3 | 265 | yes |
| `d4_p01_composition_warm3` | `render_counts.draw_calls.max` | 285 | 286 | +3 | 283 | yes |
| `d4_p01_composition_warm3` | `render_counts.primitives.max` | 135,392 | 135,414 | +60 | 135,354 | yes |
| `d4_p01_composition_warm3` | `render_counts.objects.mean` | 346 | 347 | +14 | 333 | yes |
| `d4_p01_composition_warm3` | `memory.video_bytes.max` | 394,166,272 | 394,297,344 | 1,572,864 | 392,724,480 | yes |
| `d4_p01_composition_warm3` | `nodes.count.max` | 482 | 517 | +35 | 482 | yes |

## R15 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4

| Run | Limit | Limit value | Value | FLOW race with its FLOW panel fed (`d4_layers_9_fx` − `d4_p01_composition`) | FLOW effects (`d4_layers_10_flow_fx` − `d4_layers_9_fx`) | Cues (`density_4_scale1` − `d4_layers_10_flow_fx`) | HUD growth (R9 item 5) | Additions at density 4 | Value − additions | Accounted for |
|---|---|---|---|---|---|---|---|---|---|---|
| `density_4_scale1_warm1` | `render_counts.draw_calls.mean` | 267 | 274 | +2 | +4 | +0 | +3 | +9 | 265 | yes |
| `density_4_scale1_warm1` | `render_counts.draw_calls.max` | 285 | 301 | +1 | +12 | +2 | +3 | +18 | 283 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.mean` | 116,552 | 116,898 | +117 | +292 | -4 | +49 | +454 | 116,444 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.max` | 135,392 | 135,646 | +38 | +194 | +0 | +60 | +292 | 135,354 | yes |
| `density_4_scale1_warm1` | `render_counts.objects.mean` | 346 | 400 | +13 | +39 | +1 | +14 | +67 | 333 | yes |
| `density_4_scale1_warm1` | `composition.distinct_materials` | 55 | 91 | +0 | +36 | +0 | +0 | +36 | 55 | yes |
| `density_4_scale1_warm1` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm1` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 0 | 9,306,112 | 1,572,864 | 1,572,864 | 12,451,840 | 392,724,480 | yes |
| `density_4_scale1_warm1` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.mean` | 267 | 274 | +2 | +4 | +0 | +3 | +9 | 265 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.max` | 285 | 299 | +1 | +12 | +2 | +3 | +18 | 281 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.mean` | 116,552 | 116,896 | +117 | +292 | -4 | +49 | +454 | 116,442 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.max` | 135,392 | 135,646 | +38 | +194 | +0 | +60 | +292 | 135,354 | yes |
| `density_4_scale1_warm2` | `render_counts.objects.mean` | 346 | 399 | +13 | +39 | +1 | +14 | +67 | 332 | yes |
| `density_4_scale1_warm2` | `composition.distinct_materials` | 55 | 91 | +0 | +36 | +0 | +0 | +36 | 55 | yes |
| `density_4_scale1_warm2` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm2` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 0 | 9,306,112 | 1,572,864 | 1,572,864 | 12,451,840 | 392,724,480 | yes |
| `density_4_scale1_warm2` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.mean` | 267 | 274 | +2 | +4 | +0 | +3 | +9 | 265 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.max` | 285 | 301 | +1 | +12 | +2 | +3 | +18 | 283 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.mean` | 116,552 | 116,897 | +117 | +292 | -4 | +49 | +454 | 116,443 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.max` | 135,392 | 135,646 | +38 | +194 | +0 | +60 | +292 | 135,354 | yes |
| `density_4_scale1_warm3` | `render_counts.objects.mean` | 346 | 400 | +13 | +39 | +1 | +14 | +67 | 333 | yes |
| `density_4_scale1_warm3` | `composition.distinct_materials` | 55 | 91 | +0 | +36 | +0 | +0 | +36 | 55 | yes |
| `density_4_scale1_warm3` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm3` | `memory.video_bytes.max` | 394,166,272 | 405,176,320 | 0 | 9,306,112 | 1,572,864 | 1,572,864 | 12,451,840 | 392,724,480 | yes |
| `density_4_scale1_warm3` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |

## What the FLOW items add at density 1 and at density 4 (R15), differences of the medians of warm runs, exported release build

| Item | Medians compared at density 1 | Medians compared at density 4 | Primitives: density 1 / density 4 | Objects in frame: density 1 / density 4 | Draw calls: density 1 / density 4 | Highest draw calls: density 1 / density 4 | Highest primitives: density 1 / density 4 | p99 ms: density 1 / density 4 | Frame mean ms: density 1 / density 4 |
|---|---|---|---|---|---|---|---|---|---|
| The FLOW race with its FLOW panel fed | `layers_9_fx` − `p01_composition` | `d4_layers_9_fx` − `d4_p01_composition` | -9 / +117 | +13 / +13 | +2 / +2 | +2 / +1 | +38 / +38 | +0.131 / -0.045 | +0.0030 / +0.0003 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | `d4_layers_10_flow_fx` − `d4_layers_9_fx` | +280 / +292 | +39 / +39 | +4 / +4 | +16 / +12 | +194 / +194 | +0.307 / +0.459 | +0.2491 / +0.2534 |
| The cues | `baseline` − `layers_10_flow_fx` | `density_4_scale1` − `d4_layers_10_flow_fx` | +1 / -4 | +0 / +1 | +0 / +0 | +0 / +2 | +0 / +0 | -0.022 / -0.077 | -0.0048 / -0.0087 |
| All Phase 02 items of the FLOW corridor | `baseline` − `p01_composition` | `density_4_scale1` − `d4_p01_composition` | +272 / +405 | +52 / +53 | +6 / +6 | +18 / +15 | +232 / +232 | +0.416 / +0.337 | +0.2473 / +0.2450 |
| The Phase 01 composition from entry 2 to entry 3 | `p01_composition` − entry 2 `baseline` | `d4_p01_composition` − entry 2 `density_4_scale1` | +22 / +22 | +1 / +1 | +1 / +1 | +1 / +1 | +22 / +22 | +0.022 / +0.099 | +0.0200 / +0.0156 |

## The configurations of R15 beside their density-1 counterparts and entry 2, warm runs, exported release builds

| Configuration | Density | Warm runs | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Highest draw calls | Primitives | Highest primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `p01_composition` | 1 | 3 | 1.6500 (1.6347–1.6550) | 2.584 (2.578–2.611) | 0.4637 (0.4626–0.4694) | 0.8907 (0.8902–0.8920) | 265 (265–265) | 278 (278–278) | 60604 (60604–60604) | 68522 (68522–68522) | 344 (344–344) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_9_fx` | 1 | 3 | 1.6530 (1.6507–1.6725) | 2.715 (2.651–2.761) | 0.4672 (0.4647–0.4736) | 0.8979 (0.8976–0.8981) | 267 (267–267) | 280 (280–280) | 60595 (60594–60595) | 68560 (68560–68560) | 357 (357–357) | 517 (517–517) | 376.0 (376.0–377.4) |
| `layers_10_flow_fx` | 1 | 3 | 1.9021 (1.8847–1.9033) | 3.022 (3.013–3.089) | 0.4936 (0.4892–0.4941) | 0.8978 (0.8972–0.8985) | 271 (271–271) | 296 (296–298) | 60875 (60875–60880) | 68754 (68754–68754) | 396 (396–396) | 557 (557–557) | 386.4 (384.9–386.4) |
| `baseline` | 1 | 3 | 1.8973 (1.8876–1.9050) | 3.000 (2.977–3.059) | 0.4929 (0.4899–0.4942) | 0.8873 (0.8836–0.8893) | 271 (271–271) | 296 (296–298) | 60876 (60873–60877) | 68754 (68754–68754) | 396 (396–396) | 566 (566–566) | 386.4 (384.9–386.4) |
| entry 2 `baseline` | 1 | 3 | 1.6300 (1.6100–1.6350) | 2.562 (2.497–2.599) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 277 (277–277) | 60582 (60582–60582) | 68500 (68500–68500) | 343 (343–343) | 482 (482–482) | 375.9 (375.9–375.9) |
| `d4_p01_composition` | 4 | 3 | 1.6530 (1.6448–1.6556) | 2.674 (2.597–2.679) | 0.4664 (0.4664–0.4665) | 0.9491 (0.9432–0.9521) | 268 (268–268) | 286 (286–286) | 116492 (116492–116492) | 135414 (135414–135414) | 347 (347–347) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_9_fx` | 4 | 3 | 1.6533 (1.6457–1.6617) | 2.629 (2.603–2.652) | 0.4681 (0.4640–0.4694) | 0.9574 (0.9554–0.9585) | 270 (270–270) | 287 (287–287) | 116609 (116608–116609) | 135452 (135452–135452) | 360 (360–361) | 517 (517–517) | 376.0 (376.0–377.4) |
| `d4_layers_10_flow_fx` | 4 | 3 | 1.9067 (1.8908–1.9160) | 3.088 (3.039–3.139) | 0.4941 (0.4907–0.4972) | 0.9552 (0.9548–0.9578) | 274 (274–274) | 299 (299–299) | 116901 (116900–116941) | 135646 (135646–135670) | 399 (399–399) | 557 (557–557) | 384.9 (384.8–384.9) |
| `density_4_scale1` | 4 | 3 | 1.8980 (1.8915–1.9147) | 3.011 (3.003–3.093) | 0.4904 (0.4881–0.4982) | 0.9573 (0.9571–0.9586) | 274 (274–274) | 301 (299–301) | 116897 (116896–116898) | 135646 (135646–135646) | 400 (399–400) | 566 (566–566) | 386.4 (386.4–386.4) |
| entry 2 `density_4_scale1` | 4 | 3 | 1.6374 (1.6254–1.7196) | 2.575 (2.561–3.123) | 0.4620 (0.4611–0.4838) | 0.9563 (0.9550–0.9570) | 267 (267–267) | 285 (285–285) | 116470 (116470–116470) | 135392 (135392–135392) | 346 (346–346) | 482 (482–482) | 375.9 (375.9–375.9) |

## The quantities that Phase 02 adds (R8): largest value of the warm runs at the budget density 4

| Quantity | Path in the result | First measured budget: largest of the warm runs of `density_4_scale1` and `density_4_scale2` | `baseline` (density 1) | The same at every density of the sweep |
|---|---|---|---|---|
| FLOW effects: nodes | `flow_effects.nodes` | 40 | 40 | yes |
| FLOW effects: MultiMesh instances of all effects | `flow_effects.instances` | 496 | 496 | yes |
| FLOW effect `SparksTier1`: instances at the end of the run | `flow_effects.effects.SparksTier1.instances_at_end` | 96 | 96 | yes |
| FLOW effect `SparksTier2`: instances at the end of the run | `flow_effects.effects.SparksTier2.instances_at_end` | 96 | 96 | yes |
| FLOW effect `SparksTier3`: instances at the end of the run | `flow_effects.effects.SparksTier3.instances_at_end` | 96 | 96 | yes |
| FLOW effect `PipsTier1`: instances at the end of the run | `flow_effects.effects.PipsTier1.instances_at_end` | 12 | 12 | yes |
| FLOW effect `PipsTier2`: instances at the end of the run | `flow_effects.effects.PipsTier2.instances_at_end` | 12 | 12 | yes |
| FLOW effect `PipsTier3`: instances at the end of the run | `flow_effects.effects.PipsTier3.instances_at_end` | 12 | 12 | yes |
| FLOW effect `PipsUnlit`: instances at the end of the run | `flow_effects.effects.PipsUnlit.instances_at_end` | 12 | 12 | yes |
| FLOW effect `Trail`: instances at the end of the run | `flow_effects.effects.Trail.instances_at_end` | 80 | 80 | yes |
| FLOW effect `Accent`: instances at the end of the run | `flow_effects.effects.Accent.instances_at_end` | 80 | 80 | yes |
| FLOW effects: MultiMeshes | `phase02_additions.flow_effects.multimeshes` | 36 | 36 | yes |
| FLOW effects: mesh surfaces | `phase02_additions.flow_effects.mesh_surfaces` | 36 | 36 | yes |
| FLOW effects: distinct materials | `phase02_additions.flow_effects.distinct_materials` | 36 | 36 | yes |
| HUD layer: nodes | `phase02_additions.hud_layer.nodes` | 96 | 96 | yes |
| HUD feedback (callouts, boost overlay, offscreen markers): nodes | `phase02_additions.hud_feedback.nodes` | 28 | 28 | yes |
| Cues: nodes (the AudioManager and its voices) | `phase02_additions.audio.nodes` | 9 | 9 | yes |
| Cues: voice cap | `audio.voice_cap` | 8 | 8 | yes |
| Cues: voices playing at once, highest | `audio.voices_max` | 4 | 3–4 | yes |
| All additions: nodes | `phase02_additions.total.nodes` | 77 | 77 | yes |
| All additions: MultiMesh instances | `phase02_additions.total.multimesh_instances` | 496 | 496 | yes |
| All additions: mesh surfaces | `phase02_additions.total.mesh_surfaces` | 36 | 36 | yes |
| All additions: distinct materials | `phase02_additions.total.distinct_materials` | 36 | 36 | yes |

## Runs against the budget files (the tool's own verdict), exported release build

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.video_bytes.max`, `nodes.count.max` |
| `d4_p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.max`, `render_counts.objects.mean`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `density_4_scale1` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.mean`, `render_counts.primitives.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `density_4_scale2` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.mean`, `render_counts.primitives.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |
| `baseline` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_4_scale1` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_4_scale2` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `races` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 | `audio.voices_max` |

## Race runs, whole run, warm runs, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 181629 | 6 | 5 | 1.8169 | 2.990 | 30.709 | 0 | 0 | 1155 | 55.311 | 1 |
| `races_warm2` | 181974 | 6 | 5 | 1.8134 | 2.992 | 31.354 | 0 | 0 | 1155 | 54.452 | 1 |
| `races_warm3` | 181556 | 6 | 5 | 1.8176 | 3.019 | 31.770 | 0 | 0 | 1127 | 55.298 | 1 |

## Per race: start, restarts, hitches and memory, warm runs, exported release build

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 | 0.000 | yes | 34914 | 2.953 | 30.709 | 0 | 0 | 30.709 | 384.4 | 566 | 3517 |
| `races_warm1` | 2 | 63.304 | yes | 34767 | 3.027 | 7.681 | 0 | 0 | 7.681 | 384.5 | 566 | 3515 |
| `races_warm1` | 3 | 126.605 | yes | 34962 | 2.959 | 7.243 | 0 | 0 | 7.243 | 384.5 | 566 | 3516 |
| `races_warm1` | 4 | 189.905 | yes | 34792 | 3.016 | 7.040 | 0 | 0 | 7.040 | 384.5 | 566 | 3516 |
| `races_warm1` | 5 | 253.205 | yes | 34740 | 3.016 | 9.252 | 0 | 0 | 6.706 | 384.5 | 566 | 3516 |
| `races_warm1` | 6 | 316.507 | no | 7454 | 2.903 | 6.912 | 0 | 0 | 6.912 | 384.5 | 566 | 3134 |
| `races_warm2` | 1 | 0.000 | yes | 34794 | 3.005 | 31.354 | 0 | 0 | 31.354 | 384.4 | 566 | 3517 |
| `races_warm2` | 2 | 63.304 | yes | 34827 | 3.026 | 6.605 | 0 | 0 | 6.605 | 384.5 | 566 | 3515 |
| `races_warm2` | 3 | 126.606 | yes | 35019 | 2.938 | 7.718 | 0 | 0 | 7.718 | 384.5 | 566 | 3516 |
| `races_warm2` | 4 | 189.906 | yes | 34948 | 2.984 | 6.278 | 0 | 0 | 6.278 | 384.5 | 566 | 3516 |
| `races_warm2` | 5 | 253.207 | yes | 35004 | 3.008 | 6.524 | 0 | 0 | 6.524 | 384.5 | 566 | 3516 |
| `races_warm2` | 6 | 316.508 | no | 7382 | 2.915 | 7.372 | 0 | 0 | 7.372 | 384.5 | 566 | 3134 |
| `races_warm3` | 1 | 0.000 | yes | 34799 | 3.045 | 31.770 | 0 | 0 | 31.770 | 384.4 | 566 | 3518 |
| `races_warm3` | 2 | 63.304 | yes | 34860 | 3.030 | 7.490 | 0 | 0 | 7.316 | 384.5 | 566 | 3515 |
| `races_warm3` | 3 | 126.605 | yes | 34996 | 2.962 | 6.712 | 0 | 0 | 6.712 | 384.5 | 566 | 3516 |
| `races_warm3` | 4 | 189.906 | yes | 34787 | 3.057 | 7.316 | 0 | 0 | 7.316 | 384.5 | 566 | 3516 |
| `races_warm3` | 5 | 253.207 | yes | 34669 | 3.041 | 7.285 | 0 | 0 | 7.285 | 384.5 | 566 | 3516 |
| `races_warm3` | 6 | 316.507 | no | 7445 | 2.841 | 7.197 | 0 | 0 | 7.197 | 384.5 | 566 | 3134 |

## Growth from the first to the last complete race, warm runs, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_warm2` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_warm3` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -2 / 0 | 131,072 / 131,072 | yes |

## Race runs, whole run, cold run, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 181881 | 6 | 5 | 1.8144 | 3.038 | 34.947 | 1 | 0 | 1152 | 56.084 | 1 |

## Per race: start, restarts, hitches and memory, cold run, exported release build

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | 34723 | 3.100 | 34.947 | 1 | 0 | 34.947 | 384.4 | 566 | 3518 |
| `races_cold1` | 2 | 63.303 | yes | 34969 | 3.033 | 6.499 | 0 | 0 | 6.499 | 384.5 | 566 | 3515 |
| `races_cold1` | 3 | 126.603 | yes | 35027 | 3.003 | 7.291 | 0 | 0 | 7.291 | 384.5 | 566 | 3516 |
| `races_cold1` | 4 | 189.905 | yes | 35045 | 2.992 | 7.843 | 0 | 0 | 7.843 | 384.5 | 566 | 3516 |
| `races_cold1` | 5 | 253.206 | yes | 34765 | 3.108 | 7.125 | 0 | 0 | 7.125 | 384.5 | 566 | 3516 |
| `races_cold1` | 6 | 316.506 | no | 7352 | 2.851 | 6.217 | 0 | 0 | 6.217 | 384.5 | 566 | 3134 |

## Growth from the first to the last complete race, cold run, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -2 / 0 | 131,072 / 131,072 | yes |

## Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 | yes | 31995 | 171,616,682 | 171,610,746 | 0 | 32.200 | 566 | 3518 |
| `races_debug_warm1` | 2 | yes | 32231 | 171,627,530 | 171,624,134 | 13,388 | 8.909 | 566 | 3515 |
| `races_debug_warm1` | 3 | yes | 32155 | 171,626,914 | 171,624,818 | 14,072 | 7.198 | 566 | 3516 |
| `races_debug_warm1` | 4 | yes | 32090 | 171,627,622 | 171,625,526 | 14,780 | 7.353 | 566 | 3516 |
| `races_debug_warm1` | 5 | yes | 32096 | 171,628,282 | 171,626,186 | 15,440 | 8.673 | 566 | 3516 |
| `races_debug_warm1` | 6 | no | 6840 | 171,373,438 | 171,368,462 | -242,284 | 8.271 | 566 | 3134 |
| `races_debug_warm2` | 1 | yes | 32102 | 171,614,762 | 171,610,746 | 0 | 35.238 | 566 | 3517 |
| `races_debug_warm2` | 2 | yes | 32229 | 171,627,530 | 171,624,134 | 13,388 | 7.173 | 566 | 3515 |
| `races_debug_warm2` | 3 | yes | 32058 | 171,626,914 | 171,624,818 | 14,072 | 8.207 | 566 | 3516 |
| `races_debug_warm2` | 4 | yes | 31960 | 171,627,622 | 171,625,526 | 14,780 | 8.400 | 566 | 3516 |
| `races_debug_warm2` | 5 | yes | 31576 | 171,628,282 | 171,626,186 | 15,440 | 6.931 | 566 | 3516 |
| `races_debug_warm2` | 6 | no | 6894 | 171,373,438 | 171,368,462 | -242,284 | 8.148 | 566 | 3134 |
| `races_debug_warm3` | 1 | yes | 31871 | 171,616,746 | 171,610,810 | 0 | 36.079 | 566 | 3518 |
| `races_debug_warm3` | 2 | yes | 32271 | 171,627,594 | 171,624,198 | 13,388 | 7.339 | 566 | 3515 |
| `races_debug_warm3` | 3 | yes | 32061 | 171,626,978 | 171,624,882 | 14,072 | 8.544 | 566 | 3516 |
| `races_debug_warm3` | 4 | yes | 32239 | 171,627,686 | 171,625,590 | 14,780 | 8.385 | 566 | 3516 |
| `races_debug_warm3` | 5 | yes | 32319 | 171,628,346 | 171,626,250 | 15,440 | 7.711 | 566 | 3516 |
| `races_debug_warm3` | 6 | no | 6892 | 171,373,502 | 171,368,526 | -242,284 | 8.289 | 566 | 3134 |

## Growth from the first to the last complete race, warm runs, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 11,600 / 15,440 | inside | 0 / 0 | -2 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm2` | 1 and 5 | 13,520 / 15,440 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm3` | 1 and 5 | 11,600 / 15,440 | inside | 0 / 0 | -2 / 0 | 131,072 / 131,072 | yes |

## Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 31997 | 171,614,826 | 171,610,810 | 0 | 24.508 | 566 | 3517 |
| `races_debug_cold1` | 2 | yes | 31990 | 171,627,594 | 171,624,198 | 13,388 | 8.552 | 566 | 3515 |
| `races_debug_cold1` | 3 | yes | 32101 | 171,626,978 | 171,624,882 | 14,072 | 9.016 | 566 | 3516 |
| `races_debug_cold1` | 4 | yes | 32163 | 171,627,686 | 171,625,590 | 14,780 | 8.229 | 566 | 3516 |
| `races_debug_cold1` | 5 | yes | 32076 | 171,628,346 | 171,626,250 | 15,440 | 8.463 | 566 | 3516 |
| `races_debug_cold1` | 6 | no | 6881 | 171,373,502 | 171,368,526 | -242,284 | 7.076 | 566 | 3134 |

## Growth from the first to the last complete race, cold run, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 13,520 / 15,440 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

## Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_cold1` | release | 1 | 0 | 34.947 | 1 | yes |
| `races_debug_warm2` | debug | 1 | 0 | 35.238 | 1 | yes |
| `races_debug_warm3` | debug | 1 | 0 | 36.079 | 1 | yes |

## The moving-hazard check of the instrument (KI-062), split by build (KI-063)

| Build, simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| debug build, simulation on, 1 | 4 | 0.000002–0.000007 | yes |
| release build, simulation off (kinematic stand-in) | 8 | 0.000002–0.000015 | yes |
| release build, simulation on, 0 | 83 | 0.000001–0.000015 | yes |
| release build, simulation on, 1 | 5 | 0.000002–0.000005 | yes |

## The simulation inside rendered frames (R11 b), warm runs, exported release build

| Run | Ticks timed | Frames | Mean per tick, us | 99th percentile per tick, us | Longest tick, us | Mean per drawn frame, us |
|---|---|---|---|---|---|---|
| `layers_7_simulation_warm1` | 1200 | 14559 | 204.52 | 423 | 911 | 16.857 |
| `layers_7_simulation_warm2` | 1200 | 14689 | 202.61 | 393 | 907 | 16.552 |
| `layers_7_simulation_warm3` | 1200 | 14534 | 202.86 | 392 | 900 | 16.749 |
| `baseline_warm1` | 1200 | 10543 | 199.67 | 398 | 882 | 22.726 |
| `baseline_warm2` | 1200 | 10499 | 202.41 | 367 | 900 | 23.135 |
| `baseline_warm3` | 1200 | 10596 | 203.66 | 379 | 1629 | 23.065 |
| p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians) | – | – | – | +0.048 ms | – | – |

## Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)

| Line | Workload | Racers | Rate | Steps per run: Phase 01 / entry 3 | Phase 01 log (`01-race-simulation`): median (min–max) | Entry 3: median (min–max) | Entry 3 median as a share of the tick interval |
|---|---|---|---|---|---|---|---|
| `STEP_COST` | `solo_scripted` | 1 | 60 | 3615 / 3615 | 20.97 us (18.44–21.57) | 20.80 us (19.72–21.16) | 0.12 % |
| `STEP_COST` | `four_scripted` | 4 | 60 | 3615 / 3615 | 71.09 us (67.84–73.24) | 81.59 us (79.42–82.71) | 0.49 % |
| `STEP_COST` | `four_no_input` | 4 | 60 | 3935 / 3935 | 65.51 us (61.05–73.11) | 68.70 us (65.92–71.52) | 0.41 % |
| `STEP_COST` | `solo_scripted` | 1 | 120 | 7230 / 7230 | 21.24 us (20.56–21.68) | 20.51 us (19.76–21.61) | 0.25 % |
| `STEP_COST` | `four_scripted` | 4 | 120 | 7230 / 7230 | 68.54 us (67.31–69.51) | 78.30 us (76.22–82.81) | 0.94 % |
| `STEP_COST` | `four_no_input` | 4 | 120 | 7867 / 7867 | 69.12 us (67.47–70.60) | 69.75 us (66.52–70.95) | 0.84 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 60 | snapshot bytes 282 / 448 | 698 us (p95 835, max 1039) | 713 us (p95 1175, max 1440), wrong replays 0 | 0.14 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 60 | snapshot bytes 969 / 1633 | 2320 us (p95 2845, max 4302) | 2815 us (p95 3700, max 4828), wrong replays 0 | 0.56 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 120 | snapshot bytes 282 / 448 | 700 us (p95 830, max 1073) | 724 us (p95 1095, max 2206), wrong replays 0 | 0.29 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 120 | snapshot bytes 969 / 1633 | 2343 us (p95 2755, max 4291) | 2727 us (p95 3652, max 6763), wrong replays 0 | 1.09 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 60 | – / 3618 | – (no such workload in Phase 01) | 42.81 us (38.44–43.47) | 0.26 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 60 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1249 us (p95 2919, max 3309), wrong replays 0 | 0.25 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 60 | – / 3618 | – (no such workload in Phase 01) | 161.05 us (149.08–164.15) | 0.97 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 60 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 4666 us (p95 11214, max 12589), wrong replays 0 | 0.93 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 120 | – / 7236 | – (no such workload in Phase 01) | 40.85 us (38.23–42.77) | 0.49 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 120 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1392 us (p95 2750, max 3176), wrong replays 0 | 0.56 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 120 | – / 7236 | – (no such workload in Phase 01) | 155.32 us (149.88–161.15) | 1.86 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 120 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5163 us (p95 11143, max 12867), wrong replays 0 | 2.07 % of one tick per replayed tick |

## Entry 3 against entry 2, both exported release builds, warm runs (medians)

| Configuration: entry 3 / entry 2 | p99 ms: entry 2 | p99 ms: entry 3 | Difference | Frame mean ms: entry 2 | Frame mean ms: entry 3 | Difference | Render GPU ms: entry 2 | Render GPU ms: entry 3 | Difference |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` / `baseline` | 2.562 | 3.000 | +0.438 | 1.6300 | 1.8973 | +0.2673 | 0.8864 | 0.8873 | +0.0009 |
| `p01_composition` / `baseline` | 2.562 | 2.584 | +0.022 | 1.6300 | 1.6500 | +0.0200 | 0.8864 | 0.8907 | +0.0043 |
| `layers_1_track` / `layers_1_track` | 1.281 | 1.288 | +0.007 | 0.8428 | 0.8508 | +0.0080 | 0.6107 | 0.6146 | +0.0039 |
| `layers_2_facades` / `layers_2_facades` | 1.539 | 1.529 | -0.010 | 1.0291 | 1.0325 | +0.0034 | 0.8049 | 0.8086 | +0.0037 |
| `layers_3_crowd` / `layers_3_crowd` | 1.555 | 1.537 | -0.018 | 1.0421 | 1.0464 | +0.0043 | 0.8136 | 0.8181 | +0.0045 |
| `layers_4_skyline` / `layers_4_skyline` | 1.573 | 1.579 | +0.006 | 1.0761 | 1.0786 | +0.0025 | 0.8481 | 0.8434 | -0.0047 |
| `layers_5_train` / `layers_5_train` | 1.600 | 1.690 | +0.090 | 1.1197 | 1.1358 | +0.0161 | 0.8530 | 0.8498 | -0.0032 |
| `layers_6_racers` / `layers_6_racers` | 1.998 | 1.903 | -0.095 | 1.3543 | 1.3612 | +0.0069 | 0.8890 | 0.8831 | -0.0059 |
| `layers_7_simulation` / `layers_7_simulation` | 2.000 | 1.951 | -0.049 | 1.3637 | 1.3739 | +0.0102 | 0.8894 | 0.8906 | +0.0012 |
| `layers_8_hud` / `layers_8_hud` | 2.431 | 2.531 | +0.100 | 1.5084 | 1.5382 | +0.0298 | 0.8886 | 0.8885 | -0.0001 |
| `layers_9_fx` / `baseline` | 2.562 | 2.715 | +0.153 | 1.6300 | 1.6530 | +0.0230 | 0.8864 | 0.8979 | +0.0115 |
| `quality_medium` / `quality_medium` | 2.323 | 2.796 | +0.473 | 1.4232 | 1.6934 | +0.2702 | 0.5977 | 0.6006 | +0.0029 |
| `quality_low` / `quality_low` | 2.152 | 2.669 | +0.517 | 1.3020 | 1.5671 | +0.2651 | 0.3801 | 0.4109 | +0.0308 |
| `res_720p` / `res_720p` | 2.546 | 3.097 | +0.551 | 1.6216 | 1.9075 | +0.2859 | 0.5194 | 0.5456 | +0.0262 |
| `density_0p5_scale1` / `density_0p5_scale1` | 2.545 | 3.062 | +0.517 | 1.6263 | 1.9072 | +0.2809 | 0.8773 | 0.8757 | -0.0016 |
| `density_2_scale1` / `density_2_scale1` | 2.553 | 3.048 | +0.495 | 1.6276 | 1.9095 | +0.2819 | 0.9187 | 0.9201 | +0.0014 |
| `density_4_scale1` / `density_4_scale1` | 2.575 | 3.011 | +0.436 | 1.6374 | 1.8980 | +0.2606 | 0.9563 | 0.9573 | +0.0010 |
| `density_8_scale1` / `density_8_scale1` | 2.515 | 3.133 | +0.618 | 1.6411 | 1.9171 | +0.2760 | 1.0419 | 1.0369 | -0.0050 |
| `density_0p5_scale2` / `density_0p5_scale2` | 3.897 | 3.915 | +0.018 | 3.1422 | 3.1612 | +0.0190 | 2.6836 | 2.7020 | +0.0184 |
| `density_1_scale2` / `density_1_scale2` | 3.942 | 3.927 | -0.015 | 3.1973 | 3.1996 | +0.0023 | 2.7282 | 2.7444 | +0.0162 |
| `density_2_scale2` / `density_2_scale2` | 3.983 | 4.000 | +0.017 | 3.2554 | 3.2743 | +0.0189 | 2.7824 | 2.8077 | +0.0253 |
| `density_4_scale2` / `density_4_scale2` | 4.082 | 4.131 | +0.049 | 3.3356 | 3.3547 | +0.0191 | 2.8574 | 2.8775 | +0.0201 |
| `density_8_scale2` / `density_8_scale2` | 4.167 | 4.249 | +0.082 | 3.4555 | 3.4944 | +0.0389 | 2.9705 | 3.0057 | +0.0352 |

## Entry 3 against entry 2, every compared quantity, warm runs, exported release builds

| Configuration: entry 3 / entry 2 | Quantity | Entry 2 | Entry 3 | Entry 3 minus entry 2 (medians) |
|---|---|---|---|---|
| `baseline` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 3.000 (2.977–3.059) | +0.438 |
| `baseline` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 1.8973 (1.8876–1.9050) | +0.2673 |
| `baseline` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8873 (0.8836–0.8893) | +0.0009 |
| `baseline` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 300.75 (296.74–306.27) | -46.03 |
| `baseline` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.4929 (0.4899–0.4942) | +0.0292 |
| `baseline` / `baseline` | Draw calls | 264 (264–264) | 271 (271–271) | +7 |
| `baseline` / `baseline` | Primitives | 60582 (60582–60582) | 60876 (60873–60877) | +294 |
| `baseline` / `baseline` | Objects in frame | 343 (343–343) | 396 (396–396) | +53 |
| `baseline` / `baseline` | Nodes | 482 (482–482) | 566 (566–566) | +84 |
| `baseline` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 386.4 (384.9–386.4) | +10.5 |
| `p01_composition` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 2.584 (2.578–2.611) | +0.022 |
| `p01_composition` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 1.6500 (1.6347–1.6550) | +0.0200 |
| `p01_composition` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8907 (0.8902–0.8920) | +0.0043 |
| `p01_composition` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 353.33 (347.89–360.99) | +6.55 |
| `p01_composition` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.4637 (0.4626–0.4694) | +0.0000 |
| `p01_composition` / `baseline` | Draw calls | 264 (264–264) | 265 (265–265) | +1 |
| `p01_composition` / `baseline` | Primitives | 60582 (60582–60582) | 60604 (60604–60604) | +22 |
| `p01_composition` / `baseline` | Objects in frame | 343 (343–343) | 344 (344–344) | +1 |
| `p01_composition` / `baseline` | Nodes | 482 (482–482) | 517 (517–517) | +35 |
| `p01_composition` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 376.0 (376.0–376.0) | +0.1 |
