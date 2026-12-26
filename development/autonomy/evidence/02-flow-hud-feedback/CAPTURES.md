# Captures of task 02-flow-hud-feedback (C05, C06, C07; docs/VISUAL_REFERENCE_MAP.md 3.3, 4)

Every picture is an **in-engine capture with temporary assets** (placeholder racer, greybox course, engine font,
first effect shapes): valid for mechanics gates only (13 section 3). Nothing here is final art.

## 1. What is common to every capture (section 4.6 fields)

| Field | Value |
|---|---|
| Scene | `res://scenes/capture/flow_capture.tscn` (script `res://scripts/capture/flow_capture.gd`, which extends the HUD fixture `scripts/capture/hud_capture.gd`); the real shell `res://scenes/app/game_manager.tscn` with its race screen, HUD, effects and follow camera |
| Commit | `git rev-parse HEAD` = ed9cab9b0ac5 (`ed9cab9`), working tree with the uncommitted changes of this task in the files that affect the captures (label `ed9cab9-dirty`) |
| Seeds | skilled races: race seed 20261216 (the seed of `skill_skilled`); chain races: 20261226 (`scenes/capture/flow_capture_chain_script.tres`); effects seed = race seed + slot (0) |
| Settings | requested 1920x1080 and 1280x720 windows, reached root viewport 1920x1080 and 1280x720, canvas 1920x1080 in both (stretch `canvas_items`, aspect `expand`); windowed; D3D12, Forward+, NVIDIA GeForce RTX 3080 Ti; Godot v4.8.stable.steam.6b1d9928d; effects as data (`assets/effects/racer_effects.tres`); reduced effects off except the `*-reduced` shots |
| Camera and lighting | the follow camera of the race screen with `resources/camera/follow_camera_config.tres` (vertical FOV 62 degrees, boost +1.5, Overdrive +3.0, TD-052); the light and sky of the race screen (Phase 01 greybox set-up) |
| Game state | fixture races driven by recorded scripts tick by tick (no AI), one tick per frame of 1/60 s; local racer BLAZE (slot 0); rivals VEX, BOLT, ECHO on `clean_05`, `clean_07`, `clean_09`. Races: `skilled` (`skill_skilled` on greybox), `skilled-fill` and `skilled-fill-reduced` (the same, with 3 x 40 FLOW handed to the economy through the test entry point at race second 30), `chain` and `chain-reduced` (the chain course of the Powerstep tests through `GameManager.course_override`) |
| Commands | `tools/dev/capture res://scenes/capture/flow_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/02-flow-hud-feedback/captures --cmp-dir=res://development/autonomy/evidence/02-flow-hud-feedback/comparisons --commit=ed9cab9-dirty --log=res://development/autonomy/evidence/02-flow-hud-feedback/flow_capture_1920x1080.log` and the same with `1280x720` and `flow_capture_1280x720.log`; both exit 0, `FLOW_CAPTURE_RESULT shots=15 comparisons=6 saved=21 of=21 failed_checks=0` |
| Checks of each shot | the FLOW panel shows the value, segments, status, combo, tier and gold accent of the state (or its empty state); the corner layout; no panel, callout, indicator or speed line in the centre corridor; no callout over a panel; effects at or below their caps; with reduced effects no trail, accent, speed line, flash or shake (the `FLOW_CAPTURE_SHOT` lines of the logs) |
| Smallest text at 1280x720 | 14.7 px (22 px on the 1080 canvas: the names of the offscreen indicators, type `HudMarker`) where an indicator shows; 16.0 px (24 px, callout amount) or 17.3 px (26 px) otherwise |

## 2. The captures (date 2026-12-26; opened and described by the worker)

| Capture | State (log line) | What the worker saw when opening the file |
|---|---|---|
| `captures/c05_flow-hud_flow-empty_1920x1080.png` | `skilled`, tick 300 (race 2.000 s), meter 0, no grant yet | Label of three yellow lines at the top centre (IN-ENGINE, TEMPORARY ASSETS ... not final art; `02-flow-hud-feedback c05 flow-empty`, commit, size, seed, tick 300, `skill_skilled + 3 rivals`; reduced effects off). Top left rank `1ST / 4` with rows BLAZE (red, highlighted, local), VEX (purple), BOLT (yellow), ECHO (cyan); top right `RACE 1`, `00:02.000` and the progress bar with gate ticks; bottom left the FLOW panel in its empty state: title FLOW, ten unlit segments with the threshold mark after the fourth, no value, no status, no combo; bottom right `043 KM/H`. The red placeholder racer runs in the middle lane towards blue and red blockers and an orange low bar; no callout, no indicator, no effect; the centre corridor holds no HUD |

(The remaining 14 captures at 1920x1080, the 15 at 1280x720 and the 12 comparison sheets are described in the next
session: see the handover.)
