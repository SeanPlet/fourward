# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

## State at the end of session 2 (2026-12-22): scene and core code exist and run headless; returned `partial`
Session 1 left nothing on disk. Session 2 read the required documents, checked the engine APIs against
`.godot/engine_docs/doc/classes/*.xml` (the folder exists) and wrote the files below. The session was ended by the
supervisor's context wrap-up, not by a problem.

Verified by command in session 2 (outputs in `development/autonomy/evidence/00-benchmark-harness/COMMANDS.md`,
sections 1 to 3):
- `tools/dev/import` -> exit 0, all eleven `Bench*` classes registered.
- `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1 --label=shakeout`
  -> exit 0, one `BENCH_RESULT valid=false ...` line (145 frames, hash `44cf883333f4`), no error line.
- `tools/dev/run_tests` -> exit 0, `TESTS_SUMMARY suites=8 tests=70 failed=0` (hygiene suite passes on the new
  scripts).

NOT verified yet: any rendered run (window, capture, real metrics), the JSON file content (`--out` never used),
`BenchResult.problems_of` on a real result, the `--layers`/`--density`/`--quality`/`--render-scale` paths, the
other three renderers, an invalid argument (`BENCH_ERROR`). No test of the benchmark code exists.

Files that exist (typed GDScript, tabs, lines <= 100 columns with a tab counted as 4):
- `scripts/benchmark/bench_stats.gd` — `BenchStats`: `nearest_rank_index(count, per_mille)`, `slowest_count`,
  `summarize_frame_times(PackedInt64Array usec)` (samples, mean, median, p95, p99, max, min, mean_fps,
  one_percent_low_fps, one_percent_low_samples, hitches_over_33_ms, hitches_over_50_ms), `histogram`,
  `summarize_values(PackedFloat64Array, step)`, `median_of`, `usec_to_ms`.
- `scripts/benchmark/bench_args.gd` — `BenchArgs.new(UserArgs)`: fields `preset, layers, density, quality,
  render_scale, composition_seed, warmup_seconds, duration_seconds, run_kind, label, out_path, capture_path,
  raw_samples, problems, recorded`; `LAYERS`, `KNOWN`; `is_valid()`, `is_output_path`, `recorded_path`
  (non-`res://` path -> `<outside-res>/<file>`).
- `scripts/benchmark/bench_preset.gd` — `BenchPreset` Resource (`SCENERY_COUNTS`, `scaled(name, density)`,
  `describe()`, `load_named`, `path_of`); data `resources/benchmark/preset_representative.tres`, `preset_heavy.tres`.
- `scripts/benchmark/bench_quality_profile.gd` — `BenchQualityProfile` Resource (`apply(viewport, environment,
  sun) -> Dictionary`, `remember(viewport)`, `restore(viewport, remembered)`, `load_named`); data
  `resources/benchmark/quality_high.tres`, `quality_medium.tres`, `quality_low.tres` (all `provisional = true`).
- `scripts/benchmark/bench_kit.gd` — `BenchKit`: lane constants and `lane_x`, `mix_seed`, `stream`, shared
  meshes/materials/shapes, `add_mesh`, `add_box`, `add_box_collider`, `add_multimesh`, manifest (`note`,
  `instance_count`, `layer_hash`, `composition_hash`).
- `scripts/benchmark/bench_census.gd` — `BenchCensus.count(root) -> Dictionary`.
- `scripts/benchmark/bench_actors.gd` — `BenchActors` (camera, 4 racer slots, train, fx; `advance_to(seconds)`,
  static `racer_ahead`, `train_ahead`; `reference_distance`; constants for camera, colours, lanes).
- `scripts/benchmark/bench_corridor.gd` — `BenchCorridor` (`build(preset, layers, density, seed)`, `advance_to`,
  `composition_record()`, members `kit, environment, sun, actors, block_length, loop_length, blocks_built`).
  Node layout: `corridor/{environment,sun,track,facades,crowd,skyline}/block_<n>` and `corridor/actors/...`.
