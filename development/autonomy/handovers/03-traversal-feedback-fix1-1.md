# Handover: 03-traversal-feedback-fix1-1 (end of session 3: COMPLETE)

## Goal
Fix ISSUE-1 of REV-03-traversal-feedback (callout-flow-misattributed-at-rail-transfer): each skill callout
shows the FLOW of its own grant (rail transfer of route_technical, event tick 1915 / state tick 1916: GRIND
+10, RAIL TRANSFER +20); label alone only when its own grant paid 0; passive grants never on a callout.

## Design (implemented s1; invariant re-verified in code s2, COMMANDS.md 2.1)
k-th `flow_granted` of a racer = k-th key of `FlowComponent.ledger_keys`. `HudCalloutModel.update(state)`
(called in `RaceHud.show_state`, before `advance`) pairs each callout with the grant of its tick by id + action
code; GOLD STEP = j-th action-3 grant of its tick. Ledger mismatch -> labels alone. FIFO rejected (TD-064
Alternatives).

## Done and verified (evidence: development/autonomy/evidence/03-traversal-feedback-fix1-1/COMMANDS.md)
- Code/tests: scripts/ui/hud_callout_model.gd, scripts/ui/race_hud.gd, tests/ui/test_flow_hud.gd (new test,
  cases a-f + missing key), tests/ui/test_traversal_hud.gd, tests/racers/test_traversal_effects.gd (amount
  check restored).
- Docs: TECHNICAL_PLAN TD-054 item 5 note + TD-064 item 1/Alternatives/Status; FLOW_SYSTEM 19.1, 19.3, 22.2,
  22.7; ARCHITECTURE 4.32; KNOWN_ISSUES section J row (s3); DEVELOPMENT_STATUS task-log row (s3).
- Captures: rail_transfer.png retaken at 3 sizes; 6 sheets recomposed; CAPTURES.md updated (s2, 2.5).
- s3: `tools/dev/import` exit 0 (3.2); whole long run exit 0, 152 suites, 1101 tests, failed=0, included=33,
  run_msec=133012 (3.3, long_run_session3.txt); final default run exit 0, 152 suites, 1068 tests, failed=0,
  engine_warnings=0, run_msec=59470 (3.5). Earlier final-code run 59573 (2.8).

## Open problems
- None for this task. KI-066 margin is thin (0.43-0.53 s under 60 s); KI-080 hygiene load test ~4.8 s in whole
  runs (5.09 s once in a filtered run). Neither caused by this repair.

## Next action
Return structured output status complete; commit "fix(ui): show the FLOW of each callout's own grant at a
rail transfer".
