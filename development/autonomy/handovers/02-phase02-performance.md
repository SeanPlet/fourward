# Handover: 02-phase02-performance (Phase 02 performance entry 3)

## Goal
Entry 3 of docs/PERFORMANCE_REPORT.md on an exported release build with FLOW simulation + FLOW effects + audio
cues in the stress corridor; compare with entry 2 and budget_phase01_stress_corridor.json; close KI-061/062/063;
docs (BUDGETS dated section 9 for new quantities only, BENCHMARKING, KNOWN_ISSUES, DEVELOPMENT_STATUS log row).
EV3 = development/autonomy/evidence/02-phase02-performance; EV2 = .../01-performance-baseline.

## State (end of session 7, 2026-12-26), status partial
- ALL MEASUREMENTS DONE (sessions 4-6): 100 release runs (EV3/bench), 4 debug (EV3/bench_debug), 12 R15 runs
  (EV3/bench_r15), all valid; R12 compare-tool runs logged (COMMANDS.md 14). NO BREACH (R15 resolves the 5 rows
  of R9 item 5): gate NOT blocked; say openly in entry 3 that this rests on R15 (written before its runs).
- Session 7 DONE: (1) `tools/dev/run_tests -- --filter=benchmark` exit 0, 15 suites 116 tests 0 failed (log 15).
  (2) check_runs.gd fixed twice (log 16.1): REPLAY_COST p95/max now of restore_and_replay (e.g. "2815 us (p95
  3700, max 4828)"); cold and warm apart in the race growth tables and the debug memory tables; re-run exit 0
  CHECK_RUNS_OK; tables.md regenerated. (3) EV3/compose_docs.gd WRITTEN (not yet run; templates missing).
  (4) docs/PERFORMANCE_REPORT.md: preamble sentence added (budgets section 9 cites entry 3); dated KI-063 note
  added at the end of entry 2, followed by a line "---" (file now ends with "---"). (5) COMMANDS.md 16.1-16.3.
- Decisions: KI-064 (benchmark part): FLOW race takes flow_config.tres (test_bench_flow_corridor.gd line 69);
  stress_race.tres and latency_cost.gd NOT changed (build measured; tree must equal build) -> KI-064 updated,
  stays OPEN for those two. New KI-069: the Phase 01 file's per-frame limits have no room for the Phase 02 items.
  Tier-2/3 sparks and pips were never drawn (combo stays tier 1; "drawn at once" 0): report as open
  issue + unverified drawing cost (instances exist at cap). Capture EV3/captures/baseline.png not viewed: do not
  describe its content beyond the label.

## Session 8 (2026-12-26)
- FINDING KI-070 (new, OPEN): all 8 race files `audio.voices_max` 5; Phase 02 file limit 4 (R8, 20 s runs at d4).
  Tool on races_warm1..3 vs Phase 02 file: BREACH audio.voices_max 4/5, breaches=1, exit 1 (COMMANDS 17.1).
  Decision: limit stays 4 (R8 as written); not an R9 breach / not a regression (no voices budget before, cap 8,
  0 dropped, races p99 inside); disclosed in entry 3 (4.6, 10.3, 14, 15), budgets 9, KNOWN_ISSUES KI-070.
- check_runs.gd: Phase 02 file also applied to `races` warm runs -> tables.md row "| `races` warm runs |
  `budget_phase02_flow_additions.json` | 3 | 0 | `audio.voices_max` |"; re-run CHECK_RUNS_OK (COMMANDS 17.1).
- Probe of the default greybox hash d95c160cd165...: DONE and logged (COMMANDS 17.2).
- EV3/entry3_template.md and EV3/budgets9_template.md WRITTEN (all tables via {{TABLE}}; KI-070 disclosed;
  budgets 9.1-9.7). docs/PERFORMANCE_REPORT.md and PERFORMANCE_BUDGETS.md NOT yet changed by compose.
- compose_docs.gd first run FAILED (every table empty: PackedStringArray copy bug in `_tables`); FIXED (append
  to stored array, store back); logged COMMANDS 17.3 ("Not yet run again").
