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

## Session 4 (2026-12-24, HEAD `d44dec7`)

Session 4 wrote five suites and one tool in `tests/race`. **The whole default run (`tools/dev/run_tests`
without a filter) was not made in session 4**, `finish_runs.jsonl` does not exist yet, and no document
was changed: the default run is still expected to exit 1 with the two failures of 3.1 (not re-run).
`tools/dev/import` was run before every test run below and exited 0 each time, without a
`SCRIPT ERROR:` or `Parse Error:` line.

### 4.1 State at the start: `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race`

Exit code 0:

```text
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_progress.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=4518 since_engine_start_msec=4698
TESTS_INFO passed=27 skipped=0 engine_warnings=0 filter=tests/race
TESTS_SUMMARY suites=3 tests=27 failed=0
```

### 4.2 First run of the simulation suite: `tools/dev/run_tests -- --filter=tests/race/test_race_simulation`

Exit code 0, on the first run of the suite:

```text
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TESTS_DURATION run_msec=4123 since_engine_start_msec=4302
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=tests/race/test_race_simulation
TESTS_SUMMARY suites=1 tests=13 failed=0
```

### 4.3 Base cost of a filtered run: `tools/dev/run_tests -- --filter=tests/core/test_input_frame`

Exit code 0. A filtered run still loads every suite, so its duration is not the cost of the suite alone:

```text
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=1944 since_engine_start_msec=2125
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=tests/core/test_input_frame
TESTS_SUMMARY suites=1 tests=5 failed=0
```

### 4.4 First run of the cost tool: `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=1`

Exit code 0. **Headless editor-binary numbers, not frame times**, and from one run per workload only;
the run with the default five runs and `--out` is still to be made and is the one to cite.

