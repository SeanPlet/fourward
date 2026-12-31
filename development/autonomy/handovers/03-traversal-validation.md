# Handover: 03-traversal-validation (session 11 = LAST; read "SESSION 11" first, then older blocks)

## SESSION 11 (newest; THE TRUTH)
- 11.1 DONE + IN COMMANDS.md: `tools/dev/import` exit 0; whole `tools/dev/run_tests` exit 0 `suites=145
  tests=1045 failed=0 run_msec=58435` (no project file changed before it).
- 11.2 DONE + IN COMMANDS.md: final-tree gate run (data .tres/segment_table.gd were rewritten in 9.5,
  after both recorded tool runs) into traversal_guards_session11.jsonl -> exit 0, verdict pass, 198/198,
  every count = 7.2 (645 s). Waited with the new read-only helper evidence/.../wait_for_summary.gd.
- Verified this session: regression anchor pins unchanged (hazard-run pins = 01-collision-recovery
  evidence, race pins = 03-slipstream re-pin; finish ticks 3794/3442/7589/6885 in the tests); guide
  section 10 exists.
- 11.3 DONE + IN COMMANDS.md: injected run exit 1, failed 5 / passed 198, same named defects as 9.2.
- 11.4 DONE + IN COMMANDS.md: final `tools/dev/import` exit 0; whole `tools/dev/run_tests` exit 0
  `suites=145 tests=1045 failed=0 run_msec=58834`.
- SESSION 11 END STATE: TASK COMPLETE. Every acceptance criterion checked on the final tree; returned
  `complete`. No work left. Files changed this session: COMMANDS.md (section 11), this handover, NEW
  evidence wait_for_summary.gd, traversal_guards_session11.jsonl, traversal_guards_injected_session11.jsonl.
- (was) 11.3 RUNNING (background): final-tree injected run into traversal_guards_injected_session11.jsonl
  (`--inject=gate_skip_connector,impossible_row`). Expect exit 1, failed 5 (c2_c5_course_data 1,
  i1_i2_reachability 4), passed 198, same named reasons as 9.2. Wait with
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/wait_for_summary.gd
  -- res://development/autonomy/evidence/03-traversal-validation/traversal_guards_injected_session11.jsonl 540`,
  record COMMANDS 11.3, then return complete.
- If this session dies first: nothing is broken; the next session reads the summary line of that file (or
  reruns the command), records 11.3 and returns complete.
- SUPERVISOR CHECKPOINT (session 11) handled; state above is current. Glob by modification time: no file
  under scripts/ changed after the 9.2 injected run; after it only segment_table.gd, the .tres data,
  test_traversal_reachability.gd and the four session-10 test files (test_hazard_field, route_tour,
  test_route_progress, test_hazard_run) changed. Checking now that the tool does not load those four.

## SESSION 10 (older)
- 10.1 start: `tools/dev/import` exit 0; whole `tools/dev/run_tests` exit 0 `suites=145 tests=1045
  failed=0 run_msec=60145` (OVER 60 s; every suite a bit slower, hygiene 4747).
- 10.2 case_times (8 suites): hazard_field query test 1096, route_progress race test 972, hazard_run
  recovery bytes 609 / another script 340, windows route transitions only 173 (cut there = no gain).
- 10.3 TIME CUTS (same checks, side by side, prepared on the main thread):
  tests/movement/test_hazard_field.gd query test -> `_ask_queries(run)` per rate + `side_by_side`
  (1096 -> 621 ms); tests/race/route_tour.gd `run()` = `prepare()` + `step_to_end()`;
  tests/race/test_route_progress.gd `tour_of` prepares all 4 tours and steps them side by side
  (972 -> 509 ms); tests/movement/test_hazard_run.gd `run_once` = `prepare_run` + `step_run`,
  recovery-bytes 8 resumed runs and another-script 4 runs side by side (609 -> 318, 340 -> 200 ms;
  changed course now built per rate, its moved==1 check per rate). All PASS via case_times;
  `tools/dev/run_tests -- --long --filter=test_hazard_run` exit 0 8/8 (long test included);
  route_progress_report tool exit 0 verdict pass (evidence route_progress_report_session10.txt).
- 10.4 WHOLE RUN after the cuts: `tools/dev/run_tests` exit 0 `suites=145 tests=1045 failed=0
  run_msec=58209` (TESTS_HELD files=84 changed=0, held_back=19); hazard_field 1433->741, hazard_run
  1353->859, route_progress 1084->641 ms; checkpoint_guards 1909, fixtures 839, reachability 877,
  rules 85, windows 559. TREE GREEN, margin ~1.8 s.
- AT 65 % CONTEXT (supervisor checkpoint), DONE: COMMANDS.md section 10 (10.1-10.4) WRITTEN;
  docs/TECHNICAL_PLAN.md TD-061 item 10 now also names test_hazard_field/test_hazard_run/
  test_route_progress (TECHNICAL_PLAN is read by data tests -> the final whole run must come after it).
- LEFT (exact): (a) docs/KNOWN_ISSUES.md (no test reads it): top note after line 319 (the
  03-segment-templates-fix1-1 note; same style, count 6 BLOCKED, 9 UNVERIFIED, 39 OPEN, 24 resolved: 78
  entries); KI-078 row after the KI-077 row (line 411), before "## D." (columns: ID | Issue | Description |
  Impact | Status | What unblocks it | Owning phase; OPEN; Phase 03); KI-077 row: items (3) rails/transfer/
  technical fork now I5-checked + crossed by placed windows, (4) checker exists, pilot runs retired,
  validation version 2, (7) TESTING_GUIDE section 17 describes run_side_by_side; KI-066 row line 402:
  sentence before " The register of section I is the present one" (59296/58986 before its first suite;
  suites ~4.2 s; eight earlier suites side by side incl. 10.3 numbers; 58979/59324/59584 sessions 7-9;
  60145 start of session 10; 58209 after the cuts; final run) + impact column first sentence; section J
  row after line 619 (6 columns: Task | Date | Opened | Closed | Changed | Evidence).
  (b) docs/DEVELOPMENT_STATUS.md row after `03-segment-templates-fix1-1` (~line 533, 7 columns).
  (c) DONE: final `tools/dev/import` exit 0; whole `tools/dev/run_tests` exit 0 `suites=145 tests=1045
  failed=0 run_msec=57865` (after TD-061 edit); COMMANDS 10.5 WRITTEN. Only (a) and (b) are left (docs
  no test reads), then return complete.
- (a) DONE: KNOWN_ISSUES top note, KI-077 items (3)/(4)/(7) + unblock column, KI-078 row, KI-066 sentence
  + impact column, section J row. (b) DONE: DEVELOPMENT_STATUS row `03-traversal-validation` (after the
  fix1-1 row, before "## Where to look").
- SESSION 10 END STATE: ALL WORK DONE. Every acceptance criterion is believed met (final whole run 57865 ms,
  failed=0; tool gate run pass / injected run fail with named defects; fixtures; C6 2,000/rate; replay;
  regression anchor pins pass in the default run). Returned `partial` ONLY because the supervisor's 79 %
  wrap-up message asked for it. EXACT NEXT ACTION for a fresh session: `tools/dev/import`, whole
  `tools/dev/run_tests` (expect failed=0, run_msec ~58 s), add the run to COMMANDS.md as 11.1, then return
  `complete` (no code or doc work left). Files changed this session: tests/movement/test_hazard_field.gd,
  tests/movement/test_hazard_run.gd, tests/race/route_tour.gd, tests/race/test_route_progress.gd,
  docs/TECHNICAL_PLAN.md (TD-061 item 10), docs/KNOWN_ISSUES.md, docs/DEVELOPMENT_STATUS.md, COMMANDS.md,
  evidence route_progress_report_session10.txt, this handover.

## SESSION 9 END STATE (older; superseded by SESSION 10 where it differs)
- WHOLE RUN after all session-9 code: `tools/dev/import` exit 0; `tools/dev/run_tests` exit 1,
  `suites=145 tests=1045 failed=1 run_msec=59584` (`TESTS_HELD files=84 changed=0`, held_back=19). The 1
  failure = hygiene: test_traversal_reachability.gd:133 and :137 had 102 columns -> FIXED (split lines, same
  checks); `tools/dev/run_tests -- --filter=hygiene` -> exit 0, 7/7. Suite times in that run: checkpoint_guards
  1962, fixtures 805, reachability 824 (6 tests), rules 73, windows 551 (3 tests) ms. The earlier filtered
  `--filter=track_generation` run: exit 0, 11 suites, 62 tests, failed 0 (pace test + version-2 registry).
- ROOM: 59584 ms is only 0.4 s under 60 s. If the next whole run is >= ~59.8 s, cut the route-transition test
  to one lane per fork (the middle of `connector.from_lanes`; keep all 4 cases; update its header comment +
  guide 10.2 bullet "from every lane" + section 12 row) before anything else.
- EXACT NEXT ACTIONS (session 10): (1) `tools/dev/import`; whole `tools/dev/run_tests` (want failed=0,
  run_msec < 60000; if over -> the cut above, rerun). (2) COMMANDS.md: sections 9.1-9.6 WRITTEN; add section
  10 (session 10) with the final whole run. (3) docs/KNOWN_ISSUES.md: top note (after
  the 03-segment-templates-fix1-1 note ~line 319: KI-078 new, KI-077 items (3)/(4)/(7) updated, KI-066 times,
  count 6 BLOCKED, 9 UNVERIFIED, 39 OPEN, 24 resolved: 78 entries), KI-078 row at the end of section C (after
  KI-077, before "## D."): limits = two base speeds + 3 sub-tick phases; reachable set by bounds (argument
  tested on open ground only, not on ramps/rails, which the probe steps); C6 random not exhaustive, whole fuzz
  only in the tool (~10 min, not in the default run; default run = placed windows + 4 random placements per
  config); no person played (KI-007); default-run room ~0.4 s (KI-066). KI-077: item (3) rails/transfer/
  technical fork now I5-checked + C3 windows; item (4) checker exists, pilot runs retired, validation version
  2; item (7) TESTING_GUIDE section 17 now describes run_side_by_side. KI-066: sentence with this task's runs
  (58979 start of session 7 / 59324 session 8 / 59584 session 9 / final). Section J row. (4)
  docs/DEVELOPMENT_STATUS.md: a row after `03-segment-templates-fix1-1` (line ~533) in the same 7-column
  format (task, date, what exists, commands, result with run_msec before 58986 (COMMANDS 4.1) and after, evidence,
  unverified). (5) Return complete if all criteria hold.
