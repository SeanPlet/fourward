# Captures of task 01-playable-race-loop

Record by `docs/VISUAL_REFERENCE_MAP.md` section 4.6: one row per capture. 24 captures: twelve states at
1920x1080 and the same twelve at 1280x720, all in `captures/`. They were taken in session 6 (2026-12-24) by the
two commands of `COMMANDS.md` section 7.3, after the last change of a script that the pictures depend on.
The worker of session 6 opened every one of the 24 files; the column "Result" says what was seen.

**Every image shows temporary greybox stand-ins and carries the label `TEMPORARY GREYBOX: stand-in racer,
course blocks and camera | not production art | <id> <state> tick <n> | clean_01` at its lower edge.** Such
captures are valid for mechanics gates only (13 section 3; VISUAL_REFERENCE_MAP section 4.7). No picture is a
comparison with an approved reference, and none claims a look: the racer, the course blocks, the camera, the
countdown text and the restart button are replaced by the tasks `01-follow-camera`,
`01-placeholder-racer-rig` and `01-hud-shell` and by Phase 08.

## Values that hold for every row

The cells of the tables name these values by their short name.

| Short name | Value |
|---|---|
| Reference | None. Greybox content has no reference image; the ids `g01` to `g12` are ids of this task and are not ids of the capture catalogue (VISUAL_REFERENCE_MAP section 3.3). No comparison file exists |
| Scene | `res://scenes/capture/race_capture.tscn` (script `scripts/capture/race_capture.gd`). It builds the real application shell `res://scenes/app/game_manager.tscn`, which shows the real race screen `res://scenes/race/race_screen.tscn`; no mock-up |
| Commit | `git rev-parse HEAD` = `87a509fa8c405dea8e0ab46f7c4d5ac033a3bc3a`. **The working tree was dirty**: every script and scene of the pictures (`scripts/app`, `scripts/capture`, `scripts/camera`, `scripts/racers`, `scripts/environment`, `scripts/debug`, `scripts/input`, `scenes/app`, `scenes/capture`, `scenes/race`, `scenes/debug`) is uncommitted work of this task. The course `resources/maps/greybox_course.tres` and the script `resources/maps/greybox_scripts/clean_01.tres` are as committed |
| Seed | 20261201 (the race seed of the recorded script `clean_01`). Phase 01 draws from no random stream; nothing in the pictures depends on the wall clock: the fixture steps the race by tick and the engine frame time moves nothing |
| Settings 1080 | Requested 1920x1080, reached 1920x1080 (`size=1920x1080` of the result line is the size of the root window); windowed; no quality preset and no effects setting exist yet; Forward+ on D3D12 (`method=forward_plus driver=d3d12`, device line `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`); engine `4.8.stable.steam.6b1d9928d`, editor binary |
| Settings 720 | As Settings 1080 with requested 1280x720, reached 1280x720 (`size=1280x720`) |
| Camera and lighting | The temporary chase camera of the race screen (`scripts/camera/chase_camera.gd`): 8.0 m behind the racer, 4.5 m above the surface, vertical FOV 62 degrees, pitched 18 degrees down (`camera=behind:8.0,above:4.5,fov:62.0,pitch:18.0`; inside the ranges of MASTER 6); it follows the drawn racer along and across the route and not in height. One directional light with shadows (rotation -52, -38, 0 degrees; shadow distance 160 m), a plain background colour (0.56, 0.69, 0.84) and a plain ambient colour (0.78, 0.81, 0.88) at energy 0.55. This is not the warm daylight of Metro Madness: no environment exists yet |
| Fixture | `scripts/capture/race_capture.gd` plays the recorded script `clean_01` in the race screen, one tick per call of the driver, to the tick of the row, checks that the state it draws is the named one (`check=ok` in every row), waits two frames and saves the viewport. One racer (slot 0) at the recorded base speed 12 m/s, 60 ticks per second, countdown of 180 ticks |
| Command 1080 | `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-playable-race-loop/captures` |
| Command 720 | `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1280x720 -- --out-dir=res://development/autonomy/evidence/01-playable-race-loop/captures` |
| Date | 2026-12-24 |

In the column "Game state", `tick` is the number of ticks stepped when the state is drawn, `t` is the race
time of that state (negative in the countdown), `s`, `lateral` and `height` are the track-local position of
the racer in metres, and the rule is the one of `race_capture.gd` that found the tick. All values are copied
from the `RACE_CAPTURE_SHOT` lines of the two runs, which are equal in both runs.

