# Handover: 01-follow-camera

## Goal
Replace the chase camera of the race screen by the follow camera of MASTER 6 and prove V1 to V7 of
`docs/plans/PHASE_01.md` section 4.3 (a builder may not change them). Acceptance criteria: the task prompt.

## State (session 2, 2026-12-24, updated at the supervisor's checkpoint at 66 % context)
HEAD `a162213`; nothing committed. **The race screen now uses the follow camera. No V criterion is proven
yet: no camera suite exists, nothing was run after the wiring except `tools/dev/import`.**

### Written in session 2 (all compile: `tools/dev/import` exit 0, registers `FollowCamera`,
### `FollowCameraAvoidance`, `FollowCameraConfig`, `FollowCameraModel`, `ViewProjection`, no error line)
- `scripts/camera/follow_camera_model.gd` (`FollowCameraModel extends RefCounted`): `_init(config, course)`,
  `reduced_motion`, `reset()`, `follow_states(previous, current, fraction, tick_seconds, frame_seconds)`,
  `advance(route_id, s, lateral, height, low_share, placed, frame_seconds)`, `was_cut()`, `get_transform()`,
  `get_fov()`, `get_focus_point()`, `get_route_id()`, `get_camera_s()`, `get_camera_lateral()`,
  `get_camera_height()`, `get_lift()`, `get_config()`. Rigid along the route; lateral and lift through
  `DampedSpring`. **Two things beyond the session 1 design:** (a) a frame that crossed a tick boundary is
  advanced in two parts (to `previous` over `frame_seconds - fraction * tick_seconds`, then to the
  interpolated state), so the path is exact for frames up to one tick long; (b) `advance` also cuts by a
  frame rule (route changed, `s` lower than in the frame before, sideways faster than
  `placement_lateral_speed_mps` since the frame before), which catches a placement tick that a long frame
  skipped. A frame with `frame_seconds <= 0` keeps the rigid part and does not move the springs (a
  sideways move without time is a cut).
- `scripts/camera/view_projection.gd` (`ViewProjection`, static): `view_of`, `tan_half`, `place` (x share,
  y share from the top, depth), `place_from`, `is_inside(placed, margin_x, margin_y)`, `horizon_y`.
- `scripts/camera/follow_camera_avoidance.gd` (`FollowCameraAvoidance`): `resolve(space, focus, wanted,
  frame_seconds, cut) -> Vector3` with one `cast_motion` of a sphere; share drops at once, returns with
  `exp(-avoidance_release_rate * dt)`; `get_share()`, `get_free_share()`, `reset()`. No `intersect_shape`
  check in the runtime path (the V6 test checks independently).
- `scripts/camera/follow_camera.gd` (`FollowCamera extends Camera3D`): `CONFIG_PATH`, `NEAR_M` 0.1, `FAR_M`
  1200, `avoidance_enabled`, `reduced_motion` (setter forwards to the model), `configure(config, course)`,
  `get_config()`, `get_model()`, `get_avoidance()`, `reset()`, `follow_states(...)`.
- `scripts/camera/follow_camera_config.gd` + `resources/camera/follow_camera_config.tres`: **the four pack
  values are now 7.2 m behind, 4.5 m above, FOV 62, pitch 15.5** (were 7.5 / 4.2 / 63 / 16). Reason: racer
  lower in the picture (feet y 0.747, centre 0.663, head 0.574; reference athlete centre about 0.685);
  horizon 0.269. Computed margins with them: V2 x at most 0.633, V7 far-lane hazard corner 2 m ahead x
  0.928, hazard bottom 2 m ahead y 0.655, track 10 m ahead y 0.488, 80 m ahead y 0.315. Other ten values
  unchanged. **Still to be judged on captures** (MASTER 6: "tune with in-engine screenshots").
- `scripts/app/app_context.gd`: `camera_config: FollowCameraConfig`, `reduced_motion: bool`.
- `scripts/app/game_manager.gd`: loads `FollowCamera.CONFIG_PATH` into the context; a config that does not
  load or has `problems()` is a `SHELL_FAILED` problem.
- `scripts/app/race_screen.gd`: `_camera: FollowCamera` (configured from the context), `_process(delta)`
  passes `delta` only while `_driver.auto_advance`, `refresh_view(frame_seconds: float = 0.0)` calls
  `_camera.follow_states(before.motion, now.motion, fraction, _setup.config.tick_seconds(),
  frame_seconds)` and copies `context.reduced_motion`; `start_race` calls `_camera.reset()`.
- `scripts/capture/race_capture.gd`: calls `_screen.refresh_view(tick_seconds)` after every
  `driver.advance(tick_seconds)`; result line reads the four values from `get_camera().get_config()`;
  `LABEL_TEXT` no longer names the camera as a stand-in.
