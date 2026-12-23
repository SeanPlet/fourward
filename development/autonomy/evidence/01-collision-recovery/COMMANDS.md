# Commands of task 01-collision-recovery

Every command of the task with its real output. Nothing here is copied from memory or estimated.

## Session 1 (2026-12-23, repository HEAD `bbde801`)

**No command was run in this session.** The session read the specification, the plan and the existing code
with the file tools, wrote the design into the handover
(`development/autonomy/handovers/01-collision-recovery.md`), and edited two files:

- `scripts/movement/movement_config.gd`: five new tunables (`minor_recovery_seconds` 0.35,
  `major_recovery_seconds` 1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75,
  `minor_hit_speed_factor` 0.5) with their checks in `problems()`.
- `resources/movement/movement_config.tres`: the same five values.

Then the supervisor's context message ended the session. **Not verified in session 1:** that the edited
script compiles, and the state of the test run.

## Session 2 (2026-12-23, repository HEAD `bbde801`)

### 2.1 Start of the session: the state that session 1 left

`git status --short`:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M resources/movement/movement_config.tres
 M scripts/movement/movement_config.gd
?? development/autonomy/evidence/01-collision-recovery/
?? development/autonomy/handovers/01-collision-recovery.md
```

`tools/dev/import` (exit 0; the colour codes of the progress lines are left out):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

`tools/dev/run_tests` (**exit 1**, as the handover of session 1 expected: the three suites whose tables do
not know the five new tunables yet, and nothing else):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_FAIL res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var minor_recovery_seconds: float = 0.35
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var major_recovery_seconds: float = 1.2
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var fall_recovery_seconds: float = 1.5
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var recovery_protection_seconds: float = 0.75
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var minor_hit_speed_factor: float = 0.5
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=1 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_FAIL res://tests/data/test_movement_defaults.gd::test_every_exported_value_has_a_row_in_its_group -- exported properties and rows that do not match: expected <[]> (PackedStringArray) but got <["the exported property minor_recovery_seconds has no row", "the exported property major_recovery_seconds has no row", "the exported property fall_recovery_seco...> (PackedStringArray)
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=1 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=12 failed=0 skipped=0
TEST_FAIL res://tests/movement/test_movement_config.gd::test_the_table_of_rejected_values_names_every_tunable -- tunables without a rejected value: expected <[]> (PackedStringArray) but got <["minor_recovery_seconds", "major_recovery_seconds", "fall_recovery_seconds", "recovery_protection_seconds", "minor_hit_speed_factor"]> (PackedStringArray)
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=6439 since_engine_start_msec=6626
TESTS_INFO passed=332 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=37 tests=335 failed=3
```

The free-run pins of `tests/movement/test_free_run.gd` pass at this point (the edit of session 1 changed no
rule of the movement): 60 final `561dfafe82fa13c7` trace `30befea423589cf7`; 120 final `10d5c091e793cfee`
trace `08678627d3b3a8c5`.

### 2.2 After the scripts of the collision were written

`tools/dev/godot_docs` (exit 0) was run once to look up `PackedFloat64Array.bsearch(value: float,
before: bool = true) -> int` in `.godot/engine_docs/doc/classes/PackedFloat64Array.xml`.

`tools/dev/import` (exit 0) registered the new global classes; its lines for them:

```
[   0% ] update_scripts_classes | Started Registering global classes... (9 steps)
[   0% ] update_scripts_classes | CollisionProxy
[  10% ] update_scripts_classes | HazardField
[  20% ] update_scripts_classes | MotionState
[  30% ] update_scripts_classes | MovementIntegrator
[  40% ] update_scripts_classes | MovementParams
[  50% ] update_scripts_classes | ProxySchedule
[  60% ] update_scripts_classes | RecoveryAnchor
[  70% ] update_scripts_classes | StepReport
[ DONE ] update_scripts_classes
```

`tools/dev/run_tests` (**exit 1**; the tool display cut the middle of the output, the lines below are
verbatim). Every script loads (`tests/hygiene/test_scripts.gd` 7 of 7), and the suites of the free movement
(`test_jump`, `test_lane_change`, `test_slide`, `test_speed`, `test_press_semantics`, `test_ground_profile`)
pass unchanged. The failures are the tables and documents that had not followed yet, and the free-run pins,
which changed because the state has 41 more bytes:

