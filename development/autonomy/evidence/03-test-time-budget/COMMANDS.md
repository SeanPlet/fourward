# 03-test-time-budget: commands and outputs

Task `03-test-time-budget` (Phase 03, class O, KI-066), session 1, 2026-12-27, repository HEAD `1706b89` on
`dev/fourward-autonomy` with the uncommitted ledger files of the supervisor. Every command was run from the
repository root through the wrappers of `tools/dev/`, one command per call; the outputs below are copied from
the tool results. The Godot banner line is `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`
in every run and is not repeated after section 1.

## 1. Before the first change

### 1.1 `tools/dev/import`

Exit code 0. Output: the progress lines of the editor (`first_scan_filesystem` and `loading_editor_layout`, each
ending in `[ DONE ]`), no error line.

### 1.2 `tools/dev/run_tests` (the run before the first change, unchanged tree)

Exit code 0. The last lines (the per-suite lines are in `test_times_before.txt`, section B0):

```
TESTS_SLOWEST rank=1 msec=5441 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4914 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3072 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2951 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2860 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2118 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2096 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1969 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1703 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1516 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59649 since_engine_start_msec=59869
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

The `ERROR:` blocks of the run are the two expected "probe error" blocks of
`tests/app/test_scripted_race_runs.gd` and the expected `RacerVisual` block of
`tests/racers/test_racer_visual.gd` (taken by their tests; `failed=0`).

### 1.3 Per-test times before (evidence tool of task 02-test-time-budget)

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --out=res://development/autonomy/evidence/03-test-time-budget/test_times_before.txt`

First attempt: exit code 2, `TEST_TIMES_FAILED cannot write res://development/autonomy/evidence/03-test-time-budget/test_times_before.txt`
(the folder did not exist yet; this file created it). Second attempt: exit code 0, every test with its
duration in `test_times_before.txt`; last line
`TEST_TIMES tests=868 sum_of_tests_msec=54294 run_msec=59035 TESTS_SUMMARY suites=118 tests=868 failed=0`.

## 2. Where the time goes (probes of this folder; no change kept unless stated)

### 2.1 Frames: `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/frame_probe.gd`

Exit 0. `FRAME_PROBE_START low_processor_usage_mode=false sleep_usec=6900`; 118 `FRAME_SUITE` lines (the most:
`tests/harness/test_runner.gd` 34 frames, `tests/ui/test_hud_feedback.gd` 25, `tests/ui/test_race_hud.gd` 13, every
other suite at most 7); last line `FRAME_PROBE frames=204 run_msec=59274 TESTS_SUMMARY suites=118 tests=868 failed=0`.
204 frames of about 6.9 ms (A-010) are about 1.4 s: the pacing of the main loop is not where the time goes, and
nothing was changed there.

### 2.2 Suite scripts kept alive by the runner (experiment, reverted)

`tests/harness/runner.gd` kept every loaded suite script until the end of the run. `tools/dev/run_tests`: exit 0,
`TESTS_DURATION run_msec=59963`, `TESTS_SUMMARY suites=118 tests=868 failed=0`: no saving. Reverted;
`git diff --stat -- tests/harness/runner.gd` printed nothing.

### 2.3 The hygiene load test (experiment, reverted)

`tools/dev/run_tests -- --filter=tests/hygiene` with the loaded scripts kept for the length of
`test_every_script_loads_without_an_error`: suite `msec=3398`, `run_msec=8090`; without the change (reverted):
suite `msec=3397`, `run_msec=8090`, both `TESTS_SUMMARY suites=1 tests=7 failed=0`. No saving. The filtered run
loads every suite to read its methods, so loading the 118 suites costs about 4.7 s of every run.
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/load_probe.gd` (fresh
process): `LOAD_PROBE scripts=338 instantiable=338 first_pass_msec=7716 second_pass_msec=0`, slowest
`res://scripts/app/game_manager.gd` 743399 usec. A script is compiled once per process; the load test pays for the
scripts that no earlier suite compiled, and the later suites reuse them.

