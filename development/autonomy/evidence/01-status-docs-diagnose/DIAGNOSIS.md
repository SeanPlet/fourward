# DIAGNOSIS: recurring `consistency-check-incomplete-and-indirect` (lineage 01-status-docs)

Task 01-status-docs-diagnose, 2026-12-25, HEAD 71e8c7a. Plan first (the supervisor passes only the first 6000
characters of this file to repair prompts); evidence E1-E8 below it; commands in COMMANDS.md beside this file.

## Root cause (short)
AC3 is universal ("every count, result or state in the four documents"), but `consistency_check.md` was built
forward from what the builder remembered checking, grouped by source type (sections 1-5, 80 rows), with no index of
the documents' lines. Nobody can show it is complete, so each review samples about seven unlisted statements and each
repair adds exactly those rows (fix1-1 in 4 min, fix2-1 in 3 min). All 14 statements named by reviews 2 and 3 were
already in the text of review 1 (git grep of snapshot 11ab6f2c): a fixed backlog in about 470 lines of text, drained
at the sampling rate. A 4th occurrence blocks the lineage (review.py:120). Close the population and prove it by
machine; do not close the sample again.

## Repair plan (01-status-docs-fix3-2; fix3-1 runs first and only makes the S3-I1..I5 edits)
Never: add rows only for the S3-I6 names; prune or reword documents to save rows; renumber sections 1-8 of the check.

1. Freeze the text: every document edit first. If a later step finds a wrong statement, fix it, redo steps 2-6.
2. Population (S3-I6 "expected", fixed by rule): README.md and docs/GAME_DESIGN.md, all lines;
   docs/DEVELOPMENT_STATUS.md from line 1 to the line before "## Phase 00 task log", plus every added line after it;
   docs/KNOWN_ISSUES.md, every added line. Added lines come from ONE Bash call (worked here, COMMANDS.md 1.2):
   `git diff 71e8c7a -U0 --output=development/autonomy/evidence/01-status-docs-fix3-2/docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md`
   Unit = one non-blank line that is not a `|---|` separator (about 470 units).
3. Write `development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd` (extends SceneTree; reuse the file
   and RegEx idioms of `evidence/00-status-docs/consistency_probe.gd`). Run:
   `tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs-fix3-2/claim_coverage.gd -- --mode=<skeleton|verify> --diff=res://<diff file> --out=res://<out file>`
   - units of step 2 (parse `@@ -a,b +c,d @@`; number the '+' lines from c);
   - tokens of a unit: numbers (decimals, 1920x1080, 34,289,475,584, values after `=`), dates, hex hashes of 7+,
     number words one..twenty, both, once, twice, half; remove `](link)` targets, KI/TD/A/D/TR ids, task ids first;
   - skeleton: rows `| DOC:line | tokens | TODO |` (DOC = RM, GD, ST, KI); `#` lines and table header rows get
     `no claim: heading`;
   - verify: read section 9 of the check; a gap is a unit with no row (key DOC:n or range DOC:a-b), a token absent
     from its row's Tokens cell, a TODO, or a Source naming no direct source (CMD n or SD section n; a path under
     development/, scripts/, resources/, tests/, scenes/, assets/, asset_sources/, tools/,
     Fourward_Development_Pack_V5_3/; project.godot; export_presets.cfg; a git command) that is not
     `no claim: <why>`. A Source whose only paths are docs/*.md is INDIRECT unless marked `(about the document)`.
     Print `COVERAGE units= rows= missing= token_gaps= todo= indirect= no_claim=`; `COVERAGE_OK` and exit 0 only
     when every gap count is 0, else list each gap (DOC:line) and exit 1. Read repository files only; write --out only.
4. Append `## 9. Coverage index` at the end of the check: intro (rule of step 2, both commands, HEAD, date), then the
   skeleton rows with each TODO replaced. Contiguous lines with one source may become one range row. Sources by kind:
   - this task's runs: CMD n and the printed line; test counts: the CMD 3 TEST_SUITE / TESTS_SUMMARY lines;
   - data values (tunables, course, obstacles, input map, presets, export preset): file:line;
   - behaviour (countdown drops presses, BREACH exit 1, F3/F4, debug build only, km/h, two input contexts, one to
     four racers, boosts 1): script:line plus the test that asserts it (passes in CMD 3);
   - ledger/review states: tasks.json or reviews/<file> field; pack values and clauses: pack file:line;
   - earlier tasks' numbers: their evidence file:line, "read, not re-run"; engine, hardware: CMD 2 banner and the
     context of SD/bench/stress_status_smoke.json; Blender, ffmpeg: 00-status-docs/COMMANDS.md lines 678-686;
   - "does not exist / not built": a Glob logged in the repair's COMMANDS.md;
   - what another document says (register counts, its sections): that document, `(about the document)`.
   A pointer to a row of sections 1-8 must also name that row's file or CMD.
5. Re-source section 3 rows that rest on docs only: "Entry 2: 104 runs ..." -> EV/01-performance-baseline/
   bench/INDEX.md, bench_debug/INDEX.md, tables.md, the DECISION R6 line of its COMMANDS.md; "Twelve of the seventeen
   limits" and "No breach of section 7" -> that task's tables.md / COMMANDS.md lines; "project.godot has no renderer
   change" -> its renderer lines and `git diff 71e8c7a --stat -- project.godot` (empty).
6. Prove: verify until `COVERAGE_OK` with every gap 0; paste the summary into the intro of section 9 and the repair's
   COMMANDS.md; add F-7 to section 8. Then `tools/dev/import` and `tools/dev/run_tests`, logged.
7. Expect 2-3 sessions; keep the last DOC:line done in the handover; return complete only after COVERAGE_OK on the
   final text.

<!-- END OF THE PART GIVEN TO REPAIR PROMPTS -->
