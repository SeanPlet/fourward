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
  `tests/race/step_cost.gd`; and the changes of this repair, made before its export (the log, sections 1 to 3):
  the benchmark tunables `resources/benchmark/stress_flow_config.tres` and `stress_racer_effects.tres` (new), the
  FLOW race `stress_flow_race.tres` that names them, the field `effects` of `bench_stress_race.gd`, the record of
  the effects at their caps in `bench_stress_actors.gd`, the four scripts recorded again, the pilot mode
  `CHAIN_THROUGH` and the boost plan of `tests/flow/skill_run_pilot.gd`, the recorder
  `tests/benchmark/record_stress_flow_scripts.gd` and the suite `tests/benchmark/test_bench_flow_corridor.gd`.
  Changed after the last rendered run: the evidence tools of EV, `resources/benchmark/budget_phase02_flow_additions.json`
  with its suite `tests/benchmark/test_bench_budget_phase02.gd`, this entry, section 9 of
  `docs/PERFORMANCE_BUDGETS.md`, and the updates of `docs/BENCHMARKING.md`, `docs/KNOWN_ISSUES.md`,
  `docs/TESTING_GUIDE.md` and `docs/DEVELOPMENT_STATUS.md`. The supervisor's own ledger files under `development/autonomy/` were modified as
  well. `project.godot` and `export_presets.cfg` did not differ from the commit. Both builds were exported after
  the last change of the harness and before the first measured run of the repair; no script, scene or resource
  that the builds load changed after the export (the log, section 4; rule R16).
- **This entry replaces the entry 3 of the first campaign**, which was never committed. The review found that its
  FLOW effects never reached their caps (no spark or pip of tier 2 or 3 was drawn; REV-02-PERF-3), that its limit
  of voices at once came from 20 s runs only and was breached by its own race runs (REV-02-PERF-1), and that its
  verdict on the Phase 01 file rested on a rule written after the outcome it judged (REV-02-PERF-2). The repair
  changed the FLOW race of the corridor (section 3), wrote its rules R16 to R20 before its export and its first
  run, and measured every configuration again on new builds. The 116 result files of the first campaign stay in
  EV3 unchanged; section 1.1 lists its headline numbers as superseded, and no number of it enters a table here.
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
  FLOW effect at its cap, density 4 at render scale 2.0 does not stay inside the unreserved share (median warm p99
  4.202 ms against 4.165 ms; R9 item 3), and one breach of the Phase 01 file by a run at density 4 is not
  accounted for (R19). Nothing was relaxed to pass: no limit, budget, target or count of the corridor changed.
- **What this entry does not say.** It does not say that the game meets a target of 09. Every statement below is
  limited to the prototype corridor, the reference PC and the build type that its table names. The lower-spec
  and midrange targets of 09 are unverified (section 15).
- **Runs.** 112 measured runs, each a process of its own: 108 on the exported release build (27 configurations,
  each with one cold run and three warm runs: 23 of rule R4, `races_d2` of rule R18 and the 3 of rule R19) and 4
  on the exported debug build (`races_debug`: one cold run, three warm runs). Every run ended with exit status 0
  and `valid=true` at its first attempt. No run failed, none was invalid, none was repeated, none was dropped
  (`RUN_INTEGRITY files=112 ... not_counted=0 log_result_lines=112/112 log_commands=112/112`, the log section 9). Every result file is kept and indexed: `EV/bench/INDEX.md` (108 files)
  and `EV/bench_debug/INDEX.md` (4 files). Two preflight runs of 3 s (`EV/preflight/`) checked both builds before
  the first measured run, and three diagnostic runs (`EV/diag/`, the log section 5.18; section 8.1) looked for the
  cause of the breach of section 8; they are not measurements of the plan and enter no table.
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
**R20** are the rules of the log, section 3, written before this repair's export and before its first measured
run (R19 replaces R9 item 5 and R15 of the first campaign); **the tables** is `EV/tables.md`, written by
`EV/check_runs.gd` from the result files. Every table of sections 2 to 13 is copied from it unchanged by
`EV/compose_docs.gd`, and `check_runs.gd` checks that every table row of this entry and of section 9 of
`docs/PERFORMANCE_BUDGETS.md` is one of its rows (`DOCUMENT_CHECK`, the log section 9). The **unreserved share**
is 4.165 ms: one half of the 8.33 ms frame of 09 (A-041, confirmed by the measured cost of the reserved items in
A-053 and again in section 5.3).

### 1.1 The first campaign (superseded)

Read from `EV3/tables.md` (116 runs on `builds/perf_phase02/perf_phase02.exe`, 2026-12-26); kept for the record
only. Its FLOW race chained no Powerstep beyond charge 1 and ran the shipped effect clocks, so its FLOW effects
drew at most 72 of the 96 sparks of tier 1, no spark or pip of tier 2 or 3 and 26 of the 80 accents. With that
lighter stress it measured a `baseline` p99 of 3.000 ms, a cost of the FLOW effects of +0.307 ms of p99, a cost of
the reserved items of 1.310 ms, density 4 at render scale 2.0 inside by 0.034 ms (4.131 ms) and so a budget
density of 4, a limit of 4 voices at once that its own race runs exceeded (5), and five breaches of the Phase 01
file at density 4 that its rule R9 item 5 did not account for and that R15, written after that count, did. Every
one of these numbers is superseded by this entry.

## 2. Hardware and configuration

{{TABLE Hardware and configuration (the same record in all 112 result files)}}

- The record is the same in all 112 result files (`check_runs.gd` compares them: `same_machine_record=112/112`).
- **Renderer:** Forward+ on D3D12, the project configuration (TD-043). **Tick rate:** 60 ticks per second
  (TD-041).
