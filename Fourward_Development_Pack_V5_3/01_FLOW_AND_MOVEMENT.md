# 01 — FLOW and movement specification

## Objective
Create Fourward's equivalent of Mario Kart drifting: an accessible but expressive skill loop that provides repeatable advantages even without upgrade cards. Safe play must remain viable. Each mechanic below is a proposed first tuning pass; use exported resources and playtest rather than treating numbers as final.

## Inputs
| Action | Keyboard | Controller default (Xbox labels) |
|---|---|---|
| Lane change | A/D or left/right | Left stick horizontal or D-pad |
| Jump / contextual aerial trick / landing / grind hop | Space; W/up for normal jump | A |
| Slide | S/down | B |
| Hold Powerstep modifier | E | Left bumper |
| Activate FLOW boost / Overdrive | Shift | Right trigger |
| Active card | Q | X |
| Standings and builds | Tab | Y |
| Options | Esc | Menu |

Rebind all actions. Digital lane changes are discrete with configurable repeat and dead zone; do not let stick noise repeatedly trigger. Space airborne priority: valid grind hop (if grinding), valid pre-landing technique, valid trick window, then card-based additional jump; only consume one action per press. Tune this priority with players; if Double Jump conflicts, use a clear alternative input or context and update tutorial/remapping. No repeated jump presses creating multiple rewards for the same obstacle. E only modifies lane changes; Shift never starts a Powerstep. Release E to cash out a qualified chain. Normal lane switching never requires E.

## Baseline movement
| Parameter | Initial value |
|---|---:|
| Base forward speed | 12 m/s |
| Global supported speed cap | 18 m/s |
| Lane width | 2.2 m |
| Lane change | 0.16 s |
| Normal jump apex | 1.5 m |
| Slide duration | 0.7 s |
| Jump buffer / coyote time | 0.10 / 0.08 s |
| Minor recovery | 0.35 s |
| Major recovery | 1.2 s |
| Fall recovery | 1.5 s |
| Recovery protection | 0.75 s, until safe if needed |

Forward acceleration is eased; lane change sweeps physical collision, never teleports through hazards. Permit airborne lane changes, queued adjacent shifts with cap, and controlled landings. Track local coordinates along centreline; support segment curves, lane count changes and route transitions. A lane change has start, target, progress and completion; host checks actual swept clearance. Use stable simulation ticks and event IDs. Preserve animation responsiveness without using visual animation as collision authority. Make player-body collisions nonblocking unless an explicit attack applies.

## Powerstep — signature drift mechanic
Hold E and switch lanes near a legitimate challenge to initiate a stylised lateral skid: lean, shoe sparks, motion trail, slight forward speed commitment. Chain qualified transitions within 1.8 s of each other, release E for a mini-turbo. Normal evasive movement remains available while holding E. A direction change can qualify only if the player actually clears a unique upcoming authored hazard or completes a tagged technical route transition, and completes a legitimate lane change in a reachable, configured challenge window. Merely weaving in clear track never gives charge.

| Chain tier | Qualified transitions | Mini-turbo on release |
|---|---:|---|
| Powerstep / blue sparks | 1 | +8% for 0.8 s |
| Hyperstep / purple sparks | 2 | +15% for 1.2 s |
| Overdrive-tier Powerstep / gold sparks | 3 | +25% for 1.8 s |

To avoid confusion, call the gold Powerstep tier **Gold Step** in UI; reserve **Overdrive** for full FLOW. Initial charge gain: +10 FLOW per unique qualifying transition (subject to event budget). Chain expires if gap exceeds 1.8 s, after crash, respawn or forced route reset; if expired without releasing, discard charge in prototype. Limit cashout to once per 1.5 s after prior mini-turbo ends; no empty-chain boosts. Max three qualified transitions, no further mini-turbo increase. Tune exact grace periods. On releasing E, consume charge immediately; never stack duplicate cashouts. Powerstep is a deliberate risk/reward, not mandatory for basic lane switches. Compare simplified variant where cashout grants FLOW only if mini-turbo plus FLOW creates runaway effects. Do not enable both benefits without balance testing.

