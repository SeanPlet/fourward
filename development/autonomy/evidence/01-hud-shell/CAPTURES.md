# Captures of task 01-hud-shell

Record by docs/VISUAL_REFERENCE_MAP.md section 4.6. Every file below is an **in-engine capture with temporary
assets** (placeholder racer and athletes, greybox course, engine font). Each one carries the drawn label
`IN-ENGINE | TEMPORARY ASSETS: placeholder racer and athletes, greybox course, engine font | not production art`
and a second line `01-hud-shell <capture id> <state> | f140348-dirty | <w>x<h> seed <n> | tick <t> | <n> racers:
<scripts>`. They are valid for the shell of C05 (anchors, hierarchy, panel shape, palette, real binding, clear
centre), not as final art (13 section 3).

## 1. Fields that are the same for every capture

| Field | Content |
|---|---|
| Scene | `res://scenes/capture/hud_capture.tscn` (script `res://scripts/capture/hud_capture.gd`). It instances the real shell `res://scenes/app/game_manager.tscn`; the race screen of the shell shows the real HUD `res://scenes/ui/race_hud.tscn`. Nothing is typed into the HUD: every value comes from the `RaceState` of a running `RaceSimulation` |
| Commit | `git rev-parse HEAD` = `f1403486ad08d6407c2aa8860ef8715521a3b6be` (label `f140348-dirty`). The working tree **had uncommitted changes in the files that affect the captures**: all files of this task (scripts/ui, scenes/ui, resources/ui, scripts/app/race_screen.gd, scripts/capture/hud_capture.gd, scenes/capture/hud_capture.tscn) |
| Settings | Window mode: windowed (`tools/dev/capture`). Quality: the default (normal) target; no reduced setting exists yet and none changed in this task. Effects: normal (reduced motion off). Renderer Forward+ (`method=forward_plus`), driver D3D12 12_0 (`driver=d3d12`), GPU NVIDIA GeForce RTX 3080 Ti, display server Windows, engine `4.8.stable.steam.6b1d9928d`. Stretch: base 1920x1080, `canvas_items`, aspect `expand`. Requested and reached sizes in section 2 |
| Camera and lighting | The game's follow camera with the parameters of TD-038 (7.2 m behind, 4.5 m above the local racer, vertical FOV 62 degrees, pitched 15.5 degrees down), following the racer that the screen shows. Environment: the race screen's directional sun and colour sky of the greybox course (no Metro Madness lighting yet) |
| Seeds | One seed per race, the course seed of the set-up: race `one-racer` 20261201, `two-racers` 20261205, `four-racers` and `four-racers-long-name` 20261209, `four-racers-recovery` 20261213. Nothing depends on wall-clock time; the rivals run on recorded input scripts (no AI) |
| Game state | Fixture races (`PASSES` in hud_capture.gd), each a real race on the greybox course with recorded scripts of `res://resources/maps/greybox_scripts/`, every racer driven by the script of its own slot. `one-racer`: clean_01 (BLAZE, slot 0). `two-racers`: shown clean_05 (VEX, slot 1), rival clean_01. `four-racers`: shown clean_09 (ECHO, slot 3, as VISUAL_REFERENCE_MAP 4.2 asks for the comparison with `17_live_race.png`), rivals recovery_minor (BLAZE), clean_05 (VEX), clean_07 (BOLT). `four-racers-long-name`: the same race with the roster name of slot 3 set to the 24-character `MAXIMILIANA-ALEXANDRA XV`. `four-racers-recovery`: shown recovery_major (BLAZE), rivals clean_05, clean_07, clean_09. The tick of a shot is found by a rule over a first pass of the same race (`SHOTS`): countdown value, race time, first change of the local place, the middle of the local major recovery, the end of the race. FLOW has no source (Phase 02), the module slot is hidden (Phase 06) |
| Date | All captures were taken on 2026-12-24 (session 3 of the task) and opened on 2026-12-24 (sessions 3, 4 and 5) |

## 2. Commands and reached sizes

All three runs exited 0 (COMMANDS.md 3.3). Logs: `hud_capture_1920x1080.log`, `hud_capture_1280x720.log`,
`hud_capture_2560x1080.log` in this folder (one `HUD_CAPTURE_SHOT` line per capture with the bound state and the
measured panel rects, one `HUD_CAPTURE_COMPARISON` line per sheet, one `HUD_CAPTURE_RESULT` line).

