# Handover: 03-traversal-feedback (after session 2, context checkpoint)

## Goal
Phase 03 feedback: GRIND / rail-transfer / route-transition callouts, rail lean + grind sparks, draft
indicator (only while a draft accrues; off with reduced effects), HUD progress bound to the shared
mapped progress (no jump at a merge), F5 read-out with grind and draft state, FLOW effects of one racer
in <= 3 MultiMeshInstance3D (KI-071), before/after captures with pixel diffs, draw calls before/after
in an editor-binary smoke run of the stress corridor, captures at 1920x1080, 1280x720, 2560x1080 beside
pitch p7 (RAIL GRIND panel) and 17_live_race.png, KI-071 updated, import + tests green, run_msec < 60 s.

## State (verified at the start of session 2, no code changed in session 2 yet)
- `tools/dev/import` exit 0. `tools/dev/run_tests` exit 0: 150 suites, 1061 tests, failed=0,
  run_msec=58284 (ONLY ~1.7 s HEADROOM; new tests must be cheap, reuse races, or go to LONG_TESTS
  by rule 5 with a default-run proof kept).
- Session-1 code present (uncommitted): `scripts/racers/racer_effects.gd` (Layout PER_SHAPE default /
  MERGED = "Sparks","Pips","Streaks"), `scripts/app/race_screen.gd` (MERGED), shaders
  `assets/effects/racer_effect_spark_merged.gdshader`, `racer_effect_pip_merged.gdshader`.
  MERGED still has NO test, NO rendered capture, NO draw-call run.

## Facts found (do not re-read)
- Events: rail grind grant = `perfect_action` tag `rail_grind`, magnitude = rail id. Perfect route
  transition = `perfect_action` tag `route_transition`, magnitude = id of a `RailTransfer`
  (course.rail_transfers[].id) -> RAIL TRANSFER callout, else (technical RouteConnector.transition_id)
  -> ROUTE TRANSITION callout. Also transfer_started, grind_started, grind_ended, draft_started,
  draft_ended; draft points = flow_granted with tags (paid/meter_full, `draft`).
- DraftState: draft_ticks, accrual, encounter_flow, outside_ticks, points_total, verdict. "Accrues" =
  draft_ticks >= FlowConfig.draft_delay_seconds ticks and encounter_flow < draft_encounter_cap_flow.
- GrindState: rail_id, transfer_id, entry_tick, exit_rail_id, exit_kind, jump_tick, transition_id;
  is_grinding(); MotionState.Mode.GRINDING.
- HUD callouts: `scripts/ui/hud_callout_model.gd` (Kind enum 5 kinds, KIND_COUNT 5, TEXT_KEYS,
  EVENT_TAGS, `kind_of(event)` static: perfect_action tags index < GOLD_STEP; gold via
  powerstep_qualified). `hud_callout_row.gd` ICON_STYLES (callout_dodge/slide/trick/landing/gold).
  Styles live in `resources/ui/fourward_theme.tres` (StyleBoxFlat sub-resources + lines
  `FourwardStyles/styles/<name>`); palette purple = Color(0.65882355,0.33333334,0.96862745).
  Existing shapes: dodge yellow slash skew .6; slide pink flat bar (expand top/bottom -9); trick cyan
  disc (radius 13); landing pale square + white bottom border 6; gold yellow backslash skew -.6 + white
  border 3. PLAN new: callout_grind = purple thin bar slanted by skew.y (e.g. Vector2(0,-0.45),
  expand top/bottom -9, radius 4); callout_transfer = two purple vertical bars (draw_center false,
  border left/right 6); callout_route = cyan rhombus-like (skew (0.5,0.5)?) + white border 2. Labels
  "GRIND", "RAIL TRANSFER", "ROUTE TRANSITION" (keys in scripts/ui/ui_text_catalog.gd).
  Pitch p7: RAIL GRIND heading purple, purple/pink sparks at the shoe on a golden rail.
  08 s6: "grind: compact confirmation text with small icon and audio cue".
- HUD progress: `scripts/ui/hud_view_model.gd` update() uses stage_index/stage_progress ->
  `HudFormat.course_progress`. Bind instead to `RacerState.mapped_progress` (metres of route 0,
  continuous across fork/merge/drop by RouteGraph knots; gate knots = route-0 gate s):
  progress = clamp(mapped_progress / course.finish_s, 0, 1); emit only on change. Update
  `tests/ui/test_hud_view_model.gd::test_the_progress_is_the_stage_progress_of_the_real_course`
  (set racer.mapped_progress = case[2]). HudFormat.gate_share unchanged.
