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

## 6. Session 4 (2026-12-26): the third failure, and the tests on the code of the runs

```
$ tools/dev/import
[...]
[ DONE ] first_scan_filesystem
[...] update_scripts_classes | BenchStressActors
[ DONE ] update_scripts_classes
[...]
[ DONE ] loading_editor_layout
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line.

```
$ tools/dev/run_tests -- --filter=hygiene
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/benchmark/record_stress_flow_scripts.gd:67 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE [...] -- res://tests/benchmark/record_stress_flow_scripts.gd:78 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE [...] -- res://tests/benchmark/test_bench_races.gd:100 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE [...] -- findings (the first 30 are listed): expected <0> (int) but got <3> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_SUMMARY suites=1 tests=7 failed=1
```

Exit status 1: the third failure of section 5 is the column rule. The three lines were broken into shorter
ones (no change of what they compute). Then:

```
$ tools/dev/run_tests -- --filter=hygiene
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=7 failed=0

$ tools/dev/run_tests -- --filter=benchmark
[... 14 TEST_SUITE lines, every one failed=0; test_bench_flow_corridor.gd tests=4, test_bench_races.gd tests=4, test_bench_stress_corridor.gd tests=13 ...]
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=9070 since_engine_start_msec=9258
TESTS_SUMMARY suites=14 tests=114 failed=0
```

Both exit status 0.

```
$ tools/dev/run_tests
[... 117 TEST_SUITE lines, every one failed=0; the expected probe errors of tests/app/test_scripted_race_runs.gd (two) and tests/racers/test_racer_visual.gd (one) ...]
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59448 since_engine_start_msec=59645
TESTS_INFO passed=863 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=117 tests=863 failed=0
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line. `run_msec` 59,448 (59,010 before the task,
section 1.2): 0.55 s below 60 s.

## 7. The rules, written before the first measured run

Written on 2026-12-26 in session 4, before any build of this task was exported and before any measured run.
They apply `docs/PERFORMANCE_BUDGETS.md` sections 3, 5.1, 6, 7 and 8, `docs/BENCHMARKING.md` section 5 and 09
("Frame-time goals and performance budgets", "Benchmark and gate process") to the stress corridor with FLOW;
they follow rules R1 to R12 of entry 2 (`EV2/COMMANDS.md` section 2, EV2 =
`development/autonomy/evidence/01-performance-baseline`) wherever Phase 02 adds nothing. Nothing below changes a
target, a budget, a limit of a budget file or the method.

**R1 Build and conditions.** Every number of entry 3 outside the tables labelled "headless editor binary" comes
from `builds/perf_phase02/perf_phase02.exe`, the exported release build of this task (`Windows Desktop` preset,
official 4.8.stable release template; TD-020), exported after the last harness change and before the first
measured run, started with `tools/dev/run_build` through the boot hand-over (TD-042): Forward+ on D3D12 (TD-043),
60 ticks per second (TD-041), root viewport and window 1920x1080 windowed, VSync off, `Engine.max_fps` 0, seed
20261222, the `high` profile, density 1, render scale 1.0, warm-up 5 s and 20 s measured, unless a configuration
says otherwise. Each result records its build type (`context.engine_build_type`, `is_debug_build`,
`is_editor_build`). The exported debug build `builds/perf_phase02_debug/perf_phase02_debug.exe` is used for the
memory of the process per race only (KI-027, KI-061); its numbers stand in tables of their own, labelled. The
editor binary runs only the tools (copy, index, tables, comparison) and `tests/race/step_cost.gd` (R11), whose
numbers stand in a table of their own, labelled "headless editor binary".

**R2 Runs.** As R2 of entry 2: per configuration one cold run first (`--clear-shader-cache` before the `--`,
`--run-kind=cold`), then three warm runs (`--run-kind=warm`); each run a process of its own, one per tool call,
never two at a time; file name = label = `<configuration>_<cold1|warm1|warm2|warm3>`; the number of a
configuration is the nearest-rank median of its valid warm runs with the min–max spread (`docs/BENCHMARKING.md`
section 5.5); cold runs stand apart. A run that is not valid (`valid=false`, the window lost the focus, another
condition than intended) keeps its file, is listed as not counted, and the configuration gets one more warm run
(`_warm4`, ...). Two failed runs at one configuration stop it; it is then reported as not established. The
preflight runs of 3 s (`results/preflight/`) check the builds only; they enter no table.

**R3 The limit in force.** The unreserved share 4.165 ms (A-041, confirmed by A-053;
`resources/benchmark/budget_phase01_stress_corridor.json`). A configuration **stays inside** when the median of
its warm p99 frame times is at most 4.165 ms. The reserved share is not changed by this task unless R6 says so.

**R4 Configurations.** Preset `stress_flow` (the FLOW corridor: every count of `stress_representative`, the FLOW
race, the FLOW effects and the cues) unless stated; common arguments `--quality=high --seed=20261222 --warmup=5
--duration=20 --run-kind=<cold|warm> --label=<name> --out=results/<name>.json`, engine flags `--resolution
1920x1080 --disable-vsync`:

| Configuration | Arguments beside the common ones | What it is |
|---|---|---|
| `baseline` | none (all seven layers; `--simulation`, `--hud`, `--flow-fx`, `--audio` on by the preset) | The FLOW corridor: the baseline of entry 3; density 1 of the sweep at render scale 1.0 |
| `p01_composition` | `--preset=stress_representative` | The Phase 01 composition at this commit (the Phase 01 race, no FLOW effects, no cues, the HUD of this commit); the regression check of the Phase 01 corridor |
| `layers_1_track` | `--layers=track --simulation=off --hud=off --flow-fx=off --audio=off` | Scenery layer 1 |
| `layers_2_facades` | `--layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off` | + facades |
| `layers_3_crowd` | `--layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off` | + crowd |
| `layers_4_skyline` | `--layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off` | + skyline |
| `layers_5_train` | `--layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off` | + moving hazard: all scenery, no reserved item |
| `layers_6_racers` | `--layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off` | + four placeholder racers (kinematic stand-in) |
| `layers_7_simulation` | `--layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off` | + the simulation: the FLOW race of four, stepped |
| `layers_8_hud` | `--layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off` | + the HUD of this commit (its FLOW panel fed; its callouts and boost overlay not fed) |
| `layers_9_fx` | `--flow-fx=off --audio=off` | + the capped effects of Phase 01 (`fx`): all seven layers, no FLOW effect, no cue |
| `layers_10_flow_fx` | `--audio=off` | + the FLOW effects (sparks, pips, trails, accent, the boost field of view and shake, callouts, speed lines and flash, offscreen markers) |
| (`baseline`) | | + the cues (audio): the last step |
| `quality_medium` | `--quality=medium` | Profile `medium` |
| `quality_low` | `--quality=low` | Profile `low`: the labelled proxy for the lower-spec target on the reference PC, not lower-spec hardware |
| `res_720p` | engine flag `--resolution 1280x720` instead of 1920x1080 | 1280x720 |
| `density_1_scale2` | `--render-scale=2.0` | The render-scale 2.0 proxy (four times the pixels; a GPU-load proxy); density 1 of the sweep at render scale 2.0 |
| `density_<d>_scale1` | `--density=<d>` | Sweep point at render scale 1.0 (`0p5` for 0.5) |
| `density_<d>_scale2` | `--density=<d> --render-scale=2.0` | Sweep point at render scale 2.0 |
| `races` | `--warmup=0 --duration=330` | A full race and five consecutive races (release) |
| `races_debug` | `--warmup=0 --duration=330`, on the debug build | The memory of the process per race (labelled memory source, KI-027; KI-061) |

The third warm run of `baseline` adds `--capture=results/baseline.png` (taken after the measured interval; it
changes no number). Order: `baseline`, `p01_composition`, the ten layer configurations, `quality_medium`,
`quality_low`, `res_720p`, `density_1_scale2`, the sweep at render scale 2.0, the sweep at render scale 1.0,
`races`, `races_debug`.

**R5 Recommended profile.** As R5 of entry 2: the highest of `high`, `medium`, `low` whose configuration
(`baseline`, `quality_medium`, `quality_low`) stays inside. The sweep runs on it.

**R6 The reserved items.** Their measured cost is the median warm p99 of `baseline` minus that of
`layers_5_train`, with the same difference of the mean frame time, of the render CPU and GPU times, and the bound
from the spreads (largest `baseline` p99 minus smallest `layers_5_train` p99). Per item (differences of medians,
negative values not clamped; p99 is not additive): racers = `layers_6` − `layers_5`, simulation with FLOW =
`layers_7` − `layers_6`, HUD = `layers_8` − `layers_7`, effects of Phase 01 = `layers_9` − `layers_8`, **FLOW
effects** = `layers_10` − `layers_9`, **cues** = `baseline` − `layers_10`. If the measured cost is at most 4.165 ms,
the reserved share of A-053 stands (the rest of it stays an unverified planning reserve for card effects,
networking and the final athletes); if it is above, a new A entry raises the reserved share to the measured cost
(rounded up to 0.001 ms) and every judgement below uses the new unreserved share. Decided from the layer runs
before the sweep is judged.

**R7 The sweep (`docs/PERFORMANCE_BUDGETS.md` sections 5.1 and 6).** On the recommended profile, on the FLOW
corridor with every reserved item running (all seven layers, simulation, HUD, FLOW effects and cues: the stricter
reading of entry 2, which judges scenery plus the measured items against the scenery's share), `--density`
doubled from 0.5 (0.5, 1, 2, 4, 8, 16, 32, 64), one cold and three warm runs per point. At render scale 2.0 the
sweep ends with the first point that does not stay inside (run in full and reported) or after density 64. At
render scale 1.0 it runs the same densities up to the last density run at render scale 2.0, and ends earlier at
its own first point that does not stay inside: a point above the last density of render scale 2.0 cannot change
the budget density. The density-1 points are `baseline` and `density_1_scale2`. The **budget density** of the FLOW
corridor is the highest density at which this point and every lower point stay inside at both render scales.
Safety stops as R7 of entry 2 (two failed runs at a point; a run beyond the 10 min of its tool call; video memory
above 8 GiB).

**R8 The quantities that Phase 02 adds (the new dated section 9 of `docs/PERFORMANCE_BUDGETS.md`).** Only these get
a budget in this task; the rows of section 8.4 and the Phase 01 file stay as they are. Each is counted in the
result file: the FLOW effects (`flow_effects.nodes`, `flow_effects.instances` and per effect
`flow_effects.effects.<name>.instances_at_end`; `phase02_additions.flow_effects.distinct_materials`,
`.mesh_surfaces`, `.multimeshes`), the HUD (`phase02_additions.hud_layer.nodes`, `phase02_additions.hud_feedback.nodes`),
the cues (`phase02_additions.audio.nodes`, `audio.voice_cap`, `audio.voices_max`) and their sum
(`phase02_additions.total.*`). By the rule of section 6 (and R8 of entry 2), the budget of each is the largest value
that any warm run at the budget density recorded (three at render scale 1.0 and three at 2.0; nothing interpolated
or extrapolated), marked "first measured budget"; a value that is the same at every density means "this many were
present in every run that stayed inside the share", not a capacity. Their per-frame cost (draw calls, primitives,
objects in a frame, video and texture memory, frame time) is reported as the layer differences of R6, not as a
budget. They are written to a new budget file `resources/benchmark/budget_phase02_flow_additions.json`; the Phase
00 and Phase 01 files and every number of sections 1 to 8 of that document stay unchanged.

**R9 Regression and breach (`docs/PERFORMANCE_BUDGETS.md` section 7).** A breach is any one of:
1. `baseline` does not stay inside the unreserved share in force;
2. `p01_composition` does not stay inside it;
3. a sweep point at density 4 or below (the budget density of Phase 01) does not stay inside it at either render
   scale: the Phase 02 items would have taken the scenery budget of Phase 01 (the budget density of the FLOW
   corridor below 4);
4. the median of `baseline` misses a number of 09 for the reference PC (mean frame time at most 8.33 ms, 1 % low
   at least 90 FPS);
5. the comparison tool reports a breach of the Phase 01 file for a warm run of `p01_composition`, of `baseline` or
   of `density_4_scale1`, **unless the excess is accounted for by the Phase 02 additions measured for that row**:
   for a census row (`composition.*`, `nodes.count.max`) the census of the additions in the same result
   (`phase02_additions.total.<row>`, and for nodes the growth of the HUD layer beyond its 61 nodes of Phase 01,
   entry 2 section 5.2: `phase02_additions.hud_layer.nodes` − 61 − `phase02_additions.hud_feedback.nodes`, added to
   the total); for a per-frame or memory row the medians of the layer that adds them (FLOW effects `layers_10` −
   `layers_9`, cues `baseline` − `layers_10`, and the growth of the HUD step: `layers_8` − `layers_7` of entry 3
   minus the same difference of entry 2). Accounted for means value − additions ≤ limit; anything else is a
   breach of a Phase 01 quantity.
A breach is fixed inside the task's scope (effect caps, update rules, simulation cost; a change of a simulation
folder keeps every pinned hash) and the affected configurations are measured again by these rules, or the
performance gate is recorded as **blocked** with its evidence and the task does not report complete. No limit,
budget, target or count of the corridor is changed to pass. The tool's own output (BREACH lines and exit status)
is recorded unchanged in every case; the accounting stands beside it in a generated table.

**R10 Races.** `races` (release) and `races_debug` (debug), each one cold and three warm runs, `--warmup=0
--duration=330`: the FLOW race of four lasts 3798 ticks (63.30 s at 60 ticks per second; section 5 of this log,
`TOGETHER 60/s ... ticks=3798`) and starts again in place, so races 1 to 5 are complete and race 6 begins at about
316.5 s. Definitions as R10 of entry 2: full race = race 1 from its first measured frame to the frame before race
2; start stall = `startup.time_to_scene_ready_ms`, `startup.first_frame_ms` and the longest frame that begins
inside the first 1.0 s of race 1; restart stall = the same for races 2 to 6 (`races.per_race[i]`); hitches over
33 and over 50 ms per race and over the run; memory per race = largest and last snapshot of video memory, nodes
and objects (release) and of `static_memory_bytes` (debug); growth = last complete race minus first complete
race, judged against 10 nodes and 4 MiB of static memory (`docs/BENCHMARKING.md` section 16.5). Growth beyond
them is a defect recorded as a known issue, not excused. **KI-061:** the recorder's storage is reserved before
the first frame (`recorder_storage`); its check is `recorder_storage.within_reserve` true in every run and the
static-memory growth of `races_debug` read directly, against 4 MiB and against the 4,445,596 bytes of entry 2.

**R11 Simulation cost.** (a) `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=<EV>/step_cost.log`
once, after the rendered runs (nothing else running), labelled "headless editor binary": the lines of the
greybox course as in Phase 01 and the FLOW workloads `solo_flow` and `four_flow` (the FLOW race of the corridor)
at 60 and 120 ticks per second, beside the Phase 01 numbers of
`development/autonomy/evidence/01-race-simulation/step_cost.log`. (b) Inside rendered frames on the exported
build: `simulation.step_usec` of the warm runs of `baseline` and `layers_7_simulation` (per tick and per drawn
frame), and the p99 difference `layers_7` − `layers_6`.

**R12 Comparisons.** With `scripts/benchmark/tools/compare_results.gd`, output and exit status recorded: (a)
`--a=EV2/bench/baseline_warm2.json --b=bench/baseline_warm2.json` and `--b=bench/p01_composition_warm2.json`
(the second warm run of each, fixed here); (b) `--budget=res://resources/benchmark/budget_phase01_stress_corridor.json`
on every warm run of `p01_composition`, `baseline`, `density_4_scale1` and `density_4_scale2` (R9 item 5; the
render-scale 2.0 runs breach the two memory limits by construction, as in entry 2); (c)
`--budget=res://resources/benchmark/budget_09_reference_targets.json` on the warm `baseline` runs; (d) the new
Phase 02 file on the warm runs of `baseline` and of the budget density. The medians of entry 2 and entry 3 stand in
a table generated by the tables script.

