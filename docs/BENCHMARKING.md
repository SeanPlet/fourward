# Benchmarking

_Written by task `00-benchmark-harness` on 2026-12-22. It is the repeatable procedure for performance evidence:
what the benchmark harness is, how a run is started, what every number means and where results are kept._

**Status.** The instrument exists and is tested. Since this document was written it has been used for the
renderer comparison (`docs/RENDERER_DECISION.md`) and for the Phase 00 baseline of the greybox corridor
(`docs/PERFORMANCE_REPORT.md` entry 1 and `docs/PERFORMANCE_BUDGETS.md`, task `00-performance-baseline`,
2026-12-23), which also exercised the procedure for exported builds and corrected section 12. Every number
quoted in this document comes from smoke runs of the instrument on the editor build (debug) and is named as
such, unless its sentence names another source; none of them says that the game meets a target.

_Updated by task `01-playable-race-loop` on 2026-12-24: the benchmark scene has a second way to start, through
the boot scene with the user argument `--run=benchmark` (TD-036). Sections 2 and 12 describe it. It is verified
on the editor binary only; in an exported build it is **not verified** and the `override.cfg` step of section
12 stays the only verified way there until task `01-input-latency-tick-rate` has recorded the result (KI-026).
The interface of section 2, the formulas, the result file and every stored result are unchanged._

_Updated by task `02-phase02-performance` on 2026-12-26 (additions only): the FLOW layers of the stress corridor,
the switches `--flow-fx` and `--audio` (section 2), the preset `stress_flow` with its FLOW race, the new record
keys, the reserved storage of the recorder (KI-061) and the order of the hazard check (KI-062) are in section
16.13. Every earlier argument, preset and metric keeps its meaning; the default greybox composition keeps its
hash `d95c160cd165...`. Measured use: `docs/PERFORMANCE_REPORT.md` entry 3._

Short names: **MASTER** is `MASTER_PROMPT.md`; **01**, **05**, **09** and **13** are documents of
`Fourward_Development_Pack_V5_3/`; **the plan** is `docs/plans/PHASE_00.md`; **TD-nnn** and **A-nnn** are
entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry of `development/autonomy/DECISIONS.md`; **the log** is
`development/autonomy/evidence/00-benchmark-harness/COMMANDS.md`.

## 1. Purpose

Gate criterion of Phase 00 (05): "repeatable benchmark plan and profiling setup". 09 asks for a reproducible
greybox corridor (track, facade, crowd, skyline, moving hazard, four placeholder racers, typical effects), for
cold and warm runs reported apart, for a documented calculation of the 1 % lows and for a fixed list of
metrics. The harness is that corridor together with the script that produces the metrics:

- scene `res://scenes/benchmark/benchmark.tscn`, code in `scripts/benchmark/`, data in `resources/benchmark/`;
- two tools in `scripts/benchmark/tools/` (comparison, index);
- tests in `tests/benchmark/`, which run headless inside `tools/dev/run_tests`.

The harness is an engineering instrument. It contains no production art, no UI and no gameplay system, and it
changes nothing in `project.godot`.

## 2. Arguments of the benchmark scene

User arguments follow the `--` of the engine command line. The names are fixed (plan section 7.4): tasks
`00-renderer-selection` and `00-performance-baseline` and the later phases rely on them.

| Argument | Values | Default | Effect |
|---|---|---|---|
| `--preset=<name>` | Name of `[a-z0-9_]` whose file `res://resources/benchmark/preset_<name>.tres` exists. Shipped: `representative`, `heavy` | `representative` | Composition preset (section 7) |
| `--layers=<csv>` | Subset of `track,facades,crowd,skyline,train,racers,fx`, each at most once | all seven | Only these layers are built. The base (sun, environment, camera) is always there |
| `--density=<float>` | 0 to 64 | 1.0 | Multiplier on the scenery counts of the preset (facade fronts, overhead structures, banners, tree crowns, spectators, skyline towers), rounded to whole numbers. Nothing else is scaled |
| `--quality=<high\|medium\|low>` | One of the three | `high` | Provisional quality profile, applied at run time (section 6) |
| `--render-scale=<float>` | 0.25 to 2.0 | 1.0 | Sets `Viewport.scaling_3d_scale` of the root viewport. 2.0 renders four times the pixels: the GPU-load proxy |
| `--seed=<int>` | Any integer | 20261222 | Seed of the composition |
| `--warmup=<seconds>` | 0 to 3600 | 5 | Warm-up interval, reported apart (section 3.1) |
| `--duration=<seconds>` | Above 0, at most 3600 | 20 | Measured interval |
| `--run-kind=<cold\|warm>` | `cold` or `warm` | recorded as `unspecified` | A label. The harness clears no cache and cannot check the claim (section 5.3) |
| `--label=<text>` | 1 to 64 characters of `[A-Za-z0-9._-]` | empty | Free label stored in the result |
| `--out=<path>.json` | A path that ends with `.json` and has no `..` | none: no file | Result file. Missing folders are created |
| `--capture=<path>.png` | A path that ends with `.png` and has no `..` | none: no capture | Picture of the root viewport at scenario time 6.0 s (section 3.1) |
| `--raw-samples` | No value | off | Also stores the per-frame samples (section 4) |
| `--simulation=<on\|off>` | `on` or `off` | `on` | Stress corridor only (section 16, since task `01-stress-corridor`): `off` replaces the race on the real simulation by a kinematic stand-in (every racer in its start lane at the race speed); with a greybox preset the argument is refused (`BENCH_ERROR`) |
| `--hud=<on\|off>` | `on` or `off` | `on` | Stress corridor only (section 16): `off` builds no HUD shell; refused with a greybox preset |
| `--flow-fx=<on\|off>` | `on` or `off` | the preset decides: on in `stress_flow`, off in every other preset | Stress corridor only (section 16.13, since task `02-phase02-performance`): `on` builds the FLOW effects of the racers at their caps and feeds the HUD's FLOW feedback (callouts, boost overlay, offscreen markers) and the boost view of the camera; refused with a greybox preset |
| `--audio=<on\|off>` | `on` or `off` | the preset decides: on in `stress_flow`, off in every other preset | Stress corridor only (section 16.13): `on` builds the cues (`AudioManager`, voice cap 8) and plays them on the FLOW events; refused with a greybox preset |

Number limits are inclusive. `--out` and `--capture` accept `res://`, `user://`, relative and absolute paths;
a result stores a path outside `res://` without its folder (section 4).

**The stress corridor (since task `01-stress-corridor`).** Two more shipped presets, `stress_representative`
and `stress_heavy`, select the representative stress corridor of section 16 instead of the greybox corridor of
section 7 (preset field `corridor`). Every argument above keeps its meaning on it; the two switches
`--simulation` and `--hud` apply to it only. Example:
`tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_representative --run-kind=warm --out=<path>.json`.

**Two ways to start the scene** (the second since task `01-playable-race-loop`, TD-036):

1. **By its scene path**, as every command of section 5 does:
   `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 -- <arguments>`. Only the
   editor binary accepts a scene path (section 12).
