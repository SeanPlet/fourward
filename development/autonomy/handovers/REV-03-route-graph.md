# REV-03-route-graph: handover of the independent review

Review of task `03-route-graph`, HEAD `0d2fab8` on `dev/fourward-autonomy`. Reviewer sessions 1 and 2
(`claude-fable-5-2`, effort max). No project file was changed by the review. Written by the review: this file (on
the supervisor's instruction) and `development/autonomy/evidence/REV-03-route-graph/` (`old_layout_probe.gd/.txt`,
`edge_probe.gd/.txt`, `replay_probe.gd/.txt`, `progress_continuity.txt`).

## State at the end of session 2

**Every check of the review is done. No defect was found. All of AC1 to AC7 pass on evidence that session 2
produced itself; the verdict that the evidence supports is PASS.** Session 2 returned status partial only because
the supervisor's context message (77 %) said so. Nothing is left but to return the verdict (see "Next action").

### The snapshot

- Session 2 reviewed `9f5b61500b8e2b178ab5694dd09b11d8aa8ca14d` (session 1: `5011c51f...`). Between the two,
  `git diff --stat` shows only `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`, the reviewer's
  evidence files and this handover: no script, test, resource or document of the task.
- The working tree was that snapshot: tracked content differed only in `RUN_LOG.jsonl` and `tasks.json`; every
  untracked file under `scripts/movement`, `scripts/race`, `tests/race`, `tests/movement` and the builder's evidence
  folder had the byte size of `git ls-tree -r -l 9f5b615...` and a modification time before the snapshot.

### Commands of session 2 and their outcomes

| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0; `first_scan_filesystem` and `loading_editor_layout` DONE; no `SCRIPT ERROR`, no `Parse Error` |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=125 tests=911 failed=0`; `TESTS_DURATION run_msec=55769`; `TESTS_HELD files=73 changed=0`; `TESTS_LONG held_back=17 included=0`. Route suites: connectors 10 tests, progress 8, skills 3, snapshots 3, validation 11, network 4, all `failed=0` |
| `tools/dev/run_tests -- --long` | exit 0; `TESTS_SUMMARY suites=125 tests=928 failed=0`; `run_msec=97390`; `TESTS_LONG held_back=0 included=17` |
| `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=res://development/autonomy/evidence/REV-03-route-graph/progress_continuity.txt` | exit 0; 91 lines; `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0 verdict=pass`; `git diff --no-index --stat` against the builder's file: no output (identical) |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/old_layout_probe.gd` | exit 0; `OLD_LAYOUT_SUMMARY runs=34 failed=0 verdict=pass` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/edge_probe.gd` | exit 0; `EDGE_SUMMARY checks=204 failed=0 verdict=pass` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/replay_probe.gd` (new in session 2) | exit 0; `REPLAY_SUMMARY checks=60 failed=0 verdict=pass`: a fork taken in the tick of a lane press (`lane_from` -1 on the branch for 9 / 18 states): every snapshot of the window restored and replayed gives the bytes of the first run after every tick and its end hash; a branch of a branch (routes 1, 4, 1, 0): progress never falls, gains at most the progress of one tick, equals the graph's in every tick, stage changes only at gate 0 of route 1, one checkpoint |
| `git diff HEAD --stat`, `git diff HEAD -- scripts/...`, `git diff HEAD -U0 -- <the nine changed old tests>` | Under `scripts/` only `flow`, `movement` and `race`; in the old tests only the 44 hash pins, the snapshot version and sizes and field lists changed; no finish tick or fraction; no assertion weakened |
| `Grep` of the builder's `COMMANDS.md` | `run_msec=52095` (line 13, before), `55596` (line 472) and `55569` (line 560, after) |

Read in session 2: the required reading; the task entry of `tasks.json`; `route_graph.gd`, `route_network.gd`,
`route_connector.gd`, `course_route.gd` in full; the diffs of every changed script (with `_advance`, `_fall`,
`RaceSimulation.step`, `RaceProgressTracker.advance` and `is_ahead` in full); `route_kit.gd`,
`test_route_connectors.gd`, `test_route_validation.gd`, `test_route_snapshots.gd`, `test_route_skills.gd` in full and
the same-tick merge test of `test_route_progress.gd`; `docs/TESTING_GUIDE.md` lines 958 to 1010 (all 44 old and new
values compared with the diff: every pair matches); TD-057 items 1 to 5, KI-073, KI-074 and the task-log row of
`docs/DEVELOPMENT_STATUS.md` (all accurate against the code and the measured numbers).

### The criteria, ready for the verdict

