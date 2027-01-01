# 03-route-visuals-camera: captures of the Phase 03 course (temporary greybox)

Record of `docs/VISUAL_REFERENCE_MAP.md` section 4.6. **Every picture is temporary greybox** (TD-011 tier A):
the course is drawn from its data by `CourseVisuals`, the racer is the placeholder racer; each picture says so
in-engine ("TEMPORARY GREYBOX: Phase 03 course drawn from data, placeholder racer | not production art").
Valid for mechanics gates only (13 section 3). The comparison sheets are **first greybox evidence only**:
C08 and E02 stay Phase 08 acceptance (VRM rows C08 and E02).

## Common fields

| Field | Value |
|---|---|
| Scene | `res://scenes/capture/route_capture.tscn` (`scripts/capture/route_capture.gd`): the real application shell `res://scenes/app/game_manager.tscn` with the user argument `--course=phase03`, its real race screen, follow camera, HUD and debug module |
| Commit | HEAD `88965f93fcab` (`git log`: `88965f9 feat(track): record the G1 route runs ...`) **with uncommitted changes of this task** in files that affect the pictures: `scripts/environment/course_visuals.gd`, `scripts/environment/route_pieces.gd`, `scripts/camera/follow_camera_model.gd`, `scripts/app/*.gd`, `scripts/debug/collision_display.gd`, `scripts/debug/route_lines.gd`, `scripts/capture/route_capture.gd` (labels say `88965f9+uncommitted`) |
| Seed | 20270101 (the seed of the recorded scripts `resources/maps/phase03_scripts/route_technical.tres` and `route_safe.tres`; the placement race takes the seed, slot and speed of `route_safe` without a press) |
| Settings | Requested and reached root viewport 1920x1080, 1280x720 and 2560x1080 (`size=` in the result line of each run), windowed, project default quality, effects on, Forward+ on D3D12 (`driver=d3d12 method=forward_plus`), NVIDIA GeForce RTX 3080 Ti, Godot v4.8.stable.steam.6b1d9928d, 60 ticks/s; stretch `canvas_items` / `expand` (at 1280x720 the HUD and the label are scaled by 2/3; at 2560x1080 the canvas is 2560 wide) |
| Camera and lighting | Follow camera of the game, 7.2 m behind, 4.5 m above, vertical FOV 62.0, pitch 15.5 down (MASTER 6 starting ranges); the greybox sky and sun of the race screen (no Metro lighting yet) |
| Game state | Fixture passes: 0 `route_technical`, 1 `route_safe` (the committed scripts of task 03-route-runs, played tick by tick on the real screen), 2 placement (the racer restored 10 m before the standing major blocker of R04 in lane 2, no press). Each shot is the first tick of its rule at which no drawn hazard box lies on a line of sight from the camera to the centre and the eight corners (inset 0.9) of the racer box (`hidden_by=-1`), at most 4 s after the first tick of the rule (`first_tick`, `last_tick` in the logs) |
| Commands | `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution <W>x<H> -- --out-dir=res://development/autonomy/evidence/03-route-visuals-camera/captures --cmp-dir=res://development/autonomy/evidence/03-route-visuals-camera/comparisons --commit=88965f9+uncommitted` for 1920x1080, 1280x720, 2560x1080 (session 8, 2027-01-01); each exit 0, `saved=12 of=12 failed_checks=0`; logs `logs/route_capture_1920x1080_final.txt`, `logs/route_capture_1280x720.txt`, `logs/route_capture_2560x1080.txt` |
| Files | `captures/<id>_phase03_<state>_1920x1080.png`, `..._1280x720.png`, and the ultrawide layout check `captures/uw_<id>_phase03_<state>_2560x1080.png` (VRM 4.1 and 4.3); sheets `comparisons/cmp_p01-p02_<reference>_<W>x<H>.png`; contact sheets (views only) in `contact/` |

## How the pictures were opened

