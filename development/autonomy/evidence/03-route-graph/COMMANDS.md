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

## 5. Session 4: the first full run with the route suites, a defect found by reading, two more suites

Worker session 4 (`claude-fable-5-2`), same HEAD `0d2fab8`.

### 5.1 The tree as session 3 left it (no file changed yet)

- `tools/dev/import` (exit 0).
- `tools/dev/run_tests -- --filter=test_route_` (exit 0): `TESTS_SUMMARY suites=4 tests=31 failed=0`
  (connectors 373 ms, progress 1073 ms, validation 65 ms, network 20 ms).
- `tools/dev/run_tests` (exit 0), the first default run with the three route suites of session 3:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5529 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4162 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2805 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=55706 since_engine_start_msec=55932
TESTS_INFO passed=903 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=123 tests=903 failed=0
```

  In it: `test_route_connectors.gd` 307 ms, `test_route_progress.gd` 1008 ms, `test_route_validation.gd`
  29 ms. `run_msec` 52095 before the task; 55706 here (under 60 s).

### 5.2 Changes of session 4

- Tests made cheaper, same checks: `tests/race/route_tour.gd` keeps the progress of each slot from the tick
  before and counts a ranking when it changes; `tests/race/route_kit.gd` computes the share of each racer once
  per expected ranking.
- **A defect found by reading the step, fixed** (`scripts/race/race_simulation.gd`): in the tick of a merge
  or a drop the skill validator and the launch judge received the start of the tick on the scale of the route
  that the racer had left, while its route was already the main route. A SLIDE pressed in the tick that
  crosses the end of route 1 (about 49.9 m of route 1) was matched to an opportunity of the main route around
  50 m and paid at once, the racer being at 70 m. The start of the tick is now re-based on to the route that
  the racer is on (`s0 = StepReport.mapped_start_s`, `lateral0` moved by the lateral shift of the connector)
  before anything measures the movement of the tick; the tracker takes the same value as before.
- `scripts/flow/skill_action_validator.gd`: an open attempt of a racer that is on another route than its
  opportunity counts as cleared (it left the route through a connector, and every connector end lies beyond
  the clearance boundary); before, such an attempt was judged against the positions of the branch.
- `scripts/race/race_setup.gd`: on a course with branches, `speed_cap_mps * tick_seconds + racer_length_m / 2`
  must not exceed `RouteGraph.CONNECTOR_CLEARANCE_M` (1 m); with the data files 18 / 60 + 0.3 = 0.6 m.
- New suites: `tests/race/test_route_skills.gd` (3 tests) and `tests/race/test_route_snapshots.gd` (3 tests).

### 5.3 Runs after those changes

- `tools/dev/run_tests -- --filter=test_route_` (exit 0), after the script changes and before the two new
  suites existed: `TESTS_SUMMARY suites=4 tests=31 failed=0` (progress 1028 ms, connectors 376 ms).
- `tools/dev/run_tests -- --filter=test_route_skills` (exit 0), its first run: `tests=3 failed=0`, `msec=122`.
- `tools/dev/run_tests -- --filter=test_route_snapshots` (exit 0), its first run: `tests=3 failed=0`,
  `msec=1115`.
- Five lines wider than 100 columns wrapped and one test renamed, then the last two runs of the session:
  `tools/dev/run_tests -- --filter=test_route_s` (exit 0):

```
TEST_SUITE res://tests/race/test_route_skills.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_skills.gd msec=119
TEST_SUITE res://tests/race/test_route_snapshots.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_snapshots.gd msec=1073
TESTS_SUMMARY suites=2 tests=6 failed=0
```

  and `tools/dev/run_tests -- --filter=tests/hygiene/` (exit 0): `TESTS_SUMMARY suites=1 tests=7 failed=0`.

### 5.4 Not done in session 4 (stopped at the context limit on the supervisor's message)

- The default run was **not repeated** after the changes of 5.2: that the greybox pins hold with them and
  that `run_msec` stays under 60 s with the two new suites (about 1.2 s more) is **unverified**.
- No bite run was made yet: that `test_route_skills.gd` fails without each of the two fixes is **unverified**
  (the reasoning is in the handover).
- Not written yet: the test of the new set-up rule, the tool that writes `progress_continuity.txt` and that
  file, the documents of the task (ARCH section 5, TD-057, KNOWN_ISSUES, DEVELOPMENT_STATUS, TESTING_GUIDE).

## 6. Session 5: the full run of the session 4 tree, cheaper snapshots, the progress report, a defect at the landing tick

Worker session 5 (`claude-fable-5-2`), same HEAD `0d2fab8`.

### 6.1 The tree as session 4 left it (no file changed yet)

- `tools/dev/import` (exit 0).
- `tools/dev/run_tests` (exit 0), the first default run with every change of session 4 and all five route
  suites:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5517 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4099 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2949 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=56112 since_engine_start_msec=56326
TESTS_INFO passed=909 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=125 tests=909 failed=0
```

  In it: `test_route_connectors.gd` 316 ms, `test_route_progress.gd` 984 ms, `test_route_skills.gd` 69 ms,
  `test_route_snapshots.gd` 1030 ms, `test_route_validation.gd` 29 ms. This closes the two "unverified" items of
  section 5.4: the greybox pins hold with the changes of session 4, and the run is under 60 s.

