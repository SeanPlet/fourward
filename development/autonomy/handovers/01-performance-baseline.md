# Handover: 01-performance-baseline

## Goal
Entry 2 of `docs/PERFORMANCE_REPORT.md` (Phase 01 baseline on the exported release build of the stress
corridor, Forward+ on D3D12 per TD-043, 60 ticks/s per TD-041), new dated section 8 of
`docs/PERFORMANCE_BUDGETS.md`, A-053 superseding A-041 (reserved share measured), budget file
`resources/benchmark/budget_phase01_stress_corridor.json` + form test, full race + 5 consecutive races, KI
updates, task log row.

## STATE at session 5 (all deliverables written; final verification in progress)
- Sessions 1-4: harness per-race record + `tests/benchmark/test_bench_races.gd`; 2 exports (engine command,
  A-042); 104 valid runs (COMMANDS section 3), copy/index (4), memory replay (5), `check_runs.gd` + `tables.md`
  (6, 7.2, 7.5), budget file + `tests/benchmark/test_bench_budget_phase01.gd` (7.1), compare tool (7.3, 7.4),
  report entry 2 + KI-036 note, PERFORMANCE_BUDGETS section 8, TECHNICAL_PLAN A-053, BENCHMARKING 16.11/16.12.
- Session 5 DONE (COMMANDS 7.6 and 8.1-8.4): KNOWN_ISSUES (header note; KI-036 moved to E; KI-022, KI-023,
  KI-029, KI-043, KI-058, KI-059 updated; new KI-061, KI-062; count 6/9/32/15 = 62, verified by Grep);
  ARCHITECTURE section 5 (state line, sentence, harness row); TESTING_GUIDE (header note, section 1 note,
  new section 15); DEVELOPMENT_STATUS ("Since the eleventh row" paragraph + task log row).
  `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0 `suites=86 tests=703 failed=0 run_msec=57729`;
  `check_runs.gd` 4th run `CHECK_RUNS_OK`, DOCUMENT_CHECK unchanged (271/271, 318, rows_not_in_tables=0);
  `git diff HEAD -- project.godot export_presets.cfg` empty. Capture `captures/baseline.png` opened (real).

## FINAL (session 5): task complete
- COMMANDS 8.5: final `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0 `suites=86 tests=703 failed=0
  run_msec=57132`; `git diff HEAD -- project.godot export_presets.cfg` empty; numstat and status logged.
- Returned status complete with proposed follow-ups KI-061 (recorder buffers in the per-race memory record;
  re-run races_debug on a new debug export) and KI-062 (hazard check before finish_interval(); network.status
  text). Commit message: "feat(benchmark): measure the Phase 01 baseline on the exported stress corridor and
  confirm the budgets".
- Nothing left to do in this task. If the supervisor reopens it: re-run `check_runs.gd` first (expect
  `CHECK_RUNS_OK`), then import and run_tests.

## Key outcomes (exported release build, medians of 3 warm runs)
- baseline p99 2.562 ms (mean 1.6300, 1 % low 346.78 FPS, no hitch); medium 2.323; low 2.152 (proxy);
  720p 2.546; scale 2.0 3.942. Reserved cost 0.962 ms (bound 1.011) -> A-053 confirms the half share.
- Budget density 4 (scale 2.0: d4 inside by 0.083 ms, d8 beyond by 0.002 ms; scale 1.0 no capacity to d64).
- Budgets: 6 confirmed, 10 refined, 8 first measured. No R9 breach.
- Races: one frame > 33 ms (39.422, race-1 first second), none > 50; restarts <= 6.483 ms; release growth
  nodes 0 objects 0 VRAM +131,072 once; debug static +4,445,596 B of which recorder 4,430,300 (KI-061).
