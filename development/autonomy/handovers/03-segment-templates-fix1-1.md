# Handover: 03-segment-templates-fix1-1 (repair of REV-03-segment-templates, cycle 1)

## Goal
Fix the three defects of the review `development/autonomy/evidence/REV-03-segment-templates/REVIEW.md`:
1. **major `branch-deck-intersects-main-lanes`**: no lane of a route may lie inside or under the surface of
   another route with less room than the jump envelope plus a slab; no proxy of one route reaches through the
   surface of another; rule in guide section 9, a check with a negative fixture, guide sections 4 and 8, TD-060,
   KI-077, re-pinned fingerprint and positions, `run_msec` recorded (room under 60 s is about 1 s).
2. **minor `assembler-ignores-registry-problems`**: DONE in session 1 (see below).
3. **minor `unused-timing-probe-left-in-tests`**: tests/race/setup_cost.gd and its `.uid` go (no delete tool:
   list both in `delete_files` of the structured output). Nothing names them.
Evidence folder: development/autonomy/evidence/03-segment-templates-fix1-1/ (COMMANDS.md holds session 1 only).

## END OF SESSION 4 (returned `partial` on the supervisor's wrap-up at 77 % context; THIS IS THE TRUTH, it
## supersedes every list below)
DONE and RUN in session 4 (outputs in the evidence file COMMANDS.md section 4):
- Step 3: the check is optimised (scripts/track_generation/route_clearance.gd, details in the next section).
- Step 4: tests/track_generation/test_phase03_course.gd re-pinned: 12 tests, failed=0.
- Step 5: NEW suite tests/track_generation/test_route_clearance.gd: 5 tests, failed=0 (the course and the
  eight alone keep their room; `headroom_m` against the tunables; the layout of the review as a hand-made
  fixture with pinned text "surface clearance: route 1 from 5.0 m to 95.0 m ... 0.27 m"; the threshold 3.6 /
  3.59 m; the same fixture on a main route turned 30 degrees; hazards on shared ground; route closure; U06
  with its climb at 14 m through `assemble` and `assemble_alone`).
- Step 6: architecture lists (`KNOWN_SIMULATION_SCRIPTS`, `IMPLEMENTED`) and the ARCH blocks of `RaceCourse`,
  `CourseRoute`, `SegmentTrack`, `TrackSegmentDefinition`, `SegmentCourseLayout`, `CourseAssembly`,
  `TrackAssembler` and the new block of `RouteClearance` (docs/ARCHITECTURE.md section 4.29):
  `tools/dev/run_tests -- --filter=architecture` -> `suites=3 tests=33 failed=0`.
NOT DONE, in this order (the next session starts here):
- A. Run `tools/dev/run_tests -- --filter=track_generation` once (all six suites together were not run after
  the last edits; each was run alone and passed) and `tools/dev/import` (new file test_route_clearance.gd
  needs its `.uid`).
- B. Step 7, evidence: an after-probe script in the evidence folder (brute force through
  `RaceCourse.to_world` on the assembled course: the runs of the reviewer's probe, PROBE_RAMP lane 1 -> 3
  behind the fork and PROBE_CLIMB lane 3 before the merge, and for every tick whether a surface of another
  route lies between feet and head; plus a list of the ground that two routes share with the height gap,
  which must be 0 or >= 3.6 m; plus the text that the U06 fixture with the climb at 14 m gives). Write its
  output beside it.
- C. Step 8, documents (NONE written yet for defect 1): docs/TRACK_SEGMENT_GUIDE.md sections 2, 3
  (`lane_shift`, branch knots, `headroom_m`), 4 (U06: fork 40 m, marker 8 m, the main route swings three
  lanes left, the branch climbs 26 -> 38 m beside it; R04: main climbs 4 -> 16 m, swings right 18 -> 44 m,
  merge 44 m, "M" at 60 m; F01: the shortcut is level; remove the false sentence "a 3.0 m blocker stands
  under it"), 5 (a registry with a problem of its own yields no course), 6 (the assembler asks
  `RouteClearance`; the wrap constants), 8 (positions: fork 190, merge 454, route 1 = 261.69 m, gate of
  route 1 at 173.85 m, "M" 469.5 to 470.5, previews 158 / 512), 9 (NEW RULE: where two routes cover the same
  ground their surfaces are one surface or at least `headroom_m` 3.6 m apart; no hazard of one route on
  ground of another inside its room; both sides of a connector coincide; a drop connector needs the same
  room); docs/TECHNICAL_PLAN.md TD-060 (registry problems refuse an assembly; the knots are data of the
  course; `RouteClearance`, headroom 3.6 = 1.5 + 1.8 + 0.3; new fingerprint `619fb0472b439a79`, old
  `093c39b7f605f596`); docs/KNOWN_ISSUES.md KI-074 (the world mapping is built now) and KI-077;
  docs/DEVELOPMENT_STATUS.md row. Grep each document for "50 m", "200", "440", "240", "skyline", "under it",
  "centerline" before editing.
