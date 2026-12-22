# Handover: 00-benchmark-harness

## Goal
Build the benchmark harness: `res://scenes/benchmark/benchmark.tscn` (seeded greybox stress corridor with the
layers `track,facades,crowd,skyline,train,racers,fx`), code in `scripts/benchmark/`, data in
`resources/benchmark/`, tools in `scripts/benchmark/tools/`, tests in `tests/benchmark/`,
`docs/BENCHMARKING.md`, evidence in `development/autonomy/evidence/00-benchmark-harness/`.

## State (session 2, started 2026-12-22)
- Session 1 left nothing on disk (cut off by the usage limit before any write). Session 2 starts from zero.
- Nothing written yet except this file.

## Next action
1. Read the required documents (PHASE_00 section 7.4, TECHNICAL_PLAN, ARCHITECTURE, TESTING_GUIDE,
   ART_ASSET_PLAN "Stress-scene composition estimate", pack 09/01/05, MASTER section 6).
2. Write `scripts/benchmark/` pure-logic modules first (args, stats, composition spec), then tests, then the
   scene, then the tools, then the documents and evidence.
