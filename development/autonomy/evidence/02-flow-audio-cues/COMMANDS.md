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

## 4. Session 2: the rendered race, the comparison, the second generation and the final tree

### 4.1 `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/02-flow-audio-cues/rendered_finish_runs.jsonl`

Started as a background command on an unlocked desktop, with no other engine process beside it (TESTING_GUIDE 10.2
rule 2); the worker read its whole console output when it ended. Exit code 0. The first lines and the summary,
verbatim (the ten `RACE_RUN` lines are the lines of `rendered_finish_runs.jsonl` in this folder):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

SHELL_READY screen=race mode=scripted debug_tools=loaded tick_rate=60 course=greybox_01
RACE_RUN {"script":"clean_01", ... ,"final_hash":"5bf99f830121033b","samples_hash":"632435e182139ce6","hashes_equal":true,"problems":[],"clean":true,"race_index":1,"frames":10428,"ticks":3795,"max_ticks_in_frame":3,"max_ticks_frame_end_tick":3,"dropped_ticks":0,"frames_drawn":10428,"nodes_at_start":253,"nodes_at_end":253,"viewport":"1920x1080","time_scale":1.0,"display":"Windows","driver":"d3d12","wall_seconds":63.231767,"audio_driver":"WASAPI","audio_cues":0}
...
RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=253 nodes_most=253 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0 display=Windows out=res://development/autonomy/evidence/02-flow-audio-cues/rendered_finish_runs.jsonl
```

**The active audio driver was `WASAPI`** in every line (`audio_driver`, `AudioServer.get_driver_name()`), and
`audio_cues` is 0 in every line: the clean scripts press neither E nor Shift, earn no FLOW and are hit by nothing.
Every race: finish tick 3794, fraction 0.537312303970785, 10428 to 10438 frames, all drawn, 253 nodes at the start and
the end, at most 3 ticks in one frame (race 1 only; that frame ended at tick 3 of the countdown), no dropped tick,
about 63.25 s of wall time.

### 4.2 `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/02-flow-audio-cues/finish_runs.jsonl`

Run after the rendered run had ended. Exit code 0; ten `FINISH_RUN` lines (the lines of `finish_runs.jsonl`), then:

```
FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/02-flow-audio-cues/finish_runs.jsonl
```

### 4.3 `tools/dev/godot --headless -s res://development/autonomy/evidence/02-flow-audio-cues/compare_finish_logs.gd`

Exit code 0. Verbatim (paths shortened in the first two lines only):

```
COMPARE_LOGS rendered=res://development/autonomy/evidence/02-flow-audio-cues/rendered_finish_runs.jsonl lines=10
COMPARE_LOGS headless=res://development/autonomy/evidence/02-flow-audio-cues/finish_runs.jsonl lines=10
COMPARE_LINE 1 script=clean_01 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=5bf99f830121033b samples_hash=632435e182139ce6 clean=true frames=10428 frames_drawn=10428 max_ticks_in_frame=3 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 2 script=clean_02 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=1d14a8b930b40b5e samples_hash=50ee03286a1e098f clean=true frames=10435 frames_drawn=10435 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 3 script=clean_03 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=16afa0d14374fc52 samples_hash=78c45a4560767548 clean=true frames=10435 frames_drawn=10435 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 4 script=clean_04 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=389a67b085e59260 samples_hash=13b8f8e64b2ecfef clean=true frames=10436 frames_drawn=10436 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 5 script=clean_05 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=6ff6a463f83d12d7 samples_hash=31ec18b6cf7f7958 clean=true frames=10438 frames_drawn=10438 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 6 script=clean_06 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=15c248c7cb67aeca samples_hash=616b60cd029e7cbb clean=true frames=10435 frames_drawn=10435 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 7 script=clean_07 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=0c62edef116b2367 samples_hash=69231bb0c3d9790b clean=true frames=10435 frames_drawn=10435 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 8 script=clean_08 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=72531e7715607686 samples_hash=7744ecb18d7c6c4b clean=true frames=10436 frames_drawn=10436 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 9 script=clean_09 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=1dc35ee440c8a2f8 samples_hash=04d3f388de70231a clean=true frames=10435 frames_drawn=10435 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_LINE 10 script=clean_10 headless_keys=22 unequal_keys=0 text_prefix_equal=true finish_tick=3794 finish_fraction=0.53731230397079 final_hash=013ab044684fedc8 samples_hash=5f4913d5c2e7362a clean=true frames=10435 frames_drawn=10435 max_ticks_in_frame=1 dropped_ticks=0 nodes=253/253 audio_driver=WASAPI audio_cues=0.0 added_problems=0 ok
COMPARE_RESULT lines=10 equal_lines=10 problems=0 node_counts=[253] most_ticks_in_one_frame=3 audio_drivers=["WASAPI"]
```

The rendered hashes equal the headless ones in every line.

### 4.4 `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (second process)

Exit code 0. The table is identical to that of section 3.4 (copied into `CUES.md`); the last two lines, verbatim:

```
CUE_SET streams=18 digest=f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a build_usec_1=119144 build_usec_2=116263
CUE_RESULT problems=0
```

The digest equals the digest of the first process (section 3.4).

### 4.5 `tools/dev/import`

