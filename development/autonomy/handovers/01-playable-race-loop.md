# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor).

## State at the end of session 5 (2026-12-24; stopped by the supervisor at 76 % context, status partial)
HEAD is still 87a509f; nothing of this task is committed.

### Commands of session 5 with their real results (NONE is in COMMANDS.md yet: write them as section 7)
1. `tools/dev/import` (before any edit): exit 0, no `SCRIPT ERROR:` / `Parse Error:` line.
2. `tools/dev/run_tests` (before any edit): exit 0, `TESTS_SUMMARY suites=59 tests=551 failed=0`,
   `TESTS_INFO passed=550 skipped=1 engine_warnings=0 filter=<none>`, `TESTS_DURATION run_msec=49234
   since_engine_start_msec=49418`; the one skip was the ground-position test of the course visuals suite.
3. `tools/dev/import` (after the edits listed below, before the key-device fix): exit 0, no `SCRIPT ERROR:`
   / `Parse Error:` line; the engine registered the changed classes `SimulationDriver` and `CourseVisuals`.
4. `tools/dev/run_tests -- --filter=tests/app`: exit 1, `suites=5 tests=44 failed=1`, `run_msec=3829`.
   The failure: `test_race_screen.gd::test_a_finished_race_restarts_from_the_button_without_a_new_node`
   ("Space on the focused button starts a race: expected [2, 3] but got [2]" and what follows from it).
5. `tools/dev/run_tests -- --filter=tests/input`: exit 1, `suites=2 tests=20 failed=2`: in
   `test_input_contexts.gd` Space, Enter and controller A did not press the focused Button.
6. `tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/probe_focus_key.gd`
   exit 0. Output: `PROBE display=headless root_visible=true root_has_focus=true
   button_visible_in_tree=true`; `PROBE after grab_focus: has_focus=true owner=@Button@2:<Button#27481081353>
   focus_mode=2`; `PROBE after Space by parse_input_event: window_input=2 gui_input=2 pressed=0
   has_focus=true ...`; `PROBE after Enter by push_input: window_input=2 gui_input=4 pressed=0
   has_focus=true ...`; `PROBE ui_accept: [InputEventKey: keycode=4194309 (Enter) ..., InputEventKey:
   keycode=4194310 (Kp Enter) ..., InputEventKey: keycode=32 (Space), mods=none, physical=false,
   location=unspecified, pressed=false, echo=false]` (three key events, no controller button);
   `PROBE space is ui_accept: plain=false exact=false`. Reading: an injected key with device 0 reaches the
   focused control but is not `ui_accept`. `.godot/engine_docs/doc/classes/InputEvent.xml` lists
   `DEVICE_ID_KEYBOARD` = 16 (and `DEVICE_ID_MOUSE` = 32, `DEVICE_ID_EMULATION` = -1).
7. Fix: `tests/input/input_kit.gd` `key()` now sets `device = InputEvent.DEVICE_ID_KEYBOARD`; the claim that
   controller A presses a control in the menu was taken out of `test_input_contexts.gd` (the `ui_accept` of
   a script run holds keys only; what the map of the game run holds was not looked at: unverified).
8. `tools/dev/run_tests -- --filter=tests/input`: exit 0, `suites=2 tests=20 failed=0`, `run_msec=2652`.
9. `tools/dev/run_tests -- --filter=tests/app`: exit 0, `suites=5 tests=44 failed=0`, `run_msec=3813`
   (game manager 6, race screen 10, scripted race runs 3, simulation driver 11, user args 14).
The probe proves the device reading only together with runs 5 and 8 (the same checks failed with device 0
and pass with device 16). Not probed: the device that the built-in events themselves carry.

### Edited in session 5
Scripts that the rendered runs use (so the ten-race run and both capture runs must be made again):
- `scripts/environment/course_visuals.gd`: `_batches` is kept after the build; new
  `batch_boxes(batch: StringName) -> Array[AABB]`.
- `scripts/app/simulation_driver.gd`: new `get_tick_inputs() -> Array[InputFrame]`; the block of
  ARCHITECTURE section 4.7 already shows it.
Tests, run and passing (runs 8 and 9): `tests/app/test_game_manager.gd`, `tests/app/test_race_screen.gd`
(L2 on the real screen), `tests/app/test_scripted_race_runs.gd`, `tests/input/test_input_contexts.gd`,
`tests/input/input_kit.gd` (key device).
**Tests written and NEVER RUN (not even parsed by a test run):**
- `tests/environment/test_course_visuals.gd` (the skip replaced by checks on `batch_boxes`),
- `tests/boot/test_user_args.gd` (reduced to one test; still to be listed in `delete_files`),
- `tests/camera/test_chase_camera.gd`, `tests/racers/test_racer_stand_in.gd`,
- `tests/debug/test_collision_display.gd` (by path and `call` only; its F3 event has device 0, which is
  fine there: the module compares key codes, not actions),
