# Consistency check of task 01-status-docs

Every statement of `docs/DEVELOPMENT_STATUS.md`, `docs/KNOWN_ISSUES.md`, `README.md` and `docs/GAME_DESIGN.md` that
names a count, a result or a state is listed with its source: a command of `COMMANDS.md` ("CMD n"), a data file or a
test file that this task read, a ledger or review file that it read, or the evidence file of an earlier task that it read
and names (then labelled "read, not re-run"). A statement is never supported only by the claim of another document: where
a number appears first in another document, the source below is the underlying file. Checked on 2026-12-25 at HEAD `71e8c7a`.

## 1. Counts and results from commands run by this task

| Statement | Document | Source |
|---|---|---|
| Import exit 0, no error line | STATUS (final verification 1, G6), README | CMD 2 (and CMD 12 after the last edit) |
| 86 suites, 703 tests, 0 failed, 0 skipped, `engine_warnings=0`, `run_msec=57165` (57.2 s, 2.8 s below 60 s); after the last edit the same counts with `run_msec=57556` (57.6 s, 2.4 s below 60 s) | STATUS, README, KI-059 | CMD 3 and CMD 12, lines `TESTS_DURATION`, `TESTS_INFO`, `TESTS_SUMMARY` |
| Suites and tests per area: app 5/46, architecture 3/29, benchmark 12/106, boot 1/17, camera 3/26, capture 4/9, core 8/67, data 5/38, debug 2/6, environment 2/13, harness 3/34, hygiene 1/7, input 2/20, movement 18/163, project 2/10, race 8/70, racers 4/23, ui 3/19 (sum 86/703) | STATUS "What exists", GAME_DESIGN | CMD 3, the `TEST_SUITE` lines added up by this task per folder; the sums equal the summary |
| Three `ERROR:` blocks in the test output are probes that tests provoke | STATUS, README | CMD 3: the blocks name `tests/app/test_scripted_race_runs.gd:190` and `:198` and `tests/racers/test_racer_visual.gd:141`; `engine_warnings=0`, `failed=0` |
| `BOOT_OK frames=120 drawn=0 display=headless ... canvas_scale=0.0333` | STATUS | CMD 4 |
| Ten finishes headless: 10 clean, 0 not clean, tick rate 60, `finish_tick` 3794, `finish_fraction` 0.537312303970785, all counters 0, `hashes_equal` true | STATUS, README, GAME_DESIGN | CMD 5; `finish_runs.jsonl` |
| The ten pairs of `final_hash` and `samples_hash` equal those of the log of `01-race-simulation` | STATUS | Grep of both files for `final_hash` and `samples_hash`: ten equal pairs (recorded in CMD 5) |
| Rendered ten finishes on the final tree: `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=190 nodes_most=190 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0 display=Windows`, exit 0 | STATUS (row 5, G1), task log row | CMD 7 (the summary line printed by the command) and `rendered_finish_runs.jsonl` |
| Every rendered record: `finish_tick` 3794, `finish_fraction` 0.537312303970785, `hashes_equal` true, 190 nodes at start and end, `dropped_ticks` 0, viewport 1920x1080, driver d3d12; `max_ticks_in_frame` 3 in race 1 only (at tick 3), 1 in races 2 to 10 | STATUS (row 5) | `rendered_finish_runs.jsonl` read in full (ten lines) |
| The `final_hash` and `samples_hash` of each rendered record equal those of the same line of `finish_runs.jsonl` | STATUS (row 5) | Grep `-o` of both keys in `finish_runs.jsonl` (ten values each) compared by this task with the ten rendered lines: all ten pairs equal |
| Filtered test run `suites=2 tests=10 failed=0` | STATUS, README | CMD 6.1 |
| Rendered boot run `drawn=119 root=1920x1080` | STATUS, README | CMD 6.2 |
| `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=greybox_01` after `--quit-after 300` | STATUS, README | CMD 6.3 |
| One scripted race `clean=1`, finish tick 3794, `node_growth=0`, `wall_seconds` 63.25 | STATUS, README | CMD 6.4 |
| Race capture `shots=12 saved=12 failed_checks=0`; `g03` opened and described | STATUS, GAME_DESIGN | CMD 6.5; the file `captures/g03_greybox-race_jump_1920x1080.png` was opened |
| Stress benchmark `valid=true`, frames 12006, p99 2.628 ms, 264 draw calls, hash `9ce9234277b4`; editor binary, smoke only | STATUS | CMD 6.6; `bench/stress_status_smoke.json` (`engine_build_type` "debug") |
| `BENCH_BUDGET_OK limits=17 breaches=0` against `budget_phase01_stress_corridor.json` and against `budget_phase00_greybox_scene.json` | STATUS, README | CMD 6.7, 6.8 |
| Greybox benchmark hash `d95c160cd165` | STATUS, README | CMD 6.8 |
| Hardware (i7-8700K, 12 logical cores, 34,289,475,584 bytes, RTX 3080 Ti, driver 32.0.16.2147, Windows 10.0.19045, 2560x1440 at 165.08 Hz, 1920x1080 window) | STATUS "Verified environment" | `bench/stress_status_smoke.json`, object `context`, lines 547 to 578 |
| `tools/dev/godot`, `import`, `run_tests`, `capture` were run | STATUS | CMD 2 to 6 |
| Counts of scripts per folder: core 9, movement 10, race 11 | STATUS | File search `scripts/*/*.gd` (this task), counted by folder |
| Phase 01 test counts per area quoted in GAME_DESIGN (movement 18 suites 163 tests, race 70, camera 26, racers 23, ui 19, input 20) | GAME_DESIGN | CMD 3 (see the per-area row above) |
| The two old `UserArgs` paths are gone | KI-040 note | File search: `scripts/boot` has `boot.gd` only; CMD 3 lists `tests/boot/test_boot_scene.gd` only |
| `tests/camera` holds 3 suites (the chase camera suite is deleted) | STATUS | CMD 3 |

