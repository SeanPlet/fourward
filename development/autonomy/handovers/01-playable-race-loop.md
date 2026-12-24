# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor).

## State at the end of session 3 (2026-12-24, stopped by the supervisor at 75 % context; status partial)
HEAD is still 87a509f; nothing of this task is committed. **The tree is green:** `tools/dev/import` exit 0
(no `SCRIPT ERROR:` / `Parse Error:` line); `tools/dev/run_tests` exit 0,
`TESTS_SUMMARY suites=58 tests=538 failed=0`, `TESTS_DURATION run_msec=48679`.
Evidence: `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md` sections 1 to 4 (session 2) and
section 5 (session 3). **Append new sections from 6 on; do not rewrite.**

### Done and verified (tests pass)
1. **Input map in `project.godot`** (session 2): `git diff --numstat HEAD -- project.godot` = `366 0`; ten
   actions; TD-035 appended; `tests/project/test_project_settings.gd` tightened for KI-038 (7 tests).
2. **UserArgs move (KI-040)** (session 2): `scripts/app/user_args.gd` (with `without(option_name)`),
   `tests/app/test_user_args.gd` (13 tests). `mv`/`rm` are denied to a worker: `scripts/boot/user_args.gd` is
   a comment-only stub and `tests/boot/test_user_args.gd` the old suite. **All four still exist (Glob, session
   3). List them in `delete_files` again:** `scripts/boot/user_args.gd`, `scripts/boot/user_args.gd.uid`,
   `tests/boot/test_user_args.gd`, `tests/boot/test_user_args.gd.uid`.
3. **Sampler, settings, contexts** (`scripts/input/*.gd`, session 2) with the **L1 tests** of session 3:
   `tests/input/input_kit.gd` (event builders `key`, `button`, `axis`, `from_binding`, `tap`,
   `release_actions`; `inject` = `Input.parse_input_event` + `Input.flush_buffered_events`, which reaches
   `_input` headless for keys, buttons and axes) and `tests/input/test_race_input_sampler.gd` (16 tests: short
   press, two presses in one frame, no doubling, echo, repeat settings, noise inside and around the dead zone,
   dead zone as a setting, all 21 default bindings, standings and options never set a bit, focus loss,
   `write_frame`). The sampler needed no change.
4. **SimulationDriver** (`scripts/app/simulation_driver.gd`, session 2) with
   `tests/app/test_simulation_driver.gd` (11 tests at 60 and 120 Hz: 1/120 s frames step every second frame; a
   1 s frame steps the cap and drops the rest; fraction 0 to 1; previous and current are the last two ticks;
   provider and bus; end of a race; `start` resets; bad frame times; `_process` only with `auto_advance`).
   Its block in ARCHITECTURE section 4.7 is written and `tests/architecture/test_interface_document.gd`
   compares it: **a changed public declaration of the driver must be changed in that block too.**

### Written in session 3: compiled (import and hygiene suite pass), behaviour NOT tested
- `scripts/app/app_context.gd` (`AppContext`: `user_args`, `simulation_config`, `movement_config`, `course`,
  `input_settings`, `input_contexts`, `transitions`, `debug_tools: Node`).
- `scripts/app/scene_transition_manager.gd` (`SceneTransitionManager`: signal `screen_changed(screen)`,
  `get_screen()`, `show_scene(path, prepare: Callable) -> Node`, `show_screen(screen)`, `clear()`; the old
  screen is removed at once and freed with `queue_free`).
- `scripts/app/engine_error_log.gd` (`EngineErrorLog extends Logger`: `drain_errors()`, `warning_count()`).
- `scripts/racers/racer_stand_in.gd` (`RacerStandIn`: `configure(params: MovementParams)`,
  `show_motion(course, previous: MotionState, current: MotionState, fraction)`, `get_drawn_route()`,
  `get_drawn_s()`, `get_drawn_lateral()`, `get_drawn_height()`, `is_drawn_low()`,
  `get_drawn_body_height()`; snaps when `s` goes back).
