# Handover: REV-01-playable-race-loop (independent review of 01-playable-race-loop)

Reviewed snapshot: `5ecdc22ccc24c9badb0d4f93614988ae7ccc1286` (working tree on HEAD `87a509f`).
Reviewer session 2, 2026-12-24, 11:45 to about 12:40 SAST. Read-only review; the only files written are this
handover (on the supervisor's instruction) and files under
`development/autonomy/evidence/REV-01-playable-race-loop/` (`REVIEW_NOTES.md`, the two `.jsonl` files).

## State when session 2 returned (supervisor wrap-up at 75 % context; status partial)

**No defect was found. All twelve criteria AC1 to AC12 were judged PASS on evidence that the reviewer read,
opened or reproduced. No issue is open. The one thing that was not finished is the reviewer's own repeat of
the rendered ten-race run: it was still running (4 of 10 races written, all four clean and equal to the
headless log) when the session had to return.**

### Reproduced by the reviewer in session 2 (each its own Bash call, repository root)
- `tools/dev/import`: exit 0, two DONE blocks, no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line.
- `tools/dev/run_tests`: exit 0, `TESTS_DURATION run_msec=53414`, `TESTS_INFO passed=584 skipped=0
  engine_warnings=0`, `TESTS_SUMMARY suites=66 tests=584 failed=0`. Two deliberate `ERROR: probe error`
  blocks from `tests/app/test_scripted_race_runs.gd:190` and `:198` (declared by the builder; no
  `SCRIPT ERROR:`, no `Parse Error:`). The four old `UserArgs` stubs are deleted in the tree (66 / 584).
- `tools/dev/godot --headless -- --smoke-frames=120`: `BOOT_OK frames=120 ...`, exit 0.
- `tools/dev/godot --headless -- --run=bogus`: `BOOT_FAILED unknown target: bogus (--run=<target> knows:
  benchmark, race)`, exit 1.
- `tools/dev/godot --headless -- --run=benchmark --warmup=0 --duration=1`: one `BENCH_RESULT valid=false
  reason="headless display server: nothing is rendered" ...` line, exit 0.
- `git diff HEAD --numstat -- project.godot`: `366 0`.
- `git status --short -- scripts/core scripts/movement scripts/race scripts/benchmark resources`: empty.
- `find scripts scenes resources tests project.godot -type f -newer <g01 capture 1920x1080>`: only
  `tests/app/test_scripted_race_runs.gd` (the test added in the builder's session 7). So no script or scene
  changed after the captures (08:17) or after the builder's ten-race run (08:41): the evidence is current.
- Background (Bash id `b1jxv9gos`, started about 12:10): `tools/dev/capture res://scenes/boot/boot.tscn
  --resolution 1920x1080 -- --run=race --script-runs=10
  --out=res://development/autonomy/evidence/REV-01-playable-race-loop/rendered_finish_runs_review.jsonl`.
  Seen so far: `SHELL_READY screen=race mode=scripted debug_tools=loaded tick_rate=60 course=greybox_01` and
  four `RACE_RUN` lines (clean_01 to clean_04): `clean` true, finish tick 3794, fraction 0.537312303970785,
  `final_hash` / `samples_hash` equal to the headless log, nodes 111 / 111, viewport 1920x1080, time scale
  1.0, frames 10426 to 10438 all drawn, most ticks in one frame 2 (race 1) and 1, dropped 0.

### Criteria (all PASS; evidence)
- AC1: `project.godot` read whole (ten actions, defaults of 01 "Inputs"); TD-035 item 1 names each key;
  `tests/project/test_project_settings.gd` (7 tests; KI-038 rejection shown on two mentioned keys).
- AC2: `tests/input/test_race_input_sampler.gd` (16 tests, events injected through the engine).
- AC3: `tests/app/test_race_screen.gd` (10 tests, real shell and race screen); `tests/input/test_input_contexts.gd`.
- AC4: `tests/app/test_simulation_driver.gd` (11 tests, 60 and 120 Hz, synthetic frame times).
- AC5: the three commands above; `tests/boot/test_boot_scene.gd` (15 tests); `--run=race` seen starting the
  shell in the background run; `run/main_scene` unchanged.
- AC6: no `[autoload]`; Grep: no `change_scene_to` call, no Node script in the simulation folders, debug
  classes named only in `scripts/debug`; `tests/architecture` (27 tests) with the R9 fixtures.
- AC7: `tests/environment/test_course_visuals.gd` (70 proxies, 60 and 120 Hz, tolerance 0.002 m, scheduled
  blocker at five ticks and half-way between two ticks).
- AC8: builder's `rendered_finish_runs.jsonl` read whole and compared line by line with
  `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl` (all ten equal); logged command in the
  builder's `COMMANDS.md` section 8.2; the reviewer's repeat agrees for the four races seen.
- AC9: nodes 111 at start and end of every race (builder's log and the reviewer's four races);
  `test_a_finished_race_restarts_from_the_button_without_a_new_node`.
- AC10: all 24 capture files opened by the reviewer; each matches `CAPTURES.md` and carries the complete
  `TEMPORARY GREYBOX ... not production art` label at both sizes; record has the fields of
  VISUAL_REFERENCE_MAP 4.6.
- AC11: `tests/app/test_game_manager.gd` (check injected, both answers); `scripts/app/user_args.gd` with
  `tests/app/test_user_args.gd` (14 tests); boot and benchmark suites pass.
- AC12: import and tests as above (53.4 s, under 60 s); `docs/KNOWN_ISSUES.md` KI-017, KI-038, KI-040
  resolved with evidence, KI-026 names the mechanism and stays open; `docs/BENCHMARKING.md` section 12
  (block "The boot argument `--run=benchmark`"), `docs/TESTING_GUIDE.md` section 10, the task log row in
  `docs/DEVELOPMENT_STATUS.md` (line 234), `docs/ARCHITECTURE.md` (26 mentions of the task; the interface
  document suite passes with `SimulationDriver` marked implemented).

## Exact next action (fresh session)
1. Read `development/autonomy/evidence/REV-01-playable-race-loop/rendered_finish_runs_review.jsonl`.
   - Ten lines: check `clean` true, hashes equal to
     `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`, nodes 111 in every line. Done.
   - Fewer than ten lines (the background process ended with session 2): either run the command above again
     in the background (about 11 minutes, `run_in_background`, no other engine command beside it) or judge
     AC8 and AC9 on the builder's logged run, which is current and was verified against the headless log;
     say which was done. The repeat is a reproduction, not a criterion of its own.
2. Do NOT repeat what is listed above (import, tests, boot commands, the 24 captures, the suites): it is done
   and nothing in the tree has changed. Check `git status --short` only to confirm that.
3. Return the structured verdict: task_id `REV-01-playable-race-loop`, reviewed_task_id
   `01-playable-race-loop`, reviewed_sha `5ecdc22ccc24c9badb0d4f93614988ae7ccc1286`; verdict PASS unless
   step 1 shows a race that is not clean or a hash that differs.

## Notes for the verdict (none is a defect of this task)
- The default test run prints two deliberate `ERROR:` blocks (builder's declared finding; quiet form proposed).
- `docs/DEVELOPMENT_STATUS.md` still says "67 suites and 585 tests" and that the old `UserArgs` files "are
  stubs until the supervisor deletes them"; they are deleted now (66 / 584, which the row also states). Task
  `01-status-docs` owns the head of that document.
- The default run takes 53.4 s of its 60 s: little room is left for the suites of the next tasks (TD-022).
- Declared unverified by the builder and not criteria here: exported build (KI-026, task
  `01-input-latency-tick-rate`), physical controller (KI-007, KI-044), a person playing; the playable race
  without a script was not started rendered by the builder or by the reviewer.
- `tasklist` was denied to the reviewer; nothing else was denied.
