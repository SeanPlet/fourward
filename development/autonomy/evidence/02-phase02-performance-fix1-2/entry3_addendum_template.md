# Entry 3 addendum (2026-12-26): the third repair campaign of the Phase 02 measurement (D-029), exported release build

## 1. Scope of this addendum

- **Date and commit.** Measured and written on 2026-12-26 by task `02-phase02-performance-fix1-2`, the follow-up
  repair of the Phase 02 performance measurement that decision D-029 (owner delegate) scheduled after task
  `02-phase02-performance-fix1-1` stopped blocked on one breach of gate criterion G6 (KI-071). The runs were made at
  commit `03bc28aa10e0f529f6db56ccdad520eb70d3f15f`: `git rev-parse HEAD` gives it, and `git log` shows that it was
  committed at 2026-12-26T16:09:15Z, with no later commit, before the export of the builds, their preflight runs
  (started 17:22:40 UTC) and the first measured run (scene ready 17:23:19 UTC). **The working tree also held the uncommitted files of the three tasks
  of this measurement**: those that entry 3 section 1 lists, and the changes of this repair, all made before the
  export: the diagnostic arguments `--phase02-off`, `--part-costs` and `--phase02-toggle` of the harness (additions;
  `docs/BENCHMARKING.md` section 16.14), the change of the FLOW effects (`scripts/racers/racer_effects.gd`,
  `scripts/racers/racer_effects_model.gd` and the new shaders `assets/effects/racer_effect_spark.gdshader` and
  `racer_effect_fade.gdshader`) and of the offscreen markers (`scripts/ui/hud_offscreen_markers.gd`,
  `scripts/ui/race_hud.gd`), with their tests (`tests/racers/test_racer_effects.gd`,
  `tests/racers/probe_effects_cost.gd`, `tests/benchmark/test_bench_flow_corridor.gd`). No script, scene or resource
  that the builds load changed after the export (R22 item 2). Changed after the last rendered run: the evidence
  tools of EV, the two counts of distinct materials of `resources/benchmark/budget_phase02_flow_additions.json` (36
  to 24) with the text checks of `tests/benchmark/test_bench_budget_phase02.gd`, this addendum, section 9 of
  `docs/PERFORMANCE_BUDGETS.md`, and the updates of `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md`. The
  supervisor's own ledger files under `development/autonomy/` were modified as well. `project.godot` and
  `export_presets.cfg` did not differ from the commit.
- **What this addendum replaces.** Entry 3 above stays as it was written: it reports the second repair campaign.
  This addendum reports **the third repair campaign**, which measured every configuration again on new builds.
  **Where a number or a verdict of this addendum differs from entry 3, this addendum replaces it.** Every table of
  sections 2 to 13 below comes from the third repair campaign; entry 3 and its first two campaigns are quoted only
  as superseded (section 1.1).
- **What was measured.** The corridor of entry 3 section 1, unchanged: preset `stress_flow`, every count of
  `stress_representative`, the four racers on the real `RaceSimulation` with FLOW at 60 ticks per second on the four
  recorded scripts, the FLOW effects drawn at what the four racers can show at once in every tier (rule R17), the
  FLOW feedback of the HUD, the boost field of view and the cues, with the benchmark tunables of
  `resources/benchmark/`. No cap, count, tunable, script, course or gameplay value changed. It is a performance
  prototype with temporary assets, on one machine, the reference PC (section 2). **Every gate number comes from the
  exported release build** (TD-020); the exported debug build ran one configuration, as the labelled memory source
  (KI-027). The editor binary ran the tools, the diagnostic probes of section 5.5 and `tests/race/step_cost.gd`,
  whose numbers stand in one table labelled "headless editor binary" (section 5.4).
- **What this repair did.** (1) It isolated the cost of each Phase 02 item under the render-scale 2.0 proxy at
  density 1 on two diagnostic builds (section 5.5): drawing all eight drawn items costs 0.0226 ms of render GPU
  time, and the long frames of the proxy were frames that the main thread made long, mostly by the update of the
  FLOW effects (172.8 µs per frame) and the offscreen markers (47.4 µs). (2) It lowered that cost at the root (section
  3): the FLOW effects are animated on the GPU from the data of their birth, and their instances are written only
  when a particle is born or dies; the markers keep their measures. In a probe of the editor binary the update of
  the FLOW effects of four racers fell from 235.1 to 90.8 µs per frame (mean), and the same frames look the same
  (0, 1, 0 and 4 of 921,600 pixels differ). (3) It wrote rule R22, the decision rule for close points, before the
  export. (4) It exported both builds again and repeated every run of the campaign by R16 to R22.
- **The outcome: gate G6 is not passed** (rule R20; section 4.6). **R9 items 1 to 4 have no breach**: the breach of
  the proxy that D-029 scheduled this repair for is not seen (density 1 at render scale 2.0: median of nine warm
  p99 values 3.955 ms against 4.165 ms; in the second repair campaign 4.221 ms), and the budget density is 4, as in
  Phase 01. **R19 item 3 gives one breach**: the sweeps reached density 4 at render scale 1.0 again, and one row of
  `density_4_scale1` is not accounted for by the additions measured at density 4: the highest draw calls of
  `density_4_scale1_warm3`, 311 against the Phase 01 limit 285, of which the additions account for 24, so 287 > 285.
  G6 is recorded as not passed (OPEN, KI-071). Nothing was relaxed to pass: no limit, budget, target, statistic or
  count of the corridor changed.
