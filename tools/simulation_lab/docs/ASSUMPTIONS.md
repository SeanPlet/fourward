# What the lab is built on, and where it differs from the game

Read this before quoting any number from the lab.

## What is exact

The movement, collision, route, rail, launch, FLOW, combo, Boost, Overdrive, Powerstep, perfect-action and progress rules are a line-by-line port of the GDScript on `dev/fourward-autonomy` at 9b78c36. The lab reads the game's own `.tres` files for every number and every course, so there is no second copy to drift.

`python3 -m lab.parity` replays 46 recorded Godot runs (60 and 120 ticks a second) and compares 324 values: finish tick, finish fraction within the tick, FLOW, combos, boosts, mini-turbos, hits, grinds. All are equal, with no rounding difference.

**Not covered by any Godot recording, so unverified:** slipstream between racers, major crashes, falls, moving trains, and the FLOW-only Powerstep variant. They are ported from the same source files, but no recorded race in the repository exercises them with published results.

## What is the lab's own model

The game has no cards in play, tokens, rivals' AI, championship or network code yet. These parts follow the text of the design pack, and where the pack gives a range or only words, the lab picked a number:

| Part | The lab's choice |
|---|---|
| Disruption (being hit by a rival) | 30% to 60% slower for 0.4 to 0.6 s, then 1 s immune. No FLOW or combo lost. |
| Sticky Bomb | 1 s warning, 28 m range, dodged by changing lane in the last 0.35 s |
| Traps | One lane wide, visible, 22 m behind is worth dropping |
| Air Dash, Rocket Slide, Trickster | Short speed bonuses of 12% to 35%, for under a second |
| Tokens | Groups of three in a lane, +2 FLOW each (the pack's number), 0.6 m pick-up radius |
| Time between races | 5 s loading, 3 s countdown, 5 s results, 12 s draft. Only countdown and results come from the game's design. |
| Four cards | Wall Runner, Tiny Terror, Copycat and Portal Runner are **not simulated**. They need track content or rules that do not exist. |

Generated tracks use the game's segment format and obstacle shapes. Moving trains, wall runs, breakable walls and portals are not generated.

## What is assumed about people

Nobody has measured a Fourward player. The ten player types differ in the spread of their timing (30 to 95 ms), reaction time (0.22 to 0.45 s), lapses (1% to 8% of actions come too late), wrong buttons, how far ahead they read and plan, what they value, and how steady they are from race to race. All are in `configs/archetypes.json`.

They see only what a player sees: the road within their reading distance, rivals, warnings after their reaction time, and their own HUD. They act through the same eight buttons. They never know a card offer, a trap or a rival's intent in advance, and never get extra speed.

Experiment E15 reruns the main conclusions with people who are 30% sharper, 50% sloppier, twice as absent-minded, steadier, moodier, and less interested in FLOW. None of the main conclusions flipped. Experiment E24 covers what E15 does not: people who are much less steady from race to race. There the expert's share of titles in a mixed group falls from 94% to between 55% and 75%.

**Consequences to keep in mind**

- Win rates between skill levels are the most assumption-dependent numbers in the lab. Seconds gained by a card or a route depend mostly on the ported rules, and are much firmer.
- The players do not learn, tilt, bluff, hold grudges, gang up, talk or laugh.
- The Beginner avoids obstacles better than many first-time players will. Real beginners may also misread what an obstacle is.
- They take the middle of the lane and never misjudge where a lane is.

## How to read the statistics

- Every experiment runs twice: on exploration seeds and 24 tracks, then on validation seeds and 24 tracks that were never looked at while tuning. "Confirmed" means both intervals lie on the same side of zero.
- Variants are compared on the same seeds, so both versions of a race have the same tracks and the same players on the same day.
- Intervals are 95% and count championships, not races, because races in one championship share players and cards.
- An interval covers the luck of seeds on that track set. It does not cover the choice of tracks (compare the two halves for that) or the assumptions above (see E15).
- Fun is not simulated. Lead changes, photo finishes, time alone and hopeless races are indicators that a playtest should check, not proof that anyone enjoys it.

## What could not be reached

Broken Robot HQ, the Workshop and the Broken Robot Studios Game Psychology knowledge base are not in any repository, document or memory available to the session that built this. The psychology measures use general, published ideas (flow, near-miss, learned helplessness, perceived fairness, loss aversion) and need checking against the studio's own knowledge base.

Godot was not available either, so the files in `export/godot/` have never been run.
