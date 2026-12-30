# Commands and outputs: task 03-rail-grinding

Every command was run from the repository root. Outputs are copied from the tool results; nothing is
reconstructed. What was not run is said so.

## 1. Session 1 (2026-12-30): reading and design, no code changed

Tree: HEAD `9935af8` on `dev/fourward-autonomy`, no file of `scripts/`, `tests/`, `resources/` or `docs/` changed.

### 1.1 `tools/dev/import`

Exit code 0. Output (colour codes removed):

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

### 1.2 Not run in session 1

- `tools/dev/run_tests` was **not run**: the `run_msec` before the task is not measured yet. It is the first
  action of session 2, before any code change (the last figure of task `03-route-graph` on this tree's code was
  55569 ms, 125 suites, 911 tests, failed=0; that is its evidence, not a measurement of this task).
- No rail code exists yet, so no acceptance criterion of the task is met or checked.

### 1.3 Other commands of session 1

`wc -l` over scripts, tests and documents and `ls` of the test folders, to plan the reading. One `wc` call
named a file that does not exist (`tests/hygiene/test_repository_hygiene.gd`; the suite is
`tests/hygiene/test_scripts.gd`) and exited 1 for that reason; nothing else failed.

## 2. Session 2 (2026-12-30): the code of the rails, half written; returned partial at 75 % context

### 2.1 `tools/dev/run_tests` on the unchanged tree (HEAD `9935af8`): `run_msec` BEFORE the task

Exit code 0. The last lines of the output:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5566 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4133 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2966 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=55897 since_engine_start_msec=56115
TESTS_INFO passed=911 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=125 tests=911 failed=0
```

`run_msec` before the task: **55897 ms** (125 suites, 911 tests, failed=0).

### 2.2 `tools/dev/import` after the four new movement classes and the integrator (Steps A and B)

Exit code 0, no error line. It registered `GrindRail`, `GrindState`, `MotionState`, `MovementIntegrator`,
`RailField`, `RailTransfer`, `StepReport`.

### 2.3 `tools/dev/run_tests -- --filter=tests/movement/` after Step B, first run

Exit code 1: `TESTS_SUMMARY suites=20 tests=173 failed=1`. The one failure:

```
TEST_FAIL_MORE res://tests/movement/test_collision_proxy.gd::test_a_step_report_starts_empty_and_clear_resets_every_field -- fields that the test left at their first value: expected <[]> (PackedStringArray) but got <["rail_id", "transfer_id", "airborne"]> (PackedStringArray)
```

That test holds the field list of `StepReport`; the three new fields were added to it afterwards (and the pin
`MotionState.Mode.GRINDING == 4` to tests/movement/test_motion_state_bytes.gd). `test_free_run.gd` (5 tests) and
`test_hazard_run.gd` (7 tests) passed in this run: the `MotionState` pins hold with the changed integrator.

### 2.4 `tools/dev/import` after the part of Step C that is written (last code change of session 2)

Exit code 0, no error line. It registered `FlowChange`, `FlowConfig`, `GrindJudge`, `SkillActionValidator`,
`GrindState`, `RouteConnector`, `RacerState`, `RaceCourse`, `RaceEvents`, `RaceSetup`, `RaceSimulation`.

### 2.5 `tools/dev/run_tests -- --filter=tests/movement/` after 2.4 (last test run of session 2)

Exit code 0. The last lines:

```
TESTS_DURATION run_msec=18678 since_engine_start_msec=18880
TESTS_INFO passed=173 skipped=0 engine_warnings=0 filter=tests/movement/
TESTS_SUMMARY suites=20 tests=173 failed=0
```

### 2.6 Not run in session 2

- **The full `tools/dev/run_tests` was NOT run after any code change.** It is expected to FAIL now: the layout of
  the snapshot changed (`RacerState.grind`, `SNAPSHOT_VERSION` 7), so every race hash pin and the sizes of
  tests/flow/test_flow_state.gd differ; `RaceEvents.ORDER` has three more types; ARCH section 4 is not updated;
  resources/maps/greybox_course.tres does not write the two new exports of `RaceCourse`. None of that is
  re-pinned or fixed yet.
- No new suite exists yet, so no acceptance criterion of the task is met or checked. The hygiene suite was not
  run on the new files. One scripted edit (a `python` heredoc through Bash) was denied by the permission rules;
  the same edits were then made with the Edit tool.

## 3. Session 3 (2026-12-30): the validator, the launch judge and the race wired; the re-pin; the fixture

The file of that session, kept beside this one as it was written: `session3_commands.md`. Its table:

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/import` (after the validator, `LaunchJudge`, `RaceSimulation`, greybox .tres edits) | 0 | no error line; registered LaunchJudge, SkillActionValidator, RaceSimulation |
| 2 | `tools/dev/run_tests` | 1 | output cut by the tool; failing lines: pins, sizes, version, catalogue, interface document only |
| 3 | `tools/dev/run_tests -- --filter=tests/architecture/` | 1 | `TESTS_SUMMARY suites=3 tests=32 failed=1` (test_interface_document.gd: ARCH blocks not yet updated) |
| 4 | `tools/dev/run_tests -- --filter=tests/flow/` | 1 | `suites=19 tests=92 failed=4` (sizes 395/456/1665 -> 451/512/1889, version 6 -> 7, 10 hash pins) |
| 5 | `tools/dev/run_tests -- --filter=tests/race/` | 1 | `suites=13 tests=105 failed=9` (hash pins, version, catalogue of 23 types) |
| 6 | `tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts.gd` | 1 | `suites=1 tests=10 failed=4`: the 28 hash pins, no finish tick or fraction (repin_first_run.txt) |
| 7 | `tools/dev/run_tests` (after the re-pins) | 1 | tests/app, tests/data, tests/flow green in the visible output; still failing: test_interface_document.gd, and hygiene (two lines over 100 columns) |
| 8 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 1 | `suites=1 tests=7 failed=1`: rail_transfer.gd:5 (101 columns), race_simulation.gd:401 (105 columns); both fixed afterwards, NOT re-run |
| 9 | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 0 | `TEST_SUITE ... tests=4 failed=0`, `TEST_SUITE_TIME msec=21`, `TESTS_SUMMARY suites=1 tests=4 failed=0` |
| 10 | `tools/dev/run_tests -- --filter=tests/race/test_rail_entry.gd` | 0 | `TEST_SUITE ... tests=2 failed=0`, `TEST_SUITE_TIME msec=77`, `TESTS_SUMMARY suites=1 tests=2 failed=0` |

