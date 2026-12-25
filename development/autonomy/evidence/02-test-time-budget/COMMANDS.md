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

## 4. Session 2 (2026-12-25): the further savings and their checks

Outputs copied from the tool results of session 2. Code edits of this session: `test_recorded_scripts.gd`
(one checked run per clean script and rate; long test of the second run), `test_race_simulation.gd`
(`SHARED_SECONDS` 9.0 to 6.0; long test with 9.0), `test_hazard_field.gd` (reference search over lists made once
per rate), `test_free_run.gd` and `test_hazard_run.gd` (in-process second run moved into a long test).

### 4.1 Per-test times at the start of session 2 (evidence tool)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd --
--out=res://development/autonomy/evidence/02-test-time-budget/test_times_session2_start.txt`: exit code 0, the three
intended `ERROR:` blocks, last line `TEST_TIMES tests=707 sum_of_tests_msec=51288 run_msec=53784 TESTS_SUMMARY
suites=86 tests=707 failed=0`. The file lists all 707 tests, the slowest first.

### 4.2 The race of four in one place (probe for `SHARED_SECONDS`)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/shared_seconds_probe.gd`:
exit code 0. The lines of 60 ticks per second (those of 120 are the same events at the same race seconds: hits at
tick 784 and 1398, recovered at 826, all four in one place from tick 397, 0.308 s):

```
PROBE rate=60 start_tick=180 racing_ticks=540 first_row_s=40.0 second_row_s=60.0
PROBE_AT rate=60 race_seconds=3 s=33.093 speed=12.000 recovery=0 protected=false
PROBE_EVENT rate=60 tick=392 race_seconds=3.533 type=hit slot=0 magnitude=12.0 s=39.693
(the same line for the slots 1, 2 and 3)
PROBE_EVENT rate=60 tick=413 race_seconds=3.883 type=recovered slot=0 magnitude=12.0 s=42.762
(the same line for the slots 1, 2 and 3)
PROBE_AT rate=60 race_seconds=4 s=43.840 speed=11.008 recovery=0 protected=true
PROBE_AT rate=60 race_seconds=5 s=55.686 speed=12.000 recovery=0 protected=false
PROBE_AT rate=60 race_seconds=6 s=67.686 speed=12.000 recovery=0 protected=false
PROBE_AT rate=60 race_seconds=8 s=91.686 speed=12.000 recovery=0 protected=false
PROBE_EVENT rate=60 tick=699 race_seconds=8.650 type=hit slot=0 magnitude=42.0 s=99.686
(the same line for the slots 1, 2 and 3)
PROBE_AT rate=60 race_seconds=9 s=102.581 speed=10.418 recovery=1 protected=true
PROBE_SAME rate=60 all_four_in_one_place_from_tick=199 (0.317 s after the start)
```

So 6 s hold the first hit of all four, the recovery and the end of the protection; the second hit (8.65 s, proxy
42) is in the 9 s of the long test.

### 4.3 Filtered runs while working

| Command | Exit | Result |
|---|---|---|
| `tools/dev/run_tests -- --filter=tests/race/test_r` | 0 | 7 suites, 66 tests, failed=0; `test_recorded_scripts.gd msec=5971`; `TESTS_LONG held_back=3 included=0`; `run_msec=16573` |
| `tools/dev/run_tests -- --filter=tests/race/test_r --long` | 0 | 69 tests, failed=0; `test_race_simulation.gd tests=15 ... msec=4401`, `test_recorded_scripts.gd tests=10 ... msec=9576`; `TESTS_LONG held_back=0 included=3`; `run_msec=22693` |
| `tools/dev/run_tests -- --filter=tests/movement/test_hazard_field` | 0 | 12 tests, failed=0, `msec=2034` |
| `tools/dev/run_tests` (before the free/hazard second runs moved) | 0 | `TESTS_LONG held_back=3 included=0`, `TESTS_DURATION run_msec=48869 since_engine_start_msec=49058`, `TESTS_SUMMARY suites=86 tests=707 failed=0` |
| `tools/dev/run_tests -- --filter=tests/movement/test_h` | 0 | 19 tests, failed=0, `TESTS_LONG held_back=1 included=0` |
| `tools/dev/run_tests -- --filter=tests/movement/test_free_run` | 0 | 5 tests, failed=0, `msec=1279`, `TESTS_LONG held_back=1 included=0` |
| `tools/dev/run_tests -- --filter=tests/movement --long` | 0 | 18 suites, 165 tests, failed=0; `TESTS_LONG held_back=0 included=2`; `run_msec=24260` |