## 1920x1080

Every row: Reference, Scene, Commit, Seed, Settings 1080, Camera and lighting, Fixture, Command 1080, Date as
above.

| Capture id and file | Game state | Result: what the worker saw |
|---|---|---|
| g01 `g01_greybox-race_countdown_1920x1080.png` | Countdown, tick 90, t -1.500 s; s 0, lateral 0, height 0; rule: countdown at least half over | The teal box of the racer stands on the white start line in the middle of five lanes; grey surface, white lane lines, dark raised edges, blue sky colour. A large white "2" with a dark outline at the top centre. Far ahead an orange bar in the racer's lane and blue and red blocks. The racer throws a shadow to the right. Label at the lower edge, complete |
| g02 `g02_greybox-race_running_1920x1080.png` | Racing, tick 235, t 0.917 s; s 8.094, lateral 0, height 0; rule: grounded, no lane change, at least 99 % of the base speed | "GO" at the top centre. The racer in the middle lane at the same place of the picture as in g01; the start line is no longer in view; the orange bar ahead is nearer than in g01 |
| g03 `g03_greybox-race_jump_1920x1080.png` | Racing, tick 396, t 3.600 s; s 40.293, lateral 0, height 1.495; rule: airborne and no longer rising | The racer is in the air, drawn clearly higher in the picture than in g02, above an orange low bar that lies across its lane; its shadow lies on the surface beside the bar. Ahead two blue slabs hang above the lanes left and right of the middle, each with a shadow on the ground under it, red boxes behind them, a cyan gate far ahead. No countdown text |
| g04 `g04_greybox-race_slide_1920x1080.png` | Racing, tick 695, t 8.583 s; s 100.093, lateral 0, height 0; rule: sliding, at least half of the slide done | The racer is drawn as a low box, about half as tall as in g02, under a large blue slab that hangs above its lane and hides the lane ahead. Four orange bars lie in the four other lanes ahead, two red boxes and a cyan gate behind them |
| g05 `g05_greybox-race_lane-change_1920x1080.png` | Racing, tick 1056, t 14.600 s; s 172.293, lateral -1.100, height 0; rule: lane change at least half done | The racer stands on a lane line, half-way between two lanes; the picture is shifted with it. A red tall box stands ahead in the lane to its right (the lane it leaves). Behind it a cyan checkpoint gate: two posts outside the edges, a beam above, a cyan stripe across the lanes. Two orange bars and further blocks behind the gate |
| g06 `g06_greybox-race_hazard-low-barricade_1920x1080.png` | Racing, tick 334, t 2.567 s; s 27.893, lateral 0, height 0; rule: a low barricade at most 12 m ahead | An orange low wide bar lies across the racer's lane a short way ahead: low and wide, the silhouette of the low barricade. Behind it two blue slabs with their shadows under them and two red boxes |
| g07 `g07_greybox-race_hazard-overhead-sign_1920x1080.png` | Racing, tick 434, t 4.233 s; s 47.893, lateral 0, height 0; rule: an overhead sign at most 12 m ahead | Two blue slabs hang above the lanes left and right of the racer's lane; each has a gap of surface under it and a shadow on the ground that does not touch it, so that it reads as hanging. Two red boxes behind them, a row of orange bars and a blue slab further ahead |
| g08 `g08_greybox-race_hazard-full-blocker_1920x1080.png` | Racing, tick 533, t 5.883 s; s 67.693, lateral 0, height 0; rule: a full blocker at most 12 m ahead | Two red tall boxes stand on the surface in the two outermost lanes, taller than the racer, each with a shadow that starts at its foot. Ahead a row of four orange bars with a blue slab above the middle lane |
| g09 `g09_greybox-race_hazard-gap_1920x1080.png` | Racing, tick 1623, t 24.050 s; s 285.693, lateral 0, height 0; rule: a gap at most 12 m ahead | A dark pit is cut into the surface of the racer's lane, one lane wide; its far wall is visible as a lighter band. The lane lines stop at it. Behind it two blue slabs above the outermost lanes, two red boxes, a cyan gate |
| g10 `g10_greybox-race_hazard-scheduled-blocker_1920x1080.png` | Racing, tick 2192, t 33.533 s; s 399.493, lateral 2.200, height 0; rule: the blocker on a schedule at most 12 m ahead | The racer runs in the lane right of the middle; the picture is shifted with it. Ahead at the left stands a purple box with a gable roof, the only shape of its kind, with a shadow: the blocker on a schedule. Two orange bars lie beside the racer, one in the lane to its right and one in the leftmost lane. Blue slabs and red boxes further ahead |
| g11 `g11_greybox-race_finish_1920x1080.png` | Ended, tick 3795, t 60.250 s; s 720.093, lateral -2.200, height 0; rule: the race has ended. Texts: "FINISH" and "60.24 s" | "FINISH" in large letters, "60.24 s" under it, a dark RESTART button under that. The racer stands on the two rows of black and white squares of the finish stripe, in the lane left of the middle. The white finish gate fills the picture: its posts at the left and the right and its beam along the upper edge; the shadow of the beam lies across the track |
| g12 `g12_greybox-race_collision-display_1920x1080.png` | As g03 (tick 396) with the collision display of the debug module on | The picture of g03 with line boxes: yellow lines on the edges of the orange bar, green lines around the racer in the air (the racer volume), cyan lines on the blue slabs, red lines on the red boxes, and small line boxes on the far blocks. Every line box lies on the edges of its mesh; no box stands beside a mesh |