- DOCS DONE in session 9: guide sections 2 (validation_version row: 2), 10.2 (I3 route transitions), 12
  (windows + reachability rows), 13 (KI-078 in the intro, no "not yet probed"); TECHNICAL_PLAN TD-061 (whole
  entry incl. injected run, version 2, pace test); TESTING_GUIDE section 17 (suites, tool, case_times,
  run_side_by_side rules, KI-078).

## SESSION 9 AT 65 % CONTEXT (older lines of this session)
- DONE + RECORDED ON DISK (not yet in COMMANDS.md -> write section 9):
  9.1 start `tools/dev/import` exit 0.
  9.2 INJECTED RUN FINISHED: exit 1; summary verdict fail, lines 203, passed 198, failed 5,
      failed_checks {c2_c5_course_data: 1, i1_i2_reachability: 4}, msec 606833 (fuzz 601875), 2000 course
      sequences/rate, routes all taken, replayed 1676 (course 824). Fail lines: course+gate_skip_connector
      "course: connector 3 leads into another stage: stage 3 at the end of route 2, stage 2 where it joins
      route 0" (+ "the mapped progress of route 2 must rise along it", route graph same, "gate judge:
      connector 3 joins stage 3 to stage 2", "race: the race refuses the course"); S01+impossible_row at
      60/12, 60/18, 120/12, 120/18: "I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no
      lane change, jump or slide clears it from a free racer in any lane". File
      traversal_guards_injected.jsonl (204 lines, summary last).
  9.3 NEW TEST route transitions (test_traversal_windows.gd, see below) -> filtered exit 0, 3/3.
  9.4 NEW TEST tests/track_generation/test_traversal_reachability.gd::test_the_pace_of_a_baseline_racer_
      depends_on_neither_its_lane_nor_its_mode (PACE_PLANS x 4 configs, exact equality of s and speed per
      tick with a no-press middle-lane racer) -> WRITTEN, NOT YET RUN.
  9.5 VALIDATION VERSION 1 -> 2 (tests/track_generation/segment_table.gd `VALIDATION_VERSION`, comment);
      `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` exit 0, failures=0,
      course fingerprint 30639968b1b5ace7 and F01 alone 6e3560d63d343195 UNCHANGED (fingerprint does not
      cover template metadata); all 8 .tres now `validation_version = 2`. TODO docs: guide line 71 "(1)" ->
      "(2 ...)", TD-061 sentence, KI-077 item (4).
  DOCS DONE this session: guide 10.2 (I3 route transitions bullet), section 12 windows row, section 13
  intro (KI-078 listed) + bullet (no "not yet probed"); docs/TECHNICAL_PLAN.md TD-061 (full entry, before
  "## 3."). DOCS LEFT: guide line 71 + section 12 reachability row (pace test); TD-061 add version-2 and
  injected-run sentence; docs/KNOWN_ISSUES.md: top note (after the 03-segment-templates-fix1-1 note ~line
  319), KI-078 row in section C after KI-077 (limits: two base speeds + 3 phases; reachable set by bounds,
  argument tested on open ground only; C6 random not exhaustive, whole fuzz only in the tool ~10 min; no
  person played; default run room), KI-077 update sentences for items (3) and (4), KI-066 sentence with
  final run times, section J row; docs/TESTING_GUIDE.md tool section; docs/DEVELOPMENT_STATUS.md row.
- EXACT NEXT ACTIONS: (1) `tools/dev/run_tests -- --filter=track_generation` (expect all pass incl. the
  pace test and the registry test with version 2); (2) docs left (above); (3) COMMANDS.md section 9;
  (4) `tools/dev/import` then whole `tools/dev/run_tests` (want failed=0, run_msec < 60000; last 59324);
  (5) KI-066 sentence with the number; handover; return complete.

## SESSION 9 (older lines of this session)
- Start: `tools/dev/import` exit 0. Injected tool run started in the background (task byyynl108;
  output file = traversal_guards_injected.jsonl); FINISHED (see 9.2 above).
- I3 ROUTE-TRANSITION QUESTION RESOLVED (not a defect): read scripts/movement/movement_integrator.gd:
  `was_airborne` is taken at (D) AFTER the jump of (C) of the same tick, and GrindJudge.after_movement sets
  jump_tick = tick before _judge_crossing -> a take-off in the crossing tick pays. NEW TEST
  tests/track_generation/test_traversal_windows.gd::test_every_route_transition_pays_inside_its_window_and_
  nothing_outside_it (course + U06 alone x 4 configs, every fork lane, early/first/last/ground ->
  outside_window/granted/granted/not_airborne, 20 FLOW, lands on the branch, no hit):
  `tools/dev/run_tests -- --filter=test_traversal_windows` exit 0, 3/3 (2052 ms, measured while the
  injected run used the CPU). Header comment of the suite updated. Record as COMMANDS 9.x.
- NEXT: when the injected run ends, record it (COMMANDS 9.x); docs KI-078 (no I3 transition item: it is
  now tested), TD-061, TESTING_GUIDE, DEVELOPMENT_STATUS, guide section 10.2/12 (the transition test),
  KNOWN_ISSUES J row + KI-077 items (3)/(4) + KI-066 runs; final import + whole run.

## SESSION 8 END STATE (older; superseded by SESSION 9 where it differs)
- Tree GREEN at the last whole run (`suites=145 tests=1043 failed=0 run_msec=59324`, COMMANDS 8.5). After it
  only docs and tests/architecture/test_interface_document.gd changed: `tools/dev/run_tests --
  --filter=architecture` -> exit 0, 33/33 (the 3 new blocks equal their scripts). COMMANDS.md section 8
  (8.1-8.5) WRITTEN; add 8.6 (architecture filter run above) and later runs.
- DOCS DONE: docs/ARCHITECTURE.md section 4.30 (TraversalProbe, TraversalChecker, TraversalRules blocks) +
  IMPLEMENTED list; docs/TRACK_SEGMENT_GUIDE.md section 12 (rows for the 5 new suites, safe-options row = rule
  10 only, architecture note) and section 13 bullets (they cite **KI-078, NOT YET WRITTEN**).
- INJECTED RUN: started in the background at the end of session 8; NOT finished when the session ended (no
  summary line in traversal_guards_injected.jsonl) -> RERUN IT FROM THE START (it overwrites the file).
- EXACT NEXT ACTIONS (session 9), in order:
  (1) `tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd --
      --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards_injected.jsonl
      --inject=gate_skip_connector,impossible_row` in the background (~10 min, all CPU: no timing run
      meanwhile). Expect exit 1, `TRAVERSAL_GUARDS_FAIL` lines naming "connector 3 leads into another stage"
      (c2_c5_course_data course + judge "joins stage 3 to stage 2") and "I1: route 0 row 1 ... is
      unsolvable" (S01 i1_i2_reachability lines); every other line pass. Record as COMMANDS 8.7/9.x
      (summary line, failed_checks, msec).
  (2) While it runs: docs/KNOWN_ISSUES.md KI-078 (section C, OPEN; grep the format of KI-077 first): limits of
      the checker (base speeds 12/18 and 3 phases, not every speed; C6 random not exhaustive; I3 route
      transition take-off in the crossing tick UNVERIFIED: GrindJudge._judge_crossing needs report.airborne at
      the start of the tick and tick - jump_tick < window, so maybe only window-1 take-off ticks pay vs
      docs/FLOW_SYSTEM.md 20.6 "up to and including the tick of the crossing"; probe before calling it a
      defect); add KI-078 to the intro line of guide section 13 ("Listed in docs/KNOWN_ISSUES.md as ...").
      docs/TECHNICAL_PLAN.md TD-061 after TD-060 (line ~3752 heading format `### TD-060 ...`): checker design
      (probe = real integrator + landing penalty, reachable set from lines, bounds I2, PHASES 3, paths replayed),
      rules class, judge/windows/fuzz in tests, the tool, F01 fix, side-by-side time cuts. docs/TESTING_GUIDE.md:
      the tool `traversal_guards.gd` (--out, --inject, --sequences, --alone) + measuring tools in evidence.
      docs/DEVELOPMENT_STATUS.md: a row for this task.
  (3) Final: `tools/dev/import`, whole `tools/dev/run_tests` (want failed=0, run_msec < 60 s; last 59324;
      if over, next cut: tests/movement/test_hazard_run.gd recovery-bytes test 639 ms, 8 resumed runs; its
      run_once builds a Fixture (loads tunables) inside: prepare fixtures on the main thread first).
      Record; then return complete if every criterion holds.

## SESSION 8 AT 66 % CONTEXT (older lines of this session)
- Tree GREEN: whole run exit 0 `suites=145 tests=1043 failed=0 run_msec=59324` (after the cuts; margin
  only ~0.7 s). Cuts DONE + PASSING (case_times and the whole run; `--long --filter=test_race_simulation
  .gd::test_four_racers` exit 0, 2/2): test_race_progress (2 tests: 1148->834, 588->447 ms) and
  test_race_simulation (overlap 737->420, set-up change 389->220, hard limit 340->263 ms); suites in the
  whole run: race_progress 2150->1693, race_simulation 2218->1613 ms.
- REVERTED experiments (record in COMMANDS 8.x): Kit.run_side_by_side high priority (12 threads: checker
  1322->1753, replay 970->1204 ms; 6 tasks: 1406/818 ms) -> default kept (3 low-priority threads is the
  sweet spot); replay in 2/4 parts per config -> no gain. Probe load_probe.gd (evidence): 408 scripts
  sequential 10468 ms vs threaded 10469 ms -> script compile is serialized; hygiene unchanged.
- Kept: test_traversal_reachability replay check `replayed == number of course paths` (new check).
- NOT YET RECORDED in COMMANDS.md: everything of session 8 (write section 8: 8.1 start 60450 failed=1
  hygiene line; 8.2 case_times numbers; 8.3 experiments; 8.4 cuts; 8.5 whole run 59324).
