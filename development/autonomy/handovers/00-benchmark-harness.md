# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

## Session 6 progress (2026-12-22) - read this first
- Start of session: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0 (`TESTS_SUMMARY suites=13 tests=138
  failed=0`, `run_msec=2225`). No file under `scripts/`, `scenes/`, `resources/`, `tests/` was touched.
- DONE: `docs/BENCHMARKING.md` (sections 1 to 14, every item of the task text). Its claim
  `tools/dev/run_tests -- --filter=tests/benchmark` was run: exit 0, `suites=5 tests=68 failed=0`.
- Still to do, in this order: `TD-025` (append after TD-024, before `## 3.`); the status row; `api_checks.md`
  rows for APIs that the new document names and the file lacks; `run_tests.log`; second run of
  `evidence_check.gd`; `COMMANDS.md` sections 17 and 18 (remove the marker and the "Not written yet" paragraph,
  remove the paragraph "Short names in the commands ..."); final handover; structured output with
  `delete_files` (three scratch files).

## Session 5 progress (2026-12-22)
Done in session 5 (no code change; `tools/dev/import` exit 0 and `tools/dev/run_tests` exit 0 with 138 tests
at the start):
- Steps 1 to 4 of "Still to do" below are DONE and logged in `COMMANDS.md` sections 14.3, 14.4, 15.1 to 15.6,
  16.1 to 16.3: refused arguments (exit 1), comparison tool (two results exit 0; budget ok exit 0; strict demo
  budget exit 1; headless against budget exit 1; valid against headless exit 2), a third warm run
  `bench/smoke_representative_repeat_2.json`, index tool (`bench/INDEX.md` is current: 10 files, 9 valid,
  1 invalid, 5 warm configurations, the acceptance configuration with 3 warm runs).
- `demo_strict_budget.json` exists. All five PNGs of `bench/` were opened and are described in section 16.3.
- `COMMANDS.md` still ends with the marker `<!-- LOG-CONTINUES -->`; sections 17 and 18 are missing.

**State at the end of session 5 (stopped by the supervisor at 75 % context, status partial):**
- DONE and final: `api_checks.md` (every API of the harness searched in `.godot/engine_docs/doc/classes/*.xml`;
  the engine flags from the `--help` log of task `00-technical-plan`, lines 267 to 277 of its `COMMANDS.md`).
  Add a row only if `docs/BENCHMARKING.md` names an engine API that it lacks.
- NOT done: `docs/BENCHMARKING.md`, `TD-025`, the status row, `run_tests.log`, `COMMANDS.md` sections 17 and 18
  (the file still ends with the marker line), the second run of `evidence_check.gd`.
- No file under `scripts/`, `scenes/`, `resources/`, `tests/` was touched in session 5.

**Facts checked in session 5 for `docs/BENCHMARKING.md` (so that the code need not be read again):**
- Outline to write: 1 purpose; 2 arguments; 3 formulas (3.1 phases of a run, 3.2 statistics, 3.3
  metric-to-API table, 3.4 validity); 4 result file; 5 procedure (conditions, the four canonical commands of
  the task text word for word, cold runs, warm repeats, aggregation rule, storage); 6 quality profiles (6.1
  values, 6.2 what a renderer lacks); 7 corridor; 8 tests; 9 tools and budget file; 10 profiling; 11 limits;
  12 exported builds; 13 the five steps of 09 mapped to phases; 14 files.
- Arguments (`bench_args.gd`): density 0 to 64; render scale 0.25 to 2.0; warm-up 0 to 3600 s; duration above
  0 to 3600 s; label 1 to 64 characters of `[A-Za-z0-9._-]`; preset name of `[a-z0-9_]` whose file
  `res://resources/benchmark/preset_<name>.tres` exists; default seed 20261222; refused: unknown, positional,
  nameless or repeated argument, unknown or repeated layer, `--raw-samples` with a value, a path with `..` or
  the wrong ending.
- Exit: 0 with one `BENCH_RESULT` line (also for a run that is no rendering measurement: `valid=false
  reason="..."`, numbers `-`); 1 with one `BENCH_ERROR` line (wrong argument; preset or profile not a valid
  resource; capture not saved in a rendered run; JSON not written).
