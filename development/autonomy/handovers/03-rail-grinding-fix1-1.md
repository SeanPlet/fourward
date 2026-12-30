# Handover: 03-rail-grinding-fix1-1 (repair of review finding REV-03-rail-grinding-1)

## Goal
Fix `missed-transfer-record-loses-id-at-rail-end` (minor): a LANE press towards transfer 711 outside its window,
in the tick in which the racer reaches the designated end of rail A (or is hit on it), wrote the record
`route_transition` / `outside_window` with opportunity id -1, key -1, group -1. Expected: the id, key and group
of the missed transfer (711), exactly one record, in every tick.

## Design (decided, session 1)
- `StepReport.missed_transfer_id` (new field after `transfer_id`, reset in `clear()`): written only by
  `MovementIntegrator._press_transfer`, read only by the `TRANSFER_MISSED` branch of `GrindJudge._judge_rail`.
- `report.transfer_id` keeps: started, completed, or cut short by a hop or a hit (`_release_rail` unchanged, so
  the `GRIND_LOST` branch writes no false `route_transition` / `hit` for a transfer that never started).
- No state byte changes: no pin should need a re-pin.

## Steps
1. [x] Reproduced before the fix: `tools/dev/godot --headless -s
       res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd --
       --out=development/autonomy/evidence/03-rail-grinding-fix1-1/repro_before.md` exit 1,
       `REPRO_SUMMARY rows=20 as_the_rule=12 not_as_the_rule=8 errors=0` (the 8 rows: id -1, key -1, group -1).
2. [x] Code: scripts/movement/step_report.gd (field + `clear()`), scripts/movement/movement_integrator.gd
       (`_press_transfer` writes `report.missed_transfer_id`), scripts/flow/grind_judge.gd (`TRANSFER_MISSED`
       branch reads `report.missed_transfer_id`).
3. Tests:
   - [x] tests/race/test_rail_grinding.gd: NEW test
     `test_a_missed_transfer_press_in_the_tick_of_the_rail_end_names_the_transfer` (1.5, 1.0, 0.5 ticks before
     `Rails.A_END`, towards and away, both rates, both speeds; exact record text with id, key, group; state equal
     to a twin). `tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd` exit 0 `tests=12 failed=0`
     (431 ms alone).
   - [x] tests/movement/test_collision_proxy.gd: the field list of `StepReport` has `missed_transfer_id` (NOT RUN
     yet).
   - [x] Bite run (session 2; DONE AND REVERTED): with the old code back in two lines (movement_integrator.gd
     `_press_transfer` wrote `report.transfer_id`; grind_judge.gd `TRANSFER_MISSED` read `report.transfer_id`)
     `tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd` exit 1, `tests=12 failed=1`: the new test
     failed in 12 checks (the 8 rows 1.0 and 0.5 ticks before the end at 60/120 ticks/s and 12/18 m/s with
     `of -1, key -1, group -1`, and the 4 log summaries). Both lines reverted to `missed_transfer_id`; Grep
     `MUTATION` over scripts/ and tests/: no match; the same command again exit 0 `tests=12 failed=0` (431 ms).
   - [x] DONE (session 2; both bite runs done and REVERTED, Grep `MUTATION` over scripts/ and tests/: no match;
     the suite again exit 0 `tests=13 failed=0`, 449 ms). Bite run 1 (old code in the two lines): exit 1,
     `tests=13 failed=2`, the hit test fails in all 8 rows (minor and major, both rates, both speeds) with
     `outside_window of -1, key -1, group -1`. Bite run 2 (the naive fix: `_release_rail` keeps a
     `report.transfer_id` that the press wrote): exit 1, `tests=13 failed=1`: the rail-end test PASSES and only
     the hit test fails (report `[701, 711, -1, 9001]` instead of `[701, -1, 711, 9001]`, and the records differ:
     a false record of the transfer for the hit). The test:
     a test of the hit path (`_lose_rail`) in tests/race/test_rail_grinding.gd,
     `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer`: `MovementIntegrator`
     (rails + network of `Rails.build()`, a `HazardField` with one blocker across rail A at 70 m, minor and major)
     and `GrindJudge` called directly as `RaceSimulation.step` calls them (no valid course makes a hit on a rail:
     `RaceSimulation.setup` refuses it). Expect: bits `GRIND_LOST | HIT_x (| TRANSFER_MISSED)`, records
     `route_transition / outside_window of 711` then `rail_grind / hit of 701`, no `route_transition / hit`,
     state equal to a press of nothing. Written; `--filter=tests/race/test_rail_grinding.gd` exit 0
     `tests=13 failed=0` (471 ms alone).
