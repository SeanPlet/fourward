# 03-rail-grinding: commands of session 3 (2026-12-30)

To be merged into COMMANDS.md by the session that finishes the task. Every command is one Bash call
from the repository root; the outcomes are the ones the tool printed.

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/import` (after the validator, `LaunchJudge`, `RaceSimulation`, greybox .tres edits) | 0 | no error line; registered LaunchJudge, SkillActionValidator, RaceSimulation |
| 2 | `tools/dev/run_tests` | 1 | output cut by the tool; failing lines: pins, sizes, version, catalogue, interface document only |
| 3 | `tools/dev/run_tests -- --filter=tests/architecture/` | 1 | `TESTS_SUMMARY suites=3 tests=32 failed=1` (test_interface_document.gd: ARCH blocks not yet updated) |
| 4 | `tools/dev/run_tests -- --filter=tests/flow/` | 1 | `suites=19 tests=92 failed=4` (sizes 395/456/1665 -> 451/512/1889, version 6 -> 7, 10 hash pins) |
| 5 | `tools/dev/run_tests -- --filter=tests/race/` | 1 | `suites=13 tests=105 failed=9` (hash pins, version, catalogue of 23 types) |
| 6 | `tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts.gd` | 1 | `suites=1 tests=10 failed=4`: the 28 hash pins, no finish tick or fraction (repin_first_run.txt) |
| 7 | `tools/dev/run_tests` (after the re-pins) | 1 | tests/app, tests/data, tests/flow green in the visible output; still failing: test_interface_document.gd, and hygiene (two lines over 100 columns) |
| 8 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 1 | `suites=1 tests=7 failed=1`: rail_transfer.gd:5 (101 columns), race_simulation.gd:401 (105 columns); both fixed afterwards, NOT re-run |
| 9 | `tools/dev/run_tests -- --filter=tests/movement/test_rail_field.gd` | 0 | `TEST_SUITE ... tests=4 failed=0`, `TEST_SUITE_TIME msec=21`, `TESTS_SUMMARY suites=1 tests=4 failed=0` |
| 10 | `tools/dev/run_tests -- --filter=tests/race/test_rail_entry.gd` | 0 | `TEST_SUITE ... tests=2 failed=0`, `TEST_SUITE_TIME msec=77`, `TESTS_SUMMARY suites=1 tests=2 failed=0` |

Not run in session 3: the full run after the hygiene fixes and the two new suites; a second confirming run
of the re-pinned suites (docs/TESTING_GUIDE.md section 9.3); `run_msec` of the full run.

What run 10 proves so far: the fixture course of tests/race/rail_kit.gd (three rails, one transfer, one
technical fork, a marked launch, two gaps with anchors) has no course or set-up problem at 60 and 120
ticks/s and at 12 and 18 m/s, also with a blocker behind rail A and a rail cap of 10 m/s; a racer on the
ground snaps on to the surface rail C in the first tick that ends inside its entry volume and not in the two
ticks before, with the event `grind_started` (magnitude 703, tag `route`), mode GRINDING, `GrindState.rail_id`
703 and `entry_tick` the tick of the snap.
