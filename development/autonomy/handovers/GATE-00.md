# Handover: GATE-00 (Phase 00 acceptance gate), session 2

Written by the gate reviewer in session 2 at the supervisor's context signals (65 %, then 76 %). Reviewed
snapshot: `40c291719f10eddd5bd9321422217e371616f2fd` on `dev/fourward-autonomy`. The reviewer is read-only; the
only files it wrote are this handover and `development/autonomy/evidence/GATE-00/**`.

**State: every check of the review is finished; the reviewer's conclusion is PASS (section 5).** At the
supervisor's instruction of 76 % session 2 returns its structured output with status partial; that output carries
the complete verdict. If a fresh session is started, it does only section 6.

## 1. Done in session 1 (each command run by the reviewer on the gate snapshot)

| Check | Outcome |
|---|---|
| Tree state | HEAD is the reviewed snapshot; only three supervisor ledgers differ (`HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`) |
| Benchmark, representative, 3 warm runs (`bench/gate_repro_representative_<n>.json`) | All `valid=true`, hash `d95c160cd165`; p99 2.116 / 1.836 / 1.994 ms; no hitch. Inside the recorded baseline range (2.006, 1.836 to 2.179) |
| Benchmark, density 4 at render scale 2.0, 3 warm runs (`bench/gate_repro_density4_scale2_<n>.json`) | All `valid=true`, hash `6a7d6f8ffee9`; p99 3.943 / 3.904 / 3.982 ms: inside the unreserved share of 4.165 ms. Recorded: 4.043 (4.038 to 4.064) |
| Index of those runs | `BENCH_INDEX_OK files=6 valid=6 invalid=0 unreadable=0 warm_configurations=2` (`bench/INDEX.md`) |
| Budget history | Each of the three budget files was added by one commit (`dc2d171`, `de0d621`) and has no later commit |
| Stored results against the tables | `density_4_scale2` and `density_8_scale2` p99 values equal the tables of the report and the budgets; result-file counts 78 + 29 + 6 = 113 |
| Reviews bound to revisions | For the five major tasks the reviewed snapshot and the green commit differ only in supervisor ledgers and reviewer evidence |
| Ledger | `PLAN-00` and the eight `00-*` tasks `PASSED`; no blocker entry |
| Renderer choice | `docs/RENDERER_DECISION.md` section 11: decision, justification by TD-017, consequences |
| Registers | `docs/TECHNICAL_PLAN.md`: assumptions register, decisions TD-001 to TD-027 (TD-021 read in full), approach per phase, test strategy, risks, external prerequisites |
| Scope search | 13 hits in 6 files, each an exclusion or a deferral; no future-backlog item, extra map or mode is planned |
| Status document | Counts checked against the tree and the test output: all correct; unverified items are labelled |

Read in full in session 1: `docs/DEVELOPMENT_STATUS.md`, `docs/plans/PHASE_00.md`, `docs/BENCHMARKING.md`,
`docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`, `docs/KNOWN_ISSUES.md`, `README.md`; code:
`scripts/boot/boot.gd`, `scripts/boot/user_args.gd`, `scenes/boot/boot.tscn`, the two budget files, `project.godot`.

## 2. Done in session 2 (each command run by the reviewer on the same snapshot)

