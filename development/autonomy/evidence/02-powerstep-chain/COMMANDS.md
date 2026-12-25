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

## 4. Session 4 (not yet green)

### 4.1 `tools/dev/import`
Exit code 0. `first_scan_filesystem`, `update_scripts_classes` (SkillActionValidator) and
`loading_editor_layout` each end in `[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:` line.

### 4.2 `tools/dev/run_tests` (session 3 code as on disk, before any session 4 edit)
Exit code 1. No `SCRIPT ERROR:` and no `Parse Error:`; the three deliberate `ERROR:` blocks as in section 1.
Every flow suite passed (`test_flow_boost` 5, `test_flow_caps_ledger` 7, `test_flow_combo` 5,
`test_flow_crash` 4, `test_flow_speed` 4, `test_flow_state` 9, `test_perfect_rules` 7,
`test_perfect_windows` 2, `test_skill_opportunities` 5; `test_flow_defaults` 10 with 1 failed). The 12 failed
tests, each with a cause this task owns:

- `test_interface_document` (2): the ARCH blocks of the changed classes and the missing PowerstepState block.
- `test_flow_defaults::test_every_cited_fragment_stands_in_its_source`: the TD-049 rows are not written yet.
- `test_race_determinism` (2), `test_recorded_scripts` (4), `test_scripted_race_runs` (1): pinned hashes
  (new state bytes, snapshot version 4). Every finish tick and fraction check passed.
- `test_race_events::test_the_catalogue_holds_the_sixteen_types_in_the_order_of_a_tick`: 21 types now.
- `test_race_simulation::test_an_input_for_another_tick_or_for_a_slot_without_a_racer_is_no_input`: "held
  actions without a press change nothing" (E held now sets `PowerstepState.modifier_held`).

Last lines:

```
TESTS_SLOWEST rank=1 msec=8319 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5638 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4392 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3808 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2719 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2383 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2307 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2302 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=9 msec=1901 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1634 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=59501 since_engine_start_msec=59698
TESTS_INFO passed=755 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=767 failed=12
```

The new hashes printed by the failing checks (used for the re-pin of 4.6): determinism 60 final
`13040578ed74065b` samples `3c49c081bbdca051`, 120 final `791d8473e4535e9d` samples `3a81e42ec39242c8`;
`test_scripted_race_runs` at 60 Hz `4e4a315fb6b0fe1f`; the 28 values of `test_recorded_scripts` in 4.6.

### 4.3 `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=3` (session 3 code)
Exit code 0. Step lines:

```
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=29.11 min=27.75 max=30.57 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=105.54 min=105.29 max=108.94 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=94.38 min=92.36 max=95.09 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=28.97 min=28.64 max=29.23 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=105.78 min=99.38 max=110.85 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=93.56 min=93.39 max=96.42 tick_interval_usec=8333
REPLAY_COST racers=1 rate=60 replay_ticks=30 samples=207 snapshot_bytes=400 ... state_hash_usec_median=197 wrong_replays=0
REPLAY_COST racers=4 rate=60 replay_ticks=30 samples=207 snapshot_bytes=1441 ... state_hash_usec_median=710 wrong_replays=0
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 ... (identical to section 2)
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

(`...` shortens the unchanged REPLAY_COST fields in this note.) The Powerstep code raised one racer's step from
25.77 (section 2.2) to 29.11 us at 60 ticks/s.

### 4.4 The same command after the fast paths (economy `before_movement`, `speed_multiplier`,
`after_movement`; event lists walked only when an event was made)
Exit code 0:

```
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=26.24 min=24.02 max=26.56 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=102.28 min=98.91 max=103.00 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=90.00 min=86.54 max=91.63 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=27.24 min=23.99 max=27.24 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=98.28 min=95.72 max=98.80 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=85.78 min=84.97 max=89.64 tick_interval_usec=8333
NO_INPUT_RACE rate=60 limit_ticks=6600 end_tick=4114 ... (identical)
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

### 4.5 `tools/dev/run_tests -- --filter=test_recorded_scripts` before and after the lighter checker
Both exit code 1 (only the pinned-hash checks fail, with the same new hashes as in 4.2 both times: the checker
change changes no hash). Before (`CleanFinishChecker.observe` copying the whole state per tick):
`TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=7957`. After (`RaceSimulation.copy_racer_to`):
`TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=7109`.