### 2.4 The random cases of `test_no_tunnelling.gd`

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/tunnel_cost_probe.gd`: exit 0,
`TUNNEL_COST rate=120 cases=2000 ticks=12000 { "setup": 106058, "free_step": 105040, "course_step": 159899,
"volume": 40382, "own_box": 43854, "reference": 101807, "frames": 18330 }` (microseconds). About 40 % of a tick is
the geometry of the suite and its helper, and 1.5 us per step is the new `InputFrame` of `MovementFixture.step`.

## 3. Changes (session 1)

### 3.1 The no-tunnelling geometry written out

`random_case_tally(rate)` was split out of `check_random_cases` (no arithmetic change), and the probe
`tunnel_tally_probe.gd` prints it for both rates. `tunnel_tallies.txt` holds the four runs: before; after
`hazard_kit.gd` computes `own_box` without its loop and `reference_entry` without building arrays
(`_add_passing` and `_between` removed, the same sums and comparisons); after the suite computes the racer
volumes in place and `MovementFixture.step` reuses one `InputFrame`. All 24 counts of each rate are identical in
the four runs (60: hits 3055, misses 6945, asked 9826; 120: hits 3225, misses 6775, asked 14695). Time of the
random cases: 1724 + 2497 ms before, 1449 + 2004 ms after.

`tools/dev/run_tests -- --filter=tests/movement`: exit 0, `TESTS_LONG held_back=2 included=0`,
`TESTS_SUMMARY suites=19 tests=169 failed=0` (every pin of the free run and the run on a course unchanged).

### 3.2 The second run of `test_race_determinism.gd` in the long run

One run per rate in the default run, its windows planned for the new pin `END_TICKS` (60: 3794, 120: 7589, the
tick of `race_ended`; a new check compares the run with it); the second run in one process is the long test
`test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates`. The two tests of a rate were renamed
`test_one_run_gives_the_pinned_hashes_and_end_tick_at_{60,120}_ticks_per_second`.
`tools/dev/run_tests -- --filter=tests/race/test_race_determinism --long`: exit 0, suite `msec=2951`,
`TESTS_LONG held_back=0 included=1`, `TESTS_SUMMARY suites=1 tests=6 failed=0`.

### 3.3 The hygiene suite reads each script once

`all_scripts()` and `_lines_of` keep the list of scripts and the lines of each in static variables of the suite.

### 3.4 Measurement after 3.1 to 3.3

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/quick_run.gd` (the default
run, quiet, printing the failures, the 15 slowest suites and the summary): exit 0,
`QUICK_RUN run_msec=56399 held_back=17 TESTS_SUMMARY suites=118 tests=868 failed=0`; slowest
`test_recorded_scripts.gd` 5459, `test_no_tunnelling.gd` 4057, `test_scripts.gd` 2597, `test_recovery.gd` 2467,
`test_race_progress.gd` 2073, `test_race_simulation.gd` 2062, `test_hazard_field.gd` 1893,
`test_race_determinism.gd` 1855.

### 3.5 The supervisor's checks at the end of session 1