- `scripts/benchmark/bench_context.gd` — `BenchContext.collect(root_window)`, `is_headless()`, `vsync_name`.
- `scripts/benchmark/bench_recorder.gd` — `BenchRecorder` (`start`, `stop`, `add_warmup_frame`, `begin_measure`,
  `add_measured_frame`, `end_measure`, `invalid_reasons`, `startup_record`, `window_focus_record`, `metrics`).
- `scripts/benchmark/bench_result.gd` — `BenchResult`: `SCHEMA = "fourward.benchmark.result/1"`,
  `NOT_APPLICABLE`, `REQUIRED`, `NETWORK_RATES`, `lookup`, `has_path`, `number`, `text`, `is_valid_measurement`,
  `problems_of`, `save`, `load_file` (`{"load_error": ...}` on failure), `headline(result)`.
- `scripts/benchmark/benchmark.gd` — runner on the scene root (no `class_name`; tests preload it by path):
  `signal run_finished(exit_code, report_line)`, `user_args`, `embedded`, `step_frame(now_usec)`,
  `is_finished()`, `get_result()`, `get_corridor()`; phases FIRST_FRAME -> WARMUP -> MEASURE -> CAPTURE -> DONE.
- `scenes/benchmark/benchmark.tscn` — one `Node3D` root with that script.
- Evidence: `development/autonomy/evidence/00-benchmark-harness/COMMANDS.md` (sections 1 to 3; unfinished).

## Session 3 (2026-12-22), progress so far
- Rendered runs work (window opens, `valid=true`, capture 1920x1080, every REQUIRED path non-null). The first
  capture showed crowd and skyline badly, so three things changed in the corridor (the composition hash changed
  from `44cf883333f4` to `d95c160cd165`): stands now begin at a fixed anchor of the block plus a seeded jitter
  (`STAND_FIRST_ANCHOR`), skyline towers are taller and darker, fog density 0.0015, and instance-coloured
  materials set `vertex_color_is_srgb`. `scratch_look.png` (evidence folder) shows all seven layers.
- The smoke files in `bench/` written BEFORE that change are stale: re-run the three smoke commands at the end.
- Scratch files `scratch_zoom_centre.png` and `scratch_look.png` in the evidence folder go into `delete_files`.

## Design decisions already taken (keep them)
- One "view" of the art estimate = one corridor block of 160 m; the corridor is periodic over `loop_blocks` = 3
  blocks (480 m); built blocks = 1 behind + 3 + ceil(600 m far plane / 160 m) = 8; block `b` uses content index
  `posmod(b, 3)`, so the camera wraps from 480 m to 0 without a visible change. Any duration is valid.
- Camera: 8 m behind, 4.5 m above, pitch -18 degrees, vertical FOV 62, far 600 m; the reference point moves at
  18 m/s. Racers, train and effects are placed relative to it; particles use local coordinates.
- `--density` multiplies only the scenery counts of `BenchPreset.SCENERY_COUNTS`.
- Composition hash = SHA-256 over the per-layer manifest hashes; each layer and block content has its own
  random stream, so toggling a layer does not change another layer.
- Default `--run-kind` is `unspecified` (never aggregated as warm). `--out`/`--capture` accept `res://`,
  `user://`, relative and absolute paths; results store non-`res://` paths as `<outside-res>/<file>`.
- The capture is taken AFTER the measured interval, scenario frozen at scenario time 6.0 s, after 3 drawn frames.
- A capture that cannot be saved in a rendered run, or a JSON that cannot be written, is `BENCH_ERROR` + exit 1.
  In a headless run the capture is skipped and the result is written with `valid_render_measurement` false.
- Tool entry scripts must extend `SceneTree` (task text), but TD-018/TD-023 forbid that under `scripts/`: put
  them in `scripts/benchmark/tools/` WITH an empty `.gdignore` file (the hygiene suite skips such folders), keep
  all logic in `BenchCompare`/`BenchIndex` in `scripts/benchmark/`, add a suite in `tests/benchmark/` that applies
  the hygiene checks (loads without engine error, tabs, 100 columns, snake_case) to the tool files, and append a
  superseding `TD-025` entry to `docs/TECHNICAL_PLAN.md` (append only).
