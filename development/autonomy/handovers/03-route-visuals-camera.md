# Handover: 03-route-visuals-camera (session 1; reading done, NO code changed yet)

## STATE
- Session 1 spent its context on required reading (pack MASTER/03/08/09/13, PHASE_03.md, VISUAL_REFERENCE_MAP,
  TRACK_SEGMENT_GUIDE, KNOWN_ISSUES rows KI-048/050/067/073..080) and on the code below. No file outside this
  handover was written. No command run except `git log --oneline -20` (HEAD 88965f9).
- Evidence folder not created yet (COMMANDS.md, CAPTURES.md, captures/, comparisons/ all still to do).

## CRITICAL RISKS (read first)
1. KI-080: `tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error` loads every script of
   res://scripts, res://scenes, res://tests under the 5000 ms default test limit; measured 4979-5014 ms after
   task 03-route-runs (filtered run 5140-5174 ms FAILS). tests/hygiene and tests/harness are OUTSIDE this scope.
   Any new script of this task adds compile time -> the default run may fail by time. The REV-03-route-runs
   review asked for a hygiene/harness task before the next task adds scripts; none was scheduled.
   -> Keep new scripts few and small; measure the hygiene suite time in every full run; if it fails, report it
   (proposed task for tests/hygiene: argued limit or split load test), never edit tests/hygiene.
2. KI-066: default run 59.2-60.0 s (limit 60 s). New camera/environment suites must be cheap (reuse cached
   recordings, few frames); record run_msec before/after. Consider trimming cost inside tests/camera,
   tests/environment, tests/capture, tests/app (in scope) without weakening any proof.

## CODE FACTS LEARNED (so the next session need not re-read)
- `RaceCourse.centerline_transform(route, s)` / `to_world` / `plan_at` already map curves and branches
  (knots `centerline_s/heading_deg` on course and each `CourseRoute`); branch starts at its fork, shifted by
  `lane_center_on(from, from_lanes[0]) - lane_center_on(to, to_lanes[0])`. s<0 on a branch extrapolates along
  the fork tangent. Elevation: `CourseRoute.profile_at(elevation_s, elevation_m, s)` (route 0: course fields).
- `CourseVisuals` (scripts/environment/course_visuals.gd, 535 lines) draws ROUTE 0 ONLY: `_add_box` always
  uses route 0; `_half_width` uses course.lane_count; gates only at `course.checkpoints`/finish on route 0;
  proxies already use `proxy.route_id`; launches (ramp wedge PrismMesh + landing marks) on ramp.route_id;
  colliders (layer 2, `TierAColliders` StaticBody3D) only for gate posts/beams. Batches are MultiMeshes of
  unit boxes with per-instance transforms (`batch_boxes(batch)` for tests). Test: tests/environment/
  test_course_visuals.gd (not yet read).
- RouteGraph (scripts/race/route_graph.gd): `gates_of(route)`, `gate_on(route, stage)` (NO_GATE=INF),
  `length(route)`, `lane_count(route)`, `elevation(route, s)`, `mapped_progress`, `connector_ends(route)`.
- RouteConnector: kind FORK/MERGE/DROP, from_route/from_s/to_route/to_s, from_lanes/to_lanes, technical.
  GrindRail: id, route_id, lane (line = lane centre), start_s/end_s, height_at(s), entry_s +- tolerance.
  RailTransfer: from_rail_id/to_rail_id, at_s, window_length(cap).
