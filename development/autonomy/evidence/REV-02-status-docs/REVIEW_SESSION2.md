# REV-02-status-docs: reviewer session 2 (re-review after 02-status-docs-fix1-1 and fix1-2)

Reviewed snapshot 9462c8df9ba3510c4d50b4f03f6a66fed2a74db3 (a commit object), HEAD 10729bc1cef6. Session 1 reviewed
0746e0f (NEEDS_FIX, REV-02-SD-1..7). This file is the session-2 checkpoint and command log. VERDICT: NEEDS_FIX (AC3).

| # | Command | Outcome |
|---|---|---|
| S2-1 | `git status --short` | 9 modified (5 scope docs + 4 supervisor ledger files: HANDOVER.md, QUALITY_ISSUES.json, RUN_LOG.jsonl, tasks.json); untracked: evidence 02-status-docs, -fix1-1, -fix1-2, REV-02-status-docs, 4 handovers, reviews/REV-02-status-docs-1.json |
| S2-2 | `git rev-parse HEAD` | 10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3 |
| S2-3 | `git diff --stat HEAD` | README 64, ledger (HANDOVER 8, QUALITY_ISSUES 129, RUN_LOG 33, tasks 673), ROADMAP 20, STATUS 204, GAME_DESIGN 267, KNOWN_ISSUES 61; 9 files, 1362+/97-; nothing under scripts/ scenes/ resources/ tests/ assets/, no TECHNICAL_PLAN / PERFORMANCE_* |
| S2-4 | `git cat-file -t 9462c8df...` | commit |
| S2-5 | `git diff HEAD -U0 --output=.../s2_docs_U0.diff -- <5 docs>` | saved, 697 lines, read in full |
| S2-6 | Read consistency_check.md | 91 rows (53 + 38 of fix1-1, sections 7-10). Its own preamble: the repair pass read "the STATUS head (lines 1 to 120), GAME_DESIGN sections 10 to 16, the KNOWN_ISSUES header and section I, and the ROADMAP state cells" |
| S2-7 | Grep consistency_check for uncovered statements | No row for: ebbf65c, D-029, D-016, the 18 m/s cap, i7-8700K / RTX 3080 Ti / Windows 10.0.19045 / 4.8.stable, g3_recovery_script 8 lines, "three repair campaigns", "nine multimeshes ... 36 to 12", "sections 0, 2, 3, 5, 6, 8 and 9", APPROACH_M 12 m, "16-bit mono", "priorities SKILL, ALERT and HAZARD", "56.4 s", "line 1267", "as before Phase 02", "12 and 18 m/s ... 5 s sequences", Phase 03-10 tasks PENDING / PLAN-03, KI-023 "a full race and five races", KI-027 "no RAM figure" |
| S2-8 | Grep REV-02-phase02-performance-2.json reviewed_sha | ebbf65c945ea... -> STATUS "at ebbf65c" correct, uncovered |
| S2-9 | Grep SD2/skill_guards.jsonl g3_recovery_script | lines 297-305 (8 scenario lines + summary) -> "8 lines" correct, uncovered |
| S2-10 | Grep APPROACH_M in *.gd/*.tres | tests/flow/opportunity_author.gd:18 `const APPROACH_M: float = 12.0` -> correct, uncovered |
| S2-11 | Grep SD2/rendered_finish_runs.jsonl max_ticks_in_frame | 4 on line 1, 1 on lines 2-10 -> correct |
| S2-12 | Grep EV/02-skilled-vs-safe/COMMANDS.md run_msec=56377 | line 446 -> "56.4 s" correct, uncovered |
| S2-13 | Grep KNOWN_ISSUES "over 33 ms"; Read EV/02-phase02-performance-fix1-2/tables3.md 636-647 | Primary source EXISTS (tables3.md 638-646: 5 runs, 1 frame each over 33 ms, race 1, inside first 1.0 s); consistency row 82 says "Not re-found in a primary file" and rests on other documents -> AC3 rule violated though the fact is correct |
| S2-14 | Grep "^## " docs/GAME_DESIGN.md | diff changes sections 0, 2, 3, 5, 6, 7 (line 213), 8, 9 and 16; header claims "sections 0, 2, 3, 5, 6, 8 and 9 brought up to date" |
| S2-15 | (denied) Bash `grep -n -o ... docs/KNOWN_ISSUES.md` | Permission denied (no approval surface); used the Grep tool instead |
| S2-16 | `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout DONE; no SCRIPT ERROR / Parse Error |
| S2-17 | `tools/dev/run_tests` | Exit 0; TESTS_SUMMARY suites=118 tests=868 failed=0; TESTS_INFO passed=868 skipped=0 engine_warnings=0; TESTS_DURATION run_msec=59502; TESTS_LONG held_back=16; only the 3 probe ERROR blocks; no SCRIPT ERROR / Parse Error |
| S2-18 | Grep/Read 02-status-docs/COMMANDS.md sections 5, 7, 12, 13, 14 | SD-7 repaired: 10 FINISH_RUN lines, full SKILL_COMPARISON line, full import output printed; section 14 records fix1-2 runs (run_msec 59910) |
| S2-19 | Grep 15+ pack fragments in 01 / 05 / 08 / MASTER | All quotes of GAME_DESIGN 10-15 verbatim except section 15 "reduced flashes, effects, speed lines and camera shake" (01 line 80: "Reduced flashes, effects, speed lines, camera shake."); section 11 quote now verbatim (01 line 49) |
| S2-20 | Grep STATUS "two runs of this task" | line 118 (G5 open cell): "two runs of this task were 0.246 s and 0.234 s under it, one 0.209 s over it" -> fourth run (59868, 0.132 s under) missing |
| S2-21 | Grep stress.json context | cpu i7-8700K, os 10.0.19045, engine 4.8-stable (steam): STATUS environment correct, uncovered |
| S2-22 | Grep movement_config.tres; DECISIONS.md D-014/016/029/030; DEFERRED.md; FLOW_SYSTEM.md 1265-1268 | speed_cap_mps 18.0; D-016 "never reduces quality or scope to finish sooner"; D-029 follow-up repair; "nine multimeshes / 36 to 12" only in docs (KNOWN_ISSUES 317, PERFORMANCE_REPORT 3933), not DEFERRED.md |
| S2-23 | Grep KNOWN_ISSUES last cells of section C/I | KI-064/066/067/069/071 owners consistent between C and I (SD-5 repaired) |
| S2-24 | Grep DEVELOPMENT_STATUS "^## " | head spans lines 3-164 (Known issues 123, Next steps 147, record 165) -> the repair pass (lines 1-120) skipped 121-164 |
| S2-25 | Read c06_flow-hud_gold-step and cmp_c05_page-06 | Real in-engine captures at 10729bc with the TEMPORARY ASSETS / not final art banner; panel 10 segments, marker after 4, GOLD STEP +10 FLOW, three pips; comparison lists known differences with owning phases |

## Result
- SD-2, SD-5, SD-6, SD-7 repaired. SD-3 repaired for section 11 and the MASTER 6 citation, but the new 01 quotation in
  section 15 is not verbatim. SD-4 repaired except the G5 "Open" cell (STATUS line 118). SD-1 partly repaired: rows
  54-91 added, but the pass skipped STATUS lines 121-164 and GAME_DESIGN sections 0-9 and missed many statements;
  row 82 still rests on documents only.
- AC1, AC2, AC4, AC5, AC6, AC7, AC8, AC9 pass (minor issues listed); AC3 FAIL -> NEEDS_FIX.
