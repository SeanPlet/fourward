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

## 2. Session 3 (2026-12-31): the files of session 2 verified, the first data suite, the time measured

Session 2 wrote the nine scripts of `scripts/track_generation`, the authoring table, the writer tool, the data
files and the safe-option suite, and recorded no command here. Session 3 ran everything below. It ended on the
supervisor's wrap-up with the task **not finished**: two suites, the architecture changes, the documents and
the time work are missing (handover).

### 2.1 Import and the writer tool

`tools/dev/import` -> exit 0, no error line.

`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> exit 0:

```
SEGMENTS_COURSE id=metro_phase03 length_m=700.0 finish_s=680.0 checkpoints=[138.0, 365.0, 580.0] routes=3 proxies=48 connectors=4 rails=3 transfers=1 anchors=20 opportunities=33 launches=1 fingerprint=093c39b7f605f596
SEGMENTS_PLACED position=0 id=S01 routes=[0] start_s=[0.0] first_stage=0 origin=(0.0, 0.0, 0.0)
SEGMENTS_PLACED position=1 id=U05 routes=[0] start_s=[60.0] first_stage=0 origin=(0.0, 0.0, -60.0)
SEGMENTS_PLACED position=2 id=U06 routes=[0, 1] start_s=[150.0, 0.0] first_stage=1 origin=(12.3837, 0.0, -148.2607)
SEGMENTS_PLACED position=3 id=R02 routes=[0, 1] start_s=[230.0, 30.0] first_stage=1 origin=(12.3837, 0.0, -228.2607)
SEGMENTS_PLACED position=4 id=R03 routes=[0, 1] start_s=[320.0, 120.0] first_stage=1 origin=(12.3837, 0.0, -318.2607)
SEGMENTS_PLACED position=5 id=R04 routes=[0, 1] start_s=[410.0, 210.0] first_stage=2 origin=(12.3837, 0.0, -408.2607)
SEGMENTS_PLACED position=6 id=F01 routes=[0, 2] start_s=[510.0, 0.0] first_stage=2 origin=(12.3837, 0.0, -508.2607)
SEGMENTS_PLACED position=7 id=F02 routes=[0] start_s=[630.0] first_stage=3 origin=(12.3837, 0.0, -616.2607)
SEGMENTS_ALONE id=S01 course=alone_s01 finish_s=105.0 routes=1 proxies=3 fingerprint=0a4acb13c31f63d6
SEGMENTS_ALONE id=U05 course=alone_u05 finish_s=215.0 routes=1 proxies=6 fingerprint=424beb4ed70a86ea
SEGMENTS_ALONE id=U06 course=alone_u06 finish_s=205.0 routes=2 proxies=4 fingerprint=7c725a8ca6d50ac8
SEGMENTS_ALONE id=R02 course=alone_r02 finish_s=215.0 routes=2 proxies=11 fingerprint=7506dca29190c930
SEGMENTS_ALONE id=R03 course=alone_r03 finish_s=215.0 routes=2 proxies=7 fingerprint=5eea717c8877b11d
SEGMENTS_ALONE id=R04 course=alone_r04 finish_s=225.0 routes=2 proxies=1 fingerprint=6028b436e588a5ff
SEGMENTS_ALONE id=F01 course=alone_f01 finish_s=245.0 routes=2 proxies=11 fingerprint=64b465e79b8adce9
SEGMENTS_ALONE id=F02 course=alone_f02 finish_s=130.0 routes=1 proxies=5 fingerprint=6fc005d862f38bd4
SEGMENTS_SUMMARY segments=8 failures=0 registry=res://resources/maps/segments/registry.tres layout=res://resources/maps/phase03_course.tres
```

The tool writes the files again from the table and then loads them back: the course and each template alone
assemble without a problem. The main route to the finish gate is 680 m, 56.7 s at 12 m/s.

### 2.2 One whole default run, before any fix of session 3 (it FAILED, and it is over 60 s)

`tools/dev/run_tests` -> exit 1. Last lines as printed:

```
TESTS_HELD files=84 changed=0
TESTS_SLOWEST rank=1 msec=5674 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4273 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3716 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2302 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2224 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2128 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1826 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1395 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1349 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1300 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=60812 since_engine_start_msec=61034
TESTS_INFO passed=987 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=136 tests=988 failed=1
```

The one failure (`tools/dev/run_tests -- --filter=hygiene` -> exit 1): two lines of 101 columns,
`scripts/track_generation/course_assembly.gd:7` and `scripts/track_generation/track_assembler.gd:370`. Both
were wrapped. In this run the one new suite, `tests/track_generation/test_segment_safe_options.gd`, took 759 ms
(`tests=5 failed=0`).

### 2.3 The first data suite and the checks at the end of session 3

`tests/track_generation/test_segment_registry.gd` was written (nine tests; four of its lines were over 100
columns in the first hygiene run after it, exit 1, and were wrapped).

`tools/dev/run_tests -- --filter=hygiene` -> exit 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=9509 since_engine_start_msec=9713
TESTS_SUMMARY suites=1 tests=7 failed=0
```

