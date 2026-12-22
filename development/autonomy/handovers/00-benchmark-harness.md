# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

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

**Stale / missing:**
- `bench/INDEX.md` is STALE (session 3, old corridor): regenerate it with the index tool.
- Missing: `api_checks.md`, `run_tests.log`, `demo_strict_budget.json`, `docs/BENCHMARKING.md`, `TD-025` in
  `docs/TECHNICAL_PLAN.md`, the row in `docs/DEVELOPMENT_STATUS.md`.
- Scratch files of session 3 still on disk (asked for deletion through `delete_files` again):
  `scratch_zoom_centre.png`, `scratch_look.png`, `scratch_headless.json` in the evidence folder. If Glob still
  finds them, list them in `delete_files` once more.

## Still to do (in this order)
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
Step 1 of "Still to do" (import and tests to confirm the state), then step 2: run
`tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --bogus` and log it as section 14.3 of
`COMMANDS.md`; then the comparison and index tools (steps 3 and 4), the checks (5, 6), the documents (7) and the
closing checks (8).
