# Handover: 03-route-visuals-camera-fix1-1 (repair of REV-03-route-visuals-camera, cycle 1)

## Goal
Fix ISS-1..ISS-5 of development/autonomy/reviews/REV-03-route-visuals-camera-1.json (and the related minor
ISS-6/ISS-7 where in scope): V7 hazard table fill + non-vacuity checks; U05 window; rename s_curve -> f01_swing;
CAPTURES.md p01 direction; U05 S-curve capture + preview-arrow capture at 3 sizes; TD-063 / KI-050 sentences.
Evidence folder: development/autonomy/evidence/03-route-visuals-camera-fix1-1/ (COMMANDS.md rows 1-14, logs/).

## State at the end of session 1 (stopped at the supervisor's request, 76 % context)
- ISS-1/ISS-2 CODE DONE + VERIFIED: tests/camera/route_view_kit.gd (_prepare_course fix; hazard_places,
  hazard_states; u05_s_curve [0,55]->[0,160] in both window lists; s_curve -> f01_swing; header),
  tests/camera/test_route_view.gd (header; test_v1 table check; per-line/sequence/schedule hazard_frames > 0;
  every window hazard_states > 0; _check_view per-window check). Long suite 9/9 pass (21.4 s); mutation check
  with the old bug: 4 fail. logs/window_probe.txt, logs/camera_view_long.txt.
- ISS-4/ISS-5 CODE DONE + RENDERED: scripts/capture/route_capture.gd (p08 "f01-swing" RULE_SWING; p11 "s-curve"
  RULE_S_CURVE on PASS_SAFE 90..135 m; p12 "branch-preview" RULE_PREVIEW on PASS_TECHNICAL 148..153 m with
  "arrows": true; _arrows_in_view per preview, wholly in picture and depth <= ARROW_VIEW_M 40 m; `arrows=` in the
  shot line). tests/capture/test_route_capture.gd (12 states, shots=12 of=14, _check_places). Headless test
  exit 0. Renders at 1920x1080, 1280x720, 2560x1080: exit 0, 14/14, failed_checks=0 (logs/route_capture_*.txt).
  New comparison sheets in fix1-1/comparisons/; contact sheets in fix1-1/contact/ (made, NOT yet opened).
- Seen so far: p12 (2 white straight arrows lanes 0-1, 3 yellow two-head arrows turned right lanes 2-4, 8-13 m
  ahead, shape difference reads; racer lane 3; far: main route bends left, blue signs 174 m; yellow double streak
  behind the racer = probably the flat trail of the racer effects). p11 (safe line lane 1 at 90.1 m: track bends
  right then back left beyond, red Powerstep blockers of 102 m (lanes 1, 3) and 120 m, cyan gate 0 frame at
  138 m, U06 signs far top left). p01 (racer sliding lane 3 behind blue sign; main route swings three lanes LEFT,
  branch runs STRAIGHT on at the right past the yellow divider and climbs to the deck far ahead).
- Observation for CAPTURES.md findings: branch arrows point right (side relative to the main route) while in the
  world the branch runs straight and the main route swings left.

## Session 2 (2027-01-01) findings
- Opened fix1-1/contact/contact_shots_1920x1080.png (12 shots, id order) and p05 1920 full size. p05 line says
  arrows=0,5 but no F01 arrow is seen: crop fix1-1/crops/crop_p05_beyond-lip_1920x1080.png (ffmpeg crop
  480x220+780+280, x4 neighbour) shows none.
- ROOT CAUSE (new defect, not in the review): CourseVisuals._add_launches places the ramp wedge (PrismMesh,
  left_to_right 1) with the level basis of centerline_transform at to_world(s_mid, lane, lip/2). On R04 the route
  surface falls 3.2 m under the ramp (478..494 m) while LaunchRamp.surface_height is "above the route surface", so
  the movement's deck is level at 3.2 m world but the drawn wedge rises 1.6 -> 4.8 m: lip drawn 1.6 m too high
  (image: far edge y~495 px vs ~599 px for the level deck), racer 0.4 m sunk at 488 m, F01 arrows hidden.
  test_route_visuals.gd:153-161 only checks the wedge origin (encodes the bug).
- FIX PLAN: RoutePieces gets BATCH_RAMPS (per ramp lane, cuts over start..lip, bottom 0, top surface_height) and
  BATCH_LANDINGS (flat 0.005 m marks); CourseVisuals skips _add_launches on a course of pieces (greybox course
  keeps the prism: exact there); colours = KIND_RAMP / KIND_LANDING; landings in FLAT_BATCHES. Test: ramp and
  landing pieces vs launch data + level deck on R04 + no wedge node. Then re-capture all 3 sizes.