`tools/dev/run_tests -- --filter=track_generation` -> exit 0:

```
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=284
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=965
TESTS_DURATION run_msec=8871 since_engine_start_msec=9074
TESTS_INFO passed=14 skipped=0 engine_warnings=0 filter=track_generation
TESTS_SUMMARY suites=2 tests=14 failed=0
```

**No whole default run was made after these fixes**: `failed=0` of the whole tree and its `run_msec` are not
verified at the end of session 3.

### 2.4 The time: measured, nothing cut yet

`tools/dev/run_tests -- --filter=tests/race/` -> exit 0, `suites=18 tests=148 failed=0`, `run_msec=24032`
(suites, msec: test_recorded_scripts 5712, test_race_simulation 2280, test_race_progress 2214,
test_race_determinism 1850, test_route_progress 1152, test_course_safe_options 1088).

`tools/dev/run_tests -- --filter=tests/flow/` -> exit 0, `suites=22 tests=110 failed=0`, `run_msec=17253`
(test_trick_landing 1058, test_flow_speed 1045, test_skilled_vs_safe 960, test_skill_guard_repeat 880).

`tools/dev/godot --headless -s res://tests/race/setup_cost.gd` (a new tool of this task) -> exit 0:

```
SETUP_COST_COURSE id=greybox_01 proxies=70 anchors=4 rows=32 opportunities=41 problems=0
SETUP_COST part=setup usec_median=4145 min=2921 max=6019 runs=200
SETUP_COST part=setup_problems usec_median=2196 min=1502 max=2422 runs=200
SETUP_COST part=course_problems usec_median=2187 min=1493 max=3929 runs=200
SETUP_COST part=build_proxies usec_median=929 min=718 max=2027 runs=200
SETUP_COST part=hazard_field usec_median=650 min=408 max=890 runs=200
SETUP_COST part=make_setup usec_median=42 min=41 max=100 runs=200
```

The default run stands at 60812 ms with one of the four new suites, against 59474 ms before the task: the rule
of 60 s is **not met**. The candidates for the missing 1.5 to 3 s are listed in the handover; none is started.

## 3. Session 4 (2026-12-31): the two missing suites, a timing tool; the task is NOT finished

Session 4 wrote `tests/track_generation/test_course_assembly.gd` (8 tests),
`tests/track_generation/test_phase03_course.gd` (12 tests) and the tool `tests/race/case_times.gd`, and made
`tests/track_generation/segment_kit.gd` hold the registry and the layout that it loads. It ended on the
supervisor's wrap-up. **Not done:** the architecture changes, every document, `SEGMENTS.md`, the time work, a
whole default run. No file under `scripts/`, `resources/` or `docs/` was changed in this session.

### 3.1 The state at the start

`tools/dev/import` -> exit 0, no error line.

`tools/dev/run_tests -- --filter=track_generation` -> exit 0, `TESTS_SUMMARY suites=2 tests=14 failed=0`
(test_segment_registry 291 ms, test_segment_safe_options 956 ms).

### 3.2 The first run of the assembly suite (three wrong expectations of the test, no defect of the assembler)