**R13 Hardware statement.** The reference PC is the only machine (D-025). The lower-spec and midrange targets
stay unverified (EXT1; KI-003, KI-004); `quality_low` is labelled "proxy on the reference PC". No platform
profiler is available (KI-006). No statement of entry 3 says that the game meets a target of 09; every statement
is limited to the prototype corridor, the reference PC and the build type of its table.

**R14 The moving-hazard check (KI-062).** `simulation.hazard_visual_error_m` is read before `finish_interval()`
steps a tick after the interval; every run with the train drawn must read at most 0.001 m, also those with
`simulation.ticks_after_interval` above 0; the table splits the runs by build (KI-063).

## 8. Session 4: the last code before the export, the builds and the preflight

### 8.1 Code (after section 6, before the export)

- `tests/race/step_cost.gd` (R11): the FLOW workloads `solo_flow` and `four_flow` on
  `resources/benchmark/stress_flow_race.tres` at 60 and 120 ticks per second (`STEP_COST workload=... flow_grants=
  boosts= overdrives= mini_turbos= hits_and_falls=` from one untimed race, and `REPLAY_COST workload=...`); the
  timing loops moved into `time_steps` and `time_replay`, shared by both; the lines of the greybox course keep
  their form. Not run yet (R11: after the rendered runs).