| ID | Status | Evidence |
|---|---|---|
| AC1 | PASS | `tests/race/test_route_connectors.gd` (10 tests, each over 60 and 120 ticks/s and 12 and 18 m/s: fork over 3 forks and all 5 lanes, lane change at a fork, merge with lane map, drop with 2.5 m and the landing on route 0, edges of 4 routes, minor hit, major hit, fall and the three recoveries on route 1); `tests/movement/test_route_network.gd`; default run `failed=0`; `edge_probe.txt` |
| AC2 | PASS | `tests/race/test_route_progress.gd` (8 tests); `evidence/REV-03-route-graph/progress_continuity.txt` (identical to the builder's): 0 samples not rising on 4 routes, difference 0.0 at 6 connectors, 44 route changes with gain equal to the progress of the movement and at most one step, 24 same-tick merge cases ranked as the kit's tables say; `replay_probe.txt` (nested branch) |
| AC3 | PASS | `RaceProgressTracker.advance` reads the gates of the racer's route (`NO_GATE` is INF); `test_a_gate_counts_only_for_a_racer_of_its_stage_on_its_route`, the two fall tests, `test_the_finish_gate_spans_the_branch_that_reaches_it`, the "stage stays" checks at every connector; `edge_probe.txt` (`later_stage`, `coyote_end`); `replay_probe.txt` |
| AC4 | PASS | `tests/race/test_route_validation.gd`: a negative fixture with the named reason and no race set up for each of the six defects, and 18 more. "An anchor beyond a gate" is an anchor at or beyond the finish gate by mapped progress; an anchor has route, position and lane only and a fall takes the greatest usable anchor at or behind the place of the fall on the racer's route, so no other static case exists (`RouteGraph.anchor_usable` filters per stage). A faithful reading |
| AC5 | PASS | `tests/race/test_route_snapshots.gd` (3 tests: replay from 8 or more ticks around a fall on a branch, a drop, a fork in a lane change and a merge in the air; version 6; the layout of version 5 and routes 4 and -1 refused); `tests/flow/test_flow_state.gd` (versions 1 to 5 refused); `replay_probe.txt` |
| AC6 | PASS | The pins diff (44 hashes, no finish value); `docs/TESTING_GUIDE.md` section 9.3 (all 44 pairs and the reason); `test_free_run.gd`, `test_hazard_run.gd` and `motion_state.gd` unchanged and passing; `old_layout_probe.txt` (34 runs: the finish state in the layout of version 5 hashes to the pin of HEAD; 3794 / 3442 at 60 and 7589 / 6885 at 120 with their fractions) |
| AC7 | PASS | Import exit 0; default run exit 0, `failed=0`, 55769 ms; before 52095 and after 55596 / 55569 recorded in the builder's `COMMANDS.md` |

Notes for the verdict (observations, no defect): (1) a racer below the surface in coyote time takes no connector
(reachable only after a gap that ends 1.0 to about 1.8 m before a fork; no gate is skipped; `edge_probe`
`coyote_fork`). (2) A fork is chosen by `lane_to`; a fork taken during a lane change leaves `lane_from` at -1 until
the change completes (TD-057 item 3; hits and replay in that state covered by the two reviewer probes). (3) Skill
opportunities and launches on route 0 only (KI-073); a branch is a straight placeholder for the presentation
(KI-074): both are owned by later Phase 03 tasks and outside AC1 to AC7.

## Next action for the next reviewer session (minutes; do not re-read the code)

1. Compare the snapshot id of the new task prompt with `9f5b61500b8e2b178ab5694dd09b11d8aa8ca14d`:
   `git diff --stat 9f5b61500b8e2b178ab5694dd09b11d8aa8ca14d <new id>` must show only supervisor ledgers, this
   handover and files of `development/autonomy/evidence/REV-03-route-graph/`. If it shows anything else, review that
   change.
2. Optional, about one minute each: `tools/dev/import` and `tools/dev/run_tests` (expect exit 0,
   `suites=125 tests=911 failed=0`, `run_msec` about 55.7 s).
3. Return the verdict PASS: `task_id` `REV-03-route-graph`, `reviewed_task_id` `03-route-graph`, `reviewed_sha` the
   id of the new prompt, one entry per AC1 to AC7 from the table above, no issue, the three notes above.

## Not verified

`tests/race/route_tour.gd` and the rest of `tests/race/test_route_progress.gd` were read in full by session 1 and
not again by session 2 (their results were reproduced). The builder's `run_msec` before the task (52095) comes from
its evidence and cannot be measured again on this tree. How a course with branches is drawn and plays is outside
this task (KI-074, task `03-route-visuals-camera`).
