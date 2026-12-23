# Commands of task 01-sim-core-movement

Every command was run from the repository root, each as its own call. The output is what the command printed.
Where lines are left out, the text says so. Colour escape codes of the import output are removed.

## Session 1 (2026-12-23, HEAD `b71c817`): status partial

Session 1 wrote the nine scripts of `scripts/core`, the five scripts of `scripts/movement` and the two data
files of `resources/movement`. **It wrote no test of them.** The two runs below show only that the project
imports and that the existing 142 tests still pass with the new scripts in the tree; the hygiene suite loads
every script, so the fourteen new scripts compile under the typing rule. No behaviour of the new code is
verified yet.

### 1.1 `tools/dev/import`

Exit status 0 (the tool reported no non-zero status). No `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line.
The three progress blocks `first_scan_filesystem`, `update_scripts_classes` and `loading_editor_layout` each
ended with `[ DONE ]`. The middle block, complete:

```
[   0% ] update_scripts_classes | Started Registering global classes... (14 steps)
[   0% ] update_scripts_classes | CanonicalReader
[   6% ] update_scripts_classes | CanonicalWriter
[  13% ] update_scripts_classes | InputFrame
[  20% ] update_scripts_classes | MatchRequest
[  26% ] update_scripts_classes | RaceEvent
[  33% ] update_scripts_classes | RandomStreams
[  40% ] update_scripts_classes | SimulationConfig
[  46% ] update_scripts_classes | SimHash
[  53% ] update_scripts_classes | SkillActionId
[  60% ] update_scripts_classes | GroundProfile
[  66% ] update_scripts_classes | MotionState
[  73% ] update_scripts_classes | MovementConfig
[  80% ] update_scripts_classes | MovementIntegrator
[  86% ] update_scripts_classes | MovementParams
[ DONE ] update_scripts_classes
```

The first line of the output was `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`.

### 1.2 `tools/dev/run_tests`

Exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2294 since_engine_start_msec=2508
TESTS_INFO passed=142 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=14 tests=142 failed=0
```

### 1.3 `git status --short --untracked-files=all`

Exit status 0. Three modified ledgers of the supervisor (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`,
`tasks.json`), and as new files: this task's handover; `resources/movement/movement_config.tres` and
`simulation_config.tres`; under `scripts/core` the nine scripts `canonical_reader.gd`, `canonical_writer.gd`,
`input_frame.gd`, `match_request.gd`, `race_event.gd`, `random_streams.gd`, `sim_hash.gd`,
`simulation_config.gd`, `skill_action_id.gd`, each with the `.gd.uid` file that the import wrote; under
`scripts/movement` the five scripts `ground_profile.gd`, `motion_state.gd`, `movement_config.gd`,
`movement_integrator.gd`, `movement_params.gd`, each with its `.gd.uid` file. Nothing else. (This file was
written after the command.)

## Not done in session 1

No suite under `tests/core`, `tests/movement`, `tests/data` or `tests/architecture`; no pinned hash; no
document edited (`docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md`, `docs/KNOWN_ISSUES.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/TESTING_GUIDE.md`). No acceptance criterion of the task is met yet.
