# Handover: 00-executable-baseline

## Goal

Test entry point `tests/run_all.gd` with an in-repo harness, the engineering boot scene as main scene, the additive
`project.godot` changes (main scene, TD-010, TD-012), preservation tests, `docs/TESTING_GUIDE.md`, evidence.

## Session 3 (2026-12-22), in progress: read this block first

Done and logged in session 3 (outputs are in the tool results of the session and in the log files):

- `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, `TESTS_SUMMARY suites=7 tests=67 failed=0`
  (`<EV>/run_tests.log` written; rewrite it from the final run).
- `-- --self-test-fail`: exit 1, `suites=8 tests=71 failed=3` (`<EV>/self_test_fail.log` written, final).
- `-- --self-test-errors`: exit 1, `suites=9 tests=68 failed=2` (script error fails its test; the parse-error
  suite is a load failure). `-- --filter=test_user_args`: exit 0, `suites=1 tests=11 failed=0`.
  `-- --filter=no_test_has_this_name`: exit 1, `no test was selected`. `-- --bogus`: exit 1,
  `TEST_FAIL <run>::<arguments> -- unknown argument: --bogus`. All four go into `COMMANDS.md` section 8.
- Boot runs with the FIRST version of the result line (all exit 0, `BOOT_OK`): headless
  `root=64x64 viewport=3x3 canvas=1920x1920 canvas_scale=0.0333`; capture wrapper at 1920x1080 and
  `tools/dev/godot --resolution 1920x1080`: `root=1920x1080 viewport=1920x1080 canvas=1920x1080
  canvas_scale=1.0000`; `tools/dev/godot -- --smoke-frames=120` (no size): `root=1920x1080`;
  `--resolution 1280x720`: `root=1280x720 viewport=854x480 canvas=1920x1080 canvas_scale=0.6667`.
  The rendered runs opened a window (desktop unlocked). `boot_1080p.png` was opened: dark background, "Fourward",
  amber "ENGINEERING PLACEHOLDER", the note line, engine, renderer and display lines.
- **Finding:** `get_viewport().get_texture().get_size()` of the root viewport is the pixel size multiplied by
  the stretch scale and rounded up (854x480 for a 1280x720 window, 3x3 headless), so the field `viewport=` was
  misleading. **`scripts/boot/boot.gd` was changed**: the field `viewport=` is gone; a saved capture now reports
  `capture=<path> capture_size=<W>x<H>` from the saved image. `tests/boot/test_boot_scene.gd` checks `canvas=`,
  `canvas_scale=` and the absence of `capture_size=` without a capture.

After that change, all done again with the final `boot.gd` (every run exit 0 unless stated):

- `tools/dev/run_tests`: `suites=7 tests=67 failed=0` (`run_msec=464 since_engine_start_msec=643`).
- Headless boot: `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64
  canvas=1920x1920 canvas_scale=0.0333 capture=none` (`boot_headless.log` rewritten, final).
- Capture wrapper at 1920x1080: `root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=<path>
  capture_size=1920x1080`; `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120`: same values,
  `capture=none` (`boot_rendered.log` rewritten, final; `boot_1080p.png` rewritten and opened again).
- `tools/dev/godot -- --smoke-frames=120` (no size): `root=1920x1080 canvas=1920x1080 canvas_scale=1.0000`.
- Capture wrapper at 1280x720 into `<EV>/boot_720p.png`: `root=1280x720 canvas=1920x1080 canvas_scale=0.6667
  capture_size=1280x720`; opened: same layout, scaled.
- `tools/dev/godot --headless -- --bogus`: exit 1, `BOOT_FAILED unknown argument: --bogus`.
  `tools/dev/godot --headless -- --smoke-frames=5 --capture=res://.../headless_capture_is_skipped.png`: exit 0,
  `capture=skipped-headless`, no file written.
- `<EV>/capture_check.gd` (new): `boot_1080p.png` 1920x1080, 55715 bytes, corners `#0e1015`, 97.81 % background,
  light/grey/amber text pixels 17762/10457/6858, box 482..1436 x 350..761; `boot_720p.png` 1280x720, box
  321..958 x 234..508; `CAPTURE_CHECK_OK files=2`.
- `<EV>/coroutine_release_probe.gd` (new; first version logged script errors of its own, corrected): a waiting
  coroutine holds no reference to its RefCounted object; dropping the last reference frees the object at once,
  the coroutine never resumes, the engine logs nothing (`engine_errors_logged=0`). This is A-039.
- `settings_order_check.gd` and `original_files_probe.gd` re-run: same values as in session 2 (project.godot
  883 bytes, `identical=true`). `git diff d8ccdcf -- project.godot`: 7 added lines, 0 removed
  (`git diff --numstat`: `7 0`). The diff of the five other original files is empty.

