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

## Session 3 (2026-12-24)
- Instrument: samples now hold `start_fraction` / `drawn_fraction` (interpolation fraction of the start and
  drawn frames, from the frame ring); `frames` holds `race_frames_drawn`, `race_frames_at_fraction_zero`.
  `latency_summary.gd` prints a FRACTION line (lane lags by start fraction == 0 / > 0); `-- --folder=trials/`.
  Imported clean.
- Trial `latency/trials/trial_02_cap60_fraction.json` (editor, 60 tps, cap 60, 60 presses): p99 17.922,
  lane lags all 0, no frame at fraction 0, start fraction drifts 0.228 -> 0.135 over the run (frames ~0.6 us
  shorter than the tick: Engine.max_fps 60 limits to 16666 us, tick 16666.67 us). The one-frame lane lag
  of `_r2` is not reproduced; explanation stays: at fraction exactly 0 show_motion draws the previous tick
  (lateral unchanged), clips (jump/slide) follow the current state at once. Check the FRACTION lines of the
  new runs for lag-1 lane presses with start_fraction == 0.
- `editor_60tps_cap120_r2.json`: valid, p50 11.721 p95 22.789 p99 24.929 max 26.024, 0 L2 exc. FINDING
  CONFIRMED: all 83 lane presses with start_fraction == 0 drawn 1 frame late, all 53 with > 0 in the start
  frame; 8615/23005 race frames at fraction 0. Logged in COMMANDS.md section 5.2 (explanation: TD-002 item
  4 interpolation delay; presentation, not input path).
- Instrument then gained `frames.process_delta` (most frequent `_process` deltas, full precision; to show
  whether the engine passes exact repeated deltas). Import clean; test_latency_probe 3/3.
- `editor_60tps_uncapped.json`: valid, p50 8.341 p95 17.249 p99 17.729 max 17.896, 0 L2 exc; most
  frequent `_process` delta exactly 1/720 s (2855 of 226806 frames), others whole microseconds (logged
  COMMANDS.md section 6).
- `editor_120tps_cap120.json`: valid, p50 5.903 p95 9.387 p99 9.797 max 10.002, 1 L2 exc (idx 117,
  recovery MINOR at edge; logged COMMANDS.md 6).
- `editor_120tps_cap60.json`: valid, p50 9.235 p95 17.287 p99 18.042 max 18.292, 3 L2 exc (all recovery
  MINOR at edge; logged COMMANDS.md 6). `editor_120tps_uncapped` RUNNING (background) after that.
- ALL SIX EDITOR CONDITIONS DONE (`editor_120tps_uncapped.json`: p99 9.932, 0 exc). Import + benchmark
  suites green (87). `tools/dev/export` DENIED (logged COMMANDS.md 7.1). Fallback export OK into
  `builds/fourward_latency/fourward_latency.exe` (+ .pck; README.txt written to create the folder); full
  export log persisted outside the repo, read denied (logged 7.2). `git diff HEAD -- project.godot
  export_presets.cfg` empty. Exported run `export_60tps_cap120` started (background); next: `_r2`, then
  120 cap120 + `_r2`, 60/120 cap60 + uncapped, cost x2 (`--mode=cost --cost-frames=3000`), hand-over
  race + benchmark, copy script, summary --markdown + --pool.
- PLACEHOLDERS left in docs/TECHNICAL_PLAN.md that MUST be replaced: `TD041_FOLLOWS` (write TD-041 there)
  and `TD042_VERIFICATION` (inside TD-042: the hand-over commands and outputs of the exported build).
  TD-042 is otherwise written; notes on TD-002, TD-027, A-025 (-> A-052), A-049 (-> A-051) are written;
  A-051 and A-052 rows themselves are NOT yet written (append after A-050).
  `latency/INDEX.md` placeholder `TABLES_FOLLOW`.
- Session 3 edits not yet imported/tested: `latency_args.gd` (local `mode` -> `chosen_inject`, no
  behaviour change). Run `tools/dev/import` + `tools/dev/run_tests -- --filter=tests/benchmark` before
  the export.
- KNOWN_ISSUES already edited: KI-007 sentence (instrument; unverified device/OS/display/feel) and NEW
  KI-056 (lane change drawn one frame later at fraction 0) in section C. Header note + count (now 56
  entries) still to write; KI-026/KI-030 after the export.
