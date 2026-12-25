# Handover: 02-skilled-vs-safe (end of session 4, status partial)

## Goal
G2 of docs/plans/PHASE_02.md 4.2: safe + skilled recorded scripts written by a logged pilot tool,
comparison tool tests/flow/skill_comparison.gd (JSONL, exit 0/1/2), default-run test with pinned
finish ticks, 06 experiments 1-3 as logged tool commands, docs/BALANCE_NOTES.md, TD entry for the
cashout variant, docs (FLOW_SYSTEM section 18, TESTING_GUIDE 9.8 rows, DEVELOPMENT_STATUS task-log
row, KNOWN_ISSUES KI-007 unverified feel). Plan section 4.2 must stay unchanged (never edit it).

## State on disk (verified; evidence COMMANDS.md sections 1-6)
- Holds of E in scripts (session 1). Bite run of that change still owed (MUTATION in
  scripts/race/input_script_player.gd, e.g. `range(first, end + 1)`; run
  `tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts`, see the hold test fail; revert; log).
- Pilot tests/flow/skill_run_pilot.gd; kit tests/flow/skill_comparison_kit.gd; recorder
  tests/flow/record_skill_runs.gd -> skill_safe.tres (20) / skill_skilled.tres (59, 10 holds).
- G2 tool tests/flow/skill_comparison.gd: logged exit 0 in session 3 (skill_comparison.jsonl;
  9.7317 % at 60, 9.7277 % at 120, in band). Rerun it at the end (after all code changes).
- tests/flow/test_skilled_vs_safe.gd: 5 default + 2 LONG tests, pass.
- Session 4 time savings (COMMANDS section 5, all bit-exact, no pin changed): run_msec 60358 ->
  56070 (823 tests pass). Files: scripts/race/{race_progress_tracker,race_simulation,
  clean_finish_checker,input_script_player}.gd, scripts/core/canonical_writer.gd,
  tests/flow/skill_comparison_kit.gd. Evidence tools: evidence/.../profile_race_tick.gd,
  profile_step_layers.gd.
- Experiments (COMMANDS section 6): e1 exit 0; e2 exit 0 (7/7); e3 EXIT 1 (12/14): group_cap_60 and
  group_cap_75 candidates not clean (hits 4 at 60 Hz, 1 at 120 Hz); cause not analysed.
- tests/flow/balance_tables.gd (new, works; title count fix made AFTER its logged run -> rerun).
- docs/BALANCE_NOTES.md: sections 1 (method) and 2 (generated tables) written; findings,
  proposals, unverified section NOT yet written.

## Key numbers (60 Hz; 120 Hz equal within 0.01 pp)
Baseline 9.732 %, multiplier share 0.602, longest 2.267 s, boost share 0.520, FLOW 775/760,
19 boosts, 0 OD, 10 mini-turbos, max 14.4 m/s. E2: no_e 9.789 (beats chain!), single 9.677,
hold 9.528, safe_e -0.406 (FLOW 0), single_flow_only 9.579, chain_flow_only 8.253 (share 0.445,
2 OD). E3: combo cap 5 = 3 = baseline (combo never limits below x3?), cap 2 8.140; grace 1.5
4.613 (OUTSIDE band), 2.5 5.004, 10 = baseline; boost threshold 30 9.645, 60 6.701, 80 3.721
(OUTSIDE); group cap 25 6.997; overdrive_only 3.721 (OUTSIDE); flow_only 8.253.

## Next action (in order)
1. Optionally analyse the group_cap_60/75 hits (which proxy: add hits_by_proxy to the run line of
   skill_comparison_kit.play via checker.get_hits_by_proxy()); if a pilot fix is made, re-record
   (tests/flow/record_skill_runs.gd must still give identical scripts; test_skilled_vs_safe LONG
   test checks it) and rerun e1-e3. Otherwise report the rows as not comparable (honest).
2. Rerun balance_tables (command in COMMANDS section 6), then write BALANCE_NOTES sections 3
   findings (band: 9.73 % in band; Powerstep chain no better than no E; flow_only -1.5 pp; uptime
   60 %; grace/threshold sensitivities), 4 proposals (no tunable change), 5 unverified (KI-007 feel,
   group caps 60/75, pilot not a human).
3. TD entry in docs/TECHNICAL_PLAN.md (next free TD number): CONFIRM cashout variant
   mini_turbo_and_flow with the A/B numbers (chain 9.732 vs chain_flow_only 8.253; single 9.677 vs
   9.579; uptime 0.602 vs 0.445; both <= 18 m/s). No tunable changed -> no rerun cascade needed.
4. Docs: FLOW_SYSTEM section 18, TESTING_GUIDE 9.8 (pilot, both tools, balance_tables, savings),
   DEVELOPMENT_STATUS task-log row, KNOWN_ISSUES KI-007 note; `git diff docs/plans/PHASE_02.md` empty.
5. Bite run (above). Final: G2 command rerun (`-- --out=.../skill_comparison.jsonl`),
   `tools/dev/import`, `tools/dev/run_tests` (record run_msec), all into COMMANDS.md.
