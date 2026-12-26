# Task 02-flow-audio-cues: commands and outputs

All commands were run from the repository root on the reference PC by the worker of task `02-flow-audio-cues`
(session 1, 2026-12-26), repository HEAD `a23db224b7b5` on `dev/fourward-autonomy` with the uncommitted changes of
this task. Each section gives the exact command and its real output (shortened only where marked).

## 1. Before the first change

### 1.1 `tools/dev/import`

Exit code 0. Output (complete; colour codes removed):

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

### 1.2 `tools/dev/run_tests` (the time rule: `run_msec` before the task)

Exit code 0. The 114 `TEST_SUITE` / `TEST_SUITE_TIME` pairs are omitted here (every suite `failed=0 skipped=0`); the
two expected `ERROR:` blocks were the probe errors of `tests/app/test_scripted_race_runs.gd` and the missing model
of `tests/racers/test_racer_visual.gd` (both taken by their tests). The last lines, verbatim:

```
TESTS_SLOWEST rank=1 msec=5447 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4885 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2905 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2888 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=5 msec=2883 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2047 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2031 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1937 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1730 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1502 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=15 included=0
TESTS_DURATION run_msec=58695 since_engine_start_msec=58891
TESTS_INFO passed=847 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=114 tests=847 failed=0
```

Suite times of the suites this task touches, from the same run: `tests/app/test_game_manager.gd` 1041 ms,
`tests/app/test_race_screen.gd` 944 ms, `tests/app/test_scripted_race_runs.gd` 625 ms,
`tests/architecture/test_architecture_scan.gd` 188 ms, `tests/architecture/test_layer_rules.gd` 951 ms.

**Before the task the default run takes 58.7 s of its 60 s**: about 1.3 s are left for this task.

## 2. Session 1, after the first code (scripts/audio, the data file, the race screen, the architecture suite)

### 2.1 `tools/dev/import`

Exit code 0; the import registered the new classes (`update_scripts_classes`: RaceScreen, ScriptedRaceRuns,
AudioCue, AudioCueBank, AudioCueRouter, AudioCueSet, AudioCueSynth, AudioManager, AudioVoicePool). No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 2.2 `tools/dev/run_tests -- --filter=tests/hygiene`

First run: exit code 1, two lines over 100 columns:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/audio/audio_cue.gd:11 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/audio/audio_cue_synth.gd:25 has 101 columns (limit 100, a tab counts as 4)
TESTS_SUMMARY suites=1 tests=7 failed=1
```

Second run after the first fix: exit code 1, `res://scripts/audio/audio_cue.gd:11 has 104 columns`. Third run after
wrapping that line: exit code 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=3240
TESTS_DURATION run_msec=7708 since_engine_start_msec=7910
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

The full default run was not repeated in session 1 (the session ended at the context limit).
