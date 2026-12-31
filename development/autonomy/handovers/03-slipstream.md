# Handover: 03-slipstream

(Rewritten at the supervisor checkpoint of session 10, the last session. The history of sessions 1 to 10 is in
development/autonomy/evidence/03-slipstream/COMMANDS.md sections 1 to 12 and in the documents; do NOT read
COMMANDS.md whole, and never read `test_times_session5.txt` (58k tokens) or `whole_run_probe.txt` whole. Never
Read the rows of KI-066 in docs/KNOWN_ISSUES.md (line 373) or of the Phase 03 task log in
docs/DEVELOPMENT_STATUS.md (lines 527 to 531) whole: each is 5k to 15k tokens; use Edit with a short unique text.)

## Goal
01 "Slipstream / overtaking" as passive FLOW with its guards D1 to D6 (docs/plans/PHASE_03.md section 4.4).

## STATE: EVERYTHING IS DONE AND PROVED. Result to return: `complete`.
- D1 to D6: met since session 7 (COMMANDS.md section 11 says where each is proved).
- `tools/dev/import` -> exit 0 (session 10, before the runs).
- **The four whole default runs of the final tree: `run_msec=59279` (session 9), `59247`, `59940`, `59950`
  (session 10, one after the other): each exit 0, `suites=135 tests=983 failed=0`, `TESTS_HELD files=73
  changed=0`, `TESTS_LONG held_back=19 included=0`, `engine_warnings=0`. Each is under 60000 ms, by 721, 753,
  60 and 50 ms: the point "run_msec recorded under 60 s" is MET, WITHOUT HEADROOM** (mean 59604 ms, spread
  703 ms; runs of one tree differ by 0.5 to 0.9 s, so a further run can pass 60 s). Say so in the result.
- The long run of the final tree (session 10): `tools/dev/run_tests -- --long` -> exit 0, `suites=135
  tests=1002 failed=0`, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=0 included=19`,
  `run_msec=102931`.
- The four whole runs of the tree before the two byte comparisons were over 60 s: 60101, 60149, 60561, 60356.
- No file under scripts/, tests/, resources/ or scenes/ was changed after the three runs and the long run.

## What session 10 did
1. Lever 1 (a write cursor in `scripts/core/canonical_writer.gd`) TRIED AND NOT KEPT: `writer_probe.gd` (new
   in the evidence folder; it holds both writers as classes of its own): cursor 97891 and 91161 us against
   102197 and 102265 us per 1000 rounds of 330 values (4 % and 11 %); snapshot of four racers 82.4 us with the
   cursor against 99.5 us, solo 20.7 against 21.1 us; at most 0.1 to 0.3 s of a whole run. The file was
   written back to its text of HEAD: `git status --short scripts/core tests/harness` prints nothing.
   Levers 2 and 3 of the plan of session 9 were not tried (0.1 to 0.3 s each, files of other tasks).
2. `tools/dev/import`, three whole default runs, the long run (values above).
3. Documents rewritten from "not met" to "met without headroom", with all eight run values:
   docs/TESTING_GUIDE.md (header note of the task; the time note at the end of section 1; the last sentence
   of rule 5 of section 5; the words "equal bytes of the state" in the row of `test_skill_guard_repeat.gd`),
   docs/KNOWN_ISSUES.md (head note; row KI-066 of section C, still OPEN; row of section J),
   docs/DEVELOPMENT_STATUS.md (row of `03-slipstream` in the Phase 03 task log: commands, result, evidence
   and unverified cells), COMMANDS.md (head; table and text of 9.5; the two last rows of section 11; section
   12 heading; new sections 12.4 the writer probe, 12.5 the import and the three runs, 12.6 the long run,
   12.7 the documents).

## EXACT NEXT ACTION (if this session ends before the result is returned)
Steps 1 and 2 were DONE after the checkpoint, with these results; only step 4 is left.
1. Grep `NOT met|is not met|exceeds 60|60\.1 to 60\.6` in docs/*.md and COMMANDS.md: the only hits are
   history (the head note of docs/KNOWN_ISSUES.md "after 60.1 to 60.6 s in the four runs before",
   the row of `03-test-time-budget` "The target of at most 50000 ms is not met", COMMANDS.md line 460 in
   section 8, the record of session 6). No test reads the three documents that session 10 changed.
2. `git status --short`: the list of the task (24 changed files of the task, the new files of scripts/flow
   and tests/flow, the evidence folder, the handover; the three files of development/autonomy/ are the
   supervisor's); `git status --short scripts/core tests/harness scenes resources` lists
   `resources/flow/flow_config.tres` alone.
3. Optional and cheap (no script changed, so not needed): `tools/dev/run_tests -- --filter=tests/hygiene/`.
4. Return the structured result: `complete`; commit header
   `feat(flow): add slipstream drafting as passive FLOW with its guards`; say plainly that the time point is
   met by 50 to 753 ms in four runs and has no headroom; propose ONE task for the test time (class O, not
   major, not visual; scope tests/** + scripts/race/** + scripts/flow/** + scripts/core/** + the five
   documents; by the totals of COMMANDS.md 12.1: steps 15.6 s, `copy_state_to` 2.45 s, hashing 2.42 s,
   `observe` 1.87 s, set-ups 1.42 s, snapshots 1.04 s; candidates: the copies of the whole state that tests
   take per tick, one build of the proxies per set-up (0.3 s), the write cursor (0.1 to 0.3 s), no
   `duplicate()` of empty arrays in `SkillState.copy_from` / `FlowComponent.copy_from`; acceptance: the
   default run under 58 s in three runs, every proof kept, no pinned value changed).

## Facts worth keeping
- A whole default run prints about 15k tokens; a filtered run about 0.5k. A filtered run costs about 8 s of
  fixed time (it compiles every suite) and holds no data file.
- Files that a test reads among the documents: docs/ARCHITECTURE.md, docs/TECHNICAL_PLAN.md,
  docs/FLOW_SYSTEM.md only (session 10 changed none of them). Hygiene: tabs, at most 100 columns (a tab
  counts 4).
- Changes of session 9 in tests of OTHER tasks (both proved to bite, both in the final runs):
  tests/flow/guard_repeat_kit.gd (`Pass.states`, bytes compared in `_replay`) and
  tests/race/test_race_determinism.gd (`states_after`, bytes compared in the replay test).
- Registers written by this task: TD-059, KI-076 (and KI-066 changed), ARCH 4.28, FLOW_SYSTEM section 21,
  TESTING_GUIDE 9.1 / 9.3 / rule 5 / time note, the row of the Phase 03 task log.