- EXACT NEXT ACTIONS: (1) COMMANDS.md section 8; (2) injected tool run IN THE BACKGROUND (~10 min, uses
  all CPU: no timing runs meanwhile): `tools/dev/godot --headless -s res://tests/track_generation/
  traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/
  traversal_guards_injected.jsonl --inject=gate_skip_connector,impossible_row` (expect exit 1 naming
  "connector 3 leads into another stage" and "I1: route 0 row 1 ... is unsolvable"); (3) docs while it
  runs (guide section 12 table + 13 bullets; ARCH blocks TraversalProbe/Checker/Rules + IMPLEMENTED in
  tests/architecture/test_interface_document.gd; TESTING_GUIDE tool + case_times note; TECHNICAL_PLAN
  TD-061; KNOWN_ISSUES (I3 route-transition question unverified -> OPEN KI if not probed);
  DEVELOPMENT_STATUS row); (4) final `tools/dev/import` + whole `tools/dev/run_tests`; record; handover.

## SESSION 8 (older lines of this session)
- Start: import exit 0; whole run exit 1 `suites=145 tests=1043 failed=1 run_msec=60450` (OVER 60 s;
  the failure = hygiene: test_traversal_windows.gd:68 had 101 columns -> FIXED). Not yet in COMMANDS.md.
- NEW measuring tool (evidence only): development/autonomy/evidence/03-traversal-validation/case_times.gd
  (`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd
  -- res://tests/<suite>.gd ...` prints CASE_TIME per test, slowest first).
- FINDINGS (record in COMMANDS 8.x): side by side tops out at ~3 jobs: WorkerThreadPool low-priority
  groups get 0.3 x 12 = 3 threads; tried high_priority=true in Kit.run_side_by_side -> SLOWER (checker
  1322 -> 1753 ms, replay 970 -> 1204 ms): contention, REVERTED. Replay split into 2/4 parts per config
  (+ own course copies): 791/953/970 ms vs 793 before -> REVERTED (kept one new check: replayed ==
  number of course paths).
- TIME CUTS DONE (rates/races side by side, every check kept, checks after the jobs):
  tests/race/test_race_progress.gd scripted ranking 1148 -> 834 ms, staggered ranking 588 -> 447 ms
  (both PASS via case_times); tests/race/test_race_simulation.gd overlap test 737 -> 420 ms (PASS;
  `check_shared_races(seconds)` + static `_step_shared_part`, racer_bytes/gathering_press now static;
  long test uses it too: run `tools/dev/run_tests -- --long --filter=test_four_racers` once);
  IN PROGRESS (written, NOT yet run): set-up change test (`_step_with_rare_jumps`, `change_everything`)
  and hard-limit test (needs static `_run_to_the_limit(run)` writing ended_at, last_events,
  wrong_rankings, early_marks, state -- being added now).
- NEXT: finish `_run_to_the_limit`; case_times on test_race_simulation (expect PASS); maybe
  tests/movement/test_hazard_run.gd recovery-bytes test (639 ms, per-rate loop); then
  `tools/dev/import`, whole `tools/dev/run_tests` (want <= ~58.5 s); then steps (3)-(5) of the
  session-7 list below (injected tool run in the background ~10 min, I3 route-transition probe, docs).

## SESSION 7 END STATE (older; supersedes the session-7 lines below it)
- Files this session: NEW tests/track_generation/traversal_guards.gd (tool), gate_fuzz.gd (whole-race
  C6), test_traversal_windows.gd (I3 perfect windows, 2 tests, PASS filtered, strict free_from check holds);
  EDITED gate_windows.gd (comment: E hold), tests/architecture/test_layer_rules.gd (+3 traversal scripts
  in KNOWN_SIMULATION_SCRIPTS; architecture 33/33 pass), docs/TRACK_SEGMENT_GUIDE.md (NEW section 10
  Validation 10.1-10.6; old 10-12 renumbered 11-13; rules 10 and 18 texts updated). COMMANDS 7.1-7.3.
- GATE RUN DONE (finished just after the report): the full tool run exited 0, summary verdict pass,
  198/198 lines, 2,000 course sequences per rate, every route taken, 1676 paths replayed, 597 s
  (COMMANDS 7.2; evidence traversal_guards.jsonl). Step (2) below is DONE: do not rerun it.
  NOT VERIFIED: no whole default run since the windows suite was added (risk: run_msec near 60 s;
  last 58979 ms without it).
- EXACT NEXT ACTIONS (session 8):
  (1) `tools/dev/import`; whole `tools/dev/run_tests` (record run_msec; if >= ~59.5 s, free time: e.g.
      test_race_simulation/test_race_progress side by side, or cut the window suite's race sample);
  (2) full tool run in the background (`tools/dev/godot --headless -s res://tests/track_generation/
      traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/
      traversal_guards.jsonl`; est. 10-15 min) -> expect exit 0, summary verdict pass; record 7.4/8.x;
  (3) injected run: same with `--out=.../traversal_guards_injected.jsonl
      --inject=gate_skip_connector,impossible_row` -> expect exit 1 naming "connector 3 leads into
      another stage" / "joins stage 3 to stage 2" and "I1: route 0 row 1 ... is unsolvable"; optionally
      each injection alone into its own file; record;
  (4) route-transition I3 question (item (3) below) by a probe;
  (5) docs left: guide section 12 tests table (rows for test_traversal_reachability/_rules/_fixtures/
      _windows, test_checkpoint_guards; fix the test_segment_safe_options row: rule 10 only) and section
      13 bullets (checker done); ARCH 4.30 blocks TraversalProbe/TraversalChecker/TraversalRules + add to
      IMPLEMENTED in tests/architecture/test_interface_document.gd (every public declaration, single-line
      signatures, "Implemented by task `03-traversal-validation`"); TESTING_GUIDE tool section;
      TECHNICAL_PLAN TD-061; KNOWN_ISSUES KI-078 if anything stays open; DEVELOPMENT_STATUS row.

## SESSION 7 (older lines of this session)
- Start: import exit 0; whole run exit 0 `suites=144 tests=1041 failed=0 run_msec=58979` (COMMANDS 7.1).
- DONE: tool tests/track_generation/traversal_guards.gd (+ tests/track_generation/gate_fuzz.gd: whole
  races, 4 random racers, judge every tick). Options --out, --inject=gate_skip_connector,impossible_row
  (comma list), --sequences (course per rate, default 2000), --alone (per template config, default 64).
  Sizing runs pass everything but c6_count/F01 route coverage at tiny counts (COMMANDS 7.2).
- RUNNING (background task bzdlxuatx, started ~mid-session): full gate run `tools/dev/godot --headless -s
  res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/
  03-traversal-validation/traversal_guards.jsonl` (expect ~10-15 min; check the file's last line =
  summary; record in COMMANDS 7.3 with msec_by_part, c6 counts per rate, routes taken, replayed paths).
- AT 66 % CONTEXT (supervisor checkpoint). EXACT NEXT ACTIONS, in order:
  (1) when bzdlxuatx ends: record 7.3; if every line passes, run the injected run in the background:
      `... traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/
      traversal_guards_injected.jsonl --inject=gate_skip_connector,impossible_row` (expect exit 1, only
      the injected lines fail: `c2_c5_course_data` course+gate_skip_connector "connector 3 leads into
      another stage" + judge "joins stage 3 to stage 2"; 4 `i1_i2_reachability` S01+impossible_row
      lines "I1: route 0 row 1 ... is unsolvable"); record 7.4. If time allows also each injection
      alone (files ..._injected_gate_skip_connector.jsonl / ..._injected_impossible_row.jsonl).
  (2) WRITTEN, NOT YET RUN: tests/track_generation/test_traversal_windows.gd (2 tests: every window of
      36 configs side by side; race sample dodge+slide x 4 configs). OPEN READING: "opens in a state
      of the reachable set" checked strictly (open_s >= free_from) may fail e.g. F01 shortcut row 31 at
      18 m/s (window opens ~25.1 m, free_from ~26.65 m); if so, check open_s >= free_s - lateral room
      (beyond the line of the row before: some reachable state stands there) and document the reading.
      Design notes kept below:
      per config (36) validator = SkillActionValidator.new(course.opportunity_set,
      HazardField.new(course.build_proxies(), config), PerfectKit.params_of(rate),
      FlowKit.economy(rate), config, Kit.RACE_ID) built on the main thread; in side-by-side jobs per
      opportunity x PerfectKit.lane_pairs: s0 = approach_s + OFFSET*step, tick0 = floori(s0/step),
      last = validator.last_safe_offset(id, tick0, s0, speed, lane, target, 100000) == PerfectKit.last_safe
      (own[0] = first proxy of opportunity.proxy_ids order), window = validator.window_ticks(),
      last - window + 1 >= 0, s0 + step*(last-window+1) >= Traversal.checked()[key].free_from(route,
      reach_start(own[0]) - 0.5*racer_length - cap*dt), PerfectKit.sweep (field of own proxies, lead =
      max(0,last-window-1)) at first/last: no HARM, last+1: HARM. Plus a race sample on the course
      (like tests/flow/test_perfect_windows.gd `_check_hand_window`: first, last -> PERFECT_ACTION +
      granted; first-1 -> outside_window, no FLOW; last+1 -> hit) for one dodge + one slide per rate x
      speed. Keep it cheap (room ~1.0 s; last whole run 58979 ms).
  (3) ROUTE TRANSITION I3 QUESTION (open, unverified): GrindJudge._judge_crossing needs
      `report.airborne` (= mode AIRBORNE at the START of the tick) and `tick - jump_tick < window`, so a
      take-off in the crossing tick gives not_airborne: only window-1 take-off ticks pay, while
      docs/FLOW_SYSTEM.md 20.6 says "the last seconds_to_ticks(...) ticks up to and including the tick
      of the crossing". Verify with a probe (place a racer in a fork lane of technical connector of
      U06 alone / course, JUMP k ticks before the crossing, k = 0, 1, window-1, window) BEFORE calling
      it a defect; if real: fix in scripts/flow/grind_judge.gd (e.g. count from the crossing tick - 1
      or accept a take-off in the crossing tick) + test + FLOW_SYSTEM note, or record as OPEN KI.
  (4) docs: guide new section 10 "Validation" (I1-I7, C1-C7, checker, rules, judge, tool; renumber
      old 10-12 -> 11-13; line 438 "suite of section 11" -> 12; rule 10 text: room needed by the
      checker; rule 18: pilot runs retired); ARCH 4.x blocks TraversalChecker/TraversalProbe/
      TraversalRules + KNOWN_SIMULATION_SCRIPTS (tests/architecture/test_layer_rules.gd) + IMPLEMENTED
      (tests/architecture/test_interface_document.gd); TESTING_GUIDE tool section; KNOWN_ISSUES;
      DEVELOPMENT_STATUS row; TECHNICAL_PLAN TD entry (next free TD-061?, KI-078?: grep first).
  (5) final: tools/dev/import, tools/dev/run_tests (record run_msec < 60 s), COMMANDS.md, handover.

