# 03-route-runs: the four-racer race (acceptance criterion 4)

Source: the two `race` lines of `route_comparison.jsonl` in this folder, written in session 4 by
`tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=res://development/autonomy/evidence/03-route-runs/route_comparison.jsonl`
(exit 0, `verdict pass`, 35 lines). Printed by the reader of this folder:
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/race_table.gd`
(exit 0, `RACE_TABLE_SUMMARY races=2`). The tables below are its output, unchanged.
Session 5 wrote the file again with the same command (exit 0, `verdict pass`, 55 lines: four more runs of
the 06 experiment, `COMMANDS.md` section 6); the reader printed the same tables, digit for digit, and the
same hash digests (`2b5fb2f2a2ff65fa` at 60, `1b6b468c13c1fa03` at 120 ticks/s).

The race (`tests/track_generation/route_race_kit.gd`): four pilots of
`tests/track_generation/route_run_pilot.gd` in one race on the Phase 03 course, recorded closed loop at
120 ticks/s and replayed at each rate, twice (`repeat_equal`: the hash digests of the two runs agree).
Slot 0 technical (elevated branch with its rails, then the shortcut), slot 1 safe (main route only),
slot 2 risky shortcut without skills, slot 3 the elevated branch on the ground. `RouteRaceKit.play` checks
in every tick: (a) a draft point or the verdict `IN_RANGE` only with a rival of the racer's own route
2 to 8 m ahead (lateral 0.8 m, level 1.8 m); (b) the ranking equals the order of the progress rules
(`ranking_of`); (c) the mapped progress of every racing racer rises by exactly the progress of its
movement along the route graph, across connectors too. Any breach would be listed under `problems`.

## Reading

- **Draft only on a shared route.** The only draft FLOW of the race is slot 1 behind slot 3 on route 0,
  after slot 3 rejoined at the R04 merge (tick 2453 at 60 ticks/s): 12 points, the cap of one encounter,
  in the stretch from 457.5 to 587.5 m; the later `IN_RANGE` stretches behind the same leader pay 0
  (the same encounter: the breaks are far shorter than the 2 s of renewal). Slots 1, 2 and 3 have 117,
  120 and 60 ticks (60 ticks/s; 233, 239 and 120 at 120) with a rival of another route 2 to 8 m ahead by
  mapped progress and no rival of their own route in range: none of those ticks paid a point or had the
  verdict `IN_RANGE` (`problems` is empty).
- **No rank jump at a merge.** No merge swapped any pair (column "Pairs swapped": `none` at all four
  merges of each rate). Rankings changed 5 times per rate, and each ranking equals the order of the
  progress rules in every tick. The two swaps at a connector are forks, and each is the gain of that
  tick's movement: at the U06 fork slot 3 passes slots 1 and 2, which ran level with it (equal mapped
  progress, ranked by slot), because a metre of the elevated branch maps to more progress than a metre
  of the main route (the branch is shorter between the same anchors); at the F01 fork slot 2 passes
  slot 1 for the same reason on the shortcut. In every route change "Progress gained" equals "Of its
  movement".

### 60 ticks per second

pass true, repeat_equal true, race_problems [], problems [], rank_ticks 3415, rank_changes 5, final_ranking [0.0, 2.0, 3.0, 1.0], skill_log_dropped 0, hash_digest 2b5fb2f2a2ff65fa

| Slot | Script | Routes | Finish tick + fraction | Seconds | Clean | Draft points | Ticks behind a rival of its route in range | Ticks with a rival of another route 2-8 m ahead by mapped progress | FLOW by source |
|---:|---|---|---|---:|---|---:|---:|---:|---|
| 0 | race_technical | [0, 1, 0, 2, 0] | 3386 + 0.36373557315918 | 53.439 | true | 0 | 0 | 0 | {"dodge":90.0,"landing":15.0,"powerstep":0.0,"rail":40.0,"slide":60.0,"transfer":20.0,"transition":40.0,"trick":10.0} |
| 1 | race_safe | [0] | 3594 + 0.53731230401626 | 56.909 | true | 12 | 1091 | 117 | {"draft":12.0} |
| 2 | race_shortcut | [0, 2, 0] | 3534 + 0.53731230410096 | 55.909 | true | 0 | 0 | 120 | {} |
| 3 | race_plain | [0, 1, 0] | 3583 + 0.01003478109567 | 56.717 | true | 0 | 0 | 60 | {} |

| Drafting slot | Route | Ticks | s from - to (m) | Leaders (slots) | Points |
|---:|---:|---|---|---|---:|
| 1 | 0 | 2453-2456 | 451.89 - 452.49 | [3] | 0 |
| 1 | 0 | 2481-3131 | 457.49 - 587.49 | [3] | 12 |
| 1 | 0 | 3145-3171 | 590.29 - 595.49 | [3] | 0 |
| 1 | 0 | 3187-3401 | 598.69 - 641.49 | [3] | 0 |
| 1 | 0 | 3415-3582 | 644.29 - 677.69 | [3] | 0 |

| Tick | Slot | Connector | Route (s m) before -> after | Progress gained | Of its movement | Stage | Ranking before | Ranking after | Pairs swapped |
|---:|---:|---|---|---:|---:|---:|---|---|---|
| 1103 | 0 | fork | 0 (189.84) -> 1 (0.04) | 0.200269 | 0.200269 | 1 | [0, 1, 2, 3] | [0, 1, 2, 3] | none |
| 1144 | 3 | fork | 0 (189.89) -> 1 (0.09) | 0.200614 | 0.200614 | 1 | [0, 1, 2, 3] | [0, 3, 1, 2] | 3 passes 1 (progress 190.093 vs 190.093, stages 1/1); 3 passes 2 (progress 190.093 vs 190.093, stages 1/1) |
| 2340 | 0 | merge | 1 (261.64) -> 0 (454.15) | 0.200708 | 0.200708 | 2 | [0, 3, 1, 2] | [0, 3, 1, 2] | none |
| 2453 | 3 | merge | 1 (261.69) -> 0 (454.20) | 0.200026 | 0.200026 | 2 | [0, 3, 1, 2] | [0, 3, 1, 2] | none |
| 2769 | 0 | fork | 0 (543.94) -> 2 (0.14) | 0.268330 | 0.268330 | 2 | [0, 3, 1, 2] | [0, 3, 1, 2] | none |
| 2914 | 2 | fork | 0 (543.89) -> 2 (0.09) | 0.246269 | 0.246269 | 2 | [0, 3, 1, 2] | [0, 3, 2, 1] | 2 passes 1 (progress 544.139 vs 544.093, stages 2/2) |
| 3089 | 0 | merge | 2 (63.94) -> 0 (620.14) | 0.200000 | 0.200000 | 3 | [0, 2, 3, 1] | [0, 2, 3, 1] | none |
| 3234 | 2 | merge | 2 (63.89) -> 0 (620.09) | 0.200000 | 0.200000 | 3 | [0, 2, 3, 1] | [0, 2, 3, 1] | none |

### 120 ticks per second

pass true, repeat_equal true, race_problems [], problems [], rank_ticks 6830, rank_changes 5, final_ranking [0.0, 2.0, 3.0, 1.0], skill_log_dropped 0, hash_digest 1b6b468c13c1fa03

| Slot | Script | Routes | Finish tick + fraction | Seconds | Clean | Draft points | Ticks behind a rival of its route in range | Ticks with a rival of another route 2-8 m ahead by mapped progress | FLOW by source |
|---:|---|---|---|---:|---|---:|---:|---:|---|
| 0 | race_technical | [0, 1, 0, 2, 0] | 6772 + 0.56429534573895 | 53.438 | true | 0 | 0 | 0 | {"dodge":90.0,"landing":15.0,"powerstep":0.0,"rail":40.0,"slide":60.0,"transfer":20.0,"transition":40.0,"trick":10.0} |
| 1 | race_safe | [0] | 7189 + 0.06528869971588 | 56.909 | true | 12 | 2182 | 233 | {"draft":12.0} |
| 2 | race_shortcut | [0, 2, 0] | 7069 + 0.06528869988186 | 55.909 | true | 0 | 0 | 239 | {} |
| 3 | race_plain | [0, 1, 0] | 7166 + 0.01073365446359 | 56.717 | true | 0 | 0 | 120 | {} |

| Drafting slot | Route | Ticks | s from - to (m) | Leaders (slots) | Points |
|---:|---:|---|---|---|---:|
| 1 | 0 | 4906-4912 | 451.79 - 452.39 | [3] | 0 |
| 1 | 0 | 4962-6263 | 457.39 - 587.49 | [3] | 12 |
| 1 | 0 | 6291-6343 | 590.29 - 595.49 | [3] | 0 |
| 1 | 0 | 6373-6803 | 598.49 - 641.49 | [3] | 0 |
| 1 | 0 | 6831-7165 | 644.29 - 677.69 | [3] | 0 |

| Tick | Slot | Connector | Route (s m) before -> after | Progress gained | Of its movement | Stage | Ranking before | Ranking after | Pairs swapped |
|---:|---:|---|---|---:|---:|---:|---|---|---|
| 2207 | 0 | fork | 0 (189.96) -> 1 (0.06) | 0.100384 | 0.100384 | 1 | [0, 1, 2, 3] | [0, 1, 2, 3] | none |
| 2289 | 3 | fork | 0 (189.99) -> 1 (0.09) | 0.100620 | 0.100620 | 1 | [0, 1, 2, 3] | [0, 3, 1, 2] | 3 passes 1 (progress 190.094 vs 190.093, stages 1/1); 3 passes 2 (progress 190.094 vs 190.093, stages 1/1) |
| 4680 | 0 | merge | 1 (261.66) -> 0 (454.06) | 0.100481 | 0.100481 | 2 | [0, 3, 1, 2] | [0, 3, 1, 2] | none |
| 4906 | 3 | merge | 1 (261.69) -> 0 (454.10) | 0.100014 | 0.100014 | 2 | [0, 3, 1, 2] | [0, 3, 1, 2] | none |
| 5538 | 0 | fork | 0 (543.95) -> 2 (0.05) | 0.126730 | 0.126730 | 2 | [0, 3, 1, 2] | [0, 3, 1, 2] | none |
| 5829 | 2 | fork | 0 (543.99) -> 2 (0.09) | 0.146736 | 0.146736 | 2 | [0, 3, 1, 2] | [0, 3, 2, 1] | 2 passes 1 (progress 544.140 vs 544.093, stages 2/2) |
| 6178 | 0 | merge | 2 (63.95) -> 0 (620.05) | 0.100000 | 0.100000 | 3 | [0, 2, 3, 1] | [0, 2, 3, 1] | none |
| 6469 | 2 | merge | 2 (63.99) -> 0 (620.09) | 0.100000 | 0.100000 | 3 | [0, 2, 3, 1] | [0, 2, 3, 1] | none |
