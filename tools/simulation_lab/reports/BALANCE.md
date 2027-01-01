# Balance: skill, comebacks and match formats

Simulated players, not people. Movement and FLOW follow the game exactly; cards, rivals and championships follow the design pack. Every figure comes from seeds and tracks that were not used for tuning. Win rates between skill levels depend on guesses about how people play. Seconds gained by a rule are much firmer. See `docs/ASSUMPTIONS.md`.

## The short version

1. **Among equals, the game already works.** Half of all races end within a quarter of a second, the lead changes eight times a race, and four equals share the titles evenly.
2. **Among friends of mixed skill, it does not.** The best player takes 92% of the titles, and more than half of all races are begun by someone who can no longer win. In 79% of matches somebody is last three times in a row.
3. **No comeback system we tried changes who wins**, except one: a handicap the group agrees on beforehand.
4. **Saving for Overdrive is a trap.** It costs an expert about a second a race. Two numbers and one rule fix it.
5. **First to 10 is a good length.** Keep it.

## Skill

Average time on Metro Madness without cards:

| Player | Seconds | Knocks a race |
|---|---|---|
| Touches nothing | 57.8 | 6.8 |
| Beginner | 56.0 | 0.7 |
| Dodges everything, ignores FLOW | 55.7 | 0 |
| Casual | 55.3 | 0.6 |
| Experienced | 54.2 | 0.4 |
| Expert | 53.6 | 0.2 |
| Perfect play | 53.3 | 0 |

- Perfect play beats safe play by 4.4% here. The design pack hopes for 5% to 12%. With the proposed Overdrive and shortcut, and tokens on the track, it goes from 4.8% to 5.8%.
- **A small gap in seconds is a huge gap in wins.** An expert is about half a second quicker than an experienced player, and that is enough to win most races and nearly every title. One race adds up many small actions, so luck evens out.
- **Hitting things is cheap.** Somebody who never touches the controls is only 1.8 s behind a beginner. That is kind to newcomers, but a beginner may not feel that dodging matters. Ask in the first playtest.

## Comebacks

Twenty systems, each played by the same players on the same tracks.

| System | Expert wins the title (mixed group) | Photo finishes (equals) | Champion came from three points behind (equals) |
|---|---|---|---|
| No cards at all | 95% | 51% | 21% |
| **Pit draft, as designed** | 93% | 51% | 29% |
| Richer draft | 91% | 50% | 28% |
| Cards twice as strong | 92% | 49% | 31% |
| Draft by league table | 92% | 51% | 36% |
| Rubber band, 8% | 92% | 64% | 28% |
| Triple FLOW when behind | 93% | 62% | 26% |
| Attack cards for the last two | 92% | 45% | 27% |
| Double points in the last race | 92% | 50% | 39% |
| **Agreed handicap, 4%** | **44%** | not tested | not tested |

- **The pit draft is a mild, honest comeback.** It helps equals a little and does not rescue anyone. One card is worth about a tenth of a second, and making the rare cards the strong ones did not change that (see `POWER_UPS.md`).
- **Rubber bands are theatre.** They fill the screen with close finishes, and the same person still wins. Players notice that kind of help and resent it. Leave it out.
- **The handicap works because it is steady and open.** The weaker player gets a slightly faster runner for the whole match, and everyone agreed to it. On varied tracks at 4%, the beginner still wins only 1% of titles, the casual player 12% and the experienced player 43%.
- **The right size depends on the track, so measure it.** Metro Madness as it is today separates players less: there, 4% without cards already makes the expert the underdog with 11% of titles. With the new settings 4% fits again, and 5% is too much. The lobby should suggest a number from the players' own recent race times, covering most of the gap but not all of it.
- **Repeated attacks stay bounded.** One second of immunity holds the time lost down. With attack cards, 10% to 14% of player-races include two or more hits.

### Losing on purpose

| Draft | Throw one race, first to 10 | Throw one race, first to 20 |
|---|---|---|
| By place in the last race (today) | -13 points of win chance | -8 |
| By league table | -8 | about even, somewhere between -2 and +5 |

