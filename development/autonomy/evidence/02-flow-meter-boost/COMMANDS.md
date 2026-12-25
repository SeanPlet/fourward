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
