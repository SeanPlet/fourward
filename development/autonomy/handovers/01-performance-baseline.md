# Handover: 01-performance-baseline

## Goal
Entry 2 of `docs/PERFORMANCE_REPORT.md` (Phase 01 baseline on the exported release build of the stress
corridor, Forward+ on D3D12 per TD-043, 60 ticks/s per TD-041), new dated section 8 of
`docs/PERFORMANCE_BUDGETS.md` (confirm/refine budgets by its section 6), new assumption A-053 superseding
A-041 (reserved share measured), budget file `resources/benchmark/budget_phase01_stress_corridor.json` + form
test, full race + 5 consecutive races, KI updates (KI-023, KI-029, KI-036, new KIs), task log row.

## DONE (sessions 1-3; all logged in `development/autonomy/evidence/01-performance-baseline/COMMANDS.md`)
- Harness per-race record (`races` key) + `tests/benchmark/test_bench_races.gd` (3 tests); import + full
  run_tests exit 0 (699 tests, 57.2 s) — COMMANDS 1.1-1.2. Builds exported (engine command, A-042), diff of
  project.godot/export_presets.cfg empty — 1.3. Rules R1-R12 — section 2 (binding; never change).
- ALL 104 runs done and logged (section 3; every run valid, none repeated). Copy (107 files byte-identical) and
  index: `bench/INDEX.md` (100 files, 25 configs), `bench_debug/INDEX.md` (4) — section 4.
- Control experiment `instrument_memory_replay.gd` (section 5) -> `memory_replay/instrument_memory_replay.json`.
- Do NOT re-read the long docs; everything needed is below.

## Measured outcomes (exported release build, median of 3 warm runs, p99 ms)
- baseline 2.562 (2.497-2.599), mean 1.630, 1 % low 346.78, hitches 0. Recommended profile (R5) = high
  (medium 2.323, low 2.152 = lower-spec PROXY on the reference PC). 720p 2.546 (GPU 0.52 vs 0.89: CPU-bound
  frame); render scale 2.0 3.942.
- Layers L1..L8 (configs `layers_1_track` .. `layers_8_hud`): 1.281, 1.539, 1.555, 1.573, 1.600, 1.998, 2.000,
  2.431; baseline = +fx. R6: reserved cost = 2.562 - 1.600 = 0.962 ms (bound 2.599 - 1.588 = 1.011) <= 4.165
  -> A-053 CONFIRMS the half share; unreserved stays 4.165 ms; unmeasured rest 3.203 ms (audio, card effects,
  networking, final athletes). Items: racers +0.398, sim +0.002, HUD +0.431, fx +0.131.
- Sweep scale 1.0: d0.5 2.545, d1 2.562, d2 2.553, d4 2.575, d8 2.515, d16 2.599, d32 2.625, d64 2.976 ->
  capacity not reached. Scale 2.0: 3.897, 3.942, 3.983, 4.082 (d4 inside), d8 4.167 exceeds by 0.002 ->
  **budget density 4** (same as Phase 00). No R9 breach so far.
