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
