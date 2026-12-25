# Handover: 02-powerstep-chain-fix1-1 (repair of REV-02-powerstep-chain, cycle 1) — end of session 1 (partial)

## Goal
Fix ISSUE-1 (a Powerstep qualified although E was released before the transition completed) and ISSUE-2
(COMMANDS.md of 02-powerstep-chain lacks the 28 recorded-script pin values) with fresh evidence; import and
run_tests exit 0; run_msec before/after recorded, default run under 60 s.

## Decision (implemented)
- Completion point = the qualification tick (hazard cleared after the lane change completed). E must stay down
  from the tick in which the skid is judged through that tick. Any release judged by the economy in a later tick
  (E up, release+press in one tick, tap) ends the Powerstep of every open skid attempt: record `released` in the
  release tick (flow_change 0, tier 0), the attempt's flag `SkillState.powerstep` set to 0, its dodge resolves and
  pays as a plain dodge. A release in the press tick does not count (checked before new attempts are added).
- No layout/value change: SNAPSHOT_VERSION stays 4; no pin changed (first full run after the change: every race
  pin suite passed).

## Done (ISSUE-1 complete except the final full run)
- Code: scripts/flow/flow_economy.gd (`_released`, public `released()`, set in `_release`, cleared in `begin`);
  scripts/flow/skill_action_validator.gd (`REASON_RELEASED`, `_release_attempts` called first in
  `after_movement`, docs); scripts/flow/skill_state.gd (docs only).
- Tests: tests/flow/powerstep_kit.gd `play(..., held_from = 0)`; tests/flow/test_powerstep_rules.gd new
  `test_a_transition_qualifies_only_while_e_stays_down_up_to_its_qualification` (12 cases at 60/120 + replay).
- Evidence (development/autonomy/evidence/02-powerstep-chain-fix1-1/): COMMANDS.md sections 1 (before: run_msec
  58728, 780 tests) and 2.1-2.6 (import; full run 781 tests 1 failed = hygiene 101 columns, fixed; filtered
  runs pass; mutation check; probe); probe_release_timing_after_fix.log.
- Docs done: TD-049 items 2, 3 (amendment), 9, Alternatives, Status; FLOW_SYSTEM 10 table, 15.2, 15.3 (new
  bullet), 15.5, 15.8; ARCHITECTURE blocks (FlowEconomy `released()`, validator REASON_RELEASED + docs,
  SkillState docs), new table after 4.24's table, section 5 FLOW row.

## Next actions (session 2)
1. ISSUE-2: old values of the 28 recorded-script pins from `git show HEAD:tests/race/test_recorded_scripts.gd`
   (read-only; if denied, use development/autonomy/evidence/02-perfect-dodge-slide/COMMANDS.md section 3.6), new
   values from PINNED in tests/race/test_recorded_scripts.gd; append a table (pin, old, new, reason: version 4
   layout of TD-049, scripts never hold E) as section 4.7 of
   development/autonomy/evidence/02-powerstep-chain/COMMANDS.md; make the comment in
   tests/race/test_recorded_scripts.gd point at "COMMANDS.md section 4.7" (comment only).
2. docs/DEVELOPMENT_STATUS.md: append a Phase 02 task-log row `02-powerstep-chain-fix1-1`; docs/KNOWN_ISSUES.md
   KI-066 row: add run_msec before 58728 / after (final run).
3. Final `tools/dev/import` then `tools/dev/run_tests` (each its own call); record both in COMMANDS.md section 3
   with run_msec (must stay < 60000; first full run after the change was 58781).
4. Return structured output status complete with commit message
   "fix(flow): require E held until a Powerstep transition qualifies".
