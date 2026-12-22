# REV-00-executable-baseline: reviewer commands and outcomes

Independent review of task `00-executable-baseline`, reviewed snapshot
`297de51098914f79cf4c42eeb799fe31ebf71320`, repository HEAD `4738bc3bf282` on `dev/fourward-autonomy`,
2026-12-22. Every command ran from the repository root, one per call. Outputs are quoted from the tool results;
"builder" is the worker of the reviewed task, `<EB>` its folder `development/autonomy/evidence/00-executable-baseline`.

The reviewer wrote three files in this folder (`COMMANDS.md`, `review_probe.gd`, `boot_1080p_review.png`) and, on
the supervisor's instruction, the handover `development/autonomy/handovers/REV-00-executable-baseline.md`.
No other file was changed.

## 1. Original project files

| Command | Exit | Outcome |
|---|---|---|
| `git diff d8ccdcf -- project.godot` | 0 | One hunk, seven added lines (`run/main_scene=...` after `config/name`; section `[debug]` with `gdscript/warnings/untyped_declaration=2`; `window/size/viewport_width=1920` and `window/size/viewport_height=1080` before `window/stretch/mode`), none removed; header `index e0ce206..708ea89 100644` |
| `git diff d8ccdcf -- icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` | 0 | No output |
| `git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig` | 0 | `7 0 project.godot` and no other line (run before the import and again after all runs below) |
| `tools/dev/import` | 0 | Only the blocks `first_scan_filesystem` and `loading_editor_layout`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` text |
| `git diff d8ccdcf -- project.godot` (after the import) | 0 | The same hunk with the same header `index e0ce206..708ea89`: the import left the file unchanged |
| `git ls-tree -l d8ccdcf -- <the six files>` | 0 | Blob sizes 33 (`.editorconfig`), 995 (`icon.svg`), 1117 (`icon.svg.import`), 260 (`new_script.gd`), 20 (`new_script.gd.uid`), 723 (`project.godot`) |

## 2. Tests

| Command | Exit | Outcome |
|---|---|---|
| `tools/dev/run_tests` | 0 | Eight `TEST_SUITE` lines, each `failed=0` (boot 10 and 11 tests, harness 23, 8 and 3, hygiene 7, project 3 and 5); `TESTS_DURATION run_msec=468 since_engine_start_msec=645`; `TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>`; last line `TESTS_SUMMARY suites=8 tests=70 failed=0`; no error marker |
| `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` | 1 | Three `TEST_FAIL` lines and one `TEST_FAIL_MORE` line name `res://tests/harness/fixtures/fixture_failing.gd`; one intended engine `ERROR:` block (`push_error` of the fixture); `TESTS_SUMMARY suites=9 tests=74 failed=3` |
| `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors` | 1 | `fixture_script_error.gd`: the script error fails its test; `broken/fixture_parse_error.gd`: `TEST_FAIL ...::<load> -- suite failed to load`; `TESTS_SUMMARY suites=10 tests=71 failed=2` |
| `tools/dev/run_tests -- --filter=test_user_args` | 0 | `TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0`; `TESTS_SUMMARY suites=1 tests=11 failed=0` |
| `tools/dev/run_tests -- --filter=no_test_has_this_name` | 1 | `TEST_FAIL <run>::<harness> -- no test was selected`; `TESTS_SUMMARY suites=0 tests=0 failed=1` |
| `tools/dev/run_tests -- --bogus` | 1 | `TEST_FAIL <run>::<arguments> -- unknown argument: --bogus`; `TESTS_SUMMARY suites=0 tests=0 failed=1` |

Each output equals the builder's stored output (`<EB>/run_tests.log`, `<EB>/self_test_fail.log`, `<EB>/COMMANDS.md`
sections 8 and 10) line for line, apart from the duration line.

## 3. Boot scene

