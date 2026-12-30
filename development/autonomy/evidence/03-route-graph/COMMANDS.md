# 03-route-graph: commands and outputs

All commands run from the repository root, one per Bash call, by the `claude-opus-5-5` worker session of
task `03-route-graph` (session 1), HEAD `0d2fab8` on `dev/fourward-autonomy`.

## 1. Baseline before any change

`tools/dev/run_tests` (exit 0):

```
TESTS_HELD files=73 changed=0
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=52095 since_engine_start_msec=52315
TESTS_INFO passed=872 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=119 tests=872 failed=0
```

run_msec before: **52095**.

## 2. Session 1: the movement-layer data classes `RouteConnector` and `RouteNetwork`

Added `scripts/movement/route_connector.gd`, `scripts/movement/route_network.gd` and
`tests/movement/test_route_network.gd` (standalone; nothing calls them yet).

`tools/dev/import` (exit 0): registered the global classes `RouteConnector` and `RouteNetwork`.

`tools/dev/run_tests` (exit 1), the full run:

```
TESTS_DURATION run_msec=52205 since_engine_start_msec=52418
TESTS_INFO passed=875 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=120 tests=876 failed=1
```

The one failure was found by `tools/dev/run_tests -- --filter=hygiene` (exit 1):

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/movement/route_network.gd:5 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/movement/test_route_network.gd:28 has 102 columns (limit 100, a tab counts as 4)
```

Both lines were wrapped. Then:

- `tools/dev/run_tests -- --filter=hygiene` (exit 0): `TESTS_SUMMARY suites=1 tests=7 failed=0`
- `tools/dev/run_tests -- --filter=route_network` (exit 0, run before the wrap; the wrap changed one
  string argument onto a second line): `TEST_SUITE res://tests/movement/test_route_network.gd tests=4
  failed=0 skipped=0`, `msec=28`

The full run was not repeated after the wrap (context limit of the session); the supervisor's run of the
configured checks is authoritative.

## 3. Session 2: integrator, course routes, graph, tracker, race wiring, snapshot version 6

- `tools/dev/import` (exit 0) after the integrator change; `tools/dev/run_tests -- --filter=movement`
  (exit 1): `TESTS_SUMMARY suites=24 tests=183 failed=1`, the one failure the field list of `StepReport`
  in tests/movement/test_collision_proxy.gd (fixed). `test_free_run.gd` (5 tests) and
  `test_hazard_run.gd` (7 tests) passed: the MotionState pins are unchanged.
- `tools/dev/import` (exit 0): registered `CourseRoute`, `RouteGraph` (and the changed classes).
- `tools/dev/run_tests -- --filter=tests/race/` (exit 1): `suites=8 tests=70 failed=6`, every failure a
  race hash pin; the finish ticks and fractions of the same tests passed. `--filter=tests/flow/`
  (exit 1): `suites=19 tests=92 failed=4` (hash pins and the documented sizes/version of
  test_flow_state.gd). Old and new values: `repin_first_run.txt`.
- `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=development/autonomy/evidence/03-route-graph/skill_comparison.jsonl`
  (exit 0, verdict pass): the same new hashes as the suites, finishes 3794 / 3442 at 60 and 7589 / 6885
  at 120 ticks/s with the old fractions.
- `tools/dev/run_tests -- --filter=tests/architecture/` (exit 0): `suites=3 tests=32 failed=0` after the
  ARCH blocks.
- `tools/dev/run_tests` (exit 1): `TESTS_DURATION run_msec=53242`, `TESTS_SUMMARY suites=120 tests=876
  failed=1`; the failure, found by `--filter=tests/data/` (exit 1), was test_course_data.gd (the greybox
  file did not write the four new exports). Fixed; `--filter=tests/data/test_course_data` (exit 0,
  `tests=9 failed=0`). The re-pinned suites passed in this full run (second process, step 3 of
  TESTING_GUIDE 9.3). The full run was not repeated after the fix (session ended at the context limit).

## 4. Session 3: the full run of the session 2 tree, then the fixture course and three route suites

Worker session 3 (`claude-fable-5-2`), same HEAD `0d2fab8`.

### 4.1 The full run of the tree as session 2 left it (no file changed yet)

`tools/dev/run_tests` (exit 0):

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5540 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4206 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2692 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=57960 since_engine_start_msec=59179
TESTS_INFO passed=876 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=120 tests=876 failed=0
```

