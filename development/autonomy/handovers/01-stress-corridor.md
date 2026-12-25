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

## Session 4 (2026-12-25) — corridor RUNS (headless + rendered valid=true); visual fixes done
- First headless + rendered runs work (no runtime error). Scratch outputs in evidence `dev/` (not cited).
- Fixed: (1) racers overlapped (same s, same lane) -> new `tests/benchmark/lane_keeping_pilot.gd` (extends
  tests/race/recording_pilot.gd; avoids lanes of earlier-recorded racers) used by record_stress_scripts.gd;
  re-recorded: all clean 60/120; TOGETHER 60/s end_hash=1859eed5d756ba21 shared_lane_ticks=1380 (structural:
  train blocks lane 4 over [100,756]) capture_tick_lanes=0:1,1:0,2:3,3:4 (four distinct lanes at tick 360).
  (2) facade emission was WHITE with op ADD (adds to texture) -> BLACK. (3) skyline layers moved to lateral
  42 m (+90 per layer), fog 0.0012, darker tower tints -> towers visible at vanishing point. (4) trails now
  local coords with +Z velocity = race speed; `_freeze_effects()` in freeze_at (preprocess=lifetime,
  speed_scale 0, restart(true)) -> deterministic captures. (5) crowd seats centred on stand, STAND_FIRST_ANCHOR
  0.9 -> near crowd visible at capture. Sun warm (1,0.94,0.84) 1.1.
- Probe tools (keep, documented as tools): tests/benchmark/probe_stress_race.gd (racer lanes at ticks),
  tests/benchmark/probe_stress_crowd.gd (chunk AABBs in a rendered window).
- Scenery-only census (headless): distinct_materials 28, mesh_surfaces 217, nodes 335, shapes 12, bodies 4.
- Rendered full representative (dev): draw_calls 264, primitives 54266, p99 ~2.2-2.9 ms.
- Greybox default headless run after all changes: hash=d95c160cd165 (guard holds).
- NOT yet done in session 4: COMMANDS.md section 4 (write it: record tool output above, smoke outputs, greybox
  hash), import + run_tests after the session-4 edits, tests (c), runs (d), docs.
- `tools/dev/import` after session-4 edits: exit 0, no SCRIPT ERROR (not yet in COMMANDS.md).
- Written (untested): `scripts/environment/scenery_tiers.gd` (SceneryTiers: static `violations(root)` ->
  lines for tier B/C nodes that are CollisionObject3D/PhysicsBody3D/CollisionShape3D/CollisionPolygon3D or have a
  script; `count(root, tier)`; `chunk_violations(chunks, layer, segment_length)` tolerance 0.001),
  fixture `tests/environment/fixtures/tier_violation.tscn` (+ `tier_marker_script.gd`): expected 4 violation
  lines: NearScenery/FacadeWithBody (collision object, physics body), NearScenery/FacadeWithBody/Shape
  (collision shape), DistantScenery/ScriptedCard (script), DistantScenery/CrowdArea (collision object); not
  reported: NearScenery/CleanFacade, SolidScenery/CameraCollider (tier A).
- Test API facts: suites `extends "res://tests/harness/suite.gd"`, auto-found as tests/<area>/test_*.gd;
  helpers check/check_eq/check_ne/check_near/check_not_null/fail/skip/scene_tree()/set_up()/tear_down();
  no orphan/leak check in the harness. Whole embedded benchmark run: see tests/benchmark/test_bench_result.gd
  lines 370-407 (instantiate scene, `user_args = UserArgs.new(args)`, `embedded = true`, connect
  `run_finished`, add to root, `set_process(false)`, then `step_frame(usec)` repeatedly; `is_finished()`,
  `get_result()`). Build directly: `BenchStressCorridor.new()`, set simulation_enabled/hud_enabled, add to
  root, `build(preset, layers, density, seed)`; presets via `BenchPreset.load_named("stress_representative")`.
