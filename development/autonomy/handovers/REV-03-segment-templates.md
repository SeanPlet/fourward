# Handover: REV-03-segment-templates (independent review of 03-segment-templates)

Reviewer session 4, 2026-12-31 (claude-fable-5-2, effort max). **CYCLE 2**: re-review after the repair
`03-segment-templates-fix1-1`. Reviewed snapshot `858b6172ebb79c60cf896f3b2eef8a754b2572fb`, HEAD `dda06cf` on
`dev/fourward-autonomy`. Read-only review: no project file was changed. This file is written on the
supervisor's instruction (66 % context checkpoint of session 4); everything else of the reviewer is in
`development/autonomy/evidence/REV-03-segment-templates/`.

**THE REVIEW OF CYCLE 2 IS COMPLETE. Session 4 returns the structured verdict PASS with one minor issue
carried. Nothing is partial. A fresh session, if one is started anyway on the same snapshot, needs no command:
it reads `REVIEW_CYCLE2.md` in the evidence folder and returns the same verdict (below).**

Cycle 1 (snapshot `de24a3e`, verdict NEEDS_FIX, three issues) is history: `REVIEW.md` in the evidence folder
and `development/autonomy/reviews/REV-03-segment-templates-1.json`.

## STATE (this section is the truth)

### Files of the reviewer (all written, all final)
- `development/autonomy/evidence/REV-03-segment-templates/REVIEW_CYCLE2.md`: the verdict table, the state of
  the three issues of cycle 1, the observations, the checkpoint log C1 to C4 with every command and outcome.
- `.../clearance_probe.gd` and `.../clearance_probe_output.txt`: the independent probe of cycle 2.
- `.../REVIEW.md`, `.../overlap_probe.gd`, `.../overlap_probe_output.txt`: cycle 1, unchanged.

### Commands run in session 4 (repository root), with outcomes
- git: `rev-parse HEAD`; `diff --stat 58290f4 858b617` (ledger files and the reviewer's record only);
  `diff --stat 858b617` (tracked: `RUN_LOG.jsonl`, `tasks.json` only); `ls-tree -r -l 858b617 -- <paths>`
  against `wc -c` of the files on disk (equal, at the start and at the end); `diff HEAD -- scripts/race/...`;
  `diff de24a3e 858b617` of the suites and four data files; `status --short` (unchanged at the end).
- `tools/dev/import` -> exit 0, both blocks `[ DONE ]`, no error line.
- `tools/dev/run_tests` run 1 -> exit 0, `suites=140 tests=1025 failed=0`, `run_msec=59638`,
  `TESTS_HELD files=84 changed=0`, `engine_warnings=0`.
- `tools/dev/run_tests` run 2 (nothing else running) -> exit 0, `suites=140 tests=1025 failed=0`,
  `run_msec=58774`, `TESTS_HELD files=84 changed=0`, `engine_warnings=0`; hygiene 7 tests failed=0 with the
  probe file in the tree.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-segment-templates/clearance_probe.gd`
  -> exit 0, `CLEAR_SUMMARY places_and_ticks_that_break_the_room=0`.
- NOT run: `write_segments.gd` (it writes the data files), the long run.

## THE VERDICT (returned; repeat it unchanged if asked again on this snapshot)
task_id `REV-03-segment-templates`, reviewed_task_id `03-segment-templates`, reviewed_sha
`858b6172ebb79c60cf896f3b2eef8a754b2572fb`, verdict **PASS**, images_inspected none (non-visual task).

| Id | Status | Proof |
|---|---|---|
| AC1 | PASS | `tests/track_generation/test_segment_registry.gd`, 10 tests, failed=0 |
| AC2 | PASS | `tests/track_generation/test_course_assembly.gd`, 9 tests: no problem, equal bytes, fingerprint `619fb0472b439a79`, ids, named neighbour refusals, registry refusals |
| AC3 | PASS | `tests/track_generation/test_segment_safe_options.gd` (unchanged since cycle 1), 5 tests on the new data |
| AC4 | PASS | `tests/track_generation/test_phase03_course.gd`, 12 tests; 700 m, finish 680 m, 56.7 s |
| AC5 | PASS | architecture suites 15 + 6 + 12; guide sections 2, 4, 7, 9; import exit 0; whole run failed=0 twice, 59638 and 58774 ms |
| X1 | PASS | `clearance_probe_output.txt`: 0 places and 0 ticks; rule 19 of the guide, `RouteClearance`, negative fixtures |

Issues of cycle 1: 1 (major, `branch-deck-intersects-main-lanes`) fixed; 2 (minor,
`assembler-ignores-registry-problems`) fixed; 3 (minor, `unused-timing-probe-left-in-tests`) still open and
carried with the PASS: `tests/race/setup_cost.gd` and its `.uid` are untracked, the builder has no delete
command, and the supervisor applies `delete_files` to tracked files only.

## EXACT NEXT ACTION
None for the reviewer. For the supervisor: after the lineage is committed, `tests/race/setup_cost.gd` and
`tests/race/setup_cost.gd.uid` are tracked; remove them (a later task with `tests/race/**` in scope lists both
in `delete_files`). Task `03-route-visuals-camera` should read the two observations in `REVIEW_CYCLE2.md`
section 1 (the level aprons behind forks and before merges need marked edges; the detour of F01 turns 3
degrees per metre).
