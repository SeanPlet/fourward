# Commands of task 01-collision-recovery

Every command of the task with its real output. Nothing here is copied from memory or estimated.

## Session 1 (2026-12-23, repository HEAD `bbde801`)

**No command was run in this session.** The session read the specification, the plan and the existing code
with the file tools, wrote the design into the handover
(`development/autonomy/handovers/01-collision-recovery.md`), and edited two files:

- `scripts/movement/movement_config.gd`: five new tunables (`minor_recovery_seconds` 0.35,
  `major_recovery_seconds` 1.2, `fall_recovery_seconds` 1.5, `recovery_protection_seconds` 0.75,
  `minor_hit_speed_factor` 0.5) with their checks in `problems()`.
- `resources/movement/movement_config.tres`: the same five values.

Then the supervisor's context message ended the session. **Not verified in session 1:** that the edited
script compiles, and the state of the test run.

## Session 2 (2026-12-23, repository HEAD `bbde801`)

### 2.1 Start of the session: the state that session 1 left

`git status --short`:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M resources/movement/movement_config.tres
 M scripts/movement/movement_config.gd
?? development/autonomy/evidence/01-collision-recovery/
?? development/autonomy/handovers/01-collision-recovery.md
```

`tools/dev/import` (exit 0; the colour codes of the progress lines are left out):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

`tools/dev/run_tests` (**exit 1**, as the handover of session 1 expected: the three suites whose tables do
not know the five new tunables yet, and nothing else):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_FAIL res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var minor_recovery_seconds: float = 0.35
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var major_recovery_seconds: float = 1.2
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var fall_recovery_seconds: float = 1.5
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var recovery_protection_seconds: float = 0.75
TEST_FAIL_MORE res://tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script -- MovementConfig (res://scripts/movement/movement_config.gd): only in the script: @export var minor_hit_speed_factor: float = 0.5
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=1 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_FAIL res://tests/data/test_movement_defaults.gd::test_every_exported_value_has_a_row_in_its_group -- exported properties and rows that do not match: expected <[]> (PackedStringArray) but got <["the exported property minor_recovery_seconds has no row", "the exported property major_recovery_seconds has no row", "the exported property fall_recovery_seco...> (PackedStringArray)
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=1 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=12 failed=0 skipped=0
TEST_FAIL res://tests/movement/test_movement_config.gd::test_the_table_of_rejected_values_names_every_tunable -- tunables without a rejected value: expected <[]> (PackedStringArray) but got <["minor_recovery_seconds", "major_recovery_seconds", "fall_recovery_seconds", "recovery_protection_seconds", "minor_hit_speed_factor"]> (PackedStringArray)
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=6439 since_engine_start_msec=6626
TESTS_INFO passed=332 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=37 tests=335 failed=3
```

The free-run pins of `tests/movement/test_free_run.gd` pass at this point (the edit of session 1 changed no
rule of the movement): 60 final `561dfafe82fa13c7` trace `30befea423589cf7`; 120 final `10d5c091e793cfee`
trace `08678627d3b3a8c5`.

### 2.2 After the scripts of the collision were written

`tools/dev/godot_docs` (exit 0) was run once to look up `PackedFloat64Array.bsearch(value: float,
before: bool = true) -> int` in `.godot/engine_docs/doc/classes/PackedFloat64Array.xml`.

`tools/dev/import` (exit 0) registered the new global classes; its lines for them:

```
[   0% ] update_scripts_classes | Started Registering global classes... (9 steps)
[   0% ] update_scripts_classes | CollisionProxy
[  10% ] update_scripts_classes | HazardField
[  20% ] update_scripts_classes | MotionState
[  30% ] update_scripts_classes | MovementIntegrator
[  40% ] update_scripts_classes | MovementParams
[  50% ] update_scripts_classes | ProxySchedule
[  60% ] update_scripts_classes | RecoveryAnchor
[  70% ] update_scripts_classes | StepReport
[ DONE ] update_scripts_classes
```

`tools/dev/run_tests` (**exit 1**; the tool display cut the middle of the output, the lines below are
verbatim). Every script loads (`tests/hygiene/test_scripts.gd` 7 of 7), and the suites of the free movement
(`test_jump`, `test_lane_change`, `test_slide`, `test_speed`, `test_press_semantics`, `test_ground_profile`)
pass unchanged. The failures are the tables and documents that had not followed yet, and the free-run pins,
which changed because the state has 41 more bytes:

```
TEST_FAIL res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <561dfafe82fa13c7> (String) but got <477bd7901aae55e3> (String)
TEST_FAIL_MORE res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned trace hash, at 60 ticks per second: expected <30befea423589cf7> (String) but got <530a9920231b10be> (String)
TEST_FAIL res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <10d5c091e793cfee> (String) but got <1d1b7fcefaba5b31> (String)
TEST_FAIL_MORE res://tests/movement/test_free_run.gd::test_a_scripted_minute_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned trace hash, at 120 ticks per second: expected <08678627d3b3a8c5> (String) but got <415ae01b6d9b0f4d> (String)
TESTS_DURATION run_msec=7197 since_engine_start_msec=7383
TESTS_INFO passed=328 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=37 tests=335 failed=7
```

**Re-pinning of the free run** (docs/TESTING_GUIDE.md section 9.3): the byte layout of `MotionState` changed
on purpose (six fields appended, 122 to 163 bytes).

| Rate | Old final | Old trace | New final | New trace |
|---|---|---|---|---|
| 60 | `561dfafe82fa13c7` | `30befea423589cf7` | `477bd7901aae55e3` | `530a9920231b10be` |
| 120 | `10d5c091e793cfee` | `08678627d3b3a8c5` | `1d1b7fcefaba5b31` | `415ae01b6d9b0f4d` |

The suite now also hashes the first 122 bytes of every state (`PINNED_FREE_MOVEMENT`) and compares them
with the **old** values. That check passes in the runs below, so the free movement itself is unchanged.

### 2.3 After the repaired suites, the data files and the first two new suites

`tools/dev/import` exit 0. `tools/dev/run_tests` **exit 1** (verbatim lines; the middle of the output was
cut by the tool display):

```
TEST_FAIL res://tests/data/test_movement_defaults.gd::test_every_cited_fragment_stands_in_its_source -- citations that were not found: expected <[]> (PackedStringArray) but got <["minor_hit_speed_factor: \'| `minor_hit_speed_factor` | 0.5 |\' does not stand in res://docs/TECHNICAL_PLAN.md"]> (PackedStringArray)
TEST_FAIL res://tests/movement/test_collision_proxy.gd::test_placed_gives_a_moved_copy_with_another_id -- the tags of the shape after the copy gained one: expected <2> (int) but got <3> (int)
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_FAIL res://tests/movement/test_hazard_field.gd::test_the_box_of_a_scheduled_proxy_follows_its_schedule -- the box at the far end of its way, at 60 ticks per second: expected <[16.0, 17.0, 1.2, 3.2, 0.5, 3.5]> (PackedFloat64Array) but got <[16.0, 17.0, 1.2, 3.2, 0.5, 3.5]> (PackedFloat64Array)
TEST_FAIL res://tests/movement/test_hazard_field.gd::test_the_moment_at_which_a_racer_meets_a_box_from_the_side_and_from_above -- a move across the route that ends against the box: expected <-1.0> (float) but got <1.0> (float)
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=2 skipped=0
TESTS_DURATION run_msec=10673 since_engine_start_msec=10854
TESTS_INFO passed=362 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=39 tests=367 failed=5
```

