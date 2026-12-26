# Entry 3 (2026-12-26): Phase 02 performance of the stress corridor with FLOW on the exported release build

## 1. Scope of this entry

- **Date and commit.** Measured and written on 2026-12-26 by task `02-phase02-performance` (gate criterion G6 of
  the plan). `git rev-parse HEAD` gave `0f4f098661e720d166e7da1e10c9f52aaa86adb9` during all runs and while this
  entry was written. **The working tree also held this task's uncommitted files.** During all runs: the additions
  to the benchmark harness (`scripts/benchmark/`: `benchmark.gd`, `bench_args.gd`, `bench_census.gd`,
  `bench_corridor.gd`, `bench_index.gd`, `bench_preset.gd`, `bench_recorder.gd`, `bench_result.gd`,
  `bench_stress_actors.gd`, `bench_stress_corridor.gd`, `bench_stress_race.gd`), the data of the FLOW corridor
  (`resources/benchmark/preset_stress_flow.tres` and `stress_flow_race.tres`;
  `resources/maps/stress_corridor_opportunities.tres`, `resources/maps/stress_scripts/stress_flow_0.tres` to
  `stress_flow_3.tres`, and `resources/maps/stress_corridor_course.tres`, which now refers to the opportunities),
  their tools and suites (`tests/benchmark/write_stress_opportunities.gd`, `record_stress_flow_scripts.gd`,
  `test_bench_flow_corridor.gd`, `test_bench_races.gd`, `test_bench_result.gd`, `test_bench_stress_corridor.gd`;
  `tests/flow/skill_run_pilot.gd`), the FLOW workloads of `tests/race/step_cost.gd` and the evidence folder (the
  log, sections 3, 5 and 8.1). Changed after the last rendered run: a defect of `tests/race/step_cost.gd` (the
  log, section 10.1; it runs on the editor binary only), the evidence tools,
  `resources/benchmark/budget_phase02_flow_additions.json` with its suite
  `tests/benchmark/test_bench_budget_phase02.gd`, this entry with the preamble sentence and the dated note after
  entry 2, section 9 of `docs/PERFORMANCE_BUDGETS.md`, and the updates of `docs/BENCHMARKING.md`,
  `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md`. The supervisor's own ledger files under
  `development/autonomy/` were modified as well. `project.godot` and `export_presets.cfg` did not differ from the
  commit (the log, sections 8.2 and 17). Both builds were exported after the last change of the harness and before
  the first measured run; no script, scene or resource that the builds load changed after the export.
- **What was measured.** The stress corridor of the benchmark harness with FLOW (preset `stress_flow`;
  `docs/BENCHMARKING.md` section 16.13): every count of `stress_representative`, the corridor of entry 2 (tier A
  track kit with the moving hazard, tier B facades, overhead structures, banners, trees and the near crowd, tier C
  crowd cards and a skyline in two depth layers, four placeholder racers on a temporary rig (TD-039), the follow
  camera, the HUD of this commit and the capped effects of Phase 01), and the items of Phase 02. The four racers
  run the real `RaceSimulation` with FLOW at 60 ticks per second through `SimulationDriver`, on four recorded
  scripts that earn FLOW and use perfect actions, Powerstep, mini-turbos, boosts and Overdrives at the 26
  opportunities authored on the course. The FLOW effects of task `02-flow-hud-feedback` run at their caps
  (sparks and pips in three tiers, trails, accents, the boost field of view and shake, callouts, speed lines and
  flash, offscreen markers), and the cues of task `02-flow-audio-cues` play through the audio driver of the
  desktop. It is a performance prototype with temporary assets: no AI, no card effects, no networking, no final
  athletes, no production art. One machine, the reference PC (section 2). **Every gate number comes from the
  exported release build** (TD-020); the exported debug build ran one configuration, as the labelled memory
  source (KI-027). The editor binary ran the tools and `tests/race/step_cost.gd`, whose numbers stand in one
  table labelled "headless editor binary" (section 5.4).
- **What this entry does not say.** It does not say that the game meets a target of 09. Every statement below is
  limited to the prototype corridor, the reference PC and the build type that its table names. The lower-spec
  and midrange targets of 09 are unverified (section 15).
- **Runs.** 116 measured runs, each a process of its own: 112 on the exported release build (28 configurations,
  the 25 of rule R4 and the 3 of rule R15, each with one cold run and three warm runs) and 4 on the exported
  debug build (`races_debug`: one cold run, three warm runs). Every run ended with exit status 0 and `valid=true`
  at its first attempt. No run failed, none was invalid, none was repeated, none was dropped (`RUN_INTEGRITY
  files=116 problems=0 not_counted=0`, the log sections 13.4 and 17). Every result file is kept and indexed:
  `EV/bench/INDEX.md` (100 files), `EV/bench_r15/INDEX.md` (12 files) and `EV/bench_debug/INDEX.md` (4 files).
  Two preflight runs of 3 s (`EV/preflight/`) checked both builds before the first measured run; they are not
  measurements and enter no table.
- **How to read a cell.** `median (min–max)` over the warm runs of one configuration; the median is taken by
  nearest rank, so it is always a measured run. Cold runs stand in tables of their own. Release and debug numbers
  stand in tables of their own, except the lists of facts that hold in both builds (the FLOW events, the end
  hashes, the effects at their caps and the cues, section 4) and two lists of instrument facts (sections 11.5 and
  12); their rows or titles name the build.

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_02.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry
of `development/autonomy/DECISIONS.md`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **EV** is
`development/autonomy/evidence/02-phase02-performance`; **EV2** is
`development/autonomy/evidence/01-performance-baseline` (entry 2); **the log** is `EV/COMMANDS.md`; **R1** to
**R14** are the rules of the log, section 7, written before the export and before the first measured run, and
**R15** is the rule of the log, section 13, written after the outcome of R9 item 5 was known and before any run
of its own (section 4.6); **the tables** is `EV/tables.md`, written by `EV/check_runs.gd` from the result files.
Every table of sections 2 to 13 is copied from it unchanged by `EV/compose_docs.gd`, and `check_runs.gd` checks
that every table row of this entry and of section 9 of `docs/PERFORMANCE_BUDGETS.md` is one of its rows
(`DOCUMENT_CHECK`, the log section 17). The **unreserved share** is 4.165 ms: one half of the 8.33 ms frame of 09
(A-041, confirmed by the measured cost of the reserved items in A-053 and again in section 5.3).

## 2. Hardware and configuration

{{TABLE Hardware and configuration (the same record in all 116 result files)}}

