# Handover: 02-trick-landing (session 3; supervisor checkpoint at 66 % context)

## Goal
One marked launch (ramp of the ground profile) + eligible landing surface on the greybox course; trick (10, 0.30 s
window, offset after take-off as data), perfect landing (15, last seconds_to_ticks(0.15) ticks before contact),
LAUNCH group cap 25 / group cap 40; landing penalty (TD plan value); JUMP_CONTEXT airborne priority
(landing > trick; one action per press; ground = Phase 01 jump; JUMP never tricks); camera V2/V3 at apex; docs.

## State on disk (all uncommitted; evidence COMMANDS.md sections 1 to 4.1)
- DONE movement layer (session 2): `scripts/movement/launch_ramp.gd` (LaunchRamp), `ground_profile.gd`
  (ramps_from_s, ramps_to_s, set_ramps, get_ramps, ramp_under), `movement_integrator.gd` (LAUNCHED = 1 << 12;
  step_on_course(..., ground: GroundProfile = null) uses only its ramps; `_follow_ramp`, `_launch`; airborne racers
  land on a ramp surface). ARCH blocks GroundProfile, LaunchRamp, MovementIntegrator done; LaunchRamp in IMPLEMENTED
  of tests/architecture/test_interface_document.gd. Suite tests/movement/test_launch_ramp.gd (6 tests).
- Session 3: `tools/dev/run_tests` full run of that tree: exit 0, 99 suites, 787 tests, 0 failed,
  **run_msec=55994** (COMMANDS 4.1). This is the "before" baseline of the flow work (task start was 58618, 1.2).
- No data uses ramps yet; no flow/race code changed yet; no race pin changed yet.
- Session 3 DONE (COMMANDS 4.2): new `scripts/flow/launch_opportunity.gd` (LaunchOpportunity: ramp, landing_id,
  landing_lanes, landing_start_s, landing_end_s, trick_offset_seconds 0.05, group_id; TRICK_ACTION_CODE 5,
  LANDING_ACTION_CODE 6; trick_id(), lands_on(route, s, lane) inclusive ends, problems(lane_count)) and
  `scripts/flow/launch_state.gd` (LaunchState: NONE -1, BYTES 48, six s64 fields as below; is_open, clear,
  copy_from, write_to, read_from with range checks). Import exit 0 (both registered); hygiene and architecture
  filters exit 0. Not used yet; no ARCH block yet (add both to ARCH 4.25 and to IMPLEMENTED of
  tests/architecture/test_interface_document.gd when the validator uses them).
