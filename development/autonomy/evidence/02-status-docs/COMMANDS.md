# COMMANDS of task 02-status-docs (Phase 02 gate-ready documents)

Run from the repository root on 2026-12-26, branch `dev/fourward-autonomy`, each command as its own call. SD2 = this
folder, `development/autonomy/evidence/02-status-docs/`. The task changed documents only; no file of `scripts/`,
`scenes/`, `resources/`, `tests/` or `assets/` was changed (section 11).

Two sessions ran this task. **Session 1** ran the checks first on HEAD `10729bc1cef6` and wrote the documents; its tool
output was not kept as a file, so sections 2 to 7 and 10 were **run again in session 2** and are printed here in full.
Section 8 records the README commands: 8.1 and 8.2 were run again in session 2; 8.3 to 8.9 were run once in session 1
and are recorded from that session's tool output and from the files they wrote into SD2 (labelled "session 1, not
re-run"). ANSI colour codes of the import output are left out; nothing else is shortened except where a line says so.

## 1. State of the tree before the final verification

```
$ git rev-parse HEAD
10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3

$ git status --short
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/GAME_DESIGN.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/02-status-docs/
?? development/autonomy/handovers/02-status-docs.md
```

(`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl` and `tasks.json` are the supervisor's ledger files. Before the
first edit of session 1 the tree held only those three and this task's folder.)

## 2. `tools/dev/import` (exit 0)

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

No `SCRIPT ERROR:` and no `Parse Error:` line.

## 3. `tools/dev/run_tests` (exit 0)

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_game_manager.gd msec=1233
TEST_SUITE res://tests/app/test_race_screen.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_race_screen.gd msec=941
ERROR: probe error of the error log test
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:201)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
ERROR: probe error after the log was removed
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:209)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_scripted_race_runs.gd msec=618
KI_056_LANE_FRAMES lane_changes=32 seen_at_once=18 one_frame_later=14 by_sequence={ "60 Hz, 1/60 s": 4, "60 Hz, 1/120 s": 4, "60 Hz, 1/165 s": 0, "60 Hz, irregular": 0, "120 Hz, 1/60 s": 2, "120 Hz, 1/120 s": 4, "120 Hz, 1/165 s": 0, "120 Hz, irregular": 0 }
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_simulation_driver.gd msec=513
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_user_args.gd msec=19
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_architecture_scan.gd msec=190
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_interface_document.gd msec=86
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_layer_rules.gd msec=1096
TEST_SUITE res://tests/audio/test_audio_cues.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/audio/test_audio_cues.gd msec=469
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_args.gd msec=40
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase01.gd msec=77
TEST_SUITE res://tests/benchmark/test_bench_budget_phase02.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase02.gd msec=15
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_corridor.gd msec=735
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_export.gd msec=14
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=359
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_races.gd msec=47
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_result.gd msec=643
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stats.gd msec=32
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1189
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=178
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_args.gd msec=26
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_probe.gd msec=135
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_stats.gd msec=22
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/boot/test_boot_scene.gd msec=270
TEST_SUITE res://tests/camera/test_boost_view.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_boost_view.gd msec=520
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_camera_avoidance.gd msec=378
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_follow_camera_model.gd msec=100
TEST_SUITE res://tests/camera/test_launch_view.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_launch_view.gd msec=159
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_stable_view.gd msec=843
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_camera_capture.gd msec=1389
TEST_SUITE res://tests/capture/test_flow_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_flow_capture.gd msec=185
TEST_SUITE res://tests/capture/test_hud_capture.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_hud_capture.gd msec=300
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_race_capture.gd msec=1315
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_racer_capture.gd msec=196
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_canonical_bytes.gd msec=38
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_input_frame.gd msec=13
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_match_request.gd msec=27
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_race_event.gd msec=38
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_random_streams.gd msec=48
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_sim_hash.gd msec=56
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_simulation_config.gd msec=12
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_skill_action_id.gd msec=47
TEST_SUITE res://tests/data/test_audio_cue_defaults.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_audio_cue_defaults.gd msec=35
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_camera_defaults.gd msec=60
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_course_data.gd msec=64
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_flow_defaults.gd msec=59
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_movement_defaults.gd msec=32
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_obstacle_data.gd msec=63
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_simulation_defaults.gd msec=42
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_collision_display.gd msec=413
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_state_readout.gd msec=165
TEST_SUITE res://tests/environment/test_corridor_tiers.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_corridor_tiers.gd msec=132
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_course_visuals.gd msec=146
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_boost.gd msec=122
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_caps_ledger.gd msec=119
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_combo.gd msec=94
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_crash.gd msec=673
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=1221
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_state.gd msec=162
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=175
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=690
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=360
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=353
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_recovery_with_flow.gd msec=732
TEST_SUITE res://tests/flow/test_skill_guard_boost.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=641
TEST_SUITE res://tests/flow/test_skill_guard_fuzz.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_fuzz.gd msec=381
TEST_SUITE res://tests/flow/test_skill_guard_repeat.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_repeat.gd msec=1140
TEST_SUITE res://tests/flow/test_skill_guard_spam.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=756
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=468
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_opportunities.gd msec=74
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skilled_vs_safe.gd msec=937
TEST_SUITE res://tests/flow/test_trick_landing.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_trick_landing.gd msec=936
TEST_SUITE res://tests/harness/test_runner.gd tests=28 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_runner.gd msec=321
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_suite_checks.gd msec=11
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_template.gd msec=8
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=3042
TEST_SUITE res://tests/input/test_input_contexts.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_input_contexts.gd msec=7
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_race_input_sampler.gd msec=20
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_collision_proxy.gd msec=10
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_free_run.gd msec=1124
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_ground_profile.gd msec=36
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_field.gd msec=1960
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_run.gd msec=1756
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_jump.gd msec=58
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change.gd msec=393
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change_hits.gd msec=101
TEST_SUITE res://tests/movement/test_launch_ramp.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_launch_ramp.gd msec=259
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_motion_state_bytes.gd msec=106
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_config.gd msec=10
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_params.gd msec=6
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_no_tunnelling.gd msec=5191
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_press_semantics.gd msec=141
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_recovery.gd msec=2911
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide.gd msec=71
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide_volume.gd msec=83
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_speed.gd msec=266
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_sweep_cases.gd msec=51
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_original_files.gd msec=2
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_project_settings.gd msec=13
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=1510
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_course.gd msec=72
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=2965
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_event_bus.gd msec=35
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_events.gd msec=467
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_progress.gd msec=2152
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=2034
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=5474
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_placeholder_racer_asset.gd msec=15
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_clip_selector.gd msec=308
RACER_EFFECTS_CAPS seconds=60.00 frames=3600 most={ &"sparks": 19, &"pips": 3, &"trail": 20, &"accent": 13 } caps={ &"sparks": 24, &"pips": 3, &"trail": 20, &"accent": 20 } frames_shown={ &"sparks": 473, &"pips": 318, &"trail": 1500, &"accent": 47 } tiers=[0, 1, 2]
RACER_EFFECTS_BORN_WRITES overdrive=94 total=124
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_effects.gd msec=313
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_stand_in.gd msec=13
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
TEST_SUITE_TIME res://tests/racers/test_racer_visual.gd msec=37
FLOW_HUD_ASSIGNMENTS frames=600 ticks=500 { &"row_name": 4, &"row_color": 4, &"row_local": 4, &"rank_ordinal": 1, &"rank_of": 1, &"row_visible": 1, &"row_number": 1, &"row_order": 1, &"race": 1, &"time": 400, &"progress": 400, &"speed": 66, &"countdown": 2, &"end_title": 1, &"end_time": 1, &"flow_value": 10, &"flow_status": 9, &"flow_combo": 10, &"callout": 14, &"flow_segments": 9, &"flow_tier": 5, &"flow_accent": 3 }
FLOW_HUD_WIDEST width=500.0 limit=512 texts=["FLOW", "×5", "100 / 100", "OVERDRIVE READY", "COMBO 199"]
TEST_SUITE res://tests/ui/test_flow_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_flow_hud.gd msec=165
TEST_SUITE res://tests/ui/test_flow_view_model.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_flow_view_model.gd msec=36
TEST_SUITE res://tests/ui/test_hud_feedback.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_hud_feedback.gd msec=215
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_hud_view_model.gd msec=4
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_race_hud.gd msec=203
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_ui_theme.gd msec=24
TESTS_SLOWEST rank=1 msec=5474 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5191 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3042 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2965 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2911 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2152 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2034 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1960 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1756 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1510 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=60209 since_engine_start_msec=60400
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

