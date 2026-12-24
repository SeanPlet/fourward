# Testing guide

_Written by task `00-executable-baseline` on 2026-12-22 (Phase 00). It describes the test entry point
`tests/run_all.gd`, the in-repo harness in `tests/harness/` and the boot scene, as they exist after that task.
Every command in section 1 was run by that task; the outputs are in
`development/autonomy/evidence/00-executable-baseline/` (`COMMANDS.md` and the log files), called **EB** below.
Decisions behind this guide: `docs/TECHNICAL_PLAN.md` TD-012, TD-013, TD-014 and TD-021 to TD-024._

_Updated by task `01-sim-core-movement` on 2026-12-23 (Phase 01): the list of areas in section 3, the note
under the table of section 1, and the new section 9 on the suites of the simulation layer (decisions TD-028 to
TD-030). Sections 1, 2 and 4 to 8 keep the record of 2026-12-22. The outputs of that task are in
`development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`._

_Updated by task `01-race-simulation` on 2026-12-24 (Phase 01): the note under the table of section 1, the
list of areas in section 3, and in section 9 the area `tests/race`, the pinned hashes of the race, the data
suite of the course and the new section 9.6 on the race tools (decisions TD-033 and TD-034). The outputs of
that task are in `development/autonomy/evidence/01-race-simulation/COMMANDS.md`, called **RS** in section 9._

No third-party test framework is used; none can be downloaded. The harness is about 600 lines of typed GDScript
(`tests/run_all.gd` and the five files `runner.gd`, `suite.gd`, `report.gd`, `case_record.gd` and
`engine_error_capture.gd` in `tests/harness/`).

## 1. Commands

All commands run from the repository root, through the wrappers in `tools/dev/`.