`tools/dev/run_tests -- --filter=test_course_assembly` -> exit 1, `tests=8 failed=3`: the constant of the
expected routes was a list of plain arrays (compared with a `PackedInt32Array`); the course holds 40
opportunity ids, not the 41 that the test expected (33 hazard opportunities, the trick and the landing of the
drop, three rails, one transfer, one route transition); and the blockers of the row that the fixture moves on
to the fork of U06 are the proxies 70 and 74 (row 6 of route 0), not 60. The three expectations were corrected.

### 3.3 The time of each test (the new tool)

`tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=res://tests/track_generation/test_course_assembly.gd`
-> exit 0, after the kit held its data and the fingerprint was computed once per assembly:

```
CASE_TIME msec=40 checks=85 failed=0 test=test_the_phase03_course_is_assembled_without_a_problem
CASE_TIME msec=115 checks=27 failed=0 test=test_a_repeat_gives_equal_bytes_and_the_pinned_fingerprint
CASE_TIME msec=5 checks=98 failed=0 test=test_ids_come_from_the_segment_position_and_the_local_id
CASE_TIME msec=14 checks=18 failed=0 test=test_a_neighbour_whose_entrance_does_not_match_the_exit_is_refused_by_name
CASE_TIME msec=0 checks=18 failed=0 test=test_neighbour_problems_names_every_reason_for_a_pair_of_templates
CASE_TIME msec=7 checks=23 failed=0 test=test_a_list_that_is_no_course_is_refused_by_name
CASE_TIME msec=5 checks=53 failed=0 test=test_the_branch_previews_hold_rule_i4_at_the_speed_cap
CASE_TIME msec=4 checks=167 failed=0 test=test_each_template_alone_is_wrapped_by_a_lead_in_and_a_finish
CASE_TIMES suite=res://tests/track_generation/test_course_assembly.gd tests=8 failed=0 msec=193
```

(Before those two changes the same command printed `msec=982`, then `msec=271`.)

The same command with `--suite=res://tests/track_generation/test_phase03_course.gd` -> exit 0, the first run
of that suite, before its run through the elevated branch was shortened to end behind the merge:

```
CASE_TIME msec=23 checks=10 failed=0 test=test_the_main_route_takes_45_to_75_seconds_at_the_base_speed
CASE_TIME msec=0 checks=23 failed=0 test=test_the_fork_of_u06_leads_through_a_technical_connector_on_to_the_elevated_branch
CASE_TIME msec=0 checks=42 failed=0 test=test_the_elevated_branch_holds_the_rail_entry_two_rails_and_one_transfer
CASE_TIME msec=0 checks=64 failed=0 test=test_the_marked_drop_of_r04_has_its_landing_surface_behind_the_merge
CASE_TIME msec=77 checks=44 failed=0 test=test_a_racer_takes_the_marked_drop_with_its_trick_and_its_perfect_landing
CASE_TIME msec=0 checks=17 failed=0 test=test_the_shortcut_of_f01_has_two_lanes_is_shorter_and_riskier_and_rejoins
CASE_TIME msec=0 checks=59 failed=0 test=test_the_curve_of_u05_is_presentation_data_of_the_assembly
CASE_TIME msec=0 checks=25 failed=0 test=test_every_active_route_has_a_gate_at_every_stage_boundary
CASE_TIME msec=1 checks=27 failed=0 test=test_every_route_has_recovery_anchors
CASE_TIME msec=37 checks=48 failed=0 test=test_the_standing_major_hazard_of_r04_is_a_major_hit_and_a_sideways_placement
CASE_TIME msec=1 checks=269 failed=0 test=test_the_skill_opportunities_have_stable_ids
CASE_TIME msec=126 checks=24 failed=0 test=test_a_racer_runs_the_elevated_branch_from_the_fork_to_the_merge
CASE_TIMES suite=res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 msec=270
```

### 3.4 The checks at the end of session 4