- D. Step 9: `tools/dev/import`; `tools/dev/run_tests -- --filter=hygiene`; the whole `tools/dev/run_tests`
  (failed=0; record `run_msec`, it must stay under 60000; the reviewer's tree had 58961). If it is over:
  `tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=<suite>` shows where a suite
  spends its time (test_route_clearance.gd was 138 ms alone, most of it the shared kit assemblies).
- E. Structured output: `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid (defect 3);
  the probes check_cost.gd and the after-probe stay in the evidence folder.

## SESSION 4 PROGRESS (older than the section above)
- Step 3 DONE: `scripts/track_generation/route_clearance.gd` rewritten for speed, same rules and reason texts.
  Stations come from a per-route knot table (`_at_knots`, `_frame_at`, `_stretch`: straight stretch by
  arithmetic, a turning stretch by `CourseRoute.plan_at` on its two knots; a branch from `plan_at(route, 0)`),
  chunk pairs are listed once (`_pair_up`, `_pairs`, `_partners`), a pair whose height ranges keep rule 1 by
  themselves is skipped (`_note_heights`), proxies are looked up only on partner chunks, `SAMPLE_STATIONS` is
  now 1 (every station), `_find` no longer mixes the station of one step with the offset of another.
  Probe `development/autonomy/evidence/03-segment-templates-fix1-1/check_cost.gd` (run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-segment-templates-fix1-1/check_cost.gd`):
  `RouteClearance.problems` of the course 10526 us before, about 2600 us after (phases: closure 0.13, measure
  0.8, pair_up 0.2, surface 0.6, proxy 1.0 ms of which `build_proxies` 0.55); the eight alone 18097 -> 5800 us.
  `tools/dev/run_tests -- --filter=test_course_assembly`: 9 tests failed=0, suite 488 ms (607 before).
- Step 4 DONE (66 % context checkpoint of session 4): tests/track_generation/test_phase03_course.gd is
  re-pinned to the new layout and RUN: `tools/dev/run_tests -- --filter=test_phase03_course` -> `suites=1
  tests=12 failed=0`, suite 348 ms. The curve test is renamed
  `test_the_curve_of_u05_is_presentation_data_of_the_course` (reads `course().centerline_s`; the swings of U06
  and R04; `centerline_transform` is turned 24 degrees at 105 m; every placement entrance equals
  `centerline_transform(0, start)`; both sides of every connector within 1 mm through `to_world`; a copy
  without knots has the same lengths, gates and progress knots). Last run of the whole filter before that:
  test_course_assembly 9, test_segment_registry 9, test_segment_safe_options 5: all failed=0.
