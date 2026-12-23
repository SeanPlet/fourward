# Handover: 01-sim-core-movement (simulation core types and free movement)

_Session 1, 2026-12-23, repository HEAD `b71c817` on `dev/fourward-autonomy`. Written at the supervisor's
71 % context message._

## SESSION 6 END STATE (status complete; READ THIS FIRST)

**CHECKPOINT at the supervisor's 65 % context message (session 6).** Exact state: every edit of this session
is on disk and verified; no edit is half done; no mutation is left in `scripts/` (the last movement filter run
and the final full run were made after both were put back, and the pinned free-run hashes hold). The structured
output of session 6 was already returned with status `complete` before this message; nothing was edited after
the final verification except `COMMANDS.md` (section "Session 6") and this handover.
**EXACT NEXT ACTION:** none inside this task. If a session is started all the same: `tools/dev/import`, then
`tools/dev/run_tests` (expect exit 0 and `TESTS_SUMMARY suites=37 tests=335 failed=0`, about 6.2 s), then
`git status --short` (expect the three supervisor ledgers, the five documents under `docs/`, this handover,
the evidence folder and the seven new folders only), then return the structured output with status `complete`.
Read nothing else unless a run fails or a review names a finding.

**The task is complete. Nothing is known to be open.** Final verification of session 6, after the last edit of
a test and of every document under `docs/`: `tools/dev/import` exit 0 without an error line;
`tools/dev/run_tests` **exit 0, `TESTS_SUMMARY suites=37 tests=335 failed=0`**, `TESTS_DURATION run_msec=6247`,
`engine_warnings=0`. `git status --short`: the three supervisor ledgers, the five documents and the new folders
only. `git diff --numstat`: ARCHITECTURE 569/63, DEVELOPMENT_STATUS 14/0, KNOWN_ISSUES 19/9, TECHNICAL_PLAN
212/3 (not edited in session 6), TESTING_GUIDE 109/3. `COMMANDS.md` has "Session 6" (6.1 to 6.8, real outputs).

**If a later session is started all the same** (for example after a review): run `tools/dev/import` and
`tools/dev/run_tests`, expect the summary above, and act only on what the review or the run names. Rules that
a change must keep: no literal tick count in a movement suite (`docs/TESTING_GUIDE.md` section 9.2 rule 2:
durations from `fx.ticks(seconds)`, waits from `fx.moment()`); the pins of `test_free_run.gd` change only by
the steps of section 9.3; `docs/TECHNICAL_PLAN.md` gains text only.

Not verified (said in the output): feel and responsiveness (nothing is drawn); cost of step, bytes and hash;
other machines, engine versions, exported builds; sessions 2 and 3 have no stored log; no independent review
yet.

### Log of session 6

- **Start of session 6 (verified, real runs):** `git status --short`: the three supervisor ledgers, the five
  documents and the new folders only. `tools/dev/import`: exit 0, no error line. `tools/dev/run_tests`:
  **exit 0, `TESTS_SUMMARY suites=37 tests=335 failed=0`**, `TESTS_DURATION run_msec=5710`,
  `engine_warnings=0`. Nothing was edited before these runs.
- **Spot check of session 6 (done):** the fourteen scripts and the suites of jump, lane change, speed, press
  rules, slide, free run and the simulation defaults were read against the acceptance criteria. No defect of
  the code. **One inconsistency found and repaired:** rule 2 of `docs/TESTING_GUIDE.md` section 9.2 says "no
  tick count in a suite ... never a literal 10", but seven movement suites held small literal tick counts
  (`fx.run(10)` in `test_speed.gd`, `press_tick = 3`, `fx.run(2)`, `index == 2`, `+ 5`, `edge_tick - 3`), and
  five tests ran at 60 ticks per second only (`Fixture.new(60)`, `run_once(60, ...)`).
- **Changed in session 6 (tests only; no script under `scripts/` changed; the pins are untouched):**
  - `tests/movement/movement_fixture.gd`: `const MOMENT_SECONDS: float = 0.05` and `func moment() -> int`
    (a short wait without a tunable behind it, in whole ticks of the rate: 3 at 60, 6 at 120).
  - `test_speed.gd`, `test_lane_change.gd`, `test_press_semantics.gd` (also `fixture_in_mode`),
    `test_jump.gd`, `test_slide.gd`, `test_ground_profile.gd`, `test_movement_config.gd`: every wait and
    margin is `moment()` or a multiple of a derived count. What stays literal: the tick itself and its
    neighbours beside a derived tick (`buffer_ticks + 1`, `change_ticks - 1`) and presses in consecutive ticks.
    `test_a_coyote_jump_carries_the_racer_over_a_gap` now presses in the last tick of coyote time.
  - `test_movement_params.gd` (four tests) and `test_free_run.gd::test_another_script_gives_another_hash`
    loop over `Fixture.RATES`.
  - `tools/dev/run_tests -- --filter=tests/movement` after these edits: **exit 0,
    `TESTS_SUMMARY suites=10 tests=89 failed=0`**, `run_msec=4274`.
  - `test_lane_change.gd::test_a_third_press_is_dropped` takes its three presses from a list (ticks that
    follow each other) instead of tick numbers.
- **Two checks that the edited tests bite (both reverted; outputs in `COMMANDS.md` 6.4):** (1) integrator
  `_leave_ground` with `coyote_ticks - 1`: exit 1, `suites=10 tests=89 failed=3` (three tests of
  `test_jump.gd`, the edited coyote jump over the gap among them); (2) step (B) with `if left or right:`:
  exit 1, `suites=10 tests=89 failed=3` (the opposite-presses test and the two pinned free runs). After the
  revert the movement filter is green (`suites=10 tests=89 failed=0`, `run_msec=4177`) and a search shows the
  two original lines. `scripts/` is untracked, so `git diff` cannot show a forgotten mutation: the pinned
  hashes of the free run do.
- **Documents of session 6:** `docs/TESTING_GUIDE.md` (rule 2 of 9.2: `moment()` and which numbers a suite
  may still write; rule 6: the two checks above; helper cell of 9.1; duration under the table of section 1:
  `run_msec=6253`); `docs/DEVELOPMENT_STATUS.md` row of this task (6.3 s, `run_msec=6253`; six checks that
  the suites bite; sessions 4, 5 and 6).
- **Runs after the edits:** `tools/dev/import` exit 0, `tools/dev/run_tests` exit 0 `suites=37 tests=335
  failed=0` `run_msec=6253` (cited by the two documents); then, after the last document edit, the final
  verification named at the top of this block (`run_msec=6247`).

## SESSION 5 END STATE (status partial at the supervisor's 76 % message; superseded by the block above)

**Every step of the checkpoint list below is done.** Nothing is known to be open in this task. The session
returned `partial` only because the supervisor asked for it at 76 % context, after the final verification
below had passed and the evidence and this handover were written.

**EXACT NEXT ACTION for a fresh session (four tool calls, read nothing else):** `tools/dev/import`; then
`tools/dev/run_tests` (expect exit 0 and `TESTS_SUMMARY suites=37 tests=335 failed=0`); then
`git status --short` (expect the three supervisor ledgers, the five documents and the new folders only);
then return the structured output with status `complete`. Only if the run is not green: fix what it names,
add the output to `COMMANDS.md` as "Session 6", and update this block.

- **Final verification of session 5, after the last edit of a script and of every document under `docs/`:**
  `tools/dev/import` exit 0 without an error line; `tools/dev/run_tests` **exit 0,
  `TESTS_SUMMARY suites=37 tests=335 failed=0`**, `TESTS_DURATION run_msec=5716`, `engine_warnings=0`.
  By area: architecture 3 suites / 23 tests, benchmark 6 / 72, boot 2 / 21, core 8 / 67, data 2 / 14,
  harness 3 / 34, hygiene 1 / 7, movement 10 / 89, project 2 / 8. New by this task: 23 suites, 193 tests.
- **Done after the checkpoint:** movement filter green (`suites=10 tests=89 failed=0`, 3.8 s); mutation check
  of the new suite (`is_nan` in place of `not is_finite` in `MovementConfig.problems()`: exit 1,
  `suites=1 tests=9 failed=1`, 33 failure lines; reverted, green again); counts updated in
  `docs/TESTING_GUIDE.md` (note under the table of section 1, table of 9.1, rule 6 of 9.2) and in the row of
  `docs/DEVELOPMENT_STATUS.md` (37 suites, 335 tests, 23 and 193 new, movement 10 and 89, four mutation
  checks, 212 added lines of the technical plan); one sentence on `problems()` in the consequences of TD-028;
  the outcome of KI-034 says exactly which lines were rewritten; `COMMANDS.md` has "Session 5" (5.1 to 5.8,
  real outputs).