- DONE (COMMANDS.md rows 15-24): fix in scripts/environment/route_pieces.gd (_add_launches, BATCH_RAMPS,
  BATCH_LANDINGS; wedge bottom -SURFACE_THICKNESS_M so the foot is a face) + course_visuals.gd (PIECE_COLOR_KEYS,
  FLAT_BATCHES, _add_launches only on a level course, docs); tests/environment/test_route_visuals.gd
  (_check_launches, _lane_pieces, _knots_of; mesh test: no wedge node, colours, no shadow). Env suites 17/17;
  mutation (old geometry) caught: "top 1.6000 m at the start and 4.8000 m at the lip". route_capture.gd: arrows=
  documented as a projection count. Re-captured 3 sizes (14/14 each, same ticks); p05 1920 opened: level green
  deck, lime landing marks, F01 arrows now seen (2 yellow two-head turned LEFT lanes 0-1, 3 white straight lanes
  2-4). Contact sheets rebuilt (row 23-24).
- Opened (session 2, after the fix): contact/contact_shots_1920x1080.png (new): all 12 in id order; p05 fixed;
  p09/p10 the ramp ahead is now a level green deck continuing the terrace (lanes 1-3). p12 yellow double streak
  behind the racer at 054 km/h: racer_effects.gd has a flat boost trail (TrailSource.BOOST) -> check its colour in
  source_color (line ~241) before naming it in CAPTURES.md.

- Opened after the fix (session 2): contact_shots_1920x1080, _1280x720, _2560x1080 (all 12 each; same framing;
  p11 shows the just-passed red blocker of lane 2 of the 84 m row at the bottom right; 2560: HUD in corners, label
  top centre, open sky both sides) and contact_sheets_1280x720_2560x1080 (4 sheets: page-08 / 01-player at 1280
  and 2560; headers "FIRST GREYBOX EVIDENCE ONLY", REFERENCE / IN-ENGINE labels, notes with racer x/y and horizon
  26.9 %; 2560 panels letterboxed + "Ultrawide window: fitted, a layout check (VRM 4.1)"). p12 yellow streak =
  flat trail of racer effects (yellow = tier 3 / Overdrive colour; boost trail is cyan). The 1920 comparison
  sheets were NOT opened this session (context): say so in CAPTURES.md or open one if context allows.

- CAPTURES.md REWRITTEN (session 2): 12 rows, p01 direction + lane 3 fixed, p08 f01-swing, p11/p12 new,
  p05/p09/p10 after the ramp fix, findings 6-8 (ramp fix, arrows= projection, arrow turn side).

- DOCS DONE (session 2): docs/TECHNICAL_PLAN.md TD-063 (context U05 75-135 m + F01 swing 544-620; decision 1
  launches as pieces; decision 9 windows + hazard non-vacuity + launch checks; decision 10 twelve shots + arrows=
  projection; alternatives "F01 swing"; consequences "two tests" (VERIFY in the default run: test_route_view.gd
  tests=2); status + repair evidence) and TD-050 line ~2952 (pieces on a course of RoutePieces);
  docs/KNOWN_ISSUES.md KI-048 (U05 window), KI-050 (470 m; cut measured on Phase 03 + p10), KI-051 (F01 swing
  564 m), KI-077 row 452 wording, KI-074 row 509 (p01 to p12); docs/ARCHITECTURE.md camera row (U05/F01, V7
  hazard) and capture row (twelve shots).
- Session 2 stopped at the supervisor's request (76 % context) BEFORE import / run_tests.

## Session 3 (2027-01-01)
- Verified on disk: the 10 non-uw `_2560x1080` files and the three p08 s-curve files are still present -> go into
  delete_files. Code of ISS-1/2/4/5 present (grep).
- DONE: README.md row 61 (twelve shots, saved=14 of=14); follow_camera_model.gd:51-52 comment (U05 + F01 swing).
- import exit 0. First default run: exit 1, failed=2, run_msec=59158: (a) test_interface_document: RoutePieces
  BATCH_RAMPS / BATCH_LANDINGS missing from docs/ARCHITECTURE.md block (session 2's ramp fix) -> added (with doc
  comment); (b) hygiene: 10 lines > 100 columns (test_route_view.gd:103, test_route_capture.gd:88,
  test_route_visuals.gd:404,415,422,423,438,439,442,460) -> rewrapped / locals (same checks). Re-run: hygiene 7/7,
  architecture 33/33 pass.
