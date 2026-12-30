# Handover: 03-rail-grinding-fix1-1 (repair of review finding REV-03-rail-grinding-1)

## Goal
Fix `missed-transfer-record-loses-id-at-rail-end` (minor): a LANE press towards transfer 711 outside its window,
in the tick in which the racer reaches the designated end of rail A (or is hit on it), wrote the record
`route_transition` / `outside_window` with opportunity id -1, key -1, group -1. Expected: the id, key and group
of the missed transfer (711), exactly one record, in every tick.

## State at the end of session 3: COMPLETE (returned status complete)

### What changed
- **Fix** (no state byte changed, no pin re-pinned): `StepReport.missed_transfer_id` (scripts/movement/
  step_report.gd, reset in `clear()`); `MovementIntegrator._press_transfer` writes it (line 809);
  `GrindJudge._judge_rail` `TRANSFER_MISSED` branch reads it (line 199). `_release_rail` and the `GRIND_LOST`
  branch are unchanged (a hit must not record `route_transition` / `hit` for a transfer that never started).
- **Tests**: tests/race/test_rail_grinding.gd has 13 tests (11 before): the rail-end test (through the race) and
  `test_a_missed_transfer_press_in_the_tick_of_a_hit_on_the_rail_names_the_transfer` with the helper
  `_check_hit_tick` (movement + judge without a race; no valid course makes a hit on a rail).
  tests/movement/test_collision_proxy.gd names the new field.
- **Docs**: ARCHITECTURE.md (4.14 `StepReport` block, 4.27, 5), FLOW_SYSTEM.md (header; 20.1; 20.5; 20.11; 20.12),
  TECHNICAL_PLAN.md TD-058 (items 4 and 6, Status), TESTING_GUIDE.md (header note; time note of section 1; 9.1),
  KNOWN_ISSUES.md (header; KI-075 item (1); KI-066 in C and I; row in J; no entry opened or closed),
  DEVELOPMENT_STATUS.md (row `03-rail-grinding-fix1-1` in the Phase 03 task log, line 530).

### Commands and outcomes (all from the repository root; details in the evidence file)
- Session 1: reviewer's reproduction before the fix: exit 1, `REPRO_SUMMARY rows=20 as_the_rule=12
  not_as_the_rule=8 errors=0`.
- Session 2: bite runs (all reverted): old code -> both new tests fail (`tests=13 failed=2`); the naive fix that
  the review warns against -> only the hit test fails (`tests=13 failed=1`). Default run on the final code:
  exit 0, `run_msec=58174`, `suites=132 tests=965 failed=0`.
- Session 3 (no script, test or resource edited; Grep `MUTATION` over scripts/ and tests/: no match):
  - `tools/dev/import`: exit 0, no error line (three times: before the runs, after the first document edits,
    after the last document edit).
  - `tools/dev/run_tests`: exit 0, `run_msec=57949`, `suites=132 tests=965 failed=0`, `engine_warnings=0`,
    `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17`.
  - `tools/dev/run_tests -- --long`: exit 0, `run_msec=100758`, `suites=132 tests=982 failed=0`,
    `TESTS_LONG held_back=0 included=17`.
  - Reviewer's reproduction (`tools/dev/godot --headless -s
    res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=development/autonomy/evidence/
    03-rail-grinding-fix1-1/repro_after.md`): exit 0, `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0
    errors=0`.
  - `tools/dev/run_tests` again after the first document edits: exit 0, `run_msec=58820`, same counts.
  - After the last document edit: `tools/dev/run_tests -- --filter=tests/architecture/` exit 0 (32 tests,
    failed 0); `tools/dev/run_tests -- --filter=tests/data/` exit 0 (57 tests, failed 0).
- `run_msec` before the repair: 58373 (final run of task `03-rail-grinding`, 963 tests). After: 58174, 57949 and
  58820 on one tree (1.18 to 2.05 s under 60 s; 0.87 s between the fastest and the slowest). The documents name
  all three.

### Evidence
`development/autonomy/evidence/03-rail-grinding-fix1-1/COMMANDS.md` (sections 1 to 9; section 9 maps the seven
acceptance criteria to the checks), `repro_before.md`, `repro_after.md`.

### Open problems (none blocks the task)
- KI-066 stays OPEN: the default run is 1.2 to 2.1 s under the rule of 60 s and its runs spread over about 0.9 s
  on one tree, so a run on a loaded machine could pass 60 s; the deferred target of 50 s is not met. The repair
  added about 40 to 70 ms (the suite: 317 ms before, 354 to 386 ms now).
- KI-075 item (1) stays OPEN: a hit on a rail is driven by one test of the movement and the judge without a race;
  no valid course has such a hit, so it is not driven through `RaceSimulation.step`.
- No default run was made after the very last document edit (the three run times written into
  DEVELOPMENT_STATUS.md, TESTING_GUIDE.md and KNOWN_ISSUES.md): no test reads those files; import and the two
  filtered runs above came after it. The supervisor's run is authoritative.

## Exact next action
None for this task. If the supervisor's checks or a second review find something: read the evidence file first,
Grep `MUTATION` over scripts/ and tests/ (expect no match), and do not rewrite the row of `03-rail-grinding` in
docs/DEVELOPMENT_STATUS.md (line 529; rows are records).