Exit code 0; `update_scripts_classes` ran (three steps). No `SCRIPT ERROR:` and no `Parse Error:` line.

### 4.6 `tools/dev/run_tests -- --filter=tests/data/test_audio_cue_defaults`

Exit code 0:

```
TEST_SUITE res://tests/data/test_audio_cue_defaults.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_audio_cue_defaults.gd msec=43
TESTS_SUMMARY suites=1 tests=2 failed=0
```

### 4.7 `tools/dev/run_tests` (the time rule: `run_msec` after the task, final tree)

Exit code 0. Every suite `failed=0 skipped=0`; the three `ERROR:` blocks are the deliberate probes of
`tests/app/test_scripted_race_runs.gd` (two) and `tests/racers/test_racer_visual.gd` (one). Suites of this task:
`tests/app/test_game_manager.gd` 1164 ms, `test_race_screen.gd` 933 ms, `test_scripted_race_runs.gd` 640 ms,
`tests/architecture/test_architecture_scan.gd` 194 ms, `test_layer_rules.gd` 1009 ms, `tests/audio/test_audio_cues.gd`
462 ms, `tests/data/test_audio_cue_defaults.gd` 42 ms. The last lines, verbatim:

```
TESTS_SLOWEST rank=1 msec=5442 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5009 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2889 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2888 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2886 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=6 msec=2107 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2050 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1926 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1618 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1480 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=15 included=0
TESTS_DURATION run_msec=58822 since_engine_start_msec=59014
TESTS_INFO passed=857 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=116 tests=857 failed=0
```

**`run_msec` 58695 before the task (section 1.2), 58822 after it**: 1.18 s below 60 s. No `SCRIPT ERROR:` and no
`Parse Error:` line. The long run was not run: the task changes no simulation code, tunable, course or recorded
script (TESTING_GUIDE section 1).

### 4.8 `git diff HEAD --stat -- project.godot`

No output: `project.godot` is unchanged. The cues play on the default bus `Master`; no bus is created.

## 5. Session 3 (2026-12-26): the last document edits and the final checks

Edits of this session, documents only (no script, scene, resource or test changed): the note of this task in the
KI-066 row of `docs/KNOWN_ISSUES.md` (and its figure in the task table), the time note of this task under the table of
section 1 of `docs/TESTING_GUIDE.md`, the keys `audio_driver` and `audio_cues` in the key list of its section 10.2 and
the run of this task in rule 4 of that section, and the second final-tree time in the task-log row of
`docs/DEVELOPMENT_STATUS.md`.

### 5.1 `tools/dev/import`

Exit code 0. The output, verbatim apart from the colour codes: `Godot Engine v4.8.stable.steam.6b1d9928d`, then
`first_scan_filesystem` (5 steps) `[ DONE ]` and `loading_editor_layout` (5 steps) `[ DONE ]`. No `SCRIPT ERROR:` and
no `Parse Error:` line.

### 5.2 `tools/dev/run_tests` (final tree)

Exit code 0. Every suite `failed=0 skipped=0`; the three `ERROR:` blocks are the same deliberate probes as in section
4.7 (`tests/app/test_scripted_race_runs.gd` lines 201 and 209, `tests/racers/test_racer_visual.gd` line 141). Suites of
this task: `tests/app/test_game_manager.gd` 1196 ms, `test_race_screen.gd` 923 ms, `test_scripted_race_runs.gd`
617 ms, `tests/architecture/test_architecture_scan.gd` 197 ms, `test_layer_rules.gd` 1034 ms,
`tests/audio/test_audio_cues.gd` 473 ms, `tests/data/test_audio_cue_defaults.gd` 40 ms. The last lines, verbatim:

```
TESTS_SLOWEST rank=1 msec=5447 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5017 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2992 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2954 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=5 msec=2886 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2130 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2081 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1943 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1725 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1523 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=15 included=0
TESTS_DURATION run_msec=59222 since_engine_start_msec=59414
TESTS_INFO passed=857 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=116 tests=857 failed=0
```

`run_msec=59222`, 0.78 s below 60 s, on a tree whose code equals that of section 4.7 (58822): the spread of runs of
one tree (about 2 s, task `02-test-time-budget`; KI-066). No `SCRIPT ERROR:` and no `Parse Error:` line.

### 5.3 `tools/dev/import`, then `tools/dev/run_tests` (after recording 5.2 in the documents)

The documents were edited once more to record section 5.2 (KI-066, the time note of `docs/TESTING_GUIDE.md`, the
task-log row); both commands were run again. Import: exit code 0, the same output as section 5.1, no `SCRIPT ERROR:`
and no `Parse Error:` line. Tests: exit code 0, every suite `failed=0 skipped=0`, the same three probe `ERROR:` blocks;
`tests/audio/test_audio_cues.gd` 473 ms, `tests/data/test_audio_cue_defaults.gd` 35 ms. The last lines, verbatim:

```
TESTS_LONG held_back=15 included=0
TESTS_DURATION run_msec=59064 since_engine_start_msec=59264
TESTS_INFO passed=857 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=116 tests=857 failed=0
```

`run_msec=59064`, 0.94 s below 60 s. After this run only this file, the handover and the figure 59064 in the three
documents were written (Markdown only).
