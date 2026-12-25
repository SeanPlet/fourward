# Handover: 02-trick-landing (end of session 6; supervisor wrap-up at 75 % context)

## State (read first; evidence COMMANDS.md sections 1 to 7.6)
- ALL CODE AND TESTS DONE AND GREEN. Full default run (COMMANDS 7.5): exit 0, 101 suites, 809 tests, 0 failed,
  run_msec=58376 (< 60 s). Re-pin of session 5 done; FINISHES and MotionState pins unchanged.
- Session 6 built: safe options over the ramp (tests/race/test_course_safe_options.gd); camera launch recording +
  tests/camera/test_launch_view.gd + probe tests/camera/launch_view_probe.gd (COMMANDS 7.3); CourseVisuals wedge +
  landing marking + test (COMMANDS 7.4).
- Docs DONE: docs/FLOW_SYSTEM.md (header, State, sections 0, 1, 8, 9, 12, 13, new 16.1 to 16.8; test
  test_skill_opportunities that reads it: exit 0); docs/KNOWN_ISSUES.md (dated note, KI-066 amended, KI-067 ramp
  band, KI-068 typed const dict quirk, section H row; count 36 OPEN / 68 entries).

## Next actions (in order)
1. docs/TECHNICAL_PLAN.md TD-050 (line ~2852; file is large, read with offset 2852 limit 55): append decision items
   4 priority (landing window first, then trick; one action per press; `duplicate`, `outside_window` +
   `skill_missed`, untaken press reaches the movement; grind hop Phase 03 and card jump Phase 06 absent; ground =
   Phase 01 jump; JUMP never tricks; ARCHITECTURE 4.10), 5 placement (lane 0, 642..648, landing 648..672 lanes 0..4;
   no script reaches lane 0 613..691 at either rate, COMMANDS 2.3; no re-recording), 6 judging (trick paid at a
   landing without hit/fall; landing on the eligible surface; `hit`, `finished`, `not_eligible`; group LAUNCH cap
   25, 40 after multiplier; keys action codes 5/6; events skill_missed, landing_penalty), 7 snapshot version 5
   (LaunchState 48 bytes) and the re-pin (PINNED of test_race_determinism 4 values, PINNED of test_recorded_scripts
   28, HEADLESS_FINAL_HASH of tests/app/test_scripted_race_runs.gd 2; reason: the state holds the launch; FINISHES
   unchanged; repin_first_run.txt), 8 camera/visuals (V2/V3 hold with unchanged parameters; KI-067). Do NOT change
   the table of item 3 (tests/data/test_flow_defaults.gd cites it, clause "TD-050"). Status -> "Implemented by task
   `02-trick-landing` (evidence ...COMMANDS.md)". Links: add tests/flow/test_trick_landing.gd,
   tests/camera/test_launch_view.gd, tests/environment/test_course_visuals.gd.
2. docs/ARCHITECTURE.md section 5 (line ~3727): add `02-trick-landing` to the task list of the state paragraph and
   "the trick and the perfect landing of the one marked launch" to the Phase 02 sentence; FLOW row (line ~3774):
   replace "Not implemented: trick, landing, tokens, ..." by a "**Built, gate pending** for the trick and the
   perfect landing: task `02-trick-landing`, evidence ... (TD-050; section 4.25; FLOW_SYSTEM section 16): ..." and
   "Not implemented: tokens, the FLOW panel, audio and effects"; Environment row: CourseVisuals draws the ramp and
   the landing surface of the marked launch (task 02-trick-landing). Then `tools/dev/run_tests --
   --filter=tests/architecture/` (must exit 0).
3. docs/TESTING_GUIDE.md: re-pin note for version 5 (grep "9.3" / "version 4" to find the place).
   docs/DEVELOPMENT_STATUS.md: the task row (grep "02-powerstep-chain" for the format).
   scripts/core/input_frame.gd: JUMP_CONTEXT comment (Phase 02 airborne priority, ARCHITECTURE 4.10); then
   `tools/dev/run_tests -- --filter=tests/hygiene/` and `--filter=tests/architecture/`.
4. Final `tools/dev/import` + `tools/dev/run_tests` -> COMMANDS.md section 8 (run_msec after; < 60 s), then the
   structured output (status complete if all green; commit message e.g.
   "feat(flow): add the marked launch with trick, perfect landing and the airborne jump priority").

## Facts
- run_msec before: 58618 (session 1, HEAD tree); after code: 58376.
- Greybox launch: ramp 1001 lane 0 642..648 lip 0.8 m 10 m/s; landing 1002 lanes 0..4 648..672; offset 0.05 s
  (3/6 ticks); group 1000; windows 18/36 and 9/18 ticks; apex 2.3 m; lands ~656.2 m (12) / ~660.2 m (18).
- Camera numbers: air margin >= 0.1895, rise 0.7098 m = 0.309 of apex, overshoot 0, rest <= 0.0135 m.
