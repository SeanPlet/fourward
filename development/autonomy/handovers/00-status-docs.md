# Handover: 00-status-docs

_Session 2 ended on 2026-12-23 at the supervisor's 76 % context message, status **partial**. Repository HEAD
`de0d621` on `dev/fourward-autonomy`. Session 1 ended partial at 75 % context. Of the three documents, one is
done (`docs/KNOWN_ISSUES.md`); two are untouched (`docs/DEVELOPMENT_STATUS.md`, `README.md`)._

## Goal

Close Phase 00 for its gate: re-run every check on the final tree, rewrite `docs/DEVELOPMENT_STATUS.md` into its
gate-ready form (gate-readiness matrix G1 to G8 and EXT1), consolidate `docs/KNOWN_ISSUES.md`, extend
`README.md`, and log a cross-document consistency check.

Write scope: `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`, this handover and
`development/autonomy/evidence/00-status-docs/**`. Never edit decisions, budgets or measured values.

## State at this checkpoint

- **Evidence of session 1 is complete and unchanged**: `COMMANDS.md` sections 1 to 11 (import, tests, both boot
  runs, the benchmark smoke run, two budget comparisons, the preservation diff, git status), `boot_final_1080p.png`,
  `bench_final_smoke.json` and `.png`, `consistency_probe.gd` with its output, `consistency_check.md` (state of
  session 1). `git status --short` at the start of session 2 equals the end of session 1: nothing outside the
  evidence folder changed, so the runs of step 1 need no repeat.
- **Done in session 2: `docs/KNOWN_ISSUES.md` is consolidated** (whole file written). Sections: A BLOCKED
  (KI-003 to KI-008), B UNVERIFIED (KI-009 to KI-014, KI-028, KI-030), C OPEN (13 entries: KI-017 to KI-027, KI-029,
  KI-031), D open documentation and review follow-ups
  (**new: KI-032 to KI-037 are C-1 to C-7** with C-3 and C-4 together in KI-034; KI-038 the settings test;
  KI-039 nested probe projects; KI-040 review observations for later plans), E resolved (KI-001, KI-002,
  KI-015, KI-016), F not listed here. Counts stated in the file: 6 BLOCKED, 8 UNVERIFIED, 22 OPEN, 4 resolved.
- **Promises of that file that the next session must keep**: it cites "row G5 of the gate-readiness matrix" of
  `docs/DEVELOPMENT_STATUS.md`, findings "C-1 to C-7" of `consistency_check.md` (the file still holds C-1 to C-4
  only) and `COMMANDS.md` sections 3 to 6, 8 and 12 of this task (all exist).
- `COMMANDS.md` now has sections 12 (`git ls-files` of the nested probe projects), 13 (import exit 0; tests
  `TESTS_SUMMARY suites=14 tests=142 failed=0`; `git status --short --untracked-files=all`, all after the
  rewrite of `docs/KNOWN_ISSUES.md`) and 14 (what is still owed).
- `docs/DEVELOPMENT_STATUS.md` and `README.md` are **untouched**. No splice script and no part file exists yet.

## Facts gathered in session 2 (so that they need no second reading)

- **Rule for G5** (no separate review of a plan task or a non-major task): D-008 "Every major build and every
  O/S build gets an independent Fable max review"; D-012 (the reviewer judges a snapshot; "Builders never
  self-approve"); 13 section 2 (the builder does "not accept its own major deliverable"); 11 section F (13 is
  applied "to each major deliverable and every phase"); plan section 3 item 4, section 6 row G5 and risk R16.
  All eight `00-*` tasks are F class. Gate prerequisites in the ledger: `PLAN-00` and the eight `00-*` tasks.
- **Review records** (`development/autonomy/reviews/`, all `valid` true): `REV-00-technical-plan-1.json`
  NEEDS_FIX at `dfe532c` (2026-12-22, two minor issues ISS-1 and ISS-2), `-2.json` PASS at `db960dd` (0 issues);
  `REV-00-executable-baseline-1.json` PASS at `297de51` (2026-12-22); `REV-00-benchmark-harness-1.json` PASS at
  `e850566` (2026-12-22); `REV-00-renderer-selection-1.json` PASS at `197a8df` (2026-12-23);
  `REV-00-performance-baseline-1.json` PASS at `7daf8f9` (2026-12-23). Every PASS record lists 0 issues.
  Follow-ups named by reviewers, none blocking: a documentation task for `docs/ARCHITECTURE.md` and the TD-018
  note "before GATE-00" (executable baseline); tighten `test_every_added_setting_is_named_by_a_decision`;
  where `UserArgs` lives (Phase 01 plan); the KI-026 follow-up and the denied `tools/dev/export` (KI-030)
  before the Phase 01 gate (performance baseline); V01 in plan row 07 and Interface 07 (Phase 07 plan).
