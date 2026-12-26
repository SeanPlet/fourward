# Tables of task 02-phase02-performance-fix1-1 (the repair campaign of entry 3)

Written by `check_runs.gd` from the 108 result files of `bench/` (exported release build
`builds/perf_phase02_fix/perf_phase02_fix.exe`; the 12 runs of rule R19 among them) and the 4 of
`bench_debug/` (exported debug build
`builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe`, the labelled memory source), the warm result
files of entry 2 in `../01-performance-baseline/bench/` and the two `step_cost.log` files. Do not
edit by hand. Each warm cell is `median (min–max)` of the warm runs of one configuration (nearest
rank, so a measured value); cold runs stand in tables of their own; the only numbers of the editor
binary are those of the table labelled "headless editor binary". MiB = bytes / 1048576. The
unreserved share in force is 4.165 ms (rules R3 and R6).

## Hardware and configuration (the same record in all 112 result files)

| Item | Recorded value | Path in the result file |
|---|---|---|
| CPU | Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz, 12 logical cores | `context.cpu_name`, `context.cpu_logical_cores` |
| RAM | 34,289,475,584 bytes (31.9 GiB) | `context.ram_bytes` |
| OS and build | Windows 10.0.19045 | `context.os_name`, `context.os_version` |
| GPU | NVIDIA GeForce RTX 3080 Ti | `context.gpu_name` |
| GPU driver | NVIDIA 32.0.16.2147 | `context.gpu_driver_name`, `context.gpu_driver_version` |
| Display | 2560x1440 at 165.08 Hz | `context.screen_size`, `context.screen_refresh_hz` |
| Godot version and build type, exported release build (108 files) | 4.8-stable (official); build type `release`; `OS.is_debug_build()` false; editor build false | `context.engine_version`, `context.engine_build_type`, `context.is_debug_build`, `context.is_editor_build` |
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
| Frame time: mean, ms | `frame_time_ms.mean` | 2.1339 (2.1220–2.1587) |
| Frame time: median, ms | `frame_time_ms.median` | 2.059 (2.056–2.098) |
| Frame time: 95th percentile, ms | `frame_time_ms.p95` | 2.958 (2.924–2.980) |
| Frame time: 99th percentile, ms | `frame_time_ms.p99` | 3.475 (3.398–3.546) |
| Frame time: maximum, ms | `frame_time_ms.max` | 5.911 (5.396–6.809) |
| Mean FPS | `frame_time_ms.mean_fps` | 468.63 (463.25–471.25) |
| 1 % low FPS: 1000 / mean of the slowest 1 % of the frame times | `frame_time_ms.one_percent_low_fps` | 247.33 (242.62–263.51) |
| Frames in the slowest 1 % | `frame_time_ms.one_percent_low_samples` | 94 (93–95) |
| Hitches over 33 ms, frames | `frame_time_ms.hitches_over_33_ms` | 0 (0–0) |
| Hitches over 50 ms, frames | `frame_time_ms.hitches_over_50_ms` | 0 (0–0) |
| CPU, main thread: process time monitor, highest snapshot, ms | `process_time_monitor_ms.max` | 5.815 (5.281–6.727) |
| CPU, rendering: render CPU time of the root viewport, mean of a run, ms | `render_cpu_ms.mean` | 0.5228 (0.5219–0.5311) |
| CPU, rendering: 95th percentile of a run, ms | `render_cpu_ms.p95` | 0.686 (0.686–0.688) |
| GPU: render GPU time of the root viewport, mean of a run, ms | `render_gpu_ms.mean` | 0.8864 (0.8831–0.8878) |
| GPU: 95th percentile of a run, ms | `render_gpu_ms.p95` | 0.901 (0.898–0.902) |
| Physics time monitor: highest snapshot, ms | `physics.time_ms.max` | 0.067 (0.065–0.081) |
| Simulation ticks per second | `simulation.ticks_per_second` | 60 (60–60) |
| Simulation step inside a rendered frame: mean per tick, us | `simulation.step_usec.mean_usec` | 202.34 (200.79–202.84) |
| Simulation step: 99th percentile per tick, us | `simulation.step_usec.p99_usec` | 402 (388–427) |
| Simulation step: mean per drawn frame, us | `simulation.step_usec.mean_per_frame_usec` | 25.969 (25.563–26.204) |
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
| Frames measured | `frame_time_ms.samples` | 9373 (9266–9426) |
| Network rates | `network.status` | recorded as "not applicable before Phase 05: no networking exists yet" |

## FLOW events per racer and the end of the simulation, `baseline` and the race runs

| Run | Build | Measured s | FLOW grants (racers 0 / 1 / 2 / 3) | Perfect actions | Powerstep qualified | Mini-turbos | Boosts | Overdrives | Hits | Falls | Hash tick | End state hash |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `baseline_cold1` | release | 20.003 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm1` | release | 20.002 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm2` | release | 20.001 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `baseline_warm3` | release | 20.002 | 9 / 9 / 9 / 9 | 6 / 6 / 6 / 6 | 3 / 3 / 3 / 3 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 | 1 / 1 / 1 / 1 | 0 | 0 | 1500 | `6269d44a609a07bb` |
| `races_cold1` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm1` | release | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm2` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_warm3` | release | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_cold1` | debug | 330.001 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
| `races_debug_warm1` | debug | 330.000 | 129 / 129 / 129 / 129 | 83 / 83 / 83 / 83 | 46 / 46 / 46 / 46 | 5 / 5 / 5 / 5 | 20 / 20 / 20 / 20 | 5 / 5 / 5 / 5 | 0 | 0 | 19800 | `1a1bcb1655b9c436` |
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
| `density_0p5_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_1_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_2_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_4_scale2` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_0p5_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_2_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `density_4_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `races` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_debug` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_d2` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `d4_p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `d4_layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `d4_layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |

## The FLOW effects at their caps (all 64 runs with the FLOW effects on, both builds)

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
| `density_0p5_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_1_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_2_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_4_scale2` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_0p5_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_2_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `density_4_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `races` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_debug` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_d2` | 4 | WASAPI | 8 | 5 | 232 | 0 |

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
| R5 | The highest profile whose median warm p99 is at most the unreserved share | `high` 3.475 ms, `medium` 3.143 ms, `low` 2.947 ms | recommended profile `high`; the sweep runs on it |
| R6 | The cost of the reserved items with FLOW: median warm p99 of `baseline` minus `layers_5_train` | 1.783 ms (bound from the spreads 1.934 ms) | at most 4.165 ms: the reserved share of A-053 stands; the unreserved share in force stays 4.165 ms; 2.382 ms of the share stay an unverified reserve |
| R7, render scale 1.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 4: 4.041 ms | every point inside, up to density 4, the last density run at render scale 2.0 |
| R7, render scale 2.0 | Density doubled from 0.5 until the first point whose median warm p99 exceeds the unreserved share | density 2: 4.096 ms inside; density 4: 4.202 ms | the sweep at render scale 2.0 ends at density 4, the first point that exceeds |
| R7, budget density | The highest density at which it and every lower point stay inside at both render scales | render scale 1.0 up to 4, render scale 2.0 up to 2 | **budget density 2** |
| R9 (1) | `baseline` stays inside the unreserved share | 3.475 ms | inside |
| R9 (2) | `p01_composition` stays inside the unreserved share | 2.613 ms | inside |
| R9 (3) | Every sweep point at density 4 or below stays inside at both render scales | highest median 4.202 ms | **breach** |
| R9 (4) | `baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians | mean 2.1339 ms, 1 % low 247.33 FPS | inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target |
| R9 (5) | Tool breaches of `budget_phase01_stress_corridor.json` by the warm runs of `p01_composition`, `baseline` and `density_4_scale1`, less the Phase 02 additions of the same row | 61 breaches reported by the tool; 10 not accounted for | **breach of a Phase 01 quantity** |
| R19 (section 3; replaces R9 (5)) | The Phase 01 composition at density 4 against `budget_phase01_stress_corridor.json`, as `p01_composition` in R9 (5) (item 2), and the breaches of `density_4_scale1` less the additions measured at density 4 (item 3) | `d4_p01_composition`: 18 breaches reported by the tool, 0 not accounted for; `density_4_scale1`: 31 breaches, 1 not accounted for | **a breach of a Phase 01 quantity stands** |
| R17 | Every FLOW effect drawn at what the four racers can show at once, inside the measured interval, in every run with the FLOW effects on | checked per run (a miss stops the tables) | every effect at its cap in every such run |
| R20 | The performance regression gate of Phase 02 (G6): R17, R9 (1) to (4), R19 and the Phase 02 file (R18, comparison tool) | breaches: R9.3 density_4_scale2, R19 a Phase 01 quantity grew | **blocked** |
| R10, release | Node growth from the first to the last complete race, largest of the four runs | 0 nodes | inside 10 nodes |
| R10, debug build (KI-061) | Static memory growth from the first to the last complete race (last snapshot), read directly, against 4 MiB | 15,776 to 15,776 bytes in the four runs (entry 2: 4,445,596 bytes) | inside 4 MiB |