What they were: `CollisionProxy.placed()` shared its `tags` array with the shape (a defect of the code,
fixed: the copy gets its own list); the two failures of `test_hazard_field.gd` were cases of the suite with
decimals that a float does not hold exactly (-1.0 + 2.2 is not 1.2; 0.3 + 0.9 is a little more than 1.2, so
the volumes did overlap), rewritten with sums of powers of two.

### 2.4 Last run of session 2

`tools/dev/run_tests` **exit 1** with three failing tests (verbatim lines; the middle of the output was cut
by the tool display; the failures of `test_interface_document.gd` are the declarations of the changed and
new classes that docs/ARCHITECTURE.md does not show yet):

```
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=1 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_FAIL res://tests/data/test_movement_defaults.gd::test_every_cited_fragment_stands_in_its_source -- citations that were not found: expected <[]> (PackedStringArray) but got <["minor_hit_speed_factor: \'| `minor_hit_speed_factor` | 0.5 |\' does not stand in res://docs/TECHNICAL_PLAN.md"]> (PackedStringArray)
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=1 skipped=0
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_lane_change_hits.gd:86 has 103 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_lane_change_hits.gd:266 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_lane_change_hits.gd:269 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <3> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=11321 since_engine_start_msec=11501
TESTS_INFO passed=375 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=41 tests=378 failed=3
```

After this run the three long lines of `tests/movement/test_lane_change_hits.gd` were wrapped. **That edit
was not run.** The task is not complete: the state and the next action are in the handover
(`development/autonomy/handovers/01-collision-recovery.md`, block "STATE AT THE END OF SESSION 2").

## Session 3 (2026-12-23, repository HEAD `bbde801`)

Every command was run from the repository root. The session ended at the supervisor's 75 % context message
with status partial: the task is **not complete** (open work at the end of this section).

### 3.1 Start of the session

`tools/dev/import` **exit 0** (the three progress blocks `first_scan_filesystem`, `update_scripts_classes`,
`loading_editor_layout`, each ending in `[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:` line).

`tools/dev/run_tests` **exit 1**, with exactly the two failing tests that session 2 left (the wrapped lines of
`test_lane_change_hits.gd` now pass the hygiene suite). Last lines, verbatim:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=11223 since_engine_start_msec=11404
TESTS_INFO passed=376 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=41 tests=378 failed=2
```

### 3.2 `tests/movement/test_no_tunnelling.gd` (new)

`tools/dev/run_tests -- --filter=test_no_tunnelling`, run three times while the cases were shaped. In these
runs the suite ended with a temporary line `fail("TALLY %s" % note)` so that the counts were printed; the
line was removed afterwards. Counts of the third run, which has the generator that is committed (10,000
cases per rate, window 0.05 s), verbatim:

```
TEST_FAIL res://tests/movement/test_no_tunnelling.gd::test_random_cases_hit_exactly_when_the_paths_intersect_at_60_ticks_per_second -- TALLY at 60 ticks per second: { "hits": 3055, "misses": 6945, "missed": 0, "false_hits": 0, "wrong_moment": 0, "wrong_report": 0, "diverged": 0, "swept_only": 165, "at_start": 1002, "lane_changes": 5993, "jumps": 4041, "slides": 2073, "lane_change_hits": 1764, "jump_hits": 1255, "slide_hits": 592, "at_cap": 3287, "thin": 3297, "fastest": 2444, "all_limits": 1013, "all_limit_hits": 389, "scheduled": 7761, "major_hits": 631, "later_tick_hits": 1398, "asked": 9826 }
TEST_FAIL_MORE res://tests/movement/test_no_tunnelling.gd::test_random_cases_hit_exactly_when_the_paths_intersect_at_120_ticks_per_second -- TALLY at 120 ticks per second: { "hits": 3225, "misses": 6775, "missed": 0, "false_hits": 0, "wrong_moment": 0, "wrong_report": 0, "diverged": 0, "swept_only": 26, "at_start": 1065, "lane_changes": 5996, "jumps": 4007, "slides": 2070, "lane_change_hits": 1912, "jump_hits": 1304, "slide_hits": 591, "at_cap": 3289, "thin": 3240, "fastest": 2407, "all_limits": 1012, "all_limit_hits": 408, "scheduled": 7730, "major_hits": 642, "later_tick_hits": 1855, "asked": 14695 }
TESTS_DURATION run_msec=7277 since_engine_start_msec=7459
```

`missed` is the number of cases whose paths intersect by the reference and that reported no hit;
`false_hits` the number that reported a hit without an intersection; `swept_only` the hits in which the
volumes overlap at neither end of the tick. In the same run the 120 ticks per second test also failed its
first threshold for `swept_only` (100). That threshold was then set per rate (100 where racer and plate
close more per tick than both are long, 10 elsewhere), because at 120 ticks per second no plate of 0.05 m
can pass a racer of 0.6 m inside one tick at 48 m/s. The first two runs (window 0.1 s, other shares of the
cases) also had `missed` 0 and `false_hits` 0 at both rates; their hit shares were 17.5 % and 32 %.

### 3.3 `tests/movement/test_slide_volume.gd` (new)

`tools/dev/run_tests -- --filter=tests/movement/test_slide_volume` **exit 0**:

```
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=1633 since_engine_start_msec=1816
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=tests/movement/test_slide_volume
TESTS_SUMMARY suites=1 tests=5 failed=0
```

### 3.4 `tests/movement/test_recovery.gd` (new), and a defect that it found

First run, `tools/dev/run_tests -- --filter=tests/movement/test_recovery`, **exit 1**:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once -- minor trains at 60 ticks per second that covered the racer when its protection would have ended: 0
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once -- minor trains at 120 ticks per second that covered the racer when its protection would have ended: 0
TEST_FAIL res://tests/movement/test_recovery.gd::test_a_jump_across_a_gap_clears_it_and_one_that_lands_in_it_falls -- falls after a jump one tick earlier, at 60 ticks per second: expected <1> (int) but got <0> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_jump_across_a_gap_clears_it_and_one_that_lands_in_it_falls -- landings of the short jump, at 60 ticks per second: expected <[]> (PackedInt32Array) but got <[85]> (PackedInt32Array)
TEST_SUITE res://tests/movement/test_recovery.gd tests=13 failed=2 skipped=0
TESTS_DURATION run_msec=4276 since_engine_start_msec=4463
```

