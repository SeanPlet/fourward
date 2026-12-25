# 02-test-time-budget: suite times and reconciliation

Task `02-test-time-budget` (Phase 02, KI-059), 2026-12-25, reference PC, editor binary
`Godot Engine v4.8.stable.steam.6b1d9928d`, headless. Every number below is copied from a logged run of
`COMMANDS.md` (this folder) or from a file of this folder written by the evidence tool `test_times.gd`
(every test with its duration). Runs of the same tree differ by about 2 s in total and by a few per cent per
suite. "ms" is whole milliseconds as the harness prints them (rounded down).

Sources:

| Name | What | Where |
|---|---|---|
| **B0** | The run before the first change, unchanged tree: `run_msec=57372`, 86 suites, 703 tests, `failed=0`. It prints no suite durations (the harness had none yet) | `COMMANDS.md` section 1.2 |
| **B1** | The measurement run: the harness with the duration lines only, no time saving yet: `run_msec=57117`, 86 suites, 706 tests (the three new harness self-tests of that moment), `failed=0` | `COMMANDS.md` section 2.2 (the ten slowest) and the session handover (all 20) |
| **BT** | Per-test times on the same tree as B1: `run_msec=56985`, 706 tests | `test_times_before.txt` |
| **A1**, **A2** | Two default runs on the final tree after the documents: `run_msec=47879` and `47854`, 86 suites, 707 tests, `failed=0`, `TESTS_LONG held_back=5 included=0` | `COMMANDS.md` section 5.3 |
| **A3**, **A4** | The two default runs after the very last edit (one reworded sentence of `docs/KNOWN_ISSUES.md` followed A1 and A2): `run_msec=48154` and `47929`, 707 tests, `failed=0` (A4 with its complete output) | `COMMANDS.md` section 5.8 |
| **AT** | Per-test times on the final code tree (default run): `run_msec=47543`, 707 tests | `test_times_after.txt` |
| **LT** | Per-test times of the long run on the final code tree: `run_msec=54591`, 712 tests, `failed=0` | `test_times_long.txt`; `COMMANDS.md` section 5.1 |
| **L1** | The long run `tools/dev/run_tests -- --long` after the last edit: `run_msec=54580`, 712 tests, `failed=0`, `TESTS_LONG held_back=0 included=5` | `COMMANDS.md` section 5.4 |

## 1. The twenty slowest suites before the task (B1; BT beside it)

| Rank | Suite | B1 ms | BT ms |
|---|---|---|---|
| 1 | `tests/race/test_recorded_scripts.gd` | 10288 | 10212 |
| 2 | `tests/movement/test_no_tunnelling.gd` | 5790 | 5719 |
| 3 | `tests/movement/test_recovery.gd` | 4324 | 4364 |
| 4 | `tests/movement/test_hazard_run.gd` | 3538 | 3465 |
| 5 | `tests/race/test_race_simulation.gd` | 3456 | 3469 |
| 6 | `tests/movement/test_hazard_field.gd` | 2932 | 2971 |
| 7 | `tests/movement/test_free_run.gd` | 2648 | 2777 |
| 8 | `tests/race/test_race_determinism.gd` | 2526 | 2547 |
| 9 | `tests/hygiene/test_scripts.gd` | 2130 | 2155 |
| 10 | `tests/race/test_course_safe_options.gd` | 1686 | 1697 |
| 11 | `tests/race/test_race_progress.gd` | 1610 | 1591 |
| 12 | `tests/capture/test_race_capture.gd` | 1138 | 1101 |
| 13 | `tests/benchmark/test_bench_stress_corridor.gd` | 1071 | 1064 |
| 14 | `tests/capture/test_camera_capture.gd` | 1053 | 1043 |
| 15 | `tests/camera/test_stable_view.gd` | 1036 | 1006 |
| 16 | `tests/architecture/test_layer_rules.gd` | 934 | 884 |
| 17 | `tests/benchmark/test_bench_result.gd` | 795 | 796 |
| 18 | `tests/benchmark/test_bench_corridor.gd` | 745 | 763 |
| 19 | `tests/app/test_game_manager.gd` | 632 | 650 |
| 20 | `tests/app/test_race_screen.gd` | 588 | 595 |

The twenty take 48.9 of the 57.1 s of B1. No suite of `tests/core` is among the ten slowest, or the twenty:
each of the eight took at most 60 ms in A1 and A2 (the slowest, `test_random_streams.gd`, 60 and 56 ms; the
session handover recorded all eight under 60 ms in B1), so no known issue is opened for task
`02-flow-meter-boost`.

## 2. The twenty slowest suites after the task (A1 and A2, the default run after the last edit)

