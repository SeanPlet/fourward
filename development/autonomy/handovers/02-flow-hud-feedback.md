# Handover: 02-flow-hud-feedback

## Goal
Task 02-flow-hud-feedback (Phase 02, F2, visual): bind the FLOW panel to real FLOW state, callouts
(PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GOLD STEP), Powerstep sparks/pips/trails, boost and
Overdrive trails, boost FOV + hit shake + offscreen indicators in scripts/camera, debug skill read-out,
KI-056 decision (TD), captures C05-C07 with comparison sheets, the rendered ten-race run, documents.
Acceptance criteria: see the task prompt (unchanged). Not in scope: sounds, captions, final art, menus.

## State after session 1 (2026-12-26)
- **No game code, test or document changed yet.** Session 1 read the spec and code (the supervisor's
  checkpoint came at 67 % of the context while reading). The tree is HEAD ed9cab9 plus the supervisor's
  ledger edits.
- **Baseline recorded:** `tools/dev/import` exit 0 and `tools/dev/run_tests` exit 0 before any change:
  `run_msec=55781`, 108 suites, 823 tests, 0 failed (evidence `COMMANDS.md` section 1). The three `ERROR:`
  lines of that run are the deliberate probes of `tests/app/test_scripted_race_runs.gd` and
  `tests/racers/test_racer_visual.gd`. Budget left for new suites: about 4 s under 60 s.
- Files written: this handover; `development/autonomy/evidence/02-flow-hud-feedback/COMMANDS.md`
  (section 1). Next sections of COMMANDS.md start at 2.
- Session 1 ended at the supervisor's 75 % message with status partial; no unit was left half done.

## Facts gathered (so session 2 need not re-read)
- **Required reading done:** PHASE_02 plan (sections 3, 8 P8), FLOW_SYSTEM.md (events section 9, log 10,
  Powerstep 15, launch 16), 01 "HUD and audiovisual feedback", MASTER 6/10/13/14, 08 sections 3/5/6/7, 13
  section 3, VISUAL_REFERENCE_MAP (sections 2-6), TD-009/010/014/037-040, KI-008, KI-056, KI-064.
- **Numbering:** last TD is TD-051 (new entries start TD-052); last KI is KI-068 (new ones KI-069+).
  KNOWN_ISSUES has a dated update paragraph per task at the top, section C table rows, and section H rows
  (one row per Phase 02 task: task, date, opened, closed, changed, evidence).
- **KI-064 names this task:** load `resources/flow/flow_config.tres` into `RaceSetup.flow` in
  `scripts/app/race_screen.gd` (`start_local_race`) and `scripts/app/scripted_race_runs.gd` (~line 159),
  with a test that the race takes the data file. Defaults equal the file, so hashes do not change.
- **HUD (task 01-hud-shell):** `RaceHud` (`scripts/ui/race_hud.gd`, scene `scenes/ui/race_hud.tscn`, nodes
  under `Frame`: RankPanel, RacePanel, FlowPanel (PanelContainer anchored bottom-left), SpeedPanel, EndPanel,
  Countdown). `configure(course, sim_config, HudConfig, HudRoster)`, `begin_race(bus, local_slot, race_id)`
  connects `bus.event_confirmed` to `HudViewModel.observe_event`, `show_state(state)` calls
  `_model.update(state)` and `_flow.update(state, _local_slot)`, `advance(frame_seconds)`,
  `set_reduced_motion`. `FlowViewModel` today: `set_source(Callable)`, `has_value()`, `get_value()`,
  `clear()`, `update(state, slot)`, signal `changed` (empty state; to be rewritten).
  `HudFlowPanel`: title label "FLOW" + `flow_segments` (10) Panels with style `segment_empty`;
  `bind(model, log)`; `_on_changed` only counts `&"flow"`. `HudAssignmentLog.set_text(label, key, text)` /
  `count(key)` / `get_counts()`. `HudViewModel` pattern: one signal per group, emitted only on change.
- **Theme** `resources/ui/fourward_theme.tres`: palette colours (type `FourwardPalette`) ink, panel, white,
  secondary, pink, cyan, purple, yellow, red; layout constants (`FourwardLayout`) margin 32, space_s/m/l,
  flow_panel_width 480, flow_segments 10, flow_segment_height 22, name_size_min 18, ...; styles
  (`FourwardStyles`) plate, rank_plate, row, local_row, flow, segment_empty, speed, end, track, track_fill;
  label variations HudCountdown, HudDisplayXL/L/M/S, HudPlainM/S, HudRankOrdinal, HudRowName(Local).
  `UiTheme.color/measure/style/font/font_size/type_font/prepare_label/overhang`. No colour literal in HUD
  scripts/scenes (test in tests/ui; extend it to every new HUD script and scene).
- **Texts:** `resources/ui/ui_text_en.tres` (`UiTextCatalog`: keys/texts PackedStringArrays, keys in
  capitals), read via `UiText.text(key)` / `UiText.format(key, dict)`. Add the callout and readiness keys.
- **HudConfig** (`scripts/ui/hud_config.gd`, data `resources/ui/hud_config.tres`): go_seconds, swap_seconds,
  speed_digits, `problems()`. Callout duration etc. can be added here (data + defaults test).
