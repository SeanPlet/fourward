# Handover 01-status-docs (end of session 1, status partial)

Goal: close Phase 01 in the documents. Documents only. HEAD 71e8c7abd1774bf6cae173e49b3e67bd7e92c057.

## DONE (files written, all in scope)
- `docs/GAME_DESIGN.md` (new, complete; tunables verified against .tres files, see consistency_check.md section 4).
- `README.md` rewritten (complete).
- `docs/KNOWN_ISSUES.md`: header note, KI-035 moved to section E, KI-063 added in section C, KI-059/KI-040 sentences, section G "Phase 01 register" added. Counts 6/9/32/16 = 63.
- `docs/DEVELOPMENT_ROADMAP.md` state columns of sections 1-4 updated (KI-035). Complete (a final Grep showed only correct "Not started"/"Does not exist" cells remain).
- Evidence folder `development/autonomy/evidence/01-status-docs/`: `COMMANDS.md` (sections 1-12; PLACEHOLDERS REMAIN), `consistency_check.md` (complete except rendered-run rows depend on CMD 7), `finish_runs.jsonl`, `race_run_headless.jsonl`, `captures/` (12 PNG), `bench/` (2 json + stress png), `new_head.md` (new head of DEVELOPMENT_STATUS; one placeholder `RENDERED_RESULT_PLACEHOLDER` in final-verification row 5), `new_row.md` (task-log row; one placeholder `RENDERED_ROW_PLACEHOLDER`), `cut_old_head.gd` (splice script, NOT YET RUN).
- NOT yet done: `docs/DEVELOPMENT_STATUS.md` is still the OLD Phase 00 head + Phase 00/01 task logs (nothing spliced).

## Background job RESULT (read after the session's structured output): FINISHED, exit code 0
`RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60 nodes_first=190 nodes_most=190 node_growth=0 max_ticks_in_frame=3 dropped_ticks=0 time_scale=1.0 display=Windows out=res://development/autonomy/evidence/01-status-docs/rendered_finish_runs.jsonl`
All ten lines: finish_tick 3794, fraction 0.537312303970785, hashes equal to headless, frames 10426-10438, only race 1 had max_ticks_in_frame 3 (ended at tick 3), viewport 1920x1080, wall_seconds ~63.25. No re-run needed; use this for the placeholders (next actions 2 and 3). The log file itself should exist in the evidence folder (verify with Glob).

## Background job (earlier note)
Rendered ten-finish (id bvum0lbvx) was still running (races 1-8 clean, all hashes equal to headless, dropped_ticks 0; race 1 max_ticks_in_frame 3 at tick 3; nodes 190/190). Output file:
C:\Users\Sean\AppData\Local\Temp\claude\0c7686f3118fcda3\2c77291f-f432-4725-b46f-21178d0b4f61\tasks\bvum0lbvx.output
It writes `rendered_finish_runs.jsonl` in the evidence folder. If the file does not exist or has < 10 lines when the next session starts, the job died: re-run the same command
`tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/01-status-docs/rendered_finish_runs.jsonl`
(about 11 min, nothing else beside it) or, if the desktop is locked, state that honestly in STATUS row 5 (hardware blocker, no headless substitute).

## Session 2 progress
- Done: COMMANDS.md section 7 filled; new_head/new_row placeholders filled; cut_old_head.gd (fixed to insert the row before "Where to look") RAN: CUT_OLD_HEAD_OK; DEVELOPMENT_STATUS.md now has the Phase 01 head; task-log intro and Where-to-look lines fixed.
- Remaining: action 5 (final import/tests/git status/diff --stat, fill COMMANDS section 12 FINAL_RERUN_PLACEHOLDER), action 6 (consistency rows for rendered run + status doc counts), return structured output.

## Session 2 END: ALL DONE
Final import + run_tests (86/703/0, run_msec 57556 and again 57417), git status, diff --stat recorded in COMMANDS section 12; consistency rows added; counts corrected (57.2 s and 57.6 s). Only the structured output remains (status complete).

## (old) NEXT ACTIONS (exact order; 1-4 are DONE)
1. Read the end of the output file / `rendered_finish_runs.jsonl` (Grep count `"clean":true`, and Read the `RACE_RUNS_SUMMARY` line if present). Do not start another engine command while the job runs.
2. Replace `RENDERED_RUN_PLACEHOLDER` in COMMANDS.md section 7 (command, the ten RACE_RUN key facts: finish_tick 3794, fraction, hashes equal to headless, max_ticks_in_frame, dropped_ticks, nodes_at_start/end, frames per race, summary line, exit status), and fix its intro line to say sections 6.5/6.7/6.8 abbreviate output.
3. Replace `RENDERED_RESULT_PLACEHOLDER` in new_head.md and `RENDERED_ROW_PLACEHOLDER` in new_row.md with the same result.
4. Run `tools/dev/godot --headless -s res://development/autonomy/evidence/01-status-docs/cut_old_head.gd` (expects `CUT_OLD_HEAD_OK`; it refuses while a PLACEHOLDER string is in the inputs). Then Edit the Phase 01 task log intro paragraph in docs/DEVELOPMENT_STATUS.md ("**The head of this file (from "Summary" to "Next steps") still describes the state at the Phase 00 gate.** Task `01-status-docs` rewrites it for the Phase 01 gate." -> "The head of this file was rewritten for the Phase 01 gate by task `01-status-docs` (last row below)"), keeping the Since-row paragraphs.
5. Final checks: `tools/dev/import`, `tools/dev/run_tests` (expect 86 suites 703 tests 0 failed; no SCRIPT ERROR/Parse Error), `git status --short`, `git diff --stat`; write them into COMMANDS.md section 12 (replace FINAL_RERUN_PLACEHOLDER), including that git diff --stat lists only: README.md, docs/{DEVELOPMENT_STATUS,KNOWN_ISSUES,GAME_DESIGN(new),DEVELOPMENT_ROADMAP}.md, evidence, handover, supervisor ledgers.
6. In consistency_check.md add any rows for the rendered run; confirm KNOWN_ISSUES/STATUS counts still 6/9/32/16=63; update this handover; return structured output (task_id 01-status-docs, status complete if all above pass).
7. Optional if budget: TESTING_GUIDE.md untouched (no wrong statement found).

## Open problems
- Bash allows one command, no awk/pipes. Use Read/Grep. Avoid huge Glob/Read outputs.
- Possible check: new_head.md says "Phase 01 register ... table" in KNOWN_ISSUES (section G exists). STATUS row 7 refers to COMMANDS section 12.
