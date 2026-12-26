# Commands of task 02-status-docs-fix1-1 (repair of REV-02-status-docs, cycle 1)

Run from the repository root on 2026-12-26 at HEAD `10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3` (the repair task edits
documents only; no code, test, tunable, budget or measured value is changed). Edited files: `README.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `docs/GAME_DESIGN.md` and
`development/autonomy/evidence/02-status-docs/consistency_check.md`.

## 1. Tree

`git rev-parse HEAD` -> `10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3`

`git status --short` (after the last edit):

```
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/QUALITY_ISSUES.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/GAME_DESIGN.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/02-status-docs/
?? development/autonomy/evidence/REV-02-status-docs/
?? development/autonomy/handovers/02-status-docs-fix1-1.md
?? development/autonomy/handovers/02-status-docs.md
?? development/autonomy/handovers/REV-02-status-docs.md
?? development/autonomy/reviews/REV-02-status-docs-1.json
```

(The `02-status-docs-fix1-1` evidence folder is created by this file; the status was read before it existed.)

`git diff --stat` (after the last edit): README.md 64, DEVELOPMENT_ROADMAP.md 20, DEVELOPMENT_STATUS.md 204,
GAME_DESIGN.md 267, KNOWN_ISSUES.md 61 lines changed, plus the supervisor's four ledger files; 9 files changed, 1186
insertions, 95 deletions. No file under `scripts/`, `scenes/`, `resources/`, `tests/`, `assets/`, no
`docs/TECHNICAL_PLAN.md`, `docs/PERFORMANCE_REPORT.md` or `docs/PERFORMANCE_BUDGETS.md` appears in the list.

## 2. `tools/dev/import` (first run, before the edits of the documents)

Exit 0. Output: the banner `Godot Engine v4.8.stable.steam.6b1d9928d`, the five steps of `first_scan_filesystem`
ending `[ DONE ] first_scan_filesystem`, the five steps of `loading_editor_layout` ending `[ DONE ]
loading_editor_layout`. No `SCRIPT ERROR:` or `Parse Error:` line.

## 3. `tools/dev/import` (after the last edit of the documents)

Exit 0, the same output as section 2 (both steps DONE; no `SCRIPT ERROR:` or `Parse Error:` line).

## 4. `tools/dev/run_tests` (after the last edit of the documents)

Exit 0. The output had 118 `TEST_SUITE` lines, each `failed=0 skipped=0`, and three `ERROR:` blocks that tests provoke
on purpose: `probe error of the error log test` and `probe error after the log was removed`
(`tests/app/test_scripted_race_runs.gd`, lines 201 and 209) and `RacerVisual: the model scene
res://scenes/characters/no_such_racer.tscn does not exist` (`tests/racers/test_racer_visual.gd`, line 141). No
`SCRIPT ERROR:` or `Parse Error:` line. The per-suite lines are not copied here; the closing lines verbatim:

```
TESTS_SLOWEST rank=1 msec=5357 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4911 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3040 suite=res://tests/hygiene/test_scripts.gd
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59692 since_engine_start_msec=59888
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

This was the first run of the repair (before its last edit of `docs/KNOWN_ISSUES.md`, the pointer sentence of KI-066).

**Run after the last edit** (second `tools/dev/import`, exit 0 and the same output as section 2, then a second
`tools/dev/run_tests`): exit 0, 118 `TEST_SUITE` lines with `failed=0 skipped=0`, the same three probe `ERROR:` blocks,
no `SCRIPT ERROR:` or `Parse Error:` line, and the closing lines

```
TESTS_LONG held_back=16 included=0
TESTS_DURATION run_msec=59789 since_engine_start_msec=60010
TESTS_INFO passed=868 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=118 tests=868 failed=0
```

`run_msec=59789` is 0.211 s under the 60 s limit of `docs/TESTING_GUIDE.md` section 1 (the first run above, 59692,
0.308 s under). KI-066 stays OPEN: the four runs of `02-status-docs` read 59754, 60209, 59766 and 59868, and the two
runs of this repair 59692 and 59789; the limit is not enforced by the runner. Lines of the output that the
documents cite and that this run printed again: `KI_056_LANE_FRAMES lane_changes=32 seen_at_once=18
one_frame_later=14`; `RACER_EFFECTS_CAPS ... caps={ &"sparks": 24, &"pips": 3, &"trail": 20, &"accent": 20 }`;
`FLOW_HUD_WIDEST width=500.0 limit=512`; `TEST_SUITE res://tests/flow/test_skill_opportunities.gd tests=5 failed=0`;
`test_trick_landing.gd tests=16`; `test_flow_defaults.gd tests=11`; `test_skilled_vs_safe.gd tests=5`.

## 5. `tools/dev/godot --headless -- --smoke-frames=120`

Exit 0. Output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

## 6. Not re-run by this repair

The ten-finish command, the guard tool, its control, the comparison tool and the README commands are those of
`02-status-docs` (its `COMMANDS.md` sections 5 to 10 and `finish_runs.jsonl`, `skill_guards.jsonl`,
`skill_comparison.jsonl` in its folder); nothing that they measure is touched by documents. The repair reads further
primary evidence (data files, tests, `EV/02-skilled-vs-safe/experiments/*.jsonl`, `EV/02-flow-audio-cues/COMMANDS.md`,
`EV/02-test-time-budget/COMMANDS.md`, `EV/02-flow-hud-feedback/COMMANDS.md`); the files and lines are the rows 54 to 89 of
`development/autonomy/evidence/02-status-docs/consistency_check.md`.

## 7. Defects and the edits that repair them

| Defect | Edit |
|---|---|
| REV-02-SD-1 | `consistency_check.md`: rows 4, 6 and 36 now name the evidence files of the recording tasks; rows 54 to 91 added with file and line sources (GAME_DESIGN, STATUS, README, KNOWN_ISSUES section I, ROADMAP cells). Row 82 (KI-043 "five frames over 33 ms") has no primary source found and is labelled so |
| REV-02-SD-2 | `docs/GAME_DESIGN.md` section 10 deviation table: the row on the crash rule with TD-046 items 1 and 2 |
| REV-02-SD-3 | `docs/GAME_DESIGN.md` section 11 quotes 01 verbatim ("Calculate timing relative to ..."); section 15 cites the shake to 01 "HUD and audiovisual feedback" and MASTER 6 only for the boost FOV and the offscreen indicators |
| REV-02-SD-4 | README, KNOWN_ISSUES (header, section H row, section I row), STATUS (head, rows 2 and G5, task-log row): the four runs 59754, 60209, 59766 and 59868 named, the fourth as the run after the last edit |
| REV-02-SD-5 | KNOWN_ISSUES section C rows KI-064 and KI-066: owning phase and "what unblocks it" now Phase 03; KI-066 got a dated note with the runs of `02-status-docs` and the pointer to this file. Also in section I, KI-066: a missing comma restored and the pointer to this file added. STATUS "What exists": "sections 10 to 15 new; section 16 renumbered" instead of "10 to 16 new" |
