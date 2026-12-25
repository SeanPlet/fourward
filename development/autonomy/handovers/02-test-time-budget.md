# Handover 02-test-time-budget

Goal: default `tools/dev/run_tests` at most 50 s (57.4 s at start), every proof kept; per-suite duration
lines + ten slowest; SUITE_TIMES.md (top 20 before/after + reconciliation table); docs (TESTING_GUIDE,
KI-059, DEVELOPMENT_STATUS new "Phase 02 task log" table with this task's row).

## State in session 3
- CODE FINAL since session 2 (no test/harness edit in session 3). Session 3 only: evidence tool
  `test_times.gd` got `--long`; ran it -> `test_times_long.txt` (712 tests, run_msec=54591, failed=0;
  long tests: recorded second run 3280 ms, 110 s test 1326, two hits 886, hazard_run second 675,
  free_run second 652).
- Verified: every test method of HEAD in the six changed suites still exists (git grep HEAD vs Grep).
- DOCS DONE in session 3: TESTING_GUIDE (top note, section 1 note + time rule, `--long` row, section 2
  markers, section 3 static-fixture paragraph, section 4 rows, section 5 rule 5 long run, 9.6 savings
  paragraph); KNOWN_ISSUES (top note, KI-059 moved C -> E, new section H Phase 02 register);
  DEVELOPMENT_STATUS (new "## Phase 02 task log" before "## Where to look", row cites TT section 5 for
  the two final runs).

- Session 3 runs (all in COMMANDS.md section 5): import exit 0; A1 47879, A2 47854 (707 tests, failed=0);
  long L1 54580 (712, exit 0); self-test-fail exit 1 (failed=3); filter=tests/race exit 0 (92 tests).
  SUITE_TIMES.md written (sections 1-4). After A1/A2 one sentence of KNOWN_ISSUES was reworded, so
  A3/A4 are run after the very last edit.

- A3 48154 and A4 47929 after the very last non-evidence edit (707 tests, failed=0, exit 0); recorded in
  COMMANDS.md section 5.8 (A4 complete output). SUITE_TIMES.md complete. TASK DONE.

## Next actions
1. Return status complete (nothing left to edit).

## Top 20 suites before (msec, run 57117)
recorded_scripts 10288; no_tunnelling 5790; recovery 4324; hazard_run 3538; race_simulation 3456;
hazard_field 2932; free_run 2648; race_determinism 2526; hygiene/test_scripts 2130; course_safe_options
1686; race_progress 1610; capture/race_capture 1138; bench_stress_corridor 1071; capture/camera_capture
1053; camera/stable_view 1036; architecture/layer_rules 934; bench_result 795; bench_corridor 745;
app/game_manager 632; app/race_screen 588. No tests/core suite in the top ten (all < 60 ms).

## Open problems
- none
