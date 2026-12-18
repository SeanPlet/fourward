# 03 — Metro Madness track and route design

One colourful city, not seven maps. Metro Madness is a professional sanctioned powered-foot-racing Grand Prix: closed-off routes, fictional sponsor banners, grandstands, rooftop spectators, start lights, broadcast drones, marshal barriers, pit area and podium. Keep all hazards readable; the city is a sporting venue, not an escape from authorities. See `07_SPORTS_WORLD_AND_BROADCAST.md`. Core visual reference: `references/01_player_perspective.png`. Five default lanes, branches may narrow to 2–3, wide station sections reconnect. Distinct track edge geometry, route arrows and silhouettes; no colour-only cues. Aim for approximately 600–900 m baseline course length at 12 m/s plus speed variation, tuned to 45–75 seconds for typical players. Use seeded authored modular layouts, not arbitrary random obstacle placement.

## Example race timeline (illustrative)
0–8 s Central Station (warmup, basic obstacles); 8–20 s Urban Railway (train roofs and first Powerstep chain); 20–34 s Market / Rooftop branch (safe awnings vs technical ramp/rail); 34–46 s Industrial Junction (breakables or risk route); 46–55 s Neon Underground (slide/dodge rhythm without mandatory music timing); 55–65 s Skyline Finale (final branch and overtaking). Branches reconnect before mandatory checkpoint stages. Different seeds rearrange compatible segments within district ordering; not all districts need appear in every race if coherence and length maintained.

## Proposed 28 segment templates
| ID | District | Gameplay focus / branch |
|---|---|---|
| S01 Start platform | Station | Wide five lanes, start grid and countdown |
| S02 Barricade slalom | Station | Safe vs precise lateral dodges |
| S03 Low signs | Station | Slides, safe spacing |
| S04 Token lane | Station | Basic boost charge, alternative line |
| U01 Stationary trains | Railway | Alternating safe lanes |
| U02 Oncoming schedule | Railway | Visible moving train telegraph |
| U03 Train ramp | Railway | Trick opportunity and baseline bypass |
| U04 Roof hopping | Railway | Technical jumps across train tops |
| U05 S-curve | Railway | Qualified Powerstep sequence, safe line |
| U06 Viaduct split | Railway | Elevated vs main route entry |
| M01 Market awnings | Market | Timed slides, colourful stalls |
| M02 Delivery lane | Market | Crates and moving vehicle timing |
| M03 Rooftop ramp | Market | Branch connector, ramp trick |
| M04 Narrow alley | Market | Risky alternative, sight lines |
| R01 Roof gaps | Rooftop | Baseline jumps, advanced faster line |
| R02 Rail entry | Rooftop | Tagged grind entry and normal path |
| R03 Rail transfer | Rooftop | Optional precision transfer |
| R04 Drop and roll | Rooftop | Perfect landing, rejoin main |
| I01 Cargo slalom | Industrial | Moving cargo schedule |
| I02 Breakable walls | Industrial | Power-card shortcut, baseline path |
| I03 Crane gates | Industrial | Warning telegraph and dodge |
| I04 Conveyor section | Industrial | Momentum and slide |
| I05 Risk connector | Industrial | Narrow shortcut, validated recovery |
| N01 Tunnel entry | Underground | Lighting transition, visible exits |
| N02 Low ceiling run | Underground | Slide sequence |
| N03 Train alternation | Underground | Predictable dynamic hazards |
| F01 Skyline fork | Finale | Safe vs difficult last shortcut |
| F02 Finish straight | Finale | Final boost opportunity, validated finish |

Each template can contain compatible authored obstacle variants, but cannot increase difficulty by creating unsolvable paths. Build 5–8 greybox templates first, then expand only after validation. Keep visual district transitions natural.

## Route types and tradeoffs
- Main: baseline-safe, longer or fewer skill opportunities. Never requires randomly acquired upgrade.
- Elevated: ramp, train roofs, rooftops and rail grinds; precision jumps, landings and optional card shortcuts. All mandatory access points have baseline alternative.
- Risky: narrow lane or more complex hazard sequence, shorter time if executed correctly; collision penalty can erase gain.
- Power: marked breakable/phase-compatible route or narrow passage for appropriate card; ordinary route available alongside it. Clearly telegraph compatibility before branch commitment.

