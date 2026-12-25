# Handover: 02-perfect-dodge-slide (session 3, supervisor checkpoint at 65 % context)

## Goal
Perfect dodge / perfect slide as the first FLOW sources (task prompt is binding; plan sections 3, 4.1, 4.4).

## State at this checkpoint (session 3) — code edited, NOT yet imported/tested after the edits
Session 3 ran `tools/dev/import` once at its start (exit 0, no SCRIPT ERROR / Parse Error; registered FlowConfig,
SkillActionValidator, SkillLogEntry, SkillState) — before the edits below. Not yet in COMMANDS.md (add as 3.1).

Edited in session 3 (all unverified until the next import + tests):
- `scripts/flow/flow_config.gd`: doc comment; export group renamed "Pack values (01 FLOW economy; Boost and
  Overdrive; Perfect actions)" (ARCH 4.22 block line 2454 still has the old group name: update, not compared).
- `resources/flow/flow_config.tres`: perfect_dodge_flow 15, perfect_slide_flow 15, perfect_window_seconds 0.2.
- `tests/data/test_flow_defaults.gd`: const PERFECT; 3 rows (21 rows, 20 pack values, test renamed
  `test_the_pack_values_are_the_twenty_of_01`); problem cases perfect_dodge_flow -1, perfect_window_seconds 0.
- `scripts/flow/flow_change.gd`: Kind.PERFECT_ACTION appended (amount = opportunity id, cause = kind tag).
- `scripts/race/race_events.gd`: PERFECT_ACTION &"perfect_action" appended to ORDER and FLOW_TYPES + doc.
- `tests/race/test_race_events.gd`: catalogue test renamed `..._sixteen_types_...`, expects "perfect_action".
- `scripts/race/race_course.gd`: `@export var opportunity_set: SkillOpportunitySet = null` after anchors;
  `_opportunity_problems(proxies)` appended at the END of problems() (course_id, set problems, s inside
  0..finish, proxy route == opportunity route).
- `scripts/race/racer_state.gd`: `var skills: SkillState` after flow; copy/write/read.
- `scripts/race/race_simulation.gd`: SNAPSHOT_VERSION 3; `_ACTIONS`; `_validator` built in setup after
  `_flow`; in step saves lateral0, lane_from0, lane_to0, moves0, protected0 (lane_from0/lane_to0/moves0 now
  UNUSED -> delete them); `judged = racing and (bits & _ACTIONS or skills.resolved.has(0))` ->
  `_validator.after_movement(tick, racing_tick, slot, skills, flow, motion, bits, s0, lateral0, lane_from0,
  lane_to0, moves0, protected0)` — WRONG ARITY: the new signature is
  `after_movement(tick, racing_tick, slot, skills, flow, motion, bits, s0, lateral0, protected0)`: FIX FIRST.
  `_add_flow_events(pending, tick, slot, changes)` called with `_flow.changes()` and, if judged,
  `_validator.changes()`. restore refuses skill entries of unknown opportunities or start_tick > tick.
- `scripts/flow/skill_action_validator.gd` REWRITTEN: after_movement(10 args); `_start_slide` (match lanes =
  nearest_lane(lateral0) OR motion.lane_to; lateral profile = lateral0 at boundary 0, then the after-tick lane
  change with moves = done - 1); `_start_dodge` (direct: from nearest_lane(lateral0), low_until =
  slide_ticks_left+1; queued: start tick+1, s = motion.s, low_until = slide_ticks_left); `_dodge_profile`,
  `_set_profile`, `_judge(index, racing_tick, s, speed, low_until, skip_id, horizon)`, `_first_contact`,
  `_lateral_at` (boundary 0 override), `_add`, `_resolve`, `_grant` (appends PERFECT_ACTION change; reasons
  duplicate / ledger_full / invalid / meter_full_combo_only / granted; sets `_multiplier`), `_record_duplicate`,
  `_record` (multiplier). Public: Verdict, NO_TICK, OUTCOME_*, OUTCOMES, REASON_*, _init, window_ticks,
  horizon_ticks, opportunity_count, opportunity_at, index_of, changes, last_safe_offset(id, racing_tick, s,
  speed, lane, target_lane, horizon), after_movement.
- `scripts/flow/skill_state.gd`: VERDICT_IN_WINDOW 0, VERDICT_LATE 2; read_from also refuses safe != -1 and
  safe < start, LATE with a safe tick, IN_WINDOW without.
