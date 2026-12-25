# Commands of task 02-perfect-dodge-slide

Every command was run from the repository root with the wrappers of `tools/dev`, each as one Bash call.
Outputs are quoted as the tool printed them (relevant lines; progress lines of the import left out).

## 1. Session 1 (2026-12-25, HEAD cbc269f)

Session 1 read the binding documents and code, fixed the design (handover
`development/autonomy/handovers/02-perfect-dodge-slide.md`) and added two standalone classes,
`scripts/flow/skill_opportunity.gd` (`SkillOpportunity`) and `scripts/flow/skill_opportunity_set.gd`
(`SkillOpportunitySet`). Nothing references them yet. No other file of the game changed.

`run_msec` before: **not measured in this task yet**. The first action of session 2 is a full
`tools/dev/run_tests` on the tree before the validator is wired in. The last known full run is
`run_msec=56641` (task 02-flow-meter-boost).

### 1.1 `tools/dev/import`

Exit code 0. `update_scripts_classes` registered `SkillOpportunity` and `SkillOpportunitySet`. Every step ended
`[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests -- --filter=tests/architecture/`

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=5362 since_engine_start_msec=5572
TESTS_INFO passed=31 skipped=0 engine_warnings=0 filter=tests/architecture/
TESTS_SUMMARY suites=3 tests=31 failed=0
```

### 1.3 `tools/dev/run_tests -- --filter=tests/hygiene/`

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=5397 since_engine_start_msec=5591
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene/
TESTS_SUMMARY suites=1 tests=7 failed=0
```

The full default run was not made in session 1 (the supervisor asked for a wrap-up at 76 % context).

## 2. Session 2 (2026-12-25, HEAD cbc269f)

### 2.1 `tools/dev/import`

Exit code 0. Every step ended `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 2.2 `tools/dev/run_tests` — `run_msec` before

Run on the tree of session 1 (HEAD plus the two unused classes), before any wiring. Exit code 0.

```
TESTS_LONG held_back=6 included=0
TESTS_DURATION run_msec=55389 since_engine_start_msec=55587
TESTS_INFO passed=752 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=93 tests=752 failed=0
```

**`run_msec` before = 55389.** The ten slowest suites and the notes on the expected engine errors are in
`run_before.txt` of this folder.

### 2.3 Not run after the edits of session 2

Session 2 then wrote `scripts/flow/skill_state.gd`, `scripts/flow/skill_action_validator.gd`, three pack
values of `FlowConfig`, three fields of `SkillLogEntry` and their ARCHITECTURE 4.22 blocks. The supervisor
asked for a wrap-up at 79 % context before an import or a test run of those edits: **not run** in session 2.

## 3. Session 3 (2026-12-25, HEAD cbc269f)

### 3.1 `tools/dev/import` (start of the session, on the tree of session 2)

Exit code 0. `update_scripts_classes` registered `FlowConfig`, `SkillActionValidator`, `SkillLogEntry` and
`SkillState`; every step ended `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 3.2 `tools/dev/import` (after the wiring: FlowChange, RaceEvents, RaceCourse, RacerState, RaceSimulation, the rewritten validator)

Exit code 0. Registered `FlowChange`, `FlowConfig`, `SkillActionValidator`, `SkillLogEntry`, `SkillState`,
`RacerState`, `RaceCourse`, `RaceEvents`, `RaceSimulation`; every step `[ DONE ]`. No `SCRIPT ERROR:` and no
`Parse Error:` line.

### 3.3 `tools/dev/run_tests -- --filter=tests/data/`

Exit code 1, expected at that point: the course file did not yet write `opportunity_set`.

```
TEST_FAIL res://tests/data/test_course_data.gd::test_every_exported_value_has_a_row_or_is_a_list_of_the_layout -- res://resources/maps/greybox_course.tres writes opportunity_set
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=4584 since_engine_start_msec=4859
TESTS_INFO passed=46 skipped=0 engine_warnings=0 filter=tests/data/
TESTS_SUMMARY suites=6 tests=47 failed=1
```

