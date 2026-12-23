# Handover: GATE-00 (Phase 00 acceptance gate), session 1

Written by the gate reviewer at the supervisor's context signals (68 %, then 77 %). Reviewed snapshot:
`40c291719f10eddd5bd9321422217e371616f2fd` on `dev/fourward-autonomy`. The reviewer is read-only; the only files
it wrote are this handover and `development/autonomy/evidence/GATE-00/**`.

**Session 1 returns a partial result. No verdict has been given.** The review is not finished: section 3 lists
what is left. Nothing below is a verdict.

## 1. Done in session 1 (each command was run by the reviewer on the gate snapshot)

| Check | Command | Outcome |
|---|---|---|
| Tree state | `git status`, `git diff HEAD --stat`, `git rev-parse HEAD` | HEAD is the reviewed snapshot. Only three supervisor ledgers differ (`HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`); no project file differs |
| Preservation (AC1) | `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` | Only `project.godot` differs: seven added lines, none removed (`run/main_scene`, `[debug]` with `untyped_declaration=2`, viewport width and height). `git ls-tree -r --name-only d8ccdcf` lists the eight original files. `.gitignore` and `.gitattributes`: 37 insertions, 0 deletions. TD-010, TD-012 and TD-021 exist in `docs/TECHNICAL_PLAN.md` (TD-021 read in full) |
| Import (AC2, AC6) | `tools/dev/import` | Exit 0, no `ERROR:`, `WARNING:`, `SCRIPT ERROR:` or `Parse Error:` line; tree not dirtied |
| Tests (AC6) | `tools/dev/run_tests` | Exit 0, `TESTS_SUMMARY suites=14 tests=142 failed=0`, `TESTS_INFO passed=142 skipped=0 engine_warnings=0`, `run_msec=2141` |
| Boot, headless (AC2) | `tools/dev/godot --headless -- --smoke-frames=120` | Exit 0, `BOOT_OK frames=120 drawn=0 display=headless ...` |
| Boot, rendered with capture (AC2) | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/GATE-00/gate_boot_1080p.png` | Exit 0, `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 ... capture_size=1920x1080`. Capture opened: only the labelled engineering placeholder |
| Boot, rendered from the project setting (AC2) | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | Exit 0, `BOOT_OK`, 119 of 120 frames drawn |
| Benchmark, representative, 3 warm runs (AC4, AC7) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=gate00-repro-<n> --out=res://development/autonomy/evidence/GATE-00/bench/gate_repro_representative_<n>.json` (run 1 also with `--capture`) | All exit 0, `valid=true`, hash `d95c160cd165`. p99 2.116 / 1.836 / 1.994 ms (median 1.994); mean 1.427 / 1.390 / 1.4279 ms; 1 % low 416.13 / 506.21 / 453.48 FPS; no hitch. Inside the recorded baseline range (p99 2.006, 1.836 to 2.179). Capture opened: greybox corridor, seven layers |
| Benchmark, budget density under the proxy, 3 warm runs (AC7) | the same command with `--density=4 --render-scale=2.0`, files `gate_repro_density4_scale2_<n>.json` | All exit 0, `valid=true`, hash `6a7d6f8ffee9`. p99 3.943 / 3.904 / 3.982 ms (median 3.943): inside the unreserved share of 4.165 ms. Recorded: 4.043 (4.038 to 4.064) |
| Budget comparison (AC7) | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/GATE-00/bench/gate_repro_representative_1.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json` and with `budget_09_reference_targets.json` | `BENCH_BUDGET_OK limits=17 breaches=0` and `BENCH_BUDGET_OK limits=2 breaches=0` |
| Index of the reviewer runs | `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/GATE-00/bench` | `BENCH_INDEX_OK files=6 valid=6 invalid=0 unreadable=0 warm_configurations=2` |
| Budget history (AC7) | `git log --name-status --format="%h %s" -- docs/PERFORMANCE_BUDGETS.md resources/benchmark/budget_09_reference_targets.json resources/benchmark/budget_phase00_greybox_scene.json` | Each file added by one commit (`dc2d171`, `de0d621`), no later commit: no budget was relaxed |
| Stored results against the tables (AC4, AC7) | Read of `density_4_scale2_warm1.json`; search of `p99` in the density 4 and 8 files at render scale 2.0 | 4.038 / 4.064 / 4.043 and 4.169 / 4.258 / 4.253: equal to the tables of the report and the budgets. Result-file counts: 78 + 29 + 6 = 113 |
| Reviews bound to revisions (AC5) | `git diff --stat <reviewed snapshot> <green commit>` for the five major tasks | In each case only supervisor ledgers and the reviewer's own evidence differ |
| Ledger (AC5) | Search of `tasks.json`; read of `QUALITY_ISSUES.json`, `BLOCKERS.md`, `DECISIONS.md`, the six files in `reviews/` (fields), `REV-00-executable-baseline-1.json` in full | `PLAN-00` and the eight `00-*` tasks `PASSED`; five PASS records and one NEEDS_FIX (two minor issues, both `CLOSED_BY_PASSING_REVIEW`); every record `claude-fable-5-2` / `max`; no blocker entry |
| Renderer choice (AC3) | Read of `docs/RENDERER_DECISION.md` section 11 and its section list | Decision (Forward+ on D3D12 stays), justification by TD-017 and consequences are recorded; sections 4 to 10 hold the measurements, the capability comparison and the item-by-item application |
| Registers (AC3) | Heading search of `docs/TECHNICAL_PLAN.md` and `docs/ARCHITECTURE.md` | Assumptions register (section 1), decisions TD-001 to TD-027, approach per phase, test strategy, risks, external prerequisites; architecture: layout, layers, rules, proposed interfaces, phase per module |
| Scope search (AC8) | Search of `docs/` for future-backlog items, extra maps and modes (campaign, endless or team mode, second or new circuit, ranked, battle pass, cosmetic shop, Perfect Launch, boot customisation, highlight export, `10_FUTURE_BACKLOG`) | 13 hits in 6 files. Every hit is an exclusion or a deferral ("Not part of this slice", "deferred", "Nothing of `10_FUTURE_BACKLOG.md` is planned or started"). `README.md`: "The approved scope is a single map, Metro Madness" |
| Pack integrity | `git diff --stat 4cb7009 HEAD -- Fourward_Development_Pack_V5_3` | No output: the design pack is unchanged since it was added |
| Status document (AC8) | Full read of `docs/DEVELOPMENT_STATUS.md`; its counts checked against the tree and the test output | 14 suites / 142 tests by area, 14 documents in `docs/`, 14 benchmark scripts, 10 wrappers, 41 known issues (6 / 8 / 23 / 4), 9 of 16 living documents: all correct. Unverified items are labelled as such |

Documents read in full: `docs/DEVELOPMENT_STATUS.md`, `docs/plans/PHASE_00.md`, `docs/BENCHMARKING.md`,
`docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`, `docs/KNOWN_ISSUES.md`, `README.md`; of the pack: 05,
09, 11, 12, 13 and `MASTER_PROMPT.md`. Code read: `scripts/boot/boot.gd`, `scripts/boot/user_args.gd`,
`scenes/boot/boot.tscn`, the two budget files, `project.godot`, the wrappers `capture`, `godot`, `run_tests`,
`run_build`.

Images opened: `development/autonomy/evidence/GATE-00/gate_boot_1080p.png`,
`development/autonomy/evidence/GATE-00/bench/gate_repro_representative_1.png`. No approved reference image has
been opened yet.

## 2. Findings so far (not rated in a verdict)

- Every claim of `docs/DEVELOPMENT_STATUS.md` that was repeated reproduced. No defect was found against AC1, AC2,
  AC4, AC6 or AC7. No performance regression: the reviewer's medians lie inside the recorded ranges, and the
  budget density stays inside the unreserved share.
- **Open point for the final session to decide:** KI-032 to KI-037 (`docs/KNOWN_ISSUES.md` section D). State
  statements in `docs/ARCHITECTURE.md` (status line and section 1.1 "State on 2026-12-22": `scripts/`, `scenes/`,
  `resources/`, `tests/` and `export_presets.cfg` "do not exist"; read by the reviewer), in
  `docs/DEVELOPMENT_ROADMAP.md`, in two summary rows of `docs/TECHNICAL_PLAN.md`, and the "not reviewed yet"
  sentences of `docs/PERFORMANCE_REPORT.md` entry 1 section 14 (read by the reviewer) and
  `docs/RENDERER_DECISION.md` section 13 are behind the present state. The review record of
  `00-executable-baseline` asked for a documentation task "before GATE-00" and called it non-blocking; the
  ledger holds no such task. Leaning of session 1, not final: minor. The statements are dated or are status
  sentences, they change no decision, budget, measured value, rule or interface, and the status document is
  accurate and names each one. AC5 excludes open critical and major issues only.
- Observation outside the scope of the phase tasks: every commit of the branch carries the trailer
  `Co-Authored-By: Claude Opus 5.5`, while the commit body and the run log record `claude-fable-5-2` / `max` for
  the worker. The supervisor writes the trailer; no worker can change it.

## 3. Still to do (a fresh session; essential items only)

1. Confirm the tree: `git rev-parse HEAD` and `git status --short` (expected beside the supervisor's ledgers:
   this handover and `development/autonomy/evidence/GATE-00/`).
2. **AC5, the deliverables that had no separate review and were not yet examined:** `docs/REPOSITORY_AUDIT.md`,
   `docs/ASSET_LICENSES.md`, `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`. Spot-check the map against
   at least two approved reference images (open them), and check that the stress-scene estimate of
   `docs/ART_ASSET_PLAN.md` section 13.4 gives the counts of the representative preset (8 facade fronts per
   side, 2 overhead structures, 6 banners, 10 tree crowns, 25 spectators, 12 skyline towers). The four other
   unreviewed deliverables (`docs/plans/PHASE_00.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`,
   `README.md`) were read in full and found accurate.
3. AC3, remainder: the rows A-001 to A-045 of the assumptions register and the bodies of TD-010 and TD-012.
4. Privacy spot check of tracked files (no user-profile path, no e-mail address).
5. Decide the weight of KI-032 to KI-037 (section 2) and return the verdict: one entry each for AC1 to AC8 and
   EXT1 (external, unverified: KI-003, no second machine; no document claims a lower-spec result), the visual
   matrix rows of 13 section 3 as not applicable with the justification (Phase 00 has no production-facing
   visual output; the boot scene and the corridor are labelled engineering placeholders and count towards no
   visual gate), and the performance row from the measurements above.

## 4. Next action

A fresh gate session does section 3 and returns the verdict with `task_id` = `GATE-00`, `reviewed_task_id` =
`GATE-00`, `reviewed_sha` = `40c291719f10eddd5bd9321422217e371616f2fd`. It need not repeat section 1; the
reviewer's files are in `development/autonomy/evidence/GATE-00/` (`gate_boot_1080p.png`, `bench/` with six
results, one capture and `INDEX.md`). Re-running `tools/dev/import` and `tools/dev/run_tests` once is cheap and
keeps the AC6 evidence current for the session that signs the verdict.
