# Captures of task 01-follow-camera

**State: complete.** All 26 files exist (13 per size: ten single captures, two contact sheets, one
labelled comparison) and the worker has opened every one of them: the 13 files at 1280x720 and five of
the files at 1920x1080 in session 5, the other eight files at 1920x1080 in session 6 (section "The eight
files opened in session 6" below). Nothing here is final art: every picture shows temporary greybox
stand-ins and says so in its label. Such captures are valid for mechanics gates only (13 section 3;
docs/VISUAL_REFERENCE_MAP.md section 4.7).

## What holds for every capture (fields of docs/VISUAL_REFERENCE_MAP.md section 4.6)

| Field | Content |
|---|---|
| Scene | `res://scenes/capture/camera_capture.tscn` (`scripts/capture/camera_capture.gd`): it instances the real shell `res://scenes/app/game_manager.tscn` with the real race screen and its `FollowCamera` |
| Commit | HEAD `a162213bef5e` (short `a162213`; the value of the task header of the session, `git rev-parse HEAD` itself was not run in session 5), with uncommitted changes in the files that affect the captures: all of `scripts/camera/`, `resources/camera/`, `scripts/app/race_screen.gd`, `scripts/capture/camera_capture.gd` |
| Seed | The race seed of the recorded script: `clean_01` 20261201, `recovery_minor` 20261212, `recovery_major` 20261213, `recovery_fall` 20261214. Phase 01 draws from no random stream |
| Settings | Requested and reached root viewport 1920x1080 and 1280x720 (`size=` of the result lines), windowed, no quality preset or effects setting exists yet, renderer Forward+ (`method=forward_plus`), driver D3D12 (`driver=d3d12`, NVIDIA GeForce RTX 3080 Ti), engine `v4.8.stable.steam.6b1d9928d`, 60 ticks per second |
| Camera | The follow camera of the race screen with `resources/camera/follow_camera_config.tres`: 7.2 m behind, 4.5 m above, vertical field of view 62.0 degrees, pitch 15.5 degrees down (inside the starting ranges of MASTER section 6); lateral follow share 0.7, jump follow share 0.35, slide drop 0.06 m; collision avoidance on (share 1.000 in every frame: nothing held the camera back) |
| Lighting | The greybox set-up of `RaceScreen`: one directional light with shadows, flat sky colour, ambient colour. Not the lighting of Metro Madness |
| Game state | Fixture `camera_capture.gd`: it plays a recorded input script on the real screen tick by tick and stops at ticks found by fixed rules (`shows`, `offset`, `middle`). The racer is the box stand-in of slot 0, alone on the greybox course |
| Commands | `tools/dev/capture res://scenes/capture/camera_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-follow-camera/captures --cmp-dir=res://development/autonomy/evidence/01-follow-camera/comparisons --commit=a162213+uncommitted --log=res://development/autonomy/evidence/01-follow-camera/camera_capture_1920x1080.log`, and the same with `--resolution 1280x720` and the log `camera_capture_1280x720.log` (COMMANDS.md section 10.7). Both ended with `saved=13 of=13 failed_checks=0` |
| Measurements | `camera_capture_1920x1080.log` and `camera_capture_1280x720.log`: one `CAMERA_CAPTURE_SHOT` line per frame with the place of the racer box and of the horizon in the picture as shares (x from the left, y from the top), computed from the real camera node |
| Date | 2026-12-24 |

File names: `captures/<id>_follow-camera_<state>_<width>x<height>.png`, sheets with `_sheet`, comparison
`comparisons/cmp_k01_17-live-race_<width>x<height>.png`. The numbers below are those of the 16:9 picture
and are the same at both sizes.

## One row per capture

| Id, state | Script, tick | Measured | What the worker saw | Opened |
|---|---|---|---|---|
| k01 running | `clean_01`, 240 (1.0 s after the start, text GO gone) | racer x 0.481 to 0.519, y 0.563 to 0.764, feet 0.747, horizon 0.269 | The cyan box racer stands at the lower centre on the middle lane of a grey five-lane track that runs to a vanishing point a little above a quarter of the height. An orange low barricade lies in its lane about 33 m ahead and looks small; blue and red blocks and a thin cyan gate frame stand in the distance. Sky fills the upper quarter and the areas beside the track. Two-line yellow label at the bottom, complete | 1280x720 final, 1920x1080 final |
| k02 jump apex | `clean_01`, 396 | racer y 0.442 to 0.650, height 1.495 m, lift of the camera 0.319 m | The racer box is higher in the picture, its shadow on the ground to the right below it. The orange low barricade that it jumps lies below it at the bottom of the picture. Blue blocks with red tops stand in the two lanes beside the middle lane about 20 m ahead. The racer is whole and well inside the frame | both final |
| k03 slide | `clean_01`, 695 | racer y 0.663 to 0.759 (low box), lift -0.051 m | **The blue box of the overhead sign stands between the camera and the racer.** It covers the centre of the picture (about x 0.43 to 0.57, y 0.44 to 0.66); only the low racer box under it is visible. Four orange barricades in the other lanes and red blocks lie ahead and stay readable beside the sign. See "Findings" 1 | both final |
| k04 lane change, middle | `clean_01`, 1056 | racer x 0.422 to 0.465, racer 1.100 m left, camera 0.166 m left | The racer box is left of the centre, on the line between two lanes, passing a red full blocker that stands in the middle lane ahead. A cyan checkpoint gate frame spans the track behind the blocker; orange barricades and blue blocks further on. The camera has only begun to follow | both final |
| k05 minor recovery, middle | `recovery_minor`, 403 | rest pose (as k01), speed 8.92 m/s | The racer box stands at the usual place with an orange low barricade at its feet, which it has just run into; blue blocks with red tops ahead in the lanes beside it. No jump of the picture is visible in a still; the test V5 covers that | both final |
| k12 major hit, first tick | `recovery_major`, 2221 | in the log | The racer box stands against the magenta scheduled blocker, which is directly ahead of it in the middle lane and taller than the racer. The racer is fully visible in front of it | both final |
| k06 major recovery, middle | `recovery_major`, 2256 | rest pose, speed 0 | **The magenta scheduled blocker has moved back along the route and now lies under the camera, between it and the racer.** It fills the lower centre (about x 0.36 to 0.64, from y 0.59 to the bottom edge) and hides the racer except for the top of its box. The second label line runs across the blocker and stays readable. See "Findings" 2 | both final |
| k07 fall, last frame before the racer is put back | `recovery_fall`, 1686 | racer y 0.567 to 0.768, height -0.042 m | The racer box is over the dark gap in the middle lane, a few centimetres below the surface; the gap shows as a dark pit around its lower half. Blue and red blocks and a gate ahead | both final |
| k08 fall, respawn | `recovery_fall`, 1688 | rest pose; `cuts=1` on the way from k07 | The racer box stands at the usual place on intact track; the gap now lies ahead of it in the same lane, about 8 m away. The camera stands in its rest pose behind the racer: the one cut of the run | both final |
| k09 jump apex, reduced motion | `clean_01` with the reduced motion flag, 396 | racer y 0.407 to 0.617, lift 0.000 m | The same moment as k02. The camera has not risen, so the racer box stands higher in the picture than in k02 and the barricade lower. The label names the flag and is complete (at the first font size it was cut off at the right edge) | both final |
| k10 contact sheet, jump | `clean_01`, 377 to 443, every 6 ticks, 12 frames | lift 0.00, 0.03, 0.15, 0.30, 0.40, 0.43, 0.36, 0.22, 0.11, 0.05, 0.02, 0.01 m | 4 by 3 cells of 480x270 under a two-line header with the greybox note. Each cell has a three-line caption (tick and time, racer across and up, camera across and lift). The racer rises over the orange barricade to 1.50 m and lands at 0.60 s; it stays whole in every cell; the camera rises by at most 0.43 m and is back within 0.01 m at 1.10 s. The labels inside the small frames are too small to read: the header carries them | both final |
| k11 contact sheet, lane change | `clean_01`, 1051 to 1095, every 4 ticks, 12 frames | camera 0.00, -0.10, -0.46, -0.96, -1.31, -1.46, -1.51, -1.53, -1.54, -1.54, -1.54, -1.54 m | Same layout. The racer moves one lane to the left (2.20 m) in 0.17 s past a red full blocker; the camera follows without passing its new place and stands at -1.54 m from 0.53 s on. The racer stays left of the centre afterwards (the camera follows 70 % of the way) | both final |
| Comparison `cmp_k01_17-live-race` | k01 beside `17_live_race.png` | reference by eye: athlete x 47 to 60 %, y 48 to 89 %, horizon 40 %; in-engine computed: racer x 48.1 to 51.9 %, y 56.3 to 76.4 %, horizon 26.9 % | 1920x1350: header, then the reference (scaled uniformly to 959x540, one padded column) beside k01 scaled to 960x540, each under its label of section 4.5; below them the same two with a yellow horizon line and a yellow box around the athlete, under three-line labels with the numbers; footer with the camera values and the ranges of MASTER 6. All texts complete. See "Findings" 3 | both final (at 1920x1080 two earlier layouts were opened first: labels overlapping, then one clipped line) |

## Findings from opening the files

1. **Slide under the overhead sign (k03).** The greybox overhead sign is a solid box from 1.0 to 3.0 m
   above the lane. The camera stands 4.45 m up and 7.2 m behind, so for the stretch in which the sign is
   about 1 to 5 m behind the racer its box lies on the line of sight and hides the racer's upper part and
   the middle of the view ahead. The racer is inside the viewport and the camera is outside the box, so
   V2, V5 and V6 hold; the picture is still hard to read for that moment. This follows from the heights
   and holds for every value inside the ranges of MASTER 6. It is a matter for the hazard art (a sign on
   posts that can be seen through, or fading) and is not solved here.
2. **Scheduled blocker during the major recovery (k06, with k12 for the moment of the hit).** The
   scheduled blocker of the greybox course travels along the route. After the crash it moves back through
   the waiting racer and passes under the camera, where it hides the racer for a part of the wait. In k12
   the racer is fully visible; in k06 only its top is. Hazards have no collider for the camera on purpose
   (TD-038). V5 asks that the racer is inside the viewport, which holds; it does not ask that nothing
   stands in front of it.
3. **Framing against `17_live_race.png`.** In the reference the athlete takes about 13 % of the width
   and 41 % of the height and the track vanishes at 40 % of the height. In-engine the racer box takes
   3.8 % and 20.1 % and the horizon lies at 26.9 %. The racer stands at the lower centre in both, and the
   in-engine view shows more of the way ahead and more sky. The reference is closer and flatter than the
   starting ranges of MASTER 6 allow: inside them the horizon cannot lie below 29 % of the height
   (pitch 15, field of view 65). The values stay inside the ranges (V1); no value was changed after the
   captures.
4. The four pack values (7.2 m, 4.5 m, 62 degrees, 15.5 degrees) were judged on these pictures and kept.

Findings 1 to 3 are entered in `docs/KNOWN_ISSUES.md`: finding 1 as KI-051, finding 2 as KI-052 (with
KI-050: the greybox course shows no sideways placement after a major hit, so no capture shows that cut),
finding 3 as KI-049.

## The eight files opened in session 6 (1920x1080)

Each file is the final one of the run of COMMANDS.md section 10.7. What the worker saw, with places read
off the picture in pixels of 1920x1080:

| File | What the worker saw |
|---|---|
| `k12_follow-camera_recovery-major-hit_1920x1080.png` | The cyan racer box (x 925 to 995, y 613 to 825) stands directly in front of the magenta blocker, which is drawn as a block turned by 45 degrees (a vertical edge towards the camera, a pointed outline at the top, about y 458 to 797). The racer is whole and nothing covers it. Two blue blocks stand in the lanes beside the middle lane further on, red and orange blocks and a cyan gate frame behind them. Label complete: `k12 recovery-major-hit tick 2221` |
| `k06_follow-camera_recovery-major_1920x1080.png` | The magenta blocker fills the lower centre (about x 690 to 1230, from y 640 to the bottom edge). Of the racer only the top of its box is seen above the blocker (cyan, about y 607 to 670). The scene ahead is the same as in k12: the camera has not moved. The second label line runs across the blocker and is readable: `k06 recovery-major tick 2256` |
| `k07_follow-camera_recovery-fall-drop_1920x1080.png` | The racer box (y 612 to 828) stands in the dark pit of the gap in the middle lane; the pit reaches from about y 635 to 860. Lane lines end at the pit. Two blue and two red blocks, an orange barricade and a cyan gate frame stand ahead. Label complete: `k07 recovery-fall-drop tick 1686` |
| `k08_follow-camera_recovery-fall-respawn_1920x1080.png` | The racer box stands on intact track at its usual place (y 608 to 825) with its shadow to the right; the gap is a dark rectangle ahead in the same lane (about y 500 to 563). The blocks and the gate ahead are a little smaller than in k07: the camera stands further back along the route. Label complete: `k08 recovery-fall-respawn tick 1688` |
| `k09_follow-camera_jump-apex-reduced-motion_1920x1080.png` | The racer box is high in the picture (y 440 to 667), its shadow on the ground below it to the right, the orange low barricade under it (y 752 to 838). Blue blocks with red tops stand in the lanes beside the middle lane. The label is the longest one and is complete; it ends at about x 1802 of 1920 and names `reduced motion` |
| `k10_follow-camera_jump_1920x1080_sheet.png` | 1920x874: a two-line header (first line the frames, `frames of 1920x1080` and the commit text; second line the greybox note and the four camera values), then 4 by 3 cells. Captions readable in every cell: tick 377 to 443, t 0.00 to 1.10 s, racer up 0.00, 0.83, 1.33, 1.50, 1.33, 0.83, 0.00 ... m, lift +0.00, +0.03, +0.15, +0.30, +0.40, +0.43, +0.36, +0.22, +0.11, +0.05, +0.02, +0.01 m. The racer rises over the orange barricade and is whole in every cell |
| `k11_follow-camera_lane-change_1920x1080_sheet.png` | 1920x874, the same layout. Captions: tick 1051 to 1095, t 0.00 to 0.73 s, racer across +0.00, -0.88, -1.76, then -2.20 m; camera across +0.00, -0.10, -0.46, -0.96, -1.31, -1.46, -1.51, -1.53, then -1.54 m four times. The racer moves to the left past a red blocker that grows from cell to cell; a cyan gate frame spans the track behind it |
| `cmp_k01_17-live-race_1920x1080.png` | 1920x1350. Header in two lines: "FRAMING COMPARISON: where the racer stands in the picture, where the horizon lies, how much of the way ahead is seen. Nothing else is compared." and the greybox note. Left the reference under `REFERENCE (concept art, not in-engine): 17_live_race.png`, right k01 under `IN-ENGINE: 01-follow-camera k01 a162213+uncommitted 1920x1080 seed 20261201`. Below, the same two panels with a yellow horizon line (reference at 40 % of the panel height, in-engine at 26.9 %) and a yellow box around the athlete and around the stand-in racer, under three-line labels with the numbers. Two footer lines with the camera values, the ranges of MASTER 6 and the note that the reference numbers are read by eye. No text is cut off and no label overlaps another |
