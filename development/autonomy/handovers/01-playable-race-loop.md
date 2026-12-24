# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor).

## State at the end of session 6 (2026-12-24; stopped by the supervisor at 76 % context, status partial)
HEAD is still 87a509f (`git rev-parse HEAD` = `87a509fa8c405dea8e0ab46f7c4d5ac033a3bc3a`); nothing of this
task is committed. **All code and all tests are done and pass. No script needs a change any more.** What is
left: the record of the ten-race run, and documents.

### Verified in session 6 (all of it is written into COMMANDS.md sections 6.6, 7.1, 7.2 and 7.3)
- `tools/dev/import`: exit 0, no `SCRIPT ERROR:` / `Parse Error:` line.
- The suites that had never run all pass. Two repairs in test files only: `tests/debug/
  test_collision_display.gd` (helper `_send_f3`: a new event object per injection; one comment wrapped) and
  `tests/architecture/architecture_scan.gd` (one comment wrapped).
- The whole `tools/dev/run_tests` after these repairs: exit 0, `TESTS_SUMMARY suites=67 tests=584 failed=0`,
  `TESTS_INFO passed=584 skipped=0 engine_warnings=0`, `TESTS_DURATION run_msec=51670`.
- Both capture runs (1920x1080 and 1280x720): exit 0, `shots=12 saved=12 failed_checks=0` each; 24 PNG files
  in `evidence/.../captures/`, all opened by the worker; **`CAPTURES.md` is written and complete.**
- **`docs/KNOWN_ISSUES.md` is done** except one sentence (below): header paragraph of this task; KI-017,
  KI-038, KI-040 moved to section E with evidence; KI-026 names the mechanism and stays OPEN; new KI-043
  (long first frames of a rendered race, OPEN, section C), KI-044 (controller button on a focused control,
  UNVERIFIED, section B), KI-045 (unfocused window ignores controllers, OPEN, section C: rest of KI-017),
  KI-046 (rest of KI-040, OPEN, section D). Count: 6 BLOCKED, 9 UNVERIFIED, 20 OPEN, 11 resolved = 46.
  The next free id is KI-047.

