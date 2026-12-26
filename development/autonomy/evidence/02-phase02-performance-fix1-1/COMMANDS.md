# COMMANDS: 02-phase02-performance-fix1-1 (repair of REV-02-PERF-1 to -5)

Every command of the repair with its real output (excerpts quoted exactly). Commands run from the repository
root. EV3 = `development/autonomy/evidence/02-phase02-performance` (the first campaign; its files stay as they
are); EVF = this folder. Review: `development/autonomy/reviews/REV-02-phase02-performance-1.json`.

## 1. Session 1 (2026-12-26): cause of REV-02-PERF-3, and the first code (no measured run)

Repository HEAD `0f4f098661e7` on `dev/fourward-autonomy`, with the uncommitted files of task
`02-phase02-performance`.

### 1.1 Why the FLOW effects never reached their caps (read from the code; no run)

- Sparks: `assets/effects/racer_effects.tres` has `spark_cap` 24, `spark_rate_hz` 60, `spark_seconds` 0.3 and
  `spark_idle_rate_hz` 12. A pool holds the sparks born in the last 0.3 s, at most 60 x 0.3 = 18 while a skid
  runs (`scripts/racers/racer_effects_model.gd` `_emit_sparks`, `_count`): the 18 of 24 per racer of every
  result file of EV3 is this bound, not a gap of the scripts. While a chain holds its charge without a skid,
  sparks come at 12 per second (3.6 alive).
- Accent: `trail_interval_seconds` 0.033 and `trail_seconds` 0.4 give at most 13 bands alive of `accent_cap` 20
  (the 13 per racer of EV3).
- Tiers: the tier of the sparks and of the lit pips is `powerstep.charge` (`racer_effects_model.gd` lines
  136-142; at least 1 in a skid). The charge counts the qualified transitions of a chain (`FlowEconomy.
  add_qualified_transition`, at most 3); a chain expires `powerstep_chain_gap_seconds` (1.8 s shipped) after its
  last qualified transition. The combo tier plays no part (correction for REV-02-PERF-4).
- Pips: `RacerEffects._draw_pips` lights as many pips as the charge, in the MultiMesh of that tier: `PipsTier1`
  can show 1 of its 3 instances per racer, `PipsTier2` 2, `PipsTier3` 3; `PipsUnlit` shows 3 at charge 0 in a skid.
- The course: the dodge opportunities of `resources/maps/stress_corridor_opportunities.tres` clear at 109.5,
  220.5, 260.5, 440.5, 560.5, 640.5, 780.5, 920.5 and 1000.5 m. The pilot (`tests/flow/skill_run_pilot.gd`
  `route`) chains a dodge only into the next planned step if that is a dodge whose clearance lies at most
  1.8 s x 18 m/s - 1 m = 31.4 m further: no pair qualifies, and a planned slide between two dodges ends a chain.
  So no chain of the recorded scripts reaches charge 2.
- The measured interval (5 s warm-up, 20 s measured) is race ticks 300 to 1500 at 60 per second, racing time 2 to
  22 s after the 3 s countdown: the dodges at 109.5, 220.5 and 260.5 m lie in it.
- `drawn_max_all_racers` (`scripts/benchmark/bench_stress_actors.gd` `_show_flow_effects`) is the largest sum over
  the four racers in one frame: an effect reaches its cap only when all four racers show it at once.

### 1.2 First code (additions; inactive until the FLOW race refers to it)

- New benchmark tunables: `resources/benchmark/stress_flow_config.tres` (the values of
  `resources/flow/flow_config.tres` with `powerstep_chain_gap_seconds` 11.0, so that the dodges of the course can
  chain) and `resources/benchmark/stress_racer_effects.tres` (the values of `assets/effects/racer_effects.tres`
  with `spark_rate_hz` 100, `spark_idle_rate_hz` 100 and `trail_interval_seconds` 0.016, so that every pool can
  fill to its cap; the caps 24, 6, 20 and 20 are the shipped ones). Values may still change before the export.
- `scripts/benchmark/bench_stress_race.gd`: `effects` (null: the shipped effects), `effects_config()`, its
  problems. `scripts/benchmark/bench_stress_actors.gd`: the FLOW effects take `effects_config()`; the record
  gains `flow_effects.config` and per effect `drawable_per_racer`, `drawable_all_racers`, `at_cap` and
  `measured_frames_at_cap_all_racers`.

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[...]
[ DONE ] first_scan_filesystem
[...] update_scripts_classes | BenchStressActors
[...] update_scripts_classes | BenchStressRace
[ DONE ] update_scripts_classes
[...]
[ DONE ] loading_editor_layout
```

Exit status 0; no line with `SCRIPT ERROR:` or `Parse Error:`.

### 1.3 The pilot mode and the recorder (code only; not run yet)

- `tests/flow/skill_run_pilot.gd` (additions; the defaults `CHAIN` and an empty `boost_plan` keep every G2 run
  as it was): `PowerstepUse.CHAIN_THROUGH` appended (a dodge chains into the next planned dodge within the chain
  gap; the planned slides between are marked `inside`, E stays down through them and lane changes stay allowed;
  `route`, `_next_dodge`, `_track_e`, `_transit`); `boost_plan` (the FLOW of each spend in order, the last
  repeating; `_boost`, `_spends`).
- `tests/benchmark/record_stress_flow_scripts.gd`: the benchmark FLOW tunables, `CHAIN_THROUGH` and the boost plan
  `[100, 0]` (an Overdrive first, then boosts) for all four racers; `check_effects` draws the FLOW effects of the
  race of four as the benchmark does (8 frames per tick, `RacerEffectsModel` with the benchmark effects) and
  prints per multimesh the largest sum of the four racers inside the measured interval (ticks 300 to 1500) and
  over the race, against what the racers can show at once; the tool fails if one misses it.

```
$ tools/dev/godot --headless --check-only -s res://tests/benchmark/record_stress_flow_scripts.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line (the recorder and the pilot it preloads parse).
The recorder has not been run: the scripts `resources/maps/stress_scripts/stress_flow_0..3.tres` and
`resources/benchmark/stress_flow_race.tres` are still those of the first campaign.

## 2. Session 2 (2026-12-26): the new FLOW scripts, the FLOW race, the tests (no measured run)

### 2.1 The scripts of the first campaign kept

`cp resources/maps/stress_scripts/stress_flow_0.tres ... development/autonomy/evidence/02-phase02-performance-fix1-1/first_campaign_scripts/`
was **denied** by the permission rules of the session. The four files were read and written unchanged into
`first_campaign_scripts/` of this folder (with a `README.md`), before the recorder rewrote them.

### 2.2 The recorder

```
$ tools/dev/godot --headless -s res://tests/benchmark/record_stress_flow_scripts.gd
```

Exit status 0. The whole output is in `record_stress_flow_scripts.log` of this folder; its last lines:

```
EFFECTS_CHECK effect=SparksTier1 drawable_all_racers=96 max_in_window=96 frames_at_cap_in_window=2996 max_in_race=96 verdict=at_cap
EFFECTS_CHECK effect=SparksTier2 drawable_all_racers=96 max_in_window=96 frames_at_cap_in_window=950 max_in_race=96 verdict=at_cap
EFFECTS_CHECK effect=SparksTier3 drawable_all_racers=96 max_in_window=96 frames_at_cap_in_window=3369 max_in_race=96 verdict=at_cap
EFFECTS_CHECK effect=PipsTier1 drawable_all_racers=4 max_in_window=4 frames_at_cap_in_window=2976 max_in_race=4 verdict=at_cap
EFFECTS_CHECK effect=PipsTier2 drawable_all_racers=8 max_in_window=8 frames_at_cap_in_window=1064 max_in_race=8 verdict=at_cap
EFFECTS_CHECK effect=PipsTier3 drawable_all_racers=12 max_in_window=12 frames_at_cap_in_window=3480 max_in_race=12 verdict=at_cap
EFFECTS_CHECK effect=PipsUnlit drawable_all_racers=12 max_in_window=12 frames_at_cap_in_window=128 max_in_race=12 verdict=at_cap
EFFECTS_CHECK effect=Trail drawable_all_racers=80 max_in_window=80 frames_at_cap_in_window=1975 max_in_race=80 verdict=at_cap
EFFECTS_CHECK effect=Accent drawable_all_racers=80 max_in_window=80 frames_at_cap_in_window=753 max_in_race=80 verdict=at_cap
EFFECTS_TIMELINE slot=0 first_tick_at_charge_1_2_3=[561, 933, 1066] boost_ticks=[1804, 2205, 2339, 3274] overdrive_ticks=[1070]
EFFECTS_TIMELINE slot=1 first_tick_at_charge_1_2_3=[561, 933, 1066] boost_ticks=[1804, 2205, 2339, 3274] overdrive_ticks=[1070]
EFFECTS_TIMELINE slot=2 first_tick_at_charge_1_2_3=[561, 933, 1066] boost_ticks=[1804, 2205, 2339, 3274] overdrive_ticks=[1070]
EFFECTS_TIMELINE slot=3 first_tick_at_charge_1_2_3=[561, 933, 1066] boost_ticks=[1804, 2205, 2339, 3274] overdrive_ticks=[1070]
EFFECTS_CHECK_SUMMARY frames_per_tick=8 window_ticks=300..1500 effects=9 at_cap=9 config=res://resources/benchmark/stress_racer_effects.tres flow=res://resources/benchmark/stress_flow_config.tres
RECORD_SUMMARY scripts=4 failed=0
```

What it shows (a headless model check, not a measurement): the Phase 01 race still moves as before on the course
with its opportunities (`PHASE01_CHECK ... verdict=same movement` at both rates); each new script finishes clean
alone and together at 60 and 120 ticks per second, twice, with the same end hash (`TOGETHER 60/s ...
end_hash=7ed1c014114a235f repeat_end_hash=7ed1c014114a235f ticks=3802`; 120/s `66eac293bf2ec681`, ticks 7603); per
racer and race 25 FLOW grants, 16 perfect actions, 9 qualified Powersteps, 1 mini-turbo, 4 boosts and 1
Overdrive. The four racers reach charge 1, 2 and 3 at race ticks 561, 933 and 1066 and start the Overdrive at
1070, all inside the measured interval of a 20 s run (ticks 300 to 1500); their boosts and the mini-turbo come
later in the race. Drawn as the benchmark draws them, all nine effects reach what the four racers can show at
once inside that interval.

### 2.3 The FLOW race and the tests

- `resources/benchmark/stress_flow_race.tres`: `flow` = `resources/benchmark/stress_flow_config.tres`, `effects` =
  `resources/benchmark/stress_racer_effects.tres` (new line); the four scripts are the same files, rewritten.
- `tests/benchmark/test_bench_flow_corridor.gd`: the FLOW race names the benchmark tunables and effects; the
  Phase 01 race keeps none; new test `test_the_benchmark_tunables_change_only_the_chain_gap_and_the_effect_clocks`
  (the benchmark files differ from `resources/flow/flow_config.tres` only by `powerstep_chain_gap_seconds` and from
  `assets/effects/racer_effects.tres` only by `spark_rate_hz`, `spark_idle_rate_hz` and `trail_interval_seconds`;
  every pool can fill its cap); the record test checks `flow_effects.config` and the drawable counts
  `[96, 96, 96, 4, 8, 12, 12, 80, 80]`.

```
$ tools/dev/import
```

Exit status 0; `update_scripts_classes | BenchStressRace`; no `SCRIPT ERROR:` or `Parse Error:` line.

```
$ tools/dev/run_tests -- --filter=tests/benchmark/test_bench_flow_corridor --long
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=6 failed=0 skipped=0
TESTS_LONG held_back=0 included=1
TESTS_DURATION run_msec=6961 since_engine_start_msec=7157
TESTS_SUMMARY suites=1 tests=6 failed=0
```

Exit status 0.

```
$ tools/dev/run_tests
[...]
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59660 since_engine_start_msec=59854
TESTS_INFO passed=865 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=866 failed=1
```

Exit status 1: the one failure was `tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns`
(nine lines over 100 columns in `scripts/benchmark/bench_stress_race.gd`, `tests/benchmark/record_stress_flow_scripts.gd`,
`tests/benchmark/test_bench_flow_corridor.gd` and `tests/flow/skill_run_pilot.gd`, all written by this repair).
The lines were wrapped (no code changed):

```
$ tools/dev/run_tests -- --filter=tests/hygiene
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=7 failed=0
```

Exit status 0.

### 2.4 The tools of the first campaign copied for the repair

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_first_campaign_tools.gd
COPIED res://development/autonomy/evidence/02-phase02-performance/check_runs.gd -> res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd bytes=94407 sha256=deb576130432f97f sha256_equal=true
COPIED res://development/autonomy/evidence/02-phase02-performance/compose_docs.gd -> res://development/autonomy/evidence/02-phase02-performance-fix1-1/compose_docs.gd bytes=4782 sha256=394b69e05a546dee sha256_equal=true
COPIED res://development/autonomy/evidence/02-phase02-performance/entry3_template.md -> res://development/autonomy/evidence/02-phase02-performance-fix1-1/entry3_template.md bytes=60409 sha256=0e6971f968497484 sha256_equal=true
COPIED res://development/autonomy/evidence/02-phase02-performance/budgets9_template.md -> res://development/autonomy/evidence/02-phase02-performance-fix1-1/budgets9_template.md bytes=8699 sha256=cc3a3c4e35eae95c sha256_equal=true
COPY_FIRST_CAMPAIGN_TOOLS files=4 failed=0
```

Exit status 0. The copies in this folder are adapted to the repair (section 3); the originals in EV3 stay as they
are, so the first campaign's `tables.md` can still be regenerated from them.

## 3. The rules of the repair campaign, written before its export and its first measured run

Written on 2026-12-26 in session 2 of this repair, after section 2 and before any build of this repair was
exported and before any run of it was measured. Rules R1 to R14 of `EV3/COMMANDS.md` section 7 apply unchanged
unless a rule below changes them; R15 (`EV3/COMMANDS.md` section 13) is replaced by R19. Nothing below changes a
target, a budget or a number of sections 1 to 8 of `docs/PERFORMANCE_BUDGETS.md`, a limit of the Phase 00 or
Phase 01 budget files, a count of the corridor, a preset or a metric definition.

**R16 The repair campaign.**
1. Why everything is measured again: the FLOW race changed (section 2), so every configuration that runs it
   measures something new; to keep one build and one set of conditions behind every number of entry 3 (R1), the
   whole plan of R4, the three configurations of R19 and `races_d<bd>` of R18 are measured on new builds. The 116
   result files of the first campaign stay in EV3 unchanged; entry 3 quotes them only as the superseded first
   campaign.
2. Builds: `builds/perf_phase02_fix/perf_phase02_fix.exe` (release) and
   `builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe` (debug, the labelled memory source of R10), exported
   from this tree after the last harness change and before the first measured run (`tools/dev/export` first; if it
   is denied, the engine command of A-042 as in EV3 section 8.2). No file of the harness, the game or their data
   changes after the export; if one must, both builds are exported again and every run is repeated.
3. Conditions, runs and validity: R1 and R2, with these builds.
4. Files: each run writes `--out=results/<label>.json` relative to its build (the capture
   `--capture=results/baseline.png`); `copy_exported_results.gd` of this folder copies them byte for byte into
   `bench/` (release), `bench_debug/` (debug), `preflight/` and `captures/` of this folder;
   `scripts/benchmark/tools/index_results.gd` indexes `bench/` and `bench_debug/`; `check_runs.gd` of this folder
   (adapted from EV3) checks every run and writes `tables.md` of this folder; `compose_docs.gd` of this folder
   composes entry 3 and section 9 of the budgets from templates of this folder.
5. Order: preflight (3 s on each build, no table); then the order of R4 (`baseline`, `p01_composition`, the ten
   layer configurations, `quality_medium`, `quality_low`, `res_720p`, `density_1_scale2`, the sweep at render
   scale 2.0, the sweep at render scale 1.0); then the three configurations of R19; then `races`, `races_d<bd>`
   (R18) and `races_debug`; then the step cost of R11 (a).

**R17 The FLOW effects at their caps (REV-02-PERF-3).** Every run with the FLOW effects on records per effect
`drawable_all_racers` (what the four racers can show at once: every instance made, except the lit pips of tier N,
of which a charge N lights N), `drawn_max_all_racers` (the largest sum over the four racers in one drawn frame of
the run) and `measured_frames_at_cap_all_racers` (the drawn frames of the measured interval in which that sum equals
`drawable_all_racers`). An effect is at its cap in a run when `drawn_max_all_racers` equals `drawable_all_racers`
and `measured_frames_at_cap_all_racers` is above 0. If one of the nine effects is not at its cap in one run with the
FLOW effects on, the stress of the campaign is not established: the cause is found and fixed inside the scope, both
builds are exported again and every run is repeated; no run of the failed campaign enters a table. The headless
check of section 2 is not a measurement.

**R18 The quantities that Phase 02 adds (R8, amended; REV-02-PERF-1).** R8 applies with one change: the warm runs
at the budget density are those of `density_<bd>_scale1`, `density_<bd>_scale2` and `races_d<bd>` (preset
`stress_flow`, `--density=<bd> --warmup=0 --duration=330`, render scale 1.0, one cold and three warm runs, on the
release build; `<bd>` is the budget density of R7, decided from the two sweeps before this configuration runs).
The budget of each quantity of R8 is the largest value of these nine warm runs, nothing interpolated or
extrapolated; section 9 of the budgets shows beside it the largest value of the six 20 s runs and that of the three
race runs. R12 (d) is widened: the new Phase 02 file on every warm run of `baseline`, `density_<bd>_scale1`,
`density_<bd>_scale2`, `races` and `races_d<bd>`. A BREACH line there is a breach of a budget in force.

**R19 The Phase 01 quantities at the judged density (R9 item 5 and R15, replaced; REV-02-PERF-2).** R9 item 5
judged the breaches of the Phase 01 file by `density_4_scale1` with Phase 02 additions measured at density 1, which
cannot show an addition that grows with the density (EV3 section 13). For this campaign R19 replaces R9 item 5, with
the method of R15:
1. Runs (R16 order): `d4_p01_composition` = `--preset=stress_representative --density=4`; `d4_layers_9_fx` =
   `--preset=stress_flow --density=4 --flow-fx=off --audio=off`; `d4_layers_10_flow_fx` = `--preset=stress_flow
   --density=4 --audio=off`; render scale 1.0, one cold and three warm runs each, release build of R16,
   `--out=results/<label>.json`.
2. The comparison tool with the Phase 01 file on every warm run of `p01_composition`, `baseline`,
   `density_4_scale1` and `d4_p01_composition`; its output and exit status are recorded unchanged.
3. Accounting of each BREACH line of item 2 (accounted for means value − additions ≤ limit): `p01_composition`
   and `d4_p01_composition` (the Phase 01 composition at density 1 and 4) as `p01_composition` in R9 item 5 (census
   rows by the census of the additions of the same result, per-frame and memory rows by the HUD growth of R9 item
   5); `baseline` as in R9 item 5 (its additions are measured at its own density 1); `density_4_scale1` by the
   additions measured at density 4: the FLOW race with its FLOW panel fed = med(`d4_layers_9_fx`) −
   med(`d4_p01_composition`), the FLOW effects = med(`d4_layers_10_flow_fx`) − med(`d4_layers_9_fx`), the cues =
   med(`density_4_scale1`) − med(`d4_layers_10_flow_fx`), plus the HUD growth of R9 item 5; census rows as in R9
   item 5.
4. Verdict: a Phase 01 quantity grew if one BREACH line of item 2 is not accounted for by item 3. Then it is fixed
   inside the scope and measured again by these rules, or the performance gate is recorded as blocked with its
   evidence, and the repair does not report complete. The table of R9 item 5 (the density-1 additions applied to
   `density_4_scale1` as well) is generated beside the table of R19 by an unchanged method, and both are quoted in
   entry 3; the verdict is that of R19.

**R20 The gate.** The performance regression gate of Phase 02 (G6) is recorded as passed, for the prototype
corridor on the reference PC and the exported release build only, if all of these hold: R17 in every run with the
FLOW effects on; no breach by R9 items 1 to 4; no Phase 01 quantity grew by R19; no BREACH line of the Phase 02
file in the runs of R18. Otherwise the gate is recorded as **blocked** with its evidence, and the repair reports
partial or blocked, not complete. No limit, budget, target or count of the corridor is changed to pass.

## 4. Session 2: the builds and the preflight

`builds/perf_phase02_fix/README.txt` and `builds/perf_phase02_fix_debug/README.txt` written first (folders of
their own, no `override.cfg`).

`tools/dev/export release "Windows Desktop" perf_phase02_fix` — **denied** by the permission rules of the session
(as in EV3 section 8.2). The engine command of A-042 was used (R16 item 2):

`tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02_fix/perf_phase02_fix.exe` —
exit 0; 88.6 KB of output kept by the tool outside the repository (reading it back was denied, so only its first
lines are quoted): the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem` `[ DONE ]`,
`update_scripts_classes | BenchStressRace`, `savepack | Started Packing (102 steps)`, `Storing File:
res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`,
`res://assets/characters/placeholder_racer.glb.import`, `...export-2f2108d7475dd9b458e0681e591cefed-racer_effects.res`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, `...-feedback_cues.res`,
`res://resources/benchmark/budget_09_reference_targets.json`.

`tools/dev/godot --headless --export-debug "Windows Desktop" builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe`
— exit 0; 88.2 KB kept outside the repository; the same first lines and then `budget_phase00_greybox_scene.json`,
`budget_phase01_stress_corridor.json`, `budget_phase02_flow_additions.json` (the budget files are packed as data,
but only the comparison tool of the editor binary reads them, `scripts/benchmark/tools/compare_results.gd`; no
benchmark run reads a budget file, so the Phase 02 file written after the runs, R18, changes no run).

Files (`ls -la`): `perf_phase02_fix.exe` 104,544,768 bytes, `perf_phase02_fix.pck` 2,485,252, `README.txt`;
`perf_phase02_fix_debug.exe` 98,569,728, `perf_phase02_fix_debug.console.exe` 193,225, `perf_phase02_fix_debug.pck`
2,485,252, `README.txt`. `git diff HEAD --stat -- project.godot export_presets.cfg` — exit 0, no output.

Preflight (not measurements; files in `preflight/`, no table):

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_release --out=results/preflight/preflight_release.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_release preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1439 mean_ms=2.0852 median_ms=1.738 p95_ms=3.133 p99_ms=5.105 max_ms=23.028 low1_fps=65.15 hitch33=0 hitch50=0 cpu_ms=0.5279 gpu_ms=0.9855 draw_calls=265.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_release.json
```

$ tools/dev/run_build builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_debug --out=results/preflight/preflight_debug.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
BENCH_RESULT valid=true label=preflight_debug preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1353 mean_ms=2.2185 median_ms=1.869 p95_ms=3.42 p99_ms=3.876 max_ms=45.356 low1_fps=59.91 hitch33=1 hitch50=0 cpu_ms=0.5495 gpu_ms=0.992 draw_calls=265.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_debug.json
```

`copy_exported_results.gd` of this folder (written now, after the pattern of EV3's, with `flow.tunables`,
`flow_effects.config` and the count of effects at their caps of R17 among the facts it prints):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=preflight
SOURCE res://builds/perf_phase02_fix/results/preflight *.json files=1 -> preflight
COPIED preflight_release.json bytes=22264 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm density=1.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=00ccb8d9a693900b recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=0/9
SOURCE res://builds/perf_phase02_fix_debug/results/preflight *.json files=1 -> preflight
COPIED preflight_debug.json bytes=22380 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm density=1.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=00ccb8d9a693900b recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=0/9
COPY_EXPORTED_RESULTS files=2 copied=2 unchanged=0 failed=0
```

Exit status 0. Both builds carry the benchmark tunables and effects and end the 3 s run with the same state hash;
no effect is at its cap after 3 s (the countdown lasts 3 s), as expected.

## 5. The measured runs (exported release build unless stated)

Each `$` line is the exact command; the block under it is the `BENCH_RESULT` line it printed. Every run below
exited 0 and printed, before that line, the banner `Godot Engine v4.8.stable.official.6b1d9928d -
https://godotengine.org` and the device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce
RTX 3080 Ti`, and nothing else, unless a deviation is stated at the run.

### 5.1 `baseline`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=baseline_cold1 --out=results/baseline_cold1.json

```
BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9338 mean_ms=2.1421 median_ms=2.07 p95_ms=2.942 p99_ms=3.477 max_ms=5.678 low1_fps=253.87 hitch33=0 hitch50=0 cpu_ms=0.5231 gpu_ms=0.8792 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
```

Copied at once to check R17 before the other runs (`copy_exported_results.gd -- --only=bench`, exit 0):
`COPIED baseline_cold1.json bytes=22540 identical=true sha256_equal=true [...] flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=6269d44a609a07bb recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=9/9`.

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm1 --out=results/baseline_warm1.json

```
BENCH_RESULT valid=true label=baseline_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9266 mean_ms=2.1587 median_ms=2.098 p95_ms=2.98 p99_ms=3.475 max_ms=6.809 low1_fps=247.33 hitch33=0 hitch50=0 cpu_ms=0.5311 gpu_ms=0.8831 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm2 --out=results/baseline_warm2.json

```
BENCH_RESULT valid=true label=baseline_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9373 mean_ms=2.1339 median_ms=2.056 p95_ms=2.958 p99_ms=3.546 max_ms=5.911 low1_fps=242.62 hitch33=0 hitch50=0 cpu_ms=0.5228 gpu_ms=0.8864 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm3 --out=results/baseline_warm3.json --capture=results/baseline.png

```
BENCH_RESULT valid=true label=baseline_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9426 mean_ms=2.122 median_ms=2.059 p95_ms=2.924 p99_ms=3.398 max_ms=5.396 low1_fps=263.51 hitch33=0 hitch50=0 cpu_ms=0.5219 gpu_ms=0.8878 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm3.json
```

### 5.2 `p01_composition`

The three warm runs were requested in one message of the session; the session ran them one after the other
(R2: never two at a time). Checked from their files after a copy (`copy_exported_results.gd -- --only=bench --new`,
exit 0, `COPY_EXPORTED_RESULTS files=8 copied=7 unchanged=1 failed=0`): `run.started_utc` 08:53:08 (cold),
08:53:39, 08:54:06 and 08:54:33, 27 s apart for runs of 1.1 s to the scene, 5 s of warm-up and 20 s measured;
`unfocused_snapshots` 0 in each. `check_runs.gd` checks every pair of runs for an overlap.

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=p01_composition_cold1 --out=results/p01_composition_cold1.json

```
BENCH_RESULT valid=true label=p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12089 mean_ms=1.6545 median_ms=1.576 p95_ms=2.288 p99_ms=2.621 max_ms=4.195 low1_fps=350.58 hitch33=0 hitch50=0 cpu_ms=0.4659 gpu_ms=0.8866 draw_calls=265.0 primitives=60605.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm1 --out=results/p01_composition_warm1.json

