# 03-test-time-budget: commands and outputs

Task `03-test-time-budget` (Phase 03, class O, KI-066), session 1, 2026-12-27, repository HEAD `1706b89` on
`dev/fourward-autonomy` with the uncommitted ledger files of the supervisor. Every command was run from the
repository root through the wrappers of `tools/dev/`, one command per call; the outputs below are copied from
the tool results. The Godot banner line is `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`
in every run and is not repeated after section 1.

## 1. Before the first change

### 1.1 `tools/dev/import`

Exit code 0. Output: the progress lines of the editor (`first_scan_filesystem` and `loading_editor_layout`, each
ending in `[ DONE ]`), no error line.

### 1.2 `tools/dev/run_tests` (the run before the first change, unchanged tree)

Exit code 0. The last lines (the per-suite lines are in `test_times_before.txt`, section B0):

```
TESTS_SLOWEST rank=1 msec=5441 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4914 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3072 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2951 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2860 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2118 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2096 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1969 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1703 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1516 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59649 since_engine_start_msec=59869
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

The `ERROR:` blocks of the run are the two expected "probe error" blocks of
`tests/app/test_scripted_race_runs.gd` and the expected `RacerVisual` block of
`tests/racers/test_racer_visual.gd` (taken by their tests; `failed=0`).

### 1.3 Per-test times before (evidence tool of task 02-test-time-budget)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --out=res://development/autonomy/evidence/03-test-time-budget/test_times_before.txt`

First attempt: exit code 2, `TEST_TIMES_FAILED cannot write res://development/autonomy/evidence/03-test-time-budget/test_times_before.txt`
(the folder did not exist yet; this file created it). Second attempt: exit code 0, every test with its
duration in `test_times_before.txt`; last line
`TEST_TIMES tests=868 sum_of_tests_msec=54294 run_msec=59035 TESTS_SUMMARY suites=118 tests=868 failed=0`.

## 2. Where the time goes (probes of this folder; no change kept unless stated)

### 2.1 Frames: `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/frame_probe.gd`

Exit 0. `FRAME_PROBE_START low_processor_usage_mode=false sleep_usec=6900`; 118 `FRAME_SUITE` lines (the most:
`tests/harness/test_runner.gd` 34 frames, `tests/ui/test_hud_feedback.gd` 25, `tests/ui/test_race_hud.gd` 13, every
other suite at most 7); last line `FRAME_PROBE frames=204 run_msec=59274 TESTS_SUMMARY suites=118 tests=868 failed=0`.
204 frames of about 6.9 ms (A-010) are about 1.4 s: the pacing of the main loop is not where the time goes, and
nothing was changed there.

### 2.2 Suite scripts kept alive by the runner (experiment, reverted)

`tests/harness/runner.gd` kept every loaded suite script until the end of the run. `tools/dev/run_tests`: exit 0,
`TESTS_DURATION run_msec=59963`, `TESTS_SUMMARY suites=118 tests=868 failed=0`: no saving. Reverted;
`git diff --stat -- tests/harness/runner.gd` printed nothing.

### 2.3 The hygiene load test (experiment, reverted)

`tools/dev/run_tests -- --filter=tests/hygiene` with the loaded scripts kept for the length of
`test_every_script_loads_without_an_error`: suite `msec=3398`, `run_msec=8090`; without the change (reverted):
suite `msec=3397`, `run_msec=8090`, both `TESTS_SUMMARY suites=1 tests=7 failed=0`. No saving. The filtered run
loads every suite to read its methods, so loading the 118 suites costs about 4.7 s of every run.
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/load_probe.gd` (fresh
process): `LOAD_PROBE scripts=338 instantiable=338 first_pass_msec=7716 second_pass_msec=0`, slowest
`res://scripts/app/game_manager.gd` 743399 usec. A script is compiled once per process; the load test pays for the
scripts that no earlier suite compiled, and the later suites reuse them.

### 2.4 The random cases of `test_no_tunnelling.gd`

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/tunnel_cost_probe.gd`: exit 0,
`TUNNEL_COST rate=120 cases=2000 ticks=12000 { "setup": 106058, "free_step": 105040, "course_step": 159899,
"volume": 40382, "own_box": 43854, "reference": 101807, "frames": 18330 }` (microseconds). About 40 % of a tick is
the geometry of the suite and its helper, and 1.5 us per step is the new `InputFrame` of `MovementFixture.step`.

## 3. Changes (session 1)

### 3.1 The no-tunnelling geometry written out

`random_case_tally(rate)` was split out of `check_random_cases` (no arithmetic change), and the probe
`tunnel_tally_probe.gd` prints it for both rates. `tunnel_tallies.txt` holds the four runs: before; after
`hazard_kit.gd` computes `own_box` without its loop and `reference_entry` without building arrays
(`_add_passing` and `_between` removed, the same sums and comparisons); after the suite computes the racer
volumes in place and `MovementFixture.step` reuses one `InputFrame`. All 24 counts of each rate are identical in
the four runs (60: hits 3055, misses 6945, asked 9826; 120: hits 3225, misses 6775, asked 14695). Time of the
random cases: 1724 + 2497 ms before, 1449 + 2004 ms after.

`tools/dev/run_tests -- --filter=tests/movement`: exit 0, `TESTS_LONG held_back=2 included=0`,
`TESTS_SUMMARY suites=19 tests=169 failed=0` (every pin of the free run and the run on a course unchanged).

### 3.2 The second run of `test_race_determinism.gd` in the long run

One run per rate in the default run, its windows planned for the new pin `END_TICKS` (60: 3794, 120: 7589, the
tick of `race_ended`; a new check compares the run with it); the second run in one process is the long test
`test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates`. The two tests of a rate were renamed
`test_one_run_gives_the_pinned_hashes_and_end_tick_at_{60,120}_ticks_per_second`.
`tools/dev/run_tests -- --filter=tests/race/test_race_determinism --long`: exit 0, suite `msec=2951`,
`TESTS_LONG held_back=0 included=1`, `TESTS_SUMMARY suites=1 tests=6 failed=0`.

### 3.3 The hygiene suite reads each script once

`all_scripts()` and `_lines_of` keep the list of scripts and the lines of each in static variables of the suite.

### 3.4 Measurement after 3.1 to 3.3

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/quick_run.gd` (the default
run, quiet, printing the failures, the 15 slowest suites and the summary): exit 0,
`QUICK_RUN run_msec=56399 held_back=17 TESTS_SUMMARY suites=118 tests=868 failed=0`; slowest
`test_recorded_scripts.gd` 5459, `test_no_tunnelling.gd` 4057, `test_scripts.gd` 2597, `test_recovery.gd` 2467,
`test_race_progress.gd` 2073, `test_race_simulation.gd` 2062, `test_hazard_field.gd` 1893,
`test_race_determinism.gd` 1855.

### 3.5 The supervisor's checks at the end of session 1

`tools/dev/import`: exit 0, progress lines only (`first_scan_filesystem`, `update_scripts_classes`,
`loading_editor_layout`, each `[ DONE ]`). `tools/dev/run_tests`: exit 0, the expected `ERROR:` blocks only ("probe
error" twice, the `RacerVisual` block of `test_racer_visual.gd`), last lines:

```
TESTS_SLOWEST rank=1 msec=5378 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4171 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2629 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2486 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2086 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=6 msec=2051 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=1870 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1781 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1603 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1549 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=56828 since_engine_start_msec=57022
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

Still above the target of 50000: more savings follow in the next session (handover).
