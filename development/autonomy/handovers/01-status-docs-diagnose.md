# Handover 01-status-docs-diagnose (session 2, in progress)

Goal: root-cause triage of the recurring review fingerprint `consistency-check-incomplete-and-indirect`
(REV-01-status-docs-1 I5, -2 S2-I5, -3 S3-I6) and a substantially different repair plan in
`development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md`. Evidence/handover writes only; no game file.

## Done
- Session 1: first plan, COMMANDS.md sections 1-4, docs_diff_u0.txt.
- Session 2: every evidence fact re-verified on disk (COMMANDS.md section 5 lists each command/read with its output).
  Found and fixed in the plan: the tool now checks a stale diff (`diff_stale`), line drift (`H` = md5 column,
  skeleton keeps Sources of matching rows), wrong paths (`bad_ref`), `no claim` misuse; the check itself is not a
  source; README.md counts as a document for `(about the document)`; step 5 has concrete line numbers
  (01-performance-baseline COMMANDS.md 257/1124/1147/1221-1240/1257, tables.md 11/36/74/78-81, bench/INDEX.md 124);
  STATUS line 29 now has a direct source: `git diff a731e76 71e8c7a -Grendering --stat -- project.godot` (no output,
  tested) + project.godot lines 15/407/409; maintenance rule for later edits; folder must exist before git diff.
- Plan part (through the marker) = 5956 bytes, LF, ASCII (`wc -c`; limit 6000 chars, supervisor.py:1474).
  DO NOT grow the part above `<!-- END OF THE PART GIVEN TO REPAIR PROMPTS -->`.
- Ledger already holds 01-status-docs-fix3-1 (S3-I1..I5) and -fix3-2 (S3-I6), both PENDING, prereq this task.

## Next action (exact)
1. Append below the marker: "## Evidence" E1-E9 (facts in COMMANDS.md sections 3 and 5), "## Why this plan is
   substantially different", "## Risks and fallbacks" R1-R6 (R1 git diff denied -> regions of S3-I6 by Grep line
   numbers, `--units=` list file; R2 line drift; R3 S budget 15 USD / 5400 s per session; R4 reviewer samples
   sources; R5 no-claim misuse; R6 tool bug -> cross-check unit counts with Grep counts GD 173, RM 80).
2. Re-measure `wc -c` is only needed if the plan part changes.
3. `tools/dev/import`, then `tools/dev/run_tests` (each its own call); record in COMMANDS.md section 6.
4. Return structured output, status complete, commit `docs(autonomy): diagnose the recurring consistency check
   defect of 01-status-docs`.