- `tests/app/test_race_screen.gd`: camera part of the "drawn between the last two ticks" test rewritten for
  `FollowCamera`; new test `test_the_camera_runs_on_the_interval_that_the_owner_of_the_driver_hands_over`.
- Session 1 files still valid: `scripts/camera/damped_spring.gd`, evidence `COMMANDS.md` sections 1 to 3.

### Not done yet
Everything below "Exact next action". `scripts/camera/chase_camera.gd(.uid)` and
`tests/camera/test_chase_camera.gd(.uid)` still exist, compile and pass; nothing uses `ChaseCamera` any
more: they go into `delete_files` of the structured output.

## Facts found (do not re-derive)
- Racer motion at 60 Hz: lane change linear, 10 ticks (2.2 m, 13.2 m/s), `max_queued_lane_shifts` 1 (a
  press during a change queues one more: a sweep is continuous if the next press comes while changing);
  jump apex 1.5 m, air 0.6 s; slide 0.7 s, `height` 0, `low_profile`; acceleration reaches the base speed
  exactly after about 1.05 s (about 10 m at 12 m/s, 15 m at 18 m/s). Minor hit halves the speed, position
  continuous. Major hit (only proxy 202, the scheduled blocker of row 424, lane 2): stop, 1.2 s, then put
  into a free lane within ONE tick (`s` unchanged). Fall (gap proxy 142, row 300 lane 2; anchor 290 m lane
  2): put BACK along the route, then 1.5 s wait. A proxy id is `(row index + 1) * 10 + lane`.
- The driver draws one tick late: state `i` (after `i` steps) is drawn exactly at `t = (i + 1) * tick`;
  a frame at time `t` has `n = floor(t / tick + 1e-9)`, `previous = states[n - 1]`, `current = states[n]`,
  `fraction = t / tick - n`.
- Course rows (lane 0..4, `.` free): 40 `..L..`, 60 `.O.O.`, 80 `B...B`, 100 `..O..`, 120 `LL.LL`,
  140 `.B.B.`, 160 `O.L.O`, 180 `..B..`, ... 300 `..G..`, ... 400 `L...L`, 420 `.O.O.`, 424 `..T..`.
  L 0.6 m high, O 1.0 to 3.0 m, B and T 3.0 m high, boxes 2.0 m wide; gate beams 6.0 to 6.5 m, posts
  outside lateral 6.4 m: on the greybox course the avoidance never has to act.
- Projection (pitch p, T = tan(half FOV), D behind, H above, point `a` m ahead at height h, d = a + D):
  depth = d cos p + (H-h) sin p; up = d sin p - (H-h) cos p; y = 0.5 - up/(2 T depth);
  x = 0.5 + offset/(2 T (16/9) depth); horizon y = 0.5 - tan p/(2 T).
- Reference `17_live_race.png`: horizon 0.40, athlete 0.48 to 0.89 of the height: NOT reachable inside the
  ranges of MASTER 6 (horizon at most 0.29; racer at most about 19 % tall). Stay inside the ranges (V1),
  record the difference in the comparison and in CAPTURES.md, call nothing final.
- Critically damped spring = weighted mean of past targets: no overshoot after a lane change or a landing.
  Expected: camera rise in a jump below 0.525 m (V3 allows 0.75); about 0.009 m left 0.5 s after landing
  (rate 10); after a single lane change 0.0002 m left after 0.5 s (rate 20).
- `tests/architecture/test_interface_document.gd` reads EVERY gdscript block of ARCHITECTURE.md: describe
  the camera classes in a table, not in a gdscript block. `scripts/camera` is already layer P.
- `tests/hygiene`: tabs, at most 100 columns (a tab counts 4), every `class_name` registered (run import).
- `tests/data/default_table.gd` is the helper for the defaults table (see `test_movement_defaults.gd`).
- Test time: the default run had 51.1 s of 60 s before this task. Camera suites must be cheap: record the
  tick states once per speed (static cache in the kit), replay short windows only.
- `tests/race/recording_pilot.gd` (`Pilot.new(course, params, seed)`, `decide(motion) -> bits`,
  `ignored`, `home_lane`) drives a racer through the course; `tests/race/race_kit.gd` has `make_setup(rate,
  slots, base_speed)`, `make_race`, `load_recording`.

## Design for what is left
1. `tests/camera/camera_kit.gd` (helper, `extends RefCounted`, static cache per speed): one race per speed
   (12 and 18 m/s, `RaceKit.make_setup(0, [0], speed)`, tick rate of the data): phase 1 by state-triggered
   presses: once at base speed sweep lane 2 -> 0 -> 4 (press again while changing), wait 0.6 s, jump in
   lane 4, wait, one lane change 4 -> 3, wait, slide in lane 3, then run into the low barricade of row 120
   lane 3 (proxy 53, minor hit); phase 2: the recording pilot with `home_lane` 2 and `ignored` [142, 202]
   until the fall and the major hit are over. Store `MotionState` copies per tick and the tick of each
   event (found from state changes). Replay windows with the frame intervals 1/60, 1/120, 1/165 and a
   seeded irregular sequence (1/240 to 1/40 s) using the driver arithmetic above.
