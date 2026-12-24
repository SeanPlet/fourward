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

## 10. Session 5: the capture fixture, the captures, the ten rendered finishes
Session 5 (2026-12-24), HEAD `a162213` with the uncommitted files of this task. New files:
`scripts/capture/camera_capture.gd`, `scenes/capture/camera_capture.tscn`,
`tests/capture/test_camera_capture.gd`. Every command of the session is listed in the order in which it
ran. Before the last one of section 10.9, `tools/dev/import` ran four times in the session (at its
start; after the fixture; after its test; after the `--log` and comparison edits); each exited 0 with
the usual progress lines and no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line. Its output is quoted
once, in section 10.9, for the last run.

### 10.1 `tools/dev/godot --headless res://scenes/capture/camera_capture.tscn -- --out-dir=res://development/autonomy/evidence/01-follow-camera/captures --cmp-dir=res://development/autonomy/evidence/01-follow-camera/comparisons --commit=a162213+uncommitted` (first run of the fixture)
Exit code 1. 33 `CAMERA_CAPTURE_SHOT` lines with `check=ok` except two:
```
CAMERA_CAPTURE_SHOT id=k07 state=recovery-fall-drop frame=0 script=recovery_fall seed=20261214 reduced=false tick=1687 race_seconds=25.117 s=298.493 lateral=0.000 height=-0.074 speed=12.00 mode=1 recovery=0 cut=true camera_lateral=0.000 lift=0.000 share=1.000 racer_x=0.466..0.534 racer_y=0.563..0.764 feet_y=0.747 horizon_y=0.269 check=failed file=skipped-headless
CAMERA_CAPTURE_SHOT id=k08 state=recovery-fall-respawn frame=0 script=recovery_fall seed=20261214 reduced=false tick=1688 race_seconds=25.133 s=290.000 lateral=0.000 height=0.000 speed=0.00 mode=3 recovery=3 cut=false camera_lateral=0.000 lift=0.000 share=1.000 racer_x=0.466..0.534 racer_y=0.563..0.764 feet_y=0.747 horizon_y=0.269 check=failed file=skipped-headless
CAMERA_CAPTURE_RESULT shots=9 sheets=2 comparisons=1 frames=33 saved=0 of=12 failed_checks=2 size=64x64 display=headless driver=d3d12 method=forward_plus tick_rate=60 camera=behind:7.2,above:4.5,fov:62.0,pitch:15.5 commit=a162213+uncommitted out_dir=res://development/autonomy/evidence/01-follow-camera/captures cmp_dir=res://development/autonomy/evidence/01-follow-camera/comparisons
```
Cause: the screen draws a racer that a fall has put back at its new place at once
(`RacerStandIn.show_motion`), so the frame with the tick pair (1687, 1688) already shows tick 1688 and is
the frame in which the camera cuts. The fixture was wrong, not the camera: the shot of the last frame
before the cut now lies two ticks before the first tick of the recovery (`offset` -2), and the fixture
counts the cut frames on the way to each shot instead of asking for a cut in the last frame. A headless
window is 64x64, so the x shares of this run are those of a square picture; the rendered runs give 16:9.

### 10.2 `tools/dev/run_tests -- --filter=tests/capture/test_camera_capture` (first run of the new suite)
```
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TESTS_DURATION run_msec=3731 since_engine_start_msec=3918
TESTS_INFO passed=2 skipped=0 engine_warnings=0 filter=tests/capture/test_camera_capture
TESTS_SUMMARY suites=1 tests=2 failed=0
```
Exit code 0. A filtered run has a fixed cost of about 2.7 s (section 6.4): the suite costs about 1.0 s.
`tools/dev/run_tests -- --filter=tests/hygiene` after it: `tests=7 failed=0`, `run_msec=3682`, exit 0.

### 10.3 `tools/dev/capture res://scenes/capture/camera_capture.tscn --resolution 1920x1080 -- --out-dir=... --cmp-dir=... --commit=a162213+uncommitted` (first rendered run, superseded)
Exit code 0, `saved=12 of=12 failed_checks=0 size=1920x1080 display=Windows driver=d3d12`. Its files
were opened: the comparison had labels that ran into each other and a footer that was cut off, so its
layout was changed (strips of text above the panels) and the argument `--log` was added. The files of
this run were overwritten by the runs of 10.7.