Runs 2 to 6 are the first runs on the layout of version 7: every failing line of them is a pin that the layout
changed on purpose. `repin_first_run.txt` of this folder holds those lines as printed ("expected old but got new"):
44 hash values in five suites, the sizes and the version of `tests/flow/test_flow_state.gd`, the version of
`tests/race/test_route_snapshots.gd` and the catalogue of `tests/race/test_race_events.gd`. No finish tick, no
finish fraction and no `MotionState` pin is among them. The table of old and new values is in
`docs/TESTING_GUIDE.md` section 9.3.

## 4. Session 4 (2026-12-30): the rail suites of the race

The file of that session: `session4_commands.md` (its last section says what its green runs show). Its table:

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/import` (tree of session 3) | 0 | no error line; registered `RailTransfer`, `RaceSimulation` |
| 2 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 1 | `suites=1 tests=7 failed=1`: `scripts/race/race_simulation.gd:403 has 101 columns` (a doc comment of `restore`; re-wrapped afterwards) |
| 3 | `tools/dev/run_tests -- --filter=tests/race/test_rail_entry.gd` | 0 | `tests=9 failed=0`, `TEST_SUITE_TIME msec=166` |
| 4 | `tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd` | 1 | `tests=11 failed=2`: two expected event lists of the TEST lacked the `flow_granted` and `combo_changed` events of the payment tick (the behaviour was right; the lists were completed) |
| 5 | same command after that correction | 0 | `tests=11 failed=0`, `TEST_SUITE_TIME msec=398` |
| 6 | `tools/dev/run_tests -- --filter=tests/race/test_rail_rewards.gd` | 0 | `tests=9 failed=0`, `TEST_SUITE_TIME msec=193` |
| 7 | `tools/dev/run_tests -- --filter=tests/race/test_rail_validation.gd` | 1 | `tests=5 failed=2`: two wrong cases of the TEST (gaps written without an anchor behind them: "the gap 11 has no recovery anchor at or behind it"; a transfer from lane 1 to lane 0 is adjacent, so only "its window must lie on both rails" was named) |
| 8 | same command after the two cases were corrected | 0 | `tests=5 failed=0`, `TEST_SUITE_TIME msec=54` |
| 9 | `tools/dev/run_tests -- --filter=tests/race/test_rail_snapshots.gd` | 1 | `tests=6 failed=3`: faults of the TEST file (a typed constant of nested array literals did not hold `PackedInt64Array` values; its helper read mode 0, `GROUNDED`, as "unchanged"); the replay and restore test passed in this run |
| 10 | same command after the test file was corrected | 0 | `tests=6 failed=0`, `TEST_SUITE_TIME msec=261` |
| 11 | `tools/dev/run_tests -- --filter=tests/race/` (after the reorder of the three event types and with all five rail suites) | 0 | `TESTS_DURATION run_msec=22986`, `TESTS_INFO passed=145 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=18 tests=145 failed=0`; rail suites: entry 155 ms, grinding 395 ms, rewards 182 ms, snapshots 246 ms, validation 46 ms; `test_race_events.gd` tests=6 failed=0; `test_recorded_scripts.gd` tests=10 failed=0; `test_race_determinism.gd` tests=5 failed=0 |
| 12 | `tools/dev/run_tests -- --filter=tests/hygiene/` (last command of the session) | 1 | `suites=1 tests=7 failed=1`: 11 lines over 100 columns in the new test files, fixed in session 5 (section 5, runs 1 and 2) |

## 5. Session 5 (2026-12-30): the data suite, the tool, TD-058, the blocks of the architecture document

The file of that session: `session5_commands.md`. Its table:

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/import` (after the 11 long lines of the rail suites were broken; one test renamed to `test_the_set_up_refuses_a_window_of_zero_ticks_and_a_transfer_that_ends_off_a_rail`) | 0 | no error line; registered `FlowChange`, `RaceEvents`, `RaceSimulation` |
| 2 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 0 | `TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0`, `TEST_SUITE_TIME ... msec=3770`, `TESTS_SUMMARY suites=1 tests=7 failed=0` |
| 3 | `tools/dev/run_tests -- --filter=tests/architecture/test_interface_document.gd` (docs/ARCHITECTURE.md not yet updated) | 1 | `TESTS_SUMMARY suites=1 tests=6 failed=1`: the differences of RacerState, RaceSimulation, MotionState, MovementIntegrator, StepReport, RaceEvents, RaceCourse, FlowConfig, FlowChange, SkillActionValidator, RouteConnector (the middle of the output was cut by the tool) |
| 4 | `tools/dev/run_tests -- --filter=tests/data/test_rail_defaults.gd` (new suite) | 0 | `tests=6 failed=0`, `TEST_SUITE_TIME ... msec=108`, `TESTS_SUMMARY suites=1 tests=6 failed=0` |
| 5 | `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md` (new tool) | 0 | `RAIL_WINDOWS_SUMMARY rows=12 holds=12` (run again on the final tree in section 8.5: the same 12 rows) |
| 6 | `tools/dev/run_tests -- --filter=tests/data/test_rail_defaults.gd` (after the check "the press window of a rail entry is at least the trick window" was added) | 0 | `tests=6 failed=0`, `TEST_SUITE_TIME ... msec=126`, `TESTS_INFO passed=6 skipped=0 engine_warnings=0` |
| 7 | `tools/dev/run_tests -- --filter=tests/architecture/test_interface_document.gd` (after the blocks of RacerState, RaceSimulation, MotionState, MovementIntegrator, StepReport and RouteConnector) | 1 | `tests=6 failed=1`: RaceEvents (3 constants, `ORDER`, `FLOW_TYPES`), RaceCourse (1 constant, 2 exports, 2 functions), FlowConfig (2 exports), FlowChange (`enum Kind`), SkillActionValidator (4 constants, `_init`, 9 functions) |
| 8 | same command after those five blocks | 0 | `TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0`, `TEST_SUITE_TIME ... msec=101`, `TESTS_SUMMARY suites=1 tests=6 failed=0` |

