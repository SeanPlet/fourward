# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).

## State at the end of session 1 (2026-12-26), status partial
- Reading done; **no code or data file edited yet**. Written: this handover and
  development/autonomy/evidence/02-phase02-performance/COMMANDS.md (section 1: import exit 0; run_tests before:
  `TESTS_SUMMARY suites=116 tests=857 failed=0`, **run_msec=59010**).
- **Test-time constraint:** only ~1 s of room under 60 s. New expensive tests go into the suite constant
  `LONG_TESTS` (PackedStringArray of test method names; held back unless `tools/dev/run_tests -- --long`;
  tests/harness/runner.gd). Default-run additions must be tiny unit tests; if needed, move a heavy test of my
  scope into LONG_TESTS with the reason logged (slow suites in scope: tests/race/test_recorded_scripts.gd 5.4 s,
  test_race_determinism 2.9 s, test_race_progress 2.1 s, test_race_simulation 2.1 s).

## Facts learned (do not re-read)
- benchmark.gd: `_ready` builds `BenchStressCorridor` when `preset.is_stress()`, sets `stress.simulation_enabled`
  / `hud_enabled` from BenchArgs; `_build_result` writes context.simulation/context.hud ("on"/"off"/"not_built"),
  merges `_corridor.extra_record()` ({simulation, effects}), races record, growth, memory.process_probe.
- bench_stress_corridor.gd: `build` loads `BenchStressRace.load_default()` (stress_race.tres); `on_measure_end`
  calls `stress_actors.finish_interval()` BEFORE `hazard_error_m()` => KI-062. Fix: take
  `_hazard_error_at_end = stress_actors.hazard_error_m()` before `finish_interval()`.
- bench_stress_actors.gd: `build(race, preset, layers, simulation_on, hud_on, train, track, camera_far)`; camera
  uses `camera.follow_states(local_before.motion, local_now.motion, fraction, tick_s, frame_s)`; HUD
  `hud.configure(_course, _config, HudConfig.load_default(), roster)` (no flow config); `_start_race` makes
  setup via `_race.make_setup(first_event)`; `_on_tick_completed` counts HIT/FELL from driver.get_tick_events().
- SimulationDriver (scripts/app/simulation_driver.gd, NOT in scope): per tick `_input_provider.call(tick, inputs)`
  -> `_simulation.step(inputs)` -> `_event_bus.publish_all(events)` (HUD/audio listeners run here) ->
  `tick_completed.emit(tick)`. To time the step alone: stamp at end of `_provide_inputs`, stop at the first
  `event_confirmed` of the tick (connect BEFORE HUD/audio) or at `tick_completed` if the tick had no event.
- bench_stress_race.gd `make_setup` does not set `race_setup.flow` (null = FlowConfig script defaults). Add
  `@export var flow: FlowConfig = null` and set `race_setup.flow = flow` (null keeps old behaviour).
- bench_preset.gd: exports up to `fx_token_glow_particles` (line 54); `describe()` lines 76-91 lists fields;
  `is_stress()`. Plan: add export group "FLOW (task 02-phase02-performance)": `race_path: String = ""` (empty =
  stress_race.tres), `flow_effects: bool = false`, `audio_cues: bool = false`; add them to `describe()`.
- bench_args.gd: `KNOWN`, `SWITCH_NAMES = ["simulation","hud"]`, `SWITCH_VALUES ["on","off"]`, `switches_given`
  refused with a greybox preset. Add switches `flow-fx` and `audio` (tri-state: not given -> preset default).
- bench_index.gd `SWITCHES = {"simulation": "context.simulation", "HUD": "context.hud"}`: add
  `"FLOW effects": "context.flow_fx"`, `"audio": "context.audio"` (results without them unchanged).
- RaceEvents names: FLOW_GRANTED, BOOST_STARTED, OVERDRIVE_STARTED, PERFECT_ACTION, SKID_STARTED,
  POWERSTEP_QUALIFIED, POWERSTEP_CASHOUT (tag mini_turbo), MINI_TURBO_ENDED, HIT, FELL (scripts/race/race_events.gd).
- CourseVisuals draws only `opportunity_set.launches` (ramps); dodge/slide opportunities draw nothing => adding an
  opportunity set WITHOUT launches to stress_corridor_course.tres keeps composition hash 9ce9234277b4. No test
  pins a stress state-hash value (tests only compare two runs).
- Opportunity authoring: tests/flow/opportunity_author.gd (rules) + tests/flow/write_opportunities.gd (writes
  resources/maps/greybox_opportunities.tres). Need a stress twin: resources/maps/stress_corridor_opportunities.tres
  and `opportunity_set = ExtResource(...)` in stress_corridor_course.tres; then verify the Phase 01 scripts
  stress_0..3 stay clean (they press neither E nor Shift).
