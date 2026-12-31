# 03-slipstream: commands and their outputs

Work in progress (session 2 returned `partial`). Every line below is a command that was run and what it
printed; nothing here is a final result. Final runs (`tools/dev/import`, `tools/dev/run_tests`,
`tools/dev/run_tests -- --long`) are NOT made yet.

## 1. Baseline before any edit (HEAD fc17aa1, session 2)

`tools/dev/run_tests` -> exit 0

```
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=58278 since_engine_start_msec=58500
TESTS_INFO passed=965 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=132 tests=965 failed=0
```

## 2. After the implementation, before any re-pin

`tools/dev/import` -> exit 0; it registered `DraftState`, `SlipstreamJudge` and the changed classes
(`FlowChange`, `FlowConfig`, `SkillLog`, `RacerState`, `RaceEvents`, `RaceSimulation`, `RaceState`); no error
line.

`tools/dev/run_tests` -> exit 1. The tool cut the middle of the output, so the failures were read from
filtered runs:

- `tools/dev/run_tests -- --filter=tests/benchmark/` -> exit 0, `TESTS_SUMMARY suites=14 tests=115 failed=0`
- `tools/dev/run_tests -- --filter=tests/capture/` -> exit 0, `TESTS_SUMMARY suites=5 tests=11 failed=0`
- `tools/dev/run_tests -- --filter=tests/flow/` -> exit 1, `TESTS_SUMMARY suites=19 tests=92 failed=2`
  (both in tests/flow/test_flow_state.gd)
- `tools/dev/run_tests -- --filter=tests/race/` -> exit 1, `TESTS_SUMMARY suites=18 tests=148 failed=7`

The solo pins passed unchanged in those runs: tests/race/test_recorded_scripts.gd (tests=10 failed=0),
tests/flow/test_skilled_vs_safe.gd (tests=5 failed=0), tests/flow/test_recovery_with_flow.gd (tests=3
failed=0).

Failing lines of those runs (the old and the new value of every pin):

```
test_flow_state.gd::test_an_empty_flow_state_and_a_snapshot_have_their_documented_sizes -- a snapshot of four racers at 60: expected <1889> (int) but got <2053> (int)   (the same at 120)
test_flow_state.gd::test_a_snapshot_of_version_7_round_trips_with_every_flow_field -- the snapshot has version 7, at 60 ticks per second: expected <7> (int) but got <8> (int)   (the same at 120; and "the version of the layout": 7 -> 8)
test_race_determinism.gd::test_one_run_gives_the_pinned_hashes_and_end_tick_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <25ea6927bd11a702> (String) but got <1f58328b814cf10e> (String)
test_race_determinism.gd::..._at_60_ticks_per_second -- pinned hash of the samples, at 60 ticks per second: expected <1b5edbdaf01d9d5c> (String) but got <3a55d4f8ad2af7e4> (String)
test_race_determinism.gd::..._at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <3134b5c6635a4a9e> (String) but got <6671992cda86baf3> (String)
test_race_determinism.gd::..._at_120_ticks_per_second -- pinned hash of the samples, at 120 ticks per second: expected <0ba689f426150d4c> (String) but got <0571c7e7857367d2> (String)
test_race_events.gd::test_the_catalogue_holds_the_twenty_six_types_in_the_order_of_a_tick -- twenty-six types: expected <26> (int) but got <28> (int)
test_rail_snapshots.gd::test_a_refused_restore_leaves_the_race_as_it_was_and_an_older_layout_is_refused -- the layout with the grind is version 7: expected <7> (int) but got <8> (int); version 6 is refused: expected <30> (int) but got <0> (int)
test_route_connectors.gd::test_a_minor_hit_a_major_hit_and_a_fall_on_a_branch_recover_on_that_branch -- events of slot 1, 60 ticks/s, 18.0 m/s: expected <["hit major blocks", "recovered major", "fell", "recovered fall", "checkpoint_passed"]> but got <["hit major blocks", "recovered major", "draft_started started", "draft_ended out_of_range", "fell", "recovered fall", "checkpoint_passed"]>   (and the same kind of difference at 12.0 m/s and at 120 ticks/s; "ticks of the fall recovery" 90 -> 26 and 180 -> 49 because the test measures from the last event of the slot)
test_route_snapshots.gd::test_a_snapshot_of_racers_on_branches_has_version_7_and_holds_the_mapped_progress -- the version of the layout: expected <7> (int) but got <8> (int)   (and "the bytes start with 7" at both rates and speeds)
test_route_snapshots.gd::test_restore_refuses_the_layouts_of_versions_5_and_6_and_an_unknown_route -- the layout of version 7: the bytes of the race start with 8
```

The end tick of the four-racer race (`END_TICKS` 3794 and 7589) did not fail in that run.

## 3. Re-pins written (docs/TESTING_GUIDE.md section 9.3; the table there is NOT written yet)

Reason of all of them: the bytes of a race with more than one racer hold the slipstream of each racer (41 bytes
each, after the ranking) and their version is 8; a race of one racer keeps version 7 and its bytes (TD-059, not
written yet).