- **The GPU is far above midrange** (TD-015); a frame time measured here says little about typical hardware.
  The CPU is a six-core part of 2017.
- Uncapped runs with VSync off are for comparison only (09); they are not shipping settings.
- Quality profile: `high` unless a table names another (provisional profiles, `docs/BENCHMARKING.md` section
  6.1); each result records its settings under `context.quality`.
- **The cues** play through WASAPI, the audio driver of the desktop, in every run with the cues on
  (`audio.driver`). What a person hears is not judged by this entry (KI-007).
- **The builds.** `builds/perf_phase02_fix/perf_phase02_fix.exe` (release) and
  `builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe` (debug) were exported from the `Windows Desktop`
  preset with the official 4.8.stable templates by the engine command of A-042 (`tools/dev/godot --headless
  --export-release "Windows Desktop" builds/perf_phase02_fix/perf_phase02_fix.exe`, and `--export-debug` for the
  debug build; the log section 4). The wrapper `tools/dev/export` was denied by the permission rules of the
  session (KI-030). Both builds are started with `tools/dev/run_build` through the boot hand-over (`--
  --run=benchmark`, TD-042), without an `override.cfg`. The folder `builds/` is not committed; every result file
  was copied into EV and compared with its source by SHA-256 (the log section 7).

## 3. Method

The method is `docs/BENCHMARKING.md`: definitions in section 3, the procedure in section 5, the aggregation rule
in section 5.5, the tools in section 9, exported builds in section 12, the stress corridor in section 16 and its
FLOW layers in section 16.13. In short:

- **One process per run**, started one after the other, never two at a time:
  `tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --run=benchmark --preset=stress_flow [<arguments of the configuration>] --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=<cold or warm> --label=<name> --out=results/<name>.json`.
  The cold run of a configuration adds `--clear-shader-cache` and comes before its three warm runs. The log quotes
  each of the 112 commands with its `BENCH_RESULT` line (section 5).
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
  before its export and its first measured run: **R16** the campaign (new builds, every configuration measured
  again, files and order); **R17** every FLOW effect at its cap in every run with the effects on, or the campaign
  is repeated; **R18** the budgets of the quantities that Phase 02 adds from the warm runs at the budget density
  *including* full races at it (`races_d<bd>`); **R19** the Phase 01 quantities judged at density 4 with the
  additions measured at density 4 (replacing R9 item 5 and R15; the table of R9 item 5 is generated beside it
  unchanged); **R20** the gate. No rule was written or changed after a number that it judges was seen.
- **The FLOW race of the repair** (the log, sections 1 and 2). The pilot that recorded the scripts
  (`tests/flow/skill_run_pilot.gd`) gained the mode `CHAIN_THROUGH` (a dodge chains into the next planned dodge
  within the chain gap; the slides planned between them are run inside the chain) and a boost plan (`[100, 0]`:
  the first spend is an Overdrive at a full meter, the later ones boosts); its defaults are unchanged. The recorder
  `tests/benchmark/record_stress_flow_scripts.gd` recorded the four scripts with the benchmark tunables, checked
  that each finishes clean alone and together at 60 and 120 ticks per second with a repeatable end hash, and drew
  the FLOW effects of the race of four as the benchmark does (8 frames per tick): all nine effects reach what the
  four racers can show at once inside the measured interval (`EFFECTS_CHECK_SUMMARY ... effects=9 at_cap=9`; a
  headless model check, not a measurement; the log section 2.2).
- **The new layers.** `--flow-fx` builds and feeds the FLOW effects of the four racers and the FLOW feedback of
  the HUD; `--audio` builds the cues. Both are on in the preset `stress_flow` and off in every other preset, so
  every existing preset, argument and metric keeps its meaning (`docs/BENCHMARKING.md` section 16.13). The
  default Phase 00 composition keeps its hash: a headless probe of the default preset reads
  `d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad`, with the simulation, the HUD, the FLOW
  effects and the cues `not_built` (`EV/probe/probe_default.json`, the log section 9; a probe, not a measurement).
- **Order** (R16): `baseline`, `p01_composition`, the ten layer configurations, `quality_medium`, `quality_low`,
  `res_720p`, `density_1_scale2`, the sweep at render scale 2.0, the sweep at render scale 1.0, the three
  configurations of R19 (`d4_p01_composition`, `d4_layers_9_fx`, `d4_layers_10_flow_fx`), `races`, `races_d2`,
  `races_debug`, then the step cost of R11 (a). All 112 scenes became ready between 08:50:41 and 10:56:33 UTC on
  2026-12-26 (`RUN_WINDOW`, the log section 9).
- **Checks on every result file** (`check_runs.gd`): rendering method and driver, VSync, frame cap, ticks per
  second, profile, preset, layers, the switches `--simulation`, `--hud`, `--flow-fx` and `--audio`, density,
  applied render scale, viewport and window size, seed, warm-up, duration, label, run kind and build type as the
  configuration says; `valid_render_measurement` true; the window had the focus at the start and at the end of
  the measured interval and in every snapshot; the same machine record in all files; no two runs overlapped in
  time beyond the 1 s tolerance of the check (the smallest gap between the computed end of one run and the
  computed start of the next is -0.198 s, from `d4_p01_composition_cold1` to `_warm1`, whose scene-ready times
  `run.started_utc` are recorded to the whole second, 09:48:04 and 09:48:30: each computed time can lie up to 1 s
  before the true one, which is why the check tolerates 1 s; `RUN_GAP_SMALLEST`, the log section 9); each command
  and each `BENCH_RESULT` line stands exactly once in the log; and, where the items
  run, the FLOW record (no hit, no fall, one end hash per configuration, the benchmark tunables and effects), the
  effects constant at their caps and drawn at what the racers can show (R17), the driver of the cues and the
  recorder inside its reserve (KI-061). No run outside the race runs had a frame above 33 ms in its measured
  interval (section 11.5).
