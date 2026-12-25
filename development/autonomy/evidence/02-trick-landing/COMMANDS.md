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

Chosen place (built from session 2 on): lane 0, between the full blocker of row 620 (lane 0, 619.5 to
620.5 m) and the overhead sign of row 680 (lane 0, 679.8 to 680.2 m). Lane 0 has no proxy between them (row 640 is
`.LLL.`), and no script reaches lane 0 from 613 m to 691 m at either rate, so a ramp there is passed over by none
of the 14 scripts and no re-recording is needed.

## 3. Session 2: the ramp in the movement and the time saving of KI-066

### 3.1 `tools/dev/run_tests` (baseline of session 2: the tree of session 1, no game code changed)

Exit code 0. Closing lines, copied exactly:

```
TESTS_SLOWEST rank=1 msec=6863 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5722 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4390 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3603 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2649 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2426 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2359 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2318 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1971 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1650 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=59215 since_engine_start_msec=59406
TESTS_INFO passed=781 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=98 tests=781 failed=0
```

### 3.2 `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=3` (before the code change)

Exit code 0. The `STEP_COST` lines (headless editor-binary numbers, not frame times), shortened to the medians:
60 ticks/s: `solo_scripted` 27.35 us per step, `four_scripted` 94.60, `four_no_input` 84.21; 120 ticks/s: 28.48,
96.93, 85.98. `STEP_COST_SUMMARY wrong_replays=0`. The no-input race of four ends `all_finished` at tick 4114
(60) and 8226 (120).

### 3.3 The code change

`scripts/movement/launch_ramp.gd` (new, `LaunchRamp`), `scripts/movement/ground_profile.gd` (the ramps:
`ramps_from_s`, `ramps_to_s`, `set_ramps`, `get_ramps`, `ramp_under`), `scripts/movement/movement_integrator.gd`
(`LAUNCHED`; `step_on_course(..., ground = null)`; `_follow_ramp`, `_launch`, the landing on a ramp surface; the
checks of the common tick written out instead of called: `has_pressed`, `_try_jump`, `_try_slide`,
`is_changing_lane`, `_move_lateral`, `is_protected` and `body_height` behind inline guards, which changes no
arithmetic), the blocks of `GroundProfile`, `LaunchRamp` and `MovementIntegrator` in `docs/ARCHITECTURE.md`,
`LaunchRamp` in `IMPLEMENTED` of `tests/architecture/test_interface_document.gd`, and the new suite
`tests/movement/test_launch_ramp.gd`. No data file has a ramp yet.

### 3.4 `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/movement/`

Import: exit code 0, it registered `GroundProfile`, `LaunchRamp` and `MovementIntegrator`, no `SCRIPT ERROR:` and
no `Parse Error:` line. Movement suites (before the new suite existed): exit code 0,
`TESTS_SUMMARY suites=18 tests=163 failed=0` (run_msec=22101): the free-run and hazard-run pins of `MotionState`
are unchanged. `test_no_tunnelling.gd` 5163 ms (5722 in 3.1), `test_recovery.gd` 4096 (4390).

### 3.5 `tools/dev/run_tests -- --filter=tests/architecture/`

Exit code 0, `TESTS_SUMMARY suites=3 tests=31 failed=0`.

### 3.6 `tools/dev/run_tests -- --filter=tests/movement/test_launch_ramp`

Exit code 0, `TEST_SUITE res://tests/movement/test_launch_ramp.gd tests=6 failed=0 skipped=0`, 336 ms.

### 3.7 `tools/dev/run_tests` (after 3.3)

Exit code 1: `TESTS_SUMMARY suites=99 tests=787 failed=1`, `TESTS_INFO passed=786`; the one failure was the
hygiene check of 100 columns (`res://tests/movement/test_launch_ramp.gd:221 has 101 columns`, found by the filtered
run of 3.8). `TESTS_DURATION run_msec=55986 since_engine_start_msec=56180`; slowest: recorded_scripts 6339,
no_tunnelling 5162, recovery 3686, race_determinism 3229, race_simulation 2559, hygiene 2401, hazard_run 2281,
race_progress 2206, hazard_field 2001, flow_speed 1433. **About 3.2 s saved** against 3.1 (59215 to 55986) with
the new suite included.

### 3.8 `tools/dev/run_tests -- --filter=tests/hygiene/` (before and after the re-wrap of line 221)

