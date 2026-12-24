# Handover: 01-input-latency-tick-rate

## Goal
Plan section 4.2 (L1 to L3) of `docs/plans/PHASE_01.md`: latency instrument in the tools layer (beside the
benchmark harness, NOT the debug module), twelve conditions (60/120 tps x cap 120/60/uncapped x editor /
exported release) with >= 300 seeded injections each at 1920x1080 VSync off, first export of Phase 01
(`tools/dev/export` tried once, KI-030), boot hand-over verified in the exported build (race, latency
target, `--run=benchmark`, no override.cfg; KI-026), tick-rate TD entry, A-rows superseding A-024 and A-025,
step cost and restore+replay cost inside rendered frames on the exported build, rounding table, debug
read-out (tunables in seconds and effective ticks, frame statistics; debug builds only).

## State (end of session 1, 2026-12-24; ended on the supervisor's wrap-up at 75 % context)
- Built and tested (all suites green): `scripts/benchmark/latency_args.gd` (`LatencyArgs`: --tick-rate,
  --fps-cap, --injections, --seed, --inject=thread|main, --warmup, --max-seconds, --label, --out;
  `CONDITION_MINIMUM` 300, `effective_tick_rate(data)`, `cap_interval_usec()`),
  `scripts/benchmark/latency_stats.gd` (`LatencyStats`: `summarize_usec`, `stage_usec`, `breakdown` over
  STAGES inject_to_receive / receive_to_step / step_to_drawn / total / total_with_allowance, `l2_problem`,
  `l2_exceptions`, `meets_l3` with `L3_TARGET_MS` 33.3), suites `tests/benchmark/test_latency_args.gd` (5)
  and `test_latency_stats.gd` (7).
- `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0: suites=80 tests=673 failed=0, **54.8 s of the 60 s
  budget** (keep new suites tiny). Logged in `development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md`
  sections 1.1 to 1.3.
- Written, NOT run: `development/autonomy/evidence/01-input-latency-tick-rate/thread_inject_probe.gd`
  (A: 60 presses from a Thread at seeded delays; B: 10 from the main thread in `_process`; prints
  `THREAD_INJECT_PROBE` and two `PART` lines: received, duplicates, on_main_thread, wait min/median/max,
  frames later, phase_tenths). It may need a fix if it does not compile (e.g. integer division warning in
  `waits.size() / 2`). COMMANDS.md section 2 is its placeholder.
- No doc, register, boot target, probe scene, debug read-out, export or measurement exists yet.
- Expected engine behaviour to confirm with the probe (from engine knowledge, unverified): with
  `use_accumulated_input` on, `parse_input_event` only buffers (it holds a mutex); the Windows display server
  flushes the buffer at the start of each main-loop iteration (before physics and `_process`), so a press
  injected at any time reaches `_input` on the main thread at the start of the next frame. `_input` goes to
  nodes in REVERSE tree order and the sampler marks its events handled: an arrival recorder must be the
  LAST child (after the shell) to see the event first. `Engine.get_process_frames()` during the flush still
  has the number of the frame before.

## Facts gathered (do not re-read; use these)
- Registers: last TD is **TD-040**, last A is **A-050**, last KI is **KI-055**. A-024 is already superseded by
  A-049 (headless editor numbers only); A-025 is not superseded. New entries planned: TD-041 (tick rate),
  TD-042 (exported-build hand-over replaces the override.cfg step of TD-027; note on TD-027 and TD-036),
  A-051 (supersedes A-024/A-049: cost inside rendered frames, exported build), A-052 (supersedes A-025).
- `SimulationConfig` (`scripts/core/simulation_config.gd`, data `resources/movement/simulation_config.tres`:
  60 / 4 / 30). `seconds_to_ticks = max(1, roundi(s * tps))`. `MovementParams` (scripts/movement) holds every
  effective tick count (lane_change, slide, jump_buffer, slide_buffer, coyote, jump_air, minor/major/fall
  recovery, protection) -> the debug read-out reads `RaceSimulation.get_params()`.
- Boot (`scripts/boot/boot.gd`): `RUN_TARGETS` dict {benchmark, race}; a target gets `user_args`
  (`UserArgs.without("run")`), `embedded`, and its signal `run_finished(exit_code, report_line)` is passed on.
  Adding a target = a row there + `docs/TESTING_GUIDE.md` + a note to TD-036 list.
- Shell `scripts/app/game_manager.gd`: builds `AppContext` (loads SIMULATION_CONFIG_PATH etc.), loads debug
  module `res://scenes/debug/debug_tools.tscn` only if `debug_build_check` (default OS.is_debug_build), calls
  `attach(context)`. Race screen `scripts/app/race_screen.gd`: sampler (`_input` -> `handle_event`, events
  marked handled), driver child with process_priority -10 (`advance(delta)` in `_process`), then
  `RaceScreen._process -> refresh_view(delta)` draws `RacerVisual` (`get_racer_visual()`, readers
  `get_drawn_s/lateral/height` on `RacerStandIn`). Driver: `get_tick_inputs()`, `tick_completed(tick)`,
  `get_last_frame_ticks()`. `RaceScreen.start_race(setup, recording, rivals)`.
