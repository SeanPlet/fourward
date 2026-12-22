# 00-executable-baseline: commands and outcomes

Task `00-executable-baseline`, repository HEAD `4738bc3bf282` on `dev/fourward-autonomy`. All commands were run
from the repository root, one per Bash call. Output is copied from the tool results. Where a block is an excerpt,
it says so; terminal colour codes of the import progress lines are removed and nothing else is changed.

`<EV>` = `development/autonomy/evidence/00-executable-baseline`.

The task took three worker sessions on 2026-12-22. Sections 1 to 4 were written in session 1; sections 5 to 9 and
the parts 3.2 and 3.3 in session 3. Where a block comes from session 2 it says so: those outputs were written
into the task's handover file when they were produced and are copied from there. The acceptance runs are in
sections 5 (project settings), 6 (boot scene), 8 (tests) and 9 (closing checks).

A fourth session on the same day changed no script, scene, test, setting or document of the deliverable. It
repeated the acceptance commands on the unchanged tree and wrote section 10.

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
| 10 | Session 4: the acceptance commands repeated on the unchanged tree |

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

## 5. `project.godot`: the additions, their position, the diffs

### 5.1 What was added (session 2)

Seven lines, by hand, each where the engine itself writes the key. No original line was changed or moved.

| Added line(s) | Full setting | Decision |
|---|---|---|
| `run/main_scene="res://scenes/boot/boot.tscn"` in `[application]`, directly after `config/name="Fourward"` | `application/run/main_scene` | TD-021 (the task definition names this key) |
| A new section `[debug]` between `[application]` and `[display]` with `gdscript/warnings/untyped_declaration=2` (section line, blank line, key, blank line) | `debug/gdscript/warnings/untyped_declaration=2` | TD-012 |
| `window/size/viewport_width=1920` and `window/size/viewport_height=1080` in `[display]`, directly before `window/stretch/mode="canvas_items"` | `display/window/size/viewport_width=1920`, `display/window/size/viewport_height=1080` | TD-010 |

`tests/project/test_project_settings.gd` asserts the four values and fails if a key of `project.godot` is named
by no `### TD-nnn` section of `docs/TECHNICAL_PLAN.md` (TD-024).

### 5.2 `git diff d8ccdcf -- project.godot` (session 3)

Exit status 0. Complete output:

```
diff --git a/project.godot b/project.godot
index e0ce206..708ea89 100644
--- a/project.godot
+++ b/project.godot
@@ -11,11 +11,18 @@ config_version=5
 [application]
 
 config/name="Fourward"
+run/main_scene="res://scenes/boot/boot.tscn"
 config/features=PackedStringArray("4.8", "Forward Plus")
 config/icon="res://icon.svg"
 
+[debug]
+
+gdscript/warnings/untyped_declaration=2
+
 [display]
 
+window/size/viewport_width=1920
+window/size/viewport_height=1080
 window/stretch/mode="canvas_items"
 window/stretch/aspect="expand"
```

`git diff --numstat d8ccdcf -- project.godot`: exit status 0, output `7	0	project.godot` (seven lines added, none
removed).

### 5.3 The other original files

`git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` (session 3): exit
status 0, **no output**.

`git diff d8ccdcf HEAD -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
(session 3): exit status 0, no output. The six files of HEAD (`4738bc3`) are those of `d8ccdcf`, so a diff of the
working tree against HEAD and against `d8ccdcf` is the same diff.

### 5.4 Does the engine leave the file as edited?

Session 2 ran `tools/dev/import` directly after the edit (exit status 0) and then `git diff -- project.godot`: the
hunk was the one of 5.2, nothing else. Session 3 ran `tools/dev/import` three more times; the closing check is in
section 9.

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/settings_order_check.gd`
(session 3; session 2 had printed the same four lines): exit status 0. The script lets the engine write the
current settings with `ProjectSettings.save_custom` into `settings_order_check.godot` and compares that file with
`project.godot`. Output after the banner:

```
SETTINGS_ORDER save_custom=OK
SETTINGS_ORDER project_godot bytes=883 sha256=3eb35ca14dd42394f2cecf48e2490d40cf20ba44c52b4cb199368a55ac14d4e1
SETTINGS_ORDER engine_written bytes=883 sha256=3eb35ca14dd42394f2cecf48e2490d40cf20ba44c52b4cb199368a55ac14d4e1
SETTINGS_ORDER lines project_godot=45 engine_written=45 differing=0 identical=true
```

The engine's own writer produces a byte-identical file: every added key stands where the engine puts it
(assumption A-035). **Not verified:** a save from the editor's own window, which a worker cannot operate.

## 6. Boot scene

`scenes/boot/boot.tscn` with `scripts/boot/boot.gd` is an **engineering placeholder**: not production UI, not the
splash screen of the specification, no gameplay.

### 6.1 Building the scene file (session 2)

The scene file was written by the engine's own scene saver through the evidence script `build_boot_scene.gd`, so
that it has the form an editor save has. `tools/dev/godot --headless -s
res://development/autonomy/evidence/00-executable-baseline/build_boot_scene.gd`: exit status 0. Output after the
banner (session 2, second version of the script):

