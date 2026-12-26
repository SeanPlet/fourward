# Handover: 02-flow-hud-feedback

## Goal
Task 02-flow-hud-feedback (Phase 02, F2, visual): bind the FLOW panel to real FLOW state, callouts
(PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GOLD STEP), Powerstep sparks/pips/trails, boost and
Overdrive trails, boost FOV + hit shake + offscreen indicators in scripts/camera, debug skill read-out,
KI-056 decision (TD), captures C05-C07 with comparison sheets, the rendered ten-race run, documents.
Acceptance criteria: see the task prompt (unchanged). Not in scope: sounds, captions, final art, menus.

## CURRENT STATE (session 9, 2026-12-26) - READ THIS FIRST
- **Task complete; structured output returned with status `complete`.** All work items 1-9 are done and documented.
- Final checks after the last edit: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, 114 suites, 847 tests,
  0 failed, `run_msec=58603` (58309 in the run before; 55781 before the task); `tools/dev/run_tests -- --long` exit 0,
  862 tests, 0 failed; `git diff HEAD --stat -- project.godot` empty. Evidence: COMMANDS.md 10.1-10.5 (the last
  section is 10.5).
- Nothing is open inside this task. **Next action:** the independent review of the task, including the visual review
  of C05-C07 under 13 (the supervisor schedules it). If a review repair task follows, start from CAPTURES.md section 3
  (differences with owners) and COMMANDS.md section 10; the time budget of the default run is about 1.4 to 1.7 s
  (KI-066).
- Do not rerun the rendered ten races or the captures unless code changes: no simulation file changed after the
  rendered run of session 7, and no HUD or effects file changed after the captures of session 8.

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

## State (session 3, 2026-12-26, at the supervisor's 65 % checkpoint)
- Session 3 started step 4 (effects). **Written, NOT yet imported or tested:**
  - `scripts/racers/racer_effects_config.gd` (`RacerEffectsConfig`, Resource: caps spark 24 / reduced 6,
    trail 20, accent 20, pips 3; rates, lifetimes, sizes; colours as theme palette names; `problems()`).
  - `assets/effects/racer_effects.tres` (the data; needs an ASSET_LICENSES row, section 2.8 new).
  - `scripts/racers/racer_effects_model.gd` (`RacerEffectsModel`, pure: ring pools of fixed size per effect,
    drawn-time clocks, per-emission seeded RNG `_rng.seed = seed*1000003+clock`; `advance(drawn_seconds,
    place, motion, flow)`; `count_alive(effect)`, `cap_of(effect)`, `trail_source_of(flow)` (priority
    Overdrive > boost > mini-turbo tier > skid tier), spark tier = charge (>=1 in a skid), pips lit = charge;
    `reduced_effects` setter clears pools: no trail/accent, sparks capped at reduced cap; pips stay).
  - `scripts/racers/racer_effects.gd` (`RacerEffects` Node3D: 3 spark MultiMeshes (cube/prism/diamond by
    tier), 3 lit-pip MultiMeshes, unlit ring pips, trail + accent PlaneMesh streaks; `configure(config,
    seed, accent)`, `show_frame(...)`, `reset()`, `set_reduced_effects`, `get_drawn_count(node_name)`).
    **Fix before import:** rename local `scale` (in `_draw_model`) and `basis` (in `_draw_pips`): they shadow
    Node3D members (warnings). No `.height =` / state-field assignments in scripts/racers (R6 scan of
    `tests/architecture/test_layer_rules.gd` flags `x.<MotionState/RacerState/RaceState field> =`).
  - Hygiene rules: tabs, <= 100 columns, snake_case files, typed.
- Engine docs dumped this session: `.godot/engine_docs/doc/classes/*.xml` (grep them for APIs).

## Decisions taken in session 3 (write into TD entries)
- KI-056: **keep the current drawing** (TD entry, e.g. TD-055): drawing the first tick of a lane change at
  fraction 0 needs a step-and-hold of the lateral (uneven start of every lane change; the jump clip does the
  same but is a pose) or presentation-side prediction of the integrator; lag <= 1 frame, only frames at
  fraction exactly 0, inside L3 and TD-002. Add a driver test with synthetic frame sequences (1/60, 1/120,
  1/165, irregular; `tests/app/test_simulation_driver.gd` style) pinning: frame at fraction 0 draws the
  previous tick; the lane change becomes visible at most one frame after the frame that steps its first tick.
  KI-056 -> resolved (decided) with feel unverified (KI-007).
- Camera plan: `FollowCameraConfig` + `boost_fov_degrees` 1.5, `overdrive_fov_degrees` 3.0 (62+3 = 65 keeps
  MASTER 6 range), `fov_rate` (spring, per s), shake `shake_amplitude_m`, `shake_seconds`, two frequencies;
  FOV target interpolated between the two states by weight (like lateral) and advanced in the same two parts
  (frame independent); shake = pure function of drawn time since the hit tick (hit tick found from states
  or passed in: add optional trailing params `current_tick` and FOV offsets to `follow_states`), position
  offset only; off under reduced_motion or reduced_effects; FOV change off under reduced_motion.
  Tests: new recording with a real boost + Overdrive (FlowKit restore FLOW, BOOST press) at 12 and 18 m/s;
  V4 at 1/60, 1/165, irregular vs 1/120; V2/V7 via camera_kit `_measure_view`.
- Offscreen indicators: pure `scripts/camera/offscreen_indicators.gd` (ViewProjection; rival world pos from
  `course.to_world`), HUD Control in scripts/ui draws them (theme styles, athlete colour + label).
- Speed lines + Overdrive flash: HUD-layer Control in scripts/ui, caps in HudConfig, off with reduced effects.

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

## Progress after the 65 % checkpoint (session 3)
- Effects DONE: `tools/dev/import` exit 0 (registered RacerEffects, RacerEffectsConfig, RacerEffectsModel);
  NEW `tests/racers/test_racer_effects.gd` (3 tests) passes: `tools/dev/run_tests -- --filter=res://tests/racers/`
  exit 0, 5 suites 26 tests, effects suite 375 ms; output line `RACER_EFFECTS_CAPS seconds=60.00 frames=3600
  most={sparks 19, pips 3, trail 20, accent 13} caps={24, 3, 20, 20} frames_shown={473, 318, 1500, 47}
  tiers=[0, 1, 2]` (copy into COMMANDS.md section 4). RaceScreen hooked (`_effects`, `get_effects()`,
  configure in `start_race`, `show_frame` in `refresh_view` with `context.reduced_effects`).
- Camera IN PROGRESS (written, not imported/tested): `FollowCameraConfig` + `boost_fov_degrees` 1.5,
  `overdrive_fov_degrees` 3.0, `fov_rate` 6, `shake_amplitude_m` 0.06, `shake_seconds` 0.35,
  `shake_frequency_hz` 17, `shake_vertical_frequency_hz` 23 (also in the .tres; extend
  `tests/data/test_camera_defaults.gd`); `FollowCameraModel`: `reduced_effects`, `_fov` spring (snap on cut,
  advanced in both parts), `follow_racers(prev, cur, previous_tick, fraction, tick_s, frame_s)`,
  `fov_offset_of(flow)`, `note_hit(state_tick)` (RaceScreen must pass `event.tick + 1`: the state after the
  step of tick T has tick T + 1), `follow_states(..., previous_fov=0, current_fov=0, drawn_tick=NAN)`,
  `get_fov()` = base + spring, `get_fov_offset()`, `get_shake_offset()` (pure of drawn time, added to the
  transform along the camera x/y axes).

