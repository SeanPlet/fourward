# Handover: 03-route-visuals-camera (session 7; camera --long all green; captures next)

## DONE IN SESSION 7 (on disk; COMMANDS.md rows 52-55)
- Baseline row 53: 1061 tests green, run_msec 59396 (0.6 s margin).
- V4 fixed in scripts/camera/follow_camera_model.gd: `_cross` moves the lateral target by
  `shift * lateral_follow_share`; a crossing frame follows `previous` on the old route up to the tick
  boundary and crosses there (also at fraction 0; `crossing` flag); a frame that passed over the
  crossing pair replays it first (`_skipped_connector`, `_last_current`, `_last_fov`).
  Row 55: `tools/dev/run_tests -- --filter=camera --long` 64/64 green (route view 17485 ms).
  Log: evidence `logs/camera_long_session7.txt`.
- KI-067 probe run (`tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd`, exit 0, log
  `logs/ki067_launch_view_probe_session7.txt`): ramp_y 0.574..0.747 = flat_y in every sequence at 12 and
  18 m/s, inside the band 0.55..0.85 -> KI-067 RESOLVED (docs step must record it; add COMMANDS.md row 56).
- Not yet run on the final tree: whole default run (`tools/dev/import` then `tools/dev/run_tests`).
- Capture fixture WRITTEN and headless-GREEN (COMMANDS.md rows 57-58): scripts/capture/route_capture.gd,
  scenes/capture/route_capture.tscn, tests/capture/test_route_capture.gd (default: refusals; LONG: the
  headless run, 10 shots p01-p10 all check=ok, p09 0 cuts, p10 1 cut; suite 2451 ms). Imported.
  The design below is what the file does. NOT yet done: rendered captures, CAPTURES.md.

## FIRST STEPS OF SESSION 8 (exact)
1. `tools/dev/import`, then `tools/dev/run_tests` (default; record run_msec; the new suite adds one
   cheap default test; if run_msec >= 60000 move
   `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` of
   tests/camera/test_route_view.gd into its LONG_TESTS and fix its header comment).
2. Rendered captures, three runs (the command under "Commands" below) at 1920x1080, 1280x720,
   2560x1080; Read every PNG in captures/ and comparisons/, describe each in CAPTURES.md (what it
   shows, differences to the references; face winding of the greybox visible?).
3. Then "OPEN AFTER THE FIXTURE" below.

## DONE EARLIER (sessions 1-6)
- Camera TD-063 (look chord, carried connector state, support/floors), RoutePieces + CourseVisuals drawing
  of routes, F3 route display (RouteLines), `--course=phase03` seam (GameManager, AppContext, RaceScreen
  previews, ScriptedRaceRuns), offscreen marker place, tests/camera/route_view_kit.gd + test_route_view.gd
  (default: V1 + technical 1/60 + placement 12; LONG: the rest), tests/environment/test_route_visuals.gd.

## THE CAPTURE FIXTURE (written in session 7; this is its design)
- Shell: load res://scenes/app/game_manager.tscn, `user_args = UserArgs.new(["--course=phase03"])`,
  `embedded = true`; driver `auto_advance = false`; each tick `driver.advance(ts)` +
  `_screen.refresh_view(ts)`, count `camera.get_model().was_cut()`.