- R9: no script outside `scripts/debug` may name a debug class; presentation may not reference tools paths
  (only `GameManager.DEBUG_TOOLS_PATH`). A latency instrument in `scripts/benchmark` (layer T) may use P classes.
- Debug module `scripts/debug/debug_tools.gd` (`attach(context)`, F3 collision display,
  `context.transitions.screen_changed`), suite `tests/debug/test_collision_display.gd` (uses call/has_method).
- Benchmark: `BenchStats` (nearest rank by per mille; `summarize_values`; `summarize_frame_times` on usec),
  `BenchContext.collect(root)` (build type, vsync, max_fps, sizes), `BenchArgs.recorded_path`,
  `BenchResult.save/load_file`. Benchmark sets `Engine.max_fps = 0` and VSync off itself.
- Exported builds: release template refuses a scene path; relative `--out` resolves against the exe folder
  (`builds/<name>/<name>.exe` + `--out=results/x.json` -> `builds/<name>/results/x.json`); copy byte for byte
  with an evidence script like `development/autonomy/evidence/00-performance-baseline/copy_exported_results.gd`
  (run `tools/dev/godot --headless -s res://development/autonomy/evidence/<task>/copy_....gd`).
  `tools/dev/export` was denied to 00-performance-baseline (KI-030); fallback A-042:
  `tools/dev/godot --headless --export-release "Windows Desktop" builds/<name>.exe`.
- Docs to update at the end: BENCHMARKING.md section 12 (+ status note), TECHNICAL_PLAN (entries above),
  KNOWN_ISSUES (KI-026 resolve, KI-030 update/resolve, KI-043 note; header note + count), ARCHITECTURE (rows
  Boot, Benchmark harness, Debug tools of section 5; section 2.3 Boot; 4.18-style table of new classes),
  DEVELOPMENT_STATUS (Phase 01 task log row), TESTING_GUIDE (run target `latency`).

## Design decided for the instrument (to build next)
- `scripts/benchmark/latency_args.gd` (`LatencyArgs`, on `UserArgs`): `--tick-rate=<1..240>` (default: data),
  `--fps-cap=<0..1000>` (0 = uncapped, default 120), `--injections=<300..>` (default 300; tests may allow
  lower via a minimum constant? keep minimum 1, condition validity needs >= 300), `--seed=<int>`,
  `--out=<path>.json`, `--label`, `--warmup-frames`, `--inject=<main|thread>`. Unknown/repeated -> error.
- `scripts/benchmark/latency_stats.gd`: per-stage stats via BenchStats nearest rank (mean, median, p95, p99,
  max) in ms; L2 check per sample; allowance = full frame interval of the condition when injection is on the
  main thread.
