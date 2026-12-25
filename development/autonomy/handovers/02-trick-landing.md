# Handover: 02-trick-landing (end of session 4; supervisor wrap-up at 76 % context)

## Session 4 end state (read first)
- DONE: next action 1 below (launch in resources/maps/greybox_opportunities.tres; the writer tool round-trips
  it: `launches=1`, exit 0, diff only the additions; COMMANDS 5.2). Import exit 0.
- Full run after the wiring (evidence `repin_first_run.txt`, COMMANDS 5.3 to be written from it): exit 1,
  run_msec=56518, 99 suites, 788 tests, failed=10, ALL pins of the byte layout or ARCH blocks: race hashes
  (test_race_determinism 4 values, test_recorded_scripts 28, tests/app HEADLESS_FINAL_HASH), test_flow_state
  sizes 339->387, 400->448, 1441->1633 and version 4->5, test_interface_document blocks. No FINISHES failure, no
  hit, tests/movement green. Second process of test_recorded_scripts gave the same 28 new values (in the txt).
- NEW untested helper `tests/flow/launch_kit.gd` (fixture course with launch 501/502/500 in lane 2, ramp
  100..106; race_before_ramp, step_to_take_off, windows by formula, contact_tick, fly, records, paid,
  perfect_events). Not imported/run yet; no suite uses it yet.
- NEXT (in order): (a) second run of tests/race/test_race_determinism; put the new values into PINNED of
  test_race_determinism.gd, test_recorded_scripts.gd and HEADLESS_FINAL_HASH of tests/app/test_scripted_race_runs.gd
  (values in repin_first_run.txt); fix test_flow_state.gd sizes/version (rename the test to version_5);
  (b) ARCH blocks for RacerState, RaceSimulation, RaceEvents, FlowChange, SkillOpportunitySet,
  SkillActionValidator (exact script lines, see the failure list) + new blocks LaunchOpportunity, LaunchState,
  LaunchJudge and IMPLEMENTED entries; (c) then next actions 3 to 5 below.

## Goal
One marked launch (ramp of the ground profile) + eligible landing surface on the greybox course; trick (10, 0.30 s
window, offset after take-off as data), perfect landing (15, last seconds_to_ticks(0.15) ticks before contact),
LAUNCH group cap 25 / group cap 40; landing penalty (TD plan value 0.85); JUMP_CONTEXT airborne priority
(landing > trick; one action per press; ground = Phase 01 jump; JUMP never tricks); camera V2/V3 at apex; docs.

## State on disk (all uncommitted)
- Sessions 1-3 (see COMMANDS 1-4): movement layer (LaunchRamp, GroundProfile ramps, integrator LAUNCHED,
  tests/movement/test_launch_ramp.gd), LaunchOpportunity, LaunchState (48 bytes), FlowConfig values
  (trick_flow 10, perfect_landing_flow 15, trick_window_seconds 0.3, landing_window_seconds 0.15,
  landing_penalty_speed_factor 0.85), tests/data rows, TD-050 (partly written), launch_place_tool.
