# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor).

## State at the end of session 7 (2026-12-24; stopped by the supervisor at 77 % context, status partial)
HEAD is still 87a509f; nothing of this task is committed. **All code is done. What is left is three
documents, one short rendered check, and the final import and test run.**

### Done and verified in session 7
- **The ten-race rendered run is finished and logged**: `COMMANDS.md` section 8.2 (whole output read in a
  tool result: ten `RACE_RUN` lines, `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 ... node_growth=0
  max_ticks_in_frame=2 dropped_ticks=0`, exit code 0; every hash pair, finish tick 3794 and fraction equal
  the headless values; nodes 111 / 111 in every race). `rendered_finish_runs.jsonl` is the file of this
  run. **Do not run it again.**
- One test added: `tests/app/test_scripted_race_runs.gd`
  `test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal`;
  `tools/dev/run_tests -- --filter=tests/app/test_scripted_race_runs`: exit 0, `suites=1 tests=4 failed=0`
  (COMMANDS.md section 8.3). No script or scene was changed in session 7.
- `docs/TECHNICAL_PLAN.md`: TD-036 and TD-037 written; notes under the headings of TD-021 and TD-027.
- `docs/KNOWN_ISSUES.md`: complete (KI-043 brought up to date). Next free id: KI-047.
- `docs/ARCHITECTURE.md`: complete: status line, 1.1, 1.2 (rows app, boot), 1.3, 1.4 refinement, 2.2 and 2.3
  intros and Boot row, 2.4, 3.3 (R9, R10, scene change), 4 intro, 4.7 text, new 4.18, section 5 intro and
  the rows Boot scene ("00, 01", partly implemented), Race, Input, Application shell and driver, Racer
  visual, Camera, Environment, Debug tools, Capture fixtures. No `gdscript` block was added.
- `COMMANDS.md` holds sections 1 to 8.3. Append; never rewrite.

### NOT verified yet (the whole test run was last green in session 6, before the document edits)
`tests/architecture` reads ARCHITECTURE sections 1.2, 2.1 and every `gdscript` block; `tests/project` reads
TECHNICAL_PLAN; `tests/data` looks for table text in TD-031 and TD-033 (not touched). After the document
edits session 7 ran `--filter=tests/architecture` (3 suites, 27 tests, failed=0) and `--filter=tests/project`
(2 suites, 10 tests, failed=0): COMMANDS.md section 8.4. It did not run `tools/dev/import` or the whole
`tools/dev/run_tests`. **The whole run is the first thing to do.** COMMANDS.md now holds sections 1 to 8.4;
the sections that the steps below call 8.4 and 8.5 become 8.5 and 8.6.

## Exact next action
1. `tools/dev/import`, then the whole `tools/dev/run_tests`. Expect 67 suites and 585 tests (584 + the new
   one), `failed=0`, `run_msec` under 60000 (51670 in session 6). If `tests/architecture` or
   `tests/project` fails, the cause is a document edit of session 7: repair the document, not the test.
2. Rendered check of `--run=benchmark` on the editor binary (alone, a few seconds):
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=benchmark --warmup=1 --duration=3`
   Expect one `BENCH_RESULT valid=true ...` line and exit code 0 -> COMMANDS.md section 8.4. TD-036
   ("Consequences") says "Verified on the editor binary only (headless and rendered ...)" and links to
   COMMANDS.md "sections 6.1, 6.2, 6.5 and 8": if this run fails, write "headless only" for the benchmark
   target there and in BENCHMARKING section 12.
3. `docs/BENCHMARKING.md` section 12: add the `--run=benchmark` way (the boot scene hands over; no scene path
   and no `override.cfg`; command for an exported build:
   `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 --disable-vsync -- --run=benchmark <args> --out=results/<file>.json`).
   Status: verified on the editor binary only (COMMANDS.md 6.5 headless `valid=false` by design, and 8.4
   rendered); **not verified in an exported build: task `01-input-latency-tick-rate`**; until then the
   `override.cfg` step (procedure step 2 of that section) stays the only verified way for an exported
   build. Also the status paragraph at the top of that document and row KI-026 of its table of points.
4. `docs/TESTING_GUIDE.md`: an update note at the top; section 1 (`UserArgs` is `scripts/app/user_args.gd`;
   count and time of the default run of step 1); section 6 (`tests/app/test_user_args.gd`); section 7
   (without arguments the boot scene now hands over to the shell; `--run=<target>`; unknown target ->
   `BOOT_FAILED`, exit 1); section 9.1/9.5 note that `tests/architecture` now has 27 tests with R9, R10 and
   the scene-change check; a new section 10 "The playable race and the presentation suites": commands
   (playable race: `tools/dev/godot`; `tools/dev/godot -- --run=race`; ten rendered finishes: the command
   of COMMANDS.md 8.2, about 11 minutes, background, nothing beside it, never a changed time scale; capture
   fixture: `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution <1920x1080|1280x720> --
   --out-dir=<res folder>` with optional `--script=<name>`); markers `SHELL_READY`, `SHELL_FAILED`,
   `RACE_RUN`, `RACE_RUNS_SUMMARY`, `RACE_RUNS_FAILED`, `RACE_RUNS_ENGINE_ERROR`, `RACE_CAPTURE_SHOT`,
   `RACE_CAPTURE_RESULT`, `RACE_CAPTURE_FAILED`; suites and tests: `tests/app` 5 / 45, `tests/input` 2 / 20,
   `tests/camera` 1 / 4, `tests/racers` 1 / 5, `tests/environment` 1 / 7, `tests/debug` 1 / 5,
   `tests/capture` 1 / 2, `tests/boot` 2 / 16; rules for injected input: `Input.parse_input_event` then
   `Input.flush_buffered_events()`; a key that must reach a focused control needs
   `event.device = InputEvent.DEVICE_ID_KEYBOARD`; one new event object per injection (helper
   `tests/input/input_kit.gd`); a suite of the debug module reaches it through `call` (R9); the heading
   that `tests/app/test_scripted_race_runs.gd` cites is "Ten rendered finishes": give the paragraph on the
   ten-race command exactly that name.
5. `docs/DEVELOPMENT_STATUS.md`: one row in the table "Phase 01 task log" (read the rows before it for the
   columns), and nothing else unless a summary line there names the number of built tasks.
6. `tools/dev/import` and the whole `tools/dev/run_tests` again after the last document edit -> COMMANDS.md
   section 8.5 with both outputs; final handover; structured output `complete` with `delete_files`:
   `scripts/boot/user_args.gd`, `scripts/boot/user_args.gd.uid`, `tests/boot/test_user_args.gd`,
   `tests/boot/test_user_args.gd.uid` (all four still exist at the end of session 7; if they are gone,
   expect one suite and one test fewer and do not list them).

## Open problems
- A worker cannot move or delete files: old paths are stubs listed in `delete_files`. The probe files
  `probe_headless_one_race.jsonl`, `probe_rendered_one_race.jsonl` and `probe_focus_key.gd` stay as evidence.
- `tests/project` looks for the exact words "**added** to `project.godot`" in TECHNICAL_PLAN: never write
  them in an entry that adds no key.
- Not tested: the warning count of `EngineErrorLog`; the hand-over in an exported build (KI-026).
- Budget: about 11 of 60 USD used in session 7.
