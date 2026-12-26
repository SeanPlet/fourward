# Tables of task 02-phase02-performance-fix1-1 (the second repair campaign, R21, of entry 3)

Written by `check_runs.gd` from the 92 result files of `bench2/` (exported release build
`builds/perf_phase02_fix2/perf_phase02_fix2.exe`; the 12 runs of rule R19 among them) and the 4 of
`bench2_debug/` (exported debug build
`builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe`, the labelled memory source), the warm result
files of entry 2 in `../01-performance-baseline/bench/`, `step_cost2.log` of this folder and the
`step_cost.log` of Phase 01. Those of the first repair campaign stay in `tables.md`. Do not
edit by hand. Each warm cell is `median (min–max)` of the warm runs of one configuration (nearest
rank, so a measured value); cold runs stand in tables of their own; the only numbers of the editor
binary are those of the table labelled "headless editor binary". MiB = bytes / 1048576. The
unreserved share in force is 4.165 ms (rules R3 and R6).

## Hardware and configuration (the same record in all 96 result files)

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

## The metric list of 09: `baseline`, warm runs, exported release build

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

## FLOW events per racer and the end of the simulation, `baseline` and the race runs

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
| `density_0p5_scale1` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `races` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_debug` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `races_d0p5` | `stress_flow` | 4 | 19800 | 1 | `1a1bcb1655b9c436` |
| `d4_p01_composition` | `stress_representative` | 4 | 1500 | 1 | `0df40f960ff48989` |
| `d4_layers_9_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |
| `d4_layers_10_flow_fx` | `stress_flow` | 4 | 1500 | 1 | `6269d44a609a07bb` |

## The FLOW effects at their caps (all 48 runs with the FLOW effects on, both builds)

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
| `density_0p5_scale1` | 4 | WASAPI | 8 | 4 | 15 | 0 |
| `races` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_debug` | 4 | WASAPI | 8 | 5 | 232 | 0 |
| `races_d0p5` | 4 | WASAPI | 8 | 5 | 232 | 0 |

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

## Layer by layer, warm runs, exported release build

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

## What each step adds (differences of the medians above), exported release build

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

## The cost of the reserved items (R6), exported release build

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

## Quality profiles, warm runs, exported release build

| Profile | Configuration | Warm runs | Frame mean ms | Median ms | p95 ms | p99 ms | Against 4.165 ms | Max ms | 1 % low FPS | Hitches over 33 ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `high` | `baseline` | 3 | 2.0217 (2.0196–2.0465) | 1.961 (1.953–1.969) | 2.763 (2.741–2.824) | 3.193 (3.100–3.294) | inside (0.972 ms to spare) | 5.224 (5.067–8.307) | 278.24 (259.96–285.00) | 0 (0–0) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 278 (278–278) | 62590 (62590–62590) | 385.2 (385.2–385.2) |
| `medium` | `quality_medium` | 3 | 1.8038 (1.7999–1.8044) | 1.734 (1.732–1.741) | 2.496 (2.495–2.528) | 2.959 (2.884–3.002) | inside (1.206 ms to spare) | 5.518 (4.903–5.675) | 295.15 (284.72–304.35) | 0 (0–0) | 0.4276 (0.4242–0.4283) | 0.6050 (0.6022–0.6061) | 239 (239–239) | 46722 (46722–46724) | 253.4 (253.4–253.4) |
| `low` (the labelled proxy for the lower-spec target, on the reference PC) | `quality_low` | 3 | 1.6691 (1.6646–1.6748) | 1.615 (1.606–1.617) | 2.332 (2.330–2.353) | 2.728 (2.668–2.730) | inside (1.437 ms to spare) | 4.909 (4.698–5.065) | 325.44 (320.94–336.71) | 0 (0–0) | 0.3765 (0.3749–0.3798) | 0.4415 (0.4402–0.4424) | 213 (213–213) | 37935 (37935–37935) | 153.3 (153.3–153.3) |

## 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build

| Root viewport and render scale | 3D pixels | Configuration | Warm runs | Frame mean ms | p99 ms | 1 % low FPS | Render CPU ms | Render GPU ms | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|
| 1280x720, render scale 1.0 | 1280x720 = 921,600 | `res_720p` | 3 | 2.0068 (1.9736–2.0274) | 3.163 (3.083–3.259) | 285.52 (260.13–290.42) | 0.5084 (0.5009–0.5150) | 0.5732 (0.5728–0.5770) | 246.2 (246.2–246.2) |
| 1920x1080, render scale 1.0 | 1920x1080 = 2,073,600 | `baseline` | 3 | 2.0217 (2.0196–2.0465) | 3.193 (3.100–3.294) | 278.24 (259.96–285.00) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 385.2 (385.2–385.2) |
| 1920x1080, render scale 2.0 (GPU-load proxy, not lower-spec hardware) | 3840x2160 = 8,294,400 | `density_1_scale2` | 3 | 3.3403 (3.3391–3.3758) | 4.221 (4.184–4.222) | 224.45 (224.38–230.70) | 0.5329 (0.5295–0.5345) | 2.8333 (2.8290–2.8533) | 1137.1 (1137.1–1137.1) |

## Density sweep (R7): median warm p99, exported release build

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.249 (3.239–3.260) | 4.094 (4.073–4.127) | **yes** |
| 1 | 3.193 (3.100–3.294) | 4.221 (4.184–4.222) | no |

## Density sweep at render scale 1.0, warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale1` | 3.249 (3.239–3.260) | inside (0.916 ms to spare) | 2.0690 (2.0592–2.0771) | 0.5294 (0.5254–0.5309) | 0.8757 (0.8745–0.8765) | 278 (278–278) | 53277 (53275–53277) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |
| 1 | `baseline` | 3.193 (3.100–3.294) | inside (0.972 ms to spare) | 2.0217 (2.0196–2.0465) | 0.5164 (0.5141–0.5277) | 0.8911 (0.8873–0.8930) | 278 (278–278) | 62590 (62590–62590) | 404 (404–404) | 566 (566–566) | 385.2 (385.2–385.2) |

## Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build

| Density | Configuration | p99 ms | Against 4.165 ms | Frame mean ms | Render CPU ms | Render GPU ms | Draw calls | Primitives | Objects in frame | Nodes | Video memory MiB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0.5 | `density_0p5_scale2` | 4.094 (4.073–4.127) | inside (0.071 ms to spare) | 3.2759 (3.2496–3.2836) | 0.5336 (0.5295–0.5358) | 2.7747 (2.7545–2.7853) | 278 (278–278) | 53276 (53275–53277) | 404 (404–404) | 566 (566–566) | 1137.1 (1137.1–1137.1) |
| 1 | `density_1_scale2` | 4.221 (4.184–4.222) | **exceeds by 0.056 ms** | 3.3403 (3.3391–3.3758) | 0.5329 (0.5295–0.5345) | 2.8333 (2.8290–2.8533) | 278 (278–278) | 62590 (62588–62591) | 404 (404–404) | 566 (566–566) | 1137.1 (1137.1–1137.1) |

## Cold runs, separately, exported release build (one per configuration, before its warm runs)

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

## R19 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4 (not run in this campaign: R7 ended the sweeps at density 1, so the table has no row)

| Run | Limit | Limit value | Value | FLOW race with its FLOW panel fed (`d4_layers_9_fx` − `d4_p01_composition`) | FLOW effects (`d4_layers_10_flow_fx` − `d4_layers_9_fx`) | Cues (`density_4_scale1` − `d4_layers_10_flow_fx`) | HUD growth (R9 item 5) | Additions at density 4 | Value − additions | Accounted for |
|---|---|---|---|---|---|---|---|---|---|---|

## What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build

| Item | Medians compared at density 1 | Medians compared at density 4 | Primitives: density 1 / density 4 | Objects in frame: density 1 / density 4 | Draw calls: density 1 / density 4 | Highest draw calls: density 1 / density 4 | Highest primitives: density 1 / density 4 | p99 ms: density 1 / density 4 | Frame mean ms: density 1 / density 4 |
|---|---|---|---|---|---|---|---|---|---|
| The FLOW race with its FLOW panel fed | `layers_9_fx` − `p01_composition` | `d4_layers_9_fx` − `d4_p01_composition` | -17 / +240 | +13 / +14 | +2 / +2 | +3 / +2 | +38 / +256 | +0.032 / +0.184 | +0.0091 / +0.0174 |
| The FLOW effects | `layers_10_flow_fx` − `layers_9_fx` | `d4_layers_10_flow_fx` − `d4_layers_9_fx` | +2003 / +2018 | +47 / +46 | +11 / +12 | +23 / +19 | +2490 / +2352 | +0.381 / +0.266 | +0.3333 / +0.2839 |
| The cues | `baseline` − `layers_10_flow_fx` | `density_4_scale1` − `d4_layers_10_flow_fx` | +0 / not run | +0 / not run | +0 / not run | +0 / not run | +0 / not run | +0.094 / not run | +0.0162 / not run |
| All Phase 02 items of the FLOW corridor | `baseline` − `p01_composition` | `density_4_scale1` − `d4_p01_composition` | +1986 / not run | +60 / not run | +13 / not run | +26 / not run | +2528 / not run | +0.507 / not run | +0.3586 / not run |
| The Phase 01 composition from entry 2 to entry 3 | `p01_composition` − entry 2 `baseline` | `d4_p01_composition` − entry 2 `density_4_scale1` | +22 / +22 | +1 / +1 | +1 / +1 | +1 / +1 | +22 / +22 | +0.124 / +0.085 | +0.0331 / +0.0555 |

