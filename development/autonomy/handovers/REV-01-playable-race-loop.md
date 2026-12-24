# Handover: REV-01-playable-race-loop (independent review of 01-playable-race-loop)

Reviewed snapshot of session 3: `a6a7bea6cf0effa36cf0bdb0135729f0419d5028` (working tree on HEAD `87a509f`).
Session 2 had `5ecdc22ccc24c9badb0d4f93614988ae7ccc1286`; the difference is the reviewer's own files. Two
`find ... -newer` calls in session 3 showed that no file under `scripts`, `scenes`, `resources`, `tests`,
`docs`, `tools`, `project.godot` or the builder's evidence folder is newer than the builder's handover
(2026-12-24 09:00:41 +0200). Session 3 ran 2026-12-24 from about 11:58 to 12:13 +0200 (file times).

## State when session 3 returned (supervisor wrap-up at 75 % context; status partial)

**No defect found. All twelve criteria AC1 to AC12 are judged PASS on evidence that the reviewer read,
opened or reproduced (list below). The reviewer's own ten-race rendered repeat is now complete and clean.
Not done, because the wrap-up came first: two cheap extra reproductions (next action, steps 2 and 3). Neither
is a criterion of its own.**

### Reproduced in session 3 (each its own Bash call, repository root)
- `tools/dev/import`: exit 0, two DONE blocks, no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line.
- `tools/dev/run_tests`: exit 0, `TESTS_DURATION run_msec=51268`, `TESTS_INFO passed=584 skipped=0
  engine_warnings=0`, `TESTS_SUMMARY suites=66 tests=584 failed=0`; the two deliberate `ERROR: probe error`
  blocks of `tests/app/test_scripted_race_runs.gd:190` / `:198`; no `SCRIPT ERROR:`, no `Parse Error:`.
- `git diff HEAD -- project.godot`: one hunk, added lines only (section `[input]`, ten actions; every key
  code, axis and button checked by hand against 01 "Inputs").
- `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/REV-01-playable-race-loop/rendered_finish_runs_review_s3.jsonl`
  (background, alone, 11:59:37 to about 12:10 +0200): exit 0; `SHELL_READY screen=race mode=scripted
  debug_tools=loaded tick_rate=60 course=greybox_01`; `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0
  tick_rate=60 nodes_first=111 nodes_most=111 node_growth=0 max_ticks_in_frame=2 dropped_ticks=0
  time_scale=1.0 display=Windows`; no `ERROR` line. The file has ten lines: each `clean` true,
  `hashes_equal` true, finish tick 3794, fraction 0.537312303970785, `final_hash` / `samples_hash` equal to
  `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl` (compared line by line), nodes
  111 / 111, 1920x1080, time scale 1.0, frames 10433 to 10439 all drawn, most ticks in one frame 2 (race 1,
  frame ending at tick 2) and 1, dropped 0.
- Session 2 (same tree): `tools/dev/godot --headless -- --smoke-frames=120` -> `BOOT_OK`, exit 0;
  `-- --run=bogus` -> `BOOT_FAILED unknown target ...`, exit 1; `-- --run=benchmark --warmup=0 --duration=1`
  -> one `BENCH_RESULT` line, exit 0; `git diff HEAD --numstat -- project.godot` -> `366 0`.

### Evidence per criterion (all PASS)
- AC1: diff of `project.godot`; `docs/TECHNICAL_PLAN.md` TD-035 item 1 (names the ten keys);
  `tests/project/test_project_settings.gd` (7 tests; KI-038 rejection on two merely mentioned keys).
- AC2: `tests/input/test_race_input_sampler.gd` (16 tests, events injected through the engine);
  `scripts/input/race_input_sampler.gd`.
- AC3: `tests/app/test_race_screen.gd` (10 tests on the real shell and screen);
  `tests/input/test_input_contexts.gd` (4 tests).
- AC4: `tests/app/test_simulation_driver.gd` (11 tests, 60 and 120 Hz, synthetic frame times);
  `scripts/app/simulation_driver.gd`.
- AC5: `scripts/boot/boot.gd`; `tests/boot/test_boot_scene.gd` (15 tests); the commands of session 2;
  `--run=race` in the rendered run above; `application/run/main_scene` untouched by the diff.
