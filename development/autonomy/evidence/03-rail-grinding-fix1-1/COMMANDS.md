# Evidence of task 03-rail-grinding-fix1-1: commands and their outcomes

Repair of review finding REV-03-rail-grinding-1 (`missed-transfer-record-loses-id-at-rail-end`). Every command
was run from the repository root. Outcomes are copied from the tool output of the sessions (session 1: section 1
and the first row of section 3; session 2: sections 2 to 7; session 3: section 8, the last document edits and the
final runs). Section 9 maps the acceptance criteria to the checks.

## 1. The finding reproduced before the fix (session 1)

```
tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=development/autonomy/evidence/03-rail-grinding-fix1-1/repro_before.md
```

Exit 1. `REPRO_SUMMARY rows=20 as_the_rule=12 not_as_the_rule=8 errors=0`. The 8 rows (LANE_RIGHT 1.0 and 0.5
ticks before the end of rail A, at 60 and 120 ticks/s and 12 and 18 m/s): `route_transition` / `outside_window` of
-1 (key -1, group -1). Table: `repro_before.md`.

## 2. The fix

| File | Change |
|---|---|
| `scripts/movement/step_report.gd` | New field `missed_transfer_id: int = NONE` after `transfer_id`, reset in `clear()`; the comment of `transfer_id` no longer names the missed press |
| `scripts/movement/movement_integrator.gd` | `_press_transfer` writes the missed transfer into `report.missed_transfer_id` (it wrote `report.transfer_id`, which `_release_rail` overwrites when the racer leaves the rail later in the tick). `_release_rail` is unchanged |
| `scripts/flow/grind_judge.gd` | The `TRANSFER_MISSED` branch of `_judge_rail` records `report.missed_transfer_id` (it read `report.transfer_id`). The `GRIND_LOST` branch is unchanged: it still reads `report.transfer_id`, the transfer that the hit cut short |

No state byte changed: `StepReport` is not part of the simulation state. No pin was re-pinned.

## 3. The tests of the fix

`tests/race/test_rail_grinding.gd` gains two tests (11 before, 13 now):

- `test_a_missed_transfer_press_in_the_tick_of_the_rail_end_names_the_transfer`: through the race, on rail A, 1.5,
  1.0 and 0.5 ticks of travel before `Rails.A_END`, towards the transfer and away from it, at 60 and 120 ticks/s and
  12 and 18 m/s. Towards: exactly one record, the whole text compared
  (`<tick> route_transition / outside_window of 711, key 4398046693128, group 711, start <tick>, paid 0`); away: no
  record; the events of the tick; the snapshot equal to that of a twin that pressed nothing; the log holds the three
  records of 711 and nothing else.
- `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer` (with its helper
  `_check_hit_tick`): the other way off a rail in the tick of a press, `_lose_rail`, which the finding names as read
  only. No valid course makes a hit on a rail (`RaceCourse.problems` refuses a solid proxy in the clearance of a
  rail, so `RaceSimulation.setup` fails), so the test calls `MovementIntegrator.step_on_course` and
  `GrindJudge.after_movement` as `RaceSimulation.step` calls them, with the rails, the transfer and the network of
  the fixture course and a `HazardField` of one blocker across rail A at 70 m, minor and with the tag `major`, at
  both rates and both speeds, for LANE_RIGHT, LANE_LEFT and no press. It checks: the event bits (`GRIND_LOST |
  HIT_MINOR` or `HIT_MAJOR`, with `TRANSFER_MISSED` only for LANE_RIGHT); the report (`rail_id` 701, `transfer_id`
  -1, `missed_transfer_id` 711 or -1, the proxy); the records one by one as whole texts
  (`40 route_transition / outside_window of 711, key 4398046693128, group 711, start 40, paid 0` for LANE_RIGHT
  only, then `40 rail_grind / hit of 701, key 4398046690567, group 701, start 39, paid 0`), their number, and every
  record too many with its text; the one change of the judge (`grind_ended` of 701 with the tag `minor` or
  `major`); the racer off its rail; and the bytes of the motion, the grind and the FLOW equal to those of the racer
  that pressed nothing.

