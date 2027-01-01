# Handover: 03-traversal-feedback (end of session 3, stopped at 76 % context by SUPERVISOR)

## Goal
Phase 03 feedback: GRIND / RAIL TRANSFER / ROUTE TRANSITION callouts, rail lean + grind sparks, draft
indicator (only while a draft accrues; off with reduced effects), HUD progress bound to the shared
mapped progress (no jump at a merge), F5 read-out with grind and draft state, FLOW effects of one racer
in <= 3 MultiMeshInstance3D (KI-071), before/after captures with pixel diffs, draw calls before/after
in an editor-binary smoke run of the stress corridor, captures at 1920x1080, 1280x720, 2560x1080 beside
pitch p7 (RAIL GRIND panel) and 17_live_race.png, KI-071 updated, import + tests green, run_msec < 60 s.

## Budget facts
- Default run was 58.3 s of 60 s (run_msec) before this task. New default-run tests must be cheap.
  Whole-race tests go in `LONG_TESTS` (docs/TESTING_GUIDE.md s5 rule 5) with a default-run
  counterpart; run them with `tools/dev/run_tests -- --long --filter=<suite>` as evidence.
- Benchmark harness (out of scope) needs PER_SHAPE = 9 nodes/racer unchanged, and
  `_differing(shipped, bench effects)` == only the 3 clocks -> RacerEffectsConfig fields added here
  are script defaults only, never written into any .tres.

## DONE (uncommitted, on disk; evidence COMMANDS.md 3.1, 3.2)
1. Streaks order fixed; merged vs per_shape Phase 02 captures 0 px differ at 4 frames (3.1).
2. Grind sparks (config defaults: cap 16, reduced 4, 40 Hz, 3.0 m/s, 0.12 m, 0.03 m, pink; model pool
   `EFFECT_GRIND_SPARKS` not in EFFECTS; `write_grind_instances(color)`; MERGED "Sparks" = tier
   sparks then grind sparks, star shape 3 alpha 0.75, part "GrindSparks"; PER_SHAPE none).
3. Rail lean: `scripts/racers/racer_lean.gd` (RacerLean, MAX 16 deg cap, eased 0.12 s) applied by
   `racer_visual.gd` (`get_drawn_roll()`, `get_lean()`). No test yet.
4. Callouts: Kind GRIND, RAIL_TRANSFER, ROUTE_TRANSITION (KIND_COUNT 8), `set_transfer_ids`,
   `transfer_ids_of(course)` (RaceHud.configure calls it), theme styles callout_grind/transfer/route,
   texts. tests/ui/test_flow_hud.gd extended and PASSING.
5. Draft indicator: `scripts/ui/hud_draft_indicator.gd` (events draft_started/draft_ended of the
   local racer; reduced effects hides; log key &"draft"; label key &"draft_label"), theme style
   draft_mark, RaceHud creates it in `_ready` (bottom-left, right of the FLOW panel + space_m),
   `get_draft_indicator()`, set_reduced_effects hides it. NO TEST YET.
6. Progress: `HudFormat.mapped_share`, HudViewModel progress = mapped share (signal on change,
   `_progress_known`), test_hud_view_model + test_race_hud source + hud_capture expectation
   updated; tests/ui all green (29 tests).

## NEXT ACTIONS (in order)
1. Add `res://scripts/ui/hud_draft_indicator.gd` to the file list of tests/ui/test_ui_theme.gd
   (line ~32, no colour literal check) if that list names HUD files.
2. New suite tests/ui/test_traversal_hud.gd (cheap): (a) DraftKit.pair(60, 5.0)
   (preload tests/flow/draft_kit.gd) with a RaceHud (set_up as test_flow_hud), bus.publish_all of
   each step; every tick indicator shown == (racers[0].draft.draft_ticks >= 30 and
   encounter_flow < 12); 120 ticks, set_gap(20.0) 40 ticks, set_gap(5.0) 80 ticks; reduced hides
   while accruing; slot 1 / other race events ignored; rect outside centre corridor and inside the
   margin at the 3 sizes (RaceHudSuite.canvas_size_for), clear of FLOW panel/callouts/speed panel.
   (b) Phase 03 course (RouteKit.course() from tests/track_generation/route_run_kit.gd):
   RaceProgressTracker.new(course).mapped_progress at every connector (from_s - 0.01 on from_route,
   to_s + 0.01 on to_route) -> HudFormat.mapped_share difference <= 0.02 / finish_s + 1e-9, and via
   HudViewModel.update of a RaceState (as tests/ui/test_hud_view_model.gd `_state`).
3. F5: scripts/debug/skill_readout.gd + tests/debug/test_state_readout.gd: grind (rail, transfer,
   mode) and draft (draft_ticks, encounter FLOW, accruing yes/no).
4. tests/racers/test_traversal_effects.gd: default = synthetic lean test (cap, eases to 0 after the
   grind, transfer leans into the move); LONG_TESTS = route_technical at 60 Hz (RouteKit
   load_recording/setup_for, InputScriptPlayer as route_run_kit._run) feeding RacerEffectsModel
   (place = course.centerline_transform + to_world), RacerLean and HudViewModel: grind sparks <=
   cap, |roll| <= 16 deg, grinds seen, no HUD progress jump at route changes. Run with --long.
5. Full `tools/dev/import` + `tools/dev/run_tests` (check run_msec < 60000; if over, move the
   heaviest new test to LONG_TESTS with a default counterpart).
6. Evidence: re-run capture_effects merged + compare_images (must stay 0 px; commands in
   COMMANDS.md 3.1); draw-call probe (editor binary, stress corridor, PER_SHAPE vs MERGED, pattern
   tests/racers/probe_effects_cost.gd + `RenderingServer.get_rendering_info(
   RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)`, run via tools/dev/capture); Phase 03 capture fixture
   (grind, transfer, route transition, draft) at 3 sizes + comparison sheets vs
   Fourward_Development_Pack_V5_3/references page 7 and 17_live_race.png; CAPTURES.md.
7. Docs: TD-064 (next free) in docs/TECHNICAL_PLAN.md (grind sparks, lean, callouts, draft
   indicator, mapped progress, MERGED layout), KI-071 update with the draw calls, docs/FLOW_SYSTEM.md,
   docs/ARCHITECTURE.md, docs/DEVELOPMENT_STATUS.md; COMMANDS.md.
