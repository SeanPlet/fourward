# REV-03-route-visuals-camera: reviewer commands, outcomes and findings

Reviewer claude-opus-5-5, effort max, 2027-01-01. HEAD 88965f9.

## Session 1 (partial; snapshot 62ab5303a268613d829ad441459b218ec9a8dd8d)

Working tree equal to it except development/autonomy/RUN_LOG.jsonl and tasks.json.

| # | Command | Outcome |
|---|---|---|
| 1 | `git diff --stat 62ab5303a268613d829ad441459b218ec9a8dd8d` | only RUN_LOG.jsonl and tasks.json differ in the work tree (untracked task files are in the snapshot) |
| 2 | `tools/dev/import` | exit 0 |
| 3 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=150 tests=1061 failed=0`; `TESTS_DURATION run_msec=58914`; `TESTS_LONG held_back=32`; `engine_warnings=0`; test_route_visuals.gd 3 tests 698 ms |
| 4 | `tools/dev/run_tests -- --filter=tests/camera/test_route_view --long` | exit 0; `tests=9 failed=0`; suite 17598 ms |
| 5 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/u05_probe.gd` | exit 0; U05 S-curve (main 55-160 m), lines route_technical, technical_cap, route_safe, route_safe_cap, 4 sequences, with and without Overdrive: V2 x 0.368..0.591, y 0.564..0.747; racer_out 0; surface_out 0 (margin >= 0.234); cuts 0; steps 0; 3 lane changes settle (overshoot 0.0000, rest 0.0002); **hazard_out=0/0 in every line** although U05 has blocker rows at 84, 102 and 120 m |
| 6 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/hazard_probe.gd` | exit 0; `route=0 standing_proxies=38 kept_s=0 kept_corners=38`, `route=1 7 / 0 / 7`, `route=2 3 / 0 / 3`; `hazards_ahead` found 0 at s 70, 90, 160, 200, 450, 560; **hazard_frames=0 in all 10 windows of the kit** |
| 7 | `tools/dev/godot --headless --quit-after 120 -- --run=race --course=phase03` | exit 0; `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=metro_phase03` |
| 8 | Grep of the rendered hashes in tests/ | 685b725b88fe0df4 and 46d201c3802864bb in tests/race/test_recorded_scripts.gd:56,60; 2065c226dd4e67a6 and 7b220ce95c8d8d35 in tests/track_generation/test_route_runs.gd:28,30 and tests/app/test_scripted_race_runs.gd:45,46 |

## Session 2 (complete; snapshot 3be541fc1f82eee0e63436e4daff90fd2a51c02c)

| # | Command | Outcome |
|---|---|---|
| 9 | `git diff --stat 62ab5303a268613d829ad441459b218ec9a8dd8d 3be541fc1f82eee0e63436e4daff90fd2a51c02c` | only the session-1 review files, tasks.json, HANDOVER.md and RUN_LOG.jsonl changed: **no builder repair between the two snapshots** |
| 10 | `git ls-tree -r -l 3be541fc...` of 12 key files, then `ls -l` of the same | all 12 sizes equal (route_view_kit.gd 32733, test_route_view.gd 16665, test_route_camera.gd 11413, test_route_visuals.gd 24200, route_pieces.gd 23118, route_lines.gd 7909, route_capture.gd 41954, test_route_capture.gd 7488, follow_camera_model.gd 33958, CAPTURES.md 12057, COMMANDS.md 31339, KNOWN_ISSUES.md 250738); mtimes 03:56-06:26, before review session 1. (`git hash-object` was denied: no approval surface) |
| 11 | `tools/dev/import` | exit 0 |
| 12 | `hazard_probe.gd` (row 6 again) | identical: kept_s=0 on routes 0/1/2 (corners 38/7/3), hazards_ahead 0 everywhere, hazard_frames=0 in all 10 windows |
| 13 | `u05_probe.gd` (row 5 again) | identical: V2 x 0.368..0.591, y 0.564..0.747; racer_out 0; surface_out 0 (margin >= 0.234); cuts 0; steps 0; lanes 3, overshoot 0.0000, rest 0.0002; hazard_out=0/0 in all 32 combinations |
| 14 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/hazard_fixed_probe.gd` (new; fills the two hazard tables IN MEMORY as the kit intends, changes no project file) | exit 0; kept_s 38/7/3; hazards_ahead found 2,2,2,1,0 at s 70,90,160,450,560; every kit window plus a U05 window (main 55-160 m), four sequences, schedules none/race/overdrive: **hazard_frames=91539, hazard_outside=0**; smallest margin 0.0889 (route_safe s_curve = F01 swing), U05 windows 0.1653 to 0.2555. So V7 would hold once measured: the defect is the test, not the camera |
| 15 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=150 tests=1061 failed=0`; `TESTS_DURATION run_msec=59177`; `TESTS_LONG held_back=32 included=0`; `engine_warnings=0`; test_route_view.gd tests=2 596 ms; test_route_visuals.gd 3 tests 649 ms; test_route_camera.gd 6 tests 74 ms; hygiene 4667 ms |
| 16 | `tools/dev/run_tests -- --filter=tests/camera/test_route_view --long` | exit 0; `tests=9 failed=0`; suite 17550 ms; run_msec=26451 |
| 17 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --course=phase03 --script-runs=2 --out=res://development/autonomy/evidence/REV-03-route-visuals-camera/rendered_phase03_runs_rev.jsonl` | exit 0; route_safe finish 3594 fraction 0.5373123040162597 hash 2065c226dd4e67a6 samples 3e1bee605094b788 clean; route_technical 3386 0.3637355731591779 7b220ce95c8d8d35 0d90838da1b35d2a clean (stalled_ticks 2 = fork_ticks 2, bounded by RouteWays.judge); `RACE_RUNS_SUMMARY races=2 clean=2 node_growth=0 dropped_ticks=0`: equal to the headless pins and to the builder's log |
| 18 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=2 --out=res://development/autonomy/evidence/REV-03-route-visuals-camera/rendered_greybox_runs_rev.jsonl` | exit 0; clean_01 3794 685b725b88fe0df4, clean_02 3794 227648e83b2501a1, both clean, dropped 0, nodes 254: equal to the pins (builder's jsonl has all ten at 3794 with the ten pinned hashes) |
| 19 | `tools/dev/godot --headless --quit-after 120 -- --run=race --course=phase03` | exit 0; `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=metro_phase03` |
| 20 | `tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd` | exit 0; `ramp_y=0.574..0.747` equal to `flat_y` at 12 and 18 m/s in the four sequences (KI-067 resolution reproduced) |
| 21 | `file` of 14 capture/sheet PNGs | captures 1920x1080, 1280x720, 2560x1080 (reached); comparison sheets 1920x1284 (2x2, panels 960 wide); contact sheets 1280x1800, 1600x1688, 1600x1070 |

