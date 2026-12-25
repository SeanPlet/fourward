# Handover: 02-powerstep-chain-fix1-1 (repair of REV-02-powerstep-chain, cycle 1) — end of session 2 (complete)

## Goal
Fix ISSUE-1 (a Powerstep qualified although E was released before the transition completed) and ISSUE-2
(COMMANDS.md of 02-powerstep-chain lacks the 28 recorded-script pin values) with fresh evidence; import and
run_tests exit 0; run_msec before/after recorded, default run under 60 s.

## Decision (implemented, session 1)
- Completion point = the qualification tick (hazard cleared after the lane change completed). E must stay down
  from the tick in which the skid is judged through that tick. Any release judged by the economy in a later tick
  (E up, release+press in one tick, tap) ends the Powerstep of every open skid attempt: record `released` in the
  release tick (flow_change 0, tier 0), the attempt's flag `SkillState.powerstep` set to 0, its dodge resolves and
  pays as a plain dodge. A release in the press tick does not count (checked before new attempts are added).
- No layout/value change: SNAPSHOT_VERSION stays 4; no pin changed.

## Done
- Session 1 (ISSUE-1): scripts/flow/flow_economy.gd (`_released`, `released()`), skill_action_validator.gd
  (`REASON_RELEASED`, `_release_attempts` first in `after_movement`), skill_state.gd (docs); tests/flow/powerstep_kit.gd
  `play(..., held_from)`; tests/flow/test_powerstep_rules.gd new test (12 cases at 60/120 + replay); TD-049,
  FLOW_SYSTEM 10/15.x, ARCHITECTURE blocks + table + section 5 row; mutation check and reviewer probe re-run.
- Session 2 (ISSUE-2 + closing): section 4.7 (28 rows old/new/reason) in
  development/autonomy/evidence/02-powerstep-chain/COMMANDS.md, 4.6's last row points at it; comment of
  tests/race/test_recorded_scripts.gd line 44 names section 4.7. docs/DEVELOPMENT_STATUS.md Phase 02 task-log
  row `02-powerstep-chain-fix1-1`; docs/KNOWN_ISSUES.md KI-066 row, update note, section H row.
- Final runs (evidence COMMANDS.md section 3; full log run_tests_final.log): `tools/dev/import` exit 0, no
  error lines; `tools/dev/run_tests` exit 0, 98 suites, 781 tests, failed=0, run_msec=58946 (before 58728);
  `-- --long --filter=tests/flow/` 64 tests failed=0; `-- --long --filter=tests/race/` 72 tests failed=0.

## Open problems
- KI-066 stays OPEN: 1.05 s margin below 60 s (next task that adds tests must save time first).
- Not reviewed independently yet.

## Next action
None in this task: return structured output status complete, commit message
"fix(flow): require E held until a Powerstep transition qualifies".
