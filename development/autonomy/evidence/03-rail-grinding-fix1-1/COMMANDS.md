# Evidence of task 03-rail-grinding-fix1-1: commands and their outcomes

Repair of review finding REV-03-rail-grinding-1 (`missed-transfer-record-loses-id-at-rail-end`). Every command
was run from the repository root. Outcomes are copied from the tool output of the sessions (session 1: section 1
and the first row of section 3; session 2: everything else). Section 8 lists what a later session still has to run.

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
| `docs/TESTING_GUIDE.md` | Header note; the dated time note at the end of the time notes of section 1; section 9.1 (`test_rail_grinding.gd`, 13 tests) |
| `docs/KNOWN_ISSUES.md` | Header paragraph; KI-075 item (1) and its next action; KI-066 in sections C and I; the row of the repair in section J. No entry opened or closed |
| `docs/DEVELOPMENT_STATUS.md` | NOT YET: the row of the repair in the Phase 03 task log (section 8) |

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

## 8. Not yet run or written (session 2 ended on a supervisor wrap-up)

- The row of the repair in the Phase 03 task log of `docs/DEVELOPMENT_STATUS.md`.
- After that last document edit: `tools/dev/import`, `--filter=tests/hygiene/`, `--filter=tests/architecture/`
  and one more full `tools/dev/run_tests` (not run yet: **unverified** for the tree with the last document edits).
