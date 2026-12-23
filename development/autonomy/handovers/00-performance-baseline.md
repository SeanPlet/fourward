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

## Next actions, in order (a fresh session can do all of them)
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
