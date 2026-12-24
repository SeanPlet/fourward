# Handover: 01-follow-camera

## Goal
Replace the chase camera of the race screen by the follow camera of MASTER 6 and prove V1 to V7 of
`docs/plans/PHASE_01.md` section 4.3 (a builder may not change them). Acceptance criteria: the task prompt.

## State at the supervisor checkpoint of session 1 (2026-12-24, 68 % context)
HEAD `a162213`. **No file of this task is written yet except this handover.** Session 1 so far read the
plan, ARCHITECTURE (all), TD-001/002/004/007/013/014, VISUAL_REFERENCE_MAP 2.2/4/5, MASTER 6, 08, the
existing camera, race screen, capture fixture, stand-in racer, course visuals, driver, shell, harness,
and opened the reference `17_live_race.png`.

Baseline (before any edit), both exit 0, no `SCRIPT ERROR:` / `Parse Error:` line:
- `tools/dev/import`: two DONE blocks.
- `tools/dev/run_tests`: `TESTS_SUMMARY suites=66 tests=584 failed=0`, `TESTS_DURATION run_msec=51097`.
  **Only about 8.9 s are left under the 60 s limit: the camera suites must be cheap** (synchronous, no
  frame waits except the few physics frames of the avoidance test; measure with
  `tools/dev/run_tests -- --filter=tests/camera`).

## Facts found (do not re-derive)
- Racer motion: lane change is linear, `lane_change_ticks` = 10 at 60 Hz (2.2 m in 0.167 s, 13.2 m/s);
  jump apex 1.5 m, air 0.6 s; slide keeps `height` 0 and sets `low_profile`; minor hit halves the speed,
  position continuous; major hit stops the racer at the contact, after 1.2 s it is put into the centre of a
  free lane within one tick (lateral jump up to 2.2 m or more); fall: `s` jumps BACK to an anchor (gap row at
  300 m lane 2, anchor 290 m), height back to 0. `RacerStandIn.show_motion` snaps (weight 1) when
  `current.s < previous.s` or the route changes.
- Hazards are at most 3.0 m high; gate beams are at 6.0 to 6.5 m; the camera (4 to 5 m, plus at most
  0.75 m in a jump) passes between them: on the greybox course the avoidance never has to act.
- The scene has no physics collider at all today (`CourseVisuals` builds meshes only).
- Projection with pitch p, half vertical FOV tangent T, camera D behind and H above, point at height h:
  depth = (H-h) sin p + D cos p; up = -(H-h) cos p + D sin p; y_from_top = 0.5 - up / (2 T depth);
  horizon y = 0.5 - tan p / (2 T). For (8 m, 4.5 m, 18 deg, 62 deg): feet 0.667, body centre 0.591,
  head 0.509, horizon 0.230. For (7, 4, 15, 60): feet 0.728, centre 0.635, head 0.537, horizon 0.268.
  The reference has the horizon at 0.40 and the athlete at 0.48 to 0.89 of the height (about 41 % tall):
  not reachable inside the ranges of MASTER 6 (best: horizon 0.29 with 15 deg and 65 deg). Stay inside the
  ranges (V1) and record the difference in the framing comparison; no TD entry for leaving a range.
- Horizontal half FOV tangent at 16:9 is T * 16/9 (1.068 for 62 deg). V2 band x 0.35 to 0.65 allows the
  racer about 2.3 to 2.8 m beside the camera axis.
- `tests/architecture/test_interface_document.gd` reads EVERY gdscript block of ARCHITECTURE.md: a block
  must be a class block that equals its script. `test_layer_rules.gd`: `scripts/camera` is already layer P.
- `tests/data/default_table.gd` is the helper for a defaults table of a tunables Resource.

## Design decided (implement this)
1. `scripts/camera/follow_camera_config.gd` (`FollowCameraConfig extends Resource`, data
   `resources/camera/follow_camera_config.tres`): distance behind, height above, vertical FOV, pitch down
   (all inside MASTER 6), lateral follow share, lateral and vertical smoothing rate (critically damped,
   rad/s; lateral at least about 15 so that it settles inside 0.5 s), jump follow share (at most 0.5),
   slide drop (at most 0.1 m), focus height, avoidance radius, avoidance release rate, near and far plane,
   collision mask, `problems()`.
2. `scripts/camera/follow_camera_model.gd` (`FollowCameraModel extends RefCounted`, no node, no physics):
   input = interpolated racer position (route, s, lateral, height, low profile) + frame interval; output =
   world transform (through `RaceCourse.centerline_transform` only) + FOV + focus point. Along the route it
   is rigid (distance behind). Lateral and vertical are critically damped springs integrated EXACTLY for a
   target that moves linearly inside the frame:
   with u = (a1 - a0) / dt, e0 = x0 - a0 + 2u/w, de0 = v0 - u:
   e(dt) = (e0 + (de0 + w e0) dt) exp(-w dt); de(dt) = (de0 - w (de0 + w e0) dt) exp(-w dt);
   x = a1 - 2u/w + e(dt); v = u + de(dt). This makes the path independent of the frame interval (V4).
   Orientation: fixed pitch, yaw along the route. Respawn rule: if the racer moved backwards along the
   route or changed route, cut in that frame (reset the springs to the rest pose). `reduced_motion` flag:
   no vertical follow of a jump and no slide drop (lateral follow stays: it is essential for V2).