- **What this addendum does not say.** It does not say that the game meets a target of 09. Every statement below is
  limited to the prototype corridor, the reference PC and the build type that its table names. The lower-spec and
  midrange targets of 09 are unverified (section 15).
- **Runs.** 144 measured runs, each a process of its own: 140 on the exported release build (29 configurations,
  each with one cold run and three warm runs: the 25 of rule R4 that the sweeps of R7 called for, `races_d4` of rule
  R18 and the 3 of rule R19; and 24 extra warm runs, six for each of the four close points of R22, in blocks 2 and
  3) and 4 on the exported debug build (`races_debug`: one cold run, three warm runs). Every run gave `valid=true` at its first
  attempt; no run failed, none was invalid, none was repeated, none was dropped (`RUN_INTEGRITY files=144 problems=0
  not_counted=0 log_result_lines=144/144 log_commands=144/144 same_machine_record=144/144`, the log section 9.4).
  Every result file is kept and indexed: `EV/bench3/INDEX.md` (140 files) and `EV/bench3_debug/INDEX.md` (4 files).
  Two preflight runs of 3 s (`EV/preflight3/`) checked both builds before the first measured run; the diagnostic
  runs of `EV/diag_gpu02/` and `EV/diag_gpu02b/` (section 5.5) came before the change and the rule. Neither are
  measurements of the plan, and they enter no table.
- **How to read a cell.** `median (min–max)` over the warm runs of one configuration (nine for each close point of
  R22, three for every other configuration); the median is taken by nearest rank, so it is always a measured run.
  Cold runs stand in tables of their own. Release and debug numbers stand in tables of their own, except the lists
  of facts that hold in both builds (the FLOW events, the end hashes, the effects at their caps and the cues,
  section 4) and two lists of instrument facts (sections 11.5 and 12); their rows or titles name the build.

Short names: **09** is `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md`; **the plan** is
`docs/plans/PHASE_02.md`; **A-nnn** and **TD-nnn** are entries of `docs/TECHNICAL_PLAN.md`; **D-nnn** is an entry of
`development/autonomy/DECISIONS.md`; **KI-nnn** is an entry of `docs/KNOWN_ISSUES.md`; **EV** is
`development/autonomy/evidence/02-phase02-performance-fix1-2` (this repair); **EVF1** is
`development/autonomy/evidence/02-phase02-performance-fix1-1` (entry 3 and the first repair campaign); **EV3** is
`development/autonomy/evidence/02-phase02-performance` (the first campaign); **EV2** is
`development/autonomy/evidence/01-performance-baseline` (entry 2); **the log** is `EV/COMMANDS.md`; **R1** to **R14**
are the rules of `EV3/COMMANDS.md` section 7, **R16** to **R20** those of `EVF1/COMMANDS.md` section 3 and **R21**
that of its section 12 (entry 3 section 1); **R22** is the rule of the log, section 6.2, written before this
campaign's export and its first measured run; **the tables** is `EV/tables3.md`, written by `EV/check_runs.gd` from
the result files. Every table of sections 2 to 13 is copied from it unchanged by `EV/compose_docs.gd`, and
`check_runs.gd` checks that every table row of this addendum and of section 9 of `docs/PERFORMANCE_BUDGETS.md` is
one of its rows (`DOCUMENT_CHECK`, the log section 9.7). The **unreserved share** is 4.165 ms: one half of the 8.33
ms frame of 09 (A-041, confirmed by the measured cost of the reserved items in A-053 and again in section 5.3).

### 1.1 The earlier campaigns (superseded)

Kept for the record only; no number of them enters a table of this addendum.

- **The first campaign** and **the first repair campaign**: entry 3 section 1.1 (budget density 4 with effects
  that never reached their caps, and budget density 2 with a breach of R9 item 3 at density 4 and one of R19 by the
  p99 of `density_4_scale1_warm2`).
- **The second repair campaign** (entry 3 above; `EVF1/tables2.md`; 92 runs on
  `builds/perf_phase02_fix2/perf_phase02_fix2.exe` and 4 on its debug build, after the first change of KI-071): a
  `baseline` p99 of 3.193 ms, a cost of the FLOW effects of +0.381 ms of p99, a cost of the reserved items of 1.579
  ms, a budget density of 0.5 (density 1 at render scale 2.0 above the share: median warm p99 4.221 ms, 4.184 to
  4.222 ms, a breach of R9 item 3), no breach of R19 (item 3 had no run: R7 ended the sweeps at density 1) and 36
  distinct materials of the FLOW effects. Its gate was recorded as blocked. Its result files stay in `EVF1/bench2/`
  and `EVF1/bench2_debug/`.

## 2. Hardware and configuration

{{TABLE Hardware and configuration (the same record in all 144 result files)}}

