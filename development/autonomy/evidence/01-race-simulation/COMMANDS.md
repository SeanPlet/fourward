# Commands of task 01-race-simulation

Every command was run from the repository root on the reference PC. Outputs are verbatim, except that
the terminal colour codes of the import output are left out. Session 1 left no file and no record of a
command.

## Session 2 (2026-12-24, HEAD `d44dec7`)

Session 2 ran exactly two commands. **No test run was made in session 2**: `tools/dev/run_tests` is
still open, and nothing below shows that a suite passes.

### 2.1 `tools/dev/import` (after the eleven scripts of `scripts/race` and the course file were written)

Exit code 0. No `SCRIPT ERROR:` and no `Parse Error:` line.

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

[   0% ] update_scripts_classes | Started Registering global classes... (11 steps)
[   0% ] update_scripts_classes | CleanFinishChecker
[   8% ] update_scripts_classes | InputScriptPlayer
[  16% ] update_scripts_classes | RacerState
[  25% ] update_scripts_classes | RaceCourse
[  33% ] update_scripts_classes | RaceEvents
[  41% ] update_scripts_classes | RaceEventBus
[  50% ] update_scripts_classes | RaceInputScript
[  58% ] update_scripts_classes | RaceProgressTracker
[  66% ] update_scripts_classes | RaceSetup
[  75% ] update_scripts_classes | RaceSimulation
[  83% ] update_scripts_classes | RaceState
[ DONE ] update_scripts_classes

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

### 2.2 `tools/dev/godot --headless -s res://tests/race/record_scripts.gd` (first run of the recording tool)

Exit code 0. The tool recorded the 14 plans with the pilot at 120 ticks per second, wrote
`resources/maps/greybox_scripts/<id>.tres`, and played every script at 60 and at 120 ticks per second,
twice each. `verdict=clean` is the verdict of `CleanFinishChecker.verdict` with the second run and 0
engine errors passed in: **the tool does not count engine errors**, so this is not yet the evidence of
gate criterion G1 (that is `finish_runs.jsonl`, not written yet). The three recovery scripts are not
meant to be clean; their lists name what the checker counted.

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

