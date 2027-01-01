# Power-ups

What each card of the design pack is worth when it is the only card in the race. Measured in seconds a race that the holder gains on the average rival: own time saved plus rivals' time lost. To feel the scale: an expert is about half a second quicker than an experienced player, and a quarter of a second is a photo finish.

The cards are not in the game yet. Their rules come from the text of design pack 02; where it gives a range or only words, the lab chose a number (`docs/ASSUMPTIONS.md`).

## The short version

1. **Time Thief is too strong,** and grows with skill. An expert with it wins 59% of races against three other experts; an even share is 25%.
2. **Perfect Runner and Rocket Slide are ahead of the rest.** Both reward players who are already good.
3. **Rarity does not mean strength.** Common cards average 0.06 s, rare 0.07 s, epic 0.05 s, legendary 0.10 s. The second-best card of all, Bubble Shield, is common. Players will expect rare to be better.
4. **About a third of the cards do nothing measurable** on today's track.
5. **No pair of cards breaks the game.** Of 228 pairs, none gives clearly more than its two cards apart.

## New numbers

| Card | Design pack | Proposal | Expert gains | Expert wins |
|---|---|---|---|---|
| Time Thief | Slows everyone near, every 10 s | Slows one rival, every 15 s | +0.33 s to +0.11 s | 59% to 42% |
| Perfect Runner | +3 FLOW | +1 FLOW | +0.26 s to +0.09 s | 52% to 35% |
| Rocket Slide | Every 3 s | Every 6 s | +0.17 s to +0.13 s | 43% to 40% |

The 10 s cooldown and "everyone near" for Time Thief are the lab's reading; the pack only says "nearby rivals, cooldown and immunity". Trickster stays weak even with a 30% burst, because ramps are rare.

## Every card

Against three cardless equals, except the last column, where each rival carries a Sticky Bomb. A question mark means the two halves of the experiment do not both show an effect.

| Card | Rarity | Casual | Experienced | Expert | Rivals with bombs |
|---|---|---|---|---|---|
| Time Thief | legendary | +0.22 | +0.32 | +0.33 | +0.18 |
| Bubble Shield | common | +0.23 | +0.27 | +0.10 | +0.18 |
| Perfect Runner | rare | +0.11 | +0.24 | +0.26 | +0.16 |
| Rocket Slide | rare | +0.14 | +0.22 | +0.17 | +0.17 |
| Oil Slick | rare | +0.06 | +0.21 | +0.15 | +0.14 |
| Air Dash | epic | +0.15 | +0.19 ? | +0.14 | +0.06 ? |
| Ghost Runner | epic | +0.14 | +0.19 | +0.10 | +0.13 |
| Banana Trail | rare | +0.02 ? | +0.15 ? | +0.10 | +0.12 ? |
| Daredevil | common | +0.05 | +0.14 | +0.13 | +0.09 |
| Ram | rare | +0.05 | +0.12 | +0.13 | +0.04 ? |
| Reflect | rare | +0.00 ? | +0.00 ? | +0.00 ? | +0.11 |
| Sticky Bomb | epic | +0.07 | +0.09 ? | +0.06 | +0.05 ? |
| Turbo Wings | legendary | +0.00 ? | +0.08 ? | +0.04 ? | -0.02 ? |
| Coin Fuel | common | +0.03 ? | +0.07 ? | +0.07 | +0.04 |
| Overdrive Plus | epic | +0.01 | +0.07 | +0.05 | +0.03 |
| Rubber Body | common | +0.05 | +0.06 | +0.01 | +0.03 |
| Precision | common | +0.08 | +0.04 | +0.01 ? | +0.06 |
| Counterattack | rare | +0.00 ? | +0.00 ? | +0.00 ? | +0.06 |
| Combo Insurance | rare | +0.01 | +0.05 | +0.01 ? | +0.02 ? |
| Slipstream Plus | rare | +0.02 ? | +0.05 ? | +0.01 ? | +0.03 ? |
| Second Chance | rare | +0.02 | +0.05 | +0.02 | +0.04 |
| Giant Mode | legendary | +0.03 ? | +0.04 ? | +0.02 ? | +0.02 ? |
| Long Jumper | rare | +0.00 ? | +0.03 | +0.02 | +0.03 ? |
| Underdog | rare | +0.01 | +0.03 | +0.01 | +0.02 |
| Quick Recovery | common | -0.01 ? | +0.02 | +0.01 | +0.01 |
| Flow Master | epic | +0.04 | +0.02 ? | -0.07 | -0.01 ? |
| Featherweight | common | +0.01 ? | +0.01 ? | -0.00 ? | +0.00 ? |
| Shockwave | epic | +0.02 | +0.01 ? | +0.01 | +0.01 ? |
| Adrenaline | rare | +0.00 | +0.01 | +0.00 | +0.00 ? |
| Trickster | common | +0.01 ? | +0.01 ? | +0.00 | +0.00 ? |
| Super Spring | common | +0.01 ? | -0.00 ? | +0.00 ? | +0.01 ? |
| Rail King | rare | +0.00 ? | +0.01 ? | -0.01 ? | -0.00 ? |
| Lane Blink | epic | +0.01 ? | +0.01 ? | +0.01 ? | -0.01 ? |
| Double Jump | rare | -0.00 ? | -0.01 ? | -0.00 ? | +0.00 ? |
| Unstoppable | rare | +0.00 ? | +0.00 ? | +0.00 ? | +0.00 ? |
| EMP | epic | +0.00 ? | +0.00 ? | +0.00 ? | -0.01 ? |