- NEXT, IN THIS ORDER (nothing of it is started):
  5. NEW SUITE tests/track_generation/test_route_clearance.gd (keep it under about 60 ms; direct calls of
     `RouteClearance.problems(course, 3.6)`): (a) the course and the eight alone-courses: no finding; a
     course of one route and `null`: empty; `Segments.layout().headroom_m` == `jump_apex_m` +
     `standing_height_m` + 0.3 of `Kit.load_movement()` and `Table.DECK_M` < headroom. (b) hand-made
     `RaceCourse` (5 lanes of 2.2 m, 200 m, `routes = [CourseRoute.create(100.0, 3, [], [], knots_s,
     knots_m)]`, fork `RouteConnector.create(Kind.FORK, 0, 50.0, 1, 0.0, [2,3,4], [0,1,2])`, merge `(Kind.MERGE,
     1, 100.0, 0, 150.0, [0,1,2], [2,3,4])`): the pattern of the review, branch straight over the lanes it
     forked from with ramps 4 -> 16 m and 84 -> 96 m to 3.2 m: expect exactly ["surface clearance: route 1
     from 5.0 m to 95.0 m lies on ground of route 0 with as little as 0.27 m between the two surfaces: they
     must be one surface or at least 3.6 m apart"]; the whole branch level at 3.6 m: no surface finding, at
     3.59 m: one ("from 0.0 m to 100.0 m ... 3.59 m"); the same ramp fixture on a main route that is turned
     30 degrees before the fork (`course.centerline_s = [0, 40]`, `centerline_heading_deg = [0, 30]`): the
     SAME text (proves the rotation of a branch by the heading of its fork); a branch 1 m too long (101 m):
     "route closure: connector 1 joins lanes that lie 1.00 m apart in the world: route 1 at 101.0 m and route
     0 at 150.0 m"; a branch with `centerline_s = [90, 100]`, `centerline_heading_deg = [0, 5]`: "route
     closure: ... run 5.00 degrees apart there" (plus a lanes finding); proxies (the course needs `shape_keys`
     / `shapes` of `Segments.layout()` and `row_s` / `row_cells`): a blocker row of the main route at 60 m in
     lane 3 on the level apron (branch level) -> "proxy clearance: proxy <id> of route 0 stands on ground of
     route 1, at 9.5 m of it, inside its room: from its surface to 3.6 m above it"; the same under a branch
     that is level at 3.6 m -> none; a gap "G" likewise. (c) through the assembler: U06 with
     `Segments.copy_with_track(registry.find(&"U06"), 1)` and `tracks[1].elevation_s = [14.0, 26.0]` (the climb
     starts inside the shared ground): `TrackAssembler.assemble(...)` has a course, `course.problems()` is
     empty, and its one problem starts with "course: surface clearance: route 1 from 15.0 m to" (run it, pin
     the text). `SegmentCourseLayout` with `headroom_m = 0.0`: "headroom_m must be a positive, finite number".
  6. ARCHITECTURE (NOT run since session 1; it will fail until done): add
     `res://scripts/track_generation/route_clearance.gd` to `KNOWN_SIMULATION_SCRIPTS` in
     tests/architecture/test_layer_rules.gd and `RouteClearance` to `IMPLEMENTED` in
     tests/architecture/test_interface_document.gd; docs/ARCHITECTURE.md: a block for `RouteClearance` in 4.29
     (public: constants `STATION_M`, `CHUNK_STATIONS`, `SAMPLE_STATIONS`, `EDGE_M`, `LEVEL_M`, `STRAIGHT_M`,
     `REFINE_M`, `CLOSURE_M`, `CLOSURE_RAD`, static `problems(course, headroom_m)`), and the blocks of
     `RaceCourse` / `CourseRoute` (`plan_at`, `centerline_s`, `centerline_heading_deg`, `PLAN_STRAIGHT_RAD`),
     `SegmentTrack` (`lane_shift`, `centerline_*`, `SWING_LIMIT_RAD`, `swing_heading_rad`, `swing_forward_m`),
     `TrackSegmentDefinition` (`track_plan`, `HEADING_TOLERANCE_RAD`), `SegmentCourseLayout` (`headroom_m`),
     `CourseAssembly` (no `centerline_*` any more), `TrackAssembler` (`LEAD_FORK_S`, `FINISH_MERGE_S`,
     `WRAP_SWING_HALF_M`, `WRAP_RAMP_M`, `WRAP_LEVEL_M`, `WRAP_ANCHOR_S`, `WRAP_SPACING_M`; `WRAP_RAMP_FROM` /
     `WRAP_RAMP_TO` are gone). Then `tools/dev/run_tests -- --filter=architecture` and fix what it names.
  7. EVIDENCE: an after-probe in the evidence folder (brute force through `RaceCourse.to_world`: for the runs
     of the reviewer, is a surface of another route inside the body; list of shared ground with height gaps);
     COMMANDS.md section 4 for session 4 (check cost before / after from the handover lines above, the suite
     results, fingerprint `619fb0472b439a79`).
  8. DOCUMENTS: guide sections 2, 3, 4 (false sentence "a 3.0 m blocker stands under it"), 5 (registry
     problems refuse an assembly), 6, 8, 9 (new rule; a drop connector needs the same room); TD-060; KI-074;
     KI-077; DEVELOPMENT_STATUS row.
  9. `tools/dev/import`; `tools/dev/run_tests -- --filter=hygiene`; whole `tools/dev/run_tests` (failed=0,
     record `run_msec`, must be under 60000). Structured output: `delete_files` tests/race/setup_cost.gd and
     tests/race/setup_cost.gd.uid (defect 3; evidence probe check_cost.gd stays in the evidence folder).

