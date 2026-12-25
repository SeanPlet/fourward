# Commands of 01-status-docs-fix3-1 (2026-12-25, HEAD 71e8c7abd177)

Repair of the five minor defects S3-I1 to S3-I5 of review `REV-01-status-docs-3`. Documents only.

## 1. Facts read before the edits

- `git rev-parse HEAD` -> `71e8c7abd1774bf6cae173e49b3e67bd7e92c057`.
- `grep -n -o "Users" development/autonomy/handovers/01-placeholder-racer-rig.md` -> `280:Users` (one match, line 280;
  the path itself is not quoted anywhere in this repair).
- `git ls-files development/autonomy/handovers/01-placeholder-racer-rig.md` -> the path (tracked).
- `git log -1 --format=%h -- development/autonomy/handovers/01-placeholder-racer-rig.md` -> `f140348`.
- `ls development/autonomy/reviews` lists `REV-01-status-docs-1.json`, `-2.json` and `-3.json`.
- `grep -o "\"verdict\": *\"[A-Z_]*\"" development/autonomy/reviews/REV-01-status-docs-1.json ...-2.json ...-3.json`
  -> `"verdict": "NEEDS_FIX"` in each of the three files.
- Grep of `tasks.json` for `"id": "(REV-01-status-docs|01-status-docs-fix...)"`: `REV-01-status-docs` line 10604;
  `01-status-docs-fix1-1` line 10770, `fix1-2` line 10951, `fix2-1` line 11144, `diagnose` line 11330, `fix3-1` line
  11534, `fix3-2` line 11613.
- Grep of `scripts/` for `KEY_F3|KEY_F4|OS.is_debug_build`: `scripts/debug/debug_tools.gd` lines 5, 15, 16.
- `ls tests/debug`: `test_collision_display.gd`, `test_state_readout.gd` (and their `.uid` files).
- Grep for the table rows that start with KI-026, KI-027, KI-030, KI-031 in `docs/KNOWN_ISSUES.md`: lines 233, 175,
  159, 177.
- `MASTER_PROMPT.md` line 178: the clause "Developer-only debug UI: ... Disable in normal production clients."

## 2. Edits (documents only)

| Defect | File | Change |
|---|---|---|
| S3-I1 | `docs/DEVELOPMENT_STATUS.md` G5 and the task-log row of `01-status-docs` | The review task `REV-01-status-docs` and its three NEEDS_FIX records are named; only `PLAN-01` is without a separate review; "twelve review records" qualified as those of the major builds |
| S3-I1 | `consistency_check.md` section 2 | The row "none for `01-status-docs`" replaced; a row for `REV-01-status-docs` added |
| S3-I2 | `docs/KNOWN_ISSUES.md` KI-039 and section G "Changed" | A dated sentence naming file and line without the path; KI-039 listed under "Changed without being closed"; no count changes (63 = 6 + 9 + 32 + 16) |
| S3-I2 | `consistency_check.md` section 5 | Row with the three commands of section 1 |
| S3-I3 | `docs/GAME_DESIGN.md` section 9 | Pack clause (MASTER section 15, line 178), the two keys, what of the clause is not built |
| S3-I3 | `consistency_check.md` section 5 | Row citing MASTER line 178, `debug_tools.gd` and `tests/debug` |
| S3-I4 | `docs/DEVELOPMENT_STATUS.md` G5 Evidence cell | "section 3" replaced by sections 2 and 5 |
| S3-I4 | `evidence/01-status-docs/COMMANDS.md` section 8 | A dated correction note; the log line is not rewritten |
| S3-I5 | `docs/KNOWN_ISSUES.md` paragraph "Where the items that the Phase 00 gate asks about stand" | KI-026 moved to the resolved list |
| S3-I5 | `consistency_check.md` section 5 | Row citing the rows of KI-026, KI-027, KI-030, KI-031 |

Not done here (planned for `01-status-docs-fix3-2`, per the diagnosis): the claim-coverage index of section 9 of the
consistency check (S3-I6).

## 3. Final checks after the last edit

`tools/dev/import`: exit 0; output is the 5-step project initialisation and the 5-step editor-load progress lines, no
`SCRIPT ERROR:`, `Parse Error:` or warning line.

`tools/dev/run_tests`: exit 0. Last lines:

```
TESTS_DURATION run_msec=57411 since_engine_start_msec=57598
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```

The three `ERROR:` blocks are the deliberate probes of `tests/app/test_scripted_race_runs.gd` (two) and
`tests/racers/test_racer_visual.gd` (one). No `SCRIPT ERROR:` or `Parse Error:` line. The run took 57.4 s of the
60 s limit (KI-059).

`git status --short` and `git diff --stat` (tracked files): README.md, `docs/DEVELOPMENT_ROADMAP.md`,
`docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md` (the work of the lineage) and the supervisor's ledgers
(`HANDOVER.md`, `QUALITY_ISSUES.json`, `RUN_LOG.jsonl`, `tasks.json`, not written by this task). No file under
`scripts/`, `scenes/`, `resources/`, `tests/` or `assets/` is listed. `docs/GAME_DESIGN.md` is untracked (new).

## 4. Not done / not run

The headless ten-finish command, the boot smoke run and the README commands were run by the first task and its
repairs on the same code (no code changed since: `git diff --stat` above); they were not re-run here because this
repair edits statements about reviews, one register entry, one section and one paragraph only.
