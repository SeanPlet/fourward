# Commands of task 02-flow-meter-boost

Every command was run from the repository root with the wrappers of `tools/dev`, each as one Bash call.
Outputs are quoted as the tool printed them (relevant lines; progress lines of the import left out).

## 1. Before the first change (session 1, 2026-12-25, HEAD afd5ddb, tree untouched)

### 1.1 `tools/dev/import`

Exit code 0. Output: the engine banner `Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`,
the steps of `first_scan_filesystem` and `loading_editor_layout`, each ending `[ DONE ]`. No `SCRIPT ERROR:`
and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests`

Exit code 0. The intended `ERROR:` lines of the probe tests (`test_scripted_race_runs.gd` lines 190 and 198,
`test_racer_visual.gd` line 141) appear as on every run; no `SCRIPT ERROR:` and no `Parse Error:` line. Last
lines:

```
TESTS_SLOWEST rank=1 msec=5937 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5708 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4341 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2537 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2291 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2140 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=7 msec=2000 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=8 msec=1898 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=9 msec=1623 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=10 msec=1599 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=47489 since_engine_start_msec=47677
TESTS_INFO passed=707 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=707 failed=0
```

**`run_msec` before: 47489** (86 suites, 707 tests, 0 failed).

## 2. After the code of the economy (session 2, before the new suites)

### 2.1 `tools/dev/import`

Exit code 0. `update_scripts_classes` registered `BoostState`, `FlowChange`, `FlowComponent`, `FlowConfig`,
`FlowEconomy`, `RewardGroup`, `SkillEvent`, `SkillLog`, `SkillLogEntry` and the changed `RacerState`,
`RaceEvents`, `RaceSetup`, `RaceSimulation`; every step `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:`.

### 2.2 `tools/dev/run_tests` (full) and filtered runs

The full run: exit code 1, `TESTS_DURATION run_msec=52756`; the output was cut by the tool in the middle, so
each area was run alone with `tools/dev/run_tests -- --filter=<area>`:

| Filter | Result |
|---|---|
| `tests/movement/` | `TESTS_SUMMARY suites=18 tests=163 failed=0`: the free-run and hazard-run pins of `MotionState` hold unchanged |
| `tests/benchmark/` | `suites=12 tests=106 failed=0` |
| `tests/c` (camera, capture, core) | `suites=15 tests=102 failed=0` |
| `tests/d` (data, debug) | `suites=7 tests=44 failed=0` |
| `tests/h` (harness, hygiene) | `suites=4 tests=46 failed=0` |
| `tests/race/test_race_` | `suites=6 tests=57 failed=3`: `test_race_simulation` and `test_race_progress` pass with `speed_scales`; failures are the two pins of `test_race_determinism` per rate and the catalogue test of `test_race_events` (seven types expected) |

### 2.3 Re-pin of the race (docs/TESTING_GUIDE.md section 9.3)

**Reason.** `RacerState` now holds `FlowComponent` (meter, combo, grace, ledger, groups, boost) in its canonical
bytes and `SNAPSHOT_VERSION` is 2 (TD-047), so every state hash of a race changes, also where no FLOW value is
ever set. No movement rule, tunable, course or script changed: the movement suites pass with their pins, and
`test_recorded_scripts.gd` failed only on its hash pins (finish ticks, fractions and clean checks passed).

**Steps.** (1) every other suite of `tests/race` passed; (2) `tools/dev/run_tests --
--filter=tests/race/test_recorded_scripts` failed with `expected <old> (String) but got <new> (String)` and
`tools/dev/run_tests -- --filter=tests/race/test_race_` showed the determinism values; (3) a second run of each
(`--filter=tests/race/test_recorded_scripts`, `--filter=tests/race/test_race_determinism`) printed the same new
values, line for line; (4) the new values went into `PINNED`.

`tests/race/test_race_determinism.gd` (`PINNED`):

| Rate | Value | Old | New |
|---|---|---|---|
| 60 | final | 6bc9e1efe0d7b5e4 | 54435adf19bde439 |
| 60 | samples | 2714efda04ce03df | 4fcedaf61566e702 |
| 120 | final | 5038ff0b10357d6d | 001bd226f3bdc7b1 |
| 120 | samples | 586762fff1c8f973 | 7caffb9430080d27 |

`tests/race/test_recorded_scripts.gd` (`PINNED`, hash at the finish):

| Script | 60 old | 60 new | 120 old | 120 new |
|---|---|---|---|---|
| clean_01 | 23abd347a94d1d27 | 1ce34dc4c04bd447 | 4dc96471fd73d8bd | 7dcd4ab95a033868 |
| clean_02 | 66782f5c00fb5108 | 51c7598295bb6d16 | 7d38f52c9a69e06c | 6c42eb8e28c72418 |
| clean_03 | 66782f5c00fb5108 | 51c7598295bb6d16 | 7d38f52c9a69e06c | 6c42eb8e28c72418 |
| clean_04 | 400ce517152ac8ad | 5efae06c77a3e51a | 63ef361fb6306bc5 | 63752d0b7b34562b |
| clean_05 | 772d7d0535dd12fb | 283dc6fdc6fbfda2 | 32caf674988faa3c | 0ee6a1c0468ef2ee |
| clean_06 | 6fc88bcfbbf6a706 | 3d848358429293ea | 6bfe5637f3b85337 | 3bd8df12fd66f205 |
| clean_07 | 63771fbae7ed0387 | 6df955b2f5eb876f | 18b66e1aaff86f89 | 22a924f6f01b3890 |
| clean_08 | 1600036b8d4fce03 | 4f1611b41f5c6455 | 66765d455d568798 | 0c91317c0bd9e6e7 |
| clean_09 | 1752a8da8b33681f | 10c516142b9be995 | 6c0facc31cd0326d | 167bc4a5950a9acf |
| clean_10 | 1bae848fb88b7d61 | 7e0cdf0a9c80a1ca | 71c5cd5fab31eae6 | 641e7c8cafcdf04d |
| clean_18 | 0043a39cbb6ac7fe | 3512d18be06539dd | 32fb04b1a9c9de5d | 1a6dffbd9b7f310b |
| recovery_minor | 6d8ebaf863229e95 | 42eefd5170b85b00 | 57b31f73b647d8f4 | 5f10216481e71e04 |
| recovery_major | 647a612a66662744 | 6f9c97744e22beaa | 1be09dfdf79bdfda | 564b6989ed88dba2 |
| recovery_fall | 56634ed55c344d72 | 7d27b39c003405ad | 2ed8b470eb27412e | 646c51eea7f11f97 |

`tests/app/test_scripted_race_runs.gd` (`HEADLESS_FINAL_HASH`, the hash of `clean_01`, which equals the pin
above by design): 60 `23abd347a94d1d27` -> `1ce34dc4c04bd447`, 120 `4dc96471fd73d8bd` -> `7dcd4ab95a033868`. The
full run of section 2.2 printed the 60 Hz pair (`expected <23abd347a94d1d27> (String) but got
<1ce34dc4c04bd447> (String)`); the finish tick 3794 of that suite stayed.

### 2.4 `tools/dev/run_tests -- --filter=tests/flow/` (first FLOW suite)

```
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_combo.gd msec=186
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=1 tests=5 failed=0
```

Not yet run after the re-pin edits: the race and app suites (next session, first action).

## 3. Session 3: the re-pin confirmed, then the remaining suites

### 3.1 `tools/dev/import`

Exit code 0. `update_scripts_classes` registered `FlowEconomy` and `RaceSimulation`; every step `[ DONE ]`. No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 3.2 `tools/dev/run_tests -- --filter=tests/race/`

```
TEST_SUITE res://tests/race/test_course_safe_options.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_event_bus.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_events.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_progress.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TESTS_LONG held_back=3 included=0
TESTS_DURATION run_msec=21548 since_engine_start_msec=21762
TESTS_INFO passed=69 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=8 tests=69 failed=0
```

The re-pinned values of section 2.3 hold; the finish ticks and fractions of the 14 scripts are checked by
`test_recorded_scripts.gd` (passed).

### 3.3 `tools/dev/run_tests -- --filter=tests/app/`

```
TEST_SUITE res://tests/app/test_game_manager.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_user_args.gd tests=14 failed=0 skipped=0
TESTS_DURATION run_msec=5746 since_engine_start_msec=5961
TESTS_INFO passed=46 skipped=0 engine_warnings=0 filter=tests/app/
TESTS_SUMMARY suites=5 tests=46 failed=0
```

The two `ERROR: probe error ...` lines of `test_scripted_race_runs.gd` (lines 192 and 200) are the intended probes.

### 3.4 `tools/dev/run_tests` (full, before the new suites of session 3)

Exit code 1. Last lines:

```
TESTS_SLOWEST rank=1 msec=7488 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5648 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4333 suite=res://tests/movement/test_recovery.gd
TESTS_LONG held_back=5 included=0
TESTS_DURATION run_msec=51709 since_engine_start_msec=51901
TESTS_INFO passed=711 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=87 tests=712 failed=1
```

The one failure is `tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script`
(the ARCH blocks of `RacerState`, `RaceSetup`, `RaceSimulation` and `RaceEvents` still show the Phase 01 code); it
stays until docs/ARCHITECTURE.md is updated (next session).

### 3.5 `tools/dev/import`, then `tools/dev/run_tests -- --filter=tests/flow/` (the new suites)

Import: exit code 0, every step `[ DONE ]`. First run: exit code 1, `TESTS_SUMMARY suites=6 tests=33 failed=4`; all
four failures expected no `race_started` in the first step after `FlowKit.open_race` (the kit stopped at the first
racing tick); `test_flow_speed.gd` took 3501 ms. Fixes: `open_race` also steps the first racing tick; the random
sequences use one racer per sequence on one of eight races of a drawn speed scale. Second run:

```
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_boost.gd msec=260
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_caps_ledger.gd msec=137
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_combo.gd msec=176
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_crash.gd msec=882
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=1394
TEST_SUITE res://tests/flow/test_flow_state.gd tests=8 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_state.gd msec=270
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=7082 since_engine_start_msec=7291
TESTS_INFO passed=33 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=6 tests=33 failed=0
```

### 3.6 `tools/dev/run_tests -- --filter=tests/flow/test_flow_speed --long`

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=22315
TESTS_LONG held_back=0 included=1
TESTS_DURATION run_msec=26578 since_engine_start_msec=26767
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=tests/flow/test_flow_speed
TESTS_SUMMARY suites=1 tests=5 failed=0
```

