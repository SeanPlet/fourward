# Handover 01-status-docs-fix3-1

Goal: repair S3-I1 to S3-I5 of REV-01-status-docs-3 (documents only). S3-I6 (claim coverage index) belongs to
`01-status-docs-fix3-2`.

Done (session 1):
- S3-I1: STATUS G5 and the task-log row of `01-status-docs` name `REV-01-status-docs` (3 records, NEEDS_FIX); the
  twelve review records qualified as those of the major builds; consistency_check section 2 rows.
- S3-I2: KI-039 gets a dated sentence (file and line, no path); section G "Changed" lists KI-039; no count change.
- S3-I3: GAME_DESIGN section 9 gets the MASTER section 15 clause (line 178).
- S3-I4: STATUS G5 cites consistency_check sections 2 and 5; correction note in `01-status-docs/COMMANDS.md` section 8.
- S3-I5: KNOWN_ISSUES Phase 00 paragraph lists KI-026 as resolved.
- consistency_check.md: new rows in sections 2 and 5.
- `tools/dev/import` exit 0; `tools/dev/run_tests` exit 0, 86 suites 703 tests 0 failed, 57.4 s. Logged in
  `evidence/01-status-docs-fix3-1/COMMANDS.md`.

Open: the coverage index (S3-I6) for fix3-2. Note that consistency_check row for KI-026 says "lists ... as open"
loosely; KI-030 is UNVERIFIED. Any edit of the four documents must be re-covered by the fix3-2 index.
Next action: fix3-2 runs the diagnosis plan from step 2 on the text as it stands now.
