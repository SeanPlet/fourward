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

## 4. Session 3 (2026-12-26): tests on the session-2 code

```
$ tools/dev/run_tests
[... 116 TEST_SUITE lines, every one failed=0 ...]
TESTS_LONG held_back=15 included=0
TESTS_DURATION run_msec=59193 since_engine_start_msec=59392
TESTS_INFO passed=857 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=116 tests=857 failed=0
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line.

## 5. Session 3: KI-061 storage, KI-062 test, census of the additions, the FLOW race (code and data)

Edited: `bench_recorder.gd` (`reserve`, writes by index, `_trim`, `storage_record`), `benchmark.gd` (reserve
before the first frame; `recorder_storage`), `bench_census.gd` (`count_all`), `bench_stress_actors.gd`
(`phase02_additions_record`; with `--flow-fx=off` the HUD callouts and overlay are not fed),
`bench_stress_corridor.gd` (`phase02_additions`), `tests/flow/skill_run_pilot.gd` (`home_lane`, default 2).
New: `tests/benchmark/write_stress_opportunities.gd`, `tests/benchmark/record_stress_flow_scripts.gd`,
`tests/benchmark/test_bench_flow_corridor.gd`, `resources/benchmark/preset_stress_flow.tres`,
`resources/benchmark/stress_flow_race.tres`; `resources/maps/stress_corridor_course.tres` refers to the set.

```
$ tools/dev/godot --headless -s res://tests/benchmark/write_stress_opportunities.gd
[26 OPPORTUNITY lines, 20 NOT_AN_OPPORTUNITY lines; the three moving cars 34, 44, 54 with the reason "moving proxy (a car of the train on its tick schedule): an opportunity holds fixed places on the route"]
OPPORTUNITIES_SUMMARY opportunities=26 not_opportunities=20 proxies=46 file=res://resources/maps/stress_corridor_opportunities.tres
```

Exit status 0. `tools/dev/import` then exit status 0, no script error.

First run of `tools/dev/godot --headless -s res://tests/benchmark/record_stress_flow_scripts.gd`: exit status 1
(`RECORD_SUMMARY scripts=4 failed=6`): the check of the tool asked every racer for a normal boost, which the
two racers that save for the Overdrive never press, and the Phase 01 check asked for an equal end hash. The
check was changed to "a boost or an Overdrive" and to the same movement in every tick; second run:

```
$ tools/dev/godot --headless -s res://tests/benchmark/record_stress_flow_scripts.gd
PHASE01_CHECK 60/s opportunities=26 flow_events=0 hits_and_falls=0 finish_ticks=[3794, 3794, 3794, 3794] same_finish=true same_motion_every_tick=true motion_values=106260 end_hash=7f619e5bcbbf5839 end_hash_without_opportunities=4a99a9a273056545 first_tick_with_another_hash=409 ticks=3795 verdict=same movement
PHASE01_CHECK 120/s opportunities=26 flow_events=0 hits_and_falls=0 finish_ticks=[7589, 7589, 7589, 7589] same_finish=true same_motion_every_tick=true motion_values=212520 end_hash=2249cbd6186401e6 end_hash_without_opportunities=372dfe581bc07cbe first_tick_with_another_hash=816 ticks=7590 verdict=same movement
RECORDED stress_flow_0 slot=0 home=2 boost_at=0 entries=35 holds=9 saved=OK | 60/s finish_tick=3797 hits=0 falls=0 flow={ "flow_grants": 25, "perfect_actions": 16, "powerstep_qualified": 9, "mini_turbos": 8, "boosts": 7, "overdrives": 0 } verdict=clean | 120/s finish_tick=7595 hits=0 falls=0 flow={ [the same counts] } verdict=clean
RECORDED stress_flow_1 slot=1 home=0 boost_at=100 entries=30 holds=9 saved=OK | 60/s finish_tick=3797 hits=0 falls=0 flow={ "flow_grants": 25, "perfect_actions": 16, "powerstep_qualified": 9, "mini_turbos": 8, "boosts": 0, "overdrives": 2 } verdict=clean | 120/s [the same] verdict=clean
RECORDED stress_flow_2 slot=2 home=3 boost_at=0 entries=36 holds=9 saved=OK | [as stress_flow_0: 25, 16, 9, 8, boosts 7, overdrives 0 at both rates] verdict=clean
RECORDED stress_flow_3 slot=3 home=1 boost_at=100 entries=29 holds=9 saved=OK | [as stress_flow_1: 25, 16, 9, 8, boosts 0, overdrives 2 at both rates] verdict=clean
TOGETHER 60/s | slot 0 finish_tick=3797 hits=0 falls=0 [...] verdict=clean | slot 1 [...] clean | slot 2 [...] clean | slot 3 [...] clean end_hash=7bacd6ac294e7d47 repeat_end_hash=7bacd6ac294e7d47 ticks=3798
TOGETHER 120/s | [all four clean, counts as alone] end_hash=135a7f63bff72647 repeat_end_hash=135a7f63bff72647 ticks=7596
RECORD_SUMMARY scripts=4 failed=0
```

Exit status 0. **The Phase 01 race keeps its movement:** on the course with the 26 opportunities its four
scripts earn no FLOW event, no hit and no fall, finish at the same ticks, and every racer has the same motion
in every tick; the state hash differs from tick 409 (60/s) and 816 (120/s), the time at which the racers
first come near an opportunity: the state holds what the skill rules track there (not examined further).

```
$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --preset=stress_flow --warmup=0.5 --duration=2 --label=probe_stress_flow --out=res://development/autonomy/evidence/02-phase02-performance/probe/probe_stress_flow.json
BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_stress_flow preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=290 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=9ce9234277b4 out=res://development/autonomy/evidence/02-phase02-performance/probe/probe_stress_flow.json
```

Exit status 0 (a probe, not a measurement): `phase02_additions` hud_feedback 28 nodes, flow_effects 40, audio
9, total 77; `recorder_storage.within_reserve` true; `context.flow_fx` on, `context.audio` on; census nodes 550.
(The census of the whole HUD layer, `phase02_additions.hud_layer`, was added after this probe.)

Test runs after these edits: `tools/dev/run_tests` exit 1, `TESTS_SUMMARY suites=117 tests=863 failed=3`,
`run_msec=59359` (two failures of the new tests, fixed since; the third lies in a suite outside
tests/benchmark, not yet identified: the output was cut). `tools/dev/run_tests -- --filter=benchmark`: exit 1,
`suites=14 tests=114 failed=1` (the `describe()` key list of the new test, fixed since; not re-run).