The long test runs 1000 seeded sequences of 2 s per rate; the default run has 200 of 0.5 s per rate.

### 3.7 `tools/dev/run_tests -- --filter=tests/architecture/` (R12 scan, flow fixture tree)

Exit code 1: `test_architecture_scan.gd tests=14 failed=0` (with the new fixture test of `fixtures/flow_layer`),
`test_layer_rules.gd tests=11 failed=0` (with the project-wide R12 test and the nine flow scripts in
`KNOWN_SIMULATION_SCRIPTS`), `test_interface_document.gd tests=6 failed=1` (the expected failure of 3.4).
`TESTS_DURATION run_msec=5425`, `TESTS_SUMMARY suites=3 tests=31 failed=1`.

Not yet run: `tests/data/test_flow_defaults.gd` (written in session 3; its TD-044 citation needs the TD entry).

## 4. Session 4: TD entries, documents, the last suites and the full run

### 4.1 `tools/dev/import` (after TD-044 to TD-047 were appended to docs/TECHNICAL_PLAN.md)

Exit code 0. Every step `[ DONE ]` (`first_scan_filesystem`, `update_scripts_classes`, `loading_editor_layout`). No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 4.2 `tools/dev/run_tests -- --filter=tests/data/`

```
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/data/test_flow_defaults.gd msec=41
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=4460 since_engine_start_msec=4655
TESTS_INFO passed=47 skipped=0 engine_warnings=0 filter=tests/data/
TESTS_SUMMARY suites=6 tests=47 failed=0
```

