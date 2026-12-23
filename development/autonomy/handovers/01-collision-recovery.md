# Handover: 01-collision-recovery (swept collision against proxies, three recoveries)

_Session 1, 2026-12-23, repository HEAD `bbde801` on `dev/fourward-autonomy`. Written at the supervisor's
66 % context message. **Nothing is written yet except this file: no script, test, data file or document was
changed.** The session so far read the plan, the architecture, the technical plan (TD-004, 005, 007, 028 to
030), 01, MASTER 9, 09 tier A, every script of `scripts/core` and `scripts/movement`, and the suites of
`tests/movement`, `tests/data`, `tests/architecture`. The design below is settled: implement it as written._

## END OF SESSION 6: STATUS COMPLETE (READ THIS FIRST, it supersedes everything below)

**Nothing is open.** The confirming run that the checkpoint below asked for is done: `tools/dev/run_tests`
after the last edit of a document **exit 0, `suites=46 tests=417 failed=0`, `engine_warnings=0`,
`run_msec=26694`** (COMMANDS.md 6.5); no `MUTATION` mark under `scripts/`, `tests/`, `resources/`;
`git status --short` lists only files of the write scope and of the supervisor. If a later session is
started all the same: run `tools/dev/import` and `tools/dev/run_tests`, expect the same result, and return
status complete without changing code or documents.

Known and recorded, not open work: KI-042 (one spent proxy; a fall can repeat if a course puts a proxy
between a gap and its anchor), gaps are not swept (TD-031 item 6), plan values are not tuned by play, the
step cost on a course is not measured (task `01-race-simulation`), no independent review yet.

## SESSION 6, CHECKPOINT (supervisor's periodic message; older than the block above)

**State: everything of the task is done and verified by a whole run; one confirming run is left.**
- Code changed in session 6: `scripts/movement/movement_integrator.gd`, `_free_lane` only (the side rule
  of the safe placement, see the block below). No `MUTATION` mark is left (searched after the last revert).
- Suite changed: `tests/movement/test_recovery.gd` (side checks in `test_ten_quiet_seconds_...`; fast-train
  cases, constants `SWEEPER_*` and helper `meetings_after` in `test_a_train_that_crosses_...`; comment of
  `expected_lane`). Still 14 tests in that suite, 417 in all.
- Documents changed: `docs/ARCHITECTURE.md` 4.14 (cell and bullet "Safe placement"),
  `docs/TECHNICAL_PLAN.md` TD-031 item 4, `docs/TESTING_GUIDE.md` 9.2 rule 6 and the last paragraph of
  9.3, `docs/DEVELOPMENT_STATUS.md` task log row (columns Result and Unverified items; it cites the run of
  COMMANDS.md 6.4: 27.3 s, `run_msec=27299`).
- Evidence: COMMANDS.md "## Session 6", sections 6.1 (start), 6.2 (finding, failing run, fix), 6.3 (bite
  runs M3, M6, M4 and the new train cases), 6.4 (final import and run, both outputs verbatim).
- **Final run (6.4):** `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, `suites=46 tests=417
  failed=0`, `engine_warnings=0`, `run_msec=27299`. It ran after every change of a script, a suite,
  ARCHITECTURE, TECHNICAL_PLAN and TESTING_GUIDE, but **before** the last edit of one phrase of the task
  log row in `docs/DEVELOPMENT_STATUS.md` (the duration of that run).

**EXACT NEXT ACTION:**
1. `tools/dev/run_tests` once more (expect exit 0, 46 suites, 417 tests, about 27 s); `git status --short`
   (only files of the write scope and of the supervisor).
2. Append "### 6.5 The same run again, after the last edit of a document" to COMMANDS.md with the last
   three lines of that run and the result of `git status --short`.
3. Return status **complete**. Nothing else is open; do not change code or documents again.

## SESSION 6, NOTES BEFORE THE CHECKPOINT (older than the block above)

- **Start verified:** no `MUTATION` mark; `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0,
  `suites=46 tests=417 failed=0`, `run_msec=26660`.
- **Review finding of session 6, fixed in code and suite:** the safe placement preferred the left lane also
  when the racer lay on the right of the centre of its (blocked) lane: a racer that crashed into a major
  wall on its left in a lane change stood up in the free lane **beyond** the wall (lane 0), the mirrored
  crash to the right in the lane it came from. New checks in `tests/movement/test_recovery.gd`
  (`test_ten_quiet_seconds_...`, the side cases: "lane at the end: the one that the racer came from")
  failed on the old code (major, to the left, both rates: lane 0 and lateral -4.4 instead of 2 and 0.0).
  Fix in `MovementIntegrator._free_lane`: of two lanes at the same distance the one on the side of the
  centre of its own lane on which the racer lies comes first (`state.lateral > lane_center(own)`), the
  left one if it lies in the centre. `tools/dev/run_tests -- --filter=tests/movement/test_recovery`
  exit 0, 14 tests, `run_msec=6155`.
- **Done after the fix:** `tools/dev/run_tests -- --filter=tests/movement` exit 0, 18 suites, 163 tests,
  `run_msec=24523`: the pins of `test_hazard_run.gd` did **not** change. Documents updated for the side
  rule: `docs/ARCHITECTURE.md` 4.14 (table cell and bullet "Safe placement"), `docs/TECHNICAL_PLAN.md`
  TD-031 item 4, comment of `expected_lane` in `test_recovery.gd`.
- **Bite runs of session 6** (each `tools/dev/run_tests -- --filter=tests/movement/test_recovery`, each
  reverted; no `MUTATION` mark is left): M3 (protection one tick short) exit 1, many failing checks in the
  tests that use `check_recovery`; M6 (anchors ahead allowed) exit 1, 2 tests, 24 failing checks; M4 (no
  spent proxy) exit 1 but **only the gap case of the ten quiet seconds failed**: no test needed the spent
  rule for a solid proxy. New cases in `test_a_train_that_crosses_the_place_of_the_hit_...` (a train at
  30 m/s that comes over the racer again after the protection; constants `SWEEPER_*`, helper
  `meetings_after`): with M4 they fail (3 hits major, 2 hits minor, both rates), without it they pass.
  After the last revert: `--filter=tests/movement/test_recovery` exit 0, 14 tests, `run_msec=6239`.
- **Open, in this order:** (1) COMMANDS.md "## Session 6" (start, finding, bite runs, final outputs);
  (2) `docs/DEVELOPMENT_STATUS.md` row of the task (bite phrases in the columns Result and Unverified) and
  `docs/TESTING_GUIDE.md` 9.2 rule 6 if it lists the bite runs; (3) final `tools/dev/import` and
  `tools/dev/run_tests` (expect 46 suites, 417 tests: no test was added, two tests got more cases);
  (4) status complete.

## STATE AT THE END OF SESSION 5 (status partial ONLY because the supervisor's 76 % message orders it)

_This block supersedes everything below it. Trust the files on disk._

**Nothing of the task is known to be open. Every item of the lists below is done and verified:**
- Final `tools/dev/import` **exit 0** and `tools/dev/run_tests` **exit 0: `TESTS_SUMMARY suites=46 tests=417
  failed=0`, `engine_warnings=0`, `run_msec=26703`** (verbatim in COMMANDS.md 5.4), and the same result
  again after the last edit of a document (`run_msec=26603`, COMMANDS.md 5.5). No `SCRIPT ERROR:` or
  `Parse Error:` line. Default run 26.7 s (limit 60 s).
- No `MUTATION` mark under `scripts/`, `resources/` or `tests/` (the two temporary changes M1 and M2 of the
  "suite bites" runs are removed; the passing final run proves it: pins and `test_slide_volume.gd` pass).
- Session 5 changed: `scripts/movement/movement_integrator.gd` (constant `PLACEMENT_TOLERANCE`, used in
  `_free_lane`: after a head-on crash the racer stands up beside a blocker that still stands there),
  `tests/movement/test_recovery.gd` (14 tests: the new head-on test; `pair_course`), `docs/ARCHITECTURE.md`
  (4.12 block, 4.14 cell and bullet "Safe placement"), `docs/TECHNICAL_PLAN.md` (TD-031 item 4),
  `docs/DEVELOPMENT_STATUS.md` (task log row of `01-collision-recovery`; 417 tests in the counts paragraph),
  `docs/TESTING_GUIDE.md` (section 9: rows of 9.1, rule 6, pins of 9.3, obstacle suite in 9.4), COMMANDS.md
  (sections 5.1 to 5.5).
- Acceptance criteria 1 to 11: all met by suites of the final run or by written documents (list with
  evidence in the structured output of session 5 and in the task log row).

**EXACT NEXT ACTION (session 6), about five minutes:**
1. Grep `MUTATION` under `scripts/`, `resources/`, `tests/`: no match. `git status --short`: only files of
   the write scope and of the supervisor.
2. `tools/dev/import`, then `tools/dev/run_tests`: expect exit 0, 46 suites, 417 tests, about 27 s. Append
   both results to COMMANDS.md as "## Session 6".
3. Return status **complete**. Do not rewrite documents or code: nothing is open.
4. Only if wished (no acceptance criterion needs it; COMMANDS.md 5.3 lists them as not tried): bite runs
   for the protection count (`_params.protection_ticks - 1` in `_end_recovery`), the spent proxy
   (`MotionState.NO_PROXY` in place of `state.spent_proxy_id` in the two queries) and the anchor choice
   (drop `or anchor.s > state.ground_lost_s` in `_fall`), each with
   `tools/dev/run_tests -- --filter=tests/movement/test_recovery`, each reverted and marked `MUTATION`
   while it is in, followed by a whole final run.

