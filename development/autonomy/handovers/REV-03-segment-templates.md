# Handover: REV-03-segment-templates (independent review of 03-segment-templates)

Reviewer session 2, 2026-12-31. Reviewed snapshot `de24a3e5a3a9225d75166956e3d802f5c8f9274f`, HEAD `dda06cf`
on `dev/fourward-autonomy`. Read-only review: no project file was changed (this file is written on the
supervisor's instruction; everything else of the reviewer is in
`development/autonomy/evidence/REV-03-segment-templates/`).

**THE REVIEW IS COMPLETE. Session 2 returned the final structured verdict NEEDS_FIX before the supervisor's
message at 76 % context arrived, and returned the same verdict again after it. Nothing is partial and nothing
is left to continue. A fresh session, if one is started anyway, needs no reading beyond this file and
`REVIEW.md` and no command: it returns the same verdict (section "THE VERDICT" below).**

## STATE (this section is the truth)

### Files of the reviewer (all written, all final)
- `development/autonomy/evidence/REV-03-segment-templates/REVIEW.md`: commands and outcomes, the criteria
  table, the probe output, the three issues with expected, actual and fix hypothesis.
- `.../overlap_probe.gd` and `.../overlap_probe_output.txt`: the reviewer probe and its 20 lines of output.

### The tree
- `git diff --stat 234fd4e de24a3e` (snapshot of session 1 against the one of session 2): only
  `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json` and this handover differ, so the code,
  data, tests and documents are the ones that session 1 read whole.
- Among tracked files the working tree differs from the snapshot in `RUN_LOG.jsonl` and `tasks.json` only.
  `git hash-object` on the untracked files was denied; their identity with the snapshot rests on the task
  statement and matching line counts.

### Commands run in session 2 (repository root), with outcomes
- `tools/dev/import` -> exit 0, both progress blocks `[ DONE ]`, no error line.
- `tools/dev/run_tests` -> exit 0, `TESTS_SUMMARY suites=139 tests=1018 failed=0`,
  `TESTS_DURATION run_msec=58961`, `TESTS_HELD files=84 changed=0`, `engine_warnings=0`,
  `TESTS_LONG held_back=19`; test_course_assembly 8, test_phase03_course 12, test_segment_registry 9,
  test_segment_safe_options 5, test_architecture_scan 15, test_interface_document 6, test_layer_rules 12, each
  `failed=0`. (Session 1 on the same code: 58733 ms.)
- `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-segment-templates/overlap_probe.gd`
  -> exit 0, output file written.
- `tools/dev/run_tests -- --filter=hygiene` (after the probe file existed) -> exit 0, `tests=7 failed=0`.
- git: `status --short`, `rev-parse HEAD`, `cat-file -t` of both snapshots, two `diff --stat`,
  `ls-tree -r de24a3e -- <paths>`, `diff HEAD -- docs/KNOWN_ISSUES.md`.
- NOT run: `write_segments.gd` (it writes the data files), any long run.

## THE VERDICT (returned; repeat it unchanged if asked again)
task_id `REV-03-segment-templates`, reviewed_task_id `03-segment-templates`, reviewed_sha
`de24a3e5a3a9225d75166956e3d802f5c8f9274f`, verdict **NEEDS_FIX**, images_inspected none (non-visual task).

| Id | Status | Proof |
|---|---|---|
| AC1 | PASS | `tests/track_generation/test_segment_registry.gd`, 9 tests, failed=0 |
| AC2 | PASS | `tests/track_generation/test_course_assembly.gd`, 8 tests: no problem, equal bytes, fingerprint `093c39b7f605f596`, ids, five named refusals |
| AC3 | PASS | `tests/track_generation/test_segment_safe_options.gd`, 5 tests: every route, 48 proxy runs and 3 drop runs per speed (12, 18) and rate (60, 120), course and templates alone |
| AC4 | PASS | `tests/track_generation/test_phase03_course.gd`, 12 tests: every element of the description as data, three stepped runs |
| AC5 | PASS | architecture suites 15 + 6 + 12; the guide sections 2, 4, 7, 9; import exit 0; whole run failed=0 in 58961 ms |
| X1 | FAIL | added from 03 ("Routes diverge and rejoin visibly without invisible walls or camera clipping") and 09 tier A ("no invisible holes, fake platforms on playable routes"); the probe output |

Issues:
1. **REV-03-segment-templates-1, major, `branch-deck-intersects-main-lanes`.** The elevated branch lies
   exactly over the open main lanes 2 to 4 (`PROBE_PLAN max_dx_m=0.0 max_dz_m=0.0`). Measured at both rates
   and speeds: a main-route racer has the ramp surface of U06 inside its body from 204.1 to 215.2 m (38 to
   112 ticks, no hit) and the deck inside its body in the climb of R04 from 424.8 to 435.9 m with no input
   (37 to 112 ticks, no hit); the lane-4 blocker of U06 (proxy 74, 217.5 to 218.5 m, 3.0 m) stands 0.84 m
   out of the ramp, and opportunity 3024 is approached under the ramp; a jump under the deck puts the head
   at 3.3 m against the deck surface at 3.2 m (rows at 272 m and 386 m ask for it). By arithmetic the same
   pattern at both ends of the F01 shortcut (about 7.6 m in lane 1, 12.5 m in lane 0). KI-074 leaves
   centreline shapes to task `03-route-visuals-camera`, whose scope holds no map data, and no shape can move
   a 240 m branch off 240 m of straight main route between its fork and its merge. Fix: close or clear the
   lanes of the lower route where the other surface is nearer than the jump envelope (a wall shape under
   `resources/maps/shapes/`, or another layout of the ramp and the climb), move the blocker and its
   opportunity, clear the envelope under the deck (raise `DECK_M` or keep jump hazards out), add the rule to
   guide section 9 with a check and a negative fixture, write the files from the table, re-pin, update the
   guide sections 4 and 8, TD-060 and KI-077, record `run_msec`. The probe is the before/after measure.
2. **REV-03-segment-templates-2, minor, `assembler-ignores-registry-problems`.** `TrackAssembler.assemble`
   (`track_assembler.gd:70-88`) never asks `SegmentRegistry.problems()`; a registry file with a duplicate id
   assembles, the first id wins (`segment_registry.gd:31-36`).
3. **REV-03-segment-templates-3, minor, `unused-timing-probe-left-in-tests`.** `tests/race/setup_cost.gd`
   and its `.uid`, which the builder lists for deletion.

## EXACT NEXT ACTION
None for the reviewer. For the supervisor: schedule a focused repair of `03-segment-templates` for issue 1
with issues 2 and 3 in the same repair, then a fresh re-review; do not start `03-traversal-validation` on
this course before the repair passes, because it and `03-route-runs` pin the course.