| Check | Command | Outcome |
|---|---|---|
| Tree | `git rev-parse HEAD`, `git status --porcelain=v1 -uall`, `git diff HEAD --stat` | Snapshot confirmed; three supervisor ledgers modified; untracked: this handover and the GATE-00 evidence folder |
| Import (AC2, AC6) | `tools/dev/import` | Exit 0; no `ERROR:`, `WARNING:`, `SCRIPT ERROR:` or `Parse Error:` line |
| Tests (AC6) | `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=14 tests=142 failed=0`; `TESTS_INFO passed=142 skipped=0 engine_warnings=0`; `run_msec=2161` |
| Preservation (AC1) | `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` | Only `project.godot`: seven added lines, none removed (`run/main_scene`; `[debug]` with `gdscript/warnings/untyped_declaration=2`; `window/size/viewport_width=1920`, `viewport_height=1080`) |
| Preservation (AC1) | `git diff --stat d8ccdcf -- .gitignore .gitattributes`; `git ls-tree -r --name-only d8ccdcf`; `git diff --stat 4cb7009 HEAD -- Fourward_Development_Pack_V5_3` | 37 insertions, no deletion; eight original files; design pack unchanged |
| Boot, headless (AC2) | `tools/dev/godot --headless -- --smoke-frames=120` | Exit 0; `BOOT_OK frames=120 drawn=0 display=headless` |
| Boot, rendered with capture (AC2) | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/GATE-00/s2_boot_1080p.png` | Exit 0; `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 ... capture_size=1920x1080`. Capture opened: the labelled engineering placeholder only |
| Boot, rendered from the project setting (AC2) | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | Exit 0; `BOOT_OK`, 119 of 120 frames drawn |
| Benchmark (AC4, AC7) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=gate00-s2-repro-1 --out=res://development/autonomy/evidence/GATE-00/bench_s2/gate_s2_representative_1.json --capture=res://development/autonomy/evidence/GATE-00/bench_s2/gate_s2_representative_1.png` | Exit 0; `valid=true`; mean 1.4156 ms, p99 1.912 ms, 1 % low 457.45 FPS, no hitch, 308 draw calls, 58,874 primitives, hash `d95c160cd165`. Capture opened: greybox corridor with its layers |
| Budget comparison (AC7) | `compare_results.gd` with that result against `budget_phase00_greybox_scene.json` and `budget_09_reference_targets.json` | `BENCH_BUDGET_OK limits=17 breaches=0`; `BENCH_BUDGET_OK limits=2 breaches=0`. The 17 limits printed equal the table of `docs/PERFORMANCE_BUDGETS.md` section 5.2 |
| Exported-build records (AC4, AC7) | Field search of the six `exported_density_4_*` files in `development/autonomy/evidence/00-performance-baseline/bench_exported/` | All valid, build type `release`; p99 2.199 / 2.22 / 2.175 ms at render scale 1.0 and 4.047 / 4.073 / 4.078 ms at 2.0: the medians 2.199 and 4.073 equal the documents. The exported build itself was not started by the gate reviewer |
| Unreviewed deliverables (AC5) | Full read of `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md` | No critical or major defect. The map's entries match the six reference images opened (below). The stress-scene estimate of the asset plan (section 13.4) equals `resources/benchmark/preset_representative.tres`: 8 fronts per side, 2 overhead structures, 6 banners, 10 tree crowns, 25 spectators in 2 groups, 12 towers in 2 layers, 1 barrier, 1 ramp, 1 token, 3 train cars |
| Review records and issue ledger (AC5) | Field search of the six files in `development/autonomy/reviews/` and of `development/autonomy/QUALITY_ISSUES.json` | All records `valid: true`, `claude-fable-5-2` / `max`; five PASS, one NEEDS_FIX (its AC4, two minor issues, repaired, then PASS). The ledger holds those two issues only, both minor and `CLOSED_BY_PASSING_REVIEW` |
| Stale statements (KI-032 to KI-037) | Read of `docs/ARCHITECTURE.md` lines 1 to 59 and 623 to 668, `docs/DEVELOPMENT_ROADMAP.md` in full, `docs/KNOWN_ISSUES.md` in full | Confirmed as described by the known-issues entries; assessment in section 3 |
| Budgets document (AC7) | Full read of `docs/PERFORMANCE_BUDGETS.md` | The targets of 09 are quoted unmodified; the reference PC record is complete; budgets are provisional and measured; section 7 forbids any relaxation to pass a gate |
| Assumptions and decisions (AC3) | Search of `docs/TECHNICAL_PLAN.md` | 45 rows A-001 to A-045 in one table (lines 36 to 80) with the columns assumption, status, evidence; the sampled rows A-012, A-035, A-041 and A-045 are verified with evidence, marked unverified, or name the superseding row. TD-010 and TD-012 have context, decision and alternatives and decide the added lines of `project.godot` |
| Privacy | Search of the working tree for user-profile paths and e-mail addresses; search for the account name | No user-profile path and no e-mail address. The account name occurs only inside the address of the public remote, in six files of the supervisor and the setup session (the remote is public by D-003); in no deliverable of a Phase 00 task |
| Commit trailer | `git log -3 --format=%h%x20%s%n%b` | Commit bodies record `Model: claude-fable-5-2 effort max`; the trailer written by the supervisor reads `Co-Authored-By: Claude Opus 5.5`. Outside the phase tasks; reported to the supervisor |

Also read in full in session 2: of the pack `13`, `05`, `09`, `08` and `MASTER_PROMPT.md`; `docs/DEVELOPMENT_STATUS.md`.

Images opened in session 2:
- References: `Fourward_Development_Pack_V5_3/references/approved_pitch/17_live_race.png`, `page-12.png`,
  `page-09.png`, `16_start_grid.png`, `15_athlete_selection.png`, `page-07.png` (same folder).
- In-engine captures: `development/autonomy/evidence/GATE-00/s2_boot_1080p.png`,
  `development/autonomy/evidence/GATE-00/bench_s2/gate_s2_representative_1.png`.

## 3. Findings and assessment

