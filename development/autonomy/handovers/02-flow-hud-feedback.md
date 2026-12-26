# Handover: 02-flow-hud-feedback

## Goal
Task 02-flow-hud-feedback (Phase 02, F2, visual): bind the FLOW panel to real FLOW state, callouts
(PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GOLD STEP), Powerstep sparks/pips/trails, boost and
Overdrive trails, boost FOV + hit shake + offscreen indicators in scripts/camera, debug skill read-out,
KI-056 decision (TD), captures C05-C07 with comparison sheets, the rendered ten-race run, documents.
Acceptance criteria: see the task prompt (unchanged). Not in scope: sounds, captions, final art, menus.

## State (session 2, 2026-12-26, at the supervisor's periodic checkpoint)
- Baseline (session 1): `run_msec=55781`, 108 suites, 823 tests (evidence `COMMANDS.md` section 1).
  Budget for new suites is about 4 s under 60 s: keep them short.
- **Written in session 2 (HUD part, plan steps 2-3):**
  - `scripts/ui/flow_view_model.gd` rewritten: `configure(FlowConfig, segments)`, `begin_race(slot, race_id)`,
    `update(state)`, `observe_event(event)`; signals `meter_changed`, `status_changed`, `combo_changed`;
    enum `Status {NONE, READY, OVERDRIVE_READY, BOOST, OVERDRIVE}`; statics `status_of`, `tier_of`, `lit_of`;
    empty state until the first grant (flow_granted of the local racer, or meter/combo/boost in the state).
  - `scripts/ui/hud_flow_panel.gd` rewritten: header (FLOW, tier "×N", value "64 / 100"), 10 segments
    (cyan->purple lit styles computed from theme colours; gold at full) + `ThresholdMarker` after segment 4,
    footer (status label, "COMBO N"); keys `flow_value`, `flow_segments`, `flow_status`, `flow_accent`,
    `flow_combo`, `flow_tier`; gold panel style `flow_gold` at full meter or running Overdrive.
  - New `scripts/ui/hud_callout_model.gd` (events only; FLOW paid = sum of flow_granted of that tick, first
    callout of the tick takes it), `hud_callout_row.gd` (shape Panel + label + amount), `hud_callout_stack.gd`
    (VBox bottom-left above the FLOW panel, 3 rows, newest at the bottom, key `callout`).
  - `scripts/ui/race_hud.gd`: `configure(..., flow: FlowConfig = null)`, callouts wired, bus connects
    `_model/_flow/_callout_model.observe_event`, `advance` runs callouts down, `_place_callouts` on FLOW panel
    `resized`; `scenes/ui/race_hud.tscn` has node `Frame/Callouts`.
  - `scripts/ui/hud_config.gd` + `resources/ui/hud_config.tres`: `callout_seconds = 1.2` (max 2.0).
  - `scripts/ui/ui_theme.gd`: types `HudFlowReady`, `HudFlowGold`, `HudCallout`, `HudCalloutValue`; panel
    `HudCalloutPanel`. `resources/ui/fourward_theme.tres`: styles segment_lit, segment_gold, flow_marker,
    flow_gold, callout, callout_dodge/slide/trick/landing/gold; measures flow_marker_width, callout_rows,
    callout_width, callout_icon_size; the `flow` style expand margins changed -9 -> -13 (taller panel).
  - `resources/ui/ui_text_en.tres`: keys HUD_FLOW_VALUE/TIER/COMBO/READY/OVERDRIVE_READY/BOOST/OVERDRIVE,
    HUD_CALLOUT_PERFECT_DODGE/PERFECT_SLIDE/TRICK/CLEAN_LANDING/GOLD_STEP/FLOW.
  - `scripts/capture/hud_capture.gd`: the "flow empty" expectation became "flow value"/"flow text".
  - Tests: `tests/ui/test_hud_view_model.gd` (old FLOW test removed), `tests/ui/test_race_hud.gd` (flow checks,
    theme-style check of Panels, SET_UP_KEYS), `tests/ui/test_ui_theme.gd` (new types/styles, FLOW_HUD_FILES
    scan), NEW `tests/ui/test_flow_view_model.gd`, NEW `tests/ui/test_flow_hud.gd` (600-frame update test,
    callouts + layout at 3 sizes + shapes, scripted skill_skilled race 1500 ticks: callouts only in ticks of
    confirmed events).