- **Capture:** `EV/captures/baseline.png`, taken by `baseline_warm3` after its measured interval (`--capture`;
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
  reached 33 ms (the longest frame of the warm `baseline` runs is 5.396 to 6.809 ms). Which draw compiles them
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
  the debug build and at density 1 and 2. A race of four with FLOW lasts 3802 ticks (63.37 s) at 60 ticks per
  second (`TOGETHER 60/s ... ticks=3802`, the log section 2.2).
- **The Phase 01 race** (`p01_composition`, `d4_p01_composition`) ends with `0df40f960ff48989`, as in the first
  campaign: the repair did not change it.
- The composition hash of `stress_flow` is that of `stress_representative` (`9ce9234277b4...` at density 1): the
  FLOW effects and the cues are counted in `phase02_additions` (section 4.5), not in the composition hash.

### 4.3 The FLOW effects at their caps

{{TABLE The FLOW effects at their caps (all 64 runs with the FLOW effects on, both builds)}}

- The 64 runs are the four runs of each of the 16 configurations with the FLOW effects on (60 release runs and the
  4 debug runs). Each effect is a set of MultiMesh instances built at its cap for every racer when the corridor
  is built; the instance count at the build equals the count at the end of every run (`flow_effects.constant`
  true in all 64): **the particle total of each effect is constant at its cap**, 496 instances on 40 nodes for
  the four racers.
- **Every effect is drawn at what the four racers can show at once, in every one of the 64 runs (R17).** What they
  can show is every instance of an effect (24 sparks per tier, 20 trail and 20 accent instances, 3 unlit pips per
  racer), except the lit pips: a Powerstep charge of N lights N pips, in the MultiMesh of tier N
  (`RacerEffects._draw_pips`), so the four racers can show 4 pips of tier 1, 8 of tier 2 and 12 of tier 3. Each
  result records per effect `drawable_all_racers`, `drawn_max_all_racers` (the largest sum over the four racers in
  one drawn frame) and `measured_frames_at_cap_all_racers` (the drawn frames of the measured interval at that
  sum); `check_runs.gd` requires the two first to be equal and the third above 0 in every run with the effects
  on, and writes no table otherwise. "Drawn at once" in the table above is the largest of these sums.
- **What sets the tier** (a correction of the first campaign's entry, REV-02-PERF-4): the tier of the sparks and
  of the lit pips is the Powerstep charge of the racer (`scripts/racers/racer_effects_model.gd` lines 136 to 142;
  at least 1 in a skid), which counts the qualified transitions of a chain, at most 3. The combo tier plays no
  part in it.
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

- The 14 configurations with the cues on play the same cues in every run, because the FLOW events that trigger
  them come from the simulation: 15 cues in a 20 s run with at most 4 voices at once, 232 cues in a race run of
  330 s (at density 1 and 2, in both builds) with at most 5 voices at once, of the cap of 8. No cue was dropped in
  any run.
- **The budget of voices at once is 5** (rule R18: the largest value of the warm runs at the budget density,
  which include the race runs `races_d2`; section 10.3). The limit of 4 of the first campaign came from 20 s runs
  only and is superseded (REV-02-PERF-1; KI-070).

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
the reference PC and the exported release build. Two rules written before the runs give a breach:

1. **R9 item 3.** Density 4 at render scale 2.0 (the GPU-load proxy) does not stay inside the unreserved share:
   median warm p99 4.202 ms (4.173 to 4.384 ms) against 4.165 ms, by 0.037 ms (section 8). With every FLOW effect
   at its cap the budget density of the FLOW corridor falls to 2, below the 4 of the Phase 01 corridor: under the
   proxy the items of Phase 02 take part of the scenery budget of Phase 01. A diagnostic of three runs at that
   point without the FLOW effects (the log section 5.18; not a configuration of the plan, in no table) reads
   4.019 ms: the excess is the cost of the FLOW effects at their caps there (about 0.18 ms of p99, of which about
   0.11 ms of render GPU time), on a corridor that keeps 0.146 ms of margin without them.
2. **R19.** All 18 breaches of the Phase 01 file by the Phase 01 composition at density 4 (`d4_p01_composition`)
   are accounted for by its own census and the growth of the HUD: no Phase 01 quantity of the Phase 01
   composition grew. Of the 31 breaches by the warm runs of `density_4_scale1`, 30 are accounted for by the
   additions measured at density 4. The one open row is the p99 of `density_4_scale1_warm2`, 4.305 ms against the
   limit 4.165 ms of the file: the tables script takes no addition for a frame-time row (p99 is not additive;
   `_additions` and `_r15_parts`, the method of the first campaign's script, unchanged). The median of the three
   runs (4.041 ms) stays inside (R3). Read with the differences of the medians of p99 at density 4 (+0.101,
   +0.612 and +0.708 ms, section 10.2) the row would be accounted for; R9 item 3 blocks the gate either way.

Items 1, 2 and 4 of R9 are inside: `baseline` (3.475 ms) and the Phase 01 composition at this commit (2.613 ms)
stay inside the unreserved share, and the medians of `baseline` are inside both reference-PC numbers of 09 (for
this corridor, on this PC and build; not a statement that the game meets a target). R17 holds in every run with
the FLOW effects on, and no warm run of R18 breaches the Phase 02 file (section 10.1). By R9 and R20 a breach is
fixed inside the scope and measured again, or the gate is recorded as blocked; this repair records it as
blocked: a fix changes the FLOW effects of the game, after which both builds are exported again and every run is
repeated (R16 item 2). Section 14 item 1 names the follow-up. **No limit, budget, target or count of the corridor
was changed.**

Two findings of the first campaign stand resolved beside the rules: **KI-061** (last row: the recorder's storage
is made before the first frame, and the static memory of the debug build grows by 15,776 bytes from race 1 to
race 5, read directly; section 11.3) and **KI-062** (section 12).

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

- **The reserved items with FLOW cost 1.783 ms of p99** (1.0023 ms of mean frame time); the bound from the spreads
  is 1.934 ms. Both are below the 4.165 ms that A-041 reserves, so by R6 **the reserved share of A-053 stands**:
  4.165 ms reserved, 4.165 ms unreserved. The 2.382 ms of the share that the measured items leave stay an
  unverified planning reserve for card effects, networking and the final athletes. The frame-time targets of 09
  are unchanged.
- **The FLOW effects at their caps are the largest item** (+0.645 ms of p99, +0.4429 ms of mean frame time; the
  first campaign measured +0.307 ms below the caps). They add 11 draw calls, 47 objects in a frame, 40 nodes and
  9,568,256 bytes of video memory, +0.0455 ms of render CPU time and no render GPU time at render scale 1.0: most
  of their cost lies outside the measured render times of the viewport, on the main thread; where exactly was not
  profiled (KI-006). Under the proxy at density 4 they cost GPU time as well (section 4.6 item 1).
- **The HUD of this commit is the second** (+0.466 ms of p99, +0.1458 ms of mean frame time; entry 2: +0.431 and
  +0.1447 ms), with its FLOW panel fed: +0.0606 ms of render CPU time, no render GPU time, 46 draw calls, 97
  objects in a frame, 96 nodes and 30,543,872 bytes of video memory.
- **The simulation with FLOW adds +0.077 ms of p99 and +0.0120 ms of mean frame time**, near the spread of one
  configuration (section 5.4 has its cost per tick).
- **The cues add +0.155 ms of p99 and +0.0346 ms of mean frame time**, 9 nodes, no draw call and no video memory.
- The differences are differences of medians of three runs. Steps below about 0.05 ms of p99 are not resolved by
  three runs.

### 5.4 The simulation inside rendered frames, and its step and replay cost

**Inside rendered frames, exported release build (R11 b).** `simulation.step_usec` times every tick that the
driver steps inside a drawn frame:

{{TABLE The simulation inside rendered frames (R11 b), warm runs, exported release build}}

- One tick of the four racers with FLOW took 200.75 to 204.16 µs on average (1.2 % of the 16.67 ms tick), with a
  99th percentile of 388 to 427 µs and a longest tick of 644 to 1091 µs. Spread over the drawn frames that is
  16.832 to 26.204 µs per frame; `baseline` has more per frame because it draws fewer frames per second.

**Headless editor binary (R11 a; not frame times, not the exported build).** `tests/race/step_cost.gd`, run once
after the rendered runs with nothing else running (the log section 6), beside the Phase 01 numbers of
`development/autonomy/evidence/01-race-simulation/step_cost.log`:

{{TABLE Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)}}

- **With FLOW, a step of the four racers costs 156.65 µs at 60 ticks per second and 161.95 µs at 120** (0.94 % and
  1.94 % of the tick interval); one racer 39.26 and 39.24 µs. A restore and replay of 30 ticks of the four racers
  costs 5305 µs (p95 11337, max 12833) at 60 and 5877 µs (p95 11720, max 13483) at 120 ticks per second; every
  replay ends in the state of the first run (`wrong_replays=0`). The snapshot of four racers is 1633 bytes
  (Phase 01: 969). The FLOW workloads run the FLOW race of the repair: per racer 25 grants, 4 boosts, 1 Overdrive
  and 1 mini-turbo, no hit or fall.
- On the greybox course of Phase 01 (no opportunity) the step of four scripted racers costs 81.18 µs at 60 and
  82.26 µs at 120 ticks per second, against 71.09 and 68.54 µs in Phase 01: about 10 to 14 µs more per step with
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
- Against entry 2 each profile has 0.795 to 0.913 ms more p99 (section 13): the FLOW items at their caps cost
  about the same in every profile, on the CPU side.

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

{{TABLE 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build}}

- **At render scale 1.0 the pixel count does not set the frame time**, as in entry 2: 1280x720 and 1920x1080 have
  the same frame mean within 0.016 ms (2.1179 and 2.1339 ms) while the render GPU time falls from 0.8864 to
  0.5963 ms. At render scale 2.0 (four times the pixels of 1920x1080) the render GPU time is 2.7763 ms and the
  frame mean 3.2298 ms. Read from the engine's own counters (no profiler, KI-006): at render scale 1.0 the frame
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

**The budget density of the FLOW corridor is 2**, below the 4 of entry 2, by the rule of R7: the highest density
at which that point and every lower point stay inside at both render scales. At render scale 2.0 density 2 stays
inside by 0.069 ms and density 4 exceeds by 0.037 ms (two of its three warm runs above 4.165 ms), which ends the
sweep at render scale 2.0. At render scale 1.0 every point up to density 4, the last density run at render scale
2.0, stays inside (3.336 to 4.041 ms; density 4 by 0.124 ms, with warm runs from 3.733 to 4.305 ms). Density 8 was
run at neither render scale (R7). **Density 4 at render scale 2.0 is a breach of R9 item 3** (section 4.6). The
rule was applied as written; nothing is interpolated or extrapolated.

**Diagnostic, not a configuration of the plan** (the log section 5.18; three warm runs in `EV/diag/`, in no
table): the same point with `--flow-fx=off` reads a median warm p99 of 4.019 ms, a mean frame time of 3.2889 ms
and a render GPU time of 2.8141 ms, against 4.202, 3.3886 and 2.9202 ms with the FLOW effects. At render scale 2.0
the frame waits for the GPU, so the script work of the effects is hidden there and their GPU cost decides: a
faster update of the effects on the CPU side alone would not bring this point inside. Which part of the layer the
GPU time comes from (the wider boost field of view over the dense scenery, the transparent particles at four times
the pixels, or the overlays) was not separated: unverified.

### 8.2 Render scale 1.0

{{TABLE Density sweep at render scale 1.0, warm runs, exported release build}}

### 8.3 Render scale 2.0 (GPU-load proxy)

{{TABLE Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build}}

- The scenery is instanced: from density 0.5 to 4 the draw calls grow from 278 to 282 and the objects in a frame
  from 404 to 407, while the primitives grow from about 53,300 to 118,750. Nodes (566) do not change with density.
- At render scale 1.0 the render GPU time grows from 0.8724 to 0.9584 ms while the p99 stays between 3.336 and
  3.475 ms up to density 2: the frame is limited on the CPU side there. Under the proxy the render GPU time grows
  with every doubling (2.7435 to 2.9202 ms), and the p99 with it (3.984 to 4.202 ms).

## 9. Cold runs, separately

One cold run per configuration (`--clear-shader-cache`, before its warm runs). The cold numbers enter no
decision.

{{TABLE Cold runs, separately, exported release build (one per configuration, before its warm runs)}}

- **A cold run compiled as many pipelines before the measured interval as the warm runs** of its configuration.
  `--clear-shader-cache` therefore did not reproduce a first start with an empty driver cache (as in entries 1
  and 2); what a player's first launch costs stays unverified.
- **With the FLOW effects, 2 pipelines are compiled inside the measured interval** (1 in `quality_low`), in the
  cold runs and in the warm runs alike (section 4.1); no cold run had a frame above 33 ms.
- **Every configuration becomes ready later than in entry 2**: warm medians of 1121 to 1152 ms against 957 to 996
  ms there, also `layers_1_track`, whose scene holds no item of Phase 02 (1133 ms). So the delay does not come from
  the Phase 02 items of the scene; its cause was not examined (section 14).
- The longest cold start-up values (first frame 113.9 ms of `quality_low`, worst warm-up frame 41.7 ms of
  `density_2_scale2`) lie before the measured interval.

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

The comparison tool ran on 35 argument lists (R12 (a) to (d) with R18 and R19 item 2), each output with its exit
status in `EV/compare_results.log` (written by `EV/compare_batch.gd`, which calls the tool's own function
`BenchCompare.run`; the log section 9): 20 ended with exit status 0, the 15 runs against the Phase 01 file with
exit status 1, none with 2. Three of them were run again with `compare_results.gd` itself: run 1 printed the same
lines, runs 13 and 33 the same verdict, exit status and limits breached.

- **`budget_phase01_stress_corridor.json`**: every warm run of `p01_composition` breaches
  `memory.video_bytes.max` (394,297,344 against 394,166,272 bytes) and `nodes.count.max` (517 against 482), and
  nothing else: the HUD feedback of this commit (section 4.5). Every warm run of `d4_p01_composition` breaches six
  limits and every warm `baseline` run eight, each with `frame_time_ms.p99` inside; the warm runs of
  `density_4_scale1` breach ten limits, and `density_4_scale1_warm2` an eleventh, `frame_time_ms.p99` (4.305 ms);
  every warm run of `density_4_scale2` breaches eleven, `frame_time_ms.p99` among them (4.173 to 4.384 ms per run),
  and the two memory limits by construction, as in entry 2: the file applies to render scale 1.0. The values are
  those of the accounting tables of section 10.2.
- **`budget_09_reference_targets.json`**: the three warm `baseline` runs give `BENCH_BUDGET_OK limits=2
  breaches=0` with exit status 0 (mean FPS 463.25 to 471.25 against at least 120; 1 % low 242.62 to 263.51 FPS
  against at least 90): inside both numbers, for this corridor on this PC and build.
- **`budget_phase02_flow_additions.json`** (the file of R18, section 10.3): every warm run of `baseline`,
  `density_2_scale1`, `density_2_scale2`, `races` and `races_d2` gives `BENCH_BUDGET_OK limits=23 breaches=0`
  with exit status 0. The tool itself on the first warm race run at the budget density:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/races_d2_warm1.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/races_d2_warm1.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=races_d2_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=2 quality=high render_scale=1 run_kind=warm frames=160790 hash=bd729efc1507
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
addition (p99 is not additive). For this campaign R19 replaces it, and its table stands here unchanged beside
those of R19:

{{TABLE R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row}}

R19 (written before this repair's runs; the log section 3) judges the Phase 01 composition at density 4 as R9
item 5 judges `p01_composition` (item 2), and the breaches of `density_4_scale1` with the additions measured at
density 4 (item 3):

{{TABLE R19 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5}}

{{TABLE R19 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4}}

{{TABLE What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build}}

{{TABLE The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds}}

- **R9 item 5** counts 61 breaches, 10 of them not accounted for, all of `density_4_scale1`: the mean draw calls,
  the mean primitives and the highest primitives of all three runs, whose additions it measures at density 1, and
  the p99 of the second run.
- **R19 item 2: no Phase 01 quantity of the Phase 01 composition grew at density 4.** It breaches the Phase 01 file
  only by its census additions and the growth of the HUD (value − additions: draw calls 265 and 283 against 267
  and 285, highest primitives 135,354 against 135,392, objects 333 against 346, video memory 394,166,272 against
  394,166,272 bytes, nodes 482 against 482).
- **R19 item 3:** every per-frame, memory and census row of `density_4_scale1` is accounted for by the additions
  measured at density 4; the p99 row of its second run is not (section 4.6 item 2). **A Phase 01 quantity grew by
  R19**, and the gate is blocked by it and by R9 item 3.
- **What grows with density:** with their caps reached, the FLOW effects add +2003 mean primitives at density 1
  and +2011 at density 4; the FLOW race with its FLOW panel fed adds -17 and +247: the followed racer moves
  otherwise in the FLOW race than in the Phase 01 race (Powerstep lane changes, boosts, the Overdrive), so the
  follow camera sees the scenery that `--density` scales from other places in the same 20 s. This is read from
  the medians, not measured frame by frame.
- The Phase 01 composition changed from entry 2 to entry 3 by +22 primitives, +1 object and +1 draw call at
  density 1 and at density 4 (the HUD of this commit), inside the HUD growth of R9 item 5.

### 10.3 The quantities that Phase 02 adds (R18)

{{TABLE The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 2}}

- By R18 (the rule of `docs/PERFORMANCE_BUDGETS.md` section 6, with the race runs at the budget density added
  before the runs; REV-02-PERF-1), the budget of each quantity is the largest value that a warm run at the budget
  density 2 recorded (`density_2_scale1`, `density_2_scale2` and `races_d2`, three runs each), marked "first
  measured budget"; the largest of the six 20 s runs and that of the three race runs stand beside it. Every value
  but one is the same in every warm run of the sweep and of the race runs, so it means "this many were present in
  every run that stayed inside the share"; **no capacity was established for them**.
- **The voices at once:** 4 in every 20 s run and 5 in every race run, at density 1 and 2; the budget is 5. The
  limit of 4 of the first campaign, from its 20 s runs at density 4, is superseded (KI-070).
- They are written to `resources/benchmark/budget_phase02_flow_additions.json` (23 limits, provisional; schema
  `fourward.benchmark.budget/1`), with the suite `tests/benchmark/test_bench_budget_phase02.gd`; `check_runs.gd`
  checks that each limit equals the value of the runs (`PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23
  provisional=true`). Section 9 of
  `docs/PERFORMANCE_BUDGETS.md` records them; its sections 1 to 8, the Phase 00 and Phase 01 files and the 09
  targets stay unchanged.
- The per-frame cost of the additions (draw calls, primitives, objects in a frame, video and texture memory,
  frame time) is reported as the layer differences of section 5 and the additions of section 10.2, not as a
  budget (KI-069).

## 11. A full race and five consecutive races

R10: `races` on the release build (one cold run, three warm runs) and `races_debug` on the debug build (the
same), each with `--warmup=0 --duration=330`; `races_d2` (R18, density 2, release) serves the budgets of section
10.3 and enters this section only through the table of section 11.5. The measured interval begins at scenario
time 0, so race 1 is measured from its countdown. A race of four with FLOW lasts 3802 ticks (63.37 s) and starts
again in place: races 1 to 5 are complete in every run, and race 6 begins at about 316.84 s and is cut by the end
of the interval. Per race the recorder keeps its frames, the longest frame that begins inside its first 1.0 s,
and the largest and the last snapshot of static memory, video memory, nodes and objects
(`docs/BENCHMARKING.md` section 16.11). The recorder's storage for the whole interval is made before the first
frame and trimmed at its end (KI-061; `recorder_storage` of each result, last column of the growth tables). The
whole-run statistics include the start-up of the scene and stand in these tables only.

### 11.1 Release build, warm runs

{{TABLE Race runs, whole run, warm runs, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, warm runs, exported release build}}

{{TABLE Growth from the first to the last complete race, warm runs, exported release build}}

- **The full race (race 1, from its countdown to the frame before race 2):** p99 3.320 to 3.379 ms in the three
  warm runs; its longest frame lies in its first second each time (39.155, 25.188 and 45.104 ms).
- **Hitches:** two frames over 33 ms in the three warm release runs, one each in `races_warm1` (39.155 ms) and
  `races_warm3` (45.104 ms), both in the first second of race 1; none over 50 ms.
- **Start stall:** the scene became ready 1124 to 1169 ms after the start of the process, its first frame took
  52.716 to 54.571 ms (outside the measured interval), and the longest frame of race 1's first second took 25.188
  to 45.104 ms (KI-043).
- **Restart stalls:** races 2 to 6 start again in place. The longest frame of their first second took 8.037 to
  10.803 ms; the longest frame of any of these races was 10.803 ms. No restart is a hitch.
- **Memory per race (release):** video memory 384.7 MiB in race 1 and 384.8 MiB from race 2 on (+131,072 bytes,
  once, as in entry 2); 566 nodes in every race; 3519 to 3521 objects in every complete race. The cut race 6
  holds at most 3131 objects (cause not examined); from race 1 to race 5 neither nodes nor objects grow. Static
  memory reads 0 (KI-027).

### 11.2 Release build, cold run

{{TABLE Race runs, whole run, cold run, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, cold run, exported release build}}

{{TABLE Growth from the first to the last complete race, cold run, exported release build}}

- The cold run has one frame over 33 ms: 33.285 ms, inside the first 1.0 s of race 1; none over 50 ms, none in
  races 2 to 6.

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, warm runs, exported debug build}}

- **KI-061 stays resolved.** The recorder makes its storage for the whole interval before the first frame and
  trims it at the end, so the memory snapshots of the interval do not hold its growth; every run stayed inside its
  reserve. Read directly, the static memory of the engine allocator grows by **15,776 bytes** from race 1 to race
  5 (last snapshot; 16,196 bytes for the largest snapshot) in all four runs, in the same steps (13,724 bytes at
  the first restart, then 684, 708 and 660 bytes per race), **inside the 4 MiB** of `docs/BENCHMARKING.md` section
  16.5. Entry 2 recorded 4,445,596 bytes with the growing storage of the recorder, and the first campaign 15,440
  bytes; the corridors of the three campaigns differ, so the numbers belong to three scenes.
- In the cut race 6 the static memory lies 241,312 bytes below that of race 1 (cause not examined); nodes do not
  grow, and objects behave as in the release build.

### 11.4 Debug build, cold run: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, cold run, exported debug build}}

### 11.5 Every run with a frame over 33 ms

{{TABLE Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)}}

