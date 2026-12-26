## 9. Phase 02 additions of the FLOW corridor (dated 2026-12-26)

_Added by task `02-phase02-performance` on 2026-12-26 at commit `0f4f098661e720d166e7da1e10c9f52aaa86adb9` (the
working tree also held this task's uncommitted files; `docs/PERFORMANCE_REPORT.md` entry 3 section 1). Sections 1
to 8 above are unchanged: the targets of section 1, the reserved share of section 4, the Phase 00 values of
section 5.2, the rules of sections 6 and 7 and the Phase 01 values of section 8 stand as written, and so do
`budget_phase00_greybox_scene.json`, `budget_phase01_stress_corridor.json` and `budget_09_reference_targets.json`.
This section budgets only the quantities that Phase 02 adds to the stress corridor (the FLOW effects, the HUD of
this commit and the cues), by the method of section 6._

Short names in this section: **EV3** is `development/autonomy/evidence/02-phase02-performance`; **entry 3** is
`docs/PERFORMANCE_REPORT.md` entry 3; **R1** to **R15** are the rules of `EV3/COMMANDS.md` sections 7 and 13 (R15
written after the outcome of R9 item 5 was known, before its own runs). Every table row below is a row of
`EV3/tables.md`, which `EV3/check_runs.gd` writes from the result files, and the script checks that.

### 9.1 What was measured, and how

- **Corridor:** the stress corridor with FLOW (`docs/BENCHMARKING.md` section 16.13; preset `stress_flow`): every
  count of `stress_representative` (section 8.1), with the four racers on the race simulation with FLOW on
  recorded scripts that use perfect actions, Powerstep, mini-turbos, boosts and Overdrives at 26 opportunities
  of the course, the FLOW effects at their caps, the FLOW feedback of the HUD and the cues.
- **Build and conditions:** the exported release build (TD-020) `builds/perf_phase02/perf_phase02.exe`, Forward+
  on D3D12 (TD-043), 60 ticks per second (TD-041), 1920x1080, VSync off, no frame cap, seed 20261222, 5 s warm-up
  and 20 s measured, the reference PC of section 2 (the same machine record as in sections 5 and 8).
- **Method of section 6, as written:** on the recommended profile (`high`, R5), `--density` doubled from 0.5 at
  render scale 2.0 until the first point that does not stay inside the unreserved share, and at render scale 1.0
  up to the last density run at render scale 2.0; one cold run and three warm runs per point; each point judged
  on the median of its warm p99 frame times against the unreserved share in force; the cost of the reserved items
  measured (R6) before the sweep was judged. 116 runs in all (112 release, 4 debug), every one valid at its first
  attempt; entry 3 sections 5, 8 and 10.

### 9.2 The reserved share

{{TABLE The cost of the reserved items (R6), exported release build}}

The measured cost of the reserved items that exist, with FLOW, is 1.310 ms of p99 (bound 1.471 ms), below the
4.165 ms of section 4. **The reserved share of A-053 stands: the unreserved share in force stays 4.165 ms.** The
2.855 ms that the measured items leave stay an unverified planning reserve for card effects, networking and the
final athletes. The frame-time targets of section 1 are unchanged.

### 9.3 The sweep and the budget density

{{TABLE Density sweep (R7): median warm p99, exported release build}}

**The budget density of the FLOW corridor is 4**, the same as that of the Phase 01 corridor (section 8.3), by
the rule of section 5.1. At render scale 2.0 density 4 stays inside by 0.034 ms and density 8 exceeds by 0.084
ms; at render scale 1.0 every point up to density 8 stays inside. Every point up to density 4 stays inside at
both render scales, so the items of Phase 02 did not take the scenery budget of Phase 01 (R9 item 3). The margin
at the budget point is narrower than in section 8.3 (KI-029).

### 9.4 The budgets of the quantities that Phase 02 adds

{{TABLE The quantities that Phase 02 adds (R8): largest value of the warm runs at the budget density 4}}

- **The rule (section 6, R8).** The budget of each quantity is the largest value that any warm run at the budget
  density recorded (the three runs at render scale 1.0 and the three at 2.0); nothing is interpolated or
  extrapolated. Every value is marked **first measured budget**. None changed with `--density` (last column), so
  each means "this many were present in every run that stayed inside the share": **no capacity was established
  for them**. Adding an effect, a node, a material or a voice needs a new measurement by the same method.
- **The voices at once (KI-070).** The limit of `audio.voices_max` is 4, from the 20 s runs at the budget density.
  The race runs of entry 3 (330 s at density 1) reach 5 voices of the cap of 8, with no cue dropped, so the tool
  reports this one limit as breached on each warm race run (section 9.5). The 20 s interval of the sweep does not
  reach the largest overlap of cues of a full race. **The limit is not raised:** R8 was written before the runs.
  The next derivation measures a full race at the budget density and confirms or refines it in a new dated
  section.
- **Not budgeted here:** the per-frame cost of the additions (draw calls, primitives, objects in a frame, video
  and texture memory, frame time). It is reported as the layer differences of entry 3 section 5.3 and the
  additions of its section 10.2, not as a budget (KI-069).
- **Result files:** `EV3/bench/density_4_scale1_warm1.json` to `_warm3.json` and `density_4_scale2_warm1.json` to
  `_warm3.json`; the FLOW corridor at density 1: `EV3/bench/baseline_warm1.json` to `_warm3.json`; all in
  `EV3/bench/INDEX.md`.

### 9.5 Machine-readable budget file

`resources/benchmark/budget_phase02_flow_additions.json` (schema `fourward.benchmark.budget/1`, marked
provisional) holds the 23 values of section 9.4 and nothing else; the counts of the corridor stay limited by
`budget_phase01_stress_corridor.json`. `tests/benchmark/test_bench_budget_phase02.gd` checks its form, and
`check_runs.gd` checks that each limit equals the value of the runs (`PHASE02_FILE_CHECK limits=23
equal_to_the_runs=23 provisional=true`, `EV3/COMMANDS.md` sections 13.4 and 17). Use:

```
tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<result.json> --budget=res://resources/benchmark/budget_phase02_flow_additions.json
```

{{TABLE Runs against the budget files (the tool's own verdict), exported release build}}

- The file applies to a valid rendering measurement of the FLOW corridor (preset `stress_flow`, FLOW effects and
  cues on) on the reference PC, on an exported release build, with the `high` profile. A run with `--flow-fx=off`
  or `--audio=off` holds no FLOW effect or no cue.
- The Phase 01 file reports breaches on every run that holds an item of Phase 02, because its limits hold no room
  for them (KI-069). By R9 item 5 and R15 (entry 3 sections 4.6 and 10.2) every one of them is accounted for by
  the Phase 02 additions of its row, measured at the density of the run: no Phase 01 quantity grew.

### 9.6 What is in force, and what stays provisional

- For the FLOW stress corridor: the unreserved share of 4.165 ms; for the Phase 01 quantities, the Phase 01
  values of section 8.4 and their file, read with the accounting of R9 item 5 and R15 while the file has no room
  for the Phase 02 items (KI-069); for the quantities that Phase 02 adds, the values of section 9.4 and the file
  of section 9.5. The Phase 00 values stay the budgets of the greybox corridor.
- Every value of this section is **provisional**: placeholder racers on a temporary rig, a HUD without final art,
  synthesised cues, sparks and pips of tiers 2 and 3 that no run drew, one machine, a reserved share whose larger
  part (2.855 ms) is still assumed, a sweep that scales scenery instance counts only, a narrow margin at the
  budget point (KI-029) and voices measured over 20 s (KI-070). A later derivation by the same method (section 6)
  confirms or refines them, in a new dated section, with these values kept.

### 9.7 No relaxation

{{TABLE The rules of the log applied (COMMANDS.md sections 7 and 13), exported release build}}

No limit of sections 1 to 8, of the Phase 00 and Phase 01 files or of the 09 targets was edited, and no count of
the corridor was changed; this section is an addition. R9 counts no breach: items 1 to 4 are inside, and item 5
rests on R15, written after the outcome of item 5 was known and before its runs (entry 3 section 4.6; the gate
review judges it). The limit of voices at once of section 9.4 is exceeded by the race runs and is not raised
(KI-070). These statements are limited to the prototype corridor, the reference PC and the exported release
build; they do not say that the game meets a target of 09.