```
BUILD_BOOT_SCENE layout Boot: [3, 15, 1.0, 1.0, 2, 2]
BUILD_BOOT_SCENE layout Background: [1, 15, 1.0, 1.0, 2, 2]
BUILD_BOOT_SCENE layout Center: [1, 15, 1.0, 1.0, 2, 2]
BUILD_BOOT_SCENE_OK path=res://scenes/boot/boot.tscn nodes=10 bytes=2500 sha256=fdbcdb4e56555f493342ee4d037624b8c3fc966918dc1acc8d137ee5f92efa46
```

The first version of the script called `set_anchors_and_offsets_preset()`; the engine then saved
`anchors_preset = 0` and no grow direction, which an editor save would rewrite, so the script was changed to set
the two layout properties that the editor's layout menu sets. The scene header is `[gd_scene format=3]`: the saver
wrote no `uid=` in a `-s` run, and the script reference has a path only (TD-021 item 1). The script was not run
again in session 3; the scene file is unchanged since.

### 6.2 First stand-alone runs, and a misleading field (session 3)

The scene had only run inside tests before. All five commands: exit status 0. Result lines:

| Command | Result line |
|---|---|
| `tools/dev/godot --headless -- --smoke-frames=120` | `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 viewport=3x3 canvas=1920x1920 canvas_scale=0.0333 capture=none` |
| `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png` | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 viewport=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png` |
| `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 viewport=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none` |
| `tools/dev/godot -- --smoke-frames=120` | the same line as the row above |
| `tools/dev/godot --resolution 1280x720 -- --smoke-frames=120` | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1280x720 viewport=854x480 canvas=1920x1080 canvas_scale=0.6667 capture=none` |

The field `viewport=` printed `get_viewport().get_texture().get_size()`. For a 1280x720 window it gave 854x480,
and 3x3 for the headless dummy window: the value is not the pixel size of the viewport while the canvas is
stretched (assumption A-040). A field that looks like a pixel size and is none does not belong in a result line.
`scripts/boot/boot.gd` was changed: the field is gone, and a saved capture reports `capture_size=<W>x<H>`, read
from the saved image. `tests/boot/test_boot_scene.gd` gained checks of `canvas=` and `canvas_scale=` and a check
that no `capture_size=` appears without a capture. All runs were then repeated (6.3).

### 6.3 Acceptance runs with the final script (session 3)

Every rendered run printed the two banner lines
`Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org` and
`D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`, an empty line and its result line;
the headless run printed the first banner line, an empty line and its result line. No run printed a line with
`ERROR:`, `SCRIPT ERROR:` or `Parse Error:`. The complete outputs of the first three are in `boot_headless.log`
and `boot_rendered.log`.

| Command | Exit | Result line |
|---|---|---|
| `tools/dev/godot --headless -- --smoke-frames=120` | 0 | `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none` |
| `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png` | 0 | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png capture_size=1920x1080` |
| `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` (main scene from the project setting) | 0 | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none` |
| `tools/dev/godot -- --smoke-frames=120` (no size argument) | 0 | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none` |
| `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1280x720 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_720p.png` | 0 | `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1280x720 canvas=1920x1080 canvas_scale=0.6667 capture=res://development/autonomy/evidence/00-executable-baseline/boot_720p.png capture_size=1280x720` |

What the lines show for assumption A-036 (TD-010): without a size argument the window opens at 1920x1080; a
1920x1080 window has a 1920x1080 canvas at scale 1; a 1280x720 window has the same 1920x1080 canvas at scale
0.6667. The headless values describe the 64x64 dummy window of the headless display server.

### 6.4 The captures

The worker opened both images with the image viewer of the session.

`boot_1080p.png`: a flat, very dark blue-grey background over the whole image. In the middle a centred column of
six lines of text and nothing else: "Fourward" in large white letters; below it "ENGINEERING PLACEHOLDER" in amber
capitals; then "Phase 00 boot scene. Not production UI, not the splash screen, no gameplay." in light grey; then
three smaller grey lines, "Engine: Godot 4.8-stable (steam)", "Renderer: forward_plus on d3d12" and "Display
server: Windows   Window: 1920 x 1080   2D canvas: 1920 x 1080". The text is sharp, horizontally centred and not
clipped. There is no logo, button, panel, 3D content or game element. The typeface is the engine's built-in font.

`boot_720p.png`: the same picture at 1280x720, with the same six lines at two thirds of the size; its last line
reads "Display server: Windows   Window: 1280 x 720   2D canvas: 1920 x 1080".

Measured independently of the boot script, from the files on disk:
`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/capture_check.gd`: exit
status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

