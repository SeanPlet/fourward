# Evidence of task 03-rail-grinding-fix1-1: commands and their outcomes

Repair of review finding REV-03-rail-grinding-1 (`missed-transfer-record-loses-id-at-rail-end`). Every command
was run from the repository root. Outcomes are copied from the tool output of the sessions (session 1: section 1
and the first run of section 3; session 2: everything else).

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
- `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer`: the other way off a rail in
  the tick of a press, `_lose_rail`, which the finding names as read only. No valid course makes a hit on a rail
  (`RaceCourse.problems` refuses a solid proxy in the clearance of a rail, so `RaceSimulation.setup` fails), so the
  test calls `MovementIntegrator.step_on_course` and `GrindJudge.after_movement` as `RaceSimulation.step` calls
  them, with the rails, the transfer and the network of the fixture course and a `HazardField` of one blocker
  across rail A at 70 m, minor and with the tag `major`, at both rates and both speeds, for LANE_RIGHT, LANE_LEFT
  and no press. It checks: the event bits (`GRIND_LOST | HIT_MINOR` or `HIT_MAJOR`, with `TRANSFER_MISSED` only for
  LANE_RIGHT); the report (`rail_id` 701, `transfer_id` -1, `missed_transfer_id` 711 or -1, the proxy); the records
  as whole texts (`40 route_transition / outside_window of 711, key 4398046693128, group 711, start 40, paid 0`
  for LANE_RIGHT only, then `40 rail_grind / hit of 701, key 4398046690567, group 701, start 39, paid 0`, and no
  other: no `route_transition` / `hit` for a transfer that never started); the one change of the judge
  (`grind_ended` of 701 with the tag `minor` or `major`); the racer off its rail; and the bytes of the motion, the
  grind and the FLOW equal to those of the racer that pressed nothing.

`tests/movement/test_collision_proxy.gd::test_a_step_report_starts_empty_and_clear_resets_every_field` names the
new field (a new report has `NONE`; `clear()` resets it; the list of all fields of the script is compared).

```
tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd
```

| When | Exit | Summary | Suite time |
|---|---|---|---|
| Session 1, with the fix and the first new test | 0 | `TESTS_SUMMARY suites=1 tests=12 failed=0` | 431 ms |
| Session 2, with the fix and both new tests | 0 | `TESTS_SUMMARY suites=1 tests=13 failed=0` | 471 ms |
| Session 2, after the last bite run was reverted | 0 | `TESTS_SUMMARY suites=1 tests=13 failed=0`, `TESTS_INFO passed=13 skipped=0 engine_warnings=0` | 449 ms |

## 4. Bite runs: the new tests fail on the code that they guard against (session 2)

Each bite run changed lines of `scripts/` that were marked `# MUTATION`, ran the same command, and was reverted;
after the last one a search for `MUTATION` in `scripts/` and `tests/` gives no match, and the run of section 3
(last row) passes.

| Bite run | Code under test | Exit | Summary | What failed |
|---|---|---|---|---|
| A (12 tests, before the hit test existed) | The old code: `_press_transfer` writes `report.transfer_id`, the judge reads `report.transfer_id` | 1 | `tests=12 failed=1` | The rail-end test in 12 checks: the 8 rows 1.0 and 0.5 ticks before the end at 60/120 ticks/s and 12/18 m/s, e.g. `expected <["33 route_transition / outside_window of 711, key 4398046693128, group 711, start 33, paid 0"]> but got <["33 route_transition / outside_window of -1, key -1, group -1, start 33, paid 0"]>`, and the 4 log summaries (`expected <outside_window,outside_window,outside_window> but got <outside_window>`) |
| B (13 tests) | The same old code | 1 | `tests=13 failed=2` | The rail-end test as in A, and the hit test in all 8 rows (minor and major hit, both rates, both speeds), e.g. `the rail, the transfer, the missed transfer and the proxy of the report, bits 2, a major hit, 60 ticks/s, 18.0 m/s: expected <[701, -1, 711, 9001]> but got <[701, -1, -1, 9001]>` and `got <["40 route_transition / outside_window of -1, key -1, group -1, start 40, paid 0", "40 rail_grind / hit of 701, key 4398046690567, group 701, start 39, paid 0"]>`: the hit path of the finding, reproduced by a test |
| C (13 tests) | The fix that the finding warns against: the old two lines, and `_release_rail` writes `report.transfer_id` only when the grind is in a transfer | 1 | `tests=13 failed=1` | The rail-end test **passes**; only the hit test fails, in all 8 rows: `expected <[701, -1, 711, 9001]> but got <[701, 711, -1, 9001]>` and the records of the tick differ (the judge takes the missed transfer for one that the hit cut short). So the hit test is what tells the fix with a field of its own from that one |

## 5. The reviewer's reproduction after the fix (session 2)

```
tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=development/autonomy/evidence/03-rail-grinding-fix1-1/repro_after.md
```

Exit 0. `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0 errors=0`. The 8 rows now read `route_transition`
/ `outside_window` of 711 (key 4398046693128, group 711); every row has "state equal to the twin: yes". Table:
`repro_after.md`.

(sections 6 and 7 follow: the documents, and the final checks)
