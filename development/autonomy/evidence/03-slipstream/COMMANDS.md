# 03-slipstream: commands and their outputs

Every line below is a command that was run and what it printed, in the order of the sessions of the task
(the headings of sections 5 to 8 still say "work in progress": they are the record of their session).

- Section 1: the default run before the first change (`run_msec=58278`). Section 2: the first run on the new
  code. Section 3: the re-pins, each with old and new value. Sections 4 and 5: the three suites.
- Section 6: documents, hygiene, and in 6.1 the ten bite runs (each caught, each reverted).
- Section 7: the whole runs and the probes of sessions 5 and 6. Section 8: the loop of a minute at 60 ticks per
  second moves to the long run.
- Section 9: the whole runs of session 7 (its headings say "final": it is the tree before the two comparisons
  of section 12, whose game code is the final one), the long run of that tree, and in 9.5 the table of every whole
  default run. Section 10: session 8 (a fresh reading of the code, two more probes, a counting probe that was
  taken out again). Section 11: the acceptance criteria and where each is proved.
- Section 12: sessions 9 and 10. One whole run counted by a probe (taken out again), two suites of earlier tasks
  that now compare bytes where they compared hashes, a writer probe (not kept), and the final runs: the import,
  three whole default runs one after the other, and the long run.

**Final state (section 12): `tools/dev/import` exit 0; the four whole default runs of the final tree exit 0 with
`TESTS_SUMMARY suites=135 tests=983 failed=0` and `TESTS_HELD files=73 changed=0`, in `run_msec=59279`, `59247`,
`59940` and `59950`; the long run exit 0 with `tests=1002 failed=0` in `run_msec=102931`. The acceptance criterion
"run_msec recorded under 60 s" is met in each of the four runs, by 50 to 753 ms: there is no headroom, and runs of
one tree differ by 0.5 to 0.9 s. The four whole runs of the tree of section 9 were over 60 s (60101, 60149, 60561 and
60356 ms, section 9.5).**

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

Each mutation is marked `MUTATION`, run and reverted. The first (session 4) ran against the three suites
(`tools/dev/run_tests -- --filter=tests/flow/test_slipstream`); the other nine (session 6) each against the one
test named in its row, `tools/dev/run_tests -- --filter=<suite file>::<start of the test name>`, so that the output
stays short. All ten are caught:

| Mutation | Result |
|---|---|
| The delay one tick longer (`_delay_ticks = seconds_to_ticks(draft_delay_seconds) + 1` in `SlipstreamJudge._init`) | exit 1, `TESTS_SUMMARY suites=3 tests=18 failed=15` (rules `tests=7 failed=6`, snapshots `tests=5 failed=4`, the rest in the guards). Lines of it: `a new encounter starts, at 60 ticks per second: expected <["30 draft_started started 0"]> but got <["31 draft_started started 0"]>`; `and pays its first point, at 60 ticks per second: expected <[50]> but got <[]>`; `FLOW of the racer behind, stint 2, at 60 ticks per second: expected <3> (int) but got <2> (int)`; `the snapshot lies inside an encounter, at 60 ticks per second: expected <[57, 21, 1, 1]> but got <[57, 18, 1, 1]>` |

| The cap 13 (`_cap = config.draft_encounter_cap_flow + 1` in `SlipstreamJudge._init`); filter `test_slipstream_rules.gd::test_d1_a_draft_pays` | exit 1, `tests=1 failed=1`: `the ticks of the twelve points, at 60 ticks per second: expected <[50, 70, 90, 110, 130, 150, 170, 190, 210, 230, 250, 270]> but got <[50, ..., 270, 290]>`; `exactly 12 FLOW, at 60 ticks per second: expected <12> (int) but got <13> (int)`; `expected <["30 draft_started started 0", "270 draft_ended capped 12"]> but got <["30 draft_started started 0", "290 draft_ended capped 13"]>`; the same at 120 (`540` / `580`) |
| The renewal one tick early (`_renewal_ticks = seconds_to_ticks(draft_renewal_seconds) - 1`); filter `test_slipstream_guards.gd::test_d2_an_encounter` | exit 1, `tests=1 failed=1`: `one tick before the renewal, at 60 ticks per second: expected <[12, 119, 0]> but got <[0, 0, 0]>`; `no point of a new encounter, at 60 ticks per second: expected <[]> but got <[50]>`; `and no draft that starts: expected <[]> but got <["30 draft_started started 0"]>`; the same at 120 (`[12, 239, 0]`, `[100]`) |
| The route test off (`if rival.route_id != motion.route_id:` -> `if false:` in `verdict_among`); filter `test_slipstream_guards.gd::test_d3_a_rival_on_another_route` | exit 1, `tests=1 failed=1`: `no point, at 60 ticks per second: expected <[]> but got <[50]>`; `no FLOW: expected <0> (int) but got <1> (int)`; `the verdict: expected <[0, 2]> but got <[50, 1]>`; `one record with the reason: expected <["draft/other_route"]> but got <["draft/started", "granted/paid"]>`; the same at 120 |
| The level test off (`elif false:` for the height comparison); filter `test_slipstream_guards.gd::test_d3_a_rival_on_another_level` | exit 1, `tests=1 failed=1`: `no point, at 60 ticks per second: expected <[]> but got <[50]>`; `the verdict: expected <[0, 3]> but got <[50, 1]>`; `one record with the reason: expected <["draft/other_level"]> but got <["draft/started", "granted/paid"]>`; the same at 120 |
| The wall test off (`elif false:` for `_wall_between`); filter `test_slipstream_guards.gd::test_d3_a_solid_proxy` | exit 1, `tests=1 failed=1`: `no point through the wall, at 60 ticks per second: expected <[]> but got <[50]>`; `the verdict: expected <[0, 4]> but got <[50, 1]>`; `one record with the reason: expected <["draft/wall"]> but got <["draft/started", "granted/paid"]>`; the same at 120 |
| A draft point as a skill grant (`SkillEvent.passive(key, 1)` -> `SkillEvent.skill(key, 1, RewardGroup.Kind.HAZARD, 1)` in `SlipstreamJudge._draft`); filter `test_slipstream_rules.gd::test_d4_a_draft` | exit 1, `tests=1 failed=1`: `ticks in which combo, grace, position or speed differ, at 60 ticks per second: expected <0> (int) but got <61> (int)`; `the grace ran out on time: expected <89> (int) but got <110> (int)`; `the combo expired: expected <0> (int) but got <3> (int)`; the same at 120 (`121`, `179` / `220`). The same filter on the unchanged tree just before: exit 0, `tests=1 failed=0` |
| The pre-check of `RaceSimulation._judge_drafts` with half the gap (`_draft_max_gap = flow_config.draft_max_gap_m * 0.5` in `setup`); filter `test_slipstream_rules.gd::test_d1_both_sides` | exit 1, `tests=1 failed=1`: `the first point, gap 8.0000000000 m, lateral 0.0000000000 m, 60 ticks/s: expected <[50]> but got <[]>`; `the first point, gap 5.0000000000 m, lateral -0.8000000000 m, 60 ticks/s: expected <[50]> but got <[]>`; the same at 120 |
| A racer that finished in this tick kept as a source (the two `append` lines of `_draft_sources` and `_source_s` run for every racer that raced at the start of the tick); filter `test_slipstream_snapshots.gd::test_a_draft_ends` | exit 1, `tests=1 failed=1`: `the draft ends with the race of the rival, at 60 ticks per second: expected <["30 draft_started started 0", "52 draft_ended out_of_range 1"]> but got <["30 draft_started started 0"]>`; `and no draft: expected <[]> but got <["1 draft_ended out_of_range 1"]>`; the same at 120 (`102`) |
| D5, the draft of each racer decided inside the loop of the racers, before the later racers have moved (the pass after the loop switched off); filter `test_slipstream_rules.gd::test_d5` | exit 1, `tests=1 failed=1`: `what each role got, roles in the slots [1, 0, 2] at 60 ticks per second: expected <["meter 0", "40 draft_started [&"started"] 0; 60 flow_granted [&"paid", &"draft"] 1; meter 1", ...> but got <["meter 0", "30 draft_started [&"started"] 0; 50 flow_granted [&"paid", &"draft"] 1; meter 1", ...>`; also for the slots `[2, 0, 1]` and `[2, 1, 0]`, and the same three at 120 (`80` / `60`): the three assignments in which the leader moves after its chaser |