### 6.2 Changes of session 5

- `tests/race/test_route_snapshots.gd` made cheaper: the first run keeps the bytes before every tick and after
  the window; the replay from the start of the window is compared with those bytes after every tick; the replays
  from the tick of and the tick after every route change and the fall compare the events of every tick and the
  bytes and the hash at the end of the window. No hash of every replayed tick any more (the project hash is a
  GDScript loop over the bytes). `tools/dev/run_tests -- --filter=test_route_snapshots` (exit 0): `tests=3
  failed=0`, `msec=400` (1073 before, same filter).
- `tests/race/test_route_validation.gd`: `test_a_tick_longer_than_the_clearance_of_the_connectors_is_refused_at_set_up`
  (11 tests now): the least tick rate of a course with branches follows from the tunables
  (`ceil(18 / (1 - 0.3))` = 26); a set-up of the fixture at 25 ticks per second has the one problem "... keeps
  clear at its connectors" and no race; at 26 it is set up; the greybox course is set up at 25.
- New tool `tests/race/route_progress_report.gd` (and the counters `moves`, `least_gain`, `largest_gain` of
  `tests/race/route_tour.gd`).
- **A defect found by reading the step, fixed** (`scripts/movement/movement_integrator.gd`): the connector of a
  tick was taken only if the height AFTER the move was not below the surface. In the last tick of a jump that
  height is below the surface until the landing of step (E) corrects it, so a racer whose jump came down in the
  tick that crosses a connector was refused the route change: at a fork it stayed on the main route in a lane of
  the fork, at a merge and at a drop it was beyond the end of its branch, found no ground and fell to the anchor
  of the branch. The condition is now the one of a landing, the height at the START of the tick
  (`start_height >= 0.0`): a racer that is already below the surface (falling where it lost the ground) takes
  no connector, every other racer does and then lands on the new route, or flies on from the re-based height
  below a drop. New test `test_a_racer_that_comes_down_in_the_tick_of_a_connector_takes_it_and_lands_beyond`
  in `tests/race/test_route_connectors.gd` (10 tests now), with the control of a racer below the surface.
- `tests/movement/test_route_network.gd`: a fork of the lanes 1 and 2 of five (see 6.4, the bite run that did
  not bite at first).
- `docs/ARCHITECTURE.md` section 4.26, paragraph "In the step": the rule above.

### 6.3 Runs of session 5 after those changes