| Rank (A1) | Suite | A1 ms | A2 ms | B1 ms | Changed by the task |
|---|---|---|---|---|---|
| 1 | `tests/race/test_recorded_scripts.gd` | 5913 | 5892 | 10288 | yes |
| 2 | `tests/movement/test_no_tunnelling.gd` | 5710 | 5739 | 5790 | no |
| 3 | `tests/movement/test_recovery.gd` | 4369 | 4333 | 4324 | no |
| 4 | `tests/race/test_race_determinism.gd` | 2577 | 2596 | 2526 | no |
| 5 | `tests/movement/test_hazard_run.gd` | 2458 | 2454 | 3538 | yes |
| 6 | `tests/hygiene/test_scripts.gd` | 2182 | 2150 | 2130 | no |
| 7 | `tests/movement/test_hazard_field.gd` | 1994 | 1950 | 2932 | yes |
| 8 | `tests/race/test_race_simulation.gd` | 1880 | 1897 | 3456 | yes |
| 9 | `tests/race/test_course_safe_options.gd` | 1631 | 1656 | 1686 | no |
| 10 | `tests/race/test_race_progress.gd` | 1593 | 1618 | 1610 | no |
| 11 | `tests/movement/test_free_run.gd` | 1333 | 1280 | 2648 | yes |
| 12 | `tests/capture/test_race_capture.gd` | 1105 | 1160 | 1138 | no |
| 13 | `tests/benchmark/test_bench_stress_corridor.gd` | 1072 | 1102 | 1071 | no |
| 14 | `tests/capture/test_camera_capture.gd` | 1038 | 1001 | 1053 | no |
| 15 | `tests/camera/test_stable_view.gd` | 1033 | 1026 | 1036 | no |
| 16 | `tests/architecture/test_layer_rules.gd` | 933 | 972 | 934 | no |
| 17 | `tests/benchmark/test_bench_result.gd` | 792 | 784 | 795 | no |
| 18 | `tests/benchmark/test_bench_corridor.gd` | 759 | 748 | 745 | no |
| 19 | `tests/app/test_game_manager.gd` | 634 | 630 | 632 | no |
| 20 | `tests/app/test_race_screen.gd` | 591 | 608 | 588 | no |

The same twenty suites as before, in another order. The five changed suites took 22.86 s in B1 and 13.58 s
in A1 (-9.28 s); the whole run went from 57.12 s (B1) to 47.88 s (A1), -9.24 s. The suites that the task did
not change stay within the spread between runs. The harness suite `tests/harness/test_runner.gd` (28 tests
after the task, 23 in B0) took 316 ms in A1 and A2 (310 ms with 26 tests in the filtered run of `COMMANDS.md`
section 2.1). In the long run L1 the five changed suites took: `test_recorded_scripts.gd` 9126 ms (10
tests), `test_race_simulation.gd` 4056 (15), `test_hazard_run.gd` 3111 (8), `test_free_run.gd` 2038 (6),
`test_hazard_field.gd` 2014 (12).

## 3. Reconciliation: every changed or moved test

Old ms is BT (the tree of B1, before any saving), new ms is AT for a test of the default run and LT for a test
of the long run. **Where the proof lives:** "default" is `tools/dev/run_tests`; "long" is
`tools/dev/run_tests -- --long` (the test is named in `LONG_TESTS` of its suite and held back by the default
run). No test was deleted: every test method of the six changed suites at HEAD `b3eb723` exists in the final
tree (`git grep -n "^func test_" HEAD -- <the six suites>` against a search of the final files, session 3),
and every suite that the task did not change runs as before. B0 ran 703 tests; the final default run runs 707
(703 - 1 moved to the long run + 5 new harness self-tests) and the long run 712 (+ 1 moved + 4 new long tests
that hold the second runs). The default run and the long run together run every test of B0.

