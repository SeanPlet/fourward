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

## Sessions 2 and 3 (2026-12-23): status partial, twice

**No output of these two sessions was stored as a log.** The lines below are quoted from the handover
(`development/autonomy/handovers/01-sim-core-movement.md`), where each session wrote its results as it went.
They are a record of what those sessions reported, not a stored output; the runs of session 4 below cover the
same suites and are complete.

| Session | Command | Reported result |
|---|---|---|
| 2 | `tools/dev/run_tests -- --filter=tests/core` | `TESTS_SUMMARY suites=8 tests=65 failed=0`. The vectors of FNV-1a 64, four outputs of splitmix64, the limb products and the golden values of the generator passed with the session 1 code unchanged |
| 2 | `tools/dev/run_tests -- --filter=tests/movement` (first run with the free run) | `TESTS_SUMMARY suites=8 tests=74 failed=3`, run 3.3 s. The three failures were the two pin checks, whose `PINNED` values were still placeholders, and a script error of the test `test_another_script_gives_another_hash` itself (it read the key `pressed` of an entry that has none). The run printed the hashes: final `561dfafe82fa13c7` and trace `30befea423589cf7` at 60 ticks per second, final `10d5c091e793cfee` and trace `08678627d3b3a8c5` at 120. No integrator code was changed for them |
| 2 | Code change after the first core run | Every `int` field of `RaceEvent`, `MatchRequest` and `MotionState` is written with `write_s64` (before: `write_s32` for slots, places, lanes and counters); `MotionState.BYTE_SIZE` became 122 |
| 3 | `tools/dev/import` | Exit 0, 27 classes registered |
| 3 | `tools/dev/run_tests` (start of the session, pins in place) | Exit 1, `TESTS_SUMMARY suites=32 tests=295 failed=4`, run 5.3 s. `tests/core` (65 tests) and `tests/movement` (74 tests, the pins included) passed in this fresh process. The four failures: two tests of `tests/data/test_simulation_defaults.gd` (the helper used `"".contains("")`, which is false in the engine), one test of `tests/data/test_movement_defaults.gd` (it cited rows of TD-028 that were not written yet), and the hygiene suite (four lines over 100 columns in three test files). All four were repaired in session 3 |
| 3 | `tools/dev/run_tests -- --filter=tests/architecture` | First `TESTS_SUMMARY suites=2 tests=17 failed=0` (1.2 s), with the third suite `TESTS_SUMMARY suites=3 tests=23 failed=0` (1.3 s) |
| 3 | `tools/dev/run_tests -- --filter=tests/data` | `TESTS_SUMMARY suites=2 tests=14 failed=0` (1.1 s) |

## Session 4 (2026-12-23, HEAD `b71c817`)

Every output below was printed in session 4. Suite lines with `failed=0` are left out where the text says so.

### 4.1 Start: `tools/dev/import`, then `tools/dev/run_tests`

Import: exit status 0; the three progress blocks ended with `[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or
`Parse Error:` line. Tests: **exit status 1**. All 35 suite lines had `failed=0` except the hygiene suite:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/architecture/test_architecture_scan.gd:51 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <1> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_DURATION run_msec=5465 since_engine_start_msec=5647
TESTS_INFO passed=317 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=35 tests=318 failed=1
```

Repair: line 51 of that test file was wrapped (no change of what it tests).

### 4.2 Changes of session 4 to the code

After a review of the fourteen scripts against the acceptance criteria (no defect of the tick order, the
windows or the hash was found):

1. `MovementIntegrator._move_forward`: a speed multiplier that is negative or not a number counts as zero,
   by an explicit comparison. New test `test_a_multiplier_that_is_not_a_number_counts_as_zero` in
   `tests/movement/test_speed.gd`. The pinned hashes of the free run did not change.
2. `CanonicalReader`: new `static func is_canonical_text(bytes) -> bool`; `read_string` fails on bytes that
   are not the one byte form of a text (well-formed UTF-8, no NUL byte, no byte order mark at the start).
   Two new tests in `tests/core/test_canonical_bytes.gd` with 22 malformed and 20 well-formed sequences.

