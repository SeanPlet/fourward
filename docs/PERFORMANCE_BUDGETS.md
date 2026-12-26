# Performance budgets

_Written by task `00-performance-baseline` on 2026-12-23 at commit `6642d28b538f9547ae8e7031bd4db47acf7cea5e`
(the working tree also held this task's uncommitted files). Measurements and their discussion are in
`docs/PERFORMANCE_REPORT.md`; the method is `docs/BENCHMARKING.md`._

**Status.** Every scene budget below is **provisional**. It was measured on a **greybox corridor** (primitive
meshes in flat colours, no textures, no animated athletes, no gameplay, no UI, no audio, no networking), on
**one machine**, with the **editor binary** (build type `debug`); the exported release build was run at the
deciding points only (section 5.4). Nothing here says that the game meets a target.

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_00.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry
of `development/autonomy/DECISIONS.md`; **EV** is `development/autonomy/evidence/00-performance-baseline`;
**the tables** is `EV/tables.md`, written by `EV/check_runs.gd` from the result files. Every table below is
copied from it row by row, and the script checks that each row stands here unchanged.

## 1. Frame-time targets of 09 (invariants, copied unmodified)

09, "Frame-time goals and performance budgets":

> Target 120 FPS at 1080p on the reference PC using a visually faithful recommended preset (8.33 ms/frame); aim
> for 1% low >= 90 FPS, and at least stable 60 FPS on a documented lower-spec configuration/preset
> (16.67 ms/frame; 1% low >= 50 FPS). Until hardware is known report provisional numbers and do not claim targets
> achieved.

| Target | Frame time | 1 % low | Where | Status |
|---|---|---|---|---|
| 120 FPS at 1080p, visually faithful recommended preset | 8.33 ms | at least 90 FPS | The reference PC (section 2) | Not claimed. Only a greybox corridor has been measured |
| At least stable 60 FPS | 16.67 ms | at least 50 FPS | A documented lower-spec configuration and preset | **Unverified, external**: no second machine exists (KI-003) |

These two targets are never changed by a measurement. As a budget file they are
`resources/benchmark/budget_09_reference_targets.json`. 09 also says: "These are proposed engineering targets,
not measured results or hardware requirements", and "Use unbounded FPS with VSync off only for benchmark
comparison; ship sensible user-configurable caps and display settings."

## 2. Reference PC and test configuration

Copied from the result files (the same record in all 113 files of EV; `check_runs.gd` compares them):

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

- **Quality profile:** `high`, the recommended one of the three provisional profiles (the highest profile whose
  representative preset stays inside the unreserved share; report section 5). Its fourteen settings are listed
  in `docs/BENCHMARKING.md` section 6.1 and recorded in every result under `context.quality`.
- **Display refresh and cap:** the display runs at 165.08 Hz; the runs are uncapped with VSync off, which 09
  allows for benchmark comparison only. These are not shipping settings.
- **Test method:** `docs/BENCHMARKING.md` section 5: one process per run, started one after the other with
  `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- <args>`,
  a 5 s warm-up outside every statistic, 20 s measured, at least three warm runs per configuration, the median
  of the warm runs with the min–max spread, cold runs apart, every raw file kept. The exact commands are in
  `EV/COMMANDS.md`.
- **This GPU is far above midrange** (TD-015): meeting a frame-time number here says little about typical
  hardware, which is why each budget must also hold under the four-times-pixel proxy (section 5). The CPU is a
  six-core part of 2017, so the CPU-side numbers are the more conservative ones.
- **The agreement of a representative midrange PC and a lower-spec target with the owner is open.** 09 asks to
  "agree a representative midrange PC and a lower-spec target with the user when available". The owner is away;
  D-025 names both classes by delegated decision as an assumption (midrange: 6-core/12-thread CPU of the
  Ryzen 5 3600 or i5-10400 class, RTX 3060 or RX 6600 class GPU, 16 GB RAM, 1080p; lower-spec: 4-core/8-thread
  CPU, GTX 1650 or GTX 1060 6 GB class GPU, 8 GB RAM, 1080p, a documented Low preset). Neither machine exists
  for this mission; no result for either is claimed (KI-003, KI-004).

## 3. Metric definitions

The definitions are those of the plan, section 7.4, and are documented with their engine APIs in
`docs/BENCHMARKING.md` section 3 (statistics: 3.2; metric-to-API table: 3.3; validity: 3.4). In short:

- **Frame time:** difference of `Time.get_ticks_usec()` between consecutive process frames of the measured
  interval. Percentiles by nearest rank (`sorted[ceil(p * N) - 1]`): always a measured sample.
- **1 % low FPS:** 1000 / (mean of the slowest `ceil(0.01 * N)` frame times in ms). Reported beside p99.
- **Hitches:** frames strictly above 33 ms and strictly above 50 ms.
- **Render CPU ms and render GPU ms:** the measured render times of the root viewport. They overlap in
  wall-clock time and are never added, to each other or to the frame time (09).
- **Counts:** draw calls, primitives and objects in a frame and the node count are engine monitors, read every
  0.25 s; materials, mesh surfaces, lights, particles and colliders are counted once in the built scene tree.
- **Aggregation:** per configuration the nearest-rank median of the valid warm runs with the min–max spread
  (`docs/BENCHMARKING.md` section 5.5). A scene "stays inside" a frame-time limit when that median of the p99
  frame time is at most the limit.

## 4. Reserved share of the frame (A-041)

The benchmark corridor does not contain four animated athletes, gameplay simulation, UI, audio, card effects
or networking. **One half of the 8.33 ms reference frame is reserved for them: 4.165 ms.** The scenery of a
corridor may use the other 4.165 ms, the **unreserved share**. This is assumption **A-041** of
`docs/TECHNICAL_PLAN.md`: a planning assumption, unverified, because none of the six items exists yet. It was
fixed before the density sweep was started (`EV/COMMANDS.md` section 2). Phase 01 measures the simulation, the
placeholder racer and the HUD shell on its corridor and confirms or changes the share through a new entry;
phases 05, 07 and 09 add networking, athletes and card effects.

## 5. Scene budgets (provisional)

### 5.1 Derivation

By the plan, section 7.6, with the rules written down before the measurements (`EV/COMMANDS.md` section 2):
on the recommended profile (`high`), `--density` was doubled from 0.5 at render scale 1.0 and again at render
scale 2.0 (four times the pixels: a **GPU-load proxy, not lower-spec hardware**), three warm runs per point,
until the median p99 frame time exceeded 4.165 ms. The **budget density** is the highest density that stays
inside at both. The limit was reached at both render scales, so the result is not "capacity not reached", and
no safety stop was hit.

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 1.856 (1.770–1.901) | 3.813 (3.785–3.831) | **yes** |
| 1 | 2.006 (1.836–2.179) | 3.839 (3.791–3.839) | **yes** |
| 2 | 2.330 (1.984–2.390) | 3.924 (3.915–3.955) | **yes** |
| 4 | 2.318 (2.255–2.647) | 4.043 (4.038–4.064) | **yes** |
| 8 | 2.551 (2.507–2.848) | 4.253 (4.169–4.258) | no |
| 16 | 3.386 (3.199–3.615) | not run | not established: not run at render scale 2.0 |
| 32 | 5.028 (4.978–5.109) | not run | no |

**The budget density is 4.** `--density` multiplies the six scenery counts of the representative preset
(facade fronts, overhead structures, banners, tree crowns, spectators, skyline towers) and nothing else.
The margin at render scale 2.0 is small (0.122 ms at density 4; density 8 exceeds by 0.088 ms). The full sweep
tables with means, 1 % lows and render times are in the report, section 9.

### 5.2 The budgets

A budget is **the largest value that any warm run at density 4 recorded** for that quantity: the three runs
at render scale 1.0 and the three at render scale 2.0 for the counts, the three runs at render scale 1.0 for
the two memory values (a render scale of 2.0 changes the render targets, table of section 5.3). The
representative composition (density 1, nine warm runs) is shown beside it with the same rule. Nothing is
interpolated or extrapolated.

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

**Result files.** Budgets: `EV/bench/density_4_scale1_warm1.json`, `density_4_scale1_warm2.json`,
`density_4_scale1_warm3.json`, `density_4_scale2_warm1.json`, `density_4_scale2_warm2.json` and
`density_4_scale2_warm3.json`. Representative composition: `EV/bench/quality_high_warm1.json` to `_warm3.json`,
`layers_7_fx_warm1.json` to `_warm3.json` and `baseline_repeat_warm1.json` to `_warm3.json` (one configuration,
run in three blocks). All of them are listed in `EV/bench/INDEX.md`.

How to read the table:

- **A row with "no" in the last column was not varied by the sweep.** Materials, texture memory, lights,
  shadow-casting lights, particles and colliders are the same at every density, so their budget equals the
  representative value. It means "this many were present in every run that stayed inside the share". **No
  capacity was established for them**; "100 %" does not mean that a limit was reached. A second light, more
  emitters or more materials need a new measurement by the same method before they are inside a budget.
- **Texture memory is render targets and engine textures only.** The corridor has no art texture, so no
  texture budget for art can be derived yet (`docs/BENCHMARKING.md` section 11). The number is what the
  1920x1080 buffers of the `high` profile occupy.
- **Draw calls alone are a weak budget here.** They grow slowly with density (308 at density 1, 397 at 4, 505
  at 32) because the scenery is instanced, while primitives grow from 58,872 to 1,635,198 and the objects in a
  frame from 683 to 13,153. A scene is inside the budget only if it is inside all rows.
- **"Primitives" is the engine monitor `Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME`.** It is not the
  triangle count of the meshes in view: for the same composition it reads 58,872 with the `high` profile,
  45,109 with `medium` and 40,576 with `low`, so it counts every pass (shadow splits, depth pre-pass). The
  offline API reference of this engine build has no description of the monitor; its exact unit is
  **unverified**. 09's "triangles" budget is expressed in this monitor until a better count exists.
- **Colliders:** the corridor holds static and animatable bodies only; `Performance.PHYSICS_3D_ACTIVE_OBJECTS`
  read 0 in every run. An "active colliders" budget (09) cannot be derived before simulated bodies exist; the
  two rows are the census of the scene tree.
- The p99 frame time is judged against the unreserved share (4.165 ms): the representative composition has
  2.006 ms at render scale 1.0 and 3.839 ms under the proxy; the budget density has 2.318 ms and 4.043 ms.

### 5.3 Memory by render scale

| Path in the result | Density 4 at render scale 1.0: the budget | Density 4 at render scale 2.0: the proxy, not a budget | Density 1 at render scale 1.0 | Density 1 at render scale 2.0 |
|---|---|---|---|---|
| `memory.video_bytes.max` | 377,622,528 (360.1 MiB) | 1,166,069,760 (1112.1 MiB) | 377,622,528 (360.1 MiB) | 1,166,069,760 (1112.1 MiB) |
| `memory.texture_bytes.max` | 330,371,072 (315.1 MiB) | 1,048,301,568 (999.7 MiB) | 330,371,072 (315.1 MiB) | 1,048,301,568 (999.7 MiB) |
| `memory.buffer_bytes.max` | 28,115,672 (26.8 MiB) | 98,618,072 (94.0 MiB) | 28,031,960 (26.7 MiB) | 98,534,360 (94.0 MiB) |
| `memory.static_bytes.max` | 147,628,168 (140.8 MiB) | 147,531,548 (140.7 MiB) | 137,134,780 (130.8 MiB) | 136,891,496 (130.5 MiB) |

Video memory is what the engine reports, not what the driver holds; static memory is the engine allocator, not
the memory of the process. Static memory is no budget row: the exported release build reports 0 for it
(report section 11), so a gate on an exported build could not check it.

### 5.4 The budget density on the exported release build

TD-020 takes gate numbers from an exported release build once an export works. The exported build
(`Windows Desktop` preset, official 4.8.stable release template) was run at the deciding points, by a rule
written before the runs that could only confirm or lower the budget density (`EV/COMMANDS.md` section 8.1):
density 4 has a median p99 of 2.199 ms at render scale 1.0 and 4.073 ms at render scale 2.0 (inside), density 8
at render scale 2.0 has 4.300 ms (exceeds). **The budget density 4 stands on both builds.** The numbers are in
the report, section 11, in a table of their own (`EV/bench_exported/INDEX.md`). The full sweep, and therefore
every count above, comes from the editor binary.

### 5.5 Machine-readable budget file

`resources/benchmark/budget_phase00_greybox_scene.json` (schema `fourward.benchmark.budget/1`, marked
provisional) holds the unreserved share as the limit of `frame_time_ms.p99` and the 16 counts of section 5.2.
A test (`tests/benchmark/test_bench_tools.gd`) checks its form, and `check_runs.gd` checks that each limit
equals the value of the runs. Use:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<result.json> --budget=res://resources/benchmark/budget_phase00_greybox_scene.json
```

Exit code 0 inside the budget, 1 on a breach. The tool checks one run and does not check its conditions: the
file applies to a 1920x1080 root viewport at render scale 1.0 on the reference PC. The comparison of a
representative result against it is quoted in the report, section 12.

## 6. Provisional status and the Phase 01 condition

Every budget of section 5 is provisional, for these reasons: greybox content; an estimate of the composition
read by eye from concept art; "one view = one block of 160 m" is a decision of the harness; one machine; the
reserved share is an assumption; the sweep varied scenery instance counts only.

**Phase 01 confirms or refines each budget by the same method** on its representative corridor (real segment
kit, fake skyline and crowd tiers, the placeholder racer, the simulation and the HUD shell running): a sweep
of the scenery amount on the recommended profile at 1920x1080 and at render scale 2.0, three warm runs per
point, judged on the median p99 frame time against the unreserved share that is in force then, on an exported
release build (TD-020), with the cost of the reserved items measured instead of assumed.

- A budget is **confirmed** when that sweep gives a budget point whose counts are at or above the values of
  section 5.2.
- A budget is **refined** when the sweep gives other counts: the new counted values replace the old ones, with
  their result files, in a new dated section of this document. This is the only way a scene budget changes,
  upward or downward.
- Quantities that this sweep did not vary (materials, textures, lights, particles, colliders) get their first
  real budget from the Phase 01 measurement.

## 7. Change control

- **Budgets are never relaxed to pass a gate.** 09: "Do not add next content batch if a reproducible regression
  breaches the agreed budget; resolve the regression or record a blocked performance gate. During leave,
  neither the implementer nor reviewer may approve a relaxation of the established budgets to pass a gate."
- A regression that breaches a budget is **fixed**, or the gate is **recorded as blocked**. There is no third
  outcome.
- The frame-time targets of section 1 never change. The reserved share changes only through a new `A-nnn`
  entry that rests on measured cost of the reserved items, never to make a failing scene pass.
- A scene budget changes only through a new derivation by the method of section 5.1 (section 6), recorded here
  with its result files and with the old values kept. Editing a number without such a derivation is a
  relaxation.
- Every gate compares its runs with the previous gate and with the budget file by the comparison tool
  (`docs/BENCHMARKING.md` section 9) and stores the output as evidence.

## 8. Phase 01 derivation on the stress corridor (dated 2026-12-25)

_Added by task `01-performance-baseline` on 2026-12-25 at commit `e98fd610897856a86596e2adb1651ac917481be9`
(the working tree also held this task's uncommitted files; `docs/PERFORMANCE_REPORT.md` entry 2 section 1).
Sections 1 to 7 above are unchanged: the targets of section 1, the reserved share of section 4, the Phase 00
values of section 5.2 and the rules of sections 6 and 7 stand as written. This section is the "new dated
section" of section 6._

Short names in this section: **EV2** is `development/autonomy/evidence/01-performance-baseline`; **entry 2** is
`docs/PERFORMANCE_REPORT.md` entry 2; **R1** to **R12** are the rules of `EV2/COMMANDS.md` section 2, written
before the first measured run. Every table row below is a row of `EV2/tables.md`, which `EV2/check_runs.gd`
writes from the result files, and the script checks that.

### 8.1 What was measured, and how

- **Corridor:** the representative stress corridor of Phase 01 (`docs/BENCHMARKING.md` section 16; preset
  `stress_representative`): tier A track kit with the moving hazard, tier B facades and near crowd, tier C
  crowd cards and skyline, and the reserved items that Phase 01 has, all running: four placeholder racers on
  the race simulation at 60 ticks per second, the follow camera, the HUD shell and capped effects.
- **Build and conditions:** the exported release build (TD-020) `builds/perf_baseline/perf_baseline.exe`,
  Forward+ on D3D12 (TD-043), 60 ticks per second (TD-041), 1920x1080, VSync off, no frame cap, seed
  20261222, 5 s warm-up and 20 s measured, the reference PC of section 2 (the same machine record).
- **Method of section 6, as written:** on the recommended profile (`high`: the highest profile whose
  representative composition stays inside the unreserved share, R5), `--density` doubled from 0.5 at render
  scale 1.0 and again at render scale 2.0, one cold run and three warm runs per point, each point judged on
  the median of its warm p99 frame times against the unreserved share in force, with the cost of the reserved
  items measured (R6) before the sweep was judged. 104 runs in all, every one valid at its first attempt; the
  sweep and the budgets are in entry 2 sections 8 and 10.

### 8.2 The reserved share

| Reserved item | Medians compared | p99 ms | Frame mean ms | Render CPU ms | Render GPU ms |
|---|---|---|---|---|---|
| The four placeholder racers (on the kinematic stand-in) | `layers_6_racers` − `layers_5_train` | +0.398 | +0.2346 | +0.0832 | +0.0360 |
| The simulation (the race of four, stepped) | `layers_7_simulation` − `layers_6_racers` | +0.002 | +0.0094 | +0.0019 | +0.0004 |
| The HUD shell | `layers_8_hud` − `layers_7_simulation` | +0.431 | +0.1447 | +0.0587 | -0.0008 |
| The effects (10 emitters, 376 particles) | `baseline` − `layers_8_hud` | +0.131 | +0.1216 | +0.0240 | -0.0022 |
| **All four reserved items (R6)** | `baseline` − `layers_5_train` | +0.962 | +0.5103 | +0.1678 | +0.0334 |
| Bound from the spreads (R6) | largest `baseline` p99 − smallest `layers_5_train` p99 | +1.011 | – | – | – |

The measured cost of the reserved items that exist is 0.962 ms of p99 (bound 1.011 ms), below the 4.165 ms of
section 4. **A-053 confirms the reserved share of one half on this measured cost: the unreserved share in force
stays 4.165 ms.** The share is not lowered: audio, card effects, networking and the final athletes do not exist,
and the 3.203 ms that the measured items leave stay an unverified planning reserve for them. The frame-time
targets of section 1 are unchanged.

### 8.3 The sweep and the budget density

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

**The budget density of the Phase 01 corridor is 4**, by the rule of section 5.1: the highest density at which
that point and every lower point stay inside the unreserved share at both render scales. At render scale 1.0
the capacity was not reached up to density 64, the last point of R7; at render scale 2.0 density 4 stays inside
by 0.083 ms and density 8 exceeds by 0.002 ms. It is the same budget density as in Phase 00 (section 5.1), and
its margin is narrow again (KI-029).

### 8.4 Each budget confirmed or refined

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

- **The rule (section 6, R8).** The Phase 01 value of a row is the largest value that any warm run at the budget
  density recorded: the three runs at render scale 1.0 and the three at 2.0 for the counts, the three at 1.0
  for the two memory rows; nothing is interpolated or extrapolated. A row is **confirmed** when that value is
  at or above its Phase 00 budget of section 5.2 and **refined** when it is below; in both cases the counted
  value of the Phase 01 corridor is its budget for that corridor, and the Phase 00 value stays in section 5.2.
- **Confirmed:** distinct materials, video memory, lights, shadow-casting lights, particle emitters, particles.
  **Refined:** draw calls (mean and highest), primitives (mean and highest), objects in a frame, mesh surfaces,
  texture memory, nodes, collision shapes, physics bodies.
- **First measured budget** for the quantities that Phase 00 did not vary: distinct materials, texture memory,
  lights, shadow-casting lights, particle emitters, particles, collision shapes and physics bodies. The Phase 01
  sweep did not vary them either (last column "no"): each value means "this many were present in every run that
  stayed inside the share", **no capacity was established for them**, and "100 %" does not mean that a limit
  was reached. Adding any of them needs a new measurement by the same method (KI-058 for textures). Texture
  memory now includes the four generated detail textures of the corridor (57,344 bytes at full size); the
  corridor loads no texture file.
- Mesh surfaces and nodes changed with density on the greybox corridor and do not on the stress corridor,
  whose `--density` scales instance counts inside chunks of a fixed number.
- **Result files:** `EV2/bench/density_4_scale1_warm1.json` to `_warm3.json` and `density_4_scale2_warm1.json` to
  `_warm3.json`; the representative composition `EV2/bench/baseline_warm1.json` to `_warm3.json`; all in
  `EV2/bench/INDEX.md`.

### 8.5 Memory by render scale

| Path in the result | Density 4 at render scale 1.0: the budget | Density 4 at render scale 2.0: the proxy, not a budget | Density 1 at render scale 1.0 | Density 1 at render scale 2.0 |
|---|---|---|---|---|
| `memory.video_bytes.max` | 394,166,272 (375.9 MiB) | 1,182,613,504 (1127.8 MiB) | 394,166,272 (375.9 MiB) | 1,182,613,504 (1127.8 MiB) |
| `memory.texture_bytes.max` | 310,738,944 (296.3 MiB) | 1,028,669,440 (981.0 MiB) | 310,738,944 (296.3 MiB) | 1,028,669,440 (981.0 MiB) |
| `memory.buffer_bytes.max` | 30,663,108 (29.2 MiB) | 101,165,508 (96.5 MiB) | 30,453,828 (29.0 MiB) | 100,956,228 (96.3 MiB) |

Static memory stays no budget row: the release build reports 0 for it (KI-027).

### 8.6 Machine-readable budget file

`resources/benchmark/budget_phase01_stress_corridor.json` (schema `fourward.benchmark.budget/1`, marked
provisional) holds the unreserved share in force (4.165 ms) as the limit of `frame_time_ms.p99` and the 16
Phase 01 values of section 8.4, in the order of the Phase 00 file. `tests/benchmark/test_bench_budget_phase01.gd`
checks its form, and `check_runs.gd` checks that each limit equals the value of the runs
(`BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 provisional=true`, `EV2/COMMANDS.md` section 7.2).
`resources/benchmark/budget_phase00_greybox_scene.json` stays unchanged, for the greybox corridor. Use:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<result.json> --budget=res://resources/benchmark/budget_phase01_stress_corridor.json
```

| Runs | Budget file | Runs checked | Runs inside every limit | Limits breached |
|---|---|---|---|---|
| `baseline` warm runs | `budget_phase01_stress_corridor.json` | 3 | 3 | none |
| `density_4_scale1` warm runs | `budget_phase01_stress_corridor.json` | 3 | 3 | none |
| `density_4_scale2` warm runs (render scale 2.0) | `budget_phase01_stress_corridor.json` | 3 | 0 | `memory.texture_bytes.max`, `memory.video_bytes.max` |
| `baseline` warm runs | `budget_09_reference_targets.json` | 3 | 3 | none |

The file applies to a valid rendering measurement of the stress corridor on the reference PC, on an exported
release build, at a 1920x1080 root viewport and render scale 1.0 with the `high` profile; the runs at render
scale 2.0 breach the two memory limits by construction. The tool run on `EV2/bench/baseline_warm2.json` gives
`BENCH_BUDGET_OK limits=17 breaches=0` with exit status 0 (`EV2/COMMANDS.md` section 7.3; entry 2 section 10.3).

### 8.7 What is in force, and what stays provisional

- For the stress corridor, and for the representative scenes of Phase 01, the budgets in force are the Phase 01
  values of section 8.4 and the file of section 8.6, judged against the unreserved share of 4.165 ms. The Phase
  00 values (section 5.2 and its file) are kept as the budgets of the greybox corridor.
- Every Phase 01 value is **provisional**: placeholder racers on a temporary rig, a HUD shell without final art,
  no FLOW, audio, card effects or networking, generated textures and prototype scenery, one machine, a reserved
  share whose larger part (3.203 ms) is still assumed, a sweep that scales scenery instance counts only, and a
  narrow margin at the budget point (KI-029). A later derivation by the same method (section 6) confirms or
  refines them when that content exists; it is recorded in a new dated section, with these values kept.

### 8.8 No relaxation

| Rule | What it judges | Measured | Outcome |
|---|---|---|---|
| R9 (1) | `baseline` stays inside the unreserved share | 2.562 ms | inside |
| R9 (2) | The budget density is at least 1 | 4 | yes |
| R9 (3) | `baseline` against the reference-PC numbers of 09 (mean frame time at most 8.33 ms, 1 % low at least 90 FPS), medians | mean 1.6300 ms, 1 % low 346.78 FPS | inside both numbers, for this corridor on this PC and build; not a statement that the game meets a target |
| R9 (4) | Representative results against `budget_phase01_stress_corridor.json` | 3 of 3 warm `baseline` runs inside all 17 limits | no breach |

No breach of section 7 was found, so nothing had to be fixed and the performance gate is not recorded as
blocked for a breach. No target of section 1, no value of section 5.2 and no limit of
`budget_phase00_greybox_scene.json` was edited. These statements are limited to the prototype corridor, the
reference PC and the exported release build; they do not say that the game meets a target of 09.

## 9. Phase 02 additions of the FLOW corridor (dated 2026-12-26)

_Added on 2026-12-26 by task `02-phase02-performance`, written again the same day by its repair
`02-phase02-performance-fix1-1` after the independent review (REV-02-PERF-1 to -5), and written a third time the
same day by the follow-up repair `02-phase02-performance-fix1-2` (decision D-029), before any of them was committed.
The third repair campaign was measured at commit `03bc28aa10e0f529f6db56ccdad520eb70d3f15f` (the working tree also
held the uncommitted files of the three tasks; `docs/PERFORMANCE_REPORT.md`, entry 3 addendum, section 1). Sections
1 to 8 above are unchanged: the targets of section 1, the reserved share of section 4, the Phase 00 values of
section 5.2, the rules of sections 6 and 7 and the Phase 01 values of section 8 stand as written, and so do
`budget_phase00_greybox_scene.json`, `budget_phase01_stress_corridor.json` and `budget_09_reference_targets.json`.
This section budgets only the quantities that Phase 02 adds to the stress corridor (the FLOW effects, the HUD of
this commit and the cues), by the method of section 6._

Short names in this section: **EV** is `development/autonomy/evidence/02-phase02-performance-fix1-2` (the third
repair campaign); **EVF1** is `development/autonomy/evidence/02-phase02-performance-fix1-1` (the first and second
repair campaigns, superseded; section 9.8); **EV3** is `development/autonomy/evidence/02-phase02-performance` (the
first campaign, superseded); **the addendum** is the entry 3 addendum of `docs/PERFORMANCE_REPORT.md`; **R1** to
**R14** are the rules of `EV3/COMMANDS.md` section 7, **R16** to **R20** those of `EVF1/COMMANDS.md` section 3,
**R21** that of its section 12 and **R22** that of `EV/COMMANDS.md` section 6.2, each written before the runs it
judges. Every table row below is a row of `EV/tables3.md`, which `EV/check_runs.gd` writes from the result files of
the third repair campaign, and the script checks that.

### 9.1 What was measured, and how

- **Corridor:** the stress corridor with FLOW (`docs/BENCHMARKING.md` section 16.13; preset `stress_flow`): every
  count of `stress_representative` (section 8.1), with the four racers on the race simulation with FLOW on
  recorded scripts that use perfect actions, Powerstep chains up to charge 3, mini-turbos, boosts and an Overdrive
  at 26 opportunities of the course, the FLOW effects drawn at their caps in every tier (rule R17; the benchmark
  tunables of `resources/benchmark/stress_flow_race.tres`), the FLOW feedback of the HUD and the cues.
- **Build and conditions:** the exported release build (TD-020) `builds/perf_phase02_fix3/perf_phase02_fix3.exe`
  of the third repair campaign (rule R22: exported after the change of `EV/COMMANDS.md` section 5, which animates
  the FLOW effects on the GPU from per-instance birth data and writes their instance data only at births and
  deaths, and caches two measures of the offscreen markers; it changes no cap, count, drawn instance or gameplay
  value), Forward+ on D3D12 (TD-043), 60 ticks per second (TD-041), 1920x1080, VSync off, no frame cap, seed
  20261222, 5 s warm-up and 20 s measured (race runs: 0 s and 330 s), the reference PC of section 2 (the same
  machine record as in sections 5 and 8).
- **Method of section 6, as written:** on the recommended profile (`high`, R5), `--density` doubled from 0.5 at
  render scale 2.0 until the first point that does not stay inside the unreserved share, and at render scale 1.0
  up to the last density run at render scale 2.0; one cold run and three warm runs per point; each point judged
  on the median of its warm p99 frame times against the unreserved share in force; the cost of the reserved items
  measured (R6) before the sweep was judged. By R22, written before the export, a point whose median of its first
  three warm p99 values lay from 3.669 to 4.661 ms (within the spread between sessions measured before the rule)
  got six more warm runs in two later blocks, the last in a later worker session, and was judged on the median of
  all nine; no limit and no statistic changed. 144 runs in all (140 release, 4 debug), every one valid at its first
  attempt, none repeated or dropped; the addendum, sections 3 and 8.

### 9.2 The reserved share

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

The measured cost of the reserved items that exist, with FLOW and the FLOW effects at their caps, is 1.432 ms of
p99 (bound 1.542 ms), below the 4.165 ms of section 4. **The reserved share of A-053 stands: the unreserved share in
force stays 4.165 ms.** The 2.733 ms that the measured items leave stay an unverified planning reserve for card
effects, networking and the final athletes. The frame-time targets of section 1 are unchanged.

### 9.3 The sweep and the budget density

| Density | p99 ms at render scale 1.0 | p99 ms at render scale 2.0 (GPU-load proxy) | Inside 4.165 ms at both |
|---|---|---|---|
| 0.5 | 3.056 (3.037–3.120) | 3.920 (3.892–3.998) | **yes** |
| 1 | 2.995 (2.974–3.095) | 3.955 (3.841–4.122) | **yes** |
| 2 | 3.054 (3.015–3.243) | 4.015 (3.982–4.063) | **yes** |
| 4 | 3.067 (3.058–3.108) | 4.091 (4.031–4.320) | **yes** |
| 8 | 3.058 (3.007–3.118) | 4.245 (4.236–4.267) | no |

**The budget density of the FLOW corridor is 4**, by the rule of section 5.1 with R22: at render scale 2.0 the
points from density 0.5 to 4 were close points, and each stays inside by the median of its nine warm p99 values
(density 4 by 0.074 ms); density 8 exceeds by 0.080 ms; at render scale 1.0 every point up to density 8 stays
inside. This equals the budget density 4 of the Phase 01 corridor (section 8.3): **under the render-scale 2.0
proxy no sweep point at density 4 or below exceeds the unreserved share** (R9 item 3 holds). The breach of the
second repair campaign (density 1 at render scale 2.0, 4.221 ms; section 9.8) is not seen: that point reads 3.955
ms (3.841 to 4.122 ms) in nine warm runs. The margins stay narrow: before the rule was written, one diagnostic build
read 0.496 ms more median p99 of one configuration in one session than in another (KI-029; the addendum, section 3). **The gate is still not
passed**, by R19 item 3 (section 9.6). The Phase 01 values of section 8 and their budget density are not changed.

### 9.4 The budgets of the quantities that Phase 02 adds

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

- **The rule (section 6, R8 as amended by R18 before the runs; R21 item 6 with R22).** The budget of each quantity
  is the largest value that any warm run at the budget density recorded: the three runs at render scale 1.0, the
  first three at 2.0 and the three full race runs `races_d4` (330 s, five complete races each); nothing is
  interpolated or extrapolated. The largest of the six 20 s runs, that of the three race runs and that of the six
  extra warm runs of the close point at the budget density (R22) stand beside it. Every value is marked **first
  measured budget**. All but one did not change with `--density` or with the length of the run (last column), so
  each means "this many were present in every run that stayed inside the share": **no capacity was established
  for them**. Adding an effect, a node, a material or a voice needs a new measurement by the same method.
- **The voices at once.** `audio.voices_max` is 4 in every 20 s run and 5 in every race run (at density 1 and 4; no
  cue dropped, cap 8), so its budget is **5**, as in the second repair campaign (REV-02-PERF-1; KI-070).
- **The distinct materials** are 24, not 36: since the change of `EV/COMMANDS.md` section 5 the FLOW effects of a
  racer have one shader material for the three spark tiers, one for the trail and the band, and one material for
  each of the four pip effects (6 per racer). The other 21 values equal those of the second repair campaign. A
  lower count raises no limit.
- **Not budgeted here:** the per-frame cost of the additions (draw calls, primitives, objects in a frame, video
  and texture memory, frame time). It is reported as the layer differences of the addendum, section 5, and the
  additions of its section 10, not as a budget (KI-069).
- **Result files:** `EV/bench3/density_4_scale1_warm1.json` to `_warm3.json`, `density_4_scale2_warm1.json` to
  `_warm3.json` (and `_warm4.json` to `_warm9.json` beside) and `races_d4_warm1.json` to `_warm3.json`; the FLOW
  corridor at density 1: `EV/bench3/baseline_warm1.json` to `_warm3.json` and `races_warm1.json` to `_warm3.json`;
  all in `EV/bench3/INDEX.md`.

### 9.5 Machine-readable budget file

`resources/benchmark/budget_phase02_flow_additions.json` (schema `fourward.benchmark.budget/1`, marked
provisional) holds the 23 values of section 9.4 and nothing else; the counts of the corridor stay limited by
`budget_phase01_stress_corridor.json`. `tests/benchmark/test_bench_budget_phase02.gd` checks its form, and
`check_runs.gd` checks that each limit equals the value of the runs (`PHASE02_FILE_CHECK limits=23
equal_to_the_runs=23 provisional=true`). Use:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<result.json> --budget=res://resources/benchmark/budget_phase02_flow_additions.json
```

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

- The file applies to a valid rendering measurement of the FLOW corridor (preset `stress_flow`, FLOW effects and
  cues on, the benchmark tunables of `stress_flow_race.tres`) on the reference PC, on an exported release build,
  with the `high` profile. A run with `--flow-fx=off` or `--audio=off` holds no FLOW effect or no cue. Every warm
  run of `baseline`, of the budget density (all nine at render scale 2.0) and of both race configurations is
  inside every limit (exit status 0).
- The Phase 01 file reports breaches on every run that holds an item of Phase 02, because its limits hold no room
  for them (KI-069). By R9 item 5 and R19 (the addendum, sections 4.6 and 10) every breach of the warm runs of
  `p01_composition`, `baseline` and the Phase 01 composition at density 4 is accounted for by the census of the
  additions and the growth of the HUD. Of the 30 breaches of the warm runs of `density_4_scale1`, one is not
  accounted for by the additions measured at density 4 (R19 item 3; section 9.6).

### 9.6 What is in force, and what stays provisional

- For the FLOW stress corridor: the unreserved share of 4.165 ms; for the Phase 01 quantities, the Phase 01
  values of section 8.4 and their file, read with the accounting of R19 while the file has no room for the Phase
  02 items (KI-069); for the quantities that Phase 02 adds, the values of section 9.4 and the file of section 9.5.
  The Phase 00 values stay the budgets of the greybox corridor.
- **The performance gate of Phase 02 is not passed** (R20; the addendum, sections 4.6 and 14; KI-071): by R19
  item 3, the highest draw calls of one warm run at density 4 and render scale 1.0 (`density_4_scale1_warm3`: 311
  against the Phase 01 limit 285) are not accounted for by the additions measured at density 4 (+24), by 2 draw
  calls. R9 items 1 to 4 have no breach. The values of this section are first measured budgets of the additions,
  not a statement that the FLOW corridor keeps the scenery budget of Phase 01.
- Every value of this section is **provisional**: placeholder racers on a temporary rig, a HUD without final art,
  synthesised cues, effect clocks of the benchmark that are faster than the shipped ones (so the caps are
  reached), one machine, a reserved share whose larger part (2.733 ms) is still assumed, a sweep that scales
  scenery instance counts only and narrow margins at the deciding points (KI-029). A later derivation by the same
  method (section 6) confirms or refines them, in a new dated section, with these values kept.

### 9.7 No relaxation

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

No limit of sections 1 to 8, of the Phase 00 and Phase 01 files or of the 09 targets was edited, and no count of
the corridor was changed; this section is an addition. R19 item 3 counts a breach, and the gate is recorded as not
passed instead of changing any rule or limit after the runs. These statements are limited to the prototype
corridor, the reference PC and the exported release build; they do not say that the game meets a target of 09.

### 9.8 The earlier campaigns (superseded)

- **The first campaign** (task `02-phase02-performance`, `EV3/tables.md`) came from a FLOW race whose effects
  never reached their caps in tiers 2 and 3 (REV-02-PERF-3) and from 20 s runs only: budget density 4 (density 4
  at render scale 2.0 inside by 0.034 ms), a cost of the reserved items of 1.310 ms, and the same 22 counts as the
  second repair campaign with `audio.voices_max` 4.
- **The first repair campaign** (`EVF1/tables.md`, builds `perf_phase02_fix`, before the first change of KI-071)
  measured every configuration with the effects at their caps: budget density 2 (density 4 at render scale 2.0
  above the share by 0.037 ms), a cost of the reserved items of 1.783 ms, and the same 23 values as the second
  repair campaign; its gate was blocked as well.
- **The second repair campaign** (`EVF1/tables2.md`, builds `perf_phase02_fix2`, after the first change of KI-071):
  budget density 0.5 (density 1 at render scale 2.0 above the share by 0.056 ms: median warm p99 4.221 ms, a breach
  of R9 item 3), a cost of the reserved items of 1.579 ms, and 23 values equal to those of section 9.4 except the
  two counts of distinct materials (36); its gate was blocked (D-029 scheduled this repair).

The third repair campaign measured every configuration again on new builds; its values above replace them. The
result files of the earlier campaigns stay unchanged (`EV3/bench/`; `EVF1/bench/`, `EVF1/bench_debug/`,
`EVF1/bench2/` and `EVF1/bench2_debug/`).
