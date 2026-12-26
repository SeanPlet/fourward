# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).

## State (session 3, 2026-12-26), status partial; NO measured run yet, NO export yet
- Session 1: reading; COMMANDS.md s1 (import exit 0; run_tests before `suites=116 tests=857 failed=0`,
  **run_msec=59010**). Session 2: harness additions (COMMANDS.md s2 probe, s3 code + probe).
- Session 3 start: `tools/dev/run_tests` on the session-2 code: exit 0, `suites=116 tests=857 failed=0`,
  `run_msec=59193` (~0.8 s room under 60 s!) -> NOT yet logged in COMMANDS.md (add as section 4).
- Session 3 edits (not yet imported/tested):
  - KI-061: scripts/benchmark/bench_recorder.gd `reserve(duration)` (FRAME_RATE_BOUND 2000 fps + 64 frames,
    snapshots duration*4 + 8), writes by index (`_frames_used`, `_snapshots_used`), `_trim()` in end_measure,
    `storage_record()`; benchmark.gd calls `_recorder.reserve(_args.duration_seconds)` right after
    `_recorder.start` in `_ready` (before the first frame, outside every interval) and adds
    `result["recorder_storage"]`. Test: tests/benchmark/test_bench_races.gd
    `test_reserved_storage_is_used_trimmed_and_counted`.
  - KI-062 test: tests/benchmark/test_bench_stress_corridor.gd
    `test_the_hazard_is_checked_before_the_ticks_after_the_interval` (train only, interval 0+0.5 s, 29 frames).
  - bench_census.gd: `count_all(roots)` (count(root) = count_all([root])).
  - bench_stress_actors.gd: `phase02_additions_record()` (census of hud_feedback = BoostOverlay+Markers+Callouts,
    flow_effects, audio, total); `_begin_feedback`: with flow fx OFF the HUD callout model + boost overlay are
    disconnected from the bus and `hud.set_reduced_effects(true)` (so --flow-fx covers sparks/pips/trail/accent,
    camera boost FOV, callouts, speed lines/flash, markers). bench_stress_corridor.gd extra_record adds
    `phase02_additions`.
  - Opportunities: tests/benchmark/write_stress_opportunities.gd (Author rules minus scheduled train cars 34,44,54)
    RAN: `tools/dev/godot --headless -s res://tests/benchmark/write_stress_opportunities.gd` -> exit 0,
    `OPPORTUNITIES_SUMMARY opportunities=26 not_opportunities=20 proxies=46` (log in COMMANDS.md s5, not yet
    written). resources/maps/stress_corridor_opportunities.tres written; stress_corridor_course.tres now has
    ext_resource id "9_opportunities" + `opportunity_set = ExtResource("9_opportunities")`.
  - tests/flow/skill_run_pilot.gd: `var home_lane := HOME_LANE`, `_init(..., use, home: int = HOME_LANE)`; all
    HOME_LANE uses replaced (route costs, safe return, weave, nearest lane). Default keeps G2 identical.
  - tests/benchmark/record_stress_flow_scripts.gd written (NOT run yet): PHASE01_CHECK (Phase 01 scripts on the
    course with/without opportunities: 0 FLOW events, same end hash, 60/120), records stress_flow_0..3 (slot s,
    home = start lane, boost_at 0/100/0/100, CHAIN), alone + together verdicts, FLOW counts, end hashes.

## Rules decided (write as R1.. in COMMANDS.md BEFORE the first measured run)
- Approach (A): Phase 01 file applied verbatim with the tool (BREACH lines + exit code recorded). Each breached
  row is decomposed by measured numbers: census rows (nodes, materials, mesh surfaces) minus the census of the
  Phase 02 additions in the same result (`phase02_additions`); per-frame rows (draw calls, primitives, objects)
  and memory judged on the Phase 01 composition (`p01_composition` = stress_representative at HEAD) and on
  `layers_9_fx` (stress_flow, --flow-fx=off --audio=off); additions' per-frame cost = layer differences.
  Frame time p99 <= 4.165 ms never decomposed: baseline, p01_composition and the sweep points (budget density
  4 at both scales) judged; exceed -> fix (effect caps/update rules/sim cost) and re-measure, else gate BLOCKED.
  New quantities (FLOW effect instances/nodes/materials/surfaces, HUD feedback nodes, audio voices) get first
  measured budgets in BUDGETS section 9 by the section 6 method (+ maybe budget_phase02_flow_additions.json).
- Sweep rule: render scale 2.0 from 0.5 doubling to the first exceed; render scale 1.0 up to the same density
  (higher points cannot change the budget density) or its own first exceed.
- Configurations (1 cold + 3 warm each, exported release, 1920x1080, high, seed 20261222, 5+20 s):
  baseline (stress_flow), p01_composition, layers_1_track..layers_5_train, layers_6_racers, layers_7_simulation,
  layers_8_hud, layers_9_fx, layers_10_flow_fx (+FLOW fx, audio off), res_720p, density_1_scale2,
  sweep points (d0.5/2/4[/8] at s1 and s2), races (warmup 0, duration 330), races_debug (debug build, KI-061).