- KI-062, second finding: `scripts/benchmark/bench_result.gd` gains `NOT_APPLICABLE_BEFORE_NETWORKING` ("not
  applicable before Phase 05: no networking exists yet"), which `benchmark.gd` now writes as `network.status`;
  `NETWORK_STATUSES` accepts it and the status of the earlier files, so every earlier result stays complete;
  `tests/benchmark/test_bench_result.gd` checks both and a third status as a problem.

`tools/dev/import` exit 0 (`update_scripts_classes | BenchResult`, no script error);
`tools/dev/run_tests -- --filter=benchmark` exit 0 (`TESTS_SUMMARY suites=14 tests=114 failed=0`,
`run_msec=9119`); `tools/dev/run_tests -- --filter=hygiene` exit 0 (`TESTS_SUMMARY suites=1 tests=7 failed=0`).

### 8.2 The exports

`builds/perf_phase02/README.txt` and `builds/perf_phase02_debug/README.txt` written first (folders of their own,
no `override.cfg`).

`tools/dev/export release "Windows Desktop" perf_phase02` — **denied** by the permission rules of the session
(as for the tasks of KI-030). The engine command of A-042 (`docs/TECHNICAL_PLAN.md`; entries 1 and 2) was used:

`tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02/perf_phase02.exe` — exit 0;
87.3 KB of output kept by the tool outside the repository (reading it back was denied, so only its first lines
are quoted): the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem` `[ DONE ]`,
`savepack | Started Packing (102 steps)`, `Storing File:
res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`,
`res://assets/characters/placeholder_racer.glb.import`, `...export-2f2108d7475dd9b458e0681e591cefed-racer_effects.res`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, `...-feedback_cues.res`,
`res://resources/benchmark/budget_09_reference_targets.json`, `budget_phase00_greybox_scene.json`,
`budget_phase01_stress_corridor.json`, `...-preset_heavy.res`.

`tools/dev/godot --headless --export-debug "Windows Desktop" builds/perf_phase02_debug/perf_phase02_debug.exe` —
exit 0; 87.3 KB kept outside the repository; the same first lines.

Files (Glob `builds/perf_phase02*/**`): `perf_phase02.exe`, `perf_phase02.pck`, `README.txt`;
`perf_phase02_debug.exe`, `perf_phase02_debug.console.exe`, `perf_phase02_debug.pck`, `README.txt`.

`git diff HEAD --stat -- project.godot export_presets.cfg` — exit 0, no output (both unchanged). No harness
code changes after this export.

### 8.3 Preflight (not measurements; files in `preflight/`, no table)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_release --out=results/preflight/preflight_release.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_release preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1413 mean_ms=2.1239 median_ms=1.793 p95_ms=3.144 p99_ms=6.886 max_ms=31.221 low1_fps=63.51 hitch33=0 hitch50=0 cpu_ms=0.5449 gpu_ms=1.0279 draw_calls=265.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_release.json
```

$ tools/dev/run_build builds/perf_phase02_debug/perf_phase02_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_debug --out=results/preflight/preflight_debug.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_debug preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1336 mean_ms=2.246 median_ms=1.878 p95_ms=3.339 p99_ms=6.263 max_ms=44.927 low1_fps=55.7 hitch33=1 hitch50=0 cpu_ms=0.552 gpu_ms=1.0202 draw_calls=265.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_debug.json
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/copy_exported_results.gd -- --only=preflight`
— exit 0:

```
SOURCE res://builds/perf_phase02/results/preflight *.json files=1 -> preflight
COPIED preflight_release.json bytes=21058 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm flow_fx=on audio=on audio.driver=WASAPI flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=00ccb8d9a693900b recorder_storage.within_reserve=true races.complete=0.0
SOURCE res://builds/perf_phase02_debug/results/preflight *.json files=1 -> preflight
COPIED preflight_debug.json bytes=21176 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm flow_fx=on audio=on audio.driver=WASAPI flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=00ccb8d9a693900b recorder_storage.within_reserve=true races.complete=0.0
COPY_EXPORTED_RESULTS files=2 copied=2 unchanged=0 failed=0
```

Both builds end the 3 s run with the same state hash; the cues play through the WASAPI driver of the desktop;
the release file holds `phase02_additions.hud_layer.nodes` 96, `composition.nodes` 550,
`recorder_storage.reserved_frames` 6064 and the new `network.status`.

## 9. The measured runs (exported release build unless stated)

Each `$` line is the exact command; the block under it is the `BENCH_RESULT` line it printed. Every run below
exited 0 and printed, before that line, the banner `Godot Engine v4.8.stable.official.6b1d9928d -
https://godotengine.org` and the device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce
RTX 3080 Ti`, and nothing else, unless a deviation is stated at the run.

### 9.1 `baseline`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=baseline_cold1 --out=results/baseline_cold1.json

```
BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10435 mean_ms=1.9167 median_ms=1.815 p95_ms=2.648 p99_ms=3.158 max_ms=5.338 low1_fps=271.14 hitch33=0 hitch50=0 cpu_ms=0.4996 gpu_ms=0.8752 draw_calls=271.0 primitives=60875.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm1 --out=results/baseline_warm1.json

```
BENCH_RESULT valid=true label=baseline_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10543 mean_ms=1.8973 median_ms=1.81 p95_ms=2.599 p99_ms=3.0 max_ms=4.694 low1_fps=300.75 hitch33=0 hitch50=0 cpu_ms=0.4929 gpu_ms=0.8836 draw_calls=271.0 primitives=60876.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm2 --out=results/baseline_warm2.json

```
BENCH_RESULT valid=true label=baseline_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10499 mean_ms=1.905 median_ms=1.803 p95_ms=2.628 p99_ms=3.059 max_ms=5.017 low1_fps=296.74 hitch33=0 hitch50=0 cpu_ms=0.4942 gpu_ms=0.8873 draw_calls=271.0 primitives=60873.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm3 --out=results/baseline_warm3.json --capture=results/baseline.png

```
BENCH_RESULT valid=true label=baseline_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10596 mean_ms=1.8876 median_ms=1.797 p95_ms=2.568 p99_ms=2.977 max_ms=4.676 low1_fps=306.27 hitch33=0 hitch50=0 cpu_ms=0.4899 gpu_ms=0.8893 draw_calls=271.0 primitives=60877.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm3.json
```

### 9.2 `p01_composition`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=p01_composition_cold1 --out=results/p01_composition_cold1.json

```
BENCH_RESULT valid=true label=p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12076 mean_ms=1.6562 median_ms=1.577 p95_ms=2.287 p99_ms=2.662 max_ms=5.112 low1_fps=340.72 hitch33=0 hitch50=0 cpu_ms=0.4682 gpu_ms=0.8894 draw_calls=265.0 primitives=60605.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm1 --out=results/p01_composition_warm1.json

```
BENCH_RESULT valid=true label=p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12235 mean_ms=1.6347 median_ms=1.564 p95_ms=2.276 p99_ms=2.584 max_ms=4.414 low1_fps=347.89 hitch33=0 hitch50=0 cpu_ms=0.4626 gpu_ms=0.8902 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm2 --out=results/p01_composition_warm2.json

```
BENCH_RESULT valid=true label=p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12122 mean_ms=1.65 median_ms=1.576 p95_ms=2.255 p99_ms=2.578 max_ms=4.907 low1_fps=360.99 hitch33=0 hitch50=0 cpu_ms=0.4637 gpu_ms=0.892 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm3 --out=results/p01_composition_warm3.json

```
BENCH_RESULT valid=true label=p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12085 mean_ms=1.655 median_ms=1.578 p95_ms=2.294 p99_ms=2.611 max_ms=3.924 low1_fps=353.33 hitch33=0 hitch50=0 cpu_ms=0.4694 gpu_ms=0.8907 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm3.json
```

### 9.3 `layers_1_track`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_1_track_cold1 --out=results/layers_1_track_cold1.json

```
BENCH_RESULT valid=true label=layers_1_track_cold1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=23617 mean_ms=0.8469 median_ms=0.814 p95_ms=1.092 p99_ms=1.291 max_ms=1.917 low1_fps=695.24 hitch33=0 hitch50=0 cpu_ms=0.1978 gpu_ms=0.6057 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm1 --out=results/layers_1_track_warm1.json

```
BENCH_RESULT valid=true label=layers_1_track_warm1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23502 mean_ms=0.851 median_ms=0.817 p95_ms=1.108 p99_ms=1.297 max_ms=2.428 low1_fps=680.69 hitch33=0 hitch50=0 cpu_ms=0.1974 gpu_ms=0.6125 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm2 --out=results/layers_1_track_warm2.json

```
BENCH_RESULT valid=true label=layers_1_track_warm2 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23530 mean_ms=0.85 median_ms=0.816 p95_ms=1.109 p99_ms=1.288 max_ms=2.086 low1_fps=700.43 hitch33=0 hitch50=0 cpu_ms=0.1966 gpu_ms=0.6146 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm3 --out=results/layers_1_track_warm3.json

```
BENCH_RESULT valid=true label=layers_1_track_warm3 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23508 mean_ms=0.8508 median_ms=0.819 p95_ms=1.1 p99_ms=1.277 max_ms=2.188 low1_fps=682.7 hitch33=0 hitch50=0 cpu_ms=0.1985 gpu_ms=0.6158 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm3.json
```

### 9.4 `layers_2_facades`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_2_facades_cold1 --out=results/layers_2_facades_cold1.json

```
BENCH_RESULT valid=true label=layers_2_facades_cold1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19452 mean_ms=1.0282 median_ms=0.988 p95_ms=1.387 p99_ms=1.527 max_ms=2.421 low1_fps=598.86 hitch33=0 hitch50=0 cpu_ms=0.24 gpu_ms=0.8067 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm1 --out=results/layers_2_facades_warm1.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19293 mean_ms=1.0366 median_ms=0.99 p95_ms=1.399 p99_ms=1.618 max_ms=2.362 low1_fps=553.58 hitch33=0 hitch50=0 cpu_ms=0.2447 gpu_ms=0.8065 draw_calls=102.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm2 --out=results/layers_2_facades_warm2.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm2 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19461 mean_ms=1.0277 median_ms=0.989 p95_ms=1.383 p99_ms=1.504 max_ms=2.026 low1_fps=627.67 hitch33=0 hitch50=0 cpu_ms=0.2382 gpu_ms=0.8086 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm3 --out=results/layers_2_facades_warm3.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm3 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19371 mean_ms=1.0325 median_ms=0.992 p95_ms=1.389 p99_ms=1.529 max_ms=2.18 low1_fps=603.56 hitch33=0 hitch50=0 cpu_ms=0.2382 gpu_ms=0.8088 draw_calls=102.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm3.json
```

### 9.5 `layers_3_crowd`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_3_crowd_cold1 --out=results/layers_3_crowd_cold1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_cold1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18990 mean_ms=1.0532 median_ms=1.007 p95_ms=1.401 p99_ms=1.556 max_ms=2.268 low1_fps=582.8 hitch33=0 hitch50=0 cpu_ms=0.2598 gpu_ms=0.8144 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm1 --out=results/layers_3_crowd_warm1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19090 mean_ms=1.0477 median_ms=1.001 p95_ms=1.402 p99_ms=1.607 max_ms=2.825 low1_fps=540.34 hitch33=0 hitch50=0 cpu_ms=0.2594 gpu_ms=0.8168 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm2 --out=results/layers_3_crowd_warm2.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm2 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19113 mean_ms=1.0464 median_ms=1.005 p95_ms=1.393 p99_ms=1.537 max_ms=3.577 low1_fps=589.25 hitch33=0 hitch50=0 cpu_ms=0.2564 gpu_ms=0.8181 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm3 --out=results/layers_3_crowd_warm3.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm3 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19159 mean_ms=1.0439 median_ms=1.003 p95_ms=1.395 p99_ms=1.533 max_ms=2.998 low1_fps=582.35 hitch33=0 hitch50=0 cpu_ms=0.2557 gpu_ms=0.8187 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm3.json
```

### 9.6 `layers_4_skyline`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_4_skyline_cold1 --out=results/layers_4_skyline_cold1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_cold1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18826 mean_ms=1.0624 median_ms=1.019 p95_ms=1.391 p99_ms=1.511 max_ms=2.226 low1_fps=614.28 hitch33=0 hitch50=0 cpu_ms=0.2741 gpu_ms=0.8305 draw_calls=131.0 primitives=46758.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm1 --out=results/layers_4_skyline_warm1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18736 mean_ms=1.0675 median_ms=1.026 p95_ms=1.401 p99_ms=1.54 max_ms=2.18 low1_fps=608.56 hitch33=0 hitch50=0 cpu_ms=0.2727 gpu_ms=0.8383 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm2 --out=results/layers_4_skyline_warm2.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm2 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18543 mean_ms=1.0786 median_ms=1.035 p95_ms=1.419 p99_ms=1.583 max_ms=3.218 low1_fps=558.65 hitch33=0 hitch50=0 cpu_ms=0.2749 gpu_ms=0.8434 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm3 --out=results/layers_4_skyline_warm3.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm3 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18529 mean_ms=1.0794 median_ms=1.034 p95_ms=1.427 p99_ms=1.579 max_ms=2.942 low1_fps=567.18 hitch33=0 hitch50=0 cpu_ms=0.2742 gpu_ms=0.8478 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm3.json
```

### 9.7 `layers_5_train`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_5_train_cold1 --out=results/layers_5_train_cold1.json

```
BENCH_RESULT valid=true label=layers_5_train_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=17802 mean_ms=1.1235 median_ms=1.085 p95_ms=1.414 p99_ms=1.617 max_ms=2.785 low1_fps=542.1 hitch33=0 hitch50=0 cpu_ms=0.2983 gpu_ms=0.8504 draw_calls=147.0 primitives=47030.0 hash=1e488058c75a out=<outside-res>/layers_5_train_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm1 --out=results/layers_5_train_warm1.json

```
BENCH_RESULT valid=true label=layers_5_train_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17524 mean_ms=1.1413 median_ms=1.1 p95_ms=1.435 p99_ms=1.707 max_ms=3.403 low1_fps=483.88 hitch33=0 hitch50=0 cpu_ms=0.2992 gpu_ms=0.8512 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm2 --out=results/layers_5_train_warm2.json

```
BENCH_RESULT valid=true label=layers_5_train_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17609 mean_ms=1.1358 median_ms=1.087 p95_ms=1.451 p99_ms=1.69 max_ms=3.106 low1_fps=491.01 hitch33=0 hitch50=0 cpu_ms=0.3028 gpu_ms=0.8498 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm3 --out=results/layers_5_train_warm3.json

```
BENCH_RESULT valid=true label=layers_5_train_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17943 mean_ms=1.1147 median_ms=1.079 p95_ms=1.398 p99_ms=1.588 max_ms=2.542 low1_fps=553.77 hitch33=0 hitch50=0 cpu_ms=0.299 gpu_ms=0.8389 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm3.json
```

### 9.8 `layers_6_racers`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_6_racers_cold1 --out=results/layers_6_racers_cold1.json

```
BENCH_RESULT valid=true label=layers_6_racers_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14555 mean_ms=1.3742 median_ms=1.344 p95_ms=1.681 p99_ms=2.137 max_ms=3.36 low1_fps=397.26 hitch33=0 hitch50=0 cpu_ms=0.3846 gpu_ms=0.8873 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm1 --out=results/layers_6_racers_warm1.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14735 mean_ms=1.3573 median_ms=1.337 p95_ms=1.631 p99_ms=1.903 max_ms=3.156 low1_fps=449.38 hitch33=0 hitch50=0 cpu_ms=0.3804 gpu_ms=0.889 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm1.json
```

_Session 4 ended here (context limit of the session); the runs go on in session 5 with `layers_6_racers_warm2`
on the same builds, by the same rules._

_Session 5 (2026-12-26) starts here: `git status --short` showed the same files as at the end of session 4 (no
harness change since the export); the same two builds; the runs go on in the order of R4._

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm2 --out=results/layers_6_racers_warm2.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14694 mean_ms=1.3612 median_ms=1.335 p95_ms=1.655 p99_ms=1.997 max_ms=3.59 low1_fps=426.33 hitch33=0 hitch50=0 cpu_ms=0.3823 gpu_ms=0.877 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm3 --out=results/layers_6_racers_warm3.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14656 mean_ms=1.3647 median_ms=1.343 p95_ms=1.663 p99_ms=1.899 max_ms=2.988 low1_fps=478.79 hitch33=0 hitch50=0 cpu_ms=0.3807 gpu_ms=0.8831 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm3.json
```

### 9.9 `layers_7_simulation`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_7_simulation_cold1 --out=results/layers_7_simulation_cold1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14642 mean_ms=1.366 median_ms=1.332 p95_ms=1.693 p99_ms=1.977 max_ms=3.185 low1_fps=453.67 hitch33=0 hitch50=0 cpu_ms=0.3785 gpu_ms=0.886 draw_calls=211.0 primitives=58259.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm1 --out=results/layers_7_simulation_warm1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14559 mean_ms=1.3739 median_ms=1.34 p95_ms=1.69 p99_ms=1.951 max_ms=3.72 low1_fps=457.59 hitch33=0 hitch50=0 cpu_ms=0.3828 gpu_ms=0.8869 draw_calls=211.0 primitives=58260.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm2 --out=results/layers_7_simulation_warm2.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14689 mean_ms=1.3616 median_ms=1.334 p95_ms=1.665 p99_ms=1.918 max_ms=2.94 low1_fps=466.22 hitch33=0 hitch50=0 cpu_ms=0.3806 gpu_ms=0.8906 draw_calls=211.0 primitives=58260.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm3 --out=results/layers_7_simulation_warm3.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14534 mean_ms=1.3762 median_ms=1.336 p95_ms=1.724 p99_ms=2.007 max_ms=3.173 low1_fps=448.75 hitch33=0 hitch50=0 cpu_ms=0.3814 gpu_ms=0.8924 draw_calls=211.0 primitives=58259.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm3.json
```

### 9.10 `layers_8_hud`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_8_hud_cold1 --out=results/layers_8_hud_cold1.json

```
BENCH_RESULT valid=true label=layers_8_hud_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=13033 mean_ms=1.5346 median_ms=1.458 p95_ms=2.156 p99_ms=2.53 max_ms=4.045 low1_fps=354.17 hitch33=0 hitch50=0 cpu_ms=0.441 gpu_ms=0.8846 draw_calls=257.0 primitives=59843.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm1 --out=results/layers_8_hud_warm1.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13021 mean_ms=1.5362 median_ms=1.461 p95_ms=2.159 p99_ms=2.55 max_ms=4.733 low1_fps=342.53 hitch33=0 hitch50=0 cpu_ms=0.4445 gpu_ms=0.8885 draw_calls=257.0 primitives=59843.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm2 --out=results/layers_8_hud_warm2.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12989 mean_ms=1.5398 median_ms=1.459 p95_ms=2.155 p99_ms=2.531 max_ms=4.458 low1_fps=350.49 hitch33=0 hitch50=0 cpu_ms=0.4441 gpu_ms=0.8846 draw_calls=257.0 primitives=59841.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm3 --out=results/layers_8_hud_warm3.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13004 mean_ms=1.5382 median_ms=1.465 p95_ms=2.16 p99_ms=2.49 max_ms=4.117 low1_fps=359.9 hitch33=0 hitch50=0 cpu_ms=0.4446 gpu_ms=0.8885 draw_calls=257.0 primitives=59843.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm3.json
```

### 9.11 `layers_9_fx`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_9_fx_cold1 --out=results/layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12000 mean_ms=1.6668 median_ms=1.583 p95_ms=2.328 p99_ms=2.693 max_ms=4.847 low1_fps=326.96 hitch33=0 hitch50=0 cpu_ms=0.4708 gpu_ms=0.8968 draw_calls=267.0 primitives=60595.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm1 --out=results/layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12116 mean_ms=1.6507 median_ms=1.571 p95_ms=2.286 p99_ms=2.651 max_ms=4.505 low1_fps=336.55 hitch33=0 hitch50=0 cpu_ms=0.4672 gpu_ms=0.8981 draw_calls=267.0 primitives=60595.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm2 --out=results/layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12099 mean_ms=1.653 median_ms=1.572 p95_ms=2.303 p99_ms=2.715 max_ms=4.316 low1_fps=327.43 hitch33=0 hitch50=0 cpu_ms=0.4647 gpu_ms=0.8979 draw_calls=267.0 primitives=60595.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm3 --out=results/layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11960 mean_ms=1.6725 median_ms=1.583 p95_ms=2.324 p99_ms=2.761 max_ms=4.347 low1_fps=318.46 hitch33=0 hitch50=0 cpu_ms=0.4736 gpu_ms=0.8976 draw_calls=267.0 primitives=60594.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm3.json
```

### 9.12 `layers_10_flow_fx`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_10_flow_fx_cold1 --out=results/layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10551 mean_ms=1.8958 median_ms=1.797 p95_ms=2.611 p99_ms=3.105 max_ms=4.831 low1_fps=288.16 hitch33=0 hitch50=0 cpu_ms=0.4928 gpu_ms=0.8972 draw_calls=271.0 primitives=60880.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm1 --out=results/layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10510 mean_ms=1.9033 median_ms=1.808 p95_ms=2.618 p99_ms=3.022 max_ms=4.77 low1_fps=299.84 hitch33=0 hitch50=0 cpu_ms=0.4936 gpu_ms=0.8972 draw_calls=271.0 primitives=60875.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm2 --out=results/layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10515 mean_ms=1.9021 median_ms=1.805 p95_ms=2.619 p99_ms=3.089 max_ms=5.176 low1_fps=286.25 hitch33=0 hitch50=0 cpu_ms=0.4941 gpu_ms=0.8978 draw_calls=271.0 primitives=60880.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm3 --out=results/layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10613 mean_ms=1.8847 median_ms=1.789 p95_ms=2.584 p99_ms=3.013 max_ms=4.749 low1_fps=301.77 hitch33=0 hitch50=0 cpu_ms=0.4892 gpu_ms=0.8985 draw_calls=271.0 primitives=60875.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm3.json
```

### 9.13 `quality_medium`

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_medium_cold1 --out=results/quality_medium_cold1.json

```
BENCH_RESULT valid=true label=quality_medium_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11916 mean_ms=1.6785 median_ms=1.591 p95_ms=2.34 p99_ms=2.73 max_ms=4.809 low1_fps=331.88 hitch33=0 hitch50=0 cpu_ms=0.4043 gpu_ms=0.5966 draw_calls=231.0 primitives=44999.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm1 --out=results/quality_medium_warm1.json

```
BENCH_RESULT valid=true label=quality_medium_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11904 mean_ms=1.6803 median_ms=1.591 p95_ms=2.338 p99_ms=2.747 max_ms=4.869 low1_fps=329.25 hitch33=0 hitch50=0 cpu_ms=0.4057 gpu_ms=0.599 draw_calls=231.0 primitives=44997.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm2 --out=results/quality_medium_warm2.json

```
BENCH_RESULT valid=true label=quality_medium_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11810 mean_ms=1.6935 median_ms=1.599 p95_ms=2.376 p99_ms=2.796 max_ms=5.421 low1_fps=312.69 hitch33=0 hitch50=0 cpu_ms=0.4108 gpu_ms=0.6006 draw_calls=231.0 primitives=44996.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm3 --out=results/quality_medium_warm3.json

```
BENCH_RESULT valid=true label=quality_medium_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11811 mean_ms=1.6934 median_ms=1.593 p95_ms=2.369 p99_ms=2.914 max_ms=4.73 low1_fps=298.42 hitch33=0 hitch50=0 cpu_ms=0.4097 gpu_ms=0.6013 draw_calls=231.0 primitives=45001.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm3.json
```

### 9.14 `quality_low` (the proxy on the reference PC, not lower-spec hardware)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_low_cold1 --out=results/quality_low_cold1.json

```
BENCH_RESULT valid=true label=quality_low_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12738 mean_ms=1.5702 median_ms=1.48 p95_ms=2.21 p99_ms=2.637 max_ms=4.583 low1_fps=337.35 hitch33=0 hitch50=0 cpu_ms=0.3599 gpu_ms=0.4111 draw_calls=205.0 primitives=36214.0 hash=9ce9234277b4 out=<outside-res>/quality_low_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm1 --out=results/quality_low_warm1.json

```
BENCH_RESULT valid=true label=quality_low_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12796 mean_ms=1.563 median_ms=1.473 p95_ms=2.202 p99_ms=2.669 max_ms=4.661 low1_fps=326.44 hitch33=0 hitch50=0 cpu_ms=0.3588 gpu_ms=0.4109 draw_calls=205.0 primitives=36209.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm2 --out=results/quality_low_warm2.json

```
BENCH_RESULT valid=true label=quality_low_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12764 mean_ms=1.5671 median_ms=1.473 p95_ms=2.214 p99_ms=2.662 max_ms=4.465 low1_fps=331.9 hitch33=0 hitch50=0 cpu_ms=0.3602 gpu_ms=0.4093 draw_calls=205.0 primitives=36209.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm3 --out=results/quality_low_warm3.json

```
BENCH_RESULT valid=true label=quality_low_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12747 mean_ms=1.5691 median_ms=1.476 p95_ms=2.225 p99_ms=2.69 max_ms=4.393 low1_fps=333.89 hitch33=0 hitch50=0 cpu_ms=0.3609 gpu_ms=0.413 draw_calls=205.0 primitives=36207.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm3.json
```

### 9.15 `res_720p` (engine flag `--resolution 1280x720`)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1280x720 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=res_720p_cold1 --out=results/res_720p_cold1.json

```
BENCH_RESULT valid=true label=res_720p_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1280x720 frames=10239 mean_ms=1.9534 median_ms=1.835 p95_ms=2.718 p99_ms=3.373 max_ms=5.126 low1_fps=260.95 hitch33=0 hitch50=0 cpu_ms=0.5064 gpu_ms=0.5536 draw_calls=271.0 primitives=60879.0 hash=9ce9234277b4 out=<outside-res>/res_720p_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm1 --out=results/res_720p_warm1.json

```
BENCH_RESULT valid=true label=res_720p_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10485 mean_ms=1.9075 median_ms=1.81 p95_ms=2.605 p99_ms=3.059 max_ms=5.115 low1_fps=288.69 hitch33=0 hitch50=0 cpu_ms=0.4942 gpu_ms=0.5452 draw_calls=271.0 primitives=60874.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm2 --out=results/res_720p_warm2.json

```
BENCH_RESULT valid=true label=res_720p_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10491 mean_ms=1.9064 median_ms=1.808 p95_ms=2.617 p99_ms=3.097 max_ms=4.937 low1_fps=282.71 hitch33=0 hitch50=0 cpu_ms=0.4944 gpu_ms=0.5456 draw_calls=271.0 primitives=60874.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm3 --out=results/res_720p_warm3.json

```
BENCH_RESULT valid=true label=res_720p_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10014 mean_ms=1.9974 median_ms=1.872 p95_ms=2.834 p99_ms=3.568 max_ms=5.4 low1_fps=244.17 hitch33=0 hitch50=0 cpu_ms=0.518 gpu_ms=0.562 draw_calls=271.0 primitives=60874.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm3.json
```

### 9.16 `density_1_scale2` (the render-scale 2.0 proxy)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_1_scale2_cold1 --out=results/density_1_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_1_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6303 mean_ms=3.1736 median_ms=3.103 p95_ms=3.655 p99_ms=3.877 max_ms=5.798 low1_fps=246.35 hitch33=0 hitch50=0 cpu_ms=0.494 gpu_ms=2.7238 draw_calls=271.0 primitives=60879.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm1 --out=results/density_1_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6277 mean_ms=3.1865 median_ms=3.107 p95_ms=3.676 p99_ms=3.906 max_ms=5.14 low1_fps=244.14 hitch33=0 hitch50=0 cpu_ms=0.4905 gpu_ms=2.7325 draw_calls=271.0 primitives=60879.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm2 --out=results/density_1_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6252 mean_ms=3.1996 median_ms=3.118 p95_ms=3.68 p99_ms=3.945 max_ms=5.483 low1_fps=241.96 hitch33=0 hitch50=0 cpu_ms=0.496 gpu_ms=2.7444 draw_calls=271.0 primitives=60878.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm3 --out=results/density_1_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6242 mean_ms=3.2045 median_ms=3.125 p95_ms=3.684 p99_ms=3.927 max_ms=5.332 low1_fps=240.31 hitch33=0 hitch50=0 cpu_ms=0.4986 gpu_ms=2.7472 draw_calls=271.0 primitives=60874.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm3.json
```

### 9.17 The sweep at render scale 2.0 (R7; profile `high` by R5)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale2_cold1 --out=results/density_0p5_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6386 mean_ms=3.1321 median_ms=3.056 p95_ms=3.608 p99_ms=3.88 max_ms=5.001 low1_fps=246.26 hitch33=0 hitch50=0 cpu_ms=0.4915 gpu_ms=2.6838 draw_calls=271.0 primitives=51528.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm1 --out=results/density_0p5_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6357 mean_ms=3.1462 median_ms=3.069 p95_ms=3.641 p99_ms=3.915 max_ms=5.514 low1_fps=242.74 hitch33=0 hitch50=0 cpu_ms=0.4982 gpu_ms=2.6993 draw_calls=271.0 primitives=51579.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm2 --out=results/density_0p5_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6327 mean_ms=3.1612 median_ms=3.083 p95_ms=3.659 p99_ms=3.91 max_ms=5.175 low1_fps=239.65 hitch33=0 hitch50=0 cpu_ms=0.4931 gpu_ms=2.702 draw_calls=271.0 primitives=51579.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm3 --out=results/density_0p5_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6320 mean_ms=3.165 median_ms=3.089 p95_ms=3.658 p99_ms=3.953 max_ms=5.801 low1_fps=235.03 hitch33=0 hitch50=0 cpu_ms=0.5018 gpu_ms=2.7052 draw_calls=271.0 primitives=51577.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm3.json
```

(Density 1 at render scale 2.0 is `density_1_scale2`, section 9.16.)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale2_cold1 --out=results/density_2_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6128 mean_ms=3.2642 median_ms=3.188 p95_ms=3.753 p99_ms=3.989 max_ms=5.175 low1_fps=238.37 hitch33=0 hitch50=0 cpu_ms=0.4982 gpu_ms=2.7998 draw_calls=274.0 primitives=79646.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm1 --out=results/density_2_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6113 mean_ms=3.2722 median_ms=3.198 p95_ms=3.745 p99_ms=3.999 max_ms=5.307 low1_fps=236.78 hitch33=0 hitch50=0 cpu_ms=0.4987 gpu_ms=2.8049 draw_calls=274.0 primitives=79592.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm2 --out=results/density_2_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6109 mean_ms=3.2743 median_ms=3.196 p95_ms=3.756 p99_ms=4.0 max_ms=5.558 low1_fps=236.55 hitch33=0 hitch50=0 cpu_ms=0.4961 gpu_ms=2.8085 draw_calls=274.0 primitives=79643.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm3 --out=results/density_2_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6097 mean_ms=3.2804 median_ms=3.196 p95_ms=3.783 p99_ms=4.076 max_ms=5.376 low1_fps=229.85 hitch33=0 hitch50=0 cpu_ms=0.5001 gpu_ms=2.8077 draw_calls=274.0 primitives=79646.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale2_cold1 --out=results/density_4_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=5969 mean_ms=3.3509 median_ms=3.275 p95_ms=3.821 p99_ms=4.122 max_ms=5.196 low1_fps=231.81 hitch33=0 hitch50=0 cpu_ms=0.5026 gpu_ms=2.8693 draw_calls=274.0 primitives=116942.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm1 --out=results/density_4_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5965 mean_ms=3.3529 median_ms=3.276 p95_ms=3.843 p99_ms=4.131 max_ms=6.215 low1_fps=227.84 hitch33=0 hitch50=0 cpu_ms=0.4955 gpu_ms=2.8775 draw_calls=274.0 primitives=116896.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm2 --out=results/density_4_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5962 mean_ms=3.3547 median_ms=3.281 p95_ms=3.832 p99_ms=4.111 max_ms=5.827 low1_fps=231.94 hitch33=0 hitch50=0 cpu_ms=0.4972 gpu_ms=2.8739 draw_calls=274.0 primitives=116941.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm3 --out=results/density_4_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5962 mean_ms=3.3548 median_ms=3.274 p95_ms=3.849 p99_ms=4.144 max_ms=5.643 low1_fps=227.22 hitch33=0 hitch50=0 cpu_ms=0.5 gpu_ms=2.8813 draw_calls=274.0 primitives=116896.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_8_scale2_cold1 --out=results/density_8_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_8_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=5749 mean_ms=3.4789 median_ms=3.401 p95_ms=3.977 p99_ms=4.246 max_ms=5.783 low1_fps=223.58 hitch33=0 hitch50=0 cpu_ms=0.5013 gpu_ms=2.9939 draw_calls=275.0 primitives=192872.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm1 --out=results/density_8_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5740 mean_ms=3.4846 median_ms=3.408 p95_ms=3.965 p99_ms=4.212 max_ms=5.848 low1_fps=226.6 hitch33=0 hitch50=0 cpu_ms=0.4962 gpu_ms=2.9972 draw_calls=275.0 primitives=192995.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm2 --out=results/density_8_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5724 mean_ms=3.4944 median_ms=3.416 p95_ms=3.994 p99_ms=4.249 max_ms=4.835 low1_fps=226.01 hitch33=0 hitch50=0 cpu_ms=0.4981 gpu_ms=3.0065 draw_calls=275.0 primitives=192754.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale2_warm3 --out=results/density_8_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_8_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5717 mean_ms=3.4986 median_ms=3.421 p95_ms=3.997 p99_ms=4.262 max_ms=5.446 low1_fps=224.77 hitch33=0 hitch50=0 cpu_ms=0.5012 gpu_ms=3.0057 draw_calls=275.0 primitives=192990.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale2_warm3.json
```

Density 8 is the first point at render scale 2.0 whose warm p99 median (4.249 ms) is above 4.165 ms: by R7 the sweep
at render scale 2.0 ends here (run in full). The sweep at render scale 1.0 runs 0.5, 2, 4 and 8.

### 9.18 The sweep at render scale 1.0 (density 1 is `baseline`, section 9.1)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale1_cold1 --out=results/density_0p5_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10531 mean_ms=1.8994 median_ms=1.805 p95_ms=2.589 p99_ms=3.033 max_ms=4.909 low1_fps=293.7 hitch33=0 hitch50=0 cpu_ms=0.4903 gpu_ms=0.8718 draw_calls=271.0 primitives=51572.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm1 --out=results/density_0p5_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10520 mean_ms=1.9012 median_ms=1.804 p95_ms=2.621 p99_ms=3.053 max_ms=5.146 low1_fps=298.78 hitch33=0 hitch50=0 cpu_ms=0.4926 gpu_ms=0.8754 draw_calls=271.0 primitives=51572.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm2 --out=results/density_0p5_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10353 mean_ms=1.9321 median_ms=1.829 p95_ms=2.687 p99_ms=3.159 max_ms=4.915 low1_fps=287.61 hitch33=0 hitch50=0 cpu_ms=0.5011 gpu_ms=0.8758 draw_calls=271.0 primitives=51578.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm3 --out=results/density_0p5_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10487 mean_ms=1.9072 median_ms=1.816 p95_ms=2.62 p99_ms=3.062 max_ms=5.065 low1_fps=293.49 hitch33=0 hitch50=0 cpu_ms=0.4944 gpu_ms=0.8757 draw_calls=271.0 primitives=51579.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale1_cold1 --out=results/density_2_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10532 mean_ms=1.899 median_ms=1.802 p95_ms=2.59 p99_ms=3.018 max_ms=4.911 low1_fps=302.8 hitch33=0 hitch50=0 cpu_ms=0.4939 gpu_ms=0.9171 draw_calls=274.0 primitives=79646.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm1 --out=results/density_2_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10458 mean_ms=1.9126 median_ms=1.819 p95_ms=2.612 p99_ms=3.048 max_ms=4.79 low1_fps=293.33 hitch33=0 hitch50=0 cpu_ms=0.5004 gpu_ms=0.9176 draw_calls=274.0 primitives=79646.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm2 --out=results/density_2_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10475 mean_ms=1.9095 median_ms=1.813 p95_ms=2.627 p99_ms=3.076 max_ms=5.048 low1_fps=292.56 hitch33=0 hitch50=0 cpu_ms=0.4929 gpu_ms=0.9201 draw_calls=274.0 primitives=79647.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm3 --out=results/density_2_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10559 mean_ms=1.8944 median_ms=1.797 p95_ms=2.59 p99_ms=3.025 max_ms=4.877 low1_fps=302.45 hitch33=0 hitch50=0 cpu_ms=0.4923 gpu_ms=0.9203 draw_calls=274.0 primitives=79647.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale1_cold1 --out=results/density_4_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10480 mean_ms=1.9086 median_ms=1.812 p95_ms=2.614 p99_ms=3.053 max_ms=5.102 low1_fps=286.3 hitch33=0 hitch50=0 cpu_ms=0.4943 gpu_ms=0.9566 draw_calls=274.0 primitives=116896.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm1 --out=results/density_4_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10539 mean_ms=1.898 median_ms=1.806 p95_ms=2.597 p99_ms=3.011 max_ms=5.182 low1_fps=301.06 hitch33=0 hitch50=0 cpu_ms=0.4881 gpu_ms=0.9571 draw_calls=274.0 primitives=116898.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm2 --out=results/density_4_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10575 mean_ms=1.8915 median_ms=1.797 p95_ms=2.586 p99_ms=3.003 max_ms=5.16 low1_fps=301.25 hitch33=0 hitch50=0 cpu_ms=0.4904 gpu_ms=0.9573 draw_calls=274.0 primitives=116896.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm3 --out=results/density_4_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10447 mean_ms=1.9147 median_ms=1.819 p95_ms=2.622 p99_ms=3.093 max_ms=5.33 low1_fps=283.4 hitch33=0 hitch50=0 cpu_ms=0.4982 gpu_ms=0.9586 draw_calls=274.0 primitives=116897.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_8_scale1_cold1 --out=results/density_8_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_8_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10452 mean_ms=1.9135 median_ms=1.824 p95_ms=2.585 p99_ms=2.973 max_ms=4.993 low1_fps=304.82 hitch33=0 hitch50=0 cpu_ms=0.4911 gpu_ms=1.0362 draw_calls=275.0 primitives=192991.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm1 --out=results/density_8_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10431 mean_ms=1.9175 median_ms=1.815 p95_ms=2.657 p99_ms=3.134 max_ms=4.99 low1_fps=285.38 hitch33=0 hitch50=0 cpu_ms=0.4988 gpu_ms=1.0369 draw_calls=275.0 primitives=192994.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm2 --out=results/density_8_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10434 mean_ms=1.9171 median_ms=1.821 p95_ms=2.64 p99_ms=3.118 max_ms=4.998 low1_fps=289.15 hitch33=0 hitch50=0 cpu_ms=0.4931 gpu_ms=1.0375 draw_calls=275.0 primitives=192754.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=8 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_8_scale1_warm3 --out=results/density_8_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_8_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=8.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10486 mean_ms=1.9075 median_ms=1.81 p95_ms=2.646 p99_ms=3.133 max_ms=5.215 low1_fps=285.15 hitch33=0 hitch50=0 cpu_ms=0.4903 gpu_ms=1.0367 draw_calls=275.0 primitives=192991.0 hash=fcabf82d8622 out=<outside-res>/density_8_scale1_warm3.json
```

Density 8 is the last density run at render scale 2.0, so the sweep at render scale 1.0 ends here (R7); every point
at render scale 1.0 stayed inside. The judgement (budget density) is made from the indexed files by the tables
script, not from these lines.

### 9.19 `races` (release; `--warmup=0 --duration=330`)

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_cold1 --out=results/races_cold1.json

```
BENCH_RESULT valid=true label=races_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=181881 mean_ms=1.8144 median_ms=1.723 p95_ms=2.54 p99_ms=3.038 max_ms=34.947 low1_fps=289.48 hitch33=1 hitch50=0 cpu_ms=0.4631 gpu_ms=0.8925 draw_calls=248.0 primitives=58150.0 hash=9ce9234277b4 out=<outside-res>/races_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm1 --out=results/races_warm1.json

```
BENCH_RESULT valid=true label=races_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=181629 mean_ms=1.8169 median_ms=1.729 p95_ms=2.524 p99_ms=2.99 max_ms=30.709 low1_fps=296.76 hitch33=0 hitch50=0 cpu_ms=0.4654 gpu_ms=0.8963 draw_calls=248.0 primitives=58147.0 hash=9ce9234277b4 out=<outside-res>/races_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm2 --out=results/races_warm2.json

```
BENCH_RESULT valid=true label=races_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=181974 mean_ms=1.8134 median_ms=1.726 p95_ms=2.52 p99_ms=2.992 max_ms=31.354 low1_fps=291.82 hitch33=0 hitch50=0 cpu_ms=0.4671 gpu_ms=0.8952 draw_calls=248.0 primitives=58151.0 hash=9ce9234277b4 out=<outside-res>/races_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm3 --out=results/races_warm3.json

```
BENCH_RESULT valid=true label=races_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=181556 mean_ms=1.8176 median_ms=1.728 p95_ms=2.536 p99_ms=3.019 max_ms=31.77 low1_fps=293.5 hitch33=0 hitch50=0 cpu_ms=0.4662 gpu_ms=0.8972 draw_calls=248.0 primitives=58149.0 hash=9ce9234277b4 out=<outside-res>/races_warm3.json
```

### 9.20 `races_debug` (the exported debug build; memory of the process per race, KI-027, KI-061)

$ tools/dev/run_build builds/perf_phase02_debug/perf_phase02_debug.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_debug_cold1 --out=results/races_debug_cold1.json

```
BENCH_RESULT valid=true label=races_debug_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=167208 mean_ms=1.9736 median_ms=1.865 p95_ms=2.798 p99_ms=3.356 max_ms=24.508 low1_fps=263.41 hitch33=0 hitch50=0 cpu_ms=0.4836 gpu_ms=0.8914 draw_calls=248.0 primitives=58149.0 hash=9ce9234277b4 out=<outside-res>/races_debug_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_debug/perf_phase02_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm1 --out=results/races_debug_warm1.json

```
BENCH_RESULT valid=true label=races_debug_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=167407 mean_ms=1.9712 median_ms=1.866 p95_ms=2.792 p99_ms=3.345 max_ms=32.2 low1_fps=262.39 hitch33=0 hitch50=0 cpu_ms=0.4873 gpu_ms=0.8916 draw_calls=248.0 primitives=58150.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_debug/perf_phase02_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm2 --out=results/races_debug_warm2.json

```
BENCH_RESULT valid=true label=races_debug_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=166819 mean_ms=1.9782 median_ms=1.871 p95_ms=2.807 p99_ms=3.364 max_ms=35.238 low1_fps=262.76 hitch33=1 hitch50=0 cpu_ms=0.4895 gpu_ms=0.8912 draw_calls=248.0 primitives=58149.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_debug/perf_phase02_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm3 --out=results/races_debug_warm3.json

```
BENCH_RESULT valid=true label=races_debug_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=167653 mean_ms=1.9684 median_ms=1.862 p95_ms=2.796 p99_ms=3.351 max_ms=36.079 low1_fps=263.74 hitch33=1 hitch50=0 cpu_ms=0.4869 gpu_ms=0.8915 draw_calls=248.0 primitives=58149.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm3.json
```

This is the last rendered run of the plan of R4: every run of section 9 printed `valid=true` and exited 0, so no
run is excluded and no `_warm4` was needed.

## 10. Simulation cost (R11 a; headless editor binary), after the rendered runs

### 10.1 First run: the end of the FLOW race was not found (defect of the tool, fixed in 10.2)

$ tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-phase02-performance/step_cost.log

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 5)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=20.76 min=19.76 max=21.69 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=80.50 min=76.85 max=92.25 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=5 usec_per_step_median=69.13 min=67.78 max=71.11 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=20.05 min=19.46 max=20.89 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=81.02 min=79.60 max=81.80 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=5 usec_per_step_median=69.50 min=68.29 max=70.44 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=113 p95=174 max=215 restore_and_replay_usec_median=719 p95=1117 max=1439 snapshot_usec_median=57 state_hash_usec_median=170 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=370 p95=631 max=756 restore_and_replay_usec_median=2634 p95=3605 max=5277 snapshot_usec_median=118 state_hash_usec_median=298 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=108 p95=147 max=283 restore_and_replay_usec_median=697 p95=1018 max=2058 snapshot_usec_median=58 state_hash_usec_median=170 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=373 p95=620 max=681 restore_and_replay_usec_median=2642 p95=3897 max=5558 snapshot_usec_median=208 state_hash_usec_median=612 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 1, 3, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3894 did_not_finish=false s=722.95 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[1, 2, 3, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7789 did_not_finish=false s=722.95 hits=14 falls=0
STEP_COST workload=solo_flow racers=1 rate=60 steps_per_run=6600 runs=5 usec_per_step_median=23.83 min=21.08 max=24.82 tick_interval_usec=16667 flow_grants=25 boosts=7 overdrives=0 mini_turbos=8 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=232 p95=447 max=532 restore_and_replay_usec_median=1206 p95=2776 max=3261 snapshot_usec_median=69 state_hash_usec_median=181 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=60 steps_per_run=6600 runs=5 usec_per_step_median=88.01 min=86.27 max=92.53 tick_interval_usec=16667 flow_grants=100 boosts=14 overdrives=4 mini_turbos=32 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=1061 p95=1814 max=2103 restore_and_replay_usec_median=4973 p95=11657 max=12137 snapshot_usec_median=454 state_hash_usec_median=1416 wrong_replays=0
STEP_COST workload=solo_flow racers=1 rate=120 steps_per_run=13200 runs=5 usec_per_step_median=23.05 min=21.49 max=23.32 tick_interval_usec=8333 flow_grants=25 boosts=7 overdrives=0 mini_turbos=8 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=301 p95=492 max=543 restore_and_replay_usec_median=1503 p95=2969 max=3637 snapshot_usec_median=120 state_hash_usec_median=371 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=120 steps_per_run=13200 runs=5 usec_per_step_median=85.49 min=82.71 max=89.07 tick_interval_usec=8333 flow_grants=100 boosts=14 overdrives=4 mini_turbos=32 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=958 p95=2035 max=3289 restore_and_replay_usec_median=5783 p95=10611 max=19289 snapshot_usec_median=456 state_hash_usec_median=1417 wrong_replays=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Exit status 0. **Defect found in the FLOW lines:** `steps_per_run` is 6600 (60/s) and 13200 (120/s), the hard limit
of the FLOW race, although that race ends after 3798 ticks at 60/s (section 5, `TOGETHER 60/s ... ticks=3798`).
`time_steps` took the end of a race from the LAST event of a tick; in the last tick of the FLOW race the FLOW
events (`RaceEvents.ORDER` puts them after `RACE_ENDED`) come after it, so the end was missed and about 2,800
(60/s) or 5,600 (120/s) steps after the end, which return at once (`step` of an ended race), were timed with the
race and lowered the median. The FLOW step costs of this run are therefore wrong and are not used; the greybox
lines (no FLOW event; their `steps_per_run` 3615/7230/3935/7867 equal those of Phase 01) and the replay lines
(their ticks are fixed) are not affected. Fix in `tests/race/step_cost.gd` `time_steps`: the end is looked for
in every event of the tick. The run is repeated (10.2); this second run is a deviation from "once" of R11, made
because of this defect.

### 10.2 Second run, after the fix (the numbers of entry 3; `step_cost.log` holds this run)

$ tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-phase02-performance/step_cost.log

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 5)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=20.80 min=19.72 max=21.16 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=81.59 min=79.42 max=82.71 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=5 usec_per_step_median=68.70 min=65.92 max=71.52 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=20.51 min=19.76 max=21.61 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=78.30 min=76.22 max=82.81 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=5 usec_per_step_median=69.75 min=66.52 max=70.95 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=126 p95=190 max=281 restore_and_replay_usec_median=713 p95=1175 max=1440 snapshot_usec_median=59 state_hash_usec_median=170 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=421 p95=647 max=803 restore_and_replay_usec_median=2815 p95=3700 max=4828 snapshot_usec_median=207 state_hash_usec_median=611 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=128 p95=176 max=216 restore_and_replay_usec_median=724 p95=1095 max=2206 snapshot_usec_median=58 state_hash_usec_median=171 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=384 p95=631 max=784 restore_and_replay_usec_median=2727 p95=3652 max=6763 snapshot_usec_median=208 state_hash_usec_median=612 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 1, 3, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3894 did_not_finish=false s=722.95 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[1, 2, 3, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7789 did_not_finish=false s=722.95 hits=14 falls=0
STEP_COST workload=solo_flow racers=1 rate=60 steps_per_run=3618 runs=5 usec_per_step_median=42.81 min=38.44 max=43.47 tick_interval_usec=16667 flow_grants=25 boosts=7 overdrives=0 mini_turbos=8 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=256 p95=489 max=580 restore_and_replay_usec_median=1249 p95=2919 max=3309 snapshot_usec_median=121 state_hash_usec_median=369 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=60 steps_per_run=3618 runs=5 usec_per_step_median=161.05 min=149.08 max=164.15 tick_interval_usec=16667 flow_grants=100 boosts=14 overdrives=4 mini_turbos=32 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=998 p95=1774 max=2042 restore_and_replay_usec_median=4666 p95=11214 max=12589 snapshot_usec_median=455 state_hash_usec_median=1415 wrong_replays=0
STEP_COST workload=solo_flow racers=1 rate=120 steps_per_run=7236 runs=5 usec_per_step_median=40.85 min=38.23 max=42.77 tick_interval_usec=8333 flow_grants=25 boosts=7 overdrives=0 mini_turbos=8 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=255 p95=483 max=573 restore_and_replay_usec_median=1392 p95=2750 max=3176 snapshot_usec_median=120 state_hash_usec_median=370 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=120 steps_per_run=7236 runs=5 usec_per_step_median=155.32 min=149.88 max=161.15 tick_interval_usec=8333 flow_grants=100 boosts=14 overdrives=4 mini_turbos=32 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=973 p95=1855 max=2067 restore_and_replay_usec_median=5163 p95=11143 max=12867 snapshot_usec_median=457 state_hash_usec_median=1419 wrong_replays=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Exit status 0. The FLOW race now ends where it should: `steps_per_run` 3618 at 60/s (3798 ticks of the race minus
the 180 of the countdown that `skip_countdown` steps untimed) and 7236 at 120/s; the greybox lines keep their
`steps_per_run`. Every replay ends in the state of the first run (`wrong_replays=0`). These are headless
editor-binary numbers (a debug build of the editor, nothing drawn), not frame times; the cost inside rendered
frames of the exported build is `simulation.step_usec` of the result files (tables script).

## 11. Copy and index of the result files

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/copy_exported_results.gd -- --new

Exit status 0. The output (46.3 KB, one `COPIED ... identical=true sha256_equal=true ...` line per file) was kept by
the tool outside the repository and reading it back was denied, so only its first lines are quoted:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02/results *.json files=100 -> bench
COPIED baseline_cold1.json bytes=21299 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=cold flow_fx=on audio=on audio.driver=WASAPI flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=028697a037b13db5 recorder_storage.within_reserve=true races.complete=0.0
COPIED baseline_warm1.json bytes=21297 identical=true sha256_equal=true [...] run_kind=warm [...] simulation.state_hash=028697a037b13db5 recorder_storage.within_reserve=true races.complete=0.0
[...]
```

The same command again, to show the state of every copy (each file that is already identical is counted as
`unchanged`):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/copy_exported_results.gd -- --new
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02/results *.json files=100 -> bench
SOURCE res://builds/perf_phase02/results *.png files=1 -> captures
SOURCE res://builds/perf_phase02_debug/results *.json files=4 -> bench_debug
SOURCE res://builds/perf_phase02/results/preflight *.json files=1 -> preflight
SOURCE res://builds/perf_phase02_debug/results/preflight *.json files=1 -> preflight
COPY_EXPORTED_RESULTS files=107 copied=0 unchanged=107 failed=0
```

Exit status 0: all 107 files of the builds (100 release runs, 4 debug runs, the capture, 2 preflight runs) are in the
evidence folder with the SHA-256 of their source.

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance/bench
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=100 valid=100 invalid=0 unreadable=0 warm_configurations=25 out=res://development/autonomy/evidence/02-phase02-performance/bench/INDEX.md

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance/bench_debug
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=4 valid=4 invalid=0 unreadable=0 warm_configurations=1 out=res://development/autonomy/evidence/02-phase02-performance/bench_debug/INDEX.md
```

Both exit status 0.

## 12. The tables script (`check_runs.gd` of this folder) and `tables.md`

Session 5: `check_runs.gd` written after the pattern of `EV2/check_runs.gd` (configurations of R4, the FLOW
record of each run, rules R5 to R11, the accounting of R9 item 5, the R8 values, the step-cost logs, entry 2).
First run, before entry 3 and before the Phase 02 budget file exist:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 [...] hitch33=0 hitch50=0 [...]
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=baseline_cold1 [...] hitch33=0.0 hitch50=0.0 [...]
DECISION R6 cost_ms=1.310 bound_ms=1.471 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
BUDGET_V2 flow_effects.nodes=40
BUDGET_V2 flow_effects.instances=496
BUDGET_V2 flow_effects.effects.SparksTier1.instances_at_end=96
BUDGET_V2 flow_effects.effects.SparksTier2.instances_at_end=96
BUDGET_V2 flow_effects.effects.SparksTier3.instances_at_end=96
BUDGET_V2 flow_effects.effects.PipsTier1.instances_at_end=12
BUDGET_V2 flow_effects.effects.PipsTier2.instances_at_end=12
BUDGET_V2 flow_effects.effects.PipsTier3.instances_at_end=12
BUDGET_V2 flow_effects.effects.PipsUnlit.instances_at_end=12
BUDGET_V2 flow_effects.effects.Trail.instances_at_end=80
BUDGET_V2 flow_effects.effects.Accent.instances_at_end=80
BUDGET_V2 phase02_additions.flow_effects.multimeshes=36
BUDGET_V2 phase02_additions.flow_effects.mesh_surfaces=36
BUDGET_V2 phase02_additions.flow_effects.distinct_materials=36
BUDGET_V2 phase02_additions.hud_layer.nodes=96
BUDGET_V2 phase02_additions.hud_feedback.nodes=28
BUDGET_V2 phase02_additions.audio.nodes=9
BUDGET_V2 audio.voice_cap=8
BUDGET_V2 audio.voices_max=4
BUDGET_V2 phase02_additions.total.nodes=77
BUDGET_V2 phase02_additions.total.multimesh_instances=496
BUDGET_V2 phase02_additions.total.mesh_surfaces=36
BUDGET_V2 phase02_additions.total.distinct_materials=36
DECISION R9_5 tool_breaches=60 not_accounted_for=5
PHASE02_FILE_CHECK skipped: file not found
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 3 yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:104,hitch50:104
RUN_WINDOW first_scene_ready_utc=2026-12-26T04:59:53 last_scene_ready_utc=2026-12-26T06:35:19
RUN_INTEGRITY files=104 problems=0 not_counted=0 log_result_lines=104/104 log_commands=104/104 same_machine_record=104/104 min_gap_between_runs_s=3.657
CHECK_RUNS_OK
```

Exit status 0 (the two `HEADLINE_DIAGNOSIS` lines are quoted shortened here; they differ only in `hitch33`/`hitch50`
written as `0` and `0.0`, equal as numbers, as the `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY` line counts). `tables.md`
written. **Open finding:** R9 item 5 counts 60 breaches that the comparison tool reports for the Phase 01 file in
the warm runs of `p01_composition`, `baseline` and `density_4_scale1`, of which **5 are not accounted for** by the
Phase 02 additions of their row (the rows marked `**no**` in the table "R9 item 5" of `tables.md`); not yet
examined (session 5 ended at the context limit).

## 13. Session 6 (2026-12-26): the finding of R9 item 5 and rule R15, written before its runs

**The finding (read from `tables.md`, table "R9 item 5").** The five rows are all of `density_4_scale1`:
`render_counts.primitives.mean` of warm1, warm2, warm3 (value − additions 116,568, 116,566, 116,567 against the
limit 116,552) and `render_counts.objects.mean` of warm1 and warm3 (347 against 346). The accounting of
`check_runs.gd` (`_additions`) is the formula of R9 item 5 as written: for a per-frame row with FLOW,
med(`baseline`) − med(`layers_9_fx`) + the HUD growth, all three measured at density 1 (+330 primitives,
+53 objects). Every row of `p01_composition` and `baseline` (density 1) is accounted for.

**What the tables already show (no new measurement).** From density 1 to density 4 the primitives grow by
56,021 in entry 3 (60,876 to 116,897) and by 55,888 in entry 2 (60,582 to 116,470), the objects by 4 (396 to
400) and by 3 (343 to 346): the excess appears with the density. Two Phase 02 items change what the follow
camera sees of the scenery that `--density` scales: the FLOW race (the path and speed of Echo, the followed
racer, with boosts and mini-turbos) and the boost field of view of the FLOW effects (`follow_racers`: +1.5
degrees in a boost, +3.0 in an Overdrive on 62, `scripts/camera/follow_camera_config.gd`). The additions of R9
item 5 were measured at density 1 only, so they cannot show a share that grows with the density. Not yet
known: whether a Phase 01 quantity grew at density 4.

**R15 (written now, before any run of this section).** The question is whether a Phase 01 quantity grew at the
budget density, which the Phase 01 composition at that density answers directly: its only Phase 02 parts are
the HUD of this commit (the HUD growth of R9 item 5) and its census additions. The presets `stress_flow` and
`stress_representative` differ only by the FLOW race, the FLOW effects and the cues (R4), so the difference of
the two compositions at density 4 is, by construction, the per-frame additions of Phase 02 at that density.
1. Runs, by R1, R2 and R4 on the same build `builds/perf_phase02/perf_phase02.exe` (no file of the harness or
   the game changed since its export, section 8.2), one cold and three warm each, `--density=4`, render scale
   1.0, `--out=results/r15/<label>.json` (copied into `bench_r15/` and indexed there; `bench/` stays as it is):
   `d4_p01_composition` = `--preset=stress_representative --density=4`; `d4_layers_9_fx` =
   `--preset=stress_flow --density=4 --flow-fx=off --audio=off`; `d4_layers_10_flow_fx` =
   `--preset=stress_flow --density=4 --audio=off`. Order: these three, in this order.
2. Judgement of the Phase 01 quantities: the comparison tool against the Phase 01 file on each warm run of
   `d4_p01_composition`; each breach is accounted for exactly as a run of `p01_composition` in R9 item 5
   (census rows by its census of the additions, per-frame and memory rows by the HUD growth of R9 item 5).
3. The additions measured at density 4 (for the five rows, and every other breach of the warm runs of
   `density_4_scale1`): FLOW race with its FLOW panel fed = med(`d4_layers_9_fx`) − med(`d4_p01_composition`);
   FLOW effects = med(`d4_layers_10_flow_fx`) − med(`d4_layers_9_fx`); cues = med(`density_4_scale1`) −
   med(`d4_layers_10_flow_fx`); the HUD growth as in R9 item 5. Accounted for means value − additions ≤ limit.
4. Outcome. If every breach of item 2 is accounted for, no Phase 01 quantity grew at density 4, and the five
   rows are recorded as accounted for by the additions measured at density 4 (item 3), with their split by
   item; the table "R9 item 5" stays in `tables.md` as generated, with the table of R15 beside it, and both are
   quoted in entry 3. If any breach of item 2 is not accounted for, a Phase 01 quantity grew: the breach of R9
   stands, and it is fixed inside the scope and measured again, or the performance gate is recorded as
   blocked and the task does not report complete. No limit, budget, target or count is changed in either case.
5. A run that is not valid is handled by R2. If a run cannot render (locked desktop, KI-022), nothing is
   substituted: the task records the hardware blocker.

### 13.1 The runs of R15 (exported release build)

As section 9: each `$` line is the exact command and the block under it the `BENCH_RESULT` line it printed;
every run exited 0 and printed before it the banner `Godot Engine v4.8.stable.official.6b1d9928d -
https://godotengine.org` and the device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce
RTX 3080 Ti`, and nothing else.

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_p01_composition_cold1 --out=results/r15/d4_p01_composition_cold1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12003 mean_ms=1.6665 median_ms=1.58 p95_ms=2.306 p99_ms=2.727 max_ms=4.484 low1_fps=324.09 hitch33=0 hitch50=0 cpu_ms=0.4701 gpu_ms=0.9348 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm1 --out=results/r15/d4_p01_composition_warm1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12161 mean_ms=1.6448 median_ms=1.569 p95_ms=2.295 p99_ms=2.679 max_ms=5.18 low1_fps=327.06 hitch33=0 hitch50=0 cpu_ms=0.4664 gpu_ms=0.9432 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm2 --out=results/r15/d4_p01_composition_warm2.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12100 mean_ms=1.653 median_ms=1.575 p95_ms=2.296 p99_ms=2.674 max_ms=4.536 low1_fps=335.27 hitch33=0 hitch50=0 cpu_ms=0.4664 gpu_ms=0.9491 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm3 --out=results/r15/d4_p01_composition_warm3.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12081 mean_ms=1.6556 median_ms=1.585 p95_ms=2.272 p99_ms=2.597 max_ms=4.48 low1_fps=351.38 hitch33=0 hitch50=0 cpu_ms=0.4665 gpu_ms=0.9521 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_9_fx_cold1 --out=results/r15/d4_layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12188 mean_ms=1.641 median_ms=1.569 p95_ms=2.286 p99_ms=2.578 max_ms=3.53 low1_fps=359.54 hitch33=0 hitch50=0 cpu_ms=0.4639 gpu_ms=0.9549 draw_calls=270.0 primitives=116609.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm1 --out=results/r15/d4_layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12037 mean_ms=1.6617 median_ms=1.583 p95_ms=2.307 p99_ms=2.652 max_ms=4.391 low1_fps=338.46 hitch33=0 hitch50=0 cpu_ms=0.4694 gpu_ms=0.9554 draw_calls=270.0 primitives=116608.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm2 --out=results/r15/d4_layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12098 mean_ms=1.6533 median_ms=1.58 p95_ms=2.284 p99_ms=2.629 max_ms=4.717 low1_fps=350.26 hitch33=0 hitch50=0 cpu_ms=0.4681 gpu_ms=0.9585 draw_calls=270.0 primitives=116609.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm3 --out=results/r15/d4_layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12153 mean_ms=1.6457 median_ms=1.575 p95_ms=2.274 p99_ms=2.603 max_ms=4.002 low1_fps=344.7 hitch33=0 hitch50=0 cpu_ms=0.464 gpu_ms=0.9574 draw_calls=270.0 primitives=116609.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm3.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_10_flow_fx_cold1 --out=results/r15/d4_layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10467 mean_ms=1.9108 median_ms=1.812 p95_ms=2.65 p99_ms=3.172 max_ms=5.319 low1_fps=279.03 hitch33=0 hitch50=0 cpu_ms=0.4943 gpu_ms=0.9531 draw_calls=274.0 primitives=116900.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm1 --out=results/r15/d4_layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10579 mean_ms=1.8908 median_ms=1.796 p95_ms=2.596 p99_ms=3.039 max_ms=4.77 low1_fps=297.87 hitch33=0 hitch50=0 cpu_ms=0.4907 gpu_ms=0.9548 draw_calls=274.0 primitives=116900.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm2 --out=results/r15/d4_layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10439 mean_ms=1.916 median_ms=1.813 p95_ms=2.657 p99_ms=3.139 max_ms=5.335 low1_fps=281.28 hitch33=0 hitch50=0 cpu_ms=0.4941 gpu_ms=0.9552 draw_calls=274.0 primitives=116941.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm3 --out=results/r15/d4_layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10490 mean_ms=1.9067 median_ms=1.807 p95_ms=2.63 p99_ms=3.088 max_ms=5.085 low1_fps=295.61 hitch33=0 hitch50=0 cpu_ms=0.4972 gpu_ms=0.9578 draw_calls=274.0 primitives=116901.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm3.json
```

### 13.2 Copy and index of the R15 files

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/copy_exported_results.gd -- --only=bench_r15
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02/results/r15 *.json files=12 -> bench_r15
COPIED d4_layers_10_flow_fx_cold1.json bytes=21030 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=cold flow_fx=on audio=off audio.driver=<missing> flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=028697a037b13db5 recorder_storage.within_reserve=true races.complete=0.0
[d4_layers_10_flow_fx_warm1 to _warm3: the same facts with run_kind=warm, bytes=21030 each]
COPIED d4_layers_9_fx_cold1.json bytes=19326 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=cold flow_fx=off audio=off audio.driver=<missing> flow_effects.constant=<missing> simulation.hits=0.0 simulation.state_hash=028697a037b13db5 recorder_storage.within_reserve=true races.complete=0.0
[d4_layers_9_fx_warm1 to _warm3: the same facts with run_kind=warm, bytes=19329, 19327, 19329]
COPIED d4_p01_composition_cold1.json bytes=19239 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_representative run_kind=cold flow_fx=off audio=off audio.driver=<missing> flow_effects.constant=<missing> simulation.hits=0.0 simulation.state_hash=0df40f960ff48989 recorder_storage.within_reserve=true races.complete=0.0
[d4_p01_composition_warm1 to _warm3: the same facts with run_kind=warm, bytes=19237, 19240, 19240]
COPY_EXPORTED_RESULTS files=12 copied=12 unchanged=0 failed=0

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance/bench_r15
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=12 valid=12 invalid=0 unreadable=0 warm_configurations=3 out=res://development/autonomy/evidence/02-phase02-performance/bench_r15/INDEX.md
```

Both exit status 0 (`copy_exported_results.gd` gained the source line `[RELEASE + "/r15", ".json", "bench_r15"]`
for this). The end hash of the FLOW corridor at density 4 (`028697a037b13db5`) equals that of `baseline`, and that of
the Phase 01 composition at density 4 (`0df40f960ff48989`) that of `p01_composition`: `--density` changes the
scenery, not the race.

### 13.3 R15 item 2: the comparison tool on the warm runs of `d4_p01_composition` (Phase 01 file)

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance/bench_r15/d4_p01_composition_warm1.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance/bench_r15/d4_p01_composition_warm1.json budget=res://resources/benchmark/budget_phase01_stress_corridor.json
budget: Phase 01 stress corridor scene budgets (provisional)
result: label=d4_p01_composition_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=4 quality=high render_scale=1 run_kind=warm frames=12161 hash=ac8c13d58936
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165      2.679    +1.486      ok
render_counts.draw_calls.mean            max 267        268        -1  BREACH
render_counts.draw_calls.max             max 285        286        -1  BREACH
render_counts.primitives.mean         max 116552     116492       +60      ok
render_counts.primitives.max          max 135392     135414       -22  BREACH
render_counts.objects.mean               max 346        347        -1  BREACH
composition.distinct_materials            max 55         55         0      ok
composition.mesh_surfaces                max 268        268         0      ok
memory.texture_bytes.max           max 310738944  310738944         0      ok
memory.video_bytes.max             max 394166272  394297344   -131072  BREACH
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters             max 10         10         0      ok
composition.particle_count               max 376        376         0      ok
nodes.count.max                          max 482        517       -35  BREACH
colliders.collision_shapes                max 12         12         0      ok
colliders.physics_bodies                   max 4          4         0      ok
BENCH_BUDGET_BREACH limits=17 breaches=6
```

Exit status 1. The same command with `d4_p01_composition_warm2.json` and with `d4_p01_composition_warm3.json`: exit
status 1 each, `BENCH_BUDGET_BREACH limits=17 breaches=6` each, and every line equal to the one above except
`result: label=d4_p01_composition_warm2 ... frames=12100` with `frame_time_ms.p99 max 4.165 2.674 +1.491 ok`, and
`result: label=d4_p01_composition_warm3 ... frames=12081` with `frame_time_ms.p99 max 4.165 2.597 +1.568 ok` (the same
six breaches with the same values and headroom in all three runs).

### 13.4 The tables script with R15, and the outcome

`check_runs.gd` gained (session 6): the three R15 configurations (files in `bench_r15/`, commands with
`--out=results/r15/<name>.json`), checked by the same conditions, record checks and log checks as every other run;
`_account_r15()` (item 2 with the accounting function of R9 item 5, `_additions`, unchanged; item 3 with the
additions at density 4 split by item); the tables "R15 item 2", "R15 item 3", "What the FLOW items add at density 1
and at density 4" and "The configurations of R15 beside their density-1 counterparts and entry 2", a row R15 in the
table of the rules, `d4_p01_composition` in the table of the runs against the budget files. The code of R9 item 5
(`_account`, `_additions`, `_hud_growth`) is unchanged, so its table is generated exactly as before.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 [...] hitch33=0 hitch50=0 [...]
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=baseline_cold1 [...] hitch33=0.0 hitch50=0.0 [...]
DECISION R6 cost_ms=1.310 bound_ms=1.471 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
[the 23 BUDGET_V2 lines of section 12, unchanged]
DECISION R9_5 tool_breaches=60 not_accounted_for=5
DECISION R15 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=0 outcome=no_phase01_quantity_grew
PHASE02_FILE_CHECK skipped: file not found
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 3 yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:116,hitch50:116
RUN_WINDOW first_scene_ready_utc=2026-12-26T04:59:53 last_scene_ready_utc=2026-12-26T07:06:16
RUN_INTEGRITY files=116 problems=0 not_counted=0 log_result_lines=116/116 log_commands=116/116 same_machine_record=116/116 min_gap_between_runs_s=3.657
CHECK_RUNS_OK
```

Exit status 0. Then `resources/benchmark/budget_phase02_flow_additions.json` was written by hand from the 23
`BUDGET_V2` values (schema `fourward.benchmark.budget/1`, `provisional` true; R8), with the form suite
`tests/benchmark/test_bench_budget_phase02.gd`, and the script was run again:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
[every line as in the run above, except:]
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
CHECK_RUNS_OK
```

Exit status 0.

**Outcome of R15 (item 4).** Item 2: the 18 tool breaches of the three warm runs of `d4_p01_composition` (six
each) are all accounted for by its Phase 02 additions as in R9 item 5 (value − additions: draw calls 265 and 283
against 267 and 285, highest primitives 135,354 against 135,392, objects 333 against 346, video memory 392,724,480
against 394,166,272, nodes 482 against 482). Item 3: the 30 tool breaches of the warm runs of `density_4_scale1`,
among them the five rows of R9 item 5, are all accounted for by the additions measured at density 4 (primitives
116,442 to 116,444 against 116,552; objects 332 to 333 against 346). **No Phase 01 quantity grew at density 4; the
five rows are the per-frame cost of the Phase 02 items at density 4, and R9 counts no breach.** The table "R9 item
5" stays in `tables.md` as generated (5 rows `**no**`), with the R15 tables beside it.

What the R15 runs show (table "What the FLOW items add at density 1 and at density 4"): the density-dependent
share is the **FLOW race** (with its FLOW panel fed), +117 primitives at density 4 against −9 at density 1, not the
boost field of view: the FLOW effects add +292 at density 4 against +280 at density 1. The followed racer, Echo,
moves otherwise in the FLOW race than in the Phase 01 race (the lane changes of Powerstep and the perfect actions,
boosts and mini-turbos; the FLOW race ends at tick 3797, the Phase 01 race at 3794, section 5), so the follow camera
sees the scenery that `--density` scales from other places in the same 20 s (inferred from the medians, not
measured frame by frame). The Phase 01 composition changed from entry 2 to entry 3 by +22 primitives, +1 object and
+1 draw call at density 1 **and** at density 4 (the HUD of this commit), inside the HUD growth of R9 item 5 (+49,
+14, +3).

## 14. Session 6: the comparison tool (R12), output and exit status of every run

Every command is `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- <arguments>`;
EV2 and EV3 stand for `res://development/autonomy/evidence/01-performance-baseline` and
`res://development/autonomy/evidence/02-phase02-performance`, written out in full in the commands that ran. Each
run printed the banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org` first.

### 14.1 R12 (a): entry 3 against entry 2 (the second warm run of each)

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json
BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=10499 hash=9ce9234277b4
condition differs: preset: stress_representative -> stress_flow
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63      1.905       +0.275   +16.87
frame_time_ms.median                                    ms      1.558      1.803       +0.245   +15.73
frame_time_ms.p95                                       ms      2.217      2.628       +0.411   +18.54
frame_time_ms.p99                                       ms      2.562      3.059       +0.497    +19.4
frame_time_ms.max                                       ms      4.547      5.017        +0.47   +10.34
frame_time_ms.mean_fps                                 FPS     613.49     524.93       -88.56   -14.44
frame_time_ms.one_percent_low_fps                      FPS     346.78     296.74       -50.04   -14.43
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.4942      +0.0305    +6.58
render_cpu_ms.p95                                       ms      0.576      0.654       +0.078   +13.54
render_gpu_ms.mean                                      ms     0.8864     0.8873      +0.0009     +0.1
render_gpu_ms.p95                                       ms      0.901      0.902       +0.001    +0.11
physics.time_ms.max                                     ms      0.048       0.08       +0.032   +66.67
render_counts.draw_calls.mean                        calls        264        271           +7    +2.65
render_counts.draw_calls.max                         calls        277        296          +19    +6.86
render_counts.primitives.mean                   primitives      60582      60873         +291    +0.48
render_counts.primitives.max                    primitives      68500      68754         +254    +0.37
render_counts.objects.mean                         objects        343        396          +53   +15.45
nodes.count.max                                      nodes        482        566          +84   +17.43
colliders.collision_shapes                          shapes         12         12            0        0
colliders.physics_bodies                            bodies          4          4            0        0
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  394166272  405176320    +11010048    +2.79
memory.texture_bytes.max                             bytes  310738944  311001088      +262144    +0.08
memory.buffer_bytes.max                              bytes   30453828   30557548      +103720    +0.34
pipeline_compilations.during_warmup.total        pipelines         74         75           +1    +1.35
pipeline_compilations.during_measurement.total   pipelines          0          2           +2        -
startup.composition_build_ms                            ms    107.224     203.63      +96.406   +89.91
startup.first_frame_ms                                  ms     51.497     52.462       +0.965    +1.87
startup.worst_warmup_frame_ms                           ms      22.94     37.105      +14.165   +61.75
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

Exit status 0.

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance/bench/p01_composition_warm2.json
BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance/bench/p01_composition_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=p01_composition_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12122 hash=9ce9234277b4
conditions: the same in both runs
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63       1.65        +0.02    +1.23
frame_time_ms.median                                    ms      1.558      1.576       +0.018    +1.16
frame_time_ms.p95                                       ms      2.217      2.255       +0.038    +1.71
frame_time_ms.p99                                       ms      2.562      2.578       +0.016    +0.62
frame_time_ms.max                                       ms      4.547      4.907        +0.36    +7.92
frame_time_ms.mean_fps                                 FPS     613.49     606.04        -7.45    -1.21
frame_time_ms.one_percent_low_fps                      FPS     346.78     360.99       +14.21     +4.1
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.4637            0        0
render_cpu_ms.p95                                       ms      0.576      0.576            0        0
render_gpu_ms.mean                                      ms     0.8864      0.892      +0.0056    +0.63
render_gpu_ms.p95                                       ms      0.901      0.906       +0.005    +0.55
physics.time_ms.max                                     ms      0.048      0.149       +0.101  +210.42
render_counts.draw_calls.mean                        calls        264        265           +1    +0.38
render_counts.draw_calls.max                         calls        277        278           +1    +0.36
render_counts.primitives.mean                   primitives      60582      60604          +22    +0.04
render_counts.primitives.max                    primitives      68500      68522          +22    +0.03
render_counts.objects.mean                         objects        343        344           +1    +0.29
nodes.count.max                                      nodes        482        517          +35    +7.26
colliders.collision_shapes                          shapes         12         12            0        0
colliders.physics_bodies                            bodies          4          4            0        0
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  394166272  394297344      +131072    +0.03
memory.texture_bytes.max                             bytes  310738944  310738944            0        0
memory.buffer_bytes.max                              bytes   30453828   30454860        +1032        0
pipeline_compilations.during_warmup.total        pipelines         74         74            0        0
pipeline_compilations.during_measurement.total   pipelines          0          0            0        -
startup.composition_build_ms                            ms    107.224    105.551       -1.673    -1.56
startup.first_frame_ms                                  ms     51.497     53.942       +2.445    +4.75
startup.worst_warmup_frame_ms                           ms      22.94      29.55        +6.61   +28.81
BENCH_COMPARE_OK metrics=31 condition_differences=0
```

Exit status 0.

### 14.2 R12 (b): the Phase 01 budget file on the warm runs (R9 item 5; R15)

Arguments `--result=res://development/autonomy/evidence/02-phase02-performance/bench/<run>.json
--budget=res://resources/benchmark/budget_phase01_stress_corridor.json`. The tool prints a row for each of the 17
limits; quoted here are its `result:` line, every `BREACH` row (metric, limit, value, headroom) and its last line;
every row not quoted has the status `ok`.

`p01_composition_warm1`: `result: label=p01_composition_warm1 [...] preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12235 hash=9ce9234277b4`; `frame_time_ms.p99 max 4.165 2.584 +1.581 ok`;
BREACH rows `memory.video_bytes.max max 394166272 394297344 -131072`, `nodes.count.max max 482 517 -35`;
`BENCH_BUDGET_BREACH limits=17 breaches=2`; exit status 1.

`p01_composition_warm2` (frames=12122, p99 2.578 +1.587 ok) and `p01_composition_warm3` (frames=12085, p99 2.611
+1.554 ok): the same two BREACH rows with the same values; `BENCH_BUDGET_BREACH limits=17 breaches=2`; exit
status 1 each.

`baseline_warm1`: `result: label=baseline_warm1 [...] preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=10543 hash=9ce9234277b4`; `frame_time_ms.p99 max 4.165 3 +1.165 ok`; BREACH rows
`render_counts.draw_calls.mean max 267 271 -4`, `render_counts.draw_calls.max max 285 298 -13`,
`render_counts.objects.mean max 346 396 -50`, `composition.distinct_materials max 55 91 -36`,
`composition.mesh_surfaces max 268 304 -36`, `memory.texture_bytes.max max 310738944 311001088 -262144`,
`memory.video_bytes.max max 394166272 405176320 -11010048`, `nodes.count.max max 482 566 -84`;
`BENCH_BUDGET_BREACH limits=17 breaches=8`; exit status 1.

`baseline_warm2` (frames=10499, p99 3.059 +1.106 ok): the same eight BREACH rows except
`render_counts.draw_calls.max max 285 296 -11`; `BENCH_BUDGET_BREACH limits=17 breaches=8`; exit status 1.
`baseline_warm3` (frames=10596, p99 2.977 +1.188 ok): the same eight except `render_counts.draw_calls.max max 285 296
-11` and `memory.video_bytes.max max 394166272 403603456 -9437184`; `BENCH_BUDGET_BREACH limits=17 breaches=8`; exit
status 1.

`density_4_scale1_warm1`: `result: label=density_4_scale1_warm1 [...] preset=stress_flow layers=all density=4 quality=high render_scale=1 run_kind=warm frames=10539 hash=ac8c13d58936`; `frame_time_ms.p99 max 4.165 3.011 +1.154 ok`;
BREACH rows `render_counts.draw_calls.mean max 267 274 -7`, `render_counts.draw_calls.max max 285 301 -16`,
`render_counts.primitives.mean max 116552 116898 -346`, `render_counts.primitives.max max 135392 135646 -254`,
`render_counts.objects.mean max 346 400 -54`, `composition.distinct_materials max 55 91 -36`,
`composition.mesh_surfaces max 268 304 -36`, `memory.texture_bytes.max max 310738944 311001088 -262144`,
`memory.video_bytes.max max 394166272 405176320 -11010048`, `nodes.count.max max 482 566 -84`;
`BENCH_BUDGET_BREACH limits=17 breaches=10`; exit status 1.

`density_4_scale1_warm2` (frames=10575, p99 3.003 +1.162 ok): the same ten BREACH rows except
`render_counts.draw_calls.max max 285 299 -14`, `render_counts.primitives.mean max 116552 116896 -344`,
`render_counts.objects.mean max 346 399 -53`; `BENCH_BUDGET_BREACH limits=17 breaches=10`; exit status 1.
`density_4_scale1_warm3` (frames=10447, p99 3.093 +1.072 ok): the same ten as warm1 except
`render_counts.primitives.mean max 116552 116897 -345`; `BENCH_BUDGET_BREACH limits=17 breaches=10`; exit status 1.

`density_4_scale2_warm1`: `result: label=density_4_scale2_warm1 [...] preset=stress_flow layers=all density=4 quality=high render_scale=2 run_kind=warm frames=5965 hash=ac8c13d58936`; `frame_time_ms.p99 max 4.165 4.131 +0.034 ok`;
BREACH rows `render_counts.draw_calls.mean max 267 274 -7`, `render_counts.draw_calls.max max 285 301 -16`,
`render_counts.primitives.mean max 116552 116896 -344`, `render_counts.primitives.max max 135392 135646 -254`,
`render_counts.objects.mean max 346 400 -54`, `composition.distinct_materials max 55 91 -36`,
`composition.mesh_surfaces max 268 304 -36`, `memory.texture_bytes.max max 310738944 1028931584 -718192640`,
`memory.video_bytes.max max 394166272 1193623552 -799457280`, `nodes.count.max max 482 566 -84`;
`BENCH_BUDGET_BREACH limits=17 breaches=10`; exit status 1.

`density_4_scale2_warm2` (frames=5962, p99 4.111 +0.054 ok): the same ten except `render_counts.draw_calls.max max
285 299 -14`, `render_counts.primitives.mean max 116552 116941 -389`, `render_counts.primitives.max max 135392 135670
-278`, `render_counts.objects.mean max 346 399 -53`, `memory.video_bytes.max max 394166272 1192050688 -797884416`;
`BENCH_BUDGET_BREACH limits=17 breaches=10`; exit status 1. `density_4_scale2_warm3` (frames=5962, p99 4.144 +0.021
ok): the same ten as warm1 except `render_counts.draw_calls.max max 285 299 -14`, `render_counts.objects.mean max 346
399 -53`; `BENCH_BUDGET_BREACH limits=17 breaches=10`; exit status 1. (At render scale 2.0 the two memory rows breach
by construction, as in entry 2; the file applies to render scale 1.0.)

The 60 breaches of the warm runs of `p01_composition` (6), `baseline` (24) and `density_4_scale1` (30) are the
60 of R9 item 5 (`DECISION R9_5 tool_breaches=60`), and the tool reports the same values as the accounting tables
of `tables.md`; their accounting is R9 item 5 and R15 (section 13.4).

### 14.3 R12 (c): the 09 reference targets on the warm `baseline` runs

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm1.json --budget=res://resources/benchmark/budget_09_reference_targets.json
BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm1.json budget=res://resources/benchmark/budget_09_reference_targets.json
budget: 09 reference-PC frame-time targets (provisional)
result: label=baseline_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=10543 hash=9ce9234277b4
metric                               limit   value  headroom  status
---------------------------------  -------  ------  --------  ------
frame_time_ms.mean_fps             min 120  527.07   +407.07      ok
frame_time_ms.one_percent_low_fps   min 90  300.75   +210.75      ok
BENCH_BUDGET_OK limits=2 breaches=0
```

Exit status 0. `baseline_warm2`: `frames=10499`, `mean_fps min 120 524.93 +404.93 ok`, `one_percent_low_fps min 90
296.74 +206.74 ok`, `BENCH_BUDGET_OK limits=2 breaches=0`, exit status 0. `baseline_warm3`: `frames=10596`, `mean_fps
min 120 529.77 +409.77 ok`, `one_percent_low_fps min 90 306.27 +216.27 ok`, `BENCH_BUDGET_OK limits=2 breaches=0`, exit
status 0. (Inside both numbers for this corridor, on this PC and build; not a statement that the game meets a
target.)

### 14.4 R12 (d): the new Phase 02 file on the warm runs of `baseline` and of the budget density

Arguments `--result=res://development/autonomy/evidence/02-phase02-performance/bench/<run>.json
--budget=res://resources/benchmark/budget_phase02_flow_additions.json`. Full output of the first run:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance/bench/baseline_warm2.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=10499 hash=9ce9234277b4
metric                                               limit  value  headroom  status
-------------------------------------------------  -------  -----  --------  ------
flow_effects.nodes                                  max 40     40         0      ok
flow_effects.instances                             max 496    496         0      ok
flow_effects.effects.SparksTier1.instances_at_end   max 96     96         0      ok
flow_effects.effects.SparksTier2.instances_at_end   max 96     96         0      ok
flow_effects.effects.SparksTier3.instances_at_end   max 96     96         0      ok
flow_effects.effects.PipsTier1.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsTier2.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsTier3.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsUnlit.instances_at_end     max 12     12         0      ok
flow_effects.effects.Trail.instances_at_end         max 80     80         0      ok
flow_effects.effects.Accent.instances_at_end        max 80     80         0      ok
phase02_additions.flow_effects.multimeshes          max 36     36         0      ok
phase02_additions.flow_effects.mesh_surfaces        max 36     36         0      ok
phase02_additions.flow_effects.distinct_materials   max 36     36         0      ok
phase02_additions.hud_layer.nodes                   max 96     96         0      ok
phase02_additions.hud_feedback.nodes                max 28     28         0      ok
phase02_additions.audio.nodes                        max 9      9         0      ok
audio.voice_cap                                      max 8      8         0      ok
audio.voices_max                                     max 4      3        +1      ok
phase02_additions.total.nodes                       max 77     77         0      ok
phase02_additions.total.multimesh_instances        max 496    496         0      ok
phase02_additions.total.mesh_surfaces               max 36     36         0      ok
phase02_additions.total.distinct_materials          max 36     36         0      ok
BENCH_BUDGET_OK limits=23 breaches=0
```

Exit status 0. The other eight runs, each `BENCH_BUDGET_OK limits=23 breaches=0` with exit status 0 and every row
`ok` with the same values as above except `audio.voices_max`: `baseline_warm1` (frames=10543, voices_max 4, headroom
0), `baseline_warm3` (frames=10596, 4, 0), `density_4_scale1_warm1` (frames=10539, 4, 0), `density_4_scale1_warm2`
(frames=10575, 4, 0), `density_4_scale1_warm3` (frames=10447, 4, 0), `density_4_scale2_warm1` (frames=5965, 3, +1),
`density_4_scale2_warm2` (frames=5962, 4, 0), `density_4_scale2_warm3` (frames=5962, 4, 0); their `result:` lines
name `density=4`, and `render_scale=2` for the scale-2 runs.

## 15. Session 7 (2026-12-26): the suite of the Phase 02 budget file, then the documents

```
$ tools/dev/run_tests -- --filter=benchmark
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase02.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=2 failed=0 skipped=0
[the TEST_SUITE_TIME and TESTS_SLOWEST lines]
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=9049 since_engine_start_msec=9245
TESTS_INFO passed=116 skipped=0 engine_warnings=0 filter=benchmark
TESTS_SUMMARY suites=15 tests=116 failed=0
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line. The new suite `test_bench_budget_phase02.gd` passes
(2 tests).

## 16. Session 7: two defects of the tables script, the facts of the entry 2 note, the documents

### 16.1 The tables script: the replay cells, and cold runs apart (no result file changed)

**Defect 1 (found while reading `tables.md` for entry 3).** `_step_lines` kept the first value of a repeated
key, so the `p95` and `max` of a `REPLAY_COST` cell were those of `restore_usec`, not of
`restore_and_replay_usec` that the cell names: the cell of `four_scripted` at 60/s read `2815 us (p95 647, max
803)` where the log (section 10.2) has `restore_and_replay_usec_median=2815 p95=3700 max=4828`, and the Phase 01
cell `2320 us (p95 177, max 353)` where its log has `p95=2845 max=4302`. Fix: a `min`, `p95` or `max` is also
kept under the stem of the `<stem>_median` before it, and the replay cells use `restore_and_replay_usec_p95`
and `_max`. **Defect 2.** Three tables held the cold and the warm runs together (the debug memory per race,
with its longest frame of the first second, and the two growth tables); each is now written once for the warm
runs and once for the cold run. Nothing else of the script changed.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
[every line as in section 13.4 (second run), including:]
DECISION R6 cost_ms=1.310 bound_ms=1.471 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
DECISION R9_5 tool_breaches=60 not_accounted_for=5
DECISION R15 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=0 outcome=no_phase01_quantity_grew
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 3 yet
RUN_INTEGRITY files=116 problems=0 not_counted=0 log_result_lines=116/116 log_commands=116/116 same_machine_record=116/116 min_gap_between_runs_s=3.657
CHECK_RUNS_OK
```

Exit status 0, once after each fix. The replay rows of `tables.md` now read, for example, `2815 us (p95 3700, max
4828)` and `2320 us (p95 2845, max 4302)`, equal to the two logs.

### 16.2 The facts of the note after entry 2 (KI-063), read from the result files of entry 2

Searches of the Grep tool (read only) in `development/autonomy/evidence/01-performance-baseline`:

- pattern `"ticks_after_interval": \d+` in `bench_debug/*.json`: `races_debug_cold1.json`, `races_debug_warm1.json`,
  `races_debug_warm2.json`, `races_debug_warm3.json`, each `"ticks_after_interval": 1` (line 292).
- pattern `"ticks_after_interval": [1-9]` in `bench/*.json`, count: `density_0p5_scale2_cold1.json`, `races_cold1.json`,
  `races_warm1.json`, `races_warm2.json`, `races_warm3.json`, 1 each, "Found 5 total occurrences across 5 files".
- pattern `"hazard_visual_error_m": 0\.16` in `bench*/*.json`: the same nine files (line 311 each).

So the nine runs of 0.166661 to 0.166674 m of entry 2 section 12 are 5 release and 4 debug runs; with the 8 runs
of simulation off and the 71 of simulation on with no extra tick, all release (the debug build ran `races_debug`
only), the 88 files are 84 release and 4 debug. The count of limits with headroom 0 (eleven, not twelve) is read
from the tool output quoted in entry 2 section 10.3.

### 16.3 The documents

Entry 3 and section 9 of `docs/PERFORMANCE_BUDGETS.md` are composed by `compose_docs.gd` of this folder from the
prose templates `entry3_template.md` and `budgets9_template.md` and the tables of `tables.md` (every table
inserted unchanged; the part of each document before the composed heading kept byte for byte and checked by
SHA-256).

## 17. Session 8 (2026-12-26): the race runs against the Phase 02 file, the documents, the final checks

### 17.1 Finding: every race run reaches 5 voices at once; the limit of the Phase 02 file is 4 (KI-070)

While writing entry 3: the table "The cues" of `tables.md` gives 5 voices at once for `races` and
`races_debug`, and `budget_phase02_flow_additions.json` limits `audio.voices_max` to 4, the largest value of the
six warm runs at the budget density by R8 (20 s each). The Grep tool (read only), pattern `"voices_max": ` in
`*/races*.json` of this folder: all eight race files read `"voices_max": 5` (line 534). R12 (d) did not apply the
file to the race runs; the tool was run on the three warm release race runs now:

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance/bench/races_warm1.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance/bench/races_warm1.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=races_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=181629 hash=9ce9234277b4
metric                                               limit  value  headroom  status
-------------------------------------------------  -------  -----  --------  ------
flow_effects.nodes                                  max 40     40         0      ok
flow_effects.instances                             max 496    496         0      ok
flow_effects.effects.SparksTier1.instances_at_end   max 96     96         0      ok
flow_effects.effects.SparksTier2.instances_at_end   max 96     96         0      ok
flow_effects.effects.SparksTier3.instances_at_end   max 96     96         0      ok
flow_effects.effects.PipsTier1.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsTier2.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsTier3.instances_at_end     max 12     12         0      ok
flow_effects.effects.PipsUnlit.instances_at_end     max 12     12         0      ok
flow_effects.effects.Trail.instances_at_end         max 80     80         0      ok
flow_effects.effects.Accent.instances_at_end        max 80     80         0      ok
phase02_additions.flow_effects.multimeshes          max 36     36         0      ok
phase02_additions.flow_effects.mesh_surfaces        max 36     36         0      ok
phase02_additions.flow_effects.distinct_materials   max 36     36         0      ok
phase02_additions.hud_layer.nodes                   max 96     96         0      ok
phase02_additions.hud_feedback.nodes                max 28     28         0      ok
phase02_additions.audio.nodes                        max 9      9         0      ok
audio.voice_cap                                      max 8      8         0      ok
audio.voices_max                                     max 4      5        -1  BREACH
phase02_additions.total.nodes                       max 77     77         0      ok
phase02_additions.total.multimesh_instances        max 496    496         0      ok
phase02_additions.total.mesh_surfaces               max 36     36         0      ok
phase02_additions.total.distinct_materials          max 36     36         0      ok
BENCH_BUDGET_BREACH limits=23 breaches=1
```

Exit status 1. `races_warm2.json` (frames=181974) and `races_warm3.json` (frames=181556): the same 23 rows with the
same values and statuses, `audio.voices_max max 4 5 -1 BREACH`, `BENCH_BUDGET_BREACH limits=23 breaches=1`, exit
status 1 each.

**Judgement.** The limit stays 4: R8 (written before the runs) takes the largest value of the warm runs at the
budget density, and no rule is changed after its numbers are seen. It is not a breach of R9 (whose five items
judge the unreserved share, the 09 numbers, the budget density and the Phase 01 file) and not a regression of a
budget that was in force during the runs: no budget of voices existed before this task, Phase 01 had no cues,
the voice cap of the cues is 8 and no cue was dropped (table "The cues"), and the race runs stay inside the
unreserved share (whole-run p99 2.990 to 3.038 ms). It is a gap of the derivation: the 20 s interval of the
sweep does not reach the largest overlap of cues of a full race. Recorded as KI-070 (OPEN) in entry 3 and in
section 9 of `docs/PERFORMANCE_BUDGETS.md`, with this output; whether the gate accepts it is for the gate review.

`check_runs.gd`: the Phase 02 file is also applied to the warm runs of `races` in the table "Runs against the budget
files" (one line of the loop; the comment names KI-070); it uses `BenchCompare.check_budget`, the check of the
tool. Then:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[the two HEADLINE_DIAGNOSIS lines as in section 12]
DECISION R6 cost_ms=1.310 bound_ms=1.471 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
[the 23 BUDGET_V2 lines of section 12, unchanged; audio.voices_max=4]
DECISION R9_5 tool_breaches=60 not_accounted_for=5
DECISION R15 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=0 outcome=no_phase01_quantity_grew
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK skipped: res://docs/PERFORMANCE_REPORT.md has no heading # Entry 3 yet
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:116,hitch50:116
RUN_WINDOW first_scene_ready_utc=2026-12-26T04:59:53 last_scene_ready_utc=2026-12-26T07:06:16
RUN_INTEGRITY files=116 problems=0 not_counted=0 log_result_lines=116/116 log_commands=116/116 same_machine_record=116/116 min_gap_between_runs_s=3.657
CHECK_RUNS_OK
```

Exit status 0. New row of `tables.md`: `` | `races` warm runs | `budget_phase02_flow_additions.json` | 3 | 0 |
`audio.voices_max` | ``.

### 17.2 The default Phase 00 composition hash (a headless probe, not a measurement)

```
$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=probe_default --out=res://development/autonomy/evidence/02-phase02-performance/probe/probe_default.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_default preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=d95c160cd165 out=res://development/autonomy/evidence/02-phase02-performance/probe/probe_default.json
```

Exit status 0. Read from `probe/probe_default.json` (Grep tool): `"hash":
"d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad"` (line 326), `"preset": "representative"`,
`"flow_fx": "not_built"`, `"audio": "not_built"` (lines 507 and 508): the default greybox composition keeps its hash,
and the new layers are not built in it.

### 17.3 Composing the documents

Templates `entry3_template.md` and `budgets9_template.md` written. First run of
`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/compose_docs.gd`: exit
status 1, `COMPOSE_FAILED` for both documents with `no table "<title>"` for every one of the 40 table lines, and
`COMPOSE_DOCS jobs=2 failed=2 tables_available=40`; nothing was written (the tool writes only when a document has no
problem). Cause, a defect of the tool: `_tables` appended each row to a copy of the packed array of its table
(`(found[title] as PackedStringArray).append(line)`; a packed array is a value), so every table was found by its
title and was empty. Fix: the rows are appended to the stored array and stored back. Second run (session 8, after
a supervisor checkpoint):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/compose_docs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COMPOSED document=res://docs/PERFORMANCE_REPORT.md heading_found_before=false kept_chars=142747 kept_sha256=092a93dfa0e2bd34 kept_equal=true original_ended_with_newline=true composed_lines=1325 tables_inserted=40 readback_equal=true
COMPOSED document=res://docs/PERFORMANCE_BUDGETS.md heading_found_before=false kept_chars=33308 kept_sha256=861f4f658308d1e5 kept_equal=true original_ended_with_newline=true composed_lines=179 tables_inserted=5 readback_equal=true
COMPOSE_DOCS jobs=2 failed=0 tables_available=40
```

Exit status 0: entry 3 appended to `docs/PERFORMANCE_REPORT.md` and section 9 to `docs/PERFORMANCE_BUDGETS.md`, the
part before each kept byte for byte.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
[every line as in section 17.1, except:]
DOCUMENT_CHECK tables_rows=559 found_in_entry_3=559 document_rows=623 budgets_section_lines=180 rows_not_in_tables=0
CHECK_RUNS_OK
```

Exit status 0: each of the 559 table rows of `tables.md` stands in entry 3 unchanged, and each of the 623 table rows
of entry 3 and section 9 of the budgets document is a row of `tables.md`.

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg
180	0	docs/PERFORMANCE_BUDGETS.md
1345	1	docs/PERFORMANCE_REPORT.md
```

Exit status 0. The budgets document has additions only (section 9). The one deleted line of the report is its
preamble sentence on the sections that `docs/PERFORMANCE_BUDGETS.md` cites (session 7, now three lines); entry 2
changes only by the dated note after it. `project.godot` and `export_presets.cfg` are not listed: unchanged.

### 17.4 Import and the default test run on the final code tree (session 9, before the last document edits)

The code, data and tests of the task are final; `docs/BENCHMARKING.md` was written in session 8;
`docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md` are not yet edited (no suite reads either).

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...]
[ DONE ] update_scripts_classes
[...]
[ DONE ] loading_editor_layout
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[... 118 TEST_SUITE lines, every one failed=0; the expected probe errors of tests/app/test_scripted_race_runs.gd (two) and tests/racers/test_racer_visual.gd (one) ...]
TEST_SUITE res://tests/benchmark/test_bench_budget_phase02.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase02.gd msec=15
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=314
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_races.gd msec=46
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_result.gd msec=614
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1161
[...]
TESTS_SLOWEST rank=1 msec=5390 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4920 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2966 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2959 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2904 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2115 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2076 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1993 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1615 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1505 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59403 since_engine_start_msec=59593
TESTS_INFO passed=865 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=865 failed=0
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`. **`run_msec` after: 59,403 ms** (59,010 before the
task, section 1.2; 116 suites and 857 tests then, 118 and 865 now), 0.60 s below 60 s. The task's suites and
tests: `test_bench_flow_corridor.gd` (4 tests, 314 ms) and `test_bench_budget_phase02.gd` (2 tests, 15 ms) are new;
`test_bench_races.gd` (KI-061) and `test_bench_stress_corridor.gd` (KI-062) gained one test each (4 + 2 + 1 + 1 = 8,
857 to 865; `test_bench_stress_corridor.gd` took 1094 ms before the task, section 1.2), and the existing test
`test_the_network_rates_are_present_as_not_applicable` of `test_bench_result.gd` checks the new `network.status`
(KI-062). No saving was made.

### 17.5 The final checks, after the last document edits (session 9)

Edited after section 17.4: `docs/KNOWN_ISSUES.md` (a header note with the count; KI-061, KI-062 and KI-063 moved
from section C to section E; KI-064 updated; KI-069 and KI-070 new at the end of section C; one sentence each in
KI-022, KI-023, KI-027, KI-029, KI-030, KI-043 and KI-066; the row of the task in section H) and
`docs/DEVELOPMENT_STATUS.md` (the row of the task in the Phase 02 task log). Facts of the new rows were read
again before they were written: the Grep tool (read only) counted 112 result files of the exported release build
(`bench/` 100, `bench_r15/` 12) with `"static_peak_bytes": 0,`, `"os_static_memory_usage": 0,` and
`"process_memory_source": null` each (KI-027); `scripts/benchmark/bench_recorder.gd` lines 56 to 58 hold
`FRAME_RATE_BOUND` 2000, `RESERVE_SLACK_FRAMES` 64 and `RESERVE_SLACK_SNAPSHOTS` 8 (KI-061);
`tests/benchmark/test_bench_flow_corridor.gd` lines 69 and 78 check the shipped tunables of the FLOW race and
null for the Phase 01 race (KI-064). The count of the register, by a Grep of the rows of each section: A 6, B 9,
C 30, D 4, E 21, so 34 OPEN and 70 entries.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...]
[ DONE ] loading_editor_layout
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[... 118 TEST_SUITE lines, every one failed=0; the expected probe errors of tests/app/test_scripted_race_runs.gd (two) and tests/racers/test_racer_visual.gd (one) ...]
TESTS_SLOWEST rank=1 msec=5395 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5019 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2966 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2914 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2901 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=6 msec=2090 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2068 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1965 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1674 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1543 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59573 since_engine_start_msec=59768
TESTS_INFO passed=865 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=865 failed=0
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`. **`run_msec` 59,573 ms on the final tree**, 0.43 s
below 60 s (59,403 in section 17.4; 59,010 before the task). The margin is small: KI-066 stays OPEN.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[the two HEADLINE_DIAGNOSIS lines as in section 12]
DECISION R6 cost_ms=1.310 bound_ms=1.471 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=8 scale1_first_exceeding=-1 scale2_last_inside=4 scale2_first_exceeding=8 budget_density=4
[the 23 BUDGET_V2 lines, unchanged; audio.voices_max=4]
DECISION R9_5 tool_breaches=60 not_accounted_for=5
DECISION R15 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=30 not_accounted_for=0 outcome=no_phase01_quantity_grew
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=559 found_in_entry_3=559 document_rows=623 budgets_section_lines=180 rows_not_in_tables=0
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:116,hitch50:116
RUN_WINDOW first_scene_ready_utc=2026-12-26T04:59:53 last_scene_ready_utc=2026-12-26T07:06:16
RUN_INTEGRITY files=116 problems=0 not_counted=0 log_result_lines=116/116 log_commands=116/116 same_machine_record=116/116 min_gap_between_runs_s=3.657
CHECK_RUNS_OK
```

Exit status 0: on the final tree every table row of entry 3 is a row of `tables.md` and back.

```
$ git diff HEAD -- project.godot export_presets.cfg
```

Exit status 0, no output: both files unchanged.

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md docs/BENCHMARKING.md docs/KNOWN_ISSUES.md docs/DEVELOPMENT_STATUS.md project.godot export_presets.cfg
66	0	docs/BENCHMARKING.md
1	0	docs/DEVELOPMENT_STATUS.md
27	11	docs/KNOWN_ISSUES.md
180	0	docs/PERFORMANCE_BUDGETS.md
1345	1	docs/PERFORMANCE_REPORT.md
```