## 2. Ledger, review and git facts (read)

| Statement | Document | Source |
|---|---|---|
| `PLAN-01` PASSED at `b71c817`; the eleven major builds PASSED at `bbde801`, `d44dec7`, `87a509f`, `a162213`, `a52db70`, `f140348`, `3226a28`, `61f2372`, `dc6b354`, `e98fd61`, `71e8c7a` | STATUS G5 | `development/autonomy/tasks.json` (`commit` field of each task; the `id` field follows the object) and `git log --oneline -20` (the same hashes and subjects) |
| `01-status-docs` RUNNING, `GATE-01` PENDING, phase 01 OPEN, `PLAN-02` exists | STATUS, ROADMAP | `tasks.json` lines 9135, 505 to 525 and the `phases` object at its end; Grep for `PLAN-02` |
| 16 review tasks exist (5 of Phase 00, 11 of Phase 01); none for `PLAN-01` or `01-status-docs` | STATUS G5 | Grep count of `"id": "REV-` in `tasks.json` (16); Grep for `REV-01-status-docs`, `REV-PLAN-01` (0) |
| Twelve review records `REV-01-*`, every verdict PASS, reviewed snapshots `a995999`, `0967582`, `a1f3249`, `5d808e1`, `3ea9bde`, `9082768`, `3779332`, `d958c8f`, `2cf2a79`, `27fc0ee`, `83be16c`, `950d419` | STATUS G5 | `development/autonomy/reviews/REV-01-*.json`: fields `verdict` and `reviewed_sha` (Grep) |
| Only `REV-01-performance-baseline-1.json` lists an issue (I1, minor) | STATUS G5, KI-063 | Grep of `"issues":` in the twelve records: eleven `[]`, one with I1 |
| QUALITY_ISSUES.json: three issues, all minor, `CLOSED_BY_PASSING_REVIEW`; BLOCKERS.md has no entry | STATUS G5 | `development/autonomy/QUALITY_ISSUES.json` (Read lines 44 to 65 and Grep of `severity` and `status`); `BLOCKERS.md` (Grep count of non-blank lines: 1; see CMD section 8) |
| `GATE-00` accepted 2026-12-23 at `a731e76` | ROADMAP | `tasks.json`, object `phases`, key `"00"` |
| Rendered ten-finish logs of four earlier tasks: 10 `"clean":true` lines each | STATUS G1 | Grep count of `"clean":true` in each `rendered_finish_runs.jsonl` (10, 10, 10, 10) |
| The control run with a wrong base speed: ten `"clean":false` lines | STATUS G1 | Grep count in `development/autonomy/evidence/01-race-simulation/finish_runs_wrong_speed.jsonl` (10) |
| `tools/dev/export` call denied to three tasks | STATUS, README, ROADMAP | The three records of the denied call: `development/autonomy/evidence/00-performance-baseline/COMMANDS.md` line 1033 (`Permission to use Bash with command tools/dev/export release "Windows Desktop" bench_p00 has been denied.`), `development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md` line 392 (`... fourward_latency has been denied.`) and `development/autonomy/evidence/01-stress-corridor/COMMANDS.md` line 318 (`... stress_release has been denied.`); `01-performance-baseline/COMMANDS.md` line 93 and `01-renderer-repeat/COMMANDS.md` line 55 repeat "denied to three earlier tasks". `docs/KNOWN_ISSUES.md` KI-030 is the register entry, not the source. Not re-run (a worker may not run it) |
| Four colour variants of the racer, sharing one mesh, skin and animation set | STATUS "What exists" and the task log, GAME_DESIGN section 7 | `scripts/racers/racer_visual.gd` line 32 (`VARIANT_COLORS`, four entries `#EF4444`, `#A855F7`, `#FACC15`, `#38BDF8`) and `tests/racers/test_racer_visual.gd` lines 11 and 73 to 94 (`VARIANTS = 4`, `test_four_variants_share_mesh_skin_and_animations_and_differ_in_colour_only`), which passes in the run of `tools/dev/run_tests` (`01-status-docs/COMMANDS.md` and `01-status-docs-fix2-1/COMMANDS.md`) |
| One export preset, `Windows Desktop` | STATUS "What exists" | `export_presets.cfg` lines 1 to 4 (`[preset.0]`, `name="Windows Desktop"`, `platform="Windows Desktop"`; no `[preset.1]`, Grep of `^\[preset` printed one match) and `tests/benchmark/test_bench_export.gd` (the guard of the preset; passes in the run of `tools/dev/run_tests`) |
| About 65 s for one scripted race and about 11 minutes for ten (README) | README "Commands" table | `wall_seconds` of the records: `development/autonomy/evidence/01-status-docs/race_run_headless.jsonl` line 1 (63.248339) and the ten lines of `rendered_finish_runs.jsonl` (63.236261 to 63.262388, ten times about 63.25 s = about 632.5 s = 10.5 minutes, plus the start of the process). The README says "about" for both: the figure is the wall time of the race plus the start, not a measurement of a frame time |

