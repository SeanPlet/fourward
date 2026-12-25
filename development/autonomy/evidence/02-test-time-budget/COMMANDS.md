# 02-test-time-budget: commands and outputs

Task `02-test-time-budget` (Phase 02, class O), session 1, 2026-12-25, repository HEAD `b3eb723` on
`dev/fourward-autonomy` with the uncommitted ledger files of the supervisor. Every command was run from the
repository root through the wrappers of `tools/dev/`, one command per call; the outputs below are copied from the
tool results. The Godot banner line is `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org` in
every run and is not repeated after section 1.

## 1. Before the first change

### 1.1 `tools/dev/import`

Exit code 0. Output (progress lines of the editor, no error line):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
... (progress lines) ...
[ DONE ] first_scan_filesystem
[   0% ] loading_editor_layout | Started Loading editor (5 steps)
... (progress lines) ...
[ DONE ] loading_editor_layout
```

### 1.2 `tools/dev/run_tests` (the run before the first change)

Exit code 0. Unchanged tree. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
ERROR: probe error of the error log test
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:190)
       [1] _drive_case (res://tests/harness/runner.gd:199)
       [2] _run_case (res://tests/harness/runner.gd:168)
       [3] _run_suite (res://tests/harness/runner.gd:101)
       [4] run (res://tests/harness/runner.gd:59)
       [5] _run_suite (res://tests/harness/runner.gd:116)
ERROR: probe error after the log was removed
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:198)
       [1] _drive_case (res://tests/harness/runner.gd:199)
       [2] _run_case (res://tests/harness/runner.gd:168)
       [3] _run_suite (res://tests/harness/runner.gd:101)
       [4] run (res://tests/harness/runner.gd:59)
       [5] _run_suite (res://tests/harness/runner.gd:116)
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_hud_capture.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/environment/test_corridor_tiers.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/input/test_input_contexts.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] configure (res://scripts/racers/racer_visual.gd:58)
       [1] test_without_a_model_the_box_is_drawn_and_the_reason_logged (res://tests/racers/test_racer_visual.gd:141)
       [2] _drive_case (res://tests/harness/runner.gd:199)
       [3] _run_case (res://tests/harness/runner.gd:168)
       [4] _run_suite (res://tests/harness/runner.gd:101)
       [5] run (res://tests/harness/runner.gd:59)
       [6] _run_suite (res://tests/harness/runner.gd:116)
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=57372 since_engine_start_msec=57557
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

**`run_msec=57372`**, 86 suites, 703 tests, `failed=0`. The three `ERROR:` blocks are the intended ones of
TESTING_GUIDE section 2 (two "probe error" blocks) and section 12.2 (the fallback of `RacerVisual`), each taken
by its test.

## 2. The measurement (harness duration lines only, no time saving yet)

### 2.1 `tools/dev/run_tests -- --filter=tests/harness`

Exit code 0: `TEST_SUITE res://tests/harness/test_runner.gd tests=26 failed=0 skipped=0`, `TEST_SUITE_TIME
res://tests/harness/test_runner.gd msec=310`, ... `TESTS_DURATION run_msec=4079 since_engine_start_msec=4268`,
`TESTS_INFO passed=37 skipped=0 engine_warnings=0 filter=tests/harness`, `TESTS_SUMMARY suites=3 tests=37 failed=0`.

### 2.2 `tools/dev/run_tests` (measurement run)

Exit code 0. Every suite printed its `TEST_SUITE` line followed by its `TEST_SUITE_TIME` line (the times are
copied into SUITE_TIMES.md section 1); the same three intended `ERROR:` blocks. The end of the output:

```
TESTS_SLOWEST rank=1 msec=10288 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5790 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4324 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3538 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=5 msec=3456 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2932 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=7 msec=2648 suite=res://tests/movement/test_free_run.gd
TESTS_SLOWEST rank=8 msec=2526 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=9 msec=2130 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=1686 suite=res://tests/race/test_course_safe_options.gd
TESTS_DURATION run_msec=57117 since_engine_start_msec=57303
TESTS_INFO passed=706 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=706 failed=0
```

### 2.3 Per-test times (evidence tool)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd --
--out=res://development/autonomy/evidence/02-test-time-budget/test_times_before.txt`: exit code 0, last line
`TEST_TIMES tests=706 sum_of_tests_msec=54496 run_msec=56985 TESTS_SUMMARY suites=86 tests=706 failed=0`.
The file lists all 706 tests, the slowest first.

## 3. Intermediate run (session 1, after the first savings)

Changes: second run of a clean script by hashes only (`test_recorded_scripts.gd`), static plain runs in
`test_hazard_run.gd` and `test_free_run.gd`, failure texts built only on failure (`suite.gd`), `--long` with
`LONG_TESTS` (harness) and the 110 s test of `test_race_simulation.gd` in the long run.

- `tools/dev/run_tests -- --filter=tests/harness`: exit code 0, `TESTS_SUMMARY suites=3 tests=39 failed=0`.
- `tools/dev/run_tests`: exit code 0, the same three intended `ERROR:` blocks, end of the output:

```
TESTS_SLOWEST rank=1 msec=9349 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5718 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4435 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2929 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=5 msec=2848 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2554 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=2172 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2138 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=2072 suite=res://tests/movement/test_free_run.gd
TESTS_SLOWEST rank=10 msec=1658 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=53682 since_engine_start_msec=53873
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

Not yet under 50 s: work continues in the next session (handover).