## Perfect actions
Track authors mark valid opportunities with unique IDs, expected action, approach trigger, clearance boundary, direction, route and eligible surfaces. Server determines outcome using simulation timestamps and swept geometry. Rewards are granted only after successful clearance/landing, not at button press. Calculate timing relative to the last safe initiation based on current speed, lane transition duration, jump/slide envelope and obstacle motion, not an arbitrary fixed distance. Start with wide, teachable time windows, expose tuning; no need to dodge literally at collision boundary.

| Technique | Qualification and proposed window | Base FLOW |
|---|---|---:|
| Perfect dodge | Start a valid lane change within a 0.20 s window before the last safe initiation; clear the obstacle fully. | 15 |
| Perfect slide | Initiate slide in a 0.20 s window before latest safe onset; remain low until clear. | 15 |
| Aerial trick | One press during a marked ramp/drop trick window (initial 0.30 s); credit after controlled landing. | 10 |
| Perfect landing | Press Space in last 0.15 s before eligible surface contact; land safely. | 15 |
| Rail grind | Enter tagged rail from valid jump/route and complete designated section or exit cleanly. | 10 |
| Powerstep | Complete qualified transition while modifier held. | 10 |
| Perfect route transition | Successfully traverse authored technical connector with timing/clearance condition. | 20 |

A safe dodge or slide outside the perfect window still avoids the obstacle, no bonus. Too-late attempts collide normally. On a normal ground landing, no input is needed. Perfect landings preserve momentum where marked drops would otherwise apply a small landing penalty; no penalty on ordinary small jumps. Trick animation must not lock steering or create an unavoidable hit. One trick per eligible launch, one landing reward per eligible drop; repeated jumps on flat ground are not opportunities. Near-miss reward is part of the dodge system, not a duplicate passive payout. Use stable IDs for risk zones and avoid credit for unrelated inputs.

## Rail grinding and parkour
Authored rail splines with entry volumes, target exit, speed cap and required clearance. Snap only inside valid entry tolerance and with suitable velocity; visual lean and sparks. Maintain forward travel, jump to next rail or exit via contextual input; lane change only at marked transfer connectors. Hazards visible early. Basic grind is accessible, technical transitions reward FLOW. Use normal movement, safe recovery and checkpoint progression when exiting. No rail hopping to skip checkpoints or reset opportunity IDs. Begin with two rails and one transition in greybox before final art.

## Slipstream / overtaking
Following a rival on the same compatible route within an initial 2–8 m forward gap and lateral tolerance of roughly 0.8 m earns 3 FLOW/s after 0.5 s continuous draft. No reward through walls, around incompatible branch levels or behind non-racers. Cap draft accrual to 12 FLOW per continuous encounter, require meaningful separation before renewal (e.g. 2 s outside eligible range); no stationary looping. Rival obscuring track increases risk, not hard UI obstruction. Break away at a good lane/route and activate boost to pass. Draft is a baseline mechanic; cards may enhance it within caps.

## FLOW economy
One race-local meter, 0–100. Tokens grant +2 FLOW each (configurable); skill is the principal source. Limit density of tokens and per-stage pickup budget. Passive pickup/draft does not increase combo. A qualifying skill action increments consecutive combo, and multiplies its eligible gain using the tier **before** the increment. Initial tier proposal x1 for 0–2 prior events, x2 at 3–5, x3 at 6–8, x4 at 9–11, x5 at 12+; cap at x5. Test x2 or x3 cap as safer fallback. Example: at combo 3, a perfect slide adds 30 FLOW before opportunity cap. Combo grace initially 5 s of race simulation time, pauses only offline; tune to track spacing, expires without new qualifying event. A crash resets combo and removes 50% current FLOW, no punishment for safe actions except combo timeout. Finish, respawn, race restart and rematch reset transient state as specified; respawn from crash does not double deduct. Combo remains on normal boost; full Overdrive consumes combo in V2 baseline.