## Layer by layer, warm runs, exported release build

| Configuration | Layers | Simulation | HUD | FLOW effects | Cues | Nodes built | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `layers_1_track` | `track` | off | off | off | off | 134 | 3 | 0.8525 (0.8490–0.8535) | 1.277 (1.263–1.289) | 699.28 (691.89–716.66) | 0.1986 (0.1972–0.2042) | 0.6161 (0.6087–0.6204) | 62 (62–62) | 28567 (28567–28567) | 94 (94–94) |
| `layers_2_facades` | `track,facades` | off | off | off | off | 207 | 3 | 1.0332 (1.0294–1.0412) | 1.534 (1.509–1.540) | 594.36 (593.90–623.79) | 0.2430 (0.2405–0.2467) | 0.8112 (0.8055–0.8143) | 103 (103–103) | 44079 (44079–44079) | 135 (135–135) |
| `layers_3_crowd` | `track,facades,crowd` | off | off | off | off | 272 | 3 | 1.0485 (1.0435–1.0498) | 1.562 (1.545–1.579) | 564.41 (551.38–599.52) | 0.2582 (0.2577–0.2600) | 0.8198 (0.8142–0.8245) | 116 (116–116) | 45700 (45700–45700) | 148 (148–148) |
| `layers_4_skyline` | `track,facades,crowd,skyline` | off | off | off | off | 335 | 3 | 1.0905 (1.0844–1.0946) | 1.598 (1.579–1.616) | 568.28 (539.90–587.34) | 0.2761 (0.2755–0.2831) | 0.8540 (0.8483–0.8570) | 131 (131–131) | 46760 (46760–46765) | 164 (164–164) |
| `layers_5_train` | `track,facades,crowd,skyline,train` | off | off | off | off | 355 | 3 | 1.1316 (1.1222–1.1335) | 1.692 (1.612–1.754) | 508.19 (494.25–543.00) | 0.2997 (0.2969–0.3005) | 0.8577 (0.8479–0.8594) | 147 (147–147) | 47024 (47024–47024) | 186 (186–186) |
| `layers_6_racers` | `track,facades,crowd,skyline,train,racers` | off | off | off | off | 391 | 3 | 1.3744 (1.3406–1.3775) | 1.961 (1.833–1.963) | 435.65 (431.33–485.98) | 0.3834 (0.3749–0.3843) | 0.8963 (0.8921–0.8981) | 211 (211–211) | 58288 (58288–58294) | 250 (250–250) |
| `layers_7_simulation` | `track,facades,crowd,skyline,train,racers` | on | off | off | off | 391 | 3 | 1.3864 (1.3743–1.4185) | 2.038 (2.019–2.045) | 413.89 (412.81–425.20) | 0.3820 (0.3819–0.3849) | 0.8994 (0.8900–0.9019) | 211 (211–211) | 58253 (58253–58253) | 250 (250–250) |
| `layers_8_hud` | `track,facades,crowd,skyline,train,racers` | on | on | off | off | 487 | 3 | 1.5322 (1.5246–1.5408) | 2.504 (2.432–2.563) | 359.41 (340.13–372.66) | 0.4426 (0.4415–0.4457) | 0.8948 (0.8900–0.8981) | 257 (257–257) | 59835 (59835–59835) | 347 (347–347) |
| `layers_9_fx` | `all` | on | on | off | off | 501 | 3 | 1.6564 (1.6558–1.6624) | 2.675 (2.639–2.741) | 329.26 (313.88–343.69) | 0.4677 (0.4668–0.4710) | 0.9009 (0.8979–0.9025) | 267 (267–267) | 60587 (60587–60587) | 357 (357–357) |
| `layers_10_flow_fx` | `all` | on | on | on | off | 541 | 3 | 2.0993 (2.0906–2.1059) | 3.320 (3.299–3.365) | 272.22 (271.37–273.90) | 0.5132 (0.5129–0.5173) | 0.8937 (0.8879–0.8939) | 278 (278–279) | 62590 (62590–62592) | 404 (404–404) |
| `baseline` | `all` | on | on | on | on | 550 | 3 | 2.1339 (2.1220–2.1587) | 3.475 (3.398–3.546) | 247.33 (242.62–263.51) | 0.5228 (0.5219–0.5311) | 0.8864 (0.8831–0.8878) | 278 (278–278) | 62590 (62590–62590) | 404 (404–404) |

## What each step adds (differences of the medians above), exported release build

| Step | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory bytes |
|---|---|---|---|---|---|---|---|---|---|
| + `facades` | +0.1807 | +0.257 | +0.0444 | +0.1951 | +41 | +15512 | +41 | +73 | +4571136 |
| + `crowd` | +0.0153 | +0.028 | +0.0152 | +0.0086 | +13 | +1621 | +13 | +65 | +2842624 |
| + `skyline` | +0.0420 | +0.036 | +0.0179 | +0.0342 | +15 | +1060 | +16 | +63 | +2097152 |
| + `train` | +0.0411 | +0.094 | +0.0236 | +0.0037 | +16 | +264 | +22 | +20 | +983040 |
| + `racers` (on the kinematic stand-in) | +0.2428 | +0.269 | +0.0837 | +0.0386 | +64 | +11264 | +64 | +40 | +4718592 |
| + the simulation (the FLOW race of four) | +0.0120 | +0.077 | -0.0014 | +0.0031 | +0 | -35 | +0 | +0 | +0 |
| + the HUD (its FLOW panel fed) | +0.1458 | +0.466 | +0.0606 | -0.0046 | +46 | +1582 | +97 | +96 | +30543872 |
| + `fx` (the capped effects of Phase 01) | +0.1242 | +0.171 | +0.0251 | +0.0061 | +10 | +752 | +10 | +14 | +4390912 |
| + the FLOW effects | +0.4429 | +0.645 | +0.0455 | -0.0072 | +11 | +2003 | +47 | +40 | +9568256 |
| + the cues (= `baseline`) | +0.0346 | +0.155 | +0.0096 | -0.0073 | +0 | +0 | +0 | +9 | +0 |

