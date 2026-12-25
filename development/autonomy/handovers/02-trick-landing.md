# Handover: 02-trick-landing (session 7, in progress)

## State (read first; evidence COMMANDS.md sections 1 to 7.6, then 8)
- ALL CODE AND TESTS DONE AND GREEN at the end of session 6 (COMMANDS 7.5): exit 0, 101 suites, 809 tests,
  run_msec=58376 (< 60 s). Re-pin of session 5 done; FINISHES and MotionState pins unchanged.
- Session 7 start: `tools/dev/import` exit 0, no SCRIPT ERROR / Parse Error.
- Session 7 DONE (docs only, no code): docs/TECHNICAL_PLAN.md TD-050 items 4 to 8, Alternatives, Consequences,
  Status "implemented", Links (item 3 table unchanged). docs/ARCHITECTURE.md section 5: state paragraph (task
  list + Phase 02 sentence), FLOW row (built, gate pending for trick and landing; "Not implemented: tokens, the
  FLOW panel, audio and effects"), Environment row, Movement row and Camera row notes.

- Also DONE in session 7: TESTING_GUIDE header note (TL) + 9.3 re-pin paragraph of version 5; JUMP_CONTEXT comment
  in scripts/core/input_frame.gd and the same in the ARCHITECTURE 4.3 block. Filtered runs: architecture exit 0
  (31 tests) twice; hygiene exit 0 (7 tests).

## Next actions (in order)
1. Final `tools/dev/import` + `tools/dev/run_tests` -> COMMANDS.md section 8 (run_msec after; < 60 s).
2. docs/DEVELOPMENT_STATUS.md: the task row after line 334 (format of row 333: task | date | what exists |
   commands | result incl. run_msec before 58618 / after | evidence path | unverified items).
3. Structured output (status complete if all green; commit message e.g.
   "feat(flow): add the marked launch with trick, perfect landing and the airborne jump priority").

## Facts
- run_msec before: 58618 (session 1, HEAD tree); after code: 58376.
- Greybox launch: ramp 1001 lane 0 642..648 lip 0.8 m 10 m/s; landing 1002 lanes 0..4 648..672; offset 0.05 s
  (3/6 ticks); group 1000; windows 18/36 and 9/18 ticks; apex 2.3 m; lands ~656.2 m (12) / ~660.2 m (18).
- Camera numbers: air margin >= 0.1895, rise 0.7098 m = 0.309 of apex, overshoot 0, rest <= 0.0135 m.
- Re-pin: PINNED test_race_determinism 4 values, PINNED test_recorded_scripts 28, HEADLESS_FINAL_HASH
  test_scripted_race_runs 2 (60 and 120); old/new in repin_first_run.txt.
