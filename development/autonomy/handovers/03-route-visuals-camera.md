# Handover: 03-route-visuals-camera (end of session 8 at 75 %: captures + CAPTURES.md done)

## FIRST STEPS OF SESSION 9 (exact)
1. Greybox ten-run (COMMANDS.md row 73) was started in the background at the end of session 8 and
   its outcome was NOT read. Read `development/autonomy/evidence/03-route-visuals-camera/
   rendered_greybox_runs.jsonl` with Read: it must hold 10 `RACE_RUN` lines, each finish_tick 3794,
   clean true, hashes as tests/race/test_recorded_scripts.gd (grep its pinned hashes). If the file is
   missing or has fewer than 10 lines, run it again in the background (same command, row 73) and do
   not run another engine command until it reports its end. Write logs/rendered_greybox_runs.txt and
   the outcome into COMMANDS.md row 73.
2. KNOWN_ISSUES still to do: KI-067 row (line ~430) -> RESOLVED (probe log
   logs/ki067_launch_view_probe_session7.txt, row 56: ramp_y 0.574..0.747 = flat_y at 12/18 m/s in
   all 4 sequences) and its register row (~604, "| KI-067 ... | OPEN |"); KI-074 (~435) -> RESOLVED
   (CourseVisuals draws every route via centerline_transform; tests/environment/test_route_visuals.gd;
   captures); KI-077 item (1) answered (drawn, `--course=phase03`, captures) and (8) (p01/p02 show the
   fork and the deck beside the main route; merges only by tests); KI-080 (hygiene 4641 ms in row 61,
   5119/5168 filtered); KI-066 (run_msec 59451 row 61 + final runs); register rows 528 (KI-048 owner
   Phase 08 now), 530 (KI-050 stays OPEN: p10 capture done, no recorded major-hit script). DONE in
   session 8: KI-048, KI-050, KI-051 text updates.
3. Then TECHNICAL_PLAN TD-063 (+ V4 crossing rule, capture clear-view rule), ARCHITECTURE,
   DEVELOPMENT_STATUS, README (`tools/dev/godot -- --course=phase03`), final import + run_tests
   (< 60000) + `--long` once; COMMANDS.md rows 74+.
4. The 10 old non-uw 2560 files (captures/p0N_phase03_<state>_2560x1080.png) were listed in
   delete_files of the session 8 output; if any still exists, list it again at the end.