Images opened in session 2 (Read tool): references approved_pitch/page-08.png and 01_player_perspective.png;
captures p01 to p10 at 1920x1080; p01 at 1280x720; uw_p01 at 2560x1080; contact/contact_shots_1280x720.png,
contact/contact_shots_2560x1080.png, contact/contact_sheets_1280x720_2560x1080.png; comparisons
cmp_p01-p02_page-08_1920x1080.png, cmp_p01-p02_01-player-perspective_1920x1080.png, cmp_p01-p02_page-08_2560x1080.png.

## Findings (final, session 2)

1. **ISS-1 major, AC2: the V7 hazard check of tests/camera/route_view_kit.gd is vacuous.** `_prepare_course` line 591
   appends to a copy of the PackedFloat64Array read from `_hazard_s`, so the s tables stay empty (rows 6, 12),
   `hazards_ahead` returns nothing and `_check_view` (test_route_view.gd:268) passes `hazard_outside_frames == 0`
   without measuring; no test asks for `hazard_frames > 0` (test_stable_view.gd:298,318 does on the greybox course).
   Row 14: after a correct fill, V7 holds (91539 hazard frames, 0 outside).
2. **ISS-2 major, AC2: the U05 S-curve (main 60-150 m, docs/TRACK_SEGMENT_GUIDE.md sections 5 and 8) is in no camera
   window.** The window `s_curve` (main 530-640 m) is the F01 swing; TD-063 line 4234 lists the heading knots as "the
   swings of U06 and R04 and the S-curve of 544 to 620 m", omitting U05. Rows 13/14: V2, V5, V7 and V3 lane changes
   would hold there; no committed test shows it.
3. ISS-3 minor, AC4: CAPTURES.md p01 says the five lanes "bend left into the three lanes of the elevated branch" and
   "the main route goes on straight"; data and picture: the main route swings left, the branch runs straight on.
4. ISS-4 minor, AC4: p08 "s-curve" (564.7 m) is the F01 swing; the S-curve capture the task lists is missing (U05);
   p05 says the track "leads into the S-curve" (the F01 swing).
5. ISS-5 minor: no capture shows the branch-preview arrows (markers 158 m and 512 m); their in-engine readability
   (shape, not colour alone: 03) is unverified in a picture.
6. ISS-6 minor: the ten superseded `captures/p0N_*_2560x1080.png` (same sizes as the `uw_` files) are still in the
   snapshot.
