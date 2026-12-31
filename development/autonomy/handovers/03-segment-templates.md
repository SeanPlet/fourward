# Handover: 03-segment-templates

## Goal
`scripts/track_generation` (layer S, after `scripts/race`): `TrackSegmentDefinition`, a segment registry, an
assembler (ordered segment ids -> multi-route `RaceCourse` of task 03-route-graph, stable ids from segment
position and local id), the eight templates of docs/plans/PHASE_03.md section 4.6 as data under
resources/maps/segments/, the fixed Phase 03 course, docs/TRACK_SEGMENT_GUIDE.md, TD entry (layer order,
`min_reaction_seconds`), the architecture scan. Evidence: development/autonomy/evidence/03-segment-templates/
(COMMANDS.md, SEGMENTS.md).

## STATE AT THE START OF SESSION 3 (the disk is ahead of the session 2 notes below)
Found on disk, written late in session 2 and not recorded by it:
- tests/track_generation/write_segments.gd (the writer tool), tests/track_generation/segment_kit.gd (shared
  registry/layout/assemblies, `view_of`, `safe_option_failures`), tests/track_generation/
  test_segment_safe_options.gd (expects 48 proxies, 3 drop lanes, 26 rows).
- The data files exist: resources/maps/shapes/major_blocker.tres, the eight files of resources/maps/segments/,
  resources/maps/segments/registry.tres, resources/maps/phase03_course.tres.
- Still missing: test_segment_registry.gd, test_course_assembly.gd, test_phase03_course.gd, every architecture
  change, every document, SEGMENTS.md, the time work.
Session 3 log is at the end of this file ("SESSION 3").

## STATE AT THE 71 % CONTEXT CHECKPOINT OF SESSION 2
- `tools/dev/import` ran clean after the nine scripts of scripts/track_generation were written: the nine
  classes registered (BranchPreview, CourseAssembly, SegmentCourseLayout, SegmentPlacement, SegmentPort,
  SegmentRegistry, SegmentTrack, TrackAssembler, TrackSegmentDefinition). No test has run on them yet, so
  runtime errors in them are still possible.
- Written and NOT YET RUN: tests/track_generation/segment_table.gd (the authoring table: `build_all(shapes,
  base_speed)`, `build_layout(shapes)`, `load_shapes(major)`, `major_shape()`, `derive_opportunities`,
  `detour_heading_deg`, constants FILES / REGISTRY_PATH / LAYOUT_PATH / MAJOR_SHAPE_PATH / COURSE_ID
  &"metro_phase03"). Final numbers of the course are in that file (they replace the sketch in "DESIGN"
  below where they differ): S01 60, U05 90, U06 80, R02 90, R03 90, R04 100, **F01 120**, F02 70 = 700 m,
  finish gate at 680 m = 56.7 s at 12 m/s; gates at 138, 365 (main; elevated 165), 580 (main; shortcut 24),
  680; elevated branch 240 m from main 200 to main 440; R04: climb 6..26 m, MERGE at 30 m, "M" at 46 m
  lane 2, drop ramp 68..84 m lanes 1..3, landing 84..98 m; F01: marker 2 m, fork 34 m, merge 110 m,
  shortcut 64 m (detour 76 m, heading knots by `detour_heading_deg`), rows 20 "B.", 29 ".B", 42 ".G".