3. `scripts/camera/follow_camera_avoidance.gd` (plain object, takes a `PhysicsDirectSpaceState3D`): sphere
   cast (`cast_motion`) from the focus point to the wanted camera place against the camera collision layer;
   the boom is shortened at once and released with an exponential rate. CHECK `cast_motion`,
   `PhysicsShapeQueryParameters3D`, `collide_shape` in `.godot/engine_docs` (`tools/dev/godot_docs`) first.
4. `scripts/camera/follow_camera.gd` (`FollowCamera extends Camera3D`): owns model + avoidance, replaces
   `ChaseCamera` in `scripts/app/race_screen.gd` (`_camera`, `get_camera()`, `refresh_view` passes the drawn
   racer position and the frame interval). The frame interval for the camera: the race screen must get it
   without reading a clock in a second place: pass `delta` of `_process` to `refresh_view(delta)` (tests and
   fixtures pass their own). Delete `scripts/camera/chase_camera.gd` and `tests/camera/test_chase_camera.gd`
   through `delete_files` (a worker cannot delete: leave no stale reference, make stubs harmless or keep
   the files compiling until the supervisor deletes them).
5. Tier A colliders: `CourseVisuals` gets `StaticBody3D` boxes for the gates (posts and beam) on a camera
   collision layer; hazards get none (the camera looks over them by design). Test fixtures of V6: a wall
   beside the track and an overhead structure, built in the test.
6. Tests `tests/camera/` (shared helper that records tick states of the greybox course once per speed and
   replays them with the four frame sequences): V1 (ranges + `tests/data` defaults table), V2, V3, V4 (other
   sequences compared with the 1/120 path, linear interpolation at equal times), V5, V6 (physics frames),
   V7 (the four corners of the surface 10 to 80 m ahead are enough on a plane: projection keeps convexity;
   hazard boxes 27 to 2 m ahead: all eight corners), reduced motion, both speeds 12 and 18 m/s.
   Definition to state in the suite: "projected position" = centre of the standing racer volume; settled =
   within 0.02 m of rest from 0.5 s after the event on.
7. Capture fixture `scenes/capture/camera_capture.tscn` + `scripts/capture/camera_capture.gd` (pattern of
   `race_capture.gd`): running, jump apex, slide, middle of a lane change, minor, major, fall, plus jump
   apex with reduced motion; 1920x1080 and 1280x720; frames for two contact sheets (jump, lane change) and
   the labelled side-by-side with `17_live_race.png` (reference loaded with `Image.load_from_file` from the
   pack path; built in-engine, no ffmpeg needed unless simpler). Label every image as temporary greybox.
8. Documents: ARCHITECTURE (header note, 1.1 `resources` list gains `camera`, 2.3 note, 4.18 row of
   `ChaseCamera`, new 4.19 with the camera classes, section 5 row Camera and row Capture fixtures and row
   Environment), TECHNICAL_PLAN (new TD-038: camera decisions and plan values; never write the words
   "**added** to `project.godot`"), TESTING_GUIDE (tests/camera row, capture command), DEVELOPMENT_STATUS
   (Phase 01 task log row), KNOWN_ISSUES (immediate pull-in of the avoidance is a visible step; no
   settings screen for the reduced-motion flag yet).
9. Evidence: `COMMANDS.md` (every command with real output), `CAPTURES.md` (4.6 fields per capture, each
   file opened and described), `captures/`, `comparisons/`, and the rendered ten-finish log:
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
   --out=res://development/autonomy/evidence/01-follow-camera/rendered_finish_runs.jsonl` (check the exact
   form in `docs/TESTING_GUIDE.md` section 10.2 before running; hashes must equal
   `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`).

## Open problems
- Test time budget (see above).
- A locked desktop would block the captures and the rendered ten-finish run: that is a hardware blocker,
  never replaced by a headless run.

## Exact next action
1. `tools/dev/godot_docs`, then Grep `.godot/engine_docs` for `cast_motion` and
   `PhysicsShapeQueryParameters3D` (only these).
2. Write the four camera scripts and the data file, wire `race_screen.gd`, run `tools/dev/import` and
   `tools/dev/run_tests -- --filter=tests/app` to see what the swap breaks.
3. Write `tests/camera` and tune the plan values until V1 to V7 hold; then fixtures, captures, documents.
