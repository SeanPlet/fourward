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
