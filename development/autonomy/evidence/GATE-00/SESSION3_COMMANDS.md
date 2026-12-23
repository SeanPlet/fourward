# GATE-00, session 3: commands run by the gate reviewer and what they printed

Reviewed snapshot: `40c291719f10eddd5bd9321422217e371616f2fd` on `dev/fourward-autonomy`. Date: 2026-12-23.
Every command was run from the repository root as its own call. The reviewer wrote only into
`development/autonomy/evidence/GATE-00/` (this file, `s3_boot_1080p.png`, `bench_s3/`). Sessions 1 and 2 are
recorded in `development/autonomy/handovers/GATE-00.md`; this session repeated the deciding checks instead of
relying on that record.

## 1. Tree

| Command | Outcome |
|---|---|
| `git rev-parse HEAD` | `40c291719f10eddd5bd9321422217e371616f2fd` |
| `git status --porcelain=v1 -uall` (before and after all runs) | Modified: `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json` (supervisor ledgers). Untracked: the GATE-00 evidence folder and `development/autonomy/handovers/GATE-00.md`. After the runs the only additions are this session's three evidence files. No project file changed |
| `git diff HEAD --stat` | The three supervisor ledgers only |
| `git diff --stat de0d621 HEAD` | 18 files: `README.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, the evidence and handover of `00-status-docs`, supervisor ledgers. No script, scene, resource or test changed after the last independently reviewed build |

## 2. Import and tests (AC2, AC6)

| Command | Outcome |
|---|---|
| `tools/dev/import` | Exit 0. Banner `Godot Engine v4.8.stable.steam.6b1d9928d`. No `ERROR:`, `WARNING:`, `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | Exit 0. 14 `TEST_SUITE` lines, each `failed=0`; `TESTS_INFO passed=142 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=14 tests=142 failed=0`; `run_msec=2198`. Per area: benchmark 72, boot 21, harness 34, hygiene 7, project 8 |
| `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` | Exit 1, as intended. `TESTS_SUMMARY suites=15 tests=146 failed=3`; the three `TEST_FAIL` lines name `tests/harness/fixtures/fixture_failing.gd`. The harness does fail on a failing test |

## 3. Preservation (AC1)

| Command | Outcome |
|---|---|
| `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` | Only `project.godot`: seven added lines, none removed (`run/main_scene="res://scenes/boot/boot.tscn"`; `[debug]` with `gdscript/warnings/untyped_declaration=2`; `window/size/viewport_width=1920`, `window/size/viewport_height=1080`) |
| `git ls-tree -r --name-only d8ccdcf` | Eight files: `.editorconfig`, `.gitattributes`, `.gitignore`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `project.godot` |
| `git diff --stat d8ccdcf -- .gitignore .gitattributes` | 37 insertions, no deletion |
| `git diff --stat 4cb7009 -- Fourward_Development_Pack_V5_3` and `git status --porcelain=v1 --ignored -- Fourward_Development_Pack_V5_3` | No output: the design pack is unchanged |
| Search of `docs/TECHNICAL_PLAN.md` | TD-010 (line 307), TD-012 (364), TD-021 (620) and TD-024 (707) exist and decide the seven added lines |

## 4. Boot scene (AC2)