`tests/movement/test_collision_proxy.gd::test_a_step_report_starts_empty_and_clear_resets_every_field` names the
new field (a new report has `NONE`; `clear()` resets it; the list of all fields of the script is compared).

```
tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd
```

| When | Exit | Summary | Suite time |
|---|---|---|---|
| Session 1, with the fix and the first new test | 0 | `TESTS_SUMMARY suites=1 tests=12 failed=0` | 431 ms |
| Session 2, with the fix and both new tests (first form of the hit test) | 0 | `TESTS_SUMMARY suites=1 tests=13 failed=0` | 471 ms |
| Session 2, the hit test with its helper (final test code) | 0 | `TESTS_SUMMARY suites=1 tests=13 failed=0` | 453 ms |
| Session 2, after the last bite run was reverted (final code) | 0 | `TESTS_SUMMARY suites=1 tests=13 failed=0`, `TESTS_INFO passed=13 skipped=0 engine_warnings=0` | 453 ms |

## 4. Bite runs: the new tests fail on the code that they guard against (session 2)

Each bite run changed lines of `scripts/` that were marked `# MUTATION`, ran the command of section 3, and was
reverted. After the last one a search for `MUTATION` in `scripts/` and in `tests/` gives no match, and the last
row of section 3 and the full run of section 7 pass.

| Bite run | Code under test | Exit | Summary | What failed |
|---|---|---|---|---|
| A (12 tests, before the hit test existed) | The old code: `_press_transfer` writes `report.transfer_id`, the judge reads `report.transfer_id` | 1 | `tests=12 failed=1` | The rail-end test in 12 checks: the 8 rows 1.0 and 0.5 ticks before the end at 60/120 ticks/s and 12/18 m/s, e.g. `expected <["33 route_transition / outside_window of 711, key 4398046693128, group 711, start 33, paid 0"]> but got <["33 route_transition / outside_window of -1, key -1, group -1, start 33, paid 0"]>`, and the 4 log summaries (`expected <outside_window,outside_window,outside_window> but got <outside_window>`) |
| B (first form of the hit test) and B2 (final test code) | The same old code | 1 | `tests=13 failed=2` both times | The rail-end test as in A, and the hit test in all 8 rows (minor and major hit, both rates, both speeds). B2, e.g.: `record 0 of the tick, bits 2, a major hit, 120 ticks/s, 18.0 m/s: expected <40 route_transition / outside_window of 711, key 4398046693128, group 711, start 40, paid 0> but got <40 route_transition / outside_window of -1, key -1, group -1, start 40, paid 0>` and `the rail, the transfer, the missed transfer and the proxy of the report [...]: expected <[701, -1, 711, 9001]> but got <[701, -1, -1, 9001]>`: the hit path of the finding, reproduced by a test |
| C (first form) and C2 (final test code) | The fix that the finding warns against: the old two lines, and `_release_rail` writes `report.transfer_id` only when the grind is in a transfer | 1 | `tests=13 failed=1` both times | The rail-end test **passes**; only the hit test fails, in all 8 rows. C2, e.g.: `expected <[701, -1, 711, 9001]> but got <[701, 711, -1, 9001]>`, `the number of records of the tick, bits 2, a minor hit, 60 ticks/s, 12.0 m/s: expected <2> but got <3>` and `a record too many in the tick, bits 2, a minor hit, 60 ticks/s, 12.0 m/s: 40 route_transition / hit of 711, key 4398046693128, group 711, start -1, paid 0`: the judge takes the missed transfer for one that the hit cut short. So the hit test is what tells the fix with a field of its own from that one |

## 5. The reviewer's reproduction after the fix (session 2)

```
tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=development/autonomy/evidence/03-rail-grinding-fix1-1/repro_after.md
```

Exit 0. `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0 errors=0`. The 8 rows now read `route_transition`
/ `outside_window` of 711 (key 4398046693128, group 711); every row has "state equal to the twin: yes". Table:
`repro_after.md`.

