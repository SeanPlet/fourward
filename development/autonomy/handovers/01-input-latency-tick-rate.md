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

## Session 4 (2026-12-24)
- `builds/fourward_latency/results/export_60tps_cap120.json` checked: valid, focus_losses 0, 300 presses,
  0 L2 exc, p99 25.573 -> kept (NOT re-run). Its printed LATENCY_RESULT line is in this handover (above).
- `export_60tps_cap120_r2` DONE: valid, p50 9.784 p95 17.335 p99 17.821 max 17.853, 0 L2 exc, l3=pass.
  Both 60-tps binding runs meet L3 -> 60 confirmed (rule of COMMANDS.md 6), data stays 60.
  Logged in COMMANDS.md section 8.1 (planned numbering: 8.2 binding 120, 8.3 other caps, 8.4 cost,
  9 hand-over checks race/benchmark, 10 copy script, 11 summaries + pool, 12 rounding, 13 final checks).
- `export_120tps_cap120` started in the background (session 4).
- DONE (not yet tested): tests/data/test_simulation_defaults.gd row ticks_per_second cites TD-041 item 1
  with fragment `**Confirmed rate: 60 ticks per second**` -> TD-041 item 1 MUST contain exactly that.
- TD-041 WRITTEN in docs/TECHNICAL_PLAN.md (replaced TD041_FOLLOWS) with tokens to fill: PENDING_POOL60,
  PENDING_120R2, PENDING_POOL120, PENDING_120VERDICT, PENDING_L2COUNT (sentence: N exceptions of M presses,
  all minor recovery at edge), PENDING_COST_TABLE, PENDING_ROUNDING_TABLE. Grep `PENDING_` at the end.
- export_120tps_cap120: valid p99 17.659, 1 exc (idx 77, minor recovery) -> COMMANDS 8.2.
  export_120tps_cap120_r2: valid p99 15.887, 1 exc -> COMMANDS 8.2. Copy (4 files) + pools logged in
  COMMANDS 8.3: pooled p99 60 = 25.342, 120 = 17.533. TD-041 table + A-052 filled (no PENDING_POOL*).
  NUMBERING NOW: 8.4 other caps, 8.5 cost (A-051 text says "section 8.4" -> fix to 8.5), 9 hand-over,
  10 final copy, 11 summaries, 12 rounding, 13 final checks.
- export_60tps_cap60 DONE: valid p50 8.988 p95 17.146 p99 18.101 max 18.505, 2 L2 exc, pass(recorded).
  NOT yet logged in COMMANDS (section 8.4).
- HAND-OVER RACE CHECK DONE (exit 0), NOT yet logged (COMMANDS section 9): command
  `tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution 1920x1080 -- --run=race --script-runs=1 --out=results/handover_race.jsonl`
  printed `SHELL_READY screen=race mode=scripted debug_tools=none tick_rate=60 course=greybox_01`, one
  RACE_RUN line (clean_01, finish_tick 3794, fraction 0.537312303970785, final_hash 23abd347a94d1d27,
  samples_hash 0b6eb0e8f9e399b0, hashes_equal true, clean true, frames 10450, max_ticks_in_frame 3,
  dropped 0, nodes 183/183, wall 63.24 s) and `RACE_RUNS_SUMMARY races=1 clean=1 not_clean=0 tick_rate=60
  nodes_first=183 nodes_most=183 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0
  display=Windows out=results/handover_race.jsonl`. TODO: compare hashes with the headless log of
  01-race-simulation (`finish_runs.jsonl`, clean_01) by Grep.
