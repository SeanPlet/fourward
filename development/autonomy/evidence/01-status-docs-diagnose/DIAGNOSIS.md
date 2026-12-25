# DIAGNOSIS: recurring `consistency-check-incomplete-and-indirect` (lineage 01-status-docs)

2026-12-25, HEAD 71e8c7a. Repair prompts get only this plan; evidence E1-E9 and risks R1-R6 follow it in
`development/autonomy/evidence/01-status-docs-diagnose/DIAGNOSIS.md`.

## Root cause (short)
AC3 is universal ("every count, result or state in the four documents"), but `consistency_check.md` was built
forward from what the builder had checked, by source type (sections 1-5, 80 rows), with no index of the documents'
lines: nobody can show it is complete. Each review sampled about seven unlisted statements and each repair added
exactly those rows. All 14 named by reviews 2 and 3 were in the text of review 1 (snapshot 11ab6f2c): a fixed
backlog drained at the sampling rate. A 4th occurrence blocks the lineage (review.py:120). Close the population;
prove it by machine.

## Repair plan (01-status-docs-fix3-2; fix3-1 runs first and only makes the S3-I1..I5 edits)
Never: add rows only for the S3-I6 names; prune or reword documents to save rows; renumber sections 1-8.

1. Freeze the text: every document edit first. If a later step finds a wrong statement, fix it, redo steps 2-6.
2. Population (S3-I6 "expected", fixed by rule): README.md and docs/GAME_DESIGN.md, all lines;
   docs/DEVELOPMENT_STATUS.md from line 1 to the line before "## Phase 00 task log", plus every added line after it;
   docs/KNOWN_ISSUES.md, every added line. Unit = a non-blank line that is not a `|---|` separator (about 470).
   Added lines: Write a file into the fix3-2 evidence folder (git cannot create it); then ONE call (if denied: R1):
   `git diff 71e8c7a -U0 --output=development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md`
3. Write `development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd` (extends SceneTree; idioms of
   `evidence/00-status-docs/consistency_probe.gd`). Run:
   `tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd -- --mode=<skeleton|verify> --diff=res://<diff file> --out=res://<out file>`
   - units of step 2 (parse `@@ -a,b +c,d @@`, number the '+' lines from c); a '+' line unequal to the file's line
     is `diff_stale`;
   - tokens of a unit: numbers (decimals, 1920x1080, 34,289,475,584, values after `=`), dates, hex hashes of 7+,
     number words one..twenty, both, once, twice, half; first remove `](link)` targets, paths, KI/TD/A/D/TR ids,
     task ids;
   - skeleton: rows `| DOC:line | H | Tokens | TODO |` (DOC = RM, GD, ST, KI; H = 8 hex of the line's md5); a
     section 9 row whose H matches keeps its Source at the new line; `#` lines, table headers: `no claim: heading`;
   - verify reads section 9 of the check. Gaps: missing (unit without row; key DOC:n or DOC:a-b), stale (H differs),
     token_gaps (unit token not in Tokens), todo, bad_ref (cited path absent; EV/, SD/ expanded), indirect (Source
     has no direct source: CMD n, SD section n, a git command, a path in development/ except the check, scripts/,
     resources/, tests/, scenes/, assets/, asset_sources/, tools/, the pack folder, project.godot,
     export_presets.cfg; exempt: `no claim: <why>`, a document path marked `(about the document)`). `no claim` only
     for headings, table headers, lines without a count, result or state. Print `COVERAGE units= rows= diff_stale=
     missing= stale= token_gaps= todo= bad_ref= indirect= no_claim=`, each gap (DOC:line), each `no claim` row
     with tokens; `COVERAGE_OK` and exit 0 only when every gap is 0, else exit 1. Read repo files; write --out only.
4. Append `## 9. Coverage index` at the end of the check: intro (rule of step 2, both commands, HEAD, date; a
   reviewer gives --out its own path), then the skeleton rows with each TODO replaced. Contiguous lines with one
   source may become one range row. Sources by kind:
   - runs: CMD n and the printed line; test counts: CMD 3 TEST_SUITE / TESTS_SUMMARY lines;
   - data values (tunables, course, obstacles, input map, presets, export preset): file:line;
   - behaviour (BREACH exit 1, F3/F4, debug build only, km/h, countdown drops presses): script:line plus the
     test that asserts it (passes in CMD 3);
   - ledger/review states: tasks.json or reviews/<file> field; pack values and clauses: pack file:line;
   - earlier tasks' numbers: their evidence file:line, "read, not re-run"; engine, hardware: CMD 2 banner and the
     context of SD/bench/stress_status_smoke.json; Blender, ffmpeg: 00-status-docs/COMMANDS.md lines 678-686;
   - "does not exist / not built": a Glob logged in the repair's COMMANDS.md;
   - what another document says (register counts, its sections): that document, `(about the document)`.
   Open each cited line when writing it. A pointer to a row of sections 1-8 must also name that row's file or CMD.
5. Re-source rows that rest on docs only. EV/01-performance-baseline/: "Entry 2: 104 runs" -> COMMANDS.md 1044,
   1051 (100 and 4 files), 1124 (DECISION R6), 1147 (RUN_INTEGRITY), tables.md 11, 36, 74; "Twelve of the seventeen
   limits" -> COMMANDS.md 1221-1240, 1257; "No breach of section 7" -> tables.md 78-81 (R9), COMMANDS.md 257.
   STATUS line 29 "project.godot has no renderer change" -> project.godot lines 15, 407, 409 and
   `git diff a731e76 71e8c7a -Grendering --stat -- project.godot` (no output; 0 deletions without -G).
6. Prove: verify until `COVERAGE_OK`; a copy of the check minus one row (--check=) must exit 1; paste the summary
   into the section 9 intro and the repair's COMMANDS.md; add F-7 to section 8; log `tools/dev/import`,
   `tools/dev/run_tests`. The intro says: any later edit of the four documents (any task) runs skeleton and verify
   again until `COVERAGE_OK`.
7. Expect 2-4 sessions; keep the last DOC:line done in the handover; complete only after COVERAGE_OK on the final text.

<!-- END OF THE PART GIVEN TO REPAIR PROMPTS -->
