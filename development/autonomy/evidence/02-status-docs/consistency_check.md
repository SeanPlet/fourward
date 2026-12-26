# Consistency check of task 02-status-docs

Every statement of the five changed documents (`README.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`,
`docs/GAME_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`) that names a count, a result or a state, with the source that
supports it. SD2 = this folder; EV = `development/autonomy/evidence/`; "C n" = section n of `COMMANDS.md` of this folder.
Source kinds: **run** (a command of this task, in COMMANDS.md), **file** (a file that this task read with Read, Grep or
Bash in this task), **read, not re-run** (the recorded evidence of an earlier task; nothing was measured again).
No statement is supported only by the claim of another document: where a claim rests on an earlier task's evidence the
row says so and names that evidence file.

## 1. Commands and results (README, STATUS head, final-verification table, matrix)

| # | Statement | Where | Source |
|---|---|---|---|
| 1 | `tools/dev/import` exits 0; first_scan_filesystem and loading_editor_layout reach DONE; no `SCRIPT ERROR:`/`Parse Error:` line | STATUS final verification 1, G5 | run, C 2 (and C 12 after the last edit) |
| 2 | 118 suites, 868 tests, 0 failed, 0 skipped, 0 engine warnings | README, STATUS summary, row 2, G5, KI top note | run, C 3: `TESTS_SUMMARY suites=118 tests=868 failed=0`, `TESTS_INFO passed=868 skipped=0 engine_warnings=0` |
| 3 | `TESTS_LONG held_back=16 included=0` | STATUS "What exists", row 2 | run, C 3 |
| 4 | `run_msec=60209` (C 3), `59754` (session 1, first run; no file, recorded in the handover of session 1), `59766` (C 8.1, the accidental unfiltered run), `59868` (C 12 and C 13, after the last edit); 0.209 s over, 0.246 s, 0.234 s and 0.132 s under 60 s. **Repair of REV-02-SD-4: the documents now name all four runs (README, STATUS head, rows 2, G5 and the task-log row, KNOWN_ISSUES header, section H row and section I row of KI-066), and name the fourth as the run after the last edit of `02-status-docs`; none says "three runs" any more.** The runs of the repair task `02-status-docs-fix1-1` are in its own `COMMANDS.md` (row 66 below) | README, STATUS summary row, row 2, G5, KI top note, section H and I rows of KI-066 | run for 60209 and 59766 (arithmetic 60209-60000=209, 60000-59754=246, 60000-59766=234); 59754 is the first run of session 1 (handover). The run after the last edit is C 12 and is the one that the supervisor repeats |
| 5 | "The runner does not enforce the 60 s limit; the command exits 0 either way" | STATUS summary row, G5, KI-066 row | run (C 3 exits 0 with `run_msec=60209`); file: Grep of `60000`, `60_000`, `TIME_LIMIT`, `time_limit` in `tests/harness` found no match |
| 6 | "Earlier tasks recorded 60.0, 60.059 and 60.4 s in single runs" | KI-066 row of section I | file (primary, the recording tasks; read, not re-run): `run_msec=60036` at `EV/02-skill-gate-suites/COMMANDS.md` line 209 (60.036 s, written "60.0"), `run_msec=60059` at `EV/02-phase02-performance-fix1-2/COMMANDS.md` line 1968 (60.059 s) and `run_msec=60358` at `EV/02-skilled-vs-safe/COMMANDS.md` line 163 (60.358 s, written "60.4"); the same task's final-tree run `run_msec=59945` is at `EV/02-phase02-performance-fix1-2/run_tests_session7.log` line 146 |
| 7 | Three `ERROR:` blocks are probes of tests | README, STATUS row 2 | run, C 3: the probe of the error log twice (`test_scripted_race_runs.gd`) and the missing model (`test_racer_visual.gd`) |
| 8 | Boot smoke run `BOOT_OK frames=120 drawn=0 display=headless driver=d3d12 method=forward_plus root=64x64 canvas=1920x1920 canvas_scale=0.0333 capture=none` | STATUS row 3 | run, C 4 |
| 9 | Ten finishes: ten of ten clean, each tick 3794, `finish_fraction` 0.537312303970785, 0 hits/falls/recoveries/stalled/overlap/errors, `hashes_equal` true; `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60` | STATUS summary, G3, row 4 | run, C 5; `SD2/finish_runs.jsonl` (10 lines) |
| 10 | The rendered ten finishes: `races=10 clean=10 not_clean=0 nodes_first=253 nodes_most=253 node_growth=0 max_ticks_in_frame=4 dropped_ticks=0 time_scale=1.0 display=Windows` | STATUS row 5 | run in session 1, C 9; `SD2/rendered_finish_runs.jsonl` (session 1, not re-run in session 2) |
| 11 | Skill guards: `verdict` pass, `passed` 304, `failed` 0, `lines` 304, seed 20261226, 2,000 clear sequences per rate, 96 course runs, `msec` 79934 ("about 80 s") | STATUS row 6, G1, README | run, C 6; `SD2/skill_guards.jsonl` |
| 12 | Guard control: exit 1, `failed` 1, `passed` 304, `verdict` fail, line `e1_weave_paid_injected` with `flow_granted` 15 | STATUS row 8, G1 | run, C 10; `SD2/skill_guards_injected.jsonl` |
| 13 | Comparison: verdict pass; safe 60.242 s (tick 3794); skilled 54.380 s (tick 3442); 9.7317 % at 60 and 9.7277 % at 120 (ticks 7589 and 6885); band 5 to 12 %; 19 boosts; FLOW granted 775, spent 760; effective speed 14.4 m/s; `g2_pass` true; `same_as_committed` true | STATUS row 7, G2, GAME_DESIGN section 14, README ("about 9.7 %") | run, C 7; `SD2/skill_comparison.jsonl` |
| 14 | README commands each run once: filtered tests `suites=2 tests=10 failed=0`; `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=greybox_01`; one scripted race `clean=1` tick 3794 (about 65 s: wall 63.24 s); rendered boot `drawn=119 root=1920x1080`; race capture 12/12; FLOW capture 15 shots 6 comparisons 21 of 21 `failed_checks=0`; three benchmark smoke runs | README, STATUS row 9 | run: C 8.1, 8.2, 8.9 (session 2); C 8.3 to 8.8 and C 9 (session 1, not re-run; files `SD2/race.jsonl`, `captures/`, `flow_captures/`, `flow_comparisons/`, `flow_capture.log`, `stress.json`, `stress_flow.json`) |
| 15 | Benchmark smoke runs: `stress_representative` p99 2.803 ms, draw calls 265; `stress_flow` p99 3.207 ms, draw calls mean 279, maximum 304; greybox `representative` p99 2.076 ms, composition hash `d95c160cd165`; hashes of the two stress runs `9ce9234277b4` | README row 67, STATUS rows 9 and G6 | file: `SD2/stress.json` (`"p99": 2.803`), `SD2/stress_flow.json` (`"p99": 3.207`); run: C 8.9 (greybox); the stress BENCH_RESULT lines of session 1 in C 8.7 and 8.8 |
| 16 | Phase 01 budget comparison: `stress_representative` 2 of 17 breaches (`memory.video_bytes.max` 394297344 against 394166272, i.e. +131072; `nodes.count.max` 507 against 482); `stress_flow` 8 of 17; exit 1 | README row 68, STATUS row 9, KI-069 | run in session 1, C 8.7 and 8.8 (not re-run; the result files exist) |
| 17 | "About 11 minutes" of the rendered ten finishes | README row 58 | arithmetic: ten races of 63.24 s of wall time (`SD2/race.jsonl`, C 8.4) = 10.5 min; the text is carried from the earlier README, not timed again |
| 18 | The opened capture `c07_flow-hud_overdrive-active_1920x1080.png` shows the panel, the callout, the trail, the offscreen arrows and the banner "TEMPORARY ASSETS..." | STATUS "Captures" | file: the image was opened with Read in session 1 (the other shots were not opened) |
| 19 | State of the tree: HEAD `10729bc1cef6cdf5a8b37e5b7bc7ca638d8ef3a3`; only the supervisor's three ledger files and this task's folder before the first edit | STATUS row 10 | run, C 1 and C 13 |

