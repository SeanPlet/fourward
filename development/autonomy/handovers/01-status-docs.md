# Handover 01-status-docs (session 1)

Goal: close Phase 01 in the documents (DEVELOPMENT_STATUS head + gate matrix, KNOWN_ISSUES consolidation incl. KI-035,
README, GAME_DESIGN new, roadmap state columns, consistency_check.md). Documents only. HEAD 71e8c7abd1774bf6cae173e49b3e67bd7e92c057.

## Files in evidence folder (development/autonomy/evidence/01-status-docs/) so far
- finish_runs.jsonl (10 clean, hashes equal to 01-race-simulation log), race_run_headless.jsonl, captures/ (12 PNG), bench/ (stress + greybox smoke json, stress png)
- COMMANDS.md WRITTEN with sections 1-12; two placeholders remain: `RENDERED_RUN_PLACEHOLDER` (section 7) and `FINAL_RERUN_PLACEHOLDER` (section 12).
  Also fix its intro line: sections 6.5, 6.7, 6.8 abbreviate output (say so).
- new_head.md WRITTEN (new head of DEVELOPMENT_STATUS: summary, what exists, environment, final verification, captures, matrix G1-G8+EXT1,
  known issues, next steps). One placeholder remains: `RENDERED_RESULT_PLACEHOLDER` (row 5 of final verification table). Facts verified, see chat.
  Also still to add to the head: row 7 "state after last edit" is referenced to SD section 12.

## Background job (started this session)
Rendered ten-finish: `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-status-docs/rendered_finish_runs.jsonl`
(task id bvum0lbvx; output file C:\Users\Sean\AppData\Local\Temp\claude\0c7686f3118fcda3\2c77291f-f432-4725-b46f-21178d0b4f61\tasks\bvum0lbvx.output).
At last read races 1-4 clean (race 1 max_ticks_in_frame 3 at tick 3, others 1, dropped 0, nodes 190/190, 1920x1080, frames ~10426-10436).
Do NOT run another engine command until it exits. Read the output file for RACE_RUNS_SUMMARY; fill placeholders.

## Next actions (in order)
1. Wait for background job; fill RENDERED_RUN_PLACEHOLDER (COMMANDS.md section 7) and RENDERED_RESULT_PLACEHOLDER (new_head.md).
2. Write `cut_old_head.gd` in evidence folder: reads res://docs/DEVELOPMENT_STATUS.md, keeps from the line `## Phase 00 task log` to EOF,
   prepends new_head.md content, writes docs/DEVELOPMENT_STATUS.md; run `tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs/cut_old_head.gd`
   (pattern: development/autonomy/evidence/00-status-docs/cut_old_head.gd). Then Edit the Phase 01 task log intro paragraph
   ("The head of this file ... still describes the state at the Phase 00 gate" -> now rewritten) and append a row for `01-status-docs` (script can append).
3. KNOWN_ISSUES.md: add header note (count after: 6 BLOCKED, 9 UNVERIFIED, 32 OPEN, 16 resolved = 63); move KI-035 to section E with evidence
   (roadmap state columns updated; git diff of roadmap); add KI-063 (PERFORMANCE_REPORT entry 2 section 1 says sections 11.5 and 12 rows name
   their build, but the section 12 table has no build column; REV-01-performance-baseline I1; owner: follow-up doc pass); add section
   "Phase 01 register" table (opened KI-043..KI-063; closed 12: KI-014,017,026,032-038,040,042; changed: KI-007,013,022,023,027,029,030,058,059...)
   with status, evidence, owning phase; KI-059 sentence: this task's run 57165 ms, 86 suites, 703 tests. Note old paths scripts/boot/user_args.gd and
   tests/boot/test_user_args.gd are gone (Glob shows only boot.gd and test_boot_scene.gd) -> KI-040 remainder resolved.
4. DEVELOPMENT_ROADMAP.md sections 1-3 (+4 state columns): Phase 00 state "Passed, gate accepted 2026-12-23 (a731e76)"; Phase 01 "In progress: tasks 1-11 passed with reviews, 12 running, GATE-01 pending";
   section 2 table states (all Passed; GATE-00 passed); section 3 documents state (GAME_DESIGN exists after this task, TESTING_GUIDE, PERFORMANCE_REPORT, PERFORMANCE_BUDGETS exist, BENCHMARKING, RENDERER_DECISION exist);
   section 4 export templates row (exports done; wrapper denied KI-030). Change no deliverable/gate/owning phase; set column header dates to 2026-12-25.
   Also fix text "(none of these exists yet)" paragraph after section 3 table.
5. README.md rewrite (state on 2026-12-25 in two paragraphs with limits; commands of COMMANDS.md section 6: race `tools/dev/godot`, quit-after note, tests, ten-finish, capture, benchmark).
6. docs/GAME_DESIGN.md new: movement (MovementConfig values in resources/movement/movement_config.tres: 12/18 m/s, 2.2 m, 0.16 s, 1.5 m, 0.7 s, 0.10/0.08 s, 5 lanes, recoveries .35/1.2/1.5, protection .75, plan values queued shifts 1, jump_air 0.6, ease 4.0, min acc 3.0, slide buffer .1, racer 0.6x0.6x1.8/0.7, minor_hit_speed_factor 0.5; TD-028),
   collision/recovery (TD-031, TD-032; shapes table), race/finish (TD-033: countdown 3 s=180 ticks, limit 110 s, course 720 m finish, checkpoints 190/370/550, 5 lanes 2.2, start lanes 2,1,3,0, 7 event types), tick (TD-002/041: 60 tps, max_ticks_per_frame 4, max_replay 30),
   camera (follow_camera_config.tres: 7.2, 4.5, 62, 15.5, share .7, rate 20, jump share .35, slide drop .06, vertical rate 10, placement 40, focus 1.5, radius .3, release 4, mask 2; TD-038), HUD (hud_config: go 1.0, swap .18, digits 3; TD-040; 08 s5),
   input (TD-035 table, TD-037 settings dead zone .5, release ratio .6, repeat 0/0.2). Deviations: pack gives no number -> plan values; jump has no controller binding (A is jump_context); one controller jump button; contextual priority list is Phase 02; countdown 3 s plan value; Space doubles as ui_accept; HUD uses engine font (KI-008); camera framing differs from pitch inside MASTER 6 ranges (KI-049); tick rounding (lane change 10 ticks = 0.167 s at 60).
   Cite TD ids; nothing from Phases 02-10 as built.
7. consistency_check.md (every count/result/state with source), update COMMANDS.md section 12 after final `tools/dev/import`, `tools/dev/run_tests`, `git status --short`, `git diff --stat`.
8. Return structured output (task_id 01-status-docs).

## Open problems
- Bash allows one command, no awk/pipes. Use Read/Grep only. Avoid huge Glob/Read outputs (context at 66%).