## The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds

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

## The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 0.5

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

## Runs against the budget files (the tool's own verdict), exported release build

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.video_bytes.max`, `nodes.count.max` |
| `d4_p01_composition` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.primitives.max`, `render_counts.objects.mean`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 0 | `render_counts.draw_calls.mean`, `render_counts.draw_calls.max`, `render_counts.objects.mean`, `composition.distinct_materials`, `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max`, `nodes.count.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |
| `baseline` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 | `phase02_additions.flow_effects.distinct_materials`, `phase02_additions.total.distinct_materials` |
| `density_0p5_scale1` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 | `phase02_additions.flow_effects.distinct_materials`, `phase02_additions.total.distinct_materials` |
| `density_0p5_scale2` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 | `phase02_additions.flow_effects.distinct_materials`, `phase02_additions.total.distinct_materials` |
| `races` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 | `phase02_additions.flow_effects.distinct_materials`, `phase02_additions.total.distinct_materials` |
| `races_d0p5` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 | `phase02_additions.flow_effects.distinct_materials`, `phase02_additions.total.distinct_materials` |

## Race runs, whole run, warm runs, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_warm1` | 170699 | 6 | 5 | 1.9332 | 3.149 | 55.268 | 1 | 1 | 1133 | 54.508 | 1 |
| `races_warm2` | 170214 | 6 | 5 | 1.9387 | 3.155 | 24.599 | 0 | 0 | 1153 | 52.784 | 1 |
| `races_warm3` | 171810 | 6 | 5 | 1.9207 | 3.131 | 43.033 | 1 | 0 | 1151 | 52.109 | 1 |

## Per race: start, restarts, hitches and memory, warm runs, exported release build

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

## Growth from the first to the last complete race, warm runs, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_warm1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_warm2` | 1 and 5 | 0 / 0 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_warm3` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Race runs, whole run, cold run, exported release build

| Run | Frames | Races noted | Complete races | Frame mean ms | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Scene ready ms | Start-up first frame ms | Ticks stepped after the interval |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 170861 | 6 | 5 | 1.9314 | 3.130 | 31.389 | 0 | 0 | 1150 | 53.455 | 1 |

## Per race: start, restarts, hitches and memory, cold run, exported release build

| Run | Race | Begun at s | Complete | Frames | p99 ms | Max ms | Hitches over 33 ms | Hitches over 50 ms | Longest frame in its first 1.0 s, ms | Video memory: largest snapshot, MiB | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 | 0.000 | yes | 32787 | 3.101 | 31.389 | 0 | 0 | 31.389 | 384.7 | 566 | 3519 |
| `races_cold1` | 2 | 63.370 | yes | 32705 | 3.204 | 10.155 | 0 | 0 | 10.155 | 384.8 | 566 | 3521 |
| `races_cold1` | 3 | 126.737 | yes | 32813 | 3.121 | 8.776 | 0 | 0 | 8.776 | 384.8 | 566 | 3519 |
| `races_cold1` | 4 | 190.105 | yes | 32666 | 3.154 | 10.388 | 0 | 0 | 10.388 | 384.8 | 566 | 3521 |
| `races_cold1` | 5 | 253.472 | yes | 32836 | 3.116 | 10.024 | 0 | 0 | 10.024 | 384.8 | 566 | 3519 |
| `races_cold1` | 6 | 316.840 | no | 7054 | 2.937 | 10.687 | 0 | 0 | 10.687 | 384.8 | 566 | 3131 |

## Growth from the first to the last complete race, cold run, exported release build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_cold1` | 1 and 5 | 0 / 0 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)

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

## Growth from the first to the last complete race, warm runs, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_warm1` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm2` | 1 and 5 | 16,028 / 15,608 | inside | 0 / 0 | -1 / 0 | 131,072 / 131,072 | yes |
| `races_debug_warm3` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)

