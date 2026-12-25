# 01-performance-baseline: commands and their real output

Task `01-performance-baseline` (Phase 01, task 11 of `docs/plans/PHASE_01.md`). Every command is run from the
repository root, one per tool call, one rendered run at a time; the exit status is 0 unless stated. Long
outputs are shortened only where `...` stands, and never inside a `BENCH_RESULT` line.

## Session 1 (2026-12-25)

Repository HEAD `e98fd6108978` on `dev/fourward-autonomy`. Working tree at the start: only the three
supervisor ledgers were modified (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`).

### 1.1 The per-race record (harness addition, before any export)

The harness recorded no per-race data (only `simulation.races` and the `growth` windows). Additive change,
no existing path changes its meaning (TD-014 item 4):

- `scripts/benchmark/bench_corridor.gd`: `races_begun()` (0 for the greybox corridor).
- `scripts/benchmark/bench_stress_actors.gd`, `bench_stress_corridor.gd`: `races_begun()` (the races begun
  since the build, the race of the build counted).
- `scripts/benchmark/benchmark.gd`: after each `advance_to` of the warm-up and the measured interval it notes a
  race that began; at the start of the measured interval it notes the race in progress (`from_start` true only
  if that race began at or after the start of the interval); the result gains the key `races` when a race was
  noted (stress corridor only).
- `scripts/benchmark/bench_recorder.gd`: `note_race_start`, the race index of every snapshot, `races_record()`
  (per race: frames, seconds, the frame-time statistics of `docs/BENCHMARKING.md` section 3.2 over its
  samples, its first frame, the longest frame that begins inside its first 1.0 s, snapshots, largest and last
  snapshot of static memory, video memory, nodes and objects; `complete` when it began at or after the start
  of the interval and a later race began inside it; growth from the first to the last complete race).
- `tests/benchmark/test_bench_races.gd` (3 tests, hand-computed frames and windows).

`tools/dev/import` — exit 0. Output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`,
`first_scan_filesystem` `[ DONE ]`, `update_scripts_classes` with `BenchCorridor`, `BenchRecorder`,
`BenchStressActors`, `BenchStressCorridor` `[ DONE ]`, `loading_editor_layout` `[ DONE ]`. No `SCRIPT ERROR:`
or `Parse Error:` line.

`tools/dev/run_tests -- --filter=tests/benchmark` — exit 0:

```
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=6107 since_engine_start_msec=6297
TESTS_INFO passed=102 skipped=0 engine_warnings=0 filter=tests/benchmark
TESTS_SUMMARY suites=11 tests=102 failed=0
```
