# Handover: 01-performance-baseline

## Goal
Entry 2 of `docs/PERFORMANCE_REPORT.md` (Phase 01 baseline on the exported release build of the stress
corridor, Forward+ on D3D12 per TD-043, 60 ticks/s per TD-041), new dated section of
`docs/PERFORMANCE_BUDGETS.md` (confirm/refine budgets by its section 6), new assumption entry superseding
A-041 (reserved share measured), budget file `resources/benchmark/budget_phase01_stress_corridor.json` + form
test, full race + 5 consecutive races, KI updates (KI-023, KI-029, KI-036, others touched), task log row.

## State at the end of session 1 (2026-12-25)
- **Step 1 is DONE** (per-race record): edited `scripts/benchmark/bench_corridor.gd`, `bench_stress_actors.gd`,
  `bench_stress_corridor.gd`, `benchmark.gd`, `bench_recorder.gd`; new `tests/benchmark/test_bench_races.gd`.
  `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/benchmark` 11 suites, 102 tests, 0 failed
  (logged in `development/autonomy/evidence/01-performance-baseline/COMMANDS.md` section 1.1). Not yet done:
  the full `tools/dev/run_tests` (check the 60 s limit, KI-059), the doc of the `races` key
  (`docs/BENCHMARKING.md` new section 16.11 + section 4 table row), `docs/TESTING_GUIDE.md` if it lists suites.