## Facts (do not re-read)
- Entry 2 structure: sections 1 Scope, 2 Hardware, 3 Method, 4 Baseline (4.1 metric list of 09, 4.2 rules),
  5 Layers (5.1 configs, 5.2 steps, 5.3 reserved items), 6 Quality profiles, 7 720p/1080p/scale2, 8 Density
  sweep, 9 Cold runs, 10 Scene budgets (10.1-10.3), 11 Races (11.1-11.5), 12 Hazard check, 13 vs entry 1,
  14 Open issues, 15 Unverified. Entry 2 baseline p99 2.562, mean 1.6300, nodes 482, draw calls 264,
  d4_scale2 4.082 (0.083 margin), d8_scale2 4.167. EV2 = development/autonomy/evidence/01-performance-baseline.
- Exports: try `tools/dev/export release "Windows Desktop" <name>` (entry 2 used `tools/dev/godot --headless
  --export-release ...`, KI-030). Runs: `tools/dev/run_build builds/<n>/<n>.exe --resolution 1920x1080
  --disable-vsync [--clear-shader-cache] -- --run=benchmark --preset=... --quality=high --seed=20261222
  --warmup=5 --duration=20 --run-kind=.. --label=.. --out=results/<label>.json`; copy via script with SHA-256
  (EV2 copy_exported_results.gd); EV2 check_runs.gd (1293 lines) makes tables.md and checks report rows.
- Tool: `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=<json>
  --budget=<json>` (exit 1 on breach) or `-- --a= --b=`.
- RaceHud feedback nodes live in scenes/ui/race_hud.tscn (out of scope) -> stay in every HUD (~35 nodes).
- Pinned hashes: tests/race/test_recorded_scripts.gd, test_race_determinism.gd etc. (not the stress race).

## Done at the end of session 3 (logged in COMMANDS.md sections 4 and 5)
- Import exit 0. record_stress_flow_scripts.gd RAN (2nd run exit 0, `RECORD_SUMMARY scripts=4 failed=0`):
  resources/maps/stress_scripts/stress_flow_0..3.tres written; per racer 25 grants, 16 perfect, 9 qualified,
  8 mini-turbos; slots 0/2 boosts 7, slots 1/3 overdrives 2; clean alone+together at 60/120; together
  end_hash 60/s 7bacd6ac294e7d47, 120/s 135a7f63bff72647 (repeat equal). PHASE01_CHECK: same movement every
  tick, 0 FLOW events, same finish ticks; state hash differs from tick 409 (60/s) -> record in entry 3 (the
  Phase 01 race state hash changes because the course now holds opportunities; movement identical).
- Written: resources/benchmark/preset_stress_flow.tres, resources/benchmark/stress_flow_race.tres,
  tests/benchmark/test_bench_flow_corridor.gd (4 default tests + 1 LONG), `phase02_additions.hud_layer`
  (census of the whole HUD CanvasLayer; Phase 02 HUD growth = hud_layer.nodes - 61, entry 2 s5.1).
- Probe stress_flow headless OK (hud_feedback 28 nodes, flow fx 40, audio 9). Note: HEAD HUD grew ~35 nodes vs
  Phase 01; 28 are feedback subtrees, the rest presumably the FLOW panel (use hud_layer - 61).
- Last full run_tests: exit 1, failed=3, run_msec=59359 (too close to 60 s!). Two of mine fixed since
  (test_bench_races frames = reserve size; describe() keys = name, race_path, flow_effects, audio_cues).
  THIRD FAILURE UNKNOWN, outside tests/benchmark (output truncated). Suspects: a data/flow/hygiene suite that
  checks courses or opportunity sets (the stress course now has an opportunity_set), or tests/hygiene
  (new tool scripts' style), or camera_kit (pilot home_lane).

## Next action
1. Find the third failure: `tools/dev/run_tests -- --filter=hygiene`, then `--filter=data`, `--filter=flow`,
   `--filter=race` (each its own call); fix. Re-run `--filter=benchmark` (expect 0 failed).
2. Full `tools/dev/run_tests`: must exit 0 AND run_msec < 60000; if over, move
   `test_a_flow_corridor_records_its_effects_cues_and_additions` and/or the KI-062 test into LONG_TESTS.
3. Write rules R1.. into COMMANDS.md (section 6) BEFORE any measured run; then export release + debug
   (`tools/dev/export release "Windows Desktop" perf_phase02`, debug `perf_phase02_debug`), preflight 3 s,
   then the measured runs (list in "Rules decided"), copy+index, check_runs.gd (adapt EV2's), compare tool,
   step_cost (tests/race/step_cost.gd with FLOW at 60/120, 1 and 4 racers), docs.