`test_flow_defaults.gd` compares the 18 values of `FlowConfig` (script defaults and `resources/flow/flow_config.tres`)
with its table: 17 pack values whose fragments stand verbatim in 01 "FLOW economy" and "Boost and Overdrive", and the
plan value `skill_log_capacity` 512, whose row stands in TD-044.

### 4.3 `tools/dev/run_tests -- --filter=tests/architecture/` (after the blocks of docs/ARCHITECTURE.md were updated)

Sections 4.4, 4.6 and 4.16 updated (`RacerState`, `RaceSetup`, `RaceSimulation`, `RaceEvents`), section 4.22 added with
the blocks of the nine classes of `scripts/flow`, and the nine classes appended to `IMPLEMENTED` of
`tests/architecture/test_interface_document.gd`:

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=5424 since_engine_start_msec=5613
TESTS_INFO passed=31 skipped=0 engine_warnings=0 filter=tests/architecture/
TESTS_SUMMARY suites=3 tests=31 failed=0
```

The failure of sections 3.4 and 3.7 is gone: every block of an existing class equals its script.

### 4.4 `tools/dev/run_tests -- --filter=tests/flow/` (with the new size test of `test_flow_state.gd`)

```
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=7206 since_engine_start_msec=7433
TESTS_INFO passed=34 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=6 tests=34 failed=0
```

`test_an_empty_flow_state_and_a_snapshot_have_their_documented_sizes` measures the sizes that TD-047 and docs/ARCHITECTURE.md
sections 4.4 and 4.22 state: an empty FLOW state 49 bytes, a racer 270 (221 + 49), three keys and two groups 163
(49 + 3 * 16 + 2 * 33), a snapshot 331 bytes for one racer and 1165 for four, at 60 and at 120 ticks per second.

## 5. Session 5: the remaining documents, then the final runs

Written before these runs: docs/FLOW_SYSTEM.md (new), the section 5 intro of docs/ARCHITECTURE.md, docs/TESTING_GUIDE.md
(header note, section 3 item 1, section 9.1, the re-pin note of 9.3, the R12 bullet of 9.5), docs/KNOWN_ISSUES.md (KI-064,
KI-065, register H). No script was changed before 5.1.

### 5.1 `tools/dev/import`

Exit code 0. Every step `[ DONE ]` (`first_scan_filesystem`, `update_scripts_classes`, `loading_editor_layout`). No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 5.2 `tools/dev/run_tests -- --filter=tests/architecture/`

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=5478 since_engine_start_msec=5677
TESTS_INFO passed=31 skipped=0 engine_warnings=0 filter=tests/architecture/
TESTS_SUMMARY suites=3 tests=31 failed=0
```

