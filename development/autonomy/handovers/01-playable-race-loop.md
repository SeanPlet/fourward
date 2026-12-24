# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor). Nothing below is committed yet.

## State at the 66 % context checkpoint of session 2 (2026-12-24)
Session 1 left nothing on disk. Session 2 started from HEAD 87a509f, read the plan and the code, and did:

### Done (files on disk, NOT yet verified by import or tests)
1. **UserArgs move (KI-040).** New `scripts/app/user_args.gd` (class `UserArgs`, same behaviour, plus
   `without(option_name) -> PackedStringArray`: the given tokens minus one option, used by the boot hand-over).
   `mv` and `rm` are DENIED to a worker, so `scripts/boot/user_args.gd` was overwritten with a comment-only
   stub (no `class_name`) and must go into `delete_files` of the result together with
   `scripts/boot/user_args.gd.uid`, `tests/boot/test_user_args.gd`, `tests/boot/test_user_args.gd.uid`.
   New suite `tests/app/test_user_args.gd` (old suite left unchanged so that it passes until deleted).
   Preload paths updated: `tests/run_all.gd`, `tests/race/finish_runs.gd`, `tests/race/step_cost.gd`;
   `tests/architecture/test_layer_rules.gd` now expects `UserArgs` in `scripts/app/user_args.gd`.
2. **Input map in `project.godot`.** Two evidence tools in
   `development/autonomy/evidence/01-playable-race-loop/`: `make_input_map.gd` (engine serialiser,
   `ProjectSettings.save_custom`; wrote `input_map_generated.godot` and `input_section.txt`, 365 lines) and
   `insert_input_map.gd` (inserted the section before `[input_devices]`; printed
   `INSERT_OK line_ending=LF lines_before=45 lines_added=366 lines_after=411`).
   Actions (all dead zone 0.5, device -1, keys as `physical_keycode`): `lane_left` (A, Left, left stick x -1,
   D-pad left 13), `lane_right` (D, Right, stick x +1, D-pad right 14), `jump` (W, Up), `jump_context`
   (Space, button A 0), `slide` (S, Down, button B 1), `powerstep` (E, left shoulder 9), `boost` (Shift,
   axis 5 right trigger +1), `active_card` (Q, button X 2), `standings` (Tab, button Y 3), `options`
   (Esc, Start 6).
   Commands run (both exit 0), to be copied into COMMANDS.md with their output:
   `tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/make_input_map.gd`
   `tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/insert_input_map.gd`
3. **Probe result (KI-025), from the first tool:** headless, `Input.parse_input_event` does NOT dispatch at
   once (`seen=0`); `Input.flush_buffered_events()` then dispatches (`_input` seen=1, `_unhandled_input` 1);
   `root.push_input(event)` dispatches at once. Tests inject with parse + flush.

### Not started
Everything else: `git diff HEAD -- project.godot` check (added lines only), TD entries, tightened settings
test, sampler, driver, shell, hand-over, race screen, scripted mode, debug module, capture fixtures, tests,
rendered runs, captures, documents. COMMANDS.md does not exist yet.

