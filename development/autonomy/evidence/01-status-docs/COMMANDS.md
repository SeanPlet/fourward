# Commands of task 01-status-docs

Run from the repository root on 2026-12-25 by a `claude-sonnet-5-5` worker session, each command as its own call.
Output is reproduced as the tool printed it, except that the colour escape sequences of the import progress lines
are left out, and except that sections 6.5, 6.7 and 6.8 abbreviate long output with `...` where they say so. "SD" below means this folder, `development/autonomy/evidence/01-status-docs/`.

## 1. State of the tree

```
$ git rev-parse HEAD
71e8c7abd1774bf6cae173e49b3e67bd7e92c057

$ git status --short        (before the first edit of this task)
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
?? development/autonomy/evidence/01-status-docs/
```

The three modified files are the supervisor's ledgers. The folder holds `finish_runs.jsonl`, which the ten-finish
command of section 5 wrote. The state after the last edit of the task is in section 12.

## 2. `tools/dev/import`  (exit status 0)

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

No `ERROR:`, `WARNING:`, `Parse Error:` or `SCRIPT ERROR:` line.

## 3. `tools/dev/run_tests`  (exit status 0)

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
TESTS_DURATION run_msec=57165 since_engine_start_msec=57351
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

The three `ERROR:` blocks are **expected**: each is a probe that a test provokes on purpose (the error log test of
`tests/app/test_scripted_race_runs.gd`, and the missing-model test of `tests/racers/test_racer_visual.gd`); the
run counts `engine_warnings=0` and `failed=0`. There is no `SCRIPT ERROR:` and no `Parse Error:` line.

## 4. Boot smoke run, headless  (exit status 0)