CAPTURE file=boot_1080p.png exists=true size=1920x1080 expected=1920x1080 size_matches=true stored_format=4
  FILE bytes=55715 sha256=60faf0ba454be35358e3cba952ce63d7a273be9e52bdfe4fdb75c344d5ba4565
  CORNERS top_left=#0e1015 top_right=#0e1015 bottom_left=#0e1015 bottom_right=#0e1015
  PIXELS total=2073600 background=2028253 (97.81 %) light_text=17762 grey_text=10457 amber_text=6858 other_edge_pixels=10270
  NOT_BACKGROUND_BOX left=482 top=350 right=1436 bottom=761
  BOX_CENTRE x=959.0 y=555.5 image_centre x=959.5 y=539.5
CAPTURE file=boot_720p.png exists=true size=1280x720 expected=1280x720 size_matches=true stored_format=4
  FILE bytes=57213 sha256=139a185ab5cba866f27e47785a9ee6ada2400dd4d7505a7b0caaec60705b5afc
  CORNERS top_left=#0e1015 top_right=#0e1015 bottom_left=#0e1015 bottom_right=#0e1015
  PIXELS total=921600 background=893136 (96.91 %) light_text=6706 grey_text=5311 amber_text=2339 other_edge_pixels=14108
  NOT_BACKGROUND_BOX left=321 top=234 right=958 bottom=508
  BOX_CENTRE x=639.5 y=371.0 image_centre x=639.5 y=359.5
CAPTURE_CHECK_OK files=2
```

`boot_1080p.png` is 1920x1080 pixels (`stored_format=4` is `Image.FORMAT_RGB8`). The corner colour `#0e1015` is
the background colour of the scene, `Color(0.055, 0.063, 0.082)`. Everything that is not background lies in a box
that is centred horizontally (959.0 against 959.5). The box of the 720p capture is 638 pixels wide against 955
pixels at 1080p, a ratio of 0.668. The vertical centre of the box lies below the centre of the image because the
box is measured on the drawn glyphs, not on the layout boxes of the labels.

### 6.5 Other paths of the boot script (session 3)

`tools/dev/godot --headless -- --bogus`: **exit status 1**. Output after the banner:

```
BOOT_FAILED unknown argument: --bogus
```

`tools/dev/godot --headless -- --smoke-frames=5 --capture=res://development/autonomy/evidence/00-executable-baseline/headless_capture_is_skipped.png`:
exit status 0. Output after the banner:

```
BOOT_OK frames=5 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=skipped-headless
```

A file search of the evidence folder for `*.png*` afterwards found `boot_1080p.png` and `boot_720p.png` only: a
headless run writes no capture, and the captures have no `.import` file (the folder `development/` holds a
`.gdignore` file).

