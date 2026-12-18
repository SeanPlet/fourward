# PLAN-00: proposed task definitions (to be returned as `proposed_tasks`)

Narrative, rationale and fixed conventions: `docs/plans/PHASE_00.md` (sections 4 and 7). This file holds the exact
fields. `EV/<x>` below means `development/autonomy/evidence/00-<id_suffix>/<x>` (write the full path in the output).
Add `docs/plans/PHASE_00.md` to every task's `spec_refs`. `P/` = `Fourward_Development_Pack_V5_3/`.
Every description must be self-contained: restate the verified facts it needs (plan section 2), the rules
"one wrapper command per Bash call", "never launch an exported binary", "evidence paths must exist", and tell the
worker to add its row to the "Phase 00 task log" table in `docs/DEVELOPMENT_STATUS.md`.
All tasks: `visual: false`. Prereq chain is linear in the order below.

## 1. repo-audit — class F0, major false, prereqs []
Title: Audit the repository, toolchain, licensing and version control
Scope: `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`, `docs/DEVELOPMENT_STATUS.md`,
`development/.gdignore`, `docs/.gdignore`
Spec refs: P/MASTER_PROMPT.md, P/05, P/09, P/11, P/12
Steps: FIRST write empty `development/.gdignore` and `docs/.gdignore`; then write `EV/engine_audit.gd` (SceneTree
script) and run it headless to produce `EV/engine_audit.json`: version info, ClassDB checks (ENetMultiplayerPeer,
SceneMultiplayer, WebSocketMultiplayerPeer, CSharpScript, Steam), `Engine.has_singleton("Steam")`, default InputMap
actions, the ten project settings, `Engine.get_license_info()` keys and `get_copyright_info()` component names.
Acceptance:
1. `docs/REPOSITORY_AUDIT.md` covers, each with the command or file that evidences it: toolchain versions (or
   "inherited from Phase 00-A, not re-verified"); engine capabilities (renderers/drivers, physics, multiplayer
   classes, scripting languages, Steam binding absent); inventory of every tracked file outside the design pack,
   `tools/` and `development/` with purpose and blob id; `project.godot` settings table; input map (default `ui_*`
   only); version control (refs, ignore/attribute rules, LFS not configured, 25 MB cap, public remote) with
   implications and owner-only recommendations; mapping of current state to the 05 phase gates; risk register.