- `scripts/benchmark/latency_probe.gd` + `scenes/benchmark/latency_probe.tscn`: builds an AppContext like the
  shell with a DUPLICATED SimulationConfig whose ticks_per_second is the argument (default data unchanged),
  shows the race screen, waits for RACING, then per injection: seeded delay (frames + usec phase), inject
  `InputEventKey` (physical keycode of lane_left/lane_right/jump/slide from InputMap) with
  `Input.parse_input_event`, record usec of injection, tick whose `get_tick_inputs()[0].pressed` has the bit,
  tick where motion starts (lane_to != lane_from / AIRBORNE / SLIDING), first frame whose drawn racer
  transform differs from the frame before the press, usec at `RenderingServer.frame_post_draw` of that frame.
  Release each key after one tick. Register `latency` in `RUN_TARGETS`.
- Tests: `tests/benchmark/test_latency_args.gd`, `test_latency_stats.gd`; `tests/boot/` row for the target;
  `tests/debug/` read-out test (writes no state; loaded only with debug check true).
- Engine facts to confirm by logged experiment (KI-025): whether `Input.parse_input_event` from a Thread is
  allowed in 4.8 (check `.godot/engine_docs` first via `tools/dev/godot_docs`), when a parsed event reaches
  `_input` (with `Input.use_accumulated_input` / `flush_buffered_events`), and `frame_post_draw` timing.

## Probe design notes (for session 2)
- `GameManager` gets an optional member (e.g. `simulation_config_override: SimulationConfig`) set before it
  enters the tree, so the probe can run the real shell at another rate with a DUPLICATED config (data file
  unchanged); probe sets `embedded = true`, `user_args = UserArgs.new()`, `debug_build_check` to a lambda
  returning false (same nodes in both builds; record it).
- "Drawn racer differs": compare the action component only (lateral for lane change, height for jump, low
  profile / slide for slide) of `RacerStandIn.get_drawn_lateral/height/is_drawn_low()` read in a
  `RenderingServer.frame_post_draw` callback (time = end of drawing; GPU/display not measurable, KI-007).
- Edge tick: on `driver.tick_completed`, read `driver.get_tick_inputs()[0].pressed`; start tick: motion of
  `driver.get_current_state().racer_of_slot(0).motion` vs the tick before (Grep `^var ` in
  scripts/movement/motion_state.gd for field names). Inject only when grounded, no lane change, not
  recovering; restart with `RaceScreen.start_local_race()` after a race ends.
- Cost on the exported build ("inside rendered frames", both rates): a mode of the instrument that, while
  the race screen renders, times `RaceSimulation.step` of a four-racer race (set-up as
  `tests/race/step_cost.gd`) and snapshot -> restore into a second simulation + 30-tick replay per frame.
- Rounding table of the durations of 01 at 60 and 120 (compute from MovementConfig with seconds_to_ticks).

## Next action
1. Run the experiment:
   `tools/dev/godot -s res://development/autonomy/evidence/01-input-latency-tick-rate/thread_inject_probe.gd --resolution 1920x1080`
   (rendered; a locked desktop is a hardware blocker). Log the output in COMMANDS.md section 2 and decide
   thread injection (no allowance) vs main-thread injection (allowance = frame interval).
2. Build `scripts/benchmark/latency_probe.gd` + `scenes/benchmark/latency_probe.tscn`, register target
   `latency` in `RUN_TARGETS` of `scripts/boot/boot.gd` (+ a test in tests/boot), result schema
   `fourward.latency.result/1` with build type, tick rate, frame cap, viewport, VSync, seed, injection count,
   raw samples, breakdown (LatencyStats), L2 exceptions; small tests.
3. Debug read-out in scripts/debug (tunables in seconds and effective ticks, frame statistics), test via
   `call` only (R9).
4. Editor runs (6 conditions), `tools/dev/export release "Windows Desktop" <name>` once (log outcome), else
   A-042 command; exported runs (6 conditions) via `tools/dev/run_build builds/<name>/<name>.exe
   --resolution 1920x1080 --disable-vsync -- --run=latency ... --out=results/<file>.json`; copy script;
   `latency/INDEX.md`; registers and docs as listed above; `git diff HEAD -- project.godot export_presets.cfg`
   must be empty at the end.