Not simulated, because they need rules or track content that do not exist: Wall Runner, Tiny Terror, Copycat, Portal Runner.

## Cards that do nothing today

- **Double Jump, Super Spring, Featherweight, Long Jumper, Rail King, Trickster:** Metro Madness and the generated tracks offer nothing to reach. Give them something, such as a high token line or a rail that only a double jump reaches, or hold them back. Three of them are in the first pool of fifteen, so one offer in five is a dud.
- **Unstoppable, Adrenaline:** they start after a heavy crash, and heavy crashes are rare.
- **EMP:** it switches off active cards, and few rivals carry one.
- **Shockwave:** it hits about one rival every five races. Strong landings are too rare.
- **Reflect and Counterattack** are worth having only when rivals attack. Keep them out of a pool without attacks.
- **Flow Master** makes experts slightly slower in the lab. The reason is not clear; perhaps chasing the longer combo keeps them off the quickest line. Check this with people before changing it.

## Builds

| Build | Experienced player wins against three experts |
|---|---|
| No cards | 1% |
| Control (Time Thief, Ram, Shockwave, Sticky Bomb) | 21% |
| Speed Demon | 17% |
| Flying Menace, Demolition Train, Flow Engine | 7% each |
| Absolute Menace | 4% |
| Untouchable, Rail Specialist | 2% each |

The pack wants an upgraded intermediate player to have a real chance against a bare expert. Two builds come close to an even share. Against a gap of a whole level at the bottom (casual against experienced), no build helps.

Bubble Shield is the best single card for a casual player, and the Untouchable build gives a casual player 0.39 s, more than any other build. Defence helps the people who need it. Speed cards help the people who do not.

## Ideas for new cards

Tested in the lab at small, safe strengths:

| Card | What it does | Worth |
|---|---|---|
| Pack Hunter | +5 FLOW for each overtake, at most every 3 s | +0.09 s, unclear in one half |
| Slingshot | A short burst when leaving a slipstream | +0.04 s |
| Photo Finish | +5 FLOW in the last section when a rival is within 12 m | +0.04 s |

All three pay only when other players are close, so they pull people together instead of apart. They are ideas for after the first pool works, not for now.

## Should rare cards also be strong?

For the promise, yes. For balance, it hardly matters. We sorted the first pool by strength, so that the strongest cards are the rarest, and gave the last places better odds of them. Among equals, the last player then won the next race 26% of the time, as today; with much richer odds, 28%. Without any cards it is 25%. One card is worth about a tenth of a second, which is too little to turn a championship. That keeps the draft honest: it gives the last player a new toy, not a rescue.

## Frustration, as far as numbers can show it

Time Thief hits rivals 7.2 times a race and the victim can do little about it. Ram lands 2.2 hits. Oil Slick and Banana Trail can be seen and dodged. Sticky Bomb is dodged most of the time: 2.3 bombs, 0.4 hits. So the cards most likely to annoy are the ones that strike without an answer. Give Time Thief a warning that can be dodged, as the pack asks.