### 4.4 On the final code tree (no code edit after these)

- `tools/dev/import`: exit code 0, progress lines only, no `SCRIPT ERROR:` or `Parse Error:` line.
- Per-test times: `tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd
  -- --out=res://development/autonomy/evidence/02-test-time-budget/test_times_after.txt`: exit code 0, last line
  `TEST_TIMES tests=707 sum_of_tests_msec=45085 run_msec=47543 TESTS_SUMMARY suites=86 tests=707 failed=0`.
- **The long run** `tools/dev/run_tests -- --long`: exit code 0, the three intended `ERROR:` blocks, every suite
  `failed=0`. End of the output:

```
TESTS_SLOWEST rank=1 msec=9180 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5780 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4467 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=4058 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=3079 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2493 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=2146 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2077 suite=res://tests/movement/test_free_run.gd
TESTS_SLOWEST rank=9 msec=1982 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1630 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=0 included=5
TESTS_DURATION run_msec=54862 since_engine_start_msec=55059
TESTS_INFO passed=712 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=712 failed=0
```

  Suites with long tests in that run: `test_free_run.gd tests=6`, `test_hazard_run.gd tests=8`,
  `test_race_simulation.gd tests=15`, `test_recorded_scripts.gd tests=10` (default run: 5, 7, 13 and 9).
- `tools/dev/run_tests -- --self-test-fail`: **exit code 1**; every real suite `failed=0`, then the three
  `TEST_FAIL` lines and one `TEST_FAIL_MORE` line of `fixture_failing.gd` (`TEST_SUITE
  res://tests/harness/fixtures/fixture_failing.gd tests=4 failed=3 skipped=0`) and its deliberate `ERROR:` block;
  `TESTS_LONG held_back=5 included=0`, `TESTS_DURATION run_msec=47517 since_engine_start_msec=47711`, `TESTS_INFO
  passed=708 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=87 tests=711 failed=3`. (The same
  with `--filter=tests/harness`: exit code 1, `TESTS_SUMMARY suites=4 tests=43 failed=3`.)
- `tools/dev/run_tests -- --filter=tests/race`: exit code 0; the eight suites of `tests/race` (and, because the
  text also matches, the four of `tests/racers`) with `failed=0`; `TESTS_LONG held_back=3 included=0`,
  `TESTS_DURATION run_msec=18860 since_engine_start_msec=19086`, `TESTS_INFO passed=92 skipped=0 engine_warnings=0
  filter=tests/race`, `TESTS_SUMMARY suites=12 tests=92 failed=0`.
- Pins: `git diff --stat -G "[0-9a-f]{16}|3794|PINNED|CASES|_COUNT|FRACTION" -- tests/` lists only
  `tests/harness/report.gd`, `runner.gd` and `test_runner.gd`, whose only matching lines are the new constant
  `SLOWEST_COUNT` and its uses: no hash, finish tick, fraction or count constant of a suite changed.

Still to do (next session): the two final default runs after the last edit, SUITE_TIMES.md and the documents.

## 5. Session 3 (2026-12-25): documents, the runs on the final tree, the scope