## 2. Counts in GAME_DESIGN

| # | Statement | Source |
|---|---|---|
| 20 | `tests/core` 8 suites (67 tests: 12+5+8+10+8+10+7+7) | run, C 3 `TEST_SUITE` lines |
| 21 | `tests/input` 20 tests (4+16) | run, C 3 |
| 22 | `tests/movement` 19 suites, 169 tests | run, C 3 (sum of the 19 `TEST_SUITE res://tests/movement` lines = 169) |
| 23 | `tests/race` 8 suites, 70 tests | run, C 3 (3+13+5+8+6+12+13+10) |
| 24 | `tests/camera` 5 suites, 34 tests | run, C 3 (5+6+11+3+9) |
| 25 | `tests/racers` 5 suites, 28 tests | run, C 3 (4+8+5+5+6) |
| 26 | `tests/ui` 6 suites, 29 tests | run, C 3 (3+3+5+7+6+5) |
| 27 | `tests/flow` 19 suites, 92 tests; `test_trick_landing.gd` 16 tests; `test_flow_defaults.gd` 11 tests | run, C 3 |
| 28 | Per-suite counts of the matrix (`test_skill_guard_weave` 3, `_spam` 2, `_repeat` 1, `_fuzz` 2, `_boost` 1; `test_skilled_vs_safe` 5; `test_recovery` 14, `test_lane_change_hits` 6, `test_sweep_cases` 5, `test_no_tunnelling` 5; `test_crash` 4, `test_recovery_with_flow` 3) | run, C 3 |
| 29 | `test_recorded_scripts.gd` 10 tests | run, C 3 |
| 30 | `SNAPSHOT_VERSION` 5 | file: Grep of `scripts/race/race_simulation.gd` line 27: `const SNAPSHOT_VERSION: int = 5` |
| 31 | 41 opportunities: 22 slides and 19 dodges | read, not re-run: `docs/FLOW_SYSTEM.md` section 14.2 and `EV/02-perfect-dodge-slide/`; `tests/flow/test_skill_opportunities.gd` (5 tests) passes in C 3 |
| 32 | Every FLOW tunable of sections 10 to 13 (`meter_max_flow` 100, tiers 0/3/6/9/12 cap 5, grace 5.0 s, caps 40 and 25, boost 40/40/1.2/1.5 s, Overdrive 100/100/1.25/1.8 s, cooldown 0.5 s, crash 50 %, token 2, dodge and slide 15, window 0.2 s, trick 10, landing 15, windows 0.3 s and 0.15 s, Powerstep 10, gap 1.8 s, max 3, tiers 1.08/1.15/1.25 for 0.8/1.2/1.8 s, lockout 1.5 s, log 512, challenge 0.4 s, commitment 0.97 for 0.3 s, variant 0, FLOW-only 8/24/60, landing penalty 0.85) | file: `resources/flow/flow_config.tres` read in full in this task (lines 7 to 43); `tests/data/test_flow_defaults.gd` 11 tests pass (C 3) |
| 33 | Camera values `boost_fov_degrees` 1.5, `overdrive_fov_degrees` 3.0, `fov_rate` 6.0; HUD `callout_seconds` 1.2, `speed_line_count` 16; cues `sample_rate` 44100, `voice_cap` 8 | file: Grep of `resources/camera/follow_camera_config.tres`, `resources/ui/hud_config.tres`, `resources/audio/feedback_cues.tres` in this task |
| 34 | 18 cues; 0.70 peak; effect caps sparks 24, trail 20, accent 20, pips 3; panel width 512 | read, not re-run: `EV/02-flow-audio-cues/CUES.md`, `EV/02-flow-hud-feedback/`; run, C 3: `RACER_EFFECTS_CAPS caps={sparks: 24, pips: 3, trail: 20, accent: 20}`, `FLOW_HUD_WIDEST width=500.0 limit=512` |
| 35 | Pack-value statements of the tunable tables ("pack, 01") | not re-read against the pack by this task: they are the table of `tests/data/test_flow_defaults.gd` (passes, C 3), which cites each clause; labelled as such in GAME_DESIGN |
| 36 | The largest effective speed 14.4 m/s (boost) / 15.0 m/s (Overdrive); uptime 60.2 %, at most 2.27 s in a row; Powerstep 0.06 points behind | 14.4: run, C 7 (`effective_speed_mps` 14.4000000000005). **Primary sources (repair of REV-02-SD-1), read from the recording task `02-skilled-vs-safe`, not re-run:** 60.2 % and 2.27 s: `EV/02-skilled-vs-safe/experiments/e1.jsonl` lines 3 and 7 (`multiplier_share` 0.6022 and 0.6019; `longest_multiplier_seconds` 2.2667 and 2.2583; the same values are in this task's C 7); 15.0 m/s: `experiments/e3.jsonl` line 75 (`boost_threshold_80`, `boosts` 0, `effective_speed_mps` 15.0, i.e. 1.25 x 12) and `experiments/e2.jsonl` lines 57 to 62 (`chain_flow_only`, 15.0); 0.06 points: `experiments/e2.jsonl` line 9 (`no_e`, `improvement_percent` 9.7886 at 60) against line 27 (`chain`, 9.7317), a difference of 0.057 |
| 37 | Nothing of Phases 03 to 10 is described as built | file: the "Deviations and limits" tables name rails, slipstream, grind, tokens, cards, athletes, music, AI as not built; Grep of README and GAME_DESIGN for "not started", "no FLOW", "meets" found no stale claim (only the sentence "meets a performance target" in a negation, README line 35) |

## 3. Known issues, ledger, reviews (KNOWN_ISSUES, STATUS G4, ROADMAP)

| # | Statement | Source |
|---|---|---|
| 38 | KNOWN_ISSUES holds 72 entries: 6 BLOCKED (section A), 9 UNVERIFIED (B), 34 OPEN (C 30 + D 4), 23 resolved (E) | file: Bash `grep -n -o "^| KI-[0-9][0-9][0-9] |"`: A lines 263 to 268 (6), B 274 to 282 (9), C 288 to 317 (30), D 333 to 336 (4), E 344 to 366 (23); 6+9+30+4+23 = 72. Lines 491 and 492 (KI-065, KI-070) are the closed table of section I and are not counted twice |
| 39 | Phase 02 opened 8 entries (KI-064 to KI-071), closed 6 (KI-056, KI-059, KI-061, KI-062, KI-063, KI-070); KI-072 found and KI-065 closed by this task | file: section E rows (KI-056, KI-059, KI-061 to KI-065 and KI-070 appear at lines 360 to 366); the register of section I |
| 40 | KI-072: a row of `docs/FLOW_SYSTEM.md` is behind the tree (section 13 row for `02-flow-audio-cues`). The only statement of another document found wrong; not edited | file: KNOWN_ISSUES section D row; `docs/FLOW_SYSTEM.md` read in session 1 |
| 41 | KI-065 resolved: the speed row of GAME_DESIGN section 5 states the rule as built (`RaceSetup.speed_scales`) | file: GAME_DESIGN section 5 (Grep "speed_scales") and section 12 line 334 |
| 42 | QUALITY_ISSUES.json holds 36 issues, all with a status that begins `CLOSED` (`CLOSED_BY_PASSING_REVIEW`) | file: Grep of `"status"` = 36 lines and of `"status": "CLOSED` = 36 lines |
| 43 | `BLOCKERS.md` has one entry (the G6 block of `-fix1-1`, 2026-12-26); `DEFERRED.md` has one OPEN item (G6, task `02-phase02-performance-fix1-2`) | file: Bash `grep -c "^- "` of BLOCKERS.md = 1; Grep of DEFERRED.md: one line "OPEN - Gate G6 is not passed" |
| 44 | Review verdicts: test-time PASS; flow-meter PASS; dodge PASS; powerstep -1 NEEDS_FIX, -2 PASS; trick -1 and -2 PASS; skill-gate PASS; skilled PASS; hud PASS; audio -1 and -2 PASS; performance -1 NEEDS_FIX, -2 PASS | file: Grep of `"verdict"` in `development/autonomy/reviews/REV-02-*.json` (14 records) |
| 45 | Ledger: `PLAN-02` PASSED; tasks `02-test-time-budget` to `02-flow-audio-cues` and `02-phase02-performance` PASSED; `02-status-docs` RUNNING; `GATE-02` PENDING | file: Grep of `tasks.json` (root and status lines 12025 to 15477). Note: the status of task 10 reads PASSED in the ledger; the STATUS file says so and keeps the statement about the lineage re-review of `-fix1-2` (read from the handover of that task, not verifiable in this task) |
| 46 | `-fix1-2` commit `10729bc`, `-fix1-1`/`-fix1-2` passed the checks, a lineage re-review is awaited, no review record after it exists | file: `git log` (HEAD `10729bc` "perf(benchmark): measure Phase 02 with FLOW on the exported release build"); `ls development/autonomy/reviews` lists no `REV-02-phase02-performance-*` beyond -1 and -2 |
| 47 | Commits named in the matrix (`b3eb723`, `afd5ddb`, `cbc269f`, `f08ff9a`, `c67ebbd`, `a42fd72`, `aba8860`, `ed9cab9`, `a23db22`, `0f4f098`) | run: `git log --oneline -12` of this task |
| 48 | ROADMAP: Phase 00 and Phase 01 accepted (`a731e76`, `a0948a0`); 12 of 16 living documents exist, 4 do not (MULTIPLAYER_SETUP, UPGRADE_CATALOG, TRACK_SEGMENT_GUIDE, BROADCAST_AND_COMMENTARY); `docs/plans/PHASE_02.md` since 2026-12-25 | run: `git log --grep="accept phase 0"`; file: Grep of the 16 rows of ROADMAP section 3 (12 "Exists", 4 "Does not exist"); `git log` of `docs/plans/PHASE_02.md` (`b3eb723` 2026-12-25) |
| 49 | No deliverable, gate or owning phase is changed in the roadmap | file: `git diff -U0 docs/DEVELOPMENT_ROADMAP.md` (read in full in this task): only state columns, the date of their headers and the closing sentence on plans changed |

## 4. G6, performance and external items (read, not re-run)

| # | Statement | Source |
|---|---|---|
| 50 | G6 not passed: draw-call maximum 311 at density 4 (`density_4_scale1_warm3`) minus 24 of additions (FLOW race +2, FLOW effects +19, cues 0, HUD +3) = 287 against 285; the other two warm runs 307 less 24 = 283; median of nine at density 1 under the proxy 3.955 ms; proxy breach before 4.221 ms against 4.165 ms; budget density 0.5 to 4 | read, not re-run: `development/autonomy/DEFERRED.md` (the text quoted in this task's Grep), `EV/02-phase02-performance-fix1-2/tables3.md` (named there). No exported build was made by this task (`tools/dev/export` is denied to a worker, KI-030) |
| 51 | No limit, budget, target, statistic or count of `docs/PERFORMANCE_BUDGETS.md` or `docs/PERFORMANCE_REPORT.md` is changed by this task | run: `git diff --stat` (C 11 and C 13) lists neither file |
| 52 | External and unverified: EXT1 lower-spec hardware (KI-003, KI-004), feel (KI-007), controllers (KI-044), fonts (KI-008), Steam (KI-005), profilers (KI-006) | file: KNOWN_ISSUES sections A and B rows (lines 263 to 268 and 274 to 282); nothing is claimed as measured |
| 53 | The mission expires 2027-01-03 23:59 SAST | task prompt of this task (supervisor); `development/autonomy/DECISIONS.md` D-014 as cited |

## 5. A statement of another document found wrong

KI-072 only (a row of `docs/FLOW_SYSTEM.md`). It was recorded in `docs/KNOWN_ISSUES.md` section D and not edited. A
second discovery of this session is not an error of another document: the README filter command needs the `--` that the
README shows (`tools/dev/run_tests -- --filter=...`); without it the wrapper ignores the filter (C 8.1).

## 6. Known weaknesses of this check

- The run time of the default test run varies by more than the margin (59754, 60209, 59766 and, in C 12, 59868 ms in four
  runs); since the repair of REV-02-SD-4 the documents name all four and the last as the run after the last edit, and
  name no verdict.
- The task-log row of this task in `docs/DEVELOPMENT_STATUS.md` repeats rows 2, 4, 9, 11, 13 and 38 of this file
  (`run_msec=60209`, 59754 and 59766; ten finishes at tick 3794; guards 304 of 304; comparison 9.73 %; 72 entries).
- Rows 10, 14 (part), 16 and 17 rest on session-1 runs of this task whose full tool output was not kept as a file; the
  files they wrote (`SD2/*.json`, `*.jsonl`, `*.log`, `captures/`) exist.
- Rows 30, 31, 34 (cues), 36 (part) and 50 are read from earlier evidence and were not re-run.

---

# Repair of REV-02-status-docs (task `02-status-docs-fix1-1`, 2026-12-26)

Added by the repair task after the independent review REV-02-status-docs-1. The rows above are kept; rows 54 onward
add the statements that the review found without a row, each with a **primary** source: a data file with its line, a
test file with its line, or a command output / evidence file of the task that recorded it ("read, not re-run" where
nothing was measured again). A pass over `git diff -U0` of the five documents was made by reading each changed
paragraph of README, the STATUS head (lines 1 to 120), GAME_DESIGN sections 10 to 16, the KNOWN_ISSUES header and
section I, and the ROADMAP state cells. **EVF** = `development/autonomy/evidence/02-status-docs-fix1-1/`.

## 7. GAME_DESIGN: course, launch, panel, effects, camera, cues

| # | Statement | Where | Source |
|---|---|---|---|
| 54 | 41 opportunities: 22 slides and 19 dodges | GAME_DESIGN 11 | file: `tests/flow/test_skill_opportunities.gd` lines 17 to 21 (the 41 pinned ids: 20 + 18 + 3) and lines 83 to 84 (`slides` 22; `ids.size() - slides` 19); the suite passes in C 3 |
| 55 | "the 29 hazards that are low barricades, a gap, or a full blocker with no free lane" are no opportunity | GAME_DESIGN 11 (deviation table) | file: `tests/flow/test_skill_opportunities.gd` lines 22 to 25 (`NOT_OPPORTUNITIES`: 20 + 9 = 29 ids) checked against the course by the test at line 87 (passes, C 3); the reasons are the table of `docs/FLOW_SYSTEM.md` line 640 ("The 29 hazards that are no opportunity") |
| 56 | The ramp stands at 642 to 648 m in lane 0, lip 0.8 m, take-off 10 m/s; the eligible landing surface is 648 to 672 m; trick offset 0.05 s | GAME_DESIGN 13 (Built, Tunables) | file: `resources/maps/greybox_opportunities.tres` lines 545 to 549 (`lanes` [0], `start_s` 642.0, `lip_s` 648.0, `lip_height_m` 0.8, `launch_speed_mps` 10.0) and lines 555 to 558 (`landing_start_s` 648.0, `landing_end_s` 672.0, `trick_offset_seconds` 0.05) |
| 57 | `landing_penalty_speed_factor` 0.85 | GAME_DESIGN 13 | file: `resources/flow/flow_config.tres` line 43 |
| 58 | The head of the base field of view is 62 degrees and inside the pack range 60 to 65 | GAME_DESIGN 15 (Camera row) | file: `resources/camera/follow_camera_config.tres` line 9 (`vertical_fov_degrees = 62.0`); `tests/data/test_camera_defaults.gd` lines 28 to 29 (value 62.0, fragment "vertical FOV about 60–65°" of MASTER 6) and line 71 (the range `Vector2(60.0, 65.0)`); MASTER_PROMPT.md line 105 |
| 59 | `boost_fov_degrees` 1.5, `overdrive_fov_degrees` 3.0, `fov_rate` 6.0 | GAME_DESIGN 15, row 33 | file: `resources/camera/follow_camera_config.tres` lines 21 to 23 |
| 60 | Shake 0.06 m for 0.35 s at 17 and 23 Hz | GAME_DESIGN 15 (Camera row) | file: `resources/camera/follow_camera_config.tres` lines 24 to 27 (`shake_amplitude_m` 0.06, `shake_seconds` 0.35, `shake_frequency_hz` 17.0, `shake_vertical_frequency_hz` 23.0) |
| 61 | An edge flash of 0.3 s at the start of an Overdrive; `speed_line_count` 16 (at most 32); `callout_seconds` 1.2 (at most 2.0) | GAME_DESIGN 15 (Callouts, Screen rows) | file: `resources/ui/hud_config.tres` line 18 (`flash_seconds = 0.3`), line 11 (`speed_line_count = 16`), line 10 (`callout_seconds = 1.2`); `scripts/ui/hud_config.gd` line 40 (`CALLOUT_SECONDS_MAX` 2.0) and line 43 (`SPEED_LINES_MAX` 32) |
| 62 | The FLOW panel has ten segments and a marker after the fourth; "READY" from 40 and "OVERDRIVE READY" at 100; width 512 | GAME_DESIGN 15 (FLOW panel row) | file: `resources/ui/fourward_theme.tres` lines 291 and 292 (`flow_panel_width` 512, `flow_segments` 10); `scripts/ui/flow_view_model.gd` lines 186 to 189 ("4 of 10 at 40 of 100"; the marker is placed after `get_threshold_segments()`, `scripts/ui/hud_flow_panel.gd` lines 89 to 91); `flow_config.tres` boost threshold 40 and Overdrive threshold 100 (row 32) |
| 63 | Five callouts (PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GOLD STEP) and at most three at once | GAME_DESIGN 15, STATUS summary ("five callouts") | file: `scripts/ui/hud_callout_model.gd` lines 22 and 24 (`enum Kind` of 5, `KIND_COUNT` 5); `resources/ui/fourward_theme.tres` line 299 (`callout_rows = 3`); `scripts/ui/hud_callout_stack.gd` line 22 (the rows come from `callout_rows`) |
| 64 | Effect caps: sparks 24 (6 with reduced effects), trail 20, accent band 20, pips 3 | GAME_DESIGN 15 (Effect caps row) | file: `scripts/racers/racer_effects_config.gd` lines 23, 25, 27, 29 (`spark_cap` 24, `reduced_spark_cap` 6, `trail_cap` 20, `accent_cap` 20) and line 16 (three pips); run, C 3: `RACER_EFFECTS_CAPS caps={sparks: 24, pips: 3, trail: 20, accent: 20}` |
| 65 | Cues: `sample_rate` 44100, `voice_cap` 8, bus `Master`; every peak at most 0.70 | GAME_DESIGN 15 (Cues row) | file: `resources/audio/feedback_cues.tres` lines 260 to 262; the `peak` lines of the cues (0.45 to 0.55 in the lines read: 21, 39, 57, 75, 93, 111); read, not re-run for the maximum of all 18: `EV/02-flow-audio-cues/CUES.md` |
| 66 | "a rendered race that began no cue": the ten rendered races with the real audio driver started no cue | GAME_DESIGN 15 (limits table) | file: `EV/02-flow-audio-cues/COMMANDS.md` section 4.3 lines 236 to 245 (`audio_driver=WASAPI audio_cues=0.0` in each of the ten `COMPARE_LINE`s; the scripts earn no FLOW, so no cue is due). Read, not re-run; nothing is claimed about what a person hears |
| 67 | Combo tiers x4 and x5 never change a grant under the per-hazard cap of 40 | GAME_DESIGN 14 (deviation table) | file: `EV/02-skilled-vs-safe/experiments/e3.jsonl` lines 1 to 8 (`combo_cap_5`) and 10 to 13 (`combo_cap_3`): the skilled runs grant `flow_granted` 775 in both |
| 68 | A boost threshold of 80 gives no boost on this course | GAME_DESIGN 14, STATUS G2 | file: `experiments/e3.jsonl` line 75 (`boost_threshold_80`, skilled run: `boosts` 0, 15.0 m/s from the Overdrive only) and line 81 (improvement 3.72 % at 60, `in_band` false) |
| 69 | A grace below 2.5 s leaves the band of 5 to 12 % | GAME_DESIGN 14 | file: `experiments/e3.jsonl` line 36 (`grace_1.5`: 4.61 %, `in_band` false) and line 45 (`grace_2.5`: 5.0036 %, `in_band` true) at 60 ticks per second |
| 70 | Boost: 19 boosts, FLOW granted 775, spent 760, 14.4 m/s | GAME_DESIGN 14, row 13 | file: `experiments/e1.jsonl` line 3 (`boosts` 19, `flow_granted` 775, `flow_spent` 760, `effective_speed_mps` 14.4); this task's C 7 |

## 8. STATUS and README statements

| # | Statement | Where | Source |
|---|---|---|---|
| 71 | A 720 m course in five lanes, five kinds of hazard, three recoveries, a countdown of 3 s | README "State", STATUS summary row "The game" | file: `resources/maps/greybox_course.tres` lines 40 to 43 and 46 (`lane_count` 5, `finish_s` 720.0, `countdown_seconds` 3.0); `scripts/movement/collision_proxy.gd` lines 15 to 23 (the five tags blocks, low, overhead, gap, major); the three recoveries are `HIT_MINOR`, `HIT_MAJOR` and `FELL` of TD-031 (`docs/TECHNICAL_PLAN.md` line 2553) |
| 72 | "The 14 Phase 01 scripts press neither E nor Shift", so every finish stays at tick 3794 | STATUS summary row "Simulation" | file: `resources/maps/greybox_scripts/` holds 17 `.tres` files (`clean_01` to `clean_10`, `clean_18`, `recovery_fall`, `recovery_major`, `recovery_minor`, `recovery_skill`, `skill_safe`, `skill_skilled`); Grep of `powerstep|boost|shift` (case-insensitive) matches only `recovery_skill.tres`, `skill_safe.tres` and `skill_skilled.tres` (3 files), so 17 - 3 = 14 scripts press neither; run, C 5: ten finishes at tick 3794 |
| 73 | F3 shows the collision display, F4 the state read-out, F5 the skill read-out (debug builds) | README line 54, STATUS "What exists" | file: `scripts/debug/debug_tools.gd` lines 19 to 21 (`TOGGLE_COLLISION_KEY` F3, `TOGGLE_READOUT_KEY` F4, `TOGGLE_SKILLS_KEY` F5); the keys are not pressed by this task (a desktop is needed; unverified in a window) |
| 74 | The keys of the race (A/D, W, Space, S, E held, Shift) | README line 54 | MASTER_PROMPT.md line 103 (Controls); the contextual Space and the ramp at 642 to 648 m in lane 0: row 56 above and `tests/flow/test_trick_landing.gd` (16 tests, C 3); not tried by a person (KI-007) |
| 75 | STATUS "GAME_DESIGN sections 10 to 15 new; section 16 the former closing section 10, renumbered" | STATUS "What exists" (corrected by this repair) | run: `git grep -n "^## " HEAD -- docs/GAME_DESIGN.md` lists sections 0 to 10 at HEAD, the closing one being "10. What is measured, and where it stops"; `docs/GAME_DESIGN.md` now has sections 10 to 15 new and 16 "What is measured, and where it stops" |
| 76 | README: `BENCH_BUDGET_OK limits=17 breaches=0`; `BENCH_BUDGET_BREACH limits=17 breaches=2` and `breaches=8` | README line 68, KI-069 | run, C 8.7 and 8.8 (session 1, not re-run); `budget_phase01_stress_corridor.json` has 17 limits (as in row 16) |
| 77 | KI-069 values: draw calls mean 279 and maximum 304, objects mean 404, distinct materials 79, mesh surfaces 304, nodes 556 (`stress_flow`) | KNOWN_ISSUES section I | file: `SD2/stress_flow.json` lines 134 to 140 (draw calls mean 279.0, max 304.0), 150 to 153 (objects mean 404.0), 159 to 163 (nodes count mean 556.0) and 875 to 877 (`mesh_surfaces` 304, `distinct_materials` 79); the p99 3.207 and 2.803 ms: row 15 |
| 78 | KI-056: 32 lane changes, 18 seen at once, 14 one frame later | KNOWN_ISSUES section I | file: `EV/02-flow-hud-feedback/COMMANDS.md` lines 418, 442, 723 and 801 (`KI_056_LANE_FRAMES lane_changes=32 seen_at_once=18 one_frame_later=14`); the line is printed by `tests/app/test_simulation_driver.gd` line 314 |
| 79 | KI-059: 57.4 s before, 47.5 s after | KNOWN_ISSUES section I | file: `EV/02-test-time-budget/COMMANDS.md` lines 147 and 152 (`run_msec=57372`) and lines 277 and 303 (`run_msec=47543`, `47517`) |
| 80 | KI-071: 311 draw calls at `density_4_scale1_warm3` less 24 = 287 against 285 | KNOWN_ISSUES section I, STATUS summary, README | read, not re-run: row 50 above (`EV/02-phase02-performance-fix1-2/tables3.md`, `development/autonomy/DEFERRED.md`) |
| 81 | KI-029: 0.074 ms to spare at density 4 by the median of nine | KNOWN_ISSUES section I | file: `docs/PERFORMANCE_REPORT.md` line 3212 (the nine warm p99 values, "inside (0.074 ms to spare)"); read, not re-run |
| 82 | KI-043: "five frames over 33 ms, all at the start of race 1" | KNOWN_ISSUES section I | **Not re-found in a primary file by this repair** (Grep of `EV/02-phase02-performance-fix1-2/COMMANDS.md` for the count found nothing). The sentence repeats the row of KI-043 in section C of the same file, which was written by the recording task; it is labelled "carried, not re-checked" here and a reviewer may re-derive it from `docs/PERFORMANCE_REPORT.md` entry 3 |
| 83 | The ROADMAP state cells: Phase 01 "Passed ... commit `a0948a0`"; Phase 02 "build tasks 1 to 9 passed, task 10 PASSED in the ledger with `-1` NEEDS_FIX and `-2` PASS", documents 9, 11, 15 and 16 "Exists", entry 3 and section 9 | ROADMAP | rows 44 to 48 above; file: `docs/PERFORMANCE_REPORT.md` line 1478 (`# Entry 3 (2026-12-26)`), `docs/PERFORMANCE_BUDGETS.md` line 427 (`## 9. Phase 02 additions of the FLOW corridor`); `docs/FLOW_SYSTEM.md` and `docs/BALANCE_NOTES.md` exist (Glob) |

## 9. The four other defects of the review

| # | Statement | Where | Source |
|---|---|---|---|
| 84 | REV-02-SD-2: "Every hit and every fall is a crash (minor ones included); a crash also ends a running boost or mini-turbo, which starts the cooldown; the meter keeps the floor of half of its value (81 keeps 40; 1 keeps 0)" with the entry TD-046 items 1 and 2 | GAME_DESIGN 10 (new deviation row) | file: `docs/TECHNICAL_PLAN.md` TD-046 lines 2546 to 2551 (the plan rule of PHASE_02 4.3, "every hit and every fall") and lines 2553 to 2562 (items 1 and 2: when and what; "a meter of 81 keeps 40 and loses 41, 1 keeps 0"); Grep of `TD-046` in `docs/GAME_DESIGN.md` now finds the row |
| 85 | REV-02-SD-3: the quotation in section 11 is verbatim | GAME_DESIGN 11 | file: `Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md` line 49 ("Calculate timing relative to the last safe initiation based on current speed, lane transition duration, jump/slide envelope and obstacle motion, not an arbitrary fixed distance."); the quotation in the document ends before ", not an arbitrary" and keeps the words in order. The other quotations of section 11 and 12 and 13 were matched in the pack by one Grep of 15 fragments (11 lines found in `01_FLOW_AND_MOVEMENT.md`, `05_IMPLEMENTATION_PHASES.md` and `08_APPROVED_ART_AND_UI.md`; several fragments share a line) |
| 86 | REV-02-SD-3: the shake belongs to 01 "HUD and audiovisual feedback" ("reduced flashes, effects, speed lines and camera shake"); MASTER 6 names the "slight boost FOV" and the "unobtrusive offscreen indicators" | GAME_DESIGN 15 (Pack clauses) | file: `Fourward_Development_Pack_V5_3/MASTER_PROMPT.md` line 105 (Camera: "slight boost FOV", "unobtrusive offscreen indicators"; no shake); the 01 item is quoted in the same row (the fragment is the one that section 15 already named) |
| 87 | REV-02-SD-5: the owning phase of KI-064 and KI-066 in section C is Phase 03, as in section I | KNOWN_ISSUES section C rows KI-064 and KI-066 | file: `docs/KNOWN_ISSUES.md` section I rows KI-064 and KI-066 (owning phase "Phase 03"); the section C cells were rewritten to the same owner with the wording "formerly Phase 02" |
| 88 | The runs of `02-status-docs` appended to the KI-066 description with a dated note | KNOWN_ISSUES section C row KI-066 | file: this task's C 3, 8.1, 12 and 13 (rows 4 and 66 above); the note names 59754, 60209, 59766 and 59868 |
| 89 | REV-02-SD-4: no document says "three runs of this task" | README, KNOWN_ISSUES, STATUS | Grep of `three runs` in the five documents after the repair finds only STATUS line 373 (the Phase 00 record, "three runs" of import and tests) and KNOWN_ISSUES lines 297 and 317 (the benchmark sweeps: "three warm runs per point", "its three runs"); none is about the test duration of this task |

## 10. Runs of the repair task

| # | Statement | Source |
|---|---|---|
| 90 | `tools/dev/import` exit 0 and `tools/dev/run_tests` exit 0 (`TESTS_SUMMARY suites=118 tests=868 failed=0`, no `SCRIPT ERROR:` or `Parse Error:`), `run_msec=59692` before and `run_msec=59789` after the last edit of the repair; the boot smoke run `BOOT_OK frames=120 drawn=0 display=headless ...` | run: `EVF/COMMANDS.md` sections 2 to 5 |
| 91 | Other results of the original task are not re-measured by the repair: the ten finishes, the guard tool, the comparison tool and the README commands stay as in C 5 to C 10; the repair changes no code, test, tunable, budget or measured value | `git diff --stat` in `EVF/COMMANDS.md` |