```
BENCH_RESULT valid=true label=p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11998 mean_ms=1.6671 median_ms=1.588 p95_ms=2.285 p99_ms=2.596 max_ms=4.457 low1_fps=352.84 hitch33=0 hitch50=0 cpu_ms=0.4725 gpu_ms=0.8896 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm2 --out=results/p01_composition_warm2.json

```
BENCH_RESULT valid=true label=p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12145 mean_ms=1.6469 median_ms=1.573 p95_ms=2.286 p99_ms=2.613 max_ms=4.239 low1_fps=356.89 hitch33=0 hitch50=0 cpu_ms=0.4683 gpu_ms=0.8926 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm3 --out=results/p01_composition_warm3.json

```
BENCH_RESULT valid=true label=p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12153 mean_ms=1.6458 median_ms=1.57 p95_ms=2.286 p99_ms=2.626 max_ms=5.059 low1_fps=337.95 hitch33=0 hitch50=0 cpu_ms=0.4654 gpu_ms=0.8939 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm3.json
```

### 5.3 `layers_1_track`

From here on the four runs of a configuration are requested in one message and run one after the other, as in
section 5.2; `check_runs.gd` checks the gaps.

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_1_track_cold1 --out=results/layers_1_track_cold1.json

```
BENCH_RESULT valid=true label=layers_1_track_cold1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=23531 mean_ms=0.85 median_ms=0.817 p95_ms=1.089 p99_ms=1.267 max_ms=2.357 low1_fps=692.71 hitch33=0 hitch50=0 cpu_ms=0.1988 gpu_ms=0.6064 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm1 --out=results/layers_1_track_warm1.json

```
BENCH_RESULT valid=true label=layers_1_track_warm1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23434 mean_ms=0.8535 median_ms=0.819 p95_ms=1.1 p99_ms=1.263 max_ms=2.074 low1_fps=716.66 hitch33=0 hitch50=0 cpu_ms=0.2042 gpu_ms=0.6087 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm2 --out=results/layers_1_track_warm2.json

```
BENCH_RESULT valid=true label=layers_1_track_warm2 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23557 mean_ms=0.849 median_ms=0.818 p95_ms=1.093 p99_ms=1.277 max_ms=1.966 low1_fps=699.28 hitch33=0 hitch50=0 cpu_ms=0.1972 gpu_ms=0.6161 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm3 --out=results/layers_1_track_warm3.json

```
BENCH_RESULT valid=true label=layers_1_track_warm3 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23460 mean_ms=0.8525 median_ms=0.818 p95_ms=1.116 p99_ms=1.289 max_ms=2.488 low1_fps=691.89 hitch33=0 hitch50=0 cpu_ms=0.1986 gpu_ms=0.6204 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm3.json
```

### 5.4 `layers_2_facades`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_2_facades_cold1 --out=results/layers_2_facades_cold1.json

```
BENCH_RESULT valid=true label=layers_2_facades_cold1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19671 mean_ms=1.0167 median_ms=0.977 p95_ms=1.367 p99_ms=1.489 max_ms=2.302 low1_fps=626.12 hitch33=0 hitch50=0 cpu_ms=0.2405 gpu_ms=0.7968 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm1 --out=results/layers_2_facades_warm1.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19428 mean_ms=1.0294 median_ms=0.99 p95_ms=1.384 p99_ms=1.509 max_ms=2.113 low1_fps=623.79 hitch33=0 hitch50=0 cpu_ms=0.2405 gpu_ms=0.8055 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm2 --out=results/layers_2_facades_warm2.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm2 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19358 mean_ms=1.0332 median_ms=0.992 p95_ms=1.396 p99_ms=1.534 max_ms=2.371 low1_fps=593.9 hitch33=0 hitch50=0 cpu_ms=0.2467 gpu_ms=0.8112 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm3 --out=results/layers_2_facades_warm3.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm3 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19209 mean_ms=1.0412 median_ms=0.999 p95_ms=1.403 p99_ms=1.54 max_ms=2.475 low1_fps=594.36 hitch33=0 hitch50=0 cpu_ms=0.243 gpu_ms=0.8143 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm3.json
```

### 5.5 `layers_3_crowd`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_3_crowd_cold1 --out=results/layers_3_crowd_cold1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_cold1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19382 mean_ms=1.0319 median_ms=0.989 p95_ms=1.368 p99_ms=1.515 max_ms=2.269 low1_fps=607.58 hitch33=0 hitch50=0 cpu_ms=0.257 gpu_ms=0.8052 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm1 --out=results/layers_3_crowd_warm1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19167 mean_ms=1.0435 median_ms=0.998 p95_ms=1.394 p99_ms=1.562 max_ms=2.6 low1_fps=551.38 hitch33=0 hitch50=0 cpu_ms=0.2582 gpu_ms=0.8142 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm2 --out=results/layers_3_crowd_warm2.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm2 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19075 mean_ms=1.0485 median_ms=1.005 p95_ms=1.4 p99_ms=1.579 max_ms=2.686 low1_fps=564.41 hitch33=0 hitch50=0 cpu_ms=0.26 gpu_ms=0.8198 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm3 --out=results/layers_3_crowd_warm3.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm3 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19051 mean_ms=1.0498 median_ms=1.008 p95_ms=1.406 p99_ms=1.545 max_ms=2.24 low1_fps=599.52 hitch33=0 hitch50=0 cpu_ms=0.2577 gpu_ms=0.8245 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm3.json
```

### 5.6 `layers_4_skyline`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_4_skyline_cold1 --out=results/layers_4_skyline_cold1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_cold1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18482 mean_ms=1.0822 median_ms=1.035 p95_ms=1.417 p99_ms=1.603 max_ms=2.455 low1_fps=570.05 hitch33=0 hitch50=0 cpu_ms=0.2794 gpu_ms=0.8358 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm1 --out=results/layers_4_skyline_warm1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18444 mean_ms=1.0844 median_ms=1.04 p95_ms=1.428 p99_ms=1.579 max_ms=2.329 low1_fps=587.34 hitch33=0 hitch50=0 cpu_ms=0.2755 gpu_ms=0.8483 draw_calls=131.0 primitives=46765.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm2 --out=results/layers_4_skyline_warm2.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm2 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18341 mean_ms=1.0905 median_ms=1.044 p95_ms=1.44 p99_ms=1.616 max_ms=3.039 low1_fps=539.9 hitch33=0 hitch50=0 cpu_ms=0.2831 gpu_ms=0.854 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm3 --out=results/layers_4_skyline_warm3.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm3 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18272 mean_ms=1.0946 median_ms=1.05 p95_ms=1.446 p99_ms=1.598 max_ms=2.341 low1_fps=568.28 hitch33=0 hitch50=0 cpu_ms=0.2761 gpu_ms=0.857 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm3.json
```

### 5.7 `layers_5_train`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_5_train_cold1 --out=results/layers_5_train_cold1.json

```
BENCH_RESULT valid=true label=layers_5_train_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=17516 mean_ms=1.1419 median_ms=1.098 p95_ms=1.429 p99_ms=1.706 max_ms=2.636 low1_fps=506.81 hitch33=0 hitch50=0 cpu_ms=0.3001 gpu_ms=0.8362 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm1 --out=results/layers_5_train_warm1.json

```
BENCH_RESULT valid=true label=layers_5_train_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17674 mean_ms=1.1316 median_ms=1.086 p95_ms=1.441 p99_ms=1.754 max_ms=2.662 low1_fps=494.25 hitch33=0 hitch50=0 cpu_ms=0.3005 gpu_ms=0.8479 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm2 --out=results/layers_5_train_warm2.json

```
BENCH_RESULT valid=true label=layers_5_train_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17823 mean_ms=1.1222 median_ms=1.082 p95_ms=1.435 p99_ms=1.612 max_ms=2.592 low1_fps=543.0 hitch33=0 hitch50=0 cpu_ms=0.2969 gpu_ms=0.8577 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm3 --out=results/layers_5_train_warm3.json

```
BENCH_RESULT valid=true label=layers_5_train_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17645 mean_ms=1.1335 median_ms=1.091 p95_ms=1.444 p99_ms=1.692 max_ms=2.876 low1_fps=508.19 hitch33=0 hitch50=0 cpu_ms=0.2997 gpu_ms=0.8594 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm3.json
```

### 5.8 `layers_6_racers`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_6_racers_cold1 --out=results/layers_6_racers_cold1.json

```
BENCH_RESULT valid=true label=layers_6_racers_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14796 mean_ms=1.3517 median_ms=1.333 p95_ms=1.628 p99_ms=1.85 max_ms=2.949 low1_fps=479.13 hitch33=0 hitch50=0 cpu_ms=0.3767 gpu_ms=0.8816 draw_calls=211.0 primitives=58287.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm1 --out=results/layers_6_racers_warm1.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14920 mean_ms=1.3406 median_ms=1.326 p95_ms=1.604 p99_ms=1.833 max_ms=3.013 low1_fps=485.98 hitch33=0 hitch50=0 cpu_ms=0.3749 gpu_ms=0.8921 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm2 --out=results/layers_6_racers_warm2.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14552 mean_ms=1.3744 median_ms=1.353 p95_ms=1.669 p99_ms=1.961 max_ms=3.167 low1_fps=435.65 hitch33=0 hitch50=0 cpu_ms=0.3834 gpu_ms=0.8963 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm3 --out=results/layers_6_racers_warm3.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14520 mean_ms=1.3775 median_ms=1.35 p95_ms=1.68 p99_ms=1.963 max_ms=3.749 low1_fps=431.33 hitch33=0 hitch50=0 cpu_ms=0.3843 gpu_ms=0.8981 draw_calls=211.0 primitives=58294.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm3.json
```

### 5.9 `layers_7_simulation`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_7_simulation_cold1 --out=results/layers_7_simulation_cold1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14424 mean_ms=1.3867 median_ms=1.349 p95_ms=1.721 p99_ms=2.0 max_ms=3.464 low1_fps=443.3 hitch33=0 hitch50=0 cpu_ms=0.3829 gpu_ms=0.8825 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm1 --out=results/layers_7_simulation_warm1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14100 mean_ms=1.4185 median_ms=1.385 p95_ms=1.738 p99_ms=2.045 max_ms=3.478 low1_fps=425.2 hitch33=0 hitch50=0 cpu_ms=0.382 gpu_ms=0.89 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm2 --out=results/layers_7_simulation_warm2.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14555 mean_ms=1.3743 median_ms=1.336 p95_ms=1.693 p99_ms=2.038 max_ms=3.912 low1_fps=413.89 hitch33=0 hitch50=0 cpu_ms=0.3819 gpu_ms=0.8994 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm3 --out=results/layers_7_simulation_warm3.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14426 mean_ms=1.3864 median_ms=1.344 p95_ms=1.72 p99_ms=2.019 max_ms=4.354 low1_fps=412.81 hitch33=0 hitch50=0 cpu_ms=0.3849 gpu_ms=0.9019 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm3.json
```

### 5.10 `layers_8_hud`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_8_hud_cold1 --out=results/layers_8_hud_cold1.json

```
BENCH_RESULT valid=true label=layers_8_hud_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=13022 mean_ms=1.5359 median_ms=1.464 p95_ms=2.157 p99_ms=2.483 max_ms=4.438 low1_fps=354.87 hitch33=0 hitch50=0 cpu_ms=0.4451 gpu_ms=0.8861 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm1 --out=results/layers_8_hud_warm1.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13055 mean_ms=1.5322 median_ms=1.46 p95_ms=2.147 p99_ms=2.504 max_ms=4.156 low1_fps=359.41 hitch33=0 hitch50=0 cpu_ms=0.4426 gpu_ms=0.89 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm2 --out=results/layers_8_hud_warm2.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12980 mean_ms=1.5408 median_ms=1.464 p95_ms=2.164 p99_ms=2.563 max_ms=4.08 low1_fps=340.13 hitch33=0 hitch50=0 cpu_ms=0.4457 gpu_ms=0.8948 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm3 --out=results/layers_8_hud_warm3.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13120 mean_ms=1.5246 median_ms=1.455 p95_ms=2.143 p99_ms=2.432 max_ms=4.113 low1_fps=372.66 hitch33=0 hitch50=0 cpu_ms=0.4415 gpu_ms=0.8981 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm3.json
```

### 5.11 `layers_9_fx`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_9_fx_cold1 --out=results/layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12112 mean_ms=1.6514 median_ms=1.569 p95_ms=2.322 p99_ms=2.738 max_ms=4.607 low1_fps=327.35 hitch33=0 hitch50=0 cpu_ms=0.4668 gpu_ms=0.8943 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm1 --out=results/layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12032 mean_ms=1.6624 median_ms=1.579 p95_ms=2.323 p99_ms=2.675 max_ms=4.984 low1_fps=329.26 hitch33=0 hitch50=0 cpu_ms=0.471 gpu_ms=0.8979 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm2 --out=results/layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12079 mean_ms=1.6558 median_ms=1.57 p95_ms=2.296 p99_ms=2.741 max_ms=4.902 low1_fps=313.88 hitch33=0 hitch50=0 cpu_ms=0.4677 gpu_ms=0.9009 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm3 --out=results/layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12076 mean_ms=1.6564 median_ms=1.579 p95_ms=2.287 p99_ms=2.639 max_ms=4.411 low1_fps=343.69 hitch33=0 hitch50=0 cpu_ms=0.4668 gpu_ms=0.9025 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm3.json
```

### 5.12 `layers_10_flow_fx`

Session 3 of the repair starts here (same builds, no file of the harness, the game or their data changed since
the export of section 4).

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_10_flow_fx_cold1 --out=results/layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9539 mean_ms=2.0969 median_ms=2.036 p95_ms=2.886 p99_ms=3.341 max_ms=5.055 low1_fps=268.5 hitch33=0 hitch50=0 cpu_ms=0.5127 gpu_ms=0.8845 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm1 --out=results/layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9497 mean_ms=2.1059 median_ms=2.038 p95_ms=2.908 p99_ms=3.365 max_ms=5.353 low1_fps=272.22 hitch33=0 hitch50=0 cpu_ms=0.5173 gpu_ms=0.8879 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm2 --out=results/layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9567 mean_ms=2.0906 median_ms=2.028 p95_ms=2.863 p99_ms=3.299 max_ms=5.804 low1_fps=273.9 hitch33=0 hitch50=0 cpu_ms=0.5129 gpu_ms=0.8937 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm3 --out=results/layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9527 mean_ms=2.0993 median_ms=2.038 p95_ms=2.879 p99_ms=3.32 max_ms=5.383 low1_fps=271.37 hitch33=0 hitch50=0 cpu_ms=0.5132 gpu_ms=0.8939 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm3.json
```

### 5.13 `quality_medium`

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_medium_cold1 --out=results/quality_medium_cold1.json

```
BENCH_RESULT valid=true label=quality_medium_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=10614 mean_ms=1.8844 median_ms=1.819 p95_ms=2.631 p99_ms=3.101 max_ms=5.23 low1_fps=287.48 hitch33=0 hitch50=0 cpu_ms=0.4239 gpu_ms=0.6011 draw_calls=239.0 primitives=46724.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm1 --out=results/quality_medium_warm1.json

```
BENCH_RESULT valid=true label=quality_medium_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10538 mean_ms=1.8981 median_ms=1.827 p95_ms=2.659 p99_ms=3.166 max_ms=5.582 low1_fps=272.96 hitch33=0 hitch50=0 cpu_ms=0.4273 gpu_ms=0.6037 draw_calls=239.0 primitives=46722.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm2 --out=results/quality_medium_warm2.json

```
BENCH_RESULT valid=true label=quality_medium_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10520 mean_ms=1.9013 median_ms=1.831 p95_ms=2.661 p99_ms=3.143 max_ms=5.073 low1_fps=286.25 hitch33=0 hitch50=0 cpu_ms=0.4297 gpu_ms=0.6019 draw_calls=239.0 primitives=46722.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm3 --out=results/quality_medium_warm3.json

```
BENCH_RESULT valid=true label=quality_medium_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10674 mean_ms=1.8738 median_ms=1.807 p95_ms=2.619 p99_ms=3.091 max_ms=5.438 low1_fps=281.76 hitch33=0 hitch50=0 cpu_ms=0.42 gpu_ms=0.6045 draw_calls=239.0 primitives=46722.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm3.json
```

### 5.14 `quality_low` (the proxy on the reference PC, not lower-spec hardware)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_low_cold1 --out=results/quality_low_cold1.json

```
BENCH_RESULT valid=true label=quality_low_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11384 mean_ms=1.7569 median_ms=1.691 p95_ms=2.481 p99_ms=2.902 max_ms=5.246 low1_fps=302.63 hitch33=0 hitch50=0 cpu_ms=0.3744 gpu_ms=0.4578 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm1 --out=results/quality_low_warm1.json

```
BENCH_RESULT valid=true label=quality_low_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11446 mean_ms=1.7475 median_ms=1.688 p95_ms=2.463 p99_ms=2.891 max_ms=5.287 low1_fps=309.75 hitch33=0 hitch50=0 cpu_ms=0.3741 gpu_ms=0.4523 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm2 --out=results/quality_low_warm2.json

```
BENCH_RESULT valid=true label=quality_low_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11337 mean_ms=1.7644 median_ms=1.709 p95_ms=2.492 p99_ms=2.947 max_ms=5.107 low1_fps=303.01 hitch33=0 hitch50=0 cpu_ms=0.3783 gpu_ms=0.4551 draw_calls=213.0 primitives=37937.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm3 --out=results/quality_low_warm3.json

```
BENCH_RESULT valid=true label=quality_low_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10971 mean_ms=1.8232 median_ms=1.758 p95_ms=2.561 p99_ms=3.111 max_ms=5.698 low1_fps=274.93 hitch33=0 hitch50=0 cpu_ms=0.3801 gpu_ms=0.4699 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm3.json
```

### 5.15 `res_720p` (engine flag `--resolution 1280x720`)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1280x720 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=res_720p_cold1 --out=results/res_720p_cold1.json

```
BENCH_RESULT valid=true label=res_720p_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1280x720 frames=9394 mean_ms=2.1293 median_ms=2.062 p95_ms=2.925 p99_ms=3.435 max_ms=5.963 low1_fps=250.9 hitch33=0 hitch50=0 cpu_ms=0.5201 gpu_ms=0.6018 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm1 --out=results/res_720p_warm1.json

```
BENCH_RESULT valid=true label=res_720p_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=9463 mean_ms=2.1138 median_ms=2.051 p95_ms=2.892 p99_ms=3.378 max_ms=5.598 low1_fps=265.6 hitch33=0 hitch50=0 cpu_ms=0.5142 gpu_ms=0.5963 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm2 --out=results/res_720p_warm2.json

```
BENCH_RESULT valid=true label=res_720p_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=9444 mean_ms=2.1179 median_ms=2.048 p95_ms=2.884 p99_ms=3.432 max_ms=5.447 low1_fps=256.53 hitch33=0 hitch50=0 cpu_ms=0.5157 gpu_ms=0.5959 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm3 --out=results/res_720p_warm3.json

```
BENCH_RESULT valid=true label=res_720p_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=9443 mean_ms=2.1181 median_ms=2.05 p95_ms=2.913 p99_ms=3.404 max_ms=5.613 low1_fps=253.61 hitch33=0 hitch50=0 cpu_ms=0.5178 gpu_ms=0.6003 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm3.json
```

### 5.16 `density_1_scale2` (the render-scale 2.0 proxy)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_1_scale2_cold1 --out=results/density_1_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_1_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6250 mean_ms=3.2001 median_ms=3.115 p95_ms=3.712 p99_ms=4.031 max_ms=6.497 low1_fps=225.26 hitch33=0 hitch50=0 cpu_ms=0.5276 gpu_ms=2.7553 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm1 --out=results/density_1_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6245 mean_ms=3.2029 median_ms=3.123 p95_ms=3.687 p99_ms=3.965 max_ms=5.754 low1_fps=240.19 hitch33=0 hitch50=0 cpu_ms=0.515 gpu_ms=2.7605 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm2 --out=results/density_1_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6193 mean_ms=3.2298 median_ms=3.146 p95_ms=3.736 p99_ms=4.093 max_ms=6.077 low1_fps=221.92 hitch33=0 hitch50=0 cpu_ms=0.526 gpu_ms=2.7763 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm3 --out=results/density_1_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6184 mean_ms=3.2342 median_ms=3.155 p95_ms=3.728 p99_ms=4.002 max_ms=5.191 low1_fps=234.61 hitch33=0 hitch50=0 cpu_ms=0.5155 gpu_ms=2.7879 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm3.json
```

### 5.17 The sweep at render scale 2.0 (R7; profile `high` by R5)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale2_cold1 --out=results/density_0p5_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6351 mean_ms=3.1491 median_ms=3.073 p95_ms=3.645 p99_ms=3.96 max_ms=5.347 low1_fps=234.36 hitch33=0 hitch50=0 cpu_ms=0.52 gpu_ms=2.7099 draw_calls=278.0 primitives=53276.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm1 --out=results/density_0p5_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6300 mean_ms=3.175 median_ms=3.095 p95_ms=3.688 p99_ms=3.989 max_ms=5.959 low1_fps=229.93 hitch33=0 hitch50=0 cpu_ms=0.522 gpu_ms=2.7267 draw_calls=278.0 primitives=53278.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm2 --out=results/density_0p5_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6260 mean_ms=3.1952 median_ms=3.115 p95_ms=3.7 p99_ms=3.971 max_ms=5.721 low1_fps=232.11 hitch33=0 hitch50=0 cpu_ms=0.517 gpu_ms=2.7435 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm3 --out=results/density_0p5_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6248 mean_ms=3.2014 median_ms=3.123 p95_ms=3.7 p99_ms=3.984 max_ms=5.411 low1_fps=237.3 hitch33=0 hitch50=0 cpu_ms=0.5134 gpu_ms=2.7561 draw_calls=278.0 primitives=53274.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm3.json
```

(Density 1 at render scale 2.0 is `density_1_scale2`, section 5.16.)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale2_cold1 --out=results/density_2_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6079 mean_ms=3.2901 median_ms=3.215 p95_ms=3.773 p99_ms=4.052 max_ms=5.435 low1_fps=233.6 hitch33=0 hitch50=0 cpu_ms=0.5201 gpu_ms=2.8359 draw_calls=281.0 primitives=81372.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm1 --out=results/density_2_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6045 mean_ms=3.3085 median_ms=3.23 p95_ms=3.807 p99_ms=4.069 max_ms=5.083 low1_fps=235.05 hitch33=0 hitch50=0 cpu_ms=0.5194 gpu_ms=2.8477 draw_calls=281.0 primitives=81373.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm2 --out=results/density_2_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6024 mean_ms=3.3202 median_ms=3.243 p95_ms=3.818 p99_ms=4.096 max_ms=6.062 low1_fps=227.73 hitch33=0 hitch50=0 cpu_ms=0.5221 gpu_ms=2.856 draw_calls=281.0 primitives=81372.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale2_warm3 --out=results/density_2_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6021 mean_ms=3.3224 median_ms=3.237 p95_ms=3.831 p99_ms=4.192 max_ms=5.584 low1_fps=221.59 hitch33=0 hitch50=0 cpu_ms=0.5237 gpu_ms=2.8578 draw_calls=281.0 primitives=81373.0 hash=bd729efc1507 out=<outside-res>/density_2_scale2_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale2_cold1 --out=results/density_4_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=5932 mean_ms=3.3716 median_ms=3.293 p95_ms=3.861 p99_ms=4.143 max_ms=5.501 low1_fps=229.46 hitch33=0 hitch50=0 cpu_ms=0.5221 gpu_ms=2.9073 draw_calls=281.0 primitives=118743.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm1 --out=results/density_4_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5884 mean_ms=3.3993 median_ms=3.307 p95_ms=3.931 p99_ms=4.384 max_ms=6.292 low1_fps=208.53 hitch33=0 hitch50=0 cpu_ms=0.5366 gpu_ms=2.9261 draw_calls=282.0 primitives=118745.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm2 --out=results/density_4_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5903 mean_ms=3.3886 median_ms=3.303 p95_ms=3.897 p99_ms=4.202 max_ms=6.276 low1_fps=221.28 hitch33=0 hitch50=0 cpu_ms=0.5195 gpu_ms=2.9202 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale2_warm3 --out=results/density_4_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5918 mean_ms=3.38 median_ms=3.296 p95_ms=3.873 p99_ms=4.173 max_ms=5.646 low1_fps=228.02 hitch33=0 hitch50=0 cpu_ms=0.5154 gpu_ms=2.913 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale2_warm3.json
```

The warm p99 values of density 4 at render scale 2.0 are 4.384, 4.202 and 4.173 ms: their nearest-rank median 4.202 ms
is above the unreserved share 4.165 ms (R3), so this point does not stay inside, and by R7 the sweep at render scale
2.0 ends here (density 0.5, 1 and 2 stayed inside: 3.984, 4.002 and 4.096 ms). By R9 item 3 a point at density 4 or
below that does not stay inside is a breach (read from these lines here; the judgement is made from the indexed files
by the tables script).

### 5.18 Diagnostic, not a configuration of the plan: density 4 at render scale 2.0 without the FLOW effects

Why: to find which part of the FLOW corridor the breach of section 5.17 comes from before the campaign goes on, the
FLOW effects (the only layer whose stress this repair changed) were switched off at the breaching point with the
existing switch `--flow-fx=off` (audio stays on). Three warm runs, the same build, written to `results/diag/`. They
enter **no table** and judge nothing: R7 and R9 judge `density_4_scale2` of section 5.17 alone, and no run of the
plan is repeated or replaced.

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --flow-fx=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_d4s2_no_flow_fx_warm1 --out=results/diag/diag_d4s2_no_flow_fx_warm1.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_d4s2_no_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6155 mean_ms=3.2495 median_ms=3.173 p95_ms=3.725 p99_ms=3.963 max_ms=5.229 low1_fps=243.29 hitch33=0 hitch50=0 cpu_ms=0.481 gpu_ms=2.7807 draw_calls=270.0 primitives=116732.0 hash=ac8c13d58936 out=<outside-res>/diag_d4s2_no_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --flow-fx=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_d4s2_no_flow_fx_warm2 --out=results/diag/diag_d4s2_no_flow_fx_warm2.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_d4s2_no_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6082 mean_ms=3.2889 median_ms=3.215 p95_ms=3.747 p99_ms=4.019 max_ms=4.762 low1_fps=239.64 hitch33=0 hitch50=0 cpu_ms=0.4859 gpu_ms=2.8141 draw_calls=270.0 primitives=116732.0 hash=ac8c13d58936 out=<outside-res>/diag_d4s2_no_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --flow-fx=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_d4s2_no_flow_fx_warm3 --out=results/diag/diag_d4s2_no_flow_fx_warm3.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_d4s2_no_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6049 mean_ms=3.3068 median_ms=3.231 p95_ms=3.785 p99_ms=4.085 max_ms=5.248 low1_fps=236.93 hitch33=0 hitch50=0 cpu_ms=0.485 gpu_ms=2.8303 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/diag_d4s2_no_flow_fx_warm3.json
```