### 4.6 Re-pin (edits only; not yet run)
Reason: `PowerstepState` (65 bytes) in every `FlowComponent`, the Powerstep byte of every skill attempt, and
`SNAPSHOT_VERSION` 4 (TD-049). The scripts never hold E, so no skid starts and the finish ticks and fractions
stay (their checks passed in 4.2).

| Pin | Rate | Old | New |
|---|---|---|---|
| determinism final | 60 | 1953cd22b9107822 | 13040578ed74065b |
| determinism samples | 60 | 555b4913676235a7 | 3c49c081bbdca051 |
| determinism final | 120 | 48055af67df86fc6 | 791d8473e4535e9d |
| determinism samples | 120 | 5dff3716694844e6 | 3a81e42ec39242c8 |
| scripted race runs | 60 | 0f51264bfd356718 | 4e4a315fb6b0fe1f |
| scripted race runs | 120 | 2e31baba63749bca | 1eeab2c978ad15c5 (clean_01 at 120) |
| clean_01 .. clean_10, clean_18, recovery x3 | 60, 120 | the 28 old values in section 4.7 | the 28 new values in section 4.7 |

### 4.7 The 28 re-pinned values of `tests/race/test_recorded_scripts.gd` (added by repair task 02-powerstep-chain-fix1-1)
Added by the repair of review REV-02-powerstep-chain (ISSUE-2 `repin-evidence-omits-28-script-pin-values`); a
record only, no code change. Old: `PINNED` as committed at HEAD f08ff9a (`git show
HEAD:tests/race/test_recorded_scripts.gd`). New: `PINNED` in the working tree, which the full runs of 7.5 and 8.2
pass and which the repair left unchanged (its runs are in
`development/autonomy/evidence/02-powerstep-chain-fix1-1/COMMANDS.md`). Reason, the same for every row: the
canonical bytes hold `PowerstepState` (65 bytes) in every `FlowComponent` and the Powerstep byte of every skill
attempt, and `SNAPSHOT_VERSION` is 4 (TD-049). The scripts never hold E, so no skid starts; their finish ticks and
fractions (`FINISHES`) are unchanged and pass at both rates.

| Pin | Rate | Old (HEAD f08ff9a) | New (`PINNED` now) |
|---|---|---|---|
| clean_01 | 60 | 0f51264bfd356718 | 4e4a315fb6b0fe1f |
| clean_02 | 60 | 588277e947f7c70a | 111b55dbe6304446 |
| clean_03 | 60 | 18d37ba2ecd8d175 | 3a08f316f80290b2 |
| clean_04 | 60 | 298e2b360846468e | 73c06cf0e1aa52db |
| clean_05 | 60 | 7a844b5deccea397 | 6e6687979b9d76bd |
| clean_06 | 60 | 2a3d572e0b82ab95 | 226698ac8566d7a9 |
| clean_07 | 60 | 6ea9671e718f3176 | 4e57fcc05f9662a9 |
| clean_08 | 60 | 1d3e188e1414d98a | 1b265bdafc19b4c8 |
| clean_09 | 60 | 606474d64aa9d79b | 4ffd3ba99d307672 |
| clean_10 | 60 | 5ab8be15054b27b6 | 4729f982e7f4d56b |
| clean_18 | 60 | 490e819d2eb00488 | 5def680eed54e166 |
| recovery_minor | 60 | 1c2ae10e3596a3e2 | 2cff07b744e1a940 |
| recovery_major | 60 | 733c7a0d7ec1dfa3 | 2c92d03c6f33a7ba |
| recovery_fall | 60 | 2de171b3eff2f685 | 0fa63f89037adc1f |
| clean_01 | 120 | 2e31baba63749bca | 1eeab2c978ad15c5 |
| clean_02 | 120 | 219bbfc4e6cb953d | 5780b1d9bc30b5bc |
| clean_03 | 120 | 509354bd5db34a86 | 3fcd5a6be45f517f |
| clean_04 | 120 | 126d53d3f91e7824 | 0840574983e0fc82 |
| clean_05 | 120 | 564efcfcb4e4ff49 | 28783436bf8db989 |
| clean_06 | 120 | 1101371f8e5b1b33 | 13112cab40cde7d9 |
| clean_07 | 120 | 3ec5b5a1f601e2fa | 305ec7810e47f1db |
| clean_08 | 120 | 56018d98f8ada1ac | 14b6d949f8a549ed |
| clean_09 | 120 | 681c1ec22a66e264 | 314ccdded7ef0716 |
| clean_10 | 120 | 15e89b5cafe31bc3 | 5654ec0230388457 |
| clean_18 | 120 | 51ee4468e404e423 | 4c38be866153c650 |
| recovery_minor | 120 | 3f04eb42c49acf1f | 5489370f57e85f66 |
| recovery_major | 120 | 3778428b44fbc3d5 | 6bf360fa6422ca11 |
| recovery_fall | 120 | 3fcc5354b5d0f8c5 | 50ca3c7c4899809f |

