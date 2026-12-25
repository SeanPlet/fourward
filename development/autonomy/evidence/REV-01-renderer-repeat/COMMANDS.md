# REV-01-renderer-repeat: reviewer commands and outcomes (2026-12-25, session 1)

Snapshot `83be16c03550c474b2cc55f82a1cd4253bd049df` (commit, parent `4ff84b8`); HEAD `dc6b354`. Repository root.

| # | Command | Outcome |
|---|---|---|
| 1 | `git status`; `git diff HEAD --stat` | 10 tracked files changed (3 supervisor ledgers, 5 docs, 2 harness/test files); untracked: `evidence/01-renderer-repeat/`, `handovers/01-renderer-repeat.md` |
| 2 | `git diff 83be16c... --stat` | only RUN_LOG.jsonl/tasks.json (supervisor) and the untracked evidence differ: tracked docs, scripts and tests equal the snapshot |
| 3 | `git diff HEAD -- project.godot export_presets.cfg` | empty |
| 4 | `git diff HEAD --numstat -- docs/... project.godot export_presets.cfg tests/project` | `17 2 BENCHMARKING.md`, `13 0 DEVELOPMENT_STATUS.md`, `13 4 KNOWN_ISSUES.md`, `436 1 RENDERER_DECISION.md`, `60 0 TECHNICAL_PLAN.md`; nothing for project.godot, export_presets.cfg, tests/project |
| 5 | `git diff HEAD -U0 -- docs/RENDERER_DECISION.md` (preview) | hunks `@@ -620 +620,3 @@` (section 13 sentence) and `@@ -641,0 +644,433 @@` (appended); 3+433=436 added, 1 removed = numstat, so sections 1-14 change only in that sentence |
| 6 | `diff -rq builds/renderer_repeat/results development/autonomy/evidence/01-renderer-repeat/bench` | only "Only in" lines (INDEX.md; png; preflight/, supplementary/): all 48 JSON byte-identical |
| 7 | `diff -rq .../results/supplementary .../01-renderer-repeat/supplementary`; same for `preflight` | identical (only INDEX.md extra) |
| 8 | `sha256sum` of the 4 PNG in build results and in `captures/` | pairwise equal |
| 9 | `git ls-tree -r 83be16c -- <7 key evidence files>` | blobs listed; `git hash-object` on working files was denied by the permission system (not retried) |
| 10 | `ls -la --time-style=full-iso` code files and build | code 03:18:31/03:18:55, exe 03:19:19 (+0200): the export holds the final label code |
| 11 | `tools/dev/import` | exit 0; first_scan_filesystem and loading_editor_layout `[ DONE ]`; no SCRIPT ERROR / Parse Error |
| 12 | `tools/dev/run_tests` | exit 0; `TESTS_DURATION run_msec=56487`; `TESTS_INFO passed=696 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=84 tests=696 failed=0`; only the 3 deliberate probe ERROR blocks; test_bench_stress_corridor 12/0, test_project_settings 7/0 |
| 13 | `tools/dev/run_build builds/renderer_repeat/renderer_repeat.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark --preset=stress_heavy --render-scale=2.0 --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=rev_forward_plus_d3d12_c_heavy_scale2 --out=C:/.../REV-01-renderer-repeat/rev_forward_plus_d3d12_c_heavy_scale2.json` | `valid=true renderer=forward_plus/d3d12 viewport=1920x1080 frames=6419 mean_ms=3.1161 p99_ms=3.846 low1_fps=245.79 gpu_ms=2.6928 draw_calls=267.0 hash=bd729efc1507` (builder warm p99 3.956-3.989) |
| 14 | same with `--rendering-method mobile`, label `rev_mobile_d3d12_c_heavy_scale2` | `valid=true renderer=mobile/d3d12 frames=13172 mean_ms=1.5184 p99_ms=2.34 low1_fps=383.07 gpu_ms=1.1851 draw_calls=213.0 hash=bd729efc1507` (builder 2.241-2.275). Mobile minus incumbent -1.506 ms: the material lead of condition C reproduces |

Not run on purpose: the builder's `check_runs.gd` (it rewrites `decision_tables.md` in the builder's folder). Instead
every warm p99 and 1 % low cell, all nine item-5 rows, the item-6 and item-7 tables, the numbers of sections 18.4,
18.5 and 19.2 were recomputed by hand from the logged `BENCH_RESULT` lines and matched; the warm tables also equal
`bench/INDEX.md`, which the project's index tool (a separate code path) wrote. All four captures were opened.
