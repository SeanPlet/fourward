# Handover: 00-performance-baseline

## Goal
Measure the Phase 00 baseline on Forward+ on D3D12 (greybox corridor, reference PC), write
`docs/PERFORMANCE_BUDGETS.md`, the first entry of `docs/PERFORMANCE_REPORT.md`, the machine-readable budget
file in `resources/benchmark/`, and make the exported-build status a fact.

## State: checkpoint 4 (session 2, 2026-12-23, context at 66 %)
Session 1 left nothing on disk. Repository HEAD `6642d28b538f9547ae8e7031bd4db47acf7cea5e`.
EV = `development/autonomy/evidence/00-performance-baseline`.

### Done and on disk
- `docs/TECHNICAL_PLAN.md`: row **A-041** (one half of 8.33 ms reserved; unreserved share **4.165 ms**).
- `EV/COMMANDS.md`: section 1 (starting state), 2 (rules fixed before the measurements), 3.1 to 3.6 (all 78
  editor-binary runs, each with its command and `BENCH_RESULT` line). The file ends with the marker
  `<!-- LOG-CONTINUES -->`: append by replacing the marker, and remove it when the log is finished.
- `EV/bench/`: **78 result files** (3 cold, 75 warm), all exit 0 and `valid=true`, none repeated:
  `quality_{high,medium,low}_{cold1,warm1..3}`, `layers_{1_track,2_facades,3_crowd,4_skyline,5_train,6_racers,7_fx}_warm1..3`,
  `res_720p_warm1..3`, `proxy_representative_scale2_warm1..3`, `proxy_heavy_scale2_warm1..3`,
  `heavy_scale1_warm1..3`, `density_{0p5,2,4,8,16,32}_scale1_warm1..3`, `density_{0p5,2,4,8}_scale2_warm1..3`,
  `baseline_repeat_warm1..3`. `bench/INDEX.md` does **not** exist yet.
- `EV/captures/quality_{high,medium,low}.png` (not opened yet).
- `builds/.gdignore` (empty) and `export_presets.cfg` (one preset `Windows Desktop`, no credentials, no
  absolute paths, `export_path=""`, `application/modify_resources=false`).
- **Export succeeded**: `tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe`
  ended with exit status 0 ("savepack ... DONE", 102 steps). Produced `builds/fourward_bench.exe`
  (104,544,768 bytes) and `builds/fourward_bench.pck` (260,988 bytes). The "Storing File" list holds nothing
  from `development/`, `Fourward_Development_Pack_V5_3/`, `scripts/benchmark/tools/` or `builds/` (A-029: the
  folders with `.gdignore` are left out) and does hold `tests/**`, `new_script.gd`, the benchmark and boot
  scenes and `budget_09_reference_targets.json`. After the export `git status --short` shows no change of
  `project.godot`, and `git diff HEAD --stat -- project.godot export_presets.cfg` printed nothing; the export
  did not rewrite `export_presets.cfg` (it is untracked: compare by reading it).
- `EV/export_attempt.log`: see "Next actions" (written right after this handover; if it is missing, the
  export command must be run again to get its real output, which is harmless).

### Results that decide things (warm p99, median of three; unreserved share 4.165 ms)
- Profiles on the representative preset: high 2.110, medium 1.809, low 1.800 ms → recommended `high` (rule 3).
- Sweep at scale 1.0: 0.5 → 1.856; 2 → 2.330; 4 → 2.318; 8 → 2.551; 16 → 3.386; 32 → **5.028 (exceeds; end)**.
- Sweep at scale 2.0: 0.5 → 3.813; 1 → 3.839; 2 → 3.924; 4 → 4.043; 8 → **4.253 (exceeds; end)**.
- **Budget density = 4** (highest inside at both scales). Limit reached at both scales; no safety stop.
- Baseline configuration (representative, high, 1080p, density 1, scale 1.0): nine warm runs in three blocks
  (`quality_high_warm*`, `layers_7_fx_warm*`, `baseline_repeat_warm*`), one configuration for the index.
- Representative at `--density=2` has the composition hash of the heavy preset (`d3e12cf57f9d`).
- Bottleneck reading (to be argued from the tables): at scale 1.0 the mean frame time barely follows the
  GPU time (720p 1.39 ms with GPU 0.45 ms; 1080p 1.43 ms with GPU 0.82 ms; low profile 1.23 ms with GPU
  0.33 ms) → not GPU-bound; at scale 2.0 frame 3.13 ms with GPU 2.68 ms → GPU-bound; at density 32 scale 1.0
  frame 3.96 ms with render CPU 2.6 ms and GPU 1.59 ms → CPU-bound. Draw calls grow slowly with density
  (308 → 505 at density 32) while primitives grow fast (58.9 k → 1.64 M): budgets must also name objects in
  frame and primitives, not draw calls alone.

### Checkpoint 5: export and exported-build runs are done and logged (COMMANDS.md sections 4.1 to 4.3)
- `EV/export_attempt.log` exists (complete real output of the export command, exit 0).
- **A scene path on the command line is refused by the release template** (exit 1): "ERROR: Scene path was
  specified on the command line, but this Godot binary was compiled without support for path overrides.
  Aborting." So the command form of `docs/BENCHMARKING.md` section 12 step 2 does not work; that section must
  be corrected.
- The exported main scene runs through the wrapper: `tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync -- --smoke-frames=120`
  printed `BOOT_OK frames=120 drawn=119 ... driver=d3d12 method=forward_plus root=1920x1080`.
- **Way that works:** `builds/override.cfg` (written; git-ignored) with
  `[application]` / `run/main_scene="res://scenes/benchmark/benchmark.tscn"`; then
  `tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- <bench args> --out=builds/results/<name>.json`.
- Seven valid exported-build runs (banner `v4.8.stable.official.6b1d9928d`), files in `builds/results/`:
  `exported_high_cold1` (p99 2.337), `exported_high_warm1..3` (p99 1.840, 1.888, 1.874; mean 1.3914, 1.4086,
  1.3708), `exported_proxy_scale2_warm1..3` (p99 3.903, 3.903, 3.916; GPU 2.68 to 2.70 ms). **Not yet copied**
  into `EV/bench_exported/` (section 4.4 of the log is announced but not written).