### 4.3 `tools/dev/run_tests -- --filter=tests/core` (after change 2, first form)

Exit status 0.

```
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=1169 since_engine_start_msec=1349
TESTS_INFO passed=67 skipped=0 engine_warnings=0 filter=tests/core
TESTS_SUMMARY suites=8 tests=67 failed=0
```

### 4.4 Three checks that the suites bite (each change was reverted)

**(a) `read_string` with the text check switched off**
(`tools/dev/run_tests -- --filter=tests/core/test_canonical_bytes`). Exit status 0,
`TESTS_SUMMARY suites=1 tests=12 failed=0`: the second guard of `read_string` (the text must write back to the
same bytes) still failed every malformed text. But the engine's decoder printed **44 lines** before the suite
line, for the 19 malformed sequences (nothing for the two NUL cases and the byte order mark). The first five
and the last two, as printed:

```
Unicode parsing error, some characters were replaced with � (U+FFFD): Invalid UTF-8 leading byte (80)
Unicode parsing error, some characters were replaced with � (U+FFFD): Missing c3 UTF-8 continuation byte
Unicode parsing error: Byte 28 is not a correct continuation byte after c3
Unicode parsing error: Overlong encoding (c0 af)
Unicode parsing error, some characters were replaced with � (U+FFFD): Invalid UTF-8 leading byte (af)
...
Unicode parsing error, some characters were replaced with � (U+FFFD): Invalid UTF-8 leading byte (ff)
Unicode parsing error, some characters were replaced with � (U+FFFD): Invalid UTF-8 leading byte (ff)
```

The harness did not count these lines as engine errors (`engine_warnings=0`, no failure). Consequence: the
check became the public function `is_canonical_text` with assertions of its own, so that a test fails without
it. With the check in place the same command prints no such line and `TESTS_SUMMARY suites=1 tests=12 failed=0`.

**(b) `is_canonical_text` accepting lead bytes from `0xC0` instead of `0xC2`** (same command). Exit status 1:

```
Unicode parsing error: Overlong encoding (c0 af)
Unicode parsing error, some characters were replaced with � (U+FFFD): Invalid UTF-8 leading byte (af)
Unicode parsing error: Overlong encoding (c1 bf)
Unicode parsing error, some characters were replaced with � (U+FFFD): Invalid UTF-8 leading byte (bf)
TEST_FAIL res://tests/core/test_canonical_bytes.gd::test_a_text_that_no_writer_could_have_written_fails_without_an_engine_error -- the long form of U+002F in two bytes is not the byte form of a text
TEST_FAIL_MORE res://tests/core/test_canonical_bytes.gd::test_a_text_that_no_writer_could_have_written_fails_without_an_engine_error -- the long form of U+007F in two bytes is not the byte form of a text
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=1 skipped=0
TESTS_SUMMARY suites=1 tests=12 failed=1
```

**(c) Integrator: jump press kept for `jump_buffer_ticks + 2` instead of `+ 1`**
(`tools/dev/run_tests -- --filter=tests/movement`). Exit status 1, `TESTS_SUMMARY suites=8 tests=75 failed=5`.
The failure lines (texts of two long lists shortened at "..."):

