# Handover 03-test-time-budget

Goal: default `tools/dev/run_tests` at most 50 s (run_msec <= 50000 in three consecutive runs) with every
proof kept (KI-066). Baseline from PLAN-03: 59745. Method of 02-test-time-budget (evidence
development/autonomy/evidence/02-test-time-budget/: SUITE_TIMES.md, test_times.gd tool).

## State after session 1 (2026-12-27)
- Tree: NO code change yet (runner.gd experiment reverted, `git diff --stat -- tests/harness/runner.gd` empty;
  hygiene experiment reverted). Only evidence files written.
- Evidence written: COMMANDS.md (sections 1.1-1.3: import exit 0; baseline run_tests exit 0
  run_msec=59649, 118 suites, 868 tests, held_back=16), test_times_before.txt (tool of 02, run_msec=59035,
  sum_of_tests_msec=54294), probes frame_probe.gd, load_probe.gd, tunnel_cost_probe.gd.
- COMMANDS.md still needs: section 2 "measurements and experiments" with these results:
  - frame_probe: `FRAME_PROBE frames=204 run_msec=59274` -> frames ~1.4 s, not a lever.
  - runner keeps suite scripts alive: run_msec=59963 (no gain) -> reverted.
  - hygiene keeps loaded scripts: hygiene suite 3398 vs 3397 ms unchanged -> reverted. A filtered run
    `--filter=tests/hygiene` takes run_msec=8090: loading all 118 suites costs ~4.7 s (fixed).
  - load_probe (fresh process): 338 scripts, first pass 7716 ms, second pass 0 ms (compile is once).
  - tunnel_cost_probe 120 Hz, 2000 cases, 12000 ticks (usec): setup 106058, free_step 105040,
    course_step 159899, volume 40382, own_box 43854, reference 101807, InputFrame.create x12000 18330.

## Done (session 1)
- Steps 1-4 DONE: test_no_tunnelling.gd (random_case_tally + _check_tally; volume written out),
  hazard_kit.gd (own_box, reference_entry + _overlap_at; _add_passing/_between removed),
  movement_fixture.gd (`_input` reused). tunnel_tallies.txt: tallies identical before/after;
  random cases 1724+2497 -> 1449+2004 ms. `tools/dev/run_tests -- --filter=tests/movement`: 19 suites,
  169 tests, failed=0, held_back=2 (pins unchanged).