- NEXT (in order): benchmark hand-over check (`--disable-vsync -- --run=benchmark --warmup=1
  --duration=3 --out=results/handover_benchmark.json`), `-- --run=bogus` (expect BOOT_FAILED exit 1),
  then 60 uncapped, 120 cap60, 120 uncapped, cost 60, cost 120 (each background, one at a time), then
  copy script, `latency_summary.gd` (+ `--markdown`), rounding_table.gd; then the docs (KI-026 -> E,
  KNOWN_ISSUES header/count 6/9/28/13 = 56, BENCHMARKING 12, TD-042 verification, ARCH Boot row,
  TESTING_GUIDE line ~417 + 10.7, DEVELOPMENT_STATUS, INDEX TABLES_FOLLOW, TD-041 PENDING_ tokens,
  A-051 PENDING_A051_TEXT), final import + run_tests.
- TESTING_GUIDE: new section 14 written (instrument + read-out suites). ARCH section 5 intro updated.
  BENCHMARKING section 12 row "An export succeeds" updated (the rest of section 12 still to do).

## STATE AT THE 65 % CHECKPOINT (session 4) -- exact
- Hand-over checks ALL DONE and LOGGED (COMMANDS.md section 9): race exit 0 (debug_tools=none; hashes
  equal to 01-race-simulation finish_runs.jsonl line 1), benchmark exit 0 (`BENCH_RESULT valid=true ...
  viewport=1920x1080 ... out=<outside-res>/handover_benchmark.json`), `--headless -- --run=bogus` ->
  BOOT_FAILED exit 1. export_60tps_cap60 logged in COMMANDS 8.4.
- COMMANDS.md placeholder `ONE_MORE_CONDITIONS` (in 8.4): replace with the LATENCY_RESULT blocks of
  60 uncapped / 120 cap60 / 120 uncapped and a new `### 8.5 Cost runs` with the two cost runs.
- TD-042: Verification, Consequences, Status WRITTEN (done).
- KNOWN_ISSUES: KI-026 row REMOVED from section C -> MUST ADD the resolved KI-026 row at the END of
  section E (after KI-014) NOW (text: resolved 2026-12-24 by this task, TD-042; the exported build started
  latency/race/benchmark via run_build + boot hand-over with no override.cfg; evidence COMMANDS 8 and 9,
  latency/ and handover/; remains: no scene path; scene must be a RUN_TARGETS target; TD-027 item 6 for
  diagnostics; builds/override.cfg still exists -> builds in own folder). Then header note + count
  (6 BLOCKED, 9 UNVERIFIED, 28 OPEN, 13 resolved = 56); KI-013 one sentence (exported race same hashes);
  KI-043 one sentence (FRAMES lines of the summary).
- DONE after the checkpoint: KI-026 row in section E, KNOWN_ISSUES header note + count, KI-013 sentence;
  BENCHMARKING section 12 complete; ARCH Boot row; TESTING_GUIDE ~417 and 10.7. Still: KI-043 sentence.
  DEVELOPMENT_STATUS: "Since the eighth row" paragraph written with token PENDING_FINAL_TESTS_SENTENCE
  ("The default test run has N suites and M tests and takes about S s of its 60 s."); task-log ROW still
  to write (append after the 01-hud-shell row). ROW WRITTEN with tokens PENDING_COST_SUMMARY (one
  sentence: step + restore/replay cost at both rates and shares; rounding: lane change 10/19 ticks, coyote
  5/10) and PENDING_FINAL_TESTS_RESULT (import + default run result).
- export_60tps_uncapped DONE (valid p99 17.92, 0 exc), logged in COMMANDS 8.4.
- RUNNING: export_120tps_cap60 (background).
- NEXT: 120 cap60, 120 uncapped, cost 60 (`--mode=cost --tick-rate=60 --fps-cap=120 --cost-frames=3000
  --max-seconds=300 --label=export_60tps_cost --out=results/export_60tps_cost.json`), cost 120; copy
  script; `latency_summary.gd` and `-- --markdown`; `rounding_table.gd`; fill TD-041 PENDING_ tokens
  (PENDING_L2COUNT, PENDING_COST_TABLE, PENDING_ROUNDING_TABLE), A-051 PENDING_A051_TEXT (+ "section 8.4"
  -> 8.5); INDEX TABLES_FOLLOW; BENCHMARKING 12 (note para ~710, row ~721, "not run yet" bullet ~753,
  table rows ~762-763, para ~765, procedure steps 1-3); ARCH Boot row; TESTING_GUIDE ~417 and 10.7;
  DEVELOPMENT_STATUS paragraph + row; final import + run_tests (log in COMMANDS 13).
