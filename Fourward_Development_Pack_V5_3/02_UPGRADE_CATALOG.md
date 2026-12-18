# 02 — Roguelite upgrade catalog and draft rules

Cards are official league equipment-module choices installed on power boots or compatible gear between races; the pit draft is part of the sport’s comeback regulations. All cards are match-only, reset after championship. All racers have same base movement and skill systems; cards enhance rather than replace them. Implement at least 25 tested cards, beginning with a small coherent set of 12–15. The following 40 concepts form a candidate pool, not a mandate to implement untested complex powers. Rarity indicates build potential and complexity, not automatic victory. Tune all magnitudes.

## Offers and validation
| Place | Choices | Common | Rare | Epic | Legendary |
|---|---:|---:|---:|---:|---:|
| 1st | 0 | — | — | — | — |
| 2nd | 2 | 75% | 21% | 4% | 0% |
| 3rd | 3 | 60% | 29% | 10% | 1% |
| 4th | 4 | 48% | 32% | 17% | 3% |

Per-slot weights before filtering; unique eligible card IDs, deterministic host seed separate from track seed. Choose rarity then eligible card; re-normalise weights when bucket unavailable; no reroll exploits. If insufficient eligible unique cards, offer fewer and document reason; maintain guaranteed meaningful legal fallback until match cap. No forced replacement of an existing active card: show clear swap preview, retain inactive card in collection but only selected active functions, permit equip during draft/pre-race. Passive effects compose. Max one manual Q slot. Most cards max stack 1; explicit numerical stackable cards max 2 (with diminishing return); no duplicate cards offered within same draft. No draft on deciding race. Timer 15 s; auto-select deterministic valid offer on timeout. Host validates offer/racer/match/round/phase and idempotent confirmation. AI evaluates compatible synergies. Winner sees scoreboard, can inspect builds and set active slot if applicable.

## Candidate cards
C = common, R = rare, E = epic, L = legendary. P = passive, T = context-triggered, A = manual active. Numbers are starter examples; cap globally as skill spec. Asterisk marks suggested first pool (15 cards).

| ID / card | Tier/type | Effect and design boundary |
|---|---|---|
| double_jump / Double Jump * | R/P | One extra jump per airborne sequence; no extra reward IDs; ensure contextual input resolves clearly. |
| air_dash / Air Dash * | E/A | Forward dash during jump, 8 s cooldown; swept collision, no checkpoint skip. |
| rocket_slide / Rocket Slide * | R/T | Perfect slide grants brief +10% speed for 0.65 s; 3 s cooldown, strongest-speed rule. |
| super_spring / Super Spring * | C/P | +15% normal jump height, stack cap 2 with diminishing return; validate low ceilings. |
| featherweight / Featherweight | C/P | Improved air steering and mildly reduced descent; retain baseline track viability. |
| lane_blink / Lane Blink | E/T | Faster lane transition once every 5 s; no teleporting through blockers or duplicate credit. |
| long_jumper / Long Jumper | R/P | Controlled airborne momentum preservation; capped distance and speed. |
| wall_runner / Wall Runner | E/T | Short wallrun on authored compatible surfaces; fallback normal route always present. |
| bubble_shield / Bubble Shield * | C/P | Absorb first compatible collision each race; consumes charge, no perfect reward for collision. |
| ghost_runner / Ghost Runner * | E/A | 1.0 s phase through tagged compatible solids, 15 s cooldown; no falls, route bypass or boundary skip. |
| quick_recovery / Quick Recovery * | C/P | Reduce recovery by 15%; stack 2 with diminishing return and minimum penalty. |
| rubber_body / Rubber Body | C/P | Reduce minor impact momentum loss; no free reward from crashing. |
| second_chance / Second Chance | R/P | Reduce first major fall penalty per race; still safe recovery. |
| reflect / Reflect | R/P | Reflect one compatible incoming projectile per race; no recursive reflects. |
| unstoppable / Unstoppable | R/T | Brief disruption protection after major recovery, capped; not unlimited obstacle immunity. |
| coin_fuel / Coin Fuel * | C/P | +1 FLOW per token, subject to stage budget; stack 2 capped. |
| slipstream / Slipstream Plus * | R/P | +1 FLOW/s draft, modest encounter cap increase; baseline drafting remains for all. |
| near_miss / Daredevil * | C/P | +3 base FLOW on valid perfect dodge; same reward group, no double pay. |
| perfect_runner / Perfect Runner * | R/P | +3 base FLOW on successful perfect action group, shared per-hazard cap. |
| adrenaline / Adrenaline | R/T | Small temporary recovery acceleration after major collision, 12 s cooldown; never profitable to crash deliberately. |
| underdog / Underdog | R/P | Modest bonus to active skill FLOW while genuinely trailing, gated by progress gap; no reward for deliberate stalls. |
| overdrive / Overdrive Plus | E/P | Extend full Overdrive by 0.3 s, capped; no infinite duration. |
| banana_trail / Banana Trail * | R/A | Drop visible temporary slippery trap behind; 10 s cooldown, predictable counterplay. |
| shockwave / Shockwave | E/T | Eligible strong landing creates telegraphed small disruption radius, 10 s cooldown, no attack on every jump. |
| sticky_bomb / Sticky Bomb | E/A | Cartoon slowing projectile with clear warning and dodge opportunity; 12 s cooldown, limited target range. |
| ram / Ram | R/T | During boost, deliberate contact can briefly stumble opponent; 8 s cooldown, no pushing off impossible edges. |
| emp / EMP | E/A | Briefly suppress nearby manual active slots, not base movement or core FLOW; clear telegraph, 15 s cooldown. |
| oil_slick / Oil Slick | R/A | Visible short-lived slippery track patch with safe bypass; 10 s cooldown. |
| giant_mode / Giant Mode | L/A | Temporary giant form smashes tagged breakables; normal hazards and route validation still apply. |
| tiny_terror / Tiny Terror | E/A | Shrink temporarily, access marked narrow shortcut; safe baseline alternative always. |
| time_thief / Time Thief | L/T | Perfect dodge emits brief telegraphed slow to nearby rivals, cooldown and immunity. |
| copycat / Copycat | L/A | Temporarily copy eligible rival active; whitelist, one active slot, no recursive copy. |
| portal_runner / Portal Runner | L/A | Activate between authored route anchors only, legitimate checkpoint mapping; no arbitrary teleport. |
| turbo_wings / Turbo Wings | L/A | Limited glide and air boost, validated route corridors and speed cap. |
| trickster / Trickster * | C/P | Successful ramp trick grants small landing speed bonus after valid landing; one per launch. |
| flow_master / Flow Master | E/P | Improve combo grace or capped gain ceiling, not uncapped multiplier; test as alternative to x5 base. |
| rail_king / Rail King | R/P | +4 base FLOW for clean grind or marked transfer, capped opportunity. |
| counterattack / Counterattack | R/T | Successfully evading telegraphed opponent ability grants small FLOW, one per attack ID. |
| combo_insurance / Combo Insurance * | R/P | First collision per race retains combo but still loses momentum and FLOW; consume charge. |
| precision / Precision * | C/P | Widen perfect-action windows by ~10%, bounded by physical safety and server validation. |