2. **Through the boot scene with `--run=benchmark`**:
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=benchmark <arguments>`. The
   boot scene is the main scene of the project; it loads the benchmark scene as its child and passes every
   argument except `--run` on, in the order and with the text in which it was given. The benchmark judges
   these arguments as above and prints the same `BENCH_RESULT` or `BENCH_ERROR` line with the same exit code.
   The boot scene itself ends with `BOOT_FAILED` and exit code 1 only for `--run` given twice or a target
   that is not registered (`docs/TESTING_GUIDE.md` section 7).

The argument `--run=benchmark` is consumed by the boot scene and is **not** part of the recorded
configuration: `context.user_args` of a result holds the arguments that the benchmark itself received, so a
result does not say which of the two ways started its run. Both ways run the same scene with the same script.
**Every stored result so far was started by its scene path, or by `override.cfg` in an exported build
(section 12).** The second way is verified as a hand-over on the editor binary (headless and rendered,
section 12); no measurement of a report has used it yet.

**What the scene does by itself.** It sets `Engine.max_fps = 0` and switches VSync off with
`DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)`, builds the corridor, applies the quality
profile and the render scale, measures, writes the JSON, prints one line and quits.

**Output and exit code.**

| Case | Printed | Exit code |
|---|---|---|
| The run finished | Exactly one line that starts with `BENCH_RESULT` | 0 |
| The run finished but is no rendering measurement (headless, or the window drew nothing) | One `BENCH_RESULT valid=false reason="..."` line; every number is printed as `-` | 0 |
| An argument is unknown, repeated, positional or has a refused value; the preset or profile is not a valid resource; the capture cannot be saved in a rendered run; the JSON cannot be written | One line `BENCH_ERROR <reason>` that names every problem found | 1 |

A refused argument ends the run before anything is built, so a typing error cannot start a run with other
conditions than the intended ones. The fields of the `BENCH_RESULT` line, in order: `valid`, (`reason`),
`label`, `preset`, `layers`, `density`, `quality`, `render_scale`, `run_kind`, `renderer` (method/driver),
`viewport`, `frames`, `mean_ms`, `median_ms`, `p95_ms`, `p99_ms`, `max_ms`, `low1_fps`, `hitch33`, `hitch50`,
`cpu_ms`, `gpu_ms`, `draw_calls`, `primitives`, `hash` (first 12 characters), `out`. Example (the log,
section 8):

```
BENCH_RESULT valid=true label=smoke preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14184 mean_ms=1.4101 median_ms=1.377 p95_ms=1.702 p99_ms=1.993 max_ms=3.232 low1_fps=436.27 hitch33=0 hitch50=0 cpu_ms=0.4819 gpu_ms=0.8089 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165 out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json
```

## 3. Formulas

The definitions are those of plan section 7.4. The code is `scripts/benchmark/bench_stats.gd` (pure functions)
and `scripts/benchmark/bench_recorder.gd` (sampling).

### 3.1 Phases of a run

| Phase | Begins | What is recorded |
|---|---|---|
| Start-up | Engine start | `startup.time_to_scene_ready_ms`: `Time.get_ticks_msec()` when the scene is ready (time since the engine started). `startup.composition_build_ms`: the time to build the corridor. The pipeline counters are read once |
| First frame | First process callback; the scenario stands at time 0 | `startup.first_frame_at_ms` and `startup.first_frame_ms`: the time from the first process callback to the second. It belongs to no interval |
| Warm-up | Second process callback. **The scenario clock starts here** | `startup.warmup_frames`, `startup.worst_warmup_frame_ms`, `startup.pipeline_compilations_during_warmup`. No frame of the warm-up enters a statistic |
| Measured interval | First frame at which the warm-up time has passed | One frame-time sample and one render CPU and GPU sample per process frame; one snapshot of the monitors every 0.25 s and one at the end |
| Capture | After the measured interval, only with `--capture` | The scenario is set to scenario time 6.0 s and held, three frames are drawn, the root viewport is saved as PNG |
| End | | JSON written, `BENCH_RESULT` printed, exit |

Consequences that matter when numbers are read:

- A long first frame (compiling what the first view needs) does not shorten the warm-up: the warm-up has its
  full length after it. With `--warmup=0` the measurement starts directly after the first frame.
- The measured interval ends with the first frame at or after the duration, so `measured.seconds` is slightly
  above the duration (20.000239 s in the smoke run).
- The scenario time is the time since the first frame ended. Camera, racers and train are pure functions of it
  (section 7), so every run covers the same path in the same time whatever its frame rate. A 5 s warm-up and
  20 s measured cover 90 m to 450 m of travel at 18 m/s.
- The capture is taken after the measurement and never disturbs it. It shows the same scenario moment in every
  run.

### 3.2 Statistics

A frame time is the difference of `Time.get_ticks_usec()` between two consecutive process callbacks inside the
measured interval, in whole microseconds. `N` is the number of samples, `sorted` the samples in ascending
order (index from 0). Results are stored in milliseconds, rounded to 0.0001 ms (FPS values to 0.01).

| Statistic | Formula | Stored as |
|---|---|---|
| Mean | sum of the samples / `N` | `frame_time_ms.mean` |
| Percentile `p` (nearest rank) | `sorted[ceil(p * N) - 1]` | `frame_time_ms.median` (p = 0.50), `.p95`, `.p99` |
| Maximum, minimum | `sorted[N - 1]`, `sorted[0]` | `frame_time_ms.max`, `.min` |
| Mean FPS | 1000 / mean in ms | `frame_time_ms.mean_fps` |
| **1 % low FPS** | 1000 / (mean of the slowest `ceil(0.01 * N)` frame times in ms) | `frame_time_ms.one_percent_low_fps`; the number of frames used is `.one_percent_low_samples` |
| Hitches | Number of frames **strictly above** 33 ms, and strictly above 50 ms | `frame_time_ms.hitches_over_33_ms`, `.hitches_over_50_ms` |
| Histogram | `counts[i]` = frames that are at most `upper_bounds_ms[i]` long and longer than the bound before; one more count holds the rest | `frame_time_histogram` |

- The rank is computed with whole numbers (`(per_mille * N + 999) div 1000`, limited to 1..N), so that no
  rounding of `p * N` can move it by one. A percentile is always a measured sample; nothing is interpolated.
- The 1 % low is reported beside p99, never instead of it. It is a mean of the worst frames, so it is always at
  or below the FPS that p99 alone would give.
- The histogram bounds are 0.5, 1, 2, 4, 6, 8.333, 11.111, 16.667, 25, 33, 50 and 100 ms (inclusive upper
  bounds), which gives 13 counts whose sum is `N`. The last three counts together are the hitches over 33 ms,
  the last two those over 50 ms. 8.333 ms and 16.667 ms are the frame budgets of 120 and 60 FPS (09).
- Without a sample every statistic is `null`, never 0.
- Every other series (render CPU and GPU time per frame, and each monitor per snapshot) is summarised as
  `samples`, `mean`, `median` (nearest rank), `p95`, `max` and `min`.

Worked example. Ten frames of 4, 4, 4, 4, 5, 5, 5, 6, 8 and 40 ms: mean 85 / 10 = 8.5 ms; mean FPS 117.65;
median `sorted[ceil(5) - 1]` = `sorted[4]` = 5 ms; p95 `sorted[ceil(9.5) - 1]` = `sorted[9]` = 40 ms; p99
`sorted[ceil(9.9) - 1]` = `sorted[9]` = 40 ms; maximum 40 ms; the slowest `ceil(0.1)` = 1 frame has 40 ms, so
the 1 % low is 1000 / 40 = 25 FPS; one hitch over 33 ms, none over 50 ms; histogram: 4 frames up to 4 ms, 4 up
to 6 ms, 1 up to 8.333 ms, 1 up to 50 ms. The unit tests hold larger hand-computed fixtures (section 8), and
`evidence_check.gd` of this task recomputes the statistics of one real run from its raw samples.

### 3.3 Metric-to-API table

"Frame" means: sampled in every process frame of the measured interval. "Snapshot" means: read with
`Performance.get_monitor` in the first frame after each 0.25 s of the measured interval and once at its end (81
snapshots in 20 s), so that reading the monitors costs the same at every frame rate. Each engine API below is
listed in `development/autonomy/evidence/00-benchmark-harness/api_checks.md` with the file of the engine
reference in which it was found.

| Metric (09) | Path in the result | Engine API | Sampling |
|---|---|---|---|
| Frame time: mean, median, p95, p99, max, 1 % low, hitches, histogram | `frame_time_ms.*`, `frame_time_histogram` | `Time.get_ticks_usec()`, difference between consecutive process frames | Frame |
| Render CPU ms | `render_cpu_ms.*` | `RenderingServer.viewport_get_measured_render_time_cpu(viewport)` + `RenderingServer.get_frame_setup_time_cpu()` for the root viewport, after `RenderingServer.viewport_set_measure_render_time(viewport, true)` | Frame |
| Render GPU ms | `render_gpu_ms.*` | `RenderingServer.viewport_get_measured_render_time_gpu(viewport)` | Frame |
| Physics time | `physics.time_ms.*` | `Performance.TIME_PHYSICS_PROCESS` (seconds, stored in ms). **A maximum over the last second**, not a time per tick | Snapshot |
| Physics ticks | `physics.ticks`, `physics.ticks_per_second` | `Engine.get_physics_frames()` (difference over the interval), `Engine.physics_ticks_per_second` | Start and end |
| Process time monitor | `process_time_monitor_ms.*` | `Performance.TIME_PROCESS`. **A maximum over the last second; it is not a frame time** and is never used as one | Snapshot |
| Draw calls | `render_counts.draw_calls.*` | `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME` | Snapshot |
| Primitives | `render_counts.primitives.*` | `Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME` | Snapshot |
| Objects in frame | `render_counts.objects.*` | `Performance.RENDER_TOTAL_OBJECTS_IN_FRAME` | Snapshot |
| Node count | `nodes.count.*`, `nodes.objects.*` | `Performance.OBJECT_NODE_COUNT`, `Performance.OBJECT_COUNT` | Snapshot |
| Colliders | `colliders.collision_shapes`, `colliders.physics_bodies` | Counted in the built tree: nodes of class `CollisionShape3D` and `CollisionObject3D` | Once |
| Physics-object counts | `physics.active_objects.*`, `physics.collision_pairs.*`, `physics.islands.*`; maxima repeated as `colliders.active_objects_max`, `colliders.collision_pairs_max` | `Performance.PHYSICS_3D_ACTIVE_OBJECTS`, `PHYSICS_3D_COLLISION_PAIRS`, `PHYSICS_3D_ISLAND_COUNT` | Snapshot |
| Static memory | `memory.static_bytes.*`, `memory.static_peak_bytes` | `Performance.MEMORY_STATIC`; `OS.get_static_memory_peak_usage()` | Snapshot; end |
| Video memory | `memory.video_bytes.*` | `Performance.RENDER_VIDEO_MEM_USED` | Snapshot |
| Texture memory | `memory.texture_bytes.*` | `Performance.RENDER_TEXTURE_MEM_USED` | Snapshot |
| Buffer memory | `memory.buffer_bytes.*` | `Performance.RENDER_BUFFER_MEM_USED` | Snapshot |
| Pipeline compilations | `pipeline_compilations.during_warmup`, `.during_measurement`, `.total_at_end`, each with `canvas`, `mesh`, `surface`, `draw`, `specialization`, `total` | `Performance.PIPELINE_COMPILATIONS_CANVAS`, `_MESH`, `_SURFACE`, `_DRAW`, `_SPECIALIZATION`; differences of the counters | Scene ready, measure start, measure end |
| Frames drawn | `measured.frames_drawn`, `measured.frames_without_draw` | `Engine.get_frames_drawn()` (difference); `DisplayServer.window_can_draw()` | Start and end; frame |
| Start-up record | `startup.*` | `Time.get_ticks_msec()`, `Time.get_ticks_usec()`, the pipeline counters | Section 3.1 |
| Composition record | `composition.*` | Counted by the harness (section 7); hash with `String.sha256_text()` | Once |
| CPU name and cores | `context.cpu_name`, `context.cpu_logical_cores` | `OS.get_processor_name()`, `OS.get_processor_count()` | Once |
| RAM | `context.ram_bytes` | `OS.get_memory_info()`, key `physical` | Once |
| OS version | `context.os_name`, `context.os_version` | `OS.get_name()`, `OS.get_version()` | Once |
| GPU name, driver version | `context.gpu_name`, `.gpu_vendor`, `.gpu_api_version`, `.gpu_driver_name`, `.gpu_driver_version` | `RenderingServer.get_video_adapter_name()`, `get_video_adapter_vendor()`, `get_video_adapter_api_version()`; `OS.get_video_adapter_driver_info()` | Once |
| Engine version, build type | `context.engine_version`, `.engine_build_type`, `.is_debug_build`, `.is_editor_build` | `Engine.get_version_info()`, `OS.is_debug_build()`, `OS.has_feature("editor")` | Once |
| Rendering method and driver | `context.rendering_method`, `.rendering_driver` | `RenderingServer.get_current_rendering_method()`, `get_current_rendering_driver_name()` | Once |
| Window and root viewport size | `context.window_size`, `.window_mode`, `.root_viewport_size`, `.render_3d_size`, `.screen_size`, `.display_server` | `DisplayServer.window_get_size()`, `window_get_mode()`, `Window.size` of the root, `DisplayServer.screen_get_size()`, `DisplayServer.get_name()` | Once |
| Screen refresh rate | `context.screen_refresh_hz` | `DisplayServer.screen_get_refresh_rate()` | Once |
| VSync mode, frame cap | `context.vsync_mode`, `context.max_fps` | `DisplayServer.window_get_vsync_mode()`, `Engine.max_fps` | Once, after the run |
| Window focus | `context.window_focus.at_measure_start`, `.at_measure_end`, `.unfocused_snapshots` | `DisplayServer.window_is_focused()` | Start, end, snapshot |
| Quality settings, render scale | `context.quality.*`, `context.render_scale.requested`, `.applied` | Section 6; `Viewport.scaling_3d_scale` | Once |
| Preset, layers, density, seed, run kind, label, user arguments | `context.preset`, `.layers`, `.density`, `.seed`, `.run_kind`, `.label`, `.user_args` | The arguments of section 2 | Once |
| Network rates | `network.status` = `not applicable in Phase 00`; `network.send_rate_bytes_per_second` and `.receive_rate_bytes_per_second` are present and `null` | None: there is no networking yet | |

Render CPU time and render GPU time overlap in wall-clock time. **They are never added**, to each other or to
the frame time (09: "CPU/GPU can overlap; do not sum their times as if serial"). The harness treats the three
render-time values as milliseconds (plan section 7.4); section 11 states what was and was not confirmed.

### 3.4 Validity

Every result carries `valid_render_measurement` and `invalid_reasons`. A run is **not** a rendering measurement
if any of these holds, and the reason is stored as text:

| Reason stored | When |
|---|---|
| `headless display server: nothing is rendered` | `DisplayServer.get_name() == "headless"` (a run under `--headless`) |
| `no frame was measured` | The measured interval holds no frame |
| `the window could not draw in <k> of <N> measured frames` | `DisplayServer.window_can_draw()` was false in a measured frame (a locked desktop, a minimised window) |
| `the engine drew no frame in the measured interval` | `Engine.get_frames_drawn()` did not advance |
| `no draw call was recorded: the window drew nothing` | The draw-call monitor never rose above 0 |

An invalid result is still written, so that no run disappears, but its `BENCH_RESULT` line shows no number, the
index lists it as **INVALID** without numbers and never aggregates it, the comparison of two results refuses it
(exit code 2), and against a budget every limit counts as a breach (exit code 1). A headless run still reports
the renderer `forward_plus/d3d12` and a 64x64 root viewport, which is why validity asks the display server.

The viewport size, the window focus, the rendering method and the VSync mode are **recorded, not judged** by
the harness: whether a run counts for a comparison (intended renderer and driver, 1920x1080 root viewport,
VSync off, no frame cap) is decided by the rule of TD-017 item 3 from those recorded values.

Rendered runs need an unlocked desktop. If no window can open, the task that needs the run reports a blocker of
kind hardware; headless numbers are never reported in its place.

## 4. Result file

JSON, schema `fourward.benchmark.result/1`, one object per run. Values are addressed by dotted paths such as
`frame_time_ms.p99`. `BenchResult.REQUIRED` (in `scripts/benchmark/bench_result.gd`) lists the 123 paths that
every result holds with a value that is not `null`; `BenchResult.problems_of` reports what a file lacks.

| Top-level key | Content |
|---|---|
| `schema`, `valid_render_measurement`, `invalid_reasons` | Section 3.4 |
| `run` | `started_utc`, `scenario` (`greybox_corridor`), `scene`, `warmup_seconds`, `duration_seconds`, `out`, `capture` (`requested`, `path`, `scenario_seconds`, `saved`, `size`) |
| `measured` | `seconds`, `frames`, `frames_drawn`, `frames_without_draw`, `snapshots`, `snapshot_interval_seconds` |
| `frame_time_ms`, `frame_time_histogram` | Section 3.2 |
| `render_cpu_ms`, `render_gpu_ms` | Summary of the per-frame samples, each with its `definition` |
| `physics`, `process_time_monitor_ms` | Monitors, each with a note that they are per-second maxima |
| `render_counts`, `nodes`, `memory`, `pipeline_compilations`, `colliders` | Section 3.3 |
| `startup` | Section 3.1 |
| `composition` | `hash`, `seed`, `density`, `layers`, `preset` (every count of the preset), `instances_per_layer`, `layer_hashes`, `tiers`, `corridor`, and the census: `nodes`, `mesh_instances`, `multimeshes`, `multimesh_instances`, `mesh_surfaces`, `distinct_meshes`, `distinct_materials`, `lights`, `shadow_casting_lights`, `particle_emitters`, `particle_count`, `collision_shapes`, `physics_bodies` |
| `context` | Section 3.3 |
| `network` | Present as not applicable |
| `raw_samples` | Only with `--raw-samples`: `frame_time_usec`, `render_cpu_ms`, `render_gpu_ms`, one value per measured frame |
| `growth` (every run, since task `01-stress-corridor`) | `window_seconds` (10), `snapshots`, `windows_overlap`, `tolerance` (`nodes` 10, `static_bytes` 4,194,304), `node_count` and `static_memory_bytes`, each with `first_window_max`, `last_window_max` and `growth` (the maxima of the snapshots of the first and of the last 10 s of the measured interval, and their difference), `nodes_within_tolerance`, `static_within_tolerance` |
| `memory.process_probe` (every run, since task `01-stress-corridor`) | The memory experiment of KI-027: `figures` (`os_static_memory_usage`, `os_static_memory_peak_usage`, `performance_memory_static`, `performance_memory_static_max`, `performance_message_buffer_max`, `os_memory_info`, `rendering_video_mem_used`, `rendering_device_memory_total`), `meaning` (what each figure counts), `process_memory_source` (the name of the first engine-allocator figure that is not 0, else `null`), `is_debug_build` (section 16.6) |
| `simulation` (stress corridor only) | With the race on: `enabled` true, `ticks_per_second`, `ticks_stepped` (over every race of the run), `ticks_after_interval`, `dropped_ticks_last_race`, `races`, `restarts`, `hits`, `falls`, `hash_tick`, `state_hash`, `state_hash_race_tick`, `race_seed`, `course_id`, `speed_mps`, `local_slot`, `scripts`; with `--simulation=off`: `enabled` false, `stand_in`, `ticks_per_second`, `stand_in_race_ticks`; in both: `hazard_visual_error_m`, `hazard_tolerance_m` (section 16.4) |
| `effects` (stress corridor only) | `cap`, `wanted`, `cap_factor`, `per_emitter`, `emitters_configured`, `particles_configured`, `boot_trails`, `spark_emitters`, `ground_streaks`, `token_glows`, `emitters_built`, `particles_built`, `particles_at_build`, `particles_at_measure_end`, `particles_min_over_run`, `particles_max_over_run`, `particle_samples`, `constant` (section 16.5) |
| `races` (stress corridor only, since task `01-performance-baseline`) | The per-race record: `start_window_seconds`, `noted`, `complete`, `first_complete`, `last_complete`, `growth_first_to_last_complete`, `per_race` (section 16.11) |

- **Size.** A result is about 9 KB: statistics and a coarse histogram. With `--raw-samples` it grows with the
  number of frames (51 KB for 1525 frames, which is roughly 28 bytes per frame), so raw samples are for short
  diagnostic runs.
- **No personal data.** The harness reads no user name, no machine name, no unique id and no environment
  variable, and it reads nothing outside the project. A result holds hardware and software names only (CPU,
  GPU, OS version, driver version, engine version).
- **No path outside `res://`.** A `--out` or `--capture` path that does not begin with `res://` is stored as
  `<outside-res>/<file name>`, in the file and in the printed line. Tests check both rules
  (`tests/benchmark/test_bench_result.gd`, `test_bench_args.gd`).
- The composition hash is a SHA-256 over the hashes of the layers; each layer hash covers every placed
  instance (kind, transform, colour). Two results with the same hash were built from the same corridor.
- **Additions of task `01-stress-corridor`** (additive; no existing path changed its meaning or its
  definition, TD-014 item 4): the four keys `growth`, `memory.process_probe`, `simulation` and `effects` of the
  table; `context.simulation` and `context.hud` (`on` or `off` on the stress corridor, `not_built` on the
  greybox corridor); `run.scenario` `stress_corridor` for the stress corridor; in `composition`, the preset
  fields `corridor` and `fx_token_glow_particles`, and for the stress corridor `per_view` (the counts of one
  view, section 16.2), `generated_textures`, `generated_texture_bytes` and the corridor fields of section 16.
  `BenchResult.REQUIRED` is unchanged, so older results stay complete.
- **Addition of task `01-performance-baseline`** (additive, TD-014 item 4): the key `races` (section 16.11),
  written when a race was noted, so only by the stress corridor. `BenchResult.REQUIRED` is unchanged.

## 5. Procedure

### 5.1 Conditions

- Root viewport exactly 1920x1080 (`--resolution 1920x1080`; checked from `context.root_viewport_size`),
  windowed, VSync off (`--disable-vsync`; the scene also switches it off itself), `Engine.max_fps = 0`.
  **Uncapped runs with VSync off are for comparison only (09); they are not shipping settings.**
- The desktop is unlocked, the benchmark window is visible and has the focus, and nothing else that loads the
  machine runs beside it. Runs are started one after the other, never in parallel. Each run is a new process.
- The seed is the same within a comparison (the default, unless the comparison is about the seed).
- Standard run: `--warmup=5 --duration=20`.
- Every run writes its result with `--out`; a run without a result file is no evidence.

### 5.2 The canonical command for each renderer candidate

`<args>` stands for the arguments of section 2, for example
`--preset=representative --quality=high --run-kind=warm --label=<text> --out=res://development/autonomy/evidence/<task-id>/bench/<file>.json`.

