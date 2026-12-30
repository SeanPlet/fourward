# Reviewer reproduction: a missed transfer press in the tick of the rail end

Every row is one `RaceSimulation.step` of a racer written on to rail A with `Rails.put_on_rail`.

| ticks/s | m/s | key | ticks before the end | s before | s after | mode after | events of the tick | records of the tick | state equal to the twin | as the rule says |
|---|---|---|---|---|---|---|---|---|---|---|
| 60 | 12.0 | LANE_RIGHT | 3.5 | 79.300000 | 79.500000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 12.0 | LANE_RIGHT | 1.5 | 79.700000 | 79.900000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 12.0 | LANE_RIGHT | 1.0 | 79.800000 | 80.000000 | AIRBORNE | 31 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 12.0 | LANE_RIGHT | 0.5 | 79.900000 | 80.100000 | AIRBORNE | 31 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 12.0 | LANE_LEFT | 0.5 | 79.900000 | 80.100000 | AIRBORNE | 31 grind_ended 701.0 completed | none | yes | yes |
| 60 | 18.0 | LANE_RIGHT | 3.5 | 78.950000 | 79.250000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 18.0 | LANE_RIGHT | 1.5 | 79.550000 | 79.850000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 18.0 | LANE_RIGHT | 1.0 | 79.700000 | 80.000000 | AIRBORNE | 31 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 18.0 | LANE_RIGHT | 0.5 | 79.850000 | 80.150000 | AIRBORNE | 31 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 60 | 18.0 | LANE_LEFT | 0.5 | 79.850000 | 80.150000 | AIRBORNE | 31 grind_ended 701.0 completed | none | yes | yes |
| 120 | 12.0 | LANE_RIGHT | 3.5 | 79.650000 | 79.750000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 12.0 | LANE_RIGHT | 1.5 | 79.850000 | 79.950000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 12.0 | LANE_RIGHT | 1.0 | 79.900000 | 80.000000 | AIRBORNE | 61 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 12.0 | LANE_RIGHT | 0.5 | 79.950000 | 80.050000 | AIRBORNE | 61 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 12.0 | LANE_LEFT | 0.5 | 79.950000 | 80.050000 | AIRBORNE | 61 grind_ended 701.0 completed | none | yes | yes |
| 120 | 18.0 | LANE_RIGHT | 3.5 | 79.475000 | 79.625000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 18.0 | LANE_RIGHT | 1.5 | 79.775000 | 79.925000 | GRINDING | none | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 18.0 | LANE_RIGHT | 1.0 | 79.850000 | 80.000000 | AIRBORNE | 61 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 18.0 | LANE_RIGHT | 0.5 | 79.925000 | 80.075000 | AIRBORNE | 61 grind_ended 701.0 completed | `route_transition` / `outside_window` of 711 (key 4398046693128, group 711) | yes | yes |
| 120 | 18.0 | LANE_LEFT | 0.5 | 79.925000 | 80.075000 | AIRBORNE | 61 grind_ended 701.0 completed | none | yes | yes |

REPRO_SUMMARY rows=20 as_the_rule=20 not_as_the_rule=0 errors=0
