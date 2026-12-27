# REV-03-test-time-budget: reviewer checks

Reviewer of task `03-test-time-budget`, reviewed snapshot `47b1e3647d5aac5d8240e59ff2ff1158b15116c1` (working tree on
HEAD `1706b89` of `dev/fourward-autonomy`), 2026-12-27. Every command was run from the repository root, one per call.
Outputs below are copied from the tool results.

## 1. Commands and outcomes

| # | Command | Outcome |
|---|---|---|
| 1 | `tools/dev/import` | exit 0; only the `first_scan_filesystem` and `loading_editor_layout` progress lines, each `[ DONE ]` |
| 2 | `tools/dev/run_tests` | exit 0; `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17 included=0`, `TESTS_DURATION run_msec=52282 since_engine_start_msec=52500`, `TESTS_INFO passed=872 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=119 tests=872 failed=0`; the only `ERROR:` lines are the three expected ones ("probe error of the error log test", "probe error after the log was removed", the `RacerVisual` `no_such_racer.tscn` block); `test_race_determinism.gd tests=5`, `test_data_hold.gd tests=4` |
| 3 | `tools/dev/run_tests -- --long` | exit 0; `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=0 included=17`, `TESTS_DURATION run_msec=92482`, `TESTS_INFO passed=889 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=119 tests=889 failed=0`; `test_race_determinism.gd tests=6 failed=0` (the moved test ran and passed) |
| 4 | `tools/dev/run_tests -- --filter=tests/harness` | exit 0; 4 suites, 43 tests, failed=0, `test_data_hold.gd tests=4 failed=0`; no `TESTS_HELD` line (a filtered run holds nothing) |
| 5 | `tools/dev/run_tests -- --filter=res://tests/` (a filter that matches every test, so the run holds no data file) | exit 0; no `TESTS_HELD` line, `TESTS_DURATION run_msec=53133`, `TESTS_INFO passed=872 skipped=0 engine_warnings=0 filter=res://tests/`, `TESTS_SUMMARY suites=119 tests=872 failed=0`; the same three expected `ERROR:` lines. Every test passes with and without the held data files |
| 6 | `git status --porcelain -- scripts resources scenes assets tests/core` | no output |
| 7 | `git diff HEAD --stat -- scripts resources scenes assets tests/core` | no output |
| 8 | `git diff HEAD --stat -G LONG_TESTS -- tests` | only `tests/race/test_race_determinism.gd` |
| 9 | `git diff HEAD --stat -G "func test_" -- tests` | only `tests/race/test_race_determinism.gd` (two renamed tests, one new long test; no test removed) |
| 10 | `git diff HEAD --stat -G "^[[:space:]]*const " -- tests` | `test_flow_crash.gd` (new `KEEP_EVERY_TICKS`), `runner.gd` and `run_all.gd` (new `DataHold` preload), `test_race_determinism.gd` (new `END_TICKS`, `LONG_TESTS`); no existing pin or tolerance constant changed |
| 11 | `git diff HEAD --stat -G "check_near|check_eq|check_ne|check\(|fail\(" -- tests` | `test_flow_crash.gd` (one check added), `test_free_run.gd` (two checks added, the changed-script check kept on a resumed run), `test_race_determinism.gd` (second-run checks moved to the long test, end-tick pin added) |
| 12 | `git status --porcelain --untracked-files=all` | the task's files only; the reviewer's runs created no file |

Denied (no approval surface in this session): `mkdir -p development/autonomy/evidence/REV-03-test-time-budget` (this
file was written with the Write tool instead) and `git hash-object` of `original_recording_pilot.gd` (the comparison
of that probe copy with `HEAD:tests/race/recording_pilot.gd`, blob `46922cc`, was not made; the diff of the pilot was
read line by line instead).

## 2. Diff read (every changed test file)

