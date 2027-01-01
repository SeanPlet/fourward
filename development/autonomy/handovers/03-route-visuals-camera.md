# Handover: 03-route-visuals-camera (end of session 2; build step 1 of 3 of the camera DONE)

## DONE IN SESSION 2 (code)
- `scripts/camera/follow_camera_model.gd`: **the trail across connectors** (design item 1) is built:
  `NO_CONNECTOR`, `TRAIL_SIZE` 4, trail arrays, `connector_between(from_route, from_s, to_route, to_s)`,
  `connector_shift(index)`, `get_camera_place()` -> [route, s, lateral] along the travelled way,
  `_cross` (maps `_s`, `_racer_lateral`, re-bases `_lateral.position` and `.target` by the shift, appends
  the crossing), `_clear_trail` (reset, any cut, or once `get_camera_s() >= ` newest to_s).
  `follow_states`: a route change that a connector explains is drawn at `current` (weight 1) and is no
  placement; lateral test subtracts the connector shift. `get_transform` uses `get_camera_place`.
  Greybox unchanged (empty trail => identical floats). NOT done for DROP connectors: the camera height
  still refers to the profile of the camera's place, so at a DROP the camera steps by the drop height when
  it passes the point -> handled by build step 2 (height reference at the racer + re-base by the drop).
- Verified: `tools/dev/run_tests -- --filter=camera` 49 tests failed=0; view_probe: cuts 4 -> 0.
  NOT run yet: whole default run + import after the change (do it first next session; record run_msec).
- No tests written yet for the trail (unit tests for connector_between/get_camera_place/no cut at fork,
  merge, drop and the cut at a placement belong in tests/camera; TODO).

