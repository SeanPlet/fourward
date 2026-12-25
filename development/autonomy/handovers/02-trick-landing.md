# Handover: 02-trick-landing (end of session 2; returned `partial`)

## Goal
One marked launch (ramp of the ground profile) + eligible landing surface on the greybox course; trick (10, 0.30 s
window, offset after take-off as data), perfect landing (15, last seconds_to_ticks(0.15) ticks before contact),
LAUNCH group cap 25 / group cap 40; landing penalty (TD plan value); JUMP_CONTEXT airborne priority
(landing > trick; one action per press; ground = Phase 01 jump; JUMP never tricks); camera V2/V3 at apex; docs.

## State on disk (all uncommitted; evidence COMMANDS.md sections 1 to 3)
- DONE movement layer: `scripts/movement/launch_ramp.gd` (LaunchRamp), `ground_profile.gd` (ramps_from_s,
  ramps_to_s, set_ramps, get_ramps, ramp_under), `movement_integrator.gd` (LAUNCHED = 1 << 12;
  step_on_course(..., ground: GroundProfile = null) uses only its ramps; `_follow_ramp`, `_launch` sub-tick
  take-off; airborne racers land on a ramp surface; hot-path checks inlined = the KI-066 saving).
- DONE ARCH blocks of GroundProfile, LaunchRamp (new), MovementIntegrator; LaunchRamp in IMPLEMENTED of
  tests/architecture/test_interface_document.gd. New suite `tests/movement/test_launch_ramp.gd` (6 tests, pass).
- Last full run (COMMANDS 3.7): run_msec=55986 (59215 before, ~3.2 s saved), 787 tests, failed=1 = a 101-column
  line of test_launch_ramp.gd, since fixed (hygiene + the suite re-run: exit 0). Final `tools/dev/import` of
  session 2: exit 0 (COMMANDS 3.9). A clean full run of this tree was NOT repeated (supervisor wrap-up at 76 %
  context): do it first next session.
- No data uses ramps yet; no flow code changed; no race pin changed yet.

## Design (decided; build next)
- Only a lip crossing on the ground is a launch; a jump on the ramp is an ordinary jump (no trick, no penalty).
- Data: new flow Resource `scripts/flow/launch_opportunity.gd` (LaunchOpportunity: ramp: LaunchRamp (its id = the
  trick id), landing_id, landing_lanes, landing_start_s, landing_end_s, trick_offset_seconds 0.05, group_id;
  TRICK_ACTION_CODE 5, LANDING_ACTION_CODE 6; problems(); lands_on()) in `SkillOpportunitySet.launches`
  (ids unique with the opportunities). Greybox: ramp lane 0, s 642 -> lip 648, H 0.8, v 10; landing lanes 0-4,
  s 648-672 (resources/maps/greybox_opportunities.tres). RaceCourse problems: no proxy reach / anchor on a ramp,
  landing beyond the lip and before the finish. RaceSimulation.setup builds `_ground` (GroundProfile with the
  ramps, null without launches) and passes it to step_on_course.
- FlowConfig (+ flow_config.tres + tests/data/test_flow_defaults.gd rows: 32 -> 37, pack test "twenty six" -> 30):
  trick_flow 10, perfect_landing_flow 15, trick_window_seconds 0.3, landing_window_seconds 0.15 (01 "Perfect
  actions" rows); landing_penalty_speed_factor 0.85 (plan value, new TD-050 in docs/TECHNICAL_PLAN.md; check the
  last TD number first). Problems for each.
- `scripts/flow/launch_state.gd` (LaunchState: launch_id, take_off_tick, trick_tick, landing_tick, contact_tick,
  missed_tick; NONE = -1; clear, copy_from, write_to (6 x s64), read_from with range checks) as
  `RacerState.launch` after skills -> RaceSimulation.SNAPSHOT_VERSION 5; restore checks the launch id and ticks.
