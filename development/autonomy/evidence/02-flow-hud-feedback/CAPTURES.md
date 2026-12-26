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

The pictures are those of the second complete run (COMMANDS.md 9.4), made after two fixes found by opening the
first ones (COMMANDS.md 9.1 and 9.3): the indicators of rivals behind the camera lay on each other, and the FLOW
panel grew past its width at a full meter. Every row below describes the file of that second run. Each picture
carries the label of three yellow lines at the top centre: `IN-ENGINE | TEMPORARY ASSETS: placeholder racer,
greybox, engine font, first effects | not final art`, then `02-flow-hud-feedback <catalogue> <state> |
ed9cab9-dirty | <size> | seed <seed> | tick <tick> | <scripts>`, then the reduced-effects line (and the fill note
from race second 30 where it applies). The FLOW panel stands bottom left (512 x 144 px on the 1080 canvas), the
callouts above it, the rank board top left, RACE 1 with the time and the progress bar top right, km/h bottom right.

### 2.1 At 1920x1080

| Capture | State (log line) | What the worker saw when opening the file |
|---|---|---|
| `captures/c05_flow-hud_flow-empty_1920x1080.png` | `skilled`, tick 300 (race 2.000 s), meter 0, no grant yet | Rank `1ST / 4` with BLAZE (red, highlighted, local), VEX (purple), BOLT (yellow), ECHO (cyan); `RACE 1`, `00:02.000`; FLOW panel in its empty state: title FLOW, ten unlit segments with the slanted threshold mark after the fourth, no tier, value, status or combo; `043 KM/H`. The red placeholder racer runs left of the middle towards blue and red blockers and an orange low bar; no callout, indicator or effect; the centre corridor holds no HUD |
| `captures/c05_flow-hud_callout-perfect-slide_1920x1080.png` | `skilled`, tick 504, 15 / 100, COMBO 1, ×1, callout `PERFECT SLIDE +15 FLOW` | Callout above the FLOW panel: a short flat magenta bar (the slide shape), `PERFECT SLIDE` in white display type, `+15 FLOW` in gold below; panel `FLOW ×1`, `15 / 100`, first segment lit cyan, `COMBO 1`, no status. The racer slides in the left-middle lane and is hidden by the near blue sign except one forearm (KI-051, sign hides the racer in a slide; owners Phase 04 and 08) |
| `captures/c05_flow-hud_flow-below-40_1920x1080.png` | `skilled`, tick 516, 15 / 100 (below 40), COMBO 1 | Same panel (`FLOW ×1`, `15 / 100`, one cyan segment, no READY) and the same callout still shown (1.2 s); the racer now visible on its back in the slide pose beside the blue sign; red blockers ahead |
| `captures/c05_flow-hud_callout-perfect-dodge_1920x1080.png` | `skilled`, tick 605, 30 / 100, COMBO 2, skid held (charge 0), sparks 19 tier 1, trail 20 `TIER_1` | Callout with a yellow slash (the dodge shape), `PERFECT DODGE`, `+15 FLOW`; panel `30 / 100`, three segments lit cyan to blue, `COMBO 2`. The racer runs between two near red blockers; small blue cube sparks at the shoes, three white unlit ring pips on the ground behind the feet, two cyan dashed trail streaks behind; rank `4TH / 4` (BLAZE last at this tick) |
| `captures/c05_flow-hud_flow-ready_1920x1080.png` | `skilled`, tick 695, 45 / 100, READY, COMBO 3, ×2 | Panel `FLOW ×2`, `45 / 100`, four segments lit cyan to blue up to the threshold mark, `READY` in cyan display type left of `COMBO 3`; callout `PERFECT SLIDE +15 FLOW` above. The racer slides under a blue sign in the middle lane, its head and torso hidden by it (KI-051) |
| `captures/c05_flow-hud_boost-active_1920x1080.png` | `skilled`, tick 729, boost running, 5 / 100, 16 speed lines, FOV 63.19 (+1.19), trail 20 `BOOST` | Panel `FLOW ×2`, `5 / 100`, no segment lit, `BOOST` in cyan, `COMBO 3`; the slide callout still shown; `052 KM/H`. Two straight cyan trail streaks run from the racer's feet to the bottom edge; thin pale-blue speed lines at the edges of the picture only (top right, right, bottom); the centre is clear |
| `captures/c05_flow-hud_callout-clean-landing_1920x1080.png` | `skilled`, tick 3178, the landing and the trick of the marked launch in one tick, `CLEAN LANDING, TRICK +40 FLOW`, boost running, markers VEX, BOLT, ECHO | Two callouts: `TRICK` with a cyan dot and `+40 FLOW` (the first callout of the tick takes the FLOW of the tick), below it `CLEAN LANDING` with a pale square and no amount; panel `FLOW ×5`, `55 / 100`, five segments lit, `BOOST`, `COMBO 21`. The racer runs on the green landing zone; a wavy cyan boost trail behind; pale speed lines at the edges; at the bottom centre three indicators side by side, BOLT (yellow), VEX (purple), ECHO (cyan), each a small down arrow with its name above, readable and apart |
| `captures/c05_flow-hud_callout-trick_1920x1080.png` | the same tick 3178 as the row above | The same picture as the row above (both callouts of that tick, the same panel and indicators); the label names `callout-trick` |
| `captures/c07_flow-hud_overdrive-ready_1920x1080.png` | `skilled-fill`, tick 2034 (race 30.900 s), 100 / 100, OVERDRIVE READY, COMBO 15, ×5, gold accent | Label line 3: `FLOW filled through the test entry point at race second 30`. Panel `FLOW ×5`, `100 / 100`, all ten segments gold with the threshold mark, `OVERDRIVE READY` in gold display type with a clear gap before `COMBO 15`, gold rules at the top and bottom of the panel; `051 KM/H`. The racer runs towards a purple greybox block; the fading cyan streaks of the last boost behind (trail source none); indicators BOLT, VEX, ECHO apart at the bottom centre; an orange greybox box beside the speed panel |
| `captures/c07_flow-hud_overdrive-active_1920x1080.png` | `skilled-fill`, tick 2176 (race 33.267 s), Overdrive running, 0 / 100, trail 20 `OVERDRIVE`, accent 12, 16 lines, FOV 64.38 (+2.38) | Panel `FLOW` (no tier: the combo is spent), `0 / 100`, no segment lit, `OVERDRIVE` in gold, gold rules on the panel; callout `PERFECT DODGE` (yellow slash) without an amount (no FLOW was paid in the tick of its event: the shot is 0.5 s after the first tick of the Overdrive, the meter is 0 in the log and a paid grant after the start would have raised it, and the callout lasts 1.2 s, so the dodge was confirmed while the meter stood at 100 before the Overdrive started, where a full meter steps the combo and pays nothing, `meter_full_combo_only`, `docs/FLOW_SYSTEM.md` section 14; inferred from the logged values, the log does not print the record). Behind the racer a wide band of gold and red (athlete accent) streaks; gold speed lines at the edges only; indicators BOLT, VEX, ECHO apart at the bottom centre; `053 KM/H` |
| `captures/c07_flow-hud_overdrive-active-reduced_1920x1080.png` | `skilled-fill-reduced`, the same tick 2176, reduced effects ON | Label `reduced effects ON`. The same HUD (`OVERDRIVE`, `0 / 100`, gold rules, `PERFECT DODGE`, the three indicators); no trail, no accent streaks and no speed lines; the wider view of the Overdrive stays (FOV 64.38 in the log; the field of view is turned off only by reduced motion) |
| `captures/c06_flow-hud_powerstep-tier-1_1920x1080.png` | `chain` (chain course), tick 512, charge 1, sparks 3 tier 1, pips 1 lit / 2 unlit, trail 4 | Label line 3: `chain course of the Powerstep tests`. Panel `FLOW ×1`, `10 / 100`, one segment, `COMBO 1`; rank `4TH / 4`. The racer runs right of the middle past red blockers; behind its feet one lit cyan square pip and two white ring pips; a few small blue cube sparks on the track; no callout (a tier-1 qualification has none) |
| `captures/c06_flow-hud_powerstep-tier-2_1920x1080.png` | `chain`, tick 592, charge 2, sparks 5 tier 2, pips 2 lit / 1 unlit, trail 6 | Panel `FLOW ×1`, `20 / 100`, two segments, `COMBO 2`. Two lit purple triangle pips and one white ring pip behind the feet; small purple triangle sparks; a near red blocker on the right; no callout |
| `captures/c06_flow-hud_gold-step_1920x1080.png` | `chain`, tick 673, charge 3 (Gold Step), `GOLD STEP +10 FLOW`, sparks 4 tier 3, pips 3 lit, trail 4 | Callout with a gold backslash (the Gold Step shape), `GOLD STEP`, `+10 FLOW`; panel `FLOW ×2`, `30 / 100`, three segments, `COMBO 3`; rank `3RD / 4`. Three lit gold hexagon pips behind the feet and small gold sparks on the track |
| `captures/c06_flow-hud_gold-step-reduced_1920x1080.png` | `chain-reduced`, the same tick 673, reduced effects ON, trail 0 | Label `reduced effects ON`. The same HUD and callout; the three gold pips and the four sparks stay (pips are essential; four sparks are within the reduced cap of 6); the faint trail of the other picture is gone (log `trail=0`), so the two pictures look almost the same |

