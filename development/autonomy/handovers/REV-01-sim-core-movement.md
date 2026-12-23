# Handover: REV-01-sim-core-movement (independent review of 01-sim-core-movement)

_Reviewer session 2, model `claude-fable-5-2`, effort max, 2026-12-23. Rewritten at the supervisor's 75 % context
checkpoint. **Session 2 returns status partial on the supervisor's instruction. The review itself is finished:
every criterion was verified, no defect was found, and nothing is left but to return the verdict PASS.**_

Reviewed snapshot of session 2: `016ea441dda16db51b0af61022acd689a8b09637` (session 1: `babefade...`).
Reviewed task: `01-sim-core-movement`. Repository HEAD: `b71c817` on `dev/fourward-autonomy`.

## 0. For the next session: read this first

**Do not read the code, the tests or the documents again.** Sessions 1 and 2 each read them in full, and that is
what used up both contexts. Two independent readings agree. Do section 1 (four commands, about 30 seconds),
then return the verdict of section 2. Use your own snapshot id as `reviewed_sha`.

## 1. State check for the next session (the only work left)

| Command | Expect |
|---|---|
| `git diff --stat 016ea441dda16db51b0af61022acd689a8b09637 <your snapshot>` | Only supervisor ledgers (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`, `tasks.json`) and this handover. If a file under `scripts/`, `resources/`, `tests/` or `docs/` is listed, the work changed: review that file |
| `git status --short` | The 19 lines of the task prompt: 8 modified tracked files, 11 untracked paths |
| `tools/dev/import` | Exit 0; banner line; blocks `first_scan_filesystem` and `loading_editor_layout` each end with `[ DONE ]`; no `ERROR:`, `SCRIPT ERROR:` or `Parse Error:` line |
| `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=37 tests=335 failed=0`; `engine_warnings=0`; about 6.3 s |

Optional fifth command, about 3 seconds:
`tools/dev/godot --headless -s res://development/autonomy/evidence/REV-01-sim-core-movement/review_probe.gd`
ends with `REVIEW_PROBE_DONE`; scripted-minute hashes `0b1fdb730987d258` (60) and `7e14ad5f7d71e640` (120).

## 2. The verdict to return: PASS, no issue. Evidence per criterion

Everything below was read or run in session 2 on snapshot `016ea441`.

| Id | Status | Evidence |
|---|---|---|
| AC1 | PASS | Nine scripts of `scripts/core` and five of `scripts/movement` read in full: typed, no node, clock, device or unseeded random call. One behaviour suite per class (`tests/core` 8 suites / 67 tests; `tests/movement` 10 / 89, among them `test_movement_config.gd` 9, `test_movement_params.gd` 10, `test_ground_profile.gd` 4). `docs/ARCHITECTURE.md` read in full: every block of 4.2, 4.3, 4.5, 4.8, 4.11, 4.12 equals its script; `tests/architecture/test_interface_document.gd` (6 tests) checks it. Blocks as proposed at HEAD (`git blame -s -L 307,358 HEAD -- docs/ARCHITECTURE.md`, also 411,436 and 537,568): every field, constant and default is kept; every addition is in the table of 4.13 |
| AC2 | PASS | `tests/data/test_movement_defaults.gd` (18 rows) and `test_simulation_defaults.gd` (3 rows) compare script default and data file with a cited fragment that must stand in its source; the eight fragments stand in the table of 01 "Baseline movement"; "Five lanes as default" stands in MASTER section 6 (line 101). In `docs/TECHNICAL_PLAN.md` 60 (line 119) and 4 (line 124) stand in TD-002 (lines 111 to 151); 30 stands in TD-006 item 1 (line 234), and the table says so |
| AC3 | PASS | `tests/movement/test_lane_change.gd` (10 tests) read in full; every test loops over `Fixture.RATES` = [60, 120]; counts come from `fx.ticks(seconds)`. Probe: 10 and 19 ticks, 2.2 m exactly, monotonic, no overshoot; three presses end two lanes on with completions at [9, 19] and [18, 37]; no change from the last lane; an airborne change completes airborne |
| AC4 | PASS | `test_jump.gd` (12 tests, `APEX_TOLERANCE_M` 0.015, stub `gap_ground.gd`) and `test_slide.gd` (8 tests) read in full. Probe: apex 1.5 m at both rates; presses 0 to 6 (0 to 12) ticks before the landing tick jump on it; presses 1 to 5 (1 to 10) ticks after the edge tick jump; 42 and 84 low states |
| AC5 | PASS | `test_speed.gd` (10 tests) read in full. Probe: 12 m/s reached at 0.95 s, strictly rising, no overshoot; highest speed 18.0 with 0 ticks above under seeded multipliers; 10 s cover 120 m and 180 m within 4e-12 m |
| AC6 | PASS | `test_press_semantics.gd` (9 tests) read in full: an edge without `held` acts; one edge with the key held 5 s starts one action; opposite presses cancel, documented in ARCH 4.12 step B and TD-028 item 3 |
| AC7 | PASS | `test_motion_state_bytes.gd` (12 tests; its field table is checked against the script) and `test_free_run.gd` (5 tests; 60 s script in seconds, run twice, pins for 60 and 120) read in full and passing |
| AC8 | PASS | `tests/core/test_random_streams.gd` (8 tests) pins four `randi` values and the state for seed 20261219, further draws, five derived seeds and the first draws of a derived stream. The value 3284266460 stands in `development/autonomy/evidence/00-technical-plan/COMMANDS.md` line 137 (another process, 2026-12-22). Row A-046 says "Supersedes A-021" and names the test |
| AC9 | PASS | `tests/architecture/test_architecture_scan.gd` lines 66 to 173 read: `r2_engine_use` (17 findings by file and line), `r1_other_layers` (names `HudPanel` of `scripts/ui` and `BootTool` of `scripts/boot`), `unlisted_folder` ("scripts/mystery is not in the layer table"), `clean` (no finding). `test_layer_rules.gd` runs the same scan on the project. 11 + 6 + 6 tests pass |
| AC10 | PASS | `git diff -U0 HEAD -- docs/KNOWN_ISSUES.md` and `-- docs/TECHNICAL_PLAN.md` read in full: KI-032, KI-033, KI-034 stand in section E as resolved; numstat 212 / 3; the three removed lines are row A-021 (text kept, supersession note appended) and the two summary rows; no decision text changed. `ls -A . scenes resources` agrees with the state column of ARCH 1.1 |
| AC11 | PASS | Reproduced: import exit 0 without an error line; tests exit 0, `run_msec=6276`. Builder's `COMMANDS.md` section 6.7 (line 784) holds the final import record (banner verbatim, both blocks `[ DONE ]`, no error line: abridged, and equal to my run) and the complete test output (line 832). `git diff -U0 HEAD -- docs/DEVELOPMENT_STATUS.md`: "## Phase 01 task log" with the row of this task; its counts 67 / 89 / 14 / 23 = 193 equal my run |

Further checks of session 2, all clean: the working tree holds the snapshot (110 blob sizes equal the file
sizes, every modification time before 16:55:31 +0200, exact content equal for ten key files by
`git diff --exit-code --stat 016ea441...:<path> <path>`); no personal data in any file under review (search
`Users[\\/]|gmail|Sean`: 0 matches); nothing outside the write scope of the task changed; `git status --short`
after all runs equals the status at the start.

## 3. Notes for the verdict (none is a defect)

- AC2: the number 30 is cited in TD-006 item 1, where it stands, not in TD-002. Truthful and machine-checked.
- AC10: row A-021 shows as a changed line only because its supersession note was appended (AC8 asks for it).
- AC11: the final import output in `COMMANDS.md` is abridged; the test output is verbatim. The status row quotes
  `run_msec=6253` (run 6.5), the builder's closing claim 6247 (run 6.7): both are recorded runs.
- AC3/AC4: windows are whole ticks (TD-002 item 5): 10 and 19 ticks for 0.16 s, 5 and 10 for 0.08 s.
- Left to later tasks by ARCH 4.10 and TD-028: a racer below the surface keeps falling
  (`01-collision-recovery`); a slide press kept in the air starts one tick after the landing tick.
- `MovementParams` calls `exp()` once at set-up; bit-identical results on other machines are not claimed.
- Not read, and named by no criterion: `git diff HEAD -- docs/TESTING_GUIDE.md` (109 added, 3 removed).
- The builder's mutation checks cannot be repeated by a read-only reviewer.

## 4. What the reviewer wrote

No file of the task under review was modified. The reviewer wrote this handover (on the supervisor's
instruction, sessions 1 and 2) and, in session 1, `review_probe.gd` and `probe_output.txt` in
`development/autonomy/evidence/REV-01-sim-core-movement/`.

Tool limits met: each Bash call must be one plain command; `git hash-object` is denied (use
`git diff --exit-code --stat <sha>:<path> <path>`); a tool output above about 30 KB cannot be read, so use
`git blame -s -L a,b <rev> -- <file>` or a narrower command.