- The jump failure was a **defect of `scripts/movement/movement_integrator.gd`**: a fall was declared only
  for `height < 0.0`. The last sample of a jump is 0.0 or a rounding error beside it, so a jump that came
  down inside a gap, less than one tick of travel before its far edge, fell at 120 ticks per second and
  "landed" one tick later beyond the gap at 60. Fix: the fall condition is
  `state.height <= LANDING_TOLERANCE`, the tolerance of a landing. The test now expects the fall exactly in
  the tick in which the jump comes down.
- The train failure was a wish of the test and no rule: the check "some train is over the racer when its
  protection would end" is kept for the major trains only.

Then `tools/dev/run_tests` (whole default run) **exit 1**, three failing tests: the two expected ones
(interface document, TD-031 citation) and five lines of `test_recovery.gd` with 101 columns. Verbatim:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/movement/test_recovery.gd:126 has 101 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=20177 since_engine_start_msec=20360
TESTS_INFO passed=398 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=44 tests=401 failed=3
```

The pins of `tests/movement/test_free_run.gd` did not change with the fix (free movement has no falls).
The five lines were wrapped, and the two suites were run again:

`tools/dev/run_tests -- --filter=tests/hygiene` **exit 0**:

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=1937 since_engine_start_msec=2135
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

`tools/dev/run_tests -- --filter=tests/movement/test_recovery` **exit 0**:

```
TEST_SUITE res://tests/movement/test_recovery.gd tests=13 failed=0 skipped=0
TESTS_DURATION run_msec=4259 since_engine_start_msec=4443
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=13 failed=0
```

### 3.5 State at the end of session 3

Last command of the session: `tools/dev/import` **exit 0** after the fix of the integrator and with the
three new suites on disk (the blocks `first_scan_filesystem`, `update_scripts_classes` with
`MovementIntegrator`, and `loading_editor_layout`, each ending in `[ DONE ]`; no `SCRIPT ERROR:` and no
`Parse Error:` line). No test was run after it.

**Not verified:** the whole default run was not repeated after the five lines were wrapped; the two
filtered runs above are the last evidence. The default run is expected to fail in exactly two tests
(`test_interface_document.gd`, `test_movement_defaults.gd`) until the documents are written.

**Open** (the task is not complete): the pinned run with every hit type and the byte round trips inside
each recovery (`test_hazard_run.gd`), `tests/data/test_obstacle_data.gd`, the two lists of
`tests/architecture`, and every document (ARCHITECTURE sections 4 and 5, TD-031, TD-032, the task log row,
TESTING_GUIDE section 9). Details: the handover, block "SESSION 3 PROGRESS".

## Session 4 (2026-12-23, repository HEAD `bbde801`)

Every command was run from the repository root. The session ended at the supervisor's 78 % context message
with status partial. **The task is not complete, and no test was run after the documents of section 4.5 were
written.**

### 4.1 Start of the session

`tools/dev/import` **exit 0** (the blocks `first_scan_filesystem` and `loading_editor_layout`, each ending in
`[ DONE ]`; no `SCRIPT ERROR:` and no `Parse Error:` line).

`tools/dev/run_tests` **exit 1**, with exactly the two failing tests that session 3 expected
(`tests/architecture/test_interface_document.gd::test_every_block_of_an_existing_class_equals_its_script` and
`tests/data/test_movement_defaults.gd::test_every_cited_fragment_stands_in_its_source`). Last lines, verbatim:

```
TESTS_DURATION run_msec=19769 since_engine_start_msec=20059
TESTS_INFO passed=399 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=44 tests=401 failed=2
```

### 4.2 `tests/movement/test_hazard_run.gd` (new): three courses, then the pins

`tools/dev/run_tests -- --filter=tests/movement/test_hazard_run`, run four times. In the first three runs the
pins were the text `unpinned` and the suite ended with a temporary line `fail("TALLY ...")` that printed the
counts; that line was removed before the fourth run. The keys of `counts` are the event bits (128 minor hit,
256 major hit, 512 fall, 1024 recovery ended, 2048 protection ended).

| Run | Course | Printed at 60 ticks per second (final, trace) | Printed at 120 (final, trace) | Why it was not kept |
|---|---|---|---|---|
| 1 | 54 slots of 16 m, 12 kinds | `0019a67563479366`, `09547bf3e8991163` | `6d29b9250bbe4779`, `670bbb2b8dcf435c` | One fall only at both rates (9 minor, 4 major, 1 fall) |
| 2 | 56 slots of 18 m, 14 kinds | `31bee107d8d5c87a`, `0f98714253da9c01` | `112332197fbaee3e`, `66086fc870990487` | 2 major hits; no hit of a scheduled proxy at 60 and none of an overhead proxy at 120 |
| 3 | 64 slots of 18 m, 16 kinds (the committed course) | `1883f842cd6b2891`, `563e577739c89d0b` | `0c0e0251c7a581f8`, `745abe7469193600` | Kept: these are the pins |

Run 2 also failed the check "last state after one proxy was moved" at both rates: the run on the changed
course ended in the same state as the plain run, although its trace differed. That is no defect: a fall puts
the racer at an anchor at rest, so two runs that differ for a while can meet again. The check was removed;
the comparison of the traces stays.

Run 3, verbatim:

```
TEST_FAIL res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <unpinned> (String) but got <1883f842cd6b2891> (String)
TEST_FAIL_MORE res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned trace hash, at 60 ticks per second: expected <unpinned> (String) but got <563e577739c89d0b> (String)
TEST_FAIL_MORE res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_60_ticks_per_second -- TALLY at 60 ticks per second: counts { 1: 24, 2: 22, 4: 2, 8: 21, 16: 21, 32: 60, 64: 58, 128: 8, 256: 4, 512: 2, 1024: 14, 2048: 13 } harms { "low": 2, "overhead": 3, "blocks": 4, "scheduled": 3, "gap": 2 } protected 1274 of 2700 metres 492.393053620489 snapshots ["minor", "protection", "fall", "major"]
TEST_FAIL res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <unpinned> (String) but got <0c0e0251c7a581f8> (String)
TEST_FAIL_MORE res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned trace hash, at 120 ticks per second: expected <unpinned> (String) but got <745abe7469193600> (String)
TEST_FAIL_MORE res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_120_ticks_per_second -- TALLY at 120 ticks per second: counts { 1: 26, 2: 24, 4: 2, 8: 19, 16: 19, 32: 62, 64: 59, 128: 8, 256: 4, 512: 2, 1024: 14, 2048: 13 } harms { "low": 2, "overhead": 3, "blocks": 4, "scheduled": 3, "gap": 2 } protected 2548 of 5400 metres 493.745047271693 snapshots ["minor", "protection", "fall", "major"]
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=2 skipped=0
TESTS_DURATION run_msec=6093 since_engine_start_msec=6305
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=tests/movement/test_hazard_run
TESTS_SUMMARY suites=1 tests=7 failed=2
```

Run 4, with the four values in `PINNED` and without the temporary line, **exit 0**. The pins were set from
one process and confirmed by this second one:

```
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=6096 since_engine_start_msec=6278
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=tests/movement/test_hazard_run
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 4.3 `tests/data/test_obstacle_data.gd` (new)