| Run | Race | Complete | Frames | Static memory: largest snapshot, bytes | Static memory: last snapshot, bytes | Growth of the last snapshot from race 1, bytes | Longest frame in its first 1.0 s, ms | Nodes: largest snapshot | Objects: largest snapshot |
|---|---|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 | yes | 30137 | 172,736,716 | 172,734,272 | 0 | 22.582 | 566 | 3519 |
| `races_debug_cold1` | 2 | yes | 30543 | 172,752,012 | 172,747,996 | 13,724 | 11.205 | 566 | 3521 |
| `races_debug_cold1` | 3 | yes | 30326 | 172,751,544 | 172,748,680 | 14,408 | 9.298 | 566 | 3519 |
| `races_debug_cold1` | 4 | yes | 29351 | 172,753,404 | 172,749,388 | 15,116 | 11.036 | 566 | 3521 |
| `races_debug_cold1` | 5 | yes | 29857 | 172,752,912 | 172,750,048 | 15,776 | 11.031 | 566 | 3519 |
| `races_debug_cold1` | 6 | no | 6575 | 172,493,136 | 172,492,960 | -241,312 | 11.273 | 566 | 3131 |

## Growth from the first to the last complete race, cold run, exported debug build

| Run | First and last complete race | Static memory growth: largest / last snapshot, bytes | Against 4 MiB (4,194,304 bytes) | Node growth: largest / last snapshot | Object growth: largest / last snapshot | Video memory growth: largest / last snapshot, bytes | Recorder inside its reserve |
|---|---|---|---|---|---|---|---|
| `races_debug_cold1` | 1 and 5 | 16,196 / 15,776 | inside | 0 / 0 | 0 / 0 | 131,072 / 131,072 | yes |

## Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)

| Run | Build | Frames over 33 ms | Frames over 50 ms | Longest frame ms | Race of the longest frame | Inside the first 1.0 s of that race |
|---|---|---|---|---|---|---|
| `races_warm1` | release | 1 | 1 | 55.268 | 1 | yes |
| `races_warm3` | release | 1 | 0 | 43.033 | 1 | yes |
| `races_debug_warm2` | debug | 1 | 0 | 36.427 | 1 | yes |
| `races_debug_warm3` | debug | 1 | 1 | 55.512 | 1 | yes |
| `races_d0p5_warm1` | release | 1 | 0 | 39.070 | 1 | yes |
| `races_d0p5_warm2` | release | 2 | 0 | 46.200 | 3 | no |

## The moving-hazard check of the instrument (KI-062), split by build (KI-063)

| Build, simulation and ticks stepped after the measured interval | Runs | `simulation.hazard_visual_error_m`: min–max | Within 0.001 m |
|---|---|---|---|
| debug build, simulation on, 1 | 4 | 0.000002–0.000007 | yes |
| release build, simulation off (kinematic stand-in) | 8 | 0.000001–0.000015 | yes |
| release build, simulation on, 0 | 59 | 0.000000–0.000015 | yes |
| release build, simulation on, 1 | 8 | 0.000002–0.000007 | yes |
| release build, simulation on, 2 | 1 | 0.000005–0.000005 | yes |

## The simulation inside rendered frames (R11 b), warm runs, exported release build

| Run | Ticks timed | Frames | Mean per tick, us | 99th percentile per tick, us | Longest tick, us | Mean per drawn frame, us |
|---|---|---|---|---|---|---|
| `layers_7_simulation_warm1` | 1200 | 14522 | 205.44 | 434 | 902 | 16.976 |
| `layers_7_simulation_warm2` | 1200 | 14563 | 202.13 | 385 | 632 | 16.656 |
| `layers_7_simulation_warm3` | 1200 | 14515 | 203.32 | 388 | 950 | 16.809 |
| `baseline_warm1` | 1200 | 9904 | 202.17 | 408 | 926 | 24.496 |
| `baseline_warm2` | 1200 | 9893 | 204.11 | 391 | 926 | 24.758 |
| `baseline_warm3` | 1200 | 9773 | 204.06 | 466 | 922 | 25.056 |
| p99 frame time: `layers_7_simulation` − `layers_6_racers` (medians) | – | – | – | +0.143 ms | – | – |

## Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)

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

## Entry 3 against entry 2, both exported release builds, warm runs (medians)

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

## Entry 3 against entry 2, every compared quantity, warm runs, exported release builds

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
