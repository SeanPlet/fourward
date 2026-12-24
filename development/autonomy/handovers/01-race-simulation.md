# Handover: 01-race-simulation

## SESSION 7 (2026-12-24, HEAD `d44dec7`). READ THIS FIRST

**Start state, verified:** `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, `TESTS_DURATION
run_msec=48257 since_engine_start_msec=48440`, `TESTS_INFO passed=496 skipped=0 engine_warnings=0
filter=<none>`, `TESTS_SUMMARY suites=55 tests=496 failed=0` (the 55 `TEST_SUITE` lines all `failed=0`;
race suites 3, 13, 5, 8, 6, 12, 14, 9 tests).

**Plan of session 7, in this order (tick when done):**

- [x] Bite runs (TESTING_GUIDE 9.2 rule 6; none was recorded for the race suites before): **done, 13
      mutations, each failed its suite with exit 1, all reverted** (Grep `MUTATION` in `scripts`,
      `tests`, `resources`: no hit; the changed lines stand as before; `tools/dev/import` exit 0;
      `tools/dev/run_tests -- --filter=tests/race` exit 0: 8 suites, **70 tests** (3, 13, 5, 8, 6, 12,
      14, 9), 0 failed, `run_msec=22538`). The race suites have 70 tests, not 69 as older blocks say.
      The mutations, in order (COMMANDS.md 7.2): gate crossed from beyond it (2 tests of
      `test_race_progress` failed); fraction as the share behind the gate (5 failed); entry tick left
      out of the ranking (3 failed, among them the new ranking test on the course); `fell` before
      `hit` in a tick (1 of `test_race_events`); repeated id delivered (3 of `test_race_event_bus`);
      shallow copy of the racers (the copy test); limit one tick late (both limit tests); restore
      forgets `next_event_id` (the replay test of `test_race_determinism`); checker lets one hit
      through (the recovery-script test); every anchor serves every stage (the fall test of
      `test_race_events`); KI-042 check weakened (1 of `test_race_course`); a row of five blockers in
      the course file (all 3 of `test_course_safe_options`); a frame of another tick taken as input
      (the input test).
- [x] COMMANDS.md `## Session 6` (6.1 to 6.6) and `## Session 7` (7.1 start state, 7.2 bite runs, 7.3
      after the reverts) are written. **Open: 7.4 with the final three commands.**
- [x] `docs/DEVELOPMENT_STATUS.md`: paragraph above the Phase 01 table and the row `01-race-simulation`
      (third row of the Phase 01 task log) are written
- [x] `docs/TESTING_GUIDE.md`: head note, note under the table of section 1, section 3, section 9 intro,
      9.1 (five areas, rows `tests/data` 4/31 and `tests/race` 8/70), rule 6 of 9.2, two pin rows and
      "Re-pinning the race" in 9.3, the course paragraph in 9.4, new 9.6 "The race tools"
- [x] Final, **all three green on the final tree (periodic checkpoint of the supervisor, session 7)**:
      `tools/dev/import` exit 0 (progress lines only); the ten-finish command exit 0,
      `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`, every `final_hash` and
      `samples_hash` equal to COMMANDS.md 5.2; `tools/dev/run_tests` exit 0, `TESTS_DURATION
      run_msec=48306 since_engine_start_msec=48486`, `TESTS_INFO passed=496 skipped=0
      engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=55 tests=496 failed=0`.
- [x] COMMANDS.md `### 7.4 Final verification` is written (the three outputs above; `finish_runs.jsonl`
      holds ten clean lines, written by that run). No file other than COMMANDS.md and this handover
      was edited after the final run, and no test reads either.

**TASK STATE AT THE END OF SESSION 7: COMPLETE. Returned `complete`.** Every acceptance criterion has
its test, log or document; the supervisor's own `tools/dev/import` and `tools/dev/run_tests` are the
authoritative check. If a later session is started for this task all the same: nothing is open; run
the two checks and return `complete` again. What the task leaves unverified is in the status row of
`docs/DEVELOPMENT_STATUS.md` and in the block "For the structured output" below.

### CHECKPOINT AT 65 % CONTEXT (supervisor message, session 7): state before the final commands (the block above is newer)

**State of the tree.** No script, test or data file differs from the green start state of this session:
the thirteen bite-run changes are all put back (verified by search, by `tools/dev/import` exit 0 and by
`tools/dev/run_tests -- --filter=tests/race` exit 0, 70 tests, after the reverts). Since that run only
three documents were edited, and no test reads any of them: `docs/DEVELOPMENT_STATUS.md` (paragraph
and row), `docs/TESTING_GUIDE.md` (see the ticked line above), and COMMANDS.md (sections 6, 7.1, 7.2,
7.3). `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md` and `docs/KNOWN_ISSUES.md` were not touched in
session 7. **Every document of the task is written. Nothing is half-done.**

**EXACT NEXT ACTION (three commands, then two small edits, then return `complete`):**

1. `tools/dev/import` (expect exit 0, no `SCRIPT ERROR:` / `Parse Error:`).
2. `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
   (expect exit 0, `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`, every race
   `finish_tick` 3794, the ten `final_hash` values of COMMANDS.md 5.2: `23abd347a94d1d27`,
   `66782f5c00fb5108`, `66782f5c00fb5108`, `400ce517152ac8ad`, `772d7d0535dd12fb`, `6fc88bcfbbf6a706`,
   `63771fbae7ed0387`, `1600036b8d4fce03`, `1752a8da8b33681f`, `1bae848fb88b7d61`).
3. `tools/dev/run_tests` (expect exit 0, `TESTS_SUMMARY suites=55 tests=496 failed=0`, about 48 s,
   under 60 s).
4. Append `### 7.4 Final verification` to the end of COMMANDS.md (the file ends with "... The eight
   race suites hold 70 tests.") with the three commands, their exit codes and their last lines.
5. Tick the line "Final" above and return the structured output `complete`. If the default run
   takes longer than the 47.1 to 48.3 s of the earlier runs, say so in 7.4 and in the output; the
   status row of `docs/DEVELOPMENT_STATUS.md` says "about 48 s".

**If a final command fails:** it is a finding, not a document problem. Record the output in 7.4,
Grep `MUTATION` in `scripts/`, `tests/` and `resources/` first (must find nothing), and compare the
lines listed in COMMANDS.md 7.3 with the files.

**For the structured output (facts of session 7):** changed in session 7:
`docs/DEVELOPMENT_STATUS.md`, `docs/TESTING_GUIDE.md`, COMMANDS.md, this handover; the six scripts
and the course file that the bite runs touched hold their old text again. Unverified, to be named in
the output: nothing is rendered; exported build and other machines; the cost inside a frame; a race
of four without input finishes on the greybox course (65.6 s), so the 110 s limit is shown with
slow racers and on a course copy; all ten clean runs take the same time; the stage rule of the
anchors is reached only by a written state; bite run 3 lost its summary lines to the output limit
of the tool; the split of the 22 s of the race suites between the suites is not measured; no
independent review yet.

## SESSION 6, CONTINUED AFTER THE PARTIAL RETURN (supervisor said "continue")

**Final verification on the final tree, made after every script edit (2026-12-24):**
`tools/dev/import` exit 0; the ten-finish command exit 0, `FINISH_RUNS_SUMMARY races=10 clean=10
not_clean=0 tick_rate=60`, the ten lines equal those of COMMANDS.md 5.2 in every hash;
`tools/dev/run_tests` exit 0, `TESTS_DURATION run_msec=47737 since_engine_start_msec=47917`,
`TESTS_INFO passed=496 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=55 tests=496
failed=0` (race suites: 3, 13, 5, 8, 6, 12, 14 and 9 tests).

**Open after this note, documents only (no script edit is planned; a document edit changes no test
except `docs/TECHNICAL_PLAN.md` and `docs/ARCHITECTURE.md`, which are done):** the items are ticked
below as they get done. If a line below is not ticked, it is still open; the content of each is
specified in the block "END OF SESSION 6" that follows.

