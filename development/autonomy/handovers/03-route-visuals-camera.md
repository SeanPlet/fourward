# Handover: 03-route-visuals-camera (end of session 9, at 82 %: docs mostly done)

## SESSION 10 PROGRESS (latest first)
- `tools/dev/import` exit 0. Play check `tools/dev/godot --headless --quit-after 120 -- --run=race
  --course=phase03` exit 0: `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60
  course=metro_phase03`.
- First `tools/dev/run_tests` exit 1: tests/architecture/test_interface_document.gd (the 4.31 blocks of
  RoutePieces/RouteLines lacked public consts, make_piece was abbreviated, corners had the untyped
  Dictionary, cuts/steps/across missing). FIXED: both blocks now list every public declaration;
  `tools/dev/run_tests -- --filter=tests/architecture/` exit 0 (33 tests).
- Full runs: B 62412, C 65161 (both exit 0, 1062 tests; machine stalls). Moved
  `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` to LONG_TESTS of
  tests/camera/test_route_view.gd (header comment updated; -330 ms). Run D (FINAL TREE): exit 0,
  150 suites, 1061 tests, failed=0, run_msec=59367, held_back=32, hygiene 4664 ms.
  Log: evidence logs/run_tests_session10.txt.
- Long run E (final tree): exit 0, 150 suites, 1093 tests, failed=0, included=32, run_msec=128778.
- DONE (checkpoint, session 10): docs/KNOWN_ISSUES.md: KI-066 row (task sentence before "The register
  of section I is the present one" + new lead of the state column), KI-080 row (task sentence), top
  note after the 03-route-runs note, section J row after the 03-route-runs row (Closed KI-067, KI-074;
  Changed KI-048/050/051/075/077/066/080). Counts: 6 BLOCKED, 9 UNVERIFIED, 39 OPEN, 26 resolved = 80.
  Was verifying the J-row wording for KI-075 (item 4 "in part") and KI-077 (item 8) against rows
  450/452 (the session-9 sentences); KI-051 wording checked and consistent.
- DONE after the checkpoint: J-row wording verified; DEVELOPMENT_STATUS Phase 03 row (line 536);
  COMMANDS.md rows 76-90; TECHNICAL_PLAN TD-063 item 9 sentence fixed (default run of the view
  suite), then tests/data/, tests/project/, test_skill_opportunities re-run: all exit 0.
- DONE (68 % checkpoint): final `tools/dev/import` exit 0 + run F `tools/dev/run_tests` exit 0,
  150 suites, 1061 tests, failed=0, run_msec=59003, hygiene 4660; recorded in COMMANDS.md rows
  91/92 and logs/run_tests_session10.txt (run F).
- DONE: run F numbers written into KNOWN_ISSUES (KI-066 x2, top note, J row, KI-080) and the
  DEVELOPMENT_STATUS row. TASK COMPLETE; only the structured output remained (status complete,
  delete_files = the 10 non-uw 2560x1080 captures listed below).
- (was NEXT, now done) docs only, no suite reads them: put run F (59003, 1.00 s under; hygiene 4660) next to
  59367 in: KNOWN_ISSUES KI-066 description ("**59367 on its final tree, green ...") and state
  column ("takes 59.4 s on its final tree (one green run)"), top note ("**59367 ms on its final
  tree"), section J row ("**59367 on its final tree**"), KI-080 ("4664 to 4773 ms in the three
  whole default runs" -> 4660..4773, four); DEVELOPMENT_STATUS row ("`run_msec=59367`, exit 0").
  Then the structured output: status complete; delete_files = the 10 non-uw
  captures/p0N_phase03_<state>_2560x1080.png (p01 route-split, p02 elevated-branch, p03
  rail-grind, p04 rail-transfer, p05 drop, p06 risky-shortcut, p07 route-display, p08 s-curve,
  p09 major-hit, p10 placement).

## FIRST STEPS OF SESSION 10 (exact)
0. DONE AFTER THE STRUCTURED OUTPUT OF SESSION 9: the background ten-run ENDED, exit 0, 10/10 clean at 3794,
   all ten final hashes in the pins of tests/race/test_recorded_scripts.gd (lines 56-60);
   logs/rendered_greybox_runs.txt written, COMMANDS.md row 74 filled. Step 1 below is therefore DONE: do
   not re-run it. Start with NEXT ACTIONS step 2.
1. (done) Read `development/autonomy/evidence/03-route-visuals-camera/rendered_greybox_runs.jsonl`. At the end of
   session 9 its background run (bq9vh5lgf) had written 7 of 10 lines (clean_01..07: finish 3794, clean,
   hashes_equal, dropped 0, nodes 254; clean_05 hash 46a9259ef3be7632, 06 22256d5bf93a9877, 07
   4830efe1d86adde8). If the file has < 10 lines (the session end may kill the process, as in session 8),
   run it again IN THE BACKGROUND (COMMANDS.md row 73 command) and run no other engine command until it
   ends (~11 min). Then Write logs/rendered_greybox_runs.txt; check final_hash against the pins of
   tests/race/test_recorded_scripts.gd (Grep the 10 hashes); COMMANDS.md rows 73/74.
2. Then NEXT ACTIONS below from step 2 (ARCHITECTURE and README are DONE in session 9).
- DONE in session 9 after the 65 % checkpoint: docs/ARCHITECTURE.md (new section 4.31 before "## 5.";
  section 5 intro "State on 2027-01-01" + task list + paragraph; rows Camera, Environment, Debug tools,
  Capture fixtures, Application shell and driver, Race (KI-074 note) extended). README.md: three rows
  after the ten-finishes row (play `tools/dev/godot --resolution 1920x1080 -- --run=race --course=phase03`,
  the rendered G1 runs, the capture fixture). NOT yet verified in-engine: the play command (step 2 below).
- STILL TO DO: DEVELOPMENT_STATUS Phase 03 task log row for `03-route-visuals-camera` (append after the
  `03-route-runs` row, line ~535; same 7 columns; run_msec before = 58810/59396/59451 baselines of
  sessions 6-8, after = final run); KNOWN_ISSUES KI-080, KI-066, top note, section J row (step 6 below).

## STATE AT THE CHECKPOINT (session 9)
- Ten greybox run RE-STARTED in background (task bq9vh5lgf; same command as COMMANDS.md row 73; file
  rendered_greybox_runs.jsonl is truncated by WRITE). At the checkpoint 5 of 10 RACE_RUN lines were in its
  output: clean_01..05 all finish 3794, clean, hashes_equal, dropped 0, nodes 254 constant. Session 8's
  run had stopped after 4 lines (not read then). NO other engine command until it ends.
  When done: Read the jsonl (10 lines, finish_tick 3794, clean; compare final_hash with the pins of
  tests/race/test_recorded_scripts.gd by Grep), Write logs/rendered_greybox_runs.txt (the 10 lines +
  summary), fill COMMANDS.md row 73 (session 8: "outcome not read"; add session 9 row 74 = re-run).
- DONE session 9 (files edited):
  1. CAPTURES.md: final 1920 page-08 sheet opened and described ("How the pictures were opened").
  2. docs/TECHNICAL_PLAN.md: TD-063 written (after TD-062, before "## 3."), items 1-10, alternatives,
     consequences, status, links.
  3. docs/KNOWN_ISSUES.md: KI-067 and KI-074 rows removed from section C and added at the end of
     section E (RESOLVED 2027-01-01); section I row KI-067 -> RESOLVED (E); KI-075 update sentence
     (items 3 and 4); KI-077 update sentence (items 1 and 8). KI-048/050/051 were done in session 8.
- CORRECTION (important): the play command is `tools/dev/godot -- --run=race --course=phase03`
  (boot hands over only with --run or without args; `-- --course=phase03` alone -> BOOT_FAILED).
  Verify after the bg run: `tools/dev/godot --headless --quit-after 120 -- --run=race --course=phase03`
  (expect SHELL_READY ... course=<phase03 id>), and record it in COMMANDS.md.

## NEXT ACTIONS (in order)
1. Wait for bq9vh5lgf; do step "When done" above.
2. Headless play check (command above); then `tools/dev/run_tests -- --filter=tests/hygiene/`.
3. docs/ARCHITECTURE.md: add "### 4.31 Routes in the picture ... task `03-route-visuals-camera`" before
   "## 5. Implementing phase" (short typed API: RoutePieces: applies_to, build(course, holes, previews),
   pieces_of, batches, arrows, make_piece, corners(course, piece, known), surface_y, route_length,
   half_width, is_narrow, cuts, branch_side; RouteLines: build, lines_of, samples, steps, gates_of,
   across, KINDS; CourseVisuals: build(course, sim, previews), route_pieces, piece_node, arrow_node,
   arrow_count, collider_points, append_piece_triangles, arrow_outline; FollowCameraModel additions:
   connector_between, connector_shift, get_camera_place, get_support, LOOK_AHEAD_M 25, LOOK_SHARE 1.0,
   RAIL_LEAD_M 6, look_ahead_m/look_share vars; RaceScreen.marker_place/get_marker_places;
   GameManager --course, COURSE_NAMES, PHASE03_LAYOUT_PATH; AppContext.course_name, branch_previews;
   ScriptedRaceRuns.script_paths, run_limit, RouteWays, way_of, PHASE03_SCRIPTS; CollisionDisplay
   route_lines(kind), route_vertex_count). Then append "Built, gate pending for Phase 03: task
   `03-route-visuals-camera`, evidence ..." sentences to section 5 rows Camera, Environment, Debug tools,
   Capture fixtures, Application shell and driver; add the task to the "State on" list of section 5.
   Row "Race" sentence "Branches are drawn as a straight placeholder until ... (KI-074)" -> add "drawn
   since task 03-route-visuals-camera".
4. docs/DEVELOPMENT_STATUS.md (task 8 row / Phase 03 state), README.md (row: play the Phase 03 course
   `tools/dev/godot --resolution 1920x1080 -- --run=race --course=phase03`; rendered runs
   `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --course=phase03
   --script-runs=2 --out=res://<folder>/phase03_runs.jsonl`; capture fixture command of CAPTURES.md).
5. Final: `tools/dev/import`, `tools/dev/run_tests` (must be < 60000 ms; if over, move
   `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` of
   tests/camera/test_route_view.gd into LONG_TESTS), `tools/dev/run_tests -- --long` once.
6. KNOWN_ISSUES last: KI-080 (hygiene suite ms of the final run) and KI-066 (run_msec of the final
   runs) sentences in section C; top note "_Updated by task `03-route-visuals-camera` on 2027-01-01 at
   HEAD `88965f9` ..._" after the 03-route-runs note (line ~346): closed KI-067, KI-074; changed KI-048,
   KI-050, KI-051, KI-066, KI-075, KI-077, KI-080; count 6 BLOCKED, 9 UNVERIFIED, 39 OPEN, 26 resolved:
   80 entries; section J row for the task (Opened none; Closed KI-067, KI-074; Changed ...).
7. COMMANDS.md session 9 rows 74+; structured output with delete_files = the 10 old
   captures/p0N_phase03_<state>_2560x1080.png (non-uw; they still exist).

## KEY FACTS
- Pins: Phase 03 rendered runs (row 72) safe 3594 hash 2065c226dd4e67a6, technical 3386 hash
  7b220ce95c8d8d35 = headless. Greybox ten: 3794 each.
- Phase 03 course: segments S01 U05 U06 R02 R03 R04 F01 F02; main 700 m 5 lanes; fork 190 -> route 1
  (deck 3.2 m), merge 454; drop lip 494; route 2 shortcut fork 544, merge 620; rails 4801, 5801, 5802,
  transfer 5851.
- Tools: single wrapper commands only; hygiene 100 columns for .gd; new class_name needs import.
- Last run_msec: 59451 (session 8, 150 suites, 1062 tests; failed only hygiene, since fixed).