A capture that cannot be saved must fail the run. The path below lies "inside" a file, so it cannot be written:
`tools/dev/godot --resolution 1280x720 -- --smoke-frames=5 --capture=res://development/autonomy/evidence/00-executable-baseline/run_tests.log/cannot_be_saved.png`:
**exit status 1**. Complete output (the engine's `ERROR:` block is the intended subject):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

ERROR: Can't save PNG at path: 'res://development/autonomy/evidence/00-executable-baseline/run_tests.log/cannot_be_saved.png'.
   at: save_image (drivers/png/resource_saver_png.cpp:56)
   GDScript backtrace (most recent call first):
       [0] _save_capture (res://scripts/boot/boot.gd:141)
BOOT_FAILED capture not saved: cannot write res://development/autonomy/evidence/00-executable-baseline/run_tests.log/cannot_be_saved.png (File not found)
```

Without user arguments the scene must stay open. A worker cannot wait on a window that never closes, so the
engine's own option `--quit-after` ended this run: `tools/dev/godot --resolution 1920x1080 --quit-after 240`: exit
status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti
```

The project started from its main scene and ran 240 iterations without a result line (no smoke run was asked
for) and without an error line. That the scene does not finish by itself is also a test
(`test_without_arguments_the_scene_stays_open`).

## 7. Hashes of the original files

The expected values of `tests/project/test_original_files.gd` were taken in session 2, before `project.godot` was
edited and after `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid
.editorconfig` had printed nothing (exit status 0). The probe then printed the five hashes below and, for
`project.godot`, `bytes=723 sha256=6876d6afe4b871ab2465237715e667c80d7003e981baca864eace9e4f85ea9b7`.

`git ls-tree -l d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
(session 3): exit status 0. Output:

```
100644 blob f28239ba52858394ae47b28ba1602bbd54baa833      33	.editorconfig
100644 blob c6bbb7d820dd72528b71ac28bab9f45ec7613e6d     995	icon.svg
100644 blob fea0d53ee200877cd865d1e6346f9e21bd924be0    1117	icon.svg.import
100644 blob fae2c760346b296c01abea02515f40fa0bcb4b82     260	new_script.gd
100644 blob bfc59b5237a7efe5657b70ad253001e0895d9a30      20	new_script.gd.uid
100644 blob e0ce20684c8b4aa30f7c1f015b502bf752079396     723	project.godot
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/original_files_probe.gd`
(session 3, after the edit of `project.godot`): exit status 0. Output after the banner:

```
ORIGINAL_FILE path=res://icon.svg exists=true bytes=995 carriage_returns=0 sha256=6c80384360a5b269d1054bfb27241258154e2cc8167c522016fdc1820e84e0f8
ORIGINAL_FILE path=res://icon.svg.import exists=true bytes=1117 carriage_returns=0 sha256=1e3a0fe17aca4674a45b853cca30ce3afc527846a60593a990984ea42c1754da
ORIGINAL_FILE path=res://new_script.gd exists=true bytes=260 carriage_returns=0 sha256=63cbf485c8ff1d37fe1b2437b6de65b418314a6b7254c8145bfe34dd7b0c7359
ORIGINAL_FILE path=res://new_script.gd.uid exists=true bytes=20 carriage_returns=0 sha256=3eeeec56293f892f1f27c18618dde15de11d2bb48a46b378afa3315a4cd7d150
ORIGINAL_FILE path=res://.editorconfig exists=true bytes=33 carriage_returns=0 sha256=3b2c749c8a940905a08f727d8be9017c9568a12421c0aee7e37e9543b3751b1b
ORIGINAL_FILE path=res://project.godot exists=true bytes=883 carriage_returns=0 sha256=3eb35ca14dd42394f2cecf48e2490d40cf20ba44c52b4cb199368a55ac14d4e1
ORIGINAL_FILES_PROBE_DONE
```

The sizes of the five unchanged files equal the blob sizes of `d8ccdcf`, their hashes equal the values of session
2, and the working-tree files have no carriage return, so the values hold for the bytes that git stores.

## 8. Test runs

### 8.1 Two instructive failures (session 2; both fixed in that session)

Both were runs of `tools/dev/run_tests` with **exit status 1**.

1. `TEST_FAIL res://tests/harness/test_runner.gd::test_a_check_after_the_test_is_over_fails_the_run -- failed:
   expected <1> (int) but got <0> (int)`, summary `TESTS_SUMMARY suites=2 tests=30 failed=1`. The self-test
   expected the runner to report a check that a forgotten coroutine makes after its test is over. The runner
   released the suite object when the test returned, and the check never arrived. Fix: `runner.gd` keeps the suite
   objects of finished tests until the suite is over and waits `drain_frames` frames before it releases them. The
   engine behaviour behind it is shown directly in section 3.2.
2. `TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns`
   with 38 findings, for example `res://tests/harness/suite.gd:73 has 107 columns (limit 100, a tab counts as
   4)`, summary `TESTS_SUMMARY suites=7 tests=67 failed=1`. The new hygiene suite found lines over 100 columns in
   the task's own scripts. All 38 lines were wrapped.

### 8.2 `tools/dev/run_tests` in session 3

Four runs, each directly usable as the acceptance run of its moment; all **exit status 0**, none with `ERROR:`,
`SCRIPT ERROR:` or `Parse Error:` text:

| When | Last three lines |
|---|---|
| Start of the session, after `tools/dev/import` | `TESTS_DURATION run_msec=459 since_engine_start_msec=638`, `TESTS_INFO passed=67 skipped=0 engine_warnings=0 filter=<none>`, `TESTS_SUMMARY suites=7 tests=67 failed=0` |
| After the change of `boot.gd` and its test (6.2) | `TESTS_DURATION run_msec=464 since_engine_start_msec=643`, `TESTS_INFO passed=67 ...`, `TESTS_SUMMARY suites=7 tests=67 failed=0` |
| After `tests/harness/test_template.gd` was added, after `tools/dev/import` | `TESTS_DURATION run_msec=468 since_engine_start_msec=646`, `TESTS_INFO passed=70 ...`, `TESTS_SUMMARY suites=8 tests=70 failed=0` |
| Closing run | section 9.3 and `run_tests.log` |

`tests/harness/test_template.gd` (three tests) is the template of `docs/TESTING_GUIDE.md` section 3, kept as a
running suite.

### 8.3 `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail`

**Exit status 1**, as intended. The complete output is `self_test_fail.log`. Its lines that name the failing
fixture, and its end:

```
TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::test_fails_a_check_on_purpose -- deliberate failure: expected <5> (int) but got <4> (int)
TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::test_fails_two_checks_on_purpose -- first deliberate failure
TEST_FAIL_MORE res://tests/harness/fixtures/fixture_failing.gd::test_fails_two_checks_on_purpose -- second deliberate failure: expected <rail> (String) but got <lane> (String)
TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::test_logs_an_engine_error_on_purpose -- logged during the test: engine error: deliberate engine error of fixture_failing.gd (core/variant/variant_utility.cpp:1024 in push_error)
TEST_SUITE res://tests/harness/fixtures/fixture_failing.gd tests=4 failed=3 skipped=0
TESTS_DURATION run_msec=479 since_engine_start_msec=656
TESTS_INFO passed=71 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=9 tests=74 failed=3
```

The same command had run earlier in the session, before the template suite existed: exit status 1,
`TESTS_SUMMARY suites=8 tests=71 failed=3`, the same four failure lines.

### 8.4 `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors`

**Exit status 1**, as intended. This run exists to show what a real script error and a real parse error do, so
its `SCRIPT ERROR:` and `Parse Error:` text is the subject. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
SCRIPT ERROR: Cannot call method 'call' on a null value.
   at: test_runs_into_a_script_error (res://tests/harness/fixtures/fixture_script_error.gd:11)
   GDScript backtrace (most recent call first):
       [0] test_runs_into_a_script_error (res://tests/harness/fixtures/fixture_script_error.gd:11)
       [1] _drive_case (res://tests/harness/runner.gd:199)
       [2] _run_case (res://tests/harness/runner.gd:168)
       [3] _run_suite (res://tests/harness/runner.gd:101)
       [4] run (res://tests/harness/runner.gd:59)
       [5] _run_suite (res://tests/harness/runner.gd:116)
TEST_FAIL res://tests/harness/fixtures/fixture_script_error.gd::test_runs_into_a_script_error -- logged during the test: script error: Cannot call method 'call' on a null value. (res://tests/harness/fixtures/fixture_script_error.gd:11 in test_runs_into_a_script_error)
TEST_SUITE res://tests/harness/fixtures/fixture_script_error.gd tests=1 failed=1 skipped=0
SCRIPT ERROR: Parse Error: Expected parameter name.
   at: GDScript::reload (res://tests/harness/fixtures/broken/fixture_parse_error.gd:7)
   GDScript backtrace (most recent call first):
       [0] _load_suite (res://tests/harness/runner.gd:123)
       [1] _run_suite (res://tests/harness/runner.gd:79)
       [2] run (res://tests/harness/runner.gd:59)
       [3] _run_suite (res://tests/harness/runner.gd:116)
ERROR: Failed to load script "res://tests/harness/fixtures/broken/fixture_parse_error.gd" with error "Parse error".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
   GDScript backtrace (most recent call first):
       [0] _load_suite (res://tests/harness/runner.gd:123)
       [1] _run_suite (res://tests/harness/runner.gd:79)
       [2] run (res://tests/harness/runner.gd:59)
       [3] _run_suite (res://tests/harness/runner.gd:116)
TEST_FAIL res://tests/harness/fixtures/broken/fixture_parse_error.gd::<load> -- suite failed to load: the engine reported 2 error(s), first: script error: Parse Error: Expected parameter name. (res://tests/harness/fixtures/broken/fixture_parse_error.gd:7 in GDScript::reload)
TESTS_DURATION run_msec=487 since_engine_start_msec=667
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=10 tests=71 failed=2
```

A script error inside a test fails that test, and the run goes on. A suite with a parse error is counted as one
failure (`suites=10`, `failed=2`) although none of its tests ran (`tests=71` = 70 + the one test of
`fixture_script_error.gd`). Earlier in the session, before the template suite existed, the same command gave exit
status 1 and `TESTS_SUMMARY suites=9 tests=68 failed=2`.

### 8.5 Filter

`tools/dev/run_tests -- --filter=test_user_args`: exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=103 since_engine_start_msec=279
TESTS_INFO passed=11 skipped=0 engine_warnings=0 filter=test_user_args
TESTS_SUMMARY suites=1 tests=11 failed=0
```

`tools/dev/run_tests -- --filter=no_test_has_this_name`: **exit status 1**. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_FAIL <run>::<harness> -- no test was selected
TESTS_DURATION run_msec=103 since_engine_start_msec=276
TESTS_INFO passed=0 skipped=0 engine_warnings=0 filter=no_test_has_this_name
TESTS_SUMMARY suites=0 tests=0 failed=1
```

`tools/dev/run_tests -- --filter=test_template`: exit status 0. Output after the banner:

```
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TESTS_DURATION run_msec=119 since_engine_start_msec=296
TESTS_INFO passed=3 skipped=0 engine_warnings=0 filter=test_template
TESTS_SUMMARY suites=1 tests=3 failed=0
```

`tools/dev/run_tests -- --self-test-fail --filter=fixture_failing` (both arguments, through the test wrapper):
**exit status 1**. The output had the four failure lines and the engine `ERROR:` block of 8.3 and ended with:

```
TEST_SUITE res://tests/harness/fixtures/fixture_failing.gd tests=4 failed=3 skipped=0
TESTS_DURATION run_msec=126 since_engine_start_msec=301
TESTS_INFO passed=1 skipped=0 engine_warnings=0 filter=fixture_failing
TESTS_SUMMARY suites=1 tests=4 failed=3
```

### 8.6 A wrong argument

`tools/dev/run_tests -- --bogus`: **exit status 1**. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_FAIL <run>::<arguments> -- unknown argument: --bogus
TESTS_SUMMARY suites=0 tests=0 failed=1
```

### 8.7 Where each required behaviour of the runner is exercised

| Behaviour | Self-test in `tests/harness/test_runner.gd` (part of every run) | Logged command |
|---|---|---|
| Awaitable tests | `test_awaitable_tests_set_up_and_tear_down_are_awaited` (fixture `fixture_async.gd`); also `tests/harness/test_template.gd` | every run |
| Per-test time limit | `test_a_test_that_outlives_its_limit_times_out` (fixture limit 40 ms), `test_a_blocking_test_over_its_limit_fails` | every run |
| `--filter=<text>` | `test_the_filter_selects_by_suite_path_and_test_name`, `test_a_filter_that_selects_nothing_fails_the_run` | 8.5 |
| A failure gives one line with suite and test name and a non-zero exit | `test_a_failed_check_gives_one_line_with_suite_and_test_name_and_exit_code_1` | 8.3 |
| A suite that fails to load counts as a failure | `test_a_script_that_is_not_a_suite_fails_to_load`, `test_a_missing_suite_file_fails_to_load`, `test_a_suite_without_a_test_method_fails_to_load`, `test_a_suite_that_fails_to_load_fails_a_run_whose_tests_all_pass` | 8.4 (a real parse error) |
| Failures never through `assert()` or `push_error()` | The harness and the suites contain neither for reporting; `fixture_failing.gd` calls `push_error` once, on purpose, to prove that a logged engine error fails its test | 8.3; section 3.3 |

## 9. Closing checks (session 3, on the final tree of the task)

Run in this order, after the last edit of a script, a scene, a test or `docs/TECHNICAL_PLAN.md`.

### 9.1 `tools/dev/import`

Exit status 0. No `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` text. Complete output (colour codes removed):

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

The two earlier imports of the session also exited with status 0 and had, between these two blocks, a block
`update_scripts_classes | Started Registering global classes...` (12 steps with the entry `UserArgs` at the start
of the session; 3 steps after `boot.gd`, its test and the template suite had changed). The closing import found
nothing to register.

### 9.2 The original files after that import

`git diff d8ccdcf -- project.godot`: exit status 0. The output is the hunk of section 5.2, character for
character, with the same header line `index e0ce206..708ea89 100644`: the blob of the working-tree file is the
one from before the import, so **the import left `project.godot` unchanged**.

`git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`: exit status 0, **no
output**.

`git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`:
exit status 0, output `7	0	project.godot` and no other line.

### 9.3 `tools/dev/run_tests`

**Exit status 0.** Complete output (also stored as `run_tests.log`):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=461 since_engine_start_msec=635
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=8 tests=70 failed=0
```

Time: 0.461 s for the suites and 0.635 s since the engine started, against the budget of 60 s.

### 9.4 Files of the task

`git status --short --untracked-files=all -- . ":(exclude)development/autonomy/evidence/00-executable-baseline/probe_project" ":(exclude)development/autonomy/evidence/00-executable-baseline/probe_project_broken" ":(exclude)tests/harness/fixtures"`:
exit status 0. The three excluded folders hold only new files of this task (the two nested probe projects of
section 2 and the fixtures of the harness self-tests). Output:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
 M docs/TECHNICAL_PLAN.md
 M project.godot
?? development/autonomy/evidence/00-executable-baseline/COMMANDS.md
?? development/autonomy/evidence/00-executable-baseline/assert_probe.gd
?? development/autonomy/evidence/00-executable-baseline/boot_1080p.png
?? development/autonomy/evidence/00-executable-baseline/boot_720p.png
?? development/autonomy/evidence/00-executable-baseline/boot_headless.log
?? development/autonomy/evidence/00-executable-baseline/boot_rendered.log
?? development/autonomy/evidence/00-executable-baseline/build_boot_scene.gd
?? development/autonomy/evidence/00-executable-baseline/capture_check.gd
?? development/autonomy/evidence/00-executable-baseline/coroutine_release_probe.gd
?? development/autonomy/evidence/00-executable-baseline/harness_behaviour_probe.gd
?? development/autonomy/evidence/00-executable-baseline/original_files_probe.gd
?? development/autonomy/evidence/00-executable-baseline/parse_error_fixture.gd
?? development/autonomy/evidence/00-executable-baseline/run_tests.log
?? development/autonomy/evidence/00-executable-baseline/self_test_fail.log
?? development/autonomy/evidence/00-executable-baseline/settings_order_check.gd
?? development/autonomy/evidence/00-executable-baseline/settings_order_check.godot
?? development/autonomy/handovers/00-executable-baseline.md
?? docs/TESTING_GUIDE.md
?? scenes/boot/boot.tscn
?? scripts/boot/boot.gd
?? scripts/boot/boot.gd.uid
?? scripts/boot/user_args.gd
?? scripts/boot/user_args.gd.uid
?? tests/boot/test_boot_scene.gd
?? tests/boot/test_boot_scene.gd.uid
?? tests/boot/test_user_args.gd
?? tests/boot/test_user_args.gd.uid
?? tests/harness/case_record.gd
?? tests/harness/case_record.gd.uid
?? tests/harness/engine_error_capture.gd
?? tests/harness/engine_error_capture.gd.uid
?? tests/harness/report.gd
?? tests/harness/report.gd.uid
?? tests/harness/runner.gd
?? tests/harness/runner.gd.uid
?? tests/harness/suite.gd
?? tests/harness/suite.gd.uid
?? tests/harness/test_runner.gd
?? tests/harness/test_runner.gd.uid
?? tests/harness/test_suite_checks.gd
?? tests/harness/test_suite_checks.gd.uid
?? tests/harness/test_template.gd
?? tests/harness/test_template.gd.uid
?? tests/hygiene/test_scripts.gd
?? tests/hygiene/test_scripts.gd.uid
?? tests/project/test_original_files.gd
?? tests/project/test_original_files.gd.uid
?? tests/project/test_project_settings.gd
?? tests/project/test_project_settings.gd.uid
?? tests/run_all.gd
?? tests/run_all.gd.uid
```

The three ledger files at the top are the supervisor's own. `icon.svg`, `icon.svg.import`, `new_script.gd`,
`new_script.gd.uid` and `.editorconfig` are not listed: they are unchanged. No `.import` file was created.
`docs/DEVELOPMENT_STATUS.md` and `docs/TECHNICAL_PLAN.md` were edited inside the write scope of the task.
`git diff --numstat -- docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_STATUS.md project.godot`: exit status 0. Output:

```
5	3	docs/DEVELOPMENT_STATUS.md
116	4	docs/TECHNICAL_PLAN.md
7	0	project.godot
```

In `docs/TECHNICAL_PLAN.md` the four removed lines are the rows A-018, A-026, A-031 and A-033, which came back
with the note "Superseded by ..." and no other change; the other 112 added lines are the rows A-035 to A-040 and
the entries TD-021 to TD-024. In `docs/DEVELOPMENT_STATUS.md` the three changed lines are the date line and two
cells of the summary that this task made untrue (number of finished tasks, game content); the two further added
lines are the row of this task and one line under "Where to look".

### 9.5 Acceptance criteria and where their evidence is

| Criterion | Evidence |
|---|---|
| `tools/dev/run_tests` exits 0 with `TESTS_SUMMARY ... failed=0`, covers harness self-tests, boot test and preservation tests, no error marker, under 60 s | 9.3; `run_tests.log` |
| `-- --self-test-fail` exits non-zero and names the failing fixture; a self-test proves that a suite that fails to load is a failure | 8.3; `self_test_fail.log`; 8.7 (four self-tests); 8.4 (a real parse error) |
| Awaitable tests, per-test time limit and `--filter` are each exercised | 8.7; 8.5 |
| `git diff d8ccdcf -- project.godot` shows added lines only, with `run/main_scene`; every other added setting is named by a `TD` entry; the five other files are unchanged; an import leaves `project.godot` unchanged | 5.1 to 5.4; 9.2; the suite `tests/project/` |
| Headless boot: exit 0, `BOOT_OK`, no error line | 6.3; `boot_headless.log` |
| Rendered boot through the capture wrapper and from the project setting: exit 0, `BOOT_OK`; `boot_1080p.png` is 1920x1080 and shows the placeholder | 6.3; 6.4; `boot_rendered.log`; `boot_1080p.png` |
| `tests/project/` asserts the ten original settings and the SHA-256 of `icon.svg` and `new_script.gd` | 7; 9.3 (`test_project_settings.gd` 5 tests, `test_original_files.gd` 3 tests, all passed) |
| `docs/TESTING_GUIDE.md` | The file; its commands are those of sections 6, 8 and 9 |
| No gameplay and no production UI in the boot scene; labelled an engineering placeholder; typed GDScript; status row | 6.4 (the label is on screen); `test_the_scene_is_only_text_on_a_background`; the hygiene suite loads every script with `untyped_declaration` as an error; `docs/DEVELOPMENT_STATUS.md` |

**Not verified by this task:** a save of `project.godot` from the editor's own window; an ultrawide window; a test
run on a checkout without a `.godot/` folder (the missing class cache was observed in the nested probe project
only); the boot scene with another renderer or driver than Forward+ on D3D12, and in an exported build.

## 10. Session 4 (2026-12-22): the acceptance commands repeated on the unchanged tree

Session 3 had finished the work and returned "partial" only because the supervisor's wrap-up message arrived
with the last run. Session 4 read every file under `tests/`, `scripts/` and `scenes/`, `project.godot`,
`docs/TESTING_GUIDE.md`, the row of this task in `docs/DEVELOPMENT_STATUS.md`, the entries that this task
appended to `docs/TECHNICAL_PLAN.md`, the four log files and this file; it did not re-read the seven evidence
scripts. It repeated the commands below, each as its own call from the repository root: 10.1, 10.2 and the
first two commands of 10.3 at the start of the session, the others during and after the reading, and the closing
checks of 10.9 last. It edited this file and the handover and nothing else: no script, scene, test, project
setting, decision or guide. The log files `run_tests.log`, `self_test_fail.log`, `boot_headless.log` and
`boot_rendered.log` keep their outputs of session 3; the outputs of session 4 are here.

### 10.1 `tools/dev/import`

Exit status 0. The output was the two blocks of section 9.1 (`first_scan_filesystem`, `loading_editor_layout`),
line for line, with no `update_scripts_classes` block and no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` text.

### 10.2 `tools/dev/run_tests`

**Exit status 0.** Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=464 since_engine_start_msec=644
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=8 tests=70 failed=0
```

### 10.3 The original files, after the import of 10.1

`git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`:
exit status 0, output `7	0	project.godot` and no other line.

`git diff d8ccdcf -- project.godot`: exit status 0. The output is the hunk of section 5.2, character for
character, with the header line `index e0ce206..708ea89 100644`: the import left `project.godot` unchanged.

`git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`: exit status 0, **no
output**.

`git diff --numstat -- docs/TECHNICAL_PLAN.md docs/DEVELOPMENT_STATUS.md project.godot`: exit status 0, the three
lines of section 9.4 (`5 3`, `116 4`, `7 0`). `git diff -U0 -- docs/TECHNICAL_PLAN.md` was read in full: the four
removed lines are the rows A-018, A-026, A-031 and A-033, each of which came back with only the note "Superseded
by ..." added; everything else is added lines (A-035 to A-040, TD-021 to TD-024).

### 10.4 `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail`

**Exit status 1**, as intended. The output was that of `self_test_fail.log`, line for line, except the duration
line, which read `TESTS_DURATION run_msec=476 since_engine_start_msec=653`. Its last line:
`TESTS_SUMMARY suites=9 tests=74 failed=3`.

### 10.5 `tools/dev/godot --headless -- --smoke-frames=120`

Exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

### 10.6 The two rendered runs

Both opened a real window on the unlocked desktop. The run without a capture was made first: its `drawn=119`
showed that the window could draw before the capture file was written again.

`tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` (main scene from the project setting): exit status
0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none
```

`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png`:
exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png capture_size=1920x1080
```

This run wrote `boot_1080p.png` again. `tools/dev/godot --headless -s
res://development/autonomy/evidence/00-executable-baseline/capture_check.gd` afterwards: exit status 0, and its
output was that of section 6.4, line for line. For the new file:

```
CAPTURE file=boot_1080p.png exists=true size=1920x1080 expected=1920x1080 size_matches=true stored_format=4
  FILE bytes=55715 sha256=60faf0ba454be35358e3cba952ce63d7a273be9e52bdfe4fdb75c344d5ba4565
```

The capture of session 4 is byte-identical to the capture of session 3 (same size, same SHA-256). The worker of
session 4 opened the image before and after the run. It shows what section 6.4 describes: a flat, very dark
blue-grey background; a centred column of six lines and nothing else, "Fourward" in large white letters,
"ENGINEERING PLACEHOLDER" in amber capitals, "Phase 00 boot scene. Not production UI, not the splash screen, no
gameplay." in light grey, then in smaller grey text "Engine: Godot 4.8-stable (steam)", "Renderer: forward_plus on
d3d12" and "Display server: Windows   Window: 1920 x 1080   2D canvas: 1920 x 1080". No logo, button, panel, 3D
content or game element.

### 10.7 Filter and the error fixtures

`tools/dev/run_tests -- --filter=test_user_args`: exit status 0. Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TESTS_DURATION run_msec=113 since_engine_start_msec=292
TESTS_INFO passed=11 skipped=0 engine_warnings=0 filter=test_user_args
TESTS_SUMMARY suites=1 tests=11 failed=0
```

`tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors`: **exit status 1**, as intended. The
output was that of section 8.4, line for line, except the duration line
(`TESTS_DURATION run_msec=484 since_engine_start_msec=665`). Its last line:
`TESTS_SUMMARY suites=10 tests=71 failed=2`.

### 10.8 Files and personal data

`git status --short --untracked-files=all`: exit status 0. The list is that of section 9.4 together with the
files of the three folders that 9.4 excluded (the two nested probe projects and `tests/harness/fixtures/`). No
path lies outside the write scope of the task, apart from the supervisor's three ledger files; no `.import` file
exists; session 4 created no file.

A text search of the evidence folder (this file included, after section 10 was written), `tests/`, `scripts/`,
`scenes/`, the three documents under `docs/` that this task wrote or changed and the handover for a user name, a
user-profile path, an e-mail address, a machine name and the usual environment variable names found nothing.

A search of every `.gd` file of the evidence folder and of `tests/` for a function without a return type, a
`var` or `const` without a type and a `for` variable without a type found nothing either.

### 10.9 Closing checks of session 4

Run in this order after everything above; only this file and the handover were edited afterwards, and no test
reads either.

`tools/dev/import`: exit status 0. The output was again the two blocks of section 9.1, line for line, with no
`ERROR:`, `SCRIPT ERROR:` or `Parse Error:` text.

`tools/dev/run_tests`: **exit status 0.** Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=477 since_engine_start_msec=655
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=8 tests=70 failed=0
```

Time: 0.477 s for the suites and 0.655 s since the engine started, against the budget of 60 s.

`git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`:
exit status 0, output `7	0	project.godot` and no other line.

`git diff d8ccdcf -- project.godot`: exit status 0, the hunk of section 5.2 with the header line
`index e0ce206..708ea89 100644`. The blob is the one from before both imports of this session.

The table of section 9.5 holds for the tree as session 4 leaves it. The items listed there as not verified are
still not verified.