## 6. The documents (session 2)

| Document | Change |
|---|---|
| `docs/ARCHITECTURE.md` | The `StepReport` block of section 4.14 gains `missed_transfer_id` (checked by `tests/architecture/test_interface_document.gd`); section 4.27: row C of the step table, the paragraph under it, the row `StepReport` of the changed classes; section 5, row "Movement and collision" |
| `docs/FLOW_SYSTEM.md` | Header paragraph of the repair; 20.1; 20.5 (new bullet: the record names its transfer in every tick); 20.11 (a row with both tests); 20.12 (the hit on a rail is driven by one test without a race) |
| `docs/TECHNICAL_PLAN.md` | TD-058 item 4 amended (with the rejected alternative), item 6, Status |
| `docs/TESTING_GUIDE.md` | Header note; the dated time note at the end of the time notes of section 1 (session 3 added the second default run and the long run to it); section 9.1 (`test_rail_grinding.gd`, 13 tests) |
| `docs/KNOWN_ISSUES.md` | Header paragraph; KI-075 item (1) and its next action; KI-066 in sections C and I; the row of the repair in section J (session 3 added the second default run and the long run to the four places that give the run time). No entry opened or closed |
| `docs/DEVELOPMENT_STATUS.md` | Session 3: the row of the repair in the Phase 03 task log, after the row of `03-rail-grinding`, which is not rewritten |

## 7. Checks on the final code (session 2)

| Command | Exit | Outcome |
|---|---|---|
| `tools/dev/import` | 0 | The three changed classes registered (`GrindJudge`, `MovementIntegrator`, `StepReport`); no error line |
| `tools/dev/run_tests -- --filter=tests/architecture/` | 0 | `TESTS_SUMMARY suites=3 tests=32 failed=0` (`test_interface_document.gd tests=6 failed=0`) |
| `tools/dev/run_tests -- --filter=tests/movement/` | 0 | `TESTS_SUMMARY suites=21 tests=178 failed=0` (`test_collision_proxy.gd tests=16 failed=0`) |
| `tools/dev/run_tests` (first full run) | 1 | `TESTS_DURATION run_msec=58707`, `TESTS_SUMMARY suites=132 tests=965 failed=1`: only `tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns` (lines 204, 219, 222, 227 and 251 of the first form of the hit test had 101 to 105 columns). Fixed by the helper `_check_hit_tick` |
| `tools/dev/run_tests -- --filter=tests/hygiene/` (after that fix) | 0 | `TESTS_SUMMARY suites=1 tests=7 failed=0` |
| `tools/dev/run_tests` (second full run, final code and tests, after bite runs B2 and C2 were reverted) | 0 | `TESTS_DURATION run_msec=58174 since_engine_start_msec=58392`, `TESTS_INFO passed=965 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=132 tests=965 failed=0`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17 included=0`; `test_rail_grinding.gd tests=13 failed=0` in 386 ms; `tests/hygiene/test_scripts.gd` 3470 ms. 1.8 s under the rule of 60 s |

The second full run came before the last document edits (`docs/TESTING_GUIDE.md` header and time note,
`docs/KNOWN_ISSUES.md`); no script changed after it.

## 8. Session 3 (2026-12-31): the state on disk checked, the final runs, the last document edits

No file under `scripts/`, `tests/` or `resources/` was edited in session 3: the tree of these runs is the tree that
session 2 left. Documents edited in session 3, after runs 8.2 to 8.5: `docs/DEVELOPMENT_STATUS.md` (the row of the
repair), `docs/TESTING_GUIDE.md` (the time note of section 1: the second default run and the long run),
`docs/KNOWN_ISSUES.md` (the same two runs in the four places that give the run time of the repair), this file and
the handover. No test reads one of them: the suites read `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md` and
`docs/FLOW_SYSTEM.md` only (a search for `res://docs/` over `tests/`), the hygiene suite reads scripts only, and
those three documents were not edited in session 3.

