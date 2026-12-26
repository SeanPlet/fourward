# COMMANDS: 02-phase02-performance

Every command of the task with its real output (excerpts quoted exactly). Commands run from the repository root.

## 1. Session 1 (2026-12-26): state before any change

Repository HEAD `0f4f098661e7` on `dev/fourward-autonomy`; no file of the task changed yet.

### 1.1 Import

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...]
[ DONE ] loading_editor_layout
```

Exit status 0. No line with `SCRIPT ERROR:` or `Parse Error:`.

### 1.2 Default test run before the change (`run_msec` before)

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[... 116 TEST_SUITE lines, every one failed=0 ...]
TESTS_DURATION run_msec=59010 since_engine_start_msec=59233
TESTS_SUMMARY suites=116 tests=857 failed=0
```

Exit status 0. **`run_msec` before: 59,010 ms** (the limit is 60 s: only about 1 s of room). The two `ERROR: probe
error ...` lines in the output are the deliberate probes of `tests/app/test_scripted_race_runs.gd`
(`test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal`), not failures. No line with
`SCRIPT ERROR:` or `Parse Error:`.

Slowest suites in this task's write scope (msec): `tests/race/test_recorded_scripts.gd` 5376,
`tests/race/test_race_determinism.gd` 2885, `tests/race/test_race_progress.gd` 2070,
`tests/race/test_race_simulation.gd` 2065, `tests/race/test_course_safe_options.gd` 1561,
`tests/flow/test_flow_speed.gd` 1192, `tests/flow/test_skill_guard_repeat.gd` 1155,
`tests/benchmark/test_bench_stress_corridor.gd` 1094.
