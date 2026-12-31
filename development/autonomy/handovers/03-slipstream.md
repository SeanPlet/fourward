# Handover: 03-slipstream

(Rewritten compactly in session 9. The history of sessions 1 to 8 is in
development/autonomy/evidence/03-slipstream/COMMANDS.md sections 1 to 11 and in the documents; do NOT read
COMMANDS.md whole, and never read `test_times_session5.txt` (58k tokens) or `whole_run_probe.txt` whole.)

## Goal
01 "Slipstream / overtaking" as passive FLOW with its guards D1 to D6 (docs/plans/PHASE_03.md section 4.4).
**Everything is done and proved except ONE acceptance point: "run_msec recorded under 60 s"** (four whole default
runs of the tree of session 8: 60101, 60149, 60561, 60356 ms; before the task 58278). The documents and
COMMANDS.md (head, 9.5, 10, 11) already say "NOT met" with those four values (KI-066 OPEN).

## SESSION 10 (the last one): what was done, in order
- `git status --short` and the Grep for the probe: the tree is the one of the end of session 9 (clean).
- Lever 1 (write cursor in `scripts/core/canonical_writer.gd`) TRIED AND NOT KEPT: `writer_probe.gd` (new, in
  the evidence folder), best of nine of 1000 rounds of 330 values / 2100 bytes: cursor 97891 us, resizing
  (the writer of HEAD) 102197 us = 4 % of the writer loop, at most 0.05 s of a whole run; equal bytes. The file
  was written back to its HEAD text: `git status --short scripts/core tests/harness` prints nothing.
  Snapshot with the HEAD writer... (the probe timed it with the cursor writer: solo 20672 us, four 82369 us
  per 1000). Levers 2 and 3 NOT tried (expected 0.1 to 0.3 s each, files of other tasks, context).
- `tools/dev/import` -> exit 0.
- Whole default run 1 of session 10: `tools/dev/run_tests` -> exit 0, `suites=135 tests=983 failed=0`,
  `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=19 included=0`, `passed=983 skipped=0
  engine_warnings=0`, `run_msec=59247 since_engine_start_msec=59469`; slowest: recorded scripts 5635,
  no tunnelling 4274, hygiene 3448; slipstream suites 268, 336, 211 ms; guard repeat 931, determinism 1752.
- Whole default run 2 of session 10: exit 0, `suites=135 tests=983 failed=0`, `TESTS_HELD files=73
  changed=0`, `TESTS_LONG held_back=19 included=0`, `passed=983 skipped=0 engine_warnings=0`,
  `run_msec=59940 since_engine_start_msec=60163` (60 ms under); slowest: recorded scripts 5700, no tunnelling
  4327, hygiene 3481; slipstream suites 266, 339, 229 ms; guard repeat 885, determinism 1816.
- Whole default run 3 of session 10: exit 0, `suites=135 tests=983 failed=0`, `TESTS_HELD files=73
  changed=0`, `TESTS_LONG held_back=19 included=0`, `passed=983 skipped=0 engine_warnings=0`,
  `run_msec=59950 since_engine_start_msec=60171` (50 ms under); slowest: recorded scripts 5860, no tunnelling
  4213, hygiene 3479; slipstream suites 269, 326, 223 ms; guard repeat 894, determinism 1786.
- **RESULT: the four whole default runs of the final tree are 59279 (session 9), 59247, 59940, 59950 ms: all
  under 60000 ms, by 50 to 753 ms. The point "run_msec recorded under 60 s" is MET, with a thin margin (say
  so everywhere; KI-066 stays OPEN for the target of 50 s and the missing headroom; propose ONE task for the
  test time in the result).**
- `writer_probe.gd` rewritten so that it holds both writers (`CursorWriter`, `ResizingWriter`) and times the
  snapshot with the writer of the tree; second run: cursor 91161 us, resizing 102265 us; snapshot solo 21052
  us, four racers 99461 us per 1000 (first run, cursor in the tree: 20672 and 82369). Not kept: at most 0.1
  to 0.3 s of a run, and three more whole runs would have been needed.
- Long run of session 10: `tools/dev/run_tests -- --long` -> exit 0, `suites=135 tests=1002 failed=0`,
  `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=0 included=19`, `passed=1002 skipped=0
  engine_warnings=0`, `run_msec=102931 since_engine_start_msec=103151`; slowest: flow speed 14269, skilled vs
  safe 10114, recorded scripts 9071; slipstream guards 8 tests 818 ms, rules 349, snapshots 234; guard repeat
  904, determinism 6 tests 2962.
- NEXT: the documents (list in the plan below, "If all three are under 60000 ms"), COMMANDS.md sections
  12.4 to 12.6 with the head, 9.5 and 11, then the structured result `complete`.

