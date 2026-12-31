# 03-segment-templates-fix1-1: commands and outcomes

Repair of the review `REV-03-segment-templates` (cycle 1). Every command was run from the repository root.
Outputs are copied from the tool results; nothing here is estimated.

## 1. Session 1 (2026-12-31): defect 2, `assembler-ignores-registry-problems`

Changed before these runs: `scripts/track_generation/segment_registry.gd` (new `entry_problems()`; `problems()`
gives the same reasons in the same order as before), `scripts/track_generation/track_assembler.gd` (`assemble`
and `assemble_alone` list the registry findings with the prefix "registry: " and hand out no course),
`tests/track_generation/test_course_assembly.gd` (new test
`test_a_registry_with_a_problem_of_its_own_yields_no_course`), `docs/ARCHITECTURE.md` (the block of
`SegmentRegistry` in section 4.29 names `entry_problems`).

### 1.1 `tools/dev/run_tests -- --filter=track_generation` -> exit 0
```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=426
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=292
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=61
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=783
TESTS_DURATION run_msec=9281 since_engine_start_msec=9492
TESTS_INFO passed=36 skipped=0 engine_warnings=0 filter=track_generation
TESTS_SUMMARY suites=5 tests=36 failed=0
```
test_course_assembly.gd has 9 tests (8 before): the new one is the negative test of defect 2. It checks the
exact reasons "registry: duplicate id: the segment 'U05' stands twice in the registry" (course and one template
alone), "registry: entry 8 of the registry is empty" and "registry: unknown neighbour: the segment 'F02' allows
'X99', which the registry does not hold", and that a problem of a template is named once.

### 1.2 `tools/dev/run_tests -- --filter=architecture` -> exit 0
```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=9148 since_engine_start_msec=9348
TESTS_INFO passed=33 skipped=0 engine_warnings=0 filter=architecture
TESTS_SUMMARY suites=3 tests=33 failed=0
```

### 1.3 `tools/dev/run_tests -- --filter=hygiene` -> exit 0
```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=9691 since_engine_start_msec=9943
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 1.4 Not run in session 1
`tools/dev/import` and the whole `tools/dev/run_tests` were not run after these edits (no new script file, so no
new `.uid`). The last whole run known is the reviewer's on the tree before this repair: `suites=139 tests=1018
failed=0`, `run_msec=58961` (REVIEW.md section 2).

## 2. Open at the end of session 1
- Defect 1 (`branch-deck-intersects-main-lanes`): not started in code. The layout and the check are decided and
  written down in `development/autonomy/handovers/03-segment-templates-fix1-1.md`.
- Defect 3 (`unused-timing-probe-left-in-tests`): `tests/race/setup_cost.gd` and its `.uid` are still on disk; a
  worker has no delete command, so both are handed back in `delete_files`.