- The record is the same in all 116 result files (`check_runs.gd` compares them: `same_machine_record=116/116`).
- **Renderer:** Forward+ on D3D12, the project configuration (TD-043). **Tick rate:** 60 ticks per second
  (TD-041).
- **The GPU is far above midrange** (TD-015); a frame time measured here says little about typical hardware.
  The CPU is a six-core part of 2017.
- Uncapped runs with VSync off are for comparison only (09); they are not shipping settings.
- Quality profile: `high` unless a table names another (provisional profiles, `docs/BENCHMARKING.md` section
  6.1); each result records its settings under `context.quality`.
- **The cues** play through WASAPI, the audio driver of the desktop, in every run with the cues on
  (`audio.driver`). What a person hears is not judged by this entry (KI-007).
- **The builds.** `builds/perf_phase02/perf_phase02.exe` (release) and
  `builds/perf_phase02_debug/perf_phase02_debug.exe` (debug) were exported from the `Windows Desktop` preset with
  the official 4.8.stable templates by the engine command of A-042 (`tools/dev/godot --headless --export-release
  "Windows Desktop" builds/perf_phase02/perf_phase02.exe`, and `--export-debug` for the debug build; the log
  section 8.2). The wrapper `tools/dev/export` was denied by the permission rules of the session (KI-030). Both
  builds are started with `tools/dev/run_build` through the boot hand-over (`-- --run=benchmark`, TD-042),
  without an `override.cfg`. The folder `builds/` is not committed; every result file was copied into EV and
  compared with its source by SHA-256 (the log sections 11 and 13.2).

## 3. Method

The method is `docs/BENCHMARKING.md`: definitions in section 3, the procedure in section 5, the aggregation rule
in section 5.5, the tools in section 9, exported builds in section 12, the stress corridor in section 16 and its
FLOW layers in section 16.13. In short:

- **One process per run**, started one after the other, never two at a time:
  `tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --run=benchmark --preset=stress_flow [<arguments of the configuration>] --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=<cold or warm> --label=<name> --out=results/<name>.json`
  (`--out=results/r15/<name>.json` for the runs of R15). The cold run of a configuration adds
  `--clear-shader-cache` and comes before its three warm runs. The log quotes each of the 116 commands with its
  `BENCH_RESULT` line (sections 9 and 13.1).
- **A 5 s warm-up outside every statistic, then 20 s measured**; the race runs measure 330 s from scenario time
  0 (section 11). Frame time is the difference of `Time.get_ticks_usec()` between consecutive process frames;
  percentiles by nearest rank; 1 % low FPS is 1000 / (mean of the slowest 1 % of the frame times in ms); hitches
  are frames above 33 ms and above 50 ms. Render CPU ms and render GPU ms are the measured render times of the
  root viewport; they overlap in time and are never added, to each other or to the frame time.
- **Rules written before the measurements** (the log, section 7): build and conditions (R1), runs and
  aggregation (R2), the limit in force and what "stays inside" means: the median of the warm p99 frame times is
  at most the limit (R3), the configurations (R4), the recommended profile (R5), the reserved items (R6), the
  density sweep (R7), the quantities that Phase 02 adds (R8), regression and breach (R9), the races and KI-061
  (R10), the simulation cost (R11), the comparisons (R12), the hardware statement (R13) and the moving-hazard
  check (R14). **R15** (the log, section 13) was written after the tables script had counted five breaches of
  the Phase 01 file that R9 item 5 does not account for, and before any run of its own; it adds three
  configurations at density 4 and an accounting of the additions at that density, and it changes no limit,
  budget, target or count (section 4.6). No other rule was written or changed after a number that it judges was
  seen.
- **The new layers.** `--flow-fx` builds and feeds the FLOW effects of the four racers and the FLOW feedback of
  the HUD; `--audio` builds the cues. Both are on in the preset `stress_flow` and off in every other preset, so
  every existing preset, argument and metric keeps its meaning (`docs/BENCHMARKING.md` section 16.13). The
  default Phase 00 composition keeps its hash: a headless probe of the default preset reads
  `d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad`, with the FLOW effects and the cues
  `not_built` (the log section 17; a probe, not a measurement).
- **Order:** `baseline`, `p01_composition`, the ten layer configurations, `quality_medium`, `quality_low`,
  `res_720p`, `density_1_scale2`, the sweep at render scale 2.0, the sweep at render scale 1.0, `races`,
  `races_debug`, then the three configurations of R15 (`d4_p01_composition`, `d4_layers_9_fx`,
  `d4_layers_10_flow_fx`). All 116 scenes became ready between 04:59:53 and 07:06:16 UTC on 2026-12-26
  (`RUN_WINDOW`, the log section 13.4).
- **Checks on every result file** (`check_runs.gd`): rendering method and driver, VSync, frame cap, ticks per
  second, profile, preset, layers, the switches `--simulation`, `--hud`, `--flow-fx` and `--audio`, density,
  applied render scale, viewport and window size, seed, warm-up, duration, label, run kind and build type as the
  configuration says; `valid_render_measurement` true; the window had the focus at the start and at the end of
  the measured interval and in every snapshot; the same machine record in all files; no two runs overlapped in
  time (the smallest gap between two runs is 3.657 s); each command and each `BENCH_RESULT` line stands exactly
  once in the log; and, where the items run, the FLOW record (no hit, no fall, one end hash per configuration),
  the effects constant at their caps, the driver of the cues and the recorder inside its reserve (KI-061). No
  run outside the race runs had a frame above 33 ms in its measured interval (section 11.5).
- **Capture:** `EV/captures/baseline.png`, taken by `baseline_warm3` after its measured interval (`--capture`;
  it changes no number). It shows the corridor at scenario time 6.0 s (tick 360; race clock 00:03.000) at
  1920x1080: the followed racer, Echo, in fourth place with its trail and sparks drawn behind it, the standings,
  the FLOW panel, the speed (065 km/h), the race progress and the label "PROTOTYPE | TEMPORARY ASSETS:
  performance prototype of the stress corridor, placeholder racers, not production art | ... | preset
  stress_flow | ... | simulation on | HUD on | FLOW fx on | audio on | ... | renderer forward_plus/d3d12 |
  exported build, release | engine 4.8-stable (official)". It shows the prototype composition; it is not
  evidence of art quality.

## 4. The baseline configuration

Preset `stress_flow`, all seven layers, simulation, HUD, FLOW effects and cues on, density 1, profile `high`,
1920x1080, render scale 1.0, exported release build: the warm runs `baseline_warm1` to `_warm3` (the cold run
`baseline_cold1` stands in section 9).