(Each line above was printed by the build as `BENCH_RESULT ...`; here its first word is written `DIAG_RESULT (printed
as BENCH_RESULT)` so that the tables script, which pairs every `BENCH_RESULT` line of this log with a file of
`bench/`, does not count them.) Copied (the copy tool gained the source `results/diag` -> `diag/`):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=diag
SOURCE res://builds/perf_phase02_fix/results/diag *.json files=3 -> diag
COPIED diag_d4s2_no_flow_fx_warm1.json bytes=19763 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release [...] density=4.0 flow_fx=off audio=on [...] simulation.hits=0.0 simulation.state_hash=6269d44a609a07bb [...] effects_at_cap=-
COPIED diag_d4s2_no_flow_fx_warm2.json bytes=19769 identical=true sha256_equal=true [...]
COPIED diag_d4s2_no_flow_fx_warm3.json bytes=19762 identical=true sha256_equal=true [...]
COPY_EXPORTED_RESULTS files=3 copied=3 unchanged=0 failed=0
```

Exit status 0. What the diagnostic shows (medians of three warm runs each, density 4, render scale 2.0): with the FLOW
effects p99 4.202 ms, mean 3.3886 ms, render GPU 2.9202 ms, render CPU 0.5195 ms; without them p99 4.019 ms, mean
3.2889 ms, render GPU 2.8141 ms, render CPU 0.485 ms. At this point the FLOW effects at their caps add about 0.18 ms
of p99 and 0.10 ms of mean frame time, of which about 0.11 ms is GPU time; at density 1 and render scale 1.0
(`layers_10_flow_fx` − `layers_9_fx`, section 5.11 and 5.12) they add 0.645 ms of p99 and 0.443 ms of mean with no GPU
difference (render CPU +0.046 ms). At render scale 2.0 the frame waits for the GPU, so the script work of the
effects is hidden there and their GPU cost decides; a faster CPU-side update alone would not bring this point
inside. Which part of the layer the GPU time comes from (the wider boost field of view over the dense scenery, the
transparent particles at four times the pixels, or the overlays) is not separated by this diagnostic: unverified. Without the FLOW effects the point stays inside (4.019 ms), so the breach is the cost of the FLOW effects at
their caps on top of a corridor that has 0.146 ms of margin there.

### 5.19 The sweep at render scale 1.0 (density 1 is `baseline`, section 5.1)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale1_cold1 --out=results/density_0p5_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9463 mean_ms=2.1137 median_ms=2.047 p95_ms=2.894 p99_ms=3.356 max_ms=5.584 low1_fps=272.95 hitch33=0 hitch50=0 cpu_ms=0.5217 gpu_ms=0.8654 draw_calls=278.0 primitives=53275.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm1 --out=results/density_0p5_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9519 mean_ms=2.1014 median_ms=2.039 p95_ms=2.872 p99_ms=3.343 max_ms=6.722 low1_fps=264.21 hitch33=0 hitch50=0 cpu_ms=0.5121 gpu_ms=0.871 draw_calls=278.0 primitives=53275.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm2 --out=results/density_0p5_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9406 mean_ms=2.1265 median_ms=2.057 p95_ms=2.929 p99_ms=3.361 max_ms=5.144 low1_fps=269.55 hitch33=0 hitch50=0 cpu_ms=0.5248 gpu_ms=0.8724 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm3 --out=results/density_0p5_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9479 mean_ms=2.11 median_ms=2.034 p95_ms=2.93 p99_ms=3.549 max_ms=6.735 low1_fps=243.86 hitch33=0 hitch50=0 cpu_ms=0.5135 gpu_ms=0.876 draw_calls=278.0 primitives=53275.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_2_scale1_cold1 --out=results/density_2_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_2_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9442 mean_ms=2.1185 median_ms=2.053 p95_ms=2.918 p99_ms=3.38 max_ms=5.72 low1_fps=264.44 hitch33=0 hitch50=0 cpu_ms=0.5185 gpu_ms=0.9196 draw_calls=281.0 primitives=81372.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm1 --out=results/density_2_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9356 mean_ms=2.1378 median_ms=2.064 p95_ms=2.94 p99_ms=3.488 max_ms=5.797 low1_fps=250.88 hitch33=0 hitch50=0 cpu_ms=0.5264 gpu_ms=0.918 draw_calls=281.0 primitives=81373.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm2 --out=results/density_2_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9435 mean_ms=2.1199 median_ms=2.06 p95_ms=2.907 p99_ms=3.336 max_ms=6.193 low1_fps=268.24 hitch33=0 hitch50=0 cpu_ms=0.5232 gpu_ms=0.9199 draw_calls=281.0 primitives=81373.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_2_scale1_warm3 --out=results/density_2_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_2_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9519 mean_ms=2.1014 median_ms=2.041 p95_ms=2.89 p99_ms=3.32 max_ms=5.663 low1_fps=274.74 hitch33=0 hitch50=0 cpu_ms=0.5154 gpu_ms=0.92 draw_calls=281.0 primitives=81372.0 hash=bd729efc1507 out=<outside-res>/density_2_scale1_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_4_scale1_cold1 --out=results/density_4_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_4_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9436 mean_ms=2.1197 median_ms=2.055 p95_ms=2.903 p99_ms=3.346 max_ms=5.17 low1_fps=276.61 hitch33=0 hitch50=0 cpu_ms=0.5205 gpu_ms=0.957 draw_calls=282.0 primitives=118743.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm1 --out=results/density_4_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9105 mean_ms=2.1968 median_ms=2.087 p95_ms=3.184 p99_ms=4.041 max_ms=5.673 low1_fps=219.59 hitch33=0 hitch50=0 cpu_ms=0.5371 gpu_ms=0.9584 draw_calls=282.0 primitives=118743.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm2 --out=results/density_4_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=8486 mean_ms=2.357 median_ms=2.253 p95_ms=3.411 p99_ms=4.305 max_ms=7.506 low1_fps=202.76 hitch33=0 hitch50=0 cpu_ms=0.5776 gpu_ms=0.9583 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_4_scale1_warm3 --out=results/density_4_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_4_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9218 mean_ms=2.17 median_ms=2.085 p95_ms=3.064 p99_ms=3.733 max_ms=5.503 low1_fps=236.37 hitch33=0 hitch50=0 cpu_ms=0.5347 gpu_ms=0.9587 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/density_4_scale1_warm3.json
```