## End of session 3 (supervisor wrap-up at 76 %)
- Camera model changes now imported and verified harmless: `tools/dev/import` exit 0; `--filter=res://tests/camera/`
  exit 0 (4 suites, 29 tests; stable view 1052 ms) and `--filter=res://tests/app/` exit 0 (5 suites, 47 tests).
  Evidence `COMMANDS.md` section 4 (4.1-4.4); the next section is 5. The full default run was NOT repeated in
  session 3: expect about 56.9 s + 0.38 s (effects suite) before the camera, debug and KI-056 suites.
- Green at the end of session 3 (each filter run separately, COMMANDS.md 4.3-4.5): racers, camera, app,
  data, architecture, hygiene. `tests/data/test_camera_defaults.gd` now has 21 rows citing **TD-052**
  (appended to `docs/TECHNICAL_PLAN.md` after TD-051: camera feedback, the 7 values; its text says the
  offscreen indicators are added to it later). **TD numbering from now on:** TD-052 camera (written), TD-053
  effects (cited in racers comments; to write), TD-054 FLOW panel/callouts (to write), TD-055 KI-056 (to
  write); KI numbering starts KI-069.
- Not yet done of step 4: HUD speed lines + Overdrive flash (`scripts/ui`, caps in HudConfig, off with
  reduced effects/motion; `RaceHud.set_reduced_effects`), the ASSET_LICENSES row for
  `assets/effects/racer_effects.tres` (new section 2.8). (The camera defaults rows are done.)

## Session 4 (2026-12-26) progress, at the supervisor's periodic checkpoint
- Written and imported (`tools/dev/import` exit 0, registered OffscreenIndicators, HudBoostOverlay,
  HudOffscreenMarker(s), HudConfig, RaceHud, UiTheme, RaceScreen, FollowCamera):
  - `scripts/camera/follow_camera.gd`: `reduced_effects`, `follow_racers(...)`, `note_hit(state_tick)`.
  - NEW `scripts/camera/offscreen_indicators.gd` (`OffscreenIndicators.locate(cam, fov, aspect, point, inset)`
    -> `Placement{shown, position (shares), direction, behind}`; inside view -> not shown; behind -> bottom edge).
  - NEW `scripts/ui/hud_offscreen_marker.gd` (arrow in athlete colour + name, `_draw`), NEW
    `scripts/ui/hud_offscreen_markers.gd` (3 fixed markers, keep-out of corner panels, log keys
    `marker_place/marker_visible/marker_athlete`), NEW `scripts/ui/hud_boost_overlay.gd` (speed lines capped by
    `HudConfig.speed_line_count` 16 (max 32), ellipse shares 0.85-1.45 (>=0.8 keeps out of centre), Overdrive
    flash Panel style `overdrive_flash`, `set_reduced`, `line_segments()`, `get_drawn_line_count()`).
  - `HudConfig` + `resources/ui/hud_config.tres`: speed_line_* , boost/overdrive_line_alpha, flash_seconds 0.3,
    flash_alpha 0.55 (+ problems()). Theme: measures `marker_size` 30, `speed_line_width` 4; style
    `overdrive_flash`; type `HudMarker` (22 px; `UiTheme.TYPE_MARKER`; test_ui_theme DISPLAY_TYPES + FLOW_HUD_FILES
    updated). Scene `race_hud.tscn`: nodes `BoostOverlay`, `Markers` before `Frame`.
  - `RaceHud`: `set_reduced_effects`, `show_markers(slots, placements)`, `get_boost_overlay()`, `get_markers()`.
  - `RaceScreen`: `follow_racers`, `_watch_bus` + `_on_event_confirmed` (HIT of shown slot -> `note_hit(tick+1)`),
    reduced = reduced_effects or reduced_motion for effects/camera shake/HUD overlay, `_show_markers` per frame.
  - `RacerEffects`: removed `Color.WHITE` literals, added `is_reduced_effects()`.
  - Tests: `tests/camera/camera_kit.gd` (+ `feedback_replay`, `feedback_view_facts`, `feedback_path_facts`,
    `Replay.shakes`, `PathFacts.fov_degrees`), NEW `tests/camera/test_boost_view.gd` (5 tests),
    `tests/app/test_race_screen.gd` NEW test `test_the_screen_hands_the_feedback_of_phase_02_to_the_camera_and_the_hud`
    (not yet run).
- First run `--filter=res://tests/camera/`: exit 1, 2 failures in test_boost_view only (boost run is n-1 states:
  the state after the last boost tick shows NONE; the minor window (1.5 s) has no Overdrive -> expect only the
  boost widening there). V4, V2/V5/V7 with feedback PASS; old camera suites pass. Suite time 782 ms (recordings).
- Still to do: fix those 2 checks; run tests/app + tests/ui; HUD feedback suite (`tests/ui/test_hud_feedback.gd`:
  markers only for placements shown, keep-out, speed-line cap, lines outside centre, reduced flags, flash only for
  the local Overdrive start); `tests/camera/test_offscreen_indicators.gd` (sweep: shown iff outside view);
  debug skill read-out (`scripts/debug/skill_readout.gd`, F5, in DebugTools; test in tests/debug via `call`);
  KI-056 driver test + TD-055; captures + comparison sheets + CAPTURES.md; rendered ten-race run; docs (TD-053
  effects + overlay, TD-054 FLOW panel/callouts, TD-055 KI-056, TD-052 item 4 offscreen indicators; FLOW_SYSTEM
  feedback section; ARCHITECTURE 5 rows; KNOWN_ISSUES KI-056/KI-064; ASSET_LICENSES rows; status/test guide).

## End of session 4 (supervisor wrap-up at 75 %)
- GREEN (each filter run separately, evidence COMMANDS.md 5.1-5.7; next section 6): camera (5 suites, 34 tests;
  test_boost_view 803 ms), app (48 tests; race screen 924 ms incl. NEW feedback test), ui (6 suites, 29 tests;
  NEW `tests/ui/test_hud_feedback.gd` 275 ms: indicator sweep shown iff outside view, markers in athlete colour +
  name, inside margin, clear of panels, no re-assignment; speed lines = cap, outside centre at 3 sizes; flash
  brief, local only; reduced flags; HudConfig problems), debug (6 tests), architecture (31), hygiene (7).
- DONE in session 4 beyond the list above: debug skill read-out `scripts/debug/skill_readout.gd` (`SkillReadout`,
  F5, `DebugTools.get_skill_readout/set_skill_readout_visible/is_skill_readout_visible`; statics `flow_line`,
  `chain_line`, `source_line`, `attempt_lines`, `log_lines`, `record_line`), checked in
  `tests/debug/test_state_readout.gd::_check_skill_readout` (skilled script to the first grant, duplicate grant
  refused, hash unchanged, text lists records/attempts/charge/sources; plain shell has no module).
- **TOP RISK: test-time budget.** Session 2 full run was 56863 ms; since then about +0.38 s (effects), +0.6 s
  (camera boost view), +0.25 s (race screen), +0.28 s (HUD feedback), +0.09 s (debug), hygiene 2.7 -> 3.3 s, plus
  effects/markers in every race screen. The full run may now be near or above 60 s: FIRST run the full
  `tools/dev/run_tests` and read `run_msec`. If above ~59 s: trim `tests/camera/test_boost_view.gd` (e.g. V2/V5/V7
  only at 1/60 + irregular, V4 keeps 1/60, 1/165, irregular) or move whole-race parts to LONG_TESTS
  (docs/TESTING_GUIDE.md section 5); never weaken a limit.

