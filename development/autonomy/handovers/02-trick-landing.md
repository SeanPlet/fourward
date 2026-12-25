# Handover: 02-trick-landing (session 7; supervisor checkpoint taken; task essentially complete)

## State (read first; evidence COMMANDS.md sections 1 to 8.9)
- ALL CODE, TESTS AND DOCUMENTS DONE. Final tree verified in session 7:
  - `tools/dev/import` exit 0, no SCRIPT ERROR / Parse Error (COMMANDS 8.3).
  - `tools/dev/run_tests` exit 0 twice: 101 suites, 809 tests, failed=0, run_msec=59542 (right after the import)
    and 58700 (COMMANDS 8.4 full output, 8.5 closing lines). Both < 60 s (KI-066 margin 0.46 to 1.3 s).
  - `tools/dev/run_tests -- --long` exit 0: 816 tests, failed=0, TESTS_LONG held_back=0 included=7,
    run_msec=91104 (COMMANDS 8.9).
  - step_cost on the final tree (COMMANDS 8.8): solo 60 Hz 24.77 us (27.35 before), four scripted 87.36 (94.60).
  - git diff (read-only, 8.6): only PINNED values changed in the race suites; FINISHES and tests/movement pins
    untouched.
- Session 7 documents (no code except a comment): TD-050 items 4 to 8, Alternatives, Consequences, Status
  "implemented", Links (item 3 table unchanged); docs/ARCHITECTURE.md section 5 (state paragraph, FLOW,
  Environment, Movement and Camera rows) and the InputFrame block of 4.3 (JUMP_CONTEXT comment, same as
  scripts/core/input_frame.gd); docs/TESTING_GUIDE.md header note (TL) + 9.3 re-pin paragraph (version 5);
  docs/KNOWN_ISSUES.md KI-066 final numbers, header note and section H row; docs/DEVELOPMENT_STATUS.md row
  `02-trick-landing` (line 335) incl. the long run.
- Filtered runs after the doc edits: architecture exit 0 (31 tests), hygiene exit 0 (7 tests). The edits made
  after the final default run touch only DEVELOPMENT_STATUS.md, KNOWN_ISSUES.md and the evidence (no suite reads
  them; the long run 8.9 ran after the KNOWN_ISSUES edit and before the DEVELOPMENT_STATUS long-run wording).

## Next action
1. Return the structured output: status complete; commit message
   "feat(flow): add the marked launch with trick, perfect landing and the airborne jump priority".
   (Optional before that: nothing required. If a later session finds this handover, re-run `tools/dev/import`
   and `tools/dev/run_tests` and return the same output.)

## Facts
- run_msec before: 58618 (session 1, HEAD tree; 59215 same tree session 2); after: 59542 and 58700.
- Greybox launch: ramp 1001 lane 0 642..648 lip 0.8 m 10 m/s; landing 1002 lanes 0..4 648..672; offset 0.05 s
  (3/6 ticks); group 1000; windows 18/36 and 9/18 ticks; apex 2.3 m; lands ~656.2 m (12) / ~660.2 m (18).
- Camera numbers: air margin >= 0.1895, rise 0.7098 m = 0.309 of apex, overshoot 0, rest <= 0.0135 m.
- Re-pin: PINNED test_race_determinism 4 values, PINNED test_recorded_scripts 28, HEADLESS_FINAL_HASH
  test_scripted_race_runs 2 (60 and 120); old/new in repin_first_run.txt.