```
TEST_FAIL res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned trace hash, at 60 ticks per second: expected <30befea423589cf7> (String) but got <750e087a9ff71b75> (String)
TEST_FAIL res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned trace hash, at 120 ticks per second: expected <08678627d3b3a8c5> (String) but got <297b5fd781adf522> (String)
TEST_FAIL res://tests/movement/test_jump.gd::test_a_press_earlier_than_the_buffer_does_not_jump -- and stays down, press 7 ticks before the landing, at 60 ticks per second
TEST_FAIL_MORE res://tests/movement/test_jump.gd::test_a_press_earlier_than_the_buffer_does_not_jump -- mode after, press 7 ticks before the landing, at 60 ticks per second: expected <0> (int) but got <1> (int)
TEST_FAIL_MORE res://tests/movement/test_jump.gd::test_a_press_earlier_than_the_buffer_does_not_jump -- and stays down, press 13 ticks before the landing, at 120 ticks per second
TEST_FAIL_MORE res://tests/movement/test_jump.gd::test_a_press_earlier_than_the_buffer_does_not_jump -- mode after, press 13 ticks before the landing, at 120 ticks per second: expected <0> (int) but got <1> (int)
TEST_FAIL res://tests/movement/test_press_semantics.gd::test_each_motion_state_accepts_its_actions -- press kept, mode 1, at 60 ticks per second: expected <6> (int) but got <7> (int)
TEST_FAIL_MORE res://tests/movement/test_press_semantics.gd::test_each_motion_state_accepts_its_actions -- press kept, mode 1, at 120 ticks per second: expected <12> (int) but got <13> (int)
TEST_FAIL res://tests/movement/test_press_semantics.gd::test_a_kept_press_expires_after_its_buffer -- ticks of the two kept presses, at 60 ticks per second: expected <[]> (PackedStringArray) but got <["tick 0 jump press 7", "tick 1 jump press 6", ...> (PackedStringArray)
TEST_FAIL_MORE res://tests/movement/test_press_semantics.gd::test_a_kept_press_expires_after_its_buffer -- ticks of the two kept presses, at 120 ticks per second: expected <[]> (PackedStringArray) but got <["tick 0 jump press 13", "tick 1 jump press 12", ...> (PackedStringArray)
```

After the revert, the same command: exit status 0.

```
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TESTS_DURATION run_msec=3614 since_engine_start_msec=3801
TESTS_INFO passed=75 skipped=0 engine_warnings=0 filter=tests/movement
TESTS_SUMMARY suites=8 tests=75 failed=0
```

### 4.5 Final verification: `tools/dev/import`, then `tools/dev/run_tests`

Run after the last edit of a script and of the documents that a suite reads. Import: exit status 0; first line
`Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`; the progress blocks ended with
`[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line. Tests: **exit status 0**, complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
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
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=5632 since_engine_start_msec=5818
TESTS_INFO passed=321 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=35 tests=321 failed=0
```

The default run takes 5.6 s, under the limit of 60 s. An earlier full run of the session, before the last
document edits, printed the same summary with `run_msec=5528`.

### 4.6 `git status --short`

Run before `docs/DEVELOPMENT_STATUS.md` was edited; that file is modified as well now.

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/ARCHITECTURE.md
 M docs/KNOWN_ISSUES.md
 M docs/TECHNICAL_PLAN.md
 M docs/TESTING_GUIDE.md
?? development/autonomy/evidence/01-sim-core-movement/
?? development/autonomy/handovers/01-sim-core-movement.md
?? resources/movement/
?? scripts/core/
?? scripts/movement/
?? tests/architecture/
?? tests/core/
?? tests/data/
?? tests/movement/
```

The first three files are ledgers of the supervisor. Everything else lies in the write scope of the task.

### 4.7 `git diff --numstat` of the documents (added, removed)

Run at the same moment as 4.6. Small later edits (one sentence in the row A-047, two rows in section 4.10 of
the architecture, the head note of the known issues) are not in these counts.

```
567	63	docs/ARCHITECTURE.md
17	9	docs/KNOWN_ISSUES.md
208	3	docs/TECHNICAL_PLAN.md
102	3	docs/TESTING_GUIDE.md
```

### 4.8 `git diff -- docs/TECHNICAL_PLAN.md`: the three removed lines

The command was run at the start of session 4 and its whole output was read: every hunk only adds lines, except
three hunks that replace one line each. Those three, with the start of each line as printed (the rows are long;
"..." marks text that is equal in both lines):

```
-| A-021 | The same seed gives the same sequence in every run of the pinned engine | **unverified** | Phase 01 pins golden values in a test (... for seed 20261219) |
+| A-021 | The same seed gives the same sequence in every run of the pinned engine | **unverified** | Phase 01 pins golden values in a test (... for seed 20261219). **Superseded by A-046** |