### 4.1 The metric list of 09

{{TABLE The metric list of 09: `baseline`, warm runs, exported release build}}

- **CPU and GPU time.** The process time monitor is a per-second maximum of the engine monitor; the render CPU
  and GPU times are the measured render times of the root viewport. No platform profiler was available
  (KI-006); every value is the engine's own.
- **RAM.** The release build reports 0 for the engine allocator (KI-027). The memory of the process per race
  comes from the exported debug build, in tables labelled so (section 11.3).
- **Colliders.** The racers run on the project's own simulation (TD-004); no collider was active in the physics
  engine and no collision pair was found in any snapshot.
- **New rows of this entry:** the voices of the cues playing at once (section 4.4) and the simulation step inside
  rendered frames (section 5.4).
- **Pipeline compilations inside the measured interval: 2 in each warm `baseline` run.** In the cold runs (section
  9) every configuration with the FLOW effects compiled 2 pipelines inside its measured interval (`quality_low`:
  1) and every configuration without them 0; entry 2 had none in its `baseline` runs and in its cold runs. No
  frame of these runs reached 33 ms
  (the longest frame of the warm `baseline` runs is 4.676 to 5.017 ms). Which draw compiles them after the 5 s
  warm-up was not examined (section 14).
- **Network rates** are not applicable before Phase 05. The result files now say so in those words ("not
  applicable before Phase 05: no networking exists yet"); the files of entry 2 still name Phase 00 (KI-062, its
  second finding, resolved).

### 4.2 The FLOW race and the end of the simulation

{{TABLE FLOW events per racer and the end of the simulation, `baseline` and the race runs}}

{{TABLE End state hash by configuration (every run with the simulation on, cold and warm)}}

- **The racers run the FLOW economy.** In every 20 s run each racer earns 9 grants of FLOW (for 6 perfect actions
  and 3 qualified Powersteps) and makes 2 mini-turbos; racers 0 and 2 spend their FLOW on 3 boosts, racers 1 and 3
  save it for one Overdrive each. In the 330 s of a race run (five complete races and the start of a sixth) each
  racer earns 129 grants; racers 0 and 2 boost 36 times, racers 1 and 3 make 10 Overdrives. Per complete race the
  scripts give each racer 25 grants, 8 mini-turbos and 7 boosts or 2 Overdrives (the log, section 5). No run had
  a hit or a fall.
- **The end state hash is the same in every run of a configuration**, cold and warm, in both builds: one
  distinct hash per configuration. Every 20 s configuration of `stress_flow` ends at tick 1500 with
  `028697a037b13db5`, whatever its density, profile, viewport, render scale, HUD, FLOW effects or cues: the
  simulation reads none of them. The race runs end at tick 19800 with `0062ac2eb9f01257` in the release and the
  debug build. A race of four with FLOW lasts 3798 ticks (63.30 s) at 60 ticks per second (the log, section 5).
- **The Phase 01 race** (`p01_composition`, `d4_p01_composition`) ends with `0df40f960ff48989`. On the course with
  the 26 opportunities its four scripts earn no FLOW event and no hit, finish at the same ticks and keep the same
  motion in every tick (`PHASE01_CHECK ... same_motion_every_tick=true ... verdict=same movement`, the log section
  5); the state hash differs from tick 409, when the racers first come near an opportunity (not examined
  further).
- The composition hash of `stress_flow` is that of `stress_representative` (`9ce9234277b4...` at density 1): the
  FLOW effects and the cues are counted in `phase02_additions` (section 4.5), not in the composition hash.

### 4.3 The FLOW effects at their caps

{{TABLE The FLOW effects at their caps (all 68 runs with the FLOW effects on, both builds)}}

- The 68 runs are the four runs of each of the 17 configurations with the FLOW effects on (64 release runs and
  the 4 debug runs). Each effect is a set of MultiMesh instances built at its cap for every racer when the
  corridor is built; the instance count at the build equals the count at the end of every run
  (`flow_effects.constant` true in all 68): **the particle total of each effect is constant at its cap**, 496
  instances on 40 nodes for the four racers.
- "Drawn at once" is the largest number of instances of an effect that the four racers drew at one time in any
  run: up to 72 of the 96 sparks of tier 1, all 80 trail instances, up to 26 of the 80 accents, up to 4 of the 12
  pips of tier 1 and all 12 unlit pips. **No run drew a spark or a pip of tier 2 or 3**: the combo of the recorded
  scripts stays at tier 1. Their instances exist at their caps and are counted, but what they cost when drawn is
  not measured (sections 14 and 15).
- The boost field of view and shake, the callouts, the speed lines and flash and the offscreen markers are not
  instanced effects; they run whenever the FLOW events feed them (from `layers_10_flow_fx` on, section 5).

### 4.4 The cues

{{TABLE The cues (every configuration with the cues on, cold and warm runs, both builds)}}

- The 15 configurations with the cues on play the same cues in every run, because the FLOW events that trigger
  them come from the simulation: 17 cues in a 20 s run with at most 4 voices at once, 248 cues in a race run of
  330 s with at most 5 voices at once, of the cap of 8. No cue was dropped in any run.
- **The race runs reach 5 voices at once, one more than the limit of `audio.voices_max` in the new Phase 02 budget
  file** (4, derived from the 20 s runs at the budget density by R8; section 10.3, KI-070).

### 4.5 The census of the Phase 02 additions

{{TABLE Census of the Phase 02 additions, warm runs (`phase02_additions`)}}

- **The HUD layer has 96 nodes** in every configuration with the HUD, against 61 nodes of the HUD shell of entry 2
  (section 5.2 there). 28 of them are the feedback of task `02-flow-hud-feedback` (callouts, boost overlay,
  offscreen markers), which the race HUD now builds in every race, also in the Phase 01 composition where no FLOW
  event occurs.
- **The FLOW effects add 40 nodes**, 36 MultiMeshes with 496 instances, 36 mesh surfaces and 36 distinct
  materials; **the cues add 9 nodes** (the AudioManager and its voices). The total (77 nodes in `baseline`) is the
  feedback, the effects and the cues; the HUD layer is listed beside it and is not added to it.

### 4.6 The rules applied

{{TABLE The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build}}

