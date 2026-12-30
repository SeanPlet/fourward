# 03-rail-grinding: commands of session 5 (2026-12-30)

To be merged into COMMANDS.md by the session that finishes the task (with session3_commands.md and
session4_commands.md). Every command was one Bash call from the repository root; the outcomes are the ones
the tool printed. Nothing is reconstructed; what was not run is said so at the end.

| # | Command | Exit | Outcome |
|---|---------|------|---------|
| 1 | `tools/dev/import` (after the 11 long lines of the rail suites were broken; one test renamed to `test_the_set_up_refuses_a_window_of_zero_ticks_and_a_transfer_that_ends_off_a_rail`) | 0 | no error line; registered `FlowChange`, `RaceEvents`, `RaceSimulation` |
| 2 | `tools/dev/run_tests -- --filter=tests/hygiene/` | 0 | `TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0`, `TEST_SUITE_TIME ... msec=3770`, `TESTS_SUMMARY suites=1 tests=7 failed=0` |
| 3 | `tools/dev/run_tests -- --filter=tests/architecture/test_interface_document.gd` (docs/ARCHITECTURE.md not yet updated) | 1 | `TESTS_SUMMARY suites=1 tests=6 failed=1`: the differences of RacerState, RaceSimulation, MotionState, MovementIntegrator, StepReport, RaceEvents, RaceCourse, FlowConfig, FlowChange, SkillActionValidator, RouteConnector (the middle of the output was cut by the tool) |
| 4 | `tools/dev/run_tests -- --filter=tests/data/test_rail_defaults.gd` (new suite) | 0 | `tests=6 failed=0`, `TEST_SUITE_TIME ... msec=108`, `TESTS_SUMMARY suites=1 tests=6 failed=0` |
| 5 | `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md` (new tool) | 0 | `RAIL_WINDOWS_SUMMARY rows=12 holds=12`; the file RAIL_WINDOWS.md of this folder is its output |
| 6 | `tools/dev/run_tests -- --filter=tests/data/test_rail_defaults.gd` (after the check "the press window of a rail entry is at least the trick window" was added) | 0 | `tests=6 failed=0`, `TEST_SUITE_TIME ... msec=126`, `TESTS_INFO passed=6 skipped=0 engine_warnings=0` |
| 7 | `tools/dev/run_tests -- --filter=tests/architecture/test_interface_document.gd` (after the blocks of RacerState, RaceSimulation, MotionState, MovementIntegrator, StepReport and RouteConnector) | 1 | `tests=6 failed=1`: RaceEvents (3 constants, `ORDER`, `FLOW_TYPES`), RaceCourse (1 constant, 2 exports, 2 functions), FlowConfig (2 exports), FlowChange (`enum Kind`), SkillActionValidator (4 constants, `_init`, 9 functions) |
| 8 | same command after those five blocks | 0 | `TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0`, `TEST_SUITE_TIME ... msec=101`, `TESTS_SUMMARY suites=1 tests=6 failed=0` |

## What RAIL_WINDOWS.md shows (run 5)

On the fixture course, each row confirmed by races (`RaceSimulation.step`), with the tick on each side of a
window outside it and every bound tried 1e-9 m to each side:

| Window | 60 ticks/s, 12 m/s | 60, 18 m/s | 120, 12 m/s | 120, 18 m/s |
|---|---|---|---|---|
| Rail entry by a jump: take-off ticks that snap (least over every phase) | 25 (25) | 18 (18) | 51 (51) | 38 (37) |
| Rail transfer 711: press ticks that start it, all completed and paid | 27 | 18 | 54 | 36 |
| Technical connector 721: take-off ticks before the crossing that are paid 20 | 18 | 18 | 36 | 36 |

The trick window of 01 (0.30 s) is 18 ticks at 60 and 36 at 120 ticks per second: no window is shorter.

## Not run in session 5

- The full `tools/dev/run_tests`: **`run_msec` after the task is still NOT measured** (before the task:
  55897 ms; the six rail suites measured about 1.05 s in session 4, the data suite 0.13 s).
- `tools/dev/import` and `tools/dev/run_tests -- --filter=tests/hygiene/` after the two new files
  (tests/data/test_rail_defaults.gd, tests/race/rail_windows_tool.gd) were written; run 5 and run 6 loaded
  and ran them without an engine error.
- `tools/dev/run_tests -- --filter=tests/race/` after the line breaks of the three rail suites (run 2
  loaded every script without an error; the suites themselves were not re-run).
- A second confirming run of the re-pinned suites (docs/TESTING_GUIDE.md section 9.3) and the bite runs of
  the new suites.
