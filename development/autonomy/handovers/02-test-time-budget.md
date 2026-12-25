# Handover 02-test-time-budget

Goal: default `tools/dev/run_tests` at most 50 s (57.4 s at start), every proof kept; per-suite duration
lines + ten slowest; SUITE_TIMES.md (top 20 before/after + reconciliation table); docs (TESTING_GUIDE,
KI-059, DEVELOPMENT_STATUS new "Phase 02 task log" table with this task's row).

## State at end of session 1 (tree passes: run_msec=53682, 86 suites, 707 tests, failed=0)
Evidence so far: COMMANDS.md sections 1 (before: 57372), 2 (measurement 57117 + per-test tool), 3
(intermediate 53682). `test_times.gd` evidence tool + `test_times_before.txt` (all 706 tests by time).

Changed files (all in scope):
- `tests/harness/report.gd`: SLOWEST_COUNT, timed_suite_paths/usec, add_suite_time, suite_time_line,
  slowest_suites, slowest_lines, to_msec; long_held_back/long_included + long_line().
- `tests/harness/runner.gd`: `TEST_SUITE_TIME <path> msec=<n>` after each TEST_SUITE line;
  `TESTS_SLOWEST rank=<n> msec=<n> suite=<path>` list after suites; `long_run` flag; suite constant
  `LONG_TESTS` (PackedStringArray) held back unless long_run; unknown name in LONG_TESTS = load failure;
  `TESTS_LONG held_back=<n> included=<n>` line (only if a selected suite has long tests) before
  TESTS_DURATION. Old line formats unchanged.
- `tests/harness/suite.gd`: failure texts of check_eq/ne/near/null/not_null/contains built only on failure.
- `tests/harness/test_runner.gd`: updated last-lines test; new tests: time line per suite, slowest list
  placement, synthetic ten-slowest with ties, long tests held back / included, unknown long name. 28 tests.
- `tests/harness/fixtures/fixture_long.gd`, `fixture_long_unknown.gd` (new fixtures).
- `tests/run_all.gd`: `--long` (ARG_LONG in `known`, runner.long_run), header comment.
- `tests/race/test_recorded_scripts.gd`: second run = `repeat_hashes()` (no checker); verdict list built
  with the checker's texts. Saved only ~0.9 s.
- `tests/race/test_race_simulation.gd`: `LONG_TESTS = [test_slow_racers_without_input_meet_the_limit_of_
  the_data_file]` (1.33 s, saving 3 of TESTING_GUIDE 9.6).
- `tests/movement/test_hazard_run.gd`: `_plain_runs` now `static var` (was per instance).
- `tests/movement/test_free_run.gd`: `static var _plain_runs` + `plain_run(rate)`; check_run and
  test_another_script use it.
No PINNED / tick / fraction / count constant was changed (verify with `git diff tests/` before finishing).

## Next actions (session 2)
1. Need ~4-5 s more (target <= 48 s for the 2 s noise). Best lever: move the second (repeat) run of
   each clean script of test_recorded_scripts.gd into the long run: default keeps ONE checked run per
   script and rate (problems()==[], events, finish tick == last tick, fraction, PINNED final hash, which
   encodes RacerState.finish_tick/finish_fraction in its bytes); a new LONG test does the repeat
   comparison at both rates (and `finish_runs.gd --rate=60/120 --out=...` logs the repeat too). ~3.5 s.
   Also consider SHARED_SECONDS race (0.9 s) and test_recovery head-on (1.6 s) / test_course_safe_options
   (fixtures once per suite).
2. Run `tools/dev/run_tests -- --long` (exit 0, record), `-- --self-test-fail` (non-zero),
   `-- --filter=tests/race`, finish_runs tool at both rates if a check moved there; record outputs.
3. Two final default runs <= 50000 ms; import first. Record full outputs in COMMANDS.md.
4. Write SUITE_TIMES.md: top 20 before (handover list below / COMMANDS 2.2) and after; reconciliation
   table (one row per changed/moved test: proof, where now, command, old/new ms from test_times tool).
5. Docs: TESTING_GUIDE (section 1 note + argument table row `--long`, section 2 markers TEST_SUITE_TIME /
   TESTS_SLOWEST / TESTS_LONG, section 5 rule 5 LONG_TESTS, 9.6 savings done, Phase 02 time rule);
   KI-059 updated/resolved with values; DEVELOPMENT_STATUS new table "Phase 02 task log" (columns of the
   Phase 01 task log) with this task's row.

## Top 20 suites before (msec, run 57117)
recorded_scripts 10288; no_tunnelling 5790; recovery 4324; hazard_run 3538; race_simulation 3456;
hazard_field 2932; free_run 2648; race_determinism 2526; hygiene/test_scripts 2130; course_safe_options
1686; race_progress 1610; capture/race_capture 1138; bench_stress_corridor 1071; capture/camera_capture
1053; camera/stable_view 1036; architecture/layer_rules 934; bench_result 795; bench_corridor 745;
app/game_manager 632; app/race_screen 588. No tests/core suite in the top ten (all < 60 ms).

## Open problems
- none (the tree passes; only the 50 s target is not yet reached)