## 6. Session 6 (2026-12-30): section 4.27 of the architecture document; the first two green full runs

**Session 6 wrote no command file.** The lines of this section are the notes that session 6 wrote into the
handover of the task (`development/autonomy/handovers/03-rail-grinding.md`, block "SESSION 6 PROGRESS") as it
ran; they are not copies of tool output made by the session that wrote this file, and they are marked so.

| # | Command | Exit | Outcome (as noted by session 6) |
|---|---------|------|---------|
| 1 | `tools/dev/import` | 0 | no error line |
| 2 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 1 | three lines of 101 columns in `tests/race/rail_windows_tool.gd` (121, 123, 136), re-wrapped without a change of the text |
| 3 | the same command after that | 0 | `tests=7 failed=0` |
| 4 | `tools/dev/run_tests -- --filter=tests/race/` | 0 | `suites=18 tests=145 failed=0`, `run_msec=23394` |
| 5 | `tools/dev/run_tests -- --filter=tests/architecture/` (after section 4.27 and the five names in `IMPLEMENTED`) | 0 | `suites=3 tests=32 failed=0` |
| 6 | `tools/dev/run_tests` | 0 | `TESTS_SUMMARY suites=132 tests=961 failed=0`, `engine_warnings=0`, **`run_msec=58278`** |
| 7 | `tools/dev/run_tests` (a second process, to confirm the re-pinned values) | 0 | `TESTS_SUMMARY suites=132 tests=961 failed=0`, `engine_warnings=0`, **`run_msec=58145`** |

