# Handover: REV-03-segment-templates (independent review of 03-segment-templates)

Reviewer session 1, 2026-12-31. Reviewed snapshot `234fd4e44df9ebdbd4446dafc3cf60a457560143`, HEAD `dda06cf`
on `dev/fourward-autonomy`. Read-only review: no project file was changed (this file is the only one written).
**Session 1 returned PARTIAL on the supervisor's message at 75 % context. No final verdict was given.**

## STATE AT THE END OF SESSION 1 (this section is the truth)

### Commands run by the reviewer (repository root; do not repeat unless the tree changed)
- `git status --short`, `git log --oneline -8`, `git diff HEAD --stat`, `git rev-parse HEAD` (dda06cf27fd4...).
- `git diff HEAD -- tests/race/race_kit.gd tests/race/recording_pilot.gd tests/race/test_recorded_scripts.gd`
  and `git diff HEAD -- tests/architecture`: read whole.
- `tools/dev/import` -> exit 0, both progress blocks `[ DONE ]`, no error line.
- `tools/dev/run_tests` -> exit 0, `TESTS_SUMMARY suites=139 tests=1018 failed=0`,
  `TESTS_DURATION run_msec=58733`, `TESTS_HELD files=84 changed=0`, `engine_warnings=0`. In it:
  test_course_assembly 8 tests 173 ms, test_phase03_course 12 tests 219 ms, test_segment_registry 9 tests
  17 ms, test_segment_safe_options 5 tests 766 ms, test_architecture_scan 15, test_interface_document 6,
  test_layer_rules 12, all `failed=0`.
- NOT run: the filters `-- --filter=track_generation` and `-- --filter=architecture` on their own (their suites
  passed inside the whole run), any long run, any own probe. `write_segments.gd` must NOT be run by a
  reviewer: it writes the data files.

### Read whole
Pack 13, 05, 03, 01, 09; docs/plans/PHASE_03.md; the task entry in tasks.json; the builder handover; the
evidence COMMANDS.md; docs/TRACK_SEGMENT_GUIDE.md; docs/TECHNICAL_PLAN.md TD-060 (lines 3747 to 3893); the
nine scripts of scripts/track_generation; tests/track_generation (table, kit, writer, four suites);
scripts/race/race_course.gd, route_graph.gd; scripts/movement/ground_profile.gd, route_network.gd,
grind_rail.gd, rail_field.gd. NOT read: SEGMENTS.md, ARCH 4.29, the KI rows, the DEVELOPMENT_STATUS row.

### Per criterion, as far as session 1 got (a fresh session may confirm quickly; nothing found against them)
- **AC1** reads PASS: test_segment_registry.gd (ids, names, districts, roles of plan 4.6 per template; files
  equal the authoring table; `add` refuses a duplicate id with its reason; `problems` names "duplicate id"
  and "unknown neighbour").
- **AC2** reads PASS: test_course_assembly.gd (equal bytes on a repeat, pinned fingerprint
  `093c39b7f605f596`, ids = (position + 1) * 1000 + local id with pins, `course.problems()` empty, refusals
  "lane count mismatch", "lane index mismatch", "height mismatch", "route mismatch", "neighbour not allowed").
- **AC3** reads PASS. Question 1 of the first checkpoint is RESOLVED: the check runs on a one-route view
  (`Segments.view_of`), and scripts/movement/movement_integrator.gd uses the network only for the lane count
  of the route (line 168), connector crossing (288), the end of a route (320) and the drop height of a
  `DROP` connector (730); no elevation is read; a rail takes only an airborne, falling racer inside an entry
  volume in the lane of the rail (`RailField.entry`), and no run of the check jumps there (rows and entry
  volumes compared by hand). So the view moves a racer as the course does between connectors. Note, not a
  defect: at 18 m/s the run into U06 row 68 m lane 4 starts at 199.5 m, before the fork at 200 m.