- `tests/capture/test_race_capture.gd` (pinned shot ticks at 60 Hz: g01 90, g02 235, g06 334, g03 396,
  g12 396, g07 434, g08 533, g04 695, g05 1056, g09 1623, g10 2192, g11 3795),
- `tests/architecture/architecture_scan.gd` (`script_paths(folder, skipped_names)`, `raw_declared_classes`,
  `tools_findings(root, layers, allowed_paths)` with `allowed_paths` = exception path -> the one script that
  may hold it, `tools_path_problem`, `scene_change_findings`, `_holds_any`),
- the fixture tree `tests/architecture/fixtures/r9_tools/` (9 scripts),
- `tests/architecture/test_architecture_scan.gd` (new test
  `test_a_script_that_refers_to_the_tools_layer_or_names_a_debug_class_is_found`; it assumes that the
  `clean` fixture tree has no R9 finding: not checked),
- `tests/architecture/test_layer_rules.gd` (new: R9 on the project with `R9_ALLOWED_PATHS`, no autoload,
  no scene change through the scene tree),
- `tests/architecture/test_interface_document.gd` (`"SimulationDriver"` appended to `IMPLEMENTED`).
The whole `tools/dev/run_tests` was NOT run after the edits: the total time is unknown (49.2 s before; the
app suites cost 3.8 s together, of which the three new ones are most).

### Rendered run at the end of session 4 (NOT in COMMANDS.md yet: write it as section 6.6 from this text,
### and say there that a run of the next session replaces it because two scripts changed afterwards)
The command of "Exact next action" step 4 ended with exit code 0. Its output, besides ten `RACE_RUN <json>`
lines that were the ten lines of `rendered_finish_runs.jsonl`: `D3D12 12_0 - Forward+ - Using Device #0:
NVIDIA - NVIDIA GeForce RTX 3080 Ti`, `SHELL_READY screen=race mode=scripted debug_tools=loaded tick_rate=60
course=greybox_01`, `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=111
nodes_most=111 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0 display=Windows
out=res://development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`.
Read back from the file by Grep: every one of the ten lines had `finish_tick` 3794, `finish_fraction`
0.537312303970785, `hashes_equal` true, `clean` true, `dropped_ticks` 0, `nodes_at_start` 111 and
`nodes_at_end` 111, `"start_tick":180`, `"engine_errors":0`, `"problems":[]`, `"viewport":"1920x1080"`,
`"time_scale":1.0`, `"display":"Windows"`, `"driver":"d3d12"`. `frames` per race: 10434, 10435, 10435,
10435, 10436, 10436, 10435, 10435, 10434, 10435. `max_ticks_in_frame`: 3 in race 1 (that frame ended at tick
7, in the countdown), 1 in races 2 to 10. `final_hash` / `samples_hash` of clean_01 to clean_10 were the ten
pairs listed in step 4 below, compared by eye with the headless log of task 01-race-simulation: all equal.
Not read back: `race_seconds`, `wall_seconds`, `frames_drawn`. Beside that run, headless engine commands ran
on the same PC (import, test runs, the boot checks of section 6.5, one `--smoke-frames=30000` used as a
wait). The file `rendered_finish_runs.jsonl` on disk is still the one of that run.

### Done and verified in sessions 2 to 4 (unchanged)
Input map in `project.godot` (`git diff --numstat HEAD -- project.godot` = `366 0`, TD-035, tightened settings
test); `UserArgs` in `scripts/app` with `tests/app/test_user_args.gd`; sampler, settings, contexts with
`tests/input/test_race_input_sampler.gd` (16 tests); `SimulationDriver` with
`tests/app/test_simulation_driver.gd`; the boot hand-over with `tests/boot/test_boot_scene.gd` (15 tests);
shell, race screen, scripted runs, debug module, capture fixture shown to work by real runs (COMMANDS.md
sections 6.1 to 6.5: probes, the 1080p capture run, the boot checks on the editor binary).
Captures at 1920x1080 exist in `evidence/.../captures/` (12 files, made in session 4 before the edits of
session 5). Opened and described in session 4: g01, g03, g04, g09, g10, g11, g12. Not opened: g02, g05, g06,
g07, g08; no 1280x720 capture exists.
**Old paths that a worker cannot delete; list them in `delete_files`:** `scripts/boot/user_args.gd`,
`scripts/boot/user_args.gd.uid`, `tests/boot/test_user_args.gd`, `tests/boot/test_user_args.gd.uid`.
COMMANDS.md holds sections 1 to 6.5. **Append; do not rewrite.**

## Exact next action
1. `tools/dev/import`, then the suites that were never run, one filter per command, and fix what fails:
   `--filter=tests/environment`, `tests/camera`, `tests/racers`, `tests/debug`, `tests/capture`,
   `tests/architecture`, `tests/boot`, `tests/hygiene` (lines of at most 100 columns, a tab counts 4; every
   declaration typed). Then the whole `tools/dev/run_tests`: `TESTS_DURATION` must stay under 60000 ms. If
   it does not, shorten first where whole races are played (`tests/capture`, `tests/app/
   test_scripted_race_runs.gd`, the restart test of `tests/app/test_race_screen.gd`, `tests/debug`).
   Things that may fail and why: `HazardField.bound_at` for a negative race tick in the collision display
   test; the pinned shot ticks; an R9 finding in the `clean` fixture tree; line lengths.
