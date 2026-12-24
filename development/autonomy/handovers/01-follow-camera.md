# Handover: 01-follow-camera

## Goal
Replace the chase camera of the race screen by the follow camera of MASTER 6 and prove V1 to V7 of
`docs/plans/PHASE_01.md` section 4.3 (a builder may not change them). Acceptance criteria: the task prompt.

## State at the end of session 1 (2026-12-24): status `partial` returned at the supervisor's wrap-up
HEAD `a162213`; nothing committed. Session 1 was reading and design; it wrote three small files that
nothing uses yet. **The chase camera is still in the race screen; no criterion is met yet.**

Written and verified (import registers the two classes; whole run green after them):
- `scripts/camera/follow_camera_config.gd` (`FollowCameraConfig`, 14 exported values in the groups
  "Pack values" and "Plan values, not pack values", `problems()`).
- `resources/camera/follow_camera_config.tres` (writes all 14 values).
- `scripts/camera/damped_spring.gd` (`DampedSpring`: `position`, `speed`, `target`, `snap(to)`,
  `follow(to, rate, seconds)`; exact critically damped step for a target that moves evenly in the frame).
- `development/autonomy/evidence/01-follow-camera/COMMANDS.md` sections 1 and 2.

Commands of session 1 (outputs in `COMMANDS.md`): baseline `tools/dev/import` exit 0 and
`tools/dev/run_tests` exit 0 `suites=66 tests=584 failed=0 run_msec=51097`; after the three files
`tools/dev/import` exit 0 (registers `DampedSpring`, `FollowCameraConfig`) and `tools/dev/run_tests` exit 0
`suites=66 tests=584 failed=0 run_msec=51086`. No `SCRIPT ERROR:` / `Parse Error:` line. The two `ERROR:`
blocks "probe error ..." are the deliberate ones of `tests/app/test_scripted_race_runs.gd`.
**Only about 8.9 s are left under the 60 s limit of the default run: the camera suites must be cheap**
(synchronous; no frame waits except a few physics frames in the avoidance suite; record the tick states
once per speed and reuse them; measure with `tools/dev/run_tests -- --filter=tests/camera`).

## Facts found (do not re-derive)
- Racer motion: a lane change is linear, 10 ticks at 60 Hz (2.2 m in 0.167 s, 13.2 m/s); jump apex 1.5 m,
  air 0.6 s; a slide keeps `height` 0 and sets `low_profile`; a minor hit halves the speed, position
  continuous; a major hit stops the racer at the contact and after 1.2 s puts it into the centre of a free
  lane WITHIN ONE TICK (lateral jump of 2.2 m or more, 132 m/s at 60 Hz; `s` unchanged); a fall puts it BACK
  along the route to an anchor (gap row at 300 m lane 2, anchor at 290 m), height 0; before a fall the
  height goes to about -0.12 m. `RacerStandIn.show_motion` snaps (weight 1) when `current.s < previous.s`
  or the route changes, and draws low when `fraction >= 0.5` takes the current profile.
- Hazards are at most 3.0 m high, gate beams lie at 6.0 to 6.5 m, gate posts outside lateral 6.4 m: on the
  greybox course the avoidance never has to act. The scene has no physics collider today.
- Projection (pitch p, T = tan(half vertical FOV), camera D behind and H above, point at height h, straight
  course): depth = (H-h) sin p + D cos p; up = -(H-h) cos p + D sin p; y_from_top = 0.5 - up/(2 T depth);
  horizon y = 0.5 - tan p/(2 T); horizontal: x = 0.5 + offset/(2 T (16/9) depth).
- Chosen starting values (in the data file): 7.5 m behind, 4.2 m above, FOV 63, pitch 16. They give:
  feet y 0.692, body centre 0.611, head 0.525, horizon 0.266; track 10 m ahead y about 0.46, 80 m ahead
  about 0.31. Reference `17_live_race.png`: horizon at 0.40, athlete 0.48 to 0.89 (41 % of the height,
  about 3.7 m camera distance): NOT reachable inside the ranges of MASTER 6 (lowest horizon 0.29 with 15
  and 65 degrees; tallest racer 19 % with 7 m and 60 degrees). Stay inside the ranges (V1), record the
  difference in the comparison and CAPTURES.md, call nothing final. Tune only after looking at captures.
- Why `lateral_follow_share` 0.7 and not 1: V7 wants a hazard in the far outer lane 2 m ahead inside the
  frame while the racer runs in the other outer lane (offset 5.4 + 4.4 * share against a half width of
  about 10.3 m at that depth); V2 wants the racer inside x 0.35 to 0.65 (at most about 2.65 m beside the
  view axis): static offset (1 - share) * 4.4 = 1.32 m plus the lag share * 13.2 * 2 / rate = 0.92 m in a
  sweep over four lanes = 2.24 m. Lateral rate at least 12 for "settled inside 0.5 s"; 20 chosen.
