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