```text
STEP_COST_LABEL headless editor-binary numbers, not frame times (Godot 4.8-stable (steam), --headless, debug build true, runs per workload 1)
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=1 usec_per_step_median=21.00 min=21.00 max=21.00 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=1 usec_per_step_median=70.69 min=70.69 max=70.69 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=1 usec_per_step_median=66.23 min=66.23 max=66.23 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=1 usec_per_step_median=21.77 min=21.77 max=21.77 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=1 usec_per_step_median=68.68 min=68.68 max=68.68 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=1 usec_per_step_median=62.69 min=62.69 max=62.69 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=282 restore_usec_median=53 p95=55 max=101 restore_and_replay_usec_median=703 p95=801 max=936 snapshot_usec_median=33 state_hash_usec_median=79 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=969 restore_usec_median=159 p95=171 max=275 restore_and_replay_usec_median=2332 p95=2781 max=3783 snapshot_usec_median=102 state_hash_usec_median=247 wrong_replays=0
REPLAY_COST racers=1 rate=120 replay_ticks=30 samples=200 snapshot_bytes=282 restore_usec_median=53 p95=55 max=123 restore_and_replay_usec_median=714 p95=805 max=981 snapshot_usec_median=33 state_hash_usec_median=79 wrong_replays=0
REPLAY_COST racers=4 rate=120 replay_ticks=30 samples=200 snapshot_bytes=969 restore_usec_median=160 p95=187 max=278 restore_and_replay_usec_median=2346 p95=2643 max=3393 snapshot_usec_median=63 state_hash_usec_median=127 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 racing_seconds=65.583 end=[&"all_finished"] ranking=[2, 3, 1, 0] | slot=0 finished=true finish_tick=4114 did_not_finish=false s=720.19 hits=13 falls=1 | slot=1 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=2 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0 | slot=3 finished=true finish_tick=3893 did_not_finish=false s=723.10 hits=14 falls=0
NO_INPUT_RACE rate=120 limit_ticks=13200 end_tick=8226 racing_seconds=65.558 end=[&"all_finished"] ranking=[3, 1, 2, 0] | slot=0 finished=true finish_tick=8226 did_not_finish=false s=720.05 hits=13 falls=1 | slot=1 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=2 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0 | slot=3 finished=true finish_tick=7785 did_not_finish=false s=722.91 hits=14 falls=0
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

What the `NO_INPUT_RACE` lines say: **a race of four without any input finishes on the greybox course**
after about 65.6 s of race time (`all_finished`). Every hit of a low barricade, an overhead sign or a full
blocker is a minor hit that does not stop a racer, and the gap is spent after one fall. The hard limit of
110 s is therefore not reached by such a race; the suite shows the limit on a copy of the course with a
limit of 8 s (`test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished`).

### 4.5 First run of the determinism suite: `tools/dev/run_tests -- --filter=tests/race/test_race_determinism`

**Exit code 1, as intended**: the suite was written with `<no pin>` in `PINNED`, and only the pin checks
failed. The values that these lines print are the ones that were then written into `PINNED`:

```text
TEST_FAIL res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <<no pin>> (String) but got <6bc9e1efe0d7b5e4> (String)
TEST_FAIL_MORE res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_60_ticks_per_second -- pinned hash of the samples, at 60 ticks per second: expected <<no pin>> (String) but got <2714efda04ce03df> (String)
TEST_FAIL res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <<no pin>> (String) but got <5038ff0b10357d6d> (String)
TEST_FAIL_MORE res://tests/race/test_race_determinism.gd::test_two_runs_give_the_same_and_the_pinned_hashes_at_120_ticks_per_second -- pinned hash of the samples, at 120 ticks per second: expected <<no pin>> (String) but got <586762fff1c8f973> (String)
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=2 skipped=0
TESTS_DURATION run_msec=4716 since_engine_start_msec=4901
TESTS_INFO passed=3 skipped=0 engine_warnings=0 filter=tests/race/test_race_determinism
TESTS_SUMMARY suites=1 tests=5 failed=2
```

### 4.6 First run of the two event suites: `tools/dev/run_tests -- --filter=tests/race/test_race_event`

Exit code 0, on the first run of both suites:

```text
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TESTS_DURATION run_msec=2611 since_engine_start_msec=2793
TESTS_INFO passed=14 skipped=0 engine_warnings=0 filter=tests/race/test_race_event
TESTS_SUMMARY suites=2 tests=14 failed=0
```

### 4.7 First run of the recorded-scripts suite: `tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts`

**Exit code 1, as intended**: `PINNED` was empty, and the 28 pin checks were the only checks that failed
(4 of the 9 tests). Tail of the output:

```text
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=4 skipped=0
TESTS_DURATION run_msec=12312 since_engine_start_msec=12493
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=tests/race/test_recorded_scripts
TESTS_SUMMARY suites=1 tests=9 failed=4
```

The 28 failure lines are **not copied verbatim** here. Each had the form `pinned hash at the finish of
<script> at <rate> ticks per second: expected <<no pin>> (String) but got <hash> (String)`; their
values, which are now in `PINNED`:

| Script | 60 ticks per second | 120 ticks per second |
|---|---|---|
| `clean_01` | `23abd347a94d1d27` | `4dc96471fd73d8bd` |
| `clean_02` | `66782f5c00fb5108` | `7d38f52c9a69e06c` |
| `clean_03` | `66782f5c00fb5108` | `7d38f52c9a69e06c` |
| `clean_04` | `400ce517152ac8ad` | `63ef361fb6306bc5` |
| `clean_05` | `772d7d0535dd12fb` | `32caf674988faa3c` |
| `clean_06` | `6fc88bcfbbf6a706` | `6bfe5637f3b85337` |
| `clean_07` | `63771fbae7ed0387` | `18b66e1aaff86f89` |
| `clean_08` | `1600036b8d4fce03` | `66765d455d568798` |
| `clean_09` | `1752a8da8b33681f` | `6c0facc31cd0326d` |
| `clean_10` | `1bae848fb88b7d61` | `71c5cd5fab31eae6` |
| `clean_18` | `0043a39cbb6ac7fe` | `32fb04b1a9c9de5d` |
| `recovery_minor` | `6d8ebaf863229e95` | `57b31f73b647d8f4` |
| `recovery_major` | `647a612a66662744` | `1be09dfdf79bdfda` |
| `recovery_fall` | `56634ed55c344d72` | `2ed8b470eb27412e` |

`clean_02` and `clean_03` have the same hash at the finish at both rates: both are scripts of slot 0 that
end in the same lane, in the same tick and at the same place, and a state holds no history. Their presses
differ (21 and 32 entries), and the check that was added after this run (the hash over the hashes of
every 60th tick must differ between any two of the ten scripts) passes in 4.8.

### 4.8 All race suites after pinning: `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/race`

Exit code 0:

```text
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_progress.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=20520 since_engine_start_msec=20709
TESTS_INFO passed=68 skipped=0 engine_warnings=0 filter=tests/race
TESTS_SUMMARY suites=8 tests=68 failed=0
```

With the base cost of 4.3 the eight race suites take about 18.6 s. The default run took 27.2 s before
them (3.1), so it is **estimated** at about 46 s; this was not measured.

### 4.9 Script conventions: `tools/dev/run_tests -- --filter=tests/hygiene`, a fix, and the same again

First run, **exit code 1**: four lines of `tests/race/test_race_events.gd` had 101 columns:

```text
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/race/test_race_events.gd:115 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/race/test_race_events.gd:133 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/race/test_race_events.gd:236 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/race/test_race_events.gd:361 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <4> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_DURATION run_msec=2549 since_engine_start_msec=2729
TESTS_INFO passed=6 skipped=0 engine_warnings=0 filter=tests/hygiene
TESTS_SUMMARY suites=1 tests=7 failed=1
```

The four lines were broken (no check was changed). Then `tools/dev/import` (exit 0),
`tools/dev/run_tests -- --filter=tests/race/test_race_events` (exit 0) and the hygiene suite again
(exit 0):

```text
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TESTS_DURATION run_msec=2511 since_engine_start_msec=2691
TESTS_INFO passed=6 skipped=0 engine_warnings=0 filter=tests/race/test_race_events
TESTS_SUMMARY suites=1 tests=6 failed=0
```

```text
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=2577 since_engine_start_msec=2757
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

The seven other race suites were not run again after this edit of `test_race_events.gd`; the edit
touched that file alone.
