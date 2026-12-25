# 02-skill-gate-suites: commands and outputs

All commands from the repository root. Session 1 (2026-12-25), repository HEAD a42fd72.

## 1. Before the first change

`tools/dev/import`: exit 0; output is the editor start-up progress only (no `SCRIPT ERROR:` and no
`Parse Error:` line).

`tools/dev/run_tests` (exit 0), last lines:

```
TESTS_SLOWEST rank=1 msec=6453 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5237 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3738 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3308 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2723 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2443 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2265 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2199 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1980 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1489 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58050 since_engine_start_msec=58242
TESTS_INFO passed=809 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=101 tests=809 failed=0
```

**`run_msec` before: 58050.** Only about 2 s of the 60 s are left, so the new suites need room made
by moving checks that they take over into the long run (TESTING_GUIDE rule 5), never out of
existence.

## 2. Timing of candidate checks (session 1)

| Command | Suite time |
|---|---|
| `tools/dev/run_tests -- --filter=test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing` | `TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=478` (1 test, exit 0) |
| `tools/dev/run_tests -- --filter=test_an_empty_weave_with_e_held_gives_no_charge_no_flow_and_no_distance` | `TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=281` (1 test, exit 0) |

## 3. E1 suite (session 1)

`tools/dev/run_tests -- --filter=test_skill_guard_weave` (exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=839
TESTS_SUMMARY suites=1 tests=3 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene`: first run exit 1 (four lines of
`tests/flow/guard_kit.gd` over 100 columns: 2, 8, 90, 136); after rewrapping them exit 0,
`TESTS_SUMMARY suites=1 tests=7 failed=0`.

## 4. Session 2 baseline (2026-12-25, tree of session 1)

`tools/dev/import`: exit 0, editor start-up progress only (no `SCRIPT ERROR:`, no `Parse Error:`).

`tools/dev/run_tests` (exit 0), last lines:

```
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=709
TESTS_SLOWEST rank=1 msec=6434 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5184 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3726 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3424 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2733 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2477 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2278 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2237 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1924 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1567 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58940 since_engine_start_msec=59128
TESTS_INFO passed=812 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=102 tests=812 failed=0
```

`tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-skill-gate-suites/step_cost_before.log --runs=3`
(exit 0; the tool wrote `step_cost_before.log`):

```
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=25.06 min=23.45 max=25.81 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=88.39 min=86.29 max=88.77 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=81.59 min=74.68 max=81.94 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=25.13 min=24.99 max=26.16 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=88.53 min=85.99 max=89.44 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=76.11 min=75.24 max=78.80 tick_interval_usec=8333
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

The default run has about 1 s left of the 60 s with the E1 suite in it.

## 5. E2 suite and the placed races of the guard kit (session 2)

New `tests/flow/test_skill_guard_spam.gd` (E2: spam on flat track, 2 s per run in the default run;
spam across the marked launch). First run `tools/dev/run_tests -- --filter=test_skill_guard_spam`:
exit 1. Every verdict of plan section 4.1 passed; the failures were the press-count floor of the
suite itself (`e2_jump_seeded pressed in 7 ticks`, floor `ticks / 10` = 12 too high for seeded
gaps of up to three lane changes), and the suite took `msec=2789` because every run set up a new
race. Fix: the floor is `ticks / (3 * lane_change + 1)`, and `tests/flow/guard_kit.gd` keeps one
placed race per course, rate and speed (`PlacedRace`, `clear_race_of`, `launch_race_of`) that a
restore puts back before each run (the dropped count of the skill log is taken before the run).

`tools/dev/run_tests -- --filter=test_skill_guard` (exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_spam.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=1022
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=529
TESTS_SUMMARY suites=2 tests=5 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene` (exit 0): `TESTS_SUMMARY suites=1 tests=7 failed=0`.

## 6. Full default run after E2 and one test moved to the long run (end of session 2)

`tests/flow/test_perfect_rules.gd` got `LONG_TESTS` =
`test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing` (its comment names E1 and
E2 as the default-run proof). `tools/dev/run_tests` (exit 0; a filtered run of the E1 suite
overlapped its last seconds), last lines:

```
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=351
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=1001
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=538
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=59569 since_engine_start_msec=59758
TESTS_INFO passed=813 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=103 tests=813 failed=0
```

Under 60 s with only about 0.4 s to spare: the next suites need the savings of the handover first.

## 7. Session 3 baseline (2026-12-25, tree of session 2)

`tools/dev/import`: exit 0, editor start-up progress only (no `SCRIPT ERROR:`, no `Parse Error:`).

`tools/dev/run_tests` (exit 0), last lines:

```
TESTS_SLOWEST rank=1 msec=6442 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5064 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3708 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3372 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2661 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2469 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2269 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2202 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1992 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1588 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=59318 since_engine_start_msec=59505
TESTS_INFO passed=813 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=103 tests=813 failed=0
```

Suite times of the FLOW suites in that run: `test_flow_boost.gd` 216, `test_flow_caps_ledger.gd`
136, `test_flow_combo.gd` 144, `test_flow_crash.gd` 787, `test_flow_speed.gd` 1435,
`test_flow_state.gd` 256, `test_perfect_rules.gd` 368, `test_perfect_windows.gd` 787,
`test_powerstep_chain.gd` 577, `test_powerstep_rules.gd` 462, `test_skill_guard_spam.gd` 996,
`test_skill_guard_weave.gd` 538, `test_skill_opportunities.gd` 72, `test_trick_landing.gd` 1391
(msec).

## 8. E5 kit, first load (session 3)

New `tests/flow/guard_boost_kit.gd` (E5 pairs); `tests/flow/guard_kit.gd` got `Run.facts` and a
`flow_only` variant of `clear_race_of`. First `tools/dev/run_tests -- --filter=tests/hygiene`:
exit 1, `SCRIPT ERROR: Parse Error: Cannot get property from enum value.` at
`tests/flow/guard_boost_kit.gd:157` and following lines: the inner class was named `Side`, which
is a global enum of the engine. After renaming it to `PairSide`: exit 0,
`TESTS_SUMMARY suites=1 tests=7 failed=0`. The E5 suite itself is not written or run yet.
