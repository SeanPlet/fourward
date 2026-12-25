# Handover 01-status-docs-diagnose (end of session 2: complete)

Goal: root-cause triage of the recurring review fingerprint `consistency-check-incomplete-and-indirect`
(REV-01-status-docs-1 I5, -2 S2-I5, -3 S3-I6) and a substantially different repair plan in
`development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md`. Evidence/handover writes only; no game file.

## State: done
- `DIAGNOSIS.md`: root cause, 7-step repair plan for `01-status-docs-fix3-2` (fix3-1 makes the S3-I1..I5 edits
  first), end marker, then Evidence E1-E9, "Why this plan is substantially different", Risks R1-R6.
- The plan part with its marker is 5976 characters (`head -c 6000` shows the marker inside; LF, ASCII); repair
  prompts get `diag[:6000]` (supervisor.py:1474). Do not grow the part above the marker.
- `COMMANDS.md`: every command and read of sessions 1 and 2 with its output (sections 1-6).
- `docs_diff_u0.txt`: the -U0 diff of README/STATUS/KNOWN_ISSUES against 71e8c7a at session 1 (279 '+' lines).
- Checks after the last edit: `tools/dev/import` exit 0, no error line; `tools/dev/run_tests` exit 0,
  `TESTS_SUMMARY suites=86 tests=703 failed=0`, `engine_warnings=0`, `run_msec=56660` (COMMANDS.md section 6).
- `git status --short` at the end: the same paths as at the start; this task wrote only its evidence folder and this
  handover.

## Root cause in one line
AC3 is universal, but the check was built forward from verified facts by source type, without a per-line index, so
reviews sample a fixed backlog (all 14 statements of reviews 2 and 3 were in review 1's text) and list-driven repairs
close only each sample; a 4th occurrence blocks the lineage (review.py:120).

## Next action
None for this task: return status complete. The next tasks are the ledger's `01-status-docs-fix3-1` and then
`01-status-docs-fix3-2` (both PENDING, prereq this task), which receive the plan through the supervisor.
