# Handover: 03-segment-templates

## Goal
`scripts/track_generation` (layer S, after `scripts/race`): `TrackSegmentDefinition`, a segment registry, an
assembler (ordered segment ids -> multi-route `RaceCourse` of task 03-route-graph, stable ids from segment
position and local id), the eight templates of docs/plans/PHASE_03.md section 4.6 as data under
resources/maps/segments/, the fixed Phase 03 course, docs/TRACK_SEGMENT_GUIDE.md, TD entry (layer order,
`min_reaction_seconds`), the architecture scan. Evidence: development/autonomy/evidence/03-segment-templates/
(COMMANDS.md, SEGMENTS.md).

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

## EXACT NEXT ACTION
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
