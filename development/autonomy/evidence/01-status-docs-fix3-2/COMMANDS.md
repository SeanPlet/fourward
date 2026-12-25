# Commands of task 01-status-docs-fix3-2 (repair of the consistency check, defect S3-I6)

Run from the repository root on 2026-12-25, HEAD `71e8c7a`, branch `dev/fourward-autonomy`, session 2. FX is this folder
(`development/autonomy/evidence/01-status-docs-fix3-2/`). File searches are the Glob tool, text searches the Grep tool
(the worker may not pipe shell output); their results are copied here. Listings of folders are abbreviated to the names
that rows of section 9 of `development/autonomy/evidence/01-status-docs/consistency_check.md` cite.

## 1. Git state

```text
git rev-parse HEAD
71e8c7abd1774bf6cae173e49b3e67bd7e92c057
git rev-parse --abbrev-ref HEAD
dev/fourward-autonomy
git diff a731e76 71e8c7a -Grendering --stat -- project.godot
(no output)
git ls-tree 71e8c7a docs/DEVELOPMENT_STATUS.md
100644 blob e1804409c5ab6628ba44f24ad680b4e9aeeec1e0	docs/DEVELOPMENT_STATUS.md
git log --oneline -20
71e8c7a feat(phase-01): phase 01 performance baseline budgets and reserved share on the export
e98fd61 feat(benchmark): repeat the renderer comparison on the stress corridor and keep Forward+ on D3D12
dc6b354 feat(benchmark): add representative stress corridor with fake skyline and crowd tiers
61f2372 feat(benchmark): measure input latency and confirm 60 ticks per second
3226a28 feat(ui): add pitch-style HUD shell and theme skeleton bound to race state
f140348 feat(racers): add temporary rigged placeholder racer through the scripted Blender pipeline
9ca7e9c feat(autonomy): fall back to Opus 5.5 max while the Fable scope is capped
a52db70 feat(camera): add follow camera of MASTER 6 with stable-view tests and captures
a162213 feat(app): add playable greybox race with input, driver, shell and race screen
87a509f feat(race): add race simulation, greybox course and ten headless clean finishes
d44dec7 feat(movement): add swept collision against proxies and the three recoveries
bbde801 feat(sim): add simulation core types and free movement of one racer
b71c817 docs(plan): plan phase 01 runner fundamentals
a731e76 docs(autonomy): accept phase 00 gate
40c2917 docs(status): finalise Phase 00 status, known issues and README for the gate
082a925 docs(autonomy): record delegated model-selection decision (D-027)
de0d621 feat(benchmark): add Phase 00 baseline, scene budgets and export preset
6642d28 docs(renderer): record the Phase 00 renderer decision and keep Forward+ on D3D12
dc2d171 feat(benchmark): add benchmark harness, greybox stress corridor and result tools
7438bb0 feat(tests): add test harness, engineering boot scene and project preservation tests
```

`git diff a731e76 71e8c7a -Grendering --stat -- project.godot` printed nothing: no line mentioning `rendering` was added or
removed in `project.godot` between the accepted Phase 00 gate and HEAD (the renderer decision of Phase 00 stands).
The diff of the population (made again after the last edit of the four documents, see section 6):
`git diff 71e8c7a -U0 --output=development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md` (exit 0, no output).

## 2. File searches (Glob)

- `resources/obstacles/*.tres`: `low_barricade`, `overhead_sign`, `full_blocker`, `gap`, `scheduled_blocker` (5).
- `resources/maps/**/*.tres`: `greybox_course`, `stress_corridor_course`; in `greybox_scripts/`: `clean_01` to `clean_10`,
  `clean_18`, `recovery_minor`, `recovery_major`, `recovery_fall` (14); in `stress_scripts/`: `stress_0` to `stress_3` (4).
- `resources/benchmark/*`: `preset_representative.tres`, `preset_heavy.tres`, `preset_stress_representative.tres`,
  `preset_stress_heavy.tres`, `quality_low.tres`, `quality_medium.tres`, `quality_high.tres`, `stress_movement_config.tres`,
  `stress_race.tres`, `budget_09_reference_targets.json`, `budget_phase00_greybox_scene.json`,
  `budget_phase01_stress_corridor.json` (12 files; four presets).