Exit 0. `TESTS_DURATION run_msec=60209` is **0.209 s over the 60 s that `docs/TESTING_GUIDE.md` section 1 sets for the
default run (KI-066)**. The command exits 0 and no test failed: the runner does not enforce the limit. The first run of
this task in session 1 read `run_msec=59754` (no file; recorded in the handover of session 1), a third run (section
8.1) `run_msec=59766`. The three `ERROR:` blocks are probes that tests provoke on purpose (a test of the error log
twice, a test of the missing model scene once); the engine warnings count is 0.

## 4. `tools/dev/godot --headless -- --smoke-frames=120` (exit 0)

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

## 5. Ten finishes: `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/02-status-docs/finish_runs.jsonl` (exit 0)

The ten `FINISH_RUN` lines are in `finish_runs.jsonl` of this folder (each line is the same text as printed). Their
shared fields: `course` greybox_01, `tick_rate` 60, `base_speed_mps` 12.0, `start_tick` 180, `finish_tick` 3794,
`finish_fraction` 0.537312303970785, `race_seconds` 60.242288538399514, `checkpoints` 3, `hits` 0, `falls` 0,
`recoveries` 0, `stalled_ticks` 0, `overlap_ticks` 0, `engine_errors` 0, `hash_samples` 64, `hashes_equal` true,
`problems` [], `clean` true. They differ only in `script` (clean_01 to clean_10), `seed` (20261201 to 20261210),
`final_hash` and `samples_hash`. Printed `final_hash` values: 5bf99f830121033b, 1d14a8b930b40b5e, 16afa0d14374fc52,
389a67b085e59260, 6ff6a463f83d12d7, 15c248c7cb67aeca, 0c62edef116b2367, 72531e7715607686, 1dc35ee440c8a2f8,
013ab044684fedc8. The last line:

