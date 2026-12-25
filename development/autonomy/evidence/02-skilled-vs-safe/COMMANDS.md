# Commands and outputs of task 02-skilled-vs-safe

All commands from the repository root, through the wrappers of `tools/dev`. Outputs are copied from the
real runs (long outputs shortened to their result lines; nothing is invented).

## 1. Baseline before any change (session 1, HEAD aba8860)

`tools/dev/import` - exit 0; the scan and the editor layout finished (`[ DONE ] first_scan_filesystem`,
`[ DONE ] loading_editor_layout`), no `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests` - exit 0:

```
TESTS_SLOWEST rank=1 msec=6361 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5160 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=59145 since_engine_start_msec=59339
TESTS_SUMMARY suites=107 tests=817 failed=0
```

**run_msec before the task: 59145** (0.86 s below the 60 s limit of plan section 3 item 5).

## 2. Recorded scripts can hold E (session 1)

Change: `scripts/race/race_input_script.gd` gains the hold lists `hold_from_seconds`, `hold_until_seconds`,
`hold_bits`, `hold_count()` and their problems; `scripts/race/input_script_player.gd` gains `held_at()` and
writes the held bits into `InputFrame.held` (bits down from the tick of the start up to, not including, the
tick of the end; pressed in the first tick, as `RaceInputSampler` gives a key that goes down; a hold inside one
tick is a press shorter than one tick). A script without holds plays exactly as before (the press loop is
unchanged; the 15 scripts of the folder have no holds). Blocks of `docs/ARCHITECTURE.md` (RaceInputScript,
InputScriptPlayer) updated. Tests in `tests/race/test_recorded_scripts.gd`: six hold faults in
`test_a_script_with_a_problem_names_it`, and the new
`test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end` (both rates; a Phase 01
script holds nothing in any tick).

`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts` - exit 0:

```
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=1 tests=10 failed=0
```

`tools/dev/run_tests -- --filter=tests/architecture` - exit 0:

```
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TESTS_SUMMARY suites=3 tests=31 failed=0
```

`tools/dev/import` - exit 0 (`update_scripts_classes | InputScriptPlayer`, `RaceInputScript`; no
`SCRIPT ERROR:` or `Parse Error:` line).

`tools/dev/run_tests` - exit 0 (the two `ERROR:` probe lines of `tests/app/test_scripted_race_runs.gd` and the
one of `tests/racers/test_racer_visual.gd` are deliberate probes of those suites, as in the baseline):

```
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=59214 since_engine_start_msec=59404
TESTS_INFO passed=818 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=107 tests=818 failed=0
```

Not done yet for this change: the one-step bite run of TESTING_GUIDE 9.2 item 6 (for example the end of a
hold made inclusive in the player, marked `MUTATION`, the new test seen failing, then reverted).

## 3. Session 2: state check and the pilot (no recording yet)

`tools/dev/import` - exit 0 at the start of session 2 (`[ DONE ] first_scan_filesystem`,
`[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` or `Parse Error:` line).

`tools/dev/run_tests` - exit 0 (tree of session 1, before any new file of session 2 was loaded):

```
TESTS_SLOWEST rank=1 msec=6276 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5148 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3348 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2948 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2580 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=6 msec=2444 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2185 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2095 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1896 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1464 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=58662 since_engine_start_msec=58860
TESTS_SUMMARY suites=107 tests=818 failed=0
```

New helper `tests/flow/skill_run_pilot.gd` (the safe and the skilled pilot; not run yet). Then:

`tools/dev/import` - exit 0 (same two `[ DONE ]` lines; no error line).

`tools/dev/run_tests -- --filter=tests/hygiene` - exit 0 (the hygiene suite loads every script, the pilot
included):

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=6880 since_engine_start_msec=7069
TESTS_SUMMARY suites=1 tests=7 failed=0
```

## 4. Session 3: recording, comparison tool, default-run test (results shortened)

New: `tests/flow/skill_comparison_kit.gd`, `tests/flow/record_skill_runs.gd`, `tests/flow/skill_comparison.gd`,
`tests/flow/test_skilled_vs_safe.gd`; pilot kinds `SAFE_E`, use `HOLD`, `boost_at_flow`; `Kit.SKILL_RUN_SCRIPTS`;
`test_recorded_scripts.gd` lists 17 scripts.

`tools/dev/godot --headless -s res://tests/flow/record_skill_runs.gd` - exit 0, run twice (the second after the
pilot gained `SAFE_E`/`HOLD`/`boost_at_flow`), both identical:

```
RECORDED skill_safe entries=20 holds=0 saved=OK problems=[]
RECORDED skill_skilled entries=59 holds=10 saved=OK problems=[]
SKILL_RUN_SUMMARY scripts=2 rates=2 failed=0
```

Safe runs: 3794/0.537312303970785 (60), 7589/0.0652886996249287 (120), FLOW 0, `window_starts` [] at both rates.
Skilled route (`SKILL_ROUTE` ids): 21 30 42 61 70 82 101 111 (chain) 123 150 161 172 202 191 210 231 242 261 270 282
291 1001 (launch) 310; every one paid (23 perfect actions).

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl`
- exit 0 (second run, with full-precision JSON; the first run gave the same values at 15 digits):

```
SKILL_COMPARISON_SUMMARY {"arguments":["--out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl"],"configurations":["baseline"],"exit_code":0,"experiment":0,"failed":0,"lines":9,"msec":2182,"passed":1,"summary":"skill_comparison","verdict":"pass"}
```

| Rate | Safe finish | Safe s | Skilled finish | Skilled s | Improvement |
|---|---|---|---|---|---|
| 60 | 3794 / 0.537312303970785 | 60.242288538399514 | 3442 / 0.780780945548513 | 54.37967968242581 | 9.731716703021288 % |
| 120 | 7589 / 0.0652886996249287 | 60.24221073916354 | 6885 / 0.8440775067232819 | 54.38203397922269 | 9.727692075103645 % |

Skilled (both rates): FLOW granted 775, spent 760, 19 boosts, 0 Overdrives, 10 mini-turbos (tiers 1 x9, 2 x1), 11
qualified, multiplier share 0.6022 (60) / 0.6019 (120), boost share 0.5198, longest multiplier interval 2.267 s /
2.258 s, largest effective speed 14.400000000000546 m/s; both runs clean, repeats equal.

`tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe --long` - exit 0 (`tests=7 failed=0`, suite 9443
msec; the first try failed one pin, the 120 fraction rounded by 15-digit JSON, and the pilot comparison, since
`.tres` text round-trips the seconds with fewer digits: fixed by full-precision JSON and a 1 ns time tolerance).

`tools/dev/import` - exit 0. `tools/dev/run_tests` - exit 1: one hygiene failure (two lines over 100 columns, fixed
since) and **run_msec=60554** (suites=108 tests=823 failed=1; test_skilled_vs_safe 1269 msec in the default run):
**over the 60 s limit; savings are still owed.** `tools/dev/run_tests -- --filter=tests/hygiene` - exit 0 after the
fix (7 tests).

Profile (`profile_race_tick.gd` of this folder), clean_01, mean msec per race of 5: 60 Hz steps 111.2, steps +
`copy_racer_to` 123.2, steps + `CleanFinishChecker` 148.6, `Kit.play` 148.2; 120 Hz 217.5 / 240.6 / 286.7 / 286.9.
The checker costs about a quarter of a checked race.
