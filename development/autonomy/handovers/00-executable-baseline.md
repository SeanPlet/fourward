# Handover: 00-executable-baseline

## Goal

Test entry point `tests/run_all.gd` with an in-repo harness, the engineering boot scene as main scene, the additive
`project.godot` changes (main scene, TD-010, TD-012), preservation tests, `docs/TESTING_GUIDE.md`, evidence.

## State at the end of session 1 (2026-12-22): PARTIAL, test check green

**Exists and works** (`tools/dev/import` exit 0; `tools/dev/run_tests` exit 0 with
`TESTS_SUMMARY suites=1 tests=8 failed=0`, `TESTS_DURATION run_msec=12 since_engine_start_msec=188`):

- `tests/run_all.gd`: entry point; arguments `--filter=<text>`, `--self-test-fail`, `--self-test-errors`; an
  unknown argument fails the run. **The fixture files it names do not exist yet** (see next action 1).
- `tests/harness/case_record.gd`, `engine_error_capture.gd` (extends `Logger`), `report.gd`, `suite.gd` (base
  class: `check`, `check_eq`, `check_ne`, `check_near`, `check_null`, `check_not_null`, `check_contains`, `fail`,
  `skip`, `take_engine_errors`, `wait_frames`, `scene_tree`, `set_up`, `tear_down`, `get_timeout_msec`),
  `runner.gd` (`discover()`, `run(paths)`, `filter`, `quiet`, `lines`, `drain_frames`, `capture`).
- `tests/harness/test_suite_checks.gd`: 8 passing self-tests of the check functions.
- `scripts/boot/user_args.gd` (`class_name UserArgs`; shared argument utility of TD-014 item 3; preloaded by
  path from `tests/run_all.gd`). The import registered the global class `UserArgs`.
- Evidence: `COMMANDS.md` sections 1 to 4 (baseline diff, probe projects, behaviour probe, first harness runs);
  `probe_project/`, `probe_project_broken/`, `harness_behaviour_probe.gd`, `parse_error_fixture.gd`.

**Not done:** fixtures and the other self-test suites, boot scene and script, `project.godot` (still unchanged:
no main scene, no TD-010 and TD-012 keys), suites `tests/project/`, `tests/boot/`, `tests/hygiene/`, the logged
runs (`run_tests.log`, `self_test_fail.log`, `boot_headless.log`, `boot_rendered.log`, `boot_1080p.png`),
`docs/TESTING_GUIDE.md`, the appends to `docs/TECHNICAL_PLAN.md`, the row in `docs/DEVELOPMENT_STATUS.md`.

## Facts found by the probes (evidence: `COMMANDS.md` sections 2 and 3)

- Autoload under `-s`: instantiated before `_initialize()`; usable by name from scripts loaded at run time; NOT
  from the `-s` entry script itself (`Compile Error: Identifier not found`, exit 1).
- `class_name` under `-s`: resolves only for classes in the cache that `tools/dev/import` writes. A class added
  after the last import is unknown; a `-s` run never rescans. A `class_name` script that uses its own name in
  an expression does not compile with a stale cache, even when loaded by path (type hints are fine).
- `--import` does not compile scripts: a parse error in a scanned folder is not reported by the import check.
- `can_instantiate()` was true for a script whose dependency failed to compile: logged errors are the signal.
- `Logger` + `OS.add_logger` receives warnings (type 1), engine errors (0), script errors (2) synchronously.
- `str(3.0)` is `3.0` in this engine (failure texts show `<3.0> (float)`).

## Harness behaviour as implemented (document it in `docs/TESTING_GUIDE.md`)

- Suites: `tests/<area>/test_*.gd`, one level below `tests/`, sorted; folders with `.gdignore` are not searched.
  Harness files must not start with `test_`. A suite starts with `extends "res://tests/harness/suite.gd"`.
- One fresh suite instance per test: `set_up()`, the test, `tear_down()`; each may use `await`. Tests run in
  the order of the source file.
- A test fails if: a check fails; it makes no check (and is not skipped); it is not finished within
  `get_timeout_msec()` (default 5000) or took longer; the engine logged an error during it that the test did not
  take with `take_engine_errors()`; a check arrived after it was over (missing `await`).
- A suite fails to load (one failure) if: file missing; the engine logged an error during its load; not a
  GDScript; cannot be instantiated; does not extend `suite.gd`; has no `test_` method.
- An engine error outside tests, or no selected test, fails the run.
- Lines: `TEST_FAIL <suite>::<test> -- <text>` (first failure of a test), `TEST_FAIL_MORE` (further failures of
  the same test), `TEST_SKIP`, `TEST_SUITE <path> tests= failed= skipped=`, `TESTS_DURATION run_msec=
  since_engine_start_msec=`, `TESTS_INFO passed= skipped= engine_warnings= filter=`, last line
  `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>`. Exit 0 only if failed is 0 and at least one test ran.

## Next action (in this order)

1. Fixtures in `tests/harness/fixtures/` (each `extends "res://tests/harness/suite.gd"`): `fixture_passing.gd`,
   `fixture_failing.gd` (used by `--self-test-fail`: a failed check and a `push_error`), `fixture_async.gd`
   (awaits frames, then checks), `fixture_timeout.gd` (`get_timeout_msec()` returns 40; awaits
   `scene_tree().create_timer(3600.0).timeout`), `fixture_slow_sync.gd` (limit 1 ms, busy loop 3 ms),
   `fixture_no_check.gd`, `fixture_skip.gd`, `fixture_late_check.gd` (a coroutine called without `await` that
   checks one frame later), `fixture_engine_error.gd` (calls `_capture.record(...)` with a synthetic error, so
   nothing is printed), `fixture_not_a_suite.gd` (extends `RefCounted` only), `fixture_script_error.gd` (run-time
   error; only with `--self-test-errors`), `broken/fixture_parse_error.gd` plus an empty `broken/.gdignore`.
