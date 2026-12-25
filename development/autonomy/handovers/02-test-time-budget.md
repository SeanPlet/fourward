# Handover 02-test-time-budget

Goal: default `tools/dev/run_tests` at most 50 s (57.4 s at start), every proof kept; per-suite duration
lines + ten slowest; SUITE_TIMES.md (top 20 before/after + reconciliation table); docs (TESTING_GUIDE,
KI-059, DEVELOPMENT_STATUS new "Phase 02 task log" table with this task's row).

## State at end of session 2: CODE IS FINAL; only evidence + docs remain
Default run on the final code tree: 47.5 s (test_times tool `run_msec=47543`; `--self-test-fail` run
47517), 86 suites, 707 tests, failed=0, `TESTS_LONG held_back=5`. Long run `-- --long`: exit 0, 712 tests,
54862 ms. `--self-test-fail` exit 1; `--filter=tests/race` exit 0 (92 tests). Import exit 0. No pin changed.
ALL of this is recorded in COMMANDS.md section 4 (sections 1-3 = session 1, incl. the before run 57372).

Changed test files (all in scope): harness report.gd, runner.gd, suite.gd, test_runner.gd (28 tests),
fixtures/fixture_long.gd + fixture_long_unknown.gd, run_all.gd (`--long`); race/test_recorded_scripts.gd,
race/test_race_simulation.gd, movement/test_hazard_field.gd, movement/test_free_run.gd,
movement/test_hazard_run.gd. Evidence tools: test_times.gd, shared_seconds_probe.gd.

The five LONG_TESTS (default run holds them back):
1. test_race_simulation::test_slow_racers_without_input_meet_the_limit_of_the_data_file (session 1; 110 s)
2. test_race_simulation::test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits (9 s; default
   test now 6 s + new check "no recovery/protection at the end")
3. test_recorded_scripts::test_a_second_run_of_each_clean_script_gives_the_same_hashes (11 scripts x 2 rates)
4. test_free_run::test_a_second_run_of_the_scripted_minute_gives_the_same_hashes
5. test_hazard_run::test_a_second_run_on_the_course_gives_the_same_hashes_and_trace

## Next actions (session 3)
1. Write SUITE_TIMES.md: section 1 top 20 before (list below, run 57117); section 2 top 20 after
   (from the final default run's TEST_SUITE_TIME lines or `test_times_after.txt` TESTS_SLOWEST lines);
   section 3 reconciliation table, one row per changed/moved test: what it proves, where it lives now
   (default / long `tools/dev/run_tests -- --long`), old ms (test_times_before.txt or
   test_times_session2_start.txt) and new ms (test_times_after.txt). Rows: recorded clean 60, clean 120,
   18 m/s, new long recorded; race_simulation overlap + long two-hits; 110 s test; hazard_field queries;
   free_run 60/120 + another + long; hazard_run 60/120 + bytes inside + another + long; suite.gd checks.
2. Docs: TESTING_GUIDE (dated note at the top; section 1 note with 47.5 s + `--long` argument row;
   section 2 markers TEST_SUITE_TIME / TESTS_SLOWEST / TESTS_LONG; section 5 rule 5: `LONG_TESTS`
   constant, unknown name = load failure; 9.6 savings done; Phase 02 time rule: every task records
   run_msec before/after, default < 60 s; a task that changes the simulation or a recorded script runs
   `-- --long` on its final tree and keeps the output). KI-059 (docs/KNOWN_ISSUES.md line 191): append
   resolution sentence with 57372 -> ~47.5 s, status RESOLVED (also line 275 register row if needed).
   DEVELOPMENT_STATUS: new section "## Phase 02 task log" after the Phase 01 task log (before
   "## Where to look", line ~320), header `| Task id | Date | What now exists | Exact verification
   commands | Result | Evidence path | Unverified items |` and this task's row.
3. AFTER the docs: `tools/dev/import`, then two default `tools/dev/run_tests` runs; copy both full
   outputs into COMMANDS.md section 5 (each must show run_msec <= 50000, failed=0).
4. `git diff --stat` (scope check), then return status complete.

## Top 20 suites before (msec, run 57117)
recorded_scripts 10288; no_tunnelling 5790; recovery 4324; hazard_run 3538; race_simulation 3456;
hazard_field 2932; free_run 2648; race_determinism 2526; hygiene/test_scripts 2130; course_safe_options
1686; race_progress 1610; capture/race_capture 1138; bench_stress_corridor 1071; capture/camera_capture
1053; camera/stable_view 1036; architecture/layer_rules 934; bench_result 795; bench_corridor 745;
app/game_manager 632; app/race_screen 588. No tests/core suite in the top ten (all < 60 ms).

## Open problems
- none (tree passes; only evidence/docs and the two final runs remain)