All five lie in the first second of the first race of a process, where the scene has just been created
(KI-043), as the two of entry 2 did; their cause was not measured. No restart and no 20 s run has a frame over
33 ms; no frame of any run is over 50 ms.

## 12. The moving-hazard check of the instrument

{{TABLE The moving-hazard check of the instrument (KI-062), split by build (KI-063)}}

- **KI-062 stays resolved.** `BenchStressCorridor.on_measure_end` reads `hazard_error_m()` before
  `finish_interval()` steps the tick after the interval (`tests/benchmark/test_bench_stress_corridor.gd`,
  `test_the_hazard_is_checked_before_the_ticks_after_the_interval`). All 96 runs with the train drawn are within
  0.001 m, also the 12 that step one tick after the interval (8 release, 4 debug: 0.000000 to 0.000007 m), where
  entry 2 read 0.166661 to 0.166674 m for the like runs.
- **KI-063 is resolved for entry 3, and corrected for entry 2 by its dated note.** This table names the build of
  each row. The note after entry 2 gives the split of its 88 files (84 release, 4 debug) and the count of eleven
  limits with headroom 0; entry 2 itself is not rewritten.

## 13. Entry 3 against entry 2

R12 (a): the medians of both entries on the exported release build, generated by `check_runs.gd` from the warm
result files of `EV2/bench/` and `EV/bench/`.

