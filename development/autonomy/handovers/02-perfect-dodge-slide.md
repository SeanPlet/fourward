# Handover: 02-perfect-dodge-slide (session 5 in progress)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State (all on disk, uncommitted; evidence COMMANDS.md sections 1 to 5.7)
DONE and tested:
- Code of sessions 1-3: SkillOpportunity(+Set), SkillState, SkillActionValidator, FlowConfig +3, FlowChange
  PERFECT_ACTION, RaceEvents perfect_action, RaceCourse.opportunity_set, RacerState.skills, SNAPSHOT_VERSION 3,
  data `resources/maps/greybox_opportunities.tres` (41) by `tests/flow/write_opportunities.gd`.
- Re-pin done (COMMANDS 3.6/4.4); tool `tests/flow/script_flow.gd` (28/28 same finish, 0 FLOW; COMMANDS 4.5).
- Suites: tests/flow 9 suites 48 pass (session 5), incl. test_skill_opportunities (5), test_perfect_rules (7, now
  also checks flow_granted per grant), test_perfect_windows (2 + 1 LONG).
- docs/FLOW_SYSTEM.md section 14, TD-048: WRITTEN. ARCHITECTURE: blocks 4.4/4.6/4.16/4.22 updated, new 4.23
  (4 classes + step order + change table), section 5 row + paragraph: WRITTEN; IMPLEMENTED +4 classes.
- Session 5 runs: architecture 31 pass, data 47 pass, hygiene 7 pass (after wrapping 4 lines of 101 cols).
- Tool `tests/flow/windows_tool.gd` written and run: WINDOWS.md written, 246/246 hold, then extended to every
  dodge direction (PerfectKit.lane_pairs; also in test_perfect_windows): 52 pairs, 312/312 hold (COMMANDS 5.8,
  5.9). FLOW_SYSTEM 14.6/14.7 and TESTING_GUIDE updated for it.

- TESTING_GUIDE: change note, 9.1 rows (data/race/flow/architecture), 9.3 FINISHES row + re-pin paragraph,
  new 9.7 (three FLOW tools): WRITTEN.

## Next actions (in order)
2. DEVELOPMENT_STATUS Phase 02 task log row; KNOWN_ISSUES if any; FLOW_SYSTEM 14.7/14.8 mention windows_tool.
3. Full `tools/dev/import` + `tools/dev/run_tests`: run_msec after (< 60 s; before 55389), COMMANDS 5.x.

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). Blocker s +-0.5, lat +-1.0, h 0..3; overhead s +-0.2, h 1..3; train 202 (row 19, s 424) delta_s -24
over 2 s, returns, start 0.5 s. Author free_lanes order [-1, +1] so press_of dodges LEFT first. place() needs a
race without attempts that start after the new tick (restore `placed` first). run_msec before = 55389.