## STATE OF THE TREE AT THE SUPERVISOR CHECKPOINT OF SESSION 9 (65 % context)
**UPDATE (later in session 9): the probe and the two mutations are REMOVED.** Grep
`MUTATION|_probed_|probe\[|_probe_line|probe_before|SimHash\.probe` in scripts/, tests/, scenes/, resources/
finds nothing; `git status --short scripts/core scripts/race tests/harness` lists the four files of the task
under scripts/race alone. The two lists below are history. After the removal: `tools/dev/import` exit 0;
`tools/dev/run_tests -- --filter=tests/architecture/` -> exit 0, `suites=3 tests=32 failed=0`, `run_msec=8769`;
`-- --filter=tests/hygiene/` -> exit 0, `tests=7 failed=0` (suite 3861 ms, `run_msec=9108`);
`-- --filter=tests/flow/test_skill_guard_repeat` -> exit 0, `tests=1 failed=0` (920 ms, `run_msec=8496`);
`-- --filter=tests/race/test_race_determinism` -> exit 0, `tests=5 failed=0` (1839 ms, `run_msec=9521`,
`TESTS_LONG held_back=1`). Grep `hashes_after|\.hashes\b` in tests/, scripts/, scenes/: only a local of
tests/race/step_cost.gd, so no other script reads the two renamed fields.
For COMMANDS.md section 12 (NOT written yet): the probe run was `tools/dev/run_tests` -> exit 1,
`TESTS_SUMMARY suites=135 tests=983 failed=3` (the probe's own lines: the interface document test named the
wrappers; the cut output did not show the other two), `TESTS_HELD files=73 changed=0`, `TESTS_LONG
held_back=19`, `TESTS_DURATION run_msec=61651`; before the two bite mutations: guard repeat `tests=1 failed=0`
(950 ms, `run_msec=8650`), determinism `tests=5 failed=0` (1876 ms, `run_msec=9576`); the bite runs: guard
repeat with `first.states[maxi(0, offset - 1)]` -> exit 1, `tests=1 failed=1` (e.g. "dodge replayed from 0: 30
ticks with another hash"); `-- --filter=test_race_determinism.gd::test_a_snapshot_restored` with
`states_after.get(tick - 1, states_after[tick])` -> exit 1, `tests=1 failed=1` ("replayed ticks with other
bytes ... expected <0> but got <29>", 15 in the last window).
**THE WHOLE DEFAULT RUN AFTER THE REMOVAL WAS MADE (end of session 9): `tools/dev/run_tests` -> exit 0,
`TESTS_SUMMARY suites=135 tests=983 failed=0`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=19
included=0`, `TESTS_INFO passed=983 skipped=0 engine_warnings=0`, `TESTS_DURATION run_msec=59279
since_engine_start_msec=59507`: the FIRST run under 60 s (721 ms under), with the two byte comparisons (guard
repeat 895 ms, determinism 1785 ms in it). ONE run only: NOT claimed as met (the spread of one tree is 0.46 to
0.87 s). The tree is green and clean. No long run was made in session 9.**
**COMMANDS.md section 12 IS WRITTEN** (12.1 the probe run and its totals, 12.2 the two changes with their runs
and bite runs, 12.3 the removal, the checks and the run of 59279 ms; headed "work in progress"); the last row of
its section 11 names section 12. The head of COMMANDS.md (lines 15 to 18), 9.5 and every document still say
"NOT met" with the four old values: that is still the honest state until three runs are made.
**SESSION 9 ENDED HERE (supervisor wrap-up at 78 % context; returned status partial). EXACT NEXT ACTION for
session 10 (the last one): the plan below. Shortest safe path: lever 1 (and 2 only if it is quick), then
`tools/dev/import`, three whole default runs, one long run, then the documents and the result. If context
is short, skip the levers: take the three runs and the long run on this tree and write what they show.**
A whole default run prints about 14k tokens when its output is not cut: plan the context for four of them.
(Earlier state: a temporary counting probe (`MUTATION PROBE`, four files) and two bite mutations
(`# MUTATION`, two test files) were in the tree.)
Kept changes of session 9 (both pass: guard repeat `tests=1 failed=0`, 950 ms alone; determinism `tests=5
failed=0`, 1876 ms alone; both bite: an off-by-one of the compared tick gives `tests=1 failed=1` in each):
- tests/flow/guard_repeat_kit.gd: `Pass.states: Array[PackedByteArray]` instead of `hashes`; `_play` stores
  `simulation.snapshot()` per tick, `_replay` compares `simulation.snapshot() != first.states[offset]`.
- tests/race/test_race_determinism.gd: `states_after: Dictionary[int, PackedByteArray]` instead of
  `hashes_after`; the replay test compares `fresh.snapshot() != states_after[tick]` (`wrong_states`).
  Reason: equal bytes have equal hashes, and no side is hashed (the means of task `03-route-graph`).

### Remove the two mutations
- tests/flow/guard_repeat_kit.gd: `first.states[maxi(0, offset - 1)] else 0  # MUTATION` -> back to
  `first.states[offset] else 0`.
- tests/race/test_race_determinism.gd: `states_after.get(tick - 1, states_after[tick]):  # MUTATION` -> back to
  `states_after[tick]:`.

### Remove the probe (REVERT LIST)
- scripts/core/sim_hash.gd (not a file of the task: afterwards `git status --short scripts/core` is empty):
  delete from `static var probe` to the blank lines before `## The hash of the bytes`; rename
  `static func _probed_hash_bytes(bytes: PackedByteArray) -> int:  # MUTATION PROBE` back to
  `static func hash_bytes(bytes: PackedByteArray) -> int:`.
- scripts/race/clean_finish_checker.gd (not a file of the task): delete the wrapper `func observe`; rename
  `func _probed_observe(...) -> void:  # MUTATION PROBE` back to `func observe(...) -> void:`.
- tests/harness/runner.gd (not a file of the task: `git status --short tests/harness` empty): the block
  `if not quiet:  # MUTATION PROBE` and the blank line after it in `run`; the line `var probe_before` in
  `_run_suite`; `_probe_lines.append(...)` after the suite time line, `var _probe_lines`, `func _probe_line`.
- scripts/race/race_simulation.gd (a file of the task, by hand): the wrappers `func setup`, `func step`,
  `func restore` (delete each, rename `_probed_setup` / `_probed_step` / `_probed_restore` back without the
  comment); the three marked lines of `copy_state_to`; the four marked lines of `snapshot` (last line back to
  `return writer.to_bytes()`); the marked line of `state_hash`.
Then: Grep `MUTATION|_probe|probe\[` in scripts/ and tests/ (no line of it; names such as `latency_probe` of
other tasks stay); `git status --short scripts/core scripts/race tests/harness` (only the four files of the
task under scripts/race); `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/architecture/`
(`suites=3 tests=32 failed=0`), `-- --filter=tests/flow/test_skill_guard_repeat`,
`-- --filter=tests/race/test_race_determinism`, `-- --filter=tests/hygiene/`.

## WHAT SESSION 9 MEASURED (new; evidence: `whole_run_probe.txt`, one `PROBE` line per suite, last line `<run>`)
One whole default run with the probe (exit 1 only for the probe's own lines in the interface document test;
`run_msec=61651` with the probe's own cost). Totals of the run (calls / microseconds):
`hash=19407 calls, 18995409 bytes, 2418821 us`; `solo_step=537790 / 11053209`; `multi_step=95210 / 4572290`;
`snap=17409 / 1035211`; `restore=3157 / 410741`; `copy_state_to=124128 / 2453160`; `setup=941 / 1423633`;
`observe=205429 / 1872177`; `state_hash=11065 calls`; `frames=221`.
Where it is (Grep the file for a suite name): hashing: test_free_run 0.82 s (12 pinned hashes of 6.6 MB, stays),
test_skill_guard_repeat 0.40 s (DONE above), test_race_determinism 0.35 s (replay part DONE above),
test_recorded_scripts 0.23 s (the checker, stays), test_hazard_run 0.20 s, test_launch_ramp 0.12 s;
`copy_state_to`: test_race_progress 16558 copies 0.59 s, test_race_simulation 11428 / 0.33 s, test_route_progress
5472 / 0.21 s, test_trick_landing 13103 / 0.18 s, test_camera_capture 11702 / 0.14 s; set-ups:
test_race_simulation 97 / 0.30 s, test_recorded_scripts 38 / 0.11 s; snapshots: test_race_simulation 4075 /
0.25 s, test_skill_guard_repeat 4556 / 0.20 s, test_race_determinism 1217 / 0.18 s.
Dead ends (do not repeat): the frames of a headless run (221 frames, at most 0.6 s, and task
`03-test-time-budget` ruled the pacing out); a faster `SimHash` loop (TD-003 forbids native overflow; three
other forms were not faster); the hygiene load test (compile time); the pass of the slipstream (already has
its idle fast path).

## PLAN FOR THE LAST SESSION (session 10). Decide by measurement; keep every proof; one lever at a time, each
## verified by filtered runs before the next. STOP optimising at the 65 % checkpoint at the latest.
Levers left, in this order (expected gain; each is optional):
1. `scripts/core/canonical_writer.gd` (snapshots cost 1.04 s; maybe -0.3 s): a write cursor instead of
   `size()` + `resize()` per value: `var _size: int`, `_bytes` grown by doubling when `_size + n` passes its
   size, each `write_*` encodes at `_size` and adds n, `size()` returns `_size`, `to_bytes()` returns
   `_bytes.slice(0, _size)`, `write_bytes` copies the value in after its length. Public declarations
   unchanged. Verify: `-- --filter=tests/core/`, `-- --filter=tests/race/test_race_determinism` (the pins),
   `-- --filter=tests/flow/test_flow_state`, `-- --filter=tests/architecture/`. Measure before and after with
   `tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/time_probe.gd` (solo
   snapshot 21.9 us, four racers 101.2 us before). Keep it only if it is faster.
2. `copy_from` of `SkillState` (six `duplicate()` per copy) and `FlowComponent` (two): no duplicate when both
   sides are empty (maybe -0.3 s of the 2.45 s). Verify: `-- --filter=tests/race/test_race_simulation`,
   `-- --filter=tests/flow/test_flow_state`, `-- --filter=tests/flow/test_slipstream`.
3. Only if needed: one build of the proxies per set-up (`RaceSimulation.setup` calls `race_setup.problems()`,
   whose `RaceCourse.problems()` builds them, then `course.build_proxies()` again: 0.84 of 3.8 ms; at most
   -0.3 s; a public declaration that changes must go into docs/ARCHITECTURE.md section 4).
NOT to do: a cache of `state_hash()`; moving or shortening a test of another task; the frame pacing.
Then the result:
- `tools/dev/import`; THREE whole default runs `tools/dev/run_tests` (expect `suites=135 tests=983 failed=0`,
  `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=19`); ONE long run `tools/dev/run_tests -- --long`
  (`tests=1002 failed=0`, `included=19`).
- **If all three are under 60000 ms: the point is met.** Say so with every value (the four old ones too) and
  rewrite the sentences that say "not met": docs/TESTING_GUIDE.md (time note of `03-slipstream` at the end of
  section 1, from the paragraph "On 2026-12-31 task `03-slipstream`" to "pin of the default run already
  shows."; the last sentence of rule 5 of section 5, "Since task `03-slipstream` (2026-12-31) it takes 60.1 to
  60.6 s in four runs: **the rule is not met**..."), docs/KNOWN_ISSUES.md (Grep `03-slipstream`: head note,
  KI-066 rows of sections C and I, row of section J), docs/DEVELOPMENT_STATUS.md (row of `03-slipstream` at
  the end of "## Phase 03 task log"), COMMANDS.md (head lines 15 to 18, the paragraph under table 9.5, the
  last row of the table of section 11, a new section 12). Return `complete`.
- **Else:** add the new values to those places as they are and return `blocked` with `blocker.kind =
  "deferrable"` (measured values, target under 60000 ms by rule 5 of docs/TESTING_GUIDE.md section 5 and plan
  section 3 convention 5, evidence COMMANDS.md 9.5, 10 and 12 and `whole_run_probe.txt`, what was tried, next
  concrete fix) and propose ONE task for the test time in `proposed_tasks` (class O, not major, not visual;
  scope tests/** + scripts/race/** + scripts/flow/** + scripts/core/** + the five documents) by the totals
  above: `copy_state_to` 2.45 s, hashing 2.42 s, set-ups 1.42 s, snapshots 1.04 s, `observe` 1.87 s, steps
  15.6 s; acceptance: the default run under 58 s in three runs, every proof kept, no pinned value changed.
- In both cases the documents must also say what session 9 changed in tests of OTHER tasks (the two byte
  comparisons above): one bullet in the time note of docs/TESTING_GUIDE.md section 1 (the bullet "What was
  not done" says "No test of another task was moved to the long run or shortened": still true; add that two
  suites now compare bytes where they compared hashes), and COMMANDS.md section 12 (the probe run, its
  totals, the two changes with their runs and bite runs, the final runs).
changed_files for the result: `git status --short` + the evidence folder. Commit header e.g.
`feat(flow): add slipstream drafting as passive FLOW with its guards`.

## Facts worth keeping
- A whole default run prints about 9k tokens; a filtered run about 0.5k. A filtered run costs about 8 s of
  fixed time (it compiles every suite) and holds no data file.
- Files that a test reads among the documents: docs/ARCHITECTURE.md, docs/TECHNICAL_PLAN.md,
  docs/FLOW_SYSTEM.md only. Hygiene: tabs, at most 100 columns (a tab counts 4).
- Registers written by this task: TD-059, KI-076 (and KI-066 changed), ARCH 4.28, FLOW_SYSTEM section 21,
  TESTING_GUIDE 9.1 / 9.3 / rule 5 / time note, the row of the Phase 03 task log.