{{TABLE Entry 3 against entry 2, both exported release builds, warm runs (medians)}}

{{TABLE Entry 3 against entry 2, every compared quantity, warm runs, exported release builds}}

The comparison tool compared the second warm run of each side, the runs fixed by R12 before the runs (the log
section 9; both exit status 0):

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/baseline_warm2.json
BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/baseline_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=9373 hash=9ce9234277b4
condition differs: preset: stress_representative -> stress_flow
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63     2.1339      +0.5039   +30.91
frame_time_ms.median                                    ms      1.558      2.056       +0.498   +31.96
frame_time_ms.p95                                       ms      2.217      2.958       +0.741   +33.42
frame_time_ms.p99                                       ms      2.562      3.546       +0.984   +38.41
frame_time_ms.max                                       ms      4.547      5.911       +1.364      +30
frame_time_ms.mean_fps                                 FPS     613.49     468.63      -144.86   -23.61
frame_time_ms.one_percent_low_fps                      FPS     346.78     242.62      -104.16   -30.04
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.5228      +0.0591   +12.75
render_cpu_ms.p95                                       ms      0.576      0.688       +0.112   +19.44
render_gpu_ms.mean                                      ms     0.8864     0.8864            0        0
render_gpu_ms.p95                                       ms      0.901      0.901            0        0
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
startup.composition_build_ms                            ms    107.224    199.463      +92.239   +86.02
startup.first_frame_ms                                  ms     51.497     53.173       +1.676    +3.25
startup.worst_warmup_frame_ms                           ms      22.94     24.414       +1.474    +6.43
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