### 2.2 At 1280x720 (the canvas of 1920x1080 drawn at two thirds)

Each picture holds the same state, tick and values as its row in 2.1 (the logs give the same values; the label
names `1280x720`). What the worker checked in each: the same layout at two thirds of the size, whether every text
and shape still reads, and the smallest text.

| Capture | What the worker saw when opening the file |
|---|---|
| `captures/c05_flow-hud_flow-empty_1280x720.png` | FLOW panel empty (title, ten unlit segments, the mark after four); rank, race, time, progress and `043 KM/H` read clearly; the racer runs left of the middle; nothing in the centre |
| `captures/c05_flow-hud_callout-perfect-slide_1280x720.png` | `PERFECT SLIDE` with the magenta bar and `+15 FLOW` (16 px) read; `FLOW ×1`, `15 / 100`, `COMBO 1`; the racer hidden by the near blue sign but for a forearm (KI-051) |
| `captures/c05_flow-hud_flow-below-40_1280x720.png` | The same panel and callout; the racer in the slide pose beside the blue sign |
| `captures/c05_flow-hud_callout-perfect-dodge_1280x720.png` | `PERFECT DODGE` with the yellow slash, `+15 FLOW`; `30 / 100`, three segments, `COMBO 2`; the cyan trail streaks and small blue sparks behind the racer; the three ring pips are tiny at this size (a few pixels each) |
| `captures/c05_flow-hud_flow-ready_1280x720.png` | `READY` in cyan and `COMBO 3`, four segments up to the mark, `FLOW ×2`, `45 / 100`; the racer sliding under the blue sign (KI-051) |
| `captures/c05_flow-hud_boost-active_1280x720.png` | `BOOST`, `5 / 100`, no segment lit; the two cyan boost streaks; faint speed lines at the right and bottom edges; `052 KM/H` |
| `captures/c05_flow-hud_callout-clean-landing_1280x720.png` | `TRICK` (cyan dot, `+40 FLOW`) above `CLEAN LANDING` (pale square); `FLOW ×5`, `55 / 100`, `BOOST`, `COMBO 21`; the indicators BOLT, VEX, ECHO apart at the bottom centre; their names are the smallest text (14.7 px), close together but readable on the green landing zone |
| `captures/c05_flow-hud_callout-trick_1280x720.png` | The same picture as the row above, labelled `callout-trick` |
| `captures/c07_flow-hud_overdrive-ready_1280x720.png` | Ten gold segments, `100 / 100`, `OVERDRIVE READY` in gold with a clear gap before `COMBO 15`, gold rules on the panel; the purple greybox block ahead; indicators apart at the bottom centre |
| `captures/c07_flow-hud_overdrive-active_1280x720.png` | `OVERDRIVE` in gold, `0 / 100`, `FLOW` without a tier; `PERFECT DODGE` without an amount; the gold and red streak band behind the racer; gold speed lines at the edges (one passes beneath the rank board, which is drawn over it) |
| `captures/c07_flow-hud_overdrive-active-reduced_1280x720.png` | The same HUD; no trail, accent or speed lines; label `reduced effects ON` |
| `captures/c06_flow-hud_powerstep-tier-1_1280x720.png` | `FLOW ×1`, `10 / 100`, `COMBO 1`; behind the feet one lit cyan square pip and two white rings, and a few cyan sparks: the shapes are small at this size (the colour carries the tier; the shapes read at 1080) |
| `captures/c06_flow-hud_powerstep-tier-2_1280x720.png` | `FLOW ×1`, `20 / 100`, `COMBO 2`; two lit purple triangle pips and one white ring; small purple triangle sparks |
| `captures/c06_flow-hud_gold-step_1280x720.png` | `GOLD STEP` with the gold backslash and `+10 FLOW`; `FLOW ×2`, `30 / 100`, `COMBO 3`; three gold hexagon pips and small gold sparks |
| `captures/c06_flow-hud_gold-step-reduced_1280x720.png` | The same as the row above (pips and sparks stay under reduced effects; the faint trail is gone); label `reduced effects ON` |

