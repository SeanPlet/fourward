# Handover: REV-02-perfect-dodge-slide (independent review of 02-perfect-dodge-slide)

Reviewed snapshot: `6412db154279f9fbe4f9d3fec2ec1650e21be1d6` (commit object exists; parent 4eda431). The working
tree holds it on HEAD `cbc269f`; `git diff 6412db15 --stat` shows tracked differences only in the supervisor's
`RUN_LOG.jsonl` and `tasks.json` (untracked task files show as deletions, an artefact of untracked paths).
Reviewer evidence folder: `development/autonomy/evidence/REV-02-perfect-dodge-slide/`.

## State at 65 % context

Done (all from the repository root, one command per call):

| Command | Outcome |
|---|---|
| `tools/dev/import` | exit 0; every step `[ DONE ]`; no `SCRIPT ERROR:` / `Parse Error:` |
| `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=96 tests=766 failed=0`; `TESTS_LONG held_back=7 included=0`; `run_msec=59189` (under 60 s, 0.8 s margin); only `ERROR:` lines are the 3 expected probes |
| `tools/dev/run_tests -- --long --filter=tests/flow/` | exit 0; suites=9 tests=50 failed=0; included=2 (every-tick window test passes) |
| `tools/dev/godot --headless -s res://tests/flow/windows_tool.gd -- --out=res://development/autonomy/evidence/REV-02-perfect-dodge-slide/WINDOWS_rerun.md` | exit 0; `WINDOWS_SUMMARY rows=312 holds=312` (60: 156/156, 120: 156/156) |
| `tools/dev/godot --headless -s res://tests/flow/script_flow.gd -- --out=res://development/autonomy/evidence/REV-02-perfect-dodge-slide/script_flow_rerun.log` | exit 0; `SCRIPT_FLOW_SUMMARY runs=28 same_finish=28 flow_earned_total=0`; all records `outside_window` |
| `git hash-object ...` | denied (no approval surface); not retried |

Verified by reading: SkillOpportunity / SkillOpportunitySet typed Resources; 41 opportunities (22 slides,
19 dodges) + 29 excluded hazards listed with reasons in FLOW_SYSTEM 14.2 (counted by hand from `row_cells`:
70 proxies); Phase 01 authored safe option of a low barricade is a jump (`tests/race/test_course_safe_options.gd`),
so the exclusion reason holds. Validator logic (`scripts/flow/skill_action_validator.gd`), SkillState bytes,
RaceSimulation wiring, TD-048, FLOW_SYSTEM 14, re-pinned hashes (old/new in COMMANDS 3.6/4.4 match the diff),
FINISHES equal Phase 01 evidence (GATE-01 `finish_runs_gate.jsonl`, 01-race-simulation `finish_runs_120.jsonl`
and COMMANDS lines 74-77). No file of `scripts/movement` or `tests/movement` changed (MotionState pins unchanged).

Provisional per-criterion view: AC1-AC9 all PASS on current evidence; no defect found so far. Risk to record
(not a criterion failure): default run at 59.2 s (KI-066 records the thin margin).

## Next action

1. Optional last edge check: lane-change reversal handling in `scripts/movement/movement_integrator.gd` lines
   225-245 and 320-385 versus `_start_dodge` (from_lane = nearest lane of lateral0); judge only, no new runs needed.
2. Write `development/autonomy/evidence/REV-02-perfect-dodge-slide/REVIEW_NOTES.md` (commands + outcomes above).
3. Return the structured verdict (task_id `REV-02-perfect-dodge-slide`, reviewed_task_id `02-perfect-dodge-slide`,
   reviewed_sha `6412db154279f9fbe4f9d3fec2ec1650e21be1d6`).