After the last revert (session 6): a search for `MUTATION` in `scripts/`, `tests/`, `scenes/` and `resources/`
(`*.gd`, `*.tres`, `*.tscn`) finds nothing, and

`tools/dev/run_tests -- --filter=tests/flow/test_slipstream` -> exit 0

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=409
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=334
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=222
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=8465 since_engine_start_msec=8681
TESTS_INFO passed=18 skipped=0 engine_warnings=0 filter=tests/flow/test_slipstream
TESTS_SUMMARY suites=3 tests=18 failed=0
```

NOT run in session 4: the whole default run, the long run, the other nine bite runs, the last `tools/dev/import`.

## 7. Sessions 5 and 6: the whole runs and the time of the default run (work in progress)

### 7.1 Session 5: the first whole default run since the re-pins

`tools/dev/import` -> exit 0. `tools/dev/run_tests` -> exit 0

```
TESTS_HELD files=73 changed=0
TESTS_LONG held_back=18 included=0
TESTS_DURATION run_msec=60101
TESTS_SUMMARY suites=135 tests=983 failed=0
```

The time of every test of that run, sorted: `test_times_session5.txt` in this folder (guards 393 ms, rules 334 ms,
snapshots 207 ms; `tests/hygiene/test_scripts.gd` 3512 ms).

### 7.2 Session 6: three probes for the time (none is a suite; nothing of the game or of a test was changed for them)

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/hash_probe.gd` -> exit 0 (a
FNV-1a 64 loop that splits the value at bit 40, against `SimHash`: equal values, no reliable gain)

```
HASH_PROBE_TIME bytes=512 rounds=2000 fnv_now_usec=110280 candidate_usec=109874 hash_bytes_usec=120594
HASH_PROBE_TIME bytes=1053 rounds=2000 fnv_now_usec=255403 candidate_usec=234056 hash_bytes_usec=214380
HASH_PROBE_TIME bytes=2053 rounds=2000 fnv_now_usec=447158 candidate_usec=364010 hash_bytes_usec=455780
HASH_PROBE compared=2106 failures=0
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/time_probe.gd` -> exit 0 (a
tick, the bytes and the hash of a state at 60 ticks per second, 1000 rounds each; the loop of `SimHash` against
one byte and two bytes per pass with the split at bit 40, best of five)

```
TIME_PROBE racers=1 bytes=512 rounds=1000 step_usec=16172 snapshot_usec=21936 state_hash_usec=74903 fnv_now_usec=37009 fnv_single_usec=42357 fnv_paired_usec=41402
TIME_PROBE racers=4 bytes=2053 rounds=1000 step_usec=81658 snapshot_usec=101216 state_hash_usec=296658 fnv_now_usec=207922 fnv_single_usec=189154 fnv_paired_usec=207424
TIME_PROBE compared=2105 failures=0
```

So `scripts/core/sim_hash.gd` stays as it is: the other loops give the same values and are not faster.

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/load_probe.gd` -> exit 0 (is a
test script compiled again when it is loaded after its only reference was dropped? No: the engine keeps it)

```
LOAD_PROBE res://tests/movement/test_no_tunnelling.gd loaded=true first_usec=195489 cached_after_drop=true second_usec=9 while_held_usec=4 same=true
LOAD_PROBE res://tests/race/test_race_simulation.gd loaded=true first_usec=465751 cached_after_drop=true second_usec=7 while_held_usec=3 same=true
LOAD_PROBE res://tests/race/race_kit.gd loaded=true first_usec=8 cached_after_drop=true second_usec=3 while_held_usec=5 same=true
LOAD_PROBE res://tests/flow/test_slipstream_rules.gd loaded=true first_usec=80938 cached_after_drop=true second_usec=10 while_held_usec=7 same=true
LOAD_PROBE res://tests/ui/test_race_hud.gd loaded=true first_usec=259135 cached_after_drop=true second_usec=6 while_held_usec=4 same=true
LOAD_PROBE res://tests/input/test_race_input_sampler.gd loaded=true first_usec=61159 cached_after_drop=true second_usec=6 while_held_usec=3 same=true
```

So holding the scripts that the hygiene suite loads would save nothing: every script is compiled once per run.

### 7.3 Session 6: the long run (after the ten bite runs were reverted)

`tools/dev/run_tests -- --long` -> exit 0

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=765
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=343
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=231
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=14206 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=9765 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=8998 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4887 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=4702 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4301 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=7 msec=4095 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3495 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=9 msec=3459 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=10 msec=3382 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=0 included=18
TESTS_DURATION run_msec=102713 since_engine_start_msec=102932
TESTS_INFO passed=1001 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=1001 failed=0
```