`tools/dev/run_tests -- --filter=hygiene` -> exit 1 twice (17 lines over 100 columns in the two new suites,
then one more), each wrapped; then exit 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=9735 since_engine_start_msec=9942
TESTS_SUMMARY suites=1 tests=7 failed=0
```

`tools/dev/run_tests -- --filter=track_generation` -> exit 0, after the last edit of the session:

```
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=411
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=285
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=63
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=764
TESTS_DURATION run_msec=9204 since_engine_start_msec=9407
TESTS_INFO passed=34 skipped=0 engine_warnings=0 filter=track_generation
TESTS_SUMMARY suites=4 tests=34 failed=0
```

### 3.5 Not run in session 4

**No whole default run** (`tools/dev/run_tests` without a filter): `failed=0` of the whole tree and its
`run_msec` are not verified. The last whole run is the one of section 2.2 (60812 ms, `failed=1`), from before
the hygiene fixes and with one of the four suites; with all four the run is expected over 60 s. No
`tools/dev/import` after the new test files (they add no class name). No architecture filter, no long run.

## 4. Session 5 (2026-12-31): the whole run with all four suites, and the time work; the task is NOT finished

Session 5 ended on the supervisor's wrap-up. **Not done:** a whole default run after the cuts below, the long
run, the architecture document (section 4.29), every other document, `SEGMENTS.md`.

### 4.1 The state at the start (the architecture changes of session 4 were on disk, unrecorded)

`tools/dev/import` -> exit 0, no error line.

`tools/dev/run_tests -- --filter=architecture` -> exit 0 (`SIMULATION_ORDER` ends with `track_generation`, the
nine scripts are known simulation scripts, the fixture tree `fixtures/track_layer` has its test):

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=9135 since_engine_start_msec=9332
TESTS_SUMMARY suites=3 tests=33 failed=0
```

### 4.2 The whole default run with all four suites, nothing cut (`failed=0`, and over 60 s)

`tools/dev/run_tests` -> exit 0. Last lines as printed:

```
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=188
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=231
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=16
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=740
TESTS_HELD files=84 changed=0
TESTS_SLOWEST rank=1 msec=5690 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4250 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3892 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2274 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2203 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=6 msec=2163 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=1754 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1434 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=9 msec=1333 suite=res://tests/capture/test_race_capture.gd
TESTS_SLOWEST rank=10 msec=1327 suite=res://tests/movement/test_hazard_run.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=61430 since_engine_start_msec=61650
TESTS_INFO passed=1018 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=139 tests=1018 failed=0
```

Against 59474 ms before the task (section 1.1): the four suites take 1175 ms, the hygiene suite 3892 ms against
3473 ms (it loads every script, and the task adds some 20 of them), the layer rules 962 against 906 ms.

### 4.3 Where the time goes (the tool of section 3.3, one suite at a time; every run exit 0, `failed=0`)

`tools/dev/godot --headless -s res://tests/race/case_times.gd -- --suite=res://tests/race/test_recorded_scripts.gd`,
before any cut (the test of the second run is a long test; the default run holds it back):

```
CASE_TIME msec=1361 checks=100 failed=0 test=test_the_ten_clean_scripts_are_clean_at_60_ticks_per_second
CASE_TIME msec=2644 checks=100 failed=0 test=test_the_ten_clean_scripts_are_clean_at_120_ticks_per_second
CASE_TIME msec=257 checks=25 failed=0 test=test_a_script_is_clean_at_18_metres_per_second_set_through_the_tunables
CASE_TIME msec=3416 checks=44 failed=0 test=test_a_second_run_of_each_clean_script_gives_the_same_hashes
CASE_TIME msec=1356 checks=110 failed=0 test=test_the_three_recovery_scripts_reach_a_validated_finish
CASE_TIME msec=93 checks=24 failed=0 test=test_the_checker_refuses_what_is_not_a_clean_finish
CASE_TIMES suite=res://tests/race/test_recorded_scripts.gd tests=11 failed=0 msec=9164
```

The same tool on `tests/race/test_course_safe_options.gd` before any cut: 558 ms and 490 ms for the two speeds,
`msec=1050` in all. On `tests/race/test_race_progress.gd`: `msec=2123` (the two ranking tests 599 and 1138 ms).
On `tests/race/test_race_simulation.gd`: 408, 338, 784, 179 and 116 ms for its five slowest tests of the
default run. On `tests/race/test_race_determinism.gd`: 436 and 855 ms for the run of each rate. On
`tests/architecture/test_layer_rules.gd`: `msec=939`. On `tests/flow/test_trick_landing.gd`: `msec=1033`,
spread over 17 tests.