- `git diff --numstat` at the end: ARCHITECTURE 569/63, DEVELOPMENT_STATUS 14/0, KNOWN_ISSUES 19/9,
  TECHNICAL_PLAN 212/3 (the three removed lines: the row A-021, which returned with its note, and the two
  corrected summary rows), TESTING_GUIDE 102/3. `git status --short`: the three supervisor ledgers, the five
  documents and the new folders only.
- **If a later session is started all the same:** run `tools/dev/import` and `tools/dev/run_tests`, expect the
  summary above, and return `complete`. Do not re-pin, re-review or rewrite anything.
- Not verified (said in the output): feel and responsiveness (nothing is drawn); cost of step, bytes and
  hash; other machines, engine versions, exported builds; sessions 2 and 3 have no stored log; no independent
  review yet.

## SESSION 5 CHECKPOINT (written at the supervisor's 65 % message; superseded by the block above)

- **Start of session 5 (verified):** `tools/dev/import` exit 0, no error line; `tools/dev/run_tests` exit 0,
  `TESTS_SUMMARY suites=35 tests=321 failed=0`, `TESTS_DURATION run_msec=5678`, `engine_warnings=0`.
  `git status --short`: the three supervisor ledgers, the five documents and the new folders only.
  `git diff --numstat`: ARCHITECTURE 569/63, DEVELOPMENT_STATUS 14/0, KNOWN_ISSUES 19/9, TECHNICAL_PLAN 208/3,
  TESTING_GUIDE 102/3.
- **Audit of session 5 (done, do not repeat):** the fourteen scripts, the suites of `tests/movement`,
  `tests/data`, `tests/architecture`, the diff of the technical plan, the known issues, the status row, the
  architecture (head, 1.1, 1.2, 2.x, 3.3, 4 intro, 4.10 to 4.13, 5) and section 9 of the testing guide were
  read against the acceptance criteria. No defect of the tick order, the windows, the hash or the documents.
  **One gap found:** `MovementConfig.problems()` (17 rejecting branches), the base class `GroundProfile` and
  `MovementIntegrator.get_params()` had no direct behaviour test, and `problems()` let a value pass that is
  not a finite number.
- **Written in session 5 to close it (the import after them is exit 0; THE TESTS HAVE NOT RUN YET):**
  - `scripts/movement/movement_config.gd`: `problems()` first reports every `float` tunable that is not a
    finite number (`"<name> must be a finite number"`) and then returns those alone; the range checks are
    unchanged. No signature changed (ARCH 4.12 block stays true); the pinned hashes cannot change.
  - New `tests/movement/test_movement_config.gd` (9 tests: resource and data file, starting values, the table
    `REJECTED` names every tunable, each value outside its range, contradicting values, values that are not
    finite, several problems, edge values accepted and run at both rates, a changed copy leaves the data of
    the files alone).
  - New `tests/movement/test_ground_profile.gd` (4 tests) with the helper `tests/movement/recording_ground.gd`
    (a ground that keeps every question): the base profile is unbroken, a racer on it never leaves the
    ground, the edges of the stub `gap_ground.gd`, the integrator asks once per tick with the position after
    the move.
  - One new test in `tests/movement/test_movement_params.gd`:
    `test_the_integrator_gives_back_the_values_it_was_built_with`.
  - Expected after them: `tests/movement` 10 suites and 89 tests (was 8 and 75); the full run 37 suites and
    335 tests (was 35 and 321); new by this task 23 suites and 193 tests (was 21 and 179).