**No breach of R9 is counted, and this rests on R15.** Items 1 to 4 of R9 are inside: `baseline` (3.000 ms) and
the Phase 01 composition at this commit (2.584 ms) stay inside the unreserved share, every sweep point up to
density 4 stays inside at both render scales, and the medians of `baseline` are inside both reference-PC numbers
of 09 (for this corridor, on this PC and build; not a statement that the game meets a target). Item 5, as
written before the runs, counts 60 breaches of `budget_phase01_stress_corridor.json` in the warm runs of
`p01_composition`, `baseline` and `density_4_scale1`, and accounts for 55 of them by the Phase 02 additions it
names, all measured at density 1; **5 rows of `density_4_scale1` are not accounted for** (the mean primitives of
all three runs and the mean objects of two; section 10.2). R15 was written after that count was known and
before any of its runs (the log, section 13): it measures the Phase 01 composition and the two FLOW steps at
density 4. All 18 breaches of `d4_p01_composition` are accounted for by its own census and the HUD growth, so
**no Phase 01 quantity grew at density 4**, and all 30 breaches of `density_4_scale1` are accounted for by the
additions measured at density 4: the five rows are the per-frame cost of the FLOW race at that density (+117
primitives at density 4 against -9 at density 1). Because R15 came after the outcome of R9 item 5, both tables
stand unchanged in section 10.2, and the gate review judges whether R15 reads R9 fairly. The gate is therefore
not recorded as blocked for a performance breach; this says nothing about the finished game.

Two findings stand beside the rules and are not breaches of R9: **KI-061 is resolved** (last row: the recorder's
storage is made before the first frame, and the static memory of the debug build grows by 15,440 bytes from race
1 to race 5, read directly; section 11.3), and **the race runs exceed one limit of the new Phase 02 file**
(`audio.voices_max`, 5 against 4; section 10.3, KI-070). The second is not a regression of a budget that was in
force during the runs: no budget of voices existed before this task, Phase 01 had no cues, the cap of the cues is
8 and no cue was dropped, and the race runs stay inside the unreserved share. The limit stays 4, as R8 gives it.

## 5. Layer by layer, and the cost of the reserved items

09, step 2 of the benchmark process: the scenery layers one by one (track, facades, crowd, skyline, the moving
hazard), then the reserved items one by one (the four racers, the simulation, the HUD, the effects of Phase 01,
the FLOW effects, the cues). `layers_5_train` is all scenery with no reserved item; `baseline` is all of it. With
`--simulation=off` the racers move on the kinematic stand-in of the harness instead of the race simulation; with
`--flow-fx=off` no FLOW effect is built and the HUD's callouts and boost overlay are not fed (its FLOW panel is,
whenever the simulation and the HUD run); with `--audio=off` no cue is built (`docs/BENCHMARKING.md` sections
16.4 and 16.13).

### 5.1 The configurations

{{TABLE Layer by layer, warm runs, exported release build}}

### 5.2 What each step adds

{{TABLE What each step adds (differences of the medians above), exported release build}}

### 5.3 The cost of the reserved items (R6)

{{TABLE The cost of the reserved items (R6), exported release build}}

How to read it:

- **The reserved items with FLOW cost 1.310 ms of p99** (0.7615 ms of mean frame time); the bound from the spreads
  is 1.471 ms. Both are below the 4.165 ms that A-041 reserves, so by R6 **the reserved share of A-053 stands**:
  4.165 ms reserved, 4.165 ms unreserved. The 2.855 ms of the share that the measured items leave stay an
  unverified planning reserve for card effects, networking and the final athletes; the cues are now measured.
  The frame-time targets of 09 are unchanged.
- **The HUD of this commit is the largest item** (+0.580 ms of p99, +0.1643 ms of mean frame time; entry 2: +0.431
  and +0.1447 ms), with its FLOW panel fed: +0.0631 ms of render CPU time, no render GPU time, 97 objects in a
  frame, 96 nodes and 31,985,664 bytes of video memory.
- **The FLOW effects are the second** (+0.307 ms of p99, +0.2491 ms of mean frame time). They add 39 objects and 4
  draw calls in a frame and 10,878,976 bytes of video memory, +0.0264 ms of render CPU time and no render GPU
  time: most of their cost lies outside the measured render times of the viewport; where exactly was not
  profiled (KI-006).
- **The simulation with FLOW adds +0.048 ms of p99 and +0.0127 ms of mean frame time** (entry 2: +0.002 and
  +0.0094 ms without FLOW), inside the spread of one configuration (section 5.4 has its cost per tick).
- **The cues add -0.022 ms of p99 and -0.0048 ms of mean frame time**: nothing that three runs resolve; they add 9
  nodes, no draw call and no video memory.
- The differences are differences of medians of three runs. Steps below about 0.05 ms of p99 are not resolved by
  three runs.

### 5.4 The simulation inside rendered frames, and its step and replay cost

**Inside rendered frames, exported release build (R11 b).** `simulation.step_usec` times every tick that the
driver steps inside a drawn frame:

{{TABLE The simulation inside rendered frames (R11 b), warm runs, exported release build}}

- One tick of the four racers with FLOW took 199.67 to 204.52 µs on average (1.2 % of the 16.67 ms tick), with a
  99th percentile of 367 to 423 µs and a longest tick of 882 to 1629 µs. Spread over the drawn frames that is 16.6
  to 23.1 µs per frame; `baseline` has more per frame because it draws fewer frames per second.

**Headless editor binary (R11 a; not frame times, not the exported build).** `tests/race/step_cost.gd`, run once
after the rendered runs with nothing else running, and a second time after the fix of a defect of the tool (the
log, sections 10.1 and 10.2; a deviation from "once" of R11), beside the Phase 01 numbers of
`development/autonomy/evidence/01-race-simulation/step_cost.log`:

{{TABLE Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)}}

- **With FLOW, a step of the four racers costs 161.05 µs at 60 ticks per second and 155.32 µs at 120** (0.97 % and
  1.86 % of the tick interval); one racer 42.81 and 40.85 µs. A restore and replay of 30 ticks of the four racers
  costs 4666 µs (p95 11214, max 12589) at 60 and 5163 µs (p95 11143, max 12867) at 120 ticks per second; every
  replay ends in the state of the first run (`wrong_replays=0`). The snapshot of four racers is 1633 bytes
  (Phase 01: 969).
- On the greybox course of Phase 01 (no opportunity) the step of four scripted racers costs 81.59 µs at 60 and
  78.30 µs at 120 ticks per second, against 71.09 and 68.54 µs in Phase 01: about 10 µs more per step with the
  code of Phase 02.
- These are headless numbers of a debug build of the editor with nothing drawn; they are not compared with the
  cost inside rendered frames above, which is measured differently. No budget of the step cost exists; the cost
  inside the frame is part of the layer step of section 5.3.