## 3. Numbers of earlier measurements, read and not re-run

| Statement | Document | Source |
|---|---|---|
| Latency p99 on the exported release build at cap 120: 25.573 and 17.821 ms (60 ticks per second), 17.659 and 15.887 ms (120); target 33.3 ms; 300 injections each; `lost` and `doubled` 0 | STATUS summary and G2 | `development/autonomy/evidence/01-input-latency-tick-rate/latency_summary_output.txt` lines 98, 105, 63, 71 |
| 16 latency and 2 cost runs; median step 74 microseconds at 60 | STATUS G2 | the same file: 8 `build=editor` and 8 `build=export_release` latency lines, two `mode=cost` lines (`export_60tps_cost.json`: `step_us=74.0/...`, `share_step` median 0.0044 = 74/16667) |
| Editor-binary run `editor_60tps_cap60_r2.json` p99 34.181 ms | STATUS G2 | the same file, line 48 |
| Entry 2: 104 runs (100 release, 4 debug), median p99 2.562 ms, unreserved share 4.165 ms, reserved items 0.962 ms, A-053 | STATUS summary, G4, G7 | `docs/PERFORMANCE_REPORT.md` entry 2 lines 705 to 709, 725 to 726, 861 to 862 (Grep for `2.562`, `0.962`, `A-053`) |
| Twelve of the seventeen limits have no headroom; density margin 0.083 ms, density 8 exceeds by 0.002 ms | STATUS G7, KI-029 | `docs/PERFORMANCE_REPORT.md` entry 2 section 14 items 1 and 6 (Read) |
| "No breach of section 7 was found" | STATUS G7 | `docs/PERFORMANCE_BUDGETS.md` lines 415 to 425 (Read) |
| Review reproduced 104 of 104 runs and 271 of 271 table rows | STATUS G7 | `tasks.json`, `last_result.reason` of `REV-01-performance-baseline` (Read) |
| Section 12 of entry 2 has no build column; section 1 says its rows name their build | KI-063, STATUS | `docs/PERFORMANCE_REPORT.md` lines 712 to 715 and 1326 to 1332 (Read) |
| Forward+ on D3D12 stays (TD-043); addendum sections 15 to 22 | STATUS | `docs/RENDERER_DECISION.md` and `docs/TECHNICAL_PLAN.md` TD-043 heading (Grep); not re-run |
| A lane change takes 10 ticks (0.167 s) and the coyote time 5 ticks (0.083 s) at 60 ticks per second | GAME_DESIGN section 3 | The rounding table of `development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md` section 12, lines 875 and 879, the output of `rounding_table.gd` (`movement.lane_change_seconds seconds=0.16 ticks_exact=9.6 ticks=10 effective_s=0.16667`; `movement.coyote_seconds seconds=0.08 ticks_exact=4.8 ticks=5 effective_s=0.08333`), and the arithmetic of `seconds_to_ticks`: 0.16 x 60 = 9.6 rounds to 10 (10/60 = 0.1667 s); 0.08 x 60 = 4.8 rounds to 5 (5/60 = 0.0833 s). Rounding table not re-run by this task |
| The HUD shell costs about as much p99 as the four racers in the stress corridor (GAME_DESIGN section 8) | GAME_DESIGN | `development/autonomy/evidence/01-performance-baseline/tables.md` lines 116 and 118 (reserved-item rows, exported release build: the four racers +0.398 ms, the HUD shell +0.431 ms median warm p99; the means +0.2346 and +0.1447 ms, so "about as much" holds for p99 only and the document says p99). Read, not re-run; one machine, one build |
| Target of stable 60 FPS, 16.67 ms frame time and a 1 % low of at least 50 FPS on lower-spec hardware, unverified and external | STATUS EXT1 | `Fourward_Development_Pack_V5_3/09_PERFORMANCE_AND_ENVIRONMENT.md` line 30 (the target as a pack clause; Grep for `60 FPS`, `16.67` and `50 FPS` matched on that line) and `docs/PERFORMANCE_BUDGETS.md` section 1, line 30 of the file (row "At least stable 60 FPS | 16.67 ms | at least 50 FPS | ... | **Unverified, external**: no second machine exists (KI-003)") |
| Captures exist for camera, racer, HUD (three sizes), corridor, renderers | STATUS "Captures" | File search of the evidence folders of the five tasks (this task); only two images of this task were opened |