| Candidate | Command |
|---|---|
| Forward+ on D3D12 (the project configuration) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>` |
| Mobile on D3D12 | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --rendering-method mobile -- <args>` |
| Forward+ on Vulkan | `tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>` |
| Compatibility on OpenGL | `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>` |

`tools/dev/capture` always selects the D3D12 driver, which is why the two candidates on another driver are
started with `tools/dev/godot`. The result records what actually ran (`context.rendering_method`,
`context.rendering_driver`); the banner line of the engine names it as well. All four forms were started once
by this task and wrote complete results (the log, sections 8 and 13). The acceptance run of the harness is the
first form with
`--preset=representative --run-kind=warm --label=smoke --out=<...>/smoke_representative.json --capture=<...>/smoke_representative.png`.

### 5.3 Cold runs

A cold run is a run whose shaders and pipelines are not cached. It is started with the engine flag
`--clear-shader-cache` **before the `--`**, and labelled with `--run-kind=cold`:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run-kind=cold <other args>
```

- What a cold run shows: `startup.time_to_scene_ready_ms`, `startup.first_frame_ms`,
  `startup.worst_warmup_frame_ms`, `pipeline_compilations.during_warmup`, and any hitch or pipeline compilation
  inside the measured interval. In the smoke runs the scene was ready after 2957 ms in the one run with the
  flag (heavy preset) against 868 to 883 ms in runs without it (representative preset); the two differ in more
  than the flag, so this shows the direction only.
- A cold run is reported separately. It is never aggregated with the warm runs: the index tool aggregates only
  runs labelled `warm`.
- Where a configuration needs a cold run (plan section 7.4: each renderer candidate under each condition, and
  each quality profile on the representative preset), it is made **first**, because it fills the cache again;
  the warm repeats follow.
- **Stated limit.** The flag clears the shader cache of the engine. The GPU driver keeps a cache of its own
  outside the repository, and a worker cannot clear it. A "cold" run is therefore cold for the engine cache
  only. The difference showed once: the first start ever of Vulkan and of OpenGL on this machine had first
  frames of 2.6 s and 2.9 s; later starts of the same commands had 43 ms and 60 ms. Whether the flag has an
  effect on the OpenGL driver was not examined.
- **What the Phase 00 baseline showed** (`docs/PERFORMANCE_REPORT.md` entry 1 sections 6 and 11.4). On the
  editor binary a run with the flag did not differ from a warm run: the same number of pipeline compilations
  before the measured interval and the same start-up times. On the exported build the first start ever of the
  benchmark scene had a first frame of 2110.9 ms, and a later run with the flag had 49.4 ms. The flag does
  not reproduce a first start: a cold run by this procedure is not the first launch of a player (KI-028).
- `--run-kind` is a label. The harness cannot verify that a run was cold; the command in the log is the proof.

### 5.4 Warm repeats

Every reported configuration has **at least three warm runs**: the same command three times, one after the
other, with `--run-kind=warm` and three different `--out` files (`<name>_warm_1.json` to `<name>_warm_3.json`).
A warm run follows at least one earlier run of the same configuration, so the engine cache is filled. Sweep
points (layers, density, render scale) need warm runs only. A run that fails or is invalid is repeated, and its
file and output are kept.

### 5.5 Aggregation rule

- A **configuration** is one machine and engine build (CPU, cores, RAM, OS and version, GPU, driver version,
  engine version, build type), rendering method and driver, root viewport size, preset, layers, density,
  quality profile, render scale, seed, composition hash, warm-up seconds and measured seconds. Runs that differ
  in any of these are never aggregated together.
- On the stress corridor (section 16) a switch that is `off` (`--simulation=off`, `--hud=off`, recorded as
  `context.simulation` and `context.hud`) is part of the configuration as well: such a run does other work
  with the same composition hash (since task `01-stress-corridor`; `BenchIndex.SWITCHES`). A result without
  the switches, or with them `on`, keeps the configuration it had before.
- Tables show, per configuration, the **median of the valid warm runs with the min–max spread**, written
  `median (min–max)`. The median is taken by nearest rank on the sorted run values (`sorted[ceil(0.5 * N) - 1]`:
  the middle run of three, the second lowest of four), separately for each column, so it is always a measured
  value.
- A configuration with fewer than three valid warm runs is marked `needs 3` and is not a reported
  configuration.
- Cold runs, runs without a run kind and invalid runs are listed and never aggregated.
- No run is dropped as an outlier. Every raw result file is kept, including outliers and failures; a run that
  is excluded from a table is named with its reason.
- Differences between configurations are judged in milliseconds against the 8.33 ms frame budget of 09, not in
  percent of sub-millisecond frame times (TD-017 item 5).

The index tool (section 9) applies this rule; nobody aggregates by hand.

### 5.6 Result storage convention

- Each task keeps its runs in `development/autonomy/evidence/<task-id>/bench/`: one JSON per run, the optional
  PNG beside it with the same base name, and `INDEX.md`, written by the index tool after the last run.
- File names say what was run, in `snake_case`: `<renderer>_<preset>_<quality>_<condition>_<kind>_<n>.json`
  is the recommended pattern; the label repeats it with hyphens. The index does not depend on names: it reads
  the conditions from the files.
- Result files are small text files and are committed. Nothing is overwritten to improve a number: a repeat
  gets a new file name.
- The exact command of every run, its output line and its exit status go into the task's `COMMANDS.md`.
- Measured budgets are written as budget files of the format of section 9 and into
  `docs/PERFORMANCE_BUDGETS.md`; reports go into `docs/PERFORMANCE_REPORT.md` (task
  `00-performance-baseline`). Results of exported builds are kept as section 12 describes.

## 6. Quality profiles (provisional)

Three profiles exist as data: `resources/benchmark/quality_high.tres`, `quality_medium.tres` and
`quality_low.tres` (class `BenchQualityProfile`). **They are provisional**: placeholders chosen before any
measurement, so that the instrument can compare settings. They are not the graphics presets of the game; task
`00-performance-baseline` measures them (TD-011 item 4). Each result records `"provisional": true`.

A profile changes **exactly** the fourteen settings below, at run time, and nothing else: no project setting
is written, and no profile can reach collision, timing or any simulation value. A test pins the list
(`test_a_quality_profile_changes_exactly_the_listed_settings`).

### 6.1 Values

| Setting | Where it is set | high | medium | low |
|---|---|---|---|---|
| `msaa_3d` | Root viewport (`Viewport.msaa_3d`) | 2 (4x) | 1 (2x) | 0 (off) |
| `screen_space_aa` | Root viewport (`Viewport.screen_space_aa`) | 0 (off) | 0 (off) | 1 (FXAA) |
| `use_taa` | Root viewport (`Viewport.use_taa`) | false | false | false |
| `use_debanding` | Root viewport (`Viewport.use_debanding`) | true | true | false |
| `ssao_enabled` | Environment | true | false | false |
| `ssil_enabled` | Environment | false | false | false |
| `sdfgi_enabled` | Environment | false | false | false |
| `glow_enabled` | Environment | true | true | false |
| `volumetric_fog_enabled` | Environment | false | false | false |
| `shadow_enabled` | The sun (`Light3D.shadow_enabled`) | true | true | true |
| `shadow_mode` | The sun (`DirectionalLight3D.directional_shadow_mode`) | 2 (four splits) | 1 (two splits) | 0 (orthogonal) |
| `shadow_max_distance` | The sun (`DirectionalLight3D.directional_shadow_max_distance`) | 150 m | 100 m | 60 m |
| `shadow_atlas_size` | `RenderingServer.directional_shadow_atlas_set_size` | 4096 | 2048 | 1024 |
| `shadow_filter_quality` | `RenderingServer.directional_soft_shadow_filter_set_quality` | 3 | 2 | 0 (hard) |

The directional shadow stays on in every profile: 09 asks that shadows and contact cues survive low settings.
Real-time global illumination, volumetric fog and temporal anti-aliasing are off in every profile; 09 treats
them as optional and to be profiled before use. The render scale is a separate argument and no part of a
profile.

### 6.2 What a rendering method lacks

Some settings do not exist on every rendering method. The engine prints a warning when one is switched on
there, **and the object still reads back the value that was asked for**, so a read-back cannot show what a run
really had. The harness therefore holds a table of what each method lacks, leaves such a setting off and names
it in `context.quality.not_available`; the recorded value is `false` or 0. The record says what the run had,
not what the profile asked for.

| Rendering method | Settings of a profile that it lacks |
|---|---|
| `forward_plus` | None |
| `mobile` | `use_taa`, `ssao_enabled`, `ssil_enabled`, `sdfgi_enabled`, `volumetric_fog_enabled` |
| `gl_compatibility` | `screen_space_aa`, `use_taa`, `ssil_enabled`, `sdfgi_enabled`, `volumetric_fog_enabled` |

Source: three probe runs on the pinned engine (`quality_probe.gd` in the evidence folder of this task; the
log, section 6), which switched each setting on and collected the engine warnings. Consequences: the `high`
profile runs **without SSAO on Mobile** (seen in the smoke run: `not_available` holds `ssao_enabled`), and by
the same table the `low` profile runs without FXAA on Compatibility (no such run was made yet). A comparison
between rendering methods at "the same" profile is therefore a comparison of different work wherever
`not_available` is not empty, and its report must say so. A setting that a renderer ignores without a message
cannot be seen from a script.

## 7. The greybox corridor

Built by `BenchCorridor` (static layers) and `BenchActors` (everything that moves) from a preset, the layer
list, the density and the seed. Primitive meshes (box, capsule, cylinder, sphere, quad and plane) in flat
colours: no texture, no imported model, no production art, no UI, no gameplay.

| Layer | Tier (09) | What it builds | Per block of 160 m with the defaults |
|---|---|---|---|
| `track` | A | Five lanes 2.2 m wide on a slab, six lane lines, barriers on both sides in segments of 20 m, one barrier obstacle, one ramp and one token; **static collision**: box shapes on one `StaticBody3D` per block | 27 instances, 19 box colliders |
| `facades` | B | Shallow building shells (4 m deep) on both sides with window bands and roof trims, overhead structures across the track, banners, trees. Shared materials, no collision, no script | 104 instances |
| `crowd` | B | Spectator stands with a crowd of instanced low-poly figures: **MultiMesh chunks of 20 m** along each stand, so that each chunk is culled alone. No physics, no script per spectator | 31 instances |
| `skyline` | C | Distant silhouettes in two depth layers, one MultiMesh per block and depth layer; unshaded boxes without shadows; the fog of the environment gives the atmospheric perspective | 12 instances |
| `train` | A | One train of three cars beside the track with a collision body (`AnimatableBody3D`), moved by time | 7 instances in all |
| `racers` | A | Four capsule racers in the athlete colours `#EF4444`, `#A855F7`, `#FACC15`, `#38BDF8`, each with a capsule collision body, moved by time. No input, no rules | 4 in all |
| `fx` | A (cosmetic, capped) | Per racer one trail and one spark emitter, and one emitter of ground streaks (`GPUParticles3D`) | 9 emitters, 352 particles (cap 512) |

Base of every run, whatever the layers: one directional light with shadows, a `WorldEnvironment` (procedural
sky, filmic tone mapping, fog of density 0.0015) and the follow camera.

**Camera.** It follows the centre of the middle lane like the game camera of MASTER section 6 (7 to 9 m behind,
4 to 5 m above, vertical FOV 60 to 65 degrees, pitched 15 to 22 degrees down): 8 m behind and 4.5 m above the
reference point, pitched 18 degrees down, vertical FOV 62 degrees, far plane 600 m.

**Motion.** The reference point moves along the corridor at 18 m/s, the supported speed cap of 01, as a pure
function of the scenario time. The racers hold lanes 2, 0, 3 and 4 at 0, 7, 14 and 24 m ahead of it with a
slow sway; the train runs at 12 m/s against the direction of travel from 240 m ahead to 120 m behind and then
starts again (period 12 s). Nothing moves by frame count, so a slow machine and a fast one show the same
moments.

**Length.** The corridor is a row of blocks. Block `b` has the content of block `b mod 3`, so the corridor
repeats every 480 m; eight blocks are built (one behind the camera, three of the loop and enough ahead to fill
the 600 m far plane), and the reference point wraps from 480 m to 0 without a visible change. **Any duration is
valid.** All eight blocks stay loaded for the whole run.

**Presets.** A preset (`BenchPreset`, `resources/benchmark/preset_<name>.tres`) gives counts "per view". One
view is mapped to one block of 160 m; that mapping is a decision of this harness, because the estimate gives no
scale in metres.

| Count per view | `representative` | `heavy` | Read from the art (`docs/ART_ASSET_PLAN.md` sections 13.1 and 13.4) |
|---|---|---|---|
| Facade fronts per side | 8 | 16 | "about 6 to 8" |
| Overhead structures | 2 | 4 | one bridge and one smaller banner bridge |
| Banner and flag surfaces | 6 | 12 | "about 4 to 6" |
| Tree crowns | 10 | 20 | "about 8 to 10" |
| Spectators | 25 | 50 | "about 15 to 25", in 2 groups |
| Skyline towers | 12 | 24 | "about 10 to 12", in 2 depth layers |
| Barrier obstacle, ramp, token | 1, 1, 1 | 1, 1, 1 | one of each |
| Train cars | 3 | 3 | "2 to 3 cars in view" |
| Racers | 4 | 4 | four |

`representative` is the composition that section 13.4 of that document proposes: the upper end of each range
of the live-race picture. `heavy` doubles the six scenery counts and nothing else; `--density` multiplies the
same six counts. The art plan names denser moments (about 3 times the crowd at the start grid, about 5 times in
the elevated view): the density sweep of task `00-performance-baseline` reaches them. The estimate was read by
eye from concept art and undercounts a finished district: it is not a measurement and not a budget.

**Determinism.** Each layer and each block content draws from its own seeded random stream, so the same seed,
preset, layers and density give the same corridor, and switching a layer off never changes another layer. The
composition hash and the counts prove it per run: the default run has the hash `d95c160cd165...`, 1223 nodes,
947 mesh instances, 48 MultiMeshes with 456 instances, 1004 mesh surfaces, 7 distinct meshes, 38 distinct
materials, 1 light that casts shadows, 9 emitters with 352 particles, 159 collision shapes and 13 physics
bodies. Three smoke runs with the same seed gave the same hash and identical composition records; a unit test
shows that another seed changes the hash and not the counts.

## 8. Tests

`tests/benchmark/` holds 72 tests in six suites (68 in five suites when the harness was written; task
`00-performance-baseline` added the test of the measured scene budget and the suite of the export preset). They
run headless inside `tools/dev/run_tests` (through
`tests/run_all.gd`), build the corridor without rendering and step the run with clock values of their own
(`step_frame(now_usec)`), so no test waits for a benchmark duration. A filter selects them:
`tools/dev/run_tests -- --filter=tests/benchmark`.

