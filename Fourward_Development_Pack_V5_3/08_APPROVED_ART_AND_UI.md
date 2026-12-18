# 08 — Approved visual design and UI implementation contract

## 1. Authority and intent

The user approved the visual pitch on 15 December 2026 and selected C: streetwear parkour. `references/approved_pitch/Fourward_Visual_Sales_Pitch.pdf` is the primary visual authority for the vertical slice. Its rendered pages and scene crops are supplied beside it. Preserve the design, not erroneous example HUD values. This specification translates approved artwork into proposed implementable layout rules; pixel measurements and font choices below are working defaults, not separately approved exact values. Gameplay remains the V2 rules carried into V4: first to 10, 45–75 second point-to-point rounds, 3/2/1/0 points, no upgrade for winner, 2/3/4 choices for losing positions, one choice each, single FLOW resource. Do not implement laps, character stat differences or permanent upgrade shops just because a mockup has a label.

## 2. Art and camera

Use original anime-stylised 3D streetwear athletes, recognisable from the back: bold jackets/hoodies, technical cargo trousers, distinctive hair, gloves, expressive poses, prominent mechanical boots. Blaze red, Vex purple, Bolt yellow, Echo blue. Keep character emblems and silhouettes distinct as well as colour. Do not switch to helmeted chibi mascots, full racing armour or photorealistic generic people. Match the youthful athletic silhouettes in pages 1 and 4 without tracing copyrighted characters. All starting physics equal. Shared rig where practical, unique idle/celebration animations, boot propulsion and ground contact visible. Create model turnaround and rear-view comparisons before final asset signoff.

Metro Madness: warm daylight, saturated but controlled pink/purple/peach/cyan city architecture, cherry blossoms, modern trains, elevated roads, crowds, banners, original sponsor logos, bright ramps, racing gantries. Layered depth and soft cel-style shading. Track surfaces and warnings should remain readable at speed. Preserve the lower-centre rear camera shown on page 6, enough forward view to read trains, route forks and obstacles. Avoid giant characters, motion blur masking hazards, constant bloom or a camera that shows all four racers equally regardless of distance. Original art or licensed assets only.

## 3. Shared visual language

Create a reusable Godot Theme and custom Control components instead of default grey buttons or disconnected screen-specific widgets. Suggested starting palette sampled in spirit from the pitch: dark ink #111423, panel #1D2336, white #F5F7FF, secondary #B6C0D2, pink selection #F43B85, cyan #38BDF8, purple #A855F7, yellow #FACC15, red #EF4444. Athlete colours identify people; rarity has its own labels and outlines. Use bold italic/condensed sports display type for headings and rank/speed, clean readable sans-serif for descriptions and settings. Choose licensed fonts, bundle attribution, ensure fallback characters. Angular/slanted panels and stripes, subtle shadows, thin accents, consistent padding. Prefer actual Control layout, theme styles, vector shapes and separately authored art over flattened concept screenshots. Avoid excessive pill buttons, glass effects and excessive borders. Active selection, hover, focus, ready, locked, loading, error and disabled states must be visually distinct; keyboard/controller focus visible. All text remains localisable and dynamic.

Implement base 1920×1080 layout with Godot anchors/containers and scalable typography; test 1280×720, 1920×1080 and ultrawide. Proposed 32px minimum desktop screen margin at 1080p, 8/16/24 spacing rhythm, clear hierarchy. Ensure safe regions, contrast and no clipping with longer names and translated text. Main menu and presentation can be cinematic; gameplay must prioritise readability. No baked-in text or hardcoded fake UI state.

## 4. Screen-by-screen requirements

