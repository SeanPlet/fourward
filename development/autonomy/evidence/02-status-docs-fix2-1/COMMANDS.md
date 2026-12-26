# Commands of task 02-status-docs-fix2-1 (repair of REV-02-status-docs-2)

Run from the repository root on 2026-12-27, HEAD `10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3` (branch
`dev/fourward-autonomy`), session 1. FX = this folder (`development/autonomy/evidence/02-status-docs-fix2-1/`).
The task changes documents and evidence only: no file of `scripts/`, `scenes/`, `resources/`, `tests/` or `assets/`.
The working tree holds the uncommitted documents of the lineage `02-status-docs` (the diff against HEAD is the
population of the coverage tool, section 9).

## 1. Ten finishes (exit 0)

`tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/02-status-docs-fix2-1/finish_runs.jsonl`

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

FINISH_RUN {"script":"clean_01","course":"greybox_01","seed":20261201,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"5bf99f830121033b","samples_hash":"632435e182139ce6","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_02","course":"greybox_01","seed":20261202,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"1d14a8b930b40b5e","samples_hash":"50ee03286a1e098f","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_03","course":"greybox_01","seed":20261203,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"16afa0d14374fc52","samples_hash":"78c45a4560767548","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_04","course":"greybox_01","seed":20261204,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"389a67b085e59260","samples_hash":"13b8f8e64b2ecfef","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_05","course":"greybox_01","seed":20261205,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"6ff6a463f83d12d7","samples_hash":"31ec18b6cf7f7958","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_06","course":"greybox_01","seed":20261206,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"15c248c7cb67aeca","samples_hash":"616b60cd029e7cbb","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_07","course":"greybox_01","seed":20261207,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"0c62edef116b2367","samples_hash":"69231bb0c3d9790b","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_08","course":"greybox_01","seed":20261208,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"72531e7715607686","samples_hash":"7744ecb18d7c6c4b","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_09","course":"greybox_01","seed":20261209,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"1dc35ee440c8a2f8","samples_hash":"04d3f388de70231a","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUN {"script":"clean_10","course":"greybox_01","seed":20261210,"tick_rate":60,"base_speed_mps":12.0,"start_tick":180,"finish_tick":3794,"finish_fraction":0.537312303970785,"race_seconds":60.242288538399514,"checkpoints":3,"hits":0,"falls":0,"recoveries":0,"stalled_ticks":0,"overlap_ticks":0,"engine_errors":0,"hash_samples":64,"final_hash":"013ab044684fedc8","samples_hash":"5f4913d5c2e7362a","hashes_equal":true,"problems":[],"clean":true}
FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/02-status-docs-fix2-1/finish_runs.jsonl
```

`FX/finish_runs.jsonl` was written by the tool: ten clean finishes, each at tick 3794.

## 2. Skill guards, gate G1 (exit 0)

`tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-status-docs-fix2-1/skill_guards.jsonl`

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SKILL_GUARDS_SUMMARY {"by_scenario":{"e1_weave":8,"e1_weave_e_held":8,"e2_boost_every_tick":8,"e2_boost_seeded":8,"e2_e_every_tick":8,"e2_e_seeded":8,"e2_jump_context_every_tick":8,"e2_jump_context_seeded":8,"e2_jump_every_tick":8,"e2_jump_seeded":8,"e2_launch_jump_context_every_tick":8,"e2_launch_jump_context_every_tick_from_take_off":8,"e2_launch_jump_context_seeded":8,"e2_launch_jump_every_tick":8,"e2_slide_every_tick":8,"e2_slide_seeded":8,"e3_repeat_after_recovery":8,"e3_replay_after_restore":8,"e4_clear_random":8,"e4_course_random":48,"e4_course_random_flow_only":48,"e5_boost_at_0":8,"e5_boost_at_39":8,"e5_empty_chain":8,"e5_empty_chain_after_weave":8,"e5_second_cashout":8,"e5_second_cashout_flow_only":8,"g3_recovery_script":8},"e4_clear_sequences_per_rate":{"120":2000,"60":2000},"e4_course_runs":96,"failed":0,"inject":"","lines":304,"msec":80082,"passed":304,"seed":20261226,"summary":"skill_guards","verdict":"pass"}
```

`FX/skill_guards.jsonl`: 304 lines, verdict pass (`passed` 304, `failed` 0), `g3_recovery_script` 8 lines, seed 20261226.

## 3. Skill comparison, gate G2 (exit 0)

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/02-status-docs-fix2-1/skill_comparison.jsonl`

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SKILL_COMPARISON {"candidate":"skill_skilled","candidate_entries":59,"candidate_holds":10,"configuration":"baseline","expectation":"g2","experiment":0,"g2_pass":true,"g2_problems":[],"line":"configuration","met":true,"problems":[],"rates":{"120":{"band":[5.0,12.0],"improvement_percent":9.727692075103645,"in_band":true,"safe_finish_fraction":0.0652886996249287,"safe_finish_tick":7589,"safe_seconds":60.24221073916354,"saved_seconds":5.860176759940849,"skilled_finish_fraction":0.8440775067232819,"skilled_finish_tick":6885,"skilled_seconds":54.38203397922269},"60":{"band":[5.0,12.0],"improvement_percent":9.731716703021288,"in_band":true,"safe_finish_fraction":0.537312303970785,"safe_finish_tick":3794,"safe_seconds":60.242288538399514,"saved_seconds":5.862608855973704,"skilled_finish_fraction":0.780780945548513,"skilled_finish_tick":3442,"skilled_seconds":54.37967968242581}},"route":[],"safe":{"120":{"boost_share":0.0,"boosts":0,"cashout_tiers":[],"cashouts":0,"clean":true,"combo_max":0,"effective_speed_mps":12.000000000002728,"falls":0,"final_hash":"4d840a1989cc141a","finish_fraction":0.0652886996249287,"finish_tick":7589,"flow_granted":0,"flow_only_cashouts":0,"flow_spent":0,"hash_digest":"3cc8516ca671f0eb","hits":0,"longest_multiplier_seconds":0.0,"meter_end":0,"mini_turbos":0,"multiplier_share":0.0,"overdrives":0,"perfect":{},"qualified":0,"race_seconds":60.24221073916354,"skids":0},"60":{"boost_share":0.0,"boosts":0,"cashout_tiers":[],"cashouts":0,"clean":true,"combo_max":0,"effective_speed_mps":12.000000000002728,"falls":0,"final_hash":"1eaa28e77639e601","finish_fraction":0.537312303970785,"finish_tick":3794,"flow_granted":0,"flow_only_cashouts":0,"flow_spent":0,"hash_digest":"40c822af366732d6","hits":0,"longest_multiplier_seconds":0.0,"meter_end":0,"mini_turbos":0,"multiplier_share":0.0,"overdrives":0,"perfect":{},"qualified":0,"race_seconds":60.242288538399514,"skids":0}},"same_as_committed":true,"settings":{"name":"baseline"},"skilled":{"120":{"boost_share":0.5197670855041373,"boosts":19,"cashout_tiers":[1,1,1,2,1,1,1,1,1,1],"cashouts":10,"clean":true,"combo_max":22,"effective_speed_mps":14.400000000000546,"falls":0,"final_hash":"4e1006288edd1ca3","finish_fraction":0.8440775067232819,"finish_tick":6885,"flow_granted":775,"flow_only_cashouts":0,"flow_spent":760,"hash_digest":"77cb7067bcdd0ca4","hits":0,"longest_multiplier_seconds":2.2583333333333333,"meter_end":15,"mini_turbos":10,"multiplier_share":0.6019000919399325,"overdrives":0,"perfect":{"perfect_dodge":11,"perfect_landing":1,"perfect_slide":10,"trick":1},"qualified":11,"race_seconds":54.38203397922269,"skids":12},"60":{"boost_share":0.5197670855041373,"boosts":19,"cashout_tiers":[1,1,1,2,1,1,1,1,1,1],"cashouts":10,"clean":true,"combo_max":22,"effective_speed_mps":14.400000000000546,"falls":0,"final_hash":"066966f02f83f9b3","finish_fraction":0.780780945548513,"finish_tick":3442,"flow_granted":775,"flow_only_cashouts":0,"flow_spent":760,"hash_digest":"79a1c8f4388fe996","hits":0,"longest_multiplier_seconds":2.2666666666666666,"meter_end":15,"mini_turbos":10,"multiplier_share":0.6022065583818572,"overdrives":0,"perfect":{"perfect_dodge":11,"perfect_landing":1,"perfect_slide":10,"trick":1},"qualified":11,"race_seconds":54.37967968242581,"skids":12}}}
SKILL_COMPARISON_SUMMARY {"arguments":["--out=res://development/autonomy/evidence/02-status-docs-fix2-1/skill_comparison.jsonl"],"configurations":["baseline"],"exit_code":0,"experiment":0,"failed":0,"lines":9,"msec":1832,"passed":1,"summary":"skill_comparison","verdict":"pass"}
```

`FX/skill_comparison.jsonl`: verdict pass, `g2_pass` true, `same_as_committed` true, 9.7317 % at 60 and 9.7277 % at 120
ticks per second (band 5 to 12 %).

## 4. Boot smoke run (exit 0)

`tools/dev/godot --headless -- --smoke-frames=120`

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

## 5. `tools/dev/import` (exit 0; no `SCRIPT ERROR:` or `Parse Error:` line)

```text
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

(The ANSI colour codes of the original output are left out.)

## 6. `tools/dev/run_tests` (exit 0; no `SCRIPT ERROR:` or `Parse Error:` line)

Run on the tree after the last edit of the five documents (the evidence file `consistency_check.md` and this folder
changed after it; no test reads them). The three `ERROR:` blocks are probes that tests provoke on purpose.

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/app/test_game_manager.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/app/test_race_screen.gd tests=13 failed=0 skipped=0
ERROR: probe error of the error log test      (probe of test_scripted_race_runs.gd:201)
ERROR: probe error after the log was removed  (probe of test_scripted_race_runs.gd:209)
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
KI_056_LANE_FRAMES lane_changes=32 seen_at_once=18 one_frame_later=14 by_sequence={ "60 Hz, 1/60 s": 4, "60 Hz, 1/120 s": 4, "60 Hz, 1/165 s": 0, "60 Hz, irregular": 0, "120 Hz, 1/60 s": 2, "120 Hz, 1/120 s": 4, "120 Hz, 1/165 s": 0, "120 Hz, irregular": 0 }
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/audio/test_audio_cues.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase01.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_budget_phase02.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_flow_corridor.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_races.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stress_corridor.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_args.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_probe.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_latency_stats.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_boost_view.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_follow_camera_model.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_launch_view.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_stable_view.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_flow_capture.gd tests=2 failed=0 skipped=0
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
TEST_SUITE res://tests/data/test_audio_cue_defaults.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/debug/test_collision_display.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/debug/test_state_readout.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/environment/test_corridor_tiers.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/environment/test_course_visuals.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_guard_boost.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_guard_fuzz.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_guard_repeat.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_guard_spam.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_trick_landing.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=28 failed=0 skipped=0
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
TEST_SUITE res://tests/movement/test_launch_ramp.gd tests=6 failed=0 skipped=0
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
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
RACER_EFFECTS_CAPS seconds=60.00 frames=3600 most={ &"sparks": 19, &"pips": 3, &"trail": 20, &"accent": 13 } caps={ &"sparks": 24, &"pips": 3, &"trail": 20, &"accent": 20 } frames_shown={ &"sparks": 473, &"pips": 318, &"trail": 1500, &"accent": 47 } tiers=[0, 1, 2]
RACER_EFFECTS_BORN_WRITES overdrive=94 total=124
TEST_SUITE res://tests/racers/test_racer_effects.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead  (probe of test_racer_visual.gd:141)
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
FLOW_HUD_ASSIGNMENTS frames=600 ticks=500 { ... }   (one line, elided here)
FLOW_HUD_WIDEST width=500.0 limit=512 texts=["FLOW", "×5", "100 / 100", "OVERDRIVE READY", "COMBO 199"]
TEST_SUITE res://tests/ui/test_flow_hud.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_flow_view_model.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_hud_feedback.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_hud_view_model.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_race_hud.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/ui/test_ui_theme.gd tests=5 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=5342 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4997 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3032 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2951 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2876 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2117 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2044 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1963 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1720 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1495 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59160 since_engine_start_msec=59350
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

Honesty note: the `TEST_SUITE_TIME` lines, the stack traces of the three probe `ERROR:` blocks and the one long
`FLOW_HUD_ASSIGNMENTS` line were shortened in this copy (marked). The full output was printed to the session; every
`TEST_SUITE`, `TESTS_*` and `RACER_EFFECTS_*` line is as printed. `run_msec=59160` is the fifth value of the default
run (earlier: 59754, 60209, 59766, 59868 in `02-status-docs`; 59910 in `02-status-docs-fix1-2`; KI-066 stays OPEN: the
run time varies by more than the margin of the limit).

## 7. Final state of the tree

```text
git rev-parse HEAD
10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3
```

`git status --short`: see section 10 (taken after the last edit).

## 8. Content check of the sources of the coverage index (session 2)

The tool checks that a cited file exists; it does not read the claim. Claims of the sources that this session checked
against the primary file:

- STATUS G1 "at 12 and 18 m/s ... 5 s sequences": `tests/flow/guard_kit.gd:19` `const SPEEDS: PackedFloat64Array = [12.0, 18.0]`;
  `tests/flow/guard_fuzz_kit.gd:22` `const CLEAR_SECONDS: float = 5.0`; `tests/flow/skill_guards.gd:35` `const PAIR_SECONDS: float = 5.0`
  (the first source text cited files that do not hold those values; `sources_ST1.txt` ST:114 was corrected).
- STATUS G6 "nine multimeshes per racer": `scripts/racers/racer_effects.gd:87-108` builds 3 spark + 3 lit pip + 1 unlit pip
  + 1 trail + 1 accent multimeshes (`TIER_COUNT` 3); `development/autonomy/evidence/02-phase02-performance-fix1-2/tables3.md:499`
  "FLOW effects: MultiMeshes ... 36" for four racers (9 x 4). The proposal "as three, 36 to 12" is arithmetic of a
  proposal, not a measurement; `sources_ST1.txt` ST:119 was corrected.
- STATUS review records: the `verdict` and `reviewed_sha` lines of `development/autonomy/reviews/REV-02-*.json` were read:
  `REV-02-powerstep-chain-1` and `REV-02-phase02-performance-1` NEEDS_FIX; `REV-02-phase02-performance-2` PASS with
  `reviewed_sha` `ebbf65c945ea261926bb84b869d82241feec85af`; `-test-time-budget-1`, `-flow-meter-boost-1`,
  `-perfect-dodge-slide-1`, `-powerstep-chain-2`, `-trick-landing-1`, `-trick-landing-2`, `-skill-gate-suites-1`,
  `-skilled-vs-safe-1`, `-flow-hud-feedback-1`, `-flow-audio-cues-1`, `-flow-audio-cues-2` PASS. `sources_ST1.txt` ST:117 names this.
- No STATUS, README, GAME_DESIGN, KNOWN_ISSUES or ROADMAP text was changed in this session (the documents were final after session 1).

## 9. Coverage index runs (session 2)

All commands from the repository root; `FX` = `development/autonomy/evidence/02-status-docs-fix2-1`.

```text
tools/dev/godot --headless -s res://FX/claim_coverage.gd -- --mode=skeleton --diff=res://FX/docs_diff_u0.txt --sources=res://FX/sources_RM_RD.txt,...sources_ST1.txt,...sources_ST2.txt,...sources_GD.txt,...sources_KI.txt --check=res://FX/none.md --out=res://development/autonomy/evidence/02-status-docs/consistency_check.md
SOURCES_PIPE_IN_SOURCE KI:336
SKELETON units=431 rows=162 todo=0 bad_keys=0 diff_stale=0
(exit 0; the line SOURCES_PIPE_IN_SOURCE is a notice of the tool that the source text of KI:336 holds a pipe character, which the tool replaces by "/" in the table cell, `claim_coverage.gd` lines 300-302; the row was written and verified)

tools/dev/godot --headless -s res://FX/claim_coverage.gd -- --mode=verify --diff=res://FX/docs_diff_u0.txt --out=res://FX/verify_4.txt
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
COVERAGE_OK
(exit 0; the same verify after the edits of rows 82 and 86 of consistency_check.md: FX/verify_3.txt before them, FX/verify_4.txt after)

NEGATIVE CONTROL: the same verify against FX/check_minus_row.md (a copy of the consistency check with the row of RM:54 removed)
tools/dev/godot --headless -s res://FX/claim_coverage.gd -- --mode=verify --diff=res://FX/docs_diff_u0.txt --check=res://FX/check_minus_row.md --out=res://FX/verify_control_2.txt
MISSING RM:54
UNITS_PER_DOC RM=39 GD=180 ST=157 KI=45 RD=10
COVERAGE units=431 rows=161 diff_stale=0 missing=1 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=1 dup=0
(exit 1: the tool reports the gap and the Bash tool shows the non-zero exit code; earlier output of the control: FX/verify_control.txt)
```

The fifth value of the default run, `run_msec=59160` (section 6), is not named in the documents: KI-066 names the four
runs of `02-status-docs` (59754, 60209, 59766, 59868) and the 59910 of `02-status-docs-fix1-2`.

## 10. Tree after the last edit (before the final import and test run of section 11)

```text
git status --short
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/QUALITY_ISSUES.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/GAME_DESIGN.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/02-status-docs-fix1-1/
?? development/autonomy/evidence/02-status-docs-fix1-2/
?? development/autonomy/evidence/02-status-docs-fix2-1/
?? development/autonomy/evidence/02-status-docs/
?? development/autonomy/evidence/REV-02-status-docs/
?? development/autonomy/handovers/02-status-docs-fix1-1.md
?? development/autonomy/handovers/02-status-docs-fix1-2.md
?? development/autonomy/handovers/02-status-docs-fix2-1.md
?? development/autonomy/handovers/02-status-docs.md
?? development/autonomy/handovers/REV-02-status-docs.md
?? development/autonomy/reports/DAILY-2026-12-27.md
?? development/autonomy/reviews/REV-02-status-docs-1.json
?? development/autonomy/reviews/REV-02-status-docs-2.json

git diff --stat
 README.md                                |  64 ++-
 development/autonomy/HANDOVER.md         |   8 +-
 development/autonomy/QUALITY_ISSUES.json | 204 +++++++
 development/autonomy/RUN_LOG.jsonl       |  47 ++
 development/autonomy/tasks.json          | 920 ++++++++++++++++++++++++++++++-
 docs/DEVELOPMENT_ROADMAP.md              |  20 +-
 docs/DEVELOPMENT_STATUS.md               | 204 ++++++-
 docs/GAME_DESIGN.md                      | 268 +++++++--
 docs/KNOWN_ISSUES.md                     |  61 +-
 9 files changed, 1699 insertions(+), 97 deletions(-)
```

No file under `scripts/`, `scenes/`, `resources/`, `tests/` or `assets/`, no `docs/TECHNICAL_PLAN.md`, `docs/PERFORMANCE_REPORT.md`
or `docs/PERFORMANCE_BUDGETS.md` is in the list. The ledger files (`HANDOVER.md`, `QUALITY_ISSUES.json`, `RUN_LOG.jsonl`,
`tasks.json`) are written by the supervisor, not by this task.

## 11. Final import and tests of session 2 (after the last edit of any file; exit 0 each, no `SCRIPT ERROR:` or `Parse Error:` line)

`tools/dev/import`: exit 0; the output was the editor start-up progress (`first_scan_filesystem` and `loading_editor_layout`,
both `DONE`), no error line.

`tools/dev/run_tests`: exit 0. The summary lines of the output (the `ERROR:` lines are the push_error probes of
`test_scripted_race_runs.gd` and `test_racer_visual.gd`, which the suites expect; see section 6):

```text
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59401 since_engine_start_msec=59586
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

`run_msec=59401` is the sixth value of the default run of this lineage (section 9 lists the others); it is not named in
the documents. The documents were not edited in this session after the last run of section 6.