| Suite | Tests | Covers |
|---|---|---|
| `test_bench_stats.gd` | 13 | The formulas of section 3.2 against hand-computed fixtures (20 and 200 samples), nearest rank, the rounded-up 1 % sample count, strict hitch limits, the histogram, empty and single-sample input, the median of runs |
| `test_bench_args.gd` | 10 | Defaults, every argument of the interface, inclusive limits, each refused form with its reason, output paths |
| `test_bench_corridor.gd` | 17 | Determinism (same seed and preset: same hash and counts; another seed: another hash), layer toggles, presets, density, track geometry and collision, tiers without collision or script, MultiMesh chunks, camera, motion by time, the loop, racers, particle cap, quality profiles |
| `test_bench_result.gd` | 16 | A stepped run gives a complete result (the JSON schema), the warm-up rules of section 3.1, the headless validity flag, network rates as not applicable, no path outside the project, no identity read, the JSON round trip, the headline line |
| `test_bench_tools.gd` | 13 | Deltas and named condition differences, budget checks, the shipped budget against 09, the measured scene budget of Phase 00 (marked provisional, upper limits only, the unreserved share as its frame-time limit), the exit codes of both tools, the index (every file listed, only valid warm runs aggregated, invalid runs without numbers), the conventions of the two tool scripts |
| `test_bench_export.gd` | 3 | The export preset of section 12: `export_presets.cfg` holds exactly one preset named `Windows Desktop`, whose export path is empty or lies in `builds/`; no value of the file is an absolute path, names a user folder or holds an e-mail address, and no credential key has a value; the check itself is tested on control texts. No test exports or starts a build |

## 9. Tools and the budget file

Both tools are `SceneTree` scripts in `scripts/benchmark/tools/` and are run with the editor binary, headless.
They read and print; all logic is in `BenchCompare` and `BenchIndex`, which the tests call directly. Run
`tools/dev/import` first on a fresh checkout (the tools find their classes through the class cache). TD-025
records why these two scripts may extend `SceneTree`.

**Comparison of two results** (a table of deltas, `b` minus `a`, in absolute numbers and in percent):

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=<result.json> --b=<result.json>
```

It prints `BENCH_COMPARE`, one line per run, every **condition that differs** between the two (machine, driver
version, engine, build type, renderer, viewport, VSync, frame cap, quality, render scale, preset, layers,
density, seed, composition hash, run kind, warm-up and measured seconds), a table of 31 metrics and
`BENCH_COMPARE_OK`. A delta means little where a condition differs, so the differences are named before the
table. The tool compares two single runs; a statement about configurations uses the medians of the index.

**One result against a budget file:**

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<result.json> --budget=<budget.json>
```

It prints `BENCH_BUDGET`, a table with limit, value, headroom and status per limit, and `BENCH_BUDGET_OK` or
`BENCH_BUDGET_BREACH`.

| Exit code | Meaning |
|---|---|
| 0 | Compared; or every limit of the budget holds |
| 1 | **Budget breach**: a value is outside its limit, a metric is missing, or the result is no valid rendering measurement |
| 2 | Wrong arguments, an unreadable file, a budget file with a wrong format, or a comparison with a result that is no valid rendering measurement (`BENCH_COMPARE_ERROR`) |

**Budget file** (machine-readable, JSON, schema `fourward.benchmark.budget/1`):

```json
{
	"schema": "fourward.benchmark.budget/1",
	"name": "<what the budget is>",
	"provisional": true,
	"source": "<where the limits come from>",
	"limits": [
		{"metric": "frame_time_ms.p99", "max": 8.33},
		{"metric": "frame_time_ms.one_percent_low_fps", "min": 90}
	]
}
```

Each limit names a dotted path of the result and a `max` or a `min`. A value equal to its limit is inside the
budget. Shipped: `resources/benchmark/budget_09_reference_targets.json`, the two frame-time targets of 09 for
the reference PC copied unmodified (mean FPS at least 120, 1 % low at least 90 FPS). They are the targets of
09, not measured scene budgets. The measured scene budgets of Phase 00 are
`resources/benchmark/budget_phase00_greybox_scene.json` (provisional; derived in `docs/PERFORMANCE_BUDGETS.md`
section 5 from the greybox corridor). The tool does not check that a result fits the conditions of a budget
(machine, viewport, preset); it prints them. A greybox corridor that passes says nothing about the finished
game. No budget is relaxed to pass a gate (09 step 4).

**Index of a folder of results:**

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=<folder> [--out=<path>.md]
```

It writes `INDEX.md` into the folder (or the file named by `--out`) and prints
`BENCH_INDEX_OK files=<n> valid=<n> invalid=<n> unreadable=<n> warm_configurations=<n> out=<path>`; exit code 2
with `BENCH_INDEX_ERROR` for wrong arguments, a missing folder, a folder without result files or an index that
cannot be written. The index holds the machines and engine builds found, one row for **every** `*.json` file
(file, label, start time, machine, renderer and driver, viewport, preset, layers, density, quality, render
scale, run kind, validity, the thirteen headline numbers, the capture) and, per configuration, the median and
min–max of the warm runs by the rule of section 5.5. An invalid run is listed as **INVALID** with its reason
and without numbers; a file that cannot be read is listed as unreadable. Since task `01-stress-corridor` the
layers cell names a switch of the stress corridor that is `off` (for example `all; HUD off` or
`track,facades,crowd,skyline; simulation off; HUD off`), and such runs form their own configuration
(section 5.5).

## 10. Profiling setup

**What the harness instruments** in every run, without a human: frame times; render CPU and GPU time of the
root viewport; the monitors of section 3.3 (draw calls, primitives, objects, process and physics time, physics
objects, nodes, memory); pipeline compilations before and inside the measured interval; the start-up record;
the composition census. Sweeps turn these into a first diagnosis without any other tool:

| Question | Sweep | Reading |
|---|---|---|
| Is the frame bound by the GPU's pixel work? | `--render-scale=0.5`, `1.0`, `2.0` | Frame time and render GPU ms that follow the pixel count point to the GPU; unchanged values point to the CPU or to geometry |
| Which layer costs what? | `--layers=track`, then one layer more per run | Deltas of frame time, render CPU ms, draw calls and primitives per layer |
| How does cost grow with scenery? | `--density=0.5` to `4`, `--preset=heavy` | The slope per instance; the highest density inside a budget (plan section 7.6) |
| What do the settings cost? | `--quality=high`, `medium`, `low` | Deltas per profile; section 6.2 applies between renderers |
| Are there compilation stalls? | A cold run | Start-up record, hitches, `pipeline_compilations.during_measurement` (should be 0) |

**Per-pass GPU breakdown: the engine flag `--gpu-profile`.** It goes before the `--`:

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --gpu-profile -- --warmup=1 --duration=3 --label=gpu-profile
```

About once per second the engine prints a block `GPU PROFILE (total <n> ms):` with one line per render pass
above 0.01 ms. On Forward+ the smoke run showed these passes: Render Depth Pre-Pass, Resolve Depth Pre-Pass
(MSAA), Setup Shadows, Render Directional/SpotLight Shadows, Prepare Depth for SSAO/SSIL, Process SSAO, Render
Opaque Pass, Render 3D Transparent Pass, Resolve Color, Tonemap, Glow, Update GPUParticles
(`development/autonomy/evidence/00-benchmark-harness/gpu_profile_excerpt.log`). The profile goes to the console
only: the worker stores the output as evidence. A profiling run is a diagnosis, not a measurement: it gets no
`--out` and enters no table. The flag was run on Forward+ with D3D12 only; what it prints on the other
candidates is not verified.

**Not usable unattended.**

