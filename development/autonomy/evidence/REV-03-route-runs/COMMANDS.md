# REV-03-route-runs: reviewer commands and outcomes (2027-01-01)

Reviewed snapshot 9de23615ea415cf60877ae66870ee656de6c9243 (uncommitted tree on HEAD 9b78c36). All from the
repository root.

1. `tools/dev/import` -> exit 0, no error line.
2. `tools/dev/godot --headless -s res://tests/track_generation/route_comparison.gd -- --out=res://development/autonomy/evidence/REV-03-route-runs/route_comparison_review.jsonl`
   -> exit 0; `ROUTE_COMPARISON_SUMMARY {"exit_code":0,"experiments_failed":0,"g1_pass":true,"lines":55,"msec":19891,"race_rates_failed":0,"verdict":"pass"}`.
   G1: safe 3594+0.5373123040162597 (60) / 7189+0.06528869971587817 (120); technical 3386+0.3637355731591779 /
   6772+0.5642953457389548; technical minus safe -3.4695596121809515 s / -3.4708416112831415 s; cap
   2461+0.35994760221044697 / 4922+0.7112325844121052; recovery 3424+0.9307993845718714 / 6849+0.6886948059682962.
3. `git diff --no-index --word-diff=plain --unified=0 development/autonomy/evidence/03-route-runs/route_comparison.jsonl development/autonomy/evidence/REV-03-route-runs/route_comparison_review.jsonl`
   -> only line 56 (summary: arguments and msec) differs; every run, g1, experiment, table and race line identical.
4. `tools/dev/run_tests` -> exit 0: `TESTS_DURATION run_msec=59547`, `TESTS_INFO passed=1049 skipped=0
   engine_warnings=0`, `TESTS_SUMMARY suites=146 tests=1049 failed=0`, `TESTS_HELD files=88 changed=0`,
   `TESTS_LONG held_back=21 included=0`; test_route_runs tests=4 failed=0 1028 ms; hygiene/test_scripts 4934 ms.
5. `tools/dev/run_tests -- --filter=track_generation/test_route_runs --long` -> exit 0, tests=6 failed=0, suite
   4803 ms, `TESTS_LONG held_back=0 included=2`.
6. `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-runs/reviewer_probe.gd`
   -> exit 0, `PROBE_SUMMARY failures=0`: every committed script at both rates finishes with checkpoints [1,2,3],
   the repeat gives equal state hashes at EVERY tick; safe and cap: routes [0], no hit, grind, perfect event,
   FLOW, skill bit or hold, forward speed max 12.0 / 18.0; technical: routes [0,1,0,2,0], no hit, the ids
   8:3871, 7:4801, 7:5801, 7:5802, 8:5851, 5:6901, 6:6902 granted exactly once, no id twice, forward max 15.0;
   recovery: one hit (proxy 100040, route 1, stage 2), RECOVERED on route 1 stage 2 at mapped 385.15 (next gate
   580), rejoin, validated finish; technical before safe at both rates. Race (own judge): draft_by_slot
   [0,12,0,0], 0 draft ticks without a same-route leader in range, 297 / 592 cross-route in-range ticks unpaid,
   4 merges per rate with no swap, fork swaps at ticks 1144 / 2914 (60) and 2289 / 5829 (120) as RACE_TABLE.md,
   0 ticks with a ranking other than the mapped-progress order.
7. `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-runs/race_speed_probe.gd`
   -> exit 0, `RACE_SPEED_SUMMARY failures=0`; max forward 15.0 (slot 0), 12.0 (slots 1-3) at both rates.
8. `tools/dev/run_tests -- --filter=hygiene` -> exit 1: `test_every_script_loads_without_an_error -- took 5143 ms,
   over its limit of 5000 ms` (KI-080). The same filtered run exited 0 in task 03-traversal-validation
   (its COMMANDS.md sections 1.3, 4.7, 8.x).