## END OF SESSION 3 (returned `partial` on the supervisor's wrap-up at 77 % context; THIS IS THE TRUTH)
Done and run after the checkpoint text below (outputs in the evidence file COMMANDS.md section 3):
- `tools/dev/import` exit 0 (RouteClearance, CourseAssembly, TrackAssembler registered).
- Before-measure: the new check on the OLD data names the defect of the review ("course: surface clearance:
  route 1 from 6.0 m to 234.0 m lies on ground of route 0 with as little as 0.32 m ...", and findings for U06,
  R02, R03, R04 and F01 alone). So the frame cache of `RouteClearance` works.
- tests/track_generation/segment_table.gd holds the new layout (constants `BESIDE_OFFSET` 5, `BRANCH_SHIFT` 3,
  `SWING_HALF_M` 13, helpers `swing_heading_deg()`, `swing_forward_m()`; U06, R04, F01, `_deck` changed as
  listed under "Numbers"). `write_segments.gd` ran with `failures=0`: the eight .tres files, the registry and
  the layout are written; course fingerprint `619fb0472b439a79` (old pin `093c39b7f605f596`); L1 =
  38.8472722477123, route 1 = 261.694544495425 m; world origins of the segments in COMMANDS.md 3.2.
- tests/track_generation/test_course_assembly.gd is RE-PINNED and passes (9 tests, failed=0): fingerprint,
  piece starts through `Table.swing_forward_m()`, port offset 5, refusal texts (offset 4), previews (158),
  the late marker (30 m), the wrap (fork 40, merge 40, heights, swing knots), and a new fixture in
  `test_a_list_that_is_no_course_is_refused_by_name`: the row of U06 at 40 m gives "course: proxy 70 lies less
  than 1.0 m from connector 0", at 50 m "course: proxy clearance: proxy 74 of route 0 stands on ground of route
  1, at 10.5 m of it, inside its room: from its surface to 3.6 m above it" (the blocker on the shared apron).
- `tools/dev/run_tests -- --filter=track_generation`: `suites=5 tests=36 failed=7`. test_segment_registry 9
  and test_segment_safe_options 5 pass on the new data ("M" at 60 m is fine with the launch runs). The 7
  failures are all in test_phase03_course.gd, NOT re-pinned yet: fork 200 -> 190, `course_s(0, 50.0)` -> 40.0,
  branch length 240, deck samples (now 0 at 24 m; 3.2 from 38 m on), mapped progress of the ends [190, 454],
  preview marker 158, piece starts of R02 / R03 (L1, L1 + 90), merge [1, 261.69.., 0, 454.0], main climb
  samples (start + 4.0 -> 0.0, start + 16.0 -> 3.2), the shortcut (level: [0, 0, 0]; re-word "skyline": it runs
  beside the main route), the curve test (reads `Segments.course().centerline_s`, which is gone: use
  `course().centerline_s`; the mapping IS turned by the curve now; add: both sides of every connector coincide
  through `course().to_world`), gate of route 1 (L1 + 135; `graph.mapped_progress(1, gate) == 365.0`; stage
  samples at gate - 0.1 and gate), "M" [0, 469.5, 470.5] and "60 m into the segment".
- **OPEN PROBLEM, do first: the check is too slow.** test_course_assembly.gd took 379 ms before the check was
  wired and 607 ms now (about 24 assemblies: roughly 9 ms each), and the room of the whole run under 60 s is
  about 1 s. The cost is `RaceCourse.plan_at` per station (it integrates from 0 over all knots each time).
  Fix as written in "EXACT NEXT ACTION" step 3: station frames per chunk by a windowed `CourseRoute.plan_at`
  (and/or prune knots that equal both neighbours in `TrackAssembler._finish_course`; pruning changes the
  fingerprint and the pin "knots >= 10" that session 3 added to test_course_assembly.gd line ~147). Measure
  with case_times.gd and the suite time; target: the suite back near 400 ms.
