# What to build, in order

The order puts first what is cheap, certain and blocks other work. None of it starts anything from `10_FUTURE_BACKLOG.md`. Items 1 to 4 fit phases that are open now; the rest waits for its phase.

"Firm" means the result rests on the ported rules. "Depends on people" means a playtest could overturn it.

| # | What | Why | Effort | Evidence |
|---|---|---|---|---|
| 1 | **Record four missing runs in Godot**: slipstream, a major crash, a fall, a moving train. Let the lab's parity check read them. | Those rules are in every result here and have never been compared | Small | Gap in `lab.parity` |
| 2 | **Change Overdrive**: +35% for 2.5 s, and it keeps the combo | Saving for it is a clear mistake today | Two numbers and one line | E20, E17. Firm |
| 3 | **Change the last shortcut of Metro Madness**: 8 m longer, heavy hazards, FLOW rewards | It is right for everybody, every time | One course file | E07. Firm |
| 4 | **Measure real players** (playtest plan, first part) | Every win rate here rests on guesses about people | One session | E15 |
| 5 | **Port the AI rival** with four personalities and the difficulty scale | Needed for solo play and to fill seats | Medium | E18, E16 |
| 6 | **Press time on every input**, two-tick buffer, 100 ms grace | Online play is unusable for good players without it | Medium, part of the network phase | E09. Firm |
| 7 | **Cards with the new numbers**: Time Thief hits one rival every 15 s, Perfect Runner +1, Rocket Slide every 6 s | Three cards are far ahead of the rest | Small, when cards are built | E02, E19. Rests on our reading of the card text |
| 8 | **Review the cards that do nothing** before drawing art for them | They add nothing on the current track | Design time | E02 |
| 9 | **Keep the draft tied to the last race**, never the league table | By the table, losing on purpose stops costing anything in a match to 20 | None, it is the design | E04 |
| 10 | **Agreed handicap in the lobby**, 0 to 5%, off by default, with a suggestion from recent race times | The only thing found that opens a mixed group | Small | E03, E21. Depends on people |
| 11 | **Friends mode**: attack cards, an opening card, double points in the last race | More happens between players, and matches stay open longer | Small, once cards exist | E21, E17. Depends on people |
| 12 | **Bots that take over at the leaver's level** | The wrong bot wins or loses the match for an absent player | Small, after 5 | E10. Firm |
| 13 | **Scout companion** as an optional helper in solo play | The only helper that is felt, and it takes nothing away from the player | Medium | E11. Depends on people |

## Not worth building

- **Rubber bands, comeback tokens, extra FLOW or faster recovery for whoever is behind.** They make races look closer and change nobody's chances.
- **A neural network for the rivals.**
- **Pacer, medic and sprinter companions.** Their effect is too small to notice.
- **A longer match.** It gives the better player more races to prove it.