- `hazard_kit.gd`: `own_box` and `reference_entry`/`_overlap_at` give the same sums, moments and comparisons as
  `_add_passing`, `_between` and `boxes_overlap` (`first[low] >= second[high] or second[low] >= first[high]`).
  `shape` copies a held master with its own tags and schedule.
- `test_no_tunnelling.gd`: `random_case_tally` split out, the volume written as `Kit.volume`; the checks of
  `_check_tally` are the unchanged lines. `tunnel_tallies.txt`: the 24 counts per rate identical in all four probes.
- `movement_fixture.gd`, `test_flow_speed.gd`: one reused `InputFrame`; `MovementIntegrator`, `RaceSimulation.step`
  and `FlowEconomy` only read the frame (`scripts/race/race_simulation.gd:209-230`, `scripts/movement/movement_integrator.gd:99-115`).
- `test_recovery.gd`, `test_hazard_field.gd`: written-out overlap and footprint tests equal `boxes_overlap` and
  `footprint_holds`; the reference boxes per (route, tick) are cached, the proxies do not change inside the loop, the
  random stream is drawn in the same order; every threshold (`hits >= 100`, `gaps >= 30`, `overlaps >= 100`) unchanged.
- `test_hazard_run.gd`: one `CanonicalWriter` for the trace (`size()`/`to_bytes()` exist in `scripts/core/canonical_writer.gd`),
  `fx.report` is one fixed object; pins unchanged.
- `test_free_run.gd`: the changed press is the last press (existing code), the plain run keeps its state at that
  tick, and a new check proves that resuming the unchanged script gives the whole plain trace.
- `test_flow_crash.gd`: restore of the latest kept snapshot at or before the harm tick; `InputScriptPlayer` is a
  stateless lookup by tick; a new check refuses an empty snapshot.
- `race_kit.gd`: `expected_ranking` insertion sort over the same unique keys; `load_recording` duplicates a master
  (every `RaceInputScript` field is a value type); the recording tools read back only after `ResourceSaver.save`
  (`tests/flow/record_skill_runs.gd:36-43`, `tests/flow/record_skill_recovery.gd:29-35`).
- `recording_pilot.gd`: typed lists in the same order; `_next_in_lane`/`_is_free` the same comparisons.
- `test_race_progress.gd`, `test_race_simulation.gd`, `test_race_events.gd`: reused states via `copy_state_to` /
  `copy_racer_to`; no state of an earlier tick is kept.
- `test_race_determinism.gd`: the one default run per rate is checked against `PINNED` (final and samples), the
  sample count, four finishes, no harm, presses >= 80, and the new `END_TICKS` (60: 3794, 120: 7589, the clean
  finish tick of the regression anchor of PLAN-03 convention 4). The second run is the long test
  `test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates`; a second in-process run is still
  checked in the default run by `tests/app/test_scripted_race_runs.gd:99`.
- `test_scripts.gd`, `architecture_scan.gd`: per-run caches of file text and R9 entries; no test writes a script
  or a fixture (`tests/architecture` has no file write); the exception filter equals the old condition.
- `data_hold.gd`, `runner.gd`, `run_all.gd`: the hold is inside `run_msec` (`started_usec` before the hold,
  `runner.gd:65-94`); a changed held file is a run problem printed as `TEST_FAIL <run>::<harness>`.

## 3. Target of AC2 (deferred, D-030)

Measured: builder 51906, 52792, 55924 (three consecutive runs, `final_runs.txt`, COMMANDS.md 6.3) and 52562 after
the last edit (COMMANDS.md 9); reviewer 52282 (held) and 53133 (nothing held). Target at most 50000 in each of three
consecutive runs: not met, by 1.9 to 5.9 s. Recorded OPEN with the target unchanged in `development/autonomy/DEFERRED.md`,
KI-066 (sections C and I of `docs/KNOWN_ISSUES.md`), `docs/TESTING_GUIDE.md` section 1 last note and the Phase 03
task log row of `docs/DEVELOPMENT_STATUS.md`.
