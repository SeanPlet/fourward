# Handover: 03-traversal-feedback (session 1)

## Goal
Phase 03 feedback: GRIND / rail-transfer / route-transition callouts, rail lean + grind sparks, draft
indicator (only while a draft accrues; off with reduced effects), HUD progress bound to the shared
mapped progress (no jump at a merge), F5 read-out with grind and draft state, FLOW effects of one racer
in <= 3 MultiMeshInstance3D (KI-071), before/after captures with pixel diffs, draw calls before/after
in an editor-binary smoke run of the stress corridor, captures at 1920x1080, 1280x720, 2560x1080 beside
pitch p7 (RAIL GRIND panel) and 17_live_race.png, KI-071 updated, import + tests green, run_msec < 60 s.

## State at the end of session 1
DONE (green: tools/dev/import exit 0; tools/dev/run_tests exit 0, 150 suites, 1061 tests,
failed=0, run_msec=58186; evidence COMMANDS.md section 1):
- `scripts/racers/racer_effects.gd`: `enum Layout { PER_SHAPE, MERGED }`, `var layout`
  (default PER_SHAPE = the Phase 02 code path, unchanged). MERGED builds three MMI nodes
  `MERGED_NAMES` "Sparks" (merged_mesh(tier_meshes()), spark_cap instances, shader
  racer_effect_spark_merged.gdshader: shape index in UV2.x per vertex, instance shape in colour
  alpha = 0.25 x tier index, ALPHA = fade), "Pips" (merged_mesh(cube, prism, diamond, ring),
  3 instances, racer_effect_pip_merged.gdshader, shape in INSTANCE_CUSTOM.x), "Streaks"
  (PlaneMesh, trail_cap + accent_cap, fade shader; accent instances first, then trail).
  `_draw_merged` composes the buffers from the model's per-tier / trail / accent data only when a
  version moved; `_part_counts` lets `get_drawn_count(<Phase 02 node name>)` answer in MERGED
  (`PART_NAMES`); `get_multimesh_nodes()` lists the MMI children.