### 8.1 The state on disk before anything else

- Grep `MUTATION` over `scripts/` and over `tests/`: no match (no bite run is left in place).
- Grep `missed_transfer_id` over the `.gd` files: `scripts/movement/step_report.gd` lines 44 (the field) and 64
  (`clear()`), `scripts/movement/movement_integrator.gd` lines 797 (comment) and 809 (`_press_transfer` writes it),
  `scripts/flow/grind_judge.gd` line 199 (the `TRANSFER_MISSED` branch reads it),
  `tests/movement/test_collision_proxy.gd` lines 298 and 309, `tests/race/test_rail_grinding.gd` line 239.
  `_release_rail` (lines 786 to 791 of the integrator) still writes `report.transfer_id = grind.transfer_id`, and
  the `GRIND_LOST` branch of the judge (lines 232 to 242) still reads `report.transfer_id`: read in session 3.

### 8.2 `tools/dev/import`

Exit code 0, no error line. `update_scripts_classes` registered `GrindJudge` and `MovementIntegrator` again
(presumably their files were written last when bite run C2 of session 2 was reverted, after the last import of that
session; not checked); the output ends `[ DONE ] loading_editor_layout`.

### 8.3 `tools/dev/run_tests`: the default run on the final code and tests

Exit code 0. Every one of the 132 `TEST_SUITE` lines reads `failed=0 skipped=0`. The lines of the seven rail
suites and of the two other suites that the repair touches, and the last lines of the output, as printed:

```
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_interface_document.gd msec=107
TEST_SUITE res://tests/data/test_rail_defaults.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_rail_defaults.gd msec=118
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_collision_proxy.gd msec=9
TEST_SUITE res://tests/movement/test_rail_field.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_rail_field.gd msec=1
TEST_SUITE res://tests/race/test_rail_entry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_entry.gd msec=70
TEST_SUITE res://tests/race/test_rail_grinding.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_grinding.gd msec=354
TEST_SUITE res://tests/race/test_rail_rewards.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_rewards.gd msec=154
TEST_SUITE res://tests/race/test_rail_snapshots.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_snapshots.gd msec=184
TEST_SUITE res://tests/race/test_rail_validation.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_rail_validation.gd msec=12
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5629 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4306 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3453 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2306 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2014 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=1925 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1844 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1401 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1333 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1305 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=57949 since_engine_start_msec=58167
TESTS_INFO passed=965 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=132 tests=965 failed=0
```

`run_msec` **57949 ms**, 2051 ms below the rule of 60 s (58174 ms in the run of section 7 on the same code and
tests; 58373 ms in the final run of task `03-rail-grinding`, the tree that the repair started from, with 963
tests). The suites that pin a race printed `failed=0` as well, each with the number of tests that section 8.4 of
`development/autonomy/evidence/03-rail-grinding/COMMANDS.md` gives for the final run of that task:
`test_recorded_scripts.gd` (10 tests, the 14 Phase 01 scripts with their finish ticks and fractions),
`test_skilled_vs_safe.gd` (5), `test_recovery_with_flow.gd` (3), `test_race_determinism.gd` (5),
`test_scripted_race_runs.gd` (4), `test_free_run.gd` (5) and `test_hazard_run.gd` (7, the `MotionState` pins),
`test_flow_state.gd` (9), `test_route_snapshots.gd` (3), `test_race_events.gd` (6); and
`test_motion_state_bytes.gd` (14 tests, `failed=0`). No pin was edited by the repair. The three `ERROR:` blocks of
the output are the ones that two tests raise on purpose (`test_scripted_race_runs.gd`, the error log test;
`test_racer_visual.gd`, the missing model); `engine_warnings=0`.

### 8.4 `tools/dev/run_tests -- --long`: the long run on the final code and tests