- latency_summary.gd: new EXC lines (each L2 exception with action/ticks/mode/recovery/notes) + L1 line;
  `_pool` robust to missing keys. Not run yet (run only between rendered runs).
- latency/INDEX.md rewritten: editor L2 exception table, KI-056 section, trials/old-version section;
  `TABLES_FOLLOW` still to replace (markdown table + binding verdict table + pooled + export exceptions).

## END OF SESSION 4 (supervisor wrap-up at 75 %) -- READ THIS FIRST IN SESSION 5
Decision is made: **60 tps confirmed** (all four exported binding runs meet L3; pooled 25.342 / 17.533).
Data unchanged (60/4/30), so item 7 (re-run ten-finish logs) does NOT apply; say so in the status.

Exported runs (all `tools/dev/run_build builds/fourward_latency/fourward_latency.exe --resolution
1920x1080 -- --run=latency --tick-rate=<r> --fps-cap=<c> --max-seconds=560 --label=<l>
--out=results/<l>.json`; files land in `builds/fourward_latency/results/`):
- DONE + logged in COMMANDS 8.1-8.4: export_60tps_cap120 (25.573), _r2 (17.821), export_120tps_cap120
  (17.659, 1 exc), _r2 (15.887, 1 exc), export_60tps_cap60 (18.101, 2 exc), export_60tps_uncapped (17.92).
  The first four are already copied into latency/ (COMMANDS 8.3); the cap60/uncapped ones are NOT copied.
- UPDATE: `export_120tps_cap60` FINISHED inside session 4 (exit 0) before any check ran: valid, p50
  9.219 p95 17.271 p99 17.983 max 18.668, 3 L2 exc, pass(recorded); LOGGED in COMMANDS 8.4 (clean; NO
  re-run needed). Not yet copied into latency/.
- STILL TO RUN (one at a time, nothing else running): `export_120tps_uncapped` (`--tick-rate=120
  --fps-cap=0`), cost 60: `... -- --run=latency --mode=cost --tick-rate=60 --fps-cap=120
  --cost-frames=3000 --max-seconds=300 --label=export_60tps_cost --out=results/export_60tps_cost.json`,
  cost 120 (same with 120 / `export_120tps_cost`).
- Then headless: `tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/copy_exported_results.gd`
  (copies export_* -> latency/, handover_* -> handover/; handover_race.jsonl + handover_benchmark.json
  exist in builds/fourward_latency/results/), `latency_summary.gd` (SUMMARY/LAGS/EXC/FRAMES/PHASE/L1 lines;
  the EXC/FRAMES/PHASE/L1 parts are new and untested), `latency_summary.gd -- --markdown`,
  `rounding_table.gd`. Log each with output in COMMANDS (8.4 rest, 8.5 cost, 10 copy, 11 summaries,
  12 rounding, 13 final checks).

PLACEHOLDER TOKENS LEFT (grep each; ALL must be gone):
- docs/TECHNICAL_PLAN.md: `PENDING_L2COUNT` (TD-041 results: "N exceptions of M attempted presses in
  the 16 latency files, all `the action did not start` with a minor recovery at the edge tick (2 in the
  old cap60 file: inferred)" from EXC lines), `PENDING_COST_TABLE` (TD-041 item 3: rate | step median/p99/
  max us | share | restore+replay median/p99/max us | share | wrong replays), `PENDING_ROUNDING_TABLE`
  (item 4, from rounding_table ROW lines), `PENDING_A051_TEXT` (row A-051: the cost numbers at both rates
  + shares; also change "`COMMANDS.md` section 8.4 there" in that row to 8.5).