- No export and no rendered run yet. Reading is done (do not re-read the long documents; use Grep).
- Facts gathered (verified by reading):
  - Last assumption is A-052 (docs/TECHNICAL_PLAN.md line ~87): the new entry is **A-053**; A-041 (line 76)
    gains "**Superseded by A-053**" at its end. Last decision TD-043.
  - KI count after 01-renderer-repeat: 6 BLOCKED, 9 UNVERIFIED, 31 OPEN, 14 resolved, 60 entries. KI-036 is
    in section D (report entry 1 section 14 last row says "Not done yet"; REV-00-performance-baseline-1.json
    records PASS 2026-12-23 for snapshot `7daf8f9` — re-read the record's sha/recorded_at before writing).
  - Stress corridor: presets `stress_representative` (hash `9ce9234277b4`), `stress_heavy` (`bd729efc1507`),
    switches `--simulation=on|off`, `--hud=on|off`; layers track,facades,crowd,skyline,train,racers,fx.
    A race of four ends at tick 3794 (63.23 s incl. 3 s countdown) and restarts in place
    (`BenchStressActors._start_race`, called from `advance_to` when `driver.is_running()` is false).
  - Harness records no per-race data today (only `growth` first/last 10 s windows, `simulation.races`).
  - Renderer-repeat exported-build medians (A/B/C): p99 2.627 ms (representative), heavy, 3.969 ms (heavy at
    render scale 2.0): density 4 at scale 2.0 may exceed 4.165 ms -> budget point may be density 2.
  - Exported command form (TD-042): `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080
    --disable-vsync [--clear-shader-cache] -- --run=benchmark --preset=stress_representative ... --out=results/<file>.json`
    writes `builds/<name>/results/`. Copy byte for byte with an evidence script (model:
    `development/autonomy/evidence/01-renderer-repeat/copy_exported_results.gd`), index with
    `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=<folder>`,
    tables + log + document check with an evidence `check_runs.gd` (model:
    `development/autonomy/evidence/01-renderer-repeat/check_runs.gd`, its `_check_document`).
  - Do NOT call `tools/dev/export` (KI-030, denied 3 times); use the engine command (A-042):
    `tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_baseline/perf_baseline.exe` and
    `tools/dev/godot --headless --export-debug "Windows Desktop" builds/perf_baseline_debug/perf_baseline_debug.exe`.
    `builds/.gdignore` exists. Write a `README.txt` into each new build folder first (Write creates the folder).
    Never put an `override.cfg` there. After export: `git diff HEAD -- project.godot export_presets.cfg` empty.
  - Issue one rendered run per tool call, never two in one message (runs must not overlap).

## Plan (decided; follow it)
1. **Harness addition (additive, before the export):** per-race record for the stress corridor.
   - `BenchCorridor.races_begun() -> int` (0) overridden by `BenchStressCorridor` (from a new getter
     `BenchStressActors.races_begun()` returning `_races`).
   - `benchmark.gd` MEASURE phase: after `_corridor.advance_to`, if `races_begun()` grew, call
     `_recorder.note_race_start(index, scenario_seconds)`; at `_begin_measure` note the race in progress.
   - `BenchRecorder`: race boundaries as the index of the next frame sample (a restart's cost lands in the
     next sample); snapshots tagged with the race index; `races_record()` -> per race: index, begun in the
     measurement (bool), begin scenario s, frames, seconds, mean ms, p99 ms, max ms, hitches >33 / >50,
     `start_window_max_ms` (longest frame of the first 1.0 s of the race), snapshots, static memory max/last,
     video memory max/last, node count max/last, object count max/last; plus `complete_races` and growth from
     the first to the last complete race of static memory, nodes, objects (last values).
   - Result key `races` (stress corridor only) — document in `docs/BENCHMARKING.md` section 4/16; unit test of
     the recorder in `tests/benchmark/` (fast; default run is at ~57.4 s of 60 s, KI-059).
2. `tools/dev/import`, `tools/dev/run_tests` (log both in COMMANDS.md).
3. Export release + debug builds (above); log.
4. Write the **rules before any run** into `COMMANDS.md` section 2: unreserved share in force 4.165 ms
   (A-041); "stays inside" = median of warm p99 <= limit; recommended profile = highest of high/medium/low whose
   baseline stays inside; density sweep doubles from 0.5 at render scale 1.0 and 2.0, 3 warm per point, ends at
   the first point that exceeds; budget density = highest inside at both; full corridor (racers, simulation,
   HUD, fx on) is what is judged (section 6 as written); reserved cost = baseline minus scenery-only
   (track..train, `--simulation=off --hud=off`), p99 and mean medians; share rule: measured cost <= 4.165 ms ->
   share of one half confirmed by A-053 (rest stays unverified assumption for audio, card effects,
   networking, final athletes); > 4.165 ms -> share raised to the measured cost by A-053 and the sweep judged
   on the new unreserved share; safety stops (density 64, 10 min, >8 GiB memory, 2 failures at a point); race
   definitions (start window = first 1.0 s of a race; complete race; growth = last complete minus first).
   Each configuration: 1 cold run (`--clear-shader-cache`, `--run-kind=cold`) then 3 warm runs.
5. Runs on `builds/perf_baseline/perf_baseline.exe` (all `--quality=<p> --seed=20261222 --warmup=5
   --duration=20` unless stated; labels = file names):
   baseline (all layers, sim on, HUD on); layers cumulative: `track`, `+facades`, `+crowd`, `+skyline`,
   `+train` (all with `--simulation=off --hud=off`), `+racers` (sim off, HUD off), `+simulation` (HUD off),
   `+hud` (= all minus fx), baseline = +fx; medium; low (labelled lower-spec proxy); 1280x720; render scale 2.0;
   density sweep 0.5,2,4,8,16,32 at 1.0 and 0.5,2,4,... at 2.0; race runs `--warmup=0 --duration=330`
   (5 complete races + start of the 6th) on release (frame times) and debug build (memory, labelled).
   Optionally a second block of baseline warm runs at the end to show drift.
6. Copy, index (`bench/`, `bench_debug/`), `check_runs.gd` -> `tables.md`; compare tool: entry 2 baseline vs
   entry 1 exported baseline (`development/autonomy/evidence/00-performance-baseline/bench_exported/exported_high_warm*.json`)
   and vs entry 1 editor baseline; budget file + compare tool on a representative result.
7. Documents: report entry 2 (+ dated note in entry 1 section 14 for KI-036, no other change), budgets dated
   section 8 (old values kept), A-053, BENCHMARKING.md, KNOWN_ISSUES.md, DEVELOPMENT_STATUS.md log row,
   TESTING_GUIDE.md if tests added. Re-run import + tests at the end.

## State in session 2 (2026-12-25)
- Steps 1-4 DONE. Full `tools/dev/run_tests` exit 0 (699 tests, 57.2 s) after a hygiene fix (comment of
  `tests/benchmark/test_bench_races.gd` line 14 split; COMMANDS 1.2). Both builds exported (exit 0), diff of
  project.godot/export_presets.cfg empty, preflights OK, `races` key present (COMMANDS 1.3).
- **Rules R1-R12 are written in COMMANDS.md section 2** (binding; do not change them after runs started).
  Config names/labels = file names `<config>_<cold1|warm1|warm2|warm3>`; table of configs in R4.
- Evidence script `copy_exported_results.gd` written (`-- --only=<bench|captures|bench_debug|preflight>`,
  `--new` copies only new/changed files).
- Runs (section 3 of COMMANDS.md) in the order of R4: see the list in COMMANDS.md section 3 for progress.
- Progress (logged = in COMMANDS.md section 3 with command + BENCH_RESULT line): DONE and logged:
  `baseline` (3.1; median warm p99 2.562 ms; capture `results/baseline.png`), `layers_1_track` (3.2; 1.281),
  `layers_2_facades` (3.3; 1.539), `layers_3_crowd` (3.4; 1.555), `layers_4_skyline` (3.5; 1.573),
  `layers_5_train` (3.6; 1.600), `layers_6_racers` (3.7; 1.998), `layers_7_simulation` (3.8; 2.000),
  `layers_8_hud` (3.9; 2.431; R6 applied: reserved cost 0.962 ms -> share confirmed, unreserved 4.165 ms),
  `quality_medium` (3.10; 2.323), `quality_low` (3.11; 2.152; R5: recommended = high), `res_720p` (3.12;
  2.546), `density_1_scale2` (3.13; 3.942), `density_0p5_scale1` (3.14; 2.545). Result files are in
  `builds/perf_baseline/results/` (copy later with `--new`). Logged also: `density_2_scale1` (3.15; 2.553),
  `density_4_scale1` (3.16; 2.575), `density_8_scale1` (3.17; 2.515), `density_16_scale1` (3.18; 2.599).
  `density_32_scale1` (3.19; 2.625). `density_64_scale1` (3.20; 2.976; scale 1.0 = capacity not reached, logged).
  Logged: `density_0p5_scale2` (3.21; 3.897), `density_2_scale2` (3.22; 3.983), `density_4_scale2` (3.23;
  4.082, inside), `density_8_scale2` (3.24; 4.167 EXCEEDS by 0.002) -> sweep done, **budget density 4**.
  `races` (3.25) DONE and logged: cold1, warm1-3 (warm3 has 1 hitch > 33 ms, 39.422 ms: find its race in the
  per-race record). `races_debug` (3.26): **cold1 DONE and logged** (1 hitch > 33 ms, 36.508 ms).
- Note: density 2 gives the composition hash `bd729efc1507` (= `stress_heavy`). Rule: log each run right after
  it; never invent output (re-run if a line is lost). Each run = its own tool call, never two at once.

## Session 2 ended at the supervisor's request (context 75%), status partial
Measured outcomes so far (all exported release build, medians of 3 warm runs, p99 ms):
- baseline 2.562 (2.497-2.599), mean 1.630; reserved cost (R6) = 2.562 - 1.600 (`layers_5_train`) = 0.962
  (bound 1.011) -> A-053 **confirms** the half share; unreserved share stays 4.165 ms. Recommended profile high.
- Layers L1..L8: 1.281, 1.539, 1.555, 1.573, 1.600, 1.998 (+racers 0.398), 2.000 (+sim 0.002), 2.431 (+HUD
  0.431); baseline +fx 0.131. medium 2.323, low 2.152 (lower-spec PROXY), 720p 2.546 (CPU-bound frame: GPU
  0.52 vs 0.88 ms, same frame time), render scale 2.0 3.942.
- Sweep scale 1.0: d0.5 2.545, d1 2.562, d2 2.553, d4 2.575, d8 2.515, d16 2.599, d32 2.625, d64 2.976 ->
  capacity not reached. Scale 2.0: d0.5 3.897, d1 3.942, d2 3.983, d4 4.082, d8 4.167 (exceeds by 0.002) ->
  **budget density 4** (same as Phase 00). No breach of R9 so far (baseline inside; budget density >= 1).
- Races (release): 5 complete races per run (races begin 0, 63.25, ..., 316.26 s); restart first frames ~5-6
  ms; race-1 start window max 26.9-28.9 ms (pipeline compile with no warm-up); no hitch > 50 ms.

## Next actions (session 3, in this order)
1. `races_debug_warm1`, `_warm2`, `_warm3` on `builds/perf_baseline_debug/perf_baseline_debug.exe` with
   `--resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_representative --quality=high
   --seed=20261222 --warmup=0 --duration=330 --run-kind=warm --label=races_debug_warmN
   --out=results/races_debug_warmN.json`; append each to COMMANDS.md 3.26 (remove the "Session 2 ended" line).
2. Copy: `tools/dev/godot --headless -s res://development/autonomy/evidence/01-performance-baseline/copy_exported_results.gd`
   (all sources; output is long, ~110 lines: log a summary + the final COPY_EXPORTED_RESULTS line).
3. Index `bench/` and `bench_debug/` with `scripts/benchmark/tools/index_results.gd -- --dir=<folder>` (Grep
   `index_results` in `development/autonomy/evidence/01-renderer-repeat/COMMANDS.md` for the exact form).
4. Write `check_runs.gd` in the evidence folder (data-driven on the R4 configurations; model
   `01-renderer-repeat/check_runs.gd`: check conditions + user args + each `$` command and BENCH_RESULT line
   exactly once in COMMANDS.md; compute R5-R10 from the files) -> `tables.md` (baseline with every 09
   statistic, layers + reserved cost, quality/resolution/scale, sweep at both scales, budget values V1 at density
   4 vs V0 of PERFORMANCE_BUDGETS 5.2, race tables per race + growth, debug memory per race, entry-1 medians).
   Once entry 2 exists, check that its table rows equal tables.md rows (`_check_document`).
5. Budget file `resources/benchmark/budget_phase01_stress_corridor.json` (schema `fourward.benchmark.budget/1`,
   p99 limit 4.165 + V1 of every row) + form test under `tests/benchmark/`; compare tool on `baseline_warm2`
   against it and against `budget_09_reference_targets.json`; R11 comparisons (entry 1
   `00-performance-baseline/bench_exported/exported_high_warm2.json` and `bench/quality_high_warm2.json`).
6. Documents: report entry 2 (+ dated KI-036 note in entry 1 section 14 only), PERFORMANCE_BUDGETS new dated
   section 8, TECHNICAL_PLAN A-053 (+ "Superseded by A-053" at A-041), BENCHMARKING (16.11 `races` key + section
   4 row), KNOWN_ISSUES (KI-023, KI-029, KI-036, KI-059 sentence, counts), DEVELOPMENT_STATUS log row,
   TESTING_GUIDE if it lists suites. Then `tools/dev/import`, `tools/dev/run_tests`; log both.