- AC6: no `[autoload]` section; `change_scene_to` only in a comment; every script of `scripts/core`,
  `scripts/movement`, `scripts/race` extends `RefCounted` or `Resource`; `DebugTools` / `CollisionDisplay`
  named only in `scripts/debug`; `tests/architecture` (27 tests; R9 fixtures, R10, scene-change scan).
- AC7: `tests/environment/test_course_visuals.gd` (70 proxies, 60 and 120 Hz, tolerance 0.002 m, scheduled
  blocker at five ticks and half-way between two ticks).
- AC8 / AC9: builder's `rendered_finish_runs.jsonl` (ten lines read whole, equal to the headless log) and
  `COMMANDS.md` section 8.2 (the one logged command, exit 0); the reviewer's repeat above;
  `scripts/app/scripted_race_runs.gd`; `test_a_finished_race_restarts_from_the_button_without_a_new_node`.
- AC10: all 24 captures opened in session 3; each shows the state that `CAPTURES.md` names and the complete
  `TEMPORARY GREYBOX ... not production art` label; `CAPTURES.md` has the fields of VISUAL_REFERENCE_MAP
  4.6; `scripts/capture/race_capture.gd` (fixed ticks, real shell and screen).
- AC11: `tests/app/test_game_manager.gd` (check injected, both answers); `scripts/app/user_args.gd` with
  `tests/app/test_user_args.gd` (14 tests); boot and benchmark suites pass.
- AC12: import and tests above (51.3 s); `docs/KNOWN_ISSUES.md` rows KI-017, KI-038, KI-040 ("Resolved on
  2026-12-24" with evidence) and KI-026 (names the mechanism, OPEN) read whole; `docs/BENCHMARKING.md`
  section 12 block "The boot argument `--run=benchmark`" (line 739) read; `docs/TESTING_GUIDE.md` section 10
  (line 592); task log row `docs/DEVELOPMENT_STATUS.md` line 234; `docs/ARCHITECTURE.md` (238 changed lines,
  26 mentions of the task; interface-document suite passes).

## Exact next action (fresh session; about ten minutes)
1. `git status --short` and one `find scripts scenes resources tests docs project.godot tools -type f -newer
   development/autonomy/handovers/01-playable-race-loop.md` (expected: no output). Nothing else to re-verify.
2. Each alone: `tools/dev/godot --headless -- --smoke-frames=120` (BOOT_OK, exit 0);
   `tools/dev/godot --headless -- --run=bogus` (BOOT_FAILED, exit 1);
   `tools/dev/godot --headless -- --run=benchmark --warmup=0 --duration=1` (one BENCH_RESULT line, exit 0).
3. Optional extra beyond the criteria, written in session 3 and **never run**:
   `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-playable-race-loop/probe_playable.gd`
   (boot scene without arguments, driver on engine frame time, injected A and W; expected `REV_PROBE` lines,
   `REV_PROBE_RESULT problems=0`, exit 0, about 5 s). A parse or script error of the probe is a defect of the
   probe, not of the task: then drop it and say so.
4. Do NOT repeat import, tests, the 24 captures, the ten-race run or the code reading. Return the structured
   verdict: task_id `REV-01-playable-race-loop`, reviewed_task_id `01-playable-race-loop`, reviewed_sha as
   given in the new task prompt; verdict PASS unless step 2 or 3 shows a real defect of the task.

## Notes for the verdict (none is a defect of this task)
- The default test run prints two deliberate `ERROR:` blocks (builder's declared finding; quiet form proposed).
- `docs/DEVELOPMENT_STATUS.md` says "67 suites and 585 tests" and that the old `UserArgs` files "are stubs
  until the supervisor deletes them"; they are deleted now (66 / 584, which the row also states). Task
  `01-status-docs` owns the head of that document.
- The default run takes 51 to 53 s of its 60 s: little room is left for the suites of the next tasks (TD-022).
- Declared unverified by the builder and not criteria here: exported build (KI-026, task
  `01-input-latency-tick-rate`), physical controller (KI-007, KI-044), a person playing; the playable race
  without a script was never started rendered by the builder or by the reviewer.
- A reviewer returns "partial" by adding `"status": "partial"` to the structured output
  (`tools/fourward_autonomy/fwa/telemetry.py` line 242); without that field the verdict is final.
- `tasklist` was denied in session 2; nothing was denied in session 3.
