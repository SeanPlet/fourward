# Commands of task 01-follow-camera

State of this file: sessions 1 to 4 (2026-12-24), task not finished. Every command was run from the repository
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

## 6. Session 3: the stable-view suite (V2 to V5, V7, reduced motion)

Files written or changed before these runs: `tests/camera/test_stable_view.gd` (new),
`tests/camera/camera_kit.gd` (measurements, second recording), `tests/camera/stable_view_report.gd` (new
tool), `scripts/camera/view_projection.gd` (`place_bounds`, `edge_margins`). The camera model and its
values were not changed in this session.

### 6.1 `tools/dev/run_tests -- --filter=tests/camera/test_stable_view` (first run of the kit)
Exit 1. The recordings never showed a sideways placement after the major hit
(`the race at 12.0 m/s never shows the event major_placed`, the same at 18.0 m/s), so no window existed
and every test failed for lack of frames. Cause: the only `major` proxy of the greybox course is the
scheduled blocker, which has moved on when the racer stands up; the racer then keeps its lane. The kit
got a second recording for the sideways placement (a blocker that stands still).

### 6.2 The same command after that change
Exit 1, one failure, in the test code (it counted only the states that were not changing lane):

```text
TEST_FAIL res://tests/camera/test_stable_view.gd::test_the_recordings_show_every_move_and_every_recovery_at_both_speeds -- 12.0 m/s: lanes of the sweep: expected <5> (int) but got <2> (int)
TEST_FAIL_MORE res://tests/camera/test_stable_view.gd::test_the_recordings_show_every_move_and_every_recovery_at_both_speeds -- 18.0 m/s: lanes of the sweep: expected <5> (int) but got <2> (int)
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=1 skipped=0
TESTS_DURATION run_msec=4472 since_engine_start_msec=4660
TESTS_INFO passed=8 skipped=0 engine_warnings=0 filter=tests/camera/test_stable_view
TESTS_SUMMARY suites=1 tests=9 failed=1
```

### 6.3 The same command after the fix, shorter windows and a cheaper measurement
Exit 0.

```text
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=3686 since_engine_start_msec=3871
TESTS_INFO passed=9 skipped=0 engine_warnings=0 filter=tests/camera/test_stable_view
TESTS_SUMMARY suites=1 tests=9 failed=0
```

### 6.4 `tools/dev/run_tests -- --filter=tests/camera/test_chase_camera` (fixed cost of a filtered run)
Exit 0. `TEST_SUITE res://tests/camera/test_chase_camera.gd tests=4 failed=0 skipped=0`,
`TESTS_DURATION run_msec=2731 since_engine_start_msec=2915`. Four trivial tests take 2.7 s, so about
0.95 s of the 3.69 s of 6.3 are the stable-view suite itself.

### 6.5 `tools/dev/godot --headless -s res://tests/camera/stable_view_report.gd -- --out=res://development/autonomy/evidence/01-follow-camera/stable_view_report.txt`
Exit 0. The measured numbers of every speed, frame sequence and window are in `stable_view_report.txt`
(170 lines) beside this file.

```text
STABLE_VIEW time recordings_msec=241
STABLE_VIEW time replays_msec=204 frames=16774
STABLE_VIEW time view_facts_msec=541
STABLE_VIEW time other_facts_msec=23
STABLE_VIEW lines=170 file=res://development/autonomy/evidence/01-follow-camera/stable_view_report.txt
STABLE_VIEW_REPORT_DONE
```

Worst values of that file over 12 and 18 m/s and the four frame sequences (limits of
docs/plans/PHASE_01.md section 4.3 in brackets): V2 on the ground x 0.3632 to 0.6371 and y 0.5675 to
0.7787 (0.35 to 0.65, 0.55 to 0.85), in the air 0.2040 of the height from the nearest edge (0.10); V3
camera rise 0.4329 m in a jump of 1.5000 m (0.75 m), overshoot after the landing 0.0000 m (0.05 m),
0.0103 m from the rest height 0.5 s after the landing, slide 0.0596 m (0.1 m), overshoot after a lane
change 0.0000 m (0.11 m), 0.00025 m from the final place 0.5 s after it; V4 0.00332 m with the irregular
sequence, 0.00109 m at 1/165 s, 0 at 1/60 s, 0 degrees (0.05 m, 0.5 degrees); V5 no cut and no step in
the windows `moves`, `minor` and `major`, one step frame (the first cut frame) in `fall` and
`placement`, the racer outside the viewport in 0 frames (smallest margin 0.2028); V7 surface margin
0.2741 and hazard margin 0.1491, 0 frames outside; reduced motion: lift exactly 0, y 0.5736 to 0.7466,
air margin 0.2358, hazard margin 0.1497. "Settled" is taken as 0.02 m (`Kit.SETTLED_M`): the plan gives
the time and no distance.

### 6.6 `tools/dev/import`
Exit 0. Three blocks ending with `[ DONE ]`; the middle one registers `ViewProjection` again
(`update_scripts_classes | ViewProjection`). No line with `SCRIPT ERROR:`, `Parse Error:` or `ERROR:`.

