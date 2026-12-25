# Handover: 02-perfect-dodge-slide (end of session 3, wrap-up at 75 % context)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## Exact state at the end of session 3 (evidence: COMMANDS.md sections 3.1 to 3.8)
Imported clean (3 imports, exit 0, no SCRIPT ERROR / Parse Error). The validator is WIRED into the race and the
greybox course HAS its opportunities. Last runs: `--filter=tests/data/` (before the course reference; only the
expected test_course_data failure) and `--filter=tests/race/`: 63 passed, 6 failed — ALL hash pins (determinism
final + samples at 60/120; 14 scripts' finish hashes at 60/120). No finish tick/fraction/clean check failed.
Old -> new values of that run are in COMMANDS.md 3.6 (confirm by a fresh run before re-pinning).

Code (all on disk; uncommitted):
- `scripts/flow/flow_config.gd` (+3 pack values, group "Pack values (01 FLOW economy; Boost and Overdrive;
  Perfect actions)"), `resources/flow/flow_config.tres` (+3 values), `tests/data/test_flow_defaults.gd` (21 rows,
  20 pack values; passes).
- `scripts/flow/flow_change.gd` Kind.PERFECT_ACTION; `scripts/race/race_events.gd` PERFECT_ACTION in ORDER and
  FLOW_TYPES (16 types); `tests/race/test_race_events.gd` expects it (passes).
- `scripts/flow/skill_opportunity.gd`, `skill_opportunity_set.gd` (session 1), `skill_state.gd` (VERDICT_IN_WINDOW 0,
  VERDICT_LATE 2, read_from consistency checks), `skill_log_entry.gd` (3 fields + comments),
  `skill_action_validator.gd` (rewritten in session 3; public API: Verdict, NO_TICK, OUTCOME_PERFECT_DODGE/SLIDE,
  OUTCOMES, REASON_GRANTED/METER_FULL_COMBO_ONLY/DUPLICATE/OUTSIDE_WINDOW/HIT/NOT_CLEARED, _init(set, hazards,
  params, economy, simulation, race_id), window_ticks, horizon_ticks, opportunity_count, opportunity_at, index_of,
  changes, last_safe_offset(id, racing_tick, s, speed, lane, target_lane, horizon),
  after_movement(tick, racing_tick, slot, skills, flow, motion, bits, s0, lateral0, protected0)).
- `scripts/race/race_course.gd` `opportunity_set` + `_opportunity_problems`; `racer_state.gd` `skills`;
  `race_simulation.gd` SNAPSHOT_VERSION 3, `_validator`, call after the crash rules and before `_decide_queued`,
  `_add_flow_events(pending, tick, slot, changes)` for economy and validator changes, restore checks skills.
- Data: `resources/maps/greybox_opportunities.tres` (41 opportunities) written by
  `tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd` (rules in
  `tests/flow/opportunity_author.gd`, log `write_opportunities.log`); `greybox_course.tres` refers to it
  (`9_opportunities`). `tests/data/test_course_data.gd` LAYOUT_PROPERTIES += opportunity_set.
- Tests nulling the set on changed copies: race_kit.load_open_course, test_race_determinism short race,
  test_race_simulation (rows emptied). tests/camera is OUT OF SCOPE (an edit was denied; not needed).

## Next actions (in order)
1. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/data/` (expect pass) and `--filter=tests/flow/`
   (test_flow_state sizes/version will fail: racer 270 -> 274 B, snapshot 331 -> 335 (1) / 1165 -> 1181 (4),
   version 2 -> 3; update those tests, incl. the "version 2 refused" case; keep old/new in COMMANDS).
2. Re-pin (TESTING_GUIDE 9.3): test_race_determinism, test_recorded_scripts, tests/app/test_scripted_race_runs
   HEADLESS_FINAL_HASH (check also tests/app, tests/capture, tests/benchmark for pinned race hashes); finish
   ticks/fractions must stay; record the FLOW each of the 14 scripts earns (both rates) in COMMANDS.
3. ARCH 4.22 (or new 4.23): blocks for SkillOpportunity, SkillOpportunitySet, SkillState, SkillActionValidator;
   update blocks FlowConfig (group name), FlowChange, SkillLogEntry, RaceEvents, RacerState, RaceCourse,
   RaceSimulation; add the 4 classes to IMPLEMENTED in tests/architecture/test_interface_document.gd; section 5
   row "FLOW and skills". Run `--filter=tests/architecture/` and `--filter=tests/hygiene/`.
4. Lean suites (budget about 4.6 s over the 55.4 s before): tests/flow/test_skill_opportunities.gd (file equals
   Author.derive, ids unique/stable, proxies exist, groups, every proxy opportunity or Author.excluded and listed
   in FLOW_SYSTEM.md, SkillState verdict constants equal the enum); test_perfect_windows.gd (hand formula per
   handover of session 2: dodge m* = floor(t_s - (J-1) - f_lat); slide T_ls = floor(t_s); train by solving the
   moving near face per tick; 12/18 m/s x 60/120; first/last tick paid 15 at the clearance tick; one before ->
   outside_window; one after -> hit); test_perfect_rules.gd (all reasons incl. duplicate, not_cleared,
   meter_full_combo_only; one perfect_action event per grant; E1/E2 10 s on a fixture course whose opportunities
   are out of reach; E3 restore+replay and racer moved back = duplicate; payment only at clearance; speed change
   after start not re-judged). Place racers by restore (s, lanes, forward_speed v; speed_scales v/12).
   LONG_TESTS: every opportunity x 12/15/18 x both rates with every window tick swept by the real integrator on a
   field of the opportunity's own proxies; default: window edges only.
5. Tool tests/flow/windows_tool.gd -> WINDOWS.md (logged run). Docs: FLOW_SYSTEM.md section 14 (authoring,
   formula, reasons, non-opportunity table, tunables rows, update "no source exists"), TD-048 in
   TECHNICAL_PLAN.md (window rule + speed change decision), DEVELOPMENT_STATUS task log row, KNOWN_ISSUES if any.
   Full `tools/dev/run_tests`: run_msec after (< 60 s); COMMANDS.md 4.x.

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). Blocker s +-0.5, lat +-1.0, h 0..3; overhead s +-0.2, h 1..3; train 202 (row 19, s 424) delta_s -24
over 2 s, returns, start 0.5 s; its target lanes 1/3 have overheads 191/193 at 420 (separate opportunities).
Racers start at s 0 at rest. run_msec before = 55389 (93 suites, 752 tests).