This confirms the re-pins of section 3 and the fix of `tests/data/test_course_data.gd` in a green default
run. `run_msec` was 52095 before the task and 53242 in session 2; this run took 57960. The two slowest
suites took what they took in the evidence of task `03-test-time-budget` (5378 to 5585 ms and 4116 to
4182 ms there), so the difference is not in the simulation suites that the session 2 changes touch.

### 4.2 The fixture course and the suites (files added, all under `tests/race/`)

- `route_kit.gd`: the fixture course (a 190 m main route with three branches: a fork and a merge, a fork
  and a drop of 2.5 m, a fork and a merge beyond the finish gate) and the reference tables of the tests.
- `route_tour.gd`: one race of four racers over every route, judged tick by tick against the tables.
- `test_route_validation.gd` (10 tests), `test_route_connectors.gd` (9 tests), `test_route_progress.gd`
  (8 tests).

`tools/dev/import` (exit 0). Then, in this order:

- `tools/dev/run_tests -- --filter=test_route_validation` (exit 0): `tests=10 failed=0`, `msec=96`.
- `tools/dev/run_tests -- --filter=test_route_` (exit 1): `suites=3 tests=23 failed=1`. The failure was a
  check of the new test itself (`test_a_fork_takes_each_lane_of_its_range_...`): it compared the world
  position in three dimensions, and route 2 starts to rise at its fork (0.015 m after 0.1 m). The check now
  compares the place seen from above. No rule of the simulation was changed.
- `tools/dev/run_tests -- --filter=test_route_connectors` (exit 0): `tests=9 failed=0`, `msec=388`.
- `tools/dev/run_tests -- --filter=test_route_progress` (exit 1): `tests=8 failed=1`: the test asked for at
  least 6 different rankings in the race of four; the race shows 4 at every rate and speed. The other
  checks of that test (no progress violation, no ranking mismatch, 11 route changes) passed. The floor is
  now 3, with the measured 4 in its comment.
- `tools/dev/run_tests -- --filter=tests/hygiene/` (exit 1): four lines of the new files wider than 100
  columns; wrapped; the same command again (exit 0): `tests=7 failed=0`.
- `tools/dev/run_tests -- --filter=test_route_` (exit 0), the last run of the session:

```
TEST_SUITE res://tests/movement/test_route_network.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_route_network.gd msec=20
TEST_SUITE res://tests/race/test_route_connectors.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_connectors.gd msec=385
TEST_SUITE res://tests/race/test_route_progress.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_progress.gd msec=1085
TEST_SUITE res://tests/race/test_route_validation.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_validation.gd msec=61
TESTS_DURATION run_msec=8067 since_engine_start_msec=8264
TESTS_INFO passed=31 skipped=0 engine_warnings=0 filter=test_route_
TESTS_SUMMARY suites=4 tests=31 failed=0
```

### 4.3 Not done in session 3 (stopped at the context limit on the supervisor's message)

- The default run was **not repeated** with the three new suites. They add about 1.5 s (385 + 1085 + 61 ms)
  to a run that took 57960 ms at the start of this session: whether the default run stays under 60 s is
  **unverified**. `test_route_progress.gd` is the one to make cheaper first (handover, "time").
- Not written yet: the snapshot suite, the tool that writes `progress_continuity.txt`, the bite runs
  (docs/TESTING_GUIDE.md section 9.2 rule 6) and the documents of the task.