- NOT WRITTEN YET: the writer tool, the data files (resources/maps/segments/*.tres, registry.tres,
  resources/maps/shapes/major_blocker.tres, resources/maps/phase03_course.tres), the four suites, the
  architecture changes, every document, the evidence files (COMMANDS.md has only section 1).
- No time work done yet (see "TIME").

## STATE AT THE FIRST CHECKPOINT OF SESSION 2 (kept for the list of classes)
Baseline before the task (session 1, HEAD dda06cf): `tools/dev/run_tests` exit 0, `suites=135 tests=983
failed=0`, `run_msec=59474` (COMMANDS.md section 1). **About 0.5 s of room under the 60 s rule: time must be
cut inside the write scope before the new suites fit (see "TIME").**

### Written in session 2 (all new, untested; `tools/dev/import` not yet run)
scripts/track_generation/:
- `segment_track.gd` `SegmentTrack` (Resource): branch (`MAIN` = &"main"), lane_count, lane_offset, length_m,
  enters, leaves, elevation_s/m, row_s/row_cells, gate_s (one entry per gate of the segment, `NO_GATE` = -1).
- `branch_preview.gd` `BranchPreview` (Resource): connector, marker_s, `min_reaction_seconds = 1.0` (plan
  value for TD-060), `REACTION_FLOOR_SECONDS = 0.5`; `lane_changes_needed`, `commit_s`, `preview_seconds`,
  `problems(fork, lane_count, speed_mps, lane_change_seconds)` = rule I4 with a named reason.
- `segment_port.gd` `SegmentPort` (RefCounted): branch, lane_count, lane_offset, height_m; `mismatches()`
  names "lane count mismatch", "lane index mismatch", "height mismatch".
- `track_segment_definition.gd` `TrackSegmentDefinition` (Resource): id, title, district, `scene_path`
  (String, stays empty: `PackedScene` is an engine class that layer S may not name, R2), entrance_transform,
  exit_transform, centerline_s/centerline_heading_deg (degrees to the right, linear between knots),
  length_m, stage_range, finish_gate, start_lanes, tracks, connectors, previews, collision_bounds,
  allowed_next, difficulty, traversal_seconds, anchors, opportunities, launches, rails, rail_transfers,
  max_supported_speed_mps, validation_version, validated_speeds_mps, validated_tick_rates. Functions:
  main_track, gate_count, is_start, track_of, entrance_ports, exit_ports, local_ids, centerline_transform(s),
  derived_bounds(lane_width_m), problems(lane_width_m), preview_problems(speed, lane_change_seconds).
- `segment_registry.gd` `SegmentRegistry` (Resource, `definitions`): `add()` returns the reason ("duplicate
  id: ..."), has_id, find, ids, `problems(lane_width_m)` ("duplicate id", "unknown neighbour", per template).
- `segment_course_layout.gd` `SegmentCourseLayout` (Resource): course_id, segment_ids, lane_width_m,
  countdown_seconds, time_limit_seconds, shape_keys, shapes; problems().
- `segment_placement.gd` `SegmentPlacement` (RefCounted): position, segment_id, generated, entrance,
  base_height_m, first_stage, route_ids, start_s, first_rows, first_connector; course_s(), proxy_id(),
  write_to(writer).
- `course_assembly.gd` `CourseAssembly` (RefCounted): course, problems, placements, previews, centerline_s,
  centerline_heading_deg; is_valid, placement_of, preview_problems, to_bytes (generic walk over the stored
  script properties of every resource), fingerprint (`SimHash.hash_bytes`).
- `track_assembler.gd` `TrackAssembler` (RefCounted): static `course_id_of(position, local_id)` =
  `(position + 1) * 1000 + local_id`, `alone_course_id`, `assemble(layout, registry)`,
  `assemble_alone(id, layout, registry)`, `neighbour_problems(before, after, check_allowed)` ("neighbour not
  allowed", "route mismatch", + the three of SegmentPort), `lead_in_for`, `finish_for` (generated ids
  &"LEAD_IN" 80 m with fork at 50 m, marker at 8 m; &"FINISH" 60 m, merge at 30 m, gate at 45 m).

### Facts found in session 2 (do not look up again)
- Layer S may name only `RefCounted`, `Resource`, `RandomNumberGenerator` of the engine classes
  (tests/architecture/architecture_scan.gd `SIMULATION_ENGINE_CLASSES`); value types (Transform3D, AABB,
  Vector3, Basis) are fine. No simulation script loads a file: the registry is a Resource file
  (resources/maps/segments/registry.tres) that the caller loads.
- `tests/architecture/test_layer_rules.gd`: `LAYERS` already holds `track_generation: S`; to do:
  `SIMULATION_ORDER` (line 74) append `"track_generation"`, add the new scripts to
  `KNOWN_SIMULATION_SCRIPTS`, and a fixture test in test_architecture_scan.gd that `order_findings` finds a
  script of scripts/race naming a class of scripts/track_generation (pattern: fixture tree `flow_layer`).
- ARCH: section 1.2 row of `scripts/track_generation` exists (text names manifest, generator: adjust to what
  is built), R12 in section 3.1 says track_generation "sits below race": refine by TD-060 (after race).
  `tests/architecture/test_interface_document.gd` `IMPLEMENTED` (line 14): append the nine class names and
  write one `gdscript` block per class in a new section 4.29 containing every public declaration and the mark
  "Implemented by task". Next free: **TD-060**, **KI-077**, ARCH **4.29**.
- My write scope does NOT hold resources/obstacles: the standing major blocker shape (copy of
  full_blocker.tres with tags blocks + major, key "M") must live under resources/maps/ (e.g.
  resources/maps/segments/shapes/major_blocker.tres or a sub-resource of the layout).
- The harness holds every .tres under resources/ for a run (`TESTS_HELD`): never mutate loaded data in a test;
  the assembler copies every list it hands to the course.
- Launch facts: a landing on the eligible surface without a press keeps 0.85 of the speed (no harm);
  trick window 0.3 s from 0.05 s after take-off, landing window the last 0.15 s. Powerstep chain gap 1.8 s.
- Safe-option pattern: tests/race/test_course_safe_options.gd (`run_past`, 1 s approach, 3 m beyond, pilot
  tests/race/recording_pilot.gd with `params.nearest_lane`); for a branch use a one-route "view" course with
  the lanes and rows of that route and a MovementConfig copy with that `lane_count`.

## DESIGN (decided in session 1, kept)
- R04: the main route climbs to E (the height of the elevated branch), the branch joins level by a `MERGE`,
  the standing major hazard (KI-050, key "M", lane 2) stands on that terrace, then the marked drop: over
  [a, b] the elevation of route 0 falls from E to 0 while a `LaunchRamp` (three middle lanes) rises by E with
  a small launch speed (1.0 m/s): a level deck that ends E above the surface; trick + perfect landing on the
  landing surface beyond b; the two outer lanes follow the slope (baseline bypass). The `DROP` connector kind
  stays unused (reasons in TD-060: LaunchJudge opens a launch only on `LAUNCHED` from a ramp lip; skill
  opportunities and launches lie on route 0 only, KI-073). Session 2 choice: **E = 3.2 m** (a 3.0 m blocker
  fits under the deck); air time of the drop 0.47 s = 8.5 m at 18 m/s, landing surface 16 m.
- Course (main about 680 m): S01 60, U05 90 (heading knots 0,15,45,75,90 m -> 0,0,24,0,0 degrees; three
  dodge rows 18 m apart "B.B..", ".B.B.", "B.B.." with lane 4 free = safe line; gate 0), U06 80 (marker
  about 10 m, technical FORK of main lanes [2,3,4] at 50 m to &"elevated", 3 lanes, lane_offset 2, rising to
  E), R02 90 (one rail 0.8 m on the branch), R03 90 (two rails in adjacent lanes + one transfer; gate 1 on
  both routes), R04 100, F01 100 (plain FORK of lanes [0,1] to &"shortcut", 2 lanes, shorter, rises as a
  "skyline", MERGE back; gate 2 on both), F02 70 (finish gate at 50 m). Stages: 4.
- Authoring rules: rows at least `2 x 0.16 x 18 + 0.6` m apart (plus proxy length), first proxy of a branch
  at least 18 m behind its fork, 1 m clearance from connector ends, anchors 1 m clear of proxies, a gap needs
  an anchor behind it with no proxy between, launch group differs from every hazard group, local ids 1..999
  unique per segment.

## TIME (the first risk)
Slowest suites in scope (ms): tests/race/test_recorded_scripts.gd 5659, test_race_simulation.gd 2271,
test_race_progress.gd 2154, test_race_determinism.gd 1734, test_course_safe_options.gd 1107,
test_route_progress.gd 1071, tests/flow/test_trick_landing.gd 1044, test_flow_speed.gd 1031,
test_skilled_vs_safe.gd 992. Levers named by 03-slipstream: set-ups 1.42 s in total (`RaceSetup.problems()`
runs `RaceCourse.problems()`, which builds every proxy, and `RaceSimulation.setup` builds them again),
`CleanFinishChecker.observe` 1.87 s, `copy_state_to` 2.45 s, hashing 2.42 s. Expected cost of the new
suites: about 1.1 s (safe options: about 100 proxy instances x 4 runs) + 0.3 s. Aim: cut at least 2 s in
scope, record before/after per suite in COMMANDS.md; never drop a proof, a rate or a speed.

## SESSION 3 (state at the 65 % context checkpoint; this section is the truth, the list below it is older)
### Verified by commands in session 3
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> exit 0,
  `SEGMENTS_SUMMARY segments=8 failures=0`; course `metro_phase03`: length 700 m, finish 680 m, checkpoints
  [138, 365, 580], routes 3, proxies 48, connectors 4, rails 3, transfers 1, anchors 20, opportunities 33,
  launches 1, fingerprint `093c39b7f605f596`; placements S01 0 / U05 60 / U06 150 (elevated starts) / R02 230 /
  R03 320 / R04 410 / F01 510 (shortcut = route 2) / F02 630; each template alone assembles (finish_s S01 105,
  U05 215, U06 205, R02 215, R03 215, R04 225, F01 245, F02 130). The data files on disk are those of the table.
- `tools/dev/run_tests -- --filter=track_generation` -> exit 0, `suites=1 tests=5 failed=0` (the safe-option
  suite: 1125 ms filtered, 759 ms in the whole run).
- `tools/dev/run_tests` (whole run, before the fix below) -> exit 1, `suites=136 tests=988 failed=1`,
  `run_msec=60812`. The one failure: tests/hygiene/test_scripts.gd, two lines of 101 columns
  (course_assembly.gd:7, track_assembler.gd:370). **Both lines are fixed (edited); the hygiene suite has NOT
  been run again yet** (`tools/dev/run_tests -- --filter=hygiene`).
- `tools/dev/run_tests -- --filter=tests/race/` -> exit 0 (18 suites, sum about 17.2 s; test_recorded_scripts
  5712, test_race_simulation 2280, test_race_progress 2214, test_race_determinism 1850, test_route_progress
  1152, test_course_safe_options 1088). `-- --filter=tests/flow/` -> exit 0 (22 suites, sum about 11.4 s).

### New file of session 3
- tests/race/setup_cost.gd (tool, `tools/dev/godot --headless -s res://tests/race/setup_cost.gd`): one set-up
  on the greybox course costs 4.1 ms median (course_problems 2.19 ms of which build_proxies 0.93 ms, a second
  build_proxies 0.93 ms in `RaceSimulation.setup`, HazardField 0.65 ms). Keep it only if the set-up is made
  cheaper and its numbers go into COMMANDS.md; else list it in `delete_files`.

### TIME: the open problem (the whole run is over 60 s: 60812 ms with one of the four new suites)
- The tree before the task was already at the limit (03-slipstream: 59279 to 59950 ms; its COMMANDS.md sections
  10 and 12.1 hold a profile of a whole run: steps 15.6 s, `copy_state_to` 124128 calls 2.45 s, hashing 2.42 s
  (scripts/core, out of scope), `CleanFinishChecker.observe` 205429 calls 1.87 s, set-ups 941 calls 1.42 s,
  snapshot 1.04 s). A filtered run has about 7 s of fixed cost (every suite script is loaded).
- Needed: about 1.5 s to be under 60 s with the three missing suites, about 3 s for a margin. Nothing cut yet.
- Candidates inside the write scope, none started: (1) one build of the proxies per set-up (`RaceCourse.problems`
  builds them, `RaceSimulation.setup` again: about 0.9 ms of 4.1 ms per greybox set-up, about 0.3 s per run;
  needs a new public function and its ARCH block); (2) `CleanFinishChecker.observe` (8 us per tick: racer copy
  2.5, hash 2.1 amortised, rest 3.4); (3) tests of tests/race and tests/flow that call `copy_state_to` /
  `Kit.read_state` in every tick where `copy_racer_to` (2.5 us instead of about 20 us) gives what they read
  (test_race_progress.gd lines 289, 306, 397; launch_kit.gd 229; skill_comparison_kit.gd 110); (4) a per-test
  timing probe (a SceneTree tool that calls each `test_*` of a suite on a bound suite object: see
  tests/harness/runner.gd `_run_case`) to find the slow tests of test_race_simulation.gd and
  test_race_progress.gd before editing them. Never drop a proof, a rate or a speed; pins must stay.
- If the target cannot be met after a genuine attempt: rule 11 of the contract (blocked / deferrable) with the
  measured values, only when everything else is finished and failed=0.

### AFTER THE PARTIAL RETURN (the supervisor sent a periodic checkpoint and "continue")
- Work goes on in the same session with step 2 of "EXACT NEXT ACTION": tests/track_generation/
  test_course_assembly.gd is being written. If that file exists and
  `tools/dev/run_tests -- --filter=track_generation` shows it with failed=0, it is done; if it exists and was
  never run, run it and the hygiene filter first.

### END OF SESSION 3 (returned `partial` on the supervisor's wrap-up at 76 % context)
- Done and verified at the end: `tools/dev/run_tests -- --filter=hygiene` -> exit 0, `tests=7 failed=0`;
  `tools/dev/run_tests -- --filter=track_generation` -> exit 0, `suites=2 tests=14 failed=0`
  (test_segment_registry.gd 9 tests 284 ms, test_segment_safe_options.gd 5 tests 965 ms).
- Written in session 3: tests/track_generation/test_segment_registry.gd (first acceptance criterion: the eight
  files with ids, names, districts and the roles of plan 4.6; the files against the table; duplicate id;
  unknown neighbour; six broken templates with their reasons); in tests/track_generation/segment_kit.gd the
  functions `differences(first, second, path)` (structural comparison of resources) and `table_definitions()`.
- **No whole default run was made after the fixes.** The last whole run (60812 ms, failed=1) is from before
  them; expect failed=0 and about 61 s now: the 60 s rule is NOT met yet and nothing was cut yet.
- Not started: test_course_assembly.gd, test_phase03_course.gd, every architecture change, every document,
  SEGMENTS.md, the time work. COMMANDS.md has sections 1 and 2 (session 3).

### Facts for the two missing suites (worked out in session 3; do not look up again)
- `RouteGraph.new(course).gates_of(route)` holds per stage the gate position or `RouteGraph.NO_GATE` (INF).
  Expected: route 0 [138, 365, 580, 680], route 1 (elevated, 240 m) [INF, 165, INF, INF], route 2 (shortcut,
  64 m) [INF, INF, 24, INF]. Connectors of the course in order: 0 FORK technical 0 -> 1 at 200 m (lanes
  [2,3,4] -> [0,1,2]), 1 MERGE 1 -> 0 at 240 / 440 m, 2 FORK 0 -> 2 at 544 m (lanes [0,1]), 3 MERGE 2 -> 0 at
  64 / 620 m.
- Ids of the course: `TrackAssembler.course_id_of(position, local) = (position + 1) * 1000 + local`: U06
  transition 3871; R02 rail 4801; R03 rails 5801 and 5802, transfer 5851; R04 drop group 6900, trick 6901,
  landing 6902; opportunity S01 row 1 lane 1 = local 21 -> 1021 (its proxy id 21); U05 row 0 lane 0 = local 10
  -> 2010 (its proxy id 30: the first row of U05 is row 2 of route 0). Alone, R02 stands at position 1: rail
  2801. Fingerprint of the course to pin: `093c39b7f605f596` (write_segments.gd prints it).
- Previews (rule I4, `BranchPreview.min_reaction_seconds` 1.0, floor 0.5): U06 marker 10 / fork 50 (course
  160 / 200) gives (50 - 18 x 0.16 - 10) / 18 = 2.062 s, needs 1.0 + 3 x 0.16 = 1.48 s; F01 marker 2 / fork 34
  (course 512 / 544) gives 1.618 s, needs 1.48 s. `CourseAssembly.preview_problems(18.0, 0.16)` must be empty;
  a marker at 40 m in a copy of U06 gives "the preview is too short".
- Neighbour fixtures: `Segments.copy_with_track(Segments.registry().find(&"R02"), 1)` then `lane_count = 2`
  ("lane count mismatch"), `lane_offset = 1` ("lane index mismatch"), `elevation_m = [3.0]` ("height
  mismatch"); `Segments.registry_with(copy)` + `TrackAssembler.assemble(Segments.layout(), ...)` -> `course ==
  null`. A layout copy without R04 gives "route mismatch: the route 'elevated' leaves 'R03' and does not enter
  'F01'" and "neighbour not allowed". A template with problems of its own is refused before the neighbour
  check (`_list_problems`), so a fixture must keep `definition.problems()` empty. `Resource.duplicate()`
  shares its lists: assign new lists, never change one in place (the harness holds the data files).
- KI-050 on the course: the one proxy with `is_major()` is "M" of R04, lane 2, 456 m on route 0, no schedule.
  Test with a `RaceSimulation` on `Segments.course().course` (one racer: `Kit.make_setup(rate,
  PackedInt32Array([0]))`, then `.course = ...`), the racer written by `Kit.read_state` / `Kit.write_state` as
  tests/race/rail_kit.gd `_place` does (`motion.reset_to_lane(2, course.lane_center(2))`, `route_id` 0, `s`
  446, `forward_speed` 12, `stage_index` 2, `checkpoints_passed` 2), stepped without input: one `hit` event
  with the tags [major, blocks] and that proxy id, then `recovered`; the racer then stands in lane 1 or 3.
- Rails: three in all (R02 the grind entry of plan 4.6; R03 the two rails and the ONE transfer of 01 "Begin
  with two rails and one transition"); say so in the guide and in TD-060.

## EXACT NEXT ACTION (session 4; step 1 and the first suite of step 2 are DONE)
1. DONE. `tools/dev/run_tests -- --filter=hygiene` (failed=0).
2. Write the two missing suites (small, data only; test_segment_registry.gd is DONE):
   test_course_assembly.gd (equal bytes
   and fingerprint on a repeat; ids = `TrackAssembler.course_id_of(position, local)`; `is_valid()`; negative
   fixtures with `Segments.copy_with_track` + `registry_with`: "lane count mismatch", "lane index mismatch",
   "height mismatch", "route mismatch", "neighbour not allowed"; preview rule I4 with `min_reaction_seconds`
   1.0 at 18 m/s and a preview that is too short), test_phase03_course.gd (every element of the description:
   main route 45 to 75 s at 12 m/s = finish 680 m / 12 = 56.7 s; fork of U06 technical with preview; elevated
   branch 3 lanes, two rails + one transfer in R03 and one rail in R02; the marked drop of R04 with its landing
   surface and the MERGE; shortcut 2 lanes with fork and merge in F01; the curve of U05 in
   `centerline_heading_deg`; gates on every active route at every stage boundary, one inside the elevated
   branch (R03, 165 m on route 1); anchors on every route; the major standing hazard "M" of R04 with a sideways
   placement (KI-050); skill opportunities with stable ids). Run `-- --filter=track_generation`.
3. Architecture: tests/architecture/test_layer_rules.gd `SIMULATION_ORDER` append "track_generation", the nine
   scripts into `KNOWN_SIMULATION_SCRIPTS`; a fixture tree + test in test_architecture_scan.gd (pattern
   `flow_layer`: a script of scripts/race that names a class of scripts/track_generation is an R12 finding);
   test_interface_document.gd `IMPLEMENTED` + the nine blocks in ARCH 4.29 (each block: every public
   declaration of the script, the mark "Implemented by task `03-segment-templates`").
4. Time work (see TIME above), then one whole run; record `run_msec`.
5. Documents: docs/TRACK_SEGMENT_GUIDE.md, TD-060 (layer order after race; `min_reaction_seconds` 1.0 with its
   reason; the drop as a launch deck, DROP connector unused; ids; scene_path a String), ARCH (1.2 row, 2.2 row,
   3.1 R12, 3.3, 4.29, 5 row "Track generation"), KNOWN_ISSUES (KI-050 note; new KI-077..), DEVELOPMENT_STATUS
   (Phase 03 task log row), evidence COMMANDS.md (sections for sessions 2 and 3) and SEGMENTS.md.
6. Final `tools/dev/import` and `tools/dev/run_tests`.

## OLDER NEXT-ACTION LIST (session 2; steps 1 and 2 are done)
1. `tools/dev/import` (registers the nine class names); fix parse errors.
2. Writer tool tests/track_generation/write_segments.gd (`extends SceneTree`, run with
   `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd`): builds the eight
   definitions, the registry and the layout from one GDScript table (tests/track_generation/segment_table.gd)
   and saves them with `ResourceSaver` to resources/maps/segments/*.tres, resources/maps/segments/registry.tres
   and resources/maps/phase03_course.tres; sets exit_transform = centerline_transform(length) and
   collision_bounds = derived_bounds(2.2).grow(0.5).
3. Suites under tests/track_generation/: test_segment_registry.gd, test_course_assembly.gd,
   test_segment_safe_options.gd, test_phase03_course.gd (filtered runs:
   `tools/dev/run_tests -- --filter=track_generation`).
4. Architecture: `SIMULATION_ORDER`, `KNOWN_SIMULATION_SCRIPTS`, R12 fixture, `IMPLEMENTED` + ARCH 4.29.
5. Make room in the default run, then one whole run; record `run_msec`.
6. Documents: docs/TRACK_SEGMENT_GUIDE.md, TD-060, ARCH (1.2 row, 3.1 R12, 3.3, 4.29, 5), KNOWN_ISSUES
   (KI-050; new KI-077.. for what stays open), DEVELOPMENT_STATUS, evidence COMMANDS.md and SEGMENTS.md.
7. Final `tools/dev/import` and `tools/dev/run_tests` (failed=0, `run_msec` under 60000).
