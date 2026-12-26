# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).
EV3 = development/autonomy/evidence/02-phase02-performance; EV2 = .../01-performance-baseline.

## State (session 6, 2026-12-26), status partial
- ALL MEASUREMENTS DONE: 100 release runs (EV3/bench, INDEX.md), 4 debug (EV3/bench_debug), 12 R15 runs
  (EV3/bench_r15, INDEX.md), all valid. COMMANDS.md sections 1-13 hold every command + output.
- R9 item 5 finding RESOLVED by R15 (COMMANDS.md section 13, rule written BEFORE its 12 runs): DECISION R15
  d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=0
  outcome=no_phase01_quantity_grew. Cause: the FLOW race camera path (+117 primitives at d4, -9 at d1), not the
  boost FOV (+292 vs +280). Phase 01 composition e2->e3: +22 prims, +1 object, +1 draw call at d1 and d4.
  R9 item 5 table stays as generated (5 rows **no**), R15 tables beside it; COMMANDS.md 13.4 has the outcome.
  => NO BREACH: the gate is NOT blocked (state the reliance on R15 openly in entry 3 for the reviewer).
- resources/benchmark/budget_phase02_flow_additions.json WRITTEN (23 limits); tests/benchmark/
  test_bench_budget_phase02.gd WRITTEN (2 tests, NOT yet run). check_runs.gd re-run: PHASE02_FILE_CHECK
  limits=23 equal_to_the_runs=23, CHECK_RUNS_OK, RUN_INTEGRITY files=116 (logged in 13.4).
- check_runs.gd edits of session 6: R15_IDS/R15_FOLDER, "r15" config flag, _account_r15, _r15_parts,
  _accounted_item, _open, _r15_outcome, _r15_tables, R15 row in the rules table, d4_p01 in budget-runs table.

## Key numbers (from tables.md; entry 3 rows must be copied VERBATIM from tables.md)
baseline warm p99 3.000 (2.977-3.059), mean 1.8973; p01_composition 2.584; R6 cost 1.310 (bound 1.471) <= 4.165
(A-053 stands); budget density 4 (s2: d4 4.131 inside by 0.034, d8 4.249 exceeds); races hitch33: cold 1
(34.947 ms, race 1 start), warm 0; hitch50 0; debug static growth race1->5 15,440 bytes (entry 2: 4,445,596;
KI-061 fixed); hazard check within 0.001 m in all builds (KI-062 table split by build = KI-063).
Step cost (headless editor binary): four_flow 161.05/155.32 us (60/120), solo_flow 42.81/40.85.

## R12 compare-tool runs: ALL DONE and logged (COMMANDS.md section 14, 14.1-14.4; 26 runs)
(a) e2 vs e3 baseline_warm2: exit 0 BENCH_COMPARE_OK metrics=31 condition_differences=1 (preset); vs
p01_composition_warm2: exit 0 condition_differences=0. (b) Phase 01 file: exit 1 on all 12 (p01 2 breaches each,
baseline 8, density_4_scale1 10, density_4_scale2 10) = the 60 of R9 item 5 (+ scale-2 runs). (c) 09 targets on
baseline warm1-3: exit 0 BENCH_BUDGET_OK limits=2. (d) Phase 02 file on baseline + d4 s1/s2 warm (9): exit 0
BENCH_BUDGET_OK limits=23 breaches=0 each.

## NEXT ACTION (in this order)
1. Run `tools/dev/run_tests -- --filter=benchmark` (new suite test_bench_budget_phase02.gd, never run yet).
2. Docs: entry 3 of PERFORMANCE_REPORT.md (heading must begin "# Entry 3"; sections of entry 2; rows verbatim
   from tables.md incl. R9 item 5 + R15 tables); dated notes in entry 2 (KI-063: build column; section 14 item 6
   count); BUDGETS "## 9." dated section (Phase 02 additions only; rows from tables.md R8 table); BENCHMARKING
   (stress_flow preset, --flow-fx, --audio, R15-style d4 configs, KI-061 reserve, KI-062 order, step_cost FLOW
   lines); KNOWN_ISSUES (KI-061/062/063 resolved with evidence; new KI for the density-dependent FLOW-race share
   and the R9 accounting at density 1); DEVELOPMENT_STATUS task-log row.
3. Re-run check_runs.gd -> DOCUMENT_CHECK rows_not_in_tables=0; log it.
4. `tools/dev/import`, `tools/dev/run_tests` (run_msec before 59,010; must stay < 60 s), `git diff HEAD --
   project.godot export_presets.cfg` empty, `git diff HEAD -- docs/PERFORMANCE_BUDGETS.md` additions only;
   Phase 00 hash d95c160cd165 (tests pin it); log as COMMANDS.md section 15.