7. ISS-7 minor, docs: TD-063 line 4343 "The default run carries three tests of the view suite" (row 15: 2);
   KI-050 impact column still says the placement cut "is test evidence on a synthetic course, not on the course of
   the gate", and its row puts the R04 blocker "at 456 m" (guide line 392 and p09: 470 m).

Verdict: NEEDS_FIX (AC2 and AC4 fail; AC1, AC3, AC5 pass on current evidence).

## Session 3 (re-review after repairs fix1-1 and fix1-2; snapshot 43dacc3135dfd5afacd43ca2573568e4d5a6827a)

| # | Command | Outcome |
|---|---|---|
| 22 | `git diff --stat 43dacc3135dfd5afacd43ca2573568e4d5a6827a` | tracked differences only RUN_LOG.jsonl (+3) and tasks.json; every other entry is an untracked task file (shown as a deletion) |
| 23 | `git log -3 --format=%H%x20%ci%x20%s 43dacc3...` | 43dacc3 snapshot 08:44:11; c02a8e4 fix1-2 complete 08:44:05; 44bf471 fix1-1 complete 08:13:26 |
| 24 | `git diff --stat 3be541fc... 43dacc3...` and the diffs of route_view_kit.gd, test_route_view.gd, route_pieces.gd, course_visuals.gd, follow_camera_model.gd, README.md, test_route_visuals.gd, route_capture.gd, test_route_capture.gd | the repair as described in the handovers: local-array fill of the hazard tables, `hazard_places`, `hazard_states`, U05 window in both lists, `f01_swing`, non-vacuity checks; ramps/landings as pieces; p08 f01-swing, p11 s-curve, p12 branch-preview with the `arrows=` check; follow_camera_model.gd a comment only |
| 25 | `git ls-tree -r -l 43dacc3... -- <13 key files>` and `ls -l` of the same | all 13 sizes equal (route_view_kit 34687, test_route_view 18945, test_route_camera 11413, test_route_visuals 30908, route_pieces 25398, route_lines 7909, route_capture 47436, test_route_capture 10316, route_capture.tscn 185, CAPTURES.md 17786, SUPERSEDED.md 3523, fix1-1 COMMANDS 11504, fix1-2 COMMANDS 6575); mtimes before the snapshot commit. `git hash-object` denied again (no approval surface) |
| 26 | `tools/dev/import` | exit 0 |
| 27 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=150 tests=1061 failed=0`; `TESTS_DURATION run_msec=59243`; `TESTS_HELD files=89 changed=0`; `TESTS_LONG held_back=32 included=0`; `engine_warnings=0`; test_route_view.gd tests=2 (572 ms), test_route_visuals.gd 3 (317 ms), test_route_camera.gd 6 (76 ms), test_route_capture.gd 1 (35 ms) |
| 28 | `tools/dev/run_tests -- --filter=tests/camera/test_route_view --long` | exit 0; `tests=9 failed=0`; `included=7`; suite 21088 ms; run_msec=29863 |
| 29 | `hazard_probe.gd` (rows 6 and 12 again, on the repaired kit) | exit 0; kept_s 38/7/3 = standing proxies; hazards_ahead found 2,2,2,2,1,0 at s 70,90,160,200,450,560; hazard_frames at 1/60 s: route_safe u05_s_curve 371, fork_190 172, merge_454 125, drop_494 125, f01_swing 445; route_technical u05_s_curve 357, fork_190 10, rails 453, merge_454 125, drop_494 108, fork_544 158, merge_620 204 |
| 30 | `u05_probe.gd` (rows 5 and 13 again) | exit 0; U05 window on all four lines, four sequences, none/overdrive: V2 x 0.368..0.591, y 0.564..0.747; racer_out 0; surface_out 0 (margin >= 0.234); **hazard_out 0 of 247 to 1018 measured hazard frames** (margin 0.165 to 0.273); cuts 0; steps 0; 3 lane changes (overshoot 0.0000, rest 0.0002) |
| 31 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --course=phase03 --script-runs=2 --out=res://development/autonomy/evidence/REV-03-route-visuals-camera/rendered_phase03_runs_rev3.jsonl` | exit 0; route_safe 3594 / 0.5373123040162597 / 2065c226dd4e67a6 / samples 3e1bee605094b788 clean; route_technical 3386 / 0.3637355731591779 / 7b220ce95c8d8d35 / 0d90838da1b35d2a clean (stalled_ticks 2 = fork_ticks 2); `RACE_RUNS_SUMMARY races=2 clean=2 not_clean=0 ... node_growth=0 ... dropped_ticks=0` |
| 32 | `tools/dev/godot --headless -s res://tests/camera/launch_view_probe.gd` | exit 0; `ramp_y=0.574..0.747` = `flat_y` at 12 and 18 m/s in the four sequences; rise_share 0.341 to 0.344 (KI-067 holds) |
| 33 | `file` of p11, p12, p08 at three sizes and of the repair's sheets | 1920x1080, 1280x720, 2560x1080 reached; comparison sheets 1920x1284; contact 1920x1440 (1280, 1920) and 2400x1350 (2560) |
| 34 | `ls -l` of captures/, fix1-1 contact/ and comparisons/, and of the ten scripts that affect the pictures | current captures 07:30:06 to 07:31:32, after route_pieces.gd 07:29:19, route_capture.gd 07:29:44, course_visuals.gd 07:26:27; only follow_camera_model.gd changed later (07:40:05, a comment); the 13 superseded files 05:40 to 05:45, listed in captures/SUPERSEDED.md |
| 35 | Read of fix1-1 logs/route_capture_<size>.txt (three sizes) | each `ROUTE_CAPTURE_RESULT shots=12 comparisons=2 saved=14 of=14 failed_checks=0`; p10 `cuts=1`, every other shot `cuts=0`; `share=1.000`; p12 `arrows=5,0`; p05 `arrows=0,5` |
| 36 | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/REV-03-route-visuals-camera/rendered_greybox_runs_rev3.jsonl` (background; no other engine process beside it) | exit 0; see row 37 |
| 37 | `grep -oE` of script, finish_tick, final_hash, clean, dropped_ticks and the summary in the output of row 36 | clean_01 to clean_10 each `finish_tick` 3794 with its pinned hash (tests/race/test_recorded_scripts.gd:56-60: 685b725b88fe0df4, 227648e83b2501a1, 5b161d21d5c9a284, 102edbdc317e58aa, 46a9259ef3be7632, 22256d5bf93a9877, 4830efe1d86adde8, 6f7daae7d591afbd, 70f92251777209ce, 46d201c3802864bb), `clean` true, `dropped_ticks` 0; `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=254 nodes_most=254 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0` |
| 38 | `tools/dev/run_tests -- --filter=tests/capture/test_route_capture --long` | exit 0; `tests=2 failed=0`; `included=1`; suite 2502 ms (the headless fixture plans all twelve shots, checks p11 in the first bend, p08 between the fork and merge of the shortcut, p12 5 to 10 m before the first marker with every arrow of it in the frame) |

Images opened in session 3 (Read tool): captures p11, p12, p01, p05, p08, p09, p10 at 1920x1080; p12 and p11 at
1280x720; uw_p12 and uw_p11 at 2560x1080; ../03-route-visuals-camera-fix1-1/contact/contact_shots_1920x1080.png,
contact_shots_1280x720.png, contact_shots_2560x1080.png; ../03-route-visuals-camera-fix1-1/comparisons/
cmp_p01-p02_page-08_1920x1080.png and cmp_p01-p02_01-player-perspective_1920x1080.png; references
approved_pitch/page-08.png and 01_player_perspective.png.

What was seen: p11 the U05 S-curve (the track bends right ahead and back left beyond, the blocker rows of 102 and
120 m, gate 0, the just-passed 84 m blocker at the bottom right); p12 the five arrows of the first preview, two
white straight single-head arrows on lanes 0-1 and three yellow double-head arrows turned right on lanes 2-4, the
shape difference readable at 1920, 1280 and 2560; p01 the main route swinging left and the branch running straight on
past the yellow divider (the corrected row); p05 the level green ramp deck, the landing marks and the F01 arrows
(yellow turned left on lanes 0-1, white straight on 2-4); p08 the F01 swing with gate 2 and the shortcut walls;
p09/p10 the major hit and the placement beside the blocker, with the level green ramp beyond. Every picture carries
the in-engine TEMPORARY GREYBOX label; HUD in its corners at the three sizes, nothing overlapping.

## Findings (session 3)

ISS-1 to ISS-7 are resolved on current evidence (rows 24 to 38). ISS-6 is resolved by the alternative that review 1
named ("or the duplicates are explicitly marked superseded"): captures/SUPERSEDED.md and CAPTURES.md lines 13-18.
The repair also found and fixed a defect that the review had missed (the ramp of R04 drawn 1.6 m too high), with a
test and a mutation check. Observation, not a defect: the preview arrows turn towards the side on which the branch
lies beside its parent route (CAPTURES.md finding 8); the shape difference that 03 asks for is met.

Verdict (session 3): PASS. AC1 to AC5 pass on current evidence; the visual rows pass as temporary greybox for the
mechanics gate only; final visual acceptance and performance are not this task's (N/A).
