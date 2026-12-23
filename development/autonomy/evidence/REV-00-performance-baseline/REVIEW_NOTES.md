# Reviewer notes: REV-00-performance-baseline

Independent review of task `00-performance-baseline`. Reviewed snapshot
`7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a`; repository HEAD `6642d28b538f9547ae8e7031bd4db47acf7cea5e` with the
task's files uncommitted in the working tree. Date 2026-12-23. EV is
`development/autonomy/evidence/00-performance-baseline`.

Files of this folder: `verify_numbers.gd` (the reviewer's own recomputation), `recomputed.md` (its complete
output), this file.

## Commands run by the reviewer and their outcomes

| # | Command | Outcome |
|---|---|---|
| 1 | `git rev-parse HEAD` | `6642d28b538f9547ae8e7031bd4db47acf7cea5e` |
| 2 | `git status --short` | Three supervisor ledgers, five modified files and the new files of the task; all inside the task's scope; `project.godot` not listed |
| 3 | `git diff HEAD -- project.godot` | No output: empty diff |
| 4 | `tools/dev/import` | Exit 0; both blocks end with `[ DONE ]`; no `Parse Error:` and no `SCRIPT ERROR:` line; the tree was not dirtied |
| 5 | `tools/dev/run_tests` | Exit 0; `TESTS_INFO passed=142 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=14 tests=142 failed=0` |
| 6 | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json` | Exit 0; `BENCH_BUDGET_OK limits=17 breaches=0`; the 17 rows are identical to the table quoted in the report, section 12 |
| 7 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-performance-baseline/verify_numbers.gd` | Exit 1 with `CELLS checked=215 found_in_documents=213` and `PROBLEMS 2`. Both are artefacts of the reviewer's script, not findings (see below) |
| 8 | `git diff --stat 7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a -- docs/TECHNICAL_PLAN.md docs/KNOWN_ISSUES.md docs/BENCHMARKING.md docs/DEVELOPMENT_STATUS.md tests/benchmark/test_bench_tools.gd project.godot` | No output: the working tree equals the reviewed snapshot for these files |
| 9 | `git diff --stat 7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a:docs/PERFORMANCE_REPORT.md docs/PERFORMANCE_REPORT.md` (and the same for `docs/PERFORMANCE_BUDGETS.md`) | No output: both documents equal their blobs in the snapshot |
| 10 | `git diff --name-status --diff-filter=D 812b0b8b59ca7a9c7ebebe85d263a2837f25a09b 7daf8f9f02cb9bfc6179f8a00c8c2e8e13cbfb3a -- development/autonomy/evidence/00-performance-baseline` | No output: no evidence file was deleted between the supervisor's first checkpoint of the task (04:15 UTC) and the snapshot |
| 11 | Searches (ripgrep) for a user name, drive paths, user folders, e-mail addresses and names of environment variables in EV, the six changed documents, the new test, the preset, the budget file and the builder's handover; and for `OS.execute`, `create_process`, `create_instance`, `shell_open` in every `*.gd` | No match |

## What `verify_numbers.gd` established from the 113 raw result files

- 78 files in `bench/`, 29 in `bench_exported/`, 6 in `bench_exported_setting_off/`; 5 cold and 108 warm.
- Every file: `valid_render_measurement` true; label equal to the file name; one machine record
  (i7-8700K, 12 logical cores, 34,289,475,584 bytes, Windows 10.0.19045, RTX 3080 Ti, NVIDIA 32.0.16.2147,
  2560x1440 at 165.08 Hz, forward_plus on d3d12 12_0, windowed, VSync disabled, `max_fps` 0, 60 ticks, seed
  20261222); root viewport and window 1920x1080 (1280x720 in the three `res_720p` runs); 5 s + 20 s; render scale as
  named; focus held; no frame above 33 ms, no pipeline compilation and no frame without draw in the measured
  interval. The 78 editor files record `4.8-stable (steam)`, `debug`, editor build; the 35 exported files record
  `4.8-stable (official)`, `release`, `is_debug_build` false.
- No two runs overlap: the smallest distance between two scene-ready stamps is 26 s for runs of about 25 s.
- Every result file is listed in the `INDEX.md` of its folder.
- 213 recomputed cells (`median (min–max)` by nearest rank: frame mean, p99, 1 % low, render CPU, render GPU,
  draw calls, primitives for every reported configuration, and the cold rows) stand unchanged in
  `docs/PERFORMANCE_REPORT.md`; the p99 cells of the sweep also stand in `docs/PERFORMANCE_BUDGETS.md`.
- The sweep verdicts are as reported: render scale 1.0 inside up to density 16 and exceeding at 32 (5.028 ms);
  render scale 2.0 inside up to density 4 (4.043 ms, 0.122 ms to spare) and exceeding at 8 (4.253 ms). Exported
  build: density 4 inside (2.199 and 4.073 ms), density 8 at render scale 2.0 exceeding (4.300 ms).
- All 16 count limits of the budget file equal the largest value of the warm runs at density 4 (memory from
  render scale 1.0); the frame-time limit is one half of 8.33 ms; the representative composition is inside each.
- Also confirmed: worst frame 8.933 ms in `density_32_scale1_warm1`; peaks of 262,371,944 bytes static and
  1,167,118,336 bytes video memory; static memory 0 in all exported files; run window 03:48:27 to 05:17:53 UTC;
  first frame 2110.9 ms in `exported_high_cold1` and 49.4 ms in `exported_high_repeat_cold1`; the offsets
  0.4524, 0.4464, 0.4482, 0.4668, 0.4672 ms of section 10; the composition columns of the layer table; the
  equal composition hash of the heavy preset and density 2.

### The two `PROBLEM` lines of command 7

`primitives = 58874 (58874–58874)` and `primitives = 58874 (58868–58874)` belong to the two rows of the diagnostic
with `multi_bounce_occlusion` switched off. The reviewer's script looks for seven cells per row; the report's
table of that diagnostic (section 11.5) has five columns and no primitives column, so these two cells cannot
stand there. The five cells that the table does hold were found for both rows. No document defect.

## Images opened

- `EV/captures/quality_high.png` and `EV/captures/quality_low.png`: real 1920x1080 in-engine captures of the same
  moment of the greybox corridor (lane lines and barriers, facade shells with window bands, trees, a stand with
  instanced figures, skyline in haze, four capsule racers with particle trails, a ramp block). `high` has smooth
  edges, a soft shadow and glow on the particles; `low` has stepped edges and no glow. Engineering placeholders,
  as the documents say; the task has no visual acceptance criterion.

## Not done by the reviewer

- `EV/check_runs.gd` was not run: it rewrites `EV/tables.md`, and the review is read-only outside this folder.
  The recomputation above replaces it.
- No benchmark run was repeated (a rendered run was not needed to judge the criteria; the numbers were
  recomputed from the raw files).
- `tests/benchmark/test_bench_export.gd` and the diff of `docs/BENCHMARKING.md` were not read line by line
  (context limit): the suite was executed (3 tests pass), the builder's logged control shows it failing on a
  planted path and credential, and the key lines of section 12 were checked by search.