- 1920x1080: every shot was opened at full size in the first run of the session (`logs/route_capture_1920x1080.txt`);
  p01 and p08 again at full size in the final run (the only shots whose tick changed), and all ten final files
  through `contact/contact_shots_1920x1080.png`. The sheet for `01_player_perspective.png` was opened at full size
  in its final form; the page 8 sheet at full size in its first form (p01 at tick 1044) and, in session 9, in its
  final form: the page top left, p01 at tick 1050 top right (the sliding racer whole above the blue sign, the
  lanes bending left into route 1 behind the yellow divider), the notes bottom left, p02 at tick 1286 bottom right
  (the racer on the deck, the red blockers of the main route lower at the left), the two header lines, the in-engine
  label at the top centre of each panel and no HUD panel covered.
- 1280x720: all ten through `contact/contact_shots_1280x720.png`, p07 at full size; both sheets through
  `contact/contact_sheets_1280x720_2560x1080.png`.
- 2560x1080: all ten through `contact/contact_shots_2560x1080.png` (made first from the same run's files before
  the `uw_` renaming, identical ticks and measures; `logs/route_capture_2560x1080.txt`); both sheets through
  the contact sheet of the sheets.

## One row per shot (the three sizes of a shot show the same tick)

| Id / state | Tick (first) | What the picture shows (seen) | Differences to the references |
|---|---|---|---|
| p01 route-split (C08) | 1050 (1044) | Route 0 at 179.2 m, lane 4 (lateral 2.2): the racer is sliding (PERFECT SLIDE +30 FLOW callout), fully visible just beyond the blue overhead sign whose top edge fills the bottom centre; ahead the five lanes bend left into the three lanes of the elevated branch at the fork (190 m), a yellow divider bar lies between the two routes, the main route goes on straight; red and blue hazards and cyan gate frames in the distance. 2560x1080 adds a second blue sign at the bottom left and open sky at both sides | Page 8 shows the branch choice as a diagram (MAIN TRACK / SAFE, ROOFTOP / TECHNICAL, SHORTCUT / HIGH RISK) and a picture of track between trains; the greybox shows the real split from behind the racer with lane lines and a divider, no signage, no trains, no city. Ref 01 has a lower, closer camera (the runner is about a quarter of the width, the horizon lower), an upper route reached by a ramp at the left and a train at the right; in-engine the racer takes x 51.9 to 55.7 % and the horizon lies at 26.9 % |
| p02 elevated-branch (E02) | 1286 (1286) | Route 1 at 40.0 m, on the deck 3.2 m up: the racer runs in the middle lane of the three deck lanes; the main route lies below at the left with its red blockers, blue signs and orange barricades, separated by the darker side face of the deck; the white rail 4801 starts ahead in the middle lane; gates far ahead | Page 8: "ROOFTOP / TECHNICAL ... jumps, rails and aerial tricks": the greybox shows the height difference and the rail, not rooftops or a skyline. Ref 01's upper route is a curved pink ramp with arches; here a flat grey deck beside the main route (the room between routes of KI-077 item 8 is visible: the deck lies beside, not over, the main lanes) |
| p03 rail-grind | 1401 (1401) | Route 1 at 63.0 m on rail 4801, 0.8 m above the deck (shadow offset to the right): the racer stands upright on the white bar of the rail in the middle lane; the rail runs on straight ahead | No grind pose, lean or sparks (KI-075 item 4); page 8 names rails as the technical route; ref 01 has no rail in view |
| p04 rail-transfer | 1907 (1907) | Route 1 at 167.8 m (lateral -1.98), in the transfer 5851 from rail 5801 towards 5802, falling: the cyan transfer cue strip lies on the deck under the racer between the two white rails; cyan gate frames cross both routes with gate lines on the ground | No reference shows a transfer; the cue is a greybox colour strip, not art |
| p05 drop | 2508 (2508) | Route 0 at 488.1 m, lateral -2.2, 2.03 m up on the green marked drop deck (lanes 1 to 3, lip at 494 m): the deck ends ahead, the track beyond lies lower and leads into the S-curve; gates and hazards far ahead | Ref 01 shows height changes with ramps and arches; here one flat green deck and a lower track, no supports in view from this angle |
| p06 risky-shortcut | 2850 (2850) | Route 2 at 16.1 m (lateral 1.1): two lanes between the grey-purple narrow walls, red blockers in both lanes, a cyan gate across the shortcut; the main route curves away at the right with its own gate | Page 8: "SHORTCUT / HIGH RISK ... tighter routes and breakables": tight walls and blockers are there, breakables and industrial dressing are not |
| p07 route-display (F3, MASTER 15) | 1286 (1286) | Same moment as p02 with the debug route display on: thin white lines on the route centrelines and edges, wire boxes round every proxy (cyan, yellow, red) and the green box of the racer; at 1280x720 the lines are one pixel wide and faint | Debug view; no reference |
| p08 s-curve | 3018 (3015) | Safe line, route 0 at 564.7 m, centre lane: the racer runs into the left bend of the S-curve (544 to 620 m), red blockers of lanes 0 and 1 stand in the foreground at the left, a cyan gate with its ground line spans the road ahead, the walls of the shortcut lie at the left | Ref 01 has a curving track between trains; the greybox curve is readable from the lane lines and the edges only |
| p09 major-hit | 244 (244) | Placement race, route 0 at 469.2 m, lane 2: the racer in the crash pose against the red standing major blocker, speed 000; the green drop deck and the course beyond | No reference; the racer stays in view in front of the blocker |
| p10 placement (KI-050) | 316 (316) | The racer stands up in lane 1 (lateral -2.2) beside the blocker, speed 003: the safe placement after the major hit on the course of the gate; the camera cut once on the way to this shot (`cuts=1`) and never on the way to any other | No reference |