- **Findings in documents outside the scope, all confirmed by reading the lines** (not edited; they go into
  `docs/KNOWN_ISSUES.md` and `consistency_check.md`):
  - C-1 `docs/ARCHITECTURE.md`: lines 4 to 7 and 47 to 49, 53, 58 (section 1.1, "State on 2026-12-22": `scripts/`,
    `scenes/`, `resources/`, `tests/`, `export_presets.cfg` "Does not exist"), line 83 (`scripts/boot` lists
    `boot.gd` only, not `user_args.gd`), lines 625 to 626 and 638 to 640 (section 5: test harness, boot scene and
    benchmark harness "not implemented").
  - C-2 `docs/TECHNICAL_PLAN.md` TD-018 (lines 552 to 569): no note "superseded by", although TD-023 and TD-025
    each supersede one sentence and TD-022 records an exception (section 0 asks for the note).
  - C-3 same document, section 6, line 941 ("Status on 2026-12-22"): "not yet exercised by a worker (A-012)";
    A-012 is superseded by A-042.
  - C-4 same document, section 4, line 888: "the decided additions (TD-010, TD-012)" without TD-021;
    `tests/project/test_project_settings.gd` line 99 also asserts the main scene of TD-021.
  - C-5 `docs/DEVELOPMENT_ROADMAP.md`: the state columns are dated 2026-12-22 (section 1 Phase 00 "In
    progress"; section 2 task 3 "In progress", tasks 4 to 8 "Not started"; section 3 says `docs/TESTING_GUIDE.md`,
    `docs/PERFORMANCE_REPORT.md` and `docs/PERFORMANCE_BUDGETS.md` do not exist; lines 128 to 131 say
    `docs/BENCHMARKING.md` and `docs/RENDERER_DECISION.md` do not exist yet; section 4 export row "No worker has
    used them"). Its section 6 says a gate changes these columns.
  - C-6 `docs/PERFORMANCE_REPORT.md` line 664: "Independent review of this entry: Not done yet" (the PASS
    record exists since 2026-12-23).
  - C-7 `docs/RENDERER_DECISION.md` line 620: "The decision has not been reviewed independently yet" (the PASS
    record exists since 2026-12-23).
  - Dated and correct for its date, listed for the reader only: `docs/TESTING_GUIDE.md` sections 1 and 2 quote
    the run of 2026-12-22 (8 suites, 70 tests); the final tree has 14 suites and 142 tests.
- **Command forms** read: `docs/TESTING_GUIDE.md` section 1 and `docs/BENCHMARKING.md` sections 5.2, 9 and 12
  use the same forms as `COMMANDS.md` of this task.
- Proposals of build tasks are not applied to the ledger automatically (the KI-026 follow-up of
  `00-performance-baseline` is not in `tasks.json`); a documentation follow-up for C-1 to C-7 is still worth
  proposing in the structured output.

## Exact next action

Read first: this handover, then `docs/KNOWN_ISSUES.md` (for the ids), `COMMANDS.md` and `consistency_check.md`
of the evidence folder, and `docs/DEVELOPMENT_STATUS.md`. Do not read the pack, the review records or the other
documents again: the facts are in the section above. Keep the reading short, the writing is the work.

1. **Done.** `docs/KNOWN_ISSUES.md` (see "State").
2. `docs/DEVELOPMENT_STATUS.md`: new head and new closing section, the task-log rows kept as written. Cheapest
   way: write the new parts as files in the evidence folder and splice them with a small typed script
   (`tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/<name>.gd`), because the
   Edit tool would need the whole old head as its search text. The script keeps the text from the heading
   "## Phase 00 task log" up to the heading "## Where to look", puts the new head before it and the new closing
   section after it, inserts the note below "Each Phase 00 task adds one row." and appends this task's row
   after the last table row; it normalises line ends to LF. Engine API already checked in
   `.godot/engine_docs/doc/classes/`: `FileAccess.get_file_as_string`, `FileAccess.open`, `store_string`,
   `close`, `String.find`, `rfind`, `substr`, `replace`, `length`. The old "Corrections made by
   `00-repo-audit`" table is not repeated in the new head: say that it stands in the committed version
   (`git show de0d621:docs/DEVELOPMENT_STATUS.md`). Content as listed in the session-1 plan:
   summary, what exists, verified environment, final verification table (commands and results of `COMMANDS.md`
   sections 2 to 9), links, known issues and external dependencies, next steps (Phase 01 per 05 plus the duties
   recorded in Phase 00), the matrix G1 to G8 and EXT1, the note above the task log, this task's own row.
3. `README.md`: keep the twelve lines; add import, run, test and benchmark commands and the document links.
4. Re-run the probe, finish `consistency_check.md` (replace the state note, add C-5 to C-7, complete section
   7), run `tools/dev/import`, `tools/dev/run_tests`, `git status --short`; append all to `COMMANDS.md` as
   sections 15 onward (replace its section 14 "still owed"); update this handover; return the structured
   output. In the structured output, propose one documentation follow-up task for KI-032 to KI-037 (scope:
   `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_ROADMAP.md`, the review rows of
   `docs/PERFORMANCE_REPORT.md` and `docs/RENDERER_DECISION.md`; state and note updates only, no decision,
   budget or measured value).

## Open problems

- None that blocks. Context is the limit: if this session must stop, the next one starts at the first
  unfinished step above and needs to read only this handover, `COMMANDS.md`, `consistency_check.md` and the
  three scope files.