- `tools/dev/export` (the wrapper) was not run by this task: the build was exported with the engine command of
  the task definition. Optional for a later session: `tools/dev/export release "Windows Desktop" fourward_bench`.
- Not run on the exported build: other densities, profiles, resolutions. The budgets come from the editor
  binary sweep (as the task prescribes); the exported runs are reported in their own table.

### Checkpoint 6: copy and both indexes are done and logged (COMMANDS.md sections 4.4 and 5)
- **Finding:** the exported build resolves a relative `--out` against the folder of its executable:
  `--out=builds/results/<f>` wrote to `builds/builds/results/`. Correct form: `--out=results/<f>.json`.
- `EV/copy_exported_results.gd` copied the seven files byte for byte into `EV/bench_exported/`; each records
  `engine_version=4.8-stable (official)`, `engine_build_type=release`, `is_debug_build=false` (A-034 verified),
  `is_editor_build=false`.
- `EV/bench/INDEX.md` (78 files, 78 valid, 23 warm configurations) and `EV/bench_exported/INDEX.md` (7 files,
  7 valid, 2 warm configurations) exist. Steps 1 to 3 of the old list below are therefore DONE; continue at
  step 4 (`check_runs.gd`).

### End of session 2 (returned status partial on the supervisor's 75 % context message)
- Last check on this tree: `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=13 tests=138 failed=0` (logged
  as COMMANDS.md section 6). `tools/dev/import` ran with exit 0 at the start of the session only.
- COMMANDS.md is complete up to section 6 and ends with the marker `<!-- LOG-CONTINUES -->`.
- All measurements needed for the documents exist. **No more runs are needed** unless the check script finds
  a problem. Session 3 is pure derivation and writing: start at step 4 below. Do not re-read the big
  documents in full; `docs/BENCHMARKING.md` sections 5.5, 9 and 12 and `docs/plans/PHASE_00.md` section 7.6
  are enough, plus `EV/bench/INDEX.md` for the aggregated numbers.
- Reference-PC record for the budgets document (same in every result file): CPU Intel(R) Core(TM) i7-8700K
  CPU @ 3.70GHz, 12 logical cores; RAM 34,289,475,584 bytes; GPU NVIDIA GeForce RTX 3080 Ti, driver
  32.0.16.2147; OS Windows 10.0.19045; display 2560x1440 at 165.08 Hz; engine 4.8-stable (steam), editor
  binary, `engine_build_type` debug; Forward+ on D3D12; 1920x1080 windowed; VSync disabled, `max_fps` 0.
  The check script must confirm these from the files before the document quotes them.
- Things the documents must say (found this session): the exported release build refuses a scene path on its
  command line; `override.cfg` beside the executable is the way to start the benchmark scene; a relative
  `--out` is resolved against the folder of the executable; `OS.is_debug_build()` is false in the release
  build; the `.gdignore` folders are not in the pack (A-029); the exported build ran only the representative
  preset at `high` (scale 1.0 and 2.0), so every sweep, the budgets and the bottleneck analysis rest on the
  editor binary; KI-001 and KI-002 are resolved by D-022 plus this export, with the limits just named.
- Proposed follow-up (also in the structured output): a boot argument or another recorded way to start the
  benchmark scene in an exported build without a hand-written `override.cfg`.

### Session 3, checkpoint 7 (2026-12-23): exported-build check of the budget density is done and logged
- COMMANDS.md sections 7 (starting state) and 8.1 to 8.3. Rule written before the runs (8.1): the check can
  confirm or lower the budget density, never raise it.
- Nine more exported-build runs through `tools/dev/run_build ... --out=results/<file>.json` (files land in
  `builds/results/`), all exit 0 and valid: density 4 scale 1.0 p99 2.199, 2.220, 2.175 (median **2.199**);
  density 4 scale 2.0 p99 4.047, 4.073, 4.078 (median **4.073**, inside 4.165); density 8 scale 2.0 p99 4.300,
  4.254, 4.300 (median **4.300**, exceeds). **Budget density 4 stands on both builds.**
- `copy_exported_results.gd` now copies from both `builds/builds/results/` and `builds/results/`;
  `EV/bench_exported/` holds 16 files and a new `INDEX.md` (16 valid, 5 warm configurations).
- Next: step 4 below (`check_runs.gd` over both folders), then 5, 6, 7.

### Session 3, checkpoint 8 (supervisor checkpoint): `check_runs.gd` is written, not yet run
- `EV/check_runs.gd` exists (written, **never run yet**: expect a first-run compile or logic fix). It checks
  the 78 + 16 result files (conditions per run name, one machine record, no overlap, each command and
  `BENCH_RESULT` line exactly once in COMMANDS.md), writes `EV/tables.md` (sections T1 to T17, each tagged
  with the document that must hold its rows), and, once they exist, checks the budget file
  (`resources/benchmark/budget_phase00_greybox_scene.json`: limits must equal the script's `BUDGET_ROWS`
  values plus `frame_time_ms.p99` max 4.165) and that every table row stands unchanged in
  `docs/PERFORMANCE_BUDGETS.md` (T1, T11, T12, T13) and `docs/PERFORMANCE_REPORT.md` (all T1 to T17).
- Budget rule coded there: limit = the largest value any warm run at density 4 recorded (three runs at render
  scale 1.0 plus three at 2.0); memory paths from render scale 1.0 only.
- Findings to put in the documents: the exported release build reads 0 for `memory.static_bytes` and
  `memory.static_peak_bytes` (RAM cannot be measured there with this instrument); the primitives monitor
  changes with the quality profile for the same composition (58,872 high, 45,109 medium, 40,576 low), so it
  counts primitives over all passes, not the triangles of the meshes in view; the offline API reference has
  no descriptions, so the unit of that monitor is unverified.
