# REV-01-performance-baseline: reviewer commands and outcomes

Reviewed snapshot `950d41965eed15c08a2095265ad7edc6b80acc3e` (working tree over HEAD `e98fd6108978`), 2026-12-25.
All commands run from the repository root, one per call.

| Command | Outcome |
|---|---|
| `git status`; `git diff HEAD --stat`; `git diff HEAD --numstat -- docs/` | 16 modified files, the task's untracked files; PERFORMANCE_BUDGETS 167/0, PERFORMANCE_REPORT 794/0 |
| `git diff HEAD -U1 -- docs/PERFORMANCE_REPORT.md` | Two hunks: one preamble line (before `# Entry 1`), the dated KI-036 note after entry 1 section 14 plus entry 2 |
| `git diff HEAD --stat -- project.godot export_presets.cfg` | empty |
| `git diff HEAD -- scripts/benchmark/` | additive per-race record (`races_begun`, `note_race_start`, `races_record`); one call refactored into a variable |
| `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-performance-baseline/recheck_runs.gd` | exit 0; `CHECK_RUNS_OK`; `RUN_INTEGRITY files=104 problems=0 not_counted=0 log_result_lines=104/104 log_commands=104/104 same_machine_record=104/104 min_gap_between_runs_s=2.942`; `DECISION R6 cost_ms=0.962 bound_ms=1.011 ... outcome=confirmed`; `DECISION R7 ... budget_density=4`; `BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 provisional=true`; `DOCUMENT_CHECK tables_rows=271 found_in_entry_2=271 document_rows=318 budgets_section_lines=167 rows_not_in_tables=0` |
| `git diff --no-index --stat development/autonomy/evidence/01-performance-baseline/tables.md development/autonomy/evidence/REV-01-performance-baseline/tables_regenerated.md` | no output: identical |
| `git diff --no-index --stat builds/perf_baseline/results development/autonomy/evidence/01-performance-baseline/bench` | only INDEX.md (added), baseline.png and preflight (moved) differ: the 100 release JSON files are byte-identical to the build output |
| `git diff --no-index --stat builds/perf_baseline_debug/results development/autonomy/evidence/01-performance-baseline/bench_debug` | only INDEX.md and preflight differ: the 4 debug JSON files are identical |
| `git diff --no-index --stat` of the capture and of the release preflight | no output: identical |
| `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=.../bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json` | exit 0, `BENCH_BUDGET_OK limits=17 breaches=0` (same table as the builder's log 7.3) |
| same with `--budget=res://resources/benchmark/budget_09_reference_targets.json` | exit 0, `BENCH_BUDGET_OK limits=2 breaches=0` |
| `compare_results.gd -- --a=.../00-performance-baseline/bench_exported/exported_high_warm2.json --b=.../bench/baseline_warm2.json` | exit 0, `BENCH_COMPARE_OK metrics=31 condition_differences=2` (preset, hash) |
| `compare_results.gd -- --a=.../00-performance-baseline/bench/quality_high_warm2.json --b=.../bench/baseline_warm2.json` | exit 0, `BENCH_COMPARE_OK metrics=31 condition_differences=4` (engine flavour, build, preset, hash) |
| `tools/dev/import` | exit 0, `first_scan_filesystem` and `loading_editor_layout` `[ DONE ]`, no `SCRIPT ERROR:` / `Parse Error:` |
| `tools/dev/run_tests` | exit 0, `TESTS_SUMMARY suites=86 tests=703 failed=0`, `run_msec=57079`, `engine_warnings=0`; only the three deliberate probe `ERROR:` blocks |
| Grep of the changed documents for target claims | every "meets a target" occurrence is a negation |

Raw spot checks (Read/Grep of result files): `baseline_warm2.json` (release, valid, p99 2.562, 1 % low 346.78,
draw calls 264/277, VRAM 394,166,272, static 0); density-4 warm files hold draw_calls.max 285 and
primitives.max 135,392; p99 at render scale 2.0: density 4 = 4.000/4.082/4.091, density 8 = 4.136/4.167/4.199;
`races_warm3.json`: 6 races noted, 5 complete, race 1 start-window max 39.422 ms (1 hitch over 33 ms), restarts
6.483/5.869/5.751/5.096/5.782 ms. The capture `01-performance-baseline/captures/baseline.png` was opened and
shows the measured configuration with the label "exported build, release".

Observation (minor, non-blocking): entry 2 section 1 says sections 11.5 and 12 are lists "whose rows name their
build"; the rows of section 12 (hazard check) do not name the build and pool the 4 debug runs (and cold runs)
with the release runs. No gate number is affected.