- **AC4** reads PASS: test_phase03_course.gd (56.7 s; technical fork with preview; 3-lane branch; rails 4801,
  5801, 5802 and transfer 5851; merge at 440 m and the marked drop 6900 to 6902; shortcut 64 m against 76 m;
  curve knots; gates 138/365/580/680, 165 on route 1, 24 on route 2; anchors 13/5/2; the major blocker with
  the sideways placement, stepped at both rates and speeds). Three rails is a fair reading of plan 4.6. The
  drop as a launch deck on route 0 behind a level merge is forced by KI-073 and stated in TD-060 item 6.
- **AC5** reads PASS: scan and fixture tree, the guide (fields section 2, templates section 4, ids section
  7, rules section 9), import exit 0, whole run exit 0 `failed=0`, 58733 ms (builder: 58911, 58614, 59047).
- Test helpers: worker threads only step the loops; set-up, checks and every pinned hash are kept.

### The one question that is still open (it decides PASS or NEEDS_FIX)
**Geometry of the authored course against 03 ("Routes diverge and rejoin visibly without invisible walls or
camera clipping") and 09 (tier A: "no invisible holes, fake platforms on playable routes").** Facts found:
- The elevated branch has `lane_offset` 2 and no shape of its own; the guide says it is "a deck 3.2 m above
  the main route (a 3.0 m blocker stands under it)". resources/obstacles/full_blocker.tres: `height_max = 3.0`.
- U06: the branch ramp climbs from 0 m at 204 m to 3.2 m at 224 m over grid lanes 2 to 4, which stay open on
  route 0 behind the fork; the main row at 218 m `B...B` puts a 3.0 m blocker in lane 4 where the ramp is at
  about 2.24 m, and a main-route racer in lanes 2 to 4 from 204 m to about 215 m stands inside the ramp.
- R04: all five main lanes climb from 0 m at 416 m to 3.2 m at 436 m while the deck above lanes 2 to 4 is at
  3.2 m; nothing closes main lanes 2 to 4 there, so a main-route racer in them passes through the deck from
  about 424.75 m to 436 m.
- The simulation keeps routes apart, so no suite sees it. TD-060 says nothing about it. The guide section 12
  names **KI-074 ("a branch has no shape of its own in the world yet")** and `RaceCourse.centerline_transform`
  says a branch is a straight line beside its parent "until task 03-route-visuals-camera gives routes their
  shapes". If KI-074 and TD-057 leave the world shape of every branch to that task, this is an open item of
  an earlier accepted task and at most a minor note here (propose: record it in KI-077 or KI-074 so that
  task 03-route-visuals-camera does not find it after the scripts of 03-route-runs are recorded). If they do
  not, it is a major issue of this task (fingerprint `branch-deck-intersects-main-lanes`; fix hypothesis:
  close or clear main lanes 2 to 4 under the ramp of U06 and under the deck before the climb of R04, or let
  only lanes 0 and 1 reach the terrace, then write the files, re-pin the fingerprint and update the guide).

### Minor candidate (does not fail a criterion by itself)
`TrackAssembler.assemble` never asks `SegmentRegistry.problems()`: a registry file with a duplicate id or an
unknown neighbour still assembles (the first id wins). Fingerprint `assembler-ignores-registry-problems`.

## EXACT NEXT ACTION (fresh session; about five reads and one command)
1. Read the row of KI-074 in docs/KNOWN_ISSUES.md (section C, lines about 393 to 397; also KI-073, KI-077,
   KI-050, KI-066 there) and grep docs/TECHNICAL_PLAN.md TD-057 (from line 3267) for "centerline" and
   "shape": decide the open question above.
2. Check the row of `03-segment-templates` in docs/DEVELOPMENT_STATUS.md against the facts above (run times
   58911, 58614, 59047; 139 suites, 1018 tests; nothing drawn yet) and glance at SEGMENTS.md.
3. Optional: `tools/dev/run_tests -- --filter=track_generation` (expect `suites=5 tests=35 failed=0`).
4. Write development/autonomy/evidence/REV-03-segment-templates/REVIEW.md (commands, outcomes, findings) and
   return the final structured verdict: task_id `REV-03-segment-templates`, reviewed_task_id
   `03-segment-templates`, reviewed_sha `234fd4e44df9ebdbd4446dafc3cf60a457560143`; one criteria entry each
   for AC1 to AC5. PASS if the open question is an accepted open item (with the minor notes); NEEDS_FIX if not.
