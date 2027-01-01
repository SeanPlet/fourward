# Handover: 03-route-visuals-camera (session 7 in progress; camera --long all green)

## DONE IN SESSION 7 (on disk; COMMANDS.md rows 52-55)
- Baseline row 53: 1061 tests green, run_msec 59396 (0.6 s margin).
- V4 fixed in scripts/camera/follow_camera_model.gd: `_cross` moves the lateral target by
  `shift * lateral_follow_share`; a crossing frame follows `previous` on the old route up to the tick
  boundary and crosses there (also at fraction 0; `crossing` flag); a frame that passed over the
  crossing pair replays it first (`_skipped_connector`, `_last_current`, `_last_fov`).
  Row 55: `tools/dev/run_tests -- --filter=camera --long` 64/64 green (route view 17485 ms).

## DONE EARLIER (sessions 1-6)
- Camera TD-063 (look chord, carried connector state, support/floors), route pieces + CourseVisuals
  drawing of routes, F3 route display (RouteLines), `--course=phase03` seam (GameManager, AppContext,
  RaceScreen previews, ScriptedRaceRuns), offscreen marker place, tests/camera/route_view_kit.gd +
  test_route_view.gd (default V1 + technical 1/60 + placement 12; LONG rest), test_route_visuals.gd.

## OPEN (exact, in order)
1. Whole default run on the final tree: `tools/dev/import`, `tools/dev/run_tests` (must be < 60000 ms;
   if over, move `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` of
   tests/camera/test_route_view.gd into LONG_TESTS).
2. KI-067: `tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd`; update KI-067.
3. Captures: new fixture scripts/capture/route_capture.gd + scenes/capture/route_capture.tscn (template:
   scripts/capture/race_capture.gd; shell with UserArgs `--course=phase03`; scripts
   resources/maps/phase03_scripts/route_technical|route_safe; label "TEMPORARY GREYBOX"); shots: split
   (fork 190), elevated branch (route 1 deck), grind, transfer, drop (main 478-494), S-curve (544-620,
   route_safe), risky shortcut (route 2), KI-050 placement (LaunchKit.race_at before blocker M lane 2,
   or the shell with a placed race). Sizes 1920x1080, 1280x720, 2560x1080 via tools/dev/capture.
   A headless test of the fixture in tests/capture (keep it cheap or LONG).
4. Comparison sheets (pitch page 8, 01_player_perspective.png) -> comparisons/; CAPTURES.md.
5. Rendered runs `--course=phase03 --script-runs=2` (finish/hash = headless pins: technical 3386
   7b220ce95c8d8d35, safe 3594 2065c226dd4e67a6) and greybox `--script-runs=10` (tick 3794).
6. Docs: TD-063 in docs/TECHNICAL_PLAN.md (+ V4 crossing rule), KI-048 (share 1.0 in every frame of every
   window), KI-050, KI-067, KI-074, KI-077, KI-080, stand-in connector tick note (scripts/racers out of
   scope), ARCHITECTURE, DEVELOPMENT_STATUS, README (`tools/dev/godot -- --course=phase03`).

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620. Swings 75-135,
  190-216, 428-454. Main elevation: up 414-426 to 3.2, deck to 478, down to 0 at 494, landing 494-508.
  Route 1: 3 lanes 261.69 m, fork main 190 lanes 2-4 -> 0-2, merge -> main 454. Route 2: 2 lanes 64 m,
  fork main 544 lanes 0-1, merge main 620. Rails route 1 (0.8 m): 4801, 5801, 5802; transfer 164.85.
  Major blocker M main lane 2 469.5-470.5. No DROP connector. Pins at 60: technical finish 3386, safe 3594.
- Tools: single wrapper commands; new class_name needs `tools/dev/import`; hygiene 100 columns (tab 4).