- `EV2/bench/baseline_warm2.json` against `EV/bench/p01_composition_warm2.json`: `conditions: the same in both
  runs`, `BENCH_COMPARE_OK metrics=31 condition_differences=0`; p99 2.562 to 2.613 ms (+0.051), frame mean 1.63
  to 1.6469 ms, render CPU time 0.4637 to 0.4683 ms, +1 draw call, +22 primitives, +1 object, +35 nodes, +131,072
  bytes of video memory, composition build 107.224 to 106.538 ms (`EV/compare_results.log`, run 2).
- **The Phase 01 composition costs at this commit what it cost in entry 2**: +0.051 ms of p99 and +0.0169 ms of
  mean frame time in the medians; its additions are the HUD feedback (35 nodes, 1 draw call, 1 object). The
  configurations `layers_1_track` to `layers_7_simulation` are within -0.037 to +0.092 ms of p99 of entry 2: no
  drift of the scenery between the two campaigns that three runs resolve.
- **The FLOW corridor with its effects at their caps costs +0.913 ms of p99 and +0.5039 ms of mean frame time**
  over the `baseline` of entry 2, with the same render GPU time (+0.0000 ms): the cost of the FLOW items, on the
  CPU side (section 5.3). It has 14 draw calls, 61 objects in a frame, 84 nodes and 9.3 MiB of video memory more,
  two pipeline compilations inside the measured interval, and a composition that takes about 92 ms longer to
  build (199.463 against 107.224 ms in the runs compared).