- **HUD part DONE and green:** `tools/dev/run_tests -- --filter=res://tests/ui/` exit 0 (5 suites, 24 tests,
  new suites 268 + 90 ms); `--filter=res://tests/hygiene/` and `--filter=res://tests/capture/` exit 0.
  Evidence `COMMANDS.md` section 2 (2.1-2.4) records them; next section is 3. The full default run has NOT
  been repeated yet (do it at the end; `run_msec` budget ~4 s, the HUD suites used ~0.4 s).
- Note: skill_skilled/skill_safe produce no `refused` skill-log records in 1500 ticks; test_flow_hud submits a
  duplicate grant (opportunity 900, tick start+30) to get one.
- **KI-064 DONE in code (docs not yet):** `AppContext.flow_config` + `AppContext.reduced_effects` (new field,
  not yet used), `GameManager.FLOW_CONFIG_PATH` loaded + problems checked in `_build_context`,
  `race_setup.flow = context.flow_config` in `RaceScreen.start_local_race` and `ScriptedRaceRuns.setup_for`,
  HUD gets it as 5th `configure` arg. Test `test_the_races_take_the_flow_data_file` in
  `tests/app/test_race_screen.gd`. `--filter=res://tests/app/` (47 tests) and `--filter=res://tests/architecture/`
  (31 tests) exit 0 (evidence COMMANDS.md section 3; next section is 4).
- **End of session 2: full `tools/dev/import` exit 0 and `tools/dev/run_tests` exit 0: 110 suites, 829 tests,
  0 failed, `run_msec=56863`** (COMMANDS.md section 3.3). About 3.1 s left under 60 s for steps 4-6: put
  whole-race checks in `LONG_TESTS` (TESTING_GUIDE section 5) and keep default-run tests short.
- Docs still to write for done work: FLOW_SYSTEM.md feedback section (FLOW panel binding, callouts, FLOW paid per
  tick rule, empty state, tier = multiplier of the next qualifying event), ARCHITECTURE section 5 (Interface FLOW
  panel row), KNOWN_ISSUES (KI-064 resolved), TD entries (TD-052 FLOW panel/callout decisions).

## Facts gathered (so later sessions need not re-read)
- Numbering: last TD is TD-051 (new start TD-052); last KI is KI-068 (new KI-069+). KNOWN_ISSUES: dated update
  paragraph per task at the top, section C rows, section H rows (task, date, opened, closed, changed, evidence).
- KI-064 names this task: load `resources/flow/flow_config.tres` into `RaceSetup.flow` in
  `scripts/app/race_screen.gd` (`start_local_race`) and `scripts/app/scripted_race_runs.gd` (~line 159), and
  pass the same FlowConfig to `RaceHud.configure` (5th arg); test that the race takes the data file.
- Race screen `refresh_view(frame_seconds)`: racer.show_racer, camera.follow_states(prev.motion, now.motion,
  fraction, tick_seconds, frame_seconds), visuals, hud.set_reduced_motion/show_state/advance. Rivals are not
  drawn in the world (scripts only). `AppContext.reduced_motion` exists; add `reduced_effects`.