One machine record in all 144 result files (`same_machine_record=144/144`). The builds were exported by the engine
command of A-042 (`tools/dev/export` was denied; KI-030): `tools/dev/godot --headless --export-release "Windows
Desktop" builds/perf_phase02_fix3/perf_phase02_fix3.exe` and `--export-debug "Windows Desktop"
builds/perf_phase02_fix3_debug/perf_phase02_fix3_debug.exe`, both with exit status 0 (the log section 7.0).

## 3. Method

- **Rules.** R1 to R14, R16 to R20 and R21 apply unchanged (entry 3 section 3). **R22** (the log section 6.2) was
  written in session 4 of this repair, after the change below and before any build of this campaign was exported or
  any run of it measured. It names the builds, folders and log of the campaign and adds the decision rule for close
  points: a point judged by R9 items 1 to 3 is *close* when the median of its first three warm p99 values lies
  within S = 0.496 ms of 4.165 ms (3.669 to 4.661 ms); a close point gets three more warm runs in block 2, right
  after the configurations of R19, and three more in block 3, at the start of a later worker session, and stays
  inside when the median of all nine warm p99 values is at most 4.165 ms. S is the largest difference between two
  worker sessions of the median warm p99 of one configuration on one diagnostic build, measured by a logged script
  before the rule (the configuration `l10` of `diag_gpu02`, `--audio=off` as in `layers_10_flow_fx`: 4.415
  against 3.919 ms; the log section 6.1). R22 changes no limit (4.165 ms), no statistic (the median of the warm p99) and no earlier rule; it was not
  changed after any outcome.
- **The change measured (KI-071, second step; the log section 5).** An instance of a FLOW effect now holds its
  particle as it was born (transform, colour, and as custom data the velocity and the birth time of a spark, or the
  birth time of a streak or band). `racer_effect_spark.gdshader` moves a spark by the same ballistic arithmetic as
  `RacerEffectsModel.spark_position` and fades it; `racer_effect_fade.gdshader` fades streaks and bands. Both are
  unshaded, alpha-blended, drawn on both faces and cast no shadows, as the materials before. Each racer has one
  shader material of each kind, given the drawn race time once per frame. A pool is written only in a frame in which
  one of its particles was born or died; when its ring is full, only the born slots are written; a buffer is handed
  to the renderer only when it changed. The pips keep their material and set their colours once. The offscreen
  markers read their theme measures once and reuse one array of keep-out rectangles. Caps, counts, drawn instances,
  the simulation and every pinned hash are unchanged (sections 4.2 and 4.3).
- **The pictures.** The effects are temporary art. The same four frames of a fixed-step capture (charge 1 skid,
  charge 2 with a boost, charge 3 with the Overdrive and the accent band) were drawn before the change and after it:
  0, 1, 0 and 4 of 921,600 pixels differ (single pixels at the edge of a shape, largest level 214 and 233); the
  drawn counts are the same (the log section 5.3; `EV/captures_before/`, `EV/captures_after3/`,
  `EV/captures_diff/`). No visible change of the FLOW feedback.
- **Order and sessions.** Block 1 in the order of R16 item 5 (sessions 4 and 5 of this repair), block 2 (session 5)
  right after the three configurations of R19, `races` and `races_debug` after it (session 5), block 3 at the start of
  session 6, then `races_d4` and the step cost. The four close points were `density_0p5_scale2`, `density_1_scale2`,
  `density_2_scale2` and `density_4_scale2`; no other point was close. First scene ready 2026-12-26T17:23:19Z, last
  19:52:14Z. The run form, the conditions and the copy of the files are those of entry 3 section 3 with the build
  names of this campaign (the log section 7). The smallest gap between two runs, -0.208 s, lies inside the
  one-second resolution of `run.started_utc` (only a gap below -1 s counts as an overlap).
- **The tables of the rules.** The title of the table of section 4.6 keeps the wording of the earlier tools; in
  this campaign every run stands in section 7 of the log, and the rules in the sections named above.

## 4. The baseline configuration

`baseline` is the FLOW corridor at density 1, render scale 1.0, profile `high`, with every layer, the FLOW effects
and the cues on.

### 4.1 The metric list of 09

{{TABLE The metric list of 09: `baseline`, warm runs, exported release build}}

### 4.2 The FLOW race and the end of the simulation

{{TABLE FLOW events per racer and the end of the simulation, `baseline` and the race runs}}

{{TABLE End state hash by configuration (every run with the simulation on, cold and warm)}}

Each racer earns 9 FLOW grants, 6 perfect actions, 3 qualified Powersteps and 1 Overdrive in a 20 s run, and in a
race run of 330 s 129 FLOW grants, 83 perfect actions, 46 qualified Powersteps, 5 mini-turbos, 20 boosts and 5
Overdrives, the same for the four racers and in both builds; hits 0 and falls 0 in every run. Every configuration has one end state hash in all its runs, cold and warm,
with the same seed: `6269d44a609a07bb` for the FLOW corridor at tick 1500, `0df40f960ff48989` for the Phase 01
composition and `1a1bcb1655b9c436` for the race runs at tick 19800 in both builds, the same hashes as entry 3.

### 4.3 The FLOW effects at their caps

{{TABLE The FLOW effects at their caps (all 96 runs with the FLOW effects on, both builds)}}

