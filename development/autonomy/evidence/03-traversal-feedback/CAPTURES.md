# 03-traversal-feedback: captures and comparison sheets

Every picture here is a real in-engine capture made by the fixtures of this folder through `tools/dev/capture`
(D3D12 12_0, Forward+, NVIDIA GeForce RTX 3080 Ti, Godot v4.8.stable.steam.6b1d9928d, windowed; the size asked was
the size reached in every run: each `TRAVERSAL_SAVED` / `EFFECTS_CAPTURE` line reports the image size). Commit:
HEAD `6eeceea` with the uncommitted changes of this task in the files that draw them (scripts/racers, scripts/ui,
scripts/app, resources/ui, assets/effects). Every picture was opened and read by the worker who made it (session 5
for the traversal pictures and the sheets, sessions 2 to 4 and again session 5 for the Phase 02 effect states).
**Temporary assets:** greybox course, placeholder racer, temporary effect shapes and HUD art; each traversal picture
carries the in-engine label "PROTOTYPE | TEMPORARY GREYBOX, PLACEHOLDER RACERS | task 03-traversal-feedback: <shot> |
mechanics evidence only, not production art". Valid for mechanics gates only (13 section 3).

**Retake (task `03-traversal-feedback-fix1-1`, session 2, 2027-01-01).** The three `rail_transfer.png` pictures and
the six comparison sheets were made again after the repair of ISSUE-1 of review REV-03-traversal-feedback (each
callout shows the FLOW of its own grant; the first pictures showed "GRIND +30 FLOW" over a bare "RAIL TRANSFER").
Same device, engine and HEAD `6eeceea` with the uncommitted changes of both tasks; the retaken pictures carry the
label "... task 03-traversal-feedback (retaken by 03-traversal-feedback-fix1-1): rail_transfer ...". Commands and
full output: `development/autonomy/evidence/03-traversal-feedback-fix1-1/capture_rail_transfer_log.txt`. Every
retaken picture and sheet was opened and read by that worker.

## 1. Traversal feedback captures (`captures/traversal_<W>x<H>/`)

Fixture: `capture_traversal.gd` (this folder). Scene: the real shell `res://scenes/app/game_manager.tscn` with
`--course=phase03` (course `metro_phase03`), its real race screen and HUD. Camera: the follow camera of the game
(`resources/camera/follow_camera_config.tres`: 7.2 m behind, 4.5 m above, vertical FOV 62 degrees, pitched 15.5
degrees down). Light: the race screen's sun (rotation -52, -38 degrees, shadows to 160 m) and flat sky colour
(0.56, 0.69, 0.84), ambient 0.55. Effects setting: normal (no reduced effects, no reduced motion). Moments: fixed
ticks, stepped tick by tick (no wall-clock dependence).

Commands (session 5, each exit 0, `TRAVERSAL_CAPTURE_DONE ... saved=5`; `COMMANDS.md` 5.3):
`tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/capture_traversal.gd --resolution 1920x1080 -- --size=1920x1080`
and the same with `1280x720` and `2560x1080`.

