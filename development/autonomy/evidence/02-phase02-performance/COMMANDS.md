# COMMANDS: 02-phase02-performance

Every command of the task with its real output (excerpts quoted exactly). Commands run from the repository root.

## 1. Session 1 (2026-12-26): state before any change

Repository HEAD `0f4f098661e7` on `dev/fourward-autonomy`; no file of the task changed yet.

### 1.1 Import

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...]
[ DONE ] loading_editor_layout
```

Exit status 0. No line with `SCRIPT ERROR:` or `Parse Error:`.

### 1.2 Default test run before the change (`run_msec` before)

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[... 116 TEST_SUITE lines, every one failed=0 ...]
TESTS_DURATION run_msec=59010 since_engine_start_msec=59233
TESTS_SUMMARY suites=116 tests=857 failed=0
```

Exit status 0. **`run_msec` before: 59,010 ms** (the limit is 60 s: only about 1 s of room). The two `ERROR: probe
error ...` lines in the output are the deliberate probes of `tests/app/test_scripted_race_runs.gd`
(`test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal`), not failures. No line with
`SCRIPT ERROR:` or `Parse Error:`.

Slowest suites in this task's write scope (msec): `tests/race/test_recorded_scripts.gd` 5376,
`tests/race/test_race_determinism.gd` 2885, `tests/race/test_race_progress.gd` 2070,
`tests/race/test_race_simulation.gd` 2065, `tests/race/test_course_safe_options.gd` 1561,
`tests/flow/test_flow_speed.gd` 1192, `tests/flow/test_skill_guard_repeat.gd` 1155,
`tests/benchmark/test_bench_stress_corridor.gd` 1094.

## 2. Session 2 (2026-12-26): a headless probe of the corridor at HEAD (not a measurement)

No file of the task changed yet. A headless run of the editor binary draws nothing, so its result is not a
rendering measurement; it is used only for the composition counts of the Phase 01 corridor at HEAD, which
do not depend on rendering.

```
$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --preset=stress_representative --warmup=0.5 --duration=1 --label=probe_head --out=res://development/autonomy/evidence/02-phase02-performance/probe/head_stress_representative.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_head preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=9ce9234277b4 out=res://development/autonomy/evidence/02-phase02-performance/probe/head_stress_representative.json
```

Exit status 0. Read from `probe/head_stress_representative.json`: `nodes.count.mean` 507.0 (engine monitor),
`composition.nodes` 501 (census), `composition.mesh_surfaces` 268, `composition.distinct_materials` 55,
`composition.particle_emitters` 10, `composition.particle_count` 376, `composition.hash` starting
`9ce9234277b4`. For comparison (read from earlier evidence, not measured here): the headless smoke run of task
`01-stress-corridor` (`EV/01-stress-corridor/dev/headless_smoke.json`) has `nodes.count.mean` 468.0, and the
census "Nodes built" of the `baseline` of entry 2 is 466. **Finding:** at HEAD the Phase 01 composition holds
about 35 more nodes than in Phase 01 (census 501 against 466): the HUD of the race now builds the feedback of
task `02-flow-hud-feedback` (callouts, boost overlay, offscreen markers) in every race, also where no FLOW
event occurs. The Phase 01 budget file limits `nodes.count.max` to 482 with no headroom (entry 2 section
10.3), so the Phase 01 composition at HEAD is expected to breach that limit on the exported build.

## 3. Session 2: the harness additions (code only; no measured run)

Edited (additions only): `scripts/benchmark/bench_preset.gd` (export group FLOW: `race_path`, `flow_effects`,
`audio_cues`; in `describe()` for a stress preset only), `bench_stress_race.gd` (`flow`, `load_from`, `flow` in
`make_setup` and `problems`), `bench_args.gd` (switches `--flow-fx`, `--audio`; `flow_fx_for`, `audio_for`),
`bench_index.gd` (two switches), `benchmark.gd` (flags, `context.flow_fx`, `context.audio`,
`on_measure_begin`), `bench_corridor.gd` (`on_measure_begin`), `bench_stress_corridor.gd` (race by
`race_path`; **KI-062: the hazard is checked before `finish_interval`**; records `flow`, `flow_effects`,
`audio`; label), `bench_stress_actors.gd` (`RacerEffects` per racer, `follow_racers`, HUD FLOW tunables and
markers, `AudioManager`, FLOW event counts, step timer with fixed bins).

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...] update_scripts_classes | BenchArgs ... BenchStressRace
[ DONE ] update_scripts_classes
[...]
[ DONE ] loading_editor_layout
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`.

```
$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --preset=stress_representative --flow-fx=on --audio=on --warmup=0.5 --duration=1 --label=probe_switches --out=res://development/autonomy/evidence/02-phase02-performance/probe/probe_switches_on.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_switches preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=9ce9234277b4 out=res://development/autonomy/evidence/02-phase02-performance/probe/probe_switches_on.json
```

Exit status 0 (a probe, not a measurement). Read from the file: `flow_effects` enabled, racers 4, nodes 40,
instances 496, constant true; `audio` enabled, driver `Dummy`, voice cap 8, no configure problem;
`simulation.step_usec` ticks 60, frames 145, mean 63.617 us, p99 165 us (headless editor binary);
`context.flow_fx` on, `context.audio` on; census nodes 550 (501 + 40 effects + 9 of the audio); composition hash
still `9ce9234277b4`. `tools/dev/run_tests` was not run after these edits in session 2.