- Skilled pilot: tests/flow/skill_run_pilot.gd (`_init(Kind.SKILLED, course, params, ...)`, `decide(race_tick,
  racing_tick, racer) -> bits`, `held_bits()`, `powerstep_use` CHAIN/RELEASE/..., `boost_at_flow` (0 = boost at
  40; 100 = Overdrive)); recorder pattern: tests/flow/record_skill_runs.gd; stress recorder pattern:
  tests/benchmark/record_stress_scripts.gd (RECORD_RATE 120, verifies 60/120, `play()` returns end_hash).
  Base speed 18 m/s = cap, so boosts do not change speed (FOV/effects/cues still run).
- Effects: RacerEffects (scripts/racers) per racer: configure(RacerEffectsConfig.load_default(), race_seed+slot,
  RacerVisual.variant_color(slot)); per frame show_frame((prev.tick-prev.start_tick+fraction)*tick_s,
  racer_transform, now.motion, now.flow); caps: sparks 3 multimeshes x 24, pips lit 3x3, unlit 3, trail 20,
  accent 20 (instance_count fixed; visible_instance_count varies; get_drawn_count/get_instance_cap by node name
  SparksTier1..3, PipsTier1..3, PipsUnlit, Trail, Accent). Camera boost FOV/shake: `follow_racers(before, now,
  previous.tick, fraction, tick_s, frame_s)` (race_screen.gd).
- Audio: AudioManager.new(); configure(AudioCueSet.load_default(), flow_config) -> problems; begin_race(bus, slot,
  race_id) (resets its counters per race); show_state(state); advance(frame_s); signals cue_played/cue_dropped;
  get_active_voices(), get_voice_cap().
- KI-063 text: "section 12 of the report has no build column; section 14 item 6 counts twelve limits without
  headroom, the table shows eleven" (REV-01-performance-baseline-1.json I1). Fix by dated notes in entry 2.
- step_cost.gd (tests/race): workloads solo_scripted/four_scripted/four_no_input at 60/120 + REPLAY_COST; add
  FLOW workloads (solo: greybox_scripts/skill_skilled.tres; four: the new stress FLOW scripts on the stress course).
- Rendered-frame sim cost alternative without code: latency cost mode on the export
  (`tools/dev/run_build <exe> --resolution 1920x1080 -- --run=latency --mode=cost --tick-rate=60|120 ...`).

## Plan (decided)
1. Additions only: new preset resources/benchmark/preset_stress_flow.tres (same counts as stress_representative,
   race_path -> resources/benchmark/stress_flow_race.tres with FLOW scripts + flow = resources/flow/flow_config.tres,
   flow_effects true, audio_cues true); switches `--flow-fx` / `--audio`; FLOW effects on all four racers (TD
   entry). stress_representative keeps its Phase 01 meaning.
2. Opportunities on the stress course (no launch); record 4 FLOW scripts stress_flow_0..3 with SkillRunPilot
   (varied powerstep_use/boost_at_flow per slot), clean together at 60/120 (hits 0).
3. Result additions: `flow` per racer (grants, FLOW total, perfect actions, powerstep qualified, mini-turbos,
   boosts, overdrives), `flow_effects` (caps per effect, instance totals min/max = constant, max visible),
   `audio` (cap, most voices, played, dropped, driver), `simulation.step_usec` stats; KI-061: recorder pre-sizes
   frame/snapshot storage (record capacity/used/grew); KI-062 order fix + test with ticks_after_interval >= 1.
4. Exports (tools/dev/export release|debug "Windows Desktop" <name>; fall back to the engine command of A-042 if
   denied), runs via tools/dev/run_build ... -- --run=benchmark --preset=stress_flow ...: baseline, layers_1..5,
   layers_6_racers, layers_7_simulation, layers_8_hud, layers_9_fx, layers_10_flow_fx, baseline (+audio),
   res_720p, density_1_scale2, density_4_scale1, density_4_scale2 (1 cold + 3 warm each), races and races_debug
   (--warmup=0 --duration=330). Copy results byte for byte, index, check_runs.gd -> tables.md, compare tool vs
   entry 2 (EV2/bench/baseline_warm2.json) and the budget file.
5. Docs as listed in the task.

## Next action
Start step 1: edit scripts/benchmark/bench_preset.gd (new export group + describe), bench_stress_race.gd (flow),
bench_args.gd (switches), bench_index.gd (SWITCHES), benchmark.gd (pass flags, record context), then
bench_stress_corridor.gd / bench_stress_actors.gd. Run tools/dev/import after each class change.
