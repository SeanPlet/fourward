# Handover: 02-trick-landing (session 6, supervisor checkpoint at 65 % context)

## State (read first; evidence COMMANDS.md sections 1 to 7.5)
- ALL CODE AND TESTS DONE. Full default run (COMMANDS 7.5): exit 0, 101 suites, 809 tests, 0 failed,
  run_msec=58376 (< 60 s). Re-pin of session 5 done; FINISHES and MotionState pins unchanged.
- Session 6 done: safe options with the ramp (tests/race/test_course_safe_options.gd, `course_ground`, one run per
  ramp lane that must report LAUNCHED); camera (camera_kit `launch_recording`/`WINDOW_LAUNCH`/`LaunchFacts`, new
  tests/camera/test_launch_view.gd 3 tests, probe tests/camera/launch_view_probe.gd; numbers in COMMANDS 7.3);
  visuals (CourseVisuals wedge per ramp lane `ramp_<id>_<lane>` + landing marking `landing_<id>_<lane>`, readers
  `ramp_node`, `landing_node`, `launch_node_count`; test in tests/environment/test_course_visuals.gd; COMMANDS 7.4).
- Docs IN PROGRESS: docs/FLOW_SYSTEM.md section 8 (version 5, pins) and section 9 (table of `skill_missed`,
  `landing_penalty`) DONE. Section 16 NOT YET WRITTEN (sections 8 and 9 already point to 16.2, 16.5, 16.6).

## Next actions (in order)
1. docs/FLOW_SYSTEM.md: header line "_Extended by task `02-trick-landing`..._"; State paragraph (four sources:
   + trick and perfect landing); section 0 row (launch_opportunity.gd, launch_state.gd, launch_judge.gd); section 1
   step d/f (air press before movement, `after_launch` after it); section 12 rows (trick_flow 10, perfect_landing_flow
   15, trick_window_seconds 0.30 = 18/36 ticks, landing_window_seconds 0.15 = 9/18 ticks, landing_penalty_speed_factor
   0.85 TD-050 plan value; test_flow_defaults.gd); section 13 drop the 02-trick-landing row; NEW section 16:
   16.1 place in the tick (take_air_press before movement; taken press removed from movement input; step_on_course
   with ground; after_launch; finish_launch); 16.2 the launch of the greybox (ramp 1001 lane 0 642..648 lip 0.8 m
   10 m/s; landing 1002 lanes 0..4 648..672; offset 0.05 s = 3/6 ticks; group 1000; placement evidence COMMANDS 2.3:
   lane 0 free 613..691 for all 28 runs; apex 2.3 m; lands ~656.2 m at 12, ~660.2 m at 18); 16.3 windows (trick
   T+offset .. +18/36 ticks; landing last 9/18 ticks up to contact C predicted at take-off by the air step); 16.4
   priority (landing window first, then trick; one action per press; `duplicate`; `outside_window` + skill_missed;
   grind hop Phase 03 and card jump Phase 06 absent; ground = Phase 01 jump; JUMP never tricks); 16.5 payment,
   penalty, reasons (trick paid at landing w/o hit, `hit` closes unpaid, `finished`, `not_eligible`, `no_press`,
   penalty x0.85 on eligible surface, group LAUNCH cap 25, per-hazard 40; keys action codes 5/6); 16.6 state and
   bytes (LaunchState 48 bytes, 6 ticks, version 5, restore check `_launch_belongs`); 16.7 camera and visuals
   (V2 air margin >= 0.1895, V3 rise share 0.309, overshoot 0, rest <= 0.0135; ramp band KI); 16.8 tests (the 17
   test names of tests/flow/test_trick_landing.gd, test_launch_ramp.gd, test_launch_view.gd, test_course_visuals,
   test_course_safe_options).
2. docs/TECHNICAL_PLAN.md TD-050 (line ~2852): add decision items 4 priority, 5 placement (lane 0 642 m, COMMANDS
   2.3, no re-recording), 6 judging/events/reasons, 7 snapshot 5 + re-pinned pins (determinism 4, recorded_scripts
   28, HEADLESS_FINAL_HASH 2; reason: the state holds LaunchState) ; Status -> "Implemented by task 02-trick-landing".
3. docs/ARCHITECTURE.md: section 5 FLOW row (trick and landing built, evidence path) + the state paragraph above
   the table (add `02-trick-landing`); Environment row (ramp/landing drawn); Camera row optional.
4. docs/KNOWN_ISSUES.md: new KI (camera ramp band: head at y 0.505 on the ramp near the lip, flat 0.574..0.792;
   COMMANDS 7.3) + engine quirk (typed const Dictionary[int, PackedInt32Array] with array literals read back wrong,
   COMMANDS 6.4). Use the next free KI number (grep "^### KI-" or "KI-0").
5. docs/TESTING_GUIDE.md re-pin note (version 5); docs/DEVELOPMENT_STATUS.md task row; scripts/core/input_frame.gd
   JUMP_CONTEXT comment (Phase 02 airborne priority, ARCHITECTURE 4.10).
6. Final `tools/dev/import` + `tools/dev/run_tests` -> COMMANDS.md section 7.6 (run_msec after; < 60 s), then the
   structured output (status complete if all green).

## Facts
- run_msec before: 58618 (session 1, HEAD tree); after code: 58376.
- Movement: g = 33.33 m/s^2; launch apex 2.3 m; flight ~0.67 s after the lip.