```
tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-hud-shell/captures --cmp-dir=res://development/autonomy/evidence/01-hud-shell/comparisons --commit=f140348-dirty --log=res://development/autonomy/evidence/01-hud-shell/hud_capture_1920x1080.log
tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution 1280x720 -- --out-dir=res://development/autonomy/evidence/01-hud-shell/captures --cmp-dir=res://development/autonomy/evidence/01-hud-shell/comparisons --commit=f140348-dirty --log=res://development/autonomy/evidence/01-hud-shell/hud_capture_1280x720.log
tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution 2560x1080 -- --out-dir=res://development/autonomy/evidence/01-hud-shell/captures --cmp-dir=res://development/autonomy/evidence/01-hud-shell/comparisons --commit=f140348-dirty --log=res://development/autonomy/evidence/01-hud-shell/hud_capture_2560x1080.log
```

| Requested | Root viewport reached | Canvas (stretch) | Result line |
|---|---|---|---|
| 1920x1080 | 1920x1080 | 1920x1080, scale 1 | `shots=9 comparisons=3 saved=12 of=12 failed_checks=0 size=1920x1080 canvas=1920x1080 ultrawide=false` |
| 1280x720 | 1280x720 | 1920x1080, scale 0.667 | `shots=9 comparisons=3 saved=12 of=12 failed_checks=0 size=1280x720 canvas=1920x1080 ultrawide=false` |
| 2560x1080 (ultrawide check) | **2560x1080** | 2560x1080, scale 1 | `shots=9 comparisons=0 saved=9 of=9 failed_checks=0 size=2560x1080 canvas=2560x1080 ultrawide=true` |

Panel rects on the canvas, measured after the picture (identical in every shot of a size; the rank panel grows
with the rows): 16:9 canvas `rank 32,32,368x157 (1 racer) / 368x209 (2) / 368x313 (4)`, `race 1568,32,320x146`,
`flow 32,954,480x94`, `speed 1552,908,336x140`, countdown `896,390,128x301` ("3") and `791,390,339x301` ("GO"),
end panel `628,965,664x83`. Ultrawide canvas: the same with race at `2208,32`, speed at `2192,908`, countdown at
`1216,390` / `1111,390`, end panel at `948,965`. Every panel keeps the 32 px margin; the rank panel is 368 px =
19.2 % of the 16:9 width; nothing but the countdown enters the centre region x 0.25 to 0.75, y 0.20 to 0.80
(`check=ok` on all 27 shots).

**Smallest text at 1280x720:** 12.0 px on the window = 18 px on the canvas, the 24-character name in the
`long-name` shot, fitted to its row by the shrink-to-fit of the row label. Every other shot: 17.3 px (26 px on the
canvas). The measure covers every visible Label and Button of the HUD with a text (`_smallest_font_size` in
hud_capture.gd). 08 sets no minimum pixel size; recorded for the reviewer.

## 3. One row per capture

Reference of every C05 capture: `17_live_race.png` and the HUD parts of `page-02.png` and `page-06.png` (the
compared shot is `four-racers-after-swap`, section 4). The C04 captures are the countdown state variants of
VISUAL_REFERENCE_MAP 3.4 (reference `16_start_grid.png`, page 5; final C04 evidence is Phase 09); this task makes
no sheet for them. Ticks are the simulation ticks of the race: tick 0 is the first countdown tick, GO is tick 180
(60 ticks per second), so tick 780 is 10 s after GO.

