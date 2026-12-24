# Commands of task 01-follow-camera

State of this file: sessions 1 and 2 (2026-12-24), task not finished. Every command was run from the repository
root at HEAD `a162213` on the reference PC. Engine line of every run:
`Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`.

## 1. Baseline before any edit (session 1)

### 1.1 `tools/dev/import`
Exit 0. Two blocks, each ending with `[ DONE ]`: `first_scan_filesystem` and `loading_editor_layout`. No
line with `SCRIPT ERROR:`, `Parse Error:` or `ERROR:`.

### 1.2 `tools/dev/run_tests`
Exit 0. One `TEST_SUITE ... failed=0 skipped=0` line for each of 66 suites; last three lines:

```text
TESTS_DURATION run_msec=51097 since_engine_start_msec=51277
TESTS_INFO passed=584 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=66 tests=584 failed=0
```

The output holds two `ERROR:` blocks ("probe error of the error log test", "probe error after the log was
removed") that `tests/app/test_scripted_race_runs.gd` provokes on purpose (recorded by task
`01-playable-race-loop`). No `SCRIPT ERROR:` and no `Parse Error:` line.

## 2. After the first three files (session 1)

Files: `scripts/camera/follow_camera_config.gd`, `resources/camera/follow_camera_config.tres`,
`scripts/camera/damped_spring.gd`. Nothing uses them yet.

### 2.1 `tools/dev/import`
Exit 0. Three blocks ending with `[ DONE ]`; the new one registers the two classes:

```text
[   0% ] update_scripts_classes | Started Registering global classes... (2 steps)
[   0% ] update_scripts_classes | DampedSpring
[  33% ] update_scripts_classes | FollowCameraConfig
[ DONE ] update_scripts_classes
```

No line with `SCRIPT ERROR:`, `Parse Error:` or `ERROR:`.

### 2.2 `tools/dev/run_tests`
Exit 0. The same 66 suites, every one `failed=0 skipped=0`; last three lines:

```text
TESTS_DURATION run_msec=51086 since_engine_start_msec=51275
TESTS_INFO passed=584 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=66 tests=584 failed=0
```

The same two deliberate `ERROR:` blocks as in 1.2; no `SCRIPT ERROR:` and no `Parse Error:` line.

## 3. What was not run in session 1
No rendered run, no capture, no camera test (none exists yet), no ten-finish run. No criterion of the task
is claimed.

## 4. Session 2: the follow camera in the race screen

Files written or changed before these runs: `scripts/camera/follow_camera_model.gd`,
`scripts/camera/view_projection.gd`, `scripts/camera/follow_camera_avoidance.gd`,
`scripts/camera/follow_camera.gd`, `scripts/camera/follow_camera_config.gd` and
`resources/camera/follow_camera_config.tres` (7.2 m behind, 4.5 m above, 62 degrees, 15.5 degrees down),
`scripts/app/app_context.gd`, `scripts/app/game_manager.gd`, `scripts/app/race_screen.gd`,
`scripts/capture/race_capture.gd`, `tests/app/test_race_screen.gd`; before 4.3 also the helper
`tests/camera/camera_kit.gd`, which no suite uses yet.

### 4.1 `tools/dev/import` (after the camera classes and the wiring)
Exit 0. Three blocks ending with `[ DONE ]`; the middle one:

```text
[   0% ] update_scripts_classes | Started Registering global classes... (10 steps)
[   0% ] update_scripts_classes | AppContext
[   9% ] update_scripts_classes | GameManager
[  18% ] update_scripts_classes | RaceScreen
[  27% ] update_scripts_classes | FollowCamera
[  36% ] update_scripts_classes | FollowCameraAvoidance
[  45% ] update_scripts_classes | FollowCameraConfig
[  54% ] update_scripts_classes | FollowCameraModel
[  63% ] update_scripts_classes | ViewProjection
[ DONE ] update_scripts_classes
```

No line with `SCRIPT ERROR:`, `Parse Error:` or `ERROR:`.

### 4.2 `tools/dev/run_tests -- --filter=tests/app`
Exit 0.

```text
TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TESTS_DURATION run_msec=3972 since_engine_start_msec=4155
TESTS_INFO passed=46 skipped=0 engine_warnings=0 filter=tests/app
TESTS_SUMMARY suites=5 tests=46 failed=0
```

Between the second and the third suite line the output holds the two deliberate `ERROR:` blocks of
`test_scripted_race_runs.gd` (section 1.2). `test_race_screen.gd` has 11 tests: the camera part of the
"drawn between the last two ticks" test now checks `FollowCamera`, and
`test_the_camera_runs_on_the_interval_that_the_owner_of_the_driver_hands_over` is new.

### 4.3 `tools/dev/import` (after `tests/camera/camera_kit.gd`)
Exit 0. Two blocks ending with `[ DONE ]` (`first_scan_filesystem`, `loading_editor_layout`); no class is
registered (the helper has no `class_name`). No line with `SCRIPT ERROR:`, `Parse Error:` or `ERROR:`.

### 4.4 `tools/dev/run_tests` (whole default run)
Exit 0. One `TEST_SUITE ... failed=0 skipped=0` line for each of 66 suites, among them:

```text
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_chase_camera.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=51690 since_engine_start_msec=51877
TESTS_INFO passed=585 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=66 tests=585 failed=0
```

The same two deliberate `ERROR:` blocks as in 1.2; no `SCRIPT ERROR:` and no `Parse Error:` line. The run
took 51.7 s (51.1 s before the task). `tests/camera` still holds only the suite of the old chase camera:
the suites of V1 to V7 are not written yet.

## 5. What was not run in session 2
No rendered run, no capture, no ten-finish run, no camera suite for V1 to V7 (none exists yet). No
criterion of the task is claimed. `tests/camera/camera_kit.gd` is only known to compile (the hygiene suite
loads every script); its recordings were never made.
