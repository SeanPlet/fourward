# Handover: REV-03-route-visuals-camera (independent re-review of 03-route-visuals-camera), session 3

Reviewer claude-opus-5-5, effort max. Snapshot 43dacc3135dfd5afacd43ca2573568e4d5a6827a (after repairs
03-route-visuals-camera-fix1-1 and fix1-2 of review 1 = REV-03-route-visuals-camera-1.json, ISS-1..ISS-7).
Session 2's verdict (NEEDS_FIX on 3be541fc) is history; this session re-reviews the repaired snapshot.

Full record: development/autonomy/evidence/REV-03-route-visuals-camera/REVIEW_NOTES.md, session 3 rows 22-36
(row 37 = the ten greybox runs below, row 38 = the capture long test: to be added).

## Verified in session 3 (all current, on the snapshot tree)
- Snapshot equality: tracked diff only RUN_LOG.jsonl/tasks.json; 13 key untracked files equal by size.
- Repair diff read: ISS-1 fix (local-array fill), non-vacuity checks, U05 window, f01_swing rename; ramp fix;
  p08 f01-swing, p11 s-curve, p12 branch-preview (`arrows=`).
- import exit 0; default run exit 0, 150 suites, 1061 tests, failed=0, run_msec=59243, engine_warnings=0.
- test_route_view --long: 9/9 pass (21088 ms). hazard_probe: tables 38/7/3, hazard frames in every window.
  u05_probe: U05 V2/V5/V7 hold on 4 lines x 4 sequences x {none, overdrive}, hazards measured (247-1018 frames).
- Rendered Phase 03 runs: route_safe 3594 2065c226dd4e67a6, route_technical 3386 7b220ce95c8d8d35, clean=2.
- Rendered ten greybox runs (rendered_greybox_runs_rev3.jsonl, exit 0): clean_01..clean_10 each finish 3794 with
  its pinned hash (685b725b88fe0df4, 227648e83b2501a1, 5b161d21d5c9a284, 102edbdc317e58aa, 46a9259ef3be7632,
  22256d5bf93a9877, 4830efe1d86adde8, 6f7daae7d591afbd, 70f92251777209ce, 46d201c3802864bb), clean, dropped 0;
  RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0.
- KI-067 probe holds. Capture logs 3 sizes 14/14 failed_checks=0. Docs TD-063/KI-048/KI-050/KI-067, CAPTURES.md
  and captures/SUPERSEDED.md checked.
- Images opened: p11, p12, p01, p05, p08, p09, p10 (1920); p11, p12 (1280); uw_p11, uw_p12 (2560); fix1-1 contact
  sheets (3 sizes); fix1-1 cmp page-08 and 01-player-perspective (1920); references page-08 and 01_player_perspective.

## Findings
ISS-1..ISS-7 resolved; no new defect. Observation only: preview arrows turn to the branch side relative to the
parent route (CAPTURES.md finding 8); the shape difference required by 03 is met.

## Next actions (exact)
1. `tools/dev/run_tests -- --filter=tests/capture/test_route_capture --long` (expect tests=2 failed=0).
2. Add rows 37 (ten greybox runs, above) and 38 (row 1 result) to REVIEW_NOTES.md session 3.
3. Submit the structured verdict PASS (AC1-AC5 PASS; VIS-METRO-GREYBOX, VIS-HUD-LAYOUT, VIS-CMP-SHEETS PASS;
   VIS-FINAL and VIS-PERF N/A as in review 1), reviewed_sha 43dacc3135dfd5afacd43ca2573568e4d5a6827a,
   reviewed_task_id 03-route-visuals-camera, task_id REV-03-route-visuals-camera.
