# 03-route-visuals-camera: captures of the Phase 03 course (temporary greybox)

Record of `docs/VISUAL_REFERENCE_MAP.md` section 4.6. **Every picture is temporary greybox** (TD-011 tier A):
the course is drawn from its data by `CourseVisuals`, the racer is the placeholder racer; each picture says so
in-engine ("TEMPORARY GREYBOX: Phase 03 course drawn from data, placeholder racer | not production art").
Valid for mechanics gates only (13 section 3). The comparison sheets are **first greybox evidence only**:
C08 and E02 stay Phase 08 acceptance (VRM rows C08 and E02).

Updated by the repair task 03-route-visuals-camera-fix1-1 (review REV-03-route-visuals-camera, ISS-3 to ISS-6):
twelve shots instead of ten (p11 the U05 S-curve, p12 the first branch preview; p08 is now named for what it
shows, the F01 swing), every picture taken again after the ramp fix of finding 6, the p01 row corrected.

**Superseded files (ISS-6), not evidence:** `captures/p01_phase03_route-split_2560x1080.png` to
`captures/p10_phase03_placement_2560x1080.png` (the ten 2560x1080 files without the `uw_` prefix, written by the
original task before the ultrawide files were named `uw_...`) and the three files of the old state name,
`captures/p08_phase03_s-curve_1920x1080.png`, `..._1280x720.png` and `captures/uw_p08_phase03_s-curve_2560x1080.png`
(replaced by `p08_phase03_f01-swing_*`). The repair hands them to the supervisor for deletion (a worker has no
delete command); while they stay, only the files named in the rows below count.

## Common fields

| Field | Value |
|---|---|
| Scene | `res://scenes/capture/route_capture.tscn` (`scripts/capture/route_capture.gd`): the real application shell `res://scenes/app/game_manager.tscn` with the user argument `--course=phase03`, its real race screen, follow camera, HUD and debug module |
| Commit | HEAD `88965f93fcab` (`88965f9 feat(track): record the G1 route runs ...`) **with the uncommitted changes of this task and of its repair** in files that affect the pictures: `scripts/environment/course_visuals.gd`, `scripts/environment/route_pieces.gd`, `scripts/camera/follow_camera_model.gd`, `scripts/app/*.gd`, `scripts/debug/collision_display.gd`, `scripts/debug/route_lines.gd`, `scripts/capture/route_capture.gd` (labels say `88965f9+uncommitted`) |
| Seed | 20270101 (the seed of the recorded scripts `resources/maps/phase03_scripts/route_technical.tres` and `route_safe.tres`; the placement race takes the seed, slot and speed of `route_safe` without a press) |
| Settings | Requested and reached root viewport 1920x1080, 1280x720 and 2560x1080 (`size=` in the result line of each run), windowed, project default quality, effects on, Forward+ on D3D12 (`driver=d3d12 method=forward_plus`), NVIDIA GeForce RTX 3080 Ti, Godot v4.8.stable.steam.6b1d9928d, 60 ticks/s; stretch `canvas_items` / `expand` (at 1280x720 the HUD and the label are scaled by 2/3; at 2560x1080 the canvas is 2560 wide) |
| Camera and lighting | Follow camera of the game, 7.2 m behind, 4.5 m above, vertical FOV 62.0, pitch 15.5 down (MASTER 6 starting ranges); the greybox sky and sun of the race screen (no Metro lighting yet) |
| Game state | Fixture passes: 0 `route_technical`, 1 `route_safe` (the committed scripts of task 03-route-runs, played tick by tick on the real screen), 2 placement (the racer restored 10 m before the standing major blocker of R04 in lane 2, no press). Each shot is the first tick of its rule at which no drawn hazard box lies on a line of sight from the camera to the centre and the eight corners (inset 0.9) of the racer box (`hidden_by=-1`), at most 4 s after the first tick of the rule (`first_tick`, `last_tick` in the logs) |
| Commands | `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution <W>x<H> -- --out-dir=res://development/autonomy/evidence/03-route-visuals-camera/captures --cmp-dir=res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/comparisons --commit=88965f9+uncommitted` for 1920x1080, 1280x720 and 2560x1080 (repair session 2, 2027-01-01; rows 20 to 22 of `../03-route-visuals-camera-fix1-1/COMMANDS.md`); each exit 0, `shots=12 comparisons=2 saved=14 of=14 failed_checks=0`; logs `../03-route-visuals-camera-fix1-1/logs/route_capture_<W>x<H>.txt` |
| Files | `captures/<id>_phase03_<state>_1920x1080.png`, `..._1280x720.png`, and the ultrawide layout check `captures/uw_<id>_phase03_<state>_2560x1080.png` (VRM 4.1 and 4.3); sheets `../03-route-visuals-camera-fix1-1/comparisons/cmp_p01-p02_<reference>_<W>x<H>.png`; contact sheets (views only) in `../03-route-visuals-camera-fix1-1/contact/`. The folders `comparisons/` and `contact/` beside this file hold the sheets of the original task (ten shots, before the ramp fix); the sheets of the repair replace them |