-| Project preservation | The ten original settings, the decided additions (TD-010, TD-012) and the hashes of the original files | ...
+| Project preservation | The ten original settings, the decided additions (TD-010, TD-012, TD-021) and the hashes of the original files | ...

-| Export templates and a way to start an exported build | Reported installed and usable through `tools/dev/export` and `tools/dev/run_build` by D-022; not yet exercised by a worker (A-012) | ... | D-022; KI-001, KI-002 |
+| Export templates and a way to start an exported build | Installed (D-022). Since 2026-12-23 one export with the engine export command and 36 starts of the exported build through `tools/dev/run_build` are on record (A-042, which supersedes A-012); the wrapper `tools/dev/export` has not yet been run by a worker (KI-030) | ... | D-022; A-042; TD-027; KI-001 and KI-002 (resolved); KI-026, KI-030 |
```

The added hunks: the rows A-046 and A-047; the note under the heading of TD-018; the entries TD-028, TD-029 and
TD-030 in front of section 3. No line of an existing decision entry was changed or removed. The edits of
session 4 after that reading only added text inside A-047, TD-028 item 8 and TD-029 item 1, which are entries
of this task; the count of removed lines in 4.7 is still 3.

## Session 5 (2026-12-23, HEAD `b71c817`): closing pass

Every output below was printed in session 5. Suite lines with `failed=0` are left out where the text says so.

### 5.1 Start: `tools/dev/import`, then `tools/dev/run_tests`

Import: exit status 0; first line `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`; the
progress blocks `first_scan_filesystem` and `loading_editor_layout` ended with `[ DONE ]`; no `ERROR:`,
`SCRIPT ERROR:` or `Parse Error:` line. Tests: exit status 0; the 35 suite lines were those of 4.5, each with
`failed=0`; the last three lines:

```
TESTS_DURATION run_msec=5678 since_engine_start_msec=5857
TESTS_INFO passed=321 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=35 tests=321 failed=0
```

### 5.2 The tree at the start of the session

`git status --short` printed the list of 4.6 and, in addition, ` M docs/DEVELOPMENT_STATUS.md`.
`git diff --numstat -- docs/TECHNICAL_PLAN.md docs/ARCHITECTURE.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md docs/TESTING_GUIDE.md`
(added, removed; these counts replace those of 4.7, which were taken before the last edits of session 4):

```
569	63	docs/ARCHITECTURE.md
14	0	docs/DEVELOPMENT_STATUS.md
19	9	docs/KNOWN_ISSUES.md
208	3	docs/TECHNICAL_PLAN.md
102	3	docs/TESTING_GUIDE.md
```

`git diff -U0 -- docs/TECHNICAL_PLAN.md` was read in full once more: the three replaced lines are those of 4.8
(the row A-021 with its added note, the row "Project preservation", the row "Export templates ..."), and every
other hunk only adds lines (A-046, A-047, the note under TD-018, TD-028, TD-029, TD-030).

### 5.3 What the closing audit found

The fourteen scripts, the suites of `tests/movement`, `tests/data` and `tests/architecture` and the changed
documents were read against the acceptance criteria. No defect of the tick order, the windows, the hash or the
documents was found. **One gap was found and closed:**

- `MovementConfig.problems()` had seventeen rejecting branches and only one test, which showed that the
  starting values have no problem. The base class `GroundProfile` and `MovementIntegrator.get_params()` had no
  direct test either.
- `problems()` compared every value with a range. A value that is not a finite number passes most of those
  comparisons (5.5 shows it for an infinite value).

Changes of session 5:

1. `scripts/movement/movement_config.gd`: `problems()` first reports every `float` tunable that is not a finite
   number (`<name> must be a finite number`) and returns those alone; the range checks are unchanged. No
   signature changed, so section 4.12 of the architecture still equals the script
   (`tests/architecture/test_interface_document.gd` passes). The integrator was not touched: the pinned hashes
   of the free run are the same.
2. New suite `tests/movement/test_movement_config.gd` (9 tests): the class is a `Resource` and the data file
   holds one with the script defaults; the starting values have no problem; a table of values outside their
   range has a row for every tunable, and each is reported by name; values that contradict each other; a value
   that is not finite (`NAN`, `INF`, `-INF` for each of the sixteen `float` tunables) is reported alone;
   several problems together; values on the edge of their range are accepted and run at 60 and at 120 ticks per
   second; a changed copy of the tunables leaves the objects of the data files as they are.
3. New suite `tests/movement/test_ground_profile.gd` (4 tests) with the helper
   `tests/movement/recording_ground.gd`: the base profile is an unbroken surface; a racer on it never leaves
   the ground; the stub `gap_ground.gd` has no ground from the start of its gap (included) to its end
   (excluded); the integrator asks the profile once per tick, with the position after the move.
4. One new test in `tests/movement/test_movement_params.gd`:
   `test_the_integrator_gives_back_the_values_it_was_built_with`.
5. Documents: the counts in `docs/TESTING_GUIDE.md` (note under the table of section 1, table of 9.1, rule 6 of
   9.2) and in the row of `docs/DEVELOPMENT_STATUS.md`; one sentence on `problems()` in the consequences of
   TD-028; the outcome of KI-034 in `docs/KNOWN_ISSUES.md` now says exactly which lines of the technical plan
   were rewritten and which only gained text.

### 5.4 `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/movement` (after changes 1 to 4)

Import: exit status 0, no error line; the block `update_scripts_classes` named `MovementConfig` and ended with
`[ DONE ]`. Tests: exit status 0, complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TESTS_DURATION run_msec=3825 since_engine_start_msec=4005
TESTS_INFO passed=89 skipped=0 engine_warnings=0 filter=tests/movement
TESTS_SUMMARY suites=10 tests=89 failed=0
```