- No defect against AC1 to AC8. No performance regression; no budget changed. EXT1 is external and unverified.
- **KI-032 to KI-037 (state statements behind the present state): minor, not blocking.** Reasons: each
  statement stands under an explicit date ("State on 2026-12-22", "On that date", "State is taken from the task
  ledger on 2026-12-22") or is a "not reviewed yet" sentence, so each understates and none overclaims; none
  changes a decision, budget, measured value, rule or interface; each is disclosed in `docs/KNOWN_ISSUES.md`
  and in rows G3, G5, G7 and G8 of the status document; the roadmap's own section 6 says that a gate changes
  its state columns, and the architecture's vocabulary lets a module become "implemented" only when its phase
  has passed its gate. No criterion AC1 to AC8 fails by its wording, and AC5 excludes critical and major issues
  only.
- Two further observations of the same minor class, not in the known-issues list: `docs/ART_ASSET_PLAN.md`
  section 8.1 still calls the UI base size "the open item KI-015" (resolved by TD-010 on 2026-12-22); the
  inventory of `docs/ASSET_LICENSES.md` (sections 1 and 2.3) lists the captures of `PLAN-00` only, while later
  tasks added in-engine captures under `development/autonomy/evidence/` (project output that never ships).
- How the supervisor treats a verdict (read in `tools/fourward_autonomy/fwa/review.py` and `report.py`): an
  evidence entry of a PASS criterion that looks like a path must exist; a PASS may carry minor issues only, and
  it appends them and then closes them at once as `CLOSED_BY_PASSING_REVIEW`. Therefore the unfixed minor items
  are named in the notes and in `next_action` of the verdict and are **not** listed as its issues; they stay
  OPEN in `docs/KNOWN_ISSUES.md`.

## 4. Follow-ups named in the verdict (none blocks the gate)

1. Documentation follow-up, early in Phase 01: KI-032 to KI-037 and the two observations of section 3; after
   the gate the state columns of `docs/DEVELOPMENT_ROADMAP.md` and `docs/ARCHITECTURE.md` section 5 also take the
   passed gate with its evidence path.
2. Before the Phase 01 gate: KI-026, KI-027, KI-030 and KI-038.
3. For the supervisor or the owner: the commit trailer (section 2) and the two wordings of the review rule
   (KI-041).

## 5. The verdict (conclusion of sessions 1 and 2)

`task_id` = `GATE-00`, `reviewed_task_id` = `GATE-00`, `reviewed_sha` =
`40c291719f10eddd5bd9321422217e371616f2fd`, verdict PASS, no issue listed.

| Criterion | Status | Evidence (sections 1 and 2 hold the commands) |
|---|---|---|
| AC1 | PASS | Preservation diffs; `project.godot`; `docs/TECHNICAL_PLAN.md` TD-010, TD-012, TD-021; `tests/project/test_project_settings.gd`, `tests/project/test_original_files.gd` |
| AC2 | PASS | Import; the three boot runs; `development/autonomy/evidence/GATE-00/s2_boot_1080p.png`; `scenes/boot/boot.tscn` |
| AC3 | PASS | `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/RENDERER_DECISION.md`, `docs/REPOSITORY_AUDIT.md`. Note KI-032 to KI-037 |
| AC4 | PASS | `scenes/benchmark/benchmark.tscn`, `docs/BENCHMARKING.md`, `docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`; `development/autonomy/evidence/GATE-00/bench_s2/gate_s2_representative_1.json`; `development/autonomy/evidence/GATE-00/bench/INDEX.md` |
| AC5 | PASS | The six records in `development/autonomy/reviews/`; `development/autonomy/QUALITY_ISSUES.json`; `development/autonomy/BLOCKERS.md`; `docs/KNOWN_ISSUES.md`; the direct examination of the eight deliverables without a review of their own |
| AC6 | PASS | `tools/dev/import` and `tools/dev/run_tests` on the snapshot (section 2) |
| AC7 | PASS | `docs/PERFORMANCE_REPORT.md`, `docs/PERFORMANCE_BUDGETS.md`, the two budget files in `resources/benchmark/`, the reviewer's seven runs and two comparisons |
| AC8 | PASS | `docs/DEVELOPMENT_STATUS.md` (read in full in both sessions; counts and results reproduced) |
| EXT1 | EXTERNAL_UNVERIFIED | `docs/KNOWN_ISSUES.md` KI-003: no second machine; no document claims a lower-spec result |
| Visual rows of 13 section 3: UI and HUD, athletes, Metro Madness, motion | N/A | Phase 00 has no production-facing visual output; the boot scene and the corridor are labelled engineering placeholders that count towards no visual gate |
| Performance row of 13 section 3; reference-map duty of 08 section 7 | PASS at Phase 00 scope | Measured data only (editor binary and exported release build), reproduced by the reviewer; the map checked against six references |

## 6. Next action (only if a fresh session is started)

1. Confirm the tree (`git rev-parse HEAD`, `git status --short`), then run `tools/dev/import` and
   `tools/dev/run_tests`.
2. Open at least one approved reference and one capture of the GATE-00 evidence folder, so that
   `images_inspected` lists images of that session.
3. Return the verdict of section 5 with the evidence of sections 1 and 2 and the follow-ups of section 4 in
   `next_action`. Nothing else is left; no document needs to be read again.
