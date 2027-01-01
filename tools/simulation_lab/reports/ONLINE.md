# Online play

## What the lab found

**A press has to count when it was made, not when it arrives.** At 100 ms round trip, an expert whose presses count on arrival loses 8.1 s in a race of about 52 s and wins nothing. With the press time attached and two ticks of buffer, the loss is under 0.1 s, even at 200 ms with jitter and 5% loss.

| Round trip | Counts on arrival: expert loses | casual loses | Press time kept: expert loses | casual loses |
|---|---|---|---|---|
| 50 ms | 0.95 s | 0.13 s | 0.02 s | 0.02 s |
| 100 ms | 8.1 s | 3.4 s | 0.08 s | 0.04 s |
| 150 ms | 9.8 s | 4.6 s | 0.02 s | 0.05 s |
| 200 ms | 10.2 s | 5.8 s | 0.08 s | 0.06 s |

**Dodges break first.** When every press lands late by the same amount, an expert keeps this share of perfect actions:

| Late by | Perfect dodges | Perfect slides |
|---|---|---|
| 33 ms | 97% | 100% |
| 50 ms | 92% | 98% |
| 67 ms | 79% | 92% |
| 100 ms | 39% | 62% |
| 133 ms | 9% | 24% |

So 50 ms of unexplained delay is the most the game can hide. That includes the screen and the controller, not only the network.

**Who takes over an empty seat decides the match.** Against three equals, a fair share of titles is 25%.

| What happens | That seat wins the title |
|---|---|
| Nobody leaves | 24% |
| A bot of the same level takes over | 24% |
| A casual bot takes over from an experienced player | 0% |
| An expert bot takes over | 93% |
| The player freezes for 2 s in every race | 8% |
| The player freezes for 5 s in every race | 1% |

## What to build

**1. Count a press at the moment it was made.** Each press carries its tick number. The player's own game answers at once and the host replays the press on that tick. The design pack (04) already asks for this; the numbers above show it is the part that cannot be cut.

- Hold two ticks (33 ms) of input on the host before using it.
- Accept a press up to 100 ms late for dodges, slides, jumps and landings. Later than that, count it on arrival.
- Never accept "this was perfect" from a client. The host works it out from the press tick.

**2. Treat hits between players differently from the road.** The road is the same for everybody, so it can be predicted. A rival's position cannot.

| Moment | Who decides | Why |
|---|---|---|
| Dodge, slide, jump, landing, rail | Host, at the press tick | Predictable, and a wrong answer feels like the game cheating |
| Sticky Bomb, Shockwave, Time Thief, EMP | Host, with the warning shown first | The warning hides up to about 150 ms of delay |
| Ram | Host, and only after contact on the host's side | Two players see different gaps. Show a short clash effect at once and the slow-down when the host confirms. |
| Traps | Host; the trap is real for a victim once it has been visible for 0.3 s on their screen | Otherwise the trap appears under their feet |
| Slipstream | Host, smoothed over 0.25 s | It pays slowly, so nobody notices |
| Finish order | Host, by the fraction of a tick | Many races end within a quarter of a second |

**3. Fill an empty seat at once.** Keep the leaver's cards and points, choose the nearest of the difficulty settings from their last two races, and show the name as a bot. If the player returns within the match, give the seat back between races.

**4. Cover short freezes.** When no input arrives for 0.5 s, let a simple pilot steer until input returns. It should avoid hazards and do nothing else: no boost, no FLOW, no card. This protects a bad connection without rewarding one.

## Notes for Godot and Steam

- Keep one interface with two transports: ENet on one machine for tests, Steam for play. Steam's networking sockets give unreliable messages and relay, so presses go unreliable with the last eight presses repeated in every packet, and results, drafts and phase changes go reliable.
- Simulate by tick number only. The rules are already tick-based, and the lab shows they give the same result to the last digit in two languages, which is the property that prediction needs. It does not prove that two different computers agree; test that separately before relying on it.
- Floating-point state should be corrected from the host every few ticks anyway. Do not build lockstep.
- Godot can delay and drop packets in the development transport. Run the lab's four cases (50, 100, 150, 200 ms round trip, with up to 30 ms jitter and 5% loss) as automated matches between bots.
- Check the names and limits of the Steam binding against its current documentation when the work starts. Nothing here was tested with Steam.

## What the lab did not test

Real sockets, clock drift, a host leaving, many lost packets in a row, and two players disagreeing about a contact. Its network model delays, shakes and drops the presses of one player. With a press time attached, a late press then counts as if it were on time, so the low cost in the table follows partly from that assumption: it shows what good handling is worth, not what it will measure in Godot.