## 4. Tunables of GAME_DESIGN against the data files (read)

| Tunables | Source file | Result |
|---|---|---|
| 12.0, 18.0, 2.2, 0.16, 1.5, 0.7, 0.10, 0.08, 5, 0.35, 1.2, 1.5, 0.75, 1, 0.6, 4.0, 3.0, 0.10, 0.6, 0.6, 1.8, 0.7, 0.5 | `resources/movement/movement_config.tres` | Equal to the table of GAME_DESIGN section 3 and 4 |
| 60, 4, 30 | `resources/movement/simulation_config.tres` | Equal |
| 7.2, 4.5, 62.0, 15.5, 0.7, 20.0, 0.35, 0.06, 10.0, 40.0, 1.5, 0.3, 4.0, 2 | `resources/camera/follow_camera_config.tres` | Equal |
| 1.0, 0.18, 3 | `resources/ui/hud_config.tres` | Equal |
| `greybox_01`, 5 lanes, 2.2 m, route 760 m, finish 720 m, checkpoints 190, 370, 550, start lanes 2, 1, 3, 0, countdown 3.0 s, limit 110.0 s, four anchors | `resources/maps/greybox_course.tres` (Grep) | Equal |
| Hazard shapes: low barricade `s` -0.2 to 0.2 (0.4 m deep), lateral -1.0 to 1.0 (2.0 m), height 0.0 to 0.6, tag `low`; overhead sign same depth and width, height 1.0 to 3.0, tag `overhead`; full blocker `s` -0.5 to 0.5 (1.0 m), height 0.0 to 3.0, tag `blocks`; gap `s` -2.5 to 2.5 (5.0 m), lateral -1.1 to 1.1 (2.2 m), height 0.0 to 0.0, tag `gap`; scheduled blocker as the full blocker with tags `blocks` and `major` | `resources/obstacles/low_barricade.tres`, `overhead_sign.tres`, `full_blocker.tres`, `gap.tres`, `scheduled_blocker.tres` (Grep of every property, repair task `01-status-docs-fix1-1`) | Equal to GAME_DESIGN section 4 |
| Schedule of the scheduled blocker: `start_seconds` 0.5, `travel_seconds` 2.0, `delta_s` -24.0, `returns = true` (back and forth without end, TD-031 item 10) | `resources/obstacles/scheduled_blocker.tres` lines 8 to 13; `tests/data/test_obstacle_data.gd` passes in CMD 3 | Equal to GAME_DESIGN section 4 (the sentence "and back again, without end" was added by the repair, defect I4) |
| Ten actions in the input map: `lane_left`, `lane_right`, `jump`, `jump_context`, `slide`, `powerstep`, `boost`, `active_card`, `standings`, `options`; action dead zone 0.5 in each | `project.godot` lines 35, 88, 141, 179, 208, 254, 283, 311, 340, 369 (action keys) and the `"deadzone": 0.5` line of each (Grep, repair task) | Equal to GAME_DESIGN section 2 and STATUS "ten actions" |
| Default keys and buttons: lane left A (65) or Left (4194319), left stick axis 0 at -1.0, D-pad left (button 13); lane right D (68) or Right (4194321), axis 0 at +1.0, button 14; jump W (87) or Up (4194320) and **no** controller event; jump_context Space (32) and button 0 (A); slide S (83) or Down (4194322) and button 1 (B); powerstep E (69) and button 9 (left bumper); boost Shift (4194325) and axis 5 at +1.0 (right trigger); active_card Q (81) and button 2 (X); standings Tab (4194306) and button 3 (Y); options Esc (4194305) and button 6 (menu) | `project.godot` lines 48 to 392 (`physical_keycode`, `button_index`, `axis` and `axis_value` lines, Grep, repair task) | Equal to GAME_DESIGN section 2 table "Defaults" |
| `InputSettings` values `stick_dead_zone` 0.5, `stick_release_ratio` 0.6, `lane_repeat_delay_seconds` 0.0, `lane_repeat_interval_seconds` 0.2 | `scripts/input/input_settings.gd` lines 10, 13, 16, 18 (the script defaults; read in full, repair task) | Equal. No test compares them with a cited table: `tests/input/test_race_input_sampler.gd` reads the defaults and changes them in cases, so GAME_DESIGN says so (defect I2) |
| Pack values: 12, 18, 2.2, 0.16, 1.5, 0.7, 0.10/0.08, 0.35, 1.2, 1.5, 0.75 | `Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md` lines 20 to 33 (Read); `tests/data/test_movement_defaults.gd` (table with a cited fragment per value, passes in CMD 3) | Equal |
| Camera pack ranges 7 to 9 m, 4 to 5 m, 60 to 65 degrees, 15 to 22 degrees and the chosen 7.2, 4.5, 62.0, 15.5 | `tests/data/test_camera_defaults.gd` lines 24 to 31 (the four MASTER 6 fragments "Start 7–9m behind", "4–5m above", "vertical FOV about 60–65°", "downward pitch 15–22°", each required to stand in `MASTER_PROMPT.md` by `test_every_cited_fragment_stands_in_its_source`), lines 54 to 59 (`RANGES`), lines 105 to 122 (each value inside its range); the test passes in CMD 3 | Equal. This replaces the earlier source "TD-038 item 8" |
| Plan values of the camera (0.7, 20.0, 0.35, 0.06, 10.0, 40.0, 1.5, 0.3, 4.0, 2) | `tests/data/test_camera_defaults.gd` lines 32 to 51 (each cited to a TD-038 table row and required to stand there) and `resources/camera/follow_camera_config.tres` (row above) | Equal |
| Seven event types: `race_started`, `checkpoint_passed`, `hit`, `fell`, `recovered`, `finished`, `race_ended`, and the tags `minor`, `major`, `fall`, `all_finished`, `time_limit` | `scripts/race/race_events.gd` lines 21 to 27 and 34 to 38 (the constants; Grep, repair task) | Equal to GAME_DESIGN section 5 |
| The 3 s countdown as a plan value | `docs/TECHNICAL_PLAN.md` TD-033 item 1 (Read); `resources/maps/greybox_course.tres` (row above) | Equal |
| 14 recorded input scripts of the greybox course: ten `clean_01` to `clean_10`, `clean_18` (recorded at 18 m/s), `recovery_minor`, `recovery_major`, `recovery_fall` | File search `resources/maps/greybox_scripts/*.tres` (Glob, repair task): 14 files | Equal to STATUS "What exists" and the task log |
| Four recorded stress scripts | File search `resources/maps/stress_scripts/*.tres` (Glob, repair task): `stress_0` to `stress_3`, 4 files | Equal to STATUS "What exists" |
| Nine named clips of the racer visual: `idle`, `run`, `jump`, `fall`, `land`, `slide`, `stumble`, `crash`, `recover` | `scripts/racers/racer_clip_selector.gd` lines 25 to 35 (`CLIP_NAMES`; Grep, repair task) | Equal to GAME_DESIGN section 7, STATUS and KI-055 |
| README "10 of 16 living documents exist, this file included; six other" | `docs/DEVELOPMENT_ROADMAP.md` section 3 table (lines 110 to 127, Read, repair task): rows 1 to 5, 12 to 16 are "Exists" (10), rows 6 to 11 are "Does not exist" (6); the file search `docs/*.md` (Glob, repair task) shows `GAME_DESIGN`, `ARCHITECTURE`, `DEVELOPMENT_ROADMAP`, `DEVELOPMENT_STATUS`, `ASSET_LICENSES`, `TESTING_GUIDE`, `KNOWN_ISSUES`, `PERFORMANCE_REPORT`, `PERFORMANCE_BUDGETS` present and none of `MULTIPLAYER_SETUP`, `UPGRADE_CATALOG`, `TRACK_SEGMENT_GUIDE`, `FLOW_SYSTEM`, `BROADCAST_AND_COMMENTARY`, `BALANCE_NOTES` (and `README.md` is the tenth) | Equal; the nine documents in the README table plus README itself are 10 |
| The restart button: the end panel builds a `Restart` button, `RaceScreen.offer_restart` shows it after a race, `GameManager` sets `offer_restart` false for scripted runs | `scripts/ui/hud_end_panel.gd` lines 9 to 58; `scripts/app/race_screen.gd` lines 38 to 40, 269 to 295; `scripts/app/game_manager.gd` line 201 (Grep, repair task); `tests/app/test_race_screen.gd` lines 249 to 298, `tests/app/test_game_manager.gd` line 52, `tests/app/test_scripted_race_runs.gd` line 54; TD-040 item 7 (`docs/TECHNICAL_PLAN.md` line 2142) and TD-037 item 7 (line 1840) | Equal to GAME_DESIGN sections 5 and 8 (defect I3). The tests pass in CMD 3 |
| GAME_DESIGN tunables with a cited-table test: movement and collision, simulation, camera, course, hazard shapes. Without one: input, HUD | `tests/data/` holds `test_movement_defaults.gd`, `test_simulation_defaults.gd`, `test_camera_defaults.gd`, `test_course_data.gd`, `test_obstacle_data.gd` (Glob, repair task); no test of `InputSettings` or `HudConfig` values against a table (Grep of `stick_dead_zone`, `lane_repeat`, `go_seconds`, `swap_seconds`, `speed_digits` in `tests/`: uses and range checks only) | Equal to the sentence of GAME_DESIGN "Short names" (defect I2) |