## The cost of the reserved items (R6), exported release build

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.269 | +0.2428 | +0.0837 | +0.0386 |
| The simulation with FLOW (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | +0.077 | +0.0120 | -0.0014 | +0.0031 |
| The HUD of this commit | `layers_8_hud` − `layers_7_simulation` | +0.466 | +0.1458 | +0.0606 | -0.0046 |
| The capped effects of Phase 01 | `layers_9_fx` − `layers_8_hud` | +0.171 | +0.1242 | +0.0251 | +0.0061 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | +0.645 | +0.4429 | +0.0455 | -0.0072 |
| The cues | `baseline` − `layers_10_flow_fx` | +0.155 | +0.0346 | +0.0096 | -0.0073 |
| **All reserved items (R6)** | `baseline` − `layers_5_train` | +1.783 | +1.0023 | +0.2231 | +0.0287 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.934 | – | – | – |

## Quality profiles, warm runs, exported release build

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 2.1339 (2.1220–2.1587) | 2.059 (2.056–2.098) | 2.958 (2.924–2.980) | 3.475 (3.398–3.546) | inside (0.690 ms to spare) | 5.911 (5.396–6.809) | 247.33 (242.62–263.51) | 0 (0–0) | 0.5228 (0.5219–0.5311) | 0.8864 (0.8831–0.8878) | 278 (278–278) | 62590 (62590–62590) | 385.2 (385.2–385.2) |
| `medium` | `quality_medium` | 3 | 1.8981 (1.8738–1.9013) | 1.827 (1.807–1.831) | 2.659 (2.619–2.661) | 3.143 (3.091–3.166) | inside (1.022 ms to spare) | 5.438 (5.073–5.582) | 281.76 (272.96–286.25) | 0 (0–0) | 0.4273 (0.4200–0.4297) | 0.6037 (0.6019–0.6045) | 239 (239–239) | 46722 (46722–46722) | 253.4 (253.4–253.4) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.7644 (1.7475–1.8232) | 1.709 (1.688–1.758) | 2.492 (2.463–2.561) | 2.947 (2.891–3.111) | inside (1.218 ms to spare) | 5.287 (5.107–5.698) | 303.01 (274.93–309.75) | 0 (0–0) | 0.3783 (0.3741–0.3801) | 0.4551 (0.4523–0.4699) | 213 (213–213) | 37935 (37935–37937) | 153.3 (153.3–153.3) |

## 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 2.1179 (2.1138–2.1181) | 3.404 (3.378–3.432) | 256.53 (253.61–265.60) | 0.5157 (0.5142–0.5178) | 0.5963 (0.5959–0.6003) | 246.2 (246.2–246.2) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 2.1339 (2.1220–2.1587) | 3.475 (3.398–3.546) | 247.33 (242.62–263.51) | 0.5228 (0.5219–0.5311) | 0.8864 (0.8831–0.8878) | 385.2 (385.2–385.2) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 3 | 3.2298 (3.2029–3.2342) | 4.002 (3.965–4.093) | 234.61 (221.92–240.19) | 0.5155 (0.5150–0.5260) | 2.7763 (2.7605–2.7879) | 1137.1 (1136.7–1137.1) |

## Density sweep (R7): median warm p99, exported release build

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.361 (3.343–3.549) | 3.984 (3.971–3.989) | **yes** |
| 1 | 3.475 (3.398–3.546) | 4.002 (3.965–4.093) | **yes** |
| 2 | 3.336 (3.320–3.488) | 4.096 (4.069–4.192) | **yes** |
| 4 | 4.041 (3.733–4.305) | 4.202 (4.173–4.384) | no |

## Density sweep at render scale 1.0, warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3.361 (3.343–3.549) | inside (0.804 ms to spare) | 2.1100 (2.1014–2.1265) | 0.5135 (0.5121–0.5248) | 0.8724 (0.8710–0.8760) | 278 (278–278) | 53275 (53275–53277) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |
| 1 | `baseline` | 3.475 (3.398–3.546) | inside (0.690 ms to spare) | 2.1339 (2.1220–2.1587) | 0.5228 (0.5219–0.5311) | 0.8864 (0.8831–0.8878) | 278 (278–278) | 62590 (62590–62590) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |
| 2 | `density_2_scale1` | 3.336 (3.320–3.488) | inside (0.829 ms to spare) | 2.1199 (2.1014–2.1378) | 0.5232 (0.5154–0.5264) | 0.9199 (0.9180–0.9200) | 281 (281–281) | 81373 (81372–81373) | 407 (407–407) | 566 (566–566) | 385.2 (385.2–385.2) |
| 4 | `density_4_scale1` | 4.041 (3.733–4.305) | inside (0.124 ms to spare) | 2.1968 (2.1700–2.3570) | 0.5371 (0.5347–0.5776) | 0.9584 (0.9583–0.9587) | 282 (282–282) | 118750 (118743–118750) | 407 (407–407) | 566 (566–566) | 385.2 (385.2–385.2) |

## Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 3.984 (3.971–3.989) | inside (0.181 ms to spare) | 3.1952 (3.1750–3.2014) | 0.5170 (0.5134–0.5220) | 2.7435 (2.7267–2.7561) | 278 (278–278) | 53277 (53274–53278) | 404 (404–404) | 566 (566–566) | 1137.1 (1137.1–1137.1) |
| 1 | `density_1_scale2` | 4.002 (3.965–4.093) | inside (0.163 ms to spare) | 3.2298 (3.2029–3.2342) | 0.5155 (0.5150–0.5260) | 2.7763 (2.7605–2.7879) | 278 (278–279) | 62590 (62590–62592) | 404 (404–404) | 566 (566–566) | 1137.1 (1136.7–1137.1) |
| 2 | `density_2_scale2` | 4.096 (4.069–4.192) | inside (0.069 ms to spare) | 3.3202 (3.3085–3.3224) | 0.5221 (0.5194–0.5237) | 2.8560 (2.8477–2.8578) | 281 (281–281) | 81373 (81372–81373) | 407 (407–407) | 566 (566–566) | 1137.1 (1137.1–1137.1) |
| 4 | `density_4_scale2` | 4.202 (4.173–4.384) | **exceeds by 0.037 ms** | 3.3886 (3.3800–3.3993) | 0.5195 (0.5154–0.5366) | 2.9202 (2.9130–2.9261) | 282 (282–282) | 118750 (118745–118750) | 407 (407–408) | 566 (566–566) | 1137.1 (1137.1–1137.1) |

## Cold runs, separately, exported release build (one per configuration, before its warm runs)

| Configuration | Scene ready ms: cold / warm median | First frame ms: cold / warm median | Worst warm-up frame ms: cold / warm median | Pipeline compilations before the measured interval: cold / warm median | Compilations inside the measured interval: cold | Cold frame mean ms | Cold p99 ms | Cold max ms | Cold hitches over 33 ms |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` | 1135 / 1152 | 57.2 / 54.3 | 33.4 / 24.4 | 75 / 75 | 2 | 2.1421 | 3.477 | 5.678 | 0 |
| `p01_composition` | 1158 / 1133 | 50.6 / 52.0 | 26.8 / 31.5 | 74 / 74 | 0 | 1.6545 | 2.621 | 4.195 | 0 |
| `layers_1_track` | 1151 / 1133 | 36.4 / 35.2 | 23.3 / 36.0 | 25 / 25 | 0 | 0.8500 | 1.267 | 2.357 | 0 |
| `layers_2_facades` | 1182 / 1134 | 37.8 / 37.6 | 35.1 / 24.9 | 39 / 39 | 0 | 1.0167 | 1.489 | 2.302 | 0 |
| `layers_3_crowd` | 1190 / 1131 | 43.1 / 40.1 | 29.2 / 42.4 | 55 / 55 | 0 | 1.0319 | 1.515 | 2.269 | 0 |
| `layers_4_skyline` | 1215 / 1121 | 41.2 / 40.9 | 34.5 / 23.6 | 55 / 55 | 0 | 1.0822 | 1.603 | 2.455 | 0 |
| `layers_5_train` | 1144 / 1129 | 42.2 / 41.2 | 25.9 / 26.7 | 55 / 55 | 0 | 1.1419 | 1.706 | 2.636 | 0 |
| `layers_6_racers` | 1199 / 1141 | 42.3 / 44.6 | 33.7 / 28.8 | 64 / 64 | 0 | 1.3517 | 1.850 | 2.949 | 0 |
| `layers_7_simulation` | 1153 / 1131 | 42.0 / 42.4 | 20.2 / 32.4 | 64 / 64 | 0 | 1.3867 | 2.000 | 3.464 | 0 |
| `layers_8_hud` | 1147 / 1135 | 50.8 / 49.3 | 31.4 / 25.6 | 68 / 68 | 0 | 1.5359 | 2.483 | 4.438 | 0 |
| `layers_9_fx` | 1151 / 1129 | 53.4 / 52.4 | 30.3 / 32.5 | 74 / 74 | 0 | 1.6514 | 2.738 | 4.607 | 0 |
| `layers_10_flow_fx` | 1146 / 1150 | 51.9 / 54.8 | 35.0 / 28.5 | 75 / 75 | 2 | 2.0969 | 3.341 | 5.055 | 0 |
| `quality_medium` | 1175 / 1146 | 49.1 / 45.7 | 30.7 / 33.4 | 62 / 62 | 2 | 1.8844 | 3.101 | 5.230 | 0 |
| `quality_low` | 1142 / 1139 | 113.9 / 37.3 | 28.7 / 30.7 | 47 / 47 | 1 | 1.7569 | 2.902 | 5.246 | 0 |
| `res_720p` | 1144 / 1134 | 48.2 / 47.9 | 23.4 / 28.3 | 75 / 75 | 2 | 2.1293 | 3.435 | 5.963 | 0 |
| `density_0p5_scale2` | 1140 / 1142 | 83.1 / 85.4 | 31.0 / 40.1 | 75 / 75 | 2 | 3.1491 | 3.960 | 5.347 | 0 |
| `density_1_scale2` | 1150 / 1134 | 85.5 / 85.2 | 39.7 / 31.8 | 75 / 75 | 2 | 3.2001 | 4.031 | 6.497 | 0 |
| `density_2_scale2` | 1140 / 1131 | 86.3 / 85.7 | 41.7 / 35.6 | 75 / 75 | 2 | 3.2901 | 4.052 | 5.435 | 0 |
| `density_4_scale2` | 1159 / 1135 | 87.3 / 85.8 | 31.0 / 36.2 | 75 / 75 | 2 | 3.3716 | 4.143 | 5.501 | 0 |
| `density_0p5_scale1` | 1197 / 1146 | 53.1 / 53.4 | 32.2 / 35.6 | 75 / 75 | 2 | 2.1137 | 3.356 | 5.584 | 0 |
| `density_2_scale1` | 1137 / 1126 | 55.5 / 53.4 | 41.0 / 31.0 | 75 / 75 | 2 | 2.1185 | 3.380 | 5.720 | 0 |
| `density_4_scale1` | 1159 / 1138 | 54.2 / 56.7 | 28.5 / 34.0 | 75 / 75 | 2 | 2.1197 | 3.346 | 5.170 | 0 |
| `d4_p01_composition` | 1145 / 1141 | 53.5 / 51.7 | 31.5 / 31.9 | 74 / 74 | 0 | 1.6599 | 2.651 | 4.038 | 0 |
| `d4_layers_9_fx` | 1163 / 1133 | 52.2 / 52.8 | 32.1 / 28.9 | 74 / 74 | 0 | 1.6577 | 2.706 | 4.612 | 0 |
| `d4_layers_10_flow_fx` | 1144 / 1138 | 54.1 / 53.0 | 30.2 / 39.1 | 75 / 75 | 2 | 2.0875 | 3.440 | 6.513 | 0 |

## R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row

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
| `density_4_scale1_warm1` | `render_counts.draw_calls.mean` | 267 | 282 | +14 | 268 | **no** |
| `density_4_scale1_warm1` | `render_counts.draw_calls.max` | 285 | 307 | +26 | 281 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.mean` | 116,552 | 118,743 | +2051 | 116,692 | **no** |
| `density_4_scale1_warm1` | `render_counts.primitives.max` | 135,392 | 138,022 | +2550 | 135,472 | **no** |
| `density_4_scale1_warm1` | `render_counts.objects.mean` | 346 | 407 | +61 | 346 | yes |
| `density_4_scale1_warm1` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `density_4_scale1_warm1` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm1` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 9,699,328 | 394,166,272 | yes |
| `density_4_scale1_warm1` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm2` | `frame_time_ms.p99` | 4.165 | 4.305 | +0.000 | 4.305 | **no** |
| `density_4_scale1_warm2` | `render_counts.draw_calls.mean` | 267 | 282 | +14 | 268 | **no** |
| `density_4_scale1_warm2` | `render_counts.draw_calls.max` | 285 | 307 | +26 | 281 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.mean` | 116,552 | 118,750 | +2051 | 116,699 | **no** |
| `density_4_scale1_warm2` | `render_counts.primitives.max` | 135,392 | 138,022 | +2550 | 135,472 | **no** |
| `density_4_scale1_warm2` | `render_counts.objects.mean` | 346 | 407 | +61 | 346 | yes |
| `density_4_scale1_warm2` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `density_4_scale1_warm2` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm2` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 9,699,328 | 394,166,272 | yes |
| `density_4_scale1_warm2` | `nodes.count.max` | 482 | 566 | +84 | 482 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.mean` | 267 | 282 | +14 | 268 | **no** |
| `density_4_scale1_warm3` | `render_counts.draw_calls.max` | 285 | 307 | +26 | 281 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.mean` | 116,552 | 118,750 | +2051 | 116,699 | **no** |
| `density_4_scale1_warm3` | `render_counts.primitives.max` | 135,392 | 138,022 | +2550 | 135,472 | **no** |
| `density_4_scale1_warm3` | `render_counts.objects.mean` | 346 | 407 | +61 | 346 | yes |
| `density_4_scale1_warm3` | `composition.distinct_materials` | 55 | 91 | +36 | 55 | yes |
| `density_4_scale1_warm3` | `composition.mesh_surfaces` | 268 | 304 | +36 | 268 | yes |
| `density_4_scale1_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm3` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 9,699,328 | 394,166,272 | yes |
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
| `density_4_scale1_warm1` | `render_counts.primitives.mean` | 116,552 | 118,743 | +247 | +2011 | +0 | +48 | +2306 | 116,437 | yes |
| `density_4_scale1_warm1` | `render_counts.primitives.max` | 135,392 | 138,022 | +256 | +2352 | +0 | +60 | +2668 | 135,354 | yes |
| `density_4_scale1_warm1` | `render_counts.objects.mean` | 346 | 407 | +14 | +46 | +0 | +14 | +74 | 333 | yes |
| `density_4_scale1_warm1` | `composition.distinct_materials` | 55 | 91 | +0 | +36 | +0 | +0 | +36 | 55 | yes |
| `density_4_scale1_warm1` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm1` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm1` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 0 | 9,568,256 | 0 | 131,072 | 9,699,328 | 394,166,272 | yes |
| `density_4_scale1_warm1` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |
| `density_4_scale1_warm2` | `frame_time_ms.p99` | 4.165 | 4.305 | +0.000 | +0.000 | +0.000 | +0.000 | +0.000 | 4.305 | **no** |
| `density_4_scale1_warm2` | `render_counts.draw_calls.mean` | 267 | 282 | +2 | +12 | +0 | +3 | +17 | 265 | yes |
| `density_4_scale1_warm2` | `render_counts.draw_calls.max` | 285 | 307 | +2 | +19 | +0 | +3 | +24 | 283 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.mean` | 116,552 | 118,750 | +247 | +2011 | +0 | +48 | +2306 | 116,444 | yes |
| `density_4_scale1_warm2` | `render_counts.primitives.max` | 135,392 | 138,022 | +256 | +2352 | +0 | +60 | +2668 | 135,354 | yes |
| `density_4_scale1_warm2` | `render_counts.objects.mean` | 346 | 407 | +14 | +46 | +0 | +14 | +74 | 333 | yes |
| `density_4_scale1_warm2` | `composition.distinct_materials` | 55 | 91 | +0 | +36 | +0 | +0 | +36 | 55 | yes |
| `density_4_scale1_warm2` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm2` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm2` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 0 | 9,568,256 | 0 | 131,072 | 9,699,328 | 394,166,272 | yes |
| `density_4_scale1_warm2` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.mean` | 267 | 282 | +2 | +12 | +0 | +3 | +17 | 265 | yes |
| `density_4_scale1_warm3` | `render_counts.draw_calls.max` | 285 | 307 | +2 | +19 | +0 | +3 | +24 | 283 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.mean` | 116,552 | 118,750 | +247 | +2011 | +0 | +48 | +2306 | 116,444 | yes |
| `density_4_scale1_warm3` | `render_counts.primitives.max` | 135,392 | 138,022 | +256 | +2352 | +0 | +60 | +2668 | 135,354 | yes |
| `density_4_scale1_warm3` | `render_counts.objects.mean` | 346 | 407 | +14 | +46 | +0 | +14 | +74 | 333 | yes |
| `density_4_scale1_warm3` | `composition.distinct_materials` | 55 | 91 | +0 | +36 | +0 | +0 | +36 | 55 | yes |
| `density_4_scale1_warm3` | `composition.mesh_surfaces` | 268 | 304 | +0 | +36 | +0 | +0 | +36 | 268 | yes |
| `density_4_scale1_warm3` | `memory.texture_bytes.max` | 310,738,944 | 311,001,088 | 0 | 262,144 | 0 | 0 | 262,144 | 310,738,944 | yes |
| `density_4_scale1_warm3` | `memory.video_bytes.max` | 394,166,272 | 403,865,600 | 0 | 9,568,256 | 0 | 131,072 | 9,699,328 | 394,166,272 | yes |
| `density_4_scale1_warm3` | `nodes.count.max` | 482 | 566 | +0 | +40 | +9 | +35 | +84 | 482 | yes |

## What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build

| Item | Medians compared at density 1 | Medians compared at density 4 | Primitives: density 1 / density 4 | Objects in frame: density 1 / density 4 | Draw calls: density 1 / density 4 | Highest draw calls: density 1 / density 4 | Highest primitives: density 1 / density 4 | p99 ms: density 1 / density 4 | Frame mean ms: density 1 / density 4 |
|---|---|---|---|---|---|---|---|---|---|
| The FLOW race with its FLOW panel fed | `layers_9_fx` − `p01_composition` | `d4_layers_9_fx` − `d4_p01_composition` | -17 / +247 | +13 / +14 | +2 / +2 | +3 / +2 | +38 / +256 | +0.062 / +0.101 | +0.0095 / +0.0069 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | `d4_layers_10_flow_fx` − `d4_layers_9_fx` | +2003 / +2011 | +47 / +46 | +11 / +12 | +23 / +19 | +2490 / +2352 | +0.645 / +0.612 | +0.4429 / +0.4459 |
| The cues | `baseline` − `layers_10_flow_fx` | `density_4_scale1` − `d4_layers_10_flow_fx` | +0 / +0 | +0 / +0 | +0 / +0 | +0 / +0 | +0 / +0 | +0.155 / +0.708 | +0.0346 / +0.0832 |
| All Phase 02 items of the FLOW corridor | `baseline` − `p01_composition` | `density_4_scale1` − `d4_p01_composition` | +1986 / +2258 | +60 / +60 | +13 / +14 | +26 / +21 | +2528 / +2608 | +0.862 / +1.421 | +0.4870 / +0.5360 |
| The Phase 01 composition from entry 2 to entry 3 | `p01_composition` − entry 2 `baseline` | `d4_p01_composition` − entry 2 `density_4_scale1` | +22 / +22 | +1 / +1 | +1 / +1 | +1 / +1 | +22 / +22 | +0.051 / +0.045 | +0.0169 / +0.0234 |

## The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds

| Configuration | Density | Warm runs | Frame mean ms | p99 ms | Render CPU ms | Render GPU ms | Draw calls | Highest draw calls | Primitives | Highest primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `p01_composition` | 1 | 3 | 1.6469 (1.6458–1.6671) | 2.613 (2.596–2.626) | 0.4683 (0.4654–0.4725) | 0.8926 (0.8896–0.8939) | 265 (265–265) | 278 (278–278) | 60604 (60604–60604) | 68522 (68522–68522) | 344 (344–344) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_9_fx` | 1 | 3 | 1.6564 (1.6558–1.6624) | 2.675 (2.639–2.741) | 0.4677 (0.4668–0.4710) | 0.9009 (0.8979–0.9025) | 267 (267–267) | 281 (281–281) | 60587 (60587–60587) | 68560 (68560–68560) | 357 (357–357) | 517 (517–517) | 376.0 (376.0–376.0) |
| `layers_10_flow_fx` | 1 | 3 | 2.0993 (2.0906–2.1059) | 3.320 (3.299–3.365) | 0.5132 (0.5129–0.5173) | 0.8937 (0.8879–0.8939) | 278 (278–279) | 304 (304–304) | 62590 (62590–62592) | 71050 (71050–71050) | 404 (404–404) | 557 (557–557) | 385.2 (385.2–385.2) |
| `baseline` | 1 | 3 | 2.1339 (2.1220–2.1587) | 3.475 (3.398–3.546) | 0.5228 (0.5219–0.5311) | 0.8864 (0.8831–0.8878) | 278 (278–278) | 304 (304–304) | 62590 (62590–62590) | 71050 (71050–71050) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |
| entry 2 `baseline` | 1 | 3 | 1.6300 (1.6100–1.6350) | 2.562 (2.497–2.599) | 0.4637 (0.4583–0.4667) | 0.8864 (0.8816–0.8898) | 264 (264–264) | 277 (277–277) | 60582 (60582–60582) | 68500 (68500–68500) | 343 (343–343) | 482 (482–482) | 375.9 (375.9–375.9) |
| `d4_p01_composition` | 4 | 3 | 1.6608 (1.6594–1.6702) | 2.620 (2.615–2.646) | 0.4709 (0.4681–0.4718) | 0.9582 (0.9553–0.9597) | 268 (268–268) | 286 (286–286) | 116492 (116492–116492) | 135414 (135414–135414) | 347 (347–347) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_9_fx` | 4 | 3 | 1.6677 (1.6617–1.6789) | 2.721 (2.656–2.753) | 0.4731 (0.4709–0.4762) | 0.9671 (0.9652–0.9693) | 270 (270–270) | 288 (288–288) | 116739 (116739–116739) | 135670 (135670–135670) | 361 (361–361) | 517 (517–517) | 376.0 (376.0–376.0) |
| `d4_layers_10_flow_fx` | 4 | 3 | 2.1136 (2.0934–2.1145) | 3.333 (3.302–3.387) | 0.5178 (0.5118–0.5242) | 0.9612 (0.9610–0.9614) | 282 (282–282) | 307 (307–307) | 118750 (118750–118752) | 138022 (138022–138022) | 407 (407–408) | 557 (557–557) | 385.2 (385.2–385.2) |
| `density_4_scale1` | 4 | 3 | 2.1968 (2.1700–2.3570) | 4.041 (3.733–4.305) | 0.5371 (0.5347–0.5776) | 0.9584 (0.9583–0.9587) | 282 (282–282) | 307 (307–307) | 118750 (118743–118750) | 138022 (138022–138022) | 407 (407–407) | 566 (566–566) | 385.2 (385.2–385.2) |
| entry 2 `density_4_scale1` | 4 | 3 | 1.6374 (1.6254–1.7196) | 2.575 (2.561–3.123) | 0.4620 (0.4611–0.4838) | 0.9563 (0.9550–0.9570) | 267 (267–267) | 285 (285–285) | 116470 (116470–116470) | 135392 (135392–135392) | 346 (346–346) | 482 (482–482) | 375.9 (375.9–375.9) |

## The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 2

| Quantity | Path in the result | First measured budget: largest of the nine warm runs of `density_2_scale1`, `density_2_scale2` and `races_d2` | Largest of the six 20 s runs | Largest of the three race runs (330 s) | `baseline` (density 1) | `races` (density 1) | The same in every warm run of the sweep |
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

## Runs against the budget files (the tool's own verdict), exported release build

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.video_bytes.max`, `nodes.count.max` |
| `d4_p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.max`, `render_counts.objects.mean`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `density_4_scale1` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.mean`, `render_counts.primitives.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max`, `frame_time_ms.p99` |
| `density_4_scale2` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `frame_time_ms.p99`, `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.mean`, `render_counts.primitives.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |
| `baseline` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_2_scale1` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `density_2_scale2` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `races` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |
| `races_d2` warm runs | `budget_phase02_flow_additions.json` | 3 | 3 | none |

## Race runs, whole run, warm runs, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 163178 | 6 | 5 | 2.0223 | 3.326 | 39.155 | 1 | 0 | 1124 | 54.182 | 1 |
| `races_warm2` | 162582 | 6 | 5 | 2.0297 | 3.325 | 25.188 | 0 | 0 | 1169 | 54.571 | 1 |
| `races_warm3` | 162556 | 6 | 5 | 2.0301 | 3.340 | 45.104 | 1 | 0 | 1142 | 52.716 | 1 |

## Per race: start, restarts, hitches and memory, warm runs, exported release build

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 | 0.000 | yes | 31181 | 3.320 | 39.155 | 1 | 0 | 39.155 | 384.7 | 566 | 3519 |
| `races_warm1` | 2 | 63.370 | yes | 31229 | 3.342 | 10.312 | 0 | 0 | 10.312 | 384.8 | 566 | 3521 |
| `races_warm1` | 3 | 126.738 | yes | 31320 | 3.310 | 10.134 | 0 | 0 | 10.134 | 384.8 | 566 | 3519 |
| `races_warm1` | 4 | 190.105 | yes | 31161 | 3.345 | 9.323 | 0 | 0 | 9.323 | 384.8 | 566 | 3521 |
| `races_warm1` | 5 | 253.474 | yes | 31335 | 3.323 | 10.803 | 0 | 0 | 10.803 | 384.8 | 566 | 3519 |
| `races_warm1` | 6 | 316.840 | no | 6952 | 3.134 | 8.329 | 0 | 0 | 8.329 | 384.8 | 566 | 3131 |
| `races_warm2` | 1 | 0.000 | yes | 30823 | 3.379 | 25.188 | 0 | 0 | 25.188 | 384.7 | 566 | 3519 |
| `races_warm2` | 2 | 63.371 | yes | 31204 | 3.317 | 10.186 | 0 | 0 | 10.186 | 384.8 | 566 | 3521 |
| `races_warm2` | 3 | 126.738 | yes | 31313 | 3.281 | 8.220 | 0 | 0 | 8.220 | 384.8 | 566 | 3519 |
| `races_warm2` | 4 | 190.106 | yes | 31017 | 3.417 | 8.037 | 0 | 0 | 8.037 | 384.8 | 566 | 3521 |
| `races_warm2` | 5 | 253.473 | yes | 31285 | 3.275 | 9.950 | 0 | 0 | 9.950 | 384.8 | 566 | 3519 |
| `races_warm2` | 6 | 316.841 | no | 6940 | 3.046 | 8.931 | 0 | 0 | 8.931 | 384.8 | 566 | 3131 |
| `races_warm3` | 1 | 0.000 | yes | 31112 | 3.359 | 45.104 | 1 | 0 | 45.104 | 384.7 | 566 | 3519 |
| `races_warm3` | 2 | 63.370 | yes | 31154 | 3.328 | 10.120 | 0 | 0 | 10.120 | 384.8 | 566 | 3521 |
| `races_warm3` | 3 | 126.737 | yes | 31063 | 3.352 | 9.874 | 0 | 0 | 9.874 | 384.8 | 566 | 3519 |
| `races_warm3` | 4 | 190.104 | yes | 31222 | 3.319 | 9.623 | 0 | 0 | 9.623 | 384.8 | 566 | 3521 |
| `races_warm3` | 5 | 253.472 | yes | 31016 | 3.385 | 9.822 | 0 | 0 | 9.822 | 384.8 | 566 | 3519 |
| `races_warm3` | 6 | 316.839 | no | 6989 | 3.068 | 8.759 | 0 | 0 | 8.759 | 384.8 | 566 | 3131 |

## Growth from the first to the last complete race, warm runs, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_warm2` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_warm3` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Race runs, whole run, cold run, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 162507 | 6 | 5 | 2.0307 | 3.341 | 33.285 | 1 | 0 | 1146 | 54.112 | 1 |

## Per race: start, restarts, hitches and memory, cold run, exported release build

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | 31021 | 3.352 | 33.285 | 1 | 0 | 33.285 | 384.7 | 566 | 3519 |
| `races_cold1` | 2 | 63.370 | yes | 31075 | 3.329 | 10.149 | 0 | 0 | 10.149 | 384.8 | 566 | 3521 |
| `races_cold1` | 3 | 126.736 | yes | 31222 | 3.345 | 8.397 | 0 | 0 | 8.397 | 384.8 | 566 | 3519 |
| `races_cold1` | 4 | 190.104 | yes | 31199 | 3.326 | 8.904 | 0 | 0 | 8.904 | 384.8 | 566 | 3521 |
| `races_cold1` | 5 | 253.471 | yes | 31055 | 3.374 | 9.845 | 0 | 0 | 9.845 | 384.8 | 566 | 3519 |
| `races_cold1` | 6 | 316.838 | no | 6935 | 3.158 | 9.718 | 0 | 0 | 9.718 | 384.8 | 566 | 3131 |

## Growth from the first to the last complete race, cold run, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 | yes | 27613 | 172,662,323 | 172,659,879 | 0 | 33.724 | 566 | 3520 |
| `races_debug_warm1` | 2 | yes | 27772 | 172,677,619 | 172,673,603 | 13,724 | 11.764 | 566 | 3521 |
| `races_debug_warm1` | 3 | yes | 28035 | 172,677,151 | 172,674,287 | 14,408 | 10.452 | 566 | 3519 |
| `races_debug_warm1` | 4 | yes | 28074 | 172,679,011 | 172,674,995 | 15,116 | 10.896 | 566 | 3521 |
| `races_debug_warm1` | 5 | yes | 28151 | 172,678,519 | 172,675,655 | 15,776 | 10.947 | 566 | 3519 |
| `races_debug_warm1` | 6 | no | 6385 | 172,418,743 | 172,418,567 | -241,312 | 10.892 | 566 | 3131 |
| `races_debug_warm2` | 1 | yes | 28088 | 172,662,323 | 172,659,879 | 0 | 32.776 | 566 | 3519 |
| `races_debug_warm2` | 2 | yes | 27988 | 172,677,619 | 172,673,603 | 13,724 | 11.386 | 566 | 3521 |
| `races_debug_warm2` | 3 | yes | 28003 | 172,677,151 | 172,674,287 | 14,408 | 11.105 | 566 | 3519 |
| `races_debug_warm2` | 4 | yes | 28078 | 172,679,011 | 172,674,995 | 15,116 | 10.879 | 566 | 3521 |
| `races_debug_warm2` | 5 | yes | 27937 | 172,678,519 | 172,675,655 | 15,776 | 11.043 | 566 | 3519 |
| `races_debug_warm2` | 6 | no | 6477 | 172,418,743 | 172,418,567 | -241,312 | 11.874 | 566 | 3131 |
| `races_debug_warm3` | 1 | yes | 27923 | 172,662,323 | 172,659,879 | 0 | 30.721 | 566 | 3520 |
| `races_debug_warm3` | 2 | yes | 28067 | 172,677,619 | 172,673,603 | 13,724 | 10.546 | 566 | 3521 |
| `races_debug_warm3` | 3 | yes | 28006 | 172,677,151 | 172,674,287 | 14,408 | 10.820 | 566 | 3519 |
| `races_debug_warm3` | 4 | yes | 28071 | 172,679,011 | 172,674,995 | 15,116 | 10.668 | 566 | 3521 |
| `races_debug_warm3` | 5 | yes | 28093 | 172,678,519 | 172,675,655 | 15,776 | 10.981 | 566 | 3519 |
| `races_debug_warm3` | 6 | no | 6375 | 172,418,743 | 172,418,567 | -241,312 | 10.082 | 566 | 3131 |

## Growth from the first to the last complete race, warm runs, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm2` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm3` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

## Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 27959 | 172,662,323 | 172,659,879 | 0 | 32.098 | 566 | 3520 |
| `races_debug_cold1` | 2 | yes | 27918 | 172,677,619 | 172,673,603 | 13,724 | 10.048 | 566 | 3521 |
| `races_debug_cold1` | 3 | yes | 27974 | 172,677,151 | 172,674,287 | 14,408 | 9.342 | 566 | 3519 |
| `races_debug_cold1` | 4 | yes | 27966 | 172,679,011 | 172,674,995 | 15,116 | 9.949 | 566 | 3521 |
| `races_debug_cold1` | 5 | yes | 28218 | 172,678,519 | 172,675,655 | 15,776 | 9.981 | 566 | 3519 |
| `races_debug_cold1` | 6 | no | 6508 | 172,418,743 | 172,418,567 | -241,312 | 9.242 | 566 | 3131 |

## Growth from the first to the last complete race, cold run, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |

## Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_cold1` | release | 1 | 0 | 33.285 | 1 | yes |
| `races_warm1` | release | 1 | 0 | 39.155 | 1 | yes |
| `races_warm3` | release | 1 | 0 | 45.104 | 1 | yes |
| `races_debug_warm1` | debug | 1 | 0 | 33.724 | 1 | yes |
| `races_d2_warm3` | release | 1 | 0 | 34.962 | 1 | yes |

## The moving-hazard check of the instrument (KI-062), split by build (KI-063)

| Build, simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| debug build, simulation on, 1 | 4 | 0.000000–0.000006 | yes |
| release build, simulation off (kinematic stand-in) | 8 | 0.000000–0.000012 | yes |
| release build, simulation on, 0 | 76 | 0.000000–0.000014 | yes |
| release build, simulation on, 1 | 8 | 0.000001–0.000007 | yes |

## The simulation inside rendered frames (R11 b), warm runs, exported release build

| Run | Ticks timed | Frames | Mean per tick, us | 99th percentile per tick, us | Longest tick, us | Mean per drawn frame, us |
|---|---|---|---|---|---|---|
| `layers_7_simulation_warm1` | 1200 | 14100 | 200.75 | 393 | 921 | 17.085 |
| `layers_7_simulation_warm2` | 1200 | 14555 | 204.16 | 421 | 921 | 16.832 |
| `layers_7_simulation_warm3` | 1200 | 14426 | 202.81 | 410 | 644 | 16.870 |
| `baseline_warm1` | 1200 | 9266 | 202.34 | 402 | 919 | 26.204 |
| `baseline_warm2` | 1200 | 9373 | 202.84 | 388 | 869 | 25.969 |
| `baseline_warm3` | 1200 | 9426 | 200.79 | 427 | 1091 | 25.563 |
| p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians) | – | – | – | +0.077 ms | – | – |

## Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)

| Line | Workload | Racers | Rate | Steps per run: Phase 01 / entry 3 | Phase 01 log (`01-race-simulation`): median (min–max) | Entry 3: median (min–max) | Entry 3 median as a share of the tick interval |
|---|---|---|---|---|---|---|---|
| `STEP_COST` | `solo_scripted` | 1 | 60 | 3615 / 3615 | 20.97 us (18.44–21.57) | 20.70 us (19.15–21.86) | 0.12 % |
| `STEP_COST` | `four_scripted` | 4 | 60 | 3615 / 3615 | 71.09 us (67.84–73.24) | 81.18 us (77.56–86.51) | 0.49 % |
| `STEP_COST` | `four_no_input` | 4 | 60 | 3935 / 3935 | 65.51 us (61.05–73.11) | 69.43 us (68.33–71.68) | 0.42 % |
| `STEP_COST` | `solo_scripted` | 1 | 120 | 7230 / 7230 | 21.24 us (20.56–21.68) | 20.98 us (19.86–21.26) | 0.25 % |
| `STEP_COST` | `four_scripted` | 4 | 120 | 7230 / 7230 | 68.54 us (67.31–69.51) | 82.26 us (80.00–83.50) | 0.99 % |
| `STEP_COST` | `four_no_input` | 4 | 120 | 7867 / 7867 | 69.12 us (67.47–70.60) | 70.11 us (69.24–71.03) | 0.84 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 60 | snapshot bytes 282 / 448 | 698 us (p95 835, max 1039) | 722 us (p95 979, max 1288), wrong replays 0 | 0.14 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 60 | snapshot bytes 969 / 1633 | 2320 us (p95 2845, max 4302) | 2776 us (p95 3835, max 4939), wrong replays 0 | 0.56 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `solo_scripted` | 1 | 120 | snapshot bytes 282 / 448 | 700 us (p95 830, max 1073) | 713 us (p95 1103, max 2300), wrong replays 0 | 0.29 % of one tick per replayed tick |
| `REPLAY_COST` (restore and 30 ticks) | `four_scripted` | 4 | 120 | snapshot bytes 969 / 1633 | 2343 us (p95 2755, max 4291) | 2744 us (p95 4201, max 6751), wrong replays 0 | 1.10 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 60 | – / 3622 | – (no such workload in Phase 01) | 39.26 us (37.61–42.24) | 0.24 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 60 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1260 us (p95 2799, max 3251), wrong replays 0 | 0.25 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 60 | – / 3622 | – (no such workload in Phase 01) | 156.65 us (147.92–161.65) | 0.94 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 60 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5305 us (p95 11337, max 12833), wrong replays 0 | 1.06 % of one tick per replayed tick |
| `STEP_COST` | `solo_flow` | 1 | 120 | – / 7243 | – (no such workload in Phase 01) | 39.24 us (38.12–43.47) | 0.47 % |
| `REPLAY_COST` (restore and 30 ticks) | `solo_flow` | 1 | 120 | snapshot bytes – / 448 | – (no such workload in Phase 01) | 1155 us (p95 2734, max 3457), wrong replays 0 | 0.46 % of one tick per replayed tick |
| `STEP_COST` | `four_flow` | 4 | 120 | – / 7243 | – (no such workload in Phase 01) | 161.95 us (157.04–163.55) | 1.94 % |
| `REPLAY_COST` (restore and 30 ticks) | `four_flow` | 4 | 120 | snapshot bytes – / 1633 | – (no such workload in Phase 01) | 5877 us (p95 11720, max 13483), wrong replays 0 | 2.35 % of one tick per replayed tick |