| Command | Outcome |
|---|---|
| `tools/dev/godot --headless -- --smoke-frames=120` | Exit 0. `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none` |
| `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/GATE-00/s3_boot_1080p.png` | Exit 0. `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`; `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 ... capture_size=1920x1080`. Capture opened: title "Fourward", "ENGINEERING PLACEHOLDER", one line saying what the scene is not, three lines of engine facts, dark background. Nothing else |
| `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | Exit 0. `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080` (main scene taken from the project setting) |

## 5. Benchmark and budgets (AC4, AC7)

| Command | Outcome |
|---|---|
| `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=gate00-s3-repro-1 --out=res://development/autonomy/evidence/GATE-00/bench_s3/gate_s3_representative_1.json --capture=res://development/autonomy/evidence/GATE-00/bench_s3/gate_s3_representative_1.png` | Exit 0. `BENCH_RESULT valid=true ... frames=14033 mean_ms=1.4253 median_ms=1.395 p95_ms=1.696 p99_ms=2.171 max_ms=3.76 low1_fps=388.8 hitch33=0 hitch50=0 cpu_ms=0.4894 gpu_ms=0.8093 draw_calls=308.0 primitives=58873.0 hash=d95c160cd165`. The p99 lies inside the recorded range of the baseline (2.006, 1.836 to 2.179 ms); composition hash, draw calls and primitives equal the recorded ones. Capture opened: greybox corridor (five lanes, flat-colour facades, capsule spectators, four capsule racers with particle trails, barrier, ramp, train, tree crowns, skyline). Greybox, not production art |
| Result file read in full | Holds every metric of 09: mean, median, p95, p99, max, 1 % low, hitches over 33 and 50 ms, histogram, render CPU and GPU time, physics and process monitors, draw calls, primitives, objects, nodes, colliders, static, video, texture and buffer memory, pipeline compilations, start-up, composition, context (CPU, GPU, driver, RAM, OS, engine, renderer, resolution, VSync, cap), network as not applicable |
| `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/GATE-00/bench_s3/gate_s3_representative_1.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json` | Exit 0. `BENCH_BUDGET_OK limits=17 breaches=0`. The 17 limits printed equal the table of `docs/PERFORMANCE_BUDGETS.md` section 5.2 and the unreserved share 4.165 ms |
| The same with `--budget=res://resources/benchmark/budget_09_reference_targets.json` | Exit 0. `BENCH_BUDGET_OK limits=2 breaches=0` (mean FPS at least 120, 1 % low at least 90: the targets of 09, unmodified). A greybox corridor only; no statement about the game |
| Field search of `development/autonomy/evidence/00-performance-baseline/**/*.json` for `"valid_render_measurement": true` | 113 files, 113 matches: 78 in `bench/`, 29 in `bench_exported/`, 6 in `bench_exported_setting_off/` |
| Field search of `bench/density_{4,8}_scale*_warm*.json` for `"p99"` | Density 4: 2.318 / 2.647 / 2.255 at render scale 1.0 and 4.038 / 4.064 / 4.043 at 2.0. Density 8: 2.507 / 2.848 / 2.551 and 4.169 / 4.258 / 4.253. Medians and ranges equal the table of `docs/PERFORMANCE_BUDGETS.md` section 5.1 |
| Field search of `bench_exported/exported_density_*.json` for `"p99"`, build type, validity | All `release`, all valid. Density 4: 2.199 / 2.22 / 2.175 and 4.047 / 4.073 / 4.078; density 8 at 2.0: 4.3 / 4.254 / 4.3. Medians 2.199, 4.073 and 4.300 equal section 5.4 of the budgets. The exported build was not started by the reviewer: it writes beside the executable in `builds/`, outside the reviewer's folder |
| `git log --name-status --format="%h %s" -- docs/PERFORMANCE_BUDGETS.md resources/benchmark/budget_09_reference_targets.json resources/benchmark/budget_phase00_greybox_scene.json` | Each file added once (`dc2d171`, `de0d621`); no later commit. No budget was changed after it was set |

## 6. Reviews and issues (AC5)

| Check | Outcome |
|---|---|
| Field search of the six files in `development/autonomy/reviews/` | All `valid: true`, model `claude-fable-5-2`, effort `max`. Five PASS (`REV-00-technical-plan-2`, `-executable-baseline-1`, `-benchmark-harness-1`, `-renderer-selection-1`, `-performance-baseline-1`), one NEEDS_FIX (`REV-00-technical-plan-1`: one criterion FAIL, two minor issues, repaired, then PASS) |
| `git diff --stat <reviewed snapshot> <green commit>` for the five major tasks (`db960dd`→`4738bc3`, `297de51`→`7438bb0`, `e850566`→`dc2d171`, `197a8df`→`6642d28`, `7daf8f9`→`de0d621`) | Each differs only in supervisor ledgers, the review record and reviewer evidence. The committed revisions are the reviewed ones |
| `development/autonomy/QUALITY_ISSUES.json`, `development/autonomy/BLOCKERS.md` | Two issues, both minor, both `CLOSED_BY_PASSING_REVIEW`; no blocker entry |
| `development/autonomy/tasks.json` | `PLAN-00` and the eight `00-*` tasks `PASSED`; five marked major, each with a review task |
| Deliverables of the tasks without a review task, examined in this session | Read in full: `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`. Sampled: `docs/VISUAL_REFERENCE_MAP.md` (entries of pages 1 to 6, the mapping tables, the 21 illustrative elements) against four opened references; `docs/REPOSITORY_AUDIT.md` sections 5, 6 and 8; `docs/plans/PHASE_00.md` sections 1 and 6; the structure of `docs/ASSET_LICENSES.md` and `docs/ART_ASSET_PLAN.md`. No critical or major defect. Sessions 1 and 2 read all eight in full (handover) |