All 28 values changed. The rows of clean_01 agree with the `scripted race runs` rows of 4.6.

## 5. Session 5 (not yet green as a whole)

### 5.1 `tools/dev/import`
Exit code 0. `first_scan_filesystem`, `update_scripts_classes` (FlowEconomy, CleanFinishChecker, RacerState,
RaceSimulation) and `loading_editor_layout` each end in `[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:`.

### 5.2 `tools/dev/run_tests` (session 4 code with the re-pins, plus the restore fix of 5.4; ARCH and TD-049 not yet written)
Exit code 1. No `SCRIPT ERROR:` and no `Parse Error:`. Three failed tests, all owned by this task and fixed in 5.3:
`test_interface_document` (2: the SkillOpportunity, SkillState and SkillActionValidator blocks; the missing
PowerstepState block) and `test_flow_defaults::test_every_cited_fragment_stands_in_its_source` (the TD-049 rows).
**Every re-pinned check passed**: `test_race_determinism`, `test_recorded_scripts` (finish ticks, fractions and
the 28 hashes), `test_scripted_race_runs`, `test_race_events`, `test_race_simulation`, and every flow suite. Last
lines:

```
TESTS_SLOWEST rank=1 msec=6841 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5669 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4465 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3562 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2661 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2365 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2302 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2299 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=9 msec=1967 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1679 suite=res://tests/race/test_course_safe_options.gd
TESTS_DURATION run_msec=57613 since_engine_start_msec=57804
TESTS_INFO passed=764 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=767 failed=3
```

### 5.3 After the ARCH blocks, section 4.24 and TD-049
`tools/dev/run_tests -- --filter=test_interface_document`: exit 0, `TESTS_SUMMARY suites=1 tests=6 failed=0`.
`tools/dev/run_tests -- --filter=test_flow_defaults`: exit 0, `TESTS_SUMMARY suites=1 tests=10 failed=0`.

### 5.4 Restore fix (not yet covered by a full run)
`RaceSimulation.restore` checked `_powerstep_belongs` inside the loop over the skill attempts, so a racer without
attempts was never checked; the check now runs once per racer.

