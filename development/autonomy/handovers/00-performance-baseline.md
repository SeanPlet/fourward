# Handover: 00-performance-baseline

## Goal
Measure the Phase 00 baseline on Forward+ on D3D12 (greybox corridor, reference PC), write
`docs/PERFORMANCE_BUDGETS.md`, the first entry of `docs/PERFORMANCE_REPORT.md`, the machine-readable budget
file in `resources/benchmark/`, and make the exported-build status a fact.

## Checkpoint 2 (session 2, after 55 runs) — read this first
- COMMANDS.md now holds sections 1, 2, 3.1 (quality) and 3.2 (layers, 21 runs, quoted from the tool output).
- Measured since, all exit 0 and `valid=true`, **not yet in COMMANDS.md** (section 3.3 is the next edit; if the
  session ends first, a log entry made from the result files must say so):
  `res_720p_warm1..3` (p99 1.866, 1.945, 1.949), `proxy_representative_scale2_warm1..3` (3.791, 3.839, 3.839),
  `proxy_heavy_scale2_warm1..3` (3.936, 3.914, 3.936), `heavy_scale1_warm1..3` (1.999, 2.278, 2.281),
  `density_0p5_scale1_warm1..3` (1.901, 1.770, 1.856), `density_2_scale1_warm1..3` (2.330, 1.984, 2.390),
  `density_4_scale1_warm1..3` (2.318, 2.647, 2.255).
- Observed: representative at `--density=2` has the composition hash of the heavy preset (`d3e12cf57f9d`);
  the two are still two configurations for the index (the preset name differs).
- Still to run: `density_{8,16,32,64}_scale1_warm1..3` until the warm median p99 is above 4.165 ms;
  `density_{0p5,2,4,8,...}_scale2_warm1..3` (`--render-scale=2.0`) by the same rule (density 1 at scale 2.0 is
  `proxy_representative_scale2_*`, median 3.839 ms, inside); then `baseline_repeat_warm1..3`.
- Everything under "After the runs" below is still open.

## State (session 2, 2026-12-23, checkpoint after the layer block)
Session 1 left nothing on disk. Everything below is from session 2. Repository HEAD `6642d28b538f9547ae8e7031bd4db47acf7cea5e`.

Done:
- `docs/TECHNICAL_PLAN.md`: row **A-041** appended (one half of 8.33 ms reserved; unreserved share 4.165 ms).
- `development/autonomy/evidence/00-performance-baseline/COMMANDS.md`: sections 1 (starting state), 2 (the
  rules fixed before the measurements: share, recommended-profile rule, sweep points, safety stops, budget
  density, aggregation, order) and 3.1 (quality block, 13 runs, quoted in full). The file ends with the
  marker `<!-- LOG-CONTINUES -->`; new sections are appended by replacing that marker.
- 34 valid runs in `development/autonomy/evidence/00-performance-baseline/bench/` (all exit 0, all
  `valid=true`, renderer forward_plus/d3d12, 1920x1080):
  - `quality_{high,medium,low}_cold1` and `_warm1..3` (12 + the first cold run = 13; logged);
  - `layers_{1_track,2_facades,3_crowd,4_skyline,5_train,6_racers,7_fx}_warm1..3` (21; **measured but not
    yet written into COMMANDS.md**: if this session ends before that, the `BENCH_RESULT` lines exist only in
    the result files, and a log entry made from the files must say so).
- Captures of the three profiles: `captures/quality_{high,medium,low}.png` (not opened yet).
- Recommended profile by rule 3: `high` (warm p99 medians: high 2.110, medium 1.809, low 1.800 ms).

## Command form of a run
`tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync [--clear-shader-cache] -- --preset=representative [--layers=...] [--density=D] [--render-scale=2.0] --quality=high --seed=20261222 --warmup=5 --duration=20 --run-kind=warm --label=<name> --out=res://development/autonomy/evidence/00-performance-baseline/bench/<name>.json`
Several Bash calls in one tool block run one after the other (26 to 27 s apart by `run.started_utc`).

## Remaining run plan (names fixed)
1. `res_720p_warm1..3`: `--resolution 1280x720`, representative, high.
2. Proxy: `proxy_representative_scale2_warm1..3` (`--render-scale=2.0`), `proxy_heavy_scale2_warm1..3`
   (`--preset=heavy --render-scale=2.0`), `heavy_scale1_warm1..3` (`--preset=heavy`, for the comparison).
3. Density sweep, high profile: `density_<0p5|2|4|8|16|32|64>_scale1_warm1..3`, then
   `density_<...>_scale2_warm1..3`; each scale stops at the first point whose warm median p99 is above
   4.165 ms or at a safety stop of log section 2 item 5. Density 1 is the baseline / the proxy configuration.
4. `baseline_repeat_warm1..3` at the very end (same configuration as `quality_high_warm*` and
   `layers_7_fx_warm*`; all nine are one configuration and are aggregated together).

## After the runs
- Index: `tools/dev/godot --headless -s res://scripts/benchmark/tools/index_results.gd -- --dir=res://development/autonomy/evidence/00-performance-baseline/bench`
- Write `check_runs.gd` in the evidence folder (pattern: the one of `00-renderer-selection`): integrity of
  every run, no overlap, log quotes, tables for the two documents (`tables.md`).
- Budget file `resources/benchmark/budget_phase00_greybox_scene.json` + comparison tool run
  (`compare_results.gd -- --result=<a representative warm run> --budget=<file>`).
- Export: write empty `builds/.gdignore`, `export_presets.cfg` (one preset `Windows Desktop`), run
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_bench.exe`, keep the output
  in `export_attempt.log`; then `tools/dev/export release "Windows Desktop" fourward_bench` and benchmark
  runs through `tools/dev/run_build` (D-022) with `--out=builds/fourward_bench/results/<file>.json`, copied
  into the evidence folder by a script. `git diff HEAD -- project.godot` must be empty at the end.
- Documents: `docs/PERFORMANCE_BUDGETS.md`, `docs/PERFORMANCE_REPORT.md`, `docs/KNOWN_ISSUES.md` (KI-001,
  KI-002 and the outcome), `docs/BENCHMARKING.md` (status line, section 12 if the procedure changed),
  `docs/DEVELOPMENT_STATUS.md` (one row in the Phase 00 task log).
- Closing checks: `tools/dev/import`, `tools/dev/run_tests`, both logged.

## Open problems
None so far. No run failed, none was invalid.

## Exact next action
Append section 3.2 (the 21 layer runs, from the tool output of this session) to COMMANDS.md, then run step 1
of the remaining run plan.
