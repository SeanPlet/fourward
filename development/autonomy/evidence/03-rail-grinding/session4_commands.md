# 03-rail-grinding: commands of session 4 (2026-12-30)

To be merged into COMMANDS.md by the session that finishes the task (with session3_commands.md). Every
command was one Bash call from the repository root; the outcomes are the ones the tool printed. Nothing is
reconstructed; what was not run is said so at the end.

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/import` (tree of session 3) | 0 | no error line; registered `RailTransfer`, `RaceSimulation` |
| 2 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 1 | `suites=1 tests=7 failed=1`: `scripts/race/race_simulation.gd:403 has 101 columns` (a doc comment of `restore`; re-wrapped afterwards) |
| 3 | `tools/dev/run_tests -- --filter=tests/race/test_rail_entry.gd` | 0 | `tests=9 failed=0`, `TEST_SUITE_TIME msec=166` |
| 4 | `tools/dev/run_tests -- --filter=tests/race/test_rail_grinding.gd` | 1 | `tests=11 failed=2`: two expected event lists of the TEST lacked the `flow_granted` and `combo_changed` events of the payment tick (the behaviour was right; the lists were completed) |
| 5 | same command after that correction | 0 | `tests=11 failed=0`, `TEST_SUITE_TIME msec=398` |
| 6 | `tools/dev/run_tests -- --filter=tests/race/test_rail_rewards.gd` | 0 | `tests=9 failed=0`, `TEST_SUITE_TIME msec=193` |
| 7 | `tools/dev/run_tests -- --filter=tests/race/test_rail_validation.gd` | 1 | `tests=5 failed=2`: two wrong cases of the TEST (gaps written without an anchor behind them: "the gap 11 has no recovery anchor at or behind it"; a transfer from lane 1 to lane 0 is adjacent, so only "its window must lie on both rails" was named) |
| 8 | same command after the two cases were corrected | 0 | `tests=5 failed=0`, `TEST_SUITE_TIME msec=54` |
| 9 | `tools/dev/run_tests -- --filter=tests/race/test_rail_snapshots.gd` | 1 | `tests=6 failed=3`: faults of the TEST file (a typed constant of nested array literals did not hold `PackedInt64Array` values; its helper read mode 0, `GROUNDED`, as "unchanged"); the replay and restore test passed in this run |
| 10 | same command after the test file was corrected | 0 | `tests=6 failed=0`, `TEST_SUITE_TIME msec=261` |
| 11 | `tools/dev/run_tests -- --filter=tests/race/` (after the reorder of the three event types and with all five rail suites) | 0 | `TESTS_DURATION run_msec=22986`, `TESTS_INFO passed=145 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=18 tests=145 failed=0`; rail suites: entry 155 ms, grinding 395 ms, rewards 182 ms, snapshots 246 ms, validation 46 ms; `test_race_events.gd` tests=6 failed=0; `test_recorded_scripts.gd` tests=10 failed=0; `test_race_determinism.gd` tests=5 failed=0 |
| 12 | `tools/dev/run_tests -- --filter=tests/hygiene/` (last command of the session) | 1 | `suites=1 tests=7 failed=1`: 11 lines over 100 columns in the new test files, NOT fixed yet: `tests/race/test_rail_grinding.gd` lines 39 (101), 87 (102), 162 (101), 239 (101), 245 (101), 255 (101); `tests/race/test_rail_snapshots.gd` line 186 (103); `tests/race/test_rail_validation.gd` lines 65 (101), 87 (101), 168 (102), 204 (101). The line of `race_simulation.gd` is no longer listed |

## Not run in session 4

- The full `tools/dev/run_tests`: `run_msec` after the task is NOT measured. It is expected to fail in
  `tests/hygiene/test_scripts.gd` (the 11 lines of run 12) and in
  `tests/architecture/test_interface_document.gd` (docs/ARCHITECTURE.md section 4 is not updated yet).
- `tools/dev/import` after the last script edits of the session (the order of three entries in
  `FlowChange.Kind`, `RaceEvents.ORDER` and `RaceEvents.FLOW_TYPES`; comments). Run 11 loaded those scripts
  without an engine error or warning (`engine_warnings=0`).
- A second confirming run of the re-pinned suites (docs/TESTING_GUIDE.md section 9.3), bite runs of the new
  suites, the tool `tests/race/rail_windows_tool.gd` (not written), the data suite
  `tests/data/test_rail_defaults.gd` (not written).

## What the green runs of this session show (runs 3, 5, 6, 8, 10, 11)

On the fixture course of `tests/race/rail_kit.gd` (rails 701, 702, 703, transfer 711, technical connector
721), at 60 and 120 ticks per second and at 12 and 18 m/s:

- entry: a racer written one tick before a place snaps `1e-9` m inside each bound of the entry volume along
  the route, of the lateral tolerance and of the height band, and at exactly 9.0 m/s, and does not snap `1e-9`
  outside each or at `9.0 - 1e-9` m/s; a jump from the ground snaps in the first tick that is not rising
  inside the band; a lane change on to the surface rail snaps in its last quarter; no snap while rising,
  under the rail, moving to another lane, from below the surface, sliding or stumbling;
- on a rail: a lane press outside the transfer leaves the snapshot bytes equal to those of a racer that
  pressed nothing; the transfer starts at `s = 50` and at `50 + 18 x 0.3 - 1e-9` and not at `50 - 1e-9` or at
  `50 + 18 x 0.3` (position at the start of the tick); it ends on rail 702 after `lane_change_ticks` ticks and
  a second press is dropped; JUMP_CONTEXT hops, W and S start nothing; with an open launch the presses go to
  the hop, then the landing window, then the trick window, and a fourth is a `duplicate` that the movement
  keeps;
- exits: the end on the ground pays in its tick, the end 0.8 m up pays at the landing, a hop into the gap
  falls to the anchor at 86 m in its stage with the record `fell` and nothing paid, a blocker met after the
  end gives `hit`; gate 0 counts on a rail and in a hop; the whole line counts checkpoints 1 and 2 in order
  and finishes with 40 FLOW;
- rewards: 10 once per rail (`granted`, then `duplicate`), 20 once per transfer, x3 at combo 6 with the group
  cap of 40, `meter_full_combo_only` at a full meter, a shared group pays its highest base once, the
  technical connector pays 20 for a take-off `window - 1` ticks before the crossing and `outside_window` one
  tick earlier, `not_airborne` on the ground, `fell` before a fall, `finished` at the finish; no second
  payment after a respawn, a restore before or after the payment, or a replay;
- snapshots: `GrindState` is 56 bytes and refuses 15 named states that no step makes; `restore` refuses a
  grind that does not fit the course or the motion, version 6, and any grind on a course without rails; a
  replay and a restore at three stops of a window with a grind, a transfer and a hop end in the same bytes
  with the same events.