## 7. Documents (AC3, AC7, AC8)

- `docs/PERFORMANCE_BUDGETS.md` read in full; `docs/PERFORMANCE_REPORT.md` sections 1, 4, 12, 13 and 14 read;
  `docs/RENDERER_DECISION.md` section 11 read; `docs/ARCHITECTURE.md` lines 1 to 60 and section 5 and 6 read;
  `development/autonomy/DECISIONS.md` D-008, D-012 and D-019 to D-027 read.
- Counts of the status document checked against the tree: 14 files in `docs/` plus the phase plan; 14 scripts
  in `scripts/benchmark/` and two tools; two presets, three quality profiles and two budget files; ten wrappers
  in `tools/dev/`; 41 known issues (6 BLOCKED, 8 UNVERIFIED, 23 OPEN, 4 resolved); 14 suites and 142 tests.
  All correct.
- Scope search (`docs/`, `README.md`, `scripts/`, `scenes/`, `resources/`, `tests/`, `project.godot`) for
  campaign, extra circuits, extra modes, shop and ranked terms: one hit, an exclusion
  (`docs/ART_ASSET_PLAN.md` line 219, "No second circuit").
- Privacy search for user-profile paths and e-mail addresses in the deliverables and the Phase 00 evidence: two
  hits, both in `.godot/` folders of nested probe projects; `git ls-files` for those folders prints nothing
  (ignored and untracked, KI-039). `git ls-files -- .godot builds "*.exe" "*.pck" "*.zip"` prints nothing.
  `export_presets.cfg` holds no path and no credential.

## 8. Images opened in this session

- References: `Fourward_Development_Pack_V5_3/references/approved_pitch/page-02.png`, `page-06.png`,
  `page-12.png`, `17_live_race.png`.
- In-engine captures: `development/autonomy/evidence/GATE-00/s3_boot_1080p.png`,
  `development/autonomy/evidence/GATE-00/bench_s3/gate_s3_representative_1.png`.

## 9. Assessment

- AC1 to AC8 pass on the snapshot with evidence reproduced in this session. EXT1 is external and unverified.
- Phase 00 has no production-facing visual output: the boot scene and the corridor are labelled engineering
  placeholders, so the UI, athlete, environment and motion rows of 13 section 3 are not applicable and nothing
  was accepted as final art. The performance row passes at Phase 00 scope on measured data.
- Minor, not blocking, left OPEN in `docs/KNOWN_ISSUES.md` (KI-032 to KI-037): dated state statements in
  `docs/ARCHITECTURE.md` (sections 1.1, 1.2, 5), `docs/DEVELOPMENT_ROADMAP.md`, two summary rows and one missing
  note in `docs/TECHNICAL_PLAN.md`, and the "not reviewed yet" lines of `docs/PERFORMANCE_REPORT.md` and
  `docs/RENDERER_DECISION.md`. Each stands under its date or understates; none changes a decision, budget or
  measured value; the status document discloses all of them. Two more of the same class: the KI-015 reference in
  `docs/ART_ASSET_PLAN.md` section 8.1 and the capture inventory of `docs/ASSET_LICENSES.md`.
- They are not listed as issues of the verdict: `tools/fourward_autonomy/fwa/report.py` (line 206) closes every
  open issue of a lineage as `CLOSED_BY_PASSING_REVIEW` when its review passes, which would record them as
  fixed without a fix.
