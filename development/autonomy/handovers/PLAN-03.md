# Handover PLAN-03 (Plan phase 03: Advanced traversal)

## Goal
Write docs/plans/PHASE_03.md (decomposition, ordering, risks, gate evidence) and return 3-12 proposed_tasks
covering the Phase 03 gate: safe baseline route and technical route both finish (automated runs); no checkpoint
skip or impossible input (validation tests). Standing criteria G4-G7 as in GATE-03 (tasks.json).

## State (session 1, after SUPERVISOR 67 % checkpoint)
- DONE: docs/plans/PHASE_03.md written in full (sections 1-12; definitions 4.1 G1, 4.2 C1-C7, 4.3 I1-I7,
  4.4 rules + slipstream guards D1-D6, 4.5 route model, 4.6 eight templates S01,U05,U06,R02,R03,R04,F01,F02;
  table of 12 tasks in section 5; ordering graph section 6; evidence table section 7; risks P1-P12).
- NOT YET DONE: evidence file development/autonomy/evidence/PLAN-03/COMMANDS.md; tools/dev/import and
  tools/dev/run_tests not yet run this session; structured output not yet returned.
- The 12 proposed tasks (id_suffix, class, prereqs): 1 03-test-time-budget O [PLAN-03]; 2 03-route-graph F0 [1];
  3 03-rail-grinding F0 [2]; 4 03-slipstream F1 [2]; 5 03-segment-templates F1 [3]; 6 03-traversal-validation F0 [5];
  7 03-route-runs F1 [4,6]; 8 03-route-visuals-camera F2 visual [7]; 9 03-traversal-feedback F2 visual [8]
  (includes KI-071 effects in <=3 multimeshes per racer); 10 03-traversal-audio-cues O [3,4];
  11 03-phase03-performance F2 [7,9,10]; 12 03-status-docs S [11].
- Scope notes: task 1 O must exclude tests/core/** (fable-required pattern); simulation tasks use tests/** for
  re-pins; task 9 needs assets/effects/** (gdshaders, F-class ok).

## Next action
1. Run `tools/dev/import`, then `tools/dev/run_tests` (each its own Bash call).
2. Write development/autonomy/evidence/PLAN-03/COMMANDS.md with the exact commands and outputs.
3. Return structured output (task_id PLAN-03, status complete) with the 12 proposed_tasks above.
