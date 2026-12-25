# Commands of task 01-status-docs-fix1-1 (repair of the review findings I1 to I5 of REV-01-status-docs)

Run on 2026-12-25 from the repository root, on the tree after the last edit of this task. The task changed documents
only (`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `docs/GAME_DESIGN.md`,
`development/autonomy/evidence/01-status-docs/consistency_check.md`). Outputs of the long runs are abbreviated where a
line is marked "(abbreviated)"; the summary lines are exact.

## 1. `tools/dev/import`

Exit 0. The output holds the progress lines of `first_scan_filesystem` and `loading_editor_layout`, both ending
`DONE`, and no `SCRIPT ERROR:` or `Parse Error:` line.

## 2. `tools/dev/run_tests`

Exit 0. No `SCRIPT ERROR:` and no `Parse Error:` line. 86 `TEST_SUITE` lines, each with `failed=0 skipped=0`. The three
`ERROR:` blocks are the probes that tests provoke (`tests/app/test_scripted_race_runs.gd:190` and `:198`,
`tests/racers/test_racer_visual.gd:141`), as in the earlier runs of this phase. Last three lines (exact):

```
TESTS_DURATION run_msec=56604 since_engine_start_msec=56789
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

56.6 s against the 60 s limit of the default run (KI-059 stays open; the earlier runs of the phase gave 57.2 and
57.6 s, so this run does not change the entry's statement that the margin is small).

## 3. `tools/dev/godot --headless -- --smoke-frames=120`

Exit 0. Output (exact):

```
BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none
```

## 4. `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-status-docs-fix1-1/finish_runs.jsonl`

Exit 0. Ten `FINISH_RUN` lines, each `"finish_tick":3794`, `"finish_fraction":0.537312303970785`, `"hits":0`,
`"falls":0`, `"recoveries":0`, `"stalled_ticks":0`, `"overlap_ticks":0`, `"engine_errors":0`, `"hashes_equal":true`,
`"problems":[]`, `"clean":true`. The final line (exact):

```
FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 out=res://development/autonomy/evidence/01-status-docs-fix1-1/finish_runs.jsonl
```

The log is `development/autonomy/evidence/01-status-docs-fix1-1/finish_runs.jsonl`. `final_hash` of `clean_01` to `clean_10`:
`23abd347a94d1d27`, `66782f5c00fb5108` (twice), `400ce517152ac8ad`, `772d7d0535dd12fb`, `6fc88bcfbbf6a706`,
`63771fbae7ed0387`, `1600036b8d4fce03`, `1752a8da8b33681f`, `1bae848fb88b7d61`.

## 5. `git rev-parse HEAD`

```
71e8c7abd1774bf6cae173e49b3e67bd7e92c057
```

## 6. `git status --short` (exact)

```
 M README.md
 M development/autonomy/HANDOVER.md
 M development/autonomy/QUALITY_ISSUES.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_ROADMAP.md
 M docs/DEVELOPMENT_STATUS.md
 M docs/KNOWN_ISSUES.md
?? development/autonomy/evidence/01-status-docs-fix1-1/
?? development/autonomy/evidence/01-status-docs/
?? development/autonomy/evidence/REV-01-status-docs/
?? development/autonomy/handovers/01-status-docs.md
?? development/autonomy/handovers/REV-01-status-docs.md
?? development/autonomy/reviews/REV-01-status-docs-1.json
?? docs/GAME_DESIGN.md
```

The files under `development/autonomy/` other than evidence and handovers are supervisor ledgers. No file under
`scripts/`, `scenes/`, `resources/`, `tests/` or `assets/` is changed, and neither is `docs/TECHNICAL_PLAN.md`,
`docs/PERFORMANCE_REPORT.md` or `docs/PERFORMANCE_BUDGETS.md`.

## 7. Not re-run in this task

The rendered commands of `README.md` (rendered boot, one scripted race, race capture, stress benchmark, budget checks, the
rendered ten-finish command) need an unlocked desktop and were run in task `01-status-docs` (its `COMMANDS.md` sections
6 and 7). This repair does not change `README.md`, so they were not run again; their results stay those recorded
there.

## 8. Defects and the edits that fix them

| Defect | Edit | Check |
|---|---|---|
| I1 KI-042 missing from the opened list | `docs/KNOWN_ISSUES.md` section G: header "Opened by Phase 01 (22; KI-042 to KI-063 ...)" and a KI-042 row (RESOLVED, section E, evidence, owning phase). `docs/DEVELOPMENT_STATUS.md`: "opened 22 entries (KI-042 to KI-063 ...)" in "Known issues" and "lists the 22 entries" in the task-log row of `01-status-docs`. `consistency_check.md` section 5. `git log --oneline -S"KI-042" -- docs/KNOWN_ISSUES.md` printed `87a509f` and `d44dec7` (added by `01-collision-recovery`, resolved by `01-race-simulation`) | Grep of the four documents and the check for `opened 21`, `Phase 01 (21)`, `lists the 21`: no match remains |
| I2 tunable-test overclaim | `docs/GAME_DESIGN.md` "Short names" paragraph names the five areas with a cited-table test and says input and HUD values are not checked against one | `tests/data/` holds five suites (Glob); Grep of the input and HUD tunables in `tests/` finds uses and range checks only |
| I3 HUD "asks for no interaction" | `docs/GAME_DESIGN.md` section 8 describes the Restart button, `offer_restart`, the focus, the menu context, the scripted runs without a button and the tests; section 5 gains a "Restart" row | `scripts/ui/hud_end_panel.gd`, `scripts/app/race_screen.gd`, `scripts/app/game_manager.gd` line 201, `tests/app/test_race_screen.gd` lines 249 to 298 read; TD-040 item 7 and TD-037 item 7 cited |
| I4 scheduled blocker returns omitted | `docs/GAME_DESIGN.md` section 4 hazard sentence: "and back again, without end (`returns = true`, TD-031 item 10; ...)" | `resources/obstacles/scheduled_blocker.tres` line 13 `returns = true` |
| I5 consistency check incomplete and indirect | `consistency_check.md` section 4: rows for the five obstacle files, the schedule, the ten actions and their keys (`project.godot`), `InputSettings` (`input_settings.gd`), the camera ranges and plan values (`test_camera_defaults.gd`), the seven event types (`race_events.gd`), 14 greybox and four stress scripts (file search), nine clips (`racer_clip_selector.gd`), README "10 of 16" and "six other" (roadmap section 3 and the `docs/` search), the restart button, and the tunable-test coverage; section 5 repaired | Each row names the file and lines that were read in this task |