Run because the repair changed two scripts of the simulation (`docs/TESTING_GUIDE.md` section 1: a task that changes
the simulation also runs the long run on its final tree). Exit code 0. Every one of the 132 `TEST_SUITE` lines
reads `failed=0 skipped=0`; `test_rail_grinding.gd tests=13 failed=0` in 357 ms. The last lines, as printed:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=14289 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=10315 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=8850 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4595 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=4515 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4278 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=7 msec=4164 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3613 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=9 msec=3505 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=3159 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=0 included=17
TESTS_DURATION run_msec=100758 since_engine_start_msec=100972
TESTS_INFO passed=982 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=132 tests=982 failed=0
```

982 tests: the 980 of the long run of task `03-rail-grinding` and the two new ones. It is the only long run of the
repair.

### 8.5 The reviewer's reproduction once more, on the tree of 8.3

```
tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=development/autonomy/evidence/03-rail-grinding-fix1-1/repro_after.md
```

Exit code 0. `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0 errors=0`. The file `repro_after.md` of this
folder is the output of this run; its 20 rows are those of the run of section 5: the 8 rows 1.0 and 0.5 ticks
before the end of rail A read `route_transition` / `outside_window` of 711 (key 4398046693128, group 711), the 4
rows with LANE_LEFT read no record, and every row reads "state equal to the twin: yes".

### 8.6 `tools/dev/import` and `tools/dev/run_tests` once more, after the first document edits of session 3

After the row of `docs/DEVELOPMENT_STATUS.md` and the first form of the notes in `docs/TESTING_GUIDE.md` and
`docs/KNOWN_ISSUES.md` (they named the runs of sections 7 and 8.3). Import: exit code 0, no error line, no class
registered again. Default run: exit code 0, every one of the 132 `TEST_SUITE` lines reads `failed=0 skipped=0`;
`test_rail_grinding.gd tests=13 failed=0` in 377 ms. The last lines, as printed:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5916 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4232 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3439 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2244 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2130 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2011 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=1982 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1376 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1361 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1348 suite=res://tests/capture/test_camera_capture.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=58820 since_engine_start_msec=59038
TESTS_INFO passed=965 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=132 tests=965 failed=0
```

`run_msec` **58820 ms**, 1180 ms below the rule of 60 s: the slowest of the three default runs on the final code
and tests (58174 in section 7, 57949 in 8.3, 58820 here; 871 ms between the fastest and the slowest, with no
script, test or resource changed between them). Because it is the least favourable of the three, the documents
were then changed to name all three (`docs/DEVELOPMENT_STATUS.md`, the row; `docs/TESTING_GUIDE.md`, the time note;
`docs/KNOWN_ISSUES.md`, the four places of KI-066). No default run was made after that edit: each one is another
sample of the time, and no test reads one of the three documents; the runs of 8.7 came after it.

### 8.7 The runs after the last edit of a document under `docs/`

| Command | Exit | Outcome |
|---|---|---|
| `tools/dev/import` | 0 | No error line; no class registered again; the output ends `[ DONE ] loading_editor_layout` |
| `tools/dev/run_tests -- --filter=tests/architecture/` | 0 | `TESTS_INFO passed=32 skipped=0 engine_warnings=0 filter=tests/architecture/`, `TESTS_SUMMARY suites=3 tests=32 failed=0` (`test_interface_document.gd tests=6 failed=0`: the `StepReport` block of `docs/ARCHITECTURE.md` against the script) |
| `tools/dev/run_tests -- --filter=tests/data/` | 0 | `TESTS_INFO passed=57 skipped=0 engine_warnings=0 filter=tests/data/`, `TESTS_SUMMARY suites=8 tests=57 failed=0` (`test_rail_defaults.gd tests=6 failed=0`: every rail tunable against its table and `docs/TECHNICAL_PLAN.md`) |

The supervisor's own run of `tools/dev/import` and `tools/dev/run_tests` after the session is the authoritative one.

## 9. The acceptance criteria against the checks

The repair changed no rule: criteria 1 to 6 are those of task `03-rail-grinding`, and the suites that proved them
there all pass in the runs of sections 7, 8.3, 8.4 and 8.6. Criterion 7 is the repair.

