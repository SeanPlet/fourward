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
| 4 | `run_msec=60209` (C 3), `59754` (session 1, first run; no file, recorded in the handover of session 1), `59766` (C 8.1, the accidental unfiltered run); 0.209 s over, 0.246 s and 0.234 s under 60 s. **The documents name these three runs ("three runs of this task") and point to C 12 for the run after the last edit; that fourth run, `run_msec=59868` (0.132 s under), is printed in C 12 and C 13 only. It does not change a statement: all four values straddle the limit** | README, STATUS summary row, row 2, G5, KI top note, section H and I rows of KI-066 | run for 60209 and 59766 (arithmetic 60209-60000=209, 60000-59754=246, 60000-59766=234); 59754 is the first run of session 1 (handover). The run after the last edit is C 12 and is the one that the supervisor repeats |
| 5 | "The runner does not enforce the 60 s limit; the command exits 0 either way" | STATUS summary row, G5, KI-066 row | run (C 3 exits 0 with `run_msec=60209`); file: Grep of `60000`, `60_000`, `TIME_LIMIT`, `time_limit` in `tests/harness` found no match |
| 6 | "Earlier tasks recorded 60.0, 60.059 and 60.4 s in single runs" | KI-066 row of section I | file: `docs/TESTING_GUIDE.md` lines 282 (60059) and `docs/KNOWN_ISSUES.md` section H rows of `02-skill-gate-suites` (60.0 s) and `02-skilled-vs-safe` (60.4 s) (read, not re-run) |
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
| 36 | The largest effective speed 14.4 m/s (boost) / 15.0 m/s (Overdrive); uptime 60.2 %, at most 2.27 s in a row; Powerstep 0.06 points behind | 14.4: run, C 7 (`effective_speed_mps` 14.4000000000005). 15.0, 60.2 % and 2.27 s: read, not re-run, `docs/BALANCE_NOTES.md` section 3 (the skilled `longest_multiplier_seconds` 2.2583 and 2.2667 and `multiplier_share` 0.6019 and 0.6022 of C 7 agree with 2.27 s and 60.2 %); 0.06: read, not re-run |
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
  runs); the documents name the first three, point to C 12 for the last, and name no verdict.
- The task-log row of this task in `docs/DEVELOPMENT_STATUS.md` repeats rows 2, 4, 9, 11, 13 and 38 of this file
  (`run_msec=60209`, 59754 and 59766; ten finishes at tick 3794; guards 304 of 304; comparison 9.73 %; 72 entries).
- Rows 10, 14 (part), 16 and 17 rest on session-1 runs of this task whose full tool output was not kept as a file; the
  files they wrote (`SD2/*.json`, `*.jsonl`, `*.log`, `captures/`) exist.
- Rows 30, 31, 34 (cues), 36 (part) and 50 are read from earlier evidence and were not re-run.