- Phase 03 course + scripts: `tests/track_generation/route_run_kit.gd` (RouteKit.course(),
  load_recording("route_technical"), setup_for(recording, rate), play/prepare; routes of technical
  [0,1,0,2,0]; `way_of`, `progress_marks`). Scripts in resources/maps/phase03_scripts/.
  Shell: `tools/dev/godot -- --run=race --course=phase03` (GameManager COURSE_PHASE03).
- Benchmark (out of scope) reads the nine PER_SHAPE node names and counts 40 nodes for 4 racers
  (tests/benchmark/test_bench_flow_corridor.gd): PER_SHAPE must get NO new child node -> grind sparks
  are drawn in MERGED only (document it; next_action for 03-phase03-performance: switch the harness).
  Any new RacerEffectsConfig field: .tres value == script default (stress_racer_effects.tres diff).
- Precedent for before/after pictures: `development/autonomy/evidence/02-phase02-performance-fix1-2/
  capture_effects.gd` (4 racers, stress effects, fixed step 1/450 s, frames 400/1250/2350/3290,
  1280x720, `tools/dev/capture <script> --resolution 1280x720 -- --label=x`) and `compare_images.gd`
  (IMAGE_DIFF lines). Copy both into my evidence folder with `--layout=per_shape|merged`.
  Probe precedent `tests/racers/probe_effects_cost.gd` (SceneTree script, not a test).
- Race screen: effects made in `_ready` (layout set there), configured in `start_race`.
  Capture fixtures: scripts/capture/hud_capture.gd (base), flow_capture.gd (FLOW shots; args
  --out-dir --cmp-dir --commit --log --shots), run by `tools/dev/capture res://scenes/capture/
  flow_capture.tscn --resolution WxH -- ...`.

## Done in session 2
- Step 1 DONE: `RacerEffects.get_merged_buffer(name)` + test
  `test_the_merged_layout_draws_the_instances_of_the_nine_multimeshes_with_three` (passes; evidence
  COMMANDS.md 2.2; suite 445 ms filtered). When grind sparks are added, update its cap check of
  "Sparks" (spark_cap + grind cap) and `_check_merged_data` (grind sparks after tier 3).

- Before/after pictures: `development/autonomy/evidence/03-traversal-feedback/capture_effects.gd`
  (`--label --layout=per_shape|merged`, 1280x720, frames 400/1250/2350/3290 into
  `captures/phase02_effects_<label>/`) and `compare_images.gd` (diffs into
  `comparisons/phase02_effects_diff/`). Result (COMMANDS.md 2.3): drawn counts identical; frames 400
  and 1250: 0 px differ; Overdrive frames 2350/3290: 33389 / 32397 px differ (max level 162, box
  y 460-719) = accent bands vs trail streaks overlap order inside "Streaks" (MERGED draws bands then
  streaks; PER_SHAPE let the renderer sort the two multimeshes).

## Next actions (in order)
0. FIRST: fix the Streaks order. Open `captures/phase02_effects_per_shape/frame_2350.png` and the
   merged one to see which is on top; in `RacerEffects._draw_merged` put the parts in the order that
   PER_SHAPE drew (likely streaks first, then bands: swap the two appends), re-run both commands of
   COMMANDS.md 2.3 (merged capture only + compare), record. Update the test
   `_check_merged_data` order and the class/shader comments ("bands, then streaks") if swapped.
   Target: 0 px or a few edge pixels, explained in COMMANDS/CAPTURES.
2. Grind sparks: model pool (own cap e.g. 16/4 reduced, config fields with .tres == default), emitted
   while motion.mode == GRINDING; own shape index 3 in the merged spark mesh; palette purple.
3. Rail lean in scripts/racers/racer_visual.gd (bounded, smoothed, existing clips).
4. Callouts (3 kinds), draft indicator (HUD chip near FLOW panel, reduced -> hidden), progress binding,
   F5 (scripts/debug/skill_readout.gd + tests/debug/test_state_readout.gd).
5. One technical-race test in tests/racers (caps + lean) and one on the Phase 03 course for progress.
6. Evidence: capture_effects/compare_images (before/after), draw-call probe on the stress corridor
   (PER_SHAPE vs MERGED: replace actors.flow_effects entries with MERGED ones), Phase 03 capture
   fixture at 3 sizes with comparison sheets vs page-07.png and 17_live_race.png, CAPTURES.md.
7. Docs: new TD entry (next free number after TD-063: check), KI-071, KI-075 (4), KI-076 (1),
   FLOW_SYSTEM, ARCHITECTURE, DEVELOPMENT_STATUS task log row; COMMANDS.md.