### 5.5 A check that the new suite bites (the change was reverted)

In `MovementConfig.problems()` the condition `not is_finite(...)` was replaced by `is_nan(...)`, so that an
infinite value reaches the range checks again.
`tools/dev/run_tests -- --filter=tests/movement/test_movement_config`: **exit status 1**,
`TESTS_SUMMARY suites=1 tests=9 failed=1`. The failing test printed 33 lines, two for each of the sixteen
`float` tunables (`inf` and `-inf`) and one for the combined case. The first six, one more and the last
lines, as printed:

```
TEST_FAIL res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with base_speed_mps = inf: expected <["base_speed_mps must be a finite number"]> (PackedStringArray) but got <["speed_cap_mps must be at least base_speed_mps"]> (PackedStringArray)
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with base_speed_mps = -inf: expected <["base_speed_mps must be a finite number"]> (PackedStringArray) but got <["base_speed_mps must be positive"]> (PackedStringArray)
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with speed_cap_mps = inf: expected <["speed_cap_mps must be a finite number"]> (PackedStringArray) but got <[]> (PackedStringArray)
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with speed_cap_mps = -inf: expected <["speed_cap_mps must be a finite number"]> (PackedStringArray) but got <["speed_cap_mps must be at least base_speed_mps"]> (PackedStringArray)
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with lane_width_m = inf: expected <["lane_width_m must be a finite number"]> (PackedStringArray) but got <[]> (PackedStringArray)
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with lane_width_m = -inf: expected <["lane_width_m must be a finite number"]> (PackedStringArray) but got <["lane_width_m must be positive", "racer_width_m must be positive and at most lane_width_m"]> (PackedStringArray)
...
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- problems with standing_height_m = inf: expected <["standing_height_m must be a finite number"]> (PackedStringArray) but got <[]> (PackedStringArray)
...
TEST_FAIL_MORE res://tests/movement/test_movement_config.gd::test_a_value_that_is_not_a_finite_number_is_reported_alone -- two values that are not finite beside a lane count of 0: expected <["jump_apex_m", "slide_seconds"]> (PackedStringArray) but got <["jump_apex_m"]> (PackedStringArray)
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=1 skipped=0
TESTS_DURATION run_msec=1162 since_engine_start_msec=1338
TESTS_INFO passed=8 skipped=0 engine_warnings=0 filter=tests/movement/test_movement_config
TESTS_SUMMARY suites=1 tests=9 failed=1
```

