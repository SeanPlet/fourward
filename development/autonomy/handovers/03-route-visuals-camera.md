# Handover: 03-route-visuals-camera (end of session 3; camera model DONE + unit suite; rest open)

## DONE (on disk, verified)
- `scripts/camera/follow_camera_model.gd` (camera model, all three build steps):
  1. trail across connectors (session 2): no cut at fork/merge/drop, cut at a placement;
  2. height: camera y refers to the surface under the RACER (`get_transform`, only if `_level` false);
     rigid support `_support` / `get_support()` from floors per pair of tick states (`_read_floors`,
     `_drawn_floor`, `_drawn_support`, `_drawn_goal`); `_rebase(step)` at the tick boundary after a landing
     above the floor (rail snap); in the air the goal is also >= `_rail_below()` (rail of the course in the
     racer's lane from RAIL_LEAD_M 6 m before its start to its end, within its entry height tolerance);
     `advance(..., support=0.0, goal=NAN)` (NAN = old formula, so direct callers are unchanged);
     `get_lift()` = support + spring. Greybox launch ramp now followed rigidly (KI-067 likely resolved: to be
     measured with `tests/camera/launch_view_probe.gd`, then update KI-067);
  3. curved courses (`_straight` false): heading `_look_basis(racer)` = LOOK_SHARE (1.0) of the chord from the
     centreline at the racer to the centreline LOOK_AHEAD_M (25 m) ahead (`_ahead_point`, over a MERGE;
     after a crossing the point blends from the old route over distance_behind_m); position = racer point
     + heading.z*distance_behind + heading.x*(camera lateral - racer lateral) + UP*camera height. Straight
     courses keep the on-route placement (greybox unchanged; all greybox suites green).
  Constants in the model, not in FollowCameraConfig (tests/data/test_camera_defaults.gd, out of scope, needs a
  table row per exported field): note in the TD entry and as a KI follow-up.
- `tests/camera/test_route_camera.gd` (6 tests, ~75 ms): fork without cut/step, placement cuts, ramp rigid,
  rail landing without step, DROP connector keeps world height, curve keeps racer framing + chord heading.
- Evidence: COMMANDS.md rows 10-18 (session 3); probe `view_probe.gd` (VARIANTS of look-ahead/share; prints
  only failing windows + VIEW_PROBE_PASS lists): all windows of route_technical/route_safe/route_safe_cap pass
  at 60 Hz one frame per tick with the final model.
- Last whole run: `tools/dev/run_tests` exit 0, suites=147 tests=1055 failed=0, **run_msec=59849** (0.15 s
  under 60 s), hygiene 5002 ms. `tools/dev/import` last run at session start (exit 0); run it again at the
  start of session 4.

## NEXT ACTION (exact, session 4)
0. `tools/dev/import`, `tools/dev/run_tests` (record). The run has NO room: before adding suites, make room
   (candidates in scope: tests/capture/test_camera_capture.gd 1.47 s and test_race_capture.gd 1.39 s play
   whole greybox races headless; tests/camera/test_stable_view.gd 1.3 s) or put heavy new checks into
   `LONG_TESTS` of their suite (docs/TESTING_GUIDE.md rule 5; run `tools/dev/run_tests -- --long`, keep output).
1. tests/camera/test_route_view.gd + kit tests/camera/route_view_kit.gd: record the committed Phase 03 scripts
   (RouteKit = tests/track_generation/route_run_kit.gd: load_recording(name), setup_for(recording, 60); the
   probe shows how to step them) and replay windows with the 4 sequences (reuse camera_kit.next_interval and
   the SimulationDriver arithmetic of camera_kit._replay): S-curve 544-630, forks 190/544, merges 454/620,
   drop 478-530, rails (route 1 55-210); 12 m/s (route_technical, route_safe), 18 m/s (route_safe_cap; no 18 m/s
   branch recording exists: record one with the route pilot or state the gap); V2 band (ground incl. GRINDING),
   V2 air margin >= 0.1, V4 vs 1/120 path, V5 no cut / no step at route changes (cut still at a placement:
   placement_recording of camera_kit or the KI-050 major blocker M main lane 2 ~469.5), V7 surface 10-80 m over
   the racer's route (probe `_surface_ahead`), plus V2/V5/V7 with boost and Overdrive fov offsets
   (FollowCameraModel.fov_offset_of, camera_kit.feedback_replay pattern). Heavy sequences -> LONG_TESTS.
2. CourseVisuals multi-route (scripts/environment/course_visuals.gd) + tests/environment checks (surfaces,
   rails, dividers, preview markers with shape not colour, proxy meshes vs data on every route; both sides of
   every fork/merge/drop coincide within a stated tolerance); camera colliders (TD-038).
3. Course seam `--course=phase03` (scripts/app GameManager + ScriptedRaceRuns scripts route_safe,
   route_technical; greybox default); F3 display of routes/connectors/rails/gates (scripts/debug); offscreen
   indicators test for rivals on other routes/heights.
4. Captures via tools/dev/capture at 1920x1080, 1280x720, 2560x1080 (split, elevated branch, grind, transfer,
   drop, S-curve, shortcut, KI-050 placement; in-engine label "temporary greybox"), comparison sheets vs pitch
   page 8 and 01_player_perspective.png, CAPTURES.md; rendered scripted runs (safe/technical finishes+hashes;
   greybox ten finishes tick 3794).
5. Docs: TD entry (next free number) for the camera (support, rebase, rail goal, placement behind the racer,
   look-ahead chord, constants not in data), KI-048/050/067/074/077/080, ARCHITECTURE, DEVELOPMENT_STATUS,
   README command.

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620 (+57.2 at 563, 0 at
  582, -57.2 at 601). Swings 75-135, 190-216 (-29.75), 428-454 (+29.75, R~25 m). Main elevation: up
  414-426 to 3.2, deck to 478, down to 0 at 494 under the R04 launch ramp (lanes 1-3), landing 494-508.
  Route 1: 3 lanes 261.69 m, fork main 190 lanes 2-4 -> 0-2, climbs s26-38 to 3.2, merge -> main 454.
  Route 2: 2 lanes 64 m, fork main 544 lanes 0-1, merge main 620. Rails route 1 (0.8 m): 4801 lane 1
  58.85-108.85 (snap at ~61.0); 5801 lane 0 140.85-180.85; 5802 lane 1 158.85-208.85; transfer 164.85.
  Previews main 158, 512. Major blocker M main lane 2 469.5-470.5. Gates route 1 173.85, route 2 24.
- Pins: route_safe 60 Hz 3594 hash 2065c226dd4e67a6; route_technical 3386 hash 7b220ce95c8d8d35. Greybox ten
  rendered finishes tick 3794.
- GameManager: COURSE_PATH greybox, `course_override`, args script-runs/out only. ScriptedRaceRuns
  SCRIPT_FOLDER greybox_scripts/clean_%02d; setup_for() matches RouteRunKit.setup_for.
- At a connector pair the racer is drawn at the later state (weight 1): one frame moves one tick of travel.
  After a fork the lateral spring drifts smoothly to its share of the new route's centreline distance.
