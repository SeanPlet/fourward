# Commands and outputs of task 02-flow-hud-feedback

Every command is run from the repository root through the wrappers of `tools/dev`, one command per call.
Outputs are copied from the tool results; an excerpt is marked as such.

## 1. Before any change (session 1, 2026-12-26, tree = HEAD ed9cab9 plus the supervisor's ledger edits)

### 1.1 `tools/dev/import` (exit 0, complete output)

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

(The terminal colour escapes of the output are left out.) No `SCRIPT ERROR:` and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests` (exit 0; excerpt)

Every one of the 108 `TEST_SUITE` lines reads `failed=0 skipped=0`. The only `ERROR:` lines are the three
deliberate probes of the suites (`probe error of the error log test` and `probe error after the log was
removed` in `tests/app/test_scripted_race_runs.gd`; `RacerVisual: the model scene
res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead` in
`tests/racers/test_racer_visual.gd`). No `SCRIPT ERROR:` and no `Parse Error:` line. The last lines:

```
TESTS_SLOWEST rank=1 msec=5407 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4885 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2951 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2935 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2637 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=6 msec=2043 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2024 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1928 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1677 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1491 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=14 included=0
TESTS_DURATION run_msec=55781 since_engine_start_msec=55980
TESTS_INFO passed=823 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=108 tests=823 failed=0
```

The suites of the areas this task extends, as they stood before it: `tests/ui/test_hud_view_model.gd` 8
tests 4 ms, `tests/ui/test_race_hud.gd` 6 tests 184 ms, `tests/ui/test_ui_theme.gd` 5 tests 15 ms,
`tests/capture/test_hud_capture.gd` 3 tests 328 ms, `tests/debug/test_state_readout.gd` 1 test 93 ms,
`tests/camera/test_follow_camera_model.gd` 11 tests 100 ms, `tests/camera/test_stable_view.gd` 9 tests
1101 ms, `tests/data/test_camera_defaults.gd` 7 tests 62 ms, `tests/app/test_race_screen.gd` 11 tests
675 ms.

**`run_msec` before the task: 55781** (108 suites, 823 tests, 0 failed).