- `scripts/flow/skill_log_entry.gd`: comments only (key/group/outcome/reason/multiplier also for perfect actions).

## Next action (in order)
1. Fix the after_movement call in race_simulation.gd (drop lane_from0, lane_to0, moves0). `tools/dev/import`.
2. Tool `tests/flow/write_opportunities.gd` -> `resources/maps/greybox_opportunities.tres` (SkillOpportunitySet,
   course_id greybox_01): overhead -> SLIDE (lanes [its lane], no targets); full/scheduled blocker -> DODGE when an
   adjacent lane of its row is free (target_lanes = those free adjacent lanes); id = group = proxy id;
   approach_s = reach_start - 12 m; clearance_s = reach_end. 41 opportunities (22 slide, 19 dodge incl. 202).
   Not opportunities (FLOW_SYSTEM.md table with reasons): 24 low barricades + gap 142 (authored safe option is a
   jump; 01 has no perfect jump), blockers 110, 124, 290, 294 (no free adjacent lane). Reference from
   greybox_course.tres (`opportunity_set = ExtResource(...)`); test_course_data LAYOUT_PROPERTIES +=
   "opportunity_set"; race_kit.load_open_course sets opportunity_set = null; test_race_determinism short-race
   (rows emptied) must set it null. Check how the tool can be run (see other tools/*.gd in tests, e.g.
   tests/race/record_scripts.gd and how COMMANDS of earlier tasks ran them).
3. ARCH: blocks for SkillOpportunity, SkillOpportunitySet, SkillState, SkillActionValidator (section 4.22 or new
   4.23), update FlowChange/RaceEvents/RacerState/RaceCourse/RaceSimulation/SkillLogEntry blocks; add the 4
   classes to IMPLEMENTED of tests/architecture/test_interface_document.gd. Run `--filter=tests/architecture/`.
4. Suites (lean! budget ~4.6 s): tests/flow/test_skill_opportunities.gd (data: unique ids, existing proxies,
   group, every hazard opportunity or listed); tests/flow/perfect_kit.gd (place racer via restore: s, lane,
   forward_speed v, speed_scales v/12); test_perfect_windows.gd (hand formula: dodge m* = floor(t_s - (J-1) -
   f_lat), t_s = (near_face - 0.3 - s0)/(v dt), J = first j with 2.2 j/L >= 1.3, f_lat = (1.3 - 2.2(J-1)/L)/(2.2/L);
   slide T_ls = k + floor(t_s); scheduled blocker by solving front = near_face(t) per tick; cases 12/18 m/s x
   60/120 for 82 (or 242), 202, 42; first/last window tick paid 15 at the clearance tick; one before ->
   outside_window 0 FLOW; one after last safe -> hit); test_perfect_rules.gd (every reason, one perfect_action
   event per grant, E1 weave + E2 spam 10 s on a fixture course whose only opportunities lie beyond reach, E3
   restore/replay + racer moved back = duplicate, payment only at clearance, speed change after start not
   re-judged (TD-048)). Full window sweep for all 41 x 12/15/18 x both rates behind LONG_TESTS; default: window
   edges with the real integrator on a hazard field of the opportunity's own proxies.
5. Tool tests/flow/windows_tool.gd -> WINDOWS.md (logged run). Re-pins (SNAPSHOT_VERSION 3, racer 274 B,
   snapshot 335/1181; test_flow_state sizes/version, test_race_determinism, test_recorded_scripts,
   tests/app/test_scripted_race_runs HEADLESS_FINAL_HASH) with old/new values; 14 scripts' finish ticks
   unchanged + FLOW they earn. Docs: FLOW_SYSTEM.md section 14 (+ tunables rows, table of non-opportunities),
   TD-048 in TECHNICAL_PLAN.md, ARCH section 5 row, DEVELOPMENT_STATUS task log row; run_msec after (< 60 s);
   COMMANDS.md sections 3.x with every command and output.

## Facts (fixed)
lanes centre (lane-2)*2.2; racer 0.6 x 0.6, standing 1.8, sliding 0.7; L = 10/19, S = 42/84, W = 12/24
(60/120). Blocker s +-0.5, lat +-1.0, h 0..3; overhead s +-0.2, h 1..3; train 202 (row 19, s 424) delta_s -24
over 2 s, returns, start 0.5 s; its target lanes 1/3 have overheads 191/193 at 420 (separate opportunities).
Racers start at s 0 at rest. run_msec before = 55389 (93 suites, 752 tests).
