# Handover: 02-perfect-dodge-slide (end of session 5; returned `partial` on the supervisor's 75 % wrap-up)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State (all on disk, uncommitted; evidence COMMANDS.md sections 1 to 5.13)
Every deliverable is built, documented and tested; every acceptance criterion is met as far as the tools allow.
- Code: SkillOpportunity(+Set), SkillState, SkillActionValidator, FlowConfig +3, FlowChange PERFECT_ACTION,
  RaceEvents perfect_action, RaceCourse.opportunity_set, RacerState.skills, SNAPSHOT_VERSION 3, data
  `resources/maps/greybox_opportunities.tres` (41) by `tests/flow/write_opportunities.gd`.
- Re-pin (COMMANDS 3.6/4.4); FINISHES anchor; `script_flow.gd` 28/28 same finish, 0 FLOW (4.5).
- `windows_tool.gd` -> WINDOWS.md: 41 opportunities, 52 lane pairs, 312/312 hold (5.8).
- Docs: FLOW_SYSTEM 14, TD-048, ARCHITECTURE (4.4/4.6/4.16/4.22, 4.23, section 5), TESTING_GUIDE (note, 9.1,
  9.3, 9.7), KNOWN_ISSUES KI-066 (+ count note, section H row), DEVELOPMENT_STATUS Phase 02 row.
- Final runs (5.11-5.13): import exit 0 clean; long flow 50 / race 72 pass; full default run exit 0, 96 suites,
  766 tests, failed=0, run_msec=58690 (before 55389; KI-066: 1.3 s margin).

## Next action (session 6)
No build work is left. Verify only: `tools/dev/import`, then `tools/dev/run_tests` (expect exit 0, 96 suites,
766 tests, failed=0, run_msec < 60000); append the result as COMMANDS 6.x; if green, return status complete.
Optional cosmetic: re-wrap the long line of docs/FLOW_SYSTEM.md 14.7 ("of a dodge, at 12, 15 and 18 m/s ...").
For later tasks: KI-066 (the next Phase 02 task that adds tests needs a saving of the default run first).

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). 22 slides, 19 dodges (8 one direction, 11 two). run_msec before 55389, after 58690.
