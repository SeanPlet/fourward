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

## Done in session 4 after the rules (NOT yet logged in COMMANDS.md -> write section 8 first)
- `tools/dev/export release "Windows Desktop" perf_phase02` -> DENIED (KI-030 again). Used A-042 engine command:
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/perf_phase02/perf_phase02.exe` exit 0
  (87.3 KB output kept outside the repo, read-back denied; first lines: banner, first_scan_filesystem DONE,
  `savepack | Started Packing (102 steps)`, racer_effects.res, feedback_cues.res, budget files). Same with
  `--export-debug ... builds/perf_phase02_debug/perf_phase02_debug.exe` exit 0. Files: perf_phase02.exe/.pck,
  perf_phase02_debug.exe/.console.exe/.pck + README.txt in both. `git diff HEAD --stat -- project.godot
  export_presets.cfg` -> no output.
- Preflight (3 s, --warmup=0, stress_flow) release: `BENCH_RESULT valid=true label=preflight_release ...
  frames=1413 mean_ms=2.1239 p99_ms=6.886 max_ms=31.221 hitch33=0 draw_calls=265.0 primitives=54288.0
  hash=9ce9234277b4`; debug: `valid=true label=preflight_debug frames=1336 mean_ms=2.246 p99_ms=6.263
  max_ms=44.927 hitch33=1 draw_calls=265.0`. Banner `Godot Engine v4.8.stable.official.6b1d9928d`, device line
  `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`.
- EV3/copy_exported_results.gd written; `-- --only=preflight` exit 0: both COPIED identical, release/debug,
  flow_fx=on audio=on audio.driver=WASAPI flow_effects.constant=true hits=0 state_hash=00ccb8d9a693900b (both
  builds equal), within_reserve=true; hud_layer nodes 96, census nodes 550, reserved_frames 6064,
  network.status new text. `COPY_EXPORTED_RESULTS files=2 copied=2 unchanged=0 failed=0`.

## Measured runs (session 4 ended at the context limit): COMMANDS.md section 8 written (code, exports, preflight,
copy); section 9 holds EVERY run done so far, 9.1 baseline ... 9.8 layers_6_racers (cold1, warm1), 26 runs, all
valid, all exit 0. Files are still only in builds/perf_phase02/results/ (copy later with `--new`).
baseline p99 median 3.000 (2.977-3.059), mean 1.8973, draw calls 271; p01_composition p99 2.584 (2.578-2.611),
draw calls 265; layers_5_train p99 1.690 (1.588-1.707). **NEXT RUN: `layers_6_racers_warm2`** (same command as
warm1 with label/out `layers_6_racers_warm2`), then warm3, then layers_7_simulation (`--layers=track,facades,
crowd,skyline,train,racers --hud=off --flow-fx=off --audio=off`), layers_8_hud (`--layers=...,racers --flow-fx=off
--audio=off`), layers_9_fx (`--flow-fx=off --audio=off`), layers_10_flow_fx (`--audio=off`), quality_medium,
quality_low, res_720p (`--resolution 1280x720`), density_1_scale2 (`--render-scale=2.0`), sweep s2
(density_0p5_scale2, density_2_scale2, density_4_scale2, density_8_scale2 ... to first exceed), sweep s1 (same
densities), races, races_debug (debug build). Append each command + BENCH_RESULT to section 9 (9.9 onwards),
remove the "Session 4 ended here" note's claim only by adding a new session-5 line after it.

## Session 5 (2026-12-26)
- Runs layers_6 warm2/3, layers_7..layers_10 (cold1+warm1-3) done, all valid; logged COMMANDS.md 9.8-9.12.
  Medians p99: l6 1.903, l7 1.951, l8 2.531, l9 2.715, l10 3.022 (baseline 3.000).
- quality_medium (p99 med 2.796), quality_low (2.669) and res_720p_cold1 done, all valid; logged 9.13-9.15.
  Recommended profile (R5) = high (baseline 3.000 <= 4.165): sweeps run on high.
- res_720p (p99 med 3.097), density_1_scale2 (3.927), sweep s2: 0p5 3.915, 2 4.000, 4 4.131 (inside),
  8 4.249 (first exceed -> s2 ends; last s2 density 8). Logged 9.15-9.17; 9.18 heading written (s1 sweep).
- s1 sweep done (0p5 3.062, 2 3.048, 4 3.011, 8 3.133; all inside), logged 9.18. Budget density = 4 (as P01).
- races_cold1 (max 34.947, hitch33=1) and races_warm1 (max 30.709, hitch33=0) done, logged 9.19.
- races_warm2 (max 31.354), races_warm3 (max 31.77) done, logged 9.19; heading 9.20 written.
- ALL rendered runs done (100 release + 4 debug, all valid), logged 9.1-9.20.
- step_cost: run 1 had a defect (FLOW race end not found: FLOW events follow RACE_ENDED; steps 6600) -> fixed
  time_steps in tests/race/step_cost.gd (any event); run 2 OK (four_flow 161.05/155.32 us, solo_flow 42.81/40.85),
  step_cost.log = run 2. COMMANDS.md 10.1, 10.2. (run_tests not yet re-run after this edit.)
- Copied (107 identical) and indexed bench (100 valid, 25 warm configs) + bench_debug (4): COMMANDS.md 11.
- NEXT: write EV3/check_runs.gd (tables script, model EV2/check_runs.gd) -> tables.md; log it as section 12;
  compare tool runs (R12) section 13; then docs; then import + run_tests (run_msec).

## Next action
1. (done) COMMANDS.md section 8.
2. Measured runs in R4 order (baseline cold1, warm1, warm2, warm3 with --capture=results/baseline.png;
   p01_composition; layers_1..10; quality_medium/low; res_720p; density_1_scale2; sweep s2 0p5,2,4,8...; sweep
   s1; races; races_debug), each command + BENCH_RESULT line into COMMANDS.md section 9 (batch the writes).
3. After runs: copy (`--new`), index (`scripts/benchmark/tools/index_results.gd -- --dir=res://...EV3/bench`,
   and bench_debug), check_runs.gd (EV3) -> tables.md, compare tool runs (R12), step_cost (R11), docs.