### The ten-race rendered run of session 6: NOT finished when the session ended
Command (started in the background after the last script edit, nothing else running beside it):
`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl`
Read from its output while it ran: device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA
GeForce RTX 3080 Ti`; `SHELL_READY screen=race mode=scripted debug_tools=loaded tick_rate=60
course=greybox_01`; six `RACE_RUN` lines, clean_01 to clean_06, each with `finish_tick` 3794,
`finish_fraction` 0.537312303970785, `hashes_equal` true, `clean` true, `dropped_ticks` 0, nodes 111 / 111
and the hash pair of the table below; `frames` 10429, 10434, 10435, 10435, 10435, 10436;
`max_ticks_in_frame` 2 in race 1 (`max_ticks_frame_end_tick` 9), 1 in races 2 to 6. Race 1 also had
`wall_seconds` 63.251145.
A last look before the session ended showed two more `RACE_RUN` lines (clean_07 and clean_08; their
content was not read) and no `RACE_RUNS_SUMMARY` line yet.
**The session ended before races 9 and 10 were seen: the process may have been stopped with it.**

### Headless values to compare the rendered log with (`evidence/01-race-simulation/finish_runs.jsonl`)
Every race: `finish_tick` 3794, `finish_fraction` 0.537312303970785, `start_tick` 180. `final_hash` /
`samples_hash`: clean_01 23abd347a94d1d27 / 0b6eb0e8f9e399b0, clean_02 66782f5c00fb5108 / 28289a6bbee6d5a7,
clean_03 66782f5c00fb5108 / 6b9e1217b5f0e421, clean_04 400ce517152ac8ad / 43ee7d28faabbbda, clean_05
772d7d0535dd12fb / 34c376f1302a571d, clean_06 6fc88bcfbbf6a706 / 45f01b7daf0a0040, clean_07
63771fbae7ed0387 / 183c91cc4786fec6, clean_08 1600036b8d4fce03 / 5a8306f68d99c6bf, clean_09
1752a8da8b33681f / 1a140f633ab56b48, clean_10 1bae848fb88b7d61 / 0b0e419f369285fb.

## Exact next action
1. Grep `development/autonomy/evidence/01-playable-race-loop/rendered_finish_runs.jsonl` for
   `"script":"clean_\d+"`. **Ten lines: the run ended; but its summary line and exit code were not seen, so
   run the command again anyway** (about 11 minutes; run it in the background with 25 minutes, run no engine
   command beside it, write documents meanwhile) so that the whole output with `RACE_RUNS_SUMMARY` and the
   exit code is in a tool result. Fewer than ten lines: the same. Then compare each of the ten lines with
   the table above and write COMMANDS.md section 7.4 (whole output, line-by-line comparison, frames, largest
   number of ticks in one frame, dropped ticks, node counts per race). Say there that an earlier start of
   the same command in session 6 was cut off by the end of that session after six clean races.
2. Bring the one sentence of KI-043 in `docs/KNOWN_ISSUES.md` up to date (it says that races 7 to 10 of the
   session 6 run were still running): replace it by what the logged run shows.
3. Documents below. Then `tools/dev/import`, the whole `tools/dev/run_tests` (under 60000 ms), COMMANDS.md
   section 7.5 with both outputs, the structured output with `delete_files`: `scripts/boot/user_args.gd`,
   `scripts/boot/user_args.gd.uid`, `tests/boot/test_user_args.gd`, `tests/boot/test_user_args.gd.uid`.
COMMANDS.md: append; never rewrite. It holds sections 1 to 7.3.

## Documents still owed
- `docs/TECHNICAL_PLAN.md`: append **TD-036** and **TD-037** after TD-035 (which ends before the heading
  `## 3. Technical approach per phase`); style of TD-035 (Context, Decision, Alternatives, Consequences,
  Status, Links). Add the notes "superseded by TD-036" at TD-021 item 4 (`UserArgs` in `scripts/boot/
  user_args.gd`) and at TD-027 item 2 / its Status line (the `override.cfg` step: replaced for the editor
  binary now, for an exported build once task `01-input-latency-tick-rate` has verified it).
  Facts for TD-036 (from `scripts/boot/boot.gd`, `scripts/app/game_manager.gd`): `application/run/main_scene`
  unchanged; hand-over when no argument at all is given (default target `race`) or with `--run=<target>`;
  `RUN_TARGETS` = `race` -> `res://scenes/app/game_manager.tscn`, `benchmark` ->
  `res://scenes/benchmark/benchmark.tscn`; the target is instantiated, named `Target`, gets
  `user_args = UserArgs.new(user_args.without("run"))` and `embedded`, its signal `run_finished(exit_code,
  report_line)` is connected, and it becomes a child of the boot node, which hides its background and texts;
  no `change_scene_to_file`; `--run` twice or an unknown target prints `BOOT_FAILED ...` with exit code 1
  (`BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark, race)`); `--smoke-frames` and
  `--capture` unchanged. Shell arguments: none = playable race; `--script-runs=<1..10>` with
  `--out=<file>.jsonl`; lines `SHELL_READY screen=race mode=local|scripted debug_tools=loaded|none
  tick_rate=<n> course=<id>`, `SHELL_FAILED ...` (exit 1), `RACE_RUN <json>` per race, `RACE_RUNS_SUMMARY`
  (exit 0 only if all clean and no node growth). Debug module: `res://scenes/debug/debug_tools.tscn`, loaded
  by path only where `GameManager.debug_build_check` (default `Callable(OS, &"is_debug_build")`) says true,
  used through `call` (`attach`, `set_collision_display_visible`, F3 toggles). `UserArgs` =
  `scripts/app/user_args.gd`. Verified on the editor binary only (COMMANDS.md 6.1, 6.2, 6.5, 7.4).
  Facts for TD-037 (from `scripts/input/*.gd`, `scripts/app/simulation_driver.gd`, `race_screen.gd`): the
  sampler takes events in `_input` as they arrive; per action it keeps the sources that are down and the
  presses that no tick has used; a press is one source going down (key, button, one direction of an axis),
  a key echo is none; `sample(tick)` is called once per stepped tick and uses at most one kept press per
  action; axis down at `stick_dead_zone` 0.5, up below 0.6 of it (0.3); lane repeat off by default
  (`lane_repeat_delay_seconds` 0, interval 0.2 s; converted with `seconds_to_ticks`); all four values are
  proposed; `standings` and `options` leave as the signals `standings_changed(shown)` and
  `options_requested` and have no bit; contexts `MENU` and `RACE` (`InputContextState`, owned by the shell,
  in `AppContext`): in `RACE` the sampler marks its events as handled, in `MENU` it takes none and frames are
  empty; a context change and a lost window focus release everything; the race screen sets `RACE` at the
  start of a race and `MENU` at its end and then gives the focus to the restart button. Driver: accumulator,
  at most `max_ticks_per_frame` ticks per frame, the rest dropped and counted, `TICK_EPSILON` 1e-9, states of
  the last two ticks, fraction 0 to 1, process priority -10 so that it advances before the screen draws;
  per tick: input provider, step, copy state, publish events, `tick_completed`. Scripted mode uses
  `InputScriptPlayer` as provider. Tests: `tests/input/*`, `tests/app/test_simulation_driver.gd`,
  `tests/app/test_race_screen.gd` (L2). A test that injects a key sets `InputEvent.DEVICE_ID_KEYBOARD`.