- [ ] COMMANDS.md `## Session 6` (6.1 to 6.6)
- [ ] `docs/DEVELOPMENT_STATUS.md` paragraph above the Phase 01 table, and the task row (anchor for
      the row: the last row ends with "... has run the simulation (A-046, A-047). The task has not
      been reviewed independently yet |")
- [ ] `docs/TESTING_GUIDE.md`

When all three are ticked: return `complete` (the final verification above already stands; a last
`tools/dev/import` and `tools/dev/run_tests` are optional because no script changed).

## END OF SESSION 6: STATUS PARTIAL (supervisor's 77 % context message)

_This block supersedes every block below wherever they differ. HEAD `d44dec7`, 2026-12-24._

_Session 6 in one line: TD-033 and TD-034 are written, the default run was green for the first time
(55 suites, 495 tests, 47.1 s), one ranking test was added and passes, `docs/KNOWN_ISSUES.md` is done.
**Only documents and the final verification are left:** `docs/DEVELOPMENT_STATUS.md`,
`docs/TESTING_GUIDE.md`, COMMANDS.md section 6, then the final import, ten-finish command and default run._

### State of the tree (verified in session 6)

- All code, data and suites are done. Last runs after the last script edit: `tools/dev/import` exit 0;
  `tools/dev/run_tests -- --filter=tests/race/test_race_progress` exit 0, 12 tests, 0 failed,
  `run_msec=3769`; `tools/dev/run_tests -- --filter=tests/hygiene` exit 0, 7 tests, `run_msec=2636`.
- The whole default run was made **before** the ranking test was added: exit 0, `TESTS_SUMMARY
  suites=55 tests=495 failed=0`, `TESTS_DURATION run_msec=47077`. Expect 496 tests and about 49 s now.
  **Not re-run since**; nothing is known to fail.
- `docs/TECHNICAL_PLAN.md`: TD-033, TD-034, A-048, A-049 and the two "Superseded by" notes are done.
  `docs/ARCHITECTURE.md` is done (session 5). `docs/KNOWN_ISSUES.md` is **done**: head note with the
  count (6 BLOCKED, 8 UNVERIFIED, 20 OPEN, 8 resolved, 42 entries), KI-013 updated in place, KI-042
  moved to section E as resolved.
- The new test `test_the_ranking_follows_scripted_racers_through_hits_and_a_fall_on_the_course`
  (`tests/race/test_race_progress.gd`): greybox course, slot 0 without input, slots 1 to 3 driven by
  `clean_05`, `clean_07`, `clean_09` at 0.95, 1.0 and 1.05 of the base speed, 36 s of race time, the
  ranking equals `Kit.expected_ranking` after every tick at both rates. In that race slot 0 **and
  slot 3** fall into the gap (two falls, two ticks that put a racer back), slot 2 runs clean.
  No bite run (mutation) was made for it.

### Real outputs of session 6 that are NOT yet in COMMANDS.md (write them as `## Session 6`)

- 6.1 `tools/dev/import` at the start: exit 0, progress lines only.
- 6.2 `tools/dev/run_tests -- --filter=tests/data` after TD-033 was written: **exit 1**:
  `TEST_FAIL res://tests/data/test_course_data.gd::test_the_layout_lines_stand_in_the_technical_plan
  -- '| `row_s`, `row_cells` | 32 rows with 70 proxies: 0 , 0 , 0 , 0  and 0  |' stands in
  res://docs/TECHNICAL_PLAN.md`; `TEST_FAIL ...::test_the_layout_lines_are_written_from_the_data --
  line of the hazards: expected <| `row_s`, `row_cells` | 32 rows with 70 proxies: 24 low barricades,
  22 overhead signs, 22 full blockers, 1 gap and 1 scheduled blocker |> (String) but got <| `row_s`,
  `row_cells` | 32 rows with 70 proxies: 0 , 0 , 0 , 0  and 0  |> (String)` (and a `TEST_FAIL_MORE` of
  the same kind for the line of two rows); `TEST_SUITE res://tests/data/test_course_data.gd tests=9
  failed=2 skipped=0`; `TESTS_DURATION run_msec=2207 since_engine_start_msec=2394`; `TESTS_SUMMARY
  suites=4 tests=31 failed=2`. Cause: the constant `KINDS: Array[PackedStringArray]` of nested
  literals came out with empty texts. Fix: three `PackedStringArray` constants. Then import exit 0 and
  the same command: exit 0, `TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0
  skipped=0` (and 7, 8, 7 tests for movement_defaults, obstacle_data, simulation_defaults),
  `TESTS_DURATION run_msec=2194 since_engine_start_msec=2379`, `TESTS_INFO passed=31 skipped=0
  engine_warnings=0 filter=tests/data`, `TESTS_SUMMARY suites=4 tests=31 failed=0`.
- 6.3 `tools/dev/run_tests -- --filter=tests/hygiene`: **exit 1**: `TEST_FAIL
  res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns
  -- res://tests/data/test_course_data.gd:175 has 101 columns (limit 100, a tab counts as 4)`,
  `TESTS_SUMMARY suites=1 tests=7 failed=1` (`run_msec=2605`). The line was broken; import exit 0;
  again: exit 0, `TESTS_DURATION run_msec=2608 since_engine_start_msec=2790`, `TESTS_SUMMARY suites=1
  tests=7 failed=0`.
- 6.4 `tools/dev/run_tests` (first green default run of the task): exit 0, 55 `TEST_SUITE` lines, all
  `failed=0` (architecture 3 suites; benchmark 6; boot 2; core 8; data 4; harness 3; hygiene 1;
  movement 18; project 2; race 8 with 3, 13, 5, 8, 6, 11, 14 and 9 tests), `TESTS_DURATION
  run_msec=47077 since_engine_start_msec=47254`, `TESTS_INFO passed=495 skipped=0 engine_warnings=0
  filter=<none>`, `TESTS_SUMMARY suites=55 tests=495 failed=0`.
- 6.5 The ranking test, first run (`-- --filter=tests/race/test_race_progress`): **exit 1**, the
  ranking held at every tick, three guessed counts were wrong at both rates: `the racer that fell, at
  60 ticks per second: expected <0> (int) but got <3> (int)`, `falls into the gap, at 60 ticks per
  second: expected <1> (int) but got <2> (int)`, `ticks that put a racer back, at 60 ticks per second:
  expected <1> (int) but got <2> (int)` (the same three at 120), `TEST_SUITE ... tests=12 failed=1`,
  `run_msec=3736`. The checks now say: at least one fall, slot 0 among the fallen, as many ticks that
  put a racer back as falls. Import exit 0; again: exit 0, `TEST_SUITE
  res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0`, `TESTS_DURATION run_msec=3769
  since_engine_start_msec=3950`, `TESTS_SUMMARY suites=1 tests=12 failed=0`. Hygiene after it: exit 0,
  7 tests, `run_msec=2636`.

### EXACT NEXT ACTION (session 7), in this order

0. `tools/dev/import`, then `tools/dev/run_tests` (expect exit 0, 55 suites, 496 tests, about 49 s).
1. `docs/DEVELOPMENT_STATUS.md`. **Never Read the lines 199 to 207 and 222 to 223: each is a row of
   thousands of words.** (a) Edit the paragraph above the Phase 01 table (lines 211 to 218), whose end
   reads "... and the three recoveries exist (second row below); KI-032, KI-033 and KI-034 are
   resolved and KI-042 is new, so `docs/KNOWN_ISSUES.md` counts 21 OPEN and 7 resolved entries; the
   default test run has 46 suites and 417 tests.": add the race (third row below), KI-042 resolved,
   20 OPEN and 8 resolved, 55 suites and 496 tests. (b) Append one row after the row of
   `01-collision-recovery` (line 223, the last row of the table). To get an anchor for the Edit without
   reading the row: Grep the file with pattern `.{90}\|$`, `output_mode` content, `-o` true, `offset`
   76, `head_limit` 1 (the file has 77 such lines; the last one is line 223). Columns: `| Task id |
   Date | What now exists | Exact verification commands | Result | Evidence path | Unverified items |`.
   Content of the row: see "What the status row must say" below.
2. `docs/TESTING_GUIDE.md` (its sections 1, 3 and 9 were read in session 6; lines about 9 to 12, 36
   to 39, 104 to 109, 319 to 444): head note "_Updated by task `01-race-simulation` on 2026-12-24_";
   the note under the table of section 1 (55 suites, 496 tests, about 49 s; `--filter=tests/race`: 8
   suites, 69 tests, about 22 s); section 3 "the four areas" -> "the five areas"; section 9: an
   "_Extended by task `01-race-simulation`_" note; heading 9.1 "The five areas" with a new row
   `tests/race` (8 suites, 69 tests; helpers `race_kit.gd`, `recording_pilot.gd`; tools
   `record_scripts.gd`, `finish_runs.gd`, `step_cost.gd`) and the row `tests/data` now 4 suites and 31
   tests (add `test_course_data.gd` to its text); 9.3: two rows for `PINNED` in
   `tests/race/test_race_determinism.gd` (final and samples hash of the race of four, per rate) and in
   `tests/race/test_recorded_scripts.gd` (hash at the finish of the 14 scripts, per rate), both "when
   a rule, a tunable, a shape, the course, a recorded script or the byte layout changes on purpose",
   and a paragraph "Re-pinning the race" (same four steps with `--filter=tests/race/test_race_determinism`
   and `--filter=tests/race/test_recorded_scripts`; a script that no longer fits is recorded again
   with `tools/dev/godot --headless -s res://tests/race/record_scripts.gd`, which rewrites the 14
   files; the pilot is a test tool, not an AI); 9.4: a paragraph on `tests/data/test_course_data.gd`
   (rows cite the pack or TD-033; the two layout lines are written from the data and must stand in
   TD-033); new 9.6 "The race tools": the three commands (`finish_runs.gd -- --out=<file> [--rate=<n>]
   [--speed=<m/s>]`, exit 0 all clean, 1 not clean, 2 usage; `step_cost.gd -- [--runs=<n>]
   [--out=<file>]`, numbers are headless editor-binary numbers, not frame times; `record_scripts.gd`),
   and the budget note: the race suites cost about 22 s of the default run (about 49 s of 60 s); trim
   first as the session 4 block says.
3. COMMANDS.md: append `## Session 6 (2026-12-24, HEAD `d44dec7`)` after the last line of the file
   (it ends with "... `test_course_data.gd`, the new\ntest)."), with the sections 6.1 to 6.5 above and
   6.6 for the final commands of step 4.
4. Final: `tools/dev/import`; then
   `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
   (expect exit 0, `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`, the same ten lines
   as COMMANDS.md 5.2); then `tools/dev/run_tests` (exit 0, under 60 s). Record all three in 6.6.
5. Optional, if context allows (TESTING_GUIDE 9.2 rule 6): one bite run for the new ranking test, for
   example a `MUTATION` in `RaceProgressTracker.advance` that skips the progress update of a racer that
   moved back; see it fail, revert, record both runs.
6. Structured output `complete` when step 4 is green.

### What the status row must say (facts verified in sessions 5 and 6)

- What exists: `scripts/race` (11 scripts): `RaceSetup`, `RacerState`, `RaceState`, `RaceSimulation`
  (set-up, step, copy, snapshot, restore, hash; one to four racers, own speed, non-blocking),
  `RaceProgressTracker`, `RaceEvents` (seven types), `RaceEventBus`, `RaceCourse`, `RaceInputScript`,
  `InputScriptPlayer`, `CleanFinishChecker`; `resources/maps/greybox_course.tres` (760 m, finish at
  720 m, five lanes, 32 rows, 70 proxies, three checkpoints, four anchors) and 14 recorded scripts;
  9 suites (8 in `tests/race` with 69 tests, `tests/data/test_course_data.gd` with 9) and three tools;
  TD-033, TD-034, A-048, A-049; ARCHITECTURE sections 4, 4.10, 4.16, 4.17 and 5; KI-013, KI-042.
- Commands: `tools/dev/import`; `tools/dev/run_tests`; the ten-finish command; the same with
  `--rate=120`; `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/01-race-simulation/step_cost.log`.
- Result: ten clean finishes in one process (tick 3794, fraction 0.5373, 60.24 s, hashes equal on the
  repeat, 0 hits, recoveries, stalled ticks, overlap ticks and engine errors; exit 0); the same at 120
  ticks per second (tick 7589); step cost 21 µs for one racer and 66 to 71 µs for four, restore with a
  replay of 30 ticks 0.70 ms and 2.3 ms in the median (**headless editor-binary numbers, not frame
  times**); default run 55 suites, 496 tests, 0 failed, about 49 s.
- Unverified: nothing is rendered (the rendered half of G1 is task `01-playable-race-loop`); hashes
  and cost in an exported build and on another machine; the cost inside a frame (task
  `01-input-latency-tick-rate`); a race of four without input finishes after 65.6 s, so the 110 s
  limit is shown with slow racers and on a course copy; all ten clean runs take the same time (no
  action changes the speed in Phase 01); the tick rate stays proposed; not reviewed yet.

## SESSION 6 CHECKPOINT AT 66 % (superseded by the block above where they differ)

_HEAD `d44dec7`, 2026-12-24._

**Goal:** finish the documents and get the default run green (the code and the suites were done).

**Done in session 6, in this order (real outputs go into COMMANDS.md section 6):**

1. `tools/dev/import` exit 0 at the start.
2. `docs/TECHNICAL_PLAN.md`: **TD-033** and **TD-034** inserted after TD-032; the rows A-022 and A-024
   gained "**Superseded by A-048**" / "**Superseded by A-049**".
3. `tools/dev/run_tests -- --filter=tests/data`: exit 1, 2 failed of 31 (`hazard_line` printed
   `0 , 0 , 0 , 0  and 0`: the constant `KINDS: Array[PackedStringArray]` of nested literals came out
   with empty texts). Fixed in `tests/data/test_course_data.gd` with three `PackedStringArray` constants
   (`KIND_FILES`, `KIND_SINGULAR`, `KIND_PLURAL`). Import exit 0; the data suites then pass: 4 suites,
   31 tests, 0 failed, `run_msec=2194`.
4. `tools/dev/run_tests -- --filter=tests/hygiene`: exit 1, one line of 101 columns
   (`tests/data/test_course_data.gd:175`); broken into two lines; import exit 0; hygiene passes (7 tests).
5. **`tools/dev/run_tests` (whole default run): exit 0, `TESTS_SUMMARY suites=55 tests=495 failed=0`,
   `run_msec=47077`.** First green default run of the task.

6. **Checkpoint at 66 % context (supervisor message).** After step 5 one test was **added and has NOT
   run yet**: `test_the_ranking_follows_scripted_racers_through_hits_and_a_fall_on_the_course` in
   `tests/race/test_race_progress.gd` (constants `COURSE_SCRIPTS`, `COURSE_MULTIPLIERS`,
   `COURSE_SECONDS` at the top of the file). Greybox course, four racers: slot 0 without input (falls
   into the gap), slots 1 to 3 driven by `clean_05`, `clean_07`, `clean_09` at 0.95, 1.0 and 1.05 of
   the base speed, 36 s of race time, ranking compared with `Kit.expected_ranking` after every tick.
   Its thresholds are guesses until it has run once: `presses >= 20`, `hits >= 4`,
   `harmed.size() >= 3`, slot 2 never hit, `falls == 1`, `put_back == 1`, the fall costs places,
   `seen.size() >= 4`. **If a threshold fails, read the printed numbers and set the threshold to what
   the race really does (the ranking equality itself must hold); if the test cannot be made green in
   two tries, delete the test and its three constants: the default run was green without it.**

### EXACT NEXT ACTION (session 6 from here, or session 7)

1. `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race/test_race_progress` (12 tests
   expected; fix the thresholds of the new test as said above), then
   `tools/dev/run_tests -- --filter=tests/hygiene` (line lengths of the new test).
2. `docs/KNOWN_ISSUES.md`: a dated note under the head ("Updated by task `01-race-simulation` on
   2026-12-24"); KI-013 row updated in place (the determinism that the design needs is tested for the
   project's own simulation on one machine: A-048, TD-034; Jolt's own determinism stays UNVERIFIED and
   nothing depends on it, TD-004 item 4); KI-042 moved to section E as resolved (the validation
   `RaceCourse.problems()` refuses a proxy between a gap and its serving anchor; test
   `test_a_gap_needs_an_anchor_with_nothing_between_the_two` in `tests/race/test_race_course.gd`; what
   remains: the state still remembers one spent proxy; generated courses of Phase 04 must pass the
   same validation); the count line updated (19 OPEN, 8 resolved, 42 entries).
3. `docs/TESTING_GUIDE.md`: head note; the note under the table of section 1 (default run now 55
   suites, 496 tests with the new test, about 48 s); section 3 "four areas" -> five; section 9: intro
   note, new row `tests/race` in 9.1 (8 suites; helpers `race_kit.gd`, `recording_pilot.gd`; tools
   `record_scripts.gd`, `finish_runs.gd`, `step_cost.gd`), `tests/data` row now 4 suites and 31 tests,
   `tests/architecture` unchanged (3, 23); 9.3: two new rows for `PINNED` in
   `tests/race/test_race_determinism.gd` and `tests/race/test_recorded_scripts.gd` and a paragraph on
   re-recording the scripts (`tools/dev/godot --headless -s res://tests/race/record_scripts.gd`); 9.4:
   one paragraph on `tests/data/test_course_data.gd`; a new 9.6 "The race tools" with the three
   commands, their exit codes and the label of the cost numbers. Budget note: the race suites cost
   about 20 s of the default run (47.1 s of 60 s); where to trim first is in the session 4 block.
4. `docs/DEVELOPMENT_STATUS.md`: one row in the "Phase 01 task log" table (Grep
   `01-collision-recovery` for the table and copy the column layout) and any count line beside it.
5. COMMANDS.md: append `## Session 6` with: 6.1 import at the start (exit 0); 6.2 the data suite
   after TD-033 (exit 1, the two `TEST_FAIL` lines with `0 , 0 , 0 , 0  and 0`, then the fix and the
   green run `suites=4 tests=31 failed=0 run_msec=2194`); 6.3 hygiene (exit 1, line 175 with 101
   columns; then `tests=7 failed=0 run_msec=2608`); 6.4 the first green default run
   (`TESTS_DURATION run_msec=47077`, `TESTS_INFO passed=495`, `TESTS_SUMMARY suites=55 tests=495
   failed=0`, all 55 `TEST_SUITE` lines with `failed=0`); 6.5 the new ranking test (first run and
   fixes); 6.6 the final `tools/dev/import`, the ten-finish command once more
   (`tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`,
   expect exit 0 and the same ten lines as section 5.2) and the final `tools/dev/run_tests`.
6. Structured output `complete` when the final import and default run are green and under 60 s.

**State of the tree at this checkpoint:** everything of steps 1 to 5 above is on disk and was green in
the default run of step 5; only the new ranking test is unverified. `finish_runs.jsonl` (ten clean
lines), `finish_runs_120.jsonl`, `finish_runs_wrong_speed.jsonl` and `step_cost.log` are in the
evidence folder and unchanged since session 5; no simulation code changed in session 6.

## END OF SESSION 5: STATUS PARTIAL (supervisor's 76 % context message). SUPERSEDED BY THE BLOCK ABOVE

_HEAD `d44dec7`, 2026-12-24._

_Session 5 in one line: `finish_runs.jsonl` (ten clean, exit 0), `step_cost.log`, the architecture suites
and all of `docs/ARCHITECTURE.md` are done; **the default run is still red** because
`tests/data/test_course_data.gd` needs TD-033 in `docs/TECHNICAL_PLAN.md`, which is not written yet. Open:
TD-033, TD-034, KNOWN_ISSUES, TESTING_GUIDE, DEVELOPMENT_STATUS, the final import and default run._

_Do not re-read `docs/ARCHITECTURE.md`, the race code or the suites: they are done. The whole default run
was **never made in sessions 4 and 5** (estimate: about 49 s; 27.2 s before the race suites, about 20.3 s
for them with the new test, about 1.5 s more for the new test and the data suite)._

### Done and verified in session 5 (real outputs in COMMANDS.md sections 5.1 to 5.5)

- Start state: `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/race` 8 suites, 68 tests,
  0 failed, `run_msec=20353`.
- `tests/race/finish_runs.gd` written (arguments `--out` required, `--rate`, `--speed`; exit 0 all clean,
  1 not clean, 2 usage). The command of the task ran with **exit 0, ten clean lines**:
  `development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`. Also `finish_runs_120.jsonl`
  (`--rate=120`, exit 0), `finish_runs_wrong_speed.jsonl` (`--speed=18`, exit 1 as intended) and the usage
  error (exit 2).
- `step_cost.log` written by `step_cost.gd --out=...` (five runs): one racer 20.97 / 21.24 µs per step
  (60 / 120 per second), four scripted 71.09 / 68.54 µs, four without input 65.51 / 69.12 µs; restore
  53 µs (1 racer) and 160 µs (4); restore plus replay of 30 ticks median 698 / 700 µs (1 racer) and
  2320 / 2343 µs (4), p95 835 / 830 and 2845 / 2755, max 1039 / 1073 and 4302 / 4291; snapshot 282 and
  969 bytes; 0 wrong replays of 814. Race of four without input: `all_finished` after 65.583 s (60/s).
- `tests/architecture/test_interface_document.gd` (`IMPLEMENTED` += 11 race classes) and
  `test_layer_rules.gd` (11 scripts, `>= 30`) edited. **`tools/dev/run_tests -- --filter=tests/architecture`
  passes: 3 suites, 23 tests, 0 failed, `run_msec=2322`** (after the ARCHITECTURE edits; COMMANDS.md 5.6).
- `docs/ARCHITECTURE.md` is **done**: header, 1.1, 1.3 (`resources/maps`), 2.2 intro, 3.3, section 4 state
  paragraph, 4.1 (tick 0), 4.4, 4.5 last sentence, 4.6 (blocks and "How a race runs"), 4.7 (`RaceEventBus`),
  4.10 rows, new 4.16 (six blocks, event table, rules) and 4.17 (refinements), section 5 state paragraph
  and the Race row.
- `tests/data/test_course_data.gd` written (9 tests). Its first run failed to load (a packed array in a
  `const`: `SCRIPT ERROR: Parse Error: Assigned value for constant "ROWS" isn't a constant expression`,
  exit 1, `suites=4 tests=22 failed=1`); fixed with a function `rows()`. **Not run since the fix.** It
  needs these exact fragments in `docs/TECHNICAL_PLAN.md` (TD-033), each as a table row:
  `| `course_id` | `greybox_01` |`, `| `route_length_m` | 760.0 m |`, `| `finish_s` | 720.0 m |`,
  `| `checkpoints` | 190.0, 370.0 and 550.0 m |`, `| `start_lanes` | 2, 1, 3 and 0 |`,
  `| `countdown_seconds` | 3.0 s |`,
  `| `anchors` | 195.0, 290.0, 375.0 and 555.0 m, each in lane 2 |`,
  `| `row_s`, `row_cells` | 32 rows with 70 proxies: 24 low barricades, 22 overhead signs, 22 full blockers, 1 gap and 1 scheduled blocker |`.

### EXACT NEXT ACTION, in this order

0. **Done after the checkpoint (COMMANDS.md 5.6):** the test
   `test_slow_racers_without_input_meet_the_limit_of_the_data_file` in `tests/race/test_race_simulation.gd`
   (unchanged course, its 110 s limit, `speed_multipliers` [0.5, 0.4, 0.3, 0.2], no input -> `race_ended`
   with `time_limit` in tick `start + limit - 1`, all `did_not_finish`, ranking by progress = [0, 1, 2, 3]).
   `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/race/test_race_simulation`: **14 tests,
   0 failed, `run_msec=5592`** (the new test costs about 1.5 s; drop it only if the default run comes near
   58 s). **Done:** the rows **A-048** (supersedes A-022) and **A-049** (supersedes A-024) stand after
   A-047 in `docs/TECHNICAL_PLAN.md`; both name TD-034, which does not exist yet.
1. `docs/TECHNICAL_PLAN.md`: insert after TD-032 (before `## 3. Technical approach per phase`; format of
   TD-031: Context, Decision with numbered items, Alternatives, Consequences, Status, Links):
   **TD-033** "The race: tick 0, countdown and hard limit in ticks, the first race events, the rules of a
   race and the greybox course". Items (all verified against the code in session 5; ARCHITECTURE 4.1, 4.6
   and 4.16 already say the same and can be copied from): (1) tick 0 = first countdown tick, C =
   `seconds_to_ticks(countdown_seconds)`, ticks 0 to C-1 move nobody and drop presses, tick C publishes
   `race_started`, race time = tick - C for proxies, schedules, the limit and the script times; (2) hard
   limit L = `seconds_to_ticks(time_limit_seconds)` racing ticks, end in the tick of the last finish
   (`all_finished`) or in racing tick L-1 (`time_limit`), `did_not_finish`, nothing changes afterwards;
   finish grace and shared future start tick are Phase 05; quote of 04: "Race ends when all racers finish
   or after a proposed 12-second grace following first finish, with a hard limit (e.g. 110 seconds) if
   nobody finishes"; (3) one to four racers, non-blocking, `speed_multipliers` as a refinement until
   FLOW, inputs only of the simulated tick, a finished racer runs out with multiplier 0; (4) progress:
   `s0 < gate <= s1`, own stage only, fraction (gate - s0) / (s1 - s0), finish order tick, fraction, slot,
   ranking finished first then stage, progress, earlier entry tick, slot; (5) anchors with `s` at most the
   gate of the racer's stage; (6) the seven events, their order in a tick, ids from `first_event_id`, the
   catalogue as constants of `RaceEvents` (a data file comes with Phase 09), `RaceEventBus`; (7) snapshot
   = s32 version 1 + `RaceState` bytes (282 / 969 bytes for 1 / 4 racers), what `restore` refuses;
   (8) course validation incl. KI-042; (9) **the table of the course**, whose rows must hold the eight
   fragments above exactly; reasons verified in session 5: `route_length_m` 760.0 m = 40 m of surface
   behind the gate; `finish_s` 720.0 m = 60 s at 12 m/s and 40 s at 18 m/s; checkpoints = four stages of
   190, 180, 180 and 170 m, each gate at least 10 m from the rows before and after it; start lanes: slot 0
   in the middle lane, lane 4 free; `countdown_seconds` 3.0 s: 08 names "3/2/1/GO", one second per count is
   the plan value; `time_limit_seconds` 110.0 s from 04; anchors 5 m behind each checkpoint and one 7.5 m
   before the near edge of the gap (297.5 m); rows every 20 m from 40 to 700 m, none at 380, 440 and 660 m,
   the scheduled blocker at 424 m; also rows `| `lane_count` | 5 |` and `| `lane_width_m` | 2.2 m |` for
   completeness; (10) recorded scripts (seconds of race time, tick = start + round(t * rate)), the pilot
   is a test tool, the checker; (11) **a race of four without input finishes** on the course after
   65.583 s (60/s; slot 0: 13 hits and 1 fall, slots 1 to 3: 14 hits each), so the 110 s limit is shown
   by the test of item 0 with slow racers and by the 8 s copy; never claim that a race at base speed
   without input reaches the limit.
   **TD-034** "A race is reproducible on the reference PC (A-048); step and replay cost on the greybox
   course (TD-004 item 6, the rest)": pinned race of four (`clean_01`, `clean_05`, `clean_07`, `clean_09`):
   60/s final `6bc9e1efe0d7b5e4`, samples `2714efda04ce03df`; 120/s final `5038ff0b10357d6d`, samples
   `586762fff1c8f973`; six snapshot windows with replay of 30 ticks; 14 scripts pinned per rate; the
   ten-finish command twice in two processes with identical lines; 814 replays, none wrong; the cost
   numbers of the block above with the label "headless editor-binary numbers, not frame times"; reading:
   a step of four racers is 0.4 % of a 16.67 ms tick interval and 0.8 % of 8.33 ms; a restore with a
   replay of 30 ticks of four racers is 2.3 ms in the median and 4.3 ms at most, 28 % and 52 % of an
   8.33 ms frame, so TR-03 stays open for the client replay of Phase 05; TD-004 item 6 is complete with
   TD-032; unverified: exported build, other machines.
2. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/data` (expect 4 suites, the new one with 9
   tests, 0 failed); `-- --filter=tests/hygiene`.
3. `docs/KNOWN_ISSUES.md`: KI-013 updated, KI-042 (the course validation refuses a proxy between a gap and
   its anchor). `docs/TESTING_GUIDE.md` section 9 (race suites, the two tools, re-pinning names
   `test_race_determinism.gd` and `test_recorded_scripts.gd`, re-recording). `docs/DEVELOPMENT_STATUS.md`
   task log row (Grep `01-collision-recovery` for the table) and counts.
4. `tools/dev/import`, then `tools/dev/run_tests` (exit 0, under 60 s); add a COMMANDS.md section for
   session 6 with the data suite after TD-033, the hygiene suite and the final outputs (5.6 already
   holds the load failure of the data suite, the architecture suites and the new limit test).
5. Structured output `complete` only when step 4 is green; else `partial`.

### Known red state at the end of session 5

- `tools/dev/run_tests` would exit 1: `tests/data/test_course_data.gd` fails until TD-033 holds its eight
  fragments (two tests: the cited fragments, the layout lines). Nothing else is known to fail; the
  hygiene suite has not run on `tests/race/finish_runs.gd`, `tests/data/test_course_data.gd` and the new
  test (line length over 100 columns is the likely finding, if any).
- `docs/KNOWN_ISSUES.md`, `docs/TESTING_GUIDE.md` and `docs/DEVELOPMENT_STATUS.md` were not touched in
  session 5.

## END OF SESSION 4: STATUS PARTIAL (supervisor's 76 % context message). SUPERSEDED BY THE BLOCK ABOVE

_Session 4 in one line: all eight race suites exist and pass (68 tests, COMMANDS.md 4.8) and the cost
tool exists; `finish_runs.jsonl`, the data suite, the two architecture suites and every document are
still open, so the default run still exits 1._

_This block supersedes the "SESSION 4 PROGRESS" block and the session 3 block below wherever they
differ. Do not re-read the race code or the suites: they are done. Read only what a step names._

### Verified state at the end of session 4 (2026-12-24, HEAD `d44dec7`)

- `tools/dev/import` exit 0. `tools/dev/run_tests -- --filter=tests/race`: **8 suites, 68 tests, 0
  failed, 20.5 s** (COMMANDS.md 4.8). After that run four over-long lines of `test_race_events.gd` were
  broken; that suite (6 tests) and `--filter=tests/hygiene` (7 tests) pass again (4.9). The seven other
  race suites were not re-run after that edit, which touched no other file.
- **The default run was not made in session 4.** It still exits 1 until step 2 and step 5 are done (the
  two failures of `tests/architecture/test_interface_document.gd`, COMMANDS.md 3.1). Estimated duration
  about 46 s (27.2 s before the race suites, plus about 18.6 s for them): estimated, not measured.
- COMMANDS.md is complete up to section 4.9. `finish_runs.jsonl` does **not** exist.

### Files of session 4 (all in `tests/race`, all passing)

| File | Tests | Holds |
|---|---|---|
| `test_race_simulation.gd` | 13 | set-up for 1 to 4 racers; 20 refused set-ups; countdown; the copy (hash unchanged); set-up changed after `setup`; inputs of other ticks and slots; hard limit on a course copy with 8 s; countdown and limit as data; four overlapping racers equal their solo runs; own speed; finished racer; snapshot bytes; 22 `restore` refusals |
| `test_race_determinism.gd` | 5 | race of the slots 0 to 3 (`clean_01`, `clean_05`, `clean_07`, `clean_09`); two runs per rate (static cache); `PINNED` final and samples hash per rate; six snapshot windows, restore into a new race, replay of `max_replay_ticks` with the hash and the events of every tick; other inputs or course give another state |
| `test_race_events.gd` | 6 | catalogue and order; natural clean race; natural minor hit (proxy 12); major hit (proxy 202, state written at 395 m); fall (gap 142, from 291 m) with the stage rule; all seven types in one tick |
| `test_race_event_bus.gd` | 8 | once, in id order, repeated id dropped, lower id dropped, predicted dropped, `publish_all`, two races of one match |
| `test_recorded_scripts.gd` | 9 | 14 scripts as data; ten clean ones differ; clean at 60 and at 120 (two runs each, `verdict`, `take_engine_errors`); `clean_18` at 18 m/s; three recovery scripts finish, one hit per proxy, nothing misplaced; what the checker refuses; `InputScriptPlayer`; `RaceInputScript.problems`; `PINNED` hash at the finish of all 14 scripts per rate |
| `step_cost.gd` (tool) | - | `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=<n> --out=<file>`; ran with `--runs=1` only (COMMANDS.md 4.4); **the `--out` branch has never run** |

### EXACT NEXT ACTION, in this order (session 5)

0. `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race` (expect 8 suites, 68 tests, 0
   failed, about 20 s).
1. `tests/data/test_course_data.gd` with `tests/data/default_table.gd` (pattern:
   `tests/data/test_obstacle_data.gd`): `lane_width_m` 2.2 (fragment `| Lane width | 2.2 m |` of 01),
   `lane_count` 5 (`Five lanes as default`, MASTER), `time_limit_seconds` 110.0 (`hard limit (e.g. 110
   seconds)` of 04), `countdown_seconds` 3.0 as a plan value whose fragment must stand in the new
   TD-033 (write the TD-033 row first, then the fragment); every exported value written in the course
   file (`explicit_value_problems`). Check each fragment with Grep in the pack file before using it.
2. `tests/architecture/test_interface_document.gd`: `IMPLEMENTED` += `RaceEvents`, `RaceEventBus`,
   `RaceCourse`, `RacerState`, `RaceState`, `RaceSetup`, `RaceProgressTracker`, `RaceSimulation`,
   `RaceInputScript`, `InputScriptPlayer`, `CleanFinishChecker`. `test_layer_rules.gd`:
   `KNOWN_SIMULATION_SCRIPTS` += the eleven `res://scripts/race/*.gd`, and `scripts.size() >= 30`.