```
TEST_FAIL res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <561dfafe82fa13c7> (String) but got <477bd7901aae55e3> (String)
TEST_FAIL_MORE res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned trace hash, at 60 ticks per second: expected <30befea423589cf7> (String) but got <530a9920231b10be> (String)
TEST_FAIL res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <10d5c091e793cfee> (String) but got <1d1b7fcefaba5b31> (String)
TEST_FAIL_MORE res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned trace hash, at 120 ticks per second: expected <08678627d3b3a8c5> (String) but got <415ae01b6d9b0f4d> (String)
TESTS_DURATION run_msec=7197 since_engine_start_msec=7383
TESTS_INFO passed=328 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=37 tests=335 failed=7
```

**Re-pinning of the free run** (docs/TESTING_GUIDE.md section 9.3): the byte layout of `MotionState` changed
on purpose (six fields appended, 122 to 163 bytes).

| Rate | Old final | Old trace | New final | New trace |
|---|---|---|---|---|
| 60 | `561dfafe82fa13c7` | `30befea423589cf7` | `477bd7901aae55e3` | `530a9920231b10be` |
| 120 | `10d5c091e793cfee` | `08678627d3b3a8c5` | `1d1b7fcefaba5b31` | `415ae01b6d9b0f4d` |

The suite now also hashes the first 122 bytes of every state (`PINNED_FREE_MOVEMENT`) and compares them
with the **old** values. That check passes in the runs below, so the free movement itself is unchanged.

### 2.3 After the repaired suites, the data files and the first two new suites

`tools/dev/import` exit 0. `tools/dev/run_tests` **exit 1** (verbatim lines; the middle of the output was
cut by the tool display):

```
TEST_FAIL res://tests/data/test_movement_defaults.gd::test_every_cited_fragment_stands_in_its_source -- citations that were not found: expected <[]> (PackedStringArray) but got <["minor_hit_speed_factor: \'| `minor_hit_speed_factor` | 0.5 |\' does not stand in res://docs/TECHNICAL_PLAN.md"]> (PackedStringArray)
TEST_FAIL res://tests/movement/test_collision_proxy.gd::test_placed_gives_a_moved_copy_with_another_id -- the tags of the shape after the copy gained one: expected <2> (int) but got <3> (int)
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_FAIL res://tests/movement/test_hazard_field.gd::test_the_box_of_a_scheduled_proxy_follows_its_schedule -- the box at the far end of its way, at 60 ticks per second: expected <[16.0, 17.0, 1.2, 3.2, 0.5, 3.5]> (PackedFloat64Array) but got <[16.0, 17.0, 1.2, 3.2, 0.5, 3.5]> (PackedFloat64Array)
TEST_FAIL res://tests/movement/test_hazard_field.gd::test_the_moment_at_which_a_racer_meets_a_box_from_the_side_and_from_above -- a move across the route that ends against the box: expected <-1.0> (float) but got <1.0> (float)
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=2 skipped=0
TESTS_DURATION run_msec=10673 since_engine_start_msec=10854
TESTS_INFO passed=362 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=39 tests=367 failed=5
```

What they were: `CollisionProxy.placed()` shared its `tags` array with the shape (a defect of the code,
fixed: the copy gets its own list); the two failures of `test_hazard_field.gd` were cases of the suite with
decimals that a float does not hold exactly (-1.0 + 2.2 is not 1.2; 0.3 + 0.9 is a little more than 1.2, so
the volumes did overlap), rewritten with sums of powers of two.

### 2.4 Last run of session 2

`tools/dev/run_tests` **exit 1** with three failing tests (verbatim lines; the middle of the output was cut
by the tool display; the failures of `test_interface_document.gd` are the declarations of the changed and
new classes that docs/ARCHITECTURE.md does not show yet):

```
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=1 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_FAIL res://tests/data/test_movement_defaults.gd::test_every_cited_fragment_stands_in_its_source -- citations that were not found: expected <[]> (PackedStringArray) but got <["minor_hit_speed_factor: \'| `minor_hit_speed_factor` | 0.5 |\' does not stand in res://docs/TECHNICAL_PLAN.md"]> (PackedStringArray)
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=1 skipped=0
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_lane_change_hits.gd:86 has 103 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_lane_change_hits.gd:266 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_lane_change_hits.gd:269 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <3> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=11321 since_engine_start_msec=11501
TESTS_INFO passed=375 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=41 tests=378 failed=3
```

After this run the three long lines of `tests/movement/test_lane_change_hits.gd` were wrapped. **That edit
was not run.** The task is not complete: the state and the next action are in the handover
(`development/autonomy/handovers/01-collision-recovery.md`, block "STATE AT THE END OF SESSION 2").