### 5.3 `tools/dev/run_tests` (full): one failure

Exit code 1. The middle of the output was cut by the tool; last lines:

```
TESTS_SLOWEST rank=1 msec=7516 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5733 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4415 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3089 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2433 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2384 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2206 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2069 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1972 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1719 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=6 included=0
TESTS_DURATION run_msec=55064 since_engine_start_msec=55288
TESTS_INFO passed=751 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=93 tests=752 failed=1
```

### 5.4 `tools/dev/run_tests -- --filter=tests/h` (to find the failure)

Exit code 1:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/test_flow_state.gd:40 has 101 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TESTS_SUMMARY suites=4 tests=46 failed=1
```

A line of the round-trip test written in session 4 was one column too long. Fix: the message argument of that
`check` call moved to the next line (no change of what the test checks).

### 5.5 After the fix: `tools/dev/run_tests -- --filter=tests/hygiene/` and `-- --filter=tests/flow/`

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=7 failed=0
```

```
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TESTS_LONG held_back=1 included=0
TESTS_DURATION run_msec=7154 since_engine_start_msec=7347
TESTS_SUMMARY suites=6 tests=34 failed=0
```

### 5.6 `tools/dev/import` (the final tree)

Exit code 0. Every step `[ DONE ]` (`first_scan_filesystem`, `loading_editor_layout`). No `SCRIPT ERROR:` and no
`Parse Error:` line.