- DONE after checkpoint: compose re-run exit 0 (both COMPOSED, kept_equal/readback_equal true, failed=0);
  check_runs DOCUMENT_CHECK tables_rows=559 found_in_entry_3=559 document_rows=623 rows_not_in_tables=0,
  CHECK_RUNS_OK; numstat BUDGETS 180/0, REPORT 1345/1 (preamble), project.godot/export_presets unchanged;
  all logged in COMMANDS 17.3. Entry 3 and budgets section 9 are now IN the documents.
- BENCHMARKING.md DONE (header note; rows --flow-fx/--audio in section 2; dated note end of 16.11; new 16.13).
  NEXT = step (3) KNOWN_ISSUES, then (4), (5) below.
- (old list) EXACT NEXT ACTION: (1) `tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/compose_docs.gd`
  -> expect two COMPOSED lines (kept_equal=true readback_equal=true) and `COMPOSE_DOCS jobs=2 failed=0`;
  then `tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/check_runs.gd`
  -> expect `DOCUMENT_CHECK ... rows_not_in_tables=0` and CHECK_RUNS_OK; append both outputs to COMMANDS 17.3.
  Check `git diff HEAD -- docs/PERFORMANCE_BUDGETS.md` shows only added lines (section 9 appended).
  (2) BENCHMARKING.md (step 4 of the list below). (3) KNOWN_ISSUES: header note + count (68 -> 70 entries:
  KI-061/062/063 moved to section E resolved with evidence; KI-064 updated (FLOW race takes flow_config.tres;
  stress_race.tres and latency_cost.gd unchanged, stays OPEN); KI-069 (Phase 01 file no room for Phase 02
  items) and KI-070 (voices_max 4 vs races 5; COMMANDS 17.1) new in C; section G rows of KI-061..063 status;
  section H row). (4) DEVELOPMENT_STATUS task log row. (5) final: tools/dev/import; tools/dev/run_tests
  (run_msec < 60 s; before 59,010); `git diff HEAD -- project.godot export_presets.cfg` empty; log COMMANDS 17.4.
  Report: KI-070 is a finding not counted as R9 breach (gate review judges); status complete only if all pass.

## Session 9 (2026-12-26)
- import exit 0; run_tests exit 0 suites=118 tests=865 failed=0 run_msec=59403 (0.60 s below 60 s): logged
  COMMANDS 17.4 (before the KNOWN_ISSUES/DEVELOPMENT_STATUS edits; no suite reads either document).
- KNOWN_ISSUES DONE (header note, count 70 verified by grep: A 6, B 9, C 30 + D 4 = 34 OPEN, E 21; KI-061/062/063
  rows C -> E; KI-064 update + owner; KI-069 + KI-070 new in C; one sentence each KI-022/023/027/029/030/043/066
  (KI-066 refers to COMMANDS 17.5 for the run after the last doc edit); H row; G not rewritten).
- DEVELOPMENT_STATUS Phase 02 task log row DONE (line 340; facts checked against COMMANDS 9.1, 10.2, 14.2, 14.4).
- FINAL CHECKS DONE and logged in COMMANDS 17.5: import exit 0 (no SCRIPT ERROR/Parse Error); run_tests exit 0
  suites=118 tests=865 failed=0 run_msec=59573 (0.43 s below 60 s; KI-066 stays OPEN); check_runs.gd exit 0
  DOCUMENT_CHECK rows_not_in_tables=0, RUN_INTEGRITY files=116 problems=0, CHECK_RUNS_OK; `git diff HEAD --
  project.godot export_presets.cfg` empty; numstat BENCHMARKING 66/0, DEVELOPMENT_STATUS 1/0, KNOWN_ISSUES 27/11,
  BUDGETS 180/0, REPORT 1345/1 (hunks: preamble line 9 + additions after entry 2).
- ALL ACCEPTANCE CRITERIA MET (as far as tools allow). Optional, not required: a paragraph in
  docs/TESTING_GUIDE.md after line 238 (the run_msec record of this task, like `02-flow-audio-cues` at lines
  230-238); if done, grep tests for "TESTING_GUIDE" first, add TESTING_GUIDE to the DEVELOPMENT_STATUS row's
  "Documents:" list and to COMMANDS 17.5, and re-run run_tests.