Before: exit code 1, `TEST_FAIL ... test_launch_ramp.gd:221 has 101 columns (limit 100, a tab counts as 4)`.
After: exit code 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`; `test_launch_ramp` again exit code 0, 6 tests.

### 3.9 `tools/dev/import` (end of session 2)

Exit code 0; no `SCRIPT ERROR:` and no `Parse Error:` line. The full default run after the fix of 3.8 was not
repeated in session 2 (the supervisor's wrap-up at 76 % context); it is the first step of session 3.

## 4. Session 3

### 4.1 `tools/dev/run_tests` (the tree of session 2, no change since 3.9)

Exit code 0. Every `TEST_SUITE` line reported `failed=0`; the three `ERROR:` blocks are the probes of
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one), as in 1.2. The
closing lines, copied exactly:

```
TESTS_SLOWEST rank=1 msec=6310 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5152 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3774 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3207 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2582 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2411 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2291 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2192 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=2086 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1487 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=55994 since_engine_start_msec=56194
TESTS_INFO passed=787 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=99 tests=787 failed=0
```

`tests/movement/test_launch_ramp.gd` 277 ms, `tests/movement/test_free_run.gd` 1292 ms and
`tests/movement/test_hazard_run.gd` 2291 ms passed: the free-run and hazard-run pins of `MotionState` hold.

### 4.2 New data classes `LaunchOpportunity` and `LaunchState`

`scripts/flow/launch_opportunity.gd` (the marked launch with its eligible landing surface: ramp, landing id,
lanes and stretch, trick offset, reward group; `TRICK_ACTION_CODE` 5, `LANDING_ACTION_CODE` 6; `trick_id`,
`lands_on`, `problems`) and `scripts/flow/launch_state.gd` (the open launch of a racer: six ticks, 48 bytes;
`is_open`, `clear`, `copy_from`, `write_to`, `read_from` with range checks). Nothing uses them yet.

`tools/dev/import`: exit code 0; it registered `LaunchOpportunity` and `LaunchState`
(`update_scripts_classes | LaunchOpportunity`, `| LaunchState`); no `SCRIPT ERROR:` and no `Parse Error:` line.

`tools/dev/run_tests -- --filter=tests/hygiene/`: exit code 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`
(run_msec=6066). `tools/dev/run_tests -- --filter=tests/architecture/`: exit code 0,
`TESTS_SUMMARY suites=3 tests=31 failed=0` (run_msec=6195).

### 4.3 The tunables of the launch in `FlowConfig`

`scripts/flow/flow_config.gd`: pack values `trick_flow` 10, `perfect_landing_flow` 15, `trick_window_seconds`
0.3, `landing_window_seconds` 0.15 (01 "Perfect actions"), plan value `landing_penalty_speed_factor` 0.85
(TD-050, new in `docs/TECHNICAL_PLAN.md`), their problems (`_launch_problems`); the same in
`resources/flow/flow_config.tres` and in the block of `FlowConfig` in `docs/ARCHITECTURE.md`;
`tests/data/test_flow_defaults.gd`: five rows (32 to 37; pack values 26 to 30, the test renamed
`test_the_pack_values_are_the_thirty_of_01`) and the new `test_launch_values_that_cannot_run_a_race_are_reported`.

- `tools/dev/import`: exit code 0 (`update_scripts_classes | FlowConfig`); no `SCRIPT ERROR:`, no `Parse Error:`.
- `tools/dev/run_tests -- --filter=tests/data/`: exit code 0, `TESTS_SUMMARY suites=6 tests=49 failed=0`
  (`test_flow_defaults.gd tests=11 failed=0`).
- `tools/dev/run_tests -- --filter=tests/architecture/`: exit code 0, `TESTS_SUMMARY suites=3 tests=31 failed=0`.
- `tools/dev/run_tests -- --filter=tests/hygiene/`: first exit code 1, `res://tests/data/test_flow_defaults.gd:189
  has 101 columns` and `:190` (two message lines of the new test), then after their re-wrap exit code 1 with
  `:191 has 101 columns`, then after the second re-wrap exit code 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`.
- `tools/dev/run_tests -- --filter=tests/data/test_flow_defaults` after the re-wraps: exit code 0,
  `TEST_SUITE res://tests/data/test_flow_defaults.gd tests=11 failed=0 skipped=0`.