3. `tests/race/finish_runs.gd` (`extends SceneTree`; pattern and helpers: `step_cost.gd` for arguments
   and the file, `Kit.play` for the races). `--out=<file>` is required. `OS.add_logger(capture)` with
   `preload("res://tests/harness/engine_error_capture.gd").new()`, `capture.drain_errors().size()` after
   the two runs of each script, `OS.remove_logger(capture)` at the end. Rate = `ticks_per_second` of
   `resources/movement/simulation_config.tres` (`Kit.load_simulation().ticks_per_second`). For each of
   `Kit.CLEAN_SCRIPTS`: `Kit.play` twice, `verdict(second checker, engine errors)`; one JSON line
   (`JSON.stringify`) with `script`, `seed`, `tick_rate`, `finish_tick`, `finish_fraction`,
   `checkpoints`, `hits`, `recoveries`, `stalled_ticks`, `overlap_ticks`, `engine_errors`,
   `hashes_equal`, `clean`, and also `falls`, `final_hash`, `samples_hash` (hash over the hashes of every
   60th tick: `clean_02` and `clean_03` share the final hash and differ there), `problems`. Exit 1 unless
   all ten are clean. Then run exactly
   `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
   and record the command, the output, the exit code and the ten lines in COMMANDS.md.
4. `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/01-race-simulation/step_cost.log`
   (default five runs): the numbers to cite in TD-034, with the label "headless editor-binary numbers,
   not frame times".
5. Documents: the list of step 5 of the session 3 block below is still exact. Facts to state there:
   - A race of four **without input finishes** on the greybox (`all_finished` after 65.6 s of race time;
     slot 0: 13 hits and 1 fall; the slots 1 to 3: 14 hits each; COMMANDS.md 4.4). The hard limit is
     shown on a course copy with a limit of 8 s. Never claim that the 110 s limit is reached without input.
   - Step cost, one run: about 21 µs for one racer and 63 to 71 µs for four, at both rates; restore 53 /
     160 µs; restore with a replay of 30 ticks 0.70 / 2.33 ms (median). Replace by the five-run numbers.
   - `RaceSetup.speed_multipliers` is a refinement of this task; the event catalogue is a table of
     constants in `scripts/race/race_events.gd`; the recording pilot is a test tool, not an AI.
   - TESTING_GUIDE 9.3 (re-pinning) must name the two new `PINNED` tables
     (`test_race_determinism.gd`, `test_recorded_scripts.gd`).
   - The blocks of ARCHITECTURE section 4 must hold every public declaration and `_init` of each of the
     eleven scripts, exactly as written there, and the words "Implemented by task"; the interface suite
     prints each difference, so write the blocks, run `--filter=tests/architecture`, and fix what it prints.
6. `tools/dev/import`, then `tools/dev/run_tests` (exit 0, under 60 s); both outputs into COMMANDS.md.
   If the default run comes near 55 s: the second run of each clean script needs hashes only (a loop
   without a checker saves about 1.3 s), and `SHARED_SECONDS` of `test_race_simulation.gd` can go down.
7. Handover, `docs/DEVELOPMENT_STATUS.md` row, structured output `complete` only when 6 is green.

## SESSION 4 PROGRESS (superseded by the block above where they differ)

- Verified at the start: `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=tests/race` 3 suites,
  27 tests, 0 failed.
- **Written and passing**: `tests/race/test_race_simulation.gd` (13 tests, first run green; includes the
  `restore` refusals of step 1 and the hard limit on a course copy with an 8 s limit).
- **Written and run**: `tests/race/step_cost.gd` (`--runs=<n>`, `--out=<file>`). First run (`--runs=1`):
  about 21 µs per step for one racer, about 70 µs for four, at both rates; restore 53 / 160 µs; restore
  plus replay of 30 ticks 0.7 / 2.3 ms (median); 0 wrong replays. **A race of four without input
  finishes on the greybox course** (`all_finished` after 65.6 s of race time, 13 to 14 minor hits per
  racer, one fall): the hard limit of 110 s is not reached, as session 3 predicted.
- A filtered run has a base cost of about 1.95 s (`--filter=tests/core/test_input_frame`), so the three
  early race suites cost about 2.6 s and `test_race_simulation.gd` about 2.2 s of the default run.
- **Written, run once, then pinned**: `tests/race/test_race_determinism.gd` (5 tests; one race of the
  slots 0 to 3 with `clean_01`, `clean_05`, `clean_07`, `clean_09`, two runs per rate shared through a
  static cache, six snapshot windows with restore and replay of `max_replay_ticks`). The first run
  failed only on the two pin checks, as intended, and printed: 60/s final `6bc9e1efe0d7b5e4`, samples
  `2714efda04ce03df`; 120/s final `5038ff0b10357d6d`, samples `586762fff1c8f973`. These values are now
  in `PINNED`. After pinning, `SHORT_RACE_SECONDS` went from 6.0 to 4.5 and one repeated short run was
  removed: **the suite has not run since these two edits** (it costs about 2.7 s of the default run).
- **Written, NOT RUN YET (context was at 65 % when they were written)**:
  `tests/race/test_race_event_bus.gd` (8 tests) and `tests/race/test_race_events.gd` (6 tests: catalogue
  and the helper `sequence_problems`; natural clean race of `clean_01`; natural minor hit of proxy 12;
  major hit of proxy 202 from a written state at 395 m; fall into gap 142 from 291 m with the stage
  rule; all seven types in one tick on a built course). Neither was imported or run: expect small
  fixes (line length over 100 columns, a wrong expectation).
- COMMANDS.md has **no section of session 4 yet**. Outputs to record there (all real, from this
  session): import exit 0; `--filter=tests/race` 3 suites 27 tests 0 failed `run_msec=4518`;
  `--filter=tests/race/test_race_simulation` 13 tests 0 failed `run_msec=4123`;
  `--filter=tests/core/test_input_frame` 5 tests `run_msec=1944` (base cost);
  `--filter=tests/race/test_race_determinism` exit 1 with the four pin lines above, `run_msec=4716`;
  `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=1` exit 0 (numbers above; run it
  again with `--out=res://development/autonomy/evidence/01-race-simulation/step_cost.log` and the
  default 5 runs, and copy that output).

