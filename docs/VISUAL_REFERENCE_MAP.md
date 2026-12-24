# Visual reference map

_Written by task `00-visual-reference-map` on 2026-12-18 at repository HEAD `6aa656f` and completed at `ca58dcb`. It fulfils the Phase 00 duty
of `08_APPROVED_ART_AND_UI.md` section 7 ("review the complete PDF and scene crops; document a reference-to-scene
mapping") and of `13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md` section 3 ("establish comparison setups early"). On
2026-12-19 all 24 images were opened once more and compared with the entries of section 2; two small changes were
made (`images_inspected.md` section 8)._

This is the index of the approved reference images. A later task uses it to find the reference for a screen, an
athlete or a part of the circuit, to see which in-engine captures it owes, and to see which details of the art
must not be copied. It changes nothing in the approved direction. Where this document and the design pack differ,
the design pack is right.

Short names used below:

- **MASTER** is `MASTER_PROMPT.md`; **08 §4** is section 4 of `08_APPROVED_ART_AND_UI.md`; 01, 02, 03, 05, 07, 09
  and 13 are the other documents of `Fourward_Development_Pack_V5_3/`.
- **Page N** is `approved_pitch/page-NN.png`. All reference paths are relative to
  `Fourward_Development_Pack_V5_3/references/`.
- **Capture ids** (C01, A01, E01, V01) are defined in section 3.3.

Evidence for this document is in `development/autonomy/evidence/00-visual-reference-map/`: `images_inspected.md`
(what was seen in each image, and the PDF check), `reference_probe.json` (measured sizes and colours) and
`COMMANDS.md`.

## 1. Facts that hold for every reference

| Fact | Source |
|---|---|
| All 24 PNGs are concept art, not in-engine screenshots. Pages 2 to 12 say so in their footer: "VISUAL CONCEPT / NOT IN-ENGINE FOOTAGE" | `REFERENCES.md`; seen on the pages |
| The art is a visual target, "not a texture to paste over gameplay". No reference image is ever used as a texture, sprite or UI art | MASTER 1B; `docs/ASSET_LICENSES.md` section 5 |
| Gameplay rules, equal stats, point-to-point races, balance and card rarity come from the specifications, not from labels in the art | `REFERENCES.md`; 08 §1 |
| Priority: the pitch pages and 08 first, then the scene images 13 to 17, then the historical images 01 to 07, each historical image only for the aspect named in `REFERENCES.md`. "When artwork conflicts, the sales pitch and approved contract win" | `REFERENCES.md` |
| The PDF has 12 pages and each matches the page PNG with the same number | `images_inspected.md` section 4 |
| `14_paddock.png`, `15_athlete_selection.png`, `16_start_grid.png` and `17_live_race.png` are pixel-identical regions of `13_streetwear_game_flow.png`. The pictures on pages 3, 4, 5 and on pages 2 and 6 are smaller copies of them. **Compare a capture with the scene file (14 to 17); use the page for the text around it** | `reference_probe.json` (`crops_of_sheet_13`); seen |
| Sizes: pages 1200x675 (exactly 16:9); 14 and 16 are 836x470, 15 and 17 are 835x470 (within 0.001 of 16:9); 13 and six historical images are 1672x941; `03_daylight_railway.png` is 941x1672 (upright) | `reference_probe.json` (`pngs`) |

Owning phases, from 08 §7 and `05_IMPLEMENTATION_PHASES.md`:

| Phase | Visual duty | Temporary assets |
|---|---|---|
| 01 and 02 | Target HUD anchors, theme skeleton, real rank, speed and FLOW binding, camera | Allowed. Their captures prove layout and binding only and are never final evidence |
| 07 | Original streetwear line-up, back silhouettes, boot details, poses; compared with pages 1 and 4 | Final athlete art |
| 08 | Polished Metro Madness with comparable composition, lighting, crowd and sport identity; faithful to pages 5 to 8 | Final environment art |
| 09 | Full interface and broadcast presentation; compared with pages 3 to 12 | Final interface |
| 10 | Comparison and regression across all screens | None |

## 2. One entry per reference image

Each entry gives: the status in `REFERENCES.md`; what the image shows; the screens of the 08 §4 table it governs;
the owning phase; and the in-engine captures that phase must produce. "Measured" colours come from
`reference_probe.json`; "bands" are the mean colours of the top, middle and bottom third of the image.

### 2.1 Approved pitch pages (`approved_pitch/page-01.png` to `page-12.png`)

All twelve have the status **approved primary reference**. The role quoted in each entry is the row of the page
table in `REFERENCES.md`. Pages 2 to 12 share one page design: dark background, rounded panels with a coloured bar
at the left edge, white bold italic titles, a cyan section label at the top right and a pink line along the top.
Section 6.1 gives its measured colours and fonts.

**`page-01.png` (pitch page 1)**

| Field | Content |
|---|---|
| Status | Approved primary. Role (pages 1 and 2): "Logo, athlete silhouettes, sporting premise, gameplay composition" |
| Shows | Cover. The picture fills the upper 74 % of the page; a dark band fills the rest. **Athletes**, chest up, seen from below, overlapping from left to right: Blaze (spiky dark hair with red tips, red and white headband, earring, oversized red jacket with a white jagged emblem and black straps); Vex (purple hair in a high bun, pink headphones, purple cropped jacket with a white four-point star); Bolt (yellow and black cap, wavy blond hair, gold hoop earrings, yellow jacket with black lettering, winking); Echo (spiky cyan hair under a grey beanie, earring, blue and white hoodie, headphones round the neck). **Environment**: towers, a pink airship lettered FOURWARD, an elevated curved track with rows of lamps, a magenta banner with a white crown-like mark, cherry blossom, blue sky with clouds. **Type**: wordmark FOURWARD in white heavy italic capitals; "THE POWER-BOOT RACING LEAGUE" in cyan; a pink rule; "Four friends. One finish line." in white and "Every loser gets stronger." in pink; four short dashes in red, purple, yellow and cyan; a small line "VISUAL PITCH / ONE-MAP VERTICAL SLICE" at the bottom right |
| Palette | Measured: band `#141B2B`; rule `#F84982`; dashes `#EF4444`, `#A855F7`, `#FACC15`, `#38BDF8`. Picture bands (upper two thirds): `#AB82AE`, `#99657E` |
| Governs (08 §4) | Splash. Also the athlete style: MASTER section 5 and 08 §2 name pages 1 and 4 |
| Owning phase | 07 (faces, hair, upper-body outfits); 09 (splash, wordmark); 10 (regression) |
| Captures | C16; A01 with a low-angle bust view of the four for direct comparison |

**`page-02.png` (pitch page 2)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: as page 1. MASTER 1B: "The live HUD must match pitch pages 2 and 6"; 08 §5 is headed "Canonical live HUD (pitch pages 2 and 6)" |
| Shows | Title "A sport built for speed, style and rivalries.", sub-line "Professional powered-foot racing, with a comeback mechanic that changes every round." The live-race picture (a smaller copy of `17_live_race.png`, see that entry for scene and HUD). Three panels: FLOW (red) "Master timing, build kinetic energy and unleash Overdrive."; BUILD (purple) "Draft new boot modules after losing a race."; ROUTE (cyan) "Choose the fast line, the rooftops or the risky shortcut." Line "1–4 human players • Solo with AI • Steam PC target • First to 10 points" |
| Palette | Page design (section 6.1); picture as `17_live_race.png` |
| Governs (08 §4) | Live race |
| Owning phase | 01 and 02 (HUD anchors, binding, camera); 09 (final HUD); 08 (world) |
| Captures | C05, C06, C07, C08 |

**`page-03.png` (pitch page 3)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Paddock menu, diagonal Play treatment" |
| Shows | Title "Welcome to the paddock.", sub-line "An esports-style home screen and a fast path into a race with friends." The paddock picture (a smaller copy of `14_paddock.png`). Right column "PLAY / LOBBY": "A living garage overlooking the circuit. The athletes prepare their boots while the crowd builds outside." and three option cards: SOLO RUSH "Race three AI opponents.", HOST GAME "Invite Steam friends.", JOIN FRIEND "Enter an available lobby." |
| Palette | Page design; picture as `14_paddock.png` |
| Governs (08 §4) | Paddock; Play / lobby; Settings/tutorial (visual language) |
| Owning phase | 09 (07 supplies the athletes, 08 the circuit seen from the garage) |
| Captures | C01, C02, C15 |

**`page-04.png` (pitch page 4)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Four-athlete full-body selection and ready states" |
| Shows | Title "Four colours. Four personalities.", sub-line "Streetwear parkour is the selected direction. Equal starting stats; different identities." The character-select picture (a smaller copy of `15_athlete_selection.png`). Four panels: BLAZE "Fearless crowd favourite", VEX "Mischievous trickster", BOLT "Energetic fan favourite", ECHO "Calculated technical racer". Line "Reserve a racer / Ready up / Host starts" |
| Palette | Page design; picture as `15_athlete_selection.png` |
| Governs (08 §4) | Character select; Play / lobby |
| Owning phase | 07 (the four full-body athletes); 09 (screen) |
| Captures | C03, C02; A01 to A05 |

**`page-05.png` (pitch page 5)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Start grid, race gantry, crowds and lights" |
| Shows | Title "Four athletes. One starting line.", sub-line "A televised sporting event, not a chase or escape." The start-grid picture (a smaller copy of `16_start_grid.png`). Text at the right under the label "METRO MADNESS": "Race lights, spectator stands, original sponsors and a shared countdown set the tone."; "Broadcast intro: Circuit flyover and athlete introductions."; "3 · 2 · 1 · GO: Synchronised start for all racers."; "45–75 seconds: Point-to-point rounds; **lap labels in art are illustrative**." |
| Palette | Page design; picture as `16_start_grid.png` |
| Governs (08 §4) | Start grid; Loading / intro |
| Owning phase | 08 (gantry, stands, train, lighting); 09 (intro, lights, countdown presentation); 07 (rear silhouettes, boots) |
| Captures | C04, C17; A03, A05; E01 for Central Station |

**`page-06.png` (pitch page 6)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Local rear-camera view and approved live HUD". 08 §2: "Preserve the lower-centre rear camera shown on page 6" |
| Shows | Title "The race is always in your hands.", sub-line "A third-person camera, accessible controls, responsive movement and individual speed." The live-race picture, larger than on page 2 (a smaller copy of `17_live_race.png`). Right column: label "LIVE GAMEPLAY", text "Switch lanes, jump, slide and boost through a vibrant circuit with moving trains and ramps." Key list: A / D Lane change; SPACE Jump; S Slide; E + A/D Powerstep; SHIFT Boost / Overdrive; Q Active module |
| Palette | Page design; key chips measured `#283248`; picture as `17_live_race.png` |
| Governs (08 §4) | Live race; Settings/tutorial (control prompts) |
| Owning phase | 01 and 02 (camera, HUD anchors, binding); 09 (final HUD, prompts); 10 (tutorial) |
| Captures | C05, C07, C15, C19; A06 |

**`page-07.png` (pitch page 7)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Skill VFX, segmented FLOW and Overdrive" |
| Shows | Title "The runner’s equivalent of drifting.", sub-line "Good players avoid hazards. Great players turn those hazards into speed." Four panels, each with a small picture: POWERSTEP (red athlete leaning into a skid, red and pink streaks from the boot, half-cut painted lettering along the top edge of the picture that appears to end in "EQUIVALENT)"; "Skid through valid lane changes. Release for a mini-turbo."); PERFECT DODGE (yellow athlete from behind between two trains, yellow callout cut off at "PERF" and "+15"; "Time a late, safe escape to earn FLOW."); AERIAL TRICKS (blue athlete in the air against blue sky, callout "TRIC", "+10 FL"; "Use ramp windows and land cleanly."); RAIL GRIND (purple athlete on a glowing orange rail before a neon city; "Magnetic soles enable technical rail transfers."). Bottom panel: "FLOW ×3" in cyan, "100 / 100", a bar of 12 squares (8 cyan, then 4 yellow), "OVERDRIVE READY" in yellow, "Chain precision actions, then spend stored energy on a burst of speed. A crash breaks the combo." |
| Palette | Page design. The headings use the four accent colours as skill colours on this page only; athlete colours identify people (08 §3) |
| Governs (08 §4) | Live race (skill feedback, FLOW panel, Overdrive state) |
| Owning phase | 02 (FLOW panel states and callouts on the HUD shell); 09 (final effects and HUD); 07 (action poses) |
| Captures | C06, C07; V01, V02; A04 |

**`page-08.png` (pitch page 8)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Metro branches, technical routes and signage" |
| Shows | Title "One city. More than one racing line.", sub-line "Metro Madness: a closed-off urban course with routes that reward different skills and modules." A picture from an elevated viewpoint (not the race camera): three trains (purple and silver at the left, a second in the middle, blue and yellow at the right), a track between them with glowing orange chevrons, a curved bridge across, balconies full of spectators on several levels at the left, a magenta flag with the F mark, a purple board with a mascot, a pink cat-shaped balloon in the sky, pastel towers, cherry blossom. A route diagram: cyan line "MAIN TRACK / SAFE", purple upper branch "ROOFTOP / TECHNICAL", yellow lower branch "SHORTCUT / HIGH RISK", white nodes at start, split, rejoin and end. Captions: MAIN RAILWAY "Reliable, readable obstacles."; ROOFTOP EXPRESS "Jumps, rails and aerial tricks."; INDUSTRIAL JUNCTION "Tighter routes and breakables." |
| Palette | Page design; route colours cyan, purple, yellow |
| Governs (08 §4) | Loading / intro (route silhouette, flyover); Live race (route choices) |
| Owning phase | 08 (districts, branches, signage, crowd terraces); 09 (route graphic in loading and HUD) |
| Captures | C08, C17; E01, E02, E04 |

**`page-09.png` (pitch page 9)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Module draft, card artwork, rarity, selection buttons" |
| Shows | Title "Lose the race. Upgrade the boots.", sub-line "Non-winners choose one match-only module. Better placement earns points; worse placement earns choice." A wide panel: "PIT LANE / MODULE DRAFT" in pink at the left, "4TH PLACE • CHOOSE ONE" at the right. Four cards side by side, each with a picture, a rarity label, a name in white bold italic, one line of effect and a full-width SELECT button: COMMON DOUBLE JUMP "Jump again in mid-air."; RARE ROCKET SLIDE "Turn precise slides into speed." (both with cyan outline and button); EPIC GHOST RUNNER "Phase through compatible hazards."; EPIC FLOW MASTER "Enhance your combo potential." (both purple). The card pictures are the four skill pictures of page 7. Below: "**Illustrative draft UI / actual rarity and card pool are playtest tunables.**" and "1ST 3 pts · no card", "2ND 2 pts · 2 choices", "3RD 1 pt · 3 choices", "4TH 0 pts · 4 choices" |
| Palette | Measured: draft panel `#1C1830`; card body `#252B3D`; buttons `#38BDF8` and `#A855F7` |
| Governs (08 §4) | Module draft |
| Owning phase | 09 (06 supplies the draft logic and card data) |
| Captures | C09, C10, C11, with focus, locked and timeout states |

**`page-10.png` (pitch page 10)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Athlete-coloured championship progress, builds" |
| Shows | Title "Every round changes the story.", sub-line "The first player to reach 10 points wins Grand Rush. Each new race keeps earned modules." No picture. Four rows, each a panel with the name in the athlete colour, a bar of 10 rounded segments, the modules below the bar and the score at the right: BLAZE 7/10 "Quick Recovery"; VEX 6/10 "Double Jump · Rocket Slide"; BOLT 3/10 "Air Dash · Slipstream · Shield"; ECHO 2/10 "Ghost Runner · Near Miss · Air Dash". Panel THE COMEBACK: "The leader is close to the title, but every other racer is assembling a different build." with steps 01 Race, 02 Results + points, 03 Module draft, 04 Next race. Line "**Example standings after race 3.** A championship reset clears all modules and points, keeping rematches fair." |
| Palette | Measured: row panel `#1A2031`; segments `#EF4444`, `#A855F7`, `#FACC15`, `#38BDF8`; unlit segment `#343C50` |
| Governs (08 §4) | Championship; Results |
| Owning phase | 09 (06 supplies scores and builds) |
| Captures | C13, C12 |

**`page-11.png` (pitch page 11)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Commentary tone and duo presentation" |
| Shows | Title "The commentators make every race a story.", sub-line "Original personalities react to confirmed gameplay events, like a live sports broadcast." A banner picture of the two commentators, both with headsets: Jax (dark spiky hair, wide smile, red jacket with a white star; plate "JAX / PLAY-BY-PLAY") and Nova (long purple hair, glasses, dark jacket with purple; plate "NOVA / TECHNICAL ANALYST"), each with a speech bubble (painted text: "ECHO TAKES THE INSIDE LINE! BEAUTIFULLY EXECUTED!" and "THAT'S A PERFECT DODGE COMBO! THE FLOW IS REAL!"). Below: JAX / PLAY-BY-PLAY "Echo takes the inside line! Two positions in one move!"; NOVA / TECHNICAL ANALYST "That Powerstep chain was textbook. Look at that acceleration!" Four panels: OVERTAKES "Lead changes and dramatic comebacks."; SKILL "Perfect dodges, combos and Overdrive."; CHAOS "Legal sabotage, shields and crashes."; FINISH "Photo finishes and championship moments." Line "Varied, event-driven lines. Separate volume, mute and subtitle settings." |
| Palette | Page design; Jax plate pink, Nova plate purple |
| Governs (08 §4) | Broadcast |
| Owning phase | 09 |
| Captures | C18 |

**`page-12.png` (pitch page 12)**

| Field | Content |
|---|---|
| Status | Approved primary. Role: "Podium, trophy, confetti and final results" |
| Shows | Title "A complete playable championship.", sub-line "One polished venue, four athletes, and the entire experience from launch to rematch." A small podium picture: three athletes on dark blocks with lit white numerals 2, 1, 3; the winner in a red jacket in the middle with both fists raised, a purple athlete at the left, an athlete with blue hair in a yellow jacket at the right; a glowing crown outline above the winner; confetti; two spotlight beams; pink and purple haze; crowd silhouettes with raised arms in front. **No trophy and no city can be made out in the picture; the fourth athlete is not shown.** Caption THE PODIUM "Trophy, confetti, final standings, playful awards and a one-click rematch." A list PROPOSED VERTICAL SLICE (1 circuit; 4 athletes; 1–4 players; FLOW + BUILD + ROUTE; Complete match loop; Broadcast experience). Yellow line "Vision: more Grand Prix venues, more modules and deeper competition." |
| Palette | Page design; picture in pink, purple and warm spotlight tones |
| Governs (08 §4) | Podium; Results |
| Owning phase | 09 (07 supplies the victory poses, 08 the city backdrop) |
| Captures | C14, C12; A04 (victory and defeat poses); V01 (confetti) |

### 2.2 Approved scene images (`approved_pitch/13_...` to `17_...`)

All five have the status **additional primary scene reference** (`REFERENCES.md`: "Crops preserve the original
generated scene pixels, not new designs").

**`13_streetwear_game_flow.png`**

| Field | Content |
|---|---|
| Status | Additional primary scene reference (the sheet) |
| Shows | Four pictures in a 2x2 grid with thin light dividers: paddock (top left), character select (top right), start grid (bottom left), live race (bottom right). They are `14` to `17`, pixel for pixel |
| Palette | Bands `#6A577E`, `#7A6689`, `#906F8B` |
| Governs (08 §4) | Paddock; Character select; Start grid; Live race (through its four parts) |
| Owning phase | As for `14` to `17` |
| Captures | None of its own. It is the overview of the player journey; use `14` to `17` for comparison |

**`14_paddock.png`**

| Field | Content |
|---|---|
| Status | Additional primary scene reference (crop) |
| Shows | **Composition**: a garage under a steel truss roof with warm hanging lamps, open at the right toward the circuit. **UI**: logo at the top left (pink slanted F mark, white bold italic FOURWARD, small spaced sub-line "THE POWER BOOT RACING LEAGUE"), about 3 to 47 % of the width; a vertical menu below it: PLAY with a triangle icon on a magenta slanted bar (about 3 to 25 % of the width), SETTINGS with a gear icon, QUIT with an icon. **Athletes**, filling the right 70 %: Blaze standing with his back half turned (red jacket with a white star, dark cargo trousers, red and white boots); Bolt crouching to fasten a yellow boot (cap with glasses, yellow jacket); Vex sitting on a case (purple ponytail, headphones round the neck, purple jacket, purple boots); Echo in the foreground fastening a boot whose sole glows cyan (dark hair with a cyan streak, blue hoodie with white marks, black cargo trousers, fingerless gloves, wristwatch). **Props**: flight cases with the F mark, yellow bottles. **Environment**: a viaduct with a FOURWARD banner, two tiers of grandstand with a crowd, magenta hanging banners with the F mark, pastel skyline, cherry blossom, blue sky; a staff member in a green shirt in the middle distance |
| Palette | Bands `#7E6D8F`, `#7A5D80`, `#70586C`; PLAY bar about `#DA4983` (painted, not flat) |
| Governs (08 §4) | Paddock; Play / lobby |
| Owning phase | 09 (07 athletes and boot-service idles, 08 backdrop) |
| Captures | C01, C02 |

**`15_athlete_selection.png`**

| Field | Content |
|---|---|
| Status | Additional primary scene reference (crop) |
| Shows | **UI**: two slanted pink stripes and CHARACTER SELECT at the top left; lockup "FOURWARD CHAMPIONSHIP SERIES" with the F mark at the top right; a column of four square portrait thumbnails at the left (the first has a pink frame); white arrow heads at both ends of the row; under each athlete a dark slanted name plate with an emblem and the name, and below it a green tick with READY. Emblems: Blaze a star, Vex a crown, Bolt a lightning bolt, Echo an X. **Athletes**, full body, facing the viewer, each in a tall slanted translucent panel of its colour (each about 20 % of the width) on a glowing platform ring: Blaze (spiky dark red hair, headband, red hooded jacket with a white star, hands in pockets, dark baggy cargo trousers with straps, red, white and black high boots); Vex (long purple ponytail, headphones round the neck, purple crop top and off-shoulder jacket, dark cargo trousers, white and purple boots); Bolt (black and yellow cap with goggles, blond hair, yellow and white jacket, dark cropped trousers with yellow straps, yellow and black boots, tipping the cap); Echo (dark hair with cyan streaks, arms crossed, blue hoodie with a white mark, dark cargo trousers with cyan straps, white and cyan boots). **Background**: a blurred purple hall with F marks. No stat bars |
| Palette | Bands `#534577`, `#5D4E70`, `#695A7B`; most frequent `#2E2B50` |
| Governs (08 §4) | Character select; Play / lobby |
| Owning phase | 07 (athletes); 09 (screen) |
| Captures | C03; A01, A02, A03, A05 |

**`16_start_grid.png`**

| Field | Content |
|---|---|
| Status | Additional primary scene reference (crop) |
| Shows | **Composition**: a low camera behind the start line; the four athletes crouch in sprint-start position with their backs to the viewer, each about half the frame height: Blaze, Vex, Bolt, Echo from left to right. Boots glow in the athlete colours and coloured glow strips lie on the ground under them. **Track**: grey asphalt, white lane lines and a dashed centre line; four lanes are drawn. **Gantry**: a steel truss across the track with a purple banner "FOURWARD / METRO MADNESS CIRCUIT" (about 23 to 86 % of the width) and, under it, a dark housing with five lit red lamps. **Sides**: left, a spectator terrace behind a railing with pink boards carrying a white F mark, and a raised platform with more spectators; right, a purple and blue train with warm lit windows, a terrace with spectators above it, and a large F banner. Two floodlight towers at the top corners. **Distance**: a second, smaller banner bridge, pastel towers in two depth layers, cherry blossom, blue sky with clouds |
| Palette | Bands `#8674A7`, `#9C789B`, `#997290`; sky blue `#72AFFC` among the most frequent colours |
| Governs (08 §4) | Start grid; Loading / intro |
| Owning phase | 08 (venue); 09 (lights, countdown, intro); 07 (rear silhouettes) |
| Captures | C04, C17; A03 |

**`17_live_race.png`**

| Field | Content |
|---|---|
| Status | Additional primary scene reference (crop). It is the live-race picture of pages 2 and 6 |
| Shows | **Camera**: behind and above the local athlete, who runs at the lower centre (about 47 to 60 % of the width, 48 to 89 % of the height); the track vanishes at about 52 % of the width and 40 % of the height. **HUD** (positions by eye, within about 2 % of the frame): top left, a slanted dark plate with a gold edge reading "3RD /4" (1.5 to 16 % of the width, 3 to 12 % of the height), and under it four slim rows with rank, portrait and name: 1 BLAZE, 2 VEX, 3 ECHO on a cyan row, 4 BOLT (down to 32 % of the height); top right, a plate "LAP 1/3", a plate with a stopwatch icon and "00:24.317" (83 to 99 % of the width, 3 to 15 % of the height) and a white outline of a closed track with a yellow marker (to 43 % of the height); bottom left, a plate "FLOW ×2" above a slanted segmented bar (1.5 to 29 % of the width, 85 to 96 % of the height) with about four cyan segments, one or two purple and one unlit; bottom right, a slanted plate with "087" in large white italic figures and "KM/H" below (84 to 98.5 % of the width, 81 to 95 % of the height). The centre of the frame is free of UI. **Racers**: Echo (local; blue jacket with a white mark on the back, boots glowing cyan, blue trail lines); Blaze ahead at the left with a red trail; Vex small in the distance; Bolt at the right heading for the ramp. **Track**: grey asphalt with lanes separated by low kerbs, white dashes, yellow chevrons on the surface, speed streaks; a red and white striped barrier across the centre lane; a blue ramp with cyan chevrons and yellow railings at the right; a round gold token with a lightning bolt at the left. **Sides**: a purple train with lit windows at the left; spectators behind a barrier at the right; building fronts with awnings. **Overhead**: a bridge with a purple FOURWARD banner and a second panel; a smaller banner farther on; a magenta flag with the F mark. **Distance**: pastel towers in two depth layers, cherry blossom and green trees, blue sky |
| Palette | Bands `#897192`, `#8E697D`, `#7C627F`; most frequent `#6F546F` (11 %) and `#916F8C` (6 %): the asphalt is a warm purple grey, not neutral grey |
| Governs (08 §4) | Live race |
| Owning phase | 01 and 02 (anchors, binding, camera); 09 (final HUD); 08 (world); 07 (rear views) |
| Captures | C05, C07, C08; A06; E01 for Urban Railway |

### 2.3 Historical images (`01_...` to `07_...`, directly in `references/`)

All seven have the status **historical context (lower priority)**. `REFERENCES.md` limits each to one aspect and
adds: "Do not reuse old merge/rhythm UI or generic earlier HUD." None of them governs a screen of 08 §4 on its own.

**`01_player_perspective.png`**

| Field | Content |
|---|---|
| Status | Historical; use for "city and branching track". 03 calls it the "core visual reference" for track and route design |
| Shows | Rear camera on a runner on a railway track with rails and sleepers. **Branching**: at the left a red ramp with chevrons rises to an upper route past a cracked, glowing stone wall with crystals (a breakable power route); ahead, a lane with gold star coins leads to a blue chevron ramp; at the right a runner stands on the roof of a graffiti train (train-roof route) beside a stone viaduct with arches; an oncoming train under an arch. **City**: dense pink and purple towers in warm light, a giant cat figure with headphones on a roof, a pink ring structure, banners, cherry blossom, ivy. **Old HUD, superseded**: "METRO MADNESS", "RACE 1 / 3", rows "1st Yellow" to "4th Blue (You)", "00:26.417", "4th /4", "SPEED 238 km/h", a BOOST bar at the bottom centre, a round ability icon with Q. Runners have younger, smaller proportions than style C |
| Palette | Bands `#9B6F95`, `#9B688E`, `#6B6584`: warmer and more saturated than the pitch |
| Governs (08 §4) | None directly. Supports Live race (route choices) and the districts Urban Railway, Rooftop Express and Industrial Junction |
| Owning phase | 03 and 04 (route vocabulary in greybox); 08 (final) |
| Captures | C08, E01, E02 are compared with page 8 first; this image is a second opinion for branch readability |

**`02_approved_visual_style_legacy.png`**

| Field | Content |
|---|---|
| Status | Historical; "world only, ignore fusion" |
| Shows | Four runners seen from behind with long glowing trails run toward a giant glowing figure with multicoloured hair that bursts through a stone wall between two large yellow arrow shapes: the discarded merging premise. **World, usable**: graffiti trains at both sides (a purple cat with a crown; a pixel heart made of lamps), a stone viaduct with a train, a giant cat figure on a roof, a pink ring structure, a banner with a diamond mark, gold star coins, cyan chevron panels along the rails, cherry blossom, warm sky |
| Palette | Bands `#AB7B96`, `#B18294`, `#966F89`; much of the frame is glow (`#FCF7F6` is the most frequent colour) |
| Governs (08 §4) | None |
| Owning phase | 08 (train liveries, mascots, signage ideas) |
| Captures | None of its own |

**`03_daylight_railway.png`**

| Field | Content |
|---|---|
| Status | Historical; use for "lighting" |
| Shows | Upright picture (941x1672). Bright midday light, blue sky with white clouds, short soft shadows directly under the runners, warm saturated surfaces, clear separation of near, middle and far. Four small-proportioned runners seen from behind on four parallel tracks; one carries a skateboard. An oncoming grey train with red stripes, two red and white barriers, a yellow chevron panel, gold star coins, wooden crates, a stone arch bridge with a train, overhead wires, a wall painting of a white cat with headphones, shop awnings, street lamps, brick fronts with flower boxes, market stalls |
| Palette | Bands `#86858F`, `#9C6F65`, `#8F6B6C`; sky blue `#4DAEFD` |
| Governs (08 §4) | None |
| Owning phase | 08 (daylight, shadow and sky set-up only) |
| Captures | E01 is checked against it for light direction, shadow softness and sky only. Its format cannot be matched to a 16:9 capture, so it is shown beside the capture unscaled |

**`04_neon_environment_legacy.png`**

| Field | Content |
|---|---|
| Status | Historical; "tunnel only" |
| Shows | Night scene on wet, reflecting tracks. **Usable for the tunnel**: a dark surrounding with lit warning cues; a red and white barrier with lit amber lamps that a runner slides under; a ramp with cyan chevrons; hazard-striped blocks; an oncoming train with warm lit windows and headlights; lit signs (a neon drawing of headphones with a waveform, a lamp panel shaped like an equaliser); lamp posts. **Not usable**: four portrait icons with dotted timelines along the top, a timing bar with diamond markers along the bottom and four glowing rings on the ground (the discarded rhythm interface); the runners |
| Palette | Bands `#6E516B`, `#7A4F6A`, `#784F79`; darkest frequent colour `#2F1730` |
| Governs (08 §4) | None |
| Owning phase | 08 (Neon Underground: segments N01 to N03 of 03) |
| Captures | E03 |

**`05_athlete_style_comparison.png`**

| Field | Content |
|---|---|
| Status | Historical; "use C only; A/B not approved" |
| Shows | Three race pictures: "A. ANIME-INSPIRED (FUTURISTIC SPORTS)" (slim athletes in sport suits), "B. CHUNKY STYLIZED (SPORTS MASCOTS)" (helmeted mascots) and, across the full width, "**C. STREETWEAR PARKOUR (URBAN ATHLETES)**". Panel C: the local athlete from behind in a blue hooded jacket with a white F mark, dark locks, baggy black cargo trousers, white and blue boots glowing cyan; red, purple and yellow rivals; a crowd behind a yellow railing and concrete blocks with purple and orange F boards at the left; a FOURWARD bridge banner; a blue ramp; a red and white barrier; a hazard-striped block; yellow chevrons on the ground; a purple train with a yellow chevron stripe at the right. **Old HUD in all three**: "1/3 LAPS", rows "1 RED" to "4 BLUE", "00:24.317", a FLOW bar beside the speed at the bottom right |
| Palette | Bands `#896C7D`, `#7B6378`, `#856772` |
| Governs (08 §4) | None. Panel C supports the athlete style (rear view in a race) |
| Owning phase | 07 |
| Captures | A06, as a second opinion after page 6 |

**`06_athlete_style_comparison_alt.png`**

| Field | Content |
|---|---|
| Status | Historical; "use C only; A/B not approved" |
| Shows | Three very wide strips without labels: slim athletes (top), round-helmeted mascots (middle), **hooded streetwear athletes (bottom; this is style C)** with a crown-like mark on the back. Bottom strip: red jacket, blue hoodie with a cap, yellow jacket, purple hoodie with two hair buns; a purple, white and yellow train; hazard-striped blocks with amber lamps; a purple ramp with yellow railings; spectators on a terrace behind yellow railings; banners with a crown mark. **Old HUD**: "4TH /4", "LAP 1/3", "0:24.817", a vertical line of route nodes ending in a chequered flag, three square slots at the bottom left, a FLOW bar at the bottom right |
| Palette | Bands `#90646F`, `#976D76`, `#8D6576` (late-afternoon warmth) |
| Governs (08 §4) | None. The bottom strip supports the athlete style |
| Owning phase | 07 |
| Captures | A06, as a second opinion |

**`07_athlete_style_comparison_alt.png`**

| Field | Content |
|---|---|
| Status | Historical; "use C only; A/B not approved" |
| Shows | Three race pictures: "A. Anime-Inspired Athletic Racers" (top, full width), "B. Expressive Mascot-Style Racers" (bottom left), "**C. Streetwear Parkour Racers**" (bottom right). Panel C: the local athlete from behind in an oversized blue and purple hoodie with a white mark, dark spiky hair, cargo shorts, white and cyan boots; a red-jacketed rival at the left, a purple one ahead, a yellow one with a cap at the right. In all three: a railway track with rails and sleepers, a blue ramp with white upward chevrons, hazard-striped blocks, a red train at the right, spectators on a raised walkway and on a footbridge, purple and red boards with a white triple-slash mark, **a camera drone in the sky**. **Old HUD**: "4th/4", rows "1 R" to "4 B", "LAP 1/3", "00:18.42", a FLOW bar at the bottom left, the speed at the bottom right |
| Palette | Bands `#916D7D`, `#967786`, `#916D7F` |
| Governs (08 §4) | None. Panel C supports the athlete style; the drone supports the broadcast drones of 03 and 07 |
| Owning phase | 07 (athletes); 08 (drone prop) |
| Captures | A06, as a second opinion |

## 3. Mapping tables

### 3.1 The 13 screens of 08 §4

"Pages" is the column "Approved pitch page / target" of 08 §4. Capture ids are defined in section 3.3.

| # | Screen (08 §4) | Pages | Reference files | Owning phase | Required captures |
|---:|---|---|---|---|---|
| 1 | Splash | 1 | `page-01.png` | 09 | C16 |
| 2 | Paddock | 3 | `page-03.png`, `14_paddock.png` | 09 (athletes 07, backdrop 08) | C01 |
| 3 | Play / lobby | 3–4 | `page-03.png`, `page-04.png`, `14_paddock.png`, `15_athlete_selection.png`. 08 §4: "Detailed lobby layout is a derived design, not an exact supplied screenshot" | 09 | C02 |
| 4 | Character select | 4 | `page-04.png`, `15_athlete_selection.png` | 09 (athletes 07) | C03 |
| 5 | Loading / intro | 5, 8 | `page-05.png`, `page-08.png`, `16_start_grid.png` | 09 | C17 |
| 6 | Start grid | 5 | `page-05.png`, `16_start_grid.png` | 09 (venue 08) | C04 |
| 7 | Live race | 2, 6, 7 | `page-02.png`, `page-06.png`, `page-07.png`, `17_live_race.png` | 01 and 02 (anchors, binding, camera); 09 (final); 08 (world) | C05, C06, C07, C08 |
| 8 | Results | 10, 12 | `page-10.png`, `page-12.png` | 09 | C12 |
| 9 | Module draft | 9 | `page-09.png` | 09 (logic 06) | C09, C10, C11 |
| 10 | Championship | 10 | `page-10.png` | 09 | C13 |
| 11 | Broadcast | 11 | `page-11.png` | 09 | C18 |
| 12 | Podium | 12 | `page-12.png` | 09 | C14 |
| 13 | Settings/tutorial | 3, 6 | `page-03.png`, `page-06.png` | 09 (settings); 10 (tutorial, persistence) | C15, C19 |

### 3.2 The 5 areas of the 13 §3 matrix

"Pages" is quoted from the area names of 13 §3. Each applicable check ends as PASS, FAIL or BLOCKED with reason and
evidence; N/A only where it is justified (13 §3).

| Area (13 §3) | Pages | Reference files | Owning phase | Required captures | Mandatory checks (13 §3, abridged) |
|---|---|---|---|---|---|
| UI and HUD | 2–6, 9–12 | `page-02.png` to `page-06.png`, `page-09.png` to `page-12.png`, `14` to `17` | 01 and 02 (skeleton); 09 (final); 10 | C01 to C19 and the state variants of section 3.4 | Screen hierarchy, angular panel shapes, display type, athlete and accent colours, relative scale and anchor positions, portrait, boot and ability art, spacing and contrast, real state binding, selection, focus, disabled, ready and error states, responsive aspect ratio, unobscured path; no default widgets or placeholder final art |
| Athletes | 1, 4, 5, 6 | `page-01.png`, `page-04.png`, `page-05.png`, `page-06.png`, `15`, `16`, `17`; panel C of `05` to `07` as a second opinion | 07; 10 | A01 to A06 | All four in front, side, rear and action views; original streetwear silhouette; distinct hair, outfit, colour and emblem; mechanical boots; consistent scale and materials; readable rear view; skinning and deformation; ground contact; natural run, jump, slide, Powerstep, grind and victory poses; no style drift or identical recoloured clones |
| Metro Madness | 5–8 | `page-05.png` to `page-08.png`, `16`, `17`; `01` (branching), `03` (lighting), `04` (tunnel) | 08; 10 | E01 to E05, C04, C08 | Warm stylised palette, railway and city silhouettes, depth, crowds and sponsors, track readability, believable near, middle and far composition; moving camera, several branches and elevations, transitions, seams and popping, clipping, collision, no unreachable-world simulation |
| Motion and VFX | 5–8, 12 | `page-05.png` to `page-08.png`, `page-12.png` | 02 (first feedback); 07 (animation); 09 (effects); 10 | V01, V02, C06, C07, C14 | Motion reviewed from a short capture or sampled sequence: cadence, blending, launches, landing, camera stability, boost readability, no excessive bloom or obstruction; effects match the approved direction and support reduced-effects settings |
| Performance | 09 (the document, not a page) | None | Every phase from 00; final regression 10 | The benchmark runs of `docs/BENCHMARKING.md` (written by task `00-benchmark-harness`), paired with each final visual comparison | Exported representative benchmarks and four-racer stress measurements at approved settings and hardware; frame-time distributions and loading and stutter checks; no fake or assumed FPS; no weakening of budgets |

### 3.3 Capture catalogue

**Minimum screenshot lists, reproduced.**

- 08 §7: "At minimum: paddock, lobby, character select, starting grid, normal race, Powerstep/Overdrive, route
  split, 4-choice draft, 2-choice draft, standings, podium, settings."
- 13 §3: "Required screenshots: paddock, lobby, select, start, normal racing and Overdrive, routes, both draft sizes
  plus 3-choice, results/standings, podium, settings."
- MASTER 1B (visual approval gate): "paddock, lobby/athlete selection, starting grid, race HUD (normal and
  Overdrive), branches, draft, championship standings and podium."

C01 to C15 cover every item of the three lists. Each is captured at 1920x1080 and 1280x720 and compared with its
reference (section 4).

| Id | Capture | 08 §7 | 13 §3 | MASTER 1B | Reference | Final evidence from phase |
|---|---|---|---|---|---|---|
| C01 | Paddock (main menu) | paddock | paddock | paddock | `14_paddock.png`, page 3 | 09 |
| C02 | Lobby with participant slots | lobby | lobby | lobby/athlete selection | pages 3 and 4 (derived layout) | 09 |
| C03 | Character select | character select | select | lobby/athlete selection | `15_athlete_selection.png`, page 4 | 09 |
| C04 | Starting grid | starting grid | start | starting grid | `16_start_grid.png`, page 5 | 09 |
| C05 | Normal race with HUD | normal race | normal racing | race HUD (normal) | `17_live_race.png`, pages 2 and 6 | 09 (shell: 01) |
| C06 | Powerstep in progress | Powerstep/Overdrive | – | – | page 7 (POWERSTEP panel) | 09 (first: 02) |
| C07 | Overdrive active, and Overdrive ready | Powerstep/Overdrive | Overdrive | race HUD (Overdrive) | page 7 (bottom panel), page 6 | 09 (first: 02) |
| C08 | Route split with a visible branch choice | route split | routes | branches | page 8; `01_player_perspective.png` | 08 |
| C09 | Module draft with 4 choices | 4-choice draft | both draft sizes | draft | page 9 | 09 |
| C10 | Module draft with 2 choices | 2-choice draft | both draft sizes | draft | page 9 | 09 |
| C11 | Module draft with 3 choices | – | plus 3-choice | draft | page 9 | 09 |
| C12 | Race results | – | results/standings | – | pages 10 and 12 | 09 |
| C13 | Championship standings | standings | results/standings | championship standings | page 10 | 09 |
| C14 | Podium | podium | podium | podium | page 12 | 09 |
| C15 | Settings | settings | settings | – | pages 3 and 6 (visual language) | 09 |

**Further captures**, so that every row of 08 §4 and every area of 13 §3 has evidence. They come from the clauses
named, not from the minimum lists.

| Id | Capture | Required by | Reference | Phase |
|---|---|---|---|---|
| C16 | Splash with the wordmark | 08 §4 row Splash | page 1 | 09 |
| C17 | Loading screen (circuit title, route silhouette, round and points) and one flyover frame | 08 §4 row Loading / intro | pages 5 and 8 | 09 |
| C18 | Commentary caption with speaker label during a race; commentator identities in intro or results | 08 §4 row Broadcast; 07 "Capture one complete broadcast-presented race" | page 11 | 09 |
| C19 | Tutorial with a contextual prompt | 08 §4 row Settings/tutorial | pages 3 and 6 | 10 |
| A01 | Line-up of the four athletes, front | 13 §3 Athletes; 05 phase 07; 07 | pages 1 and 4, `15` | 07 |
| A02 | The four athletes, side | 13 §3 Athletes | page 4 | 07 |
| A03 | The four athletes, rear (completes the turnaround of 08 §2) | 08 §2; 13 §3 Athletes | pages 5 and 6, `16` | 07 |
| A04 | Action poses of each athlete: run, jump, slide, Powerstep, grind, victory | 13 §3 Athletes | pages 7 and 12 | 07 |
| A05 | Boots of each athlete, close | 13 §3 Athletes; 07 (power boots) | pages 3, 4 and 5 | 07 |
| A06 | Each athlete as the local racer in the race camera | 08 §2 ("recognisable from the back"); 13 §3 | page 6, `17` | 07 |
| E01 | Race-camera frame of each district showing near, middle and far scenery | 13 §3 Metro Madness; 05 phase 08 | pages 5 to 8, `16`, `17` | 08 |
| E02 | View from an elevated branch | 13 §3 ("multiple branches and elevations"); 09 | page 8, `01` | 08 |
| E03 | Tunnel entry and tunnel interior | 03 (N01 to N03); 13 §3 (transitions) | `04` (tunnel only) | 08 |
| E04 | Sampled sequence from a moving camera, for seams and popping | 13 §3 Metro Madness; 09 (compare layers in motion) | pages 6 and 8 | 08 |
| E05 | One complete captured race | 03 map acceptance ("a full race for final review") | – | 08 |
| V01 | Sampled sequences: run cadence, jump and landing, slide, Powerstep stages, grind, boost and Overdrive, crash and recovery, confetti | 13 §3 Motion and VFX | pages 5 to 8 and 12 | 07 and 09 |
| V02 | The same moments with reduced effects | 13 §3 ("support reduced-effects settings"); 08 §6 | – | 09 |

### 3.4 State variants to capture (08 §7)

08 §7: "Test real 2/3/4 racers, position changes, countdown, FLOW, module cooldown, dynamic cards, DNF, long labels,
controller focus and reduced effects." Each is a variant of a catalogue capture:

| State | Variant of | State | Variant of |
|---|---|---|---|
| 2, 3 and 4 racers | C05, C13 | Dynamic cards (2, 3, 4 choices; locked; timeout) | C09, C10, C11 |
| Position change (rank swap) | C05 | DNF | C12 |
| Countdown 3, 2, 1, GO | C04 | Long labels and names | C05, C02, C13 |
| FLOW empty, at the boost threshold, full | C05, C07 | Controller focus | C01, C03, C09, C15 |
| Module cooldown; passive-only build (slot hidden) | C05 | Reduced effects | C05, C07, V02 |

## 4. Capture-setup conventions

These conventions apply to every task that produces visual evidence. They restate 08 §3, 08 §7 and 13 §3 and fix
the details those leave open.

### 4.1 Resolutions

| Purpose | Size | Rule |
|---|---|---|
| Comparison capture | **1920x1080** | Every catalogue capture. This is the base layout of 08 §3 |
| Comparison capture | **1280x720** | Every catalogue capture |
| Ultrawide layout check | 2560x1080 (21:9 class) | Every screen once. It checks layout only: anchors stay in their corners, safe regions hold, nothing clips or overlaps, the centre corridor stays clear. There is no ultrawide reference, so it is not a side-by-side comparison. **Reached: 2560x1080.** The first task that used it, `01-hud-shell` (2026-12-24), opened a window of 2560x1080 on the 2560x1440 reference display and recorded a root viewport of 2560x1080 with a canvas of 2560x1080 (`development/autonomy/evidence/01-hud-shell/CAPTURES.md` section 2). Each capture still records the size it reached; where 2560x1080 cannot be reached, another 21:9-class size is used, for example 1720x720, and recorded |
| Quality | Normal-quality target, plus each supported reduced setting where the task changes rendering or effects | 13 §3: "retain normal-quality target and supported reduced settings" |

The capture records the root viewport size that was actually reached, not only the size that was requested.

### 4.2 What is fixed for each capture

A capture is repeatable when all of the following are fixed and written down. Nothing may depend on wall-clock
time or on unseeded randomness.

| Item | Rule |
|---|---|
| Scene | The `res://` path of the scene that is captured: the real game scene in the required state, or a capture scene that instances the real components. Never a mock-up image |
| Game state | Produced by a named, scripted fixture: phase of the match, tick, number of racers, positions and ranks, FLOW value and combo, active module and cooldown, scores, offered cards, focus and selection. The state is real state bound to the UI, not text typed into the UI |
| Seed | One recorded integer seed for the course manifest and every other random source of the capture |
| Camera | Race captures use the game's follow camera with its recorded parameters (starting range of MASTER section 6: 7 to 9 m behind, 4 to 5 m above, vertical FOV about 60 to 65 degrees, pitched 15 to 22 degrees down). Presentation captures use a fixed camera with recorded position, rotation and FOV |
| Lighting | The recorded environment and time-of-day set-up. Metro Madness is warm daylight (08 §2) |
| Athlete positions | Recorded with the state. For a comparison with `17_live_race.png`: the local athlete is Echo in third place, Blaze ahead at the left, Vex far ahead, Bolt at the right |
| Moment | A fixed tick or frame count after a recorded warm-up, so that animation and effects are at the same point each time |
| Settings | Resolution, window mode, quality preset, effects setting, renderer and driver |

### 4.3 File names

Lower-case ASCII, words joined by hyphens, fields joined by underscores:

- Capture: `<id>_<subject>_<state>_<width>x<height>[_<quality>].png`, for example
  `c05_live-race_normal_1920x1080.png`, `c09_draft_4-choices-focus_1280x720.png`.
- Side-by-side comparison: `cmp_<id>_<reference>_<width>x<height>.png`, for example
  `cmp_c05_17-live-race_1920x1080.png`.
- Ultrawide check: `uw_<id>_<subject>_<width>x<height>.png`.
- Sequence: `<id>_<subject>_f<frame>.png` or one contact sheet `<id>_<subject>_sheet.png`.

### 4.4 Storage

- Everything goes into the evidence folder of the task that captures it:
  `development/autonomy/evidence/<task-id>/captures/` and `.../comparisons/`, with the record `CAPTURES.md`
  (section 4.6) beside them. `development/.gdignore` keeps the engine from importing these files.
- Reference images stay in the design pack and are not copied. A comparison image contains a scaled copy of a
  reference; it is evidence and never a game asset.
- The supervisor refuses files above 25 MB (`docs/KNOWN_ISSUES.md` KI-020). Sequences are kept short or stored as
  contact sheets (`tools/dev/ffmpeg`).

### 4.5 Side-by-side comparison

- The reference and the capture are shown **at the same aspect ratio, side by side, at readable scale**, each
  panel at least 960 pixels wide (13 §3: "Compare matched aspect ratios, not distorted images").
- The reference is scaled uniformly, never stretched. The scene files are within one pixel of 16:9 (836x470 and
  835x470); after uniform scaling to the capture height the missing or extra pixel column is padded or cropped at
  the edge, centred.
- For a screen whose reference is a pitch page rather than a scene file (pages 7 to 12), the whole page
  (1200x675, exactly 16:9) is placed beside the capture and the record names the part of the page that is compared.
- `03_daylight_railway.png` is upright and is shown unscaled beside the capture for lighting only.
- Each panel carries a label drawn by the capture tooling: `REFERENCE (concept art, not in-engine): <file>` and
  `IN-ENGINE: <task-id> <capture id> <short commit> <width>x<height> seed <n>` (08 §7: "Screenshots must be
  labelled in-engine, not generated concepts"). Differences may be marked on a third copy.
- The comparison is judged by a reviewer who opens the images (13 §2 and §3). Pixel similarity is not a score.

### 4.6 The record of each capture

`CAPTURES.md` in the task's evidence folder has one row per capture with:

| Field | Content |
|---|---|
| Capture id and file | Catalogue id, file name, and the comparison file |
| Reference | Reference file and, for a page, the part compared |
| Scene | `res://` path |
| Commit | Output of `git rev-parse HEAD` when the capture was taken, and whether the working tree had uncommitted changes in the files that affect it |
| Seed | The seed of section 4.2 |
| Settings | Requested and reached viewport size, window mode, quality preset, effects setting, renderer and driver, engine version |
| Camera and lighting | Camera parameters or transform, FOV, environment set-up |
| Game state | Fixture name and the state it sets |
| Command | The exact command, for example `tools/dev/capture res://<scene>.tscn --resolution 1920x1080 -- <arguments>` |
| Result | Date, and what the worker saw when opening the file |

The reviewer's verdicts go into `VISUAL_REVIEW.md` (08 §7: "reference page, evidence file, pass/fail, differences
and action") and the review folder of 13 §5.

### 4.7 Rules that protect the evidence

- A capture is opened and described by the worker who made it before it is cited.
- Concept art, mock-ups and generated images are never evidence of implementation (08 §7; 13 §3).
- Captures with temporary assets are labelled as such. They are valid for mechanics gates only (13 §3).
- A rendered run needs an unlocked desktop (`docs/KNOWN_ISSUES.md` KI-022). If no window can open, the task
  reports a hardware blocker. A headless run is never a substitute: it renders nothing.
- `tools/dev/capture` always uses the D3D12 driver (`docs/plans/PHASE_00.md` section 2.4).
- A final visual comparison is paired with a frame-time report of the same scene and settings (08, "Performance-
  compatible art contract"; 09, gate process step 5).

## 5. Illustrative elements that must not be implemented literally

The art shows example values and some details that the specifications override. The specification clause decides.

| # | In the art | Where | Overriding clause | What is implemented instead |
|---:|---|---|---|---|
| 1 | The label "LAP 1/3" (and "1/3 LAPS") | Pages 2 and 6, `13`, `17`; `05` to `07` | MASTER 1B: "Replace the artwork's illustrative LAP labels with RACE labels and checkpoint progress"; 08 §1: "Do not implement laps"; 08 §5: "Do not show 1/3 laps"; 07: "concept HUDs that say LAP 1/3 are non-binding"; page 5 itself: "lap labels in art are illustrative" | A RACE label with the race index, the elapsed time and checkpoint progress |
| 2 | A fixed number of races implied by "1/3" and by "RACE 1 / 3" | Pages 2 and 6, `17`; `01` | MASTER 1B: "No fixed race count implied by the art"; 08 §5: "race index ... Do not ... imply fixed number of rounds"; MASTER section 7 (first to the target score) | The race index alone, for example RACE 3; the championship ends at the target score |
| 3 | A minimap drawn as a closed circuit | Pages 2 and 6, `17` | 08 §5: "slim route/checkpoint progress. Map represents actual current point-to-point manifest and branch progress ... Keep this region narrow; avoid a huge minimap ... No fake minimap"; MASTER section 10 | A slim point-to-point progress graphic with branches, drawn from the real manifest |
| 4 | Example numbers and standings: "3RD /4", "00:24.317", "FLOW ×2", the order BLAZE, VEX, ECHO, BOLT, ECHO as the local player | Pages 2 and 6, `17` | MASTER 1B: "display actual validated speed in km/h, actual standings and real resource state"; MASTER section 10: "Use actual host-confirmed race state, not the example numbers from the images"; 08 §5: "UI state is real" | Host-confirmed rank, names, time and FLOW of the running race |
| 5 | The speed "087 KM/H" (and "238 km/h") | Pages 2 and 6, `17`; `01`, `05` to `07` | 08 §5: "calculated from real motion (m/s × 3.6, not exaggerated invented speed)"; MASTER 1B. With the starting values of 01 (12 m/s base, 18 m/s cap) the real readout is 43.2 to 64.8 km/h; 87 km/h would be 24.2 m/s | The measured speed of the local athlete in km/h |
| 6 | Speed streaks, motion blur, strong boot glow and long light trails | Pages 2, 6 and 7, `17`; much stronger in `01`, `02`, `04` | MASTER section 8: "illustrative speed and glow are not mandatory numerical or lighting specifications"; MASTER 1B: no "full-screen neon bloom"; 08 §2: "Avoid ... motion blur masking hazards, constant bloom"; 07: "no giant glow effects hiding track decisions"; 13 §3: "no excessive bloom or obstruction" | Capped trails and sparks that keep hazards readable, with a reduced-effects setting (09; 08 §6) |
| 7 | Baked text in pictures: the reward callouts "+15 FLOW", "+10 FLOW", "TRICK!", "PERFECT", and half-cut lettering along the top edge of the Powerstep picture | Pages 7 and 9 | 08 §3: "No baked-in text or hardcoded fake UI state"; MASTER section 2: all numeric values are tunables; 01 (reward caps and multipliers) | Callouts drawn by the UI with the value actually awarded |
| 8 | Segment counts and colours of the FLOW bar: about 6 or 7 segments on page 6, 12 on page 7, 6 in the diagram of 08 §5 | Pages 2, 6 and 7 | 08 §5: "segmented cyan-to-purple meter, combo xN, real value and readiness text, gold accent at full Overdrive. One meter only"; 01 (thresholds 40 and 100) | A segmented meter bound to the real FLOW value; the number of segments is not specified and is chosen with the thresholds of 01 in view |
| 9 | Tokens drawn as coins, and a separate BOOST bar | Token on pages 2 and 6; star coins and BOOST bar in `01` to `03` | MASTER section 9: "Tokens feed FLOW modestly (not points) ... No duplicate parallel boost currency"; 08 §5: "no separate coin boost bar" | Tokens that add FLOW; one meter |
| 10 | Menu with only PLAY, SETTINGS and QUIT | Page 3, `14` | MASTER section 5: "Menu: Play, How to Play, Settings, Credits, Quit"; 08 §4 Paddock: "Menu items per master spec" | The five items in the approved style |
| 11 | All four athletes shown READY with the same state | Page 4, `15` | 08 §4 Character select: "clear ready/reserved state ... no fake unequal stat bars"; MASTER section 5 (host reserves choices) | The real reserved, ready and free state of each slot |
| 12 | Four lanes on the start grid | Page 5, `16` | MASTER section 6: "Five lanes as default"; 03, segment S01: "Wide five lanes, start grid and countdown" | Five lanes with four athletes on the grid |
| 13 | Rarity labels, card names and card pictures of the draft: Double Jump labelled COMMON, pictures reused from page 7, common and rare sharing one outline colour | Page 9 | Page 9 itself: "Illustrative draft UI / actual rarity and card pool are playtest tunables"; `REFERENCES.md`: card rarity is governed by the specifications; 02 (Double Jump is rare); MASTER section 7: "original illustrated cards"; 08 §3: "rarity has its own labels and outlines" | Card data from the catalogue, original art per card, 2, 3 or 4 cards by placement (08 §4) |
| 14 | Example scores 7, 6, 3, 2 of 10 "after race 3" and shortened module names ("Shield", "Near Miss", "Slipstream") | Page 10 | 08 §4 Championship: "Keep numbers real; present exact tie/finish rules"; MASTER section 5 (target 5, 10, 15 or 20); 02 (names Bubble Shield, Daredevil, Slipstream Plus) | Real scores against the host's target, real module names |
| 15 | Large commentator faces with speech bubbles; two different example lines for each commentator | Page 11 | 08 §4 Broadcast: "captions and small optional event popups in gameplay, not persistent giant faces or speech bubbles"; 07: "All example lines are provisional originals" | Portraits in intro or results where suitable; in a race, a one- or two-line caption with a speaker label in the safe area (08 §5) |
| 16 | A podium with three athletes, no visible trophy and no visible city | Page 12 | 08 §4 Podium: "Animated winner with trophy, confetti, illuminated 1/2/3 blocks, fourth racer included in final results; city crowd backdrop, standings, awards, rematch/lobby/menu options"; MASTER section 11 | All four athletes in the final results, a trophy, the city behind the crowd |
| 17 | The line "Vision: more Grand Prix venues, more modules and deeper competition." | Page 12 | MASTER section 17; `10_FUTURE_BACKLOG.md` | Nothing. It is not part of this slice |
| 18 | Marks and lettering on banners and boards: the F mark repeated everywhere, unreadable pseudo-lettering, the sub-lines "THE POWER BOOT RACING LEAGUE" and "CHAMPIONSHIP SERIES" | Pages 2 to 6, `13` to `17` | MASTER section 8 and 03: "fictional sponsor banners"; 07: "original league names, event logos, sponsors"; 08 §3: all text "localisable and dynamic" | An original league mark and original fictional sponsor marks, drawn anew; UI text as real text |
| 19 | The low, close camera of the start-grid picture with all four athletes equally large | Page 5, `16` | 08 §2: avoid "a camera that shows all four racers equally regardless of distance"; 08 §4 Loading / intro: "then return to player camera"; MASTER section 6 | A presentation camera before the start only; the race uses each player's own follow camera |
| 20 | The key list A / D, SPACE, S, E + A/D, SHIFT, Q as fixed text | Page 6 | 08 §5: "Q/actual binding"; MASTER section 14 (remapping); 01 (controller defaults) | Prompts generated from the current bindings and input device |
| 21 | Superseded material in the historical images: the merged giant and its arrows (`02`); the rhythm bars, timelines and ground rings (`04`); every HUD in `01` and `05` to `07`; three ability slots (`06`); styles A and B (`05` to `07`); small-proportioned runners and the skateboard (`01` to `04`) | `01` to `07` | `REFERENCES.md`: "Do not reuse old merge/rhythm UI or generic earlier HUD ... use C only; A/B not approved"; MASTER, opening paragraph: "Do not implement the discarded co-op merging premise"; MASTER section 1: "No compulsory cooperation, fusion, rhythm inputs"; MASTER section 6: "One active ability slot"; 08 §2: no "helmeted chibi mascots"; MASTER 1A: "not vehicles or skating" | Only the aspect that `REFERENCES.md` names for each image |

## 6. Measured reference data

These are measurements of the reference files, recorded so that later tasks need not repeat them. They do not
change any value of the design pack.

### 6.1 Colours and fonts of the pitch page design

| Element | Measured | Nearest value suggested in 08 §3 | Largest channel difference |
|---|---|---|---:|
| Accent red (dash, panel bar, score segment) | `#EF4444` | red `#EF4444` | 0 |
| Accent purple | `#A855F7` | purple `#A855F7` | 0 |
| Accent yellow | `#FACC15` | yellow `#FACC15` | 0 |
| Accent cyan | `#38BDF8` | cyan `#38BDF8` | 0 |
| Page background (pages 2 to 12) | `#101320` | dark ink `#111423` | 3 |
| Cover band (page 1) | `#141B2B` | dark ink `#111423` | 8 |
| Panel (pages 2 and 10) | `#1A2031` | panel `#1D2336` | 5 |
| Card body (page 9) | `#252B3D` | panel `#1D2336` | 8 |
| Draft panel (page 9) | `#1C1830` | panel `#1D2336` | 11 |
| Key chip (page 6) | `#283248` | panel `#1D2336` | 18 |
| Unlit score segment (page 10) | `#343C50` | panel `#1D2336` | 26 |
| Top line and underline (pages 1 and 2) | `#F84982` | pink selection `#F43B85` | 14 |

All samples were flat (every sampled pixel identical). The four accent colours of 08 §3 are exactly the colours of
the pages. 08 §3 calls its list a "suggested starting palette sampled in spirit from the pitch"; it stays the
starting palette.

Fonts: the PDF names `Lato-HeavyItalic`, `Lato-Heavy`, `Lato-Bold` and `Lato-Regular` (and `Helvetica`). The page
titles and panel headings are therefore set in Lato. The lettering inside the scene pictures ("3RD /4", "087",
"CHARACTER SELECT", the logo) is painted and is not a font. The font plan is in `docs/ART_ASSET_PLAN.md`
section 8.2.

### 6.2 Typical colours of the approved scenes

Mean colours of the top, middle and bottom third, and the most frequent colours, from `reference_probe.json`:

| Scene | Top | Middle | Bottom | Most frequent colours |
|---|---|---|---|---|
| `14_paddock.png` | `#7E6D8F` | `#7A5D80` | `#70586C` | `#342E4B`, `#2D2637`, `#483852` |
| `15_athlete_selection.png` | `#534577` | `#5D4E70` | `#695A7B` | `#2E2B50`, `#35356C`, `#4A3971` |
| `16_start_grid.png` | `#8674A7` | `#9C789B` | `#997290` | `#51486F`, `#72AFFC`, `#916D91` |
| `17_live_race.png` | `#897192` | `#8E697D` | `#7C627F` | `#6F546F`, `#916F8C`, `#4B3951` |

The approved daylight scenes average to warm purple and mauve tones with blue sky accents. The historical images
`01` and `02` are warmer and more saturated (section 2.3) and are not the palette target.

## 7. Points that later plans must settle inside the approved direction

None of these is a change of direction. Each is a place where the references leave a choice that 13 §1 delegates
("Choose original assets, specific materials, hairstyles, garment details, typography within the established
style").

| Point | What the references show | Where it is settled |
|---|---|---|
| Athlete details differ between pages | Page 1 and pages 3 and 4 draw the same four athletes with different hair and headwear (Vex: bun or ponytail; Bolt: hoop earrings and wavy hair, or cap with goggles; Echo: cyan hair under a beanie, or dark hair with cyan streaks). The emblems on jackets also vary; the name plates of page 4 use star, crown, lightning bolt and X | Phase 07 plan. MASTER section 5 fixes colour, personality and the listed attributes and names pages 1 and 4 as the target |
| Lobby layout | No picture of the lobby exists; 08 §4 calls it a derived design | Phase 09 plan, from pages 3 and 4 and MASTER section 5 |
| Results layout | Pages 10 and 12 show standings and podium, not a results screen | Phase 09 plan, from 08 §4 and MASTER section 11 |
| Display typeface | The pages use Lato; no font file is in the repository | `docs/ART_ASSET_PLAN.md` section 8.2 |
| Ultrawide capture size | Not verified on the reference display | First task that captures (section 4.1) |
