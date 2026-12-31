# Handover: 03-slipstream

## Goal
01 "Slipstream / overtaking" as passive FLOW with its guards D1 to D6 (docs/plans/PHASE_03.md section 4.4):
decided inside `RaceSimulation.step` after the movement of all racers, independent of slot order; tunables in
`FlowConfig` with a data suite; encounter state in the canonical bytes with the snapshot version raised; draft
events appended to `RaceEvents`; reasons in the skill log; scripted rival races at 60 and 120 ticks/s; re-pin
races with rivals (docs/TESTING_GUIDE.md 9.3); solo races keep their hashes; docs (FLOW_SYSTEM.md new section 21,
ARCH sections 4 and 5, a TD entry, Phase 03 task log row); `run_msec` under 60 s.
Evidence folder: development/autonomy/evidence/03-slipstream/ (COMMANDS.md is expected; NOT written yet).

## SESSION 9 - READ THIS FIRST
**A TEMPORARY COUNTING PROBE IS IN THE TREE (marked `MUTATION PROBE`, in FOUR files). It is NOT part of the
deliverable: revert it before anything is returned.** Found at the start of session 9: COMMANDS.md already has its
final head, section 10 (session 8) and section 11 (the acceptance table); the documents already say "not met"
with the four values; so the list "STILL TO DO in session 9" below is done except its step 1 (one whole run).
Session 9 re-opened the time once more with ONE whole default run that counts, per suite, the calls and the
microseconds of `SimHash.hash_bytes`, `RaceSimulation.step` (one racer / more), `snapshot`, `restore`,
`copy_state_to`, `setup`, `state_hash` and `CleanFinishChecker.observe`; the runner writes
development/autonomy/evidence/03-slipstream/whole_run_probe.txt (one `PROBE` line per suite and a `<run>` line).
REVERT LIST:
- scripts/core/sim_hash.gd (NOT a file of the task: after the revert `git status --short scripts/core` must be
  empty): delete from `static var probe` to the blank lines before `## The hash of the bytes`, and rename
  `static func _probed_hash_bytes(bytes: PackedByteArray) -> int:  # MUTATION PROBE` back to
  `static func hash_bytes(bytes: PackedByteArray) -> int:`.
- scripts/race/clean_finish_checker.gd (NOT a file of the task; `git status --short scripts/race` must list the
  four files of the task alone): delete the wrapper `func observe` and rename `func _probed_observe(simulation:
  RaceSimulation, events: Array[RaceEvent]) -> void:  # MUTATION PROBE` back to `func observe(...) -> void:`.
- tests/harness/runner.gd (NOT a file of the task; `git status --short tests/harness` must be empty): the block
  `if not quiet:  # MUTATION PROBE` with the blank line after it in `run`; the line `var probe_before` in
  `_run_suite`; the line `_probe_lines.append(...)` after the suite time line, `var _probe_lines` and
  `func _probe_line` with the two blank lines before each.
- scripts/race/race_simulation.gd (a file of the task: revert by hand): the wrappers `func setup`, `func step`,
  `func restore` (delete each wrapper and rename `_probed_setup` / `_probed_step` / `_probed_restore` back,
  without the comment); in `copy_state_to` the three marked lines; in `snapshot` the four marked lines, its last
  line back to `return writer.to_bytes()`; in `state_hash` the marked line.
After the revert: Grep `MUTATION|_probe|probe\[` in scripts/ and tests/ must find no line of it;
`tools/dev/import`; `tools/dev/run_tests -- --filter=tests/architecture/` (failed=0) and the whole default run.

## SESSION 8 - LATER: THE PROBE IS REVERTED, THE DECISION IS TAKEN
**The temporary probe code is OUT of the tree again** (Grep `MUTATION|_probe_|TESTS_PROBE` in scripts/, tests/,
scenes/, resources/ finds no line of it; `git status --short scripts/race tests/harness` lists only the four
files of the task, so race_course.gd, clean_finish_checker.gd and tests/harness/runner.gd are the files of HEAD
again). After the revert: `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/architecture/` ->
exit 0, `suites=3 tests=32 failed=0`; `-- --filter=tests/flow/test_slipstream` -> exit 0, `suites=3 tests=18
failed=0` (guards 267, rules 329, snapshots 229 ms); `-- --filter=tests/hygiene/` -> exit 0, `tests=7 failed=0`.
**No whole default run was made in session 8** (context); the last one is the one of session 7 (60356 ms).
The two runs WITH the probe (step 1 of the list below, done by area instead of a whole run):
- `tools/dev/run_tests -- --filter=tests/race/` -> exit 0, `suites=18 tests=148 failed=0`, `TESTS_PROBE
  setups=524 setup_usec=844807 course_problems=670 course_problems_usec=526372 course_rows=7360 checkers=38
  checker_usec=51062 frames=18`, `run_msec=23523`.
- `tools/dev/run_tests -- --filter=tests/flow/` -> exit 0, `suites=22 tests=110 failed=0`, `TESTS_PROBE
  setups=284 setup_usec=182497 course_problems=297 course_problems_usec=97800 course_rows=1527 checkers=6
  checker_usec=10692 frames=22`, `run_msec=16949`.
**DECISION (step 2 below): the 808 set-ups of the two areas that step races most cost 1.03 s in all, so a
cheaper set-up saves about 0.4 to 0.5 s at best: no robust margin. Nothing of the game or of a test is changed
for the time. The result is `blocked` / `deferrable`; the probes of session 8 go into COMMANDS.md section 10 and
into the proposed task (they say where the time is).**

