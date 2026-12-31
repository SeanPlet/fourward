# Commands and outcomes: task 03-segment-templates

All commands were run from the repository root. Output lines are copied as printed.

## 1. Session 1 (2026-12-31): the tree before the task, HEAD dda06cf on dev/fourward-autonomy

Session 1 read the plan, the pack and the code and decided the design (handover
`development/autonomy/handovers/03-segment-templates.md`). It changed no file under scripts/, tests/,
resources/ or docs/.

### 1.1 The default run before the task (`run_msec` before)

Command: `tools/dev/run_tests` (exit code 0). Last lines as printed:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5659 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4229 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3473 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2276 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2271 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2154 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1734 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1373 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=9 msec=1367 suite=res://tests/capture/test_race_capture.gd
TESTS_SLOWEST rank=10 msec=1293 suite=res://tests/movement/test_hazard_field.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59474 since_engine_start_msec=59686
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

Suite times of that run inside the write scope of the task (msec), for the time work that the task needs
(the run has about 0.5 s of room under the rule of 60 s):

| Suite | msec |
|---|---:|
| tests/race/test_recorded_scripts.gd | 5659 |
| tests/race/test_race_simulation.gd | 2271 |
| tests/race/test_race_progress.gd | 2154 |
| tests/race/test_race_determinism.gd | 1734 |
| tests/race/test_course_safe_options.gd | 1107 |
| tests/race/test_route_progress.gd | 1071 |
| tests/flow/test_trick_landing.gd | 1044 |
| tests/flow/test_flow_speed.gd | 1031 |
| tests/flow/test_skilled_vs_safe.gd | 992 |
| tests/architecture/test_layer_rules.gd | 906 |
| tests/flow/test_skill_guard_repeat.gd | 898 |
| tests/flow/test_skill_guard_spam.gd | 833 |
| tests/flow/test_recovery_with_flow.gd | 801 |

### 1.2 Not run in session 1

`tools/dev/import` (no file of the project was changed); no filtered run; no long run.
