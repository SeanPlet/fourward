# REV-03-route-graph: handover of the independent review

Review of task `03-route-graph`, snapshot `5011c51f801f6389549d4db524242a8a1194b13e`, HEAD `0d2fab8` on
`dev/fourward-autonomy`. Reviewer session 1 (`claude-fable-5-2`, effort max) stopped on the supervisor's message at
79 % of the context window and returned status partial. No project file was changed by the review. Written by the
review: this file (on the supervisor's instruction) and `development/autonomy/evidence/REV-03-route-graph/`
(`old_layout_probe.gd`, `old_layout_probe.txt`, `edge_probe.gd`, `edge_probe.txt`).

## State at the end of session 1

**No defect found. Provisional reading: AC1 to AC7 all pass on evidence that this session produced itself.** What
is left is listed under "Next action"; none of it is a criterion that is known to fail.

### Commands of session 1 and their outcomes

| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0; `first_scan_filesystem` and `loading_editor_layout` DONE; no `SCRIPT ERROR`, no `Parse Error` |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=125 tests=911 failed=0`; `TESTS_DURATION run_msec=55695`; `TESTS_HELD files=73 changed=0`; `TESTS_LONG held_back=17 included=0`. Route suites: connectors 10 tests 306 ms, progress 8 tests 1005 ms, skills 3 tests 73 ms, snapshots 3 tests 355 ms, validation 11 tests 37 ms, network 4 tests 1 ms |
| `tools/dev/run_tests -- --long` | exit 0; `TESTS_SUMMARY suites=125 tests=928 failed=0`; `run_msec=97412`; `TESTS_LONG held_back=0 included=17` |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/old_layout_probe.gd` | exit 0; `OLD_LAYOUT_SUMMARY runs=34 failed=0 verdict=pass` (see below) |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-graph/edge_probe.gd` | exit 0; `EDGE_SUMMARY checks=204 failed=0 verdict=pass` (see below) |
| `git status --short`, `git diff HEAD --stat`, `git diff HEAD -- scripts/...`, `git diff HEAD -- tests/` | Under `scripts/` only files of `flow`, `movement` and `race` changed or were added; no scene; in the existing tests only hash pins, the snapshot sizes and version, and field lists changed |

### What the two reviewer probes show

- **`old_layout_probe` (AC6, the regression anchor).** The 14 Phase 01 scripts, `recovery_skill`, `skill_safe` and
  `skill_skilled` were played at 60 and 120 ticks/s on the code under review. The state at the finish, written in
  the layout of snapshot version 5 (label 5, without `mapped_progress`), hashes to the OLD pin committed at HEAD in
  all 34 runs; written in the layout of version 6 it is byte-equal to `RaceSimulation.snapshot()` and hashes to the
  NEW pin; the two layouts differ by 8 bytes per racer; every finish tick and fraction is the pinned one (3794 +
  0.537312303970785 and 3442 + 0.780780945548513 at 60; 7589 and 6885 at 120); `mapped_progress` equals `s` on
  route 0. So every byte of those states other than the new field and the version is the one of before the task.
  Not covered by the probe: the four values of `tests/race/test_race_determinism.gd` (the four-racer race and its
  sample digest); they pass as re-pinned.
- **`edge_probe` (C1, C2, C4, section 4.5), at both rates and speeds.**
  - `later_stage`: a racer of stage 1 written before fork 1 runs over route 1 (minor hit, fall to the anchor at
    27 m, gate 0 of route 1 at 42 m): no checkpoint on route 1, stage and checkpoints unchanged there, progress
    never falls except at the fall, `stage_progress` is the one of the kit's tables in every tick; it then passes
    gate 1 on the main route at 124 m.
  - `falling_fork`: a racer below the surface without coyote time at fork 2 takes no connector, falls, and is put
    at the anchor of the main route at 76 m, stage unchanged.
  - `coyote_fork` (an observation, no defect): the same racer with coyote time that jumps in the tick of the fork
    stays on route 0 in a lane of the fork (96.1 m, in the air), lands on route 0 and passes gate 1 there once.
    This is the rule that the code and its comment state ("a racer that is below the surface ... takes no
    connector"). It is reachable only in the coyote time after a gap that ends 1.0 to about 1.8 m before a fork
    (coyote 5 ticks at 60 ticks/s, 18 m/s); no gate is skipped. Worth one sentence in the verdict notes.
  - `coyote_end`: the same at the end of route 1: the racer is beyond the end in the air, falls when it comes
    down, is put at the anchor of route 1, recovers and merges; no negative position, no checkpoint, stage 1.
  - `hit_in_change`: a fork taken in a lane change (`lane_from` -1) followed by a major hit (blocker at 1.55 m of
    route 1) and by a minor hit (low barricade): the hit comes while `lane_from` is -1; the racer never moves to a
    lane that route 1 does not have and ends on the centre of lane 1 (major, safe placement) or lane 0 (minor).
  - `slide_drop`: a sliding racer crosses the drop: slide ended, in the air at 2.5 m, lands on the main route, no
    event.
  - `finished`: a finished racer runs out over the merge of route 3 on to the main route; its mapped progress
    stays 176.0 and the ranking stays.

### Reading of the criteria so far

| ID | Reading | Basis |
|---|---|---|
| AC1 | pass | `tests/race/test_route_connectors.gd` read in full (fork over 3 forks and 5 lanes, merge with lane map, drop with re-based height and landing, edges on 4 routes, minor hit, major hit, fall and the three recoveries on route 1), every stepping test over `Kit.RATES` and `Routes.SPEEDS`; 10 tests pass; edge probe |
| AC2 | pass | `test_route_progress.gd` and `route_tour.gd` read in full (static samples, both sides of the six connectors, 11 route changes per race judged against the kit's tables, same-tick merge cases); 8 tests pass. The builder's `progress_continuity.txt` not opened, the tool not re-run |
| AC3 | pass | C1 gate table test, C2 tour and stage equality at connectors, C4 fall tests, C5 finish gate on route 3; edge probe `later_stage` |
| AC4 | pass | `test_route_validation.gd` read in full: one negative fixture per named defect (connector into another stage, gate missing on an active route, overlapping connectors, lane map out of range, anchor beyond a gate, elevation step without a connector), each also refused at race set-up; 11 tests pass. "An anchor beyond a gate" is an anchor at or beyond the finish gate by mapped progress; anchors beyond a checkpoint are filtered per stage by `RouteGraph.anchor_usable` (tested by the fall test). Judged a faithful reading |
| AC5 | pass | `test_route_snapshots.gd` read in full; `SNAPSHOT_VERSION` 6; version 5 layout and routes 4 and -1 refused; `tests/flow/test_flow_state.gd` refuses versions 1 to 5 |
| AC6 | pass | The pins diff (44 hashes, no finish value), `docs/TESTING_GUIDE.md` lines 961 to 1010 (all 44 old and new values and the reason; checked against the diff), `test_free_run.gd` and `test_hazard_run.gd` untouched and passing, and `old_layout_probe` |
| AC7 | pass | Import exit 0; default run exit 0, `failed=0`, 55695 ms; before 52095 and after 55596 / 55569 recorded in the builder's `COMMANDS.md` sections 1, 8.3 and 9.3 |

## Next action for the next reviewer session (small; no heavy re-reading needed)

1. Optional re-check, about 1 minute each: `tools/dev/import` and `tools/dev/run_tests` if the tree could have
   changed; the snapshot must still be `5011c51f801f6389549d4db524242a8a1194b13e`.
2. `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd --
   --out=res://development/autonomy/evidence/REV-03-route-graph/progress_continuity.txt`; expect exit 0, 91 lines,
   `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0 verdict=pass`; open
   the builder's `development/autonomy/evidence/03-route-graph/progress_continuity.txt` and compare the summary.
3. Read, for accuracy against the code that session 1 read: `docs/TECHNICAL_PLAN.md` TD-057;
   `docs/ARCHITECTURE.md` section 4.26; KI-073 and KI-074 and the KI-066 sentence in `docs/KNOWN_ISSUES.md`; the
   row of `03-route-graph` in the Phase 03 task log of `docs/DEVELOPMENT_STATUS.md`. Points to compare: skill
   opportunities and launches on route 0 only; a branch is a straight placeholder for the presentation; one lane
   count per route over its whole length; the route change after the sweep and before the landing; the clearance
   of 1 m and the set-up rule (18 / 60 + 0.3 = 0.6 m); `run_msec` 52095 before and 55596 after.
4. Not read in session 1: `tests/race/test_route_skills.gd` (3 tests, pass) and
   `tests/movement/test_route_network.gd` (4 tests, pass). Neither carries an acceptance criterion alone.
5. Return the verdict: `task_id` `REV-03-route-graph`, `reviewed_task_id` `03-route-graph`, `reviewed_sha`
   `5011c51f801f6389549d4db524242a8a1194b13e`, one entry per AC1 to AC7. If steps 2 to 4 find nothing, the verdict
   that the evidence of session 1 supports is PASS, with the `coyote_fork` observation in the notes of AC1.

## Not verified by session 1

The content of the task's documents (step 3); the progress report on the reviewer's side (step 2); the two test
files of step 4. The builder's `run_msec` before the task (52095) comes from its evidence and cannot be measured
again on this tree.
