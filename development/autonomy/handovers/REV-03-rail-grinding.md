# Handover: REV-03-rail-grinding (independent review of 03-rail-grinding)

Reviewed snapshot: 4f5ad66de63213ccfce5c4313b493063e8e2de37 (reviewed_task_id 03-rail-grinding).
Reviewer is read-only; it wrote only this file (on the supervisor's instruction) and nothing else.
The evidence folder development/autonomy/evidence/REV-03-rail-grinding/ is still empty.

## STATE AT THE END OF SESSION 1 (returned partial on the supervisor's wrap-up at 76 % context)

**READ THIS BLOCK ONLY. Every mandatory check of the six criteria is done and passed; no defect was found.
What is left is optional: two small reviewer probes, the builder's tool once, the notes file, the verdict.**

### Commands of session 1 and their outcomes (all from the repository root)
- `git diff 4f5ad66de63213ccfce5c4313b493063e8e2de37 --stat`: no tracked file differs from the snapshot except the
  supervisor ledgers RUN_LOG.jsonl and tasks.json (the new files are listed only because they are untracked).
  `git ls-tree -r 4f5ad66... -- <the new files>` shows them in the snapshot. `git hash-object` was DENIED, so the
  untracked files were not hash-compared with the snapshot (taken from the task statement).
- `tools/dev/import`: exit 0, no error line.
- `tools/dev/run_tests`: exit 0. `TESTS_HELD files=73 changed=0`; `TESTS_LONG held_back=17 included=0`;
  `TESTS_DURATION run_msec=58843 since_engine_start_msec=59059`; `TESTS_INFO passed=963 skipped=0
  engine_warnings=0 filter=<none>`; `TESTS_SUMMARY suites=132 tests=963 failed=0`. Rail suites in that run:
  test_rail_defaults 6 tests, test_rail_field 5, test_rail_entry 9, test_rail_grinding 11, test_rail_rewards 10,
  test_rail_snapshots 6, test_rail_validation 5 (52), each `failed=0`. (Builder: 58373 ms. Limit 60000.)
- `git diff HEAD -U0 -- tests/race/test_recorded_scripts.gd tests/race/test_race_determinism.gd
  tests/app/test_scripted_race_runs.gd tests/flow/test_recovery_with_flow.gd tests/flow/test_skilled_vs_safe.gd
  tests/movement/test_motion_state_bytes.gd`: only hash values and comments changed: 28 + 4 + 2 + 2 + 8 = 44
  hashes. Finish ticks and fractions in the diff are unchanged (3794 / 0.537312303970785, 3442 /
  0.780780945548513, 7589 / 0.0652886996249287, 6885 / 0.8440775067232819). test_motion_state_bytes.gd gained one
  check (`GRINDING == 4`); tests/movement/test_free_run.gd and test_hazard_run.gd are not in the diff.
- docs/TESTING_GUIDE.md lines 1072 to 1136 (section 9.3, "The re-pin of task `03-rail-grinding`"): the table
  holds all 44 values, old and new; every value of the diff above was compared with its row and matches.
- Grep `MUTATION` over scripts/, tests/, resources/: 0 matches. Grep `run_msec=58373`: one match each in
  docs/KNOWN_ISSUES.md, docs/DEVELOPMENT_STATUS.md, docs/TESTING_GUIDE.md and the builder's COMMANDS.md.
- Grep KI-072: docs/KNOWN_ISSUES.md line 253 "KI-072 is closed", its rows RESOLVED (lines 505 to 561);
  docs/FLOW_SYSTEM.md lines 37 to 52 name the cues of `02-flow-audio-cues`, line 643 marks its row done
  "(KI-072, closed)".

### Read in full
- Code: scripts/movement/{grind_rail,rail_transfer,grind_state,rail_field}.gd, scripts/flow/grind_judge.gd; the
  diffs of movement_integrator.gd (and `_advance` whole), motion_state.gd, step_report.gd, route_connector.gd,
  race_simulation.gd (and `step` whole), racer_state.gd, race_events.gd, race_setup.gd, race_course.gd,
  skill_action_validator.gd, launch_judge.gd, flow_change.gd, flow_config.gd, the two .tres files.
- Tests: tests/race/rail_kit.gd, test_rail_entry.gd, test_rail_grinding.gd, test_rail_rewards.gd,
  test_rail_snapshots.gd, test_rail_validation.gd, tests/movement/test_rail_field.gd,
  tests/data/test_rail_defaults.gd.
- Documents: docs/FLOW_SYSTEM.md sections 20 to 20.10 (lines 1446 to 1690): every rule there was compared with
  the code as read and agrees. NOT read: 20.11, 20.12, ARCHITECTURE 4.27, TD-058, the KI-075 row, RAIL_WINDOWS.md.

### Per-criterion result so far (all PASS on current evidence)
- AC1 PASS: test_rail_entry.gd drives s (both ends), lateral (both sides), height (top on the end height,
  bottom on the start height) and speed (9.0 against 9.0 - 1e-9) through the race, 1e-9 inside and outside, at
  60/120 ticks/s and 12/18 m/s; test_rail_field.gd holds the exact boundary values of `RailField.entry`.
- AC2 PASS: test_rail_grinding.gd: lane input = snapshot of an idle twin; transfer at 50 - 1e-9 no, 50 yes,
  55.4 - 1e-9 yes, 55.4 no; completion on rail B; hop airborne; crafted priority hop > landing > trick, press 4
  a `duplicate`.
- AC3 PASS: end on the ground, end above it, hop, fall (anchor 86 m, stage 1, `fell`); gate on a rail and in a
  hop; the line with both gates to the finish; respawn / restore / replay pay nothing twice.
- AC4 PASS: 10 once, `duplicate`; `fell` and `hit` unpaid; transfer 20; technical connector N-1 ticks paid, N
  `outside_window`, ground `not_airborne`, gap `fell`; cap 40 at x3; shared group; full meter; `finished`;
  `not_cleared`. Three judge paths are driven by no suite (builder's KI-075): unreachable on a valid course.
- AC5 PASS: data suite (9 plan values, each row cites its TD-058 table row; 10 and 20 in test_flow_defaults.gd);
  regression anchor and re-pin list as above.
- AC6 PASS: FLOW_SYSTEM.md section 20 as built, KI-072 closed, import and run reproduced, run_msec recorded.

### Observations from reading (not verified by a run; none fails a criterion of this task)
1. `RaceCourse._rail_clearance_problems` tests each rail in its own lane at its own height. During a transfer
   between two rails of DIFFERENT heights the racer is at a height between them, so a solid proxy in lane a above
   `Ha + required_clearance_m`, or in lane b below `Hb`, can lie in its path unflagged. With equal heights (the
   fixture, 0.8 m both) there is no gap. Belongs to I5 of `03-traversal-validation`; candidate minor note.
2. The builder's open question (a snap that ends an E-held lane change): the skid is counted in ticks
   (`PowerstepState.skid_ticks_left`, run down in `FlowEconomy.after_movement`), so no skid can stay stuck; an
   open dodge attempt resolves by position and tick count. Read only, not run.
3. The margin of the default run is thin (58.4 to 58.8 s of 60 s): KI-066, already recorded by the builder.

### EXACT NEXT ACTION (session 2; keep every output small; do not re-read what is listed above)
1. Optional: `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd --
   --out=development/autonomy/evidence/REV-03-rail-grinding/RAIL_WINDOWS_reviewer.md` (expect exit 0 and
   `RAIL_WINDOWS_SUMMARY rows=12 holds=12`).
2. Optional: one reviewer probe, a SceneTree script written to
   development/autonomy/evidence/REV-03-rail-grinding/probe.gd and run with `tools/dev/godot --headless -s
   res://development/autonomy/evidence/REV-03-rail-grinding/probe.gd` (pattern: tests/race/rail_windows_tool.gd;
   fixture `preload("res://tests/race/rail_kit.gd")`). Cases worth one line of output each: (a) a hop from rail A
   at 58 m at 12 m/s: gate 0 counts once, stage 1, the rail is paid once at the landing; (b) observation 1 above
   on a copy of the fixture with rail B at 2.0 m and a proxy in the path of the transfer (does `problems()` name
   it?). A failure of (a) would be a defect of AC3; (b) is a note for `03-traversal-validation`.
3. Write development/autonomy/evidence/REV-03-rail-grinding/REVIEW_NOTES.md (the commands and outcomes of this
   block and of session 2).
4. Return the verdict: PASS if the probes find nothing against AC1 to AC6 (reviewed_sha
   4f5ad66de63213ccfce5c4313b493063e8e2de37, reviewed_task_id 03-rail-grinding, task_id REV-03-rail-grinding).

### Not run / not verified
- `tools/dev/run_tests -- --long` (no criterion of this task asks for it; builder: 980 tests, failed=0).
- The builder's rail windows tool and any reviewer probe.
- Human feel of rails and transfers (KI-007): external.
