# Handover: 03-route-visuals-camera (end of session 5; seam, F3 route display, offscreen DONE; view suite, captures, docs open)

## DONE IN SESSION 5 (on disk, verified by the commands in COMMANDS.md rows 28-40)
- Course seam: `--course=greybox|phase03` in scripts/app/game_manager.gd (`COURSE_NAMES`,
  `COURSE_PHASE03 = ScriptedRaceRuns.PHASE03_COURSE_NAME`, `PHASE03_LAYOUT_PATH`, `SEGMENT_REGISTRY_PATH`,
  `_assemble_phase03` -> context.course + context.branch_previews; refuses `--course needs one of greybox,
  phase03, got "x"`; run limit per course `ScriptedRaceRuns.run_limit`: greybox 10, phase03 2).
  scripts/app/app_context.gd: `course_name`, `branch_previews`. race_screen passes previews to `build`.
  scripts/app/scripted_race_runs.gd: `script_paths(course_name)`, `PHASE03_SCRIPTS` [route_safe,
  route_technical], inner class `RouteWays` (fork ticks with positive way are not stalls, reading of
  tests/track_generation/route_run_kit.gd), static `way_of`, line key `fork_ticks`.
- Offscreen indicators: `RaceScreen.marker_place(course, before, now, weight)` (same arithmetic as
  before), `get_marker_places()`.
- F3 route display: scripts/debug/route_lines.gd (class `RouteLines`: kinds route, edge, connector, rail,
  gate; STEP_M 2, LIFT_M 0.05), scripts/debug/collision_display.gd (node `RouteLines`, `route_lines(kind)`,
  `route_vertex_count()`).
- Speed: `RoutePieces.corners(course, piece, known = {})` (2 frames per piece, cache shared in
  `CourseVisuals._commit_pieces`): Phase 03 `CourseVisuals.build` 141-192 ms -> 50-57 ms.
- Tests: tests/app/test_game_manager.gd (refusals; phase03 context/screen/arrows + rival on route 1 at
  heights 0 and 1.5 + across-connector rule), tests/app/test_scripted_race_runs.gd (`fork_ticks` key; script
  lists; LONG_TESTS `test_the_phase03_course_plays_its_two_route_scripts_as_their_headless_runs`: passed
  in row 30 with the pins 3594 / 2065c226dd4e67a6 / 3e1bee605094b788 and 3386 / 7b220ce95c8d8d35 /
  0d90838da1b35d2a), tests/debug/test_collision_display.gd
  (`test_the_route_display_draws_every_route_connector_rail_and_gate_of_a_course`).
- Whole run row 41: exit 1 ONLY for one comment line of 101 columns in tests/app/test_game_manager.gd
  (re-wrapped after; row 42 hygiene filter exit 0); passed=1057 of 1058, run_msec=59085, held_back=24.
  The whole default run on the final tree was NOT run in session 5.

## NEXT ACTION (exact, session 6)
1. `tools/dev/import`; `tools/dev/run_tests` (record as row 41/42; must be exit 0, failed=0, run_msec < 60000;
   margin is small: ~0.7 s).
2. tests/camera/test_route_view.gd + own kit tests/camera/route_view_kit.gd (camera_kit `_measure_view`
   is route-0 only): record phase03 scripts route_technical and route_safe (12 m/s), route_safe_cap
   (18 m/s) via tests/track_generation/route_run_kit.gd (`load_recording`, `setup_for(recording, 60)`),
   states per tick; windows: S-curve main 544-630, forks 190/544, merges 454/620, R04 drop main 478-530,
   rails route 1 55-210; four frame sequences (camera_kit `next_interval`, `_replay` arithmetic);
   V2 band (x 0.35-0.65, y 0.55-0.85 on the ground; rails in band), V5 racer inside + no cut at route
   changes, V7 surface 10-80 m ahead route-aware (evidence view_probe.gd `_surface_ahead`), V2/V5/V7 with
   boost and Overdrive fov (FollowCameraModel.follow_states offsets, as camera_kit feedback replay);
   placement cut still happens (test_route_camera.gd has one). Mostly LONG_TESTS; keep a cheap default
   subset (the default run has < 1 s of room).
3. Capture fixture (scripts/capture + scenes/capture) for phase03 shots (split, elevated branch, grind,
   transfer, drop, S-curve, shortcut, KI-050 placement) labelled "temporary greybox"; `tools/dev/capture`
   at 1920x1080, 1280x720, 2560x1080; verify face winding on the first capture; comparison sheets vs pitch
   page 8 and 01_player_perspective.png; CAPTURES.md; rendered scripted runs `--course=phase03
   --script-runs=2 --out=...` and greybox ten (tick 3794), with evidence.
4. Docs: TD (next free number in docs/TECHNICAL_PLAN.md; code comments say TD-063), KI-048/050/067/074/
   077/080 (+ note: TESTING_GUIDE LONG_TESTS list not updated, out of scope), ARCHITECTURE,
   DEVELOPMENT_STATUS, README command (`tools/dev/godot -- --course=phase03`).

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620. Swings 75-135,
  190-216, 428-454. Main elevation: up 414-426 to 3.2, deck to 478, down to 0 at 494 (R04 ramp lanes 1-3),
  landing 494-508. Route 1: 3 lanes 261.69 m, fork main 190 lanes 2-4 -> 0-2, climbs to 3.2, merge -> main
  454. Route 2: 2 lanes 64 m, fork main 544 lanes 0-1, merge main 620. Rails route 1 (0.8 m): 4801 lane 1
  58.85-108.85; 5801 lane 0 140.85-180.85; 5802 lane 1 158.85-208.85; transfer 164.85. Previews main 158,
  512. Major blocker M main lane 2 469.5-470.5. No DROP connector. 1200 pieces, 136 solid.
- After a restore (RaceKit.write_state) the driver draws the restored state as its previous state.
- Earlier sessions DONE: camera model across connectors/curves/rails (tests/camera/test_route_camera.gd),
  RoutePieces + CourseVisuals pieces path (tests/environment/test_route_visuals.gd), LONG_TESTS moves in
  tests/capture. Face winding of pieces ASSUMED clockwise front (verify on the first rendered capture).
- Tools: single wrapper commands only; a new class_name needs `tools/dev/import`; hygiene 100 columns (tab
  = 4), load test near 5000 ms (KI-080).
