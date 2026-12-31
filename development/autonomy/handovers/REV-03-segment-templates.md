# Handover: REV-03-segment-templates (independent review of 03-segment-templates)

Reviewer session 2, 2026-12-31. Reviewed snapshot `de24a3e5a3a9225d75166956e3d802f5c8f9274f`, HEAD `dda06cf`
on `dev/fourward-autonomy`. Read-only review: no project file was changed (this file is written on the
supervisor's instruction; everything else of the reviewer goes to
`development/autonomy/evidence/REV-03-segment-templates/`).
**Session 2 updated this file on the supervisor's message at 65 % context. The decision is made (NEEDS_FIX);
what is left is the review file and the structured verdict.**

## STATE AT THE END OF SESSION 2 (this section is the truth)

### The tree
- `git diff --stat 234fd4e de24a3e` (the snapshot of session 1 against the one of session 2): only
  `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json` and this handover differ. The code, data,
  tests and documents under review are the ones that session 1 read.
- `git diff --stat de24a3e` (snapshot against the working tree): among tracked files only `RUN_LOG.jsonl` and
  `tasks.json` differ; the untracked files show as deletions because git does not see them. `git hash-object`
  on the untracked files was denied (no approval surface), so their identity with the snapshot rests on the
  task statement and on the line counts of that stat (they match what was read).

### Commands run in session 2 (repository root)
- `git status --short`, `git rev-parse HEAD` (dda06cf27fd4...), `git cat-file -t` of both snapshots (commit),
  the two `git diff --stat` above, `git ls-tree -r de24a3e -- <paths>`, `git diff HEAD -- docs/KNOWN_ISSUES.md`.
- `tools/dev/import` -> exit 0, both progress blocks `[ DONE ]`, no error line.
- `tools/dev/run_tests` -> exit 0, `TESTS_SUMMARY suites=139 tests=1018 failed=0`,
  `TESTS_DURATION run_msec=58961`, `TESTS_HELD files=84 changed=0`, `engine_warnings=0`,
  `TESTS_LONG held_back=19`. In it: test_course_assembly 8 tests 187 ms, test_phase03_course 12 tests 224 ms,
  test_segment_registry 9 tests 21 ms, test_segment_safe_options 5 tests 728 ms, test_architecture_scan 15,
  test_interface_document 6, test_layer_rules 12, all `failed=0`. (Session 1: 58733 ms. Builder: 58911,
  58614, 59047.)
- NOT run: `write_segments.gd` (it writes the data files; a reviewer must not run it), any long run.

### Read in session 2
Pack 03, 05, 09, 13; docs/plans/PHASE_03.md; the task entry and the entry of `03-route-visuals-camera` in
tasks.json; docs/TRACK_SEGMENT_GUIDE.md whole; TD-057 item 12 and TD-060 whole; KI-073 to KI-077; the rows of
docs/DEVELOPMENT_STATUS.md; SEGMENTS.md; u06 and r04 `.tres` whole, the rows and heights of r02, r03, f01;
track_segment_definition.gd lines 1 to 200; segment_registry.gd; test_segment_safe_options.gd and
segment_kit.gd whole; test_phase03_course.gd lines 1 to 200 and 450 to 616; test_course_assembly.gd lines 86
to 185; `RaceCourse.centerline_transform`; movement_config.gd (apex, heights); the obstacle shapes.

### Per criterion (decided)
- **AC1 PASS**: test_segment_registry.gd, 9 tests, failed=0 in the run of session 2.
- **AC2 PASS**: test_course_assembly.gd, 8 tests: `course.problems()` empty, equal bytes on a repeat, the pinned
  fingerprint `093c39b7f605f596`, ids from position and local id, the five named neighbour refusals.
- **AC3 PASS**: test_segment_safe_options.gd, 5 tests: the loop of `segment_kit.safe_option_failures` runs
  every route (`course.route_count()`), every proxy (48 counted) and every lane of the drop (3), at 12 and
  18 m/s and at `Kit.RATES` 60 and 120, for the course and for each template alone.
- **AC4 PASS**: test_phase03_course.gd, 12 tests (56.7 s; fork, preview, branch of three lanes; three rails
  and one transfer; merge and marked drop; shortcut 64 m against 76 m; curve; gates; anchors; major hazard).
- **AC5 PASS**: architecture suites 15 + 6 + 12; the guide (fields section 2, templates 4, ids 7, rules 9);
  import exit 0; whole run exit 0, failed=0, 58961 ms.