`tools/dev/import`: exit 0, progress lines only (`first_scan_filesystem`, `update_scripts_classes`,
`loading_editor_layout`, each `[ DONE ]`). `tools/dev/run_tests`: exit 0, the expected `ERROR:` blocks only ("probe
error" twice, the `RacerVisual` block of `test_racer_visual.gd`), last lines:

```
TESTS_SLOWEST rank=1 msec=5378 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4171 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2629 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2486 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2086 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=6 msec=2051 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=1870 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1781 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1603 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1549 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=56828 since_engine_start_msec=57022
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

Still above the target of 50000: more savings follow in the next session (handover).

## 4. Session 2 (2026-12-27)

### 4.1 Start

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/quick_run.gd`: exit 0,
`QUICK_RUN run_msec=55593 held_back=17 TESTS_SUMMARY suites=118 tests=868 failed=0`.

### 4.2 Measurements (probes of this folder, nothing changed by them)

- `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/setup_cost_probe.gd`: exit 0,
  `SETUP_COST rate=60 make_setup_usec=36 make_race_usec=3735 tick_usec=63` and
  `SETUP_COST rate=120 make_setup_usec=38 make_race_usec=3607 tick_usec=56` (four idle racers): the set-up and
  the step of a race are game code and are the bulk of the race suites.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --out=res://development/autonomy/evidence/03-test-time-budget/test_times_session2.txt`:
  exit 1, `TEST_TIMES tests=868 sum_of_tests_msec=50774 run_msec=55517 TESTS_SUMMARY suites=118 tests=868 failed=1`.
  The failure was a line of 144 columns in `tests/movement/test_hazard_field.gd` made by the change of 4.3
  (`tools/dev/run_tests -- --filter=tests/hygiene`: `TEST_FAIL ...test_scripts_are_indented_with_tabs_and_stay_inside_100_columns
  -- res://tests/movement/test_hazard_field.gd:487 has 144 columns`), fixed at once. About 4.7 s of the run lie
  outside the tests: the loading of the suites.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/load_probe.gd`: exit 0,
  `LOAD_PROBE scripts=338 instantiable=338 first_pass_msec=7731 second_pass_msec=0`; slowest
  `scripts/app/game_manager.gd` 727695 usec, then test files of 76 to 198 ms each (`tests/audio/test_audio_cues.gd`
  197916, `tests/app/test_simulation_driver.gd` 185777): compiling is a fixed cost of every run.

### 4.3 Changes (each with the same arithmetic and comparisons as before)

| Step | File | Change | Check | Suite before -> after |
|---|---|---|---|---|
| 7a | `tests/movement/test_hazard_field.gd` | reference search: the boxes of a route at a tick made once (one flat list), ids and kinds read once, the comparisons of `footprint_holds` and `boxes_overlap` written out | `--filter=tests/movement/test_hazard_field`: 12 tests, failed=0 (the field equals the reference in every query, before and after) | 1761 -> 1336 ms |
| 7b | `tests/race/race_kit.gd`, `tests/race/test_race_progress.gd` | `expected_ranking`: the same keys in typed lists, insertion sort with the same comparisons (unique keys); one `RaceState` reused per tick with `copy_state_to` | `--filter=tests/race/test_race_progress`: 12 tests, failed=0 | 2053 -> 1884 ms |
| 7c | `tests/race/test_race_simulation.gd` | `check_shared_race`: five states reused with `copy_state_to` | `--filter=tests/race/test_race_simulation`: 13 tests, failed=0, held_back=2 | 2062 -> 1971 ms |
| 7d | `tests/race/test_race_events.gd` | clean race: `copy_racer_to` and `get_phase()` per tick, the whole state copied once after the race | `--filter=tests/race`: 13 suites, 98 tests, failed=0 | suite 447 ms |
| 7e | `tests/race/recording_pilot.gd` | typed lists beside `_hazards`; `_next_in_lane` gives the place in them; same order and comparisons | `pilot_probe.gd` below; `--filter=tests/race` (above), `--filter=tests/camera` (5 suites, 34 tests, failed=0), `--filter=tests/benchmark` (14 suites, 115 tests, failed=0) | safe options 1469 -> 1064 ms |
| 7f | `tests/movement/test_free_run.gd` | the plain run keeps its state, multiplier and trace bytes at the tick of the last press; the changed script goes on from there (`trace_from`); a new check: the unchanged script resumed there gives the trace hash of the whole plain run | `--filter=tests/movement/test_free_run --long`: 6 tests, failed=0, included=1; default 5 tests | the test 538 ms before (session-2 times) |

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/pilot_probe.gd` (the
written-out pilot drives one racer per lane, rate and three settings of dodge, wander, hop, home lane and ignored
proxies over the greybox course; `original_recording_pilot.gd`, the code of HEAD, is asked in every tick with the
same state): exit 0, `PILOT_PROBE ticks=162000 presses=1380 differing_ticks=0 new_pilot_msec=836 old_pilot_msec=2031`.

### 4.4 Measurement after 7a to 7f

`quick_run.gd`: exit 0, `QUICK_RUN run_msec=54699 held_back=17 TESTS_SUMMARY suites=118 tests=868 failed=0`;
slowest `test_recorded_scripts.gd` 5585, `test_no_tunnelling.gd` 4182, `test_scripts.gd` 2649, `test_recovery.gd`
2427, `test_race_simulation.gd` 1965, `test_race_determinism.gd` 1900, `test_race_progress.gd` 1811,
`test_hazard_run.gd` 1600. Still about 4.7 s above 50000.

### 4.5 The supervisor's checks at the end of session 2

`tools/dev/import`: exit 0, progress lines only (`first_scan_filesystem`, `update_scripts_classes`,
`loading_editor_layout`, each `[ DONE ]`). `tools/dev/run_tests`: exit 0, the expected `ERROR:` blocks only ("probe
error" twice, the `RacerVisual` block), last lines:

```
TESTS_SLOWEST rank=1 msec=5390 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4175 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2625 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2479 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=1896 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=1874 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=7 msec=1844 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=1604 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1370 suite=res://tests/capture/test_camera_capture.gd
TESTS_SLOWEST rank=10 msec=1346 suite=res://tests/capture/test_race_capture.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=54775 since_engine_start_msec=54965
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

## 5. Session 3 (2026-12-27)

### 5.1 Start

`quick_run.gd`: exit 0, `QUICK_RUN run_msec=54726 held_back=17 TESTS_SUMMARY suites=118 tests=868 failed=0`;
slowest `test_recorded_scripts.gd` 5421, `test_no_tunnelling.gd` 4116, `test_scripts.gd` 2616, `test_recovery.gd`
2542, `test_race_simulation.gd` 1887, `test_race_determinism.gd` 1885, `test_race_progress.gd` 1807,
`test_hazard_run.gd` 1585.

### 5.2 Measurements (probes of this folder, each `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/<probe>.gd`)

- `hygiene_cache_probe.gd`: after the 75 suites that run before `tests/hygiene` (`run_msec=26172`), 266 of the 338
  scripts are in the cache (load 0 ms) and 72 are not (2378 ms: later suites and tools). No script is compiled
  twice: no saving there.
- `overhead_probe.gd`: the time outside the tests is 4761 ms in all (first compiles; `test_game_manager.gd` 804 ms)
  in a run of 54875 ms. With a temporary counter in `race_kit.make_race` (reverted at once; `git diff` shows no
  change of `make_race`): `MAKE_RACE count=432 usec=748887` (`test_race_simulation.gd` 61 races, `flow_kit` 82,
  `launch_kit` 54, `perfect_kit` 50): set-ups of races are 0.75 s of the run, game code.
- `play_cost_probe.gd`: `PLAY_COST rate=60 ticks=3795 play_usec=126318 steps_and_player_usec=91199
  with_copy_usec=108050` and `PLAY_COST rate=120 ticks=7590 play_usec=251874 steps_and_player_usec=171807
  with_copy_usec=199307`: about 70 % of a race of a recorded script is the step of the simulation and the rest is
  the `CleanFinishChecker` (both under `scripts/`).
- `tunnel_setup_probe.gd`: per rate, over the 10000 random cases, `random_start` ~90 ms, `random_proxy` ~140 ms,
  the copy ~30 ms, `set_proxies` (`HazardField.new`, game code) ~210 ms; the whole tally 1424 ms (60) and 2029 ms
  (120): the rest is the step of the game integrator.
- Frames: a headless frame sleeps `OS.low_processor_usage_mode_sleep_usec` (6900 us, decision A-010) because no
  window can draw; the 204 frames of a run are ~1.4 s. Changing that is not a means that the task allows: kept.
- `overlap_probe.gd` (for 5.3, 8a): `OVERLAP_PROBE ticks=19800 differing_ticks=0 ticks_with_an_overlap=567
  gap_course_overlap_ticks=150` (the written-out `overlapped` gives the answer of the kit in every tick).
- `filter_times.gd -- --filter=<path>` (per-test times of a filtered run): `--filter=tests/movement/test_recovery`:
  14 tests, failed=0, suite 2538 ms (head-on crash 887 ms, train 393, quiet seconds 331, two racers 216).
- `shape_cost_probe.gd`: `Kit.shape` (hazard kit) ~725-814 us per call, a copy of a held master ~10 us;
  `RaceKit.load_recording` ~861-1058 us per call (`RECORDING_COST`), a copy of a held master ~8-10 us. A `load()` of a
  `.tres` that nothing holds parses the file again.
- `load_cost_probe.gd` (50 loads of each file, nothing held, usec): `greybox_course` 9051,
  `simulation_config` 671, `movement_config` 835, `flow_config` 997, `follow_camera_config` 824,
  `greybox_opportunities` 3575, `hud_roster_placeholder` 844, `scenes/ui/race_hud.tscn` 10120; held: 2 each.
- `hold_probe.gd` (loads and holds the 73 `.tres`/`.tscn`/`.res` files of `res://resources` and `res://scenes`
  first, 1864 ms, then the default run): `HOLD_PROBE run_msec=51132` (failed=1: a line of 101 columns in
  `race_kit.gd`, fixed at once).
- `hold_cost_probe.gd`: `HOLD_COST files=73 load_msec=1847 fingerprint_msec=42` (dearest: `game_manager.tscn`
  678 ms, `benchmark.tscn` 343, `flow_capture.tscn` 170, `stress_flow_race.tres` 150, `latency_probe.tscn` 128,
  scenes that compile game scripts).

### 5.3 Changes (each with the same arithmetic and comparisons as before)

| Step | File | Change | Check | Before -> after |
|---|---|---|---|---|
| 8a | `tests/movement/test_recovery.gd` | `overlapped` written out (the sums and comparisons of `Kit.volume`, `own_box`, `footprint_holds`, `boxes_overlap`) | `overlap_probe.gd` above; `--filter=tests/movement/test_recovery`: 14 tests, failed=0 | suite 2542 -> 2538 ms filtered (head-on 887 ms) |
| 8b | `tests/movement/hazard_kit.gd`, `tests/race/race_kit.gd` | `Kit.shape` copies a held master (`_masters`, `_own_copy`: own tags and schedule); `RaceKit.load_recording` duplicates a held master (`master_of`); `RaceInputScript` holds value types only, no test checks the path or the identity of a recording or a shape, the tools read a script back only after writing it | `filter_times.gd -- --filter=tests/movement`: 19 suites, 169 tests, failed=0 | head-on test 887 -> 628 ms |
| 8c | new `tests/harness/data_hold.gd`, `tests/harness/runner.gd`, `tests/run_all.gd`, new `tests/harness/test_data_hold.gd` + `tests/harness/fixtures/fixture_changes_held_file.gd` | shared master copies of the data files: the default run loads and holds every `.tres`/`.tscn`/`.res` of `res://resources` and `res://scenes` at its start (inside `run_msec`), takes a fingerprint of each (a hash of every stored property, recursively), and at its end fails for every held file that a test changed in place (`TESTS_HELD files=<n> changed=<n>`); a filtered run holds nothing. Audit before: `test_race_simulation.gd:470` and `test_game_manager.gd:140` only read what they load; `scripts/app/scripted_race_runs.gd:159` duplicates the movement config before changing it | `--filter=tests/harness`: 4 suites, failed=0 (the new suite: 4 tests); full run below | `quick_run` 54444 -> run_tests 53808 |

After 8a and 8b: `quick_run.gd`: exit 0, `QUICK_RUN run_msec=54444 held_back=17 ... failed=0`.

### 5.4 The supervisor's checks at the end of session 3

`tools/dev/run_tests`: exit 0, `TESTS_HELD files=73 changed=0`, `TESTS_LONG held_back=17 included=0`,
`TESTS_DURATION run_msec=53808`, `TESTS_INFO passed=872 skipped=0 engine_warnings=0 filter=<none>`,
`TESTS_SUMMARY suites=119 tests=872 failed=0` (the expected `ERROR:` blocks only).

## 6. Session 4 (2026-12-27)

### 6.1 Start and the holding measured

- `quick_run.gd` (no holding yet in the tool): exit 0, `QUICK_RUN run_msec=54148 held_back=17 ... suites=119
  tests=872 failed=0`.
- `quick_run.gd` now holds the files as `run_all.gd` does and takes `--top=<n>`; `-- --top=119`: `TESTS_HELD
  files=73 changed=0`, `QUICK_RUN run_msec=53053 ... failed=0`; the 119 suites add up to ~51.0 s, so ~2.0 s lie
  outside the suites (the holding loads ~1.85 s of it).
- Experiment (reverted, `test_scripts.gd` as before): the load test of the hygiene suite kept every loaded script
  to the end of the run: `QUICK_RUN run_msec=52964`: no later suite compiles a script again, no saving.
- `quick_run.gd -- --roots=res://resources` (56 files held, no scenes): `run_msec=52576` against 52228 with all 73
  (same tree, `suite_times.gd` below): all 73 are kept.

### 6.2 Changes (each with the same arithmetic and comparisons as before)

| Step | File | Change | Check | Before -> after |
|---|---|---|---|---|
| 9a | `tests/movement/test_hazard_run.gd` | `run_once`: one `CanonicalWriter` for the whole trace (`writer.size()` for the size, `to_bytes()` at the end), the bit counts in a `PackedInt32Array` (not counted when a tick has no event), the search for the halfway snapshot only while fewer than 4 are kept | `--filter=tests/movement/test_hazard_run --long`: 8 tests, failed=0 (the pins of the final state and of the trace unchanged) | suite ~1550 -> 1370 ms |
| 9b | `tests/architecture/architecture_scan.gd` | `tools_findings`: the entries of the tools folders read once per run (`_tools_cache`: finding, text, relative path) and filtered by `allowed_paths` in the same order and with the same text | `--filter=tests/architecture`: 3 suites, 32 tests, failed=0 | layer rules ~1000 -> 771 ms |
| 9c | `tests/flow/test_flow_crash.gd` | `_find_first_harm` keeps a snapshot before the first step and after every 64th tick (`KEEP_EVERY_TICKS`); `_snapshot_before` restores the latest kept one at or before the tick of the harm and steps on, instead of replaying the race from tick 0 | `crash_snapshot_probe.gd`: `CRASH_SNAPSHOT_PROBE cases=6 equal=6` (old replay 293 ms in all, new 5 ms); `--filter=tests/flow/test_flow_crash`: 4 tests, failed=0 | ~700 -> 408 ms |
| 9d | `tests/flow/test_flow_speed.gd` | random sequences: one `InputFrame` filled per tick, `copy_racer_to(0, racer)` instead of the whole state | `--filter=tests/flow/test_flow_speed --long`: 6 tests, failed=0 | 1211 -> 1010 ms filtered |

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/test_times.gd -- --out=res://development/autonomy/evidence/03-test-time-budget/test_times_session4.txt`
(after 9a to 9c; that tool holds nothing): exit 0, `TEST_TIMES tests=872 sum_of_tests_msec=48417 run_msec=53200
TESTS_SUMMARY suites=119 tests=872 failed=0`.

Checked and left (no saving within the task's means): the capture suites (the fixtures under `scenes/capture`
play the race), `test_skill_guard_repeat.gd` (its kit is lean), `test_recorded_scripts.gd` (`Kit.play` is lean: the
step and `scripts/race/clean_finish_checker.gd` are game code), and no second default-run suite proves the
statement of a further whole-course sweep (the recovery scripts to the finish are played only by
`test_recorded_scripts.gd`; `test_flow_crash.gd` plays them only up to the harm).

### 6.3 Final runs on the final code tree

`tools/dev/import`: exit 0, progress lines only. Then three default runs one after the other, `tools/dev/run_tests`
each; their last lines are in `final_runs.txt` of this folder:

| Run | Exit | `run_msec` | Suites / tests | failed / skipped / engine_warnings | `TESTS_HELD` | `TESTS_LONG` |
|---|---|---|---|---|---|---|
| 1 | 0 | **51906** | 119 / 872 | 0 / 0 / 0 | files=73 changed=0 | held_back=17 included=0 |
| 2 | 0 | **52792** | 119 / 872 | 0 / 0 / 0 | files=73 changed=0 | held_back=17 included=0 |
| 3 | 0 | **55924** | 119 / 872 | 0 / 0 / 0 | files=73 changed=0 | held_back=17 included=0 |

Run 3 was slower in its first suites (`test_architecture_scan.gd` 379 ms, `test_layer_rules.gd` 2058 ms against
170-171 and 772-831 ms in runs 1 and 2) with nothing changed between the runs: the variation of the machine.

The long run right after run 3, `tools/dev/run_tests -- --long`: exit 0, `TESTS_LONG held_back=0 included=17`,
`TESTS_DURATION run_msec=92695`, `TESTS_INFO passed=889 skipped=0 engine_warnings=0 filter=<none>`,
`TESTS_SUMMARY suites=119 tests=889 failed=0`.

`git diff --stat -- scripts resources scenes assets tests/core`: no output. `git status --porcelain -- scripts
resources scenes assets tests/core`: no output.

### 6.4 Per-suite times after

`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/suite_times.gd -- --out=res://development/autonomy/evidence/03-test-time-budget/test_times_after.txt`
(the format of the tool of 02 plus a `SUITE_TIME` line per suite, holding the files as the default run does):
exit 0, `TESTS_HELD files=73 changed=0`, `TEST_TIMES tests=872 sum_of_tests_msec=47098 sum_of_suites_msec=50511
run_msec=52445 TESTS_SUMMARY suites=119 tests=872 failed=0`.

Session 5: `tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/suite_table.gd`:
exit 0, `SUITE_TABLE suites=119 tests_before=868 tests_after=872 sum_before_msec=53965 sum_after_msec=46778`
(the sums of the `TEST_TIME` lines per suite) -> `suite_table.md`, the table of every suite before and after.

## 7. Tests that left the default run

| Test | Statement | Where it is still proven |
|---|---|---|
| `tests/race/test_race_determinism.gd::test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates` (new name of the second run of the two former tests `test_two_runs_give_the_same_and_the_pinned_hashes_at_{60,120}_ticks_per_second`) | a second run of the race of four recorded scripts gives the same state hashes and the same end tick at 60 and 120 ticks per second | in the long run (`LONG_TESTS` of the suite; passed in the long run of 6.3). In the default run, `test_one_run_gives_the_pinned_hashes_and_end_tick_at_{60,120}_ticks_per_second` check one run per rate against the pinned hashes and the new pin `END_TICKS` (60: 3794, 120: 7589), so a run that differed from the pinned one fails there; `test_a_snapshot_restored_into_a_new_race_replays_every_tick_with_the_same_hash` replays every tick |

No other test left the default run; every other saving keeps the test and its checks.

## 8. Result

`run_msec` 51906, 52792 and 55924 against the target of at most 50000 in each of three consecutive runs: **not met**
(1906, 2792 and 5924 ms above). Baseline 59745 (PLAN-03) and 59649 (1.2): the runs 1 and 2 are 7.7 s and 6.9 s
faster with every statement still proven. What is left is mostly game code that the task may not change: the step
of the simulation and `CleanFinishChecker` (~70 % and ~30 % of a recorded race, 5.2), the game integrator in the
random cases of `test_no_tunnelling.gd` (5.2), the compiling of the scripts (~3.4 s outside the tests and ~2.4 s in
the load test of the hygiene suite, which compiles the scripts that no suite loads earlier), the set-ups of races
(0.75 s) and the frames of a headless run (~1.4 s of sleep set by decision A-010). Recorded as KI-066 (OPEN) in
docs/KNOWN_ISSUES.md.

## 9. Session 5: the documents and the supervisor's checks after the last edit

Session 5 changed no test or harness file: it wrote `suite_table.md` (6.4), sections 5 to 9 of this file,
`docs/TESTING_GUIDE.md` (update note, section 1 last note, `TESTS_HELD` in section 2, rule 5 of section 5),
`docs/KNOWN_ISSUES.md` (update note, KI-066 in sections C and I) and the new "Phase 03 task log" of
`docs/DEVELOPMENT_STATUS.md`. No suite reads these documents. After the last edit:

`tools/dev/import`: exit 0, progress lines only (`first_scan_filesystem`, `loading_editor_layout`, each `[ DONE ]`).

`tools/dev/run_tests`: exit 0, the expected `ERROR:` blocks only ("probe error of the error log test", "probe error
after the log was removed", the `RacerVisual` block of `test_racer_visual.gd`), last lines:

```
TESTS_HELD files=73 changed=0
TESTS_SLOWEST rank=1 msec=5413 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4152 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2626 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2064 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=1955 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=1844 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=1827 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=8 msec=1422 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1291 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1289 suite=res://tests/capture/test_camera_capture.gd
TESTS_LONG held_back=17 included=0
TESTS_DURATION run_msec=52562 since_engine_start_msec=52781
TESTS_INFO passed=872 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=119 tests=872 failed=0
```

52562 ms: 2.6 s above the target of 50000 and 7.4 s below the rule of 60 s, within the spread of 6.3.
