# REV-01-status-docs — session 5 findings (re-review after fix3-1 and fix3-2)

- Reviewed task: `01-status-docs`; snapshot `e40696781bf92a1144e5b35445817a064a1e8a00`; HEAD `71e8c7abd177` (uncommitted tree).
- Reviewer: claude-opus-5-5, effort max. **Verdict: PASS.** No open issue.

## Commands (repository root, one per call)

| Command | Outcome |
|---|---|
| `git status --short`; `git rev-parse HEAD` | Same paths as the task list; `71e8c7abd1774bf6cae173e49b3e67bd7e92c057` |
| `git diff 71e8c7a -U0 --output=…/s5_docs_diff_u0.txt -- README.md docs/DEVELOPMENT_STATUS.md docs/KNOWN_ISSUES.md` | Identical to `s4_docs_diff_u0.txt` and to `01-status-docs-fix3-2/docs_diff_u0.txt` |
| `git diff HEAD --output=…/s5_roadmap_diff.txt -- docs/DEVELOPMENT_ROADMAP.md` | Identical to `s4_roadmap_diff.txt`; only state columns, the section 2 intro and the paragraph after section 3 change |
| `tools/dev/import` | Exit 0, progress lines only |
| `tools/dev/run_tests` | Exit 0; `run_msec=57778`; `passed=703 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=86 tests=703 failed=0`; only the 3 probe ERROR blocks |
| `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=…/finish_runs_reviewer_s5.jsonl` | Exit 0; `races=10 clean=10 not_clean=0 tick_rate=60`; byte-identical to `SD/finish_runs.jsonl` |
| `claim_coverage.gd --mode=verify --diff=…/s5_docs_diff_u0.txt` | Exit 0; `units=476 rows=310 missing=0 stale=0 token_gaps=0 bad_ref=0 indirect=0 dup=0`; `COVERAGE_OK` |
| `claim_coverage.gd --mode=control`, then verify against the copy | `dropped=RM:8`; exit 1, `missing=1 rows=309` (the verifier is not vacuous) |
| `git diff --stat HEAD` | 8 files: 4 scope documents + 4 supervisor ledgers |
| `git status --short --untracked-files=all -- scripts scenes resources tests assets project.godot export_presets.cfg docs/TECHNICAL_PLAN.md docs/PERFORMANCE_REPORT.md docs/PERFORMANCE_BUDGETS.md docs/TESTING_GUIDE.md` | Empty |
| `git diff a731e76 -U0 --output=…/s5_ki_since_gate00_u0.txt -- docs/KNOWN_ISSUES.md` | Changed pre-Phase-01 rows = section G closed + changed lists exactly |
| `ls -d` of 38 matrix evidence paths | All exist |
| `git show -s 324716b`; `git log --oneline -1 4738bc3` | Both commits exist as the roadmap cites |
| Shell `grep` of pack 04 | Denied (needs approval); not retried; the Grep tool was used |

## Independent checks
- Per-area suite and test counts in STATUS and GAME_DESIGN equal the counts in my run output (703 in total, 18 areas).
- GAME_DESIGN tunables equal the resource files; pack clauses verified at 01 lines 23–33, MASTER 105 and 178, 04 lines 8–16, 08 line 28;
  TD-033 items 1 and 2 confirm the countdown and finish-grace deviations. Nothing of Phases 02 to 10 is described as built.
- Review records: 12 PASS for the 11 major builds; one minor issue (I1 of performance-baseline); 3 NEEDS_FIX records for this task.
- KNOWN_ISSUES: 6 + 9 + 29 + 3 + 16 = 63, each id once; S3-I2 (KI-039) and S3-I5 (KI-026) fixed; KI-063 is true.
- AC8 sweep: every "meets", "final" and "production" statement in the four documents is a negation.
- Images opened: `SD/captures/g12_greybox-race_collision-display_1920x1080.png` (collision wireframes, HUD shell, TEMPORARY ASSET label) and
  `SD/bench/stress_status_smoke.png` (PROTOTYPE label, four placeholder racers, empty FLOW panel; two racers share a lane = KI-057).

## Non-blocking observations
- STATUS G5 and row 318 list the repairs fix1-1 to fix3-1, not fix3-2. fix3-2 was still running when it last edited STATUS, and the text names the ledger as the source.
- The KNOWN_ISSUES note at lines 102–109 names KI-059 and KI-040 as changed, not KI-039. Section G records KI-039.
- The final-tree import and test output (SD section 12, fix3-2 section 7) is summarised exactly. The verbatim output is in SD sections 2–5, and the code is identical. The reviewer reproduced all four runs on the current tree.
