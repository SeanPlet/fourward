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