- `docs/ARCHITECTURE.md` (section starts by line: 1.1 at 49, 1.2 at 68, 1.3 at 95, 1.4 at 126, 2.2 at 151,
  2.3 at 186, 2.4 at 206, 3.3 at 277, 4 intro at 323, 4.7 at 748, 5 at 2109): status line at the top; 1.1
  state column (new folders under `scripts/`, `scenes/`, `tests/`; `[input]` addition TD-035); 1.2 rows
  `scripts/boot` (no `user_args.gd`) and `scripts/app` (holds `UserArgs`, `race_screen.gd`, the scripted
  runs, `EngineErrorLog`); 1.4 (the script of the race screen lives in `scripts/app`: refinement of the
  scene-and-script rule, plan section 3 item 1); 2.2 and 2.3 intro states and the Boot row; 2.4 (built for
  solo play: steps 1, 2, 4 as `RaceScreen` provider, 7, 8); 3.3 (built: R9 scan `tools_findings` with
  `R9_ALLOWED_PATHS` in `tests/architecture/test_layer_rules.gd`, no-autoload check, scene-change check
  `scene_change_findings`); 4 intro (says this task is still running); 4.7 text on how the screen uses the
  driver; section 5 rows Boot scene, Input, Application shell and driver, Racer visual, Camera, Environment,
  Debug tools, Capture fixtures: "built, gate pending", task id, evidence path. A `gdscript` block for a new
  class is optional; if added it must show every public declaration, and the class goes into `IMPLEMENTED`
  of `tests/architecture/test_interface_document.gd`.
- `docs/BENCHMARKING.md` section 12 (`--run=benchmark`; verified on the editor binary only; the exported
  build is task `01-input-latency-tick-rate`; until then the `override.cfg` step stays the verified way).
- `docs/TESTING_GUIDE.md` (new commands: the playable race, `--run=race`, `--script-runs` with `--out`, the
  capture fixture; new suites `tests/app`, `input`, `camera`, `racers`, `environment`, `debug`, `capture`;
  a key injected by a test needs the keyboard device id; one event object per injection).
- `docs/DEVELOPMENT_STATUS.md` (one row in the "Phase 01 task log" table, columns as the rows before it).

## Open problems
- The result of session 6 already listed the four old paths in `delete_files`. Glob `scripts/boot/*` and
  `tests/boot/*` first: if the four paths are gone, the supervisor deleted them; then do not list them again,
  expect one suite and one test fewer (66 suites, 583 tests), and say so in COMMANDS.md section 7.5. No
  script, test or scene refers to the old paths (Grep of `boot/user_args|boot/test_user_args` in session 6:
  no match).
- A worker cannot move or delete files: old paths are stubs listed in `delete_files`. The probe files
  `probe_headless_one_race.jsonl`, `probe_rendered_one_race.jsonl` and `probe_focus_key.gd` stay as evidence.
- Budget: about 9 of 60 USD used in session 6.
