# Handover: 03-route-visuals-camera (end of session 4; camera model + multi-route drawing DONE; rest open)

## DONE (on disk, verified)
- `scripts/camera/follow_camera_model.gd` (sessions 2-3): trail across connectors (no cut at fork/merge/drop,
  cut at a placement); height at the racer with rigid support, `_rebase`, rail goal in the air
  (`_rail_below`, RAIL_LEAD_M 6); curved courses: heading = chord to the centreline LOOK_AHEAD_M 25 ahead
  (LOOK_SHARE 1.0), placement behind the racer along it. Straight courses unchanged. Constants live in the
  model, not in FollowCameraConfig (tests/data/test_camera_defaults.gd is out of scope) -> TD note + KI.
- `tests/camera/test_route_camera.gd` (6 tests, ~65 ms).
- Session 4: room in the default run: `LONG_TESTS` in tests/capture/test_race_capture.gd and
  tests/capture/test_camera_capture.gd (their whole-race fixture tests; comments say where the default run
  still shows the statement).
- Session 4: `scripts/environment/route_pieces.gd` (class RoutePieces, pure data): pieces
  (PackedFloat64Array of 10: ROUTE,S0,S1,LATERAL0,LATERAL1,BOTTOM0,TOP0,BOTTOM1,TOP1,SOLID) per batch for
  courses with branches/knots/elevation/rails (`applies_to`): surface with holes, lane lines, edges (walls
  1.2 m on branches of <= 2 lanes: the shortcut), gates on every route (branch gates from `gate_s`, finish
  if its stage >= checkpoints.size()), supports (every 8 m where surface y >= 1 m, down to -0.3 m), dividers
  (15 m along the branch edge on the side where parent lanes go on; none on narrow branches), drop lips,
  rails (bar top = rail height profile; posts every 4 m), transfer cues (2 ties + surface marking over the
  window), preview arrows (`arrows()`, side from static `branch_side`). `corners()` = to_world of 8
  corners (bit0 s1, bit1 lateral1, bit2 top); `cuts()` ends pieces at every heading/elevation knot, <= 2 m
  where the heading turns, <= 20 m straight.
- Session 4: `scripts/environment/course_visuals.gd`: `build(course, simulation, previews = [])`; pieces
  path = one ArrayMesh per batch (36 vertices per piece, static `append_piece_triangles`: each face wound
  CLOCKWISE seen from outside = ASSUMED Godot front face; **verify on the first rendered capture**; if faces
  look missing/dark, swap the two orders in `append_piece_triangles` and `_arrow_mesh`), ConvexPolygonShape3D
  per SOLID piece in `TierAColliders` (gates, walls, supports, elevated deck surface), arrows `preview_<i>_<lane>`
  (`arrow_outline`: stay 9 points one head; branch 12 points two heads, turned ARROW_TURN_DEG 30 toward the
  branch). Accessors: `route_pieces()`, `piece_node(batch)`, `arrow_node(preview, lane)`, `arrow_count()`,
  `collider_points()`; `collider_boxes()` covers convex colliders. Greybox path unchanged.
- Session 4: `tests/environment/test_route_visuals.gd` (3 tests, 982 ms in the whole run): coverage and data of
  every piece on every route, gates, supports, rails, transfer cues, dividers, arrows; every mesh vertex =
  a corner computed in the suite; one collider per solid piece on layer 2; arrows at their marker with the
  turn; proxies vs their boxes on every route; ramp wedges; both sides of every fork/merge (Phase 03 course)
  and of a drop (`_drop_course`, data only) coincide within COINCIDE_M 0.001 m.
- Last whole run (COMMANDS.md row 27): `tools/dev/run_tests` exit 0, suites=148 tests=1056 failed=0,
  **run_msec=58626**, TESTS_LONG held_back=23, hygiene 4762 ms. `tools/dev/import` exit 0 (row 22).