- No test reads the changed docs (tests open only ARCHITECTURE, TECHNICAL_PLAN, FLOW_SYSTEM by res:// path).
- LONG RUN DONE (COMMANDS 17.6): exit 0, suites=118 tests=881 failed=0, TESTS_LONG held_back=0 included=16,
  run_msec=105999. TESTING_GUIDE paragraph DONE (after line 238; numstat 14/0); DEVELOPMENT_STATUS row and
  KI-066/H row carry 59573 and the long run; COMMANDS 17.7 logs the last doc edits + final numstat.
- TASK COMPLETE. EXACT NEXT ACTION: return the structured output, status complete; commit message
  "perf(benchmark): measure Phase 02 with FLOW on the exported release build (entry 3)"; flag for the gate
  review: "no breach" rests on R15 (KI-069), KI-070 (voices_max 4 vs 5 in race runs) is a finding, not an R9
  breach; lower-spec/midrange unverified (KI-003/KI-004).

## How compose_docs.gd works (run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance/compose_docs.gd)
Templates EV3/entry3_template.md (first line must begin "# Entry 3") and EV3/budgets9_template.md (first line
"## 9."); a line `{{TABLE <exact tables.md title without "## ">}}` is replaced by that table verbatim. It keeps
the document before the heading byte for byte (prints kept_equal, readback_equal) and replaces heading..EOF, or
appends after one empty line. A missing template is skipped. Prints COMPOSE_DOCS jobs=2 failed=N.
DOCUMENT_CHECK (check_runs.gd) then needs rows_not_in_tables=0: so NO hand-written table rows in either part.

## Table titles of tables.md (exact)
Hardware and configuration (the same record in all 116 result files) | The metric list of 09: `baseline`, warm
runs, exported release build | FLOW events per racer and the end of the simulation, `baseline` and the race
runs | End state hash by configuration (every run with the simulation on, cold and warm) | The FLOW effects at
their caps (all 68 runs with the FLOW effects on, both builds) | The cues (every configuration with the cues on,
cold and warm runs, both builds) | Census of the Phase 02 additions, warm runs (`phase02_additions`) | The
rules of the log applied (COMMANDS.md sections 7 and 13), exported release build | Layer by layer, warm runs,
exported release build | What each step adds (differences of the medians above), exported release build | The
cost of the reserved items (R6), exported release build | Quality profiles, warm runs, exported release build |
1280x720, 1920x1080 and the render-scale 2.0 proxy, warm runs, exported release build | Density sweep (R7):
median warm p99, exported release build | Density sweep at render scale 1.0, warm runs, exported release build |
Density sweep at render scale 2.0 (GPU-load proxy), warm runs, exported release build | Cold runs, separately,
exported release build (one per configuration, before its warm runs) | R9 item 5: the tool's breaches of the
Phase 01 budget file, with the Phase 02 additions of the same row | R15 item 2: the tool's breaches of the Phase
01 budget file by `d4_p01_composition` (the Phase 01 composition at density 4), with its Phase 02 additions as
in R9 item 5 | R15 item 3: the tool's breaches of the Phase 01 budget file by `density_4_scale1`, with the
additions measured at density 4 | What the FLOW items add at density 1 and at density 4 (R15), differences of
the medians of warm runs, exported release build | The configurations of R15 beside their density-1
counterparts and entry 2, warm runs, exported release builds | The quantities that Phase 02 adds (R8): largest
value of the warm runs at the budget density 4 | Runs against the budget files (the tool's own verdict),
exported release build | Race runs, whole run, warm runs, exported release build | Per race: start, restarts,
hitches and memory, warm runs, exported release build | Growth from the first to the last complete race, warm
runs, exported release build | Race runs, whole run, cold run, exported release build | Per race: start,
restarts, hitches and memory, cold run, exported release build | Growth from the first to the last complete
race, cold run, exported release build | Memory per race, warm runs, exported debug build (the memory source,
KI-027; not a gate number) | Growth from the first to the last complete race, warm runs, exported debug build |
Memory per race, cold run, exported debug build (the memory source, KI-027; not a gate number) | Growth from the
first to the last complete race, cold run, exported debug build | Every run with a frame over 33 ms (both
builds; the preflight runs are not measurements) | The moving-hazard check of the instrument (KI-062), split by
build (KI-063) | The simulation inside rendered frames (R11 b), warm runs, exported release build | Step and
replay cost, headless editor binary (R11 a; not frame times, not the exported build) | Entry 3 against entry 2,
both exported release builds, warm runs (medians) | Entry 3 against entry 2, every compared quantity, warm runs,
exported release builds

## NEXT ACTION (in this order)
1. Write EV3/entry3_template.md: sections 1-15 with the titles of entry 2 (1 Scope; 2 Hardware; 3 Method; 4
   Baseline: 4.1 metric list, 4.2 FLOW events + end hash, 4.3 effects at caps, 4.4 cues, 4.5 census, 4.6 rules
   + "no breach, rests on R15"; 5 Layers: 5.1-5.3 + 5.4 sim cost (rendered table, then the headless
   editor-binary table, labelled); 6 Quality; 7 Resolutions; 8 Sweep 8.1-8.3; 9 Cold; 10 Budgets: 10.1 runs vs
   budget files, 10.2 R9(5)+R15 tables, 10.3 R8 + the Phase 02 file; 11 Races 11.1 warm, 11.2 cold, 11.3 debug
   (KI-061: 15,440 bytes read directly vs entry 2's 4,445,596), 11.4 hitches; 12 hazard check (KI-062 fixed by
   order; KI-063 split); 13 Entry 3 vs entry 2 (both tables + R12(a) tool output from COMMANDS 14.1 in a code
   block); 14 Open issues; 15 Unverified (lower-spec/midrange unverified EXT1 KI-003/KI-004; no target claimed)).
   Facts: HEAD 0f4f098661e720d166e7da1e10c9f52aaa86adb9; RUN_WINDOW 04:59:53-07:06:16 UTC; min gap 3.657 s;
   116 files = 112 release (28 configs: 25 R4 + 3 R15) + 4 debug; export by A-042 command (export wrapper
   denied, KI-030); Phase 01 race keeps its movement (log 5) but hash 0df40f960ff48989 (FLOW state fields).
2. Write EV3/budgets9_template.md ("## 9. Phase 02 additions of the FLOW corridor (dated 2026-12-26)": what
   was measured; R6 table; sweep summary table; R8 table = the budgets; the file budget_phase02_flow_additions
   .json (23 limits, provisional, PHASE02_FILE_CHECK) + "Runs against the budget files" table; no relaxation:
   sections 1-8 unchanged; per-frame cost reported, not budgeted (KI-069)).
3. Run compose_docs.gd; then check_runs.gd -> DOCUMENT_CHECK ... rows_not_in_tables=0; log both (COMMANDS 16.3).
4. BENCHMARKING.md: header note; rows `--flow-fx`, `--audio` in the section 2 table; new 16.13 (code cites it):
   preset stress_flow, stress_flow_race.tres, 26 opportunities, scripts stress_flow_0..3 and their tools, record
   keys flow/flow_effects/audio/phase02_additions/recorder_storage/simulation.step_usec/hazard_checked,
   network.status text, KI-061 reserve (FRAME_RATE_BOUND 2000, slack 64 frames/8 snapshots), KI-062 order,
   step_cost FLOW workloads, budget_phase02_flow_additions.json, tests; dated notes in 16.4 and 16.11.
5. KNOWN_ISSUES: header note + count (was 68: 6 A, 9 B, 35 OPEN, 18 E) -> KI-061/062/063 resolved (rows in E),
   KI-064 updated, KI-069 new; section H row. DEVELOPMENT_STATUS: Phase 02 task log row.
6. Final: tools/dev/import; tools/dev/run_tests (run_msec before 59,010; < 60 s); `git diff HEAD --
   project.godot export_presets.cfg` empty; `git diff HEAD -- docs/PERFORMANCE_BUDGETS.md` additions only;
   Phase 00 hash d95c160cd165 pinned by tests; log as COMMANDS.md section 17.

## Key numbers (from tables.md)
baseline warm p99 3.000 (2.977-3.059), mean 1.8973; p01_composition 2.584; R6 cost 1.310 (bound 1.471) <= 4.165
(A-053 stands; 2.855 ms unverified reserve); budget density 4 (s2: d4 4.131 inside by 0.034, d8 4.249 exceeds
by 0.084); races hitch33: cold 1 (34.947 ms, race 1 start), warm 0; hitch50 0; debug static growth race1->5
15,440 bytes; hazard check within 0.001 m in all builds. Step cost (headless editor binary): four_flow
161.05/155.32 us (60/120), solo_flow 42.81/40.85.