### EXACT NEXT ACTION of session 4

1. `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race/test_race_determinism` (expect 5
   tests, 0 failed), `-- --filter=tests/race/test_race_event` (both event suites, first run; fix what
   fails) and `-- --filter=tests/hygiene` (line lengths of the new files).
2. (done in writing, see above) `tests/race/test_race_events.gd`.
3. `tests/race/test_recorded_scripts.gd` (pin the final hash of all 14 scripts per rate there),
   `tests/data/test_course_data.gd`, the two architecture suites, `tests/race/finish_runs.gd` and its
   run, the documents, the final import and default run. Details in the session 3 list below.
4. Budget: the default run was 27.2 s before the race suites; early race suites about 2.6 s, simulation
   suite 2.2 s, determinism 2.7 s. The 40 races of the recorded scripts are estimated at 6 to 9 s. If
   the default run comes near 50 s, shorten `SHARED_SECONDS` and the per-tick snapshot comparison in
   `test_race_simulation.gd` first.

## END OF SESSION 3: STATUS PARTIAL (supervisor's 75 % context message). READ THIS FIRST

_Session 3 in one line: the code was reviewed, `restore` was tightened, the test kit was extended and three
of the race suites exist and pass (27 tests, COMMANDS.md 3.3); six suites, the two tools, every document
and `finish_runs.jsonl` are still open. The default run still exits 1 (interface document suite)._

