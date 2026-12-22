# Handover: REV-00-executable-baseline (independent review of 00-executable-baseline)

Reviewed snapshot `297de51098914f79cf4c42eeb799fe31ebf71320`, reviewed task `00-executable-baseline`,
repository HEAD `4738bc3bf282` on `dev/fourward-autonomy`. Reviewer session 1, 2026-12-22.
The reviewer changed no project file. It wrote this handover on the supervisor's instruction and three files in
`development/autonomy/evidence/REV-00-executable-baseline/` (`COMMANDS.md`, `review_probe.gd`,
`boot_1080p_review.png`).

## State at the supervisor's wrap-up message (context at 76 %): review complete, verdict PASS

No work was open when the wrap-up message arrived: every check was finished and recorded. The review output
format has a verdict (PASS, NEEDS_FIX, BLOCKED) and no "partial" status, so session 1 returned the final
verdict PASS and said so in its reason.

Every acceptance criterion AC1 to AC9 passes, each with a command that the reviewer repeated on the reviewed
tree. Commands and outputs: `development/autonomy/evidence/REV-00-executable-baseline/COMMANDS.md`.

| Criterion | Reviewer's own evidence |
|---|---|
| AC1 | `tools/dev/run_tests`: exit 0, `TESTS_SUMMARY suites=8 tests=70 failed=0`, `run_msec=468`, no error marker; `run_tests.log` holds the same output |
| AC2 | `-- --self-test-fail`: exit 1, the failure lines name `fixture_failing.gd`; four load-failure self-tests pass in the default run; `-- --self-test-errors`: a real parse error counts as a load failure (exit 1) |
| AC3 | Self-tests on `fixture_async.gd`, `fixture_timeout.gd`, `fixture_slow_sync.gd` and the filter self-tests pass; `-- --filter=test_user_args` exit 0 with 11 tests; a filter that matches nothing exits 1 |
| AC4 | `git diff d8ccdcf -- project.godot`: seven added lines, none removed, the same blob `708ea89` before and after `tools/dev/import`; the diff of the five other files is empty; TD-010, TD-012 and TD-021 name the added keys |
| AC5 | `tools/dev/godot --headless -- --smoke-frames=120`: exit 0, `BOOT_OK`, no error line |
| AC6 | Both rendered runs: exit 0, `BOOT_OK ... root=1920x1080`; the reviewer's capture is byte-identical to the builder's `boot_1080p.png` (1920x1080); images opened and looked at |
| AC7 | `tests/project/` read in full; its eight tests pass; the SHA-256 values and byte sizes were measured again by `review_probe.gd` |
| AC8 | `docs/TESTING_GUIDE.md` read in full against the code and the runs. The nested probe projects behind its section 6 were read in the builder's log and not run again |
| AC9 | Scene file and capture: text on a background only, labelled "ENGINEERING PLACEHOLDER"; hygiene suite passes under `untyped_declaration=2`; the builder's seven evidence scripts compile under it; the status row exists |

## Observations for the supervisor (none blocks acceptance; none is a criterion of the reviewed task)

1. `docs/ARCHITECTURE.md` still describes the test harness and the boot scene as not existing (sections 1.1,
   1.2, 1.3, 2.3 and 5) and does not list `scripts/boot/user_args.gd`. It was outside the builder's write scope
   and the builder disclosed it. A small documentation task with that file in its scope is needed before the
   gate of Phase 00.
2. `docs/TECHNICAL_PLAN.md`: TD-023 supersedes one sentence of TD-018 and TD-022 records an exception to it,
   but TD-018 gained no "superseded by" note (register rule of section 0). The same documentation task can
   add the note.
3. `tests/project/test_project_settings.gd::test_every_added_setting_is_named_by_a_decision` accepts a key
   that any TD section mentions in backticks, also where the entry says the key is not changed (for example
   `physics/common/physics_ticks_per_second` in TD-002). It meets the wording of the criterion; a later task
   that touches `tests/project/` may tighten it.
4. The shared parser `UserArgs` lies in `scripts/boot`, a tools-layer folder. If presentation code needs it
   in Phase 01, layer rule R9 of `docs/ARCHITECTURE.md` needs a recorded decision (move or exception).
5. The two nested probe projects of the builder's evidence hold engine-written `.godot/` folders whose
   `editor/project_metadata.cfg` contains a user-profile path. Both folders are ignored by git (`.gitignore`
   line 2) and must stay ignored.

## Next action

None, if the verdict of session 1 was recorded. If a further session is started all the same and the tree is
unchanged (`git diff --numstat d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`
prints only `7 0 project.godot`, and `tools/dev/run_tests` exits 0 with `TESTS_SUMMARY suites=8 tests=70 failed=0`):
return the verdict PASS with the criteria of the table above and the commands of the reviewer's `COMMANDS.md`;
do not repeat the other runs. If the tree changed, the verdict no longer applies and the review is repeated.