- At render scale 1.0, where the CPU side limits the frame, every configuration with the FLOW items is 0.783 to
  1.466 ms of p99 above entry 2 (the largest, `density_4_scale1`, holds the 4.305 ms run); under the proxy, where
  the GPU limits it, +0.060 to +0.120 ms.

## 14. Open issues

Lists, not tables: every table of this entry is a table of `EV/tables.md`.

1. **The performance gate of Phase 02 is blocked** (section 4.6; R9 item 3 and R19; KI-071). Under the proxy at density 4
   the FLOW effects at their caps add about 0.18 ms of p99, about 0.11 ms of it render GPU time, where the
   corridor has 0.146 ms of margin without them. Proposed follow-up: a task that lowers the GPU cost of the FLOW
   effects at their caps inside the scope of the effects (what they draw at once and how: the transparent
   particles at four times the pixels, the boost field of view over the dense scenery; to be separated first),
   keeps every pinned hash, exports both builds again and repeats every run by these rules; or the gate review
   decides on the evidence. No limit, budget, target or count is changed in either case.
2. **The FLOW effects at their caps are the largest reserved item** (+0.645 ms of p99 at density 1, section 5.3),
   on the CPU side outside the measured render times at render scale 1.0; the first campaign measured +0.307 ms
   below the caps. The cost of each effect is not separated (one switch for all of them; no profiler, KI-006).