_2026-12-24, HEAD `d44dec7`. Trust the files on disk. Do not re-read the big documents in full
(ARCHITECTURE is 1600 lines; rows of DEVELOPMENT_STATUS are thousands of words): use Grep and anchors.
The race code, the course and the recorded scripts were read in full in session 3 and found to match
"Design as built" below; they need no second reading before the suites are written._

### What exists and how far it is verified

| Item | Files | Verified by |
|---|---|---|
| Race code (S layer) | `scripts/race/`: `race_events.gd`, `race_event_bus.gd`, `race_course.gd`, `racer_state.gd`, `race_state.gd`, `race_setup.gd`, `race_progress_tracker.gd`, `race_simulation.gd`, `race_input_script.gd`, `input_script_player.gd`, `clean_finish_checker.gd` | `tools/dev/import` exit 0. `tests/hygiene` and `tests/architecture/test_layer_rules.gd` pass with them (COMMANDS.md 3.1). **No race suite has run yet** |
| Greybox course | `resources/maps/greybox_course.tres` (32 rows, 70 proxies; gap id 142, scheduled blocker id 202, first low barricade id 12; row 280 m has proxies 131 and 133) | Loads; `problems()` empty in the recording tool |
| Recorded scripts | `resources/maps/greybox_scripts/`: `clean_01` to `clean_10`, `clean_18`, `recovery_minor`, `recovery_major`, `recovery_fall` | Recording tool, COMMANDS.md 2.2 (engine errors not counted there) |
| Test kit | `tests/race/race_kit.gd`: session 3 added `load_open_course`, `read_state`, `snapshot_of`, `write_state` (state -> bytes -> `restore`), `step_idle`, `skip_countdown`, `events_of`, `expected_ranking` (independent order by TD-005); `load_course` now duplicates every packed array | Used by the two suites below, which passed |
| Suites that **ran and passed** | `tests/race/test_race_course.gd` (13 tests: structure, ids, world mapping, `problems()` on broken copies, copy isolation), `tests/race/test_course_safe_options.gd` (3 tests: the pilot drives a racer past every proxy from 1 s before it, at 12 and 18 m/s, both rates; 8 schedule phases near the scheduled blocker), `tests/race/test_race_progress.gd` (11 tests: tracker units, checkpoints in order and out of order, hand-computed finish fraction, ranking at every tick of a staggered race of four on an open course, tie rule, finish order in one tick) | `tools/dev/run_tests -- --filter=tests/race`: `TESTS_SUMMARY suites=3 tests=27 failed=0`, `run_msec=4583` (COMMANDS.md 3.3); `--filter=tests/hygiene` passes with the new files (3.4) |
| Code changed in session 3 | `scripts/race/race_simulation.gd` `restore`: now also refuses a ranking that is not every racer slot once, `COUNTDOWN` that does not fit `tick <= start_tick`, a negative `next_event_id`. `tests/race/recording_pilot.gd`: new `restart(pilot_seed)` | Imported (exit 0); the three suites pass with it. **The new refusals have no test yet** |
| Evidence | `development/autonomy/evidence/01-race-simulation/COMMANDS.md` sections 2.1, 2.2, 3.1 | Real outputs |