### 5.5 `tools/dev/run_tests -- --filter=test_scripts` on the new helper `tests/flow/powerstep_kit.gd`
First run: exit code 1, `test_scripts_are_indented_with_tabs_and_stay_inside_100_columns` listed 11 lines of the
helper over 100 columns. After rewrapping: exit code 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`. No suite uses
the helper yet.

## 6. Session 6

### 6.1 `tools/dev/import` (session 5 code as on disk)
Exit code 0. `first_scan_filesystem` and `loading_editor_layout` each end in `[ DONE ]`; no `SCRIPT ERROR:` and
no `Parse Error:` line.

### 6.2 `tools/dev/run_tests` (session 5 code as on disk, before any session 6 edit)
Exit code 0. No `SCRIPT ERROR:` and no `Parse Error:`; the three deliberate `ERROR:` blocks of section 1. The
first full green run of the task code (the re-pins of 4.6, ARCH, TD-049 and the restore fix of 5.4 included).
Last lines:

```
TESTS_SLOWEST rank=1 msec=6835 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5721 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4315 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3537 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2683 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2365 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2329 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2320 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1913 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1603 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=57250 since_engine_start_msec=57444
TESTS_INFO passed=767 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=767 failed=0
```

### 6.3 `tools/dev/run_tests -- --filter=test_powerstep_chain` (first run of the new suite)
Exit code 1: 8 of 9 passed. The one failure was an expectation of the test, not of the code:

```
TEST_FAIL res://tests/flow/test_powerstep_chain.gd::test_a_perfect_dodge_and_a_powerstep_of_one_hazard_share_one_reward_group -- on the clearance tick, E held, one tick before the perfect window at 120 ticks per second: expected <442> (int) but got <443> (int)
TEST_FAIL_MORE res://tests/flow/test_powerstep_chain.gd::test_a_perfect_dodge_and_a_powerstep_of_one_hazard_share_one_reward_group -- on the clearance tick, E held, in the first tick of the challenge window at 120 ticks per second: expected <442> (int) but got <443> (int)
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=1 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=714
```

The clearance tick of the test was computed at the steady speed; a skid started early has its whole speed
commitment (x0.97 for 0.3 s) before the clearance, so the racer reaches the clearance boundary one tick later at
120 ticks per second. The check now compares the tick of the qualified transition with the tick in which the race
resolved the dodge of the same attempt (and that tick with the steady-speed clearance tick as a lower bound).

### 6.4 `tools/dev/run_tests -- --filter=test_powerstep_` (both new suites)
Exit code 0:

```
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=693
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=454
TESTS_DURATION run_msec=5708 since_engine_start_msec=5904
TESTS_INFO passed=12 skipped=0 engine_warnings=0 filter=test_powerstep_
TESTS_SUMMARY suites=2 tests=12 failed=0
```

The two suites add about 1.15 s; the full run is not yet repeated with them (expected near 58.4 s, under 60 s).

## 7. Session 7

### 7.1 `tools/dev/run_tests -- --filter=test_flow_crash` (after extending `tests/flow/test_flow_crash.gd`)
Exit code 0:

```
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_crash.gd msec=934
TESTS_DURATION run_msec=5553 since_engine_start_msec=5747
TESTS_INFO passed=4 skipped=0 engine_warnings=0 filter=test_flow_crash
TESTS_SUMMARY suites=1 tests=4 failed=0
```

The racer with the boost also gets a chain of two qualified transitions (the last one in the tick before the hit,
on opportunity 0 of the greybox set) and a mini-turbo of tier 1 with 30 ticks: the tick of the hit or fall has the
events hit/fell, `combo_changed`, `boost_ended`, `flow_lost`, `chain_expired` (2), `mini_turbo_ended` (1), each
tagged with the recovery; after it chain, charge, mini-turbo and skid are 0 and the lockout is
`seconds_to_ticks(1.5)`; a tap of E in the recovery gives one `powerstep_cashout` / `empty_chain` record and no event.

### 7.2 `tools/dev/run_tests -- --filter=test_flow_speed` and `tools/dev/run_tests -- --long --filter=test_flow_speed`
Both exit code 0:

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=1713
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=1 tests=5 failed=0
```

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=23480
TESTS_LONG held_back=0 included=1
TESTS_DURATION run_msec=28166 since_engine_start_msec=28363
TESTS_SUMMARY suites=1 tests=6 failed=0
```

New in the suite: written-out multipliers of a mini-turbo of each tier beside each boost kind and of the speed
commitment, the fast path against `strongest_multiplier(active_multipliers) * commitment_factor` for 48 combinations,
random starts with a mini-turbo, a lockout and a skid (the sequences must see `mini_turbo_ended`), and
`test_a_mini_turbo_beside_a_boost_eases_to_the_strongest_and_then_to_the_one_left`.

### 7.3 `tools/dev/import`, then `tools/dev/run_tests` (first full run of session 7)
Import: exit code 0 (`first_scan_filesystem`, `update_scripts_classes`, `loading_editor_layout` each `[ DONE ]`; no
`SCRIPT ERROR:` and no `Parse Error:` line). Full run: exit code 1, `TESTS_DURATION run_msec=58983`,
`TESTS_SUMMARY suites=98 tests=780 failed=1`. `tools/dev/run_tests -- --filter=test_scripts` showed the one failure:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/test_powerstep_chain.gd:139 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/test_powerstep_rules.gd:138 has 102 columns (limit 100, a tab counts as 4)
```

Both lines were rewrapped (no other change).

### 7.4 Single tests timed while looking for a saving (KI-066)
Each `tools/dev/run_tests -- --filter=<suite>::<test>`, exit code 0, one test:
`test_no_tunnelling.gd::test_random_cases_hit_exactly_when_the_paths_intersect_at_60` suite 2031 ms;
`test_recorded_scripts.gd::test_the_ten_clean_scripts_are_clean_at_60` 1629 ms;
`test_recovery.gd::test_ten_quiet_seconds` 667 ms. No saving that keeps every proof was found inside this task's
scope without changing shared helpers (`tests/movement/movement_fixture.gd`, `HazardField`); KI-066 records the
margin.

