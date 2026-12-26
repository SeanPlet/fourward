# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).

## State at the end of session 5 (2026-12-26), status partial
- ALL MEASURED RUNS DONE: 100 release (builds/perf_phase02) + 4 debug (races_debug_*), all valid=true, exit 0;
  every command + BENCH_RESULT line in EV3/COMMANDS.md section 9 (9.1-9.20). EV3 =
  development/autonomy/evidence/02-phase02-performance. No rendered run is needed any more (unless a fix).
- step_cost (R11 a): COMMANDS.md 10.1 (run 1, defect: FLOW race end not found, FLOW events follow RACE_ENDED in
  RaceEvents.ORDER -> steps 6600) and 10.2 (run 2 after fixing `time_steps` in tests/race/step_cost.gd: the end
  is looked for in every event). EV3/step_cost.log = run 2. Phase 01 log: EV/01-race-simulation/step_cost.log.
- Copy (107 files identical) + index: COMMANDS.md section 11. EV3/bench/INDEX.md (100 valid, 25 warm configs),
  EV3/bench_debug/INDEX.md (4).
- NOT DONE: tables script, tables.md, compare-tool runs (R12), new budget file, docs, KI updates, final
  import + run_tests (run_tests NOT re-run since the step_cost.gd edit; run it at the end, log run_msec).

## Measured medians (warm p99 ms; from BENCH_RESULT lines, the tables script must recompute)
baseline 3.000 (2.977-3.059), mean 1.8973, draw calls 271; p01_composition 2.584; l1 1.288, l2 1.529, l3 1.537,
l4 1.579, l5 1.690, l6 1.903, l7 1.951, l8 2.531, l9 2.715, l10 3.022; quality_medium 2.796, quality_low 2.669;
res_720p 3.097; density_1_scale2 3.927. Sweep s2: 0p5 3.915, 2 4.000, 4 4.131, 8 4.249 (first exceed -> ends).
Sweep s1 (0.5, 2, 4, 8 only; R7: up to the last s2 density): 3.062, 3.048, 3.011, 3.133 (all inside).
=> R5 high; R6 cost = 3.000-1.690 = 1.310 <= 4.165 (A-053 stands); budget density 4 (as Phase 01).
races (330 s, 5 complete races): cold max 34.947 hitch33=1; warm max 30.709/31.354/31.77, hitch33 0.
races_debug: cold max 24.508; warm 32.2 (0), 35.238 (1), 36.079 (1). hitch50 = 0 everywhere.
races_debug_warm1 static growth race1->5: last 15,440 bytes, max 11,600 (KI-061 fixed: entry 2 had 4,445,596).
step cost (us/step median, headless editor binary): four_flow 161.05 (60) 155.32 (120); solo_flow 42.81/40.85;
four_scripted 81.59/78.30 (Phase 01 log: 71.09/68.54). Snapshot bytes 448/1633 (Phase 01 282/969).

## Result-file facts (baseline_warm2.json)
- nodes.count.max 566 (Phase 01 limit 482): additions phase02_additions.total.nodes 77 + (hud_layer.nodes 96 - 61
  - hud_feedback.nodes 28) = 84 -> 482 (accounted exactly). composition.mesh_surfaces 304 - total 36 = 268;
  distinct_materials 91 - 36 = 55. draw_calls.mean 271 (limit 267), .max 296 (285); objects.mean 396 (346);
  video_bytes.max 405176320 (394166272); texture_bytes.max 311001088 (310738944): per-frame rows need the layer
  accounting of R9 item 5 (FLOW fx + cues = med(baseline) - med(layers_9); HUD growth = (l8-l7)_e3 - (l8-l7)_e2).
- simulation.state_hash 028697a037b13db5 in all baseline runs (hash_tick 1500); p01_composition 0df40f960ff48989;
  context.flow_fx/audio "on"/"off"; phase02_additions.hud_feedback_fed true/false; recorder_storage.within_reserve.
- flow.per_racer.<slot>.run.{flow_grants,perfect_actions,powerstep_qualified,mini_turbos,boosts,overdrives},
  flow.run_totals; flow_effects.{nodes 40, instances 496, constant, effects.<SparksTier1..3, PipsTier1..3,
  PipsUnlit, Trail, Accent>.{cap_per_racer, instances_at_build, instances_at_end, drawn_max_all_racers}};
  audio.{driver WASAPI, voice_cap 8, voices_max 3, cues_played 17, cues_dropped 0};
  simulation.{hits, falls, ticks_after_interval, hazard_visual_error_m, step_usec.{mean_usec, p99_usec,
  mean_per_frame_usec, max_usec}}; races.{noted, complete, first_complete, last_complete,
  growth_first_to_last_complete.{static_memory_bytes_max/_last, video_memory_bytes_max/_last, node_count_max/_last,
  object_count_max/_last}, per_race[] (race, begun_seconds, from_start, complete, frames, frame_time_ms.*,
  first_frame_ms, start_window_max_ms, static_memory_bytes.{max,last}, video_memory_bytes, node_count,
  object_count)}; network.status "not applicable before Phase 05: no networking exists yet".
- BenchCompare.check_budget(result, budget) -> {"breaches", "rows": [{metric, bound, limit, value, headroom,
  status}]}; BenchCompare.load_budget(path); BenchResult.{lookup, number, text, headline, load_file,
  is_valid_measurement, number_text}; BenchStats.median_of.

