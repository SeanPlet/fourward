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