### 4.4 Cut 1: the searches of the recording pilot start where a proxy can still matter

`tests/race/recording_pilot.gd`: `_next_in_lane` and `_is_free` read every proxy from the first one in every
tick. They now start at the first place whose proxy, or one before it, ends beyond the racer (a binary search
in the list of the largest end so far), and `_is_free` ends at the first proxy that starts at or beyond the
front. The same proxies are found by the same comparisons.

`tools/dev/run_tests -- --filter=safe_options` -> exit 0:

```
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=1098
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=871
TESTS_SUMMARY suites=2 tests=8 failed=0
```

The tool of 4.3 on `tests/race/test_course_safe_options.gd` after it: 493 ms and 439 ms, `msec=934` (1050
before). **Not run yet:** the long test that plays the pilot against the committed scripts
(`tools/dev/run_tests -- --long --filter=test_skilled_vs_safe`).

### 4.5 Cut 2: the races of the recorded scripts are stepped side by side

`tests/race/race_kit.gd` got `prepare`, `play_all` and `run_side_by_side` (the worker threads of the engine:
`WorkerThreadPool.add_group_task`, then `wait_for_group_task_completion`); every race is set up and judged on
the calling thread, and only its stepping loop runs on a worker thread, on its own objects.
`tests/race/test_recorded_scripts.gd` plays the ten clean scripts of a rate, and the six races of the recovery
scripts, that way. Every check and every pinned hash is the one that it was.

The tool of 4.3 on `tests/race/test_recorded_scripts.gd` after it -> exit 0:

```
CASE_TIME msec=32 checks=173 failed=0 test=test_the_folder_holds_seventeen_scripts_that_a_race_can_play
CASE_TIME msec=0 checks=13 failed=0 test=test_the_ten_clean_scripts_differ_from_each_other
CASE_TIME msec=703 checks=100 failed=0 test=test_the_ten_clean_scripts_are_clean_at_60_ticks_per_second
CASE_TIME msec=1327 checks=100 failed=0 test=test_the_ten_clean_scripts_are_clean_at_120_ticks_per_second
CASE_TIME msec=267 checks=25 failed=0 test=test_a_script_is_clean_at_18_metres_per_second_set_through_the_tunables
CASE_TIME msec=3315 checks=44 failed=0 test=test_a_second_run_of_each_clean_script_gives_the_same_hashes
CASE_TIME msec=666 checks=110 failed=0 test=test_the_three_recovery_scripts_reach_a_validated_finish
CASE_TIME msec=87 checks=24 failed=0 test=test_the_checker_refuses_what_is_not_a_clean_finish
CASE_TIME msec=0 checks=26 failed=0 test=test_a_script_player_turns_seconds_into_the_ticks_of_its_race
CASE_TIME msec=0 checks=17 failed=0 test=test_a_script_with_a_problem_names_it
CASE_TIME msec=0 checks=17 failed=0 test=test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end
CASE_TIMES suite=res://tests/race/test_recorded_scripts.gd tests=11 failed=0 msec=6402
```

The three tests that step whole races side by side: 1361 -> 703 ms, 2644 -> 1327 ms and 1356 -> 666 ms, about
2.6 s less in the default run of this suite.

`tools/dev/run_tests -- --filter=hygiene` after both cuts -> exit 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=9661 since_engine_start_msec=9863
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 4.6 Not run in session 5

**No whole default run after the cuts**: `run_msec` after them is not measured (about 58.7 s is expected from
the numbers above, and is not a result). Not run after the cuts: `tools/dev/import`, the filters `tests/race/`
and `tests/flow/` (a flow kit calls `Kit.play`), the long run.

## 5. Session 6 (2026-12-31): the checks after the cuts, the documents, the final runs