- `latency/INDEX.md` written with the method text; the placeholder line `TABLES_FOLLOW` must be replaced
  by the output of `latency_summary.gd -- --markdown` (+ pooled lines `-- --pool=a.json,b.json`).
- COMMANDS.md section 6 holds the rule fixed BEFORE the exported runs: binding condition run twice per rate
  (`export_<rate>tps_cap120.json` and `_r2`), L3 met only if every run meets it, pooled p99 reported.
- TESTING_GUIDE boot section updated (`latency` target, knows-list, LATENCY_ERROR); exported-build sentence
  ("Not verified: the hand-over in an exported build") still to update after the export.
- Docs written in session 3: BENCHMARKING section 15 + section 14 rows; ARCHITECTURE: section 2.3 Boot row
  (`latency`), section 5 rows Benchmark harness and Debug tools, new section 4.21 (class table). STILL TO DO
  in ARCHITECTURE: section 5 row "Boot scene" (export verification) after the export.
- New evidence scripts (not run yet): `rounding_table.gd` (ROW lines, 60/120), `copy_exported_results.gd`
  (source `res://builds/fourward_latency/results`, `export_*` -> latency/, `handover_*` -> handover/;
  extend for `.jsonl` of the race hand-over check).
- BENCHMARKING.md: section 15 (instrument) written + section 14 rows. Section 12 still to update after the
  export. NOTE: `builds/override.cfg` (00-performance-baseline) exists at builds/ root: the exported build
  MUST be in its own subfolder `builds/fourward_latency/` (no override.cfg there).
- Export hand-over checks planned: race `-- --run=race --script-runs=1 --out=results/handover_race.jsonl`;
  benchmark `--disable-vsync -- --run=benchmark --warmup=1 --duration=3 --out=results/handover_benchmark.json`.

## END OF SESSION 3 (supervisor wrap-up at 75 % context) -- READ THIS FIRST
- UPDATE after the structured output: the exported run below FINISHED, exit code 0, and printed (copy
  this verbatim into COMMANDS.md section 8 under its command):
  `LATENCY_RESULT valid=true build=export_release mode=latency tick_rate=60 fps_cap=120 presses=300 p50_ms=11.672 p95_ms=23.639 p99_ms=25.573 max_ms=25.726 l2_exceptions=0 l3=pass`
  (preceded by `Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org` and the D3D12 line).
  The file is `builds/fourward_latency/results/export_60tps_cap120.json`: copy it with the copy script, do
  NOT re-run it. Binding run 1 of 2 at 60 tps meets L3 (25.573 <= 33.3); `_r2` is still needed (rule of
  COMMANDS.md section 6).
- Background run at the end of session 3: `tools/dev/run_build builds/fourward_latency/fourward_latency.exe
  --resolution 1920x1080 -- --run=latency --tick-rate=60 --fps-cap=120 --max-seconds=560
  --label=export_60tps_cap120 --out=results/export_60tps_cap120.json` (started; the build printed
  `Godot Engine v4.8.stable.official.6b1d9928d` and the D3D12 line; result not yet seen). Session 4: Glob
  `builds/fourward_latency/results/`. If `export_60tps_cap120.json` exists AND is valid (focus_losses 0),
  keep it and log its LATENCY_RESULT line as read from the file (say the printed line was not captured
  because the session ended); otherwise re-run the same command in the foreground or background.
