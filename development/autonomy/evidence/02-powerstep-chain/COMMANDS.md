# Commands and outputs of task 02-powerstep-chain

All commands run from the repository root through the `tools/dev` wrappers.

## 1. Before any change (HEAD f08ff9a plus the supervisor's ledger edits)

### 1.1 `tools/dev/import`
Exit code 0. Output: the two progress blocks `first_scan_filesystem` and `loading_editor_layout`, each ending in
`[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests` (the `run_msec` before)
Exit code 0. Last lines:

```
TESTS_SLOWEST rank=1 msec=8141 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5836 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4346 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3422 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2508 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2385 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2305 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2213 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=2009 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1645 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58687 since_engine_start_msec=58877
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

The three `ERROR:` lines of the run (two probe errors of `test_scripted_race_runs.gd`, one missing model of
`test_racer_visual.gd`) are errors that those suites provoke on purpose and check; none is a `SCRIPT ERROR:`.

**`run_msec` before: 58687** (KI-066: about 1.3 s left below 60 s).

## 2. Step cost: the 16 event lists of `RaceSimulation.step` are built once (session 2)

Change: `scripts/race/race_simulation.gd` keeps one list per type of `RaceEvents.ORDER` as the member
`_pending` (built in `setup`), and each step empties the lists it filled after giving the ids, instead of
allocating 16 new lists per tick. No state, byte, event or order changes.

### 2.1 Before: `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=3`
Exit code 0. The step lines:

```
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=29.90 min=29.55 max=32.39 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=96.40 min=95.71 max=98.11 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=87.42 min=83.73 max=88.86 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=28.74 min=28.16 max=28.94 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=97.63 min=96.80 max=102.13 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=85.38 min=83.90 max=85.56 tick_interval_usec=8333
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

### 2.2 After: the same command
Exit code 0. The step lines (the `NO_INPUT_RACE` lines are identical to the run before: end ticks 4114 and
8226, the same rankings, hits and falls):

```
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=25.77 min=25.37 max=27.84 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=91.96 min=89.30 max=96.00 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=82.35 min=81.32 max=86.00 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=25.54 min=24.29 max=26.58 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=92.72 min=91.11 max=96.69 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=83.57 min=81.98 max=84.70 tick_interval_usec=8333
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

Headless editor-binary numbers, not frame times. One racer: 29.90 to 25.77 us per step at 60 ticks per
second (-14 %), 28.74 to 25.54 at 120 (-11 %).

### 2.3 `tools/dev/import`
Exit code 0: `first_scan_filesystem` and `loading_editor_layout` each end in `[ DONE ]`; no `SCRIPT ERROR:`
and no `Parse Error:` line.

### 2.4 `tools/dev/run_tests`
Exit code 0. Last lines:

```
TESTS_SLOWEST rank=1 msec=7553 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5723 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4297 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3358 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2456 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2334 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2309 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2179 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1952 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1609 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=57561 since_engine_start_msec=57751
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

The three `ERROR:` lines are the same deliberate ones as in section 1 (two probe errors of
`test_scripted_race_runs.gd`, one missing model of `test_racer_visual.gd`); no `SCRIPT ERROR:`.
**`run_msec` 58687 -> 57561** (-1.1 s; 2.4 s left below 60 s). The movement suites
(`test_no_tunnelling` 5723, `test_recovery` 4297) do not step a race and need their own savings before the
Powerstep suites are added.

## 3. Session 3: the Powerstep code written (not yet green)

### 3.1 `tools/dev/import` (after the FlowConfig, PowerstepState, economy, validator and race changes)
Exit code 0. `first_scan_filesystem`, `update_scripts_classes` (registers FlowChange, FlowComponent,
FlowConfig, FlowEconomy, PowerstepState, SkillActionValidator, SkillLog, SkillLogEntry, SkillOpportunity,
SkillState, RaceEvents, RaceSimulation) and `loading_editor_layout` each end in `[ DONE ]`; no `SCRIPT ERROR:`
and no `Parse Error:` line. The import does not compile every script: see 3.2.

### 3.2 `tools/dev/run_tests -- --filter=test_flow_`
Not a pass. First lines of the output:

```
SCRIPT ERROR: Parse Error: Too few arguments for "_add()" call. Expected at least 5 but received 4.
   at: GDScript::reload (res://scripts/flow/skill_action_validator.gd:229)
SCRIPT ERROR: Compile Error: Failed to compile depended scripts.
   at: GDScript::reload (res://scripts/race/race_simulation.gd:0)
```

The suites that build a race then failed with `Nonexistent function 'new' in base 'GDScript'`. The call of
`_add` in `_start_slide` was given its fifth argument (`false`) afterwards; the run had moved to the background
of the session's tool (it exceeded the 300 s limit of the call, apparently waiting in
`tests/flow/test_flow_crash.gd` on the broken race) and is no evidence. The next session re-runs import and the
full suite first.