```
FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/02-status-docs/finish_runs.jsonl
```

## 6. Skill guards (G1): `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-status-docs/skill_guards.jsonl` (exit 0)

```
SKILL_GUARDS_SUMMARY {"by_scenario":{"e1_weave":8,"e1_weave_e_held":8,"e2_boost_every_tick":8,"e2_boost_seeded":8,"e2_e_every_tick":8,"e2_e_seeded":8,"e2_jump_context_every_tick":8,"e2_jump_context_seeded":8,"e2_jump_every_tick":8,"e2_jump_seeded":8,"e2_launch_jump_context_every_tick":8,"e2_launch_jump_context_every_tick_from_take_off":8,"e2_launch_jump_context_seeded":8,"e2_launch_jump_every_tick":8,"e2_slide_every_tick":8,"e2_slide_seeded":8,"e3_repeat_after_recovery":8,"e3_replay_after_restore":8,"e4_clear_random":8,"e4_course_random":48,"e4_course_random_flow_only":48,"e5_boost_at_0":8,"e5_boost_at_39":8,"e5_empty_chain":8,"e5_empty_chain_after_weave":8,"e5_second_cashout":8,"e5_second_cashout_flow_only":8,"g3_recovery_script":8},"e4_clear_sequences_per_rate":{"120":2000,"60":2000},"e4_course_runs":96,"failed":0,"inject":"","lines":304,"msec":79934,"passed":304,"seed":20261226,"summary":"skill_guards","verdict":"pass"}
```

(The 304 lines are in `skill_guards.jsonl`. The 28 scenario counts above sum to 304.)

## 7. Skill comparison (G2): `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/02-status-docs/skill_comparison.jsonl` (exit 0)

The line `SKILL_COMPARISON` is in `skill_comparison.jsonl` (long; its decisive fields): `g2_pass` true, `g2_problems` [],
`same_as_committed` true, `met` true; at 60 ticks per second `improvement_percent` 9.731716703021288, `in_band` true
(band 5.0 to 12.0), `safe_finish_tick` 3794, `skilled_finish_tick` 3442, `safe_seconds` 60.242288538399514,
`skilled_seconds` 54.37967968242581; at 120: `improvement_percent` 9.727692075103645, `safe_finish_tick` 7589,
`skilled_finish_tick` 6885; skilled: `boosts` 19, `cashouts` 10, `combo_max` 22, `flow_granted` 775, `flow_spent` 760,
`effective_speed_mps` 14.400000000000546, `clean` true; safe: `flow_granted` 0, `boosts` 0, `clean` true. The last line:

```
SKILL_COMPARISON_SUMMARY {"arguments":["--out=res://development/autonomy/evidence/02-status-docs/skill_comparison.jsonl"],"configurations":["baseline"],"exit_code":0,"experiment":0,"failed":0,"lines":9,"msec":1932,"passed":1,"summary":"skill_comparison","verdict":"pass"}
```

## 8. The commands of README.md, each once

| # | Command | Run | Result |
|---|---|---|---|
| 8.1 | `tools/dev/run_tests -- --filter=tests/project` | session 2 | Exit 0. `TESTS_DURATION run_msec=6456 since_engine_start_msec=6645`, `TESTS_INFO passed=10 skipped=0 engine_warnings=0 filter=tests/project`, `TESTS_SUMMARY suites=2 tests=10 failed=0`. **Before it, `tools/dev/run_tests --filter=tests/project` (without the `--`) was run by mistake: the wrapper passed no filter and ran the whole suite, exit 0, `TESTS_DURATION run_msec=59766`, `TESTS_SUMMARY suites=118 tests=868 failed=0`, `filter=<none>`. That is the third whole run of this task.** |
| 8.2 | `tools/dev/godot --resolution 1920x1080 --quit-after 300` (desktop) | session 2 | Exit 0. `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti` and `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=greybox_01` |
| 8.3 | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` (desktop) | session 1, not re-run | Exit 0. `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none` |
| 8.4 | `tools/dev/godot --headless -- --run=race --script-runs=1 --out=res://development/autonomy/evidence/02-status-docs/race.jsonl` | session 1, not re-run | Exit 0; `RACE_RUNS_SUMMARY races=1 clean=1`; `SD2/race.jsonl` holds one run: `clean` true, finish tick 3794, wall time 63.24 s |
| 8.5 | The race capture of README (desktop) | session 1, not re-run | Exit 0. `RACE_CAPTURE_RESULT shots=12 saved=12 failed_checks=0`; the 12 images are in `SD2/captures/` |
| 8.6 | The FLOW capture of README (desktop) | session 1, not re-run | Exit 0. `FLOW_CAPTURE_RESULT shots=15 comparisons=6 saved=21 of=21 failed_checks=0`; images in `SD2/flow_captures/` and `SD2/flow_comparisons/`; log `SD2/flow_capture.log` |
| 8.7 | The smoke benchmark `stress_representative` of README (desktop), then its comparison with `resources/benchmark/budget_phase01_stress_corridor.json` | session 1, not re-run | The run: `BENCH_RESULT valid=true p99_ms=2.803 draw_calls=265 hash=9ce9234277b4`, out `SD2/stress.json`. The comparison: **exit 1, `BENCH_BUDGET_BREACH limits=17 breaches=2`** (`memory.video_bytes.max` 394297344 against 394166272; `nodes.count.max` 507 against 482; KI-069) |
| 8.8 | The smoke benchmark `stress_flow` of README (desktop), then its comparison with the same budget file | session 1, not re-run | The run: `BENCH_RESULT valid=true p99_ms=3.207 draw_calls=279` (maximum 304) `hash=9ce9234277b4`, out `SD2/stress_flow.json`. The comparison: **exit 1, `BENCH_BUDGET_BREACH limits=17 breaches=8`** (draw calls mean 279 over 267 and maximum 304 over 285, objects mean 404 over 346, distinct materials 79 over 55, mesh surfaces 304 over 268, texture bytes 311001088 over 310738944, video bytes 403079168 over 394166272, nodes 556 over 482; KI-069) |
| 8.9 | The benchmark of the greybox corridor of Phase 00: `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=status-docs-smoke --out=res://development/autonomy/evidence/02-status-docs/greybox.json` (desktop) | session 2 | Exit 0. `BENCH_RESULT valid=true label=status-docs-smoke preset=representative layers=track,facades,crowd,skyline,train,racers,fx density=1.0 quality=high render_scale=1.0 run_kind=warm renderer=forward_plus/d3d12 viewport=1920x1080 frames=13974 mean_ms=1.4312 median_ms=1.388 p95_ms=1.696 p99_ms=2.076 max_ms=3.207 low1_fps=430.16 hitch33=0 hitch50=0 cpu_ms=0.5047 gpu_ms=0.8064 draw_calls=308.0 primitives=58874.0 hash=d95c160cd165`; out `SD2/greybox.json`. A smoke run on the editor binary; it is not compared with a budget by this task |
| 8.10 | The rendered ten-finish, guard, comparison and ten-finish commands of README | sessions 1 and 2 | Section 9 (rendered, session 1) and sections 5, 6 and 7 (session 2) |