## Entry 3 against entry 2, both exported release builds, warm runs (medians)

| Configuration: entry 3 / entry 2 | p99 ms: entry 2 | p99 ms: entry 3 | Difference | Frame mean ms: entry 2 | Frame mean ms: entry 3 | Difference | Render GPU ms: entry 2 | Render GPU ms: entry 3 | Difference |
|---|---|---|---|---|---|---|---|---|---|
| `baseline` / `baseline` | 2.562 | 3.475 | +0.913 | 1.6300 | 2.1339 | +0.5039 | 0.8864 | 0.8864 | +0.0000 |
| `p01_composition` / `baseline` | 2.562 | 2.613 | +0.051 | 1.6300 | 1.6469 | +0.0169 | 0.8864 | 0.8926 | +0.0062 |
| `layers_1_track` / `layers_1_track` | 1.281 | 1.277 | -0.004 | 0.8428 | 0.8525 | +0.0097 | 0.6107 | 0.6161 | +0.0054 |
| `layers_2_facades` / `layers_2_facades` | 1.539 | 1.534 | -0.005 | 1.0291 | 1.0332 | +0.0041 | 0.8049 | 0.8112 | +0.0063 |
| `layers_3_crowd` / `layers_3_crowd` | 1.555 | 1.562 | +0.007 | 1.0421 | 1.0485 | +0.0064 | 0.8136 | 0.8198 | +0.0062 |
| `layers_4_skyline` / `layers_4_skyline` | 1.573 | 1.598 | +0.025 | 1.0761 | 1.0905 | +0.0144 | 0.8481 | 0.8540 | +0.0059 |
| `layers_5_train` / `layers_5_train` | 1.600 | 1.692 | +0.092 | 1.1197 | 1.1316 | +0.0119 | 0.8530 | 0.8577 | +0.0047 |
| `layers_6_racers` / `layers_6_racers` | 1.998 | 1.961 | -0.037 | 1.3543 | 1.3744 | +0.0201 | 0.8890 | 0.8963 | +0.0073 |
| `layers_7_simulation` / `layers_7_simulation` | 2.000 | 2.038 | +0.038 | 1.3637 | 1.3864 | +0.0227 | 0.8894 | 0.8994 | +0.0100 |
| `layers_8_hud` / `layers_8_hud` | 2.431 | 2.504 | +0.073 | 1.5084 | 1.5322 | +0.0238 | 0.8886 | 0.8948 | +0.0062 |
| `layers_9_fx` / `baseline` | 2.562 | 2.675 | +0.113 | 1.6300 | 1.6564 | +0.0264 | 0.8864 | 0.9009 | +0.0145 |
| `quality_medium` / `quality_medium` | 2.323 | 3.143 | +0.820 | 1.4232 | 1.8981 | +0.4749 | 0.5977 | 0.6037 | +0.0060 |
| `quality_low` / `quality_low` | 2.152 | 2.947 | +0.795 | 1.3020 | 1.7644 | +0.4624 | 0.3801 | 0.4551 | +0.0750 |
| `res_720p` / `res_720p` | 2.546 | 3.404 | +0.858 | 1.6216 | 2.1179 | +0.4963 | 0.5194 | 0.5963 | +0.0769 |
| `density_0p5_scale1` / `density_0p5_scale1` | 2.545 | 3.361 | +0.816 | 1.6263 | 2.1100 | +0.4837 | 0.8773 | 0.8724 | -0.0049 |
| `density_2_scale1` / `density_2_scale1` | 2.553 | 3.336 | +0.783 | 1.6276 | 2.1199 | +0.4923 | 0.9187 | 0.9199 | +0.0012 |
| `density_4_scale1` / `density_4_scale1` | 2.575 | 4.041 | +1.466 | 1.6374 | 2.1968 | +0.5594 | 0.9563 | 0.9584 | +0.0021 |
| `density_0p5_scale2` / `density_0p5_scale2` | 3.897 | 3.984 | +0.087 | 3.1422 | 3.1952 | +0.0530 | 2.6836 | 2.7435 | +0.0599 |
| `density_1_scale2` / `density_1_scale2` | 3.942 | 4.002 | +0.060 | 3.1973 | 3.2298 | +0.0325 | 2.7282 | 2.7763 | +0.0481 |
| `density_2_scale2` / `density_2_scale2` | 3.983 | 4.096 | +0.113 | 3.2554 | 3.3202 | +0.0648 | 2.7824 | 2.8560 | +0.0736 |
| `density_4_scale2` / `density_4_scale2` | 4.082 | 4.202 | +0.120 | 3.3356 | 3.3886 | +0.0530 | 2.8574 | 2.9202 | +0.0628 |