## DONE at the very end of session 5
- EV3/check_runs.gd WRITTEN and RUN: exit 0, CHECK_RUNS_OK, 104/104 files, logs match; tables.md written;
  COMMANDS.md section 12 holds its output. DECISIONS: R6 1.310 (confirmed), R5 high, R7 budget density 4.
  BUDGET_V2 values printed there (audio.voices_max 4, others as in the file facts) -> write
  resources/benchmark/budget_phase02_flow_additions.json with exactly those 23 limits (format of the Phase 01
  file: schema fourward.benchmark.budget/1, name, provisional true, source, applies_to, note, limits[{metric,
  max, note}]); re-run check_runs.gd -> PHASE02_FILE_CHECK equal 23.
- **OPEN, FIRST THING IN SESSION 6: `DECISION R9_5 tool_breaches=60 not_accounted_for=5`.** Grep tables.md
  for `**no**` (table "R9 item 5") to see which 5 rows (run, metric, value, additions, rest) are not accounted
  for. Likely suspects: memory.video_bytes.max / texture_bytes.max / draw_calls.max / objects.mean of
  p01_composition (only the HUD growth is subtracted there). Then decide by R9: fix inside the scope (effect
  caps, update rules, HUD feedback nodes built only when FLOW is on?) and re-measure the affected
  configurations by the same rules, OR record the performance gate as BLOCKED with the evidence (then the task
  must not report complete). Also check the accounting code is right (`_additions` in check_runs.gd) before
  concluding. No budget/limit/count may be changed to pass.
- The script's tables are generated; entry 3 rows must be copied verbatim from tables.md (document check:
  every table row of entry 3 / budgets section 9 must be a row of tables.md).

## Session 6 progress (2026-12-26)
- R9_5 examined: the 5 rows are density_4_scale1 only (primitives.mean x3 +14..16, objects.mean warm1/3 +1);
  accounting code = R9 item 5 as written (additions measured at density 1). R15 WRITTEN in EV3/COMMANDS.md
  section 13 BEFORE its runs: 12 runs on the same release build, --density=4, --out=results/r15/<label>.json:
  d4_p01_composition (--preset=stress_representative), d4_layers_9_fx (--flow-fx=off --audio=off),
  d4_layers_10_flow_fx (--audio=off); cold1 + warm1..3 each; copy to EV3/bench_r15 (add a SOURCE line to
  copy_exported_results.gd), index; check_runs.gd: R15 table (item 2: tool on d4_p01 warm runs, accounted as
  p01_composition; item 3: additions at d4 split FLOW race / FLOW fx / cues). Outcome rule item 4.

## NEXT ACTION (session 6)
0. Resolve the R9_5 finding above first (read only the R9 item 5 table of tables.md).
1. (done) Write EV3/check_runs.gd = copy of EV2/check_runs.gd (development/autonomy/evidence/01-performance-baseline,
   1293 lines; read it again) adapted: EV/EV2 paths; RELEASE_BUILD builds/perf_phase02/perf_phase02.exe,
   DEBUG_BUILD builds/perf_phase02_debug/perf_phase02_debug.exe; config dicts with preset (stress_flow, or
   stress_representative for p01_composition), flow_fx, audio; LAYER_STEPS 1..10 (l9 = all layers
   `--flow-fx=off --audio=off`, l10 `--audio=off`; extra order `--layers=.. --simulation=off --hud=off
   --flow-fx=off --audio=off`); SWEEP_1 = SWEEP_2 = [0.5,1,2,4,8]; _sweep_end: scale 1 may stop at the last s2
   density; expected context.flow_fx/audio; drop _read_replay/entry 1; ENTRY_HEADING "# Entry 3",
   NEXT "# Entry 4"; budgets SECTION "## 9." NEXT "## 10."; document check = every table row of entry 3 and of
   section 9 is a row of tables.md (print how many tables.md rows are in entry 3).
   New tables: FLOW events per run (baseline, races); end hash by configuration; FLOW effects at caps; cues;
   census of additions; R6 items incl. FLOW effects (l10-l9) and cues (baseline-l10); R9 item 5 accounting
   (p01_composition, baseline, density_4_scale1 vs Phase 01 file); R8 Phase 02 budget (largest at density 4,
   both scales) -> write resources/benchmark/budget_phase02_flow_additions.json (by hand from the printed values,
   then the script checks it); simulation in rendered frames (step_usec of baseline, l7; p99 l7-l6); step cost
   table parsed from both step_cost.log files; debug growth vs 4 MiB and vs 4,445,596; hazard table with a
   build column (KI-062/063); entry 3 vs entry 2 (EV2/bench warm files).
2. Run it (`tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd`),
   log as COMMANDS.md section 12. 3. Compare tool runs R12 (a)-(d), section 13 (output + exit code).
4. Docs: entry 3 (sections of entry 2), dated notes in entry 2 (KI-063: section 1/12 build column, section 14
   item 6 "eleven"), BUDGETS section 9 (Phase 02 additions only), BENCHMARKING (stress_flow preset, --flow-fx,
   --audio, FLOW race, KI-061 reserve, KI-062 order, step_cost FLOW lines), KNOWN_ISSUES (KI-061/062/063 to
   resolved with evidence, KI-064 update, KI-022/023/043 measured-in text), DEVELOPMENT_STATUS task row.
5. `tools/dev/import`, `tools/dev/run_tests` (run_msec before 59,010; must stay < 60 s), `git diff HEAD --
   project.godot export_presets.cfg` empty, Phase 00 hash d95c160cd165 (tests pin it), section 14 of COMMANDS.md.