### 10.4 `tools/dev/run_tests -- --filter=tests/capture` (after `--log`): one failure, a defect of the fixture
```
TEST_FAIL res://tests/capture/test_camera_capture.gd::test_wrong_arguments_end_the_fixture_with_exit_code_1 -- arguments ["--out-dir=res://tests/capture/never_written_camera.tmp", "--cmp-dir=res://tests/capture/never_written_camera_cmp.tmp", "--log=C:/run.log"]: expected <CAMERA_CAPTURE_FAILED --log needs a file inside the project (res://...), got "C:/run.log"> (String) but got <CAMERA_CAPTURE_FAILED cannot write C:/run.log (Can't open file)> (String)
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=1 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TESTS_DURATION run_msec=4789 since_engine_start_msec=4976
TESTS_INFO passed=3 skipped=0 engine_warnings=0 filter=tests/capture
TESTS_SUMMARY suites=2 tests=4 failed=1
```
Exit code 1. The fixture refused the path and then still tried to open it for its log. The engine
reported that the file could not be opened, so by that message nothing was written outside the
repository. **Not verified by looking:** listing `C:/` to confirm that no `run.log` exists was denied
by the permission rules of the session. Fix: a refused `--log` path is dropped before anything is
written, and the test now uses two refused paths that would both end inside `tests/capture/` if a
fixture opened them, and checks that this file does not exist.

### 10.5 `tools/dev/run_tests -- --filter=tests/capture` (after the fix, and again with the shot k12)
```
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TESTS_DURATION run_msec=4665 since_engine_start_msec=4854
TESTS_INFO passed=4 skipped=0 engine_warnings=0 filter=tests/capture
TESTS_SUMMARY suites=2 tests=4 failed=0
```
Exit code 0 (three runs: `run_msec` 4697 after the fix, 4661 with the two safer refused paths and,
quoted here, 4665 with the shot k12). `tools/dev/run_tests -- --filter=tests/hygiene` ran four times
in the session (`run_msec` 3682, 3672, 3723, 3699): each `tests=7 failed=0`, exit 0.

### 10.6 Rendered runs that were superseded
Two more pairs of rendered runs (1920x1080 and 1280x720, the commands of 10.7) ended with exit code 0
and `failed_checks=0`: the first pair with 12 files per size, the second with 13 (the shot k12 added).
Their files were opened and led to two more changes of the fixture: the strip of text above the marked
panels of the comparison was too low for its third line, and the label at the bottom of k09 (the
longest one) was cut off at the right edge at a font size of 28, so the label is now set in 24. All
their files were overwritten by the runs of 10.7.

