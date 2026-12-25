# PLAN-02: commands and their real output

Repository HEAD `a0948a0` on `dev/fourward-autonomy`. Every command was run from the repository root, each as its
own call, in session 1 (2026-12-25). Output that is long is quoted in the parts that matter; nothing is paraphrased
inside a code block.

## 1. Import (session 1, before any edit of a file that the import reads)

Command:

```
tools/dev/import
```

Exit code 0 (the tool reported no non-zero exit code). No `ERROR`, `SCRIPT ERROR:` or `Parse Error:` line. The
output is the engine banner and the two progress blocks `first_scan_filesystem` and `loading_editor_layout`, each
ending in `[ DONE ]`, identical in content to `development/autonomy/evidence/PLAN-01/COMMANDS.md` section 2.

## 2. Tests (session 1, before any edit)

Command:

```
tools/dev/run_tests
```

Exit code 0. Last three lines, verbatim:

```
TESTS_DURATION run_msec=59205 since_engine_start_msec=59395
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

Three `ERROR:` blocks appear in the output; each is a probe that a test provokes on purpose and takes explicitly
(TD-022 item 3): `probe error of the error log test` and `probe error after the log was removed`
(`tests/app/test_scripted_race_runs.gd` lines 190 and 198), and `RacerVisual: the model scene
res://scenes/characters/no_such_racer.tscn does not exist` (`tests/racers/test_racer_visual.gd` line 141). No
`SCRIPT ERROR:` or `Parse Error:` line.

**Finding used by the plan (docs/plans/PHASE_02.md, risk P1 and task 1):** the default run took 59.205 s of the
60 s limit of TD-022 item 6 (KI-059). The Phase 01 gate recorded 57.165 s and 57.556 s for the same 86 suites
(`development/autonomy/evidence/01-status-docs/COMMANDS.md` sections 3 and 12), so the margin is 0.8 s on this
run and the run-to-run spread is about 2 s. Any Phase 02 suite added without first making the existing slow suites
faster would put the default run over its limit.