Suite times noted from runs 6 and 7: `test_rail_defaults` 118 and 124 ms, `test_rail_field` 1, `test_rail_entry`
66 and 74, `test_rail_grinding` 341 and 323, `test_rail_rewards` 128 and 134, `test_rail_snapshots` 177 and 191,
`test_rail_validation` 14; the hygiene suite 3448 and 3429 ms (2966 ms before the task, section 2.1).

Session 6 then began its bite runs and ended inside one: it left one changed line in
`scripts/flow/grind_judge.gd`. Session 7 found and reverted it (section 7). Runs 6 and 7 of this section were
made before that line was changed; the final runs of the task are those of section 8.

## 7. Session 7 (2026-12-30): the mutation found and reverted, the bite runs, two more tests, the documents

The file of that session: `session7_commands.md` (every bite run with its first failing check as printed). In
short:

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/run_tests -- --filter=tests/race/test_rail` (after the line of `GrindJudge._close_open` was reverted to `_record_rail(...)`) | 0 | `TESTS_SUMMARY suites=5 tests=40 failed=0`, `engine_warnings=0`, `run_msec=8288` |
| 2 | Bite run 1, `RailField.entry`: the s tolerance `>` to `>=`; `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 1 | `tests=4 failed=1` (`s at the bound 30.0: expected <0> (int) but got <-1> (int)`) |
| 3 | Bite run 2, `RailField.transfer`: `<` to `<=` at the end of the window; the same filter, then `-- --filter=tests/race/test_rail_grinding.gd` | 1, 1 | `tests=4 failed=1`; `tests=11 failed=1` (`transfer_started with the tag right, press at 55.4000000000 m`) |
| 4 | Bite run 3, `GrindJudge._judge_crossing`: `>=` to `>` on the window; `-- --filter=tests/race/test_rail_rewards.gd` | 1 | `tests=9 failed=1` (`outside_window: no bonus`) |
| 5 | Bite run 4, `RaceSimulation.step`: the test of the mode `GRINDING` before the launch windows replaced by `true`; `-- --filter=tests/race/test_rail_grinding.gd` | 1 | `tests=11 failed=1` (`press 1 is the grind hop`) |
| 6 | Bite run 5, `GrindJudge._close_open`: pay an undecided exit that a fall or the finish closes; `-- --filter=tests/race/test_rail_rewards.gd` | 1 | `tests=9 failed=3` (`expected <fell,granted> (String) but got <granted,duplicate> (String)`) |
| 7 | Grep `MUTATION` over `scripts/`, `tests/`, `resources/` after the last revert | - | no match |
| 8 | `tools/dev/run_tests -- --filter=tests/race/test_rail` | 0 | `TESTS_SUMMARY suites=5 tests=40 failed=0`, `engine_warnings=0`, `run_msec=8207` |
| 9 | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 0 | `TESTS_SUMMARY suites=1 tests=4 failed=0`, `engine_warnings=0`, `run_msec=7365` |
| 10 | `tools/dev/run_tests -- --filter=tests/race/test_rail_rewards.gd` (with the new test `test_a_hop_during_a_transfer_pays_the_rail_at_its_landing_and_not_the_transfer`) | 0 | `tests=10 failed=0`, `msec=222` |
| 11 | Bite run 6, `GrindJudge._judge_rail`: the hop inside a transfer pays the transfer; the same filter | 1 | `tests=10 failed=1` (`expected <not_cleared,granted> (String) but got <granted,duplicate> (String)`) |
| 12 | the same filter after the revert (grep `MUTATION`: no match) | 0 | `TESTS_SUMMARY suites=1 tests=10 failed=0`, `msec=216`, `run_msec=7617` |
| 13 | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` (with the new test `test_a_rail_of_a_branch_lies_on_a_lane_of_its_route_and_takes_a_racer_of_that_route`) | 0 | `tests=5 failed=0`, `msec=24`, `run_msec=7385` |
| 14 | `tools/dev/import` (last command of the session) | 0 | no error line |

Not run in session 7: the hygiene suite and the full run after the two new tests. Both are in section 8.

## 8. Session 8 (2026-12-30): the final runs

No file under `scripts/`, `tests/` or `resources/` was edited in session 8: the tree of these runs is the tree
that session 7 left, and the tree that the task hands over. Documents edited in session 8, after run 8.4:
`docs/KNOWN_ISSUES.md` (the run times in KI-066, the head paragraph and the row of section J),
`docs/TESTING_GUIDE.md` (the head note, the time note of section 1, the header note of section 9),
`docs/DEVELOPMENT_STATUS.md` (the row of the task), this file and the handover. No test reads one of them: the
suites read `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md` and `docs/FLOW_SYSTEM.md` only (a search for
`res://docs/` over `tests/`), and those three were not edited in session 8.