RECORDED clean_01 entries=19 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_02 entries=21 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_03 entries=32 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_04 entries=33 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_05 entries=29 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_06 entries=27 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_07 entries=41 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_08 entries=31 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_09 entries=37 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_10 entries=47 saved=OK | 60/s finish_tick=3794 hits=0 falls=0 verdict=clean | 120/s finish_tick=7589 hits=0 falls=0 verdict=clean
RECORDED clean_18 entries=23 saved=OK | 60/s finish_tick=2594 hits=0 falls=0 verdict=clean | 120/s finish_tick=5189 hits=0 falls=0 verdict=clean
RECORDED recovery_minor entries=19 saved=OK | 60/s finish_tick=3801 hits=1 falls=0 verdict=["hits: 1", "recoveries: 1", "ticks that end inside a proxy: 7"] | 120/s finish_tick=7603 hits=1 falls=0 verdict=["hits: 1", "recoveries: 1", "ticks that end inside a proxy: 15"]
RECORDED recovery_major entries=17 saved=OK | 60/s finish_tick=3881 hits=1 falls=0 verdict=["hits: 1", "recoveries: 1", "racing ticks without progress: 72", "ticks that end inside a proxy: 20"] | 120/s finish_tick=7762 hits=1 falls=0 verdict=["hits: 1", "recoveries: 1", "racing ticks without progress: 144", "ticks that end inside a proxy: 40"]
RECORDED recovery_fall entries=19 saved=OK | 60/s finish_tick=3942 hits=0 falls=1 verdict=["falls: 1", "recoveries: 1", "racing ticks without progress: 91"] | 120/s finish_tick=7884 hits=0 falls=1 verdict=["falls: 1", "recoveries: 1", "racing ticks without progress: 181"]
RECORD_SUMMARY scripts=14 failed=0
```

What the numbers say (read from the lines above, nothing else measured): the countdown is 180 ticks at
60 ticks per second (3.0 s), so a clean finish in tick 3794 is 3614 racing ticks, about 60.2 s of race
time at 12 m/s, inside the 45 to 75 s of the task. At 18 m/s the finish is in tick 2594, about 40.2 s.
Every clean script finishes in the same tick because nothing slows a clean run; the scripts differ in
their presses (19 to 47 entries), not in their time.

## Session 3 (2026-12-24, HEAD `d44dec7`)

### 3.1 State at the start of the session: `tools/dev/import`, then `tools/dev/run_tests`

`tools/dev/import`: exit code 0, no `SCRIPT ERROR:` and no `Parse Error:` line (three class
registration steps with empty names, then the editor layout; the same shape as 2.1).

`tools/dev/run_tests`: **exit code 1**, as the handover of session 2 expected: the race classes existed,
their blocks in `docs/ARCHITECTURE.md` section 4 still said "Proposed" and no race suite existed yet.
The tool output was cut in the middle by the tool that ran the command ("7228 characters truncated");
the first failure lines and the complete tail were:

```text
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_FAIL res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- RacerState (res://scripts/race/racer_state.gd): only in the document: enum Motion {GROUNDED, AIRBORNE, SLIDING, GRINDING, RECOVERING, FINISHED}
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- RacerState (res://scripts/race/racer_state.gd): only in the document: var route_id: int = 0
[... further lines of the same two tests, cut by the tool ...]
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_a_block_says_whether_its_class_exists -- the block of RaceEventBus no longer says 'Proposed, implemented from'
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=2 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
[... 43 further TEST_SUITE lines, every one with failed=0 ...]
TESTS_DURATION run_msec=27204 since_engine_start_msec=27385
TESTS_INFO passed=415 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=417 failed=2
```

So before the suites and documents of this session: 46 suites, 417 tests, 2 failed (both in
`tests/architecture/test_interface_document.gd`, both about the five race blocks of ARCHITECTURE
section 4), 27.2 s. `tests/hygiene` and `tests/architecture/test_layer_rules.gd` passed with the eleven
new scripts of `scripts/race`.

### 3.2 First run of the two course suites: `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race`

After `tests/race/test_race_course.gd` and `tests/race/test_course_safe_options.gd` were written and
`tests/race/race_kit.gd` was extended. Import: exit code 0. Tests: exit code 0, on the first run of both
suites:

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TESTS_DURATION run_msec=4076 since_engine_start_msec=4260
TESTS_INFO passed=16 skipped=0 engine_warnings=0 filter=tests/race
TESTS_SUMMARY suites=2 tests=16 failed=0
```

### 3.3 After three edits and the progress suite: `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race`

Edits since 3.2: `tests/race/recording_pilot.gd` gained `restart(pilot_seed)` and the safe-option suite
uses one pilot per tick rate; `RaceSimulation.restore` also refuses a ranking that is not every racer
slot once, a phase that does not fit the tick and a negative event id; `tests/race/test_race_progress.gd`
is new. Import: exit code 0 (four class registration steps, `RaceSimulation` named). Tests: exit code 0:

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_progress.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=4583 since_engine_start_msec=4760
TESTS_INFO passed=27 skipped=0 engine_warnings=0 filter=tests/race
TESTS_SUMMARY suites=3 tests=27 failed=0
```

The three suites together take 4.6 s; how the time is split between them was not measured.

### 3.4 `tools/dev/run_tests -- --filter=tests/hygiene` (the new test files against the script conventions)

Exit code 0:

```text
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=2274 since_engine_start_msec=2454
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

**The whole default run was not repeated in session 3 after 3.1.** Nothing since has touched
`docs/ARCHITECTURE.md`, so `tools/dev/run_tests` is expected to exit 1 still, with the two failures of
`tests/architecture/test_interface_document.gd` shown in 3.1 (not re-run, not verified).