## Session 5 (2026-12-26) progress, at the supervisor's periodic checkpoint
- Start of session 5: `tools/dev/import` exit 0; full `tools/dev/run_tests` exit 0, 113 suites, 843 tests,
  **`run_msec=59220`** (too close to 60 s). Not yet written into COMMANDS.md (section 6 is next; copy these).
- Time savings done (all behaviour-neutral):
  - `scripts/racers/racer_effects_model.gd`: newest birth per pool (`_spark/_trail/_accent_newest`), `has_live(effect)`;
    pip places only computed while shown. `scripts/racers/racer_effects.gd`: `_draw_model` skips dead pools,
    `_show_count` sets `visible_instance_count` only on change, `_draw_pips` early exit.
  - `scripts/ui/race_hud.gd` `show_markers`: keep-out rects only when a placement is shown.
  - After these: capture suites camera 1644 -> 1452/1362 ms, race 1509 -> 1340/1296 ms; full run `run_msec=58976`.
  - `tests/architecture/architecture_scan.gd`: static caches of `split_source` and `identifiers` (pure functions
    of their text), `_split`/`_string_end` jump between marks with RegEx (`CODE_MARKS_PATTERN`, ...).
    `test_layer_rules.gd` 1308 -> 945/975 ms; `--filter=res://tests/architecture/` exit 0 (31 tests).
  - `tests/camera/test_boost_view.gd`: V2/V5/V7 under feedback now in 1/60 s + irregular only (comment says why;
    V4 still 1/60, 1/165, irregular vs 1/120). NOT yet rerun.
- KI-056 test DONE: `tests/app/test_simulation_driver.gd::test_ki_056_a_lane_change_is_drawn_in_the_frame_of_its_first_tick_or_the_next`
  (open course, 4 lane presses, camera kit sequences at 60/120 Hz, drawn by `RacerStandIn.show_motion`; lag 0, or 1
  only at a boundary frame (fraction < 1e-4 and press = last tick of the frame); fraction exactly 0 + last tick ->
  lag 1; frames at fraction 0 draw the previous tick). Passes: `KI_056_LANE_FRAMES lane_changes=32 seen_at_once=18
  one_frame_later=14 by_sequence={60 Hz 1/60: 4, 60 Hz 1/120: 4, 60 Hz 1/165: 0, 60 Hz irregular: 0,
  120 Hz 1/60: 2, 120 Hz 1/120: 4, 120 Hz 1/165: 0, 120 Hz irregular: 0}` (suite 510 ms in the full run).
  First version (6 presses) failed once: 60 Hz 1/165 frame at a rounding residue (fraction ~1e-13) drew the lane
  change < 1 micrometre -> rule now "fraction < ZERO_FRACTION (1e-4)". Record this in COMMANDS.md.
- Last full run: `run_msec=58310`, 844 tests, **1 failed = hygiene 101 columns** in test_simulation_driver.gd:367
  (FIXED: message shortened, not yet rerun).

## Session 5 at the 65 % context checkpoint
- Reruns after the fixes: `--filter=res://tests/camera/` exit 0 (5 suites, 34 tests; test_boost_view 803 -> 538 ms);
  `--filter=res://tests/hygiene/` exit 0 (7 tests, 3328 ms). Expected full run about 58.0 s (58310 - ~265 ms);
  the full run has NOT been repeated since the hygiene fix.
- Captures: NOT started. Facts of `scripts/capture/hud_capture.gd` (read in session 5, lines 1-560): `PASSES`
  (name, shown script, rivals), `SHOTS` (state, catalogue, pass, rule, offset/after_seconds/middle), rules
  `shows(planned, state, slot)` found in a first headless pass (`_plan_pass`: RaceSimulation + InputScriptPlayers),
  `_run` -> `_start_pass` -> `_advance_to(tick)` (driver.advance + refresh_view per tick) -> `_measure` -> `_grab`
  (SETTLE_FRAMES 2) -> `_keep`; `REFERENCES` = 17_live_race.png (whole), page-02.png inside (520,360), page-06.png
  inside (560,370) via `picture_rect`; `_save_comparison`, `DIFFERENCES`, consts `TASK_ID`/`LABEL_TEXT` (consts
  cannot be overridden by a subclass). Plan: a new fixture `scripts/capture/flow_capture.gd` +
  `scenes/capture/flow_capture.tscn` (copy the needed parts; TASK_ID 02-flow-hud-feedback; prefix FLOW_CAPTURE_),
  passes with `skill_skilled` (+ 3 clean rivals); rules on the local FlowComponent: flow-empty (before first grant),
  flow-below-40, flow-ready (>= 40), powerstep tier 1 / tier 2 / gold-step (PowerstepState charge + skid), each
  callout (first tick its HudCalloutModel shows the kind), overdrive-ready (100) and overdrive-active (if the script
  never reaches 100 / never presses BOOST: restore a real state with 100 FLOW via the simulation restore entry point,
  as `tests/app/test_race_screen.gd` does, and press BOOST; say so in the label and CAPTURES.md), reduced effects on
  and off (AppContext.reduced_effects). References: add page-07.png (find the live-race picture point by opening the
  page). A headless test in tests/capture only if the time budget allows (~58 s now).
- Images cost context: open each capture once, describe it in CAPTURES.md right away.

## End of session 5 (supervisor wrap-up at 77 %)
- DONE after the 65 % checkpoint: `COMMANDS.md` section 6 (6.1 start run 59220; 6.2 savings + measured times; 6.3
  KI-056 runs incl. the first failure; 6.4 full run 58310 with the hygiene failure and its fix); the stray 3.2
  block moved after 3.1. **Next COMMANDS.md section: 6.5** (the next full run).
- DONE `docs/TECHNICAL_PLAN.md`: TD-052 item 4 (offscreen indicators), its alternatives and status updated;
  TD-053 (effects + speed lines/flash + reduced flags), TD-054 (FLOW panel + callouts), TD-055 (KI-056 kept, test
  named) appended after TD-052, before "## 3.". No index of TDs exists.
