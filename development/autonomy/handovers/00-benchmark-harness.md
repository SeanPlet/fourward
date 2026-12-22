# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

## State (session 3, 2026-12-22, checkpoint at 65 % context)
Sessions 1 and 2: scene and core code written (see "Files that exist"). Session 3 so far:

1. **Rendered runs work.** `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080
   --disable-vsync -- ...` opens a window, prints one `BENCH_RESULT valid=true ...` line, writes JSON and a
   1920x1080 PNG. Every `BenchResult.REQUIRED` path was non-null in the JSON (root viewport 1920x1080, VSync
   `disabled`, `max_fps` 0, draw calls 308, primitives 59648, render CPU 0.51 ms, GPU 0.81 ms).
2. **Corridor look changed after the first capture** (crowd and skyline were hard to see). In
   `bench_corridor.gd`: stands begin at a fixed anchor of the block plus a seeded jitter (`STAND_FIRST_ANCHOR`
   0.8, `STAND_ANCHOR_JITTER` 0.03), skyline towers taller and darker, `FOG_DENSITY` 0.0015. In `bench_kit.gd`:
   `instance_colored_material` sets `vertex_color_is_srgb = true`. Composition hash of the default run is now
   `d95c160cd165...` (was `44cf883333f4`). `scratch_look.png` (opened) shows all seven layers: lanes, barriers,
   ramp and obstacle; facades with window bands, trees, banner, gantry; a terrace with coloured spectators at
   the left; skyline towers above the roofline at the top centre; white train with cyan stripe at the right;
   four capsule racers red/purple/yellow/cyan; trails, sparks and ground streaks.
3. **Tools written and shaken out** (import exit 0; both tools ran on a real result):
   - `scripts/benchmark/bench_compare.gd` (`BenchCompare`: `run(arguments) -> {exit_code, lines}`, `delta_rows`,
     `condition_differences`, `delta_table`, `budget_problems`, `check_budget`, `budget_table`, `describe`,
     `load_budget`; exit 0 / 1 breach / 2 error; an invalid result is refused between two results and is a
     breach of every limit against a budget).
   - `scripts/benchmark/bench_index.gd` (`BenchIndex`: `run`, `collect`, `entry_of`, `count`,
     `environment_of`, `configuration_key`, `aggregate`, `build_markdown`; writes `INDEX.md`).
   - `scripts/benchmark/tools/compare_results.gd`, `index_results.gd` (extend `SceneTree`, print and quit) and an
     empty `scripts/benchmark/tools/.gdignore`.
   - `resources/benchmark/budget_09_reference_targets.json` (`frame_time_ms.mean_fps` min 120,
     `frame_time_ms.one_percent_low_fps` min 90; schema `fourward.benchmark.budget/1`).
   - `BenchResult` gained `invalid_reason`, `number_text`, `layers_text`.
4. **All test suites are written and pass.** `tests/benchmark/`: `bench_fixture.gd` (helper: `set_at`,
   `synthetic_result`, `invalid_result`, work folder `res://tests/benchmark/work.tmp`), `test_bench_stats.gd`
   (13 tests, hand-computed fixtures), `test_bench_args.gd` (10), `test_bench_corridor.gd` (16),
   `test_bench_result.gd` (13, embedded scene stepped with `step_frame`), `test_bench_tools.gd` (12).
   Last command of session 3: `tools/dev/run_tests` -> exit 0,
   `TESTS_SUMMARY suites=13 tests=134 failed=0`, `run_msec=2024`, no `SCRIPT ERROR:`/`Parse Error:`.
   (`tools/dev/import` was last run before the suites were added: exit 0; no new `class_name` since.)
   The output is NOT yet stored as `run_tests.log`: run the tests again at the end and Write the log.

Headless build of the corridor takes about 38 ms, so tests may build many corridors.

**Stale files to replace at the end:** `bench/smoke_representative.json`, `.png` and `bench/INDEX.md` were
written BEFORE the corridor change. Session 3 asked the supervisor to delete its three scratch files
(`scratch_zoom_centre.png`, `scratch_look.png`, `scratch_headless.json` in the evidence folder) through
`delete_files`; if Glob still finds one, list it in `delete_files` again. No evidence refers to them.

`COMMANDS.md` still holds only sections 1 to 3 of session 2 and says it is unfinished: rewrite it at the end with
the commands of session 3 (keep the session 2 sections; note that the hash in section 2 is the old corridor).