## 6. Quality profiles, warm runs

{{TABLE Quality profiles, warm runs, exported release build}}

- All three profiles stay inside the unreserved share; by R5 the recommended profile is `high`, the highest one,
  and the sweep ran on it.
- **`low` on the reference PC is a labelled proxy, not lower-spec hardware.** The lower-spec target of 09 (16.67
  ms, 1 % low of at least 50 FPS on a documented lower-spec configuration) stays **unverified**: no second machine
  exists (D-025, KI-003).
- Against entry 2 each profile has 0.44 to 0.52 ms more p99 (section 13): the FLOW items cost about the same in
  every profile, on the CPU side.

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

{{TABLE 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build}}

- **At render scale 1.0 the pixel count does not set the frame time**, as in entry 2: 1280x720 and 1920x1080 have
  the same frame mean within 0.011 ms (1.9075 and 1.8973 ms) while the render GPU time falls from 0.8873 to
  0.5456 ms. At render scale 2.0 (four times the pixels of 1920x1080) the render GPU time is 2.7444 ms and the
  frame mean 3.1996 ms. Read from the engine's own counters (no profiler, KI-006): at render scale 1.0 the frame
  is limited on the CPU side, under the proxy by the GPU.
- Render scale 2.0 is a GPU-load proxy on this machine, not lower-spec hardware (R13).

## 8. Density sweep

R7 applies `docs/PERFORMANCE_BUDGETS.md` sections 5.1 and 6: on the recommended profile `high`, on the FLOW
corridor with every reserved item running (all seven layers, simulation, HUD, FLOW effects and cues),
`--density` doubled from 0.5 at render scale 2.0 until the first point that does not stay inside, and at render
scale 1.0 up to the last density run at render scale 2.0; one cold and three warm runs per point, each judged on
the median of its warm p99 frame times against 4.165 ms. The density-1 points are `baseline` and
`density_1_scale2`. `--density` scales the six scenery counts of the preset and nothing else.

### 8.1 Summary

{{TABLE Density sweep (R7): median warm p99, exported release build}}

**The budget density of the FLOW corridor is 4**, the same as in entry 2, by the rule of R7: the highest density
at which that point and every lower point stay inside at both render scales. At render scale 2.0 density 4 stays
inside by 0.034 ms (entry 2: 0.083 ms) and density 8 exceeds by 0.084 ms (entry 2: 0.002 ms), which ends the
sweep there; the three runs at density 4 under the proxy spread from 4.111 to 4.144 ms, all inside. At render
scale 1.0 every point up to density 8 stays inside (3.000 to 3.133 ms); densities 16 to 64 were not run (R7: they
cannot change the budget density). The margin at the budget point is narrower than in entry 2 (KI-029). The
rule was applied as written; nothing is interpolated or extrapolated.

### 8.2 Render scale 1.0

{{TABLE Density sweep at render scale 1.0, warm runs, exported release build}}

### 8.3 Render scale 2.0 (GPU-load proxy)

{{TABLE Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build}}

- The scenery is instanced: from density 0.5 to 8 the draw calls grow from 271 to 275 and the objects in a frame
  from 396 to 400, while the primitives grow from about 51,600 to 193,000. Nodes (566) do not change with density.
- At render scale 1.0 the p99 stays between 3.000 and 3.133 ms while the render GPU time grows from 0.8757 to
  1.0369 ms: the frame is limited on the CPU side there. Under the proxy the render GPU time grows with every
  doubling, and the p99 with it.

## 9. Cold runs, separately

One cold run per configuration (`--clear-shader-cache`, before its warm runs). The cold numbers enter no
decision.

{{TABLE Cold runs, separately, exported release build (one per configuration, before its warm runs)}}

- **A cold run compiled as many pipelines before the measured interval as the warm runs** of its configuration.
  `--clear-shader-cache` therefore did not reproduce a first start with an empty driver cache (as in entries 1
  and 2); what a player's first launch costs stays unverified.
- **With the FLOW effects, 2 pipelines are compiled inside the measured interval** (1 in `quality_low`), in the
  cold runs and in the warm runs alike (section 4.1); no cold run had a frame above 33 ms.
- **Every configuration becomes ready later than in entry 2**: warm medians of 1115 to 1166 ms against 957 to 996
  ms, also `layers_1_track`, whose scene holds no item of Phase 02 (1124 against 973 ms). So the delay does not
  come from the Phase 02 items of the scene; its cause was not examined (section 14).
- The longest cold start-up values (first frame 112.6 ms of `quality_low`, worst warm-up frame 81.2 ms of
  `density_0p5_scale2`) lie before the measured interval, as the like values of entry 2 did (104.5 and 88.0 ms,
  the same two configurations).

## 10. The budgets

No budget, target or limit was edited by this task, and no count of the corridor was changed. The budgets in
force for the corridor are `budget_phase01_stress_corridor.json` (the Phase 01 values of
`docs/PERFORMANCE_BUDGETS.md` section 8, with the unreserved share as its frame-time limit) and the 09 numbers
of `budget_09_reference_targets.json`. The Phase 01 file holds the counts of the Phase 01 composition with no
room for an added item (entry 2 section 14 item 6), so the tool reports a breach for every item that Phase 02
adds to the scene; R9 item 5 and R15 separate those additions from the Phase 01 quantities (KI-069). The
quantities that Phase 02 adds get their own first measured budgets by R8 (section 10.3; section 9 of
`docs/PERFORMANCE_BUDGETS.md`).

### 10.1 Runs against the budget files

