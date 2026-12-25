# Handover: 02-skill-gate-suites (end of session 1, status partial)

## Goal
G1 (E1..E5 of docs/plans/PHASE_02.md 4.1) and G3 (4.3) suites in tests/flow, the guard tool
tests/flow/skill_guards.gd (JSONL per scenario + summary; exit 0/1/2), a new recovery script with
skill actions under resources/maps/greybox_scripts, docs (TESTING_GUIDE, FLOW_SYSTEM section 17,
task log row in DEVELOPMENT_STATUS), evidence COMMANDS.md + skill_guards.jsonl.

## Done (session 1) - all files new, nothing existing changed
- `tests/flow/fixtures/guard_course.gd`: `build()` = open course (load_open_course) with rows 400/460/
  520 "..B..","..O..","..T.." + authored opportunities + launch (ramp 901 lane 2 600..606, landing 902
  to 660, group 900); `OPEN_UNTIL_M` 300. course_id guard_fixture_course, finish 760.
- `tests/flow/guard_kit.gd`: RATES, SPEEDS, COURSES (open_fixture, greybox), CLEAR_SECONDS 10,
  SPAM_ACTIONS; `class Run` (facts + `line()` dict for JSONL); `course_of`, `clear_stretches`
  (centre intervals free of proxies/approach..clearance/ramp..landing), `clear_inputs(scenario,
  ticks, lane_change, random)` for "e1_weave", "e1_weave_e_held" and "e2_<action>_every_tick|_seeded"
  (`spam_scenarios()`), `weave_press`, `clear_race`, `run_clear` (re-places the racer at the next
  clear stretch via PerfectKit.place), `count_events` (FLOW_GRANTED, PERFECT_ACTION,
  POWERSTEP_QUALIFIED, COMBO_CHANGED step, HIT/FELL), `read_flow`, `judge_zero(run, min_s, min_lanes)`.
- `tests/flow/test_skill_guard_weave.gd` (E1, 3 tests, PASS, 839 ms): clear-track data check; weave
  without E and with E held, 2 courses x 2 rates x 2 speeds, 10 s each.
- Evidence `development/autonomy/evidence/02-skill-gate-suites/COMMANDS.md` sections 1-3.
- Hygiene suite passes with the new files (100-column rule fixed).

## TIME BUDGET (critical)
- Before: run_msec=58050 (101 suites, 809 tests). E1 adds ~0.84 s -> ~58.9 s now. Must get the
  final default run clearly under 60 s (aim <= 57.5 s).
- Savings plan (TESTING_GUIDE rule 5, comment "default run shows it in <new suite>"):
  1. LONG_TESTS += test_perfect_rules::test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing
     (~0.45 s) once the E2 suite exists (it covers its slide/seeded spam).
  2. LONG_TESTS += test_trick_landing::test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing
     (~0.25 s) once E2 exists.
  3. Add to E1-with-E on the open fixture: distance < speed x seconds (commitment); then LONG_TESTS +=
     test_powerstep_rules::test_an_empty_weave_with_e_held_gives_no_charge_no_flow_and_no_distance (0.28 s).
  4. tests/flow/test_flow_crash.gd re-plays each script to the harm twice (`_find_first_harm` then
     `_snapshot_before`): keep the snapshot of the tick before in the first pass (~0.3 s, same checks).
  5. E2 default run: open fixture only, 2 s per scenario (~0.22 s); full matrix (both courses, 10 s)
     as a LONG test + in the tool. New recovery script: record at 18 m/s to halve its cost; its repeat
     run (equal hashes) and repeats of the 3 Phase 01 recovery scripts go into LONG_TESTS.
  If still too slow: profile RaceSimulation.step / MovementIntegrator (scripts/movement 578 lines).

## Remaining work (in order)
1. E2 suite test_skill_guard_spam.gd (+ launch spam: JUMP_CONTEXT every tick across the greybox and
   fixture launch -> <=1 trick and <=1 landing grant; reuse tests/flow/launch_kit.gd fly/race_before_ramp).
2. E5 suite test_skill_guard_boost.gd: BOOST at 0/39 FLOW, empty-chain release, second release inside
   1.5 s (needs tests/flow/powerstep_kit.gd chain course - not yet read); compare speed+meter with a
   control run without the press.
3. E3 suite test_skill_guard_repeat.gd: each source (dodge, slide, Powerstep, trick, landing) again
   after minor/major/fall recovery and respawn, and replay after restore -> no second reward.
4. E4 suite test_skill_guard_fuzz.gd (small sample) + bound for whole-course runs: bound =
   40 x distinct reward groups reached (hazard opps with approach_s <= max s, launch if max s >= ramp)
   + (FLOW_ONLY variant: 60 x distinct reached dodge opps; default variant 0).
5. G3 suite test_recovery_with_flow.gd: respawn re-opens no paid opportunity, skips no checkpoint;
   new script resources/maps/greybox_scripts/recovery_skill.tres via new tool (do not run
   tests/race/record_scripts.gd, it rewrites the 14); add Kit.SKILL_RECOVERY_SCRIPT in race_kit.gd
   (NOT to RECOVERY_SCRIPTS: tests/racers uses it, out of scope); update
   test_recorded_scripts::all_scripts()/folder test; pin hash + finish.
6. Tool tests/flow/skill_guards.gd (--out=<file>, exit 0/1/2; E4 >= 2,000 x 5 s per rate) ->
   evidence skill_guards.jsonl; injected failure run showing exit 1 (e.g. a `--inject=` option or a
   fixture that pays an empty weave).
7. Bite runs (MUTATION comment, revert) for the new suites; docs; final import, run_tests, --long.

## Next action
Write tests/flow/test_skill_guard_spam.gd (E2) using guard_kit `spam_scenarios()` + `run_clear` +
`judge_zero(run, seconds)`, then apply savings 1-3 and measure the full default run.