| Purpose | Command | Result on 2026-12-22 |
|---|---|---|
| Import check. Writes the class cache that `class_name` needs (section 6) | `tools/dev/import` | Exit 0, no `SCRIPT ERROR:` or `Parse Error:` text |
| **All tests** (the supervisor's check) | `tools/dev/run_tests` | Exit 0, `TESTS_SUMMARY suites=8 tests=70 failed=0`, under one second (EB `run_tests.log`) |
| Only tests whose name contains a text | `tools/dev/run_tests -- --filter=test_user_args` | Exit 0, `TESTS_SUMMARY suites=1 tests=11 failed=0` |
| A filter that matches nothing | `tools/dev/run_tests -- --filter=no_test_has_this_name` | Exit 1, `TEST_FAIL <run>::<harness> -- no test was selected` |
| A wrong argument | `tools/dev/run_tests -- --bogus` | Exit 1, `TEST_FAIL <run>::<arguments> -- unknown argument: --bogus` |
| Proof of the non-zero exit: also runs the deliberately failing fixture | `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` | **Exit 1**, three `TEST_FAIL` lines that name `fixture_failing.gd` (EB `self_test_fail.log`) |
| Also runs the fixtures with a real script error and a real parse error | `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors` | **Exit 1**; the script error fails its test, the parse error counts as a suite that failed to load |
| Boot smoke check, headless | `tools/dev/godot --headless -- --smoke-frames=120` | Exit 0, one `BOOT_OK` line (EB `boot_headless.log`) |
| Boot smoke check, rendered, main scene from the project setting | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | Exit 0, `BOOT_OK ... root=1920x1080` (EB `boot_rendered.log`) |
| Rendered boot run with a capture | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png` | Exit 0, `BOOT_OK ... capture_size=1920x1080`; the image shows the placeholder (EB `boot_rendered.log`, `boot_1080p.png`) |
| A wrong boot argument | `tools/dev/godot --headless -- --bogus` | Exit 1, `BOOT_FAILED unknown argument: --bogus` |

The last column is the record of the day the harness was written. On 2026-12-23, after task
`01-sim-core-movement`, the default run prints `TESTS_SUMMARY suites=37 tests=335 failed=0` and takes about six
seconds (`TESTS_DURATION run_msec=6253`); a folder is selected with a filter such as
`tools/dev/run_tests -- --filter=tests/movement` (10 suites, 89 tests, about four seconds).

On 2026-12-24, after task `01-race-simulation`, the default run prints `TESTS_SUMMARY suites=55 tests=496
failed=0` and takes about 48 seconds (`TESTS_DURATION run_msec=48257`). The eight suites of `tests/race` take
about 22 of them (`tools/dev/run_tests -- --filter=tests/race`: 70 tests, `run_msec=22538`). **The default run
must stay under 60 seconds** (TD-022; `docs/plans/PHASE_01.md` section 3 item 6), so a task that adds suites
has about 12 seconds left; section 9.6 says where time can be saved first, and a longer run goes behind an
argument with its output stored as evidence.

`tools/dev/run_tests` runs `godot --headless --path . -s res://tests/run_all.gd` and passes its own arguments on;
`tools/dev/run_tests -- --self-test-fail` is therefore the same run as the longer form in the table.
User arguments stand after `--` and are read with `OS.get_cmdline_user_args()` through the class `UserArgs`
(`scripts/boot/user_args.gd`). An unknown, repeated or malformed argument fails the run at once, so a typing
error cannot turn a filtered run into a full one or leave an unattended run waiting.

**The supervisor's check** after every task session is `tools/dev/import`, then `tools/dev/run_tests` without
arguments, with a limit of 30 minutes. It fails the task on a non-zero exit code and on any `SCRIPT ERROR:` or
`Parse Error:` text in the output. Run both commands, in this order, before you finish a task.

Arguments of `tests/run_all.gd`:

| Argument | Effect |
|---|---|
| `--filter=<text>` | Only tests whose name contains `<text>` run. The name of a test is `<suite path>::<test method>`, for example `res://tests/boot/test_user_args.gd::test_no_argument_gives_an_empty_result`, so the text may select a folder, a suite or a single test. A filter that selects nothing fails the run |
| `--self-test-fail` | Adds `tests/harness/fixtures/fixture_failing.gd` to the run. It prints one engine `ERROR:` block on purpose |
| `--self-test-errors` | Adds `fixture_script_error.gd` and `broken/fixture_parse_error.gd`. They print `SCRIPT ERROR:` and `Parse Error:` on purpose, which is why they are never part of the default run |

## 2. What a run prints

The default run of 2026-12-22, complete (EB `run_tests.log`):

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

### Output markers

| Line | Meaning |
|---|---|
| `TEST_FAIL <suite path>::<test method> -- <reason>` | The first failure of a test: one line with suite and test name |
| `TEST_FAIL_MORE <suite path>::<test method> -- <reason>` | Each further failure of the same test |
| `TEST_FAIL <suite path>::<load> -- suite failed to load: <reason>` | A suite that could not be loaded. It counts as one failure |
| `TEST_FAIL <run>::<harness> -- <reason>` | A problem of the run itself: an engine error outside any test, or no test selected |
| `TEST_FAIL <run>::<arguments> -- <reason>` | A wrong argument; nothing ran |
| `TEST_SKIP <suite path>::<test method> -- <reason>` | A test that reported itself as not run. Never counted as passed |
| `TEST_SUITE <suite path> tests=<n> failed=<n> skipped=<n>` | One line per suite that ran at least one test |
| `TESTS_DURATION run_msec=<n> since_engine_start_msec=<n>` | Time of the suites, and time since the engine started |
| `TESTS_INFO passed=<n> skipped=<n> engine_warnings=<n> filter=<text>` | Warnings that the engine logged are counted, they fail nothing |
| `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>` | **Always the last line.** `failed` = failed tests + suites that failed to load + problems of the run |
| `BOOT_OK ...` / `BOOT_FAILED <reasons>` | Result line of the boot scene (section 7) |

The exit code is 0 only if `failed=0` **and** at least one test ran; otherwise it is 1.

Engine markers that must never appear in the default run: `SCRIPT ERROR:` and `Parse Error:` (the supervisor
fails the task on them) and `ERROR:` (the harness turns every logged engine error into a failure, see section 4).
A tool or scene added later follows the same pattern: one result line that starts with an upper-case marker, and
a non-zero exit code on failure.

## 3. How to add a suite

1. Create `tests/<area>/test_<name>.gd`. `<area>` is one folder directly below `tests/`: on 2026-12-24
   `architecture`, `benchmark`, `boot`, `core`, `data`, `harness`, `hygiene`, `movement`, `project` and
   `race`; later one more folder per code folder under test (`docs/ARCHITECTURE.md` section 1.3). Section 9
   describes the five areas of the simulation layer. Discovery finds exactly the files `test_*.gd` one
   folder level below `tests/`, in sorted order, and skips an area folder that holds a `.gdignore` file.
   Nothing has to be registered. Helper files and fixtures must not start with `test_`, or must lie deeper.
2. The first line is `extends "res://tests/harness/suite.gd"`: the base class is bound by path, not by
   `class_name` (TD-022).
3. Every method whose name starts with `test_` is one test. It takes no argument, returns nothing and may use
   `await`. Name it after what it proves.
4. Report through the check functions below. A test must make at least one check.
5. Refer to game classes by their `class_name`, and run `tools/dev/import` before the tests when a `class_name`
   script was added, moved or renamed (section 6).
6. Run `tools/dev/run_tests -- --filter=test_<name>` while you work, then `tools/dev/run_tests` without arguments.

The template is a real suite that runs with every test run, `tests/harness/test_template.gd`; copy it. In short:

```gdscript
extends "res://tests/harness/suite.gd"
## What this suite proves.

const SEED: int = 20261222

var _generator: RandomNumberGenerator = null


func set_up() -> void:
	_generator = RandomNumberGenerator.new()
	_generator.seed = SEED


func test_equal_seeds_give_equal_values() -> void:
	var other: RandomNumberGenerator = RandomNumberGenerator.new()
	other.seed = SEED
	check_eq(_generator.randi(), other.randi(), "first value of the two sequences")
```

How a test runs: for **each** test the runner creates a fresh object of the suite, calls `set_up()`, the test and
`tear_down()`, and awaits each of the three. Member variables therefore never carry state from one test to the
next. Tests run in the order of the source file. `tear_down()` also runs after a failed test.

| Function of the suite | Use |
|---|---|
| `check(condition, message)` | The condition is true |
| `check_eq(actual, expected, message)` | Same type and same value. `String` and `StringName` count as one type; `int` and `float` do not: `check_eq(3, 3.0)` fails |
| `check_ne(actual, unexpected, message)` | Not the same value |
| `check_near(actual, expected, tolerance, message)` | Two numbers differ by at most `tolerance` |
| `check_null(value, message)`, `check_not_null(value, message)` | |
| `check_contains(text, fragment, message)` | The text contains the fragment |
| `fail(message)` | A failure without a condition |
| `skip(reason)` | The test cannot run here (for example it needs a window). Return after calling it. It is reported as skipped, never as passed |
| `take_engine_errors()` | Returns the engine errors logged since the test began and forgets them: for a test that provokes an error on purpose and checks its text |
| `await wait_frames(count)` | Waits process frames. Only for what needs the scene tree (rule 3 below) |
| `scene_tree()` | The `SceneTree` of the run, for tests that need nodes |
| `get_timeout_msec()` | Override to change the time limit of the tests of the suite (default 5000) |
| `set_up()`, `tear_down()` | Override; both may use `await` |

Every check function returns whether it passed, so a dependent check can be guarded:
`if check_not_null(scene, "the scene loads"): check(scene.can_instantiate())`. The `message` is optional and is
put in front of the failure text: `lane index: expected <2> (int) but got <1> (int)`.

## 4. What counts as a failure

A **test** fails if

- a check fails;
- it makes no check and is not skipped (a test that checks nothing proves nothing);
- it is not finished within its time limit, or it finished but took longer;
- the engine logged an error, script error or shader error while it ran and the test did not take it with
  `take_engine_errors()`. A harmless-looking `ERROR:` line can no longer hide in a passing run;
- one of its checks arrives after the test is over: a coroutine was called without `await`. This is seen until
  the suite is over; the runner keeps the suite objects until then.

A **suite** fails to load, which counts as one failure, if its file is missing, if the engine logs an error while
loading it (a parse error, a failing dependency), if it is not a GDScript, cannot be instantiated, does not extend
`tests/harness/suite.gd`, or has no method that starts with `test_`.

The **run** fails if anything above failed, if the engine logged an error outside any test, if no test was
selected, or if an argument was wrong.

After a time-out the runner only stops waiting: the engine has no way to cancel a coroutine. `tear_down()` does
not run then, and whatever the abandoned test reports later is ignored.

Each of these paths has a self-test in `tests/harness/test_runner.gd`, which runs quiet nested runs on the
fixtures of `tests/harness/fixtures/`. A nested run has its own report, so a deliberately failing fixture never
fails the real run:

| Behaviour | Self-test (`test_runner.gd`) | Fixture |
|---|---|---|
| Passing tests, exit code 0 | `test_a_passing_suite_gives_exit_code_0` | `fixture_passing.gd` |
| A failed check: one line with suite and test name, exit code 1 | `test_a_failed_check_gives_one_line_with_suite_and_test_name_and_exit_code_1` | `fixture_failing.gd` |
| Awaitable tests, `set_up()` and `tear_down()` | `test_awaitable_tests_set_up_and_tear_down_are_awaited` | `fixture_async.gd` |
| Per-test time limit | `test_a_test_that_outlives_its_limit_times_out`, `test_a_blocking_test_over_its_limit_fails` | `fixture_timeout.gd` (limit 40 ms), `fixture_slow_sync.gd` |
| Filter | `test_the_filter_selects_by_suite_path_and_test_name`, `test_a_filter_that_selects_nothing_fails_the_run` | `fixture_passing.gd`, `fixture_skip.gd` |
| A suite that fails to load is a failure | `test_a_script_that_is_not_a_suite_fails_to_load`, `test_a_missing_suite_file_fails_to_load`, `test_a_suite_without_a_test_method_fails_to_load`, `test_a_suite_that_fails_to_load_fails_a_run_whose_tests_all_pass` | `fixture_not_a_suite.gd`, `fixture_no_tests.gd`, a missing file |
| A test without a check fails | `test_a_test_without_a_check_fails` | `fixture_no_check.gd` |
| A skipped test is neither passed nor failed | `test_a_skipped_test_is_neither_passed_nor_failed` | `fixture_skip.gd` |
| A check after the test is over | `test_a_check_after_the_test_is_over_fails_the_run` | `fixture_late_check.gd` |
| An engine error during a test, and outside any test | `test_an_engine_error_logged_during_a_test_fails_that_test`, `test_an_engine_error_outside_any_test_fails_the_run` | `fixture_engine_error.gd` |
| Discovery | `test_discovery_finds_only_test_files_one_folder_below_the_root`, `test_discovery_of_the_real_tree_finds_this_suite_and_no_fixture` | `fixtures/discovery/` |

The two things a nested quiet run cannot show without printing an error marker are shown by logged commands
instead: the real non-zero exit code of the process (`-- --self-test-fail`), and a real script error and a real
parse error (`-- --self-test-errors`). Both are in EB `COMMANDS.md` section 8.

## 5. Rules

1. **Deterministic and seeded.** A test gives the same result on every run. Every random source is a
   `RandomNumberGenerator` with an explicit `seed` (TD-003); `randi()`, `randf()` and `randomize()` are not used.
   No test depends on wall-clock time, on the frame rate, on the order of files on disk or on another test.
2. **Failures go through the harness.** Never `assert()` and never `push_error()` to report a failure. A failed
   `assert()` prints `SCRIPT ERROR: Assertion failed` and leaves the function at once (EB `COMMANDS.md` section
   3.3), so the rest of the test does not run and the supervisor sees a script error marker. Use `check...` and
   `fail`.
3. **Step logic directly; do not wait on frames.** Call the function under test in a loop (`for tick in 600:`).
   A headless run makes only about 145 main-loop iterations per second, and a frame is not a simulation tick
   (TD-002). `await wait_frames(n)` is only for what truly needs the scene tree, such as a node freed with
   `queue_free()`. The boot test steps the scene with `advance_one_frame()` instead of waiting 120 frames.
4. **Headless.** Tests run with `--headless`: `DisplayServer.get_name()` is `"headless"`, the root window is a
   64x64 dummy and nothing is drawn. A test never claims what only a rendered run can show (layout, look, motion,
   frame time); that is judged on captures and benchmarks (section 8). A test that needs a real window calls
   `skip(reason)`.
5. **Time budgets.** One test has 5 seconds unless its suite overrides `get_timeout_msec()`; set a lower limit
   where you can. The default run stays under **60 seconds** on the reference PC (TD-022 item 6); on 2026-12-22 it
   took less than one. The supervisor's 30 minutes are a backstop, not the budget. A sweep or soak that cannot fit
   runs only behind a user argument that its task adds to `tests/run_all.gd` (list `known` in `_main()`), with a
   self-test and a row in section 1 of this guide, and its output is stored as evidence. No real benchmark
   duration runs inside `tests/run_all.gd`.
6. **No error markers in the default run.** A fixture that makes the engine print `SCRIPT ERROR:` or
   `Parse Error:` is never loaded by the default run; put it behind an argument like the two fixtures of
   `--self-test-errors`, and keep a file that does not compile in a folder with a `.gdignore` file.
7. **Typed GDScript.** `debug/gdscript/warnings/untyped_declaration=2` makes an untyped declaration a parse
   error everywhere, also in tests and evidence scripts (TD-012). Do not silence it.
8. **A test that cannot run on this machine is reported as skipped or not run, never as passed.**
9. **Clean up.** Free the nodes a test adds to the tree (in `tear_down()`), and write no file outside a folder
   that is meant for it.

Two suites enforce rules for every file:

- `tests/hygiene/test_scripts.gd` loads every `.gd` file under `scripts/`, `scenes/` and `tests/` (folders with a
  `.gdignore` file excepted). It fails on a script that logs an error when loaded, on a line that silences
  `untyped_declaration`, on indentation with spaces, on a line wider than 100 columns (a tab counts as 4), on a
  file name that is not `snake_case`, on a `class_name` that is missing from the class cache, and on a script
  under `scripts/` or `scenes/` that extends `SceneTree` or `MainLoop` (TD-023).
- `tests/project/` keeps the original project intact (gate criterion "Existing project preserved"). It asserts
  the ten original settings, the 37 original lines of `project.godot` in their order, the SHA-256 of `icon.svg`,
  `new_script.gd`, `icon.svg.import`, `new_script.gd.uid` and `.editorconfig`, the additions decided so far, and
  that **every added setting is named in a `TD-nnn` entry of `docs/TECHNICAL_PLAN.md`** (TD-024). A task that adds
  a project setting appends its `TD` entry in the same task, or this suite fails.

## 6. Autoloads and `class_name` in a `-s` run

`tests/run_all.gd` is started with `-s`, so it extends `SceneTree`. What the engine resolves in such a run was
observed in two nested probe projects (EB `COMMANDS.md` section 2; `docs/TECHNICAL_PLAN.md` A-037 and A-038):

| Question | Observed |
|---|---|
| Is an autoload instantiated in a `-s` run? | Yes. Its node is in the root when `_initialize()` of the `-s` script runs |
| Can a script that is loaded at run time use the autoload by name? | Yes |
| Can the `-s` entry script itself use the autoload by name? | **No**: `Compile Error: Identifier not found`, exit status 1, with or without an import |
| Does a `class_name` resolve in a `-s` run? | **Only if the class is in the class cache that `tools/dev/import` writes** (`.godot/global_script_class_cache.cfg`). After an import: yes, in the entry script and in scripts loaded at run time |
| A `class_name` script added after the last import | Unknown to the `-s` run: `Parse Error: Identifier "..." not declared in the current scope`. A `-s` run never rescans the project |
| The same script loaded by its path | Loads only if it does not use its own global name in an expression (a type hint is fine) |
| Does `tools/dev/import` report a script with a parse error? | **No.** Only loading the script does |
| Is `can_instantiate()` false after every failed load? | No: it was true for a script whose dependency had failed to compile. The logged errors are the reliable signal |

What follows for everyday work:

- **Import before tests.** After adding, moving or renaming a `class_name` script, and on a fresh checkout (the
  `.godot/` folder is not in the repository), run `tools/dev/import` first. If the cache is stale, the hygiene
  suite names the class: `class <Name> of <path> is not in the class cache: run tools/dev/import`.
- The harness, `tests/run_all.gd` and every suite's `extends` line are bound **by path**, so the entry point
  starts and reports even with a stale cache. `tests/run_all.gd` loads `UserArgs` by path for the same reason.
- Suites use game classes by `class_name` (`UserArgs.new(...)` in `tests/boot/test_user_args.gd`).
- The project has no autoload (TD-008) and no test may refer to one. The entry script could not use one anyway.
- A script that nothing loads is still compiled by the hygiene suite, so a parse error cannot stay hidden behind
  the import check.

One more engine fact that the harness is built on (A-039, EB `COMMANDS.md` section 3.2): a waiting coroutine
holds no reference to its `RefCounted` object. When the last reference is dropped, the object is freed, the
coroutine never resumes and the engine logs nothing. Keep a reference to an object as long as you wait for it.

## 7. The boot scene (engineering placeholder)

`scenes/boot/boot.tscn` with `scripts/boot/boot.gd` is the main scene of Phase 00
(`application/run/main_scene`, TD-021). **It is an engineering placeholder**: text on a plain background with the
project name, the words "ENGINEERING PLACEHOLDER", the engine version, the renderer and the display. It is not
production UI, not the splash screen of the specification, and it contains no gameplay. `tests/boot/` pins that.

| Start | Behaviour |
|---|---|
| Without user arguments | The scene stays open: the project is launchable |
| `-- --smoke-frames=<n>` (n at least 1) | Runs n process frames, prints one line that starts with `BOOT_OK`, quits with exit code 0 |
| `-- --smoke-frames=<n> --capture=res://<path>.png` | Also saves the viewport to that file before quitting. Skipped in a headless run (`capture=skipped-headless`). If the window cannot draw or the file cannot be written: `BOOT_FAILED`, exit code 1 |
| Any other, repeated or malformed argument | One line that starts with `BOOT_FAILED`, exit code 1 |

The result line of the rendered capture run of 2026-12-22:

```
BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png capture_size=1920x1080
```

`root` is the size of the root window in pixels, `canvas` the size of the 2D canvas in canvas units,
`canvas_scale` the factor between them, and `capture_size` the pixel size of the saved image, read from the image
itself. In a headless run the values describe the 64x64 dummy window (`root=64x64 canvas=1920x1920
canvas_scale=0.0333`). Observed window sizes (A-036): without a size argument the window opens at 1920x1080; a
1280x720 window shows the same 1920x1080 canvas at scale 0.6667.

## 8. What tests do not show

Layout, look, motion and frame time need a rendered run: `tools/dev/capture` (it always uses D3D12 and opens a
real window) or `tools/dev/godot` without `--headless`. Both need an unlocked desktop. If a rendered run cannot
open a window, record the output and report a hardware blocker; a headless result is never a substitute. A
capture is evidence only after someone has opened the image and described what it shows.

## 9. Suites of the simulation layer (from Phase 01)

_Added by task `01-sim-core-movement` on 2026-12-23. Decisions: `docs/TECHNICAL_PLAN.md` TD-028 (free
movement), TD-029 (canonical bytes, hash, random streams) and TD-030 (architecture suite). The counts are those
of the run of that day._

_Extended by task `01-collision-recovery` on 2026-12-23 (TD-031 collision and recovery, TD-032 cross-check of
the sweep): the rows `tests/movement` and `tests/data` of section 9.1 with their counts of that day, the
last sentences of rule 6 in section 9.2, the pins of the run on a course in section 9.3 and the suite of the
shapes in section 9.4._

_Extended by task `01-race-simulation` on 2026-12-24 (TD-033 the race, TD-034 its reproducibility and cost):
the row `tests/race` and the counts of `tests/data` in section 9.1, the sentences on that task in rule 6 of
section 9.2, the pins of the race in section 9.3, the suite of the course in section 9.4 and the new section
9.6. The counts of the rows `tests/race` and `tests/data` are those of 2026-12-24._

### 9.1 The five areas

| Area | Suites, tests | What it proves | Helpers in the folder (not suites) |
|---|---|---|---|
| `tests/core` | 8, 67 | The types of `scripts/core`: seconds to ticks, the bits of `InputFrame`, canonical bytes and their reader, the project hash against published vectors, the seeds of the random streams and the golden values of the engine's generator, `RaceEvent`, `MatchRequest`, `SkillActionId` | `script_fields.gd`: lists the variables that a script declares, so that a field added later fails the suite that does not know it yet |
| `tests/movement` | 18, 163 | The free movement of one racer (TD-028): lane change, jump, slide, speed, the rules of a press, `MovementParams`, the validation of `MovementConfig`, `GroundProfile`, the bytes of `MotionState`, and a scripted minute with pinned hashes. Collision and recovery on a course (TD-031, TD-032), in eight suites: proxy and schedule data (`test_collision_proxy.gd`), the queries of `HazardField` (`test_hazard_field.gd`), the hand-computed cases of the sweep (`test_sweep_cases.gd`), hits during a lane change (`test_lane_change_hits.gd`), 10,000 seeded cases per tick rate against an independent reference (`test_no_tunnelling.gd`), the sliding volume (`test_slide_volume.gd`), the three recoveries, the protection, falls and anchors (`test_recovery.gd`), and a scripted run on a course with pinned hashes (`test_hazard_run.gd`) | `movement_fixture.gd`: one racer with its integrator for one tick rate, `ticks(seconds)` for a duration and `moment()` for a short wait; after `set_proxies` it steps on a course and `report` holds what the last step reported; `gap_ground.gd`: a stub ground with one gap, for coyote time; `recording_ground.gd`: a stub ground that keeps every question the integrator asks; `hazard_kit.gd`: builds proxies, loads the shapes of `resources/obstacles/`, and holds the geometry that the collision suites compute on their own (the box of a proxy at a tick, the overlap of resting boxes, and `reference_entry`, which decides by another method than the code under test whether two moving boxes meet) |
| `tests/data` | 4, 31 | Every starting value of `SimulationConfig` and `MovementConfig`, in the script and in the data file, against a table that cites its source; the five shapes of `resources/obstacles/` against the table of TD-031, and against the tunables (each shape is the hazard that its tag names); the values of the greybox course `resources/maps/greybox_course.tres` against the pack and the table of TD-033 (`test_course_data.gd`, section 9.4) | `default_table.gd`: the checks on such a table |
| `tests/race` | 8, 70 | The race (TD-033, TD-034); every test that steps a race does so at 60 and at 120 ticks per second: the greybox course as data, the ids of its proxies, its world mapping through the one centreline function and what `RaceCourse.problems()` refuses (`test_race_course.gd`); a safe option at every hazard at 12 and at 18 m/s (`test_course_safe_options.gd`); checkpoints in order, the finish with its hand-computed fraction, the ranking after every tick and its tie rule, the finish order (`test_race_progress.gd`); set-up, countdown, the copy of the state, inputs, the hard limit, racers that do not block each other, the snapshot and what `restore` refuses (`test_race_simulation.gd`); two runs with equal and pinned hashes and the replay of 30 ticks from a snapshot restored into a new race (`test_race_determinism.gd`); the seven event types with their ticks, ids and order (`test_race_events.gd`); `RaceEventBus` (`test_race_event_bus.gd`); the 14 recorded scripts, the ten clean finishes, the script at 18 m/s, the three recovery scenarios and what `CleanFinishChecker` refuses (`test_recorded_scripts.gd`) | `race_kit.gd`: loads the course, the tunables and the recorded scripts (the course as a copy that a test may change), builds a set-up and a race, reads the state and writes a changed one back through `restore` (`read_state`, `write_state`), steps without input (`step_idle`), plays a recorded script under a `CleanFinishChecker` (`play`), and computes the ranking that a state must have from positions and gates alone (`expected_ranking`); `recording_pilot.gd`: the pilot that pressed the recorded scripts and that drives a racer past every hazard in the safe-option suite. Three tools that are not suites: `record_scripts.gd`, `finish_runs.gd`, `step_cost.gd` (section 9.6) |
| `tests/architecture` | 3, 23 | The layer rules R1, R2 and R5 on the project, the scanner itself on small fixture trees, and section 4 of `docs/ARCHITECTURE.md` against the scripts | `architecture_scan.gd`, `interface_blocks.gd`; `fixtures/` |

### 9.2 Rules for a simulation suite

1. **Step the code directly.** A simulation class is a plain object: build it, call its step in a loop, compare
   state. No node, no scene, no frame, no clock (rule 3 of section 5; layer rules R1 and R2).
2. **Every tick rate, and no tick count in a suite.** A kinematic test loops over `Fixture.RATES` (60 and 120
   ticks per second) and takes every count from the tunables: `fx.ticks(fx.config.lane_change_seconds)`, never
   a literal 10 (`docs/plans/PHASE_01.md` section 3 item 2). A tick that depends on the course, such as the
   tick in which a racer runs over an edge, is found by running, not written down. A wait that has no tunable
   behind it (some ticks before a press, some ticks after the thing under test) is `fx.moment()`:
   `Fixture.MOMENT_SECONDS`, 0.05 s, in ticks of the rate. A test that needs the moment to be shorter than a
   duration says so with a check. What a suite may still write as a number is a place beside a derived tick,
   never a duration: the neighbours of that tick (`buffer_ticks + 1` is the first press that comes too early,
   `air_ticks - 1` the landing tick), a multiple of a derived count as the length of a loop
   (`change_ticks * 3`), and presses in ticks that follow each other.
3. **Tolerances are named constants** with a comment that says whether the number is an acceptance tolerance
   of a task or a numerical one.
4. **A suite that must know every field checks that it does.** The suites of state and message types compare
   their table of fields with `script_fields.gd`, and the data suites compare their rows with the exported
   properties. A new field or tunable without its row fails.
5. **Seeded randomness only**, as everywhere (rule 1 of section 5). A test may make its own
   `RandomNumberGenerator` with an explicit `seed`; simulation code may not (it uses `RandomStreams`).
6. **Show once that a new suite bites.** Change the rule under test by one step (the jump buffer by one tick, a
   boundary byte of the text check), see the suite fail, put the code back, and record both runs in the
   evidence of the task. Task `01-sim-core-movement` did so for the jump buffer, for the text check of
   `CanonicalReader`, for the finite-number check of `MovementConfig.problems()`, for coyote time and for
   opposite lane presses in one tick. Task `01-collision-recovery` did so for the sweep (a test of the end
   positions alone), for the sliding volume (one tick longer), for the protection (one tick shorter), for
   the anchor of a fall (anchors ahead allowed) and for the spent proxy (none), and its recovery suite
   failed on a real defect before each of three fixes (the fall that hung on rounding, the safe placement
   after a head-on crash, the safe placement beside a proxy); its evidence, sections 3.4, 5.2, 5.3, 6.2 and
   6.3. The run without a spent proxy at first failed one case only, a gap: no test needed the rule for a
   solid proxy, and cases with a fast train that returns were added. So a bite run also shows a rule that
   fewer tests reach than its text suggests. Task `01-race-simulation` did so for thirteen rules of the
   race, at least one for each suite of `tests/race`: a gate crossed from beyond it, the crossing fraction,
   the tie rule of the ranking, the order of two event types inside a tick, a repeated event id, a shallow
   copy of the state, the hard limit one tick late, a restore that forgets a field, a checker that lets one
   hit through, anchors that ignore the stage, the validation between a gap and its anchor, a row of the
   course without a free lane, and an input frame of another tick (RS section 7.2). One of them, the stage
   rule of the anchors, fails only on a state that is written through `restore`: no race from the start
   line reaches it, so no recorded script can guard it, and its test must stay. A temporary change is
   marked with the word `MUTATION` in a comment, and a search for that word after the revert must find
   nothing. A change in a data file cannot carry the word: note the original line before the change.

### 9.3 Pinned values, and when one may change

A pinned value is a literal that a suite compares with what the code computes. A pin that fails is a finding:
it is never changed just to make a run pass.

| Pinned | Where | It may change |
|---|---|---|
| The published test vectors of FNV-1a 64 and the first outputs of splitmix64 | `tests/core/test_sim_hash.gd` | Never. If one fails, the implementation is wrong |
| Three hashes of `SimHash.hash_bytes`; the derived seeds and first draws of `RandomStreams` | `tests/core/test_sim_hash.gd`, `tests/core/test_random_streams.gd` | Only with a new `TD` entry that changes the hash or the derivation (TD-029) |
| The golden values of the engine's generator for seed 20261219 | `tests/core/test_random_streams.gd` | Only with a new assumption entry that supersedes A-046: a failure means that the engine's generator changed |
| The bits of `InputFrame`, the values of the enums, the byte layouts of `RaceEvent`, `MatchRequest` and `MotionState` | The suites of `tests/core`; `tests/movement/test_motion_state_bytes.gd` | Values and fields are appended, never renumbered or reordered (TD-029 item 2); the task that appends extends the pin |
| The two hashes of the scripted free run, for each tick rate | `PINNED` in `tests/movement/test_free_run.gd` | When a task changes the movement rules, a tunable of `resources/movement`, the byte layout of `MotionState` or the script of the run **on purpose** |
| The same two hashes over the first 122 bytes of every state, the layout of task `01-sim-core-movement` | `PINNED_FREE_MOVEMENT` in `tests/movement/test_free_run.gd` | When a task changes the rules of the free movement, one of its tunables or the script of the run on purpose. **Not** when fields are appended to `MotionState`: that these values stay is the proof that the free movement did not change |
| The two hashes of the scripted run on a course, for each tick rate | `PINNED` in `tests/movement/test_hazard_run.gd` | When a task changes the rules of movement, collision or recovery, a tunable of `resources/movement`, a shape of `resources/obstacles`, the byte layout of `MotionState`, or the course or the script of the run **on purpose** |
| The hash of the last state, and the hash over the state hashes of every 60th tick, of one race of four racers on the greybox course, for each tick rate | `PINNED` in `tests/race/test_race_determinism.gd` | When a task changes a rule of the movement or of the race, a tunable of `resources/movement`, a shape of `resources/obstacles`, the greybox course, one of the four recorded scripts of that race, or the byte layout of the state **on purpose** |
| The hash at the finish of each of the 14 recorded scripts, for each tick rate | `PINNED` in `tests/race/test_recorded_scripts.gd` | For the same reasons; a script that is recorded again changes its own two values |

**Re-pinning the free run.** (1) Every other suite of `tests/movement` passes, so the change does what was
intended. (2) `tools/dev/run_tests -- --filter=tests/movement/test_free_run` fails and prints, for each rate,
`expected <old> (String) but got <new> (String)`. (3) A second run prints the same new values: they must not
differ between two processes. (4) The new values go into `PINNED`, the run is green, and the evidence of the
task records the old values, the new values and the reason. If a tunable changed, the table of
`tests/data/test_movement_defaults.gd` and the `TD` entry of the tunable change in the same task.

**Re-pinning the run on a course** follows the same four steps with
`tools/dev/run_tests -- --filter=tests/movement/test_hazard_run`. The suite also requires that the run still
holds what it pins (minor hits, major hits and falls, a hit or fall of every hazard type, states inside each
recovery): a change after which one of them is missing needs another course or script, not only new values.
A change of a rule that leaves these pins as they are is no defect, but it shows that the pinned run does not
reach the rule: the rule then needs a test of its own (the safe placement after a head-on crash and after a
crash into a proxy beside the racer have theirs in `tests/movement/test_recovery.gd`).

**Re-pinning the race** follows the same four steps with
`tools/dev/run_tests -- --filter=tests/race/test_race_determinism` and
`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts`. A change of the course, of a tunable or
of a rule can also leave a recorded script unfit: its presses then come at the wrong places, the suite
reports hits, and no new pin repairs that. Such a script is recorded again with
`tools/dev/godot --headless -s res://tests/race/record_scripts.gd`. The tool writes the 14 files of
`resources/maps/greybox_scripts/` from its list of plans, plays each of them twice at both tick rates and
exits non-zero if a clean script is not clean or a recovery script does not finish. After it the pins of
both suites are taken anew, the ten-finish command of section 9.6 is run again, and the evidence of the task
records the old values, the new values and the reason. The pilot that presses the scripts
(`tests/race/recording_pilot.gd`) is a test tool: it knows every proxy of the course and reads the state of
its racer directly. It is not the AI of Phase 04 and is never part of a race that a player runs.

### 9.4 The data suites

`tests/data/test_movement_defaults.gd` and `tests/data/test_simulation_defaults.gd` each hold one table. A row
has the keys `property`, `value`, `file`, `clause`, `fragment` and `group`. The suite fails if the script default
or the value in the `.tres` file differs from `value` in type or value, if an exported property has no row, if
the data file does not write a value explicitly, if a property stands in another export group than its row
says, or if `fragment` does not stand word for word in `file` (runs of white space count as one space). A
citation can therefore not go stale unnoticed: a pack value cites the design pack, a plan value cites its `TD`
entry. To add a tunable: add the export, the line in the data file, the row, and the cited text in the same
task.

`tests/data/test_obstacle_data.gd` does the same for the five shapes of `resources/obstacles/`: each file
loads, has no problem, and has the id, the tags, the box and the schedule of its row in the tables of TD-031,
which the suite builds as text and looks for in `docs/TECHNICAL_PLAN.md`. It also checks each shape against
the tunables of the movement: a jump clears the low barricade, a slide passes under the overhead sign and a
standing racer does not, nothing but a lane change avoids the full blocker, and a jump at the base speed
crosses the gap. A change of a shape therefore changes its row of TD-031 in the same task, and the pins of
the run on a course (section 9.3).

`tests/data/test_course_data.gd` holds the table of the greybox course `resources/maps/greybox_course.tres`.
The lanes and the hard limit of the race time cite the design pack (`lane_width_m` 2.2 m against 01, five
lanes against MASTER, 110 s against 04); the id, the lengths, the gates, the start lanes and the countdown are
plan values and cite their row in the table of TD-033. The rows of hazards and the anchors are lists without
a row of their own: the suite writes them out as two lines (the number of rows and of proxies of each kind;
the positions and the lane of the anchors) and looks for both in TD-033. A change of the course therefore
changes TD-033 in the same task, and with it the pins of the race and, if a hazard moves, the recorded
scripts (section 9.3). The structure of the course and the safe option at every hazard are not checked here
but in `tests/race/test_race_course.gd` and `tests/race/test_course_safe_options.gd`.

### 9.5 The architecture suite

- **Layer table.** `LAYERS` in `tests/architecture/test_layer_rules.gd` gives every folder under `scripts/` its
  layer. It must equal the table of `docs/ARCHITECTURE.md` section 1.2 and the folder lists of its section 2.1,
  and every folder that exists under `scripts/` must be in it. A new folder needs all three entries in one task.
- **What the scans find** is listed in `docs/ARCHITECTURE.md` section 3.3 and decided in TD-030. The engine
  classes that simulation code may name are the allow-list `SIMULATION_ENGINE_CLASSES` in
  `tests/architecture/architecture_scan.gd`; a task that needs another one adds it there and records the reason
  in section 3.3 of the architecture.
- **Fixtures.** Each check is tried on a small tree, `tests/architecture/fixtures/<case>/scripts/<folder>/`,
  and `test_architecture_scan.gd` lists the expected findings with file and line. One `.gdignore` file in
  `fixtures/` keeps the engine and the hygiene suite away from them: a fixture is read as text and never
  compiled, so it may hold what no script of the project may. A new check gets a fixture that it must find and
  stays silent on the tree `clean`.
- **Interfaces.** `test_interface_document.gd` compares each `gdscript` block of `docs/ARCHITECTURE.md`
  section 4 whose class exists with the script of that class: every declaration of the block must be in the
  script, and every public declaration of the script and its constructor must be in the block, as the same
  text (line breaks inside a declaration and comments are not compared). A task that adds a public function
  to such a class copies its signature into the block. A task that implements a class that section 4 only
  proposes replaces the block, marks it "Implemented by task ..." and adds the class to `IMPLEMENTED` in the
  suite.

### 9.6 The race tools

Three scripts in `tests/race` are tools, not suites: each `extends SceneTree`, is started with
`tools/dev/godot --headless -s <script>`, and is not part of the default run. The hygiene suite loads them
like every script, so a tool that no longer compiles fails the default run; what a tool does is shown only
by running it. Their outputs of 2026-12-24 are in RS sections 5.2 to 5.5.

| Tool | Command | Result |
|---|---|---|
| The ten clean finishes, the headless half of gate criterion G1 (`docs/plans/PHASE_01.md` sections 4.1 and 4.4) | `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file>`, for example `--out=res://development/autonomy/evidence/<task-id>/finish_runs.jsonl`; optional `--rate=<ticks per second>` (default: the rate of `resources/movement/simulation_config.tres`) and `--speed=<m/s>` (runs the scripts at another base speed than the recorded one, which shows the answer to races that are not clean) | The ten clean scripts one after another in one process, each race twice. One `FINISH_RUN <json>` line per race, also written to the file, then `FINISH_RUNS_SUMMARY races=10 clean=<n> not_clean=<n> ...`. **Exit code 0 only if all ten are clean**, 1 if one is not, 2 for wrong arguments or a file that cannot be written. `--out` is required, because every task that runs the tool keeps its own log |
| Step and replay cost | `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=<file>`; optional `--runs=<n>` (default 5) | `STEP_COST` lines (microseconds per `RaceSimulation.step`, median of the runs, for one racer, four scripted racers and four racers without input at 60 and at 120 ticks per second), `REPLAY_COST` lines (a `restore` and a `restore` with a replay of `max_replay_ticks` ticks, over about 200 snapshots of a race) and how a race of four without input ends. Exit code 1 if a replay ends in another hash than the first run, 2 for wrong arguments. **The numbers are headless editor-binary numbers, not frame times**: nothing is drawn and no frame is made, and they are never compared with a frame budget |
| Recording the input scripts | `tools/dev/godot --headless -s res://tests/race/record_scripts.gd` | Rewrites the 14 files of `resources/maps/greybox_scripts/` (section 9.3, "Re-pinning the race"). Run it only when the course, a tunable or a rule changes on purpose |

A log line of the ten-finish command holds `script`, `course`, `seed`, `tick_rate`, `base_speed_mps`,
`start_tick`, `finish_tick`, `finish_fraction`, `race_seconds`, `checkpoints`, `hits`, `falls`, `recoveries`,
`stalled_ticks`, `overlap_ticks`, `engine_errors`, `hash_samples`, `final_hash`, `samples_hash`,
`hashes_equal`, `problems` and `clean`. The verdict is the one of `CleanFinishChecker` (`scripts/race`),
the class that the later tasks of Phase 01 are to reuse for the rendered race; a line is clean only if
`problems` is empty. `finish_tick` counts from tick 0, the first tick of the countdown (TD-033).

**The time of the default run.** The race suites take about 22 of its 48 seconds, most of it in the races
over the whole course: `test_recorded_scripts.gd` runs each of the ten clean scripts twice at both rates,
`test_race_determinism.gd` a race of four twice at both rates, and `test_course_safe_options.gd` about 420
short runs. The split between the suites was not measured. If a later task needs the time, save it here
first, in this order, and keep what each test proves: (1) the second run of a clean script needs its state
hashes only, not a second checker; (2) `SHARED_SECONDS` of `test_race_simulation.gd`, the length of the race
of four that is compared with four solo runs; (3) the test
`test_slow_racers_without_input_meet_the_limit_of_the_data_file`, which steps 110 s of race time and costs
about 1.5 s (RS section 5.6), can move behind an argument once the limit is shown elsewhere. Never shorten a
run by pinning fewer rates: both rates stay until the tick rate is decided (TD-002).