Smallest text at 1280x720 (from the logs, `smallest_text_px`): 14.7 px (the names of the indicators) in the five
pictures with indicators; 16.0 px (the FLOW amount of a callout) in those with a callout amount; 17.3 px otherwise.

### 2.3 The comparison sheets (VISUAL_REFERENCE_MAP 4.5)

Every sheet is 1920 px wide: a yellow header (`FLOW HUD COMPARISON (C0x, task 02-flow-hud-feedback): binding,
states, layout, hierarchy, readability, the clear centre and the effect caps.` and `The in-engine panel shows
IN-ENGINE | TEMPORARY ASSETS: ... | not final art.`), the reference on the left under `REFERENCE (concept art, not
in-engine): <file>` with the part compared, the capture on the right under `IN-ENGINE: 02-flow-hud-feedback <c0x>
ed9cab9-dirty <size> seed <seed>` with its state line, both panes 960x540 (the same 16:9 aspect), and at the bottom
`Known differences, each with the phase that owns it:` with the lines of `FlowCapture.differences_of` (5 lines for
c05, 6 for c06 and c07, whose sheets are 912 px tall). The sheets of the 1280x720 run hold the 720 capture scaled into
the same pane (slightly softer); otherwise they match their 1080 twins.

| Sheet (both sizes) | Reference and part | What the worker saw |
|---|---|---|
| `comparisons/cmp_c05_17-live-race_1920x1080.png`, `..._1280x720.png` | `17_live_race.png`, the whole picture (835x470) | Left: the concept live race (`3RD /4` with portraits BLAZE, VEX, ECHO highlighted, BOLT; `LAP 1/3`, `00:24.317`, minimap; a lightning module icon at the left; `FLOW ×2` slanted panel with 7 segments cyan to purple bottom left; `087 KM/H`). Right: flow-ready at tick 695 (`FLOW ×2`, `45 / 100`, four segments, `READY`, `COMBO 3`, the slide callout above). Same corners and hierarchy; the in-engine panel adds the value, the threshold mark, the status and the combo, and the callout region above it |
| `comparisons/cmp_c05_page-02_1920x1080.png`, `..._1280x720.png` | `page-02.png`, the live-race picture x 40 to 758, y 155 to 558 | The same concept picture as on the sheet above, cut from page 2, beside the same flow-ready capture |
| `comparisons/cmp_c05_page-06_1920x1080.png`, `..._1280x720.png` | `page-06.png`, the live-race picture x 40 to 817, y 152 to 590 | The same concept picture again (page 6), beside the same flow-ready capture |
| `comparisons/cmp_c06_page-07_1920x1080.png`, `..._1280x720.png` | `page-07.png`, the whole page (1200x675); compared: the POWERSTEP panel and the reward callouts | Left: page 7 (`The runner's equivalent of drifting.`, cards POWERSTEP, PERFECT DODGE, AERIAL TRICKS, RAIL GRIND with baked `+15` and `TRIC +10 FL` texts, the bottom panel `FLOW ×3 100 / 100` with 12 segments and `OVERDRIVE READY`). Right: gold-step at tick 673 (`GOLD STEP +10 FLOW` callout, three gold pips and gold sparks, `FLOW ×2`, `30 / 100`, `COMBO 3`). The state line of the capture reads `FLOW 30 / 100 , 3RD / 4` (a stray space where the panel shows no status; a text of the sheet only) |
| `comparisons/cmp_c07_page-07_1920x1080.png`, `..._1280x720.png` | `page-07.png`, the whole page; compared: the FLOW panel (FLOW ×3, 100 / 100, OVERDRIVE READY) | Right: overdrive-ready at tick 2034: `FLOW ×5`, `100 / 100`, ten gold segments, `OVERDRIVE READY` in gold and `COMBO 15`, gold rules. The in-engine panel reads like the page-7 panel (title with the multiplier, value, segmented meter, OVERDRIVE READY), all segments gold instead of 8 cyan and 4 gold |
| `comparisons/cmp_c07_page-06_1920x1080.png`, `..._1280x720.png` | `page-06.png`, the live-race picture | Right: overdrive-active at tick 2176: `OVERDRIVE` in gold, `0 / 100`, `PERFECT DODGE`, the gold and red trail band, gold speed lines at the edges, the indicators BOLT, VEX, ECHO apart at the bottom centre |