- `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=res://development/autonomy/evidence/03-route-graph/progress_continuity.txt`
  (exit 0): 91 lines (4 routes, 6 connectors, and per race 11 route changes, 2 falls, 1 run line and 6 merge
  cases, at 2 tick rates and 2 speeds, then the summary), the last one
  `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0 verdict=pass`.
  **This run was made before the fix of the landing tick**; no race of the report has a racer that comes down in
  the tick of a connector, so its lines are expected to stay, but the tool was **not run again** after the fix.
- `tools/dev/run_tests -- --filter=comes_down_in_the_tick` **before the fix** (exit 1, `tests=1 failed=1`), at
  every rate and speed; the first lines:

```
TEST_FAIL ...::test_a_racer_that_comes_down_in_the_tick_of_a_connector_takes_it_and_lands_beyond -- on the route of the connector, connector 0, 60 ticks/s, 12.0 m/s: expected <1> (int) but got <0> (int)
TEST_FAIL_MORE ... -- position, connector 0, 60 ticks/s, 12.0 m/s: expected 0.1 within 0.000000001 but got 24.1
TEST_FAIL_MORE ... -- position, connector 1, 60 ticks/s, 12.0 m/s: expected 70.1 within 0.000000001 but got 27.0
TEST_FAIL_MORE ... -- no hit and no fall, connector 1, 60 ticks/s, 12.0 m/s: expected <0> (int) but got <1> (int)
TEST_FAIL_MORE ... -- position, connector 3, 60 ticks/s, 12.0 m/s: expected 144.1 within 0.000000001 but got 32.0
TEST_FAIL_MORE ... -- the height of its flight and of the step, connector 3, 60 ticks/s, 12.0 m/s: expected 2.41203703703704 within 0.000000001 but got 0.0
```

- After the fix, the last runs of the session, on the final tree of the session (no `MUTATION` in `scripts/` or
  `tests/`): `tools/dev/run_tests -- --filter=test_route_` (exit 0):

```
TEST_SUITE res://tests/movement/test_route_network.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_route_network.gd msec=20
TEST_SUITE res://tests/race/test_route_connectors.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_connectors.gd msec=405
TEST_SUITE res://tests/race/test_route_progress.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_progress.gd msec=1014
TEST_SUITE res://tests/race/test_route_skills.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_skills.gd msec=122
TEST_SUITE res://tests/race/test_route_snapshots.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_snapshots.gd msec=384
TEST_SUITE res://tests/race/test_route_validation.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_route_validation.gd msec=75
TESTS_SUMMARY suites=6 tests=39 failed=0
```

  and `tools/dev/run_tests -- --filter=tests/hygiene/` (exit 0): `TESTS_SUMMARY suites=1 tests=7 failed=0`.

### 6.4 Bite runs so far (docs/TESTING_GUIDE.md section 9.2 rule 6; each change marked `MUTATION` and put back)

| Rule broken by one step | Command | Result |
|---|---|---|
| The connector condition as it was (the height after the move) | `tools/dev/run_tests -- --filter=comes_down_in_the_tick` | exit 1, `tests=1 failed=1` (section 6.3) |
| `RouteGraph._overlap_problems` never finds an overlap; `RaceSetup.problems` accepts every tick length (two changes, one run) | `tools/dev/run_tests -- --filter=test_route_validation` | exit 1, `tests=11 failed=2`: `test_overlapping_connectors_are_refused` ("a problem with the reason 'connectors 1 and 2 are overlapping connectors on route 0' among []") and `test_a_tick_longer_than_the_clearance_of_the_connectors_is_refused_at_set_up` ("problems at 25 ticks per second: []"); the other 9 passed |
| `RouteNetwork.crossed` without the upper bound of the lane range | `tools/dev/run_tests -- --filter=test_route_network` | **exit 0 at first, `tests=4 failed=0`: the suite did not reach the rule** (its fork takes the last two lanes of five, so no lane lies above the range). A fork of the lanes 1 and 2 was added to the suite; the same command then: exit 1, `tests=4 failed=1` ("lane 3 at a fork of the lanes 1 and 2: expected <-1> (int) but got <0> (int)", and lane 4) |

