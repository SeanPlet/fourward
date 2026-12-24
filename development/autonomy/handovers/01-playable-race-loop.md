# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor).

## State at the end of session 2 (2026-12-24, stopped by the supervisor at 75 % context; status partial)
Session 1 left nothing on disk. Session 2 started from HEAD 87a509f. **The tree is green:**
`tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=56 tests=511 failed=0`,
`run_msec=48136`. **The default run already takes 48.1 s of the 60 s budget (TD-022): new suites must be
fast (step ticks directly, no waiting on frames), or the budget is broken.**
Evidence so far: `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md` sections 1 to 4 (append
new sections; do not rewrite).

### Done and verified
1. **Input map in `project.godot`** (acceptance criterion 1, complete but for the documents):
   `git diff --numstat HEAD -- project.godot` = `366 0`. Ten actions `lane_left`, `lane_right`, `jump`,
   `jump_context`, `slide`, `powerstep`, `boost`, `active_card`, `standings`, `options`, dead zone 0.5,
   device -1, keys as `physical_keycode`. Value text from the engine (`make_input_map.gd`,
   `insert_input_map.gd`, `input_section.txt`, `input_map_generated.godot` in the evidence folder).
   **TD-035** is appended to `docs/TECHNICAL_PLAN.md`. `tests/project/test_project_settings.gd` asserts the
   ten actions with events and dead zone and is tightened for KI-038 (`added_keys`: a key counts only inside
   the sentence with `**added** to` + the backticked project file name); 7 tests pass.
2. **UserArgs move (KI-040):** `scripts/app/user_args.gd` (adds `without(option_name)`),
   `tests/app/test_user_args.gd` (13 tests pass). Preload paths updated in `tests/run_all.gd`,
   `tests/race/finish_runs.gd`, `tests/race/step_cost.gd`; `tests/architecture/test_layer_rules.gd` expects
   the new path. `mv` and `rm` are DENIED: `scripts/boot/user_args.gd` is a comment-only stub and
   `tests/boot/test_user_args.gd` is the unchanged old suite. Session 2 listed these four in `delete_files`:
   `scripts/boot/user_args.gd`, `scripts/boot/user_args.gd.uid`, `tests/boot/test_user_args.gd`,
   `tests/boot/test_user_args.gd.uid`. **Check with Glob whether they still exist; if so, list them again.**

### Written, compiled, NOT tested (behaviour unverified)
3. `scripts/input/input_settings.gd` (`InputSettings`: `stick_dead_zone` 0.5, `stick_release_ratio` 0.6,
   `lane_repeat_delay_seconds` 0 = off, `lane_repeat_interval_seconds` 0.2, `problems()`).
4. `scripts/input/input_context_state.gd` (`InputContextState`: `enum Context { MENU, RACE }`, starts in
   MENU, `set_context`, `get_context`, `is_race`, signal `changed`).
5. `scripts/input/race_input_sampler.gd` (`RaceInputSampler`, a Node): `configure(settings, simulation,
   contexts)`, `rebuild_bindings()`, `handle_event(event) -> bool` (called by `_input`, which then marks the
   event handled), `sample(tick) -> InputFrame`, `write_frame(tick, slot, inputs)`, `pending_presses(action)`,
   `release_all()`, `is_active()`; signals `standings_changed(shown)`, `options_requested`. Without a
   context state it is active (`_contexts == null`).
6. `scripts/app/simulation_driver.gd` (`SimulationDriver`): `start(simulation, config, input_provider,
   event_bus)`, `stop`, `is_running`, `advance(delta) -> int`, the two states, fraction, statistics,
   `auto_advance`. Its block in `docs/ARCHITECTURE.md` section 4.7 is rewritten and
   `tests/architecture/test_interface_document.gd` passes with it: **any change of a public declaration of
   the driver must be made in that block too.**

### Not started
Boot hand-over, shell (GameManager, SceneTransitionManager, AppContext), race screen, course visuals, racer
stand-in, chase camera, scripted mode, engine-error logger, debug module, capture fixture, R9 scan, every
test of L1, L2, the driver, the hand-over and proxy against mesh, rendered runs, captures, CAPTURES.md,
TD-036 and TD-037, and the documents.