- Exported runs still to do (each ~3.5 min, one at a time): `export_60tps_cap120_r2`,
  `export_120tps_cap120`, `export_120tps_cap120_r2`, `export_60tps_cap60`, `export_60tps_uncapped`
  (`--fps-cap=0`), `export_120tps_cap60`, `export_120tps_uncapped`; cost: `--mode=cost --cost-frames=3000`
  at 60 and 120 (`export_60tps_cost`, `export_120tps_cost`); hand-over checks: race
  `-- --run=race --script-runs=1 --out=results/handover_race.jsonl`, benchmark `--disable-vsync --
  --run=benchmark --warmup=1 --duration=3 --out=results/handover_benchmark.json`. Then
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/copy_exported_results.gd`,
  `latency_summary.gd -- --markdown`, `-- --pool=export_60tps_cap120.json,export_60tps_cap120_r2.json`
  (and for 120; also the editor pair `editor_60tps_cap120.json,editor_60tps_cap120_r2.json`),
  `rounding_table.gd` (all headless; never during a rendered run). Log everything in COMMANDS.md section 8+.
- UNFINISHED DOC STATE (fix in session 4):
  - docs/TECHNICAL_PLAN.md: placeholder line `TD041_FOLLOWS` (write TD-041 there: verdicts, rule of plan
    4.2, files, step/replay cost, rounding table) and `TD042_VERIFICATION` (inside TD-042: the exported
    hand-over commands and outputs). TD-042 Status/Consequences say "in progress"/"once recorded": update.
    Forward references already written: TD-002 note (TD-041), TD-027 note (TD-042), A-025 "Superseded by
    A-052", A-049 "Superseded by A-051": WRITE rows A-051 and A-052 after A-050.
  - docs/BENCHMARKING.md section 12: the "Being updated ... in progress" note and the table row "In an
    exported build: not verified yet" must be rewritten after the race/benchmark checks; procedure step 2
    (override.cfg) to be replaced by the hand-over (TD-042); section 15 is written.
  - docs/KNOWN_ISSUES.md: KI-007 sentence done, KI-030 updated (denied again), KI-056 NEW in section C;
    still: KI-026 -> resolved into section E after the checks; header note of this task + count (56
    entries; recount the sections).
  - docs/TESTING_GUIDE.md: lines "Not verified: the hand-over in an exported build" (~line 417) to update.
  - docs/ARCHITECTURE.md: section 5 row "Boot scene" (exported verification) to update.
  - docs/DEVELOPMENT_STATUS.md: paragraph "Since the eighth row below ..." + task log row.
  - latency/INDEX.md: replace the line `TABLES_FOLLOW` with the --markdown output, pooled lines, the
    L2 exception list (all: recovery MINOR at edge; old cap60 run: 2 with "drawn racer changed before"),
    the lane lag finding (KI-056), the trials folder and the old-version files.
- Final: `tools/dev/import`, `tools/dev/run_tests` (< 60 s; last full run 54.76 s in session 2), both in
  COMMANDS.md; `git diff HEAD -- project.godot export_presets.cfg` again (empty after the export).

## Next action (current, session 3)
1. OPEN FINDING: resolved (COMMANDS.md 5.2 and 6). Editor runs left after `editor_120tps_cap120`:
   `editor_120tps_cap60`, `editor_120tps_uncapped` (`--max-seconds=560`, background, one at a time; run
   `latency_summary.gd` between runs, never during one). Log each LATENCY_RESULT line in COMMANDS.md 6.
2. Export: `tools/dev/export release "Windows Desktop" fourward_latency` ONCE (log exact output); if
   denied: `tools/dev/godot --headless --export-release "Windows Desktop" builds/fourward_latency/fourward_latency.exe`
   (subfolder because of builds/override.cfg; the folder may need to exist: Write a file into it first).
   Then `git diff HEAD -- project.godot export_presets.cfg` (must be empty).
3. Exported runs `export_<rate>tps_<cap>.json` via `tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=latency --tick-rate=.. --fps-cap=.. --max-seconds=560 --label=.. --out=results/<file>.json`.
   Rule fixed before the exported runs: binding condition (cap 120) run twice per rate (`_r2`); L3 met only
   if every run meets it; pooled numbers also reported. Cost runs `export_<rate>tps_cost.json`
   (`--mode=cost --cost-frames=3000`). Hand-over checks race/benchmark (see above). Copy script.
4. rounding_table.gd; INDEX.md; TD-041, TD-042, A-051 (supersedes A-049/A-024), A-052 (supersedes A-025);
   KI-026 resolve, KI-030 update, header note + count; BENCHMARKING section 12; TESTING_GUIDE boot table
   (`latency`; "knows: benchmark, latency, race"); DEVELOPMENT_STATUS paragraph + row; ARCH Boot scene row.
5. Final `tools/dev/import`, `tools/dev/run_tests` (< 60 s), log both in COMMANDS.md.