## How the pictures were opened

- Repair session 1 (before the ramp fix; same ticks): p12, p11 and p01 at 1920x1080 at full size.
- Repair session 2 (the final files): p05 at 1920x1080 at full size before the ramp fix, with the enlarged crop
  `../03-route-visuals-camera-fix1-1/crops/crop_p05_beyond-lip_1920x1080.png` (finding 6), and again after it;
  then all twelve shots of each size through `../03-route-visuals-camera-fix1-1/contact/contact_shots_1920x1080.png`,
  `contact_shots_1280x720.png` and `contact_shots_2560x1080.png`, and the four 1280x720 and 2560x1080 sheets through
  `contact_sheets_1280x720_2560x1080.png`.
- Repair session 3: the two 1920x1080 sheets of the repair at full size
  (`../03-route-visuals-camera-fix1-1/comparisons/cmp_p01-p02_page-08_1920x1080.png` and
  `cmp_p01-p02_01-player-perspective_1920x1080.png`): both headers, the REFERENCE and IN-ENGINE labels, the notes
  with the measured framing, p01 (the main route swinging left past the yellow divider, the branch straight on)
  and p02 (the deck) as the rows below describe.
- The original task opened every earlier shot at full size at 1920x1080 (the rows below say where a picture
  changed since).

## One row per shot (the three sizes of a shot show the same tick)

