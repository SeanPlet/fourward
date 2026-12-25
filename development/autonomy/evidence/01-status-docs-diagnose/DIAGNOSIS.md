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
   - verify reads section 9 (for bad_ref and indirect also the Source cells of sections 1-5). Gaps: missing (unit
     without row; key DOC:n or DOC:a-b), stale (H differs), token_gaps (unit token not in Tokens), todo, bad_ref
     (cited path absent; EV/, SD/, tasks.json, reviews/ expanded), indirect (Source names no CMD n, SD section n,
     git command or repository path outside docs/, README.md and the check; exempt: `no claim: <why>`, a document
     path marked `(about the document)`). `no claim` only for headings, table headers, lines without a count,
     result or state. Print `COVERAGE units= rows= diff_stale= missing= stale= token_gaps= todo= bad_ref= indirect=
     no_claim=`, each gap (DOC:line), each `no claim` row with tokens; `COVERAGE_OK` and exit 0 only when every gap
     is 0, else exit 1. Read repo files; write --out only.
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
   STATUS line 29 ("no renderer change") and the row "Forward+ on D3D12 stays" -> project.godot 15, 407, 409,
   EV/01-renderer-repeat/COMMANDS.md 800-810, `git diff a731e76 71e8c7a -Grendering --stat -- project.godot` (no
   output; 0 deletions without -G).
6. Prove: verify until `COVERAGE_OK`; a copy of the check minus one row (--check=) must exit 1; paste the summary
   into the section 9 intro and the repair's COMMANDS.md; add F-7 to section 8; log `tools/dev/import`,
   `tools/dev/run_tests`. The intro says: any later edit of the four documents (any task) runs skeleton and verify
   again until `COVERAGE_OK`.
7. Expect 2-4 sessions; keep the last DOC:line done in the handover; complete only after COVERAGE_OK on the final text.

<!-- END OF THE PART GIVEN TO REPAIR PROMPTS -->

## Evidence

Every item was read or run in session 2 of this task (2026-12-25, HEAD `71e8c7a`, working tree as in `git status
--short` of COMMANDS.md section 5). "COMMANDS.md n" is a section of the command log beside this file.

**E1 The defect recurs; the facts were right each time.** `development/autonomy/tasks.json` line 9143:
`"review:consistency-check-incomplete-and-indirect": 3`. The three issues:
- `reviews/REV-01-status-docs-1.json` line 179, I5: rows that rest on the text of `docs/TECHNICAL_PLAN.md`; not
  listed: 14 recorded input scripts, four stress scripts, nine clips, README "10 of 16" and "six other".
- `REV-01-status-docs-2.json` line 193, S2-I5: the export denial sourced by KI-030 only; not listed: four colour
  variants, one preset, 10 and 5 ticks, HUD against racers in p99, about 11 minutes and about 65 s, the EXT1 target.
- `REV-01-status-docs-3.json` line 185, S3-I6: seven statements not listed; "The reviewer checked each and found it
  correct."
Each review found the named statements true (I5: "correct, except I1", a separate count defect) and the check
incomplete. This defect is in the check, not in the documents.

**E2 One fixed backlog, sampled three times.** COMMANDS.md 3: all 14 statements that S2-I5 (7) and S3-I6 (7) name are
found by `git grep -F` in snapshot `11ab6f2c`, the tree of review 1 (15 searches, each exit 0; for example
`README.md:54` "5 s warm-up and 20 s measured", `docs/GAME_DESIGN.md:209` "about as much p99", the check's own row 51
with KI-030 as its only source). The repairs did not create these gaps: they were in the builder's text from the
start, and each review drew a different sample of the same population.

**E3 The repairs were list-driven, by construction.** History in `tasks.json`: fix1-1 06:20:28Z to 06:24:16Z (lines
10744, 10750), fix1-2 06:25:22Z to 06:26:52Z (10928, 10934), fix2-1 06:37:24Z to 06:40:09Z (11119, 11125), each one
session of claude-sonnet-5-5/high. The summary of fix2-1 (line 11148): "`consistency_check.md` now cites a file or
command output for each of the seven statements the reviewer named". The fix hypotheses of I5 and S2-I5 begin "Add
the missing rows"; the repair template adds only "All listed defects are fixed with fresh evidence"
(`tools/fourward_autonomy/fwa/review.py` line 155). Nothing in the loop asked for a closed population, so each repair
closed exactly its list.