- Budget file format (JSON, schema `fourward.benchmark.budget/1`): `{"schema", "name", "provisional", "source",
  "limits": [{"metric": "<dotted path>", "max": n} or {"metric": ..., "min": n}]}`. Planned files:
  `resources/benchmark/budget_09_reference_targets.json` (09 targets copied unmodified: `frame_time_ms.mean`
  max 8.33, `frame_time_ms.one_percent_low_fps` min 90) and a deliberately strict demo budget in the evidence
  folder to show the non-zero exit. An invalid measurement or a missing metric counts as a breach.
- Exported builds: `res://` is read-only there, so `--out` takes a path relative to the working directory
  (`builds/<name>/...`, TD-020). D-022 lets workers export and run through `tools/dev/export` and
  `tools/dev/run_build`; this task does not exercise it (status: not yet measured, A-012). The task text's
  sentence "workers cannot launch an exported binary" predates D-022: document the current facts.
- Index tool: lists every `*.json` of a folder (file, label, renderer, preset, layers, density, quality, render
  scale, run kind, validity, headline numbers), labels invalid runs INVALID and never aggregates them, and per
  configuration gives the median and min-max of the valid runs whose `context.run_kind` is `warm`. Read JSON
  with `JSON.new().parse()` (no engine error on bad files), not `JSON.parse_string`.
- Compare tool exit codes: 0 compared / within budget, 1 budget breach, 2 usage or file error.

## Open problems
None known. Risks to check first in session 3: the look of the rendered scene (open the PNG), draw calls and
primitives non-zero in a rendered run, `window_can_draw`/focus handling, and that `BenchResult.problems_of`
returns nothing for the smoke result.

## Still to do (in this order)
1. Rendered smoke run now, before more code (exact command of the acceptance criteria):
   `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --run-kind=warm --label=smoke --out=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.json --capture=res://development/autonomy/evidence/00-benchmark-harness/bench/smoke_representative.png`
   Open the PNG and the JSON; fix what is wrong (layers visible, root viewport 1920x1080, non-null metrics).
   If no window can open: return `blocked` with kind `hardware`.
2. `scripts/benchmark/bench_compare.gd`, `bench_index.gd`, `scripts/benchmark/tools/compare_results.gd`,
   `index_results.gd`, `scripts/benchmark/tools/.gdignore`, `resources/benchmark/budget_09_reference_targets.json`.
3. Tests `tests/benchmark/test_*.gd` (first line `extends "res://tests/harness/suite.gd"`): stats fixtures
   (hand-computed: 20 samples of 4 ms x10, 5 ms x5, 8 ms x2, 10, 40, 60 ms -> mean 9.55, median 4, p95 40, p99 60,
   max 60, 1% low 16.67 FPS, hitches 2 and 1; also N = 200, N = 1, N = 0 and the 33/50 ms boundaries), args,
   determinism (same seed/preset -> same hash and counts; other seed -> other hash), layer toggles, schema of a
   stepped embedded run (`step_frame` with synthetic times; `BenchResult.problems_of` empty), headless validity
   flag, compare/index tools, hygiene of the tool scripts. Then `tools/dev/import` and `tools/dev/run_tests`
   (exit 0 in < 120 s, no `SCRIPT ERROR:`/`Parse Error:`); store the output as `run_tests.log`.
4. Remaining runs: repeat run (`bench/smoke_representative_repeat.json`), `--layers=track` run
   (`bench/smoke_track_only.json`), headless run with `--out`, one `--gpu-profile` run
   (`gpu_profile_excerpt.log`), short starts under Mobile/Vulkan/Compatibility, an invalid argument
   (`BENCH_ERROR`), compare tool (two results; result vs budget with breach), index tool -> `bench/INDEX.md`,
   `git diff HEAD -- project.godot` (must be empty). Log each in `COMMANDS.md`.
5. `docs/BENCHMARKING.md` (every item of the task text), `TD-025` in `docs/TECHNICAL_PLAN.md`, the row in the
   "Phase 00 task log" table of `docs/DEVELOPMENT_STATUS.md`, `api_checks.md` (each engine API with its
   `.godot/engine_docs/doc/classes/<Class>.xml` file).

## Next action
Run the rendered smoke command of step 1 and inspect its PNG and JSON.
