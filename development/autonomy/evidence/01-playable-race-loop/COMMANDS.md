# Commands of task 01-playable-race-loop

Every command was run from the repository root by the worker session named in the heading. Output is copied
from the tool result; where lines are left out, the text says so. Engine banner of every engine run:
`Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org`.

**State of this file: session 2 (2026-12-24), task not finished.** Sections 1 to 4 cover what session 2 did.
Later sessions append their sections; nothing here is a result of the whole task yet.

## 1. Moving a file is denied to a worker (session 2)

```
$ mv scripts/boot/user_args.gd scripts/app/user_args.gd
Permission to use Bash with command mv scripts/boot/user_args.gd scripts/app/user_args.gd has been denied.
$ rm scripts/boot/user_args.gd.uid
Permission to use Bash with command rm scripts/boot/user_args.gd.uid has been denied.
```

Consequence: `scripts/app/user_args.gd` was written new, `scripts/boot/user_args.gd` was overwritten with a
comment-only script without a `class_name`, and the old paths are handed to the supervisor in `delete_files`.

## 2. Input map: the value text comes from the engine's serialiser (session 2; TD-035)

### 2.1 Generate

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/make_input_map.gd
INPUT_MAP save_custom=OK file=res://development/autonomy/evidence/01-playable-race-loop/input_map_generated.godot
INPUT_MAP section_lines=365 actions=10
INPUT_SECTION_BEGIN
[input]

