# 00-executable-baseline: commands and outcomes

Task `00-executable-baseline`, repository HEAD `4738bc3bf282` on `dev/fourward-autonomy`. All commands were run
from the repository root, one per Bash call. Output is copied from the tool results. Where a block is an excerpt,
it says so; terminal colour codes of the import progress lines are removed and nothing else is changed.

`<EV>` = `development/autonomy/evidence/00-executable-baseline`.

The task took three worker sessions on 2026-12-22. Sections 1 to 4 were written in session 1; sections 5 to 9 and
the parts 3.2 and 3.3 in session 3. Where a block comes from session 2 it says so: those outputs were written
into the task's handover file when they were produced and are copied from there. The acceptance runs are in
sections 5 (project settings), 6 (boot scene), 8 (tests) and 9 (closing checks).

| Section | Content |
|---|---|
| 1 | Baseline before any edit |
| 2 | Autoload and `class_name` in a `-s` run |
| 3 | Engine behaviour the harness is built on (3.1 logger, `await`, method order; 3.2 a released object and its coroutines; 3.3 a failed `assert()`) |
| 4 | First runs of the harness (intermediate) |
| 5 | `project.godot`: the additions, their position, the diffs |
| 6 | Boot scene: building it, stand-alone runs headless and rendered, the captures |
| 7 | Hashes of the original files |
| 8 | Test runs: two instructive failures, the acceptance run, the self-test arguments, the filter |
| 9 | Closing checks: import, diffs, tests, file list |

## 1. Baseline before any edit (session 1)

### 1.1 `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`

Exit status 0. No output: the six original files are identical to commit `d8ccdcf`.

### 1.2 `git status --short --untracked-files=all`

Exit status 0. Output:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
```

The three files are the supervisor's own ledgers.

## 2. Autoload and `class_name` in a `-s` run (nested probe projects)

The game project has no autoload (TD-008) and must not gain one for a probe. The observations were therefore made
in two small probe projects inside the evidence folder. `tools/dev/godot` passes `--path .` first; a second
`--path <folder>` is resolved from the repository root, so the engine runs the nested project. Both projects set
`debug/file_logging/enable_file_logging.pc=false`. Their `.godot/` folders are git-ignored.

`<P>` = `--path <EV>/probe_project`. Files: `project.godot` (autoload `ProbeAutoload`), `probe_autoload.gd`,
`named_thing.gd` (`class_name ProbeNamedThing`), `uses_class_name.gd`, `uses_autoload.gd`, `probe_dynamic.gd`,
`entry_uses_class_name.gd`, `entry_uses_autoload.gd`; added after the first import: `late_named_thing.gd`
(`class_name ProbeLateThing`), `uses_late_class_name.gd`, `uses_late_by_path.gd`.

### 2.1 Before the nested project was ever imported

`tools/dev/godot <P> --headless -s res://probe_dynamic.gd`: exit status 0. Excerpt (the lines of the first phase;
the phase `after_first_frame` printed the same results):

```
PROBE engine=4.8-stable (steam) display=headless
PROBE phase=initialize autoload_setting=true autoload_node_in_root=true root_children=1 global_class_list=[]
TRY_BEGIN initialize:uses_class_name (any error text up to TRY_END belongs to this attempt)
SCRIPT ERROR: Parse Error: Identifier "ProbeNamedThing" not declared in the current scope.
   at: GDScript::reload (res://uses_class_name.gd:6)
ERROR: Failed to load script "res://uses_class_name.gd" with error "Parse error".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
TRY_END initialize:uses_class_name script_loaded=true can_instantiate=false marker=<not run>
TRY_BEGIN initialize:uses_autoload (any error text up to TRY_END belongs to this attempt)
TRY_END initialize:uses_autoload script_loaded=true can_instantiate=true marker=autoload-alive
```

(The GDScript backtrace lines that follow each error are left out of this excerpt.)