## SESSION 5, PERIODIC CHECKPOINT (older than the block above)

- **Done since the 65 % checkpoint below:** items 1 and 2 of its list. No `MUTATION` mark is left under
  `scripts/`, `resources/` or `tests/` (searched after each revert). `tools/dev/run_tests --
  --filter=tests/movement` **exit 0: 18 suites, 163 tests, `run_msec=24314`** (after M1 was removed). A
  second mutation M2 (sliding volume one tick longer) failed 4 of the 5 tests of `test_slide_volume.gd` and
  was removed; the suite was **not** run again after that revert (the final run does it). COMMANDS.md
  section 5.3 holds both mutation runs.
- **EXACT NEXT ACTION:** items 3, 4 and 5 of the list in the 65 % checkpoint below, unchanged:
  `docs/DEVELOPMENT_STATUS.md` (row of the task; "416 tests" becomes 417 in the counts paragraph),
  `docs/TESTING_GUIDE.md` section 9, then `tools/dev/import` and `tools/dev/run_tests` (expected 46 suites,
  417 tests) with both outputs as COMMANDS.md section 5.4, then status complete.

## SESSION 5 CHECKPOINT AT 65 % CONTEXT (supervisor message; older than the block above)

**State of the files (all on disk):**
- `scripts/movement/movement_integrator.gd`: new public constant `PLACEMENT_TOLERANCE` (1e-9 m) used in
  `_free_lane` only (half length of the racer plus the tolerance). Nothing else of the scripts changed.
- `scripts/movement/hazard_field.gd`: **must be exactly as session 4 left it.** A temporary mutation "M1"
  (five lines after `shift1 = ...` in `sweep_entry`, marked `# MUTATION M1 (temporary)`) was applied for a
  "suite bites" run and **removed again in the same step as this checkpoint**. First action of any
  continuation: Grep `MUTATION` under `scripts/` and `resources/`: there must be no match.
- `tests/movement/test_recovery.gd`: new test `test_a_racer_that_crashed_head_on_stands_up_beside_the_blocker`
  with the helpers `head_on_cases`, `head_on_crash`, `expected_lane` and three constants `HEAD_ON_*`;
  `pair_course` puts its gap and its scheduled blocker in the lane left of the crash lane, and the anchor of
  `test_two_racers_...` is `middle_lane() - 1`. Last run: `tools/dev/run_tests --
  --filter=tests/movement/test_recovery` **exit 0, 14 tests, `run_msec=6217`**.
- Documents changed for the fix and **not yet verified by a run**: `docs/ARCHITECTURE.md` (4.12 block of
  `MovementIntegrator`: the constant; 4.14: table cell "Safe placement" and a new bullet "Safe placement"),
  `docs/TECHNICAL_PLAN.md` TD-031 item 4 (three added lines).
- `COMMANDS.md`: sections 5.1 (start: exit 0, 46 suites, 416 tests, `run_msec=25042`) and 5.2 (the finding,
  the failing run on the old code, the run after the fix, the passing run) are written.

**Result of the mutation M1, to be written into COMMANDS.md as section 5.3** (real outputs of this session;
M1 = `sweep_entry` tests only the end of the tick: racer and proxy rest at their end positions):
`tools/dev/run_tests -- --filter=tests/movement` exit 1 with failures in `test_hazard_field.gd` (4 of 12
tests: e.g. "head-on: expected <0.5> (float) but got <0.0>", "the racer passes the whole box in one tick:
expected 0.29166666666667 ... but got -1.0"), `test_hazard_run.gd` (both pinned tests: 60/s final
`260c38963adc001e` trace `41f5c1e5ff31ea4e`, 120/s final `323e7a662abe06b1` trace `0d3b5502482cc94c` instead
of the pins), `test_lane_change_hits.gd` and `test_sweep_cases.gd` (share 0.0 instead of 0.5, contact place
12.0 instead of 12.1 m, and for the full blocker no hit at all: "expected <60> (int) but got <-1>"); the
output was cut after 20,000 characters, so the last lines of that run are not known. Then
`tools/dev/run_tests -- --filter=tests/movement/test_no_tunnelling` exit 1, `tests=5 failed=3`,
`run_msec=7271`: at 60/s `"hits": 2695, "misses": 6945, "missed": 360, "false_hits": 0, "wrong_moment":
1860, "swept_only": 0`; at 120/s `"hits": 3094, "misses": 6775, "missed": 131, "false_hits": 0,
"wrong_moment": 2080, "swept_only": 0`; formula test: "cases without a hit in the tick of the formula, at 60
ticks per second: expected <0> (int) but got <122>", "hits at another moment or place than the formula
gives": 478 at 60/s and 600 at 120/s.

**EXACT NEXT ACTION, in this order:**
1. Grep `MUTATION` in `scripts/`: no match. `tools/dev/run_tests -- --filter=tests/movement`: must be exit 0
   with 18 suites and 163 tests (this also proves that M1 is gone: `test_hazard_run.gd` passes its pins).
2. COMMANDS.md: append "### 5.3 The suites bite" with the M1 result above and the passing run of item 1.
   Optional further mutations (each: one Edit, `tools/dev/run_tests -- --filter=tests/movement/<suite>`, the
   revert, a note in 5.3), only if context allows; none is required by an acceptance criterion:
   M2 `var low_volume: bool = state.low_profile or (events & SLIDE_ENDED) != 0` (expect
   `test_slide_volume` to fail); M3 `_params.protection_ticks - 1` in `_end_recovery` (expect
   `test_recovery`); M4 `MotionState.NO_PROXY` instead of `state.spent_proxy_id` in the two queries (expect
   `test_recovery`); M6 drop `or anchor.s > state.ground_lost_s` in `_fall` (expect `test_recovery`).
3. `docs/DEVELOPMENT_STATUS.md`: the row of `01-collision-recovery` as the last row of the table under
   "## Phase 01 task log" (anchor: the end of the row of `01-sim-core-movement`, `The task has not been
   reviewed independently yet |`, directly before the blank line and `## Where to look`), and in the counts
   paragraph above the table "46 suites and 416 tests" becomes **417 tests** (one test was added in session
   5). Content of the row: see step 2 of the session 4 list below, plus the finding of COMMANDS.md 5.2.
4. `docs/TESTING_GUIDE.md` section 9 (lines 319 to 380 were read in session 5): table 9.1 row
   `tests/movement` becomes "18, 163" (collision suites, helper `hazard_kit.gd`), row `tests/data` "3, 22";
   table 9.3 gets a row for `PINNED` of `tests/movement/test_hazard_run.gd`; one sentence on
   `PINNED_FREE_MOVEMENT`; rule 6 of 9.2 may name the bite runs of this task (COMMANDS.md 5.2 and 5.3).
5. `tools/dev/import`, `tools/dev/run_tests`: exit 0, expected 46 suites and 417 tests, under 60 s; both
   outputs verbatim into COMMANDS.md as section 5.4; update this handover; return status complete.

## SESSION 5 PROGRESS (older than the checkpoint above)

- **Step 1 of the session 4 list DONE:** `tools/dev/import` exit 0; `tools/dev/run_tests` **exit 0, 46
  suites, 416 tests, 0 failed, `run_msec=25042`** (verbatim in COMMANDS.md 5.1). The architecture lists, the
  ARCH blocks and the TD-031 citations all pass: nothing had to be fixed.
- **Review finding (session 5), being fixed now:** after a head-on crash (major hit) into a blocker that
  stays, the racer stood up in its own lane, in front of the blocker, and ran through it under protection:
  its front rests on the face, which the open-range test does not count as an overlap. New test
  `test_a_racer_that_crashed_head_on_stands_up_beside_the_blocker` in `tests/movement/test_recovery.gd`
  (180 cases per rate) failed on the old code: 150 of 180 cases in front of the blocker (COMMANDS.md 5.2).
  Fix in `scripts/movement/movement_integrator.gd`: new public constant `PLACEMENT_TOLERANCE` (1e-9 m),
  added to the half length of the racer in `_free_lane` only, so a lane whose proxy the racer touches along
  the route is not free. **Follow-ups of this fix, in this order:** (1) `tools/dev/run_tests --
  --filter=tests/movement` (the pins of `test_hazard_run.gd` may change: re-pin by the four steps of
  TESTING_GUIDE 9.3 and record old and new values); (2) ARCH 4.12 block of `MovementIntegrator` (add the
  constant, same text as the script), ARCH 4.14 table cell "Safe placement", TD-031 item 4, TD-032 item 4 if
  pins are quoted there; (3) the "suite bites" runs (TESTING_GUIDE 9.2 rule 6: none is recorded yet for the
  new suites) into COMMANDS.md.
- **Open after that, in this order:** step 2 (`docs/DEVELOPMENT_STATUS.md` task log row), step 3
  (`docs/TESTING_GUIDE.md` section 9), then step 4 (final import and run, outputs into COMMANDS.md 5.x,
  status complete).

## STATE AT THE END OF SESSION 4 (status partial at the supervisor's 78 % message)

_This block supersedes everything below it. Trust the files on disk. Do not re-read the big documents in
full: `docs/DEVELOPMENT_STATUS.md` has rows of several thousand words (use Grep and anchors)._

**All code and all suites are finished. Nearly all documents are written. NO TEST WAS RUN after the
documents and the two architecture lists were written**, so the first run of session 5 decides what is left.

**Written in session 4 (on disk):**
- `tests/movement/test_hazard_run.gd` (7 tests, passes with its pins, `run_msec=6096`),
  `tests/data/test_obstacle_data.gd` (8 tests; 6 passed before TD-031 existed, the 2 others need its rows).