- Validity reasons (`BenchRecorder.invalid_reasons`): headless display server; no frame measured; the window
  could not draw in k of N measured frames; the engine drew no frame in the interval; no draw call recorded.
  Viewport size, focus and renderer are recorded, not judged (TD-017 item 3 judges them).
- Sampling: frame time and render CPU/GPU every measured frame; monitors every 0.25 s plus once at the end (81
  snapshots in 20 s); pipeline counts at scene ready, measure start and measure end. A result is about 9 KB;
  with `--raw-samples` 51 KB for 1525 frames. `BenchResult.REQUIRED` has 123 paths.
- Histogram bounds (ms, inclusive): 0.5, 1, 2, 4, 6, 8.333, 11.111, 16.667, 25, 33, 50, 100, then the rest.
- Profiles (`quality_*.tres`), high / medium / low: `msaa_3d` 2 (4x) / 1 (2x) / 0; `screen_space_aa` 0 / 0 /
  1 (FXAA); `use_taa` false in all; `use_debanding` true / true / false; `ssao_enabled` true / false / false;
  `ssil_enabled`, `sdfgi_enabled`, `volumetric_fog_enabled` false in all; `glow_enabled` true / true / false;
  shadow on in all; `shadow_mode` 2 (4 splits) / 1 (2 splits) / 0 (orthogonal); `shadow_max_distance` 150 /
  100 / 60; `shadow_atlas_size` 4096 / 2048 / 1024; `shadow_filter_quality` 3 / 2 / 0.
- Corridor: per block of 160 m the track has 27 instances (apron, slab, 6 lane lines, 16 barrier segments of
  20 m, obstacle, ramp, token) and 19 box colliders on one `StaticBody3D`; default totals per layer: track 216,
  facades 832, crowd 248, skyline 96, train 7, racers 4, fx 9; 1004 mesh surfaces, 7 distinct meshes. Train: 3
  cars of 18 m at x = 8.4 m, 12 m/s against the travel direction, from 240 m ahead to 120 m behind, period
  12 s. Racers: lanes 2, 0, 3, 4 at 0, 7, 14, 24 m ahead with a sway. Effects: 4 x (48 + 24) + 64 = 352
  particles, cap 512. Skyline towers are unshaded boxes 10 m deep. Fog density 0.0015. Crowd chunks of 20 m.
- Wrappers (read in session 5): `tools/dev/export <release|debug> "<preset>" <name>` needs
  `export_presets.cfg` in the project root; `tools/dev/run_build builds/<name>/<name>.exe [args]` starts the
  program from the repository root and refuses `..`, a backslash and `:` in the target.
- `--gpu-profile` pass names on Forward+ (`gpu_profile_excerpt.log`): Render Depth Pre-Pass, Resolve Depth
  Pre-Pass (MSAA), Setup Shadows, Render Directional/SpotLight Shadows, Prepare Depth for SSAO/SSIL, Process
  SSAO, Render Opaque Pass, Render 3D Transparent Pass, Resolve Color, Tonemap, Glow, Update GPUParticles.
- Tests of `tests/benchmark/`: 68 in five suites (stats 13, args 10, corridor 17, result 16, tools 12).
- The three warm runs of the acceptance configuration (`bench/INDEX.md`): p99 1.955 (1.88 to 1.993) ms, mean
  1.3927 ms, 1% low 436.27 FPS, draw calls 308 (307 to 308), primitives 58867 (58866 to 58873). Time to scene
  ready 868 ms warm against 2957 ms with `--clear-shader-cache`.
- 09 steps to phases: 1 greybox corridor and cold/warm protocol = Phase 00 (this harness), representative
  corridor = Phase 01, polished corridor = Phase 08, exported build first by `00-performance-baseline`; 2 layer,
  quality and resolution comparison = `00-performance-baseline` (and `00-renderer-selection`), repeated each
  phase; 3 full race and championship = phases 01, 05, 06, 07, 08, 10 (nothing in Phase 00: no gameplay); 4
  report and budgets = `00-performance-baseline`, then every gate with the comparison tool; 5 final visual
  gate = phases 08, 09, 10.