## END OF SESSION 4 STATE (authoritative; read this first)
- DONE + VERIFIED: tests/environment/test_corridor_tiers.gd (5 cases, incl. negative fixture) and
  tests/benchmark/test_bench_stress_corridor.gd (11 cases: counts rep/heavy/density 0.4, seed hash, layer off,
  race 360 ticks twice same hash + 18 m/s, hazard error <= 0.001 at 3.5/6/10 s, switches, effects fixed,
  BenchArgs switches + greybox refusal, embedded stress run). Full `tools/dev/run_tests`: exit 0, 84 suites,
  695 tests, 0 failed, run_msec=56966 (3 s headroom: add NO more default tests). COMMANDS.md section 4 written
  (4.1-4.6) incl. record tool output, greybox hash d95c160cd165, import/tests.
- Remaining work, in order (item d of the plan + docs):
  1. Smoke runs into evidence `bench_editor/` and `bench_export/` (+ INDEX.md each via
     `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=<folder> --out=<folder>/INDEX.md`):
     editor: `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync --
     --preset=stress_representative --label=smoke-representative --out=res://development/autonomy/evidence/01-stress-corridor/bench_editor/smoke_representative.json`
     (default warmup 5/duration 20) and the same with `stress_heavy`; layer runs `--simulation=off`,
     `--layers=track,facades,crowd,skyline,train,fx` (racers off), `--hud=off`, `--layers=...without fx`
     (each valid=true; record layer set); growth run `--duration=60`; scenery-only
     `--layers=track,facades,crowd,skyline --simulation=off --hud=off` then compare:
     `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<json> --budget=res://resources/benchmark/budget_phase00_greybox_scene.json`
     (record output + exit code; breach -> change construction, never counts/budget).
     Export: `tools/dev/export release "Windows Desktop" stress_release` then `tools/dev/run_build
     builds/stress_release/stress_release.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark
     --preset=stress_representative --out=results/smoke_representative.json` (+ heavy); copy result JSONs into
     evidence bench_export/ via Read/Write. KI-027: look at memory.process_probe in the release result
     (os_static_memory_usage is 0 in release per meaning text); if no non-zero process RAM figure ->
     `tools/dev/export debug "Windows Desktop" stress_debug` and run it to show memory reported; KI-027 stays open.
  2. Captures (captures/): 1920x1080 and 1280x720, all layers + one per layer set
     (`--capture=res://development/autonomy/evidence/01-stress-corridor/captures/<id>_stress-corridor_<state>_<w>x<h>.png`,
     names per VISUAL_REFERENCE_MAP 4.3), composition sheet beside 17_live_race.png via tools/dev/ffmpeg
     (cmp_..._17-live-race_<w>x<h>.png, panel labels per 4.5), CAPTURES.md rows per 4.6 (open + describe each).
  3. Docs: BENCHMARKING (args table rows `--simulation`, `--hud`, presets stress_*; new section 16 on this
     corridor incl. lane-keeping pilot, shared_lane_ticks 1380, result additions simulation/effects/growth/
     memory.process_probe/composition.per_view; files section 14 additions; sections 2-4 additions only),
     ARCHITECTURE section 5 rows (scripts/environment new files), ASSET_LICENSES rows (crowd_figure.gdshader,
     corridor_gantry.tscn, stress_scripts/*.tres, stress course, presets, runtime textures, fixture),
     KNOWN_ISSUES from KI-057 (shared lanes; KI-027 update), task log row in DEVELOPMENT_STATUS.
  4. Final `tools/dev/import` + `tools/dev/run_tests`; `git diff HEAD -- project.godot export_presets.cfg`
     must be empty (run `git diff --stat HEAD -- project.godot export_presets.cfg`).
- Previous next-action list (done in session 4, kept for reference): write tests/environment/test_corridor_tiers.gd (static-cached full build; cases: no
  B/C violations + counts B>0,C>0; every CollisionObject3D tier A, layer 2, mask 0; crowd chunks inside one
  segment; negative fixture 4 lines + fake crossing chunk; scenes/track_segments/*.tscn clean) and
  tests/benchmark/test_bench_stress_corridor.gd (per_view counts representative; heavy = 2x six counts;
  density 0.4 -> 3,1,2,4,10,5; same seed same hash / other seed other hash equal counts; crowd layer off ->
  other layer hashes equal; sim on: set_interval(1,1), advance_to in 1/60 steps to 2.0, finish_interval ->
  ticks 120, hits 0, hash equal in two builds; hazard_error_m <= 0.001 at scenario 3.5/6/10 s with layers
  ["train"]; simulation off kinematic + hud off -> hud null; effects amounts constant; one embedded run of
  benchmark with stress preset + `--simulation=off --hud=off` valid result keys simulation/effects/growth/
  memory.process_probe; greybox + `--hud=off` -> exit 1 BENCH_ERROR). Keep total test time < 60 s (was 56 s).

## SESSION 7 (2026-12-25) — docs in progress (read this first)
- DONE: docs/BENCHMARKING.md complete: 5.5 bullet (switches = configuration), 9 index note (layers cell
  `all; HUD off`), 14 rows (new files), new section 16 (16.1 commands/construction/layers table, 16.2 counts,
  16.3 course/scripts, 16.4 race/switches/hazard, 16.5 effects/growth, 16.6 memory KI-027, 16.7 budget
  compare, 16.8 tests, 16.9 captures/sheet, 16.10 limits). Facts checked against code + evidence files.
- DONE too: ARCHITECTURE section 5 (header, intro sentence, Benchmark harness, Environment, Capture fixtures
  rows); ASSET_LICENSES new section 2.7 (4 columns: shader, generated textures, scenes+data, evidence);
  KNOWN_ISSUES (preamble paragraph, KI-022/027/029/030 updates, new KI-057 lanes, KI-058 texture budget,
  KI-059 test time; count 59 entries, 31 OPEN).
- DONE + RECORDED (COMMANDS.md session 7, sections 7.1-7.3): final `tools/dev/import` exit 0 (no error line);
  `tools/dev/run_tests` exit 0, 84 suites / 695 tests / 0 failed, run_msec=57186; greybox headless hash
  d95c160cd165; `git diff HEAD -- project.godot export_presets.cfg` empty; BENCHMARKING diff sections 2-4
  additions only (one removed line is section 9 line 588, extended).
- SESSION 7 END: DEVELOPMENT_STATUS paragraph ("Since the ninth row below ...") and the task-log row are
  WRITTEN. Every acceptance criterion is met and evidenced (COMMANDS.md sections 1-7, CAPTURES.md, three
  INDEX.md). Task returned as status complete. Nothing remains. (DEVELOPMENT_STATUS is read by no test, so the
  run of COMMANDS 7.1 stands; the supervisor re-runs import and tests.)
- (Done; kept for reference) REMAINING (only these, then return status complete):
  1. docs/DEVELOPMENT_STATUS.md: add paragraph "Since the ninth row below (task `01-stress-corridor`): ..." after
     the paragraph ending "679 tests and takes about 56 s of its 60 s." (line ~266), and one task-log row after
     the `01-input-latency-tick-rate` row (line ~277, before blank line + "## Where to look"). Columns: Task id |
     Date | What now exists | Exact verification commands | Result | Evidence path | Unverified items. Facts:
     COMMANDS 5.x/6.x/7.x, BENCHMARKING 16; KNOWN_ISSUES 59 entries (6/9/31/13); tests 84/695, 57.2 s.
     Do NOT re-read DEVELOPMENT_STATUS rows (very long); edit with old_string = the unique text
     "679 tests and takes about 56 s of its 60 s." and the row start "| `01-input-latency-tick-rate` | 2026-12-24 |"
     is unique — append the new row by anchoring on the end of that row: "The task has not been reviewed
     independently yet |\n\n## Where to look".
  2. Return structured output (status complete; commit message
     "feat(benchmark): add representative stress corridor with fake skyline and crowd tiers").

## END OF SESSION 6 (authoritative; read this first)
- ALL CODE, RUNS, CAPTURES, SHEETS, EXPORTS, INDEXES, COMMANDS.md (through 6.5) AND CAPTURES.md ARE DONE
  with the final code. Last full `tools/dev/run_tests` after the last code change: exit 0, 84/695/0,
  57433 ms (COMMANDS 6.4). Since then only evidence files and docs/BENCHMARKING.md changed.
- docs/BENCHMARKING.md DONE so far (additions only): section 2 two arg rows (`--simulation`, `--hud`) +
  paragraph "The stress corridor" after "Number limits"; section 4 four table rows (growth,
  memory.process_probe, simulation, effects) + bullet "Additions of task 01-stress-corridor".
  Those rows cite **sections 16.2, 16.4, 16.5, 16.6 which DO NOT EXIST YET** -> write them.
- NEXT (exact, in order):
  1. BENCHMARKING: new `## 16. The stress corridor` at the END of the file (after 15.8) with 16.1 what it
     is/commands (presets, layers, tiers A/B/C, R11, PROTOTYPE), 16.2 counts per view (ART plan 13.4: 8/8
     fronts, 2 overhead, 6 banners, 10 crowns, 25 spectators in 2 groups, 12 towers in 2 layers, 1 train of
     3 cars, 4 racers, 4 trails + streaks, 1 token glow; heavy x2 six counts; --density), 16.3 the course
     (stress_corridor_01: 5 lanes, finish 1080, route 1120, train lane 4 reach [100,756] at 10 m/s, scripts
     stress_0..3 by tests/benchmark/record_stress_scripts.gd + lane_keeping_pilot.gd, lanes shared 1380 of
     3794 ticks), 16.4 race + switches + hazard tolerance 0.001 m + state hash 6bd225caf6707e06 @1500,
     restart in place, 16.5 effects caps (376 of cap 512; slot anchors since COMMANDS 6.4), growth window
     10 s tol 10 nodes / 4 MiB, 16.6 memory (KI-027: release 0, debug 151585815; process_memory_source null
     in release), 16.7 budget compare (radiance 128 fix; COMMANDS 5.2), 16.8 tests (test_bench_stress_corridor
     11 cases, test_corridor_tiers 5 + fixture tests/environment/fixtures/tier_violation.tscn), 16.9 limits.
     Also: section 5.5 add a bullet (switches off = other configuration; BenchIndex SWITCHES); section 9
     index paragraph add a sentence (layers cell `all; HUD off`); section 14 rows for new files.
  2. docs/ARCHITECTURE.md section 5: rows for scripts/environment/{scenery_kit,scenery_textures,
     corridor_scenery,corridor_skyline,corridor_track,scenery_tiers}.gd, scripts/benchmark/{bench_stress_*,
     bench_memory_probe}.gd, scripts/capture/stress_corridor_sheet.gd, scenes/track_segments/corridor_gantry.tscn.
  3. docs/ASSET_LICENSES.md rows (generated by this task, original, no third-party content):
     assets/environments/stress_corridor/crowd_figure.gdshader, scenes/track_segments/corridor_gantry.tscn,
     resources/maps/stress_corridor_course.tres, resources/maps/stress_scripts/stress_0..3.tres,
     resources/benchmark/{preset_stress_representative,preset_stress_heavy,stress_movement_config,stress_race}.tres,
     tests/environment/fixtures/tier_violation.tscn (+ tier_marker_script.gd), scenes/capture/
     stress_corridor_sheet.tscn, runtime-generated textures (SceneryTextures; no file).
  4. docs/KNOWN_ISSUES.md: KI-057 lanes shared 1380/3794 ticks (train blocks lane 4); KI-058 texture budget
     of Phase 00 had zero room for textures (breach try1 -> radiance 128; baseline task to refine);
     KI-059 index merged switch runs (fixed in BenchIndex, resolved); KI-060 fx depended on racers/track
     (fixed, resolved, COMMANDS 6.4); KI-027 update row text: release still 0 (process_probe all figures),
     debug 151,585,815, stays open. Check last id first (grep "KI-05").
  5. docs/DEVELOPMENT_STATUS.md task log row for 01-stress-corridor.
  6. `tools/dev/import`, `tools/dev/run_tests` (both into COMMANDS 7.x), greybox hash check
     `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=1 --duration=1`
     (hash must start d95c160cd165), `git diff --stat HEAD -- project.godot export_presets.cfg` (empty).
  7. Return complete if all acceptance met.

## SESSION 6 STATE (details)
- Done + verified (COMMANDS.md section 6): import exit 0; full run_tests exit 0 (84/695/0, 56953 ms);
  re-export release + debug (engine command), 3 exported runs valid=true, copy script exit 0 (files
  replaced in bench_export/, bench_export_debug/); BenchIndex now puts `context.simulation`/`context.hud`
  = off into the configuration key + layers cell ("all; HUD off") — checks added to the existing case in
  tests/benchmark/test_bench_tools.gd (filter run exit 0); three INDEX.md written (8/2/1 configurations).
- fx layer made independent of racers/track (COMMANDS 6.4): slot anchors in BenchStressActors,
  CorridorTrack.plan_token + BenchStressCorridor._planned_tokens; layer test covers all 7 layers alone +
  racers off; full hash still 9ce9234277b4, racers-off now a918bc5bf47c; full run_tests exit 0 (57433 ms).
- RE-RUNS NEEDED (final code), in order: editor 8 runs same names (keep old layers_racers_off.json? no:
  overwritten, old facts in COMMANDS 5.7) + compare; captures s01 + s09 both sizes; sheets both sizes;
  re-export release + debug, 3 exported runs, copy script; 3 indexes.
- All 18 captures opened in session 6 (descriptions match the list below; s09 must be retaken).
- RE-RUN PROGRESS (session 6, final code; record each BENCH_RESULT line in COMMANDS 6.5):
  1. smoke_stress_representative DONE: valid=true frames=11818 mean 1.6925 p99 2.769 max 4.503 dc 264
     prim 60582 hash 9ce9234277b4.
  2-8 DONE (all valid=true): heavy 11929 fr mean 1.6767 p99 2.706 max 5.344 dc 267 prim 79264
     bd729efc1507; sim_off 12309 1.6249 p99 2.408 max 4.218 dc 263 prim 60551 9ce9234277b4; racers_off
     14500 1.3794 p99 2.317 max 4.296 dc 200 prim 49318 a918bc5bf47c (10 emitters, 376); hud_off 12793
     1.5635 p99 2.559 max 3.864 dc 221 prim 59048; fx_off 12929 1.5471 p99 2.553 max 4.38 dc 254 prim
     59830 1021291a7f0b; growth 37210 1.6125 p99 2.678 max 6.501 dc 236 (nodes 472/472, static +900852,
     hash 5f12ecbf0ae6b52c @3900, particles 376 x 40284); scenery-only 18521 1.0799 p99 1.609 max 3.067
     dc 131 prim 46760 e5216a9ade66; compare exit 0 BENCH_BUDGET_OK limits=17 breaches=0 (texture
     301428736, video 353660928, materials 28, nodes 337).
  9. captures s01 (9ce9234277b4, p99 2.042 / 2.118) + s09 (0f99c4c68728, 10 dc, 752 prim) both sizes
     retaken + opened (s09 now 4 trails + sparks + streaks + token glow); sheets remade + opened.
  10. release re-export (final code) DONE exit 0 (63.2 KB output).
  11. ALL RE-RUNS DONE + COMMANDS 6.5 WRITTEN (exports, 3 exported runs valid, copy exit 0, 3 indexes).
  12. CAPTURES.md WRITTEN (sections 1-3; all 18 root sizes verified by grep).
  NEXT NOW: docs (BENCHMARKING, ARCHITECTURE 5, ASSET_LICENSES, KNOWN_ISSUES,
  DEVELOPMENT_STATUS task log), final import + run_tests + git diff --stat; greybox hash check
  (`tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=1 --duration=1` -> d95c160cd165).
  (The list below under "NEXT (exact)" is done.)
  NEXT (exact): `tools/dev/run_build builds/stress_release/stress_release.exe --resolution 1920x1080
  --disable-vsync -- --run=benchmark --preset=stress_representative --run-kind=warm
  --label=export-smoke-stress-representative --out=results/smoke_stress_representative.json`, same with
  stress_heavy (label export-smoke-stress-heavy, out results/smoke_stress_heavy.json); `tools/dev/godot
  --headless --export-debug "Windows Desktop" builds/stress_debug/stress_debug.exe`; debug run
  (`--warmup=5 --duration=60 --label=export-debug-growth-60s --out=results/growth_60s_representative.json`);
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-stress-corridor/copy_exported_results.gd`;
  3 indexes (`index_results.gd -- --dir=res://development/autonomy/evidence/01-stress-corridor/<bench_editor|
  bench_export|bench_export_debug>`); write COMMANDS 6.5 (all lines above + these); then CAPTURES.md, docs,
  final import/tests, git diff --stat HEAD -- project.godot export_presets.cfg.
  Do NOT open more images (all opened). Do not re-read big docs; read only the section being edited.
- REMAINING: (a) CAPTURES.md (VISUAL_REFERENCE_MAP 4.6 fields; open 1280x720 sheet once more);
  (b) docs: BENCHMARKING (args rows, 5.5 switches addition, section 9 index note, new section 16, files 14),
  ARCHITECTURE 5, ASSET_LICENSES, KNOWN_ISSUES KI-057+, KI-027 update, DEVELOPMENT_STATUS task log row;
  (c) final import + run_tests + `git diff --stat HEAD -- project.godot export_presets.cfg`.

## END OF SESSION 5 STATE
- COMMANDS.md section 5 (5.1-5.9) records everything of session 5 with real outputs. Done and verified:
  editor runs (final code) in `bench_editor/` (8 files incl. scenery_only_representative), final budget
  compare exit 0 (17/0), breach evidence `dev/scenery_only_try1.json` (exit 1) + fix (radiance 128) +
  `dev/scenery_only_try2.json`; 18 captures + 18 json in `captures/` (all opened, fine); 2 sheets in
  `comparisons/` made by `tools/dev/capture res://scenes/capture/stress_corridor_sheet.tscn -- --size=<size>
  --commit=61f2372+uncommitted` (opened in their SceneTree-version form; the Node version made them again,
  same layout — open them once more to confirm); release export + 2 runs (bench_export/), debug export +
  60 s run (bench_export_debug/), copy script exit 0.
- Code changed in session 5 AFTER the exports: `bench_stress_actors.gd` (`_shown_fraction`; only changes
  `hazard_visual_error_m` of `--simulation=off` runs) and the sheet tool (now `extends Node`,
  scene `scenes/capture/stress_corridor_sheet.tscn`). Exported builds therefore predate the fix: EITHER
  re-export both (engine commands in COMMANDS 5.5/5.6, same folders), re-run the 3 exported runs and the copy
  script, OR state it in docs. Re-export is preferred (about 6 calls).
- `tools/dev/run_tests` last full result: exit 1 ONLY because of the old SceneTree sheet script (hygiene);
  fixed since: `tools/dev/import` exit 0 and `tools/dev/run_tests -- --filter=hygiene` exit 0 (7/0)
  (COMMANDS 5.10). Full run NOT repeated. Default run 56.9 s (3 s headroom; add no default tests).
- NEXT (in order): (1) `tools/dev/import`, `tools/dev/run_tests` (expect 84 suites / 695 tests / 0 failed);
  (2) optional re-export + exported runs + copy (see above); (3) INDEX.md:
  `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/01-stress-corridor/bench_editor --out=res://development/autonomy/evidence/01-stress-corridor/bench_editor/INDEX.md`
  and the same for `bench_export` and `bench_export_debug` (check the tool's real argument names in
  BENCHMARKING section 9 first); (4) CAPTURES.md (fields of VISUAL_REFERENCE_MAP 4.6; descriptions below);
  (5) docs: BENCHMARKING (args table rows `--simulation`, `--hud`; presets `stress_representative`,
  `stress_heavy`; new section 16 on the corridor incl. result additions simulation/effects (particles_min/
  max_over_run, particle_samples)/growth/memory.process_probe/composition.per_view, radiance 128 budget fix,
  lane sharing 1380 ticks, stand-in; files section 14 rows; sections 2-4 ADDITIONS ONLY), ARCHITECTURE
  section 5 rows (scripts/environment new files, scripts/capture/stress_corridor_sheet.gd, scenes),
  ASSET_LICENSES rows (crowd_figure.gdshader, corridor_gantry.tscn, stress_scripts/*.tres, stress course,
  presets, stress_movement_config, stress_race, runtime textures (no files), fixture, sheet scene),
  KNOWN_ISSUES from KI-057 (texture budget had zero room for art textures -> resolved by radiance 128,
  baseline task to refine; lanes shared 1380 of 3794 ticks; KI-027 update: release 0, debug 151564104, stays
  open; fx-only shows no trails without racers), DEVELOPMENT_STATUS task log row; (6) final import + tests,
  `git diff --stat HEAD -- project.godot export_presets.cfg` (must be empty).
- Capture descriptions (for CAPTURES.md; both sizes look the same): s01 four racers in four lanes (Vex
  purple, Blaze red at left; Bolt yellow, Echo cyan at right) with boot trails, HUD (4TH/4, RACE 1, 00:03.000,
  065 KM/H, FLOW), facades with windows both sides, trees, banners, gantry with yellow/black banner ahead,
  blue overhead signs + red barrier + token, near crowd stand at right, hazy towers at vanishing point.
  s02 same scenery from the stand-in camera (no racers/HUD). s03 track only: lanes, railings with pink
  panels, hazards, token, far gantry; ground below horizon = sky colour. s04 facades/sidewalks/trees/
  banners/overhead structure, no track. s05 near stand with ~25 coloured figures, farther stands, tiny far
  cards. s06 towers in two depth layers, farther lighter (haze), far plane. s07 one magenta train car
  (end-on) on rails ~100 m ahead in lane 4. s08 four racers only. s09 ground streaks only (trails/sparks
  need racers; token glow needs track). Sheets: rows reference|s01, s03|s04, s05|s06, labels complete.

## Session 5 (2026-12-25) — progress (details)
- `tools/dev/import` exit 0 at session start.
- Editor smoke runs (default 5/20, `--run-kind=warm`) in evidence `bench_editor/`: smoke_stress_representative,
  smoke_stress_heavy, layers_simulation_off, layers_racers_off, layers_hud_off, layers_fx_off,
  growth_60s_representative (all valid=true; state hash 6bd225caf6707e06 at tick 1500 in all sim-on runs;
  growth: nodes +0, static +900852 B; 1 restart). THESE WERE RUN BEFORE two code edits below -> re-run all
  editor runs at the end (same names) so every file has the new fields.
- Code edits in session 5: (1) bench_stress_corridor.gd samples particle_total() at every advance
  (`particles_min_over_run`, `particles_max_over_run`, `particle_samples`; `constant` uses them);
  (2) corridor_skyline.gd `RADIANCE_SIZE = Sky.RADIANCE_SIZE_128` (budget fix, see below); (3) capture label
  3 lines in the top band (LABEL_LEFT_SHARE 0.22, font 19 px at 1080, `capture_label_text()`).
- Budget compare (scenery-only): try1 (radiance 256) `dev/scenery_only_try1.json` -> exit 1,
  BENCH_BUDGET_BREACH 2: texture_bytes.max 330461184 > 330371072 (-90112), video_bytes.max 382693376 >
  377622528 (-5070848). try2 (radiance 128) `dev/scenery_only_try2.json` -> exit 0, BENCH_BUDGET_OK 17/0
  (texture 301428736, video 353660928). Cite both in COMMANDS.md + KNOWN_ISSUES (texture budget had zero room
  for any art texture; resolved by construction).
- Captures done (18 png + 18 json) in `captures/`: s01 all-layers, s02 scenery-only (sim off, HUD off),
  s03..s09 layer-<track|facades|crowd|skyline|train|racers|fx> (one layer, HUD off), each at 1920x1080 and
  1280x720 (`--warmup=1 --duration=1`). 1920x1080 ones opened and fine.
- Label bug found at 1280x720: label printed 1920x1080 (canvas stretch base). Fixed: text uses
  `get_tree().root.size`. All nine 1280x720 retaken and opened: fine (label says 1280x720).
- Composition sheets DONE: new tool `scripts/capture/stress_corridor_sheet.gd` (SceneTree, T layer);
  `tools/dev/capture res://scripts/capture/stress_corridor_sheet.gd -- --size=<1920x1080|1280x720>
  --commit=61f2372+uncommitted` -> `comparisons/cmp_s01_17-live-race_<size>.png` (1920x1948 each; rows:
  reference|s01, s03 track|s04 facades, s05 crowd|s06 skyline). Both opened: complete, no clipping.
  HEAD = 61f2372a06f2e1cca37d861bccdd69efa18db1e4 (git rev-parse HEAD).
- EXPORT: `tools/dev/export release "Windows Desktop" stress_release` was DENIED (KI-030, as for earlier
  tasks). Per A-042/TD-042 used the engine command: wrote `builds/stress_release/README.txt` (folder), then
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/stress_release/stress_release.exe`
  -> exit 0 (output 63 KB, kept outside repo by the tool; first lines: banner, registered BenchStressCorridor,
  CorridorSkyline, `savepack | Started Packing (102 steps)`, stored crowd_figure.gdshader ...). Files:
  stress_release.exe + .pck. Contains ALL current code (sheet tool too).
- KI-027 facts: engine docs dump has no descriptions; memory APIs in the reference: OS.get_memory_info,
  OS.get_static_memory_usage/peak, Performance MEMORY_* monitors, RenderingDevice.get_memory_usage /
  get_device_total_memory / get_driver_total_memory / get_device_memory_by_object_type /
  get_driver_memory_by_object_type / get_driver_and_device_memory_report, TextureStreaming
  .get_memory_budget_bytes_used. None is a process-RAM query. BenchMemoryProbe.collect() records the
  OS/Performance/RenderingServer/RD figures; process_memory_source null when both allocator figures are 0.
- DONE after that: release runs rep + heavy valid=true (hash 6bd225caf6707e06; os_static 0; process source
  null); debug export `tools/dev/godot --headless --export-debug "Windows Desktop"
  builds/stress_debug/stress_debug.exe` exit 0; debug 60 s growth run valid=true (os_static 151564104;
  growth nodes 0, static +901256; hash 5f12ecbf0ae6b52c = editor 60 s hash); copy script
  `evidence/.../copy_exported_results.gd` -> bench_export/ (2 files), bench_export_debug/ (1), all identical.
- REMAINING: steps (4) (5) (6) below.
- NEXT (was): (1) `tools/dev/run_build builds/stress_release/stress_release.exe --resolution 1920x1080
  --disable-vsync -- --run=benchmark --preset=stress_representative --run-kind=warm
  --label=export-smoke-stress-representative --out=results/smoke_stress_representative.json` (+ stress_heavy);
  (2) copy results byte for byte with a new evidence script
  `development/autonomy/evidence/01-stress-corridor/copy_exported_results.gd` (pattern of
  01-input-latency-tick-rate/copy_exported_results.gd; SOURCE res://builds/<name>/results -> bench_export/
  or memory/); (3) if release process_probe has no non-zero process figure: write builds/stress_debug/README.txt,
  `tools/dev/godot --headless --export-debug "Windows Desktop" builds/stress_debug/stress_debug.exe`, run it
  (short run) and show os_static_memory_usage > 0; KI-027 stays open; (4) re-run all editor runs (same names,
  sequentially) + final scenery-only `bench_editor/scenery_only_representative.json` + compare (record exit);
  (5) INDEX.md per folder: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd --
  --dir=<folder> --out=<folder>/INDEX.md`; (6) CAPTURES.md, COMMANDS.md section 5; docs; import/tests.
- NEXT: open 1280x720 captures; composition sheet tool (scripts/capture/stress_corridor_sheet.gd, SceneTree,
  SubViewport + Labels like scripts/capture/camera_capture.gd `_save_comparison`), CAPTURES.md; exported
  release + debug builds; re-run editor runs; scenery-only final + compare; INDEX.md; docs; import/tests.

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
- Verified in session 4: MultiMesh instance COLOR reaches the crowd shader (coloured shirts in
  dev/render_look4.png); the figure winding is right (figures drawn); FollowCamera far = 1000 after configure
  (test). Still to look at in a capture: the far crowd cards (QuadMesh.center_offset) up close.
- Budget risk for the scenery-only compare (texture_bytes.max, draw calls max 414, materials <= 38) is still
  unmeasured on a rendered scenery-only run.
