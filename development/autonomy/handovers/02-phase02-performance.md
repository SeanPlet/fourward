# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).

## State at the end of session 2 (2026-12-26), status partial
- Session 1: reading only; COMMANDS.md section 1 (import exit 0; run_tests before `suites=116 tests=857
  failed=0`, **run_msec=59010**).
- Session 2: more reading (below) and ONE probe; **still no code or data file edited.**
  Probe (not a measurement, headless, editor binary):
  `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --preset=stress_representative
  --warmup=0.5 --duration=1 --label=probe_head --out=res://development/autonomy/evidence/02-phase02-performance/probe/head_stress_representative.json`
  -> exit 0, `BENCH_RESULT valid=false reason="headless display server..." ... frames=145 hash=9ce9234277b4`.
  File: nodes monitor mean 507, census `nodes` 501, mesh_surfaces 268, distinct_materials 55, particle_emitters
  10, particle_count 376 (entry 2 baseline: census 466 "Nodes built", monitor 482). Phase 01 headless smoke
  (EV 01-stress-corridor dev/headless_smoke.json) had monitor 468. => **the Phase 02 HUD (callouts, boost
  overlay, offscreen markers of task 02-flow-hud-feedback) adds ~35 nodes to the Phase 01 composition** at
  HEAD: stress_representative will likely breach `nodes.count.max` 482 (headroom 0) of the Phase 01 file.
  Not yet logged in COMMANDS.md: add it as section 2 (probe).

## Session 2 code done (COMMANDS.md sections 2 and 3; import exit 0; probe OK; run_tests NOT run yet)
- Edited (additions only): bench_preset.gd (group FLOW: race_path, flow_effects, audio_cues; describe() adds
  them for stress presets only), bench_stress_race.gd (`flow`, `load_from(path)`, flow in make_setup and
  problems), bench_args.gd (SWITCH_NAMES + "flow-fx","audio"; flow_fx_given/on, audio_given/on,
  `flow_fx_for(preset)`, `audio_for(preset)`), bench_index.gd (SWITCHES + "FLOW effects","audio"; index text),
  benchmark.gd (refusal text keeps "apply to a stress preset only"; sets stress.flow_effects_enabled /
  audio_enabled; context.flow_fx/audio on|off|not_built; `_corridor.on_measure_begin`), bench_corridor.gd
  (no-op on_measure_begin), bench_stress_corridor.gd (load_from(preset.race_path); KI-062 order fixed:
  hazard_error_m() before end_measure()+finish_interval(); extra_record adds flow, flow_effects, audio,
  simulation.hazard_checked; composition.corridor adds flow_effects/audio/race_path; label line 2 adds
  "| FLOW fx on/off | audio on/off"), bench_stress_actors.gd (vars flow_effects_enabled/audio_enabled set
  before build; RacerEffects "flow_fx_<slot>" per racer, configure per race in `_begin_feedback`;
  follow_racers when flow fx on; HUD gets `_race.flow`; `_show_markers` when flow fx + HUD; AudioManager
  "audio" + cue signals; FLOW event counts per slot (run, race_1, meter max); step timer
  (`_provide_inputs` stamp, first event/tick_completed stop, 8192 fixed bins, begin_measure/end_measure);
  records flow_record(), flow_effects_record(), audio_record(), simulation.step_usec).
- Probe with `--flow-fx=on --audio=on`: effects 40 nodes / 496 instances constant; audio Dummy, cap 8; step
  mean 63.6 us; hash 9ce9234277b4; census nodes 550.
- NOT done yet: KI-061 (bench_recorder.gd pre-size), tests for the new code (tiny; KI-062 test with
  ticks_after_interval >= 1), FLOW scripts/opportunities/presets, docs.

## Key decisions (to write as rules R1.. in COMMANDS.md BEFORE the first measured run)
- Phase 01 composition keeps its meaning: `stress_representative` builds the HUD WITHOUT the Phase 02 feedback
  (add an optional flag to RaceHud/BenchStressActors so callouts/boost overlay/markers are not built when
  flow-fx is off; scripts/ui is in scope; default true keeps the game unchanged) -> expected inside all 17
  limits of the Phase 01 file (regression check of Phase 01 content on the Phase 02 build).
- Phase 02 composition `stress_flow`: FLOW scripts + FLOW effects (RacerEffects on 4 racers: 9 MultiMesh
  nodes + root each, 9 new StandardMaterial3D each; HUD feedback; camera follow_racers boost FOV/shake) +
  audio. Its count rows (nodes, materials, mesh surfaces, draw calls, objects) exceed Phase 01 limits by the
  additions. Plan: new metric paths for the additions (`flow_effects.*`, `audio.*`) budgeted in a new dated
  section 9 + new file `resources/benchmark/budget_phase02_flow_additions.json` (first measured budgets, by
  the method of section 6: present at density 4 at both render scales, all inside 4.165 ms). Record the tool
  output vs the Phase 01 file exactly (it WILL print BREACH rows for stress_flow); rule must say how judged.
  RISK: density_4_scale2 was 4.082 ms (0.083 ms margin) -> FLOW content may push it over 4.165 = real
  breach -> fix by effect caps/update rules or record gate blocked (then status not complete).