- `scripts/app/race_screen.gd`: its RacerEffects uses Layout.MERGED (the capture fixtures that use
  the race screen's effects get MERGED too; the benchmark keeps PER_SHAPE).
- New shaders in assets/effects (their .uid files were made by the import).
NOT VERIFIED YET: MERGED pictures (no rendered capture yet: the vertex collapse relies on COLOR.a
holding the instance colour alpha in vertex(); if sparks vanish in a capture, move the test to the
fragment with a flat varying of UV2.x and `discard`), no MERGED test yet, no draw-call run yet.

## Facts found (do not re-read)
- Events (scripts/race/race_events.gd): rail grind grant = `perfect_action` tag `rail_grind`, magnitude
  = rail id. Perfect route transition = `perfect_action` tag `route_transition`, magnitude = id of a
  `RailTransfer` (course.rail_transfers, field `id`) OR of a technical `RouteConnector.transition_id`
  (one id name space per course). So: magnitude in course.rail_transfers ids -> RAIL TRANSFER
  callout, else ROUTE TRANSITION callout. Other events: transfer_started, grind_started (tags jump,
  route, transfer), grind_ended (completed, hop, transfer, minor, major), draft_started (started),
  draft_ended (capped, out_of_range, other_route, other_level, wall, finished). Draft points are
  flow_granted with 2 tags (paid/meter_full, then `draft`).
- DraftState (scripts/flow/draft_state.gd): draft_ticks (>0 while in range), accrual, encounter_flow,
  outside_ticks, points_total, verdict. "Accrues" = draft_ticks >= delay ticks
  (FlowConfig.draft_delay_seconds via SimulationConfig.seconds_to_ticks) and encounter_flow <
  FlowConfig.draft_encounter_cap_flow (= between draft_started and draft_ended). Only races with
  rivals have drafts.
- GrindState (scripts/movement/grind_state.gd): rail_id, transfer_id, entry_tick, exit_rail_id,
  exit_kind, jump_tick, transition_id; is_grinding(). MotionState.Mode.GRINDING while on a rail.
- HUD: scripts/ui/hud_callout_model.gd (enum Kind {PERFECT_DODGE, PERFECT_SLIDE, TRICK,
  CLEAN_LANDING, GOLD_STEP}, KIND_COUNT 5, TEXT_KEYS, EVENT_TAGS, kind_of(event) static),
  hud_callout_row.gd (ICON_STYLES theme style names per kind: callout_dodge/slide/trick/landing/gold),
  hud_callout_stack.gd, race_hud.gd (configure(course, simulation, config, roster, flow);
  begin_race connects observers; show_state -> _model.update, _flow.update, _overlay.show_state).
  Progress: hud_view_model.gd update() uses racer.stage_index/stage_progress ->
  HudFormat.course_progress(_course, stage, stage_progress) -> progress_changed; HudProgressBar
  draws it. TODO: bind to the shared mapped progress of RacerState (grep RacerState / RaceCourse for
  "mapped"; KI-079 mentions "the mapped progress of RacerState").
- Effects: scripts/racers/racer_effects.gd builds 9 MMI nodes: SparksTier1-3 (BoxMesh, PrismMesh
  size (1,1,0.35), SphereMesh radial 4 rings 2; spark ShaderMaterial), PipsTier1-3 + PipsUnlit (torus
  inner 0.3 outer 0.5 rings 12 segs 6; StandardMaterial3D unshaded, vertex colour albedo, alpha,
  cull disabled), Trail + Accent (PlaneMesh 1x1, fade ShaderMaterial). Shaders:
  assets/effects/racer_effect_spark.gdshader (blend_mix, depth_draw_opaque, cull_disabled,
  unshaded, world_vertex_coords; INSTANCE_CUSTOM = velocity xyz + birth w; ALPHA = COLOR.a * fade),
  racer_effect_fade.gdshader. Model scripts/racers/racer_effects_model.gd: per-tier spark buffers
  (STRIDE 20 floats: 12 transform, 4 colour, 4 custom), versions, born writes (KI-071).
  Config scripts/racers/racer_effects_config.gd + assets/effects/racer_effects.tres (caps 24/6/20/20).
- SCOPE CONFLICT: scripts/benchmark/bench_stress_actors.gd (out of scope) reads the nine node names
  (FLOW_EFFECT_NODES, PHASE02_EFFECT_PARTS, get_node(name) as MultiMeshInstance3D .multimesh,
  get_instance_cap, RacerEffects.PIP_NAMES); tests/benchmark/test_bench_flow_corridor.gd (out of
  scope, DEFAULT run) checks nodes 40 via BenchCensus, get_node("Trail"/"Accent").visible, drawable
  [96,96,96,4,8,12,12,80,80], and that resources/benchmark/stress_racer_effects.tres differs from the
  shipped config ONLY in spark_rate_hz, spark_idle_rate_hz, trail_interval_seconds (so any new
  RacerEffectsConfig field must have shipped value == script default; no layout flag in the config).
  resources/benchmark/budget_phase02_flow_additions.json names the nine nodes too.
  DECISION: RacerEffects gets `layout` (enum PER_SHAPE = the nine Phase 02 nodes, DEFAULT, kept only
  for the benchmark until task 03-phase03-performance switches it; MERGED = three nodes). RaceScreen
  (scripts/app/race_screen.gd line 85) and the capture fixtures set MERGED before configure. Report
  this in KI-071, the TD entry and the structured output (next_action for task 03-phase03-performance).
- scripts/capture/flow_capture.gd reads get_drawn_count of the nine names (lines 554-568): keep
  get_drawn_count(legacy name) working in MERGED via per-part counters.

## Design for MERGED (KI-071)
- "Sparks": one ArrayMesh combining cube, prism, diamond and a grind shape, each vertex tagged with
  its shape index (CUSTOM0 or UV2). Instance shape code in the instance colour alpha (sparks are born
  with alpha 1, so the shader uses ALPHA = fade, identical); vertex shader collapses vertices of other
  shapes to one point (zero-area triangles). Instance count = spark_cap + grind cap. Instance order:
  tier 1, 2, 3, grind (compose from the model's tier buffers only when a version moved).
- "Pips": combined cube/prism/diamond/torus mesh, use_custom_data with custom.x = shape; ShaderMaterial
  unshaded ALBEDO = COLOR.rgb, ALPHA = COLOR.a, cull_disabled, blend_mix; instance_count 3 (at most
  three pips are drawn at once: lit + unlit = 3).
- "Streaks": trail + accent in one multimesh (same PlaneMesh + fade shader): accent instances first,
  then trail (trail drawn over the band). Instance count trail_cap + accent_cap.
- Pixel differences only where transparent instances of different former multimeshes overlap (draw
  order); measure with before/after captures of the Phase 02 states (flow_capture fixture) and explain.

## Other parts (plan)
- Grind sparks: new pool in RacerEffectsModel, own cap (e.g. 16, reduced 4) and palette colour,
  emitted while motion.mode == GRINDING at the rail contact; tests over the committed technical script
  (resources/maps/phase03_scripts/, task 03-route-runs) in tests/racers: caps held, lean bounded.
- Lean: RacerVisual (scripts/racers/racer_visual.gd) leans the model while GRINDING (bounded angle,
  smoothed), existing clips only (RacerClipSelector).
- Draft indicator: small HUD chip near the FLOW panel (outside centre corridor x .25-.75, y .2-.8),
  shown only while the local draft accrues, hidden with reduced effects; assign only on change.
- F5: scripts/debug/skill_readout.gd: add grind (rail, transfer, exit, transition) and draft
  (verdict, ticks, encounter, points) lines; tests/debug/test_state_readout.gd.
- Callout kinds appended: GRIND, RAIL_TRANSFER, ROUTE_TRANSITION; text keys in
  scripts/ui/ui_text_catalog.gd; three new theme styles in scripts/ui/ui_theme.gd.
- Smoke run of draw calls: probe script (not test_*.gd) in tests/racers run with
  `tools/dev/capture res://tests/racers/<probe>.gd`: build BenchStressCorridor preset stress_flow,
  record RenderingServer.get_rendering_info(RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME) with PER_SHAPE,
  then switch each actors.flow_effects entry to MERGED, then effects hidden.
- Test time: default run ~59.5 s already (KI-066): make room before adding suites (rule 5 long run).
- Docs: new TD entry (check next free TD number), KI-071, KI-075 item (4), KI-076 item (1),
  FLOW_SYSTEM 19/20.12/21.9, ARCHITECTURE, DEVELOPMENT_STATUS task log row.

## Next action (session 2)
1. Add a test of MERGED to tests/racers/test_racer_effects.gd: <= 3 MultiMeshInstance3D; over the
   same frames as a PER_SHAPE twin, get_drawn_count of every PART_NAMES entry equal; the merged
   buffers equal the concatenated per-part data (alpha patched); caps (instance counts) equal the
   sums. Keep the suite cheap (default run is at ~58.2 s).
2. Rendered before/after captures of the Phase 02 effect states: the FLOW capture fixture
   (scripts/capture/flow_capture.gd, run with tools/dev/capture; look at how task
   02-flow-hud-feedback ran it in its evidence COMMANDS.md) once with PER_SHAPE (temporarily, or a
   fixture switch) and once with MERGED; pixel-diff script; explain differences (draw order of
   transparent parts).
3. Draw-call smoke run probe (tests/racers/probe_*.gd, not test_*), PER_SHAPE vs MERGED.
4. Then the grind sparks, the lean, the callouts, the draft indicator, the progress binding, F5,
   the Phase 03 captures, the docs.
