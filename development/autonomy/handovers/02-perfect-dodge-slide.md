# Handover: 02-perfect-dodge-slide (end of session 6; returned `complete`)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State (all on disk, uncommitted; evidence COMMANDS.md sections 1 to 6.5)
Every deliverable is built, documented and tested; every acceptance criterion is met as far as the tools allow.
- Code: SkillOpportunity(+Set), SkillState, SkillActionValidator, FlowConfig +3, FlowChange PERFECT_ACTION,
  RaceEvents perfect_action, RaceCourse.opportunity_set, RacerState.skills, SNAPSHOT_VERSION 3, data
  `resources/maps/greybox_opportunities.tres` (41) by `tests/flow/write_opportunities.gd`.
- Re-pin (COMMANDS 3.6/4.4); FINISHES anchor; `script_flow.gd` 28/28 same finish, 0 FLOW (4.5).
- `windows_tool.gd` -> WINDOWS.md: 41 opportunities, 52 lane pairs, 312/312 hold (5.8).
- Docs: FLOW_SYSTEM 14, TD-048, ARCHITECTURE (4.4/4.6/4.16/4.22, 4.23, section 5), TESTING_GUIDE (note, 9.1,
  9.3, 9.7), KNOWN_ISSUES KI-066 (+ count note, section H row), DEVELOPMENT_STATUS Phase 02 row.
- Session 6: verified (import exit 0 clean; full run 58403), re-wrapped the long line of FLOW_SYSTEM 14.7, fixed
  the stale comment "section 14.8" -> "14.7" in `tests/flow/script_flow.gd`; import exit 0 clean; final full run
  exit 0, 96 suites, 766 tests, failed=0, run_msec=58850 (COMMANDS 6.5). KI-066, the status row and section H
  row now quote the four runs of the final code (58798, 58690, 58403, 58850).

## Next action
None for this task. For later tasks: KI-066 (the default run has 1.2 to 1.6 s left below 60 s; the next Phase 02
task that adds tests needs a saving of the default run first; candidates `test_recorded_scripts.gd` 8.3 s,
`test_no_tunnelling.gd` 5.8 s, `test_recovery.gd` 4.4 s).

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). 22 slides, 19 dodges (8 one direction, 11 two). run_msec before 55389, after 58850.
