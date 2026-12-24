# Handover: 01-stress-corridor

## Goal
Representative stress corridor (Phase 01; 05; 09 gate step 1) as a second composition of the benchmark
harness: tier A kit + scheduled train-like blocker, tier B facades/near crowd (MultiMesh per segment), tier C
skyline (2 layers)/far crowd cards/sky/bounded far plane; four rigged racers on the real RaceSimulation via
SimulationDriver with recorded scripts at 18 m/s; follow camera; HUD shell; capped fx. Presets, layer switches,
`--simulation`/`--hud` switches, tier test (R11 + negative fixture), KI-027 memory experiment, smoke runs
(editor + exported release), budget compare, captures 1920x1080 + 1280x720, docs. Acceptance: task prompt.

## State after session 1 (2026-12-25) — design only
- **No source file changed.** Files written: this handover and
  `development/autonomy/evidence/01-stress-corridor/COMMANDS.md` (godot_docs + baseline import, both exit 0).
- `tools/dev/run_tests` not run yet. Engine API dump exists in `.godot/engine_docs/doc/classes/`.
- Reading done (do not re-read in full): PHASE_01 3/4.4, 09, BENCHMARKING (all), ART_ASSET_PLAN 1.3/1.5/4-7/13,
  PERFORMANCE_BUDGETS 4-7, ARCHITECTURE 1-3 and 5, TD-011/014/019/020/025/041/042, KI-022/027/029, all of
  scripts/benchmark/bench_*.gd and benchmark.gd, race_screen.gd, simulation_driver.gd, race_course.gd,
  greybox_course.tres, proxy/schedule, recording pilot + record_scripts + race_kit (tests/race).

## Design decisions (follow these)
1. **Selection by presets**: new `resources/benchmark/preset_stress_representative.tres` and
   `preset_stress_heavy.tres`; new `BenchPreset` export `corridor: String = "greybox"` ("stress" for the new
   ones) and `fx_token_glow_particles: int = 0` (stress: 16); both added to `describe()` (additive). Greybox
   preset files are not edited -> default hash stays `d95c160cd165`. `run.scenario` = `stress_corridor`.
2. **New args** in `BenchArgs.KNOWN`: `--simulation=<on|off>`, `--hud=<on|off>` (default on; BENCH_ERROR when
   given with a greybox preset; checked in benchmark.gd after the preset loads). Seven layer names unchanged.
   With simulation off the racers/camera/HUD get a kinematic stand-in state (copies of the initial RaceState,
   s = 18 m/s * race time, start lanes), a pure function of scenario time.
3. **Class layout**: `scripts/benchmark/bench_stress_corridor.gd` = `BenchStressCorridor extends BenchCorridor`,
   overriding `build/advance_to/composition_record` (benchmark.gd keeps `_corridor: BenchCorridor`; picks the
   class by `preset.corridor`). Must expose `environment`, `sun`. `composition.corridor.loop_length_m` is
   REQUIRED -> set to the course route length (restart in place).
   Environment code (layer P, `scripts/environment`) must not name any T class (R9): it gets plain values and
   keeps its own manifest class (`SceneryManifest`: note/count/layer_hash) for the composition hash.
4. **Tier A**: reuse `CourseVisuals` (surface with holes, lane lines, edges, gates with camera colliders on
   layer 2, per-kind hazard visuals, moving proxies by `set_race_tick`). Add two vars to it (default true, so its
   tests keep their meaning): `build_static` (layer `track`) and `build_moving` (layer `train`). New
   `CorridorTrack` adds tier A dressing without colliders: railings per segment, gantry banners, hazard
   silhouette details (barrier stripes, sign panels, train windows/front). Kit scenes in
   `scenes/track_segments/` (+ `scenes/obstacles/` for the train car).