- **EXACT NEXT ACTION (in this order):**
  1. `tools/dev/run_tests -- --filter=tests/movement`. Fix what fails (a test that contradicts the code's
     documented behaviour is fixed in the test; the hygiene limit is 100 columns, a tab counts 4).
  2. Counts in the documents, with the real numbers of the final run: `docs/TESTING_GUIDE.md` lines 37 and 39
     (summary line; movement filter "8 suites, 75 tests") and line 330 (table of 9.1: `tests/movement` "8, 75";
     add the helper `recording_ground.gd` to its last cell); `docs/DEVELOPMENT_STATUS.md` line 216 ("35 suites
     and 321 tests") and the row of line 221 ("21 suites and 179 tests", "`tests/movement` (8, 75; ...",
     "`TESTS_SUMMARY suites=35 tests=321 failed=0`", "5.5 s (`TESTS_DURATION run_msec=5528`)").
  3. Two small wording edits: in TD-028 (consequences) one sentence that `MovementConfig.problems()` rejects
     values that cannot run a race, a value that is not a finite number included, and names the suite
     `tests/movement/test_movement_config.gd`; in `docs/KNOWN_ISSUES.md` row KI-034 the sentence "These are
     the only two changed lines of the file apart from additions" should say that the row A-021 also gained
     its note "Superseded by A-046" at its end (added text inside an existing line).
  4. `tools/dev/import`, then `tools/dev/run_tests` (full): must be exit 0.
  5. `COMMANDS.md`: append "## Session 5" with the real outputs (start import and run; the numstat above; the
     audit and the gap; the movement filter run; the final import and run; `git status --short`).
  6. This handover; then the structured output with status `complete` if step 4 is green.
- Not verified (say so in the output): feel and responsiveness (nothing is drawn); cost of step, bytes and
  hash; other machines, engine versions, exported builds; sessions 2 and 3 have no stored log.

## SESSION 4 END STATE (superseded by the block above where they differ)

**Every step of the list is done on disk.** The session returned `partial` only because the supervisor asked
for it at 75 % context, not because work is known to be missing.

- Final verification of session 4, after the last edit of a script and of the documents that a suite reads:
  `tools/dev/import` exit 0 without an error line; `tools/dev/run_tests` **exit 0,
  `TESTS_SUMMARY suites=35 tests=321 failed=0`**, `TESTS_DURATION run_msec=5632`, `engine_warnings=0`.
- Written in session 4 after the checkpoint below: `docs/TESTING_GUIDE.md` (head note, note under the table
  of section 1, area list of section 3, new section 9 with 9.1 to 9.5); `docs/DEVELOPMENT_STATUS.md`
  (`## Phase 01 task log` with this task's row, in front of `## Where to look`); `docs/KNOWN_ISSUES.md` head
  note reworded; two rows added to `docs/ARCHITECTURE.md` section 4.10 (range checks on a restored
  `MotionState`: Phase 05; a racer below the surface: task `01-collision-recovery`); one sentence in A-047;
  `COMMANDS.md` sections "Sessions 2 and 3" (quoted from this handover, said so there) and "Session 4"
  (4.1 to 4.8, real outputs, the three mutation checks included) and "Not verified by this task".
- **EXACT NEXT ACTION for a fresh session (a closing pass, about ten tool calls):**
  1. `tools/dev/import`, then `tools/dev/run_tests`: expect exit 0 and `suites=35 tests=321 failed=0`.
  2. `git status --short` (expect the three supervisor ledgers, the five documents `docs/ARCHITECTURE.md`,
     `DEVELOPMENT_STATUS.md`, `KNOWN_ISSUES.md`, `TECHNICAL_PLAN.md`, `TESTING_GUIDE.md`, and the new folders
     only) and `git diff --numstat -- docs/TECHNICAL_PLAN.md` (expect 3 removed lines: the A-021 row and the
     two summary rows; about 208 to 210 added).
  3. Optional, only if context allows: read `docs/TESTING_GUIDE.md` section 9 and the new row of
     `docs/DEVELOPMENT_STATUS.md` once for wording; `COMMANDS.md` section 4.7 says that its numstat was
     taken before the last small edits: replace its block with the output of step 2 if they differ, and
     add `docs/DEVELOPMENT_STATUS.md` to the list of 4.6.
  4. Return the structured output with status `complete` if step 1 is green. Do not redo the mutation
     checks, the review of the scripts or any document: they are done.
- Not verified (say so in the output): feel and responsiveness (nothing is drawn); cost of step, bytes and
  hash; other machines, engine versions, exported builds; sessions 2 and 3 have no stored log.

## SESSION 4 LOG (superseded by the block above where they differ)

- Start of session 4: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 1,
  `TESTS_SUMMARY suites=35 tests=318 failed=1` (5.5 s): the only failure was the hygiene suite on
  `tests/architecture/test_architecture_scan.gd:51` (101 columns). **Fixed** (line wrapped), not yet re-run.
- Done in session 4 (steps 1 and 2 of the session 3 list): `docs/ARCHITECTURE.md` section 5 (opening
  paragraph; states of the five rows, with task id and evidence path); `docs/KNOWN_ISSUES.md` (second head
  note, counts line 20 OPEN and 7 resolved, section D sentence, rows KI-032 to KI-034 moved to the end of
  section E, the "Owning phase" cells of KI-036 and KI-037 name their Phase 01 task).
- Review pass of the fourteen scripts done (no defect of the tick order or of the hash found). Two robustness
  changes with tests, both green:
  - `MovementIntegrator._move_forward`: a multiplier that is negative **or not a number** counts as zero
    (explicit comparison instead of `maxf`); new test
    `tests/movement/test_speed.gd::test_a_multiplier_that_is_not_a_number_counts_as_zero`. The free-run pins
    are unchanged. `tools/dev/run_tests -- --filter=tests/movement`: `suites=8 tests=75 failed=0` (3.6 s).
  - `CanonicalReader`: new public `static func is_canonical_text(bytes) -> bool` (well-formed UTF-8, no NUL
    byte, no byte order mark at the start); `read_string` fails on any other bytes, and has a last guard
    (the text must write back to the same bytes). Two new tests in `tests/core/test_canonical_bytes.gd`
    (12 tests now). Documented in ARCH 4.11 (block of `CanonicalReader`), TD-029 item 1 and A-047.
    `tools/dev/run_tests -- --filter=tests/core`: `suites=8 tests=67 failed=0` before the function became
    public; the single suite is green after (`suites=1 tests=12 failed=0`).
- Mutation proofs of session 4 (all reverted; outputs to be written into `COMMANDS.md`):
  (1) `read_string` without the text check: the suite still passed (the last guard catches every case) but
  the engine printed 44 lines "Unicode parsing error ..."; that is why the check is a public function with
  its own assertions. (2) `is_canonical_text` with lead bytes from `0xC0`: exit 1,
  `suites=1 tests=12 failed=1`, two failure lines (long forms of U+002F and U+007F). (3) integrator
  `jump_buffer_ticks + 2`: exit 1, `suites=8 tests=75 failed=5` (free run pins at 60 and 120, `test_jump`,
  two tests of `test_press_semantics`).
- **CHECKPOINT at 66 % context (supervisor message, session 4).** Since the entries above: ARCH 4.12 (block
  of `MovementIntegrator`, row D of the tick table) and TD-028 item 8 have the sentence on the multiplier;
  the script comment of `step` too. All three mutations are reverted; the movement filter was green after
  the revert (`suites=8 tests=75 failed=0`). **Not yet run since the last edits:** the full run and the
  import (the reader gained the public `is_canonical_text`, so `test_interface_document.gd` must be
  re-checked; ARCH 4.11 already holds the declaration).
- **After the checkpoint:** `tools/dev/import` exit 0 (no error line); `tools/dev/run_tests` **exit 0,
  `TESTS_SUMMARY suites=35 tests=321 failed=0`**, `TESTS_DURATION run_msec=5528`, `engine_warnings=0`.
  By area: architecture 3 suites / 23 tests, benchmark 6 / 72, boot 2 / 21, core 8 / 67, data 2 / 14,
  harness 3 / 34, hygiene 1 / 7, movement 8 / 75, project 2 / 8. New by this task: 21 suites, 179 tests.
  The code is final; only documents and evidence remain (steps 1, 3, 4, 5 below; in step 2 only the three
  git commands and one last import and run after the last document edit).
- **EXACT NEXT ACTION (in this order; read nothing that a step does not need):**
  1. `docs/TESTING_GUIDE.md`: (a) head note: updated by this task; (b) under the table of section 1 one
     sentence with the counts of the final run of this task; (c) section 3 item 1: the areas are now
     `architecture`, `benchmark`, `boot`, `core`, `data`, `harness`, `hygiene`, `movement`, `project`;
     (d) new `## 9. Suites of the simulation layer (from Phase 01)`: the four areas with their helpers
     (`tests/core/script_fields.gd`; `tests/movement/movement_fixture.gd` with `RATES` 60 and 120 and
     `ticks(seconds)`, `gap_ground.gd`; `tests/data/default_table.gd` with the row keys property, value,
     file, clause, fragment, group; `tests/architecture/architecture_scan.gd`, `interface_blocks.gd`,
     `fixtures/` behind one `.gdignore`); the rule "every tick count from `seconds_to_ticks`, every test
     at both rates"; pinned values and re-pinning (`PINNED` in `tests/movement/test_free_run.gd`: only
     the task that changes the movement rules, a tunable, the byte layout or the script on purpose, with
     the reason in its evidence, values from the failing check; golden values of
     `tests/core/test_random_streams.gd` only with a new assumption entry, A-046; published vectors of
     `test_sim_hash.gd` never); architecture suite (constant `LAYERS` of `test_layer_rules.gd` must equal
     ARCH 1.2 and 2.1; allow-list `SIMULATION_ENGINE_CLASSES` of `architecture_scan.gd`; constant
     `IMPLEMENTED` of `test_interface_document.gd`). Then change the comment of `test_free_run.gd` line 9
     from "section 3" to "section 9".
  2. `tools/dev/import`, `tools/dev/run_tests` (must be exit 0; fix what fails), then
     `git status --short`, `git diff --stat`, `git diff --numstat -- docs/TECHNICAL_PLAN.md`.
  3. `docs/DEVELOPMENT_STATUS.md`: `## Phase 01 task log` in front of `## Where to look` (columns: Task id,
     Date, What now exists, Exact verification commands, Result, Evidence path, Unverified items), one row
     for this task with the real counts of step 2, and a first paragraph saying that the head of the file
     still describes the Phase 00 gate until task `01-status-docs` rewrites it (KI-032 to KI-034 are
     resolved since; counts 20 OPEN, 7 resolved).
  4. `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`: append "Session 2" and "Session 3"
     (quoted from this handover, said so plainly) and "Session 4" (real outputs: start import exit 0;
     start run `suites=35 tests=318 failed=1`, the hygiene line; core filter `suites=8 tests=67 failed=0`;
     the three mutation runs above; movement filter `suites=8 tests=75 failed=0`; final import and run;
     `git status --short`; `git diff --stat`; numstat of the technical plan with its three removed lines:
     the A-021 row, the section 4 row "Project preservation", the section 6 row "Export templates").
  5. `docs/KNOWN_ISSUES.md` head note (second italic paragraph): check its last sentence once more; then
     this handover; then the structured output (complete only if step 2 is green and steps 1, 3, 4 done).

## SESSION 3 END STATE (status partial at the supervisor's 76 % message)

**Done and verified in session 3 (do not redo):**
- All suites of the task exist. Last filter runs of session 3: `tools/dev/run_tests -- --filter=tests/architecture`
  gives `TESTS_SUMMARY suites=3 tests=23 failed=0` (1.3 s); `-- --filter=tests/data` gives
  `TESTS_SUMMARY suites=2 tests=14 failed=0` (1.1 s). `tests/core` (65 tests) and `tests/movement` (74 tests)
  passed in the full run at the start of the session; since then only four over-long lines in
  `tests/core/test_sim_hash.gd`, `tests/movement/test_press_semantics.gd` and `tests/movement/test_slide.gd`
  were wrapped. **No full run and no import since the new files were written:** the hygiene suite has not yet
  seen the new files of `tests/architecture` (line length 100, tabs).
- `docs/TECHNICAL_PLAN.md` is **complete**: A-021 note, A-046, A-047, note under TD-018, TD-028, TD-029, TD-030
  (after TD-027), the two corrected summary rows (section 4 "Project preservation", section 6 "Export
  templates ..."). Nothing else to add there.
- `docs/ARCHITECTURE.md` is done **except section 5**: status line, section 0 (state word **built, gate
  pending**), 1.1 state column, 1.2 row `scripts/boot`, intros of 2.2 and 2.3, 3.3, section 4 (intro; blocks
  of the 14 existing classes marked "Implemented by task"; note under `RacerState`; 4.10; new 4.11, 4.12,
  4.13). `test_interface_document.gd` passes, so the 14 blocks equal the scripts.

**EXACT NEXT ACTION (in this order; small steps; read only what a step needs):**
1. `docs/ARCHITECTURE.md` section 5 (Grep `^## 5\. ` and `^\| Test harness`). Replace the paragraph "State on
   2026-12-22: **every module is not implemented.** Phase 00 itself builds only ... not started" by the state
   of 2026-12-23, and change the last cell of five rows: Test harness and Boot scene to **implemented** (task
   `00-executable-baseline`, `development/autonomy/evidence/00-executable-baseline/`; the Phase 00 gate is
   accepted, commit `a731e76`); Benchmark harness to **partly implemented** (task `00-benchmark-harness`,
   `development/autonomy/evidence/00-benchmark-harness/`; Phase 00 passed, later phases add scenes); Core
   types to **built, gate pending** (task `01-sim-core-movement`,
   `development/autonomy/evidence/01-sim-core-movement/`); Movement and collision to **built, gate pending**
   for the free movement only (same task and path; collision and recoveries: task `01-collision-recovery`,
   not implemented). Do not touch the tables of 1.2 and 2.1 (parsed by `test_layer_rules.gd`).
2. `docs/KNOWN_ISSUES.md`: move the rows KI-032, KI-033, KI-034 from section D to section E (columns of E:
   ID, Issue, What it was, Outcome and evidence, What remains) as resolved on 2026-12-23 by this task; counts
   line becomes "6 BLOCKED, 8 UNVERIFIED, 20 OPEN, 7 resolved: 41 entries"; add this task to the head note;
   the sentence of section D "For KI-032 to KI-037 ..." becomes "KI-035 to KI-037".
3. `docs/DEVELOPMENT_STATUS.md`: add `## Phase 01 task log` in front of `## Where to look` (columns as the
   Phase 00 log: Task id, Date, What now exists, Exact verification commands, Result, Evidence path,
   Unverified items) with this task's row, and a note that the head of the file still describes the Phase 00
   gate until task `01-status-docs` rewrites it. Grep the mentions of KI-032 to KI-034 there; do not rewrite
   the Phase 00 text.
4. `docs/TESTING_GUIDE.md`: the new areas (`architecture`, `core`, `data`, `movement`), how to re-pin a hash
   (free run: `PINNED` in `tests/movement/test_free_run.gd`; golden values of the generator only with a new
   assumption entry), the layer table and allow-list of the architecture suite, the interface-document check.
5. Mutation proof: in `scripts/movement/movement_integrator.gd` change `_params.jump_buffer_ticks + 1` to
   `+ 2`, run `tools/dev/run_tests -- --filter=tests/movement`, see failures, revert, run again (green).
6. `tools/dev/import`, `tools/dev/run_tests` (fix what the hygiene suite finds in the new test files),
   `git status --short`, `git diff --stat`, `git diff -- docs/TECHNICAL_PLAN.md`.
7. `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`: append "Session 2" (from this handover:
   core filter `suites=8 tests=65 failed=0`; movement filter first `suites=8 tests=74 failed=3`, green after
   the pins) and "Session 3" (start: import exit 0 with 27 classes, full run exit 1
   `suites=32 tests=295 failed=4` with the four causes listed below; architecture filter
   `suites=2 tests=17 failed=0`, later `suites=3 tests=23 failed=0`; data filter `suites=2 tests=14
   failed=0`; then the real outputs of steps 5 and 6). State plainly that session 2's outputs are quoted from
   the handover, not from a stored log.
8. Update this handover; return the structured output (complete only if step 6 is green and every document
   is done).

## SESSION 3 STATE (start of session 3 and its log; superseded by the block above where they differ)

Verified at the start of session 3 (`tools/dev/import` exit 0, 27 classes; `tools/dev/run_tests` exit 1,
`TESTS_SUMMARY suites=32 tests=295 failed=4`, run 5.3 s):
- `tests/core` (8 suites, 65 tests) and `tests/movement` (8 suites, 74 tests, the free run pins included)
  pass in a fresh process. Steps 1 and 2 of the session 2 list are done on disk (the pins are in
  `test_free_run.gd`; `tests/data/default_table.gd`, `test_movement_defaults.gd`, `test_simulation_defaults.gd`
  exist).
- The 4 failures: (a) `tests/data/default_table.gd` `coverage_problems`: `"".contains("")` is false in the
  engine, so a row with group `""` never matches (2 tests of `test_simulation_defaults.gd`); (b)
  `test_movement_defaults.gd` cites table rows of TD-028 that `docs/TECHNICAL_PLAN.md` does not hold yet
  (fragments such as ``| `jump_air_seconds` | 0.6 s |``: write TD-028 with exactly these rows); (c) hygiene:
  4 lines over 100 columns (`tests/core/test_sim_hash.gd:148`, `tests/movement/test_press_semantics.gd:103`,
  `tests/movement/test_slide.gd:99` and `:175`).
- Session 3 order: fix (a) and (c); `tests/architecture`; documents (TD-028 first, it repairs (b)); evidence.
  Progress of session 3 is logged at the end of this block as it happens.

### Session 3 log (newest last)

- (start) state verified as above; nothing changed yet.
- Fixed (a): `default_table.gd` has `group_matches` (a row group `""` means "in no export group"). Fixed
  (c): the 4 long lines are wrapped (no logic change).
- **Architecture suite written and green:** `tests/architecture/architecture_scan.gd` (helper: `split_source`,
  `identifiers`, `simulation_findings` R1+R2, `network_findings` R5, `unlisted_folders`, `folder_table_layers`
  for ARCH 1.2, `layer_table_layers` for ARCH 2.1, `autoload_names`), `test_architecture_scan.gd` (11 tests on
  the fixture trees `fixtures/{clean,r2_engine_use,r1_other_layers,r5_network,unlisted_folder}`, one
  `.gdignore` in `fixtures/`), `test_layer_rules.gd` (6 tests on the project; layer table constant `LAYERS`
  must equal ARCH 1.2 and 2.1). `tools/dev/run_tests -- --filter=tests/architecture`:
  `TESTS_SUMMARY suites=2 tests=17 failed=0` (1.2 s). R2 is an allow-list (`RefCounted`, `Resource`,
  `RandomNumberGenerator`) plus the names of the rule, `get_tree`, `shuffle`, `pick_random`, the global random
  functions unless after a dot, `$`, autoload names, and `RandomNumberGenerator.new` outside
  `scripts/core/random_streams.gd`. Record this in ARCH 3.3 and TD-030.
- **CHECKPOINT at 66 % context (supervisor message).** Since the entry above:
  - Written, **not yet run**: `tests/architecture/interface_blocks.gd` (helper: `gdscript_blocks`,
    `declared_class`, `declarations`, `normalised`, `differences`) and `test_interface_document.gd` (6 tests).
    It compares each `gdscript` block of ARCH section 4 whose class exists with its script: every declaration
    of the block must be in the script, every public declaration of the script and `_init` must be in the
    block (text equality after joining lines and dropping the final colon). A block of an existing class must
    contain "Implemented by task" and must not contain "Proposed, implemented from" or "Proposed; implemented
    in"; a block of a class that does not exist must contain "Proposed". Constant `IMPLEMENTED` lists the 14
    classes. **It fails until ARCH section 4 is rewritten** (expected).
  - `docs/TECHNICAL_PLAN.md` **done so far**: A-021 gained "**Superseded by A-046**"; rows A-046 (golden
    values, names the test) and A-047 (byte order, bit pattern) appended after A-045; italic note under the
    heading of TD-018 (KI-033); section 4 row "Project preservation" now names TD-021; section 6 row "Export
    templates ..." corrected (KI-034). **Not yet written: TD-028, TD-029, TD-030** (append after TD-027, in
    front of `## 3. Technical approach per phase`).
  - Not edited yet: `docs/ARCHITECTURE.md`, `docs/KNOWN_ISSUES.md`, `docs/DEVELOPMENT_STATUS.md`,
    `docs/TESTING_GUIDE.md`; `COMMANDS.md` has no section for sessions 2 and 3 yet.
- **EXACT NEXT ACTION (in this order; read no more files than each step needs):**
  1. Append TD-028 (free movement: tick order A to F, press rules, table of accepted actions, plan values).
     Its table of plan values must hold these fragments verbatim, because `tests/data/test_movement_defaults.gd`
     cites them: ``| `max_queued_lane_shifts` | 1 |``, ``| `jump_air_seconds` | 0.6 s |``,
     ``| `acceleration_ease_rate` | 4.0 per second |``, ``| `min_acceleration_mps2` | 3.0 m/s² |``,
     ``| `slide_buffer_seconds` | 0.10 s |``, ``| `racer_width_m` | 0.6 m |``, ``| `racer_length_m` | 0.6 m |``,
     ``| `standing_height_m` | 1.8 m |``, ``| `sliding_height_m` | 0.7 m |``. Then TD-029 (canonical bytes:
     little-endian fixed width, every `int` as s64, enum u8, flag byte, count s32; hash = FNV-1a 64 +
     splitmix64 finalizer in 32-bit limbs, 63 bits; `derive_seed`; `SkillActionId.key()` 62 bits; pins) and
     TD-030 (architecture suite: layer table constant equals ARCH 1.2 and 2.1; R2 allow-list; fixtures;
     interface-document check).
  2. `docs/ARCHITECTURE.md`: status line, section 0 (new state word **built, gate pending**), 1.1 state
     column, 1.2 row `scripts/boot` (`boot.gd`, `user_args.gd`), intros of 2.2 and 2.3, 3.3 (the suite as
     built), section 4 (mark the five existing blocks `SimulationConfig`, `InputFrame`, `RaceEvent`,
     `MatchRequest`, `SkillActionId` "Implemented by task `01-sim-core-movement`" with **every public
     declaration of the script, copied verbatim**; note under `RacerState` that its motion fields are
     `MotionState`; 4.10 row on `JUMP`/`JUMP_CONTEXT`; new 4.11 with blocks `CanonicalWriter`,
     `CanonicalReader`, `SimHash`, `RandomStreams`; new 4.12 with blocks `MovementConfig`, `MovementParams`,
     `MotionState`, `GroundProfile`, `MovementIntegrator`, the tick order and the action table), section 5
     (Test harness and Boot scene **implemented**, Benchmark harness **partly implemented**, each with task id
     and evidence path; Core types and Movement **built, gate pending** with this task's evidence path).
     Keep the tables of 1.2 and 2.1 as they are: `test_layer_rules.gd` parses them.
  3. `tools/dev/run_tests -- --filter=tests/architecture` and `-- --filter=tests/data` until green.
  4. `docs/KNOWN_ISSUES.md` (KI-032 to KI-034 into section E, counts 20 OPEN and 7 resolved, head note),
     `docs/DEVELOPMENT_STATUS.md` (`## Phase 01 task log` in front of `## Where to look`),
     `docs/TESTING_GUIDE.md` (areas, re-pinning, architecture suite).
  5. Mutation proof (integrator `jump_buffer_ticks + 1` to `+ 2`, run movement filter, revert), then
     `tools/dev/import`, `tools/dev/run_tests`, `git status --short`, `git diff --stat`,
     `git diff -- docs/TECHNICAL_PLAN.md`; write `COMMANDS.md` sections "Session 2" and "Session 3" with the
     real outputs (session 3 so far: start run `suites=32 tests=295 failed=4`; architecture filter
     `suites=2 tests=17 failed=0`).

## SESSION 2 STATE AT 66 % CONTEXT (supervisor message; superseded by the block above)

**Done and green (do not redo):**
- `tests/core`: 8 suites, 65 tests, all pass (`tools/dev/run_tests -- --filter=tests/core`).
- `tests/movement`: fixture `movement_fixture.gd`, stub `gap_ground.gd`, suites `test_lane_change.gd` (10),
  `test_jump.gd` (12), `test_slide.gd` (8), `test_speed.gd` (9), `test_press_semantics.gd` (9),
  `test_movement_params.gd` (9), `test_motion_state_bytes.gd` (12): all pass at 60 and 120. The session 1
  integrator needed no fix. `test_free_run.gd` (5 tests) is written; 3 of its tests fail for the two reasons
  below, nothing else fails (`TESTS_SUMMARY suites=8 tests=74 failed=3`, run 3.3 s).

**EXACT NEXT ACTION (in this order):**
1. In `tests/movement/test_free_run.gd` replace the four placeholders of `PINNED` with the values that the
   first run printed: 60: final `561dfafe82fa13c7`, trace `30befea423589cf7`; 120: final `10d5c091e793cfee`,
   trace `08678627d3b3a8c5`. Fix `test_another_script_gives_another_hash`: the last entry of the script is a
   multiplier entry and has no key `pressed` (script error at line 68); change the last entry that HAS the key
   `pressed`. Re-run `tools/dev/run_tests -- --filter=tests/movement`: the pins must hold in a second process.
2. `tests/data/test_movement_defaults.gd`, `tests/data/test_simulation_defaults.gd` (table: property, value,
   source file, verbatim fragment; script default and `.tres` value both compared; every exported property has
   a row; `problems()` empty; the fragment is found in the cited file).
3. `tests/architecture/architecture_scan.gd`, `test_layer_rules.gd`, `test_interface_document.gd`, fixtures
   under `tests/architecture/fixtures/` with one `.gdignore` (negative cases: R2 identifier in an S folder, S
   script names a P or T class, folder missing from the layer table, N script names a P class or extends Node).
4. Documents (ARCHITECTURE sections 0, 1.1, 1.2, 2.2, 2.3, 3.3, 4, 5; TECHNICAL_PLAN additions A-046, TD-028,
   TD-029, note on TD-018, two summary rows; KNOWN_ISSUES KI-032 to KI-034; DEVELOPMENT_STATUS task log;
   TESTING_GUIDE). Use Grep for the exact lines; do not read the big documents in full again.
5. Optional proof that the suites bite: change `jump_buffer_ticks + 1` to `+ 2` in the integrator, run the
   movement filter, see failures, revert. Record it in `COMMANDS.md`.
6. `tools/dev/import`, `tools/dev/run_tests`, `git status --short`, `git diff --stat`,
   `git diff -- docs/TECHNICAL_PLAN.md`; write `COMMANDS.md` section "Session 2" with the real outputs
   (the outputs of this session so far: core filter `suites=8 tests=65 failed=0`; movement filter as above).

## SESSION 2 PROGRESS (newest first)

- **Core suites done and green:** `tools/dev/run_tests -- --filter=tests/core` gives
  `TESTS_SUMMARY suites=8 tests=65 failed=0` (8 suites under `tests/core`, helper `script_fields.gd`).
  FNV-1a vectors, four splitmix64 outputs, limb products, PROBE golden values of the RNG all pass with the
  session 1 code unchanged. Pinned: hashes of `""`, `"a"`, `"fourward"`; five derived seeds; first draws.
- **Code change of session 2:** every `int` field of `RaceEvent`, `MatchRequest` and `MotionState` is now
  written with `write_s64` (was `write_s32` for slots, places, lanes and tick counters), so no value can lose
  bits; `MotionState.BYTE_SIZE` is 122 (was 86). `write_s32` stays for lengths and counts.
- **Engine fact found:** a literal `-0.0` beside `0.0` in one function is stored as `0.0` (the compiler keeps
  one constant); a test that needs negative zero computes it at run time.
- **Checkpoint (supervisor message, session 2).** Written and NOT YET RUN: `tests/movement/movement_fixture.gd`
  (one racer per rate; `RATES` 60 and 120; `ticks(seconds)`, `step(pressed, held)`, `run(count)`,
  `run_to(tick)`, `happened(bit)`, `place(lane, at_base_speed)`), `tests/movement/gap_ground.gd` (stub ground
  with one gap) and `tests/movement/test_lane_change.gd` (10 tests). The `.gd.uid` files of the new test
  scripts appear with the next `tools/dev/import`.
- **EXACT NEXT ACTION:** run `tools/dev/run_tests -- --filter=tests/movement`, fix what the lane suite finds
  (fix the code, not the test, unless the test contradicts the tick order below). Then write, in this order:
  `tests/movement/test_jump.gd`, `test_slide.gd`, `test_speed.gd`, `test_press_semantics.gd`,
  `test_movement_params.gd`, `test_motion_state_bytes.gd`, `test_free_run.gd` (run once, read the printed
  hashes, pin them per rate); `tests/data/test_movement_defaults.gd` and `test_simulation_defaults.gd` (each
  row cites its source with a verbatim fragment: 01 lines 23 to 29 `| Base forward speed | 12 m/s |` and so
  on, MASTER 6 `Five lanes as default`, TD-002 item 2 `Proposed rate: 60 ticks per second`, item 3
  `capped (proposed 4)`, TD-006 item 1 `bounded replay window, proposed 30 ticks`);
  `tests/architecture/architecture_scan.gd`, `test_layer_rules.gd`, `test_interface_document.gd` with
  fixtures behind one `.gdignore`; then the documents; then `tools/dev/import`, `tools/dev/run_tests`,
  `git status --short`, `git diff --stat`, `git diff -- docs/TECHNICAL_PLAN.md`, and `COMMANDS.md` section
  "Session 2" with the real outputs.
- **Decisions of session 2 that the documents must record** (ARCHITECTURE section 4, TD-028, TD-029):
  every `int` field is `write_s64`, enums `write_u8`, flags `write_bool`, lengths `write_s32`; floats keep
  their bit pattern (0.0 and -0.0 are different states); the R2 check is an allow-list (an engine class named
  in an S folder must be `RefCounted`, `Resource` or `RandomNumberGenerator`); new ARCHITECTURE subsections
  go after 4.10 (4.11 bytes, hash and streams; 4.12 movement) so that no existing number moves;
  `test_interface_document.gd` compares the public declarations of each documented block with its script.
- **Open after that:** nothing else; no acceptance criterion is fully met until the suites and documents
  above exist.

## STATE at the end of session 1

- **Session 1 ended with status partial** (supervisor message at 81 % context). **Step 1 of the next action
  is done; steps 2 to 7 are open.**
- **Written and compiling:** the nine scripts of `scripts/core`, the five scripts of `scripts/movement`,
  `resources/movement/movement_config.tres` and `simulation_config.tres`, as designed below.
  `tools/dev/import`: exit 0, 14 classes registered, no error line. `tools/dev/run_tests`: exit 0,
  `TESTS_SUMMARY suites=14 tests=142 failed=0` (the hygiene suite loaded the 14 new scripts). Both outputs
  are in `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md` section 1.
- **Not verified: any behaviour of the new code.** No suite of the task exists. The code was written in one
  pass and never executed beyond loading. Expect the first suites to find defects: fix the code, not the
  test. Check first, because everything else rests on them: the FNV-1a 64 vectors (`""` cbf29ce484222325,
  `"a"` af63dc4c8601ec8c, `"foobar"` 85944171f73967e8 through `SimHash.fnv1a64_hex`); the splitmix64
  finalizer (`SimHash.mix64_hex(0x9E3779B9, 0x7F4A7C15)` must be `e220a8397b1dcdaf` and
  `mix64_hex(0x3C6EF372, 0xFE94F82A)` must be `6e789e6aa1b965f4`: the first two outputs of splitmix64 for
  seed 0); `mul32_low` and `mul32_high` against the native product for operands whose product stays below
  2^63; the byte order of `encode_double` (1.0 must be `000000000000f03f`).
- **No document was edited** and no acceptance criterion is met yet.
- Names in the code that the design text below does not spell out: `MotionState.BYTE_SIZE` (86) and
  `MODE_COUNT`, `is_changing_lane()`; `CanonicalReader.remaining()`; `SimHash.mix64_hex`, `mul32_low`,
  `mul32_high`; `RaceEvent.MAX_CONTEXT_TAGS` (16), `VALIDITY_COUNT`, `VISIBILITY_COUNT`;
  `SkillActionId.KEY_BITS`; `MovementConfig.QUEUED_LANE_SHIFTS_LIMIT` (8); `MovementParams.is_lane`,
  `middle_lane`, `gravity_speed_step`, `gravity_height_step`; `MovementIntegrator.get_params`,
  `LANDING_TOLERANCE`. `max_queued_lane_shifts` stands in the plan-value group of `MovementConfig` (the
  pack gives no number for the cap), not in the pack group as the list below says.
- `git status --short` at the start of session 1: only the three supervisor ledgers
  (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`). At its end: those, this handover, the
  evidence file and the 30 new files under `scripts/core`, `scripts/movement` and `resources/movement`
  (14 scripts, their 14 `.gd.uid` files, 2 data files).
- The tree before the task: `scripts/` holds `boot` and `benchmark` only; `tests/` holds `benchmark`, `boot`,
  `harness`, `hygiene`, `project`; `resources/` holds `benchmark` only; `scenes/` holds `boot`, `benchmark`;
  `assets/`, `asset_sources/`, `addons/` do not exist; `export_presets.cfg` and `builds/` exist.

**Keep the context small in the next session.** Do NOT re-read `docs/TECHNICAL_PLAN.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md` or the pack in full (they cost about 150 K tokens and
ended session 1). Everything needed from them is in this file. Use `Grep` for the exact lines to edit.

## NEXT ACTION (exact order)

1. **Done in session 1.** Write the nine core scripts and five movement scripts and the two data files.
2. **Done in session 1.** `tools/dev/import`, then a first `tools/dev/run_tests` (both green).
   **Start the next session here:** read the fourteen scripts (they are short; do not read the documents),
   then go on with step 3. Begin with `tests/core/test_sim_hash.gd` and `test_canonical_bytes.gd`, then the
   movement suites, so that defects of the session 1 code show early.
3. Write the suites: `tests/core`, `tests/movement`, `tests/data`, `tests/architecture` (lists below).
   Run with `tools/dev/run_tests -- --filter=tests/<area>` while working.
4. Run the 60-second free run once, read the printed hashes, pin them per rate in the suite.
5. Documents: `docs/ARCHITECTURE.md` (sections 0, 1.1, 1.2, 2.2/2.3 intros, 3.3, 4, 5), `docs/TECHNICAL_PLAN.md`
   (additions only plus two summary rows), `docs/KNOWN_ISSUES.md`, `docs/DEVELOPMENT_STATUS.md`,
   `docs/TESTING_GUIDE.md`.
6. `tools/dev/import`, `tools/dev/run_tests`, `git diff --stat`, `git diff -- docs/TECHNICAL_PLAN.md`,
   `git status --short`; write every command with its real output into
   `development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`.
7. Update this handover; return the structured output.

## Facts verified in session 1 (do not look them up again)

- Harness: a suite is `tests/<area>/test_<name>.gd`, first line `extends "res://tests/harness/suite.gd"`;
  checks `check`, `check_eq` (int and float are different types), `check_ne`, `check_near`, `check_null`,
  `check_not_null`, `check_contains`, `fail`, `skip`, `take_engine_errors`; override `get_timeout_msec()`
  (default 5000 per test). Helpers must not start with `test_`. Discovery is one folder level below `tests/`
  and skips a folder with `.gdignore`. Each test runs on a fresh suite object.
- Hygiene suite (`tests/hygiene/test_scripts.gd`) loads every `.gd` under `scripts/`, `scenes/`, `tests/`
  outside `.gdignore` folders: tabs only, at most 100 columns (a tab counts 4), `snake_case` file names,
  every `class_name` in the class cache (so import before tests), no `extends SceneTree` under `scripts/`.
- Typed GDScript is enforced (`untyped_declaration=2`): every variable, parameter and return value typed.
- `.tres` form used by the project (`resources/benchmark/preset_heavy.tres`):
  `[gd_resource type="Resource" script_class="X" format=3]`, one `[ext_resource type="Script" path=... id="1_x"]`,
  then `[resource]`, `script = ExtResource("1_x")` and one line per value.
- Engine API (from `.godot/engine_docs/doc/classes`): `PackedByteArray` has `resize`, `encode_u8/s32/s64/
  double(byte_offset, value)`, `decode_u8/u32/s32/s64/double(byte_offset)`, `append_array`,
  `get_string_from_utf8`, `hex_encode`; `RandomNumberGenerator` has `seed`, `state`, `randi`, `randf`,
  `randi_range`, `randf_range`. The docs have no descriptions (KI-025): confirm byte order of
  `encode_double` and the wrap of int arithmetic by a test, and log it.
- PROBE line of task `00-technical-plan` (line 137 of its `COMMANDS.md`), to pin in the golden test:
  `RNG seed=20261219 first_randi=[3284266460, 1371474074, 905945173, 1969867918] ... state_after=1517357229686383613`.
- Registers end at **A-045** and **TD-027**. New entries of this task: A-046 (supersedes A-021), TD-028,
  TD-029 (below). A-021 row is line 56 of `docs/TECHNICAL_PLAN.md`; it only gains "**Superseded by A-046**".
- KI counts line of `docs/KNOWN_ISSUES.md` (line 34): "6 BLOCKED (section A), 8 UNVERIFIED (section B),
  23 OPEN (sections C and D), 4 resolved (section E): 41 entries". After this task: 20 OPEN, 7 resolved.
  KI-032, KI-033, KI-034 are rows of section D (lines 96 to 98); move them to section E with evidence.
- `docs/DEVELOPMENT_STATUS.md`: the Phase 00 task log table ends before the heading `## Where to look`.
  Columns: Task id, Date, What now exists, Exact verification commands, Result, Evidence path, Unverified
  items. Add `## Phase 01 task log` between them, with a note that the head of the file still describes the
  state at the Phase 00 gate until task `01-status-docs` rewrites it.
- Running `interface_probe.gd` of task `00-technical-plan` writes into that task's evidence folder: **do not
  run it** (scope violation).

## Design (settled; implement as written)

### `scripts/core` (layer S; one class per file; `class_name`)

| File | Class | Content |
|---|---|---|
| `simulation_config.gd` | `SimulationConfig` (Resource) | `ticks_per_second = 60`, `max_ticks_per_frame = 4`, `max_replay_ticks = 30`; `seconds_to_ticks(s) = maxi(1, roundi(s * rate))`; added: `tick_seconds()`, `ticks_to_seconds(ticks)`, `problems() -> PackedStringArray` |
| `input_frame.gd` | `InputFrame` | bits as ARCH 4.3 (`LANE_LEFT` 1<<0 ... `ACTIVE_CARD` 1<<7), `tick`, `pressed`, `held`; added `ALL_ACTIONS`, `has_pressed(bits)`, `is_held(bits)`, `static create(tick, pressed, held)` |
| `race_event.gd` | `RaceEvent` | fields and enums of ARCH 4.5; added `write_to(writer)`, `read_from(reader) -> bool` (rejects an enum value out of range) |
| `match_request.gd` | `MatchRequest` | fields of ARCH 4.8; added `write_to`, `read_from`, `targets(match_id, race_id, phase_epoch) -> bool` |
| `skill_action_id.gd` | `SkillActionId` | `key()`: bit-packed, never negative: race_id 20 bits, racer_slot 2 bits, opportunity_id 32 bits, action 8 bits (62 bits); out of range gives `INVALID_KEY = -1`; `is_valid()`, `static from_key(key)`, `static create(...)` |
| `sim_hash.gd` | `SimHash` | project-owned hash, static functions. FNV-1a 64 over bytes computed in two 32-bit limbs so that no intermediate value exceeds 63 bits (no reliance on integer overflow), then the splitmix64 finalizer in limb arithmetic; result truncated to 63 bits (never negative). `hash_bytes(bytes) -> int`, `fnv1a64_hex(bytes) -> String` (for the standard vectors), `to_hex(hash)` |
| `random_streams.gd` | `RandomStreams` | `static derive_seed(match_seed, race_index, stream_name: StringName) -> int` = `SimHash.hash_bytes` of the canonical bytes of the three values; `static create_stream(...) -> RandomNumberGenerator` with `seed` set explicitly |
| `canonical_writer.gd` | `CanonicalWriter` | little-endian fixed width: `write_bool`, `write_u8`, `write_s32`, `write_s64`, `write_f64`, `write_string` (u32 length + UTF-8), `write_bytes`, `to_bytes()`, `size()` |
| `canonical_reader.gd` | `CanonicalReader` | mirror with bounds checks: a read past the end sets `has_error()` and returns zero, never an engine error; `is_at_end()` |

FNV-1a 64 step in limbs (`hi`, `lo` below 2^32, prime 0x100000001B3 = 2^40 + 0x1B3):
`lo ^= byte; t = lo * 0x1B3; hi = (hi * 0x1B3 + (t >> 32) + ((lo << 8) & MASK)) & MASK; lo = t & MASK`.
Offset basis: hi 0xCBF29CE4, lo 0x84222325. Standard vectors to assert: `""` cbf29ce484222325, `"a"`
af63dc4c8601ec8c, `"foobar"` 85944171f73967e8. If a vector fails, the implementation is wrong, not the vector.
Cross-check the limb multiplication against the engine's native wrapping `int` multiply in a test.

### `scripts/movement` (layer S; may use `scripts/core` only, rule R12)

- `movement_config.gd`, `MovementConfig` (Resource), data `resources/movement/movement_config.tres`; the
  `SimulationConfig` data file is `resources/movement/simulation_config.tres` (ARCH 1.3). Both `.tres` files
  write every value explicitly. Two export groups.
  - Pack values (01 "Baseline movement"; lanes MASTER 6): `base_speed_mps 12.0`, `speed_cap_mps 18.0`,
    `lane_width_m 2.2`, `lane_change_seconds 0.16`, `jump_apex_m 1.5`, `slide_seconds 0.7`,
    `jump_buffer_seconds 0.10`, `coyote_seconds 0.08`, `lane_count 5`, `max_queued_lane_shifts 1`
    (01: "queued adjacent shifts with cap"; the cap value 1 is the task definition).
  - Plan values, marked "not pack values": `jump_air_seconds 0.6`, `acceleration_ease_rate 4.0` (1/s),
    `min_acceleration_mps2 3.0`, `slide_buffer_seconds 0.10`, `racer_width_m 0.6`, `racer_length_m 0.6`,
    `standing_height_m 1.8`, `sliding_height_m 0.7`.
  - `problems() -> PackedStringArray` (range validation; used by the data suite and later by race set-up).
- `movement_params.gd`, `MovementParams` (RefCounted): built once from `MovementConfig` and `SimulationConfig`
  (TD-007 "immutable copy of the values converted to ticks"): `tick_seconds`, `lane_change_ticks`,
  `slide_ticks`, `jump_buffer_ticks`, `slide_buffer_ticks`, `coyote_ticks`, `jump_air_ticks`, `jump_speed`
  (4H/T), `gravity` (8H/T^2, with T = `jump_air_ticks * dt`), the per-tick steps, `ease_fraction =
  1 - exp(-rate * dt)`, `min_speed_step`, lane values, `lane_center(lane)` = `(lane - (count - 1) / 2) *
  width` (positive lateral is to the right; `LANE_RIGHT` raises the lane index), `body_height(low_profile)`.
- `motion_state.gd`, `MotionState` (RefCounted). Refinement of ARCH 4.4: the motion fields of `RacerState`
  live here because `scripts/movement` may not refer to `scripts/race` (R12); `RacerState` of task
  `01-race-simulation` owns one. Fields: `route_id`, `s`, `lateral`, `height`, `forward_speed`,
  `vertical_speed`, `mode` (`enum Mode { GROUNDED, AIRBORNE, SLIDING }`; later tasks append values, never
  renumber), `low_profile`, `lane_from`, `lane_to`, `lane_change_ticks_done`, `queued_shift_count`,
  `queued_shift_bits` (bit i = direction of the i-th queued shift, 1 = right), `jump_buffer_ticks_left`,
  `slide_buffer_ticks_left`, `coyote_ticks_left`, `slide_ticks_left`. Methods: `reset_to_lane(lane, lateral)`,
  `copy_from(other)`, `write_to(writer)`, `read_from(reader) -> bool`, `to_bytes()`, `state_hash()`.
- `ground_profile.gd`, `GroundProfile` (RefCounted): `has_ground(route_id, s, lateral) -> bool`, returns true
  (an unbroken surface). Tests extend it with a gap (`tests/movement/gap_ground.gd`, bound by path).
- `movement_integrator.gd`, `MovementIntegrator` (RefCounted): `_init(params)`,
  `step(state, input, speed_multiplier, ground) -> int` returns a bit mask of what happened in the tick:
  `JUMP_STARTED`, `LANDED`, `LEFT_GROUND`, `SLIDE_STARTED`, `SLIDE_ENDED`, `LANE_CHANGE_STARTED`,
  `LANE_CHANGE_COMPLETED`.

### One tick, in this order (inputs are applied before the racer moves)

- **(A)** A slide whose `slide_ticks_left` is 0 ends (`GROUNDED`, low profile off).
- **(B)** Presses are latched. `LANE_LEFT` and `LANE_RIGHT` in one tick cancel: both are used up, neither acts.
  `JUMP` and `JUMP_CONTEXT` are one jump request in Phase 01 (both in one tick give one jump). A jump press
  sets `jump_buffer_ticks_left = jump_buffer_ticks + 1`, a slide press `slide_buffer_ticks_left =
  slide_buffer_ticks + 1` (the value counts the ticks, the current one included, in which the press can act).
  `held` is not read by the movement of Phase 01.
- **(C)** Actions. Lane press: no change running and the target lane exists, start (`lane_to`, ticks 0); a
  change is running, queue it if the queue is below the cap and the final lane exists; otherwise the press is
  dropped in its tick. Jump (before slide): possible when `GROUNDED`, when `SLIDING` (the slide ends), or when
  `AIRBORNE` with `coyote_ticks_left > 0`; sets `vertical_speed = jump_speed`, clears buffer and coyote.
  Slide: possible when `GROUNDED` only; `slide_ticks_left = slide_ticks`, low profile on. Then
  `coyote_ticks_left` is aged by one.
- **(D)** Movement. Speed: `target = min(base * max(multiplier, 0), cap)`; the speed closes
  `max(ease_fraction * gap, min_speed_step)` of the gap, never past the target, then is clamped to the cap;
  `s += 0.5 * (old + new) * dt`. Lane: `ticks_done += 1`, `lateral = from + (to - from) * done / ticks`
  (computed from the lane centres, never accumulated); at `done == ticks` the lateral is the target centre.
  Vertical when `AIRBORNE`: `height += vertical_speed * dt - 0.5 * g * dt^2; vertical_speed -= g * dt`
  (exact samples of the parabola). Sliding: `slide_ticks_left -= 1`.
- **(E)** Transitions. Lane change completed: `lane_from = lane_to`; a queued shift starts at once and moves
  in the next tick. `AIRBORNE`: landing when descending, the previous height was at least 0, the new height
  is at most `LANDING_TOLERANCE` (1e-9 m, a numerical tolerance, a commented constant) and there is ground:
  height 0, `GROUNDED`, `LANDED`; **a kept jump press then starts a jump in the same tick** (`LANDED |
  JUMP_STARTED`; acceptance "jumps on the landing tick"). A kept slide press starts with (C) of the next
  tick, so every slide has exactly `slide_ticks` low states. `GROUNDED` or `SLIDING` without ground at the
  new position: `AIRBORNE`, vertical speed 0, `coyote_ticks_left = coyote_ticks`, `LEFT_GROUND`. A racer
  below the surface keeps falling (fall recovery is task `01-collision-recovery`).
- **(F)** `jump_buffer_ticks_left` and `slide_buffer_ticks_left` are aged by one.

Resulting windows, with B = `seconds_to_ticks(0.10)`, C = `seconds_to_ticks(0.08)`, S =
`seconds_to_ticks(0.7)`, L = `seconds_to_ticks(0.16)`, N = `seconds_to_ticks(0.6)`:
a grounded jump pressed in tick p moves in ticks p to p+N-1 and returns `LANDED` in tick p+N-1; a jump press
in tick q while airborne jumps on landing tick T if and only if T - q <= B; ground lost at the end of tick G,
a press in tick q jumps if and only if q - G <= C; a slide started in tick p is low in the states after ticks
p to p+S-1; a lane change pressed in tick p completes in tick p+L-1 and a queued one in tick p+2L-1; the apex
sample is exactly 1.5 m when N is even (36 at 60, 72 at 120) and `H * (1 - 1/N^2)` when N is odd.

Which actions each motion state accepts (goes into ARCH section 4 and TD-028):

| State | Lane press | Jump press | Slide press |
|---|---|---|---|
| `GROUNDED` | starts, or queues during a change | jumps at once | slides at once |
| `AIRBORNE` | the same (airborne changes are permitted, 01) | within coyote time: jumps; otherwise kept for the jump buffer and used on the landing tick | kept for the slide buffer, starts in the first tick begun on the ground |
| `SLIDING` | the same | ends the slide and jumps | kept for the slide buffer; chains if the slide ends in time |

### Suites

- `tests/core`: `test_simulation_config.gd`, `test_input_frame.gd`, `test_race_event.gd`,
  `test_match_request.gd`, `test_skill_action_id.gd`, `test_sim_hash.gd` (standard vectors, limb multiply
  against native, single-byte change), `test_canonical_bytes.gd` (pinned layout, round trip, bounds),
  `test_random_streams.gd` (**golden values**: the four `randi` values and the state of the PROBE line for
  seed 20261219; pinned `derive_seed` values and first draws of derived streams; different names, indices
  and seeds give different seeds).
- `tests/movement`: helpers `movement_fixture.gd` (configs for a rate, stepping with scripted presses in
  seconds) and `gap_ground.gd`; `test_movement_params.gd`, `test_lane_change.gd`, `test_jump.gd`,
  `test_slide.gd`, `test_speed.gd`, `test_press_semantics.gd`, `test_motion_state_bytes.gd` (every script
  property must be in the mutation table; round trip; equal states equal bytes), `test_free_run.gd`
  (60 s scripted run, twice, same hash, pinned per rate). Every kinematic test loops over 60 and 120 and
  derives every count with `seconds_to_ticks`.
- `tests/data`: `test_movement_defaults.gd`, `test_simulation_defaults.gd`: a table of property, value and
  cited source; the script default and the `.tres` value are both compared; every exported property must
  have a row; `problems()` is empty.
- `tests/architecture`: `architecture_scan.gd` (helper: strips comments and string literals, whole-identifier
  matching so that `InputFrame` is not `Input`; a method call after a dot such as `generator.randi()` is
  allowed, the global call is not; any identifier that names an engine class derived from `Node`
  (`ClassDB.is_parent_class`) fails), `test_layer_rules.gd` (R1, R2, R5 on the tree; the layer table as a
  constant; every folder directly under `res://scripts` must be in it; the table equals the folder table
  parsed from `docs/ARCHITECTURE.md` section 1.2), negative fixtures as text files under
  `tests/architecture/fixtures/<case>/scripts/...` with one `.gdignore` in `fixtures/`;
  `test_interface_document.gd` (each `gdscript` block of ARCH section 4 whose `class_name` is a registered
  class: every `var`, `const` and `func` of the block exists in the script).

### Documents

- **ARCH**: section 0 gains a fourth state word, **built, gate pending** (code and tests exist with task id
  and evidence path; the phase gate has not passed), because "partly implemented" is defined by passed gates.
  KI-032: status line; section 1.1 state column (as listed under STATE); section 1.2 row `scripts/boot`
  names `user_args.gd`; section 5 rows Test harness and Boot scene **implemented** (task
  `00-executable-baseline`, `development/autonomy/evidence/00-executable-baseline/`), Benchmark harness
  **partly implemented** (task `00-benchmark-harness`, its evidence folder), Core types and Movement **built,
  gate pending** with this task's evidence path. Also correct "Every row is not implemented" in the intros of
  2.2 and 2.3 and "No check exists yet" in 3.3. Section 4: mark the implemented blocks, add the blocks for
  the new classes, the tick order, the action table; 4.10: in Phase 01 `JUMP` and `JUMP_CONTEXT` both start a
  normal jump, the contextual priority list of 01 is Phase 02 work.
- **TECHNICAL_PLAN** (additions only): A-046 supersedes A-021 and names the golden test; note on TD-018
  (TD-023 supersedes one sentence, TD-025 one sentence for two files, TD-022 item 1 records an exception);
  TD-028 (movement rules of free movement: tick order, press lifetimes, action table, plan values); TD-029
  (hash, canonical bytes, stream derivation). Corrected rows: section 6 "Export templates ..." (A-042
  supersedes A-012; an export and 36 starts on record; `tools/dev/export` not yet run by a worker, KI-030)
  and section 4 "Project preservation" (TD-010, TD-012, TD-021).
- **KNOWN_ISSUES**: KI-032 to KI-034 to section E; counts line; head note.
- **TESTING_GUIDE**: section 3 area list; how to re-pin a hash; the architecture suite and its layer table.

## Open problems

The code of session 1 is untested (see STATE). Append the commands of the next session to `COMMANDS.md` as
"Session 2"; its section 1 is the record of session 1. Risks to watch: the pinned hashes can only be written
after a first run; the default test run must
stay under 60 s (the free run is about 22,000 integrator steps); fixture scripts must sit behind `.gdignore`.