- Step 5 DONE: test_race_determinism.gd: END_TICKS {60: 3794, 120: 7589} (passed on first try, so
  the values are the run's), LONG_TESTS = test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates;
  renamed test_two_runs_give_the_same_and_the_pinned_hashes_at_{60,120}_ticks_per_second ->
  test_one_run_gives_the_pinned_hashes_and_end_tick_at_{60,120}_ticks_per_second; runs_of -> run_of,
  windows_of, run_race(rate, planned_end). `--filter=tests/race/test_race_determinism --long`: 6 tests
  failed=0, included=1, suite 2951 ms. Header of test_recorded_scripts.gd updated (once per rate).
- Step 6 DONE: test_scripts.gd static `_all_scripts`/`_lines` (all_scripts(), _lines_of cached).
- Measured with evidence/.../quick_run.gd (compact default run, prints slowest 15 + summary):
  `QUICK_RUN run_msec=56399 held_back=17 TESTS_SUMMARY suites=118 tests=868 failed=0`. Slowest: recorded
  5459, no_tunnelling 4057, hygiene 2597, recovery 2467, race_progress 2073, race_simulation 2062,
  hazard_field 1893, determinism 1855, hazard_run 1606, safe_options 1558, camera_capture 1377,
  race_capture 1341, game_manager 1248, flow_speed 1194, bench_stress_corridor 1170.
- End of session 1: tools/dev/import exit 0; tools/dev/run_tests exit 0, run_msec=56828, 118 suites,
  868 tests, failed=0, held_back=17 (COMMANDS.md 3.5). COMMANDS.md sections 1-3 written (probes,
  experiments, changes 3.1-3.3, measurements 3.4-3.5). The run is still over 50000: ~7 s to go.
- NEXT SESSION: start with quick_run.gd to confirm ~56.4-56.8 s, then step 7. ~7 s more needed. Step 7 candidates (test-side hot loops): race_progress (read_state +
  expected_ranking per tick), test_race_simulation (four racers overlap 826 ms: per-tick byte compares),
  hazard_field reference search, course_safe_options (recording_pilot per tick), flow_speed random
  sequences, skill_guard_repeat. Use quick_run.gd to measure; record each in COMMANDS.md.

## Session 2 (2026-12-27) so far
- quick_run at start: `QUICK_RUN run_msec=55593 held_back=17 ... failed=0`.
- 7a DONE test_hazard_field.gd: boxes per (route, tick) cached in one flat PackedFloat64Array,
  ids/gap flags read once, footprint/overlap comparisons written out; `_searched_*` lost the unused
  `proxies` param. Filtered suite 1761 -> 1336 ms, 12 tests failed=0 (reference == field for every
  query before and after, so the new reference gives the old answers).
- 7b DONE race_kit.gd `expected_ranking` written out (typed key lists + insertion sort, same
  comparisons); test_race_progress.gd reuses one RaceState (`copy_state_to`) and `str(ranking)` once.
  Filtered 2053 -> 1884 ms, 12 tests failed=0.
- Probe setup_cost_probe.gd: `SETUP_COST rate=60 make_setup_usec=36 make_race_usec=3735 tick_usec=63`,
  `rate=120 ... make_race_usec=3607 tick_usec=56` (4 idle racers).
- test_times_session2.txt (02 tool): sum_of_tests_msec=50774 run_msec=55517, failed=1 = a 144-column
  line in test_hazard_field.gd:487 (FIXED after). Overhead outside tests ~4.7 s (suite loading).
- 7c DONE test_race_simulation.gd check_shared_race: 5 RaceStates reused via copy_state_to.
  Filtered 2062 -> 1971 ms, 13 tests failed=0, held_back=2.
- 7d DONE test_race_events.gd clean race: per tick `copy_racer_to` + `get_phase()`, whole state
  copied once after the loop (not yet run alone; run tests/race filter next).
- 7e DONE tests/race/recording_pilot.gd: typed lists (_ids,_lanes,_kinds,_starts,_ends,_centers)
  beside `_hazards`; `_next_in_lane` returns an index (-1 none), `_answer(next: int, ...)`; same
  scan order and comparisons. Evidence: original_recording_pilot.gd (HEAD copy) + pilot_probe.gd:
  `PILOT_PROBE ticks=162000 presses=1380 differing_ticks=0 new_pilot_msec=836 old_pilot_msec=2031`.
  course_safe_options filtered 1469 -> 1064 ms (3 tests ok); `--filter=tests/camera` 5 suites 34
  tests failed=0 (stable_view 891, avoidance 531, boost 456).
- `tools/dev/run_tests -- --filter=tests/race`: 13 suites, 98 tests, failed=0, held_back=4
  (recorded 5439, simulation 1968, progress 1907, determinism 1873, safe_options 1018, events 447).
- Checked, no lever: guard_repeat_kit (already lean), skill_pilot (tool only), bench stress corridor
  (already shared `_shared`), capture fixtures (game code), compile cost (test files 80-200 ms each).
- 7f DONE test_free_run.gd: run_once(rate, script, keep_tick) keeps kept_tick/kept_state/
  kept_multiplier/kept_trace; `trace_from` resumes; `last_press_seconds`; new check that the plain
  script resumed gives the plain trace. `--filter=tests/movement/test_free_run --long` 6 tests ok.
- `--filter=tests/benchmark`: 14 suites, 115 tests, failed=0.
- quick_run after 7a-7f: `QUICK_RUN run_msec=54699 ... failed=0`. COMMANDS.md section 4 written
  (4.1-4.4). Still ~4.7 s above 50000 (target: ~48.5 s for margin in 3 runs).
- End of session 2: tools/dev/import exit 0; tools/dev/run_tests exit 0, run_msec=54775, 118 suites,
  868 tests, failed=0, skipped=0, engine_warnings=0, held_back=17 (COMMANDS.md 4.5).
- NEXT SESSION: quick_run to confirm ~54.7 s, then more savings. Ideas, by size:
  test_hazard_run (1.6 s: "another script or course" 443 ms -> resume like 7f for the script part;
  read its loops), test_recovery (2.4 s: `overlapped()` per tick in watch() -> write out
  own_box/volume like test_no_tunnelling), test_flow_speed random sequences (958 ms), perfect_windows
  (559), skill_guard_boost (546), skill_guard_spam (503), stable_view v2 (524), layer_rules R9 test
  (677 ms: two full `Scan.tools_findings` passes + raw_declared_classes x3; memoize per pass),
  hygiene text tests (~600 ms). If test-side savings cannot reach 50 s, consider the long run only
  for a test whose statement another default suite proves (none found so far) - else report
  blocked/deferrable per D-030 with the measured margin.
- Then step 8 (final evidence and docs) as in the plan below.
- Remaining ideas (each ~0.2-0.5 s): race_simulation overlap (reuse 5 RaceStates), free_run "another
  script" (continue from the plain run's prefix), layer_rules scan 677 ms (test-side text scan?),
  course_safe_options, flow_speed random, skill_guard_repeat, perfect_windows.

## Session 3 (2026-12-27)
- quick_run at start: `QUICK_RUN run_msec=54726 held_back=17 ... failed=0` (recorded 5421, tunnelling 4116,
  hygiene 2616, recovery 2542, simulation 1887, determinism 1885, progress 1807, hazard_run 1585).
- Probes (evidence folder; to record in COMMANDS.md section 5):
  - hygiene_cache_probe.gd: after the 75 suites before tests/hygiene (`run_msec=26172`), 266 of 338 scripts
    are cached (load 0 ms), 72 not (2378 ms: later suites + tools). No double compile -> no lever.
  - overhead_probe.gd: time outside tests 4761 ms in all (first compile; game_manager 804); run 54875.
    With a temporary counter in race_kit.make_race (REVERTED, `git diff` of make_race must show nothing):
    `MAKE_RACE count=432 usec=748887` (test_race_simulation 61, flow_kit 82, launch_kit 54, perfect_kit 50).
  - play_cost_probe.gd: `PLAY_COST rate=60 ticks=3795 play_usec=126318 steps_and_player_usec=91199
    with_copy_usec=108050`, `rate=120 ticks=7590 play_usec=251874 steps_and_player_usec=171807
    with_copy_usec=199307`: a recorded-script race is ~70 % simulation step (game code).
  - tunnel_setup_probe.gd: per rate over 10,000 cases random_start ~90 ms, random_proxy ~140, copy ~30,
    set_proxies (HazardField.new, game) ~210; whole tally 1424 (60) / 2029 (120) ms.
  - Frames: headless frames sleep `OS.low_processor_usage_mode_sleep_usec` (6900, A-010) because the
    window cannot draw; 204 frames ~1.4 s. NOT an allowed means of the task list -> last resort only.
- 8a DONE test_recovery.gd `overlapped` written out (same sums/comparisons as Kit.volume/own_box/
  footprint_holds/boxes_overlap). overlap_probe.gd: `OVERLAP_PROBE ticks=19800 differing_ticks=0
  ticks_with_an_overlap=567 gap_course_overlap_ticks=150`. `--filter=tests/movement/test_recovery`: 14 tests
  failed=0, suite 2538 ms (filtered; train 393, quiet 331, two racers 216 ms; head-on 887 ms).
  filter_times.gd (new probe: per-test times of a filter) used for that.
- FOUND the real lever: `load` of a .tres that nothing holds parses it again. shape_cost_probe.gd:
  `Kit.shape` (hazard_kit) ~725-814 us per call vs ~10 us for a copy of a held master; `RaceKit.load_recording`
  ~861-1058 us per call vs ~8-10 us. RaceInputScript fields are value types (duplicate() is independent);
  no test checks resource_path/identity of a recording or shape; tools load a script back only after saving.
- 8b DONE hazard_kit.shape from `_masters` (+ `_own_copy`: own tags and schedule, master too);
  race_kit.load_recording from `master_of` + duplicate (doc comment says tools read back after writing).
  `filter_times.gd -- --filter=tests/movement`: 19 suites 169 tests failed=0 (head-on 887 -> 628 ms).
  NOTE filter_times prints EVERY test: add a limit (slowest 25) before using it again.
- A 101-column line in race_kit.gd was fixed (hygiene). quick_run after 8a+8b:
  `QUICK_RUN run_msec=54444 held_back=17 ... failed=0`.
- load_cost_probe.gd (50 unheld loads each, usec): greybox_course 9051, simulation_config 671,
  movement_config 835, flow_config 997, follow_camera_config 824, greybox_opportunities 3575,
  hud_roster_placeholder 844, scenes/ui/race_hud.tscn 10120; held: 2 each. GAME code (shell, race
  screen, HUD, captures) loads these on every build, nothing holds them between tests.
- hold_probe.gd (loads and holds all 73 .tres/.tscn/.res of resources/ and scenes/ first, 1864 ms, then
  the default run): `HOLD_PROBE run_msec=51132` (failed=1 only the 101-column line, since fixed).
  So holding the data files saves ~3.3 s of run_msec (the 1.9 s of up-front loads were outside it).
- 8c DONE (end of session 3) data holding, tree consistent and passing:
  NEW tests/harness/data_hold.gd (find_files of res://resources + res://scenes .tres/.tscn/.res, hold,
  fingerprint = hash over stored properties recursively, changed_paths, release); runner.gd
  `hold_paths` (loaded at the start of run() INSIDE run_msec; at the end each changed held file is a
  run problem; prints `TESTS_HELD files=<n> changed=<n>` before TESTS_SLOWEST); run_all.gd sets
  hold_paths = DataHold.find_files() only when no --filter is given. NEW suite
  tests/harness/test_data_hold.gd (4 tests) + fixture tests/harness/fixtures/fixture_changes_held_file.gd.
  Audit: test_race_simulation.gd:470 and test_game_manager.gd:140 only read; scripts/app/
  scripted_race_runs.gd:159 duplicates the movement config before changing it.
  `tools/dev/run_tests` (full, final of session 3): exit 0, `TESTS_HELD files=73 changed=0`,
  `TESTS_DURATION run_msec=53808`, `TESTS_SUMMARY suites=119 tests=872 failed=0`, held_back=17,
  engine_warnings=0 (expected ERROR blocks only). `--filter=tests/harness`: 4 suites ok.
  hold_cost_probe.gd: `HOLD_COST files=73 load_msec=1847 fingerprint_msec=42` (dearest loads are
  scenes that compile scripts: game_manager.tscn 678 ms, benchmark.tscn 343, flow_capture.tscn 170,
  stress_flow_race.tres 150, latency_probe.tscn 128).
- Gain of holding is smaller than hoped (~0.6 s: 54444 quick_run before -> 53808 run_tests, which also
  prints). NEXT SESSION FIRST: quick_run to get the quiet number; then try holding only the data
  files and hot scenes (greybox_course, configs, opportunities, roster, theme, text, cues, race_hud.tscn,
  race_screen.tscn, placeholder_racer.tscn, shapes, scripts) vs all 73 and keep the faster; record
  both. Then the smaller items below; COMMANDS.md section 5 (session 3) is NOT written yet: write it
  from these notes (probes: hygiene_cache, overhead (+MAKE_RACE), play_cost, tunnel_setup, overlap,
  filter_times, shape_cost (+RECORDING_COST), load_cost, hold, hold_cost).
  TESTING_GUIDE must document `TESTS_HELD` (output markers) and the holding rule.
- OLD NEXT (kept for reference): (1) decide the holding design: a test-side holder of the shared data files (e.g. in
  tests/run_all.gd or tests/harness/runner.gd, loaded once at the start INSIDE the measured run, held
  to the end) = "shared master copies of data files". RISK to audit first: a test that mutates a
  `load()`ed instance in place would then leak into later tests; grep `load(` results that are
  changed (e.g. test_race_simulation.gd:470, test_game_manager.gd:140, test_course_visuals.gd:322,
  ui set_up loads) and game code that writes into a loaded course/config. Hold only files proven
  read-only, measure with quick_run, then full run_tests. (2) then smaller items (no_tunnelling loop,
  hazard_run resume, layer_rules memo). (3) step 8 evidence/docs.

## Session 4 (2026-12-27)
- quick_run (old, no hold) at start: `QUICK_RUN run_msec=54148 held_back=17 ... suites=119 tests=872 failed=0`.
- quick_run.gd now holds the data files like run_all.gd (DataHold.find_files) and takes `--top=<n>`:
  `-- --top=119`: `TESTS_HELD files=73 changed=0`, `QUICK_RUN run_msec=53053 ... failed=0`; sum of the 119
  suite times ~51.0 s, so ~2.0 s lie outside suites (the hold loads ~1.85 s).
- Experiment (REVERTED, test_scripts.gd as before): the load test of hygiene kept every loaded script for
  the rest of the run (Engine meta): `QUICK_RUN run_msec=52964` -> no double compile of later suites.
- Gap: ~4 s to 49 s. Remaining ideas: hold tuning; flow_crash second pass (`_snapshot_before` replays the
  race from tick 0: periodic snapshots instead); hazard_run resume; layer_rules memo; frames (119 drain
  frames x 6.9 ms = 0.8 s; engine sleep NOT an allowed means - do not change).
- 9a DONE test_hazard_run.gd run_once: one CanonicalWriter for the whole trace (`writer.size()` for
  trace_size, `to_bytes()` at the end), bit counts in a PackedInt32Array (skipped when events == 0),
  halfway search only while snapshots < 4. `--filter=tests/movement/test_hazard_run --long`: 8 tests
  failed=0 (pins of final+trace unchanged); default filtered: 7 tests, suite 1370 ms (full run before ~1.55 s).
- 9b DONE tests/architecture/architecture_scan.gd: tools_findings = cached `_tools_entries(root, layers)`
  (static `_tools_cache`, entries {finding, text, relative}) filtered by allowed_paths (same order/text).
  `--filter=tests/architecture`: 3 suites 32 tests failed=0; layer_rules 771 ms (full run before ~1.0 s).
- 9c DONE test_flow_crash.gd: `_find_first_harm` keeps a snapshot before the first step and every 64th
  tick (`KEEP_EVERY_TICKS`, `kept`); `_snapshot_before(simulation, player, kept, harm_tick)` restores the
  latest kept one <= harm_tick and steps on. crash_snapshot_probe.gd: `CRASH_SNAPSHOT_PROBE cases=6
  equal=6` (old replay 293 ms in all, new 5 ms). `--filter=tests/flow/test_flow_crash`: 4 tests ok, 408 ms
  (was ~700).
- test_times_session4.txt (02 tool, no hold, after 9a-9c): `TEST_TIMES tests=872 sum_of_tests_msec=48417
  run_msec=53200 ... failed=0`. Expected with hold ~52 s: gap ~2.8 s to a safe 49.3 s.
- Checked, no lever: capture suites (game fixture plays the race), skill_guard_repeat (kit lean), recorded
  scripts (game step + game checker), no duplicate statement found for a long-run move (recovery scripts
  to the finish are only in test_recorded_scripts; flow_crash plays them only to the harm).
- suite_times.gd (new tool: 02 format + SUITE_TIME per suite, with hold) -> test_times_after.txt (first
  version, before 9d): `TEST_TIMES tests=872 sum_of_tests_msec=46936 sum_of_suites_msec=50329
  run_msec=52228 ... failed=0`, `TESTS_HELD files=73 changed=0`. suite_table.gd writes suite_table.md.
- quick_run `--roots=res://resources` (56 files held): run_msec=52576 vs 52228 with all 73 -> keep all.
- 9d DONE test_flow_speed.gd random sequences: one InputFrame filled per tick, `copy_racer_to(0, racer)`
  instead of the whole state. `--long` 6 tests ok; default filtered suite 1211 -> 1010 ms.
- FINAL RUNS (code tree final after 9d; docs not yet edited): tools/dev/import exit 0 (progress lines only).
  run_tests #1: exit 0, run_msec=51906, 119 suites 872 tests failed=0 skipped=0 engine_warnings=0,
  held_back=17, TESTS_HELD files=73 changed=0. #2: exit 0, run_msec=52792, same counts. Both recorded in
  evidence final_runs.txt. #3: exit 0, run_msec=55924 (load spike: layer_rules 2058). ALL THREE in
  final_runs.txt with a Result section (target not met). DONE: --long (exit 0, run_msec=92695, 889 tests,
  failed=0, included=17) and git diff/status of protected folders (empty), both in final_runs.txt.
  DONE (end of session 4): suite_times.gd on the final code tree -> test_times_after.txt: `TEST_TIMES
  tests=872 sum_of_tests_msec=47098 sum_of_suites_msec=50511 run_msec=52445 ... failed=0`,
  `TESTS_HELD files=73 changed=0`.
- NEXT SESSION (no code change needed; code tree is final; do NOT rerun the three runs unless code changes):
  1. `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/suite_table.gd`
     -> suite_table.md (never run yet; fix if it fails to parse).
  2. COMMANDS.md: section 5 (session 3 probes, from the notes above) and section 6 (session 4: 9a-9d, probes
     crash_snapshot / quick_run roots, final_runs.txt summary: 51906, 52792, 55924; long run 92695/889;
     git diff empty; test_times_after; suite_table). List of tests that left the default run (only
     test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates of test_race_determinism: its
     statement is shown by the pinned hashes + END_TICKS of the one run per rate; place in the long run).
  3. docs/TESTING_GUIDE.md: section 1 last note + rule 5 of section 5 (method of this task: data holding
     `TESTS_HELD files=<n> changed=<n>` marker in the output-marker table of section 2, master copies,
     written-out loops, kept snapshots, LONG test; margin: runs 1.9/2.8/5.9 s ABOVE 50 s, 7.7 s saved).
  4. docs/KNOWN_ISSUES.md KI-066: OPEN, measured 51906/52792/55924 vs <= 50000, evidence path, what was
     tried, next fix (e.g. game-side cost of the step/checker; a fixed cost of ~3.4 s suite loading).
  5. docs/DEVELOPMENT_STATUS.md: create the 'Phase 03 task log' table (columns of the Phase 02 log) with
     this task's row.
  6. tools/dev/import, tools/dev/run_tests once more (after doc edits); return status blocked, blocker.kind
     "deferrable" (D-030) with measured 51906/52792/55924 vs 50000, evidence final_runs.txt.
  again -> test_times_after.txt, suite_table.gd -> suite_table.md, COMMANDS.md 5/6, docs, deferrable return.
- DECISION: remaining items are ~0.1-0.2 s each; finish the deliverable now and, if the three runs stay
  above 50000, return blocked/deferrable (D-030) with the measured margin, KI-066 OPEN.
- NEXT: final evidence (import; 3 default runs; --long; 02 tool -> test_times_after.txt; git diff --stat
  -- scripts resources scenes assets tests/core), COMMANDS.md sections 5 (session 3 probes) and 6
  (session 4 + final), SUITE times table before/after, TESTING_GUIDE (method, TESTS_HELD, margin),
  KI-066, DEVELOPMENT_STATUS Phase 03 task log.

## Session 5 (2026-12-27)
- No code change. Checked once more for a lever (recorded scripts: Kit.play is lean, the rest is game step +
  scripts/race/clean_finish_checker.gd; capture suites: scenes/capture fixtures): none -> finish docs, deferrable.
- DONE 1: suite_table.gd -> suite_table.md: `SUITE_TABLE suites=119 tests_before=868 tests_after=872
  sum_before_msec=53965 sum_after_msec=46778` (sums of TEST_TIME lines).
- DONE 2: COMMANDS.md sections 5 (session 3), 6 (session 4 + final runs + per-suite), 7 (tests that left the
  default run), 8 (result).
- DONE 3: TESTING_GUIDE: update note (TB), section 1 last note (method + margin), TESTS_HELD marker row in
  section 2, rule 5 of section 5 (moved test, held data files, Phase 03 time rule).
- DONE 4: KNOWN_ISSUES: update note at top, KI-066 row section C (task sentence, impact, status "OPEN (deferred
  target of 50 s, D-030)", next step), KI-066 row section I.
- DONE 5: DEVELOPMENT_STATUS: new "## Phase 03 task log" before "## Where to look", with this task's row (says the
  run after the last doc edit is COMMANDS.md section 9).