## 3. Differences from the references, each with its owning phase

On every sheet (`FlowCapture.differences_of`, common lines):

1. Athlete models, poses, portraits and emblems: Phase 07. Rivals are not drawn in the world yet (recorded scripts);
   the offscreen indicators show them.
2. Display type: the engine font stands in for the licensed font (KI-008). Final HUD art and the final sparks,
   trails, speed lines and flash: Phase 09 (first shapes here).
3. Scenery, crowd, trains, banners and lighting of Metro Madness: Phase 08 (greybox here). Module icon and cooldown:
   Phase 06 (slot hidden).
4. Real state instead of the example values of the art (VISUAL_REFERENCE_MAP 5): RACE n, time, km/h, FLOW; 10
   segments with the READY mark after 4 (item 8).

C05 sheets: the local racer is BLAZE (slot 0, the skilled script of task 02-skilled-vs-safe), not ECHO in third
place as in the art. C06 sheets: the chain course of the Powerstep tests (no three dodge rows of the greybox course
lie within the 1.8 s chain gap of a Gold Step); page 7 shows concept pictures (streaks, baked +15 FLOW and TRICK
texts, item 7), here capped sparks, pips and trails. C07 sheets: FLOW filled to 100 through the test entry point at
race second 30 (the skilled script never reaches 100), whose BOOST press starts the Overdrive; page 7 draws 12
segments, gold from the ninth, here 10 segments with the READY mark after 4, all gold at a full meter (item 8).

Seen when opening the pictures (not on the sheets):

| Difference | Where | Owner |
|---|---|---|
| A near blue sign hides the sliding racer (only a forearm, or the legs, show) | `callout-perfect-slide`, `flow-ready` at both sizes | KI-051 (open; Phase 04 and Phase 08) |
| `LAP 1/3` and the minimap of the art; here `RACE n` and the progress bar | every picture | Phase 01 decision of the race panel (task 01-hud-shell, not changed here) |
| The pips and sparks are a few pixels at 1280x720; the tier reads by colour there and by shape at 1080 | `powerstep-tier-1`, `-tier-2`, `gold-step` | Phase 09 (final effects) |
| The names of the indicators are the smallest text (14.7 px at 1280x720) and stand close together | the five pictures with indicators | Phase 09 (final HUD art); the layout keeps them apart (COMMANDS.md 9.1) |
| TRICK and CLEAN LANDING come in the same tick of the marked launch, so one picture shows both callouts | `callout-trick`, `callout-clean-landing` | none: the state of the skilled script (both events confirmed in tick 3178) |

Nothing in these pictures is final art.