`test_flow_defaults.gd` passes with the three new rows (21 rows, 20 pack values).

### 3.4 `tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd`

Exit code 0. Full output in `write_opportunities.log` of this folder. Summary line:

```
OPPORTUNITIES_SUMMARY opportunities=41 not_opportunities=29 proxies=70 file=res://resources/maps/greybox_opportunities.tres
```

22 slide opportunities (every overhead sign), 19 dodge opportunities (18 full blockers with a free lane beside
them, and the scheduled blocker 202). Not opportunities: 24 low barricades and the gap 142 (their safe option is
a jump; 01 has no perfect jump), the blockers 110, 124, 290 and 294 (no free lane beside them in their row).
Then `resources/maps/greybox_course.tres` was given `opportunity_set = ExtResource("9_opportunities")`, and
`tests/data/test_course_data.gd` lists `opportunity_set` among the layout lists.

### 3.5 `tools/dev/import` (with the new data file)

Exit code 0, every step `[ DONE ]`, no `SCRIPT ERROR:` and no `Parse Error:` line.

### 3.6 `tools/dev/run_tests -- --filter=tests/race/`

Exit code 1. Every failure is a **hash pin**; no finish tick, fraction or clean check failed. The pins change
because the layout changed on purpose (`SNAPSHOT_VERSION` 3, `RacerState.skills`), and because the scripts may
now earn FLOW on the opportunities. The re-pin by `docs/TESTING_GUIDE.md` section 9.3 is still to be done (next
session), with the values confirmed by a fresh run. Values of this run (old pinned value -> value now):

| Pin | Old | Now |
|---|---|---|
| determinism final hash, 60 | 54435adf19bde439 | 1953cd22b9107822 |
| determinism hash of the samples, 60 | 4fcedaf61566e702 | 555b4913676235a7 |
| determinism final hash, 120 | 001bd226f3bdc7b1 | 48055af67df86fc6 |
| determinism hash of the samples, 120 | 7caffb9430080d27 | 5dff3716694844e6 |
| clean_01 finish, 60 / 120 | 1ce34dc4c04bd447 / 7dcd4ab95a033868 | 0f51264bfd356718 / 2e31baba63749bca |
| clean_02 finish, 60 / 120 | 51c7598295bb6d16 / 6c42eb8e28c72418 | 588277e947f7c70a / 219bbfc4e6cb953d |
| clean_03 finish, 60 / 120 | 51c7598295bb6d16 / 6c42eb8e28c72418 | 18d37ba2ecd8d175 / 509354bd5db34a86 |
| clean_04 finish, 60 / 120 | 5efae06c77a3e51a / 63752d0b7b34562b | 298e2b360846468e / 126d53d3f91e7824 |
| clean_05 finish, 60 / 120 | 283dc6fdc6fbfda2 / 0ee6a1c0468ef2ee | 7a844b5deccea397 / 564efcfcb4e4ff49 |
| clean_06 finish, 60 / 120 | 3d848358429293ea / 3bd8df12fd66f205 | 2a3d572e0b82ab95 / 1101371f8e5b1b33 |
| clean_07 finish, 60 / 120 | 6df955b2f5eb876f / 22a924f6f01b3890 | 6ea9671e718f3176 / 3ec5b5a1f601e2fa |
| clean_08 finish, 60 / 120 | 4f1611b41f5c6455 / 0c91317c0bd9e6e7 | 1d3e188e1414d98a / 56018d98f8ada1ac |
| clean_09 finish, 60 / 120 | 10c516142b9be995 / 167bc4a5950a9acf | 606474d64aa9d79b / 681c1ec22a66e264 |
| clean_10 finish, 60 / 120 | 7e0cdf0a9c80a1ca / 641e7c8cafcdf04d | 5ab8be15054b27b6 / 15e89b5cafe31bc3 |
| clean_18 finish, 60 / 120 | 3512d18be06539dd / 1a6dffbd9b7f310b | 490e819d2eb00488 / 51ee4468e404e423 |
| recovery_minor finish, 60 / 120 | 42eefd5170b85b00 / 5f10216481e71e04 | 1c2ae10e3596a3e2 / 3f04eb42c49acf1f |
| recovery_major finish, 60 / 120 | 6f9c97744e22beaa / 564b6989ed88dba2 | 733c7a0d7ec1dfa3 / 3778428b44fbc3d5 |
| recovery_fall finish, 60 / 120 | 7d27b39c003405ad / 646c51eea7f11f97 | 2de171b3eff2f685 / 3fcc5354b5d0f8c5 |

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=2 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=4 skipped=0
TESTS_LONG held_back=3 included=0
TESTS_DURATION run_msec=23789 since_engine_start_msec=23981
TESTS_INFO passed=63 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=8 tests=69 failed=6
```

The other six race suites pass (safe options, course, event bus, events with the catalogue of 16 types,
progress, simulation).

### 3.7 Denied in session 3

An edit of `tests/camera/camera_kit.gd` (outside the write scope) was denied. It was not needed: that kit builds
its changed course with `race_kit.load_open_course`, which now sets `opportunity_set = null`.

### 3.8 Not run in session 3

The full default run, `--filter=tests/flow/`, `--filter=tests/architecture/`, `tests/app` and the new suites
(not written yet). The supervisor asked for a wrap-up at 75 % context.

## 4. Session 4 (2026-12-25, HEAD cbc269f)

### 4.1 `tools/dev/import` (start of the session, on the tree of session 3)

Exit code 0. Every step ended `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 4.2 `tools/dev/run_tests -- --filter=tests/flow/` (before the edit of `test_flow_state.gd`)