- `scripts/flow/launch_judge.gd` owned by SkillActionValidator (validator API: take_air_press(tick, slot, launch,
  motion, flow) -> bool; after_movement gains `launch: LaunchState` after `skills`; launch_count/launch_at/
  launch_index_of; trick_ticks/landing_ticks; contact_tick(tick, motion)).
  Before movement (race, racing, launch open, JUMP_CONTEXT pressed): C = predicted contact (replicate the integrator
  air step exactly: h = h + (v*dt - gh); v -= gv; contact when v <= 0 and h_start >= 0 and h <= 1e-9);
  landing window [C-W+1, C] & landing free -> landing (store landing_tick, contact_tick); elif trick window
  [T+off, T+off+L-1] (off = seconds_to_ticks(offset)) & trick free -> trick; elif in a window -> record
  `duplicate`; else record `outside_window` (outcome `trick`), missed_tick = t. Taken press: race masks
  JUMP_CONTEXT out of a scratch InputFrame for the movement. JUMP is never looked at.
  After movement: LAUNCHED without harm -> open (launch id from ramp_under(s0, nearest_lane(lateral0))). Open +
  harm -> records `hit`, close. Open + LANDED -> trick granted if taken (SkillEvent.skill(key, group, LAUNCH, 10));
  landing: eligible + taken -> 15; eligible + none -> forward_speed *= factor, reason outside_window (missed_tick)
  or no_press, record outcome `landing_penalty` + event; not eligible -> `not_eligible`; close. Finish clears it.
- Events: `perfect_action` with tags `trick` / `perfect_landing` (magnitude = trick id / landing id); new
  `skill_missed` (tags trick|perfect_landing, outside_window; at resolution when not taken and missed_tick set)
  and `landing_penalty` (magnitude landing id, tag reason): FlowChange.Kind SKILL_MISSED, LANDING_PENALTY and
  RaceEvents ORDER/FLOW_TYPES appended (check tests that count 21 types).
- Race step hot path: also inline `_decide_queued` / `_add_flow_events` early-outs if more time is needed.

## Next actions (in order)
1. `tools/dev/run_tests` full: expect exit 0 and ~56 s; record in COMMANDS.md 3.9.
2. Flow data + FlowConfig + LaunchState + judge + validator + race integration + events; tests in tests/flow
   (start the racer near the launch by Kit.write_state to keep the run cheap) at 60/120 and 12/18 m/s: windows
   first/last tick, outside, no credit before landing / after hit, landing penalty, caps 25/40 at every tier,
   spam (every tick across the launch; 10 s JUMP_CONTEXT+JUMP on flat = 0), priority overlap on a fixture launch,
   ground JUMP_CONTEXT = jump, lane change in the trick window, E3 restore.
3. Course data (.tres) + structure test (tests/data/test_course_data.gd or tests/flow), safe options with ramp,
   visuals (scripts/environment/course_visuals.gd ramp + drop) + proxy-vs-mesh test, camera V2/V3 at the apex
   (read docs/plans/PHASE_01.md 4.3 and tests/camera/test_stable_view.gd).
4. Re-pin race pins (SNAPSHOT 5 + idle racers may now launch: tests/race/test_recorded_scripts.gd PINNED,
   test_race_determinism.gd PINNED, tests/app, tests/capture) with old/new values; the 14 scripts' FINISHES
   must stay. Docs: FLOW_SYSTEM section 16, ARCH 4.3 (InputFrame comment), 4.10 row, 4.25 new section, 5 row,
   TD-050 (penalty 0.85, priority, placement, offset), TESTING_GUIDE (launch_place_tool row), DEVELOPMENT_STATUS
   task-log row, KNOWN_ISSUES KI-066 (59215 -> ~56 s); update scripts/core/input_frame.gd JUMP_CONTEXT comment.
5. Final `tools/dev/import` + `tools/dev/run_tests` into COMMANDS.md.
