# Handover: 01-playable-race-loop

## Goal
Playable greybox race: input map, sampler, SimulationDriver, application shell, boot hand-over, race screen,
scripted mode with rendered ten-finish log, debug collision display, capture fixtures, documents.
Acceptance criteria: the task prompt (supervisor).

## State in session 8 (2026-12-24), written at the supervisor's checkpoint (66 % context)
HEAD is still 87a509f; nothing of this task is committed. **All code, all evidence and all documents are
done. What is left is the closing run and the closing notes (see "Exact next action").**

### Done and logged in session 8 (`COMMANDS.md` section 9; no script or scene under `scripts/`, `scenes/` or
`tests/` was changed in session 8)
- 9.1 `tools/dev/import`: exit 0, no error line.
- 9.2 whole `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=67 tests=585 failed=0`, `run_msec=51446`,
  skipped 0, engine_warnings 0. **This run was made BEFORE the document edits of session 8.**
- 9.3 rendered `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=benchmark
  --warmup=1 --duration=3`: one `BENCH_RESULT valid=true ... viewport=1920x1080`, exit 0.
- 9.4 new read-only evidence tool `compare_finish_logs.gd` (evidence folder):
  `tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/compare_finish_logs.gd`
  -> `COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[111] most_ticks_in_one_frame=2`, exit 0.
  Both jsonl files were also read whole by the worker: all 22 headless keys equal in all ten lines.
- 9.5 headless boot checks again: `--smoke-frames=120` -> `BOOT_OK`, exit 0; `--run=bogus` -> `BOOT_FAILED
  unknown target ...`, exit 1; `--bogus` -> `BOOT_FAILED unknown argument: --bogus`, exit 1;
  `--run=benchmark --warmup=0 --duration=1` -> `BENCH_RESULT valid=false ...`, exit 0;
  `--run=race --script-runs=0 --out=res://x.jsonl` -> `SHELL_FAILED ...`, exit 1, no file written;
  `tools/dev/run_tests -- --filter=test_user_args` -> `suites=2 tests=15 failed=0`.
- The ten-race rendered run was NOT run again (the evidence is the run of section 8.2). **Do not run it.**

### Documents written in session 8 (all complete)
- `docs/BENCHMARKING.md`: update note at the top; section 2 "Two ways to start the scene"; section 12 (table
  row, block "The boot argument `--run=benchmark`", note in procedure step 2, smoke-check note); section 14 row.
- `docs/TESTING_GUIDE.md`: top note; section 1 notes; section 3 areas; section 6; section 7 (hand-over
  table); 9.1 architecture row; 9.5 bullet on R9/R10; new section 10 (10.1 commands, 10.2 "Ten rendered
  finishes", 10.3 "Captures of the greybox race", 10.4 areas, 10.5 rules, 10.6 markers, 10.7 not shown).
- `docs/DEVELOPMENT_STATUS.md`: paragraph under "Phase 01 task log" and the row `01-playable-race-loop`.
- `docs/TECHNICAL_PLAN.md`: only the last line of TD-036 "Links" (now names section 9 of COMMANDS.md).
- `docs/KNOWN_ISSUES.md`: KI-026 (names the rendered check, COMMANDS 9.3 and 9.5); KI-043 (wording: the log
  keeps the first frame with the largest tick count, not how many such frames there were).

## Update at the second checkpoint of session 8
- Step 1 below is DONE: `tools/dev/import` exit 0 (two DONE blocks, no error line), then the whole
  `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=67 tests=585 failed=0`, `TESTS_DURATION
  run_msec=51335 since_engine_start_msec=51521`, skipped 0, engine_warnings 0. This run came AFTER every
  edit of a document that a test reads (TECHNICAL_PLAN, ARCHITECTURE); the only edit after it is a note in
  `docs/TESTING_GUIDE.md` section 2, a document that no test reads.
- That note records a finding: the error-log test of session 7 prints two deliberate `ERROR:` blocks
  ("probe error ...") in the default run, which section 2 of the guide said never appear. No code was
  changed for it (the state is verified green; the supervisor's check looks for `SCRIPT ERROR:` and
  `Parse Error:` only). A quiet form is proposed as a follow-up task in the structured output.
- **Next: steps 2, 3 and 4 below, nothing else.**

## FINAL state of session 8: the task is complete; status `complete` was returned
- Steps 2 and 3 are DONE: `COMMANDS.md` holds section 9.6 (final import and whole run, the finding on the
  two deliberate `ERROR:` blocks, the correction to section 8.2, "What was not run") and a current status
  line at its top. `docs/DEVELOPMENT_STATUS.md` names the `ERROR:` exception in the row of this task.
- `git status --short` at the end: only files of this task's scope and the supervisor's own three files.
  The four stub files of the old `UserArgs` paths still exist and are in `delete_files`.
- Nothing is left to do for this task. If a later session is started anyway: run `tools/dev/import` and
  `tools/dev/run_tests` (expect 67 suites / 585 tests, or 66 / 584 after the stubs are deleted) and return
  `complete`; do not run the ten-race command again.
- Proposed follow-up (in the structured output): a quiet test of `EngineErrorLog` (direct calls of
  `_log_error`, the warning count included) and a logged probe command for the real engine path, so that the
  default run prints no `ERROR:` line again.

## Exact next action
1. (DONE, see above) `tools/dev/import`, then the whole `tools/dev/run_tests` (each its own Bash call).
   Expect exit 0,
   `suites=67 tests=585 failed=0`, `run_msec` under 60000. If `tests/project` or `tests/data` fails, the
   cause is the one-line edit of TD-036 "Links" in `docs/TECHNICAL_PLAN.md`; if `tests/architecture` fails,
   look at `docs/ARCHITECTURE.md` (not edited in session 8). Repair the document, not the test.
2. Append to `COMMANDS.md` a section 9.6 "Final import and whole run after the last document edit" with both
   outputs, a paragraph "What was not run" (the playable race without a script as a command: no end by
   itself; nothing in an exported build; the ten-race command in session 8) and a correction note: section
   8.2 says the frame of 2 ticks happened "once"; the log only keeps the FIRST frame with the largest count,
   so "once" is not shown (the documents already say it correctly).
3. Fix the stale status line at the top of `COMMANDS.md` ("State of this file: session 2 ... not finished"):
   replace it with "State of this file: session 8, task finished; sections 1 to 9".
4. Structured output `complete`, commit message `feat(app): add playable greybox race with input, driver,
   shell and race screen`, `delete_files`: `scripts/boot/user_args.gd`, `scripts/boot/user_args.gd.uid`,
   `tests/boot/test_user_args.gd`, `tests/boot/test_user_args.gd.uid` (all four existed at the start of
   session 8; after their deletion the run has 66 suites and 584 tests).

## Open problems (none blocks the task)
- A worker cannot move or delete files: the old `UserArgs` paths are stubs listed in `delete_files`.
- `tests/project` looks for the exact words "**added** to `project.godot`" in TECHNICAL_PLAN: never write
  them in an entry that adds no key.
- Not verified, and said so in the documents: anything in an exported build (KI-026; task
  `01-input-latency-tick-rate`), a physical controller (KI-007), controller A on a focused control (KI-044),
  a person playing the race (no worker pressed a key in a window; the playable race has no end by itself and
  was never started as a command), the warning count of `EngineErrorLog`.
- Optional, only if context allows: open a few of the 24 captures again as a spot check of `CAPTURES.md`
  (session 6 opened and described all 24; nothing changed since).
