# Handover: 03-rail-grinding

## Goal
Rails, GrindState, grind hop, rail transfers, technical connectors, rewards rail grind 10 and perfect route
transition 20 (docs/plans/PHASE_03.md section 4.4; row C3 of 4.2), snapshot version 7, data suite, FLOW_SYSTEM.md
extension, KI-072 closed. Evidence: development/autonomy/evidence/03-rail-grinding/ (COMMANDS.md, RAIL_WINDOWS.md).

## SESSION 8 PROGRESS (newest last) - READ THIS FIRST
- Steps 1 and 2 of the list below are DONE. Grep `MUTATION` over scripts/, tests/, resources/: no match.
  `tools/dev/import` exit 0, no error line. `tools/dev/run_tests -- --filter=tests/hygiene/` exit 0
  `tests=7 failed=0` (3851 ms). **THE FULL RUN: `tools/dev/run_tests` exit 0, `TESTS_HELD files=73 changed=0`,
  `TESTS_LONG held_back=17 included=0`, `TESTS_DURATION run_msec=58373 since_engine_start_msec=58594`,
  `TESTS_INFO passed=963 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=132 tests=963
  failed=0`** (rail suites: defaults 129 ms, field 1, entry 69, grinding 317, rewards 145, snapshots 191,
  validation 13; hygiene 3455). No script, test or resource was edited in session 8 before or after it.
- LEFT after that run (documents only, none is read by a test: docs/KNOWN_ISSUES.md, docs/DEVELOPMENT_STATUS.md,
  evidence COMMANDS.md): steps 3, 4, 5 of the list below with `run_msec=58373`; then step 6 and return complete.
- Step 3 DONE: docs/KNOWN_ISSUES.md has `run_msec=58373` in the head paragraph, in the rows of KI-066 of
  sections C (a new bold sentence before "The register of section I is the present one") and I, and in the row
  of section J. They cite `EV/03-rail-grinding/COMMANDS.md` sections 2.1, 6 and 8: **COMMANDS.md must get
  section 6 = session 6 (the two full runs) and section 8 = the final runs of session 8.**
- ALSO RUN in session 8 on the same tree (no file under scripts/, tests/, resources/ edited):
  the tool `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd --
  --out=development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md` exit 0, `RAIL_WINDOWS_SUMMARY rows=12
  holds=12`, the 12 rows equal to those of session 5; **the long run `tools/dev/run_tests -- --long` exit 0,
  `TESTS_LONG held_back=0 included=17`, `TESTS_DURATION run_msec=100138`, `TESTS_INFO passed=980 skipped=0
  engine_warnings=0`, `TESTS_SUMMARY suites=132 tests=980 failed=0`** (the first long run of the task: no
  long-only pin needed a re-pin).