## 1280x720

Every row: Reference, Scene, Commit, Seed, Settings 720, Camera and lighting, Fixture, Command 720, Date as
above. The game state of each row is the one of the row with the same id above (the `RACE_CAPTURE_SHOT` lines
of the two runs differ in the file name only).

| Capture id and file | Result: what the worker saw |
|---|---|
| g01 `g01_greybox-race_countdown_1280x720.png` | The picture of g01 above at the smaller size: racer on the start line, "2" at the top centre at the same share of the height, the label complete inside the frame |
| g02 `g02_greybox-race_running_1280x720.png` | As g02 above: "GO", the racer past the start line, the orange bar ahead |
| g03 `g03_greybox-race_jump_1280x720.png` | As g03 above: the racer in the air above the orange bar, its shadow on the surface, two blue slabs ahead |
| g04 `g04_greybox-race_slide_1280x720.png` | As g04 above: the low racer under the blue slab, four orange bars, two red boxes, the cyan gate |
| g05 `g05_greybox-race_lane-change_1280x720.png` | As g05 above: the racer on the lane line, the red box at its right, the cyan checkpoint gate with its stripe |
| g06 `g06_greybox-race_hazard-low-barricade_1280x720.png` | As g06 above: the orange bar across the racer's lane, still clearly a low wide bar at this size |
| g07 `g07_greybox-race_hazard-overhead-sign_1280x720.png` | As g07 above: the two hanging blue slabs with their shadows apart from them |
| g08 `g08_greybox-race_hazard-full-blocker_1280x720.png` | As g08 above: the two red tall boxes in the outermost lanes |
| g09 `g09_greybox-race_hazard-gap_1280x720.png` | As g09 above: the dark pit in the racer's lane; it is about 60 pixels wide and still read as a hole |
| g10 `g10_greybox-race_hazard-scheduled-blocker_1280x720.png` | As g10 above: the purple box with the gable, the two orange bars beside the racer. The label is the longest of the set and ends about 24 pixels before the right edge |
| g11 `g11_greybox-race_finish_1280x720.png` | As g11 above: "FINISH", "60.24 s", the RESTART button, the squares of the finish stripe, the white gate |
| g12 `g12_greybox-race_collision-display_1280x720.png` | As g12 above: the line boxes on the edges of their meshes; the lines are one pixel wide and still visible at this size |

## What the captures do not show

- They are no evidence of a look, of the final camera or of a frame time. The framing criteria V1 to V7 of the
  plan belong to task `01-follow-camera`; here only the starting ranges of MASTER 6 are met (tested in
  `tests/camera/test_chase_camera.gd`).
- The texts scale with the window because the project stretches its canvas; whether they are readable for a
  person at 720p was not judged, and the HUD shell replaces them.
- No ultrawide capture was made: the acceptance list of this task names 1920x1080 and 1280x720.
- The race of the pictures is stepped by the fixture. That the race screen runs the same race on the frame
  time of the engine is shown by `rendered_finish_runs.jsonl`, not by these files.