No pin of a long test failed in that run (`failed=0`), so the long run needed no re-pin beyond those of section 3.

### 7.4 Session 6: import and the default run A (the tree of sections 1 to 6, no mutation in it)

`tools/dev/import` -> exit 0 (it registered `SlipstreamJudge` and `RaceSimulation` again; no error line).

`tools/dev/run_tests` -> exit 0, but 149 ms over the rule of 60 s

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=413
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=330
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=213
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5650 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4348 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3490 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2222 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2181 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2113 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1964 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1379 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1349 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1338 suite=res://tests/movement/test_hazard_run.gd
TESTS_LONG held_back=18 included=0
TESTS_DURATION run_msec=60149 since_engine_start_msec=60366
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

Where the time over the baseline of section 1 (58278 ms) is, against the suite times of the runs before this
task (`development/autonomy/evidence/03-rail-grinding-fix1-1/COMMANDS.md`, the `TESTS_SLOWEST` lines at its lines
165 to 174 and 240 to 249): the three new suites 956 ms; `tests/hygiene/test_scripts.gd` 3490 against 3439 to 3470; the suites
of races with rivals, whose states are 8.7 % longer and whose ticks hold the pass of the slipstream:
`test_race_progress.gd` 2113 against 1925 to 1982, `test_race_simulation.gd` 2181 against 2014 to 2130,
`test_race_determinism.gd` 1964 against 1844 to 2011. The runs before this task varied by 0.87 s (57949 to 58820).

## 8. Session 6: the loop of a minute at 60 ticks per second moves to the long run (work in progress)