5. **Course** `resources/maps/stress_corridor_course.tres`: 5 lanes; slots 0..3 start in lanes 2, 0, 3, 1
   (local racer slot 0, lane 2); lane 4 = train lane only. finish ~1080 m, route ~1120 m, checkpoints ~360/720,
   countdown 3 s, time limit 110 s. Rows every ~40 m in lanes 0-3 with L/O/B (resources/obstacles) and one gap
   after the train reach (gap anchor rule in `RaceCourse._anchor_problems` is NOT lane-limited: no proxy reach
   may lie between a gap and its anchor). Anchors clear of proxies by 1 m in their lane.
   **Train**: new `resources/obstacles/train_car.tres` (blocks+major, 18 m x 2.0 m x 3.2 m, schedule start 0 s,
   travel 60 s, delta_s +600, returns false); 3 rows in lane 4 (cars [100,118], [119,137], [138,156] at t=0) ->
   same-direction train at 10 m/s; racers overtake it at t ~ 19.8..26.8 s; in view from 0 to ~27 s
   (standard 5+20 s window) and ~115 m ahead at the capture time 6.0 s. One train of 3 cars per course.
6. **Speed**: `resources/benchmark/stress_movement_config.tres` = pack MovementConfig with base_speed_mps 18
   (= cap), like script clean_18. Bundle in a Resource `BenchStressRace` (scripts/benchmark; data
   `resources/benchmark/stress_race.tres`): course, movement, simulation config, 4 scripts, race seed.
7. **Scripts**: `resources/maps/stress_scripts/stress_0..3.tres`, recorded by new SceneTree tool
   `tests/benchmark/record_stress_scripts.gd` (not named test_*), which preloads
   `res://tests/race/recording_pilot.gd` (`Pilot.new(course, params, seed)`, `decide(motion)`, shares) and
   follows `tests/race/record_scripts.gd` (record at 120 tps; verify clean at 60 and 120 with
   `CleanFinishChecker.new(setup, slot)`, `.observe(sim, events)`, `.verdict(second, 0)`, `.summary()`).
8. **Simulation in the run**: driver `auto_advance=false`, `advance(delta)` with scenario deltas; hits counted
   from events `RaceEvents.HIT`/`FELL`; restart in place when phase ENDED (count + times in result). Hash
   record: state hash at fixed sim tick `T_end = round((warmup+duration)*tps)`; if the live sim is behind (cap
   drops), step on after the interval (record how many). Capture at 6.0 s: re-simulate a fresh race to the tick
   of 6.0 s, camera `reset()` then `follow_states`, HUD `show_state`.
9. **Result additions** (additive, document in BENCHMARKING): `simulation` {enabled, tick_rate, ticks_stepped,
   dropped_ticks, hits, falls, restarts, end_tick, end_hash}, `effects` {emitters, configured_total, cap,
   total_min, total_max over snapshots}, `growth` (first vs last 10 s means of node count, object count, static
   memory; tolerance: nodes +0, static memory +2 MiB), `memory.process_probe` (KI-027 candidates: OS static
   usage/peak, Performance MEMORY_STATIC/_MAX/MESSAGE_BUFFER_MAX, OS.get_memory_info keys (system-wide),
   RenderingDevice.get_memory_usage(MEMORY_TOTAL), RENDER_STREAMING_TEXTURE_MEM_USED), `composition.per_view`.
10. **Budget awareness** (scenery-only run vs `budget_phase00_greybox_scene.json`): materials <= 38, surfaces
    <= 3020, nodes <= 3241, draw calls mean <= 397 / max <= 414, primitives mean <= 209811, objects mean <= 1887,
    lights 1, colliders <= 159 shapes / 13 bodies, texture <= 330371072 B, p99 <= 4.165 ms. Forward+ merges
    MeshInstance3D nodes sharing mesh+material into one draw; each MultiMesh chunk is its own draw: use
    MultiMesh for crowd (required per segment), shared meshes/materials elsewhere; few small generated textures.

## Next action (exact)
1. `tools/dev/run_tests` baseline -> COMMANDS.md.
2. Write: obstacles/train_car.tres, stress course, stress movement config, BenchStressRace + data; recording
   tool; run `tools/dev/godot --headless -s res://tests/benchmark/record_stress_scripts.gd`; log output.
3. Then environment kit (CourseVisuals flags, CorridorTrack, CorridorScenery, SceneryManifest, SceneryTiers
   checker), BenchStressCorridor, args/presets/result additions, tests, runs, captures, docs.

## Open problems
- None beyond scope size; expect several more sessions.