**E4 The check has no link to the lines of the text.** `evidence/01-status-docs/consistency_check.md`: sections 1 to 5
by kind of source (commands, ledger, earlier measurements, data files, register counts) with 24 + 13 + 13 + 21 + 9 =
80 rows. No row is keyed to the line of the statement it covers: the "Document" column names a document or a part
of it ("STATUS G5", "GAME_DESIGN section 3"), so nothing shows which lines have no row. Its intro (lines 3 to 7)
and STATUS row G8 (line 122) say that it lists every count, result and state; no artefact supports that claim. The
builder's handover
(`handovers/01-status-docs.md` line 10) calls the check "complete except rendered-run rows" while line 11 says that the
new head of `docs/DEVELOPMENT_STATUS.md` was not yet spliced in: the check was written before the text it should cover,
from what had been verified, and rows were added later for new facts (line 37: "add any rows for the rendered run").

**E5 The backlog is not empty now.** A sample by Grep in the documents and in the check (COMMANDS.md 5), none with a
row: README lines 3 (Forward+, Jolt, D3D12), 4 (a single map), 35 (`4.8.stable.steam.6b1d9928d`), 56
(`BENCH_BUDGET_BREACH` and exit code 1); GAME_DESIGN lines 48 (two input contexts), 49 (the last five actions do
nothing yet), 92 (always 1 in Phase 01), 142 (one to four racers), 150 (180 ticks; every press dropped in the
countdown), 172 (one sphere cast), 210 (speed in km/h), 227 (F3, F4, debug build only); STATUS lines 116
(`test_race_screen.gd` 11 tests) and 117 (`test_camera_defaults.gd` 7; the recovery suites 14, 6, 5, 5, 5). The only
Grep hit in the check, `F4` in line 52, is part of the colour `#EF4444`. A fourth sampling review would find more,
and a fourth list-driven repair would leave the rest.