## 5. Counts of the known-issues register

| Statement | Source |
|---|---|
| 6 BLOCKED (KI-003 to KI-008) | Section A of `docs/KNOWN_ISSUES.md`, counted by this task |
| 9 UNVERIFIED (KI-009, 010, 011, 012, 013, 028, 030, 044, 055) | Section B, counted |
| 32 OPEN: section C 29 rows (KI-018 to 025, 027, 029, 031, 043, 045, 047 to 054, 056 to 063) and section D 3 rows (KI-039, 041, 046) | Sections C and D, counted after the edits of this task |
| 16 resolved (KI-001, 002, 014, 015, 016, 017, 026, 032 to 038, 040, 042) | Section E, counted after KI-035 was added |
| 63 entries | Sum 6 + 9 + 32 + 16 = 63 |
| 22 opened by Phase 01 (KI-042 to KI-063; 41 entries at the Phase 00 gate plus 22 gives 63) | The 41 of the Phase 00 gate: the header note of `docs/KNOWN_ISSUES.md` (lines 3 to 10: "KI-032 to KI-041 are new", consolidated by `00-status-docs`); KI-042 first appears in commit `d44dec7` (task `01-collision-recovery`) and KI-043 to KI-063 in later Phase 01 commits: `git log --oneline -S"KI-042" -- docs/KNOWN_ISSUES.md` printed `87a509f` and `d44dec7`; the update notes at lines 27 to 28 ("KI-042 is new ... 42 entries") and 30 to 34. KI-042 was missed in the first version of this check, which said 21 (defect I1, corrected) |
| 12 closed (KI-014, 017, 026, 032, 033, 034, 035, 036, 037, 038, 040, 042), each with its evidence | Section E rows of `docs/KNOWN_ISSUES.md` (Grep for `KI-042` and the other rows, repair task) and the section G list; KI-042 resolved by `87a509f` (task `01-race-simulation`) as the same `git log` output shows |
| The same counts for 2026-12-25 before this task: 62 entries, 32 OPEN, 15 resolved | The update note of task `01-performance-baseline` at the top of the file |
| STATUS "Known issues" points to the 63 count in "its consolidation note of 2026-12-25 at the top of the file"; the dated count of 2026-12-23 under "Status values" (41 entries) is marked as history, superseded by that note | `docs/KNOWN_ISSUES.md` lines 102 to 109 (the note with 6/9/32/16 = 63) and the paragraph under "Status values" (repair task `01-status-docs-fix2-1`, defect S2-I3). The file has no section "Count" |

