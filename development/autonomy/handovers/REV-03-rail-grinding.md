# Handover: REV-03-rail-grinding (independent review of 03-rail-grinding)

Reviewed snapshot: eb5524be12c599e9c1d3a892d7fb0b9261565c39 (reviewed_task_id 03-rail-grinding). It is the tree
after repair task `03-rail-grinding-fix1-1`. Reviewer is read-only; it wrote this file (on the supervisor's
instruction) and files in development/autonomy/evidence/REV-03-rail-grinding/ only.

## STATE AT THE END OF SESSION 4. READ THIS BLOCK ONLY.

**All checks are done. Verdict to return: PASS, no issue.** Every criterion AC1 to AC6 passes with evidence of
session 4. The one issue of the first verdict (`missed-transfer-record-loses-id-at-rail-end`, minor,
`development/autonomy/reviews/REV-03-rail-grinding-1.json`) is fixed and the fix is demonstrated.
Full notes: `development/autonomy/evidence/REV-03-rail-grinding/REVIEW_NOTES_session4.md` (written, final).
The notes of the first verdict stay in `REVIEW_NOTES.md` of the same folder.

### The snapshot (session 4)
- `git diff fe4cadb9c22f62652f7356b3d61f95c25b621149 eb5524be12c599e9c1d3a892d7fb0b9261565c39 --stat`: 26 files;
  code and tests: scripts/flow/grind_judge.gd (4 lines), scripts/movement/movement_integrator.gd (6),
  scripts/movement/step_report.gd (9), tests/movement/test_collision_proxy.gd (3),
  tests/race/test_rail_grinding.gd (197); six documents under docs/; the rest ledgers, evidence, handovers.
- `git diff eb5524be... --stat`: among tracked files only development/autonomy/RUN_LOG.jsonl and tasks.json
  differ from the snapshot (also after all runs of the session, for scripts, tests, resources and docs).
- `git diff --stat eb5524be...:<path> <path>` for the 14 untracked scripts and tests of the task: no output for
  each, so they are byte for byte the snapshot (control against fe4cadb9...:scripts/flow/grind_judge.gd: 4 lines).

### Commands of session 4 and their outcomes (repository root)
- `tools/dev/import`: exit 0, no error line.
- `tools/dev/run_tests`: exit 0, `run_msec=58671`, `suites=132 tests=965 failed=0`, `engine_warnings=0`,
  `TESTS_HELD files=73 changed=0`; rail suites 6, 5, 9, 13, 10, 6, 5, each `failed=0`. Second sample at the end:
  exit 0, `run_msec=58835`, same counts.
- `tools/dev/run_tests -- --long`: exit 0, `run_msec=100524`, `suites=132 tests=982 failed=0`,
  `TESTS_LONG held_back=0 included=17`.
- `repro.gd` into `repro_output_session4.md`: exit 0, `REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0
  errors=0` (before the repair: exit 1, 12 and 8).
- `probe_calm.gd --seeds=140` into `probe_calm_output_session4.txt`: exit 0, `PROBE_SUMMARY failures=0` (before
  the repair: exit 1, 4 failures, all the finding). `probe.gd --seeds=140` into `probe_output_session4.txt`:
  exit 0, `PROBE_SUMMARY failures=0`. Together 2240 random runs and 2240 rewinds.
- `tests/race/rail_windows_tool.gd` into `RAIL_WINDOWS_reviewer_session4.md`: exit 0,
  `RAIL_WINDOWS_SUMMARY rows=12 holds=12`.
- `probe_slots.gd --seeds=40` into `probe_slots_output_session4.txt`: exit 0,
  `SLOTS_SUMMARY differences=0 errors=0`.

### Per-criterion result
- AC1 to AC6: PASS. AC4's last clause ("every outcome has a reason in the skill log") is the repaired one:
  `StepReport.missed_transfer_id`, written by `MovementIntegrator._press_transfer` (line 809), read by the
  `TRANSFER_MISSED` branch of `GrindJudge._judge_rail` (line 199); two new tests in
  tests/race/test_rail_grinding.gd (the rail end through the race; a hit on the rail by the movement and the
  judge without a race). docs/FLOW_SYSTEM.md section 20 read in full against the code: as built. KI-072 resolved.

### Observations for the verdict notes (no criterion fails by them)
1. Default run margin thin: 1.2 to 2.1 s below 60 s in five runs of this tree (KI-066, open).
2. `RaceCourse._rail_clearance_problems` covers each rail at its own height; a transfer between rails of
   different heights passes heights that no check covers (I5, `03-traversal-validation`). Read only.
3. The window of a technical connector is measured from the last jump or hop; with the plan values (0.30 s, a
   jump rises for 0.30 s) nothing is paid outside the condition, but `transition_problems` bounds the window only
   below, so a longer authored window could pay a crossing whose air time comes from a rail end or a launch after
   an earlier jump. For `03-segment-templates` / `03-traversal-validation`. Read only.
4. KI-075 (builder): paths that no race drives; the Powerstep skid after a snap out of an E-held lane change.

### EXACT NEXT ACTION
Return the structured verdict: task_id REV-03-rail-grinding, reviewed_task_id 03-rail-grinding, reviewed_sha
eb5524be12c599e9c1d3a892d7fb0b9261565c39, verdict PASS, six criteria PASS, no issues, images_inspected empty (the
task has no visual criterion and no capture). Nothing else is owed. If a later session starts from here without a
verdict recorded: do not re-read code; take the evidence from `REVIEW_NOTES_session4.md` and return that verdict.

### Not run / not verified
- The builder's bite runs of the two new tests (reported in
  development/autonomy/evidence/03-rail-grinding-fix1-1/COMMANDS.md section 4; the reviewer is read-only).
- A hit on a rail through `RaceSimulation.step` (no valid course makes it). Human feel (KI-007): external.