## STATE
- Session 1: reading only. Session 2: baseline run + probes + design; no file outside evidence/handover written.
- Baseline (session 2, before any change): `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0,
  suites=146 tests=1049 failed=0, **run_msec=58959**, hygiene suite 4945 ms. Recorded in evidence COMMANDS.md.
- Evidence probes written (not tests): `evidence/03-route-visuals-camera/course_probe.gd` (prints the Phase 03
  geometry), `cache_probe.gd` (resource cache after drop), `view_probe.gd` (camera V2/V7 per feature window
  on the committed scripts; baseline output in `view_probe_baseline.txt`). COMMANDS.md rows 1-7 are current.
- Session 2 ended at the supervisor's 67 % context checkpoint before any build step.

## KEY FACTS (measured this session)
- **Hygiene risk is small for this scope**: a loaded script stays in the cache after its last reference is
  dropped (cache_probe: second load 6-8 usec, with or without static vars). In a whole run every script that an
  earlier suite loaded costs ~0 in tests/hygiene. tests/app, camera, capture, debug, environment all run before
  tests/hygiene (alphabetical) -> new scripts there and game scripts they load add ~nothing to KI-080.
  Still record the hygiene time in each full run.
- **Run time is the real risk**: 58959 ms of 60000. New camera/environment tests must be cheap; look for
  savings in tests/capture (camera_capture 1416 ms, race_capture 1302 ms: each plays whole races through the
  real screen headless), tests/camera/test_stable_view 1018 ms, tests/app.
- Phase 03 course (course_probe output): main 700 m 5 lanes, finish 680, gates 138/365/580. Main knots
  (deg): 75-135 swing to 24 and back; 190-216 swing to -29.75 and back (main moves 6.6 m LEFT of the branch);
  428-454 swing +29.75 back (main rejoins under the branch line); **S-curve 544-620: +57.2 at 563, 0 at 582,
  -57.2 at 601, 0 at 620** (main bulges ~17 m to the right; the shortcut runs straight). Main elevation:
  0 to 414, ramp up to 3.2 at 426, deck 3.2 to 478, profile DOWN to 0 at 494 under the R04 launch ramp
  (ramp 478-494 lanes 1-3, lip 3.2 m -> ramp top level at world 3.2; **the "drop" = running off the deck end at
  494**, landing 494-508 lanes 1-3; lanes 0 and 4 just run down the slope). Route 1: 3 lanes, 261.69 m, straight,
  fork main 190 lanes 2-4 -> 0-2 (technical), elevation 0 to s26, up to 3.2 at s38, deck to its end; merge
  at its end -> main 454 lanes 2-4 (main deck 3.2). Gate on route 1 at 173.85 (stage 1). Route 2: 2 lanes,
  64 m straight, fork main 544 lanes 0-1 -> 0-1, merge -> main 620 lanes 0-1, gate 24 (stage 2); proxies on
  route 2: blocks at 19.5-20.5 lane 0, 30.5-31.5 lane 1, gap 39.5-44.5 lane 0. All 4 connectors coincide in
  the world exactly (worst 0.0 m, heading diff 0 deg). Rails (route 1, height 0.8): 4801 lane 1 58.85-108.85;
  5801 lane 0 140.85-180.85; 5802 lane 1 158.85-208.85; transfer 5851 5801->5802 at 164.85. Previews:
  connector 0 marker main 158; connector 2 marker main 512. Major blocker (key M) main lane 2 at 469.5-470.5.
  No DROP connector in the course (use a fixture course for drop-connector checks).
- Movement at a connector (movement_integrator `_take_connector`): route := to, s := to_s + (s - from_s),
  lateral += shift (lane_center(to, to_lanes[0]) - lane_center(from, from_lanes[0])), lanes += offset; DROP:
  height += drop height and the racer leaves the ground. A rail transfer is a lane change (no lateral jump).
- MotionState.Mode { GROUNDED, AIRBORNE, SLIDING, RECOVERING, GRINDING }. On a launch ramp the racer is
  GROUNDED with height = ramp top above the route surface. Camera kit `is_on_ground` = GROUNDED or SLIDING.
- V2 margins (greybox, flat): head at y 0.574 at rest (band top 0.55): the camera may sit at most ~0.23 m
  too LOW relative to the racer; too HIGH is harmless (feet reach 0.85 only at ~+1.2 m).
- Pins to keep: route_safe 60 Hz finish 3594 frac 0.5373123040162597 hash 2065c226dd4e67a6; route_technical
  3386 / 0.3637355731591779 / 7b220ce95c8d8d35 (tests/track_generation/test_route_runs.gd PINS). Greybox ten
  rendered finishes tick 3794.
- ScriptedRaceRuns: SCRIPT_FOLDER greybox_scripts/clean_%02d; setup_for() matches RouteRunKit.setup_for
  (match 1 race 1, seed and speed of the script, context course/flow). GameManager: COURSE_PATH greybox;
  `course_override`; args script-runs/out only (unknown args refused).
- Capture tests (tests/capture/test_camera_capture.gd, test_race_capture.gd) embed the fixtures headless and
  pin shot ticks; they play whole greybox races (cost ~1.3-1.4 s each).

## CAMERA DESIGN (decided; not built)
1. Trail across connectors: a route change that matches a course connector (from_route/to_route, previous s
   <= from_s <= mapped s) is continuous: keep a short list of crossings; camera placement (plan position,
   heading, lateral) walks back distance_behind along the travelled path (on the previous route until the
   camera passes the connector point; lateral there = lateral - shift). Lateral spring re-based by +shift at the
   crossing. Only a placement cuts: other route change, backwards (in mapped s), sideways > placement speed,
   first frame, reset. Straight single-route courses must stay bit-identical.
2. Vertical: camera y = P(racer route, racer s) [route surface at the RACER, rigid] + height_above + lift, so
   slopes and decks keep the framing. Supported racers (GROUNDED on a ramp, GRINDING on a rail) must be
   followed (R04 ramp top is level at 3.2 while P falls; rails 0.8 m: with share 0.35 the head sits at
   y~0.52 on a rail = out of band). Open choice: rigid support + spring re-based at mode changes (support
   rises quickly: rail snap leaves ~0.5 m deficit for ~0.2 s) vs spring only (lags 0.5-0.7 m on R04 ramp ->
   V2 fails). Measure with a probe on real states before choosing. Greybox launch V3 (rise <= half apex 2.3
   => 1.15 m; tests/camera/test_launch_view.gd) must keep passing; KI-067 may get fixed by following the ramp.
3. S-curve: with the camera basis = centreline heading at the camera, the racer may leave x band 0.35-0.65
   (~0.654 estimated) and the surface 80 m ahead may leave the frame: measure; likely need a yaw toward a
   look-ahead point (smoothly), documented in a TD entry.
4. Tests on Phase 03: recordings from committed scripts (route_technical 12 m/s: forks/merges/rails/transfer/
   drop/shortcut; route_safe 12 and route_safe_cap 18: S-curve, drop, main side of forks); 18 m/s on branches
   needs a run (try route pilot TECHNICAL at 18, `RouteKit.record_race`). Windows around each feature only.

## MEASURED ON THE UNCHANGED CAMERA (evidence/view_probe_baseline.txt; probe view_probe.gd, reusable)
- Cuts at all 4 connectors of route_technical (fork 190, merge 454, fork 544, merge 620).
- V7 S-curve (main 544-630): surface 10-80 m ahead outside in 152/430 frames at 12 m/s, 101/286 at 18 m/s,
  worst margin -1.11 -> look-ahead yaw required. Racer x there 0.416-0.584 (ok).
- V2 y: head 0.363 on main deck rise 414-426 and branch climb s26-38 (height follows surface 7.2 m behind);
  0.490 on the R04 ramp top (technical, lanes 1-3); feet 0.871 on R04 down-slope (outer lanes, safe runs);
  rails: head 0.520 while grinding; merge 620 after shortcut: 0.527.
- V2 x: 0.341 on the +29.75 deg swing 428-454 (safe runs).
- The probe replays one frame per tick at 60 Hz only; the tests must use the 4 sequences of camera_kit.

## NEXT ACTION (exact)
0. Run `tools/dev/import` then `tools/dev/run_tests` (whole run) to confirm build step 1 keeps everything
   green; record run_msec and the hygiene time in COMMANDS.md (session 3 section).
1. Continue in scripts/camera/follow_camera_model.gd (keep greybox bit-identical; flat straight single
   route => same floats):
   a. DONE (trail across connectors) - add its unit tests in tests/camera/test_follow_camera_model.gd or a
      new small suite (fork/merge/drop fixture course from tests/race/route_kit.gd);
   b. height reference = route surface at the RACER (rigid) + support following (ramp top / rail: target =
      height while GROUNDED on a ramp or GRINDING; spring re-based at mode changes so the camera never steps)
      - measure again with view_probe.gd (edit it to use the new model; keep its baseline file);
   c. yaw: basis heading = heading of the chord from the camera to a look-ahead point on the racer's route
      (start with the point 20-30 m ahead; measure V7 and V2 x on the S-curve and the swings).
   Then run `tools/dev/run_tests -- --filter=camera` and `-- --filter=capture` and tests/app to prove the
   greybox suites still pass (test_launch_view V3 rise <= half apex 1.15 m; KI-067 may resolve).
2. Then: camera tests on Phase 03 (new kit in tests/camera, recordings from the committed scripts + an 18 m/s
   branch run), CourseVisuals multi-route + tests/environment, course seam `--course=phase03` in GameManager
   (+ ScriptedRaceRuns script list for phase03: route_safe, route_technical), F3 display, offscreen test,
   captures (tools/dev/capture) + comparison sheets, docs (TD entry next free number, KI-048/050/067/080,
   ARCHITECTURE, DEVELOPMENT_STATUS, README command). Find ~3 s of test-time savings in scope (capture suites).
