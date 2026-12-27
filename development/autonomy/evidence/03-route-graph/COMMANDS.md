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