4. Docs:
   - [x] ARCHITECTURE.md (the `StepReport` block gains the field; section 4.27 row C, the paragraph under the
     table, the row `StepReport` of "What the task changed", section 5 row "Movement and collision").
   - [x] FLOW_SYSTEM.md (header paragraph of the repair; 20.1; 20.5 new bullet; 20.11 new row with both tests;
     20.12 first bullet: the hit on a rail is driven by one test without a race).
   - [x] TECHNICAL_PLAN.md TD-058 (item 4 amended with the rejected alternative; item 6; Status).
   - [x] TESTING_GUIDE.md section 9.1 (`test_rail_grinding.gd` 13 tests).
   - [ ] TESTING_GUIDE.md header note + dated time note at the end of the time notes of section 1 (needs the
     final `run_msec`); KNOWN_ISSUES.md (header paragraph; KI-075 item (1); KI-066 rows of sections C and I;
     row of the repair in section J); DEVELOPMENT_STATUS.md (row in the Phase 03 task log).
   - Reviewer's repro after the fix: DONE, exit 0, `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0
     errors=0` (`repro_after.md`). Evidence `COMMANDS.md` sections 1 to 5 are written.
5. [ ] `tools/dev/import`, `--filter=tests/hygiene/`, `--filter=tests/architecture/`, `--filter=tests/movement/`,
       repro after the fix (-> `repro_after.md`, expect exit 0, 20 of 20), ONE full `tools/dev/run_tests`
       (expect failed=0, `run_msec` < 60000; before this task 58373 to 58843 ms with 132 suites, 963 tests).

## Session 2, after the first full run
- First full run: exit 1, `run_msec=58707`, `suites=132 tests=965 failed=1`: only
  `tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns` (5 lines of the
  new hit test had 101 to 105 columns). Fixed: the per-press part of the hit test moved into the helper
  `_check_hit_tick` (records compared one by one, an extra record reported with its text).
  `--filter=tests/race/test_rail_grinding.gd` exit 0 `tests=13 failed=0` (453 ms); `--filter=tests/hygiene/` exit 0
  `tests=7 failed=0`; `--filter=tests/architecture/` exit 0 `tests=32 failed=0`; `--filter=tests/movement/` exit 0
  `suites=21 tests=178 failed=0`; `tools/dev/import` exit 0.
- **BITE RUNS ARE REPEATED ON THE FINAL TEST CODE (B2: old two lines; C2: the naive fix in `_release_rail`). IF A
  SESSION ENDS HERE: Grep `MUTATION` over scripts/ FIRST and restore: movement_integrator.gd `_press_transfer`
  writes `report.missed_transfer_id = _rails.transfer_id_at(missed)`, `_release_rail` writes
  `report.transfer_id = grind.transfer_id` unconditionally; grind_judge.gd `TRANSFER_MISSED` reads
  `report.missed_transfer_id`.**

## CHECKPOINT (session 2, supervisor checkpoint at 65% context) - EXACT STATE
- **NO MUTATION IS IN PLACE ANY MORE** (B2 and C2 done and reverted; Grep `MUTATION` over scripts/ and tests/: no
  match; Grep `report\.(missed_)?transfer_id` over scripts/: integrator 789, 809 (`missed_transfer_id`), 815, 849;
  judge 193, 194, 199 (`missed_transfer_id`), 206, 214, 215, 239, 240). No further bite run is planned.
- Bite run C2 (the naive fix, final test code): DONE, exit 1, `tests=13 failed=1`: the rail-end test passes, the
  hit test fails in all 8 rows: report `[701, 711, -1, 9001]` instead of `[701, -1, 711, 9001]`, `the number of
  records of the tick: expected <2> but got <3>`, and `a record too many in the tick, bits 2, a minor hit, 60
  ticks/s, 12.0 m/s: 40 route_transition / hit of 711, key 4398046693128, group 711, start -1, paid 0`.
- Bite run B2 (old two lines, final test code): DONE, exit 1, `tests=13 failed=2`: the rail-end test as before,
  and the hit test in all 8 rows, e.g. `record 0 of the tick, bits 2, a major hit, 120 ticks/s, 18.0 m/s: expected
  <40 route_transition / outside_window of 711, key 4398046693128, group 711, start 40, paid 0> but got <40
  route_transition / outside_window of -1, key -1, group -1, start 40, paid 0>` and report `[701, -1, -1, 9001]`
  instead of `[701, -1, 711, 9001]`.
- Still to do, in this order: (1) revert B2; (2) optional bite run C2 (the naive fix: the two old lines AND
  `_release_rail` writing `report.transfer_id` only `if grind.transfer_id != GrindState.NONE`), expect only the hit
  test to fail with "a record too many ... route_transition / hit of 711"; revert; Grep `MUTATION`; (3)
  `--filter=tests/race/test_rail_grinding.gd` must be exit 0 `tests=13 failed=0`; (4) ONE full
  `tools/dev/run_tests` for `run_msec` (first full run: 58707 ms, 965 tests, only the hygiene column failure,
  since fixed); (5) the remaining docs (they need the number): TESTING_GUIDE.md header note + dated time note
  after the paragraph of task `03-rail-grinding` at the end of the time notes of section 1 (line ~367);
  KNOWN_ISSUES.md: header paragraph after the one of `03-rail-grinding` (line ~267), KI-075 item (1) (line ~357:
  the hit on a rail is now driven by one test without a race), KI-066 one sentence in its rows of sections C
  (line ~350) and I (line ~519), a row of the repair in section J (after line ~561); DEVELOPMENT_STATUS.md: a row
  in the Phase 03 task log (near line ~529); (6) evidence `COMMANDS.md`: fix the wording of bite run C (the third
  record was not visible in the cut output of the first C run), add B2/C2, section 6 (documents) and section 7
  (final checks: import, filters, full run); (7) `--filter=tests/hygiene/` and `--filter=tests/architecture/`
  after the last doc edit, and a last full run if time allows.

## Exact next action
`tools/dev/import`, then the filters of step 5 (hygiene, architecture, movement) and ONE full `tools/dev/run_tests`
for the `run_msec`; then the remaining docs of step 4 (they need that number), then `--filter=tests/hygiene/` and
`--filter=tests/architecture/` once more and a last full run. Write the outcomes into evidence `COMMANDS.md`.
