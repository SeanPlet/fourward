# Handover: REV-03-rail-grinding (independent review of 03-rail-grinding)

Reviewed snapshot: 3ae562876c4a20fd08e1b2d4d21ce2c432ace980 (reviewed_task_id 03-rail-grinding). Session 1 reviewed
4f5ad66de63213ccfce5c4313b493063e8e2de37; `git diff 4f5ad66 3ae5628 --stat` shows that the two differ only in
development/autonomy/HANDOVER.md, RUN_LOG.jsonl, tasks.json and this file, so every finding of session 1 holds for
the new snapshot.
Reviewer is read-only; it wrote this file (on the supervisor's instruction) and files in
development/autonomy/evidence/REV-03-rail-grinding/ only.

## STATE IN SESSION 2 (supervisor checkpoint at 66 % context)

**READ THIS BLOCK ONLY. Every mandatory check of the six criteria is done and passed (session 1 by reading, session
2 by reproducing the runs and reading the core again); no defect of the task is found. Left: finish the reviewer
probe (optional extra evidence), write the notes, return the verdict PASS.**

### Commands of session 2 and their outcomes (all from the repository root)
- `git status --short`: the files of the task as in the task statement; nothing else.
- `git diff 3ae562876c4a20fd08e1b2d4d21ce2c432ace980 --stat`: tracked files differ only in RUN_LOG.jsonl and
  tasks.json (supervisor ledgers); untracked task files are listed as deleted only because they are not in the
  index (`git hash-object` was denied in session 1, so they are not hash-compared).
- `tools/dev/import`: exit 0, no error line.
- `tools/dev/run_tests`: exit 0. `TESTS_HELD files=73 changed=0`; `TESTS_LONG held_back=17 included=0`;
  `TESTS_DURATION run_msec=58600 since_engine_start_msec=58818`; `TESTS_INFO passed=963 skipped=0
  engine_warnings=0 filter=<none>`; `TESTS_SUMMARY suites=132 tests=963 failed=0`. Rail suites 6 + 5 + 9 + 11 +
  10 + 6 + 5 = 52 tests, each `failed=0`. (Builder 58373 ms, session 1 58843 ms; limit 60000.)
- `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd --
  --out=development/autonomy/evidence/REV-03-rail-grinding/RAIL_WINDOWS_reviewer.md`: exit 0,
  `RAIL_WINDOWS_SUMMARY rows=12 holds=12` (a first try exited 2 only because the evidence folder did not exist).
- `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-rail-grinding/probe.gd --
  --out=development/autonomy/evidence/REV-03-rail-grinding/probe_output.txt --seeds=14`: exit 1, first version
  of the probe. Cases 1 and 2 (hop from rail A at 58 m; the line twice) are `ok` in all 8 rows: gate 0 once,
  stage 1, rail `granted` once at the landing tick, meter 10; line 40 FLOW, both gates, equal hashes. The random
  runs printed `PROBE_FAIL` lines of two kinds, BOTH MISTAKES OF THE PROBE, not of the simulation:
  (a) "the meter changed by 10, the records say 20": the economy writes its own record (`outcome granted`,
  scripts/flow/flow_economy.gd line 622) beside the record of the judge, and the probe added both;
  (b) "open exit -1, the observer has 70x" / "a record rail_grind / granted ... that the rules do not ask for":
  a kept jump press jumps on the landing tick (scripts/movement/movement_integrator.gd lines 345 to 347), so the
  racer is in the air again at the end of the tick in which it landed; the simulation pays the clean exit at that
  landing (correct by FLOW_SYSTEM section 20), the probe did not see the landing.
  No other kind was among the first 60 failure lines (later lines are cut off by the cap of 60).

### Read in session 2 (fresh context)
- Pack 01 (inputs, perfect actions, rail grinding, FLOW economy, acceptance tests); docs/plans/PHASE_03.md
  sections 1 to 5.
- Code in full: scripts/flow/grind_judge.gd, scripts/movement/{rail_field,grind_rail,rail_transfer,grind_state}.gd;
  the diffs of movement_integrator.gd, race_simulation.gd (`step` whole), racer_state.gd, race_events.gd,
  race_course.gd, race_setup.gd, launch_judge.gd, skill_action_validator.gd, flow_change.gd, flow_config.gd,
  motion_state.gd, step_report.gd, route_connector.gd, both .tres files.
- Tests in full: tests/race/rail_kit.gd, rail_windows_tool.gd, test_rail_entry.gd.
- docs/KNOWN_ISSUES.md: the head note of the task and the row KI-075. Nothing contradicts session 1.

### Per-criterion result (all PASS on current evidence)
- AC1 PASS: tests/race/test_rail_entry.gd (s both ends, lateral both sides, height top and bottom, speed 9.0
  against 9.0 - 1e-9, through the race, both rates and speeds), tests/movement/test_rail_field.gd, tool table 1.
- AC2 PASS: tests/race/test_rail_grinding.gd (session 1); tool table 2; probe counts (hops, lane presses).
- AC3 PASS: tests of session 1; probe case 1.
- AC4 PASS: tests/race/test_rail_rewards.gd (session 1); tool table 3; probe case 2.
- AC5 PASS: data suite; regression anchor; 44 re-pins old and new in docs/TESTING_GUIDE.md 9.3 (session 1).
- AC6 PASS: docs/FLOW_SYSTEM.md section 20 as built, KI-072 closed, import and run reproduced (58843, 58600 ms).

### Observations (none fails a criterion of this task; minor notes for the verdict)
1. `RaceCourse._rail_clearance_problems` checks each rail in its own lane at its own height; a transfer between
   rails of different heights passes heights between them that no check covers (I5, `03-traversal-validation`).
2. KI-075 (builder): three judge paths driven by no suite; a snap out of an E-held lane change unverified.
3. Default run margin thin (58.4 to 58.8 s of 60 s): KI-066.

### EXACT NEXT ACTION
1. Rewrite probe.gd with the two fixes: (a) add up `flow_change` only of records with `outcome == granted`;
   (b) a landing is also "in the air before, in the air after with `vertical_speed == params.jump_speed`" (use it
   for the pending exit, the pending transition and the fork crossing); report the open-exit cross-check once per
   run; cap the failure lines at 12. Run with `--seeds=14`, then `--seeds=140`
   (expect `PROBE_SUMMARY failures=0`). A remaining failure that is the simulation's fault is a defect.
2. `tools/dev/run_tests -- --filter=tests/hygiene/` with probe.gd present (expect exit 0, 7 tests).
3. Rewrite development/autonomy/evidence/REV-03-rail-grinding/REVIEW_NOTES.md (commands and outcomes above).
4. Return the verdict: PASS (reviewed_sha 3ae562876c4a20fd08e1b2d4d21ce2c432ace980, reviewed_task_id
   03-rail-grinding, task_id REV-03-rail-grinding), with the three observations as notes. If the context runs
   short, skip step 1 and 2: the probe is extra evidence, not a mandatory check.

### Not run / not verified
- `tools/dev/run_tests -- --long` (no criterion of this task asks for it; builder: 980 tests, failed=0).
- Human feel of rails and transfers (KI-007): external.