- NOT done: steps 3 (optimise), 4 (test_phase03_course.gd; a `lane_shift` check in test_segment_registry.gd is
  optional), 5 (new suite test_route_clearance.gd), 6 (architecture lists and ARCH blocks: the architecture
  filter was NOT run in session 3 and will fail until `route_clearance.gd` is listed and the blocks name the
  new declarations), 7 (probe), 8 (documents), 9 (import, hygiene, whole run, `run_msec`).

## STATE AT THE 65 % CHECKPOINT OF SESSION 3 (older than the section above; the code list still holds)
### Code that is written
- scripts/race/course_route.gd, race_course.gd (session 2): knots `centerline_s` / `centerline_heading_deg` on
  both, static `CourseRoute.plan_at(knots_s, knots_deg, s) -> [across, along, heading rad]`,
  `RaceCourse.plan_at(route_id, s)`, `centerline_transform` through it. Empty knots = straight, as before.
- scripts/track_generation/segment_track.gd, track_segment_definition.gd, segment_course_layout.gd (session
  2): `lane_shift`, branch knots, `swing_heading_rad`, `swing_forward_m`, `track_plan`, `derived_bounds` over
  all tracks, `_branch_shape_problems`, `headroom_m` (3.6).
- scripts/track_generation/course_assembly.gd (session 3): its own `centerline_s` / `centerline_heading_deg`
  are REMOVED (fields and `to_bytes`); the course holds the knots.
- scripts/track_generation/track_assembler.gd (session 3): `_place_centerlines` writes the knots of every
  track into the draft of its route (route 0 from the start of the course; a branch from the direction of its
  fork, `_fork_headings`), `_finish_course` copies the knots of route 0 into the course and clears all-zero
  knots; `_build` asks `RouteClearance.problems(_course, layout.headroom_m)` when `RaceCourse.problems()` is
  empty and lists the findings as "course: ..."; the generated wrap is new: `LEAD_FORK_S` 40, `FINISH_MERGE_S`
  40, `WRAP_SWING_HALF_M` 13, `WRAP_RAMP_M` 12, `WRAP_LEVEL_M` 2; the lead-in branch piece forks from the main
  lanes `_main_offset` (2 to 4), swings over 0 to 26 m on the level to the lanes of the port and climbs over 28
  to 40 m; the finish piece descends over 2 to 14 m beside the main route and swings over its last 26 m on to
  the lanes 2 to 4; lengths derived (`_swing_forward`). `WRAP_RAMP_FROM` / `WRAP_RAMP_TO` are gone.
- scripts/track_generation/route_clearance.gd (session 3, whole file rewritten): `RouteClearance.problems(course,
  headroom_m)`; reasons start with "route closure:" (the lanes of every connector coincide within 1 cm and the
  headings within 0.01 degree), "surface clearance:" (one surface within 1 mm, or `headroom_m` apart) and "proxy
  clearance:" (six points of every proxy on the ground of another route inside its room). Frames come lazily
  from `RaceCourse.plan_at`; relies on packed arrays inside `_frames` being written in place
  (`_frames[route][index] = ...`): verify by the fixtures (NAN would show as garbage).

### DESIGN (changed in session 3 against the note of session 1: the MAIN route swings, the branch is straight)
Root cause: a branch piece had no plan shape, so it lay on the lanes that it forked from. Fix: routes part and
join on one level surface and differ in height only where they share no ground. `DECK_M` stays 3.2, so the drop,
its windows and the stepped drop test stay. Why the main route swings and not the branch: 03 "Main:
baseline-safe, longer", plan 4.1 "the technical clean finish is strictly earlier", and F01 already works that
way (the main route detours, the shortcut is the chord). The course then needs NO branch knots (routes 1 and 2
are straight); the generated wrap uses a swinging branch piece, so both paths of the model are used.
Rule (guide section 9, TD-060, KI-077): where two routes cover the same ground, their surfaces are one surface
or at least `headroom_m` apart (plan value 3.6 = apex 1.5 + standing 1.8 + slab 0.3; a data test compares it
with the movement tunables); no proxy of one route stands on ground of another inside its room; both sides of
every connector coincide in plan with equal headings.

