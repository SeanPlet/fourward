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

## 3. Session 2 (2026-12-26): the suites of the task

### 3.1 `tools/dev/import`

Exit code 0; `update_scripts_classes` registered `AudioCue` and `AudioCueSynth` again (two steps). No `SCRIPT ERROR:`
and no `Parse Error:` line.

### 3.2 `tools/dev/run_tests -- --filter=tests/architecture`

Exit code 0 (the R6 scan of `scripts/audio` and its negative fixture
`tests/architecture/fixtures/r6_state_writes/scripts/audio/plays_cues.gd`, findings at lines 9 to 12):

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_architecture_scan.gd msec=191
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_interface_document.gd msec=89
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/architecture/test_layer_rules.gd msec=1034
TESTS_DURATION run_msec=7372 since_engine_start_msec=7564
TESTS_INFO passed=32 skipped=0 engine_warnings=0 filter=tests/architecture
TESTS_SUMMARY suites=3 tests=32 failed=0
```

### 3.3 `tools/dev/run_tests -- --filter=tests/app`

Exit code 0; 5 suites, 50 tests, `failed=0`, `run_msec=8392` (the two `ERROR:` blocks are the probe errors of
`test_scripted_race_runs.gd`). `test_game_manager.gd` took 1223 ms (1041 ms before the task): the first race screen
of the process makes the bank of the cues (section 3.5).

### 3.4 `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (first process)

Exit code 0. The table is copied into `CUES.md` section 2; the last two lines, verbatim:

```
CUE_SET streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a build_usec_1=110216 build_usec_2=119875
CUE_RESULT problems=0
```

### 3.5 The cost of the synthesis

`AudioCueBank.build` at 44 100 Hz: 110 216 and 119 875 microseconds for the 18 streams (section 3.4). It runs once
per process (`AudioCueBank.for_set`), in `RaceScreen._ready`, never during a race. The sample rate of the data stays
44 100 Hz.

### 3.6 `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/audio`

Import: exit code 0 (no `SCRIPT ERROR:`, no `Parse Error:`). The new suite, first run, exit code 0:

```
TEST_SUITE res://tests/audio/test_audio_cues.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/audio/test_audio_cues.gd msec=605
TESTS_DURATION run_msec=6658 since_engine_start_msec=6848
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/audio
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 3.7 `tools/dev/run_tests -- --filter=tests/app/test_race_screen`

Exit code 0, with the audio checks in `test_the_screen_hands_the_feedback_of_phase_02_to_the_camera_and_the_hud`
(the Overdrive cue once, a hit cue for each hit of the racer):

```
TEST_SUITE res://tests/app/test_race_screen.gd tests=13 failed=0 skipped=0
TEST_SUITE_TIME res://tests/app/test_race_screen.gd msec=1087
TESTS_SUMMARY suites=1 tests=13 failed=0
```

### 3.8 `tools/dev/run_tests` (full default run, session 2)

Exit code 1: 115 suites, 855 tests, `failed=1`, `run_msec=58973`. The failure was the column check of
`tests/hygiene/test_scripts.gd` on five lines of the new suite (next section). Lines of the run (shortened; every
other suite `failed=0`):

```
TEST_SUITE_TIME res://tests/app/test_game_manager.gd msec=1210
TEST_SUITE_TIME res://tests/app/test_race_screen.gd msec=910
TEST_SUITE_TIME res://tests/audio/test_audio_cues.gd msec=450
TESTS_LONG held_back=15 included=0
TESTS_DURATION run_msec=58973 since_engine_start_msec=59161
TESTS_INFO passed=854 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=115 tests=855 failed=1
```

### 3.9 `tools/dev/run_tests -- --filter=tests/hygiene`

First run: exit code 1:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/audio/test_audio_cues.gd:71 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/audio/test_audio_cues.gd:125 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/audio/test_audio_cues.gd:210 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/audio/test_audio_cues.gd:250 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/audio/test_audio_cues.gd:286 has 101 columns (limit 100, a tab counts as 4)
TESTS_SUMMARY suites=1 tests=7 failed=1
```

After wrapping the five lines: exit code 0, `TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0`,
`TESTS_SUMMARY suites=1 tests=7 failed=0`.