R17 holds in every one of the 96 runs with the FLOW effects on: every effect reaches what the four racers can show
at once inside the measured interval (the lit pips show the charge, 1, 2 or 3 per racer in tiers 1 to 3, and the
rest of the three are unlit), and the instances of every effect stay constant at their caps.

### 4.4 The cues

{{TABLE The cues (every configuration with the cues on, cold and warm runs, both builds)}}

At most 4 voices play at once in a 20 s run and 5 in a race run, against the cap of 8; no cue is dropped.

### 4.5 The census of the Phase 02 additions

{{TABLE Census of the Phase 02 additions, warm runs (`phase02_additions`)}}

The FLOW effects have 24 distinct materials (entry 3: 36): one shader material of the three spark tiers, one of the
trail and the band and one material of each of the four pip effects per racer.

### 4.6 The rules applied, and the gate

{{TABLE The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build}}

**The performance regression gate of Phase 02 (G6) is not passed** (R20, `gate=blocked`), for the prototype
corridor on the reference PC and the exported release build. One rule written before the runs gives a breach:

1. **R19 item 3.** Of the 30 breaches of the Phase 01 file by the three warm runs of `density_4_scale1`, 29 are
   accounted for by the additions measured at density 4. One is not: the highest draw calls of
   `density_4_scale1_warm3`, 311 against the limit 285. The additions measured at density 4 (the FLOW race with its
   FLOW panel +2, the FLOW effects +19, the cues +0, the growth of the HUD +3: +24) leave 287, 2 above the limit
   (section 10.2). The two other warm runs read 307 (283 after the additions), as every warm run of
   `d4_layers_10_flow_fx` does. By R19 item 4 a Phase 01 quantity grew, so by R20 the gate is not passed.
2. **R9 items 1 to 4 have no breach.** `baseline` (2.995 ms) and the Phase 01 composition at this commit (2.635 ms)
   stay inside the unreserved share; every sweep point at density 4 or below stays inside at both render scales
   (the four close points by the median of nine: density 0.5 3.920 ms, density 1 3.955 ms, density 2 4.015 ms,
   density 4 4.091 ms at render scale 2.0); the medians of `baseline` are inside both reference-PC numbers of 09
   (for this corridor, on this PC and build; not a statement that the game meets a target). **The breach that D-029
   scheduled this repair for** (R9 item 3, `density_1_scale2` 4.221 ms in the second repair campaign) **is not seen
   in this campaign.**
3. **R9 item 5** applies the additions measured at density 1 to the runs at density 4 and leaves seven rows of
   `density_4_scale1` (primitives and objects, which grow with the density) not accounted for; R19, which replaces
   it, judges them with the additions measured at density 4 and accounts for them. Every breach of the warm runs of
   `p01_composition`, `baseline` and `d4_p01_composition` is accounted for (R19 item 2: 18 breaches, 0 not
   accounted for).

R17 holds in every run with the FLOW effects on, and no warm run of R18 breaches the Phase 02 file (section 10.1).
By R9 and R20 a breach is fixed inside the scope and measured again, or the gate is recorded as blocked. This
repair did the first for the breach of R9 item 3 (sections 3 and 5.5), and its campaign found the breach of R19
item 3; by R22 item 9 the gate is recorded as not passed (OPEN, KI-071), and section 14 item 1 names the next fix.
**No limit, budget, target, statistic or count of the corridor was changed.**

Two findings of the first campaign stay resolved beside the rules: **KI-061** (last row: the static memory of the
debug build grows by 16,920 bytes from race 1 to race 5 in each of the four runs, read directly; section 11.3) and
**KI-062** (section 12).

## 5. Layer by layer, and the cost of the reserved items

Each layer configuration adds one part of the corridor to the one before (entry 3 section 5): the scenery layers
with the simulation, the HUD, the FLOW effects and the cues off, then the simulation, the HUD with its FLOW panel,
the capped effects of Phase 01, the FLOW effects, and the cues (`baseline`).

### 5.1 The configurations

{{TABLE Layer by layer, warm runs, exported release build}}

### 5.2 What each step adds

{{TABLE What each step adds (differences of the medians above), exported release build}}

### 5.3 The cost of the reserved items (R6)

{{TABLE The cost of the reserved items (R6), exported release build}}

The measured cost of the reserved items with FLOW is 1.432 ms of p99 (bound from the spreads 1.542 ms): at most
4.165 ms, so the reserved share of A-053 stands and the unreserved share in force stays 4.165 ms; 2.733 ms of the
share stay an unverified reserve for card effects, networking and the final athletes. At render scale 1.0 the step
of the FLOW effects reads +0.414 ms of p99 and +0.2638 ms of mean frame time (entry 3: +0.381 ms of p99). The
switch `--flow-fx` moves the FLOW effects, the camera feedback and the HUD feedback (callouts, boost overlay and
offscreen markers) together; the change of section 3 lowered the update of the effects in the probe of section 5.5,
but the difference of the medians of this step at render scale 1.0 did not fall, and its parts were not measured
separately on the builds of this campaign (section 14 item 2).

### 5.4 The simulation inside rendered frames, and its step and replay cost