- `scripts/camera/chase_camera.gd` (`ChaseCamera extends Camera3D`: exports 8.0 m behind, 4.5 m above, FOV 62,
  pitch 18; `follow(course, route_id, s, lateral)`; no state, no delta).
- `scripts/environment/course_visuals.gd` (`CourseVisuals`: `build(course, simulation)`, `proxy_node(id)`,
  `proxy_count()`, `batch_size(batch)`, `static kind_of(proxy)`,
  `set_race_tick(previous_race_tick, current_race_tick, fraction)`, `get_course()`; batches `surface`,
  `lane_lines`, `edges`, `start_line`, `checkpoints`, `finish_gate`, `finish_squares`; one `MeshInstance3D`
  `proxy_<id>` per proxy, the moving blocker with a child `roof`).
- `scripts/app/race_screen.gd` (`RaceScreen extends Node3D`): `var context: AppContext` (set before the tree),
  `var offer_restart: bool = true`; `_ready` builds everything in code (visuals, racer, camera, sun, sky,
  sampler, driver with `process_priority = -10`, overlay with labels `Countdown` and `Result` and the button
  `Restart`); it does NOT start a race itself. `start_local_race() -> Error` (slot 0, race id counts up, event
  ids continue), `start_race(race_setup, recording: RaceInputScript = null) -> Error` (with a recording the
  screen builds the `InputScriptPlayer` and shows the slot of the script), `refresh_view()` (called by
  `_process`; an owner that advances the driver itself calls it after `advance`; **`race_ended` is emitted
  from the first `refresh_view` after the last tick, never from inside `advance`**),
  `static countdown_text(state, simulation)`, `static result_text(state, slot, simulation)`, accessors
  `get_driver()`, `get_sampler()`, `get_simulation()`, `get_setup()`, `get_course()`,
  `get_simulation_config()`, `get_racer_slot()`, `get_visuals()`, `get_racer()`, `get_camera()`,
  `get_event_bus()`, `get_race_number()`, `is_race_over()`, `get_countdown_text()`, `get_result_text()`,
  `get_restart_button()`; signals `race_started(race_number)`, `race_ended(race_number)`. Start sets the input
  context `RACE`; the end sets `MENU` and, with `offer_restart`, shows and focuses the button.
  **`scenes/race/race_screen.tscn` does not exist yet.**

### Not started
`scenes/race/race_screen.tscn`, `scripts/app/scripted_race_runs.gd`, `scripts/app/game_manager.gd` +
`scenes/app/game_manager.tscn`, the boot hand-over in `scripts/boot/boot.gd`, the debug module, the capture
fixture, the R9 scan, the tests of the contexts, L2, the race screen, the shell, the hand-over, proxy against
mesh, the debug check, the rendered runs, the captures, CAPTURES.md, TD-036, TD-037 and every document.

## Test time budget (TD-022: default run under 60 s)
The whole run takes 48.7 s with the two new suites (48.1 s before them). **Every further suite must be
light:** step ticks directly, build the course visuals once per test where possible, wait on no frames,
inject few events (one injected event costs about 1 ms). Watch `TESTS_DURATION` after each new suite; if the
run passes about 57 s, shorten the new suites, never the old ones. Hygiene suite: lines of at most 100 columns
with a tab counted as 4, tabs for indentation, every declaration typed.

## Design (decided; follow it, do not re-derive)
- **TD numbers:** TD-035 exists. To append: **TD-036** boot hand-over and the place of `UserArgs` (supersedes
  TD-021 item 4 and the `override.cfg` step of TD-027: add "superseded by TD-036" notes to both) and **TD-037**
  input sampling rules, contexts and the driver. The scripts already cite both numbers.
- **Scenes are written by hand:** `[gd_scene format=3]`, one `[ext_resource type="Script" path="res://..."
  id="1_x"]`, one root node with `script = ExtResource("1_x")` (see `scenes/boot/boot.tscn`); everything else
  is built in code.