- `docs/*.md`: 15 files (`REPOSITORY_AUDIT`, `ART_ASSET_PLAN`, `VISUAL_REFERENCE_MAP`, `ASSET_LICENSES`, `RENDERER_DECISION`,
  `PERFORMANCE_REPORT`, `PERFORMANCE_BUDGETS`, `TECHNICAL_PLAN`, `BENCHMARKING`, `ARCHITECTURE`, `TESTING_GUIDE`,
  `DEVELOPMENT_ROADMAP`, `GAME_DESIGN`, `DEVELOPMENT_STATUS`, `KNOWN_ISSUES`); `docs/plans/*`: `PHASE_00.md`, `PHASE_01.md` only.
- `development/autonomy/reviews/REV-01-*.json`: 15 files: twelve of the major builds (`sim-core-movement`,
  `collision-recovery`, `race-simulation-1` and `-2`, `playable-race-loop`, `follow-camera`, `placeholder-racer-rig`,
  `hud-shell`, `input-latency-tick-rate`, `stress-corridor`, `renderer-repeat`, `performance-baseline`) and three
  `REV-01-status-docs-1`, `-2`, `-3`.
- Font files `{assets,resources,scenes,scripts}/**/*.{ttf,otf,woff,woff2}`: No files found.
- `scripts/{core,movement,race}/*.gd`: 9 files in `core` (`simulation_config`, `input_frame`, `sim_hash`, `random_streams`,
  `skill_action_id`, `race_event`, `match_request`, `canonical_writer`, `canonical_reader`), 10 in `movement`, 11 in `race`.
- `assets/**/*.glb`: `assets/characters/placeholder_racer.glb`.
- `development/autonomy/evidence/01-status-docs/**`: `COMMANDS.md`, `consistency_check.md`, `finish_runs.jsonl`,
  `rendered_finish_runs.jsonl`, `race_run_headless.jsonl`, `new_head.md`, `new_row.md`, `cut_old_head.gd`, `bench/`
  (`stress_status_smoke.json`, `stress_status_smoke.png`, `greybox_status_smoke.json`), `captures/` (12 png files `g01` to `g12`).
- `development/autonomy/evidence/*/rendered_finish_runs.jsonl`: `01-playable-race-loop`, `01-follow-camera`,
  `REV-01-follow-camera`, `01-placeholder-racer-rig`, `REV-01-placeholder-racer-rig`, `01-hud-shell`, `01-status-docs`.

## 3. Listings (`ls`) and text searches of the source tree

```text
ls scripts
app benchmark boot camera capture core debug environment input movement race racers ui
ls tests tools/dev
tests: app architecture benchmark boot camera capture core data debug environment harness hygiene input movement project race racers ui run_all.gd run_all.gd.uid
tools/dev: README.md blender capture export ffmpeg ffprobe godot godot_docs import paths.sh run_build run_tests
ls assets resources scenes
assets: characters environments
resources: benchmark camera maps movement obstacles ui
scenes: app benchmark boot capture characters debug race track_segments ui
```