No file under `tests/` was edited in session 3; the code tree is that of section 4.4. Edits of session 3:
`docs/TESTING_GUIDE.md`, `docs/KNOWN_ISSUES.md` and `docs/DEVELOPMENT_STATUS.md` (no suite reads any of the
three: a search of `tests/` for `TESTING_GUIDE.md"`, `KNOWN_ISSUES` and `DEVELOPMENT_STATUS` finds only a
comment of `tests/input/test_input_contexts.gd`), the evidence tool `test_times.gd` of this folder (a `--long`
argument: `runner.long_run = true`), `SUITE_TIMES.md` and this file.

Check that no test was deleted: `git grep -n "^func test_" HEAD -- tests/harness/test_runner.gd
tests/movement/test_free_run.gd tests/movement/test_hazard_field.gd tests/movement/test_hazard_run.gd
tests/race/test_race_simulation.gd tests/race/test_recorded_scripts.gd` printed 70 test methods (23, 5, 12, 7,
14 and 9); a search of the same six files of the final tree for `^func test_` found all 70 under the same names,
and 9 more: the five harness self-tests and the four new long tests (28, 6, 12, 8, 15, 10).

### 5.1 Per-test times of the long run (evidence tool, final code tree)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --long
--out=res://development/autonomy/evidence/02-test-time-budget/test_times_long.txt`: exit code 0, the three
intended `ERROR:` blocks (two "probe error" blocks and the fallback of `RacerVisual`), the 60 slowest tests and
the last line

```
TEST_TIMES tests=712 sum_of_tests_msec=52078 run_msec=54591 TESTS_SUMMARY suites=86 tests=712 failed=0
```

The five long tests in it: `test_a_second_run_of_each_clean_script_gives_the_same_hashes` 3280 ms,
`test_slow_racers_without_input_meet_the_limit_of_the_data_file` 1326, `test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits`
886, `test_a_second_run_on_the_course_gives_the_same_hashes_and_trace` 675,
`test_a_second_run_of_the_scripted_minute_gives_the_same_hashes` 652.

### 5.2 `tools/dev/import` (after the documents)

Exit code 0. The progress lines of `first_scan_filesystem` (5 steps) and `loading_editor_layout` (5 steps), each
ending with `[ DONE ]`; no `SCRIPT ERROR:`, `Parse Error:` or `ERROR:` line.

### 5.3 Default runs A1 and A2 (after the documents, before a last wording edit)

`tools/dev/run_tests`, twice. Both exit code 0, the three intended `ERROR:` blocks, every suite `failed=0`; the
`TEST_SUITE_TIME` lines of both are copied into `SUITE_TIMES.md` section 2. End of A1:

```
TESTS_SLOWEST rank=1 msec=5913 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5710 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4369 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2577 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2458 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2182 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=1994 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1880 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1631 suite=res://tests/race/test_course_safe_options.gd
TESTS_SLOWEST rank=10 msec=1593 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=47879 since_engine_start_msec=48072
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

End of A2:

```
TESTS_SLOWEST rank=1 msec=5892 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5739 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4333 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2596 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2454 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2150 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=1950 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1897 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1656 suite=res://tests/race/test_course_safe_options.gd
TESTS_SLOWEST rank=10 msec=1618 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=47854 since_engine_start_msec=48044
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

### 5.4 The long run L1: `tools/dev/run_tests -- --long`

Exit code 0, the three intended `ERROR:` blocks, every suite `failed=0`. The suites with long tests:
`test_free_run.gd tests=6 ... msec=2038`, `test_hazard_run.gd tests=8 ... msec=3111`,
`test_race_simulation.gd tests=15 ... msec=4056`, `test_recorded_scripts.gd tests=10 ... msec=9126`. End of the
output:

```
TESTS_SLOWEST rank=1 msec=9126 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5696 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4258 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=4056 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=3111 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2541 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=2150 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2038 suite=res://tests/movement/test_free_run.gd
TESTS_SLOWEST rank=9 msec=2014 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1718 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=0 included=5
TESTS_DURATION run_msec=54580 since_engine_start_msec=54768
TESTS_INFO passed=712 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=712 failed=0
```