- latency/INDEX.md: `TABLES_FOLLOW` (paste the --markdown table; add an "L2 exceptions of the exported
  runs" table from the EXC lines like the editor table; FRACTION lines of the exported runs).
- COMMANDS.md: `ONE_MORE_CONDITIONS` (inside 8.4: the remaining LATENCY_RESULT blocks, then `### 8.5`).
- docs/DEVELOPMENT_STATUS.md: `PENDING_FINAL_TESTS_SENTENCE` (paragraph "Since the eighth row"),
  `PENDING_COST_SUMMARY` and `PENDING_FINAL_TESTS_RESULT` (in the task-log row).
- KNOWN_ISSUES KI-043: add one sentence from the FRAMES lines (e.g. export_60tps_cap120: 1 frame over
  33 ms, max 1423.086 ms, 2 frames with 4 ticks; export_120tps_cap120: none over 33 ms, max 24.539 ms;
  the instrument counts long frames, it does not place them). The header note already says KI-043 gains
  one sentence.
UNTESTED EDITS of session 4 (run `tools/dev/import` then `tools/dev/run_tests` at the end, < 60 s):
tests/data/test_simulation_defaults.gd (row cites TD-041 item 1, fragment
`**Confirmed rate: 60 ticks per second**`, which now stands verbatim in TD-041 item 1 -- the period was
moved outside the bold at the end of session 4), docs only otherwise. No script under scripts/ changed in
session 4, so the exported build still matches the code.
Final: `git diff HEAD -- project.godot export_presets.cfg` (must be empty), full default run (< 60 s), both
logged in COMMANDS 13; then status complete only if every token is gone and all 12 conditions + 2 cost
files are in latency/INDEX.md.

## Session 5 (2026-12-24)
- Started in the background: `export_120tps_uncapped` (`--tick-rate=120 --fps-cap=0`). If the session ends
  before it is logged: Glob `builds/fourward_latency/results/`; if the file exists and is valid with
  focus_losses 0, keep it and log the line read from the file (say the printed line was not captured).
- Then: cost 60, cost 120 (one at a time), then the headless scripts, then the placeholders, then final checks.
- DONE + LOGGED (COMMANDS 8.4): export_120tps_uncapped valid p99 9.646, 1 exc (the accidental
  `--version` call during it is recorded there). Editor cost trial `latency/trials/trial_03_cost_editor.json`
  valid (logged 8.5). COMMANDS.md token `COST_RUNS_FOLLOW` (in 8.5): replace with the two cost blocks.
- export_60tps_cost DONE + logged (valid, step median 74 p99 142 us, replay median 1558 p99 2522 us, 0 wrong).
- ALL RENDERED RUNS DONE. export_120tps_cost: step 72/131/261 us, replay 1529/2059/3738 us, shares step
  0.0086/0.0157/0.0313, replay 0.1835/0.2471/0.4486; 60: step 74/142/219, replay 1558/2522/4375, shares step
  0.0044/0.0085/0.0131, replay 0.187/0.3026/0.525; wrong 0 both. Logged COMMANDS 8.5.
- Headless done + logged: COMMANDS 10 (copy, 12 files identical), 11.1 (summary; full output in
  `latency_summary_output.txt`), 11.2 (markdown), 11.3 (NEW `lane_lag_check.gd`), 11.4 (NEW
  `long_frame_place.gd`), 12 (rounding). Facts: 17 L2 exc in 4817 presses (editor 9/2409, export 8/2408),
  all minor recovery at edge (old cap60: not recorded; same samples/ticks in export_60tps_cap60 = minor).
  KI-056 REFINE: rule holds for frames stepping ONE tick; editor_120tps_cap60 (2 ticks/frame) draws the
  start tick at fraction 0 -> lag 0 (93 lanes); export_60tps_cap120 sample 263 = hit in start tick.
  KI-043: export_60tps_cap120 1423 ms frame BEFORE the first press (first press 8.73 s vs 5.94/5.99 s in
  later runs); 39.971 ms export_60 uncapped; 74.845 ms export_120 uncapped (the --version run); none in
  any capped run between presses. editor_60tps_cap60_r2 p99 34.181 = only file over 33.3 (recorded, no
  target; 91 of 143 lanes lag 1).
- CHECKPOINT (session 5): DONE: TD-041 tokens + item 5 refined, A-051 text (TECHNICAL_PLAN has no
  PENDING_ left); KNOWN_ISSUES KI-056 refined, KI-043 sentence + next step, header note; INDEX.md
  TABLES_FOLLOW replaced (latency table, cost table, export exception table). FIX NOW: INDEX cost row of
  `export_120tps_cost.json` says step max 219.0 us -> must be 261.0 us (printed value).
- AT 65 % (session 5): INDEX.md COMPLETE (cost row fixed to 261.0; exception row, KI-056 section, trial_03).
  FINAL CHECKS RUN: `tools/dev/import` exit 0, no error line (output: the scan/layout progress lines
  only). `tools/dev/run_tests` exit 0: `TESTS_DURATION run_msec=55652 since_engine_start_msec=55844`,
  `TESTS_INFO passed=679 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=82 tests=679
  failed=0`; only ERROR blocks: 2 probe errors of tests/app/test_scripted_race_runs.gd + 1 of
  tests/racers/test_racer_visual.gd (intended). Suites of this task: test_latency_args 5, test_latency_probe 3,
  test_latency_stats 7, test_boot_scene 17, test_state_readout 1, test_simulation_defaults 7.
- REMAINING (exact): (1) COMMANDS.md new `## 13. Final checks` at the end with both outputs above;
  (2) DEVELOPMENT_STATUS tokens: PENDING_FINAL_TESTS_SENTENCE -> "The default test run has 82 suites and
  679 tests and takes about 56 s of its 60 s."; PENDING_COST_SUMMARY -> one sentence (step 74/72 us median =
  0.44 %/0.86 % of 8.33 ms; restore+replay 1.56/1.53 ms median = 18.7 %/18.4 %, max 52.5 %/44.9 %, 0 wrong;
  rounding: lane 10/19 ticks, coyote 5/10, rest exact); PENDING_FINAL_TESTS_RESULT -> import exit 0 clean;
  run_tests exit 0 82/679/0 in 55.7 s; (3) `git diff HEAD -- project.godot export_presets.cfg` (must be
  empty) -> COMMANDS 13; (4) Grep tokens PENDING_|TABLES_FOLLOW|COST_RUNS_FOLLOW|COST_120_FOLLOWS|
  ONE_MORE_CONDITIONS in docs/ and the evidence folder (must be none); (5) structured output complete.
- TASK COMPLETE (session 5): COMMANDS 13 written (import, run_tests, git diff empty); DEVELOPMENT_STATUS
  tokens filled (+ KI-043 unverified sentence updated); token grep over docs/ + evidence: none left.
  Only the structured output remains. Data unchanged (60/4/30): item 7 (re-run ten-finish logs) not applicable.
- OLD NEXT (done): INDEX: editor-exception row of editor_60tps_cap60 (+ same samples in export run), KI-056 section
  (two-ticks case, hit-in-start-tick case, exported FRACTION lines), trials list + trial_03_cost_editor;
  then final `tools/dev/import`, `tools/dev/run_tests` (< 60 s) -> COMMANDS 13; then DEVELOPMENT_STATUS
  tokens PENDING_FINAL_TESTS_SENTENCE / PENDING_COST_SUMMARY / PENDING_FINAL_TESTS_RESULT; `git diff HEAD
  -- project.godot export_presets.cfg`; grep every token (PENDING_, TABLES_FOLLOW, COST_*, ONE_MORE).

## Next action (old, session 3)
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