Also listed (`ls scripts/app scripts/racers scripts/camera scripts/ui scripts/environment scripts/input scripts/boot scripts/debug scripts/capture`):
`scripts/app`: `app_context`, `engine_error_log`, `game_manager`, `race_screen`, `scene_transition_manager`,
`scripted_race_runs`, `simulation_driver`, `user_args`; `scripts/boot`: `boot.gd` only; `scripts/camera`: `damped_spring`,
`follow_camera`, `follow_camera_avoidance`, `follow_camera_config`, `follow_camera_model`, `view_projection`; `scripts/racers`:
`racer_clip_selector`, `racer_stand_in`, `racer_visual`; `scripts/input`: `input_context_state`, `input_settings`,
`race_input_sampler`; `scripts/debug`: `collision_display`, `debug_tools`, `state_readout`; `scripts/ui`: the HUD panels
(`hud_*`, `race_hud`, `flow_view_model`, `ui_*`); `scripts/environment`: `corridor_*`, `course_visuals`, `scenery_*`.
`ls tests/boot tests/debug tests/camera tests/movement tests/input tests/racers tests/ui tests/data tests/app`:
`tests/boot`: `test_boot_scene.gd` only; `tests/debug`: `test_collision_display.gd`, `test_state_readout.gd`;
`tests/camera`: `test_camera_avoidance`, `test_follow_camera_model`, `test_stable_view` and two helpers; `tests/data`:
`test_camera_defaults`, `test_course_data`, `test_movement_defaults`, `test_obstacle_data`, `test_simulation_defaults`;
`tests/movement`: 18 `test_*.gd` files including `test_recovery`, `test_sweep_cases`, `test_no_tunnelling`,
`test_lane_change_hits`, `test_slide_volume`, `test_jump`. `ls Fourward_Development_Pack_V5_3 development/autonomy tests/benchmark`:
the pack files `01_FLOW_AND_MOVEMENT.md` to `13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`, `MASTER_PROMPT.md`, `references/`;
`development/autonomy`: `BLOCKERS.md`, `DECISIONS.md`, `tasks.json`, `QUALITY_ISSUES.json`, `evidence`, `handovers`, `reviews`;
`tests/benchmark` holds `test_bench_races.gd`, `test_bench_budget_phase01.gd`, `test_bench_export.gd` and the latency suites.
Text searches (Grep): `powerstep|active_card|boost` in `scripts/movement`, `scripts/race`, `scripts/app`: no match;
`rebind|remap` in `scripts`: `scripts/input/race_input_sampler.gd` only.

## 4. Text searches of the documents and ledgers

- Rows of `docs/KNOWN_ISSUES.md` that start with `| KI-` and the section headings (Grep `^\| KI-\d+|^## [A-G]\.`, only the match):
  A heading line 138, rows KI-003 to KI-008 at lines 142 to 147 (6); B heading 149, rows 153 to 161: KI-009, 010, 011,
  012, 013, 028, 030, 044, 055 (9); C heading 163, rows 167 to 195 (29: KI-018 to 025, 027, 029, 031, 043, 045, 047 to 054,
  056 to 063); D heading 197, rows KI-039, 041, 046 at lines 211 to 213 (3); E heading 215, rows 221 to 236 (16: KI-001, 002,
  015, 016, 032, 033, 034, 042, 017, 038, 040, 014, 026, 037, 036, 035); F heading 238; G heading 248, rows KI-042 to KI-063
  at lines 258 to 279 (22). Total rows of sections A to E: 6 + 9 + 29 + 3 + 16 = 63. OPEN = C + D = 32.