Exit code 1, the two expected failures of the layout of version 3 (old -> new):

```
TEST_FAIL res://tests/flow/test_flow_state.gd::test_an_empty_flow_state_and_a_snapshot_have_their_documented_sizes -- bytes of a racer without FLOW: expected <270> (int) but got <274> (int)
TEST_FAIL_MORE ... -- a snapshot of one racer at 60: expected <331> (int) but got <335> (int)
TEST_FAIL_MORE ... -- a snapshot of four racers at 60: expected <1165> (int) but got <1181> (int)
TEST_FAIL_MORE ... -- a snapshot of one racer at 120: expected <331> (int) but got <335> (int)
TEST_FAIL_MORE ... -- a snapshot of four racers at 120: expected <1165> (int) but got <1181> (int)
TEST_FAIL res://tests/flow/test_flow_state.gd::test_a_snapshot_of_version_2_round_trips_with_every_flow_field -- the snapshot has version 2, at 60 ticks per second: expected <2> (int) but got <3> (int)
TESTS_DURATION run_msec=7518 since_engine_start_msec=7709
TESTS_INFO passed=32 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=6 tests=34 failed=2
```

`tests/flow/test_flow_state.gd` then takes the layout of version 3: a racer 221 + 49 + 4 bytes (an empty
`SkillState` is its s32 count; an attempt adds 26 bytes), snapshots 335 and 1181 bytes, version 3, and the
test `test_snapshots_of_versions_1_and_2_are_refused` refuses the layouts of versions 1 and 2 under the labels
1, 2 and 3, and the layout of version 3 under the labels 1 and 2.

### 4.3 `tools/dev/run_tests -- --filter=tests/flow/test_flow_state.gd`

```
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TESTS_DURATION run_msec=4549 since_engine_start_msec=4744
TESTS_SUMMARY suites=1 tests=9 failed=0
```

### 4.4 Re-pin of the race (docs/TESTING_GUIDE.md section 9.3), second run of the new values