`tools/dev/import` **exit 0**, then `tools/dev/run_tests -- --filter=tests/data/test_obstacle_data`
**exit 1**: six of eight tests passed; the two that failed look for the rows of TD-031 in
`docs/TECHNICAL_PLAN.md`, which did not exist yet at that moment (five rows of the shapes, six of the
schedule). Last lines, verbatim:

```
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=2 skipped=0
TESTS_DURATION run_msec=1614 since_engine_start_msec=1795
TESTS_INFO passed=6 skipped=0 engine_warnings=0 filter=tests/data/test_obstacle_data
TESTS_SUMMARY suites=1 tests=8 failed=2
```

**Not run again after TD-031 was written.**

### 4.4 The values of the hand-computed cases (for TD-032)

`tools/dev/run_tests -- --filter=tests/movement/test_sweep_cases` with a temporary line
`fail("CASE ...")` at the end of `check_case`; **exit 1** only because of that line (every other check of
the 16 cases passed: `tests=5 failed=4`, the four tests that call `check_case`). The line was removed
afterwards; **the suite was not run again after the removal.** Text of the 16 lines, verbatim after the
word `CASE`:

```
low barricade at 12.0 m/s and 60 ticks per second: face 12.4 arrival 60.5 lead 4.05925925925926 last_safe 56 hit_tick 60 got_tick 60 share 0.50000000000006
low barricade at 18.0 m/s and 60 ticks per second: face 18.45 arrival 60.5 lead 4.05925925925926 last_safe 56 hit_tick 60 got_tick 60 share 0.49999999999992
low barricade at 12.0 m/s and 120 ticks per second: face 12.35 arrival 120.5 lead 8.11636363636364 last_safe 112 hit_tick 120 got_tick 120 share 0.50000000000028
low barricade at 18.0 m/s and 120 ticks per second: face 18.375 arrival 120.5 lead 8.11636363636364 last_safe 112 hit_tick 120 got_tick 120 share 0.49999999999995
overhead sign at 12.0 m/s and 60 ticks per second: face 12.4 arrival 60.5 lead 0.0 last_safe 60 hit_tick 60 got_tick 60 share 0.50000000000006
overhead sign at 18.0 m/s and 60 ticks per second: face 18.45 arrival 60.5 lead 0.0 last_safe 60 hit_tick 60 got_tick 60 share 0.49999999999992
overhead sign at 12.0 m/s and 120 ticks per second: face 12.35 arrival 120.5 lead 0.0 last_safe 120 hit_tick 120 got_tick 120 share 0.50000000000028
overhead sign at 18.0 m/s and 120 ticks per second: face 18.375 arrival 120.5 lead 0.0 last_safe 120 hit_tick 120 got_tick 120 share 0.49999999999995
full blocker at 12.0 m/s and 60 ticks per second: face 12.4 arrival 60.5 lead 5.90909090909091 last_safe 54 hit_tick 60 got_tick 60 share 0.50000000000006
full blocker at 18.0 m/s and 60 ticks per second: face 18.45 arrival 60.5 lead 5.90909090909091 last_safe 54 hit_tick 60 got_tick 60 share 0.49999999999992
full blocker at 12.0 m/s and 120 ticks per second: face 12.35 arrival 120.5 lead 11.2272727272727 last_safe 109 hit_tick 120 got_tick 120 share 0.50000000000028
full blocker at 18.0 m/s and 120 ticks per second: face 18.375 arrival 120.5 lead 11.2272727272727 last_safe 109 hit_tick 120 got_tick 120 share 0.49999999999995
scheduled blocker at 12.0 m/s and 60 ticks per second: face 18.5 arrival 60.5 lead 5.90909090909091 last_safe 54 hit_tick 60 got_tick 60 share 0.50000000000003
scheduled blocker at 18.0 m/s and 60 ticks per second: face 24.55 arrival 60.5 lead 5.90909090909091 last_safe 54 hit_tick 60 got_tick 60 share 0.49999999999996
scheduled blocker at 12.0 m/s and 120 ticks per second: face 18.4 arrival 120.5 lead 11.2272727272727 last_safe 109 hit_tick 120 got_tick 120 share 0.50000000000014
scheduled blocker at 18.0 m/s and 120 ticks per second: face 24.425 arrival 120.5 lead 11.2272727272727 last_safe 109 hit_tick 120 got_tick 120 share 0.49999999999998
```

`hit_tick` is the tick that the formula gives, `got_tick` the tick in which the run with the action one tick
late was hit, `share` the reported share of that tick.

### 4.5 State at the end of session 4

Written after the last test run and therefore **not verified by any run**: the two lists of
`tests/architecture` (`IMPLEMENTED` with the five new classes; `KNOWN_SIMULATION_SCRIPTS` with the five new
scripts and the count 19), the comment of `scripts/movement/ground_profile.gd`, and the documents
(`docs/ARCHITECTURE.md` sections 3.3, 4, 4.4, 4.10, 4.12, 4.14, 4.15 and 5; `docs/TECHNICAL_PLAN.md` TD-031
and TD-032; `docs/KNOWN_ISSUES.md` KI-042; the counts paragraph of the Phase 01 task log in
`docs/DEVELOPMENT_STATUS.md`).

**Open** (the task is not complete): the row of the task in the Phase 01 task log of
`docs/DEVELOPMENT_STATUS.md` (its counts paragraph already names it and says 46 suites and 416 tests, which
is a sum of the suite counts above and not the output of a run), `docs/TESTING_GUIDE.md` section 9, and the
final `tools/dev/import` and `tools/dev/run_tests` with both outputs in this file. Details: the handover,
block "STATE AT THE END OF SESSION 4".

## Session 5 (2026-12-23, repository HEAD `bbde801`)

Every command was run from the repository root.

### 5.1 Start of the session: the first whole run after the documents of session 4

`tools/dev/import` **exit 0**. Output, verbatim (colour codes of the terminal removed):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] update_scripts_classes | Started Registering global classes... (2 steps)
[   0% ] update_scripts_classes | GroundProfile
[  33% ] update_scripts_classes | 
[ DONE ] update_scripts_classes

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

