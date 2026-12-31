# Handover: 03-segment-templates-fix1-1 (repair of REV-03-segment-templates, cycle 1)

## Goal
Fix the three defects of the review `development/autonomy/evidence/REV-03-segment-templates/REVIEW.md`:
1. **major `branch-deck-intersects-main-lanes`**: no lane of a route may lie inside or under the surface of
   another route with less room than the jump envelope plus a slab; no proxy of one route reaches through the
   surface of another; rule in guide section 9, a check with a negative fixture, guide sections 4 and 8, TD-060,
   KI-077, re-pinned fingerprint and positions, `run_msec` recorded (room under 60 s is about 1 s).
2. **minor `assembler-ignores-registry-problems`**: DONE in session 1 (see below).
3. **minor `unused-timing-probe-left-in-tests`**: tests/race/setup_cost.gd and its `.uid` go (no delete tool:
   list both in `delete_files` of the structured output). Nothing names them.
Evidence folder: development/autonomy/evidence/03-segment-templates-fix1-1/ (COMMANDS.md holds the sessions 1
and 3 to 7; after_probe.gd with after_probe_output.txt; check_cost.gd).

## END OF SESSION 7: ALL WORK OF THE TASK IS DONE (this is the truth; everything below is history)
- All three defects are fixed in code, tests and documents; every step of the lists below is DONE.
- Documents written in session 7: docs/ARCHITECTURE.md 4.29 intro; docs/TECHNICAL_PLAN.md TD-060 (second head
  note, amendments in items 1, 2, 3, 6, 7, 8, 9, 12, NEW item 13, Status, Links) and TD-057 item 12;
  docs/KNOWN_ISSUES.md (head note, KI-066, KI-074, KI-077 item (8), section J row; counts unchanged: 77
  entries); docs/DEVELOPMENT_STATUS.md (row `03-segment-templates-fix1-1`).
- One code edit in session 7: tests/track_generation/test_segment_registry.gd line 367 wrapped (104 columns,
  the hygiene failure of the first whole run of the session, 59448 ms, failed=1).
- Runs on the final code and tests (COMMANDS.md section 7): `tools/dev/import` exit 0 (twice);
  `tools/dev/run_tests` exit 0, `suites=140 tests=1025 failed=0`, `run_msec=58911`, `TESTS_HELD files=84
  changed=0`; `tools/dev/run_tests -- --long` exit 0, `suites=140 tests=1044 failed=0`, `run_msec=102092`,
  `TESTS_LONG held_back=0 included=19`; after_probe.gd again, exit 0, the same `AFTER_SUMMARY` line (0 places,
  0 ticks, 2 of 2 fixtures named); write_segments.gd again, exit 0, `failures=0`, fingerprint
  `619fb0472b439a79`, every line as in COMMANDS.md 3.2.
- FINAL RUN (after the last document edit, after a second `tools/dev/import` exit 0 and after
  write_segments.gd): `tools/dev/run_tests` EXIT 0, `TESTS_SUMMARY suites=140 tests=1025 failed=0`,
  `TESTS_DURATION run_msec=59000 since_engine_start_msec=59224`, `TESTS_INFO passed=1025 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0` (COMMANDS.md
  section 7.9). Nothing under scripts/, tests/, resources/ or docs/ was changed after it. The structured
  output `complete` is the only thing left; the checkpoint note below is answered by this line.
- Defect 3: tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid are still on disk (no delete command);
  both go into `delete_files` of the structured output. tests/race/case_times.gd stays (the review does not
  name it; a documented tool).
- SUPERVISOR CHECKPOINT at 66 % context (session 7). EXACT STATE: every deliverable is written and verified;
  the last command that changed anything a test reads ran BEFORE the "FINAL RUN" above; since then only this
  handover and COMMANDS.md (sections 7.9 and 7.10) were written. A last sweep of docs/ARCHITECTURE.md for
  stale prose about the world mapping (its lines ~412 and ~2405, outside the gdscript blocks) ENDED WITHOUT
  A CHANGE: both passages still hold (the mapping is the one place of core / movement / race that names
  `Transform3D`; `plan_at` hands out packed numbers). So the "FINAL RUN" above is the run of the final tree.
  NEXT ACTION: the structured output `complete` with `delete_files` tests/race/setup_cost.gd and
  tests/race/setup_cost.gd.uid. Nothing else is open.
- SUPERVISOR CHECKPOINT (session 7, periodic): answered. At the checkpoint the last default run was still
  running; it has ended (the "FINAL RUN" line above) and COMMANDS.md section 7.9 holds it.
- NOT RUN, ON PURPOSE: the probe of the review (development/autonomy/evidence/REV-03-segment-templates/
  overlap_probe.gd) writes its output file into the evidence folder of the review, outside the scope of the
  repair, and would replace the record of the review; COMMANDS.md section 7.10 maps each of its measures to
  the after-probe of this folder.
