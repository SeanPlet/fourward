# REV-03-route-graph: session 4 verification log

Reviewer session 4 (`claude-fable-5-2`, effort max), 2026-12-30. Reviewed snapshot
`558aad09aaa806b7a628ddc92e68850ea824f1af` of task `03-route-graph`, HEAD `0d2fab8` on `dev/fourward-autonomy`.
No project file was changed. Written by this session: this file; the four probe outputs beside it were written
again by the runs below.

## The snapshot is the tree that was reviewed

| Check | Outcome |
|---|---|
| `git cat-file -t 558aad09...` | `commit` |
| `git diff --stat 9f5b61500b8e... 558aad09...` (the snapshot of session 2 against this one) | 7 files: `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`, `handovers/REV-03-route-graph.md` and three files of `evidence/REV-03-route-graph/`. No script, test, resource or document of the task |
| `git diff --stat 558aad09...` (snapshot against the working tree) | Tracked content differs only in `RUN_LOG.jsonl` (+3) and `tasks.json`; every other row is an untracked file, which this command shows as deleted |
| `git ls-tree -r -l 558aad09... -- <the 18 untracked task files>` against `ls -l --time-style=full-iso` of the same files | Every byte size equal (for example `route_graph.gd` 17732, `test_route_connectors.gd` 31536, `COMMANDS.md` 39650); every modification time at or before 2026-12-30 10:48:57 +0200, before the snapshot at 12:05:01Z |
| `git hash-object <the same files>` | Denied by the permission mode (not run). The match above is therefore by byte size and time, not by hash |

## Commands and outcomes

| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0; `first_scan_filesystem` and `loading_editor_layout` DONE; no `SCRIPT ERROR`, no `Parse Error` |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=125 tests=911 failed=0`; `TESTS_DURATION run_msec=55487`; `TESTS_HELD files=73 changed=0`; `TESTS_LONG held_back=17 included=0`; `engine_warnings=0`. Route suites: `test_route_connectors` 10, `test_route_progress` 8, `test_route_skills` 3, `test_route_snapshots` 3, `test_route_validation` 11, `test_route_network` 4, all `failed=0`. `test_free_run` 5, `test_hazard_run` 7, `test_recorded_scripts` 10, `test_skilled_vs_safe` 5, `test_flow_state` 9, all `failed=0` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/old_layout_probe.gd` | exit 0; `OLD_LAYOUT_SUMMARY runs=34 failed=0 verdict=pass`: for 17 scripts at both rates the finish state written in the layout of version 5 hashes to the pin of HEAD and in the layout of version 6 to the new pin; `skill_safe` 3794 / 7589, `skill_skilled` 3442 / 6885 with the old fractions |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/edge_probe.gd` | exit 0; `EDGE_SUMMARY checks=204 failed=0 verdict=pass` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/replay_probe.gd` | exit 0; `REPLAY_SUMMARY checks=60 failed=0 verdict=pass` |
| `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=res://development/autonomy/evidence/REV-03-route-graph/progress_continuity.txt` | exit 0; `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0 verdict=pass` |
| `git diff --no-index --stat development/autonomy/evidence/03-route-graph/progress_continuity.txt development/autonomy/evidence/REV-03-route-graph/progress_continuity.txt` | no output, exit 0: the builder's file and this run are identical |
| `git diff HEAD -U1 -- <the nine changed old test files>` | Only the 44 hash pins, the snapshot version (5 to 6), the sizes (221 to 229, 448 to 456, 1633 to 1665), two field lists and the refused versions (1 to 4 becomes 1 to 5) changed. No finish tick or fraction changed; no assertion was removed or loosened |
| `git diff HEAD --stat -- scripts resources tests docs` | Under `scripts/` only `flow`, `movement` and `race`; `resources/maps/greybox_course.tres` gains four empty fields |
| `Grep run_msec=` in the builder's `COMMANDS.md` | line 13 `52095` (before the task), line 472 `55596` and line 560 `55569` (after) |

Not repeated in this session: `tools/dev/run_tests -- --long` (session 2: exit 0, `suites=125 tests=928 failed=0`,
on code that the first check above shows unchanged). It is not part of AC7.

## Read in this session

`scripts/race/route_graph.gd`, `scripts/movement/route_network.gd`, `scripts/movement/route_connector.gd`,
`scripts/race/course_route.gd` in full; the whole diff of the eight changed scripts with `_advance` and `_fall` of
the integrator and `advance` and `is_ahead` of the tracker in full; `tests/race/route_kit.gd`, `route_tour.gd`,
`test_route_connectors.gd`, `test_route_progress.gd`, `test_route_validation.gd`, `test_route_snapshots.gd` in
full; `docs/TESTING_GUIDE.md` section 9.3 (all 44 old and new values compared one by one with the diff of the
pins: every pair matches); the task entry and description in `tasks.json`; `docs/plans/PHASE_03.md` sections 4.2
and 4.5; the task-log row of `docs/DEVELOPMENT_STATUS.md`.

## Result

AC1 to AC7 pass on the evidence above. No defect found.

Observations, none of them a defect against AC1 to AC7:

1. A racer that is below the surface (falling where it lost the ground, coyote time included) takes no
   connector; at a fork it stays on its route, at the end of a branch it falls back to that branch's anchor. No
   gate is skipped (`edge_probe.txt`, cases `falling_fork`, `coyote_fork`, `coyote_end`).
2. A fork is chosen by the lane the racer moves to (`lane_to`); a fork taken during a lane change leaves
   `lane_from` at -1 on the branch until the change ends (TD-057; covered by
   `test_a_racer_that_changes_lane_at_a_fork_goes_where_its_change_leads`, `edge_probe.txt` and
   `replay_probe.txt`).
3. "An anchor beyond a gate" is refused as an anchor at or beyond the finish gate by mapped progress. A fall
   takes the greatest anchor at or behind the place of the fall on the racer's own route among those its stage
   may use, so no other static case can place a racer beyond its next gate.
4. Skill opportunities and launches exist on route 0 only (KI-073) and a branch is a straight placeholder for the
   presentation (KI-074). Both belong to later Phase 03 tasks.
5. The default run takes 55.5 s: under the 60 s of AC7, above the deferred 50 s target that KI-066 already holds.