- DONE 6: tools/dev/import exit 0; tools/dev/run_tests exit 0, run_msec=52562, 119 suites 872 tests failed=0
  skipped=0 engine_warnings=0, TESTS_HELD files=73 changed=0, held_back=17 (COMMANDS.md section 9).
  `git status --porcelain -- scripts resources scenes assets tests/core`: empty.
- RETURNED: status blocked, blocker.kind deferrable (D-030): 51906/52792/55924 (+52562 after docs) vs <= 50000.
- If revisited: the remaining cost is game code (RaceSimulation.step, CleanFinishChecker.observe, integrator,
  HazardField.new) -> needs a task with scripts/ in scope; or an owner decision on headless frame sleep (A-010).

## Plan (in order; each step: run the touched suites, then record)
1. tests/movement/test_no_tunnelling.gd: extract `random_case_tally(rate) -> Dictionary` from
   check_random_cases (no arithmetic change); write probe evidence/.../tunnel_tally_probe.gd that prints
   the tallies for 60 and 120; run it -> baseline tallies.
2. tests/movement/hazard_kit.gd: own_box without the delta array/loop (bound + delta*share, same order);
   reference_entry with a PackedFloat64Array of moments, passings inlined (same formulas), the overlap of
   the middle computed per axis without `_between` arrays (same expression from + (to-from)*share,
   same comparisons as boxes_overlap). Keep signatures. Rerun tally probe: must be identical.
