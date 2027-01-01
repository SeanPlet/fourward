# Handover: 03-route-visuals-camera (end of session 6; view suite 8/9 with --long, camera fixes done)

## DONE IN SESSION 6 (on disk; COMMANDS.md rows 43-51)
- Baseline row 44: 1058 tests green, run_msec 58810.
- scripts/camera/follow_camera_model.gd (TD-063; steps found by the new world-step measure):
  `_route_point(route, s)` replaces `_ahead_point` (beyond a branch end: merge target at lateral
  `connector_shift`); `_look_basis` blends BOTH chord ends from the route before the last crossing;
  `follow_states` no longer forces weight 1 at a connector: `_carried(previous, connector)` (lane map +
  `_drop_of`), floors in the new route's coordinates (`_read_floors`), step = start_support -
  (_support_end + carried). Row 48: every greybox camera suite passes (pinned camera capture shots too).
- tests/camera/route_view_kit.gd (lines route_technical / route_safe / route_safe_cap from committed
  scripts at 60 t/s, `technical_cap` = pilot TECHNICAL at 18 m/s pressed in process, placement_12/18 before
  blocker M; TECHNICAL_WINDOWS / SAFE_WINDOWS; `measure_view` V2/V5/V7 + world step bound; `measure_motion`
  V3) and tests/camera/test_route_view.gd (default: V1+line facts, technical 1/60 view, placement 12;
  LONG_TESTS: all windows x 4 sequences, V3, V4, boost/Overdrive, placement both speeds, V6 Jolt with
  CourseVisuals colliders + avoidance share == 1.0 (KI-048 evidence)).
- Probes (evidence only): fast_technical_probe.gd (row 45), v4_probe.gd (written, NOT run).

## OPEN (exact)
1. ONE failing long test: V4 `route_technical, merge_620, irregular against 1/120 s: 0.0826 m at
   51.560 s, 0 degrees` (limit 0.05 m). Run
   `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/v4_probe.gd`
   (prints frames > 0.03 m off with the states, lifts and laterals) and fix the model (never the limit).
   Then `tools/dev/run_tests -- --filter=camera --long` must be all green.
2. Default run time: row 50 run_msec=59747 (0.25 s margin; only failure was hygiene, now fixed in row
   51). Whole default run on the final tree NOT yet green-verified: run `tools/dev/import` then
   `tools/dev/run_tests` first; if run_msec >= 60000 move `test_v2_v5_and_v7_hold_on_the_technical_line_at_
   12_mps_in_frames_of_one_60th` to LONG_TESTS (keep V1 + placement in default).
3. KI-067: `tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd` (greybox ramp head y
   with the new support rule); update KI-067.
4. Stand-in (scripts/racers, out of scope) still draws a connector tick at its later state: KI note.
5. Captures (scripts/capture + scenes/capture phase03 fixture, label "temporary greybox", 1920x1080,
   1280x720, 2560x1080: split, elevated branch, grind, transfer, drop, S-curve, shortcut, KI-050
   placement (race_at before M lane 2)); verify face winding; comparison sheets vs pitch page 8 and
   01_player_perspective.png; CAPTURES.md; rendered runs `--course=phase03 --script-runs=2` and greybox ten
   (tick 3794).
6. Docs: TD-063 in docs/TECHNICAL_PLAN.md (look chord, carried connector state, look-ahead constants are
   code not data because tests/data is out of scope), KI-048 (share 1.0 in every frame of every window:
   the avoidance never acts on the Phase 03 course), KI-050, KI-067, KI-074, KI-077, KI-080,
   ARCHITECTURE, DEVELOPMENT_STATUS, README (`tools/dev/godot -- --course=phase03`).

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620. Swings 75-135,
  190-216, 428-454. Main elevation: up 414-426 to 3.2, deck to 478, down to 0 at 494, landing 494-508.
  Route 1: 3 lanes 261.69 m, fork main 190 lanes 2-4 -> 0-2, merge -> main 454. Route 2: 2 lanes 64 m,
  fork main 544 lanes 0-1, merge main 620. Rails route 1 (0.8 m): 4801, 5801, 5802; transfer 164.85.
  Major blocker M main lane 2 469.5-470.5. No DROP connector. Pins at 60: technical finish 3386, safe 3594.
- Route view suite costs ~17 s with --long; default part adds ~0.6-0.9 s (estimate from row 50 vs 44).
- Tools: single wrapper commands; new class_name needs `tools/dev/import`; hygiene 100 columns (tab 4).
