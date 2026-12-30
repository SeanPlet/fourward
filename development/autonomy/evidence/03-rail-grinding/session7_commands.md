# Task 03-rail-grinding, session 7: commands and outcomes

All commands were run from the repository root, each as one Bash call. Engine line of every run:
`Godot Engine v4.8.stable.steam.6b1d9928d`.

## 1. A mutation that session 6 left in the tree, found and reverted

Session 6 ended inside its bite runs. `scripts/flow/grind_judge.gd`, `_close_open`, still held the line
`_decide_rail(tick, slot, grind.exit_rail_id, flow, grind.entry_tick)  # MUTATION` (an undecided exit was paid
after a fall and at the finish). It was found by reading the file and reverted to
`_record_rail(tick, slot, grind.exit_rail_id, reason, flow, grind.entry_tick)`. The two full runs of session 6
(58278 ms and 58145 ms, `failed=0`) were made before the mutation was put in. After the revert:

| Command | Exit | Outcome |
|---|---:|---|
| `tools/dev/run_tests -- --filter=tests/race/test_rail` | 0 | `TESTS_SUMMARY suites=5 tests=40 failed=0`, `engine_warnings=0`, `run_msec=8288` |

## 2. Bite runs (docs/TESTING_GUIDE.md: mutate, see the suite fail, revert)

Each mutation was one changed line marked `# MUTATION`; each run is the named suite alone; each mutation was
reverted before the next one.

| # | Mutation | Command | Exit | First failing check (as printed) |
|---|---|---|---:|---|
| 1 | `RailField.entry`: `absf(s - _entries[index]) > _s_tolerances[index]` to `>=` | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 1 | `test_the_entry_takes_every_boundary_value_and_refuses_the_value_just_outside -- s at the bound 30.0: expected <0> (int) but got <-1> (int)` (and `s at the bound 34.0`); `tests=4 failed=1` |
| 2a | `RailField.transfer`: `s < _transfer_closes[candidate]` to `<=` | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 1 | `test_the_window_of_a_transfer_holds_its_first_position_and_not_its_end -- at the position where it closes: expected <-1> (int) but got <0> (int)`; `tests=4 failed=1` |
| 2b | the same | `tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd` | 1 | `test_a_transfer_starts_only_inside_its_window -- transfer_started with the tag right, press at 55.4000000000 m, 60 ticks/s, 12.0 m/s: expected <0> (int) but got <1> (int)` (20 lines: 5 checks at both rates and both speeds); `tests=11 failed=1` |
| 3 | `GrindJudge._judge_crossing`: `tick - grind.jump_tick >= _windows[index]` to `>` | `tools/dev/run_tests -- --filter=tests/race/test_rail_rewards.gd` | 1 | `test_a_technical_connector_pays_twenty_for_a_take_off_inside_its_window -- the transition that is open, 60 ticks/s, 12.0 m/s: expected <-1> (int) but got <721> (int)`, `perfect_action of the transition [...] expected <0> (int) but got <1> (int)`, `outside_window: no bonus` (12 lines); `tests=9 failed=1` |
| 4 | `RaceSimulation.step`: the test `motion.mode != MotionState.Mode.GRINDING` of the launch press replaced by `true` | `tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd` | 1 | `test_one_press_is_one_action_in_the_order_hop_then_landing_then_trick_window -- press 1 is the grind hop, 60 ticks/s, 12.0 m/s: expected <1> (int) but got <0> (int)`, `and no window of the launch took it`, `press 2 is taken by the landing window alone`, `press 3 is taken by the trick window`, `press 4 changes no window` (20 lines); `tests=11 failed=1` |
| 5 | `GrindJudge._close_open`: `_record_rail(..., reason, ...)` to `_decide_rail(...)` (pay an undecided exit that a fall or the finish closes) | `tools/dev/run_tests -- --filter=tests/race/test_rail_rewards.gd` | 1 | `test_a_fall_pays_nothing_and_leaves_the_rail_unpaid_for_a_later_clean_grind -- nothing is paid, 60 ticks/s, 12.0 m/s`, `the records of the rail [...] expected <fell,granted> (String) but got <granted,duplicate> (String)`; `test_the_finish_closes_an_undecided_exit_unpaid -- [...] expected <finished> (String) but got <granted> (String)`; `test_a_paid_id_stays_paid_after_a_respawn_and_after_a_restore -- the fall took half of the meter [...] expected <15> (int) but got <25> (int)`; `tests=9 failed=3` |

After the last revert:

