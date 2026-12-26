## 9. Phase 02 additions of the FLOW corridor (dated 2026-12-26)

_Added on 2026-12-26 by task `02-phase02-performance` and written again the same day, before it was committed, by
its repair `02-phase02-performance-fix1-1` after the independent review (REV-02-PERF-1 to -5), at commit
`0f4f098661e720d166e7da1e10c9f52aaa86adb9` (the working tree also held the uncommitted files of both tasks;
`docs/PERFORMANCE_REPORT.md` entry 3 section 1). Sections 1 to 8 above are unchanged: the targets of section 1,
the reserved share of section 4, the Phase 00 values of section 5.2, the rules of sections 6 and 7 and the Phase
01 values of section 8 stand as written, and so do `budget_phase00_greybox_scene.json`,
`budget_phase01_stress_corridor.json` and `budget_09_reference_targets.json`. This section budgets only the
quantities that Phase 02 adds to the stress corridor (the FLOW effects, the HUD of this commit and the cues), by
the method of section 6._

Short names in this section: **EV** is `development/autonomy/evidence/02-phase02-performance-fix1-1` (the repair);
**EV3** is `development/autonomy/evidence/02-phase02-performance` (the first campaign, superseded; section 9.8);
**entry 3** is `docs/PERFORMANCE_REPORT.md` entry 3; **R1** to **R14** are the rules of `EV3/COMMANDS.md` section
7, **R16** to **R20** those of `EV/COMMANDS.md` section 3 and **R21** that of its section 12, each written before
the runs it judges. Every table row below is a row of `EV/tables2.md`, which `EV/check_runs.gd` writes from the
result files of the second repair campaign, and the script checks that.

### 9.1 What was measured, and how

- **Corridor:** the stress corridor with FLOW (`docs/BENCHMARKING.md` section 16.13; preset `stress_flow`): every
  count of `stress_representative` (section 8.1), with the four racers on the race simulation with FLOW on
  recorded scripts that use perfect actions, Powerstep chains up to charge 3, mini-turbos, boosts and an Overdrive
  at 26 opportunities of the course, the FLOW effects drawn at their caps in every tier (rule R17; the benchmark
  tunables of `resources/benchmark/stress_flow_race.tres`, entry 3 section 4.3), the FLOW feedback of the HUD and
  the cues.
- **Build and conditions:** the exported release build (TD-020) `builds/perf_phase02_fix2/perf_phase02_fix2.exe`
  of the second repair campaign (rule R21: exported after the change of KI-071 to the update of the FLOW effects,
  which changes no cap, count or drawn instance), Forward+ on D3D12 (TD-043), 60 ticks per second (TD-041),
  1920x1080, VSync off, no frame cap, seed 20261222, 5 s warm-up and 20 s measured (race runs: 0 s and 330 s), the
  reference PC of section 2 (the same machine record as in sections 5 and 8).
- **Method of section 6, as written:** on the recommended profile (`high`, R5), `--density` doubled from 0.5 at
  render scale 2.0 until the first point that does not stay inside the unreserved share, and at render scale 1.0
  up to the last density run at render scale 2.0; one cold run and three warm runs per point; each point judged
  on the median of its warm p99 frame times against the unreserved share in force; the cost of the reserved items
  measured (R6) before the sweep was judged. 96 runs in all (92 release, 4 debug), every one valid at its first
  attempt; entry 3 sections 5, 8 and 10.

### 9.2 The reserved share

{{TABLE The cost of the reserved items (R6), exported release build}}

The measured cost of the reserved items that exist, with FLOW and the FLOW effects at their caps, is 1.579 ms of
p99 (bound 1.691 ms), below the 4.165 ms of section 4. **The reserved share of A-053 stands: the unreserved share in
force stays 4.165 ms.** The 2.586 ms that the measured items leave stay an unverified planning reserve for card
effects, networking and the final athletes. The frame-time targets of section 1 are unchanged.

### 9.3 The sweep and the budget density

{{TABLE Density sweep (R7): median warm p99, exported release build}}

**The budget density of the FLOW corridor is 0.5**, by the rule of section 5.1: at render scale 2.0 density 0.5
stays inside by 0.071 ms and density 1 exceeds by 0.056 ms; at render scale 1.0 density 0.5 and density 1 stay
inside. This is below the budget density 4 of the Phase 01 corridor (section 8.3): **under the render-scale 2.0
proxy the items of Phase 02, with the FLOW effects at their caps, take part of the scenery budget of Phase 01** (R9
item 3). That is a breach, and the performance gate of Phase 02 is recorded as **blocked** (entry 3 section 4.6;
KI-071). The Phase 01 values of section 8 and their budget density are not changed by it. The margins at the
deciding points are narrow, and the proxy points read more render GPU time than in the first repair campaign
(entry 3 section 8.1; KI-029).

### 9.4 The budgets of the quantities that Phase 02 adds