5. Last edit of session 8: a comment of scripts/capture/route_capture.gd re-wrapped to 98 columns
   (was 102); hygiene NOT re-run after it (an engine run was going): run
   `tools/dev/run_tests -- --filter=tests/hygiene/` early in session 9 (after step 1's run ended).

## STATE ON DISK (session 8)
- Baseline: import exit 0; run_tests exit 1 only hygiene (tests/capture/test_route_capture.gd:12,
  101 columns; re-wrapped; hygiene suite green 5119 ms); run_msec 59451 (150 suites, 1062 tests).
  COMMANDS.md rows for session 8 NOT written yet (start at row 59; list every command below).
- Fixture scripts/capture/route_capture.gd changed this session:
  1. plan keeps first_tick / last_tick per shot (rule window, <= MAX_WAIT_SECONDS 4 s; `closed`);
  2. a shot waits inside its window until `_hiding_proxy()` == -1: segments camera -> centre and the
     8 corners (inset SIGHT_INSET 0.9) of the racer box, tested against every non-pit proxy mesh of
     CourseVisuals (and MeshInstance3D children = roof) in its own coordinates (AABB.intersects_segment);
     `planned["tick"] = max(first_tick, drawn tick)` (p07 shares p02's window); check needs hidden_by -1;
     shot line prints first_tick / last_tick / hidden_by;
  3. label moved to the top centre (anchors 0.25-0.75, offset 4..84, font 17, outline 6, 3 lines),
     as scripts/capture/hud_capture.gd, so it covers no HUD panel;
  4. JUST EDITED, NOT YET RUN: ultrawide file prefix `uw_` (ULTRAWIDE_PREFIX, `_is_ultrawide(size)`,
     VRM 4.3) in `_keep`; sheet uses `_is_ultrawide`. Needs tools/dev/import? no (no new class_name);
     run `tools/dev/run_tests -- --filter=test_route_capture --long` (was green after change 2 with 3
     axis points; corner version not yet re-run headless) and hygiene.
- tests/capture/test_route_capture.gd: LONG test also checks hidden_by == -1 and first<=tick<=last.
- Rendered runs (all exit 0, 12/12 saved, failed_checks 0; logs in evidence logs/):
  route_capture_1920x1080.txt (first run, old fixture: p01 racer hidden by blue overhead sign KI-051,
  p08 legs hidden by red blocker; label over FLOW panel), route_capture_1920x1080_final.txt (third run;
  also notes the second run: 3 axis points, p01 1049 still half hidden), route_capture_1280x720.txt,
  route_capture_2560x1080.txt. Final ticks all sizes: p01 1050 (first 1044, last 1103, s 179.241,
  sliding, just past the sign), p02/p07 1286, p03 1401, p04 1907, p05 2508, p06 2850, p08 3018 (first
  3015), p09 244, p10 316 (cuts 1). 2560: racer_x narrower (e.g. p01 0.514..0.543), same y, horizon 0.269.
- Contact sheets (tools/dev/ffmpeg xstack + scale, folder contact/ with README.md):
  contact_shots_1920x1080.png, contact_shots_1280x720.png, contact_shots_2560x1080.png,
  contact_sheets_1280x720_2560x1080.png. Command form: `tools/dev/ffmpeg -y -i <10 pngs> -filter_complex
  "[0:v]..[9:v]xstack=inputs=10:layout=0_0|w0_0|0_h0|w0_h0|0_h0+h0|w0_h0+h0|0_h0+h0+h0|w0_h0+h0+h0|
  0_h0+h0+h0+h0|w0_h0+h0+h0+h0,scale=1280:1800" -frames:v 1 -update 1 <out>` (2560: scale=1600:1688;
  4 sheets: layout=0_0|w0_0|0_h0|w0_h0,scale=1600:-2).
- OPENED (seen): all 10 first-run 1920 shots + first-run page-08 sheet; final p01, p08 (1920); final
  1920 01-player-perspective sheet; p07 1280x720 full size; all three shot contact sheets; contact of
  the 4 sheets at 1280/2560. NOT opened: final 1920 page-08 sheet (say so, or open it).

## WHAT THE IMAGES SHOW (for CAPTURES.md)
- p01 split: sliding racer (PERFECT SLIDE +30) just beyond the blue overhead sign; ahead the lanes
  bend left into route 1 (fork 190), yellow divider bar, main goes straight; gates (cyan) far ahead.
- p02 elevated: racer on the 3-lane deck (3.2 m) of route 1; main route below at the left with red/blue/
  orange hazards; deck edge wall visible; rail ahead; gates.
- p03 grind: racer 0.8 m up on the white rail 4801 in the middle of the deck; no grind pose/sparks
  (KI-075 item 4). p04 transfer: racer between rails 5801/5802 over the cyan transfer cue strip; gate
  frames and ground lines; p05 drop: racer on the green marked drop deck (lanes 1-3), track beyond lower,
  S-curve far ahead; p06 shortcut: route 2 two lanes between grey-purple narrow walls, red blockers, gate,
  main curving right; p07 F3: thin white centreline/edge lines, proxy wire boxes, green racer box;
  p08 S-curve: racer on the left bend, red blockers of lanes 0-1 in the foreground, gate ahead, shortcut
  walls at the left; p09 major hit: crash pose against the red standing blocker lane 2, speed 000;
  p10 placement: racer standing in lane 1 beside the blocker, speed 003 (KI-050 shown).
- 1280x720: same views, HUD scaled 2/3, label ~11 px but readable. 2560x1080: more sky at both sides,
  HUD at the corners, label at the top centre, nothing overlaps; no environment beside the track.
- Sheets: reference panel (page 8: route diagram MAIN TRACK/SAFE, ROOFTOP/TECHNICAL, SHORTCUT/HIGH RISK;
  ref 01: low close rear camera, big runner ~25 % width, horizon ~35 %, trains, ramp to upper route at
  the left) vs in-engine p01/p02 (racer 3.8 % width, horizon 26.9 %, greybox, empty sky). 2560 sheets
  letterbox the panels and say "Ultrawide window: fitted, a layout check (VRM 4.1)".
- Findings: KI-051 seen on the Phase 03 course (p01 first tick); new: on a curve the camera stands
  outside the bend, so a blocker of the outer lane just passed hides the racer's legs (p08 first ticks)
  -> add to KI-051 (same remedy: fade/art, Phase 04/08). F3 lines 1 px thin at 1280x720.

## DONE AFTER THE CHECKPOINT
- `tools/dev/run_tests -- --filter=test_route_capture --long`: exit 0, tests=2 failed=0, suite 2492 ms
  (corner + uw_ version). 2560 re-run done: 12/12, same lines, files uw_p0N_..._2560x1080.png; log
  logs/route_capture_2560x1080.txt overwritten. delete_files (final output): captures/p01..p10
  _phase03_<state>_2560x1080.png (the 10 old names).
- CAPTURES.md WRITTEN (common fields, how opened, one row per shot, sheets, findings 1-5).
- Rendered Phase 03 runs DONE: exit 0, both equal the pins (log logs/rendered_phase03_runs.txt,
  file rendered_phase03_runs.jsonl; nodes 371 constant, dropped 0).
- Ten greybox runs STARTED IN BACKGROUND (task id bub34vz81; `--run=race --script-runs=10
  --out=res://development/autonomy/evidence/03-route-visuals-camera/rendered_greybox_runs.jsonl`);
  when done read the jsonl (finish_tick 3794, hashes vs tests/race/test_recorded_scripts.gd) and write
  logs/rendered_greybox_runs.txt. No engine command beside it.
- NOW: docs step 4 (KNOWN_ISSUES rows 418 KI-048, 420 KI-050 (stays OPEN: no recorded script makes a
  major hit), 421 KI-051 (curve finding), 430 KI-067 RESOLVED, 435 KI-074 RESOLVED, 438 KI-077 items
  (1)(8), 441 KI-080, 429 KI-066; register rows 528/530/604), then TECHNICAL_PLAN, ARCHITECTURE,
  DEVELOPMENT_STATUS, README, COMMANDS.md rows 59+. V6 long test checks smallest share == 1.0.

## NEXT ACTIONS (in order)
1. (done) `tools/dev/run_tests -- --filter=test_route_capture --long`; then the 2560 re-run:
   `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution 2560x1080 --
   --out-dir=res://development/autonomy/evidence/03-route-visuals-camera/captures
   --cmp-dir=res://development/autonomy/evidence/03-route-visuals-camera/comparisons
   --commit=88965f9+uncommitted` -> files uw_p0N_..._2560x1080.png; overwrite logs/route_capture_
   2560x1080.txt; put the 10 old captures/p*_2560x1080.png into delete_files of the final output;
   re-make contact_shots_2560x1080.png from the uw_ files (quick look only).
2. Write CAPTURES.md (one row per capture, VRM 4.6 fields: file, reference, scene
   res://scenes/capture/route_capture.tscn, commit 88965f9 + uncommitted, seed 20270101, settings,
   camera 7.2/4.5/62/15.5, state, command, what was seen) and COMMANDS.md rows 59+.
3. Rendered runs: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race
   --course=phase03 --script-runs=2 --out=res://development/autonomy/evidence/03-route-visuals-camera/
   rendered_phase03_runs.jsonl` (pins: safe 3594 hash 2065c226dd4e67a6, technical 3386 hash
   7b220ce95c8d8d35) and `--script-runs=10` without --course -> rendered_greybox_runs.jsonl (3794 each,
   hashes as tests/race/test_recorded_scripts.gd). Check the exact flags in scripts/app/ first.
4. Docs: TD-063 in docs/TECHNICAL_PLAN.md (+ V4 crossing rule); KNOWN_ISSUES KI-048 (avoidance share 1.0
   in every shot/frame on the Phase 03 course: no pull-in), KI-050 (p10 capture, cut 1), KI-051 (curve
   finding), KI-067 RESOLVED (log logs/ki067_launch_view_probe_session7.txt), KI-074, KI-077 items
   (1)/(8), KI-080, KI-066 (run_msec), register; ARCHITECTURE, DEVELOPMENT_STATUS, README
   (`tools/dev/godot -- --course=phase03`).
5. Final: `tools/dev/import`, `tools/dev/run_tests` (< 60000; if over, move
   `test_v2_v5_and_v7_hold_on_the_technical_line_at_12_mps_in_frames_of_one_60th` of
   tests/camera/test_route_view.gd into LONG_TESTS), `tools/dev/run_tests -- --long` once.

## KEY FACTS
- Phase 03 course: main 700 m 5 lanes, finish 680, gates 138/365/580. S-curve 544-620. Main up 414-426
  to 3.2, merge route 1 at 454, drop deck lanes 1-3 478-494 (lip 494), landing 494-508. Route 1: 3 lanes,
  fork main 190, deck 3.2 from 38 m, merge -> main 454. Route 2: 2 lanes 64 m, fork 544, merge 620.
  Rails 4801, 5801, 5802; transfer 5851. Standing major blocker M main lane 2 (s_min ~479.2 -> placed at
  469.2). Pins at 60: technical 3386, safe 3594.
- Tools: single wrapper commands; new class_name needs `tools/dev/import`; hygiene 100 columns (tab 4);
  ffmpeg cannot create folders (Write a file first).
