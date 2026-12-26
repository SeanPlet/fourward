# REV-02-status-docs: reviewer command log

Reviewer session 1, 2026-12-26, HEAD 10729bc1cef6, reviewed snapshot 0746e0f425fbeaa4d8f23976c2461bec80248f0d.
Commands are run from the repository root, one per call. Outcomes are recorded below as they are obtained.

| # | Command | Outcome |
|---|---|---|
| 1 | `git status --short` | 8 modified (README, 3 ledger files, 4 docs) + untracked SD2 folder and handover; matches COMMANDS section 13 |
| 2 | `git rev-parse HEAD` | 10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3 |
| 3 | `git diff --stat HEAD` | 8 files; scope docs README 64, ROADMAP 20, STATUS 204, GAME_DESIGN 266, KNOWN_ISSUES 57 (same as COMMANDS section 11); ledger files grew since (supervisor) |
| 4 | `git diff HEAD -U0 --output=.../status_U0.diff -- docs/DEVELOPMENT_STATUS.md` (and other_docs.diff, game_design.diff) | Diffs saved in this folder; STATUS: new head (170 lines), Phase 01 head headings renamed to "(record)", one task-log row, "Where to look" refreshed; no build-task log row rewritten |
| 5 | `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout DONE; no `SCRIPT ERROR:` / `Parse Error:` |
| 6 | `tools/dev/run_tests` | Exit 0; `TESTS_DURATION run_msec=60337`; `TESTS_INFO passed=868 skipped=0 engine_warnings=0`; `TESTS_SUMMARY suites=118 tests=868 failed=0`; `TESTS_LONG held_back=16 included=0`; no `SCRIPT ERROR:` / `Parse Error:`. run_msec is 0.337 s over 60 s (KI-066, G5 matter, documented by the task) |
| 7 | `tools/dev/godot --headless -- --smoke-frames=120` | Exit 0; `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 ...` identical to SD2 section 4 |
| 8 | `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/REV-02-status-docs/finish_runs.jsonl` | Exit 0; 10 FINISH_RUN lines, all clean, tick 3794, fraction 0.537312303970785; final hashes identical to SD2/finish_runs.jsonl; `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0` |
| 9 | `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/REV-02-status-docs/skill_guards.jsonl` | Exit 0; `SKILL_GUARDS_SUMMARY ... "failed":0,"lines":304,"msec":79958,"passed":304,"verdict":"pass"`; scenario counts identical to SD2 section 6 |
| 10 | `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/REV-02-status-docs/skill_comparison.jsonl` | Exit 0; verdict pass; 9.731716703021288 % at 60 (3794 vs 3442), 9.727692075103645 % at 120 (7589 vs 6885); boosts 19, flow_granted 775, flow_spent 760, effective_speed 14.4, same_as_committed true |
| 11 | Grep `"verdict":"pass"` in SD2/skill_guards.jsonl | 305 lines (304 scenario lines + summary) |
| 12 | Grep SD2/skill_comparison.jsonl | line 9 `"g2_pass":true`, `"same_as_committed":true`; line 10 `"verdict":"pass"` |
| 13 | `grep -c "\"status\": \"CLOSED" development/autonomy/QUALITY_ISSUES.json` / `grep -c "\"status\""` | 36 / 36 |
| 14 | `grep -n -o "^\| KI-[0-9][0-9][0-9] \|" docs/KNOWN_ISSUES.md` | A 6, B 9, C 30, D 4, E 23 = 72; IDs 001-072 all present |
| 15 | Grep `tasks.json` roots/status | PLAN-02 and tasks 02-test-time-budget .. 02-phase02-performance PASSED; fix1-2 PASSED "checks passed; awaiting lineage re-review"; 02-status-docs REVIEW; GATE-02 PENDING |
| 16 | Grep reviews `REV-02-*.json` verdict | 14 records; verdicts as listed in STATUS G4 |
| 17 | `git log --oneline -30` | commits b3eb723 afd5ddb cbc269f f08ff9a c67ebbd a42fd72 aba8860 ed9cab9 a23db22 0f4f098 10729bc a0948a0 all present |
| 18 | Read flow_capture.log; opened c07 overdrive-active, g06 low-barricade, cmp_c07_page-07 | Real in-engine captures labelled TEMPORARY ASSETS; FLOW_CAPTURE_RESULT shots=15 comparisons=6 saved=21 of=21 failed_checks=0 |
| 19 | Grep resources (camera, ui, maps) | vertical_fov 62, shake 0.06/0.35/17/23, flash_seconds 0.3, flow_segments 10, ramp start 642 lip 648 lip height 0.8 landing 648-672; greybox_opportunities 41 actions (22 + 19) -- values correct but several have no row in consistency_check.md |