State of the default run at the start of session 3 (COMMANDS.md 3.1): `tools/dev/import` exit 0;
`tools/dev/run_tests` **exit 1**: 46 suites, 417 tests, 2 failed, 27.2 s. Both failures are in
`tests/architecture/test_interface_document.gd`: the blocks of `RacerState`, `RaceState`, `RaceSetup`,
`RaceSimulation`, `RaceEventBus` in ARCHITECTURE section 4 still say "Proposed" and differ from the scripts.

### EXACT NEXT ACTION, in this order

0. `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race` (each alone): expect 3 suites,
   27 tests, 0 failed, about 4.6 s. Nothing is known to be broken. The whole default run was last made
   at the start of session 3 (exit 1, the two interface-document failures); it stays red until step 5.
1. The `restore` change is **made** (see the table) and has no test yet: its refusals belong into
   `test_race_simulation.gd` (below).
2. Remaining suites in `tests/race/` (extend `res://tests/harness/suite.gd`;
   `const Kit := preload("res://tests/race/race_kit.gd")`; loop over `Kit.RATES`; no literal tick count;
   long suites override `get_timeout_msec()`; lines at most 100 columns, tabs count 4). The first one,
   `test_race_progress.gd`, is **written** as described here; start with `test_race_simulation.gd`:
   - `test_race_progress.gd` (written): tracker units (`stage_progress`, `crossing_fraction`: `s0 < gate <= s1`);
     **checkpoints in order**: with `Kit.write_state` put a racer beyond checkpoint 0 without crossing
     it -> stage stays 0, no event, it crosses the finish gate without finishing, race ends by a short
     `time_limit_seconds` on a course copy with `did_not_finish`; control: placed half a step before
     each gate in order it advances and finishes. **Finish fraction**: last stage, `forward_speed` =
     base speed, `s0 = finish - share * step` (`step = base_speed * tick_seconds`, shares 0.125, 0.5,
     0.875; not 1.0, rounding) -> `finished` in that tick with fraction = share within 1e-9 and
     magnitude `(racing_tick + fraction) * tick_seconds`; also the natural finish of `clean_01` against
     `(finish - s_before) / (s_after - s_before)`. **Ranking**: `Kit.load_open_course([60,120,180], 240)`,
     four racers, `speed_multipliers` [0.7, 1.0, 1.2, 1.5], after the countdown staggered by an edit
     (s = 45, 30, 15, 0) so that the fast ones overtake; at every tick `state.ranking ==
     Kit.expected_ranking(state, course)`, at least 4 different rankings seen, `finished` events in
     finish order with `place_after` 1 to 4. **Ties**: `RaceProgressTracker.rank` on built `RacerState`s
     (entry tick before slot; finished by tick, fraction, slot; finished before unfinished) and two
     racers with equal progress in a race. **Finish order in one tick**: fractions 0.75 (slot 0), 0.25
     (slots 1 and 3), slot 2 one tick later -> order 1, 3, 0, then 2.
   - `test_race_simulation.gd`: set-up for 1 to 4 racers (start lanes, tick 0, `COUNTDOWN`, start tick =
     `seconds_to_ticks(3.0)`, limit = 110 s); refused set-ups (`get_setup_problems`, `step` and
     `restore` of an unusable race); countdown moves nobody and drops presses, `race_started` in
     `get_start_tick()`; **copy**: change the copy, `state_hash()` unchanged; inputs of another tick or
     slot are no input; **hard limit**: course copy with `time_limit_seconds` 8 and no input ->
     `race_ended` tag `time_limit` in tick `start + limit - 1`, nobody finished, all `did_not_finish`,
     ranking = `Kit.expected_ranking`, a later step changes nothing; countdown and limit follow the
     course data; four racers in one race each equal their solo run (first 20 s, sampled) although
     their bodies overlap; independent speed with multipliers; a finished racer takes no input and
     stops before `route_length_m`; `restore` refusals (version, short, long, match, race, start tick,
     racer count, slot, stage, negative tick, and the two of step 1) leave the hash unchanged.
   - `test_race_determinism.gd`: one race of slots 0 to 3 with `clean_01`, `clean_05`, `clean_07`,
     `clean_09`; hash at every 60th tick and at the end; two runs equal; `PINNED` per rate (final hash
     and hash over all samples, as in `tests/movement/test_hazard_run.gd`; run once, copy the values
     that the failing check prints, record that run in COMMANDS.md); snapshot at about 40 ticks ->
     `restore` into a fresh `RaceSimulation` with the same set-up -> replay `config.max_replay_ticks`
     ticks -> every replayed tick has the hash of the first run. Also pin the final hashes of the three
     recovery scripts if cheap.
   - `test_race_events.gd`: natural races: `race_started` first with `first_event_id`, ids +1, order of
     types inside a tick as `RaceEvents.ORDER`, slots rising inside a type, `checkpoint_passed` in the
     tick that crosses the gate, `hit`/`fell` in the tick in which the recovery starts (proxy ids 12,
     202, 142, tags), `recovered` exactly minor/major/fall recovery ticks later, `finished` in
     `finish_tick`, `race_ended` last. **All seven types in one tick** on a built course (start lanes
     0 to 3, one checkpoint at 40, finish 100, low barricade lane 1 at 60, gap lane 2 at 70 with anchor
     at 64, `time_limit_seconds` of one tick), state written at `tick == start_tick`: slot 0 at 39.95
     in a minor recovery with 1 tick left (checkpoint + recovered), slot 1 at 59.45 (hit), slot 2
     airborne at s 70, height 0, coyote 0 (fell), slot 3 at 99.95 in the last stage (finished).
     `test_race_event_bus.gd`: once, in id order, repeated id dropped, lower id dropped, predicted
     event dropped, `publish_all`, `last_event_id`.
   - `test_recorded_scripts.gd`: ten clean scripts by `CleanFinishChecker.verdict` at both rates with
     `take_engine_errors()` empty; scripts differ pairwise; `clean_18` clean with base speed 18;
     recovery scripts finish, `get_hits_by_proxy()` values all 1, `misplaced_recoveries` 0, s never
     jumps forward; checker refuses: hits, falls, stalls, overlap, engine errors > 0, other hashes, not
     observed from tick 0; `RaceInputScript.problems`; `InputScriptPlayer` tick conversion.
   - `tests/data/test_course_data.gd` with `tests/data/default_table.gd`: `lane_width_m` 2.2 (fragment
     `| Lane width | 2.2 m |` of 01), `lane_count` 5 (`Five lanes as default`, MASTER),
     `time_limit_seconds` 110 (`hard limit (e.g. 110 seconds)` of 04), `countdown_seconds` 3.0 as a plan
     value whose fragment must stand in the new TD-033; every exported value written in the file.
   - `tests/architecture/test_interface_document.gd` `IMPLEMENTED` += the eleven race classes;
     `test_layer_rules.gd`: the eleven scripts in `KNOWN_SIMULATION_SCRIPTS`, `scripts.size() >= 30`.