| Pin | Old | New |
|---|---|---|
| tests/race/test_race_determinism.gd `PINNED[60]["final"]` | `25ea6927bd11a702` | `1f58328b814cf10e` |
| tests/race/test_race_determinism.gd `PINNED[60]["samples"]` | `1b5edbdaf01d9d5c` | `3a55d4f8ad2af7e4` |
| tests/race/test_race_determinism.gd `PINNED[120]["final"]` | `3134b5c6635a4a9e` | `6671992cda86baf3` |
| tests/race/test_race_determinism.gd `PINNED[120]["samples"]` | `0ba689f426150d4c` | `0571c7e7857367d2` |
| tests/flow/test_flow_state.gd, snapshot of four racers | 1889 bytes | 2053 bytes |
| tests/flow/test_flow_state.gd, version of a race of two racers | 7 | 8 |
| tests/race/test_race_events.gd, types of the catalogue | 26 | 28 |
| tests/race/test_route_snapshots.gd, version of its races (four racers) | 7 | 8 |

Not re-pinned, adapted: tests/race/test_rail_snapshots.gd (a race of one racer: it now names
`SOLO_SNAPSHOT_VERSION`, still 7); tests/race/test_route_connectors.gd (its event loop leaves out
`draft_started` and `draft_ended`; every check of the hits and the recoveries is unchanged).

These edits are written but NOT run yet.

## 4. The first new suite

`tools/dev/run_tests -- --filter=test_slipstream_rules` -> exit 1

```
TEST_FAIL res://tests/flow/test_slipstream_rules.gd::test_each_bound_of_the_range_belongs_to_it_and_the_next_number_does_not -- gap 2.0, lateral 0.0, height 0.0: expected <0> (int) but got <1> (int)
TEST_FAIL_MORE ...::test_each_bound_of_the_range_belongs_to_it_and_the_next_number_does_not -- the far sides are other numbers than the bounds
TEST_FAIL res://tests/flow/test_slipstream_rules.gd::test_d5_every_assignment_of_the_roles_to_the_slots_gives_each_role_the_same_flow -- the chaser earns, roles in the slots [0, 1, 2] at 60 ticks per second
TEST_FAIL_MORE ... -- the third: 5, roles in the slots [0, 1, 2] at 60 ticks per second: expected <5> (int) but got <0> (int)
TEST_FAIL_MORE ... -- the chaser and the third differ, roles in the slots [0, 1, 2] at 60 ticks per second
(the same three lines at 120 ticks per second)
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=2 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=606
TESTS_SUMMARY suites=1 tests=7 failed=2
```

Passed in that run: `test_d1_a_draft_pays_nothing_for_half_a_second_then_three_per_second_and_twelve`,
`test_d1_both_sides_of_each_bound_decide_a_race`,
`test_d4_a_draft_changes_neither_the_combo_nor_its_grace_nor_the_speed`, `test_d4_a_full_meter_gets_nothing`,
`test_two_drafts_and_a_grant_of_one_tick_are_published_in_the_order_of_the_slots`. The two failures are
problems of the tests, not yet fixed (see the handover).

## 5. Session 3: the re-pins run, the three suites written (work in progress; session 3 returned `partial`)

`tools/dev/run_tests -- --filter=tests/race/` -> exit 0 (the re-pin edits of section 3, first run)

```
TESTS_LONG held_back=4 included=0
TESTS_DURATION run_msec=24058 since_engine_start_msec=24261
TESTS_INFO passed=148 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=18 tests=148 failed=0
```

Cause of the two failures of section 4, found by two debug runs (the debug lines are removed again):

```
DEBUG slot 0 s 257.71 speed 12.6 lateral 0.0 route 0 height 0.0 verdict 0 ticks 0 fin false
DEBUG slot 1 s 0.02538127108938 speed 1.49792017148463 lateral -2.2 route 0 height 0.0 verdict 0 ticks 0 fin false
DEBUG slot 2 s 0.02538127108938 speed 1.49792017148463 lateral 2.2 route 0 height 0.0 verdict 0 ticks 0 fin false
SCRIPT ERROR: Parse Error: Invalid operands "PackedInt32Array" and "Array" for "==" operator.
DEBUG typeof 28 values 0 0 0
DEBUG usec: 10 pairs 9137, 1000 idle pair ticks 41708, 1000 draft pair ticks 46266, 100 read+write 29987, 1000 solo ticks 19188
```

The D5 test had put every role into slot 0: the lists inside its constant `Array[PackedInt32Array]` are plain
arrays (`typeof` 28), and an index through a variable typed `PackedInt32Array` gave 0. The bound test had
literals of 17 digits, which GDScript reads as the bound itself. Both were faults of the tests; the rule was
not changed for them.