- EXACT NEXT ACTION: none for a worker of this task: return the structured output `complete` with
  `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid. If a session is started again
  (a review of the repair): verify with `tools/dev/import` and `tools/dev/run_tests` (expect `suites=140
  tests=1025 failed=0`, `run_msec` near 59000 and under 60000; `suites` and `tests` stay the same after the
  supervisor deletes the two files, which hold no test) and read COMMANDS.md sections 7.3 to 7.10.
- Run-time room, for whoever adds tests next: the default runs of this repair on one machine read 58752,
  59448, 58911 and 59000 ms; the rule is 60000 (KI-066, OPEN for the room and the deferred target of 50 s).

## SESSION 7 PROGRESS (it supersedes the list "OPEN, IN THIS ORDER" of session 6 where it says DONE)
- Step 1 DONE: docs/ARCHITECTURE.md section 4.29 intro (ten classes; a table row "Room between routes" for
  `RouteClearance`; the row "Result"; the paragraph "Presentation data (R4)"). No gdscript block touched.
- `tools/dev/import` exit 0. Whole `tools/dev/run_tests` (before the documents of steps 2 to 4):
  `TESTS_SUMMARY suites=140 tests=1025 failed=1`, `TESTS_DURATION run_msec=59448`. The one failure: hygiene,
  tests/track_generation/test_segment_registry.gd:368 had 104 columns (the test of session 6): FIXED (the line
  is wrapped); `--filter=hygiene` and `--filter=test_segment_registry` NOT yet run again after the fix.
- Step 2 DONE: docs/TECHNICAL_PLAN.md TD-060 (a second head note; amendments in items 1, 2, 3, 6, 7, 8, 9, 12;
  NEW item 13; Status; Links) and TD-057 item 12 (one amended sentence).
- WHOLE RUN ON THE FINAL CODE AND TESTS (after the hygiene fix and after the edits of ARCHITECTURE.md and
  TECHNICAL_PLAN.md, the only documents that a test reads): `tools/dev/run_tests` EXIT 0, `TESTS_SUMMARY
  suites=140 tests=1025 failed=0`, `TESTS_DURATION run_msec=58911 since_engine_start_msec=59128`, `TESTS_INFO
  passed=1025 skipped=0 engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19
  included=0`; track_generation suites 212 + 228 + 55 + 24 + 736 ms; hygiene 4057 ms.
- Step 3 (ALL OF IT IS DONE NOW, see the section above; this entry is the state at that time): docs/KNOWN_ISSUES.md
  rows KI-074 (an "Updated by repair task" passage) and KI-077 (item
  (1) wording, NEW item (8), next-action column) are written. STILL TO WRITE there: the head note after the
  note of `03-segment-templates` (line ~305), one sentence in KI-066 (line 388, before "The register of
  section I is the present one"; and its impact column "**Since task `03-segment-templates` the default
  run takes ..."), the section J row after the row of `03-segment-templates` (line ~604).
- COMMANDS.md of the evidence folder has section 6 (session 6). Section 7 (session 7: the runs above and the
  final ones) is NOT written yet.
- NEXT: step 3 (docs/KNOWN_ISSUES.md: head note, KI-074, KI-077, KI-066, section J row), step 4
  (docs/DEVELOPMENT_STATUS.md row), then the filters `hygiene`, `architecture`, `track_generation`, the whole
  run, COMMANDS.md section 7, the numbers into KI-066 and the status row, structured output (step 6 below).

## END OF SESSION 6 (returned `partial` on the supervisor's wrap-up at 75 % context; it
## supersedes every list below)
STATE OF THE TREE: all code and tests of the three defects are written and pass their filters. The two
failures of the whole run of session 5 are FIXED (fast path of `centerline_transform`; greybox_course.tres and
`LAYOUT_PROPERTIES` of tests/data/test_course_data.gd). Last whole run (before the fix of the data test and
before the new registry test): `suites=140 tests=1024 failed=1`, `run_msec=58752` (under 60000). NO whole run
was made after those two edits: expect `suites=140 tests=1025 failed=0`.
DONE IN SESSION 6 AFTER THE 67 % CHECKPOINT:
- docs/TRACK_SEGMENT_GUIDE.md is REWRITTEN for the repair and complete: head note, sections 1, 2, 3.1 (rows
  `lane_shift`, knots of a branch track, "A swing"), 3.2, 3.3 (U06 1.618 s), 4 (intro, U06, R02, R03, R04, F01),
  5 (`entry_problems`), 6.1 (`headroom_m`), 6.3, 6.4 (wrap: fork 40, merge 40, 41.15 m), NEW 6.5 (world mapping
  and `RouteClearance`), 8 (table, route table, shared ground), 9 (rule 8 with the branch shape, rule 15, NEW
  RULE 19), 11 (row of test_route_clearance.gd, ten classes), 12 (KI-074 wording, limits of the check).
  Section 10 was left as it is (its filter `track_generation` covers the new suite).
- NEW TEST `test_a_branch_track_whose_shape_does_not_fit_its_lanes_names_it` in
  tests/track_generation/test_segment_registry.gd (the swing helpers; U06 with `lane_shift` 0: "... ends 6.600 m
  from there"; R04 with a branch of 44 m: "... ends 1.153 m from there"; a branch that turns away, starts askew,
  knots backwards, a knot without a heading): `tools/dev/run_tests -- --filter=test_segment_registry` ->
  `tests=10 failed=0`. `_branch_shape_problems` had no test before it.
OPEN, IN THIS ORDER (the next session starts at 1; details of each step stand in the "CHECKPOINT at 67 %" list
right below, steps 2 to 7 there):
1. docs/ARCHITECTURE.md section 4.29 intro (three places: "nine classes" -> ten, the row "Result", the
   paragraph "Presentation data (R4)" which still names "the centreline of a `CourseAssembly`"; a table row for
   `RouteClearance`). Do not touch the gdscript blocks.
2. docs/TECHNICAL_PLAN.md TD-060 (items 1, 2, 3, 6, 7, 8, 9, 12, new item 13, Status) and one amended sentence
   in TD-057 item 12 (line ~3390).
3. docs/KNOWN_ISSUES.md (head note after line 305, KI-074 line 394, KI-077 line 397, KI-066 line 388, section
   J row after line 604; the rows are single lines of up to 25000 tokens: Read one line at a time, with
   `offset` and `limit: 1`, or Edit by a short unique fragment).
4. docs/DEVELOPMENT_STATUS.md: a new row `03-segment-templates-fix1-1` after the row of `03-segment-templates`
   (line 532).
5. `tools/dev/import`; `tools/dev/run_tests -- --filter=architecture`; `-- --filter=hygiene`; the whole
   `tools/dev/run_tests` (failed=0, `run_msec` < 60000; the tool result is cut in the middle, read
   `TESTS_SUMMARY` and `TESTS_DURATION` at its end); put the numbers into KI-066, the status row and
   COMMANDS.md of the evidence folder (NEW sections 5 and 6: the after-probe; the whole runs 60461 failed=2,
   58752 failed=1 and the final one; the three fixes of sessions 5 and 6: `plan_at` below 0 m, the fast path,
   the data test; the new registry test).
6. Structured output `complete` with `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid.

## SESSION 6 PROGRESS (older than the section above)
- Step 1 DONE: scripts/race/race_course.gd `centerline_transform` has the fast path for route 0 without knots
  (exactly the value of HEAD); tests/race/test_race_course.gd checks it against `plan_at` at five places.
  `tools/dev/run_tests -- --filter=test_race_course` -> `tests=13 failed=0`.
- Whole `tools/dev/run_tests` after step 1: `TESTS_SUMMARY suites=140 tests=1024 failed=1`,
  `TESTS_DURATION run_msec=58752` (under 60000; track_generation suites 190 + 231 + 49 + 20 + 742 ms).
- Step 2 DONE: failure B was `tests/data/test_course_data.gd::
  test_every_exported_value_has_a_row_or_is_a_list_of_the_layout` ("greybox_course.tres writes centerline_s",
  "... centerline_heading_deg", and the list of exported properties). Fix: resources/maps/greybox_course.tres
  writes both (empty) lists; `LAYOUT_PROPERTIES` of that suite names both. `--filter=test_course_data` ->
  `tests=9 failed=0`. Also seen with failed=0: `tests/project/` (10 tests), `tests/harness/` (43 tests).
