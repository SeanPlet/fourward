# Handover: 02-perfect-dodge-slide (end of session 4, wrap-up at 75 % context)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State (all on disk, uncommitted; evidence COMMANDS.md sections 1 to 4.10)
DONE and tested:
- Code of sessions 1-3: SkillOpportunity(+Set), SkillState, SkillActionValidator, FlowConfig +3, FlowChange
  PERFECT_ACTION, RaceEvents perfect_action, RaceCourse.opportunity_set, RacerState.skills, SNAPSHOT_VERSION 3,
  data `resources/maps/greybox_opportunities.tres` (41) by `tests/flow/write_opportunities.gd`.
- `tests/flow/test_flow_state.gd` on layout v3 (passes). Re-pin done (determinism, recorded scripts incl. new
  `FINISHES` + `check_finish`, tests/app HEADLESS_FINAL_HASH): `--filter=tests/race/` 69 pass, tests/app suite pass.
- Tool `tests/flow/script_flow.gd -- --out=<file>`: 28/28 same finish, 0 FLOW (log `script_flow.log`, COMMANDS 4.5).
- `tests/flow/perfect_kit.gd` + `test_perfect_windows.gd` (2 default + 1 LONG, pass) + `test_perfect_rules.gd`
  (7 pass).
- docs/FLOW_SYSTEM.md section 14 (+ state paragraph, 3 tunable rows, section 13 row removed) and TD-048 in
  docs/TECHNICAL_PLAN.md: WRITTEN.
NOT RUN: `tests/flow/test_skill_opportunities.gd` (written; checks rows "| id | reason |" of FLOW_SYSTEM 14.2).

## Next actions (in order)
1. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/flow/` (fix test_skill_opportunities if needed).
2. ARCHITECTURE: section 4.22 (or new 4.23) gdscript blocks for SkillOpportunity, SkillOpportunitySet,
   SkillState, SkillActionValidator (copy declarations from the scripts); update blocks of FlowChange (Kind
   PERFECT_ACTION), RaceEvents (PERFECT_ACTION, 16 types), RacerState (skills), RaceCourse (opportunity_set),
   RaceSimulation (SNAPSHOT_VERSION 3, step order); section 5 row "FLOW and skills". Add the 4 classes to
   IMPLEMENTED in tests/architecture/test_interface_document.gd. Run `--filter=tests/architecture/`,
   `--filter=tests/hygiene/`, `--filter=tests/data/`.
3. Windows tool `tests/flow/windows_tool.gd -- --out=res://development/autonomy/evidence/02-perfect-dodge-slide/WINDOWS.md`
   (reuse `_check_course_windows` logic of test_perfect_windows: per opportunity x 12/15/18 x 60/120:
   s0 = approach_s + OFFSET*step, tick0 = floor(s0/step), last = validator.last_safe_offset(...,100000),
   window [last-W+1, last] in race ticks / s, every tick swept by PerfectKit.sweep = clear, last+1 = hit);
   write a markdown table, print a summary; record in COMMANDS.
4. TESTING_GUIDE 9.3: paragraph "The re-pin of task 02-perfect-dodge-slide" (old/new in COMMANDS 3.6/4.4,
   FINISHES anchor, script_flow tool) + tool rows in the commands table; DEVELOPMENT_STATUS Phase 02 task log row;
   KNOWN_ISSUES if any.
5. Full `tools/dev/import` + `tools/dev/run_tests`: run_msec after (< 60 s; before 55389), COMMANDS 5.x.

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). Blocker s +-0.5, lat +-1.0, h 0..3; overhead s +-0.2, h 1..3; train 202 (row 19, s 424) delta_s -24
over 2 s, returns, start 0.5 s. Author free_lanes order [-1, +1] so press_of dodges LEFT first. place() needs a
race without attempts that start after the new tick (restore `placed` first). run_msec before = 55389.