- **Shell:** `scenes/app/game_manager.tscn` (root `Node`) with `scripts/app/game_manager.gd`
  (`GameManager extends Node`: `user_args`, `embedded`,
  `debug_build_check: Callable = Callable(OS, &"is_debug_build")`, signal `run_finished(exit_code,
  report_line)`). `_ready`: read the arguments (`--script-runs=<1..10>`, `--out=<file>.jsonl`, both or neither;
  anything else ends with `SHELL_FAILED <reasons>`, exit code 1), build the `AppContext` (configs and course
  from `res://resources/movement/simulation_config.tres`, `movement_config.tres`,
  `res://resources/maps/greybox_course.tres`; `InputSettings.new()`, `InputContextState.new()`), add a
  `SceneTransitionManager` child, load `res://scenes/debug/debug_tools.tscn` **by path only if
  `debug_build_check.call()` is true** and hand it the context with `call(&"attach", context)` BEFORE the
  first screen is shown, then `show_scene("res://scenes/race/race_screen.tscn", prepare)` where `prepare` sets
  `context` (and `offer_restart = false` for scripted runs), then `start_local_race()` or the scripted runs.
  Not embedded: print one line `SHELL_READY screen=race debug_tools=<loaded|none> ...`; `_finish` prints,
  emits `run_finished` and quits unless embedded (pattern: `scripts/boot/boot.gd`).
- **Boot hand-over (`scripts/boot/boot.gd`, T layer):** registry `race` -> `res://scenes/app/game_manager.tscn`,
  `benchmark` -> `res://scenes/benchmark/benchmark.tscn`. No arguments at all = target `race` without
  arguments. With `--run=<target>` boot validates nothing else: the target gets
  `UserArgs.new(user_args.without("run"))` and `embedded` (both by `set`), is added as a CHILD OF THE BOOT NODE
  (adding to the root inside `_ready` fails: parent busy), and boot hides its children `Background` and
  `Center`, stops its own processing and forwards the target's `run_finished` through its own signal.
  `--run` given twice needs a count of its tokens: add `tokens() -> PackedStringArray` to `UserArgs` (with a
  test) and compare its size with `without("run")`. `--smoke-frames` path unchanged. Unknown target:
  `BOOT_FAILED unknown target: <name>`, exit code 1. Boot tests that use `[]` to see the placeholder
  (`test_the_scene_instantiates...`, `test_the_scene_is_only_text...`, `test_without_arguments_the_scene_stays_open`)
  must use `--smoke-frames=<n>` instead; add hand-over tests (no arguments reaches the race screen; `--run=race`;
  `--run=benchmark` embedded, its arguments passed through, stepped by `step_frame` as the benchmark suites
  do; unknown target).
- **Course visuals:** built (see above). Proxy-against-mesh test (`tests/environment/test_course_visuals.gd`):
  add the visuals to the tree, take the union of `global_transform * mesh.get_aabb()` of `proxy_node(id)` and
  its `MeshInstance3D` children and compare it with `HazardField.box_at(index, tick)` of a field built from
  `course.build_proxies()`; tolerance 0.002 m (float32 at 720 m); gaps on s and lateral only; the scheduled
  blocker at the race ticks start, start + travel/2, start + travel, start + 1.5 travel (from
  `ProxySchedule.start_tick(config)` and `travel_ticks(config)`) through `set_race_tick(t, t, 0.0)`; world to
  track-local for the straight course is s = -z, lateral = x, height = y, checked with `to_world` first. The
  course has 70 proxies; kinds by `CourseVisuals.kind_of`.