### SESSION 8 ENDED HERE (supervisor wrap-up at 75 % context; returned status partial) - EXACT NEXT ACTION
**State of the tree: green as far as it was run, no probe, no mutation. Scripts, tests and data are the ones of
the last whole default run of session 7 (60356 ms). Every acceptance point but the time is done and proved.**
DONE in session 8: the row of `03-slipstream` at the end of "## Phase 03 task log" of
docs/DEVELOPMENT_STATUS.md (it says: four whole default runs 60101, 60149, 60561, 60356; the rule of 60 s NOT
met; the probes; "The last whole default run is the one of 60356 ms; after it only documents changed, and a
counting probe that was put into three scripts and the runner and taken out again").
STILL TO DO in session 9 (small; read NOTHING large: do NOT read
development/autonomy/evidence/03-slipstream/test_times_session5.txt (58k tokens) and no whole document):
1. Recommended, ONE whole default run for the record after the revert: `tools/dev/import`, then
   `tools/dev/run_tests` (expect exit 0, `suites=135 tests=983 failed=0`, `TESTS_HELD files=73 changed=0`,
   `TESTS_LONG held_back=19`, about 60.1 to 60.6 s). If it is green: add its `run_msec` as a fifth value in
   COMMANDS.md (new section 10) and in ONE sentence of the row of docs/DEVELOPMENT_STATUS.md (replace "The
   last whole default run is the one of 60356 ms; after it only documents changed, and a counting probe ..."
   by the fact that a fifth run after the removal of the probe gave that value). The other documents may keep
   their four values (they say "four runs"); if the fifth is UNDER 60000 do not claim the rule met (four of
   five are over): say so plainly. If it is NOT green, find the cause first (the probe revert: Grep
   `MUTATION|_probe_` in scripts/ and tests/).
2. COMMANDS.md (development/autonomy/evidence/03-slipstream/COMMANDS.md):
   - rewrite its head (lines 1 to 8, still "Work in progress (session 6 ...)"): what each section holds (1
     baseline; 2 first run after the implementation; 3 re-pins with old and new values; 4 and 5 the suites; 6
     documents, hygiene and 6.1 the ten bite runs; 7 whole runs and probes of sessions 5 and 6; 8 the loop
     move; 9 the whole runs of session 7 and the table of every run; 10 session 8) and the final state: green,
     the time rule NOT met;
   - replace the last paragraph of section 9.5 ("NOT done when session 7 was told to wrap up ...") by a
     pointer to section 10;
   - add "## 10. Session 8": the fresh reading of the judge, the state and the step (no defect); the two
     probes with their output lines (`TICK_PROBE ...` and both `SETUP_PROBE ...` lines: they stand above in this
     file) and what they say; the counting probe (four files, marked, reverted) with the two `TESTS_PROBE`
     lines above; the checks after the revert (Grep, `git status --short scripts/race tests/harness`, import
     exit 0, architecture `suites=3 tests=32 failed=0` with `run_msec=8804`, slipstream `suites=3 tests=18
     failed=0`, hygiene `tests=7 failed=0`); the decision; the run of step 1;
   - add the table of the acceptance criteria with the section that proves each (D1 to D6: sections 5 and 6.1
     and the runs of 9; the re-pins: section 3 and docs/TESTING_GUIDE.md 9.3; import and tests: 9.1, 9.3, 9.4,
     10; the time: NOT met, 9.5).
3. One sentence each for the probes of session 8 (optional but useful, none of these files is read by a test):
   the bullet "What was tried for the time" of the time note of docs/TESTING_GUIDE.md section 1 (near line
   408) and the Description cell of KI-066 in docs/KNOWN_ISSUES.md section C: one tick of a recorded race costs
   33.9 us (movement 6.8, the rest of the step 13.6, the checker 8.0, player and loop 5.6); one set-up on the
   greybox course 3.8 ms, 808 set-ups in tests/race and tests/flow 1.03 s in all (**SL** section 10).
4. One Grep each in docs/: `held_back=18` (expect only history sentences) and `7 tests, one of them`.
5. Update this file, then return `blocked` with `blocker.kind = "deferrable"`: measured 60101 / 60149 / 60561 /
   60356 ms (and the fifth), target under 60000 ms (rule 5 of docs/TESTING_GUIDE.md section 5; plan section 3
   convention 5); evidence COMMANDS.md sections 7, 9 (table 9.5) and 10; tried: rule 5 for the task's own long
   test (0.14 s), the probes hash, time, load, hold, tick, setup, the counting of the set-ups; next concrete
   fix = a task of its own for the test time. `proposed_tasks`: one task (class O or F1, not major, not
   visual; scope tests/** + scripts/race/** + scripts/flow/** + docs/TESTING_GUIDE.md + docs/KNOWN_ISSUES.md +
   docs/DEVELOPMENT_STATUS.md + docs/ARCHITECTURE.md), by the measured facts: (a) the statements of
   `RaceSimulation.step` outside the movement (13.6 us of a tick of 20.4 us), (b) `CleanFinishChecker.observe`
   (8.0 us a tick: the copy of the racer 2.5, three getters, the hash every 60th tick), (c) the loop of
   `RaceKit.run_race` (3.8 us a tick), (d) one build of the proxies per set-up instead of two and packed reaches
   in `RaceCourse._anchor_problems` (under 0.5 s), (e) rule 5 only for a test of whole-race length whose
   statement a pin of the default run shows; acceptance: the default run under 58 s in three runs with every
   proof kept, no pinned value changed, `failed=0`. changed_files = `git status --short` of the task (the list
   of the task prompt) + docs/DEVELOPMENT_STATUS.md + the evidence folder. Commit header e.g.
   `feat(flow): add slipstream drafting as passive FLOW with its guards`.

### (older, kept for the revert instructions) SESSION 8 - SUPERVISOR CHECKPOINT AT 66 % CONTEXT
**(DONE, see above.) The tree held temporary probe code, marked `MUTATION PROBE`, in FOUR files. It is NOT part
of the deliverable and had to be reverted before anything else is returned**:
- scripts/race/race_simulation.gd: two `static var _probe_...` lines and a wrapper `func setup` above
  `func _probed_setup`. REVERT: delete the two static vars and the wrapper (from `static var _probe_setups` to
  the blank lines before `func _probed_setup`), and rename `func _probed_setup(race_setup: RaceSetup) -> Error:
  # MUTATION PROBE` back to `func setup(race_setup: RaceSetup) -> Error:`.
- scripts/race/race_course.gd: three `static var _probe_...` lines and a wrapper `func problems` above
  `func _probed_problems`. REVERT the same way: `func _probed_problems() -> PackedStringArray:  # MUTATION
  PROBE` back to `func problems() -> PackedStringArray:`.
- scripts/race/clean_finish_checker.gd: two static vars and a wrapper `func _init` above `func _probed_init`.
  REVERT: `func _probed_init(race_setup: RaceSetup, slot: int) -> void:  # MUTATION PROBE` back to
  `func _init(race_setup: RaceSetup, slot: int) -> void:`.
- tests/harness/runner.gd: one `_emit("TESTS_PROBE ...` statement (six lines) before the `TESTS_DURATION` line
  in `run`. REVERT: delete it.
After the revert: Grep `MUTATION` and `_probe` in scripts/ and tests/ must find nothing; `tools/dev/import`;
`tools/dev/run_tests -- --filter=tests/harness/` and `-- --filter=tests/race/test_race_simulation` (failed=0).

**What session 8 did (nothing of the deliverable was changed; no document was edited yet):**
- Verified: `git status --short` equals the list of the task; Grep `MUTATION` found nothing at the start.
- Read with fresh eyes scripts/flow/slipstream_judge.gd, draft_state.gd and all of
  scripts/race/race_simulation.gd against plan section 4.4: no defect found (bounds inclusive, verdict
  independent of the order, the cap per racer and not per pair, `draft_min_gap_m` must be positive so the wall
  test divides by no zero, reach of a proxy equal to `RaceCourse.reach_start` / `reach_end`).
- Re-opened the time (session 7 had decided `blocked` / `deferrable`), because a fresh session can measure what
  sessions 5 to 7 only read. Two new probes in the evidence folder (real outputs, NOT yet in COMMANDS.md):
  - `tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/tick_probe.gd` -> exit 0,
    `TICK_PROBE script=clean_01 rate=120 ticks=7590 full_usec=257059 step_usec=168245 move_usec=49118
    write_usec=13872 copy_usec=19044 observe_usec=60358 race_s=720.093471130038 move_s=720.093471130038`.
    Per tick of `RaceKit.play`: 33.9 us in all; the movement alone 6.8 us; the rest of `RaceSimulation.step`
    13.6 us (many small statements, no single waste found); `write_frame` 1.8; `CleanFinishChecker.observe` 8.0
    (its `copy_racer_to` 2.5, a hash every 60th tick about 1.25); the loop of `run_race` 3.8.
  - `tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/setup_probe.gd` -> exit 0,
    `SETUP_PROBE racers=1 rounds=200 make_setup_usec=10470 make_race_usec=763198 setup_problems_usec=396820
    course_problems_usec=383198 build_proxies_usec=168193 hazard_field_usec=107174 validator_usec=34217
    read_state_usec=4337 proxies=70` (four racers: make_race 799577, the same parts). **One set-up of a race on
    the greybox course costs 3.8 ms: `RaceSetup.problems()` 2.0 ms (`RaceCourse.problems()` 1.9 ms, which builds
    the 70 proxies, 0.84 ms), then `build_proxies()` a second time in `RaceSimulation.setup` (0.84 ms),
    `HazardField` 0.54 ms, the validator 0.17 ms.**
  - Looked at and dropped: the sleep of a headless frame (`OS.low_processor_usage_mode_sleep_usec`, 6900 by
    default = the "145 frames per second" of tests/harness/suite.gd). Few tests wait on frames (Grep `await` in
    tests/: 21 lines); at most 0.5 to 0.8 s, and a test of the driver in the tree depends on the frame time.
- IN HAND when the checkpoint came: the probe code above, to count the set-ups of ONE whole default run
  (`TESTS_PROBE setups=... setup_usec=... course_problems=... course_problems_usec=... course_rows=...
  checkers=... checker_usec=... frames=...`). **The run with the probe was NOT made yet.**

### EXACT NEXT ACTION (session 8 or 9)
1. `tools/dev/run_tests` ONCE with the probe (read only the `TESTS_PROBE`, `TESTS_DURATION` and `TESTS_SUMMARY`
   lines; the architecture and hygiene suites may fail for the probe: that does not matter for this run). Write
   the line into COMMANDS.md (a new section 10). Then REVERT the probe (list above) and check.
2. Decide by `setup_usec` and `course_problems_usec` of that line:
   - **If the set-ups cost about 3 s or more in all** (so that 40 % of it is 1.2 s or more): make the set-up
     cheaper with the same results, in scripts/race only: (a) build the proxies ONCE per set-up (today
     `RaceCourse.problems()` builds them and `RaceSimulation.setup` builds them again; e.g. a function of
     `RaceCourse` that takes the built proxies, used by `RaceSetup.problems`/`RaceSimulation.setup`; every
     message and its order unchanged); (b) in `RaceCourse._anchor_problems`, `_launch_problems` and
     `_rail_clearance_problems` read the reach of each proxy from packed arrays filled once instead of four
     calls per proxy and anchor. Public declarations that change must be written into docs/ARCHITECTURE.md
     section 4 (`tools/dev/run_tests -- --filter=test_interface_document` prints each difference). Then
     `tools/dev/import`, `tools/dev/run_tests -- --filter=tests/race/`, `-- --filter=tests/data/`, the whole
     default run (every pin must hold: nothing of a step changes), and the long run once.
   - **If they cost less:** change nothing; go to step 3 with the result `blocked` / `deferrable`.
3. The documents and the result: the list "EXACT NEXT ACTION (session 8)" of the block of session 7 below
   (docs/DEVELOPMENT_STATUS.md row; COMMANDS.md head, section 9.5 last paragraph, acceptance table; the Greps),
   with the numbers of the last whole default run. If the default run is then under 60000 ms in every run of
   the final tree (make two), the time rule is met: rewrite the sentences that say "not met" in
   docs/TESTING_GUIDE.md (time note of section 1 from line 392, rule 5 of section 5 near line 700),
   docs/KNOWN_ISSUES.md (KI-066 rows of sections C and I, head note near line 281, row of section J) and
   COMMANDS.md 9.5 with the old and the new values, and return `complete`. Else `blocked` / `deferrable` as
   session 7 wrote it, with the two probes added to what was tried.

## SESSION 7 ENDED HERE (supervisor wrap-up at 75 % context; returned status partial)
**State of the tree: green, imports, no mutation. No script, test or data file was edited in session 7.**
Every acceptance point but the time is done and proved (D1 to D6, re-pins, data suite, events, log, bytes,
the documents of the rule). **The time is NOT met: every whole default run of the final code is over 60 s:
60101 (session 5), 60149 (session 6), 60561 and 60356 (session 7, after the loop move); each is exit 0 with
`suites=135 tests=983 failed=0`, `TESTS_HELD files=73 changed=0`. The long run: exit 0, `tests=1002 failed=0`,
`included=19`, `run_msec=102854`.** The final default run (60356) ran AFTER the last edit of a file that a test
reads (tests read only docs/ARCHITECTURE.md, docs/TECHNICAL_PLAN.md, docs/FLOW_SYSTEM.md of the documents).
**Decided (do not reopen): no more test or game change for the time; the result is `blocked` with
`blocker.kind = "deferrable"`** (rule 11 of the contract: the deliverable is finished, the checks pass, the one
thing left is the measured target of 60 s).
WRITTEN in session 7 (all with the four values):
- docs/FLOW_SYSTEM.md section 21.8, row "D2 the loop of the leaders" (one round in the default run, the minute
  at both rates in the long run).
- docs/TESTING_GUIDE.md: head note ("two more long tests"); the time note of `03-slipstream` at the end of
  section 1 (the rule is not met; where the time is; what was tried; what was not done); rule 5 of section 5
  (two long tests, `held_back=19`, "**SL** sections 8 and 9"; one sentence at the end of "Time rule of Phase
  03"); section 9.1 (8 tests, two long; "about 0.8 s"); section 9.3 ("**SL** sections 7 and 9", twice).
- docs/KNOWN_ISSUES.md: head note of the task (line 281 on); the KI-066 row of section C (the sentence at the
  end of its Description cell and the start of its Impact cell); the row of `03-slipstream` at the end of the
  table of section J.
- COMMANDS.md section 9 (9.1 first default run, 9.2 `hold_probe.gd`, 9.3 the long run, 9.4 the final default
  run, 9.5 the table of every whole run), with the real output lines.
### EXACT NEXT ACTION (session 8), small steps, no run needed unless a file that a test reads is edited
1. docs/DEVELOPMENT_STATUS.md: one row for `03-slipstream` at the end of the table of "## Phase 03 task log"
   (heading at line 516, rows at lines 527 to 530; read ONE of those rows for the form; columns: Task id, Date,
   What now exists, Exact verification commands, Result, Evidence path, Unverified items). Say: what exists
   (`DraftState`, `SlipstreamJudge`, the pass in `RaceSimulation.step`, eight `FlowConfig` tunables, two events,
   log reasons, snapshot version 8 with rivals and 7 solo, three suites + `draft_kit.gd`, TD-059,
   FLOW_SYSTEM section 21, ARCH 4.28); commands `tools/dev/import`, `tools/dev/run_tests`,
   `tools/dev/run_tests -- --long`; result: green, 983 / 1002 tests, `run_msec` 58278 before and 60101, 60149,
   60561, 60356 after: **the rule of 60 s is NOT met** (KI-066 OPEN); evidence
   `development/autonomy/evidence/03-slipstream/COMMANDS.md`; unverified: KI-076 (feel, no indicator or cue).
2. Optional, for consistency (the row of `03-slipstream` in section J says "its row of section C" only, so it
   is right as it is): the KI-066 row of section I of docs/KNOWN_ISSUES.md (near line 541) got a sentence from
   earlier Phase 03 tasks; add one with the four values or leave it.
3. COMMANDS.md: rewrite its head (lines 1 to 8; it says "work in progress"): what the file holds by section,
   the final state (green, the time not met); replace the last paragraph of section 9.5 ("NOT done when
   session 7 was told to wrap up ...") when steps 1 and 3 are done; add a short table of the acceptance
   criteria with the section that proves each (D1 to D6: sections 5 and 6.1 and the runs of 9; the re-pins:
   section 3 and docs/TESTING_GUIDE.md 9.3; import and tests: 9.1, 9.3, 9.4; the time: NOT met, 9.5).
4. Check with one Grep each that no document still says the old state: `held_back=18` and `7 tests, one of
   them` in docs/ (expect only the history sentence of the time note with `held_back=18`).
5. Return `blocked`, `blocker.kind = "deferrable"`, detail: measured 60101 / 60149 / 60561 / 60356 ms, target
   under 60000 ms (rule 5 of docs/TESTING_GUIDE.md section 5; plan section 3 convention 5), evidence
   COMMANDS.md sections 7 and 9 (table 9.5), tried: rule 5 for the minute loop at 60 ticks/s (0.14 s), the
   probes `hash_probe.gd`, `time_probe.gd`, `load_probe.gd`, `hold_probe.gd`, the reading of the hot paths;
   next concrete fix: a task of its own for the test time. `proposed_tasks`: one task (class O or F1, not
   major, not visual), scope tests/** + scripts/race/clean_finish_checker.gd + docs/TESTING_GUIDE.md +
   docs/KNOWN_ISSUES.md + docs/DEVELOPMENT_STATUS.md, acceptance: default run under 58 s in three runs with
   every proof kept (bytes compared where a suite of recorded races computes a second hash; one hash per tick
   shared by the checkers of a race; rule 5 only for a whole-race test whose statement a pin of the default
   run shows), no pinned value changed, `failed=0`. changed_files = the list of `git status --short` plus
   `hold_probe.gd`; commit header e.g. `feat(flow): add slipstream drafting as passive FLOW with its guards`.

## SESSION 7 - notes in the order of the work (older than the block above)
**Tree at the start:** as session 6 left it (git status equal to the task prompt; Grep `MUTATION` finds nothing).
- `tools/dev/import` -> exit 0. `tools/dev/run_tests` (the FIRST whole default run after the loop move) -> exit 0,
  `TESTS_SUMMARY suites=135 tests=983 failed=0`, `TESTS_LONG held_back=19 included=0`, `TESTS_HELD files=73
  changed=0`, BUT `TESTS_DURATION run_msec=60561` (561 ms OVER 60 s; guards 268, rules 346, snapshots 224 ms =
  838 ms; hygiene 3476; the sum of all suite times is 58047 ms, 2.5 s lie outside the suites).
- New probe `hold_probe.gd` (evidence folder): the 2.5 s outside the suites are the first loads of the 73 held
  files (2081 ms, almost all of it compiling the scripts of the scenes, which the suites would pay otherwise);
  the two fingerprint passes of `DataHold` cost 45 + 43 ms. Nothing to gain there.
- Read again for the time, nothing avoidable found (do NOT repeat): `tests/harness/runner.gd`, `data_hold.gd`,
  `scripts/core/sim_hash.gd` (session 6's paired loop has fewer operations and was slower: indexing costs more
  than the iterator), `CleanFinishChecker.observe`, `RaceSimulation.step`, `FlowEconomy.before_movement` /
  `speed_multiplier` / `after_movement`, `RaceProgressTracker.advance` / `rank` (all already written for speed by
  earlier tasks), the per-tick loops of tests/race/test_recorded_scripts.gd, the `state_hash()` uses of
  tests/race/test_race_simulation.gd and test_race_determinism.gd (none in a hot loop that bytes could replace).
- **DECISION (final): no more test or game change for the time.** The three suites cost 838 ms in all, so no
  trim of them brings a robust margin; the tests of other tasks are their primary proofs and are not moved.
  The time rule is recorded as an OPEN gap (KI-066) and the task returns `blocked` / `deferrable` unless the
  final default run AND the picture of all runs are under 60 s (three of three whole runs so far are over).
- DONE in the documents for the move: docs/FLOW_SYSTEM.md section 21.8 (row "D2 the loop of the leaders"),
  docs/TESTING_GUIDE.md head note ("two more long tests"), rule 5 of section 5 (two long tests,
  `held_back=19`, "**SL** sections 8 and 9"), section 9.1 (8 tests, two of them long).
- DONE (a): `tools/dev/run_tests -- --long` -> exit 0, `TESTS_SUMMARY suites=135 tests=1002 failed=0`,
  `TESTS_LONG held_back=0 included=19`, `TESTS_HELD files=73 changed=0`, `TESTS_DURATION run_msec=102854`
  (guards 806 ms with both minute loops, rules 329, snapshots 227). It ran AFTER the edits of FLOW_SYSTEM.md
  and TESTING_GUIDE.md named above. NOT yet in COMMANDS.md.

### SUPERVISOR CHECKPOINT OF SESSION 7 (66 % context) - EXACT STATE AND NEXT ACTION
**State of the tree:** green, no mutation, imports. Every acceptance point but the time is done and proved
(D1 to D6, re-pins, data suite, events, log, bytes, documents of the rule). **The ONE open point: the default
run takes more than 60 s (60101, 60149 before the loop move; 60561 after it).** Nothing in COMMANDS.md yet for
session 7 (its sections 1 to 8 are of sessions 2 to 6; its head still says "work in progress").
**PERIODIC CHECKPOINT (later in session 7): step 2 below is DONE.** The final `tools/dev/run_tests` ran after
the last edit of a file that a test reads (FLOW_SYSTEM.md) -> exit 0, `TESTS_SUMMARY suites=135 tests=983
failed=0`, `TESTS_LONG held_back=19 included=0`, `TESTS_HELD files=73 changed=0`, `TESTS_INFO passed=983
skipped=0 engine_warnings=0`, BUT `TESTS_DURATION run_msec=60356 since_engine_start_msec=60572` (356 ms OVER;
guards 256, rules 326, snapshots 222 ms = 804 ms; slowest: recorded_scripts 5668, no_tunnelling 4394, hygiene
3486, recovery 2248, race_simulation 2199, race_progress 2140, race_determinism 1993, hazard_run 1382,
camera_capture 1380, hazard_field 1356). **All four whole default runs of the final code are over 60 s: 60101,
60149 (before the loop move), 60561, 60356 (after it). The result is `blocked` / `deferrable`.**
NEXT ACTION: step 1 (the three documents, with all four values), then step 3 (COMMANDS.md), then step 4.
After step 1 NO further run is needed (the three documents are read by no test); if a file under scripts/,
tests/, resources/ or one of ARCHITECTURE.md, TECHNICAL_PLAN.md, FLOW_SYSTEM.md is edited again, run
`tools/dev/run_tests` once more and record it.
STILL TO DO, in this order (each is small; read nothing else):
1. Documents with the numbers (none of the three files is read by a test: Grep `"res://docs/` in tests/ finds
   only ARCHITECTURE.md, TECHNICAL_PLAN.md and FLOW_SYSTEM.md):
   - docs/TESTING_GUIDE.md: a paragraph for `03-slipstream` at the end of the time notes of section 1 (after the
     paragraph that ends "...03-rail-grinding-fix1-1/COMMANDS.md` (sections 7 and 8)."): before 58278; final
     tree green with `suites=135 tests=983 failed=0`, `TESTS_HELD files=73 changed=0`, but 60101 and 60149
     (`held_back=18`, **SL** 7.1 and 7.4) and 60561 after the move (`held_back=19`, **SL** section 9) + the last
     run; long run 1002 tests, 102854 ms; where the time is (three suites 838 ms; races with rivals about
     0.5 s; hygiene 0.05 s; spread 0.87 s); what was tried (probes of **SL** 7.2 and 9); margin NEGATIVE by 0.1
     to 0.6 s, KI-066 OPEN; the next task makes room first. Also: the last paragraph of rule 5 of section 5
     ("Time rule of Phase 03 ... about 4 seconds of the 60 are left") gets one sentence "since task
     `03-slipstream` 60.1 to 60.6 s: the rule is not met"; section 9.1 "Together the three suites take about
     1.0 s" -> 0.84 s; section 9.3 twice "(**SL** section 7)" -> "(**SL** sections 7 and 9)".
   - docs/KNOWN_ISSUES.md: one sentence at the end of the Description cell of KI-066 (line 369, anchor "its
     long run has 982 tests and took 100758 ms (`development/autonomy/evidence/03-rail-grinding-fix1-1/
     COMMANDS.md` sections 7 and 8)."): the gap, measured values, the rule of 60 s, what was tried, the next
     concrete fix; a row for `03-slipstream` at the end of the table of section J (line 570 on; the last row is
     line 582): opened KI-076, changed KI-066. The head note of the task is at line 281 (check that what it
     says of KI-066 fits).
   - docs/DEVELOPMENT_STATUS.md: a row at the end of "## Phase 03 task log" (line 516; rows at 527 to 530;
     columns: Task id, Date, What now exists, Exact verification commands, Result, Evidence path, Unverified
     items); say plainly that the time rule is NOT met.
2. The final `tools/dev/run_tests` (after the last edit of a file that a test reads; expect 983 tests,
   `held_back=19`, failed=0; write its `run_msec` into the three documents of step 1 afterwards, they are read
   by no test).
3. COMMANDS.md: rewrite its head (no "work in progress"); section 9 "Session 7": `tools/dev/import` exit 0; the
   default run with 60561 (suite lines of the three suites, the ten slowest: recorded_scripts 5598,
   no_tunnelling 4319, hygiene 3476, recovery 2248, race_simulation 2239, race_progress 2139, race_determinism
   2085, camera_capture 1368, hazard_run 1364, race_capture 1306; `since_engine_start_msec=60778`; the sum of
   the suite times is 58047 ms); `hold_probe.gd` and its output (HOLD_PROBE files=73 find_usec=15829
   load_usec=2081058 fingerprint_usec=44602 second_pass_usec=42730; top loads: game_manager.tscn 782542,
   benchmark.tscn 354727, stress_flow_race.tres 227958, flow_capture.tscn 183480, latency_probe.tscn 133480);
   the long run (slowest: flow_speed 14344, skilled_vs_safe 9813, recorded_scripts 9004, race_simulation 4914,
   flow_capture 4730, no_tunnelling 4317, recovery_with_flow 4218, perfect_windows 3557, hygiene 3460,
   race_determinism 3189; `since_engine_start_msec=103070`; `TESTS_INFO passed=1002 skipped=0
   engine_warnings=0`); the final default run; the acceptance table with the time marked NOT met.
4. THE RESULT: `blocked` with `blocker.kind = "deferrable"` (the deliverable is finished, the checks pass, the
   one thing left is the measured target of 60 s): measured 60101 / 60149 / 60561 / the last run, target under
   60000, evidence COMMANDS.md sections 7 and 9, what was tried (rule 5 for the minute loop at 60 ticks/s; the
   probes hash, time, load, hold; the reading of the hot paths), next concrete fix (a task of its own for the
   test time: byte comparisons instead of second hashes in the suites of recorded races, one hash per tick
   shared by the checkers of a race, rule 5 for whole-race tests whose statement a pin already shows). Propose
   that task in `proposed_tasks`. `complete` ONLY if the final run is under 60000 AND that is said with all
   four values (three of three whole runs so far are over, so do not expect it).

## SESSION 6: STATE AT THE SUPERVISOR CHECKPOINT OF 66 % CONTEXT (older than the block above)
**State of the tree:** green and clean. `tools/dev/import` exit 0; default run exit 0, `suites=135 tests=983
failed=0`, `TESTS_LONG held_back=18`, `TESTS_HELD files=73 changed=0`; long run exit 0, `tests=1001 failed=0`,
`included=18`, `run_msec=102713`; ten bite runs caught and reverted (Grep `MUTATION` finds nothing). All of it is
in COMMANDS.md (sections 6.1 and 7; its head is rewritten for session 6). **The ONE open acceptance point: the
default run takes `run_msec=60149` (session 5: 60101), 0.10 to 0.15 s OVER the rule of 60 s.** D1 to D6, the
re-pins, the data suite, the events, the log, the bytes and the documents of the rule are done.
**Proved useless for the time (probes in the evidence folder, outputs in COMMANDS.md 7.2; do not repeat):** a
faster FNV loop in `SimHash` (no gain); holding scripts so that they are not compiled twice (`load_probe.gd`:
the engine keeps every script once loaded, `cached_after_drop=true`, second load 6 to 10 us). The pass, `step`,
`CleanFinishChecker.observe` and `RaceProgressTracker.rank` hold no avoidable work of a size that matters.
**NOT to do:** a cache of `RaceSimulation.state_hash()` (tests such as "the state handed to a caller is a copy"
prove their statement by that hash: a cache would weaken them); moving a test of another task to the long run.

### SESSION 6 ENDED HERE (supervisor wrap-up at 75 % context; returned status partial)
**Step 1 of the list below is DONE and verified by filtered runs only (COMMANDS.md section 8):**
tests/flow/test_slipstream_guards.gd has `_swap_loop(rate, seconds)`, `LOOP_ROUND_SECONDS` 14, the table
`LOOP_TOTALS` (14: 4 stints, FLOW [12, 9], started [1, 2], ended [1, 1, 0, 2]; 60: 17, [58, 36], [5, 8],
[4, 4, 4, 12]), the new default test
`test_d2_leaders_who_swap_for_one_round_earn_twelve_per_separated_encounter_at_60`, and BOTH minute loops in
`LONG_TESTS`. `tools/dev/run_tests -- --filter=test_slipstream_guards --long` -> exit 0, `tests=8 failed=0`,
835 ms, `included=2`; without `--long` -> exit 0, `tests=6 failed=0`, **277 ms** (409 to 418 before),
`held_back=2`. The new test bites (cap 13: `tests=1 failed=1`); the mutation is reverted and Grep `MUTATION`
finds nothing.
**NOT done after that move (do these first in session 7, then steps 2 to 6 below):** `tools/dev/import`; the
whole default run (expect 983 tests, `TESTS_LONG held_back=19`, about 135 ms less than 60149: the time is NOT
known yet) and the whole long run (expect 1002 tests, `included=19`).
**The documents are NOT yet changed for the move and say the old state in exactly these places** (Grep of
session 6): docs/TESTING_GUIDE.md lines 648 to 651 (rule 5: "Task `03-slipstream` added one (`TESTS_LONG
held_back=18`, **SL** section 7): `test_d2_leaders_who_swap_for_a_minute_..._at_120` ... the default run shows
the same loop at 60 ticks per second and the renewal to the tick at both rates." -> two long tests, 19, the
default run shows one round of the loop at 60 ticks/s with the new test and the renewal at both rates; cite the
COMMANDS.md section that holds the final runs), line 914 (section 9.1: "two leaders who swap for 60 s earn at
most 12 per ..." -> say which run holds the minute and which the round); docs/FLOW_SYSTEM.md line 2057 (one
long line of section 21 that names `swap_for_a_minute`: the test table of D2; check 21.8 too). Other
documents may give counts ("983 tests", "18" long tests, "1001"): Grep `held_back=18`, `1001` and
`included=18` in docs/ once the whole runs are made.

### EXACT NEXT ACTION (session 7), in this order (step 1 is DONE, see the block above)
1. Rule 5 of docs/TESTING_GUIDE.md section 5 for the loop of the leaders at 60 ticks/s (196 ms of the default
   run; "a test of whole-race length ... may leave the default run for the long run"), with ONE period of the
   same loop kept in the default run. In tests/flow/test_slipstream_guards.gd: `_swap_loop(rate)` (line 287)
   gets a second parameter, the seconds (60 for the two long tests; 14 = one period of the stints 5 s, 1.5 s,
   5 s, 2.5 s of `LOOP_HALF_SECONDS` for the new default test; read how it uses `LOOP_SECONDS` 60 and
   `LOOP_LAST_PAID` 10: the last 4 s of the minute are a part stint, a run of 14 s ends on a whole period with
   the totals of ONE period: racer 0 gets 12 + 0 = 12, racer 1 gets 3 + 6 = 9; verify them by the run, do not
   trust this line); add `test_d2_leaders_who_swap_for_one_period_earn_twelve_per_separated_encounter_at_60`
   (name it as you like, keep it under 100 columns) and put
   `test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_60` into `LONG_TESTS` beside
   the one at 120, with the comment where the default run still shows the statement (the period at 60 ticks/s
   and the renewal to the tick at both rates). Then `tools/dev/run_tests -- --filter=test_slipstream_guards
   --long` (8 tests, failed=0) and without `--long` (6 tests, `held_back=2`). Expect about -150 ms.
   The default run then has 983 tests still (one out, one in), `TESTS_LONG held_back=19`; the long run 1002.
2. The documents that name the loop or the counts (one Grep each for
   `swap_for_a_minute` and `held_back=18` in docs/): docs/TESTING_GUIDE.md rule 5 of section 5 (the paragraph
   "Task `03-slipstream` added one (`TESTS_LONG held_back=18`, **SL** section 7)" -> two long tests, 19, and
   what the default run still shows), section 9.1 (the slipstream bullet near line 914), docs/FLOW_SYSTEM.md
   section 21 (the test table of D2; 21.8), docs/KNOWN_ISSUES.md if KI-076 names it.
3. `tools/dev/import`, `tools/dev/run_tests` (the measurement), `tools/dev/run_tests -- --long` (1002 tests).
4. With the numbers: the time note of docs/TESTING_GUIDE.md section 1 (a paragraph after the one of
   `03-rail-grinding-fix1-1`, which ends "...COMMANDS.md` (sections 7 and 8)."), one sentence at the end of the
   Description cell of KI-066 in docs/KNOWN_ISSUES.md section C (anchor: "its long run has 982 tests and took
   100758 ms"), a row for `03-slipstream` at the end of the table of section J there (opened KI-076, changed
   KI-066), a row at the end of "## Phase 03 task log" of docs/DEVELOPMENT_STATUS.md (columns: Task id, Date,
   What now exists, Exact verification commands, Result, Evidence path, Unverified items; `run_msec` before
   58278 and after). Say every measured value (60101, 60149 before the move; the new ones after it).
5. The last `tools/dev/run_tests` after the last edit; COMMANDS.md section 8 (the move, its runs, the final
   runs) and its head; check that the documents say what the runs printed (TESTING_GUIDE 9.3 "What did not
   change", FLOW_SYSTEM 21.8, rule 5 "**SL** section 7" -> the section that holds the final runs).
6. THE RESULT: if the last default run is under 60000 ms: `complete` (say the margin and every measured value;
   KI-066 stays OPEN for the target of 50 s). If it is 60000 or more: do NOT move more proofs; record the gap in
   KI-066 as OPEN (measured value, the rule of 60 s, COMMANDS.md sections 7 and 8, what was tried: the probes,
   rule 5 for the loop; the next concrete fix: a task of its own for the test time, e.g. byte comparisons
   instead of second hashes in the suites of recorded scripts, or one hash per tick shared by the checkers of a
   race) and return `blocked` with `blocker.kind = "deferrable"` and the same facts. In both cases propose a
   task for the test time in `proposed_tasks` (the next Phase 03 tasks add suites; the margin is gone).

## SESSION 6 PROGRESS (older notes of session 6; the block above is newer)
- Tree at the start: as session 5 left it (`git status --short` equals the list of the task prompt; no
  `scripts/core` change). The default run is green; its ONE open point is the time (60101 ms in session 5).
- TIME, what was tried and measured (do NOT try again):
  - A faster FNV loop in `SimHash` (evidence `hash_probe.gd` of session 5 and `time_probe.gd` of session 6, both
    only probes, no suite): split at bit 40, one byte or two bytes per pass. Equal values on 2105 inputs, but NO
    reliable gain (512 bytes: now 37.0 ms / 1000, single 42.4, paired 41.4; 2053 bytes: 207.9 / 189.2 / 207.4).
    `scripts/core/sim_hash.gd` is UNCHANGED and stays so.
  - Costs (`time_probe.gd`, 1000 rounds, 60 ticks/s): solo tick 16.2 us, solo snapshot 21.9 us, solo
    `state_hash` 74.9 us; four racers: tick 81.7 us, snapshot 101.2 us, `state_hash` 296.7 us.
  - `RaceSimulation.step`, `_judge_drafts`, `SlipstreamJudge.advance`, `CleanFinishChecker.observe` and
    `RaceProgressTracker.rank` were read: no avoidable work of a size that matters (the pass costs 2 to 3 us of
    an 82 us tick of four racers). The hygiene load test (3.3 s) is compile time, not avoidable.
  - Where the +1.8 s over the baseline is (baseline suite times: `03-rail-grinding-fix1-1/COMMANDS.md` lines 165
    to 174 and 240 to 249): the three new suites 934 ms; hygiene +50; suites of races with rivals about +0.5 s
    in all (test_race_progress 2133 against 1925 to 1982, test_race_simulation 2190 against 2014 to 2130,
    test_race_determinism 2023 against 1844 to 2011): 8.7 % more bytes per state of four racers and the pass.
    That part is inherent. The baseline itself varies by 0.87 s between runs (57949 to 58820).
  - DECISION: no code change for time. Take the final measurement; if it is 60000 or more, run once more; if
    still over: TIME PLAN of session 3 (D5 at 120 with three assignments, D4 twin shorter; about 40 ms), then
    rule 5 for the 60 s loop at 60 ticks/s (196 ms; the default run would keep the renewal test), and if the
    run is still not under 60 s return `blocked` with `blocker.kind = "deferrable"` (KI-066 OPEN, the numbers
    above) with everything else finished.
- DONE (1): the nine bite runs, each caught (`tests=1 failed=1`) and reverted; rows in COMMANDS.md section 6.1.
  After the last revert: Grep `MUTATION` in scripts/, tests/, scenes/, resources/ finds nothing;
  `tools/dev/run_tests -- --filter=tests/flow/test_slipstream` -> exit 0, `suites=3 tests=18 failed=0` (guards
  409 ms, rules 334 ms, snapshots 222 ms). NEXT: (2) the long run.
- DONE (2): `tools/dev/run_tests -- --long` -> exit 0, `TESTS_SUMMARY suites=135 tests=1001 failed=0`,
  `TESTS_LONG held_back=0 included=18`, `TESTS_HELD files=73 changed=0`, `TESTS_DURATION run_msec=102713`
  (guards 765 ms with the long loop, rules 343, snapshots 231; no pin of a long test failed). NOT yet in
  COMMANDS.md (write it as section 7). NEXT: (3) `tools/dev/import` and default run A.
- DONE (3): `tools/dev/import` -> exit 0 (it registered `SlipstreamJudge` and `RaceSimulation` again after the
  reverts; no error line). Default run A, `tools/dev/run_tests` -> exit 0, `TESTS_SUMMARY suites=135 tests=983
  failed=0`, `TESTS_LONG held_back=18 included=0`, `TESTS_HELD files=73 changed=0`, BUT `TESTS_DURATION
  run_msec=60149` (149 ms OVER; session 5 had 60101: the tree stands at about 60.1 s). In run A: guards 413,
  rules 330, snapshots 213 (956 ms); hygiene 3490; test_recorded_scripts 5650; test_no_tunnelling 4348;
  test_recovery 2222; test_race_simulation 2181; test_race_progress 2113; test_race_determinism 1964.
  NOT yet in COMMANDS.md (section 7).
- SUPERVISOR CHECKPOINT (session 6) WAS HERE. IN HAND, NOTHING EDITED YET FOR IT: one more idea for the time,
  with every proof kept. `tests/hygiene/test_scripts.gd::test_every_script_loads_without_an_error` (3.26 s)
  loads every script of scripts/, scenes/ and tests/ with `load(path)` into a local variable and lets it go, so
  a suite or kit that no one else holds is compiled there and compiled AGAIN when `tests/harness/runner.gd`
  line 177 (`ResourceLoader.load(path)`, which reuses the cache) loads it for its own run. If the scripts that
  the hygiene test loaded stay referenced to the end of the run, the suites after `hygiene` (input, movement,
  project, race, racers, ui: about 50 suites and their kits) are not compiled a second time. To check first:
  (a) who can hold them to the end of the run (a `static var` of the hygiene suite dies with the suite script
  unless something keeps that script; `tests/harness/data_hold.gd` holds resources for the runner: `hold`,
  `release`, and it takes a fingerprint of each, which a script must not get); (b) that a held suite script
  changes no test (static variables of a suite would be shared with the copy that the hygiene test loaded: it
  is the same object then, loaded once). Measure with ONE default run. If it gives less than about 0.5 s or
  any risk shows, drop it and go the way of "DECISION" above (TIME PLAN, rule 5 for the loop at 60, then
  `blocked` / `deferrable`).
- STILL TO DO AFTER THE TIME: the documents of step 2 of "SESSION 4 ENDED HERE" (TESTING_GUIDE section 1 time
  note, KI-066 sentence, KNOWN_ISSUES section J row, DEVELOPMENT_STATUS Phase 03 task log row) with the final
  numbers; the last default run; COMMANDS.md section 7 (long run of DONE (2), run A, the probes
  `hash_probe.gd` / `time_probe.gd` with their outputs, the final runs) and its head (still says "work in
  progress"); check that the documents say what the runs printed (TESTING_GUIDE 9.3 "What did not change",
  FLOW_SYSTEM 21.8, rule 5 of section 5 "`TESTS_LONG held_back=18`, **SL** section 7").
- ORDER OF WORK NOW: (1) the nine bite runs of step 3 below, (2) `tools/dev/run_tests -- --long`, (3)
  `tools/dev/import` + default run A, (4) the documents of step 2 below with the numbers of run A, (5) the last
  default run B, (6) COMMANDS.md sections 6.1 (rows), 7 and its head, this file.

## SESSION 5 PROGRESS (the numbered list of "SESSION 4 ENDED HERE" is the plan)
- `tools/dev/import` -> exit 0. `tools/dev/run_tests` (the FIRST whole default run since the re-pins) -> exit 0,
  `TESTS_SUMMARY suites=135 tests=983 failed=0`, `TESTS_LONG held_back=18 included=0`, `TESTS_HELD files=73
  changed=0`, BUT `TESTS_DURATION run_msec=60101` (limit 60000; baseline 58278): GREEN BUT TOO SLOW. In that
  run: guards 393 ms, rules 334 ms, snapshots 207 ms (934 ms), hygiene 3512 ms, test_recorded_scripts 5553,
  test_no_tunnelling 4286, test_recovery 2311, test_race_simulation 2190, test_race_progress 2133,
  test_race_determinism 2023. NEXT: make room (TIME PLAN of session 3 + compare each suite with the baseline
  of COMMANDS.md section 1), then steps 2 to 5 of the plan below.

## SESSION 4 PROGRESS (read the numbered list of session 3 below for what is left)
- `tools/dev/import` -> exit 0 (start of session 4).
- Step 1 of the list below is DONE: docs/ARCHITECTURE.md section 4.28 (`DraftState`, `SlipstreamJudge` blocks,
  the place in the step, the table of changed classes), both classes in `IMPLEMENTED` of
  tests/architecture/test_interface_document.gd, section 5 (date, the task list, the prose, rows "Race" and
  "FLOW and skills"). `tools/dev/run_tests -- --filter=test_interface_document` -> exit 0, `tests=6 failed=0`.
- Step 2 is DONE: docs/FLOW_SYSTEM.md has the head note, the State paragraph (the playable race has ONE racer,
  `RaceScreen`: it pays no draft; races with recorded rivals do), the lines of sections 0, 1, 2, 8, 9, 10, 12
  (eight rows; "39 pack values") and 13, and the new section 21 (21.1 to 21.9, with the test table of D1 to D6).
- Hygiene DONE: the hygiene suite named 13 lines over 100 columns (scripts/flow/slipstream_judge.gd:76,
  tests/data/test_flow_defaults.gd:146, guards 88 and 99, rules 288 and 296, snapshots 37, 112, 114, 133, 157,
  198, 238); all wrapped, no behaviour changed. After it: `tools/dev/run_tests -- --filter=tests/hygiene/` ->
  exit 0, `tests=7 failed=0`; `-- --filter=tests/flow/test_slipstream` -> exit 0, `suites=3 tests=18 failed=0`
  (guards 418 ms, rules 336 ms, snapshots 211 ms, `TESTS_LONG held_back=1`);
  `-- --filter=tests/data/test_flow_defaults` -> exit 0, `tests=11 failed=0`.
- DONE after the checkpoint at 65 %: docs/TESTING_GUIDE.md has the dated head note (**SL** = the COMMANDS.md of
  this task), the note in the header of section 9, the slipstream bullet of section 9.1 (three suites +
  `draft_kit.gd`; it cites "**SL** section 6" for the bite runs), "**The re-pin of task `03-slipstream`**" at
  the end of section 9.3 (the table of old and new values, the adapted suites, "what did not change"; it cites
  **SL** sections 2, 5 and 7), and the long test in rule 5 of section 5 (`TESTS_LONG held_back=18`, "**SL**
  section 7"). docs/KNOWN_ISSUES.md has the head note of the task (counts: 6 BLOCKED, 9 UNVERIFIED, 37 OPEN,
  24 resolved: 76 entries) and the new row KI-076 in section C (after KI-075).
- Bite run 1 of 10 DONE and REVERTED (the delay + 1: `tests=18 failed=15`; COMMANDS.md section 6.1). A Grep
  for `MUTATION` in scripts/**/*.gd and tests/**/*.gd finds NOTHING: the tree holds no mutation.
- Evidence: COMMANDS.md section 6 holds every command of session 4 with its output.

## SESSION 4 ENDED HERE (supervisor wrap-up at 76 % context; returned status partial) - EXACT NEXT ACTION
**State of the tree: imports; every filtered run of session 4 is green (interface document, hygiene, the three
slipstream suites, the FLOW data suite). The WHOLE default run has NOT been made in any session since the
re-pins of session 2: that is the first risk. No acceptance criterion is claimed.**
Session 5, in this order (read nothing that the step in hand does not need; the documents are long):
1. `tools/dev/import`, then `tools/dev/run_tests` (the whole default run; expect `suites=135`, about 983 tests,
   `TESTS_LONG held_back=18`, `failed=0`, `run_msec` under 60000; baseline 58278). If a suite fails, read its
   lines with a filtered run (`-- --filter=<suite path>`; a filter may also name one test,
   `<suite path>::<test method>`). Suites not run since the change: tests/app/, tests/movement/, tests/camera/,
   tests/ui/, tests/audio/, tests/racers/, tests/environment/, tests/debug/, tests/core/, tests/boot/,
   tests/harness/, tests/architecture/ (other than the interface document). If `run_msec` is not clearly
   under 60000 apply the TIME PLAN (in the session 3 notes below).
2. With the numbers of that run: the time note of docs/TESTING_GUIDE.md section 1 (a paragraph after the one
   of `03-rail-grinding-fix1-1`, which ends "...COMMANDS.md` (sections 7 and 8)."); one sentence at the end of
   the Description cell of the KI-066 row of docs/KNOWN_ISSUES.md section C (anchor: "its long run has 982
   tests and took 100758 ms (`development/autonomy/evidence/03-rail-grinding-fix1-1/COMMANDS.md` sections 7
   and 8)."); a row for `03-slipstream` at the end of the table of section J of docs/KNOWN_ISSUES.md (opened
   KI-076, changed KI-066); a row for `03-slipstream` at the end of "## Phase 03 task log" of
   docs/DEVELOPMENT_STATUS.md (columns: Task id, Date, What now exists, Exact verification commands, Result,
   Evidence path, Unverified items; `run_msec` before 58278 and after).
3. The other nine bite runs. Use a filter of ONE test each to keep the output small (the whole three suites
   print about 60 failure lines). Mark `MUTATION`, revert, Grep that none is left, add a row each to the table
   of COMMANDS.md section 6.1:
   - cap 13 (`_cap = config.draft_encounter_cap_flow + 1` in `SlipstreamJudge._init`) with
     `--filter=test_slipstream_rules.gd::test_d1_a_draft_pays`;
   - renewal R - 1 (`_renewal_ticks = ... - 1`) with `--filter=test_slipstream_guards.gd::test_d2_an_encounter`;
   - the route test off (`if rival.route_id != motion.route_id:` -> `if false:` in `verdict_among`) with
     `--filter=test_slipstream_guards.gd::test_d3_a_rival_on_another_route`;
   - the level test off (`elif false:`) with `--filter=test_slipstream_guards.gd::test_d3_a_rival_on_another_level`;
   - the wall test off (`elif false:` for `_wall_between`) with
     `--filter=test_slipstream_guards.gd::test_d3_a_solid_proxy`;
   - a racer that finished in this tick kept as a source (scripts/race/race_simulation.gd, the racer loop:
     the two `append` lines of `_draft_sources` / `_source_s` moved out of the `else:` of `if racer.finished:`
     so that they run for every `racing` racer) with `--filter=test_slipstream_snapshots.gd::test_a_draft_ends`;
   - D5, the pass inside the loop of the racers: at the end of the loop body, for a `racing` racer that has
     not finished, fill `_draft_sources` from all unfinished `_state.racers` motions, call
     `_slipstream.verdict_among(motion, _draft_sources, racing_tick + 1)`, `advance` and `_add_draft_events`,
     and switch the pass after the loop off; with `--filter=test_slipstream_rules.gd::test_d5`;
   - a draft point as a skill grant (`SkillEvent.passive(key, 1)` -> `SkillEvent.skill(...)`; read the
     signature at scripts/flow/skill_event.gd line 25) with `--filter=test_slipstream_rules.gd::test_d4_a_draft`;
   - the pre-check of `_judge_drafts` with half the gap (`_draft_max_gap = flow_config.draft_max_gap_m * 0.5`
     in `RaceSimulation.setup`) with `--filter=test_slipstream_rules.gd::test_d1_both_sides`.
   Then `tools/dev/run_tests -- --filter=tests/flow/test_slipstream` (18 tests, failed=0).
4. `tools/dev/run_tests -- --long` (expect `TESTS_LONG held_back=0 included=18`; a pin of a race with rivals
   in a long test, e.g. the capture or benchmark suites, may fail: re-pin it by TESTING_GUIDE 9.3 and add it
   to the table there and to COMMANDS.md section 3).
5. After the LAST edit: `tools/dev/import` and `tools/dev/run_tests` once more; write them as COMMANDS.md
   section 7 (the documents cite "**SL** section 7" for the final default runs and `TESTS_LONG held_back=18`)
   and rewrite the head of COMMANDS.md (it still says "work in progress"). Check that what the documents say
   of the final runs is what the runs printed (TESTING_GUIDE 9.3 "What did not change", FLOW_SYSTEM 21.8
   "The regression anchor"). Return `complete` only with every acceptance criterion checked.

## (older) SUPERVISOR CHECKPOINT AT 65 % CONTEXT (session 4) - superseded by the block above

## SESSION 3 ENDED HERE (supervisor wrap-up at 75 % context; returned status partial)
**State of the tree: imports (no new `class_name` since the last `tools/dev/import`; run it once at the start
of session 4 anyway). The default run is still RED for ONE known reason: tests/architecture/
test_interface_document.gd (ARCH section 4 lacks the declarations of this task). Everything else that was run
is green. The whole default run, the long run and the mutation runs were NOT made in session 3.**
Evidence so far (real outputs): development/autonomy/evidence/03-slipstream/COMMANDS.md sections 1 to 5.

### Done and verified in session 3 (do not redo)
- Re-pins: `-- --filter=tests/race/` -> `suites=18 tests=148 failed=0`.
- The three suites exist and pass: `-- --filter=tests/flow/test_slipstream` -> `suites=3 tests=18 failed=0`
  (guards 404 ms, rules 328 ms, snapshots 227 ms; `TESTS_LONG held_back=1`); `-- --filter=tests/flow/` ->
  `suites=22 tests=110 failed=0`.
- Speed-up of `RaceSimulation._judge_drafts` (private `_source_s`, `_draft_min_gap`, `_draft_max_gap`): the 18
  tests pass with it and `-- --filter=tests/race/test_race_determinism` -> `tests=5 failed=0` (hashes hold;
  the suite took 2123 ms, as before: the pass was not a visible cost there).
- docs/TECHNICAL_PLAN.md **TD-059 is WRITTEN** (after TD-058, before "## 3."), with the row
  `| \`draft_level_tolerance_m\` | 1.8 |`; `-- --filter=tests/data/test_flow_defaults` -> `tests=11 failed=0`
  (the suite has eight draft cases in its "cannot run a race" test and a corrected head comment).

### UPDATE after the supervisor asked to continue (same session, after the partial return)
- docs/ARCHITECTURE.md section 4: the 28 differences are WRITTEN (blocks of `RacerState`, `RaceState`,
  `RaceSimulation`, `RaceEvents`, `FlowConfig`, `SkillLog`, `FlowChange`);
  `tools/dev/run_tests -- --filter=test_interface_document` -> exit 0, `tests=6 failed=0`. So the one known
  red suite is green. STILL OPEN in step 1 below: the new section 4.28 (`DraftState`, `SlipstreamJudge`) with
  both classes added to `IMPLEMENTED` of tests/architecture/test_interface_document.gd, and section 5.
  Steps 2 to 6 below are untouched. The whole default run is still NOT run (hygiene on the new files unknown).

### EXACT NEXT ACTION (session 4), in this order
1. **docs/ARCHITECTURE.md section 4** (the suite printed these 28 differences; anchors by line number, verify
   with one Grep each): line 600 `var grind: GrindState = GrindState.new()` -> add
   `var draft: DraftState = DraftState.new()` after it; near line 679 (`RaceState` block) add
   `static func writes_drafts(racer_count: int) -> bool`; line 849 `const SNAPSHOT_VERSION: int = 7` -> 8, add
   `const SOLO_SNAPSHOT_VERSION: int = 7` and `static func snapshot_version_of(racer_count: int) -> int`;
   line 2159 after `const GRIND_STARTED...` add `const DRAFT_STARTED: StringName = &"draft_started"` and
   `const DRAFT_ENDED: StringName = &"draft_ended"`, and append `, DRAFT_STARTED, DRAFT_ENDED` to `ORDER` and
   `FLOW_TYPES`; `FlowConfig` block (exports from line 2730): add the eight exports in the order of the
   script (`draft_min_gap_m: float = 2.0`, `draft_max_gap_m: float = 8.0`,
   `draft_lateral_tolerance_m: float = 0.8`, `draft_flow_per_second: int = 3`,
   `draft_delay_seconds: float = 0.5`, `draft_encounter_cap_flow: int = 12`,
   `draft_renewal_seconds: float = 2.0`, and with the plan values `draft_level_tolerance_m: float = 1.8`);
   `SkillLog` block (lines 3031 and 3071): `const OUTCOME_DRAFT: StringName = &"draft"`,
   `REASON_STARTED` `&"started"`, `REASON_OUT_OF_RANGE` `&"out_of_range"`, `REASON_OTHER_ROUTE`
   `&"other_route"`, `REASON_OTHER_LEVEL` `&"other_level"`, `REASON_WALL` `&"wall"`; `FlowChange.Kind`:
   append `, DRAFT_STARTED, DRAFT_ENDED`. Then a new **section 4.28** (after 4.27, which starts at line 4150,
   before "## 5." at line 4534) with `gdscript` blocks of the public declarations of `DraftState` and
   `SlipstreamJudge` (copy them from scripts/flow/draft_state.gd and slipstream_judge.gd: enum `Verdict`,
   consts, vars, funcs; look at how 4.27 writes a block), and add both classes to `IMPLEMENTED` of
   tests/architecture/test_interface_document.gd. Run `tools/dev/run_tests -- --filter=test_interface_document`
   until `failed=0`. Then **section 5** (line 4534 on): the row of the module that holds the slipstream.
2. docs/FLOW_SYSTEM.md **section 21** (from TD-059, which holds every rule; + the head note and one line each
   in sections 0, 1, 2, 8, 9, 10, 12, 13 where passive gains, events, reasons, state and tunables are listed).
3. docs/TESTING_GUIDE.md: 9.1 (the three suites and draft_kit), 9.3 (the re-pin table = COMMANDS.md section 3
   with old and new values and the reason; also the adapted suites), rule 5 of section 5 (one more long test:
   `test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_120` of
   tests/flow/test_slipstream_guards.gd, `TESTS_LONG held_back=18`), section 1 time note (after the final run).
4. docs/KNOWN_ISSUES.md: KI-066 (run times), new KI-076 (verify the number with one Grep): feel of the draft
   unverified (KI-007), no indicator (`03-traversal-feedback`) and no cue (`03-traversal-audio-cues`) yet, a
   racer in a recovery drafts, a low or overhead proxy between two racers counts as a wall, `finished` not
   reachable with the data values. docs/DEVELOPMENT_STATUS.md: one row at the end of "## Phase 03 task log".
5. Bite runs (mark `MUTATION`, revert, Grep that none is left), each with
   `tools/dev/run_tests -- --filter=tests/flow/test_slipstream`: delay off by one (`_delay_ticks + 1`), cap 13,
   renewal R - 1, the route test removed, the level test removed, the wall test removed, a finished rival kept
   as a source, the pass moved into the racer loop (D5), `SkillEvent.passive` -> a skill grant; and the
   pre-check of `_judge_drafts` with `_draft_max_gap` halved (must fail a bound test). Record each in
   COMMANDS.md section 6.
6. Final: `tools/dev/import`; `tools/dev/run_tests` (failed=0; `run_msec` under 60000, baseline 58278; expect
   about +1.0 s; if it is not clearly under 60 s apply the TIME PLAN of the block below);
   `tools/dev/run_tests -- --long`; COMMANDS.md sections 7 on; hygiene (100 columns, a tab counts 4: the
   suite names any line; tests/flow/test_slipstream_guards.gd has long lines that were not checked yet);
   this file.

## SESSION 3 PROGRESS (older notes of session 3; the block above is newer)
- `tools/dev/run_tests -- --filter=tests/race/` -> exit 0, `suites=18 tests=148 failed=0` (the re-pins hold).
- tests/flow/test_slipstream_rules.gd FIXED and trimmed: `-- --filter=test_slipstream_rules` -> `tests=7
  failed=0`, `msec=404` alone. Causes of the two old failures, both in the tests: (1) a float literal with 17
  digits is read as the bound itself, so the far sides are computed (`2.0 - pow(2.0, -52.0)`,
  `8.0 + pow(2.0, -49.0)`, `0.8 + pow(2.0, -53.0)`, `1.8 + pow(2.0, -52.0)`); (2) D5: the lists inside a
  constant `Array[PackedInt32Array]` are plain Arrays (`typeof` 28) and an index through a variable typed
  `PackedInt32Array` gave 0, so every role was put into slot 0. Now one flat `PackedInt32Array` of 18 numbers.
  `%.17g` is no GDScript format (use `%s`).
- Measured (debug run, 60 ticks/s): a tick of a pair costs about 42 to 46 us, of a solo race 19 us, a pair
  set-up 0.9 ms, a state read + write 0.3 ms. So 60 s of a pair cost 165 ms at 60 ticks/s and 330 ms at 120.
- tests/flow/draft_kit.gd has `set_gap`, `swap`, `walled_race(rate)` (open course + full blocker "..B.." at
  `WALL_S` 300 m, racers at `WALK_SCALE` 0.1) now.
- Facts found: `draft_ended` [`finished`] cannot be reached in play with the data values (a rival 2 m or more
  ahead on the same route crosses the finish first, and a finished rival is no source, so the draft ends
  `out_of_range`); it is reachable with a smaller `draft_min_gap_m` or a restored state. Say so in section 21.
- tests/flow/test_slipstream_guards.gd WRITTEN and green (supervisor checkpoint):
  `tools/dev/run_tests -- --filter=test_slipstream_guards --long` -> exit 0, `tests=7 failed=0`, `msec=814`
  with the long test (`TESTS_LONG held_back=0 included=1`). Its tests: D2 renewal to the tick (R - 1 ticks
  outside: record `draft`/`capped` at the delay, no point; R ticks: `draft_started` 0 and point 13), the 60 s
  loop of leaders at 60 (default run) and at 120 (`LONG_TESTS`, 7200 pair ticks = 330 ms; pull it back into
  the default run ONLY if the final default run leaves about 1 s of margin), D3 other route (route fixture:
  racer on route 0 at 30 m lateral 1.1, rival on route 1 lane 1 at 35 m; control on one route), other level
  (rival AIRBORNE at 30 m; control on the ground), wall + beside the wall + behind a hazard
  (`Draft.walled_race`), and 19 direct `verdict_among` cases (kinds of proxy, routes, edges, corners, a moving
  blocker at two ticks). Loop table: stints of 5 s / 1.5 s / 5 s / 2.5 s pay 12 / 3 / 0 / 6, last 4 s pay 10;
  totals 58 and 36 FLOW; started 5 and 8; ended 4 x `capped 12`, 4 x `out_of_range 3`, 4 x `out_of_range 6`.
- tests/flow/test_slipstream_snapshots.gd WRITTEN and green (5 tests: `DraftState` bytes and `read_from`
  refusals; versions 8 / 7, sizes 1053 (pair, no paid key; + 16 per paid key) / 512 (solo), labels refused,
  old layout refused; 16 `restore` cases per rate (`belongs`); D6 restore into the same race, into another
  race, replay from the start: equal bytes and events in every tick, 3 points not 5; a slipstream rolled back
  alone gets 2 `refused`/`duplicate`; the finish: the rival finishes first -> `draft_ended out_of_range 1`, a
  finished rival is no source, finished racers idle, a finished racer with an open encounter refused, and
  `draft_ended finished 0` + record `draft`/`finished` from a restored state).
- ALL THREE SUITES TRIMMED. `tools/dev/run_tests -- --filter=tests/flow/` -> exit 0, `suites=22 tests=110
  failed=0`, `TESTS_LONG held_back=10`; in that run guards 405 ms, rules 337 ms, snapshots 209 ms = 951 ms
  (the D2 renewal test starts from a restored draft one point before its cap; D5 runs to the first point of
  the chaser; D6 middle = `DELAY + POINT + 7`, rest = `2 * POINT`).
- SUPERVISOR CHECKPOINT AT 67 % CONTEXT. LAST EDIT, NOT YET RUN: scripts/race/race_simulation.gd got a speed-up
  of `_judge_drafts` with no change of behaviour: new private `_source_s: PackedFloat64Array` (the `s` of
  each source, appended beside `_draft_sources` in the racer loop, cleared with it), `_draft_min_gap` /
  `_draft_max_gap` (set in `setup` from the flow config); `_judge_drafts` calls
  `_slipstream.verdict_among` only for a racer with a source whose gap passes
  `not (gap < _draft_min_gap or gap > _draft_max_gap)` (the first comparison of `verdict_among`), else the
  verdict is `NONE`. Reason: the pass cost about 4 us per pair tick and more for four racers in every
  multi-racer suite, and the default run has 1.18 to 2.05 s of margin (baseline 58278 ms).
  FIRST THING TO RUN: `tools/dev/run_tests -- --filter=tests/flow/test_slipstream` (18 tests, failed=0
  expected) and `tools/dev/run_tests -- --filter=tests/race/test_race_determinism` (re-pinned hashes must
  hold). If either fails, revert that edit (the old body: `var verdict = _slipstream.verdict_among(
  racer.motion, _draft_sources, end_tick)` for every unfinished racer).
- TIME PLAN: the three suites cost about 0.95 s of the default run; the hygiene suite will cost a little more
  for 6 new files. If the final default run is not clearly under 60000 ms: (1) D5 at 120 ticks/s with the
  three cyclic assignments only, (2) the D4 twin to `DELAY + 2 * POINT` ticks with a grace of
  `DELAY + POINT + POINT / 2`, (3) only then move the 60 s loop at 60 ticks/s to `LONG_TESTS` too.
- NEXT (in this order; nothing of it is started):
  1. The two runs above.
  2. Documents needed for a green run: docs/TECHNICAL_PLAN.md TD-059 with the table row
     `| \`draft_level_tolerance_m\` | 1.8 |` (tests/data/test_flow_defaults.gd cites it; also add
     `_draft_problems` cases to that suite's "cannot run a race" test and fix its head comment);
     docs/ARCHITECTURE.md section 4 (run `tools/dev/run_tests -- --filter=test_interface_document`, it prints
     each difference; add `DraftState` + `SlipstreamJudge` as 4.28 and to `IMPLEMENTED` of
     tests/architecture/test_interface_document.gd) and section 5.
  3. docs/FLOW_SYSTEM.md section 21 (+ the short notes in the other sections), docs/TESTING_GUIDE.md (9.1 the
     three suites, 9.3 the re-pin table of COMMANDS.md section 3, section 1 time note, rule 5 list of long
     tests: +1 = `test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_120`, so
     `TESTS_LONG held_back=18`), docs/KNOWN_ISSUES.md (KI-066 run times, new KI-076), docs/
     DEVELOPMENT_STATUS.md (one row at the end of "## Phase 03 task log").
  4. Bite runs (mark `MUTATION`, revert, Grep that none is left): delay off by one, cap 13, renewal R - 1,
     route test removed, level test removed, wall test removed, a finished rival as a source, the pass decided
     inside the racer loop (D5), `SkillEvent.passive` -> a combo step.
  5. Final: `tools/dev/import`, `tools/dev/run_tests` (failed=0, `run_msec` under 60000),
     `tools/dev/run_tests -- --long`; COMMANDS.md sections 5 on; this file.
- FOR THE DOCUMENTS (decisions of session 3, not yet written anywhere else):
  - `draft_ended` [`finished`] is not reachable in play with the data values (the rival is 2 m or more ahead
    and finishes first; a finished rival is no source, so the draft ends `out_of_range`); a smaller
    `draft_min_gap_m` or a restored state reaches it; the test uses a restored state.
  - A snapshot of a pair is 1053 bytes without a paid key; each paid key adds 16 (key and group).
  - The loop of the leaders is one loop with stints of 5 s, 1.5 s, 5 s, 2.5 s: both the encounter that is not
    renewed after 1.5 s and the ones that are renewed after 2.5 s and 5 s; at 120 ticks/s it is a long test.
  - The far side of a bound in the unit test is the next double (2 - 2^-52, 8 + 2^-49, 0.8 + 2^-53,
    1.8 + 2^-52); in the race test it is 2^-30 m.

## SESSION 2 ENDED HERE (supervisor wrap-up at 77 % context; returned status partial)
The tree imports (`tools/dev/import` exit 0 after the last new `class_name`). **The default run is RED on
purpose-unfinished work; no acceptance criterion is claimed.** Evidence so far (real outputs, old and new value
of every pin): development/autonomy/evidence/03-slipstream/COMMANDS.md.

### Exact state of the checks
- NOT RUN since the re-pin edits: the whole default run; tests/race/ and tests/flow/test_flow_state.gd were
  edited after their last run (edits listed under "RE-PINS" below are all WRITTEN now: test_race_determinism
  `PINNED`, test_race_events 28 types and the test renamed `..._twenty_eight_...`, test_rail_snapshots
  (`SOLO_SNAPSHOT_VERSION`), test_route_snapshots (version 8, `layout_bytes` layout 8, tests renamed),
  test_route_connectors (event loop skips `draft_started` / `draft_ended`), test_flow_state).
- KNOWN RED until the documents exist: tests/architecture/test_interface_document.gd (ARCH section 4 blocks:
  `RacerState.draft`, `RaceState.writes_drafts`, `RaceSimulation.SNAPSHOT_VERSION` 8 +
  `SOLO_SNAPSHOT_VERSION` + `snapshot_version_of`, `RaceEvents` consts/`ORDER`/`FLOW_TYPES`,
  `FlowChange.Kind`, the eight `FlowConfig` exports, the `SkillLog` consts; add `DraftState` and
  `SlipstreamJudge` as section 4.28 and to `IMPLEMENTED`; the suite prints each difference);
  tests/data/test_flow_defaults.gd (needs the line `| \`draft_level_tolerance_m\` | 1.8 |` in TD-059 of
  docs/TECHNICAL_PLAN.md; also add `_draft_problems` cases to its "cannot run a race" test and fix its
  head comment).
- NOT RUN on the new files: tests/hygiene (100 columns, typed), tests/architecture scans, `-- --long`.
- tests/flow/draft_kit.gd + tests/flow/test_slipstream_rules.gd are WRITTEN;
  `tools/dev/run_tests -- --filter=test_slipstream_rules` -> `tests=7 failed=2`, `msec=606` (TOO SLOW: the
  three suites should cost about 0.5 s together; the baseline run is 58278 ms of 60000). PASSING: D1 full run
  (points at draft ticks 50..270 / 100..540, exactly 12, gap 2.0 and lateral 0.8 held to the bit, records,
  keys), D1 both sides of each bound in a race (EPSILON 2^-30), D4 twin (combo, grace, s, speed equal in every
  tick), D4 full meter (100 and 95), event order of two drafts + a grant in one tick. FAILING, both are
  problems of the TESTS:
  1. `test_each_bound_...`: the literal `1.9999999999999998` is parsed as 2.0 by GDScript (the check "the far
     sides are other numbers" fails too). Fix: build the far sides by arithmetic, not literals, in a function
     instead of the const `BOUNDS`: `2.0 - pow(2.0, -52.0)`, `8.0 + pow(2.0, -50.0)`,
     `0.8 + pow(2.0, -53.0)`, `1.8 + pow(2.0, -52.0)` (and the negatives), and keep the check that each
     differs from its bound.
  2. `test_d5_...`: with `speed_scales` [1.0, 1.05, 1.05] and `forward_speed` 12 x scale NO racer drafts at
     all (third 4 m behind the chaser: meter 0, no event), in every assignment, while the trio WITHOUT scales
     (the event-order test) drafts as expected. Not understood yet. Debug first: print
     `state.racers[i].motion.s` and `.forward_speed` after one tick and `Draft.run(simulation, slot, 130)`;
     suspect how the movement treats a restored `forward_speed` above the base speed or a scale above 1 (read
     `RaceSetup.problems()` for `speed_scales` limits and `MovementIntegrator` speed easing). If scales above 1
     are the cause, use scales at or below 1 (leader 0.95, the others 1.0) and positions to match.
  Then trim the suite: e.g. D5 with 6 assignments at 60 ticks/s and 2 at 120, D4 full meter 100 at 60 and 95 at
  120, shorter tails; measure with the filter run (`TEST_SUITE_TIME`).

### Decisions taken in session 2 (record them in TD-059 and KI-076)
- A racer that stands in a recovery behind a rival inside the range drafts like any other (seen in
  tests/race/test_route_connectors.gd: `draft_started` / `draft_ended out_of_range` of a racer waiting in its
  recovery while the other pulls away): the plan names no speed or recovery condition (section 4.4 is binding
  as written); 01 "no stationary looping" is met by the cap and the renewal, which bind whatever the speeds
  are. List it in KI-076 as an observation for the playtest, with the feel of the draft (KI-007 style) and
  "no draft indicator or cue until tasks 9 and 10".
- Wall = any solid proxy (blocks, low, overhead) whose plan-view box the line between the two racers meets:
  a low barricade or an overhead sign between the pair also pauses the draft (plan: "a solid proxy between
  them"). Say so in section 21 and KI-076 (tuning observation).
- The four-racer race of test_race_determinism: its racers run abreast at one speed (four clean scripts, all
  end in tick 3794), so the re-pin reason is version + bytes; that NO racer drafts there is NOT verified:
  either verify (count `draft_started` in `run_race`) or do not claim it.

### EXACT NEXT ACTION (session 3)
1. `tools/dev/run_tests -- --filter=tests/race/` and `-- --filter=tests/flow/test_flow_state` : the re-pin
   edits must pass (expect only what the list above names). Then fix the two failing tests of
   test_slipstream_rules.gd (above) and trim its time.
2. Write tests/flow/test_slipstream_guards.gd: D2 renewal (R - 1 ticks outside pays nothing more and records
   `draft`/`capped` at the delay; R ticks pays again; move the racer by a restore), the 60 s leader-swapping
   loop by restores that exchange the two positions (period 1.5 s: 12 per racer in all; period 5 s: 12 per
   encounter, 6 encounters per racer, 72 FLOW; put the 120 ticks/s runs in `LONG_TESTS` if the default run
   passes 60 s), D3 other route (tests/race/route_kit.gd `Routes.build()`: racer A on route 0 at s 20,
   lateral 1.1, lane 2; rival on route 1 lane 1 (lateral 1.1) at s 25; control with the rival on route 0),
   other level (rival AIRBORNE at height 30 with the control on the ground; run to the control's first
   point), wall (open course + `row_s`/`row_cells` "..B.." between two racers with `speed_scales` 0.1 and
   `forward_speed` 1.2, control with the blocker in the next lane "...B."), behind a hazard (the rival 50 m
   ahead: no record, idle), and direct `verdict_among` cases with `Draft.judge(rate, proxies)` (box between,
   beside, touching, a gap proxy, another route, a diagonal that clips a corner).
3. Write tests/flow/test_slipstream_snapshots.gd: `DraftState` bytes (41), `read_from` refusals,
   `RaceSimulation.restore` refusals (`belongs`: encounter above 12, outside at R, accrual at the tick rate or
   before the delay, not idle for a finished racer, more draft ticks than racing ticks), versions (two racers:
   1053 bytes, starts with 8, label 7 refused; solo: 512 bytes, starts with 7, label 8 refused), D6 (restore
   inside an encounter into the same and into a fresh race, replay: equal bytes in every tick, equal events,
   same meter; a rolled-back draft state with the ledger kept gets `refused`/`duplicate`, pays nothing), the
   finish (`draft_ended finished`, state idle, `points_total` kept; a finished rival is no source).
4. Bite runs (mark `MUTATION`, revert, Grep that none is left): e.g. delay off by one, cap 13, renewal R - 1,
   route test removed, level test removed, wall test removed, the draft pass moved before the movement of a
   later racer, `SkillEvent.passive` -> `skill`.
5. Documents: TD-059 (with the table row `| \`draft_level_tolerance_m\` | 1.8 |`), docs/FLOW_SYSTEM.md
   section 21 (+ head note, sections 0, 1, 2, 8, 9, 10, 12, 13), ARCH 4 (blocks + 4.28) and 5,
   docs/TESTING_GUIDE.md (9.1 suites, 9.3 re-pin table from COMMANDS.md section 3, section 1 time note),
   docs/KNOWN_ISSUES.md (KI-066 run times, new KI-076), docs/DEVELOPMENT_STATUS.md (one row at the end of
   "## Phase 03 task log"). Verify the next free numbers with one Grep each (TD-059, KI-076, ARCH 4.28,
   FLOW_SYSTEM section 21).
6. Final: `tools/dev/import`, `tools/dev/run_tests` (failed=0, `run_msec` under 60000; record it),
   `tools/dev/run_tests -- --long`; complete COMMANDS.md (sections 5 on: re-run results, bite runs, final
   runs); update this file.

## SESSION 2 PROGRESS (older notes of session 2; the block above is newer)
- Baseline before any edit (HEAD fc17aa1): `tools/dev/run_tests` -> `TESTS_DURATION run_msec=58278`,
  `TESTS_SUMMARY suites=132 tests=965 failed=0`.
- WRITTEN (imported once with `tools/dev/import`, no error; tests NOT yet run on it):
  scripts/flow/draft_state.gd (`DraftState`, 41 bytes), scripts/flow/slipstream_judge.gd (`SlipstreamJudge`:
  `verdict_among`, `advance`, `finish`, `belongs`, `ACTION_CODE` 9; no `in_zone` function: the unit test asks
  `verdict_among` with hand-made `MotionState`s at the exact bounds), `FlowConfig` (7 pack values in the new
  export group "Pack values (01 Slipstream / overtaking)" + plan value `draft_level_tolerance_m` 1.8;
  `_draft_problems`), resources/flow/flow_config.tres, `SkillLog` (`OUTCOME_DRAFT`, `REASON_STARTED`,
  `REASON_OUT_OF_RANGE`, `REASON_OTHER_ROUTE`, `REASON_OTHER_LEVEL`, `REASON_WALL`; an end is recorded with its
  cause as the reason, there is no reason `ended`), `FlowChange.Kind` + `DRAFT_STARTED`, `DRAFT_ENDED`,
  `RaceEvents` + `draft_started`, `draft_ended` (28 types), `RacerState.draft` (copied, not written by the
  racer), `RaceState.writes_drafts` + the draft section after the ranking, `RaceSimulation`
  (`SNAPSHOT_VERSION` 8, `SOLO_SNAPSHOT_VERSION` 7, static `snapshot_version_of(racer_count)`, `_slipstream`,
  `_draft_sources`, `_judge_drafts`, `_add_draft_events`, restore check), tests/race/race_kit.gd
  (`snapshot_of` writes `snapshot_version_of`).
- DONE SINCE: data rows in tests/data/test_flow_defaults.gd (47 rows, 39 pack values; the row of
  `draft_level_tolerance_m` cites the fragment "| `draft_level_tolerance_m` | 1.8 |" of TD-059, which is NOT
  written yet, so that suite fails until docs/TECHNICAL_PLAN.md has it); tests/flow/test_flow_state.gd
  (size 2053 for four racers, the round trip test renamed to version 8, labels 1..8 refused for a solo race).
- FIRST FULL RUN ON THE NEW CODE (supervisor checkpoint, session 2): exit 1. The tool output cuts the middle of
  a long run, so the failures were read with filtered runs (`tools/dev/run_tests -- --filter=tests/<area>/`):
  tests/benchmark/ 115 tests failed=0 and tests/capture/ 11 tests failed=0 (no pin of the default run changed
  there; the long run `-- --long` is NOT checked yet), tests/flow/ failed=2 (test_flow_state.gd, fixed since),
  tests/race/ failed=7. Solo pins held (test_recorded_scripts, test_skilled_vs_safe, test_recovery_with_flow
  passed unchanged). NOT yet run after the change: tests/data/, tests/hygiene/, tests/architecture/ (fails
  until ARCH section 4 has the new declarations), tests/app/ and the other areas.
- RE-PINS STILL TO WRITE (old -> new, from that first run; reason: version 8 and the 41 bytes of slipstream of
  each racer after the ranking, TD-059):
  - tests/race/test_race_determinism.gd, the four-racer race: final hash at 60 `25ea6927bd11a702` ->
    `1f58328b814cf10e`, samples at 60 `1b5edbdaf01d9d5c` -> `3a55d4f8ad2af7e4`, final at 120
    `3134b5c6635a4a9e` -> `6671992cda86baf3`, samples at 120 `0ba689f426150d4c` -> `0571c7e7857367d2`
    (`END_TICKS` did not fail). Check whether the racers of that race draft at all before writing the reason.
  - tests/race/test_race_events.gd: 26 -> 28 types (`draft_started`, `draft_ended` appended).
  - tests/race/test_rail_snapshots.gd line 136 to 141: solo race; it writes `SNAPSHOT_VERSION - 1` and expects
    a refusal: use the label 6 and `SOLO_SNAPSHOT_VERSION` (7) there.
  - tests/race/test_route_snapshots.gd: its races have several racers: version 8, `layout_bytes` needs the
    layout 8 (the draft of each racer after the ranking), and the labels 7 and 8 in the refusal loops.
  - tests/race/test_route_connectors.gd `test_a_minor_hit_a_major_hit_and_a_fall_on_a_branch_...` (two racers):
    its event lists now hold `draft_started started` / `draft_ended out_of_range` (a racer that stands in a
    recovery 2 to 8 m behind the other, which pulls away slowly, is in range for more than 0.5 s). Decision:
    the plan names no speed or recovery condition, so this is the rule as written (TD-059, KI-076); the test
    judges hits and recoveries, so its event loop skips the two draft types (comment + row in the re-pin table).
- NEXT ACTION: write those re-pins, then tests/flow/draft_kit.gd + test_slipstream_rules.gd,
  test_slipstream_guards.gd, test_slipstream_snapshots.gd (see "Tests" in the session 1 design below; D1 with
  exact gaps: s values in one binade, e.g. 96 and 98, 100 and 108, keep the gap exact; lateral 0.8 against a
  racer at lateral 0.0 in the middle lane), then TD-059 + ARCH 4/5 + FLOW_SYSTEM 21 + TESTING_GUIDE 9.1/9.3 +
  KNOWN_ISSUES + DEVELOPMENT_STATUS, then `tools/dev/import`, `tools/dev/run_tests` (under 60000 ms; baseline
  58278) and `tools/dev/run_tests -- --long`, bite runs, evidence COMMANDS.md.

- AS IMPLEMENTED (supervisor checkpoint at 66 % context; for the suites, no need to re-read the scripts):
  `SlipstreamJudge.new(economy, simulation_config, race_id, proxies, hazard_field)`;
  `verdict_among(motion, sources: Array[MotionState], end_tick) -> DraftState.Verdict` (NONE 0, IN_RANGE 1,
  OTHER_ROUTE 2, OTHER_LEVEL 3, WALL 4; bounds inclusive; wall = plan-view line from the racer to the rival
  meets the open box of a solid proxy of the route at `end_tick`, height not looked at);
  `advance(tick, slot, draft, flow, verdict)`: `draft_ticks` counts in-range ticks; at `draft_ticks == D`
  (D = seconds_to_ticks(0.5): 30 / 60) record `draft`/`started` + event `draft_started` [`started`] (or record
  `draft`/`capped`, no event, if the open encounter is at its cap); from `D + 1` on `accrual += 3` per tick and
  one point per `ticks_per_second` of accrual: first point at draft tick D + 20 at 60 ticks/s (50) and D + 40
  at 120 (100), the twelfth at 270 / 540, then record `draft`/`capped` + event `draft_ended` [`capped`]; each
  point is `FlowEconomy.grant(SkillEvent.passive(key(race, slot, points_total, 9), 1))` -> record `granted`
  (`paid` or `meter_full`) and event `flow_granted` with the tags [reason, `draft`]; leaving the range resets
  `draft_ticks` and `accrual`, records `draft`/<`out_of_range`|`other_route`|`other_level`|`wall`> and, if
  the draft had started and was not capped, publishes `draft_ended` with that tag; a verdict that changes to
  2, 3 or 4 without a started draft writes one record `draft`/<reason>; while `encounter_flow > 0` every tick
  outside counts `outside_ticks`, and at R (seconds_to_ticks(2.0): 120 / 240) the encounter closes
  (`encounter_flow = 0`); `finish(...)` -> `draft_ended` [`finished`] for a started, uncapped draft and
  `DraftState.clear()` (keeps `points_total`). `RaceSimulation._judge_drafts` runs only with more than one
  racer, after the racer loop; sources = racers not finished after this tick; event magnitude = points of the
  open encounter. `RaceSimulation.snapshot_version_of(count)`: 8 with rivals, 7 solo.
  Fixture recipe: `FlowKit.open_race(rate, slots)` (open course, 5 lanes of 2.2 m, lane 2 has lateral 0.0),
  `Kit.read_state` -> set `racers[i].motion.s`, `.lateral` (with `lane_from == lane_to` the lateral stays),
  `.forward_speed = 12.0`, `.route_id`, `.height` -> `Kit.write_state` -> `Kit.step_idle`.

## SESSION 1 ENDED HERE (supervisor wrap-up at 80 % context; returned status partial)
Session 1 was reading and design only. This handover is the only file it wrote. `tools/dev/import` and
`tools/dev/run_tests` were NOT run in session 1; no acceptance criterion is met yet. Session 2 starts at
"EXACT NEXT ACTION" at the end of this file and should read only the files that the step in hand needs.

## STATE AT THE SUPERVISOR CHECKPOINT OF SESSION 1 (69 % context) - READ THIS FIRST
**No file of the repository was changed yet. No command was run (only Read/Grep/Glob).** Session 1 read the
plan, 01, docs/FLOW_SYSTEM.md (all), the handovers of 03-rail-grinding and its fix, TESTING_GUIDE head and
section 1, and these scripts in full: scripts/race/{race_simulation,racer_state,race_state,race_events,
race_course,race_setup}.gd, scripts/flow/{flow_economy,flow_component,flow_config,flow_change,skill_log,
skill_log_entry,skill_event}.gd, scripts/core/{skill_action_id,simulation_config}.gd, scripts/movement/
{motion_state,hazard_field,collision_proxy,movement_integrator}.gd. The design below is decided; implement it.

### Facts that the design uses (do not re-read the files for them)
- **Test time is the tightest constraint.** Default run on this tree (HEAD fc17aa1, 132 suites, 965 tests):
  `run_msec` 57949, 58174, 58820 (limit 60000; TESTING_GUIDE section 1 says the next task that adds suites must
  make room first). Run `tools/dev/run_tests` ONCE before the first edit and record `run_msec` (about 20k tokens
  of output). The new suites must be tiny (target under 0.5 s together) and solo races must not get slower:
  the draft pass must be skipped when the race has one racer. If the run passes 60 s: move the longest new
  check (the 60 s leader loop at 120 ticks/s) to the long run (`LONG_TESTS` constant of the suite; rule 5 of
  TESTING_GUIDE section 5) or make an existing suite cheaper with unchanged proofs; record it (KI-066).
- `RaceSimulation.state_hash()` hashes `snapshot()`, whose first value is `SNAPSHOT_VERSION` (7 now). So ANY
  byte or version change changes every hash. The acceptance says "solo races keep their hashes": see decision 1.
- `RaceSimulation.step`: per racer loop (index order = `RaceSetup.racer_slots`, which `problems()` forces to be
  in rising order), `_flow.begin(tick, slot)` clears the change list of the economy; events go to
  `_pending[type index]` lists through `_add_flow_events(pending, tick, slot, changes)` (maps
  `FlowChange.kind` -> `RaceEvents.FLOW_TYPES[kind]`, tags `cause` then `detail`); rule of the catalogue:
  inside one type the events follow the racer order. A new event type = a new `FlowChange.Kind` appended + the
  type appended to `RaceEvents.ORDER` and `FLOW_TYPES` (tests/race/test_race_events.gd pins 26 types).
- The passive path: `FlowEconomy.grant(flow, SkillEvent.passive(key, base))` -> `_grant_passive`: clips at
  `meter_max_flow`, appends the key to the ledger with `NO_GROUP`, lists a `GRANTED` change (reason `paid` or
  `meter_full`), writes a `granted` record; never touches combo, grace or groups. `_refusal` needs a valid
  `SkillActionId` key of this race and slot (`_flow.begin(tick, slot)` sets the slot), refuses `duplicate` and
  `ledger_full` (4096 keys). `SkillActionId.create(race, slot, opportunity, action).key()`; action codes in use
  1 to 8 (7 `GrindRail.ACTION_CODE`, 8 `RailTransfer.ACTION_CODE`); 9 is free for the draft.
- `MovementIntegrator._move_lateral` runs only during a lane change: a crafted state with `lateral` off its
  lane centre and `lane_from == lane_to` keeps that lateral in every tick (use it for the 0.8 m boundary).
  Racers never block each other. `speed_scales` (per racer, constant) set speeds; equal scales keep a gap
  constant to about 1e-13 m, so race tests use bounds +/- 1e-9 and the pure function the exact bounds.
- scripts/movement is NOT in the write scope. `HazardField` public API: `size()`, `id_at`, `index_of`,
  `is_gap(index)`, `bound_at(index, bound, tick)` (S_MIN 0, S_MAX 1, LATERAL_MIN 2, LATERAL_MAX 3, HEIGHT_MIN
  4, HEIGHT_MAX 5), `shift_at`; no route accessor: the list of `course.build_proxies()` has the same order
  as the field (`proxy.route_id`, `proxy.is_gap()`, `proxy.schedule`, `RaceCourse.reach_start/reach_end`).
- Registers (verify with one Grep each before writing): next free TD-059, KI-076, ARCH section 4.28,
  docs/FLOW_SYSTEM.md section 21. ARCH section 4 `gdscript` blocks must equal the public declarations of every
  class in `IMPLEMENTED` of tests/architecture/test_interface_document.gd (run that suite; it prints each
  difference). tests/data/test_flow_defaults.gd: one row per `FlowConfig` export with a cited fragment (39 rows
  now, 32 pack values); resources/flow/flow_config.tres must hold every export. Hygiene: tabs, at most 100
  columns (a tab counts 4), typed GDScript, `tools/dev/import` after a new `class_name`.
- Pins that hold races WITH rivals (to re-pin; find them by the first failing run and keep that output as
  evidence `repin_first_run.txt`): tests/race/test_race_determinism.gd (4 hashes of the four-racer race, +
  `END_TICKS`), tests/app/test_scripted_race_runs.gd (2), the benchmark stress race
  (tests/benchmark/test_bench_races.gd / test_bench_flow_corridor.gd), tests/flow/test_flow_state.gd (sizes
  451 / 512 / 1889: the 1889 of four racers changes; the refused versions), tests/race/test_route_snapshots.gd
  and test_rail_snapshots.gd (version tests; check how many racers their races have). Solo pins
  (tests/race/test_recorded_scripts.gd 28 + finishes, tests/flow/test_skilled_vs_safe.gd 8,
  test_recovery_with_flow.gd 2) must pass UNCHANGED.

### DESIGN DECIDED (record as TD-059; write docs/FLOW_SYSTEM.md section 21 from it)
1. **Bytes and version (solo hashes kept, to the bit).** The encounter state (`DraftState`, one per racer) is
   written by `RaceState.write_to` as a section AFTER the ranking, one `DraftState` per racer in racer order,
   **only when the race has more than one racer** (a race of one racer has no rival and no encounter can
   exist). `RaceSimulation.SNAPSHOT_VERSION = 8` is the version of a race with rivals; a race of one racer
   keeps writing and accepting 7 (`SOLO_SNAPSHOT_VERSION = 7`; its layout did not change, so its version did
   not). `restore` refuses every other version for each (7 for a race with rivals, 8 for a solo race, 1 to 6
   for both). Reason: the acceptance says "solo races keep their hashes" AND "the encounter state is in the
   canonical bytes, with the snapshot version raised"; the hash covers the version, so this is the only design
   in which every sentence holds. Say in the TD entry that the next layout change of every race raises one
   common version again. `RaceState.read_from` reads the section when `racer_count > 1`. Keep the object in
   `RacerState.draft` (copied by `copy_from`; presentation reads it), written by `RaceState`, not by
   `RacerState.write_to` (the 451 bytes of a racer stay).
2. **The rule** (per racer A, in a racing tick, after EVERY racer has moved; A and the rival B both not
   finished; a racer that finished in this tick counts as finished):
   - zone: `gap = B.motion.s - A.motion.s`, `draft_min_gap_m (2.0) <= gap <= draft_max_gap_m (8.0)`, and
     `abs(B.motion.lateral - A.motion.lateral) <= draft_lateral_tolerance_m (0.8)`: differences of the
     track-local coordinates of the two racers, every bound inclusive;
   - then `B.motion.route_id == A.motion.route_id`, else reason `other_route`;
   - then `abs(B.motion.height - A.motion.height) <= draft_level_tolerance_m` (plan value 1.8 m = the standing
     height of the racer volume: the two volumes overlap in height; a jump of 1.5 m keeps the draft, a racer
     that drops from a branch or flies from a launch above that is on another level), else `other_level`;
   - then no solid proxy (not a gap) of that route whose box at the END of the tick (`bound_at(i, b, racing_tick
     + 1)`) meets the straight line from A to B in plan view (s and lateral; height ignored: conservative),
     else `wall`;
   - A is in range if at least one rival passes all of them. Only racers are sources ("behind non-racers").
   - No speed or recovery condition (the plan names none); no speed change ever.
3. **State** `DraftState` (scripts/flow/draft_state.gd, RefCounted; s64 each, `verdict` u8): `draft_ticks`
   (consecutive ticks in range), `accrual` (integer, in units of 1 / ticks_per_second FLOW), `encounter_flow`
   (points of the open encounter, 0 to the cap, counted also when a full meter cut them off),
   `outside_ticks` (consecutive ticks outside, counted only while `encounter_flow > 0`), `points_total` (draft
   points decided in the race: the ordinal that makes the reward key), `verdict` (0 none, 1 in range, 2
   other_route, 3 other_level, 4 wall: what the last tick decided, so that the log writes one record per
   change and a replay writes the same records). `read_from` refuses negatives, `encounter_flow` above
   `points_total`, an unknown verdict, `outside_ticks > 0` with `encounter_flow == 0`, `draft_ticks > 0` with
   a verdict other than 1 or the reverse. `restore` also refuses `encounter_flow` above the cap, `accrual` at
   or above ticks_per_second... (anything that the rule cannot reach) and a draft state that is not idle for
   a finished racer.
4. **A tick** (D = `seconds_to_ticks(draft_delay_seconds 0.5)`, R = `seconds_to_ticks(draft_renewal_seconds
   2.0)`, cap = `draft_encounter_cap_flow 12`, rate = `draft_flow_per_second 3`, T = ticks_per_second):
   - in range: `outside_ticks = 0`; `draft_ticks += 1`; when `draft_ticks == D`: record `draft` / `started`
     and event `draft_started` (or record `draft` / `capped` if the encounter is at its cap); when
     `draft_ticks > D` and `encounter_flow < cap`: `accrual += rate`; while `accrual >= T`: `accrual -= T`,
     `encounter_flow += 1`, `points_total += 1`, grant `SkillEvent.passive(key(race, slot, points_total, 9),
     1)` through `FlowEconomy.grant` (records `granted` / `paid` or `meter_full`; the `flow_granted` event
     gets the second tag `draft`); when `encounter_flow == cap`: `accrual = 0`, record `draft` / `capped`,
     event `draft_ended` with tag `capped`. So: nothing in the first 0.5 s, the first point 1/3 s after it
     (draft tick 50 at 60 ticks/s, 100 at 120), the twelfth at 4.5 s (tick 270 / 540), then nothing.
   - not in range: if the streak had started and was not capped (`draft_ticks >= D and encounter_flow < cap`):
     record `draft` / `ended` and event `draft_ended` with the tag of the new verdict (`out_of_range`,
     `wall`, `other_route`, `other_level`); `draft_ticks = 0`, `accrual = 0`; if `encounter_flow > 0`:
     `outside_ticks += 1` and at R: `encounter_flow = 0`, `outside_ticks = 0` (a new encounter may begin).
     A verdict that changes to 2, 3 or 4 writes one record `draft` / that reason.
   - the finish: `draft_ended` / `finished` if a started streak ran; the state is cleared except
     `points_total`.
   - a full meter: the grant pays 0 (`meter_full`), the point still counts in the encounter (as the group
     credit of TD-044): "nothing at a full meter", and it cannot be recovered later.
5. **Code layout.** `scripts/flow/draft_state.gd` (`DraftState`); `scripts/flow/slipstream_judge.gd`
   (`SlipstreamJudge`: built at set-up from `FlowConfig`, `SimulationConfig`, the economy, the race id, the
   proxies and the `HazardField`; a static pure function for the zone test with the exact bounds, e.g.
   `static func in_zone(gap, offset, min_gap, max_gap, tolerance) -> bool`; `decide(...)` per racer;
   `changes()` like the other judges; the wall test over solid proxies sorted by reach, asked only for a pair
   that passed the zone, route and level tests). `RaceSimulation.step`: after the racer loop and before the
   ranking, `if _state.racers.size() > 1:` one pass over the racers in racer order: `_flow.begin(tick,
   slot)`, the judge, then its changes into `_pending`; the `flow_granted` list is shared with the grants of
   the loop, so insert each draft grant event behind the last event of a racer that is not later in the racer
   order (keep the rule "inside one type the events follow the racer slot"). `FlowChange.Kind` +
   `DRAFT_STARTED`, `DRAFT_ENDED`; `RaceEvents` + `draft_started`, `draft_ended` (28 types; doc lines).
   `FlowConfig`: pack values `draft_min_gap_m 2.0`, `draft_max_gap_m 8.0`, `draft_lateral_tolerance_m 0.8`,
   `draft_flow_per_second 3` (int), `draft_delay_seconds 0.5`, `draft_encounter_cap_flow 12`,
   `draft_renewal_seconds 2.0` (cite 01 "Slipstream / overtaking": "within an initial 2–8 m forward gap and
   lateral tolerance of roughly 0.8 m earns 3 FLOW/s after 0.5 s continuous draft", "Cap draft accrual to 12
   FLOW per continuous encounter", "(e.g. 2 s outside eligible range)") and the plan value
   `draft_level_tolerance_m 1.8` (TD-059); `problems()` for each; resources/flow/flow_config.tres; rows in
   tests/data/test_flow_defaults.gd. `SkillLog`: `OUTCOME_DRAFT = &"draft"` and the reasons `started`,
   `ended`, `capped`, `out_of_range`, `other_route`, `other_level`, `wall` (`finished` exists).
6. **Tests** (tiny; fixture: `Kit.load_open_course` as tests/race/rail_kit.gd and route_kit.gd use it; place
   racers by a crafted state through a restore; read tests/race/route_kit.gd and tests/flow/flow_kit.gd for
   the helpers before writing a kit `tests/flow/draft_kit.gd`): tests/flow/test_slipstream_rules.gd (pure zone
   function at the exact bounds 2, 8 and 0.8 and 1e-9 outside; D1 at both rates: no FLOW in draft ticks 1 to
   D, points at D + k x T / 3, exactly 12, gaps 2 +/- 1e-9 and 8 +/- 1e-9, lateral 0.8 +/- 1e-9; D4: combo
   and grace equal to a twin without a rival in every tick, full meter gets 0, speed equal to the twin; D5:
   every permutation of roles over the slots gives each role the same FLOW), tests/flow/
   test_slipstream_guards.gd (D2: R - 1 ticks outside pays nothing more, R ticks pays again; a leader-swapping
   loop over 60 s: swap by a restore that exchanges the positions, period under 2 s -> 12 per racer in all,
   period of 2 s or more -> at most 12 per encounter; D3: other route and other level at overlapping
   track-local positions, a solid proxy between two slow racers (`speed_scales` 0.1) against a control with
   the proxy in the next lane, a racer 2 to 8 m behind a hazard without a rival in range; each with its
   reason in the log), tests/flow/test_slipstream_snapshots.gd (bytes of `DraftState`, refusals, version 7
   refused for a race with rivals and 8 for a solo race, a solo snapshot equal in size and version to
   before, D6: a restore inside an encounter and a replay give equal bytes in every tick and the same FLOW).
7. **Documents**: TD-059; docs/FLOW_SYSTEM.md (head note, sections 0, 1, 2, 8, 9, 10, 12, 13 and the new
   section 21); ARCH sections 4 (changed blocks + 4.28 with `DraftState` and `SlipstreamJudge`, both appended
   to `IMPLEMENTED`) and 5; docs/TESTING_GUIDE.md (suites in 9.1, the re-pin table in 9.3, the time note of
   section 1); docs/KNOWN_ISSUES.md (KI-066 run times; a new KI-076 for what is unverified: the feel of the
   draft KI-007, no draft indicator or cue until tasks 9 and 10, a racer in a recovery drafts like any other);
   docs/DEVELOPMENT_STATUS.md (one row at the end of "## Phase 03 task log"); evidence COMMANDS.md.

## EXACT NEXT ACTION
1. `tools/dev/run_tests` on the unchanged tree: record `run_msec` (before) in evidence COMMANDS.md.
2. Write `DraftState`, the `FlowConfig` values (+ .tres + data rows), `SkillLog` constants, `FlowChange` and
   `RaceEvents` types, `SlipstreamJudge`, the `RaceState` section, `RacerState.draft`, the two versions and
   the pass in `RaceSimulation`; `tools/dev/import`; update this file.
3. First full run: only pins of races with rivals, the event count (26 -> 28), the data rows, the size 1889
   and the ARCH document test may fail; solo pins must hold. Keep the output as `repin_first_run.txt`; re-pin.
4. Kit and the three suites; bite runs (mark `MUTATION`, revert, Grep that none is left); documents; final
   `tools/dev/import`, `tools/dev/run_tests` (under 60000 ms) and `tools/dev/run_tests -- --long`.