| # | Suite :: test | What it proves | Change | Where the proof lives now | Old ms | New ms |
|---|---|---|---|---|---|---|
| 1 | `tests/race/test_recorded_scripts.gd` :: `test_the_ten_clean_scripts_are_clean_at_60_ticks_per_second` | Each of the ten clean scripts at 60 ticks/s: `CleanFinishChecker` finds no problem, the engine logged no error, at least two hashes were taken, the run was seen from its first countdown tick, the finish is the last tick of the race, the fraction of the finish tick is in (0, 1], the six events of a clean race in order, **the pinned hash at the finish** (its bytes hold the finish tick and the fraction), and no two scripts give the same hashes on their way | One run per script instead of two; the identical second run moved to row 4 | Default (everything but the second run); long (the second run, row 4) | 2787 | 1360 |
| 2 | same suite :: `test_the_ten_clean_scripts_are_clean_at_120_ticks_per_second` | The same at 120 ticks/s | As row 1 | As row 1 | 5344 | 2644 |
| 3 | same suite :: `test_a_script_is_clean_at_18_metres_per_second_set_through_the_tunables` | The script recorded at the speed cap is clean at both rates with the cap set through the tunables, with its pinned hash at the finish, and its race time is that of the course at 18 m/s plus the eased start | As row 1 | As row 1 | 550 | 289 |
| 4 | same suite :: `test_a_second_run_of_each_clean_script_gives_the_same_hashes` (**new**, long) | The second run of the definition of a clean finish for the ten clean scripts and the script at 18 m/s at both rates: a second run gives the same state hashes after every 60th tick and at the finish as the first, and with them the verdict of `CleanFinishChecker.verdict` is empty. Saving (1) of TESTING_GUIDE 9.6: the second run without a second checker (`repeat_hashes`); the first run is the one of rows 1 to 3 in the same process (or made by the test when it runs alone) | New test that holds the moved part of rows 1 to 3 | Long | (in rows 1 to 3) | 3280 |
| 5 | `tests/race/test_race_simulation.gd` :: `test_four_racers_whose_bodies_overlap_each_run_as_they_do_alone` | Four racers in one place each run exactly as in a race of their own (the bytes of every racer compared with its solo race after every tick), share one place in more than 90 % of the ticks, are all hit by the first row in one tick and run on, and rank in slot order | `SHARED_SECONDS` 9.0 to 6.0 (saving (2)); a new check that at the end no racer is recovering or protected, so the hit of all four (3.53 s), the recovery (3.88 s) and the end of the protection (before 5 s) all lie inside the six seconds (probe of `COMMANDS.md` section 4.2) | Default | 901 | 655 |
| 6 | same suite :: `test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits` (**new**, long) | The same race for the 9.0 s of before the task (`LONG_SHARED_SECONDS`), with all the checks of row 5 and at least two ticks with a hit: it also holds the second hit of all four at 8.65 s | New test that keeps the length of before the task | Long | (901 in row 5) | 886 |
| 7 | same suite :: `test_slow_racers_without_input_meet_the_limit_of_the_data_file` | Racers at half the base speed and less, without input, on the course of the data file with its limit of 110 s at both rates: nobody finishes and nothing ends before the last tick of the limit, they run into hazards, the last tick ends the race with the tag of the time limit as the last event of its tick, the race time is 110 s, every racer is marked as not finished behind the faster ones, and the ranking is the order of progress | Moved unchanged to the long run (saving (3)) | Long. The default run shows the end at the limit by `test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished` (the same end at a limit of 8 s, AT 210 ms), the ticks of the limit of the data file by `test_the_countdown_and_the_limit_follow_the_data_of_the_course` (AT 53 ms), and the 110 s of the data file by `tests/data/test_course_data.gd` | 1329 | 1326 |
| 8 | `tests/movement/test_hazard_field.gd` :: `test_the_queries_give_the_answers_of_a_search_through_all_proxies` | The three queries of `HazardField` (first solid hit, gap, overlap) give, for seeded random queries at both rates, the answers of a search through all proxies of the list; in the turned list the volume is met at the same moment | The reference search visits the same proxies in the same order, over lists of the proxies of each route and kind made once per rate, with the boxes of the proxies without a schedule made once; new checks that the lists hold every proxy once | Default | 2785 | 1947 |
| 9 | `tests/movement/test_free_run.gd` :: `test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second` | The scripted minute at 60 ticks/s gives the pinned final and trace hashes (`PINNED`, `PINNED_FREE_MOVEMENT`) and exercises what it must | The run is made once per suite (`plain_run`); its second run in one process moved to row 12 | Default (pins, which are the hashes of a run of an earlier process); long (row 12) | 473 | 214 |
| 10 | same suite :: `..._at_120_ticks_per_second` | The same at 120 ticks/s | As row 9 | As row 9 | 948 | 512 |
| 11 | same suite :: `test_another_script_gives_another_hash` | One changed press gives another trace hash at both rates | Takes the run of the unchanged script from `plain_run` instead of making it again | Default | 1349 | 667 |
| 12 | same suite :: `test_a_second_run_of_the_scripted_minute_gives_the_same_hashes` (**new**, long) | A second run of the unchanged script in one process gives the final and trace hashes of the first, at both rates | New test that holds the moved part of rows 9 and 10 | Long | (in rows 9, 10) | 652 |
| 13 | `tests/movement/test_hazard_run.gd` :: `test_a_scripted_run_gives_the_pinned_hashes_at_60_ticks_per_second` | The scripted run on the course with every kind of proxy at 60 ticks/s gives the pinned final and trace hashes and holds minor hits, major hits, falls, a hit or fall of every hazard type and states inside each recovery | The plain run is kept by the script (`static`) instead of per test object, so the suite makes it once per rate; its second run moved to row 17 | Default (pins); long (row 17) | 339 | 194 |
| 14 | same suite :: `..._at_120_ticks_per_second` | The same at 120 ticks/s | As row 13 | As row 13 | 687 | 335 |
| 15 | same suite :: `test_the_bytes_of_a_state_inside_each_recovery_carry_the_run_on` | A state written to bytes inside each recovery and read back goes on exactly as the original run | Reads the plain run kept by the script | Default | 1358 | 1108 |
| 16 | same suite :: `test_another_script_or_another_course_gives_another_trace` | Another script or a moved proxy gives another trace | As row 15 | Default | 967 | 670 |
| 17 | same suite :: `test_a_second_run_on_the_course_gives_the_same_hashes_and_trace` (**new**, long) | A second run in one process gives the last state, the trace bytes and the trace hash of the first, at both rates | New test that holds the moved part of rows 13 and 14 | Long | (in rows 13, 14) | 675 |
| 18 | `tests/harness/suite.gd` (the check functions; no test of its own) | `check_eq`, `check_ne`, `check_near`, `check_null`, `check_not_null` and `check_contains` record the same result and, for a failed check, the same text | The failure text is built only for a check that fails | Default: `tests/harness/test_suite_checks.gd` (8 tests, unchanged) and the fixture runs of `test_runner.gd`; `-- --self-test-fail` still prints `deliberate failure: expected <5> (int) but got <4> (int)` (`COMMANDS.md` section 5.5) | n/a | n/a |
| 19 | `tests/harness/test_runner.gd` :: `test_the_last_lines_of_a_run_are_duration_info_and_summary` | The last lines of a run: `TESTS_DURATION` in its format, `TESTS_INFO` and `TESTS_SUMMARY` exactly | Extended: also the `TEST_SUITE` line, its `TEST_SUITE_TIME` line and the `TESTS_SLOWEST` line before them | Default | <1 (BT) | <1 |
| 20 | same suite :: `test_each_suite_that_ran_a_test_reports_its_duration_after_its_suite_line`, `test_the_slowest_suites_stand_between_the_suites_and_the_duration_line`, `test_the_list_of_the_slowest_holds_ten_suites_slowest_first_ties_by_path`, `test_the_tests_of_the_long_run_are_held_back_unless_the_run_is_long`, `test_a_long_test_that_the_suite_does_not_have_fails_its_load` (**new**) | The new lines (`TEST_SUITE_TIME`, `TESTS_SLOWEST`, `TESTS_LONG`) and their place before the unchanged `TESTS_DURATION`, `TESTS_INFO`, `TESTS_SUMMARY`; the long run and its argument; a wrong `LONG_TESTS` name fails the load | New | Default | (new) | 42, 55, 0, 7, 6 |

