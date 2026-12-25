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