- 09 text (line 30): "Reserve headroom for all four athletes, UI, audio and card effects"; line 36: regression
  breaching agreed budget -> resolve or blocked; no relaxation. BUDGETS 8.4: first measured budgets "Adding any
  of them needs a new measurement by the same method"; 8.7: later content "confirms or refines them ... new
  dated section, with these values kept"; budget file note says the same.

## Facts learned (do not re-read)
- benchmark.gd `_ready`: builds BenchStressCorridor when preset.is_stress(); sets `stress.simulation_enabled`,
  `hud_enabled`; refuses switches for greybox (message names --simulation/--hud, section 16.3);
  `_build_result` context.simulation/hud = on/off/not_built; merges `_corridor.extra_record()`.
- bench_stress_corridor.gd: `race = BenchStressRace.load_default()` (line 66); `on_measure_end` (165-170)
  calls `finish_interval()` before `hazard_error_m()` (KI-062: move the hazard line first); `extra_record`
  returns {simulation, effects}; capture label line 2 names "01-stress-corridor | preset | layers | simulation
  | HUD" (capture_label_text, line 196).
- bench_stress_actors.gd: build(race, preset, layers, simulation_on, hud_on, train, track, camera_far);
  `_show` (366) draws racers, fx anchors (`_place_anchor` gives the racer transform), camera
  `follow_states(local_before.motion, local_now.motion, fraction, tick_s, frame_s)`, train, HUD
  show_state/advance; `_start_race` (279) makes setup `_race.make_setup(first_event)`, `driver.start(sim,
  config, _provide_inputs, _bus)`, `hud.begin_race(_bus, local_slot, race_id)`; `_on_tick_completed` counts
  HIT/FELL via driver.get_tick_events(). hud.configure(_course,_config,HudConfig.load_default(), roster) has no
  flow config (5th param flow_config exists, see race_screen line 418).
- Race screen wiring to copy (scripts/app/race_screen.gd): effects `RacerEffects.new()`;
  `configure(RacerEffectsConfig.load_default(), race_seed + slot, RacerVisual.variant_color(slot))`;
  per frame `set_reduced_effects(false)`, `show_frame((float(prev.tick - prev.start_tick) + fraction) *
  tick_s, racer_transform, now.motion, now.flow)`; camera `follow_racers(before, now, previous.tick, fraction,
  tick_s, frame_s)` (RacerState args); hits `_camera.note_hit(event.tick + 1)`; audio `AudioManager.new()`,
  `configure(AudioCueSet.load_default(), flow_config)` -> problems, `begin_race(bus, slot, race_id)`,
  per frame `show_state(current)`, `advance(frame_s)`; markers: `OffscreenIndicators.locate(camera.global_
  transform, camera.fov, aspect, place, MARKER_INSET)` + `hud.show_markers(slots, placements)`
  (MARKER_HEIGHT_M 1.0, MARKER_INSET Vector2(0.025, 0.045)); `race_setup.flow = context.flow_config`.
- RacerEffects (scripts/racers/racer_effects.gd): nodes SparksTier1..3, PipsTier1..3, PipsUnlit, Trail,
  Accent; `get_drawn_count(name)`, `get_instance_cap(name)`; caps from RacerEffectsConfig (spark_cap,
  PIP_COUNT, trail_cap, accent_cap).
- AudioManager: per-race counters reset in begin_race; signals cue_played(cue_id, tier, voice),
  cue_dropped(cue_id, tier); get_active_voices(), get_voice_cap(), get_most_voices(), static
  get_audio_driver(); voice_cap players named Voice%d.
- RaceHud (scripts/ui/race_hud.gd): configure(course, simulation, config, roster, flow?) line 66; begin_race
  96; show_state 120; advance 128; set_reduced_motion/effects; show_markers(slots, placements) 150;
  get_callouts() HudCalloutStack, get_boost_overlay() HudBoostOverlay, get_markers() HudOffscreenMarkers.
  NEXT: read lines 49-135 to see where feedback nodes are made (scene vs code) for the off flag.
- bench_preset.gd: add export group "FLOW (task 02-phase02-performance)": race_path "", flow_effects false,
  audio_cues false; add to describe() (composition hash is over layer hashes only -> unchanged).
- bench_stress_race.gd make_setup: add `@export var flow: FlowConfig = null`, `race_setup.flow = flow`
  (KI-064 for the benchmark; latency_cost.gd line 48 also sets none).
- bench_args.gd: SWITCH_NAMES ["simulation","hud"] -> add "flow-fx","audio" (tri-state: given or preset
  default); switches_given refused for greybox. bench_index.gd SWITCHES: add "FLOW effects":"context.flow_fx",
  "audio":"context.audio".