### 10.7 The captures that are stored (final runs)
`tools/dev/capture res://scenes/capture/camera_capture.tscn --resolution 1280x720 -- --out-dir=res://development/autonomy/evidence/01-follow-camera/captures --cmp-dir=res://development/autonomy/evidence/01-follow-camera/comparisons --commit=a162213+uncommitted --log=res://development/autonomy/evidence/01-follow-camera/camera_capture_1280x720.log`
```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAMERA_CAPTURE_SHEET id=k10 state=jump frames=12 step_ticks=6 first_tick=377 file=res://development/autonomy/evidence/01-follow-camera/captures/k10_follow-camera_jump_1280x720_sheet.png
CAMERA_CAPTURE_SHEET id=k11 state=lane-change frames=12 step_ticks=4 first_tick=1051 file=res://development/autonomy/evidence/01-follow-camera/captures/k11_follow-camera_lane-change_1280x720_sheet.png
CAMERA_CAPTURE_COMPARISON shot=k01 reference=17_live_race.png file=res://development/autonomy/evidence/01-follow-camera/comparisons/cmp_k01_17-live-race_1280x720.png
CAMERA_CAPTURE_RESULT shots=10 sheets=2 comparisons=1 frames=34 saved=13 of=13 failed_checks=0 size=1280x720 display=Windows driver=d3d12 method=forward_plus tick_rate=60 camera=behind:7.2,above:4.5,fov:62.0,pitch:15.5 commit=a162213+uncommitted out_dir=res://development/autonomy/evidence/01-follow-camera/captures cmp_dir=res://development/autonomy/evidence/01-follow-camera/comparisons
```
Exit code 0. Then the same command with `--resolution 1920x1080` and
`--log=res://development/autonomy/evidence/01-follow-camera/camera_capture_1920x1080.log`:
```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

CAMERA_CAPTURE_SHEET id=k10 state=jump frames=12 step_ticks=6 first_tick=377 file=res://development/autonomy/evidence/01-follow-camera/captures/k10_follow-camera_jump_1920x1080_sheet.png
CAMERA_CAPTURE_SHEET id=k11 state=lane-change frames=12 step_ticks=4 first_tick=1051 file=res://development/autonomy/evidence/01-follow-camera/captures/k11_follow-camera_lane-change_1920x1080_sheet.png
CAMERA_CAPTURE_COMPARISON shot=k01 reference=17_live_race.png file=res://development/autonomy/evidence/01-follow-camera/comparisons/cmp_k01_17-live-race_1920x1080.png
CAMERA_CAPTURE_RESULT shots=10 sheets=2 comparisons=1 frames=34 saved=13 of=13 failed_checks=0 size=1920x1080 display=Windows driver=d3d12 method=forward_plus tick_rate=60 camera=behind:7.2,above:4.5,fov:62.0,pitch:15.5 commit=a162213+uncommitted out_dir=res://development/autonomy/evidence/01-follow-camera/captures cmp_dir=res://development/autonomy/evidence/01-follow-camera/comparisons
```
Exit code 0. With `--log` the 34 `CAMERA_CAPTURE_SHOT` lines of each run are in its log file beside this
document (the measured place of the racer and of the horizon in every frame), not on the console.
The change of the label size (28 to 24) lies between the last test run of 10.5 and these two runs; it
touches no test, and the whole test run of 10.9 covers the final file.

### 10.8 `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-follow-camera/rendered_finish_runs.jsonl` (NOT finished: no evidence)
Started in the background after the runs of 10.7. When the session had to end (supervisor's wrap-up,
context) the file held 2 of 10 race lines and the process was still running; the worker had no
permitted command to stop it or to wait for it. **Its console output, summary line and exit code were
not seen. The file `rendered_finish_runs.jsonl` of this session is therefore no evidence** and the
acceptance criterion "ten clean finishes with unchanged hashes" is **not verified**. The next session
runs the command again, alone, and compares its file with
`development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`.

### 10.9 `tools/dev/run_tests` (whole default run, every file of session 5)
```
TESTS_DURATION run_msec=53314 since_engine_start_msec=53498
TESTS_INFO passed=621 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=71 tests=621 failed=0
```
Exit code 0. 71 `TEST_SUITE` lines, each with `failed=0 skipped=0` (among them
`tests/capture/test_camera_capture.gd tests=2`, `tests/camera/test_camera_avoidance.gd tests=6`,
`test_follow_camera_model.gd tests=11`, `test_stable_view.gd tests=9`, `test_chase_camera.gd tests=4`,
`tests/data/test_camera_defaults.gd tests=7`, `tests/architecture` 12 + 6 + 9). The only `ERROR:` lines
are the two deliberate "probe error ..." blocks of `tests/app/test_scripted_race_runs.gd`; no
`SCRIPT ERROR:` and no `Parse Error:` line. The run took 53.3 s **while the rendered run of 10.8 was
still running beside it**, so the time is an upper estimate; the limit is 60 s.
No `tools/dev/import` ran after the last edits of the fixture (two constants, one more shot, the check
of the log path, the label size) and of its test: they add no file and no class name, and the scripts
ran in 10.7 and 10.9. The introduction of this section says that the output of the last import is
quoted here: it is not, because that import was not run in session 5.

## 11. What was not run or not finished in session 5
- The ten rendered finishes (10.8): started, not finished, no evidence.
- 8 of the 13 final files at 1920x1080 were not opened (CAPTURES.md names them).
- No document was written: `docs/ARCHITECTURE.md`, `docs/TESTING_GUIDE.md`,
  `docs/DEVELOPMENT_STATUS.md` and `docs/KNOWN_ISSUES.md` are unchanged in this task.
- No final `tools/dev/import`.