- **Scripted mode** (`scripts/app/scripted_race_runs.gd`, a Node child of the shell, `step_frame()` public so
  a test needs no frames): plays `res://resources/maps/greybox_scripts/clean_01.tres` ... `clean_<n>.tres`.
  Set-up exactly as `tests/race/race_kit.gd` `setup_for`: match 1, race 1, `first_event_id` default (1), seed
  of the script, base speed = `recorded_speed_mps` on a duplicate of the movement tunables, slot of the
  script. A `CleanFinishChecker` observes after every `tick_completed` (`driver.get_simulation()`,
  `driver.get_tick_events()`). After `race_ended`: next frame = the second run as a direct replay in the
  process with its own checker (loop as `race_kit.run_race`), then the log line; then wait 2 frames before the
  next race starts, so that the long frame of the replay never reaches a running driver (a driver without a
  running race ignores frame time). Line = keys of the headless log (`tests/race/finish_runs.gd`,
  `JSON.stringify(line, "", false, true)`) plus `race_index`, `frames`, `ticks`, `max_ticks_in_frame`,
  `dropped_ticks`, `frames_drawn`, `nodes_at_start`, `nodes_at_end`, `viewport`, `time_scale`, `display`,
  `driver`, `wall_seconds`. Prints `RACE_RUN <json>` per race and
  `RACE_RUNS_SUMMARY races=.. clean=.. not_clean=.. ...`; exit code 0 only if all are clean. Engine errors
  through `EngineErrorLog` (`OS.add_logger` / `OS.remove_logger`). Expected per race (headless log
  `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`): `finish_tick` 3794,
  `finish_fraction` 0.537312303970785, `start_tick` 180, `final_hash` and `samples_hash` per script.
  Command (about 11 minutes; run in the background with a timeout of 20 minutes or more):
  `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`
- **Debug module:** `scenes/debug/debug_tools.tscn` + `scripts/debug/debug_tools.gd` (`attach(context)`: it
  listens to `context.transitions.screen_changed`; `set_collision_display_visible(shown)`,
  `is_collision_display_visible()`, F3 toggles) and `scripts/debug/collision_display.gd` (wire boxes as
  `PRIMITIVE_LINES` from its own `HazardField` built from `course.build_proxies()`, the racer volume from
  `MovementParams`, unshaded, `no_depth_test`; read-only; reads the screen through its accessors).
  Everything outside reaches the module by path and `call`. **R9 scan** to add to
  `tests/architecture/architecture_scan.gd` with a fixture tree `tests/architecture/fixtures/r9_tools/`
  (the fixtures folder has a `.gdignore`): a script under `scripts/` outside `scripts/debug` that names a
  `class_name` declared in `scripts/debug` is a finding; a script of an N or P folder that names a class of
  any T folder, or holds a path under `res://scripts/<T folder>`, `res://scenes/<T folder>` or `res://tests`,
  is a finding, except the one loader constant in `scripts/app/game_manager.gd`. Add the project test to
  `tests/architecture/test_layer_rules.gd` and the proof to `test_architecture_scan.gd`.
- **Capture fixture:** `scenes/capture/race_capture.tscn` + `scripts/capture/race_capture.gd`: builds the real
  shell embedded, plays `clean_01` with `driver.auto_advance = false`, steps with `advance(tick_seconds)` to
  the tick of each shot plus one and calls `refresh_view()` (the drawn state at fraction 0 is the previous
  state = the state after the named tick), checks the named state, shows a label "TEMPORARY GREYBOX ...",
  waits two frames and `RenderingServer.frame_post_draw`, saves the viewport (pattern: `_save_capture` of
  `scripts/boot/boot.gd`). Shot ticks come from a pre-pass over a second simulation of the same set-up with
  fixed rules (first tick with ...), so they are the same in every run; the result line prints them. Twelve
  shots, files `g01_greybox-race_countdown_<w>x<h>.png`, `g02_..._running`, `g03_..._jump`, `g04_..._slide`,
  `g05_..._lane-change`, `g06_..._hazard-low-barricade`, `g07_..._hazard-overhead-sign`,
  `g08_..._hazard-full-blocker`, `g09_..._hazard-gap`, `g10_..._hazard-scheduled-blocker`, `g11_..._finish`,
  `g12_..._collision-display`. One command per size:
  `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-playable-race-loop/captures`
  and the same with `1280x720`. CAPTURES.md rows by `docs/VISUAL_REFERENCE_MAP.md` section 4.6 (id and file,
  reference: none, scene, commit and dirty tree, seed, requested and reached size, renderer and driver,
  engine version, camera values, fixture and state, command, date and what was seen); open (Read) and describe
  every PNG.