- **Exact next action:** run
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd`,
  fix what it reports, log command and output as COMMANDS.md section 9, read `EV/tables.md`, then step 5
  (budget file + comparison tool + test), 6 (documents), 7 (closing checks).

### Session 3, checkpoint 9 (context 67 %): check script passes, tables exist
- `tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd`
  → exit 0, `CHECK_RUNS_OK`: `RUN_INTEGRITY files=94 editor=78 exported=16 problems=0 log_result_lines=94/94
  log_commands=94/94 min_gap_between_runs_s=0.050 unfocused_runs=0 runs_with_hitch_over_33ms=0
  runs_compiling_in_measurement=0`; `SAFETY_STOP peak_static_bytes=262371944 peak_video_bytes=1167118336`;
  `EXPORTED_STATIC_MEMORY ...=0`; `WORST_FRAME run=density_32_scale1_warm1 max_ms=8.933`;
  `HEADLINE_FIELDS_EQUAL_AS_NUMBERS_ONLY hitch33:94,hitch50:94`. (The first run exited 1 with 15 problems
  "the runs are not one configuration": a defect of the script itself, `_budget_value` used `_warm` over two
  configurations; fixed with `_runs_of`.) **Not yet logged in COMMANDS.md**: log both runs as section 9
  (re-run the script to quote its output exactly; it is deterministic).
- `EV/tables.md` exists: T1 machine record; T2 profiles; T3 baseline blocks; T4 cold runs; T5 layers; T6 layer
  deltas; T7 resolution and scale; T8 proxy on both presets; T9/T10 density sweeps; T11 budget density;
  T12 budgets beside the representative composition; T13 memory by render scale; T14 response table for the
  bottleneck argument; T15 the 09 metric list for the baseline; T16 exported warm; T17 exported cold.
  **Copy rows verbatim** (the script then checks them): budgets document needs T1, T11, T12, T13; the
  report needs all of T1 to T17.
- Budget file values (limits are all `max`; the script checks them): `frame_time_ms.p99` 4.165;
  `render_counts.draw_calls.mean` 397, `.max` 414; `render_counts.primitives.mean` 209811, `.max` 236420;
  `render_counts.objects.mean` 1887, `.max` 1956; `composition.distinct_materials` 38;
  `composition.mesh_surfaces` 3020; `memory.texture_bytes.max` 330371072; `memory.video_bytes.max` 377622528;
  `composition.lights` 1; `composition.shadow_casting_lights` 1; `composition.particle_emitters` 9;
  `composition.particle_count` 352; `nodes.count.max` 3241; `colliders.collision_shapes` 159;
  `colliders.physics_bodies` 13. Exactly these 18 limits, `"provisional": true`.
- Things the prose must say (from the tables): quantities that `--density` does not change (materials,
  texture memory, lights, particles, colliders) have budget = representative value: "present in every run
  that stayed inside; not varied; no capacity established", never "100 % used up"; texture memory is render
  targets only (no art textures exist); p99 at render scale 1.0 is noisy (density 2: 2.330, density 4:
  2.318) while the mean is monotonic; the editor-binary cold runs do not differ from warm ones (37
  compilations before the measured interval in both, first frame 48.7 against 47.8 ms), the exported cold run
  had a first frame of **2110.9 ms** against a warm median of 45.9 ms (flag or first start of that scene in
  that executable: not separated; all before the measured interval); `low` has more render CPU ms than
  `medium` (0.4833 against 0.4442, not explained); the `fx` layer adds 0.14 ms of frame time with only
  +0.06 CPU and −0.005 GPU render ms (cost outside both render-time counters); bottleneck: 720p to 1080p
  frame +0.03 ms for GPU +0.40 ms (not GPU-bound at scale 1.0), scale 1.0 to 2.0 frame +1.70 ms for GPU
  +1.83 ms (GPU-bound under the proxy), density 4 to 32 frame +2.26 ms with CPU +1.94 and GPU +0.65
  (CPU-bound at high density).
- Exported build facts: T16 (density 4 inside at both scales: 2.199 and 4.073; density 8 at scale 2.0
  exceeds: 4.300); static memory reads 0 in the release build.

### Session 3, checkpoint 10: budget file, comparison and test are done and logged
- `resources/benchmark/budget_phase00_greybox_scene.json` exists with **17 limits** (the list of checkpoint 9
  without `render_counts.objects.max`: the new test showed that the result format does not guarantee that
  path, so the limit was removed everywhere; T12 has 16 count rows now).
- `tests/benchmark/test_bench_tools.gd`: new test
  `test_the_measured_scene_budget_is_provisional_and_holds_upper_limits_only`. `tools/dev/run_tests` → exit 0,
  `TESTS_SUMMARY suites=13 tests=139 failed=0`.
- Comparison tool with `bench/quality_high_warm3.json` against the budget file → exit 0,
  `BENCH_BUDGET_OK limits=17 breaches=0` (full output in COMMANDS.md section 11; that output is the one the
  documents quote).
- `check_runs.gd` → exit 0, `BUDGET_FILE_CHECK limits=17 equal_to_the_runs=17 runs_inside=12/12
  limits_breached_by_the_runs_at_render_scale_2=memory.texture_bytes.max,memory.video_bytes.max`,
  `CHECK_RUNS_OK`. COMMANDS.md is complete up to section 11 and ends with `<!-- LOG-CONTINUES -->`.
- **Steps 4 and 5 below are DONE. Remaining: step 6 (all documents) and step 7 (closing checks).**

### End of session 3 (returned status partial on the supervisor's 77 % context message)
- **`docs/PERFORMANCE_BUDGETS.md` is written and verified**: `check_runs.gd` → exit 0,
  `DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48`, `CHECK_RUNS_OK` (COMMANDS.md section 12). It
  covers items (a) to (g) of the task. It cites the report by section number, so **the report must use this
  outline**:
  1. Scope of this entry (date 2026-12-23, commit `6642d28b538f9547ae8e7031bd4db47acf7cea5e`, note that the
     working tree also held this task's uncommitted files; greybox, reference PC, editor binary build type
     `debug`; no claim that the game meets its targets)
  2. Hardware and configuration (T1)
  3. Method (link to `docs/BENCHMARKING.md`; rules of COMMANDS.md section 2)
  4. Baseline configuration: the 09 metric list (T15) and the three blocks (T3)
  5. Quality profiles, warm (T2), and the recommended profile (`high`, rule 3)
  6. Cold runs, separately (T4)
  7. Layer by layer (T5, T6)
  8. 1280x720 and 1920x1080, and the four-times-pixel proxy on both presets (T7, T8; label: GPU-load proxy,
     never lower-spec hardware)
  9. Density sweep (T9, T10, T11)
  10. CPU or GPU: what limits the frame in each regime (T14; argument in checkpoint 9 above)
  11. Exported release build (T16, T17; `export_attempt.log`; static memory reads 0; scene path refused;
      `override.cfg`; relative `--out`; A-029 and A-034 results; only five configurations were run, the rest
      of the sweep is editor binary only)
  12. The representative composition against each budget (T12, T13, and the 17-limit output of the comparison
      tool from COMMANDS.md section 11)
  13. Open issues
  14. Unverified, blocked, not applicable yet: lower-spec hardware (external), midrange agreement (open),
      platform GPU/CPU profilers and the interactive Godot profiler (not usable unattended), network rates
      (not applicable in Phase 00), full race and championship scenarios, load stalls and race-to-race memory
      growth (not measurable before those systems exist), exported build beyond the five configurations,
      RAM on the release build, the unit of the primitives monitor, the cache of the GPU driver.
- COMMANDS.md is complete up to section 12 and ends with `<!-- LOG-CONTINUES -->` (remove the marker when
  the log is finished).
- Last test run on this tree: `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=13 tests=139 failed=0`.
  `tools/dev/import` was not run in session 3; `git diff HEAD -- project.godot` was not run in session 3.

### Session 4, checkpoint 11 (supervisor checkpoint, 2026-12-23): 19 more exported-build runs made, NOT yet logged or copied
- Read first: COMMANDS.md sections 13, 14.1, 14.2 and 14.4 (purpose and rules of three diagnostics, written
  before the runs). The log holds the placeholder line `<!-- SECTION-14.3-RUNS -->` (between 14.2 and 14.4)
  where the run log of the first twelve runs must go, and still ends with `<!-- LOG-CONTINUES -->`.
- **`tools/dev/export release "Windows Desktop" bench_p00` was DENIED** by the permission rules (logged in
  14.2; final, not worked around). So the wrapper `tools/dev/export` stays unverified by this task (A-012:
  only `run_build` and the engine export command are verified); no second build exists.
- 19 runs through `tools/dev/run_build builds/fourward_bench.exe --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --preset=representative [--render-scale=2.0] --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=<warm|cold> --label=<name> --out=results/<name>.json [--capture=results/<name>.png]`,
  all exit 0 and `valid=true`, files in `builds/results/` (git-ignored):
  `exported_setting_on_scale1_warm1..3` (captures on warm2 and warm3), `exported_setting_on_scale2_warm1..3`,
  then with `builds/override.cfg` holding `[rendering]` `lights_and_shadows/multi_bounce_occlusion/enabled=false`:
  `exported_setting_off_scale1_warm1..3` (capture on warm3), `exported_setting_off_scale2_warm1..3`, then with
  the override put back (it is back now: main scene only):
  `exported_setting_on_again_scale1_warm1..3`, `exported_setting_on_again_scale2_warm1..3`, and last
  `exported_high_repeat_cold1` (with `--clear-shader-cache`). The argument order is exactly as in the form
  above (`--render-scale=2.0` stands between `--preset` and `--quality`); the `BENCH_RESULT` line of each run
  can be regenerated from its JSON with `BenchResult.headline`.
- Mean render GPU ms, in run order. Render scale 1.0: on 0.8092, 0.8186, 0.8239; off 0.8255, 0.8374, 0.8412;
  on again 0.8265, 0.8415, 0.8498. Render scale 2.0: on 2.6331, 2.6518, 2.6660; off 2.6750, 2.6805, 2.6831;
  on again 2.6866, 2.6855, 2.6901. **Reading by the rule of 14.4: the off-block lies between the two
  on-blocks (drift over time), so no cost is attributed to the setting**; the variation between blocks of the
  same configuration (about 0.02 to 0.05 ms of GPU time) is the resolution of the diagnostic. Whether the
  override acts at all must still be shown from the three captures (rule 6 of 14.1).
- Cold repeat: `exported_high_repeat_cold1` p99 1.885, mean 1.3942; its `startup.first_frame_ms` has not
  been read yet (it decides point (b): 2.1 s again, or near the warm runs).
- **Exact next actions:** (1) write the run log of 14.3 (twelve runs) at the placeholder and of 14.5 (six
  runs "on again" and the cold repeat) at the end marker; (2) extend `copy_exported_results.gd`: JSON files
  named `exported_setting_off_*` go to `EV/bench_exported_setting_off/`, every other JSON to
  `EV/bench_exported/`, PNG files to `EV/captures/`; run it; run the index tool on both folders; (3) write and
  run `EV/capture_diff.gd` (pixels equal in the two on-captures, compared with the off-capture); (4) extend
  `check_runs.gd`: groups with a warm count, the third folder, the `--capture` argument of exported runs, T16
  with nine warm runs at density 1 (three blocks), T17 with the second cold row, a block table and an on/off
  table; run it; correct the file count in the T1 row of `docs/PERFORMANCE_BUDGETS.md`; (5) then the documents
  as listed in step 0 below (a to f).

### Session 4, checkpoint 12 (context 66 % message): the 19 runs are logged, copied and indexed
- Steps (1) and (2) of checkpoint 11 are **DONE**: COMMANDS.md sections 14.3, 14.5 (all 19 commands with
  their real `BENCH_RESULT` lines; readings of points (b) and (c)) and 14.6 (copy and indexes). The log ends
  with `<!-- LOG-CONTINUES -->`.
- Evidence folder now: `bench_exported/` 29 result files (2 cold, 27 warm; index: 5 warm configurations, the
  two at density 1 with nine warm runs in three blocks: `exported_high`/`exported_proxy_scale2`,
  `exported_setting_on_scale{1,2}`, `exported_setting_on_again_scale{1,2}`);
  `bench_exported_setting_off/` 6 result files + `INDEX.md` (2 warm configurations); `captures/` three new
  PNGs (`exported_setting_on_scale1_warm2.png`, `exported_setting_on_scale1_warm3.png`,
  `exported_setting_off_scale1_warm3.png`), not compared and not opened yet.
- **Point (b) is answered:** the repeated cold run (`exported_high_repeat_cold1`, with `--clear-shader-cache`)
  had a first frame of 49.4 ms (first cold run 2110.9 ms, warm median 45.9 ms): the flag does not bring the
  2.1 s back; they were a one-time cost of the first start of the scene in an exported build.
- **Point (c):** by the rule of 14.4 no cost is attributed to `multi_bounce_occlusion` (the off-block lies
  between the two on-blocks; drift of 0.04 to 0.06 ms of render GPU time over the 18 runs). Still open: show
  from the captures whether the override acted at all.
- **`check_runs.gd` FAILS at the moment** (not run since the new files exist): it expects 16 files in
  `bench_exported/` and does not read `bench_exported_setting_off/`. `docs/PERFORMANCE_BUDGETS.md` still
  says "exported build (16 files)" in its T1 row. Nothing else in the tree is inconsistent.
- **Exact next actions:**
  1. Extend `check_runs.gd`: `_group` gets `"warm": 3` (count of warm runs) and `_read_folder` uses it;
     `_exported_groups()` gains `exported_setting_on_scale1`, `exported_setting_on_scale2`,
     `exported_setting_on_again_scale1`, `exported_setting_on_again_scale2` (all `"out": "results"`, scale 2.0
     where named) and `exported_high_repeat` (`"cold": 1, "warm": 0, "out": "results"`); a third
     `_read_folder(EV + "/bench_exported_setting_off", ...)` with `exported_setting_off_scale1` and
     `_scale2`; in the command check an exported `--capture=` argument is rebuilt as
     `--capture=results/<name>.png` (the result stores `<outside-res>/<name>.png`); T1 counts the exported
     files instead of the fixed "16"; T16 rows of density 1 aggregate the three blocks (9 warm runs each);
     T17 gets the second cold row (`_cold_table(["exported_high", "exported_high_repeat"], ...)`); new
     tables: the three blocks apart (like T3) and setting on / off / on again per render scale (frame mean,
     p99, render CPU ms, render GPU ms). Run it, fix what it reports, log it (section 15).
  2. `EV/capture_diff.gd` (headless script): load the three new captures; count the pixels that are equal in
     the two on-captures and, of those, the pixels that differ in the off-capture (largest channel
     difference, where they lie); open the three captures once. Log it; state the result of rule 6.
  3. Correct the T1 row in `docs/PERFORMANCE_BUDGETS.md` (file count) and its section 5.4 if a number of T16
     changed; then `check_runs.gd` must report `DOCUMENT_CHECK budgets` with every row found.
  4. Then step 0 a to f below (report with the outline above plus one section for the three diagnostics of
     COMMANDS.md section 14; `docs/KNOWN_ISSUES.md`: also KI-019 with the result of point (c);
     `docs/BENCHMARKING.md` section 12: the wrapper `tools/dev/export` was denied to this task, the engine
     export command and `run_build` are what was run, `--clear-shader-cache` does not reproduce a first
     start; `docs/TECHNICAL_PLAN.md`: A-012 superseded as "verified for `run_build` and the engine export
     command, `tools/dev/export` denied to this task", A-029, A-032 (cost part), A-034).

### End of session 4 (returned status partial on the supervisor's 75 % context message)
- **Next action 1 of checkpoint 12 is DONE:** `check_runs.gd` is extended and passes:
  `RUN_INTEGRITY files=113 editor=78 exported=35 problems=0 log_result_lines=113/113 log_commands=113/113`,
  `DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48`, `CHECK_RUNS_OK` (COMMANDS.md section 15, logged).
  **Next action 3 is DONE too:** the T1 row and the file count of `docs/PERFORMANCE_BUDGETS.md` section 2
  now say 35 exported files and 113 files in all. The tree is consistent again.
- `EV/tables.md` was regenerated: T16 has nine warm runs in each density-1 row (three blocks), T17 has two
  cold rows (`exported_high_cold1`, `exported_high_repeat_cold1`), **T18 is new** (the blocks of the exported
  build at density 1 in run order, with the off-block; report only). Read `tables.md` again before writing
  the report: the numbers of T16 rows 1 and 2 and of T17 changed against what this handover quotes above.
- COMMANDS.md is complete up to section 15 and ends with `<!-- LOG-CONTINUES -->`.
- Not run in session 4: `tools/dev/import`, `tools/dev/run_tests`, `git diff HEAD -- project.godot` (no file
  under test changed in this session: only evidence scripts, the log, the budgets document's two counts and
  the git-ignored `builds/override.cfg`, which is back to its content of COMMANDS.md section 4.3).
- **Remaining, in order (session 5):**
  1. `EV/capture_diff.gd` (next action 2 of checkpoint 12): rule 6 of COMMANDS.md section 14.1; open the three
     new captures once; log as section 16 with the stated result ("the override acted" or "cannot be shown").
  2. `docs/PERFORMANCE_REPORT.md`: the outline of "End of session 3" (sections 1 to 14) with these changes:
     section 6 and 11 use the new T16/T17; section 11 also holds T18 and the three diagnostics of COMMANDS.md
     section 14 (wrapper `tools/dev/export` denied: not run; `--clear-shader-cache` does not reproduce the
     2.1 s first frame; no cost of `multi_bounce_occlusion` outside the drift between blocks, with the
     capture result); file counts 78 + 35 = 113; exported-build index paths `EV/bench_exported/INDEX.md` and
     `EV/bench_exported_setting_off/INDEX.md`. Copy the rows of T1 to T18 verbatim, then run `check_runs.gd`:
     `DOCUMENT_CHECK report` must find every row.
  3. Step 0 b to f below, with the additions named in next action 4 of checkpoint 12 (KI-019, A-012 partly
     verified and `tools/dev/export` denied, A-029, A-032, A-034; `docs/BENCHMARKING.md` section 12 and its
     section 5.3 note on what the flag does; one row in `docs/DEVELOPMENT_STATUS.md`).
  4. Closing checks, all logged: `tools/dev/import`, `tools/dev/run_tests`, `git diff HEAD -- project.godot`
     (must be empty), `git status --short`; remove the log marker.

### Session 5, checkpoint 13 (2026-12-23): the capture comparison is done and logged
- Remaining item 1 of "End of session 4" is **DONE**: `EV/capture_diff.gd` exists and ran (exit 0);
  COMMANDS.md section 16 (starting state, 16.1 the reading fixed before the run, 16.2 output and result). New
  file `EV/captures/difference_setting_off_against_on.png`. All four pictures were opened.
- **Result of rule 6: the override acted.** The two on-captures differ in 0.807 % of the pixels (particles
  only), the off-capture differs from either in 15.0 %; 296,555 of the 2,056,859 pixels equal in both
  on-captures differ with the setting off (controls: 2,215 and 800); 148,312 by one step of 255, 98,407 by two
  to seven, 49,836 by eight or more; 248,774 darker with the setting off, 47,638 brighter; they lie on the
  scenery (barrier faces, foot of the facades, tree crowns, spectators), not only around the particles.
  Point (c): the setting changes the picture, its cost is not distinguishable from the drift between blocks
  (0.02 to 0.05 ms of render GPU time) on `high` in this scene.
- COMMANDS.md is complete up to section 16.2 and ends with `<!-- LOG-CONTINUES -->`.
- **Remaining, in order:** items 2, 3 and 4 of "End of session 4" (report; KNOWN_ISSUES, BENCHMARKING,
  TECHNICAL_PLAN, DEVELOPMENT_STATUS; closing checks and removal of the log marker).

### Session 5, checkpoint 14: `docs/PERFORMANCE_REPORT.md` is written and its tables are verified
- The report exists (entry 1, sections 1 to 14 as outlined; 11.1 to 11.5 for the exported build; 4.3 compares
  with the Forward+ on D3D12 runs of `00-renderer-selection`, made about five hours earlier).
  `check_runs.gd` → exit 0, `DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48`,
  `DOCUMENT_CHECK report table_rows=172 found_unchanged=172`, `CHECK_RUNS_OK`. **Not yet logged**: the report
  cites "the log, section 17" for the last run of `check_runs.gd`, so the closing section of COMMANDS.md must
  be section 17 and hold that run (run it again at the end and quote it).
- New finding stated in the report (open issue 1): the margin of the budget density under the proxy
  (0.122 ms; exported 0.092 ms) is of the size of the difference between two sessions for one configuration
  (heavy at render scale 2.0: 3.833 ms in `00-renderer-selection`, 3.936 ms here). The rule was applied as
  written; budget density 4 stands, provisional.
- **Remaining, in order:** (1) `docs/KNOWN_ISSUES.md` (KI-001, KI-002 resolved with limits; KI-019 result;
  new rows KI-026 onward for: no scene path in an exported build / `override.cfg`; static memory 0 in release;
  first start 2.1 s not reproducible; narrow budget margin); (2) `docs/BENCHMARKING.md` (status at the top,
  section 5.3 note, section 11 last bullet, section 12 rewritten); (3) `docs/TECHNICAL_PLAN.md` rows A-042 to
  A-045 (supersede A-012, A-029, A-032 cost part, A-034); (4) `docs/DEVELOPMENT_STATUS.md` (one task-log row,
  "Last updated", the stale Phase 00 summary cell, the export-template row, the editor-build risk bullet);
  (5) closing checks logged as COMMANDS.md section 17: `tools/dev/import`, `tools/dev/run_tests`,
  `check_runs.gd`, `git diff HEAD -- project.godot` (must be empty), `git status --short`; remove the marker
  `<!-- LOG-CONTINUES -->`.

### Session 5, checkpoint 15 (supervisor checkpoint): `docs/KNOWN_ISSUES.md` is done
- **Done since checkpoint 14:** prose corrections in the report (no table row changed; the rows were verified
  before them, and the closing run of `check_runs.gd` verifies them again); `docs/KNOWN_ISSUES.md`: a status
  value RESOLVED, KI-001 and KI-002 RESOLVED with their evidence, KI-019 with the measured result (still
  OPEN), new rows KI-026 (no scene path in an exported build; `override.cfg`), KI-027 (static memory 0 in the
  release build), KI-028 (first start 2.1 s, not reproducible), KI-029 (narrow margin of the budget density),
  KI-030 (`tools/dev/export` not run by a worker: denied), KI-031 (no export filters).
- Correction to checkpoint 13 above: the drift between blocks is 0.02 to 0.06 ms of render GPU time (the log
  and the documents say 0.06).
- **Exact next actions, in order:**
  1. `docs/BENCHMARKING.md`: the status paragraph at the top (a baseline now exists; link to the report and
     the budgets); section 5.3 (what `--clear-shader-cache` showed: no difference on the editor binary; the
     2.1 s first start of the exported build is not brought back by it); section 11, last bullet (exported
     builds are measured at five configurations; lower-spec still not); section 12 rewritten to the verified
     procedure (engine export command or `tools/dev/export`; no scene path; `override.cfg` content;
     `--out=results/<file>.json` relative to the executable; copy script; static memory 0; A-029 and A-034
     verified; KI-026, KI-027, KI-030); section 13 table cell of step 1 if it still says "first exported-build
     runs: 00-performance-baseline" (true, leave); section 14: add the budget file row.
  2. `docs/TECHNICAL_PLAN.md`: append rows A-042 (supersedes A-012: verified for `run_build` and the engine
     export command; `tools/dev/export` denied, KI-030), A-043 (supersedes A-029: verified from the list of
     stored files), A-044 (supersedes the cost part of A-032: result of report section 11.5; focus part
     unverified), A-045 (supersedes A-034: `OS.is_debug_build()` false in the release build, 35 result files);
     the old rows only gain "superseded by A-0nn".
  3. `docs/DEVELOPMENT_STATUS.md`: one row in "Phase 00 task log"; "Last updated"; the Phase 00 summary cell
     (task 7 done, baseline measured on greybox only); the "Export templates" environment row; the risk
     bullet "Only an editor build can be run by workers".
  4. Closing checks, logged as COMMANDS.md **section 17** (the report cites that number): `tools/dev/import`,
     `tools/dev/run_tests`, `check_runs.gd` (expect `DOCUMENT_CHECK report table_rows=172 found_unchanged=172`),
     `git diff HEAD -- project.godot` (must print nothing), `git status --short`; remove the marker
     `<!-- LOG-CONTINUES -->`; final handover; structured output (status complete; propose the follow-up task
     for KI-026).

### Session 5, checkpoint 16 (supervisor message: context at 65 %)
- State on disk is exactly that of checkpoint 15: nothing was edited since. No file is half-edited.
- In progress: next action 1 of checkpoint 15 (`docs/BENCHMARKING.md`). Facts needed for it without reading
  anything again: the status paragraph is lines 6 to 9 ("**Status.** The instrument exists and is tested.
  **No baseline has been measured with it yet** ..."); section 5.3 ends with the bullet "`--run-kind` is a
  label ..."; the last bullet of section 11 begins "All runs so far were made on one machine with the editor
  build."; section 12 runs from "## 12. Exported builds" to just before "## 13. The five steps"; section 9
  says "task `00-performance-baseline` writes the measured budgets as a file of this format" (add the file
  name `resources/benchmark/budget_phase00_greybox_scene.json`); section 14 is the file table (add that file).
- If this session ends before the closing checks: the task is **partial** only because of next actions 1 to
  4 of checkpoint 15; every measurement, the budgets document, the budget file, the report and
  `docs/KNOWN_ISSUES.md` are complete and verified.

### Session 5, checkpoint 17: all documents are written; only the closing checks remain
- **Done:** next actions 1 to 3 of checkpoint 15. `docs/BENCHMARKING.md` (status paragraph, section 5.3
  bullet, three new limits in section 11, section 9 and 14 name the budget file, section 12 rewritten with a
  table of what was verified and a seven-step procedure); `docs/TECHNICAL_PLAN.md` (A-012, A-029, A-032,
  A-034 marked superseded; new rows A-042 to A-045; new entry TD-027 before section 3);
  `docs/DEVELOPMENT_STATUS.md` (task-log row of this task, "Last updated", Phase 00 summary cell, export
  templates row, risk bullet).
- **Exact next action:** next action 4 of checkpoint 15 (closing checks, logged as COMMANDS.md section 17;
  remove the marker `<!-- LOG-CONTINUES -->`). The task-log row of `docs/DEVELOPMENT_STATUS.md` already
  states the expected results (`TESTS_SUMMARY suites=13 tests=139 failed=0`, `DOCUMENT_CHECK report
  table_rows=172 found_unchanged=172`, empty diff of `project.godot`): correct the row if a closing check
  says otherwise.

### End of session 5 (returned status partial on the supervisor's 75 % context message)
- **Every deliverable is written.** What is left is four commands and their log entries.
- COMMANDS.md now has section 17: 17.1 (the run of `check_runs.gd` after the report was written: exit 0,
  `DOCUMENT_CHECK report table_rows=172 found_unchanged=172`, `CHECK_RUNS_OK`) and 17.2 (closing checks:
  `tools/dev/import` ran in session 5 with exit 0 and is logged). The file still ends with
  `<!-- LOG-CONTINUES -->`, directly after the sentence "Not run yet; the next session runs them and appends
  them to this section".
- **Exact next actions for session 6 (small; read only this handover, nothing else is needed):**
  1. Run, each as its own call: `tools/dev/run_tests` (expect exit 0, `TESTS_SUMMARY suites=13 tests=139
     failed=0`); `tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd`
     (expect exit 0, `DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48`, `DOCUMENT_CHECK report
     table_rows=172 found_unchanged=172`, `RUN_INTEGRITY files=113 ... problems=0 log_result_lines=113/113
     log_commands=113/113`, `CHECK_RUNS_OK`); `git diff HEAD -- project.godot` (must print nothing);
     `git status --short`.
  2. Append the four commands with their real output to COMMANDS.md section 17.2 by replacing the sentence
     "Session 5 ended here ... `git status --short`." and the marker; **remove the marker**
     `<!-- LOG-CONTINUES -->` (the log is then finished). Do not paste any `BENCH_RESULT` line or run command
     into the log: `check_runs.gd` requires each to stand exactly once.
  3. If a check differs from what the task-log row of `docs/DEVELOPMENT_STATUS.md` states (tests 139, report
     rows 172, empty diff of `project.godot`), correct the row and say so in the log. If `check_runs.gd`
     reports a missing row, a table row of a document was damaged: copy it again from `EV/tables.md`.
  4. Return the structured output with status **complete**. Propose one follow-up task (KI-026): a boot
     argument of the main scene, or another recorded way, that starts the benchmark scene in an exported
     build without a hand-written `override.cfg` (scope `scripts/boot/**`, `tests/boot/**`,
     `docs/BENCHMARKING.md`; acceptance: `tools/dev/run_build` starts the benchmark scene of a fresh export
     with no file written into `builds/` by hand, a test covers the argument, section 12 is updated).
- Not run in session 5: `tools/dev/run_tests` (no file under `tests/`, `scripts/`, `scenes/` or `resources/`
  changed in sessions 4 and 5; last run in session 3: exit 0, 139 tests) and `git diff HEAD -- project.godot`
  (`git status --short` at the start of session 5 listed no change of `project.godot`).
- Files of session 5: `docs/PERFORMANCE_REPORT.md` (new), `docs/KNOWN_ISSUES.md`, `docs/BENCHMARKING.md`,
  `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_STATUS.md`, `EV/COMMANDS.md` (sections 16 and 17),
  `EV/capture_diff.gd` (new), `EV/captures/difference_setting_off_against_on.png` (new), `EV/tables.md`
  (rewritten by the check script with the same content), this handover.

### Session 6, checkpoint 18 (supervisor message: context at 65 %): everything is done and logged
- **The four closing checks of "End of session 5" were run on the tree as session 5 left it and passed**
  (`tools/dev/import` exit 0; `tools/dev/run_tests` exit 0 with 13 suites and 139 tests; `check_runs.gd` exit 0
  with `DOCUMENT_CHECK budgets 48/48`, `report 172/172`, `RUN_INTEGRITY files=113 ... problems=0`,
  `CHECK_RUNS_OK`; `git diff HEAD -- project.godot` printed nothing). Logged as COMMANDS.md section 17.3.
- **Added in session 6:** `tests/benchmark/test_bench_export.gd` (three tests; `tools/dev/import` wrote its
  `.uid` file): `export_presets.cfg` holds exactly one preset named `Windows Desktop` with an export path that
  is empty or in `builds/`, and no absolute path, user folder, e-mail address or filled credential key. A
  control (two made-up values written into `export_presets.cfg` by hand) made it fail with exit 1; the two
  values were taken back and the file read again (the same 34 lines as before). Logged as section 17.4.
- **Corrected in session 6** (section 17.5; no measured value and no table row changed):
  `docs/BENCHMARKING.md` section 8 (72 tests in six suites; `test_bench_tools.gd` has 13; row of the new suite),
  section 12 step 1 and section 14; `docs/TECHNICAL_PLAN.md` TD-027 decision item 1 (the suite);
  `docs/PERFORMANCE_REPORT.md` section 1 (exact list of uncommitted files) and 11.1 (the suite);
  `docs/DEVELOPMENT_STATUS.md` (task-log row: `suites=14 tests=142`, the suite and its command; summary cell
  of the game content; environment row of processor and memory).
- **Closing checks on the final tree, all passed** (section 17.6): `tools/dev/import` exit 0;
  `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=14 tests=142 failed=0`; `check_runs.gd` exit 0,
  `DOCUMENT_CHECK budgets table_rows=48 found_unchanged=48`, `DOCUMENT_CHECK report table_rows=172
  found_unchanged=172`, `RUN_INTEGRITY files=113 editor=78 exported=35 problems=0 log_result_lines=113/113
  log_commands=113/113`, `CHECK_RUNS_OK`; `git diff HEAD -- project.godot` printed nothing;
  `git status --short` lists only the supervisor's three ledger files and paths inside the write scope
  (new since session 5: `tests/benchmark/test_bench_export.gd` and its `.uid`).
- **COMMANDS.md is finished:** sections 17.3 to 17.6 are written and the marker `<!-- LOG-CONTINUES -->` is
  removed. The log ends with section 17.6.
- Not done, by decision: `tools/dev/export` was not tried again (its call was denied in session 4; a denied
  call is final). `builds/override.cfg` holds the main-scene setting only.
- **Confirmation after the log was closed (done, not quoted in the log):**
  `tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/check_runs.gd`
  was run once more after section 17.6 was written: exit 0, the same output as in 17.6
  (`log_result_lines=113/113 log_commands=113/113`, `CHECK_RUNS_OK`); the log holds no marker any more.
- **Exact next action:** none. The session returns the structured output with status **complete** and the
  follow-up proposal for KI-026 (see "End of session 5", item 4). If a later session finds this handover and
  the task is still open: nothing is half-edited; run the five closing commands of section 17.6 again and
  return complete.

## Next actions, in order (a fresh session can do all of them)
**Superseded: every step of the list below is DONE, and so are the closing checks (session 6, checkpoint 18
above). Nothing is open.**
0. **Start here (session 4):** read this handover and `EV/tables.md` only. Remaining work:
   a. `docs/PERFORMANCE_REPORT.md` with the outline above; copy the rows of T1 to T17 verbatim (header and
      rule rows too), then run `check_runs.gd`: `DOCUMENT_CHECK report` must show every row found.
   b. `docs/KNOWN_ISSUES.md`: KI-001 and KI-002 resolved by D-022 plus this export (with the limits: scene
      path refused, `override.cfg`, static memory 0 in release); KI-019 cost not isolated; new entries for
      the 2.1 s cold first frame of the exported build and for the missing boot argument.
   c. `docs/BENCHMARKING.md`: status line at the top; section 12 rewritten to what the export showed
      (command form without scene path, `override.cfg` content, `--out=results/<file>.json`, copy script).
   d. `docs/TECHNICAL_PLAN.md`: new rows A-042 to A-044 that supersede A-012 (export and run work for a
      worker), A-029 (`.gdignore` folders are left out: verified from the "Storing File" list) and A-034
      (`OS.is_debug_build()` false in the release build: verified); old rows only gain "superseded by".
   e. `docs/DEVELOPMENT_STATUS.md`: one row in the "Phase 00 task log" table.
   f. Step 7 below (closing checks), remove the log marker, open the three captures once.
1. DONE (copy script).
2. DONE (index of `bench_exported`).
3. Index: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench` (log it).
4. Write `EV/check_runs.gd` (pattern: `development/autonomy/evidence/00-renderer-selection/check_runs.gd`):
   integrity of every run (forward_plus/d3d12, viewport, VSync disabled, max_fps 0, seed, 5 s + 20 s, valid,
   focus, memory under the 8 GiB safety stop), no overlap from `run.started_utc`, every command and
   `BENCH_RESULT` line exactly once in COMMANDS.md, and the tables for the two documents (`EV/tables.md`:
   layers, profiles with cold runs apart, 720p/1080p, proxy, density sweep at both scales, the counts at
   density 4 beside density 1 for the budgets); later it checks that every table row stands unchanged in the
   documents.
5. Budget file `resources/benchmark/budget_phase00_greybox_scene.json` (schema `fourward.benchmark.budget/1`;
   limits = the values of the runs at density 4: `frame_time_ms.p99` max 4.165, `render_counts.draw_calls.max`,
   `render_counts.primitives.max`, `render_counts.objects.max`, `composition.distinct_materials`,
   `composition.mesh_surfaces`, `memory.texture_bytes.max`, `memory.video_bytes.max` (scale 1.0 values),
   `composition.lights`, `composition.shadow_casting_lights`, `composition.particle_emitters`,
   `composition.particle_count`, `nodes.count.max`, `colliders.collision_shapes`, `colliders.physics_bodies`),
   then `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/00-performance-baseline/bench/quality_high_warm3.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json`
   (log command and output). Add a test in `tests/benchmark/test_bench_tools.gd` that the file loads and is
   provisional.
6. Documents: `docs/PERFORMANCE_BUDGETS.md` (items a to g of the task), `docs/PERFORMANCE_REPORT.md` (first
   dated entry, commit `6642d28b538f9547ae8e7031bd4db47acf7cea5e` plus the note on uncommitted task files),
   `docs/KNOWN_ISSUES.md` (KI-001 and KI-002 resolved by D-022 and this export; KI-019 cost not isolated),
   `docs/BENCHMARKING.md` (status line at the top; section 12 with what the export showed),
   `docs/TECHNICAL_PLAN.md` (A-012, A-029, A-034 results as new rows, never rewriting old ones),
   `docs/DEVELOPMENT_STATUS.md` (one row in the "Phase 00 task log").
7. Closing checks, all logged: `tools/dev/import`, `tools/dev/run_tests`, `git diff HEAD -- project.godot`
   (must be empty), `git status --short`; open the three captures once.

## Open problems
None. No run failed, none was invalid.
