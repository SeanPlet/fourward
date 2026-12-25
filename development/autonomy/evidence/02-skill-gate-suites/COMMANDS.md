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

## 14. G3: the recovery script with skill actions and the recovery-with-FLOW suite (session 5)

**Three default-run tests moved to the long run** (TESTING_GUIDE section 5; each suite's
`LONG_TESTS` comment names the guard suite that shows the statement in the default run):
`test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing` of
`tests/flow/test_trick_landing.gd` (E2 launch spam of `test_skill_guard_spam.gd`, 299 ms in section
10), `test_a_restore_and_a_replay_qualify_and_pay_nothing_twice` of
`tests/flow/test_powerstep_chain.gd` (E3 replay of `test_skill_guard_repeat.gd`, 180 ms) and
`test_a_restore_and_a_replay_pay_nothing_twice` of `tests/flow/test_perfect_rules.gd` (E3 replay,
127 ms). Kept in the default run, because no guard suite shows all of what they show:
`test_the_same_hazard_after_a_respawn_or_a_recovery_qualifies_no_second_time` (the only test of
the Powerstep reason `hit`), `test_jump_never_tricks_or_lands` (JUMP pressed in both windows),
`test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing` (10 s of 01 "Acceptance
tests" bullet 4; the default-run E2 runs are 2 s) and `test_boost_at_39_flow_changes_nothing`
(a combo of 2 kept).

**The recovery script with skill actions.** New `tests/flow/skill_pilot.gd` (drives the recording
pilot of Phase 01 and presses the planned perfect actions in the middle of their windows, BOOST
once), `tests/flow/guard_recovery_kit.gd` (plan, facts and definition of a validated recovery
finish) and the recording tool `tests/flow/record_skill_recovery.gd`. First run
`tools/dev/godot --headless -s res://tests/flow/record_skill_recovery.gd`: exit 1; the script was
recorded and both rates finished with every planned perfect action paid, but the kit read FLOW from
`copy_racer_to`, which copies the motion and the progress of a racer only, so it saw meter 0,
combo 0 and no boost before the fall (a defect of the kit, not of the game):

```
SKILL_PILOT press_ticks=[1012, 1797, 2212, 2597, 3887]
RECORDED recovery_skill entries=18 saved=OK problems=[]
SKILL_SCRIPT {... "harms":[{... "meter_before":0, "meter_after":0, "combo_before":0, ... "boost_before":0, ... "proxy":142, ...}], ... "perfect_ids":[42,82,103,123,172], "problems":["not active at the crash: ..."], "rate":60, ...}
SKILL_SCRIPT_SUMMARY rates=2 failed=2
```

The kit now reads the FLOW after the harm by `Kit.read_state` and what the crash took from the
events of its tick and its `crash` record, and keeps the meter by the events alone as a second
source. Second run of the same command (exit 0; it records the same 18 presses again):

```
SKILL_PILOT press_ticks=[1012, 1797, 2212, 2597, 3887]
RECORDED recovery_skill entries=18 saved=OK problems=[]
SKILL_SCRIPT {"checkpoints":3,"counts":{"boost_ended":1,"boost_started":1,"checkpoint_passed":3,"flow_granted":5,"flow_lost":1,"perfect_action":5,"recovered":1},"final_hash":"277fac59d9caaccb","finish_fraction":0.537312303927584,"finish_tick":3932,"flow_granted":75,"harms":[{"boost_after":0,"boost_ended":true,"chain_after":0,"charge_after":0,"checkpoints_after":1,"checkpoints_before":1,"combo_after":0,"combo_reset":true,"crash_records":["fall/-10"],"flow_lost":10,"gate_after":370.0,"meter_after":10,"meter_before":20,"meter_tracked_before":20,"proxy":142,"s_after":290.0,"s_before":298.665947708961,"tags":[],"tick":1677,"type":"fell","types":["fell","combo_changed","boost_ended","flow_lost"]}],"hash_samples":66,"largest_step":0.240000000000009,"meter_end":25,"perfect_ids":[42,82,103,123,172],"problems":[],"rate":60,"script":"recovery_skill"}
SKILL_SCRIPT {"checkpoints":3,"counts":{"boost_ended":1,"boost_started":1,"checkpoint_passed":3,"flow_granted":5,"flow_lost":1,"perfect_action":5,"recovered":1},"final_hash":"663faa43474a5ca7","finish_fraction":0.0652886996181075,"finish_tick":7864,"flow_granted":75,"harms":[{"boost_after":0,"boost_ended":true,"chain_after":0,"charge_after":0,"checkpoints_after":1,"checkpoints_before":1,"combo_after":0,"combo_reset":true,"crash_records":["fall/-10"],"flow_lost":10,"gate_after":370.0,"meter_after":10,"meter_before":20,"meter_tracked_before":20,"proxy":142,"s_after":290.0,"s_before":298.66717190751,"tags":[],"tick":3354,"type":"fell","types":["fell","combo_changed","boost_ended","flow_lost"]}],"hash_samples":132,"largest_step":0.120000000000005,"meter_end":25,"perfect_ids":[42,82,103,123,172],"problems":[],"rate":120,"script":"recovery_skill"}
SKILL_SCRIPT_SUMMARY rates=2 failed=0
```

So at both rates: perfect slide 42, perfect dodge 82, perfect slide 103, perfect dodge 123 (15
FLOW each), BOOST (spends 40 of 60), the fall into gap 142 with 20 FLOW, a combo of 3 and the boost
running: the combo becomes 0, the meter keeps 10 = floor(20 / 2), the boost ends, one `crash`
record `fall/-10`, the respawn at the anchor of 290 m keeps checkpoint 1 of 3; the perfect slide
under 172 after the recovery pays 15; one `flow_lost` in the race; finish after 3 checkpoints in
order; the second run gives the same hashes. The file is
`resources/maps/greybox_scripts/recovery_skill.tres` (seed 20261215, 12 m/s, slot 0).

**Suites.** `tests/race/test_recorded_scripts.gd`: the folder test is now
`test_the_folder_holds_fifteen_scripts_that_a_race_can_play` (`Kit.SKILL_RECOVERY_SCRIPT` in
`all_scripts()`; its other checks and every recovery test of Phase 01 unchanged). New
`tests/flow/test_recovery_with_flow.gd`. First `tools/dev/run_tests -- --filter=test_recovery_with_flow`:
exit 1, a limit of the test itself (10 s from the second flight did not reach the finish 140 m
away):

```
TEST_FAIL res://tests/flow/test_recovery_with_flow.gd::test_a_respawn_reopens_no_paid_launch_and_skips_no_checkpoint -- the racer finishes after every checkpoint: false, 2, at 60 ticks per second
TEST_FAIL_MORE res://tests/flow/test_recovery_with_flow.gd::test_a_respawn_reopens_no_paid_launch_and_skips_no_checkpoint -- the racer finishes after every checkpoint: false, 2, at 120 ticks per second
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=3 failed=1 skipped=0
```

With `FINISH_LIMIT_SECONDS` 20 (the run stops at the finish), exit 0:

```
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_recovery_with_flow.gd msec=865
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=1 tests=3 failed=0
```

`tools/dev/run_tests -- --long --filter=test_recovery_with_flow` (exit 0; the second run of the four
recovery scripts at both rates):

```
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_recovery_with_flow.gd msec=4742
TESTS_LONG held_back=0 included=1
TESTS_SUMMARY suites=1 tests=4 failed=0
```

`tools/dev/run_tests -- --filter=test_recorded_scripts` (exit 0): `TEST_SUITE
res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0`, msec=6563.
`tools/dev/run_tests -- --filter=tests/hygiene`: first exit 1 (line 117 of the new suite had 104
columns), after rewrapping exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`.

## 15. The guard tool, first load (session 5)

New `tests/flow/skill_guards.gd` (the tool of the description) and the `inject_at` parameter of
`Guard.run_clear` (the injected failure `--inject=paid_weave`). `tools/dev/run_tests --
--filter=tests/hygiene`: first exit 1 (line 178 of the tool had 135 columns), after rewrapping
exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`. **The tool has not been run yet**: no
`skill_guards.jsonl` exists, and no full default run was made after sections 14 and 15.

## 16. The guard tool, the log of the description (session 6, 2026-12-25)

`tools/dev/import`: exit 0, editor start-up progress only (no `SCRIPT ERROR:`, no `Parse Error:`).

First run, `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-skill-gate-suites/skill_guards.jsonl`
(exit 0): `"lines":304,"passed":304,"failed":0,"msec":88416`. Every line passed; but the 96 lines of
the whole-course runs of E4 showed `"lane_changes":0` and `"records":0` beside about 1,900 random
presses, because `run_course` of `tests/flow/guard_fuzz_kit.gd` counted neither (a gap of the log,
not of a verdict). The kit now counts a lane change as a new target lane in a tick without a hit,
a fall or a recovery, and reads the skill log as `Guard.run_clear` does (`records`, `reasons`).
`tools/dev/run_tests -- --filter=test_skill_guard_fuzz` (exit 0):

```
TEST_SUITE res://tests/flow/test_skill_guard_fuzz.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_guard_fuzz.gd msec=474
TESTS_SUMMARY suites=1 tests=2 failed=0
```

**The log of the description.** The same one-line command again,
`tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-skill-gate-suites/skill_guards.jsonl`,
**exit code 0**; it wrote `skill_guards.jsonl` (304 scenario lines and the summary line) and
printed no `SKILL_GUARDS_FAIL` line:

```
SKILL_GUARDS_SUMMARY {"by_scenario":{"e1_weave":8,"e1_weave_e_held":8,"e2_boost_every_tick":8,"e2_boost_seeded":8,"e2_e_every_tick":8,"e2_e_seeded":8,"e2_jump_context_every_tick":8,"e2_jump_context_seeded":8,"e2_jump_every_tick":8,"e2_jump_seeded":8,"e2_launch_jump_context_every_tick":8,"e2_launch_jump_context_every_tick_from_take_off":8,"e2_launch_jump_context_seeded":8,"e2_launch_jump_every_tick":8,"e2_slide_every_tick":8,"e2_slide_seeded":8,"e3_repeat_after_recovery":8,"e3_replay_after_restore":8,"e4_clear_random":8,"e4_course_random":48,"e4_course_random_flow_only":48,"e5_boost_at_0":8,"e5_boost_at_39":8,"e5_empty_chain":8,"e5_empty_chain_after_weave":8,"e5_second_cashout":8,"e5_second_cashout_flow_only":8,"g3_recovery_script":8},"e4_clear_sequences_per_rate":{"120":2000,"60":2000},"e4_course_runs":96,"failed":0,"inject":"","lines":304,"msec":89904,"passed":304,"seed":20261226,"summary":"skill_guards","verdict":"pass"}
```

What the lines hold (read from the file):

- **E4 on clear track:** 8 lines (2 courses x 2 speeds x 2 rates), 500 sequences of 5 s each, so
  2,000 per rate; 150,000 ticks per line at 60 and 300,000 at 120 ticks/s, about 75,000 and
  150,000 presses and 12,400 and 15,300 lane changes per line, 36,000 to 68,000 skill-log records
  (refusals and empty cashouts); `flow_granted` 0, `grants` 0, `combo` 0, `charge` 0 and
  `failed` 0 in every line. On the greybox course the racer was put back to the next clear stretch
  1,000 (12 m/s) and 2,000 (18 m/s) times per line before it could reach an opportunity.
- **E4 over the whole course:** 96 runs (6 per course, rate, speed and cashout variant), each from
  the start to the finish (every run finished); bounds 160 on the open fixture course (4 groups)
  and 1,680 (default) or 2,820 (`FLOW_ONLY`, 42 groups and 19 dodges) on the greybox course.
  Random presses met a perfect window rarely: 7 runs were paid one perfect action of 15 FLOW, the
  others 0; every total is at or below its bound. Example line 201 (greybox, 60 ticks/s, 12 m/s):
  `"flow_granted":15,"bound":1680,"harms":15,"lane_changes":299,"records":863,"reasons":{"crash/minor":6,"granted/paid":1,"perfect_dodge/hit":1,"perfect_dodge/not_cleared":1,"perfect_slide/granted":1,"powerstep/airborne":75,...}`.
- **G3:** 8 lines `g3_recovery_script`, each `"hashes_equal":true` and `"problems":[]`: at 60
  ticks/s `recovery_minor` finish tick 3801, `recovery_major` 3881, `recovery_fall` 3942,
  `recovery_skill` 3932 (hash 277fac59d9caaccb); at 120 ticks/s 7603, 7762, 7884 and 7864 (hash
  663faa43474a5ca7), the pins of section 14.

## 17. The injected failure and wrong arguments (session 6)

`tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-skill-gate-suites/skill_guards_injected.jsonl --inject=paid_weave`
(**exit code 1**): every line of section 16 passes again and the one injected weave fails (a grant
of 15 FLOW submitted through the test entry point of the race in the middle of the E1 weave on the
open fixture course, as a source that paid an empty weave would pay it):

```
SKILL_GUARDS_FAIL {"attempts":0,"bound":0,"chain":0,"charge":0,"combo":1,"combo_steps":1,"course":"open_fixture","facts":{},"flow_granted":15,"grants":1,"harms":0,"landings":0,"lane_changes":60,"ledger":1,"meter":15,"perfect":0,"placements":0,"presses":60,"qualified":0,"rate":60,"reasons":{"granted/paid":1},"records":1,"scenario":"e1_weave_paid_injected","seconds":10.0,"seeds":[20261226],"speed":12.0,"ticks":600,"tricks":0,"verdict":"fail: flow_granted=15, grants=1, combo_steps=1, meter=15, combo=1, ledger=1"}
SKILL_GUARDS_SUMMARY {"by_scenario":{...,"e1_weave_paid_injected":1,...},"e4_clear_sequences_per_rate":{"120":2000,"60":2000},"e4_course_runs":96,"failed":1,"inject":"paid_weave","lines":305,"msec":89239,"passed":304,"seed":20261226,"summary":"skill_guards","verdict":"fail"}
```

(The `by_scenario` map of that summary is the one of section 16 plus `"e1_weave_paid_injected":1`;
the file is `skill_guards_injected.jsonl`.)

`tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --inject=paid_weave`
(**exit code 2**, no `--out`):

```
SKILL_GUARDS_ERROR --out is required; --inject takes paid_weave; usage: -- --out=<file> [--inject=paid_weave]
```

`tools/dev/run_tests -- --filter=tests/flow` (exit 0, on the tree with the documents of section 19
partly written; the counts of `docs/TESTING_GUIDE.md` section 9.1): `TESTS_LONG held_back=7
included=0`, `TESTS_DURATION run_msec=14407`, `TESTS_SUMMARY suites=18 tests=87 failed=0`.

## 18. Final tree: import, default run and long run (session 6)

`tools/dev/import`: **exit 0**; the output is the editor start-up progress only (`first_scan_filesystem`,
`loading_editor_layout`, each `[ DONE ]`), no `SCRIPT ERROR:` and no `Parse Error:` line.

`tools/dev/run_tests` (**exit 0**). No `SCRIPT ERROR:` or `Parse Error:` line; the three `ERROR:` blocks
are the deliberate probes of TESTING_GUIDE sections 2 and 12.2 (`probe error of the error log test`,
`probe error after the log was removed`, `RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn
does not exist`). The guard suites and the last lines:

```
TEST_SUITE_TIME res://tests/flow/test_recovery_with_flow.gd msec=820
TEST_SUITE_TIME res://tests/flow/test_skill_guard_boost.gd msec=652
TEST_SUITE_TIME res://tests/flow/test_skill_guard_fuzz.gd msec=409
TEST_SUITE_TIME res://tests/flow/test_skill_guard_repeat.gd msec=1314
TEST_SUITE_TIME res://tests/flow/test_skill_guard_spam.gd msec=837
TEST_SUITE_TIME res://tests/flow/test_skill_guard_weave.gd msec=517
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=6398 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5168 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3296 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=3049 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2639 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=6 msec=2458 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2182 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2016 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1856 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1511 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=58814 since_engine_start_msec=59011
TESTS_INFO passed=817 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=107 tests=817 failed=0
```

**`run_msec` before the task: 58050 (section 1); after: 58814**, 1.19 s below the 60 s of the time
rule. The task added six suites (4,549 ms in this run) and paid for them by four tests moved to the
long run (sections 6 and 14; at most about 1.1 s, the filtered times of sections 2 and 10 with the
set-up of their suites), by the master copies of the kits (section 10, 3.8 s) and by the placed
races of `guard_kit.gd` (section 5); every Phase 01 recovery suite passes unchanged
(`tests/movement/test_recovery.gd` 14 tests, the recovery tests of `test_recorded_scripts.gd`).

`tools/dev/run_tests -- --long` (**exit 0**; the same three probe `ERROR:` blocks, no `SCRIPT ERROR:`
or `Parse Error:` line), the last lines:

```
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_recovery_with_flow.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_recovery_with_flow.gd msec=4595
TEST_SUITE res://tests/flow/test_trick_landing.gd tests=17 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=21969 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=9977 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=3 msec=5461 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=4 msec=5088 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=5 msec=4595 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=6 msec=3345 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=7 msec=3298 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=2960 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=9 msec=2716 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=2618 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=0 included=12
TESTS_DURATION run_msec=93982 since_engine_start_msec=94173
TESTS_INFO passed=829 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=107 tests=829 failed=0
```

The twelve long tests (TESTING_GUIDE section 5 rule 5) all ran and passed, among them the four
moved by this task and the second run of the four recovery scripts at both rates.

## 19. Documents (session 6)

`docs/TESTING_GUIDE.md` (header note; rule 5 of section 5, the twelve long tests; the rows
`tests/race` and `tests/flow` of section 9.1; the fifteenth script in section 9.3; the probe tool in
9.6; the guard tool and the recording tool in 9.7; the new section 9.8), `docs/FLOW_SYSTEM.md`
(header note, the state line, the new section 17), `docs/KNOWN_ISSUES.md` (header note, KI-066,
section H row) and the Phase 02 task log row of `docs/DEVELOPMENT_STATUS.md`. No defect of the
game was found, so no TD entry was written (FLOW_SYSTEM section 17.5 lists the defects of the kits
with their sections here). `docs/TESTING_GUIDE.md` and `docs/FLOW_SYSTEM.md` were written before
the runs of section 18, so the one suite that reads a document (`tests/flow/test_skill_opportunities.gd`,
the rows of FLOW_SYSTEM section 14.2) ran in both with section 17 in place; `docs/KNOWN_ISSUES.md`
and `docs/DEVELOPMENT_STATUS.md` were written after them, and no suite reads either file (a search
of `tests/` for the four document names finds only `FLOW_SYSTEM.md`).