The full default run was not repeated after 4.2 and 4.3 (the supervisor's wrap-up at 76 % context); the
tunables are read by nothing yet.

## 5. Session 4

### 5.1 `tools/dev/run_tests` (the tree of session 3, no change since 4.3)

Exit code 0. Every `TEST_SUITE` line reported `failed=0`. The closing lines, copied exactly:

```
TESTS_SLOWEST rank=1 msec=6348 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5128 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3666 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3182 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2572 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2421 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2239 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2207 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=2004 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1466 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=56105 since_engine_start_msec=56301
TESTS_INFO passed=788 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=99 tests=788 failed=0
```

**run_msec before the flow work of this task: 56105** (the movement layer of session 2 included).

### 5.2 The judge, the race wiring and the launch of the greybox course

Code: new `scripts/flow/launch_judge.gd` (`LaunchJudge`, owned by `SkillActionValidator`); the launch API and
outcomes of `skill_action_validator.gd`; `SkillOpportunitySet.launches` and its problems; `FlowChange.Kind`
`SKILL_MISSED`, `LANDING_PENALTY`; `RaceEvents` `skill_missed`, `landing_penalty`; `RacerState.launch`;
`RaceSimulation` (snapshot version 5, the ramps for the movement, the airborne press before the movement, the
launch after it, the finish, the restore check); `RaceCourse._launch_problems`; the writer of the opportunity
file (`tests/flow/opportunity_author.gd`, `tests/flow/write_opportunities.gd`) keeps the hand-authored launches.

- `tools/dev/import`: exit code 0; it registered `FlowChange`, `LaunchJudge`, `SkillActionValidator`,
  `SkillOpportunitySet`, `RacerState`, `RaceEvents`, `RaceSimulation`; no `SCRIPT ERROR:`, no `Parse Error:`.
- `tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd`, run once before the reference line
  `launches = ...` stood in the file: exit code 0, `OPPORTUNITIES_SUMMARY opportunities=41 not_opportunities=29
  proxies=70 launches=0`; the file was written back as it is at HEAD (`git diff --stat` of the file: no output),
  which shows that the writer gives the old file unchanged without launches.
- The launch added by hand to `resources/maps/greybox_opportunities.tres` (ramp 1001: lane 0, 642 m to the lip at
  648 m, lip 0.8 m, launch speed 10 m/s; landing surface 1002: lanes 0 to 4, 648 m to 672 m; trick offset
  0.05 s; group 1000), then the writer again: exit code 0, closing line
  `OPPORTUNITIES_SUMMARY opportunities=41 not_opportunities=29 proxies=70 launches=1 file=res://resources/maps/greybox_opportunities.tres`,
  no `OPPORTUNITIES_FAIL`; `git diff` of the file shows only the two `ext_resource` lines, the two
  sub-resources and the `launches` line: the writer gives the hand-written file back byte for byte.
- `tools/dev/import`: exit code 0 (`update_scripts_classes | RaceCourse`); no `SCRIPT ERROR:`, no `Parse Error:`.

### 5.3 `tools/dev/run_tests` after 5.2, and the second process of the re-pin

Exit code 1: `TESTS_DURATION run_msec=56518 since_engine_start_msec=56713`,
`TESTS_SUMMARY suites=99 tests=788 failed=10`. Every failure is a pin of the byte layout (snapshot version 5;
`LaunchState`, 48 bytes per racer) or a block of `docs/ARCHITECTURE.md`; no finish tick or fraction of the 14
scripts failed, no script was harmed, and every suite of `tests/movement` passed (the free-run and hazard-run pins
of `MotionState` hold). The failing lines with old and new values are in `repin_first_run.txt` of this folder.
`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts` (second process, step 3 of TESTING_GUIDE 9.3):
exit code 1, `TESTS_SUMMARY suites=1 tests=9 failed=4`, the same 28 new values (listed in `repin_first_run.txt`).
The pins are not changed yet (session 4 ended by the supervisor's wrap-up).

## 6. Session 5

### 6.1 `tools/dev/import` (start of session 5)

Exit code 0; no `SCRIPT ERROR:` and no `Parse Error:` line.

### 6.2 `tools/dev/run_tests -- --filter=tests/race/test_race_determinism` (step 3 of TESTING_GUIDE 9.3)

Exit code 1, `TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=2 skipped=0`. The failing lines,
copied exactly (the second process gives the same four values as the first run of 5.3):

```
TEST_FAIL res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <13040578ed74065b> (String) but got <2c53afe19aa7a652> (String)
TEST_FAIL_MORE res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_60_ticks_per_second -- pinned hash of the samples, at 60 ticks per second: expected <3c49c081bbdca051> (String) but got <313e816bb3c3b5db> (String)
TEST_FAIL res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <791d8473e4535e9d> (String) but got <73c960e5bffd1a59> (String)
TEST_FAIL_MORE res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_120_ticks_per_second -- pinned hash of the samples, at 120 ticks per second: expected <3a81e42ec39242c8> (String) but got <556adcd369a635bc> (String)
```

### 6.3 The re-pin (TESTING_GUIDE 9.3) and the pins of the byte layout

Reason: the state holds the launch of each racer (`LaunchState`, 48 bytes) and the snapshot version is 5 (TD-050);
no recorded script reaches the ramp (section 2.3), and `FINISHES` of `tests/race/test_recorded_scripts.gd` (the
finish ticks and fractions of the 14 scripts at both rates) passed unchanged in 5.3. Changed pins, old and new
values in `repin_first_run.txt` and in the comments next to each pin: `PINNED` of
`tests/race/test_race_determinism.gd` (4 values), `PINNED` of `tests/race/test_recorded_scripts.gd` (28 values),
`HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd` (2 values). `tests/flow/test_flow_state.gd`: the
sizes 387 (racer), 448 (one racer), 1633 (four racers), the version 5, the layout of version 4 refused.

- `tools/dev/run_tests -- --filter=tests/flow/test_flow_state`: exit code 0,
  `TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0`.
- `tools/dev/run_tests -- --filter=tests/architecture/` (first, before the blocks were written): exit code 1,
  `TESTS_SUMMARY suites=3 tests=31 failed=1`, the block differences of `RacerState`, `RaceSimulation`,
  `RaceEvents`, `FlowChange`, `SkillOpportunitySet` and `SkillActionValidator`. After the blocks, section 4.10,
  the new section 4.25 and `IMPLEMENTED` (+ `LaunchOpportunity`, `LaunchState`, `LaunchJudge`): exit code 0,
  `TESTS_SUMMARY suites=3 tests=31 failed=0`.

### 6.4 The suite of the launch

`tests/flow/launch_kit.gd` rewritten (placement by restore without the countdown) and the new suite
`tests/flow/test_trick_landing.gd` (17 tests). `tools/dev/import`: exit code 0, no `SCRIPT ERROR:`, no
`Parse Error:`.

- `tools/dev/run_tests -- --filter=tests/flow/test_trick_landing`, first: exit code 1,
  `TESTS_SUMMARY suites=1 tests=17 failed=2`: the windows check compared an `Array` with a `PackedInt32Array`,
  and the lane-change test passed its arguments in the wrong order (`every_tick` 1). Both are test errors.
- Second: exit code 1, `tests=17 failed=1`: a typed constant `Dictionary[int, PackedInt32Array]` with array
  literals read back as other numbers (`expected <[0, 0, 0, 0, 0, 0, 329203266, ...]> (PackedInt32Array) but
  got <[18, 9, 3]>`); replaced by two `Array[int]` constants.
- Third: exit code 0, `TEST_SUITE res://tests/flow/test_trick_landing.gd tests=17 failed=0 skipped=0`,
  `TEST_SUITE_TIME ... msec=1418`.

The full default run was not repeated in session 5 (the supervisor's wrap-up at 77 % context).

## 7. Session 6

### 7.1 Start of session 6

- `tools/dev/import`: exit code 0; no `SCRIPT ERROR:` and no `Parse Error:` line.
- `tools/dev/run_tests -- --filter=tests/hygiene/`: exit code 0, `TEST_SUITE res://tests/hygiene/test_scripts.gd
  tests=7 failed=0 skipped=0`, `TESTS_SUMMARY suites=1 tests=7 failed=0` (run_msec=6310).

### 7.2 Safe options with the ramp (`tests/race/test_course_safe_options.gd`)

Every run now moves over the ground of the course with its ramps (`course_ground`, the last argument of
`step_on_course`), and one run per lane of the ramp (lane 0) starts 1 s before the ramp and ends 3 m beyond the
first proxy of that lane beyond the lip (the overhead sign of row 680); it must take off (`LAUNCHED`) and pass
without a hit or a fall, at 12 and at 18 m/s and at 60 and at 120 ticks per second.
`tools/dev/run_tests -- --filter=tests/race/test_course_safe_options`: exit code 0,
`TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0`, `msec=1588`.

### 7.3 The camera over the launch (`tests/camera/camera_kit.gd`, new `tests/camera/test_launch_view.gd`)

`tools/dev/run_tests -- --filter=tests/camera/test_launch_view`: exit code 0,
`TEST_SUITE res://tests/camera/test_launch_view.gd tests=3 failed=0 skipped=0`, `msec=169`.

`tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd` (new evidence tool, not a suite): exit
code 0. Complete output after the engine banner:

```
LAUNCH_VIEW_RECORDING speed=12.0 states=182 ramp=50 take_off=80 apex=98 land=121 land_s=656.200
LAUNCH_VIEW speed=12.0 sequence=1/60 s frames=181 air_frames=42 apex_frames=2 air_margin=0.1926 racer_margin=0.1904 racer_outside=0 apex_m=2.3000 rise_m=0.7098 rise_share=0.3086 overshoot_m=0.0000 rest_m=0.0129 rest_frames=30
LAUNCH_VIEW_INFO speed=12.0 sequence=1/60 s ground_frames=139 ground_x=0.418..0.425 ground_y=0.512..0.791 surface_outside=0 hazard_frames=107 hazard_outside=0
LAUNCH_VIEW speed=12.0 sequence=1/120 s frames=361 air_frames=84 apex_frames=4 air_margin=0.1915 racer_margin=0.1904 racer_outside=0 apex_m=2.3000 rise_m=0.7098 rise_share=0.3086 overshoot_m=0.0000 rest_m=0.0129 rest_frames=59
LAUNCH_VIEW_INFO speed=12.0 sequence=1/120 s ground_frames=277 ground_x=0.418..0.425 ground_y=0.511..0.791 surface_outside=0 hazard_frames=214 hazard_outside=0
LAUNCH_VIEW speed=12.0 sequence=1/165 s frames=496 air_frames=115 apex_frames=6 air_margin=0.1910 racer_margin=0.1907 racer_outside=0 apex_m=2.3000 rise_m=0.7097 rise_share=0.3086 overshoot_m=0.0000 rest_m=0.0124 rest_frames=80
LAUNCH_VIEW_INFO speed=12.0 sequence=1/165 s ground_frames=381 ground_x=0.418..0.425 ground_y=0.510..0.790 surface_outside=0 hazard_frames=294 hazard_outside=0
LAUNCH_VIEW speed=12.0 sequence=irregular frames=196 air_frames=52 apex_frames=2 air_margin=0.1921 racer_margin=0.1921 racer_outside=0 apex_m=2.3000 rise_m=0.7097 rise_share=0.3086 overshoot_m=0.0000 rest_m=0.0105 rest_frames=29
LAUNCH_VIEW_INFO speed=12.0 sequence=irregular ground_frames=144 ground_x=0.418..0.425 ground_y=0.510..0.788 surface_outside=0 hazard_frames=110 hazard_outside=0
LAUNCH_VIEW_RECORDING speed=18.0 states=155 ramp=34 take_off=54 apex=71 land=94 land_s=660.200
LAUNCH_VIEW speed=18.0 sequence=1/60 s frames=154 air_frames=41 apex_frames=2 air_margin=0.1978 racer_margin=0.1894 racer_outside=0 apex_m=2.2995 rise_m=0.7083 rise_share=0.3080 overshoot_m=0.0000 rest_m=0.0135 rest_frames=30
LAUNCH_VIEW_INFO speed=18.0 sequence=1/60 s ground_frames=113 ground_x=0.418..0.425 ground_y=0.507..0.792 surface_outside=0 hazard_frames=105 hazard_outside=0
LAUNCH_VIEW speed=18.0 sequence=1/120 s frames=307 air_frames=82 apex_frames=4 air_margin=0.1935 racer_margin=0.1894 racer_outside=0 apex_m=2.2995 rise_m=0.7084 rise_share=0.3081 overshoot_m=0.0000 rest_m=0.0135 rest_frames=59
LAUNCH_VIEW_INFO speed=18.0 sequence=1/120 s ground_frames=225 ground_x=0.417..0.425 ground_y=0.506..0.792 surface_outside=0 hazard_frames=209 hazard_outside=0
LAUNCH_VIEW speed=18.0 sequence=1/165 s frames=421 air_frames=113 apex_frames=5 air_margin=0.1909 racer_margin=0.1899 racer_outside=0 apex_m=2.2995 rise_m=0.7084 rise_share=0.3081 overshoot_m=0.0000 rest_m=0.0135 rest_frames=80
LAUNCH_VIEW_INFO speed=18.0 sequence=1/165 s ground_frames=308 ground_x=0.417..0.425 ground_y=0.505..0.791 surface_outside=0 hazard_frames=287 hazard_outside=0
LAUNCH_VIEW speed=18.0 sequence=irregular frames=169 air_frames=48 apex_frames=2 air_margin=0.1895 racer_margin=0.1895 racer_outside=0 apex_m=2.2995 rise_m=0.7082 rise_share=0.3080 overshoot_m=0.0000 rest_m=0.0117 rest_frames=31
LAUNCH_VIEW_INFO speed=18.0 sequence=irregular ground_frames=121 ground_x=0.417..0.425 ground_y=0.506..0.789 surface_outside=0 hazard_frames=116 hazard_outside=0
```

V2 at the apex (margin >= 0.1 of the height): smallest air margin 0.1895; no frame with the racer outside. V3:
largest camera lift 0.7098 m = 0.309 of the apex (limit 0.5), overshoot after the landing 0.0000 m (limit 0.05),
at most 0.0135 m from the rest height from 0.5 s after the landing (limit `SETTLED_M` 0.02). The camera
parameters are unchanged. For information (no criterion of the task): the surface 10 to 80 m ahead and the
hazards 2 to 27 m ahead stay inside the frame (V7 readings), and the frames on the ground, the ramp included,
put the racer at x 0.417 to 0.425 and y 0.505 to 0.792.

The probe was then extended to split the frames on the ground into those on the ramp (drawn above the route
surface) and those on the flat surface, and run again (`tools/dev/godot --headless -s
res://tests/camera/launch_view_probe.gd`): exit code 0, every `LAUNCH_VIEW`, `LAUNCH_VIEW_RECORDING` and
`LAUNCH_VIEW_INFO` line equal to the run above, and the new lines, copied exactly:

```
LAUNCH_VIEW_BAND speed=12.0 sequence=1/60 s flat_frames=110 flat_y=0.574..0.791 ramp_frames=29 ramp_y=0.512..0.747 ramp_y_min_at_s=647.600
LAUNCH_VIEW_BAND speed=12.0 sequence=1/120 s flat_frames=218 flat_y=0.574..0.791 ramp_frames=59 ramp_y=0.511..0.747 ramp_y_min_at_s=647.700
LAUNCH_VIEW_BAND speed=12.0 sequence=1/165 s flat_frames=298 flat_y=0.574..0.790 ramp_frames=83 ramp_y=0.510..0.747 ramp_y_min_at_s=647.782
LAUNCH_VIEW_BAND speed=12.0 sequence=irregular flat_frames=112 flat_y=0.574..0.788 ramp_frames=32 ramp_y=0.510..0.747 ramp_y_min_at_s=647.759
LAUNCH_VIEW_BAND speed=18.0 sequence=1/60 s flat_frames=94 flat_y=0.574..0.792 ramp_frames=19 ramp_y=0.507..0.744 ramp_y_min_at_s=647.600
LAUNCH_VIEW_BAND speed=18.0 sequence=1/120 s flat_frames=186 flat_y=0.574..0.792 ramp_frames=39 ramp_y=0.506..0.745 ramp_y_min_at_s=647.750
LAUNCH_VIEW_BAND speed=18.0 sequence=1/165 s flat_frames=253 flat_y=0.574..0.791 ramp_frames=55 ramp_y=0.505..0.746 ramp_y_min_at_s=647.818
LAUNCH_VIEW_BAND speed=18.0 sequence=irregular flat_frames=99 flat_y=0.574..0.789 ramp_frames=22 ramp_y=0.506..0.746 ramp_y_min_at_s=647.723
```

On the flat surface of the window the racer stays inside the band of V2 (y 0.574 to 0.792, band 0.55 to 0.85);
on the ramp the top of its head projects up to y 0.505 just before the lip (647.6 to 647.8 m, lip at 648 m), 0.045
above the band. The task binds V2 for the launch to the margin at the apex, which holds; the ramp band is a
known issue (docs/KNOWN_ISSUES.md, entry of this task), the camera parameters are unchanged.

### 7.4 The ramp and the marked drop in the course visuals

`scripts/environment/course_visuals.gd`: per lane of the ramp a wedge (`PrismMesh`, `left_to_right` 1, turned a
quarter about the up axis) from the start to the lip and from the route surface to the lip height, its back face
the drop at the lip; per lane of the eligible landing surface a flat marking (0 to 0.005 m) from its start to its
end; readers `ramp_node`, `landing_node`, `launch_node_count`; no collider. `tests/environment/test_course_visuals.gd`:
new `test_the_ramp_and_the_marked_drop_are_drawn_from_the_launch_data` (bounds of the wedge against the ramp
data and of the marking against the landing data, the corners of the wedge mesh on or below
`LaunchRamp.surface_height` with corners at the foot, the foot of the drop and the lip, colours, no collider) and
the second build keeps the count. The `PrismMesh` members were read in `.godot/engine_docs/doc/classes/PrismMesh.xml`
and `PrimitiveMesh.get_mesh_arrays` in `PrimitiveMesh.xml`.

- `tools/dev/import`: exit code 0 (`update_scripts_classes | CourseVisuals`); no `SCRIPT ERROR:`, no `Parse Error:`.
- `tools/dev/run_tests -- --filter=tests/environment/`: exit code 0,
  `TEST_SUITE res://tests/environment/test_course_visuals.gd tests=9 failed=0 skipped=0` (165 ms),
  `TESTS_SUMMARY suites=2 tests=14 failed=0`.
- `tools/dev/run_tests -- --filter=tests/hygiene/`: first exit code 1,
  `res://scripts/environment/course_visuals.gd:403 has 103 columns (limit 100, a tab counts as 4)`; after the re-wrap
  of that call exit code 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`.

### 7.5 `tools/dev/run_tests` (the code of the task complete, before the documents)

Exit code 0. Every `TEST_SUITE` line reported `failed=0`; the three `ERROR:` blocks are the probes of
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one), as in 1.2. Suites of
this task: `test_trick_landing.gd` 17 tests 1377 ms, `test_launch_ramp.gd` 6 tests 286 ms, `test_launch_view.gd`
3 tests 185 ms, `test_course_visuals.gd` 9 tests 160 ms, `test_course_safe_options.gd` 3 tests 1517 ms;
`test_free_run.gd` (1364 ms) and `test_hazard_run.gd` (2283 ms) passed: the pins of `MotionState` hold;
`test_recorded_scripts.gd` passed: the finish ticks and fractions of the 14 scripts at both rates (`FINISHES`) are
unchanged. The closing lines, copied exactly:

```
TESTS_SLOWEST rank=1 msec=6441 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5091 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3684 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3444 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2749 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2449 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2283 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2216 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=2061 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1517 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58376 since_engine_start_msec=58574
TESTS_INFO passed=809 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=101 tests=809 failed=0
```

**run_msec after the code of the task: 58376** (101 suites, 809 tests; before the task 58618 at 98 suites and 781
tests, 1.2; 56105 before the flow work, 5.1).

### 7.6 Documents (session 6, part)

`docs/FLOW_SYSTEM.md` (header, State, sections 0, 1, 8, 9, 12, 13 and the new section 16) and `docs/KNOWN_ISSUES.md`
(dated note, KI-066 amended, new KI-067 and KI-068, section H row) written; no code changed.
`tools/dev/run_tests -- --filter=tests/flow/test_skill_opportunities` (the suite reads `docs/FLOW_SYSTEM.md`): exit
code 0, `TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0`. Session 6 ended here
by the supervisor's wrap-up at 75 % context; TD-050, ARCHITECTURE section 5, TESTING_GUIDE, DEVELOPMENT_STATUS and the
comment of `scripts/core/input_frame.gd` are the next session's, then the final import and default run.

## 8. Session 7: the remaining documents and the final runs

### 8.1 Start of session 7

`tools/dev/import`: exit code 0; no `SCRIPT ERROR:` and no `Parse Error:` line (the output equals 8.4).

### 8.2 Documents and one comment

- `docs/TECHNICAL_PLAN.md` TD-050: decision items 4 (the airborne priority of `JUMP_CONTEXT`), 5 (the placement),
  6 (judging and payment), 7 (state, layout and the re-pin), 8 (camera and visuals), Alternatives, Consequences,
  Status (implemented) and Links. The table of item 3, which `tests/data/test_flow_defaults.gd` cites, is unchanged.
- `docs/ARCHITECTURE.md` section 5: the state paragraph (task list and the Phase 02 sentence), the rows "FLOW and
  skills" (built, gate pending for the trick and the perfect landing; not implemented: tokens, the FLOW panel,
  audio and effects), "Environment", "Movement and collision" and "Camera". Sections 4.10 and 4.25 were written in
  session 5 (6.3).
- `docs/TESTING_GUIDE.md`: a header note (this folder called **TL**) and the paragraph "The re-pin of task
  `02-trick-landing`" in section 9.3.
- `scripts/core/input_frame.gd`: the comment of `JUMP_CONTEXT` (the airborne priority, section 4.10), and the same
  comment in the block of `InputFrame` in section 4.3 of `docs/ARCHITECTURE.md`. No code changed.

Runs, in order:

- `tools/dev/run_tests -- --filter=tests/architecture/` (after TD-050 and section 5): exit code 0,
  `TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0`,
  `TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0`,
  `TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=11 failed=0 skipped=0`,
  `TESTS_DURATION run_msec=6369`, `TESTS_SUMMARY suites=3 tests=31 failed=0`.
- `tools/dev/run_tests -- --filter=tests/hygiene/` (after the comment): exit code 0,
  `TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0`, `TESTS_DURATION run_msec=6434`,
  `TESTS_SUMMARY suites=1 tests=7 failed=0`.
- `tools/dev/run_tests -- --filter=tests/architecture/` (after the comment): exit code 0, the same three suite
  lines, `TESTS_DURATION run_msec=6445`, `TESTS_SUMMARY suites=3 tests=31 failed=0`.

### 8.3 Final `tools/dev/import`

Exit code 0. Complete output (the colour escape sequences of the terminal left out):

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

No `SCRIPT ERROR:` and no `Parse Error:` line.

### 8.4 Final `tools/dev/run_tests` (right after 8.3; the tree of the task complete)

Exit code 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_game_manager.gd msec=839
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_race_screen.gd msec=703
ERROR: probe error of the error log test
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:197)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
ERROR: probe error after the log was removed
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:205)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_scripted_race_runs.gd msec=614
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_simulation_driver.gd msec=602
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_user_args.gd msec=23
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_architecture_scan.gd msec=260
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_interface_document.gd msec=104
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_layer_rules.gd msec=1214
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_args.gd msec=39
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase01.gd msec=78
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_corridor.gd msec=1489
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_export.gd msec=16
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_races.gd msec=46
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_result.gd msec=902
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stats.gd msec=35
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1162
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=178
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_args.gd msec=29
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_probe.gd msec=132
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_stats.gd msec=22
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/boot/test_boot_scene.gd msec=275
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_camera_avoidance.gd msec=497
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_follow_camera_model.gd msec=189
TEST_SUITE res://tests/camera/test_launch_view.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_launch_view.gd msec=184
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_stable_view.gd msec=1090
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_camera_capture.gd msec=1160
TEST_SUITE res://tests/capture/test_hud_capture.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_hud_capture.gd msec=339
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_race_capture.gd msec=1193
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_racer_capture.gd msec=175
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_canonical_bytes.gd msec=37
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_input_frame.gd msec=12
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_match_request.gd msec=26
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_race_event.gd msec=38
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_random_streams.gd msec=59
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_sim_hash.gd msec=47
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_simulation_config.gd msec=13
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_skill_action_id.gd msec=51
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_camera_defaults.gd msec=53
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_course_data.gd msec=69
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_flow_defaults.gd msec=65
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_movement_defaults.gd msec=29
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_obstacle_data.gd msec=52
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_simulation_defaults.gd msec=41
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_collision_display.gd msec=359
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_state_readout.gd msec=97
TEST_SUITE res://tests/environment/test_corridor_tiers.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_corridor_tiers.gd msec=126
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_course_visuals.gd msec=145
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_boost.gd msec=215
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_caps_ledger.gd msec=138
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_combo.gd msec=148
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_crash.gd msec=790
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=1409
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_state.gd msec=249
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=745
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=778
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=562
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=477
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_opportunities.gd msec=75
TEST_SUITE res://tests/flow/test_trick_landing.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_trick_landing.gd msec=1414
TEST_SUITE res://tests/harness/test_runner.gd tests=28 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_runner.gd msec=319
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_suite_checks.gd msec=10
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_template.gd msec=7
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=2473
TEST_SUITE res://tests/input/test_input_contexts.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_input_contexts.gd msec=7
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_race_input_sampler.gd msec=25
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_collision_proxy.gd msec=17
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_free_run.gd msec=1385
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_ground_profile.gd msec=49
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_field.gd msec=1951
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_run.gd msec=2289
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_jump.gd msec=188
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change.gd msec=343
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change_hits.gd msec=132
TEST_SUITE res://tests/movement/test_launch_ramp.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_launch_ramp.gd msec=311
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_motion_state_bytes.gd msec=249
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_config.gd msec=13
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_params.gd msec=70
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_no_tunnelling.gd msec=5179
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_press_semantics.gd msec=254
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_recovery.gd msec=3766
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide.gd msec=166
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide_volume.gd msec=124
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_speed.gd msec=319
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_sweep_cases.gd msec=122
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_original_files.gd msec=2
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_project_settings.gd msec=11
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=1498
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_course.gd msec=118
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=3447
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_event_bus.gd msec=54
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_events.gd msec=576
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_progress.gd msec=2265
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=2686
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=6406
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_placeholder_racer_asset.gd msec=16
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_clip_selector.gd msec=372
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_stand_in.gd msec=13
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] configure (res://scripts/racers/racer_visual.gd:58)
       [1] test_without_a_model_the_box_is_drawn_and_the_reason_logged (res://tests/racers/test_racer_visual.gd:141)
       [2] _drive_case (res://tests/harness/runner.gd:235)
       [3] _run_case (res://tests/harness/runner.gd:204)
       [4] _run_suite (res://tests/harness/runner.gd:134)
       [5] run (res://tests/harness/runner.gd:64)
       [6] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_visual.gd msec=51
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_hud_view_model.gd msec=5
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_race_hud.gd msec=186
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_ui_theme.gd msec=15
TESTS_SLOWEST rank=1 msec=6406 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5179 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3766 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3447 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2686 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2473 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2289 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2265 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1951 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1498 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=59542 since_engine_start_msec=59732
TESTS_INFO passed=809 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=101 tests=809 failed=0
```

No `SCRIPT ERROR:` and no `Parse Error:` line. The three `ERROR:` blocks are the probes that
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one) raise on purpose, as in
1.2. `test_free_run.gd` and `test_hazard_run.gd` passed (the pins of `MotionState` hold), and
`test_recorded_scripts.gd` passed (`FINISHES`, the finish ticks and fractions of the 14 scripts at both rates).

### 8.5 A second `tools/dev/run_tests` on the same tree

Exit code 0; every `TEST_SUITE` line `failed=0`, the same three probe `ERROR:` blocks. The closing lines, copied
exactly:

```
TESTS_SLOWEST rank=1 msec=6515 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5186 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3756 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3380 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2746 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2469 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2309 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2306 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1976 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1535 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58700 since_engine_start_msec=58892
TESTS_INFO passed=809 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=101 tests=809 failed=0
```

The largest difference between 8.4 and 8.5 is `tests/benchmark/test_bench_corridor.gd`: 1489 ms in the run right
after the import, 747 ms in this one; the suites of this task took `test_trick_landing.gd` 1398 ms,
`test_launch_ramp.gd` 304, `test_launch_view.gd` 188, `test_course_visuals.gd` 143, `test_course_safe_options.gd`
1535.

### 8.6 The pins (read-only git commands)

`git diff --stat`: exit code 0, 34 files changed (1964 insertions, 199 deletions) besides the untracked new files
of the task; neither `tests/movement/test_free_run.gd` nor `tests/movement/test_hazard_run.gd` is among them.
`git diff -- tests/race/test_recorded_scripts.gd tests/race/test_race_determinism.gd`: exit code 0; the only
changed values are the 4 of `PINNED` in `test_race_determinism.gd` and the 28 of `PINNED` in
`test_recorded_scripts.gd`, each with the comment of the re-pin (6.3); `FINISHES` is not in the diff.

### 8.7 run_msec before and after the task

**Before: 58618** (1.2; 59215 for the same tree in 3.1). **After, on the final tree: 59542** (8.4, right after the
import) **and 58700** (8.5): both under 60 s, 101 suites and 809 tests against 98 and 781 before. The task saved
about 3.2 s in the integrator (3.7) and spent it on its new and extended suites (KI-066).

### 8.8 `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=3` (the final tree)

Exit code 0. Complete output after the engine banner:

```
STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 3)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=24.77 min=23.72 max=25.18 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=87.36 min=84.93 max=89.57 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=76.11 min=73.91 max=76.52 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=24.42 min=23.91 max=24.92 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=87.16 min=86.18 max=88.15 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=77.05 min=74.92 max=78.49 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=128 p95=177 max=290 restore_and_replay_usec_median=838 p95=1260 max=1556 snapshot_usec_median=97 state_hash_usec_median=209 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=413 p95=647 max=801 restore_and_replay_usec_median=3015 p95=4059 max=5227 snapshot_usec_median=351 state_hash_usec_median=755 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=113 p95=157 max=326 restore_and_replay_usec_median=815 p95=1223 max=2172 snapshot_usec_median=96 state_hash_usec_median=208 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=398 p95=639 max=730 restore_and_replay_usec_median=3000 p95=3847 max=7095 snapshot_usec_median=352 state_hash_usec_median=756 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 1, 3, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3894 did_not_finish=false s=722.95 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[1, 2, 3, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7789 did_not_finish=false s=722.95 hits=14 falls=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Medians against 3.2 (before the code change): 60 ticks/s `solo_scripted` 27.35 to 24.77 µs per step,
`four_scripted` 94.60 to 87.36, `four_no_input` 84.21 to 76.11; 120 ticks/s 28.48 to 24.42, 96.93 to 87.16,
85.98 to 77.05. The written-out checks of the integrator (3.3) cost less than the launch adds. The no-input race of
four still ends `all_finished` at tick 4114 (60) and 8226 (120), as in 3.2; a snapshot of one racer is 448 bytes and
of four 1633 (version 5). Headless editor-binary numbers, one machine, not frame times and not an exported build.

### 8.9 `tools/dev/run_tests -- --long` (the final tree, one unfiltered long run)

Exit code 0; every `TEST_SUITE` line `failed=0`, the same three probe `ERROR:` blocks. The suites with long tests
and the closing lines, copied exactly:

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=22193
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=3412
TEST_SUITE res://tests/movement/test_free_run.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_free_run.gd msec=1953
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_run.gd msec=2826
TEST_SUITE res://tests/race/test_race_simulation.gd tests=15 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=5775
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=10148
...
TESTS_SLOWEST rank=1 msec=22193 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=10148 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=3 msec=5775 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=4 msec=5149 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=5 msec=3752 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=3441 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=3412 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=8 msec=2826 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=2457 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=2277 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=0 included=7
TESTS_DURATION run_msec=91104 since_engine_start_msec=91325
TESTS_INFO passed=816 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=101 tests=816 failed=0
```

The seven long tests (the second runs of the free run, the run on a course and the recorded scripts, every tick
of every perfect window of the course, 1,000 longer random speed sequences, the two long race checks of
`test_race_simulation.gd`) pass on the code of this task. The long run is not the default run and has no time
rule.