### 5.5 `tools/dev/run_tests -- --self-test-fail`

**Exit code 1.** Every real suite `failed=0` (the tool result shortened the middle of the output by 7071
characters; its start and its end are shown, and every `TEST_SUITE` line that it shows says `failed=0`). End of
the output, after `TEST_SUITE_TIME res://tests/ui/test_ui_theme.gd msec=15`:

```
TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::test_fails_a_check_on_purpose -- deliberate failure: expected <5> (int) but got <4> (int)
TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::test_fails_two_checks_on_purpose -- first deliberate failure
TEST_FAIL_MORE res://tests/harness/fixtures/fixture_failing.gd::test_fails_two_checks_on_purpose -- second deliberate failure: expected <rail> (String) but got <lane> (String)
ERROR: deliberate engine error of fixture_failing.gd
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_logs_an_engine_error_on_purpose (res://tests/harness/fixtures/fixture_failing.gd:18)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::test_logs_an_engine_error_on_purpose -- logged during the test: engine error: deliberate engine error of fixture_failing.gd (core/variant/variant_utility.cpp:1024 in push_error)
TEST_SUITE res://tests/harness/fixtures/fixture_failing.gd tests=4 failed=3 skipped=0
TEST_SUITE_TIME res://tests/harness/fixtures/fixture_failing.gd msec=7
TESTS_SLOWEST rank=1 msec=6044 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5765 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4378 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2569 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2393 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2138 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2058 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1871 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1645 suite=res://tests/race/test_course_safe_options.gd
TESTS_SLOWEST rank=10 msec=1610 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=47933 since_engine_start_msec=48132
TESTS_INFO passed=708 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=87 tests=711 failed=3
```

### 5.6 `tools/dev/run_tests -- --filter=tests/race`

Exit code 0. Complete output after the banner:

```
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=1674
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_course.gd msec=203
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=2638
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_event_bus.gd msec=79
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_events.gd msec=498
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_progress.gd msec=1680
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=2050
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=5934
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_placeholder_racer_asset.gd msec=31
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_clip_selector.gd msec=366
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_stand_in.gd msec=36
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] configure (res://scripts/racers/racer_visual.gd:58)
       [1] test_without_a_model_the_box_is_drawn_and_the_reason_logged (res://tests/racers/test_racer_visual.gd:141)
       [2] _drive_case (res://tests/harness/runner.gd:235)
       [3] _run_case (res://tests/harness/runner.gd:204)
       [4] _run_suite (res://tests/harness/runner.gd:134)
       [5] run (res://tests/harness/runner.gd:64)
       [6] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_visual.gd msec=86
TESTS_SLOWEST rank=1 msec=5934 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=2638 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=3 msec=2050 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=4 msec=1680 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=5 msec=1674 suite=res://tests/race/test_course_safe_options.gd
TESTS_SLOWEST rank=6 msec=498 suite=res://tests/race/test_race_events.gd
TESTS_SLOWEST rank=7 msec=366 suite=res://tests/racers/test_racer_clip_selector.gd
TESTS_SLOWEST rank=8 msec=203 suite=res://tests/race/test_race_course.gd
TESTS_SLOWEST rank=9 msec=86 suite=res://tests/racers/test_racer_visual.gd
TESTS_SLOWEST rank=10 msec=79 suite=res://tests/race/test_race_event_bus.gd
TESTS_LONG held_back=3 included=0
TESTS_DURATION run_msec=18589 since_engine_start_msec=18777
TESTS_INFO passed=92 skipped=0 engine_warnings=0 filter=tests/race
TESTS_SUMMARY suites=12 tests=92 failed=0
```

The eight suites of `tests/race` are selected and pass; the four of `tests/racers` are selected too, because
their paths contain the text `tests/race`. The three long tests of `tests/race` are held back.

### 5.7 Scope and pins

- `git diff --stat -G "[0-9a-f]{16}|3794|PINNED|CASES|_COUNT|FRACTION" -- tests/`:

```
 tests/harness/report.gd      |  59 ++++++++++++++++
 tests/harness/runner.gd      |  48 +++++++++++--
 tests/harness/test_runner.gd | 158 +++++++++++++++++++++++++++++++++++++++++--
 3 files changed, 252 insertions(+), 13 deletions(-)
```

  Only the harness files with the new constant `SLOWEST_COUNT` (section 4.4): no hash, finish tick, fraction or
  count constant of a suite changed.
- `git status --short --untracked-files=all` (after A1, A2, L1 and the runs above):

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
 M docs/KNOWN_ISSUES.md
 M docs/TESTING_GUIDE.md
 M tests/harness/report.gd
 M tests/harness/runner.gd
 M tests/harness/suite.gd
 M tests/harness/test_runner.gd
 M tests/movement/test_free_run.gd
 M tests/movement/test_hazard_field.gd
 M tests/movement/test_hazard_run.gd
 M tests/race/test_race_simulation.gd
 M tests/race/test_recorded_scripts.gd
 M tests/run_all.gd
?? development/autonomy/evidence/02-test-time-budget/COMMANDS.md
?? development/autonomy/evidence/02-test-time-budget/shared_seconds_probe.gd
?? development/autonomy/evidence/02-test-time-budget/test_times.gd
?? development/autonomy/evidence/02-test-time-budget/test_times_after.txt
?? development/autonomy/evidence/02-test-time-budget/test_times_before.txt
?? development/autonomy/evidence/02-test-time-budget/test_times_long.txt
?? development/autonomy/evidence/02-test-time-budget/test_times_session2_start.txt
?? development/autonomy/handovers/02-test-time-budget.md
?? tests/harness/fixtures/fixture_long.gd
?? tests/harness/fixtures/fixture_long.gd.uid
?? tests/harness/fixtures/fixture_long_unknown.gd
?? tests/harness/fixtures/fixture_long_unknown.gd.uid
```

  The three files of `development/autonomy/` that are not in this task's folder are the supervisor's ledgers,
  already modified when the task began (the git status of the start of session 3). Every other path is in the
  write scope of the task; nothing under `scripts/`, `scenes/`, `resources/` or `assets/` changed.

### 5.8 After the last edit

After A1 and A2 one sentence of `docs/KNOWN_ISSUES.md` was reworded ("less than 60 ms" to "at most 60 ms", for
the suites of `tests/core`). No suite reads that file, but so that two default runs follow the very last edit
of a file outside this evidence folder, the default run was made twice more (A3 and A4, below). After A3 and A4
only files of this evidence folder and the handover file were written.

**A3** `tools/dev/run_tests`: exit code 0; the same three intended `ERROR:` blocks; all 86 `TEST_SUITE` lines say
`failed=0 skipped=0`, each followed by its `TEST_SUITE_TIME` line (`test_recorded_scripts.gd msec=5941`,
`test_no_tunnelling.gd msec=5735`, `test_hazard_run.gd msec=2438`, `test_hazard_field.gd msec=2034`,
`test_race_simulation.gd msec=1965`, `test_free_run.gd msec=1315`). End of the output:

```
TESTS_SLOWEST rank=1 msec=5941 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5735 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4444 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2593 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2438 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2141 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2034 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1965 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1717 suite=res://tests/race/test_course_safe_options.gd
TESTS_SLOWEST rank=10 msec=1660 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=48154 since_engine_start_msec=48347
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