Example branch timings, not measured: main 30 s, technical 24 s with clean execution, high-risk 21 s perfect but 30+ with crash. Ensure no universal dominant path. Do not give rare cards uncounterable instant finish advantage. Branch preview arrows, rail/roof silhouettes and hazard previews provide enough reaction time at maximum speed. Routes diverge and rejoin visibly without invisible walls or camera clipping. Track knowledge should help even with procedural variations via recognisable segment vocabulary.

## Segment data and assembly
`TrackSegmentDefinition`: ID, district, scene, entrance/exit transforms and lane indices, length, logical stage range, branch IDs, connectors and checkpoint gates, collision bounds, allowed neighbors, difficulty, traversal time estimate, obstacle variants/schedules, skill opportunity IDs and timings, pickup anchors, safe recovery anchors, rail splines, max supported speed and validation metadata. Manifest includes ordered segment IDs, transforms, selected variants, stable IDs, obstacle schedule origin, branch mapping, finish and version/hash. Host owns seed and manifest, clients acknowledge same manifest. Never rely on unverified floating random calls on different clients.

Use graph connectivity with reachability simulation at baseline movement (ground/air/slide states and transition limits), conservative timing buffers at speed cap, branch exit/rejoin compatibility, collision/visibility checks, deterministic hazard scheduling, and safe spawn recovery validation. Rejection sampler with bounded retries and known safe fallback course. Run many seeds headlessly where possible; keep failing seed examples. Author tests for at least one baseline path at maximum supported speed without needing cards. Ensure reasonable Flow opportunities on all route archetypes; no spam zones. Use stable per-racer opportunity and pickup IDs across respawns.

## Progress and finish
Map branch progress to shared start/end stage anchors using monotonic local distance along actual route. Position comparison uses stage index, mapped progress, then deterministic tie-breaker; treat live rank as estimate, finish time authoritative. Validate checkpoint crossing in order and finish gate; no arbitrary teleport, grind, portal or recovery bypass. Save last valid recovery anchor; respawn at or behind last valid progress, not beyond next checkpoint. Stage boundaries are placed across all legitimate branches. Avoid rank jumps on merge by testing branch length mappings. Race winner is first valid finish, not first crossing arbitrary world Z.

## Hazard readability and dynamic rules
Low barricade = jump or lane change; overhead gate = slide or switch; train front = clear lane with visible warning; broken track = jump/alternate path; rail transfer = visible jump cue. Moving hazard follows host race clock; no independent random client schedules. Use stable world collision and conservative swept tests; separate cosmetic trains outside track. For breakables, default per-racer clearance/presentation where sharing would unfairly affect following racers; any shared destruction must be explicitly synchronised and balanced. Player traps are host-owned temporary hazards with safe bypass, warnings and lifetime. No cosmetic clutter blocking obstacle visibility.

## Map acceptance
- Every template independently playable, connector and collision checks passed.
- 25+ templates by final gate, seeded combinations valid, at least one baseline route; document tested seed count and failures.
- At least one elevated, technical rail, risky and power-route example demonstrated with rejoin and recovery.
- Route comparison measured with safe, expert and card builds; no route always superior.
- Independent cameras work on curves/branches and track visibility at max boost; clear hazard telegraphs with reduced effects.
- Capture actual in-engine screenshot and a full race for final review; concept art alone does not pass.

## Mandatory scenery strategy
Follow `09_PERFORMANCE_AND_ENVIRONMENT.md`. Treat the city as a bounded racing corridor surrounded by theatrical sets: shallow building fronts and low-poly shells, baked details, grouped foliage and crowd impostors, layered distant skyline. All accessible routes, train roofs, rail grinds and interactive hazards remain actual validated 3D. Decorative objects do not have gameplay colliders or AI; provide efficient physical track boundaries where necessary. Prewarm segment assets and preserve simulation for every active racer, independent of local visual residency. Benchmark at maximum speed, on elevated branches and during four-player late-race effects; do not expand the city until the representative corridor meets its measured budget.