## Design decided in session 2 (follow it; do not re-derive)
- **TD numbers to append:** TD-035 input map (sentence form "Ten keys are **added** to `project.godot` by
  task `01-playable-race-loop`: `input/lane_left`, ... and `input/options`."), TD-036 boot hand-over and
  the place of `UserArgs` (supersedes TD-021 item 4 and the `override.cfg` step of TD-027: add the note
  "superseded by" to both), TD-037 input sampling rules and the driver.
- **KI-038 tightening:** a key counts as added only if a `### TD-` section names it in backticks between the
  marker `**added** to \`project.godot\`` and the end of that sentence (first `.` outside backticks followed
  by white space). TD-010, TD-012 and TD-021 already use that sentence. The test must also show that
  `physics/common/physics_ticks_per_second` (TD-002) and `debug/gdscript/warnings/unused_parameter`
  (TD-012) are mentioned but NOT counted.
- **Sampler** (`scripts/input`, layer P): a Node that reads events in `_input`, with its own binding table
  built from `InputMap.action_get_events`; per action a set of down sources (key, device+button,
  device+axis+sign) and a counter of pending press edges; each sampled tick takes at most one edge per
  action; `held` = any source down; key echo ignored. Stick: press at `stick_dead_zone` (0.5), release
  below `dead zone * release ratio` (hysteresis), so noise inside the dead zone gives no press and noise
  across the threshold never repeats one. Lane repeat is a setting in ticks, default off. Settings are a
  typed Resource `InputSettings` with defaults in the script (`resources/input` is not in scope).
  Contexts RACE and MENU: in MENU nothing enters an InputFrame and pending edges are cleared; in RACE the
  sampler marks its events as handled so that Space never reaches a focused Control (TR-15). `standings`
  and `options` are signals of the input module, never InputFrame bits.
- **SimulationDriver** (`scripts/app/simulation_driver.gd`, Node): `advance(delta)` is the only place where
  frame time enters; `_process` calls it when `auto_advance`; tests call it with synthetic deltas.
  `ticks = floor(acc / tick + 1e-9)`, at most `max_ticks_per_frame`, the rest of the whole ticks is dropped,
  the sub-tick remainder is kept; fraction = acc / tick. Input through a Callable
  `func(tick: int, inputs: Array[InputFrame])`. Keeps previous and current `RaceState`, publishes events to a
  `RaceEventBus`, signal `tick_completed(tick)`, `get_tick_events()`, frame and tick statistics.
  The ARCH 4.7 block must be rewritten as "Implemented by task ..." with every public declaration
  (`tests/architecture/test_interface_document.gd` compares it).
- **Shell:** `scenes/app/game_manager.tscn` + `scripts/app/game_manager.gd` (GameManager: `user_args`,
  `embedded`, injectable `debug_build_check: Callable = OS.is_debug_build`, signal `run_finished`),
  `scripts/app/scene_transition_manager.gd` (swaps the screen child, no `change_scene_to_file`),
  `scripts/app/app_context.gd` (typed context). Debug module loaded by path
  `res://scenes/debug/debug_tools.tscn` only when the check is true.
- **Boot hand-over:** the boot scene stays in the tree, hides its two placeholder children and adds the
  target as ITS OWN CHILD (adding to the root inside `_ready` fails: parent busy). Registry in `boot.gd`
  (T layer, because P may not name the benchmark): `race` -> `res://scenes/app/game_manager.tscn`,
  `benchmark` -> `res://scenes/benchmark/benchmark.tscn`. No arguments = target `race` with no arguments.
  With `--run`, every other token passes to the target untouched (`user_args.without("run")`), set through
  the target's `user_args` property (benchmark.gd already has it) with `embedded` copied.
  `--smoke-frames` path unchanged. Unknown target: `BOOT_FAILED`, exit code 1.
  Boot tests that used `[]` to see the placeholder must use `--smoke-frames=<n>` instead.
- **Race screen:** `scenes/race/race_screen.tscn` + `scripts/app/race_screen.gd`;
  `scripts/environment/course_visuals.gd` (track slabs minus gap footprints, lane lines, edges, one
  MeshInstance3D per proxy named by id whose bounds equal the proxy box, checkpoints, finish gate; scheduled
  blocker moved per tick with `ProxySchedule.fraction_at`); `scripts/racers/racer_stand_in.gd`;
  `scripts/camera/chase_camera.gd` (8 m behind, 4.5 m above, FOV 62, pitch 18 down, rigid, no delta).
  Countdown label from the state; after the end the context becomes MENU with a focused restart Button.
- **Scripted mode** (arguments of target `race`): `--script-runs=<n>` plays `clean_01`..`clean_n` from
  `res://resources/maps/greybox_scripts/`, `--out=<file>.jsonl`. Each race is set up exactly like
  `tests/race/race_kit.gd` `setup_for` (match 1, race 1, first event id 0, seed and speed of the script,
  slot of the script) so that hashes equal `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
  (finish_tick 3794, fraction 0.537312303970785 for all ten; final hashes differ per script). The second run
  of section 4.1 is a direct replay inside the process; engine errors through an own `Logger` in
  `scripts/app` (P may not name `tests/`). Log line = the headless keys plus frames, max ticks in one frame,
  dropped ticks, node counts, viewport size, time scale, display server.
  Command planned (about 11 minutes, run in background):
  `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`
- **Debug module:** `scripts/debug`, `scenes/debug`: wire boxes from the proxy data, read-only. R9 scan to
  add to `tests/architecture/architecture_scan.gd` with a fixture tree: no script outside `scripts/debug`
  names a `class_name` declared there.
- **Capture fixture:** `scenes/capture/race_capture.tscn` + `scripts/capture/race_capture.gd`: builds the
  real shell and race screen embedded, steps the driver with synthetic deltas to a fixed race time per
  shot, draws a "TEMPORARY GREYBOX" label, saves PNGs; one command per resolution (1920x1080, 1280x720).

## Exact next action
1. `git diff HEAD -- project.godot` (must show added lines only), then `tools/dev/import` and
   `tools/dev/run_tests` to confirm that the UserArgs move left the tree green (the settings test is
   expected to fail on the ten `input/*` keys until TD-035 exists).
2. Append TD-035 and tighten `tests/project/test_project_settings.gd`; re-run tests; start COMMANDS.md.
3. Then build in this order, testing after each: sampler, driver, shell + hand-over, race screen, scripted
   mode, debug module, capture fixture, rendered runs, documents.

## Open problems
- A worker cannot move or delete files: old paths become stubs listed in `delete_files`.
- Rendered runs need an unlocked desktop (KI-022); not yet tried in this session.
- Budget: about 7 of 60 USD used at this checkpoint.