**E6 Rows that still rest on documents.** Section 3 of the check: "Entry 2: 104 runs ..." (source
`docs/PERFORMANCE_REPORT.md` only), "Twelve of the seventeen limits ..." (the same), "No breach of section 7"
(`docs/PERFORMANCE_BUDGETS.md` only), and "Forward+ on D3D12 stays (TD-043); addendum sections 15 to 22"
(`docs/RENDERER_DECISION.md` and `docs/TECHNICAL_PLAN.md` only). STATUS line 29, "`project.godot` has no renderer
change", cites `docs/RENDERER_DECISION.md` only and has no row. AC3 forbids support "only by the claim of another
document". The direct sources exist (COMMANDS.md 5): `evidence/01-performance-baseline/COMMANDS.md` 257, 1044, 1051,
1124, 1147, 1221 to 1240, 1257; `tables.md` 11, 36, 74, 78 to 81; `project.godot` 15, 407, 409;
`evidence/01-renderer-repeat/COMMANDS.md` 800 to 810 (`git diff HEAD -- project.godot export_presets.cfg`: "Exit 0,
no output: neither file changed"); and `git diff a731e76 71e8c7a -Grendering --stat -- project.godot`, which printed
nothing (without `-G`: 366 insertions, no deletion). Rows like these sit in sections 1 to 5, outside the new index,
so the verifier of step 3 checks their Source cells too.

**E7 The same job was set up differently in Phase 00.** `00-status-docs`: class F0, 4 sessions (`tasks.json` lines
3788, 3831), `PASSED` with no fingerprint (3830, 3833) and without a review task of its own (the ledger has no
`REV-00-status-docs`; `GATE-00` accepted the phase). Its criterion names categories (line 3812: "engine version,
hardware, renderer decision, budgets, paths, task ids, command forms, links"), and its check was produced by a probe
script (`evidence/00-status-docs/consistency_probe.gd`, 634 path tokens, run with `tools/dev/godot --headless -s`, its
COMMANDS.md lines 357 and 883): the population was closed by pattern classes. `01-status-docs`: class S, 2 sessions
(lines 9093, 9136), a universal criterion (line 9113), a hand-built list, and an independent review
(`REV-01-status-docs`, line 10604) that samples the text. The comparison shows the set-up, not that the Phase 00
method survived the same review. Repairs inherit the class of the root (`review.py` line 151), so the repair is again
a class S session: the method has to carry the rigour.

**E8 Supervisor mechanics that bound the repair.**
- `review.py` 116: a fingerprint is recurring from 3 (`config.json` line 57 `max_repair_cycles` 3); 120 to 121: once
  the root is diagnosed, a count above 3 blocks the lineage. One more occurrence blocks the last task of Phase 01.
- `tasks.py` 168 to 169 sort by phase, priority and ledger order; `supervisor.py` 235 takes `eligible[0]`: one task at
  a time, so `01-status-docs-fix3-1` (S3-I1 to S3-I5, ledger line 11510) runs before `-fix3-2` (S3-I6, line 11589).
- `supervisor.py` 1471 to 1474: every task of the lineage gets the first 6000 characters of this file;
  `prompts.py` 124 to 125 add them to build prompts only, `review_prompt` (line 164) does not. The reviewer learns the
  method only from the check, so the intro of section 9 must state the rule and the commands.
- `config.json` 38, 41, 52: class S is claude-sonnet-5-5/high with a guard of 15 USD and 5400 s per session.

**E9 The plan's commands work here.** `git diff ... --output=<file in an evidence folder>` ran for this task once the
folder existed (COMMANDS.md 1.1 and 1.2). Evidence scripts run with `tools/dev/godot --headless -s
res://development/...` have precedent (E7). `development/.gdignore` exists and `tests/hygiene/test_scripts.gd` line 8
scans only `scripts/`, `scenes/`, `tests/`: the tool cannot break the import or the tests. The scope of fix3-2
(`tasks.json` lines 11521 to 11528) holds the four documents and `consistency_check.md`; its evidence folder and
handover are added to every task's scope by the supervisor. Population (COMMANDS.md 1.3 and 5): GAME_DESIGN 173
units (189 non-blank lines, 16 separators), README 80 (83, 3), the STATUS head about 142 (lines 1 to 172) and 16
added lines after it, KNOWN_ISSUES 72 added lines (about 60 units): about 470.

## Why this plan is substantially different

Three cycles used one repair: add rows for the statements that the reviewer named (E3). The hypothesis of S3-I6, a
manual sentence-by-sentence pass with a coverage note, is what the builder believed it had done (E4) and what a
reviewer can check only by sampling again. This plan changes the method, not the amount:
1. The population is fixed by a rule taken from the S3-I6 expectation and produced by git, not by a reviewer's sample
   or a worker's memory.
2. The index is keyed to document lines, with a content hash, so "every statement has a row" becomes a property that
   a program checks.
3. A verifier with an exit code checks completeness, drift, tokens, references and directness, has a negative
   control, and can be repeated by the reviewer; the repair may not return complete without `COVERAGE_OK`.
4. The kind of source is prescribed per kind of statement, and the indirect rows of E6 get the named lines.
5. A maintenance rule keeps the index valid when any later task of the lineage edits the documents.

## Risks and fallbacks

- **R1 The `git diff --output` call is denied.** Do not work around it; log the denial verbatim. Take the added
  regions from S3-I6 "expected" instead, located by Grep and headings: in `docs/KNOWN_ISSUES.md` the dated notes of
  2026-12-25 before `## Status values` and the dated note under it, the rows KI-035, KI-040, KI-059, KI-063 and any
  row added by fix3-1, and section G to the end; in `docs/DEVELOPMENT_STATUS.md` after the head the intro lines of the
  two task logs, the `01-status-docs` row and `## Where to look`. Write them as `DOC:a-b` lines into
  `evidence/01-status-docs-fix3-2/units.txt`, pass `--units=` instead of `--diff=`, and report `diff_stale` as not
  checked.
- **R2 Line drift.** fix3-1 edits the documents first, and a later repair may edit them again. The diff is made after
  the last edit; `diff_stale` and the H column catch any edit made later; skeleton carries the Source of each row whose
  H still matches. For a range row, H is the md5 of its lines joined with a line feed.
- **R3 Size against a class S session (E8).** Write and test the tool first (it is small), then fill rows by
  document: GD, RM, the STATUS head, the STATUS tail, KI. Many sources already exist in sections 1 to 8; cite their
  file or CMD. Record the last DOC:line done in the handover at each checkpoint.
- **R4 The reviewer samples sources.** A row whose source does not say what the line says is the same fingerprint.
  Open or Grep each cited line while writing it; `bad_ref` catches wrong paths, not wrong line numbers.
- **R5 `no claim` hides a claim.** Only headings, table headers and lines without a count, result or state; verify
  lists every `no claim` row that has tokens, and each must be re-read.
- **R6 A bug in the tool gives a false `COVERAGE_OK`.** Cross-check the printed unit counts per document with Grep
  counts (non-blank lines minus `|---|` lines; the '+' lines of the diff), and run the negative control of step 6.
  Log both in COMMANDS.md.
