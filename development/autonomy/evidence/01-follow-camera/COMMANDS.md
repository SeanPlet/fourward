# Commands of task 01-follow-camera

State of this file: session 1 (2026-12-24), task not finished. Every command was run from the repository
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
