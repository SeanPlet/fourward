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