Totals of the per-test times: BT `sum_of_tests_msec=54496` over 706 tests, AT `45085` over 707 tests, LT
`52078` over 712 tests. The five long tests take 6.82 s in LT (rows 4, 6, 7, 12, 17).

## 4. The regression anchor of Phase 02 in the default run

`docs/plans/PHASE_02.md` section 3 item 4: the finish tick and fraction of each of the 14 scripts of
`resources/maps/greybox_scripts/` at both rates. The default run checks them by the pinned hash at the finish
of each script and rate (`PINNED` of `tests/race/test_recorded_scripts.gd`, 28 values, unchanged), whose
bytes hold the tick and the fraction:

| Scripts | Test of the default run | Rates |
|---|---|---|
| `clean_01` to `clean_10` | rows 1 and 2 above | 60, 120 |
| `clean_18` (the script at 18 m/s) | row 3 above | 60, 120 |
| `recovery_minor`, `recovery_major`, `recovery_fall` | `test_the_three_recovery_scripts_reach_a_validated_finish` (unchanged; BT 1373 ms, AT 1372 ms) | 60, 120 |

Every simulation suite still runs at 60 and at 120 ticks per second: each changed test above loops over
`Kit.RATES` or `Fixture.RATES` or has one test per rate, as before. No pinned value changed: `git diff --stat -G
"[0-9a-f]{16}|3794|PINNED|CASES|_COUNT|FRACTION" -- tests/` lists only the three harness files with the new
constant `SLOWEST_COUNT` (`COMMANDS.md` sections 4.4 and 5.7). `SHARED_SECONDS` (row 5) is the length of a
run that the task named (saving (2)), not a pinned value; its value of before the task is kept by
`LONG_SHARED_SECONDS` in row 6.
