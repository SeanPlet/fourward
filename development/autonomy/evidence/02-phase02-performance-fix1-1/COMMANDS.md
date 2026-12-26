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