**A4** `tools/dev/run_tests`: exit code 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_game_manager.gd msec=630
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_race_screen.gd msec=578
ERROR: probe error of the error log test
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:190)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
ERROR: probe error after the log was removed
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:198)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_scripted_race_runs.gd msec=526
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_simulation_driver.gd msec=426
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_user_args.gd msec=20
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_architecture_scan.gd msec=161
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_interface_document.gd msec=56
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_layer_rules.gd msec=921
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_args.gd msec=38
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase01.gd msec=78
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_corridor.gd msec=765
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_export.gd msec=13
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_races.gd msec=39
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_result.gd msec=788
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stats.gd msec=32
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1059
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=180
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_args.gd msec=25
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_probe.gd msec=126
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_stats.gd msec=21
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/boot/test_boot_scene.gd msec=262
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_camera_avoidance.gd msec=425
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_follow_camera_model.gd msec=143
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_stable_view.gd msec=1104
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_camera_capture.gd msec=1037
TEST_SUITE res://tests/capture/test_hud_capture.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_hud_capture.gd msec=312
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_race_capture.gd msec=1093
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_racer_capture.gd msec=167
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_canonical_bytes.gd msec=37
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_input_frame.gd msec=12
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_match_request.gd msec=25
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_race_event.gd msec=37
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_random_streams.gd msec=46
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_sim_hash.gd msec=56
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_simulation_config.gd msec=12
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_skill_action_id.gd msec=48
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_camera_defaults.gd msec=60
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_course_data.gd msec=56
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_movement_defaults.gd msec=33
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_obstacle_data.gd msec=59
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_simulation_defaults.gd msec=35
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_collision_display.gd msec=346
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_state_readout.gd msec=90
TEST_SUITE res://tests/environment/test_corridor_tiers.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_corridor_tiers.gd msec=127
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_course_visuals.gd msec=129
TEST_SUITE res://tests/harness/test_runner.gd tests=28 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_runner.gd msec=316
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_suite_checks.gd msec=10
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_template.gd msec=8
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=2169
TEST_SUITE res://tests/input/test_input_contexts.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_input_contexts.gd msec=7
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_race_input_sampler.gd msec=25
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_collision_proxy.gd msec=18
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_free_run.gd msec=1475
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_ground_profile.gd msec=58
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_field.gd msec=2011
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_run.gd msec=2383
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_jump.gd msec=198
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change.gd msec=399
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change_hits.gd msec=156
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_motion_state_bytes.gd msec=254
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_config.gd msec=15
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_params.gd msec=70
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_no_tunnelling.gd msec=5751
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_press_semantics.gd msec=297
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_recovery.gd msec=4391
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide.gd msec=184
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide_volume.gd msec=159
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_speed.gd msec=376
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_sweep_cases.gd msec=134
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_original_files.gd msec=1
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_project_settings.gd msec=8
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=1618
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_course.gd msec=114
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=2580
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_event_bus.gd msec=51
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_events.gd msec=441
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_progress.gd msec=1585
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=1877
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=5867
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_placeholder_racer_asset.gd msec=15
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_clip_selector.gd msec=312
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_stand_in.gd msec=14
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] configure (res://scripts/racers/racer_visual.gd:58)
       [1] test_without_a_model_the_box_is_drawn_and_the_reason_logged (res://tests/racers/test_racer_visual.gd:141)
       [2] _drive_case (res://tests/harness/runner.gd:235)
       [3] _run_case (res://tests/harness/runner.gd:204)
       [4] _run_suite (res://tests/harness/runner.gd:134)
       [5] run (res://tests/harness/runner.gd:64)
       [6] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_visual.gd msec=51
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_hud_view_model.gd msec=4
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_race_hud.gd msec=165
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_ui_theme.gd msec=15
TESTS_SLOWEST rank=1 msec=5867 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5751 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4391 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2580 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2383 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2169 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2011 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1877 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1618 suite=res://tests/race/test_course_safe_options.gd
TESTS_SLOWEST rank=10 msec=1585 suite=res://tests/race/test_race_progress.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=47929 since_engine_start_msec=48119
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

**Result of the task:** the run before the first change took `run_msec=57372` (section 1.2); the four default
runs on the final tree took 47879, 47854, 48154 and 47929 (A1 to A4), each with `failed=0` and at most 50000;
the long run took 54580 with exit code 0 (section 5.4).
