# PLAN-03 command log (session 1, 2026-12-27)

Planning task for Phase 03 (Advanced traversal). Repository HEAD `4dfbb29cd0c8` on `dev/fourward-autonomy`
(task prompt). Every command ran from the repository root as its own Bash call. Outputs below are quoted from
the tool results; long outputs are cut to the lines that matter, and each cut is marked.

## 1. Repository inspection

`git ls-files scripts resources scenes tests/harness tests/run_all.gd`: exit 0. Relevant facts read from the list:
`scripts/core`, `movement`, `flow`, `race`, `app`, `audio`, `camera`, `environment`, `racers`, `ui`, `debug`,
`capture`, `benchmark`, `input`, `boot` exist; **no `scripts/track_generation`**; course data
`resources/maps/greybox_course.tres`, `greybox_opportunities.tres`, 16 scripts in `resources/maps/greybox_scripts/`
(14 Phase 01 plus `skill_safe.tres`, `skill_skilled.tres`), the stress corridor course and scripts.

`git ls-files tests/flow tests/race tests/movement tests/camera tests/environment tests/benchmark`: exit 0. Tools
that Phase 03 tasks can extend: `tests/flow/skill_run_pilot.gd`, `skill_guards.gd`, `skill_comparison.gd`,
`tests/race/recording_pilot.gd`, `finish_runs.gd`, `tests/race/test_course_safe_options.gd`,
`tests/benchmark/record_stress_flow_scripts.gd`.

`ls tests`: exit 0. `app architecture audio benchmark boot camera capture core data debug environment flow harness
hygiene input movement project race racers run_all.gd run_all.gd.uid ui` (so `tests/core` exists; an O-class
task must not have it in scope, because `**/core/**` is a Fable-required scope).

Searches (Grep tool, not shell): `route_id` is a field of `MotionState` and is read by the race screen, camera,
visuals, debug display and benchmark; `MotionState` has `enum Mode { GROUNDED, AIRBORNE, SLIDING, RECOVERING }`;
pinned-hash constants live in `tests/app/test_scripted_race_runs.gd`, `tests/flow/test_skilled_vs_safe.gd`,
`tests/flow/test_recovery_with_flow.gd`, `tests/race/test_recorded_scripts.gd`, `tests/race/test_race_determinism.gd`,
`tests/movement/test_hazard_run.gd`, `tests/movement/test_free_run.gd` (and the architecture scan); the shaders of
the FLOW effects are `assets/effects/racer_effect_fade.gdshader` and `racer_effect_spark.gdshader`.

Documents read for the plan: MASTER_PROMPT; 01; 03; 05; 06; 08 sections 5 to 7; 09; 13 sections 2 and 3;
`docs/plans/PHASE_01.md` section 3; `docs/plans/PHASE_02.md`; the head of `docs/DEVELOPMENT_STATUS.md`;
`docs/ARCHITECTURE.md` sections 1.2, 1.3, 2.1, 4.16 and 5; `docs/TECHNICAL_PLAN.md` TD-005 and section 3;
`docs/KNOWN_ISSUES.md` rows KI-027 to KI-072 of the open register; `development/autonomy/DECISIONS.md` D-017 to
D-030; `docs/PERFORMANCE_BUDGETS.md` sections 6, 7, 9.6 and 9.7; `docs/VISUAL_REFERENCE_MAP.md` (pages 7 and 8,
captures C06 to C08, E02); the `GATE-02`, `PLAN-03` and `GATE-03` entries of `development/autonomy/tasks.json`.

## 2. Import

Command: `tools/dev/import`

Result: exit 0. Output (complete apart from the colour codes):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
...
[ DONE ] first_scan_filesystem
[   0% ] loading_editor_layout | Started Loading editor (5 steps)
...
[ DONE ] loading_editor_layout
```

No `SCRIPT ERROR:` or `Parse Error:` line.

## 3. Automated tests

Command: `tools/dev/run_tests`

Result: exit 0. Closing lines of the output:

```
TESTS_SLOWEST rank=1 msec=5398 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4942 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3128 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=4 msec=2996 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2891 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=6 msec=2089 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2069 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2038 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1715 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1485 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59745 since_engine_start_msec=59937
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

The three `ERROR:` blocks in the output are the probes that tests provoke on purpose
(`tests/app/test_scripted_race_runs.gd` lines 201 and 209, `tests/racers/test_racer_visual.gd` line 141), as in
earlier runs. **`run_msec=59745` is 0.255 s under the 60 s rule (KI-066)**: this is the measured reason why task
`03-test-time-budget` comes first. This task changed only documents (no script, scene, resource or test), so the
run measures the tree of `4dfbb29` plus the plan.

## 4. What this task wrote

- `docs/plans/PHASE_03.md` (the plan).
- `development/autonomy/handovers/PLAN-03.md` (handover).
- This file.