- **Tests still to write:** `tests/input/test_input_contexts.gd` (MENU: no frame action, Space reaches a
  focused Button; RACE: the sampler handles it), `tests/app/test_race_screen.gd` (L2: press, one
  `driver.advance` of one tick, the frame of that tick has the bit and `MotionState` shows the lane change
  (`lane_to != lane_from`), jump (`AIRBORNE`) or slide (`SLIDING`) in that tick; skip the countdown first by
  advancing the driver; restart without node growth; countdown text), `tests/app/test_game_manager.gd`
  (context, debug module only with the injected check true, wrong arguments),
  `tests/app/test_scripted_race_runs.gd` (a short scripted run embedded, stepped without frames),
  `tests/environment/test_course_visuals.gd`, `tests/camera` and `tests/racers` (small),
  `tests/debug/test_collision_display.gd`, boot hand-over tests, R9 tests. Tests reach the debug module by
  path and `call`, never by class name.

## Documents owed (none written yet except TD-035 and the ARCH 4.7 block)
- `docs/ARCHITECTURE.md`: status line; section 1.1 state column; section 1.2 rows `scripts/boot` (no longer
  holds `user_args.gd`) and `scripts/app` (holds `UserArgs`); section 1.4 (the race screen script lives in
  `scripts/app`); sections 2.2, 2.3, 2.4; section 3.3 (R9 scan); section 4 intro (it says this task is still
  running); section 4.7; section 5 rows Input, Application shell and driver, Racer visual, Camera,
  Environment, Debug tools, Capture fixtures.
- `docs/TECHNICAL_PLAN.md`: TD-036, TD-037, notes on TD-021 and TD-027.
- `docs/BENCHMARKING.md` section 12 (`--run=benchmark`, verified on the editor binary only; the exported
  build is task `01-input-latency-tick-rate`).
- `docs/TESTING_GUIDE.md`, `docs/KNOWN_ISSUES.md` (KI-017, KI-038, KI-040 resolved with evidence; KI-026 names
  the mechanism), `docs/DEVELOPMENT_STATUS.md` (one row in the Phase 01 task log).

## Exact next action
1. Write `scenes/race/race_screen.tscn`, `scripts/app/scripted_race_runs.gd`, `scripts/app/game_manager.gd`,
   `scenes/app/game_manager.tscn`; `tools/dev/import`; then `tests/environment/test_course_visuals.gd` and
   `tests/app/test_race_screen.gd` (these are the first runs of the seven untested scripts: expect fixes).
2. Boot hand-over in `scripts/boot/boot.gd` and the changed boot tests; debug module; R9 scan; the remaining
   tests; `tools/dev/run_tests` (whole run, watch `TESTS_DURATION`).
3. Capture fixture; then the rendered commands (ten races in the background; two capture runs); read every PNG;
   CAPTURES.md; COMMANDS.md sections 6 onward.
4. Logged checks of the acceptance list: `tools/dev/godot --headless -- --smoke-frames=120`;
   `tools/dev/godot --headless -- --run=bogus` (exit 1, `BOOT_FAILED`);
   `tools/dev/godot --headless -- --run=benchmark --warmup=0 --duration=1` plus what its arguments need
   (`BENCH_RESULT`); `git diff HEAD -- project.godot` (added lines only).
5. Documents, then `tools/dev/import` and `tools/dev/run_tests` once more, then the structured output.

## Open problems
- A worker cannot move or delete files: old paths become stubs listed in `delete_files`.
- Rendered runs need an unlocked desktop (KI-022); none was tried yet in this task.
- The default test run is at 48.7 s of 60 s with about ten suites still to add.
- Session 3 used much of its context for reading. A new session needs only this file, the files named in it,
  and for the documents the sections named under "Documents owed".
- Budget: about 12 of 60 USD used by the end of session 3 (about 10 in session 2 before it).