## SESSION 6 END STATE (newest; THE TRUTH; supersedes the session-6 lines below it)
- Tree: last whole run `suites=144 tests=1041 failed=1 run_msec=59374` (COMMANDS 6.4); the 1 failure
  (two long lines) FIXED after it (hygiene line test exit 0). Whole run NOT rerun since: expect
  failed=0, ~59.4 s. ROOM ONLY ~0.6 s.
- DONE + PASSING: test_recovery side by side (6.2); gate_judge.gd + gate_windows.gd +
  test_checkpoint_guards.gd (5 tests, C1-C5, C7 + small C6 sample, 36 configs; 6.3); traversal_kit
  `ruled()` + `rail_entries()`; test_traversal_rules uses `Traversal.ruled()`.
- EXACT NEXT ACTION (session 7): (1) whole run to confirm failed=0; (2) FREE >= 1.5 s: candidates
  test_race_simulation (hard-limit 454 ms + slow-racers test: run both rates side by side, prepare on
  main thread, step in job, checks after), test_race_progress (ranking tests), test_hazard_run 1349,
  test_camera_capture 1386; also gate windows cost 670 ms: cut copy_state_to per tick if possible;
  (3) tool tests/track_generation/traversal_guards.gd (extends SceneTree; `-- --out=<file>` JSONL per
  check + summary {"verdict": "pass"}; checker+rules problems per config, window judge per config,
  full C6 = whole races from the grid, 4 random racers per race (Fuzz.random_press + Shift hold, seeded),
  GateJudge observing every tick, >= 1,000 sequences per speed per rate on the course (2,000/rate) +
  e.g. 48/speed/rate per template; FLOW <= Windows.flow_bound(course, max_s per route, draft starts,
  cap, speed cap); routes taken counted; replay of every course safe path (Traversal.replay_failures);
  `--inject=gate_skip_connector` (course copy: shortcut merge moved before the gate of checkpoint 580
  -> RouteGraph "connector %d leads into another stage") and `--inject=impossible_row` (S01 row 1
  `BBBBB` -> checker "I1 ... unsolvable") -> exit 1 naming the defect; run it in the background;
  evidence traversal_guards.jsonl + traversal_guards_injected.jsonl); (4) I3 perfect windows test;
  (5) docs: TRACK_SEGMENT_GUIDE validation section, ARCH 4.x (TraversalChecker/Probe/Rules) +
  KNOWN_SIMULATION_SCRIPTS (tests/architecture/test_layer_rules.gd) + IMPLEMENTED
  (test_interface_document.gd), TESTING_GUIDE, KNOWN_ISSUES, DEVELOPMENT_STATUS row, TD entry.

## SESSION 6 (older lines of this session)
- Start: import exit 0 (no whole run yet this session; last whole run = session 5 end, 59232 ms).
- DONE (filtered, passing): tests/movement/test_recovery.gd head-on test and ten-quiet test run their
  cases side by side (cases/proxies built on the main thread, `head_on_crash(fx, case, proxies,
  result)` / `watch_side_by_side(runs)` in jobs, every check after, same checks): suite 2368 -> 1941 ms
  (`--filter=movement/test_recovery` exit 0, 14/14); head-on test 807 -> 510 ms. In COMMANDS.md 6.2.
- WRITTEN (now run and passing): tests/track_generation/gate_judge.gd (judge of C1-C5, C7 + C6 observer; knows
  only course data; own knots/entry stages/anchor rule; `start(state)`, `observe(tick, before, after,
  events)`, `violations`, `violation_count`, `counts` keys "gate r k", "change c", falls, hits,
  grind_gates, grind_ticks, finishes, merge_ties, rankings; ranking check pairwise with tolerance).
- WRITTEN, NEVER COMPILED: tests/track_generation/gate_windows.gd: `Placement` (kind, name, route, s,
  lane, stage, rail index, trigger_s/bits/once plan or random_seed, ticks; outcomes events{type:n},
  grind_tags, flow_granted, draft_starts, max_s{route:s}, finished, checkpoints_at_end; `saw(type)`),
  `placements_of(course, judge, params, entries{rail_id: [from_s, trigger_s]}, random_count, seed)`
  (kinds gate, later_gate, other_gate, connector, outside_fork, merge_tie (2 racers), hit (1 per route),
  fall (per gap), rail_gate, rail_exit, hop, rail_entry, transfer, random), `clear_lane(...)`,
  `run(simulation, judge, placements) -> refused texts` (batches of 4 sorted by ticks, pristine
  snapshot, judge.start/observe per tick), `flow_bound(course, max_s, draft_starts, draft_cap,
  speed_cap)` (40 x groups reached + cap x drafts). LEAD_M 1.55, AFTER_M 1.0, RANDOM_SECONDS 1.0.
- EXACT NEXT ACTION: (1) `tools/dev/import`, fix parse errors of gate_judge.gd/gate_windows.gd;
  (2) move `rules()` of tests/track_generation/test_traversal_rules.gd into traversal_kit.gd as static
  `ruled()` (same code; rules suite calls `Traversal.ruled()`); entries for windows = facts with rule
  "I5", kind "entry": rail id from name "the entry of rail %d", [from_s, trigger_s];
  (3) write tests/track_generation/test_checkpoint_guards.gd: per config (36; Traversal.course_names x
  Kit.RATES x Traversal.SPEEDS) race = Traversal.replay_race(course, rate, speed) built on the main thread,
  judge = Judge.new(course, simulation.get_params()); in a side-by-side job: placements_of + run; after:
  judge.problems == [], violation_count == 0, every gate (r,k) counted "gate r k", every connector
  "change c", hit/fall/rail_entry(GRIND_STARTED)/transfer(TRANSFER_STARTED)/hop(grind_tags hop)/
  rail_exit(grind_tags completed) placements saw their event, grind_gates>0 where a gate lies under a
  rail, merge_ties >= merges+drops, random: flow_granted <= flow_bound, no finish w/o checkpoints;
  C5 data: branch with P(0) < finish < P(len) has the finish stage gate. Measure; then whole run.
  (4) tool traversal_guards.gd (--out, --inject=gate_skip_connector|impossible_row, full C6 whole races
  4 random racers from the grid, 1,000/speed/rate on course + some per template; replay course paths);
  (5) I3 windows test; (6) docs + COMMANDS.md sections 6.x (record test_recovery 2368->1941 ms).

## SESSION 5 (older)
- Start: import exit 0; whole run exit 0 `suites=142 tests=1030 failed=0 run_msec=58695` (room 1.3 s).
- DONE: tests/track_generation/test_traversal_fixtures.gd (6 tests, ALL PASS filtered): I1 unsolvable
  row (S01 row 1 `BBBBB`), I2 rows 3.2 m apart, GRID start (row `.L...` at 5 m, 4 grid paths) and
  SLIDING start (second `.O.O.` 9.0 m room at 12 m/s, both rates), I3 zero-tick transfer window
  (0.005 s), I5 rail at 2.5 m, I5 rail B ends 0.5 m after the window, I6/RaceCourse anchor beyond the
  finish (F02), I4 short preview (course + U06), neighbour lane count mismatch, C2 shortcut merge before
  checkpoint 580. Cost: ~0.57 s for the grid/slide test cold (the slide fixture); whole suite not yet timed
  warm. Courses copied with `duplicate_deep(Resource.DEEP_DUPLICATE_ALL)`.
- DONE: tests/race/test_race_determinism.gd runs of both rates side by side (`prepare_race` main thread,
  `step_race` in a job; `run_race` = both, for the long test); 5/5 pass, pins unchanged (COMMANDS 5.3).
- END OF SESSION 5 STATE: tree GREEN, `suites=143 tests=1036 failed=0 run_msec=59232` (COMMANDS 5.4);
  fixtures suite 850 ms (slide fixture now 60 Hz / 12 m/s only; GRID at 4 configs; every I7/C2 fixture
  at 4 configs), determinism 1366 ms. ROOM ONLY ~0.77 s.
- EXACT NEXT ACTION (session 6): (1) FREE TIME FIRST (need ~2 s for C suites + I3 windows):
  tests/movement/test_recovery.gd `test_ten_quiet_seconds_after_every_hazard_and_recovery` (build fx/
  proxies/presses on the main thread, `watch` side by side, checks after; never drop a check), then
  test_race_simulation / test_race_progress by rate side by side if needed; (2) write tests/track_generation/gate_judge.gd (design below) +
  test_checkpoint_guards.gd (C1-C5, C7 placed windows, 36 configs side by side, races built on the
  main thread) + small default-run C6 (random windows); needs RacerState fields: stage_index, finished,
  checkpoints_passed, mapped_progress, motion.route_id/s, grind, flow (ledger: `flow.has_key(key)`;
  look for a key list in scripts/flow/flow_component.gd); Kit.expected_ranking(state, course) at
  tests/race/race_kit.gd:177; (3) tool tests/track_generation/traversal_guards.gd; (4) I3 perfect
  windows test; (5) docs/ARCH/KNOWN_SIMULATION_SCRIPTS/IMPLEMENTED; guide section 4 F01 `29 m .B` ->
  31 m, rule 10 text.