The two benchmark runs are smoke runs on the editor binary, not a reported configuration of
`docs/PERFORMANCE_REPORT.md`; nothing is claimed from them beyond the numbers printed. Commands marked "desktop"
need an unlocked desktop; the desktop was unlocked in session 1.

## 9. Ten finishes, rendered (desktop; session 1, not re-run): `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/02-status-docs/rendered_finish_runs.jsonl`

Exit 0. `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=253 nodes_most=253 node_growth=0
max_ticks_in_frame=4 dropped_ticks=0 time_scale=1.0 display=Windows`. The lines are in `SD2/rendered_finish_runs.jsonl`.

## 10. Guard control: `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-status-docs/skill_guards_injected.jsonl --inject=paid_weave` (exit 1, as it must)

```
SKILL_GUARDS_FAIL {"attempts":0,"bound":0,"chain":0,"charge":0,"combo":1,"combo_steps":1,"course":"open_fixture","facts":{},"flow_granted":15,"grants":1,"harms":0,"landings":0,"lane_changes":60,"ledger":1,"meter":15,"perfect":0,"placements":0,"presses":60,"qualified":0,"rate":60,"reasons":{"granted/paid":1},"records":1,"scenario":"e1_weave_paid_injected","seconds":10.0,"seeds":[20261226],"speed":12.0,"ticks":600,"tricks":0,"verdict":"fail: flow_granted=15, grants=1, combo_steps=1, meter=15, combo=1, ledger=1"}
SKILL_GUARDS_SUMMARY {"by_scenario":{... the 28 scenarios of section 6 and "e1_weave_paid_injected":1 ...},"e4_clear_sequences_per_rate":{"120":2000,"60":2000},"e4_course_runs":96,"failed":1,"inject":"paid_weave","lines":305,"msec":79657,"passed":304,"seed":20261226,"summary":"skill_guards","verdict":"fail"}
```

(The scenario list of the summary is abbreviated here by the author of this file; the file
`skill_guards_injected.jsonl` has the full lines.)

## 11. Scope check: `git diff --stat` (taken after the last document edit, before the final import and tests)

```
 README.md                          |  64 +++++----
 development/autonomy/HANDOVER.md   |   2 +-
 development/autonomy/RUN_LOG.jsonl |   9 ++
 development/autonomy/tasks.json    | 152 ++++++++++++++++++++-
 docs/DEVELOPMENT_ROADMAP.md        |  20 +--
 docs/DEVELOPMENT_STATUS.md         | 204 +++++++++++++++++++++++++---
 docs/GAME_DESIGN.md                | 266 ++++++++++++++++++++++++++++++++-----
 docs/KNOWN_ISSUES.md               |  57 +++++++-
 8 files changed, 684 insertions(+), 90 deletions(-)
```

The five documents of this task (`README.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/DEVELOPMENT_STATUS.md`,
`docs/GAME_DESIGN.md`, `docs/KNOWN_ISSUES.md`) are in the permitted scope. The three files under
`development/autonomy/` (`HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`) are the supervisor's ledger, not written by this
task. No file of `scripts/`, `scenes/`, `resources/`, `tests/` or `assets/`, no `docs/TECHNICAL_PLAN.md`, no
`docs/PERFORMANCE_REPORT.md` and no `docs/PERFORMANCE_BUDGETS.md` is changed. The untracked files are this task's
evidence folder and its handover (section 13).

## 12. FINAL `tools/dev/import` and `tools/dev/run_tests`, after the last edit of a document (both exit 0)

`tools/dev/import`: the same output as section 2 (`first_scan_filesystem` and `loading_editor_layout` reached
`DONE`; exit 0; no `SCRIPT ERROR:` and no `Parse Error:` line).

