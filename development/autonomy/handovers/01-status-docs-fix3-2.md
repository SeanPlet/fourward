# Handover 01-status-docs-fix3-2 (session 2, checkpoint B)

Goal: close the population of the claim-coverage index (S3-I6). Method: machine-checked section 9 of
`development/autonomy/evidence/01-status-docs/consistency_check.md`; tool `EV/01-status-docs-fix3-2/claim_coverage.gd`.

## State (all verified this session)
- Documents frozen (README, GAME_DESIGN, STATUS, KNOWN_ISSUES unchanged this session). `docs_diff_u0.txt` re-made after the last doc edit.
- Sources files (RM, GD, ST, KI) complete; skeleton spliced rows into the check (section 9, markers ROWS-BEGIN/END).
- `verify` result: `COVERAGE units=476 rows=310 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 no_claim=52 dup=0` + `COVERAGE_OK` (report `verify_3.txt`).
- Negative control: `--mode=control` dropped RM:8 -> `check_minus_row.md`; verify with `--check=` that copy exit 1, `missing=1` (`verify_control.txt`).
- Check edits done: header defines EV/SD/CMD; sections 1-5 sources made direct; section 3 "Eleven" row; F-7, F-8; section 9 intro.
- Final runs on final tree: `tools/dev/import` exit 0 no error; `tools/dev/run_tests` exit 0, `TESTS_DURATION run_msec=56821`, `TESTS_INFO passed=703 skipped=0 engine_warnings=0`, `TESTS_SUMMARY suites=86 tests=703 failed=0` (3 provoked ERROR probe blocks as before); smoke `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none`; ten-finish `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/01-status-docs-fix3-2/finish_runs.jsonl` (all finish_tick 3794, hashes_equal true); `git status --short` (8 modified tracked files = README, 4 ledgers, roadmap, STATUS, KI; docs/GAME_DESIGN.md and evidence/handover/reviews untracked); `git diff --stat` 8 files, 2154 insertions, 237 deletions (includes earlier tasks' ledger edits).
- `EV/01-status-docs-fix3-2/COMMANDS.md` holds sections 1-5; ends with marker `<!-- SECTIONS 6 AND 7 BELOW -->`.

## NEXT (remaining, small)
1. Append to `COMMANDS.md` (Edit at the marker): section 6 = coverage runs (diff command, skeleton line `SKELETON units=476 rows=310 todo=0 bad_keys=0 diff_stale=0`, verify output above with COVERAGE_OK, control: `CONTROL_WROTE dropped=RM:8`, verify exit 1 `missing=1 ... rows=309`); section 7 = import/tests/smoke/ten-finish outputs and git status/diff stat above.
2. In the check's section 9 add a line "Final result:" with the COVERAGE_OK summary (after the ROWS-END marker or in the intro; editing the check does not affect the population).
3. Return structured output (status complete if COVERAGE_OK still holds; commit_message e.g. "docs(status): index every claim line of the status documents by machine-checked coverage"). Do not edit the four documents again; if so redo diff, skeleton, verify.