- `^## ` headings of `docs/KNOWN_ISSUES.md`: 111 Status values; 138 A; 149 B; 163 C; 197 D; 215 E; 238 F; 248 G.
- `\bmeets?\b`: `README.md` line 27 (`No number says that the game meets a performance target`); `docs/GAME_DESIGN.md`: none;
  `docs/DEVELOPMENT_STATUS.md` lines 18, 28, 121, 201 (twice), 202, 300, 316 (each "does not say / no statement that the game
  meets a target") and 279, 316 ("meet the four measured conditions of TD-017 item 6", a renderer candidate, not the game);
  `docs/KNOWN_ISSUES.md` line 100 (negation) and 192 (the renderer candidates). No document says that the game meets a target.
- `ACCEPTED|verdict|PASS` in `docs/DEVELOPMENT_STATUS.md`: only the rows of the matrix that say that no verdict is
  given (lines 16, 110, 116, 155, 313 to 324) and the named review records (lines 24, 119, 191, 198 to 202).
- Verdicts of the review records (Grep `"verdict": "[A-Z_]+"` in `REV-01-*.json`): `PASS` in the twelve records of the major
  builds (`race-simulation-1` at line 14, the others at line 9), including `REV-01-performance-baseline-1.json` and
  `REV-01-renderer-repeat-1.json`; `NEEDS_FIX` in `REV-01-status-docs-1.json`, `-2.json`, `-3.json`.
- `D-025|D-014|2027-01-03|D-016` in `development/autonomy/DECISIONS.md`: `2027-01-03` at lines 12, 21, 26, 33; `D-014` at
  line 21; `D-016` at line 23; `D-025` at line 32.
- `KI-061` in `development/autonomy/tasks.json`: 5 matches (lines 8978, 9073, 9082, 10463, 10468), all text inside task
  results; no `id` of a task and no title contains it (Grep `"id": "[^"]*(harness|instrument|follow-up|bench)[^"]*"` matched
  `00-benchmark-harness` and `REV-00-benchmark-harness` only). Line 9073: "Schedule the proposed follow-up for KI-061 and
  KI-062", a proposal, not a task.
- `Powerstep, perfect dodge/slide` in `Fourward_Development_Pack_V5_3/05_IMPLEMENTATION_PHASES.md`: line 9.
- `^# Entry` in `docs/PERFORMANCE_REPORT.md`: line 13 `# Entry 1 (2026-12-23): Phase 00 baseline ...`, line 675
  `# Entry 2 (2026-12-25): Phase 01 baseline of the stress corridor on the exported release build`.
- `^## 5` in `docs/ARCHITECTURE.md`: line 2343, `## 5. Implementing phase of each module` (the heading of the table of
  the state of each module that the row of STATUS line 332 cites). The other `## ` lines of that file inside code blocks
  are comments of the script listings (a Grep of `^## ` printed them too; they are not headings).
- Headings of `docs/RENDERER_DECISION.md`: `## 15. Addendum of 2026-12-25 ...` (line 645) to `## 22. Capability conditions, decision,
  limits and evidence (Phase 01)` (line 1003); `docs/TECHNICAL_PLAN.md` line 2334: `### TD-043 Renderer repeat of Phase 01: Forward+ on D3D12 stays`.
- `FLOW|Powerstep|boost|rails|cards|\bAI\b` in `docs/GAME_DESIGN.md`: 12 matching lines, each a statement that the item is not built
  (read for this task).

## 5. `compare_results` of the baseline run against the Phase 01 budget (rerun)

`tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json` (exit 0):

```text
BENCH_BUDGET result=res://development/autonomy/evidence/01-performance-baseline/bench/baseline_warm2.json budget=res://resources/benchmark/budget_phase01_stress_corridor.json
budget: Phase 01 stress corridor scene budgets (provisional)
result: label=baseline_warm2 renderer=forward_plus/d3d12 build=release viewport=1920x1080 preset=stress_representative layers=all density=1 quality=high render_scale=1 run_kind=warm frames=12270 hash=9ce9234277b4
metric                                     limit      value  headroom  status
---------------------------------  -------------  ---------  --------  ------
frame_time_ms.p99                      max 4.165      2.562    +1.603      ok
render_counts.draw_calls.mean            max 267        264        +3      ok
render_counts.draw_calls.max             max 285        277        +8      ok
render_counts.primitives.mean         max 116552      60582    +55970      ok
render_counts.primitives.max          max 135392      68500    +66892      ok
render_counts.objects.mean               max 346        343        +3      ok
composition.distinct_materials            max 55         55         0      ok
composition.mesh_surfaces                max 268        268         0      ok
memory.texture_bytes.max           max 310738944  310738944         0      ok
memory.video_bytes.max             max 394166272  394166272         0      ok
composition.lights                         max 1          1         0      ok
composition.shadow_casting_lights          max 1          1         0      ok
composition.particle_emitters             max 10         10         0      ok
composition.particle_count               max 376        376         0      ok
nodes.count.max                          max 482        482         0      ok
colliders.collision_shapes                max 12         12         0      ok
colliders.physics_bodies                   max 4          4         0      ok
BENCH_BUDGET_OK limits=17 breaches=0
```

Reading: 17 limits; six rows with headroom above 0 (lines 1 to 6 of the table) and **eleven rows with headroom 0**
(from `composition.distinct_materials` to `colliders.physics_bodies`). `docs/PERFORMANCE_REPORT.md` entry 2 section 14 item 6
says twelve: a second wrong statement of that entry (KI-063). It is recorded and not edited.

## 6. Coverage index: skeleton, verify, negative control

Tool: `development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd`; keyed sources `sources_RM.txt`, `sources_GD.txt`,
`sources_ST.txt`, `sources_KI.txt`; diff `docs_diff_u0.txt` (made by the command of section 1 after the last edit of the documents).

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd -- --mode=skeleton --diff=res://development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt --sources=res://development/autonomy/evidence/01-status-docs-fix3-2/sources_RM.txt,...sources_GD.txt,...sources_ST.txt,...sources_KI.txt --out=res://development/autonomy/evidence/01-status-docs/consistency_check.md` (exit 0):

```text
SKELETON units=476 rows=310 todo=0 bad_keys=0 diff_stale=0
```

The first verify (before the sources and the rows of sections 1 to 5 were made direct and before this file existed) found
`bad_ref=90 indirect=26`; the second `indirect=1`; both are fixed in the sources and in the check (see the handover).

`tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd -- --mode=verify --diff=res://development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt --out=res://development/autonomy/evidence/01-status-docs-fix3-2/verify_3.txt` (exit 0):

```text
NO_CLAIM_WITH_TOKENS GD:20 [0] no claim: heading   (also GD:28 [1], 43 [2], 63 [3], 103 [4], 137 [5], 167 [6], 198 [7], 205 [8], 225 [9], 237 [10]: section numbers of headings)
NO_CLAIM_WITH_TOKENS ST:72 [01] no claim: heading
UNITS_PER_DOC RM=80 GD=173 ST=158 KI=65 section_1_to_5_rows=85
COVERAGE units=476 rows=310 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=52 dup=0
COVERAGE_OK
```

The 52 `no claim` rows are headings and table headers; the twelve that carry a token are headings whose only number is a
section or phase number.

Negative control: `--mode=control --check=res://development/autonomy/evidence/01-status-docs/consistency_check.md --out=res://development/autonomy/evidence/01-status-docs-fix3-2/check_minus_row.md` printed `CONTROL_WROTE dropped=RM:8`;
verify with `--check=res://development/autonomy/evidence/01-status-docs-fix3-2/check_minus_row.md` exited **1**:

```text
MISSING RM:8
COVERAGE units=476 rows=309 diff_stale=0 missing=1 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=51 dup=0
```

## 7. Final tree: import, tests, boot smoke run, ten finishes, git

`tools/dev/import`: exit 0; the output holds only the `first_scan_filesystem` and `loading_editor_layout` progress lines, no
`ERROR:`, `Parse Error:` or `SCRIPT ERROR:` line.

`tools/dev/run_tests`: exit 0. 86 `TEST_SUITE` lines, every one `failed=0 skipped=0`; the three `ERROR:` blocks are the probes that tests
provoke (`tests/app/test_scripted_race_runs.gd:190` and `:198`, `tests/racers/test_racer_visual.gd:141`). Last lines:

```text
TESTS_DURATION run_msec=56821 since_engine_start_msec=57007
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

`tools/dev/godot --headless -- --smoke-frames=120`: exit 0:

```text
BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

`tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-status-docs-fix3-2/finish_runs.jsonl`: exit 0; ten `FINISH_RUN` lines
(`clean_01` to `clean_10`, each `finish_tick` 3794, `finish_fraction` 0.537312303970785, `hashes_equal` true, `problems` [], `clean` true; the file
`finish_runs.jsonl` of this folder holds them) and

```text
FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/01-status-docs-fix3-2/finish_runs.jsonl
```

`git rev-parse HEAD`: `71e8c7abd1774bf6cae173e49b3e67bd7e92c057`. `git status --short`: modified `README.md`,
`development/autonomy/{HANDOVER.md,QUALITY_ISSUES.json,RUN_LOG.jsonl,tasks.json}`, `docs/DEVELOPMENT_ROADMAP.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`; untracked `docs/GAME_DESIGN.md`, the evidence folders, handovers and review
records of the `01-status-docs` lineage. `git diff --stat`: 8 files changed, 2154 insertions, 237 deletions (the ledgers and the
documents of the whole lineage since the last commit; this repair edited only the evidence files of its scope and the sources
and the check named in its task).

