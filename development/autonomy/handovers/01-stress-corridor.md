# Handover: 01-stress-corridor

## Goal
Representative stress corridor (Phase 01; 05; 09 gate step 1) as a second composition of the benchmark
harness: tier A kit + scheduled train-like blocker, tier B facades/near crowd (MultiMesh per segment), tier C
skyline (2 layers)/far crowd cards/sky/bounded far plane; four rigged racers on the real RaceSimulation via
SimulationDriver with recorded scripts at 18 m/s; follow camera; HUD shell; capped fx. Presets, layer switches,
`--simulation`/`--hud` switches, tier test (R11 + negative fixture), KI-027 memory experiment, smoke runs
(editor + exported release), budget compare, captures 1920x1080 + 1280x720, docs. Acceptance: task prompt.

## State after session 2 (2026-12-25) — first unit done (course, scripts, race bundle)
- Written and verified in session 2 (COMMANDS.md sections 2.1 to 2.3):
  - `resources/maps/stress_corridor_course.tres` (course_id `stress_corridor_01`; train car embedded as
    sub_resource, proxy ids of the train rows: rows 2, 3, 4 -> ids 34, 44, 54; gap row 21 lane 2 -> id 222;
    anchor 840 lane 2; 26 rows).
  - `resources/benchmark/stress_movement_config.tres` (pack values, base 18 = cap).
  - `scripts/benchmark/bench_stress_race.gd` (`BenchStressRace`: course, movement, simulation, scripts,
    match_id, race_id, race_seed 20261225; `load_default()`, `slots()`, `make_setup(first_event_id)`,
    `problems()`), data `resources/benchmark/stress_race.tres` (sim config = resources/movement/simulation_config.tres).
  - `tests/benchmark/record_stress_scripts.gd` (tool) -> `resources/maps/stress_scripts/stress_0..3.tres`:
    all clean alone and together at 60 and 120; race of four ends at tick 3794 (60/s) / 7589 (120/s);
    end hash 436114d41e67e9a7 (60/s), 0c73804cfec100c1 (120/s) for the together run (race seed 20261225,
    match 1, race 1 — the tool's own setup; the benchmark must use the same setup to reproduce it).
  - Import + run_tests after it: exit 0, 82 suites / 679 tests / 0 failed, run_msec=55157.
- No benchmark code, environment code, test suite or document changed yet.
- Baseline `tools/dev/run_tests` (session 2): exit 0, `TESTS_SUMMARY suites=82 tests=679 failed=0`,
  `TESTS_DURATION run_msec=55314`. **Only ~4.5 s headroom to the 60 s limit**: new default tests must be tiny
  (build each corridor once per suite and reuse it; no long sim runs; long checks go into a tool script or
  behind an argument, output stored as evidence).
- Do NOT re-read: benchmark.gd, bench_corridor/actors/kit/preset/args/census/recorder/result.gd,
  test_bench_corridor.gd, bench_fixture.gd, course_visuals.gd, race_course.gd, race_simulation.gd,
  simulation_driver.gd, race_screen.gd, racer_visual.gd, follow_camera.gd, proxy_schedule.gd, hazard_field.gd,
  clean_finish_checker.gd, race_events.gd, race_kit.gd, record_scripts.gd, recording_pilot.gd, 09, ART plan
  1.3/1.5/4-7/13, BENCHMARKING 1-4/7/11/12/14, ARCH 1-3/5, PHASE_01 3/4. Facts needed are below.

## Session 3 (2026-12-25) — in progress (environment kit being written, NOT yet imported/tested)
- Written (untested, no import yet): `scripts/environment/scenery_kit.gd` (SceneryKit: unit meshes,
  materials, `place`/`place_centered(s, lateral, height, size, yaw)`, `add_multimesh(..., instance_kinds)`,
  `add_mesh`, manifest `note/instance_count/count_of/segments_of/layer_hash`, `chunks()` (s_min/s_max per
  MultiMesh, tier), tier meta `scenery_tier` via `mark_tier/tier_of/add_holder`, `mix_seed/stream`),
  `scripts/environment/scenery_textures.gd` (runtime-generated facade albedo/emission, banner, crowd card;
  no files), `scripts/environment/corridor_scenery.gd` (CorridorScenery: `build_facades`, `build_crowd`
  per segment; counts Dictionary keys COUNT_KEYS; kinds facade_front_left/right, overhead_structure,
  banner_surface, tree_crown, spectator, crowd_card; near crowd ends 130 m, cards begin 130 m),
  `assets/environments/stress_corridor/crowd_figure.gdshader` (INSTANCE_CUSTOM r=phase g=cheer b=trousers).
- project.godot has `gdscript/warnings/untyped_declaration=2` (error): type every var, loop var, param.
- Also written (untested): `scripts/environment/corridor_skyline.gd` (CorridorSkyline: `build_segment`
  (kinds `skyline_tower_<depth>`), `build_far_plane(holder, s_from, s_to)`, static `make_environment()` sky +
  fog 0.0022 sky_affect 0), `scripts/environment/corridor_track.gd` (CorridorTrack: `build_segment` railings +
  hazard marks + 1 token/segment (`token_points`, `token_s`, `next_token_s(s)`), `build_gantries(holder, L)`
  instancing `scenes/track_segments/corridor_gantry.tscn` (meta scenery_tier A, CameraCollider layer 2),
  `note_course(visuals, layer, L)`, `build_train(holder, visuals, L)` rails + car windows/stripe children),
  CourseVisuals `build_static`/`build_moving` vars (default true; collider body only with static).
- BenchCorridor: added hooks `scenario_name()` ("greybox_corridor"), `on_measure_end(seconds)`,
  `freeze_at(seconds)` (= advance_to), `extra_record()` ({}). benchmark.gd NOT yet changed to call them.
- BenchPreset: added `corridor` ("greybox"|"stress", CORRIDORS), `fx_token_glow_particles` (0), both in
  describe(); `is_stress()`.
- END OF SESSION 3 STATE: items 1-4 below are WRITTEN (bench_stress_actors.gd, bench_stress_corridor.gd,
  bench_memory_probe.gd (BenchMemoryProbe.collect()), BenchArgs switches (KNOWN unchanged! new
  `SWITCH_NAMES` accepted via `unknown_names(KNOWN + SWITCH_NAMES)`; vars simulation_on/hud_on/
  switches_given), benchmark.gd (class by preset.is_stress(), BENCH_ERROR for switches with greybox,
  set_interval, on_measure_end, freeze_at, scenario_name, result.growth, memory.process_probe,
  merge(extra_record()), context.simulation/hud = on|off|not_built), BenchRecorder.growth_record()
  (window 10 s, tolerance nodes 10, static 4 MiB), both presets (fx_token_glow_particles 24,
  loop_blocks 7), BenchStressRace.local_slot = 3 — NOT yet in stress_race.tres (default used)).
  `tools/dev/import` exit 0 and `tools/dev/run_tests` exit 0 (82/679, run_msec=56003) — COMMANDS.md 3.2/3.3.
  The stress corridor has NEVER been built or run: expect runtime errors on first run.
- NEXT ACTION (session 4), in order:
  a. Headless smoke: `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --preset=
     stress_representative --warmup=1 --duration=2` (check exact headless command in BENCHMARKING section 12/
     greybox evidence) -> fix runtime errors; then rendered `tools/dev/capture` run.
  b. Greybox default hash check (must start d95c160cd165) with the default preset.
  c. Tests (tiny, test time ~56 s of 60!): tests/benchmark/test_bench_stress_corridor.gd (build once, cache
     records in a static var; counts/heavy/density/seed/layer-off; switches; hazard error <= 0.001 at three
     ticks; sim hash equal twice over a short interval) + tests/environment/test_corridor_tiers.gd (R11 scan of
     nodes under meta scenery_tier B/C: no CollisionObject3D/CollisionShape3D/script; crowd chunks s_min/s_max
     inside one segment via SceneryKit.chunks(); negative fixture tests/environment/fixtures/
     tier_violation.tscn). If time > 60 s, move heavy checks into a tool script with evidence.
  d. Smoke runs editor + exported release (representative, heavy), layer-switch runs, 60 s growth run,
     KI-027 (release + debug export), budget compare scenery-only
     (`--layers=track,facades,crowd,skyline --simulation=off --hud=off`), captures 1920x1080/1280x720 +
     composition sheet beside 17_live_race.png (ffmpeg), CAPTURES.md, bench*/INDEX.md, docs (BENCHMARKING
     new section 16 + args table additions, ARCHITECTURE 5, ASSET_LICENSES rows (shader, gantry scene,
     stress scripts .tres, runtime textures), KNOWN_ISSUES from KI-057, task log row).
- Original plan of items 1-5 (kept for reference):
  1. `scripts/benchmark/bench_stress_actors.gd` (BenchStressActors, Node3D): race = BenchStressRace,
     RaceSimulation + SimulationDriver(auto_advance=false) + InputScriptPlayer per script, one RaceEventBus
     (first_event_id = bus.last_event_id()+1 on restart), restart when `not driver.is_running()`, count
     restarts/hits(HIT)/falls(FELL) from driver.get_tick_events() in tick_completed, global tick counter,
     hash `SimHash.to_hex(sim.state_hash())` when global tick == round((warmup+duration)*tps)
     (`on_measure_end` steps on synchronously if behind, records ticks_after_interval); 4 RacerVisual
     (configure(params), set_variant(slot), show_racer(course, prev, cur, cur.tick, fraction)); FollowCamera
     (configure(load(FollowCamera.CONFIG_PATH), course), far=1000, reset(), follow_states(prev.motion,
     cur.motion, fraction, tick_s, frame_s)); HUD under CanvasLayer (RaceHud.SCENE_PATH, configure(course,
     sim_config, HudConfig.load_default(), load(HudRoster.PLACEHOLDER_PATH)), begin_race(bus, slot, race_id),
     show_state(state), advance(frame_s)); train via CourseVisuals.set_race_tick(prev.tick-prev.start_tick,
     cur..., fraction); simulation off = kinematic RaceState (s = 18*race time, lanes course.start_lanes,
     race length start_tick+ceil(finish/18/tick_s)+1 ticks); fx: 4 trails (local_coords false) + 4 sparks +
     1 ground streak + 1 token glow at `next_token_s`, amounts capped by fx_particle_cap; local slot 3 (Echo).
     freeze_at(6.0): fresh race stepped to tick round(6*tps), then show; add PROTOTYPE label for capture.
  2. `scripts/benchmark/bench_stress_corridor.gd` (BenchStressCorridor extends BenchCorridor): segments of
     preset.view_length_m; tier B segments -1..6, skyline -1..ceil((1120+1000)/160)-1, far plane; track =
     CourseVisuals(build_moving=false)+note_course+CorridorTrack; train = CourseVisuals(build_static=false)+
     note_course+build_train; per_view counts from SceneryKit.count_of + chunks; hash over BenchArgs.LAYERS
     from SceneryKit.layer_hash (fx/racers noted into SceneryKit too); census via BenchCensus.count(self).
  3. BenchArgs `--simulation=<on|off>` `--hud=<on|off>` (error with greybox preset); benchmark.gd: class by
     preset.is_stress(), hooks, context.simulation/hud, result.merge(extra_record()), growth from recorder
     series (add `series(name)` getter to BenchRecorder), memory.process_probe (OS.get_memory_info etc.).
  4. presets `resources/benchmark/preset_stress_representative.tres`, `preset_stress_heavy.tres`
     (corridor="stress", counts as representative/heavy, fx_token_glow_particles 24).
  5. `tools/dev/import`, fix errors; fast tests tests/benchmark/test_bench_stress_corridor.gd +
     tests/environment/test_corridor_tiers.gd (+ fixture tests/environment/fixtures/tier_violation.tscn).

## Facts gathered (exact APIs and constraints)
- **Hash guard**: greybox default hash `d95c160cd165` = BenchKit manifest over BenchArgs.LAYERS incl.
  train/racers/fx of BenchActors. Never touch bench_corridor/actors/kit or preset_representative/heavy.tres.
- **tests/data/test_obstacle_data.gd pins the file list of resources/obstacles/** -> NO new file there. Embed
  the train car CollisionProxy (+ProxySchedule) as `sub_resource` in `resources/maps/stress_corridor_course.tres`
  (static shapes reuse `resources/obstacles/{low_barricade,overhead_sign,full_blocker,gap}.tres` via ext_resource).
  Proxy boxes: low s±0.2 lat±1.0 h0-0.6 [low]; overhead s±0.2 lat±1.0 h1.0-3.0 [overhead]; blocker s±0.5
  lat±1.0 h0-3.0 [blocks]; gap s±2.5 lat±1.1 h0 [gap]; greybox scheduled_blocker [blocks, major] with schedule.
  CollisionProxy fields: id, route_id, s_min,s_max, lateral_min,max, height_min,max, tags (Array[StringName]),
  schedule (ProxySchedule: start_seconds, travel_seconds, delta_s, delta_lateral, delta_height, returns).
- RaceCourse (scripts/race/race_course.gd) exports: course_id, lane_count, lane_width_m, route_length_m,
  finish_s, checkpoints (PackedFloat64Array), start_lanes (per slot), countdown_seconds, time_limit_seconds,
  shape_keys, shapes, row_s (rising), row_cells (one char per lane, '.' free), anchors (RecoveryAnchor: route_id,
  s, lane). proxy id = (row+1)*10+lane. problems(): proxies' reach must be in (0, finish_s); anchor clear of
  proxies in its lane by 1 m; **gap rule not lane-limited**: no proxy reach in [anchor.s-1, gap reach_end).
  centerline: straight along -Z, `to_world(route, s, lateral, height)` = (lateral, height, -s).
- Racers do not interact (no racer-racer collision) -> record each script alone (one slot), as
  tests/race/record_scripts.gd does: `Kit.make_setup(rate, slots, speed)`, `Pilot.new(course, params, seed)`
  with dodge_share/wander_share/hop_share/home_lane/ignored, `pilot.decide(motion)`, step loop with
  `InputFrame.create(tick, bits, 0)`, store `times_seconds` (race time) + `pressed`; verify with
  `CleanFinishChecker.new(setup, slot)`, `.observe(sim, events)` per step, `.verdict(second, 0)`, `.summary()`.
  Pilot avoids a moving proxy over its WHOLE reach -> train lane 4 is never entered within [100, 756].
- RaceSimulation: setup(RaceSetup)->Error, step(inputs: Array[InputFrame]) -> events, copy_state_to(RaceState),
  get_tick(), get_start_tick(), get_limit_ticks(), get_params(), state_hash() (int; SimHash.to_hex()).
  RaceSetup: match_id, race_id, race_seed, first_event_id, config (SimulationConfig), movement, course,
  racer_slots (PackedInt32Array rising). RaceState.Phase COUNTDOWN/RACING/ENDED; racer_of_slot(slot).
  RaceEvents.HIT/FELL/RACE_ENDED. InputScriptPlayer.new(script, config, sim.get_start_tick()).write_frame(tick,
  inputs). SimulationConfig.tick_seconds(), ticks_per_second, max_ticks_per_frame.
- SimulationDriver: auto_advance=false; start(sim, config, provider(tick, inputs), bus); advance(delta)->ticks;
  get_previous_state/get_current_state/get_interpolation_fraction/get_tick_count/get_dropped_ticks;
  signal tick_completed(tick); is_running() false once ENDED.
- RacerVisual (extends RacerStandIn): configure(params), set_variant(slot), show_racer(course, prev_racer,
  cur_racer, current.tick, fraction). Model `scenes/characters/placeholder_racer.tscn`.
- FollowCamera: configure(load(FollowCamera.CONFIG_PATH), course); reset(); follow_states(prev.motion,
  cur.motion, fraction, tick_seconds, frame_seconds); avoidance on physics layer 2; FAR_M 1200 (benchmark may set
  camera.far for the bounded far plane, record it).
- RaceHud: `(load(RaceHud.SCENE_PATH) as PackedScene).instantiate()`, under a CanvasLayer;
  configure(course, sim_config, HudConfig.load_default(), load(HudRoster.PLACEHOLDER_PATH)); begin_race(bus,
  slot, race_id); show_state(state); advance(frame_seconds). Bus: RaceEventBus.new().
- CourseVisuals.build(course, sim_config): surface/lanes/edges/gates MultiMesh batches, TierAColliders (layer 2,
  boxes per gate post/beam), one MeshInstance3D per proxy (moving = box + gable `roof`), set_race_tick(prev_rt,
  cur_rt, fraction) with race tick = tick - start_tick. proxy_node(id), batch_size(), collider_boxes().
- Rules: R9 — scripts/environment, racers, app (P) must not name T classes (BenchKit, BenchPreset...) nor
  res://scripts/benchmark|scenes/benchmark|tests paths. R11 tier B/C: no collider, script, AI, replication.
  New scripts/ subfolders need a row in tests/architecture layer table -> do not add folders.
- **Budget file** budget_phase00_greybox_scene.json (scenery-only run is compared, never edited): p99 <= 4.165;
  draw_calls mean <= 397, max <= 414; primitives mean <= 209811, max <= 236420; objects mean <= 1887;
  distinct_materials <= 38; mesh_surfaces <= 3020; texture_bytes.max <= 330371072; video_bytes.max <=
  377622528; lights <= 1; shadow lights <= 1; particle_emitters <= 9; particle_count <= 352; nodes.count.max <=
  3241; collision_shapes <= 159; physics_bodies <= 13.
- 09: "bounded camera far ranges with intentional atmospheric haze"; crowd "simple instanced low-poly figures
  with shader-driven variation"; MultiMesh spatially chunked (per segment); visibility ranges for clusters.
- KNOWN_ISSUES: last id KI-056 -> new entries start at KI-057. KI-027 row text: "No RAM figure on an exported
  release build ... read 0 in the exported release build, in all 35 result files; the editor binary reports them".
- BENCHMARKING sections: 2 args (table lines 43-57), 3 formulas, 4 result file (table line 246+), 7 greybox
  corridor (435), 8 tests (499), 9 tools (517), 11 limits (635), 12 exported builds (700; run_build command:
  `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark <args>
  --out=results/<file>.json`, relative out resolves against the exe folder), 14 files (837). ARCH section 5
  Environment row is line ~2381.

## Design decisions (unchanged from session 1, with corrections)
1. Presets `preset_stress_representative.tres`, `preset_stress_heavy.tres`; BenchPreset gains
   `corridor: String = "greybox"` and `fx_token_glow_particles: int = 0` (both in describe(), additive).
2. New args `--simulation=<on|off>`, `--hud=<on|off>` (BENCH_ERROR with a greybox preset). With simulation off
   racers/camera/HUD get a kinematic stand-in state (s = 18 m/s * race time).
3. `BenchStressCorridor extends BenchCorridor` (scripts/benchmark/bench_stress_corridor.gd) overriding build /
   advance_to / composition_record; benchmark.gd picks the class by preset.corridor; `run.scenario` =
   `stress_corridor`; composition.corridor.loop_length_m = route length.
4. Environment code in scripts/environment (P, no T names): CourseVisuals gets `build_static`/`build_moving`
   (default true); new CorridorTrack (railings, gantry banners, hazard details, no colliders), CorridorScenery
   (facades, trees, banners, stands + MultiMesh crowd per segment with shader variation, visibility ranges),
   CorridorSkyline (2 layers, far crowd cards, sky, haze), own manifest class for hashes; SceneryTiers checker
   (R11) + negative fixture under tests/environment/fixtures.
5. Course `resources/maps/stress_corridor_course.tres` (course_id stress_corridor_01): 5 lanes, start lanes
   per slot [2, 0, 3, 1], lane 4 = train lane; finish 1080, route 1120, checkpoints 360/720, countdown 3,
   limit 110; train = 3 rows "....T" at s 109/128/147 (car 18 m x 2.0 m x 3.2 m, [blocks, major], schedule
   start 0, travel 60, delta_s +600, returns false => 10 m/s same direction, reach [100, 756]); hazard rows in
   lanes 0-3 every ~40 m; gap at ~880 in lane 2 with anchor 840 lane 2 and NO proxy in [839, 882.5]; one more
   anchor (e.g. 380 lane 2) optional.
6. Speed: `resources/benchmark/stress_movement_config.tres` (pack values, base_speed_mps 18 = cap); bundle
   Resource class `BenchStressRace` (scripts/benchmark) + `resources/benchmark/stress_race.tres`.
7. Scripts `resources/maps/stress_scripts/stress_0..3.tres`, recorded by `tests/benchmark/record_stress_scripts.gd`
   (SceneTree tool, not test_*; preload tests/race/recording_pilot.gd and race_kit.gd patterns), record at 120,
   verify clean at 60 and 120.
8. Run: driver advanced with scenario deltas; hits from HIT/FELL; restart in place at ENDED (count recorded);
   hash at global tick T_end = round((warmup+duration)*tps) taken in tick_completed; step on after the interval
   if behind (record count). Capture at 6.0 s: re-simulate fresh race to tick round(6.0*tps).
9. Result additions: `simulation`, `effects`, `growth`, `memory.process_probe`, `composition.per_view`.
10. Keep scenery-only inside the budget numbers above: few materials (<= 38 incl. CourseVisuals' ~12),
    MultiMesh/shared meshes, visibility ranges, small generated textures.

## Next action (exact)
1. Environment kit in scripts/environment (P; no T names): add `build_static`/`build_moving` vars to
   CourseVisuals (default true, used in build()); `corridor_track.gd` (railings per segment, gantry banners,
   hazard silhouette details, train windows/front; no colliders), `corridor_scenery.gd` (tier B per 160 m
   segment: 8 facade fronts/side, 2 overhead structures, 6 banners, 10 tree crowns, stands + 25 spectators in 2
   groups as MultiMesh chunks inside one segment, crowd ShaderMaterial with per-instance colour/phase; visibility
   ranges), `corridor_skyline.gd` (tier C: 12 towers in 2 depth layers, far crowd cards, sky, fog haze),
   `scenery_manifest.gd` (note/count/layer_hash), `scenery_tiers.gd` (R11 checker) + negative fixture
   `tests/environment/fixtures/`.
2. `scripts/benchmark/bench_stress_corridor.gd` (`BenchStressCorridor extends BenchCorridor`), BenchPreset
   `corridor`/`fx_token_glow_particles`, two presets, BenchArgs `simulation`/`hud`, benchmark.gd class choice +
   result additions; fast suites `tests/benchmark/test_bench_stress_corridor.gd`, `tests/environment/test_corridor_tiers.gd`.
3. Then smoke runs (editor + export), budget compare, KI-027 experiment, captures, docs.

## Open problems
- Test time headroom (~4 s; last run 56.0 s) is the main constraint for new default tests.
- Budget risk (scenery-only compare): `memory.texture_bytes.max` budget = the greybox value exactly
  (330,371,072, render targets only); the runtime-generated textures (~76 KB + mips) may breach it. Measure
  first; if it breaches, change how the corridor is built (e.g. `Sky.radiance_size` smaller, or fewer/smaller
  textures), never the budget. Draw calls (max 414) and materials (<= 38) also to be checked.
- Unverified API assumptions in new code: MultiMesh instance COLOR reaches the crowd shader's COLOR;
  winding of the generated figure mesh (clockwise = front); `QuadMesh.center_offset`; FollowCamera far set
  after configure.