Prevent double-dipping: skill reward events have stable `(race, player, opportunity, action)` IDs, plus per-opportunity family. Within same hazard clear, Powerstep and perfect dodge/slide share a reward group: grant highest eligible base FLOW, increment combo once, while Powerstep may gain one chain charge. A ramp trick and landing may both qualify only if distinct authored action windows and IDs; cap shared launch/landing group base gain at 25. Per-hazard total FLOW after multiplier capped at 40, configurable. No reward when meter full except combo progress within actual opportunities. Host validates rate, clearance and duplicates. No reward for intentional repeated farming of the same obstacle after recovery. Cards cannot remove these safeguards.

## Boost and Overdrive
Shift activates a boost only when enough FLOW and no boost/cooldown is active. Normal boost: 40–99 FLOW, spend 40, +20% speed for 1.5 s. Full 100: activate Overdrive, spend all 100, +25% for 1.8 s, reset combo; distinctive gold/character-accent FX, audio, FOV change. Initial common post-boost cooldown 0.5 s. No passive invulnerability or automatic obstacle clearing. Give beginner tutorial enough token/skill opportunity for a normal boost. The original design's separate token boost meter is replaced by FLOW; no double resource or auto-activation. A lower threshold is a proposed accessibility decision, tune based on testing.

Speed bonuses from Powerstep, boost, pads and card effects resolve using strongest active speed multiplier, not unrestricted multiplication; cap effective forward speed at supported maximum. Test extensions and cooldown interactions. When one effect ends, any remaining legal effect applies; avoid stacking durations by repeated triggers. Card modifiers are bounded, documented and applied deterministically. Obstacle authoring must validate at max speed including network tolerance. Speed is never increased by unbounded raw stat cards.

## HUD and audiovisual feedback
Bottom-left FLOW meter (approved pitch layout; see `08_APPROVED_ART_AND_UI.md`) with numeric/segmented readout, READY at normal threshold, OVERDRIVE READY at full, combo count and tier. Powerstep sparks show charge, small optional three-pip feedback. Contextual text: PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GRIND, GOLD STEP. Distinct audio/visual symbols for timing. Local character colour remains identity; tier colour plus shape/label communicates state. Brief feedback, no giant notifications over hazards. Reduced flashes, effects, speed lines, camera shake. Developer HUD shows approach timing, opportunity IDs, event results, charge, speed sources and host/prediction mismatch.

## Implementation contracts
`MovementConfig`, `FlowConfig`, `SkillOpportunity`, `SkillEvent`, `FlowComponent`, `PowerstepState`, `BoostState`, `SkillActionValidator`, `GrindState` or equivalents. Simulate movement and validate effects with authoritative ticks; clients predict motion/feedback, reconcile with host events. Each event logs reason for qualification/rejection. Never trust a client reporting 'perfect' or a locally calculated reward. Accessibility and input remapping apply equally in online play.

## Acceptance tests
- Safe vs perfect vs late action with baseline and max speed; correct visible feedback, no impossible window.
- Powerstep empty zigzags produce zero charge; three valid distinct transitions charge correct tier; release and collision/timeout resets.
- Same hazard can't award multiple duplicate events, even after respawn/replay or retransmitted packets.
- Trick spam on flat track gives zero; valid trick plus landing respects group cap; double jump works without input conflict.
- Rail entry, transfer, exit, fall and rejoin respect route progress and checkpoint rules.
- Slipstream does not award through wall/other branch; accrual/cooldown caps hold.
- Meter thresholds, spends, combo tiers, expiry, crash and boost cap behave consistently.
- Controller, keyboard and remapped inputs function; reduced effects are readable.
- Expert using no cards can beat a safe baseline run on identical course; quantify in balance sheet, not just subjective claims.