`tools/dev/run_tests -- --filter=tests/race/test_race_determinism` (exit code 1) and
`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts` (exit code 1) printed exactly the "Now"
values of the table of section 3.6, in a second process: step (3) of the procedure holds. Step (1): the six
other race suites passed in section 3.6. The values went into `PINNED` of both suites and into
`HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd` (the hash of `clean_01`: 60 `1ce34dc4c04bd447`
-> `0f51264bfd356718`, 120 `7dcd4ab95a033868` -> `2e31baba63749bca`). **Reason:** the state of every racer
holds its skill attempts (`RacerState.skills`, TD-048) and `SNAPSHOT_VERSION` is 3; the hashes of `clean_02`
and `clean_03`, equal before, now differ because their attempts differ. No movement rule, tunable of
`resources/movement`, shape, course row or script changed. No other suite pins a race hash (a search of
`tests/` for 16-digit hex literals finds only these three race files and the movement and core pins, which
this task does not touch).

### 4.5 `tools/dev/godot --headless -s res://tests/flow/script_flow.gd -- --out=res://development/autonomy/evidence/02-perfect-dodge-slide/script_flow.log`

Exit code 0. The regression anchor (plan section 3 item 4) and the FLOW that the 14 scripts earn. Each script
at each rate is played on the course with its opportunities and on a copy without them (`same` compares
both finishes exactly). Full log with every record of the validator: `script_flow.log` of this folder.

| Script | 60: finish tick, fraction | 120: finish tick, fraction | FLOW earned (60 / 120) | Records (60 / 120), all `outside_window` |
|---|---|---|---|---|
| clean_01 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 12 / 12 |
| clean_02 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 8 / 8 |
| clean_03 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 9 / 9 |
| clean_04 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 8 / 8 |
| clean_05 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 12 / 12 |
| clean_06 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 10 / 10 |
| clean_07 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 11 / 11 |
| clean_08 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 6 / 6 |
| clean_09 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 11 / 11 |
| clean_10 | 3794, 0.537312303970785 | 7589, 0.0652886996249287 | 0 / 0 | 11 / 11 |
| clean_18 | 2594, 0.6932809355639913 | 5189, 0.3778992511191939 | 0 / 0 | 7 / 7 |
| recovery_minor | 3801, 0.57138999135803 | 7603, 0.12940349855054378 | 0 / 0 | 10 / 10 |
| recovery_major | 3881, 0.805968455983178 | 7762, 0.5979330500495966 | 0 / 0 | 8 / 8 |
| recovery_fall | 3942, 0.537312303927584 | 7884, 0.06528869961810749 | 0 / 0 | 10 / 10 |

```
SCRIPT_FLOW_SUMMARY runs=28 same_finish=28 flow_earned_total=0
```

Every one of the 28 runs finishes with the same tick and fraction with and without the opportunities; the ten
clean scripts at 60 ticks per second finish at 3794 with the fraction 0.537312303970785, the values of gate G1
of Phase 01 (`development/autonomy/evidence/GATE-01/finish_runs_gate.jsonl`); `recovery_fall` at 3942 / 7884 as
recorded by task 01-race-simulation. The pilot of the recordings starts every lane change and slide earlier
than the perfect window, so the scripts earn **0 FLOW**: every record of the validator is `outside_window`.
These finishes are now also pinned in `FINISHES` of `tests/race/test_recorded_scripts.gd`.

### 4.6 `tools/dev/run_tests -- --filter=tests/race/` (after the re-pin)

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TESTS_LONG held_back=3 included=0
TESTS_DURATION run_msec=23938 since_engine_start_msec=24131
TESTS_INFO passed=69 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=8 tests=69 failed=0
```

### 4.7 `tools/dev/run_tests -- --filter=tests/app/test_scripted_race_runs`

Exit code 0 (the two `ERROR: probe error ...` lines are the expected probes of that suite, see `run_before.txt`).

```
TEST_SUITE res://tests/app/test_scripted_race_runs.gd tests=4 failed=0 skipped=0
TESTS_DURATION run_msec=4939 since_engine_start_msec=5131
TESTS_SUMMARY suites=1 tests=4 failed=0
```

### 4.8 `tools/dev/run_tests -- --filter=tests/flow/test_perfect_windows.gd` and with `--long`

New suite (helper `tests/flow/perfect_kit.gd`). Both exit code 0:

```
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=889
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=1 tests=2 failed=0
```

`tools/dev/run_tests -- --long --filter=tests/flow/test_perfect_windows.gd`:

```
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=3518
TESTS_LONG held_back=0 included=1
TESTS_SUMMARY suites=1 tests=3 failed=0
```

### 4.9 `tools/dev/run_tests -- --filter=tests/flow/test_perfect_rules.gd`

First run: exit code 1, 5 of 7 passed. The three causes were faults of the test, not of the validator: the
expected meter of the full-meter case was 0 instead of 100; a jump on the tick after the last safe slide meets the
sign in the same tick (reason `hit`, which is right), so the `not_cleared` case now jumps right after a slide on
the first tick of the window (the old case is kept, expecting `hit`); the early-slide case placed the racer
without first restoring the race without attempts (`place` returned 30, `ERR_INVALID_DATA`: an attempt starting
after the new tick). After the fixes, exit code 0:

```
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=974
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 4.10 Not run in session 4

