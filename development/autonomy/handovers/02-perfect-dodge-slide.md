# Handover: 02-perfect-dodge-slide (session 4, in progress)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State (evidence: COMMANDS.md sections 1 to 4.x)
Session 4 done so far (all on disk, uncommitted):
- `tests/flow/test_flow_state.gd` takes layout v3 (274 B racer, 335/1181 snapshots, versions 1 and 2 refused).
- Re-pin done (TESTING_GUIDE 9.3): `tests/race/test_race_determinism.gd`, `tests/race/test_recorded_scripts.gd`
  (PINNED + new `FINISHES` table + `check_finish`), `tests/app/test_scripted_race_runs.gd` HEADLESS_FINAL_HASH.
  `--filter=tests/race/` 69 passed (COMMANDS 4.6). tests/app NOT run yet.
- Tool `tests/flow/script_flow.gd -- --out=<file>`: 28 runs same finish with/without opportunities, 0 FLOW
  earned, all records outside_window; log `script_flow.log` (COMMANDS 4.5).

Code from sessions 1-3 (see COMMANDS 3.x): SkillOpportunity(+Set), SkillState, SkillActionValidator (API:
Verdict, NO_TICK, OUTCOMES, REASON_*, window_ticks, horizon_ticks, opportunity_count/at, index_of, changes,
last_safe_offset(id, racing_tick, s, speed, lane, target_lane, horizon), after_movement(...)); FlowConfig +3
values; FlowChange.Kind.PERFECT_ACTION; RaceEvents PERFECT_ACTION; RaceCourse.opportunity_set; RacerState.skills;
RaceSimulation SNAPSHOT_VERSION 3; data `resources/maps/greybox_opportunities.tres` (41) written by
`tests/flow/write_opportunities.gd` with rules `tests/flow/opportunity_author.gd`.

## Next actions (in order)
1. `--filter=tests/app/test_scripted_race_runs` (expect pass with new hash).
2. ARCH 4.22/4.23 blocks (SkillOpportunity, SkillOpportunitySet, SkillState, SkillActionValidator; update
   FlowConfig, FlowChange, SkillLogEntry, RaceEvents, RacerState, RaceCourse, RaceSimulation); IMPLEMENTED in
   tests/architecture/test_interface_document.gd; section 5 row. Run tests/architecture/ and tests/hygiene/.
3. New lean suites (budget ~4.6 s): test_skill_opportunities.gd, test_perfect_windows.gd, test_perfect_rules.gd
   (see plan in COMMANDS/handover of session 3: hand formula dodge m* = floor(t_s - (J-1) - f_lat); slide
   T_ls = floor(t_s); train by moving near face; place racers by restore).
4. windows tool -> WINDOWS.md; FLOW_SYSTEM.md section 14; TD-048; DEVELOPMENT_STATUS row; TESTING_GUIDE 9.3
   paragraph on this re-pin; full run_tests (run_msec after < 60 s).

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). Blocker s +-0.5, lat +-1.0, h 0..3; overhead s +-0.2, h 1..3; train 202 (row 19, s 424) delta_s -24
over 2 s, returns, start 0.5 s; its target lanes 1/3 have overheads 191/193 at 420 (separate opportunities).
Racers start at s 0 at rest. run_msec before = 55389 (93 suites, 752 tests).
