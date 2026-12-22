# Handover: 00-executable-baseline

`<EV>` = `development/autonomy/evidence/00-executable-baseline`.

## Goal

Test entry point `tests/run_all.gd` with an in-repo harness, the engineering boot scene as main scene, the additive
`project.godot` changes (main scene TD-021, TD-010, TD-012), preservation tests, `docs/TESTING_GUIDE.md`, evidence.

## State at the end of session 3 (2026-12-22): ALL WORK DONE AND VERIFIED; returned with status partial

The supervisor sent its wrap-up message (context at 76 %) when the last confirming run had just finished, and
asked for status partial. **Nothing of the task is open.** Every acceptance criterion is met and logged; a fresh
session only has to confirm the state (see "Next action") and return status complete. Do not rewrite anything.

A confirming `tools/dev/run_tests` after the last documentation edit: exit 0,
`TESTS_SUMMARY suites=8 tests=70 failed=0` (`run_msec=476 since_engine_start_msec=653`).

Closing checks on the final tree, in this order (logged in `<EV>/COMMANDS.md` section 9):

- `tools/dev/import`: exit 0, no error text.
- `git diff d8ccdcf -- project.godot`: the hunk with seven added lines, same blob as before the import
  (`index e0ce206..708ea89`); `git diff --numstat d8ccdcf -- <six original files>`: `7 0 project.godot` only;
  `git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`: no output.
- `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=8 tests=70 failed=0`,
  `TESTS_DURATION run_msec=461 since_engine_start_msec=635`, no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` text.
  After this run only `docs/TESTING_GUIDE.md`, `docs/DEVELOPMENT_STATUS.md`, `<EV>/COMMANDS.md`,
  `<EV>/run_tests.log` and this file were edited; no test reads them.

## What exists

- Harness `tests/harness/` (`runner.gd`, `suite.gd`, `report.gd`, `case_record.gd`, `engine_error_capture.gd`),
  entry `tests/run_all.gd` (arguments `--filter=<text>`, `--self-test-fail`, `--self-test-errors`; an unknown
  argument fails the run), fixtures in `tests/harness/fixtures/`.
- Suites (8, 70 tests): `tests/boot/test_boot_scene.gd` (10), `tests/boot/test_user_args.gd` (11),
  `tests/harness/test_runner.gd` (23), `tests/harness/test_suite_checks.gd` (8),
  `tests/harness/test_template.gd` (3, the running template of the guide), `tests/hygiene/test_scripts.gd` (7),
  `tests/project/test_original_files.gd` (3), `tests/project/test_project_settings.gd` (5).
- `scenes/boot/boot.tscn`, `scripts/boot/boot.gd` (engineering placeholder), `scripts/boot/user_args.gd`
  (`UserArgs`). Result line: `BOOT_OK frames= drawn= display= driver= method= root=WxH canvas=WxH canvas_scale=
  capture=<none|skipped-headless|path capture_size=WxH>`; `BOOT_FAILED <reasons>` with exit code 1.
- `project.godot`: seven added lines (TD-021 `run/main_scene`; TD-012 `[debug]`
  `gdscript/warnings/untyped_declaration=2`; TD-010 `window/size/viewport_width=1920`, `viewport_height=1080`).
- `docs/TESTING_GUIDE.md` (new). `docs/TECHNICAL_PLAN.md`: TD-021 to TD-024 and A-035 to A-040 appended; A-018,
  A-026, A-031, A-033 carry "Superseded by". `docs/DEVELOPMENT_STATUS.md`: the row of this task, the date line,
  two summary cells and one "Where to look" line.
- Evidence in `<EV>`: `COMMANDS.md` (sections 1 to 9), `run_tests.log`, `self_test_fail.log` (exit 1,
  `suites=9 tests=74 failed=3`), `boot_headless.log`, `boot_rendered.log`, `boot_1080p.png` (1920x1080, opened
  and described, measured by `capture_check.gd`), `boot_720p.png`, seven evidence scripts, two nested probe
  projects.

## Findings of session 3 (all in `COMMANDS.md`)

- `ViewportTexture.get_size()` of the root viewport is not a pixel size while the canvas is stretched (854x480
  for a 1280x720 window, 3x3 headless). The boot line no longer prints it; a capture reports the size of the
  saved image (A-040).
- A-036 verified: no size argument gives a 1920x1080 window; 1280x720 shows the 1920x1080 canvas at 0.6667.
- A-039 verified by `coroutine_release_probe.gd`: dropping the last reference to a `RefCounted` object frees it
  at once; its waiting coroutine never resumes; the engine logs nothing.
- A failed `assert()` prints `SCRIPT ERROR: Assertion failed` and leaves its function (`assert_probe.gd`).

## Open points (reported in the final output)

- `docs/ARCHITECTURE.md` is outside the write scope of this task, although its section 6 asks the building task
  to update it: section 5 still says "not implemented" for "Test harness" and "Boot scene", section 1.1 says
  `tests/` does not exist, section 1.2 does not list `scripts/boot/user_args.gd`. A follow-up documentation task
  was proposed.
- Unverified: a save of `project.godot` from the editor's own window (A-035); an ultrawide window (A-036); a
  test run on a checkout without a `.godot/` folder (observed in a nested probe project only); the boot scene
  with another renderer or driver, and in an exported build.
- Workers cannot delete files: the probe projects and `settings_order_check.godot` stay as evidence.

## Next action (fresh session: confirm and return complete; about five commands, no edits expected)

1. `tools/dev/import` (expect exit 0, no error text).
2. `tools/dev/run_tests` (expect exit 0 and `TESTS_SUMMARY suites=8 tests=70 failed=0`).
3. `git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
   (expect the single line `7 0 project.godot`).
4. Check with Glob that the six evidence files exist in `<EV>`: `COMMANDS.md`, `run_tests.log`,
   `self_test_fail.log`, `boot_headless.log`, `boot_rendered.log`, `boot_1080p.png`.
5. If all four hold: return the structured output with status complete (criterion to evidence table:
   `<EV>/COMMANDS.md` section 9.5; open points: the section above). The rendered runs need no repetition; they
   are logged in `boot_rendered.log` and `COMMANDS.md` section 6.3. Only if a check fails: read its output and
   compare with `<EV>/run_tests.log` before changing anything.