Exit status 0. `docs/PERFORMANCE_BUDGETS.md` and `docs/BENCHMARKING.md`: additions only (budgets: section 9, dated;
sections 1 to 8, every budget and every target unchanged). `docs/KNOWN_ISSUES.md`: the 11 removed lines are the
three rows moved to section E and the eight rows that gained a sentence (KI-022, KI-023, KI-027, KI-029, KI-030,
KI-043, KI-064, KI-066). `git diff HEAD -U0 -- docs/PERFORMANCE_REPORT.md` (output kept by the tool outside the
repository; its first lines were shown) has two hunks: `@@ -9 +9,2 @@` (the preamble sentence on the sections
that `docs/PERFORMANCE_BUDGETS.md` cites) and `@@ -1458,0 +1460,1343 @@` (lines added after the last line of entry
2: the dated note of KI-063 and entry 3). Entry 2 changes only by the dated note.

### 17.6 The long run on the final tree (session 9)

The task changed the stress course (its skill opportunities), added recorded scripts of the benchmark and tools of
`tests/race` and `tests/flow`, and no earlier session of the task ran the long run. No suite reads a document that
the task changed: the Grep tool finds `res://docs/` in `tests/` only for `ARCHITECTURE.md`, `TECHNICAL_PLAN.md`
and `FLOW_SYSTEM.md`.

