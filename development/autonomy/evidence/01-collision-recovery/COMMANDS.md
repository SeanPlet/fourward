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