## NEXT ACTION (exact, session 5)
0. `tools/dev/import`; `tools/dev/run_tests` (record); `tools/dev/run_tests -- --long` once (the two moved
   capture tests; keep output in evidence). Margin is ~1.4 s: every new default-run check must be cheap.
1. Course seam: `scripts/app/app_context.gd` add `branch_previews: Array[BranchPreview]`;
   `scripts/app/game_manager.gd` arg `--course=phase03` (known names; default greybox) that assembles
   `TrackAssembler.assemble(load("res://resources/maps/phase03_course.tres") as SegmentCourseLayout,
   load("res://resources/maps/segments/registry.tres") as SegmentRegistry)` (check REGISTRY_PATH in
   tests/track_generation/segment_table.gd), SHELL_FAILED if not `is_valid()`; `scripts/app/race_screen.gd`
   passes `context.branch_previews` to `_visuals.build`; `scripts/app/scripted_race_runs.gd` script folder and
   names by course (phase03: res://resources/maps/phase03_scripts/ route_safe, route_technical; MAX_RUNS 2);
   tests/app (cheap: shell with --course=phase03 builds the context and the screen; refuses an unknown course).
2. F3 route display in scripts/debug/collision_display.gd (lines: route edges/centrelines, connectors, rails,
   gates of every route) + tests/debug check.
3. Offscreen indicators: test that `RaceScreen._show_markers` places rivals on other routes/heights at
   `to_world(route, s, lateral, height + 1)` (tests/app).
4. tests/camera/test_route_view.gd (V1-V7 on S-curve 544-630, forks 190/544, merges 454/620, drop 478-530,
   rails route 1 55-210; 12 m/s route_technical + route_safe, 18 m/s route_safe_cap; four frame sequences
   via tests/camera/camera_kit.gd; V2/V5/V7 with boost and Overdrive fov; no cut at route changes, cut at a
   placement) -> mostly `LONG_TESTS`, a cheap default subset.
5. Capture fixture for the Phase 03 course (scripts/capture + scenes/capture): shots split, elevated branch,
   grind, transfer, drop, S-curve, shortcut, KI-050 placement (route_safe without the press that avoids the
   major blocker M, main lane 2 ~469.5), label "temporary greybox"; `tools/dev/capture` at 1920x1080,
   1280x720, 2560x1080; comparison sheets vs pitch page 8 and 01_player_perspective.png; CAPTURES.md;
   rendered scripted runs (phase03 safe/technical = headless pins; greybox ten = tick 3794).
6. Docs: TD entry (next free number; check docs/TECHNICAL_PLAN.md; the code comments say TD-063: fix the
   number if it is taken), KI-048/050/067/074/077/080, ARCHITECTURE, DEVELOPMENT_STATUS, README command,
   docs/TESTING_GUIDE.md is OUT of scope (the LONG_TESTS list there is not updated: note in KI/handover).

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620. Swings 75-135,
  190-216, 428-454. Main elevation: up 414-426 to 3.2, deck to 478, down to 0 at 494 (R04 ramp lanes 1-3),
  landing 494-508. Route 1: 3 lanes 261.69 m, fork main 190 lanes 2-4 -> 0-2, climbs to 3.2, merge -> main
  454. Route 2: 2 lanes 64 m, fork main 544 lanes 0-1, merge main 620. Rails route 1 (0.8 m): 4801 lane 1
  58.85-108.85; 5801 lane 0 140.85-180.85; 5802 lane 1 158.85-208.85; transfer 164.85. Previews main 158,
  512. Major blocker M main lane 2 469.5-470.5. No DROP connector on this course.
- Pins: route_safe 60 Hz 3594 hash 2065c226dd4e67a6; route_technical 3386 hash 7b220ce95c8d8d35. Greybox ten
  rendered finishes tick 3794.
- Tools: Bash allows only single wrapper commands (no grep/pipes); a new class_name needs `tools/dev/import`;
  hygiene: 100 columns (tab = 4), its load test near 5000 ms (KI-080).