- Phase 03 course: assembled, not a .tres RaceCourse: `TrackAssembler.assemble(layout, registry)` with
  resources/maps/phase03_course.tres (SegmentCourseLayout) and resources/maps/segments/registry.tres ->
  CourseAssembly (.course, .previews (BranchPreview in course coords: connector index, marker_s,
  min_reaction_seconds), .placements, .problems, is_valid()). Routes: 0 main 700 m (finish 680, gates
  138/365/580), 1 elevated 3 lanes deck 3.2 m beside main (fork 190 -> merge at 454, gate 173.85, rails 4801
  58.85-108.85 lane 1, 5801 140.85-180.85 lane 0, 5802 158.85-208.85 lane 1, transfer 5851 at 164.85),
  2 shortcut 2 lanes 64 m (fork 544 -> merge 620 of main, gate 24). Marked drop = launch ramp deck on route 0
  (R04 478-494, landing to 508); major blocker row `..M..` R04 (KI-050). NO DROP connector in the course
  (test drop coincidence on a fixture course, e.g. tests/race/route_kit.gd fixtures).
- Scripts: resources/maps/phase03_scripts/{route_safe, route_safe_cap, route_technical, route_recovery}.tres;
  pins in tests/track_generation/test_route_runs.gd (read it for finish ticks/hashes to compare rendered runs).
- Camera: FollowCameraModel (scripts/camera/follow_camera_model.gd) CUTS on any route change
  (`route_id != _route_id`, also in follow_states `placed`), camera at `_s - distance_behind` ON THE RACER'S
  ROUTE, basis = centerline basis at camera s, pitched; lateral spring follows `lateral * 0.7` in the route's
  coords. FollowCameraAvoidance: sphere cast focus->wanted, share drops at once (KI-048), release 4/s.
  Config resources/camera/follow_camera_config.tres (7.2 m, 4.5 m, 62 deg, 15.5 deg, share 0.7, rates 20/10,
  placement_lateral_speed 40, boost +1.5 / overdrive +3 deg).
- Camera tests: tests/camera/camera_kit.gd (recordings on greybox; replay with 4 sequences 1/60, 1/120,
  1/165, irregular seed 20261224; ViewFacts/MotionFacts/PathFacts/StepFacts; surface_corners/box_corners use
  ROUTE 0 only), test_stable_view.gd (V2-V5, V7 limits), test_boost_view.gd (V2/V5/V7 with FOV schedule),
  test_launch_view.gd, test_camera_avoidance.gd, test_follow_camera_model.gd.

## DESIGN PLAN (decided, not built)
1. Camera "trail": keep the last route changes (route, s, lateral shift) so the camera stands
   distance_behind along the racer's TRAVELLED path: after a fork/merge/drop the camera stays on the previous
   route until it passes the connector point; lateral spring re-based by the connector shift (no snap). Cut only
   at a placement (s backwards, sideways > placement speed, first frame, reset). Route change detection must
   use the course connectors (a route change that matches a connector = continuous). Straight single-route
   courses must give bit-identical camera output (existing pins/tests).
2. Check V7 on the F01 swing (heading up to 57.2 deg over 19 m arcs): may need a look-ahead yaw; measure first.
3. CourseVisuals: parametrize `_add_box` by route; draw every route (surface, lines, edges, elevation supports
   under decks, edges on shared ground only where needed), gates on every route (`gate_on`), fork/merge
   dividers, preview arrows (chevron shape, from assembly previews -> need a setter, e.g. `previews` field),
   rails (+ transfer cue shape), drop deck (launch already), shortcut narrow walls with colliders.
4. GameManager course seam + documented user arg (e.g. `--course=phase03`) for race screen and scripted runs.
5. F3 debug display: routes, connectors, rails, gates.

## NEXT ACTION (exact)
1. Create evidence/COMMANDS.md; run `tools/dev/import` and `tools/dev/run_tests` once for the baseline
   (record run_msec and the hygiene suite time).
2. Read (only what is needed): scripts/app/game_manager.gd, race_screen.gd, scripted_race_runs.gd,
   user_args.gd; scripts/debug/collision_display.gd; scripts/camera/offscreen_indicators.gd;
   tests/environment/test_course_visuals.gd; scripts/track_generation/course_assembly.gd (previews).
3. Build in this order, testing each: camera trail (model + tests) -> CourseVisuals multi-route -> course seam
   -> debug display -> captures (tools/dev/capture) -> docs (ARCH, TD entry next free number, KI updates).
