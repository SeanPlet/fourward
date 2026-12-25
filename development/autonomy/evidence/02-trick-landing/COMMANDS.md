# Commands and outputs of task 02-trick-landing

Every command was run from the repository root by the Bash tool of the worker session; the outputs below are
copied from the tool results (long outputs shortened where marked, never edited).

## 1. Session 1: state before the task (repository HEAD c67ebbd)

### 1.1 `tools/dev/import`

Exit code 0. Complete output:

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

(The colour escape sequences of the terminal are left out.) No `SCRIPT ERROR:` and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests` (run_msec BEFORE the task)

Exit code 0. Every `TEST_SUITE` line reported `failed=0`; the three `ERROR:` blocks of the output are the probes
that `tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one) raise on purpose.
The closing lines, copied exactly:

```
TESTS_SLOWEST rank=1 msec=6707 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5726 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4360 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3505 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2610 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2364 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2333 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2295 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1939 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1678 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58618 since_engine_start_msec=58813
TESTS_INFO passed=781 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=98 tests=781 failed=0
```

Other suite times of this run that matter for the saving of KI-066 (msec): `tests/flow/test_flow_speed.gd` 1480,
`tests/benchmark/test_bench_stress_corridor.gd` 1151, `tests/architecture/test_layer_rules.gd` 1166,
`tests/capture/test_camera_capture.gd` 1198, `tests/capture/test_race_capture.gd` 1160,
`tests/camera/test_stable_view.gd` 1096, `tests/flow/test_flow_crash.gd` 893, `tests/flow/test_perfect_windows.gd`
875.

**run_msec before the task: 58618** (98 suites, 781 tests, 0 failed): 1.4 s below the 60 s rule (KI-066).

## 2. Session 1: where the launch may lie (task item 1)

New evidence tool `tests/flow/launch_place_tool.gd` (not a suite; no `test_` prefix). It plays the 14 recorded
scripts at 60 and at 120 ticks per second and prints, per lane, the stretches of at least 20 m from 40 m on that
the racer volume of no script reaches (in the air as well).

### 2.1 `tools/dev/run_tests -- --filter=tests/hygiene/` (first version of the tool)

Exit code 1: three comment lines of the tool were longer than 100 columns.

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/launch_place_tool.gd:2 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/launch_place_tool.gd:5 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/launch_place_tool.gd:7 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <3> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_SUMMARY suites=1 tests=7 failed=1
```

The comment was re-wrapped (no code change).

### 2.2 `tools/dev/run_tests -- --filter=tests/hygiene/` and `-- --filter=tests/architecture/`

Both exit code 0: `TESTS_SUMMARY suites=1 tests=7 failed=0` (hygiene, run_msec=5976) and
`TESTS_SUMMARY suites=3 tests=31 failed=0` (architecture, run_msec=6081). Then
`tools/dev/run_tests -- --filter=tests/project/`: exit code 0, `TESTS_SUMMARY suites=2 tests=10 failed=0`
(run_msec=4759). The full default run was not repeated after the tool was added (session 1 ended by the
supervisor's wrap-up); the tool is no suite and changes no game code.

### 2.3 `tools/dev/godot --headless -s res://tests/flow/launch_place_tool.gd` (final version of the tool)

Exit code 0. Complete output after the engine banner:

```
LAUNCH_PLACE runs=28 min_free_m=20 first_s=40
LAUNCH_PLACE_FREE lane=0 s_from=73 s_to=100 length=27
LAUNCH_PLACE_FREE lane=0 s_from=153 s_to=211 length=58
LAUNCH_PLACE_FREE lane=0 s_from=233 s_to=300 length=67
LAUNCH_PLACE_FREE lane=0 s_from=366 s_to=468 length=102
LAUNCH_PLACE_FREE lane=0 s_from=613 s_to=691 length=78
LAUNCH_PLACE_FREE lane=1 s_from=235 s_to=260 length=25
LAUNCH_PLACE_FREE lane=1 s_from=615 s_to=660 length=45
LAUNCH_PLACE_FREE lane=4 s_from=73 s_to=211 length=138
LAUNCH_PLACE_FREE lane=4 s_from=253 s_to=300 length=47
LAUNCH_PLACE_FREE lane=4 s_from=310 s_to=331 length=21
LAUNCH_PLACE_FREE lane=4 s_from=353 s_to=411 length=58
```

Chosen place (to be built in a later session): lane 0, between the full blocker of row 620 (lane 0, 619.5 to
620.5 m) and the overhead sign of row 680 (lane 0, 679.8 to 680.2 m). Lane 0 has no proxy between them (row 640 is
`.LLL.`), and no script reaches lane 0 from 613 m to 691 m at either rate, so a ramp there is passed over by none
of the 14 scripts and no re-recording is needed.
