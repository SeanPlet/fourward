# 07 — Professional racing world, power boots and sports broadcast

## The premise
Fourward is a fictional global professional powered-foot-racing sport, not an escape story or a group of street vandals. Think the spectacle of Formula 1 Grand Prix events, the esports readability and arena energy of Rocket League, the reactive commentary of football games and colourful anime sports presentation. These are inspiration only: use original league names, event logos, sponsors, graphics, sounds and voices. Do not reproduce licensed branding, athletes or announcers.

Grand Rush is the main championship format. The initial event is the Metro Madness Grand Prix, a sanctioned urban circuit using closed-off railway corridors, rooftops, construction zones and elevated routes. All hazards are part of this stylised fictional event; trains, mechanical gates and crash recovery are game-world sporting obstacles. Four athletes run on technologically enhanced power boots. They are rivals, not criminals or escapees. The public follows the athletes' rivalries, signature colours, techniques and spectacular comebacks. The league's comeback rules give non-winners access to increasingly varied equipment-module drafts in the pit area. The winner scores points, not a module. This gives the roguelite system a believable sporting rationale.

Future Grand Prix circuits (not built now): Tokyo Turbo, Alpine Overdrive, Sahara Sprint, Skybound, Coastal Clash and Volt Valley. Each may have its own track vocabulary, crowd personality, music and fictional sponsors. Architect circuit definitions so new venues can be added; do not add multi-map content to the first milestone. Metro Madness alone supports full championships through seeded configurations. Race format is point-to-point, not laps, by default; concept HUDs that say LAP 1/3 are non-binding.

## Power boots
Signature gear must be instantly recognisable from behind, with visible mechanical soles, energy cores, articulated shock absorbers and coloured acceleration trails. Keep a consistent boot technology platform with athlete-specific colourways and silhouettes, equal base physics. No wheels required: the primary locomotion is running and controlled powered strides, not skating or driving. Ground contact, anticipation, acceleration, skid, jump, magnetic grind and impact animations communicate weight and momentum. Boot visuals change subtly with selected modules (e.g. side thruster, phase shimmer, shield emitter) without obscuring silhouette. Cosmetic variants never grant stats.

| Mechanic | Fictional technology | Presentation |
|---|---|---|
| Powerstep | Lateral kinetic capture and release | Lean into skid, shoe sparks in three stages, mini-turbo on release |
| FLOW | Stored kinetic energy from skilled manoeuvres | Sole core fills, HUD meter, rising audio motif |
| Overdrive | Full-energy discharge | Controlled speed surge, gold plus athlete-colour trails |
| Rail grinding | Magnetic sole coupling | Lock-on click, sparks, clean release |
| Double Jump / Air Dash | Secondary propulsion modules | Short clear jet bursts |
| Rocket Slide | Rear propulsion assist | Low sliding posture, rear jet streak |
| Ghost Runner | Experimental phase module | Brief translucent distortion, compatible hazards only |
| Shield / attacks | Regulated league equipment | Clear warning and activation effects, fair cooldowns |

## Approved athlete art and broadcast identity
The user selected C, streetwear parkour. Match pitch pages 1, 3, 4, 5 and 6: original anime-stylised athletes, technical urban jackets and trousers, chunky mechanical running boots, confident expressive gestures, clear red/purple/yellow/blue signatures. A and B are historical alternatives, not production choices. Use placeholder rigs only in early phases; capture in-engine front, rear and action views for review of fidelity. Individual model details can be refined without changing the approved style. Apply the screen contracts in `08_APPROVED_ART_AND_UI.md`, including the upper-left position/standings, upper-right time/progress, lower-left FLOW and lower-right speed/module placement. The pitch's artwork is not a gameplay rules source.

