# Handover 02-test-time-budget

Goal: default `tools/dev/run_tests` at most 50 s (57.4 s at start), every proof kept; per-suite duration
lines + ten slowest; SUITE_TIMES.md (top 20 before/after + reconciliation table); docs (TESTING_GUIDE,
KI-059, DEVELOPMENT_STATUS new "Phase 02 task log" table with this task's row).

## State (session 2, mid-session; tree passes)
Session 1: harness lines TEST_SUITE_TIME / TESTS_SLOWEST / TESTS_LONG, `--long` + suite constant
`LONG_TESTS`, repeat run by hashes only, static plain runs (free/hazard run), failure texts only on
failure (suite.gd), 110 s test of test_race_simulation in LONG_TESTS. 28 harness tests.
Session 2 edits (all in scope, no pin/count constant changed):
- `tests/race/test_recorded_scripts.gd`: default = ONE checked run per clean script and rate (checker
  kept in `static var _first_runs`, helpers run_key/first_run); LONG test
  `test_a_second_run_of_each_clean_script_gives_the_same_hashes` (11 scripts x 2 rates).
- `tests/race/test_race_simulation.gd`: SHARED_SECONDS 9.0 -> 6.0 (+check no recovery/protection at end),
  helper `check_shared_race(rate, seconds)` returns {end, hit_ticks}; LONG test
  `test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits` (LONG_SHARED_SECONDS 9.0, >=2 hits).
  Probe evidence `shared_seconds_probe.gd`: hits of all four at 3.533 s (proxy 12) and 8.65 s (proxy 42),
  recovered 3.883 s, protection over before 5 s, both rates.
- `tests/movement/test_hazard_field.gd`: reference search uses `_search_lists` (per-route all/solid/gaps
  index lists + fixed boxes of unscheduled proxies) and `_boxes_at` per query; check that the lists
  visit every proxy once. Suite 2932 -> ~2000 ms.
- `tests/movement/test_free_run.gd` and `test_hazard_run.gd`: in-process second run moved out of
  check_run into LONG tests `test_a_second_run_of_the_scripted_minute_gives_the_same_hashes` and
  `test_a_second_run_on_the_course_gives_the_same_hashes_and_trace`; pins stay in default.

## Measured in session 2 (outputs to copy into COMMANDS.md; not yet written there)
- test_times tool at start: `test_times_session2_start.txt`, run_msec=53784, 707 tests.
- probe output (above). `--filter=tests/race/test_r`: 66 pass, recorded 5971 ms, TESTS_LONG held_back=3;
  with `--long`: 69 pass, run 22693 ms, included=3.
- `--filter=tests/movement/test_hazard_field`: 12 pass, 2034 ms.
- full default run BEFORE free/hazard second-run move: run_msec=48869, 707 tests, failed=0, held_back=3.
- `--filter=tests/movement/test_h`: 19 pass (held_back=1); `--filter=tests/movement/test_free_run`:
  5 pass, 1279 ms (held_back=1).

## Next actions
1. `--filter=tests/movement --long` (check the two new long tests pass).
2. `tools/dev/import`; full default run (expect ~47.7 s); test_times tool -> `test_times_after.txt`.
3. `tools/dev/run_tests -- --long` full (exit 0); `-- --self-test-fail` (non-zero); `-- --filter=tests/race`.
4. Two final default runs <= 50000 ms. COMMANDS.md sections 4+ (session 2), SUITE_TIMES.md (top 20
   before = list below, after = final run; reconciliation table rows: recorded clean 60/120 + fast +
   new long test; race_simulation overlap + long; 110 s test (session 1); hazard_field reference;
   free_run check_run + long; hazard_run check_run + long; hazard/free static plain runs; suite.gd).
5. Docs: TESTING_GUIDE (sec 1 note + `--long` row, sec 2 markers, sec 5 rule 5 LONG_TESTS, 9.6 savings
   done, Phase 02 time rule; when to run --long), KI-059 resolved with values, DEVELOPMENT_STATUS
   "Phase 02 task log" table (copy Phase 01 task log columns) + row.

## Top 20 suites before (msec, run 57117)
recorded_scripts 10288; no_tunnelling 5790; recovery 4324; hazard_run 3538; race_simulation 3456;
hazard_field 2932; free_run 2648; race_determinism 2526; hygiene/test_scripts 2130; course_safe_options
1686; race_progress 1610; capture/race_capture 1138; bench_stress_corridor 1071; capture/camera_capture
1053; camera/stable_view 1036; architecture/layer_rules 934; bench_result 795; bench_corridor 745;
app/game_manager 632; app/race_screen 588. No tests/core suite in the top ten (all < 60 ms).

## Open problems
- none (tree passes)