### 8.1 Search for a mutation left behind

Grep `MUTATION` over `scripts/`, `tests/` and `resources/`: no match.

### 8.2 `tools/dev/import`

Exit code 0, no error line (the output is the two blocks of section 1.1, ending `[ DONE ] loading_editor_layout`).
Run again as the last command of the session, after the last edit of a document under `docs/`: exit code 0, the
same output.

### 8.3 `tools/dev/run_tests -- --filter=tests/hygiene/`

Exit code 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=3851
TESTS_SLOWEST rank=1 msec=3851 suite=res://tests/hygiene/test_scripts.gd
TESTS_DURATION run_msec=8858 since_engine_start_msec=9059
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene/
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 8.4 `tools/dev/run_tests`: the final default run, `run_msec` AFTER the task

Exit code 0. Every one of the 132 `TEST_SUITE` lines reads `failed=0 skipped=0`. The lines of the seven rail
suites and the last lines of the output, as printed:

```
TEST_SUITE res://tests/data/test_rail_defaults.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_rail_defaults.gd msec=129
TEST_SUITE res://tests/movement/test_rail_field.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_rail_field.gd msec=1
TEST_SUITE res://tests/race/test_rail_entry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_entry.gd msec=69
TEST_SUITE res://tests/race/test_rail_grinding.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_grinding.gd msec=317
TEST_SUITE res://tests/race/test_rail_rewards.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_rewards.gd msec=145
TEST_SUITE res://tests/race/test_rail_snapshots.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_snapshots.gd msec=191
TEST_SUITE res://tests/race/test_rail_validation.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_validation.gd msec=13
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5592 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4289 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3455 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2333 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2067 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=1985 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=1941 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1366 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=9 msec=1338 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1300 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=58373 since_engine_start_msec=58594
TESTS_INFO passed=963 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=132 tests=963 failed=0
```

`run_msec` after the task: **58373 ms** (132 suites, 963 tests, failed=0), 1627 ms below the rule of 60 s; before
the task 55897 ms (section 2.1). The seven rail suites take 129 + 1 + 69 + 317 + 145 + 191 + 13 = 865 ms of it;
the hygiene suite 3455 ms against 2966 ms before the task. The other suites that pin a race printed `failed=0` as
well: `test_recorded_scripts.gd` (10 tests, the 14 Phase 01 scripts with their finish ticks and fractions),
`test_skilled_vs_safe.gd` (5), `test_recovery_with_flow.gd` (3), `test_race_determinism.gd` (5),
`test_scripted_race_runs.gd` (4), `test_free_run.gd` (5) and `test_hazard_run.gd` (7, the `MotionState` pins),
`test_flow_state.gd` (9), `test_route_snapshots.gd` (3), `test_race_events.gd` (6). The three `ERROR:` blocks of
the output are the ones that two tests raise on purpose (`test_scripted_race_runs.gd`, the error log test;
`test_racer_visual.gd`, the missing model), as before the task; `engine_warnings=0`.