| Command | Exit | Outcome |
|---|---:|---|
| Grep `MUTATION` over `scripts/`, `tests/`, `resources/` | - | no match |
| `tools/dev/run_tests -- --filter=tests/race/test_rail` | 0 | `TESTS_SUMMARY suites=5 tests=40 failed=0`, `engine_warnings=0`, `run_msec=8207` |
| `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 0 | `TESTS_SUMMARY suites=1 tests=4 failed=0`, `engine_warnings=0`, `run_msec=7365` |

## 3. Two tests added in session 7

| Test | Command | Exit | Outcome |
|---|---|---:|---|
| `tests/race/test_rail_rewards.gd::test_a_hop_during_a_transfer_pays_the_rail_at_its_landing_and_not_the_transfer` (the record `route_transition` / `not_cleared`, the rail paid at the landing, a later completed transfer is the first payment of the transfer) | `tools/dev/run_tests -- --filter=tests/race/test_rail_rewards.gd` | 0 | `TEST_SUITE [...] tests=10 failed=0`, `msec=222`, `TESTS_SUMMARY suites=1 tests=10 failed=0`, `engine_warnings=0` |
| Bite run 6 for it: `GrindJudge._judge_rail`, the hop inside a transfer calls `_decide_transition(...)` instead of recording `not_cleared` (marked `# MUTATION`) | the same | 1 | `test_a_hop_during_a_transfer_pays_the_rail_at_its_landing_and_not_the_transfer -- nothing is paid at the hop, 60 ticks/s, 12.0 m/s`, `with the reason not_cleared and no payment`, `the meter holds 10 and the ledger no key of the transfer`, `a later transfer is paid [...] expected <1> (int) but got <0> (int)`, `the records of the transfer [...] expected <not_cleared,granted> (String) but got <granted,duplicate> (String)` (20 lines: both rates, both speeds); `tests=10 failed=1` |
| After the revert (grep `MUTATION` over `scripts/`, `tests/`, `resources/`: no match) | the same | 0 | `TESTS_SUMMARY suites=1 tests=10 failed=0`, `msec=216`, `run_msec=7617` |
| `tests/movement/test_rail_field.gd::test_a_rail_of_a_branch_lies_on_a_lane_of_its_route_and_takes_a_racer_of_that_route` (a rail on route 1 with two lanes: its line is the centre of lane 1 of two lanes; `entry` takes a racer of that route only) | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 0 | `TEST_SUITE [...] tests=5 failed=0`, `msec=24`, `TESTS_SUMMARY suites=1 tests=5 failed=0`, `engine_warnings=0`, `run_msec=7385` |

## 4. Documents written in session 7 (no command)

`docs/FLOW_SYSTEM.md` (the head with the cues of task `02-flow-audio-cues`, sections 0, 1, 8, 9, 10, 12, 13, 16.4,
one sentence of 19, the new section 20; KI-072 closed), `docs/KNOWN_ISSUES.md` (KI-072 to section E, KI-073, the new
KI-075, section J, the count), `docs/TESTING_GUIDE.md` (sections 9.1, 9.3 with every old and new pin, 9.4, 9.6).
Facts checked by reading for them: `scripts/audio/audio_cue_router.gd` and `audio_cue_set.gd` (the 14 cue keys and
what plays each), `scripts/ui/hud_callout_model.gd` (`kind_of` returns -1 for a tag that it does not know),
`scripts/flow/grind_judge.gd`, `scripts/movement/rail_field.gd` and the rail part of
`scripts/movement/movement_integrator.gd` (against TD-058 items 3 to 9), `scripts/race/race_simulation.gd` (the
order of the calls in the step), and the two pins of `tests/app/test_scripted_race_runs.gd`.

## 5. `tools/dev/import` (last command of session 7, after the last test edit)

Exit code 0, no error line. It registered `GrindJudge`, `RailField` and `RaceSimulation` again (the three scripts
that the bite runs had touched and that were restored).

## 6. Not run in session 7

- **The full `tools/dev/run_tests` was not run in session 7** (the supervisor's wrap-up came first). The last full
  runs are those of session 6 (58278 ms and 58145 ms, 132 suites, 961 tests, `failed=0`), made before the two
  tests of section 3 existed. Expected now: 132 suites, 963 tests.
- `tools/dev/run_tests -- --filter=tests/hygiene/` was not run after the two test edits of section 3 (their line
  lengths were counted by hand: at most 99 columns).
- `docs/DEVELOPMENT_STATUS.md` has no row of this task yet, KI-066 has no sentence of this task yet, and this
  folder's `COMMANDS.md` does not yet hold sessions 3 to 7 (their files stand beside it).