2. Preservation baseline: `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
   is empty and logged; the audit names `d8ccdcf` as the baseline.
3. `docs/ASSET_LICENSES.md` lists every asset and third-party component in or used by the repository (icon,
   design-pack references, engine and bundled components from the engine's own licence data, dev tools) with origin,
   licence, ships yes/no, verification status; anything not verifiable offline is marked unverified.
4. Every engine fact in the docs matches `engine_audit.json`, produced by a script run on the pinned binary.
5. `development/.gdignore` and `docs/.gdignore` exist; after `tools/dev/import`,
   `git status --short --untracked-files=all` shows no `*.import`/`*.uid` under `development/` or `docs/` (logged).
6. `docs/KNOWN_ISSUES.md` lists the external/blocked/unverified items known at audit time, each with what unblocks it.
7. `docs/DEVELOPMENT_STATUS.md`: stale statements corrected (armed per D-019), task-log table started.
8. No original project file modified; `tools/dev/import` exits 0 without `Parse Error:`/`SCRIPT ERROR:`.
Evidence: `EV/COMMANDS.md`, `EV/engine_audit.json`

## 2. visual-reference-map — class F2, major false, prereqs [repo-audit]
Title: Map the approved references to screens and write the art asset plan
Scope: `docs/VISUAL_REFERENCE_MAP.md`, `docs/ART_ASSET_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`
Spec refs: P/MASTER_PROMPT.md, P/08, P/09, P/13, P/REFERENCES.md, P/03, P/07
The 24 PNGs: `P/references/01..07_*.png` (7), `P/references/approved_pitch/page-01..12.png` (12),
`13_streetwear_game_flow.png`, `14_paddock.png`, `15_athlete_selection.png`, `16_start_grid.png`, `17_live_race.png`.
Acceptance:
1. `docs/VISUAL_REFERENCE_MAP.md` has one entry per PNG: status per REFERENCES.md, what it shows, the 08 §4 screens
   it governs, owning phase, and the in-engine captures that phase must produce (1920×1080, 1280×720, ultrawide check).
2. Every row of the 08 §4 table (13) and every area of the 13 §3 matrix (5) maps to at least one reference and
   capture requirement; capture-setup conventions (fixed camera, seed, naming, storage) are defined.
3. Illustrative elements that must not be implemented literally (LAP labels, example values) are listed with the
   overriding spec clause.
4. `docs/ART_ASSET_PLAN.md` covers each asset category (athletes and boots, animations, environment tiers A/B/C per
   district, hazards/trains, props/sponsors, UI theme/fonts/icons, module card art, VFX, audio/music/commentary) with
   09 tier, production approach using installed tools only, owning phase, provenance rule; assets that cannot be
   produced within the mission's permissions are marked blocked/external.
5. It contains a "stress-scene composition estimate" from named pitch pages (facade modules per side, crowd tiers,
   banners/gantries, trains, skyline layers from the rear camera), labelled as estimates from concept art.
6. `EV/images_inspected.md` lists all 24 images actually opened, each with at least one factual observation.
7. Pack unmodified (`git status --short -- Fourward_Development_Pack_V5_3` empty, logged); no change of art
   direction, scope or acceptance criteria is proposed.
Evidence: `EV/COMMANDS.md`, `EV/images_inspected.md`

## 3. technical-plan — class F0, major true, prereqs [visual-reference-map]
Title: Write the technical plan, architecture overview and roadmap
Scope: `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/DEVELOPMENT_STATUS.md`
Spec refs: P/MASTER_PROMPT.md and P/01, 02, 03, 04, 05, 06, 07, 08, 09, 11, 12, 13 (never 10)
Acceptance:
1. `docs/TECHNICAL_PLAN.md` has an assumptions register (`A-nnn`, each verified-with-evidence or unverified), a
   decision register (`TD-nnn`: context, decision, alternatives, consequences, status, evidence/spec link), the
   technical approach for phases 00–10 mapped to the 05 gates, test strategy, risk register, external prerequisites.
2. Decisions cover at least: simulation/presentation separation; fixed-tick deterministic simulation and seeded
   randomness; authoritative movement/collision approach and the role of Jolt; track-local coordinates;
   host-authoritative networking seam with a transport interface (ENet development transport; Steam adapter status);
   tunables as Resources; autoload policy; UI theme approach; performance architecture per 09; typed-GDScript
   enforcement (incl. any project warning settings, to be applied by 00-executable-baseline); test architecture;
   renderer = keep existing Forward+/D3D12 pending 00-renderer-selection.
3. `docs/ARCHITECTURE.md` defines directory layout, module boundaries (covering MASTER §15), layer dependency rules,
   proposed typed interfaces for tick-indexed input/state/events (labelled proposed, implemented Phase 01+), and the
   phase that implements each module; nothing unimplemented is described as implemented.
4. `docs/DEVELOPMENT_ROADMAP.md` lists phases 00–10 with deliverables and gates, maps every MASTER §16 living
   document to an owning phase, lists external prerequisites, and contains no future-backlog item as planned work.
5. Every engine class/method/setting named is checked against `.godot/engine_docs` or command output;
   `EV/api_checks.md` lists each check. Steam APIs are not described beyond "binding absent".
6. The fixed paths and definitions of `docs/plans/PHASE_00.md` section 7 are reflected.
7. Only docs changed; checks pass.
Evidence: `EV/COMMANDS.md`, `EV/api_checks.md`

## 4. executable-baseline — class F0, major true, prereqs [technical-plan]
Title: Create the test entry point and a minimal runnable main scene
Scope: `tests/**`, `scenes/boot/**`, `scripts/boot/**`, `project.godot`, `docs/TESTING_GUIDE.md`,
`docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`
Spec refs: P/MASTER_PROMPT.md, P/05, P/11, P/13
Notes: harness must not use `assert()` for failures; failing fixture only behind `-- --self-test-fail`; boot scene
reads user args `--smoke-frames=<n>` and `--capture=<path>`, prints `BOOT_OK`; verify autoload availability under
`-s` is documented as an open point; headless loop is ~6.9 ms/iteration.
Acceptance:
1. `tools/dev/run_tests` exits 0, prints a summary line with suite/test/failure counts, runs the harness
   self-tests, boot-scene test and project-preservation tests, with no `SCRIPT ERROR:`/`Parse Error:` (`EV/run_tests.log`).
2. `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` exits non-zero and names the failing
   fixture (`EV/self_test_fail.log`); a suite that fails to load counts as a failure.
3. Runner supports async tests, per-test timeout and `--filter=`; the default run takes under 60 s (logged).
4. `project.godot` gains `application/run/main_scene="res://scenes/boot/boot.tscn"` and only settings recorded as
   `TD-nnn`; `git diff d8ccdcf -- project.godot` shows additions only (logged).
5. `tools/dev/godot --headless -- --smoke-frames=120` exits 0, prints `BOOT_OK`, no `ERROR:`, `SCRIPT ERROR:` or
   `Parse Error:` lines (`EV/boot_headless.log`).
6. `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png`
   exits 0 without error lines; the PNG is 1920×1080 and shows the boot screen (opened by the worker;
   `EV/boot_rendered.log`). `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` also exits 0.
7. `tests/project/` asserts the ten original settings and the sha256 of `icon.svg` and `new_script.gd`.
8. `docs/TESTING_GUIDE.md` documents the commands actually run, how to add a suite, and the determinism, headless,
   time-budget and output-marker rules.
9. The boot scene is an engineering placeholder: no gameplay, not production UI, labelled as such in docs.
Evidence: `EV/COMMANDS.md`, `EV/run_tests.log`, `EV/self_test_fail.log`, `EV/boot_headless.log`,
`EV/boot_rendered.log`, `EV/boot_1080p.png`

## 5. benchmark-harness — class F2, major true, prereqs [executable-baseline]
Title: Build the benchmark harness and layered greybox stress corridor
Scope: `scripts/benchmark/**`, `scenes/benchmark/**`, `resources/benchmark/**`, `tests/benchmark/**`,
`docs/BENCHMARKING.md`, `docs/DEVELOPMENT_STATUS.md`
Spec refs: P/MASTER_PROMPT.md, P/09, P/05, P/01 (speeds), P/13
User args after `--`: `--preset=`, `--layers=<csv>`, `--density=<float>`, `--seed=`, `--warmup=`, `--duration=`,
`--label=`, `--out=<path>.json`, `--capture=<path>.png`. Densities start from the estimate in docs/ART_ASSET_PLAN.md.
Acceptance:
1. `res://scenes/benchmark/benchmark.tscn` runs a seeded fly-through of a procedurally built greybox corridor with
   the 09 layers: 5-lane track with collision (A), facade shells and spectator stand with instanced crowd (B),
   layered skyline cards (C), one moving train, four placeholder racers in athlete colours, capped particle FX;
   camera per MASTER §6 at the 18 m/s cap; each layer toggles and density scales from the command line.
2. `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --duration=20 --label=smoke --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.png`
   exits 0; the JSON records viewport 1920×1080, VSync off, max_fps 0 and non-null frame-time mean/median/p95/p99/max,
   1% low FPS, hitches >33/>50 ms, render CPU ms, render GPU ms, physics time, draw calls, primitives, node count,
   collider counts, static memory, video/texture/buffer memory, pipeline compilations, plus system, display, renderer
   and quality records; network rates present as explicit not-applicable. The PNG shows every layer (opened).
3. A `--layers=track` run (`bench/smoke_track_only.json`) reports fewer draw calls and primitives than the full run.
4. Same seed and preset give the same composition hash and identical node/instance/collider counts
   (`bench/smoke_representative_repeat.json`); a different seed changes the hash (unit test).
5. Statistics are unit-tested against hand-computed fixtures using the plan's definitions (section 7.4); determinism,
   layer-toggle and JSON-schema tests pass headless under `tests/run_all.gd`; `tools/dev/run_tests` stays under 120 s.
6. Under `--headless`, or when the window cannot draw, rendering metrics are never reported as valid (tested).
7. A comparison tool reads two result files, or a result and a machine-readable budget file, prints a delta table
   and exits non-zero on a budget breach (unit-tested).
8. `docs/BENCHMARKING.md` gives the repeatable procedure: metric-to-API mapping checked against `.godot/engine_docs`,
   formulas, canonical scenarios and exact commands (cold with `--clear-shader-cache`, warm repeats, renderer
   overrides, resolution policy), aggregation rule, storage convention, exported-build procedure and status,
   profiling tools available unattended and those that are not, and how 09's five steps map to phases.
9. Greybox only: no production art/UI, no gameplay systems, `project.godot` untouched.
Evidence: `EV/COMMANDS.md`, `EV/bench/smoke_representative.json`, `EV/bench/smoke_representative.png`,
`EV/bench/smoke_representative_repeat.json`, `EV/bench/smoke_track_only.json`, `EV/run_tests.log`

## 6. renderer-selection — class F2, major true, prereqs [benchmark-harness]
Title: Compare renderers on the stress corridor and record the renderer decision
Scope: `docs/RENDERER_DECISION.md`, `docs/TECHNICAL_PLAN.md`, `docs/BENCHMARKING.md`, `docs/DEVELOPMENT_STATUS.md`,
`project.godot`, `tests/project/**`, `scripts/benchmark/**`, `scenes/benchmark/**`, `resources/benchmark/**`,
`tests/benchmark/**`
Spec refs: P/MASTER_PROMPT.md, P/09, P/08, P/05, P/13
Candidates and command forms: plan section 2.4 table.
Acceptance:
1. For each of the four candidates and two stress levels (`representative` and one heavier density): one cold run
   (`--clear-shader-cache`) and at least three warm runs at viewport 1920×1080, VSync off, uncapped;
   `EV/bench/INDEX.md` lists every run file with candidate, preset, cold/warm and headline numbers; failed or outlier
   runs are kept and labelled.
2. Each candidate has a capture of the same scenario moment under `EV/captures/`, inspected for visual differences.
3. `docs/RENDERER_DECISION.md` has: candidates and exact commands; a table of warm-run medians with min–max spread
   (frame-time mean, p95, p99, 1% low FPS, render CPU ms, render GPU ms, draw calls, video memory); cold-run
   observations; a capability comparison against the approved look and 09 (anti-aliasing, shadows, glow control,
   MultiMesh, visibility ranges/LOD, occlusion culling, lightmaps, stylised shading) with each claim marked verified
   (evidence cited) or unverified; the capture-wrapper D3D12 constraint; decision, justification, consequences,
   revisit triggers.
4. The decision obeys 09: Forward+/D3D12 is kept unless measurements show a reproducible, material advantage for a
   candidate that also meets the visual requirements. If `project.godot` changes, a `TD-nnn` records it and
   `tests/project/` is updated; otherwise `git diff HEAD -- project.godot` is empty (logged).
5. Table values can be re-derived from the JSON files.
6. `docs/TECHNICAL_PLAN.md` renderer decision updated with a link; checks pass.
Evidence: `EV/COMMANDS.md`, `EV/bench/INDEX.md`, `EV/captures/*.png`

## 7. performance-baseline — class F2, major true, prereqs [renderer-selection]
Title: Measure the Phase 00 baseline and write performance budgets and the first report
Scope: `docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`, `docs/BENCHMARKING.md`, `docs/KNOWN_ISSUES.md`,
`docs/DEVELOPMENT_STATUS.md`, `export_presets.cfg`, `builds/**`, `scripts/benchmark/**`, `scenes/benchmark/**`,
`resources/benchmark/**`, `tests/benchmark/**`
Spec refs: P/MASTER_PROMPT.md, P/09, P/05, P/13
Export attempt: write `builds/.gdignore`, a Windows Desktop preset, then
`tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe`.
Acceptance:
1. `docs/PERFORMANCE_BUDGETS.md` states the 09 targets unmodified (reference 1080p: 120 FPS / 8.33 ms, 1% low
   ≥ 90 FPS; lower-spec: 60 FPS / 16.67 ms, 1% low ≥ 50 FPS, marked unverified/external), the exact reference-PC
   record (CPU, GPU, RAM, OS build, GPU driver, Godot version and build type, renderer/driver, resolution, quality
   profile, display refresh/cap, test method) matching the JSON records, the metric definitions, and the rule that
   budgets are never relaxed to pass a gate.
2. Every scene-specific budget (draw calls, primitives, materials, texture/video memory, lights and shadows,
   particles, active nodes, colliders) cites the measurement files of a density sweep, states the reserved headroom
   for four athletes, UI, audio and card effects as an assumption, and is labelled provisional with the condition
   under which Phase 01's representative corridor confirms or refines it; a machine-readable budget file exists and
   the comparison tool was run against it (logged).
3. `docs/PERFORMANCE_REPORT.md` has a first dated entry tied to a commit hash: hardware/config, method reference,
   cold and warm separately, layer-by-layer comparison, density sweep, high/medium/low quality profiles, 720p/1080p
   and a labelled four-times-pixel proxy, CPU-versus-GPU bottleneck identification, comparison against each budget,
   open issues, and an explicit unverified/blocked list (exported build, lower-spec hardware, network rates, full
   race/championship, platform profilers).
4. All numbers trace to JSON files listed in `EV/bench/INDEX.md` (at least three warm runs per reported
   configuration, medians with spread, all raw runs kept).
5. Exported-build status is real: the export command was run and its output is in `EV/export_attempt.log`; the
   report gives measured exported-build results or BLOCKED with the exact missing prerequisite. No exported binary
   is launched other than through an approved wrapper.
6. No statement claims the game meets its targets; conclusions are limited to the greybox stress scene on the
   reference PC with the editor binary (build type recorded).
7. `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md` updated; checks pass.
Evidence: `EV/COMMANDS.md`, `EV/bench/INDEX.md`, `EV/export_attempt.log`

## 8. status-docs — class F0, major false, prereqs [performance-baseline]
Title: Finalise Phase 00 status, known issues and README for the gate
Scope: `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`
Spec refs: P/MASTER_PROMPT.md, P/05, P/09, P/13
Acceptance:
1. `docs/DEVELOPMENT_STATUS.md` is in gate-ready state: what exists, exact commands and real results for import,
   tests, boot runs and the benchmark baseline, links to captures and reports, known issues, external dependencies,
   next steps, and a matrix mapping each GATE-00 criterion to evidence paths; every claim is backed by a command
   re-run in this task or a named evidence file; unverified items are labelled.
2. Final verification logged: `tools/dev/import`, `tools/dev/run_tests`, headless and rendered boot runs,
   `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`,
   `git status --short`.
3. `docs/KNOWN_ISSUES.md` consolidated: description, impact, status (BLOCKED/UNVERIFIED/OPEN), what unblocks it,
   owning phase.
4. `README.md` documents import, run, test and benchmark with the exact wrapper commands and links the living docs.
5. `EV/consistency_check.md` logs a cross-document check (versions, hardware, renderer decision, paths, task ids);
   contradictions in documents outside this task's scope are listed as issues, not edited.
6. No future-backlog scope, extra maps or modes appear in any Phase 00 document (search logged).
Evidence: `EV/COMMANDS.md`, `EV/consistency_check.md`