3. `tests/race/finish_runs.gd` (`extends SceneTree`; `--out=<file>` through
   `res://scripts/boot/user_args.gd`; `OS.add_logger` with `tests/harness/engine_error_capture.gd`;
   rate = `ticks_per_second` of the data file; for each of `Kit.CLEAN_SCRIPTS`: `Kit.play` twice,
   `verdict(second, engine errors)`; one JSON line with script, seed, tick_rate, finish_tick,
   finish_fraction, checkpoints, hits, recoveries, stalled_ticks, overlap_ticks, engine_errors,
   hashes_equal, clean; exit 1 unless all ten are clean). Run exactly
   `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
   and record command, output and exit code in COMMANDS.md.
4. `tests/race/step_cost.gd` (`Time.get_ticks_usec`; microseconds per step for 1 and 4 racers at 60 and
   120; `restore` plus replay of 30 ticks; workloads: solo `clean_01`, four scripted, four without
   input, and print how the race without input ended). Label: "headless editor-binary numbers, not
   frame times".
5. Documents (append-only registers): `docs/ARCHITECTURE.md` (1.1 state column; 1.3 `resources/maps`;
   2.2 state note; 3.3 determinism bullet; section 4 state paragraph; 4.1 tick 0; 4.4, 4.6, 4.7 blocks
   rewritten to every public declaration and `_init` of the scripts and marked "Implemented by task
   `01-race-simulation`"; 4.5 last sentence; 4.10 rows; new 4.16 "Race" with the blocks of the six other
   classes and the rules; 4.17 refinements; section 5 row). `docs/TECHNICAL_PLAN.md` after TD-032:
   **TD-033** (tick 0, countdown in ticks, hard limit, events and order, race rules, plan values with
   the row for `countdown_seconds`), **TD-034** (A-022 evidence; TD-004 item 6 step and replay cost with
   the log), new A entries after A-047 that supersede A-022 and A-024. `docs/KNOWN_ISSUES.md` KI-013 and
   KI-042. `docs/DEVELOPMENT_STATUS.md` task log row and counts. `docs/TESTING_GUIDE.md` section 9.
6. Final `tools/dev/import` and `tools/dev/run_tests` (exit 0, under 60 s), outputs into COMMANDS.md.

### Findings of session 3 that the documents must state

- **A race without input on the greybox probably finishes** (not yet run): a hit of a low barricade, an
  overhead sign or a full blocker is a minor hit (only the scheduled blocker has the tag `major`), a
  minor hit does not stop a racer, and after its fall the gap is the spent proxy. So the hard limit is
  shown on a course copy with a short `time_limit_seconds`; the step-cost tool prints how the real
  race without input ends. Say this plainly in TD-033 and in the status row; never claim the opposite.
- `Resource.duplicate()` may share packed arrays with the cached data file (the offline API reference
  has no text for it); `Kit.load_course` therefore duplicates each array, and
  `test_a_copy_of_the_course_for_a_test_leaves_the_data_file_as_it_is` guards it.
- Budget: the default run was 27.2 s; the three race suites add 4.6 s (the split is not measured; the
  safe-option suite with its about 420 pilot runs is the likely largest part, and `restart` did not make
  it visibly cheaper). The six suites to come should stay near 8 s together so that the default run
  stays well under 60 s: the 40 clean races of `test_recorded_scripts.gd` are the largest item. Measure
  with `tools/dev/run_tests -- --filter=tests/race` after each suite.
- Patterns that work in the written suites (copy them): `Kit.read_state` -> change -> `Kit.write_state`
  returns `OK` at `tick == start_tick` with phase `COUNTDOWN` and at any later tick with `RACING`;
  `Kit.step_idle(simulation, 1)` returns the events of one tick; a tag list is compared as
  `[RaceEvents.TAG_TIME_LIMIT] as Array[StringName]`; with `forward_speed` = base speed a racer moves
  exactly `base_speed * tick_seconds` per tick.

### Design as built (the code is the truth)

- **Tick 0** is the first tick of the countdown. Countdown C = `seconds_to_ticks(course.countdown_seconds)`
  (3.0 s). Ticks 0 to C-1 move nobody and drop every press. Tick C is the first racing tick: its step
  returns `race_started`. Proxies and schedules are evaluated at the racing tick (tick - C). Hard limit
  = `seconds_to_ticks(course.time_limit_seconds)` racing ticks (110 s); the race ends in the tick in
  which the last racer finishes or in the last tick of the limit (`race_ended` with `all_finished` or
  `time_limit`; unfinished racers get `did_not_finish`). After the end `step` returns nothing and
  changes nothing. A finished racer takes no input and runs out with multiplier 0.
- **Course**: rows of cells (`row_s`, `row_cells`, `shape_keys`, `shapes`); proxy id = (row + 1) * 10 +
  lane. `problems()` holds the KI-042 rule (no proxy between a gap and its anchor).
- **Progress**: a gate is crossed when `s0 < gate <= s1`, only the gate of the racer's stage; fraction
  = (gate - s0) / (s1 - s0). Ranking: finished first (tick, fraction, slot), then stage, progress,
  earlier stage entry tick, slot. Anchors passed to the integrator: those with `s` at most the gate
  that ends the racer's stage.
- **Events** in a tick: race_started, checkpoint_passed, hit, fell, recovered, finished, race_ended;
  inside a type by slot, `finished` by fraction then slot. Ids from `RaceSetup.first_event_id`, +1 each.
  `hit`/`fell`/`recovered` carry the proxy id in `magnitude`; `finished` the race time in seconds.
- **Inputs**: `inputs[slot]`; null, a missing entry or a frame whose `tick` is not the simulated tick
  is no input. **Snapshot**: s32 `SNAPSHOT_VERSION` then `RaceState` bytes; `restore` checks version,
  match, race, start tick, racer slots, stage range.
- **Scripts**: times are seconds after the first racing tick; `InputScriptPlayer` maps them to
  `start_tick + round(t * rate)`. `CleanFinishChecker.observe(simulation, events)` after every step;
  overlap is tested against a field of the solid proxies only; hashes after every 60th tick and at
  the end; `verdict(repeat, engine_errors)`.
- S scripts may name only the engine classes `RefCounted`, `Resource`, `RandomNumberGenerator`
  (`RaceCourse` also uses the value types `Transform3D`, `Basis`, `Vector3`; the layer suite passes).

### Open questions and risks

- `RaceSetup.speed_multipliers` is a set-up value that this task adds for "independent speed" (tests
  and rivals at different speeds); record it in TD-033 as a refinement.
- The event catalogue is a table of constants in `scripts/race/race_events.gd` (no data folder for it
  is in the write scope); say so in TD-033.
- The recording pilot is a test tool (plan risk P12), not an AI; say so in TESTING_GUIDE.
- Measured facts (COMMANDS.md 2.2): countdown 180 ticks at 60/s; clean finish in tick 3794 at 60/s and
  7589 at 120/s (about 60.2 s of race time); at 18 m/s tick 2594 / 5189; recovery finishes at 60/s:
  minor 3801, major 3881, fall 3942.

## Commands run

Session 2: `tools/dev/import` exit 0 (COMMANDS.md 2.1);
`tools/dev/godot --headless -s res://tests/race/record_scripts.gd` exit 0, `RECORD_SUMMARY scripts=14
failed=0` (2.2).
Session 3: `tools/dev/import` exit 0 and `tools/dev/run_tests` exit 1, 2 failed of 417 (3.1);
`tools/dev/import` exit 0 and `tools/dev/run_tests -- --filter=tests/race` exit 0, 16 tests (3.2); the
same two commands again, exit 0, 27 tests (3.3); `tools/dev/run_tests -- --filter=tests/hygiene` exit 0,
7 tests (3.4).
