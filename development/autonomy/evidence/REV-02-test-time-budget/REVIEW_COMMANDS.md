# REV-02-test-time-budget: reviewer commands and outcomes

Independent review of task `02-test-time-budget`, snapshot `33187c466609352c52e7e0f69b9b46bf68cc0dbf`
(working tree on HEAD `b3eb723`, branch `dev/fourward-autonomy`), 2026-12-25, reviewer `claude-opus-5-5`
(effort max), session 1. Every command was run from the repository root, one per call, sequentially (no two
engine processes at once). Outputs are copied from the tool results.

## 1. Commands

| # | Command | Exit | Key output |
|---|---|---|---|
| 1 | `git status`; `git diff HEAD --stat`; `git rev-parse HEAD` | 0 | HEAD `b3eb72387a1f7c3b6da277898d3b05f30d2b8088`; 16 modified files (13 of the task, 3 supervisor ledgers), untracked: task evidence folder, task handover, `fixture_long*.gd(.uid)` |
| 2 | `tools/dev/import` | 0 | progress lines of `first_scan_filesystem` and `loading_editor_layout` only; no `SCRIPT ERROR:`, `Parse Error:` or `ERROR:` line |
| 3 | `tools/dev/run_tests` (R1) | 0 | `TESTS_LONG held_back=5 included=0`, `TESTS_DURATION run_msec=47718 since_engine_start_msec=47910`, `TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=86 tests=707 failed=0`; 86 `TEST_SUITE` lines each followed by its `TEST_SUITE_TIME` line; ten `TESTS_SLOWEST` lines (rank 1 `test_recorded_scripts.gd` 5874 ms ... rank 10 `test_race_progress.gd` 1603 ms); only the three intended `ERROR:` blocks (two "probe error", one `RacerVisual` fallback) |
| 4 | `tools/dev/run_tests` (R2) | 0 | `TESTS_DURATION run_msec=47860 since_engine_start_msec=48057`, `TESTS_SUMMARY suites=86 tests=707 failed=0`, `TESTS_LONG held_back=5 included=0`; same three intended `ERROR:` blocks |
| 5 | `tools/dev/run_tests -- --long` | 0 | `TESTS_LONG held_back=0 included=5`, `TESTS_DURATION run_msec=54457 since_engine_start_msec=54648`, `TESTS_INFO passed=712 ...`, `TESTS_SUMMARY suites=86 tests=712 failed=0`; `test_free_run.gd tests=6`, `test_hazard_run.gd tests=8`, `test_race_simulation.gd tests=15`, `test_recorded_scripts.gd tests=10` (default: 5, 7, 13, 9) |
| 6 | `tools/dev/run_tests -- --self-test-fail` | **1** | every real suite `failed=0`; `TEST_FAIL` x3 + `TEST_FAIL_MORE` x1 of `fixture_failing.gd`, `TEST_SUITE res://tests/harness/fixtures/fixture_failing.gd tests=4 failed=3 skipped=0`, `TESTS_DURATION run_msec=47799`, `TESTS_SUMMARY suites=87 tests=711 failed=3` |
| 7 | `tools/dev/run_tests -- --filter=tests/race` | 0 | the 8 suites of `tests/race` (+4 of `tests/racers`, whose paths contain the text) `failed=0`, `TESTS_LONG held_back=3 included=0`, `TESTS_DURATION run_msec=18787`, `TESTS_SUMMARY suites=12 tests=92 failed=0` |
| 8 | `git diff HEAD --stat -G "[0-9a-f]{16}\|3794\|PINNED\|CASES\|_COUNT\|FRACTION\|_TICK\|_SECONDS" -- tests/` | 0 | `tests/harness/report.gd`, `runner.gd`, `test_runner.gd` (new `SLOWEST_COUNT`), `tests/race/test_race_simulation.gd` (`SHARED_SECONDS` 9.0 to 6.0, the run length of saving (2) of TESTING_GUIDE 9.6, 9.0 kept as `LONG_SHARED_SECONDS`), `tests/race/test_recorded_scripts.gd` (new lines naming `HASH_INTERVAL_TICKS`); read in the full diff: no `PINNED` value, hash, finish tick, fraction or count constant removed or changed |
| 9 | `git status --short --untracked-files=all -- scripts scenes resources assets project.godot export_presets.cfg` | 0 | empty: nothing changed there |
| 10 | `git grep -c "^func test_" HEAD -- <six changed suites>` and Grep count on the working tree | 0 | HEAD 23/5/12/7/14/9 = 70; now 28/6/12/8/15/10 = 79 (+5 harness self-tests, +4 long tests); no `func test_` line removed in the diffs |

## 2. Code read (diff and context)

- `tests/harness/runner.gd`, `report.gd`, `suite.gd`, `test_runner.gd`, `tests/run_all.gd`, the two fixtures.
  `TESTS_DURATION`, `TESTS_INFO`, `TESTS_SUMMARY` emit lines unchanged; `TEST_SUITE_TIME` follows each
  `TEST_SUITE`; ten `TESTS_SLOWEST` and the conditional `TESTS_LONG` precede `TESTS_DURATION`. `suite.gd`:
  `CaseRecord.add_check` keeps the message only on failure, so building it only on failure changes nothing.
- `tests/race/test_recorded_scripts.gd` with `scripts/race/clean_finish_checker.gd` and `tests/race/race_kit.gd`:
  `repeat_hashes` samples where `observe` does (every 60th tick and the done tick); the default run keeps one
  checked run per script and rate with the pinned finish hash; `RacerState.write_to` writes `finish_tick` and
  `finish_fraction` (`scripts/race/racer_state.gd:52-53`), so the pinned hash anchors both for the 14 scripts at
  60 and 120 ticks/s.
- `tests/race/test_race_simulation.gd`: overlap race moved into `check_shared_race` with identical checks; 6 s
  default plus a new end-of-protection check; 9 s long test adds `hit_ticks >= 2`; the 110 s test is unchanged
  and long; the data-file limit stays checked in the default run (lines 533-539) and by `test_course_data.gd`.
- `tests/movement/test_free_run.gd`, `test_hazard_run.gd`: static plain runs; second in-process runs in long tests.
- `tests/movement/test_hazard_field.gd`: reference search over lists made once per rate; `own_box` of a proxy
  without schedule is tick independent (`hazard_kit.gd:86-97`); `visited == proxies.size()` guards the lists.

## 3. Minor findings (no acceptance criterion fails)

1. The three docs quote "about 47.5 s" from the evidence-tool run (47543) and a `--self-test-fail` run (47517);
   the default runs on the final tree are 47854 to 48154 ms (builder A1-A4) and 47718 / 47860 ms (reviewer).
2. `SUITE_TIMES.md` section 2 calls A1/A2 "the default run after the last edit"; A3/A4 followed the last edit.
3. The load failure "LONG_TESTS is not a PackedStringArray" (`runner.gd:97-99`), stated in TESTING_GUIDE rule 5,
   has no self-test or fixture.