- C JUDGE DESIGN (decided, being written as tests/track_generation/gate_judge.gd): knows only course
  data (route 0 checkpoints+finish; branch gate_stages/gate_s; connectors; anchors; its OWN progress
  knots per branch: (0, P(parent, fork.from_s)), (gate_s[i], course gate), (length, P(to_route,
  exit.to_s))); per tick per racer: observer stage by crossing the gate of its stage on its route
  (route-change ticks: old route s_before..from_s, new route to_s..s_after); C1/C5 stage+finished ==
  observer; C2 route change only through a connector of the data, stage of position unchanged; C3 ledger
  keys only grow, gates while GRINDING counted (R03 gate 1 under rail 802); C4 FELL -> placed on an
  anchor of the data (route, s) usable for the stage, at/behind progress, not beyond the gate, stage/
  checkpoints/keys unchanged; C7 reference progress == sim mapped_progress, monotonic, across a route
  change gained == slope_old*(from_s - s_before) + slope_new*(s_after - to_s); ranking ==
  Kit.expected_ranking(state, course). Placed windows (4 scenarios per window, Kit.write_state from a
  pristine post-countdown snapshot): every gate of every route, every connector, rail entry/transfer/
  exit, a hit per route, a fall per gap, finish with all checkpoints and with one missing, two racers
  into a merge in one tick. Full C6 in the tool: whole races from the grid, random presses
  (guard_fuzz_kit.random_press + Shift hold), 1,000 per speed per rate; FLOW bound = 40 x distinct
  reward groups reached + draft_encounter_cap_flow (12) x draft encounters (rivals present).

## END OF SESSION 4 (older)
- Tree is GREEN: `tools/dev/run_tests` exit 0 `suites=142 tests=1030 failed=0 run_msec=58561`; hygiene 7/7
  (COMMANDS.md 4.7). Room left in the default run: ~1.4 s. The remaining suites need more: free time next
  with side by side in tests/race/test_race_determinism.gd (1.76 s), tests/movement/test_recovery.gd (2.3 s),
  tests/race/test_race_simulation.gd (2.2 s), tests/race/test_race_progress.gd (2.1 s) (never drop a proof
  or a pin: compare hashes/tallies before/after), or cut the checker cost (course 120 Hz is the critical job).
- Done this session: reachability suite (I1/I2/replay), rules suite (I3 widths, I4, I5, I6 placement,
  launch lanes), TraversalRules, no_tunnelling side by side, safe-option pilot runs retired.
- STILL OPEN (in this order): (1) I3 perfect windows test (PerfectKit `_check_pair` pattern + window opens
  at s >= checker.free_from(0, open_s)) and I3 semantics of trick/landing/transfer/transition windows
  (inside succeeds, outside no bonus, late collides) where not yet covered; (2) test_traversal_fixtures.gd
  (I7 list + C2 + exercise GRID and SLIDING starts; see the 66 % block for reasons); (3) C1-C5, C7 by placed
  windows + small C6 (observer from gate data only); (4) tool tests/track_generation/traversal_guards.gd
  (--out JSONL + summary verdict, --inject=gate_skip_connector|impossible_row -> exit 1, full C6 >= 2,000
  per rate, replay of every course path); evidence traversal_guards.jsonl + traversal_guards_injected.jsonl;
  (5) docs: guide section on validation rules (+ rule 18 text), ARCH 4.x for TraversalChecker/Probe/Rules
  + KNOWN_SIMULATION_SCRIPTS (tests/architecture/test_layer_rules.gd) + IMPLEMENTED
  (test_interface_document.gd), TESTING_GUIDE, KNOWN_ISSUES, DEVELOPMENT_STATUS row, TD entry.

## SESSION 4 LATEST (older; superseded by the block above)
- DONE and PASSING filtered: test_traversal_reachability.gd (5), test_traversal_rules.gd (4: rules per
  config, course facts, I4 previews course+alone, launch lanes); traversal_rules.gd compiled (rail-entry
  rule fixed: racer starts a jump + 1 m before the entry volume, falling crossing first; COMMANDS.md 4.4);
  pilot runs of test_segment_safe_options retired (rule-10 test kept; COMMANDS.md 4.5).
- Whole run: `suites=142 tests=1030 failed=1 run_msec=58098`; the 1 failure = two 101-column lines, BOTH
  FIXED after the run (traversal_rules.gd:252, test_traversal_reachability.gd:108 renamed test
  `..._or_contradictory_actions`). Not rerun yet.
- EXACT NEXT ACTION: (1) `tools/dev/run_tests -- --filter=hygiene` (expect 7/7); (2) I3 perfect windows test
  in test_traversal_rules.gd (PerfectKit pattern, see 66 % block); (3) fixtures suite
  test_traversal_fixtures.gd (I7: unsolvable row "BBBBB"-like via checker I1; I2 rows too close; zero-tick
  window: transfer window_seconds 0.01 at 60 Hz -> "I3: the window of transfer %d is zero ticks wide";
  rail entry out of jump reach: rail height ~2.5 m -> "I5: the entry of rail ... out of the reach"; transfer
  needing faster lane change: rail B end just after the window -> "I5: transfer %d needs a lane change
  faster"; anchor beyond a gate -> RaceCourse "an anchor beyond a gate" / I6; preview too short ->
  "the preview is too short"; neighbour mismatch -> TrackAssembler "lane count mismatch"; C2 connector ->
  RouteGraph "connector %d leads into another stage"; + GRID and SLIDING start kinds exercised);
  (4) C suites (placed windows), small C6; (5) tool traversal_guards.gd; (6) docs + ARCH 4.x +
  KNOWN_SIMULATION_SCRIPTS/IMPLEMENTED for TraversalChecker/Probe/Rules.

## SESSION 4 AT 66 % CONTEXT (older)
- Files changed this session (all NOT yet in a whole run): tests/track_generation/test_traversal_reachability.gd
  (new, 5 tests; passed filtered except the start-kind expectation, since fixed, not rerun);
  tests/track_generation/traversal_kit.gd (checkers built in jobs; replay sorted by length);
  tests/movement/test_no_tunnelling.gd (side by side, passes, tallies identical);
  scripts/track_generation/traversal_probe.gd (+ public `rail_racer(index, s)`);
  scripts/track_generation/traversal_checker.gd (`_rail_racer` removed -> `_probe.rail_racer`; + public
  `free_from(route, contact)`); scripts/track_generation/traversal_rules.gd (NEW `TraversalRules`, written,
  NEVER compiled or run: check(checker) -> problems/facts: I3 seconds windows (>0), metre windows (rail entry,
  transfer stretch via `stretch_ticks`), I5 rail entries (`_snaps`, ideal trigger first via `_rise_ticks`),
  transfers (`_transfer_outcome`: first/last tick inside -> "transferred", one before/after -> "missed"),
  exits, clearances, technical connectors, I6 gaps served + anchors usable in their stage).
- EXACT NEXT ACTION: (1) `tools/dev/import` (fix parse errors in traversal_rules.gd); (2) write
  tests/track_generation/test_traversal_rules.gd: per config (36) `TraversalRules.new(course, Kit.load_movement(
  speed), Kit.load_simulation(rate)).check(Traversal.checked()[key])` -> problems == []; facts: rails reached,
  transfer outcomes [transferred, transferred, missed, missed]; I4 `assembly.preview_problems(18.0, 0.16)` ==
  [] for the course and every template alone; I3 perfect windows like tests/flow/test_perfect_windows.gd
  `_check_pair` (validator built on main thread; PerfectKit.sweep; window opens at s >= checker.free_from(0,
  open_s)); drop-deck lanes: each lane of every launch ramp takes off with no press (LAUNCHED) and lands
  without harm (probe), trick window (LaunchJudge trick_offset_ticks + trick_ticks) ends before the contact;
  (3) run it filtered; (4) whole run; record COMMANDS.md 4.4+; (5) then retire the pilot runs of
  test_segment_safe_options (keep rule-10 test); fixtures suite; C suites; tool; docs.

## SESSION 4 (older part; superseded where the block above differs)
- Start: import exit 0; whole run `suites=140 tests=1025 failed=0 run_msec=58986` (COMMANDS.md 4.1).
- DONE: tests/track_generation/test_traversal_reachability.gd (5 tests: I1 per config (problems 0, rows,
  paths == classes), start kinds (GRID/SLIDING occur nowhere on the data -> fixtures must exercise them),
  I2 bounds by the real integrator (lateral == bound exactly), baseline-only presses, replay of every course
  path (4 configs side by side) -> ALL PASS except the start-kind expectation, fixed). Kit: checkers now
  built inside the side-by-side jobs; replay sorts paths by length. Suite ~2.4 s filtered.
- DONE: test_no_tunnelling side by side (draws per rate on a worker, 12 parts per rate, formula test rates
  side by side): tallies identical (COMMANDS.md 4.3), suite 4192 -> 2274 ms.
- NEXT: rerun reachability suite filtered (after the start-kind fix), then retire pilot runs of
  test_segment_safe_options (guide rule 18 allows it; KEEP the rule-10 test; move its drop-deck-lanes
  check (every deck lane takes off with no press and lands without harm) into the rules suite FIRST),
  then whole run; then rules suite (I3-I6), fixtures, C suites, small C6, tool, docs.
- DESIGN DECIDED (session 4) for `TraversalRules` (scripts/track_generation/traversal_rules.gd, layer S,
  named reasons for I7): I3 widths (seconds windows: data > 0 and seconds_to_ticks >= 1 (already by
  SimulationConfig.seconds_to_ticks = max(1, round)); metre windows: transfer window_length(from cap) /
  (cap x dt) floored (+1e-9) >= max(1, round(window_seconds x rate)), rail entry 2 x entry_s_tolerance /
  (speed cap x dt) >= 1 -> "I3: ... zero ticks"); I5 rail entry reach (probe: free racer in the rail lane
  at base speed, JUMP at candidate ticks -> GRIND_STARTED without harm, else "I5: the entry of rail %d is out
  of the reach of a baseline jump"); I5 transfers (probe on rail A, lane press toward B at the first and
  last tick inside the window -> GRIND_TRANSFERRED before B's end, no harm; one tick before/after ->
  TRANSFER_MISSED; else "I5: transfer %d needs a lane change faster than 0.16 s"); I5 exits (no-press rail
  end probe lands without a hit; FELL allowed (I6 anchors)); I5 technical connector: from route continues
  past from_s to a non-technical merge or the finish; I6 placement: every row/gap of route r in stage k has
  an anchor of r at or behind it usable in stage k (RouteGraph.anchor_usable). Perfect windows (I3) in the
  suite with PerfectKit like tests/flow/test_perfect_windows.gd `_check_pair` (validator last safe ==
  formula; window opens after the approach AND at/after the checker's free start of its row (add public
  `TraversalChecker.free_from(route, contact)`); sweeps first/last clear, one late hits) on course + alone.
  I4 = CourseAssembly.preview_problems(18, 0.16) on the course and every template alone.
