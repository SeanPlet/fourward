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

## Next actions (in order)
1. Open fix1-1/contact/contact_shots_1920x1080.png, _1280x720.png, _2560x1080.png, contact_sheets_1280x720_2560x1080
   and fix1-1/comparisons/cmp_p01-p02_page-08_1920x1080.png; p08 1920 (F01 swing, same tick 3018 as before).
2. CAPTURES.md (development/autonomy/evidence/03-route-visuals-camera/CAPTURES.md): header rows (commands = rows
   10-12 of fix1-1/COMMANDS.md, logs paths, 12 shots, 14 files, cmp in fix1-1/comparisons, contact fix1-1/contact);
   "How opened"; fix p01 row (ISS-3) and lines 28-29 ("lanes bending left into route 1" -> main route swings left,
   branch straight past the divider); p05 "leads into the S-curve" -> "the F01 swing"; p08 row -> f01-swing; new
   rows p11, p12 (state whether the arrow shape reads: yes); findings (arrows direction observation).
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