| Screen | Approved pitch page / target | Required behaviour and design |
|---|---|---|
| Splash | 1 | Original Fourward sporty wordmark, angled strokes, four-colour accent; short skippable branded transition. |
| Paddock | 3 | Full 3D animated garage overlooking city; four athletes preparing boots; logo upper-left, vertical navigation left, diagonal magenta selected Play. Menu items per master spec. Keep athletes/environment visible, not full-screen opaque menus. |
| Play / lobby | 3–4 | Fast Solo Rush / Host / Join choices, race-prep atmosphere, four participant slots, steam avatar/name, selected athlete, ready indicator, host settings and invites. Match pitch typography and colour accents. Detailed lobby layout is a derived design, not an exact supplied screenshot. |
| Character select | 4 | Four full-body 3D athletes side by side on colour-lit platforms; name and emblem below, clear ready/reserved state; selection focus and camera/idle gesture; no fake unequal stat bars. |
| Loading / intro | 5, 8 | Circuit title, route silhouette, round/points, short flyover, commentator intro, then return to player camera. No repeated long sequence. |
| Start grid | 5 | Four athletes in starting positions, power boots charged, physical red starting lights under FOURWARD gantry, spectators and crowd audio. Authoritative countdown; big centred 3/2/1/GO appears briefly then clears. |
| Live race | 2, 6, 7 | Approved compact sports HUD described below, local camera, skill feedback, route choices and rivals visible. |
| Results | 10, 12 | Winner celebration and compact finishing order; timing, points delta, total, DNF and highlights; preserve shared styling. |
| Module draft | 9 | Horizontal illustrated cards on dark panels with rare/epic colour trim; large original art, rarity label, name, concise benefit, selection action, timer, placement and build. Adapt to 2/3/4 cards; controller focus/confirm, locked and timeout states. Winner gets standings, not a card. |
| Championship | 10 | Four horizontal athlete-coloured score bars, numeric score / target, existing modules, points gained; explain comeback visually. Keep numbers real; present exact tie/finish rules. |
| Broadcast | 11 | Jax/Nova identities, portraits in intro or results if appropriate; captions and small optional event popups in gameplay, not persistent giant faces or speech bubbles. |
| Podium | 12 | Animated winner with trophy, confetti, illuminated 1/2/3 blocks, fourth racer included in final results; city crowd backdrop, standings, awards, rematch/lobby/menu options. |
| Settings/tutorial | 3, 6 | Same visual language, readable controls and brief contextual prompts. Separate commentary volume and mute/subtitles, reduced motion/FX, remapping, actual settings. |

## 5. Canonical live HUD (pitch pages 2 and 6)

At 16:9 use the following corner layout, not V2's top-right rank and bottom-centre FLOW:

```
┌ 3RD / 4 ───────────┐                    ┌ RACE 3 ──────┐
│ 1  BLAZE            │                    │ 00:24.317    │
│ 2  VEX              │                    │ route/progress│
│ 3  ECHO   YOU       │                    └──────────────┘
│ 4  BOLT             │
└─────────────────────┘
                  CLEAR TRACK / OBSTACLES
                    local rear camera

 FLOW ×2  [▰▰▰▰▱▱]                         Q [module]
 BOOST READY                                087 km/h
```

- Top-left: prominent local rank; four compact ordered rows with athlete portrait/emblem, name, rank, coloured accent and local highlight. Reserve about 15–20% width; adapt names and participant count. Do not duplicate large rank elsewhere. Score total is optional compact secondary data; full builds on Tab, between races.
- Top-right: race index, elapsed time and slim route/checkpoint progress. Map represents actual current point-to-point manifest and branch progress. Do not show 1/3 laps or imply fixed number of rounds. Keep this region narrow; avoid a huge minimap. Countdown overlays only before race. Time formatted from authoritative timing.
- Bottom-left: angled dark FLOW panel, segmented cyan-to-purple meter, combo xN, real value and readiness text, gold accent at full Overdrive. One meter only, no separate coin boost bar. Normal boost threshold and full Overdrive based on `01_FLOW_AND_MOVEMENT.md`. Accessible text and segment states accompany colour. Brief Powerstep charge pips and perfect action labels near this panel; no persistent popups at vanishing point.
- Bottom-right: large italic speed number with small KM/H label calculated from real motion (m/s × 3.6, not exaggerated invented speed); small active-module icon + Q/actual binding + cooldown above or beside it. Passive-only builds hide empty slots. Avoid decorative gauges or extra currencies.
- Middle/lower safe area: optional one- or two-line commentary subtitle, speaker label, fades after playback; never covers athlete or approaching obstacle. Event callouts near edge or flow panel, clear queue and short dwell. Opponent markers only when helpful; compact, visible and not obstructive. No permanent large banners above each rival. On-screen indicator arrows for offscreen racers as needed.
- UI state is real: placement, route progress, finish times and upgrade choices use authoritative events; predicted FLOW feedback reconciles gracefully. Rank swap animation short; do not reorder on transient unconfirmed changes. No fake minimap or speed counter. HUD is visible in normal, boosted, hit/recovery and spectator/results transition states.