| Capture id and file | Seed | Game state (race, tick) | Result: what was seen on opening the file |
|---|---|---|---|
| C04 `c04_race-hud_countdown-3_1920x1080.png` | 20261209 | four-racers, tick 0, countdown 3 | Large white italic "3" with a dark outline in the centre; 4TH / 4; rows BLAZE, VEX, BOLT, ECHO (ECHO filled cyan); RACE 1, 00:00.000, progress marker at the start; FLOW title with 10 unlit segments; 000 KM/H. ECHO stands on the start line at the left lane |
| C04 `c04_race-hud_countdown-3_1280x720.png` | 20261209 | the same | The same layout scaled to 1280x720: big 3 in the centre, 000 KM/H, all panels in their corners |
| C04 `uw_c04_race-hud-countdown-3_2560x1080.png` | 20261209 | the same | The corner panels at the 2560 px edges with the 32 px margin; the 3 in the centre of the wide frame |
| C04 `c04_race-hud_go_1920x1080.png` | 20261209 | four-racers, tick 195 (0.25 s after GO) | "GO" in the centre (bold italic, outlined); 4TH / 4; 00:00.250; 027 KM/H (accelerating); ECHO starts running in the left lane |
| C04 `c04_race-hud_go_1280x720.png` | 20261209 | the same | As at 1920: GO centre, 00:00.250, 027 KM/H |
| C04 `uw_c04_race-hud-go_2560x1080.png` | 20261209 | the same | As at 1920, panels at the wide edges, GO centred |
| C05 `c05_race-hud_one-racer_1920x1080.png` | 20261201 | one-racer, tick 780 (10 s) | 1ST / 1; one row 1 BLAZE filled red (local); RACE 1, 00:10.000; red marker at about 16 % of the progress bar; FLOW empty; 043 KM/H (12 m/s) |
| C05 `c05_race-hud_one-racer_1280x720.png` | 20261201 | the same | As at 1920: 1ST / 1, BLAZE red row, 00:10.000, 043 KM/H |
| C05 `uw_c05_race-hud-one-racer_2560x1080.png` | 20261201 | the same | As at 1920, panels at the 2560 px edges, centre clear |
| C05 `c05_race-hud_two-racers_1920x1080.png` | 20261205 | two-racers, tick 780 (10 s) | 2ND / 2; rows 1 BLAZE (dark, red accent), 2 VEX filled purple (local); 00:10.000; purple marker; 043 KM/H; VEX runs in the centre lane |
| C05 `c05_race-hud_two-racers_1280x720.png` | 20261205 | the same | As at 1920 |
| C05 `uw_c05_race-hud-two-racers_2560x1080.png` | 20261205 | the same | As at 1920, panels at the wide edges |
| C05 `c05_race-hud_four-racers-before-swap_1920x1080.png` | 20261209 | four-racers, tick 393 (3.550 s), the tick before the local place changes | 4TH / 4; rows BLAZE, VEX, BOLT, ECHO (row 4 cyan); 00:03.550; 043 KM/H |
| C05 `c05_race-hud_four-racers-before-swap_1280x720.png` | 20261209 | the same | As at 1920 |
| C05 `uw_c05_race-hud-four-racers-before-swap_2560x1080.png` | 20261209 | the same | As at 1920, panels at the wide edges |
| C05 `c05_race-hud_four-racers-after-swap_1920x1080.png` (compared) | 20261209 | four-racers, tick 424 (0.5 s after the swap; BLAZE was hit by its recovery_minor script) | 3RD / 4; rows VEX, BOLT, ECHO (cyan), BLAZE; RACE 1; 00:04.066; 043 KM/H; FLOW empty. The racer is in the air in the rest pose of the temporary rig (arms out) |
| C05 `c05_race-hud_four-racers-after-swap_1280x720.png` (compared) | 20261209 | the same | As at 1920: 3RD / 4, ECHO row 3 cyan, BLAZE row 4; racer in the rest pose in the air |
| C05 `uw_c05_race-hud-four-racers-after-swap_2560x1080.png` | 20261209 | the same | Corners at the 2560 px edges with the 32 px margin; centre clear |
| C05 `c05_race-hud_long-name_1920x1080.png` | 20261209 | four-racers-long-name, tick 780 (10 s) | 3RD / 4; row 3 `MAXIMILIANA-ALEXANDRA XV` in a smaller size, whole, inside its cyan row; rows VEX, BOLT, BLAZE at full size; 00:10.000; 043 KM/H |
| C05 `c05_race-hud_long-name_1280x720.png` | 20261209 | the same | The long name fits its row (shrunk, 12 px on the window), not clipped |
| C05 `uw_c05_race-hud-long-name_2560x1080.png` | 20261209 | the same | As at 1920; the long name whole inside the row |
| C05 `c05_race-hud_recovery-major_1920x1080.png` | 20261213 | four-racers-recovery, tick 2256 (34.600 s), middle of the local major recovery | 4TH / 4; rows VEX, BOLT, ECHO, BLAZE (row 4 red, local); red marker past the second checkpoint; 000 KM/H. The purple crash obstacle fills the lower centre and hides the racer (world geometry, not HUD) |
| C05 `c05_race-hud_recovery-major_1280x720.png` | 20261213 | the same | As at 1920: 4TH / 4, BLAZE red row 4, 00:34.600, 000 KM/H, purple obstacle in the foreground |
| C05 `uw_c05_race-hud-recovery-major_2560x1080.png` | 20261213 | the same | As at 1920, panels at the wide edges |
| C05 `c05_race-hud_finish_1920x1080.png` | 20261209 | four-racers, tick 3802, race ended | 3RD / 4; rows VEX, BOLT, ECHO (cyan), BLAZE; 01:00.242 (the local finish time, frozen); progress bar full; end panel at the bottom centre below y 0.80: "FINISH 01:00.242" and a RESTART button with a pink outline; 027 KM/H; checkered finish line in front |
| C05 `c05_race-hud_finish_1280x720.png` | 20261209 | the same | As at 1920: FINISH 01:00.242 + RESTART bottom centre, bar full, 027 KM/H |
| C05 `uw_c05_race-hud-finish_2560x1080.png` | 20261209 | the same | As at 1920, end panel centred at the bottom of the wide frame |

## 4. Comparison sheets

Each sheet: two panels of 960x540 side by side at 16:9 (the reference scaled uniformly, never stretched), the
labels `REFERENCE (concept art, not in-engine): <file>` and `IN-ENGINE: 01-hud-shell c05 f140348-dirty <w>x<h>
seed 20261209` drawn by the fixture, a header that names what is judged, and a footer with the known
differences and their owning phases.