2. Suites in `tests/camera/`: V1 (+ `tests/data/test_camera_defaults.gd` citing MASTER 6 and TD-038);
   V2 (feet and volume centre in the band while on the ground; while airborne all 8 volume corners at least
   10 % of the height from every edge); V3 (rise at most half; settled = within 0.02 m from 0.5 s after
   landing / lane change; overshoot 0.05 / 0.11; slide at most 0.1); V4 (each sequence against the 1/120
   path, reference interpolated linearly, extrapolated before a cut frame; 0.05 m and 0.5 degrees);
   V5 (minor: no cut, bounded step; fall and placement: `was_cut()` in one frame, rest pose after; all 8
   corners of the drawn racer inside the viewport in every frame); V6 (`FollowCamera` in the tree,
   `StaticBody3D` boxes on layer 2: a wall beside the racer's lane and an overhead structure, awaited
   physics frames, frames stepped synchronously, camera sphere never in a box, control with
   `avoidance_enabled = false`); V7 (four corners of the surface 10 to 80 m ahead; all 8 corners of each
   hazard whose near face is 2 to 27 m ahead; on the sequences and as a static sweep over the five lanes;
   again with `reduced_motion`); `DampedSpring` against its closed form; `ViewProjection` against
   `Camera3D.unproject_position`.
3. `scripts/environment/course_visuals.gd`: one `StaticBody3D` with a `BoxShape3D` per gate post and beam
   on physics layer 2; hazards get none on purpose (the camera stands above them; a cast would hit a
   blocker beside the racer). Extend `tests/environment/test_course_visuals.gd`.
4. `scenes/capture/camera_capture.tscn` + `scripts/capture/camera_capture.gd` (pattern of
   `race_capture.gd`): running, jump apex, slide, middle of a lane change, minor, major, fall, jump apex
   with reduced motion, at 1920x1080 and 1280x720; frames for two contact sheets (jump, lane change); the
   labelled side-by-side with `17_live_race.png` (`Image.load_from_file` on the pack path, panels at least
   960 wide, labels of VISUAL_REFERENCE_MAP 4.5, "greybox, framing only"). Embedded headless test in
   `tests/capture/`.
5. Documents: ARCHITECTURE (header note, 1.1 `resources` gains `camera`, 2.3 note, 2.4 text, 4.18 row
   `ChaseCamera`, new 4.19 table of the camera classes, section 5 rows Camera, Environment, Capture
   fixtures, Application shell), TECHNICAL_PLAN new TD-038 (camera values as `| \`name\` | value |` rows;
   the camera is the second reader of the frame interval, for smoothing only; cut at a placement; never
   the words "**added** to `project.godot`"), TESTING_GUIDE (row `tests/camera`, capture commands),
   DEVELOPMENT_STATUS (Phase 01 task log row), KNOWN_ISSUES (pull-in of the avoidance is a step; reference
   framing not reachable inside the ranges; stand-in draws a placement tick in between).
6. Evidence: `COMMANDS.md` (every command with real output), `CAPTURES.md` (fields of section 4.6, each
   file opened and described), `captures/`, `comparisons/`, rendered ten-finish log (command form in
   `docs/TESTING_GUIDE.md` section 10.2; compare finish tick, fraction and hashes with
   `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`).

## Open problems
- Test time budget (about 8.9 s were free before this task; `race_capture.gd` now refreshes the view per
  tick in its embedded headless test: measure, and refresh only near a shot if it costs too much).
- A locked desktop blocks the captures and the rendered ten-finish run: hardware blocker, never headless.
- Not verified yet: any behaviour of the camera; whether Jolt sees a new `StaticBody3D` before a physics
  frame; what `cast_motion` returns when the sphere starts inside a collider.

## Exact next action
1. `tools/dev/run_tests -- --filter=tests/app`, then `--filter=tests/capture`, `--filter=tests/hygiene`,
   `--filter=tests/architecture`: repair what the swap broke.
2. Write `tests/camera/camera_kit.gd` and the suites of item 2; run `tools/dev/import`, then
   `tools/dev/run_tests -- --filter=tests/camera`; tune plan values only if a criterion fails.
3. Items 3, 4, 5, 6 in that order; full `tools/dev/import` and `tools/dev/run_tests` (under 60 s) into
   `COMMANDS.md`; update this file after each step.