- NOT DONE `docs/KNOWN_ISSUES.md` (read in session 5; do it first in session 6, no re-reading needed beyond
  the lines named): (a) move the KI-056 row (section C, line 238; it ends "| OPEN | A decision of the feel work ...
  | Phase 02 (feel of the movement) |") to section E (table `| ID | Issue | What it was | Outcome and evidence |
  What remains |`, starts line 273) with outcome "Resolved on 2026-12-26 by TD-055 (kept), test
  `test_ki_056_...` in tests/app/test_simulation_driver.gd, EV/02-flow-hud-feedback/COMMANDS.md 6.3" and what
  remains "the feel (KI-007)"; do NOT edit the section G row (line 327, Phase 01 record). (b) KI-064 row (line 245):
  race screen + scripted runs done by this task (AppContext.flow_config, GameManager.FLOW_CONFIG_PATH,
  test_the_races_take_the_flow_data_file; COMMANDS.md 3); benchmark scripts remain for `02-phase02-performance`, so
  status stays OPEN with a dated note. (c) KI-066 row (line 246): append "**After task `02-flow-hud-feedback`
  (2026-12-26):** 55781 before the task, 59220 at the start of session 5, savings of 6.2, final value ..." before
  " | A later run of this tree". (d) dated update paragraph near line 118-150 (pattern of the earlier tasks).
  (e) section H row (table at line 364): `02-flow-hud-feedback` | 2026-12-26 | opened none (or new KI-069+ if
  any) | closed KI-056 | changed KI-064, KI-066 | `EV/02-flow-hud-feedback/COMMANDS.md`, `CAPTURES.md`; TD-052
  to TD-055.
- Full default run NOT repeated since the hygiene fix and the boost-view trim (expected about 58.0 s).

## Session 6 (2026-12-26) progress
- Start: `tools/dev/import` exit 0; full `tools/dev/run_tests` exit 0, 113 suites, 844 tests, `run_msec=58734`
  (COMMANDS.md 6.5 written; next COMMANDS.md section is 7).
- DONE `docs/KNOWN_ISSUES.md`: KI-056 row moved C -> E (resolved by TD-055); KI-064 dated note (app done, benchmark
  open); KI-066 "After task 02-flow-hud-feedback" sentence (ends "58734 with the KI-056 test"; **add the final
  run value at the end of the task**); dated paragraph after the 02-skilled-vs-safe one (count 6/9/35/18 = 68);
  section H row. If the captures open a new KI, update the count and the H row.
- DONE `docs/FLOW_SYSTEM.md`: header note, section 13 row, NEW section 19 (19.1-19.8: code table, panel,
  callouts with shapes, effects, camera, reduced flags, read-out, tests).
- DONE `docs/ARCHITECTURE.md` section 5: intro (date 2026-12-26, task list, sentence), rows Camera, Interface,
  Racer visual, Debug tools, FLOW and skills, Application shell. **Still to add: Capture fixtures row** ("Its sixth
  fixture: task 02-flow-hud-feedback ... scenes/capture/flow_capture.tscn ...") once the fixture exists.
- DONE (partly) `docs/ASSET_LICENSES.md` NEW section 2.8 (effects data column + captures + logs columns).
  **Complete after captures:** list file counts; add the chain-course data + script rows if made (below).
- Not rerun since the doc edits: nothing in code changed this session (docs only).

## Capture facts found in session 6 (do not re-derive)
- **A Gold Step cannot happen on the greybox course:** dodge rows (near faces about) 80, 140, 180, 240, 260, 340,
  ~400 (scheduled), 460, 520, 560, 620, 680 m; chain gap 1.8 s = 32.4 m even at the 18 m/s cap; no three in a row
  are that close (`resources/maps/greybox_opportunities.tres`, action 0 = dodge). The skilled run cashes out tiers
  [1,1,1,2,1,1,1,1,1,1] and has perfect_dodge 11, perfect_slide 10, trick 1, perfect_landing 1, no Overdrive
  (`EV/02-skilled-vs-safe/skill_comparison.jsonl` line 3). So on greybox: callouts PERFECT DODGE, PERFECT SLIDE,
  TRICK, CLEAN LANDING and tiers 1, 2 are real (skilled script `resources/maps/greybox_scripts/skill_skilled.tres`).
- **Gold Step plan (chosen):** a chain course like `tests/flow/powerstep_kit.gd::chain_course()` (open course =
  greybox copy via `tests/race/race_kit.gd::load_open_course(PackedFloat64Array([250.0, 400.0]), 600.0)`, rows
  `[60,76,92,108]`, cells `["..B..","...B.","..B..","...B."]`, blockers CHAIN `[12,23,32,43]`, TARGETS `[3,2,3,2]`,
  opportunities `PerfectKit.opportunity_set_of(course)` = `tests/flow/opportunity_author.gd` `Author.derive`). Slot 0
  starts in lane 2 (greybox `start_lanes = (2,1,3,0)`). Generator tool in the evidence folder (run
  `tools/dev/godot --headless -s res://development/autonomy/evidence/02-flow-hud-feedback/make_chain_capture.gd`;
  precedent `EV/01-hud-shell/compare_finish_logs.gd`): plays a real race from the start (countdown included) with E
  held, dodge presses where `PowerstepKit.lead_of(proxy, params, s, speed) <= PowerstepKit.granted_lead(...)`
  (logic of `PowerstepKit.run`, lines 99-162), release E a few ticks after the 3rd `powerstep_qualified`
  (tag `gold_step`); checks 3 qualified + a tier-3 cashout; saves the course (with its opportunity set) and a
  `RaceInputScript` (check its fields first) as `.tres` under `scenes/capture/`. Then a seam
  `GameManager.course_override: RaceCourse = null` (like `simulation_config_override`, line 49; used in
  `_build_context` line 146) + a short test in `tests/app/test_game_manager.gd`; the fixture builds a second shell
  for the chain pass. Label: "chain course of the Powerstep tests (the greybox course has no three dodge rows within
  the 1.8 s chain gap)". ASSET_LICENSES rows for the two data files + the tool.
- **Overdrive (C07):** no Overdrive in the skilled script: fill through `submit_skill_event` 3 x 40 FLOW
  (opportunities 9101-9103, as `tests/racers/test_racer_effects.gd` lines 55-61, `FlowKit.hazard(0, id, 40)`; the
  fixture must build the SkillEvent itself, check `scripts/flow/skill_event.gd`) then BOOST pressed: OVERDRIVE READY
  before the press, Overdrive active after. Label it "FLOW filled through the test entry point".
- Fixture to write: `scripts/capture/flow_capture.gd` + `scenes/capture/flow_capture.tscn` (copy structure and
  helpers of `scripts/capture/hud_capture.gd`: `_build`, `_plan_pass`, `_run`, `_advance_to`, `_grab`, `_keep`,
  `_save_comparison`, `_fit_panel`, `_make_*`, `_render_layout`, `_add_label`, `_finish`, `_write_log`, `_say`; static
  `picture_rect` can be called via `preload("res://scripts/capture/hud_capture.gd").picture_rect`). Prefix
  FLOW_CAPTURE_, TASK_ID 02-flow-hud-feedback, catalogue c05/c06/c07, references 17_live_race.png, page-02.png
  inside (520,360), page-06.png inside (560,370), page-07.png (find the inside point by opening the page once).
  Command form: `tools/dev/capture res://scenes/capture/flow_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/02-flow-hud-feedback/captures --cmp-dir=res://development/autonomy/evidence/02-flow-hud-feedback/comparisons --commit=ed9cab9-dirty --log=res://development/autonomy/evidence/02-flow-hud-feedback/flow_capture_1920x1080.log`.
