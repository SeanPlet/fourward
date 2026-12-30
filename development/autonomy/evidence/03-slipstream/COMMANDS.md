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