2. Self-test suite `tests/harness/test_runner.gd`: quiet nested `Runner` runs on the fixtures (pass, fail, async,
   time-out, slow sync, no check, skip, late check with `drain_frames = 2`, synthetic engine error, not a suite,
   missing file, filter that selects one test, filter that selects nothing, `discover()` result, summary line
   format and `exit_code()`). Suite `tests/boot/test_user_args.gd` for `UserArgs`.
3. Boot: `scripts/boot/boot.gd` (extends `Control`; `var user_args: UserArgs = null` and
   `var quit_when_finished: bool = true` set by tests before the node enters the tree; `advance_one_frame()`
   called by `_process`; `signal run_finished(exit_code: int, report_line: String)`; `--smoke-frames=<n>` prints
   `BOOT_OK frames= display= driver= method= root=WxH canvas=WxH canvas_scale= capture=` and quits 0;
   `--capture=<res://...png>` needs `--smoke-frames`, is skipped when `DisplayServer.get_name() == "headless"`,
   else `await RenderingServer.frame_post_draw` then `get_viewport().get_texture().get_image().save_png()`; a
   failed capture or an unknown or invalid argument prints `BOOT_ERROR ...` and quits non-zero; no argument:
   `set_process(false)`, stays open). Scene `scenes/boot/boot.tscn`: full-rect `Control` root with the script, a
   dark `ColorRect`, a centred `VBoxContainer` with labels: project name, "ENGINEERING PLACEHOLDER", a line saying
   it is not production UI and not the splash screen, engine version, renderer (method and driver), display and
   sizes. Build the scene file with an evidence script (`PackedScene.pack` + `ResourceSaver.save`) so the format
   and uid are the engine's own; check those two APIs in `.godot/engine_docs/doc/classes/` first.
4. `project.godot` additions only: `run/main_scene="res://scenes/boot/boot.tscn"` directly after `config/name`;
   new section `[debug]` with `gdscript/warnings/untyped_declaration=2` between `[application]` and `[display]`;
   `window/size/viewport_width=1920` then `window/size/viewport_height=1080` directly before
   `window/stretch/mode`. The expected file is `development/autonomy/evidence/00-technical-plan/settings_order_probe.godot`
   plus the main-scene line. Then `tools/dev/import`, `git diff -- project.godot`, `git diff d8ccdcf -- ...`
   (both logged), and a `ProjectSettings.save_custom` probe into the evidence folder to compare the order.
   All scripts already written are fully typed; re-run the tests after the setting is on.
5. Suites: `tests/project/` (ten original settings through `ProjectSettings`; the 37 original lines of
   `project.godot` still present in order; key whitelist = originals + decided additions, read with `ConfigFile`
   after checking its API; TD-010 and TD-012 values; `unused_parameter` still 1; no `autoload/` key; SHA-256 of
   `icon.svg`, `new_script.gd`, `icon.svg.import`, `new_script.gd.uid`, `.editorconfig` taken with a probe using
   `FileAccess.get_sha256` and sizes compared with `git cat-file -s d8ccdcf:<file>`; `new_script.gd` loads and
   `can_instantiate()`), `tests/boot/test_boot_scene.gd` (main-scene setting points to an existing scene; the
   scene instantiates; labels present; smoke path stepped with `advance_one_frame()`; capture skipped headless;
   no argument: nothing finishes), `tests/hygiene/test_scripts.gd` (every `.gd` under `scripts/`, `scenes/`,
   `tests/` outside `.gdignore` folders loads cleanly; no `@warning_ignore` of `untyped_declaration`; tabs only
   and at most 100 columns with a tab counted as 4; every declared `class_name` is in
   `ProjectSettings.get_global_class_list()` with the same path).
6. Logged runs: `tools/dev/run_tests` (store `run_tests.log`; under 60 s),
   `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` (`self_test_fail.log`, must exit
   non-zero and name the fixture), `-- --self-test-errors`, `-- --filter=<text>`,
   `tools/dev/godot --headless -- --smoke-frames=120` (`boot_headless.log`), the capture command of the task and
   `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` (`boot_rendered.log`, `boot_1080p.png`: open and
   describe it), plus for A-026 a rendered run without `--resolution` and one with `--resolution 1280x720`. If a
   rendered run cannot open a window: record the output, status blocked, kind hardware; never a headless stand-in.
7. `docs/TESTING_GUIDE.md`; append to `docs/TECHNICAL_PLAN.md` (new rows that supersede A-018, A-026, A-031, A-033
   with their evidence, the old rows gain only "superseded by ..."; new `TD` entries for the main-scene key and
   position, for the harness bound by path as an exception to TD-018 with the stale-cache reason, and for the
   hygiene checks); one row in the `Phase 00 task log` of `docs/DEVELOPMENT_STATUS.md`; finish `COMMANDS.md`
   (remove its "status of this file" note).

## Open problems

- `docs/ARCHITECTURE.md` is outside the write scope: section 5 (state of "Test harness" and "Boot scene") and
  section 1.2 (`scripts/boot` now also holds the shared `UserArgs` utility) cannot be updated by this task.
  Report it in the final output and propose a documentation follow-up.
- Workers cannot delete files. Nothing needs deleting so far; the probe projects stay as evidence.
- Privacy: nothing written contains user names, profile paths, machine names or e-mail addresses. Keep it so.