**Remaining:** next actions 3 (assumption rows A-035 to A-040; A-040 = the `ViewportTexture.get_size()` finding),
4 (`docs/TESTING_GUIDE.md`), 5 (`COMMANDS.md` sections 5 to 8), 6 (status row), 7 (final import, tests,
`git diff -- project.godot`, rewrite `run_tests.log` from the final run).

## State at the end of session 2 (2026-12-22): PARTIAL, test check green

Last command of the session: `tools/dev/run_tests`, exit 0, complete output after the engine banner:

```
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=469 since_engine_start_msec=648
TESTS_INFO passed=67 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=7 tests=67 failed=0
```

`tools/dev/import` last ran before `tests/project/` and `tests/hygiene/` were written (exit 0 then); their `.uid`
files appear with the next import.

**All code of the task is written and passes** (do not rewrite it; read a file only if a run fails):

- Harness `tests/harness/` (`runner.gd`, `suite.gd`, `report.gd`, `case_record.gd`, `engine_error_capture.gd`),
  entry `tests/run_all.gd` (starts after the first process frame; arguments `--filter=<text>`,
  `--self-test-fail`, `--self-test-errors`; an unknown argument fails the run).
- Fixtures `tests/harness/fixtures/` (passing, failing, async, timeout, slow_sync, no_check, skip, late_check,
  engine_error, not_a_suite, no_tests, script_error, `broken/fixture_parse_error.gd` with `.gdignore`, tree
  `discovery/`).
- Suites: `tests/harness/test_runner.gd` (23), `tests/harness/test_suite_checks.gd` (8),
  `tests/boot/test_user_args.gd` (11), `tests/boot/test_boot_scene.gd` (10),
  `tests/project/test_project_settings.gd` (5), `tests/project/test_original_files.gd` (3),
  `tests/hygiene/test_scripts.gd` (7).
- `scripts/boot/boot.gd`, `scripts/boot/user_args.gd`, `scenes/boot/boot.tscn` (written by
  `<EV>/build_boot_scene.gd`; `<EV>` = `development/autonomy/evidence/00-executable-baseline`).
- `project.godot`: the three additions are applied.
- `docs/TECHNICAL_PLAN.md`: TD-021 (main scene, boot arguments), TD-022 (harness: binding by path, failure
  rules), TD-023 (hygiene suite, tab = 4 columns), TD-024 (every added setting named by a `TD` entry) are
  appended after TD-020. They cite A-035, A-037, A-038 and `COMMANDS.md` sections 5 and 6, **which do not
  exist yet** (next action 3 and 5).

**NEVER RUN YET: the boot scene as a stand-alone program** (only embedded in tests), `-- --self-test-fail`,
`-- --self-test-errors`, `-- --filter=<text>`. A first stand-alone run may show a defect in `boot.gd`.

## Next action (in this order)

1. `tools/dev/import`, then `tools/dev/run_tests`: both must exit 0. Write the complete test output and the
   `TESTS_DURATION` line (time under 60 s) into `<EV>/run_tests.log`.
2. Logged runs, each output written to its file at once with the Write tool (exact command, exit status,
   real output):
   - `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` -> `<EV>/self_test_fail.log`
     (must exit non-zero; lines `TEST_FAIL res://tests/harness/fixtures/fixture_failing.gd::...`; one engine
     `ERROR:` block from `push_error` is intended there).
   - `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors` (non-zero; shows a real
     script error and a real parse error as failures) and `tools/dev/run_tests -- --filter=test_user_args`
     -> `COMMANDS.md`.
   - `tools/dev/godot --headless -- --smoke-frames=120` -> `<EV>/boot_headless.log` (exit 0, a `BOOT_OK` line,
     no `ERROR:` line).
   - `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png`
     and `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` -> `<EV>/boot_rendered.log`; open
     `boot_1080p.png` with the Read tool, confirm 1920x1080 (the `BOOT_OK` line prints `viewport=`) and describe
     it. For A-026 also `tools/dev/godot -- --smoke-frames=120` and
     `tools/dev/godot --resolution 1280x720 -- --smoke-frames=120` (read `root=`, `canvas=`, `canvas_scale=`).
     If a rendered run cannot open a window: record the output, status blocked, kind hardware; never a
     headless stand-in.
   - A wrong argument: `tools/dev/godot --headless -- --bogus` (expect `BOOT_FAILED unknown argument: --bogus`,
     exit 1) -> `COMMANDS.md`.
