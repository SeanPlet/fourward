# Handover 02-status-docs-fix2-1 (session 1) - PARTIAL (stopped at 75 % context by SUPERVISOR)

FX = development/autonomy/evidence/02-status-docs-fix2-1/. SD2 = evidence/02-status-docs/.

## Done (verified)
- SD2-2 (STATUS G5 cell names four runs), SD2-3 (GAME_DESIGN quote verbatim; all quotes of sections 10-15 matched in the pack,
  FX/quote_check.txt), SD2-4 (GAME_DESIGN header lists preamble, sections 0,2,3,5,6,7,8,9 and 16). THE FIVE DOCUMENTS ARE FINAL:
  do not edit them (line numbers of every index row depend on them; FX/docs_diff_u0.txt is the population).
- Runs on the tree, full output in FX/COMMANDS.md sections 1-7: finish_runs 10 clean, guards 304 pass, comparison pass, smoke BOOT_OK,
  import exit 0, run_tests exit 0 (118 suites, 868 tests, failed 0, run_msec=59160). FX/finish_runs.jsonl, skill_guards.jsonl,
  skill_comparison.jsonl written by the tools. HEAD 10729bc1cef6.
- Coverage tool FX/claim_coverage.gd; section "## 11. Coverage index" (162 rows between markers, plus the corrections block) is in
  SD2/consistency_check.md, generated from FX/sources_RM_RD.txt, sources_ST1.txt, sources_ST2.txt, sources_GD.txt, sources_KI.txt.
  verify (FX/verify_2.txt): `COVERAGE units=431 rows=162 diff_stale=0 missing=0 stale=0 token_gaps=0 todo=0 bad_ref=0 indirect=0 dup=0`,
  COVERAGE_OK, exit 0. Negative control (FX/check_minus_row.md, FX/verify_control.txt): MISSING RM:54, exit 1.

## Open (for the next session)
1. CONTENT CHECK of guessed claims in the sources (the tool checks only that files exist): ST:114 says the fuzz runs "at 12 and 18 m/s,
   5 s sequences" (tests/flow/skill_guards.gd:35 has PAIR_SECONDS 5.0; check the 12/18 m/s speeds and the clear-sequence seconds in
   tests/flow/fuzz_kit.gd or similar, and fix the source text of ST:114 in sources_ST1.txt if wrong); ST:119 cites the multimesh count of
   scripts/racers/racer_effects.gd (nine per racer as three: unverified, grep before relying on it); review record file names
   REV-02-*-N.json cited in ST:117 exist (bad_ref=0) but verdicts per file were not re-read; resources/benchmark/budget_phase02_flow_additions.json
   exists. If any source text is edited: rerun skeleton (command below) then verify.
2. Fix wording in SD2/consistency_check.md: the old rows 82 and 86 are still above (the corrections block explains them; optionally
   edit row 82 text "Not re-found in a primary file" to cite tables3.md:638-646).
3. Write FX/COMMANDS.md sections 8-10: the coverage runs (skeleton, verify_2, control, verify_control outputs above), `git status --short`
   and `git diff --stat` (must list only the five docs + ledger files; no scripts/tests/resources/assets), and a note that the fifth run_msec
   59160 is not named in the documents (KI-066 names four runs of 02-status-docs).
4. Rerun `tools/dev/import` then `tools/dev/run_tests` once more at the very end (only if anything outside FX changed; the last run
   in FX/COMMANDS.md section 6 is already after the last edit of the five documents) and return the structured output.

Skeleton command (regenerates section 11 rows):
tools/dev/godot --headless -s res://development/autonomy/evidence/02-status-docs-fix2-1/claim_coverage.gd -- --mode=skeleton --diff=res://development/autonomy/evidence/02-status-docs-fix2-1/docs_diff_u0.txt --sources=res://<FX>/sources_RM_RD.txt,res://<FX>/sources_ST1.txt,res://<FX>/sources_ST2.txt,res://<FX>/sources_GD.txt,res://<FX>/sources_KI.txt --check=res://<FX>/none.md --out=res://development/autonomy/evidence/02-status-docs/consistency_check.md
Verify: same script with --mode=verify --diff=... [--out=res://<FX>/verify_N.txt].
