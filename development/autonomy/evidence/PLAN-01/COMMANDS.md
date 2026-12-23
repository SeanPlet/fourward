# PLAN-01: commands and their real output

Repository HEAD `a731e76` on `dev/fourward-autonomy`. Every command was run from the repository root.

## 1. Check of `proposed_tasks.json` against the rules of `apply_plan` (session 2, 2026-12-23)

The script `check_proposed_tasks.gd` in this folder parses `proposed_tasks.json` and `development/autonomy/config.json`
and applies the rules that `tools/fourward_autonomy/fwa/supervisor.py` (`apply_plan`) applies to proposed tasks:
3 to 12 tasks; unique ids that are slugs of at most 40 characters; a valid class; a non-empty scope and acceptance
list; no scope under `development/autonomy`, under `tools/` or matching a protected glob; an F class for every
scope that matches `fable_required_scopes`; every prerequisite is an earlier task of the plan; no reference to
`10_FUTURE_BACKLOG`; every `spec_refs` file exists; every evidence path lies in the evidence folder of its task
and `COMMANDS.md` is among them.

Command:

```
tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd
```

Output (complete), exit code 0:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TASK 01-sim-core-movement class=F0 major=true visual=false prereqs=0 scope=12 fable_scopes=2 spec_refs=4 acceptance=11 evidence=1 description_chars=3976
TASK 01-collision-recovery class=F0 major=true visual=false prereqs=1 scope=13 fable_scopes=2 spec_refs=4 acceptance=11 evidence=1 description_chars=3247
TASK 01-race-simulation class=F0 major=true visual=false prereqs=1 scope=16 fable_scopes=2 spec_refs=5 acceptance=12 evidence=2 description_chars=4029
TASK 01-playable-race-loop class=F0 major=true visual=false prereqs=1 scope=44 fable_scopes=3 spec_refs=4 acceptance=12 evidence=4 description_chars=4920
TASK 01-follow-camera class=F0 major=true visual=false prereqs=1 scope=19 fable_scopes=0 spec_refs=3 acceptance=11 evidence=3 description_chars=3352
TASK 01-placeholder-racer-rig class=F2 major=true visual=false prereqs=1 scope=21 fable_scopes=0 spec_refs=4 acceptance=10 evidence=3 description_chars=3314
TASK 01-hud-shell class=F2 major=true visual=true prereqs=2 scope=22 fable_scopes=1 spec_refs=5 acceptance=11 evidence=4 description_chars=3846
TASK 01-input-latency-tick-rate class=F0 major=true visual=false prereqs=1 scope=39 fable_scopes=2 spec_refs=5 acceptance=12 evidence=3 description_chars=4751
TASK 01-stress-corridor class=F2 major=true visual=false prereqs=4 scope=35 fable_scopes=0 spec_refs=4 acceptance=11 evidence=4 description_chars=5358
TASK 01-renderer-repeat class=F2 major=true visual=false prereqs=1 scope=14 fable_scopes=1 spec_refs=4 acceptance=10 evidence=3 description_chars=3700
TASK 01-performance-baseline class=F2 major=true visual=false prereqs=2 scope=18 fable_scopes=0 spec_refs=5 acceptance=12 evidence=3 description_chars=4408
TASK 01-status-docs class=S major=false visual=false prereqs=1 scope=6 fable_scopes=0 spec_refs=3 acceptance=9 evidence=3 description_chars=3387
PLAN_CHECK_OK tasks=12 max=12 protected_globs=26 fable_globs=7
```

Not run in session 2: `tools/dev/import`, `tools/dev/run_tests` (the session was ended by the supervisor's
context message before them). Session 3 ran them: sections 2 and 3.

## 2. Import (session 3, 2026-12-23)

Run after the last edit of `docs/plans/PHASE_01.md` of step 2 of the handover. This task changes no file that
the import reads (a Markdown document, a JSON file and a script in the evidence folder).

Command:

```
tools/dev/import
```

Output (complete; the colour escape sequences of the progress lines are removed), exit code 0 (the tool
reported no non-zero exit code), no `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line:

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