- Races (release, `races_*`): 5 complete races per run (begun 0, 63.25, 126.50, 189.75, 253.00, 316.26 s);
  restart first frames ~5-6 ms; race-1 start window max 26.9-39.4 ms (warm3: one hitch > 33 ms = 39.422 in
  race 1's first second); no hitch > 50 ms. Release growth: nodes 0, objects 0, VRAM +131,072 B (once, race 2).
- Debug (`races_debug_*`, memory source): static growth race1->race5 = 4,445,596 B in all 4 runs (> 4 MiB
  tolerance 4,194,304) BUT the replay of the recorder's own buffers explains 4,430,300 B (same steps);
  unexplained 15,296 B (13,268 at first restart, then ~0.7 KB/race). Per R10: record as defect (NEW KI: the
  per-race memory record includes the recorder's own storage, 24 B/frame + snapshot series) + proposed
  follow-up task (subtract/pre-size recorder buffers, re-run). Not a breach of R9.
- Instrument artefact (NEW KI): `simulation.hazard_visual_error_m` 0.166674 m in runs with
  `ticks_after_interval` 1: `BenchStressCorridor.on_measure_end` calls `finish_interval()` before
  `hazard_error_m()`; train 600 m / 60 s (resources/maps/stress_corridor_course.tres) = 0.1667 m per tick.
  Harness NOT changed (builds frozen); propose follow-up.
- Entry 1 exported comparison sets (00-performance-baseline/bench_exported/): `exported_high_warm1-3` (baseline),
  `exported_proxy_scale2_warm1-3`, `exported_density_4_scale1_warm1-3`, `exported_density_4_scale2_warm1-3`,
  `exported_density_8_scale2_warm1-3`. Entry 1 editor baseline run for the tool: `bench/quality_high_warm2.json`.
- Review of 00-performance-baseline (for the KI-036 dated note in entry 1 section 14, last row "Independent
  review of this entry | Not done yet"): `development/autonomy/reviews/REV-00-performance-baseline-1.json`,
  verdict PASS, reviewed_sha 7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a, recorded_at 2026-12-23T06:09:36Z.

## SESSION 4 progress (logged in COMMANDS.md section 7)
- 7.1 DONE: `resources/benchmark/budget_phase01_stress_corridor.json` (17 limits) + `tests/benchmark/
  test_bench_budget_phase01.gd` (4 tests); import exit 0; run_tests filter benchmark exit 0 (12 suites, 106).
- 7.2 DONE: check_runs.gd re-run: `BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 provisional=true`, OK.
  tables.md gains R9 (4) row (line 81) and table "Runs against the budget files" (lines 233-240).
- 7.3/7.4 DONE: compare tool vs both budget files (exit 0, 0 breaches) and R11 both pairs (exit 0).
- DONE in docs/PERFORMANCE_REPORT.md: dated KI-036 note after entry 1 section 14 table; `# Entry 2` sections
  1-9 written (1 scope, 2 hardware, 3 method, 4 baseline 4.1 metrics + 4.2 rules table, 5 layers 5.1-5.3,
  6 profiles, 7 resolution, 8 sweep 8.1-8.3, 9 cold runs). File ends with section 9's last bullet
  ("...so the start of race 1 is inside their numbers (section 11).").
## STATE at the end of session 4 (stopped by the supervisor at 75 % context; status partial)
- ALSO DONE in session 4 (after checkpoint 3): TECHNICAL_PLAN A-053 appended after A-052; A-041 row ends
  ". **Superseded by A-053** |"; one added line after "It is A-041." BENCHMARKING: section 4 table row `races`
  + bullet "Addition of task `01-performance-baseline`"; new 16.11 (per-race record) and 16.12 (Phase 01 budget
  file) at the end of the file. NOT yet logged in COMMANDS.md (log these doc edits in section 8).
- **NEXT ACTION (session 5), in this order:**
  1. KNOWN_ISSUES.md (line refs: header notes end line 89; KI-023 line 150; KI-029 154; KI-043 156; KI-058 168;
     KI-059 169; section C ends at KI-060 line 170; KI-036 line 186 in section D -> move to section E with
     evidence = entry 1 dated note; find section E with Grep "^## E"): add header note "_Updated by task
     `01-performance-baseline` on 2026-12-25 at HEAD `e98fd61`..._" with count AFTER: 6 BLOCKED, 9 UNVERIFIED,
     32 OPEN, 15 resolved = 62 entries (before 6/9/31/14 = 60; KI-036 resolved, KI-061 + KI-062 new OPEN).
     KI-023: race/consecutive races/start+restart stalls/memory per race now measured (entry 2 section 11;
     restarts <= 6.483 ms, race-1 first second 26.919-39.422 ms, release growth nodes 0 objects 0 VRAM
     +131,072 B once); stays OPEN for network rates (Phase 05), championship (06), scene-change loading (09).
     KI-029: Phase 01 margin d4 inside by 0.083 ms, d8 exceeds by 0.002 ms (4.136-4.199), stays OPEN.
     KI-043: sentence on 39.422 ms (races_warm3) and 36.508 ms (races_debug_cold1), both race-1 first second.
     KI-058: Phase 01 texture row refined to 310,738,944 = present value, first measured budget, no capacity.
     KI-059: new full-run duration (from step 4 below). NEW KI-061 (section C): per-race memory record holds
     recorder storage (4,430,300 of 4,445,596 B; 15,296 B left; replay on editor binary; follow-up: exclude or
     pre-size buffers, re-run races_debug on a new debug export). NEW KI-062: hazard check after
     finish_interval() in 9 runs with ticks_after_interval 1 (0.166661-0.166674 m) + network.status text says
     "not applicable in Phase 00"; follow-up harness fix + test.
  2. ARCHITECTURE.md section 5: add `01-performance-baseline` to the task list (line ~2345) and one sentence to
     the "Benchmark harness" row (per-race record `races`, BENCHMARKING 16.11; budget file 16.12; evidence path).
  3. DEVELOPMENT_STATUS.md: one row in the "Phase 01 task log" table (Grep "Phase 01 task log"); TESTING_GUIDE
     only if it lists benchmark suites (Grep test_bench_races).
  4. `tools/dev/import`, then `tools/dev/run_tests` (full); `git diff HEAD -- project.godot export_presets.cfg`
     (must be empty); `git diff HEAD --stat`. Log all in COMMANDS.md section 8 with real output (and the doc
     edits list). Re-run check_runs.gd once more (expect CHECK_RUNS_OK, DOCUMENT_CHECK unchanged).
  5. Return complete with proposed follow-up tasks for KI-061 and KI-062.
- DONE (checkpoint 3): report entry 2 complete (sections 1-15, open issues/unverified as LISTS), preamble line,
  PERFORMANCE_BUDGETS section 8 (8.1-8.8); check_runs.gd 3rd run: DOCUMENT_CHECK tables_rows=271
  found_in_entry_2=271 document_rows=318 rows_not_in_tables=0, CHECK_RUNS_OK; logged COMMANDS 7.5.
  NEXT: TECHNICAL_PLAN A-053 (+A-041 note), BENCHMARKING 16.11 + section 4 row + 16.8 suites, KNOWN_ISSUES,
  ARCHITECTURE row, DEVELOPMENT_STATUS log row, then import + run_tests, COMMANDS section 8, handover, return.
- (older) DONE (checkpoint 2): report sections 10-13 appended (file now ends with section 13's last paragraph
  "...entry 1 section 11 compares the two builds on one scene."). Remaining of the item below: 14, 15, preamble.
- NEXT (exact): append to the report sections 10-15, copying tables.md rows verbatim:
  10 scene budgets (tables.md lines 204-240: budgets, memory by render scale, runs against budget files) +
  the 17-limit tool output code block from COMMANDS 7.3; 11 races: 11.1 release warm (lines 242-279),
  11.2 release cold (281-302), 11.3 debug warm (304-333), 11.4 debug cold (335-350), 11.5 frames over 33 ms
  (352-357); 12 hazard check (359-365); 13 entry 1 comparison (367-392) + tool summary from COMMANDS 7.4
  (scene vs build: release/release delta = scene; editor comparison adds build: static mem -100 % is the
  build, KI-027; build effect on greybox from the two `a` columns: p99 2.128 editor vs 1.888 release);
  14 open issues (KI-029 margin 0.083/0.002, KI-061, KI-062, KI-043 hitch 39.422/36.508 in race-1 first
  second, KI-027, not-varied rows zero headroom/KI-058, HUD 0.431 ms CPU-side); 15 unverified table (09 target
  not claimed; lower-spec BLOCKED KI-003, low = proxy 2.152; midrange KI-004; profilers KI-006; network
  Phase 05; championship Phase 06; scene-change loading Phase 09; RAM release KI-027; growth w/o instrument
  KI-061; reserve 3.203 ms A-053; first launch; other load; high = faithful preset; tools/dev/export KI-030;
  units KI-025; review of entry 2 not done). Then a preamble sentence (NOT line 8) that budgets section 8
  cites entry 2. Then PERFORMANCE_BUDGETS `## 8.` (dated; 8.1 method, 8.2 reserved share + reserved-items
  table rows, 8.3 sweep summary rows + budget density 4, 8.4 budget table rows + confirmed/refined lists +
  result files, 8.5 memory table, 8.6 budget file + runs-against table + command, 8.7 in force/provisional,
  8.8 no relaxation with R9 rows incl. header `| Rule | What it judges | Measured | Outcome |`). Then run
  check_runs.gd (expect DOCUMENT_CHECK rows_not_in_tables=0, CHECK_RUNS_OK). Then TECHNICAL_PLAN A-053 after
  A-052 (line 87) + A-041 gains " **Superseded by A-053**"; BENCHMARKING 16.11 `races` key (keys: noted,
  complete, first_complete, last_complete, start_window_seconds 1.0, growth_first_to_last_complete
  <series>_<max|last>, per_race[]: race, begun_seconds, from_start, complete, first_sample, frames, seconds,
  frame_time_ms, first_frame_ms, start_window_frames, start_window_max_ms, snapshots, static_memory_bytes /
  video_memory_bytes / node_count / object_count {max,last}) + section 4 table row + 16.8 test lists;
  KNOWN_ISSUES (header note + KI-023, KI-029, KI-036 -> section E, KI-043, KI-058, KI-059, new KI-061, KI-062;
  count before: 6 BLOCKED, 9 UNVERIFIED, 31 OPEN, 14 resolved, 60); ARCHITECTURE harness row sentence;
  DEVELOPMENT_STATUS Phase 01 task log row. Then tools/dev/import, tools/dev/run_tests; log COMMANDS section 8.

## STATE at the end of session 3 (stopped by the supervisor at 83 % context; status partial)
- `check_runs.gd` WRITTEN and RUN: exit 0, `CHECK_RUNS_OK`, files 104, problems 0, log 104/104, machine
  104/104; `tables.md` written; logged in COMMANDS.md section 6 with the V1 values and per-row outcome.
  V1 (budget density 4): draw calls mean 267 / max 285, primitives mean 116552 / max 135392, objects 346,
  materials 55, mesh surfaces 268, texture 310738944, video 394166272, lights 1, shadow lights 1, emitters 10,
  particles 376, nodes 482, collision shapes 12, physics bodies 4 (refined: draw calls, primitives, objects,
  surfaces, texture, nodes, shapes, bodies; confirmed: materials, video, lights, shadow lights, emitters,
  particles). KI numbers already used in tables.md: KI-061 (recorder memory), KI-062 (hazard check order).
- **NEXT ACTION (session 4):** step 5 below: write `resources/benchmark/budget_phase01_stress_corridor.json`
  (17 limits: `frame_time_ms.p99` max 4.165 first, then the 16 V1 values in the order of BUDGET_ROWS of
  check_runs.gd; model `budget_phase00_greybox_scene.json`; name "Phase 01 stress corridor scene budgets",
  provisional true) + form test; re-run check_runs.gd (expect BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17
  and the R9 (4) row + "Runs against the budget files" table); compare-tool runs; then documents (step 6), with
  entry 2 tables copied row by row from `tables.md` (Read it in parts); re-run check_runs.gd for DOCUMENT_CHECK.
## Design of check_runs.gd (implemented)
Model: `development/autonomy/evidence/01-renderer-repeat/check_runs.gd` (log check `_check_logged_headline`,
`_check_timeline`, `_spread`, `_row`, `_rule`, `_check_document`). Typed GDScript (untyped_declaration = error).
APIs: `BenchResult.load_file/lookup/number/text/is_valid_measurement/headline`, `BenchStats.median_of`,
`BenchCompare.load_budget(path)`, `BenchCompare.check_budget(result, budget) -> {rows, limits, breaches}`.
- Configs: name = `<config>_<cold1|warm1|warm2|warm3>`, files `bench/<name>.json` (`bench_debug/` for
  races_debug). Command in log: `$ <BUILD> --resolution WxH --disable-vsync[ --clear-shader-cache] -- --run=benchmark
  --preset=stress_representative[ <extra>] --quality=<q> --seed=20261222 --warmup=<5|0> --duration=<20|330>
  --run-kind=<cold|warm> --label=<name> --out=results/<name>.json[ --capture=results/baseline.png (baseline_warm3)]`.
  BUILD = `tools/dev/run_build builds/perf_baseline/perf_baseline.exe` (debug: `.../perf_baseline_debug/perf_baseline_debug.exe`).
  `context.user_args` = the part after `--run=benchmark` with `--out=<outside-res>/<name>.json` and
  `--capture=<outside-res>/baseline.png`.
- Extras: layers_1 `--layers=track --simulation=off --hud=off`; ... layers_5 `--layers=track,facades,crowd,skyline,train
  --simulation=off --hud=off`; layers_6 `...,train,racers --simulation=off --hud=off`; layers_7 `...,racers --hud=off`;
  layers_8 `...,racers`; quality_medium/low: quality; res_720p: 1280x720; density_1_scale2 `--render-scale=2.0`;
  density_<d>_scale1 `--density=<0.5|2|4|...>`; density_<d>_scale2 `--density=<d> --render-scale=2.0`; races and
  races_debug: warmup 0 duration 330. Hash prefixes: d0.5 1d31deb282f3, d1 9ce9234277b4, d2 bd729efc1507, d4
  ac8c13d58936, d8 fcabf82d8622, d16 ef00fddd470c, d32 65d1b9244330, d64 b93650db00cd; L1 802bc7782097, L2
  6a8ae9196e84, L3 e0e40e0cf9b0, L4 e5216a9ade66, L5 1e488058c75a, L6-L8 1021291a7f0b.
- Checks per run: renderer forward_plus/d3d12, vsync disabled, max_fps 0, physics 60, quality, preset, layers,
  `context.simulation`/`context.hud`, density, render_scale.applied, viewport + window size, seed, warmup,
  duration, label, run_kind, engine_build_type release (debug for races_debug), is_debug_build, is_editor_build
  false, valid, focus (at_measure_start/end true, unfocused_snapshots 0), user_args, hash, capture saved
  (baseline_warm3), same machine record in all files, no overlap, command + BENCH_RESULT exactly once in log.
- Compute R5, R6, R7 (stop rule verified), R8 (V1 = max over warm runs at budget density: counts from scale 1
  and 2, memory rows from scale 1; V0 from `resources/benchmark/budget_phase00_greybox_scene.json`; outcome
  confirmed V1>=V0 else refined; Phase-00 not-varied rows (materials, texture, lights, shadow lights, emitters,
  particles, collision shapes, physics bodies) = "first measured budget"; "changes with --density" from data),
  R9 (baseline vs share; budget density >= 1; baseline vs `budget_09_reference_targets.json`; baseline warm runs
  vs the Phase 01 budget file once it exists), R10 tables. Print `BUDGET_V1 <metric>=<value>` lines.
- Tables (write `tables.md`): hardware; 09 metric list of baseline (RAM row: release reports 0, KI-027; network:
  not applicable before Phase 05, harness text "not applicable in Phase 00"); decisions R5-R10; layers + steps +
  reserved items; quality; resolution/scale; sweep summary + per scale; cold runs (24 steady configs); budgets
  V0/V1 + memory by scale; budget-file check; races warm and cold apart (whole run, per race, growth);
  debug memory per race + growth with replay columns (from the replay JSON); hitch list; hazard check;
  entry-1 comparison (release vs release only; never put editor numbers in a table).
- `_check_document`: every tables.md row in report entry 2 (from line `# Entry 2`), and every `| ` row of entry 2
  and of PERFORMANCE_BUDGETS `## 8.` section is in tables.md.
## Then
5. Budget file (17 limits: p99 4.165 + 16 V1 rows, `provisional: true`, schema `fourward.benchmark.budget/1`) +
   form test (new suite `tests/benchmark/test_bench_budget_phase01.gd`, pattern of
   `test_the_measured_scene_budget_is_provisional_and_holds_upper_limits_only` in test_bench_tools.gd); compare
   tool: `--result=.../bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json`
   and `--budget=res://resources/benchmark/budget_09_reference_targets.json`; R11: `--a=<EV1>/bench_exported/exported_high_warm2.json
   --b=<EV>/bench/baseline_warm2.json` and `--a=<EV1>/bench/quality_high_warm2.json --b=...baseline_warm2.json`. Log all.
6. Documents: report entry 2 (+ dated KI-036 note after entry 1 section 14 table only), PERFORMANCE_BUDGETS
   section 8 (old values kept, sections 1-7 untouched), TECHNICAL_PLAN A-053 (A-041 line ~76 gains
   "**Superseded by A-053**"; last A is A-052, last TD is TD-043), BENCHMARKING (16.11 `races` key + section 4
   row), KNOWN_ISSUES (KI-023 measured items, KI-029, KI-036, KI-059 sentence, new KI-061 recorder memory,
   KI-062 hazard error order; counts: before = 6 BLOCKED, 9 UNVERIFIED, 31 OPEN, 14 resolved, 60), 
   DEVELOPMENT_STATUS log row, TESTING_GUIDE if it lists suites. Then `tools/dev/import`, `tools/dev/run_tests`.