## 6. Animation, audio and visual feedback

Use snappy transitions, roughly 120–250 ms microinteractions as initial defaults, optional reduced motion. Powerstep lean and sole sparks build in stages; clean release, distinct mini-turbo. Perfect dodge/slide, trick, landing and grind: compact confirmation text with small icon and audio cue. Overdrive brightens boot trails and FLOW, subtle FOV change, brief readiness banner. Preserve visual clarity and photosensitivity controls. Crashes use expressive animation and clear recovery feedback. UI should never steal movement input except in explicit menu/draft states. Menus and cards responsive to controller and keyboard; online pause doesn't stop the race.

## 7. Implementation and autonomous visual acceptance gates

The owner has delegated ordinary visual acceptance to Claude. Apply the binding comparison matrix, fresh independent review and correction loop in `13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md` to all production art, UI and HUD.

Phase 00: review the complete PDF and scene crops; document a reference-to-scene mapping and art asset plan. Phase 01–02: use temporary models but establish the target HUD anchors, theme skeleton, real rank/speed/FLOW binding and camera. Phase 07: original streetwear lineup, back silhouettes, boot details, poses. Phase 08: polished metro with comparable composition, lighting and crowd/sport identity. Phase 09: full interface and broadcast presentation. Phase 10: comparison and regression. Temporary assets allowed early, not final evidence.

Produce a visual review folder with actual Godot screenshots at 1920×1080 and 1280×720, matched to page/scene references. At minimum: paddock, lobby, character select, starting grid, normal race, Powerstep/Overdrive, route split, 4-choice draft, 2-choice draft, standings, podium, settings. Compare character silhouette, boots, city palette, camera framing, menu hierarchy, typography, shape, HUD corner placement, contrast, density and clear obstacle corridor. Test real 2/3/4 racers, position changes, countdown, FLOW, module cooldown, dynamic cards, DNF, long labels, controller focus and reduced effects. Screenshots must be labelled in-engine, not generated concepts. Maintain `VISUAL_REVIEW.md` with reference page, evidence file, pass/fail, differences and action. Fix clear mismatches before calling presentation complete. Follow `13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md`: the independent Fable max reviewer approves faithful art and UI, requests fixes and re-reviews actual captures automatically. Do not seek owner signoff during the armed mission; substantial changes to approved art direction are prohibited, not an alternative to meeting the reference. If unable to produce final models/audio or test Steam, report that separately, retain playable placeholders as necessary and do not label those gates passed.

## Performance-compatible art contract
The pitch requires the appearance of a rich city, not full geometry or simulation outside the playable route. Follow `09_PERFORMANCE_AND_ENVIRONMENT.md` for three-tier scenery, facade kits, baked details, instancing, HLOD, skybox/impostors, crowds and lighting. Use the approved camera to compose convincing scenery; validate all branches, starts and cinematics. Final visual comparisons must be paired with frame-time reports, and no performance optimization may silently substitute a different art style or compromise HUD/hazard readability.