- **Added criterion X1 FAIL** (03 "Routes diverge and rejoin visibly without invisible walls or camera
  clipping"; 09 tier A "no invisible holes, fake platforms on playable routes"; the task: "the greybox is
  drawn from data"): see the major issue. Verdict **NEEDS_FIX**.

### The open question of session 1 is DECIDED: a major issue of this task
Fingerprint `branch-deck-intersects-main-lanes`. KI-074 and TD-057 item 12 leave the *centreline shapes* to
task `03-route-visuals-camera`, but that task cannot resolve this: its scope holds neither `resources/maps`
nor `scripts/track_generation` nor `scripts/race`, the main route is straight from U06 to R04, the fork (200 m)
and the merge (440 m) fix both ends of a branch of the same length (240 m), so the branch can only lie over
the grid lanes 2 to 4. The builder made that the design itself: `segment_table.gd:45-47` ("a full blocker of
3.0 m stands under their decks"), guide section 4, `test_phase03_course.gd:87` ("elevated over the main
route"), `derived_bounds`. The vertical layout was checked for that one case only. Facts, all from the data:
1. **U06** (`u06_viaduct_split.tres:92-103`): the ramp of route 1 rises from 0 m at 204 m to 3.2 m at 224 m
   over the grid lanes 2 to 4, which stay open on route 0 behind the fork. A standing racer (1.8 m,
   `movement_config.gd:53`) of the main route in those lanes cuts the ramp surface from 204 m to 215.25 m.
2. **U06**: the main row at 218 m `B...B` puts a full blocker (3.0 m, `full_blocker.tres:14`) in lane 4
   where the ramp is 2.24 m high: 0.76 m of it stand out of the ramp in lane 2 of the branch, and the
   perfect dodge 3024 (local 24, approach 205.5 to 218.5 m, lane 4) lies inside the ramp. The guide's "a
   3.0 m blocker stands under it" is false here.
3. **R04** (`r04_drop_and_roll.tres:66-86`): all five main lanes climb from 0 m at 416 m to 3.2 m at 436 m
   while the deck of route 1 lies at 3.2 m over the lanes 2 to 4 until the merge at 440 m; no proxy closes
   those lanes (the last main row before is the gap at 386 m, the next the blocker at 456 m). A standing
   main-route racer passes through the deck from 424.75 m to 436 m: on the safe baseline route, without an
   input.
4. **Under the deck, 224 to 416 m**: jump apex 1.5 m (`movement_config.gd:20`) + 1.8 m = 3.3 m, above the
   deck surface at 3.2 m. The main rows `O.L.O` (272 m, low barricade in lane 2) and `..G..` (386 m, gap in
   lane 2) ask for that jump under the deck.
5. **F01**, smaller: behind the fork (544 m) and before the merge (620 m) the main lanes 0 and 1 stay open
   while the shortcut ramp (0 to 3.2 m over 2 to 14 m) leaves and joins in the same lanes; the main route
   swings away at 3 degrees per metre, so lane 1 is clear after about 7.6 m (ramp 1.5 m) and lane 0 after
   about 12.5 m.
No check and no authoring rule of the guide (section 9) covers where one route lies over another; KI-077
does not list it. Tasks 6 and 7 pin the course (checker reports, recorded scripts) before task 8 draws it.

### Minor issues (they do not fail a criterion alone)
- `assembler-ignores-registry-problems`: `TrackAssembler.assemble` (track_assembler.gd:70-88) never asks
  `SegmentRegistry.problems()`; a registry file with a duplicate id or an unknown neighbour assembles (the
  first id wins, `segment_registry.gd:31-36`).
- `unused-timing-probe-left-in-tests`: `tests/race/setup_cost.gd` and its `.uid`, which the builder itself
  lists for deletion.

## EXACT NEXT ACTION (if a fresh session is needed; no more reading is required)
1. Optional, only if context allows: a reviewer probe in the evidence folder
   (`overlap_probe.gd`, run with `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-segment-templates/overlap_probe.gd`)
   that steps a main-route racer through the ramp of U06 and the climb of R04 on the assembled course
   (`tests/flow/launch_kit.gd::race_at`, `RouteGraph.elevation`) and prints the heights. The verdict does not
   depend on it: the facts above are data. The hygiene suite scans `res://scripts`, `res://scenes` and
   `res://tests` only, so a probe under `development/` does not touch the default run.
2. Write `development/autonomy/evidence/REV-03-segment-templates/REVIEW.md` (commands, outcomes, the facts
   above).
3. Return the structured verdict: task_id `REV-03-segment-templates`, reviewed_task_id `03-segment-templates`,
   reviewed_sha `de24a3e5a3a9225d75166956e3d802f5c8f9274f`, verdict **NEEDS_FIX**; criteria AC1 to AC5 PASS
   and X1 FAIL; issues: `branch-deck-intersects-main-lanes` (major), `assembler-ignores-registry-problems`
   (minor), `unused-timing-probe-left-in-tests` (minor). Fix hypothesis of the major issue: close the lanes
   of the lower route with solid authored proxies (a wall shape under `resources/maps/shapes/`) wherever the
   surface of the other route is nearer than the jump envelope, or re-lay the ramp and the climb so that no
   open lane lies under them; move the lane-4 blocker of U06 and its opportunity out of the ramp; raise the
   deck above apex + standing height + slab or keep jump hazards out of the lanes under it; add the rule to
   guide section 9 with a check and a negative fixture (`CourseAssembly.problems` or a suite of
   `tests/track_generation/`); write the files from the table, re-pin the fingerprint and the positions,
   update guide sections 4 and 8, TD-060 and KI-077.
