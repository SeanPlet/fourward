# Handover: 03-rail-grinding-fix1-1 (repair of review finding REV-03-rail-grinding-1)

## Goal
Fix `missed-transfer-record-loses-id-at-rail-end` (minor): a LANE press towards transfer 711 outside its window,
in the tick in which the racer reaches the designated end of rail A (or is hit on it), wrote the record
`route_transition` / `outside_window` with opportunity id -1, key -1, group -1. Expected: the id, key and group
of the missed transfer (711), exactly one record, in every tick.

## State at the end of session 2 (supervisor wrap-up at 75% context): CODE AND TESTS DONE, ONE DOC ROW AND THE LAST CHECKS LEFT

### Done and verified
- **Fix** (no state byte changed, no pin re-pinned): `StepReport.missed_transfer_id` (scripts/movement/
  step_report.gd, reset in `clear()`); `MovementIntegrator._press_transfer` writes it (line ~809);
  `GrindJudge._judge_rail` `TRANSFER_MISSED` branch reads it (line ~199). `_release_rail` and the `GRIND_LOST`
  branch are unchanged.
- **No `# MUTATION` line is in place**: every bite run was reverted; Grep `MUTATION` over scripts/ and tests/
  gave no match after the last one. (A fresh session should Grep once more before anything else; expected: none.)
- **Tests**: tests/race/test_rail_grinding.gd has 13 tests (11 before): the rail-end test (through the race) and
  `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer` with the helper
  `_check_hit_tick` (movement + judge without a race; no valid course makes a hit on a rail).
  tests/movement/test_collision_proxy.gd names the new field.
- **Bite runs** (all reverted): old code -> both new tests fail (`tests=13 failed=2`); the naive fix that the
  review warns against (`_release_rail` keeping a `transfer_id` that the press wrote) -> only the hit test fails
  (`tests=13 failed=1`, "a record too many ...: 40 route_transition / hit of 711 ...").
- **Reviewer's repro after the fix**: exit 0, `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0 errors=0`
  (evidence `repro_after.md`; before: `repro_before.md`, 12 of 20).
- **Checks on the final code**: `tools/dev/import` exit 0; `--filter=tests/architecture/` exit 0 (32 tests);
  `--filter=tests/movement/` exit 0 (178 tests); `--filter=tests/hygiene/` exit 0 (7 tests);
  `--filter=tests/race/test_rail_grinding.gd` exit 0 `tests=13 failed=0` (453 ms); **full `tools/dev/run_tests`:
  exit 0, `run_msec=58174`, `suites=132 tests=965 failed=0`, `engine_warnings=0`, `TESTS_HELD files=73 changed=0`,
  `TESTS_LONG held_back=17`** (an earlier full run: 58707 ms with one hygiene failure, 5 lines over 100 columns in
  the first form of the hit test, since fixed).
- **Docs done**: ARCHITECTURE.md (StepReport block 4.14; 4.27 row C, paragraph under the table, row `StepReport`;
  section 5 row "Movement and collision"); FLOW_SYSTEM.md (header paragraph; 20.1; 20.5; 20.11; 20.12);
  TECHNICAL_PLAN.md TD-058 (item 4 amended, item 6, Status); TESTING_GUIDE.md (header note, time note at the end of
  the time notes of section 1 with 58174, section 9.1: 13 tests); KNOWN_ISSUES.md (header paragraph, KI-075 item
  (1) + its next action, KI-066 rows of sections C and I, row of the repair in section J).
- **Evidence**: `development/autonomy/evidence/03-rail-grinding-fix1-1/COMMANDS.md` (sections 1 to 8, complete for
  everything above), `repro_before.md`, `repro_after.md`.

### Left (small)
1. docs/DEVELOPMENT_STATUS.md: add ONE row after the row of `03-rail-grinding` (line 529, the last row of the
   Phase 03 task log; line 530 is empty, line 531 is `## Where to look`). Columns: Task id | Date | What now
   exists | Exact verification commands | Result | Evidence path | Unverified items. The row must give `run_msec`
   before and after (before: 58373, the final run of task `03-rail-grinding`, the tree that the repair started
   from; the repair made no default run of its own before its change; after: the last full run of the repair).
   Do not Read line 529 (very long); anchor an Edit on the two line breaks before `## Where to look`.
2. After that last doc edit: `tools/dev/import`, `tools/dev/run_tests -- --filter=tests/hygiene/`,
   `tools/dev/run_tests -- --filter=tests/architecture/`, then ONE full `tools/dev/run_tests` (expect exit 0,
   132 suites, 965 tests, failed 0, `run_msec` under 60000). The docs edited after the 58174 run (TESTING_GUIDE.md
   header + time note, KNOWN_ISSUES.md) are **unverified** by a full run so far; no script changed after it.
3. If that run's `run_msec` differs from 58174, either cite it as a second run or leave the documents as they are
   (they say "its default run on the final code took 58174") and put the new number into the DEVELOPMENT_STATUS
   row and into evidence `COMMANDS.md` (replace its section 8 by the outcomes).
4. Return status complete with the self-check of the seven acceptance criteria.

## Exact next action
Grep `MUTATION` over scripts/ and tests/ (expect no match), then item 1 of "Left".