- Default run 2: exit 0, 150 suites, 1061 tests, failed=0, BUT run_msec=60241 (> 60 s; test_route_visuals 713
  ms vs 653-673 before the repair; rest = spread). Saving: test_route_visuals `_in_hole` rebuilt all proxies
  (`course.build_proxies()`) per call -> holes built once per test and passed in (same checks): suite 700 -> 351
  ms (env filter 17/17 pass).
- Default run 3 (final code): exit 0, 150 suites, 1061 tests, failed=0, run_msec=58489, test_route_visuals
  324 ms, test_route_view tests=2. Long run (`-- --long`): exit 0, 1093 tests, failed=0, included=32, 132653 ms,
  test_route_view 9/9 (21535 ms), test_route_capture 2/2. Log: fix1-1/logs/run_tests_session3.txt (rows 25-34).
- Opened the two 1920 comparison sheets (fine) -> CAPTURES.md "How opened" + sheet row updated; CAPTURES.md
  now marks the 13 superseded files (ISS-6) explicitly.
- KNOWN_ISSUES.md: KI-066 sentence (58.5 s final; 59.2 / 60.2 on the way) and KI-080 sentence (hygiene 4649-4678
  whole, 5158/5179 filtered) DONE.
- DONE after the checkpoint: section J row (KNOWN_ISSUES), DEVELOPMENT_STATUS repair row (after line 536),
  COMMANDS.md session 3 rows 25-37. Rendered runs (rows 36-37): Phase 03 route_safe 3594 2065c226dd4e67a6,
  route_technical 3386 7b220ce95c8d8d35, clean=2; greybox clean_01/02 3794 685b725b88fe0df4 / 227648e83b2501a1.
  RUNNING in background: ten greybox runs -> fix1-1/rendered_greybox_runs_10.jsonl (row 38 to add; then amend
  the DEVELOPMENT_STATUS row's greybox sentence with the ten).
- EXACT STATE (66 % context): all code, tests and docs of ISS-1..ISS-7 + ramp fix + session 3 fixes are DONE and
  verified (default run 58489 ms green; long run 1093/1093). Only open item: the background ten-greybox run
  (task id bey6vsy5a; output file rendered_greybox_runs_10.jsonl; clean_01 3794 685b725b88fe0df4 already done).
- FINISHED (session 3): COMMANDS.md rows 38-41 written (ten greybox runs, probe, import exit 0, hygiene 7/7);
  DEVELOPMENT_STATUS row has the ten-run result. Only the structured output remains (status complete;
  delete_files as listed below).
- TEN GREYBOX RUNS DONE (exit 0): greybox_ten_probe.gd (tools/dev/godot --headless -s
  res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/greybox_ten_probe.gd) -> GREYBOX_TEN_SUMMARY
  runs=10 holds=10 of=10 (each 3794, pinned hash, clean, dropped 0). Remaining: (a) COMMANDS.md rows 38-39, (b) the
  DEVELOPMENT_STATUS sentence, (c) structured output.
- EXACT NEXT ACTION (old wording): when it finishes, (a) add COMMANDS.md row 38 with its RACE_RUNS_SUMMARY + the ten hashes;
  (b) in DEVELOPMENT_STATUS.md row `03-route-visuals-camera-fix1-1`, replace "rendered greybox runs `clean_01`
  and `clean_02` at tick 3794 with their pinned hashes `685b725b88fe0df4` and `227648e83b2501a1`" with the
  ten-run result (only if all ten are clean at 3794 with pinned hashes; else report honestly); (c) structured
  output: status complete, delete_files = captures/p01_phase03_route-split_2560x1080.png,
  p02_phase03_elevated-branch_2560x1080, p03_phase03_rail-grind_2560x1080, p04_phase03_rail-transfer_2560x1080,
  p05_phase03_drop_2560x1080, p06_phase03_risky-shortcut_2560x1080, p07_phase03_route-display_2560x1080,
  p08_phase03_s-curve_2560x1080, p09_phase03_major-hit_2560x1080, p10_phase03_placement_2560x1080,
  p08_phase03_s-curve_1920x1080, p08_phase03_s-curve_1280x720, uw_p08_phase03_s-curve_2560x1080 (all under
  development/autonomy/evidence/03-route-visuals-camera/captures/). If the run fails or hangs, finish without it
  (the 2-run spot check of row 37 stands) and say so.
- OLD NEXT list (items 1-3 done): (1) KNOWN_ISSUES section J row for 03-route-visuals-camera-fix1-1 (after line 668: opened none,
  closed none; changed KI-048, KI-050, KI-051, KI-074, KI-077 wording, KI-066, KI-080); (2) DEVELOPMENT_STATUS
  repair row after line 536 (+ "corrects the row above: its S-curve = F01 swing"); (3) COMMANDS.md session 3 rows
  25-35; (4) final tools/dev/run_tests (docs only changed since run 3; optional) ; (5) structured output with
  delete_files = 10 non-uw `_2560x1080` + 3 p08 s-curve files.

## NEXT ACTIONS FOR SESSION 3 (in order)
1. Glob development/autonomy/evidence/03-route-visuals-camera/captures/: session 2's output listed for deletion
   the 10 non-uw p0N_phase03_<state>_2560x1080.png + p08_phase03_s-curve_1920x1080 / _1280x720 /
   uw_p08_phase03_s-curve_2560x1080 (ISS-6). If still present, list them again in delete_files.
2. Small doc rest: docs/DEVELOPMENT_STATUS.md (~line 536 "S-curve"/ten shots wording + one repair row for
   03-route-visuals-camera-fix1-1: ISS-1..7 + the ramp fix); scripts/camera/follow_camera_model.gd:51 comment
   ("curves of the Phase 03 course (the U05 S-curve and the F01 swing)"); grep README.md and docs for
   "S-curve of 544" / "ten shots" leftovers. Optional: open fix1-1/comparisons/cmp_p01-p02_page-08_1920x1080.png
   and update CAPTURES.md "How opened" (it says the 1920 sheets were not opened).
3. tools/dev/import (exit 0); tools/dev/run_tests (exit 0, failed=0, run_msec < 60000; note test_route_view tests=
   count and test_route_visuals 3/3); tools/dev/run_tests -- --filter=tests/camera/test_route_view --long and
   -- --filter=test_route_capture --long (both pass). Write outputs to fix1-1/logs/ and COMMANDS.md rows 25+.
4. Structured output: status complete if all pass; changed_files as listed in session 2's output.

## Old next-action list of session 1 (kept for reference)
1. (done except the 1920 comparison sheets, optional)
2. DONE. (was: CAPTURES.md (development/autonomy/evidence/03-route-visuals-camera/CAPTURES.md): header rows (commands = rows
   20-22 of fix1-1/COMMANDS.md, logs fix1-1/logs/route_capture_*.txt, 12 shots, 14 files, cmp in fix1-1/comparisons,
   contact fix1-1/contact); "How opened"; fix p01 row (ISS-3) and lines 28-29 ("lanes bending left into route 1" ->
   main route swings left, branch straight past the divider); p05 row: level deck, landing marks, F01 arrows seen
   (shape reads), "leads into the S-curve" -> "the F01 swing"; p08 row -> f01-swing; p09/p10 ramp; new rows p11,
   p12 (arrow shape reads: yes); findings: ramp defect found+fixed (crop), arrows= is a projection count,
   arrow direction = side relative to the main route (U06 right, F01 left).
   Also TD-063 / ARCHITECTURE: launches on a course of pieces = BATCH_RAMPS / BATCH_LANDINGS (TD-050 link).
3. Docs: TD-063 (docs/TECHNICAL_PLAN.md:4234 context add U05 75-135 m + "F01 swing of 544 to 620 m"; item 9 windows
   + hazard non-vacuity; item 10 "twelve shots" + arrows check; alternatives line 4333 "the S-curve" -> "the F01
   swing"; consequences line 4343 "three tests" -> "two tests"); KI-048 (windows list + fix1-1 log), KI-050 (456 ->
   470 m; impact column: cut now also measured on the Phase 03 course and captured p10), KI-051 (564 m = F01
   swing); KI rows at docs/KNOWN_ISSUES.md:452 and :509 "S-curve" wording (+ p01 to p12); ARCHITECTURE.md:5800/5804
   (windows; twelve shots); DEVELOPMENT_STATUS.md:536 + a repair row; scripts/camera/follow_camera_model.gd:51
   comment ("curves of the Phase 03 course (the U05 S-curve and the F01 swing)").
4. tools/dev/import; tools/dev/run_tests (must be < 60000 ms, failed=0); tools/dev/run_tests -- --long once;
   tests/hygiene (100 columns) covered by run_tests.
5. Structured output: delete_files = the 10 non-uw captures/p0N_phase03_<state>_2560x1080.png (p01 route-split,
   p02 elevated-branch, p03 rail-grind, p04 rail-transfer, p05 drop, p06 risky-shortcut, p07 route-display, p08
   s-curve, p09 major-hit, p10 placement) + captures/p08_phase03_s-curve_1920x1080.png,
   captures/p08_phase03_s-curve_1280x720.png, captures/uw_p08_phase03_s-curve_2560x1080.png (superseded by
   p08_phase03_f01-swing_*).