Density 4 is the last density run at render scale 2.0 (section 5.17), so the sweep at render scale 1.0 ends here
(R7). Read from these lines (the judgement is the tables script's): every point at render scale 1.0 stayed inside
(warm p99 medians 3.361, 3.475 (`baseline`), 3.336 and 4.041 ms); the budget density of the FLOW corridor is
therefore 2 (density 4 does not stay inside at render scale 2.0), and `races_d<bd>` of R18 is `races_d2`. The three
warm runs at density 4 and render scale 1.0 spread far more than every other configuration (p99 3.733 to 4.305 ms,
mean 2.170 to 2.357 ms, render CPU 0.5347 to 0.5776 ms, against p99 3.346 ms and mean 2.1197 ms of its cold run);
all three are valid and are counted as they are (R2: no run is repeated for a better number).

### 5.20 The configurations of R19 (density 4, render scale 1.0)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_p01_composition_cold1 --out=results/d4_p01_composition_cold1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12050 mean_ms=1.6599 median_ms=1.584 p95_ms=2.288 p99_ms=2.651 max_ms=4.038 low1_fps=344.73 hitch33=0 hitch50=0 cpu_ms=0.4697 gpu_ms=0.9484 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm1 --out=results/d4_p01_composition_warm1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12054 mean_ms=1.6594 median_ms=1.583 p95_ms=2.272 p99_ms=2.615 max_ms=3.62 low1_fps=347.58 hitch33=0 hitch50=0 cpu_ms=0.4709 gpu_ms=0.9553 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm2 --out=results/d4_p01_composition_warm2.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11975 mean_ms=1.6702 median_ms=1.589 p95_ms=2.298 p99_ms=2.62 max_ms=3.909 low1_fps=347.8 hitch33=0 hitch50=0 cpu_ms=0.4718 gpu_ms=0.9582 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm3 --out=results/d4_p01_composition_warm3.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12043 mean_ms=1.6608 median_ms=1.581 p95_ms=2.295 p99_ms=2.646 max_ms=4.148 low1_fps=344.6 hitch33=0 hitch50=0 cpu_ms=0.4681 gpu_ms=0.9597 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_9_fx_cold1 --out=results/d4_layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12065 mean_ms=1.6577 median_ms=1.576 p95_ms=2.315 p99_ms=2.706 max_ms=4.612 low1_fps=329.06 hitch33=0 hitch50=0 cpu_ms=0.4667 gpu_ms=0.9604 draw_calls=270.0 primitives=116732.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm1 --out=results/d4_layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11993 mean_ms=1.6677 median_ms=1.581 p95_ms=2.319 p99_ms=2.721 max_ms=4.77 low1_fps=321.63 hitch33=0 hitch50=0 cpu_ms=0.4731 gpu_ms=0.9652 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm2 --out=results/d4_layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11914 mean_ms=1.6789 median_ms=1.592 p95_ms=2.326 p99_ms=2.753 max_ms=4.811 low1_fps=319.67 hitch33=0 hitch50=0 cpu_ms=0.4762 gpu_ms=0.9671 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm3 --out=results/d4_layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12036 mean_ms=1.6617 median_ms=1.584 p95_ms=2.304 p99_ms=2.656 max_ms=4.161 low1_fps=335.57 hitch33=0 hitch50=0 cpu_ms=0.4709 gpu_ms=0.9693 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_10_flow_fx_cold1 --out=results/d4_layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9581 mean_ms=2.0875 median_ms=2.003 p95_ms=2.886 p99_ms=3.44 max_ms=6.513 low1_fps=253.55 hitch33=0 hitch50=0 cpu_ms=0.5099 gpu_ms=0.961 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm1 --out=results/d4_layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9463 mean_ms=2.1136 median_ms=2.043 p95_ms=2.909 p99_ms=3.387 max_ms=5.698 low1_fps=261.26 hitch33=0 hitch50=0 cpu_ms=0.5178 gpu_ms=0.9614 draw_calls=282.0 primitives=118752.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm2 --out=results/d4_layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9460 mean_ms=2.1145 median_ms=2.044 p95_ms=2.893 p99_ms=3.333 max_ms=5.174 low1_fps=274.8 hitch33=0 hitch50=0 cpu_ms=0.5242 gpu_ms=0.9612 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm3 --out=results/d4_layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9554 mean_ms=2.0934 median_ms=2.034 p95_ms=2.885 p99_ms=3.302 max_ms=5.256 low1_fps=274.31 hitch33=0 hitch50=0 cpu_ms=0.5118 gpu_ms=0.961 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm3.json
```

### 5.21 `races` (release; `--warmup=0 --duration=330`)

The FLOW race of this repair lasts 3802 ticks at 60 per second (section 2.2, `TOGETHER 60/s ... ticks=3802`; 63.37 s,
4 ticks more than the 3798 of R10): races 1 to 5 are complete and race 6 begins at about 316.8 s of the 330 s, as R10
requires. Two runs per message, one after the other (R2).

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_cold1 --out=results/races_cold1.json

```
BENCH_RESULT valid=true label=races_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=162507 mean_ms=2.0307 median_ms=1.962 p95_ms=2.849 p99_ms=3.341 max_ms=33.285 low1_fps=262.52 hitch33=1 hitch50=0 cpu_ms=0.4877 gpu_ms=0.8918 draw_calls=259.0 primitives=59984.0 hash=9ce9234277b4 out=<outside-res>/races_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm1 --out=results/races_warm1.json

```
BENCH_RESULT valid=true label=races_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=163178 mean_ms=2.0223 median_ms=1.955 p95_ms=2.833 p99_ms=3.326 max_ms=39.155 low1_fps=266.62 hitch33=1 hitch50=0 cpu_ms=0.4874 gpu_ms=0.8943 draw_calls=259.0 primitives=59981.0 hash=9ce9234277b4 out=<outside-res>/races_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm2 --out=results/races_warm2.json

```
BENCH_RESULT valid=true label=races_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=162582 mean_ms=2.0297 median_ms=1.962 p95_ms=2.837 p99_ms=3.325 max_ms=25.188 low1_fps=265.42 hitch33=0 hitch50=0 cpu_ms=0.4894 gpu_ms=0.8934 draw_calls=259.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm3 --out=results/races_warm3.json

```
BENCH_RESULT valid=true label=races_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=162556 mean_ms=2.0301 median_ms=1.96 p95_ms=2.848 p99_ms=3.34 max_ms=45.104 low1_fps=264.81 hitch33=1 hitch50=0 cpu_ms=0.4883 gpu_ms=0.8932 draw_calls=259.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_warm3.json
```

### 5.22 `races_d2` (R18: the race runs at the budget density 2, decided in section 5.19 before they ran)

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_d2_cold1 --out=results/races_d2_cold1.json

```
BENCH_RESULT valid=true label=races_d2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=161628 mean_ms=2.0417 median_ms=1.975 p95_ms=2.854 p99_ms=3.323 max_ms=27.331 low1_fps=266.9 hitch33=0 hitch50=0 cpu_ms=0.4919 gpu_ms=0.9178 draw_calls=261.0 primitives=77640.0 hash=bd729efc1507 out=<outside-res>/races_d2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d2_warm1 --out=results/races_d2_warm1.json

```
BENCH_RESULT valid=true label=races_d2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=160790 mean_ms=2.0524 median_ms=1.987 p95_ms=2.863 p99_ms=3.343 max_ms=23.256 low1_fps=264.48 hitch33=0 hitch50=0 cpu_ms=0.493 gpu_ms=0.9187 draw_calls=261.0 primitives=77640.0 hash=bd729efc1507 out=<outside-res>/races_d2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d2_warm2 --out=results/races_d2_warm2.json

```
BENCH_RESULT valid=true label=races_d2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=161811 mean_ms=2.0394 median_ms=1.968 p95_ms=2.859 p99_ms=3.349 max_ms=24.19 low1_fps=264.25 hitch33=0 hitch50=0 cpu_ms=0.4931 gpu_ms=0.9205 draw_calls=261.0 primitives=77642.0 hash=bd729efc1507 out=<outside-res>/races_d2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix/perf_phase02_fix.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=2 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d2_warm3 --out=results/races_d2_warm3.json

```
BENCH_RESULT valid=true label=races_d2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=2.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=161729 mean_ms=2.0405 median_ms=1.971 p95_ms=2.859 p99_ms=3.345 max_ms=34.962 low1_fps=264.43 hitch33=1 hitch50=0 cpu_ms=0.4903 gpu_ms=0.9205 draw_calls=261.0 primitives=77643.0 hash=bd729efc1507 out=<outside-res>/races_d2_warm3.json
```

### 5.23 `races_debug` (the exported debug build; memory of the process per race, KI-027, KI-061)

$ tools/dev/run_build builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_debug_cold1 --out=results/races_debug_cold1.json

```
BENCH_RESULT valid=true label=races_debug_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=146543 mean_ms=2.2519 median_ms=2.176 p95_ms=3.211 p99_ms=3.757 max_ms=32.098 low1_fps=236.13 hitch33=0 hitch50=0 cpu_ms=0.5066 gpu_ms=0.8913 draw_calls=259.0 primitives=59981.0 hash=9ce9234277b4 out=<outside-res>/races_debug_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm1 --out=results/races_debug_warm1.json

```
BENCH_RESULT valid=true label=races_debug_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=146030 mean_ms=2.2598 median_ms=2.179 p95_ms=3.231 p99_ms=3.802 max_ms=33.724 low1_fps=231.88 hitch33=1 hitch50=0 cpu_ms=0.5079 gpu_ms=0.8922 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm2 --out=results/races_debug_warm2.json

```
BENCH_RESULT valid=true label=races_debug_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=146571 mean_ms=2.2515 median_ms=2.178 p95_ms=3.213 p99_ms=3.757 max_ms=32.776 low1_fps=236.41 hitch33=0 hitch50=0 cpu_ms=0.5066 gpu_ms=0.8921 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix_debug/perf_phase02_fix_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm3 --out=results/races_debug_warm3.json

```
BENCH_RESULT valid=true label=races_debug_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=146535 mean_ms=2.252 median_ms=2.179 p95_ms=3.203 p99_ms=3.771 max_ms=30.721 low1_fps=236.12 hitch33=0 hitch50=0 cpu_ms=0.5074 gpu_ms=0.8927 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm3.json
```

This is the last rendered run of the plan (R16 item 5): every run of section 5 printed `valid=true` and exited 0, so no
run is excluded and no `_warm4` was needed. The diagnostic of section 5.18 is not part of the plan.

## 6. Simulation cost (R11 a; headless editor binary), after the rendered runs

$ tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/step_cost.log

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 5)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=20.70 min=19.15 max=21.86 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=81.18 min=77.56 max=86.51 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=5 usec_per_step_median=69.43 min=68.33 max=71.68 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=20.98 min=19.86 max=21.26 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=82.26 min=80.00 max=83.50 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=5 usec_per_step_median=70.11 min=69.24 max=71.03 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=121 p95=176 max=250 restore_and_replay_usec_median=722 p95=979 max=1288 snapshot_usec_median=59 state_hash_usec_median=170 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=420 p95=640 max=735 restore_and_replay_usec_median=2776 p95=3835 max=4939 snapshot_usec_median=209 state_hash_usec_median=610 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=126 p95=176 max=232 restore_and_replay_usec_median=713 p95=1103 max=2300 snapshot_usec_median=59 state_hash_usec_median=169 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=418 p95=621 max=791 restore_and_replay_usec_median=2744 p95=4201 max=6751 snapshot_usec_median=209 state_hash_usec_median=610 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 1, 3, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3894 did_not_finish=false s=722.95 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[1, 2, 3, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7789 did_not_finish=false s=722.95 hits=14 falls=0
STEP_COST workload=solo_flow racers=1 rate=60 steps_per_run=3622 runs=5 usec_per_step_median=39.26 min=37.61 max=42.24 tick_interval_usec=16667 flow_grants=25 boosts=4 overdrives=1 mini_turbos=1 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=251 p95=451 max=563 restore_and_replay_usec_median=1260 p95=2799 max=3251 snapshot_usec_median=120 state_hash_usec_median=368 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=60 steps_per_run=3622 runs=5 usec_per_step_median=156.65 min=147.92 max=161.65 tick_interval_usec=16667 flow_grants=100 boosts=16 overdrives=4 mini_turbos=4 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=1007 p95=1797 max=2084 restore_and_replay_usec_median=5305 p95=11337 max=12833 snapshot_usec_median=458 state_hash_usec_median=1414 wrong_replays=0
STEP_COST workload=solo_flow racers=1 rate=120 steps_per_run=7243 runs=5 usec_per_step_median=39.24 min=38.12 max=43.47 tick_interval_usec=8333 flow_grants=25 boosts=4 overdrives=1 mini_turbos=1 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=249 p95=449 max=565 restore_and_replay_usec_median=1155 p95=2734 max=3457 snapshot_usec_median=119 state_hash_usec_median=368 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=120 steps_per_run=7243 runs=5 usec_per_step_median=161.95 min=157.04 max=163.55 tick_interval_usec=8333 flow_grants=100 boosts=16 overdrives=4 mini_turbos=4 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=1013 p95=1773 max=2090 restore_and_replay_usec_median=5877 p95=11720 max=13483 snapshot_usec_median=454 state_hash_usec_median=1407 wrong_replays=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Exit status 0; `step_cost.log` of this folder holds this run. The FLOW workloads run the new FLOW race: `steps_per_run`
3622 at 60/s (3802 ticks minus the 180 of the countdown that `skip_countdown` steps untimed) and 7243 at 120/s
(7603 − 360); per racer 25 FLOW grants, 4 boosts, 1 Overdrive and 1 mini-turbo (the counts of section 2.2); every
replay ends in the state of the first run (`wrong_replays=0`). Headless editor-binary numbers (a debug build of the
editor, nothing drawn), not frame times.

## 7. Copy and index of the result files

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --new

Exit status 0. The output (61.4 KB, one `COPIED ... identical=true sha256_equal=true ...` line per file) was kept by
the tool outside the repository and reading it back was denied, so only its first lines are quoted:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix/results *.json files=108 -> bench
COPIED d4_layers_10_flow_fx_cold1.json bytes=22246 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=cold density=4.0 flow_fx=on audio=off audio.driver=<missing> flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=6269d44a609a07bb recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=9/9
COPIED d4_layers_10_flow_fx_warm1.json bytes=22248 identical=true sha256_equal=true [...] density=4.0 flow_fx=on audio=off [...] effects_at_cap=9/9
[...]
```

The same command again, to show the state of every copy:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --new
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix/results *.json files=108 -> bench
SOURCE res://builds/perf_phase02_fix/results *.png files=1 -> captures
SOURCE res://builds/perf_phase02_fix_debug/results *.json files=4 -> bench_debug
SOURCE res://builds/perf_phase02_fix/results/preflight *.json files=1 -> preflight
SOURCE res://builds/perf_phase02_fix_debug/results/preflight *.json files=1 -> preflight
SOURCE res://builds/perf_phase02_fix/results/diag *.json files=3 -> diag
COPY_EXPORTED_RESULTS files=118 copied=0 unchanged=118 failed=0
```

Exit status 0: all 118 files of the builds (108 release runs of the plan, 4 debug runs, the capture, 2 preflight runs,
3 diagnostic runs) are in this folder with the SHA-256 of their source.

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=108 valid=108 invalid=0 unreadable=0 warm_configurations=27 out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/INDEX.md

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench_debug
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=4 valid=4 invalid=0 unreadable=0 warm_configurations=1 out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench_debug/INDEX.md
```

Both exit status 0.

## 8. The tables script (`check_runs.gd` of this folder), first runs (session 3; work in progress)

`check_runs.gd` (the byte copy of section 2.4) adapted to the repair: this folder and the builds `perf_phase02_fix`,
the sweep 0.5 to 4 (R7), no density 8 pairs with entry 2, the R19 runs in `bench/` writing `results/<name>.json`,
`races_d2` (R18; a PROBLEM if the budget density is not 2), R17 per run (drawn at what the racers can show,
inside the measured interval; the benchmark effects and FLOW tunables), R18 (the budget the largest of the nine warm
runs, with the 20 s and the race maxima apart), the R19 titles and the R20 verdict (`_gate`). First run, before the
Phase 02 budget file and entry 3 were regenerated (an excerpt; the rest of the output were PROBLEM lines of the
document check, expected while entry 3 is that of the first campaign):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
DECISION R6 cost_ms=1.783 bound_ms=1.934 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=4 scale1_first_exceeding=-1 scale2_last_inside=2 scale2_first_exceeding=4 budget_density=2
BUDGET_V2 audio.voices_max=5 largest_20s=4 largest_races=5
DECISION R9_5 tool_breaches=61 not_accounted_for=10
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=31 not_accounted_for=1 outcome=breach_stands
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R9.3 density_4_scale2,R19 a Phase 01 quantity grew (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=22 provisional=true
PROBLEM Phase 02 budget file: audio.voices_max is 4.0, the runs give 5.0
PROBLEM table row of a document not in tables.md: [... rows of the first campaign's entry 3 ...]
```

Exit status 1 (the PROBLEM lines of the budget file and of the documents, both still those of the first campaign).
No R17 PROBLEM line: every FLOW-effects run drew every effect at its cap. The open item of R19 item 3 is
`density_4_scale1_warm2` `frame_time_ms.p99` 4.305 ms against the limit 4.165 ms (p99 is not additive, so no
addition accounts for it). After the edits that followed (decision-table rows of R17, R19 and R20, the R18 budget
table, the Phase 02 file on `races_d2` too): `tools/dev/godot --headless --check-only -s ...check_runs.gd` exit 0,
no error line. The tables script has not been run again since those edits.

## 9. Sessions 4 and 5: the Phase 02 budget file, the comparisons, the probe, entry 3 and section 9 composed

No measured run. Every command of this section reads the result files of sections 5 to 7 or the documents; none
changes a result file. Session 4 ran the tables script, the comparison batch, three direct runs of the comparison
tool, the probe and the composer; their console output was not kept, so session 5 ran each of them again on the same
files and this section quotes the output of session 5 (the tables script and the composer are deterministic over
their inputs; the probe rewrote `probe/probe_default.json`).

### 9.1 What session 4 wrote

- **The Phase 02 budget file** `resources/benchmark/budget_phase02_flow_additions.json` (an output of the campaign,
  R18): rewritten from the `BUDGET_V2` lines of the tables script (section 9.2): the budget density 2 of R7, the
  nine warm runs `density_2_scale1_warm1` to `_warm3`, `density_2_scale2_warm1` to `_warm3` and
  `races_d2_warm1` to `_warm3`, 23 limits, each the largest value of those nine runs, `audio.voices_max` 5 (the six
  20 s runs give 4, the three race runs 5), `provisional` true, the source and the conditions in its text. The
  first-campaign file (budget density 4, 20 s runs only, voices 4) is superseded; it was never committed.
  `tests/benchmark/test_bench_budget_phase02.gd`: the text that it requires in `source` is now "density 2" (line
  30), with a comment that names this repair.
- **The tables script, display only** (no verdict, no check changed): `_shown` and `_added` print a p99 row with
  its three decimals (the first version printed 4.305 as "4"); the table "Runs against the budget files" lists the
  Phase 01 rows of `p01_composition`, `d4_p01_composition`, `baseline`, `density_4_scale1` and `density_4_scale2`
  (R12 (b) and R19 item 2).
- **The comparison batch** `compare_batch.gd` (new; section 9.3).
- **The templates** `entry3_template.md` (entry 3 written anew: the gate recorded as blocked, the first campaign
  in section 1.1 as superseded, the sentences of REV-02-PERF-4 corrected in sections 1 and 4.3) and
  `budgets9_template.md` (section 9 of `docs/PERFORMANCE_BUDGETS.md` written anew: R16 to R20, the budget density
  2, five voices, the first campaign in section 9.8 as superseded); `compose_docs.gd` reads this folder.
- Session 4 composed twice and ran the tables script after each (last: `DOCUMENT_CHECK ... rows_not_in_tables=0`,
  `CHECK_RUNS_OK`).

### 9.2 The tables script

Session 5 added one display line, `RUN_GAP_SMALLEST` (the pair of consecutive runs with the smallest computed gap;
no check changed): the gap of -0.198 s lies between `d4_p01_composition_cold1` and `_warm1`. The start of a run is
computed from `run.started_utc`, which `benchmark.gd` takes from `Time.get_datetime_string_from_system(true)` to the
whole second, so each computed start and end can lie up to 1 s before the true one; that is why the check counts an
overlap only below -1 s. The two scene-ready times are 26 s apart, a run length (about 1.1 s to the scene, 5 s of
warm-up, 20 s measured). Entry 3 sections 3 and 15 now say so (they said "not examined").

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9338 mean_ms=2.1421 median_ms=2.07 p95_ms=2.942 p99_ms=3.477 max_ms=5.678 low1_fps=253.87 hitch33=0 hitch50=0 cpu_ms=0.5231 gpu_ms=0.8792 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
HEADLINE_DIAGNOSIS regenerated [the same line with hitch33=0.0 hitch50=0.0]
DECISION R6 cost_ms=1.783 bound_ms=1.934 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=4 scale1_first_exceeding=-1 scale2_last_inside=2 scale2_first_exceeding=4 budget_density=2
BUDGET_V2 flow_effects.nodes=40 largest_20s=40 largest_races=40
BUDGET_V2 flow_effects.instances=496 largest_20s=496 largest_races=496
BUDGET_V2 flow_effects.effects.SparksTier1.instances_at_end=96 largest_20s=96 largest_races=96
BUDGET_V2 flow_effects.effects.SparksTier2.instances_at_end=96 largest_20s=96 largest_races=96
BUDGET_V2 flow_effects.effects.SparksTier3.instances_at_end=96 largest_20s=96 largest_races=96
BUDGET_V2 flow_effects.effects.PipsTier1.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.PipsTier2.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.PipsTier3.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.PipsUnlit.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.Trail.instances_at_end=80 largest_20s=80 largest_races=80
BUDGET_V2 flow_effects.effects.Accent.instances_at_end=80 largest_20s=80 largest_races=80
BUDGET_V2 phase02_additions.flow_effects.multimeshes=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.flow_effects.mesh_surfaces=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.flow_effects.distinct_materials=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.hud_layer.nodes=96 largest_20s=96 largest_races=96
BUDGET_V2 phase02_additions.hud_feedback.nodes=28 largest_20s=28 largest_races=28
BUDGET_V2 phase02_additions.audio.nodes=9 largest_20s=9 largest_races=9
BUDGET_V2 audio.voice_cap=8 largest_20s=8 largest_races=8
BUDGET_V2 audio.voices_max=5 largest_20s=4 largest_races=5
BUDGET_V2 phase02_additions.total.nodes=77 largest_20s=77 largest_races=77
BUDGET_V2 phase02_additions.total.multimesh_instances=496 largest_20s=496 largest_races=496
BUDGET_V2 phase02_additions.total.mesh_surfaces=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.total.distinct_materials=36 largest_20s=36 largest_races=36
DECISION R9_5 tool_breaches=61 not_accounted_for=10
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=31 not_accounted_for=1 outcome=breach_stands
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R9.3 density_4_scale2,R19 a Phase 01 quantity grew (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=557 found_in_entry_3=557 document_rows=623 budgets_section_lines=204 rows_not_in_tables=0
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:112,hitch50:112
RUN_WINDOW first_scene_ready_utc=2026-12-26T08:50:41 last_scene_ready_utc=2026-12-26T10:56:33
RUN_GAP_SMALLEST gap_s=-0.198 earlier=d4_p01_composition_cold1 earlier_started_utc=2026-12-26T09:48:04 earlier_end_computed=1798278509.055 later=d4_p01_composition_warm1 later_started_utc=2026-12-26T09:48:30 later_start_computed=1798278508.857 started_utc_resolution_s=1
RUN_INTEGRITY files=112 problems=0 not_counted=0 log_result_lines=112/112 log_commands=112/112 same_machine_record=112/112 min_gap_between_runs_s=-0.198
CHECK_RUNS_OK
```

Exit status 0 (the second `HEADLINE_DIAGNOSIS` line is shortened here: it differs from the first only by
`hitch33=0.0 hitch50=0.0`, the numbers that `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY` counts). No `PROBLEM` line: R17
holds in every run with the FLOW effects, every result file is complete, valid and logged once with its command.
The verdicts: R6 confirmed (1.783 ms, bound 1.934 ms); R7 budget density 2 (render scale 2.0: density 4 is the
first point that exceeds); R18 the 23 limits of the Phase 02 file equal the runs (`PHASE02_FILE_CHECK`); R9 item 5
61 tool breaches, 10 not accounted for (generated beside R19, unchanged); R19 `breach_stands` (one row of
`density_4_scale1`); **R20 gate=blocked** (R9 item 3 at `density_4_scale2`, and R19). The same output came in the
run before the display line was added, without the `RUN_GAP_SMALLEST` line.

### 9.3 The comparison batch (R12 (a) to (d), R18, R19 item 2)

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/compare_batch.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COMPARE_RUN n=1 rule=R12 (a) entry 2 baseline_warm2 against baseline_warm2 exit=0 verdict=BENCH_COMPARE_OK breached=none
COMPARE_RUN n=2 rule=R12 (a) entry 2 baseline_warm2 against p01_composition_warm2 exit=0 verdict=BENCH_COMPARE_OK breached=none
COMPARE_RUN n=3 rule=R12 (b), R19 item 2: Phase 01 file on p01_composition_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=4 rule=R12 (b), R19 item 2: Phase 01 file on p01_composition_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=5 rule=R12 (b), R19 item 2: Phase 01 file on p01_composition_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=6 rule=R12 (b), R19 item 2: Phase 01 file on d4_p01_composition_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=7 rule=R12 (b), R19 item 2: Phase 01 file on d4_p01_composition_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=8 rule=R12 (b), R19 item 2: Phase 01 file on d4_p01_composition_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=9 rule=R12 (b), R19 item 2: Phase 01 file on baseline_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=10 rule=R12 (b), R19 item 2: Phase 01 file on baseline_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=11 rule=R12 (b), R19 item 2: Phase 01 file on baseline_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=12 rule=R12 (b), R19 item 2: Phase 01 file on density_4_scale1_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=13 rule=R12 (b), R19 item 2: Phase 01 file on density_4_scale1_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=frame_time_ms.p99,render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=14 rule=R12 (b), R19 item 2: Phase 01 file on density_4_scale1_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=15 rule=R12 (b), R19 item 2: Phase 01 file on density_4_scale2_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=frame_time_ms.p99,render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=16 rule=R12 (b), R19 item 2: Phase 01 file on density_4_scale2_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=frame_time_ms.p99,render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=17 rule=R12 (b), R19 item 2: Phase 01 file on density_4_scale2_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=frame_time_ms.p99,render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.mean,render_counts.primitives.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=18 rule=R12 (c): 09 targets on baseline_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=19 rule=R12 (c): 09 targets on baseline_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=20 rule=R12 (c): 09 targets on baseline_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=21 rule=R12 (d), R18: Phase 02 file on baseline_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=22 rule=R12 (d), R18: Phase 02 file on baseline_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=23 rule=R12 (d), R18: Phase 02 file on baseline_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=24 rule=R12 (d), R18: Phase 02 file on density_2_scale1_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=25 rule=R12 (d), R18: Phase 02 file on density_2_scale1_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=26 rule=R12 (d), R18: Phase 02 file on density_2_scale1_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=27 rule=R12 (d), R18: Phase 02 file on density_2_scale2_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=28 rule=R12 (d), R18: Phase 02 file on density_2_scale2_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=29 rule=R12 (d), R18: Phase 02 file on density_2_scale2_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=30 rule=R12 (d), R18: Phase 02 file on races_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=31 rule=R12 (d), R18: Phase 02 file on races_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=32 rule=R12 (d), R18: Phase 02 file on races_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=33 rule=R12 (d), R18: Phase 02 file on races_d2_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=34 rule=R12 (d), R18: Phase 02 file on races_d2_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=35 rule=R12 (d), R18: Phase 02 file on races_d2_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_BATCH runs=35 exit0=20 exit1=15 exit2=0 log=res://development/autonomy/evidence/02-phase02-performance-fix1-1/compare_results.log
```

Exit status 0. `compare_results.log` of this folder holds every line that the tool returned for each of the 35
argument lists, with the command that it stands for and the exit code. **Against the Phase 02 file (R18) all 15
runs are inside (`BENCH_BUDGET_OK limits=23 breaches=0`), the warm race runs too: the breach of REV-02-PERF-1 is
gone, because the limit of voices now comes from runs that include full races at the budget density.** Against
the 09 reference targets the three warm `baseline` runs are inside. Against the Phase 01 file every run that holds
an item of Phase 02 breaches some limits (KI-069; the accounting is R9 item 5 and R19 of the tables, entry 3
section 10.2), and `frame_time_ms.p99` is breached by `density_4_scale1_warm2` and by the three warm runs of
`density_4_scale2` (the R9 item 3 point, not a run of R19).

### 9.4 Three direct runs of the comparison tool

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/baseline_warm2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/baseline_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=9373 hash=9ce9234277b4
condition differs: preset: stress_representative -> stress_flow
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63     2.1339      +0.5039   +30.91
frame_time_ms.median                                    ms      1.558      2.056       +0.498   +31.96
frame_time_ms.p95                                       ms      2.217      2.958       +0.741   +33.42
frame_time_ms.p99                                       ms      2.562      3.546       +0.984   +38.41
frame_time_ms.max                                       ms      4.547      5.911       +1.364      +30
frame_time_ms.mean_fps                                 FPS     613.49     468.63      -144.86   -23.61
frame_time_ms.one_percent_low_fps                      FPS     346.78     242.62      -104.16   -30.04
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.5228      +0.0591   +12.75
render_cpu_ms.p95                                       ms      0.576      0.688       +0.112   +19.44
render_gpu_ms.mean                                      ms     0.8864     0.8864            0        0
render_gpu_ms.p95                                       ms      0.901      0.901            0        0
physics.time_ms.max                                     ms      0.048      0.065       +0.017   +35.42
render_counts.draw_calls.mean                        calls        264        278          +14     +5.3
render_counts.draw_calls.max                         calls        277        304          +27    +9.75
render_counts.primitives.mean                   primitives      60582      62590        +2008    +3.31
render_counts.primitives.max                    primitives      68500      71050        +2550    +3.72
render_counts.objects.mean                         objects        343        404          +61   +17.78
nodes.count.max                                      nodes        482        566          +84   +17.43
colliders.collision_shapes                          shapes         12         12            0        0
colliders.physics_bodies                            bodies          4          4            0        0
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  394166272  403865600     +9699328    +2.46
memory.texture_bytes.max                             bytes  310738944  311001088      +262144    +0.08
memory.buffer_bytes.max                              bytes   30453828   30524748       +70920    +0.23
pipeline_compilations.during_warmup.total        pipelines         74         75           +1    +1.35
pipeline_compilations.during_measurement.total   pipelines          0          2           +2        -
startup.composition_build_ms                            ms    107.224    199.463      +92.239   +86.02
startup.first_frame_ms                                  ms     51.497     53.173       +1.676    +3.25
startup.worst_warmup_frame_ms                           ms      22.94     24.414       +1.474    +6.43
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

Exit status 0; the same lines as run 1 of `compare_results.log` (entry 3 section 13).

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/races_d2_warm1.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/races_d2_warm1.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=races_d2_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=2 quality=high render_scale=1 run_kind=warm frames=160790 hash=bd729efc1507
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
audio.voices_max                                     max 5      5         0      ok
phase02_additions.total.nodes                       max 77     77         0      ok
phase02_additions.total.multimesh_instances        max 496    496         0      ok
phase02_additions.total.mesh_surfaces               max 36     36         0      ok
phase02_additions.total.distinct_materials          max 36     36         0      ok
BENCH_BUDGET_OK limits=23 breaches=0
```

Exit status 0: a full race run at the budget density is inside the Phase 02 file (REV-02-PERF-1).

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/density_4_scale1_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench/density_4_scale1_warm2.json budget=res://resources/benchmark/budget_phase01_stress_corridor.json
budget: Phase 01 stress corridor scene budgets (provisional)
result: label=density_4_scale1_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=4 quality=high render_scale=1 run_kind=warm frames=8486 hash=ac8c13d58936
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165      4.305     -0.14  BREACH
render_counts.draw_calls.mean            max 267        282       -15  BREACH
render_counts.draw_calls.max             max 285        307       -22  BREACH
render_counts.primitives.mean         max 116552     118750     -2198  BREACH
render_counts.primitives.max          max 135392     138022     -2630  BREACH
render_counts.objects.mean               max 346        407       -61  BREACH
composition.distinct_materials            max 55         91       -36  BREACH
composition.mesh_surfaces                max 268        304       -36  BREACH
memory.texture_bytes.max           max 310738944  311001088   -262144  BREACH
memory.video_bytes.max             max 394166272  403865600  -9699328  BREACH
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters             max 10         10         0      ok
composition.particle_count               max 376        376         0      ok
nodes.count.max                          max 482        566       -84  BREACH
colliders.collision_shapes                max 12         12         0      ok
colliders.physics_bodies                   max 4          4         0      ok
BENCH_BUDGET_BREACH limits=17 breaches=11
```

Exit status 1: the run that holds the one row of R19 item 3 that no addition accounts for (`frame_time_ms.p99`
4.305 ms against 4.165 ms; entry 3 section 4.6 item 2). The other ten rows are accounted for by the additions
measured at density 4 (entry 3 section 10.2).

### 9.5 The default Phase 00 composition (a probe, not a measurement)

```
$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=probe_default --out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/probe/probe_default.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_default preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=d95c160cd165 out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/probe/probe_default.json
```

Exit status 0. `probe/probe_default.json` line 326: `"hash": "d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad"`;
lines 505 to 508: `"simulation": "not_built"`, `"hud": "not_built"`, `"flow_fx": "not_built"`, `"audio": "not_built"`.
The default composition (preset `representative`, no argument) keeps the hash that begins `d95c160cd165`, and none
of the Phase 01 or Phase 02 items is built in it. Headless, so nothing is rendered and nothing is measured.

## 10. Sessions 5 and 6: the registers, the test runs, the last composition and the final check

No measured run, and no file of the harness, the game or their data changed (R16 item 2): only documents, this
folder and the handover. No suite reads a document that the repair changed: a search of `tests/**/*.gd` for
`TESTING_GUIDE`, `DEVELOPMENT_STATUS`, `KNOWN_ISSUES`, `BENCHMARKING.md`, `PERFORMANCE_REPORT` and
`PERFORMANCE_BUDGETS` finds comment lines only.

### 10.1 Session 5

- `docs/KNOWN_ISSUES.md`: the dated header note of the repair (count 6 BLOCKED, 9 UNVERIFIED, 34 OPEN, 22 resolved:
  71 entries); KI-070 moved from section C to section E as resolved (R18, five voices, the 15 warm runs inside the
  Phase 02 file; REV-02-PERF-1); KI-071 new in section C (the gate recorded as blocked); one sentence each in
  KI-022, KI-023, KI-027, KI-029, KI-043, KI-064, KI-066 and KI-069, and the numbers of the repair in the section E
  rows of KI-061, KI-062 and KI-063; section G gained a note under its heading and the header "Status on
  2026-12-25", which label it as the dated snapshot of the Phase 01 gate (its rows are not rewritten;
  REV-02-PERF-5); a row of section H for the repair.
- `docs/BENCHMARKING.md`: one dated bullet "Repair `02-phase02-performance-fix1-1`" at the end of section 16.13 (the
  benchmark tunables and the field `effects` of the FLOW race, `CHAIN_THROUGH` and the boost plan of the pilot, a
  race of 3802 ticks, the R17 keys of the record, five voices).
- `tools/dev/import`: exit 0, no `SCRIPT ERROR:` or `Parse Error:` line.
- `tools/dev/run_tests` (after the edits of `docs/KNOWN_ISSUES.md`; the console output of this run was not kept,
  these lines were noted from it): exit 0, `TESTS_LONG held_back=16 included=0`, `TESTS_DURATION run_msec=59773`,
  `TESTS_SUMMARY suites=118 tests=866 failed=0`.

### 10.2 Session 6: import, the default run, the times of the tests and the long run

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

Exit status 0 (the colour codes of the console are left out); no `SCRIPT ERROR:` or `Parse Error:` line.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[118 TEST_SUITE lines, each with failed=0 skipped=0, and their TEST_SUITE_TIME lines]
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=327
[...]
TESTS_SLOWEST rank=1 msec=5426 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4976 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3013 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2996 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=5 msec=2917 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2115 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2114 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1956 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1676 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1479 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59846 since_engine_start_msec=60038
TESTS_INFO passed=866 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=866 failed=0
```

Exit status 0, 0.154 s below 60 s. The only `ERROR:` blocks are the three deliberate probes (`probe error of the
error log test` and `probe error after the log was removed` of `tests/app/test_scripted_race_runs.gd`, and the
missing model scene of `tests/racers/test_racer_visual.gd`; `docs/TESTING_GUIDE.md` sections 2 and 12.2); no
`SCRIPT ERROR:` or `Parse Error:` line.

The margin is small, so every test was timed by the tool of task `02-test-time-budget` (read-only for this repair;
it writes only the file named by `--out`):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/test_times_session6.txt
[the same three probe ERROR blocks and info lines as the default run]
TEST_TIME msec=2519 res://tests/movement/test_no_tunnelling.gd::test_random_cases_hit_exactly_when_the_paths_intersect_at_120_ticks_per_second
TEST_TIME msec=2518 res://tests/race/test_recorded_scripts.gd::test_the_ten_clean_scripts_are_clean_at_120_ticks_per_second
TEST_TIME msec=2390 res://tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error
[...]
TEST_TIMES tests=866 sum_of_tests_msec=55016 run_msec=59708 TESTS_SUMMARY suites=118 tests=866 failed=0
```

Exit status 0; every test with its duration is in `test_times_session6.txt`. The one test that the repair added,
`tests/benchmark/test_bench_flow_corridor.gd::test_the_benchmark_tunables_change_only_the_chain_gap_and_the_effect_clocks`,
takes 3 ms (line 414 of the file); the four other tests of that suite take 47, 23, 7 and 0 ms. So the margin is that
of the tree before the repair (59573, task `02-phase02-performance`) and of the variation between runs, not an
addition of the repair; no saving was made (KI-066). The slowest tests are the regression anchors of the plan
(section 3 item 4: the recorded scripts at both rates, the determinism pins) and the movement suites, which stay in
the default run.

The repair rewrote the four recorded scripts of the FLOW race and added benchmark tunables, so the long run on the
final tree (`docs/TESTING_GUIDE.md` section 1, the time rule of Phase 02):

```
$ tools/dev/run_tests -- --long
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[...]
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=720
[...]
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skilled_vs_safe.gd msec=9909
[...]
TESTS_SLOWEST rank=1 msec=20627 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=9909 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=8578 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4999 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=5 msec=4783 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4554 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=4015 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3436 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=9 msec=2993 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=10 msec=2987 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=0 included=16
TESTS_DURATION run_msec=106496 since_engine_start_msec=106692
TESTS_INFO passed=882 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=882 failed=0
```

Exit status 0; every suite `failed=0`; the same three deliberate `ERROR:` blocks, no `SCRIPT ERROR:` or `Parse
Error:` line. 882 tests: the 881 of the first campaign's long run and the one new test. The long tests that play the
pilot of `tests/flow/skill_run_pilot.gd` (the G2 scripts of `test_skilled_vs_safe.gd`) and the FLOW race of the
corridor for 12 s (`test_a_flow_race_feeds_the_effects_the_hud_and_the_cues`) pass with the changes of the repair.

### 10.3 Session 6: the documents, the last composition and the document check

- `docs/TESTING_GUIDE.md`: a paragraph after the one of task `02-phase02-performance` (the run times of the repair).
- `docs/KNOWN_ISSUES.md`: KI-066 and the section H row of the repair name 59846 and the long run.
- `docs/DEVELOPMENT_STATUS.md`: a new row `02-phase02-performance-fix1-1` after the row of task
  `02-phase02-performance`, which is not rewritten.
- `captures/baseline.png` viewed: the frame at scenario time 6.0 s (tick 360) that entry 3 section 3 describes;
  it is earlier than charge 1 (tick 561), so it does not show the effects at their caps.

The template of entry 3 changed in session 5 (`docs/TESTING_GUIDE.md` in the list of section 1), so entry 3 was
composed again and the tables script run after it:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/compose_docs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COMPOSED document=res://docs/PERFORMANCE_REPORT.md heading_found_before=true kept_chars=142748 kept_sha256=faa466dfdad90925 kept_equal=true original_ended_with_newline=true composed_lines=1422 tables_inserted=40 readback_equal=true
COMPOSED document=res://docs/PERFORMANCE_BUDGETS.md heading_found_before=true kept_chars=33309 kept_sha256=3f88ccb2aff6df5e kept_equal=true original_ended_with_newline=true composed_lines=203 tables_inserted=5 readback_equal=true
COMPOSE_DOCS jobs=2 failed=0 tables_available=40
```

Exit status 0. The kept part of each document is one character longer than at the first composition of the first
campaign (EV3 section 17.3: 142747 and 33308 characters, `heading_found_before=false`): when the heading is not there,
`compose_docs.gd` keeps the whole text and adds one line break before the composed part; when it is there, it keeps
the text up to and including that line break.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[the lines of section 9.2, from HEADLINE_DIAGNOSIS to RUN_GAP_SMALLEST, unchanged; among them:]
DECISION R6 cost_ms=1.783 bound_ms=1.934 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R7 scale1_last_inside=4 scale1_first_exceeding=-1 scale2_last_inside=2 scale2_first_exceeding=4 budget_density=2
BUDGET_V2 audio.voices_max=5 largest_20s=4 largest_races=5
DECISION R9_5 tool_breaches=61 not_accounted_for=10
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=31 not_accounted_for=1 outcome=breach_stands
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R9.3 density_4_scale2,R19 a Phase 01 quantity grew (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=557 found_in_entry_3=557 document_rows=623 budgets_section_lines=204 rows_not_in_tables=0
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:112,hitch50:112
RUN_WINDOW first_scene_ready_utc=2026-12-26T08:50:41 last_scene_ready_utc=2026-12-26T10:56:33
RUN_INTEGRITY files=112 problems=0 not_counted=0 log_result_lines=112/112 log_commands=112/112 same_machine_record=112/112 min_gap_between_runs_s=-0.198
CHECK_RUNS_OK
```

Exit status 0, no `PROBLEM` line: every table row of entry 3 and of section 9 of the budgets is a row of
`tables.md`, and the verdicts are those of section 9.2 (**R20 `gate=blocked`**).

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg
204	0	docs/PERFORMANCE_BUDGETS.md
1442	1	docs/PERFORMANCE_REPORT.md
```

Exit status 0. The budgets document has additions only (the dated section 9); `project.godot` and
`export_presets.cfg` are not listed, so they do not differ from the commit.

```
$ git diff HEAD -U0 -- docs/PERFORMANCE_REPORT.md
diff --git a/docs/PERFORMANCE_REPORT.md b/docs/PERFORMANCE_REPORT.md
index 2408bfe..7133c50 100644
--- a/docs/PERFORMANCE_REPORT.md
+++ b/docs/PERFORMANCE_REPORT.md
@@ -9 +9,2 @@ Section numbers restart in every entry. `docs/PERFORMANCE_BUDGETS.md` cites the
-Its section 8 (the Phase 01 derivation, 2026-12-25) cites the sections of entry 2.
+Its section 8 (the Phase 01 derivation, 2026-12-25) cites the sections of entry 2, and its section 9 (the
+quantities that Phase 02 adds, 2026-12-26) cites the sections of entry 3.
@@ -1458,0 +1460,1440 @@ Lists, not tables: every table of this entry is a table of `EV/tables.md`.
+
+_Note of 2026-12-26, added by task `02-phase02-performance` (KI-063); the entry above is not rewritten and no
[...]
```

Exit status 0. The output (137.3 KB) was kept by the tool outside the repository and reading it back was denied, so
only its first lines are quoted. The two hunks shown account for every changed line that `--numstat` counts (2 + 1440
= 1442 added, 1 removed), so there is no other hunk: the preamble sentence of line 9 (outside every entry) and the
lines appended after the last line of entry 2 (the dated note of KI-063 and entry 3). **Entry 2 changes only by the
dated note.**

### 10.4 The final check, after the last edit of a document (session 6)

The supervisor's two commands, in its order, after every edit of sections 10.1 to 10.3 (the edits that follow this
section only write its numbers into `docs/DEVELOPMENT_STATUS.md`, `docs/TESTING_GUIDE.md` and `docs/KNOWN_ISSUES.md`,
which no suite reads):

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[...the same lines as in section 10.2...]
[ DONE ] loading_editor_layout
```

Exit status 0; no `SCRIPT ERROR:` or `Parse Error:` line.

```
$ tools/dev/run_tests
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[118 TEST_SUITE lines, each with failed=0 skipped=0, and their TEST_SUITE_TIME lines]
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=336
[...]
TESTS_SLOWEST rank=1 msec=5394 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4915 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2988 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2983 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2874 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2110 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2080 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1938 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1729 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1503 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59525 since_engine_start_msec=59715
TESTS_INFO passed=866 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=866 failed=0
```

Exit status 0, 0.475 s below 60 s; the only `ERROR:` blocks are the three deliberate probes of section 10.2; no
`SCRIPT ERROR:` or `Parse Error:` line. **`run_msec` of the repair:** before 59573 (the final tree of task
`02-phase02-performance`; the repair made no run before its first change), 59660 on the way (a hygiene failure,
fixed), on the final tree 59773 (session 5), 59846 and 59525 (session 6); the timed run of section 10.2 59708; the
long run 106496.

### 10.5 A read of the effects code for the follow-up of KI-071 (no file changed, no run)

`scripts/racers/racer_effects.gd` (read only; outside every change of this repair): `_draw_model` (lines 120 to 184)
fills each MultiMesh every frame with two calls per live particle (`set_instance_transform` and
`set_instance_color`) and several calls of the model per particle (`spark_fade`, `spark_tier`, `spark_position`,
`trail_fade`, `trail_place`, `trail_source`, `accent_fade`, `accent_place`), for each of the four racers; at the caps
a racer has at most 67 live instances at once (24 sparks over the three tiers, 3 pips, 20 trail, 20 accent) of the
124 that are made for it, so a frame at the caps makes up to about 536 such instance calls for the four racers. `_add_instances` (lines 209 to 227) gives every effect an unshaded,
alpha-blended, double-sided material, and `cast_shadow` is already off. A candidate for the CPU part: one
`PackedFloat32Array` per MultiMesh per frame, handed over once through `MultiMesh.buffer` (a member of the 4.8 API:
`.godot/engine_docs/doc/classes/MultiMesh.xml` line 87). The GPU part under the proxy (alpha-blended quads, the trail
of the followed racer near the camera in `captures/baseline.png`) is not separated; no profiler (KI-006). These are
candidates for the follow-up task, not measurements.

## 11. Session 7 (2026-12-26): the KI-071 change and its diagnostic (no run of a campaign)

Why: R20 recorded the gate as blocked (R9 item 3 at `density_4_scale2`, R19 at `density_4_scale1`; KI-071). R9 says
that a breach is fixed inside the scope of the task (effect caps, update rules, simulation cost) and measured
again, or the gate stays blocked. This session made the update of the FLOW effects cheaper (an update rule; no cap,
clock, count or simulation value changes) and checked with a diagnostic build, before any new campaign, whether
the change brings the two points inside. The campaign that measures it follows the rules of section 12.

### 11.1 The change

- `scripts/racers/racer_effects_model.gd`: `write_instances(tier_colors, source_colors)` writes the instance data of
  the live sparks (one buffer per tier), streaks and bands into buffers of the model, `STRIDE` = 16 floats per
  instance (a `Transform3D` in the layout of `MultiMesh.buffer`, then the colour), with the values that the getters
  of each particle give (`spark_position`, `trail_place`, ...); a streak or band that keeps its instance from the
  frame before only gets its alpha again. Read by `get_spark_data`, `get_sparks_written`, `get_trail_data`,
  `get_trail_written`, `get_accent_data`, `get_accent_written`. Emission, clocks, pools, caps and the per-particle
  getters are unchanged.
- `scripts/racers/racer_effects.gd`: `_draw_model` hands each multimesh that draws sparks, streaks or bands one
  buffer per frame (`MultiMesh.buffer`) instead of two calls of the rendering server per instance; the pips keep
  their calls per instance; `_add_instances` writes the colour of instance 0 once, so that the rendering server
  keeps the data on the CPU too and bounds the multimesh by its drawn instances, as with the calls per instance.
- `tests/racers/test_racer_effects.gd`: `check_instance_data` (the written data equals, float for float, the rows
  built from the getters, which the drawing handed over before) every 300 frames of the scripted 60 s race, after
  each tier case and after the Overdrive case; the drawn streaks and bands are the instances written.
- `tests/racers/probe_effects_cost.gd`: a rendered probe (not a suite): four `RacerEffects` with the benchmark
  effects at their caps (a skid of charge 1, then 2 with a boost, then 3 with an Overdrive, 1/450 s per frame),
  `show_frame` of the four timed per frame; at four frames the drawn count, the data and the bounds of every
  multimesh are hashed.

### 11.2 The probe before and after the change (editor binary, rendered, D3D12)

$ tools/dev/capture res://tests/racers/probe_effects_cost.gd --disable-vsync -- --label=before_ki071

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

EFFECTS_CHECKPOINT label=before_ki071 frame=400 drawn=[96, 0, 0, 4, 0, 0, 8, 80, 0] data_hash=94f5aae4 bounds_hash=3bc1b35f
EFFECTS_CHECKPOINT label=before_ki071 frame=1250 drawn=[0, 96, 0, 0, 8, 0, 4, 80, 0] data_hash=9d560719 bounds_hash=d5727e2c
EFFECTS_CHECKPOINT label=before_ki071 frame=2350 drawn=[0, 0, 96, 0, 0, 12, 0, 80, 80] data_hash=2c4ccef4 bounds_hash=bfc7757
EFFECTS_CHECKPOINT label=before_ki071 frame=3290 drawn=[0, 0, 96, 0, 0, 12, 0, 80, 80] data_hash=68ec31c2 bounds_hash=907f774b
EFFECTS_COST label=before_ki071 racers=4 frames=3000 mean_usec=569.1 median_usec=518 p99_usec=1049 max_usec=1826 engine=4.8-stable (steam) debug_build=true
```

$ tools/dev/capture res://tests/racers/probe_effects_cost.gd --disable-vsync -- --label=after_ki071

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

EFFECTS_CHECKPOINT label=after_ki071 frame=400 drawn=[96, 0, 0, 4, 0, 0, 8, 80, 0] data_hash=94f5aae4 bounds_hash=3bc1b35f
EFFECTS_CHECKPOINT label=after_ki071 frame=1250 drawn=[0, 96, 0, 0, 8, 0, 4, 80, 0] data_hash=9d560719 bounds_hash=d5727e2c
EFFECTS_CHECKPOINT label=after_ki071 frame=2350 drawn=[0, 0, 96, 0, 0, 12, 0, 80, 80] data_hash=2c4ccef4 bounds_hash=bfc7757
EFFECTS_CHECKPOINT label=after_ki071 frame=3290 drawn=[0, 0, 96, 0, 0, 12, 0, 80, 80] data_hash=68ec31c2 bounds_hash=907f774b
EFFECTS_COST label=after_ki071 racers=4 frames=3000 mean_usec=244.0 median_usec=273 p99_usec=377 max_usec=703 engine=4.8-stable (steam) debug_build=true
```

Both exit 0. At all four frames the drawn counts, the hash of the drawn data and the hash of the bounds are equal:
the renderer receives the same instances. The four racers' `show_frame` costs 244.0 µs instead of 569.1 µs on the
mean of 3000 frames and 377 instead of 1049 µs at p99 (editor binary, which runs scripts slower than a release
build; a probe, not a measurement of a table).

### 11.3 Tests

- `tools/dev/run_tests -- --filter=effects` (before the new check was added): exit 0, `TESTS_SUMMARY suites=4 tests=6
  failed=0` (`test_bench_flow_corridor.gd` 443 ms, `test_racer_effects.gd` 358 ms, `test_boost_view.gd` 327 ms,
  `test_bench_stress_corridor.gd` 196 ms).
- `tools/dev/run_tests -- --filter=test_racer_effects` (with the new check): exit 0, `TEST_SUITE
  res://tests/racers/test_racer_effects.gd tests=3 failed=0 skipped=0`, `msec=364`, `TESTS_SUMMARY suites=1 tests=3
  failed=0`.
- `tools/dev/run_tests`: exit 0, `TESTS_LONG held_back=16 included=0`, `TESTS_DURATION run_msec=59656
  since_engine_start_msec=59848`, `TESTS_INFO passed=866 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY
  suites=118 tests=866 failed=0`; slowest `test_recorded_scripts.gd` 5456 ms; `test_racer_effects.gd` 269 ms. The
  only `ERROR:` blocks are the three deliberate probes (`test_scripted_race_runs.gd` twice, `test_racer_visual.gd`
  once), as in section 10; no `SCRIPT ERROR:` or `Parse Error:` line.

### 11.4 The diagnostic build and its runs (not a campaign; no table)

`builds/diag_ki071/README.txt` written first.

`tools/dev/godot --headless --export-release "Windows Desktop" builds/diag_ki071/diag_ki071.exe` — exit 0; 88.8 KB
of output kept by the tool outside the repository; its first lines: the banner `Godot Engine
v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem` `[ DONE ]`, `update_scripts_classes | RacerEffects`,
`update_scripts_classes | RacerEffectsModel`, `savepack | Started Packing (102 steps)`, `Storing File:
res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`, `...-racer_effects.res`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, `...-feedback_cues.res`.

The arguments are those of `density_4_scale2` and `density_4_scale1` (warm runs; files in `results/diag_ki071/`):

$ tools/dev/run_build builds/diag_ki071/diag_ki071.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_ki071_d4s2_warm1 --out=results/diag_ki071/diag_ki071_d4s2_warm1.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_ki071_d4s2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6158 mean_ms=3.2483 median_ms=3.17 p95_ms=3.759 p99_ms=4.08 max_ms=6.37 low1_fps=231.09 hitch33=0 hitch50=0 cpu_ms=0.516 gpu_ms=2.7927 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/diag_ki071_d4s2_warm1.json
```

$ tools/dev/run_build builds/diag_ki071/diag_ki071.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_ki071_d4s2_warm2 --out=results/diag_ki071/diag_ki071_d4s2_warm2.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_ki071_d4s2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6116 mean_ms=3.2703 median_ms=3.195 p95_ms=3.756 p99_ms=4.011 max_ms=4.981 low1_fps=233.41 hitch33=0 hitch50=0 cpu_ms=0.5194 gpu_ms=2.8119 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/diag_ki071_d4s2_warm2.json
```

$ tools/dev/run_build builds/diag_ki071/diag_ki071.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_ki071_d4s2_warm3 --out=results/diag_ki071/diag_ki071_d4s2_warm3.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_ki071_d4s2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6074 mean_ms=3.2932 median_ms=3.218 p95_ms=3.767 p99_ms=4.064 max_ms=5.328 low1_fps=231.95 hitch33=0 hitch50=0 cpu_ms=0.5218 gpu_ms=2.8334 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/diag_ki071_d4s2_warm3.json
```

$ tools/dev/run_build builds/diag_ki071/diag_ki071.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_ki071_d4s1_warm1 --out=results/diag_ki071/diag_ki071_d4s1_warm1.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_ki071_d4s1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9901 mean_ms=2.0203 median_ms=1.954 p95_ms=2.753 p99_ms=3.216 max_ms=5.233 low1_fps=273.09 hitch33=0 hitch50=0 cpu_ms=0.5173 gpu_ms=0.9535 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/diag_ki071_d4s1_warm1.json
```

$ tools/dev/run_build builds/diag_ki071/diag_ki071.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_ki071_d4s1_warm2 --out=results/diag_ki071/diag_ki071_d4s1_warm2.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_ki071_d4s1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9918 mean_ms=2.0168 median_ms=1.939 p95_ms=2.77 p99_ms=3.262 max_ms=5.149 low1_fps=271.34 hitch33=0 hitch50=0 cpu_ms=0.5147 gpu_ms=0.9542 draw_calls=282.0 primitives=118745.0 hash=ac8c13d58936 out=<outside-res>/diag_ki071_d4s1_warm2.json
```

$ tools/dev/run_build builds/diag_ki071/diag_ki071.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=diag_ki071_d4s1_warm3 --out=results/diag_ki071/diag_ki071_d4s1_warm3.json

```
DIAG_RESULT (printed as BENCH_RESULT) valid=true label=diag_ki071_d4s1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9896 mean_ms=2.0212 median_ms=1.953 p95_ms=2.757 p99_ms=3.247 max_ms=5.515 low1_fps=269.72 hitch33=0 hitch50=0 cpu_ms=0.5152 gpu_ms=0.9575 draw_calls=282.0 primitives=118743.0 hash=ac8c13d58936 out=<outside-res>/diag_ki071_d4s1_warm3.json
```

(Each was printed by the build as `BENCH_RESULT ...`; its first word is written `DIAG_RESULT (printed as
BENCH_RESULT)` here, as in section 5.18, so that no tables script counts it.) All six exit 0. Copied:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=diag_ki071
SOURCE res://builds/diag_ki071/results/diag_ki071 *.json files=6 -> diag_ki071
COPIED diag_ki071_d4s1_warm1.json bytes=22601 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm density=4.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=6269d44a609a07bb recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=9/9
COPIED diag_ki071_d4s1_warm2.json bytes=22599 identical=true sha256_equal=true [...the same facts...] effects_at_cap=9/9
COPIED diag_ki071_d4s1_warm3.json bytes=22601 identical=true sha256_equal=true [...] effects_at_cap=9/9
COPIED diag_ki071_d4s2_warm1.json bytes=22634 identical=true sha256_equal=true [...] effects_at_cap=9/9
COPIED diag_ki071_d4s2_warm2.json bytes=22641 identical=true sha256_equal=true [...] effects_at_cap=9/9
COPIED diag_ki071_d4s2_warm3.json bytes=22635 identical=true sha256_equal=true [...] effects_at_cap=9/9
COPY_EXPORTED_RESULTS files=6 copied=6 unchanged=0 failed=0
```

Exit 0 (the tool gained the sources of section 12 at the same time; `[...]`: every file printed the same facts as the
first, `simulation.state_hash=6269d44a609a07bb` and `simulation.hits=0.0` included). What the diagnostic shows
(medians of three warm runs; campaign 1 of this repair from tables.md and section 5.18):

| Density 4 | p99 ms | mean ms | render GPU ms | render CPU ms | draw calls | primitives |
|---|---|---|---|---|---|---|
| render scale 2.0, campaign 1 (`density_4_scale2`) | 4.202 (4.173–4.384) | 3.3886 | 2.9202 | 0.5195 | 282 | 118,750 |
| render scale 2.0, campaign 1 build without the FLOW effects (5.18) | 4.019 (3.963–4.085) | 3.2889 | 2.8141 | 0.485 | 270 | 116,732 |
| render scale 2.0, diagnostic build with the change | 4.064 (4.011–4.080) | 3.2703 | 2.8119 | 0.5194 | 282 | 118,750 |
| render scale 1.0, campaign 1 (`density_4_scale1`) | 4.041 (3.733–4.305) | 2.1968 | 0.9584 | 0.5371 | 282 | 118,750 |
| render scale 1.0, diagnostic build with the change | 3.247 (3.216–3.262) | 2.0203 | 0.9542 | 0.5152 | 282 | 118,750 |

With the change both points are below 4.165 ms in every warm run (render scale 2.0 by 0.101 ms at the median; render
scale 1.0 by 0.918 ms), with the same draw calls, primitives, effects at their caps (9/9) and end hash. The render GPU
time at render scale 2.0 with the FLOW effects is now at the level measured without them (2.8119 against 2.8141
ms): the 0.11 ms of section 5.18 came with the update by calls per instance, not with the drawn pixels; which part
of the renderer spent it (uploads of the many dirty multimeshes, their bounds, or waits) is not separated (no
profiler, KI-006): unverified. The diagnostic judges nothing: these runs come from a build of no campaign, in
another session, and enter no table. They decide only that the change is worth a campaign; section 12 sets its
rules before it is exported.

## 12. The rule of the second repair campaign, written before its export and its first measured run

Written on 2026-12-26 in session 7, after section 11 and before any build of this campaign was exported or any run
of it was measured. R1 to R14 (`EV3/COMMANDS.md` section 7) and R16 to R20 (section 3) apply unchanged unless R21
changes them. Nothing below changes a target, a budget or a number of sections 1 to 8 of
`docs/PERFORMANCE_BUDGETS.md`, a limit of the Phase 00 or Phase 01 budget files, a count of the corridor, a preset or a
metric definition.

**R21 The second repair campaign.**
1. Why: section 11 changed code of the game (`scripts/racers/racer_effects.gd`, `racer_effects_model.gd`) after the
   export of R16 item 2, so by that item both builds are exported again and every run is repeated. The 112 result
   files of the first repair campaign (`bench/`, `bench_debug/`, `preflight/`, `captures/`) stay unchanged; entry 3
   quotes them only as the superseded first repair campaign, beside the superseded first campaign of EV3. The
   diagnostic runs (`diag/` of section 5.18, `diag_ki071/` of section 11) enter no table.
2. Builds: `builds/perf_phase02_fix2/perf_phase02_fix2.exe` (release) and
   `builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe` (debug, the labelled memory source of R10), exported
   from this tree after the last change of the harness, the game and their data and before the first measured run,
   with the engine command of A-042 (as for R16: `tools/dev/export` was denied to this repair). The freeze of R16
   item 2 applies to them: if a file of the harness, the game or their data must change after this export, both
   builds are exported again and every run is repeated.
3. Files: as R16 item 4, into the folders `bench2/`, `bench2_debug/`, `preflight2/` and `captures2/` of this folder
   (the sources of `copy_exported_results.gd` named in section 11.4). The labels and `--out=results/<label>.json`
   of R16 stay as they are (each build writes into its own `results/` folder).
4. Log: every run of this campaign is logged once in section 13 of this log (`$ <command>` and its `BENCH_RESULT`
   line), in the form of section 5. Because the labels repeat those of section 5, the tables script pairs the
   files of `bench2/` and `bench2_debug/` with the lines of section 13 alone.
5. Plan, order, conditions, validity, configurations and run counts: R16 item 5 with R4, R7, R10, R18 and R19,
   unchanged: the sweeps follow R7 (at render scale 2.0 up to the first point that does not stay inside or density
   64; at render scale 1.0 up to the last density run at render scale 2.0); the budget density is that of R7 in
   this campaign; `races_d<bd>` runs at it, decided from the two sweeps of this campaign before it runs.
6. The Phase 02 budget file: derived again by R18 from the warm runs of this campaign at its budget density, as the
   first measured budget of Phase 02; the values derived from the first repair campaign stay visible in section 9
   of `docs/PERFORMANCE_BUDGETS.md` as superseded. The limits of the Phase 00 and Phase 01 files and sections 1 to 8
   of that document are not touched.
7. The step cost of R11 (a) is measured again after the rendered runs of this campaign
   (`--out=<EV>/step_cost2.log`).
8. Tools: `check_runs.gd`, `compose_docs.gd`, `compare_batch.gd` and the templates of this folder are adapted to
   the new folders, builds and log section before their first run on this campaign; their outputs on the first
   repair campaign stay in sections 8 to 10 of this log.
9. Verdict: R20 on this campaign alone. If the gate is blocked again, it is recorded as blocked with the evidence
   of this campaign and the repair reports partial or blocked, not complete. No limit, budget, target or count of
   the corridor is changed to pass.

## 13. The second repair campaign (R21): builds, preflight and the measured runs

### 13.0 Session 7: the builds and the preflight

`builds/perf_phase02_fix2/README.txt` and `builds/perf_phase02_fix2_debug/README.txt` written first (folders of
their own, no `override.cfg`). No file of the harness, the game or their data was changed after section 11; the
last edits before the export were this log, `copy_exported_results.gd` of this folder and the two READMEs.

`tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02_fix2/perf_phase02_fix2.exe` —
exit 0; 88.4 KB of output kept by the tool outside the repository; its first lines: the banner `Godot Engine
v4.8.stable.steam.6b1d9928d`, `first_scan_filesystem` `[ DONE ]`, `savepack | Started Packing (102 steps)`, `Storing
File: res://.godot/imported/placeholder_racer.glb-22919fcd79cb4d47cf7c6d7d96599d20.scn`, `...-racer_effects.res`,
`res://assets/environments/stress_corridor/crowd_figure.gdshader`, `...-feedback_cues.res`,
`res://resources/benchmark/budget_09_reference_targets.json`, `budget_phase00_greybox_scene.json`,
`budget_phase01_stress_corridor.json`, `budget_phase02_flow_additions.json` (packed as data; only the comparison
tool of the editor binary reads a budget file, so the Phase 02 file derived after the runs (R21 item 6) changes no
run, as in section 4).

`tools/dev/godot --headless --export-debug "Windows Desktop" builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe`
— exit 0; 88.4 KB kept outside the repository; the same first lines.

Files (`ls -la builds/perf_phase02_fix2 builds/perf_phase02_fix2_debug`): `perf_phase02_fix2.exe` 104,544,768 bytes,
`perf_phase02_fix2.pck` 2,495,744, `README.txt` 510; `perf_phase02_fix2_debug.exe` 98,569,728,
`perf_phase02_fix2_debug.console.exe` 193,225, `perf_phase02_fix2_debug.pck` 2,495,744, `README.txt` 419 (all
2026-12-26 14:25). `git diff HEAD --stat -- project.godot export_presets.cfg` — exit 0, no output.

Preflight (not measurements; files in `preflight2/`, no table):

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_release --out=results/preflight/preflight_release.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

PREFLIGHT_RESULT (printed as BENCH_RESULT) valid=true label=preflight_release preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1402 mean_ms=2.1404 median_ms=1.755 p95_ms=3.079 p99_ms=4.758 max_ms=57.337 low1_fps=49.43 hitch33=1 hitch50=1 cpu_ms=0.5314 gpu_ms=1.0288 draw_calls=265.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_release.json
```

$ tools/dev/run_build builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=3 --run-kind=warm --label=preflight_debug --out=results/preflight/preflight_debug.json

```
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

PREFLIGHT_RESULT (printed as BENCH_RESULT) valid=true label=preflight_debug preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=1327 mean_ms=2.2608 median_ms=1.882 p95_ms=3.321 p99_ms=6.476 max_ms=36.364 low1_fps=51.29 hitch33=1 hitch50=0 cpu_ms=0.5526 gpu_ms=1.0402 draw_calls=265.0 primitives=54288.0 hash=9ce9234277b4 out=<outside-res>/preflight_debug.json
```

(The first word of each line is written `PREFLIGHT_RESULT (printed as BENCH_RESULT)` here, so that the tables
script, which pairs the `BENCH_RESULT` lines of section 13 with the files of `bench2/` and `bench2_debug/`, does not
count them; the first 3 s include the start, hence the hitch.) Copied:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=preflight2
SOURCE res://builds/perf_phase02_fix2/results/preflight *.json files=1 -> preflight2
COPIED preflight_release.json bytes=22263 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm density=1.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=00ccb8d9a693900b recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=0/9
SOURCE res://builds/perf_phase02_fix2_debug/results/preflight *.json files=1 -> preflight2
COPIED preflight_debug.json bytes=22385 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=warm density=1.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=00ccb8d9a693900b recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=0/9
COPY_EXPORTED_RESULTS files=2 copied=2 unchanged=0 failed=0
```

Exit 0. Both builds carry the benchmark tunables and effects and end the 3 s run with the state hash of the first
repair campaign's preflight (`00ccb8d9a693900b`, section 4).

### 13.1 The measured runs (exported release build `perf_phase02_fix2` unless stated)

Each run: `$ <command>` and its `BENCH_RESULT` line, once, in the order of R16 item 5. Command form as section 5 with
the executable `builds/perf_phase02_fix2/perf_phase02_fix2.exe` (cold runs add `--clear-shader-cache` before ` --`).
Every run below exited 0 and printed, before that line, the banner `Godot Engine v4.8.stable.official.6b1d9928d -
https://godotengine.org` and the device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce
RTX 3080 Ti`, and nothing else, unless a deviation is stated at the run.

#### 13.1.1 `baseline`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=baseline_cold1 --out=results/baseline_cold1.json

```
BENCH_RESULT valid=true label=baseline_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9962 mean_ms=2.0077 median_ms=1.939 p95_ms=2.751 p99_ms=3.152 max_ms=5.725 low1_fps=280.76 hitch33=0 hitch50=0 cpu_ms=0.5121 gpu_ms=0.8804 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm1 --out=results/baseline_warm1.json

```
BENCH_RESULT valid=true label=baseline_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9904 mean_ms=2.0196 median_ms=1.953 p95_ms=2.763 p99_ms=3.193 max_ms=5.067 low1_fps=278.24 hitch33=0 hitch50=0 cpu_ms=0.5141 gpu_ms=0.8873 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm2 --out=results/baseline_warm2.json

```
BENCH_RESULT valid=true label=baseline_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9893 mean_ms=2.0217 median_ms=1.961 p95_ms=2.741 p99_ms=3.1 max_ms=5.224 low1_fps=285.0 hitch33=0 hitch50=0 cpu_ms=0.5164 gpu_ms=0.8911 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=baseline_warm3 --out=results/baseline_warm3.json --capture=results/baseline.png

```
BENCH_RESULT valid=true label=baseline_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9773 mean_ms=2.0465 median_ms=1.969 p95_ms=2.824 p99_ms=3.294 max_ms=8.307 low1_fps=259.96 hitch33=0 hitch50=0 cpu_ms=0.5277 gpu_ms=0.893 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/baseline_warm3.json
```

#### 13.1.2 `p01_composition`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=p01_composition_cold1 --out=results/p01_composition_cold1.json

```
BENCH_RESULT valid=true label=p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12091 mean_ms=1.6543 median_ms=1.573 p95_ms=2.296 p99_ms=2.691 max_ms=5.784 low1_fps=317.97 hitch33=0 hitch50=0 cpu_ms=0.4686 gpu_ms=0.8851 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm1 --out=results/p01_composition_warm1.json

```
BENCH_RESULT valid=true label=p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12026 mean_ms=1.6631 median_ms=1.58 p95_ms=2.3 p99_ms=2.686 max_ms=5.748 low1_fps=329.2 hitch33=0 hitch50=0 cpu_ms=0.4701 gpu_ms=0.8887 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm2 --out=results/p01_composition_warm2.json

```
BENCH_RESULT valid=true label=p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12029 mean_ms=1.6628 median_ms=1.586 p95_ms=2.291 p99_ms=2.651 max_ms=4.696 low1_fps=338.4 hitch33=0 hitch50=0 cpu_ms=0.4706 gpu_ms=0.8926 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=p01_composition_warm3 --out=results/p01_composition_warm3.json

```
BENCH_RESULT valid=true label=p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11951 mean_ms=1.6737 median_ms=1.581 p95_ms=2.304 p99_ms=2.752 max_ms=29.113 low1_fps=270.72 hitch33=0 hitch50=0 cpu_ms=0.4703 gpu_ms=0.8939 draw_calls=265.0 primitives=60604.0 hash=9ce9234277b4 out=<outside-res>/p01_composition_warm3.json
```

#### 13.1.3 `layers_1_track`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_1_track_cold1 --out=results/layers_1_track_cold1.json

```
BENCH_RESULT valid=true label=layers_1_track_cold1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=23519 mean_ms=0.8504 median_ms=0.816 p95_ms=1.096 p99_ms=1.301 max_ms=2.579 low1_fps=671.07 hitch33=0 hitch50=0 cpu_ms=0.1983 gpu_ms=0.6082 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm1 --out=results/layers_1_track_warm1.json

```
BENCH_RESULT valid=true label=layers_1_track_warm1 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23605 mean_ms=0.8473 median_ms=0.815 p95_ms=1.098 p99_ms=1.275 max_ms=2.206 low1_fps=704.27 hitch33=0 hitch50=0 cpu_ms=0.1964 gpu_ms=0.6147 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm2 --out=results/layers_1_track_warm2.json

```
BENCH_RESULT valid=true label=layers_1_track_warm2 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23633 mean_ms=0.8463 median_ms=0.815 p95_ms=1.097 p99_ms=1.254 max_ms=1.812 low1_fps=733.55 hitch33=0 hitch50=0 cpu_ms=0.1948 gpu_ms=0.623 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_1_track_warm3 --out=results/layers_1_track_warm3.json

```
BENCH_RESULT valid=true label=layers_1_track_warm3 preset=stress_flow layers=track density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=23394 mean_ms=0.8549 median_ms=0.823 p95_ms=1.11 p99_ms=1.264 max_ms=2.056 low1_fps=714.41 hitch33=0 hitch50=0 cpu_ms=0.1995 gpu_ms=0.6253 draw_calls=62.0 primitives=28567.0 hash=802bc7782097 out=<outside-res>/layers_1_track_warm3.json
```

#### 13.1.4 `layers_2_facades`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_2_facades_cold1 --out=results/layers_2_facades_cold1.json

```
BENCH_RESULT valid=true label=layers_2_facades_cold1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19535 mean_ms=1.0238 median_ms=0.979 p95_ms=1.381 p99_ms=1.572 max_ms=2.243 low1_fps=589.75 hitch33=0 hitch50=0 cpu_ms=0.2415 gpu_ms=0.7966 draw_calls=102.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm1 --out=results/layers_2_facades_warm1.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm1 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19005 mean_ms=1.0524 median_ms=0.999 p95_ms=1.418 p99_ms=1.685 max_ms=2.482 low1_fps=538.94 hitch33=0 hitch50=0 cpu_ms=0.2482 gpu_ms=0.806 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm2 --out=results/layers_2_facades_warm2.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm2 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19179 mean_ms=1.0428 median_ms=0.999 p95_ms=1.412 p99_ms=1.579 max_ms=2.538 low1_fps=565.52 hitch33=0 hitch50=0 cpu_ms=0.2411 gpu_ms=0.8144 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_2_facades_warm3 --out=results/layers_2_facades_warm3.json

```
BENCH_RESULT valid=true label=layers_2_facades_warm3 preset=stress_flow layers=track,facades density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19139 mean_ms=1.045 median_ms=1.004 p95_ms=1.41 p99_ms=1.546 max_ms=2.319 low1_fps=581.66 hitch33=0 hitch50=0 cpu_ms=0.2445 gpu_ms=0.8203 draw_calls=103.0 primitives=44079.0 hash=6a8ae9196e84 out=<outside-res>/layers_2_facades_warm3.json
```

#### 13.1.5 `layers_3_crowd`

(Session 8 starts here. Before its first run: `find scripts scenes resources assets tests/flow/skill_run_pilot.gd
-newer builds/perf_phase02_fix2/perf_phase02_fix2.pck -type f` — exit 0, no output: no file of the harness, the game
or their data changed after the export of section 13.0.)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_3_crowd_cold1 --out=results/layers_3_crowd_cold1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_cold1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=19573 mean_ms=1.0218 median_ms=0.98 p95_ms=1.351 p99_ms=1.479 max_ms=2.311 low1_fps=625.13 hitch33=0 hitch50=0 cpu_ms=0.2554 gpu_ms=0.794 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm1 --out=results/layers_3_crowd_warm1.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm1 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19393 mean_ms=1.0313 median_ms=0.991 p95_ms=1.355 p99_ms=1.486 max_ms=2.259 low1_fps=630.83 hitch33=0 hitch50=0 cpu_ms=0.2579 gpu_ms=0.805 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm2 --out=results/layers_3_crowd_warm2.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm2 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19291 mean_ms=1.0368 median_ms=0.993 p95_ms=1.385 p99_ms=1.566 max_ms=3.025 low1_fps=547.58 hitch33=0 hitch50=0 cpu_ms=0.256 gpu_ms=0.8098 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_3_crowd_warm3 --out=results/layers_3_crowd_warm3.json

```
BENCH_RESULT valid=true label=layers_3_crowd_warm3 preset=stress_flow layers=track,facades,crowd density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=19194 mean_ms=1.042 median_ms=0.999 p95_ms=1.393 p99_ms=1.532 max_ms=2.703 low1_fps=586.52 hitch33=0 hitch50=0 cpu_ms=0.2581 gpu_ms=0.8182 draw_calls=116.0 primitives=45700.0 hash=e0e40e0cf9b0 out=<outside-res>/layers_3_crowd_warm3.json
```

#### 13.1.6 `layers_4_skyline`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_4_skyline_cold1 --out=results/layers_4_skyline_cold1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_cold1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=18653 mean_ms=1.0722 median_ms=1.025 p95_ms=1.416 p99_ms=1.594 max_ms=2.881 low1_fps=572.34 hitch33=0 hitch50=0 cpu_ms=0.2753 gpu_ms=0.8339 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm1 --out=results/layers_4_skyline_warm1.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm1 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18526 mean_ms=1.0796 median_ms=1.035 p95_ms=1.432 p99_ms=1.573 max_ms=2.402 low1_fps=575.89 hitch33=0 hitch50=0 cpu_ms=0.2749 gpu_ms=0.8479 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm2 --out=results/layers_4_skyline_warm2.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm2 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18336 mean_ms=1.0908 median_ms=1.046 p95_ms=1.443 p99_ms=1.603 max_ms=3.102 low1_fps=558.0 hitch33=0 hitch50=0 cpu_ms=0.2771 gpu_ms=0.8546 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_4_skyline_warm3 --out=results/layers_4_skyline_warm3.json

```
BENCH_RESULT valid=true label=layers_4_skyline_warm3 preset=stress_flow layers=track,facades,crowd,skyline density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=18317 mean_ms=1.0919 median_ms=1.049 p95_ms=1.442 p99_ms=1.576 max_ms=2.328 low1_fps=591.79 hitch33=0 hitch50=0 cpu_ms=0.2741 gpu_ms=0.8583 draw_calls=131.0 primitives=46760.0 hash=e5216a9ade66 out=<outside-res>/layers_4_skyline_warm3.json
```

#### 13.1.7 `layers_5_train`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_5_train_cold1 --out=results/layers_5_train_cold1.json

```
BENCH_RESULT valid=true label=layers_5_train_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=17879 mean_ms=1.1187 median_ms=1.08 p95_ms=1.41 p99_ms=1.617 max_ms=3.201 low1_fps=536.66 hitch33=0 hitch50=0 cpu_ms=0.2961 gpu_ms=0.8395 draw_calls=147.0 primitives=47023.0 hash=1e488058c75a out=<outside-res>/layers_5_train_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm1 --out=results/layers_5_train_warm1.json

```
BENCH_RESULT valid=true label=layers_5_train_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17787 mean_ms=1.1245 median_ms=1.085 p95_ms=1.427 p99_ms=1.631 max_ms=2.664 low1_fps=536.31 hitch33=0 hitch50=0 cpu_ms=0.2985 gpu_ms=0.8546 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm2 --out=results/layers_5_train_warm2.json

```
BENCH_RESULT valid=true label=layers_5_train_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17750 mean_ms=1.1268 median_ms=1.086 p95_ms=1.436 p99_ms=1.614 max_ms=2.485 low1_fps=549.38 hitch33=0 hitch50=0 cpu_ms=0.2959 gpu_ms=0.8606 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_5_train_warm3 --out=results/layers_5_train_warm3.json

```
BENCH_RESULT valid=true label=layers_5_train_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=17752 mean_ms=1.1267 median_ms=1.088 p95_ms=1.436 p99_ms=1.603 max_ms=2.61 low1_fps=544.13 hitch33=0 hitch50=0 cpu_ms=0.2947 gpu_ms=0.8649 draw_calls=147.0 primitives=47024.0 hash=1e488058c75a out=<outside-res>/layers_5_train_warm3.json
```

#### 13.1.8 `layers_6_racers`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_6_racers_cold1 --out=results/layers_6_racers_cold1.json

```
BENCH_RESULT valid=true label=layers_6_racers_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14707 mean_ms=1.3599 median_ms=1.338 p95_ms=1.65 p99_ms=1.883 max_ms=2.944 low1_fps=469.84 hitch33=0 hitch50=0 cpu_ms=0.3796 gpu_ms=0.8826 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm1 --out=results/layers_6_racers_warm1.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14709 mean_ms=1.3598 median_ms=1.335 p95_ms=1.651 p99_ms=2.0 max_ms=3.438 low1_fps=419.98 hitch33=0 hitch50=0 cpu_ms=0.3802 gpu_ms=0.8938 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm2 --out=results/layers_6_racers_warm2.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14621 mean_ms=1.3679 median_ms=1.34 p95_ms=1.671 p99_ms=1.977 max_ms=3.295 low1_fps=422.71 hitch33=0 hitch50=0 cpu_ms=0.3789 gpu_ms=0.8998 draw_calls=211.0 primitives=58287.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --simulation=off --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_6_racers_warm3 --out=results/layers_6_racers_warm3.json

```
BENCH_RESULT valid=true label=layers_6_racers_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14666 mean_ms=1.3638 median_ms=1.337 p95_ms=1.651 p99_ms=1.997 max_ms=3.896 low1_fps=416.03 hitch33=0 hitch50=0 cpu_ms=0.3795 gpu_ms=0.9038 draw_calls=211.0 primitives=58288.0 hash=1021291a7f0b out=<outside-res>/layers_6_racers_warm3.json
```

#### 13.1.9 `layers_7_simulation`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_7_simulation_cold1 --out=results/layers_7_simulation_cold1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=14256 mean_ms=1.403 median_ms=1.348 p95_ms=1.785 p99_ms=2.193 max_ms=4.573 low1_fps=388.39 hitch33=0 hitch50=0 cpu_ms=0.3902 gpu_ms=0.8837 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm1 --out=results/layers_7_simulation_warm1.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14522 mean_ms=1.3773 median_ms=1.334 p95_ms=1.721 p99_ms=2.085 max_ms=3.892 low1_fps=396.57 hitch33=0 hitch50=0 cpu_ms=0.3852 gpu_ms=0.8966 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm2 --out=results/layers_7_simulation_warm2.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14563 mean_ms=1.3734 median_ms=1.33 p95_ms=1.718 p99_ms=2.14 max_ms=3.507 low1_fps=392.81 hitch33=0 hitch50=0 cpu_ms=0.38 gpu_ms=0.9049 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_7_simulation_warm3 --out=results/layers_7_simulation_warm3.json

```
BENCH_RESULT valid=true label=layers_7_simulation_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14515 mean_ms=1.3779 median_ms=1.336 p95_ms=1.707 p99_ms=2.15 max_ms=3.353 low1_fps=393.11 hitch33=0 hitch50=0 cpu_ms=0.3799 gpu_ms=0.9057 draw_calls=211.0 primitives=58253.0 hash=1021291a7f0b out=<outside-res>/layers_7_simulation_warm3.json
```

#### 13.1.10 `layers_8_hud`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_8_hud_cold1 --out=results/layers_8_hud_cold1.json

```
BENCH_RESULT valid=true label=layers_8_hud_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=13141 mean_ms=1.5221 median_ms=1.454 p95_ms=2.141 p99_ms=2.466 max_ms=3.664 low1_fps=372.72 hitch33=0 hitch50=0 cpu_ms=0.4405 gpu_ms=0.8872 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm1 --out=results/layers_8_hud_warm1.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13142 mean_ms=1.5219 median_ms=1.456 p95_ms=2.133 p99_ms=2.432 max_ms=3.973 low1_fps=375.82 hitch33=0 hitch50=0 cpu_ms=0.4388 gpu_ms=0.8931 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm2 --out=results/layers_8_hud_warm2.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12984 mean_ms=1.5404 median_ms=1.459 p95_ms=2.148 p99_ms=2.512 max_ms=4.197 low1_fps=347.43 hitch33=0 hitch50=0 cpu_ms=0.4439 gpu_ms=0.8966 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --layers=track,facades,crowd,skyline,train,racers --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_8_hud_warm3 --out=results/layers_8_hud_warm3.json

```
BENCH_RESULT valid=true label=layers_8_hud_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12943 mean_ms=1.5453 median_ms=1.463 p95_ms=2.16 p99_ms=2.598 max_ms=4.302 low1_fps=339.17 hitch33=0 hitch50=0 cpu_ms=0.4445 gpu_ms=0.8995 draw_calls=257.0 primitives=59835.0 hash=1021291a7f0b out=<outside-res>/layers_8_hud_warm3.json
```

#### 13.1.11 `layers_9_fx`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_9_fx_cold1 --out=results/layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11977 mean_ms=1.67 median_ms=1.588 p95_ms=2.318 p99_ms=2.711 max_ms=4.957 low1_fps=330.17 hitch33=0 hitch50=0 cpu_ms=0.4744 gpu_ms=0.8935 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm1 --out=results/layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12088 mean_ms=1.6546 median_ms=1.578 p95_ms=2.289 p99_ms=2.653 max_ms=4.704 low1_fps=336.56 hitch33=0 hitch50=0 cpu_ms=0.4682 gpu_ms=0.8967 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm2 --out=results/layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11920 mean_ms=1.6781 median_ms=1.584 p95_ms=2.344 p99_ms=2.772 max_ms=4.465 low1_fps=322.59 hitch33=0 hitch50=0 cpu_ms=0.474 gpu_ms=0.9009 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_9_fx_warm3 --out=results/layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11961 mean_ms=1.6722 median_ms=1.586 p95_ms=2.337 p99_ms=2.718 max_ms=4.94 low1_fps=332.61 hitch33=0 hitch50=0 cpu_ms=0.4693 gpu_ms=0.9036 draw_calls=267.0 primitives=60587.0 hash=9ce9234277b4 out=<outside-res>/layers_9_fx_warm3.json
```

#### 13.1.12 `layers_10_flow_fx`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=layers_10_flow_fx_cold1 --out=results/layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9930 mean_ms=2.0143 median_ms=1.951 p95_ms=2.759 p99_ms=3.191 max_ms=6.713 low1_fps=277.46 hitch33=0 hitch50=0 cpu_ms=0.5119 gpu_ms=0.8921 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm1 --out=results/layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9899 mean_ms=2.0205 median_ms=1.942 p95_ms=2.767 p99_ms=3.369 max_ms=5.604 low1_fps=251.11 hitch33=0 hitch50=0 cpu_ms=0.52 gpu_ms=0.8942 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm2 --out=results/layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9973 mean_ms=2.0055 median_ms=1.942 p95_ms=2.728 p99_ms=3.099 max_ms=5.455 low1_fps=282.12 hitch33=0 hitch50=0 cpu_ms=0.5144 gpu_ms=0.8998 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=layers_10_flow_fx_warm3 --out=results/layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10029 mean_ms=1.9945 median_ms=1.931 p95_ms=2.72 p99_ms=3.076 max_ms=4.951 low1_fps=292.26 hitch33=0 hitch50=0 cpu_ms=0.5093 gpu_ms=0.8986 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/layers_10_flow_fx_warm3.json
```

#### 13.1.13 `quality_medium`

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_medium_cold1 --out=results/quality_medium_cold1.json

```
BENCH_RESULT valid=true label=quality_medium_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11149 mean_ms=1.7939 median_ms=1.728 p95_ms=2.489 p99_ms=2.918 max_ms=4.93 low1_fps=309.52 hitch33=0 hitch50=0 cpu_ms=0.4258 gpu_ms=0.6009 draw_calls=239.0 primitives=46722.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm1 --out=results/quality_medium_warm1.json

```
BENCH_RESULT valid=true label=quality_medium_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11089 mean_ms=1.8038 median_ms=1.732 p95_ms=2.528 p99_ms=3.002 max_ms=5.675 low1_fps=284.72 hitch33=0 hitch50=0 cpu_ms=0.4276 gpu_ms=0.6022 draw_calls=239.0 primitives=46722.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm2 --out=results/quality_medium_warm2.json

```
BENCH_RESULT valid=true label=quality_medium_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11112 mean_ms=1.7999 median_ms=1.734 p95_ms=2.495 p99_ms=2.959 max_ms=4.903 low1_fps=295.15 hitch33=0 hitch50=0 cpu_ms=0.4242 gpu_ms=0.605 draw_calls=239.0 primitives=46724.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=medium --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_medium_warm3 --out=results/quality_medium_warm3.json

```
BENCH_RESULT valid=true label=quality_medium_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=medium render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11084 mean_ms=1.8044 median_ms=1.741 p95_ms=2.496 p99_ms=2.884 max_ms=5.518 low1_fps=304.35 hitch33=0 hitch50=0 cpu_ms=0.4283 gpu_ms=0.6061 draw_calls=239.0 primitives=46722.0 hash=9ce9234277b4 out=<outside-res>/quality_medium_warm3.json
```

#### 13.1.14 `quality_low` (the proxy on the reference PC, not lower-spec hardware)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=quality_low_cold1 --out=results/quality_low_cold1.json

```
BENCH_RESULT valid=true label=quality_low_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=12083 mean_ms=1.6554 median_ms=1.592 p95_ms=2.322 p99_ms=2.745 max_ms=4.974 low1_fps=321.98 hitch33=0 hitch50=0 cpu_ms=0.372 gpu_ms=0.4333 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm1 --out=results/quality_low_warm1.json

```
BENCH_RESULT valid=true label=quality_low_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11983 mean_ms=1.6691 median_ms=1.617 p95_ms=2.33 p99_ms=2.668 max_ms=4.698 low1_fps=336.71 hitch33=0 hitch50=0 cpu_ms=0.3765 gpu_ms=0.4415 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm2 --out=results/quality_low_warm2.json

```
BENCH_RESULT valid=true label=quality_low_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12016 mean_ms=1.6646 median_ms=1.606 p95_ms=2.332 p99_ms=2.728 max_ms=4.909 low1_fps=325.44 hitch33=0 hitch50=0 cpu_ms=0.3749 gpu_ms=0.4402 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=low --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=quality_low_warm3 --out=results/quality_low_warm3.json

```
BENCH_RESULT valid=true label=quality_low_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=low render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11943 mean_ms=1.6748 median_ms=1.615 p95_ms=2.353 p99_ms=2.73 max_ms=5.065 low1_fps=320.94 hitch33=0 hitch50=0 cpu_ms=0.3798 gpu_ms=0.4424 draw_calls=213.0 primitives=37935.0 hash=9ce9234277b4 out=<outside-res>/quality_low_warm3.json
```

#### 13.1.15 `res_720p` (engine flag `--resolution 1280x720`)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1280x720 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=res_720p_cold1 --out=results/res_720p_cold1.json

```
BENCH_RESULT valid=true label=res_720p_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1280x720 frames=9973 mean_ms=2.0056 median_ms=1.945 p95_ms=2.703 p99_ms=3.082 max_ms=5.376 low1_fps=290.03 hitch33=0 hitch50=0 cpu_ms=0.5089 gpu_ms=0.5764 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm1 --out=results/res_720p_warm1.json

```
BENCH_RESULT valid=true label=res_720p_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=10134 mean_ms=1.9736 median_ms=1.902 p95_ms=2.681 p99_ms=3.083 max_ms=5.066 low1_fps=290.42 hitch33=0 hitch50=0 cpu_ms=0.5009 gpu_ms=0.5732 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm2 --out=results/res_720p_warm2.json

```
BENCH_RESULT valid=true label=res_720p_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=9966 mean_ms=2.0068 median_ms=1.936 p95_ms=2.735 p99_ms=3.163 max_ms=5.29 low1_fps=285.52 hitch33=0 hitch50=0 cpu_ms=0.5084 gpu_ms=0.577 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1280x720 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=res_720p_warm3 --out=results/res_720p_warm3.json

```
BENCH_RESULT valid=true label=res_720p_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1280x720 frames=9866 mean_ms=2.0274 median_ms=1.957 p95_ms=2.773 p99_ms=3.259 max_ms=6.82 low1_fps=260.13 hitch33=0 hitch50=0 cpu_ms=0.515 gpu_ms=0.5728 draw_calls=279.0 primitives=62592.0 hash=9ce9234277b4 out=<outside-res>/res_720p_warm3.json
```

#### 13.1.16 `density_1_scale2` (the render-scale 2.0 proxy; density 1 of the sweep at render scale 2.0)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_1_scale2_cold1 --out=results/density_1_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_1_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6063 mean_ms=3.2988 median_ms=3.183 p95_ms=3.884 p99_ms=4.097 max_ms=5.799 low1_fps=236.44 hitch33=0 hitch50=0 cpu_ms=0.5282 gpu_ms=2.8039 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm1 --out=results/density_1_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5988 mean_ms=3.3403 median_ms=3.202 p95_ms=3.988 p99_ms=4.221 max_ms=5.44 low1_fps=224.45 hitch33=0 hitch50=0 cpu_ms=0.5329 gpu_ms=2.829 draw_calls=278.0 primitives=62591.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm2 --out=results/density_1_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5990 mean_ms=3.3391 median_ms=3.215 p95_ms=3.95 p99_ms=4.184 max_ms=5.495 low1_fps=230.7 hitch33=0 hitch50=0 cpu_ms=0.5295 gpu_ms=2.8333 draw_calls=278.0 primitives=62590.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_1_scale2_warm3 --out=results/density_1_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_1_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=5925 mean_ms=3.3758 median_ms=3.262 p95_ms=4.001 p99_ms=4.222 max_ms=5.972 low1_fps=224.38 hitch33=0 hitch50=0 cpu_ms=0.5345 gpu_ms=2.8533 draw_calls=278.0 primitives=62588.0 hash=9ce9234277b4 out=<outside-res>/density_1_scale2_warm3.json
```

The warm p99 values are 4.221, 4.184 and 4.222 ms: their nearest-rank median 4.221 ms is above the unreserved share
4.165 ms (R3), so density 1 at render scale 2.0 does **not stay inside** in this campaign (first repair campaign:
4.002 ms, section 5.16). Read from these lines (the judgement is made from the indexed files by the tables script):
by R9 item 3 a point at density 4 or below that does not stay inside at either render scale is a breach, so by R20
the gate of this campaign is blocked whatever the rest of it shows; by R7 the sweep at render scale 2.0 (0.5, 1, 2,
...) ends with its first point that does not stay inside, so it runs density 0.5 next and no density above 1, and
the sweep at render scale 1.0 runs density 0.5 (density 1 is `baseline`). The rest of the plan of R16 item 5 runs
as written (R21 item 5); no run is repeated or replaced. An observation, not a judgement: the window was focused in
each run (`window_focus.unfocused_snapshots` 0 in `density_1_scale2_warm1.json`, the first file read), and the render
GPU time is higher than in the first repair campaign (warm 2.829, 2.8333 and 2.8533 ms against 2.7605, 2.7763 and
2.7879 ms, section 5.16), while at render scale 1.0 the GPU times of the two campaigns differ by under 0.01 ms
(`baseline` warm 0.8873, 0.8911 and 0.893 ms against 0.8831, 0.8864 and 0.8878 ms). The change of section 11 is a
change of the script work and leaves the drawn data bit for bit the same (section 11.2); the cause of the GPU
difference is not separated (no platform profiler, KI-006): unverified.

#### 13.1.17 The sweep at render scale 2.0 (R7; profile `high` by R5)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale2_cold1 --out=results/density_0p5_scale2_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=6236 mean_ms=3.2075 median_ms=3.093 p95_ms=3.798 p99_ms=4.025 max_ms=6.03 low1_fps=231.07 hitch33=0 hitch50=0 cpu_ms=0.5409 gpu_ms=2.7248 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm1 --out=results/density_0p5_scale2_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6155 mean_ms=3.2496 median_ms=3.13 p95_ms=3.838 p99_ms=4.073 max_ms=5.512 low1_fps=231.35 hitch33=0 hitch50=0 cpu_ms=0.5336 gpu_ms=2.7545 draw_calls=278.0 primitives=53275.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm2 --out=results/density_0p5_scale2_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6106 mean_ms=3.2759 median_ms=3.16 p95_ms=3.885 p99_ms=4.127 max_ms=6.945 low1_fps=225.78 hitch33=0 hitch50=0 cpu_ms=0.5295 gpu_ms=2.7747 draw_calls=278.0 primitives=53276.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale2_warm3 --out=results/density_0p5_scale2_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale2_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=2.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=6092 mean_ms=3.2836 median_ms=3.179 p95_ms=3.868 p99_ms=4.094 max_ms=5.173 low1_fps=233.66 hitch33=0 hitch50=0 cpu_ms=0.5358 gpu_ms=2.7853 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale2_warm3.json
```

The warm p99 values of density 0.5 at render scale 2.0 are 4.073, 4.127 and 4.094 ms: nearest-rank median 4.094 ms,
inside 4.165 ms. Density 1 at render scale 2.0 (section 13.1.16) does not stay inside, so by R7 the sweep at render
scale 2.0 ends there: densities 0.5 and 1 were run at render scale 2.0, none above.

#### 13.1.18 The sweep at render scale 1.0 (density 1 is `baseline`, section 13.1.1)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=density_0p5_scale1_cold1 --out=results/density_0p5_scale1_cold1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9746 mean_ms=2.0522 median_ms=1.982 p95_ms=2.822 p99_ms=3.232 max_ms=6.15 low1_fps=270.94 hitch33=0 hitch50=0 cpu_ms=0.5231 gpu_ms=0.8723 draw_calls=278.0 primitives=53276.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm1 --out=results/density_0p5_scale1_warm1.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9667 mean_ms=2.069 median_ms=2.003 p95_ms=2.827 p99_ms=3.249 max_ms=5.184 low1_fps=283.69 hitch33=0 hitch50=0 cpu_ms=0.5309 gpu_ms=0.8765 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm2 --out=results/density_0p5_scale1_warm2.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9630 mean_ms=2.0771 median_ms=2.002 p95_ms=2.84 p99_ms=3.26 max_ms=5.353 low1_fps=278.53 hitch33=0 hitch50=0 cpu_ms=0.5294 gpu_ms=0.8757 draw_calls=278.0 primitives=53275.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=density_0p5_scale1_warm3 --out=results/density_0p5_scale1_warm3.json

```
BENCH_RESULT valid=true label=density_0p5_scale1_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9713 mean_ms=2.0592 median_ms=1.994 p95_ms=2.806 p99_ms=3.239 max_ms=5.464 low1_fps=273.92 hitch33=0 hitch50=0 cpu_ms=0.5254 gpu_ms=0.8745 draw_calls=278.0 primitives=53277.0 hash=1d31deb282f3 out=<outside-res>/density_0p5_scale1_warm3.json
```

The warm p99 values of density 0.5 at render scale 1.0 are 3.249, 3.26 and 3.239 ms: nearest-rank median 3.249 ms,
inside. By R7 the sweep at render scale 1.0 runs the densities run at render scale 2.0 (0.5 and 1; density 1 is
`baseline`, median 3.193 ms, inside) and ends. The **budget density** of this campaign by R7 is therefore **0.5**
(density 0.5 stays inside at both render scales; density 1 does not at render scale 2.0), decided here from the two
sweeps before `races_d<bd>` runs: by R18 it is `races_d0p5` (`--density=0.5 --warmup=0 --duration=330`, render scale
1.0; the label writes 0.5 as `0p5`, as the sweep labels of R4 do). By R9 item 3 the budget density below 4 is the
breach already read in section 13.1.16. No density above 1 was run in this campaign, so `density_4_scale1` and
`density_4_scale2`, which R12 (b) and R19 item 2 compare with the Phase 01 file, do not exist here; R19 item 1 still
runs its three configurations (R16 item 5).

#### 13.1.19 The configurations of R19 (density 4, render scale 1.0)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_p01_composition_cold1 --out=results/d4_p01_composition_cold1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_cold1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11771 mean_ms=1.6993 median_ms=1.607 p95_ms=2.38 p99_ms=2.799 max_ms=4.604 low1_fps=316.69 hitch33=0 hitch50=0 cpu_ms=0.4779 gpu_ms=0.9491 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm1 --out=results/d4_p01_composition_warm1.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm1 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11810 mean_ms=1.6936 median_ms=1.612 p95_ms=2.322 p99_ms=2.66 max_ms=3.738 low1_fps=349.32 hitch33=0 hitch50=0 cpu_ms=0.4767 gpu_ms=0.9573 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm2 --out=results/d4_p01_composition_warm2.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm2 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11842 mean_ms=1.6891 median_ms=1.608 p95_ms=2.335 p99_ms=2.696 max_ms=4.38 low1_fps=343.64 hitch33=0 hitch50=0 cpu_ms=0.4766 gpu_ms=0.9594 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --density=4 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_p01_composition_warm3 --out=results/d4_p01_composition_warm3.json

```
BENCH_RESULT valid=true label=d4_p01_composition_warm3 preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11815 mean_ms=1.6929 median_ms=1.617 p95_ms=2.319 p99_ms=2.626 max_ms=3.896 low1_fps=354.25 hitch33=0 hitch50=0 cpu_ms=0.4747 gpu_ms=0.9645 draw_calls=268.0 primitives=116492.0 hash=ac8c13d58936 out=<outside-res>/d4_p01_composition_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_9_fx_cold1 --out=results/d4_layers_9_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=11781 mean_ms=1.6977 median_ms=1.608 p95_ms=2.357 p99_ms=2.744 max_ms=4.625 low1_fps=324.53 hitch33=0 hitch50=0 cpu_ms=0.4776 gpu_ms=0.9569 draw_calls=270.0 primitives=116732.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm1 --out=results/d4_layers_9_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11678 mean_ms=1.7127 median_ms=1.627 p95_ms=2.359 p99_ms=2.772 max_ms=4.244 low1_fps=324.38 hitch33=0 hitch50=0 cpu_ms=0.4805 gpu_ms=0.9611 draw_calls=270.0 primitives=116732.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm2 --out=results/d4_layers_9_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11695 mean_ms=1.7103 median_ms=1.62 p95_ms=2.38 p99_ms=2.844 max_ms=5.078 low1_fps=309.71 hitch33=0 hitch50=0 cpu_ms=0.482 gpu_ms=0.9637 draw_calls=270.0 primitives=116732.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --flow-fx=off --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_9_fx_warm3 --out=results/d4_layers_9_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_9_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=11792 mean_ms=1.6962 median_ms=1.602 p95_ms=2.378 p99_ms=2.911 max_ms=4.833 low1_fps=296.37 hitch33=0 hitch50=0 cpu_ms=0.4757 gpu_ms=0.966 draw_calls=270.0 primitives=116739.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_9_fx_warm3.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=cold --label=d4_layers_10_flow_fx_cold1 --out=results/d4_layers_10_flow_fx_cold1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=9934 mean_ms=2.0134 median_ms=1.945 p95_ms=2.765 p99_ms=3.183 max_ms=5.091 low1_fps=286.96 hitch33=0 hitch50=0 cpu_ms=0.5148 gpu_ms=0.954 draw_calls=282.0 primitives=118671.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm1 --out=results/d4_layers_10_flow_fx_warm1.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10075 mean_ms=1.9852 median_ms=1.924 p95_ms=2.708 p99_ms=3.11 max_ms=5.194 low1_fps=291.96 hitch33=0 hitch50=0 cpu_ms=0.5047 gpu_ms=0.9577 draw_calls=282.0 primitives=118743.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm2 --out=results/d4_layers_10_flow_fx_warm2.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=10029 mean_ms=1.9942 median_ms=1.934 p95_ms=2.718 p99_ms=3.074 max_ms=5.141 low1_fps=297.47 hitch33=0 hitch50=0 cpu_ms=0.5113 gpu_ms=0.9609 draw_calls=282.0 primitives=118750.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=4 --audio=off --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=d4_layers_10_flow_fx_warm3 --out=results/d4_layers_10_flow_fx_warm3.json

```
BENCH_RESULT valid=true label=d4_layers_10_flow_fx_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=4.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=9925 mean_ms=2.0152 median_ms=1.944 p95_ms=2.778 p99_ms=3.242 max_ms=4.972 low1_fps=268.57 hitch33=0 hitch50=0 cpu_ms=0.5136 gpu_ms=0.9602 draw_calls=282.0 primitives=118751.0 hash=ac8c13d58936 out=<outside-res>/d4_layers_10_flow_fx_warm3.json
```

#### 13.1.20 `races` (release; `--warmup=0 --duration=330`)

The FLOW race is that of section 5.21 (3802 ticks at 60 per second): races 1 to 5 complete, race 6 begins at about
316.8 s. Two runs per message, one after the other (R2).

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_cold1 --out=results/races_cold1.json

```
BENCH_RESULT valid=true label=races_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=170861 mean_ms=1.9314 median_ms=1.86 p95_ms=2.69 p99_ms=3.13 max_ms=31.389 low1_fps=281.89 hitch33=0 hitch50=0 cpu_ms=0.4843 gpu_ms=0.8941 draw_calls=259.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm1 --out=results/races_warm1.json

```
BENCH_RESULT valid=true label=races_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=170699 mean_ms=1.9332 median_ms=1.865 p95_ms=2.69 p99_ms=3.149 max_ms=55.268 low1_fps=280.46 hitch33=1 hitch50=1 cpu_ms=0.4857 gpu_ms=0.8979 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_warm1.json
```

(`races_warm1` has one frame over 50 ms, 55.268 ms; where in the run it falls is read from its file by the tables
script, which splits the hitches by race and marks the start and restart frames.)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm2 --out=results/races_warm2.json

```
BENCH_RESULT valid=true label=races_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=170214 mean_ms=1.9387 median_ms=1.87 p95_ms=2.703 p99_ms=3.155 max_ms=24.599 low1_fps=277.45 hitch33=0 hitch50=0 cpu_ms=0.4872 gpu_ms=0.8955 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_warm3 --out=results/races_warm3.json

```
BENCH_RESULT valid=true label=races_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=171810 mean_ms=1.9207 median_ms=1.85 p95_ms=2.675 p99_ms=3.131 max_ms=43.033 low1_fps=279.19 hitch33=1 hitch50=0 cpu_ms=0.4823 gpu_ms=0.8977 draw_calls=259.0 primitives=59985.0 hash=9ce9234277b4 out=<outside-res>/races_warm3.json
```

#### 13.1.21 `races_d0p5` (R18: the race runs at the budget density 0.5, decided in section 13.1.18 before they ran)

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_d0p5_cold1 --out=results/races_d0p5_cold1.json

```
BENCH_RESULT valid=true label=races_d0p5_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=171346 mean_ms=1.9259 median_ms=1.856 p95_ms=2.68 p99_ms=3.136 max_ms=31.131 low1_fps=279.13 hitch33=0 hitch50=0 cpu_ms=0.4821 gpu_ms=0.8781 draw_calls=258.0 primitives=51608.0 hash=1d31deb282f3 out=<outside-res>/races_d0p5_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d0p5_warm1 --out=results/races_d0p5_warm1.json

```
BENCH_RESULT valid=true label=races_d0p5_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=169809 mean_ms=1.9434 median_ms=1.869 p95_ms=2.714 p99_ms=3.21 max_ms=39.07 low1_fps=273.25 hitch33=1 hitch50=0 cpu_ms=0.4884 gpu_ms=0.8789 draw_calls=258.0 primitives=51608.0 hash=1d31deb282f3 out=<outside-res>/races_d0p5_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d0p5_warm2 --out=results/races_d0p5_warm2.json

```
BENCH_RESULT valid=true label=races_d0p5_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=170294 mean_ms=1.9378 median_ms=1.866 p95_ms=2.7 p99_ms=3.163 max_ms=46.2 low1_fps=271.05 hitch33=2 hitch50=0 cpu_ms=0.4858 gpu_ms=0.8781 draw_calls=258.0 primitives=51608.0 hash=1d31deb282f3 out=<outside-res>/races_d0p5_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2/perf_phase02_fix2.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --density=0.5 --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_d0p5_warm3 --out=results/races_d0p5_warm3.json

```
BENCH_RESULT valid=true label=races_d0p5_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=0.5 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=170662 mean_ms=1.9337 median_ms=1.862 p95_ms=2.692 p99_ms=3.158 max_ms=27.562 low1_fps=276.53 hitch33=0 hitch50=0 cpu_ms=0.4868 gpu_ms=0.8777 draw_calls=258.0 primitives=51608.0 hash=1d31deb282f3 out=<outside-res>/races_d0p5_warm3.json
```

#### 13.1.22 `races_debug` (the exported debug build `perf_phase02_fix2_debug`; memory of the process per race, KI-027, KI-061)

$ tools/dev/run_build builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe --resolution 1920x1080 --disable-vsync --clear-shader-cache -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=cold --label=races_debug_cold1 --out=results/races_debug_cold1.json

```
BENCH_RESULT valid=true label=races_debug_cold1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=cold renderer=forward_plus/d3d12 viewport=1920x1080 frames=156789 mean_ms=2.1047 median_ms=2.024 p95_ms=2.983 p99_ms=3.482 max_ms=23.648 low1_fps=250.16 hitch33=0 hitch50=0 cpu_ms=0.5129 gpu_ms=0.8932 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_debug_cold1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm1 --out=results/races_debug_warm1.json

```
BENCH_RESULT valid=true label=races_debug_warm1 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=158468 mean_ms=2.0824 median_ms=2.006 p95_ms=2.937 p99_ms=3.408 max_ms=24.444 low1_fps=258.31 hitch33=0 hitch50=0 cpu_ms=0.5065 gpu_ms=0.8944 draw_calls=259.0 primitives=59982.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm1.json
```

$ tools/dev/run_build builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm2 --out=results/races_debug_warm2.json

```
BENCH_RESULT valid=true label=races_debug_warm2 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=158049 mean_ms=2.088 median_ms=2.012 p95_ms=2.939 p99_ms=3.432 max_ms=36.427 low1_fps=254.76 hitch33=1 hitch50=0 cpu_ms=0.5101 gpu_ms=0.8926 draw_calls=259.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm2.json
```

$ tools/dev/run_build builds/perf_phase02_fix2_debug/perf_phase02_fix2_debug.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_flow --quality=high --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warm3 --out=results/races_debug_warm3.json

```
BENCH_RESULT valid=true label=races_debug_warm3 preset=stress_flow layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=158447 mean_ms=2.0827 median_ms=2.006 p95_ms=2.943 p99_ms=3.438 max_ms=55.512 low1_fps=255.14 hitch33=1 hitch50=1 cpu_ms=0.5075 gpu_ms=0.8953 draw_calls=259.0 primitives=59983.0 hash=9ce9234277b4 out=<outside-res>/races_debug_warm3.json
```

This is the last rendered run of the plan of R21 (R16 item 5): every run of section 13.1 printed `valid=true` and
exited 0 (96 runs: 84 of 20 s and 12 races), so no run is excluded and no `_warm4` was needed. No file of the harness,
the game or their data was changed between the export of section 13.0 and this run (the only files written were this
log and the handover).

### 13.2 Simulation cost (R11 a, R21 item 7; headless editor binary), after the rendered runs

$ tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/step_cost2.log

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 5)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=22.26 min=21.86 max=24.09 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=5 usec_per_step_median=80.43 min=76.72 max=85.20 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=5 usec_per_step_median=69.19 min=67.16 max=71.56 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=21.15 min=20.88 max=22.40 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=5 usec_per_step_median=81.26 min=79.53 max=82.30 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=5 usec_per_step_median=72.72 min=71.97 max=74.22 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=132 p95=215 max=320 restore_and_replay_usec_median=753 p95=1311 max=1684 snapshot_usec_median=60 state_hash_usec_median=175 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=399 p95=657 max=908 restore_and_replay_usec_median=2779 p95=3814 max=4999 snapshot_usec_median=216 state_hash_usec_median=630 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=131 p95=174 max=318 restore_and_replay_usec_median=736 p95=1131 max=2134 snapshot_usec_median=60 state_hash_usec_median=175 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=483 p95=903 max=1399 restore_and_replay_usec_median=2962 p95=5528 max=13084 snapshot_usec_median=126 state_hash_usec_median=312 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 1, 3, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3894 did_not_finish=false s=722.95 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[1, 2, 3, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7789 did_not_finish=false s=722.95 hits=14 falls=0
STEP_COST workload=solo_flow racers=1 rate=60 steps_per_run=3622 runs=5 usec_per_step_median=43.57 min=39.82 max=45.89 tick_interval_usec=16667 flow_grants=25 boosts=4 overdrives=1 mini_turbos=1 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=448 restore_usec_median=272 p95=502 max=634 restore_and_replay_usec_median=1510 p95=2904 max=4526 snapshot_usec_median=120 state_hash_usec_median=371 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=60 steps_per_run=3622 runs=5 usec_per_step_median=158.47 min=140.83 max=164.89 tick_interval_usec=16667 flow_grants=100 boosts=16 overdrives=4 mini_turbos=4 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1633 restore_usec_median=1036 p95=1893 max=2590 restore_and_replay_usec_median=5354 p95=11806 max=13048 snapshot_usec_median=271 state_hash_usec_median=718 wrong_replays=0
STEP_COST workload=solo_flow racers=1 rate=120 steps_per_run=7243 runs=5 usec_per_step_median=37.77 min=37.17 max=41.22 tick_interval_usec=8333 flow_grants=25 boosts=4 overdrives=1 mini_turbos=1 hits_and_falls=0
REPLAY_COST workload=solo_flow racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=448 restore_usec_median=264 p95=455 max=654 restore_and_replay_usec_median=1488 p95=2769 max=3498 snapshot_usec_median=121 state_hash_usec_median=372 wrong_replays=0
STEP_COST workload=four_flow racers=4 rate=120 steps_per_run=7243 runs=5 usec_per_step_median=158.35 min=149.95 max=166.89 tick_interval_usec=8333 flow_grants=100 boosts=16 overdrives=4 mini_turbos=4 hits_and_falls=0
REPLAY_COST workload=four_flow racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=1633 restore_usec_median=1017 p95=1802 max=2665 restore_and_replay_usec_median=5876 p95=11649 max=15243 snapshot_usec_median=466 state_hash_usec_median=1451 wrong_replays=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Exit status 0; `step_cost2.log` of this folder holds this run (the first repair campaign's run stays in
`step_cost.log`, section 6). The section-11 change does not touch the simulation: the FLOW workloads run the same
race (`steps_per_run` 3622 and 7243, the same counts per racer and `wrong_replays=0`). Headless editor-binary numbers
(a debug build of the editor, nothing drawn), not frame times.

### 13.3 Copy and index of the result files of this campaign

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=bench2 --new

Exit status 0. The output (53.6 KB, one `COPIED ... identical=true sha256_equal=true ...` line per file) was kept by
the tool outside the repository, so only its first lines are quoted:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix2/results *.json files=92 -> bench2
COPIED baseline_cold1.json bytes=22542 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=release is_debug_build=false is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=cold density=1.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=6269d44a609a07bb recorder_storage.within_reserve=true races.complete=0.0 effects_at_cap=9/9
COPIED baseline_warm1.json bytes=22536 identical=true sha256_equal=true [...] effects_at_cap=9/9
[...]
```

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=bench2_debug --new
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix2_debug/results *.json files=4 -> bench2_debug
COPIED races_debug_cold1.json bytes=27823 identical=true sha256_equal=true valid_render_measurement=true engine_build_type=debug is_debug_build=true is_editor_build=false rendering_method=forward_plus rendering_driver=d3d12 preset=stress_flow run_kind=cold density=1.0 flow_fx=on audio=on audio.driver=WASAPI flow.tunables=res://resources/benchmark/stress_flow_config.tres flow_effects.config=res://resources/benchmark/stress_racer_effects.tres flow_effects.constant=true simulation.hits=0.0 simulation.state_hash=1a1bcb1655b9c436 recorder_storage.within_reserve=true races.complete=5.0 effects_at_cap=9/9
COPIED races_debug_warm1.json bytes=27819 identical=true sha256_equal=true [...] simulation.state_hash=1a1bcb1655b9c436 recorder_storage.within_reserve=true races.complete=5.0 effects_at_cap=9/9
COPIED races_debug_warm2.json bytes=27817 identical=true sha256_equal=true [...] simulation.state_hash=1a1bcb1655b9c436 recorder_storage.within_reserve=true races.complete=5.0 effects_at_cap=9/9
COPIED races_debug_warm3.json bytes=27815 identical=true sha256_equal=true [...] simulation.state_hash=1a1bcb1655b9c436 recorder_storage.within_reserve=true races.complete=5.0 effects_at_cap=9/9
COPY_EXPORTED_RESULTS files=4 copied=4 unchanged=0 failed=0

$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --only=captures2 --new
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix2/results *.png files=1 -> captures2
COPIED baseline.png bytes=1789272 identical=true sha256_equal=true 
COPY_EXPORTED_RESULTS files=1 copied=1 unchanged=0 failed=0
```

Both exit status 0. The whole copy again, to show the state of every copy of both campaigns:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/copy_exported_results.gd -- --new
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SOURCE res://builds/perf_phase02_fix/results *.json files=108 -> bench
SOURCE res://builds/perf_phase02_fix/results *.png files=1 -> captures
SOURCE res://builds/perf_phase02_fix_debug/results *.json files=4 -> bench_debug
SOURCE res://builds/perf_phase02_fix/results/preflight *.json files=1 -> preflight
SOURCE res://builds/perf_phase02_fix_debug/results/preflight *.json files=1 -> preflight
SOURCE res://builds/perf_phase02_fix/results/diag *.json files=3 -> diag
SOURCE res://builds/diag_ki071/results/diag_ki071 *.json files=6 -> diag_ki071
SOURCE res://builds/perf_phase02_fix2/results *.json files=92 -> bench2
SOURCE res://builds/perf_phase02_fix2/results *.png files=1 -> captures2
SOURCE res://builds/perf_phase02_fix2_debug/results *.json files=4 -> bench2_debug
SOURCE res://builds/perf_phase02_fix2/results/preflight *.json files=1 -> preflight2
SOURCE res://builds/perf_phase02_fix2_debug/results/preflight *.json files=1 -> preflight2
COPY_EXPORTED_RESULTS files=223 copied=0 unchanged=223 failed=0
```

Exit status 0: the 92 release runs and 4 debug runs of this campaign, its capture and its 2 preflight runs are in
this folder with the SHA-256 of their source, beside the 118 files of the first repair campaign and the 6 of the
diagnostic of section 11.4.

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=92 valid=92 invalid=0 unreadable=0 warm_configurations=23 out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/INDEX.md

$ tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2_debug
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_INDEX_OK files=4 valid=4 invalid=0 unreadable=0 warm_configurations=1 out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2_debug/INDEX.md
```

Both exit status 0 (23 warm configurations: `baseline`, `p01_composition`, ten layer steps, `quality_medium`,
`quality_low`, `res_720p`, `density_1_scale2`, `density_0p5_scale2`, `density_0p5_scale1`, the three of R19, `races`
and `races_d0p5`).

### 13.4 Session 8: the tables script adapted in part (R21 item 8; not run yet)

`check_runs.gd` of this folder was edited for this campaign (constants `BENCH` = `bench2`, `BENCH_DEBUG` =
`bench2_debug`, `LOG_SECTION` = `## 13. ` (only this section of the log is paired with the files), `TABLES` =
`tables2.md` (the first repair campaign's `tables.md` stays), `STEP_LOG` = `step_cost2.log`, the builds
`perf_phase02_fix2`, `RACES_BD` = 0.5 with `races_d0p5`, `SWEEP` = [0.5, 1], the entry-2 pairs and R9 item 5 rows
without the densities this campaign did not run; a budget density below 1 is no longer a fault of the data, since R9
item 3 judges it). The R19 tables still name `density_4_scale1` and are adapted next; the script has not been run on
this campaign.

```
$ tools/dev/godot --headless --check-only -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
```

Exit status 0, no error line. `tools/dev/import`: exit status 0, the banner and the `first_scan_filesystem` and
`loading_editor_layout` steps `[ DONE ]`, no `SCRIPT ERROR:` or `Parse Error:` line.

## 14. Session 9 (2026-12-26): the tables script, the Phase 02 budget file and the comparisons of the second campaign

### 14.1 The tables script finished and run (R21 item 8)

Edits of `check_runs.gd` before its first run on this campaign (display and bookkeeping only; no rule, limit or
verdict changed): the R19 item 3 table is titled "not run in this campaign" and has no row (no `density_4_scale1`);
the density-4 cells of the rows "The cues" and "All Phase 02 items of the FLOW corridor" read "not run"; the row of
`density_4_scale1` of this campaign is dropped from the R19 configuration table (the row of entry 2 stays); the
entry-2 pair `d4_p01_composition` / entry 2 `density_4_scale1` is added (the Phase 01 composition at density 4 in both
entries; it also loads that entry-2 row); a document problem names `tables2.md`.

```
$ tools/dev/godot --headless --check-only -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
```

Exit 0. The first run on the campaign (lines quoted unchanged; the output was cut by the tool after about 20,000
characters, in the `PROBLEM` lines of the document check):

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
HEADLINE_DIAGNOSIS logged      BENCH_RESULT valid=true label=baseline_cold1 [...] p99_ms=3.152 [...] hitch33=0 hitch50=0 [...]
HEADLINE_DIAGNOSIS regenerated BENCH_RESULT valid=true label=baseline_cold1 [...] p99_ms=3.152 [...] hitch33=0.0 hitch50=0.0 [...]
DECISION R6 cost_ms=1.579 bound_ms=1.691 reserved_share_ms=4.165 unreserved_ms=4.165 outcome=confirmed
DECISION R5 recommended=high
DECISION R7 scale1_last_inside=1 scale1_first_exceeding=-1 scale2_last_inside=0.5 scale2_first_exceeding=1 budget_density=0.5
BUDGET_V2 flow_effects.nodes=40 largest_20s=40 largest_races=40
BUDGET_V2 flow_effects.instances=496 largest_20s=496 largest_races=496
BUDGET_V2 flow_effects.effects.SparksTier1.instances_at_end=96 largest_20s=96 largest_races=96
BUDGET_V2 flow_effects.effects.SparksTier2.instances_at_end=96 largest_20s=96 largest_races=96
BUDGET_V2 flow_effects.effects.SparksTier3.instances_at_end=96 largest_20s=96 largest_races=96
BUDGET_V2 flow_effects.effects.PipsTier1.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.PipsTier2.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.PipsTier3.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.PipsUnlit.instances_at_end=12 largest_20s=12 largest_races=12
BUDGET_V2 flow_effects.effects.Trail.instances_at_end=80 largest_20s=80 largest_races=80
BUDGET_V2 flow_effects.effects.Accent.instances_at_end=80 largest_20s=80 largest_races=80
BUDGET_V2 phase02_additions.flow_effects.multimeshes=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.flow_effects.mesh_surfaces=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.flow_effects.distinct_materials=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.hud_layer.nodes=96 largest_20s=96 largest_races=96
BUDGET_V2 phase02_additions.hud_feedback.nodes=28 largest_20s=28 largest_races=28
BUDGET_V2 phase02_additions.audio.nodes=9 largest_20s=9 largest_races=9
BUDGET_V2 audio.voice_cap=8 largest_20s=8 largest_races=8
BUDGET_V2 audio.voices_max=5 largest_20s=4 largest_races=5
BUDGET_V2 phase02_additions.total.nodes=77 largest_20s=77 largest_races=77
BUDGET_V2 phase02_additions.total.multimesh_instances=496 largest_20s=496 largest_races=496
BUDGET_V2 phase02_additions.total.mesh_surfaces=36 largest_20s=36 largest_races=36
BUDGET_V2 phase02_additions.total.distinct_materials=36 largest_20s=36 largest_races=36
DECISION R9_5 tool_breaches=30 not_accounted_for=0
DECISION R19 d4_p01_composition_breaches=18 not_accounted_for=0 density_4_scale1_breaches=0 not_accounted_for=0 outcome=no_phase01_quantity_grew
DECISION R20 gate=blocked r9_items_1_to_4_and_r19_breaches=R9.3 density_1_scale2 (R17: see PROBLEM lines; the Phase 02 file: the comparison tool of R18)
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=473 found_in_entry_3=235 document_rows=623 budgets_section_lines=204 rows_not_in_tables=353
PROBLEM table row of a document not in tables2.md: | Godot version and build type, exported release build (108 files) | 4.8-stable (official)
[... 352 further PROBLEM lines of the same form: the rows of entry 3 and section 9 that still show the first repair campaign ...]
```

Exit status 1, by the document check alone: `tables2.md` is written only when no other problem was found
(`_initialize`), so the 96 files of this campaign, their log lines, R17 and the hashes raised none; entry 3 and section
9 of the budgets document still showed the first repair campaign and are composed again from `tables2.md` below.
Read from the decisions: R6 confirmed (1.579 ms, bound 1.691 ms); budget density 0.5 (render scale 2.0: density 0.5
inside, density 1 not; scale 1.0: density 0.5 and 1 inside); every Phase 02 quantity of R18 has the value of the first
repair campaign (`audio.voices_max` 5: 4 in the six 20 s runs, 5 in the three race runs at density 0.5); R9 item 5
and R19 item 2 account for every breach of the Phase 01 file; R20: **the gate is blocked** by R9 item 3 at
`density_1_scale2` (the median of the warm p99, 4.221 ms, above 4.165 ms; section 13.1.16).

### 14.2 The Phase 02 budget file (R18, R21 item 6)

`resources/benchmark/budget_phase02_flow_additions.json`: the 23 limits keep their values (each equal to the
`BUDGET_V2` value above; `PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23`); its `source` now names the build
`builds/perf_phase02_fix2`, the budget density 0.5, the nine warm runs `density_0p5_scale1_warm1..3`,
`density_0p5_scale2_warm1..3` and `races_d0p5_warm1..3` of `bench2/`, the blocked gate (KI-071) and the two files it
supersedes; the `note` and the note of `audio.voices_max` name density 0.5. `tests/benchmark/test_bench_budget_phase02.gd`
checks "budget density 0.5" and the build name instead of "density 2" (form only; its values are checked by
`check_runs.gd`).

### 14.3 The comparison batch (R12 (a) to (d), R18, R19 item 2)

`compare_batch.gd` adapted (R21 item 8): files of `bench2/`, output `compare_results2.log` (the first repair
campaign's `compare_results.log` stays); R12 (b) on the warm runs of `p01_composition`, `d4_p01_composition` and
`baseline` (`density_4_scale1` and `density_4_scale2` were not run, R7); R12 (d) and R18 on `baseline`,
`density_0p5_scale1`, `density_0p5_scale2`, `races` and `races_d0p5`.

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/compare_batch.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COMPARE_RUN n=1 rule=R12 (a) entry 2 baseline_warm2 against baseline_warm2 exit=0 verdict=BENCH_COMPARE_OK breached=none
COMPARE_RUN n=2 rule=R12 (a) entry 2 baseline_warm2 against p01_composition_warm2 exit=0 verdict=BENCH_COMPARE_OK breached=none
COMPARE_RUN n=3 rule=R12 (b), R19 item 2: Phase 01 file on p01_composition_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=4 rule=R12 (b), R19 item 2: Phase 01 file on p01_composition_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=5 rule=R12 (b), R19 item 2: Phase 01 file on p01_composition_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=6 rule=R12 (b), R19 item 2: Phase 01 file on d4_p01_composition_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=7 rule=R12 (b), R19 item 2: Phase 01 file on d4_p01_composition_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=8 rule=R12 (b), R19 item 2: Phase 01 file on d4_p01_composition_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.primitives.max,render_counts.objects.mean,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=9 rule=R12 (b), R19 item 2: Phase 01 file on baseline_warm1 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=10 rule=R12 (b), R19 item 2: Phase 01 file on baseline_warm2 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=11 rule=R12 (b), R19 item 2: Phase 01 file on baseline_warm3 exit=1 verdict=BENCH_BUDGET_BREACH breached=render_counts.draw_calls.mean,render_counts.draw_calls.max,render_counts.objects.mean,composition.distinct_materials,composition.mesh_surfaces,memory.texture_bytes.max,memory.video_bytes.max,nodes.count.max
COMPARE_RUN n=12 rule=R12 (c): 09 targets on baseline_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=13 rule=R12 (c): 09 targets on baseline_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=14 rule=R12 (c): 09 targets on baseline_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=15 rule=R12 (d), R18: Phase 02 file on baseline_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=16 rule=R12 (d), R18: Phase 02 file on baseline_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=17 rule=R12 (d), R18: Phase 02 file on baseline_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=18 rule=R12 (d), R18: Phase 02 file on density_0p5_scale1_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=19 rule=R12 (d), R18: Phase 02 file on density_0p5_scale1_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=20 rule=R12 (d), R18: Phase 02 file on density_0p5_scale1_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=21 rule=R12 (d), R18: Phase 02 file on density_0p5_scale2_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=22 rule=R12 (d), R18: Phase 02 file on density_0p5_scale2_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=23 rule=R12 (d), R18: Phase 02 file on density_0p5_scale2_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=24 rule=R12 (d), R18: Phase 02 file on races_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=25 rule=R12 (d), R18: Phase 02 file on races_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=26 rule=R12 (d), R18: Phase 02 file on races_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=27 rule=R12 (d), R18: Phase 02 file on races_d0p5_warm1 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=28 rule=R12 (d), R18: Phase 02 file on races_d0p5_warm2 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_RUN n=29 rule=R12 (d), R18: Phase 02 file on races_d0p5_warm3 exit=0 verdict=BENCH_BUDGET_OK breached=none
COMPARE_BATCH runs=29 exit0=20 exit1=9 exit2=0 log=res://development/autonomy/evidence/02-phase02-performance-fix1-1/compare_results2.log
```

Exit status 0 (no refusal). Every tool breach (all of the Phase 01 file: 30 by `p01_composition` and `baseline`, 18 by
`d4_p01_composition`) is accounted for by R9 item 5 and R19 item 2 (14.1); the Phase 02 file holds on all 15 runs,
the three race runs at density 1 included (REV-02-PERF-1).

### 14.4 Three direct runs of the comparison tool

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/baseline_warm2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_COMPARE a=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json b=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/baseline_warm2.json
a: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
b: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=9893 hash=9ce9234277b4
condition differs: preset: stress_representative -> stress_flow
metric                                                unit          a          b  delta (b-a)  delta %
----------------------------------------------  ----------  ---------  ---------  -----------  -------
frame_time_ms.mean                                      ms       1.63     2.0217      +0.3917   +24.03
frame_time_ms.median                                    ms      1.558      1.961       +0.403   +25.87
frame_time_ms.p95                                       ms      2.217      2.741       +0.524   +23.64
frame_time_ms.p99                                       ms      2.562        3.1       +0.538      +21
frame_time_ms.max                                       ms      4.547      5.224       +0.677   +14.89
frame_time_ms.mean_fps                                 FPS     613.49     494.64      -118.85   -19.37
frame_time_ms.one_percent_low_fps                      FPS     346.78        285       -61.78   -17.82
frame_time_ms.hitches_over_33_ms                    frames          0          0            0        -
frame_time_ms.hitches_over_50_ms                    frames          0          0            0        -
render_cpu_ms.mean                                      ms     0.4637     0.5164      +0.0527   +11.37
render_cpu_ms.p95                                       ms      0.576      0.675       +0.099   +17.19
render_gpu_ms.mean                                      ms     0.8864     0.8911      +0.0047    +0.53
render_gpu_ms.p95                                       ms      0.901      0.907       +0.006    +0.67
physics.time_ms.max                                     ms      0.048      0.065       +0.017   +35.42
render_counts.draw_calls.mean                        calls        264        278          +14     +5.3
render_counts.draw_calls.max                         calls        277        304          +27    +9.75
render_counts.primitives.mean                   primitives      60582      62590        +2008    +3.31
render_counts.primitives.max                    primitives      68500      71050        +2550    +3.72
render_counts.objects.mean                         objects        343        404          +61   +17.78
nodes.count.max                                      nodes        482        566          +84   +17.43
colliders.collision_shapes                          shapes         12         12            0        0
colliders.physics_bodies                            bodies          4          4            0        0
memory.static_bytes.max                              bytes          0          0            0        -
memory.video_bytes.max                               bytes  394166272  403865600     +9699328    +2.46
memory.texture_bytes.max                             bytes  310738944  311001088      +262144    +0.08
memory.buffer_bytes.max                              bytes   30453828   30524748       +70920    +0.23
pipeline_compilations.during_warmup.total        pipelines         74         75           +1    +1.35
pipeline_compilations.during_measurement.total   pipelines          0          2           +2        -
startup.composition_build_ms                            ms    107.224    231.526     +124.302  +115.93
startup.first_frame_ms                                  ms     51.497     53.953       +2.456    +4.77
startup.worst_warmup_frame_ms                           ms      22.94     49.744      +26.804  +116.84
BENCH_COMPARE_OK metrics=31 condition_differences=1
```

Exit status 0.

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/baseline_warm2.json budget=res://resources/benchmark/budget_phase01_stress_corridor.json
budget: Phase 01 stress corridor scene budgets (provisional)
result: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=1 quality=high render_scale=1 run_kind=warm frames=9893 hash=9ce9234277b4
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165        3.1    +1.065      ok
render_counts.draw_calls.mean            max 267        278       -11  BREACH
render_counts.draw_calls.max             max 285        304       -19  BREACH
render_counts.primitives.mean         max 116552      62590    +53962      ok
render_counts.primitives.max          max 135392      71050    +64342      ok
render_counts.objects.mean               max 346        404       -58  BREACH
composition.distinct_materials            max 55         91       -36  BREACH
composition.mesh_surfaces                max 268        304       -36  BREACH
memory.texture_bytes.max           max 310738944  311001088   -262144  BREACH
memory.video_bytes.max             max 394166272  403865600  -9699328  BREACH
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters             max 10         10         0      ok
composition.particle_count               max 376        376         0      ok
nodes.count.max                          max 482        566       -84  BREACH
colliders.collision_shapes                max 12         12         0      ok
colliders.physics_bodies                   max 4          4         0      ok
BENCH_BUDGET_BREACH limits=17 breaches=8
```

Exit status 1 (the eight breaches are the Phase 02 additions of R9 item 5, accounted for in entry 3 section 10).

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/races_d0p5_warm1.json --budget=res://resources/benchmark/budget_phase02_flow_additions.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_BUDGET result=res://development/autonomy/evidence/02-phase02-performance-fix1-1/bench2/races_d0p5_warm1.json budget=res://resources/benchmark/budget_phase02_flow_additions.json
budget: Phase 02 FLOW additions of the stress corridor (provisional)
result: label=races_d0p5_warm1 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_flow layers=all density=0.5 quality=high render_scale=1 run_kind=warm frames=169809 hash=1d31deb282f3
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
audio.voices_max                                     max 5      5         0      ok
phase02_additions.total.nodes                       max 77     77         0      ok
phase02_additions.total.multimesh_instances        max 496    496         0      ok
phase02_additions.total.mesh_surfaces               max 36     36         0      ok
phase02_additions.total.distinct_materials          max 36     36         0      ok
BENCH_BUDGET_OK limits=23 breaches=0
```

Exit status 0.

The lines of run 1 of `compare_results2.log` (lines 10 to 47) are the lines of the first direct run above, one for
one; runs 10 and 27 of the batch give the verdict, exit status and limits breached of the second and third.

### 14.5 The default Phase 00 composition on this tree (a probe, not a measurement)

The probe of section 9.5 ran before the change of KI-071 (section 11), so it was run again on the tree of the
builds of this campaign:

```
$ tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=probe_default2 --out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/probe/probe_default2.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BENCH_RESULT valid=false reason="headless display server: nothing is rendered" label=probe_default2 preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=unspecified renderer=forward_plus/d3d12 viewport=64x64 frames=145 mean_ms=- median_ms=- p95_ms=- p99_ms=- max_ms=- low1_fps=- hitch33=- hitch50=- cpu_ms=- gpu_ms=- draw_calls=- primitives=- hash=d95c160cd165 out=res://development/autonomy/evidence/02-phase02-performance-fix1-1/probe/probe_default2.json
```

Exit status 0. `probe/probe_default2.json` line 326: `"hash": "d95c160cd165c54f73864dbda27a6d35a2c5bb39c0f171790f851d2d638285ad"`;
lines 505 to 508: `"simulation": "not_built"`, `"hud": "not_built"`, `"flow_fx": "not_built"`, `"audio": "not_built"`.

### 14.6 Entry 3 and section 9 composed from the second campaign

`compose_docs.gd` now reads `tables2.md` and two new templates, `entry3_template2.md` (entry 3 rewritten for this
campaign: its gate, the change of KI-071, the two earlier campaigns as superseded in section 1.1, the sentences
of REV-02-PERF-4 kept correct: section 4.3 names the Powerstep charge as the tier, and no sentence says that the
first campaign's effects ran at their caps) and `budgets9_template2.md`; the first repair campaign's templates and
`tables.md` stay as they were. The table of R19 item 3 has no row in this campaign and is not inserted (section
10.2 of entry 3 says so). `check_runs.gd`: one more display change (the outcome cell of R19 when
`density_4_scale1` has no run; the verdict `_r15_outcome` is unchanged).

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/compose_docs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COMPOSED document=res://docs/PERFORMANCE_REPORT.md heading_found_before=true kept_chars=142748 kept_sha256=faa466dfdad90925 kept_equal=true original_ended_with_newline=true composed_lines=1371 tables_inserted=39 readback_equal=true
COMPOSED document=res://docs/PERFORMANCE_BUDGETS.md heading_found_before=true kept_chars=33309 kept_sha256=3f88ccb2aff6df5e kept_equal=true original_ended_with_newline=true composed_lines=207 tables_inserted=5 readback_equal=true
COMPOSE_DOCS jobs=2 failed=0 tables_available=40
```

Then `check_runs.gd` (exit status 1; the lines that differ from section 14.1 are quoted): `DOCUMENT_CHECK
tables_rows=473 found_in_entry_3=471 document_rows=534 budgets_section_lines=208 rows_not_in_tables=2`, the two
`PROBLEM` lines being the R19 row of the rules table, whose outcome cell the display change had rewritten after
the tables were composed; `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:96,hitch50:96`; `RUN_WINDOW
first_scene_ready_utc=2026-12-26T12:27:05 last_scene_ready_utc=2026-12-26T14:20:06`; `RUN_GAP_SMALLEST gap_s=-0.222
earlier=density_0p5_scale2_warm2 earlier_started_utc=2026-12-26T13:07:37 earlier_end_computed=1798290482.086
later=density_0p5_scale2_warm3 later_started_utc=2026-12-26T13:08:03 later_start_computed=1798290481.864
started_utc_resolution_s=1`; `RUN_INTEGRITY files=96 problems=2 not_counted=0 log_result_lines=96/96
log_commands=96/96 same_machine_record=96/96 min_gap_between_runs_s=-0.222`; `CHECK_RUNS_FAILED`. The four
placeholders of the template (run integrity, machine record, run window, smallest gap) were filled from these
lines, and both documents composed again:

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/compose_docs.gd
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COMPOSED document=res://docs/PERFORMANCE_REPORT.md heading_found_before=true kept_chars=142748 kept_sha256=faa466dfdad90925 kept_equal=true original_ended_with_newline=true composed_lines=1377 tables_inserted=39 readback_equal=true
COMPOSED document=res://docs/PERFORMANCE_BUDGETS.md heading_found_before=true kept_chars=33309 kept_sha256=3f88ccb2aff6df5e kept_equal=true original_ended_with_newline=true composed_lines=207 tables_inserted=5 readback_equal=true
COMPOSE_DOCS jobs=2 failed=0 tables_available=40
```

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-1/check_runs.gd
[the HEADLINE_DIAGNOSIS, DECISION and BUDGET_V2 lines of section 14.1, unchanged]
PHASE02_FILE_CHECK limits=23 equal_to_the_runs=23 provisional=true
DOCUMENT_CHECK tables_rows=473 found_in_entry_3=472 document_rows=534 budgets_section_lines=208 rows_not_in_tables=0
HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:96,hitch50:96
RUN_WINDOW first_scene_ready_utc=2026-12-26T12:27:05 last_scene_ready_utc=2026-12-26T14:20:06
RUN_GAP_SMALLEST gap_s=-0.222 earlier=density_0p5_scale2_warm2 earlier_started_utc=2026-12-26T13:07:37 earlier_end_computed=1798290482.086 later=density_0p5_scale2_warm3 later_started_utc=2026-12-26T13:08:03 later_start_computed=1798290481.864 started_utc_resolution_s=1
RUN_INTEGRITY files=96 problems=0 not_counted=0 log_result_lines=96/96 log_commands=96/96 same_machine_record=96/96 min_gap_between_runs_s=-0.222
CHECK_RUNS_OK
```

Exit status 0. Every table row of entry 3 and of section 9 is a row of `tables2.md`; the one row of `tables2.md`
that entry 3 does not show is the header of the empty R19 item 3 table. The verdict of R20 stands: **the gate is
blocked** (R9 item 3 at `density_1_scale2`).

### 14.7 Session 10 (2026-12-26): the registers, the final import and test runs, the diff of the documents

**Registers and documents (no measured run; every number below is quoted from entry 3 of this campaign, from
`compare_results2.log` or from the result files of `bench2/`).**

- `docs/KNOWN_ISSUES.md`: one sentence with the second campaign each in KI-022 (two rendered probe runs of the
  editor binary, six diagnostic runs, 96 measured runs between 12:27:05 and 14:20:06 UTC, two preflight runs),
  KI-023 (the race runs), KI-027 (a search of `bench2/`: `static_peak_bytes` and `os_static_memory_usage` read 0 in
  all 92 release files, 184 lines, and `process_memory_source` is null in all 92), KI-029 (the sweep: budget density
  0.5; the proxy points read more GPU time than in the first repair campaign), KI-043 (seven frames over 33 ms in
  six of the twelve race runs, one of them, 46.200 ms, in the middle of race 3 of `races_d0p5_warm2`; one sentence
  added to its impact cell too), KI-066 (the run times below), and in section E KI-061, KI-062 and KI-070; the
  dated header note of the second campaign names them; section H has a second row of this task. Session 9 had
  added the sentences of KI-069 and KI-071 and that header note. No entry was added or closed (71 entries).
- `docs/DEVELOPMENT_STATUS.md`: the row of the first repair campaign (row 341) gains an italic note at the start of
  its third cell (superseded by the next row; not rewritten); a new row of the second campaign follows it. In the
  row of task `02-phase02-performance` (row 340, uncommitted text of this lineage) the cause in one parenthesis is
  corrected: the tier of sparks and lit pips is the Powerstep charge, not the combo (dated; REV-02-PERF-4).
- `docs/BENCHMARKING.md` section 16.13: the repair bullet gains the second campaign (builds `perf_phase02_fix2`,
  `bench2/`, budget density 0.5, `races_d0p5`, composed from `tables2.md`), and the "Limits" bullet, uncommitted
  text of task `02-phase02-performance` that named the combo as the tier, now names the Powerstep charge (dated;
  REV-02-PERF-4). `git grep -n "pips of tiers 2 and 3 are built and counted" HEAD -- docs/BENCHMARKING.md` printed
  nothing (no match): the old sentence was never committed.
- `docs/TESTING_GUIDE.md`: the repair paragraph gains the run times of the second campaign.

**Import and test runs** (the lines that decide are copied into `run_tests_session10.log` of this folder):

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[ DONE ] first_scan_filesystem
[ DONE ] loading_editor_layout
```

Exit status 0; no `SCRIPT ERROR:` and no `Parse Error:` line.

```
$ tools/dev/run_tests
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59835 since_engine_start_msec=60024
TESTS_INFO passed=865 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=866 failed=1
```

Exit status 1. The failing test lay in the part of the output that the tool result truncated, so the hygiene
suite was run alone:

```
$ tools/dev/run_tests -- --filter=tests/hygiene
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/benchmark/test_bench_budget_phase02.gd:31 has 102 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_DURATION run_msec=8059 since_engine_start_msec=8254
TESTS_SUMMARY suites=1 tests=7 failed=1
```

Exit status 1. Line 31 was written in session 9 (section 14.2). Fix: the test reads the `source` text of the
budget file once into a local and makes the same three `check_contains` calls on it; no check was removed or
changed. Then:

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[ DONE ] first_scan_filesystem
[ DONE ] loading_editor_layout
```

Exit status 0; no `SCRIPT ERROR:` and no `Parse Error:` line.

```
$ tools/dev/run_tests
TEST_SUITE res://tests/benchmark/test_bench_budget_phase02.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=3 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=5324 suite=res://tests/race/test_recorded_scripts.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59508 since_engine_start_msec=59698
TESTS_INFO passed=866 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=866 failed=0
```

Exit status 0, 0.49 s below 60 s (KI-066). The only `ERROR:` blocks are the three deliberate probes of
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one).

```
$ tools/dev/run_tests -- --long
TESTS_LONG held_back=0 included=16
TESTS_DURATION run_msec=106566 since_engine_start_msec=106764
TESTS_INFO passed=882 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=882 failed=0
```

Exit status 0: the first long run after the change of KI-071 (session 7 ran the default run only). No document
that this session changed is read by a suite (session 6, section 10.2), so the runs above stand for the final tree.

**The diff of the documents and of the project files:**

```
$ git diff HEAD --numstat -- docs/PERFORMANCE_BUDGETS.md docs/PERFORMANCE_REPORT.md project.godot export_presets.cfg
208	0	docs/PERFORMANCE_BUDGETS.md
1397	1	docs/PERFORMANCE_REPORT.md
```

```
$ git diff HEAD --stat -- project.godot export_presets.cfg
```

No output: `project.godot` and `export_presets.cfg` equal the commit.

```
$ git diff HEAD -U0 --no-color -- docs/PERFORMANCE_REPORT.md
diff --git a/docs/PERFORMANCE_REPORT.md b/docs/PERFORMANCE_REPORT.md
index 2408bfe..812a342 100644
--- a/docs/PERFORMANCE_REPORT.md
+++ b/docs/PERFORMANCE_REPORT.md
@@ -9 +9,2 @@ Section numbers restart in every entry. `docs/PERFORMANCE_BUDGETS.md` cites the
-Its section 8 (the Phase 01 derivation, 2026-12-25) cites the sections of entry 2.
+Its section 8 (the Phase 01 derivation, 2026-12-25) cites the sections of entry 2, and its section 9 (the
+quantities that Phase 02 adds, 2026-12-26) cites the sections of entry 3.
@@ -1458,0 +1460,1395 @@ Lists, not tables: every table of this entry is a table of `EV/tables.md`.
[1395 added lines: the dated note of KI-063 after entry 2, then entry 3; the tool kept the full output of 131 KB
outside the repository]
```

Two hunks: the preamble sentence of line 9 and the lines appended after the last line of entry 2 (2 + 1395 = 1397
added lines, 1 removed), so entry 2 changes only by its dated note. `docs/PERFORMANCE_BUDGETS.md` adds lines only
(section 9). `git rev-parse HEAD` printed `0f4f098661e720d166e7da1e10c9f52aaa86adb9`, the commit of every run.

**Outcome of the task.** Every finding of the review is repaired with fresh evidence (REV-02-PERF-1: the voices
limit from full races at the budget density, 15 of 15 warm runs inside the Phase 02 file; REV-02-PERF-2: R19
written before its runs, R9 item 5 beside it; REV-02-PERF-3: every FLOW effect drawn at its cap in every run with
the effects on, R17; REV-02-PERF-4: the scope and the tier sentences; REV-02-PERF-5: section G labelled as a dated
snapshot). **The performance gate of Phase 02 stays recorded as blocked** (R20; KI-071): with every FLOW effect at
its cap, density 1 under the render-scale 2.0 proxy reads a median warm p99 of 4.221 ms against 4.165 ms (R9 item
3). The task therefore does not report complete.