- SUPERVISOR CHECKPOINT (session 8, 66 % context). **EVERY STEP OF THE LIST IS DONE; THE TASK IS COMPLETE.**
  - Step 4 DONE: docs/DEVELOPMENT_STATUS.md has the row of `03-rail-grinding` (last row of "## Phase 03 task
    log", before `## Where to look`), with `run_msec` 55897 before and 58373 after, the long run and the tool.
  - ALSO WRITTEN in docs/TESTING_GUIDE.md (they were missing): the head note "_Updated by task
    `03-rail-grinding` ..._" (**RL** = this task's COMMANDS.md), the time note at the end of the time notes of
    section 1 (58373 ms, margin about 1.6 s, the next task must make room first), the header note of section 9.
  - Step 5 DONE: evidence COMMANDS.md holds sections 1 to 8 (1.3 moved under section 1; 3, 4, 5, 7 = the
    tables of the session files; 6 = the notes of session 6, marked as notes; 8 = the final runs of session 8
    as printed, with 8.9 "Not run, not verified"). RAIL_WINDOWS.md is the output of the run of session 8.
  - Step 6 DONE, after the last edit of a document under docs/: `tools/dev/run_tests --
    --filter=tests/data/` exit 0 `suites=8 tests=57 failed=0`; `-- --filter=tests/architecture/` exit 0
    `suites=3 tests=32 failed=0`; `tools/dev/import` exit 0, no error line (the last command of the session).
  - NO file under scripts/, tests/ or resources/ was edited in session 8. The tests read only
    docs/ARCHITECTURE.md, docs/TECHNICAL_PLAN.md and docs/FLOW_SYSTEM.md, none edited in session 8.
  - A READING of scripts/flow/grind_judge.gd (whole) and of the rail part of
    scripts/movement/movement_integrator.gd was begun after the steps: no defect found. ONE QUESTION LEFT
    UNCHECKED when the checkpoint came (not a known defect): a snap ends a lane change of the ground in its
    last quarter without `LANE_CHANGE_COMPLETED`; whether a Powerstep skid of that lane change (E held;
    `SkillActionValidator` lines 367 to 420, `FlowEconomy`, TD-049) goes on correctly on the rail is driven by
    no suite. It is named in the structured output as unverified.
- SUPERVISOR CHECKPOINT 2 (session 8, periodic). Since the checkpoint above: the unchecked question is
  written as one sentence at the head of the row of KI-075 in docs/KNOWN_ISSUES.md ("**Not checked: a snap
  out of a Powerstep lane change.**") and as the last bullet of COMMANDS.md section 8.9 (no suite reads either
  file). That bullet says `tools/dev/import` was run once more after it: that run is the one command still
  to make (expected exit 0, no error line; if it prints an error, nothing but documents changed since the
  last green import, so look at the two edited files only).
- DONE: that `tools/dev/import` ran: exit 0, no error line (the last command of session 8).
- EXACT NEXT ACTION: return the structured output with status complete (session 8 does that now). Nothing
  else is open for the build. If a later session is opened by a review finding: read only this block and the
  finding.

## STATE AT THE END OF SESSION 7 (returned partial on the supervisor's wrap-up at 76 % context)
**What is left is small: three test commands, three document pieces, one evidence merge.** Commands and
outcomes of session 7: evidence `session7_commands.md`.
- THE TREE: every script is as the design says. The mutation that session 6 left in
  scripts/flow/grind_judge.gd is reverted, and so are the six bite-run mutations of session 7; grep `MUTATION`
  over scripts/, tests/, resources/ gave no match after the last one. `tools/dev/import` exit 0 (last command
  of session 7, after the last test edit).
- TESTS: two tests were added in session 7 (tests/race/test_rail_rewards.gd now 10 tests,
  tests/movement/test_rail_field.gd now 5), each green alone. **NOT RUN after those edits: tests/hygiene and
  the full run.** The last full runs are those of session 6 (58278 and 58145 ms, 132 suites, 961 tests,
  failed=0). Expected now: `TESTS_SUMMARY suites=132 tests=963 failed=0`, `run_msec` under 60000.
- DOCUMENTS FINISHED: docs/FLOW_SYSTEM.md (head with the cues of `02-flow-audio-cues`, sections 0, 1, 8, 9,
  10, 12, 13, 16.4, 19 and the new section 20; KI-072 closed there); docs/TESTING_GUIDE.md (9.1 rail suites
  and `rail_kit.gd`, 9.3 the re-pin tables with every old and new value, 9.4 the data suite, 9.6 the tool);
  docs/KNOWN_ISSUES.md except the KI-066 sentence (head paragraph with the count 6 / 9 / 36 / 24 = 75
  entries, KI-072 moved to section E and RESOLVED in section I, the KI-073 sentence, the new KI-075, the row
  of section J); docs/ARCHITECTURE.md and docs/TECHNICAL_PLAN.md TD-058 (sessions 5 and 6).
- EXACT NEXT ACTION (session 8), in this order:
  1. `tools/dev/run_tests -- --filter=tests/hygiene/` (expect `tests=7 failed=0`; if a line of the two edited
     test files is over 100 columns, break it without changing a check).
  2. ONE full `tools/dev/run_tests` (about 20k tokens of output). Expect `suites=132 tests=963 failed=0`,
     `engine_warnings=0`; record `run_msec` (limit 60000; 58278 and 58145 before the two new tests, which add
     about 35 ms).
  3. **PARTLY DONE at the very end of session 7:** the row of KI-066 in section I of docs/KNOWN_ISSUES.md HAS
     its sentence of this task ("Task `03-rail-grinding` (2026-12-30) added seven rail suites ... 58278 and
     58145 with them ..."); it ends "Two tests were added after those runs (963 tests); the default run with
     them was not made in the session that wrote this sentence (`EV/03-rail-grinding/session7_commands.md`
     section 6; section J)." REPLACE that last sentence with the `run_msec` of step 2 and COMMANDS.md as its
     evidence. The head paragraph and the row of section J name section I only, so the row of section C may
     stay as it is. What follows is the first wording of this step, kept for the anchors:
     docs/KNOWN_ISSUES.md, KI-066: one sentence with the run times of this task (55897 before it; 58278 and
     58145 with the seven rail suites at 961 tests; the run of step 2 at 963 tests; under the rule of 60 s
     and above the deferred target of 50 s; still OPEN) in its row of section C (anchor: the text "55706,
     56112, 55815, 55916 and 55596 with them (125 suites, 911 tests" of the sentence of `03-route-graph`; add
     after that sentence) and in its row of section I (anchor: "(`EV/03-route-graph/COMMANDS.md`; section
     J)."). Use Grep with `-o` and a short pattern to find the anchors: the rows are thousands of characters
     long.
  4. docs/DEVELOPMENT_STATUS.md: one row for `03-rail-grinding` after the row of `03-route-graph` in the table
     "## Phase 03 task log" (the last row of the file, near line 528). Columns: Task id | Date | What now
     exists | Exact verification commands | Result | Evidence path | Unverified items. Content: what exists
     (TD-058 in short: rails as data, `GrindState` and snapshot version 7, the snap, the ride at the cap, the
     grind hop first in the priority, the transfer window, exits, rail grind 10 and perfect route transition
     20 through the ledger and the caps, three event types, the checks, seven suites with 52 tests
     (5 + 9 + 11 + 10 + 6 + 5 + 6), the tool, the documents, KI-072 closed, KI-075 opened); commands
     (`tools/dev/import`; `tools/dev/run_tests`; the filters `tests/race/test_rail`,
     `tests/movement/test_rail_field.gd`, `tests/hygiene/`, `tests/architecture/`; the tool command); result
     (`run_msec` before 55897 with 125 suites and 911 tests; after: the run of step 2; `RAIL_WINDOWS_SUMMARY
     rows=12 holds=12`; six bite runs; 44 hashes re-pinned, finish ticks, fractions and `MotionState` pins
     unchanged; the mutation found and reverted); evidence (`EV/03-rail-grinding/COMMANDS.md`,
     `RAIL_WINDOWS.md`, `repin_first_run.txt`, `session7_commands.md`); unverified (KI-075 items; KI-007; the
     task not reviewed yet).
  5. Evidence COMMANDS.md: append "## 3." to "## 8." after its section 2: one section per session 3 to 7 that
     names its file (`session3_commands.md`, `session4_commands.md`, `session5_commands.md`; session 6 has no
     file: its facts are in the block "SESSION 6 PROGRESS" below; `session7_commands.md`) with the summary
     lines, and a last section with the final runs of session 8 (the last lines of the full run as printed).
     Note the misplaced "### 1.3" at the end of the present file: leave it or move it under section 1.
  6. After the last document edit: `tools/dev/run_tests -- --filter=tests/data/` and `--
     --filter=tests/architecture/` (the suites that read docs/TECHNICAL_PLAN.md and docs/ARCHITECTURE.md),
     each expected `failed=0`. Then return complete with the `run_msec` of step 2.
- ACCEPTANCE STATUS: criteria 1 to 4: green suites (session 6 full runs; the rail suites again in session 7
  after the revert); criterion 5: data suite green, the re-pin list with old and new values is in
  docs/TESTING_GUIDE.md 9.3, the regression anchor held in the runs of session 6; criterion 6:
  docs/FLOW_SYSTEM.md done and KI-072 closed, import exit 0; **the final full run with `run_msec` is owed**.

## SESSION 7 PROGRESS (newest last; the block above is the summary)
- FOUND AND REVERTED: session 6 ended inside a bite run and left a mutation in the tree:
  scripts/flow/grind_judge.gd `_close_open` called `_decide_rail(...)  # MUTATION` (it paid an undecided exit
  after a fall). Reverted to `_record_rail(tick, slot, grind.exit_rail_id, reason, flow, grind.entry_tick)`.
  Grep `MUTATION` over scripts/, tests/, resources/: no match left. The two full runs of session 6 (58278 and
  58145 ms, failed=0) were made BEFORE that mutation; a run after the revert is still owed.
- BITE RUNS DONE (evidence `session7_commands.md`): the five mutations of the plan (entry `>` to `>=`,
  transfer `<` to `<=`, crossing `>=` to `>`, the `GRINDING` test of the launch press, pay in `_close_open`)
  each made its suite fail and each is reverted; the four places were read and hold the right operator; grep
  `MUTATION`: no match; `tools/dev/run_tests -- --filter=tests/race/test_rail` exit 0 `suites=5 tests=40
  failed=0`; `--filter=tests/movement/test_rail_field.gd` exit 0 `tests=4 failed=0`.
- docs/FLOW_SYSTEM.md DONE: the head (a paragraph that names the 14 cue keys of `02-flow-audio-cues` and a
  paragraph for this task; the State paragraph), sections 0 (row "The rails"), 1 (steps d, f, h), 8 (sizes
  451/512/1889, version 7, the renamed tests), 9 (the three event types, 26 types), 10 (outcomes `rail_grind`
  and `route_transition`), 12 (two rows, "32 pack values", a paragraph on the rail data), 13 (the row of
  `02-flow-audio-cues` marked done = KI-072; a Phase 03 table), 16.4 (the grind hop first) and the NEW section
  20 (20.1 to 20.12).
- NEW TEST (10th of tests/race/test_rail_rewards.gd):
  `test_a_hop_during_a_transfer_pays_the_rail_at_its_landing_and_not_the_transfer` (record `not_cleared`, the
  rail paid at the landing, a later transfer is the first payment). Green alone (`tests=10 failed=0`, 216 to
  222 ms); bite run 6 (pay the transfer at the hop) made it fail; reverted; grep `MUTATION`: no match.
  The suite count is now 132 suites, 962 tests (961 before this test).
- SUPERVISOR CHECKPOINT (session 7, 65 % context). EXACT STATE:
  - Code: no script under scripts/ differs from the end of session 6 except the reverted mutation (every
    bite-run mutation is reverted; grep `MUTATION` over scripts/, tests/, resources/: no match).
  - SECOND NEW TEST (5th of tests/movement/test_rail_field.gd):
    `test_a_rail_of_a_branch_lies_on_a_lane_of_its_route_and_takes_a_racer_of_that_route` (a rail on route 1
    with two lanes: its line, `entry` by route). Green alone: `tools/dev/run_tests --
    --filter=tests/movement/test_rail_field.gd` exit 0 `tests=5 failed=0`, 24 ms. Expected totals of the
    full run now: **132 suites, 963 tests** (961 at the end of session 6).
  - NOT RUN since the two test edits: tests/hygiene (line lengths of the two edited test files were counted by
    hand: at most 99 columns) and the full run.
  - docs/KNOWN_ISSUES.md PARTLY DONE: the KI-072 row is moved from section D to the end of the table of
    section E (resolved, with what was done), section D has a sentence for it, its row of section I reads
    RESOLVED. STILL TO WRITE there: (a) a head paragraph "_Updated by task `03-rail-grinding` on 2026-12-30
    ..._" after the paragraph of `03-route-graph` (it ends "(KI-074)._"), with the count **6 BLOCKED, 9
    UNVERIFIED, 36 OPEN, 24 resolved: 75 entries** (KI-072 closed, KI-075 opened); (b) one sentence at the end
    of the description of KI-073 (section C): rails, transfers and technical connectors may lie on any route
    (TD-058; `RailField` takes the lane count of each route, unit test above), skill opportunities and marked
    launches still on route 0 only, no race suite rides a rail on a branch: stays OPEN; (c) a NEW row KI-075
    in section C after the row of KI-074 (columns: ID, Issue, Description, Impact, Status, What unblocks it,
    Owning phase): what of the rails is not proven or not built: three judge paths that no suite drives
    (`GRIND_LOST` -> `hit`; `finished` for a racer on a rail or in a transfer: both unreachable on a course
    that passes the checks; `not_cleared` for a second technical connector before the landing: the fixture has
    one), no race rides a rail on a branch, rails are on no played course (greybox has none) until
    `03-segment-templates`, not drawn / no callout / no cue until `03-route-visuals-camera`,
    `03-traversal-feedback`, `03-traversal-audio-cues`, Powerstep on a tagged route transition not built, the
    plan values untested by a person (KI-007); OPEN; Phase 03; (d) KI-066: one sentence in its rows of
    sections C and I with the run times (55897 before the task; 58278 and 58145 with the seven rail suites at
    961 tests; the final run of this session); (e) a row of section J for this task (Opened KI-075, Closed
    KI-072, Changed KI-066 and KI-073, Evidence).
  - docs/FLOW_SYSTEM.md section 20.11 still says "`tests/movement/test_rail_field.gd` (4 tests)": change to
    5 tests and name the branch test; section 20.12 and KI-075 say that no race rides a rail on a branch.
- SUPERVISOR CHECKPOINT 2 (session 7). DONE SINCE THE CHECKPOINT ABOVE:
  - docs/KNOWN_ISSUES.md: items (a), (b), (c) and (e) of the list above are WRITTEN (head paragraph with the
    count 6 / 9 / 36 / 24 = 75 entries, the KI-073 sentence, the new row KI-075 in section C, the row of
    section J). OPEN there: only (d), the KI-066 sentence in its rows of sections C and I, which needs the
    `run_msec` of the final run.
  - docs/FLOW_SYSTEM.md: section 20.11 names 5 tests of test_rail_field.gd and 10 of test_rail_rewards.gd;
    section 20.12 has the bullet "no race rides a rail on a branch". The file is FINISHED.
  - docs/TESTING_GUIDE.md: section 9.1 has the rail suites (after `test_route_skills.gd`) and the bullet of
    `rail_kit.gd` with the bite runs; section 9.3 has "The re-pin of task `03-rail-grinding`": the table of
    the pinned facts (sizes 395/456/1665 -> 451/512/1889, version 6 -> 7, 23 -> 26 event types, `MODE_COUNT`
    4 -> 5, the `StepReport` fields, 37 -> 39 rows / 30 -> 32 pack values) and the table of the 44 hash
    values, old and new. OPEN there: a paragraph in section 9.4 for tests/data/test_rail_defaults.gd (after
    the paragraph of `tests/data/test_course_data.gd`, which ends "`tests/race/test_course_safe_options.gd`.")
    and a paragraph at the end of section 9.6 (before `### 9.7`) for the tool tests/race/rail_windows_tool.gd.
- NEXT, in this order: finish docs/TESTING_GUIDE.md (9.4, 9.6); then steps (4) to (7) of the list below
  (DEVELOPMENT_STATUS row; COMMANDS.md; import, hygiene, ONE full run; the run time into KI-066, COMMANDS.md,
  TESTING_GUIDE 9.1 and DEVELOPMENT_STATUS; return complete). Steps (1) and (2) below are done.
- (the list of the first checkpoint:) (1) finish docs/KNOWN_ISSUES.md as listed; (2) the 20.11 line of docs/FLOW_SYSTEM.md;
  (3) docs/TESTING_GUIDE.md: the seven new suites with their test counts (test_rail_field 5, test_rail_entry
  9, test_rail_grinding 11, test_rail_rewards 10, test_rail_snapshots 6, test_rail_validation 5,
  test_rail_defaults 6), the tool tests/race/rail_windows_tool.gd, and in section 9.3 the re-pin table of
  version 7 with every old and new value from evidence `repin_first_run.txt` (44 hash values in five suites,
  sizes 395/456/1665 -> 451/512/1889, version 6 -> 7, 23 -> 26 event types; no finish tick, fraction or
  `MotionState` pin changed); (4) docs/DEVELOPMENT_STATUS.md: one row of the "Phase 03 task log" (the table
  near line 516; model: the row of `03-route-graph`); (5) evidence COMMANDS.md: append sections for sessions
  3 to 7 (point to `session3_commands.md`, `session4_commands.md`, `session5_commands.md`,
  `session7_commands.md`, with the summary lines of each; session 6: the two full runs 58278 and 58145 ms
  from this handover); (6) `tools/dev/import`, `tools/dev/run_tests -- --filter=tests/hygiene/`, then ONE
  full `tools/dev/run_tests` (expect `suites=132 tests=963 failed=0`, `run_msec` under 60000) and write its
  last lines into COMMANDS.md, KI-066, TESTING_GUIDE and DEVELOPMENT_STATUS; (7) return complete.

## SESSION 6 PROGRESS (newest last; the numbered list "EXACT NEXT ACTION (session 6)" below is the plan)
- Step 1 DONE: `tools/dev/import` exit 0; hygiene failed on three lines of 101 columns in
  tests/race/rail_windows_tool.gd (121, 123, 136), re-wrapped without changing the text, then
  `tools/dev/run_tests -- --filter=tests/hygiene/` exit 0 `tests=7 failed=0`;
  `tools/dev/run_tests -- --filter=tests/race/` exit 0 `suites=18 tests=145 failed=0` (run_msec 23394).
- Step 2 DONE: docs/ARCHITECTURE.md section 4.27 (table of what a rail adds to the step, the five blocks
  GrindRail, RailTransfer, GrindState, RailField, GrindJudge, the judge's order, "One tick of one racer
  since this task", the table of changed classes), the `RaceSetup` paragraph of 4.6, the state text and the
  rows "Movement and collision", "Race", "FLOW and skills" of section 5; the five names appended to
  `IMPLEMENTED`. `tools/dev/run_tests -- --filter=tests/architecture/` exit 0 `suites=3 tests=32 failed=0`.
- Step 3, the runs, DONE: full `tools/dev/run_tests` twice, both exit 0 with
  `TESTS_SUMMARY suites=132 tests=961 failed=0`, `engine_warnings=0`: **`run_msec=58278`** then
  **`run_msec=58145`** (limit 60000; before the task 55897 with 125 suites and 911 tests). The second run
  confirms every re-pinned value (TESTING_GUIDE 9.3). New suites in the run: test_rail_defaults 118/124 ms,
  test_rail_field 1, test_rail_entry 66/74, test_rail_grinding 341/323, test_rail_rewards 128/134,
  test_rail_snapshots 177/191, test_rail_validation 14; hygiene 3448/3429 (before 2966).
- NEXT: bite runs (step 3), then steps 4, 5 of the plan below. Each full run prints about 20k tokens:
  use filtered runs while working and ONE full run at the end.

## STATE AT THE END OF SESSION 5 (returned partial on the supervisor's wrap-up at 75 % context) - READ THIS FIRST
Commands and outcomes of session 5: evidence `session5_commands.md` (merge it with `session3_commands.md` and
`session4_commands.md` into COMMANDS.md). No script under scripts/ changed in session 5.
- DONE AND GREEN in session 5 (each run alone): hygiene after the 11 line breaks (`tests=7 failed=0`);
  tests/data/test_rail_defaults.gd (NEW, 6 tests, 126 ms, `failed=0`); the tool tests/race/rail_windows_tool.gd
  (NEW) with evidence RAIL_WINDOWS.md (`RAIL_WINDOWS_SUMMARY rows=12 holds=12`, exit 0);
  tests/architecture/test_interface_document.gd (`tests=6 failed=0`) after the ARCH blocks of the EXISTING
  classes were made equal to the scripts: RacerState, RaceSimulation, MotionState, MovementIntegrator,
  StepReport, RaceEvents, RaceCourse, FlowConfig, FlowChange, SkillActionValidator, RouteConnector.
- DONE, a document: `### TD-058` in docs/TECHNICAL_PLAN.md (after TD-057: 13 decision items, the table of the
  9 plan values that the data suite cites, alternatives, consequences, status, links). It names KI-075 (to
  be opened), docs/FLOW_SYSTEM.md section 20 and ARCH section 4.27 (both still to be written).
- NOT RUN: the full `tools/dev/run_tests` (`run_msec` after the task is still unknown; before: 55897 ms);
  `tools/dev/import` and hygiene after the two new files; tests/race/ after the line breaks of the rail suites.
- ACCEPTANCE STATUS: criteria 1 to 4 have green suites from session 4 (to be confirmed by the full run);
  criterion 5: data suite DONE, TD table DONE, the re-pin list in docs/TESTING_GUIDE.md 9.3 is OPEN; criterion
  6 (docs/FLOW_SYSTEM.md, KI-072, full run under 60 s) is OPEN.
- EXACT NEXT ACTION (session 6), in this order:
  1. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/hygiene/` (the two new files must stay inside
     100 columns); `tools/dev/run_tests -- --filter=tests/race/` (expect `suites=18 tests=145 failed=0`).
  2. ARCH section 4.27, written directly before `## 5. Implementing phase of each module` of
     docs/ARCHITECTURE.md (after the table that ends section 4.26). Model: section 4.26 (a paragraph of the
     rules, the `gdscript` blocks, "One tick of one racer since this task", a table "What the task changed in
     classes of earlier sections"). One block each for GrindRail, RailTransfer, GrindState, RailField and
     GrindJudge: `class_name`, `extends`, a comment that holds "Implemented by task `03-rail-grinding`", then
     EVERY public declaration of the script and its `_init`, in the words of the script (get them with one
     Grep per file: `^(func|static func|const|var|@export|enum|signal) ` and leave out the names that start
     with `_` other than `_init`; a declaration that runs over two lines in the script may do so in the
     block). Append the five names to `IMPLEMENTED` of tests/architecture/test_interface_document.gd. Add the
     rows of the new files to the module table of section 5 (look at how `route_network.gd` is listed). Then
     `tools/dev/run_tests -- --filter=tests/architecture/` (expect failed=0; the layer scan of
     tests/architecture/test_layer_rules.gd passed in the full run of session 3).
  3. Full `tools/dev/run_tests` (expect failed=0; record `run_msec`, limit 60000), a second run to confirm
     the pins (TESTING_GUIDE 9.3), bite runs as listed in step 6 of the plan below (mutate, see the suite
     fail, revert, grep that no mutation is left).
  4. Documents (step 7 of the plan below): docs/FLOW_SYSTEM.md (new section 20 "Rails and route transitions"
     from TD-058 items 3 to 11 and the blocks "RULES OF THE JUDGE AS WRITTEN" and "DESIGN DECIDED" below; the
     header names the audio cues of 02-flow-audio-cues and the row of that task in its section 13 is marked
     done = KI-072 closed); docs/KNOWN_ISSUES.md (KI-072 closed; KI-073: say what TD-058 lifted; new KI-075:
     no test drives `GRIND_LOST`, the judge's `not_cleared` and `finished` on a rail; rails are not drawn and
     have no audio until the presentation tasks; Powerstep on a tagged route transition is not built);
     docs/TESTING_GUIDE.md (the seven new suites, the 9.3 re-pin table from `repin_first_run.txt`: 44 hash
     values, the sizes 395/456/1665 -> 451/512/1889, version 6 -> 7, 23 -> 26 event types; the tool);
     docs/DEVELOPMENT_STATUS.md (one row of the "Phase 03 task log"); evidence COMMANDS.md (merge the three
     session files; RAIL_WINDOWS.md is final unless the tool is re-run).
  5. Final `tools/dev/import` and full `tools/dev/run_tests`; return complete only with failed=0 and
     `run_msec` under 60000 recorded.
- Facts found in session 5 that the documents need: the entry window by a jump on to a rail 0.8 m high is
  the band ticks 28 to 33 of a jump at 60 ticks/s (55 to 66 at 120); take-offs that snap fill 5.0 m at 12 m/s
  and 5.5 m at 18 m/s at 60 ticks/s (5.1 m and 5.65 m at 120); `RaceEvents` has 26 types; a restore drops the
  records of the skill log from the restored tick on (the tool uses that to judge each press alone).

## SESSION 5 CHECKPOINT (supervisor, 65 % context; superseded by the block above)
- Steps 1 to 4 of the session 5 plan were done at this point; the ARCH blocks followed (see above).

## SESSION 5 PROGRESS (newest first; the numbered list of "EXACT NEXT ACTION (session 5)" below is the plan)
- Step 1 DONE: the 11 long lines are broken (one test renamed to `..._ends_off_a_rail`), `tools/dev/import`
  exit 0, `tools/dev/run_tests -- --filter=tests/hygiene/` exit 0 `suites=1 tests=7 failed=0`.
- Step 2 DONE: `### TD-058` is written in docs/TECHNICAL_PLAN.md (after TD-057; 13 decision items, the table of
  the 9 plan values, alternatives, consequences, status, links).
- Step 3 DONE: tests/data/test_rail_defaults.gd, 6 tests; `tools/dev/run_tests --
  --filter=tests/data/test_rail_defaults.gd` exit 0, `tests=6 failed=0`, 108 ms (run BEFORE the last edit of the
  file, which added `_band_ticks` and the check "the press window of a rail entry is at least the trick
  window": re-run it).
- Step 4 DONE: tests/race/rail_windows_tool.gd; `tools/dev/godot --headless -s
  res://tests/race/rail_windows_tool.gd -- --out=development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md`
  exit 0, `RAIL_WINDOWS_SUMMARY rows=12 holds=12` (entry: 25/18 take-off ticks at 60, 51/38 at 120 for 12/18
  m/s; transfer: 27/18 and 54/36 press ticks; technical connector: 18 and 36 take-off ticks).
- NEXT: step 5 (ARCH blocks; `tools/dev/run_tests -- --filter=tests/architecture/test_interface_document.gd`
  prints every difference), 6 (full run, second run, bite runs), 7 (documents: FLOW_SYSTEM.md section 20 +
  KI-072, KNOWN_ISSUES KI-075, TESTING_GUIDE, DEVELOPMENT_STATUS, COMMANDS.md merged).

## STATE AT THE END OF SESSION 4 (returned partial on the supervisor's wrap-up at 76 % context)
**READ THIS BLOCK FIRST; every block below is history.** Commands and outcomes of session 4: evidence
`session4_commands.md` (merge it and `session3_commands.md` into COMMANDS.md).
- LAST RUNS: `tools/dev/run_tests -- --filter=tests/race/` exit 0, `suites=18 tests=145 failed=0`
  (run_msec 22986). `tools/dev/run_tests -- --filter=tests/hygiene/` exit 1: **11 lines over 100 columns in
  the new test files, NOT FIXED**: tests/race/test_rail_grinding.gd lines 39, 87, 162, 239, 245, 255;
  tests/race/test_rail_snapshots.gd line 186; tests/race/test_rail_validation.gd lines 65, 87, 168, 204
  (each 101 to 103 columns; a tab counts as 4). The full `tools/dev/run_tests` was NOT run in session 4:
  `run_msec` after the task is unknown (before the task 55897 ms; the six rail suites add about 1.05 s).
- GREEN SUITES ON DISK: tests/movement/test_rail_field.gd (4 tests), tests/race/test_rail_entry.gd (9, 155 ms),
  test_rail_grinding.gd (11, 395 ms), test_rail_rewards.gd (9, 182 ms), test_rail_snapshots.gd (6, 246 ms),
  test_rail_validation.gd (5, 46 ms). What each proves: `session4_commands.md`, last section. The kit
  tests/race/rail_kit.gd gained `jump_snap_ticks`, `put_before_rail_a`, `play_line`, `play_window`, `replay`,
  `event_texts`, `HOP_S`, `LINE_LIMIT_TICKS`.
- CODE CHANGES of session 4: (1) doc comment of `RaceSimulation.restore` re-wrapped (long line);
  (2) the three new event types stand in the order `transfer_started`, `grind_ended`, `grind_started` in
  `FlowChange.Kind`, `RaceEvents.ORDER` and `FLOW_TYPES` (a completed transfer publishes "left A" before "came
  on to B"); tests/race/test_race_events.gd follows. Every document must name them in this order.
  `tools/dev/import` was not re-run after (2); the filtered runs loaded the scripts with `engine_warnings=0`.
- STILL FAILING (expected): tests/architecture/test_interface_document.gd until the ARCH blocks are updated.
- EXACT NEXT ACTION (session 5), in this order:
  1. Fix the 11 long lines (break the line; do not change a check), `tools/dev/import`, then
     `tools/dev/run_tests -- --filter=tests/hygiene/` (expect failed=0).
  2. docs/TECHNICAL_PLAN.md: write `### TD-058 ...` directly after the Links bullet of TD-057 (it ends near
     line 3423, before `## 3. Technical approach per phase`). Form of an entry: the heading, an italic
     paragraph "_Appended by task `03-rail-grinding` on 2026-12-30 (...)_", then the bullets `**Context.**`,
     `**Decision.**` (numbered), `**Alternatives.**`, `**Consequences.**`, `**Links.**`. It holds a table of
     the plan values with exactly these rows (the data suite cites them): `` | `entry_s_tolerance_m` | 2.0 | ``,
     `` | `entry_lateral_tolerance_m` | 0.55 | ``, `` | `entry_height_tolerance_m` | 0.3 | ``,
     `` | `min_entry_speed_mps` | 9.0 | ``, `` | `speed_cap_mps` | 18.0 | ``, `` | `required_clearance_m` | 1.8 | ``,
     `` | `window_seconds` | 0.3 | ``, `` | `transition_window_seconds` | 0.3 | ``, `` | `RAIL_CLEARANCE_M` | 1.0 | ``
     plus a reason column (reasons: block "REASONS OF THE PLAN VALUES" below; decisions to record: "DECISIONS
     MADE WHILE CODING" and "DESIGN DECIDED" below, the event order of session 4, and "a grind that ended in a
     fall leaves the id unpaid; a later clean grind of that rail is its first payment").
  3. tests/data/test_rail_defaults.gd (pattern tests/data/test_flow_defaults.gd; helper
     `preload("res://tests/data/default_table.gd")`: `table_problems(rows)`, `value_problems(resource, rows)`,
     `citation_problems(rows)`, `exported_properties(resource)` -> property name to export group). Rows with
     the keys property, value, file (`res://docs/TECHNICAL_PLAN.md`), clause "TD-058", fragment (the table row),
     group "not pack values". Check `GrindRail.new()`, `GrindRail.create(...)`, `RailTransfer.new()`,
     `RouteConnector.new()` against their rows; that every export of the group "Plan values (TD-058), not pack
     values" of the three classes has a row and every other export is outside that group (do NOT use
     `coverage_problems`: it wants a row for the authored exports too); `RaceCourse.RAIL_CLEARANCE_M == 1.0`;
     and the relations of the reasons against the loaded data (`Kit.load_movement()`: lateral tolerance = lane
     width / 4, clearance = standing height, cap = speed cap, min entry speed = 0.75 x base speed; windows =
     `FlowConfig.trick_window_seconds`). The FLOW values 10 and 20 are already rows of test_flow_defaults.gd.
     GDScript trap met in session 4: a typed constant of nested array literals does not hold packed arrays;
     build such lists in a function.
  4. Tool tests/race/rail_windows_tool.gd -> evidence RAIL_WINDOWS.md. Pattern tests/flow/windows_tool.gd:
     `extends SceneTree`, `_initialize()`, `const UserArgsScript := preload("res://scripts/app/user_args.gd")`,
     `UserArgsScript.new(OS.get_cmdline_user_args())`, `get_text("out")`, `unknown_names(PackedStringArray(
     ["out"]))`, lines joined into the file with `FileAccess.open(out_path, FileAccess.WRITE)`, a
     `RAIL_WINDOWS_SUMMARY rows=%d holds=%d` line, `quit(0 if all hold else 1)`, 2 for bad arguments. Run:
     `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd --
     --out=development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md`. Rows per rate (60, 120) and speed
     (12, 18): the entry window of rail A for a jump in take-off ticks (first and last take-off tick that
     snaps, found by stepping `Rails.put_on_ground` + JUMP_CONTEXT from a sweep of start positions one tick
     apart, and the tick before and after that do not), the transfer window in ticks (first and last press
     tick that starts the transfer for a racer that rides from before 50 m, and the ticks beside), the window
     of the technical connector (take-off `N - 1` ticks before the crossing paid, `N` not; N =
     `seconds_to_ticks(0.3)`), each confirmed by the race. The hygiene suite must not see a tool as a suite
     (look at how tests/flow/windows_tool.gd is treated before naming the file).
  5. ARCH (docs/ARCHITECTURE.md section 4): make tests/architecture/test_interface_document.gd pass (read the
     test first: it compares the `gdscript` blocks with the public declarations of every class in its
     `IMPLEMENTED` list). Blocks to refresh: RacerState, RaceSimulation, MotionState, MovementIntegrator,
     StepReport, RaceEvents, RaceCourse, RaceSetup, FlowConfig, FlowChange, SkillActionValidator, LaunchJudge,
     RouteConnector; new section 4.27 with GrindRail, RailTransfer, GrindState, RailField, GrindJudge.
  6. Full `tools/dev/run_tests` (expect failed=0; record `run_msec`, limit 60000), a second run to confirm the
     pins (TESTING_GUIDE 9.3), bite runs: for example `RailField.entry` `>` to `>=` on the s tolerance,
     `RailField.transfer` `<` to `<=`, `GrindJudge._judge_crossing` `>=` to `>`, drop the `GRINDING` test of the
     launch press in `RaceSimulation.step`, pay in `_close_open`; see the suite fail, revert, grep that no
     mutation is left.
  7. Documents: docs/FLOW_SYSTEM.md (new section 20 "Rails and route transitions" with the rules as built:
     blocks "RULES OF THE JUDGE AS WRITTEN" and "DESIGN DECIDED" below; header names the audio cues of
     02-flow-audio-cues and the row of that task in section 13 is marked done = KI-072 closed),
     docs/KNOWN_ISSUES.md (KI-072 closed; new KI-075 for what stays open, see below), docs/TESTING_GUIDE.md
     (suites, 9.3 re-pin table from `repin_first_run.txt`, the tool), docs/DEVELOPMENT_STATUS.md row,
     evidence COMMANDS.md (merge sessions 3 and 4) and RAIL_WINDOWS.md; final `tools/dev/import` and full run.
- OPEN, to do if the budget allows, else record in KI-075: no test drives `GRIND_LOST` (a hit on a rail; a
  valid course cannot make it: test `MovementIntegrator` alone with `RailField` + `HazardField.new(proxies,
  config)`, proxies from tests/movement/hazard_kit.gd `box(id, tags, [s_min, s_max, lateral_min, lateral_max,
  height_min, height_max])` with `CollisionProxy.TAG_BLOCKS`/`TAG_MAJOR`), nor the judge's `not_cleared`
  (second technical connector, hop inside a transfer) and `finished` for a racer still on a rail; rails are
  not drawn and have no audio until the presentation task; Powerstep on a tagged route transition is not built.
- ACCEPTANCE STATUS: criteria 1 to 4 have green suites (hygiene lines aside); criterion 5 (data suite, TD
  table, re-pin list in the documents) and criterion 6 (FLOW_SYSTEM.md, KI-072, full run under 60 s) are OPEN.

## SESSION 4 WORKING NOTES (superseded by the block above)
- `tools/dev/import` exit 0. Hygiene: one more long line fixed (race_simulation.gd:403, doc comment of
  `restore`); hygiene NOT re-run yet after that fix.
- tests/race/test_rail_entry.gd DONE: 9 tests, 166 ms, `failed=0` (`tools/dev/run_tests --
  --filter=tests/race/test_rail_entry.gd`): s, lateral, height and speed boundaries 1e-9 inside/outside through
  the race at both rates and speeds, natural jump entry on A, lane-change entry on C, the no-snap cases.
- tests/race/test_rail_grinding.gd DONE: 11 tests, 398 ms, `failed=0`. tests/race/test_rail_rewards.gd DONE:
  9 tests, 193 ms, `failed=0`. Kit gained `jump_snap_ticks`, `put_before_rail_a`, `play_line`, `event_texts`.
- CODE CHANGE of session 4: the three new event types now stand in the order `transfer_started`,
  `grind_ended`, `grind_started` in `FlowChange.Kind`, `RaceEvents.ORDER` and `FLOW_TYPES` (a completed
  transfer reads "left A, came on to B"); tests/race/test_race_events.gd follows. Documents must say this order.
- CHECKPOINT 2 (supervisor, 66 % context, session 4). EXACT STATE:
  - GREEN, each run alone with `tools/dev/run_tests -- --filter=<file>`: tests/movement/test_rail_field.gd
    (4 tests), tests/race/test_rail_entry.gd (9 tests, 166 ms), test_rail_grinding.gd (11 tests, 398 ms),
    test_rail_rewards.gd (9 tests, 193 ms), test_rail_validation.gd (5 tests, 54 ms, after two wrong TEST
    cases were corrected).
  - WRITTEN, NOT RUN YET: tests/race/test_rail_snapshots.gd (6 tests: `GrindState` bytes, `read_from`
    refusals, `_grind_belongs` refusals, version 6 refused, a course without rails, replay + restore at three
    stops of `Rails.play_window`). It holds one statement to DELETE before the first run: the line
    `check_eq(simulation.snapshot().slice(4), ...) if false else check(true)` in
    `test_restore_refuses_a_grind_that_does_not_fit_the_course_or_the_motion` (a slip; the next test covers
    "a refused restore leaves the race as it was"). Kit gained `play_window`, `replay`, `HOP_S`.
  - NOT RUN YET in session 4: the full `tools/dev/run_tests` (`run_msec` after the task unknown), tests/hygiene
    after the last long-line fix, tests/race/test_race_events.gd after the reorder of the three event types.
- NEXT, in this order:
  1. Delete that line, run test_rail_snapshots.gd, fix what fails.
  2. tests/data/test_rail_defaults.gd (pattern tests/data/test_flow_defaults.gd + default_table.gd): rows for
     the six plan values of `GrindRail`, `RailTransfer.window_seconds`,
     `RouteConnector.transition_window_seconds`, `RaceCourse.RAIL_CLEARANCE_M`; each cites a TD-058 table row
     such as "| `entry_s_tolerance_m` | 2.0 |", so TD-058 in docs/TECHNICAL_PLAN.md must be written with
     exactly those rows (values and reasons: block "REASONS OF THE PLAN VALUES" below).
  3. Tool tests/race/rail_windows_tool.gd -> evidence RAIL_WINDOWS.md (pattern tests/flow/windows_tool.gd; run
     `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=<file>`).
  4. ARCH: docs/ARCHITECTURE.md section 4 blocks must equal the public declarations (failing test:
     tests/architecture/test_interface_document.gd; classes listed under "STILL FAILING" below + new section
     4.27 + `IMPLEMENTED`).
  5. Full `tools/dev/run_tests` (expect failed=0, `run_msec` < 60000), a second confirming run, bite runs
     (mutate, see the suite fail, revert).
  6. Documents: TD-058, docs/FLOW_SYSTEM.md section 20 + header/section 13 for KI-072, KNOWN_ISSUES (KI-072
     closed), TESTING_GUIDE, DEVELOPMENT_STATUS, COMMANDS.md merged with session3_commands.md.

## STATE AT THE END OF SESSION 3 (returned partial on the supervisor's wrap-up at 76 % context)
**READ THIS FIRST.** The tree compiles. The full run is NOT green yet: tests/architecture/
test_interface_document.gd fails until the ARCH blocks are updated (expected); everything else that was run
is green. Commands and outcomes of session 3: evidence `session3_commands.md` (merge it into COMMANDS.md).
- ON DISK AND GREEN: tests/movement/test_rail_field.gd (4 tests, 21 ms: entry rule at every exact boundary and
  1e-9 outside, transfer window, profile, lookups); tests/race/rail_kit.gd (the fixture, valid at both rates
  and speeds, also `build(true, 10.0)`); tests/race/test_rail_entry.gd (2 tests, 77 ms: the fixture has no
  problem; route entry on rail C with `grind_started`/`route`). Both suites: `failed=0`.
- NOT RE-RUN after their fix: tests/hygiene (two long lines fixed: rail_transfer.gd:5, race_simulation.gd:401).
- EXACT NEXT ACTION (session 4), in this order:
  1. `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/hygiene/` (expect failed=0).
  2. Extend tests/race/test_rail_entry.gd with the boundary test through the race (method in "TEST METHOD
     DECIDED" below: crafted states with `Rails.put_in_air`, 1e-9 inside snaps with `grind_started`/`jump`,
     1e-9 outside does not; speed cases with `Rails.make_race(rate, speed, null, 9.0 / speed)`), the no-snap
     cases (rising, sliding, recovering, below the surface, lane change away, on the ground under rail A), the
     natural jump entry on rail A and the lane-change entry on rail C (first move k with
     `2.2 x (1 - k / lane_change_ticks) <= 0.55`).
  3. Write tests/race/test_rail_grinding.gd, test_rail_rewards.gd, test_rail_validation.gd,
     test_rail_snapshots.gd (restore refusals of `_grind_belongs` and of `GrindState.read_from`, replay of a
     window with a grind, a transfer and a hop: equal bytes; no second payment after respawn, restore, replay =
     row C3), tests/data/test_rail_defaults.gd (pattern: tests/data/test_flow_defaults.gd + default_table.gd),
     and the tool tests/race/rail_windows_tool.gd -> evidence RAIL_WINDOWS.md. Contents of each: "Tests and
     evidence planned" below and the scenario list in this block. Keep the suites tiny (budget: run_msec was
     55897 ms before the task, limit 60000).
  4. ARCH: update the blocks named under "STILL FAILING" + section 4.27 + `IMPLEMENTED`; full run green;
     second confirming run of the pins; bite runs.
  5. Step F documents (TD-058, FLOW_SYSTEM.md section 20 + KI-072 closed, KNOWN_ISSUES, TESTING_GUIDE,
     DEVELOPMENT_STATUS, COMMANDS.md, RAIL_WINDOWS.md), final import + full run, `run_msec` under 60000.
- SCENARIOS DECIDED for the grinding and reward suites (fixture ids: rails 701/702/703, transfer 711,
  transition 721):
  - lane input on a rail outside a transfer: `snapshot()` equal to an idle twin (LANE_LEFT on A; any lane press
    on B); LANE_RIGHT on A outside the window: motion equal, one record `route_transition`/`outside_window`.
  - transfer window on the start-of-tick `s`: 50 - 1e-9 missed, 50 starts, `50 + 18 x 0.3 - 1e-9` starts,
    `50 + 18 x 0.3` missed; after `lane_change_ticks` ticks: `grind.rail_id` 702, events `grind_ended`
    (701, `transfer`), `grind_started` (702, `transfer`), `perfect_action` 701 `rail_grind` and 711
    `route_transition`; a second lane press during the transfer is dropped.
  - grind hop: `grind_ended` (701, `hop`), AIRBORNE, `jump_buffer_ticks_left` 0; landing pays 701.
  - priority: see "Priority test" below (crafted GRINDING + open launch 501; `LaunchState` fields
    `launch_id, take_off_tick, contact_tick, trick_tick, landing_tick, missed_tick`; windows from
    `FlowConfig.trick_window_seconds` 0.3, `landing_window_seconds` 0.15, launch offset 0.05 s).
  - exits: C ends on the ground (paid in the tick of `grind_ended`/`completed`); A ends 0.8 m up (paid at the
    landing); hop from B so that it comes down at 92 m: `fell`, racer at the anchor (86 m, lane 3), stage 1,
    record `rail_grind`/`fell`, nothing paid; with `build(true)` the racer that leaves A at its end meets the
    blocker at 82 m before it lands: record `hit`.
  - gate 0 (60 m) is crossed while grinding on A: `checkpoint_passed` 1, still GRINDING; a hop over the gate
    counts it too.
  - cap: `build(false, 10.0)`: after the snap on A `forward_speed <= 10` and each tick moves `10 x dt`.
  - rewards: first clean grind pays 10 at combo 0 (record `granted`, `flow_change` 10); the same rail again:
    `duplicate`; transfer pays 10 + 20; at combo 6 (x3) the transition pays `min(60, 40) = 40` (group cap);
    technical fork from lane 4: take-off at crossing tick - (N - 1) paid, at crossing tick - N
    `outside_window` (N = `seconds_to_ticks(0.3)`), on the ground `not_airborne`; from lane 3 with the landing
    at 6 m of the branch (gap 3.5 to 8.5 m): `fell`.

## STATE (SESSION 3, working notes; the block above is the summary)
- Step C DONE and compiled (`tools/dev/import` exit 0): `SkillActionValidator` owns the `GrindJudge` (`_init`
  with `rails, transfers, connectors`; `judges_rails`, `has_rail`, `rail_route`, `transfer_rail`,
  `has_transition`, `transition_ticks`, `after_grind`, `finish_grind`, `grind_changes`); `LaunchJudge` treats
  `GRIND_STARTED` like `LANDED` (`_land(..., on_rail)`: trick paid, landing `not_eligible`, no penalty);
  `RaceSimulation`: `_grinds`, rail field to the integrator, JUMP_CONTEXT of a GRINDING racer is not offered to
  the launch windows, `after_grind` after `after_launch`, `finish_grind` at the finish, `_grind_belongs` in
  `restore` (a GRINDING racer with an OPEN LAUNCH is accepted on purpose: the priority test needs that state);
  greybox_course.tres (`rails = []`, `rail_transfers = []`) + `LAYOUT_PROPERTIES`.
- Step D re-pins DONE (old/new values: evidence `repin_first_run.txt`): 28 pins of
  tests/race/test_recorded_scripts.gd, 4 of test_race_determinism.gd, 2 of tests/app/test_scripted_race_runs.gd,
  2 of tests/flow/test_recovery_with_flow.gd, 8 of test_skilled_vs_safe.gd; tests/flow/test_flow_state.gd
  (sizes 451/512/1889, version 7, layouts 1 to 6 refused), tests/race/test_route_snapshots.gd (version 7,
  layouts 5 and 6 refused), tests/race/test_race_events.gd (26 types). No finish tick or fraction changed.
  After that: tests/app, tests/flow, tests/data green in the full run; hygiene fixed (two long lines).
- STILL FAILING until done: tests/architecture/test_interface_document.gd (ARCH blocks of RacerState,
  RaceSimulation, MotionState, MovementIntegrator, StepReport, RaceEvents?, RaceCourse, FlowConfig, FlowChange,
  SkillActionValidator, RouteConnector + new section 4.27 with GrindRail, RailTransfer, GrindState, RailField,
  GrindJudge + `IMPLEMENTED`). A second confirming run of the re-pinned suites is still owed (TESTING_GUIDE 9.3).
- NEXT: Step E (fixture tests/race/rail_kit.gd + suites + tool), then ARCH, then Step F documents.
- CHECKPOINT (supervisor, 67 % context, session 3): nothing of Step E is on disk yet. Last commands:
  `tools/dev/import` exit 0 (after Step C); `tools/dev/run_tests` exit 1 with ONLY
  tests/architecture/test_interface_document.gd and two hygiene long lines failing (both long lines fixed
  afterwards, not re-run yet); `tools/dev/run_tests -- --filter=tests/hygiene/` showed exactly those two lines.
- CHECKPOINT 2 (session 3): tests/race/rail_kit.gd IS WRITTEN (not yet compiled or run): `build(blocker,
  rail_cap)`, `make_setup`, `make_race(rate, speed, course, scale)`, `lane_center`, `stage_at`, `racer`,
  `put_on_ground`, `put_in_air`, `put_on_rail`, `set_flow`, `step`, `step_until`, `tagged`, `records`,
  `reasons`, `air_ticks`, and the constants of the fixture. NEXT ACTION: write
  tests/movement/test_rail_field.gd, then tests/race/test_rail_entry.gd, test_rail_grinding.gd,
  test_rail_rewards.gd, test_rail_validation.gd, test_rail_snapshots.gd, tests/data/test_rail_defaults.gd (check
  how tests/run_all.gd finds suites: by folder scan, so a new file is picked up), run each with
  `tools/dev/run_tests -- --filter=<file>`, then ARCH blocks, then the documents (Step F).
  FLOW facts for the reward assertions: a skill grant pays base x the tier of its group (combo before it 0 to 2:
  x1, 3 to 5: x2, 6 to 8: x3, 9 to 11: x4, 12+: x5), at most `group_cap_flow` 40 per group, clipped at the
  meter (100); the first grant of a group steps the combo. A crash halves the meter and resets the combo.
- FIXTURE DECIDED for tests/race/rail_kit.gd (model: tests/race/route_kit.gd; `Kit.load_open_course(
  [60, 120], 180)`, countdown 0.5 s, 5 lanes, route length 220):
  - rail A id 701 group 701 lane 1, 30 to 80, 0.8 m (`GrindRail.create(701, 701, 0, 1, 30, 80, 32, 0.8)`),
    entry volume 30 to 34; gate 0 (60 m) lies inside it;
  - rail B id 702 group 702 lane 2, 40 to 100, 0.8 m, entry 42; transfer 711 group 711 A to B at 50 m
    (window 50 to 55.4 m: `RailTransfer.create(711, 711, 701, 702, 50)`);
  - a gap row at 92 m `"..G.."` (89.5 to 94.5 m, lane 2, under rail B) with anchor `(0, 86, lane 3)`; a
    racer that hops off B so that it comes down at 92 m falls (hop start = 92 - speed x air time of a hop
    from 0.8 m, counted in ticks with `gravity_height_step`/`gravity_speed_step`);
  - rail C id 703 group 703 lane 0, 150 to 170, height 0 (route entry from the ground, ends on the ground);
  - branch route 1: `CourseRoute.create(32.0, 2, [1], [10.0])`, fork `RouteConnector.create(FORK, 0, 110, 1,
    0, [3, 4], [0, 1])` with `technical = true`, `transition_id = 721`, `transition_group_id = 721`; merge
    `create(MERGE, 1, 32, 0, 142, [0, 1], [3, 4])`; a gap row on the branch at 6 m `"G."` (3.5 to 8.5 m,
    lane 0) with anchor `(1, 2.0, lane 1)` (every branch needs an anchor; every gap one at or behind it;
    anchors and rails keep 1 m from connector ends: `RouteGraph.CONNECTOR_CLEARANCE_M`);
  - a marked launch for the priority test only (see tests/flow/launch_kit.gd `fixture()` lines 56 to 86 for
    how a `LaunchRamp` + `LaunchOpportunity` + `SkillOpportunitySet` are built): lanes [4], away from the
    rails, the gap and the fork (for example ramp 8 to 12 m, landing surface up to 24 m).
- TEST METHOD DECIDED: boundary values of `RailField.entry` exactly on the pure function
  (tests/movement/test_rail_field.gd: each boundary included, 1e-9 outside refused); through the race with
  crafted states (`Kit.read_state`/`Kit.write_state`), one tick each, 1e-9 inside snaps and 1e-9 outside does
  not, at 60/120 ticks/s and 12/18 m/s: s (both ends of the volume: `s0 = bound - speed x tick_seconds`),
  lateral (racer off its lane centre by the tolerance, `lane_from == lane_to == lane`), height (airborne
  state, `vertical_speed <= 0`: end height at H + tol, start height at H - tol), speed (`forward_speed` 9.0
  with `RaceSetup.speed_scales = [9.0 / base]` so the speed is steady; 9.0 - 1e-9 does not snap). No snap
  when rising, sliding, recovering, below the surface, or changing lane away from the rail.
  Priority test: a crafted state GRINDING on rail A WITH an open launch whose two windows are open: press 1
  hops (launch untouched), press 2 in the air is taken by the landing window, press 3 by the trick window,
  press 4 is a `duplicate` record and reaches the movement (one action per press).
- Facts for the tests: `RailField.entry` snaps when `start_height >= H - tol and height <= H + tol`,
  `vertical_speed <= 0`, `start_height >= 0`, `lane_to == rail lane`, `forward_speed >= min` (all after the
  move, `start_height` before it); snap only in mode GROUNDED/AIRBORNE, no hit in the tick,
  `recovery_ticks_left <= 0`, no ROUTE_CHANGED. Transfer window is tested on `s` at the START of the tick:
  `at_s <= s < at_s + cap x 0.3`. Events of a completed transfer in one tick: `grind_started` (B, `transfer`)
  is published before `grind_ended` (A, `transfer`) because events follow `RaceEvents.ORDER` by type.
  Elevated designated end: AIRBORNE with coyote time; landing pays the rail (`completed` then `granted`).

## STATE OF SESSION 2 (history: returned partial on the supervisor's wrap-up at 75 % context)
**THE TREE COMPILES (`tools/dev/import` exit 0, no error line) BUT THE FULL TEST RUN IS EXPECTED TO FAIL and was
NOT run after the code changes.** Last runs: `tools/dev/import` exit 0; `tools/dev/run_tests --
--filter=tests/movement/` exit 0, `suites=20 tests=173 failed=0` (free-run and hazard-run pins hold). Evidence:
COMMANDS.md section 2 (written). No new suite exists; no acceptance criterion is met yet.
- `run_msec` BEFORE the task (unchanged tree, HEAD 9935af8, `tools/dev/run_tests`, exit 0): **55897 ms**,
  `TESTS_SUMMARY suites=125 tests=911 failed=0`. About 4.1 s are left for the new suites: keep them tiny.
- WRITTEN in session 2 (all compile: `tools/dev/import` exit 0 after Step A + B, it registered GrindRail,
  GrindState, RailField, RailTransfer):
  - Step A DONE: `scripts/movement/grind_rail.gd` (`ACTION_CODE` 7, `create`, `profile_at`, `height_at`,
    `height_range`, `problems(lane_count, route_length)`), `rail_transfer.gd` (`ACTION_CODE` 8, `create`,
    `window_length(cap)`, `problems(from, to)`), `grind_state.gd` (7 x s64 = `BYTES` 56, `EXIT_NONE/END/HOP`,
    `is_grinding`, `is_idle`, `clear`, `copy_from`, `write_to`, `read_from`), `rail_field.gd` (`entry`,
    `transfer`, `missed_transfer`, lookups, `transfer_opens_at`/`transfer_closes_at`/`transfer_direction_at`).
  - Step B DONE: `MotionState.Mode.GRINDING` (`MODE_COUNT` 5); `StepReport.rail_id`, `transfer_id`, `airborne`;
    `MovementIntegrator`: bits `GRIND_STARTED 1<<14` to `TRANSFER_MISSED 1<<20`, `_init(params, network, rails)`,
    `get_rails()`, `step_on_course(..., ground, grind)`, `_move_forward(state, multiplier, speed_cap)`, `_snap`,
    `_hop`, `_lose_rail`, `_release_rail`, `_press_transfer`, `_rail_height`, `_ride`.
    `tools/dev/run_tests -- --filter=tests/movement/`: 20 suites, 173 tests, failed=1: the one failure was the
    field list of `StepReport` in tests/movement/test_collision_proxy.gd, edited AFTER that run (the three new
    fields added; + `GRINDING == 4` in test_motion_state_bytes.gd). **Free-run and hazard-run pins held.**
    Re-run of tests/movement/ after those two test edits: NOT yet done.
  - Step C PARTLY: `RouteConnector` (`technical`, `transition_id`, `transition_group_id`,
    `transition_window_seconds`, `transition_problems()`); `RaceCourse` (`rails`, `rail_transfers`,
    `RAIL_CLEARANCE_M`, `build_rail_field()`, `rail_of(id)`, `_rail_problems`, `_reward_id_problems`,
    `_rail_clearance_problems`, called at the end of `problems()`); `RacerState.grind` (copy, write, read, after
    `launch`); `FlowChange.Kind` + `GRIND_STARTED, GRIND_ENDED, TRANSFER_STARTED`.
  - Step C, second checkpoint, ALSO WRITTEN (not compiled or run yet since the last `tools/dev/import`):
    `RaceSetup._rail_problems` (called from `problems()`); `RaceEvents` (`GRIND_STARTED`, `GRIND_ENDED`,
    `TRANSFER_STARTED` in `ORDER` and `FLOW_TYPES`, doc lines); `FlowConfig.rail_grind_flow` 10 and
    `route_transition_flow` 20 (+ `_launch_problems` refuses negative ones), resources/flow/flow_config.tres
    (two lines), tests/data/test_flow_defaults.gd (two rows, 37 -> 39 rows, 30 -> 32 pack values, the test
    renamed `test_the_pack_values_are_the_thirty_two_of_01`, two negative cases).
  - Step C, third checkpoint, ALSO WRITTEN (compiled by the last import; NOT called by anything yet):
    `scripts/flow/grind_judge.gd` = class `GrindJudge`:
    `_init(rails: Array[GrindRail], transfers: Array[RailTransfer], connectors: Array[RouteConnector], params,
    economy, simulation, race_id)`; `is_active()`; `has_rail(id)`; `rail_route(id)` (-1 if none);
    `transfer_rail(transfer_id)` (the rail it leaves, or NONE); `has_transition(id)`; `transition_ticks(index)`;
    `changes()`; `after_movement(tick, slot, grind, flow, motion, bits, report, racing)`;
    `finish(tick, slot, grind, flow)`; tags `TAG_JUMP/ROUTE/TRANSFER/COMPLETED/HOP/LEFT/RIGHT`.
    `SkillActionValidator`: ONLY the four constants `OUTCOME_RAIL_GRIND`, `OUTCOME_ROUTE_TRANSITION`,
    `REASON_FELL`, `REASON_NOT_AIRBORNE` (it does not own a judge yet). `RaceSimulation`: ONLY
    `SNAPSHOT_VERSION = 7` with its comment (no wiring, no restore check, the doc of `restore` still says
    "versions 1 to 5"). `GrindState.read_from`: the rule is now `(entry_tick == NONE) == (rail_id == NONE and
    exit_rail_id == NONE)` (the entry tick is kept while the exit from a rail is undecided: it is the
    `start_tick` of the record at the landing).
- NOT WRITTEN YET: the validator hooks (it must build and own the `GrindJudge`), `LaunchJudge` (GRIND_STARTED
  like LANDED, never eligible), `RaceSimulation` (wiring, priority, restore checks), greybox .tres +
  `LAYOUT_PROPERTIES`, re-pins, ARCH blocks, every new suite, the tool, every document.
- RULES OF THE JUDGE AS WRITTEN (for the tests and for FLOW_SYSTEM.md section 20): per tick (1) a
  `JUMP_STARTED` or `GRIND_HOPPED` sets `jump_tick`; (2) what an earlier tick left open (`exit_rail_id`,
  `transition_id`) closes with `fell` (FELL) or `hit` (HIT_*) of this tick, or is paid by `LANDED` or
  `GRIND_STARTED` without harm; (3) rail events: `GRIND_STARTED` -> event `grind_started` (`jump` if
  `report.airborne`, else `route`); `TRANSFER_STARTED` -> event `transfer_started` (`left`/`right`);
  `TRANSFER_MISSED` -> record `route_transition`/`outside_window` (no event); `GRIND_TRANSFERRED` -> event
  `grind_ended`/`transfer`, the rail left is paid, the transfer is paid, event `grind_started`/`transfer`;
  `GRIND_HOPPED` -> `grind_ended`/`hop`, a running transfer gets `not_cleared`, then the exit is undecided (or
  `hit`/`fell` if the same tick harmed); `GRIND_ENDED` -> `grind_ended`/`completed`, paid at once if the mode is
  GROUNDED, else the exit is undecided; `GRIND_LOST` -> `grind_ended`/`minor` or `major`, record `hit` (and `hit`
  for a running transfer); (4) `ROUTE_CHANGED` over a technical connector (racing only): harm -> `hit`/`fell`;
  `not report.airborne` -> `not_airborne`; `jump_tick == NONE or tick - jump_tick >= window ticks` ->
  `outside_window`; `LANDED` in the same tick -> paid; else `transition_id` = its id (an older open one gets
  `not_cleared`). `finish`: the open exit and transition, the rail that the racer is still on and its running
  transfer each get `finished`. A racer with `racing == false` only keeps `entry_tick` in step.
  Record: outcome `rail_grind` or `route_transition`, `opportunity_id` = the id, `start_tick` = entry tick of
  the grind / first tick of the transfer (`tick - lane_change_ticks + 1`) / take-off tick, action codes 7 and 8,
  grant through `FlowEconomy.grant` as `RewardGroup.Kind.HAZARD`; an accepted grant adds a `PERFECT_ACTION`
  change (amount = id, cause = outcome).
- REASONS OF THE PLAN VALUES (derived in session 2, for TD-058 and tests/data/test_rail_defaults.gd; the
  movement data: jump apex 1.5 m, air time 0.6 s, so take-off speed 10 m/s and gravity 33.33 m/s2; standing
  height 1.8 m; lane change 0.16 s; `ProxySchedule` has `delta_height`):
  - `entry_s_tolerance_m` 2.0: a baseline jump comes down through the height band of a rail 0.8 m high
    (0.5 to 1.1 m) from 0.455 s to 0.545 s after its take-off; with a volume 4 m long the take-off that snaps
    lies in a stretch of 4 m + 0.09 s x speed: 5.62 m at 18 m/s = 0.31 s of presses, 5.08 m at 12 m/s = 0.42 s,
    so the press window of a rail entry is at least the 0.30 s of the trick window of 01, the widest timed press.
  - `entry_lateral_tolerance_m` 0.55: a quarter of the lane width of 2.2 m; the racer must also be moving to
    the lane of the rail (in its lane, or in the last quarter of a lane change into it).
  - `entry_height_tolerance_m` 0.3: more than the 0.167 m that the fastest fall of a baseline jump (10 m/s at
    the landing) covers in a tick at 60 ticks/s, and the test is swept, so no rate lets a fall pass through.
  - `min_entry_speed_mps` 9.0: three quarters of the base speed of 12 m/s ("suitable velocity", 01): a racer
    in normal travel has it; one that starts again after a crash or a fall (speed 0) has not yet.
  - `speed_cap_mps` 18.0: the speed cap of 01 "Baseline movement": a rail is never faster than the fastest
    travel on the ground, and not slower, so the technical line is not a detour by speed.
  - `required_clearance_m` 1.8: the standing height of the racer volume.
  - `RailTransfer.window_seconds` 0.3 and `RouteConnector.transition_window_seconds` 0.3: the trick window of
    01 (0.30 s), the widest timed press of the pack; at the cap the transfer window is 5.4 m of rail
    (18 ticks at 60 ticks/s, 36 at 120).
- RISK seen but not checked: suites of audio, HUD or the event catalogue that hold one row per type of
  `RaceEvents.ORDER` may fail for the three new types (look at the first full run before re-pinning).
- DECISIONS MADE WHILE CODING (they refine the design below; record them in TD-058):
  1. `StepReport.airborne` (the racer was in the air during the move) replaces `crossed_in_air`: one field for
     "snapped from a jump" and "crossed a connector in the air". Filled only when `grind != null`.
  2. A transfer sets `TRANSFER_STARTED` only (no `LANE_CHANGE_STARTED`) and completes as `GRIND_TRANSFERRED`
     with `LANE_CHANGE_COMPLETED` removed: a transfer is no lane change of the ground, so E makes no skid and no
     Powerstep record on a rail. In one tick at most one of `GRIND_TRANSFERRED` and `GRIND_ENDED` (the end is
     found in the next tick).
  3. A hop and a lane press in one tick: the hop first, then the lane press is the ordinary lane change in the air.
  4. No snap in a `ROUTE_CHANGED` tick. Mode `GRINDING` without a rail (no step makes it) falls (`AIRBORNE`).
  5. `GrindRail.problems`: the entry volume must lie on the rail; `RaceCourse`: a rail ends before the finish
     gate and crosses no ramp of a launch; `RAIL_CLEARANCE_M` 1.0 along the route for the required clearance.
  6. PLANNED for the judge: it is called for EVERY racer of a course with rails or technical connectors, with a
     `racing` flag (a finished racer gets the bookkeeping of `entry_tick` only, no record, no grant), so that
     `GrindState.read_from` never refuses a snapshot of the race itself. A hop during a transfer, and a second
     technical connector crossed before the landing, close the open transition with the reason `not_cleared`.
     The validator's `_init` gets three optional trailing arguments (`rails`, `transfers`, `connectors`).
- The design below is complete and decided; open a file only at the place that is being edited.
- Reading DONE (do not read again, the facts needed are below): plan 03, pack 01, handover of 03-route-graph,
  docs/FLOW_SYSTEM.md sections 0 to 16, scripts/movement/{movement_integrator,motion_state,step_report,
  route_network,route_connector,movement_params}.gd, scripts/race/{race_simulation,racer_state,race_course,
  route_graph,race_progress_tracker,race_events,race_setup,course_route}.gd, scripts/flow/{skill_action_validator,
  launch_judge,launch_state,launch_opportunity,skill_opportunity,skill_opportunity_set,skill_log,skill_log_entry,
  flow_config,flow_change}.gd, scripts/core/skill_action_id.gd, tests/race/{route_kit,race_kit,test_route_skills}.gd,
  tests/data/{test_flow_defaults,default_table}.gd, tests/architecture/test_interface_document.gd.
- NOT yet read (read only when the step needs it): docs/FLOW_SYSTEM.md from line 1162 (sections 17.4 to 19),
  scripts/movement/{collision_proxy,hazard_field}.gd (height fields of a proxy, for the clearance check),
  tests/movement/test_collision_proxy.gd (it holds the StepReport field list), tests/data/test_course_data.gd
  (`LAYOUT_PROPERTIES`), tests/flow/test_flow_state.gd (sizes 395/456/1665, refused versions), the ARCH blocks.

## Facts of the code that the design uses
- Layers (R12): core < movement < flow < race. `MotionState` bytes must NOT change (free-run/hazard-run pins);
  its `Mode` enum is written as u8, so appending `GRINDING` (MODE_COUNT 5) keeps the layout.
- `MovementIntegrator._advance`: (A) slide end, (B) presses, (C) actions, (D) move + sweep, connector block,
  (E) landing/ground/fall, (F) buffers and recovery. `was_airborne` is taken after (C). `step_on_course(state,
  input, multiplier, racing_tick, hazards, anchors, report, ground)`; `_init(params, network = null)`.
  Free bits: `1 << 14` and up (`ROUTE_CHANGED` is `1 << 13`).
- `RaceSimulation.step` per racer: `_flow.before_movement`; JUMP_CONTEXT of an open launch ->
  `_validator.take_air_press` (a taken press is removed from the input: `_air_input`); `step_on_course`;
  ROUTE_CHANGED re-bases `s0`/`lateral0`; harm -> `_flow.crash`; `after_movement` (perfect actions);
  `after_launch`; queued grants; `_flow.after_movement`; `_tracker.advance`; finish -> `_flow.finish`,
  `finish_launch`; flow events through `_add_flow_events(pending, tick, slot, changes)` which maps
  `FlowChange.kind` -> `RaceEvents.FLOW_TYPES[kind]` (so a new event type = a new `FlowChange.Kind` appended +
  the type appended to `RaceEvents.ORDER` and `FLOW_TYPES`).
- A grant: `FlowEconomy.grant(flow, SkillEvent.skill(key, group_id, RewardGroup.Kind.HAZARD, base)) -> paid`;
  pattern of reasons in `LaunchJudge._grant` (had_key -> `duplicate`; key not entered -> `ledger_full`/`invalid`;
  `_paid == 0 and full` -> `meter_full_combo_only`; else `granted`) with a `FlowChange.Kind.PERFECT_ACTION`
  (amount = opportunity id, cause = outcome tag, key). Records: `SkillLogEntry` appended to `_economy.get_log()`.
- Action codes in use: 1 dodge, 2 slide, 3 powerstep, 4 cashout, 5 trick, 6 landing. NEW: 7 rail grind,
  8 route transition.
- Register numbers free: TD-058, KI-075, ARCH section 4.27. `resources/maps/greybox_course.tres` must write every
  export of `RaceCourse` (add the new ones empty) and `LAYOUT_PROPERTIES` of tests/data/test_course_data.gd names them.
- Every race hash pin changes with a layout change: re-pin by docs/TESTING_GUIDE.md section 9.3 (old value, new
  value, reason, confirmed by a second run); files: tests/race/test_recorded_scripts.gd (28),
  test_race_determinism.gd (4), tests/app/test_scripted_race_runs.gd (2), tests/flow/test_recovery_with_flow.gd (2),
  test_skilled_vs_safe.gd (8), sizes and refused versions in tests/flow/test_flow_state.gd. Finish ticks and
  fractions must NOT change.
- Hygiene: tabs, at most 100 columns, typed GDScript, snake_case files, every `class_name` registered
  (`tools/dev/import` after adding one). ARCH section 4 `gdscript` blocks must equal the public declarations of
  every class listed in `IMPLEMENTED` of tests/architecture/test_interface_document.gd.

## DESIGN DECIDED (implement exactly this; record it as TD-058)
### Data (all in scripts/movement, Resources, defaults = plan values checked by tests/data/test_rail_defaults.gd)
- `GrindRail` (grind_rail.gd): authored: `id` (opportunity id of its rail grind, one name space with skill
  opportunities, launches, landings, transfers, transitions), `group_id`, `route_id`, `start_s`, `end_s`,
  `lane` (the lateral line is the centre of this lane of its route, so a racer that leaves the rail is in a lane),
  `height_s`/`height_m` (knots of the height above the route surface, linear between, level beyond; empty = 0 m),
  `entry_s` (centre of its entry volume). Export group "Plan values (TD-058)": `entry_s_tolerance_m` 2.0,
  `entry_lateral_tolerance_m` 0.55, `entry_height_tolerance_m` 0.3, `min_entry_speed_mps` 9.0,
  `speed_cap_mps` 18.0, `required_clearance_m` 1.8 (check the standing height of MovementConfig and use it).
  `height_at(s)`, `problems()`.
- `RailTransfer` (rail_transfer.gd): `id` (opportunity id of its perfect route transition), `group_id`,
  `from_rail_id`, `to_rail_id`, `at_s` (the marked connector: the window opens here on the from-rail);
  plan value `window_seconds` 0.3. The window is the stretch `[at_s, at_s + from_rail.speed_cap_mps *
  window_seconds)` of the position at the START of a tick (derived from speed, stateless; at the cap it is
  `window_seconds` long, slower racers get longer).
- `RouteConnector` gains: `technical: bool = false`, `transition_id: int = 0`, `transition_group_id: int = 0`,
  `transition_window_seconds: float = 0.3` (plan value).
- `GrindState` (grind_state.gd, RefCounted, in `RacerState.grind`, written after `launch`; 7 x s64 = 56 bytes;
  NONE = -1): `rail_id`, `transfer_id` (in progress) [both written by the integrator]; `entry_tick`,
  `exit_rail_id`, `exit_kind` (0 none, 1 end, 2 hop), `jump_tick` (race tick of the last jump start or hop),
  `transition_id` (technical connector crossed in the air, unresolved until the landing) [written by the judge].
  `read_from` refuses: a value below NONE, a transfer without a rail, entry_tick set without a rail or the
  reverse, exit_kind outside 0..2, exit rail without kind or the reverse, rail and exit rail both set.
- `RailField` (rail_field.gd, RefCounted, built at set-up like `HazardField`): `_init(rails, transfers,
  lane_counts: PackedInt32Array, lane_width)`; per rail packed arrays; `index_of(id)`, `id_at`, `route_at`,
  `lane_at`, `lateral_at`, `end_s_at`, `speed_cap_at`, `height_at(index, s)`, `entry(route_id, s, lateral, lane_to,
  start_height, height, vertical_speed, forward_speed) -> index or NONE`, `transfer(rail_index, s0, direction) ->
  transfer index or NONE`, `missed_transfer(rail_index, direction)`, `transfer_id_at`, `transfer_target_at`,
  `transfer_index_of(id)`.
- `RaceCourse` gains `rails: Array[GrindRail]`, `rail_transfers: Array[RailTransfer]`, `build_rail_field()`.
- `FlowConfig` gains `rail_grind_flow = 10` and `route_transition_flow = 20` in the first pack group (+ the two
  lines in resources/flow/flow_config.tres, + two rows in tests/data/test_flow_defaults.gd, 37 -> 39, citing the
  rows "| Rail grind | Enter tagged rail from valid jump/route and complete designated section or exit cleanly. |
  10 |" and "| Perfect route transition | Successfully traverse authored technical connector with
  timing/clearance condition. | 20 |" of 01).

### Movement (MovementIntegrator; everything guarded by `_rails != null and grind != null`, so a course without
rails moves as before, to the bit)
- `_init(params, network = null, rails: RailField = null)`; `step_on_course(..., ground = null, grind: GrindState
  = null)`. New mode `MotionState.Mode.GRINDING`. New bits: `GRIND_STARTED 1<<14`, `GRIND_ENDED 1<<15` (left at the
  designated end), `GRIND_HOPPED 1<<16`, `TRANSFER_STARTED 1<<17`, `GRIND_TRANSFERRED 1<<18`, `GRIND_LOST 1<<19`
  (knocked off by a hit, always with HIT_MINOR/HIT_MAJOR), `TRANSFER_MISSED 1<<20` (a lane press towards a
  transfer of the rail outside its window). `StepReport` gains `rail_id` (the rail entered, or left),
  `transfer_id` (started, completed or missed), `crossed_in_air` (the racer was AIRBORNE during the move of a
  ROUTE_CHANGED tick).
- **Entry (snap)**, checked after the connector block and before (E), only if not GRINDING at the start of the
  tick (after (C)), mode GROUNDED or AIRBORNE (not SLIDING, not RECOVERING), no hit in this tick,
  `recovery_ticks_left <= 0`: a rail of the racer's route with `|s - entry_s| <= entry_s_tolerance_m`,
  `|lateral - lane centre| <= entry_lateral_tolerance_m` and `lane_to == rail.lane` (not moving away),
  `vertical_speed <= 0` (not rising), `start_height >= 0` (not falling below the surface),
  `start_height >= H - tol` and `height <= H + tol` with `H = height_at(s)` (swept in height: no tunnelling at any
  rate), `forward_speed >= min_entry_speed_mps`. A GROUNDED racer enters a rail whose height is within the
  tolerance of the surface ("route entry"); an AIRBORNE one comes down on it ("valid jump"). Snap: mode GRINDING,
  height H, vertical speed 0, lateral = lane centre, lane_from = lane_to = lane, lane change ended, queued shifts,
  jump and slide buffers and coyote cleared, forward speed = min(speed, cap), `grind.rail_id` set. (E) is
  skipped in every tick that is GRINDING after (C) or that snapped.
- **On the rail**: forward target = min(base x multiplier, speed cap, rail cap), speed clamped to the rail cap;
  height = rail height (in a transfer: linear between the two rail heights by the lane change progress); no
  `_try_jump`, no `_try_slide`; JUMP (W) only fills the jump buffer; SLIDE only its buffer.
- **Grind hop**: a JUMP_CONTEXT press in a GRINDING tick, in (C): mode AIRBORNE, vertical speed = jump speed,
  jump buffer cleared (the press is used once), `grind.rail_id = NONE`, a running transfer goes on as an airborne
  lane change; bit GRIND_HOPPED; the air move of (D) runs in the same tick, as for a jump.
- **Lane press on a rail**: starts a transfer only if no transfer runs and a transfer of the rail in that
  direction has `at_s <= s(start of tick) < at_s + cap x window`: lane_to = target lane, TRANSFER_STARTED,
  `grind.transfer_id`; the lateral move is the normal lane change (`lane_change_ticks`, first move in the press
  tick); on completion `grind.rail_id` = target rail, `transfer_id = NONE`, GRIND_TRANSFERRED (`report.rail_id` =
  the rail left). Every other lane press on a rail is dropped (no queue); towards a transfer outside its window
  it is TRANSFER_MISSED.
- **Designated end**: `s >= end_s` after the move, not in a transfer: GRIND_ENDED; height of the end at most the
  landing tolerance -> GROUNDED at 0, else AIRBORNE with vertical speed 0 and coyote time (an edge).
- **A hit while grinding**: the racer is knocked off first (AIRBORNE, vertical speed 0, grind cleared,
  GRIND_LOST), then the stumble or crash of Phase 01. Course checks make it impossible on a valid course
  (required clearance).
- Falls are the falls of Phase 01: a racer that left a rail (hop or elevated end) and comes down where the
  course has no ground is placed at an anchor of its route at or behind `ground_lost_s` (stage filter unchanged).

### Race step and rewards (new `GrindJudge` in scripts/flow, owned by `SkillActionValidator`, like `LaunchJudge`)
- JUMP_CONTEXT priority (01 "Inputs"): a racer that is grinding at the start of the tick -> the press is the
  grind hop and the launch windows are not asked; else an open launch -> landing window, then trick window
  (unchanged); else the jump of the movement. One action per press. A rail entry while a launch is open closes
  the launch as a controlled landing that is not on the eligible surface (trick paid if pressed,
  `perfect_landing`/`not_eligible`, no penalty): `LaunchJudge.after_launch` treats GRIND_STARTED like LANDED.
- The judge runs only if the course has rails or technical connectors (`RaceSimulation` keeps a flag; greybox
  untouched), after `after_launch`: `after_movement(tick, slot, grind, flow, motion, bits, report)`, and
  `finish(...)` at the finish.
- Rail grind (key: race, slot, rail id, action 7; group of the rail, kind HAZARD; base `rail_grind_flow`):
  decided when the racer is safe after leaving the rail: GRIND_ENDED and on the ground in that tick -> now;
  GRIND_ENDED or GRIND_HOPPED in the air -> pending (`exit_rail_id`, `exit_kind`) until LANDED without harm or a
  snap on a rail (clean exit) -> paid; a hit or fall first -> record `hit`/`fell`, nothing; finish -> `finished`.
  GRIND_TRANSFERRED -> the rail left is paid (clean exit), then the transfer's route transition. GRIND_LOST ->
  `hit`. A paid id is `duplicate` for ever (ledger); a grind that ended in a fall leaves the id unpaid, and a
  later clean grind of that rail is its first payment (decision: no attempt list; recorded in TD-058).
- Perfect route transition (key: race, slot, transition id, action 8; base `route_transition_flow`): a rail
  transfer pays when it completes (GRIND_TRANSFERRED; its timing condition is the window, its clearance
  condition the arrival on the target rail unharmed; a hit during it -> `hit`); TRANSFER_MISSED -> record
  `outside_window`. A technical route connector pays when the racer crossed its point in the air
  (`report.crossed_in_air`) from a jump or hop whose take-off tick lies in the last
  `seconds_to_ticks(transition_window_seconds)` ticks up to and including the crossing tick, and then lands
  (LANDED or a rail snap) without harm: pending in `transition_id`; crossed on the ground -> `not_airborne`;
  in the air from an earlier jump -> `outside_window`; harm before the landing -> `hit`/`fell`; finish ->
  `finished`. The racer is moved in every case.
- Outcomes `rail_grind`, `route_transition` (also the tags of their `perfect_action` events, magnitude = id);
  reasons `granted`, `meter_full_combo_only`, `duplicate`, `ledger_full`, `invalid`, `hit`, `fell` (new),
  `finished`, `outside_window`, `not_airborne` (new).
- New event types appended to `RaceEvents.ORDER`/`FLOW_TYPES` and `FlowChange.Kind`: `grind_started` (magnitude
  rail id; tag `jump`, `route` or `transfer`), `grind_ended` (rail id; tag `completed`, `hop`, `transfer`, `minor`
  or `major`), `transfer_started` (transfer id; tag `left` or `right`).
- `SNAPSHOT_VERSION` 7. `restore` refuses: version 6 and older; mode GRINDING without a rail of the racer's
  route and a rail without mode GRINDING; a rail, transfer or transition id that the course does not have;
  `entry_tick`/`jump_tick` at or after the restored tick.
- Course checks (`RaceCourse.problems`, each with a named reason): unknown route; lane outside the route; `start_s
  < end_s` inside the route; entry volume inside the rail's stretch (`start_s <= entry_s <= end_s`); knots in
  order and finite, heights >= 0; tolerances and speeds positive and finite; two rails of one route and lane
  that overlap; an id that stands twice in the one id name space, or a group that is a launch group; a rail
  nearer than 1 m to a connector end (`graph.clearance_problems`); required clearance: a solid proxy (not a
  gap) in the lane of the rail (and of the target rail over a transfer) whose reach meets the stretch and whose
  height range meets `[H, H + required_clearance_m]` ("a rail never forces a hit"); transfer: both rails exist,
  same route, adjacent lanes, window inside both rails. `RaceSetup.problems` (it knows the tick and the lane
  change time): the window of a transfer plus the way of one lane change at the cap ends inside the target
  rail; every entry volume and window is at least one tick wide at the speed cap.

### Tests and evidence planned
- Fixture tests/race/rail_kit.gd (open course of `Kit.load_open_course`, 5 lanes, checkpoints 60 and 120, finish
  180): rail 701 lane 1 from 30 to 80 at 0.8 m (gate 0 at 60 inside it), rail 702 lane 2 from 40 to 100 at 0.8 m,
  transfer 711 from 701 to 702 at 50 m, a gap in lane 2 after 88 m with an anchor behind it (fall after a hop),
  ground-level rail 703 in lane 0 from 130 to 150 (route entry), branch route 1 (2 lanes, fork from lanes 3 and 4
  at 110 m marked technical with transition 721, merge at 142 m, gate 1 at 10 m of the branch, an anchor).
- Suites, each at 60/120 ticks/s and 12/18 m/s: tests/movement/test_rail_field.gd; tests/race/test_rail_entry.gd
  (snap at each boundary, none just outside: s, lateral, height, speed; rising, sliding, recovering, below the
  surface); test_rail_grinding.gd (lane input, transfer window first/last tick and the ticks beside, wrong
  direction, hop, cap, the three exits, anchor of a fall, gates while grinding in order, priority of
  JUMP_CONTEXT with a ramp before a rail); test_rail_rewards.gd (10 once, nothing after a fall, 20 with the
  condition and none outside, caps/ledger/combo, reasons, respawn/restore/replay); test_rail_validation.gd (named
  negatives); snapshot tests (bytes, refusals, version 6 refused); tests/data/test_rail_defaults.gd.
- Tool tests/race/rail_windows_tool.gd -> evidence RAIL_WINDOWS.md (entry, transfer and transition windows in
  ticks at 12/18 m/s and both rates, each confirmed by the integrator).
- Docs: FLOW_SYSTEM.md (header note naming the audio cues of 02-flow-audio-cues and section 13 row marked done =
  KI-072 closed; new section 20 "Rails and route transitions"; sections 0, 1, 8, 9, 10, 12, 13, 16.4), ARCH
  (4.27 + refined blocks + section 5 rows), TD-058, KNOWN_ISSUES (KI-072 closed, section J row, new KI for what
  stays open: Powerstep on a tagged route transition is not built; rails are not drawn until task 8),
  TESTING_GUIDE (9.1, 9.3 re-pin table, 9.6 tool), DEVELOPMENT_STATUS Phase 03 task log row, COMMANDS.md.

## EXACT NEXT ACTION (continue Step C; Steps A and B are done)
1. DONE. 2. DONE (the unit suite tests/movement/test_rail_field.gd is NOT written yet: it belongs to Step E).
3. DONE (re-run `tools/dev/run_tests -- --filter=tests/movement/` once: expect failed=0).
4. Step C, the rest, in this order (`RaceSetup._rail_problems`, `RaceEvents`, `FlowConfig`, `GrindJudge`, the
   four constants and `SNAPSHOT_VERSION = 7` are DONE):
   a. `SkillActionValidator`: `_init` gets three optional trailing arguments `rails: Array[GrindRail] = []`,
      `transfers: Array[RailTransfer] = []`, `connectors: Array[RouteConnector] = []` and builds
      `_grind_judge = GrindJudge.new(rails, transfers, connectors, params, economy, simulation, race_id)`; add
      `judges_rails()` (`is_active`), `after_grind(...)`, `finish_grind(...)`, `grind_changes()`, and the
      lookups `has_rail`, `rail_route`, `transfer_rail`, `has_transition`, `transition_ticks` for `restore` and
      the tests; extend the class comment.
   b. `LaunchJudge.after_launch`: `elif (bits & (LANDED | GRIND_STARTED)) != 0: _land(..., on_rail)`; in `_land` a
      landing on a rail is never on the eligible surface (`not_eligible`, no penalty; the trick is paid).
   c. `RaceSimulation.setup`: `MovementIntegrator.new(_params, network, course.build_rail_field())`; the
      validator with `course.rails, course.rail_transfers, course.connectors`; `_grinds =
      _validator.judges_rails()`. `step`: `motion.mode != MotionState.Mode.GRINDING` added to the condition that
      offers a JUMP_CONTEXT press to the launch windows (priority: grind hop first); `step_on_course(...,
      _ground, racer.grind if _grinds else null)`; after `after_launch`: `if _grinds: _validator.after_grind(tick,
      racer.slot, racer.grind, flow, motion, bits, _report, racing)` + `_add_flow_events(...,
      _validator.grind_changes())`; at the finish `_validator.finish_grind(...)` + its events. `restore`: refuse
      mode GRINDING without `grind.rail_id` and the reverse; a rail that the course does not have or of another
      route than `motion.route_id`; a `transfer_id` whose `transfer_rail` is not `rail_id`; an `exit_rail_id` or
      `transition_id` that the course does not have; `entry_tick`/`jump_tick` at or after the restored tick; and,
      on a course without rails and technical connectors, any grind that is not idle (`is_idle()`; `jump_tick`
      must be NONE there too). Update the doc comment of `restore` ("versions 1 to 6", TD-058).
   d. resources/maps/greybox_course.tres (`rails = []`, `rail_transfers = []`; look at how `routes`/`connectors`
      are written there, also resources/maps/stress_corridor_course.tres) and `LAYOUT_PROPERTIES` of
      tests/data/test_course_data.gd.
   Then `tools/dev/import` and the full run: only hash pins, the sizes of
   tests/flow/test_flow_state.gd, the event catalogue test and the ARCH document test may fail; finish ticks
   and fractions must be unchanged. Keep that output as evidence `repin_first_run.txt` (old and new values).
5. Step D: re-pin (TESTING_GUIDE 9.3), ARCH blocks (new section 4.27 + refined blocks + `IMPLEMENTED`), green run.
6. Step E: fixture tests/race/rail_kit.gd and the suites of "Tests and evidence planned"; bite runs (mark
   `MUTATION`, revert, grep); the tool and RAIL_WINDOWS.md.
7. Step F: TD-058, FLOW_SYSTEM.md (KI-072), KNOWN_ISSUES, TESTING_GUIDE, DEVELOPMENT_STATUS row, COMMANDS.md;
   final `tools/dev/import` + `tools/dev/run_tests` with `run_msec` under 60000.
Update this file after every step (what is written, what ran green, what is unverified).