Session 6 changed no file under `scripts/` or `resources/` and no test but
`tests/architecture/test_interface_document.gd` (the nine classes in `IMPLEMENTED`). It wrote
`docs/ARCHITECTURE.md` section 4.29 and its rows, TD-060, `docs/TRACK_SEGMENT_GUIDE.md`, the entries of
`docs/KNOWN_ISSUES.md`, the row of `docs/DEVELOPMENT_STATUS.md` and `SEGMENTS.md`.

### 5.1 The checks that session 5 had left open (the tree with both cuts)

`tools/dev/import` -> exit 0, no error line.

`tools/dev/run_tests -- --filter=tests/race/` -> exit 0:

```
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=984
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=3242
TESTS_LONG held_back=4 included=0
TESTS_DURATION run_msec=21641 since_engine_start_msec=21839
TESTS_INFO passed=148 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=18 tests=148 failed=0
```

(24032 ms and `test_recorded_scripts.gd` 5712 ms in the same filter before the cuts, section 2.4.)

`tools/dev/run_tests -- --filter=tests/flow/` -> exit 0:

```
TESTS_LONG held_back=11 included=0
TESTS_DURATION run_msec=17253 since_engine_start_msec=17453
TESTS_INFO passed=110 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=22 tests=110 failed=0
```

`tools/dev/run_tests -- --long --filter=test_skilled_vs_safe` -> exit 0 (its long test plays the recording
pilot against the committed scripts: the proof that cut 1 changed no decision of the pilot):

```
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skilled_vs_safe.gd msec=10385
TESTS_LONG held_back=0 included=2
TESTS_DURATION run_msec=18478 since_engine_start_msec=18674
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 5.2 Whole default run 1 after the cuts (`run_msec` after)

`tools/dev/run_tests` -> exit 0. Last lines as printed:

```
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=160
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=225
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=16
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=767
TESTS_HELD files=84 changed=0
TESTS_SLOWEST rank=1 msec=4356 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=2 msec=3957 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=3 msec=3285 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=2333 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2224 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=6 msec=2210 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=1753 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1365 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1341 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1328 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=58911 since_engine_start_msec=59131
TESTS_INFO passed=1018 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=139 tests=1018 failed=0
```

`test_recorded_scripts.gd` 3285 ms against 5690 ms before the cuts, `test_course_safe_options.gd` 920 against
about 1090 ms. The whole run: 61430 ms before the cuts (section 4.2), 59474 ms before the task (section 1.1).

### 5.3 The architecture document and the writer tool

After section 4.29 of `docs/ARCHITECTURE.md` and the nine classes in `IMPLEMENTED`:
`tools/dev/run_tests -- --filter=architecture` -> exit 0:

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=9143 since_engine_start_msec=9344
TESTS_SUMMARY suites=3 tests=33 failed=0
```

`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> exit 0; its 18 lines are in
`SEGMENTS.md` section 1 and equal those of section 2.1 (course fingerprint `093c39b7f605f596`,
`SEGMENTS_SUMMARY segments=8 failures=0`).

`tools/dev/run_tests -- --filter=track_generation` -> exit 0, after the tool had written the files again (the
filter also takes the one test of the architecture scan whose name holds "track_generation"):

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=414
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=297
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=64
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=773
TESTS_DURATION run_msec=9239 since_engine_start_msec=9441
TESTS_INFO passed=35 skipped=0 engine_warnings=0 filter=track_generation
TESTS_SUMMARY suites=5 tests=35 failed=0
```

### 5.4 Whole default run 2 (after the architecture document, TD-060, the guide and `SEGMENTS.md`)

`tools/dev/run_tests` -> exit 0. Last lines as printed:

```
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=187
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=224
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=20
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=751
TESTS_HELD files=84 changed=0
TESTS_SLOWEST rank=1 msec=4252 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=2 msec=3913 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=3 msec=3236 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=2364 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2198 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2141 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1777 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1435 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=9 msec=1363 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1296 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=58614 since_engine_start_msec=58830
TESTS_INFO passed=1018 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=139 tests=1018 failed=0
```

### 5.5 The long tests of the race suites (the helpers of `tests/race/race_kit.gd` changed)

