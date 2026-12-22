# Handover: 00-executable-baseline

`<EV>` = `development/autonomy/evidence/00-executable-baseline`.

## Goal

Test entry point `tests/run_all.gd` with an in-repo harness, the engineering boot scene as main scene, the additive
`project.godot` changes (main scene TD-021, TD-010, TD-012), preservation tests, `docs/TESTING_GUIDE.md`, evidence.

## State at the end of session 4 (2026-12-22): COMPLETE, confirmed on the unchanged tree

Session 3 finished the work and returned partial only because of the supervisor's wrap-up message. Session 4
read the deliverable, repeated every acceptance command and returned status complete. It edited two files only:
`<EV>/COMMANDS.md` (a note in the introduction, row 10 of the section table, the new section 10) and this file.
No script, scene, test, project setting, decision or guide was changed.

Commands of session 4 and their outcomes (outputs in `<EV>/COMMANDS.md` section 10):

- `tools/dev/import`: exit 0, no error text (twice: at the start and as closing check).
- `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=8 tests=70 failed=0` (twice; the closing run:
  `TESTS_DURATION run_msec=477 since_engine_start_msec=655`).
- `git diff --numstat d8ccdcf -- <six original files>`: `7 0 project.godot` only; `git diff d8ccdcf -- project.godot`:
  the seven added lines, blob `708ea89` before and after the imports; the diff of the five other files: no output.
- `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail`: exit 1,
  `TESTS_SUMMARY suites=9 tests=74 failed=3`, the failure lines name `fixture_failing.gd`.
- `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors`: exit 1,
  `TESTS_SUMMARY suites=10 tests=71 failed=2`.
- `tools/dev/run_tests -- --filter=test_user_args`: exit 0, `TESTS_SUMMARY suites=1 tests=11 failed=0`.
- `tools/dev/godot --headless -- --smoke-frames=120`: exit 0, `BOOT_OK ... display=headless`.
- `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120`: exit 0,
  `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 ...`.
- `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://<EV>/boot_1080p.png`:
  exit 0, `BOOT_OK ... capture_size=1920x1080`. The file was written again and is byte-identical to the capture of
  session 3 (`capture_check.gd`: 55715 bytes, the same SHA-256). Opened and described again.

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
- Evidence in `<EV>`: `COMMANDS.md` (sections 1 to 10; the criterion to evidence table is section 9.5),
  `run_tests.log`, `self_test_fail.log`, `boot_headless.log`, `boot_rendered.log` (outputs of session 3),
  `boot_1080p.png` (1920x1080), `boot_720p.png`, seven evidence scripts, two nested probe projects.

## Open points (reported in the final output; none blocks the task)

- `docs/ARCHITECTURE.md` is outside the write scope of this task, although its section 6 asks the building task
  to update it: section 5 still says "not implemented" for "Test harness" and "Boot scene" (and its first
  paragraph says that every module is not implemented), section 1.1 says `tests/`, `scripts/` and `scenes/` do
  not exist, section 1.2 does not list `scripts/boot/user_args.gd`, section 2.3 says every row is not
  implemented. A follow-up documentation task was proposed in the structured output.
- Unverified: a save of `project.godot` from the editor's own window (A-035); an ultrawide window (A-036); a
  test run on a checkout without a `.godot/` folder (observed in a nested probe project only); the boot scene
  with another renderer or driver, and in an exported build.
- Known limit of the harness, by design: a test that blocks without `await` cannot be interrupted; its overrun
  is reported when it returns (`tests/harness/fixtures/fixture_slow_sync.gd`), and the supervisor's 30 minutes
  are the backstop (`docs/TESTING_GUIDE.md` section 5, rule 5).
- Workers cannot delete files: the probe projects and `settings_order_check.godot` stay as evidence.

## Exact state at the supervisor's checkpoint (session 4, context at 65 %)

Every command of the list above has run and is logged in `<EV>/COMMANDS.md` section 10, including the closing
checks (10.9: import exit 0; tests exit 0 with `suites=8 tests=70 failed=0`; numstat `7 0 project.godot`). After
those closing checks only `<EV>/COMMANDS.md` and this file were edited; no test reads either. Nothing is half
done: no file is open for a further edit. The only step left in session 4 was to return the structured output
with status complete.

## Next action

None for this task. If a further session is started all the same: run `tools/dev/import`, then
`tools/dev/run_tests` (expect exit 0 and `TESTS_SUMMARY suites=8 tests=70 failed=0`), then
`git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
(expect the single line `7 0 project.godot`), and return status complete without any edit. The follow-up task
for `docs/ARCHITECTURE.md` (open points above) is proposed in the structured output of session 4.

If the supervisor's own checks or the independent review report a finding: read it, compare with
`<EV>/COMMANDS.md` sections 9 and 10 and `<EV>/run_tests.log`, and change only what the finding names. Run
`tools/dev/import` and then `tools/dev/run_tests` after any change.