`tools/dev/run_tests` **exit 0**: the first whole run in which every suite of the task and every document
suite passes (the lists of `tests/architecture`, the blocks of ARCHITECTURE 4.12 and 4.14, and the rows of
TD-031 that `tests/data` cites were written at the end of session 4 and had not been run). Output, verbatim:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=25042 since_engine_start_msec=25221
TESTS_INFO passed=416 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=416 failed=0
```

This run also closes three notes of section 4: `tests/data/test_obstacle_data.gd` passes with its eight tests
now that TD-031 holds the cited rows (4.3), `tests/movement/test_sweep_cases.gd` passes after the temporary
line was removed (4.4), and the lists and documents of 4.5 are verified by `tests/architecture`,
`tests/data`, `tests/hygiene` and `tests/project`.

### 5.2 A finding of the review of this session: the safe placement after a head-on crash

**Finding.** The code and the suites were read against the acceptance criteria and the pack before the
last documents were written. One rule did not do what its name says. After a major hit the racer waits at
the place of the contact; when the wait ends, `_free_lane` picks the nearest lane in which a standing racer
overlaps no proxy. A racer that crashed head-on rests with its front on the face of the blocker, and volumes
that only touch do not overlap, so its own lane counted as free: it stood up in front of the blocker that it
had crashed into and ran through it under the protection. The place of the contact also carries a rounding
error of about 10⁻¹⁵ m, which could in principle have tipped a case the other way; the run below shows
that it did not in any of the cases tried.

**Test first.** `tests/movement/test_recovery.gd` got the test
`test_a_racer_that_crashed_head_on_stands_up_beside_the_blocker`: 180 cases per tick rate (the middle lane
with no other blocker, with one in the lane on its left, with one on each side, and with one in every
other lane; the two outer lanes; base speed and speed cap; three times of approach; five shares of a tick).
`tools/dev/run_tests -- --filter=tests/movement/test_recovery` on the code as session 4 left it, **exit 1**,
verbatim:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_a_racer_that_crashed_head_on_stands_up_beside_the_blocker -- cases in which the racer did not stand up in the centre of the nearest free lane, of 180; 150 of them in front of the blocker; the first: lane 2 and not 1 in the case { "lane": 2, "taken": [], "speed": 12.0, "arrival": 18.2 }; at 60 ticks per second: expected <0> (int) but got <150> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_racer_that_crashed_head_on_stands_up_beside_the_blocker -- cases in which the racer did not stand up in the centre of the nearest free lane, of 180; 150 of them in front of the blocker; the first: lane 2 and not 1 in the case { "lane": 2, "taken": [], "speed": 12.0, "arrival": 36.2 }; at 120 ticks per second: expected <0> (int) but got <150> (int)
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=1 skipped=0
TESTS_DURATION run_msec=6171 since_engine_start_msec=6353
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=1
```

So in every one of the 150 cases per rate that have a free lane, the racer stood up in front of the blocker
(the other 30 are the cases in which every lane is taken and it must keep its own).