### Numbers for tests/track_generation/segment_table.gd (NOT written yet)
Constants: `SWING_HALF_M` 13.0, shift 3 lanes (6.6 m): peak = `SegmentTrack.swing_heading_rad(6.6, 13.0)` (about
29.8 degrees), forward = `SegmentTrack.swing_forward_m(peak, 13.0)` (about 24.84 m).
- U06 (main 80 m): main centreline knots 40 / 53 / 66 m -> 0 / -peak / 0 (swings LEFT behind the fork); marker
  8 m (was 10); technical fork of the lanes 2 to 4 at 40 m (was 50; I4: (40 - 2.88 - 8) / 18 = 1.618 s of 1.48
  s); elevated track: offset 2, `lane_shift` +3, straight, length 14 + forward (about 38.84), elevation knots 26
  / 38 m -> 0 / 3.2; rows 24 ".O.O." and 68 "B...B" and the three anchors stay.
- R02 / R03 decks (`_deck`): `lane_offset` 5, level at 3.2 m, straight, 90 m; everything else stays.
- R04 (main 100 m): main elevation knots 4 / 16 / 68 / 84 m -> 0 / 3.2 / 3.2 / 0; main centreline knots 18 / 31
  / 44 m -> 0 / +peak / 0 (swings RIGHT on the terrace level); elevated track: offset 5, level 3.2, straight,
  `lane_shift` -3, `leaves` false, length 18 + forward (about 42.84); MERGE from its end on to main 44 m (was
  30), lanes [0,1,2] -> [2,3,4]; "M" row at 60 m (was 46; its dodge approaches from 47.5 m, clear of the merge);
  main anchors 4 m lane 0 and 50 m lane 0 (was 36); branch anchor 4 m lane 1; drop 68 / 84 / 98 unchanged.
  Risk to watch: the launch runs of the safe-option suite start at 68 - speed m in the lanes 1 to 3 and now
  meet "M" (59.5 m) in lane 2; if they fail, move "M" to 62 m.
- F01: the shortcut is LEVEL (drop its elevation knots), straight, `lane_shift` 0; everything else stays. The
  main route leaves the ground of the shortcut about 14 m behind the fork and returns about 14 m before the
  merge; all rows lie outside.
- Expected course: main 700 m, finish 680, checkpoints 138 / 365 / 580, STARTS unchanged; fork 190 m, merge
  454 m; route 1 = (14 + forward) + 90 + 90 + (18 + forward), about 261.68 m (2.32 m SHORTER than the 264 m of
  the main route between fork and merge); its pieces start at 0, L1, L1 + 90, L1 + 180 with L1 = 14 + forward;
  gate of R03 on route 1 at L1 + 135; "M" 469.5 to 470.5; previews [0, 158.0, 29.12 / 18] and [2, 512.0,
  29.12 / 18]; anchors 20 (13 / 5 / 2), proxies 48, rows 26, opportunities 33 unchanged.

## EXACT NEXT ACTION (session 4: start at step 3; steps 1 and 2 are DONE, step 4 is done for
## test_course_assembly.gd only)
1. DONE. `tools/dev/import`, then `tools/dev/run_tests -- --filter=track_generation`.
2. DONE. tests/track_generation/segment_table.gd and `tools/dev/godot --headless -s
   res://tests/track_generation/write_segments.gd` (run it again after ANY change of the table or of what the
   assembler writes; it prints `SEGMENTS_COURSE ... fingerprint=` and exits non-zero on any assembly problem).
3. FIRST: optimise, then measure the cost of the check: `tools/dev/godot --headless -s res://tests/race/case_times.gd --
   --suite=res://tests/track_generation/test_course_assembly.gd` (before: suite 426 ms). If an assembly got
   more than about 3 ms slower: prune redundant knots in `_finish_course`, or compute the station frames per
   chunk by a windowed `CourseRoute.plan_at` (own plan is additive: frame(s + d) = frame(s) + plan_at(window
   knots with absolute headings, d); a branch is the rigid transform of its own plan from `plan_at(route, 0)`).
4. Re-pin the suites: test_course_assembly.gd (`COURSE_FINGERPRINT`; piece starts and lengths through
   `SegmentTrack.swing_*`; port pin offset 5; the refusal texts "leaves from lane 5 ... enters at lane 1" etc.;
   previews; lead-in fork 40, finish merge 40, heights of the wrap pieces; the "too short" marker: 30 m before
   the fork at 40), test_phase03_course.gd (fork 190, merge 454, branch length and samples, rails, gate, "M",
   the shortcut is level and beside, the test of the curve now reads `course().centerline_s`, the mapping IS
   turned by the curve, both sides of each connector coincide), test_segment_registry.gd (elevated offset of
   U06 stays 2; add `lane_shift`), test_segment_safe_options.gd (48 / 26 unchanged).
