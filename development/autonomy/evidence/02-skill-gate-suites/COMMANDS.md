# 02-skill-gate-suites: commands and outputs

All commands from the repository root. Session 1 (2026-12-25), repository HEAD a42fd72.

## 1. Before the first change

`tools/dev/import`: exit 0; output is the editor start-up progress only (no `SCRIPT ERROR:` and no
`Parse Error:` line).

`tools/dev/run_tests` (exit 0), last lines:

```
TESTS_SLOWEST rank=1 msec=6453 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5237 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3738 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3308 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2723 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2443 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2265 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2199 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1980 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1489 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58050 since_engine_start_msec=58242
TESTS_INFO passed=809 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=101 tests=809 failed=0
```

**`run_msec` before: 58050.** Only about 2 s of the 60 s are left, so the new suites need room made
by moving checks that they take over into the long run (TESTING_GUIDE rule 5), never out of
existence.

## 2. Timing of candidate checks (session 1)

| Command | Suite time |
|---|---|
| `tools/dev/run_tests -- --filter=test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing` | `TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=478` (1 test, exit 0) |
| `tools/dev/run_tests -- --filter=test_an_empty_weave_with_e_held_gives_no_charge_no_flow_and_no_distance` | `TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=281` (1 test, exit 0) |

## 3. E1 suite (session 1)