## Sporting venue and presentation
Build crowd terraces behind safety barriers, rooftop spectators, sponsor flags, podium, start/finish gantries, race lights, broadcast drones, marshal stations and pit-module installation area. Fictional brand graphics must enhance the circuit, not camouflage hazards. Crowds are deliberately faked using grouped cards, instancing or inexpensive animations; no individual AI, physics or replication. Decorative drones, background trains and jumbotrons use lightweight local visual effects. Follow `09_PERFORMANCE_AND_ENVIRONMENT.md`. Clear racing line, signage and modular course connectors remain paramount. Keep bright sunlight, warm pastel buildings, vegetation, colourful rail vehicles, elevated branches, controlled neon and layered depth. Use stylish readable race numbering, speed marks and sports typography; no giant glow effects hiding track decisions.

- Main menu: animated professional paddock overlooking Metro Madness, league logo, athlete idle preparations, boot service animations.
- Lobby: athlete garage/ready bay with participant avatars, reserved character, ready light and settings; no navigable hub required.
- Loading: circuit map, route highlights, current race number, championship standings, optional tip.
- Intro: broadcast flyover, athlete name/colour/number and brief personality animation, commentator welcome; shorten subsequent rounds.
- Start: physical gantry lights synced to authoritative race tick, crowd anticipation, punchy GO.
- Gameplay: compact live standings, race progress, position, FLOW/active module, minimal callouts, optional commentary subtitles; local player's own camera remains main.
- Between races: pit stop presentation; winner celebrated, losers choose module cards, build inspect, installation effect; no extra gameplay downtime.
- Podium: winner trophy, flags/confetti, crowds, final standings, highlights and accolades; rematch in same lobby.

Optional replay/highlight cameras: implement simple event highlights on results screen first (event list with race/time/athlete). Recorded replay is stretch: only if stable, retain bounded input/snapshot history and event timeline, play locally as a separate visual mode; never force watching, never delay results/next race. Don't claim replay exists if only cinematic fixed camera or event list works.

## Commentators
Two original fictional broadcasters, provisional names Jax (energetic play-by-play) and Nova (witty technical analyst). They should feel like a professional sports broadcast, not constant tutorial narration. Distinct voices and delivery; choose original/licensed performances, no cloning identifiable real commentators without permission. No live LLM/TTS dependence. Start with text captions and local placeholder clips if assets unavailable; final voice library can be recorded or generated offline using approved licensed tools, with explicit approval for paid services. Store audio and subtitle metadata locally. Do not invent completed audio assets or claim recorded voice exists. Use authored variants, natural names and generic alternatives; avoid announcing arbitrary Steam usernames. Captions display exact spoken line with speaker label. Support separate commentary volume, on/off toggle, subtitle toggle, language-ready text keys and reduced chatter option. Master/music/SFX/interface/character voices remain separate buses.

### Semantic event catalogue and initial lines
| Event | Priority | Jax / Nova sample (write at least 3 variants for common events) |
|---|---:|---|
| Event intro / countdown | 4 | Jax: Welcome to Metro Madness! Four athletes, one finish line. / Nova: Watch those elevated routes today. |
| Lead change | 4 | Jax: Echo takes the lead! Beautiful footwork! |
| Single overtake | 2 | Jax: Blaze finds a gap and makes it count! |
| Multi-overtake (2+ within ~3s) | 4 | Jax: Two positions in one move! What a run! |
| Perfect dodge / slide | 1 | Nova: That timing was immaculate. |
| Combo milestone (3/6/9/12) | 2–3 | Nova: Vex is chaining those techniques beautifully. |
| Gold Step release | 2 | Nova: A textbook Powerstep chain. Look at that acceleration! |
| Trick / rail transfer | 2 | Jax: Bolt takes to the air! / Nova: Clean transfer, no wasted momentum. |
| Overdrive | 3 | Jax: Overdrive is online! Here comes the charge! |
| Draft-to-pass | 3 | Nova: That's a classic slipstream overtake. |
| Risk route success / fail | 2 | Nova: Risky line, but it pays off. / Ambitious choice. That cost some time. |
| Attack hits / defended | 2–3 | Jax: A perfectly legal bit of sabotage! / Nova: Great reaction, the shield absorbs it. |
| Major crash | 3 | Jax: Oof! That's a costly collision. / Nova: That train was not moving out of the way. |
| Recovery / comeback | 3 | Jax: From fourth to second! Don't count them out. |
| Race finish / photo finish | 5 | Jax: What a finish! Barely anything between them! |
| Module draft / legendary install | 2–3 | Nova: Vex has installed a phase module. The next race could look very different. |
| Match point / deciding race | 4 | Jax: One more win could seal this championship! |
| Champion | 5 | Jax: We have our Grand Rush champion! |