## 6. Roadmap state columns (KI-035)

Changed cells: the three column headers "State on 2026-12-22" of sections 1, 3 and 4 and the intro sentence of section 2;
Phase 00 and Phase 01 in the table of section 1; the states of tasks 3 to 8 and `GATE-00` in section 2; the cells for
`docs/GAME_DESIGN.md`, `docs/ARCHITECTURE.md`, `docs/TESTING_GUIDE.md`, `docs/PERFORMANCE_REPORT.md` and
`docs/PERFORMANCE_BUDGETS.md` in section 3 and the paragraph after its table; the export row of section 4. Sources: the
ledger commits of section 2 above; the file search of `docs/` (15 Markdown files). Unchanged: every cell of the columns
"Deliverable (05)", "Acceptance gate (05)", "Deliverable", "Owning phase", "Later updates", "Cannot be verified in the
mission" and "What it blocks". `git diff --stat` after the last edit is in CMD 12.

## 7. Not verified, and labelled so in the documents

Lower-spec and midrange hardware (EXT1); device, operating-system and display latency, and feel; physical controllers;
licensed fonts; the editions "Home" of Windows, Git, Python and Claude Code versions (inherited); the engine update mode;
every measurement of an exported build (not re-run); a race played by a person; the camera, HUD, racer and corridor
capture commands (not re-run; their captures were read from earlier evidence by path only).