### 8.5 The rail windows tool on the final tree

`tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md`

Exit code 0:

```
RAIL_WINDOWS_SUMMARY rows=12 holds=12
```

The file `RAIL_WINDOWS.md` of this folder is the output of this run. Its 12 table rows are the rows of the run
of session 5 (section 5, run 5), value for value: 25, 18, 51 and 38 take-off ticks of a rail entry (the least
over every phase 25, 18, 51 and 37), 27, 18, 54 and 36 press ticks of the transfer, 18, 18, 36 and 36 paid
take-off ticks of the technical connector, for 60 ticks per second at 12 and 18 m/s and 120 at 12 and 18 m/s.

### 8.6 `tools/dev/run_tests -- --long`: the long run on the final tree

Exit code 0. Every `TEST_SUITE` line reads `failed=0 skipped=0`. The last lines, as printed:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=14074 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=10371 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=8949 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4554 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=4504 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4301 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=7 msec=4169 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3600 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=9 msec=3446 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=3038 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=0 included=17
TESTS_DURATION run_msec=100138 since_engine_start_msec=100357
TESTS_INFO passed=980 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=132 tests=980 failed=0
```

It is the only long run of the task: no earlier session had run the 17 tests that the default run holds back.
They passed on the layout of version 7 at their first run, so no pin had to change beyond the ones that
`docs/TESTING_GUIDE.md` section 9.3 lists.

### 8.7 The suites that read a document, after the last edit of a document under `docs/`

`tools/dev/run_tests -- --filter=tests/data/`: exit code 0.

```
TEST_SUITE res://tests/data/test_rail_defaults.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_rail_defaults.gd msec=121
TESTS_DURATION run_msec=7738 since_engine_start_msec=7943
TESTS_INFO passed=57 skipped=0 engine_warnings=0 filter=tests/data/
TESTS_SUMMARY suites=8 tests=57 failed=0
```

`tools/dev/run_tests -- --filter=tests/architecture/`: exit code 0.

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=8402 since_engine_start_msec=8603
TESTS_INFO passed=32 skipped=0 engine_warnings=0 filter=tests/architecture/
TESTS_SUMMARY suites=3 tests=32 failed=0
```

### 8.8 Other commands of session 8

`git status --short` (read only): 13 changed and 5 new scripts under `scripts/movement`, `scripts/flow` and
`scripts/race`, 2 changed data files (`resources/flow/flow_config.tres`, `resources/maps/greybox_course.tres`), 13
changed and 9 new files under `tests/` (seven suites, `rail_kit.gd`, `rail_windows_tool.gd`), the documents, this
folder and the handover; the three ledger files of the supervisor are its own.

### 8.9 Not run, not verified

- A default run after the last edit of this file and of the handover was not made by the task: no suite reads
  either. The supervisor's own `tools/dev/import` and `tools/dev/run_tests` after the session are the
  authoritative check.
- The spread of `run_msec` between runs of this tree was not measured (three default runs of the final code:
  58278, 58145 and 58373 ms; the first two before the last two tests). 1.6 s are left below 60 s.
- Nothing of the rails was looked at or listened to: no scene, no drawing and no cue exists for them yet (KI-075).
- After the runs of 8.7, `scripts/flow/grind_judge.gd` and the rail part of
  `scripts/movement/movement_integrator.gd` were read once more: no defect found. One question stayed
  unchecked when the supervisor's checkpoint ended the reading: a snap ends a lane change of the ground in its
  last quarter without `LANE_CHANGE_COMPLETED`, and no suite enters a rail with E held, so the Powerstep skid of
  such a lane change on a rail is unverified. One sentence says so in the row of KI-075 of
  `docs/KNOWN_ISSUES.md`; it is the one edit of a document under `docs/` after the runs of 8.7 (no suite reads
  that file), and `tools/dev/import` was run once more after it: exit code 0, no error line.