- Session 4 COMMANDS 5.1: full run of the session-3 tree: exit 0, 99 suites, 788 tests, run_msec=56105 ("before").
- Session 4 code written (import exit 0 after the first five items; NOT yet tested; no COMMANDS entry yet):
  - NEW `scripts/flow/launch_judge.gd` (LaunchJudge, owned by the validator): ground(), launch_count, launch_at,
    index_of, trick_ticks, landing_ticks, trick_offset_ticks, changes(), predict_contact(tick, h, v) (air step of
    the integrator, floor 0, limit 10 s), take_air_press (landing window [C-W+1, C] free -> take; else trick
    window [T+off, T+off+L-1] free -> take; in a used window -> record duplicate; else missed_tick, record
    outside_window, change SKILL_MISSED, outcome trick if t <= trick_last else perfect_landing), after_launch
    (harm -> _close hit; LANDED -> _land; LAUNCHED w/o harm -> open: ramp_under(route, s0, lane(lateral0)), predict
    C), finish_launch (_close finished). _land: trick record (granted / no_press ...), then eligible (lands_on at
    motion.s, nearest lane) + landing press (tick - landing_tick < W) -> grant 15; eligible w/o -> speed *= 0.85,
    record landing_penalty reason no_press (outside_window if missed_tick > trick_last), change LANDING_PENALTY;
    not eligible -> record perfect_landing not_eligible. Each call clears its change list first.
  - `skill_action_validator.gd`: OUTCOME_TRICK/PERFECT_LANDING/LANDING_PENALTY, REASON_NO_PRESS/NOT_ELIGIBLE;
    `_launch_judge` built in _init (also for a null set); delegating API ground, launch_count, launch_at,
    launch_index_of, trick_ticks, landing_ticks, trick_offset_ticks, take_air_press, after_launch,
    finish_launch, launch_changes.
  - `skill_opportunity_set.gd`: `launches: Array[LaunchOpportunity]`; problems: launch problems, ids unique
    across opportunities/tricks/landings, launch group not a hazard group or another launch's.
  - `flow_change.gd`: Kind SKILL_MISSED, LANDING_PENALTY appended. `race_events.gd`: skill_missed,
    landing_penalty appended to ORDER and FLOW_TYPES (23 types) + docs; tests/race/test_race_events.gd updated
    (test renamed `..._twenty_three_types_...`).
  - `racer_state.gd`: `launch: LaunchState` (copy_from, write_to after skills, read_from).
  - `race_simulation.gd`: SNAPSHOT_VERSION 5; `_ground = _validator.ground()`; `_air_input` masks a taken
    JUMP_CONTEXT press; take_air_press before movement (only racing + launch open + JUMP_CONTEXT pressed);
    step_on_course(..., _ground); after_launch after the dodge validator (racing and (open or LAUNCHED));
    finish_launch at the finish; restore `_launch_belongs` (launch id known, take-off/presses < tick).
  - `race_course.gd`: `_launch_problems` (ramp after start, landing before finish, no proxy reach on ramp lanes/
    span or landing surface, no anchor on the ramp) + `_reaches`.
  - tests/flow/opportunity_author.gd `set_text(course_id, opportunities, launches = [])` writes ext 3_launch,
    4_ramp, sub-resources Resource_ramp_<id> + Resource_launch_<id>, `launches = Array[ExtResource("3_launch")]`;
    tests/flow/write_opportunities.gd carries the launches of the file and checks the round trip.

## Next actions (in order)
1. Add the launch to `resources/maps/greybox_opportunities.tres` by hand in the set_text format (ramp id 1001,
   route 0, lanes [0], start_s 642.0, lip_s 648.0, lip_height_m 0.8, launch_speed_mps 10.0; launch landing_id
   1002, landing_lanes [0..4], landing_start_s 648.0, landing_end_s 672.0, trick_offset_seconds 0.05, group_id
   1000), then run `tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd` (must exit 0 and leave
   the file the same; check with `git diff --stat`). Then `tools/dev/import`.
2. Fix tests/flow/test_flow_state.gd:137 (version 4 -> 5) and any LaunchState/RacerState byte pins; run
   tests/flow, tests/race (expect race pin failures: re-pin by TESTING_GUIDE 9.3 with old/new values in COMMANDS;
   FINISHES must stay), tests/app (HEADLESS_FINAL_HASH), tests/capture pins.
3. New suite tests/flow/test_trick_landing.gd (fixture: open course + opportunity set with one launch; place the
   racer before the ramp with perfect_kit-style restore; 60/120, 12/18): window first/last tick, outside, no
   credit before landing / after a hit, penalty, caps 25/40 at every tier, spam, priority overlap (fixture with
   a large trick offset), ground JUMP_CONTEXT = jump, lane change in the trick window, E3 restore, same arc.
   Structure test of the greybox launch (ids, windows, lanes, flight lands inside the surface at 12/18).
   tests/race/test_course_safe_options.gd: pass the course ground (ramps) + a run over the ramp in lane 0.
4. Visuals (scripts/environment/course_visuals.gd: ramp wedge + landing zone + test), camera V2/V3 at the apex
   (tests/camera/test_stable_view.gd), docs (FLOW_SYSTEM 12/13/16, ARCH 4.3/4.10/4.16/4.25/5, TD-050 finish,
   TESTING_GUIDE, DEVELOPMENT_STATUS row, KNOWN_ISSUES), input_frame.gd JUMP_CONTEXT comment, ARCH block +
   IMPLEMENTED for LaunchOpportunity/LaunchState/LaunchJudge in tests/architecture/test_interface_document.gd.
5. Final `tools/dev/import` + `tools/dev/run_tests` into COMMANDS.md (run_msec after; < 60 s).
