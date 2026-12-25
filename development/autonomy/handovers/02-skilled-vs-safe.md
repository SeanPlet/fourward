# Handover: 02-skilled-vs-safe (end of session 5, status partial)

## Goal
G2 of docs/plans/PHASE_02.md 4.2: safe + skilled scripts by a logged pilot tool, comparison tool
tests/flow/skill_comparison.gd, default-run test with pins, 06 experiments 1-3 as logged commands,
docs/BALANCE_NOTES.md, TD entry for the cashout variant, docs. Never edit plan section 4.2.

## Done (verified on disk)
- Sessions 1-4: evidence COMMANDS.md sections 1-6 (holds of E, pilot, kit, recorder, G2 tool exit 0
  9.7317 % / 9.7277 %, test_skilled_vs_safe 5+2 LONG, savings run_msec 60358 -> 56070).
- Session 5 (NOT yet logged in COMMANDS.md; write section 7 from this list, outputs as below):
  1. `tools/dev/import` exit 0 (`[ DONE ] first_scan_filesystem`, `update_scripts_classes`,
     `loading_editor_layout`; no error line). `tools/dev/run_tests` exit 0: suites=108 tests=823
     failed=0, `TESTS_DURATION run_msec=56149`, slowest test_recorded_scripts 5459 msec.
  2. Diagnosis `tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/diagnose_group_cap.gd`
     (args `-- --cap=60 --from=32.3 --to=33.0`). Before the fix: cap 60/75 at 120 Hz hit proxy 191
     (overhead, lane 1) at t=32.4667, racer s=420.284 lanes 2->1 grounded; at 60 Hz hits 210, 290,
     301, 321. With a late slide only: 120 Hz log `perfect_slide granted opportunity=191 start=3889
     last_safe=3896`, 60 Hz `perfect_slide reason=outside_window last_safe=-1` (EARLY: not needed,
     racer 0.12 m further), then 60 Hz BOOST at 32.9 s `refused reason=not_enough_flow meter=30`,
     120 Hz `activated reason=boost meter=5`; 60 Hz then hit 221, 272, 291, 301, 321.
     First two fix versions changed the baseline (cap 40: dodge at 32.3333 pressed 17, or 60
     entries); final version: cap 40 entries=59, presses as committed; cap 60/75 no hit at either rate.
  3. Final pilot rules in tests/flow/skill_run_pilot.gd: `_early_slide`, late-slide fallback, both
     gated by `_slide_needed` (head comment updated). `tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe --long`
     exit 0: tests=7 failed=0, suite 10229 msec, `TESTS_LONG held_back=0 included=2`.
  4. Experiments rerun on the final pilot, all exit 0: e1 (1/1, msec 1907), e2 (7/7, msec 32611,
     values = session 4), e3 (14/14, msec 75016; group_cap_60 8.548 %, group_cap_75 8.379 %).
  5. tests/flow/balance_tables.gd gained `safe_of` (safe-run sentence under each title); run with the
     command of COMMANDS section 6: exit 0, `BALANCE_TABLES doc=res://docs/BALANCE_NOTES.md logs=3`.
  6. `tools/dev/run_tests -- --filter=tests/hygiene` exit 0 (tests=7 failed=0).
- Docs written: docs/BALANCE_NOTES.md sections 3 findings, 4 proposals (no tunable change), 5
  unverified; docs/TECHNICAL_PLAN.md TD-051 (confirms MINI_TURBO_AND_FLOW with A/B table) + note
  "_(Confirmed by TD-051.)_" at TD-049 item 1; docs/FLOW_SYSTEM.md header note, State, table row 558,
  section 13 row, 15.6 text, new section 18 (18.1 to 18.4).

## Next action (in order)
1. COMMANDS.md section 7 (the session 5 list above, with commands and outputs).
2. docs/TESTING_GUIDE.md section 9.8: rows for skill_run_pilot.gd, skill_comparison_kit.gd,
   record_skill_runs.gd, skill_comparison.gd (args, exit codes), balance_tables.gd, test_skilled_vs_safe
   re-pin. Check what 9.8 already holds first (grep "9.8").
3. docs/DEVELOPMENT_STATUS.md Phase 02 task-log row; docs/KNOWN_ISSUES.md KI-007 note (feel of 06
   experiment 1 and Powerstep unverified; BALANCE_NOTES section 5).
4. Optional: unit test of `_slide_needed` (make public `slide_needed`) in test_skilled_vs_safe.
5. Bite run of the hold change (MUTATION in scripts/race/input_script_player.gd, e.g. inclusive hold
   end; `tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts`; see the hold test fail;
   revert; log in COMMANDS).
6. Final: `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl`
   (exit 0 expected, same values), `git diff --stat docs/plans/PHASE_02.md` empty, `tools/dev/import`,
   `tools/dev/run_tests` (record run_msec before 56149 / after), all into COMMANDS.md.
