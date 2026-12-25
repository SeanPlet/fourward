# 01-stress-corridor: record of the captures

One row per capture, with the fields of `docs/VISUAL_REFERENCE_MAP.md` section 4.6. Every capture is a
**PROTOTYPE with TEMPORARY ASSETS**: a performance prototype of the stress corridor built with the
techniques of 09 (shallow facade shells, instanced crowd, skyline cards, bounded far plane), placeholder
racers, not the art of Phase 08. Each picture carries this label in its top band, drawn by the capture
tooling, with the task, preset, layers, switches, seeds, scenario time and the window size. These captures
are valid for mechanics and performance work only (`docs/VISUAL_REFERENCE_MAP.md` section 4.7). The ids
`s01` to `s09` are the ids of this task (`s` for stress corridor); none of them is a catalogue capture of
section 3.3.

## 1. Fields shared by every capture

These values hold for every row of section 2; a row names only what differs.

| Field | Value |
|---|---|
| Scene | `res://scenes/benchmark/benchmark.tscn` (the benchmark scene with the stress corridor, `BenchStressCorridor`), sheets `res://scenes/capture/stress_corridor_sheet.tscn` |
| Commit | `git rev-parse HEAD` = `61f2372a06f2e1cca37d861bccdd69efa18db1e4`; the working tree had uncommitted changes in every file that affects the captures (all files of this task: `scripts/benchmark/`, `scripts/environment/`, `resources/benchmark/`, `resources/maps/`, `scenes/track_segments/`, `assets/environments/stress_corridor/`) |
| Seed | Composition seed `20261222` (the default of the harness; facades, crowd, skyline, tokens); race seed `20261225` (`resources/benchmark/stress_race.tres`) |
| Settings | Requested sizes 1920x1080 and 1280x720 with `--resolution`; reached root viewport recorded in each JSON beside the picture (`context.root_viewport_size`: equal to the request in all 18); window mode windowed; quality `high` (provisional: MSAA 2x, SSAO, glow, directional shadow 4096 / 150 m); effects: layer `fx` on or off as listed; Forward+ on D3D12 (NVIDIA GeForce RTX 3080 Ti, driver 32.0.16.2147); Godot 4.8-stable (steam) editor binary, `--disable-vsync` |
| Camera | The follow camera of task `01-follow-camera` on the local racer (slot 3, Echo) with `resources/camera/follow_camera_config.tres`: 7.2 m behind, 4.5 m above, vertical FOV 62 degrees, pitched 15.5 degrees down, focus height 1.5 m; far range 1000 m (the bounded far plane of the corridor). With `--simulation=off` it follows the kinematic stand-in of the local racer |
| Lighting | `CorridorSkyline.make_environment()`: procedural sky (top `(0.3, 0.5, 0.92)`, horizon `(0.9, 0.84, 0.9)`), radiance map 128, ambient light from the sky, filmic tone mapping, haze fog density 0.0012 in `(0.86, 0.8, 0.9)` that does not tint the sky; one warm directional sun (rotation `(-46, -34, 0)` degrees, colour `(1.0, 0.94, 0.84)`, energy 1.1, shadows on) — warm daylight |
| Game state | Fixture: the recorded race of `BenchStressRace` (`resources/benchmark/stress_race.tres`: course `stress_corridor_01`, scripts `stress_0` to `stress_3`, 18 m/s) frozen by `freeze_at(6.0)` at scenario time 6.0 s = tick 360 (60 ticks per second; 180 countdown ticks, so 3.0 s of race): a fresh race stepped to tick 360, every emitter restarted with its fixed seed and stopped after one lifetime. The four racers run side by side at about 49.6 m in lanes 0 to 4 except lane 2 (slot 0 lane 1, slot 1 lane 0, slot 2 lane 3, slot 3 lane 4); HUD (when on) shows `4TH / 4`, standings Blaze, Vex, Bolt, Echo, `RACE 1`, `00:03.000`, `065 KM/H` (18 m/s), an empty FLOW meter. The train has moved 30 m along lane 4 (its first car is about 100 m ahead of the camera) |
| Warm-up and run | `--warmup=1 --duration=1`; the picture is taken after the measured interval |

Command of every capture (the arguments of the row go where `<layer arguments>` stands):

```
tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution <1920x1080|1280x720> --disable-vsync -- --preset=stress_representative <layer arguments> --warmup=1 --duration=1 --label=capture-<id> --out=res://development/autonomy/evidence/01-stress-corridor/captures/<file>.json --capture=res://development/autonomy/evidence/01-stress-corridor/captures/<file>.png
```

The output lines are in `COMMANDS.md` sections 5.3 and 6.5 (s01 and s09 were taken again after the change
of section 6.4). Every run printed `BENCH_RESULT valid=true`.

## 2. One row per capture

All pictures were opened and looked at by the worker of session 6 (2026-12-25); both sizes of an id show
the same picture at their size, and the label of each names its own size.

