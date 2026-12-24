# Handover: 01-input-latency-tick-rate

## Goal
Plan section 4.2 (L1 to L3) of `docs/plans/PHASE_01.md`: latency instrument in the tools layer (beside the
benchmark harness, NOT the debug module), twelve conditions (60/120 tps x cap 120/60/uncapped x editor /
exported release) with >= 300 seeded injections each at 1920x1080 VSync off, first export of Phase 01
(`tools/dev/export` tried once, KI-030), boot hand-over verified in the exported build (race, latency
target, `--run=benchmark`, no override.cfg; KI-026), tick-rate TD entry, A-rows superseding A-024 and A-025,
step cost and restore+replay cost inside rendered frames on the exported build, rounding table, debug
read-out (tunables in seconds and effective ticks, frame statistics; debug builds only).

## State (session 2, 2026-12-24, at the first supervisor checkpoint)
- Session 1: `LatencyArgs`, `LatencyStats` + suites (see COMMANDS.md 1.x). Default run was 54.8 s of 60 s.
- Session 2 done:
  - Experiment run and logged (COMMANDS.md section 2): thread injection works (60/60 arrive on the main
    thread in the next frame, phase spread over all tenths); main-thread injection always waits a whole
    frame. Decision: inject from a thread, no allowance (main mode keeps the labelled allowance).
  - `GameManager.simulation_config_override` (scripts/app/game_manager.gd), used by the instrument.
  - `scripts/benchmark/latency_injector.gd` (`LatencyInjector`: thread + semaphore, `schedule(event,
    at_usec)`, static `inject_now`, metas `latency_inject_usec` / `latency_sample`).
  - `scripts/benchmark/latency_cost.gd` (`LatencyCost`: four-racer side race clean_01/05/07/09, timed step
    + restore + replay of `max_replay_ticks`, hash check, shares of the 8333 us frame).
  - `scripts/benchmark/latency_probe.gd` + `scenes/benchmark/latency_probe.tscn` (`LatencyProbe`,
    priority -20, runs the shell embedded with debug off, ArrivalRecorder last in tree, post-draw
    signature [lateral, height, clip, low], result schema `fourward.latency.result/1`,
    `--mode=cost`). `LatencyArgs` gained `--mode=<latency|cost>` and `--cost-frames=<60..100000>`
    (NOT yet covered by test_latency_args: add a check).
  - Boot target `latency` in `RUN_TARGETS` (scripts/boot/boot.gd); tests/boot: KNOWN_TARGETS updated, two
    new tests (rate of the argument + data unchanged + no debug module + max_fps restored; refused arg).
    `tools/dev/run_tests -- --filter=tests/boot`: 17 tests, 0 failed. `tools/dev/import` clean.
  - Trial (editor, 60 tps, cap 120, 20 presses): works; p50 7.2 ms, p99 17.6 ms, 0 L2 exceptions,
    lost 0 doubled 0; file `evidence/.../latency/trials/trial_01.json` (keep as trial, not a condition).
- After checkpoint 1 (written, NOT yet imported or tested):
  - tests/benchmark/test_latency_args.gd: checks for `--mode`, `--cost-frames` (defaults, read, limits,
    refused forms).
  - `scripts/debug/state_readout.gd` (`StateReadout`, CanvasLayer 90, hidden; `attach(context)`,
    `watch(screen)`, `refresh()`, `get_text()`, `compose_text()`, static `duration_rows(movement,
    params)` and `frame_line(frame_usec)`; DURATIONS dict seconds-name -> ticks-name).
  - `scripts/debug/debug_tools.gd`: creates the read-out in `attach`, F4 toggles it,
    `set_state_readout_visible`, `is_state_readout_visible`, `get_state_readout`, `watch` on screen change.
  - R9 (tests/architecture): tests may NOT name `StateReadout`/`DebugTools`; reach them with `call` only.
- NOT done yet: read-out test (tests/debug/test_state_readout.gd, one shell with
  `debug_build_check = func() -> bool: return true`, use `call`: rows at the active rate equal
  `seconds_to_ticks`, text holds each tunable, a refresh leaves the state hash unchanged; shell with false
  has no debug_tools); a tiny pure test of `LatencyProbe.action_started/is_calm/headline` and
  `LatencyCost.summarize`; import + full default run with timing; 12 condition runs; export; cost runs;
  INDEX.md; docs/registers; rounding table; COMMANDS.md sections for session 2 builds and runs.

## Facts gathered (do not re-read; use these)
- Registers: last TD is **TD-040**, last A is **A-050**, last KI is **KI-055**. A-024 is already superseded by
  A-049 (headless editor numbers only); A-025 is not superseded. New entries planned: TD-041 (tick rate),
  TD-042 (exported-build hand-over replaces the override.cfg step of TD-027; note on TD-027 and TD-036),
  A-051 (supersedes A-024/A-049: cost inside rendered frames, exported build), A-052 (supersedes A-025).
- `SimulationConfig` data `resources/movement/simulation_config.tres`: 60 / 4 / 30.
  `seconds_to_ticks = max(1, roundi(s * tps))`. MovementConfig seconds: lane_change 0.16, slide 0.7,
  jump_buffer 0.10, coyote 0.08, minor 0.35, major 1.2, fall 1.5, protection 0.75, jump_air 0.6,
  slide_buffer 0.10 (MovementParams holds the effective ticks; debug read-out reads `get_params()`).
