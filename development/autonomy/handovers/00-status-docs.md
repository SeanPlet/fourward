# Handover: 00-status-docs

_Session 1 ended on 2026-12-23 at the supervisor's 75 % context message, status **partial**. Repository HEAD
`de0d621` on `dev/fourward-autonomy`._

## Goal

Close Phase 00 for its gate: re-run every check on the final tree, rewrite `docs/DEVELOPMENT_STATUS.md` into its
gate-ready form (with the gate-readiness matrix G1 to G8 and the external criterion), consolidate
`docs/KNOWN_ISSUES.md`, extend `README.md`, and log a cross-document consistency check.

Write scope: `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md`, this handover and
`development/autonomy/evidence/00-status-docs/**`. Nothing else. Never edit decisions, budgets or measured values.

## State

**Done (step 1 and most of step 5 of the task).** The evidence folder
`development/autonomy/evidence/00-status-docs/` holds:

| File | Content |
|---|---|
| `COMMANDS.md` | Sections 1 to 10: every command of session 1 with its real output and exit status (start state, import, tests, headless boot, rendered boot, benchmark smoke run, two budget comparisons, preservation diff, end state, probe run, the three `TD` entries). Section 11 says what is still owed |
| `boot_final_1080p.png` | 1920x1080, opened: the engineering placeholder |
| `bench_final_smoke.json`, `bench_final_smoke.png` | Valid rendered measurement (p99 1.909 ms, 1 % low 454.33 FPS, editor build); capture opened: all seven layers |
| `consistency_probe.gd`, `consistency_probe_output.txt` | The probe and its complete record (496 lines) |
| `consistency_check.md` | The check as of session 1: results, ledger table for G5, scope search (40 hits, all read, none presents backlog scope as planned work), findings C-1 to C-4 in other documents, findings in the three scope files, and "still owed" |

Results of session 1 (all with exit status 0): import clean; `TESTS_SUMMARY suites=14 tests=142 failed=0`
(2.2 s); headless `BOOT_OK ... display=headless`; rendered `BOOT_OK ... root=1920x1080 ...
capture_size=1920x1080`; `BENCH_RESULT valid=true`; `BENCH_BUDGET_OK limits=17 breaches=0` and
`limits=2 breaches=0`; the diff against `d8ccdcf` shows only the seven added lines of `project.godot`
(TD-021, TD-012, TD-010).

**Not done: the three documents of the scope are untouched** (`git status --short --untracked-files=all` at the
end of session 1 lists only the supervisor's three ledgers, the seven evidence files above and this handover).

## Exact next action (fresh session)

Read first: this handover, `consistency_check.md` and `COMMANDS.md` of the evidence folder, then the three
scope files. Do not re-read the pack or the other documents in full, and do not repeat the runs of step 1
unless a file outside the evidence folder changed (check with `git status --short`).

1. **`docs/DEVELOPMENT_STATUS.md`.** Replace everything above the heading "## Phase 00 task log" by the
   gate-ready form, keep the task-log rows as their tasks wrote them, and replace the closing section "Where to
   look". Use Edit operations so that the long rows need not be retyped. New content, in this order:
   summary (Phase 00: all eight tasks written, seven accepted, this task closes it, gate review pending; do not
   predict the result); what exists (documents, tests: 14 suites and 142 tests, scenes `scenes/boot/boot.tscn`
   and `scenes/benchmark/benchmark.tscn`, the harness, the two budget files, `export_presets.cfg`); the verified
   environment (engine banner `4.8.stable.steam.6b1d9928d` and the context record of `bench_final_smoke.json`;
   keep "inherited, not re-verified" for Git, Python and Claude Code; D-024 pins a private engine copy); the
   final verification table with the exact commands and results of `COMMANDS.md` sections 2 to 9; links to
   the captures, `docs/PERFORMANCE_REPORT.md`, `docs/PERFORMANCE_BUDGETS.md`, `docs/RENDERER_DECISION.md`;
   known issues and external dependencies (link `docs/KNOWN_ISSUES.md`); next steps (Phase 01 per 05: greybox,
   one placeholder racer, lane movement, jump and slide, camera, speed, collision and finish, tick-based
   interfaces, HUD shell, representative corridor stress scene; plus the Phase 01 duties recorded in Phase 00:
   repeat the renderer comparison, derive the budgets again, confirm A-041 and the tick rate); the
   gate-readiness matrix (G1 to G8 and EXT1, each with evidence paths and repeatable commands; the G5 row
   from the table of `consistency_check.md` section 3, with the rule D-008, D-012, 13 section 2 and 11 section
   F for `PLAN-00`, `00-repo-audit`, `00-visual-reference-map` and `00-status-docs`; also name the repair task
   `00-technical-plan-fix1-1` and the review follow-ups C-1 to C-4 as open minor items, since G5 asks for "no
   open critical or major issue"). Above the task log add one note: rows are kept as written; where a row says
   "not reviewed independently yet", the verdict is in the G5 row. Append this task's own row.
   Label as unverified or external: lower-spec hardware (EXT1, never claimed), midrange agreement, Steam,
   profilers, human playtests, the wrapper `tools/dev/export` (KI-030), tool versions inherited from 00-A.
2. **`docs/KNOWN_ISSUES.md`.** Rewrite as the consolidated list: one table of entries with status BLOCKED,
   UNVERIFIED or OPEN (ids kept), and a separate table "Resolved, kept for the record" for KI-001, KI-002,
   KI-015 and KI-016 (the last two resolved by `00-executable-baseline`: TD-010 and TD-021 applied, 142 tests
   pass). Update KI-004 (D-025 names the classes as a delegated assumption; the owner's agreement stays open)
   and KI-010 (D-024 pins a private copy; the store client's setting stays unknown). Add new entries for C-1
   to C-4 (confirm C-1 with a Grep in `docs/ARCHITECTURE.md` first) and for the open review follow-up KI-026.
   It must include the exported-build (KI-026, KI-027, KI-030, KI-031), lower-spec (KI-003), midrange
   (KI-004), Steam (KI-005), profiler (KI-006) and human-playtest (KI-007) items. Remove nothing that is true.
3. **`README.md`.** Keep the existing twelve lines; add import, run, test and benchmark with the exact wrapper
   commands (`tools/dev/import`; `tools/dev/godot --headless -- --smoke-frames=120`; the rendered boot run;
   `tools/dev/run_tests`; the benchmark command of `docs/BENCHMARKING.md` section 5.2 and the two tools of its
   section 9) and links to the nine living documents that exist plus the other Phase 00 documents
   (`consistency_check.md` section 2 lists them).
4. Run the probe again, update `consistency_check.md` (replace the state note, complete section 7), then run
   `tools/dev/import`, `tools/dev/run_tests` and `git status --short`; append all to `COMMANDS.md` as sections
   12 onward; update this handover; return the structured output.

## Open problems

- None that blocks. The desktop was unlocked and both rendered runs worked in session 1.
- C-1 (`docs/ARCHITECTURE.md` stale about the harness and the boot scene) comes from the review record and was
  not re-read in session 1.
- The 55 path tokens in planned or git-ignored areas and the distinct command forms per document are in the
  probe output and were not read one by one.