`tools/dev/run_tests -- --filter=test_skill_guard_weave` (exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=839
TESTS_SUMMARY suites=1 tests=3 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene`: first run exit 1 (four lines of
`tests/flow/guard_kit.gd` over 100 columns: 2, 8, 90, 136); after rewrapping them exit 0,
`TESTS_SUMMARY suites=1 tests=7 failed=0`.

## 4. Session 2 baseline (2026-12-25, tree of session 1)

`tools/dev/import`: exit 0, editor start-up progress only (no `SCRIPT ERROR:`, no `Parse Error:`).

`tools/dev/run_tests` (exit 0), last lines:

```
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=709
TESTS_SLOWEST rank=1 msec=6434 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5184 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3726 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3424 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2733 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2477 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2278 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2237 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1924 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1567 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58940 since_engine_start_msec=59128
TESTS_INFO passed=812 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=102 tests=812 failed=0
```

`tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=res://development/autonomy/evidence/02-skill-gate-suites/step_cost_before.log --runs=3`
(exit 0; the tool wrote `step_cost_before.log`):

```
STEP_COST workload=solo_scripted racers=1 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=25.06 min=23.45 max=25.81 tick_interval_usec=16667
STEP_COST workload=four_scripted racers=4 rate=60 steps_per_run=3615 runs=3 usec_per_step_median=88.39 min=86.29 max=88.77 tick_interval_usec=16667
STEP_COST workload=four_no_input racers=4 rate=60 steps_per_run=3935 runs=3 usec_per_step_median=81.59 min=74.68 max=81.94 tick_interval_usec=16667
STEP_COST workload=solo_scripted racers=1 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=25.13 min=24.99 max=26.16 tick_interval_usec=8333
STEP_COST workload=four_scripted racers=4 rate=120 steps_per_run=7230 runs=3 usec_per_step_median=88.53 min=85.99 max=89.44 tick_interval_usec=8333
STEP_COST workload=four_no_input racers=4 rate=120 steps_per_run=7867 runs=3 usec_per_step_median=76.11 min=75.24 max=78.80 tick_interval_usec=8333
STEP_COST_SUMMARY wrong_replays=0 label="headless editor-binary numbers, not frame times"
```

The default run has about 1 s left of the 60 s with the E1 suite in it.

## 5. E2 suite and the placed races of the guard kit (session 2)

New `tests/flow/test_skill_guard_spam.gd` (E2: spam on flat track, 2 s per run in the default run;
spam across the marked launch). First run `tools/dev/run_tests -- --filter=test_skill_guard_spam`:
exit 1. Every verdict of plan section 4.1 passed; the failures were the press-count floor of the
suite itself (`e2_jump_seeded pressed in 7 ticks`, floor `ticks / 10` = 12 too high for seeded
gaps of up to three lane changes), and the suite took `msec=2789` because every run set up a new
race. Fix: the floor is `ticks / (3 * lane_change + 1)`, and `tests/flow/guard_kit.gd` keeps one
placed race per course, rate and speed (`PlacedRace`, `clear_race_of`, `launch_race_of`) that a
restore puts back before each run (the dropped count of the skill log is taken before the run).

`tools/dev/run_tests -- --filter=test_skill_guard` (exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_spam.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=1022
TEST_SUITE res://tests/flow/test_skill_guard_weave.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=529
TESTS_SUMMARY suites=2 tests=5 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene` (exit 0): `TESTS_SUMMARY suites=1 tests=7 failed=0`.

## 6. Full default run after E2 and one test moved to the long run (end of session 2)

`tests/flow/test_perfect_rules.gd` got `LONG_TESTS` =
`test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing` (its comment names E1 and
E2 as the default-run proof). `tools/dev/run_tests` (exit 0; a filtered run of the E1 suite
overlapped its last seconds), last lines:

```
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=351
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=1001
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=538
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=59569 since_engine_start_msec=59758
TESTS_INFO passed=813 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=103 tests=813 failed=0
```

Under 60 s with only about 0.4 s to spare: the next suites need the savings of the handover first.

## 7. Session 3 baseline (2026-12-25, tree of session 2)

`tools/dev/import`: exit 0, editor start-up progress only (no `SCRIPT ERROR:`, no `Parse Error:`).

`tools/dev/run_tests` (exit 0), last lines:

```
TESTS_SLOWEST rank=1 msec=6442 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5064 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3708 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3372 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2661 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2469 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2269 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2202 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1992 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1588 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=59318 since_engine_start_msec=59505
TESTS_INFO passed=813 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=103 tests=813 failed=0
```

Suite times of the FLOW suites in that run: `test_flow_boost.gd` 216, `test_flow_caps_ledger.gd`
136, `test_flow_combo.gd` 144, `test_flow_crash.gd` 787, `test_flow_speed.gd` 1435,
`test_flow_state.gd` 256, `test_perfect_rules.gd` 368, `test_perfect_windows.gd` 787,
`test_powerstep_chain.gd` 577, `test_powerstep_rules.gd` 462, `test_skill_guard_spam.gd` 996,
`test_skill_guard_weave.gd` 538, `test_skill_opportunities.gd` 72, `test_trick_landing.gd` 1391
(msec).

## 8. E5 kit, first load (session 3)

New `tests/flow/guard_boost_kit.gd` (E5 pairs); `tests/flow/guard_kit.gd` got `Run.facts` and a
`flow_only` variant of `clear_race_of`. First `tools/dev/run_tests -- --filter=tests/hygiene`:
exit 1, `SCRIPT ERROR: Parse Error: Cannot get property from enum value.` at
`tests/flow/guard_boost_kit.gd:157` and following lines: the inner class was named `Side`, which
is a global enum of the engine. After renaming it to `PairSide`: exit 0,
`TESTS_SUMMARY suites=1 tests=7 failed=0`. The E5 suite itself is not written or run yet.

## 9. E5 suite (session 4)

New `tests/flow/test_skill_guard_boost.gd` (every scenario of `guard_boost_kit.gd`, both courses,
rates and speeds, 1 s of presses or releases per pair). First
`tools/dev/run_tests -- --filter=test_skill_guard_boost`: exit 1, two defects of the kit, none of
the game (speed per tick, meter changes, grants, boosts and cashouts were equal and zero in every
pair):

```
TEST_FAIL ...::test_shift_below_40_and_empty_or_second_cashouts_change_neither_speed_nor_flow -- e5_empty_chain: { ... "refusals": ["empty_chain", "empty_chain", "empty_chain", "empty_chain", "empty_chain"], "speed_ticks_differing": 0, "meter_changes": 0, ... "same_state": false }, ... "verdict": "fail: the state differs at the end" }
TEST_FAIL_MORE ...::... -- e5_empty_chain_after_weave refused 0 presses or releases: { ... "ticks": 60, ... "verdict": "pass" }
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=805
TESTS_SUMMARY suites=1 tests=1 failed=1
```

Causes: the end hash of a pair included whether E is down in the last tick (`modifier_held`, part
of the state by design, the only field an empty-chain refusal and the control differ in; the
refusal path of `FlowEconomy` changes nothing but the log); and one round of the weave with E held
(8 lane changes, 80 ticks at 60 ticks/s) is longer than 1 s, so no release fell into the pair.
Fixes: the end hash is taken with E up in both runs, and the after-weave pair lasts two rounds
(`16 * lane_change + 1` ticks). Second run (exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_boost.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=860
TESTS_SUMMARY suites=1 tests=1 failed=0
```

## 10. Default run with E5: over 60 s; the set-up cost of the kits (session 4)

`tools/dev/run_tests` (exit 0) with the E5 suite in it, last lines:

```
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=829
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=60036 since_engine_start_msec=60231
TESTS_INFO passed=814 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=104 tests=814 failed=0
```

Over the 60 s. Timing of the default-run tests that the guard suites take over (filtered runs,
one test each, exit 0): `test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing`
398 ms, `test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing` 299,
`test_a_restore_inside_the_launch_replays_it_and_pays_it_once` 300, `test_jump_never_tricks_or_lands`
191, `test_the_same_hazard_after_a_respawn_or_a_recovery_qualifies_no_second_time` 152,
`test_a_restore_and_a_replay_qualify_and_pay_nothing_twice` 180,
`test_perfect_rules.gd::test_a_restore_and_a_replay_pay_nothing_twice` 127,
`test_boost_at_39_flow_changes_nothing` 103 (each with the set-up of its suite).

The kit loops cost about 70 us per tick against 25 us of `RaceSimulation.step`, so the set-up was
measured with a probe tool, `tests/race/setup_cost_probe.gd`:
`tools/dev/godot --headless -s res://tests/race/setup_cost_probe.gd` (exit 0), first form:

```
SETUP_COST rate=60 make_setup=2890 problems=1505 hazard_field=1325 make_race=3905 usec_each
SETUP_COST rate=120 make_setup=2962 problems=1716 hazard_field=1560 make_race=3338 usec_each
```

Second form (each loader alone, then with the three data files held by the probe), exit 0:

```
SETUP_COST rate=60 make_setup=2980 problems=2014 hazard_field=1512 make_race=3879 usec_each
SETUP_COST rate=120 make_setup=2925 problems=1816 hazard_field=1564 make_race=3557 usec_each
PART load_course usec_each=1151
PART load_movement usec_each=780
PART load_simulation usec_each=719
PART_HELD load_course usec_each=21 held=3
PART_HELD load_movement usec_each=20 held=3
PART_HELD load_simulation usec_each=9 held=3
HELD make_setup_and_race usec_each=3971
```

`load` parses a data file again whenever nothing holds the resource that it returned last, so
every `Kit.make_setup` paid about 2.7 ms for three parses. Change (test helpers only; no check,
no game script): `tests/race/race_kit.gd` keeps one copy of each data file (`master_of`, never
handed out) and makes its copies from it; `tests/flow/flow_kit.gd` `config()` and
`tests/movement/movement_fixture.gd` do the same. What other code `load`s is not held, so it
behaves as before. Full run after it, `tools/dev/run_tests` (exit 0), last lines:

```
TEST_SUITE_TIME res://tests/movement/test_recovery.gd msec=2897
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=6325
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=56260 since_engine_start_msec=56456
TESTS_INFO passed=814 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=104 tests=814 failed=0
```

The same 814 tests pass; the run is 3.8 s shorter.

## 11. E3 suite and the gap of the fixture course (session 4)

`tests/flow/fixtures/guard_course.gd` got a gap in the middle lane at 700 m (proxy 42) and its
recovery anchor at 590 m before the ramp. New `tests/flow/guard_repeat_kit.gd` and
`tests/flow/test_skill_guard_repeat.gd`. First `tools/dev/run_tests -- --filter=test_skill_guard`
(exit 1): E1, E2 and E5 pass with the changed fixture course (`test_skill_guard_weave.gd`
msec=524, `test_skill_guard_spam.gd` 862, `test_skill_guard_boost.gd` 768); every replay run and
the repeats after the minor and the major hit pass; the fall failed in each of the 8 runs on a
check of the kit, not of the game:

```
TEST_FAIL ...::test_a_hazard_again_after_each_recovery_and_a_replay_after_a_restore_pay_once -- e3_repeat_after_recovery: { ... "fall": { "proxy": 42, "meter_before": 13, ... "harm": "fell:", "meter_after": 6, ... "respawn_s": 590.0, "harms_after": 0, "problem": "the harm is fell:" } }, "passes_again": { "minor": [["perfect_dodge/duplicate", "powerstep/duplicate"], ["perfect_slide/duplicate"], ["trick/duplicate", "perfect_landing/duplicate"]], "major": [...same...] } }, ... "verdict": "fail: fall: the harm is fell:" }
TEST_SUITE_TIME res://tests/flow/test_skill_guard_repeat.gd msec=1227
TESTS_SUMMARY suites=4 tests=7 failed=1
```

A `fell` event has no tag of its kind (a hit has `minor` or `major`); the kit now also asks for
the one `crash` record of the skill log with the reason of the kind in the tick of the harm, and
the tag of hits only. Second run, `tools/dev/run_tests -- --filter=test_skill_guard_repeat`
(exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_repeat.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_repeat.gd msec=1305
TESTS_SUMMARY suites=1 tests=1 failed=0
```

## 12. E4 sample suite (session 4)

New `tests/flow/guard_fuzz_kit.gd` and `tests/flow/test_skill_guard_fuzz.gd` (4 random sequences
of 5 s on clear track per rate; 4 random runs of 10 s over the hazards per rate, both cashout
variants). `tools/dev/run_tests -- --filter=test_skill_guard_fuzz` (exit 0, first run):

```
TEST_SUITE res://tests/flow/test_skill_guard_fuzz.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_fuzz.gd msec=488
TESTS_SUMMARY suites=1 tests=2 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene` (exit 0): `TESTS_SUMMARY suites=1 tests=7 failed=0`.
The full default run with E3 and E4 has not been run yet (estimate: 56.3 s + 1.3 s + 0.5 s).

## 13. Session 5 baseline: full default run with E1 to E5 (2026-12-25)

`tools/dev/import`: exit 0, editor start-up progress only (no `SCRIPT ERROR:`, no `Parse Error:`).

`tools/dev/run_tests` (exit 0), the guard suites and the last lines:

```
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=785
TEST_SUITE_TIME res://tests/flow/test_skill_guard_fuzz.gd msec=410
TEST_SUITE_TIME res://tests/flow/test_skill_guard_repeat.gd msec=1383
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=881
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=540
TESTS_SLOWEST rank=1 msec=6295 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5081 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3279 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2961 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2521 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2490 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2167 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2056 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1991 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1506 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=8 included=0
TESTS_DURATION run_msec=58047 since_engine_start_msec=58239
TESTS_INFO passed=817 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=106 tests=817 failed=0
```

Every E1 to E5 suite runs in the default run; 58.0 s of the 60 s with the G3 suites still to come.