- C SUITES PLAN: generic per-tick judge (like tests/race/route_tour.gd but gates/connectors from course data:
  route 0 checkpoints+finish, branch gate_stages/gate_s) over PLACED WINDOWS (Kit.write_state before every
  gate, connector, rail entry/transfer/exit, one blocker hit and one gap fall per route), 4 racers per race,
  one RaceSimulation per config reused via restore; small C6 = random presses (E, Shift, JUMP_CONTEXT incl.)
  in such windows; full C6 (>= 2,000 per rate, whole races) in the tool. Full races in the default run are
  too slow (~0.3-0.6 s per course race at 120 Hz).

## END OF SESSION 3 (older; superseded where SESSION 4 differs)
- Files of this task on disk: scripts/track_generation/traversal_checker.gd (v3, final cuts),
  traversal_probe.gd (+ `overlaps`), tests/track_generation/traversal_cost.gd (tool, 36 runs + side by side),
  tests/track_generation/traversal_kit.gd (NEW, written, compiles, NOT YET USED/RUN: `course_names`,
  `course_of`, `config_key`, `checked()` (36 checkers checked side by side, static cache), `replay_race(course,
  rate, speed)`, `replay_failures(simulation, paths)` (4 paths per batch from a pristine post-countdown
  snapshot; grind rail + entry_tick = tick - path.tick; HIT/FELL during its presses or end motion bytes !=
  path.end -> failure), `describe(path)`). F01 fix + re-pin from session 2 still in place. Harness files
  (data_hold.gd, run_all.gd, test_data_hold.gd) are back to their original content.
- Checks at the end: import exit 0; hygiene 7/7; architecture 33/33 (COMMANDS.md 3.6). No suite of this task
  exists yet; the default run has the same suites as before (last whole run 59284 ms with the now-reverted
  hold; baseline 59103 ms).
- EXACT NEXT ACTION (session 4): write tests/track_generation/test_traversal_reachability.gd using the kit:
  (a) I1 every config problems == [] and rows_checked == 26 (course) / S01 2, U05 3, U06 2, R02 5, R03 4,
  R04 1, F01 7, F02 2, paths.size() == classes_checked; (b) I2 bounds = (1+queue) x lane_change, air +
  jump buffer, slide + slide buffer; (c) replay every course path (4 configs; run the 4 replays side by side
  with Kit.run_side_by_side, one race per config, results judged after) -> no failure. Run it filtered, time
  it, then the whole run. Then free time: test_no_tunnelling (pre-draw cases, chunks side by side, equal
  tally) and retire the pilot runs of test_segment_safe_options.gd (keep the rule-10 test; guide rule 18).
  Then rules I3-I6 (TraversalRules), fixtures I7+C2, C suites by placed windows (4 racers per race at 4
  windows), small C6 (fuzz windows), the tool traversal_guards.gd (--out, --inject=gate_skip_connector|
  impossible_row, full 2,000/rate fuzz), docs (guide section with validation rules, ARCH 4.x + layer/interface
  lists for TraversalChecker/TraversalProbe, TD/KI/status), evidence jsonl files.

## SESSION 3 (older part of session 3; superseded where the block above differs)
- Baseline whole run at session-3 start (tree with the unrun checker v2, no new suite): `suites=140
  tests=1025 failed=1 run_msec=59103` (the failure: hygiene, 2 lines > 100 columns in
  traversal_checker.gd:152 / traversal_probe.gd:10 -> FIXED since). Slowest: hygiene 4249 (of it
  `test_every_script_loads_without_an_error` alone = 4428 ms filtered: it re-parses every script),
  no_tunnelling 4199, recorded_scripts 3149 (already side by side), recovery 2321, race_simulation 2219,
  race_progress 2090, race_determinism 1764; test_segment_safe_options 774.
- Checker REWRITTEN (scripts/track_generation/traversal_checker.gd): GRID line (`_grid_line`: where the grid
  racers reach base speed; treated as a ROW line; rows closer than it -> `_grid_starts`), clear-lane-first
  `_lane_order`, per-plan `_late_start` for FREE starts (whole lead only on failure), 1 phase for a no-press
  plan in a lane that no proxy of the row reaches (`row["clear"]`), `_run_free_from_anchor` (anchor racer that
  is free before the free starts begin is covered by them), protection overlap check (`TraversalProbe.overlaps`
  added), paths now carry `tick`. `lines()` and `slide_bound_ticks()` added.
- Cost tool (updated: also runs the 36 side by side, prints processors) after the rewrite: ALL 36 RUNS
  problems=0; sequential 3440 ms (course 276/194/731/476; F01 127/89/460/273); side by side 1643 ms,
  processors=12 (parallel efficiency only ~2x). Hot spot left: F01 shortcut row `G.` airborne starts at 120 Hz.
  NOT yet recorded in COMMANDS.md (do it: section 3).
- TIME PLAN (decided): free ~6 s: (1) hold every script of scripts/, scenes/, tests/ (hygiene's set, .gdignore
  skipped) in the run-wide hold of tests/harness/data_hold.gd so nothing is parsed twice (hygiene load test
  then hits the cache); extend tests/harness/test_data_hold.gd; (2) test_no_tunnelling: pre-draw the cases,
  step chunks side by side, tally must equal; (3) retire the pilot runs of test_segment_safe_options.gd (guide
  rule 18 says the checker replaces them; keep the rule-10 room test and add the drop-deck-lanes check to the
  new suite). Further checker cuts: dedupe identical vertical starts (rejump ticks equal jump ticks after the
  buffer), early exit for phases >= 1 once the racer is centred in a clear lane.
- UPDATE (later in session 3): (1) the script hold was TRIED AND REVERTED (saved nothing: the parse moved to
  the run start; COMMANDS.md 3.4); harness files are as before. Checker v3 final cuts (dedupe of vertical
  starts by their vertical fields; early exit beyond phase 0 in a clear lane centre): all 36 runs problems=0,
  sequential 2251 ms, side by side 825 ms (COMMANDS.md 3.5). Course paths per config 181/183/229/231 (824).
  NEW EXACT NEXT ACTION: write tests/track_generation/traversal_kit.gd (builds the 36 checkers on the main
  thread, runs check() side by side once per run in a static cache; replay of the course paths in
  RaceSimulation, 4 racers per race, restore with grind ticks rebased, end motion bytes compared) and
  tests/track_generation/test_traversal_reachability.gd (I1/I2 per config + replay). Remaining free-time plan:
  (2) test_no_tunnelling side by side, (3) retire safe-option pilot runs. Then rules/fixtures/C suites/tool.
- (old) Checked for (1): static state of held scripts is safe: tests/harness/fixtures/fixture_async.gd's counter is
  reset by test_runner.gd itself; test_bench_stress_corridor.gd / test_corridor_tiers.gd free their shared
  corridor after their last user. COMMANDS.md sections 3.1-3.3 written (cost tool before/after, baseline run).
- EXACT NEXT ACTION: (1) in tests/harness/data_hold.gd add `SCRIPT_ROOTS` + static `find_scripts()` (every .gd
  below res://scripts, res://scenes, res://tests, folders with .gdignore skipped, sorted; mirror
  tests/hygiene/test_scripts.gd find_scripts); in tests/run_all.gd `runner.hold_paths = DataHold.find_files()`
  + `DataHold.find_scripts()` (hold() already loads any path; fingerprint() returns 0 for scripts); add a test
  to tests/harness/test_data_hold.gd (scripts found, ignored folder skipped); run `tools/dev/run_tests` (whole),
  record run_msec and TESTS_HELD in COMMANDS.md 3.4. Then (2)/(3), then suites as in the old plan
  (reachability + replay, rules, fixtures, C suites, small C6 by fuzz windows around gates/connectors, the
  tool), docs, ARCH 4.x + KNOWN_SIMULATION_SCRIPTS/IMPLEMENTED for TraversalChecker/TraversalProbe.

## Goal
First reachability checker in scripts/track_generation + default-run suites C1..C7 and I1..I7 (plan
docs/plans/PHASE_03.md 4.2 / 4.3, never changed) on the Phase 03 course and each of the eight templates alone,
at 60/120 ticks/s and 12/18 m/s; negative fixtures of I7 and C2; seeded fuzz C6 (>= 2,000 sequences per rate
in the tool); tool tests/track_generation/traversal_guards.gd -- --out=<file> [--inject=...] (JSONL + summary
verdict; inject a gate-skipping connector and an impossible row -> exit 1 naming the defect); replay of every
checker safe path in RaceSimulation; docs/TRACK_SEGMENT_GUIDE.md validation rules; run_msec < 60 s.
Evidence folder: development/autonomy/evidence/03-traversal-validation/ (COMMANDS.md, traversal_guards.jsonl,
traversal_guards_injected.jsonl).

## STATE AT THE 66 % CHECKPOINT OF SESSION 1 (the truth)
- **No file written yet except this handover.** Session 1 was spent reading and designing. Nothing run yet
  (not even tools/dev/import). Bash allows ONLY the tools/dev wrappers (wc/ls are denied): use Read/Grep/Glob.
- Last whole default run (previous task 03-segment-templates-fix1-1): `suites=140 tests=1025 failed=0`,
  `run_msec` 58752..59448 (rule 60000). **Room is only ~1 s**: new suites must be cheap AND time must be freed.

## Facts gathered (do not re-read)
- Tunables (resources/movement/movement_config.tres): base 12, cap 18, lane 2.2 m, lane change 0.16 s
  (10 ticks @60, 19 @120), queue cap 1, jump apex 1.5 m, air 0.6 s (36/72 ticks), slide 0.7 s (42/84),
  jump/slide buffer 0.1 s (6/12; buffer set to ticks+1), coyote 0.08 s (5/10), recoveries minor 0.35 major 1.2
  fall 1.5, protection 0.75, racer 0.6 x 0.6 x 1.8 (slide 0.7), ease 4/s, min accel 3 m/s^2, minor hit x0.5.