{{TABLE The simulation inside rendered frames (R11 b), warm runs, exported release build}}

Inside rendered frames of the exported release build the race of four with FLOW costs about 200 µs per tick (mean)
and 16.6 to 23.8 µs per drawn frame; switching the simulation on changes the p99 frame time by -0.009 ms.

{{TABLE Step and replay cost, headless editor binary (R11 a; not frame times, not the exported build)}}

These are numbers of the headless editor binary (`tests/race/step_cost.gd`, the log section 7.7, `EV/step_cost3.log`),
beside the Phase 01 numbers; they are not frame times and not numbers of the exported build. With FLOW a step of four
racers costs 162.69 µs at 60 ticks per second and 154.97 µs at 120 (0.98 % and 1.86 % of the tick interval); a
replay of 30 ticks after a restore costs 5181 and 5303 µs, with no wrong replay.

### 5.5 The cost of each Phase 02 item under the render-scale 2.0 proxy (diagnostic builds; not gate numbers)

Measured before the change of section 3 and before R22, at density 1, render scale 2.0, profile `high`, 1920x1080, on
two diagnostic exports of the tree of the second repair campaign with the diagnostic arguments
(`builds/diag_gpu02/`, `builds/diag_gpu02b/`; the log sections 1 to 4; `docs/BENCHMARKING.md` section 16.14). The
render GPU time of drawing an item is the mean render GPU time of the frames with the item shown minus that of the
frames with it hidden, inside one run that hides and shows it in blocks of 64 frames (`--phase02-toggle`; ± one
standard error); the main-thread time is the `part_costs` record (`--part-costs`, µs per frame, mean) of one run
with every item against one with `--flow-fx=off --audio=off` (no FLOW effects, HUD feedback, camera feedback or
cues; the FLOW race and its FLOW panel run in both). Lists, not a table of the tables script:

- Sparks of the three tiers: render GPU time 0.0112 ± 0.0045 ms.
- Pips (lit and unlit): 0.0083 ± 0.0042 ms.
- Trail: -0.0002 ± 0.0038 ms. Accent band: -0.0020 ± 0.0043 ms.
- The four FLOW effects together: 0.0183 ± 0.0043 ms; main thread 172.8 µs per frame (341 µs in the slowest 1 % of
  frames).
- FLOW panel: 0.0064 ± 0.0041 ms; its main-thread cost lies inside the HUD update, which reads about the same in
  both runs (18.9 and 4.1 µs against 19.5 and 3.4 µs); the panel is fed in both, so its own cost is not separated.
- Callouts: -0.0007 ± 0.0039 ms. Boost overlay (speed lines, Overdrive flash): -0.0049 ± 0.0037 ms.
- Offscreen markers: -0.0038 ± 0.0032 ms; main thread 47.4 µs.
- The four HUD parts together: 0.0042 ± 0.0042 ms.
- Camera feedback (the boost field of view; not a drawn node, so no toggle run): +0.0328 and -0.0277 ms against
  `all` in two rounds of separate runs (within the drift between runs); main thread 4.7 µs.
- Cues: not drawn; main thread 6.9 µs.
- **All eight drawn items together: 0.0226 ± 0.0045 ms of render GPU time** (about 0.8 % of the 2.7 to 2.85 ms of
  the proxy); main thread 232.4 µs per frame (the sum of the parts 479.4 µs against 247.0 µs in the run with
  `--flow-fx=off --audio=off`).
- The frames of the proxy above 4.165 ms were 1.04 to 1.54 ms above the mean frame of their run, while their render
  GPU time at lags -3 to 3 frames was only -0.07 to +0.37 ms above its mean (in session 1 mostly below +0.06 ms) and
  their render CPU time +0.16 to +0.41 ms at lag +1: the tail of the proxy was made of frames that the main thread
  made long, not by the GPU (the log section 4.1).
- After the change, the probe of the editor binary (`EV/probe_parts.gd`; four racers, every FLOW effect at its cap,
  3000 frames, rendered; the editor binary is a debug build; not a campaign number) gives for the update of the FLOW
  effects 235.1 µs
  per frame before the change and 90.8 µs after it (mean; median 203 and 79 µs, p99 392 and 236 µs, largest 698 and
  400 µs; the log section 5.2).

The proxy point `density_1_scale2` reads 0.266 ms less p99 than in the second repair campaign (3.955 against 4.221
ms) and 0.076 ms less render GPU time (2.7575 against 2.8333 ms). How much of that comes from the change of section 3
and how much from the state of the machine is not separated: the drawing of the items costs about 0.023 ms of GPU
time, and the same diagnostic build read 0.496 ms more median p99 of one configuration in one session than in
another (KI-029).

## 6. Quality profiles, warm runs

{{TABLE Quality profiles, warm runs, exported release build}}

R5: `high` (2.995 ms), `medium` (2.739 ms) and `low` (2.710 ms) all stay inside; `high` is the recommended profile
and the sweeps run on it. `low` on the reference PC is a labelled proxy, not lower-spec hardware.

## 7. 1280x720, 1920x1080 and the render-scale 2.0 proxy

{{TABLE 1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build}}