- Camera: `FollowCameraModel.follow_states` splits a frame at the tick boundary (two `advance` calls) for V4;
  add the boost FOV as a third DampedSpring advanced in the same two parts (optional trailing params with
  defaults so tests keep working); `get_fov()` returns base + spring. Shake: pure function of the drawn race
  time since the hit (from MotionState.recovery/recovery_ticks_left or the confirmed HIT tick) -> frame
  independent; amplitude/duration/frequencies in FollowCameraConfig (+ tests/data/test_camera_defaults.gd).
  V2 band x 0.35-0.65, y 0.55-0.85; V7 track 10-80 m ahead inside view; V4 0.05 m / 0.5 deg vs 1/120 path.
- 01 HUD text: "Powerstep sparks show charge, small optional three-pip feedback ... Local character colour
  remains identity; tier colour plus shape/label communicates state ... Reduced flashes, effects, speed lines,
  camera shake. Developer HUD shows approach timing, opportunity IDs, event results, charge, speed sources".
  Spark tiers: Powerstep blue, Hyperstep purple, Gold Step gold. Overdrive: "distinctive gold/character-accent
  FX, audio, FOV change".
- Pitch: page 7 bottom panel "FLOW ×3  100 / 100 [cyan..gold segments] OVERDRIVE READY"; 17_live_race and
  page 6: "FLOW ×2" bottom-left slanted panel, 7 segments cyan->purple.
- Effects plan: `scripts/racers/racer_effects_model.gd` (pure, seeded, pooled particles with fixed caps per
  effect; sparks by charge tier with distinct shapes, 3 pips on the ground behind the athlete, Powerstep/mini-
  turbo trail, boost trail cyan, Overdrive trail gold + athlete accent), `racer_effects.gd` (MultiMesh render),
  config Resource in `assets/effects/` (+ ASSET_LICENSES rows). Speed lines + Overdrive flash as a HUD-layer
  Control (theme colours). Reduced effects: no shake, flashes, speed lines, trails; pips and a few sparks stay.
- Debug module: `scripts/debug/debug_tools.gd` (+ `state_readout.gd` F4) loaded by path in debug builds only;
  nothing outside scripts/debug names a debug class (tests use `call`/`has_method`).
- Capture fixture to copy: `scripts/capture/hud_capture.gd`, `scenes/capture/hud_capture.tscn`
  (`development/autonomy/evidence/01-hud-shell/CAPTURES.md` has the `tools/dev/capture` form).
- Bash: one command per call, no pipes/grep (denied); use Grep/Read tools.

## Remaining plan (in order)
4. Effects (scripts/racers): `racer_effects_config.gd` (Resource; data `assets/effects/racer_effects.tres`),
   `racer_effects_model.gd` (pure, seeded RNG, pooled particles per effect with fixed caps; reads
   FlowComponent/PowerstepState copies; `reduced_effects` flag), `racer_effects.gd` (Node3D, MultiMesh per
   effect, instance count = cap); hook into RaceScreen.refresh_view; HUD speed lines + Overdrive flash
   (`scripts/ui/hud_speed_lines.gd`, theme colours, cap). Tests in tests/racers (caps over a scripted 60 s race
   with real FLOW, e.g. skill_skilled 3600 ticks at 60 only if fast, else a 60 s synthetic frame sequence +
   LONG_TESTS for the full race; tier colour/shape from PowerstepState; reduced flag).
5. Camera: boost FOV spring + hit shake + offscreen indicators (ViewProjection), `AppContext.reduced_effects`;
   tests in tests/camera (V4 at 1/60, 1/120, 1/165 + seeded irregular; V2/V7 during boost/Overdrive at 12 and
   18 m/s; indicators only for rivals outside the view); extend tests/data/test_camera_defaults.gd.
6. Debug skill read-out (scripts/debug, debug builds only, test with injected check); KI-056 TD + tests; KI-064.
7. Captures C05-C07 + comparison sheets + CAPTURES.md; rendered ten-race run; documents; full import + tests.

## Exact next action
Start step 4: read `scripts/racers/racer_stand_in.gd` (how the racer is placed: `show_motion`) and
`assets/effects/` (exists?), then write the effects config/model/node and their suite.