### 7.5 Final tree: `tools/dev/import`, then `tools/dev/run_tests`
Import: exit code 0; `first_scan_filesystem`, `update_scripts_classes` and `loading_editor_layout` each end in
`[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:` line.

Full run: exit code 0. No `SCRIPT ERROR:` and no `Parse Error:`; the three deliberate `ERROR:` blocks of section 1.
The new and changed suites: `test_flow_crash.gd` 4 tests 881 ms, `test_flow_speed.gd` 5 tests 1490 ms,
`test_powerstep_chain.gd` 9 tests 579 ms, `test_powerstep_rules.gd` 3 tests 408 ms, `test_flow_defaults.gd` 10
tests, `test_interface_document.gd` 6 tests, all `failed=0`. Last lines:

```
TESTS_SLOWEST rank=1 msec=6818 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5688 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4358 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3578 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2622 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2333 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2326 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2326 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=9 msec=1882 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1689 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58388 since_engine_start_msec=58578
TESTS_INFO passed=780 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=98 tests=780 failed=0
```

**`run_msec` before the task: 58687 (section 1.2); after: 58388** (98 suites, 780 tests; 14 tests and 2 suites
more). 1.6 s left below 60 s (KI-066).

### 7.6 The long tests of the changed areas (final tree)
`tools/dev/run_tests -- --long --filter=tests/flow/`: exit code 0, `TESTS_LONG held_back=0 included=2`,
`TESTS_DURATION run_msec=35956`, `TESTS_SUMMARY suites=11 tests=63 failed=0` (`test_flow_speed.gd` 6 tests 23316 ms,
`test_perfect_windows.gd` 3 tests 4332 ms).
`tools/dev/run_tests -- --long --filter=tests/race/`: exit code 0, `TESTS_LONG held_back=0 included=3`,
`TESTS_DURATION run_msec=30719`, `TESTS_SUMMARY suites=8 tests=72 failed=0` (`test_recorded_scripts.gd` 10 tests,
`test_race_simulation.gd` 15 tests). No file of `scripts/movement` changed, so `tests/movement` was not run with
`--long`.

## 8. Session 8 (documents only)

Changes before the runs: two rows of `docs/ARCHITECTURE.md` section 4.10 ("What these interfaces leave open") that
still named the Powerstep state as open and counted the event types of Phase 02 without this task's five. No file
under `scripts/`, `tests/` or `resources/` changed in this session.

### 8.1 `tools/dev/import`
Exit code 0. `first_scan_filesystem` and `loading_editor_layout` each end in `[ DONE ]`; no `SCRIPT ERROR:` and no
`Parse Error:` line.

### 8.2 `tools/dev/run_tests`
Exit code 0. No `SCRIPT ERROR:` and no `Parse Error:`; the three deliberate `ERROR:` blocks of section 1 (two probe
errors of `test_scripted_race_runs.gd`, the missing model of `test_racer_visual.gd`). The suites of this task:
`test_flow_crash.gd` 4 tests 887 ms, `test_flow_speed.gd` 5 tests 1475 ms, `test_flow_state.gd` 9 tests 220 ms,
`test_powerstep_chain.gd` 9 tests 582 ms, `test_powerstep_rules.gd` 3 tests 402 ms, `test_flow_defaults.gd` 10 tests
52 ms, `test_interface_document.gd` 6 tests 85 ms, `test_race_events.gd` 6 tests 602 ms, all `failed=0`. Last lines:

```
TESTS_SLOWEST rank=1 msec=7042 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5640 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4405 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3465 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2709 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2357 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2318 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2314 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=9 msec=2006 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1632 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58925 since_engine_start_msec=59116
TESTS_INFO passed=780 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=98 tests=780 failed=0
```

**`run_msec` on the final tree: 58388 (section 7.5) and 58925 (this run)**, against 58687 before the task (section
1.2): 1.1 s to 1.6 s left below 60 s (KI-066). The harness does not fail a run above 60 s
(`tests/harness/runner.gd` only prints `TESTS_DURATION`); the limit is the time rule of `docs/TESTING_GUIDE.md`
section 1.