- MovementIntegrator.step_on_course(state, input, mult, tick, hazards, anchors, report, ground, grind) is the
  real movement+collision code (phases A..F in scripts/movement/movement_integrator.gd). Lane presses work in
  every mode except RECOVERING (and on rails only at a transfer); jump out of a slide == grounded jump; JUMP and
  JUMP_CONTEXT are one jump request in the movement; J+S in one tick = jump + buffered slide. Forward speed does
  not depend on lane/mode -> all hit-free baseline racers share one pace (s(t), v(t)) per path; rails cap 18
  (no effect); the only pace changes for baseline: the launch landing penalty x0.85 (LaunchJudge, FLOW layer,
  NOT in the integrator: lanes 1..3 of the R04 drop deck land on the eligible surface without a press) and
  route lengths (route 1 is 2.31 m shorter than the main stretch it replaces; shortcut 64 vs 76 m).
- Inputs (scripts/core/input_frame.gd): LANE_LEFT 1, LANE_RIGHT 2, JUMP 4, JUMP_CONTEXT 8, SLIDE 16,
  POWERSTEP 32 (Shift, held), BOOST 64 (E), ACTIVE_CARD 128. Baseline = {LEFT, RIGHT, JUMP, SLIDE} only.
- RaceSimulation (scripts/race/race_simulation.gd): setup(RaceSetup), step(inputs), copy_state_to,
  copy_racer_to(slot, RacerState), restore(bytes), snapshot; `_stage_anchors` per stage via
  RouteGraph.anchor_usable. Kit (tests/race/race_kit.gd): make_setup(rate, slots, base_speed), make_race,
  read_state/write_state (restore), skip_countdown, run_side_by_side(job, count) on WorkerThreadPool
  (~1.9x on this machine). Layer S (scripts/track_generation) may name only RefCounted/Resource/
  RandomNumberGenerator engine classes: NO WorkerThreadPool there (threads only in tests).
- tests/track_generation/segment_kit.gd: registry(), layout(), course() (CourseAssembly of the course, cached),
  alone(id), registry_with, copy_with_track, view_of, setup_on(course, rate) (4 slots), safe_option_failures.
  Course facts: main 700 m, finish 680, checkpoints 138/365/580; route 1 elevated 261.69 m (fork 190 main,
  merge 454), gate of route 1 at 173.85; route 2 shortcut 64 m (fork 544, merge 620), gate 24; 26 rows, 48
  proxies, 20 anchors (13/5/2), rails 4801 (58.85..108.85 r1), 5801 (140.85..180.85), 5802 (158.85..208.85),
  transfer 5851 at 164.85; technical fork transition 3871; drop deck 478..494, landing to 508; "M" 469.5..470.5
  lane 2. Rows per template in docs/TRACK_SEGMENT_GUIDE.md section 4. Closest rows: shortcut 20 `B.`, 29 `.B`,
  42 `G.` (9 m / 13 m); all others >= 18 m apart.
- Existing named reasons usable for I7/C2 fixtures: BranchPreview "the preview is too short" (I4);
  TrackAssembler.neighbour_problems "lane count mismatch"/"lane index mismatch"/"height mismatch"/"route
  mismatch"/"neighbour not allowed"; RouteGraph "connector %d leads into another stage" and "a gate missing on
  an active route"; RaceCourse "an anchor beyond a gate" (branch anchor at/beyond finish).
- tests/race/route_tour.gd = existing tick-by-tick judge with an independent stage observer (`_observe`), C2/C4/
  C7 checks, on the fixture course of tests/race/route_kit.gd; reuse its pattern for C6 (observer knows only
  gate positions: route 0 checkpoints+finish, branch gate_s per stage).
- Phase 02 E4: "on the whole course every run's total stays at or below the bound computed from its distinct
  opportunities" (find the existing bound helper in tests/flow before writing one: grep "bound" in tests/flow).

## Design decided (session 1)
Checker `TraversalChecker` (+ small helpers) in scripts/track_generation, using MovementIntegrator +
HazardField + RouteNetwork + RailField + GroundProfile of the course (the real code) with an explicit
documented model of the landing penalty, verified by the RaceSimulation replay.
1. Rows = proxies grouped by (route, row index); per route path the predecessor of each row (previous row on
   the path, the start grid, or a connector entry). "Line" L_P = first position where the body (half length
   0.3) is past the reach of row P; danger start D_R = where the swept front can first touch row R.
2. Commitment bounds: lateral C_lat = (1 + queue cap) x lane_change_ticks; vertical C_vert = jump_air_ticks +
   jump_buffer_ticks (a buffered re-jump); slides are dominated by a free state (jump out of a slide equals a
   grounded jump; the low volume lies inside the standing volume): document this argument and test it.
3. Case A (gap D_R - L_P >= bound x v x dt): every reachable state reaches "free in lane j" at L_P + bound
   without a hit, so check free(j) for every lane j of the route there (5/3/2 classes).
   Case B: add the forced states (airborne phases from jumps started at or before L_P that survive P, buffered
   re-jumps; mid-lane-change states if the lateral bound is exceeded). Skip vertical enumeration when every
   cell of R is free or a solid proxy from the ground taller than any reachable height (B, M).
   First row of a route from the start: the start-grid states (lanes of `start_lanes`, at rest).
4. Continuation search per class: small maneuver library (target lane x {none, jump at x, slide at x}),
   position-triggered, verified by stepping the integrator to the line after R; a plan counts only if it clears
   at PHASES = 3 sub-tick offsets of the start position (0, 1/3, 2/3 of one tick of travel) = the
   "conservative timing buffer" (03). Report the safe path (start state bytes, presses, end state).
5. I2 feasibility, I3 windows (rounded to ticks, >= 1 tick, opens in the reachable set, closes no later than
   the last safe initiation), I4 (BranchPreview rule, existing), I5 rails/connectors (entry reachable by a
   baseline jump from the reachable set, transfer reachable in its window, exits to a surface or a validated
   fall recovery, baseline alternative of every technical connector), I6 anchors (behind the progress served,
   never beyond the next gate, protected placement not hit again, continuation before the next row).