### 6.7 `tools/dev/run_tests` (whole default run)
Exit 1: one failure, five lines of the new suite longer than 100 columns.

```text
TEST_SUITE res://tests/camera/test_chase_camera.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/camera/test_stable_view.gd:87 has 101 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_DURATION run_msec=51119 since_engine_start_msec=51304
TESTS_INFO passed=593 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=67 tests=594 failed=1
```

(Four more `TEST_FAIL_MORE` lines of the same test name the lines 197, 214, 251 and 285.) Every other
suite of the 67 reported `failed=0 skipped=0`; the two deliberate `ERROR:` blocks of section 1.2 are in
the output; no `SCRIPT ERROR:` and no `Parse Error:` line. The run took 51.1 s with the new suite in it.

### 6.8 After shortening the five lines
`tools/dev/run_tests -- --filter=tests/hygiene`: exit 0,
`TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0`, `run_msec=3431`.
`tools/dev/run_tests -- --filter=tests/camera`: exit 0,

```text
TEST_SUITE res://tests/camera/test_chase_camera.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=3732 since_engine_start_msec=3919
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=tests/camera
TESTS_SUMMARY suites=2 tests=13 failed=0
```

**The whole default run was not repeated after 6.8** (the session ended at the supervisor's wrap-up): a
full green run with the final files of session 3 is not recorded here.

## 7. What was not run in session 3
No rendered run, no capture, no ten-finish run. No suite for V1 and V6 exists yet, and V7 over every
pose is not written. Two commands were denied and not repeated: a `Grep` on the tool-result file of the
first report run outside the repository, and a `sed -n` on the test file; the Read tool was used
instead. The task is not finished and no acceptance criterion is claimed as complete.

## 8. Session 4: the suites for V1, V6 and V7 over every pose, gate colliders, TD-038

Session 4 (2026-12-24, HEAD `a162213`, nothing committed). Every command of the session is here with the
lines that it printed; the progress lines of `tools/dev/import` and the two deliberate `ERROR:` blocks of
`tests/app/test_scripted_race_runs.gd` ("probe error ...") are left out of the copies.

### 8.1 `tools/dev/import` (start of the session, files of session 3)
Exit code 0. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 8.2 `tools/dev/run_tests` (whole default run, files of session 3)
Exit code 0. This is the run that section 6.8 still owed.
```
TESTS_DURATION run_msec=51053 since_engine_start_msec=51241
TESTS_INFO passed=594 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=67 tests=594 failed=0
```

### 8.3 `tools/dev/import` (after the new suites and the colliders of `CourseVisuals`)
Exit code 0. It registered `CourseVisuals` again (`update_scripts_classes | CourseVisuals`). No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 8.4 `tools/dev/run_tests -- --filter=tests/camera` (first run of the two new camera suites)
Exit code 1: one check of the new model suite was wrong (the test assumed that one of its own points lay
beside the picture; none did). The avoidance suite passed in its first run.
```
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_chase_camera.gd tests=4 failed=0 skipped=0
TEST_FAIL res://tests/camera/test_follow_camera_model.gd::test_place_bounds_edge_margins_and_the_horizon_agree_with_place -- a point of the list lies outside to the side: 0.3439474105835
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=1 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=4212 since_engine_start_msec=4399
TESTS_INFO passed=29 skipped=0 engine_warnings=0 filter=tests/camera
TESTS_SUMMARY suites=4 tests=30 failed=1
```
The test was corrected (the list lies inside; a sixth point beside the picture gives the negative margin).

### 8.5 `tools/dev/run_tests -- --filter=tests/data` (after `tests/data/test_camera_defaults.gd` and TD-038)
Exit code 0.
```
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=3074 since_engine_start_msec=3260
TESTS_INFO passed=38 skipped=0 engine_warnings=0 filter=tests/data
TESTS_SUMMARY suites=5 tests=38 failed=0
```

### 8.6 `tools/dev/run_tests` (whole default run with every file of session 4)
Exit code 0, under 60 s. No `SCRIPT ERROR:` and no `Parse Error:` line. The lines of the suites that
session 4 added or changed, and the end of the output:
```
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_chase_camera.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=51488 since_engine_start_msec=51677
TESTS_INFO passed=619 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=70 tests=619 failed=0
```
All 70 suites had `failed=0`.

### 8.7 `tools/dev/import` (last command of the session, on the files that 8.6 tested)
Exit code 0. No `SCRIPT ERROR:` and no `Parse Error:` line; it registered no new class and wrote
`tests/data/test_camera_defaults.gd.uid`. The whole test run was not repeated after it: no script changed
between 8.6 and 8.7.

## 9. What was not run in session 4
No rendered run: no capture, no contact sheet, no comparison, no rendered ten-finish run. The capture
fixture of this task does not exist yet. The session ended at the supervisor's wrap-up (context). The task
is not finished: of the acceptance criteria, V1 to V7, the 12 and 18 m/s clause and the reduced-motion
clause are covered by passing tests; the captures, the ten rendered finishes and the documents other than
TD-038 are open.