Today's design is safe. Draft order by league table is not: in a long match, throwing a race stops costing anything. In the first half of the experiment it even paid.

## Match formats

Four equal players. Minutes include 25 s of screens between races, part of which is assumed.

| Format | Races | Minutes | Same person last three times in a row | Champion came from behind |
|---|---|---|---|---|
| First to 5 | 2.4 | 2.9 | 1% | 6% |
| **First to 10** | 5.2 | 6.5 | 17% | 29% |
| First to 15 | 8.1 | 10.4 | 32% | 44% |
| First to 20 | 11.0 | 14.2 | 40% | 57% |
| Five races | 5.0 | 6.4 | 17% | 29% |

- **Keep first to 10 as the standard.** Longer matches give equals more comebacks, but give the better player of a mixed group more certainty: the expert goes from 92% at 10 points to 97% at 20.
- **First to 5 suits a quick match**, though four in ten end level on points in groups of two strong and two weaker players.
- **Double points in the last race** keeps more people in the match among equals (races begun without hope fall from 14% to 5%) and costs no extra time. The title can then turn on one race, so try it in friends mode first.
- **Two players need 3 and 1 points.** With 3 and 2, 40% of matches end level. With 3 and 1, none do.
- **Three players:** 3, 1, 0 gives more comebacks (39% against 8%) for 1.5 minutes more.

## Ways to cheat

Changing one habit, for an expert against three experts:

| Habit | Seconds a race | Verdict |
|---|---|---|
| Boosts at once | +0.32 | The best habit, which is the problem with Overdrive |
| Always Powersteps | +0.04 | Fine |
| Saves for Overdrive | -1.08 | Should be a choice |
| Ignores FLOW | -3.1 | FLOW matters |
| Takes every branch | +0.01 | Fine overall; one Metro fork is not (see `TRACKS.md`) |
| Very careful | 0.00 | Fine |

Nothing lazy or strange wins. Greed for FLOW does help casual players (+0.22 s). That is healthy: it rewards trying.

## The proposal, tested as a whole

League mode is today's rules with the new numbers. Friends mode adds attack cards, one opening card, double points in the last race and a 4% handicap. All on Metro Madness.

| | Today | Proposal |
|---|---|---|
| **Friends, mixed skill:** expert wins the title | 92% | 45% |
| One of the two weaker players wins it | 0% | 14% |
| Races begun without hope | 56% | 18% |
| Someone last three times in a row | 76% | 23% |
| Races with a late lead change | 10% | 41% |
| Hits by rivals, per player and race | 0.03 | 0.42 |
| Minutes | 5.2 | 5.5 |
| **Four equals:** lead changes a race | 7.1 | 8.8 |
| Races with a late lead change | 25% | 45% |
| Runaway wins | 0.2% | 0.6% |
| Title for a player who throws race one | 12% | 11% |

**Another way to fix Overdrive.** The loop that proposes and tests changes by itself ran 64 rounds and kept six. It went the other way: a weaker Boost (+10% for 1.9 s, from +20% for 1.5 s) and an Overdrive of +30% for 1.8 s that keeps the combo. That also makes saving a real choice, and it gives more photo finishes among equals (64% against 50%). Perfect play is then 5.0% ahead of safe play, the bottom of the pack's range, against 7.8%. We propose the stronger Overdrive because a boost of 10% may not feel like one. Let players try both.

**What gets worse:** among four different styles, photo finishes drop from 43% to 41% and runaway wins rise from 0.5% to 2.1%, because the stronger Overdrive rewards skill more.

## What this does not show

- Whether anyone laughs. Lead changes and close finishes are indicators to check, not proof of fun.
- How a handicap feels to the person who gets it.
- How steady real people are. A simulated player's time varies by about 1% from race to race. We added more on top and played the mixed group again on Metro Madness: the expert wins 94% of titles with nothing added, 75% with 2%, 59% with 4% and 56% with 6%. So the expert stays the favourite even among very unsteady players, but how strongly depends on a number only a playtest can give.