`tools/dev/run_tests -- --filter=test_slipstream_guards --long` -> exit 0 (first run of the guard suite, with
its long test)

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=814
TESTS_LONG held_back=0 included=1
TESTS_SUMMARY suites=1 tests=7 failed=0
```

`tools/dev/run_tests -- --filter=test_slipstream_snapshots` -> exit 1 in its first run: the test had pinned
the size of a pair after one paid point (`expected <1053> (int) but got <1069> (int)`; a paid key adds 16
bytes) and cut the bytes at a constant; the test was corrected (1053 before any point, 1069 after one), then
exit 0, `tests=5 failed=0`.

`tools/dev/run_tests -- --filter=tests/flow/` -> exit 0 (all three suites trimmed, before the speed-up of
`_judge_drafts`)

```
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=405
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=337
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=209
TESTS_LONG held_back=10 included=0
TESTS_DURATION run_msec=17345 since_engine_start_msec=17557
TESTS_INFO passed=110 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=22 tests=110 failed=0
```

After the speed-up of `RaceSimulation._judge_drafts` (the judge is asked only for a racer with a source inside
the forward gap; no change of behaviour):

`tools/dev/run_tests -- --filter=tests/flow/test_slipstream` -> exit 0

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=404
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=328
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=227
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=3 tests=18 failed=0
```

`tools/dev/run_tests -- --filter=tests/race/test_race_determinism` -> exit 0 (the re-pinned hashes hold)

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=2123
TESTS_SUMMARY suites=1 tests=5 failed=0
```

`tools/dev/run_tests -- --filter=tests/data/test_flow_defaults` -> exit 0 (with TD-059 written and the eight
draft cases of the "cannot run a race" test)

```
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=11 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=11 failed=0
```

`tools/dev/run_tests -- --filter=test_interface_document` -> exit 1, `tests=6 failed=1`: 28 differences, all of
them declarations of this task that docs/ARCHITECTURE.md section 4 does not hold yet (`RacerState.draft`,
`RaceState.writes_drafts`, `RaceSimulation.SNAPSHOT_VERSION` 8, `SOLO_SNAPSHOT_VERSION`,
`snapshot_version_of`, the two `RaceEvents` constants with `ORDER` and `FLOW_TYPES`, the eight `FlowConfig`
exports, six `SkillLog` constants, `FlowChange.Kind`). NOT fixed yet.

NOT run in session 3: `tools/dev/import`, the whole default run, the long run, the mutation runs. No acceptance
criterion is claimed.

## 6. Session 4: documents, hygiene, the first bite run (work in progress; session 4 returned `partial`)

`tools/dev/import` -> exit 0 (start of the session; the classes registered, no error line).

`tools/dev/run_tests -- --filter=test_interface_document` -> exit 0, after docs/ARCHITECTURE.md got section 4.28
(the blocks of `DraftState` and `SlipstreamJudge`) and both classes were added to `IMPLEMENTED`:

```
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=6 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene/` -> exit 1 in its first run on the new files: 13 lines over 100
columns (`res://scripts/flow/slipstream_judge.gd:76` 102; `res://tests/data/test_flow_defaults.gd:146` 101;
`res://tests/flow/test_slipstream_guards.gd:88` 103 and `:99` 102; `res://tests/flow/test_slipstream_rules.gd:288`
and `:296` 101; `res://tests/flow/test_slipstream_snapshots.gd:37` 102, `:112` 105, `:114` 103, `:133` 102, `:157`
102, `:198` 101, `:238` 101; `findings: expected <0> but got <13>`). Each line was wrapped; no behaviour changed
(in `slipstream_judge.gd` the one-line conditional of `shift` became an `if`). Then:

`tools/dev/run_tests -- --filter=tests/hygiene/` -> exit 0

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=3894
TESTS_SUMMARY suites=1 tests=7 failed=0
```

`tools/dev/run_tests -- --filter=tests/flow/test_slipstream` -> exit 0 (after the wrapping)

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=418
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=336
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=211
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=3 tests=18 failed=0
```

`tools/dev/run_tests -- --filter=tests/data/test_flow_defaults` -> exit 0, `tests=11 failed=0`.

### 6.1 Bite runs (rule 6 of docs/TESTING_GUIDE.md section 9.2)

Each mutation is marked `MUTATION`, run with `tools/dev/run_tests -- --filter=tests/flow/test_slipstream` and
reverted. ONE of the planned ten is done:

| Mutation | Result |
|---|---|
| The delay one tick longer (`_delay_ticks = seconds_to_ticks(draft_delay_seconds) + 1` in `SlipstreamJudge._init`) | exit 1, `TESTS_SUMMARY suites=3 tests=18 failed=15` (rules `tests=7 failed=6`, snapshots `tests=5 failed=4`, the rest in the guards). Lines of it: `a new encounter starts, at 60 ticks per second: expected <["30 draft_started started 0"]> but got <["31 draft_started started 0"]>`; `and pays its first point, at 60 ticks per second: expected <[50]> but got <[]>`; `FLOW of the racer behind, stint 2, at 60 ticks per second: expected <3> (int) but got <2> (int)`; `the snapshot lies inside an encounter, at 60 ticks per second: expected <[57, 21, 1, 1]> but got <[57, 18, 1, 1]>` |

After the revert: a search for `MUTATION` in `scripts/**/*.gd` and `tests/**/*.gd` finds nothing. The three suites
were NOT run again after that revert (the reverted line is the line as it was in the green run above).

NOT run in session 4: the whole default run, the long run, the other nine bite runs, the last `tools/dev/import`.
No acceptance criterion is claimed.