`tools/dev/run_tests`:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_game_manager.gd msec=1218
TEST_SUITE res://tests/app/test_race_screen.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_race_screen.gd msec=937
ERROR: probe error of the error log test
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:201)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
ERROR: probe error after the log was removed
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal (res://tests/app/test_scripted_race_runs.gd:209)
       [1] _drive_case (res://tests/harness/runner.gd:235)
       [2] _run_case (res://tests/harness/runner.gd:204)
       [3] _run_suite (res://tests/harness/runner.gd:134)
       [4] run (res://tests/harness/runner.gd:64)
       [5] _run_suite (res://tests/harness/runner.gd:152)
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_scripted_race_runs.gd msec=627
KI_056_LANE_FRAMES lane_changes=32 seen_at_once=18 one_frame_later=14 by_sequence={ "60 Hz, 1/60 s": 4, "60 Hz, 1/120 s": 4, "60 Hz, 1/165 s": 0, "60 Hz, irregular": 0, "120 Hz, 1/60 s": 2, "120 Hz, 1/120 s": 4, "120 Hz, 1/165 s": 0, "120 Hz, irregular": 0 }
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_simulation_driver.gd msec=544
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_user_args.gd msec=19
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_architecture_scan.gd msec=192
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_interface_document.gd msec=87
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_layer_rules.gd msec=1134
TEST_SUITE res://tests/audio/test_audio_cues.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/audio/test_audio_cues.gd msec=457
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_args.gd msec=40
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase01.gd msec=79
TEST_SUITE res://tests/benchmark/test_bench_budget_phase02.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_budget_phase02.gd msec=15
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_corridor.gd msec=750
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_export.gd msec=14
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_flow_corridor.gd msec=351
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_races.gd msec=45
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_result.gd msec=605
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stats.gd msec=33
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_stress_corridor.gd msec=1163
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_bench_tools.gd msec=205
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_args.gd msec=26
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_probe.gd msec=136
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/benchmark/test_latency_stats.gd msec=21
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE_TIME res://tests/boot/test_boot_scene.gd msec=278
TEST_SUITE res://tests/camera/test_boost_view.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_boost_view.gd msec=485
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_camera_avoidance.gd msec=378
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_follow_camera_model.gd msec=96
TEST_SUITE res://tests/camera/test_launch_view.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_launch_view.gd msec=164
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/camera/test_stable_view.gd msec=880
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_camera_capture.gd msec=1406
TEST_SUITE res://tests/capture/test_flow_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_flow_capture.gd msec=186
TEST_SUITE res://tests/capture/test_hud_capture.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_hud_capture.gd msec=330
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_race_capture.gd msec=1375
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/capture/test_racer_capture.gd msec=193
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_canonical_bytes.gd msec=37
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_input_frame.gd msec=12
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_match_request.gd msec=27
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_race_event.gd msec=38
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_random_streams.gd msec=58
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_sim_hash.gd msec=46
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_simulation_config.gd msec=13
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/core/test_skill_action_id.gd msec=48
TEST_SUITE res://tests/data/test_audio_cue_defaults.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_audio_cue_defaults.gd msec=39
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_camera_defaults.gd msec=66
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_course_data.gd msec=64
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=11 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_flow_defaults.gd msec=59
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_movement_defaults.gd msec=36
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_obstacle_data.gd msec=62
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_simulation_defaults.gd msec=43
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_collision_display.gd msec=442
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/debug/test_state_readout.gd msec=169
TEST_SUITE res://tests/environment/test_corridor_tiers.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_corridor_tiers.gd msec=133
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/environment/test_course_visuals.gd msec=145
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_boost.gd msec=126
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_caps_ledger.gd msec=107
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_combo.gd msec=99
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_crash.gd msec=699
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=1211
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_state.gd msec=145
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=181
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=647
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=357
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=371
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_recovery_with_flow.gd msec=735
TEST_SUITE res://tests/flow/test_skill_guard_boost.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=622
TEST_SUITE res://tests/flow/test_skill_guard_fuzz.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_fuzz.gd msec=385
TEST_SUITE res://tests/flow/test_skill_guard_repeat.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_repeat.gd msec=1159
TEST_SUITE res://tests/flow/test_skill_guard_spam.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=779
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=474
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_opportunities.gd msec=72
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skilled_vs_safe.gd msec=928
TEST_SUITE res://tests/flow/test_trick_landing.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_trick_landing.gd msec=947
TEST_SUITE res://tests/harness/test_runner.gd tests=28 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_runner.gd msec=321
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_suite_checks.gd msec=10
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/harness/test_template.gd msec=7
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=3057
TEST_SUITE res://tests/input/test_input_contexts.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_input_contexts.gd msec=7
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/input/test_race_input_sampler.gd msec=23
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_collision_proxy.gd msec=11
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_free_run.gd msec=1125
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_ground_profile.gd msec=41
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_field.gd msec=2030
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_hazard_run.gd msec=1731
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_jump.gd msec=53
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change.gd msec=261
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_lane_change_hits.gd msec=93
TEST_SUITE res://tests/movement/test_launch_ramp.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_launch_ramp.gd msec=269
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_motion_state_bytes.gd msec=118
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_config.gd msec=13
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_movement_params.gd msec=5
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_no_tunnelling.gd msec=4915
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_press_semantics.gd msec=125
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_recovery.gd msec=2931
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide.gd msec=73
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_slide_volume.gd msec=83
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_speed.gd msec=252
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/movement/test_sweep_cases.gd msec=47
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_original_files.gd msec=2
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/project/test_project_settings.gd msec=11
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_course_safe_options.gd msec=1513
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_course.gd msec=76
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=2936
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_event_bus.gd msec=40
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_events.gd msec=479
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_progress.gd msec=2086
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=2049
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=5466
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_placeholder_racer_asset.gd msec=15
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_clip_selector.gd msec=314
RACER_EFFECTS_CAPS seconds=60.00 frames=3600 most={ &"sparks": 19, &"pips": 3, &"trail": 20, &"accent": 13 } caps={ &"sparks": 24, &"pips": 3, &"trail": 20, &"accent": 20 } frames_shown={ &"sparks": 473, &"pips": 318, &"trail": 1500, &"accent": 47 } tiers=[0, 1, 2]
RACER_EFFECTS_BORN_WRITES overdrive=94 total=124
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/racers/test_racer_effects.gd msec=286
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
TEST_SUITE_TIME res://tests/racers/test_racer_visual.gd msec=39
FLOW_HUD_ASSIGNMENTS frames=600 ticks=500 { &"row_name": 4, &"row_color": 4, &"row_local": 4, &"rank_ordinal": 1, &"rank_of": 1, &"row_visible": 1, &"row_number": 1, &"row_order": 1, &"race": 1, &"time": 400, &"progress": 400, &"speed": 66, &"countdown": 2, &"end_title": 1, &"end_time": 1, &"flow_value": 10, &"flow_status": 9, &"flow_combo": 10, &"callout": 14, &"flow_segments": 9, &"flow_tier": 5, &"flow_accent": 3 }
FLOW_HUD_WIDEST width=500.0 limit=512 texts=["FLOW", "×5", "100 / 100", "OVERDRIVE READY", "COMBO 199"]
TEST_SUITE res://tests/ui/test_flow_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_flow_hud.gd msec=165
TEST_SUITE res://tests/ui/test_flow_view_model.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_flow_view_model.gd msec=41
TEST_SUITE res://tests/ui/test_hud_feedback.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_hud_feedback.gd msec=215
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_hud_view_model.gd msec=5
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_race_hud.gd msec=223
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/ui/test_ui_theme.gd msec=24
TESTS_SLOWEST rank=1 msec=5466 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4915 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3057 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2936 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2931 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2086 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2049 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=2030 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1731 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1513 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59868 since_engine_start_msec=60065
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

Exit 0. `run_msec=59868`: 0.132 s under the 60 s of the time rule. This is the fourth run of this task; the four
`run_msec` values (59754, 60209, 59766, 59868) straddle the limit (KI-066). No `SCRIPT ERROR:` and no `Parse Error:` line.

## 13. State of the tree at the end

```
$ git rev-parse HEAD
10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3

$ git status --short
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/GAME_DESIGN.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/02-status-docs/
?? development/autonomy/handovers/02-status-docs.md

$ git diff --stat
(the same eight files and 684 insertions, 90 deletions as in section 11)
```

HEAD did not move: the task commits nothing (only the supervisor commits). Of the run times of the default test run
in this task, `run_msec` was 59754 (session 1), 60209 (section 3), 59766 (section 8.1) and **59868 (section 12, the run
after the last edit of a document)**.