| Capture id and file | Reference | Layers and switches (`<layer arguments>`) | Composition hash | Result: what the picture shows |
|---|---|---|---|---|
| s01 `captures/s01_stress-corridor_all-layers_1920x1080.png`, `..._1280x720.png`; comparison `comparisons/cmp_s01_17-live-race_<size>.png` | `17_live_race.png`, only for the separation of near, middle and far scenery (section 3) | none: all seven layers, simulation on, HUD on | 9ce9234277b4 | Four racers in four lanes (purple Vex and red Blaze at the left, yellow Bolt and cyan Echo right of centre) with coloured boot trails and sparks; HUD shell with real race data (`4TH / 4`, standings, `RACE 1`, `00:03.000`, progress bar, FLOW, `065 KM/H`); railings with pink and white boards; two blue overhead signs with yellow duck bands, a token glow between them, a red barrier; an overhead structure with a yellow and black banner; facades with lit windows on both sides, trees, banners; the near crowd stand at the right; towers in haze at the vanishing point. The PROTOTYPE label sits in the top band and covers no HUD element |
| s02 `captures/s02_stress-corridor_scenery-only_1920x1080.png`, `..._1280x720.png` | none (prototype) | `--layers=track,facades,crowd,skyline --simulation=off --hud=off` | e5216a9ade66 | The scenery of s01 without racers, train, effects and HUD, from the camera on the stand-in (a few metres further on: 54 m): five lanes, railings, the blue signs, the token, the red barrier, the gantry banner, facades, trees, the near stand with its figures in coloured shirts |
| s03 `captures/s03_stress-corridor_layer-track_1920x1080.png`, `..._1280x720.png` | none | `--layers=track --hud=off` | 802bc7782097 | Tier A alone: track surface with five lanes and lane lines, railings on both edges, the hazards (blue overhead signs, red barrier, more hazards further on), the token, a gantry far ahead; below the horizon only the ground colour of the sky |
| s04 `captures/s04_stress-corridor_layer-facades_1920x1080.png`, `..._1280x720.png` | none | `--layers=facades --hud=off` | 2bbcfbc295ca | Tier B facades alone: shallow facade shells with window textures in blue, pink, purple and beige on both sides, sidewalks and the street, pink and green tree crowns, cyan and purple banners, the overhead structure with its banner; no track, no crowd |
| s05 `captures/s05_stress-corridor_layer-crowd_1920x1080.png`, `..._1280x720.png` | none | `--layers=crowd --hud=off` | 4f8be44ad83b | The crowd alone: the near stand at the right with instanced low-poly figures in varied shirt colours (MultiMesh with shader variation), a second group on a stand far ahead at the left, small far crowd cards at the vanishing point |
| s06 `captures/s06_stress-corridor_layer-skyline_1920x1080.png`, `..._1280x720.png` | none | `--layers=skyline --hud=off` | 8097c35f2094 | Tier C alone: tower silhouettes in pastel pink, mauve and lavender in two depth layers on both sides, the farther ones lighter in the haze; the bounded far plane and the sky |
| s07 `captures/s07_stress-corridor_layer-train_1920x1080.png`, `..._1280x720.png` | none | `--layers=train --hud=off` | 9701e18f6e3c | The moving hazard alone: the magenta train seen end-on about 100 m ahead in lane 4, on its two rails (the three cars stand in one line, so the first hides the others) |
| s08 `captures/s08_stress-corridor_layer-racers_1920x1080.png`, `..._1280x720.png` | none | `--layers=racers --hud=off` | 707fd3e945ea | The four rigged placeholder racers alone, in their four colours and running poses, at the places of s01 |
| s09 `captures/s09_stress-corridor_layer-fx_1920x1080.png`, `..._1280x720.png` | none | `--layers=fx --hud=off` | 0f99c4c68728 | The capped effects alone (taken again after section 6.4): the four boot trails in the racer colours with their sparks, the ground streaks and the token glow ahead, where s01 shows them |

## 3. The composition sheets

| Field | Value |
|---|---|
| Files | `comparisons/cmp_s01_17-live-race_1920x1080.png`, `comparisons/cmp_s01_17-live-race_1280x720.png` (each 1920x1948) |
| Reference | `Fourward_Development_Pack_V5_3/references/approved_pitch/17_live_race.png`, scaled uniformly to 540 pixels high and centred (a missing column padded); not copied anywhere else |
| Scene | `res://scenes/capture/stress_corridor_sheet.tscn` (script `scripts/capture/stress_corridor_sheet.gd`) |
| Commands | `tools/dev/capture res://scenes/capture/stress_corridor_sheet.tscn -- --size=1920x1080 --commit=61f2372+uncommitted` and the same with `--size=1280x720` (outputs in `COMMANDS.md` sections 5.4 and 6.5) |
| What is compared | Only the separation of near, middle and far scenery: rows reference beside s01, s03 (near, tier A) beside s04 (middle, tier B facades), s05 (crowd, tier B and C) beside s06 (far, tier C skyline); each panel 960x540 |
| Labels | Header `COMPOSITION SHEET: the separation of near, middle and far scenery only. Nothing else is compared.` and `In-engine panels: PROTOTYPE, TEMPORARY ASSETS (...)`; per panel `REFERENCE (concept art, not in-engine): 17_live_race.png` or `IN-ENGINE: 01-stress-corridor <id> 61f2372+uncommitted <size> seed 20261222` with the tier it shows; a footer naming what is compared and what is not (art, colours, materials, characters, HUD, framing) and the capture conditions |
| Result | Both opened (session 6): complete, every label readable, nothing clipped. By eye the corridor has the three bands of the reference: a clear near band (track, hazards, racers), a middle band (facades, trees, banners, overhead structure, stands) and a far band (towers that fade into haze). Art, colours and characters differ, as expected of a prototype; this is no art verdict |

Verdicts on these pictures belong to the reviewer (`VISUAL_REVIEW.md`, 13 section 5); this record states what
the worker saw.