- The interactive Godot profiler (the Profiler, Visual Profiler and Monitors tabs of the editor's debugger)
  needs the editor window and a person who operates it. A worker cannot use it.
- Platform GPU and CPU profilers (frame debuggers, vendor tools, operating-system tracing) need an interactive
  session, usually an installation, and files outside the repository. A worker may do none of these. Whether
  such a tool is installed on the reference PC was not examined.
- The frame-profile methods of `RenderingServer` are not exposed to scripts in this engine build (plan section
  2.4); the harness does not use them.

09 asks to use the actual Godot profiler and platform tools "where available" (step 2) and, where no profiler
exists, to "say so and keep instrumentation ready" (step 4). For unattended work they are not available; the
harness and `--gpu-profile` are the profiling setup. The owner can attach any profiler to the same canonical
commands, because a run needs nothing but its command line.

## 11. Limits

Of the corridor:

- **It is greybox.** Primitive meshes in flat colours without textures; no skinned or animated mesh; four
  capsules stand for the four athletes; no gameplay simulation, HUD, audio, card effects or networking. The
  finished game costs more than this corridor in every one of these points, which is why the budget derivation
  reserves a share of the frame for them (plan section 7.6). A result of this corridor never shows that the
  game meets a target.
- Texture memory holds the render targets and the engine's own textures only; material and texture budgets
  cannot be derived from it before real art exists.
- The counts come from an estimate read by eye from concept art, and "one view = one block of 160 m" is a
  decision of this harness. The representative corridor of Phase 01 replaces both.
- The whole corridor is loaded all the time and repeats every 480 m: streaming, loading stalls, memory growth
  from race to race and first-use compilation during a race are **not** exercised.
- No level of detail, no visibility range and no occlusion culling are used; only the frustum and the 600 m
  far plane cull. The MultiMesh chunks of the crowd are the one spatial grouping.
- Physics holds static and animatable bodies only. `Performance.PHYSICS_3D_ACTIVE_OBJECTS` and
  `PHYSICS_3D_COLLISION_PAIRS` read 0 in every run, so "physics time" here is the cost of an almost idle
  physics step; the collider counts come from the census of the tree.
- GPU particles are simulated by the engine with the frame times of the run. Their positions differ between
  runs and between captures of the same scenario time; camera, racers, train and scenery do not.

Of the instrument:

- The monitors are snapshots. A snapshot is taken in the first frame after each 0.25 s, so its scenario time
  depends on the frame times of the run: the **means** of draw calls and primitives differ slightly between
  repeats of the same composition (308 against 307 draw calls, 58873 against 58866 primitives in the smoke
  runs), while the maxima were equal. That this is the cause is a reading of the code; no test isolates it.
- `Performance.TIME_PROCESS` and `TIME_PHYSICS_PROCESS` are maxima over the last second. There is no physics
  time per tick and no per-thread CPU time: the harness cannot split the CPU time between a main and a render
  thread beyond "frame time" and "render CPU time".
- The render-time values are treated as milliseconds. The smoke runs fit that reading (0.48 ms CPU and 0.81 ms
  GPU beside a frame time of 1.41 ms); no independent profiler confirmed it.
- "RAM" is the static memory of the engine's allocator and "VRAM" the video memory that the engine reports.
  The memory of the whole process and the memory that the driver really holds are not read.
- Measuring costs time: three render-time calls and one window query per frame, fourteen monitors per
  snapshot. At frame times near 1 ms this share is not negligible and is part of every number; it is the same
  in every run.
- On Compatibility the five pipeline-compilation monitors read 0, and the picture is visibly lighter and less
  saturated than on the other three candidates (the log, sections 13 and 16). Cold-start cost on that renderer
  shows only in the start-up times.
- A setting that a rendering method lacks is known from a table made by probe runs (section 6.2), not from the
  engine at run time.
- `--run-kind` is a label, and the cache of the GPU driver cannot be cleared (section 5.3).
- The harness records focus, viewport size and renderer and does not judge them (section 3.4). A run on a
  locked desktop is invalid or fails at the capture; it never yields numbers.
- Render scale 2.0 renders the 3D buffers at four times the pixels of 1920x1080. It is a proxy for GPU load,
  not a test on a 3840x2160 display.
- The capture is one still picture taken after the run. It documents the composition; it cannot show motion,
  popping or parallax (09 step 5 needs that judged in motion).
- All runs so far were made on one machine. The smoke runs of this document, the renderer comparison and every
  sweep of the Phase 00 baseline used the editor build; an exported release build was measured at five
  configurations (section 12). A lower-spec configuration (09) is not measured.
- In an exported release build the static memory reads 0 (`memory.static_bytes`, `memory.static_peak_bytes`):
  the harness has no RAM figure there (KI-027).
- Two captures of the same configuration are not pixel-identical. Besides the particles, a few hundred pixels
  away from the particle trails differed between two captures of the exported build although the scenario is
  frozen for a capture; the cause was not examined
  (`development/autonomy/evidence/00-performance-baseline/COMMANDS.md` section 16.2). A comparison of captures
  therefore needs a second capture of the same configuration as its control.
- A result file does not record project settings. Runs that differ in a project setting (for example through
  an `override.cfg` beside an exported build) look like one configuration to the index tool and must be kept
  in separate folders.

## 12. Exported builds

09 step 1: "Benchmark actual exported builds, not solely the editor." TD-020 makes exported release builds the
source of gate numbers from the first successful export on.

**Status: exercised by task `00-performance-baseline` on 2026-12-23** (this section was rewritten by that
task; TD-027). An export succeeded, the exported release build was started through the approved wrapper, and
35 benchmark runs of it are stored (`docs/PERFORMANCE_REPORT.md` entry 1 section 11). "The baseline log" below
is `development/autonomy/evidence/00-performance-baseline/COMMANDS.md`. What was verified and what was not:

**Updated by task `01-input-latency-tick-rate` on 2026-12-24 (TD-042; KI-026 resolved).** That task made
the first export of Phase 01 with the engine command, into a folder of its own, `builds/fourward_latency/`
(the wrapper `tools/dev/export` was denied to it as well, KI-030), and started the exported release build
through the boot hand-over with `--run=latency`, `--run=race` and `--run=benchmark`, with no `override.cfg`
in its folder ("the latency log" below is
`development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md`, sections 7 to 9). **Step 2 of the
procedure below is replaced by the boot argument.** The rest of this section keeps what task
`00-performance-baseline` did.

| Point | Result | Evidence |
|---|---|---|
| An export succeeds (A-012, A-042) | Verified for the engine command `tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe` (exit status 0). The wrapper `tools/dev/export` was denied to that task by the permission rules of its session and is **unverified** by a worker (KI-030). Repeated by task `01-input-latency-tick-rate` on 2026-12-24 into a folder of its own: `tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_latency/fourward_latency.exe` (exit status 0; afterwards `git diff HEAD -- project.godot export_presets.cfg` printed nothing); its one call of the wrapper was denied as well | The baseline log, sections 4.1 and 14.2; `export_attempt.log` in the same folder; `development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md` section 7 |
| Starting the build | Verified through `tools/dev/run_build builds/<file>.exe [args]` (D-022), the only permitted way | The baseline log, section 4.2 |
| A scene path on the command line | **Refused** by a release template: "Scene path was specified on the command line, but this Godot binary was compiled without support for path overrides. Aborting." (exit status 1). An exported build starts its main scene and nothing else (KI-026) | The baseline log, section 4.2 |
| The boot argument `--run=benchmark` (TD-036; added by task `01-playable-race-loop` on 2026-12-24) | The main scene hands over to the benchmark scene and needs no file beside the executable. Verified on the editor binary by that task, and **in the exported release build by task `01-input-latency-tick-rate`** on 2026-12-24, together with `--run=race` and `--run=latency` (TD-042; KI-026 resolved). See "The boot argument" below | `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md` sections 6.5 and 9.3; the latency log, sections 8 and 9; `tests/boot/test_boot_scene.gd` |
| Engine flags before the `--` | `--resolution`, `--disable-vsync` and `--clear-shader-cache` are accepted; each result records the viewport size and the VSync mode | The 35 result files |
| `OS.is_debug_build()` (A-034, A-045) | False in the release build; each result records the build type `release` and editor build false | The same files |
| Folders with a `.gdignore` (A-029, A-043) | Left out of the pack: nothing of `development/`, the design pack, `scripts/benchmark/tools/` or `builds/` is stored. `tests/**` is stored (KI-031) | `export_attempt.log` |
| Static memory | Reads 0 in the release build: no RAM figure (KI-027) | The same files |

What is known and built in:

- In an exported build `res://` is packed and cannot be written. **Results are then written to `user://` or
  to an absolute or relative path**; the harness accepts all of these for `--out` and `--capture` and creates
  missing folders. Such a path is recorded as `<outside-res>/<file name>` (section 4).
- When the harness task was defined, a worker could not start an exported binary. D-022 has since added two
  wrappers: `tools/dev/export <release|debug> "<preset>" <name>` writes `builds/<name>/<name>.exe`
  (git-ignored), and `tools/dev/run_build builds/<name>/<name>.exe [args]` starts it from the repository root.
  A worker still may not read outside the repository, so `user://` is of no use to a worker: TD-020 fixes that
  an exported build writes its results into the git-ignored `builds/` folder.
- **A relative `--out` or `--capture` path of an exported build is resolved against the folder of its
  executable**, not against the repository root. For `builds/fourward_bench.exe`, `--out=results/<file>.json`
  writes `builds/results/<file>.json`; `--out=builds/results/<file>.json` wrote into `builds/builds/results/`
  (the baseline log, section 4.4).
- A result records its build type (`context.engine_build_type`, `context.is_editor_build`), and the comparison
  tool names a difference of build type. Numbers of the editor build and of an exported build never share a
  table (TD-020).

**The boot argument `--run=benchmark`** (TD-036; built by task `01-playable-race-loop` on 2026-12-24).
`application/run/main_scene` is and stays the boot scene. Given the user argument `--run=benchmark`, the boot
scene loads the benchmark scene as its child and passes every other user argument on untouched (section 2,
"Two ways to start the scene"). Since TD-042 this is the way that replaces step 2 of the procedure below,
because it needs no scene path and no file beside the executable:

- **Command for the editor binary** (verified):
  `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=benchmark <args>`.
- **Command for an exported build** (verified by task `01-input-latency-tick-rate`, the latency log
  section 9):
  `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark <args> --out=results/<file>.json`,
  with no `override.cfg` in the folder of the executable.

| What | Status | Evidence |
|---|---|---|
| The hand-over, headless, editor binary: the boot scene started with `-- --run=benchmark --warmup=0 --duration=1` prints the `BENCH_RESULT` line of the benchmark (`valid=false` by design: a headless run draws nothing), exit code 0 | Verified | `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md` section 6.5 |
| The hand-over, rendered at 1920x1080, editor binary: `-- --run=benchmark --warmup=1 --duration=3` prints one `BENCH_RESULT valid=true ... viewport=1920x1080` line, exit code 0. A check of the hand-over of three seconds, **not a measurement**: its numbers are in no report | Verified | The same log, section 9.3 |
| The arguments of the benchmark pass through untouched, `--run` is not among the arguments that a result records, and an argument that the benchmark refuses comes back as its `BENCH_ERROR` with exit code 1 | Verified by tests (headless, the run stepped by the test) | `tests/boot/test_boot_scene.gd` |
| `--run=benchmark` in an exported release build | **Verified** by task `01-input-latency-tick-rate` on 2026-12-24: `tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --warmup=1 --duration=3 --out=results/handover_benchmark.json` printed `BENCH_RESULT valid=true ... viewport=1920x1080 ...` with exit code 0, with no `override.cfg` in the folder (a check of the hand-over of three seconds, not a measurement). The same build handed over to `race` (`SHELL_READY ... debug_tools=none ...`, one clean race) and to `latency` (every latency and cost run of that task), and refused `--run=bogus` with `BOOT_FAILED` and exit code 1. A debug template was not exported | The latency log, sections 8 and 9; `handover/` of its folder |
| A measurement of a report started this way | **None yet.** Every stored result of `docs/PERFORMANCE_REPORT.md` was started by the scene path (editor binary) or by `override.cfg` (exported build). The latency results of TD-041 were all started through the hand-over | `docs/PERFORMANCE_REPORT.md` entry 1; `development/autonomy/evidence/01-input-latency-tick-rate/latency/INDEX.md` |

The hand-over uses `load` and `add_child` only, and the benchmark scene is packed like every scene of the
project. Since TD-042 a task no longer writes `override.cfg` to select a scene; step 6 (a project setting
for one build folder) keeps the file for that purpose alone. Each build gets a folder of its own:
`builds/override.cfg` of task `00-performance-baseline` is still in `builds/` and would apply to an
executable beside it.

Procedure, as task `00-performance-baseline` ran it and with step 2 as TD-042 changed it (`<dir>` is the
folder of the executable inside `builds/`, since TD-042 `builds/<name>/`):

1. **Export.** `export_presets.cfg` holds the preset `Windows Desktop` (TD-027). Either
   `tools/dev/export release "Windows Desktop" <name>`, which writes `builds/<name>/<name>.exe` (D-022; not yet
   run by a worker: denied to two tasks, KI-030), or the engine command
   `tools/dev/godot --headless --export-release "Windows Desktop" builds/<name>/<name>.exe` (verified; task
   `00-performance-baseline` wrote `builds/<name>.exe`, which is no longer used, TD-042 item 2). `builds/`
   holds an empty `.gdignore`; the folder is git-ignored, so a fresh checkout has neither and the file is
   written again before the first export. Store the complete output as evidence. Afterwards
   `git diff HEAD -- project.godot` must print nothing, and `tools/dev/run_tests` must still pass: the suite
   `tests/benchmark/test_bench_export.gd` fails if the export left an absolute path, a user folder, an e-mail
   address or a credential in `export_presets.cfg` (the file is committed to a public repository).
2. **Select the scene with the boot argument** (TD-042): add `--run=benchmark` (or `--run=latency`,
   `--run=race`) to the user arguments of step 3 and write **no** `override.cfg`; the folder of the
   executable must not hold one. _What task `00-performance-baseline` did instead, kept for the record and
   no longer used to select a scene:_ it wrote `<dir>/override.cfg`. The folder is git-ignored, so each task
   wrote the file again:

   ```
   [application]

   run/main_scene="res://scenes/benchmark/benchmark.tscn"
   ```

   The engine reads this file from the folder of the executable and applies it over the packed project
   settings; `project.godot` and the pack do not change. Without the file the build starts the boot scene
   (`tools/dev/run_build <dir>/<name>.exe --resolution 1920x1080 --disable-vsync -- --smoke-frames=120` printed
   `BOOT_OK`). Since TD-036 the boot scene hands over to the greybox race when it gets no user argument at
   all, so a smoke check of a build always passes `--smoke-frames` (the hand-over itself is verified in an
   exported release build since TD-042).
3. **Run** from the repository root, without a scene path, with a result path relative to `<dir>`:
   `tools/dev/run_build <dir>/<name>.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --run=benchmark <args> --out=results/<file>.json`.
4. **Check** `context.engine_build_type` (`release`), the viewport size and `valid_render_measurement` in the
   result, then follow sections 5.3 to 5.5 unchanged (one cold run, at least three warm runs). The flag
   `--clear-shader-cache` does not reproduce a first start (section 5.3), and the static memory reads 0.
5. **Copy and index.** The files in `builds/` are not committed. A script run with the editor binary copies
   them byte for byte into a folder of their own in the evidence folder of the task (the pattern is
   `development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd`); the index tool of
   section 9 is run on that folder. Numbers of the editor build and of an exported build never share a table.
6. **A project setting can be changed for one build folder** with a further section in the same `override.cfg`.
   This was used once, as a diagnostic (the baseline log, section 14). A result file does not record project
   settings, so such runs are kept in a folder of their own and never aggregated with other runs.
7. If the export or a run fails, the output is logged and the exported-build evidence of that gate is
   reported as blocked, never as passed (TD-020).

## 13. The five steps of the 09 benchmark and gate process, mapped to phases

09: "Benchmark and gate process (begin in Phase 00, repeat each phase)".

| Step of 09 | Phase 00 | Later phases |
|---|---|---|
| 1. Save a reproducible greybox and a representative polished corridor; benchmark exported builds; capture the cold first run apart from warm repeats; record the test configuration and the seed or path | The greybox corridor, the cold and warm protocol and the recorded configuration, seed and path: **this harness** (`00-benchmark-harness`). The first exported-build runs: `00-performance-baseline` | The representative corridor with fake skyline and crowd tiers: Phase 01 (05). The polished corridor: Phase 08. Each replaces the corridor behind the same interface, so results stay comparable in form |
| 2. Compare the baseline with each art layer and with high, medium and low settings; profile at 1080p and at lower quality or resolution; use the Godot profiler and platform tools where available; identify the bottleneck before changing art | The layer, density, quality and render-scale sweeps on the greybox corridor: `00-performance-baseline`. The renderer comparison: `00-renderer-selection` (TD-017). Profiling: section 10; the interactive tools are not available to unattended work | Repeated in every phase that adds content or effects, with the same sweeps; Phase 01 repeats the renderer comparison on its corridor (TD-017 item 10) |
| 3. Run a full race and championship with starts, tunnels, elevated routes, boost, crowd vistas, late-game effects, recovery, transitions, solo AI, host and client; measure load stalls, hitches, memory growth and leaks; multi-instance stress apart from single-client performance | **Nothing**: Phase 00 has no gameplay. The harness provides the statistics, the result format and the tools that those runs reuse | A first race: Phase 01. Host and client, local multi-instance: Phase 05. A full championship: Phase 06. Solo AI: Phase 07. The production circuit: Phase 08. The final regression: Phase 10 |
| 4. Store captures, metrics, comparisons and open issues in `PERFORMANCE_REPORT.md` and `PERFORMANCE_BUDGETS.md`; compare with the previous gates; no next content batch while a reproducible regression breaches a budget; no relaxed budget | `docs/PERFORMANCE_REPORT.md`, `docs/PERFORMANCE_BUDGETS.md` and the measured budget file: `00-performance-baseline`. The storage convention, the index and the comparison tool with its non-zero exit on a breach: this harness | Every gate: runs stored by section 5.6, compared with the previous gate by the comparison tool, checked against the budget file. A breach is fixed or the gate is recorded as blocked |
| 5. The final visual gate needs screenshots that match the approved pitch and measured gameplay performance, judged in motion | Not applicable: greybox only. The capture argument documents the composition of a run | Phase 08 (visual and performance gates of Metro Madness), Phase 09 (presentation), Phase 10 (final regression) |

"If no target hardware or profiler exists, say so and keep instrumentation ready rather than inventing results"
(09 step 4): the lower-spec configuration and the interactive profilers do not exist for this mission; the
instrument is ready for both.

## 14. Files

| Path | Content |
|---|---|
| `scenes/benchmark/benchmark.tscn` | The benchmark scene: one `Node3D` with the runner script |
| `scripts/benchmark/benchmark.gd` | The runner: arguments, conditions, phases of a run, capture, result |
| `scripts/benchmark/bench_args.gd` | `BenchArgs`: the interface of section 2 |
| `scripts/benchmark/bench_stats.gd` | `BenchStats`: the formulas of section 3.2 |
| `scripts/benchmark/bench_recorder.gd` | `BenchRecorder`: sampling and validity (sections 3.3 and 3.4) |
| `scripts/benchmark/bench_context.gd` | `BenchContext`: the context record |
| `scripts/benchmark/bench_result.gd` | `BenchResult`: schema, required values, reading, writing, the headline line |
| `scripts/benchmark/bench_preset.gd`, `bench_quality_profile.gd` | The two data classes |
| `scripts/benchmark/bench_corridor.gd`, `bench_actors.gd`, `bench_kit.gd`, `bench_census.gd` | The corridor, what moves in it, shared meshes and materials, the count of what was built |
| `scripts/benchmark/bench_compare.gd`, `bench_index.gd` | The logic of the two tools |
| `scripts/benchmark/tools/compare_results.gd`, `index_results.gd` | The tool entry scripts (`-s`); the folder carries a `.gdignore` (TD-025) |
| `resources/benchmark/preset_representative.tres`, `preset_heavy.tres` | The presets |
| `resources/benchmark/quality_high.tres`, `quality_medium.tres`, `quality_low.tres` | The provisional quality profiles |
| `resources/benchmark/budget_09_reference_targets.json` | The frame-time targets of 09 as a budget file |
| `resources/benchmark/budget_phase00_greybox_scene.json` | The provisional scene budgets of Phase 00, measured on the greybox corridor (`docs/PERFORMANCE_BUDGETS.md` section 5; added by task `00-performance-baseline`) |
| `export_presets.cfg` | The export preset `Windows Desktop` (section 12; added by task `00-performance-baseline`) |
| `scenes/boot/boot.tscn`, `scripts/boot/boot.gd` | The main scene of the project. With `--run=benchmark` it hands over to the benchmark scene (`RUN_TARGETS`; sections 2 and 12; TD-036; added by task `01-playable-race-loop`). Its suite is `tests/boot/test_boot_scene.gd` |
| `tests/benchmark/` | The six suites of section 8 and their fixture helper; since task `01-input-latency-tick-rate` also the three suites of the latency instrument (section 15.8) |
| `development/autonomy/evidence/00-benchmark-harness/` | The log, `api_checks.md`, the smoke runs in `bench/` with their `INDEX.md`, the `--gpu-profile` excerpt, the probe and check scripts |
| `scenes/benchmark/latency_probe.tscn`, `scripts/benchmark/latency_probe.gd` | The latency instrument (section 15; added by task `01-input-latency-tick-rate`): one `Node` with the `LatencyProbe` script, the target `latency` of the boot scene |
| `scripts/benchmark/latency_args.gd`, `latency_stats.gd`, `latency_injector.gd`, `latency_cost.gd` | `LatencyArgs` (section 15.2), `LatencyStats` (section 15.4), `LatencyInjector` (the injection thread) and `LatencyCost` (section 15.5) |
| `development/autonomy/evidence/01-input-latency-tick-rate/` | The log of the instrument and of the first export of Phase 01, the thread experiment, the twelve conditions and the cost runs in `latency/` with their `INDEX.md`, the hand-over checks of the exported build in `handover/` |
| `scripts/benchmark/bench_stress_corridor.gd`, `bench_stress_actors.gd`, `bench_stress_race.gd`, `bench_memory_probe.gd` | The stress corridor of section 16 (added by task `01-stress-corridor`): `BenchStressCorridor` (a `BenchCorridor`: segments, layers, counts per view, result record), `BenchStressActors` (race, racers, follow camera, HUD, moving hazard, capped effects), `BenchStressRace` (the race bundle) and `BenchMemoryProbe` (section 16.6) |
| `resources/benchmark/preset_stress_representative.tres`, `preset_stress_heavy.tres` | The two presets of the stress corridor (`corridor = "stress"`) |
| `resources/benchmark/stress_race.tres`, `stress_movement_config.tres` | The race bundle of the stress corridor (course, movement, simulation, the four scripts, seed, local slot) and its movement tunables (the values of the pack with the base speed at the 18 m/s cap) |
| `resources/maps/stress_corridor_course.tres`, `resources/maps/stress_scripts/stress_0.tres` to `stress_3.tres` | The course of the stress corridor and the four recorded input scripts (section 16.3) |
| `scripts/environment/scenery_kit.gd`, `scenery_textures.gd`, `corridor_track.gd`, `corridor_scenery.gd`, `corridor_skyline.gd`, `scenery_tiers.gd` | The environment kit of the stress corridor (layer P): shared meshes, materials and the manifest; the generated detail textures; tier A track details, gantries and the train; tier B facades and near crowd; tier C skyline, far plane and sky; the checker of rule R11 |
| `scenes/track_segments/corridor_gantry.tscn`, `assets/environments/stress_corridor/crowd_figure.gdshader` | The checkpoint and finish gantry (tier A, camera collider only) and the shader of the near crowd |
| `scenes/capture/stress_corridor_sheet.tscn`, `scripts/capture/stress_corridor_sheet.gd` | The composition sheet of the stress corridor beside the pitch page `17_live_race.png` (section 16.9) |
| `tests/benchmark/test_bench_stress_corridor.gd`, `tests/environment/test_corridor_tiers.gd`, `tests/environment/fixtures/tier_violation.tscn` | The two suites of the stress corridor and the negative fixture of the tier test (section 16.8) |
| `tests/benchmark/record_stress_scripts.gd`, `lane_keeping_pilot.gd`, `probe_stress_race.gd`, `probe_stress_crowd.gd` | Tools of the stress corridor (not suites): the recorder of the four scripts with its pilot, and two probes (racer lanes at given ticks; the crowd chunks in a rendered window) |
| `development/autonomy/evidence/01-stress-corridor/` | The log (`COMMANDS.md`), the smoke runs of the editor binary (`bench_editor/`), of the exported release build (`bench_export/`) and of the exported debug build (`bench_export_debug/`), each with its `INDEX.md`, the captures (`captures/`, `CAPTURES.md`) and the composition sheets (`comparisons/`) |

## 15. The latency instrument

_Added by task `01-input-latency-tick-rate` on 2026-12-24._ It measures gate criterion G2 by the definitions
L1 to L3 of `docs/plans/PHASE_01.md` section 4.2, which this section repeats and never changes. It is a tool of
layer T beside the benchmark harness and **not part of the debug module**: it has to run in an exported
release build, where the debug module is not loaded (TD-014). The boot scene hands over to it with
`--run=latency` (TD-036). The results of the task and the tick-rate decision: TD-041, A-051, A-052 and
`development/autonomy/evidence/01-input-latency-tick-rate/latency/INDEX.md`.

### 15.1 Commands

- **Editor binary:** `tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=<60|120> --fps-cap=<120|60|0> --label=<label> --out=res://<folder>/<file>.json`.
- **Exported build** (section 12): `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 -- --run=latency <the same arguments> --out=results/<file>.json`,
  which writes `builds/<name>/results/<file>.json`; the file is copied byte for byte into the evidence folder.
- **Cost mode:** the same commands with `--mode=cost [--cost-frames=<n>]`.

The instrument sets the frame cap and switches VSync off by itself, so `--disable-vsync` is not needed. A run
prints one line that starts with `LATENCY_RESULT` and quits with exit code 0 when the result is complete and
written; a refused argument or a result that cannot be written prints `LATENCY_ERROR <reason>` and quits
with exit code 1. Whether the run is a valid measurement of its condition is part of the result. A run of
300 presses takes about four to five minutes, because each press waits for a calm racer and races restart.

### 15.2 Arguments (`LatencyArgs`)

| Argument | Values | Meaning |
|---|---|---|
| `--tick-rate=<n>` | 1 to 480; default: the data file | Ticks per second of this run, on a copy of `SimulationConfig`: the data file is never changed |
| `--fps-cap=<n>` | 0 (uncapped) to 1000; default 120 | `Engine.max_fps` of the run |
| `--injections=<n>` | 1 to 5000; default 300 | Complete presses wanted. A condition needs at least 300 (plan section 4.2); fewer makes the result invalid as a condition |
| `--seed=<int>` | default 20261224 | Seed of the order of the actions and of the delays |
| `--inject=<thread\|main>` | default `thread` | Where `Input.parse_input_event` is called from (section 15.3) |
| `--warmup=<s>` | 0 to 60; default 2 | Race time after GO before the first press |
| `--max-seconds=<s>` | 10 to 3600; default 900 | The run ends, invalid, if it is not done by then |
| `--label=<text>` | 1 to 64 of `[A-Za-z0-9._-]` | Stored in the result |
| `--out=<path>.json` | `res://`, absolute or relative | The result file; missing folders are created |
| `--mode=<latency\|cost>` | default `latency` | `cost`: no press; section 15.5 |
| `--cost-frames=<n>` | 60 to 100000; default 1200 | Frames that the cost mode times |

A refused, unknown, repeated or malformed argument ends the run before anything is built
(`tests/benchmark/test_latency_args.gd`).

### 15.3 What a run does

1. It loads `resources/movement/simulation_config.tres`, sets the rate of `--tick-rate` on a copy and hands
   the copy to the application shell (`GameManager.simulation_config_override`). The shell starts the
   playable greybox race with the debug module off in every build (`debug_build_check` false), so that the
   editor binary and an exported build run the same nodes. Then it sets `Engine.max_fps` and
   `DisplayServer.window_set_vsync_mode(VSYNC_DISABLED)`; an embedded run puts both back.
2. It waits for a calm moment: the racer runs straight on the ground (no lane change, jump, slide,
   recovery, buffered or queued press, coyote time), the drawn racer has not changed for 3 frames, the
   warm-up is over, and the finish gate and the time limit are more than 2 s away.
3. It picks a seeded action among `lane_left`, `lane_right` (only towards a lane that exists), `jump` and
   `slide`, and a seeded delay from 0 to twice the longer of the tick and the frame interval. **The
   injection thread** (`LatencyInjector`) calls `Input.parse_input_event` with the key press of the
   action's physical key at that moment. The logged experiment of the task (its `COMMANDS.md` section 2)
   showed that the pinned engine accepts this from a second thread, delivers each press once, on the main
   thread, in the next main-loop iteration, and that thread injection spreads the presses over the whole
   frame interval; so no allowance is added. With `--inject=main` the press is injected in `_process` of a
   seeded frame; such presses all wait a whole frame and cannot be spread over the frame phase, so the
   full frame interval of the condition (the cap interval, or the longest measured frame of an uncapped run)
   is added to every sample as the labelled allowance.
4. For each press it records, in whole microseconds of `Time.get_ticks_usec()`:
   `inject_usec` (just before the call), `receive_usec` and `receive_frame` (a recorder node that is last in
   the tree sees the press in `_input` before the input sampler), `next_tick` (the tick that the next step
   simulates at that moment), `edge_tick` and `edge_step_usec` (the first tick whose `InputFrame` of the
   racer carried the edge bit of the action, and the end of its step), `start_tick` and `start_frame` (the
   tick in which the lane change, jump or slide started, `LatencyProbe.action_started`), `drawn_frame` and
   `drawn_usec` (the end of drawing, `RenderingServer.frame_post_draw`, of the first frame whose drawn racer
   differs from the frame before the injection in lateral position, height, clip or low profile), the
   interpolation fractions of the start and the drawn frame, the frame and tick phase of the injection,
   the racer's mode and recovery when the edge tick began, and notes. Then the key goes up.
5. It ends when the requested number of presses is complete (presses that cannot complete are replaced, up
   to 20 % or 20 more attempts) and writes the result.

### 15.4 Statistics and verdicts (`LatencyStats`)

- **Stages** of each complete sample: `inject_to_receive`, `receive_to_step` (to the end of the step of the
  edge tick), `step_to_drawn`, `total` (injection to the end of drawing) and `total_with_allowance`. Each has
  mean, median, p95, p99, max and min in milliseconds by the nearest rank of section 3.2.
- **L1:** `lost` counts presses whose edge reached no `InputFrame`, `doubled` presses whose edge reached
  more than one, `stray_arrivals` events that belong to no press. (The short press and two presses in one
  frame are the suites of the input sampler, `tests/input`.)
- **L2:** a sample keeps L2 if `edge_tick == next_tick` and `start_tick == edge_tick`. Every other sample is
  listed in `l2.exceptions` with its reason and notes.
- **L3:** p99 of `total_with_allowance` at most 33.3 ms. The verdict is **binding** only for a result of
  build `export_release` at frame cap 120; every other condition is recorded without a target (plan section
  4.2).
- **Valid** is a run that drew (not headless) at a viewport of 1920x1080, with VSync disabled, the frame cap
  of its argument, no loss of the window focus, at least 300 presses and the requested number complete.

### 15.5 The cost mode (`LatencyCost`)

`--mode=cost` injects nothing. In every rendered frame of the race it times, on a separate race of four
racers driven by the recorded scripts `clean_01`, `clean_05`, `clean_07` and `clean_09`, one
`RaceSimulation.step` and one `restore` of the snapshot of `max_replay_ticks` (30) ticks before followed by
the replay of those ticks on a second race of the same set-up; the replay is checked against the state hash
of the first race. Snapshots, countdowns and hashes are not timed. The result holds both in microseconds and
as shares of the 8.33 ms frame of 120 FPS: the step times the ticks per frame at 120 FPS (0.5 at 60 ticks per
second, 1 at 120), the restore and replay once.

### 15.6 Result file

Schema `fourward.latency.result/1`: `valid_measurement` and `invalid_reasons`; `condition` (build type,
mode, tick rate, the rate of the data file, frame cap, viewport, VSync mode, injection mode, seed,
injections, cost frames); `run` (start time in UTC, scene, seconds, races, the debug module, whether the
racer model was shown, focus losses, the recorded `--out`); `frames` (frame-time statistics of section 3.2,
ticks per frame, dropped ticks, frames drawn at interpolation fraction 0, the most frequent frame times
that the engine passed to `_process`); `context` (section 4); and for a latency run `allowance`,
`breakdown_ms`, `l1`, `l2`, `l3`, `presses`, `phase_coverage` (presses per tenth of the frame and of the tick
phase) and `samples` (the raw samples); for a cost run `cost`.

### 15.7 Limits

- The end point is the end of drawing on the CPU side (`frame_post_draw`), not the moment the picture is on
  the screen. **Device, operating system and display latency, and how the response feels to a person, are
  not measured and are unverified** (KI-007).
- A lane change shows only through the interpolated lateral position. A frame drawn at interpolation
  fraction exactly 0 shows the lateral position of the tick before the last one, so the lane change appears
  one frame later; a jump or a slide changes the clip at once. How often frames are drawn at fraction 0
  depends on the run (the task log, section 5); every run is reported, none is picked.
- A press is not injected while the racer is in a recovery, but a hit can land during the seeded delay.
  01 starts no action in a recovery, so such a press is an L2 exception with the note of the recovery.

### 15.8 Tests

`tests/benchmark/test_latency_args.gd` (every argument: defaults, limits, refused forms),
`tests/benchmark/test_latency_stats.gd` (nearest rank, the stages, completeness, L2 reasons, the L3
verdict) and `tests/benchmark/test_latency_probe.gd` (`action_started`, the nearest rank of the cost
statistics, the result line). The
boot target `latency` is covered by `tests/boot/test_boot_scene.gd` (the rate of the argument reaches the
race, the data file is unchanged, no debug module, the frame cap is put back; a refused argument).

## 16. The stress corridor

_Added by task `01-stress-corridor` on 2026-12-25._ The representative corridor stress scene of Phase 01
(05: "build representative corridor stress scene with fake skyline and crowd tiers"; 09 gate process step 1:
track, facade, crowd, skyline, moving hazard, four placeholder racers and typical effects). It is the second
composition of the benchmark scene beside the greybox corridor of section 7, which stays unchanged, and the
instrument of the renderer repeat and of the performance baseline of Phase 01 (TD-017 item 10). **It is a
performance prototype built with the techniques of 09, not the art of Phase 08**: every capture of it carries
the label `PROTOTYPE | TEMPORARY ASSETS` with the build, the viewport and the scenario time. The runs of the
task are smoke runs, not a baseline (section 5: one warm run per configuration, `needs 3`).

### 16.1 Commands and construction

- **Editor binary:** `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_representative [--layers=<list>] [--simulation=off] [--hud=off] --run-kind=warm --label=<label> --out=res://<folder>/<file>.json`;
  `--preset=stress_heavy` likewise. Every argument of section 2 keeps its meaning.
- **Exported build** (section 12, through the boot hand-over): `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative <the same arguments> --out=results/<file>.json`.
- **Another renderer configuration on an exported build** (_added by task `01-renderer-repeat` on
  2026-12-25_): engine flags before the `--`, as in `docs/RENDERER_DECISION.md` section 16:
  `--rendering-method mobile` (Mobile on D3D12), `--rendering-driver vulkan` (Forward+ on Vulkan) or
  `--rendering-driver opengl3 --rendering-method gl_compatibility` (Compatibility on OpenGL); no flag for the
  project's Forward+ on D3D12. A cold run adds `--clear-shader-cache` before the `--`. `project.godot` is not
  edited for this; each record names what ran in `context.rendering_method` and `context.rendering_driver`.
- **Headless** (composition hash only; the run is `valid=false` because nothing is drawn):
  `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --preset=stress_representative --warmup=0.5 --duration=0.5`.

`benchmark.gd` builds a `BenchStressCorridor` (`scripts/benchmark/bench_stress_corridor.gd`, which extends
`BenchCorridor`) when the preset field `corridor` is `stress`, and the greybox `BenchCorridor` otherwise. The
corridor is the course `resources/maps/stress_corridor_course.tres` (section 16.3) cut into segments of one
view (`view_length_m`, 160 m): segments -1 to 6 hold the track, the facades and the crowd, segments -1 to 13
the skyline (the route of 1120 m plus the camera far range of 1000 m), and one far plane lies under all of
it. The seven layer names of section 2 apply:

| Layer | Tier | Built by | Content |
|---|---|---|---|
| `track` | A | `CourseVisuals` (without the moving proxies), `CorridorTrack` | Surface and lane markings, the route edges as railings with panels, the hazard types of the course with readable silhouettes (low barricade, overhead sign, full blocker, gap), one token per segment, the checkpoint and finish gantries (`scenes/track_segments/corridor_gantry.tscn`). The only colliders: the boxes of the gates and gantries for the follow camera (physics layer 2, mask 0) |
| `facades` | B | `CorridorScenery.build_facades` | Shallow facade shells with shared materials and generated window detail (albedo and emission), sidewalks, awnings, overhead structures, banners on poles, tree crowns |
| `crowd` | B and C | `CorridorScenery.build_crowd` | Spectator stands and the near crowd: instanced low-poly figures, one `MultiMesh` chunk per group and segment, varied by `assets/environments/stress_corridor/crowd_figure.gdshader` (instance colour for the shirt; `INSTANCE_CUSTOM` phase and strength of a cheer that the vertex shader animates, and the trouser shade); beyond 130 m the far crowd as grouped cards (tier C) |
| `skyline` | C | `CorridorSkyline` | Towers in two depth layers (each on a seeded side, 42 m from the centreline and 90 m farther per layer; the farther layer lighter by the fog), the bounded far plane, and the sky and fog of the corridor's `Environment` (`make_environment`: radiance size 128, fog density 0.0012) |
| `train` | A | `CourseVisuals` (the moving proxies only), `CorridorTrack.build_train` | The scheduled moving hazard: one train of three cars on rails in lane 4, with windows and a stripe |
| `racers` | A | `BenchStressActors` | Four rigged placeholder racers (`RacerVisual`, `scenes/characters/placeholder_racer.tscn`) in the four athlete colours |
| `fx` | A, cosmetic | `BenchStressActors` | Boot trails with sparks on four slot anchors, ground streaks and one token glow, with fixed amounts (section 16.5) |

- **Rule R11** (`docs/ARCHITECTURE.md`): tier B and C content has no collider, no physics body, no script, no
  AI and no replication. Every built node has a tier: its own meta `scenery_tier` or that of its nearest
  marked parent (`SceneryKit.mark_tier`, `SceneryKit.tier_of`); the tier test reads it (section 16.8).
- **Visibility ranges** on the clusters (`SceneryKit`, fade disabled): facades 620 m, trees 380 m, stands
  and railings 340 m, hazard details 420 m, the near crowd up to 130 m, the far crowd cards from 130 m to
  620 m.
- **Streams.** Each layer and each segment draws from its own seeded stream (`SceneryKit.stream`); the token
  of a track segment is planned from the same stream when only the effects need it
  (`CorridorTrack.plan_token`). Switching one layer off therefore never changes another layer.
- **Not layers:** the follow camera, the race and the HUD. `BenchStressActors` builds them in every run, the
  HUD unless `--hud=off`; the camera has a far range of 1000 m (`composition.corridor.camera_far_m`).
- **Generated textures:** four detail textures (`banner`, `facade_albedo`, `facade_emission`, `crowd_card`,
  57,344 bytes without mipmaps; `composition.generated_textures`, `generated_texture_bytes`) are made at
  build time by `SceneryTextures`; no texture file is shipped.

### 16.2 Counts per view

The counts of one view (one segment) are those of `docs/ART_ASSET_PLAN.md` section 13.4.
`composition.per_view` records them from what was built (segment 0; `uniform` is true when every segment
from -1 to 6 holds the same scenery counts):

| Count | `stress_representative` | `stress_heavy` |
|---|---|---|
| Facade fronts per side | 8 | 16 |
| Overhead structures | 2 | 4 |
| Banner or flag surfaces | 6 | 12 |
| Tree crowns | 10 | 20 |
| Spectators of the near crowd (in 2 groups) | 25 | 50 |
| Skyline towers (in 2 depth layers) | 12 | 24 |
| Trains (cars) | 1 (3) | 1 (3) |
| Racers | 4 | 4 |
| Boot trails with ground streaks | 4 | 4 |
| Token glows | 1 | 1 |

`stress_heavy` doubles the six scenery counts (`BenchPreset.SCENERY_COUNTS`) and nothing else; `--density`
multiplies the same six, rounded by `BenchPreset.scaled` as on the greybox corridor (0.4 gives 3, 1, 2, 4, 10
and 5). Composition hashes at the default seed 20261222 and density 1: `stress_representative`
`9ce9234277b4`, `stress_heavy` `bd729efc1507`, the scenery-only layers `track,facades,crowd,skyline`
`e5216a9ade66`.

### 16.3 The course and the recorded scripts

- **Course** `stress_corridor_01`: 5 lanes of 2.2 m, finish at 1080 m, route 1120 m, checkpoints at 360 and
  720 m, start lanes per slot 2, 0, 3, 1, countdown 3 s, time limit 110 s; 26 rows: hazards in lanes 0 to 3
  about every 40 m, a gap in lane 2 at 880 m with a recovery anchor at 840 m, and the three rows of the train.
  Lane 4 is the train lane: three
  cars of 18 m (rows at 109, 128 and 147 m; `[blocks, major]`) with the schedule start 0 s, travel 60 s,
  +600 m, no return, so the train runs at 10 m/s in the racing direction over the reach of 100 m to 756 m.
  The car is a sub-resource of the course (no new file under `resources/obstacles/`); the static hazards use
  the shapes of `resources/obstacles/`.
- **Speed:** `resources/benchmark/stress_movement_config.tres`, the movement values of the pack with the base
  speed at the cap of 18 m/s; the bundle `resources/benchmark/stress_race.tres` (`BenchStressRace`) holds the
  course, the movement, the simulation config (`resources/movement/simulation_config.tres`, so the tick rate
  is data), the four scripts, match 1, race 1, race seed 20261225 and the local slot 3.
- **Scripts** `resources/maps/stress_scripts/stress_0.tres` to `stress_3.tres`, recorded by the tool
  `tests/benchmark/record_stress_scripts.gd` with `tests/benchmark/lane_keeping_pilot.gd` (the pilot of
  `tests/race/recording_pilot.gd` that also keeps out of the lanes of the racers recorded before it). Each
  script is clean alone and the four are clean together at 60 and 120 ticks per second; the race of four ends
  at tick 3794 at 60 ticks per second (7589 at 120). Racers do not collide with each other, and two racers
  share a lane in 1380 of the 3794 ticks: the train holds lane 4 from 100 m to 756 m, so four racers have four
  lanes there and the blockers force a shared lane (KI-057); at the capture tick 360 the four racers are in
  four lanes.

### 16.4 The race, the switches and the moving hazard

- **Race** (`--simulation=on`, the default): one `RaceSimulation` stepped by a `SimulationDriver`
  (`auto_advance` off, advanced with the scenario frame times of section 3.1), one `InputScriptPlayer` per
  racer, no AI. A race that ends starts again in place, so any duration is valid (`races`, `restarts`). Hits
  and falls are counted from the tick events. The state hash is taken at the end of the tick
  `round((warmup + duration) * ticks_per_second)`, counted over all races of the run (`hash_tick`,
  `state_hash`, `state_hash_race_tick`); when the driver dropped ticks in long frames it steps on after the
  measured interval up to that tick (`ticks_after_interval`). Every run of the task with the race on recorded
  60 ticks per second, 1500 ticks stepped, hits 0 and the state hash `6bd225caf6707e06` at tick 1500 (25 s;
  editor and exported release builds, both presets), and the runs of 65 s 3900 ticks, 1 restart and
  `5f12ecbf0ae6b52c` (editor and exported debug build).
- **`--simulation=off`:** a kinematic stand-in replaces the race on the same tick clock: every racer runs in
  its start lane at 18 m/s from the end of the countdown and the race starts again at the finish
  (`stand_in_race_ticks`, 3781 at 60 ticks per second). Nothing is stepped; racers, camera, HUD and train are
  drawn from the stand-in states.
- **`--hud=off`:** no HUD shell is built. **`--layers`** turns off the racers (`racers`) and the effects
  (`fx`) as any other layer. So simulation, racers, HUD and effects can be measured one by one; the result
  records the switches (`context.simulation`, `context.hud`, `composition.corridor`) and the index keeps such
  runs apart (section 5.5).
- **Moving hazard:** the train visual is drawn at the race tick of the simulation
  (`CourseVisuals.set_race_tick` with the interpolation fraction of the drawn frame), so it follows the tick
  schedule of its proxy. `hazard_visual_error_m` is the largest distance between a moving proxy and its visual
  at the drawn moment at the end of the measured interval (-1 without a train); the tolerance is 0.001 m
  (`hazard_tolerance_m`). The runs of the task recorded at most 0.000015 m; the suite checks three scenario
  times (3.5, 6 and 10 s).
- **Capture:** at scenario time 6.0 s a fresh race is stepped (or the stand-in placed) to tick
  `round(6.0 * ticks_per_second)`, the camera cuts to it and the effects are pre-processed and frozen, so every
  capture of a composition shows the same moment.

### 16.5 Effects and growth

- **Effects** have fixed amounts and no spawning after the build: four boot trails (48 particles each), four
  spark emitters (24), one ground-streak emitter (64) and one token glow (24) of the preset, 10 emitters and 376
  particles. When the wanted total exceeds `fx_particle_cap` (512) every amount is scaled by
  `cap / wanted` (`cap_factor`; 1.0 for both presets). The total is sampled at every frame of the run up to the
  end of the measured interval (`particles_min_over_run`, `particles_max_over_run`, `particle_samples`);
  `constant` is true when both equal `particles_configured`. Every run of the task with the effects on had 376
  at every sample (40,284 samples in the editor run of 65 s).
- **Growth** (every run, both corridors; `growth` of section 4): the maxima of the node count and of the
  static memory over the snapshots of the first and of the last 10 s of the measured interval and their
  difference, within a tolerance of 10 nodes and 4 MiB (4,194,304 bytes). The editor run of 60 s measured:
  nodes 472 and 472 (+0), static memory +900,852 bytes; both within tolerance. In an exported release build
  the static memory reads 0 (section 16.6), so its growth is measured on the editor binary or an exported
  debug build.

### 16.6 Memory in exported builds (KI-027)

The experiment of the task (`development/autonomy/evidence/01-stress-corridor/COMMANDS.md` sections 5.5, 5.6
and 6.2) looked for an engine API that reports the memory of the process in an exported release build;
`BenchMemoryProbe.collect()` records every candidate in `memory.process_probe.figures` with its meaning:
`OS.get_static_memory_usage` and its peak, the `Performance` monitors `MEMORY_STATIC`, `MEMORY_STATIC_MAX`
and `MEMORY_MESSAGE_BUFFER_MAX`, `OS.get_memory_info`, the video memory of `RenderingServer` and
`RenderingDevice.get_memory_usage`. No external process is started. Result:

- In the exported release build every engine-allocator figure is 0 and `process_memory_source` is `null`.
  `OS.get_memory_info` describes the whole system, the rendering figures describe video memory: neither is
  the RAM of the process. **No engine API of the pinned engine reports the process RAM in a release build;
  KI-027 stays open.**
- The exported debug build reports it: `os_static_memory_usage` 151,585,815 bytes in the run of 65 s, with
  `process_memory_source` `os_static_memory_usage` (`bench_export_debug/`). **The exported debug build is the
  labelled source of memory and memory growth** of exported builds; the editor binary reports it as well.

### 16.7 Budget comparison of the scenery-only layers

The scenery-only run (`--layers=track,facades,crowd,skyline --simulation=off --hud=off`) is compared with
`resources/benchmark/budget_phase00_greybox_scene.json` by the comparison tool of section 9. The first try
breached `memory.texture_bytes.max` by 90,112 bytes and `memory.video_bytes.max` by 5,070,848 bytes (exit 1;
the greybox corridor has no texture, so that budget left no room for any detail texture). It was resolved by
how the corridor is built, not by its counts or the budget: the sky of the corridor uses a radiance map of
128 instead of the engine default 256 (every scenery surface is rough). The final comparison exits 0 with
`BENCH_BUDGET_OK limits=17 breaches=0` (COMMANDS sections 5.2 and 6.5; KI-058). No budget file and no budget
document was edited. A scenery-only run inside the Phase 00 budgets says nothing about the finished game.

### 16.8 Tests

- `tests/benchmark/test_bench_stress_corridor.gd` (12 cases): the counts of one view of `stress_representative`;
  `stress_heavy` doubles the six scenery counts and nothing else; `--density` scales the same six; the same
  seed gives the same hash and another seed another hash with equal counts; each of the seven layers alone has
  the layer hash and instance count it has among all seven, and the racers off change no other layer; the race
  runs on the simulation at 18 m/s and gives the same state hash twice; the moving hazard follows the tick
  schedule within 0.001 m at three scenario times; the switches turn the race and the HUD off; the effects
  have fixed amounts within the cap; the switch arguments are read and refused with a greybox preset; one
  embedded run through the benchmark scene records the race and the switches; the last line of the capture
  label names the rendering method and driver of the running engine, the build type and the engine version
  (`BenchStressCorridor.configuration_label()`; the twelfth case, added by task `01-renderer-repeat`).
- `tests/environment/test_corridor_tiers.gd` (5 cases): no node of tier B or C has a collider, a physics body
  or a script (`SceneryTiers.violations`); every collider is tier A solid scenery for the camera alone; every
  crowd chunk lies inside one segment (`SceneryTiers.chunk_violations` over `SceneryKit.chunks()`); the checker
  reports every violation of the negative fixture `tests/environment/fixtures/tier_violation.tscn` and a
  crowd chunk that crosses a segment; the scenes of `scenes/track_segments/` have no decorative collider or
  script.
- The greybox corridor keeps its suites and its default composition hash `d95c160cd165...` (section 7).

Each suite builds a corridor once and reuses it, so that the default test run stays under 60 s.

### 16.9 Captures and the composition sheet

The captures of the task (`development/autonomy/evidence/01-stress-corridor/captures/`, `CAPTURES.md`) are
taken with `--capture` at scenario time 6.0 s at 1920x1080 and 1280x720: all layers, the scenery-only
layers, and each of the seven layers alone. The composition sheet
`scenes/capture/stress_corridor_sheet.tscn` (`tools/dev/capture res://scenes/capture/stress_corridor_sheet.tscn -- --size=<1920x1080|1280x720> --commit=<commit>`)
places the all-layers capture and the track, facades, crowd and skyline captures beside the pitch page
`17_live_race.png`, for the separation of near, middle and far scenery only. It is not a comparison of art
with the pitch.

_Added by task `01-renderer-repeat` on 2026-12-25:_ the capture label has a fourth line,
`renderer <method>/<driver> | <editor binary|exported build>, <debug|release> | engine <version>`
(`BenchStressCorridor.configuration_label()`), so that the captures of several renderer configurations and
build types are told apart by the picture itself. The captures of the renderer repeat, one per configuration
of the same moment on the exported release build, are in
`development/autonomy/evidence/01-renderer-repeat/captures/` (`docs/RENDERER_DECISION.md` section 20).

### 16.10 Limits

- A performance prototype: placeholder racers, generated textures, boxes and cards. Its numbers describe this
  corridor on this machine, not the finished game (09 gate step 5 is Phase 08).
- Only the near crowd moves (its shader cheer); the cards, the skyline and the facades are static shells and
  silhouettes. The visibility ranges were chosen when the corridor was built and are not tuned by
  measurement.
- Two racers share a lane in 1380 of 3794 ticks (KI-057). All four run at 18 m/s from one start line, so two
  racers in one lane are drawn in one place; they do not collide with each other, the race stays clean, and
  the capture tick shows four lanes.
- Process RAM of an exported release build is not available from the engine (KI-027, section 16.6).

### 16.11 The per-race record (`races`)

_Added by task `01-performance-baseline` on 2026-12-25 (the full race and the consecutive races of 09;
KI-023)._ After each advance of the warm-up and of the measured interval the benchmark notes a race that began
(`BenchRecorder.note_race_start`); at the start of the measured interval it notes the race in progress, with
`from_start` true only if that race began at or after the start of the interval. `BenchRecorder.races_record()`
writes the key `races` when a race was noted (the stress corridor; the greybox corridor has none):

- `noted`, `complete` (a race is complete when it began at or after the start of the interval and a later race
  began inside it), `first_complete`, `last_complete`, `start_window_seconds` (1.0);
- `per_race[]`: `race`, `begun_seconds`, `from_start`, `complete`, `first_sample`, `frames`, `seconds`,
  `frame_time_ms` (the statistics of section 3.2 over the frames of that race), `first_frame_ms`,
  `start_window_frames` and `start_window_max_ms` (the longest frame that begins inside the first 1.0 s of the
  race), `snapshots`, and for `static_memory_bytes`, `video_memory_bytes`, `node_count` and `object_count` the
  largest and the last snapshot of the race (`max`, `last`);
- `growth_first_to_last_complete`: `<series>_max` and `<series>_last`, the value of the last complete race minus
  that of the first.

Run it with `--warmup=0` and a duration that holds the races wanted: race 1 is then measured from its
countdown, and a race of four on the stress course lasts 3794 ticks (63.23 s), so `--duration=330` holds five
complete races. The static memory reads 0 in a release build (KI-027): run the exported debug build for memory.
**The record counts the recorder's own storage** (24 bytes per frame and the snapshot series), which grows with
the run: in the runs of task `01-performance-baseline` it explains 4,430,300 of the 4,445,596 bytes of growth
from race 1 to race 5 (KI-061; `docs/PERFORMANCE_REPORT.md` entry 2 section 11.3). Tests:
`tests/benchmark/test_bench_races.gd` (3 cases, frames and windows computed by hand).

_Note of 2026-12-26 (task `02-phase02-performance`): the recorder now makes its storage before the first frame,
so the record no longer holds its own growth (KI-061 resolved; section 16.13). A race of four with FLOW lasts
3798 ticks (63.30 s); `--duration=330` still holds five complete races._

### 16.12 The Phase 01 budget file

`resources/benchmark/budget_phase01_stress_corridor.json` (task `01-performance-baseline`;
`docs/PERFORMANCE_BUDGETS.md` section 8) holds the 17 limits of the stress corridor at its budget density 4, for
a 1920x1080 root viewport at render scale 1.0 on the exported release build with the `high` profile. Check a
result with the comparison tool of section 9 and `--budget=res://resources/benchmark/budget_phase01_stress_corridor.json`;
`tests/benchmark/test_bench_budget_phase01.gd` (4 cases) checks its form. The Phase 00 file stays for the greybox
corridor.

### 16.13 The FLOW layers (task `02-phase02-performance`, 2026-12-26)

Additions only; every earlier argument, preset, record key and metric keeps its meaning.

- **Preset `stress_flow`** (`resources/benchmark/preset_stress_flow.tres`): every count of `stress_representative`,
  with the FLOW race (`race_path` = `resources/benchmark/stress_flow_race.tres`), the FLOW effects and the cues on.
  The FLOW race runs the four recorded scripts `resources/maps/stress_scripts/stress_flow_0.tres` to
  `stress_flow_3.tres` on the stress course with its 26 opportunities (`resources/maps/stress_corridor_opportunities.tres`,
  referred to by `resources/maps/stress_corridor_course.tres`), with the FLOW tunables of
  `resources/flow/flow_config.tres` (KI-064). Per race each racer earns 25 grants of FLOW and makes 8 mini-turbos;
  racers 0 and 2 boost 7 times, racers 1 and 3 save for 2 Overdrives. A race lasts 3798 ticks at 60 ticks per
  second, with no hit and no fall, alone and together, at 60 and 120 ticks per second. The Phase 01 race of
  `stress_representative` keeps its motion in every tick on the course with the opportunities (its state hash
  differs from tick 409 on).
- **Tools** (editor binary, `tools/dev/godot --headless -s res://tests/benchmark/<tool>.gd`):
  `write_stress_opportunities.gd` writes the opportunity set from the proxies of the course (26 opportunities;
  20 proxies are none, among them the three moving cars); `record_stress_flow_scripts.gd` records the four scripts
  with the pilot `tests/flow/skill_run_pilot.gd` (`home_lane`) and checks them (`RECORD_SUMMARY scripts=4
  failed=0`), and checks that the Phase 01 race keeps its movement (`PHASE01_CHECK`).
- **Switches:** `--flow-fx` and `--audio` (section 2) decide over the preset; without them the preset decides.
  Entry 3 runs `layers_9_fx` with `--flow-fx=off --audio=off` and `layers_10_flow_fx` with `--audio=off`. With
  `--flow-fx=off` the HUD's FLOW panel is still fed when the simulation and the HUD run; its callouts and boost
  overlay are not.
- **New record keys:** `flow` (FLOW events per racer: grants, perfect actions, qualified Powersteps, mini-turbos,
  boosts, Overdrives), `flow_effects` (nodes, instances, and per effect its cap, instances at the build and at the
  end, drawn at once; `constant`), `audio` (driver, voice cap, `voices_max`, cues played and dropped),
  `phase02_additions` (census of the HUD layer, the HUD feedback, the FLOW effects, the cues and their total: nodes,
  MultiMeshes, instances, mesh surfaces, distinct materials), `recorder_storage` (KI-061), `simulation.step_usec`
  (each tick stepped inside a drawn frame: mean, 99th percentile and longest per tick, mean per drawn frame; fixed
  bins), and `context.flow_fx` and `context.audio` (`not_built` in a greybox run). `network.status` now reads "not
  applicable before Phase 05: no networking exists yet"; the text of earlier files stays valid.
- **KI-061 (resolved):** `BenchRecorder.reserve(duration)` makes the storage of the measured interval before the
  first frame, for 2000 frames per second (`FRAME_RATE_BOUND`) plus 64 frames and one snapshot per 0.25 s plus 8,
  and trims it when the interval ends; `recorder_storage.within_reserve` says whether a sample had to be appended
  beyond it. The per-race memory record (section 16.11) therefore no longer holds the recorder's growth.
- **KI-062 (resolved):** `BenchStressCorridor.on_measure_end` reads `simulation.hazard_visual_error_m` before
  `finish_interval()` steps a tick after the interval.
- **Step cost:** `tests/race/step_cost.gd` adds the workloads `solo_flow` and `four_flow` on
  `stress_flow_race.tres` at 60 and 120 ticks per second (`STEP_COST workload=...` with the FLOW counts of an
  untimed race, `REPLAY_COST workload=...`); headless editor-binary numbers, not frame times.
- **Budget file:** `resources/benchmark/budget_phase02_flow_additions.json` (`docs/PERFORMANCE_BUDGETS.md` section
  9) holds 23 limits of the quantities that Phase 02 adds, for a valid rendering measurement of `stress_flow` on
  the exported release build with the `high` profile. Its limit of `audio.voices_max` (4) comes from 20 s runs; a
  race run of 330 s reaches 5 (KI-070). The counts of the corridor stay limited by the Phase 01 file of section
  16.12, which holds no room for the Phase 02 items (KI-069).
- **Tests:** `tests/benchmark/test_bench_flow_corridor.gd` (4 cases: the FLOW preset and race add only the FLOW;
  the switches decide over the preset; a FLOW corridor records its effects, cues and additions; a FLOW race feeds
  the effects, the HUD and the cues), `test_bench_races.gd` (the reserved storage is used, trimmed and counted),
  `test_bench_stress_corridor.gd` (the hazard is checked before the ticks after the interval),
  `test_bench_result.gd` (the network statuses), `test_bench_budget_phase02.gd` (the form of the file).
- **Repair `02-phase02-performance-fix1-1` (2026-12-26; where it differs from the bullets above, this bullet holds):**
  the FLOW race names benchmark tunables kept under `resources/benchmark/`, so that every FLOW effect is drawn at its
  cap: `flow` = `stress_flow_config.tres` (equal to `resources/flow/flow_config.tres` except
  `powerstep_chain_gap_seconds` 11.0, so that the dodges of the course chain up to charge 3) and the new field
  `effects` of `BenchStressRace` = `stress_racer_effects.tres` (equal to `assets/effects/racer_effects.tres` except
  `spark_rate_hz` and `spark_idle_rate_hz` 100 and `trail_interval_seconds` 0.016; the caps unchanged; null means
  `RacerEffectsConfig.load_default()`). The game's data files are not changed. The four scripts were recorded again
  with the pilot mode `CHAIN_THROUGH` and the boost plan `[100, 0]`: per race each racer earns 25 grants (16 perfect
  actions, 9 qualified Powersteps) and makes 1 mini-turbo, 4 boosts and 1 Overdrive; a race lasts 3802 ticks; the
  recorder prints `EFFECTS_CHECK` lines (a headless model of the drawn counts, not a measurement). New record keys
  under `flow_effects`: `config` (the effects resource) and per effect `drawable_per_racer`, `drawable_all_racers`,
  `at_cap` and `measured_frames_at_cap_all_racers` (a Powerstep charge of N lights N pips of tier N, so the four racers
  can show 4, 8 and 12 lit pips of tiers 1 to 3). The budget file holds `audio.voices_max` 5, from the warm runs at the
  budget density 2 including full races (`races_d2`; KI-070 resolved). New test:
  `test_the_benchmark_tunables_change_only_the_chain_gap_and_the_effect_clocks`. **Its second repair campaign**
  (rule R21 of its `COMMANDS.md` section 12): after the change of KI-071 (the FLOW effects hand each MultiMesh one
  instance buffer per frame; what is drawn is unchanged) every run was repeated on the builds `perf_phase02_fix2`
  and `perf_phase02_fix2_debug`, into `bench2/` and `bench2_debug/` of its evidence folder. The budget density is
  0.5 there, so the race runs at the budget density are `races_d0p5` (`--density=0.5 --warmup=0 --duration=330`);
  the budget file keeps its 23 limits (`audio.voices_max` 5), and entry 3 and section 9 of
  `docs/PERFORMANCE_BUDGETS.md` are composed from its `tables2.md`.
- **Limits:** the cues play through the desktop's audio driver (WASAPI on the reference PC, `Dummy` in a headless
  run); what a person hears is not judged. The tier of the sparks and lit pips is the Powerstep charge of the
  racer (`scripts/racers/racer_effects_model.gd`), not the combo: with the scripts of the repair the four racers
  reach charge 3 inside the measured interval, so the sparks and pips of all three tiers are drawn at their caps
  (R17); with the scripts of task `02-phase02-performance` every chain cashed out at charge 1, so no spark or pip of
  tier 2 or 3 was drawn (sentence corrected on 2026-12-26 by the repair, REV-02-PERF-4).