**Fix.** `scripts/movement/movement_integrator.gd`: the public constant `PLACEMENT_TOLERANCE` (10⁻⁹ m, a
numerical tolerance like `LANDING_TOLERANCE`), added to the half length of the racer volume in `_free_lane`
and nowhere else. A lane whose proxy the racer overlaps **or touches along the route** is not free, so the
racer stands up beside a blocker that still stands there (TD-031 item 4; ARCHITECTURE 4.14 "Safe
placement"). The sweep, the protection and the spent proxy are unchanged.

`tools/dev/run_tests -- --filter=tests/movement` after the fix, **exit 1**: the new test passes, the pins of
`test_hazard_run.gd` and of `test_free_run.gd` are unchanged (no crash of the pinned run is a head-on crash
into a resting blocker with a free lane beside it), and one older test fails because its course assumed the
old behaviour. Verbatim:

```
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_FAIL res://tests/movement/test_recovery.gd::test_two_racers_at_one_place_do_not_change_each_other -- hits and falls of the two: 1 and 2, at 60 ticks per second
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_two_racers_at_one_place_do_not_change_each_other -- hits and falls of the two: 1 and 2, at 120 ticks per second
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=1 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=24278 since_engine_start_msec=24463
TESTS_INFO passed=162 skipped=0 engine_warnings=0 filter=tests/movement
TESTS_SUMMARY suites=18 tests=163 failed=1
```

The course of that test (`pair_course`) had its gap and its blocker on a schedule in the lane of the crash;
the two racers now stand up one lane to the left after the crash and passed both. The gap, the blocker on a
schedule and the anchor were moved to that lane (a change of the test's course, not of a rule: the test
compares two racers at one place with their runs alone and needs several hits and falls for that).
`tools/dev/run_tests -- --filter=tests/movement/test_recovery`, **exit 0**, verbatim:

```
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TESTS_DURATION run_msec=6217 since_engine_start_msec=6399
TESTS_INFO passed=14 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=0
```

### 5.3 The suites bite (`docs/TESTING_GUIDE.md` section 9.2, rule 6)

Two rules were changed by one step each, the suites were run, and the code was put back. Each change was
marked with the word `MUTATION` in a comment; after each revert a search for that word under `scripts/`,
`resources/` and `tests/` found nothing. (Section 5.2 is a third such run: the new test of the safe
placement failed on the code before the fix. Section 3.4 is a fourth: the recovery suite found the fall
that hung on rounding.)

**M1: only the end of a tick is tested.** At the start of `HazardField.sweep_entry` the start position of
the racer was set to its end position and the start position of the proxy to its end position, so the test
became one of resting volumes at the end of the tick. `tools/dev/run_tests -- --filter=tests/movement`
**exit 1**, with failing tests in `test_hazard_field.gd` (4 of its 12 tests), `test_hazard_run.gd` (both
pinned runs), `test_lane_change_hits.gd`, `test_no_tunnelling.gd` and `test_sweep_cases.gd`. The tool cut
that output after 20,000 characters, so its last lines are not recorded; lines of it, verbatim:

```
TEST_FAIL res://tests/movement/test_hazard_field.gd::test_the_moment_at_which_a_racer_runs_into_a_resting_box -- head-on: expected <0.5> (float) but got <0.0> (float)
TEST_FAIL_MORE res://tests/movement/test_hazard_field.gd::test_the_moment_at_which_a_racer_runs_into_a_resting_box -- the racer passes the whole box in one tick: expected 0.29166666666667 within 0.000000000001 but got -1.0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=4 skipped=0
TEST_FAIL res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_60_ticks_per_second -- pinned final hash, at 60 ticks per second: expected <1883f842cd6b2891> (String) but got <260c38963adc001e> (String)
TEST_FAIL res://tests/movement/test_hazard_run.gd::test_a_scripted_run_gives_the_pinned_hashes_at_120_ticks_per_second -- pinned final hash, at 120 ticks per second: expected <0c0e0251c7a581f8> (String) but got <323e7a662abe06b1> (String)
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=2 skipped=0
TEST_FAIL res://tests/movement/test_sweep_cases.gd::test_a_low_barricade_is_cleared_by_a_jump_that_starts_in_time -- share of the tick after which the volumes met, low barricade at 12.0 m/s and 60 ticks per second: expected 0.50000000000001 within 0.000001 but got 0.0
TEST_FAIL_MORE res://tests/movement/test_sweep_cases.gd::test_a_low_barricade_is_cleared_by_a_jump_that_starts_in_time -- position of the racer at the contact, low barricade at 12.0 m/s and 60 ticks per second: expected 12.1 within 0.000001 but got 12.0
TEST_FAIL res://tests/movement/test_sweep_cases.gd::test_a_full_blocker_is_cleared_by_a_lane_change_that_starts_in_time -- tick of the hit with the action in tick 55, full blocker at 12.0 m/s and 60 ticks per second: expected <60> (int) but got <-1> (int)
```

`tools/dev/run_tests -- --filter=tests/movement/test_no_tunnelling` with M1, **exit 1**. The tallies that the
failing checks printed (each check repeats the whole tally; one copy per rate is quoted) and the last lines,
verbatim:

```
TEST_FAIL res://tests/movement/test_no_tunnelling.gd::test_random_cases_hit_exactly_when_the_paths_intersect_at_60_ticks_per_second -- cases whose paths intersect and that report no hit, at 60 ticks per second: { "hits": 2695, "misses": 6945, "missed": 360, "false_hits": 0, "wrong_moment": 1860, "wrong_report": 0, "diverged": 0, "swept_only": 0, "at_start": 815, "lane_changes": 5993, "jumps": 4041, "slides": 2073, "lane_change_hits": 1531, "jump_hits": 1109, "slide_hits": 524, "at_cap": 3287, "thin": 3297, "fastest": 2444, "all_limits": 1013, "all_limit_hits": 257, "scheduled": 7761, "major_hits": 554, "later_tick_hits": 1278, "asked": 9826 }: expected <0> (int) but got <360> (int)
TEST_FAIL res://tests/movement/test_no_tunnelling.gd::test_random_cases_hit_exactly_when_the_paths_intersect_at_120_ticks_per_second -- cases whose paths intersect and that report no hit, at 120 ticks per second: { "hits": 3094, "misses": 6775, "missed": 131, "false_hits": 0, "wrong_moment": 2080, "wrong_report": 0, "diverged": 0, "swept_only": 0, "at_start": 960, "lane_changes": 5996, "jumps": 4007, "slides": 2070, "lane_change_hits": 1823, "jump_hits": 1249, "slide_hits": 564, "at_cap": 3289, "thin": 3240, "fastest": 2407, "all_limits": 1012, "all_limit_hits": 361, "scheduled": 7730, "major_hits": 623, "later_tick_hits": 1830, "asked": 14695 }: expected <0> (int) but got <131> (int)
TEST_FAIL res://tests/movement/test_no_tunnelling.gd::test_a_thin_plate_at_the_highest_closing_speed_is_hit_in_the_tick_of_the_formula -- cases without a hit in the tick of the formula, at 60 ticks per second: expected <0> (int) but got <122> (int)
TEST_FAIL_MORE res://tests/movement/test_no_tunnelling.gd::test_a_thin_plate_at_the_highest_closing_speed_is_hit_in_the_tick_of_the_formula -- hits at another moment or place than the formula gives, at 60 ticks per second: expected <0> (int) but got <478> (int)
TEST_FAIL_MORE res://tests/movement/test_no_tunnelling.gd::test_a_thin_plate_at_the_highest_closing_speed_is_hit_in_the_tick_of_the_formula -- hits at another moment or place than the formula gives, at 120 ticks per second: expected <0> (int) but got <600> (int)
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=3 skipped=0
TESTS_DURATION run_msec=7271 since_engine_start_msec=7452
TESTS_INFO passed=2 skipped=0 engine_warnings=0 filter=tests/movement/test_no_tunnelling
TESTS_SUMMARY suites=1 tests=5 failed=3
```

So a test of the end positions alone misses 360 of the 3055 intersecting cases at 60 ticks per second and
131 of the 3225 at 120, and the suite reports each of them.

M1 was removed. `tools/dev/run_tests -- --filter=tests/movement`, **exit 0**, last lines verbatim (every one
of the 18 suites with `failed=0`; the pins of `test_hazard_run.gd` pass again, which they do not with M1):

```
TESTS_DURATION run_msec=24314 since_engine_start_msec=24493
TESTS_INFO passed=163 skipped=0 engine_warnings=0 filter=tests/movement
TESTS_SUMMARY suites=18 tests=163 failed=0
```

**M2: the sliding volume lasts one tick longer.** In `MovementIntegrator._advance` the volume of a tick was
also low in the tick in which a slide ended (`state.low_profile or (events & SLIDE_ENDED) != 0`).
`tools/dev/run_tests -- --filter=tests/movement/test_slide_volume` **exit 1**; 18 failing checks in four
tests. Lines of the output and its end, verbatim:

```
TEST_FAIL res://tests/movement/test_slide_volume.gd::test_the_volume_is_low_for_exactly_the_ticks_of_the_slide -- the sign hits in the first tick in which the racer stands again, at 60 ticks per second: expected <[102]> (PackedInt32Array) but got <[103]> (PackedInt32Array)
TEST_FAIL res://tests/movement/test_slide_volume.gd::test_a_slide_that_ends_under_the_sign_is_hit_and_one_that_ends_beyond_it_is_clear -- tick of the hit under the longer sign, at 60 ticks per second: expected <[102]> (PackedInt32Array) but got <[]> (PackedInt32Array)
TEST_FAIL res://tests/movement/test_slide_volume.gd::test_a_second_slide_press_inside_the_buffer_keeps_the_volume_low -- the sign hits when the racer stands up after the second slide, at 60 ticks per second: expected <[144]> (PackedInt32Array) but got <[145]> (PackedInt32Array)
TEST_FAIL res://tests/movement/test_slide_volume.gd::test_a_jump_out_of_a_slide_under_the_sign_is_hit_in_its_first_tick -- tick of the hit, at 60 ticks per second: expected <[81]> (PackedInt32Array) but got <[82]> (PackedInt32Array)
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=4 skipped=0
TESTS_DURATION run_msec=1749 since_engine_start_msec=1963
TESTS_INFO passed=1 skipped=0 engine_warnings=0 filter=tests/movement/test_slide_volume
TESTS_SUMMARY suites=1 tests=5 failed=4
```

M2 was removed; the final run of section 5.4 is the proof that the suite passes again.

**Not tried:** a change of the protection count, of the spent proxy or of the choice of the anchor. The
recovery suite was shown to bite by sections 3.4 and 5.2 only.

### 5.4 Final verification

Run after the last change of a script, a suite or a data file, and after the task log row of
`docs/DEVELOPMENT_STATUS.md` and section 9 of `docs/TESTING_GUIDE.md` were written.

`tools/dev/import` **exit 0**; no `SCRIPT ERROR:` and no `Parse Error:` line. Output, verbatim (colour codes
of the terminal removed):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] update_scripts_classes | Started Registering global classes... (3 steps)
[   0% ] update_scripts_classes | HazardField
[  25% ] update_scripts_classes | MovementIntegrator
[  50% ] update_scripts_classes | 
[ DONE ] update_scripts_classes

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

