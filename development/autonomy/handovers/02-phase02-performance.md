# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).

## State (session 4, 2026-12-26), status partial
- Sessions 1-3: harness additions, FLOW scripts, opportunities, tests (COMMANDS.md sections 1-5).
- Session 4 done: third failure = hygiene 100-column rule (fixed). Full run_tests exit 0, 117 suites, 863 tests,
  run_msec=59448 (logged COMMANDS.md s6). **Rules R1-R14 written in COMMANDS.md section 7** (before any export).
- Session 4 code after s6 (import OK, `--filter=benchmark` 114/0 failed, `--filter=hygiene` 0 failed; NOT yet in
  COMMANDS.md, add as section 8.0):
  - tests/race/step_cost.gd: FLOW workloads `solo_flow`/`four_flow` on stress_flow_race.tres at 60/120
    (`STEP_COST workload=... flow_grants= boosts= overdrives= mini_turbos= hits_and_falls=`, `REPLAY_COST
    workload=...`); refactor time_steps/time_replay (old lines unchanged). NOT run yet (R11: after rendered runs).
  - KI-062 part 2: bench_result.gd `NOT_APPLICABLE_BEFORE_NETWORKING` ("not applicable before Phase 05: no
    networking exists yet") written by benchmark.gd; `NETWORK_STATUSES` accepts old + new; test updated.

## Facts (do not re-read)
- Entry 2 structure: sections 1 Scope, 2 Hardware, 3 Method, 4 Baseline (4.1 metric list of 09, 4.2 rules),
  5 Layers (5.1 configs, 5.2 steps, 5.3 reserved items), 6 Quality profiles, 7 720p/1080p/scale2, 8 Density
  sweep, 9 Cold runs, 10 Scene budgets (10.1-10.3), 11 Races (11.1-11.5), 12 Hazard check, 13 vs entry 1,
  14 Open issues, 15 Unverified. Entry 2 baseline p99 2.562, mean 1.6300, nodes 482, draw calls 264 mean/277 max,
  objects 343; HUD shell step +61 nodes, +43 draw calls, +83 objects; d4_scale2 4.082, d8_scale2 4.167.
  EV2 = development/autonomy/evidence/01-performance-baseline (copy_exported_results.gd, check_runs.gd 1293 lines).
- Phase 01 budget file limits (headroom at entry 2 baseline): draw_calls mean 267 (+3), max 285 (+8), objects 346
  (+3), materials 55 (0), surfaces 268 (0), texture 310738944 (0), video 394166272 (0), nodes 482 (0) ...
- Probe stress_flow (headless): census nodes 550 = 466 (P01) + 77 additions (hud_feedback 28, flow_effects 40,
  audio 9) + 7 (FLOW panel); surfaces 304 = 268 + 36; materials 91 = 55 + 36.
- Export: `tools/dev/export release "Windows Desktop" perf_phase02` and `debug ... perf_phase02_debug`.
  Runs: `tools/dev/run_build builds/perf_phase02/perf_phase02.exe --resolution 1920x1080 --disable-vsync
  [--clear-shader-cache] -- --run=benchmark --preset=stress_flow [args] --quality=high --seed=20261222 --warmup=5
  --duration=20 --run-kind=.. --label=.. --out=results/<label>.json` (files land in builds/perf_phase02/results/).
- Tool: `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<json>
  --budget=<json>` (exit 1 on breach; arbitrary dotted metric paths work) or `-- --a= --b=`.
  Index: `.../tools/index_results.gd -- --dir=<folder>`.
- Phase 01 step-cost numbers: development/autonomy/evidence/01-race-simulation/step_cost.log.
- KI-064 (benchmark scripts set no RaceSetup.flow): FLOW race sets flow_config.tres; Phase 01 race keeps null
  (defaults equal the data file) -> update KI-064 with the reason; latency_cost.gd unchanged.

## Next action
1. Log section 8.0 (code above). Export release + debug (wrapper; if denied use `tools/dev/godot --headless
   --export-release "Windows Desktop" builds/perf_phase02/perf_phase02.exe`), `git diff HEAD -- project.godot
   export_presets.cfg` empty, preflight 3 s each build, copy script (adapt EV2 copy_exported_results.gd into
   EV3), then the measured runs in R4 order, logging each command + BENCH_RESULT line in COMMANDS.md section 9.
2. After runs: index, check_runs.gd (EV3) -> tables.md, compare tool runs, step_cost, docs.