5. New suite tests/track_generation/test_route_clearance.gd: the course and the eight alone-courses have no
   finding (direct call); `headroom_m` against the tunables; hand-made `RaceCourse` fixtures: a branch straight
   over the lanes it forked from with a ramp and a 3.2 m deck (the pattern of the review: "surface clearance"
   with pinned stretch), the same deck at 3.6 m (ramps only), a blocker and a gap on a shared level apron
   ("proxy clearance"), a blocker under a 3.6 m deck (allowed), a branch 1 m too long ("route closure"), a
   swinging branch (U06 variant) whose climb starts inside the swing (through the assembler: "course: surface
   clearance").
6. Architecture: add `res://scripts/track_generation/route_clearance.gd` to `KNOWN_SIMULATION_SCRIPTS`
   (tests/architecture/test_layer_rules.gd) and `RouteClearance` to `IMPLEMENTED`
   (tests/architecture/test_interface_document.gd); ARCH 4.29 block for `RouteClearance`, and the blocks of
   `RaceCourse` / `CourseRoute` (4.16 / 4.26), `SegmentTrack`, `TrackSegmentDefinition`, `SegmentCourseLayout`,
   `CourseAssembly`, `TrackAssembler` must name every public declaration that changed (`plan_at`, knots,
   `lane_shift`, `swing_*`, `track_plan`, `headroom_m`, the new wrap constants; `centerline_*` left
   `CourseAssembly`). Run `tools/dev/run_tests -- --filter=architecture`.
7. Evidence: a probe script in the evidence folder (world lookup by brute force: for every tick of the
   reviewer's runs, is the surface of another route inside the body; plus the list of shared ground with the
   height gaps) and its output; the reviewer's probe as "before" (its `_gap` compares positions along the
   routes only, which is no measure once the routes lie beside each other); COMMANDS.md sections for session 3
   with the old and new fingerprint and the reason.
8. Documents: guide sections 2, 3, 4 (the false sentence "a 3.0 m blocker stands under it"), 5 (registry
   problems refuse an assembly), 6, 8, 9 (new rule); TD-060 (registry item, layout, headroom 3.6, the mapping);
   KI-074 (mapping now built here), KI-077; DEVELOPMENT_STATUS row.
9. `tools/dev/import`; `tools/dev/run_tests -- --filter=hygiene`; whole `tools/dev/run_tests` (failed=0,
   `run_msec` under 60000: record it). Structured output with `delete_files` tests/race/setup_cost.gd and
   tests/race/setup_cost.gd.uid.

## Facts found (do not look up again)
- Suites are found as tests/<area>/test_*.gd; a new suite needs no registration.
- Hit model (scripts/movement, OUT of scope): a wall cannot keep every racer out, and a wall under a low ramp
  reaches through its surface: walls were rejected as a fix.
- Movement tunables: standing 1.8 m, jump apex 1.5 m, lane change 0.16 s, cap 18 m/s, base 12 m/s, lane width
  2.2 m. Blocker: lateral -1..1, s -0.5..0.5, 3.0 m high. Opportunity approach: 12 m before the hazard.
- `RouteGraph` maps the progress of a branch piecewise linearly through its gates, so the branch need not be as
  long as the main route beside it. Connector ends, proxies, anchors and skill spans keep 1.0 m from each other.
- Layer order: race may not name track_generation. tests/architecture/test_interface_document.gd checks that
  the ARCH blocks hold every public declaration of RaceCourse, CourseRoute and the track_generation classes.
- The harness holds every .tres of resources/ (never mutate loaded data); `Resource.duplicate()` shares lists.
- Session 1 results (defect 2): `-- --filter=track_generation` 36 tests failed=0, architecture 33, hygiene 7
  (COMMANDS.md section 1). Start of session 3: track_generation `failed=2` (fingerprint `425b5fd6bc7bcffe`
  against the old pin `093c39b7f605f596`; "the course holds no heading"), both expected until the re-pin.
- Still to write for defect 2: one sentence in TD-060 and in guide section 5.