| # | Criterion | Where it is checked | Result |
|---|---|---|---|
| 1 | Rail entry at 12 and 18 m/s and both tick rates, at the boundary of every tolerance (s, lateral, height, entry speed) | `tests/race/test_rail_entry.gd` (9 tests: just inside and just outside each end of the volume, the lateral tolerance, the height band and the minimum entry speed; a jump on to the rail; no snap rising, sliding, stumbling or moving away), `tests/movement/test_rail_field.gd` (5) | pass: `failed=0` in every run |
| 2 | A lane input outside a transfer changes nothing; a transfer inside its window and not outside; the grind hop; one action per press in the order hop, landing window, trick window | `tests/race/test_rail_grinding.gd`: `test_a_lane_input_on_a_rail_outside_a_transfer_changes_nothing`, `test_a_transfer_starts_only_inside_its_window`, `test_a_transfer_ends_on_the_adjacent_rail_and_a_second_press_is_dropped`, `test_the_grind_hop_leaves_the_rail_in_the_air_and_its_landing_is_a_clean_exit`, `test_one_press_is_one_action_in_the_order_hop_then_landing_then_trick_window` | pass |
| 3 | Exit at the end, by a hop and by a fall; the fall recovers at a validated anchor; gates on a rail count in order; no gate skipped and no paid id re-opened after respawn, restore and replay (C3) | `tests/race/test_rail_grinding.gd`: `test_the_end_on_the_ground_pays_at_once_and_the_end_above_it_at_the_landing`, `test_a_fall_after_a_hop_recovers_at_the_anchor_behind_it_and_pays_nothing`, `test_a_gate_crossed_on_a_rail_or_in_a_hop_counts`, `test_the_line_over_both_rails_counts_every_gate_in_order_to_the_finish`; `tests/race/test_rail_rewards.gd::test_a_paid_id_stays_paid_after_a_respawn_and_after_a_restore`; `tests/race/test_rail_snapshots.gd` (6 tests, with `test_a_replay_and_a_restore_inside_a_grind_a_transfer_and_a_hop_go_on_alike`) | pass |
| 4 | Rewards: 10 once per rail after completion or a clean exit, nothing after a fall; 20 once per transition inside its condition; caps, ledger and combo; a reason for every outcome | `tests/race/test_rail_rewards.gd` (10 tests); for the reason of a missed press in every tick, the two new tests of section 3 | pass |
| 5 | The data suite of the new tunables; the regression anchor (finish ticks and fractions of the 14 Phase 01 scripts and the two Phase 02 scripts; `MotionState` pins); every re-pin listed | `tests/data/test_rail_defaults.gd` (6 tests); `tests/race/test_recorded_scripts.gd`, `tests/flow/test_skilled_vs_safe.gd`, `tests/movement/test_free_run.gd`, `tests/movement/test_hazard_run.gd`, `tests/movement/test_motion_state_bytes.gd`. The repair re-pinned nothing: `StepReport` is no state, and no pin of a test was edited (the re-pins of task `03-rail-grinding` are listed in `docs/TESTING_GUIDE.md` section 9.3) | pass |
| 6 | `docs/FLOW_SYSTEM.md` as built and KI-072 closed; import and tests exit 0 with `failed=0`; `run_msec` under 60 s | `docs/FLOW_SYSTEM.md` sections 20.1, 20.5, 20.11 and 20.12 (the repair), section 13 and the header (KI-072, closed by task `03-rail-grinding`; not touched by the repair); sections 7, 8.2, 8.3, 8.6 and 8.7 | pass: `run_msec` 58174, 57949 and 58820, each under 60000 |
| 7 | The listed defect is fixed with fresh evidence | Sections 1 to 5 and 8.5: the reproduction of the reviewer before (8 of 20 rows not as the rule) and after (20 of 20 as the rule); the two new tests, which fail on the old code and of which the hit test fails on the fix that the finding warns against | pass |

Not verified by the repair: a hit on a rail inside a race (no valid course has one; KI-075 item (1)); the time of
the default run on another PC or under another load.