| Command | Exit | Outcome |
|---|---|---|
| `tools/dev/godot --headless -- --smoke-frames=120` | 0 | `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none`; no error line |
| `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/REV-00-executable-baseline/boot_1080p_review.png` | 0 | Banner `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`; `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/REV-00-executable-baseline/boot_1080p_review.png capture_size=1920x1080`; no error line |
| `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | 0 | Same banner; `BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=none`; no error line |
| `tools/dev/godot --headless -- --bogus` | 1 | `BOOT_FAILED unknown argument: --bogus` |

The capture command is the one of the acceptance criterion with one difference: the capture path points into the
reviewer's folder, so that the builder's evidence file was not overwritten.

Images opened and looked at by the reviewer: `<EB>/boot_1080p.png`, `<EB>/boot_720p.png` and
`boot_1080p_review.png` of this folder. All three show a flat, very dark blue-grey background and a centred
column of six text lines and nothing else: "Fourward" (large, white), "ENGINEERING PLACEHOLDER" (amber capitals),
"Phase 00 boot scene. Not production UI, not the splash screen, no gameplay.", "Engine: Godot 4.8-stable (steam)",
"Renderer: forward_plus on d3d12", "Display server: Windows   Window: 1920 x 1080   2D canvas: 1920 x 1080"
(the 720p capture reads "Window: 1280 x 720"). No logo, button, panel, 3D content or game element.

## 4. Reviewer probe

`tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-executable-baseline/review_probe.gd`:
exit status 0. Output after the banner:

```
REVIEW_PROBE engine=4.8-stable (steam) debug/gdscript/warnings/untyped_declaration=2
ORIGINAL path=res://icon.svg bytes=995 carriage_returns=0 sha256=6c80384360a5b269d1054bfb27241258154e2cc8167c522016fdc1820e84e0f8
ORIGINAL path=res://icon.svg.import bytes=1117 carriage_returns=0 sha256=1e3a0fe17aca4674a45b853cca30ce3afc527846a60593a990984ea42c1754da
ORIGINAL path=res://new_script.gd bytes=260 carriage_returns=0 sha256=63cbf485c8ff1d37fe1b2437b6de65b418314a6b7254c8145bfe34dd7b0c7359
ORIGINAL path=res://new_script.gd.uid bytes=20 carriage_returns=0 sha256=3eeeec56293f892f1f27c18618dde15de11d2bb48a46b378afa3315a4cd7d150
ORIGINAL path=res://.editorconfig bytes=33 carriage_returns=0 sha256=3b2c749c8a940905a08f727d8be9017c9568a12421c0aee7e37e9543b3751b1b
ORIGINAL path=res://project.godot bytes=883 carriage_returns=0 sha256=3eb35ca14dd42394f2cecf48e2490d40cf20ba44c52b4cb199368a55ac14d4e1
IMAGE path=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png size=1920x1080 bytes=55715 sha256=60faf0ba454be35358e3cba952ce63d7a273be9e52bdfe4fdb75c344d5ba4565
IMAGE path=res://development/autonomy/evidence/00-executable-baseline/boot_720p.png size=1280x720 bytes=57213 sha256=139a185ab5cba866f27e47785a9ee6ada2400dd4d7505a7b0caaec60705b5afc
IMAGE path=res://development/autonomy/evidence/REV-00-executable-baseline/boot_1080p_review.png size=1920x1080 bytes=55715 sha256=60faf0ba454be35358e3cba952ce63d7a273be9e52bdfe4fdb75c344d5ba4565
CAPTURES_1080P same_size=true same_pixels=true
EVIDENCE_SCRIPT name=assert_probe.gd loaded=true compiles=true
EVIDENCE_SCRIPT name=build_boot_scene.gd loaded=true compiles=true
EVIDENCE_SCRIPT name=capture_check.gd loaded=true compiles=true
EVIDENCE_SCRIPT name=coroutine_release_probe.gd loaded=true compiles=true
EVIDENCE_SCRIPT name=harness_behaviour_probe.gd loaded=true compiles=true
EVIDENCE_SCRIPT name=original_files_probe.gd loaded=true compiles=true
EVIDENCE_SCRIPT name=settings_order_check.gd loaded=true compiles=true
EVIDENCE_SCRIPTS compiled=7 of=7
CONTROL_BEGIN (the error text up to CONTROL_END is intended)
SCRIPT ERROR: Parse Error: Variable "untyped" has no static type. (Warning treated as error.)
   at: GDScript::reload (gdscript://-9223372006907443726.gd:2)
   GDScript backtrace (most recent call first):
       [0] _initialize (res://development/autonomy/evidence/REV-00-executable-baseline/review_probe.gd:60)
CONTROL_END untyped_control_compiles=false (Parse error)
REVIEW_PROBE_DONE
```

What it shows:

- The five original files beside `project.godot` have the byte sizes of the blobs of `d8ccdcf`, no carriage
  return, and exactly the SHA-256 values that `tests/project/test_original_files.gd` expects.
- The builder's `boot_1080p.png` is 1920x1080. The reviewer's own capture of the same scene is byte-identical
  to it (same SHA-256, same pixels): the stored capture is what this tree renders.
- The builder's seven evidence scripts compile while `untyped_declaration` is an error; the control with one
  untyped variable does not. (`parse_error_fixture.gd` is broken on purpose and was not loaded; the scripts of
  the two nested probe projects belong to other projects and were checked by a text search only.)

## 5. Text searches (search tool, no command)

- Personal data (user name, user-profile path, e-mail address, environment variable names) in `<EB>`, the
  builder's handover, `tests/`, `scripts/`, `scenes/`, `project.godot` and the three documents: no match in any
  file that git tracks or lists as untracked. The only matches are two engine-written files
  `probe_project/.godot/editor/project_metadata.cfg` and `probe_project_broken/.godot/editor/project_metadata.cfg`,
  which hold the path of the engine binary inside the user profile. Both folders are ignored by git:
  `git status --short --ignored -- <the two probe project folders>` (exit 0) lists them as
  `!! .../probe_project/.godot/` and `!! .../probe_project_broken/.godot/`; `.gitignore` line 2 is `.godot/`.
  They must stay ignored. (`git check-ignore` was denied by the session's permission policy and was not run.)
- Untyped declarations (`var`/`const` without a type, a function without a return type, an untyped loop
  variable) in every `.gd` file below `<EB>`, the nested probe projects included: no real match.

## 6. Working tree after the review

`git status --short` (exit 0): the supervisor's three ledger files and the builder's changes as before, plus
`development/autonomy/evidence/REV-00-executable-baseline/` and
`development/autonomy/handovers/REV-00-executable-baseline.md`. Nothing else.
