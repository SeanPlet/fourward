# Handover: 00-status-docs

_Session 3, 2026-12-23, repository HEAD `de0d621` on `dev/fourward-autonomy`. Sessions 1 and 2 ended partial at
the supervisor's context limit. This file is updated after each step of session 3._

## Goal

Close Phase 00 for its gate: re-run every check on the final tree, rewrite `docs/DEVELOPMENT_STATUS.md` into its
gate-ready form (gate-readiness matrix G1 to G8 and EXT1), consolidate `docs/KNOWN_ISSUES.md`, extend
`README.md`, and log a cross-document consistency check.

Write scope: `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`, this handover and
`development/autonomy/evidence/00-status-docs/**`. Never edit decisions, budgets or measured values.

## Steps and their state

1. **Done (session 1).** The runs of step 1 of the task: `COMMANDS.md` sections 1 to 9, `boot_final_1080p.png`,
   `bench_final_smoke.json` and `.png`. Do not repeat the rendered runs: section 6 quotes the values of the
   result file.
2. **Done (session 2).** `docs/KNOWN_ISSUES.md` consolidated (KI-032 to KI-040 new; 6 BLOCKED, 8 UNVERIFIED,
   22 OPEN, 4 resolved). It cites "row G5 of the gate-readiness matrix" and findings "C-1 to C-7".
3. **Done (session 3).** Facts for the status document: `COMMANDS.md` section 14 (review records, first-commit
   files, tracked files, wrappers, history of the budget files, tool versions, the preservation suites, what
   was read).
4. **In progress (session 3): `docs/DEVELOPMENT_STATUS.md`.** Method: the new head is inserted above the
   marker line `<!-- OLD-HEAD-BEGIN -->`; the old head (old Summary, Environment, Corrections, Known risks)
   still stands between that marker and the heading "## Phase 00 task log". When the new head is complete,
   `tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/cut_old_head.gd` removes
   the old head (it refuses unless both marks occur exactly once). Order of the new head: Summary, What
   exists, Verified environment, Final verification, Captures and linked documents, Gate-readiness matrix,
   Known issues and external dependencies, Next steps. Then: the note below the heading of the task log, the
   marked review notes in five rows, this task's own row, two more bullets in "Where to look".
   - Written so far: intro, Summary, What exists.
5. `README.md`: keep the twelve lines; add import, run, test and benchmark commands and Markdown links to the
   documents that exist.
6. Re-run the probe (`consistency_probe.gd`), finish `consistency_check.md` (final state, findings C-5 to C-7,
   command forms), then the closing runs as `COMMANDS.md` section 15 (probe) and section 16 (16.1 import, 16.2
   tests, 16.3 headless boot, 16.4 preservation diff, 16.5 `git diff --stat HEAD`, 16.6 `git status --short`).
   The status document already refers to "SD section 16" for the closing runs: keep these numbers.
7. Structured output: propose one documentation follow-up task for KI-032 to KI-037 (scope:
   `docs/ARCHITECTURE.md`, `docs/TECHNICAL_PLAN.md`, `docs/DEVELOPMENT_ROADMAP.md`, the review rows of
   `docs/PERFORMANCE_REPORT.md` and `docs/RENDERER_DECISION.md`; state and note updates only).

## Facts that the remaining steps need

- Rule for row G5: D-008 ("Every major build and every O/S build gets an independent Fable max review"),
  D-012 ("Builders never self-approve"), 13 section 2 (the builder does "not accept its own major
  deliverable"), 11 section F (13 is applied "to each major deliverable and every phase"), plan section 6 row
  G5 and risk R16.
- Review records and ledger rows: `consistency_check.md` section 3. `development/autonomy/BLOCKERS.md` has no
  entry; `development/autonomy/QUALITY_ISSUES.json` has ISS-1 and ISS-2, minor, `CLOSED_BY_PASSING_REVIEW`.
- Findings C-1 to C-7 in documents outside the scope: listed as KI-032 to KI-037 in `docs/KNOWN_ISSUES.md`;
  C-5 (`docs/DEVELOPMENT_ROADMAP.md` state columns dated 2026-12-22), C-6 (`docs/PERFORMANCE_REPORT.md` line
  664 "Independent review of this entry: Not done yet"), C-7 (`docs/RENDERER_DECISION.md` line 620 "has not
  been reviewed independently yet") are not yet in `consistency_check.md`.
- `check_runs.gd` of `00-performance-baseline` and of `00-renderer-selection` write into their own evidence
  folders: never run them from this task.
- Superseded assumptions in `docs/TECHNICAL_PLAN.md`: A-012 by A-042, A-018 by A-035, A-026 by A-036, A-029 by
  A-043, A-031 by A-037, A-032 by A-044, A-033 by A-038, A-034 by A-045.

## Open problems

- None that blocks.