3. test_no_tunnelling loop: no place arrays; volume inline with half_length/half_width/body heights
   computed once per rate (same expressions as Kit.volume). Tally identical.
4. tests/movement/movement_fixture.gd: reuse one InputFrame per fixture in step() (integrator reads only
   input.pressed; check nothing keeps the frame). Movement pins must pass unchanged.
5. tests/race/test_race_determinism.gd: one run per rate with the windows; new pinned END_TICKS (end tick
   of the race, probably 3794 @60 / 7589 @120 - read it from a run, do not guess) so windows are known
   before the run; check end_tick == END_TICKS; the second plain run -> new LONG test
   `test_a_second_run_gives_the_same_hashes_and_end_tick` in LONG_TESTS (statement also shown in default
   run by pins, the replay test, tests/app/test_scripted_race_runs.gd). Save ~1.15 s.
6. tests/hygiene/test_scripts.gd: read every file once (static cache of lines per suite run) for the four
   text tests. ~0.4 s.
7. Further candidates if still above ~47 s: test_race_progress per-tick `Kit.read_state` + 
   `Kit.expected_ranking` (lambda sort) at lines 300-304 and 385-393 -> written out; test_recovery
   `overlapped` per tick (benefits from step 2); test_hazard_field reference search (lines 440-510).
8. Then: test_times_after.txt (same tool), three consecutive default runs (<=50000 each) in COMMANDS.md,
   `tools/dev/run_tests -- --long` recorded, `git diff --stat -- scripts resources scenes assets tests/core`
   (must be empty), SUITE_TIMES-style before/after table, TESTING_GUIDE note (method + margin), KI-066
   update in docs/KNOWN_ISSUES.md, Phase 03 task log table in docs/DEVELOPMENT_STATUS.md (copy columns of
   the Phase 02 log) with this task's row.

## Open problems
- Expected total from steps 1-6 is only ~3.5-4 s; ~10 s needed. More test-side hot loops must be found
  (step 7) - no game code may change.