`tools/dev/run_tests -- --long --filter=tests/race/` -> exit 0:

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=6584
TESTS_LONG held_back=0 included=4
TESTS_DURATION run_msec=28767 since_engine_start_msec=28971
TESTS_INFO passed=152 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=18 tests=152 failed=0
```

**Not run by this task:** the long run of the whole tree (`tools/dev/run_tests -- --long`).

### 5.6 `run_msec` of the default run, before and after

| Tree | `run_msec` | Suites, tests | Result |
|---|---:|---|---|
| Before the task, HEAD dda06cf (section 1.1) | 59474 | 135, 983 | failed=0 |
| With the first new suite (section 2.2) | 60812 | 136, 988 | failed=1 (two lines over 100 columns, since wrapped) |
| With the four suites and the architecture changes, nothing saved (section 4.2) | 61430 | 139, 1018 | failed=0, over 60 s |
| After the two savings, run 1 (section 5.2) | 58911 | 139, 1018 | failed=0 |
| After the two savings, run 2, with the documents (section 5.4) | 58614 | 139, 1018 | failed=0 |
| After the last document edit, run 3 (section 5.7, session 7) | 59047 | 139, 1018 | failed=0 |

### 5.7 The final commands (session 6 ended on the supervisor's wrap-up before they were all run)

After the last edit of `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md`:

`tools/dev/import` -> exit 0, no error line.

**Not run after the last document edits, in session 6:** `tools/dev/run_tests -- --filter=hygiene` and the whole
`tools/dev/run_tests`. The last whole run of the session is the one of section 5.4 (58614 ms, `failed=0`); the
files changed after it are `docs/KNOWN_ISSUES.md`, `docs/DEVELOPMENT_STATUS.md`, this file, `SEGMENTS.md` and the
handover, none of them a script, a test or a data file. The next session runs the two commands and writes their
results below this line.

**Session 7 (2026-12-31), on the tree as session 6 left it (no file changed before these three commands):**

`tools/dev/import` -> exit 0, no error line (the two progress blocks `first_scan_filesystem` and
`loading_editor_layout`, both `[ DONE ]`).

`tools/dev/run_tests -- --filter=hygiene` -> exit 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4483
TESTS_SLOWEST rank=1 msec=4483 suite=res://tests/hygiene/test_scripts.gd
TESTS_DURATION run_msec=9739 since_engine_start_msec=9940
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

`tools/dev/run_tests` (whole default run 3 after the savings) -> exit 0. Last lines as printed:

```
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=180
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=225
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=20
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=718
TESTS_HELD files=84 changed=0
TESTS_SLOWEST rank=1 msec=4342 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=2 msec=3899 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=3 msec=3325 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=2314 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2192 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2132 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1805 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1435 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1405 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1357 suite=res://tests/movement/test_hazard_field.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59047 since_engine_start_msec=59264
TESTS_INFO passed=1018 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=139 tests=1018 failed=0
```

The three whole runs after the savings: 58911, 58614 and 59047 ms, each `suites=139 tests=1018 failed=0`. The
room under the rule of 60 s is about 1.0 to 1.4 s on this machine; runs of one tree differ by about 0.5 s.

After that run session 7 changed documents only: one sentence each in the KI-066 row of `docs/KNOWN_ISSUES.md` and
in the row of this task in `docs/DEVELOPMENT_STATUS.md` (the third run time), this file and the handover. No
suite reads those documents (a search of `tests/` for the two file names finds two comments only), so no command
was run again after them.

**The probe of section 2.4 is handed back for deletion.** `tests/race/setup_cost.gd` (and its `.uid`) measured the
set-up once (section 2.4); no saving of this task changed the set-up, no suite uses the file, and
`tests/race/setup_cost_probe.gd` of task `02-skill-gate-suites` is the kept probe of the set-up cost and its
parts (it splits the set-up in another way; the numbers of section 2.4 come from the file handed back, as it
stood on that day). The task lists both files in
`delete_files` of its result; a worker cannot delete a file itself. `tests/race/case_times.gd` (sections 3.3 and
4.3) stays: it is the per-test timing tool.