At 1920x1080 and render scale 1.0 the frame is set by the CPU (render GPU time 0.8915 ms of a mean frame of 1.9289
ms). Under the proxy (four times the 3D pixels; nine warm runs, R22) the frame waits for the GPU: render GPU time
2.7575 ms of a mean frame of 3.2052 ms, p99 3.955 ms.

## 8. Density sweep

R7 on profile `high`: the density doubled from 0.5 at render scale 2.0 until the first point that exceeds the
unreserved share and is not close (R22 item 7), and at render scale 1.0 up to the last density run at render scale
2.0. The points from 0.5 to 4 at render scale 2.0 are close points, each judged on nine warm runs.

### 8.1 Summary

{{TABLE Density sweep (R7): median warm p99, exported release build}}

**The budget density of the FLOW corridor is 4**: at render scale 2.0 every point up to density 4 stays inside
(density 4 by 0.074 ms, by the median of nine; its warm runs range from 4.031 to 4.320 ms) and density 8 exceeds by
0.080 ms; at render scale 1.0 every point up to 8 stays inside. This equals the budget density 4 of the Phase 01
corridor (entry 2). Against entry 2 the proxy points read 0.009 to 0.078 ms more p99 (section 13).

### 8.2 Render scale 1.0

{{TABLE Density sweep at render scale 1.0, warm runs, exported release build}}

### 8.3 Render scale 2.0 (GPU-load proxy)

{{TABLE Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build}}

## 9. Cold runs, separately

One cold run (`--clear-shader-cache`) per configuration of block 1, before its warm runs; the close points have no
extra cold run (R22 item 6).

{{TABLE Cold runs, separately, exported release build (one per configuration, before its warm runs)}}

No cold run of these configurations has a frame over 33 ms (largest 6.568 ms); the cold race runs stand in section
11. The configurations with the FLOW effects compile 6 pipelines inside the measured interval of their cold runs (3
with `quality_low`), and `baseline` 6 in its warm runs as well (section 4.1; entry 3: 2; section 14 item 6). The
scenes become ready in 1132 to 1173 ms (warm medians; cold 1146 to 1211 ms; entry 2: 957 to 996 ms; entry 3: 1122 to
1165 ms).

## 10. The budgets

The budget files are read by the comparison tool after the runs (`scripts/benchmark/tools/compare_results.gd`);
every comparison of R12 (a) to (d), R18 and R19 item 2 was run on every warm run that it names, the extra warm runs
of R22 included (the log section 9.5: `COMPARE_BATCH runs=47 exit0=26 exit1=21 exit2=0`, every line, command and
exit code in `EV/compare_results3.log`), and three direct runs are quoted in the log section 9.6: entry 2
`baseline_warm2` against this `baseline_warm2` (exit 0, `BENCH_COMPARE_OK metrics=31 condition_differences=1`, the
preset), this `baseline_warm2` against the Phase 01 file (exit 1, `BENCH_BUDGET_BREACH limits=17 breaches=8`, every
breach an addition of Phase 02) and `races_d4_warm1` against the Phase 02 file (exit 0, `BENCH_BUDGET_OK limits=23
breaches=0`).

### 10.1 Runs against the budget files