## 8. Findings

| # | Finding | Handling |
|---|---|---|
| F-1 | `docs/PERFORMANCE_REPORT.md` entry 2 section 1 says the rows of section 12 name their build; the table has no build column | Not edited (outside scope); KI-063 |
| F-2 | The rows KI-036 and KI-037 of section E say that a later entry or addendum has no review record; the ledger holds PASS records for both tasks | Rows of a register are not rewritten; a note in section G of the known issues states it |
| F-3 | `clean_02` and `clean_03` end in the same `final_hash` and differ in `samples_hash` | Not a defect: the scripts differ (`test_the_ten_clean_scripts_differ_from_each_other` passes in CMD 3); recorded in CMD 5 |
| F-6 | Second review of REV-01-status-docs (S2-I1 to S2-I5): the handover of `01-status-docs-fix1-2` held a user-profile path; the STATUS "Documents" row, the STATUS count pointer into KNOWN_ISSUES, and the STATUS "Where to look" lines for ARCHITECTURE and RENDERER_DECISION named a wrong or stale place; this file lacked rows with a file source for seven statements | Repaired by task `01-status-docs-fix2-1` (evidence `01-status-docs-fix2-1/COMMANDS.md`): the cells and lines corrected, the paragraph of KNOWN_ISSUES under "Status values" marked as history, the rows added to sections 2, 3 and 5 above |
| F-5 | Review REV-01-status-docs found KI-042 missing from the "opened by Phase 01" count (21 instead of 22) and rows of this check that rested on the text of the technical plan or were missing (I1, I5) | Repaired by task `01-status-docs-fix1-1`: counts changed to 22 in KNOWN_ISSUES section G, STATUS and section 5 above; rows of section 4 now name the files that were read; its `COMMANDS.md` holds the final import, tests, smoke run and ten finishes |
| F-4 | The old head of `docs/DEVELOPMENT_STATUS.md` stated the Phase 00 gate and `GATE-00` as pending; replaced by this task, preserved in git at `71e8c7a` | Done |