- CHECKPOINT at 67 % context of session 6 (supervisor). EXACT STATE:
  - ALL CODE AND TESTS ARE DONE. Every filter that was run after the last code edit passes. NOT yet run after
    the fix of failure B: a whole `tools/dev/run_tests` (expected `suites=140 tests=1024 failed=0`, `run_msec`
    near 58752), `tools/dev/import`, `--filter=hygiene`, `--filter=architecture`.
  - Files changed in session 6: scripts/race/race_course.gd (fast path), tests/race/test_race_course.gd (its
    check), resources/maps/greybox_course.tres (two empty lists), tests/data/test_course_data.gd
    (`LAYOUT_PROPERTIES`), this handover. NO DOCUMENT IS WRITTEN YET for defect 1 (the sources were read).
  - NEXT, IN THIS ORDER:
    1. docs/TRACK_SEGMENT_GUIDE.md by the list "Guide places to change" below (facts: "FACTS FOR THE
       DOCUMENTS" below; all verified again in session 6 against segment_table.gd and the classes).
    2. docs/ARCHITECTURE.md section 4.29 intro, three places: line ~4815 "The nine classes" -> ten (with
       `RouteClearance`); line ~4832 row "Result" ("the previews and the centreline in the coordinates of the
       course" -> the previews; the knots of the centrelines are data of the course); line ~4843 ("the
       centreline of a `CourseAssembly`" is gone); add a table row for `RouteClearance`. Do not touch blocks.
    3. docs/TECHNICAL_PLAN.md TD-060 (starts line ~3747): item 1 "nine scripts" -> ten; item 2 (`lane_shift`,
       knots of a branch track); item 3 (`entry_problems`: a registry with a problem of its own yields no
       course, defect 2); item 6 (the main route climbs beside the branch and swings on to it); item 7 table
       "U06 gives 2.062 s" -> 1.618 s (marker 8 m, fork 40 m); item 8 (problems: registry, `RouteClearance`;
       the knots are data of the course; no centreline in `CourseAssembly`); item 9 (wrap: fork 40 m, merge
       40 m, swing 26 m, ramp 12 m); item 12 (run times of the repair); NEW item 13 "the world mapping and the
       room between routes" (root cause, rule, headroom 3.6 = 1.5 + 1.8 + 0.3, why walls and a higher deck
       were rejected, `plan_at`, the camera regression below 0 m and its fix, the fast path, fingerprint
       `093c39b7f605f596` -> `619fb0472b439a79`); Status line. Convention: "**Amended by repair task
       `03-segment-templates-fix1-1` (2026-12-31; review finding ...):**" inside the item. TD-057 item 12
       (line ~3390, "a straight line beside its parent") gets one amended sentence.
    4. docs/KNOWN_ISSUES.md: a head note "_Updated by repair task `03-segment-templates-fix1-1` ..._" after
       line 305; KI-074 row (line 394: the mapping follows knots and is checked as data; OPEN for drawing);
       KI-077 row (line 397: item (1) wording; NEW item (8) limits of `RouteClearance`: only pairs of
       DIFFERENT routes (a route that crosses itself is not looked for), it reads elevation profiles and hazard
       proxies only (no rail, launch ramp, anchor, gate), 1 m along and 1 cm across, strips edge to edge share
       no ground (the deck at 3.2 m lies edge to edge beside lane 4), no picture has shown any of it); KI-066
       row (line 388: one sentence with the run times of the repair before "The register of section I is the
       present one"); section J row after line 604. Counts unchanged: 6 BLOCKED, 9 UNVERIFIED, 38 OPEN, 24
       resolved: 77 entries.
    5. docs/DEVELOPMENT_STATUS.md: a NEW row `03-segment-templates-fix1-1` after line 532 (rows are not
       rewritten); columns: Task id, Date, What now exists, Exact verification commands, Result, Evidence
       path, Unverified items.
    6. `tools/dev/run_tests -- --filter=architecture`, `-- --filter=hygiene` (documents are not scanned for
       line length, scripts are), `tools/dev/import`, whole `tools/dev/run_tests` (failed=0, `run_msec` <
       60000), then put the final numbers into KI-066, the status row and COMMANDS.md (sections 5 and 6: the
       after-probe, the two failures of the whole run and their fixes, the final runs).
    7. Structured output: `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid.
  - New facts of session 6 for the documents: shared ground of F01 is 11.5 m of the main route (544.00 to
    555.50 m, 608.50 to 620.00 m) and 13.75 m of the shortcut (0 to 13.75 m, 50.25 to 64.00 m); slides 12 and
    dodges 21 (33), 40 ids that can pay; `RouteClearance` pairs chunks of different routes only (`_pair_up`:
    `for b in range(a + 1, routes)`); the old layout had U06 marker 10 m / fork 50 m, R04 merge 30 m / "M"
    46 m / anchor 36 m, route 1 = 240 m, and the guide and TD-060 still say so everywhere.

## END OF SESSION 5 (returned `partial` on the supervisor's wrap-up at 76 % context; THIS IS THE TRUTH, it
## supersedes everything below; the details stand in "SESSION 5 PROGRESS" right after this section)
STATE OF THE TREE: the code of all three defects is written. Last runs of session 5, after every edit:
`--filter=track_generation` `suites=6 tests=41 failed=0`; `--filter=hygiene` `tests=7 failed=0`;
`--filter=tests/race/` `suites=18 tests=148 failed=0`; `--filter=test_race_screen` `tests=13 failed=0`.
The WHOLE run does NOT pass yet: last whole run `suites=140 tests=1024 failed=2`, `run_msec=60461` (made
before the hygiene fix; no whole run since). Evidence: COMMANDS.md section 5, after_probe.gd and
after_probe_output.txt in the evidence folder.
OPEN, IN THIS ORDER (the next session starts at 1):
1. SPEED + exactness: in scripts/race/race_course.gd give `centerline_transform` a fast path at its top for
   route 0 of a course without knots (`route_id <= 0 or route_id > routes.size()`, and `centerline_s` empty):
   return `Transform3D(Basis.IDENTITY, Vector3(0.0, CourseRoute.profile_at(elevation_s, elevation_m, s), -s))`,
   exactly what HEAD returned (`git diff HEAD -- scripts/race/race_course.gd` shows it). The camera, the
   visuals and the stand-ins call it every frame on the greybox course; today each call builds two packed
   arrays in `plan_at`. Update the ARCH block only if a public declaration changes (none does).
2. FIND FAILURE B of the whole run (unknown name; NOT in tests/app, architecture, audio, race, racers,
   track_generation, ui, hygiene): run one filter each until it shows: `tests/camera/`, `tests/environment/`,
   `tests/capture/`, `tests/debug/`, `tests/benchmark/`, `tests/movement/`, `tests/flow/`, `tests/core/`,
   `tests/data/`, `tests/harness/`, `tests/input/`. It may be a second effect of the world mapping (step 1
   may already cure it) or a test with a time limit. A whole run prints too much: its tool result is cut in
   the middle, so only `TESTS_SUMMARY` and `TESTS_DURATION` at its end can be read from it.
3. Whole `tools/dev/run_tests`: need `failed=0` and `run_msec` under 60000 (the reviewer's tree: 58961; the
   room is about 1 s). If it stays over: `TESTS_SLOWEST`, and `tools/dev/godot --headless -s
   res://tests/race/case_times.gd -- --suite=<suite>`; the suites of this task cost about 1.26 s in the whole
   run (test_segment_safe_options 739 ms, test_phase03_course 223, test_course_assembly 218,
   test_route_clearance 58, test_segment_registry 16). If the target cannot be met after a real attempt at
   the cause, D-030 (deferrable) applies only when everything else is finished and the checks pass.
4. DOCUMENTS (none written yet for defect 1; all facts stand under "FACTS FOR THE DOCUMENTS" below):
   docs/TRACK_SEGMENT_GUIDE.md, docs/TECHNICAL_PLAN.md TD-060 (also: registry problems refuse an assembly;
   the camera regression and its fix; `plan_at` below 0 m), docs/KNOWN_ISSUES.md KI-074 and KI-077 (and the
   run time in KI-066 if the document rules ask for it), docs/DEVELOPMENT_STATUS.md row. Then
   `--filter=architecture` (docs/ARCHITECTURE.md is checked; its blocks were complete at the end of session 4
   and `plan_at` kept its signature).
5. `tools/dev/import`, a last whole run, COMMANDS.md (add the final runs to section 5), structured output with
   `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid (defect 3).

## SESSION 5 PROGRESS (it supersedes the list "NOT DONE" of session 4 below where it says DONE)
- A. DONE: `tools/dev/import` exit 0; `tools/dev/run_tests -- --filter=track_generation` -> `suites=6 tests=41
  failed=0` (test_course_assembly 9, test_phase03_course 12, test_route_clearance 5, test_segment_registry 9,
  test_segment_safe_options 5, test_architecture_scan 1 by the filter).
- B. DONE: `development/autonomy/evidence/03-segment-templates-fix1-1/after_probe.gd` (brute force through
  `RaceCourse.centerline_transform` / `to_world`, no `RouteClearance`), run with `tools/dev/godot --headless -s
  res://development/autonomy/evidence/03-segment-templates-fix1-1/after_probe.gd`, exit 0, output in
  after_probe_output.txt beside it (106 lines). Last line: `AFTER_SUMMARY
  phase03_and_alone_places_inside_a_room=0
  phase03_ticks_with_a_surface_inside_the_body_or_nearer_than_the_room=0 negative_fixtures_named=2 of 2
  points_not_resolved=0`. Shared ground of the course (all one surface, difference 0.0 m): routes 0/1 at 190.00
  to 214.75 m and 429.25 to 454.00 m of route 0 (0 to 23.75 m and 237.75 to 261.69 m of route 1); routes 0/2
  at 544.00 to 555.50 m and 608.50 to 620.00 m of route 0. No proxy on ground of another route. 44 runs (11 per
  rate and speed), hits=0 falls=0. The layout of the review by hand: 17983 samples inside the room, proxy 14,
  34 / 23 / 67 / 45 ticks with the ramp inside the body. U06 with the climb at 14 m: assembler "course: surface
  clearance: route 1 from 14.1 m to 24.1 m ... 0.02 m", brute force 14.25 to 23.75 m of route 1.
  STILL TO WRITE: COMMANDS.md section 5 (this probe, and the runs of step D).
- CHECKPOINT at 65 % context of session 5. EXACT STATE:
  - No code file was changed in session 5 (only the two evidence files after_probe.gd / after_probe_output.txt
    and this handover). All code of the repair is on disk and passes its own filters (step A).
  - D was started BEFORE the documents, to learn `run_msec` first: one whole `tools/dev/run_tests` ran and
    ended with EXIT 1. The one failure seen: `TEST_FAIL res://tests/app/test_race_screen.gd::
    test_the_screen_hands_the_feedback_of_phase_02_to_the_camera_and_the_hud -- the rival beside the racer is
    in the view: expected <0> (int) but got <1> (int)` (suite 13 tests, failed=1). tests/app is OUTSIDE the
    scope of this task and no file of scenes/ or scripts/app was touched; the greybox course has no knots, so
    `RaceCourse.centerline_transform` should give what it gave. NOT YET KNOWN: whether it fails again
    (flaky?) or comes from the change of scripts/race/race_course.gd (`centerline_transform` / `plan_at`).
    The tool output was cut, so `TESTS_DURATION run_msec` and `TESTS_SUMMARY` of that run were NOT seen. The
    track_generation suites in that whole run: test_course_assembly 224 ms, test_phase03_course 227 ms,
    test_route_clearance 54 ms, test_segment_registry 15 ms, all failed=0.
  - C (documents): NOTHING written yet. All facts for them are collected below ("FACTS FOR THE DOCUMENTS").
- AFTER THE CHECKPOINT (session 5), step 1 below is DONE: the failure was REAL and is FIXED. Cause: the new
  `CourseRoute.plan_at` returned the origin for every `s` below 0, HEAD mapped it to `-s` behind the start line;
  the follow camera (scripts/camera/follow_camera_model.gd:180) asks for a place behind the racer, so at the
  start of a race it stood on the start line. Fix in scripts/race/course_route.gd (`plan_at`: below 0 the line
  runs on backwards in its first heading; `[0.0, s, 0.0]` without knots, as at HEAD). Regression checks added:
  tests/race/test_race_course.gd (`test_the_world_mapping_goes_through_the_one_centreline_function`: -6.5 m on
  the greybox course, a line with knots backwards and beyond its last knot) and
  tests/track_generation/test_phase03_course.gd (3 m behind its fork the branch is the main route). Runs:
  `--filter=test_race_screen` failed=1 before, `tests=13 failed=0` after; `--filter=test_race_course` `tests=13
  failed=0`. NEXT: step 2 (whole run), then 3, 4, 5. Mention the fix in TD-060 / KI-077 / COMMANDS.md.
- PERIODIC CHECKPOINT 2 of session 5. STATE NOW (this replaces the list "EXACT NEXT ACTIONS" below):
  - Second whole `tools/dev/run_tests` (after the camera fix): `TESTS_SUMMARY suites=140 tests=1024 failed=2`,
    `TESTS_DURATION run_msec=60461` (OVER 60000). Failure A: hygiene, nine lines over 100 columns in
    scripts/track_generation/route_clearance.gd, tests/track_generation/test_course_assembly.gd,
    test_phase03_course.gd and test_route_clearance.gd: FIXED (lines wrapped), `--filter=hygiene` -> `tests=7
    failed=0`. Failure B: NOT FOUND YET; its name was in the cut part of the output. It is NOT in tests/race
    (`--filter=tests/race/` -> `suites=18 tests=148 failed=0`), tests/app, tests/architecture, tests/audio,
    tests/racers, tests/track_generation, tests/ui (all seen with failed=0). Still to look at, one filter each:
    `tests/camera/`, `tests/environment/`, `tests/capture/`, `tests/movement/`, `tests/flow/`, `tests/debug/`,
    `tests/core/`, `tests/data/`, `tests/harness/`, `tests/input/`, `tests/benchmark/` (the world mapping is
    used by scripts/camera, scripts/environment, scripts/racers, scripts/debug, scripts/benchmark).
  - RUN TIME: 60461 ms is over the rule. Likely cost: `RaceCourse.centerline_transform` now goes through
    `plan_at` (two packed arrays per call) for every course, the greybox course too, and the camera, the
    visuals and the stand-ins call it every frame. NEXT FIX (scripts/race/race_course.gd, in scope): a fast
    path at the top of `centerline_transform` for route 0 without knots that returns exactly what HEAD
    returned, `Transform3D(Basis.IDENTITY, Vector3(0.0, height, -s))`; keep `plan_at` as it is. Then the
    filters `tests/race/`, `track_generation`, `test_race_screen`, and the whole run again; read `run_msec`.
    If it is still over 60000: find the slow suites with the `TESTS_SLOWEST` lines and
    `tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=<suite>`; the suites of this
    task cost about 1.26 s together in the whole run (test_segment_safe_options 739 ms, test_phase03_course
    223, test_course_assembly 218, test_route_clearance 58, test_segment_registry 16).
  - Then: documents (C), `--filter=architecture`, a last whole run, COMMANDS.md section 5, structured output
    (`delete_files` tests/race/setup_cost.gd and its .uid).
- OLDER LIST (steps 1 to 3 are done or replaced by the state above):
  1. `tools/dev/run_tests -- --filter=test_race_screen` (twice if it passes). If it fails every time: read
     the test at the named check and `git diff HEAD -- scripts/race/race_course.gd`; the likely cause would be
     a value of `centerline_transform` / `to_world` that differs from HEAD for a course without knots (HEAD:
     `Transform3D(Basis.IDENTITY, Vector3(0.0, height, -s))`); fix it in scripts/race (in scope) so that a
     course without knots maps exactly as at HEAD, then run the filters `race`, `track_generation`,
     `architecture` again. If it passes alone: it is a flake of that suite; note it with both outputs.
  2. Whole `tools/dev/run_tests` again; the output is long and gets cut: read `TESTS_SUMMARY` and
     `TESTS_DURATION run_msec` at its end (if the tool result is cut again, the persisted output file named in
     the tool result holds it; Read its last 30 lines). Need failed=0 and run_msec < 60000; record it.
  3. `tools/dev/run_tests -- --filter=hygiene`.
  4. Documents (C), then `tools/dev/run_tests -- --filter=architecture` once more (ARCHITECTURE.md is checked
     by tests/architecture/test_interface_document.gd; do not break its blocks), and a last whole run.
  5. COMMANDS.md section 5 (after-probe summary, the runs of this session), then the structured output with
     `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid.
- FACTS FOR THE DOCUMENTS (verified in session 5 against the data files, the suites and the after-probe):
  - Swing: three lanes (6.6 m) over two arcs of 13 m; peak heading 29.75111978560935 degrees; it travels
    24.8472722477123 m forward. U06 branch piece 38.847 m (`lane_offset` 2, `lane_shift` 3, level to 26 m,
    climbs 26 -> 38 m to 3.2 m); main knots of U06 40 / 53 / 66 m: 0, -29.75, 0. R04: main climbs 4 -> 16 m,
    knots 18 / 31 / 44 m: 0, +29.75, 0; branch piece 42.847 m (`lane_offset` 5, `lane_shift` -3, level 3.2 m),
    merge at 44 m; "M" row at 60 m; anchors main 4 m and 50 m lane 0, branch 4 m lane 1. R02 / R03 decks:
    `lane_offset` 5 (grid lanes 5 to 7, beside the main route), level 3.2 m. F01: shortcut level, straight,
    64 m; main knots 34 / 53 / 72 / 91 / 110 m: 0, 57.175, 0, -57.175, 0.
  - I4: U06 marker 8 m, fork 40 m: (40 - 2.88 - 8) / 18 = 1.618 s; F01 marker 2 m, fork 34 m: 1.618 s; need
    1.48 s.
  - Course: fork 190 m, marker 158 m, merge 454 m; route 1 = 261.6945 m (pieces start at 0, 38.847, 128.847,
    218.847 m); rail 4801 from 58.85 to 108.85 m; rails 5801 140.85 to 180.85 m, 5802 158.85 to 208.85 m,
    transfer 5851 at 164.85 m; gate of route 1 at 173.85 m (mapped progress 365); "M" 469.5 to 470.5 m lane 2;
    drop deck 478 to 494 m, landing to 508 m; F01 marker 512, fork 544, gate 580, merge 620; route 2 64 m,
    gate 24 m; anchors 13 / 5 / 2; 48 proxies, 26 rows, 33 opportunities; fingerprint `619fb0472b439a79`.
  - Shared ground by the after-probe (one surface everywhere): see step B above. The layout file
    phase03_course.tres does not store `headroom_m` (3.6 is the default of `SegmentCourseLayout`).
  - Wrap of `assemble_alone`: lead-in 80 m, fork 40 m, marker 8 m, piece forks from the main lanes 2 to 4,
    swings over its first 26 m on the level to the lanes of the entrance, climbs over 28 to 40 m, 41.15 m
    long, anchor at 3 m; finish 60 m, gate 45 m, piece descends over 2 to 14 m beside the main route, swings
    over its last 26 m on to the lanes 2 to 4, merges at 40 m, 41.15 m long, anchor at 3 m.
  - Guide places to change: section 1 table ("nine scripts" -> ten; "four suites" -> five), 2 (the knots of a
    branch track are in section 3.1), 3.1 (`lane_shift`, `centerline_s` / `centerline_heading_deg` of a
    track; the elevated branch example), 3.3 (U06 gives 1.618 s: marker 8 m, fork 40 m), 4 (intro sentence
    with the FALSE "a 3.0 m blocker stands under it"; U06, R02, R04, F01 paragraphs), 5 (`entry_problems`;
    a registry with a problem of its own yields no course), 6.1 (`headroom_m`), 6.3 (problems: registry and
    `RouteClearance`; the bullet "`previews` and `centerline_s` ..." is wrong now: the knots are data of the
    course), 6.4 (the wrap as above), 8 (table rows and route table), 9 (NEW RULE 19 "room between routes"
    with its three parts and its check `RouteClearance` / test_route_clearance.gd; rule 15 last sentence: a
    drop connector needs the same room), 11 (row for test_route_clearance.gd; "nine classes" -> ten), 12
    (KI-074: the world mapping is built; what stays open is that nothing draws it).

## END OF SESSION 4 (returned `partial` on the supervisor's wrap-up at 77 % context; it supersedes every list
## below)
DONE and RUN in session 4 (outputs in the evidence file COMMANDS.md section 4):
- Step 3: the check is optimised (scripts/track_generation/route_clearance.gd, details in the next section).
- Step 4: tests/track_generation/test_phase03_course.gd re-pinned: 12 tests, failed=0.
- Step 5: NEW suite tests/track_generation/test_route_clearance.gd: 5 tests, failed=0 (the course and the
  eight alone keep their room; `headroom_m` against the tunables; the layout of the review as a hand-made
  fixture with pinned text "surface clearance: route 1 from 5.0 m to 95.0 m ... 0.27 m"; the threshold 3.6 /
  3.59 m; the same fixture on a main route turned 30 degrees; hazards on shared ground; route closure; U06
  with its climb at 14 m through `assemble` and `assemble_alone`).
- Step 6: architecture lists (`KNOWN_SIMULATION_SCRIPTS`, `IMPLEMENTED`) and the ARCH blocks of `RaceCourse`,
  `CourseRoute`, `SegmentTrack`, `TrackSegmentDefinition`, `SegmentCourseLayout`, `CourseAssembly`,
  `TrackAssembler` and the new block of `RouteClearance` (docs/ARCHITECTURE.md section 4.29):
  `tools/dev/run_tests -- --filter=architecture` -> `suites=3 tests=33 failed=0`.
NOT DONE, in this order (the next session starts here):
- A. Run `tools/dev/run_tests -- --filter=track_generation` once (all six suites together were not run after
  the last edits; each was run alone and passed) and `tools/dev/import` (new file test_route_clearance.gd
  needs its `.uid`).
- B. Step 7, evidence: an after-probe script in the evidence folder (brute force through
  `RaceCourse.to_world` on the assembled course: the runs of the reviewer's probe, PROBE_RAMP lane 1 -> 3
  behind the fork and PROBE_CLIMB lane 3 before the merge, and for every tick whether a surface of another
  route lies between feet and head; plus a list of the ground that two routes share with the height gap,
  which must be 0 or >= 3.6 m; plus the text that the U06 fixture with the climb at 14 m gives). Write its
  output beside it.
- C. Step 8, documents (NONE written yet for defect 1): docs/TRACK_SEGMENT_GUIDE.md sections 2, 3
  (`lane_shift`, branch knots, `headroom_m`), 4 (U06: fork 40 m, marker 8 m, the main route swings three
  lanes left, the branch climbs 26 -> 38 m beside it; R04: main climbs 4 -> 16 m, swings right 18 -> 44 m,
  merge 44 m, "M" at 60 m; F01: the shortcut is level; remove the false sentence "a 3.0 m blocker stands
  under it"), 5 (a registry with a problem of its own yields no course), 6 (the assembler asks
  `RouteClearance`; the wrap constants), 8 (positions: fork 190, merge 454, route 1 = 261.69 m, gate of
  route 1 at 173.85 m, "M" 469.5 to 470.5, previews 158 / 512), 9 (NEW RULE: where two routes cover the same
  ground their surfaces are one surface or at least `headroom_m` 3.6 m apart; no hazard of one route on
  ground of another inside its room; both sides of a connector coincide; a drop connector needs the same
  room); docs/TECHNICAL_PLAN.md TD-060 (registry problems refuse an assembly; the knots are data of the
  course; `RouteClearance`, headroom 3.6 = 1.5 + 1.8 + 0.3; new fingerprint `619fb0472b439a79`, old
  `093c39b7f605f596`); docs/KNOWN_ISSUES.md KI-074 (the world mapping is built now) and KI-077;
  docs/DEVELOPMENT_STATUS.md row. Grep each document for "50 m", "200", "440", "240", "skyline", "under it",
  "centerline" before editing.
- D. Step 9: `tools/dev/import`; `tools/dev/run_tests -- --filter=hygiene`; the whole `tools/dev/run_tests`
  (failed=0; record `run_msec`, it must stay under 60000; the reviewer's tree had 58961). If it is over:
  `tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=<suite>` shows where a suite
  spends its time (test_route_clearance.gd was 138 ms alone, most of it the shared kit assemblies).
- E. Structured output: `delete_files` tests/race/setup_cost.gd and tests/race/setup_cost.gd.uid (defect 3);
  the probes check_cost.gd and the after-probe stay in the evidence folder.

## SESSION 4 PROGRESS (older than the section above)
- Step 3 DONE: `scripts/track_generation/route_clearance.gd` rewritten for speed, same rules and reason texts.
  Stations come from a per-route knot table (`_at_knots`, `_frame_at`, `_stretch`: straight stretch by
  arithmetic, a turning stretch by `CourseRoute.plan_at` on its two knots; a branch from `plan_at(route, 0)`),
  chunk pairs are listed once (`_pair_up`, `_pairs`, `_partners`), a pair whose height ranges keep rule 1 by
  themselves is skipped (`_note_heights`), proxies are looked up only on partner chunks, `SAMPLE_STATIONS` is
  now 1 (every station), `_find` no longer mixes the station of one step with the offset of another.
  Probe `development/autonomy/evidence/03-segment-templates-fix1-1/check_cost.gd` (run with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-segment-templates-fix1-1/check_cost.gd`):
  `RouteClearance.problems` of the course 10526 us before, about 2600 us after (phases: closure 0.13, measure
  0.8, pair_up 0.2, surface 0.6, proxy 1.0 ms of which `build_proxies` 0.55); the eight alone 18097 -> 5800 us.
  `tools/dev/run_tests -- --filter=test_course_assembly`: 9 tests failed=0, suite 488 ms (607 before).
- Step 4 DONE (66 % context checkpoint of session 4): tests/track_generation/test_phase03_course.gd is
  re-pinned to the new layout and RUN: `tools/dev/run_tests -- --filter=test_phase03_course` -> `suites=1
  tests=12 failed=0`, suite 348 ms. The curve test is renamed
  `test_the_curve_of_u05_is_presentation_data_of_the_course` (reads `course().centerline_s`; the swings of U06
  and R04; `centerline_transform` is turned 24 degrees at 105 m; every placement entrance equals
  `centerline_transform(0, start)`; both sides of every connector within 1 mm through `to_world`; a copy
  without knots has the same lengths, gates and progress knots). Last run of the whole filter before that:
  test_course_assembly 9, test_segment_registry 9, test_segment_safe_options 5: all failed=0.
- NEXT, IN THIS ORDER (nothing of it is started):
  5. NEW SUITE tests/track_generation/test_route_clearance.gd (keep it under about 60 ms; direct calls of
     `RouteClearance.problems(course, 3.6)`): (a) the course and the eight alone-courses: no finding; a
     course of one route and `null`: empty; `Segments.layout().headroom_m` == `jump_apex_m` +
     `standing_height_m` + 0.3 of `Kit.load_movement()` and `Table.DECK_M` < headroom. (b) hand-made
     `RaceCourse` (5 lanes of 2.2 m, 200 m, `routes = [CourseRoute.create(100.0, 3, [], [], knots_s,
     knots_m)]`, fork `RouteConnector.create(Kind.FORK, 0, 50.0, 1, 0.0, [2,3,4], [0,1,2])`, merge `(Kind.MERGE,
     1, 100.0, 0, 150.0, [0,1,2], [2,3,4])`): the pattern of the review, branch straight over the lanes it
     forked from with ramps 4 -> 16 m and 84 -> 96 m to 3.2 m: expect exactly ["surface clearance: route 1
     from 5.0 m to 95.0 m lies on ground of route 0 with as little as 0.27 m between the two surfaces: they
     must be one surface or at least 3.6 m apart"]; the whole branch level at 3.6 m: no surface finding, at
     3.59 m: one ("from 0.0 m to 100.0 m ... 3.59 m"); the same ramp fixture on a main route that is turned
     30 degrees before the fork (`course.centerline_s = [0, 40]`, `centerline_heading_deg = [0, 30]`): the
     SAME text (proves the rotation of a branch by the heading of its fork); a branch 1 m too long (101 m):
     "route closure: connector 1 joins lanes that lie 1.00 m apart in the world: route 1 at 101.0 m and route
     0 at 150.0 m"; a branch with `centerline_s = [90, 100]`, `centerline_heading_deg = [0, 5]`: "route
     closure: ... run 5.00 degrees apart there" (plus a lanes finding); proxies (the course needs `shape_keys`
     / `shapes` of `Segments.layout()` and `row_s` / `row_cells`): a blocker row of the main route at 60 m in
     lane 3 on the level apron (branch level) -> "proxy clearance: proxy <id> of route 0 stands on ground of
     route 1, at 9.5 m of it, inside its room: from its surface to 3.6 m above it"; the same under a branch
     that is level at 3.6 m -> none; a gap "G" likewise. (c) through the assembler: U06 with
     `Segments.copy_with_track(registry.find(&"U06"), 1)` and `tracks[1].elevation_s = [14.0, 26.0]` (the climb
     starts inside the shared ground): `TrackAssembler.assemble(...)` has a course, `course.problems()` is
     empty, and its one problem starts with "course: surface clearance: route 1 from 15.0 m to" (run it, pin
     the text). `SegmentCourseLayout` with `headroom_m = 0.0`: "headroom_m must be a positive, finite number".
  6. ARCHITECTURE (NOT run since session 1; it will fail until done): add
     `res://scripts/track_generation/route_clearance.gd` to `KNOWN_SIMULATION_SCRIPTS` in
     tests/architecture/test_layer_rules.gd and `RouteClearance` to `IMPLEMENTED` in
     tests/architecture/test_interface_document.gd; docs/ARCHITECTURE.md: a block for `RouteClearance` in 4.29
     (public: constants `STATION_M`, `CHUNK_STATIONS`, `SAMPLE_STATIONS`, `EDGE_M`, `LEVEL_M`, `STRAIGHT_M`,
     `REFINE_M`, `CLOSURE_M`, `CLOSURE_RAD`, static `problems(course, headroom_m)`), and the blocks of
     `RaceCourse` / `CourseRoute` (`plan_at`, `centerline_s`, `centerline_heading_deg`, `PLAN_STRAIGHT_RAD`),
     `SegmentTrack` (`lane_shift`, `centerline_*`, `SWING_LIMIT_RAD`, `swing_heading_rad`, `swing_forward_m`),
     `TrackSegmentDefinition` (`track_plan`, `HEADING_TOLERANCE_RAD`), `SegmentCourseLayout` (`headroom_m`),
     `CourseAssembly` (no `centerline_*` any more), `TrackAssembler` (`LEAD_FORK_S`, `FINISH_MERGE_S`,
     `WRAP_SWING_HALF_M`, `WRAP_RAMP_M`, `WRAP_LEVEL_M`, `WRAP_ANCHOR_S`, `WRAP_SPACING_M`; `WRAP_RAMP_FROM` /
     `WRAP_RAMP_TO` are gone). Then `tools/dev/run_tests -- --filter=architecture` and fix what it names.
  7. EVIDENCE: an after-probe in the evidence folder (brute force through `RaceCourse.to_world`: for the runs
     of the reviewer, is a surface of another route inside the body; list of shared ground with height gaps);
     COMMANDS.md section 4 for session 4 (check cost before / after from the handover lines above, the suite
     results, fingerprint `619fb0472b439a79`).
  8. DOCUMENTS: guide sections 2, 3, 4 (false sentence "a 3.0 m blocker stands under it"), 5 (registry
     problems refuse an assembly), 6, 8, 9 (new rule; a drop connector needs the same room); TD-060; KI-074;
     KI-077; DEVELOPMENT_STATUS row.
  9. `tools/dev/import`; `tools/dev/run_tests -- --filter=hygiene`; whole `tools/dev/run_tests` (failed=0,
     record `run_msec`, must be under 60000). Structured output: `delete_files` tests/race/setup_cost.gd and
     tests/race/setup_cost.gd.uid (defect 3; evidence probe check_cost.gd stays in the evidence folder).

## END OF SESSION 3 (returned `partial` on the supervisor's wrap-up at 77 % context; THIS IS THE TRUTH)
Done and run after the checkpoint text below (outputs in the evidence file COMMANDS.md section 3):
- `tools/dev/import` exit 0 (RouteClearance, CourseAssembly, TrackAssembler registered).
- Before-measure: the new check on the OLD data names the defect of the review ("course: surface clearance:
  route 1 from 6.0 m to 234.0 m lies on ground of route 0 with as little as 0.32 m ...", and findings for U06,
  R02, R03, R04 and F01 alone). So the frame cache of `RouteClearance` works.
- tests/track_generation/segment_table.gd holds the new layout (constants `BESIDE_OFFSET` 5, `BRANCH_SHIFT` 3,
  `SWING_HALF_M` 13, helpers `swing_heading_deg()`, `swing_forward_m()`; U06, R04, F01, `_deck` changed as
  listed under "Numbers"). `write_segments.gd` ran with `failures=0`: the eight .tres files, the registry and
  the layout are written; course fingerprint `619fb0472b439a79` (old pin `093c39b7f605f596`); L1 =
  38.8472722477123, route 1 = 261.694544495425 m; world origins of the segments in COMMANDS.md 3.2.
- tests/track_generation/test_course_assembly.gd is RE-PINNED and passes (9 tests, failed=0): fingerprint,
  piece starts through `Table.swing_forward_m()`, port offset 5, refusal texts (offset 4), previews (158),
  the late marker (30 m), the wrap (fork 40, merge 40, heights, swing knots), and a new fixture in
  `test_a_list_that_is_no_course_is_refused_by_name`: the row of U06 at 40 m gives "course: proxy 70 lies less
  than 1.0 m from connector 0", at 50 m "course: proxy clearance: proxy 74 of route 0 stands on ground of route
  1, at 10.5 m of it, inside its room: from its surface to 3.6 m above it" (the blocker on the shared apron).
- `tools/dev/run_tests -- --filter=track_generation`: `suites=5 tests=36 failed=7`. test_segment_registry 9
  and test_segment_safe_options 5 pass on the new data ("M" at 60 m is fine with the launch runs). The 7
  failures are all in test_phase03_course.gd, NOT re-pinned yet: fork 200 -> 190, `course_s(0, 50.0)` -> 40.0,
  branch length 240, deck samples (now 0 at 24 m; 3.2 from 38 m on), mapped progress of the ends [190, 454],
  preview marker 158, piece starts of R02 / R03 (L1, L1 + 90), merge [1, 261.69.., 0, 454.0], main climb
  samples (start + 4.0 -> 0.0, start + 16.0 -> 3.2), the shortcut (level: [0, 0, 0]; re-word "skyline": it runs
  beside the main route), the curve test (reads `Segments.course().centerline_s`, which is gone: use
  `course().centerline_s`; the mapping IS turned by the curve now; add: both sides of every connector coincide
  through `course().to_world`), gate of route 1 (L1 + 135; `graph.mapped_progress(1, gate) == 365.0`; stage
  samples at gate - 0.1 and gate), "M" [0, 469.5, 470.5] and "60 m into the segment".
- **OPEN PROBLEM, do first: the check is too slow.** test_course_assembly.gd took 379 ms before the check was
  wired and 607 ms now (about 24 assemblies: roughly 9 ms each), and the room of the whole run under 60 s is
  about 1 s. The cost is `RaceCourse.plan_at` per station (it integrates from 0 over all knots each time).
  Fix as written in "EXACT NEXT ACTION" step 3: station frames per chunk by a windowed `CourseRoute.plan_at`
  (and/or prune knots that equal both neighbours in `TrackAssembler._finish_course`; pruning changes the
  fingerprint and the pin "knots >= 10" that session 3 added to test_course_assembly.gd line ~147). Measure
  with case_times.gd and the suite time; target: the suite back near 400 ms.
- NOT done: steps 3 (optimise), 4 (test_phase03_course.gd; a `lane_shift` check in test_segment_registry.gd is
  optional), 5 (new suite test_route_clearance.gd), 6 (architecture lists and ARCH blocks: the architecture
  filter was NOT run in session 3 and will fail until `route_clearance.gd` is listed and the blocks name the
  new declarations), 7 (probe), 8 (documents), 9 (import, hygiene, whole run, `run_msec`).

## STATE AT THE 65 % CHECKPOINT OF SESSION 3 (older than the section above; the code list still holds)
### Code that is written
- scripts/race/course_route.gd, race_course.gd (session 2): knots `centerline_s` / `centerline_heading_deg` on
  both, static `CourseRoute.plan_at(knots_s, knots_deg, s) -> [across, along, heading rad]`,
  `RaceCourse.plan_at(route_id, s)`, `centerline_transform` through it. Empty knots = straight, as before.
- scripts/track_generation/segment_track.gd, track_segment_definition.gd, segment_course_layout.gd (session
  2): `lane_shift`, branch knots, `swing_heading_rad`, `swing_forward_m`, `track_plan`, `derived_bounds` over
  all tracks, `_branch_shape_problems`, `headroom_m` (3.6).
- scripts/track_generation/course_assembly.gd (session 3): its own `centerline_s` / `centerline_heading_deg`
  are REMOVED (fields and `to_bytes`); the course holds the knots.
- scripts/track_generation/track_assembler.gd (session 3): `_place_centerlines` writes the knots of every
  track into the draft of its route (route 0 from the start of the course; a branch from the direction of its
  fork, `_fork_headings`), `_finish_course` copies the knots of route 0 into the course and clears all-zero
  knots; `_build` asks `RouteClearance.problems(_course, layout.headroom_m)` when `RaceCourse.problems()` is
  empty and lists the findings as "course: ..."; the generated wrap is new: `LEAD_FORK_S` 40, `FINISH_MERGE_S`
  40, `WRAP_SWING_HALF_M` 13, `WRAP_RAMP_M` 12, `WRAP_LEVEL_M` 2; the lead-in branch piece forks from the main
  lanes `_main_offset` (2 to 4), swings over 0 to 26 m on the level to the lanes of the port and climbs over 28
  to 40 m; the finish piece descends over 2 to 14 m beside the main route and swings over its last 26 m on to
  the lanes 2 to 4; lengths derived (`_swing_forward`). `WRAP_RAMP_FROM` / `WRAP_RAMP_TO` are gone.
- scripts/track_generation/route_clearance.gd (session 3, whole file rewritten): `RouteClearance.problems(course,
  headroom_m)`; reasons start with "route closure:" (the lanes of every connector coincide within 1 cm and the
  headings within 0.01 degree), "surface clearance:" (one surface within 1 mm, or `headroom_m` apart) and "proxy
  clearance:" (six points of every proxy on the ground of another route inside its room). Frames come lazily
  from `RaceCourse.plan_at`; relies on packed arrays inside `_frames` being written in place
  (`_frames[route][index] = ...`): verify by the fixtures (NAN would show as garbage).

### DESIGN (changed in session 3 against the note of session 1: the MAIN route swings, the branch is straight)
Root cause: a branch piece had no plan shape, so it lay on the lanes that it forked from. Fix: routes part and
join on one level surface and differ in height only where they share no ground. `DECK_M` stays 3.2, so the drop,
its windows and the stepped drop test stay. Why the main route swings and not the branch: 03 "Main:
baseline-safe, longer", plan 4.1 "the technical clean finish is strictly earlier", and F01 already works that
way (the main route detours, the shortcut is the chord). The course then needs NO branch knots (routes 1 and 2
are straight); the generated wrap uses a swinging branch piece, so both paths of the model are used.
Rule (guide section 9, TD-060, KI-077): where two routes cover the same ground, their surfaces are one surface
or at least `headroom_m` apart (plan value 3.6 = apex 1.5 + standing 1.8 + slab 0.3; a data test compares it
with the movement tunables); no proxy of one route stands on ground of another inside its room; both sides of
every connector coincide in plan with equal headings.

### Numbers for tests/track_generation/segment_table.gd (NOT written yet)
Constants: `SWING_HALF_M` 13.0, shift 3 lanes (6.6 m): peak = `SegmentTrack.swing_heading_rad(6.6, 13.0)` (about
29.8 degrees), forward = `SegmentTrack.swing_forward_m(peak, 13.0)` (about 24.84 m).
- U06 (main 80 m): main centreline knots 40 / 53 / 66 m -> 0 / -peak / 0 (swings LEFT behind the fork); marker
  8 m (was 10); technical fork of the lanes 2 to 4 at 40 m (was 50; I4: (40 - 2.88 - 8) / 18 = 1.618 s of 1.48
  s); elevated track: offset 2, `lane_shift` +3, straight, length 14 + forward (about 38.84), elevation knots 26
  / 38 m -> 0 / 3.2; rows 24 ".O.O." and 68 "B...B" and the three anchors stay.
- R02 / R03 decks (`_deck`): `lane_offset` 5, level at 3.2 m, straight, 90 m; everything else stays.
- R04 (main 100 m): main elevation knots 4 / 16 / 68 / 84 m -> 0 / 3.2 / 3.2 / 0; main centreline knots 18 / 31
  / 44 m -> 0 / +peak / 0 (swings RIGHT on the terrace level); elevated track: offset 5, level 3.2, straight,
  `lane_shift` -3, `leaves` false, length 18 + forward (about 42.84); MERGE from its end on to main 44 m (was
  30), lanes [0,1,2] -> [2,3,4]; "M" row at 60 m (was 46; its dodge approaches from 47.5 m, clear of the merge);
  main anchors 4 m lane 0 and 50 m lane 0 (was 36); branch anchor 4 m lane 1; drop 68 / 84 / 98 unchanged.
  Risk to watch: the launch runs of the safe-option suite start at 68 - speed m in the lanes 1 to 3 and now
  meet "M" (59.5 m) in lane 2; if they fail, move "M" to 62 m.
- F01: the shortcut is LEVEL (drop its elevation knots), straight, `lane_shift` 0; everything else stays. The
  main route leaves the ground of the shortcut about 14 m behind the fork and returns about 14 m before the
  merge; all rows lie outside.
- Expected course: main 700 m, finish 680, checkpoints 138 / 365 / 580, STARTS unchanged; fork 190 m, merge
  454 m; route 1 = (14 + forward) + 90 + 90 + (18 + forward), about 261.68 m (2.32 m SHORTER than the 264 m of
  the main route between fork and merge); its pieces start at 0, L1, L1 + 90, L1 + 180 with L1 = 14 + forward;
  gate of R03 on route 1 at L1 + 135; "M" 469.5 to 470.5; previews [0, 158.0, 29.12 / 18] and [2, 512.0,
  29.12 / 18]; anchors 20 (13 / 5 / 2), proxies 48, rows 26, opportunities 33 unchanged.

## EXACT NEXT ACTION (session 4: start at step 3; steps 1 and 2 are DONE, step 4 is done for
## test_course_assembly.gd only)
1. DONE. `tools/dev/import`, then `tools/dev/run_tests -- --filter=track_generation`.
2. DONE. tests/track_generation/segment_table.gd and `tools/dev/godot --headless -s
   res://tests/track_generation/write_segments.gd` (run it again after ANY change of the table or of what the
   assembler writes; it prints `SEGMENTS_COURSE ... fingerprint=` and exits non-zero on any assembly problem).
3. FIRST: optimise, then measure the cost of the check: `tools/dev/godot --headless -s res://tests/race/case_times.gd --
   --suite=res://tests/track_generation/test_course_assembly.gd` (before: suite 426 ms). If an assembly got
   more than about 3 ms slower: prune redundant knots in `_finish_course`, or compute the station frames per
   chunk by a windowed `CourseRoute.plan_at` (own plan is additive: frame(s + d) = frame(s) + plan_at(window
   knots with absolute headings, d); a branch is the rigid transform of its own plan from `plan_at(route, 0)`).
4. Re-pin the suites: test_course_assembly.gd (`COURSE_FINGERPRINT`; piece starts and lengths through
   `SegmentTrack.swing_*`; port pin offset 5; the refusal texts "leaves from lane 5 ... enters at lane 1" etc.;
   previews; lead-in fork 40, finish merge 40, heights of the wrap pieces; the "too short" marker: 30 m before
   the fork at 40), test_phase03_course.gd (fork 190, merge 454, branch length and samples, rails, gate, "M",
   the shortcut is level and beside, the test of the curve now reads `course().centerline_s`, the mapping IS
   turned by the curve, both sides of each connector coincide), test_segment_registry.gd (elevated offset of
   U06 stays 2; add `lane_shift`), test_segment_safe_options.gd (48 / 26 unchanged).
5. New suite tests/track_generation/test_route_clearance.gd: the course and the eight alone-courses have no
   finding (direct call); `headroom_m` against the tunables; hand-made `RaceCourse` fixtures: a branch straight
   over the lanes it forked from with a ramp and a 3.2 m deck (the pattern of the review: "surface clearance"
   with pinned stretch), the same deck at 3.6 m (ramps only), a blocker and a gap on a shared level apron
   ("proxy clearance"), a blocker under a 3.6 m deck (allowed), a branch 1 m too long ("route closure"), a
   swinging branch (U06 variant) whose climb starts inside the swing (through the assembler: "course: surface
   clearance").
6. Architecture: add `res://scripts/track_generation/route_clearance.gd` to `KNOWN_SIMULATION_SCRIPTS`
   (tests/architecture/test_layer_rules.gd) and `RouteClearance` to `IMPLEMENTED`
   (tests/architecture/test_interface_document.gd); ARCH 4.29 block for `RouteClearance`, and the blocks of
   `RaceCourse` / `CourseRoute` (4.16 / 4.26), `SegmentTrack`, `TrackSegmentDefinition`, `SegmentCourseLayout`,
   `CourseAssembly`, `TrackAssembler` must name every public declaration that changed (`plan_at`, knots,
   `lane_shift`, `swing_*`, `track_plan`, `headroom_m`, the new wrap constants; `centerline_*` left
   `CourseAssembly`). Run `tools/dev/run_tests -- --filter=architecture`.
7. Evidence: a probe script in the evidence folder (world lookup by brute force: for every tick of the
   reviewer's runs, is the surface of another route inside the body; plus the list of shared ground with the
   height gaps) and its output; the reviewer's probe as "before" (its `_gap` compares positions along the
   routes only, which is no measure once the routes lie beside each other); COMMANDS.md sections for session 3
   with the old and new fingerprint and the reason.
8. Documents: guide sections 2, 3, 4 (the false sentence "a 3.0 m blocker stands under it"), 5 (registry
   problems refuse an assembly), 6, 8, 9 (new rule); TD-060 (registry item, layout, headroom 3.6, the mapping);
   KI-074 (mapping now built here), KI-077; DEVELOPMENT_STATUS row.
9. `tools/dev/import`; `tools/dev/run_tests -- --filter=hygiene`; whole `tools/dev/run_tests` (failed=0,
   `run_msec` under 60000: record it). Structured output with `delete_files` tests/race/setup_cost.gd and
   tests/race/setup_cost.gd.uid.

## Facts found (do not look up again)
- Suites are found as tests/<area>/test_*.gd; a new suite needs no registration.
- Hit model (scripts/movement, OUT of scope): a wall cannot keep every racer out, and a wall under a low ramp
  reaches through its surface: walls were rejected as a fix.
- Movement tunables: standing 1.8 m, jump apex 1.5 m, lane change 0.16 s, cap 18 m/s, base 12 m/s, lane width
  2.2 m. Blocker: lateral -1..1, s -0.5..0.5, 3.0 m high. Opportunity approach: 12 m before the hazard.
- `RouteGraph` maps the progress of a branch piecewise linearly through its gates, so the branch need not be as
  long as the main route beside it. Connector ends, proxies, anchors and skill spans keep 1.0 m from each other.
- Layer order: race may not name track_generation. tests/architecture/test_interface_document.gd checks that
  the ARCH blocks hold every public declaration of RaceCourse, CourseRoute and the track_generation classes.
- The harness holds every .tres of resources/ (never mutate loaded data); `Resource.duplicate()` shares lists.
- Session 1 results (defect 2): `-- --filter=track_generation` 36 tests failed=0, architecture 33, hygiene 7
  (COMMANDS.md section 1). Start of session 3: track_generation `failed=2` (fingerprint `425b5fd6bc7bcffe`
  against the old pin `093c39b7f605f596`; "the course holds no heading"), both expected until the re-pin.
- Still to write for defect 2: one sentence in TD-060 and in guide section 5.