| Id / state | Tick (first) | What the picture shows (seen) | Differences to the references |
|---|---|---|---|
| p01 route-split (C08) | 1050 (1044) | Technical line, route 0 at 179.2 m, lane 3 (lateral 2.2): the racer is sliding (PERFECT SLIDE +30 FLOW callout), fully visible just beyond the blue overhead sign whose top edge fills the bottom centre. Ahead, at the fork (190 m), the **main route swings three lanes to the left** with its red blockers, and the **elevated branch runs straight on** at the right, past the yellow divider between the two routes, and climbs to its deck far ahead (as the data says: docs/TRACK_SEGMENT_GUIDE.md, U06). Red and blue hazards and cyan gate frames in the distance. 2560x1080 adds a second blue sign at the bottom left and open sky at both sides | Page 8 shows the branch choice as a diagram (MAIN TRACK / SAFE, ROOFTOP / TECHNICAL, SHORTCUT / HIGH RISK) and a picture of track between trains; the greybox shows the real split from behind the racer with lane lines and a divider, no signage, no trains, no city. Ref 01 has a lower, closer camera (the runner is about a quarter of the width, the horizon lower), an upper route reached by a ramp at the left and a train at the right; in-engine the racer takes x 51.9 to 55.7 % and the horizon lies at 26.9 % |
| p02 elevated-branch (E02) | 1286 (1286) | Route 1 at 40.0 m, on the deck 3.2 m up: the racer runs in the middle lane of the three deck lanes; the main route lies below at the left with its red blockers, blue signs and orange barricades, separated by the darker side face of the deck; the white rail 4801 starts ahead in the middle lane; gates far ahead | Page 8: "ROOFTOP / TECHNICAL ... jumps, rails and aerial tricks": the greybox shows the height difference and the rail, not rooftops or a skyline. Ref 01's upper route is a curved pink ramp with arches; here a flat grey deck beside the main route (the room between routes of KI-077 item 8 is visible: the deck lies beside, not over, the main lanes) |
| p03 rail-grind | 1401 (1401) | Route 1 at 63.0 m on rail 4801, 0.8 m above the deck (shadow offset to the right): the racer stands upright on the white bar of the rail in the middle lane; the rail runs on straight ahead | No grind pose, lean or sparks (KI-075 item 4); page 8 names rails as the technical route; ref 01 has no rail in view |
| p04 rail-transfer | 1907 (1907) | Route 1 at 167.8 m (lateral -1.98), in the transfer 5851 from rail 5801 towards 5802, falling: the cyan transfer cue strip lies on the deck under the racer between the two white rails; cyan gate frames cross both routes with gate lines on the ground | No reference shows a transfer; the cue is a greybox colour strip, not art |
| p05 drop | 2508 (2508) | Route 0 at 488.1 m, lane 1 (lateral -2.2), 2.03 m above the falling route surface on the green ramp of the marked drop of R04 (lanes 1 to 3, lip at 494 m). **After the ramp fix** the ramp is the level deck of the data (the surface under it falls 3.2 m while the ramp rises by as much) and the racer's feet stand on it; beyond the lip lie the pale green landing markings of lanes 1 to 3 and the five arrows of the F01 preview (marker 512 m): two yellow arrows with two heads turned left on lanes 0 and 1 (the lanes that the fork takes to the shortcut) and three white straight arrows with one head on lanes 2 to 4; further on the F01 fork, the walls of the shortcut at the left, the F01 swing to the right, gate 2 and red blockers. Before the fix the drawn lip stood 1.6 m too high and hid the arrows (finding 6) | Ref 01 shows height changes with ramps and arches; here one flat green deck and a lower track, no supports in view from this angle |
| p06 risky-shortcut | 2850 (2850) | Route 2 at 16.1 m (lane 1, lateral 1.1): two lanes between the grey-purple narrow walls, red blockers in both lanes, a cyan gate across the shortcut; the main route curves away at the right with its own gate | Page 8: "SHORTCUT / HIGH RISK ... tighter routes and breakables": tight walls and blockers are there, breakables and industrial dressing are not |
| p07 route-display (F3, MASTER 15) | 1286 (1286) | Same moment as p02 with the debug route display on: thin white lines on the route centrelines and edges, wire boxes round every proxy (cyan, yellow, red) and the green box of the racer; at 1280x720 the lines are one pixel wide and faint | Debug view; no reference |
| p08 f01-swing | 3018 (3015) | Safe line, route 0 at 564.7 m, lane 2 (lateral 0): in the **F01 swing** (the main route swings out to the right and back between the fork at 544 m and the merge at 620 m); at this place the heading is at its right peak and the road ahead bends to the left; two red blockers that the racer has just passed fill the bottom left, the cyan frame of gate 2 with its ground line spans the road ahead, the walls of the shortcut lie at the left | Ref 01 has a curving track between trains; the greybox curve is readable from the lane lines and the edges only |
| p09 major-hit | 244 (244) | Placement race, route 0 at 469.2 m, lane 2: the racer in the crash pose against the red standing major blocker, speed 000; beyond it the green ramp of the drop, since the ramp fix a level deck that continues the terrace over lanes 1 to 3, and the course beyond | No reference; the racer stays in view in front of the blocker |
| p10 placement (KI-050) | 316 (316) | The racer stands up in lane 1 (lateral -2.2) beside the blocker, speed 003: the safe placement after the major hit on the course of the gate; the level green ramp ahead. The camera cut once on the way to this shot (`cuts=1`) and never on the way to any other | No reference |
| p11 s-curve (U05) | 645 (645) | Safe line, route 0 at 90.1 m, lane 1 (lateral -2.2): in the **U05 S-curve** (heading knots at 75, 105 and 135 m: 0, 24 degrees to the right, 0): the track bends to the right ahead and back to the left beyond; the red blockers of the 102 m row (lanes 1 and 3) and of the 120 m row (lanes 0 and 2) stand ahead, the cyan frame of gate 0 at 138 m beyond them; the blocker of lane 2 of the 84 m row, just passed, shows at the bottom right; the signs of U06 far at the top left | Ref 01 has a curving track between trains; here the S-curve is read from the lane lines, the edges and the rows of blockers that follow it |
| p12 branch-preview (C08) | 898 (898) | Technical line, route 0 at 148.1 m, lane 3 (lateral 2.2), 54 km/h: 8 to 13 m ahead the five arrows of the first branch preview (marker 158 m, fork 190 m), each wholly in the picture (`arrows=5,0`): two white straight arrows with one head on lanes 0 and 1 (they stay on the main route) and three yellow arrows with two heads turned to the right on lanes 2 to 4 (the fork takes them to the elevated branch). **The shape difference reads at all three sizes**: one head against two heads, straight against turned; the colour is a second cue, not the only one (03). Far ahead the main route bends left at the fork, blue signs at 174 m. The yellow double streak on the ground behind the racer is the flat trail of the racer's effects (yellow is the colour of a tier 3 action or an Overdrive in `RacerEffectsConfig`), not course data | Page 8 names the branches in a diagram and by signage; the greybox marks the choice on the track itself, with no sign art. Ref 01 shows no arrows on the track |

