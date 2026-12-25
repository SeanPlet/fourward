# Handover: 02-powerstep-chain (end of session 4; NOT yet green; stopped on SUPERVISOR wrap-up)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM 15, ARCH 4.24 + changed blocks + section 5 row, TD-049, task
log row), tests at 60 and 120, run_msec under 60 s.

## Verified this session (COMMANDS.md section 4)
- `tools/dev/import` exit 0, clean. Full `tools/dev/run_tests` on the session 3 code: exit 1, run_msec 59501,
  767 tests, 12 failed, all with known causes (ARCH, TD-049 rows, pins, event catalogue, held-input test);
  every flow suite passed; finish ticks/fractions passed.
- Step cost 29.11 -> 26.24 us (solo, 60) after fast paths; recorded-scripts suite 7957 -> 7109 ms after the
  lighter checker (same hashes).

## Session 4 edits (all on disk, NOT yet run as a whole)
- `scripts/flow/flow_economy.gd`: fast paths in `before_movement` (bit tests; same release rule),
  `speed_multiplier`, `after_movement`.
- `scripts/race/race_simulation.gd`: `_pending_count` (counted in `_event`, reset in setup; lists walked only
  if > 0); NEW `copy_racer_to(slot, target: RacerState) -> bool`, `get_phase() -> RaceState.Phase`.
- `scripts/race/racer_state.gd`: NEW `copy_progress_from(other)`; `copy_from` uses it.
- `scripts/race/clean_finish_checker.gd`: `_racer` replaces `_view`; observe uses copy_racer_to/get_phase.
- Tests: recorded_scripts recovery loop uses copy_racer_to; test_race_events renamed `..._twenty_one_types_...`
  with the 5 types; test_race_simulation held test (E sets modifier_held, nothing else); re-pins done in
  test_race_determinism, test_recorded_scripts (28), test_scripted_race_runs (old/new in COMMANDS 4.6).
- `docs/ARCHITECTURE.md` blocks updated: RacerState (+copy_progress_from, flow comment), RaceSimulation
  (header, SNAPSHOT_VERSION 4, copy_racer_to, get_phase, restore doc), RaceEvents (5 types, ORDER,
  FLOW_TYPES), FlowConfig (enum, CASHOUT_VARIANT_COUNT, Powerstep groups), FlowComponent (+powerstep),
  SkillLogEntry (tier, turbo_multiplier, turbo_ticks), SkillLog (2 outcomes, 6 reasons), FlowChange (kinds,
  detail, create), FlowEconomy (constants, getters, before_movement(input), commitment_factor, start_skid,
  add_qualified_transition).

## Next action (in order)
1. ARCH still to do: SkillOpportunity block (+POWERSTEP_ACTION_CODE 3, CASHOUT_ACTION_CODE 4), SkillState
   (ENTRY_BYTES 27, `var powerstep`, `add(..., with_powerstep: bool = false)`, `is_powerstep`),
   SkillActionValidator (OUTCOME_POWERSTEP, REASON_SHARED/NO_OPPORTUNITY/AIRBORNE/PROTECTED, challenge_ticks),
   NEW section 4.24 with the PowerstepState block ("Implemented by task `02-powerstep-chain`", every public
   declaration of scripts/flow/powerstep_state.gd), a "what the task changed" table, section 5 row. Check
   CleanFinishChecker block (line ~2290) for a `_view` mention. Then `tools/dev/import` and
   `tools/dev/run_tests -- --filter=test_interface_document` until green.
2. New suites (both rates, cheap): `tests/flow/test_powerstep_rules.gd`, `test_powerstep_chain.gd` (fixture:
   PerfectKit open course rows 60/76/92/108 m "..B..", "...B.", "..B..", "...B."; cover every acceptance
   bullet; seeded speed cap via restore of random boost/turbo states; flow_only variant).
3. Docs: FLOW_SYSTEM section 15 (default provisional until 02-skilled-vs-safe), TD-049 in TECHNICAL_PLAN with
   the five rows cited word for word by tests/data/test_flow_defaults.gd, task log row in DEVELOPMENT_STATUS,
   TESTING_GUIDE note on `copy_racer_to` if useful.
4. Full `tools/dev/import`, `tools/dev/run_tests` (run_msec under 60 s; before 58687), and
   `tools/dev/run_tests -- --long`; write outputs to COMMANDS.md section 5+.