## Still to do (in this order)
Steps 1 and 2 below are DONE in session 3 (kept for reference; only `run_tests.log` is still to write).
Start at step 3.
1. Remaining suites in `tests/benchmark/` (first line `extends "res://tests/harness/suite.gd"`, tabs, <= 100
   columns with a tab as 4, every declaration typed, checks through `check...`, never `assert`):
   - `bench_fixture.gd` (helper, not a suite): `set_at(dict, dotted_path, value)`, `synthetic_result(overrides)`
     that fills every `BenchResult.REQUIRED` path (valid = true), work folder `res://tests/benchmark/work.tmp`
     (`*.tmp` is git-ignored) with create/remove helpers.
   - `test_bench_corridor.gd`: same seed and preset -> same hash, `instances_per_layer`, census counts; other
     seed -> other hash; `representative` at density 2 has the same hash as `heavy`; each layer off -> its
     count 0 and the other layer hashes unchanged; density 0; five lanes of 2.2 m; track-only build has 8 bodies
     and 152 shapes (all layers: 13 and 159); facades/crowd/skyline hold no collision node and no script; crowd
     is chunked MultiMesh; camera constants inside MASTER section 6 (7-9 m behind, 4-5 m above, FOV 60-65,
     pitch 15-22 down); `advance_to(t)` is a pure function of time at 18 m/s and wraps at 480 m; racer colours;
     particle cap; presets and three provisional quality profiles load; `apply` sets exactly the listed settings.
   - `test_bench_result.gd`: embedded scene (`preload("res://scripts/benchmark/benchmark.gd")`, set `user_args`
     and `embedded = true` before `add_child`, then `set_process(false)` and call `step_frame(usec)` with
     synthetic times): `problems_of` empty, frame statistics of known deltas (4 ms x100, 40 ms, 60 ms with
     `--warmup=0.1 --duration=0.5`), headless -> `valid_render_measurement` false with a reason, network rates
     not applicable, invalid argument -> `BENCH_ERROR` and exit code 1, settings restored after `free()`,
     outside paths recorded as `<outside-res>/<file>`, `problems_of` finds defects, `save`/`load_file`.
   - `test_bench_tools.gd`: `BenchCompare` and `BenchIndex` (pure functions on synthetic results and `run` on
     files of the work folder: exit codes 0, 1, 2), the shipped budget file, hygiene of the two tool scripts
     (load without engine error, begin with `extends SceneTree`, tabs, 100 columns, snake_case, `.gdignore`).
2. `tools/dev/import`, `tools/dev/run_tests` until exit 0 in < 120 s without `SCRIPT ERROR:`/`Parse Error:`;
   Write the output to `development/autonomy/evidence/00-benchmark-harness/run_tests.log`.
3. Evidence runs, each logged in `COMMANDS.md` (exact command, real output, exit status):
   - the acceptance smoke command (out `bench/smoke_representative.json`, capture `.png`); open the PNG;
   - the same with `--label=smoke-repeat --out=.../bench/smoke_representative_repeat.json` (same hash, counts);
   - `--layers=track --run-kind=warm --label=smoke-track --out=.../bench/smoke_track_only.json` (fewer draw
     calls and primitives);
   - headless: `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1
     --label=headless --out=res://development/autonomy/evidence/00-benchmark-harness/bench/headless_invalid.json`;
   - `--gpu-profile` short run: `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080
     --disable-vsync --gpu-profile -- --warmup=1 --duration=2 --label=gpu-profile` -> excerpt into
     `gpu_profile_excerpt.log` (or the fact that nothing was printed);
   - short starts of the other candidates (Mobile: `tools/dev/capture ... --rendering-method mobile -- ...`;
     Vulkan: `tools/dev/godot --rendering-driver vulkan res://scenes/benchmark/benchmark.tscn --resolution
     1920x1080 --disable-vsync -- ...`; Compatibility: `tools/dev/godot --rendering-driver opengl3
     --rendering-method gl_compatibility ...`), results into `bench/` with `--run-kind=warm` and short durations;
   - an invalid argument (`-- --bogus` -> `BENCH_ERROR`, non-zero exit);
   - compare tool: two results (delta table) and result vs a strict demo budget stored as
     `development/autonomy/evidence/00-benchmark-harness/demo_strict_budget.json` (non-zero exit);
   - index tool: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd --
     --dir=res://development/autonomy/evidence/00-benchmark-harness/bench` -> `bench/INDEX.md`;
   - `git diff HEAD -- project.godot` (must print nothing).
4. Documents: `docs/BENCHMARKING.md` (every item of the task text: metric-to-API table, formulas, canonical
   command per renderer candidate, cold runs with `--clear-shader-cache` and the driver-cache limit, warm
   repeats, aggregation rule, storage convention, profiling setup with `--gpu-profile`, exported-build procedure
   and status, limits of the greybox corridor, the five steps of 09 mapped to phases); `TD-025` appended to
   `docs/TECHNICAL_PLAN.md` (exception to TD-018/TD-023 for the two `SceneTree` tool scripts; append only, last
   entry today is TD-024, last assumption A-040); one row in the "Phase 00 task log" table of
   `docs/DEVELOPMENT_STATUS.md`; `api_checks.md` (each engine API with its
   `.godot/engine_docs/doc/classes/<Class>.xml` file; the XML dump has signatures but empty descriptions).
