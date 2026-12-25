# Commands of task 02-flow-meter-boost

Every command was run from the repository root with the wrappers of `tools/dev`, each as one Bash call.
Outputs are quoted as the tool printed them (relevant lines; progress lines of the import left out).

## 1. Before the first change (session 1, 2026-12-25, HEAD afd5ddb, tree untouched)

### 1.1 `tools/dev/import`

Exit code 0. Output: the engine banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`,
the steps of `first_scan_filesystem` and `loading_editor_layout`, each ending `[ DONE ]`. No `SCRIPT ERROR:`
and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests`

Exit code 0. The intended `ERROR:` lines of the probe tests (`test_scripted_race_runs.gd` lines 190 and 198,
`test_racer_visual.gd` line 141) appear as on every run; no `SCRIPT ERROR:` and no `Parse Error:` line. Last
lines:

```
TESTS_SLOWEST rank=1 msec=5937 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5708 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4341 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2537 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2291 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2140 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2000 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1898 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1623 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=10 msec=1599 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=47489 since_engine_start_msec=47677
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

**`run_msec` before: 47489** (86 suites, 707 tests, 0 failed).
