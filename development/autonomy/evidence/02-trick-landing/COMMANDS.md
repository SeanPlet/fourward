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
