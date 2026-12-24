# Latency results of task 01-input-latency-tick-rate

Gate criterion G2 by the definitions L1 to L3 of `docs/plans/PHASE_01.md` section 4.2; the instrument is
`docs/BENCHMARKING.md` section 15; the decision is TD-041 of `docs/TECHNICAL_PLAN.md`. Every command and its
printed line is in `../COMMANDS.md`. All runs: reference PC (i7-8700K, RTX 3080 Ti, Windows 10 19045),
window 1920x1080 on a 2560x1440 screen, VSync disabled by the instrument, presses injected from a second
thread at seeded times (no allowance: `../COMMANDS.md` section 2), default seed 20261224, 300 complete
presses requested per run.

File names: `<build>_<rate>tps_<cap>[_r2].json`, build `editor` (the pinned editor binary, a debug build)
or `export` (the exported release build `builds/fourward_latency/fourward_latency.exe`, copied byte for byte
by `../copy_exported_results.gd`); cap `cap120`, `cap60` or `uncapped`. `_r2` is a second run of the same
condition with the same seed. The columns below are read from the files by
`../latency_summary.gd -- --markdown` (its output is in `../COMMANDS.md`); p50 to max are of
`total_with_allowance`, the injection to the end of drawing of the first frame that shows the response.

**Only the exported release build at frame cap 120 is judged against L3** (p99 at most 33.3 ms); every
other condition is recorded without a target (plan section 4.2).

TABLES_FOLLOW
