# Handover: 02-perfect-dodge-slide (session 1)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State (session 1)
- Read: PHASE_02 plan, FLOW_SYSTEM.md, 01, ARCHITECTURE 4.x/5, TD-033/044-047, race_simulation, movement
  integrator, hazard_field, race_course, greybox_course.tres, obstacles, flow scripts, flow_kit, race_kit,
  recording_pilot, test_recorded_scripts, test_course_safe_options, test_flow_defaults, default_table.
- No code written before this handover. `run_msec` before: not yet measured in this task (last known 56641
  from 02-flow-meter-boost).

## Design (decided; implement exactly)
- `SkillOpportunity` (scripts/flow, Resource): id, action (enum DODGE=0, SLIDE=1), route_id, approach_s,
  clearance_s, lanes (hazard lanes), target_lanes (dodge: adjacent lanes free in the same row), surfaces
  ([&"ground"]), proxy_ids, group_id; `problems()`. `SkillOpportunitySet` (Resource: course_id,
  opportunities). `RaceCourse.opportunity_set` references `resources/maps/greybox_opportunities.tres`,
  written by tool `tests/flow/write_opportunities.gd` (blocks + scheduled blocker -> DODGE if an adjacent
  lane is free in the same row; overhead -> SLIDE; low, gap and blockers 110, 124, 290, 294 are not
  opportunities -> list in FLOW_SYSTEM.md). id = proxy id, group = id, approach = reach_start - 12 m,
  clearance = reach_end (racer rear s - half_length >= clearance_s).
- Window (TD-048): judged once in the tick the action starts (queued lane shift: the next tick, from the
  state after this tick), from s at the start of that tick and forward speed after it, held constant.
  Hypothetical sweep with HazardField.sweep_entry against the opportunity's proxies (schedule included):
  dodge = standing volume, height 0, lateral profile of the lane change; slide = low for S ticks.
  m_top = first tick the waiting racer would touch; scan m downward to the first safe start: T_ls.
  No contact in horizon -> EARLY. W = seconds_to_ticks(perfect_window_seconds 0.20). d = T_ls - k:
  0..W-1 IN_WINDOW, >= W EARLY, no safe start LATE. Speed changes after the start change nothing of the
  verdict; the real sweep decides hit/clear.
- Resolution each tick after the movement: new attempts first, then harm (any HIT/FELL) -> `hit`, then
  rear >= clearance_s -> IN_WINDOW: grant 15 (FlowConfig perfect_dodge_flow / perfect_slide_flow) through
  FlowEconomy.grant; EARLY/LATE: `outside_window`; slide no longer low before clearance -> `not_cleared`.
  Reasons in SkillLog: granted, meter_full_combo_only, duplicate, outside_window, hit, not_cleared; outcomes
  perfect_dodge / perfect_slide. Matched action on an opportunity that already has an entry -> `duplicate`.
  Unmatched action: no record. Key: SkillActionId(race, slot, opp id, action 1 dodge / 2 slide).
- State: `SkillState` (scripts/flow) in `RacerState.skills` after `flow`: entries (opp id s64, verdict u8,
  resolved bool); empty = 4 bytes -> racer 274, snapshot 335 / 1181; SNAPSHOT_VERSION 3 -> all race pins
  re-pin (test_race_determinism, test_recorded_scripts, tests/app/test_scripted_race_runs
  HEADLESS_FINAL_HASH) and test_flow_state sizes/version.
- Event: `RaceEvents.PERFECT_ACTION` (&"perfect_action") appended after flow_lost; magnitude = opp id,
  tag = perfect_dodge / perfect_slide. Update tests/race/test_race_events.gd catalogue.

## Done in session 1 (stopped by the supervisor at 76 % context)
- Written: `scripts/flow/skill_opportunity.gd` (SkillOpportunity: Action enum, ACTION_CODES [1, 2],
  SURFACE_GROUND, the fields above, `action_code()`, `problems(proxy_ids_of_course: PackedInt64Array,
  lane_count)`), `scripts/flow/skill_opportunity_set.gd` (course_id, opportunities, `problems(...)`: entry
  problems, empty entries, ids that stand twice). Nothing references them yet.
- `tools/dev/import` exit 0, classes registered; `--filter=tests/architecture/` 31/31 and
  `--filter=tests/hygiene/` 7/7 pass (evidence COMMANDS.md section 1). The full default run has not been
  made in this task yet: `run_msec` before is still to be recorded.
- Both new classes still need their blocks in ARCHITECTURE 4.22 (test_interface_document checks blocks
  of classes that exist only where a block exists; add blocks when the API is final).

## Next action (session 2)
1. Run the full `tools/dev/run_tests` first and record `run_msec` before (tree = HEAD plus two unused
   classes; it is the "before" value).
2. Write `scripts/flow/skill_state.gd` (SkillState: entries, write_to/read_from/copy_from, bound 4096),
   `scripts/flow/skill_action_validator.gd` (window + resolution as designed above). Add to FlowConfig the
   pack values perfect_dodge_flow 15, perfect_slide_flow 15, perfect_window_seconds 0.20 (01 table
   "Perfect actions") and to resources/flow/flow_config.tres; rows in tests/data/test_flow_defaults.gd
   (18 -> 21 rows, pack values 17 -> 20). Add `RaceCourse.opportunity_set` and its problems check;
   `RacerState.skills`; RaceSimulation: validator built at setup, run after step_on_course and before
   `_decide_queued`, SNAPSHOT_VERSION 3, PERFECT_ACTION events.
3. Tool `tests/flow/write_opportunities.gd` -> `resources/maps/greybox_opportunities.tres`; reference
   it from greybox_course.tres (one ext_resource line + `opportunity_set = ExtResource(...)`).
4. Suites in tests/flow (hand-computed windows, sweep of every opportunity at 12/15/18 m/s and both
   rates, E1/E2/E3, reasons and events), the WINDOWS.md tool run, re-pins with old/new values, docs.