## Design decided in session 2 (follow it; do not re-derive)
- **TD numbers:** TD-035 exists. Still to append: **TD-036** boot hand-over and the place of `UserArgs`
  (supersedes TD-021 item 4 and the `override.cfg` step of TD-027; add the note "superseded by" to both;
  `scripts/app/user_args.gd` and the boot stub already cite TD-036) and **TD-037** input sampling rules,
  contexts and the driver (TD-035 and the three input scripts already cite TD-037).
- **Tests inject events** with `Input.parse_input_event(event)` followed by
  `Input.flush_buffered_events()` (headless: without the flush nothing is dispatched), or call
  `sampler.handle_event(event)` directly. `root.push_input(event)` also dispatches at once.
- **Sampler rules to test (L1, L2):** a press shorter than a tick reaches exactly one frame; two presses
  inside one frame reach two consecutive ticks; a key echo is no press; an axis presses at the dead zone and
  releases below `dead zone * release ratio`, so values inside the dead zone press nothing and values that
  wobble across it press once and never again; in MENU every frame is empty; `standings` and `options`
  never set a bit. L2: press, then `driver.advance` of one tick: the frame of that tick has the bit and
  `MotionState` shows the lane change (`lane_to != lane_from`), jump (`mode == AIRBORNE`) or slide
  (`mode == SLIDING`) in that tick. The countdown drops presses: skip it first (step the simulation to
  `get_start_tick()` before `driver.start`, or advance the driver through it).
- **Driver tests:** deltas of 1/120 s at 60 ticks per second step 0,1,0,1 ticks; one delta of 1 s steps
  `max_ticks_per_frame` (4) and `get_dropped_ticks()` is 56; fraction always 0 to 1; previous and current
  state are the ticks n-1 and n.
- **Shell:** `scenes/app/game_manager.tscn` + `scripts/app/game_manager.gd` (GameManager: `user_args`,
  `embedded`, injectable `debug_build_check: Callable = OS.is_debug_build`, signal `run_finished`),
  `scripts/app/scene_transition_manager.gd` (swaps the screen child; never `change_scene_to_file`),
  `scripts/app/app_context.gd` (typed context: user args, configs, input settings, `InputContextState`,
  transitions, the debug module as a plain `Node`). Debug module loaded by the path
  `res://scenes/debug/debug_tools.tscn` only when the check is true.
- **Boot hand-over:** the boot scene stays in the tree, hides its two placeholder children (`Background`,
  `Center`) and adds the target as ITS OWN CHILD (adding to the root inside `_ready` fails: parent busy).
  Registry in `boot.gd` (T layer; P may not name the benchmark): `race` ->
  `res://scenes/app/game_manager.tscn`, `benchmark` -> `res://scenes/benchmark/benchmark.tscn`. No
  arguments = target `race` without arguments. With `--run`, every other token passes to the target
  untouched: `UserArgs.new(user_args.without("run"))` set on the target's `user_args` property
  (`benchmark.gd` has it and rejects unknown names, so `--run` must not reach it), `embedded` copied.
  `--smoke-frames` path unchanged. Unknown target: `BOOT_FAILED`, exit code 1. The boot tests that used `[]`
  to see the placeholder (`test_the_scene_instantiates...`, `test_the_scene_is_only_text...`,
  `test_without_arguments_the_scene_stays_open`) must change: use `--smoke-frames=<n>` to see the
  placeholder and add a hand-over test.
- **Race screen:** `scenes/race/race_screen.tscn` + `scripts/app/race_screen.gd` (refinement of ARCH 1.4:
  `scripts/race` holds no Node script). `scripts/environment/course_visuals.gd`: track slabs minus the gap
  footprints (start the surface about 20 m behind s = 0 for the camera), lane lines, edges, one
  MeshInstance3D per proxy named by its id whose bounds equal the proxy box (low barricade 0.4 x 2.0 x 0.6;
  overhead sign 0.4 x 2.0 from 1.0 to 3.0 m, no posts; full blocker 1.0 x 2.0 x 3.0; gap 5.0 x 2.2 as a pit;
  scheduled blocker like the full blocker in another colour, moved by `ProxySchedule.fraction_at`:
  starts 0.5 s, 24 m against the direction of travel in 2 s, returns), checkpoints at 190, 370, 550 m, finish
  gate at 720 m. World mapping only through `RaceCourse.centerline_transform` / `to_world`.
  `scripts/racers/racer_stand_in.gd` (box 0.6 x 0.6 x 1.8, 0.7 high in a slide, drawn at the interpolated
  state; snap instead of interpolating when `s` goes back). `scripts/camera/chase_camera.gd`: 8 m behind,
  4.5 m above, vertical FOV 62, pitch 18 down, rigid, no use of delta. Countdown label from the state;
  after the end the context becomes MENU and a focused Button restarts (scripted mode restarts itself).
