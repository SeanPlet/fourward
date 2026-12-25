# REV-02-trick-landing: reviewer log

Reviewed task `02-trick-landing`, snapshot 90f85fceea13d1b97783abadf5c32bfd16221a65 (working tree on HEAD c67ebbd).
Reviewer: claude-opus-5-5, effort max, session 2. Read-only apart from this folder and the handover the
supervisor asked for. Session 1 (snapshot 79f2ba58) was rejected only because one evidence string had the form
`file.gd::test_name` without a space, which the validator checks as a file path; the test itself exists
(`tests/flow/test_trick_landing.gd` line 311).

## Snapshot identity

| Command | Outcome |
|---|---|
| `git status` | 35 modified tracked files, the untracked files of the task, the reviewer files; matches the list under review |
| `git diff --stat 79f2ba58d627e351c978529ce01ac75ef11c269b 90f85fceea13d1b97783abadf5c32bfd16221a65` | Only HANDOVER.md, RUN_LOG.jsonl, tasks.json and the reviewer's REVIEW_LOG, handover and rejected review file: no builder file changed between the snapshots |
| `git diff --stat 90f85fceea13d1b97783abadf5c32bfd16221a65` | Tracked files: only RUN_LOG.jsonl and tasks.json differ (ledgers); untracked files are listed as deleted because they are not in the index |
| `git ls-tree -r 90f85fce -- <the untracked code files>` and `git cat-file -s` of three blobs | test_trick_landing.gd 33904, launch_judge.gd 14227, COMMANDS.md 65039 bytes: equal to the files on disk |
| `ls -l --time-style=full-iso <untracked files>` | Every mtime before 21:04 +0200 (19:04Z, end of the last builder session) |
| `git hash-object ...` | Denied (needs approval in this session); not retried |

## Reproduction

| Command | Outcome |
|---|---|
| `tools/dev/import` | Exit 0; no `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=101 tests=809 failed=0`; `TESTS_DURATION run_msec=57908`; `TESTS_LONG held_back=7 included=0`; Grep for `SCRIPT ERROR:`, `Parse Error:`, `TEST_FAIL`: none; the only `ERROR:` blocks are the two probes of test_scripted_race_runs.gd and the one of test_racer_visual.gd. Task suites: test_trick_landing 17/0, test_launch_ramp 6/0, test_launch_view 3/0, test_stable_view 9/0, test_course_visuals 9/0, test_course_safe_options 3/0, test_free_run 5/0, test_hazard_run 7/0, test_recorded_scripts 9/0, test_race_determinism 5/0, test_scripted_race_runs 4/0, test_flow_state 9/0, test_flow_defaults 11/0, test_race_events 6/0, test_interface_document 6/0 |
| `tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd` | Exit 0. Both speeds, four sequences: air_margin 0.1895 to 0.1978 (V2 limit 0.1), racer_outside 0, apex 2.2995 to 2.3000 m, rise share 0.3080 to 0.3086 (V3 limit 0.5), overshoot 0.0000, rest 0.0105 to 0.0135 m; land_s 656.200 (12 m/s) and 660.200 (18 m/s); flat ground band y 0.574 to 0.792, x 0.417 to 0.425; ramp head-top y min 0.505 to 0.512 at s 647.6 to 647.8 (KI-067) |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-trick-landing/review_probe.gd` (first version) | Exit 1, but only from the probe's own jump counter (mode sampled once per tick misses a land-and-rejump inside one tick); FLOW, records and hits were already 0 |
| the same, corrected counter | Exit 0, `REVIEW_PROBE_SUMMARY failures=0`, see below |

### review_probe.gd results (60 and 120 ticks per second, 12 and 18 m/s)

- **A (AC5, JUMP alone every tick for 10 s on the flat track of the fixture course):** 17 jump starts, airborne at
  every sample, meter 0, combo 0, 0 `flow_granted`, 0 skill-log records, 0 hits, no open launch, s = 170 + 10 v
  (290.00 / 350.00 m).
- **B (the suite's LANDING_HIT variant):** the hit comes 2, 1, 5 and 3 ticks before the predicted contact
  (60/12, 60/18, 120/12, 120/18): an air hit while descending onto the barricade. Paid 0, both records `hit`.
- **C (a hit in the contact tick itself, barricade placed half a metre past the midpoint of the last two places):**
  hit tick = contact tick in all four cases; `trick/hit` and `perfect_landing/hit` at that tick, paid 0. So "no trick
  after a landing that ends in a hit" holds for the same-tick case too.

## Reading (code, tests, data, documents)

- Code: launch_judge.gd, launch_opportunity.gd, launch_state.gd, launch_ramp.gd; diffs of movement_integrator.gd,
  ground_profile.gd, race_simulation.gd, skill_action_validator.gd, race_course.gd, skill_opportunity_set.gd,
  racer_state.gd, race_events.gd, flow_change.gd, input_frame.gd, flow_config.gd, course_visuals.gd.
- Data: greybox_opportunities.tres (ramp 1001 lane 0 642 to 648 m, lip 0.8 m, 10 m/s; landing 1002 lanes 0 to 4,
  648 to 672 m; offset 0.05 s; group 1000), flow_config.tres (10, 15, 0.3, 0.15; plan value 0.85).
- Tests: test_trick_landing.gd (17), launch_kit.gd (windows by the 01 formulas and its own contact computation),
  test_launch_ramp.gd, test_launch_view.gd, camera_kit.gd diff, test_course_visuals.gd diff, test_course_safe_options.gd
  diff, pin diffs (only PINNED / HEADLESS_FINAL_HASH changed; FINISHES and tests/movement untouched; all 34 values match
  repin_first_run.txt; second processes in COMMANDS 5.3 and 6.2).
- Documents: FLOW_SYSTEM.md section 16; ARCHITECTURE.md 4.10 row (Phase 02 decision), 4.25, section 5 and the
  InputFrame block; TD-050 items 1 to 8, Alternatives, Consequences, Status; DEVELOPMENT_STATUS row (run_msec 58618
  before, 59542 and 58700 after); KNOWN_ISSUES KI-066, KI-067, KI-068 and the section H row; TESTING_GUIDE 9.3.

## Findings

All of AC1 to AC10 pass. Two minor, non-blocking findings:

1. `v2-ground-band-on-ramp` (KI-067): on the ramp the grounded racer's head-top projects to y 0.505, 0.045 above the
   Phase 01 V2 band, for about 0.1 s. AC8 binds V2 for the launch to the apex, which holds. KI-067 lists "a statement
   in PHASE_01 4.3 that the band is a flat-ground criterion" as a resolution: that would lower a requirement and is
   not acceptable. The fix belongs in the camera, checked with the camera suite.
2. `landing-tick-hit-not-in-suite`: the suite's LANDING_HIT variant hits before the contact (probe B), so the
   same-tick "landing that ends in a hit" is proven only by this probe (C), not by the default run. The code is
   right (harm takes precedence over LANDED in `LaunchJudge.after_launch`). Adding the case is a good fit for task
   `02-skill-gate-suites`.
