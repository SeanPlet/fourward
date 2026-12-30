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
   - [ ] Bite run: put the old code back for one run (two lines marked `# MUTATION`: movement_integrator.gd
     `_press_transfer` writes `report.transfer_id`; grind_judge.gd `TRANSFER_MISSED` reads `report.transfer_id`),
     see the new test fail, revert, Grep `MUTATION` over scripts/ and tests/ must give no match.
     **IF A SESSION ENDS INSIDE THIS STEP: Grep `MUTATION` first and revert both lines to `missed_transfer_id`.**
   - [ ] Optional: a test of the hit path (`_lose_rail`): movement + judge without the race (no valid course
     makes a hit on a rail).
4. [ ] Docs: ARCHITECTURE.md (StepReport block at line ~1901 + mentions at ~4170, ~4513), FLOW_SYSTEM.md
       (section 20: lines ~1474, ~1552, 20.11 test counts), TECHNICAL_PLAN.md TD-058 sentence (~3480),
       TESTING_GUIDE.md (9.1 counts), KNOWN_ISSUES.md (KI-066 run time; KI-075 if the hit path gets a test),
       DEVELOPMENT_STATUS.md (row in the Phase 03 task log).
5. [ ] `tools/dev/import`, `--filter=tests/hygiene/`, `--filter=tests/architecture/`, `--filter=tests/movement/`,
       repro after the fix (-> `repro_after.md`, expect exit 0, 20 of 20), ONE full `tools/dev/run_tests`
       (expect failed=0, `run_msec` < 60000; before this task 58373 to 58843 ms with 132 suites, 963 tests).

## Exact next action
The bite run of step 3, then step 4.
