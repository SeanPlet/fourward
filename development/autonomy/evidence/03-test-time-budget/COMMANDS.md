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
(the folder did not exist yet; this file created it). Second attempt: see below.
