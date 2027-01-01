# AI rivals and the companion

Simulated results, from tracks and seeds not used for tuning. The rivals use the same eight buttons, rules and information as a person.

## Difficulty

One dial from 0 to 1 walks from the Beginner through Casual (0.33) and Experienced (0.67) to the Expert (1). It changes timing, reaction, lapses, how far ahead the rival reads and how well it plans. It never changes speed.

Share of races a player wins against three rivals at each setting. An even fight is 25%.

| Player | 0 | 0.15 | 0.30 | 0.45 | 0.60 | 0.75 | 0.90 | 1 |
|---|---|---|---|---|---|---|---|---|
| Beginner | 25% | 11% | 2% | 0% | 0% | 0% | 0% | 0% |
| Casual | 80% | 65% | 33% | 7% | 0% | 0% | 0% | 0% |
| Experienced | 98% | 97% | 92% | 74% | 38% | 15% | 6% | 1% |
| Expert | 100% | 100% | 99% | 96% | 82% | 63% | 45% | 25% |

- **Four named levels are too coarse.** One step of 0.15 can turn an even fight into a lost one. Offer names, but move the dial by 0.05 behind them.
- **Pick the first setting from a practice run,** then adjust: after a win up 0.05, after a last place down 0.05. Tell the player, and let them lock it.
- **Mix the grid.** Three rivals at the same level make one wall. Set them 0.1 below, at, and 0.1 above the player, with different personalities.
- **Zero is not easy enough for everyone.** A real first-timer may be worse than the lab's Beginner. Leave room below.

## What better decisions are worth

An evolutionary search changed only the choices of a player and kept the hands the same. On tracks it had never seen:

| Player | Wins against three of its own kind | Quicker by |
|---|---|---|
| Casual | 80% | 1.35 s |
| Experienced | 65% | 0.76 s |
| Expert | 55% | 0.37 s |

A casual player who thinks better gains more than one who presses better. All three found the same recipe: boost at once, always Powerstep, chase FLOW harder than feels safe. Two things follow.

- **Teach those three habits in the tutorial.** They are worth more than practice, and they are fun to do.
- **Everyone ending on one recipe is a warning.** Boosting at once stops being the only answer with the new Overdrive. Always using Powerstep is worth a look when people play: it should cost something.

## Companion

A helper in solo races against three equal rivals. Alone, a player wins about 25%.

| Helper | Casual player wins | Experienced player wins | Felt? |
|---|---|---|---|
| Scout: calls out hazards, so the player misses fewer | 37% | 31% | Yes |
| Scout, twice as good | 49% | 33% | Takes over |
| Medic: one saved knock and one saved combo a race | 28% | 25% | Barely |
| Pacer: trickles FLOW when the player is alone | 27% | 23% | No |
| Sprinter: a short tow when far behind | 27% | 23% | No |
| Nobody | 27% | 23% | |

Only the Scout matters. It makes the player better instead of doing something for them, and it fits a commentator or a pit voice, which the broadcast style already has. Keep it at normal strength, solo only, and off in online play. The lab assumed that a good call halves the moments of inattention; only a playtest can tell whether a voice does that or just annoys.


## How to build the rivals

The lab's rivals are good enough for a first version: explainable, reproducible from a seed and adjustable by hand. Port them as they are. Do not train a neural network for this game: nothing in the results asks for one, and nobody could tune it afterwards.

**One player, four layers.** All of it runs inside the 60-tick simulation and writes the same eight buttons a person uses.

| Layer | What it does | In the lab |
|---|---|---|
| Eyes | Reads the road up to a set distance, rivals nearby and warnings, each after a reaction delay. Nothing else. | `view`, `react` |
| Plan | Tries the possible lanes and actions over the next one to four obstacle rows, adds up time, risk and FLOW, and takes the cheapest | `row_cost`, `depth` |
| Habits | When to boost, which branch to like, when to use a card, how keen on FLOW | the personality values |
| Hands | Turns the plan into presses with a timing spread, lapses and wrong buttons | `sigma`, `lapse`, `confuse` |

Personality lives in Habits. Difficulty lives in Eyes, Plan and Hands. Keep the two apart: an aggressive Rookie and an aggressive Legend should both be possible.

**Rules to keep**

- The rival never reads the host's truth: no trap before it is visible, no card offer but its own, no rival's button.
- No extra speed, at any difficulty. If a rival must slow down for a weaker player, make its hands worse.
- Every random draw comes from a generator seeded by match, race and slot, so a bug report with a seed replays exactly.
- Plan once per row and when something changes, not every tick. Measure the cost in Godot; the lab's speed says nothing about GDScript.

**Files to port**, in this order: `engine/mind.hpp` (`Pilot`, about 100 lines), `configs/archetypes.json` as a `Resource` per personality, and the difficulty mix from `lab/experiments_more.py` (`difficulty`). `export/recommended.json` holds the values.

**How to check the port:** let the Godot rival and the lab rival run the same course from the same seed with timing spread at zero. They must press the same buttons on the same ticks. After that, compare race times over 200 seeded races.