- Rendered ten races: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/02-flow-hud-feedback/rendered_finish_runs.jsonl`
  (about 11 min: run with `run_in_background`); compare with a copy of `EV/01-hud-shell/compare_finish_logs.gd`
  (headless values: finish_tick 3794, finish_fraction 0.537312303970785 for the scripted runs of 01; check its paths).

## End of session 6 (supervisor wrap-up at 75 %)
- DONE after the 66 % checkpoint: `GameManager.course_override: RaceCourse = null` (scripts/app/game_manager.gd,
  used in `_build_context`; inert when null); generator `EV/02-flow-hud-feedback/make_chain_capture.gd` (run 3 exit 0)
  wrote `scenes/capture/flow_capture_chain_course.tres` (course id `flow_capture_chain`, its opportunity set inside)
  and `scenes/capture/flow_capture_chain_script.tres` (slot 0, seed 20261226, 4 lane presses at race seconds
  4.767, 6.117, 7.45, 8.75, E held 0.0 to 8.6 s). Replay: qualified at race ticks 319 (powerstep), 399 (hyperstep),
  480 (gold_step), cashout `[mini_turbo, gold_step]` at race tick 516, no hit (start tick 180 at 60 Hz).
  `tools/dev/import` exit 0 after both. COMMANDS.md 7.1-7.4 written (next is 7.5).
- **Not yet tested:** the seam has no test yet: add one to `tests/app/test_game_manager.gd` (an embedded shell
  with `course_override` set races and draws that course: `get_context().course == override`, race screen course
  id `flow_capture_chain`); keep it short (time budget ~1.2 s left).
- Rendered ten races: started in the background in session 6; 3 clean races were written before the wrap-up (COMMANDS
  7.4). **Rerun it completely in session 7** (11 min, `run_in_background`), then compare with headless values of the
  same tree: run the same boot target headless (`tools/dev/godot --headless res://scenes/boot/boot.tscn -- --run=race
  --script-runs=10 --out=res://development/autonomy/evidence/02-flow-hud-feedback/headless_finish_runs.jsonl`; check
  the wrapper accepts a scene path) and compare `finish_tick`, `finish_fraction`, `final_hash`, `samples_hash` with a
  copy of `EV/01-hud-shell/compare_finish_logs.gd` (adapt paths). Phase-01 hashes differ (state bytes changed in
  Phase 02): compare with the headless run of this tree, not with the old logs.
- RaceScreen API for the fixture: `get_simulation()`, `get_driver()`, `get_hud()`, `get_effects()`, `get_racer_slot()`,
  `start_race(setup, recording, rivals)`, `refresh_view(frame_seconds)`; reduced flag `context.reduced_effects`
  (read in `refresh_view`). Fill for C07: `SkillEvent.skill(SkillActionId.create(ScriptedRaceRuns.RACE_ID, slot,
  opportunity, action).key(), opportunity, RewardGroup.Kind.HAZARD, 40)` x 3 (ids 9101-9103) through
  `get_simulation().submit_skill_event(slot, event)` before the tick is stepped; check `FlowKit.ACTION` for the
  action value. BOOST: pick a fill tick >= race tick 1800 where the skilled script has no BOOST press in the next
  90 ticks (`InputScriptPlayer.pressed_at`), and add one BOOST press 60 ticks after the fill to a duplicate of the
  script (keep `times_seconds` rising).