3. **The Phase 01 file has no room for the items of Phase 02** (KI-069; section 10). Its per-frame and census
   limits are breached by every run that holds an item of Phase 02, also by the Phase 01 composition of this
   commit (its HUD feedback). Reading those breaches needs the accounting of R9 item 5 and R19. Proposed
   follow-up: the next derivation of the corridor's scene budgets, with the FLOW items running, by the method of
   `docs/PERFORMANCE_BUDGETS.md` section 6.
4. **A frame-time row in the accounting.** The tables script takes no addition for a p99 row, so the one p99
   breach of `density_4_scale1` stands by R19 although the median of its three runs stays inside (section 4.6 item
   2). The gate review judges whether that reading is the right one; the gate stays blocked by R9 item 3 either way.
5. **The margins at the deciding points are narrow** (KI-029): density 2 under the proxy stays inside by 0.069 ms,
   density 4 exceeds by 0.037 ms, and the warm runs of `density_4_scale1` spread from 3.733 to 4.305 ms. A repeat
   could move the budget density. The next derivation uses more warm runs at the deciding points.
6. **The benchmark effect clocks are faster than the shipped ones** (section 4.3), so the drawn counts of this
   entry are the caps, which the shipped clocks do not reach (18 of 24 sparks and 13 of 20 accents per racer).
   What the shipped effects cost in a race is at most what is measured here; it is not measured separately.
7. **Two pipeline compilations inside the measured interval** in every run with the FLOW effects (sections 4.1 and
   9). No frame over 33 ms results; which draw compiles them was not examined. The warm-up of the scene change
   (Phase 09) is the designed place to absorb them.
8. **Every scene becomes ready later than in entry 2** (warm medians 1121 to 1152 ms against 957 to 996 ms;
   section 9), also the track-only scene; the cause was not examined.
9. **The first second of the first race of a process holds the longest frames** (25.188 to 45.104 ms in the warm
   release race runs, five runs over 33 ms in both builds; section 11.5; KI-043), as in entry 2. No restart has a
   long frame.
10. **No RAM figure in a release build** (KI-027); the debug build is the labelled memory source.

## 15. Unverified, blocked, or not applicable yet

- **The performance gate of Phase 02:** **BLOCKED** (section 4.6; section 14 item 1; KI-071).
- **The game meeting the 120 FPS target of 09** (8.33 ms, 1 % low of at least 90 FPS) on the reference PC: **not
  claimed**. The prototype corridor with FLOW stays inside both numbers on the reference PC with the release build
  (section 4.6, R9 item 4); the finished game has athletes, card effects, networking and production art that this
  corridor does not have.
- **Lower-spec configuration** (stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS): **unverified, external,
  BLOCKED** (EXT1; KI-003). The `low` profile on the reference PC (p99 2.947 ms, section 6) and render scale 2.0
  (section 7) are labelled proxies, not lower-spec hardware.
- **Representative midrange PC:** **unverified, BLOCKED** (EXT1; KI-004; D-025 names the hardware classes as an
  assumption, and no such machine exists).
- **Platform GPU and CPU profilers and the interactive Godot profiler:** **BLOCKED** (KI-006); every value is the
  engine's own monitor or render time.
- **Which part of the FLOW effects costs the GPU time under the proxy:** **unverified** (section 8.1).
- **Network rates:** **not applicable yet** (Phase 05). **Championship scenario:** **not applicable yet** (Phase
  06; KI-023).
- **Load stalls of the application's scene changes:** **not measurable yet**; the start and restart stalls of
  section 11 are those of this benchmark scene (KI-023).
- **RAM of the process in a release build:** **unverified** (KI-027).
- **Voices at once beyond 5:** **unverified**; another sequence of FLOW events could overlap more cues (the cap is
  8).
- **What the cues sound like to a person:** **unverified** (KI-007); this entry measures their voices, nodes and
  cost only.
- **The unmeasured part of the reserved share** (2.382 ms for card effects, networking and the final athletes):
  **unverified assumption** (A-053). Phases 05, 07 and 09 measure those items.
- **A player's first launch with an empty driver cache:** **unverified** (section 9).
- **Other load on the machine during the runs:** **unverified.** A worker cannot see other processes; every run had
  the focus, and no two runs overlapped beyond the 1 s tolerance of the check. The smallest computed gap between
  two runs (-0.198 s) lies inside the whole-second resolution of the recorded start time (section 3); the runs
  were started one after the other, and consecutive scene-ready times lie about one run length apart (26 to 27 s
  for the runs of 20 s; the log sections 5.2 and 9).
- **Whether `high` is the "visually faithful recommended preset" of 09:** **unverified** (the visual gates of
  Phase 08).
- **Export through `tools/dev/export`:** **not run** (denied; KI-030); the engine command of A-042 was used.
- **The units of the render-time values and of the primitives monitor:** **unverified** (KI-025).
- **Independent review of this entry:** **not done yet**: the review of task `02-phase02-performance-fix1-1` and
  the Phase 02 gate.