Rule 5 of docs/TESTING_GUIDE.md section 5 ("a test of whole-race length ... may leave the default run for the long
run"), applied to a test of this task because the default run of section 7.4 is over 60 s. In
`tests/flow/test_slipstream_guards.gd`: `_swap_loop(rate, seconds)` with the table `LOOP_TOTALS`;
`test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_60` is now in `LONG_TESTS` beside
the one at 120; new in the default run: `test_d2_leaders_who_swap_for_one_round_earn_twelve_per_separated_encounter_at_60`
(one round of the same loop, 14 s: the stints of 5 s, 1.5 s, 5 s and 2.5 s pay 12, 3, 0 and 6; totals 12 and 9;
drafts started 1 and 2; ended once at the cap and once by the swap). No other file was changed for it.

`tools/dev/run_tests -- --filter=test_slipstream_guards --long` -> exit 0

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=835
TESTS_LONG held_back=0 included=2
TESTS_SUMMARY suites=1 tests=8 failed=0
```

`tools/dev/run_tests -- --filter=test_slipstream_guards` -> exit 0 (what the default run selects: 277 ms, against
409 to 418 ms before the move)

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=277
TESTS_LONG held_back=2 included=0
TESTS_SUMMARY suites=1 tests=6 failed=0
```

Bite run of the new test (the cap 13, `_cap = config.draft_encounter_cap_flow + 1` in `SlipstreamJudge._init`,
marked `MUTATION`): `tools/dev/run_tests -- --filter=test_slipstream_guards.gd::test_d2_leaders_who_swap_for_one_round`
-> exit 1, `tests=1 failed=1`: `FLOW of the racer behind, stint 1, 14 s at 60 ticks per second: expected <12> (int)
but got <13> (int)`; `FLOW of the two in the loop, 14 s at 60 ticks per second: expected <[12, 9]> (Array) but got
<[13, 9]> (Array)`; `drafts that ended: at the cap, and by the swap, 14 s at 60 ticks per second: expected
<[1, 1, 0, 2]> (Array) but got <[0, 1, 0, 2]> (Array)`. Reverted; a search for `MUTATION` in `scripts/`, `tests/`,
`scenes/` and `resources/` finds nothing.

NOT done in session 6 (the handover holds the steps): the whole default run and the whole long run AFTER this move
(the three suites were not run together after the revert of that last mutation; the reverted line is the line of
the green runs above); `tools/dev/import` after it; the documents that name the loop and the count of long tests
(docs/TESTING_GUIDE.md rule 5 of section 5 and section 9.1, docs/FLOW_SYSTEM.md section 21) and those that cite the
final runs (docs/TESTING_GUIDE.md section 1, KI-066 and section J of docs/KNOWN_ISSUES.md, the Phase 03 task log of
docs/DEVELOPMENT_STATUS.md). The acceptance criterion "run_msec recorded under 60 s" is NOT met yet.

## 9. Session 7: the whole runs after the move, one more probe, the final default run

The tree at the start of session 7 is the tree of section 8 (`git status --short` equal to the list of the task; a
search for `MUTATION` in `*.gd`, `*.tres` and `*.tscn` finds nothing).

### 9.1 Import and the first whole default run after the move

`tools/dev/import` -> exit 0 (it registered `SlipstreamJudge` again; no error line).

`tools/dev/run_tests` -> exit 0, but 561 ms over the rule of 60 s

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=268
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=346
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=224
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5598 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4319 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3476 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2248 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2239 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2139 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2085 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1368 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=9 msec=1364 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1306 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=60561 since_engine_start_msec=60778
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

The `TEST_SUITE_TIME` lines of that run add up to 58047 ms: about 2.5 s of the run lie outside the suites.

### 9.2 Probe: what the held data files cost (not a suite; nothing of the game or of a test was changed for it)

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/hold_probe.gd` -> exit 0 (it loads
every file that `tests/harness/data_hold.gd` holds, in a new process, and times the load and the fingerprint of each
and a second fingerprint pass; its first lines)

```
HOLD_PROBE files=73 find_usec=15829 load_usec=2081058 fingerprint_usec=44602 second_pass_usec=42730
HOLD_PROBE_FILE fingerprint_usec=9772 load_usec=3821 res://resources/ui/fourward_theme.tres
HOLD_PROBE_FILE fingerprint_usec=7872 load_usec=3631 res://scenes/characters/placeholder_racer.tscn
HOLD_PROBE_FILE fingerprint_usec=3623 load_usec=1160 res://scenes/ui/race_hud.tscn
HOLD_PROBE_LOAD load_usec=782542 fingerprint_usec=111 res://scenes/app/game_manager.tscn
HOLD_PROBE_LOAD load_usec=354727 fingerprint_usec=98 res://scenes/benchmark/benchmark.tscn
HOLD_PROBE_LOAD load_usec=227958 fingerprint_usec=3370 res://resources/benchmark/stress_flow_race.tres
HOLD_PROBE_LOAD load_usec=183480 fingerprint_usec=102 res://scenes/capture/flow_capture.tscn
HOLD_PROBE_LOAD load_usec=133480 fingerprint_usec=84 res://scenes/benchmark/latency_probe.tscn
HOLD_PROBE_LOAD load_usec=81577 fingerprint_usec=99 res://scenes/debug/debug_tools.tscn
```

So the time outside the suites is the first load of the held files, 2.08 s, almost all of it in the scenes whose
scripts are compiled by that load (the suites would compile them otherwise); the two fingerprint passes cost 45 and
43 ms. Nothing can be saved there with the proof of the hold kept.

Read again in session 7 for the time, with nothing avoidable of a size that matters found: `tests/harness/runner.gd`,
`scripts/core/sim_hash.gd` (the loop of two bytes of section 7.2 has fewer operations and was not faster),
`scripts/race/clean_finish_checker.gd`, `RaceSimulation.step`, `FlowEconomy.before_movement`, `speed_multiplier` and
`after_movement`, `RaceProgressTracker.advance` and `rank`, the loops of `tests/race/test_recorded_scripts.gd`, and
the uses of `state_hash()` in `tests/race/test_race_simulation.gd` and `test_race_determinism.gd`.

### 9.3 The long run (after the edits of docs/FLOW_SYSTEM.md section 21.8 and docs/TESTING_GUIDE.md for the move)

`tools/dev/run_tests -- --long` -> exit 0

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=806
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=329
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=227
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=14344 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=9813 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=9004 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4914 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=4730 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4317 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=7 msec=4218 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3557 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=9 msec=3460 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=3189 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=0 included=19
TESTS_DURATION run_msec=102854 since_engine_start_msec=103070
TESTS_INFO passed=1002 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=1002 failed=0
```

Both loops of a minute passed in it (the guard suite has 8 tests there), and no pin of a long test failed.

### 9.4 The final default run (after the last edit of a file that a test reads)

Tests read `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md` and `docs/FLOW_SYSTEM.md` and no other document (a search
for `"res://docs/` in `tests/`). The last edit of one of them, of a script, of a test or of a data file was the row
"D2 the loop of the leaders" of docs/FLOW_SYSTEM.md section 21.8, before the run of 9.3. The edits after this run
are in docs/TESTING_GUIDE.md, docs/KNOWN_ISSUES.md, docs/DEVELOPMENT_STATUS.md, this file and the handover.

`tools/dev/run_tests` -> exit 0, but 356 ms over the rule of 60 s

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=256
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=326
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=222
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5668 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4394 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3486 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2248 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2199 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2140 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1993 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1382 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1380 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1356 suite=res://tests/movement/test_hazard_field.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=60356 since_engine_start_msec=60572
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

### 9.5 The time of the default run: every whole run of the task since the re-pins

| Run | `run_msec` | `TESTS_LONG held_back` | The three suites | Section |
|---|---|---|---|---|
| Before the task (HEAD fc17aa1, 132 suites, 965 tests) | 58278 | 17 | none | 1 |
| Session 5 | 60101 | 18 | 934 ms | 7.1 |
| Session 6, run A | 60149 | 18 | 956 ms | 7.4 |
| Session 7, after the loop of a minute at 60 ticks per second left for the long run | 60561 | 19 | 838 ms | 9.1 |
| Session 7, the last run of the tree of this section | 60356 | 19 | 804 ms | 9.4 |
| Session 9, with the counting probe in four files (exit 1 for the probe's own lines) | 61651 | 19 | 868 ms | 12.1 |
| **Session 9, the final tree: two suites of earlier tasks compare bytes in place of hashes** | **59279** | 19 | 827 ms | 12.3 |
| **Session 10, the final tree, run 1** | **59247** | 19 | 815 ms | 12.5 |
| **Session 10, the final tree, run 2** | **59940** | 19 | 834 ms | 12.5 |
| **Session 10, the final tree, run 3** | **59950** | 19 | 818 ms | 12.5 |

Every run but the one with the probe is green (`suites=135 tests=983 failed=0`, `TESTS_HELD files=73 changed=0`).
The four runs of the tree of this section (sessions 5 to 7) are over 60000 ms, by 101 to 561 ms. **The four runs of
the final tree (sessions 9 and 10) are under 60000 ms, by 50 to 753 ms: the acceptance point "run_msec recorded
under 60 s" is met in each of them.** Their mean is 59604 ms and they spread over 703 ms, so the point has no
headroom: a further run of the same tree can pass 60 s. This is recorded in KI-066 (docs/KNOWN_ISSUES.md sections C
and J, still OPEN) and in the time note of docs/TESTING_GUIDE.md section 1. What was done and tried: rule 5 for the
loop of a minute at 60 ticks per second (section 8), the probes of sections 7.2, 9.2 and 10, the reading named in
9.2, and section 12. A task of its own for the test time is proposed in the result of this task.

Session 8 measured further (section 10) and wrote the row of the task in the Phase 03 task log of
docs/DEVELOPMENT_STATUS.md; session 10 rewrote the result of that row.

## 10. Session 8: a fresh reading, two more probes, the set-ups counted

No file of the game, of a test or of the data differs from the tree of section 9.4 at the end of this section.

### 10.1 The start, and a reading of the code

`git status --short` -> the list of the task (25 changed files, the new files of `scripts/flow` and `tests/flow`,
the evidence folder and the handover). A search for `MUTATION` in `*.gd`, `*.tres` and `*.tscn` -> nothing.

`scripts/flow/slipstream_judge.gd`, `scripts/flow/draft_state.gd` and all of `scripts/race/race_simulation.gd` were
read again against `docs/plans/PHASE_03.md` section 4.4, by a session that had not written them. No defect found:
every bound belongs to the range; the verdict does not depend on the order of the sources; the cap and the
renewal are kept per racer, not per pair of racers; `FlowConfig._draft_problems` refuses a `draft_min_gap_m` that
is not positive, so the wall test divides by no zero; the reach of a proxy in the judge is the one of
`RaceCourse.reach_start` and `reach_end`.

### 10.2 Probe: where one tick of a recorded race goes (not a suite; nothing of the game or of a test changed)

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/tick_probe.gd` -> exit 0

```
TICK_PROBE script=clean_01 rate=120 ticks=7590 full_usec=257059 step_usec=168245 move_usec=49118 write_usec=13872 copy_usec=19044 observe_usec=60358 race_s=720.093471130038 move_s=720.093471130038
```

Best of three, for the clean script `clean_01` at 120 ticks per second as `tests/race/test_recorded_scripts.gd`
plays it. One tick of the loop of `RaceKit.play` costs 33.9 us: the movement of the racer alone 6.8 us (it ends
at the same position as the race, to the last digit), the rest of `RaceSimulation.step` 13.6 us (FLOW, validator,
progress, events: many short statements, no single avoidable cost was found in them), the frame of the script
player 1.8 us, `CleanFinishChecker.observe` 8.0 us (its copy of the racer 2.5 us), the loop of `run_race` 3.8 us.

### 10.3 Probe: what one set-up of a race costs (not a suite; nothing of the game or of a test changed)

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/setup_probe.gd` -> exit 0

```
SETUP_PROBE racers=1 rounds=200 make_setup_usec=10470 make_race_usec=763198 setup_problems_usec=396820 course_problems_usec=383198 build_proxies_usec=168193 hazard_field_usec=107174 validator_usec=34217 read_state_usec=4337 proxies=70
SETUP_PROBE racers=4 rounds=200 make_setup_usec=9899 make_race_usec=799577 setup_problems_usec=398915 course_problems_usec=382613 build_proxies_usec=179543 hazard_field_usec=107175 validator_usec=33829 read_state_usec=18613 proxies=70
```

One set-up of a race on the greybox course costs 3.8 ms: `RaceSetup.problems()` 2.0 ms (`RaceCourse.problems()`
1.9 ms, which builds the 70 proxies), `RaceCourse.build_proxies()` a second time in `RaceSimulation.setup`
0.84 ms, `HazardField` 0.54 ms, the validator 0.17 ms.

### 10.4 The set-ups of the two areas that step most races, counted with a probe that was taken out again

For these two runs only, counters marked `MUTATION PROBE` stood in `scripts/race/race_simulation.gd` (`setup`),
`scripts/race/race_course.gd` (`problems`), `scripts/race/clean_finish_checker.gd` (`_init`) and a line
`TESTS_PROBE` in `tests/harness/runner.gd`.

`tools/dev/run_tests -- --filter=tests/race/` -> exit 0

```
TESTS_LONG held_back=4 included=0
TESTS_PROBE setups=524 setup_usec=844807 course_problems=670 course_problems_usec=526372 course_rows=7360 checkers=38 checker_usec=51062 frames=18
TESTS_DURATION run_msec=23523 since_engine_start_msec=24230
TESTS_INFO passed=148 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=18 tests=148 failed=0
```

`tools/dev/run_tests -- --filter=tests/flow/` -> exit 0

```
TESTS_LONG held_back=11 included=0
TESTS_PROBE setups=284 setup_usec=182497 course_problems=297 course_problems_usec=97800 course_rows=1527 checkers=6 checker_usec=10692 frames=22
TESTS_DURATION run_msec=16949 since_engine_start_msec=17667
TESTS_INFO passed=110 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=22 tests=110 failed=0
```

The 808 set-ups of the two areas cost 1.03 s in all (most are on small courses). One build of the proxies per
set-up and cheaper course checks would save 0.4 to 0.5 s at best: no robust margin against a gap of 0.10 to
0.56 s and a spread of 0.46 to 0.87 s between runs. **Decision: nothing of the game or of a test is changed for
the time in this task.** Also looked at and left: the sleep that a headless run adds to a short frame
(`OS.low_processor_usage_mode_sleep_usec`, 6900 by default); 21 lines of `tests/` wait (`await`), so it is worth
0.5 to 0.8 s at most, and a test of the driver in the tree depends on the length of a frame.

### 10.5 The probe taken out, and the checks after it

A search for `MUTATION|_probe|TESTS_PROBE` in `scripts/`, `tests/`, `scenes/` and `resources/` -> no line of the
probe (only names such as `latency_probe` of other tasks).

`git status --short scripts/race tests/harness` -> the four files of the task alone, so `race_course.gd`,
`clean_finish_checker.gd` and `tests/harness/runner.gd` are the files of HEAD again

```
 M scripts/race/race_events.gd
 M scripts/race/race_simulation.gd
 M scripts/race/race_state.gd
 M scripts/race/racer_state.gd
```

`tools/dev/import` -> exit 0 (it registered `CleanFinishChecker`, `RaceCourse` and `RaceSimulation` again; no error
line).

`tools/dev/run_tests -- --filter=tests/architecture/` -> exit 0, `TESTS_SUMMARY suites=3 tests=32 failed=0`,
`TESTS_DURATION run_msec=8804` (the interface document suite: the public declarations of `RaceSimulation` are the
ones of the architecture document again).

`tools/dev/run_tests -- --filter=tests/flow/test_slipstream` -> exit 0

```
TEST_SUITE res://tests/flow/test_slipstream_guards.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_guards.gd msec=267
TEST_SUITE res://tests/flow/test_slipstream_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_rules.gd msec=329
TEST_SUITE res://tests/flow/test_slipstream_snapshots.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_slipstream_snapshots.gd msec=229
TESTS_LONG held_back=2 included=0
TESTS_DURATION run_msec=8325 since_engine_start_msec=8529
TESTS_INFO passed=18 skipped=0 engine_warnings=0 filter=tests/flow/test_slipstream
TESTS_SUMMARY suites=3 tests=18 failed=0
```

`tools/dev/run_tests -- --filter=tests/hygiene/` -> exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`,
`TESTS_DURATION run_msec=9170`.

**No whole default run and no long run were made in session 8.** The last whole default run is the one of
section 9.4 (60356 ms), on the scripts, tests and data that the tree holds again.

## 11. The acceptance criteria and where each is proved

| Criterion | Status | Where |
|---|---|---|
| D1: nothing for 0.5 s, then 3 FLOW per second, exactly 12 per encounter, both rates, both sides of the bounds 2 m, 8 m and 0.8 m | met | `tests/flow/test_slipstream_rules.gd` (sections 5, 9 and 10.5); bite runs of the delay, the cap and the pre-check of the gap (6.1) |
| D2: no new encounter before 2 s outside the range; the loop of the leaders pays at most 12 per separated encounter | met | `tests/flow/test_slipstream_guards.gd`: the renewal to the tick at both rates and one round of the loop in the default run (8, 9.1, 9.4, 10.5), the minute at both rates in the long run (9.3); bite runs of the renewal and of the cap in the loop (6.1, 8) |
| D3: nothing across routes or levels, through a solid proxy, behind a hazard | met | `tests/flow/test_slipstream_guards.gd` (5, 9, 10.5); bite runs of the route, the level and the wall test (6.1) |
| D4 and D5: the combo and its grace never change, a full meter gets nothing, every assignment of the slots gives the same FLOW | met | `tests/flow/test_slipstream_rules.gd` (5, 9, 10.5); bite runs of the skill grant and of the pass inside the loop of the racers (6.1) |
| D6: a restore or a replay inside an encounter pays nothing twice; solo races keep their hashes; the regression anchor holds; every re-pinned hash with old and new value | met | `tests/flow/test_slipstream_snapshots.gd` (5, 9, 10.5); the solo pins passed unchanged in every whole run (2, 9) and in 10.4; the re-pins in section 3 and in `docs/TESTING_GUIDE.md` section 9.3 |
| `tools/dev/import` and `tools/dev/run_tests` exit 0 with `failed=0` | met | 12.5 and 12.6 (the import, three whole default runs and the long run of the final tree); 12.3; before the two comparisons 9.1, 9.3, 9.4 and 10.5 |
| `run_msec` recorded under 60 s | met, without headroom | 12.3 and 12.5: 59279, 59247, 59940 and 59950 ms in the four whole default runs of the final tree (50 to 753 ms under; 58278 before the task). 9.5: the four runs of the tree before the two comparisons of 12.2 were 60101 to 60561 ms. Runs of one tree differ by 0.5 to 0.9 s, so a further run can pass 60 s; what was tried is in 7.2, 8, 9.2, 10.2 to 10.4 and 12.4 |

## 12. Sessions 9 and 10: the whole run counted, two byte comparisons, a writer probe, the final runs

Session 9 returned `partial` after section 12.3; session 10 wrote sections 12.4 to 12.7 and the head of this file,
the table of 9.5 and section 11 as they stand.

### 12.1 One whole default run with a counting probe (taken out again)

Counters marked `MUTATION PROBE` stood in `scripts/core/sim_hash.gd`, `scripts/race/race_simulation.gd`,
`scripts/race/clean_finish_checker.gd` and `tests/harness/runner.gd` for this run only; the runner wrote one line per
suite into `whole_run_probe.txt` of this folder (calls / microseconds; for `hash` calls / bytes / microseconds).

`tools/dev/import` -> exit 0. `tools/dev/run_tests` -> exit 1 (the probe's own lines: the interface document test named
the wrappers), `TESTS_SUMMARY suites=135 tests=983 failed=3`, `TESTS_HELD files=73 changed=0`,
`TESTS_LONG held_back=19 included=0`, `TESTS_DURATION run_msec=61651` (with the cost of the probe). Last line of the file:

```
PROBE <run> suite_usec=0 hash=19407/18995409/2418821 solo_step=537790/11053209 multi_step=95210/4572290 snap=17409/1035211 restore=3157/410741 copy=124128/2453160 setup=941/1423633 observe=205429/1872177 state_hash=11065 frames=221
```

Of one default run: the steps of the races 15.6 s, `copy_state_to` 2.45 s, hashing 2.42 s (19 MB), `CleanFinishChecker.observe`
1.87 s, the set-ups 1.42 s, `snapshot` 1.04 s, `restore` 0.41 s. Hashing by suite: `test_free_run.gd` 0.82 s (pinned
hashes of 6.6 MB), `test_skill_guard_repeat.gd` 0.40 s, `test_race_determinism.gd` 0.35 s, `test_recorded_scripts.gd`
0.23 s, `test_hazard_run.gd` 0.20 s.

### 12.2 Two suites compare the bytes of two states where they compared their hashes

`tests/flow/guard_repeat_kit.gd` (`Pass.states`, `_play`, `_replay`) and `tests/race/test_race_determinism.gd`
(`states_after`, the replay test): the first run keeps `RaceSimulation.snapshot()` of each tick, the replay compares its
own bytes with them. Equal bytes have equal hashes; no pinned value, no tolerance and no test count changed.

- `tools/dev/run_tests -- --filter=tests/flow/test_skill_guard_repeat` -> exit 0, `tests=1 failed=0`, suite 950 ms.
- `tools/dev/run_tests -- --filter=tests/race/test_race_determinism` -> exit 0, `tests=5 failed=0`, suite 1876 ms.
- Bite run, the kit compares with the bytes of the tick before (`first.states[maxi(0, offset - 1)]`): exit 1,
  `tests=1 failed=1` ("dodge replayed from 0: 30 ticks with another hash, ..."). Reverted.
- Bite run, the replay test compares with the tick before (`states_after.get(tick - 1, states_after[tick])`),
  `-- --filter=test_race_determinism.gd::test_a_snapshot_restored`: exit 1, `tests=1 failed=1` ("replayed ticks with
  other bytes, pass 0, from tick 0 at 60 ticks per second: expected <0> (int) but got <29> (int)", ...). Reverted.

### 12.3 The probe and the mutations taken out, and the checks after it

A search for `MUTATION|_probed_|probe\[|_probe_line|probe_before|SimHash\.probe` in `scripts/`, `tests/`, `scenes/` and
`resources/` -> nothing. `git status --short scripts/core scripts/race tests/harness` -> the four files of the task under
`scripts/race` alone. `tools/dev/import` -> exit 0.

- `tools/dev/run_tests -- --filter=tests/architecture/` -> exit 0, `suites=3 tests=32 failed=0`, `run_msec=8769`.
- `tools/dev/run_tests -- --filter=tests/hygiene/` -> exit 0, `tests=7 failed=0`, `run_msec=9108`.
- `tools/dev/run_tests -- --filter=tests/flow/test_skill_guard_repeat` -> exit 0, `tests=1 failed=0`, suite 920 ms.
- `tools/dev/run_tests -- --filter=tests/race/test_race_determinism` -> exit 0, `tests=5 failed=0`, suite 1839 ms.

`tools/dev/run_tests` (the whole default run on that tree) -> exit 0

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5585 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4271 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3541 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59279 since_engine_start_msec=59507
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

In it `test_skill_guard_repeat.gd` took 895 ms and `test_race_determinism.gd` 1785 ms; the three slipstream suites 270,
343 and 214 ms. This is one run, 721 ms under 60 s, against a spread of 0.46 to 0.87 s between runs of one tree:
session 9 did not claim the point met by it and made no long run; session 10 took three more whole runs and the long
run on the same tree (12.5 and 12.6).

### 12.4 Session 10: a write cursor in `CanonicalWriter`, tried and not kept

`git status --short` at the start: the list of the task, as at the end of session 9. A search for
`MUTATION|_probed_|probe\[|_probe_line|probe_before|SimHash\.probe` in `scripts/`, `tests/`, `scenes/` and
`resources/` -> nothing.

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/time_probe.gd` -> exit 0, twice,
on the tree as it was (one timing of 1000 rounds each; `snapshot_usec` is the one that the writer decides):

```
TIME_PROBE racers=1 bytes=512 rounds=1000 step_usec=18681 snapshot_usec=36352 state_hash_usec=86935 fnv_now_usec=43836 fnv_single_usec=47322 fnv_paired_usec=36884
TIME_PROBE racers=4 bytes=2053 rounds=1000 step_usec=79134 snapshot_usec=111553 state_hash_usec=341671 fnv_now_usec=179111 fnv_single_usec=182614 fnv_paired_usec=194188
TIME_PROBE compared=2105 failures=0
TIME_PROBE racers=1 bytes=512 rounds=1000 step_usec=15910 snapshot_usec=27342 state_hash_usec=100698 fnv_now_usec=44308 fnv_single_usec=30735 fnv_paired_usec=40007
TIME_PROBE racers=4 bytes=2053 rounds=1000 step_usec=78664 snapshot_usec=120822 state_hash_usec=344969 fnv_now_usec=195831 fnv_single_usec=153041 fnv_paired_usec=158690
TIME_PROBE compared=2105 failures=0
```

`scripts/core/canonical_writer.gd` was then written with a write cursor (a buffer that doubles from 256 bytes, each
`write_*` encoding at the cursor, `to_bytes()` a slice up to it; the public declarations unchanged), and the same
probe ran twice more -> exit 0:

```
TIME_PROBE racers=1 bytes=512 rounds=1000 step_usec=17923 snapshot_usec=35979 state_hash_usec=96963 fnv_now_usec=41492 fnv_single_usec=37366 fnv_paired_usec=49494
TIME_PROBE racers=4 bytes=2053 rounds=1000 step_usec=83613 snapshot_usec=131304 state_hash_usec=371693 fnv_now_usec=221182 fnv_single_usec=185336 fnv_paired_usec=167526
TIME_PROBE compared=2105 failures=0
TIME_PROBE racers=1 bytes=512 rounds=1000 step_usec=19654 snapshot_usec=33413 state_hash_usec=78053 fnv_now_usec=46385 fnv_single_usec=31304 fnv_paired_usec=41828
TIME_PROBE racers=4 bytes=2053 rounds=1000 step_usec=76026 snapshot_usec=109916 state_hash_usec=372033 fnv_now_usec=207915 fnv_single_usec=143590 fnv_paired_usec=183112
TIME_PROBE compared=2105 failures=0
```

One timing per value does not separate the two writers (the values of one writer differ by more than the two
writers do), so `writer_probe.gd` was written: the best of nine timings of 1000 rounds, the same 330 values through
both writers, their bytes compared.

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/writer_probe.gd` -> exit 0. First
run, with the cursor writer in `scripts/core` (`cursor_usec` is that writer, the snapshots are taken with it):

```
WRITER_PROBE values=330 bytes=2100 rounds=1000 best_of=9 cursor_usec=97891 resizing_usec=102197
WRITER_PROBE racers=1 bytes=512 rounds=1000 best_of=9 snapshot_usec=20672 hash=b1bd168388ff9ce0
WRITER_PROBE racers=4 bytes=2053 rounds=1000 best_of=9 snapshot_usec=82369 hash=a079c2dda9df7174
WRITER_PROBE failures=0
```

`scripts/core/canonical_writer.gd` was then written back to its text of HEAD (`git status --short scripts/core
tests/harness` -> no line), and the probe was given the cursor writer as a class of its own (`CursorWriter`), so
that the file in this folder repeats the comparison on the tree as it is. Second run, after the three whole default
runs of 12.5 (the snapshots are taken with the writer of the tree, the one of HEAD) -> exit 0:

```
WRITER_PROBE values=330 bytes=2100 rounds=1000 best_of=9 cursor_usec=91161 resizing_usec=102265
WRITER_PROBE racers=1 bytes=512 rounds=1000 best_of=9 snapshot_usec=21052 hash=b1bd168388ff9ce0
WRITER_PROBE racers=4 bytes=2053 rounds=1000 best_of=9 snapshot_usec=99461 hash=a079c2dda9df7174
WRITER_PROBE failures=0
```

Equal bytes and equal hashes with both writers. The cursor is 4 % and 11 % faster over the 330 values; a snapshot of
a race of four took 82.4 us with it against 99.5 us, of one racer 20.7 against 21.1 us. A default run takes 17409
snapshots (1.04 s) and 11065 state hashes (12.1), most of them of one racer, so the gain is 0.1 to 0.3 s of a run at
most, inside the spread between two runs of one tree. **Not kept:** every pinned hash goes through that writer, the
file belongs to an earlier task, and a change of it would have needed its own whole runs before and after. It is
named as a candidate for the task for the test time. The other two candidates of the plan of session 9 (no
`duplicate()` of empty arrays in `SkillState.copy_from` and `FlowComponent.copy_from`; one build of the proxies per
set-up) were not tried: 0.1 to 0.3 s each by the counts of 12.1, in files of other tasks.

### 12.5 Session 10: the import and three whole default runs of the final tree, one after the other

The tree is the one of 12.3 (between the runs nothing but the handover was written; `writer_probe.gd` of this folder
was rewritten after run 3).

`tools/dev/import` -> exit 0 (the two progress blocks `first_scan_filesystem` and `loading_editor_layout`, each
ending in `[ DONE ]`; no error line).

`tools/dev/run_tests` -> exit 0 (run 1)

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5635 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4274 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3448 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2344 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2167 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2078 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1752 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1399 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1391 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1314 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59247 since_engine_start_msec=59469
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

In it: `test_slipstream_guards.gd` 6 tests 268 ms, `test_slipstream_rules.gd` 7 tests 336 ms,
`test_slipstream_snapshots.gd` 5 tests 211 ms; `test_skill_guard_repeat.gd` 931 ms.

`tools/dev/run_tests` -> exit 0 (run 2)

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5700 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4327 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3481 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2344 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2191 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2166 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1816 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1441 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1434 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1412 suite=res://tests/movement/test_hazard_run.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59940 since_engine_start_msec=60163
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

In it: the three slipstream suites 266, 339 and 229 ms; `test_skill_guard_repeat.gd` 885 ms.

`tools/dev/run_tests` -> exit 0 (run 3)

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5860 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4213 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3479 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2269 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=2234 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2154 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1786 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1392 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1324 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1304 suite=res://tests/movement/test_hazard_field.gd
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59950 since_engine_start_msec=60171
TESTS_INFO passed=983 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=983 failed=0
```

In it: the three slipstream suites 269, 326 and 223 ms; `test_skill_guard_repeat.gd` 894 ms.

Every suite line of the three runs reads `failed=0 skipped=0`. The only `ERROR:` lines are the three that tests log
on purpose and count themselves (two probe errors of `tests/app/test_scripted_race_runs.gd`, the missing model scene
of `tests/racers/test_racer_visual.gd`); `engine_warnings=0`.

**With the run of 12.3 the final tree has four whole default runs: 59279, 59247, 59940 and 59950 ms. Each is under
60000 ms, by 721, 753, 60 and 50 ms.** Their mean is 59604 ms (60292 ms for the four runs of 9.5, so the two
comparisons of 12.2 saved about 0.7 s), and they spread over 703 ms. Two of the four are within 60 ms of the rule: the
point is met in every recorded run and a further run of the same tree can pass 60 s.

### 12.6 Session 10: the long run of the final tree

`tools/dev/run_tests -- --long` -> exit 0

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=14269 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=10114 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=9071 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=4 msec=4844 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=5 msec=4792 suite=res://tests/capture/test_flow_capture.gd
TESTS_SLOWEST rank=6 msec=4318 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=7 msec=4167 suite=res://tests/flow/test_recovery_with_flow.gd
TESTS_SLOWEST rank=8 msec=3612 suite=res://tests/flow/test_perfect_windows.gd
TESTS_SLOWEST rank=9 msec=3544 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=10 msec=2962 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=0 included=19
TESTS_DURATION run_msec=102931 since_engine_start_msec=103151
TESTS_INFO passed=1002 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=135 tests=1002 failed=0
```

In it: `test_slipstream_guards.gd` 8 tests 818 ms (the minute of the leaders at both rates), `test_slipstream_rules.gd`
7 tests 349 ms, `test_slipstream_snapshots.gd` 5 tests 234 ms; the two suites of 12.2 with their long tests:
`test_skill_guard_repeat.gd` 1 test 904 ms, `test_race_determinism.gd` 6 tests 2962 ms (the second run of the
four-racer race is its long test).

### 12.7 Session 10: the documents, and the checks after them

Rewritten for the four runs of the final tree: the time note of `03-slipstream` and the last sentence of rule 5 in
`docs/TESTING_GUIDE.md` (sections 1 and 5; the row of `test_skill_guard_repeat.gd` in its table of the guard suites now
says "equal bytes of the state"), the head note, the row of KI-066 and the row of section J in `docs/KNOWN_ISSUES.md`
(KI-066 stays OPEN: no headroom, and the target of 50 s), the row of the task in `docs/DEVELOPMENT_STATUS.md`, and the
head, the table of 9.5 and section 11 of this file. No test reads one of those three documents (the suites read
`docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md` and `docs/FLOW_SYSTEM.md`, which session 10 did not change), and no
file under `scripts/`, `tests/`, `resources/` or `scenes/` was changed after the runs of 12.5 and 12.6.