- Vertical: a critically damped spring is a weighted mean of past targets, so the camera never rises above
  `jump_follow_share` * 1.5 m (0.525 m, V3 allows 0.75 m) and never dips below rest after landing.
- `cast_motion(parameters: PhysicsShapeQueryParameters3D) -> PackedFloat32Array`,
  `intersect_shape(parameters, max_results = 32)`, members `shape`, `transform`, `motion`,
  `collision_mask`, `margin`, `exclude`, `collide_with_bodies` exist in `.godot/engine_docs` (signatures
  only, no descriptions: KI-025). What `cast_motion` does when the shape overlaps at the start must be
  tried in a test before it is relied on.
- `tests/architecture/test_interface_document.gd` reads EVERY gdscript block of ARCHITECTURE.md: a block
  must be a class block that equals its script. `scripts/camera` is already layer P in the layer table.
- `tests/data/default_table.gd` is the helper for the defaults table (see `test_movement_defaults.gd`).

## Design decided (implement this; it supersedes nothing in the plan)
1. `scripts/camera/follow_camera_model.gd` (`FollowCameraModel extends RefCounted`; no node, no physics):
   - `_init(config, course)`; `var reduced_motion: bool`; `reset()` (the next frame is a cut).
   - `advance(route_id, s, lateral, height, low_share, placed, frame_seconds)`: the interpolated racer
     state and the frame interval. Along the route rigid: camera s = s - distance_behind. Lateral target =
     lateral * lateral_follow_share, `DampedSpring` with `lateral_rate`. Lift target = height *
     jump_follow_share - slide_drop_m * low_share (0 with `reduced_motion`), spring with `vertical_rate`.
     Cut (both springs `snap`) if `placed`, first frame, route changed, or s < last s - 1e-6.
     `frame_seconds <= 0`: nothing moves.
   - `follow_states(previous: MotionState, current: MotionState, fraction, tick_seconds, frame_seconds)`:
     builds the interpolated state like the stand-in (lerp of s, lateral, height; `low_share` = lerp of
     the two profiles so the target has no step). **Placement rule on the tick pair** (independent of the
     frame interval): `current.route_id != previous.route_id`, or `current.s < previous.s`, or
     |lateral difference| > `placement_lateral_speed_mps` * tick_seconds. Then weight = 1 and `placed`:
     the camera cuts to its rest pose at the DESTINATION (the current tick state), not to the drawn
     in-between place. (A glide after the one-tick placement would depend on the frame phase by up to
     0.13 m and break V4; V5 allows the cut.)
   - Output: `get_transform()` (world, through `RaceCourse.centerline_transform`/`to_world` only; basis =
     frame basis * Basis(Vector3.RIGHT, -pitch) as the chase camera did), `get_fov()` (the data value),
     `get_focus_point()` (racer place + `focus_height_m`), track-local getters and `was_cut()` for tests,
     and a static helper that projects a world point to viewport shares (x, y from the top, depth) for a
     transform, FOV and aspect (tests, capture labels).
2. `scripts/camera/follow_camera_avoidance.gd` (plain object, gets a `PhysicsDirectSpaceState3D`): sphere
   (`avoidance_radius_m`) cast with `cast_motion` from the focus point to the wanted camera place on
   `collision_mask`; the boom share drops at once to the safe share and returns with
   exp(-avoidance_release_rate * dt); then verify the place with `intersect_shape` and back off towards
   the focus if it is not free. The view direction is kept. Known limit to record in KNOWN_ISSUES: the
   pull-in is a visible step (no anticipation).
3. `scripts/camera/follow_camera.gd` (`FollowCamera extends Camera3D`, near 0.1, far 1200, KEEP_HEIGHT):
   owns model and avoidance; a test asserts avoidance radius >= distance of the near-plane corner (0.16 m).
4. `scripts/app/race_screen.gd`: `_camera: FollowCamera`; `refresh_view(frame_seconds: float = 0.0)`;
   `_process(delta)` passes `delta` only while `_driver.auto_advance` is true (a fixture or test that
   advances the driver itself passes its own interval, else the camera would run on wall time while the
   race stands still); `start_race` calls `reset()` of the camera. Reduced motion: a field on `AppContext`
   (local preference until SettingsManager exists) read by the screen. Update `tests/app/test_race_screen.gd`
   (camera test) and `scripts/capture/race_capture.gd` (its result line reads the four camera values).
   `scripts/camera/chase_camera.gd` and `tests/camera/test_chase_camera.gd` go into `delete_files`; until
   the supervisor deletes them they must still compile and pass.