- **Race screen** `scripts/app/race_screen.gd`: `refresh_view(frame_seconds)` draws
  `_racer.show_racer(course, before, now, current.tick, fraction)`, then
  `_camera.follow_states(before.motion, now.motion, fraction, tick_seconds, frame_seconds)`, course visuals,
  then `_hud.set_reduced_motion`, `_hud.show_state(current)`, `_hud.advance(frame_seconds)`.
  `_add_overlay()` builds the HUD on CanvasLayer "Overlay". `AppContext` (`scripts/app/app_context.gd`) has
  `reduced_motion`; add `reduced_effects` there. Rivals are driven by scripts and not drawn in the world.
- **Camera** (`scripts/camera`): `FollowCameraModel.new(config, course)`, `follow_states(prev, cur, fraction,
  tick_seconds, frame_seconds)` -> `advance(...)`; `get_fov()` returns `config.vertical_fov_degrees` (boost
  FOV goes here); `DampedSpring.follow(to, rate, seconds)` is the exact critically damped solution (use it for
  the FOV so V4 holds); `FollowCamera` (Camera3D) sets `fov = _model.get_fov()` in `_place`.
  `FollowCameraConfig` (data `resources/camera/follow_camera_config.tres`, `problems()`); its defaults are
  checked by `tests/data/test_camera_defaults.gd` (extend for new fields). `ViewProjection.place_from(
  transform, fov, aspect, point)` gives screen shares (use for offscreen indicators). V2/V7/V4 checks live in
  `tests/camera` (camera_kit.gd, test_stable_view.gd, test_follow_camera_model.gd).
- **FLOW state/events** (read-only for presentation): `RacerState.flow` = `FlowComponent` (meter, combo_count,
  grace_ticks_left, boost `BoostState` kind/ticks left/cooldown, powerstep `PowerstepState` chain/charge/
  mini-turbo tier and ticks/lockout/skid). Events: `perfect_action` (magnitude = opportunity id, tag
  perfect_dodge / perfect_slide / trick / perfect_landing), `flow_granted` (magnitude = FLOW paid, same tick),
  `powerstep_qualified` (magnitude = charge, tag powerstep / hyperstep / gold_step), boost_started/ended,
  overdrive_started/ended, combo_changed, combo_expired, flow_lost, skid_started, powerstep_cashout,
  chain_expired, mini_turbo_ended, skill_missed, landing_penalty. A rejection publishes no event (skill log
  only). Skill log: `RaceSimulation.get_skill_log()` copies of `SkillLogEntry` (tick, slot, key, group,
  outcome, reason, base, multiplier, FLOW change, meter, combo; Powerstep records: opportunity, start tick,
  last safe initiation, tier). CLEAN LANDING = perfect_action tag perfect_landing; GOLD STEP =
  powerstep_qualified tag gold_step.
- **Real-state sources for captures:** `resources/maps/greybox_scripts/skill_skilled.tres` (11 perfect
  dodges, 10 slides, trick + landing, chains cashed at tier 2, 19 boosts, no Overdrive). Gold Step needs three
  qualified transitions: the chain course of `tests/flow/powerstep_kit.gd`. Overdrive: play skill_skilled with
  BOOST presses filtered until the meter is 100 (state from real grants), then press.
- **Debug module:** `scripts/debug/debug_tools.gd` (+ `state_readout.gd` F4, `collision_display.gd` F3),
  loaded by `GameManager` by path only in debug builds (`debug_build_check` injectable). Nothing outside
  scripts/debug names a debug class (tests use `call`/`has_method`).
- **Existing capture fixture to copy:** `scripts/capture/hud_capture.gd`, `scenes/capture/hud_capture.tscn`
  (read `development/autonomy/evidence/01-hud-shell/CAPTURES.md` for the exact `tools/dev/capture` form).

## Plan (in order)
1. `tools/dev/import`, `tools/dev/run_tests` -> record `run_msec` BEFORE in evidence COMMANDS.md.
2. FlowViewModel from RaceState copies + confirmed events (value, lit segments, READY at 40 not 39,
   OVERDRIVE READY at 100, combo count + tier, boost/Overdrive running, charge); tests at 60/120 tick/s;
   update test over 600 frames (instance ids constant, assignment counts only on change).
3. HudFlowPanel binding (10 segments = 10 FLOW each, threshold marker after segment 4, gold accent at 100),
   three pips; callout lane in a reserved region next to the FLOW panel (outside x 0.25-0.75, y 0.2-0.8 at
   1920x1080, 1280x720, 2560x1080), shape + label per state, documented duration.
4. Effects in scripts/racers with fixed caps (own pooled particles so counts are testable), reduced effects.
5. Camera boost FOV (DampedSpring) + bounded deterministic hit shake + offscreen indicators; tests.
6. Debug skill read-out; KI-056 TD entry + implementation/tests; KI-064 data file load.
7. Captures + comparison sheets + CAPTURES.md; rendered ten-race run; documents; final import + tests.

## Exact next action
Plan step 1 is done. Start plan step 2: read `tests/ui/test_hud_view_model.gd`, `tests/ui/test_race_hud.gd`
and `tests/ui/test_ui_theme.gd` (test style, the colour-literal check to extend), `scripts/flow/
flow_component.gd`, `boost_state.gd`, `powerstep_state.gd` (field names) and `scripts/race/race_events.gd`
(event constants), then rewrite `scripts/ui/flow_view_model.gd` with its suite
`tests/ui/test_flow_view_model.gd` (60 and 120 ticks/s, scripted RaceState sequences through a real race or
restored FLOW states as `tests/flow/flow_kit.gd` does). Keep each new suite short (the run has ~4 s left).