| Shot (file) | Game state (identical at the three sizes) | Seed |
|---|---|---|
| `route_transition.png` | Committed script `route_technical` at 60 Hz, tick 1137, 6 ticks after the confirmed perfect route transition of the U06 technical connector: route 1, s 7.34 m, grounded; callout "ROUTE TRANSITION +40 FLOW" | 20270101 (the script's race seed) |
| `grind.png` | Same race, tick 1430, the 40th tick on the first rail: GRINDING on rail 4801 (route 1, s 69.43), drawn roll -8.60 degrees; no callout yet | 20270101 |
| `grind_callout.png` | Same race, tick 1633, 6 ticks after the confirmed grind grant: route 1, s 113.04, grounded; "GRIND +10 FLOW" | 20270101 |
| `rail_transfer.png` (retaken by `03-traversal-feedback-fix1-1`) | Same race, tick 1922, 6 ticks after the confirmed rail transfer: GRINDING on rail 5802 (route 1, s 170.86); "GRIND +10 FLOW" above "RAIL TRANSFER +20 FLOW": the grind of the rail left and the transfer, paid in one tick as two reward groups, each with the FLOW of its own grant (TD-064 item 1) | 20270101 |
| `draft.png` | Second race (race 2) of two racers on the same Phase 03 course with the shell's rules and tunables: both placed in lane 2 of route 0 on the first stretch without an obstacle in lane 2, a rail of lane 2 or a connector leaving route 0 (local racer at s 35 m, rival VEX at 40 m, same speed), tick 120 after placement: s 59.00, `draft_shown=true`, `draft_ticks=120`, FLOW 4 / 100 from draft points | 20261224 (`RaceScreen.LOCAL_RACE_SEED`) |

What was seen (all three sizes):

- **route_transition** — The racer on route 1 just past the fork: the yellow divider between the routes and the
  lanes splitting away. Bottom left, above the FLOW panel (FLOW ×3, 65 / 100, BOOST, COMBO 6), the callout
  ROUTE TRANSITION +40 FLOW with its cyan corner mark. The centre is free; boost streaks behind the shoes.
- **grind** — The racer on the rail (white greybox bar on posts), leaning to its right (roll -8.6 degrees), pink star
  grind sparks at the shoes and behind along the rail, the cyan boost streaks, FLOW ×3 25 / 100 BOOST COMBO 6. No
  callout (the grind is paid at its clean exit).
- **grind_callout** — The racer back on the ground after the first rail, upright (roll -0.52 degrees), the callout
  GRIND +10 FLOW with its purple climbing bar above the FLOW panel (FLOW ×1, 35 / 100, COMBO 1).
- **rail_transfer** (retaken) — The racer on the second rail after the transfer under the cyan gantry, the transfer
  cue (cyan marking between the lanes) and the rail; two callouts stacked above the FLOW panel (FLOW ×2, 25 / 100,
  BOOST, COMBO 3): GRIND +10 FLOW (purple climbing bar) and, the newest at the bottom, RAIL TRANSFER +20 FLOW (two
  purple bars). Sparks at the shoes. The same at the three sizes.
- **draft** — RACE 2, 2ND / 2 with VEX first in the standings, the local racer running in lane 2, FLOW 4 / 100, and
  the small "// DRAFT" plate at the bottom edge right of the FLOW panel, outside the centre corridor. The rival is
  not drawn: the race screen draws the local racer only (rivals are drawn in the world from Phase 07).
- **Layout at the sizes.** At 1280x720 the HUD scales with the height and keeps its corners. At 2560x1080 (the
  ultrawide layout check, VISUAL_REFERENCE_MAP 4.1) the panels stay in their corners, the callouts and the plate
  stay at the left beside the FLOW panel, nothing clips or overlaps, and the centre corridor is clear.

**Superseded:** the first `traversal_1920x1080/draft.png` (session 4) was overwritten in session 5 at the same path.
It had been shot at tick 45 with the GO banner still over the centre, and its draft race ran on the open test course
while the screen drew the Phase 03 course (obstacles in the picture that the simulated race did not hold;
`COMMANDS.md` 5.2). The other four 1920x1080 shots were taken again in session 5 with identical state lines.

**Superseded (task `03-traversal-feedback-fix1-1`):** the session-5 `rail_transfer.png` of each size was overwritten
at the same path by `development/autonomy/evidence/03-traversal-feedback-fix1-1/capture_rail_transfer.gd`, a copy of
`capture_traversal.gd` with the same race, ticks and shot rules that saves only `rail_transfer`. It printed the state
line of every shot: all fields of all five shots equal those of session 5 (`COMMANDS.md` 5.3) except the callouts of
`rail_transfer`, `["RAIL TRANSFER ", "GRIND +30 FLOW"]` then and `["RAIL TRANSFER +20 FLOW", "GRIND +10 FLOW"]` now
(newest first). The other four pictures of each size show one callout or none and were not retaken.

## 2. Comparison sheets (`comparisons/`)

Fixture: `compose_sheets.gd` (this folder), `tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback/compose_sheets.gd --resolution 1920x1080`
(exit 0, `SHEETS_DONE saved=6 failed=0`; `COMMANDS.md` 5.4). Each sheet is 1920 px wide; every panel is 960 px
wide, scaled uniformly (never stretched), with a label drawn by the tooling: `REFERENCE (concept art, not
in-engine): <file>` or `IN-ENGINE: 03-traversal-feedback traversal-<shot> 6eeceea+uncommitted <W>x<H> seed <n>`
plus the state. A footer lists the known differences with the phase that owns each. References are not copied
into the repository; the sheets hold scaled copies as evidence only.

**Recomposed (task `03-traversal-feedback-fix1-1`):** the six sheets were made again over the same paths, after the
`rail_transfer` retake, by `development/autonomy/evidence/03-traversal-feedback-fix1-1/compose_sheets.gd`: a copy of
`compose_sheets.gd` with the same layout, references, crops and footers, changed only in the text of the
`rail_transfer` panel ("GRIND +10 FLOW, RAIL TRANSFER +20 FLOW, rail 5802 (retake)"), the note "rail_transfer retaken
by 03-traversal-feedback-fix1-1" in the title, "(retake)" on the enlarged corner, and a check that every label ends
inside its panel (`SHEET_TEXT_CHECKED labels=42 overflows=0`). `tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback-fix1-1/compose_sheets.gd --resolution 1920x1080`
exit 0, `SHEETS_DONE saved=6 failed=0`, each sheet of the size of session 5.

| Sheet | Reference (part compared) | In-engine panels |
|---|---|---|
| `cmp_traversal_page-07_1920x1080.png`, `..._1280x720.png`, `..._2560x1080.png` | `approved_pitch/page-07.png`, the whole page (1200x675); compared: the RAIL GRIND card (right card of the second row, about x 604 to 1151, y 322 to 475) and the FLOW panel (about x 40 to 1160, y 500 to 604); a third row shows the RAIL GRIND card enlarged x1.75 beside the callouts and FLOW panel of `rail_transfer` | `grind`, `grind_callout`, `rail_transfer` |
| `cmp_traversal_17-live-race_1920x1080.png`, `..._1280x720.png`, `..._2560x1080.png` | `approved_pitch/17_live_race.png`, the whole picture (835x470) | `route_transition`, `rail_transfer`, `draft` |

What matches (seen on the sheets):

- **Page 7, RAIL GRIND.** The skill reads as a rail grind: racer on a rail with sparks at the shoes and a lean, and
  the purple of the RAIL GRIND heading is the colour of the GRIND and RAIL TRANSFER marks. The FLOW panel keeps the
  page's structure: "FLOW ×N", the value "N / 100", a segmented bar and a status word (BOOST).
- **17_live_race.** Corner anchors and hierarchy: rank and standings top left, race and time top right with the
  progress bar under them, FLOW bottom left, speed bottom right; the camera behind and above the racer at the lower
  centre; the centre of the frame free of UI. The new feedback stays in the reserved region at the bottom left
  (callouts above the FLOW panel, DRAFT plate beside it), as 08 section 5 asks ("Event callouts near edge or flow
  panel").

Known differences (as the footers list them):

- Placeholder racer (Phase 01 rig) instead of the style-C athletes; action poses Phase 07. The lean is a roll of the
  whole model over the existing clips, not a posed grind.
- White greybox rail, not the glowing orange rail of the art (Phase 08); temporary small pink star sparks (final grind
  effects Phase 09).
- Skill names are page headings in the art; in-engine they are HUD callouts. Final HUD art Phase 09; the display
  font stands in for the licensed font (KI-008).
- Rivals not drawn in the world (Phase 07): VEX of the draft shot appears in the standings only. Portraits Phase 07.
- Real state instead of example values: RACE n instead of LAP 1/3, real time and km/h, the bar at the top right is
  the real mapped route progress (08 section 5; branch-aware graphic Phase 09) instead of the track outline.
- City, neon, crowd, trains, banners, light and the warm purple-grey asphalt of Metro Madness: Phase 08 (greybox).
- 2560x1080 has no ultrawide reference: the reference stays 16:9 beside the 21:9 capture (layout check only).

## 3. Phase 02 effect states before/after the three multimeshes (KI-071)

Fixture: `capture_effects.gd` (this folder; the scenario of
`development/autonomy/evidence/02-phase02-performance-fix1-2/capture_effects.gd`): four racers with the benchmark
effect tunables (`resources/benchmark/stress_racer_effects.tres`), seeds 20261225 + slot, a fixed step of 1/450 s of
drawn time per frame, own `Camera3D` (FOV 62) over a dark ground, frames 400 (skid of charge 1), 1250 (charge 2 and a
boost), 2350 and 3290 (charge 3 and an Overdrive), 1280x720. Commands and outputs: `COMMANDS.md` 4.3 (final code;
earlier runs in 2.3 and 3.1).

| Pictures | Compared with | Differing pixels (of 921,600) |
|---|---|---|
| `captures/phase02_effects_merged/frame_<n>.png` (3 multimeshes per racer) | `captures/phase02_effects_per_shape/frame_<n>.png` (9 multimeshes), `compare_images.gd`; diffs in `comparisons/phase02_effects_diff/` | 0, 0, 0, 0 (frames 400, 1250, 2350, 3290) |
| `captures/phase02_effects_merged/frame_<n>.png` | the committed `02-phase02-performance-fix1-2/captures_after3/` of the nine multimeshes, `compare_dirs.gd`; diffs in `comparisons/phase02_committed_vs_merged/` | 0, 0, 0, 0 |

Seen: frame 400 shows cyan cube sparks, white pip rings and cyan trail streaks of four racers; frame 2350 the
Overdrive: accent bands in the four athlete colours (coral, purple, yellow, cyan) over the trails, gold diamond
sparks. The diff images are black. The stated difference is therefore zero pixels: the merged layout draws the
Phase 02 states exactly as the nine multimeshes did (the first merged run of session 2 differed in the Overdrive
frames because the bands were drawn under the streaks; fixed in session 3, `COMMANDS.md` 3.1). The drawn instance
counts of the nine parts were identical in both layouts at every captured frame.