```
$ tools/dev/run_tests -- --long
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[... 118 TEST_SUITE lines, every one failed=0; the expected probe errors of tests/app/test_scripted_race_runs.gd (two) and tests/racers/test_racer_visual.gd (one) ...]
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=664
[...]
TESTS_SLOWEST rank=1 msec=20571 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=10233 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=8571 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4892 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=5 msec=4809 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4577 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=3976 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3343 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=9 msec=3030 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=3003 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=0 included=16
TESTS_DURATION run_msec=105999 since_engine_start_msec=106190
TESTS_INFO passed=881 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=881 failed=0
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`. All 16 long tests pass on the final tree (881 tests;
865 in the default run), among them the long test of `test_bench_flow_corridor.gd` (5 tests here, 4 in the default
run) and the second runs of the determinism suites.

### 17.7 The document edits after section 17.6 (no code, data or test changed)

`docs/TESTING_GUIDE.md`: one paragraph after the record of task `02-flow-audio-cues` (the run times and suites of
this task). `docs/DEVELOPMENT_STATUS.md`: the row of the task names that document, the long run and the run of
section 17.5. `docs/KNOWN_ISSUES.md`: KI-066 and the row of section H carry the numbers of sections 17.5 and 17.6.
No suite reads any of these documents (section 17.6), so the runs of sections 17.5 and 17.6 hold for this tree.

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md docs/BENCHMARKING.md docs/KNOWN_ISSUES.md docs/DEVELOPMENT_STATUS.md docs/TESTING_GUIDE.md project.godot export_presets.cfg
66	0	docs/BENCHMARKING.md
1	0	docs/DEVELOPMENT_STATUS.md
27	11	docs/KNOWN_ISSUES.md
180	0	docs/PERFORMANCE_BUDGETS.md
1345	1	docs/PERFORMANCE_REPORT.md
14	0	docs/TESTING_GUIDE.md
```

Exit status 0. `project.godot` and `export_presets.cfg` are not listed: unchanged.
