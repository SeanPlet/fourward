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

## 5. Session 4 (2027-01-01)

- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` (tree as left by session 3) -> exit 1, `TESTS_DURATION run_msec=59249`,
  `TESTS_SUMMARY suites=146 tests=1049 failed=1`. `tools/dev/run_tests -- --filter=hygiene` named the failure:
  `test_route_runs.gd:8 has 101 columns` (the session-3 rewrap had left one long line), and in that cold filtered
  run `test_every_script_loads_without_an_error -- took 5174 ms, over its limit of 5000 ms`.
- Fix: test_route_runs.gd header line 8 rewrapped (comment only). A regex scan of tests/track_generation/*.gd for
  lines over 100 columns (a tab counts 4) found none.
- `tools/dev/run_tests -- --filter=hygiene` again -> exit 1: the column rule passes; the load test `took 5140 ms,
  over its limit of 5000 ms` (suite 5403 ms). In a filtered run the runner still loads every suite file in order, so
  the load test compiles what the suites after `hygiene/` need, this task's six scripts included. In the whole run
  it passes (below). tests/hygiene is outside this task's scope: recorded as a known issue (to write).
- Probes (this folder, evidence only):
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/load_probe.gd` -> `LOAD_PROBE
  scripts=414 others=408 missing=0 others_msec=10509 route_runs_msec=262` (route_run_kit with the pilot 121 ms,
  route_race_kit 57, route_comparison 36, record_route_runs 20, test_route_runs 29).
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/pool_probe.gd` -> the eight races
  in one group: low priority (as `Kit.run_side_by_side`) 916 / 925 ms; high priority with 4, 6, 8 tasks 949 / 944,
  1034 / 1019, 1071 / 1057 ms; every finish and hash equal (`same_finishes=true`). Kept: the default group.
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/step_probe.gd` -> one race at
  120 ticks/s: route_safe bare 213 ms, with the checker 274, the kit 324; route_safe_cap 150 / 171 / 221;
  route_technical 217 / 281 / 330; route_recovery 215 / 282 / 338 (the step is most of the cost).
  `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/time_probe.gd` -> side by side
  961 ms; alone 181, 340, 109, 214, 162, 327, 172, 329 ms (safe, cap, technical, recovery at 60 / 120).
- Comparison tool again on this tree:
  `tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=res://development/autonomy/evidence/03-route-runs/route_comparison.jsonl`
  -> exit 0, `ROUTE_COMPARISON_SUMMARY {"exit_code":0,"experiments_failed":0,"g1_pass":true,"lines":35,
  "msec":13203,"race_rates_failed":0,"verdict":"pass"}`; every finish tick, fraction and time equal to sections 2
  and 3 (technical minus safe -3.4695596121809515 s at 60, -3.4708416112831415 s at 120).
- Four-racer table: `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/race_table.gd`
  -> exit 0, `RACE_TABLE_SUMMARY races=2`; its output is `RACE_TABLE.md` of this folder.
- `tools/dev/run_tests` on the final code -> exit 0: `TESTS_DURATION run_msec=59811 since_engine_start_msec=60033`,
  `TESTS_INFO passed=1049 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=146 tests=1049 failed=0`,
  `TESTS_HELD files=88 changed=0`, `TESTS_LONG held_back=21 included=0`. Suite times: test_route_runs 1003 ms,
  hygiene/test_scripts 4979 ms (4705 to 4771 ms in the last runs before this task). run_msec: 57830 before this
  task (section 1); 59624 (session 3), 59249 and 59811 (session 4) with its suite: 0.19 to 0.75 s under 60 s.

## 6. Session 5 (2027-01-01): the skilled and plain controls of the 06 experiment

Change (tool only, not in the default run): `route_run_pilot.gd` gains the kinds SKILLED_MAIN, SKILLED_SHORTCUT,
SKILLED_ELEVATED and PLAIN_SHORTCUT (appended); `route_comparison.gd` plays them as the experiment runs
`main_skilled`, `shortcut_skilled`, `elevated_skilled` and `elevated_shortcut_plain`, so that both pilots run all
four combinations of the two forks. The kinds of the committed scripts behave as before (below).

- `tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=res://development/autonomy/evidence/03-route-runs/trial/route_comparison_try1.jsonl`
  (SKILLED_MAIN only) -> exit 0, verdict pass, 40 lines, msec 15399; `main_skilled` 53.081 s at 60 ticks/s,
  0.36 s ahead of the technical run.
- The same with `--out=.../trial/route_comparison_try2.jsonl` (the three skilled kinds) -> exit 0, verdict pass,
  50 lines, msec 19278.
- `tools/dev/run_tests -- --filter=track_generation/test_route_runs --long` -> exit 0, `tests=6 failed=0`, suite
  4910 ms, `run_msec=13607`: the pilot still presses the four committed scripts exactly (before PLAIN_SHORTCUT,
  which only adds a case to the fork choice).
- Final: `tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=res://development/autonomy/evidence/03-route-runs/route_comparison.jsonl`
  -> exit 0, `ROUTE_COMPARISON_SUMMARY {"exit_code":0,"experiments_failed":0,"g1_pass":true,"lines":55,
  "msec":20295,"race_rates_failed":0,"verdict":"pass"}`; every G1 number equal to sections 2 and 5; the race
  digests `2b5fb2f2a2ff65fa` (60) and `1b6b468c13c1fa03` (120) unchanged.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-runs/race_table.gd` -> exit 0,
  `RACE_TABLE_SUMMARY races=2`, the tables of `RACE_TABLE.md` digit for digit.
- Results (60 ticks/s; `routes_table`): main_skilled 53.081, shortcut_skilled 52.920, elevated_skilled 53.630,
  elevated_shortcut_plain 55.717 s; written into `docs/BALANCE_NOTES.md` section 6.
- A `grep` through Bash was denied by the permission rules (no approval surface); the Grep tool was used instead.
- Not yet run in this session: `tools/dev/import` and the whole `tools/dev/run_tests`.
