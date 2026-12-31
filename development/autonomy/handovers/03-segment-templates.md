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

## SESSION 4 (this section is the truth; state at the 68 % context checkpoint)
### Verified by commands in session 4
- `tools/dev/import` -> exit 0 (at the start of the session, before the new test files).
- `tools/dev/run_tests -- --filter=track_generation` -> exit 0, `suites=4 tests=34 failed=0`, suite times in
  that filtered run: test_course_assembly 409 ms (8 tests), test_phase03_course 295 ms (12 tests),
  test_segment_registry 62 ms (9), test_segment_safe_options 787 ms (5). **Step 2 is DONE: all four suites of
  tests/track_generation exist and pass.**
- `tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=<suite path>` (new tool, see below)
  on the two new suites: test_course_assembly `tests=8 failed=0 msec=193` (the repeat test 115 ms),
  test_phase03_course `tests=12 failed=0 msec=270` before the tour was shortened.

### Files of session 4
- NEW tests/track_generation/test_course_assembly.gd: the course is assembled without a problem (placements,
  starts, stages, routes); equal bytes and fingerprint on a repeat, pinned `093c39b7f605f596`, each template
  alone too, other bytes for changed data; ids = (position + 1) * 1000 + local id (the course holds **40**
  opportunity ids: 33 + 2 + 3 + 1 + 1; pins 3871, 4801, 5801, 5802, 5851, 6900, 6901, 6902, 1021, 2010; R02
  alone 2801); neighbour refusals with their exact texts ("lane count mismatch", "lane index mismatch",
  "height mismatch", "route mismatch", "neighbour not allowed"); `neighbour_problems` on pairs; lists that are
  no course; rule I4 (previews 2.062 s and 1.618 s of 1.48 s needed, a marker at 40 m "the preview is too
  short", floor 0.5 s); each template alone between LEAD_IN and FINISH.
- NEW tests/track_generation/test_phase03_course.gd: every element of the description as data (main route
  56.7 s; fork of U06 technical on to the 3-lane branch with preview; R02 rail, R03 two rails + one transfer;
  R04 merge + marked drop + landing surface; F01 shortcut 2 lanes, 64 m against 76 m, rejoin; the curve in
  `CourseAssembly.centerline_heading_deg`; gates [138, 365, 580, 680] / [-, 165, -, -] / [-, -, 24, -]; anchors
  13 / 5 / 2; 33 skill opportunities = 12 slides + 21 dodges, per segment [2, 6, 4, 6, 3, 1, 6, 5]) and three
  stepped checks on the assembled course at both rates: the crash into "M" of R04 (one `hit` [major, blocks],
  the racer stands up in lane 1 at the place of the crash: KI-050), the drop with trick 6901 and perfect
  landing 6902 (25 FLOW, at 12 and 18 m/s), and a run without input from 195 m through the fork, the gate of
  the branch (checkpoint 2) and the merge to 445 m.
- NEW tests/race/case_times.gd (a tool, no suite): prints `CASE_TIME msec= checks= failed= test=` per test of
  one suite and `CASE_TIMES suite= tests= failed= msec=`. Made for the time work of step 4.
- CHANGED tests/track_generation/segment_kit.gd: `registry()` and `layout()` hold what they loaded (static
  vars): a filtered run and a tool no longer parse the files at every call.
- tests/race/setup_cost.gd (session 3) is still there, unused by a suite: keep only if its numbers are used.

### END OF SESSION 4 (returned `partial` on the supervisor's wrap-up at 75 % context)
- The 18 lines over 100 columns of the two new suites were wrapped. Last commands of the session, both after
  the last edit: `tools/dev/run_tests -- --filter=hygiene` -> exit 0, `suites=1 tests=7 failed=0`;
  `tools/dev/run_tests -- --filter=track_generation` -> exit 0, `suites=4 tests=34 failed=0`
  (test_course_assembly 411 ms, test_phase03_course 285 ms, test_segment_registry 63 ms,
  test_segment_safe_options 764 ms).
- **No whole default run in session 4.** The last whole run is the one of session 3 (60812 ms, failed=1, before
  the hygiene fixes and with one of the four suites). **The rule of 60 s is not met and nothing was cut.**
- **No architecture file, no document and no file of scripts/ was changed in session 4.** The architecture
  suite still passes only because `track_generation` is not yet in `SIMULATION_ORDER`; ARCH 4.29, TD-060, the
  guide, the KI entries, the status row and SEGMENTS.md do not exist yet. COMMANDS.md has sections 1 to 3.

- `tools/dev/import` was not run after the three new scripts of session 4: test_course_assembly.gd,
  test_phase03_course.gd and tests/race/case_times.gd have no `.uid` file yet. Run `tools/dev/import` first in
  the next session and list the new `.uid` files with the changed files.

### AFTER THE PARTIAL RETURN OF SESSION 4 (the supervisor sent a periodic checkpoint and "continue")
- Work goes on in the same session with "EXACT NEXT ACTION" below: `tools/dev/import`, then step 2 (the
  architecture changes). Each finished unit is recorded here under "Done after the partial return".

### Done after the partial return
- (nothing yet)

### Facts for the architecture step (read in session 4; do not look up again)
- tests/architecture/test_layer_rules.gd: line 74 `const SIMULATION_ORDER: PackedStringArray = ["core",
  "movement", "flow", "race"]` (append `"track_generation"`); lines 41 to 71 `KNOWN_SIMULATION_SCRIPTS`, a list
  of `"res://scripts/<folder>/<file>.gd"` (append the nine scripts of scripts/track_generation); the test
  `test_no_simulation_folder_refers_to_a_later_one` (line 122) asks `Scan.order_findings(ROOT,
  SIMULATION_ORDER)`; `test_no_simulation_script_breaks_r1_or_r2` (line 108) scans every S folder of `LAYERS`
  already, so scripts/track_generation is under R1 and R2 today.
- tests/architecture/test_architecture_scan.gd line 139,
  `test_the_flow_layer_is_scanned_as_simulation_and_r12_finds_a_later_folder`: the pattern for the new fixture
  test. Its tree is tests/architecture/fixtures/flow_layer/scripts/{core/core_type.gd, movement/
  motion_thing.gd, flow/flow_thing.gd, race/race_thing.gd, ui/hud_panel.gd, networking/net_session.gd}; the
  texts of a finding are `"scripts/core/core_type.gd:5 R12: names FlowThing, declared in
  scripts/flow/flow_thing.gd"` and `"<path>:8 R12: names a path under scripts/race (after flow)"`. New: a tree
  `fixtures/track_layer/scripts/{race/race_thing.gd, track_generation/track_thing.gd}` in which the race script
  names `TrackThing` (one R12 finding) and the track script names `RaceThing` (none), with the order `["core",
  "movement", "flow", "race", "track_generation"]`. Check first how the fixture folder is kept out of the
  class cache (a `.gdignore`), and give the fixture classes names that no real script has.

### EXACT NEXT ACTION
1. DONE (hygiene and the four suites pass).
2. Step 3 of the list below (architecture: `SIMULATION_ORDER`, `KNOWN_SIMULATION_SCRIPTS`, the R12 fixture in
   test_architecture_scan.gd, `IMPLEMENTED` + ARCH 4.29 with one `gdscript` block per class). Run
   `tools/dev/run_tests -- --filter=architecture`.
3. Step 4 (time): one whole `tools/dev/run_tests` first to see `run_msec` and failed=0, then cut inside
   tests/race and tests/flow with tests/race/case_times.gd (candidates in "TIME: the open problem" above).
   The new suites cost about 1.5 s in a whole run (safe options 0.76 s, assembly about 0.2 s, course about
   0.25 s, registry 0.06 s); if needed, cheapen them first: the alone repeat of the assembly suite (16
   `to_bytes`), the tour and the four drop runs of the course suite.
4. Steps 5 and 6 (documents, evidence COMMANDS.md section 3 for session 4 and SEGMENTS.md, final import and
   whole run). Then return `complete`, or by rule 11 `blocked`/`deferrable` only if everything else is
   finished, failed=0 and the 60 s target alone is missed after a genuine attempt.

## SESSION 5 (this section is the truth; it is newer than everything above)
### Found on disk at the start (done after the partial return of session 4, never recorded)
- tests/architecture/test_layer_rules.gd: `SIMULATION_ORDER` ends with `"track_generation"`, the nine scripts are
  in `KNOWN_SIMULATION_SCRIPTS`. tests/architecture/test_architecture_scan.gd: the new test
  `test_the_track_generation_layer_is_scanned_as_simulation_and_stands_after_race` with the fixture tree
  tests/architecture/fixtures/track_layer/scripts/{race/race_thing.gd, track_generation/track_thing.gd}.
- Verified in session 5: `tools/dev/import` -> exit 0; `tools/dev/run_tests -- --filter=architecture` -> exit 0,
  `suites=3 tests=33 failed=0` (scan 15 tests, interface document 6, layer rules 12).
- Still open of the architecture step: `IMPLEMENTED` in tests/architecture/test_interface_document.gd + ARCH
  section 4.29 (nine blocks). Then time, documents, evidence (see the log below).

### Log of session 5
- Whole default run at the start (all four new suites + the architecture changes, nothing cut):
  `tools/dev/run_tests` -> exit 0, `suites=139 tests=1018 failed=0`, **`run_msec=61430`** (over the rule by
  1.43 s). New suites in that run: assembly 188 ms, course 231, registry 16, safe options 740; layer rules 962,
  hygiene 3892 (out of scope; it grows with every script line). Time work started with
  tests/race/case_times.gd on the slow suites of tests/race.

### STATE AT THE 68 % CONTEXT CHECKPOINT OF SESSION 5 (the truth)
- **No file but this handover was changed in session 5 so far.** Nothing is cut yet: the default run stands at
  61430 ms, `failed=0`. Not yet written into COMMANDS.md: section 4 for session 5 (the import, the architecture
  filter `suites=3 tests=33 failed=0`, the whole run above with its `TESTS_SLOWEST` lines: recorded_scripts
  5690, no_tunnelling 4250, hygiene 3892, recovery 2274, race_progress 2203, race_simulation 2163, determinism
  1754, and the per-test times below).
- Per-test times measured with `tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=<path>`
  (all exit 0, `failed=0`):
  - tests/race/test_recorded_scripts.gd: clean at 60 1361 ms, clean at 120 2644 ms, 18 m/s 257 ms, recovery
    scripts 1356 ms, checker refusals 93 ms (the second-run test 3416 ms is a long test).
  - tests/race/test_race_progress.gd (2123 ms): ranking by stage and progress at every tick 599 ms, ranking
    with scripted racers 1138 ms, two racers with equal progress 187 ms, beyond a checkpoint 148 ms.
  - tests/race/test_race_simulation.gd: change of the set-up 408 ms, race without input 338 ms, four racers
    overlap 784 ms, own speed 179 ms, finished racer 116 ms (two long tests 1630 and 1073 ms).
  - tests/race/test_course_safe_options.gd: 558 + 490 ms (the two speeds). tests/race/test_race_determinism.gd:
    436 + 855 + 225 + 231 ms (the long test 1251 ms). tests/architecture/test_layer_rules.gd 939 ms (R1/R2 260,
    tools layer 415; the scan is already cached). tests/flow/test_trick_landing.gd 1033 ms spread over 17 tests.
- The per-suite counts of a whole run (steps, copies, set-ups, hashes) are in
  development/autonomy/evidence/03-slipstream/whole_run_probe.txt (do not measure again): of one run the steps
  cost 15.6 s, `copy_state_to` 2.45 s (test_race_progress 16558 copies 0.59 s, test_race_simulation 0.33 s,
  test_route_progress 0.21 s, test_trick_landing 0.18 s), `CleanFinishChecker.observe` 1.87 s, set-ups 1.42 s.
- **The cuts decided (none started), in this order, each exact (same results, every proof kept):**
  1. tests/race/recording_pilot.gd: `_next_in_lane` and `_is_free` scan every proxy from index 0 in every tick
     (the pilot costs about 13 us of the 22 us of a safe-option tick). Add a list of the prefix maxima of
     `_ends` (`_ends_so_far`, built in `_init` after the sort); start both scans at
     `_ends_so_far.bsearch(behind, false)` (every index before it has `_ends <= behind`), and end the scan of
     `_is_free` at the first `_starts[index] >= front` (the lists are sorted by start). tests/benchmark/
     lane_keeping_pilot.gd extends the pilot and calls `super._is_free` only: compatible. Expected: 0.4 to 0.5 s
     of test_course_safe_options (1080 ms), 0.15 s of test_segment_safe_options (740 ms), a little of the
     camera suites. Proof of equality: `tools/dev/run_tests -- --long --filter=test_skilled_vs_safe` (its long
     test `test_the_pilot_presses_the_committed_scripts` plays the pilot against the committed scripts).
  2. The two ranking tests of tests/race/test_race_progress.gd copy the whole state of four racers in every
     tick (36 us) and read the ranking, the phase and the progress fields alone: a new
     `RaceSimulation.copy_progress_to(target: RaceState)` (tick, phase, ranking, and
     `RacerState.copy_progress_from` per racer; with `RaceState.copy_progress_from`) saves about 0.4 s there;
     needs its lines in the ARCH blocks of `RaceSimulation` and `RaceState` (test_interface_document.gd) and a
     small test of its own in tests/race/test_race_simulation.gd.
  3. `Kit.run_race` of tests/race/race_kit.gd: one `get_tick()` per tick, the two event statements only for a
     tick with events (about 0.2 s over the suites that play scripts).
  4. Only if still needed: `CleanFinishChecker` keeps the snapshot bytes of its samples and hashes them when
     `get_hashes()` or `summary()` asks (about 0.28 s; 2724 hashes in test_recorded_scripts); one build of the
     proxies per set-up (about 0.3 s; `RaceCourse.problems` and `RaceSimulation.setup` each build them).
  5. Considered and NOT decided: stepping the ten clean scripts of a rate on `WorkerThreadPool` threads in
     tests/race/race_kit.gd (set-ups and checks on the main thread, the loops on the pool; scripts/core,
     movement, flow and race hold no `static var`): about 3 s, but new to this test tree; use only if 1 to 4
     leave no margin, and say so in the evidence.
  Expected from 1 to 3: about 1.2 to 1.5 s (about 60.0 s: no margin); with 4 about 59.4 s.
- If the target is missed after these: rule 11 (`blocked`, kind `deferrable`) with the measured values, only
  when everything else is finished and `failed=0`; record the gap in docs/KNOWN_ISSUES.md (KI-066 is the open
  entry for the test time) and in the evidence.
- tests/race/setup_cost.gd is unused by any suite: list it (and its `.uid`) in `delete_files` unless section 4
  of COMMANDS.md uses its numbers (section 2.4 already holds them: delete it).

### END OF SESSION 5 (returned `partial` on the supervisor's wrap-up at 77 % context; THIS IS THE TRUTH)
Three test files were changed for the time, nothing else (no file of scripts/, resources/ or docs/):
- tests/race/recording_pilot.gd (cut 1, DONE): `_ends_so_far` + `_first_reaching(behind)`; `_next_in_lane` and
  `_is_free` start there, `_is_free` ends at the first start at or beyond the front. Measured with
  case_times on tests/race/test_course_safe_options.gd: 1050 ms before, 934 ms after (less than expected: the
  scans were about 2.4 us of a tick, not 8). `tools/dev/run_tests -- --filter=safe_options` after it -> exit
  0, `suites=2 tests=8 failed=0`. **Not yet run:** the long test that plays the pilot against the committed
  scripts (`tools/dev/run_tests -- --long --filter=test_skilled_vs_safe`): run it, it is the proof of equality.
- tests/race/race_kit.gd (cut 5, the worker threads, DONE and it works): new `prepare(recording, rate)`,
  `play_all(recordings, rate)`, `run_side_by_side(job, count)` (`WorkerThreadPool.add_group_task` +
  `wait_for_group_task_completion`), `_play_prepared(index, races)`; `play` is `prepare` + `_play_prepared`
  and returns what it returned (plus `players`). Set-ups and checks stay on the calling thread; only the
  stepping loops run on the pool.
- tests/race/test_recorded_scripts.gd: `check_clean_scripts` plays its scripts with `Kit.play_all` (the engine
  errors of the batch count against each script); the recovery test is `prepare_recovery_run` (main thread),
  `static step_recovery_run(index, runs)` (the job) and `check_recovery_run(run)` (the same checks as before).
- Measured with case_times on tests/race/test_recorded_scripts.gd (exit 0, `tests=11 failed=0`, every pinned
  hash holds): clean at 60: 1361 -> 703 ms; clean at 120: 2644 -> 1327 ms; recovery scripts: 1356 -> 666 ms
  (about 1.9 times faster, not 4: the machine gives about two threads of work). The default-run tests of the
  suite: about 5.69 s -> about 3.08 s. **Expected whole run: about 58.7 s (61430 - 2600 - 170).**
- `tools/dev/run_tests -- --filter=hygiene` after all three edits -> exit 0, `tests=7 failed=0`.
- **NOT yet run after these edits:** `tools/dev/import`, `-- --filter=tests/race/`, `-- --filter=tests/flow/`
  (tests/flow/guard_recovery_kit.gd line 244 calls `Kit.play`), the whole `tools/dev/run_tests`, the long run.
  Run the whole default run at least three times: the threads are new to this test tree, and a pinned hash
  that fails in one of them would show a shared object (none is known: scripts/core, movement, flow and race
  hold no `static var`).
- Reserve, if more room is wanted (each about 0.4 s, same means): tests/race/test_race_determinism.gd (`run_of`:
  split `run_race` into set-up, a static stepping job and the end, and make the runs of both rates at the
  first call side by side; `events_text` must become static); tests/flow/test_skilled_vs_safe.gd (`first_run`:
  `Compare.play` of tests/flow/skill_comparison_kit.gd mixes set-up and loop and would have to be split, since
  a set-up copies the master data of the kit and belongs on the main thread). Cuts 2 to 4 of the list above
  (progress copy, loop of `run_race`, lazy hashes) are NOT needed if the whole run confirms about 58.7 s.
- COMMANDS.md section 4 (4.1 to 4.6) is WRITTEN: it holds the runs of session 5 up to the hygiene filter after
  the cuts. Session 6 adds section 5 (the import, the filters, the long filter, the whole runs after the cuts).
- The testing guide (docs/TESTING_GUIDE.md) is outside the write scope: describe `run_side_by_side` in the
  kit (done, comment), in TD-060 or a paragraph of DEVELOPMENT_STATUS, in KI-066, and propose a follow-up task
  that adds it to section 9 of the guide.

### EXACT NEXT ACTION (session 6)
1. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/race/`; `-- --filter=tests/flow/`; the long
   filter of the pilot; then the whole `tools/dev/run_tests` three times; write COMMANDS.md section 5
   (`run_msec` before: 59474 at HEAD and 61430 with the task and nothing cut; after: the three runs).
2. (was: cuts 2 and 3) only if the whole runs leave less than about 1 s of room: the reserve above.
3. Architecture: `IMPLEMENTED` of tests/architecture/test_interface_document.gd (line 14) + ARCH section 4.29
   with one `gdscript` block per class of scripts/track_generation (nine: every public declaration, the mark
   "Implemented by task `03-segment-templates`"); `tools/dev/run_tests -- --filter=architecture`.
4. Documents: docs/TRACK_SEGMENT_GUIDE.md (each template, the data fields, the id scheme, the authoring
   rules), TD-060 in docs/TECHNICAL_PLAN.md (layer order after race; `min_reaction_seconds` 1.0, floor 0.5; the
   drop as a launch deck; ids; `scene_path` a String), ARCH (1.2 row, 2.2 row, 3.1 R12, 3.3, 5 row), KI entries
   (KI-050 note; KI-066 time; new from KI-077), DEVELOPMENT_STATUS row, evidence SEGMENTS.md and COMMANDS.md
   section 4.
5. Final `tools/dev/import`, `tools/dev/run_tests -- --filter=hygiene`, whole `tools/dev/run_tests`.

## SESSION 7 (this section is the truth; it is newer than everything else in this file)
### Verified by commands at the start of session 7 (the tree as session 6 left it)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests -- --filter=hygiene` -> exit 0, `suites=1 tests=7 failed=0`.
- `tools/dev/run_tests` (whole default run 3 after the cuts) -> exit 0, `suites=139 tests=1018 failed=0`,
  **`run_msec=59047`** (runs 1 and 2: 58911, 58614). `TESTS_HELD files=84 changed=0`.
- Written into COMMANDS.md: the three results at the end of section 5.7 and the last row of the table of 5.6.
### Log of session 7 (newest last)
- After the commands: a last check of the deliverables against the five acceptance criteria, by reading
  (plan section 4.6 and 03 "Segment data and assembly" against `track_segment_definition.gd`, `segment_track.gd`,
  `track_assembler.gd`, the guide, `test_segment_safe_options.gd` and `segment_kit.gd`). **No defect found; no
  script, test or data file was changed in session 7.**
- Documents changed after the whole run (no suite reads them: a search of tests/ for the two file names finds
  two comments only, so nothing was run again): one sentence in the KI-066 row of docs/KNOWN_ISSUES.md and one in
  the row of this task in docs/DEVELOPMENT_STATUS.md (the third run, 59047 ms, with the pointer to COMMANDS.md
  section 5.7); COMMANDS.md section 5.7 (the three commands, the note on the documents, the note that
  tests/race/setup_cost.gd is handed back for deletion) and the last row of the table of 5.6.
- **RESULT: returned `complete` in session 7.** `delete_files`: tests/race/setup_cost.gd and
  tests/race/setup_cost.gd.uid (tests/race/setup_cost_probe.gd of task 02-skill-gate-suites is another, older
  file and stays). Proposed follow-ups: (1) describe `run_side_by_side` of tests/race/race_kit.gd in
  docs/TESTING_GUIDE.md section 9 (KI-077 item 7; outside this scope); (2) more room in the default run before
  the suites of 03-traversal-validation arrive (the room is 1.0 to 1.4 s; the reserve of "END OF SESSION 5":
  tests/race/test_race_determinism.gd and tests/flow/test_skilled_vs_safe.gd side by side, about 0.4 s each).
- If the supervisor's own run or a review sends the task back: nothing is half done. Start from the finding;
  the state above is the whole truth.

## SESSION 6 (older than the section above)
### Verified by commands at the start of session 6 (step 1 of the list above is DONE)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests -- --filter=tests/race/` -> exit 0, `suites=18 tests=148 failed=0`, `run_msec=21641`
  (test_recorded_scripts 3242 ms, was 5712; test_course_safe_options 984 ms, was 1088).
- `tools/dev/run_tests -- --filter=tests/flow/` -> exit 0, `suites=22 tests=110 failed=0`, `run_msec=17253`.
- `tools/dev/run_tests -- --long --filter=test_skilled_vs_safe` -> exit 0, `suites=1 tests=7 failed=0`,
  `TESTS_LONG held_back=0 included=2` (the pilot plays the committed scripts: cut 1 is exact).
- Whole default run 1 after the cuts: `tools/dev/run_tests` -> exit 0, `suites=139 tests=1018 failed=0`,
  **`run_msec=58911`** (61430 before the cuts; 59474 at HEAD). Slowest: no_tunnelling 4356, hygiene 3957,
  recorded_scripts 3285, recovery 2333, race_progress 2224, race_simulation 2210, determinism 1753.
### Log of session 6 (newest last)
- DONE architecture step: `IMPLEMENTED` of tests/architecture/test_interface_document.gd holds the nine classes;
  docs/ARCHITECTURE.md has section 4.29 (nine `gdscript` blocks), the rows of 1.2 (`scripts/track_generation`,
  `resources/maps`), 2.2 (TrackGenerator / Registry), R12 (order ... `race`, then `track_generation`), 3.3 (the
  R4 paragraph + "The order inside S"), the paragraph and the row "Track generation" of section 5.
  `tools/dev/run_tests -- --filter=architecture` -> exit 0, `suites=3 tests=33 failed=0`.
- DONE TD-060 in docs/TECHNICAL_PLAN.md (after TD-059, before "## 3."): twelve items (layer order after race,
  tracks, registry, ids, neighbours, the drop as a launch deck, rule I4 with `min_reaction_seconds` 1.0 s and
  its reason, assembly, alone, the major blocker, the table and writer, the worker threads of the race kit).
- DONE docs/TRACK_SEGMENT_GUIDE.md (twelve sections: 1 overview, 2 fields, 3 tracks/connectors/previews, 4 the
  eight templates, 5 registry, 6 list to course, 7 ids, 8 the Phase 03 course, 9 authoring rules, 10 changing a
  template, 11 tests, 12 open). Its rules 10 to 15 say which check enforces each and mark conventions.
- DONE evidence SEGMENTS.md (writer output of session 6, the eight templates, the course, criteria and proof).
- Commands of session 6 after the documents (all exit 0):
  `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> the same 18 lines as in
  session 3, course fingerprint `093c39b7f605f596`, `SEGMENTS_SUMMARY segments=8 failures=0`;
  `tools/dev/run_tests -- --filter=track_generation` -> `suites=5 tests=35 failed=0` (the filter now also takes
  one test of test_architecture_scan.gd whose name holds "track_generation"; assembly 414 ms, course 297,
  registry 64, safe options 773).

### END OF SESSION 6 (returned `partial` on the supervisor's wrap-up at 76 % context; THIS IS THE TRUTH)
- **Every deliverable is written and every check that was run is green.** Nothing under scripts/, resources/ or
  tests/ is open. The last commands of the session: `tools/dev/import` after the last document edit -> exit 0,
  no error line; before it the whole default runs 58911 and 58614 ms (`suites=139 tests=1018 failed=0`), the
  architecture filter (`suites=3 tests=33 failed=0`), the filter `track_generation` (`suites=5 tests=35
  failed=0`) and the long filter of tests/race (`suites=18 tests=152 failed=0`).
- **NOT run after the last document edits** (docs/KNOWN_ISSUES.md, docs/DEVELOPMENT_STATUS.md, COMMANDS.md,
  SEGMENTS.md, this file; no script, test or data file among them): the hygiene filter and a whole default run.
- **EXACT NEXT ACTION (session 7; about three commands and one small edit, no reading needed beyond this
  section):**
  1. `tools/dev/import` (expect exit 0).
  2. `tools/dev/run_tests -- --filter=hygiene` (expect `suites=1 tests=7 failed=0`).
  3. `tools/dev/run_tests` (expect `suites=139 tests=1018 failed=0`, `run_msec` about 58600 to 59000; its
     output is about 330 lines: only the last 16 lines matter).
  4. Append the three results below the last line of section 5.7 of
     development/autonomy/evidence/03-segment-templates/COMMANDS.md (the table of its section 5.6 points there).
     If `run_msec` of step 3 is under 60000 and `failed=0`: return `complete`. Optional one-line touch: TD-060
     item 12 says "about 58.9 s" and KI-066 / the status row give "58911 and 58614": they stay true.
     If step 3 is at or over 60000 ms: run it once more (runs of one tree differ by 0.5 to 0.9 s); if it stays
     over, use the reserve of "END OF SESSION 5" (tests/race/test_race_determinism.gd side by side) and measure
     again.
  5. Structured output at completion: `delete_files` = tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid
     (a probe that no suite uses; its numbers are in COMMANDS.md section 2.4); keep tests/race/case_times.gd.
     `proposed_tasks`: one small S task "describe `run_side_by_side` of tests/race/race_kit.gd in
     docs/TESTING_GUIDE.md section 9" (KI-077 item 7; that file is outside this task's scope).
     Commit header: `feat(track): add segment templates, registry, assembler and the Phase 03 course`.
- Changed or new files of the whole task (for `changed_files`): scripts/track_generation/ (nine scripts and
  their `.uid`), resources/maps/segments/ (eight templates + registry.tres), resources/maps/shapes/
  major_blocker.tres, resources/maps/phase03_course.tres, tests/track_generation/ (segment_table.gd,
  segment_kit.gd, write_segments.gd, four suites, their `.uid`), tests/architecture/ (test_layer_rules.gd,
  test_architecture_scan.gd, test_interface_document.gd, fixtures/track_layer/), tests/race/ (race_kit.gd,
  recording_pilot.gd, test_recorded_scripts.gd, case_times.gd + `.uid`, setup_cost.gd + `.uid`),
  docs/ARCHITECTURE.md, docs/TECHNICAL_PLAN.md, docs/TRACK_SEGMENT_GUIDE.md, docs/KNOWN_ISSUES.md,
  docs/DEVELOPMENT_STATUS.md, the evidence folder (COMMANDS.md, SEGMENTS.md) and this handover.

### STATE BEFORE THE FINAL COMMANDS OF SESSION 6 (older than the section above)
- DONE since the 66 % note: docs/KNOWN_ISSUES.md (top note, KI-050, KI-066, new KI-077, section J row),
  docs/DEVELOPMENT_STATUS.md (row of the task in the Phase 03 task log), COMMANDS.md section 5 (5.1 to 5.6).
  `tools/dev/run_tests -- --long --filter=tests/race/` -> exit 0, `suites=18 tests=152 failed=0`,
  `TESTS_LONG held_back=0 included=4` (the long tests of the race suites with the changed kit).
- **Every deliverable is written.** Left: `tools/dev/import`, `tools/dev/run_tests -- --filter=hygiene`, one whole
  `tools/dev/run_tests`; write their results as section 5.7 at the end of COMMANDS.md (the table of 5.6 points
  to it) and return `complete` (or, if that whole run fails or passes 60000 ms: fix or measure again first; the
  two runs before it were 58911 and 58614 ms, `failed=0`).
- Structured output: `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid; proposed task:
  describe `run_side_by_side` in docs/TESTING_GUIDE.md section 9 (KI-077 item 7).

### STATE AT 66 % CONTEXT OF SESSION 6
- Whole default run 2 after the cuts, on the tree with ARCH 4.29, TD-060, the guide and SEGMENTS.md:
  `tools/dev/run_tests` -> exit 0, `suites=139 tests=1018 failed=0`, **`run_msec=58614`** (run 1: 58911).
  Slowest: no_tunnelling 4252, hygiene 3913, recorded_scripts 3236, recovery 2364, race_simulation 2198,
  race_progress 2141, determinism 1777. New suites: assembly 187, course 224, registry 20, safe options 751 ms.
- All code, data, tests, ARCH, TD-060, the guide and SEGMENTS.md are DONE. No file under scripts/, resources/ or
  tests/ is to be changed any more.
- **Left, documents only (the list of "STATE AT THE SUPERVISOR CHECKPOINT" below, steps 1 to 4):**
  docs/KNOWN_ISSUES.md (top note; KI-050; KI-066: insert before " The register of section I is the present one |"
  in its row of section C; new row KI-077 after the row of KI-076; row in section J), docs/DEVELOPMENT_STATUS.md
  (Phase 03 task log row), COMMANDS.md section 5, then `tools/dev/import`, `tools/dev/run_tests -- --filter=hygiene`
  and one last whole `tools/dev/run_tests` (its output is long: read only its last lines), then return
  `complete` with `delete_files` = tests/race/setup_cost.gd and its `.uid`.
- If a session ends before the documents are written: the next session writes exactly those documents and runs
  the three final commands; nothing else is open.

### STATE AT THE SUPERVISOR CHECKPOINT OF SESSION 6 (everything above it in this section is done)
- Code, data and tests are finished and green; the time rule is met in the one whole run so far (58911 ms).
- **Still to write (documents only), in this order:**
  1. docs/KNOWN_ISSUES.md: (a) a top note "_Updated by task `03-segment-templates` ..._" before "## Status
     values" (pattern: the note of `03-slipstream` above it; count becomes 6 BLOCKED, 9 UNVERIFIED, 38 OPEN, 24
     resolved: 77 entries); (b) KI-050 row of section C (line about 364): one sentence in the description (the
     Phase 03 course holds the standing major blocker "M" of R04; hit and sideways placement shown by
     `tests/track_generation/test_phase03_course.gd`; still OPEN for the recovery script and the capture) and
     the same in "What unblocks it"; (c) KI-066 row of section C (line about 373; its text is long: find its end
     with a Read of that one line): the run times of this task (59474 before; 60812 and 61430 on the way;
     58911 + the final runs after the cuts; 139 suites, 1018 tests); (d) a new row KI-077 after the row of
     KI-076 (section C, OPEN, Phase 03): what the segment task leaves open (not drawn, not played, no recorded
     script, no grind on the course, safe-option check is not the reachability checker, plan values unplayed,
     `DROP` unused, `run_side_by_side` not in docs/TESTING_GUIDE.md); (e) a row in section J after the row of
     `03-slipstream`.
  2. docs/DEVELOPMENT_STATUS.md: the row of this task in the Phase 03 task log (read the row of `03-slipstream`
     there for the pattern).
  3. Final commands: `tools/dev/import`, `tools/dev/run_tests -- --filter=hygiene`, `tools/dev/run_tests` twice
     more (three whole runs after the cuts in all), then COMMANDS.md section 5 (the commands of session 6: the
     start checks, the three whole runs, the architecture filter, the writer tool, the filter of the suites) and
     the run times into KI-066, TD-060 item 12 ("about 58.9 s": correct it if the final runs differ) and
     SEGMENTS.md section 4.
  4. Return `complete` if the final whole runs are green and under 60000 ms. `delete_files`:
     tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid (a probe that no suite uses; its numbers are in
     COMMANDS.md section 2.4). Keep tests/race/case_times.gd (the per-test timing tool, used in sections 3 and 4).
     Propose a follow-up task: describe `run_side_by_side` in docs/TESTING_GUIDE.md section 9.

## OLDER NEXT-ACTION LIST (session 3; its step 1 and step 2 are DONE, steps 3 to 6 are open)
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
