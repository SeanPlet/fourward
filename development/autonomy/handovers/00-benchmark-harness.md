# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

## State (session 4, 2026-12-22)
Sessions 1 to 3: scene, core code, tools and five test suites written (see "Files that exist").

Session 4 so far:

1. Verified the state on disk: `tools/dev/import` exit 0, `tools/dev/run_tests` exit 0 (134 tests).
2. First round of rendered evidence runs (smoke, repeat, track-only, headless, `--gpu-profile`, Mobile, Vulkan,
   Compatibility) all ran and exited 0. They showed three defects of the instrument, which were **fixed**:
   - **Warm-up clock.** The warm-up counted from the first process callback, so a long first frame (2.9 s on
     Compatibility with a 2 s warm-up) ended the warm-up after one frame and start-up work landed in the
     measured interval. Now `benchmark.gd` has the phases `START -> FIRST_FRAME -> WARMUP -> MEASURE -> CAPTURE
     -> DONE`: the first frame is start-up (`BenchRecorder.note_first_frame`), and the warm-up **and the
     scenario clock** start when it is over. `--warmup=0` starts measuring right after the first frame.
   - **Quality record per renderer.** The engine prints a warning when a profile switches on a setting that
     the rendering method lacks, and the object still reads back `true`. `BenchQualityProfile.NOT_AVAILABLE`
     (from the probe `quality_probe.gd` in the evidence folder, run on Forward+, Mobile and Compatibility)
     lists them; `apply(viewport, environment, sun, rendering_method = "")` leaves such a setting off and
     names it in `context.quality.not_available` (a new REQUIRED path of `BenchResult`). Mobile lacks
     `use_taa, ssao_enabled, ssil_enabled, sdfgi_enabled, volumetric_fog_enabled`; Compatibility lacks
     `screen_space_aa, use_taa, ssil_enabled, sdfgi_enabled, volumetric_fog_enabled`.
   - **Headline of an invalid run.** `BENCH_RESULT valid=false reason="..." ...` and every number is `-`.
   Tests added for all three; `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0,
   `TESTS_SUMMARY suites=13 tests=138 failed=0`, `run_msec=2176`.
3. `gpu_profile_excerpt.log` is written (the flag prints one `GPU PROFILE` block per second). It was taken
   before the fixes; the fixes do not touch what the flag prints, so it stays.

**All result files in `bench/` are STALE** (written before the fixes; they lack
`context.quality.not_available`). Re-run every one of them (commands in "Still to do" step 1).

Scratch files to list in `delete_files` of the structured output if Glob still finds them:
`scratch_zoom_centre.png`, `scratch_look.png`, `scratch_headless.json` in the evidence folder.

## Still to do (in this order)
1. Evidence runs, each logged in `COMMANDS.md` (exact command, real output, exit status). `<E>` is
   `res://development/autonomy/evidence/00-benchmark-harness`:
   - acceptance smoke: `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080
     --disable-vsync -- --preset=representative --run-kind=warm --label=smoke
     --out=<E>/bench/smoke_representative.json --capture=<E>/bench/smoke_representative.png`; open the PNG;
   - repeat: the same with `--label=smoke-repeat --out=<E>/bench/smoke_representative_repeat.json`, no capture;
   - track only: `--preset=representative --layers=track --run-kind=warm --label=smoke-track
     --out=<E>/bench/smoke_track_only.json`;
   - headless: `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1
     --label=headless --out=<E>/bench/headless_invalid.json`;
   - short starts of the other candidates with `--warmup=2 --duration=5 --run-kind=warm` and labels/files
     `start-mobile-d3d12` / `start_mobile_d3d12`, `start-forward-plus-vulkan` / `start_forward_plus_vulkan`,
     `start-compatibility-opengl` / `start_compatibility_opengl` (json and png): Mobile =
     `tools/dev/capture <scene> --resolution 1920x1080 --disable-vsync --rendering-method mobile -- ...`;
     Vulkan = `tools/dev/godot --rendering-driver vulkan <scene> --resolution 1920x1080 --disable-vsync -- ...`;
     Compatibility = `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility <scene>
     --resolution 1920x1080 --disable-vsync -- ...`. Check: no `WARNING:` line any more, and on Compatibility
     where the 753 ms frame of the first round now lands (`startup.worst_warmup_frame_ms`);
   - one run that exercises the other arguments (heavy preset, medium/low quality, render scale 2, density,
     seed, cold with `--clear-shader-cache`, `--raw-samples`, a relative `--out`);
   - an invalid argument (`-- --bogus` -> `BENCH_ERROR`, non-zero exit);
   - compare tool: two results (delta table), result vs `resources/benchmark/budget_09_reference_targets.json`,
     result vs a strict demo budget stored as `<E>/demo_strict_budget.json` (non-zero exit);
   - index tool: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd --
     --dir=<E>/bench` -> `bench/INDEX.md`;
   - `git diff HEAD -- project.godot` (must print nothing).
2. Documents: `docs/BENCHMARKING.md` (every item of the task text: metric-to-API table, formulas, canonical
   command per renderer candidate, cold runs with `--clear-shader-cache` and the driver-cache limit, warm
   repeats, aggregation rule, storage convention, profiling setup with `--gpu-profile`, exported-build procedure
   and status, limits of the greybox corridor, the five steps of 09 mapped to phases; the code refers to its
   sections: 2 arguments, 3 formulas (3.1 phases of a run), 4 result file, 6 quality profiles (6.2 what a
   renderer lacks), 7 corridor, 9 tools, 10 profiling); `TD-025` appended after TD-024 in
   `docs/TECHNICAL_PLAN.md` (exception to TD-018/TD-023 for the two `SceneTree` tool scripts; append only; last
   assumption is A-040); one row in the "Phase 00 task log" table of `docs/DEVELOPMENT_STATUS.md`;
   `api_checks.md` (each engine API with its `.godot/engine_docs/doc/classes/<Class>.xml` file; the XML dump
   has signatures but empty descriptions).
3. Final `tools/dev/import` and `tools/dev/run_tests`; Write the output to `run_tests.log`; rewrite
   `COMMANDS.md` (keep the session 2 sections; the hash in its section 2 is the old corridor); update this
   handover; return the structured output.

## Files that exist (typed GDScript, tabs, lines <= 100 columns with a tab counted as 4)
- `scripts/benchmark/bench_stats.gd` — `BenchStats`: `nearest_rank_index(count, per_mille)`, `slowest_count`,
  `summarize_frame_times(PackedInt64Array usec)`, `histogram`, `summarize_values(PackedFloat64Array, step)`,
  `median_of`, `usec_to_ms`.
- `scripts/benchmark/bench_args.gd` — `BenchArgs.new(UserArgs)`: fields `preset, layers, density, quality,
  render_scale, composition_seed, warmup_seconds, duration_seconds, run_kind, label, out_path, capture_path,
  raw_samples, problems, recorded`; `LAYERS`, `KNOWN`; `is_valid()`, `is_output_path`, `recorded_path`.
- `scripts/benchmark/bench_preset.gd` — `BenchPreset` Resource; data `resources/benchmark/preset_representative.tres`,
  `preset_heavy.tres`.
- `scripts/benchmark/bench_quality_profile.gd` — `BenchQualityProfile` Resource (`apply`, `not_available_on`,
  `NOT_AVAILABLE`, `remember`, `restore`, `load_named`); data `quality_high.tres`, `quality_medium.tres`,
  `quality_low.tres` (all provisional).
- `scripts/benchmark/bench_kit.gd`, `bench_census.gd`, `bench_actors.gd`, `bench_corridor.gd`,
  `bench_context.gd`, `bench_recorder.gd`, `bench_result.gd`, `bench_compare.gd`, `bench_index.gd`.
- `scripts/benchmark/benchmark.gd` — runner on the scene root (no `class_name`): `signal run_finished(exit_code,
  report_line)`, `user_args`, `embedded`, `step_frame(now_usec)`, `is_finished()`, `get_result()`,
  `get_corridor()`.
- `scripts/benchmark/tools/compare_results.gd`, `index_results.gd` (extend `SceneTree`) and an empty `.gdignore`.
- `resources/benchmark/budget_09_reference_targets.json` (schema `fourward.benchmark.budget/1`).
- `scenes/benchmark/benchmark.tscn` — one `Node3D` root with the runner script.
- `tests/benchmark/`: `bench_fixture.gd` (helper), `test_bench_stats.gd` (13), `test_bench_args.gd` (10),
  `test_bench_corridor.gd` (17), `test_bench_result.gd` (16), `test_bench_tools.gd` (12).
- Evidence: `quality_probe.gd` (probe of the nine quality settings per rendering method),
  `gpu_profile_excerpt.log`.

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
  is inside the budget; a missing metric or an invalid measurement is a breach.
- Exported builds: `res://` is read-only there, so `--out` takes a path relative to the working directory
  (`builds/<name>/...`, TD-020; `tools/dev/run_build` starts the build from the repository root). D-022 lets
  workers export and run through `tools/dev/export` and `tools/dev/run_build`; this task cannot exercise it:
  no `export_presets.cfg` exists (task `00-performance-baseline` creates it) and that file is outside the write
  scope. Status: not yet measured (A-012). The task text's sentence "workers cannot launch an exported binary"
  predates D-022: document the current facts.
- Index: lists every `*.json` of a folder, labels invalid runs INVALID (numbers not shown, never aggregated),
  aggregates valid `warm` runs per configuration with the nearest-rank median and min-max; a configuration
  needs 3 warm runs to be reported (fewer are marked "needs 3").

## Open problems
None known. Engine facts learned: the `.godot/engine_docs` XML has signatures but empty descriptions;
`--gpu-profile` and `--clear-shader-cache` exist in this build (`tools/dev/godot --help`, logged by task
`00-technical-plan`); on Compatibility the pipeline-compilation monitors read 0; a typed
`Array[PackedStringArray]` needs explicit `PackedStringArray([...])` elements; the hygiene suite counts a tab as
4 columns, so check long lines.

## Next action
Step 1 of "Still to do": re-run the acceptance smoke command and the other evidence runs, logging each in
`COMMANDS.md`. Then the documents (step 2) and the closing checks (step 3).
