# Rail windows of the fixture course (task 03-rail-grinding)

Written by `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=<this file>`; the run is recorded in `COMMANDS.md` of this folder. Rules: docs/FLOW_SYSTEM.md section 20 and docs/TECHNICAL_PLAN.md TD-058. The course is the fixture of `tests/race/rail_kit.gd`: rail 701 runs 0.8 m above lane 1 from 30 m to 80 m with its entry volume from 30 m to 34 m, the transfer 711 leads from it to rail 702 with a window that opens at 50 m, and the technical connector 721 forks at 110 m.

Every number of a row comes from a race (`RaceSimulation.step`) at that tick rate and base speed, with one racer; nothing is computed from the code under test except where a column says so. A racer of a sweep stands half the way of one tick from a bound of the window, so the rounding of a position decides nothing; the bounds themselves are tried 1e-9 m to each side.

## 1. Rail entry by a jump (rail 701)

- *Band ticks*: the ticks of a jump from the ground, counted from 1 at the take-off, at whose end the racer is not rising and has passed the height band of the rail (0.8 m plus and minus the tolerance of 0.3 m), by the air step of `MovementParams`.
- *Take-offs that snap*: the stretch of take-off positions from which one of those ticks ends inside the entry volume (30 m to 34 m): from 30 m less the way of the last band tick to 34 m less the way of the first.
- *Bounds*: a jump from 1e-9 m before and behind each end of that stretch, in a race: snaps inside, not outside (4 jumps).
- *Take-off ticks*: the take-offs of a racer that come one tick of travel apart, the first half a tick inside the stretch, each jumped in a race; *of* the number that the stretch holds. *One tick before* and *after*: the take-off one tick of travel before the first and behind the last.
- *Least*: the take-off ticks of the least favourable phase, the length of the stretch in ticks of travel rounded down; *0.30 s* is the trick window of 01 in ticks, which the reason of `entry_s_tolerance_m` names.
- *Holds*: the bounds and the sweep are as said, and *Least* is at least *0.30 s*.

| Ticks/s | Speed (m/s) | Band ticks | Take-offs that snap (m) | Length (m) | Bounds | Take-off ticks | Window (s) | One tick before | One tick after | Least (ticks) | 0.30 s (ticks) | Holds |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 60 | 12.0 | 28 to 33 | 23.4000 to 28.4000 | 5.0000 | 4 of 4 | 25 of 25 | 0.4167 | no snap | no snap | 25 | 18 | yes |
| 60 | 18.0 | 28 to 33 | 20.1000 to 25.6000 | 5.5000 | 4 of 4 | 18 of 18 | 0.3000 | no snap | no snap | 18 | 18 | yes |
| 120 | 12.0 | 55 to 66 | 23.4000 to 28.5000 | 5.1000 | 4 of 4 | 51 of 51 | 0.4250 | no snap | no snap | 51 | 36 | yes |
| 120 | 18.0 | 55 to 66 | 20.1000 to 25.7500 | 5.6500 | 4 of 4 | 38 of 38 | 0.3167 | no snap | no snap | 37 | 36 | yes |

## 2. Rail transfer (711, from rail 701 to rail 702)

- *Window*: where the window opens and closes on rail 701, by the data: 50 m and 50 m plus the speed cap of the rail (18 m/s) times 0.3 s. A press counts by the position at the start of its tick.
- *Press ticks*: a racer rides rail 701 from before the window and presses the lane input towards rail 702 in one tick; the ticks whose press starts the transfer (`transfer_started`), *of* the ticks that the racer starts inside the window, with the position of the first and the last press.
- *One tick before* and *after*: the press one tick before the first and one tick behind the last: no transfer, a record `outside_window`.
- *Completed and paid*: the transfers of those presses that end on rail 702 after the lane change (`grind_started` 702 `transfer`) with the records `granted` for the transfer and for rail 701.
- *Bounds*: a racer written 1e-9 m before the opening (no transfer), at it (a transfer), 1e-9 m before the closing (a transfer) and at it (none).
- *Holds*: all of that, and the press ticks are at least *0.30 s* in ticks.

| Ticks/s | Speed (m/s) | Window (m) | Press ticks | Window (s) | First / last press at (m) | One tick before | One tick after | Completed and paid | Bounds | 0.30 s (ticks) | Holds |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 60 | 12.0 | 50.0000 to 55.4000 | 27 of 27 | 0.4500 | 50.1000 / 55.3000 | outside_window | outside_window | 27 of 27 | 4 of 4 | 18 | yes |
| 60 | 18.0 | 50.0000 to 55.4000 | 18 of 18 | 0.3000 | 50.1500 / 55.2500 | outside_window | outside_window | 18 of 18 | 4 of 4 | 18 | yes |
| 120 | 12.0 | 50.0000 to 55.4000 | 54 of 54 | 0.4500 | 50.0500 / 55.3500 | outside_window | outside_window | 54 of 54 | 4 of 4 | 36 | yes |
| 120 | 18.0 | 50.0000 to 55.4000 | 36 of 36 | 0.3000 | 50.0750 / 55.3250 | outside_window | outside_window | 36 of 36 | 4 of 4 | 36 | yes |

## 3. Technical connector (721, the fork at 110 m)

- *Window*: `seconds_to_ticks(0.3)`, the take-off ticks up to and including the tick of the crossing.
- *Crossing tick*: the race tick in which the racer, running in lane 4, crosses the fork point (on route 0 before it, on route 1 after it).
- *Paid take-offs*: a jump pressed so many ticks before the crossing tick (0: in it) crosses the point in the air and is paid 20 FLOW at its landing (record `granted`); each offset is one race. *of* the window in ticks.
- *One tick earlier*: the take-off one tick before the window, and one more before that: the record of each. *After the crossing*: the jump one tick after the crossing tick.
- *Holds*: every take-off of the window is paid 20 FLOW once, the two before it are `outside_window` and the one after the crossing `not_airborne`, each without a payment.

| Ticks/s | Speed (m/s) | Window (ticks) | Window (s) | Crossing tick | Paid take-offs (ticks before the crossing) | Paid | One tick earlier | Two ticks earlier | After the crossing | Holds |
|---|---|---|---|---|---|---|---|---|---|---|
| 60 | 12.0 | 18 | 0.3000 | 52 | 17 to 0 | 18 of 18 | outside_window 0 | outside_window 0 | not_airborne 0 | yes |
| 60 | 18.0 | 18 | 0.3000 | 52 | 17 to 0 | 18 of 18 | outside_window 0 | outside_window 0 | not_airborne 0 | yes |
| 120 | 12.0 | 36 | 0.3000 | 100 | 35 to 0 | 36 of 36 | outside_window 0 | outside_window 0 | not_airborne 0 | yes |
| 120 | 18.0 | 36 | 0.3000 | 100 | 35 to 0 | 36 of 36 | outside_window 0 | outside_window 0 | not_airborne 0 | yes |

`RAIL_WINDOWS_SUMMARY rows=12 holds=12`