| Comparison file | Reference and part compared | Capture beside it | Result: what was seen |
|---|---|---|---|
| `cmp_c05_17-live-race_1920x1080.png` | `17_live_race.png`, the whole picture (`part=0,0,835x470`) | four-racers-after-swap, 1920x1080 | Reference and capture side by side at equal aspect; both labels; footer with the five difference lines complete |
| `cmp_c05_page-02_1920x1080.png` | `page-02.png`, the live-race picture with its HUD, x 40 to 758, y 155 to 558 of the page (`part=40,155,719x404`) | the same | Page crop correct (picture only, no page text); labels and complete footer |
| `cmp_c05_page-06_1920x1080.png` | `page-06.png`, the live-race picture with its HUD, x 40 to 817, y 152 to 590 (`part=40,152,778x439`) | the same | Page crop correct; labels and complete footer |
| `cmp_c05_17-live-race_1280x720.png` | `17_live_race.png`, the whole picture | four-racers-after-swap, 1280x720 | As the 1920 sheet, with the 1280x720 capture scaled to the 960x540 panel |
| `cmp_c05_page-02_1280x720.png` | `page-02.png`, the same part as above | the same | Reference: 3RD /4 plate, rows with portraits, LAP 1/3, 00:24.317, circuit outline, FLOW x2, 087 KM/H. Capture: 3RD / 4, rows VEX, BOLT, ECHO (cyan), BLAZE, RACE 1, 00:04.066, slim progress bar, FLOW empty, 043 KM/H. Corners match; footer complete |
| `cmp_c05_page-06_1280x720.png` | `page-06.png`, the same part as above | the same | As the page-02 sheet; page crop correct |

## 5. Differences from the reference, each with its owner

What matches the reference: the four corner anchors (rank and rows top left, race label and time top right with
the progress graphic below, FLOW bottom left, speed bottom right), the hierarchy (big ordinal and speed, compact
rows, small labels), the slanted dark panels with thin accent edges (gold on the rank plate, cyan under FLOW and
speed), the palette of 08 section 3, the local row filled with its athlete colour, ECHO local in third place in
the compared shot, and the free centre.

| # | Difference | Owner |
|---:|---|---|
| 1 | No portraits in the rows and no athlete emblems | Phase 07 (athletes) |
| 2 | Rival athletes are not drawn in the world (they race on recorded scripts and are ranked, but the race screen draws only the shown racer), so the positions of VISUAL_REFERENCE_MAP 4.2 (Blaze ahead at the left, Vex far ahead, Bolt at the right) cannot be shown | Phase 07 (athletes; rivals in the world) |
| 3 | The racer shows the rest pose of the temporary rig in some frames (after-swap: arms out, in the air); no boot glow or trails | Phase 07 (athletes and animation); trails and glow: V01, Phases 07 and 09 |
| 4 | Display type: the engine font in a bold italic FontVariation, not the licensed display font; the ordinal suffix is not set smaller as in the art | KI-008 (font licence); final HUD art Phase 09 |
| 5 | Panel art: flat slanted StyleBoxFlat panels without textures, cut corners, stopwatch icon or motion polish | Phase 09 (final HUD art) |
| 6 | FLOW panel in its empty state: unlit segments, no value, no combo `xN`, no readiness text | Phase 02 (FLOW source) |
| 7 | Module icon and cooldown: the slot is hidden | Phase 06 (modules) |
| 8 | Scenery: greybox course, flat sky, neutral grey asphalt; no train, crowd, bridge, banners, ramp, token, chevrons or Metro Madness lighting | Phase 08 (world) |
| 9 | `LAP 1/3` is `RACE 1`; the example time, standings and FLOW are real state; the row order follows the real ranking (only slot 0 has recorded hit scripts, so BLAZE is the one that drops) | Not a defect: VISUAL_REFERENCE_MAP 5, items 1, 2 and 4 |
| 10 | `087 KM/H` is `043 KM/H`: the real forward speed 12 m/s x 3.6 | Not a defect: VISUAL_REFERENCE_MAP 5, item 5 |
| 11 | The closed-circuit outline is a slim point-to-point progress bar with the three checkpoint marks of the real course; branches appear when the course has them | Not a defect: VISUAL_REFERENCE_MAP 5, item 3 |
| 12 | The track vanishes higher in the frame than in the art (about 27 % of the height in the one-racer shot against about 40 %); the camera keeps the parameters of TD-038 | Camera: Phases 01 and 02 (owning phase in VISUAL_REFERENCE_MAP 2); not changed in this task |

The captures are not paired with a frame-time report: this task changes no rendering or effects, and the final
visual comparison of C05 with its frame-time report belongs to Phase 09 (VISUAL_REFERENCE_MAP 4.7).