### 16.14 The Phase 02 diagnostics (task `02-phase02-performance-fix1-2`, 2026-12-26)

Three arguments for finding what a Phase 02 item costs in a stress run (KI-071). They are additions: they stand
outside `BenchArgs.KNOWN` and the switches of section 2, no preset sets them, and without them a run, its record and
its hash are as before. They apply to a stress preset only; with a greybox preset the run stops with `BENCH_ERROR
--phase02-off applies to a stress preset only ...` or `BENCH_ERROR --part-costs and --phase02-toggle apply to a stress
preset only ...` (exit 1). An unknown part name is refused with the list of the parts, and a part named by both
`--phase02-off` and `--phase02-toggle` is refused. A run with any of them is a diagnostic run: no table of entry 3
reads one, and the gate does not judge one.

- **`--phase02-off=<csv>`** (`BenchArgs.PHASE02_PARTS`): `sparks`, `pips`, `trail`, `accent`, `flow_panel`,
  `callouts`, `boost_overlay`, `markers`, `camera_feedback`. The named parts are not drawn and everything else runs as
  without the argument: the FLOW effects of a hidden part are still simulated and their instances still handed over
  (`BenchStressActors.PHASE02_EFFECT_PARTS` names the nodes of each racer: `SparksTier1` to `SparksTier3`, `PipsTier1`
  to `PipsTier3` and `PipsUnlit`, `Trail`, `Accent`); the four HUD parts hide the FLOW panel, the callouts, the boost
  overlay and the offscreen markers; `camera_feedback` makes the camera follow without the boost field of view and
  the shake (`follow_states` instead of `follow_racers`). Record key `phase02_off` (only when a part is named): the
  parts, `camera_feedback`, the hidden nodes and a note.