3. `docs/TECHNICAL_PLAN.md`, assumptions table: append rows A-035 (supersedes A-018: `tools/dev/import` leaves
   `project.godot` unchanged and `ProjectSettings.save_custom` writes a byte-identical file, see the outputs
   below; an editor save from the GUI stays unverified), A-036 (supersedes A-026, from the rendered runs),
   A-037 (supersedes A-031: autoload observations of `COMMANDS.md` section 2), A-038 (supersedes A-033:
   `class_name` observations); the four old rows gain only "superseded by A-03x". Add one more row for the
   finding of session 2: releasing a `RefCounted` suite object cancels its waiting coroutines without a trace
   (found by the failing late-check self-test; the runner now keeps suite objects until the suite is over).
4. `docs/TESTING_GUIDE.md` (commands actually run; how to add a suite; rules: deterministic and seeded, step
   logic directly, time budgets, no `assert()` or `push_error()` for failures, output markers; autoload and
   `class_name` behaviour under `-s`; import before tests; the harness behaviour listed below; boot arguments).
5. `<EV>/COMMANDS.md`: replace the "status of this file" note; add section 5 (project settings: the diffs and
   the `settings_order_check` output below), section 6 (boot scene: build output below, boot runs), section 7
   (hashes: probe output below), section 8 (test runs, including the two instructive failures of session 2:
   the late-check self-test and the 38 lines over 100 columns), then the final
   `git diff d8ccdcf -- project.godot` and
   `git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` (must be empty)
   and a final `tools/dev/import` followed by `git diff -- project.godot` (unchanged).
6. One row for this task in the `Phase 00 task log` of `docs/DEVELOPMENT_STATUS.md`.
7. Final `tools/dev/import` and `tools/dev/run_tests`; return the structured output.

## Outputs of session 2 to copy into `COMMANDS.md` (real, unedited)

`git diff -- project.godot` after `tools/dev/import` (exit 0):

```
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

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/settings_order_check.gd`
(exit 0):

```
SETTINGS_ORDER save_custom=OK
SETTINGS_ORDER project_godot bytes=883 sha256=3eb35ca14dd42394f2cecf48e2490d40cf20ba44c52b4cb199368a55ac14d4e1
SETTINGS_ORDER engine_written bytes=883 sha256=3eb35ca14dd42394f2cecf48e2490d40cf20ba44c52b4cb199368a55ac14d4e1
SETTINGS_ORDER lines project_godot=45 engine_written=45 differing=0 identical=true
```

`git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` before
the edit: exit 0, no output. `git ls-tree -l d8ccdcf -- <the six files>`: sizes 33 (`.editorconfig`), 995
(`icon.svg`), 1117 (`icon.svg.import`), 260 (`new_script.gd`), 20 (`new_script.gd.uid`), 723 (`project.godot`).

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/original_files_probe.gd`
(exit 0, before the edit of `project.godot`):

```
ORIGINAL_FILE path=res://icon.svg exists=true bytes=995 carriage_returns=0 sha256=6c80384360a5b269d1054bfb27241258154e2cc8167c522016fdc1820e84e0f8
ORIGINAL_FILE path=res://icon.svg.import exists=true bytes=1117 carriage_returns=0 sha256=1e3a0fe17aca4674a45b853cca30ce3afc527846a60593a990984ea42c1754da
ORIGINAL_FILE path=res://new_script.gd exists=true bytes=260 carriage_returns=0 sha256=63cbf485c8ff1d37fe1b2437b6de65b418314a6b7254c8145bfe34dd7b0c7359
ORIGINAL_FILE path=res://new_script.gd.uid exists=true bytes=20 carriage_returns=0 sha256=3eeeec56293f892f1f27c18618dde15de11d2bb48a46b378afa3315a4cd7d150
ORIGINAL_FILE path=res://.editorconfig exists=true bytes=33 carriage_returns=0 sha256=3b2c749c8a940905a08f727d8be9017c9568a12421c0aee7e37e9543b3751b1b
ORIGINAL_FILE path=res://project.godot exists=true bytes=723 carriage_returns=0 sha256=6876d6afe4b871ab2465237715e667c80d7003e981baca864eace9e4f85ea9b7
ORIGINAL_FILES_PROBE_DONE
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/build_boot_scene.gd`
(exit 0; second version of the script. The first version called `set_anchors_and_offsets_preset()` and the
engine saved `anchors_preset = 0` and no grow direction, which an editor save would rewrite):

```
BUILD_BOOT_SCENE layout Boot: [3, 15, 1.0, 1.0, 2, 2]
BUILD_BOOT_SCENE layout Background: [1, 15, 1.0, 1.0, 2, 2]
BUILD_BOOT_SCENE layout Center: [1, 15, 1.0, 1.0, 2, 2]
BUILD_BOOT_SCENE_OK path=res://scenes/boot/boot.tscn nodes=10 bytes=2500 sha256=fdbcdb4e56555f493342ee4d037624b8c3fc966918dc1acc8d137ee5f92efa46
```

The scene header is `[gd_scene format=3]`: the saver wrote no `uid=` in a `-s` run, and the script reference has
a path only.

Two instructive failing runs of `tools/dev/run_tests` in session 2 (both exit 1, both fixed):

- `TEST_FAIL res://tests/harness/test_runner.gd::test_a_check_after_the_test_is_over_fails_the_run -- failed:
  expected <1> (int) but got <0> (int)` (summary `suites=2 tests=30 failed=1`). Cause: the runner released the
  suite object when the test returned, and the engine then cancels the waiting coroutines of that object
  silently. Fix: `runner.gd` keeps the objects of finished tests until the suite is over plus `drain_frames`.
- `TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns`
  with 38 findings (summary `suites=7 tests=67 failed=1`), for example
  `res://tests/harness/suite.gd:73 has 107 columns (limit 100, a tab counts as 4)`. All 38 lines were wrapped.

