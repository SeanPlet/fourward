# REV-01-status-docs — session 2 findings (re-review after repairs fix1-1 and fix1-2)

Reviewed task `01-status-docs`, snapshot `bac4d8dad281acc81823335f9f6f7a140eefd892`, HEAD `71e8c7abd177` (uncommitted
tree). Reviewer: claude-opus-5-5, effort max. Verdict: **NEEDS_FIX** (five minor issues; one is a recurrence).

## Commands run by the reviewer (repository root, one command per call)

| Command | Outcome |
|---|---|
| `git rev-parse HEAD` | `71e8c7abd1774bf6cae173e49b3e67bd7e92c057` |
| `git status --short` and `--untracked-files=all` | Modified: README, ROADMAP, STATUS, KNOWN_ISSUES and the supervisor ledgers (HANDOVER, QUALITY_ISSUES, RUN_LOG, tasks). Untracked: GAME_DESIGN, the evidence folders of the task, its two repairs and this review, the four handovers, the review record |
| `git diff --stat HEAD` | 8 files: 4 scope documents and 4 supervisor ledgers. Nothing under scripts/, scenes/, resources/, tests/ or assets/; TECHNICAL_PLAN, PERFORMANCE_REPORT and PERFORMANCE_BUDGETS are unchanged |
| `git diff HEAD -U0 --output=…/s2_status_diff_u0.txt -- docs/DEVELOPMENT_STATUS.md` | The fix1-2 scoping sentence is present. The "Documents" row changed from "'Where to look' at the end of this file" to "'Where to look' at the end of the README" |
| `git show HEAD:README.md` | The committed README also has no "Where to look" section |
| `git show HEAD:docs/DEVELOPMENT_STATUS.md --output=…` | Printed to stdout; `s2_status_at_head.md` stayed empty. Reading the persisted output was denied and was not retried |
| `git ls-files development/autonomy/handovers` | Handovers are tracked, so the new handover files will be committed |
| `tools/dev/import` | Exit 0. Only the progress lines; no ERROR, WARNING, Parse Error or SCRIPT ERROR line |
| `tools/dev/run_tests` | Exit 0. `TESTS_SUMMARY suites=86 tests=703 failed=0`, `run_msec=57570`, `engine_warnings=0`. The only ERROR blocks are the three deliberate probes; no SCRIPT ERROR or Parse Error line |

Image opened: `evidence/01-status-docs/captures/g11_greybox-race_finish_1920x1080.png`. It shows FINISH 01:00.242 with
a RESTART button in the end panel, the corner HUD (1ST / 1, RACE 1, the time, a progress bar with checkpoint ticks, an
empty FLOW panel, 043 KM/H) and the TEMPORARY ASSET label. This matches GAME_DESIGN sections 5 and 8.

## Repairs of session 1 issues, checked on disk
- I1 fixed: KNOWN_ISSUES section G has a KI-042 row and "(22; KI-042 to KI-063 …)", and STATUS gives 22. Counted by
  Grep: A 6, B 9, C 29 + D 3 = 32 OPEN, E 16; 63 in total.
- I2 fixed: GAME_DESIGN names the five cited-table suites. A Grep of tests/ finds the input and HUD values only used,
  changed in cases or range-checked.
- I3 fixed: `scripts/ui/hud_end_panel.gd` builds Restart and gives it the focus. GAME_DESIGN sections 5 and 8
  describe it, and g11 shows it.
- I4 fixed: the section 4 sentence matches `tests/data/test_obstacle_data.gd` (`returns` true; back and forth).
- I5 partly fixed: the rows that rested only on TECHNICAL_PLAN now name files. Every per-suite count in the four
  documents matches the TEST_SUITE lines of `COMMANDS.md` section 3. Residual gaps: see issue 5.
- I6 fixed: there is a dated scoping sentence in the Phase 00 task-log intro.
- I7 fixed in `handovers/01-status-docs.md` (line 19 is now `%TEMP%\…`), but the defect recurs (issue 1).

## Issues (all minor)
1. `handover-user-profile-path` (recurrence): the new file `development/autonomy/handovers/01-status-docs-fix1-2.md`
   line 10 holds `C:\Users\<owner first name>\AppData\...`. Handovers are tracked, the remote is public, and D-003
   requires home paths to be redacted.
2. `status-documents-row-where-to-look-wrong`: STATUS line 51 (row "Documents") cites "'Where to look' at the end of
   the README". The README has no such section; it is at the end of STATUS. This task introduced the error: the old row
   said "of this file".
3. `status-known-issues-count-section-reference-wrong`: STATUS lines 127-128 give 63 entries as "the count of its
   section 'Count'". KNOWN_ISSUES has no section "Count". The only count paragraph in its body, line 126 under "Status
   values", says "Count on 2026-12-23 (after task 01-sim-core-movement) … 41 entries" and was not updated or marked as
   superseded by the consolidation. The 63 count is in the header note at lines 102-109.
4. `status-where-to-look-architecture-design-only-stale`: STATUS "Where to look" (lines 332-333) still calls
   `docs/ARCHITECTURE.md` "(design only)". ARCHITECTURE's status line and section 5 record the modules of Phase 01 as
   built, and the README rewritten by this task says "with the state of each module".
5. `consistency-check-incomplete-and-indirect` (residual): consistency_check row 51 ("`tools/dev/export` call denied
   to three tasks") is supported only by the text of KNOWN_ISSUES KI-030, not by the COMMANDS.md of the tasks that
   were denied. Statements with a count or result that the check does not list:
   - STATUS / GAME_DESIGN "four colour variants"
   - STATUS "one preset, `Windows Desktop`"
   - GAME_DESIGN "a lane change takes 10 ticks (0.167 s) and the coyote time 5 ticks (0.083 s)"
   - GAME_DESIGN "the HUD costs about as much p99 as the four racers"
   - README "about 11 minutes" and "about 65 s"
   - STATUS EXT1 "stable 60 FPS, 16.67 ms, 1 % low of at least 50 FPS"
   The reviewer found these facts consistent with other records (task-log rows 312, 314 and 317; COMMANDS section 7
   wall times). The defect is the sourcing.

No code, test, decision, budget or measured value needs to change. The repair touches STATUS, KNOWN_ISSUES (the body
count paragraph), consistency_check.md and the fix1-2 handover only.
