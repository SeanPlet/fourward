# REV-03-traversal-validation: commands, outcomes and judgement

Reviewed task `03-traversal-validation`, snapshot c44c1042f3251373e5f7ccf31074d2d23f2bb442 (working tree on
HEAD 98bd159b33e2560bad8703e8fc762f057f699097, branch dev/fourward-autonomy). Definitions applied as written:
`docs/plans/PHASE_03.md` sections 3 (item 4, item 5), 4.2 (C1-C7) and 4.3 (I1-I7).

## Commands run by the reviewer (from the repository root)

| # | Command | Outcome |
|---|---|---|
| 1 | `tools/dev/import` | exit 0, no error line |
| 2 | `tools/dev/run_tests` (no other load) | exit 0, `TESTS_SUMMARY suites=145 tests=1045 failed=0`, `TESTS_DURATION run_msec=59529`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`, `engine_warnings=0`; checkpoint_guards 2012, fixtures 895, reachability 837, rules 66, windows 551 ms |
| 3 | `tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/REV-03-traversal-validation/traversal_guards_review.jsonl` | exit 0; summary verdict `pass`, lines 198, passed 198, failed 0; `c6_course_sequences_per_rate` {60: 2000, 120: 2000}; `c6_sequences_per_rate` {60: 3024, 120: 3024}; routes taken 60: 2000/1260/759, 120: 2000/1260/756 (routes 0/1/2); `replayed_paths` all 1676, course 824; `window_placements` 1584; msec 617529 |
| 4 | `tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/REV-03-traversal-validation/traversal_guards_injected_review.jsonl --inject=gate_skip_connector,impossible_row` | exit 1; summary verdict `fail`, lines 203, passed 198, failed 5, `failed_checks` {c2_c5_course_data: 1, i1_i2_reachability: 4}; 5 `TRAVERSAL_GUARDS_FAIL` lines: course+gate_skip_connector names "connector 3 leads into another stage" (course and route graph), "connector 3 joins stage 3 to stage 2" (gate judge), "the race refuses the course"; S01+impossible_row at 60/12, 60/18, 120/12, 120/18 names "I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement"; msec 621014 |
| 5 | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/wait_for_summary.gd -- <file> 540` (read-only helper, read before use) | gate file: FOUND after 340091 ms; injected file: first call exit 1 TIMEOUT (run longer than 540 s, expected), second FOUND after 50015 ms |
| 6 | `tools/dev/run_tests` (second sample, no other load) | exit 0, `suites=145 tests=1045 failed=0`, `run_msec=58057` |
| 7 | `git status`, `git diff HEAD --stat`, `git rev-parse HEAD`, `git diff HEAD -- <files>` | only the three new classes under scripts/track_generation are production code; no other script changed; 31 tracked files changed (see below) |
| 8 | `git diff HEAD --output=development/autonomy/evidence/REV-03-traversal-validation/diff_modified_tests.txt -- tests/movement tests/race tests/architecture` | diff saved; every removed `check*`/`fail` line has its counterpart among the added lines (plus new checks: per-rate `moved == 1`, result counts); no pinned constant (state hashes, 3794/3442/7589/6885) is touched; the only const added is `PARTS` in test_no_tunnelling |

## Judgement per acceptance criterion

- **AC1 PASS.** Default run green twice. 36 configurations (course + 8 templates alone x 60/120 x 12/18):
  I1/I2 `test_traversal_reachability` (problems 0, rows per config, one path per class, bounds equal to the
  movement, pace argument, baseline-only presses); I3 `test_traversal_windows` (perfect windows open at or after
  `free_from`, close at the last safe initiation, edges clear, one late hits; race sample pays inside, nothing
  early, hit late; route transitions first/last granted, early outside_window, ground not_airborne) and
  `TraversalRules` widths; I4/I5/I6 `test_traversal_rules`; I7 `test_traversal_fixtures` (4 configurations);
  C1-C5, C7 and a C6 sample `test_checkpoint_guards` (placed windows judged every tick by `gate_judge.gd`, which
  reads only course data). Trick/landing window semantics on the course rest on the width and flight checks here
  plus `test_phase03_course.gd` and the Phase 02 `test_trick_landing.gd` (same LaunchJudge code, both rates).
- **AC2 PASS.** Reproduced both runs (rows 3 and 4): exit 0 / pass and exit 1 / named defects.
- **AC3 PASS.** All nine fixtures of plan I7 plus the C2 connector refused with named reasons, at four
  configurations where the checker/rules are involved.
- **AC4 PASS.** 2,000 course sequences per rate (1,000 per speed), E (POWERSTEP held and pressed), Shift
  (BOOST) and JUMP_CONTEXT in `random_press`; every route taken at both rates; 0 judge violations (C1 stage
  observer agrees every tick), no finish without every checkpoint, FLOW at or below `flow_bound` in every run.
- **AC5 PASS.** 824 course paths replayed in the default run (no HIT/FELL during presses, end motion byte-equal)
  and 1676 in the tool.
- **AC6 PASS.** No production script changed besides the new layer-S classes; pins unchanged and passing
  (free run, hazard run, recorded scripts, skilled vs safe, determinism); import 0; run_tests 0, failed 0;
  run_msec 59529 and 58057 (builder 58834) under 60000. Only re-pin: course fingerprint 619fb0472b439a79 ->
  30639968b1b5ace7 for the F01 fix, old/new/reason in test and COMMANDS 2.2.

## Minor observation (non-blocking)
- `docs/DEVELOPMENT_STATUS.md` row `03-traversal-validation` calls the session-10 run (57865 ms, "2.1 s under
  60 s") "the final run" and lists only the session-7/9 tool files; session 11 re-ran both tool runs on the
  final tree (`traversal_guards_session11.jsonl`, `traversal_guards_injected_session11.jsonl`) and its final
  default run read 58834 ms; this review measured 59529 and 58057 ms. KI-078 item (5) quotes the same older pair.
