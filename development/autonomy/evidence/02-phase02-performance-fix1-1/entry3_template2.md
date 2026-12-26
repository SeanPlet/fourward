# Entry 3 (2026-12-26): Phase 02 performance of the stress corridor with FLOW on the exported release build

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

{{TABLE Hardware and configuration (the same record in all 96 result files)}}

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

{{TABLE The metric list of 09: `baseline`, warm runs, exported release build}}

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

{{TABLE FLOW events per racer and the end of the simulation, `baseline` and the race runs}}

{{TABLE End state hash by configuration (every run with the simulation on, cold and warm)}}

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

{{TABLE The FLOW effects at their caps (all 48 runs with the FLOW effects on, both builds)}}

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

{{TABLE The cues (every configuration with the cues on, cold and warm runs, both builds)}}

- The 10 configurations with the cues on play the same cues in every run, because the FLOW events that trigger
  them come from the simulation: 15 cues in a 20 s run with at most 4 voices at once, 232 cues in a race run of
  330 s (at density 1 and 0.5, in both builds) with at most 5 voices at once, of the cap of 8. No cue was dropped
  in any run.
- **The budget of voices at once is 5** (rule R18: the largest value of the warm runs at the budget density,
  which include the race runs `races_d0p5`; section 10.3). The limit of 4 of the first campaign came from 20 s
  runs only and is superseded (REV-02-PERF-1; KI-070).

### 4.5 The census of the Phase 02 additions

{{TABLE Census of the Phase 02 additions, warm runs (`phase02_additions`)}}

- **The HUD layer has 96 nodes** in every configuration with the HUD, against 61 nodes of the HUD shell of entry 2
  (section 5.2 there). 28 of them are the feedback of task `02-flow-hud-feedback` (callouts, boost overlay,
  offscreen markers), which the race HUD builds in every race, also in the Phase 01 composition where no FLOW
  event occurs.
- **The FLOW effects add 40 nodes**, 36 MultiMeshes with 496 instances, 36 mesh surfaces and 36 distinct
  materials; **the cues add 9 nodes** (the AudioManager and its voices). The total (77 nodes in `baseline`) is the
  feedback, the effects and the cues; the HUD layer is listed beside it and is not added to it.

### 4.6 The rules applied, and the gate

{{TABLE The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build}}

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

{{TABLE Layer by layer, warm runs, exported release build}}

### 5.2 What each step adds

{{TABLE What each step adds (differences of the medians above), exported release build}}

### 5.3 The cost of the reserved items (R6)

{{TABLE The cost of the reserved items (R6), exported release build}}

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

{{TABLE The simulation inside rendered frames (R11 b), warm runs, exported release build}}

- One tick of the four racers with FLOW took 202.13 to 205.44 µs on average (1.2 % of the 16.67 ms tick), with a
  99th percentile of 385 to 466 µs and a longest tick of 632 to 950 µs. Spread over the drawn frames that is
  16.656 to 25.056 µs per frame; `baseline` has more per frame because it draws fewer frames per second.

**Headless editor binary (R11 a; not frame times, not the exported build).** `tests/race/step_cost.gd`, run once
after the rendered runs with nothing else running (the log section 13.2, `EV/step_cost2.log`), beside the Phase
01 numbers of `development/autonomy/evidence/01-race-simulation/step_cost.log`:

{{TABLE Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)}}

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

{{TABLE Quality profiles, warm runs, exported release build}}

- All three profiles stay inside the unreserved share; by R5 the recommended profile is `high`, the highest one,
  and the sweep ran on it.
- **`low` on the reference PC is a labelled proxy, not lower-spec hardware.** The lower-spec target of 09 (16.67
  ms, 1 % low of at least 50 FPS on a documented lower-spec configuration) stays **unverified**: no second machine
  exists (D-025, KI-003).
- Against entry 2 each profile has 0.576 to 0.636 ms more p99 (section 13): the FLOW items at their caps cost
  about the same in every profile, on the CPU side.

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

{{TABLE 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build}}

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

{{TABLE Density sweep (R7): median warm p99, exported release build}}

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

{{TABLE Density sweep at render scale 1.0, warm runs, exported release build}}

### 8.3 Render scale 2.0 (GPU-load proxy)

{{TABLE Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build}}

- The scenery is instanced: from density 0.5 to 1 the draw calls (278), the objects in a frame (404) and the nodes
  (566) do not change, while the primitives grow from about 53,280 to 62,590.
- At render scale 1.0 the render GPU time grows from 0.8757 to 0.8911 ms while the p99 stays at 3.249 and 3.193
  ms: the frame is limited on the CPU side there. Under the proxy the render GPU time grows from 2.7747 to 2.8333
  ms and the p99 with it (4.094 to 4.221 ms).

## 9. Cold runs, separately

One cold run per configuration (`--clear-shader-cache`, before its warm runs). The cold numbers enter no
decision.

{{TABLE Cold runs, separately, exported release build (one per configuration, before its warm runs)}}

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

{{TABLE Runs against the budget files (the tool's own verdict), exported release build}}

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

{{TABLE R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row}}

R19 (written before the first repair campaign's runs; the log section 3) judges the Phase 01 composition at
density 4 as R9 item 5 judges `p01_composition` (item 2), and the breaches of `density_4_scale1` with the additions
measured at density 4 (item 3; this campaign has no such run, so its table in the tables has no row and is not
shown):

{{TABLE R19 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5}}

{{TABLE What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build}}

{{TABLE The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds}}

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

{{TABLE The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 0.5}}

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

{{TABLE Race runs, whole run, warm runs, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, warm runs, exported release build}}

{{TABLE Growth from the first to the last complete race, warm runs, exported release build}}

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

{{TABLE Race runs, whole run, cold run, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, cold run, exported release build}}

{{TABLE Growth from the first to the last complete race, cold run, exported release build}}

- The cold run has no frame over 33 ms; its longest, 31.389 ms, lies in the first 1.0 s of race 1.

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, warm runs, exported debug build}}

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

{{TABLE Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, cold run, exported debug build}}

### 11.5 Every run with a frame over 33 ms

{{TABLE Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)}}

Six runs hold seven frames over 33 ms. Six of them, one per run, lie in the first second of the first race of a
process, where the scene has just been created (KI-043), as the two of entry 2 did; two of these are over 50 ms
(`races_warm1` 55.268 ms and `races_debug_warm3` 55.512 ms, one per build; the first repair campaign had none over
50 ms). **One lies in the middle of a race:** the second frame over 33 ms of `races_d0p5_warm2`, 46.200 ms in race
3, not in its first second (its first frame over 33 ms, 43.386 ms, opens race 1). Its cause was not measured. No
restart and no 20 s run has a frame over 33 ms. No budget in force sets a limit on hitches; they are reported as
findings (KI-043).

## 12. The moving-hazard check of the instrument

{{TABLE The moving-hazard check of the instrument (KI-062), split by build (KI-063)}}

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

{{TABLE Entry 3 against entry 2, both exported release builds, warm runs (medians)}}

{{TABLE Entry 3 against entry 2, every compared quantity, warm runs, exported release builds}}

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
