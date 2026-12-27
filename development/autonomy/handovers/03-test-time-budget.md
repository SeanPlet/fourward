# Handover 03-test-time-budget

Goal: default `tools/dev/run_tests` at most 50 s (run_msec <= 50000 in three consecutive runs) with every
proof kept (KI-066). Baseline from PLAN-03: 59745. Method of 02-test-time-budget (evidence
development/autonomy/evidence/02-test-time-budget/: SUITE_TIMES.md, test_times.gd tool).

## Session 1 (2026-12-27)
- Baseline (unchanged tree): import exit 0; run_tests exit 0, run_msec=59649, 118 suites, 868 tests,
  held_back=16 (COMMANDS.md 1.2). Per-test: test_times_before.txt (run_msec=59035, sum_of_tests=54294).
- frame_probe.gd (evidence folder): only 204 main-loop frames in the whole run (~1.4 s) -> frame pacing is
  NOT a lever. Gap suite-time minus test-time ~4.7 s = suite loads (scripts re-compiled per suite because a
  suite script and its dependencies are freed when the suite ends).
- Experiment in progress: tests/harness/runner.gd keeps loaded suite scripts alive until run end
  (`_suite_scripts`). Measure the gain; check static caches (guard_kit, camera_kit, race_kit masters)
  persisting across suites stay read-only.

## Candidate savings (not yet done)
- test_race_determinism: second plain run per rate -> long run (pins prove cross-process; replay test,
  test_scripted_race_runs prove same-process). Needs windows before the run (end tick) - open design.
- test_no_tunnelling: written-out hot loop (volume/own_box/reference_entry allocations), same arithmetic;
  verify tallies equal before/after with a probe.
- hygiene: read each file once (static lines cache) for the 4 text tests.

## Open problems
- none yet