lane_left={
"deadzone": 0.5,
"events": [Object(InputEventKey,
"resource_local_to_scene": false,
... (357 further lines of the section: they are the file input_section.txt of this folder, line for line) ...
)]
}
INPUT_SECTION_END
DISPATCH_PROBE display=headless after_parse_input_event seen=0 unhandled=0
DISPATCH_PROBE after_flush seen=1 unhandled=1
DISPATCH_PROBE after_two_frames seen=1 unhandled=1
DISPATCH_PROBE after_push_input seen=1 unhandled=2
DISPATCH_PROBE is_using_accumulated_input=true
```

Exit code 0. Files written: `input_map_generated.godot` (the whole output of `ProjectSettings.save_custom`)
and `input_section.txt` (its `[input]` section, 365 lines).

What the probe shows (KI-025): in a headless run `Input.parse_input_event` does not hand the event to the
scene at once; `Input.flush_buffered_events()` does (`_input` once, `_unhandled_input` once); nothing more
arrives in the two frames after it; `Viewport.push_input` on the root hands an event over at once. On the
fourth line `seen=1` counts from the line before it, and `unhandled=2` is the running total: one event from
the flush and the pushed one.

### 2.2 Insert

```
$ tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/insert_input_map.gd
INSERT_OK line_ending=LF lines_before=45 lines_added=366 lines_after=411
```

Exit code 0. The tool adds the 365 lines and one empty line before the line `[input_devices]`.

### 2.3 Added lines only

```
$ git diff --numstat HEAD -- project.godot
366	0	project.godot
```

366 lines added, 0 removed.

## 3. Import (session 2)

`tools/dev/import` was run twice, each time with exit code 0 and without a `SCRIPT ERROR:` or `Parse Error:`
line. The first run (after the move of `UserArgs`) listed under "Registering global classes": `UserArgs`. The
second run (after the input module and the driver were written) listed: `SimulationDriver`,
`InputContextState`, `InputSettings`, `RaceInputSampler`. The progress lines of the editor are left out here.

## 4. Tests (session 2)

### 4.1 The project suite after TD-035 and the tightened settings test

```
$ tools/dev/run_tests -- --filter=tests/project
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=2147 since_engine_start_msec=2331
TESTS_INFO passed=10 skipped=0 engine_warnings=0 filter=tests/project
TESTS_SUMMARY suites=2 tests=10 failed=0
```

### 4.2 The default run at the end of session 2

```
$ tools/dev/run_tests
TEST_SUITE res://tests/app/test_user_args.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=6 failed=0 skipped=0
... (52 further TEST_SUITE lines, each with failed=0 skipped=0; among them
    res://tests/boot/test_boot_scene.gd tests=10, res://tests/boot/test_user_args.gd tests=11,
    res://tests/hygiene/test_scripts.gd tests=7, res://tests/project/test_project_settings.gd tests=7) ...
TESTS_DURATION run_msec=48136 since_engine_start_msec=48324
TESTS_INFO passed=511 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=56 tests=511 failed=0
```

Exit code 0. The run took 48.1 s of the 60 s that TD-022 allows. `tests/boot/test_user_args.gd` is the old
copy of the suite that moved to `tests/app/`; it runs until the supervisor deletes it.

**Not covered by a test yet (written in session 2, compiled by the import and loaded by the hygiene suite
only):** `scripts/input/race_input_sampler.gd`, `scripts/input/input_settings.gd`,
`scripts/input/input_context_state.gd`, `scripts/app/simulation_driver.gd`. Their behaviour is unverified.

## 5. Session 3 (2026-12-24): tests of the sampler and of the driver; first presentation scripts

Session 3 was stopped by the supervisor at 75 % context. Every command below was run from the repository
root at HEAD `87a509f` with the working tree of sessions 2 and 3; the output is copied from the tool result.

### 5.1 State at the start

`git status --short` printed the modified and untracked files of session 2 and nothing else. A Glob of
`scripts/boot/*` and `tests/boot/*` showed that `scripts/boot/user_args.gd`, its `.uid`,
`tests/boot/test_user_args.gd` and its `.uid` still exist (section 1: a worker cannot delete them).

### 5.2 The sampler suite and the driver suite, first run

`tools/dev/import` (exit code 0; three `DONE` blocks, no `SCRIPT ERROR:` and no `Parse Error:` line), then:

```
$ tools/dev/run_tests -- --filter=tests/input
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
TESTS_DURATION run_msec=2279 since_engine_start_msec=2467
TESTS_INFO passed=16 skipped=0 engine_warnings=0 filter=tests/input
TESTS_SUMMARY suites=1 tests=16 failed=0

$ tools/dev/run_tests -- --filter=tests/app/test_simulation_driver
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=3394 since_engine_start_msec=3576
TESTS_INFO passed=11 skipped=0 engine_warnings=0 filter=tests/app/test_simulation_driver
TESTS_SUMMARY suites=1 tests=11 failed=0
```

Both passed without a change of `scripts/input/race_input_sampler.gd` or `scripts/app/simulation_driver.gd`.
Injected events (`Input.parse_input_event` followed by `Input.flush_buffered_events`) reached the `_input` of
the sampler in the headless run for keys, controller buttons and controller axes alike. Together the two
suites took 5.7 s, too much for the 60 s of TD-022, so their loops were shortened afterwards (240 injected
axis events per noise test instead of 600; 300 ticks instead of 1000 in the half-tick test; 900 frames
instead of 3000 in the fraction test; the driver suite keeps the bytes of each state only in the test that
compares them). What each test asserts did not change.

### 5.3 The API reference (KI-025)

`tools/dev/godot_docs` wrote `.godot/engine_docs/doc/classes/*.xml`, which did not exist before. The names
used by the new presentation scripts were looked up there with Grep before use: `MultiMesh`
(`transform_format`, `TRANSFORM_3D`, `instance_count`, `mesh`, `set_instance_transform`), `Environment`
(`background_mode`, `BG_COLOR`, `background_color`, `ambient_light_source`, `AMBIENT_SOURCE_COLOR`,
`ambient_light_color`, `ambient_light_energy`), `PrismMesh` (`left_to_right`, `size`), `BoxMesh.size`,
`PrimitiveMesh` (`material`, `flip_faces`), `Mesh.get_aabb`, `VisualInstance3D.get_aabb`, `BaseMaterial3D`
(`albedo_color`, `roughness`, `no_depth_test`, `shading_mode`, `SHADING_MODE_UNSHADED`,
`vertex_color_use_as_albedo`, `cull_mode`), `ArrayMesh.add_surface_from_arrays`, `Mesh.PRIMITIVE_LINES`,
`ARRAY_VERTEX`, `ARRAY_COLOR`, `ARRAY_MAX`, `SceneTree.get_node_count`, `Light3D.shadow_enabled`,
`DirectionalLight3D.directional_shadow_max_distance`, `GeometryInstance3D.cast_shadow` with
`SHADOW_CASTING_SETTING_OFF`, `Camera3D` (`fov`, `keep_aspect`, `KEEP_HEIGHT`), `Node.process_priority`,
`Control` (`set_anchors_and_offsets_preset`, `PRESET_FULL_RECT`, `grab_focus`), `FileAccess` (`flush`,
`store_line`), `DisplayServer.window_can_draw`, `Engine.get_frames_drawn`. The reference holds signatures
only; the behaviour of these calls is unverified until the scripts that use them are tested.

### 5.4 Import with the seven new presentation scripts

`tools/dev/import` (exit code 0). The block "Registering global classes" listed `AppContext`,
`EngineErrorLog`, `RaceScreen`, `SceneTransitionManager`, `ChaseCamera`, `CourseVisuals` and `RacerStandIn`;
no `SCRIPT ERROR:` and no `Parse Error:` line.

### 5.5 The whole test run

First run: exit code 1, one failed test. The hygiene suite reported four lines of the new
`tests/app/test_simulation_driver.gd` above 100 columns:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/app/test_simulation_driver.gd:78 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/app/test_simulation_driver.gd:80 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/app/test_simulation_driver.gd:134 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE ... res://tests/app/test_simulation_driver.gd:176 has 102 columns (limit 100, a tab counts as 4)
TESTS_DURATION run_msec=48822 since_engine_start_msec=49011
TESTS_INFO passed=537 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=58 tests=538 failed=1
```

The four lines were wrapped. Second run of `tools/dev/run_tests`: exit code 0.

```
TEST_SUITE res://tests/app/test_simulation_driver.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/app/test_user_args.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/input/test_race_input_sampler.gd tests=16 failed=0 skipped=0
(54 further TEST_SUITE lines, each with failed=0 skipped=0)
TESTS_DURATION run_msec=48679 since_engine_start_msec=48873
TESTS_INFO passed=538 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=58 tests=538 failed=0
```

The run took 48.7 s: the two shortened suites cost about 0.6 s more than the run of section 4.

**State of the evidence at the end of session 3.** Verified by tests: L1 of plan section 4.2 (sampler) and the
four driver statements of the acceptance list. **Compiled and loaded by the hygiene suite only, behaviour
unverified:** `scripts/app/app_context.gd`, `scripts/app/scene_transition_manager.gd`,
`scripts/app/engine_error_log.gd`, `scripts/app/race_screen.gd`, `scripts/racers/racer_stand_in.gd`,
`scripts/camera/chase_camera.gd`, `scripts/environment/course_visuals.gd`. No scene of them exists yet, no
rendered run was made, and no capture was taken.