`tools/dev/godot <P> --headless -s res://entry_uses_autoload.gd`: **exit status 1**. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SCRIPT ERROR: Compile Error: Identifier not found: ProbeAutoload
   at: GDScript::reload (res://entry_uses_autoload.gd:9)
ERROR: Failed to load script "res://entry_uses_autoload.gd" with error "Compilation failed".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
```

`tools/dev/godot <P> --headless -s res://entry_uses_class_name.gd`: **exit status 1**. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

SCRIPT ERROR: Parse Error: Identifier "ProbeNamedThing" not declared in the current scope.
   at: GDScript::reload (res://entry_uses_class_name.gd:9)
ERROR: Failed to load script "res://entry_uses_class_name.gd" with error "Parse error".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
```

`ls -la <EV>/probe_project` after these three runs showed only the eight source files: a `-s` run creates no
`.godot/` folder and no `.uid` file.

### 2.2 Import of the nested project

`tools/dev/godot <P> --headless --import`: exit status 0. Excerpt:

```
[   0% ] update_scripts_classes | Started Registering global classes... (7 steps)
[  25% ] update_scripts_classes | ProbeNamedThing
[ DONE ] update_scripts_classes
```

Afterwards the folder held `.godot/` (with `global_script_class_cache.cfg`, `uid_cache.bin`, `editor/`,
`imported/`) and one `.gd.uid` file per script. `project.godot` of the nested project kept its 602 bytes.

### 2.3 After the import

`tools/dev/godot <P> --headless -s res://probe_dynamic.gd`: exit status 0. Excerpt:

```
PROBE phase=initialize autoload_setting=true autoload_node_in_root=true root_children=1 global_class_list=["ProbeNamedThing"]
TRY_END initialize:uses_class_name script_loaded=true can_instantiate=true marker=class-name-alive
TRY_END initialize:uses_autoload script_loaded=true can_instantiate=true marker=autoload-alive
```

`tools/dev/godot <P> --headless -s res://entry_uses_class_name.gd`: exit status 0. Output after the banner:

```
ENTRY_CLASS_NAME marker=class-name-alive
```

`tools/dev/godot <P> --headless -s res://entry_uses_autoload.gd`: **exit status 1**, the same two error lines as in
2.1 (`SCRIPT ERROR: Compile Error: Identifier not found: ProbeAutoload`).

### 2.4 A `class_name` script that is newer than the class cache

`late_named_thing.gd`, `uses_late_class_name.gd` and `uses_late_by_path.gd` were added after the import; no import
was run again. `tools/dev/godot <P> --headless -s res://probe_dynamic.gd`: exit status 0. Excerpt (first phase,
backtrace lines left out):

```
PROBE phase=initialize autoload_setting=true autoload_node_in_root=true root_children=1 global_class_list=["ProbeNamedThing"]
TRY_BEGIN initialize:uses_late_class_name (any error text up to TRY_END belongs to this attempt)
SCRIPT ERROR: Parse Error: Identifier "ProbeLateThing" not declared in the current scope.
   at: GDScript::reload (res://uses_late_class_name.gd:6)
ERROR: Failed to load script "res://uses_late_class_name.gd" with error "Parse error".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
TRY_END initialize:uses_late_class_name script_loaded=true can_instantiate=false marker=<not run>
TRY_BEGIN initialize:uses_late_by_path (any error text up to TRY_END belongs to this attempt)
SCRIPT ERROR: Compile Error: Identifier not found: ProbeLateThing
   at: GDScript::reload (res://late_named_thing.gd:13)
SCRIPT ERROR: Compile Error: Failed to compile depended scripts.
   at: GDScript::reload (res://uses_late_by_path.gd:0)
ERROR: Failed to load script "res://uses_late_by_path.gd" with error "Compilation failed".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
SCRIPT ERROR: Invalid call. Nonexistent function 'make' in base 'GDScript'.
   at: marker (res://uses_late_by_path.gd:9)
TRY_END initialize:uses_late_by_path script_loaded=true can_instantiate=true marker=
```

Line 13 of `late_named_thing.gd` is `return ProbeLateThing.new()`: the script uses its own global name in an
expression. Line 12, its return type hint `-> ProbeLateThing`, raised no error.

### 2.5 Does `--import` report a script with a parse error?

`<EV>/probe_project_broken` holds `broken_plain.gd` and `broken_named.gd` (`class_name ProbeBrokenNamed`); both
have the invalid line `func broken( -> void:`.

`tools/dev/godot --path <EV>/probe_project_broken --headless --import`: exit status 0. Complete output:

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
[   0% ] update_scripts_classes | ProbeBrokenNamed
[  33% ] update_scripts_classes |
[ DONE ] update_scripts_classes

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[ DONE ] loading_editor_layout
```

No `SCRIPT ERROR:` and no `Parse Error:` text.

### 2.6 What section 2 shows

| Question | Observed |
|---|---|
| Is an autoload instantiated in a `-s` run? | Yes. Its node is in the root when `_initialize()` of the `-s` script runs |
| Can a script that is loaded at run time use the autoload by name? | Yes |
| Can the `-s` entry script itself use the autoload by name? | **No**: `Compile Error: Identifier not found`, exit status 1, with or without an import |
| Does a `class_name` resolve in a `-s` run? | Only if the class is in the class cache that `--import` writes. After an import: yes, in the entry script and in scripts loaded at run time |
| A `class_name` script added after the last import | Unknown to the `-s` run (`Parse Error: Identifier ... not declared`). A `-s` run does not rescan the project |
| The same script loaded by its path | Loads only if it does not use its own global name in an expression |
| Is `can_instantiate()` false after every failed load? | **No**: it was true for a script whose dependency had failed to compile. The error lines are the reliable signal |
| Does `--import` report a parse error in a scanned folder? | **No** (2.5). Only loading the script does |

## 3. Engine behaviour the harness is built on

### 3.1 Logger, run-time errors, `await`, method order (session 1)

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/harness_behaviour_probe.gd`:
exit status 0. `parse_error_fixture.gd` in the same folder is deliberately broken and is loaded only by this
probe. Excerpt (the lines printed by the probe; the engine's own `WARNING:`, `ERROR:` and `SCRIPT ERROR:` blocks
that the steps A3 to A8 provoke on purpose stood between them and are left out here):

```
HARNESS_PROBE engine=4.8-stable (steam) display=headless
STEP A1_print new_errors=0 new_messages=1
  LOG_MESSAGE error=false text=<plain print>
STEP A2_printerr new_errors=0 new_messages=1
  LOG_MESSAGE error=true text=<plain printerr>
STEP A3_push_warning new_errors=1 new_messages=0
  LOG_ERROR type=1 function=push_warning file=core/variant/variant_utility.cpp line=1034 code=<probe warning> rationale=<> backtraces=1
STEP A4_push_error new_errors=1 new_messages=0
  LOG_ERROR type=0 function=push_error file=core/variant/variant_utility.cpp line=1024 code=<probe error> rationale=<> backtraces=1
STEP A5_runtime_script_error returned=0 new_errors=1 new_messages=0
  LOG_ERROR type=2 function=_runtime_error file=res://development/autonomy/evidence/00-executable-baseline/harness_behaviour_probe.gd line=108 code=<Cannot call method 'call' on a null value.> rationale=<> backtraces=1
STEP A6_load_parse_error resource_null=false is_gdscript=true can_instantiate=false new_errors=2 new_messages=0
  LOG_ERROR type=2 function=GDScript::reload file=res://development/autonomy/evidence/00-executable-baseline/parse_error_fixture.gd line=3 code=<Parse Error: Expected parameter name.> rationale=<> backtraces=1
  LOG_ERROR type=0 function=load file=modules/gdscript/gdscript_resource_format.cpp line=50 code=<Failed to load script "res://development/autonomy/evidence/00-executable-baseline/parse_error_fixture.gd" with error "Parse error".> rationale=<> backtraces=1
STEP A7_missing_file_checks exists=false file_exists=false new_errors=0 new_messages=0
STEP A8_load_missing_file resource_null=true new_errors=3 new_messages=0
STEP A9_after_remove_logger captured_after_removal=0
STEP B_await sync_result=7 frames_waited_sync=0 async_result=9 frames_waited_async=1
STEP C1_wrapped_sync done_immediately=true result=7
STEP C2_wrapped_async done_immediately=false done_after_polls=2 result=9
STEP C3_never_on_emitter done=false polls_in_50_msec=8 helper_refcount_while_pending=2
STEP C3_after_emitter_dropped helper_refcount=2
STEP C4_never_on_timer done=false helper_refcount_while_pending=3 (left pending on purpose: watch the output after HARNESS_PROBE_DONE)
STEP E_method_list_order=["test_zebra", "test_alpha", "sync_method", "async_method", "never_on_emitter", "never_on_timer", "test_middle"]
HARNESS_PROBE_DONE
```

`HARNESS_PROBE_DONE` was the last line of the output: the two coroutines that were left pending printed nothing at
exit. The three `LOG_ERROR` lines of step A8 (a `load()` of a missing file) are left out of the excerpt; they are
three type 0 errors from `modules/gdscript/gdscript.cpp`, `core/io/resource_loader.cpp` and `core/core_bind.cpp`.

What it shows:

- A `Logger` registered with `OS.add_logger` receives every warning (type 1), engine error (type 0) and script
  error (type 2) at the moment it is raised, and nothing after `OS.remove_logger`.
- A run-time script error aborts the function it happens in; the caller goes on (step A5: the line after the
  error did not run, and the caller received the default return value).
- A script with a parse error loads as a non-null `GDScript` with `can_instantiate() == false` and logs two
  errors. A missing file is silent for `ResourceLoader.exists` and `FileAccess.file_exists` and noisy for `load()`.
- `await` on a plain method called through `Object.call` does not wait a frame; on a coroutine it waits for it.
- A coroutine called without `await` runs to its first suspension; a flag and a deadline are enough to stop
  waiting for it (8 polls in 50 ms: the headless main loop ran at about 145 iterations per second).
- `Script.get_script_method_list()` lists the methods in the order of the source file.

### 3.2 What happens to a waiting coroutine when its object is released (session 3)

Session 2 had concluded from a failing self-test (section 8.1) that the engine drops the waiting coroutines of a
released object without a trace. `coroutine_release_probe.gd` checks this directly. It starts four coroutines on
four `RefCounted` objects: A and D keep their reference, B and C drop it while the coroutine waits (B for the next
frame, C for a timer of 0.02 s).

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/coroutine_release_probe.gd`:
exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

COROUTINE_PROBE engine=4.8-stable (steam) display=headless
COROUTINE_PROBE references_while_waiting B=1 C=1
COROUTINE_PROBE at_once events=["A_kept_frame:started", "B_dropped_frame:started", "B_dropped_frame:freed", "C_dropped_timer:started", "C_dropped_timer:freed", "D_kept_timer:started"] errors=0
COROUTINE_PROBE later events=["A_kept_frame:started", "B_dropped_frame:started", "B_dropped_frame:freed", "C_dropped_timer:started", "C_dropped_timer:freed", "D_kept_timer:started", "A_kept_frame:resumed", "D_kept_timer:resumed"] errors=0
COROUTINE_PROBE A_kept_frame resumed=true
COROUTINE_PROBE B_dropped_frame freed=true resumed=false
COROUTINE_PROBE C_dropped_timer freed=true resumed=false
COROUTINE_PROBE D_kept_timer resumed=true
COROUTINE_PROBE_DONE engine_errors_logged=0
```

What it shows: a waiting coroutine holds no reference to its object (the count is 1 while it waits, which is the
variable of the probe). When that reference is dropped, the object is freed at once; its coroutine never resumes;
the engine logs nothing. This is assumption A-039 of `docs/TECHNICAL_PLAN.md`, and the reason why `runner.gd`
keeps the suite object of a finished test until the suite is over.

The first version of this probe had a defect of its own, recorded here because its run was real: it called a
method of the object from `_notification(NOTIFICATION_PREDELETE)`. That run also ended with exit status 0, but
the engine printed four blocks of this form (two before `COROUTINE_PROBE references_while_waiting`, two after
`COROUTINE_PROBE_DONE engine_errors_logged=2`), and no `freed` entry was recorded:

```
SCRIPT ERROR: Attempt to call function '_note' in base 'null instance' on a null instance.
   at: Waiter._notification (res://development/autonomy/evidence/00-executable-baseline/coroutine_release_probe.gd:48)
```

The probe was corrected to write its entry through the member variables, and the output above is from the
corrected script. The answers for B and C (`resumed=false`) were the same in both runs.

### 3.3 What a failed `assert()` does (session 3)

Reason for the rule "no `assert()` to report a test failure" of `docs/TESTING_GUIDE.md`.

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/assert_probe.gd`:
exit status 0. Complete output (the script error block is the intended subject of the probe):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

ASSERT_PROBE engine=4.8-stable (steam) debug_build=true
ASSERT_PROBE_BEGIN (the error text up to ASSERT_PROBE_END is intended)
SCRIPT ERROR: Assertion failed: deliberate assert of the probe
   at: _function_with_a_failing_assert (res://development/autonomy/evidence/00-executable-baseline/assert_probe.gd:41)
   GDScript backtrace (most recent call first):
       [0] _function_with_a_failing_assert (res://development/autonomy/evidence/00-executable-baseline/assert_probe.gd:41)
       [1] _initialize (res://development/autonomy/evidence/00-executable-baseline/assert_probe.gd:29)
ASSERT_PROBE_END
ASSERT_PROBE the caller went on; returned=0 (7 would mean that the function ran on after its assert)
  LOG_ERROR type=2 function=_function_with_a_failing_assert line=41 code=<Assertion failed: deliberate assert of the probe> rationale=<>
ASSERT_PROBE_DONE logged=1
```

What it shows: in this build a failed `assert()` prints a `SCRIPT ERROR:` block, leaves its function at once (the
caller received 0, not 7) and is logged as a script error (type 2). In a test it would cut the test short and put
the marker into the output that the supervisor's check rejects.

## 4. First runs of the harness (session 1; intermediate state, not the acceptance runs)

State of the tree: `tests/run_all.gd`, `tests/harness/` (`case_record.gd`, `engine_error_capture.gd`, `report.gd`,
`suite.gd`, `runner.gd`, `test_suite_checks.gd`) and `scripts/boot/user_args.gd`. No fixture, no boot scene and no
change to `project.godot` yet.

### 4.1 `tools/dev/import`

Exit status 0. No `SCRIPT ERROR:` or `Parse Error:` text. Excerpt:

```
[   0% ] update_scripts_classes | Started Registering global classes... (8 steps)
[   0% ] update_scripts_classes | UserArgs
[ DONE ] update_scripts_classes
```

### 4.2 `tools/dev/run_tests` (first run)

**Exit status 1.** Complete output (the long run of `x` in the second line is shortened here to `x...x`):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_FAIL res://tests/harness/test_suite_checks.gd::test_check_eq_is_strict_about_types -- expected <expected <3.0> (float) but got <3> (int)> (String) to contain <expected <3> (float) but got <3> (int)> (String)
TEST_FAIL res://tests/harness/test_suite_checks.gd::test_long_values_are_shortened_in_messages -- expected <<x...x...> (String) to contain <... (String)> (String)
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=2 skipped=0
TESTS_DURATION run_msec=15 since_engine_start_msec=196
TESTS_INFO passed=6 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=1 tests=8 failed=2
```

Both failures were wrong expectations in the new self-test file, not harness defects: the engine writes the float
three as `3.0`, and a shortened value ends with `...>` before its type. The two expected texts in
`tests/harness/test_suite_checks.gd` were corrected. The run also shows, unplanned, that a failing test gives one
`TEST_FAIL` line with suite and test name, a `failed=2` summary and exit status 1.

### 4.3 `tools/dev/run_tests` (after the correction)

Exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TESTS_DURATION run_msec=12 since_engine_start_msec=188
TESTS_INFO passed=8 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=1 tests=8 failed=0
```