`tests/flow/test_skill_opportunities.gd` (written, not run), `--filter=tests/architecture/`,
`--filter=tests/hygiene/`, `--filter=tests/data/`, the full default run and `run_msec` after. `WINDOWS.md` is not
written yet. The supervisor asked for a wrap-up at 75 % context.

## 5. Session 5 (2026-12-25, HEAD cbc269f)

### 5.1 `tools/dev/import` (start of the session, on the tree of session 4)

Exit code 0. Every step ended `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 5.2 `tools/dev/run_tests -- --filter=tests/flow/`

Exit code 0; the first run of `test_skill_opportunities.gd` passes.

```
TEST_SUITE res://tests/flow/test_flow_boost.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_caps_ledger.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_combo.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_crash.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_flow_state.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TESTS_LONG held_back=2 included=0
TESTS_DURATION run_msec=9500 since_engine_start_msec=9690
TESTS_INFO passed=48 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=9 tests=48 failed=0
```

### 5.3 `tools/dev/run_tests -- --filter=tests/architecture/` (before the edit of the document)

Exit code 1, the expected differences of the blocks of five changed classes (one test, 11 lines):

```
TEST_FAIL res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- RacerState (res://scripts/race/racer_state.gd): only in the script: var skills: SkillState = SkillState.new()
TEST_FAIL_MORE ... -- RaceSimulation (res://scripts/race/race_simulation.gd): only in the document: const SNAPSHOT_VERSION: int = 2
TEST_FAIL_MORE ... -- RaceSimulation (res://scripts/race/race_simulation.gd): only in the script: const SNAPSHOT_VERSION: int = 3
TEST_FAIL_MORE ... -- RaceEvents (res://scripts/race/race_events.gd): only in the document: const ORDER: ... OVERDRIVE_ENDED, FLOW_LOST]
TEST_FAIL_MORE ... -- RaceEvents (res://scripts/race/race_events.gd): only in the document: const FLOW_TYPES: ... OVERDRIVE_ENDED, FLOW_LOST]
TEST_FAIL_MORE ... -- RaceEvents (res://scripts/race/race_events.gd): only in the script: const PERFECT_ACTION: StringName = &"perfect_action"
TEST_FAIL_MORE ... -- RaceEvents (res://scripts/race/race_events.gd): only in the script: const ORDER: ... FLOW_LOST, PERFECT_ACTION]
TEST_FAIL_MORE ... -- RaceEvents (res://scripts/race/race_events.gd): only in the script: const FLOW_TYPES: ... FLOW_LOST, PERFECT_ACTION]
TEST_FAIL_MORE ... -- RaceCourse (res://scripts/race/race_course.gd): only in the script: @export var opportunity_set: SkillOpportunitySet = null
TEST_FAIL_MORE ... -- FlowChange (res://scripts/flow/flow_change.gd): only in the document: enum Kind {GRANTED, ... OVERDRIVE_ENDED, FLOW_LOST}
TEST_FAIL_MORE ... -- FlowChange (res://scripts/flow/flow_change.gd): only in the script: enum Kind {GRANTED, ... FLOW_LOST, PERFECT_ACTION}
TESTS_DURATION run_msec=5739 since_engine_start_msec=5933
TESTS_INFO passed=30 skipped=0 engine_warnings=0 filter=tests/architecture/
TESTS_SUMMARY suites=3 tests=31 failed=1
```

Then `docs/ARCHITECTURE.md` took the five blocks (sections 4.4, 4.6, 4.16, 4.22), the new section 4.23 with the
blocks of `SkillOpportunity`, `SkillOpportunitySet`, `SkillState` and `SkillActionValidator`, the step order
and the table of changed classes, and section 5 (state paragraph, row "FLOW and skills"). The four classes
were appended to `IMPLEMENTED` of `tests/architecture/test_interface_document.gd`. `_expect` of
`tests/flow/test_perfect_rules.gd` now also checks the `flow_granted` event of each grant in its tick.

### 5.4 `tools/dev/run_tests -- --filter=tests/architecture/` (after the edit)

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=5812 since_engine_start_msec=6000
TESTS_INFO passed=31 skipped=0 engine_warnings=0 filter=tests/architecture/
TESTS_SUMMARY suites=3 tests=31 failed=0
```

### 5.5 `tools/dev/run_tests -- --filter=tests/flow/test_perfect_rules.gd` (with the `flow_granted` check)

```
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=5292 since_engine_start_msec=5486
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 5.6 `tools/dev/run_tests -- --filter=tests/data/`

```
TEST_SUITE res://tests/data/test_camera_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_flow_defaults.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=4705 since_engine_start_msec=4897
TESTS_INFO passed=47 skipped=0 engine_warnings=0 filter=tests/data/
TESTS_SUMMARY suites=6 tests=47 failed=0
```

### 5.7 `tools/dev/run_tests -- --filter=tests/hygiene/`

First run: exit code 1, four lines of 101 columns (limit 100):

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/script_flow.gd:70 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... -- res://tests/flow/test_perfect_rules.gd:147 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... -- res://tests/flow/test_perfect_rules.gd:159 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... -- res://tests/flow/test_perfect_windows.gd:158 has 101 columns (limit 100, a tab counts as 4)
TESTS_SUMMARY suites=1 tests=7 failed=1
```

The four lines were wrapped (no other change). Second run, exit code 0:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=5685 since_engine_start_msec=5878
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene/
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 5.8 `tools/dev/godot --headless -s res://tests/flow/windows_tool.gd -- --out=res://development/autonomy/evidence/02-perfect-dodge-slide/WINDOWS.md`

New tool `tests/flow/windows_tool.gd` (acceptance criterion "No impossible window"; deliverable 5). For every
opportunity of the greybox course at 12, 15 and 18 m/s and at 60 and 120 ticks per second it computes the last
safe initiation with `SkillActionValidator.last_safe_offset` and with the formula `last_safe` of
`tests/flow/perfect_kit.gd`, the window of `seconds_to_ticks(0.20)` ticks up to it, and runs the action through
the movement integrator one tick before the window, on every tick of it and one tick after it. Exit code 0.
Full output (two tables of 123 rows, one row per opportunity and speed): `WINDOWS.md` of this folder.

```
WINDOWS_RATE rate=60 window=12 opportunities=41 rows=123 holds=123
WINDOWS_RATE rate=120 window=24 opportunities=41 rows=123 holds=123
WINDOWS_SUMMARY rows=246 holds=246
```

Every one of the 246 windows has 12 (60) or 24 (120) ticks, lies after its approach trigger, equals the
formula, and clears its hazard on every tick; the tick before the window clears (safe, `outside_window`) and the
tick after the last safe initiation hits. Example rows (60 ticks per second): the overhead sign 21 at 12 m/s,
last safe 58 ticks after the approach, window racing ticks 286 to 297; the scheduled blocker 202 at 18 m/s,
last safe 40, window 1321 to 1332 (22.0167 to 22.2000 s of race time).

That first run checked each dodge into its first target lane only. A dodge into the other free lane beside a
blocker is also an action inside the window, so `tests/flow/perfect_kit.gd` gained `lane_pairs` (every lane of the
hazard with every target lane next to it) and an optional target lane for `press_of` and `sweep`, and the tool
and `_check_course_windows` of `tests/flow/test_perfect_windows.gd` now check every pair. Second run of the same
command, exit code 0, `WINDOWS.md` rewritten (two tables of 156 rows):

```
WINDOWS_RATE rate=60 window=12 opportunities=41 lane_pairs=52 rows=156 holds=156
WINDOWS_RATE rate=120 window=24 opportunities=41 lane_pairs=52 rows=156 holds=156
WINDOWS_SUMMARY rows=312 holds=312
```

52 pairs: 22 slides, 8 dodges with one direction and 11 with two. Every one of the 312 windows holds.

### 5.9 `tools/dev/run_tests -- --long --filter=tests/flow/test_perfect_windows.gd` and without `--long`

Both exit code 0, after the extension to every direction:

```
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=4800
TESTS_LONG held_back=0 included=1
TESTS_SUMMARY suites=1 tests=3 failed=0
```

```
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=1128
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=1 tests=2 failed=0
```

### 5.10 `tools/dev/import`, then `tools/dev/run_tests` (first full run of session 5)

Import: exit code 0, every step `[ DONE ]`, no `SCRIPT ERROR:` and no `Parse Error:` line. Full default run, exit
code 0:

```
TESTS_SLOWEST rank=1 msec=8084 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5701 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4369 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3436 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2466 suite=res://tests/race/test_race_simulation.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58798 since_engine_start_msec=58990
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

Against `run_before.txt` (55389): the three new suites take 1973 ms (`test_perfect_rules.gd` 807,
`test_perfect_windows.gd` 1089, `test_skill_opportunities.gd` 77); the race suites take about 1.1 s more
(`test_recorded_scripts.gd` 7488 -> 8084, `test_race_determinism.gd` 3279 -> 3436, `test_race_simulation.gd`
2339 -> 2466, `test_race_progress.gd` 2033 -> 2237). To win some margin, two equivalent edits followed: the
protection of the racer before the tick is read from its two fields in `RaceSimulation.step` instead of through
`MotionState.is_protected()` (the same expression), and `_check_course_windows` of `test_perfect_windows.gd`
builds the proxies of the course once per rate instead of twice per pair of lanes.

### 5.11 `tools/dev/import` (after those edits)

Exit code 0; `update_scripts_classes` registered `RaceSimulation`; every step `[ DONE ]`; no `SCRIPT ERROR:` and
no `Parse Error:` line.

### 5.12 The long tests of the changed areas (`docs/TESTING_GUIDE.md` section 1)

`tools/dev/run_tests -- --long --filter=tests/flow/`, exit code 0:

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TESTS_LONG held_back=0 included=2
TESTS_DURATION run_msec=35072 since_engine_start_msec=35268
TESTS_INFO passed=50 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=9 tests=50 failed=0
```

`tools/dev/run_tests -- --long --filter=tests/race/`, exit code 0:

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TESTS_LONG held_back=0 included=3
TESTS_DURATION run_msec=31287 since_engine_start_msec=31474
TESTS_INFO passed=72 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=8 tests=72 failed=0
```

(The other suites of both runs passed as well; every `TEST_SUITE` line ends `failed=0`.) `tests/movement` was
not run with `--long`: no file of `scripts/movement` or `tests/movement` changed in this task, and the default run
holds the free-run and hazard-run pins (5.13).

### 5.13 `tools/dev/run_tests` — `run_msec` after (final tree)

Exit code 0. The only `ERROR:` lines are the two `probe error` lines of `tests/app/test_scripted_race_runs.gd` and
the `RacerVisual: the model scene ... no_such_racer.tscn does not exist` line of `tests/racers/test_racer_visual.gd`,
the expected engine errors of `run_before.txt`; no `SCRIPT ERROR:` and no `Parse Error:` line.

```
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=823
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=876
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_opportunities.gd msec=80
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=8132 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5753 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4462 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3493 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2463 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2359 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2301 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2239 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1893 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1680 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58690 since_engine_start_msec=58878
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

**`run_msec` before = 55389, after = 58690** (58798 in 5.10): under 60 s, with 1.3 s left. That thin margin is
KI-066 in `docs/KNOWN_ISSUES.md`. `test_free_run.gd` and `test_hazard_run.gd` pass with their pins unchanged
(no pin of `tests/movement` was edited). The inlining of 5.10 made no measurable difference
(`test_recorded_scripts.gd` 8084 -> 8132); the proxies built once saved about 0.2 s of `test_perfect_windows.gd`
(1089 -> 876).

## 6. Session 6 (2026-12-25, HEAD cbc269f)

Session 6 verified the tree of session 5 (`git status --short` at the start listed the modified and new files of
this task and the supervisor's own files under `development/autonomy/`, nothing else), reviewed the suites against
the acceptance criteria, and made two edits that change no code (6.3).

### 6.1 `tools/dev/import` (start of the session, on the tree of session 5)

Exit code 0. Every step ended `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 6.2 `tools/dev/run_tests` (on the tree of session 5)

Exit code 0. The only `ERROR:` lines are the two `probe error` lines of `tests/app/test_scripted_race_runs.gd` and
the `RacerVisual: the model scene ... no_such_racer.tscn does not exist` line of `tests/racers/test_racer_visual.gd`
(the expected engine errors of `run_before.txt`); no `SCRIPT ERROR:` and no `Parse Error:` line.

```
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=808
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=870
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_opportunities.gd msec=73
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=8100 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5709 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4384 suite=res://tests/movement/test_recovery.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58403 since_engine_start_msec=58596
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

### 6.3 Two edits that change no code

- `docs/FLOW_SYSTEM.md` section 14.7: one line of 138 characters was re-wrapped into the width of the document (the
  open item of the handover of session 5); the words are unchanged. `tests/flow/test_skill_opportunities.gd` reads
  this file, but only for the table of section 14.2, which did not change.
- `tests/flow/script_flow.gd` line 3: its comment named "docs/FLOW_SYSTEM.md section 14.8", a section that does not
  exist; it now names section 14.7 (tests and the regression anchor). A comment only. A search of `scripts/flow`,
  `scripts/race`, `tests/flow`, `tests/race` and `tests/data` for `14.<digit>` finds no other stale number (the
  remaining references name 14.2, 14.3 and 14.7, which match the headings of the document).

### 6.4 `tools/dev/import` (after the edits)

Exit code 0. Every step ended `[ DONE ]`. No `SCRIPT ERROR:` and no `Parse Error:` line.

### 6.5 `tools/dev/run_tests` — final tree

Exit code 0. The same three expected `ERROR:` lines as in 6.2 and nothing else; no `SCRIPT ERROR:` and no
`Parse Error:` line.

```
TEST_SUITE res://tests/flow/test_perfect_rules.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_rules.gd msec=811
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=2 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=886
TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skill_opportunities.gd msec=66
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=8349 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5780 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4391 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3360 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2618 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2438 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=7 msec=2301 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=8 msec=2228 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=9 msec=1984 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1633 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58850 since_engine_start_msec=59042
TESTS_INFO passed=766 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=96 tests=766 failed=0
```

**`run_msec` before = 55389 (2.2); after = 58850 on the final tree (6.5).** The four full runs of the final code
gave 58798 (5.10), 58690 (5.13), 58403 (6.2) and 58850 (6.5): each under 60 s, with 1.2 s to 1.6 s left. That thin
margin stays KI-066 of `docs/KNOWN_ISSUES.md` (the next Phase 02 task that adds tests saves time first). The
validator is called only in a tick with an action or an open attempt (`RaceSimulation.step`), so its cost in a tick
without either is one test of the movement bits and one search of the resolved flags; the rest of the growth of the
race suites is the bigger state that every copy, snapshot and hash carries.