- `tests/architecture/test_interface_document.gd` (`IMPLEMENTED` + `ProxySchedule`, `CollisionProxy`,
  `RecoveryAnchor`, `StepReport`, `HazardField`), `tests/architecture/test_layer_rules.gd` (five scripts in
  `KNOWN_SIMULATION_SCRIPTS`, count 19). Comment of `scripts/movement/ground_profile.gd`.
- `docs/ARCHITECTURE.md`: 3.3 bullet; section 4 state paragraph; 4.4 note; 4.10 rows; 4.12 intro, the four
  changed blocks, tick table, action table, `GroundProfile` comment; **new 4.14** (five blocks, tag table,
  sweep, table of the three recoveries, rules) and **new 4.15** (refinements); section 5 paragraph and row.
- `docs/TECHNICAL_PLAN.md`: **TD-031** (11 items; plan-value row; shapes table; schedule table) and
  **TD-032** (formulas, the 16 cases, result, no-tunnelling tallies), appended after TD-030.
- `docs/KNOWN_ISSUES.md`: row **KI-042** in section C and an update note above "## Status values".
- `docs/DEVELOPMENT_STATUS.md`: only the counts paragraph under "## Phase 01 task log" (it already says
  "second row below", 21 OPEN, 46 suites and 416 tests: **the row itself is still missing**).
- `COMMANDS.md`: "## Session 4" with sections 4.1 to 4.5 (real outputs of this session).

**EXACT NEXT ACTION (session 5), in this order:**
1. `tools/dev/import`, then `tools/dev/run_tests`. Expected: exit 0, 46 suites, 416 tests, about 28 s. If
   `test_interface_document.gd` fails it prints every line that differs between a block of ARCH 4.12/4.14
   and its script ("only in the script: ..." / "only in the document: ..."): fix the block in
   `docs/ARCHITECTURE.md` (never the script). If `test_obstacle_data.gd` or `test_movement_defaults.gd`
   fails a citation, the printed fragment must stand word for word in TD-031 of `docs/TECHNICAL_PLAN.md`.
   Other suites that read documents (`tests/hygiene`, `tests/project`, `tests/architecture`) may object to a
   long line or a layer table: fix what they print.
2. `docs/DEVELOPMENT_STATUS.md`: add the row of `01-collision-recovery` as the last row of the table under
   "## Phase 01 task log" (directly before the blank line and `## Where to look`; anchor for Edit: the end
   of the previous row `The task has not been reviewed independently yet |` followed by that heading).
   Columns: Task id | Date | What now exists | Exact verification commands | Result | Evidence path |
   Unverified items. Content: the five new classes and what they do, the tags, the rules of TD-031 in short,
   the suites (8 new in `tests/movement`: 69 tests; `tests/data/test_obstacle_data.gd`: 8), the pins of both
   runs, the tallies (no tunnelling: COMMANDS 3.2; hazard run: COMMANDS 4.2), the real final numbers of step
   1, unverified: nothing can be seen or played, step cost not measured, KI-042, plan values not tuned, gaps
   not swept, not reviewed. Correct "46 suites and 416 tests" in the paragraph above if step 1 says otherwise.
3. `docs/TESTING_GUIDE.md` section 9 (Grep the anchors, do not read the whole file): in the table of 9.1
   the row `tests/movement` becomes "18, 162" with the collision suites and the helper `hazard_kit.gd`, the
   row `tests/data` becomes "3, 22" with the shapes of `resources/obstacles`; in the table of 9.3 a row for
   `PINNED` of `tests/movement/test_hazard_run.gd` (it may change when the rules of movement, collision or
   recovery, a tunable, a shape of `resources/obstacles`, the byte layout, or the course or script of the
   run changes on purpose; re-pinned by the four steps of the free run); one sentence that the free run now
   has `PINNED_FREE_MOVEMENT` over the first 122 bytes.
4. Final `tools/dev/import` and `tools/dev/run_tests`: exit 0, under 60 s; both outputs verbatim into
   COMMANDS.md as section 5.x; update this handover; return status complete.

**Acceptance criteria:** 2 to 9 are met by suites that passed in their last runs (criterion 9 by
`test_hazard_run.gd`). 1 (tags documented: ARCH 4.14, TD-031 item 1), 10 (architecture suite) and 11
(documents, final outputs) are written but **not verified by a run**.

## SESSION 4 CHECKPOINT AT 66 % CONTEXT (older; superseded by the block above)

**All code and all suites are finished. Only documents and the final runs are open.**

State of the default run (last whole run: start of session 4, 2 expected failures; since then only
filtered runs): expected now = failures in exactly three suites, all waiting for documents:
`tests/architecture/test_interface_document.gd` (blocks of the five new classes are missing in ARCH 4.14),
`tests/data/test_movement_defaults.gd` (TD-031 row `` | `minor_hit_speed_factor` | 0.5 | ``),
`tests/data/test_obstacle_data.gd` (TD-031 rows of the five shapes and of the schedule, listed below).

**Done in `docs/ARCHITECTURE.md` (this session):** 3.3 determinism bullet; section 4 state paragraph (names
sections 4.14 and 4.15); 4.4 refinement note; 4.10 rows (cite KI-042, TD-031 item 6); 4.12 intro and the
four blocks `MovementConfig`, `MovementParams`, `MotionState`, `MovementIntegrator` (all declarations
added), the tick table (steps C to F extended) and the action table (row for a running recovery).

