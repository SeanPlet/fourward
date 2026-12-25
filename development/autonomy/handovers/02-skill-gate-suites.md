# Handover: 02-skill-gate-suites (end of session 5, status partial)

## State at the end of session 5 (trust files on disk)
- E1..E5 suites (sessions 1-4) pass in the default run (COMMANDS.md 13: run_msec 58047, 817 tests).
- LONG moves made (COMMANDS.md 14): test_trick_landing launch-spam test, test_powerstep_chain
  restore/replay test, test_perfect_rules restore/replay test. NOT yet run under `--long`.
- G3 DONE and PASSING (filtered): `tests/flow/test_recovery_with_flow.gd` (3 default tests, 865 ms;
  LONG `test_a_second_run_of_each_recovery_script_gives_the_same_hashes` passes with `--long`),
  kit `tests/flow/guard_recovery_kit.gd`, pilot `tests/flow/skill_pilot.gd`, recorder
  `tests/flow/record_skill_recovery.gd` -> `resources/maps/greybox_scripts/recovery_skill.tres`
  (pins 60: 277fac59d9caaccb 3932/0.537312303927584; 120: 663faa43474a5ca7
  7864/0.06528869961810749). `tests/race/race_kit.gd` SKILL_RECOVERY_SCRIPT;
  `tests/race/test_recorded_scripts.gd` folder test renamed `..._fifteen_scripts_...` (passes).
- Guard tool WRITTEN, LOADS (hygiene exit 0), NEVER RUN: `tests/flow/skill_guards.gd`
  (`-- --out=<file> [--inject=paid_weave]`; exit 0/1/2); `Guard.run_clear(..., inject_at)` +
  `Guard.INJECTED_OPPORTUNITY/INJECTED_FLOW` in tests/flow/guard_kit.gd.
- All failures so far were defects of test kits, none of the game: no TD entry needed yet.

## Next actions (in order)
1. `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-skill-gate-suites/skill_guards.jsonl`
   (timeout 600000; expected ~3 min; est. E4 clear 2000/rate ~130 s). Fix kit/tool issues; if a
   game defect shows up: failing test first, fix in scripts/flow, TD entry, COMMANDS.md.
   Record the summary line + exit 0 in COMMANDS.md 16.
2. Injected failure: same command with `--out=res://development/autonomy/evidence/02-skill-gate-suites/skill_guards_injected.jsonl --inject=paid_weave`
   -> expect exit 1 and one SKILL_GUARDS_FAIL line `e1_weave_paid_injected` (record in COMMANDS.md).
   (If too slow, it is fine: it runs everything plus the injected line.) Also show exit 2 once,
   e.g. no `--out`.
3. Docs: docs/TESTING_GUIDE.md section 9.7 rows (skill_guards: command, arguments, output, exit
   codes; record_skill_recovery; the FLOW guard suites list), section 9.6 row for
   tests/race/setup_cost_probe.gd, section 5 long-test list (+3 moved, +1 new); docs/FLOW_SYSTEM.md
   section 17 (each guard E1..E5 + G3 and where proven: suites + tool lines); docs/DEVELOPMENT_STATUS.md
   Phase 02 task log row for 02-skill-gate-suites.
4. Final: `tools/dev/import`; `tools/dev/run_tests` (run_msec must stay < 60 s; expected ~58.3 s;
   if over, move another superseded test to LONG with a comment); `tools/dev/run_tests -- --long`;
   all outputs into COMMANDS.md (run_msec before 58050 in section 1, after = final).

## Facts (do not re-read)
- Fixture guard course: rows 400 B(12) 460 O(22) 520 T(32) 700 G(42), anchor 590 l2, ramp
  600..606 l2, landing ..660, checkpoints 250/500, finish 760.
- `copy_racer_to` copies motion + progress only (no FLOW): read FLOW via Kit.read_state.
- Kits: guard_kit (E1/E2 + Run.line), guard_boost_kit (E5 run_scenario), guard_repeat_kit
  (E3 run_course -> [replay, repeat]), guard_fuzz_kit (E4 run_clear_sequence, run_course with
  bound 40 x groups reached + 60 x dodges for FLOW_ONLY), guard_recovery_kit (G3 scripts).
- Suites use seed 20261225, the tool 20261226.