`tools/dev/run_tests` **exit 0**, 26.7 s (limit of the default run: 60 s); no `SCRIPT ERROR:` and no
`Parse Error:` line. Output, verbatim:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=26703 since_engine_start_msec=26885
TESTS_INFO passed=417 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=417 failed=0
```

This run verifies what the earlier sections of this session left open: `tests/architecture` passes with the
constant `PLACEMENT_TOLERANCE` in the block of ARCHITECTURE 4.12, and `test_slide_volume.gd` passes after the
mutation M2 was removed.

### 5.5 The same run again, after the last edit of a document

After the run of 5.4 one phrase of the task log row in `docs/DEVELOPMENT_STATUS.md` was changed (the
duration of that run, 26.7 s, in place of "about 25 s"). No script, suite or data file changed.
`tools/dev/run_tests` again, **exit 0**; the 46 `TEST_SUITE` lines are the ones of 5.4, each with
`failed=0`; last lines, verbatim:

```
TESTS_DURATION run_msec=26603 since_engine_start_msec=26784
TESTS_INFO passed=417 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=417 failed=0
```

`git status --short` after it lists, beside the files of the supervisor (`development/autonomy/HANDOVER.md`,
`RUN_LOG.jsonl`, `tasks.json`), only files inside the write scope of the task: `docs/ARCHITECTURE.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `docs/TECHNICAL_PLAN.md`, `docs/TESTING_GUIDE.md`,
`resources/movement/movement_config.tres`, `resources/obstacles/`, files of `scripts/movement`,
`tests/architecture`, `tests/data` and `tests/movement`, this evidence folder and the handover of the task.

The session ended here at the supervisor's 76 % context message with status partial, as that message
orders. Nothing of the task is known to be open: every acceptance criterion is covered by a suite of the
run above or by a document that was written.

## Session 6 (2026-12-23, repository HEAD `bbde801`)

A new session with no memory of the earlier ones: it verified the state that session 5 left, read the
scripts and the recovery suite again, fixed one finding of that reading, and made the three bite runs that
section 5.3 lists as not tried.

### 6.1 Start of the session: the state that session 5 left

A search for the word `MUTATION` under `scripts/`, `tests/` and `resources/` found nothing.
`tools/dev/import` **exit 0**, no `SCRIPT ERROR:` and no `Parse Error:` line (the two blocks
`first_scan_filesystem` and `loading_editor_layout`, each ending with `[ DONE ]`).
`tools/dev/run_tests` **exit 0**; every one of the 46 `TEST_SUITE` lines with `failed=0`, the same lines as
in section 5.4; last lines, verbatim:

```
TESTS_DURATION run_msec=26660 since_engine_start_msec=26845
TESTS_INFO passed=417 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=417 failed=0
```

### 6.2 A finding of the review of this session: the safe placement beside a proxy

Reading `MovementIntegrator._free_lane`: of two free lanes at the same distance from the racer's own lane it
took the left one, always. The racer's own lane after a crash is the lane nearest to the place of the
contact. A racer that crashes in a lane change lies between two lanes; if the nearest lane is the blocked
one, the two lanes at distance 1 are the lane it came from and the lane beyond the proxy. So a crash into a
wall on the **left** ended in the free lane beyond the wall, and the mirrored crash to the right ended in
the lane the racer came from. No acceptance criterion was broken (the racer stood in a free lane and was not
hit again), but the same crash to the left and to the right ended differently, and one of them on the far
side of the proxy.

New checks in `tests/movement/test_recovery.gd`, in the side cases of
`test_ten_quiet_seconds_after_every_hazard_and_recovery` (a wall beside the racer, minor and major, to the
left and to the right; the wall is reached after the share 0.66 of the lane change): the lane beyond the
wall exists and is free, and the racer ends in the lane it came from.
`tools/dev/run_tests -- --filter=tests/movement/test_recovery` on the code as session 5 left it, **exit 1**;
output, verbatim:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- lane at the end: the one that the racer came from, blocker beside the racer, major, to the left, at 60 ticks per second: expected <2> (int) but got <0> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- lateral at the end, blocker beside the racer, major, to the left, at 60 ticks per second: expected <0.0> (float) but got <-4.4> (float)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- lane at the end: the one that the racer came from, blocker beside the racer, major, to the left, at 120 ticks per second: expected <2> (int) but got <0> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- lateral at the end, blocker beside the racer, major, to the left, at 120 ticks per second: expected <0.0> (float) but got <-4.4> (float)
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=1 skipped=0
TESTS_DURATION run_msec=6840 since_engine_start_msec=7076
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=1
```

The fix, in `_free_lane` only: of two lanes at the same distance, the one on the side of the centre of its
own lane on which the racer lies is tried first (`state.lateral > lane_center(own)`: the racer has not moved
since the crash), and the left one if it lies in that centre. A head-on crash of a racer in the centre of
its lane ends as before. The same command, **exit 0**:

```
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TESTS_DURATION run_msec=6155 since_engine_start_msec=6338
TESTS_INFO passed=14 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=0
```

`tools/dev/run_tests -- --filter=tests/movement`, **exit 0**; every one of the 18 `TEST_SUITE` lines with
`failed=0`; last lines, verbatim:

```
TESTS_DURATION run_msec=24523 since_engine_start_msec=24715
TESTS_INFO passed=163 skipped=0 engine_warnings=0 filter=tests/movement
TESTS_SUMMARY suites=18 tests=163 failed=0
```

`tests/movement/test_hazard_run.gd` passed in that run with its `PINNED` values as they were: the pinned run
on a course does not reach the changed rule (`docs/TESTING_GUIDE.md` section 9.3: such a rule needs a test
of its own, which is the new check). Documents changed with the rule: `docs/ARCHITECTURE.md` section 4.14
(the cell and the bullet "Safe placement"), `docs/TECHNICAL_PLAN.md` TD-031 item 4.

### 6.3 The recovery suite bites: the three runs that section 5.3 lists as not tried

Each change was one step in `scripts/movement/movement_integrator.gd`, marked `MUTATION` in a comment, run
with `tools/dev/run_tests -- --filter=tests/movement/test_recovery`, and put back.

**M3: the protection is one tick short** (`_params.protection_ticks - 1` in `_end_recovery`). **Exit 1.** The
tool cut the output after 20,000 characters, so its last lines are not recorded; failing checks in every
test that uses `check_recovery`. Lines of it, verbatim:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_each_recovery_lasts_its_ticks_and_the_protection_follows -- tick in which the protection ends: the first from tick 126 on at whose end the racer overlaps no proxy, minor recovery, at 60 ticks per second: expected <[126]> (PackedInt32Array) but got <[125]> (PackedInt32Array)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_each_recovery_lasts_its_ticks_and_the_protection_follows -- states of the protection with another counter, minor recovery, at 60 ticks per second: expected <0> (int) but got <45> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_each_recovery_lasts_its_ticks_and_the_protection_follows -- tick in which the protection ends: the first from tick 400 on at whose end the racer overlaps no proxy, fall recovery, at 120 ticks per second: expected <[400]> (PackedInt32Array) but got <[399]> (PackedInt32Array)
TEST_FAIL res://tests/movement/test_recovery.gd::test_the_protection_lasts_while_the_racer_overlaps_a_proxy -- states of the protection with another counter, long wall, at 60 ticks per second: expected <0> (int) but got <44> (int)
```