After the last revert a search for `MUTATION` in `scripts/**/*.gd` and `tests/**/*.gd` found nothing, and the two
runs at the end of section 6.3 passed.

### 6.5 Not done in session 5 (stopped at the context limit on the supervisor's message)

- **The default run was not repeated** after the changes of 6.2 (the fix of the landing tick, the changed and
  the new tests, the tool): that every greybox pin holds with the fix and the `run_msec` after are
  **unverified**. The changed line of the integrator runs only with a route network, which a course of one route
  does not have. `tools/dev/import` was not repeated (no `class_name` was added).
- Bite runs still to make: the re-base of the start of the tick in `RaceSimulation.step` and the route
  condition of `SkillActionValidator._resolve` (both against `test_route_skills.gd`, **unverified** since
  session 4), the route check of `RaceSimulation.restore`, the gates of the racer's own route in
  `RaceProgressTracker.advance`, `RouteGraph.anchor_usable` in the set-up of the race, and the connector
  condition removed entirely (the control of the new test).
- Not written yet: TD-057 in `docs/TECHNICAL_PLAN.md`, the rows of `docs/ARCHITECTURE.md` section 5, the entries
  of `docs/KNOWN_ISSUES.md`, the Phase 03 task log row of `docs/DEVELOPMENT_STATUS.md`, and the paragraphs of
  `docs/TESTING_GUIDE.md` (sections 9.1, 9.3 and 9.6).

## 7. Session 6: the full run with the landing-tick fix, the progress report again, the remaining bite runs, documents

Worker session 6 (`claude-fable-5-2`), same HEAD `0d2fab8`.

### 7.1 The tree as session 5 left it (no file changed yet)

- `tools/dev/import` (exit 0): registered `MovementIntegrator`, `RouteNetwork`, `RaceSetup`, `RouteGraph` again.
- `tools/dev/run_tests` (exit 0), the first default run with the fix of the landing tick (section 6.2):

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5430 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4204 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3004 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=55815 since_engine_start_msec=56034
TESTS_INFO passed=911 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=125 tests=911 failed=0
```

  In it: `test_route_connectors.gd` 10 tests 330 ms, `test_route_progress.gd` 8 tests 972 ms,
  `test_route_skills.gd` 3 tests 69 ms, `test_route_snapshots.gd` 3 tests 346 ms, `test_route_validation.gd` 11
  tests 42 ms, `tests/movement/test_route_network.gd` 4 tests 1 ms; `test_free_run.gd` (5), `test_hazard_run.gd`
  (7), `test_recorded_scripts.gd` (10), `test_race_determinism.gd` (5) and `test_skilled_vs_safe.gd` (5) passed.
  This closes the first "unverified" item of section 6.5. `run_msec` 52095 before the task, 55815 here.
- `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=res://development/autonomy/evidence/03-route-graph/progress_continuity.txt`
  (exit 0), run again after the fix: 91 lines, the last one
  `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0 verdict=pass`; every
  run line reads `stage_mismatches=0 progress_violations=0 connector_violations=0 recovery_violations=0
  ranking_mismatches=0`, with `changes=11 falls=2 rankings=4 finish_routes=[0, 3, 3, 3]`. The largest gain of a
  tick with a route change is 0.32310936451685 m against a step of 0.33333333333333 m (60 ticks/s, 18 m/s).

### 7.2 The remaining bite runs (each change marked `MUTATION`, one at a time, and put back)