- **Scripted mode** (arguments of target `race`): `--script-runs=<n>` plays `clean_01` to `clean_n` from
  `res://resources/maps/greybox_scripts/`, `--out=<file>.jsonl`. Each race is set up exactly like
  `tests/race/race_kit.gd` `setup_for` (match 1, race 1, first event id 0, seed, speed and slot of the
  script) so that the hashes equal `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
  (all ten: `finish_tick` 3794, `finish_fraction` 0.537312303970785, `start_tick` 180; `final_hash` and
  `samples_hash` per script are in that file). Checker: `CleanFinishChecker.observe` after every tick
  (connect to `tick_completed`, events from `get_tick_events()`). The second run of plan section 4.1 is a
  direct replay inside the process. Engine errors through an own `Logger` subclass in `scripts/app` (P may
  not name `tests/`; see `tests/harness/engine_error_capture.gd` for the pattern). Log line = the keys of
  the headless log plus frames, most ticks in one frame, dropped ticks, node counts
  (`get_tree().get_node_count()`), viewport size, `Engine.time_scale`, display server name.
  Planned command, about 11 minutes, run in the background with a long timeout:
  `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`
- **Debug module:** `scripts/debug`, `scenes/debug`: wire boxes from the proxy data, read-only, reached
  from outside only by path and by dynamic calls. R9 scan to add to
  `tests/architecture/architecture_scan.gd` with a fixture tree under `tests/architecture/fixtures`: no
  script outside `scripts/debug` names a `class_name` declared there.
- **Capture fixture:** `scenes/capture/race_capture.tscn` + `scripts/capture/race_capture.gd`: builds the
  real shell and race screen embedded with `auto_advance` false, steps the driver with synthetic deltas to
  a fixed race time per shot, checks that the state is the named one, draws a "TEMPORARY GREYBOX" label,
  saves PNGs named by `docs/VISUAL_REFERENCE_MAP.md` section 4.3; one command per size (1920x1080,
  1280x720). Shots: countdown, running, jump, slide, lane change, each of the five hazard types, finish,
  collision display. CAPTURES.md rows by section 4.6; open and describe every file.

## Documents owed (none written yet except TD-035 and the ARCH 4.7 block)
- `docs/ARCHITECTURE.md`: status line; section 1.1 state column; section 1.2 rows `scripts/boot` (no longer
  holds `user_args.gd`) and `scripts/app` (holds `UserArgs`); section 1.4 (the race screen script lives in
  `scripts/app`); sections 2.2, 2.3, 2.4; section 4 intro (it now says that this task is still running);
  section 4.7; section 5 rows Input, Application shell and driver, Racer visual, Camera, Environment, Debug
  tools, Capture fixtures; section 3.3 for the R9 scan.
- `docs/TECHNICAL_PLAN.md`: TD-036, TD-037, notes on TD-021 and TD-027.
- `docs/BENCHMARKING.md` section 12 (`--run=benchmark`, verified on the editor binary only).
- `docs/TESTING_GUIDE.md`, `docs/KNOWN_ISSUES.md` (KI-017, KI-038, KI-040 resolved with evidence; KI-026
  names the mechanism), `docs/DEVELOPMENT_STATUS.md` (one row in the Phase 01 task log).

## Exact next action
1. Glob `scripts/boot/*` and `tests/boot/*` to see whether the four old files were deleted.
2. Write `tests/input/test_race_input_sampler.gd` (L1, contexts, standings and options) and
   `tests/app/test_simulation_driver.gd` (synthetic intervals), run `tools/dev/import`, then
   `tools/dev/run_tests -- --filter=tests/input` and `-- --filter=tests/app`; fix what they find.
3. Then: shell + boot hand-over with tests, race screen with the proxy-against-mesh test, L2 test,
   scripted mode, debug module with the R9 scan, capture fixture, the rendered runs, the documents.
   Append each command with its real output to COMMANDS.md as it is run.

## Open problems
- A worker cannot move or delete files: old paths become stubs listed in `delete_files`.
- Rendered runs need an unlocked desktop (KI-022); none was tried in session 2.
- The default test run is at 48.1 s of 60 s.
- Budget: about 10 of 60 USD used by the end of session 2.