No insulting identity-based remarks, persistent bullying, real-world injury glorification or personal data in voice lines. Commentary is playful sports banter; use context-aware praise for recovery as well as crashes. Common crash call should not mock a beginner on every error. Name references use fixed athlete names, not arbitrary user input. All example lines are provisional originals.

### Event and scheduler architecture
`RaceEvent` fields: unique ID, match/race IDs, authoritative tick, type, actor/target athlete, old/new place, magnitude, context tags, validity/visibility. The gameplay authority publishes confirmed events. `BroadcastDirector` consumes events locally; `CommentaryRule` maps conditions, priority, speaker, clip variants, caption key, max age and cooldown. `CommentaryScheduler` chooses a single line or authored two-speaker exchange. No gameplay changes based on voice availability or selection.

Detect overtakes only from persistent rank change across comparable route stages (e.g. stable for 0.4–0.7s), not jitter at merge or unconfirmed predicted rank. Multi-overtake groups related transitions within 3s, suppresses redundant singles. Combo events only at milestones, not every perfect action. Crashes only if host confirms major impact. Successful attacks only on validated target outcome; avoid calling blocked hits successful. Comeback combines genuine gain in position and prior low rank. Photo finish only if finish interval <= proposed 0.12s; tune. Match point checks actual score arithmetic and remaining possibilities. Never announce winner before result confirmed.

Initial scheduler limits: one spoken line at a time, global 4–7s gap for routine calls, per-event 12–25s, per-athlete/type cooldown, shuffle bag for variants, no immediate repetition. Maintain priority queue max 3 events, expire stale routine events after ~3s; high-priority finish/champion may interrupt lower lines using short fade and clear captions. Avoid talking over countdown, important hazard warnings or other critical audio; voice sidechain duck music lightly, never suppress hazard SFX. Keep calls generally 1–3s, rare paired exchanges 4–6s. A two-line exchange can use a delayed follow-up if event context still valid; cancel when stale. Example: Overdrive → multiple overtakes → crash within several seconds may produce one coherent pre-authored reaction, not three competing lines. Prefer locally relevant or championship-significant events, allow background opponents when significant. Clients may hear different valid variants, but shared semantic facts must agree.

Add debug timeline with event ID, rule, eligibility, queue, chosen variant, drop reason, audio availability and playback start/end. Deduplicate reconciling/retransmitted events. Reset scheduler on phase changes; prevent prior-race commentary leaking into next race. Mute/volume changes immediate; captions independently configurable. If audio missing, optionally render subtitle without claiming voice playback. Package voice files with attribution and explicit licence records. Initial goal 40–60 short original clips across high-value events; expand to 80–120 varied clips after testing and approval, not a hard blocker for core race prototype.

### Broadcast acceptance
A scripted race event fixture triggers correct calls for overtakes, combo, sabotage, crash, comeback, finish and podium. Test no false calls due to rank jitter, duplicates, expired events or changing phase. Stress 10 events in 3s: important call wins, queue bounded, hazard SFX audible. Test mute, volume, subtitles, missing clip, language fallback, local and multiplayer. Capture one complete broadcast-presented race and report audio assets actually available. Commentary must make the sport feel alive without being needed to understand gameplay.