## Harness behaviour as implemented (for `docs/TESTING_GUIDE.md`)

- Suites: `tests/<area>/test_*.gd`, one level below `tests/`, sorted; folders with `.gdignore` are not searched.
  Harness files other than suites must not start with `test_`. A suite starts with
  `extends "res://tests/harness/suite.gd"`; game classes are used by `class_name` (import first).
- One fresh suite object per test: `set_up()`, the test, `tear_down()`; each may use `await`. Tests run in the
  order of the source file. Checks: `check`, `check_eq` (strict about types; String and StringName count as
  one), `check_ne`, `check_near`, `check_null`, `check_not_null`, `check_contains`, `fail`, `skip`,
  `take_engine_errors`, `wait_frames`, `scene_tree`, `get_timeout_msec` (default 5000).
- A test fails if: a check fails; it makes no check (and is not skipped); it is not finished within its limit or
  took longer; the engine logged an error during it that the test did not take with `take_engine_errors()`; a
  check arrived after it was over (missing `await`) before its suite objects were released.
- After a time-out the runner only stops waiting (the engine cannot cancel a coroutine); `tear_down()` does not
  run then; what the abandoned test reports later is ignored.
- A suite fails to load (one failure) if: file missing; the engine logged an error during its load; not a
  GDScript; cannot be instantiated; does not extend `suite.gd`; has no `test_` method.
- An engine error outside tests, or no selected test, fails the run.
- Lines: `TEST_FAIL <suite>::<test> -- <text>` (first failure of a test), `TEST_FAIL_MORE` (further failures of
  the same test), `TEST_SKIP`, `TEST_SUITE <path> tests= failed= skipped=`, `TESTS_DURATION run_msec=
  since_engine_start_msec=`, `TESTS_INFO passed= skipped= engine_warnings= filter=`, last line
  `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>`. Exit 0 only if failed is 0 and at least one test ran.
- Boot lines: `BOOT_OK frames= drawn= display= driver= method= root=WxH viewport=WxH canvas=WxH canvas_scale=
  capture=<none|skipped-headless|path>`; `BOOT_FAILED <reasons joined by "; ">` with exit code 1.

## Facts found by the probes (evidence: `COMMANDS.md` sections 2 and 3, session 1)

- Autoload under `-s`: instantiated before `_initialize()`; usable by name from scripts loaded at run time; NOT
  from the `-s` entry script itself (`Compile Error: Identifier not found`, exit 1).
- `class_name` under `-s`: resolves only for classes in the cache that `tools/dev/import` writes. A class added
  after the last import is unknown; a `-s` run never rescans. A `class_name` script that uses its own name in
  an expression does not compile with a stale cache, even when loaded by path (type hints are fine).
- `--import` does not compile scripts: a parse error in a scanned folder is not reported by the import check.
- `can_instantiate()` was true for a script whose dependency failed to compile: logged errors are the signal.
- `Logger` + `OS.add_logger` receives warnings (type 1), engine errors (0), script errors (2) synchronously.

## Open problems

- `docs/ARCHITECTURE.md` is outside the write scope: section 5 (state of "Test harness" and "Boot scene") and
  section 1.2 (`scripts/boot` now also holds the shared `UserArgs` utility) cannot be updated by this task.
  Report it in the final output and propose a documentation follow-up.
- Workers cannot delete files. Nothing needs deleting; the probe projects stay as evidence.
- Privacy: nothing written contains user names, profile paths, machine names or e-mail addresses. Keep it so.