2. Write COMMANDS.md sections: 6.6 (text above), 7 (the nine commands above, then every new one with its
   real output).
3. Record the R9 scan, the autoload check and the scene-change check in ARCHITECTURE section 3.3.
4. With nothing else running on the PC, in the background (about 11 minutes; give 25):
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`
   Expected per race: `finish_tick` 3794, `finish_fraction` 0.537312303970785, `start_tick` 180, and
   `final_hash` / `samples_hash` of `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
   (clean_01 23abd347a94d1d27 / 0b6eb0e8f9e399b0, clean_02 66782f5c00fb5108 / 28289a6bbee6d5a7, clean_03
   66782f5c00fb5108 / 6b9e1217b5f0e421, clean_04 400ce517152ac8ad / 43ee7d28faabbbda, clean_05
   772d7d0535dd12fb / 34c376f1302a571d, clean_06 6fc88bcfbbf6a706 / 45f01b7daf0a0040, clean_07
   63771fbae7ed0387 / 183c91cc4786fec6, clean_08 1600036b8d4fce03 / 5a8306f68d99c6bf, clean_09
   1752a8da8b33681f / 1a140f633ab56b48, clean_10 1bae848fb88b7d61 / 0b0e419f369285fb). Run no engine command
   beside it (write documents meanwhile). Record the whole output and the line-by-line comparison.
5. Both capture runs, one after the other (about 65 s each):
   `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-playable-race-loop/captures`
   and the same with `--resolution 1280x720`. Read all 24 PNG files; write CAPTURES.md (rows by
   `docs/VISUAL_REFERENCE_MAP.md` section 4.6: id and file, reference none, scene
   `res://scenes/capture/race_capture.tscn`, commit 87a509f with a dirty tree, seed 20261201, requested and
   reached size, windowed, no quality preset, Forward+ on d3d12, engine 4.8.stable, camera 8.0 m behind,
   4.5 m above, FOV 62, pitch 18, one sun and a plain sky colour, fixture and state, command, date, what
   was seen; every image is labelled "TEMPORARY GREYBOX").
6. Boot checks again only if `scripts/boot/boot.gd` or the shell changes (they have not in session 5).
7. Documents (list below), then `tools/dev/import`, the whole `tools/dev/run_tests`, structured output.

## Documents owed (written so far: TD-035, and the driver block of ARCH 4.7 with `get_tick_inputs`)
- `docs/TECHNICAL_PLAN.md`: **TD-036** boot hand-over and the place of `UserArgs` (supersedes TD-021 item 4
  and the `override.cfg` step of TD-027: add "superseded by TD-036" notes), **TD-037** input sampling rules,
  contexts and the driver. The scripts already cite both numbers.
- `docs/ARCHITECTURE.md`: status line; 1.1 state column; 1.2 rows `scripts/boot` (no `user_args.gd`) and
  `scripts/app` (holds `UserArgs`, the race screen script, the scripted runs); 1.3 (`scenes/race` etc.
  exist); 1.4 (race screen script in `scripts/app`: refinement of the scene-and-script rule); 2.2, 2.3, 2.4;
  3.3 (R9 scan, autoload and scene-change checks); 4 intro (says this task is still running); 4.7; section 5
  rows Input, Application shell and driver, Racer visual, Camera, Environment, Debug tools, Capture fixtures
  (state "built, gate pending" with evidence path). A block added to section 4 for an existing class must
  show every public declaration (`tests/architecture/test_interface_document.gd`).
- `docs/BENCHMARKING.md` section 12 (`--run=benchmark`; verified on the editor binary only; the exported
  build is task `01-input-latency-tick-rate`).
- `docs/TESTING_GUIDE.md` (new commands and suites; a key injected by a test needs the keyboard device id),
  `docs/KNOWN_ISSUES.md` (KI-017, KI-038, KI-040 resolved with evidence; KI-026 names the mechanism; new:
  the first frames of a rendered race can drop ticks, seen as 3 dropped ticks in the probe of session 4;
  new: whether controller A is `ui_accept` in the game run is unverified),
  `docs/DEVELOPMENT_STATUS.md` (one row in the Phase 01 task log).

## Open problems
- A worker cannot move or delete files: old paths become stubs listed in `delete_files`. The probe files
  `probe_headless_one_race.jsonl`, `probe_rendered_one_race.jsonl` and `probe_focus_key.gd` in the evidence
  folder are real and stay as evidence.
- Test time: 49.2 s of 60 s before the suites of session 5; the total after them is not measured.
- Budget: about 12 of 60 USD used in session 5.