Additional optional card variant Risk Taker: more FLOW for precise actions, larger crash penalty. High Voltage: a high-combo Overdrive grants small duration bonus within cap. Treat as alternatives to existing card slots if pool balance demands. Do not implement cards with identical effects disguised by names.

## Card data contract
Unique ID, localisation keys, category, rarity, icon/art, effect description with numbers, activation type, cooldown, duration, max stacks, compatible states/route tags, prerequisites, exclusion groups, modifier priority, magnitude/cap, target rules, VFX/SFX, host validation and test fixture. Use typed resources and composable effects; no giant switch statement or arbitrary eval. Recompute derived stats from baseline + validated card set, not by repeatedly applying mutations. Race reset restores charges and clears transient statuses, not owned cards.

## Synergy examples
- Flying Menace: Double Jump + Air Dash + Super Spring + Trickster; elevated routes and precise landings.
- Demolition Train: Giant Mode + Ram + Adrenaline + Quick Recovery; breakable paths, risks still matter.
- Untouchable: Bubble Shield + Ghost Runner + Reflect + Combo Insurance; protects execution, not permanent invulnerability.
- Speed Demon: Rocket Slide + Daredevil + Perfect Runner + Overdrive Plus; converts skill into bounded momentum.
- Rail Specialist: Rail King + Double Jump + Precision + Trickster; technical route opportunities.
- Absolute Menace: Banana Trail + Shockwave + Sticky Bomb + Oil Slick; only one manual slot active, others context or swapped between races; do not pretend all manual cards fire simultaneously.

## Counterplay and tests
All attacks have warning, range, cooldown, valid target, max duration and safe bypass/recovery. Start disruption at 0.3–0.6 s, cap continuous chain and grant approximately 1 s immunity after disruption; cannot disable lane switching/normal jump continuously. Shield and immunity precedence explicit. Host validates projectile/trap spawn and outcomes; never spawn client-authoritative hazards. No damage through incompatible route branches or walls. Test each card alone, pairs with relevant modifiers, maximum legal stacking, reset, AI usage, network idempotency and no-card baseline wins. Cards cannot circumvent checkpoint, physics or FLOW caps. Defer experimental cards until stable.