**Detail of the 65 % checkpoint (still true unless the block above says otherwise):**
- `evidence_check.gd` EXISTS in the evidence folder (typed `SceneTree` script; run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-benchmark-harness/evidence_check.gd`).
  First run: 117 checks, 5 failures, all expected or since repaired: `api_checks.md`, `run_tests.log` and
  `docs/BENCHMARKING.md` did not exist yet (3 failures), and the script found its own constant `TEST_PATHS`
  (2 failures; repaired by writing the strings as `"D" + ":/private"`, NOT re-run yet). Everything else was
  `ok`: all five PNGs are 1920x1080; the smoke JSON has its 123 required values, root viewport 1920x1080, VSync
  `disabled`, `max_fps` 0, valid true; both repeats have the same hash and identical composition records;
  track-only has fewer draw calls (61 against 308 mean, 66 against 324 max) and primitives (2432 against 58873
  mean, 2664 against 64856 max); headless is invalid with a reason; all ten result files are complete; the
  statistics recomputed from the raw samples of `args_raw_samples.json` match; `INDEX.md` lists all ten files
  and shows no number of the headless one; no result file holds `user://` or a backslash.
  It must be run again LAST (after the documents exist) and its real output goes into `COMMANDS.md`
  section 17. It scans `docs/BENCHMARKING.md`, the evidence folder, the handover and the sources for a drive
  path, a user folder, an e-mail address or an environment variable: do not write such things into them (no
  example of an absolute path with a drive letter in the documents).
- `git diff HEAD -- project.godot` was run in session 5: it printed nothing (exit 0). Log it in section 18.
- `git status --short --untracked-files=all` shows only this task's files beside the supervisor's ledgers.

**Next action (in this order):**
1. Write `docs/BENCHMARKING.md` (sections 1 to 14, numbering fixed below under "Still to do" step 7; section
   11 = limits of the corridor and of the instrument, and it must state: means of draw calls and primitives
   vary slightly between repeats because the snapshot instants depend on the frame times; GPU particles are
   simulated with the frame times of the run, so particles differ between captures of the same scenario time;
   Compatibility reads 0 for the pipeline monitors and looks lighter; `PHYSICS_3D_ACTIVE_OBJECTS` reads 0).
2. Append `TD-025` after TD-024 in `docs/TECHNICAL_PLAN.md` (before `## 3.`), append only.
3. Add the row to the "Phase 00 task log" table of `docs/DEVELOPMENT_STATUS.md` (after the row of
   `00-executable-baseline`).
4. (DONE in session 5) `api_checks.md` is written; only add a row for an engine API that a new document names
   and the file lacks.
5. `tools/dev/import`, `tools/dev/run_tests`; Write the complete test output to `run_tests.log`.
6. Run `evidence_check.gd` again (expect `EVIDENCE_CHECK_OK`), write sections 17 and 18 of `COMMANDS.md`
   (replace the paragraph "**Not written yet (next session):** ..." that stands directly above the marker),
   remove the marker line and the paragraph "Short names in the commands of this file ..." near its top, and
   correct its overview table (section 16 now also holds the third warm run and the opened captures).
7. Final handover; structured output with `delete_files`: `scratch_zoom_centre.png`, `scratch_look.png`,
   `scratch_headless.json` (all in the evidence folder; they are still on disk).

## State at the end of session 4 (2026-12-22; stopped by the supervisor at 75 % context, status partial)
**Code, data and tests are finished and consistent.** Last checks, made after the last code change:
`tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0`,
`run_msec=2176`, no `SCRIPT ERROR:`/`Parse Error:`. Nothing was edited in `scripts/`, `resources/`, `scenes/` or
`tests/` after that run.

What session 4 changed in the code (all tested, details in `COMMANDS.md` sections 5 to 7):
- **Warm-up clock** (`benchmark.gd`, `bench_recorder.gd`): phases `START -> FIRST_FRAME -> WARMUP -> MEASURE ->
  CAPTURE -> DONE`. The first frame is start-up (`BenchRecorder.note_first_frame`, `startup.first_frame_ms`);
  the warm-up **and the scenario clock** begin when it is over, so a long first frame no longer shortens the
  warm-up. `--warmup=0` starts measuring right after the first frame. `startup.worst_warmup_frame_ms` no
  longer includes the first frame.
- **Quality record per renderer** (`bench_quality_profile.gd`): `NOT_AVAILABLE` (from the probe
  `quality_probe.gd` in the evidence folder), `not_available_on(method)`, `apply(viewport, environment, sun,
  rendering_method = "")` leaves a setting off that the rendering method lacks and names it in
  `context.quality.not_available` (new REQUIRED path in `bench_result.gd`). Mobile lacks `use_taa,
  ssao_enabled, ssil_enabled, sdfgi_enabled, volumetric_fog_enabled`; Compatibility lacks `screen_space_aa,
  use_taa, ssil_enabled, sdfgi_enabled, volumetric_fog_enabled`; Forward+ lacks none. Descriptions of
  `quality_high.tres` and `quality_low.tres` corrected.
- **Headline of an invalid run** (`bench_result.gd`): `BENCH_RESULT valid=false reason="..." ...`, every number
  printed as `-`.

**Evidence that is current and final** (all made after the fixes unless noted):
- `bench/smoke_representative.json` + `.png` (opened: 1920x1080, all seven layers; described in `COMMANDS.md`
  section 8), `bench/smoke_representative_repeat.json`, `bench/smoke_track_only.json`,
  `bench/headless_invalid.json`, `bench/start_mobile_d3d12.json` + `.png`,
  `bench/start_forward_plus_vulkan.json` + `.png`, `bench/start_compatibility_opengl.json` + `.png`,
  `bench/args_heavy_cold.json` + `.png`, `bench/args_raw_samples.json` (the four `start_*`/`args_*` PNGs were
  written but NOT opened).
- `gpu_profile_excerpt.log` (final), `quality_probe.gd` (final).
- `COMMANDS.md`: sections 1 to 14.2 are written with real outputs. Its overview table at the top promises the
  sections 14 (refused argument), 15 (comparison tool), 16 (index tool), 17 (`evidence_check.gd`) and 18
  (`project.godot` unchanged; closing import and tests): **they are not written yet**. The file ends with a
  "Not run yet" note and the marker line `<!-- LOG-CONTINUES -->`: append new sections by replacing that
  marker with the Edit tool, and remove the note and the marker at the end. Also delete the clumsy paragraph
  "Short names in the commands of this file ..." near the top.

**Stale / missing (as session 4 left it; session 5 has since regenerated `bench/INDEX.md` and written
`api_checks.md` and `demo_strict_budget.json`):**
- Still missing after session 5: `run_tests.log`, `docs/BENCHMARKING.md`, `TD-025` in
  `docs/TECHNICAL_PLAN.md`, the row in `docs/DEVELOPMENT_STATUS.md`.
- Scratch files of session 3 still on disk (asked for deletion through `delete_files` again):
  `scratch_zoom_centre.png`, `scratch_look.png`, `scratch_headless.json` in the evidence folder. If Glob still
  finds them, list them in `delete_files` once more.

## Still to do (in this order)
**Session 5 finished steps 1 to 4, wrote the script of step 5 and ran step 6; of step 7 only `api_checks.md`
is done. The list is kept for its detail (step 7 describes the three documents); the order to follow now is
"Next action" in the session 5 block at the top.**
`<E>` is `res://development/autonomy/evidence/00-benchmark-harness`, `<S>` is
`res://scenes/benchmark/benchmark.tscn`. Write each command with its real output and exit status into
`COMMANDS.md` as soon as it has run.
1. `tools/dev/import`, `tools/dev/run_tests` (confirm the state: 138 tests, exit 0).
2. Refused argument: `tools/dev/godot --headless <S> -- --bogus` (expect one line
   `BENCH_ERROR unknown argument: --bogus` and a non-zero exit status) -> `COMMANDS.md` section 14.3.
3. Comparison tool (section 15):
   - `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd --
     --a=<E>/bench/smoke_representative.json --b=<E>/bench/smoke_track_only.json` (delta table, exit 0);
   - `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd --
     --result=<E>/bench/smoke_representative.json
     --budget=res://resources/benchmark/budget_09_reference_targets.json` (exit 0);
   - Write `<E>/demo_strict_budget.json`: `{"schema": "fourward.benchmark.budget/1", "name": "demo: strict
     limits that the smoke run must breach", "provisional": true, "source": "evidence of task
     00-benchmark-harness; not a project budget", "limits": [{"metric": "frame_time_ms.p99", "max": 0.5},
     {"metric": "render_counts.draw_calls.max", "max": 100}, {"metric": "frame_time_ms.one_percent_low_fps",
     "min": 100000}]}` and run the tool with `--result=<E>/bench/smoke_representative.json
     --budget=<E>/demo_strict_budget.json` (expect `BENCH_BUDGET_BREACH`, exit status 1);
   - optionally the headless result against a budget (every limit `NOT MEASURED`, exit 1).
4. Index tool (section 16): `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd --
   --dir=<E>/bench` -> `bench/INDEX.md`; Read it: it must list all ten `*.json` files, the headless one as
   **INVALID** without numbers. (The warm runs of one configuration are `smoke_representative` and its repeat:
   2 runs, shown as "2 (needs 3)".)
5. Section 17, checks of the result files. Either write a small typed evidence script
   `<E>/evidence_check.gd` (`extends SceneTree`; loads the PNG with `Image.load_from_file` and prints its size;
   compares `composition.hash` and the composition counts of `smoke_representative.json` and its repeat;
   compares draw calls and primitives of the track-only run; runs `BenchResult.problems_of` on every file of
   `bench/`; scans the files for `:/`, `:\\`, `user://`) and run it with `tools/dev/godot --headless -s`, or
   read the values with Grep and change the overview table of `COMMANDS.md` accordingly.
6. `git diff HEAD -- project.godot` (must print nothing) -> section 18.
7. Documents:
   - `docs/BENCHMARKING.md`. The code comments refer to these section numbers, keep them: 2 arguments,
     3 formulas (3.1 phases of a run), 4 result file, 6 quality profiles (6.2 what a renderer lacks),
     7 corridor (one view = one block of 160 m), 9 tools, 10 profiling. It must contain every item of the task
     text: the metric-to-API table; the formulas; the canonical command for each renderer candidate (the four
     command forms of the task text, word for word); cold runs (`--clear-shader-cache` before the `--`; the
     GPU driver's own cache cannot be cleared by a worker); warm repeats (at least three per configuration,
     standard `--warmup=5 --duration=20`); the aggregation rule (median by nearest rank and min-max of the
     valid warm runs per configuration); the storage convention (every raw file kept, `bench/` folder per
     task, `INDEX.md`); the profiling setup (what the harness instruments; `--gpu-profile`; the interactive
     profiler and platform GPU/CPU profilers are not usable unattended); the exported-build procedure and its
     status; the limits of the greybox corridor; the five steps of the 09 gate process mapped to phases.
   - `TD-025` appended directly after TD-024 (before `## 3.`) in `docs/TECHNICAL_PLAN.md`: exception to
     TD-018/TD-023 for the two `SceneTree` tool scripts in `scripts/benchmark/tools/` (with `.gdignore`); it may
     also record the warm-up rule and the `not_available` rule of the harness. Append only.
   - One row for `00-benchmark-harness` at the end of the "Phase 00 task log" table of
     `docs/DEVELOPMENT_STATUS.md` (task id, date, what now exists, exact verification commands, result,
     evidence path, unverified items).
   - `<E>/api_checks.md`: each engine API that the harness and `docs/BENCHMARKING.md` name, with its
     `.godot/engine_docs/doc/classes/<Class>.xml` file (check each with Grep; the XML has signatures but empty
     descriptions). Classes used: `Time`, `Engine`, `OS`, `DisplayServer`, `RenderingServer`, `Performance`,
     `Viewport`, `Window`, `Environment`, `Sky`, `ProceduralSkyMaterial`, `WorldEnvironment`,
     `DirectionalLight3D`, `Light3D`, `Camera3D`, `MeshInstance3D`, `MultiMesh`, `MultiMeshInstance3D`,
     `GeometryInstance3D`, `GPUParticles3D`, `ParticleProcessMaterial`, `StandardMaterial3D`/`BaseMaterial3D`,
     `BoxMesh`, `CapsuleMesh`, `CylinderMesh`, `SphereMesh`, `QuadMesh`, `PlaneMesh`, `Mesh`, `StaticBody3D`,
     `AnimatableBody3D`, `CollisionShape3D`, `CollisionObject3D`, `BoxShape3D`, `CapsuleShape3D`,
     `RandomNumberGenerator`, `FileAccess`, `DirAccess`, `JSON`, `Image`, `ViewportTexture`, `ResourceLoader`,
     `ProjectSettings`, `SceneTree`, `Node`, `String` (`sha256_text`), `PackedInt64Array` (`bsearch`, `sort`).
8. Final `tools/dev/import` and `tools/dev/run_tests`; Write the complete output of the test run to
   `<E>/run_tests.log`; finish `COMMANDS.md`; update this handover; return the structured output (complete if
   every acceptance criterion is met).

## Facts for the documents (observed in session 4)
- Forward+/D3D12, representative, high, 1080p, warm cache, editor build (smoke, not a baseline): mean frame
  1.41 ms, p99 1.99 ms, 308 draw calls, 58.9 k primitives, render CPU 0.48 ms, GPU 0.81 ms. Track only: 61
  draw calls, 2432 primitives. Composition of the default run: 1223 nodes, 947 mesh instances, 48 MultiMeshes
  with 456 instances, 38 materials, 1 shadow-casting light, 9 emitters with 352 particles, 159 collision
  shapes, 13 bodies (first-round JSON; the composition does not depend on the fixes).
- First frames with nothing cached for the driver: Vulkan 2.6 s, Compatibility 2.9 s. With
  `--clear-shader-cache` on D3D12: time to scene ready 2957 ms against 883 ms warm.
- On Compatibility the five pipeline-compilation monitors read 0 (a limit to state).
- `Performance.PHYSICS_3D_ACTIVE_OBJECTS` and `PHYSICS_3D_COLLISION_PAIRS` read 0 in the corridor (static and
  animatable bodies only, nothing dynamic).
- `--gpu-profile` prints a `GPU PROFILE (total N ms):` block about once per second with one line per pass above
  0.01 ms.
- A headless run still reports renderer `forward_plus/d3d12` and a 64x64 root viewport.
- `tools/dev/capture` always passes `--rendering-driver d3d12`; a `.gd` target runs with `-s`.
  `tools/dev/run_build` starts `./builds/<name>/<name>.exe` from the repository root, so a relative `--out`
  such as `builds/<name>/results/x.json` lands in the git-ignored `builds/` folder.
- The read-back of a quality setting is the value that was asked for, also where the engine refused it.
- Exported builds: not exercised here. No `export_presets.cfg` exists (task `00-performance-baseline` creates
  it; the file is outside this task's write scope). D-022 and TD-020 allow workers to export and run through
  `tools/dev/export` and `tools/dev/run_build`; the task text's sentence "workers cannot launch an exported
  binary" predates D-022. Status to document: not yet measured (A-012 unverified); that an exported build
  accepts the scene path as an argument and what `OS.is_debug_build()` returns there (A-034) are unverified.

## Design decisions already taken (keep them)
- One "view" of the art estimate = one corridor block of 160 m; the corridor is periodic over `loop_blocks` = 3
  blocks (480 m); built blocks = 1 behind + 3 + ceil(600 m far plane / 160 m) = 8; block `b` uses content index
  `posmod(b, 3)`, so the camera wraps from 480 m to 0 without a visible change. Any duration is valid.
- Camera: 8 m behind, 4.5 m above, pitch -18 degrees, vertical FOV 62, far 600 m; the reference point moves at
  18 m/s. Racers, train and effects are placed relative to it; particles use local coordinates.
- `--density` multiplies only the scenery counts of `BenchPreset.SCENERY_COUNTS`.
- Composition hash = SHA-256 over the per-layer manifest hashes; each layer and block content has its own
  random stream, so toggling a layer does not change another layer. Default hash: `d95c160cd165...`.
- Default `--run-kind` is `unspecified` (never aggregated as warm). `--out`/`--capture` accept `res://`,
  `user://`, relative and absolute paths; results store non-`res://` paths as `<outside-res>/<file>`.
- The capture is taken AFTER the measured interval, scenario frozen at scenario time 6.0 s, after 3 drawn frames.
- A capture that cannot be saved in a rendered run, or a JSON that cannot be written, is `BENCH_ERROR` + exit 1.
  In a headless run the capture is skipped and the result is written with `valid_render_measurement` false.
- Tool entry scripts extend `SceneTree` (task text; the engine's `-s` needs it) although TD-018/TD-023 forbid
  that under `scripts/`: they live in `scripts/benchmark/tools/` WITH an empty `.gdignore` (the hygiene suite
  skips such folders), all logic is in `BenchCompare`/`BenchIndex`, a benchmark suite applies the hygiene checks
  to the two files, and `TD-025` records the exception (append only).
- Budget file: JSON, schema `fourward.benchmark.budget/1`, `{"schema", "name", "provisional", "source",
  "limits": [{"metric": "<dotted path>", "max": n} or {"metric": ..., "min": n}]}`. A value equal to its limit
  is inside the budget; a missing metric or an invalid measurement is a breach. Tool exit codes: 0 compared or
  inside the budget, 1 breach, 2 wrong arguments / unreadable file / refused comparison.
- Index: lists every `*.json` of a folder, labels invalid runs INVALID (numbers not shown, never aggregated),
  aggregates valid `warm` runs per configuration with the nearest-rank median and min-max; a configuration
  needs 3 warm runs to be reported (fewer are marked "needs 3").

## Files that exist (typed GDScript, tabs, lines <= 100 columns with a tab counted as 4)
- `scripts/benchmark/`: `bench_stats.gd` (`BenchStats`), `bench_args.gd` (`BenchArgs`), `bench_preset.gd`
  (`BenchPreset`), `bench_quality_profile.gd` (`BenchQualityProfile`), `bench_kit.gd`, `bench_census.gd`,
  `bench_actors.gd`, `bench_corridor.gd`, `bench_context.gd`, `bench_recorder.gd`, `bench_result.gd`,
  `bench_compare.gd`, `bench_index.gd`, `benchmark.gd` (runner on the scene root, no `class_name`: `signal
  run_finished(exit_code, report_line)`, `user_args`, `embedded`, `step_frame(now_usec)`, `is_finished()`,
  `get_result()`, `get_corridor()`), `tools/compare_results.gd`, `tools/index_results.gd`, `tools/.gdignore`.
- `resources/benchmark/`: `preset_representative.tres`, `preset_heavy.tres`, `quality_high.tres`,
  `quality_medium.tres`, `quality_low.tres`, `budget_09_reference_targets.json`.
- `scenes/benchmark/benchmark.tscn` — one `Node3D` root with the runner script.
- `tests/benchmark/`: `bench_fixture.gd` (helper), `test_bench_stats.gd` (13), `test_bench_args.gd` (10),
  `test_bench_corridor.gd` (17), `test_bench_result.gd` (16), `test_bench_tools.gd` (12).

## Open problems
None known in the code. Engine facts: the `.godot/engine_docs` XML has signatures but empty descriptions;
`--gpu-profile` and `--clear-shader-cache` exist in this build (`tools/dev/godot --help`, logged by task
`00-technical-plan`); a typed `Array[PackedStringArray]` needs explicit `PackedStringArray([...])` elements;
the hygiene suite counts a tab as 4 columns, so check long lines.

## Next action
Session 6 starts here: confirm the state with `tools/dev/import` and `tools/dev/run_tests` (expect exit 0 and
`TESTS_SUMMARY suites=13 tests=138 failed=0`), then write `docs/BENCHMARKING.md` from the facts in the session 5
block at the top (no code needs to be read again for it), then follow the numbered "Next action" list of that
block: TD-025, the status row, `run_tests.log`, the second run of `evidence_check.gd` (it was edited after its
only run and has NOT been run since: if it does not compile, look at the constant `TEST_PATHS`), sections 17
and 18 of `COMMANDS.md`, the final handover and the structured output with `delete_files`.