**M6: an anchor ahead of the place of the fall is allowed** (the condition `anchor.s > state.ground_lost_s`
removed in `_fall`). **Exit 1**; 24 failing checks in two tests. Lines of the output and its end, verbatim:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_the_anchor_of_a_fall_is_the_last_one_that_is_not_ahead -- anchor that the fall reports, several anchors, at 60 ticks per second: expected <2> (int) but got <5> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_the_anchor_of_a_fall_is_the_last_one_that_is_not_ahead -- place of the racer after the fall, several anchors, at 60 ticks per second: expected <4.1> (float) but got <32.1> (float)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_the_anchor_of_a_fall_is_the_last_one_that_is_not_ahead -- it is not ahead of the gap or of the place of the fall, several anchors, at 60 ticks per second
TEST_FAIL res://tests/movement/test_recovery.gd::test_a_lane_change_into_a_gap_falls_and_the_anchor_is_behind_the_gap -- anchor of the fall, to the left, at 60 ticks per second: expected <0> (int) but got <1> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_lane_change_into_a_gap_falls_and_the_anchor_is_behind_the_gap -- place after the fall, to the left, at 60 ticks per second: expected <2.0> (float) but got <10.0> (float)
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=2 skipped=0
TESTS_DURATION run_msec=6163 since_engine_start_msec=6342
TESTS_INFO passed=12 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=2
```

**M4: no spent proxy** (`MotionState.NO_PROXY` in place of `state.spent_proxy_id` in the two queries of
`_advance`). **Exit 1**, but with one failing case only; the whole output, verbatim:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- hits and falls in the run: each proxy at most once, gap, at 60 ticks per second: expected <1> (int) but got <4> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- hits and falls in the run: each proxy at most once, gap, at 120 ticks per second: expected <1> (int) but got <4> (int)
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=1 skipped=0
TESTS_DURATION run_msec=6191 since_engine_start_msec=6372
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=1
```

**This is a finding about the suite:** the rule of the spent proxy was needed by the gap of that one case
and by no solid proxy. The blockers and trains of the suite move at the speed of a racer and over short
ways: after the hit they never come over the racer again once its protection has ended, so the protection
and the safe placement alone kept them from hitting twice. New cases, in
`test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once`: a train as wide as the track
that runs back and forth at 30 m/s over 30 m, minor and major, met head-on near the far end of its first
way; the suite counts on its own that the train comes over the racer again after the protection has ended
(`meetings_after`), and `check_recovery` demands one hit in the ten seconds. The same command with M4 still
in, **exit 1**; output, verbatim:

```
TEST_FAIL res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- hits and falls in the run: each proxy at most once, gap, at 60 ticks per second: expected <1> (int) but got <4> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_ten_quiet_seconds_after_every_hazard_and_recovery -- hits and falls in the run: each proxy at most once, gap, at 120 ticks per second: expected <1> (int) but got <4> (int)
TEST_FAIL res://tests/movement/test_recovery.gd::test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once -- hits and falls in the run: each proxy at most once, major train at 30.0 m/s, at 60 ticks per second: expected <1> (int) but got <3> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once -- hits and falls in the run: each proxy at most once, minor train at 30.0 m/s, at 60 ticks per second: expected <1> (int) but got <2> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once -- hits and falls in the run: each proxy at most once, major train at 30.0 m/s, at 120 ticks per second: expected <1> (int) but got <3> (int)
TEST_FAIL_MORE res://tests/movement/test_recovery.gd::test_a_train_that_crosses_the_place_of_the_hit_again_and_again_hits_once -- hits and falls in the run: each proxy at most once, minor train at 30.0 m/s, at 120 ticks per second: expected <1> (int) but got <2> (int)
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=2 skipped=0
TESTS_DURATION run_msec=6212 since_engine_start_msec=6390
TESTS_INFO passed=12 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=2
```

M3, M6 and M4 were removed; a search for `MUTATION` under `scripts/` found nothing. The same command on the
code of the task, **exit 0** (the new cases pass: one hit each, and the train comes over the unprotected
racer again at least once):

```
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TESTS_DURATION run_msec=6239 since_engine_start_msec=6418
TESTS_INFO passed=14 skipped=0 engine_warnings=0 filter=tests/movement/test_recovery
TESTS_SUMMARY suites=1 tests=14 failed=0
```

**Not tried:** a change of the turn back of a lane change after a stumble, or of the order of two proxies
that are met at the same moment.

### 6.4 Final verification

Run after the last change of a script or a suite, and after the changes of `docs/ARCHITECTURE.md`,
`docs/TECHNICAL_PLAN.md`, `docs/TESTING_GUIDE.md` and of the two bite phrases in the task log row of
`docs/DEVELOPMENT_STATUS.md`.

`tools/dev/import` **exit 0**; no `SCRIPT ERROR:` and no `Parse Error:` line. Output, verbatim (colour codes
of the terminal and blanks at the ends of lines removed):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] update_scripts_classes | Started Registering global classes... (2 steps)
[   0% ] update_scripts_classes | MovementIntegrator
[  33% ] update_scripts_classes |
[ DONE ] update_scripts_classes

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

`tools/dev/run_tests` **exit 0**; no `SCRIPT ERROR:` and no `Parse Error:` line; 27.3 s (limit of the default
run: 60 s). Output, verbatim:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/core/test_canonical_bytes.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/core/test_input_frame.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/core/test_match_request.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_race_event.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_random_streams.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/core/test_sim_hash.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/core/test_simulation_config.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/core/test_skill_action_id.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_movement_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/data/test_obstacle_data.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/data/test_simulation_defaults.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_collision_proxy.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_free_run.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_ground_profile.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_field.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_hazard_run.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_jump.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_lane_change_hits.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_motion_state_bytes.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_config.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_movement_params.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_no_tunnelling.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_press_semantics.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_recovery.gd tests=14 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_slide_volume.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_speed.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/movement/test_sweep_cases.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=27299 since_engine_start_msec=27482
TESTS_INFO passed=417 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=417 failed=0
```

The counts are those of session 5 (46 suites, 417 tests): no test was added in session 6; two tests of
`tests/movement/test_recovery.gd` got more cases.

### 6.5 The same run again, after the last edit of a document

After the run of 6.4 one phrase of the task log row in `docs/DEVELOPMENT_STATUS.md` was changed (it now
cites the run of 6.4: 27.3 s, `run_msec=27299`), and this file and the handover were written. No script,
suite or data file changed. `tools/dev/run_tests` again, **exit 0**; the 46 `TEST_SUITE` lines are the ones
of 6.4, each with `failed=0`; last lines, verbatim:

```
TESTS_DURATION run_msec=26694 since_engine_start_msec=26877
TESTS_INFO passed=417 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=46 tests=417 failed=0
```

A search for the word `MUTATION` under `scripts/`, `tests/` and `resources/` after it found nothing.
`git status --short` after it lists, beside the files of the supervisor (`development/autonomy/HANDOVER.md`,
`RUN_LOG.jsonl`, `tasks.json`), only files inside the write scope of the task: `docs/ARCHITECTURE.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `docs/TECHNICAL_PLAN.md`, `docs/TESTING_GUIDE.md`,
`resources/movement/movement_config.tres`, `resources/obstacles/`, files of `scripts/movement`,
`tests/architecture`, `tests/data` and `tests/movement`, this evidence folder and the handover of the task.

Session 6 ends here with status complete.