- **`--part-costs`** (no value): the stress corridor reads `Time.get_ticks_usec()` at the start of each measured
  frame's `advance_to` and after each of its parts (`BenchStressActors.PART_NAMES`: `simulation`, `racers`,
  `anchors`, `camera`, `fx_place`, `flow_effects`, `train`, `hud_state`, `hud_advance`, `markers`, `audio`). The
  storage is made before the first frame for 2000 frames per second of the measured interval plus 64 (as
  `BenchRecorder.reserve`; a frame beyond it is appended and counted). Record key `part_costs`: the frames, the
  reserve, and for each part, for the sum of the parts, for the whole frame (from the start of one `advance_to` to the
  start of the next) and for the rest of the frame (the whole minus the parts: the engine, the rendering and the wait
  for the GPU, the physics, the other nodes) the mean, the nearest-rank p50 and p99, the maximum and the mean over the
  slowest 1 % of the frames (`PART_SLOWEST_SHARE`), in microseconds per frame. Main-thread times only: the GPU time
  of a part is not in them.
- **`--phase02-toggle=<csv>`** (`BenchArgs.PHASE02_TOGGLE_PARTS`: the eight drawn parts of `--phase02-off`, without
  `camera_feedback`): the named parts are drawn in the even blocks of `BenchStressActors.TOGGLE_BLOCK_FRAMES` (64)
  measured frames and hidden in the odd ones, so that one run holds both states; measured frame k (from 0; sample k
  of `--raw-samples` is taken at its start) is drawn with the parts hidden when floor(k / 64) is odd, and the parts
  are drawn again after the measured interval. The render GPU time of the parts is compared between the two kinds of
  block from the per-frame samples of `--raw-samples`. Record key `phase02_toggle`: the parts, `block_frames`, the
  nodes, the number of switches and the rule.
- **Context keys:** `context.phase02_off`, `context.part_costs` and `context.phase02_toggle`, only in a run that gave
  the argument.
- **Use in the repair:** the evidence folder `development/autonomy/evidence/02-phase02-performance-fix1-2/` of the
  task holds the diagnostic builds and runs (`diag_gpu02/`, `diag_gpu02b/`), the analysis script `analyze_diag.gd`
  (per-frame samples; `--toggle` for the toggle blocks) and the per-item table of its `COMMANDS.md` section 4.6.
- **Tests:** `tests/benchmark/test_bench_flow_corridor.gd` checks the parsing of the three arguments (the parts, the
  refusals, the overlap), that `--phase02-off` hides the named nodes of a built FLOW corridor, and `toggle_at` and
  `part_costs_record` on it.