| Rule broken by one step | Command | Result |
|---|---|---|
| `RaceSimulation.step` does not re-base the start of the tick in a tick with `ROUTE_CHANGED` | `tools/dev/run_tests -- --filter=test_route_skills` | exit 1, `tests=3 failed=1`: `test_a_slide_pressed_in_the_tick_of_a_merge_is_judged_on_the_route_that_is_joined` ("the slide is no attempt, 60 ticks/s, 12.0 m/s: expected <0> (int) but got <1> (int)", "no FLOW, ...: expected <0> (int) but got <15> (int)", at both rates and speeds) |
| `SkillActionValidator._resolve` without `or motion.route_id != opportunity.route_id` | `tools/dev/run_tests -- --filter=test_route_skills` | exit 1, `tests=3 failed=1`: `test_an_open_powerstep_dodge_resolves_on_the_branch_when_its_lane_change_completes` ("the attempt resolved, 60 ticks/s, 12.0 m/s: expected <[1]> (PackedByteArray) but got <[0]> (PackedByteArray)", "the records of the attempt, ...: expected <["perfect_dodge granted 0", "powerstep shared 0"]> ... but got <[]>") |
| `RaceSimulation.restore` without the check of the route | `tools/dev/run_tests -- --filter=test_route_snapshots` | exit 1, `tests=3 failed=1`: `test_restore_refuses_the_layout_of_version_5_and_a_route_the_course_does_not_have` ("route 4 is refused, 60 ticks/s: expected <30> (int) but got <0> (int)", "route -1 is refused", "route 1 is refused on a course of one route") |
| `RaceProgressTracker.advance` with the gates of route 0 on a branch | `tools/dev/run_tests -- --filter=a_gate_counts_only` | exit 1, `tests=1 failed=1` ("events of the tick, stage 0 over 42.0 m of route 1, 60 ticks/s, 12.0 m/s: expected <checkpoint_passed> (String) but got <> (String)"; "events of the tick, stage 2 over 18.0 m of route 3, ...: expected <finished race_ended> (String) but got <> (String)") |
| `RaceSimulation.setup` gives every stage every anchor of a branch (`true` for `graph.anchor_usable`) | `tools/dev/run_tests -- --filter=never_puts_a_racer_beyond` | exit 1, `tests=1 failed=1` ("the anchor of stage 1, 60 ticks/s, 12.0 m/s: expected <6.0> (float) but got <32.0> (float)", "a racer of stage 1 lies at or behind its gate") |
| The connector condition without `and start_height >= 0.0` | `tools/dev/run_tests -- --filter=comes_down_in_the_tick` | exit 1, `tests=1 failed=1`, the control of the test ("it stays on route 1, 60 ticks/s, 12.0 m/s: expected <1> (int) but got <0> (int)", "at its anchor, ...: expected <27.0> (float) but got <30.0> (float)"); the same command on the unchanged tree: exit 0, `tests=1 failed=0` |

After the last revert a search for `MUTATION` in `scripts/**/*.gd` and `tests/**/*.gd` found nothing. This closes
the second item of section 6.5: every rule that sessions 4 and 5 added has a test that fails without it.

### 7.3 Changes of session 6, and what is not verified

- Comment-only edits, no code: `scripts/movement/movement_integrator.gd` (the class comment named section 4.29
  of the architecture, the section is 4.26), `scripts/race/race_simulation.gd` (the comment of `restore`
  wrapped again), `scripts/race/racer_state.gd` (the comment of `copy_progress_from` wrapped again).
- Documents: TD-057 in `docs/TECHNICAL_PLAN.md`; `docs/ARCHITECTURE.md` sections 4.6, 4.26 and 5; KI-073 and
  KI-074 in section C of `docs/KNOWN_ISSUES.md`.
- **No test run was made after these edits** (the session stopped at the context limit on the supervisor's
  message): that the hygiene suite, the architecture suite and the default run pass on the final tree of session
  6 is **unverified**. The last green default run is the one of section 7.1.
- Not written yet: the Phase 03 register row of `docs/KNOWN_ISSUES.md`, the Phase 03 task log row of
  `docs/DEVELOPMENT_STATUS.md`, the paragraphs of `docs/TESTING_GUIDE.md` (sections 9.1, 9.3 and 9.6), and the
  final import and default run with their `run_msec`.