```
$ tools/dev/godot --headless -- --smoke-frames=120
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

## 5. Ten-finish command (headless; gate criterion G1, first half)  (exit status 0)

```
$ tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-status-docs/finish_runs.jsonl
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FINISH_RUN {"script":"clean_01","course":"greybox_01","seed":20261201,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"23abd347a94d1d27","samples_hash":"0b6eb0e8f9e399b0","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_02","course":"greybox_01","seed":20261202,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"66782f5c00fb5108","samples_hash":"28289a6bbee6d5a7","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_03","course":"greybox_01","seed":20261203,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"66782f5c00fb5108","samples_hash":"6b9e1217b5f0e421","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_04","course":"greybox_01","seed":20261204,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"400ce517152ac8ad","samples_hash":"43ee7d28faabbbda","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_05","course":"greybox_01","seed":20261205,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"772d7d0535dd12fb","samples_hash":"34c376f1302a571d","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_06","course":"greybox_01","seed":20261206,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"6fc88bcfbbf6a706","samples_hash":"45f01b7daf0a0040","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_07","course":"greybox_01","seed":20261207,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"63771fbae7ed0387","samples_hash":"183c91cc4786fec6","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_08","course":"greybox_01","seed":20261208,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"1600036b8d4fce03","samples_hash":"5a8306f68d99c6bf","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_09","course":"greybox_01","seed":20261209,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"1752a8da8b33681f","samples_hash":"1a140f633ab56b48","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_10","course":"greybox_01","seed":20261210,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"1bae848fb88b7d61","samples_hash":"0b0e419f369285fb","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/01-status-docs/finish_runs.jsonl
```

Reading: ten lines, `clean` true in each, `hits`, `falls`, `recoveries`, `stalled_ticks`, `overlap_ticks` and `engine_errors`
all 0, `hashes_equal` true (the second run of each script gives the same state hash at every 60th tick and at the
finish). Comparison with the log of task `01-race-simulation`
(`development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`, found with Grep on `final_hash` and
`samples_hash`): all ten pairs are equal. `clean_02` and `clean_03` end with the same `final_hash`
(`66782f5c00fb5108`) and differ in `samples_hash`: two different scripts that end in the same state.

## 6. Commands of the README (each run once)

### 6.1 Tests of one folder  (exit status 0)

```
$ tools/dev/run_tests -- --filter=tests/project
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=3817 since_engine_start_msec=4004
TESTS_INFO passed=10 skipped=0 engine_warnings=0 filter=tests/project
TESTS_SUMMARY suites=2 tests=10 failed=0
```

### 6.2 Boot scene in a 1920x1080 window, rendered (needs an unlocked desktop)  (exit status 0)

```
$ tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none
```

### 6.3 The game: the race screen, ended by the engine after 300 frames (needs an unlocked desktop)  (exit status 0)

```
$ tools/dev/godot --resolution 1920x1080 --quit-after 300
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=greybox_01
```

This starts the playable race (no user argument). Nobody pressed a key: the run shows that the shell starts the
race screen and that the process ends. A race played by a person was **not** done by this task.

### 6.4 One scripted race through the application shell, headless  (exit status 0)

```
$ tools/dev/godot --headless -- --run=race --script-runs=1 --out=res://development/autonomy/evidence/01-status-docs/race_run_headless.jsonl
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SHELL_READY screen=race mode=scripted debug_tools=loaded tick_rate=60 course=greybox_01
RACE_RUN {"script":"clean_01","course":"greybox_01","seed":20261201,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"23abd347a94d1d27","samples_hash":"0b6eb0e8f9e399b0","hashes_equal":true,"problems":[],"clean":true,"race_index":1,"frames":9168,"ticks":3795,"max_ticks_in_frame":1,"max_ticks_frame_end_tick":1,"dropped_ticks":0,"frames_drawn":0,"nodes_at_start":190,"nodes_at_end":190,"viewport":"64x64","time_scale":1.0,"display":"headless","driver":"d3d12","wall_seconds":63.248339}
RACE_RUNS_SUMMARY races=1 clean=1 not_clean=0 tick_rate=60 nodes_first=190 nodes_most=190 node_growth=0 max_ticks_in_frame=1 dropped_ticks=0 time_scale=1.0 display=headless out=res://development/autonomy/evidence/01-status-docs/race_run_headless.jsonl
```

A headless run draws nothing (`frames_drawn` 0); it shows the logic of the chain boot scene, shell and race screen,
and the finish tick and both hashes equal those of section 5 for `clean_01`.

### 6.5 Captures of the greybox race (needs an unlocked desktop)  (exit status 0)

```
$ tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-status-docs/captures
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

RACE_CAPTURE_SHOT id=g01 state=countdown tick=90 ... check=ok file=res://.../captures/g01_greybox-race_countdown_1920x1080.png
RACE_CAPTURE_SHOT id=g02 state=running tick=235 ... check=ok
RACE_CAPTURE_SHOT id=g06 state=hazard-low-barricade tick=334 ... check=ok
RACE_CAPTURE_SHOT id=g03 state=jump tick=396 ... height=1.495 mode=1 ... check=ok
RACE_CAPTURE_SHOT id=g12 state=collision-display tick=396 ... check=ok
RACE_CAPTURE_SHOT id=g07 state=hazard-overhead-sign tick=434 ... check=ok
RACE_CAPTURE_SHOT id=g08 state=hazard-full-blocker tick=533 ... check=ok
RACE_CAPTURE_SHOT id=g04 state=slide tick=695 ... mode=2 ... check=ok
RACE_CAPTURE_SHOT id=g05 state=lane-change tick=1056 ... lateral=-1.100 ... check=ok
RACE_CAPTURE_SHOT id=g09 state=hazard-gap tick=1623 ... check=ok
RACE_CAPTURE_SHOT id=g10 state=hazard-scheduled-blocker tick=2192 ... lateral=2.200 ... check=ok
RACE_CAPTURE_SHOT id=g11 state=finish tick=3795 race_seconds=60.250 ... result="FINISH 01:00.242" check=ok
RACE_CAPTURE_RESULT shots=12 saved=12 failed_checks=0 size=1920x1080 display=Windows driver=d3d12 method=forward_plus script=clean_01 seed=20261201 tick_rate=60 camera=behind:7.2,above:4.5,fov:62.0,pitch:15.5 out_dir=res://development/autonomy/evidence/01-status-docs/captures
```

(The twelve shot lines are abbreviated here with `...` for the fields `race_seconds`, `s`, `lateral`, `height`, `mode`,
`countdown` and `result`; the tool printed them in full and the twelve PNG files are in `SD/captures/`.)
**Opened by this task:** `g03_greybox-race_jump_1920x1080.png`. It shows the greybox course in five lanes with the
placeholder racer in the air (a red shirt, arms out), an orange low barricade below it, blue and red blocks ahead and
a cyan frame in the distance, a pale blue sky, the HUD shell (rank "1ST / 1" and the name BLAZE top left; RACE 1, the
time 00:03.616 and a slim progress bar top right; an empty FLOW panel bottom left; the speed 043 KM/H bottom right)
and, at the lower edge, the label "TEMPORARY ASSET: placeholder racer and greybox course blocks | not production art |
g03 jump tick 396 | clean_01". The other eleven files were written and not opened by this task.

### 6.6 Benchmark of the stress corridor, one run (needs an unlocked desktop)  (exit status 0)

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_representative --run-kind=warm --label=status-smoke --out=res://development/autonomy/evidence/01-status-docs/bench/stress_status_smoke.json --capture=res://development/autonomy/evidence/01-status-docs/bench/stress_status_smoke.png
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=status-smoke preset=stress_representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=12006 mean_ms=1.6658 median_ms=1.599 p95_ms=2.298 p99_ms=2.628 max_ms=6.075 low1_fps=337.42 hitch33=0 hitch50=0 cpu_ms=0.4775 gpu_ms=0.8748 draw_calls=264.0 primitives=60582.0 hash=9ce9234277b4 out=res://development/autonomy/evidence/01-status-docs/bench/stress_status_smoke.json
```

**One run on the editor binary (build type `debug`), VSync off, uncapped: a smoke run that shows the command works
on the final tree. It is not a reported configuration and not a gate measurement.** The capture
`SD/bench/stress_status_smoke.png` was opened: the stress corridor with its label "PROTOTYPE | TEMPORARY ASSETS:
performance prototype of the stress corridor, placeholder racers, not production art", four placeholder racers
(purple, red, yellow and cyan) with effects, the HUD shell (4TH / 4 with four named rows, RACE 1, 00:03.000, a
progress bar, an empty FLOW panel, 065 KM/H), purple, blue and pink facades, trees, a crowd stand and a gate.

### 6.7 The result against the budget file of the stress corridor  (exit status 0)

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/01-status-docs/bench/stress_status_smoke.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json
...
frame_time_ms.p99                      max 4.165      2.628    +1.537      ok
render_counts.draw_calls.mean            max 267        264        +3      ok
(15 more metric lines, all `ok`)
BENCH_BUDGET_OK limits=17 breaches=0
```

(The table of 17 lines was printed in full; the two shown and the last line are the ones that the documents quote.
The values of `composition.*`, `memory.texture_bytes.max` and `memory.video_bytes.max` equal their limits, headroom 0.)

### 6.8 The greybox benchmark of Phase 00, one run (needs an unlocked desktop)  (exit status 0)

```
$ tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=status-greybox --out=res://development/autonomy/evidence/01-status-docs/bench/greybox_status_smoke.json
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BENCH_RESULT valid=true label=status-greybox preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=14041 mean_ms=1.4245 median_ms=1.385 p95_ms=1.682 p99_ms=2.006 max_ms=2.926 low1_fps=445.95 hitch33=0 hitch50=0 cpu_ms=0.506 gpu_ms=0.8119 draw_calls=307.0 primitives=58872.0 hash=d95c160cd165 out=res://development/autonomy/evidence/01-status-docs/bench/greybox_status_smoke.json
```

```
$ tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/01-status-docs/bench/greybox_status_smoke.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json
...
frame_time_ms.p99                      max 4.165      2.006    +2.159      ok
(16 more metric lines, all `ok`)
BENCH_BUDGET_OK limits=17 breaches=0
```

The composition hash `d95c160cd165` is that of the Phase 00 greybox corridor (unchanged since Phase 00).

## 7. Rendered ten finishes on the final tree (gate criterion G1, second half; needs an unlocked desktop)

```
$ tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-status-docs/rendered_finish_runs.jsonl
```

Run once, in the background (about 11 minutes, nothing else started beside it), on the editor binary (build type
`debug`), D3D12 / Forward+, a 1920x1080 window, display driver `Windows`, `time_scale` 1.0. Exit status 0. The summary
line that the command printed:

```
RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=190 nodes_most=190 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0 display=Windows out=res://development/autonomy/evidence/01-status-docs/rendered_finish_runs.jsonl
```

The file `SD/rendered_finish_runs.jsonl` holds the ten `RACE_RUN` records (read in full with Read). Facts read from it,
all ten records alike unless stated:

| Field | Value |
|---|---|
| `clean` | `true` for all ten (`problems` empty, `engine_errors` 0, `hits` 0, `falls` 0, `recoveries` 0, `stalled_ticks` 0, `overlap_ticks` 0) |
| `finish_tick` | 3794 (start tick 180), `finish_fraction` 0.537312303970785, `race_seconds` 60.242288538399514, `checkpoints` 3 |
| `hashes_equal` | `true` for all ten; `final_hash` and `samples_hash` of each record are identical to the same record in `SD/finish_runs.jsonl` (the headless run of section 5) |
| `ticks` | 3795 per race |
| `frames` | 10426, 10436, 10435, 10435, 10435, 10438, 10434, 10435, 10435, 10437 (rendered frames equal `frames_drawn`) |
| `max_ticks_in_frame` | 3 in race 1 (at tick 3, the first frames after the scene loaded); 1 in races 2 to 10 |
| `dropped_ticks` | 0 in all ten |
| `nodes_at_start` / `nodes_at_end` | 190 / 190 in all ten (no node growth) |
| `viewport`, `driver` | 1920x1080, `d3d12` |
| `wall_seconds` | 63.236 to 63.262 per race |

This is a run of the race loop in a rendered window on the owner's machine. It is not a performance measurement and
not a feel check.

## 8. Ledger and review facts read (no command; files read with Read and Grep)

- `development/autonomy/tasks.json`: `PLAN-01` PASSED (commit `b71c817`); the eleven major builds `01-sim-core-movement`
  (`bbde801`), `01-collision-recovery` (`d44dec7`), `01-race-simulation` (`87a509f`), `01-playable-race-loop`
  (`a162213`), `01-follow-camera` (`a52db70`), `01-placeholder-racer-rig` (`f140348`), `01-hud-shell` (`3226a28`),
  `01-input-latency-tick-rate` (`61f2372`), `01-stress-corridor` (`dc6b354`), `01-renderer-repeat` (`e98fd61`) and
  `01-performance-baseline` (`71e8c7a`) are PASSED; 16 review tasks exist (5 of Phase 00, 11 of Phase 01), none for
  `PLAN-01` and none for `01-status-docs`; `01-status-docs` was RUNNING while this was read; `GATE-01` PENDING; phase
  "01" status OPEN.
- `development/autonomy/reviews/REV-01-*.json`: twelve records (eleven tasks; `REV-01-race-simulation` has two), every
  verdict PASS, reviewed snapshots as listed in `consistency_check.md` section 3. Only `REV-01-performance-baseline-1.json`
  lists an issue (I1, minor).
- `development/autonomy/QUALITY_ISSUES.json`: three issues in all (ISS-1, ISS-2 of Phase 00 and I1 of
  `REV-01-performance-baseline`), all minor, all `CLOSED_BY_PASSING_REVIEW`. `development/autonomy/BLOCKERS.md` has one
  non-blank line (Grep count 1; no blocker entry was read as open).

**Corrections of 2026-12-25 (task `01-status-docs-fix3-1`; the lines above are the log of the first session and are not
rewritten):**
- Line 389 says "consistency_check.md section 3". The ledger, review and git facts, with the reviewed snapshots, are in
  section 2 of `consistency_check.md`; section 3 holds the numbers of earlier measurements (defect S3-I4).
- Lines 385 and 386 say that no review task exists for `01-status-docs`. That was true when the lines were read. The
  supervisor later added `REV-01-status-docs` (`tasks.json` line 10604); its three records
  `development/autonomy/reviews/REV-01-status-docs-1.json`, `-2.json` and `-3.json` each give NEEDS_FIX. The twelve
  records of line 388 are those of the major builds (defect S3-I1).

## 9. Files read for the statements of the four documents

See `consistency_check.md`, which names the file or command for every count, result and state.

## 10. Permission denials

- `awk` over a file (to print a numbered excerpt) was denied by the permission rules of the session. It was not retried;
  `Read` and `Grep` were used.

## 11. Edits

The documents of this task were written with the Write and Edit tools; the head of `docs/DEVELOPMENT_STATUS.md` was
replaced by `SD/cut_old_head.gd` (see section 12), the way task `00-status-docs` did.

## 12. After the last edit

The last edit of a document was the splice of the new head into `docs/DEVELOPMENT_STATUS.md` (`SD/cut_old_head.gd`,
`CUT_OLD_HEAD_OK old_lines=342 new_lines=336`) and two follow-up edits of its task-log introduction and its
"Where to look" list. After them:

```
$ tools/dev/import                                   (exit status 0)
```
Output: the same 16 progress lines as section 2 (`first_scan_filesystem` and `loading_editor_layout`, both `DONE`); no
`ERROR:`, `WARNING:`, `Parse Error:` or `SCRIPT ERROR:` line.

```
$ tools/dev/run_tests                                (exit status 0)
...
TESTS_DURATION run_msec=57556 since_engine_start_msec=57742
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```
All 86 `TEST_SUITE` lines had `failed=0 skipped=0`. The only `ERROR:` blocks are the three probes that tests provoke on
purpose (two "probe error" lines of `tests/app/test_scripted_race_runs.gd` and the missing-model line of
`tests/racers/test_racer_visual.gd`). No `SCRIPT ERROR:` and no `Parse Error:` line.

```
$ git rev-parse HEAD
71e8c7abd1774bf6cae173e49b3e67bd7e92c057

$ git status --short
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/01-status-docs/
?? development/autonomy/handovers/01-status-docs.md
?? docs/GAME_DESIGN.md

$ git diff --stat
 README.md                          | 102 +++++++------
 development/autonomy/HANDOVER.md   |   2 +-
 development/autonomy/RUN_LOG.jsonl |  11 ++
 development/autonomy/tasks.json    | 110 +++++++++++++-
 docs/DEVELOPMENT_ROADMAP.md        |  44 +++---
 docs/DEVELOPMENT_STATUS.md         | 284 ++++++++++++++++++-------------------
 docs/KNOWN_ISSUES.md               |  72 +++++++++-
 7 files changed, 406 insertions(+), 219 deletions(-)
```

After that run the figures quoted from it were corrected in `docs/DEVELOPMENT_STATUS.md` and `docs/KNOWN_ISSUES.md`
(documents only), and `tools/dev/run_tests` was run once more: exit status 0, `TESTS_DURATION run_msec=57417`,
`TESTS_INFO passed=703 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=86 tests=703 failed=0`, the same three
probe `ERROR:` blocks, no `SCRIPT ERROR:` or `Parse Error:` line. The three runs of this task took 57.2 s, 57.6 s and
57.4 s of the 60 s (KI-059).

Reading: the tracked files changed by this task are `README.md`, `docs/DEVELOPMENT_ROADMAP.md`,
`docs/DEVELOPMENT_STATUS.md` and `docs/KNOWN_ISSUES.md`; `docs/GAME_DESIGN.md` (new), this evidence folder and the
handover are untracked. `development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl` and `tasks.json` are the supervisor's
ledgers, not written by this task. No file under `scripts/`, `scenes/`, `resources/`, `tests/`, `assets/` or `docs/`
other than the four named, and not `docs/TECHNICAL_PLAN.md`, `docs/PERFORMANCE_REPORT.md` or
`docs/PERFORMANCE_BUDGETS.md`, appears in the list.
