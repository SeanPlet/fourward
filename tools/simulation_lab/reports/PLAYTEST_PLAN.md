# What only people can answer

The lab can show that a race is close. It cannot show that it is funny, tense or fair. This plan turns each proposal into a question for real players. It fits the schedule in design pack 06 and adds no new tooling beyond the match log that 06 already asks for.

## First: measure the players

Every win rate in the lab rests on guesses about how well people press buttons. One session replaces the guesses.

- **Who:** 12 people. Four who rarely play games, four who play some, four who play fast games a lot.
- **What:** ten minutes of practice, then eight solo runs of Metro Madness without cards.
- **Record:** the time between each press and the middle of its window, missed and wrong presses, hits, race time, and whether a Boost was used.
- **Then:** put the measured spread, reaction and lapse rates into `configs/archetypes.json`, run `python3 -m lab.regress save` beforehand and `check` afterwards, and read which conclusions moved.

**What would overturn the lab:** race times of one person that vary by more than about 2% from run to run. In the lab it is about 1%. Mixed groups would then be more open than the lab says: at 4% on top, the expert's share of titles falls from 94% to 59%.

## Then: one change at a time

Each test uses groups of four friends. Play both versions in the same evening, and let half the groups start with the new one. Do not say which is which.

| # | Question | Two versions | Ask after each match | Log | Keep the change if |
|---|---|---|---|---|---|
| 1 | Is saving for Overdrive a real choice? | Today's Overdrive, and the stronger one that keeps the combo. If it feels too strong, try the weaker Boost from `BALANCE.md`. | "When did you decide to boost, and why?" | Share of full meters spent as Overdrive | People give reasons for both, and neither share is under 20% |
| 2 | Is the last shortcut a gamble? | As built, and the longer one with heavy hazards | "Would you take it again?" | Who takes it, by place | Between 30% and 70% take it, and leaders take it less often |
| 3 | Does an agreed head start feel fair? | No handicap, and the 4% setting chosen by the group | "Did the best player deserve to win?" and "Did you feel helped?" | Wins by player, rematches | The weakest player wants a rematch, and nobody calls it cheating |
| 4 | Do attacks make it fun or annoying? | First card pool, and the pool with attacks | "Name a moment you told somebody about." and "Name a moment that annoyed you." | Hits taken, hits while last, laughter heard by the observer | More good moments than bad ones, and no one names being hit while already last |
| 5 | Is a double-points last race exciting? | Normal points, and double points once somebody can win | "When did you know who would win?" | Race in which the title was settled | The answer moves later, and the winner still says it was earned |
| 6 | Is ten points the right length? | First to 10, and first to 15 | "Again?" before anything else is said | Minutes, share of rematches | The version with more immediate rematches |

Eight groups per test is enough to hear what people say. It is not enough to prove a win rate: that takes hundreds of matches, which is what the lab is for.

## What to watch without asking

- Does anyone stop trying before the match ends? Note the race and the score.
- Who talks, and about what: the road, the cards or each other?
- Does a player who is last three times in a row change what they do?
- Does anybody look away from the screen between races?

## The lab's indicators and what they might stand for

| The lab measures | It might mean | Ask people |
|---|---|---|
| Photo finishes, lead changes, late lead changes | Tension | "How close did that feel?" |
| Share of races begun with under a 5% chance of the title | Giving up | "When did you stop believing you could win?" |
| Last three times in a row | Helplessness | "Did practice help?" |
| Hit twice or more in a race, leader hit in the last stretch | Unfairness | "Did you lose, or were you robbed?" |
| Time with nobody within 18 m | Boredom | "Was there a lonely part?" |
| Seconds gained by a habit nobody enjoys | Dull best play | "What is the best way to play?" |

These links come from general ideas in published game psychology: flow, near misses, learned helplessness, perceived fairness. The studio's own Game Psychology knowledge base could not be opened when this was written. Check this table against it first.