## Comparison sheets

| File | Reference and part compared | What was seen |
|---|---|---|
| `comparisons/cmp_p01-p02_page-08_<W>x<H>.png` (3 sizes) | `references/approved_pitch/page-08.png`, whole page (1200x675) beside p01 and p02; compared: its route diagram and the track picture | Reference panel top left, p01 top right, notes with the measured framing (racer x and y in %, horizon 26.9 % computed from the camera) bottom left, p02 bottom right; labels `REFERENCE (concept art, not in-engine): page-08.png` and `IN-ENGINE: 03-route-visuals-camera p0N 88965f9+uncommitted <W>x<H> seed 20270101`; header "FIRST GREYBOX EVIDENCE ONLY ... C08 and E02 stay Phase 08 acceptance". At 2560x1080 the in-engine panels are letterboxed and the header adds "Ultrawide window: fitted, a layout check (VRM 4.1)" |
| `comparisons/cmp_p01-p02_01-player-perspective_<W>x<H>.png` (3 sizes) | `references/01_player_perspective.png` (historical, second opinion for branch readability) | Same layout. Differences: the reference camera is lower and closer with a large runner, warm neon city, trains, crowd of rivals and a boost trail; the greybox shows the same route vocabulary (a split, an upper route) with a small racer, more track ahead and an empty sky |

## Findings

1. **KI-051 on the Phase 03 course.** At the first tick of the split rule (1044, 178.0 m) the blue overhead sign
   hid the sliding racer completely (first run, `logs/route_capture_1920x1080.txt`); the racer was fully seen
   6 ticks later. The fixture now waits for a clear view and records it (`first_tick`, `hidden_by`).
2. **A new case of the same kind on a curve.** At the first tick of the S-curve rule (3015, 564.1 m) a red
   blocker of an outer lane just passed hid the racer's legs: on a bend the camera stands behind the racer along
   its heading, outside the bend, so the line of sight crosses the lane beside the racer. Seen for 3 ticks.
   Hazards have no camera collider on purpose (TD-038 item 6); the remedy is that of KI-051 (hazard art or a
   fade), recorded there.
3. The label of the first run covered the READY / COMBO line of the FLOW panel; it now sits at the top centre
   (as `scripts/capture/hud_capture.gd`) and covers no HUD panel at any of the three sizes.
4. At 2560x1080 the HUD stays in its corners and nothing overlaps; both sides show empty sky: the greybox has no
   scenery beside the track (Phase 08). The F3 lines are thin at 1280x720 (one pixel).
5. The collision avoidance never acted in any shot (`share=1.000` in every line; KI-048).
