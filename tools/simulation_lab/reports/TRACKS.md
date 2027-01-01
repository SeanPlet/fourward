# Tracks

All times come from the ported movement rules, on tracks and seeds that were not used for tuning.

## Metro Madness: the last shortcut is not a decision

The Skyline fork (F01) is described as "safe or difficult". As built, the difficult way is quicker for everyone and almost nobody ever loses by taking it.

| Version | Casual gains | Experienced gains | Expert gains | The unluckiest tenth of experienced players |
|---|---|---|---|---|
| **As built** | 0.86 s | 0.53 s | 0.35 s | still gain 0.26 s |
| All hazards heavy | 0.86 s | 0.51 s | 0.35 s | still gain 0.26 s |
| 8 m longer | 0.20 s | -0.13 s | -0.31 s | lose 0.40 s |
| **8 m longer, heavy hazards, FLOW rewards** | 0.18 s | 0.08 s | 0.11 s | lose 1.05 s |
| 10 m longer, heavy hazards, FLOW rewards | 0.02 s | -0.08 s | -0.07 s | lose 1.19 s |

Heavier hazards alone change nothing, because people rarely hit them. Extra length alone turns it into a mistake for good players, who then lose the FLOW they would have earned on the road. Together with rewards it becomes a gamble: a small gain on average, and more than a second lost when it goes wrong. That is close to the line between first and last.

**Proposal:** the third version. In the lab, late lead changes between four equals go from 25% to 45% of races once this and the new Overdrive are in (E17). If testers still take it every time, try 10 m.

The gamble is thin for experts: nine in ten still come out level or ahead. It may need a second look once real experts exist.

## What each kind of section does

Tracks made of one section only, 680 m class.

| Section | Expert faster than casual by | Lead changes a race | Photo finishes | Use it for |
|---|---|---|---|---|
| Parked trains | 7.2% | 7.5 | 26% | Separating players. Sparingly: it also breaks up the field. |
| Ramps | 6.1% | 7.3 | 35% | Skill moments |
| Mixed rows | 6.1% | 7.7 | 45% | The backbone |
| Slalom | 5.7% | 9.1 | 48% | Skill and overtaking together |
| Overhead signs | 5.5% | 6.9 | 44% | Variety |
| S-curves | 5.3% | 9.0 | 44% | Skill and overtaking together |
| Upper roads | 5.2% | 13.1 | 42% | Overtaking. The best section for it. |
| Shortcuts | 3.2% | 8.1 | 80% | Keeping the field together |
| Breather | 0.9% | 2.8 | 95% | Rest, and room for jokes and commentary |
| Gaps alone | 0.5% | 2.0 | 97% | Spectacle. They test nothing unless a perfect jump earns something. |

## What barely matters

- **How full the road is.** From 25% to 70% of lanes blocked, the skill gap stays between 4.6% and 5.0%. Density is a question of looks and stress, not balance.
- **How many blocks are heavy.** From none to all: 4.8% to 5.0%.
- **Tokens.** From none to four groups a section: no clear change. They pay too little to matter, which fits their role as decoration on the best line.
- **Space between rows** matters slightly: 12 to 15 m apart gives 5.0%, 25 m apart gives 4.3%.

The simulated players cannot tell us how a crowded road *feels*. That is for the playtest.

## Rules for Metro Madness and later tracks

1. **Every fork needs a price.** Before a fork ships, its average gain should be under 0.15 s for experienced players, and the unluckiest tenth should lose more than half a second. `lab.experiments E07` shows how to measure it.
2. **Alternate the two jobs.** A section that separates (trains, ramps, mixed rows), then one that lets people pass (upper roads, slalom, S-curves).
3. **End with a choice, not a test.** A fork in the last fifth of the track gives the player behind something to try.
4. **Give gaps a reward**, or keep them short. A clean landing bonus would do.
5. **Stay near 680 m.** Shorter tracks give more photo finishes (66% at 400 m, 42% at 1,000 m), and a championship of 400 m races takes 4.6 minutes instead of 6.7. Length does not change who wins.
6. **Always leave an empty lane in each row.** The lab's generator guarantees it, and a near-perfect simulated runner finished 1,200 races on 120 generated tracks without a fall.

## Limits

Moving trains, wall runs, breakable walls and portals are not in the generator. Generated tracks use the game's own hazard shapes and segment format but are simpler than an authored district. The Metro course is the fixed one of Phase 03, with lab-placed tokens where tokens are mentioned.