5. Tier A colliders: `CourseVisuals` gets one `StaticBody3D` with a `BoxShape3D` per gate box (posts and
   beam) on physics layer 2 (bit value 2 = `collision_mask` of the data); hazards get none on purpose.
   Extend `tests/environment/test_course_visuals.gd`. No `project.godot` change (no layer name).
6. `tests/camera/`: a helper that records the tick states once per speed (12 and 18 m/s; race on the greybox
   course with scripted presses: sweep over all five lanes, jump, slide, and the recorded scripts
   `recovery_minor`, `recovery_major`, `recovery_fall`, `clean_18`) and replays them with frame times
   1/60, 1/120, 1/165 and a seeded irregular sequence (intervals 1/240 to 1/40 s, `RandomNumberGenerator`
   with a fixed seed), fraction computed as the driver does.
   - V1 ranges (+ `tests/data/test_camera_defaults.gd` with citations of MASTER 6 and of TD-038).
   - V2: feet and centre of the standing volume inside the band while grounded; at the jump apex feet and
     head at least 10 % of the height from every edge.
   - V3: camera rise <= half the racer's; settled = within 0.02 m of rest from 0.5 s after landing / after
     the lane change on; overshoot limits 0.05 m and 0.11 m; slide <= 0.1 m.
   - V4: every other sequence against the 1/120 path, the reference interpolated linearly at the frame
     time (exact for the rigid part because the 1/120 frames contain every tick boundary); samples inside
     the tick of a cut are left out and the suite says so.
   - V5: minor hit: no cut and bounded step per frame; fall and safe placement: `was_cut()` in one frame,
     rest pose from that frame on; racer inside the viewport in every frame.
   - V6: wall beside the track and overhead structure as `StaticBody3D` on layer 2 in the test, a few
     awaited physics frames, then frames stepped with the queries; camera never inside the boxes.
   - V7: the four corners of the surface 10 to 80 m ahead (enough on a plane: projection keeps convexity)
     and all eight corners of every hazard box 27 to 2 m ahead, on the sequences and as a static sweep over
     the five lanes; again with `reduced_motion`.
   - `DampedSpring` alone: equals the closed form; two half steps equal one step.
7. Capture fixture `scenes/capture/camera_capture.tscn` + `scripts/capture/camera_capture.gd` (pattern of
   `race_capture.gd`, real shell and screen, driver advanced tick by tick with `refresh_view(tick_seconds)`):
   running, jump apex, slide, middle of a lane change, minor, major, fall, jump apex with reduced motion,
   at 1920x1080 and 1280x720; frames for the two contact sheets (jump, lane change); the labelled
   side-by-side with `17_live_race.png` (`Image.load_from_file` on the pack path, each panel at least 960
   wide, labels of VISUAL_REFERENCE_MAP 4.5, "greybox, framing only"). File names by section 4.3.
8. Documents: ARCHITECTURE (header note, 1.1 `resources` list gains `camera`, 2.3 note, row `ChaseCamera`
   of 4.18, new 4.19 for the camera classes, section 5 rows Camera, Environment, Capture fixtures),
   TECHNICAL_PLAN (new TD-038 with a table of the plan values as `| \`name\` | value |` rows that the data
   suite cites; never the words "**added** to `project.godot`"), TESTING_GUIDE, DEVELOPMENT_STATUS (Phase 01
   task log row), KNOWN_ISSUES.
9. Evidence: `COMMANDS.md` (every command with real output), `CAPTURES.md` (fields of section 4.6, each
   file opened and described), `captures/`, `comparisons/`, and the rendered ten-finish log (form of the
   command in `docs/TESTING_GUIDE.md` section 10.2; compare finish tick, fraction and hashes with
   `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`).

## Open problems
- Test time budget (see above).
- A locked desktop blocks the captures and the rendered ten-finish run: hardware blocker, never headless.
- Not verified yet: anything about the camera's behaviour; the three files are only known to compile.

## Exact next action
1. Write `follow_camera_model.gd`, `follow_camera_avoidance.gd`, `follow_camera.gd` as in items 1 to 3.
2. Wire `race_screen.gd` (item 4), run `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/app`
   and `--filter=tests/capture`, repair what the swap breaks.
3. Write `tests/camera` (item 6), tune the plan values until V1 to V7 hold at 12 and 18 m/s, then items 5,
   7, 8, 9 in that order. Update this file after each step.