5. Final `tools/dev/import` and `tools/dev/run_tests`; update this handover; return the structured output.

## Files that exist (typed GDScript, tabs, lines <= 100 columns with a tab counted as 4)
- `scripts/benchmark/bench_stats.gd` — `BenchStats`: `nearest_rank_index(count, per_mille)`, `slowest_count`,
  `summarize_frame_times(PackedInt64Array usec)`, `histogram`, `summarize_values(PackedFloat64Array, step)`,
  `median_of`, `usec_to_ms`.
- `scripts/benchmark/bench_args.gd` — `BenchArgs.new(UserArgs)`: fields `preset, layers, density, quality,
  render_scale, composition_seed, warmup_seconds, duration_seconds, run_kind, label, out_path, capture_path,
  raw_samples, problems, recorded`; `LAYERS`, `KNOWN`; `is_valid()`, `is_output_path`, `recorded_path`.
- `scripts/benchmark/bench_preset.gd` — `BenchPreset` Resource; data `resources/benchmark/preset_representative.tres`,
  `preset_heavy.tres`.
- `scripts/benchmark/bench_quality_profile.gd` — `BenchQualityProfile` Resource (`apply`, `remember`, `restore`,
  `load_named`); data `quality_high.tres`, `quality_medium.tres`, `quality_low.tres` (all provisional).
- `scripts/benchmark/bench_kit.gd`, `bench_census.gd`, `bench_actors.gd`, `bench_corridor.gd`,
  `bench_context.gd`, `bench_recorder.gd`, `bench_result.gd`, `bench_compare.gd`, `bench_index.gd`.
- `scripts/benchmark/benchmark.gd` — runner on the scene root (no `class_name`): `signal run_finished(exit_code,
  report_line)`, `user_args`, `embedded`, `step_frame(now_usec)`, `is_finished()`, `get_result()`,
  `get_corridor()`; phases FIRST_FRAME -> WARMUP -> MEASURE -> CAPTURE -> DONE.
- `scenes/benchmark/benchmark.tscn` — one `Node3D` root with that script.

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
- Tool entry scripts extend `SceneTree` (task text; the engine's `-s` needs it) although TD-018/TD-023 forbid
  that under `scripts/`: they live in `scripts/benchmark/tools/` WITH an empty `.gdignore` (the hygiene suite
  skips such folders), all logic is in `BenchCompare`/`BenchIndex`, a benchmark suite applies the hygiene checks
  to the two files, and `TD-025` records the exception (append only).
- Budget file: JSON, schema `fourward.benchmark.budget/1`, `{"schema", "name", "provisional", "source",
  "limits": [{"metric": "<dotted path>", "max": n} or {"metric": ..., "min": n}]}`. A value equal to its limit
  is inside the budget; a missing metric or an invalid measurement is a breach.
- Exported builds: `res://` is read-only there, so `--out` takes a path relative to the working directory
  (`builds/<name>/...`, TD-020). D-022 lets workers export and run through `tools/dev/export` and
  `tools/dev/run_build`; this task does not exercise it (status: not yet measured, A-012). The task text's
  sentence "workers cannot launch an exported binary" predates D-022: document the current facts.
- Index: lists every `*.json` of a folder, labels invalid runs INVALID (numbers not shown, never aggregated),
  aggregates valid `warm` runs per configuration with the nearest-rank median and min-max; a configuration
  needs 3 warm runs to be reported (fewer are marked "needs 3").

## Open problems
None known. Not yet checked: that the other three renderer candidates (Mobile, Vulkan, Compatibility) start;
what `--gpu-profile` prints. Not yet written: `docs/BENCHMARKING.md`, `TD-025`, the status row, `api_checks.md`,
`run_tests.log`, `gpu_profile_excerpt.log`, the final `COMMANDS.md`. The files in `bench/` are stale (old
corridor) and `bench/smoke_representative_repeat.json` and `bench/smoke_track_only.json` do not exist yet.
Engine facts learned in session 3: the `.godot/engine_docs` XML has signatures but empty descriptions;
`BaseMaterial3D.vertex_color_is_srgb` exists (default false); a typed `Array[PackedStringArray]` needs explicit
`PackedStringArray([...])` elements; the hygiene suite counts a tab as 4 columns, so check long lines.

## Next action
Step 3 of "Still to do": run the acceptance smoke command (it overwrites the stale
`bench/smoke_representative.json` and `.png`), open the PNG, then the repeat, track-only, headless,
`--gpu-profile`, other-renderer, invalid-argument, compare and index commands, logging each in `COMMANDS.md`.
Then step 4 (documents) and step 5 (final import and tests, `run_tests.log`, structured output).