- Screen 2560x1440 @165 Hz, window 1920x1080 windowed; i7-8700K, RTX 3080 Ti.
- R9: no script outside `scripts/debug` may name a debug class. Debug module `scripts/debug/debug_tools.gd`
  (`attach(context)`, F3 collision display), suite `tests/debug/test_collision_display.gd`.
- Exported builds: relative `--out` resolves against the exe folder; copy byte for byte with an evidence
  script like `development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd`.
  `tools/dev/export` was denied to 00-performance-baseline (KI-030); fallback A-042:
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/<name>.exe`.
- Docs to update at the end: BENCHMARKING.md section 12 (+ new section 15 "The latency instrument", section
  14 files), TECHNICAL_PLAN (entries above), KNOWN_ISSUES (KI-026 resolve, KI-030 update/resolve, KI-043
  note; header note + count), ARCHITECTURE (rows Boot, Benchmark harness, Debug tools of section 5; section
  2.3 Boot; table of new classes), DEVELOPMENT_STATUS (Phase 01 task log row), TESTING_GUIDE (target
  `latency`).

## State at checkpoint 3 (session 2)
- Read-out + both new suites written and passing; full default run 54.76 s, 82 suites, 679 tests; only
  failure was 3 lines > 100 columns (fixed; hygiene suite re-run green). Logged in COMMANDS.md section 3.
  The full default run must be repeated at the end (after the last code change).
- Instrument change after the first runs: samples now also hold `scheduled_tick`, `mode_at_edge`,
  `recovery_at_edge` and a note when the racer was not calm when the edge tick began.
- Condition runs so far (editor binary, files in evidence latency/):
  - `editor_60tps_cap120.json` (old instrument version): valid, 300, p50 9.722 p95 17.442 p99 18.021 max
    18.511, 0 L2 exceptions. -> re-run as `_r2` with the new version, keep both.
  - `editor_60tps_cap60.json` (old version): valid, p50 9.22 p95 17.017 p99 18.223 max 18.499, 2 L2
    exceptions (idx 215 slide, 250 lane_right: edge in the right tick, action did not start, drawn racer
    changed before: the racer fell/left the ground during the injection delay).
  - `editor_60tps_cap60_r2.json` (new version): valid, p50 12.984 p95 29.979 p99 34.181 max 34.345, 3 L2
    exceptions (not yet inspected). Cap 60 at 60 tps depends on how the frame clock and the tick clock
    line up in a run (0/2 ticks per frame -> one more frame); recorded only, no target.
- Remaining editor runs: 60 tps cap120 r2, 60 tps uncapped, 120 tps cap120, 120 cap60, 120 uncapped.
- `_r2` exceptions inspected: all three `recovery MINOR` at the edge tick (hit during the injection delay;
  01 starts no action in a recovery). Logged in COMMANDS.md section 4.
- `development/autonomy/evidence/01-input-latency-tick-rate/latency_summary.gd` (headless; one SUMMARY
  line per result file + LAGS per action) gives the INDEX rows. Output logged in COMMANDS.md section 4.
- OPEN FINDING (end of session 2): in `editor_60tps_cap60_r2` the lane changes alone are drawn one frame
  after the start tick in 91 of 143 presses (jumps/slides: always the same frame; first cap-60 run and
  cap-120 run: never). Hypothesis, unverified: with cap 60 (frame limiter 1000000/60 = 16666 us) and
  60 tps (16666.67 us) the accumulator phase barely drifts during a run, so the interpolation fraction of
  the start frame is the same all run long; a lane change shows only through
  `lerpf(prev.lateral, cur.lateral, fraction)` (racer_stand_in.gd show_motion), so with fraction ~0 the
  start frame draws (nearly) the old lateral. But an exact float compare should still see f > 0; so
  either f is exactly 0 in those frames or something else holds. NEXT: record in each sample the
  interpolation fraction of the start frame (`driver.get_interpolation_fraction()` in `_on_frame_post_draw`
  when `start_frame == _frame_index`, e.g. `fraction_at_start`) and the drawn lateral before/after, run a
  short trial at cap 60 (e.g. `--injections=60`) and decide. This is presentation (interpolation), not the
  input path: edge and start ticks are right (L2 holds). Consider whether the binding condition (export,
  cap 120) needs repeated runs to cover the run-to-run phase; report every run, never pick the best.

## Next action
1. (done in session 2: suites written and green; the "NOT done yet" list above is outdated for the two
   suites.) Resolve the OPEN FINDING above (fraction at the start frame), then
2. editor runs in this order, file names `latency/editor_<rate>tps_<cap120|cap60|uncapped>[_r2].json`:
   60/cap120 `_r2`, 60/uncapped, 120/cap120, 120/cap60, 120/uncapped (each ~4 min; `--max-seconds=560`).
3. Editor runs, 6 conditions, e.g.
   `tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=120 --label=editor_60tps_cap120 --out=res://development/autonomy/evidence/01-input-latency-tick-rate/latency/editor_60tps_cap120.json`
4. Export (try `tools/dev/export release "Windows Desktop" fourward_latency` once), exported runs with
   `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 -- --run=latency ... --out=results/<file>.json`,
   copy script, cost runs at 60 and 120 (`--mode=cost`), hand-over checks (race, latency, benchmark).
5. INDEX.md, registers, docs; `git diff HEAD -- project.godot export_presets.cfg` must be empty.