Of the sixteen lines for `inf`, thirteen ended with `but got <[]>`: without the finite check an infinite value
of those thirteen tunables has no problem at all (the three others, `base_speed_mps`, `racer_width_m` and
`sliding_height_m`, were reported by a range check under another reason). A value that is not a number was
not tried without its check: the changed condition still found it.

After the revert, the same command: exit status 0.

```
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=1136 since_engine_start_msec=1315
TESTS_INFO passed=9 skipped=0 engine_warnings=0 filter=tests/movement/test_movement_config
TESTS_SUMMARY suites=1 tests=9 failed=0
```

### 5.6 `tools/dev/import`, then `tools/dev/run_tests` after the code was final

Import: exit status 0, no error line. Tests: exit status 0; 37 suite lines, each with `failed=0` (those of 5.7);
the last three lines:

```
TESTS_DURATION run_msec=5817 since_engine_start_msec=5996
TESTS_INFO passed=335 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=37 tests=335 failed=0
```

`docs/TESTING_GUIDE.md` and the row of `docs/DEVELOPMENT_STATUS.md` cite this run.

### 5.7 Final verification: `tools/dev/import`, then `tools/dev/run_tests`

Run after the last edit of a script and of every document under `docs/`. Import: exit status 0; first line
`Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`; the progress blocks ended with
`[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line. Tests: **exit status 0**, complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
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
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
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
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=5716 since_engine_start_msec=5901
TESTS_INFO passed=335 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=37 tests=335 failed=0
```

The default run takes 5.7 s, under the limit of 60 s. By area: architecture 3 suites and 23 tests, benchmark 6
and 72, boot 2 and 21, core 8 and 67, data 2 and 14, harness 3 and 34, hygiene 1 and 7, movement 10 and 89,
project 2 and 8. New by this task: 23 suites and 193 tests.

### 5.8 The tree at the end of the session

`git status --short`:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/ARCHITECTURE.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/KNOWN_ISSUES.md
 M docs/TECHNICAL_PLAN.md
 M docs/TESTING_GUIDE.md
?? development/autonomy/evidence/01-sim-core-movement/
?? development/autonomy/handovers/01-sim-core-movement.md
?? resources/movement/
?? scripts/core/
?? scripts/movement/
?? tests/architecture/
?? tests/core/
?? tests/data/
?? tests/movement/
```

The first three files are ledgers of the supervisor; everything else lies in the write scope of the task.
`git status --short --untracked-files=all -- tests/movement scripts/movement resources/movement` listed the
three new files of this session with the `.gd.uid` files that the import wrote
(`tests/movement/recording_ground.gd`, `test_ground_profile.gd`, `test_movement_config.gd`).

`git diff --numstat` of the five documents (added, removed), after the last edit:

```
569	63	docs/ARCHITECTURE.md
14	0	docs/DEVELOPMENT_STATUS.md
19	9	docs/KNOWN_ISSUES.md
212	3	docs/TECHNICAL_PLAN.md
102	3	docs/TESTING_GUIDE.md
```

The technical plan has four added lines more than in 5.2: the sentences on `MovementConfig.problems()` in the
consequences of TD-028, an entry of this task. Its three removed lines are still the three of 4.8; no line of
an earlier decision entry was changed.

## Not verified by this task

- Nothing is drawn or played: feel and responsiveness need later tasks of Phase 01.
- The cost of a step, of the canonical bytes and of the hash was not measured.
- Another machine, another engine version and an exported build have not run these suites.
- The outputs of sessions 2 and 3 are quoted from the handover, as said above.
- No independent review has taken place.