**EXACT NEXT ACTION, in this order:**
1. `docs/ARCHITECTURE.md`: insert before `## 5. Implementing phase of each module` the new sections
   **`### 4.14 Collision and recovery`** (five `gdscript` blocks, each with the text "Implemented by task
   `01-collision-recovery`" and **every public declaration and `_init`** of `proxy_schedule.gd`,
   `collision_proxy.gd`, `recovery_anchor.gd`, `step_report.gd`, `hazard_field.gd` as the same text; the tag
   table blocks / low / overhead / gap / major; the rules: geometry of the sweep, minor hit, major hit with
   safe placement, fall with anchors, counters R and P, protected, spent proxy, slide rule = no hold rule,
   gaps are tested at the end point of a tick and not swept, racers never block each other, the report) and
   **`### 4.15 Refinements ... by task 01-collision-recovery`** (table like 4.13: Mode/Recovery/fields
   122 -> 163 bytes; `step_on_course` beside `step`; gaps are `gap` proxies in the `HazardField` and
   `GroundProfile` stays for free movement only (TD-028 item 6 said "a course with gaps extends it");
   tags of TD-004 item 2: Phase 01 has blocks, low, overhead + gap, major). Also the comment line of the
   `GroundProfile` block in 4.12 and of `scripts/movement/ground_profile.gd` ("a course with gaps extends
   it" is no longer true on a course). Section 5: state paragraph and the row "Movement and collision"
   (state: built, gate pending, both tasks, evidence paths).
2. `docs/TECHNICAL_PLAN.md`, appended after TD-030 and before `## 3.`: **TD-031** (rules above as numbered
   items: item 3 = order of a tick, item 6 = fall and "below the surface", item 7 = no action in a
   recovery, item 9 = plan values with the row `` | `minor_hit_speed_factor` | 0.5 | ``; the shapes table
   with exactly the five rows listed in "Item 2 in progress" below, each followed by a schedule column; the
   schedule table with the six rows listed there; the limit KI-042; gaps not swept) and **TD-032**
   (cross-check of the sweep, TD-004 item 6 first part: formulas of the header of `test_sweep_cases.gd`, the
   table of the 16 cases from the values in the last bullet of "SESSION 4 PROGRESS", the no-tunnelling
   tallies of COMMANDS.md 3.2, the hazard-run pins).
3. `docs/KNOWN_ISSUES.md`: new row **KI-042** (one spent proxy: a fall, then a hit by another proxy between
   the anchor and the gap, then the same gap again; owner task `01-race-simulation`, course validation).
   `docs/DEVELOPMENT_STATUS.md`: row in "Phase 01 task log" and the counts above it.
   `docs/TESTING_GUIDE.md` section 9: the new suites and the pins of `test_hazard_run.gd` (re-pin rule).
4. `tools/dev/import`, `tools/dev/run_tests`: must be exit 0, under 60 s (expected about 28 s: 46 suites,
   416 tests). Fix what the interface-document suite prints (it names every missing line).
5. `development/autonomy/evidence/01-collision-recovery/COMMANDS.md`: append "## Session 4" with 4.1 start
   (import exit 0; run exit 1, 44 suites, 401 tests, 2 failed, `run_msec=19769`), 4.2 the three runs of
   `test_hazard_run.gd` (first course: 60 final `0019a67563479366` trace `09547bf3e8991163`, 120 final
   `6d29b9250bbe4779` trace `670bbb2b8dcf435c`, 1 fall only; second course: 60 `31bee107d8d5c87a` /
   `0f98714253da9c01`, 120 `112332197fbaee3e` / `66086fc870990487`, 2 major hits and a hazard type without
   a hit; final course: the pins and tallies of the bullet below; then the passing run `run_msec=6096`),
   4.3 `test_obstacle_data.gd` (8 tests, 2 failed for the citations, `run_msec=1614`), 4.4 the case values
   of `test_sweep_cases.gd`, 4.5 both final outputs verbatim.
6. Return status complete only if the final run is exit 0.

## SESSION 4 PROGRESS (newest first)

- Start of session 4: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 1 with exactly the two
  expected failing tests (interface document, TD-031 citation): 44 suites, 401 tests, 2 failed,
  `run_msec=19769`. Nothing else is broken. The order of work is the list "EXACT NEXT ACTION (session 4)"
  below.
- **Item 1 DONE: `tests/movement/test_hazard_run.gd` passes** (`tools/dev/run_tests --
  --filter=tests/movement/test_hazard_run`: 7 tests, 0 failed, `run_msec=6096`). Course: 64 slots of 18 m,
  pattern of 16 kinds (low, blocker, gap_wide, overhead, train_wide, gap, low_wide, blocker_major, crosser,
  tunnel, train, gap_wide, wall, overhead_wide, gap, wall_major), 45 s, seeds 20261224 (script) and
  20261225 (course). Pins: 60: final `1883f842cd6b2891` trace `563e577739c89d0b`; 120: final
  `0c0e0251c7a581f8` trace `745abe7469193600`. Tallies of the pinned run at both rates: 8 minor hits, 4
  major hits, 2 falls, 14 recoveries ended, 13 protections ended; per hazard type low 2, overhead 3,
  blocks 4, scheduled 3, gap 2; protected 1274 of 2700 ticks (60) and 2548 of 5400 (120); 492.4 m and
  493.7 m. Bytes round trip and the run goes on identically from a state halfway inside minor, major,
  fall and protection. (Earlier course variants and their printed values are in COMMANDS.md 4.2.)
- **Item 2 in progress: `tests/data/test_obstacle_data.gd`.** It cites TD-031 rows that must then stand
  in `docs/TECHNICAL_PLAN.md` exactly (the suite builds them from its table):
  `` | `low_barricade.tres` | 1 | `low` | -0.2 to 0.2 m | -1.0 to 1.0 m | 0.0 to 0.6 m | ``,
  `` | `overhead_sign.tres` | 2 | `overhead` | -0.2 to 0.2 m | -1.0 to 1.0 m | 1.0 to 3.0 m | ``,
  `` | `full_blocker.tres` | 3 | `blocks` | -0.5 to 0.5 m | -1.0 to 1.0 m | 0.0 to 3.0 m | ``,
  `` | `gap.tres` | 4 | `gap` | -2.5 to 2.5 m | -1.1 to 1.1 m | not used | ``,
  `` | `scheduled_blocker.tres` | 5 | `blocks`, `major` | -0.5 to 0.5 m | -1.0 to 1.0 m | 0.0 to 3.0 m | ``,
  and the schedule rows `` | `start_seconds` | 0.5 s | ``, `` | `travel_seconds` | 2.0 s | ``,
  `` | `delta_s` | -24.0 m | ``, `` | `delta_lateral` | 0.0 m | ``, `` | `delta_height` | 0.0 m | ``,
  `` | `returns` | true | ``. Then items 3 to 5 of the list below.
- **Item 2 DONE except the citations** (`--filter=tests/data/test_obstacle_data`: 8 tests, 2 fail only
  because TD-031 is not written). **Item 3 DONE** (IMPLEMENTED + 5 classes; layer rules list + 5, count 19).
- **Item 4 (documents) IN PROGRESS.** Done in `docs/ARCHITECTURE.md`: 3.3 bullet, section 4 state paragraph,
  4.4 refinement note, 4.10 rows (they cite **KI-042** = the one-spent-proxy limit: write that row in
  `docs/KNOWN_ISSUES.md`; they cite **section 4.14** (collision) and **4.15** (refinements): write both).
  Still open: 4.12 blocks + tick table, 4.14, 4.15, section 5; TECHNICAL_PLAN TD-031 + TD-032;
  DEVELOPMENT_STATUS; TESTING_GUIDE 9; KNOWN_ISSUES KI-042; COMMANDS.md section 4.
- Real values of the hand-computed cases (printed once by a temporary line in `test_sweep_cases.gd`, now
  removed; for TD-032): arrival 60.5 ticks (60/s) and 120.5 (120/s) in every case; near faces at 12 / 18
  m/s: rest 12.4 / 18.45 m (60/s), 12.35 / 18.375 m (120/s); scheduled 18.5 / 24.55 and 18.4 / 24.425 m;
  jump lead a = 4.0593 (60/s), 8.1164 (120/s): last safe jump tick 56 / 112; slide lead 0: last safe 60 /
  120; lane lead f*C = 5.9091 / 11.2273: last safe 54 / 109 (also scheduled); hit tick 60 / 120, share 0.5.

## STATE AT THE END OF SESSION 3 (status partial at the supervisor's 75 % message)

_This block supersedes everything below it where they differ. Trust the files on disk._

**Verified by the last runs of session 3** (outputs verbatim in COMMANDS.md section 3):
- `tools/dev/run_tests` (whole run, after the fix of the integrator): exit 1, 44 suites, 401 tests, 3
  failed, `run_msec=20177`: the two expected ones (below) and five long lines of `test_recovery.gd`.
  The lines were wrapped; then `--filter=tests/hygiene` exit 0 (7 tests) and
  `--filter=tests/movement/test_recovery` exit 0 (13 tests). **The whole run was not repeated after that.**
- New suites of session 3, all passing: `test_no_tunnelling.gd` (5), `test_slide_volume.gd` (5),
  `test_recovery.gd` (13). Free-run pins unchanged by the fix of the integrator.
- **Still failing, expected until the documents exist:** `tests/architecture/test_interface_document.gd`
  (blocks of ARCHITECTURE section 4) and `tests/data/test_movement_defaults.gd` (the fragment
  `` | `minor_hit_speed_factor` | 0.5 | `` in a TD-031 of `docs/TECHNICAL_PLAN.md`).

**One change of the rules in session 3 (document it in TD-031 and ARCHITECTURE 4.14):** a fall is declared
in the first tick that ends with the racer `AIRBORNE`, not rising, without coyote time, and at or below the
surface within `LANDING_TOLERANCE` (was: strictly below 0). So a jump that comes down where there is no
ground falls in that same tick, at every tick rate; before, rounding of the last jump sample decided
whether it fell or got one more tick and could "land" beyond the far edge.

**Acceptance criteria:** met by passing suites: 2 (hand-computed cases), 3 (lane-change hits), 4 (no
tunnelling), 5 (slide volume; rule decided: no hold rule, hit at share 0 of the first standing tick; its
documentation is open), 6 (durations; `tests/data/test_movement_defaults.gd` holds the rows, its citation
of TD-031 is open), 7 (ten quiet seconds per hazard and recovery, returning blocker), 8 (falls, anchors,
two racers). Open: 1 (documentation of the tags), 9 (pinned run with every hit type, byte round trips
inside each recovery), 10 (architecture lists), 11 (documents, final outputs).

**EXACT NEXT ACTION (session 4), in this order:**
0. `tools/dev/import`, `tools/dev/run_tests`: expect exactly the two failures named above.
1. `tests/movement/test_hazard_run.gd` (criterion 9). Plan: a course built in code from the shapes of
   `resources/obstacles/` with `placed` (ids unique; low barricades, overhead signs, full blockers minor
   and major, scheduled blockers, gaps with anchors; some as wide as the track so that no input avoids
   them); presses from a seeded script in seconds (pattern of `test_free_run.gd`: `build_script`,
   `run_once`); 40 to 60 s per run. Trace per tick: state bytes, events as s32, `report.proxy_id` and
   `report.anchor_index` as s32; hash with `SimHash`. Checks: two runs equal; `PINNED` per rate (run once,
   copy the values that the failing check prints, record them in COMMANDS.md); at least one of each of
   `HIT_MINOR`, `HIT_MAJOR`, `FELL`, `RECOVERY_ENDED`, `PROTECTION_ENDED`; for the first state inside each of
   `Recovery.MINOR`, `MAJOR` and `FALL`: `to_bytes` -> `read_from` on a new state -> equal bytes, and a second
   fixture that continues from the restored state gives the same final hash and trace as the original.
2. `tests/data/test_obstacle_data.gd`: the five files load, `problems()` empty, ids 1 to 5, tags, values
   against a table that cites TD-031; shapes against the tunables (see item 5 of the session 2 list below).
3. `tests/architecture/test_interface_document.gd` `IMPLEMENTED` += `CollisionProxy`, `ProxySchedule`,
   `RecoveryAnchor`, `StepReport`, `HazardField`; `test_layer_rules.gd`: add the five new scripts to
   `KNOWN_SIMULATION_SCRIPTS` and raise `scripts.size() >= 14` to 19.
4. Documents. `docs/ARCHITECTURE.md`: section 4 state paragraph (line 308) and 4.10 rows (Mode values,
   racer below the surface: both decided by this task); 4.12: replace the blocks of `MovementConfig`,
   `MovementParams`, `MotionState`, `MovementIntegrator` with every public declaration and `_init` of the
   scripts as the same text (the failing test prints each missing line), extend the tick table; new
   section "4.14 Collision and recovery" with the blocks of the five new classes (each starting
   "Implemented by task `01-collision-recovery`"), the tag table (blocks, low, overhead, gap, major) and
   the rules of D6 as corrected by checkpoint 2.1 and by this block; a refinement note like 4.13; section 5
   row "Movement and collision" and its state paragraph; section 1.1 if `resources/obstacles` is not
   listed; section 3.3 determinism-suite sentence. `docs/TECHNICAL_PLAN.md`, appended after TD-030: TD-031
   (collision and recovery rules; plan-value table with the row `` | `minor_hit_speed_factor` | 0.5 | ``;
   table of the five shapes; the limit of one spent proxy, below) and TD-032 (cross-check of the sweep:
   the formulas of the header of `test_sweep_cases.gd`, the cases, the no-tunnelling counts of COMMANDS.md
   3.2; TD-004 item 6, first part). `docs/DEVELOPMENT_STATUS.md`: one row in "Phase 01 task log" and the
   counts above it. `docs/TESTING_GUIDE.md` section 9: the new suites, the pins of `test_hazard_run.gd`.
   `docs/KNOWN_ISSUES.md`: the limit of one spent proxy, owner task `01-race-simulation`.
5. Final `tools/dev/import` and `tools/dev/run_tests`, both outputs verbatim into COMMANDS.md (section 4),
   run under 60 s (now 20.2 s).

## SESSION 3 PROGRESS (newest first; older than the block above)

- **WRAP-UP at the supervisor's 75 % message (status partial).** `test_recovery.gd` compiled and ran
  (`tools/dev/run_tests -- --filter=tests/movement/test_recovery`: 13 tests, 11 passed, 2 failed,
  `run_msec=4276`). The two failures and what they mean:
  1. `test_a_jump_across_a_gap_clears_it_and_one_that_lands_in_it_falls`, 60 ticks per second only:
     a jump that comes down inside the gap, less than one tick of travel before its far edge, did not
     fall: it "landed" one tick later beyond the gap (`LANDED` in tick 85). **This is a defect of
     `MovementIntegrator._advance`, not of the test:** the fall was declared only for `height < 0.0`, and
     the last sample of a jump is 0.0 or a rounding error above or below it, so the outcome depended on
     rounding (120 ticks per second fell as expected). Fix: the fall condition uses
     `state.height <= LANDING_TOLERANCE`, the same tolerance as a landing, so a racer that comes down
     where there is no ground falls in that same tick. The test then expects the fall exactly in tick
     p + N - 1.
  2. `test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once`: no minor train of the
     six variants was over the racer at the planned end of the protection. A wish of the test, not a
     rule: the check "at least one extended protection" is kept for the major trains only.
  **Both fixes were applied and re-run: `test_recovery.gd` passes with 13 tests** (see the block above).

- Start of session 3: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 1 with exactly the two expected
  failing tests (interface document, TD-031 citation); 41 suites, 378 tests, `run_msec=11223`.
- **Done: `tests/movement/test_no_tunnelling.gd`** (5 tests). 10,000 seeded cases per rate, window 0.05 s,
  one case in ten at the three limits at once (18 m/s, 0.05 m, 30 m/s). Last filtered run
  (`tools/dev/run_tests -- --filter=test_no_tunnelling`, with a temporary line that printed the tallies):
  60/s: hits 3055, misses 6945, missed 0, false hits 0, wrong moment 0, swept-only hits 165;
  120/s: hits 3225, misses 6775, missed 0, false hits 0, wrong moment 0, swept-only hits 26; suite 7.3 s.
  The temporary line is removed and the thresholds are set; **that final form has not been run yet.**
- **Done and passing: `tests/movement/test_slide_volume.gd`** (5 tests, 1.6 s;
  `tools/dev/run_tests -- --filter=tests/movement/test_slide_volume` exit 0). Decided rule: no hold rule;
  a slide that ends under an overhead proxy is hit at share 0 of the first standing tick.
- Older checkpoint (supervisor, periodic), kept for its list of what `tests/movement/test_recovery.gd`
  holds. It said "written but never run"; **that is outdated: the suite has run and passes** (13 tests).
  Its tests: pack durations in ticks; each recovery lasts R ticks and the protection P
  (generic `check_recovery`); protection extended under a long wall and a long gap; an overlapped second
  proxy never hits; presses in a recovery; ten quiet seconds per hazard and recovery (low, overhead,
  blocker, scheduled blocker, each minor and major, gap, blocker from the side); returning blocker with
  ways of half a major recovery (racer placed one lane to the left); wide train sweep; fall after the
  coyote time; anchor choice table; jump across a gap by formula; lane change into a gap; two racers.
  **Exact next action:** `tools/dev/run_tests -- --filter=tests/movement/test_recovery`, fix what it
  reports (parse errors first; then decide for each failing check whether the test or the integrator is
  wrong: the rules are in D6 below and in the checkpoint 2.1 decisions).
- **Then, in this order:** `test_hazard_run.gd` (pins per rate; write it last because a fix of the
  integrator changes the pins), `tests/data/test_obstacle_data.gd`, architecture lists
  (`IMPLEMENTED`, `KNOWN_SIMULATION_SCRIPTS`), documents (ARCH 4.12/4.14/5 and 4.10 rows, TD-031 with
  `` | `minor_hit_speed_factor` | 0.5 | ``, TD-032, DEVELOPMENT_STATUS row, TESTING_GUIDE 9), final
  `tools/dev/import` and `tools/dev/run_tests` with both outputs verbatim in COMMANDS.md (session 3).
- Known limit to record in TD-031 and KNOWN_ISSUES (not a defect of the criteria): the state remembers
  one spent proxy. A racer without input that falls into gap A, respawns behind another proxy B, is hit by
  B (spent becomes B) and then reaches A again falls again: A and B can alternate. Solid proxies never move
  a racer back, so only falls can loop. Owner: course validation of task `01-race-simulation` (no proxy
  between a gap and the anchor that serves it).
- COMMANDS.md has no section for session 3 yet: add the start-of-session outputs (import exit 0; run exit 1,
  41 suites, 378 tests, 2 failed, `run_msec=11223`), the tallies above and the final outputs.

## STATE AT THE END OF SESSION 2 (status partial at the supervisor's 77 % message; READ THIS FIRST)

_This block supersedes checkpoints 2.1 to 2.3 below where they differ. Trust the files on disk._

**Verified by the last run of session 2** (`tools/dev/run_tests`, exit 1: 41 suites, 378 tests, 3 failed,
`run_msec=11321`; `tools/dev/import` exit 0 before it):
- Code complete and compiling: `scripts/movement/{motion_state,movement_params,movement_config,
  proxy_schedule,collision_proxy,recovery_anchor,step_report,hazard_field,movement_integrator}.gd`.
- New suites that **pass**: `test_collision_proxy.gd` (16), `test_hazard_field.gd` (12),
  `test_sweep_cases.gd` (5: low, overhead, blocker, scheduled blocker at 12 and 18 m/s, both rates),
  `test_lane_change_hits.gd` (6: wall beside, major wall, thin plate, queued shift, hit in the last tick).
- Repaired suites that pass: `test_free_run.gd` (new pins **and** the old pins over the first 122 bytes of
  every state: the free movement is byte-identical to task 01-sim-core-movement), `test_motion_state_bytes.gd`
  (14), `test_movement_config.gd`, `test_movement_params.gd` (12); every older movement suite unchanged.
- One defect found and fixed by the suites: `CollisionProxy.placed()` shared its `tags` array with the shape.
- The 3 failing tests, all expected:
  1. `tests/architecture/test_interface_document.gd`: the `gdscript` blocks of ARCHITECTURE 4.12 do not
     know the new declarations yet (documents not written).
  2. `tests/data/test_movement_defaults.gd`: the fragment `` | `minor_hit_speed_factor` | 0.5 | `` must
     stand in `docs/TECHNICAL_PLAN.md` (TD-031 not written).
  3. `tests/hygiene/test_scripts.gd`: three lines of `test_lane_change_hits.gd` over 100 columns. **Fixed
     after the run (lines wrapped); not re-run.**

**Acceptance criteria:** hand-computed cases (2) and lane-change hits (3) are met by passing suites. Proxy
data and tags (1) are built and tested; their documentation is open. Everything else is open: no tunnelling
(4), slide volume test (5; the rule "hit on the first standing tick" is implemented), recovery durations and
`tests/data` for obstacles (6), 10 s runs per hazard and recovery (7), falls and anchors and two racers (8),
pinned hazard run and byte round trips inside recoveries (9), architecture suite (10), documents and final
outputs in COMMANDS.md (11).

**EXACT NEXT ACTION (session 3):**
0. `tools/dev/import`, `tools/dev/run_tests`: expect exactly failures 1 and 2 above.
1. `tests/movement/test_no_tunnelling.gd`. Per case two fixtures with the same start state
   (`MotionState.copy_from`): `course` (`set_proxies([proxy])`) and `free` (plain `step()`), no input,
   window `fx.ticks(0.1)`. Start state set directly: lane change in progress (`lane_to`, `lane_change_ticks_done`,
   `lateral` from the two centres), jump in progress (mode AIRBORNE, height = `4 * apex * (j/N) * (1 - j/N)`,
   `vertical_speed = jump_speed - j * gravity_speed_step`), or slide in progress (`mode` SLIDING,
   `low_profile`, `slide_ticks_left` r: the volume is low for the first r ticks of the window); speed and
   multiplier up to the cap, a share of the cases exactly at 18 m/s. Proxy: tag blocks, thickness from
   0.05 m (a share exactly 0.05), schedule in most cases, up to 30 m/s against the racer (a share exactly
   30). Reference per tick: `Kit.reference_entry(Kit.volume(before), Kit.volume(after), Kit.own_box(proxy,
   sim, tick), Kit.own_box(proxy, sim, tick + 1))` on the positions of `free`. Checks: zero cases whose
   first hit tick differs; `course` equals `free` before the hit; at least 10,000 cases per rate; counts of
   hits, misses, and hits with no overlap at either end of the tick (a non-swept test would miss them).
   Give the suite `get_timeout_msec`; measure the run (default run limit 60 s; now 11.3 s, of which
   `test_hazard_field.gd` is about 3 s and may be trimmed by fewer than 1500 queries).
2. `tests/movement/test_slide_volume.gd`: a long overhead proxy over the whole slide: slide in tick p, no
   hit in ticks p to p + S - 1, hit in tick p + S with `contact_fraction` 0; far face passed half a tick
   before p + S: clear; half a tick after: hit; a second slide press inside the slide buffer keeps the
   volume low in tick p + S (no hit); a jump out of the slide under the proxy is hit in that tick at 0.
3. `tests/movement/test_recovery.gd`: hit in tick t leaves `recovery_ticks_left == R`; `RECOVERY_ENDED` in
   tick t + R with `protection_ticks_left == P`; `PROTECTION_ENDED` in tick t + R + P when clear, later
   while a long proxy is overlapped (compare with `Kit.boxes_overlap`); a lane press in a recovery is
   dropped, jump and slide presses only live in their buffers; minor hit: speed times
   `minor_hit_speed_factor`. For low, overhead, blocker (head-on and from the side), scheduled blocker
   (minor and major) and gap: 10 s without input, each proxy id hits at most once, no overlap at
   `PROTECTION_ENDED` (own check), s grows and the speed is back at the base speed. Returning blocker:
   several start offsets of a ping-pong major blocker; require at least one in which it covers the crash
   place when the recovery ends and the racer is then placed in another lane. Falls: run off the edge
   (`LEFT_GROUND` in tick G, `FELL` in tick G + coyote ticks), a jump that is too short, entry from the
   side; anchors: greatest s at or behind `ground_lost_s`, other routes ignored, first of equals, none:
   placed at `ground_lost_s` in `lane_to` with `anchor_index` -1; the spent gap is crossed afterwards. Two
   racers at one place that share integrator and field: each equals its solo run byte for byte.
4. `tests/movement/test_hazard_run.gd`: seeded course with every kind (scheduled proxies, gaps, anchors)
   and seeded presses given in seconds; trace = state bytes, events as s32, report proxy id and anchor index
   per tick; two runs equal; pins per rate (the failing check prints them); at least one of each of
   `HIT_MINOR`, `HIT_MAJOR`, `FELL`, `RECOVERY_ENDED`, `PROTECTION_ENDED`; bytes round trip inside each of
   MINOR, MAJOR and FALL and the restored state goes on identically.
5. `tests/data/test_obstacle_data.gd`: the five files load, `problems()` empty, ids 1 to 5, tags, values
   against a table that cites TD-031; shapes against the tunables (low is cleared by a jump at 12 and
   18 m/s; overhead underside between sliding and standing height and passed within one slide; blocker
   taller than the apex and narrower than a lane leaves room; gap shorter than a jump at base speed;
   scheduled speed at most 30 m/s).
6. `tests/architecture/test_interface_document.gd` `IMPLEMENTED` += `CollisionProxy`, `ProxySchedule`,
   `RecoveryAnchor`, `StepReport`, `HazardField`; `test_layer_rules.gd`: the five new scripts in
   `KNOWN_SIMULATION_SCRIPTS`, `scripts.size() >= 19`.
7. Documents (D11 below, with the decisions of checkpoint 2.1): every block of ARCHITECTURE section 4
   must hold every public declaration and `_init` of its script as the same text. TECHNICAL_PLAN TD-031
   (rules, the fragment `` | `minor_hit_speed_factor` | 0.5 | ``, the table of the five shapes) and TD-032
   (the cross-check: formulas of the header of `test_sweep_cases.gd`, the cases and their result),
   DEVELOPMENT_STATUS task log row, TESTING_GUIDE section 9, ARCHITECTURE section 5 row.
8. Final `tools/dev/import` and `tools/dev/run_tests`, both outputs verbatim into COMMANDS.md.

## CHECKPOINTS OF SESSION 2 (older; superseded by the block above where they differ)

- **Checkpoint 2.3 (supervisor: context at 68 %). Everything below was written after the last test run
  and has NOT been compiled or run. The last run (checkpoint 2.1) had only the expected failures.**
  - Done and not yet run: `tests/movement/test_free_run.gd` (new `PINNED`; `PINNED_FREE_MOVEMENT` = the old
    values hashed over the first 122 bytes of each state; `run_once` builds both traces as byte arrays),
    `tests/data/test_movement_defaults.gd` (23 rows; the plan row cites TD-031, which does not exist yet).
  - New, not yet run: `resources/obstacles/{low_barricade,overhead_sign,full_blocker,gap,scheduled_blocker}.tres`
    (ids 1 to 5; boxes: low s -0.2..0.2 lateral -1..1 height 0..0.6; overhead the same with height 1..3;
    blocker s -0.5..0.5 lateral -1..1 height 0..3; gap s -2.5..2.5 lateral -1.1..1.1; scheduled blocker =
    blocker box, tags blocks + major, schedule start 0.5 s, travel 2 s, delta_s -24, returns true);
    `tests/movement/hazard_kit.gd` (helper: `box`, `shape`, `schedule`, `listed`, `own_share`, `own_box`,
    `volume`, `boxes_overlap`, `footprint_holds`, `reference_entry` = independent midpoint method);
    `tests/movement/test_collision_proxy.gd`; `tests/movement/test_hazard_field.gd`.
  - **Exact next action:** `tools/dev/import`, then `tools/dev/run_tests`; fix what the two new suites and
    the repaired ones report (expect still failing: interface document, movement defaults citation of
    TD-031, layer rules unaffected). Then write, in this order, each followed by a run:
    1. `tests/movement/test_sweep_cases.gd` (D9 formulas; shapes of `resources/obstacles` placed with
       `placed`; speeds 12 and 18 via `fx.hold_speed`; choose the fraction of t_in from 0.25/0.5/0.75 so
       that t_in and t_in minus the action lead are at least 0.15 from a whole tick).
    2. `tests/movement/test_lane_change_hits.gd` (wall beside: hit tick p + floor(f' * C), f' = free
       lateral way / lane width, contact lateral = wall face minus half racer width; both directions; a
       queued second shift into a wall two lanes over hits at p + C + floor(f' * C); per-tick lateral steps
       never exceed lane width / C).
    3. `tests/movement/test_no_tunnelling.gd` (at least 10,000 seeded cases per rate; window
       `fx.ticks(0.1)`; state set directly: mid lane change, mid jump (height = sample j of the parabola,
       vertical speed = jump speed minus j gravity steps), or sliding; minor solid proxy, thickness from
       0.05 m, schedule up to 30 m/s against the racer; compare the first hit tick with
       `Kit.reference_entry` on the positions of a second fixture that runs `step()`; require zero
       mismatches and count hits, misses and cases that meet with no overlap at either end of the tick).
    4. `tests/movement/test_slide_volume.gd`, `test_recovery.gd`, `test_hazard_run.gd` (pins per rate),
       `tests/data/test_obstacle_data.gd` (plans of each in the notes of D10 above and in this checkpoint's
       design notes: recovery durations R, protection P counted from the hit tick t: RECOVERY_ENDED in
       tick t + R, PROTECTION_ENDED in tick t + R + P when clear).
    5. `tests/architecture/test_interface_document.gd` `IMPLEMENTED` and `test_layer_rules.gd` (19 scripts),
       then the documents of D11 (ARCHITECTURE 1.1, 4.4 note, 4.10, 4.12 blocks and tick table, new 4.14,
       4.13-style note, section 5 row; TECHNICAL_PLAN TD-031 with `` | `minor_hit_speed_factor` | 0.5 | ``
       and the table of the five shapes, TD-032; DEVELOPMENT_STATUS task log row; TESTING_GUIDE section 9).
    6. Final `tools/dev/import` and `tools/dev/run_tests`, both outputs into COMMANDS.md (section 2.x),
       measure the run time (limit 60 s).
  - COMMANDS.md holds section 2.1 only (start of session 2). The run of checkpoint 2.1 (7 expected failing
    tests after the scripts were written) is described in this handover and must still be added there as a
    short note; the final outputs go in verbatim.

- **Checkpoint 2.2 (supervisor checkpoint; suite repairs in progress, NOT yet run).** Edited since 2.1,
  none of it run yet:
  - `tests/movement/test_movement_config.gd`: REJECTED rows for the five new tunables; edge values 1.0 and
    0.0 of `minor_hit_speed_factor` in the edge test.
  - `tests/movement/test_movement_params.gd`: the four new tick counts, the bounded share of speed, and
    `nearest_lane` (halfway case with a lane width of 2 m so the floats are exact).
  - `tests/movement/test_motion_state_bytes.gd`: CHANGED rows for the six new fields, `BYTE_SIZE` 163, the
    hex layout with the appended fields, `MODE_OFFSET` 48 and `RECOVERY_OFFSET` 122, pins of `RECOVERING`
    and of `Recovery`, `is_protected`, a rejected recovery byte.
- **Still to repair before the old suites are green again** (in this order):
  1. `tests/movement/test_free_run.gd`: replace `PINNED` with the values of checkpoint 2.1 below, and add
     the check that the first 122 bytes of every state still give the old values (60 final
     `561dfafe82fa13c7` trace `30befea423589cf7`; 120 final `10d5c091e793cfee` trace `08678627d3b3a8c5`):
     that proves the free movement itself did not change. Record old and new values in COMMANDS.md.
  2. `tests/data/test_movement_defaults.gd`: four pack rows and one plan row (fragments in "Facts needed"),
     `ROWS.size()` 23, the list of pack rows; the plan row needs TD-031 in `docs/TECHNICAL_PLAN.md` with
     the fragment `` | `minor_hit_speed_factor` | 0.5 | ``.
  3. `tests/architecture/test_interface_document.gd` `IMPLEMENTED` (+ `CollisionProxy`, `ProxySchedule`,
     `RecoveryAnchor`, `StepReport`, `HazardField`) and the `gdscript` blocks of ARCHITECTURE section 4
     (changed: `MovementConfig`, `MovementParams`, `MotionState`, `MovementIntegrator`; new: the five).
  4. `tests/architecture/test_layer_rules.gd`: the new scripts in `KNOWN_SIMULATION_SCRIPTS`, count 19.
  Then `tools/dev/import`, `tools/dev/run_tests`, and the output into COMMANDS.md as section 2.2.
- **After that:** the new suites of D10, the data files of D8 under `resources/obstacles/` with
  `tests/data/test_obstacle_data.gd`, the documents of D11.

- **Checkpoint 2.1 (scripts written, compiled, old suites green).** All eight scripts of the design exist
  and load: `motion_state.gd` (163 bytes, `Mode.RECOVERING`, `Recovery`, six new fields),
  `movement_params.gd` (four tick counts, `minor_hit_speed_factor`, `nearest_lane`), `proxy_schedule.gd`,
  `collision_proxy.gd`, `recovery_anchor.gd`, `step_report.gd`, `hazard_field.gd`,
  `movement_integrator.gd` (`step` and `step_on_course` share `_advance`). `tests/movement/movement_fixture.gd`
  has `set_proxies`, `hold_speed`, `anchors`, `report`. `tools/dev/import` exit 0. `tools/dev/run_tests`:
  7 failing tests, all expected (interface document, free-run pins, state bytes table, REJECTED table,
  movement defaults rows); jump, lane change, slide, speed, press and ground suites pass unchanged.
- New free-run values printed by the failing check (byte layout changed on purpose): 60 final
  `477bd7901aae55e3` trace `530a9920231b10be`; 120 final `1d1b7fcefaba5b31` trace `415ae01b6d9b0f4d`.
- Decisions that differ from the design below (the code is the truth):
  - Gaps are tested with the racer's point at the end of the tick against the footprint at `tick + 1`
    (not swept); a minor hit does **not** skip step (E) (landing still happens); the fall is not declared in
    the tick of a hit; every loss of ground (free movement too) writes `ground_lost_*`.
  - A lane change turns back on a minor hit only if the proxy stands in the target lane and not in the
    lane the racer came from. A major hit drops the lateral events of its tick.
  - Safe placement with no free lane keeps the racer's own (nearest) lane centre.
  - `HazardField` has a broad phase (proxies sorted by reach along s, `bsearch` + prefix maximum).
- **Next:** repair the five failing suites (D10), then the new suites, data files, documents.

## STATE AT THE END OF SESSION 1 (status partial at the supervisor's 83 % message)

- **Written in session 1 (not compiled, not run: no Bash command was run in this session):**
  - `scripts/movement/movement_config.gd`: four pack exports after `lane_count` (`minor_recovery_seconds`
    0.35, `major_recovery_seconds` 1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75) and
    one plan export at the end (`minor_hit_speed_factor` 0.5); all five are in the finite-number table of
    `problems()`; new range checks after the `lane_count` check (the four durations "must be positive") and
    at the end (`minor_hit_speed_factor must be 0 to 1`).
  - `resources/movement/movement_config.tres`: the five values, in the order of the script.
- **Nothing else of the task exists.** No other script, no suite, no data file under `resources/obstacles/`,
  no document was changed.
- **Expected state of the default run now (NOT verified):** import exit 0; `tools/dev/run_tests` fails in
  three suites until their tables follow: `tests/data/test_movement_defaults.gd` (five exported properties
  without a row), `tests/movement/test_movement_config.gd` (table `REJECTED` does not name the five new
  tunables) and `tests/architecture/test_interface_document.gd` (the ARCH block of `MovementConfig` lacks
  the five declarations). The free-run pins are not affected by this edit.
- Evidence: `development/autonomy/evidence/01-collision-recovery/COMMANDS.md` says that session 1 ran no
  command. Session 2 starts it with real outputs.

## EXACT NEXT ACTION

0. `tools/dev/import`, then `tools/dev/run_tests`: record both outputs in COMMANDS.md as the start of
   session 2 (expect the three failing suites named above and nothing else).
1. Write the scripts of "Design" (sections D1 to D9) in this order (`movement_config.gd` and its `.tres`
   are done): `movement_params.gd`, `motion_state.gd`, `proxy_schedule.gd`, `collision_proxy.gd`,
   `recovery_anchor.gd`, `step_report.gd`, `hazard_field.gd`, `movement_integrator.gd`.
2. `tools/dev/import`, then `tools/dev/run_tests`. Expected failures until the suites and documents follow:
   `test_motion_state_bytes.gd` (table of fields, size 122, hex layout, mode pins), `test_free_run.gd` (pins:
   the byte layout changed on purpose), `tests/data/test_movement_defaults.gd` (rows), `test_movement_config.gd`
   (table REJECTED), `test_interface_document.gd` (ARCH blocks). Everything else must stay green: the old
   `step()` must behave exactly as before.
3. Repair those suites (lists in D10), re-pin the free run by the steps of `docs/TESTING_GUIDE.md` 9.3 (record
   old and new values in COMMANDS.md; old: 60 final `561dfafe82fa13c7` trace `30befea423589cf7`; 120 final
   `10d5c091e793cfee` trace `08678627d3b3a8c5`).
4. New suites (D10), data files under `resources/obstacles/` (D8), documents (D11), evidence
   `development/autonomy/evidence/01-collision-recovery/COMMANDS.md` (every command with its real output).

## Facts needed (do not re-read the big files)

- Harness: suite = `tests/<area>/test_<name>.gd`, first line `extends "res://tests/harness/suite.gd"`; checks
  `check`, `check_eq` (int and float differ), `check_ne`, `check_near`, `check_null`, `check_not_null`,
  `check_contains`, `fail`, `skip`; `get_timeout_msec()` default 5000 per test. Helpers must not start with
  `test_`. Hygiene: tabs, at most 100 columns (tab = 4), typed declarations everywhere, snake_case files,
  import before tests when a `class_name` is added.
- Movement suites: `const Fixture := preload("res://tests/movement/movement_fixture.gd")`; loop over
  `Fixture.RATES` (60, 120); every tick count from `fx.ticks(seconds)`; waits `fx.moment()`; no literal tick
  counts (TESTING_GUIDE 9.2). Fixture has `state`, `params`, `config`, `integrator`, `tick`, `events`,
  `multiplier`, `step(pressed, held)`, `run(count)`, `run_to(tick)`, `happened(bit)`, `place(lane, at_base)`.
- `tests/architecture/test_interface_document.gd`: every `gdscript` block of ARCH section 4 of an existing
  class must hold every public declaration (and `_init`) of its script, as the same text; new classes go
  into its `IMPLEMENTED` list and get a block that says "Implemented by task `01-collision-recovery`".
  R2 allow-list: S scripts may name only `RefCounted`, `Resource`, `RandomNumberGenerator` engine classes.
- Data suites: each exported tunable needs a row `{property, value, file, clause, fragment, group}`; the
  fragment must stand verbatim in the file. Pack rows cite 01: `| Minor recovery | 0.35 s |`,
  `| Major recovery | 1.2 s |`, `| Fall recovery | 1.5 s |`, `| Recovery protection | 0.75 s, until safe if
  needed |`. Plan rows cite the new TD entry of `docs/TECHNICAL_PLAN.md` (registers end at A-047, TD-030:
  new entries are **TD-031** collision and recovery, **TD-032** the cross-check of the sweep).
  `test_movement_defaults.gd` checks `ROWS.size()` (18 today) and the exact list of pack rows; update both.
  `tests/movement/test_movement_config.gd` table `REJECTED` must name every tunable.
- Existing tick order of `MovementIntegrator.step` (TD-028): (A) slide end, (B) latch presses, (C) actions,
  (D) move, (E) lane-change end, landing, loss of ground, (F) kept presses age. Jump samples lie on the
  parabola: height after j of N air ticks = 4 * apex * (j/N) * (1 - j/N).
- Racer volume (MovementParams): `racer_width` 0.6, `racer_length` 0.6, `standing_height` 1.8,
  `sliding_height` 0.7; box centred on `s` and `lateral`, standing on `height`.

## Design (settled)

### D1 Geometry and the sweep
- Within one tick every position is linear in u in [0, 1]: the racer box moves on the straight line from its
  position before the move to its position after it (s, lateral, height); a proxy box moves from its position
  at `tick` to its position at `tick + 1`. The racer shape of a tick is fixed after step (C): low for exactly
  the slide ticks p..p+S-1, standing in tick p+S. Relative motion is linear, so the test is the slab test of
  two boxes: per axis the interval of u in which the open intervals overlap; a hit if the intersection with
  [0, 1] is not empty; entry time = its start. **Overlap is open: touching faces are not a hit.** An overlap
  that exists at u = 0 is a hit at u = 0 (a slide that ends under an overhead proxy hits on the first
  standing tick: decided, no hold rule).
- The earliest entry over all solid proxies wins; ties: lower index in the field.

### D2 Tags (`CollisionProxy`)
`blocks`, `low`, `overhead`: solid boxes (the tag names the intended action: change lane, jump, slide).
`gap`: no solid box; its footprint (s range, lateral range) has no ground. `major`: modifier of a solid, the
hit is a major impact; a solid without it is a minor hit. `problems()`: finite numbers, min < max, known
tags, exactly one of blocks/low/overhead/gap, `major` only on a solid, schedule problems.

### D3 Schedule (`ProxySchedule`, pure function of the race tick)
Fields in seconds and metres: `start_seconds`, `travel_seconds`, `delta_s`, `delta_lateral`,
`delta_height`, `returns: bool`. Converted once: `start_tick = roundi(start * rate)` (may be 0),
`travel_ticks = seconds_to_ticks(travel)`. Fraction at tick t: before start 0; one-way: min(1, (t - start) /
travel); returning (ping-pong): phase = (t - start) mod (2 * travel); phase / travel if phase <= travel else
(2 * travel - phase) / travel. Offset = fraction * delta. Turning points lie on tick boundaries, so the
motion inside every tick is linear.

### D4 State (`MotionState`, appended in this order; canonical bytes)
`Mode` gains `RECOVERING` (3): immobile on the ground (major crash, fall respawn). New
`enum Recovery { NONE, MINOR, MAJOR, FALL }`, `RECOVERY_COUNT = 4`. New fields after `slide_ticks_left`:
`recovery: Recovery` (u8), `recovery_ticks_left: int`, `protection_ticks_left: int`,
`spent_proxy_id: int = -1`, `ground_lost_proxy_id: int = -1`, `ground_lost_s: float`. `BYTE_SIZE` 163.
`is_protected()` = recovery or protection ticks left. `read_from` rejects a recovery value >= 4.

### D5 Tunables
`MovementConfig` pack group (after `lane_count`): `minor_recovery_seconds` 0.35, `major_recovery_seconds`
1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75. Plan group (end):
`minor_hit_speed_factor` 0.5 (share of the forward speed kept after a minor hit; 0 to 1). `MovementParams`:
`minor_recovery_ticks`, `major_recovery_ticks`, `fall_recovery_ticks`, `protection_ticks`,
`minor_hit_speed_factor`.

### D6 Rules of hits and recoveries
- **Protected** = `recovery_ticks_left > 0 or protection_ticks_left > 0`. A protected racer is affected by
  no proxy: no sweep, and gaps count as ground.
- **Spent proxy**: the proxy of the racer's last hit or fall (`spent_proxy_id`) never affects that racer
  again; a recovery caused by another proxy replaces it. This is the guarantee "the same proxy id hits at
  most once" (returning scheduled blocker; the gap after a respawn behind it is crossed as if it had ground).
- **Minor hit** (solid without `major`), in tick t: no position changes. Forward speed times
  `minor_hit_speed_factor`; queue, jump buffer, slide buffer and coyote time cleared; a running lane change
  **reverses** if the racer at the centre of the target lane would overlap the hit proxy laterally (swap
  from/to, done = L - done; if it completed in this tick, a full change back), otherwise it continues; a
  queued change that started in this tick is cancelled. Motion mode stays (ground, air, slide go on).
  `recovery = MINOR`, `recovery_ticks_left = minor_recovery_ticks`. While it runs no action starts (lane
  presses are dropped, jump and slide presses are kept by their buffers).
- **Major hit** (solid with `major`): the racer is put at the contact position (s and lateral at the entry
  time), height 0, speeds 0, slide off, lane change cancelled (`lane_from = lane_to =` lane nearest to the
  contact lateral), `mode = RECOVERING`, `recovery = MAJOR`, `recovery_ticks_left = major_recovery_ticks`.
  It does not move. When the recovery ends: **safe placement**: lanes in order of distance from that lane
  (ties: lower index first); the first lane whose centre gives a standing volume that overlaps no solid
  proxy and whose point is in no gap footprint at that tick; none free: stay. Lateral = that lane centre,
  `mode = GROUNDED`.
- **Fall**: ground is lost (not protected) when (a) a grounded racer's point path (s, lateral) enters the
  open footprint of an unspent gap (swept, moving gaps included) or the old `GroundProfile` has no ground at
  the end position: `LEFT_GROUND`, coyote time as before; (b) an airborne racer comes down through height 0
  where there is no ground (no landing). In both cases `ground_lost_proxy_id` = gap id (or -1) and
  `ground_lost_s` = min(s at the start of that tick, gap s_min at that tick). The **fall** is declared in
  the first tick that ends with `mode == AIRBORNE`, `height < 0`, `vertical_speed <= 0`,
  `coyote_ticks_left == 0`, and only in `step_on_course` (the old `step` keeps falling as before). Then:
  anchor = the one with the largest s among anchors with `s <= ground_lost_s` (same route; first in list
  on ties); none: s = `ground_lost_s`, lane = `lane_to`. Racer at the anchor (lane centre, height 0, speeds
  0, no lane change), `mode = RECOVERING`, `recovery = FALL`, `recovery_ticks_left = fall_recovery_ticks`,
  `spent_proxy_id` = the gap id.
- **Counters.** After the hit or fall tick t the state has `recovery_ticks_left = R`. Each later tick takes
  one off at its end; the tick in which it reaches 0 returns `RECOVERY_ENDED`, sets `recovery = NONE` (after
  the safe placement of a major) and `protection_ticks_left = P`. Each later tick takes one off; when it
  would reach 0 and the racer (end-of-tick volume against the boxes at `tick + 1`; its point against gap
  footprints; the spent proxy included) overlaps a proxy, it stays 1; else 0 with `PROTECTION_ENDED`. So R
  states are in recovery and at least P states are protected after it.
- **Order inside a tick**: A, B, C (no action while `recovery_ticks_left > 0`; RECOVERING: no move), D,
  lane-change end, then if not protected: sweep of the solids; on a hit the recovery starts and nothing else
  of E happens in this tick; otherwise E (landing, loss of ground) and the fall check; then F and the
  counters. Racers never interact: a step reads one state and the shared immutable field.

### D7 Integrator interface
New event bits: `HIT_MINOR = 1 << 7`, `HIT_MAJOR = 1 << 8`, `FELL = 1 << 9`, `RECOVERY_ENDED = 1 << 10`,
`PROTECTION_ENDED = 1 << 11`. New:
`func step_on_course(state: MotionState, input: InputFrame, speed_multiplier: float, tick: int,
hazards: HazardField, anchors: Array[RecoveryAnchor], report: StepReport) -> int`. `step()` keeps its
signature and behaviour (free movement: no proxies, no fall recovery). `StepReport` (RefCounted, plain
data, filled by the step): `tick`, `events`, `proxy_id` (-1), `contact_fraction`, `contact_s`,
`contact_lateral`, `contact_height`, `anchor_index` (-1), `clear()`.

### D8 Data
`HazardField` (RefCounted): built once from `Array[CollisionProxy]` and `SimulationConfig`; packed arrays;
methods for the box of a proxy at a tick, the first solid hit of a moving racer box, the first gap entry of
a moving point, and "overlaps any proxy". `RecoveryAnchor` (Resource): `route_id`, `s`, `lane`.
`resources/obstacles/`: `low_barricade.tres`, `overhead_sign.tres`, `full_blocker.tres`, `gap.tres`,
`scheduled_blocker.tres` (shapes at the origin of the middle lane; a test or the course places a shifted
copy: `CollisionProxy.placed(new_id, s_offset, lateral_offset)`).

### D9 Hand-computed formulas (tests derive them from the tunables; t in ticks from the start of tick 0)
Racer at constant speed v, per tick d = v * tick_seconds; front edge reaches the proxy at
t_in = (b_min - L/2 - s_start) / d (closing speed v + w for an oncoming scheduled proxy).
- Low (height hb): a = j + (hb - h_j) / (h_j+1 - h_j) with h_j < hb <= h_j+1 on the jump samples; last
  safe jump tick P = floor(t_in - a); a jump at P + 1 hits in tick floor(t_in).
- Overhead (underside between sliding and standing height): last safe slide tick P = floor(t_in); a slide
  at P + 1 hits in tick floor(t_in).
- Blocker in the racer's lane (lateral half width B, racer width W, lane width G, change ticks C): lateral
  share f = (B + W/2) / G; last safe lane press P = floor(t_in - f * C); at P + 1 the hit is in tick
  floor(t_in). Lane change into a blocker beside: hit tick p + floor(f' * C) with f' = (gap between racer
  edge and blocker edge) / G.
- Place proxies so that t_in is not near a whole tick.

### D10 Suites to write or change
Change: `tests/movement/movement_fixture.gd` (optional `hazards`, `anchors`, `report`; `step` calls
`step_on_course` when hazards are set), `test_motion_state_bytes.gd` (table, size 163, hex, pins of Mode and
Recovery), `test_free_run.gd` (re-pin), `test_movement_params.gd` (new ticks), `test_movement_config.gd`
(REJECTED rows), `tests/data/test_movement_defaults.gd` (rows, counts),
`tests/architecture/test_interface_document.gd` (IMPLEMENTED), `test_layer_rules.gd` (known scripts).
New in `tests/movement`: `test_collision_proxy.gd`, `test_hazard_field.gd`, `test_sweep_cases.gd`
(hand-computed, 12 and 18 m/s, both rates), `test_lane_change_hits.gd`, `test_no_tunnelling.gd` (at least
10,000 seeded cases per rate against a reference that tests box overlap at the midpoints between the sorted
critical times), `test_slide_volume.gd`, `test_recovery.gd`, `test_hazard_run.gd` (pinned per rate, every
hit type; bytes round trip inside each recovery; two overlapping racers). New `tests/data/test_obstacle_data.gd`.

### D11 Documents
ARCH: section 1.1 (`resources/obstacles` exists), 3.3 if a class is added to the allow-list (none planned),
4.4 note (Mode), 4.10 rows (Mode values, racer below the surface: decided), 4.12 blocks of the four changed
classes and the tick table, new 4.14 "Collision and recovery" (blocks of the five new classes, tag table,
rules of D6), 4.13-style refinement note, section 5 row "Movement and collision". TECHNICAL_PLAN: TD-031
(decisions of D1 to D7 with the plan-value table row `` | `minor_hit_speed_factor` | 0.5 | ``), TD-032
(cross-check of the sweep against hand-computed cases: TD-004 item 6, first part), append only.
DEVELOPMENT_STATUS: one row in "Phase 01 task log" and the counts paragraph above it. TESTING_GUIDE:
section 9 (new suites, pins). KNOWN_ISSUES: only if something stays open.

## Not verified yet
Everything: no code of this task exists.