6. Default-run cost plan: the checker of all 9 courses x 4 configs <= ~1 s (memo of identical local row checks
   allowed if documented), the C checks by placed short runs (racer written by Kit.write_state before each gate,
   connector, gap and blocker) instead of full races, C6 default run small (full >= 2,000/rate in the tool),
   replay of safe paths batched 4 racers per RaceSimulation. Free time elsewhere in tests/**: candidates
   tests/movement/test_no_tunnelling.gd (4.25 s) and tests/race/test_race_determinism.gd /
   tests/flow/test_skilled_vs_safe.gd side by side with Kit.run_side_by_side (never drop a proof or a pin).
7. Tool tests/track_generation/traversal_guards.gd (extends SceneTree): `-- --out=<file>` JSONL lines per
   check + `{"summary": ..., "verdict": "pass"}`; `--inject=gate_skip_connector|impossible_row` -> exit 1 and
   the named defect; `--long`/full fuzz 2,000 per rate there; replays every course safe path in RaceSimulation.

## STATE AT THE END OF SESSION 1 (newer than everything above; THE TRUTH)
- WRITTEN: scripts/track_generation/traversal_checker.gd (`TraversalChecker`: rows from proxies, `_room_to`
  through connectors, Case A free starts / grid starts / Case B airborne starts, `_solve` with candidates
  target lane x {none, jump around the apex, slide 1..8 ticks before}, `_prove` at PHASES offsets with the
  real integrator, `paths`, `problems` "I1: route r row i at x m has no safe continuation ... from ...").
  tests/track_generation/traversal_cost.gd (measuring tool). Evidence COMMANDS.md section 1 (import exit 0;
  cost tool output). `tools/dev/import` ran clean after the checker (no .uid yet for traversal_cost.gd: run
  import again).
- MEASURED: 36 runs (course + 8 alone x 2 rates x 2 speeds) = 3628 ms; course 274/246/550/523 ms; ~10 us per
  integrator step; ~225 steps per class. ONE FINDING: F01 shortcut rows 20 `B.` / 29 `.B` (9 m) fail at 18 m/s
  at both rates from "lane 1 free at 27.10 m" (lateral bound = change + queued return after the line). Real
  under I1 (queued shifts are part of the baseline movement): FIX THE TEMPLATE.
- NOT yet done: everything else of the list below (no suite, no tool, no doc, no fixture).
- LAST COMMANDS OF SESSION 1 (after the last code edit): `tools/dev/run_tests -- --filter=architecture` exit 0
  `suites=3 tests=33 failed=0`; `-- --filter=hygiene` exit 0 `tests=7 failed=0` (COMMANDS.md 1.3). The
  architecture suite passes although `TraversalChecker` is not yet in `KNOWN_SIMULATION_SCRIPTS`
  (tests/architecture/test_layer_rules.gd) nor in `IMPLEMENTED` (test_interface_document.gd) + ARCH 4.x:
  add both when its public interface is final. Returned `partial` on the supervisor's wrap-up at 76 %.

## SESSION 2 PROGRESS (newest first; THE TRUTH)
- Baseline whole run at session-2 start (before any session-2 edit except F01): `suites=140 tests=1025
  failed=0 run_msec=59296`. Slowest: no_tunnelling 4335, hygiene 4143, recorded_scripts 3300.
- F01 FIXED: tests/track_generation/segment_table.gd shortcut rows [20, 31, 42] (was 29); data files rewritten
  by `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` (exit 0, failures=0, new
  fingerprint 30639968b1b5ace7, old 619fb0472b439a79; re-pinned in test_course_assembly.gd COURSE_FINGERPRINT).
  Cost tool after the fix: problems=0 in all 36 runs, total 3990 ms.
- DECIDED: the checker must step exactly like RaceSimulation: integrator WITH course.build_rail_field() and a
  GrindState per probe when the course has rails or technical connectors (else probes diverge near R02/R03
  rails); events that leave a racer non-free besides rows (rail ends, launch lips + landing penalty, drops)
  get settle lines computed by stepping the real code.

- DESIGN v2 of the checker (decided session 2, being written now):
  * new `TraversalProbe` (scripts/track_generation/traversal_probe.gd): params, hazards, network, rails
    (course.build_rail_field()), ground ramps, grind state when course has rails or a technical connector;
    `step` = MovementIntegrator.step_on_course + the LaunchJudge landing-penalty model (LANDED after
    LAUNCHED on `LaunchOpportunity.lands_on(route, s, nearest lane)`, not on a rail, no landing press:
    forward_speed *= FlowConfig.landing_penalty_speed_factor).
  * lines before a row = row lines + events (rail ends, launch lips, drop points). Case A (room >= bound):
    free starts at max(contact - lead, L + bound). Case B (room >= lateral bound only): + vertical states
    (one stepped jump/slide on open ground, snapshots per tick, lane-independent; kept re-jump/re-slide
    variants for jumps that land within the buffer after the line) for row lines; probe states (step the
    real code through the event in each lane, variants: no press / JUMP kept at the exit) for events on the
    same route. room < lateral bound: lateral states if the row holds only free/wall cells, else refuse
    with a named reason. GRIND starts for rails spanning start_s (probe that snaps on and rides);
    ANCHOR starts (after a fall recovery at each anchor, protection on) for the next row (I6).
  * plan semantics: lane presses towards target as the queue allows; the action (JUMP/SLIDE) pressed in
    every tick from the trigger until it starts (chains a slide, re-buffers a jump in the air).
  * I1 vs I2 naming: a row with no plan from the free starts with unlimited room = "I1 ... unsolvable";
    a row solvable alone but not from the reachable set after the line before = "I2 ...".
  * no-press plans run 1 phase (phase-invariant); lead 0.9..1.0 s; suites run the 36 checker runs side
    by side (Kit.run_side_by_side) to fit the default run.
  * Rules class `TraversalRules` (I3 windows, I4 via CourseAssembly.preview_problems at 18, I5 rails/
    transfers/exits/technical connectors, I6 anchors) with new named reasons for the I7 fixtures:
    zero-tick window, rail entry out of jump reach, transfer needing a lane change faster than 0.16 s.
  * C6 fuzz: independent observer from gate data only (route 0 checkpoints+finish, branch gate_stages/
    gate_s); route-change ticks cross no gate (course clearance rule); FLOW bound = 40 x distinct reward
    groups reached per route (+12 per draft encounter if rivals) (guard_fuzz_kit.gd E4 pattern).

- API FACTS gathered in session 2 (do not re-read):
  * RaceSimulation.setup: integrator = MovementIntegrator.new(params, graph.build_network() or null,
    course.build_rail_field()); passes `racer.grind if _grinds else null`; `_grinds` = course has a rail or
    a technical connector (GrindJudge.is_active); ground = LaunchJudge ground: NULL when the course has no
    launch (else GroundProfile with the launch ramps); multiplier = scale x FLOW (1.0 for baseline); anchors
    `_stage_anchors[stage_index]` (anchor.s <= gate of stage, branch via RouteGraph.anchor_usable).
  * restore: motion taken as is; grind must satisfy `_grind_belongs`: grinding == grind.is_grinding(), rail
    of the motion's route, entry_tick < tick and jump_tick < tick (rebase grind ticks before placing).
  * Landing penalty (LaunchJudge._land): on LANDED (or GRIND_STARTED) after LAUNCHED with the launch open,
    not harmed: if not on a rail and `opportunity.lands_on(route, s, params.nearest_lane(lateral))` and no
    landing press -> motion.forward_speed *= FlowConfig.landing_penalty_speed_factor (0.85).
  * Integrator: a lane press during a change is QUEUED (no reversal; queue cap 1); `_try_slide` only from
    GROUNDED (a SLIDE press while sliding stays buffered; (A) ends the slide, (C) starts the buffered one in
    the same tick: low volume continuous); jump from SLIDING = grounded jump; rail end above surface ->
    AIRBORNE with coyote ticks (a JUMP kept from the rail jumps at the exit); lane presses on a rail only
    start a transfer inside its window (else dropped, TRANSFER_MISSED); fall -> `_stop_at` anchor (last anchor
    of its route not ahead of ground_lost_s), RECOVERING fall_recovery_ticks, then GROUNDED + protection.
  * Shapes: B -0.5..0.5 x +-1.0, 0..3 m; L -0.2..0.2, 0..0.6; O -0.2..0.2, 1.0..3.0; G -2.5..2.5 x +-1.1.
  * RailField: entry(route, s, lateral, lane_to, start_h, h, vs, fs); transfer window at_s .. at_s +
    window_seconds x rail cap (0.3 s x 18); RailTransfer.problems "its window must lie on both rails";
    GrindRail fields entry_s(+-2.0), lateral tol 0.55, height tol 0.3, min speed 9, cap 18, clearance 1.8.
  * RouteConnector.technical, transition_window_seconds 0.3; CourseRoute.gate_stages/gate_s;
    CourseAssembly.previews + preview_problems(speed, lane_change_seconds); BranchPreview.problems named
    "the preview is too short". E4 helper tests/flow/guard_fuzz_kit.gd: random_press (1/2 ticks press),
    reached_of/bound_of (GROUP_CAP 40 per distinct group; route 0 only -> needs a per-route version).
  * Layer S may name only RefCounted, Resource, RandomNumberGenerator engine classes; new scripts must be
    added to KNOWN_SIMULATION_SCRIPTS (tests/architecture/test_layer_rules.gd) and IMPLEMENTED
    (test_interface_document.gd) with ARCH 4.x blocks.

## EXACT NEXT ACTION (session 3 starts here; replaces the lists below where they differ)
1. DONE (session 2): scripts/track_generation/traversal_probe.gd `TraversalProbe` (inner class `Racer`:
   motion, grind, launch, tick; `step(racer, bits)`, `free_racer`, `lane_bits`, `is_settled`, `travel`).
   `tools/dev/import` exit 0 (class registered); `run_tests -- --filter=architecture` exit 0 tests=33
   failed=0. Launch event probes: variants no press + JUMP in the last tick before the lip suffice (level
   deck: v^2 + 2gh is the same for every take-off tick, so the flight from the lip is longest for the
   latest take-off); a jump off the deck opens no launch (no penalty), the no-press launch gets it.
2. WRITTEN at the end of session 2, NOT YET RUN: scripts/track_generation/traversal_checker.gd v2 on the
   probe (lines ROW/RAIL_END/LAUNCH/DROP via `_collect_lines` + `_follow` probes; `_lines_before` returns
   the last line of EVERY path; starts FREE/AIRBORNE/SLIDING (`_pressed_states` snapshots of one jump/
   re-jump/slide/re-slide) /EVENT/GRIND/ANCHOR/GRID; plan action pressed every tick from the trigger until
   it starts; no-press free plans 1 phase; reasons I1 unsolvable / I2 sequence / I2 room < lateral bound /
   I6 anchor / I1 launch not free; `paths` entries: start (motion bytes), rail (rail id or -1), presses,
   end (motion bytes), end_s; `steps()` is now a FUNCTION (traversal_cost.gd updated). `tools/dev/import`
   exit 0 after it (class registered, no parse error). FIRST THING in session 3: run
   `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd`, fix runtime errors,
   expect problems=0 (if the R03 rail-A end -> deck row 62 gives an I1/I2 line, inspect: event starts are
   relocated into every lane), record output in COMMANDS.md section 3. Then (old text:) run
   `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd` (expect problems=0, record
   msec in COMMANDS.md section 2) and cut cost (target 36 runs <= ~2 s single-threaded).
3. Suites (tests/track_generation/): test_traversal_reachability.gd (I1 36 runs side by side + I2 +
   replay of every course path in RaceSimulation, 4 racers per race, byte-equal end motion), then rules,
   fixtures, C suites, small C6, the tool, time cuts (test_no_tunnelling: pre-draw cases, step chunks side
   by side; tally must equal), docs, ARCH/TD/KI/status. Baseline run_msec 59296 (room ~0.7 s).

## OLDER NEXT ACTION (session 2 plan; superseded by the block above)
1. Fix F01: in tests/track_generation/segment_table.gd move the shortcut row 29 `.B` to 31 m (check: gate 24,
   anchors 4/34 lane 0 clear by 1 m, gap 42 served by anchor 34 with no proxy between); run
   `tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` (prints the new fingerprint),
   then the cost tool again (expect problems=0), then re-pin tests/track_generation/test_course_assembly.gd
   (fingerprint) / test_phase03_course.gd / test_segment_safe_options.gd counts if they name the row, and the
   guide sections 4 (F01) and 9 (rule 10: the room needed by the checker = (1 + queue cap + lane changes
   needed) x 0.16 s x 18 m/s + body + one tick; the old 6.36 m is not enough).
2. Speed up the checker (target: all 36 runs <= ~0.8 s, or <= ~1.5 s run side by side in the suite):
   (a) generate the airborne starts from ONE stepped jump (snapshot per tick) instead of `_jumped` per class
   (F01 18 m/s 120 Hz has 33881 steps); (b) MAX_LEAD_SECONDS 1.2 -> ~0.9 if no new findings; (c) skip idle
   stretches of a free racer only if it stays sound (else not); (d) in the suites run the 36 checker runs side
   by side with Kit.run_side_by_side (tests may use WorkerThreadPool; layer S may not); (e) memo of identical
   local proofs between the course and the templates alone only with a documented exact key.
3. Then the list below (suites, tool, fixtures, docs, ARCH, TD-061, time cuts elsewhere, run_msec).

## OLDER NEXT ACTION (session 1 plan; steps 2+ still open)
1. `tools/dev/import` and `tools/dev/run_tests` once (baseline run_msec; record in COMMANDS.md section 1).
2. Grep tests/flow for the E4 FLOW bound helper and tests/race/test_route_validation.gd test names (fixtures
   already there for C2), then write scripts/track_generation/traversal_checker.gd (+ row/report helpers) by the
   design above, with a measuring tool first (cost per checker run per config).
3. Suites under tests/track_generation/: test_traversal_reachability.gd (I1, I2, I3), test_traversal_routes.gd
   (I4, I5, I6), test_traversal_fixtures.gd (I7 + C2 negatives), test_checkpoint_guards.gd (C1..C5, C7),
   test_checkpoint_fuzz.gd (C6 small); then the tool, the evidence, the guide, ARCH 4.x blocks for every new
   class (tests/architecture/test_interface_document.gd IMPLEMENTED + KNOWN_SIMULATION_SCRIPTS of
   test_layer_rules.gd), TD entry (next free TD-061, KI-078), DEVELOPMENT_STATUS row, KNOWN_ISSUES.