## 3. Tests (session 3, 2026-12-23)

Command:

```
tools/dev/run_tests
```

Output (complete), exit code 0 (the tool reported no non-zero exit code):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/benchmark/test_bench_args.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_corridor.gd tests=17 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_export.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_result.gd tests=16 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_stats.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/benchmark/test_bench_tools.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=2227 since_engine_start_msec=2406
TESTS_INFO passed=142 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=14 tests=142 failed=0
```

The count agrees with the statement of `docs/plans/PHASE_01.md` section 2 (14 suites, 142 tests).

## 4. Check of `proposed_tasks.json` repeated (session 3, 2026-12-23)

`proposed_tasks.json` was not edited in session 3. The check was repeated so that the result is first-hand for
the session that returns the tasks.

Command:

```
tools/dev/godot --headless -s res://development/autonomy/evidence/PLAN-01/check_proposed_tasks.gd
```

Output (complete), exit code 0 (the tool reported no non-zero exit code). It is identical, line for line, to
the output of section 1, which shows that the file is the one checked in session 2:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TASK 01-sim-core-movement class=F0 major=true visual=false prereqs=0 scope=12 fable_scopes=2 spec_refs=4 acceptance=11 evidence=1 description_chars=3976
TASK 01-collision-recovery class=F0 major=true visual=false prereqs=1 scope=13 fable_scopes=2 spec_refs=4 acceptance=11 evidence=1 description_chars=3247
TASK 01-race-simulation class=F0 major=true visual=false prereqs=1 scope=16 fable_scopes=2 spec_refs=5 acceptance=12 evidence=2 description_chars=4029
TASK 01-playable-race-loop class=F0 major=true visual=false prereqs=1 scope=44 fable_scopes=3 spec_refs=4 acceptance=12 evidence=4 description_chars=4920
TASK 01-follow-camera class=F0 major=true visual=false prereqs=1 scope=19 fable_scopes=0 spec_refs=3 acceptance=11 evidence=3 description_chars=3352
TASK 01-placeholder-racer-rig class=F2 major=true visual=false prereqs=1 scope=21 fable_scopes=0 spec_refs=4 acceptance=10 evidence=3 description_chars=3314
TASK 01-hud-shell class=F2 major=true visual=true prereqs=2 scope=22 fable_scopes=1 spec_refs=5 acceptance=11 evidence=4 description_chars=3846
TASK 01-input-latency-tick-rate class=F0 major=true visual=false prereqs=1 scope=39 fable_scopes=2 spec_refs=5 acceptance=12 evidence=3 description_chars=4751
TASK 01-stress-corridor class=F2 major=true visual=false prereqs=4 scope=35 fable_scopes=0 spec_refs=4 acceptance=11 evidence=4 description_chars=5358
TASK 01-renderer-repeat class=F2 major=true visual=false prereqs=1 scope=14 fable_scopes=1 spec_refs=4 acceptance=10 evidence=3 description_chars=3700
TASK 01-performance-baseline class=F2 major=true visual=false prereqs=2 scope=18 fable_scopes=0 spec_refs=5 acceptance=12 evidence=3 description_chars=4408
TASK 01-status-docs class=S major=false visual=false prereqs=1 scope=6 fable_scopes=0 spec_refs=3 acceptance=9 evidence=3 description_chars=3387
PLAN_CHECK_OK tasks=12 max=12 protected_globs=26 fable_globs=7
```

## 5. Working tree at the end of session 3

Command: `git status --short`. Output (complete):

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
?? development/autonomy/evidence/PLAN-01/
?? development/autonomy/handovers/PLAN-01.md
?? docs/plans/PHASE_01.md
```

The three modified files are the supervisor's own ledgers. This task wrote only `docs/plans/PHASE_01.md`, its
handover and its evidence folder.