{{TABLE Runs against the budget files (the tool's own verdict), exported release build}}

The Phase 02 file holds on every warm run of `baseline`, of the budget density (all nine at render scale 2.0) and of
both race configurations; the 09 reference targets hold on every warm run of `baseline`. The Phase 01 file reports
breaches on every run that holds an item of Phase 02, because its limits hold no room for them (KI-069); section
10.2 accounts for them. The p99 of `density_4_scale2_warm6` (4.320 ms) breaches the Phase 01 file's 4.165 ms in that
run alone; the point is judged by R9 item 3 with R22 on the median of its nine warm runs (4.091 ms: inside).

### 10.2 The breaches of the Phase 01 file and their accounting (R9 item 5, R19)

R9 item 5 subtracts the additions of Phase 02 measured at density 1; R19 (which replaces it for the verdict) judges
the Phase 01 composition at density 4 by its own additions (item 2) and the runs of `density_4_scale1` by the
additions measured at density 4 (item 3). Each addition is a difference of medians of warm runs.

{{TABLE R9 item 5: the tool's breaches of the Phase 01 budget file, with the Phase 02 additions of the same row}}

{{TABLE R19 item 2: the tool's breaches of the Phase 01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as in R9 item 5}}

{{TABLE R19 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the additions measured at density 4}}

{{TABLE What the FLOW items add at density 1 and at density 4 (R19), differences of the medians of warm runs, exported release build}}

{{TABLE The configurations of R19 beside their density-1 counterparts and entry 2, warm runs, exported release builds}}

The one row not accounted for is a peak: the highest draw calls of one snapshot of one run (`render_counts.draw_calls.max`
of `density_4_scale1_warm3`, 311; 307 in the other two warm runs and in every warm run of `d4_layers_10_flow_fx`).
The highest draw calls that the FLOW effects add is +23 at density 1 and +19 at density 4 (differences of the
medians of the highest values): which of the 36 multimeshes of the FLOW effects are drawn at the moment of the
highest snapshot changes from run to run. What set the peak of 311 was not examined (section 15).

### 10.3 The quantities that Phase 02 adds (R18)

{{TABLE The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 4}}

R18 derives the budget of each quantity from the nine warm runs at the budget density 4 (`density_4_scale1`, the
first three of `density_4_scale2` and `races_d4`); the six extra warm runs of the close point stand beside them.
`resources/benchmark/budget_phase02_flow_additions.json` holds these 23 values (`PHASE02_FILE_CHECK limits=23
equal_to_the_runs=23 provisional=true`); its two counts of distinct materials fell from 36 to 24 with the change of
section 3, and no limit rose (`docs/PERFORMANCE_BUDGETS.md` section 9).

## 11. A full race and five consecutive races

`races` (330 s, density 1) runs five complete races and the start of a sixth in one process; `races_d4` (R18) runs
the same at the budget density; `races_debug` runs `races` on the debug build, the labelled memory source (KI-027).

### 11.1 Release build, warm runs

{{TABLE Race runs, whole run, warm runs, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, warm runs, exported release build}}

{{TABLE Growth from the first to the last complete race, warm runs, exported release build}}

In the three warm runs the longest frame of each start of a process (race 1) is 32.655, 29.557 and 38.651 ms; the
longest frame in the first second of every restart (races 2 to 6) is 8.497 to 10.560 ms. Hitches over 33 ms: 0, 0 and 1 (the start of
race 1 of `races_warm3`); over 50 ms: none. From race 1 to race 5 no node is added and the video memory grows by
131,072 bytes; the recorder stays inside its reserve.

### 11.2 Release build, cold run

{{TABLE Race runs, whole run, cold run, exported release build}}

{{TABLE Per race: start, restarts, hitches and memory, cold run, exported release build}}

{{TABLE Growth from the first to the last complete race, cold run, exported release build}}

The cold run (`--clear-shader-cache`) has its longest frame, 78.406 ms, at the start of race 1; its restarts stay at
8.416 to 10.186 ms.

### 11.3 Debug build, warm runs: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, warm runs, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, warm runs, exported debug build}}

The static memory of the debug build grows by 16,920 bytes from race 1 to race 5 (last snapshot; largest snapshot
17,340 bytes) in each warm run, inside 4 MiB (R10; entry 2: 4,445,596 bytes, which held the recorder's own storage,
KI-061).

### 11.4 Debug build, cold run: memory per race (the memory source, KI-027; not a gate number)

{{TABLE Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number)}}

{{TABLE Growth from the first to the last complete race, cold run, exported debug build}}

### 11.5 Every run with a frame over 33 ms

{{TABLE Every run with a frame over 33 ms (both builds; the preflight runs are not measurements)}}

Every frame over 33 ms of the campaign lies in the first second of race 1 of a race run, the start of the process:
78.406 ms (`races_cold1`), 38.651 ms (`races_warm3`), 35.693 ms (`races_d4_cold1`), 55.143 ms (`races_d4_warm1`) and
65.325 ms (`races_d4_warm3`). No frame over 33 ms lies in the middle of a race or at a restart, and no 20 s run has
one.

## 12. The moving-hazard check of the instrument

{{TABLE The moving-hazard check of the instrument (KI-062), split by build (KI-063)}}

In each of the 128 runs that record the check the drawn moving hazard stays within 0.001 m of the simulated one,
split by build and by the ticks stepped after the measured interval (KI-062; the build column of KI-063).

## 13. Entry 3 against entry 2

Both exported release builds, warm runs, medians; entry 2 is the Phase 01 corridor without FLOW (`p01_composition`
and `d4_p01_composition` are the Phase 01 composition at this commit, compared with entry 2's `baseline` and
`density_4_scale1`).

{{TABLE Entry 3 against entry 2, both exported release builds, warm runs (medians)}}

{{TABLE Entry 3 against entry 2, every compared quantity, warm runs, exported release builds}}

At render scale 1.0 the FLOW corridor reads 0.416 to 0.558 ms more p99 than entry 2 (`baseline` +0.433 ms, +0.2989
ms of mean frame time) with almost the same render GPU time (+0.0051 ms at `baseline`); the Phase 01 composition
of this commit reads +0.073 ms (+0.123 ms at density 4). Under the proxy the points read 0.009 to 0.078 ms more p99
and 0.011 to 0.029 ms more render GPU time than in entry 2.

## 14. Open issues

Lists, not tables: every table of this addendum is a table of `EV/tables3.md`.

1. **Gate G6 is not passed** (section 4.6; R19 item 3; KI-071, OPEN, deferred by D-030). One row of `density_4_scale1`
   is not accounted for by the additions measured at density 4: the highest draw calls of one run, 287 after the
   additions against 285. The breach of the proxy (R9 item 3) that this repair was scheduled for is not seen.
   **Next concrete fix:** lower the draw calls of the FLOW effects at their peak, and make them steady: draw the nine
   multimeshes of a racer as fewer (for example the sparks of the three tiers in one multimesh with the tier colour
   per instance, the four pip effects in one, the trail and the band in one: 36 to 12 for the four racers), keeping
   the caps, the drawn instances and the pictures (before/after captures); export both builds again and repeat every
   run by R16 to R22. Or the gate review decides, on this evidence, how R19 item 3 reads a row of a peak snapshot,
   whose additions are differences of medians of the highest values of other runs. No limit, budget, target or count
   is changed in either case.
2. **The step of the FLOW effects at render scale 1.0** reads +0.414 ms of p99 (+0.2638 ms of mean frame time;
   section 5.3), although the update of the effects fell from 235.1 to 90.8 µs per frame in the probe (section 5.5).
   The switch moves the effects, the camera feedback and the HUD feedback together, and their parts were not
   measured on the builds of this campaign (the diagnostics of section 5.5 ran before the change).
3. **The Phase 01 file has no room for the items of Phase 02** (KI-069; section 10). Reading its breaches needs the
   accounting of R9 item 5 and R19. Proposed follow-up: the next derivation of the corridor's scene budgets, with the
   FLOW items running, by the method of `docs/PERFORMANCE_BUDGETS.md` section 6.
4. **The margins at the deciding points are narrow** (KI-029): under the proxy density 4 stays inside by 0.074 ms by
   the median of nine warm runs that range from 4.031 to 4.320 ms; before R22 one diagnostic build read 0.496 ms more
   median p99 in one session than in another. A repeat could move the budget density.
5. **The benchmark effect clocks are faster than the shipped ones** (entry 3 section 4.3), so the drawn counts are
   the caps, which the shipped clocks do not reach. What the shipped effects cost in a race is at most what is
   measured here; it is not measured separately.
6. **Six pipeline compilations inside the measured interval** in the runs with the FLOW effects (two in entry 3;
   section 9). No frame over 33 ms results; which draws compile them, and whether the four more come from the
   shaders of section 3, was not examined. The warm-up of the scene change (Phase 09) is the designed place to
   absorb them.
7. **Every scene becomes ready later than in entry 2** (warm medians 1132 to 1173 ms against 957 to 996 ms; section
   9), also the track-only scene; the cause was not examined.
8. **The first second of the first race of a process holds the longest frames** (29.557 to 38.651 ms in the warm
   release runs of `races`, up to 65.325 ms in those of `races_d4`, 78.406 ms cold; section 11.5; KI-043), as in
   entries 2 and 3. No frame over 33 ms lies in the middle of a race or at a restart in this campaign.
9. **No RAM figure in a release build** (KI-027); the debug build is the labelled memory source.

## 15. Unverified, blocked, or not applicable yet

- **The performance gate of Phase 02:** **NOT PASSED** (section 4.6; section 14 item 1; KI-071, OPEN, deferred).
- **The game meeting the 120 FPS target of 09** (8.33 ms, 1 % low of at least 90 FPS) on the reference PC: **not
  claimed**. The prototype corridor with FLOW stays inside both numbers on the reference PC with the release build
  (R9 item 4); the finished game has athletes, card effects, networking and production art that this corridor does
  not have.
- **Lower-spec configuration** (stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS): **unverified, external,
  BLOCKED** (EXT1; KI-003). The `low` profile on the reference PC (p99 2.710 ms, section 6) and render scale 2.0
  (section 7) are labelled proxies, not lower-spec hardware.
- **Representative midrange PC:** **unverified, BLOCKED** (EXT1; KI-004; D-025 names the hardware classes as an
  assumption, and no such machine exists).
- **Platform GPU and CPU profilers and the interactive Godot profiler:** **BLOCKED** (KI-006); every value is the
  engine's own monitor or render time, and the per-item costs of section 5.5 come from toggles and timers of the
  harness.
- **How much of the change of the proxy point between the second and the third repair campaign comes from the change
  of section 3, and how much from the state of the machine:** **unverified** (section 5.5; KI-029).
- **What set the peak of 311 draw calls of `density_4_scale1_warm3`:** **unverified** (section 10.2).
- **Network rates:** **not applicable yet** (Phase 05). **Championship scenario:** **not applicable yet** (Phase 06;
  KI-023).
- **Load stalls of the application's scene changes:** **not measurable yet**; the start and restart stalls of section
  11 are those of this benchmark scene (KI-023).
- **RAM of the process in a release build:** **unverified** (KI-027).
- **Voices at once beyond 5:** **unverified**; another sequence of FLOW events could overlap more cues (the cap is 8).
- **What the cues sound like to a person:** **unverified** (KI-007).
- **The unmeasured part of the reserved share** (2.733 ms for card effects, networking and the final athletes):
  **unverified assumption** (A-053). Phases 05, 07 and 09 measure those items.
- **A player's first launch with an empty driver cache:** **unverified** (section 9).
- **Other load on the machine during the runs:** **unverified.** A worker cannot see other processes; every run had
  the focus, and no two runs overlapped beyond the 1 s tolerance of the check (section 3); the runs were started one
  after the other.
- **Whether `high` is the "visually faithful recommended preset" of 09:** **unverified** (the visual gates of Phase
  08).
- **Export through `tools/dev/export`:** **not run** (denied; KI-030); the engine command of A-042 was used.
- **The units of the render-time values and of the primitives monitor:** **unverified** (KI-025).
- **Independent review of this addendum:** **not done yet**: the review of task `02-phase02-performance-fix1-2` and
  the Phase 02 gate.
