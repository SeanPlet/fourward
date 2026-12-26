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

{{TABLE The cost of the reserved items (R6), exported release build}}

The measured cost of the reserved items that exist, with FLOW and the FLOW effects at their caps, is 1.432 ms of
p99 (bound 1.542 ms), below the 4.165 ms of section 4. **The reserved share of A-053 stands: the unreserved share in
force stays 4.165 ms.** The 2.733 ms that the measured items leave stay an unverified planning reserve for card
effects, networking and the final athletes. The frame-time targets of section 1 are unchanged.

### 9.3 The sweep and the budget density

{{TABLE Density sweep (R7): median warm p99, exported release build}}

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

{{TABLE The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 4}}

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

{{TABLE Runs against the budget files (the tool's own verdict), exported release build}}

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

{{TABLE The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build}}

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