## Comparison sheets

| File | Reference and part compared | What was seen |
|---|---|---|
| `../03-route-visuals-camera-fix1-1/comparisons/cmp_p01-p02_page-08_<W>x<H>.png` (3 sizes) | `references/approved_pitch/page-08.png`, whole page (1200x675) beside p01 and p02; compared: its route diagram and the track picture | Reference panel top left, p01 top right, notes with the measured framing (racer x and y in %, horizon 26.9 % computed from the camera) bottom left, p02 bottom right; labels `REFERENCE (concept art, not in-engine): page-08.png` and `IN-ENGINE: 03-route-visuals-camera p0N 88965f9+uncommitted <W>x<H> seed 20270101`; header "FIRST GREYBOX EVIDENCE ONLY ... C08 and E02 stay Phase 08 acceptance". At 2560x1080 the in-engine panels are letterboxed and the header adds "Ultrawide window: fitted, a layout check (VRM 4.1)" (seen at all three sizes; 1920x1080 in repair session 3) |
| `../03-route-visuals-camera-fix1-1/comparisons/cmp_p01-p02_01-player-perspective_<W>x<H>.png` (3 sizes) | `references/01_player_perspective.png` (historical, second opinion for branch readability) | Same layout. Differences: the reference camera is lower and closer with a large runner, warm neon city, trains, a crowd of rivals and a boost trail; the greybox shows the same route vocabulary (a split, an upper route) with a small racer, more track ahead and an empty sky |

## Findings

1. **KI-051 on the Phase 03 course.** At the first tick of the split rule (1044, 178.0 m) the blue overhead sign
   hid the sliding racer completely; the racer was fully seen 6 ticks later. The fixture waits for a clear view
   and records it (`first_tick`, `hidden_by`).
2. **A case of the same kind on a curve.** At the first tick of the F01 swing rule (3015, 564.1 m) a red blocker
   of an outer lane just passed hid the racer's legs: on a bend the camera stands behind the racer along its
   heading, outside the bend, so the line of sight crosses the lane beside the racer. Seen for 3 ticks. Hazards
   have no camera collider on purpose (TD-038 item 6); the remedy is that of KI-051 (hazard art or a fade).
3. The label covers no HUD panel at any of the three sizes (it sits at the top centre, as in
   `scripts/capture/hud_capture.gd`).
4. At 2560x1080 the HUD stays in its corners and nothing overlaps; both sides show empty sky: the greybox has no
   scenery beside the track (Phase 08). The F3 lines are thin at 1280x720 (one pixel).
5. The collision avoidance never acted in any shot (`share=1.000` in every line; KI-048).
6. **The ramp of the marked drop was drawn 1.6 m too high at its lip (found and fixed in the repair).** In p05
   the far edge of the green ramp lay at about y 495 px, where the lip of the level deck of the data should lie
   at about 599 px, and no arrow of the F01 preview showed beyond it (enlarged crop). Cause: `CourseVisuals`
   stood each wedge, a prism, on the level frame of the middle of the ramp; the ramp of R04 lies on a surface
   that falls 3.2 m, and `LaunchRamp.surface_height` is a height above that surface, so the movement runs on a
   level deck at 3.2 m while the drawn top rose from 1.6 to 4.8 m (the racer 0.4 m inside it at the shot). On a
   course of `RoutePieces` the ramps and the landing markings are now pieces that follow their route
   (`RoutePieces.BATCH_RAMPS`, `BATCH_LANDINGS`); `tests/environment/test_route_visuals.gd` checks them against
   the launch data and checks the level deck in the world (the old geometry fails it: "top 1.6000 m at the start
   and 4.8000 m at the lip", COMMANDS.md row 18 of the repair).
7. `arrows=` in the shot lines counts arrows by projection (wholly in the frame, at most 40 m deep); it does not
   test whether something hides an arrow: before the fix p05 counted the five F01 arrows that the ramp hid. The
   pictures are the judge; after the fix p05 and p12 show their arrows.
8. An arrow of a lane that a fork takes turns to the side on which the branch lies beside its parent route
   (`RoutePieces.branch_side`, 20 m after the fork): at U06 the arrows of lanes 2 to 4 turn right, although in the
   world the branch runs straight on and the main route swings left; at F01 the arrows of lanes 0 and 1 turn left
   (the shortcut runs straight on, the main route swings right). The shapes differ as 03 asks; whether players
   read the turn as meant is for the art pass and playtests (Phase 08), not a change here.