## Entry 3 against entry 2, every compared quantity, warm runs, exported release builds

| Configuration: entry 3 / entry 2 | Quantity | Entry 2 | Entry 3 | Entry 3 minus entry 2 (medians) |
|---|---|---|---|---|
| `baseline` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 3.475 (3.398–3.546) | +0.913 |
| `baseline` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 2.1339 (2.1220–2.1587) | +0.5039 |
| `baseline` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8864 (0.8831–0.8878) | +0.0000 |
| `baseline` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 247.33 (242.62–263.51) | -99.45 |
| `baseline` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.5228 (0.5219–0.5311) | +0.0591 |
| `baseline` / `baseline` | Draw calls | 264 (264–264) | 278 (278–278) | +14 |
| `baseline` / `baseline` | Primitives | 60582 (60582–60582) | 62590 (62590–62590) | +2008 |
| `baseline` / `baseline` | Objects in frame | 343 (343–343) | 404 (404–404) | +61 |
| `baseline` / `baseline` | Nodes | 482 (482–482) | 566 (566–566) | +84 |
| `baseline` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 385.2 (385.2–385.2) | +9.3 |
| `p01_composition` / `baseline` | p99 ms | 2.562 (2.497–2.599) | 2.613 (2.596–2.626) | +0.051 |
| `p01_composition` / `baseline` | Frame mean ms | 1.6300 (1.6100–1.6350) | 1.6469 (1.6458–1.6671) | +0.0169 |
| `p01_composition` / `baseline` | Render GPU ms | 0.8864 (0.8816–0.8898) | 0.8926 (0.8896–0.8939) | +0.0062 |
| `p01_composition` / `baseline` | 1 % low FPS | 346.78 (333.56–365.10) | 352.84 (337.95–356.89) | +6.06 |
| `p01_composition` / `baseline` | Render CPU ms | 0.4637 (0.4583–0.4667) | 0.4683 (0.4654–0.4725) | +0.0046 |
| `p01_composition` / `baseline` | Draw calls | 264 (264–264) | 265 (265–265) | +1 |
| `p01_composition` / `baseline` | Primitives | 60582 (60582–60582) | 60604 (60604–60604) | +22 |
| `p01_composition` / `baseline` | Objects in frame | 343 (343–343) | 344 (344–344) | +1 |
| `p01_composition` / `baseline` | Nodes | 482 (482–482) | 517 (517–517) | +35 |
| `p01_composition` / `baseline` | Video memory MiB | 375.9 (375.9–375.9) | 376.0 (376.0–376.0) | +0.1 |