{{TABLE The quantities that Phase 02 adds (R18): largest value of the warm runs at the budget density 0.5}}

- **The rule (section 6, R8 as amended by R18 before the runs; R21 item 6).** The budget of each quantity is the
  largest value that any warm run at the budget density recorded: the three runs at render scale 1.0, the three at
  2.0 and the three full race runs `races_d0p5` (330 s, five complete races each); nothing is interpolated or
  extrapolated. The largest of the six 20 s runs and that of the three race runs stand beside it. Every value is
  marked **first measured budget**. All but one did not change with `--density` or with the length of the run
  (last column), so each means "this many were present in every run that stayed inside the share": **no capacity
  was established for them**. Adding an effect, a node, a material or a voice needs a new measurement by the same
  method.
- **The voices at once.** `audio.voices_max` is 4 in every 20 s run and 5 in every race run (at density 1 and 0.5;
  no cue dropped, cap 8), so its budget is **5**. The limit of 4 of the first campaign came from 20 s runs only
  and was breached by its own race runs; it is superseded (REV-02-PERF-1; KI-070).
- **Not budgeted here:** the per-frame cost of the additions (draw calls, primitives, objects in a frame, video
  and texture memory, frame time). It is reported as the layer differences of entry 3 section 5.3 and the
  additions of its section 10.2, not as a budget (KI-069).
- **Result files:** `EV/bench2/density_0p5_scale1_warm1.json` to `_warm3.json`, `density_0p5_scale2_warm1.json`
  to `_warm3.json` and `races_d0p5_warm1.json` to `_warm3.json`; the FLOW corridor at density 1:
  `EV/bench2/baseline_warm1.json` to `_warm3.json` and `races_warm1.json` to `_warm3.json`; all in
  `EV/bench2/INDEX.md`.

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
  run of `baseline`, of the budget density and of both race configurations is inside every limit (exit status 0).
- The Phase 01 file reports breaches on every run that holds an item of Phase 02, because its limits hold no room
  for them (KI-069). By R9 item 5 and R19 (entry 3 sections 4.6 and 10.2) every breach of the warm runs of
  `p01_composition`, `baseline` and the Phase 01 composition at density 4 is accounted for by the census of the
  additions and the growth of the HUD; `density_4_scale1` was not run in this campaign (R7 ended the sweeps at
  density 1).

### 9.6 What is in force, and what stays provisional

- For the FLOW stress corridor: the unreserved share of 4.165 ms; for the Phase 01 quantities, the Phase 01
  values of section 8.4 and their file, read with the accounting of R19 while the file has no room for the Phase
  02 items (KI-069); for the quantities that Phase 02 adds, the values of section 9.4 and the file of section 9.5.
  The Phase 00 values stay the budgets of the greybox corridor.
- **The performance gate of Phase 02 is blocked** (section 9.3; entry 3 sections 4.6 and 14): the values of this
  section are first measured budgets of the additions, not a statement that the FLOW corridor keeps the scenery
  budget of Phase 01.
- Every value of this section is **provisional**: placeholder racers on a temporary rig, a HUD without final art,
  synthesised cues, effect clocks of the benchmark that are faster than the shipped ones (so the caps are
  reached), one machine, a reserved share whose larger part (2.586 ms) is still assumed, a sweep that scales
  scenery instance counts only and narrow margins at the deciding points (KI-029). A later derivation by the same
  method (section 6) confirms or refines them, in a new dated section, with these values kept.

### 9.7 No relaxation

{{TABLE The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build}}

No limit of sections 1 to 8, of the Phase 00 and Phase 01 files or of the 09 targets was edited, and no count of
the corridor was changed; this section is an addition. R9 item 3 counts a breach, and the gate is recorded as
blocked instead of changing any rule or limit after the runs. These statements are limited to the prototype
corridor, the reference PC and the exported release build; they do not say that the game meets a target of 09.

### 9.8 The earlier campaigns (superseded)

- **The first campaign** (task `02-phase02-performance`, `EV3/tables.md`) came from a FLOW race whose effects
  never reached their caps in tiers 2 and 3 (REV-02-PERF-3) and from 20 s runs only: budget density 4 (density 4
  at render scale 2.0 inside by 0.034 ms), a cost of the reserved items of 1.310 ms, and the same 22 counts as
  section 9.4 with `audio.voices_max` 4.
- **The first repair campaign** (`EV/tables.md`, builds `perf_phase02_fix`, before the change of KI-071) measured
  every configuration with the effects at their caps: budget density 2 (density 4 at render scale 2.0 above the
  share by 0.037 ms), a cost of the reserved items of 1.783 ms, and the same 23 values as section 9.4; its gate was
  blocked as well.

The second repair campaign measured every configuration again on new builds; its values above replace them. The
result files of both earlier campaigns stay unchanged (`EV3/bench/`; `EV/bench/` and `EV/bench_debug/`).
