# Commands and outputs of task 02-powerstep-chain

All commands run from the repository root through the `tools/dev` wrappers.

## 1. Before any change (HEAD f08ff9a plus the supervisor's ledger edits)

### 1.1 `tools/dev/import`
Exit code 0. Output: the two progress blocks `first_scan_filesystem` and `loading_editor_layout`, each ending in
`[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests` (the `run_msec` before)
Exit code 0. Last lines:

```
TESTS_SLOWEST rank=1 msec=8141 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5836 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4346 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3422 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2508 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2385 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2305 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2213 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=2009 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1645 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58687 since_engine_start_msec=58877
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

The three `ERROR:` lines of the run (two probe errors of `test_scripted_race_runs.gd`, one missing model of
`test_racer_visual.gd`) are errors that those suites provoke on purpose and check; none is a `SCRIPT ERROR:`.

**`run_msec` before: 58687** (KI-066: about 1.3 s left below 60 s).