### 5.7 `tools/dev/run_tests` (full, the final tree)

Exit code 0. Every suite printed `failed=0`; the only `ERROR:` blocks are the three intended probes
(`test_scripted_race_runs.gd` lines 192 and 200, `test_racer_visual.gd` line 141); no `SCRIPT ERROR:` and no
`Parse Error:` line. The FLOW suites in this run:

```
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
```

Last lines:

```
TESTS_SLOWEST rank=1 msec=8044 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5856 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4455 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3114 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2445 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=6 msec=2396 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2307 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2077 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=2016 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1669 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=6 included=0
TESTS_DURATION run_msec=56641 since_engine_start_msec=56832
TESTS_INFO passed=752 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=93 tests=752 failed=0
```

### 5.8 `run_msec` before and after

| Run | Suites | Tests | Failed | `run_msec` |
|---|---|---|---|---|
| Before the first change (section 1.2) | 86 | 707 | 0 | **47489** |
| The final tree (section 5.7) | 93 | 752 | 0 | **56641** |

The default run stays under 60 s, with 3.4 s to spare. Where the 9.2 s went, from the per-suite lines of sections 1.2
and 5.7:

- The seven new suites take about 3.0 s: `tests/flow` 2922 ms, `test_flow_defaults.gd` 36 ms.
- The race suites take 3.6 s more: `test_recorded_scripts.gd` +2107 ms, `test_race_determinism.gd` +577,
  `test_race_simulation.gd` +498 and `test_race_progress.gd` +454. Each racer of each tick now runs its FLOW part
  inside `RaceSimulation.step`, and the state is bigger to copy and to hash. `CleanFinishChecker.observe` calls
  `copy_state_to` every tick, and `FlowComponent.copy_from` duplicates the two ledger arrays each time (not
  measured alone).
- The rest are suites whose code did not change: the four movement suites of the list differ by +16 to +154 ms
  between the two runs, which is run-to-run variation (02-test-time-budget measured about 2 s between runs of
  one tree).

`TESTS_LONG held_back=6`: the five long tests of task `02-test-time-budget` and the long sequence test of
`tests/flow/test_flow_speed.gd`. All six ran on the final tree in section 5.9.

### 5.9 The long tests on the final tree (this task changes the simulation; docs/TESTING_GUIDE.md section 1)

Three filtered runs with `--long` hold the six long tests (three in `tests/race`, two in `tests/movement`, one in
`tests/flow`). Each run exited 0.

`tools/dev/run_tests -- --long --filter=tests/race/`:

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=15 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_simulation.gd msec=5448
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=11807
TESTS_LONG held_back=0 included=3
TESTS_DURATION run_msec=29041 since_engine_start_msec=29235
TESTS_INFO passed=72 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=8 tests=72 failed=0
```

`tools/dev/run_tests -- --long --filter=tests/movement/`:

```
TEST_SUITE res://tests/movement/test_free_run.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TESTS_LONG held_back=0 included=2
TESTS_DURATION run_msec=24686 since_engine_start_msec=24875
TESTS_INFO passed=165 skipped=0 engine_warnings=0 filter=tests/movement/
TESTS_SUMMARY suites=18 tests=165 failed=0
```

`tools/dev/run_tests -- --long --filter=tests/flow/`:

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=22605
TESTS_LONG held_back=0 included=1
TESTS_DURATION run_msec=28360 since_engine_start_msec=28551
TESTS_INFO passed=35 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=6 tests=35 failed=0
```

The long tests that ran: one in `test_recorded_scripts.gd` (9 to 10 tests), two in `test_race_simulation.gd` (13 to
15), one each in `test_free_run.gd` (5 to 6) and `test_hazard_run.gd` (7 to 8), and the 1,000 random FLOW sequences of
2 s per rate in `test_flow_speed.gd` (4 to 5). None failed.