{{TABLE Runs against the budget files (the tool's own verdict), exported release build}}

- **`budget_phase01_stress_corridor.json`** (the log section 14.2): every warm run of `p01_composition` breaches
  `memory.video_bytes.max` (394,297,344 against 394,166,272 bytes) and `nodes.count.max` (517 against 482), and
  nothing else: the HUD feedback of this commit (section 4.5). Every warm run of `d4_p01_composition` breaches six
  limits (the log section 13.3), every warm `baseline` run eight, every warm run of `density_4_scale1` and
  `density_4_scale2` ten, each with `frame_time_ms.p99` inside (`baseline` 2.977 to 3.059 ms, `density_4_scale2`
  4.111 to 4.144 ms); exit status 1 each. The values are those of the accounting tables of section 10.2. At render
  scale 2.0 the two memory limits are breached by construction, as in entry 2: the file applies to render scale 1.0.
- **`budget_09_reference_targets.json`** (the log section 14.3): the three warm `baseline` runs give
  `BENCH_BUDGET_OK limits=2 breaches=0` with exit status 0 (mean FPS 524.93 to 529.77 against at least 120; 1 %
  low 296.74 to 306.27 FPS against at least 90): inside both numbers, for this corridor on this PC and build.
- **`budget_phase02_flow_additions.json`** (the log sections 14.4 and 17.1): the warm runs of `baseline` and of the
  budget density give `BENCH_BUDGET_OK limits=23 breaches=0` with exit status 0. The three warm race runs give
  `BENCH_BUDGET_BREACH limits=23 breaches=1` with exit status 1: `audio.voices_max max 4 5 -1 BREACH` (section
  10.3). The output on the second warm `baseline` run:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=10499 hash=9ce9234277b4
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
audio.voices_max                                     max 4      3        +1      ok
phase02_additions.total.nodes                       max 77     77         0      ok
phase02_additions.total.multimesh_instances        max 496    496         0      ok
phase02_additions.total.mesh_surfaces               max 36     36         0      ok
phase02_additions.total.distinct_materials          max 36     36         0      ok
BENCH_BUDGET_OK limits=23 breaches=0
```

### 10.2 The breaches of the Phase 01 file and their accounting (R9 item 5, R15)

R9 item 5 (written before the runs) accounts for a breach of the Phase 01 file by the Phase 02 additions of the
same row: a census row by the census of the additions in the same result (and, for nodes, the growth of the HUD
layer beyond its 61 nodes of Phase 01), a per-frame or memory row by the layer differences that add them,
measured at density 1. Accounted for means value − additions ≤ limit.

{{TABLE R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row}}

R15 (written after the five rows marked **no** above were known, before its runs) measures the same accounting at
density 4:

{{TABLE R15 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5}}

{{TABLE R15 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4}}

{{TABLE What the FLOW items add at density 1 and at density 4 (R15), differences of the medians of warm runs, exported release build}}

{{TABLE The configurations of R15 beside their density-1 counterparts and entry 2, warm runs, exported release builds}}

- **No Phase 01 quantity grew at density 4.** The Phase 01 composition of this commit breaches the Phase 01 file
  at density 4 only by its census additions and the growth of the HUD (value − additions: draw calls 265 and 283
  against 267 and 285, highest primitives 135,354 against 135,392, objects 333 against 346, video memory
  392,724,480 against 394,166,272 bytes, nodes 482 against 482).
- **The share that grows with density is the FLOW race**, not the boost field of view: with its FLOW panel fed
  it adds +117 mean primitives at density 4 against -9 at density 1, while the FLOW effects add +292 and +280. The
  followed racer moves otherwise in the FLOW race than in the Phase 01 race (lane changes of Powerstep, boosts and
  mini-turbos), so the follow camera sees the scenery that `--density` scales from other places in the same 20 s;
  this is read from the medians, not measured frame by frame.
- The Phase 01 composition changed from entry 2 to entry 3 by +22 primitives, +1 object and +1 draw call at
  density 1 and at density 4 (the HUD of this commit), inside the HUD growth of R9 item 5.

### 10.3 The quantities that Phase 02 adds (R8)

{{TABLE The quantities that Phase 02 adds (R8): largest value of the warm runs at the budget density 4}}

- By R8 (the rule of `docs/PERFORMANCE_BUDGETS.md` section 6), the budget of each quantity is the largest value
  that a warm run at the budget density recorded (`density_4_scale1` and `density_4_scale2`, three runs each),
  marked "first measured budget". Every one is the same at every density of the sweep, so each means "this many
  were present in every run that stayed inside the share"; **no capacity was established for them**.
- They are written to `resources/benchmark/budget_phase02_flow_additions.json` (23 limits, provisional; schema
  `fourward.benchmark.budget/1`), with the suite `tests/benchmark/test_bench_budget_phase02.gd`; `check_runs.gd`
  checks that each limit equals the value of the runs (`PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23
  provisional=true`). Section 9 of `docs/PERFORMANCE_BUDGETS.md` records them; its sections 1 to 8, the Phase 00
  and Phase 01 files and the 09 targets stay unchanged.
- **The voices at once of a full race exceed the limit (KI-070).** `audio.voices_max` is 4 in every warm run at
  the budget density and 3 to 4 at every point of the sweep, all 20 s runs; the four race runs of 330 s reach 5
  (the debug race runs too), so the tool reports that one limit as breached on each warm race run (section 10.1).
  The 20 s interval of the sweep does not reach the largest overlap of cues of a full race. The limit stays 4:
  R8 was written before the runs, and no rule is changed after its numbers are seen. The next derivation measures
  a full race at the budget density before it confirms or refines this limit.
- The per-frame cost of the additions (draw calls, primitives, objects in a frame, video and texture memory,
  frame time) is reported as the layer differences of section 5 and the additions of section 10.2, not as a
  budget (KI-069).

## 11. A full race and five consecutive races

R10: `races` on the release build (one cold run, three warm runs) and `races_debug` on the debug build (the
same), each with `--warmup=0 --duration=330`. The measured interval begins at scenario time 0, so race 1 is
measured from its countdown. A race of four with FLOW lasts 3798 ticks (63.30 s) and starts again in place:
races 1 to 5 are complete in every run, and race 6 begins at about 316.5 s and is cut by the end of the interval.
Per race the recorder keeps its frames, the longest frame that begins inside its first 1.0 s, and the largest and
the last snapshot of static memory, video memory, nodes and objects (`docs/BENCHMARKING.md` section 16.11). Since
this task the recorder's storage for the whole interval is made before the first frame and trimmed at its end
(KI-061; `recorder_storage` of each result, last column of the growth tables). The whole-run statistics include
the start-up of the scene and stand in these tables only.

### 11.1 Release build, warm runs

{{TABLE Race runs, whole run, warm runs, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, warm runs, exported release build}}

{{TABLE Growth from the first to the last complete race, warm runs, exported release build}}

- **The full race (race 1, from its countdown to the frame before race 2):** p99 2.953 to 3.045 ms in the three
  warm runs; its longest frame lies in its first second each time (30.709, 31.354 and 31.770 ms).
- **Hitches:** no frame over 33 ms and none over 50 ms in the three warm release runs.
- **Start stall:** the scene became ready 1127 to 1155 ms after the start of the process, its first frame took
  54.452 to 55.311 ms (outside the measured interval), and the longest frame of race 1's first second took 30.709
  to 31.770 ms (KI-043).
- **Restart stalls:** races 2 to 6 start again in place. The longest frame of their first second took 6.278 to
  7.718 ms; the longest frame of any of these races was 9.252 ms. No restart is a hitch.
- **Memory per race (release):** video memory 384.4 MiB in race 1 and 384.5 MiB from race 2 on (+131,072 bytes,
  once, as in entry 2); 566 nodes in every race; 3515 to 3518 objects in every complete race. The cut race 6
  holds at most 3134 objects (cause not examined); from race 1 to race 5 neither nodes nor objects grow. Static
  memory reads 0 (KI-027).

### 11.2 Release build, cold run

{{TABLE Race runs, whole run, cold run, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, cold run, exported release build}}

{{TABLE Growth from the first to the last complete race, cold run, exported release build}}

- The cold run has the only frame over 33 ms of the release race runs: 34.947 ms, inside the first 1.0 s of race
  1; none over 50 ms, none in races 2 to 6.

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, warm runs, exported debug build}}

- **KI-061 is resolved.** The recorder now makes its storage for the whole interval before the first frame (for
  330 s: 660,064 frame samples and 1328 snapshots, `recorder_storage` of each result; 2000 frames per second plus
  a slack of 64 frames and 8 snapshots) and trims it at the end, so the memory snapshots of the interval no longer
  hold its growth; every run stayed inside its reserve (`frames_beyond_reserve` and `snapshots_beyond_reserve` 0).
  Read directly, the static memory of the engine allocator grows by **15,440 bytes** from race 1 to race 5 (last
  snapshot; 11,600 to 13,520 bytes for the largest snapshot) in all four runs, in the same steps (13,388 bytes at
  the first restart, then 660 to 708 bytes per race), **inside the 4 MiB** of `docs/BENCHMARKING.md` section
  16.5. Entry 2 recorded 4,445,596 bytes with the growing storage of the recorder, and estimated 15,296 bytes for
  its corridor without it by a replay on the editor binary; the corridor of this entry also runs FLOW, so the two
  numbers belong to two scenes.
- In the cut race 6 the static memory lies 242,284 bytes below that of race 1 (cause not examined); nodes do not
  grow, and objects behave as in the release build.

### 11.4 Debug build, cold run: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, cold run, exported debug build}}

### 11.5 Every run with a frame over 33 ms

{{TABLE Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)}}

All three lie in the first second of the first race of a process, where the scene has just been created
(KI-043), as the two of entry 2 did; their cause was not measured. No restart and no 20 s run has a frame over
33 ms; no frame of any run is over 50 ms.

## 12. The moving-hazard check of the instrument

{{TABLE The moving-hazard check of the instrument (KI-062), split by build (KI-063)}}

- **KI-062 is resolved.** `BenchStressCorridor.on_measure_end` now reads `hazard_error_m()` before
  `finish_interval()` steps the tick after the interval; the suite `tests/benchmark/test_bench_stress_corridor.gd`
  checks it (`test_the_hazard_is_checked_before_the_ticks_after_the_interval`). The 9 runs that step one tick after
  the interval (5 release, 4 debug) read 0.000002 to 0.000007 m, where entry 2 read 0.166661 to 0.166674 m for the
  like runs: every run with the train drawn is within 0.001 m.
- **KI-063 is resolved for entry 3, and corrected for entry 2 by its dated note.** This table names the build of
  each row. The note after entry 2 gives the split of its 88 files (84 release, 4 debug) and the count of eleven
  limits with headroom 0; entry 2 itself is not rewritten.

## 13. Entry 3 against entry 2

R12 (a): the medians of both entries on the exported release build, generated by `check_runs.gd` from the warm
result files of `EV2/bench/` and `EV/bench/`.

{{TABLE Entry 3 against entry 2, both exported release builds, warm runs (medians)}}

{{TABLE Entry 3 against entry 2, every compared quantity, warm runs, exported release builds}}

The comparison tool compared the second warm run of each side, the runs fixed by R12 before the runs (the log
section 14.1; both exit status 0):

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json
BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=10499 hash=9ce9234277b4
condition differs: preset: stress_representative -> stress_flow
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63      1.905       +0.275   +16.87
frame_time_ms.median                                    ms      1.558      1.803       +0.245   +15.73
frame_time_ms.p95                                       ms      2.217      2.628       +0.411   +18.54
frame_time_ms.p99                                       ms      2.562      3.059       +0.497    +19.4
frame_time_ms.max                                       ms      4.547      5.017        +0.47   +10.34
frame_time_ms.mean_fps                                 FPS     613.49     524.93       -88.56   -14.44
frame_time_ms.one_percent_low_fps                      FPS     346.78     296.74       -50.04   -14.43
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.4942      +0.0305    +6.58
render_cpu_ms.p95                                       ms      0.576      0.654       +0.078   +13.54
render_gpu_ms.mean                                      ms     0.8864     0.8873      +0.0009     +0.1
render_gpu_ms.p95                                       ms      0.901      0.902       +0.001    +0.11
physics.time_ms.max                                     ms      0.048       0.08       +0.032   +66.67
render_counts.draw_calls.mean                        calls        264        271           +7    +2.65
render_counts.draw_calls.max                         calls        277        296          +19    +6.86
render_counts.primitives.mean                   primitives      60582      60873         +291    +0.48
render_counts.primitives.max                    primitives      68500      68754         +254    +0.37
render_counts.objects.mean                         objects        343        396          +53   +15.45
nodes.count.max                                      nodes        482        566          +84   +17.43
colliders.collision_shapes                          shapes         12         12            0        0
colliders.physics_bodies                            bodies          4          4            0        0
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  394166272  405176320    +11010048    +2.79
memory.texture_bytes.max                             bytes  310738944  311001088      +262144    +0.08
memory.buffer_bytes.max                              bytes   30453828   30557548      +103720    +0.34
pipeline_compilations.during_warmup.total        pipelines         74         75           +1    +1.35
pipeline_compilations.during_measurement.total   pipelines          0          2           +2        -
startup.composition_build_ms                            ms    107.224     203.63      +96.406   +89.91
startup.first_frame_ms                                  ms     51.497     52.462       +0.965    +1.87
startup.worst_warmup_frame_ms                           ms      22.94     37.105      +14.165   +61.75
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

- `EV2/bench/baseline_warm2.json` against `EV/bench/p01_composition_warm2.json`: `conditions: the same in both
  runs`, `BENCH_COMPARE_OK metrics=31 condition_differences=0`; p99 2.562 to 2.578 ms (+0.016), frame mean 1.63
  to 1.65 ms, render CPU time 0.4637 in both, +1 draw call, +22 primitives, +1 object, +35 nodes, +131,072 bytes
  of video memory, composition build 107.224 to 105.551 ms (the log section 14.1).
- **The Phase 01 composition costs at this commit what it cost in entry 2**: +0.022 ms of p99 and +0.0200 ms of
  mean frame time in the medians, inside the spreads; its additions are the HUD feedback (35 nodes, 1 draw call,
  1 object). The configurations `layers_1_track` to `layers_7_simulation` are within -0.095 to +0.090 ms of p99 of
  entry 2, the scenery-only ones within -0.018 to +0.090 ms: no drift of the scenery between the two campaigns
  that three runs resolve.
- **The FLOW corridor costs +0.438 ms of p99 and +0.2673 ms of mean frame time** over the `baseline` of entry 2,
  with the same render GPU time (+0.0009 ms): the cost of the FLOW items, on the CPU side (section 5.3). It has 7
  draw calls, 53 objects in a frame, 84 nodes and 10.5 MiB of video memory more, two pipeline compilations inside
  the measured interval, and a composition that takes about 96 ms longer to build (203.63 against 107.224 ms).
- At render scale 1.0, where the CPU side limits the frame, every configuration with the FLOW items is 0.44 to
  0.62 ms of p99 above entry 2; under the proxy, where the GPU limits it, -0.015 to +0.082 ms.

## 14. Open issues

Lists, not tables: every table of this entry is a table of `EV/tables.md`.

1. **The voices at once of a full race exceed the Phase 02 limit** (KI-070; section 10.3). The limit of
   `audio.voices_max` (4) comes from the 20 s runs at the budget density; every race run reaches 5 voices of the
   cap of 8, and the tool reports a breach of that one limit on each warm race run. Proposed follow-up: the next
   derivation (the performance task of Phase 03) measures a full race at the budget density and confirms or
   refines the limit in a new dated section; until then the tool's verdict on a race run is read with this entry.
2. **The Phase 01 file has no room for the items of Phase 02** (KI-069; section 10). Its per-frame and census
   limits are breached by every run that holds an item of Phase 02, also by the Phase 01 composition of this
   commit (its HUD feedback). Reading those breaches needs the accounting of R9 item 5 and R15. Proposed
   follow-up: the next derivation of the corridor's scene budgets, with the FLOW items running, by the method of
   `docs/PERFORMANCE_BUDGETS.md` section 6.
3. **"No breach" rests on R15**, written after the outcome of R9 item 5 was known (section 4.6). The gate review
   judges it; both accountings stand unchanged in section 10.2.
4. **The margin that decides the budget density is narrower** (KI-029): under the proxy density 4 stays inside by
   0.034 ms. A repeat could move the budget density. The next derivation uses more warm runs at the deciding
   points.
5. **Sparks and pips of tiers 2 and 3 were never drawn** (section 4.3): the combo of the recorded scripts stays at
   tier 1, so what those tiers cost when drawn is not measured. Their instances exist at their caps.
6. **Two pipeline compilations inside the measured interval** in every run with the FLOW effects (sections 4.1 and
   9). No frame over 33 ms results; which draw compiles them was not examined. The warm-up of the scene change
   (Phase 09) is the designed place to absorb them.
7. **The HUD and the FLOW effects are the large reserved items** (+0.580 and +0.307 ms of p99, section 5.3), both
   on the CPU side outside the measured render times. They are measured again when the HUD and the effects get
   their final art (Phase 09).
8. **Every scene becomes ready later than in entry 2** (warm medians 1115 to 1166 ms against 957 to 996 ms;
   section 9), also the track-only scene; the cause was not examined.
9. **The first second of the first race of a process holds the longest frames** (24.5 to 36.1 ms in the eight race
   runs of both builds; section 11.5; KI-043), as in entry 2. No restart has a long frame.
10. **No RAM figure in a release build** (KI-027); the debug build is the labelled memory source.
11. **KI-064 stays open for two benchmark scripts.** The FLOW race of the corridor takes
   `resources/flow/flow_config.tres` (`tests/benchmark/test_bench_flow_corridor.gd`); the Phase 01 race of
   `stress_representative` and `scripts/benchmark/latency_cost.gd` were not changed, so that the measured build and
   the tree stay the same.

## 15. Unverified, blocked, or not applicable yet

- **The game meeting the 120 FPS target of 09** (8.33 ms, 1 % low of at least 90 FPS) on the reference PC: **not
  claimed**. The prototype corridor with FLOW stays inside both numbers on the reference PC with the release build
  (section 4.6, R9 item 4); the finished game has athletes, card effects, networking and production art that this
  corridor does not have.
- **Lower-spec configuration** (stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS): **unverified, external,
  BLOCKED** (EXT1; KI-003). The `low` profile on the reference PC (p99 2.669 ms, section 6) and render scale 2.0
  (section 7) are labelled proxies, not lower-spec hardware.
- **Representative midrange PC:** **unverified, BLOCKED** (EXT1; KI-004; D-025 names the hardware classes as an
  assumption, and no such machine exists).
- **Platform GPU and CPU profilers and the interactive Godot profiler:** **BLOCKED** (KI-006); every value is the
  engine's own monitor or render time.
- **Network rates:** **not applicable yet** (Phase 05). **Championship scenario:** **not applicable yet** (Phase
  06; KI-023).
- **Load stalls of the application's scene changes:** **not measurable yet**; the start and restart stalls of
  section 11 are those of this benchmark scene (KI-023).
- **RAM of the process in a release build:** **unverified** (KI-027).
- **The drawing cost of the FLOW effects of tiers 2 and 3:** **unverified** (section 4.3).
- **Voices at once beyond 5, and a full race at the budget density:** **unverified** (KI-070).
- **What the cues sound like to a person:** **unverified** (KI-007); this entry measures their voices, nodes and
  cost only.
- **The unmeasured part of the reserved share** (2.855 ms for card effects, networking and the final athletes):
  **unverified assumption** (A-053). Phases 05, 07 and 09 measure those items.
- **A player's first launch with an empty driver cache:** **unverified** (section 9).
- **Other load on the machine during the runs:** **unverified.** A worker cannot see other processes; every run had
  the focus and no run overlapped another.
- **Whether `high` is the "visually faithful recommended preset" of 09:** **unverified** (the visual gates of
  Phase 08).
- **Export through `tools/dev/export`:** **not run** (denied; KI-030); the engine command of A-042 was used.
- **The units of the render-time values and of the primitives monitor:** **unverified** (KI-025).
- **Independent review of this entry:** **not done yet**: the review of task `02-phase02-performance` and the
  Phase 02 gate.