- Session 3 DONE (COMMANDS 4.3): FlowConfig trick_flow 10, perfect_landing_flow 15, trick_window_seconds 0.3,
  landing_window_seconds 0.15 (pack group), landing_penalty_speed_factor 0.85 (plan group renamed "Plan values
  (TD-044, TD-049, TD-050), not pack values"), `_launch_problems()`; flow_config.tres; ARCH FlowConfig block;
  tests/data/test_flow_defaults.gd 37 rows / 30 pack values + new launch-problems test; TD-050 written in
  docs/TECHNICAL_PLAN.md (context, items 1 to 3, status "in progress", links) - extend it with items for the
  priority, the windows in ticks, the placement, events/reasons, layout v5, alternatives, consequences. Import,
  tests/data, tests/architecture, tests/hygiene all exit 0. Full default run NOT repeated (wrap-up at 76 %):
  run it first next session (expect ~56 s, 788 tests).
- Still to do: FLOW_SYSTEM section 12 table rows for the five new tunables (and "26 pack values" text -> 30).

## Design (decided; build next) - refinements of session 3 marked NEW
- Only a lip crossing on the ground is a launch; a jump on the ramp is an ordinary jump (no trick, no penalty).
- Data: `scripts/flow/launch_opportunity.gd` (LaunchOpportunity, Resource: ramp: LaunchRamp (ramp.id = trick id),
  landing_id, landing_lanes, landing_start_s, landing_end_s, trick_offset_seconds 0.05, group_id;
  TRICK_ACTION_CODE 5, LANDING_ACTION_CODE 6; problems(lane_count); lands_on(route, s, lane)) in new
  `SkillOpportunitySet.launches: Array[LaunchOpportunity]` (ids unique across opportunities, tricks, landings).
  NEW ids: trick 1001, landing 1002, group 1000 (proxy ids are 10..324). Greybox: ramp lane 0, s 642 -> lip 648,
  H 0.8, launch 10 m/s; landing lanes 0-4, s 648-672 (flight 0.6715 s: lands ~656.1 at 12, ~660.1 at 18 m/s;
  apex 2.3 m). gravity 33.33, jump_speed 10 (TD-028). RaceCourse problems: no proxy reach on the ramp lanes/span or
  inside the landing surface, no anchor on the ramp, landing beyond the lip and before the finish.
  RaceSimulation.setup builds `_ground` (GroundProfile with the ramps; null without launches) -> step_on_course.
- FlowConfig (+ resources/flow/flow_config.tres + tests/data/test_flow_defaults.gd rows 32 -> 37, pack test
  "twenty six" -> 30; ARCH FlowConfig block; FLOW_SYSTEM section 12 table): pack values trick_flow 10,
  perfect_landing_flow 15, trick_window_seconds 0.3, landing_window_seconds 0.15 (01 "Perfect actions" rows);
  plan value landing_penalty_speed_factor 0.85 (new TD-050; TD-049 is the last). Problems for each.
- NEW `scripts/flow/launch_state.gd` (LaunchState, RefCounted): launch_id, take_off_tick, contact_tick,
  trick_tick, landing_tick, missed_tick (NONE = -1); clear, is_open, copy_from, write_to (6 x s64 = 48 bytes),
  read_from with range checks. `RacerState.launch` written after skills -> RaceSimulation.SNAPSHOT_VERSION 5
  (tests/flow/test_flow_state.gd:137 checks 4); restore checks launch id (validator.launch_index_of) and ticks.
- NEW contact tick predicted ONCE at take-off (after the movement of the LAUNCHED tick), replicating the integrator
  air step exactly: h_start = h; h = h + (v * dt - gh); v = v - gv; contact in the first tick with v <= 0 and
  h_start >= 0 and h <= MovementIntegrator.LANDING_TOLERANCE (floor 0); limit ~10 s of ticks, else NONE.
  At the real LANDED tick the landing press counts if tick - landing_tick < W (W = seconds_to_ticks(0.15):
  9 / 18), trick window [T + off, T + off + L - 1] (off = seconds_to_ticks(0.05) = 3 / 6, L = 18 / 36).
- NEW validator API (keep `after_movement` unchanged; it is called only by the race): launch_count, launch_at,
  launch_index_of, trick_ticks, landing_ticks, trick_offset_ticks(index), take_air_press(tick, slot, launch,
  flow) -> bool (before the movement), after_launch(tick, slot, launch, flow, motion, bits, s0, lateral0)
  (after the movement and crash rules), launch_changes() -> Array[FlowChange]; a private `_begin(tick, slot)` clears
  the launch change list once per (tick, slot). Judge code may live in `scripts/flow/launch_judge.gd` owned by the
  validator (composition) to keep files small.
- Press (race step, before movement, only if racing and launch open and JUMP_CONTEXT in pressed): landing window
  [C-W+1, C] and landing free -> landing_tick = t; elif trick window and trick free -> trick_tick = t; elif inside a
  used window -> record `duplicate` (outcome of that window); else record `outside_window` (outcome `trick` if
  t <= trick window end, else `perfect_landing`), missed_tick = t, change SKILL_MISSED. A taken press is masked out
  of a scratch InputFrame for the movement (else the jump buffer would jump on the landing tick); presses not taken
  and every JUMP press go to the movement unchanged (Phase 01 buffer). JUMP is never looked at.
- After movement: LAUNCHED without harm -> open (launch id from ramp_under(route, s0, nearest_lane(lateral0)) ->
  launch with that ramp), predict C. Open + harm (also LANDED with harm in one tick) -> records `trick` and
  `perfect_landing` reason `hit`, no penalty, close. Open + LANDED: trick taken -> grant SkillEvent.skill(trick key,
  group, RewardGroup.Kind.LAUNCH, trick_flow) (record `trick` granted / meter_full_combo_only / economy reasons;
  change PERFECT_ACTION tag `trick`), else record `trick` `no_press`; landing eligible (lands_on) + taken in window
  -> grant 15 (change PERFECT_ACTION tag `perfect_landing`); eligible + none -> motion.forward_speed *= 0.85, record
  `landing_penalty` reason `no_press`, change LANDING_PENALTY (magnitude landing id); not eligible -> record
  `perfect_landing` `not_eligible`, no penalty; close. Finish clears the launch.
- Penalty cost by the closed form of the eased acceleration (rate 4/s): 0.15 v / 4 = 0.45 m at 12, 0.675 m at 18.
- Events: FlowChange.Kind SKILL_MISSED, LANDING_PENALTY appended; RaceEvents SKILL_MISSED &"skill_missed",
  LANDING_PENALTY &"landing_penalty" appended to ORDER and FLOW_TYPES (grep tests that count 21 types).
- Visuals: scripts/environment/course_visuals.gd builds batches via `_add_box(batch, s0, s1, lateral0, lateral1,
  ...)` and proxy meshes via `_box_mesh`; tests/environment/test_course_visuals.gd compares
  `node.global_transform * mesh.get_aabb()` (`_world_bounds`) with the data box. Add a ramp wedge node and a landing
  zone node from the launch data + a test comparing their bounds.

## Next actions (in order)
1. DONE (LaunchOpportunity, LaunchState, FlowConfig values). First: `tools/dev/run_tests` full, into COMMANDS 5.1.
2. SkillOpportunitySet.launches (+ ARCH block);
   validator launch API + judge; RacerState.launch; RaceSimulation (_ground, press masking, after_launch, finish,
   restore checks, SNAPSHOT 5); FlowChange/RaceEvents types. Then tests/flow/test_trick_landing.gd (place the
   racer near the launch by Kit.write_state; 60/120 and 12/18 m/s): window first/last tick, outside, no credit
   before landing / after hit, penalty, caps 25/40 at every tier, spam (every tick across the launch; 10 s
   JUMP_CONTEXT+JUMP on flat = 0), priority overlap on a fixture launch, ground JUMP_CONTEXT = jump, lane change in
   the trick window, E3 restore, arc same in two runs and both rates.
3. Course data (.tres: launches in greybox_opportunities.tres) + structure test + safe options; visuals + test;
   camera V2/V3 at the apex (docs/plans/PHASE_01.md 4.3; tests/camera/test_stable_view.gd).
4. Re-pin race pins (tests/race/test_recorded_scripts.gd PINNED, test_race_determinism.gd PINNED, tests/app,
   tests/capture) with old/new values; the 14 scripts' FINISHES must stay. Docs: FLOW_SYSTEM section 16 (+ 12, 13),
   ARCH 4.3 InputFrame comment, 4.10 row, new 4.25, 5 row; TD-050 (penalty 0.85, priority, placement, offset);
   TESTING_GUIDE (launch_place_tool row); DEVELOPMENT_STATUS task-log row; KNOWN_ISSUES KI-066; input_frame.gd
   JUMP_CONTEXT comment.
5. Final `tools/dev/import` + `tools/dev/run_tests` into COMMANDS.md.