## Session 7 (2026-12-26) at the supervisor's 65 % checkpoint
- DONE: rendered ten races (exit 0, 10 clean, dropped 0, nodes 244/244) -> `rendered_finish_runs.jsonl` +
  `rendered_finish_runs_console.log`; headless twin `tests/race/finish_runs.gd` -> `headless_finish_runs.jsonl`;
  NEW tool `EV/compare_finish_logs.gd` (rendered vs headless of this tree) exit 0, `COMPARE_RESULT lines=10
  equal_lines=10 problems=0` (`compare_finish_logs_output.txt`). COMMANDS.md section 8 (8.1-8.3) written; next 8.4.
  (If HUD code changes later, hashes are simulation-only; no rerun needed unless the tree's simulation changes.)
- WRITTEN, imported (`tools/dev/import` exit 0, no errors), NOT yet run: `scripts/capture/flow_capture.gd`
  (`extends "res://scripts/capture/hud_capture.gd"`; overrides `_read_arguments`, `_build`, `_plan_shots`, `_plan_pass`
  (events + fill), `shows`, `_run`, `_start_pass`, `_advance_to` (fill before the step of `_fill_at`), `_measure`,
  `_measure_feedback`, `_feedback_problems`, `_measure_layout` (super + callouts/markers/speed lines vs centre),
  `_shot_line`, `_scripts_text`, `_label_text`, `_keep`, `_save_comparison`, `_finish`; static `differences_of`,
  `get_chain_course()`); passes skilled / skilled-reduced / chain / chain-reduced (rivals clean_05/07/09; chain via
  `_use_shell(course)` = new shell with `course_override`); 15 shots (FLOW_SHOTS) + 6 comparisons
  (FLOW_COMPARISONS: c05 x3 flow-ready, c06 page-07 gold-step, c07 page-07 overdrive-ready, c07 page-06
  overdrive-active); fill = 3 x 40 FLOW (opps 9101-9103) at race second 30. Scene `scenes/capture/flow_capture.tscn`.
- Not yet: headless dry run of the fixture; tests; captures; CAPTURES.md; docs; final runs.

## Session 7 after the 65 % checkpoint
- Headless dry run 1 of the fixture: exit 1 (13 of 15 shots; trick + clean landing never came: the fill's
  Overdrive at ~32.75 s puts the racer ahead of the script, which then misses the marked launch at ~50 s; callouts
  "over the flow panel" only because a headless run measured before the containers laid out). Fixes written, NOT
  rerun: passes now skilled (no fill) / skilled-fill / skilled-fill-reduced / chain / chain-reduced (shot pass
  indices 0,1,2,3,4); headless `_run` awaits SETTLE_FRAMES then re-measures the layout (so the run is async: a test
  must await `run_finished`).
- FOUND + FIXED (not yet rerun): `tests/ui/test_flow_hud.gd:165` called the coroutine `_check_layout()` without
  `await` (the callout layout checks at 3 sizes likely never ran); now `await _check_layout()`. Rerun
  `--filter=res://tests/ui/` and record it (COMMANDS 8.4) - if the callouts overlap the FLOW panel, fix
  `RaceHud._place_callouts`/stack growth (grow_vertical = 0 in race_hud.tscn).

- DONE after that: `test_flow_hud.gd` awaited -> it FAILED (GOLD STEP / CLEAN LANDING rows 0.72 px beyond the
  32 px margin: slant of style `callout` at 84 px height); fixed `StyleBoxFlat_callout` expand margins -6 -> -8 in
  `resources/ui/fourward_theme.tres`; `--filter=res://tests/ui/` exit 0 (6 suites, 29 tests). Headless fixture run
  exit 0 (`flow_capture_headless.log`, shots=15 failed_checks=0). RENDERED captures DONE: 1920x1080 and 1280x720,
  each `FLOW_CAPTURE_RESULT shots=15 comparisons=6 saved=21 of=21 failed_checks=0` (logs
  `flow_capture_1920x1080.log`, `flow_capture_1280x720.log`; 30 captures in `captures/`, 12 sheets in
  `comparisons/`). Record these in COMMANDS 8.4-8.6.
- NEXT: open each of the 42 files once and write CAPTURES.md (4.6 fields), then tests (test_flow_capture.gd with
  LONG_TESTS; seam test), docs, final runs.

## END OF SESSION 7 (supervisor wrap-up at 77 %) - START HERE IN SESSION 8
- Done in session 7 (evidence COMMANDS.md 8.1-8.6, next section 8.7): rendered ten races + headless twin + compare
  (all equal); fixture `scripts/capture/flow_capture.gd` + `scenes/capture/flow_capture.tscn` (5 passes, 15 shots,
  6 sheets); test_flow_hud await bug fixed + callout style margins -8; captures made at both sizes (0 failed checks).
- Shot facts (from `flow_capture_1280x720.log`; 1920 identical but smallest px): flow-empty t300; callout-perfect-slide
  t504 (15/100, PERFECT SLIDE +15 FLOW); flow-below-40 t516 (15/100); callout-perfect-dodge t605 (30/100, sparks 19
  tier 1, trail 20 TIER_1); flow-ready t695 (45/100 READY COMBO 3 x2); boost-active t729 (5/100 BOOST, 16 lines, FOV
  +1.19, trail BOOST); callout-trick = callout-clean-landing t3178 (same tick: "CLEAN LANDING, TRICK +40 FLOW", BOOST,
  COMBO 21 x5, markers VEX/BOLT/ECHO); overdrive-ready t2034 (100/100 OVERDRIVE READY gold, COMBO 15 x5);
  overdrive-active t2176 (OVERDRIVE, accent 12, lines 16, FOV +2.38, callout PERFECT DODGE no amount);
  overdrive-active-reduced t2176 (trail/accent/lines 0, FOV +2.38 kept); chain: tier-1 t512 (sparks 3 tier 1, pips
  1/2), tier-2 t592 (sparks 5 tier 2, pips 2/1), gold-step t673 (GOLD STEP +10 FLOW, sparks 4 tier 3, pips 3),
  gold-step-reduced t673 (trail 0). Smallest text at 720p: 14.7 px (marker names) / 16.0 / 17.3 px.
- CAPTURES.md started: section 1 (common 4.6 fields) + row 1 (flow-empty 1920) described. NEXT (session 8):
  1. Open each remaining file ONCE and add a row (14 captures at 1920, 15 at 1280x720, 12 sheets in comparisons/:
     cmp_c05_17-live-race, cmp_c05_page-02, cmp_c05_page-06, cmp_c06_page-07, cmp_c07_page-07, cmp_c07_page-06 at
     both sizes); add section 3 "Differences with their owning phase" (the lines of `FlowCapture.differences_of`) and
     note trick+landing share one tick.
  2. Tests: NEW `tests/capture/test_flow_capture.gd` (default: FLOW_SHOTS/FLOW_COMPARISONS constants cover the task
     states + all 5 callout kinds; refused args exit 1 "FLOW_CAPTURE_FAILED unknown shot: x"; LONG_TESTS: embedded
     headless full run, `await` the `run_finished` signal since headless `_run` now awaits frames, expect shots=15
     failed_checks=0); seam test in `tests/app/test_game_manager.gd` (embedded shell with `course_override` =
     load(`scenes/capture/flow_capture_chain_course.tres`): `get_context().course` is it, race screen course id
     `flow_capture_chain`). Run `--filter=res://tests/capture/`, `--filter=res://tests/app/`, hygiene, architecture.
  3. Docs: ARCHITECTURE section 5 capture-fixtures row (sixth fixture, flow_capture), ASSET_LICENSES 2.8 (rows for the
     fixture scene/script, chain .tres x2, make_chain_capture.gd, compare_finish_logs.gd, 30 captures, 12 sheets, logs;
     theme edit callout margins), TESTING_GUIDE (FLOW capture command + LONG test), DEVELOPMENT_STATUS + task log row,
     KNOWN_ISSUES KI-066 final run value, TD-054 note: callout style margins -8.
  4. Final `tools/dev/import`, full `tools/dev/run_tests` (< 60 s; record run_msec in COMMANDS 8.x and KI-066),
     `git diff HEAD -- project.godot` empty.

## Session 8 (2026-12-26) progress
- Opening the captures found 2 layout defects, both FIXED + tested:
  1. Offscreen markers of rivals behind the camera lay on each other (names unreadable, tick 3178 shots):
     `HudOffscreenMarkers.spread/edge_of/extent_of` (markers on one edge pushed apart by arrow/name extent +
     space_s, group re-centred, kept in the layer; keep_clear applied after). Test
     `tests/ui/test_hud_feedback.gd::_check_markers_apart` (3 rivals behind at 0.495/0.5/0.505: boxes apart,
     inside margin, outside centre, clear of panels; at 3 window sizes). Suite 342 ms.
  2. FLOW panel footer "OVERDRIVE READY" + "COMBO 15" cramped, panel grew 480 -> 485 px: theme
     `flow_panel_width` 480 -> 512. Test in `tests/ui/test_flow_hud.gd` 600-frame test: content min width
     (`get_minimum_size`) <= measure over all frames + the widest state (meter 100, combo 199 = 500 px;
     would fail at 480). `FLOW_HUD_WIDEST width=500.0 limit=512`. `--filter=res://tests/ui/` exit 0 (29 tests).
- Intermediate marker-only recapture (`--shots=...` 5 shots, logs `flow_capture_markers_*.log`) is SUPERSEDED by
  the FULL recapture after fix 2: both sizes exit 0, `shots=15 comparisons=6 saved=21 of=21 failed_checks=0`
  (logs `flow_capture_1920x1080.log`, `flow_capture_1280x720.log` overwritten with the new run).
- CAPTURES.md section 2.1 (15 rows at 1920x1080) and 2.2 (15 rows at 1280x720 + smallest text) WRITTEN from the NEW
  files. Sheets OPENED (not yet written into CAPTURES.md): all 6 at 1920x1080 and 4 at 1280x720 (c05 x3, c06).
  NOT yet opened: `comparisons/cmp_c07_page-07_1280x720.png`, `comparisons/cmp_c07_page-06_1280x720.png`.
  Sheet facts (for section 2.3): 1920-wide sheets; yellow header "FLOW HUD COMPARISON (C0x, task ...): binding,
  states, layout, hierarchy, readability, the clear centre and the effect caps." + "The in-engine panel shows
  IN-ENGINE | TEMPORARY ASSETS ... not final art."; left pane "REFERENCE (concept art, not in-engine): <file>" +
  part (17_live_race whole 835x470; page-02 x40-758 y155-558; page-06 x40-817 y152-590; page-07 whole page
  1200x675 with "compared: the POWERSTEP panel and the reward callouts" (c06) / "the FLOW panel (FLOW x3, 100 /
  100, OVERDRIVE READY)" (c07)); right pane "IN-ENGINE: 02-flow-hud-feedback c0x ed9cab9-dirty <size> seed <seed>"
  + "<state> at tick N: FLOW v / 100 STATUS, rank, time, km/h" (c06 subtitle has a stray " , " where the status is
  empty); both panes 960x540 (16:9); bottom "Known differences, each with the phase that owns it:" = the lines of
  `FlowCapture.differences_of` (5 lines c05, 6 lines c06/c07; c06/c07 sheets 912 px tall). 1280x720 sheets: the
  same layout with the 720 capture scaled into the pane (slightly softer). Reference art: 17_live_race/page-02/
  page-06 = the same live-race picture (3RD/4, BLAZE VEX ECHO BOLT with portraits, LAP 1/3, 00:24.317, minimap,
  lightning module icon left, FLOW ×2 slanted 7 segments cyan->purple, 087 KM/H); page-07 = "The runner's
  equivalent of drifting." with POWERSTEP / PERFECT DODGE / AERIAL TRICKS / RAIL GRIND cards and the bottom panel
  "FLOW ×3 100 / 100" 12 segments (8 cyan, 4 gold) + "OVERDRIVE READY".
- Section 3 of CAPTURES.md (differences with owning phase) still to write: the 4 common lines + c05/c06/c07 lines
  of `differences_of`, plus: KI-051 (sign hides the racer in a slide: perfect-slide, flow-ready shots; Phase 04/08);
  trick + clean landing share tick 3178 (one picture for both); LAP 1/3 + minimap vs RACE n + progress bar (Phase
  01 decision, not this task); pips/sparks small at 720p (Phase 09 final effects); marker names 14.7 px at 720p.
- COMMANDS.md: session 8 = new section 9 (not yet written): 9.1 marker fix + test run, 9.2 marker-only
  recapture (superseded), 9.3 panel width fix + test runs, 9.4 full recapture both sizes.

## SESSION 9 (2026-12-26) - START HERE
- Start: `tools/dev/import` exit 0; full `tools/dev/run_tests` exit 0: 114 suites, 847 tests, 0 failed,
  **`run_msec=58309`**; `git diff HEAD --stat -- project.godot` empty. Written into COMMANDS.md 9.7 (architecture
  run of session 8), 10.1-10.3; later 10.4 (long run) and 10.5 (final run). Next COMMANDS section, if any: 10.6.
- DONE in session 9: `tools/dev/run_tests -- --long` exit 0 (114 suites, 862 tests, included=15, run_msec=104601;
  COMMANDS 10.4); KNOWN_ISSUES KI-066 final value 58309 + H row; CAPTURES.md overdrive-active row explains the
  callout without amount (inferred: dodge confirmed at full meter, `meter_full_combo_only`).
- DONE: DEVELOPMENT_STATUS task log row (Phase 02 table, after `02-skilled-vs-safe`); TESTING_GUIDE rows for the
  new suites (10.4 app sentence, 11.2 test_boost_view, 12.2 test_racer_effects, 13.2 three ui suites + two fixes).
- DONE: last `tools/dev/import` exit 0 + `tools/dev/run_tests` exit 0 after the doc edits (114 suites, 847 tests,
  0 failed, `run_msec=58603`) -> COMMANDS 10.5; KI-066, H row and the status row carry 58309 and 58603.
- TASK COMPLETE (session 9): every acceptance criterion met as far as the tools allow; status returned `complete`.
  Next action for anyone: the independent review of the task (the supervisor schedules it); nothing open here.

## END OF SESSION 8 (supervisor wrap-up at 75 %) - START HERE IN SESSION 9
- Green in session 8 (each filter separately): ui (29 tests), capture (11 + long 3), app (50), hygiene (7, after
  wrapping 3 long lines; COMMANDS 9.6). NOT run since the session-8 edits: architecture filter, full default run.
- Session-8 code edits: `scripts/ui/hud_offscreen_markers.gd` (spread/edge_of/extent_of), theme
  `flow_panel_width` 512, `tests/ui/test_hud_feedback.gd` (_check_markers_apart), `tests/ui/test_flow_hud.gd`
  (panel width checks), NEW `tests/capture/test_flow_capture.gd`, `tests/app/test_game_manager.gd` (course seam
  test), `scripts/capture/flow_capture.gd` (2 lines wrapped only; same strings).
- Evidence complete: CAPTURES.md (all 42 files described), COMMANDS.md up to 9.6 (next 9.7).
- REMAINING (in order):
  1. DONE (session 8, after the wrap-up the supervisor said continue): `--filter=res://tests/architecture/` exit 0,
     `TESTS_SUMMARY suites=3 tests=31 failed=0` (not yet in COMMANDS.md; run again after the ARCHITECTURE edit).
  2. DONE: ARCHITECTURE section 5 capture row (sixth fixture), ASSET_LICENSES 2.8 (paths/counts/logs/tools column +
     paragraph for fixture, chain data and theme edits), TD-054 "Changes found by the captures", FLOW_SYSTEM 19.5
     (markers spread, panel 512), TESTING_GUIDE 13.3 paragraph "Captures of the FLOW feedback". STILL TO DO:
     DEVELOPMENT_STATUS + task log row, KI-066 final value (after the final run). Original list:
     Docs: ARCHITECTURE section 5 capture-fixtures row ("sixth fixture: task 02-flow-hud-feedback,
     scenes/capture/flow_capture.tscn + scripts/capture/flow_capture.gd extends hud_capture.gd; chain course via
     GameManager.course_override"); ASSET_LICENSES 2.8 rows (fixture scene/script, flow_capture_chain_course.tres,
     flow_capture_chain_script.tres, make_chain_capture.gd, compare_finish_logs.gd, 30 captures, 12 sheets, logs
     incl. flow_capture_markers_*.log, theme edits: callout margins -8 and flow_panel_width 512); TD-054 note
     (panel width 512; markers spread along an edge; KI-051 seen in captures); FLOW_SYSTEM section 19 (markers
     spread; panel width); TESTING_GUIDE (FLOW capture command, test_flow_capture LONG test, `--long`);
     DEVELOPMENT_STATUS + task log row; KNOWN_ISSUES KI-066 final run value (+ H row evidence CAPTURES.md).
  3. Final `tools/dev/import` + full `tools/dev/run_tests` (must be < 60 s: last full 58734 ms; session 8 added
     about +0.4 s: test_flow_capture 185 ms, game manager seam ~150 ms, hud_feedback +~60 ms). If >= 59.5 s, move
     `test_a_course_override_is_the_course_of_the_context_and_of_the_race` or another whole-race check to
     LONG_TESTS (never weaken a limit). Record run_msec in COMMANDS 9.7 and KI-066; `git diff HEAD -- project.godot`
     must be empty (check with `git diff HEAD -- project.godot`).

## EXACT NEXT ACTION (session 8 at the 65 % checkpoint) - superseded by the section above
1. DONE: all 42 files opened; CAPTURES.md complete (2.1, 2.2, 2.3 sheets, 3 differences). COMMANDS.md 9.1-9.4
   written; next is 9.5.
2. DONE (COMMANDS 9.5, all exit 0): `tests/capture/test_flow_capture.gd` (2 default 185 ms + 1 LONG 4.8 s) and the
   course seam test in `tests/app/test_game_manager.gd`. Next COMMANDS section 9.6. Original plan was:
   Tests: NEW `tests/capture/test_flow_capture.gd` (cheap default: FLOW_SHOTS cover flow-empty/below-40/ready/boost/
   each of the 5 callout kinds/tiers 1-3/overdrive-ready/active + reduced; `differences_of` names an owner phase;
   long full headless run only in LONG_TESTS (TESTING_GUIDE 5) awaiting `run_finished`); seam test in
   `tests/app/test_game_manager.gd` (`course_override` = load(`scenes/capture/flow_capture_chain_course.tres`)).
3. Docs: ARCHITECTURE section 5 capture-fixtures row (sixth fixture flow_capture); ASSET_LICENSES 2.8 (fixture
   scene/script, chain .tres x2, make_chain_capture.gd, compare_finish_logs.gd, 30 captures, 12 sheets, logs incl.
   `flow_capture_markers_*.log`; theme edits: callout margins -8, flow_panel_width 512); TD-054 note (panel width
   512, markers spread); FLOW_SYSTEM 19 (markers spread, panel width); TESTING_GUIDE; DEVELOPMENT_STATUS + task log;
   KNOWN_ISSUES KI-066 final run value.
4. Final `tools/dev/import`, full `tools/dev/run_tests` (< 60 s; last full 58734 ms + ~0.1 s new checks), record
   in COMMANDS 9.x and KI-066; `git diff HEAD -- project.godot` empty.

## Exact next action (session 7 at 65 %) - superseded by the section above
1. Headless dry run: `tools/dev/godot --headless res://scenes/capture/flow_capture.tscn -- --out-dir=res://development/autonomy/evidence/02-flow-hud-feedback/captures --cmp-dir=res://development/autonomy/evidence/02-flow-hud-feedback/comparisons`
   (expect `FLOW_CAPTURE_RESULT shots=15 ... failed_checks=0 ... display=headless`); fix failures (risks: GDScript
   `super._measure_layout`, const enum in dict, chain race with rivals, Overdrive after the fill).
2. Rendered: `tools/dev/capture res://scenes/capture/flow_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/02-flow-hud-feedback/captures --cmp-dir=res://development/autonomy/evidence/02-flow-hud-feedback/comparisons --commit=ed9cab9-dirty --log=res://development/autonomy/evidence/02-flow-hud-feedback/flow_capture_1920x1080.log`, same with 1280x720.
   Open each file once, describe it in CAPTURES.md (4.6 fields; smallest text at 720p).
3. Tests: `tests/capture/test_flow_capture.gd` (cheap default: constants + refused args; full headless run in
   `LONG_TESTS`); seam test in `tests/app/test_game_manager.gd` (course_override). Then docs (ARCHITECTURE capture
   row, ASSET_LICENSES 2.8 counts + fixture/tools rows, TESTING_GUIDE, DEVELOPMENT_STATUS + task log, KI-066 final),
   final `tools/dev/import` + `tools/dev/run_tests` (< 60 s), `git diff HEAD -- project.godot` empty.

## Exact next action (from session 6 at 66 %)
1. Start the rendered ten-race run in the background now (it needs no new code; command above), then write
   COMMANDS.md section 7 with its result and the comparison of hashes.
2. Write the chain generator tool and run it; add `GameManager.course_override` + test; write the FLOW capture
   fixture (shots: flow-empty, flow-below-40, flow-ready, each callout, powerstep tier 1, tier 2, gold-step,
   overdrive-ready, overdrive-active, reduced-effects on/off) and capture at 1920x1080 and 1280x720; open each file
   once and describe it in CAPTURES.md right away (section 4.6 fields; smallest text at 720p).
3. ARCHITECTURE capture-fixtures row, ASSET_LICENSES 2.8 counts, TESTING_GUIDE, DEVELOPMENT_STATUS + task log row,
   KI-066 final value; final `tools/dev/import` + `tools/dev/run_tests`; `git diff HEAD -- project.godot` empty.

## Exact next action (session 6, done: items 1-2 below)
1. `tools/dev/import`, full `tools/dev/run_tests` -> COMMANDS.md 6.5 (expect exit 0, 844 tests, ~58 s).
2. KNOWN_ISSUES (list above), then docs/FLOW_SYSTEM.md feedback section, docs/ARCHITECTURE.md section 5 rows
   (Interface FLOW panel, Camera; `tests/architecture/test_interface_document.gd` reads that document: run
   `--filter=res://tests/architecture/` after), docs/ASSET_LICENSES.md row for `assets/effects/racer_effects.tres`
   (+ captures later), docs/TESTING_GUIDE.md (KI-056 test; section 13 FLOW HUD suites; captures of FLOW),
   docs/DEVELOPMENT_STATUS.md + task log row.
3. Captures (plan in "Session 5 at the 65 % context checkpoint"), comparison sheets, CAPTURES.md, the rendered
   ten-race run, final import + run_tests, `git diff HEAD -- project.godot` empty.

## Exact next action (session 5, after the 65 % checkpoint) - superseded
1. Write COMMANDS.md section 6 (start-of-session run 59220; the optimizations; KI-056 test runs incl. the first
   failure; hygiene failure + fix; camera rerun) and move the stray section 3.2 block at its end up after 3.1.
2. Docs: TD-053, TD-054, TD-055, TD-052 item 4 (TECHNICAL_PLAN), FLOW_SYSTEM feedback section, ARCHITECTURE 5 rows,
   KNOWN_ISSUES (KI-056 resolved/decided, KI-064 resolved; dated paragraph; section H row), ASSET_LICENSES row
   for assets/effects/racer_effects.tres, TESTING_GUIDE (KI-056 test, LONG_TESTS unchanged), DEVELOPMENT_STATUS.
3. Full `tools/dev/import` + `tools/dev/run_tests`; then captures (next session if context is short), rendered
   ten-race run, final runs.

## Exact next action (session 5, superseded by the section above)
1. `tools/dev/import`, then full `tools/dev/run_tests`; record in COMMANDS.md section 6; act on the budget.
2. KI-056: add the driver test with synthetic frame sequences (1/60, 1/120, 1/165, irregular) to
   `tests/app/test_simulation_driver.gd` (frame at fraction 0 draws the previous tick; a lane change becomes visible
   at most one frame after the frame that steps its first tick); write TD-055 (keep the current drawing; reason in
   "Decisions taken in session 3" above), KNOWN_ISSUES KI-056 resolved (feel unverified, KI-007), KI-064 resolved.
3. Docs: TD-052 item 4 (offscreen indicators: `OffscreenIndicators`, inset, behind -> bottom edge, keep-out),
   TD-053 (racer effects + HUD speed lines/flash, caps, reduced flags = reduced_effects OR reduced_motion), TD-054
   (FLOW panel/callouts: empty state, READY at 40, OVERDRIVE READY at 100, segments 10 with marker after 4, FLOW
   paid per tick rule, callout 1.2 s, reserved region); docs/FLOW_SYSTEM.md feedback section; ARCHITECTURE section
   5 rows (Interface FLOW panel, Camera); ASSET_LICENSES rows (assets/effects/racer_effects.tres, theme/config
   edits if listed, captures); DEVELOPMENT_STATUS; TESTING_GUIDE if needed; task log row.
4. Captures C05-C07 + each callout + reduced effects on/off at 1920x1080 and 1280x720 via a capture fixture
   (copy `scripts/capture/hud_capture.gd` / `scenes/capture/hud_capture.tscn`; form in
   development/autonomy/evidence/01-hud-shell/CAPTURES.md), comparison sheets (ffmpeg wrapper) beside
   17_live_race.png and pages 2, 6, 7; CAPTURES.md by VISUAL_REFERENCE_MAP 4.6 (smallest text at 720p: HudMarker
   22 px -> 14.7 px, HudPlainS 22 px); open and describe every file. Needs an unlocked desktop (else blocker).
5. Rendered ten-race run (TESTING_GUIDE 10.1 via tools/dev/capture) -> `rendered_finish_runs.jsonl` + log in the
   evidence folder; hashes must equal the headless ten-finish values.
6. Final full import + run_tests with `run_msec` after; `git diff HEAD -- project.godot` empty.

## Exact next action (66 % checkpoint, session 4) - superseded by the section above
The two checks of `tests/camera/test_boost_view.gd` are FIXED in the file (run = `seconds_to_ticks - 1`; widening
reaches overdrive in `moves`, boost in `minor`) but NOT yet rerun. Next: run `tools/dev/run_tests --
--filter=res://tests/camera/`, then `--filter=res://tests/app/` (new race-screen feedback test, first run) and
`--filter=res://tests/ui/` + `--filter=res://tests/hygiene/`; record outputs in COMMANDS.md section 5 (first
camera run: exit 1 with the 2 failures above, suite 782 ms). Then the remaining list of "Still to do" above, in
order: HUD feedback suite, offscreen sweep test, debug skill read-out, KI-056, docs, captures, rendered run.
