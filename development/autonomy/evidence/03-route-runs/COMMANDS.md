# 03-route-runs: commands and outputs

All commands run from the repository root through the `tools/dev` wrappers (worker contract rule 9).

## 1. Baseline before this task's code (session 2, HEAD 9b78c36)

`tools/dev/import` exit 0: the project imported with no error (first scan, editor layout ready).

`tools/dev/run_tests` exit 0, the last two lines:

```
TESTS_DURATION run_msec=57830 since_engine_start_msec=58058
TESTS_SUMMARY suites=145 tests=1045 failed=0
```

Room in the default run before this task: 60000 - 57830 = 2170 ms.

## 2. Recording the four scripts (session 3)

`tools/dev/godot --headless -s res://tests/track_generation/record_route_runs.gd` (run three times this session;
the third after narrowing the BOOST quiet spans of the technical pilot, see below). Third run: exit 0,
`ROUTE_RUN_VERDICT {"pass":true,"problems":[],...}`; every `ROUTE_RUN` line `repeat_equal:true`, `run_problems:[]`.

| Script | Rate | Finish tick | Fraction | Seconds | Clean | Routes |
|---|---:|---:|---|---:|---|---|
| route_safe | 60 | 3594 | 0.5373123040162597 | 56.909 | yes | [0] |
| route_safe | 120 | 7189 | 0.06528869971587817 | 56.909 | yes | [0] |
| route_safe_cap (18 m/s) | 60 | 2461 | 0.35994760221044697 | 38.023 | yes | [0] |
| route_safe_cap (18 m/s) | 120 | 4922 | 0.7112325844121052 | 38.023 | yes | [0] |
| route_technical | 60 | 3386 | 0.3637355731591779 | 53.439 | yes (see note) | [0,1,0,2,0] |
| route_technical | 120 | 6772 | 0.5642953457389548 | 53.438 | yes (see note) | [0,1,0,2,0] |
| route_recovery | 60 | 3424 | 0.9307993845718714 | 54.082 | no (1 hit, by design) | [0,1,0,2,0] |
| route_recovery | 120 | 6849 | 0.6886948059682962 | 54.081 | no (1 hit, by design) | [0,1,0,2,0] |

Technical minus safe: -3.4696 s (60), -3.4708 s (120). Effective forward speed at most 15.0 m/s (technical),
18.0 m/s (cap run). Technical FLOW by source: dodge 90, slide 60, transition 40, rail 40, transfer 20, landing 15,
trick 10, powerstep 0 (mini-turbo variant, reason `shared`); every rail (4801, 5801, 5802), the transfer 5851, the
transition 3871, the trick 6901 and the landing 6902 credited once. Recovery: one minor hit on proxy 100040 (route 1,
s 190.46 m), recovered on route 1 in the same stage, validated finish.

Note (checker and forks): `CleanFinishChecker` reports `racing ticks without progress: 2` for the technical run.
The two ticks are the two fork ticks (the position falls from the fork point to the start of the branch); the
route-aware way of those ticks is +0.2 m (60) / +0.1 m (120) and no tick has a way <= 0 (`stalled_ticks 0`,
`fork_reset_ticks 2`). `route_run_kit.gd` accepts that one problem only when every counted tick is such a fork tick.
To be recorded as a KI (checker in `scripts/race`, outside this task's scope).

Pilot change between the first and the third recording: in the first, the technical pilot pressed no BOOST on the
whole elevated branch; its meter stood at 100 from the route transition on and rails 4801, 5801 and transfer 5851
paid 0 (`meter_full`; technical 54.058 s). The quiet spans now cover only (longer spend + one jump) x cap + 2 m
before the technical fork and before each jump-rail entry; every branch reward is then paid (technical 53.439 s).

## 3. The comparison tool

`tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=res://development/autonomy/evidence/03-route-runs/route_comparison.jsonl`
-> `ROUTE_COMPARISON_SUMMARY {... "exit_code":0, "g1_pass":true, "experiments_failed":0, "race_rates_failed":0,
"lines":35, "msec":13254, "verdict":"pass"}`. The JSONL beside this file holds every line.

Sections (seconds at 60 ticks/s; the 120 values agree to about 2 ms), from `routes_table`:

| Run | Total | 190-454 (U06 fork to R04 merge) | 544-620 (F01 fork to merge) | FLOW granted |
|---|---:|---:|---:|---:|
| route_safe | 56.909 | 22.000 | 6.333 | 0 |
| elevated_plain (U06 branch on the ground) | 56.717 | 21.808 | 6.333 | 0 |
| risky_shortcut (F01 shortcut, no skills) | 55.909 | 22.000 | 5.335 | 0 |
| risky_shortcut_crash (minor hit, proxy 200021) | 56.026 | 22.000 | 5.452 | 0 |
| route_technical | 53.439 | 20.608 | 5.335 | 275 |
| route_recovery | 54.082 | 21.251 | 5.334 | 235 |

Four-racer race (both rates, both runs equal hashes): slot 0 technical [0,1,0,2,0], slot 1 safe [0], slot 2 risky
shortcut [0,2,0], slot 3 elevated plain [0,1,0]; all clean, validated finishes. Draft: slot 1 drafts slot 3 on
route 0 after the R04 merge (12 points from 457.5 m, the encounter cap); ticks with a rival of another route 2..8 m
ahead by mapped progress: 117, 120, 60 (60 Hz) and 233, 239, 120 (120 Hz) for slots 1, 2, 3, none paid. No ranking
or progress problem (ranking = progress-rule order in every tick; every progress gain = the movement along the
graph, also at every fork and merge).

## 4. Tests

`tools/dev/run_tests -- --filter=track_generation/test_route_runs` -> tests=4 failed=0, suite msec=1133.
`tools/dev/run_tests -- --filter=track_generation/test_route_runs --long` -> tests=6 failed=0 (the pilot presses
the committed scripts exactly; second runs equal).
`tools/dev/import` exit 0. `tools/dev/run_tests` (first whole run) exit 1: `TESTS_DURATION run_msec=59624`,
`TESTS_SUMMARY suites=146 tests=1049 failed=1`; the failure was the 100-column rule for two lines of
test_route_runs.gd (fixed afterwards, NOT yet re-run). Suite time in the whole run: 993 ms.
`time_probe.gd` (this folder): 8 races side by side 914 to 943 ms against 343 ms for the slowest alone (12 threads);
batches of 2 / 4 are slower (1299 / 1070 ms).