- BenchCompare budget = {"schema":"fourward.benchmark.budget/1","name","provisional","limits":[{metric,max|min,
  note}]}; tool: `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd --
  --result=<json> --budget=<json>` (exit 1 on breach) or `-- --a= --b=`.
- Stress course (resources/maps/stress_corridor_course.tres): 5 lanes, start_lanes (2,0,3,1), 26 rows, train
  cars id 6 shape "T" scheduled (+600 m in 60 s) in lane 4 rows 2-4; no opportunity_set yet.
- Opportunity author tests/flow/opportunity_author.gd: derive(course), excluded(course), set_text(course_id,
  opps, launches), SET_PATH greybox constant. Plan: tests/benchmark/write_stress_opportunities.gd writes
  resources/maps/stress_corridor_opportunities.tres from Author.derive minus scheduled proxies (reason logged),
  then `opportunity_set = ExtResource(...)` in the course (no launches => composition hash 9ce9234277b4 kept).
  MUST check the Phase 01 scripts stress_0..3 earn no FLOW_GRANTED by accident (else Phase 01 meaning changes).
- Skill pilot tests/flow/skill_run_pilot.gd: `_init(kind, course, params, simulation, flow, use)`,
  `decide(race_tick, racing_tick, racer)`, `held_bits()`, `boost_at_flow`; HOME_LANE const 2 used at lines
  181 (route), 304-305 (safe), 318-324 (weave), 629 (nearest lane). Plan: add `var home_lane := HOME_LANE` and
  optional `_init(..., home: int = HOME_LANE)` set before route(); replace those uses (default keeps G2
  bit-identical). Recorder pattern: skill_comparison_kit.record (lines 66-114: holds of E as hold_from/
  hold_until/hold_bits). Record 4 scripts stress_flow_0..3 (slot s, home = start lane, boost_at 0 or 100,
  CHAIN) at 120, verify alone+together at 60/120 with CleanFinishChecker, count grants/boosts/overdrives/
  mini-turbos; write resources/maps/stress_scripts/stress_flow_<s>.tres; race resources/benchmark/
  stress_flow_race.tres (flow = resources/flow/flow_config.tres); preset resources/benchmark/preset_stress_flow.tres.
- Exports in entry 2: `tools/dev/godot --headless --export-release "Windows Desktop" builds/<n>/<n>.exe`
  (A-042); this task's prompt offers `tools/dev/export release|debug "Windows Desktop" <name>` -> try it first.
  Runs: `tools/dev/run_build builds/<n>/<n>.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache]
  -- --run=benchmark --preset=... --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=..
  --label=.. --out=results/<label>.json`; copy with a script like EV2 copy_exported_results.gd (109 lines,
  SHA-256 compare); EV2 check_runs.gd (1293 lines) generates tables.md and checks the report rows.
- KI-063 text and KI-061/062 text: docs/KNOWN_ISSUES.md lines 256-258.
- Test time: ~1 s room under 60 s; new heavy tests into `LONG_TESTS` of the suite.

## HUD finding (session 2, read race_hud.gd 24-165)
The feedback nodes BoostOverlay, Markers, Frame/Callouts are nodes of scenes/ui/race_hud.tscn (NOT in scope)
held by @onready vars, so they cannot be left out of the Phase 01 composition. Decision: the Phase 01
composition at HEAD includes them; the rules must treat the HUD feedback nodes (and the effects/audio
nodes) as measured Phase 02 additions (census them by subtree in the result: add `flow_feedback_nodes` =
nodes under hud/BoostOverlay, hud/Markers, hud/Frame/Callouts), budgeted in BUDGETS section 9 by the method
of section 6 (BUDGETS 8.4/8.7 and the budget file note allow it), with the Phase 01 file unchanged and its
tool output recorded verbatim (it will print BREACH on nodes). Write this rule before any measured run.

## Next action
1. `tools/dev/run_tests` first (not run after the session 2 edits); fix any failure. 2. KI-061: read
scripts/benchmark/bench_recorder.gd, pre-size the frame/snapshot storage before the measured interval
(capacity from duration x a frame-rate bound, record capacity/used/grew) + tiny test. 3. Tiny tests in
tests/benchmark for the switches, records and the KI-062 order (a run with ticks_after_interval >= 1 reads
error <= 0.001). 4. Pilot `home_lane` (tests/flow/skill_run_pilot.gd), tests/benchmark/
write_stress_opportunities.gd + resources/maps/stress_corridor_opportunities.tres (drop scheduled proxies),
check Phase 01 scripts earn no FLOW, record stress_flow_0..3, resources/benchmark/stress_flow_race.tres and
preset_stress_flow.tres (counts of stress_representative, race_path, flow_effects true, audio_cues true).
5. Default `run_msec` < 60 s. 6. Rules, exports, measured runs, copy/index/check_runs, compare, step_cost, docs.