- Args: --out-dir (required, res://), --cmp-dir (optional), --commit (default unknown). Lines
  ROUTE_CAPTURE_SHOT / ROUTE_CAPTURE_COMPARISON / ROUTE_CAPTURE_RESULT. Label in-engine:
  "TEMPORARY GREYBOX: Phase 03 course drawn from data, placeholder racer | not production art".
- Passes: 0 route_technical, 1 route_safe (resources/maps/phase03_scripts/), 2 placement (empty
  RaceInputScript with route_safe slot/seed/recorded_speed_mps; step until phase RACING and tick >
  start_tick; restore (CanonicalWriter: write_s32(RaceSimulation.snapshot_version_of(n)) +
  state.write_to) the racer: route 0, s = standing major proxy s_min - 10, lateral lane_center(2),
  lane_from/to 2, forward_speed kept, stage_index = checkpoints_passed = count(course.checkpoints <= s);
  same in the planning sim; then camera.reset() and 2 ticks before counting cuts).
- Stateless rules (plan = first tick each holds; the drawn state re-checked):
  p01 route-split: route 0, first fork (kind FORK, from_route 0, min from_s=190) from_s-12 <= s <= from_s;
  p02 elevated-branch: route 1, profile at top (3.2), GROUNDED, s >= deck start (38) + 2;
  p03 rail-grind: GRINDING and s >= rail(grind.rail_id).start_s + 4; p04 rail-transfer:
  grind.transfer_id != GrindState.NONE and vertical_speed <= 0; p05 drop: route 0,
  ramp.lip_s - 6 <= s < lip_s (course.opportunity_set.launches[0].ramp, lip 494); p06 risky-shortcut:
  route 2, s >= 16; p07 route-display: rule of p02 with the debug display on
  (`debug_tools.call(&"set_collision_display_visible", true)`, off for every other shot);
  p08 s-curve (pass 1): route 0, s >= second fork from_s (544) + 20; p09 major-hit (pass 2): recovery
  MAJOR; p10 placement (pass 2): recovery NONE, s >= major.s_min - 1, |lateral - lane_center(2)| > half
  lane; exactly 1 cut on the way to p10, 0 for every other shot.
- Comparison (cmp-dir): one sheet per reference: Fourward_Development_Pack_V5_3/references/approved_pitch/
  page-08.png (slug page-08) and references/01_player_perspective.png (slug 01-player-perspective);
  file `cmp_p01-p02_<slug>_<w>x<h>.png`; panels 960x540: reference (scaled to height, centred crop/pad,
  VISUAL_REFERENCE_MAP 4.5) + p01, notes + p02; in-engine panels fitted uniformly (letterbox at 21:9;
  2560x1080 is a layout check per VRM 4.1, say so on the sheet); labels "REFERENCE (concept art, not
  in-engine): <file>" and "IN-ENGINE: 03-route-visuals-camera <id> <commit> <w>x<h> seed <n>"; text
  "first greybox evidence only; C08 and E02 stay Phase 08 acceptance".
- Test tests/capture/test_route_capture.gd: default = refusals only (cheap); LONG = headless run
  (RESULT line shots=10 saved=0 failed_checks=0, plan ticks >= 0 and ordered).
- Commands: `tools/dev/import`; `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution
  1920x1080 -- --out-dir=res://development/autonomy/evidence/03-route-visuals-camera/captures
  --cmp-dir=res://development/autonomy/evidence/03-route-visuals-camera/comparisons --commit=88965f9+uncommitted`
  (then 1280x720, 2560x1080); open every PNG with Read and describe it in CAPTURES.md.

## OPEN AFTER THE FIXTURE (in order)
1. Rendered runs: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race
   --course=phase03 --script-runs=2 --out=res://development/autonomy/evidence/03-route-visuals-camera/
   rendered_phase03_runs.jsonl` (pins: safe 3594 hash 2065c226dd4e67a6, technical 3386 hash
   7b220ce95c8d8d35) and the same with `--script-runs=10` (no --course) -> rendered_greybox_runs.jsonl
   (finish tick 3794 each, hashes as tests/race/test_recorded_scripts.gd).
2. Docs: TD-063 in docs/TECHNICAL_PLAN.md (+ V4 crossing rule), KNOWN_ISSUES lines 418 KI-048 (avoidance
   share 1.0 in every frame of every window: no pull-in on the Phase 03 course), 420 KI-050 (capture
   p10), 430 KI-067 (RESOLVED, log above), 435 KI-074, 438 KI-077, 441 KI-080, register J (line 634+);
   stand-in draws a connector pair at its later state (scripts/racers out of scope) as a KI note;
   ARCHITECTURE, DEVELOPMENT_STATUS, README (`tools/dev/godot -- --course=phase03`).
3. Final: `tools/dev/import`, `tools/dev/run_tests` (< 60000 ms; if over, move
   `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` of
   tests/camera/test_route_view.gd into LONG_TESTS), `tools/dev/run_tests -- --long` once for evidence.

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620. Main up 414-426 to
  3.2 (terrace), merge of route 1 at 454 on the terrace, marked drop deck lanes 1-3 478-494 (lip 494,
  3.2 m above the ground), landing 494-508. Route 1: 3 lanes 261.69 m, fork main 190 lanes 2-4 -> 0-2,
  level to 26 m, ramp, deck 3.2 from 38 m, merge -> main 454. Route 2: 2 lanes 64 m, fork main 544
  lanes 0-1, merge main 620. Rails route 1: 4801, 5801, 5802; transfer 5851 at 164.85.
  Standing major blocker M main lane 2. No DROP connector. Pins at 60: technical 3386, safe 3594.
- Tools: single wrapper commands; new class_name needs `tools/dev/import`; hygiene 100 columns (tab 4).
