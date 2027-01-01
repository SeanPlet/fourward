# REV-03-route-visuals-camera: reviewer commands, outcomes and findings (session 1, partial)

Reviewer claude-opus-5-5, effort max, 2027-01-01. Snapshot 62ab5303a268613d829ad441459b218ec9a8dd8d (working tree equal
to it except development/autonomy/RUN_LOG.jsonl and tasks.json). HEAD 88965f9.

| # | Command | Outcome |
|---|---|---|
| 1 | `git diff --stat 62ab5303a268613d829ad441459b218ec9a8dd8d` | only RUN_LOG.jsonl and tasks.json differ in the work tree (untracked task files are in the snapshot) |
| 2 | `tools/dev/import` | exit 0 |
| 3 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=150 tests=1061 failed=0`; `TESTS_DURATION run_msec=58914`; `TESTS_LONG held_back=32`; `engine_warnings=0`; test_route_visuals.gd 3 tests 698 ms |
| 4 | `tools/dev/run_tests -- --filter=tests/camera/test_route_view --long` | exit 0; `tests=9 failed=0`; suite 17598 ms |
| 5 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/u05_probe.gd` | exit 0; U05 S-curve (main 55-160 m), lines route_technical, technical_cap, route_safe, route_safe_cap, 4 sequences, with and without Overdrive: V2 x 0.368..0.591, y 0.564..0.747; racer_out 0; surface_out 0 (margin >= 0.234); cuts 0; steps 0; 3 lane changes settle (overshoot 0.0000, rest 0.0002); **hazard_out=0/0 in every line** although U05 has blocker rows at 84, 102 and 120 m |
| 6 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-visuals-camera/hazard_probe.gd` | exit 0; `route=0 standing_proxies=38 kept_s=0 kept_corners=38`, `route=1 7 / 0 / 7`, `route=2 3 / 0 / 3`; `hazards_ahead` found 0 at s 70, 90, 160, 200, 450, 560; **hazard_frames=0 in all 10 windows of the kit** (route_safe fork_190, merge_454, drop_494, s_curve; route_technical fork_190, rails, merge_454, drop_494, fork_544, merge_620) |
| 7 | `tools/dev/godot --headless --quit-after 120 -- --run=race --course=phase03` | exit 0; `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=metro_phase03` |
| 8 | Grep of the rendered hashes in tests/ | 685b725b88fe0df4 and 46d201c3802864bb in tests/race/test_recorded_scripts.gd:56,60; 2065c226dd4e67a6 and 7b220ce95c8d8d35 in tests/track_generation/test_route_runs.gd:28,30 and tests/app/test_scripted_race_runs.gd:45,46 |

## Findings

1. **Major, AC2: the V7 hazard check of tests/camera/route_view_kit.gd is vacuous.** `_prepare_course` does
   `(_hazard_s[proxy.route_id] as PackedFloat64Array).append(proxy.s_min)`: the append goes to a copy of the packed
   array read from the Dictionary, so `_hazard_s` stays empty on every route (row 6) while `_hazard_corners` (an
   `Array`, a reference) fills. `hazards_ahead` therefore never returns a hazard, `hazard_frames` is 0 in every
   window, and `_check_view` passes `hazard_outside_frames == 0` without measuring anything; no test asks for
   `hazard_frames > 0`. "Each hazard ... inside the frame while it is between 27 m and 2 m ahead" (PHASE_01 4.3 V7)
   is not shown on the Phase 03 course at either speed, in any sequence, nor during boost and Overdrive.
2. **Major, AC2: the U05 S-curve is in no camera window.** U05 is main route 60-150 m (docs/TRACK_SEGMENT_GUIDE.md
   section 8; 24 degrees right and back). TECHNICAL_WINDOWS and SAFE_WINDOWS start at 170 m; the window named
   `s_curve` (main 530-640 m) is the swing of the main route beside the F01 shortcut, which TD-063 also calls "the
   S-curve of 544 to 620 m". Row 5 suggests V2/V5 and the surface part of V7 hold there, but no committed test shows
   it, and the hazard part cannot be shown until finding 1 is fixed.
3. Minor, AC4: CAPTURES.md row p01 says the five lanes "bend left into the three lanes of the elevated branch" and
   "the main route goes on straight"; the data (guide, U06) and p02 say the main route swings three lanes to the
   left and the branch runs straight on.
4. Minor, AC4: the capture p08 "s-curve" (564.7 m) shows the F01 swing, not U05; there is no capture of U05.
5. Minor: no capture shows the branch-preview arrows (markers at 158 m and 512 m); their in-engine readability
   (shape, not colour alone: 03) is unverified in a picture.
6. Minor: the ten superseded `captures/p0N_*_2560x1080.png` files (identical sizes to the `uw_` files) are still in
   the snapshot; the builder asked for their deletion.

Images opened (Read tool): captures p01 to p10 at 1920x1080; comparisons cmp_p01-p02_page-08_1920x1080.png and
cmp_p01-p02_01-player-perspective_1920x1080.png; references approved_pitch/page-08.png and 01_player_perspective.png.
Not opened in this session: the 1280x720 and uw_ 2560x1080 captures, the contact sheets, the 1280/2560 comparison
sheets.
