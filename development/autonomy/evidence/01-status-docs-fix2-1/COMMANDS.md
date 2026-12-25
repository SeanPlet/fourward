# Commands of 01-status-docs-fix2-1 (repair of S2-I1 to S2-I5, review REV-01-status-docs cycle 2)

Edits (documents only; no code, test, budget or measured value):
- S2-I1: `development/autonomy/handovers/01-status-docs-fix1-2.md` line 10 now reads "... line 280 also holds a user-profile
  temp path (pre-existing, committed); needs a separate task." Grep of `Users[\\/]|AppData` (count mode) in
  `development/autonomy/handovers/01-status-docs*.md`, `docs/` and `development/autonomy/evidence/01-status-docs/`:
  no matches. The only remaining match of the pattern in the handovers is the pre-existing line 280 of
  `01-placeholder-racer-rig.md` (outside scope; recorded in the handover as an open item).
- S2-I2: `docs/DEVELOPMENT_STATUS.md` row "Documents": evidence cell now `"Where to look" at the end of this file; the README section "Documents"`.
- S2-I3: `docs/DEVELOPMENT_STATUS.md` "Known issues": `(the count of its consolidation note of 2026-12-25 at the top of the file)`;
  `docs/KNOWN_ISSUES.md` paragraph "Count on 2026-12-23" under "Status values" marked as history, superseded by the note
  of 2026-12-25 (6/9/32/16 = 63); the old figures kept.
- S2-I4: `docs/DEVELOPMENT_STATUS.md` "Where to look": ARCHITECTURE line now "Layout, layers, systems and interfaces, with the
  state of each module (section 5)"; RENDERER_DECISION line now names the Phase 01 repeat (addendum sections 15 to 22; TD-043).
  Verified by Grep of `docs/RENDERER_DECISION.md`: headings `## 15.` to `## 22.` exist; `docs/ARCHITECTURE.md`: `## 5. Implementing phase of each module`.
- S2-I5: `development/autonomy/evidence/01-status-docs/consistency_check.md`: the KI-030-only source replaced by the three
  COMMANDS.md records of the denied call; rows added for the four colour variants, the one preset, the 10-tick lane change
  and 5-tick coyote time (rounding table of `01-input-latency-tick-rate` section 12), the HUD against the racers
  (`01-performance-baseline/tables.md` lines 116 and 118), README's 65 s and 11 minutes (`wall_seconds` 63.25 s per race),
  the EXT1 target (09 line 30 and PERFORMANCE_BUDGETS line 30), the KNOWN_ISSUES count pointer; finding F-6.

## 1. tools/dev/import

```
$ tools/dev/import
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[ first_scan_filesystem ... DONE ]  [ loading_editor_layout ... DONE ]
```
Exit 0; no `SCRIPT ERROR:`, `Parse Error:` or `ERROR:` line in the output.

## 2. tools/dev/run_tests

```
$ tools/dev/run_tests
TESTS_DURATION run_msec=56858 since_engine_start_msec=57043
TESTS_INFO passed=703 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=86 tests=703 failed=0
```
Exit 0. The only `ERROR:` blocks are the three deliberate probes (two in `tests/app/test_scripted_race_runs.gd`, one in
`tests/racers/test_racer_visual.gd`); no `SCRIPT ERROR:` or `Parse Error:` line. All 86 `TEST_SUITE` lines show `failed=0`.
Run time 56.9 s of the 60 s limit (KI-059).

## 3. git diff --stat (after the last edit)

Tracked files changed: README.md, development/autonomy/{HANDOVER.md, QUALITY_ISSUES.json, RUN_LOG.jsonl, tasks.json},
docs/{DEVELOPMENT_ROADMAP.md, DEVELOPMENT_STATUS.md, KNOWN_ISSUES.md} (8 files, the supervisor's ledger files among them).
Nothing under scripts/, scenes/, resources/, tests/ or assets/ changed. The new, untracked `docs/GAME_DESIGN.md` and the
evidence and handover files are the task's scope.
