# Handover: 03-route-runs (session 5 ended at the 76 % wrap-up; status partial)

## STATE (verified in session 5; evidence COMMANDS.md sections 1-6)
- G1 code of sessions 1-4 unchanged and passing; committed scripts unchanged
  (resources/maps/phase03_scripts/{route_safe, route_safe_cap, route_technical, route_recovery}.tres).
- Session 5 code (tool only, not in the default run): `route_run_pilot.gd` kinds SKILLED_MAIN,
  SKILLED_SHORTCUT, SKILLED_ELEVATED, PLAIN_SHORTCUT (helpers is_skilled, _rides_branch, _takes, _enters;
  keep stages with KEEP_SKIP_COST); `route_comparison.gd` experiments main_skilled, shortcut_skilled,
  elevated_skilled, elevated_shortcut_plain. Final tool run into route_comparison.jsonl: exit 0, verdict
  pass, 55 lines; race tables unchanged. `--filter=track_generation/test_route_runs --long` passed
  (tests=6 failed=0) before PLAIN_SHORTCUT was added (re-run it).
- DOCS DONE: docs/BALANCE_NOTES.md section 6 (6.1-6.7: runs, sections, FLOW by source, 2x2 matrix, race,
  beside 03 timings, findings 1-5 with proposals, not verified); docs/TECHNICAL_PLAN.md TD-062 (before
  "## 3."; TECHNICAL_PLAN is parsed by tests: headings `### TD-`, never the marker "**added** to
  `project.godot`"); evidence RACE_TABLE.md header; COMMANDS.md section 6.
- RISK: hygiene load test `test_every_script_loads_without_an_error` was 4979 ms of its 5000 ms limit in
  the last whole run (pilot now ~60 lines longer, about +8 ms of compile); run_msec last 59811 (< 60000).

## NEXT ACTION (session 6)
1. `tools/dev/import`; `tools/dev/run_tests` (note run_msec and the TEST_SUITE_TIME of
   tests/hygiene/test_scripts.gd); `tools/dev/run_tests -- --filter=track_generation/test_route_runs --long`.
   If hygiene fails by time: it is outside scope (KI-080); report honestly.
2. docs/KNOWN_ISSUES.md (counts after: 6 BLOCKED, 9 UNVERIFIED, 41 OPEN, 24 resolved: 80 entries):
   a. top italic note after the `03-traversal-validation` paragraph (ends "...78 entries._"), before
      "## Status values";
   b. section C rows after KI-078 (line ~427): KI-079 (`CleanFinishChecker` counts each fork tick as a tick
      without progress: 2 per technical run; way +0.2 m at 60 / +0.1 m at 120; workaround in
      route_run_kit.gd/route_race_kit.gd; unblock: checker reads progress along the route graph, a task with
      scripts/race in scope) and KI-080 (hygiene load test near 5 s: filtered cold run 5140/5174 ms fails,
      whole run 4979 ms; this task's six scripts 262 ms of compile, load_probe.gd; unblock: a task with
      tests/hygiene or tests/harness in scope; never weaken silently);
   c. KI-077 item (2): add "_Since task `03-route-runs` (TD-062):_ four recorded scripts run the whole
      course..." and in its unblock column "(2): task `03-route-runs`" -> "...; done by it (TD-062)";
   d. KI-073: append to its unblock column (anchor "or task `03-segment-templates` (the elevated branch) |
      Phase 03 |") the measured cost: BALANCE_NOTES 6.3 / 6.6 finding 2;
   e. KI-066 row (line 417): insert a "**Task `03-route-runs` (...):**" paragraph after the text
      "`development/autonomy/evidence/03-traversal-validation/COMMANDS.md` sections 2.4, 4.1, 4.3, 5.3, 6.2,
      8.4, 8.5, 9.6 and 10)." with 57830 before, 59624/59249/59811 and the final runs;
   f. section J row after the `03-traversal-validation` row (opened KI-079, KI-080; changed KI-066, KI-073,
      KI-077; KI-050 unchanged: no script makes a major hit).
3. docs/TRACK_SEGMENT_GUIDE.md section 13 bullet (line ~686 "No recorded script runs the course...") ->
   done by `03-route-runs` (TD-062). docs/DEVELOPMENT_STATUS.md: row after `03-traversal-validation` in
   "Phase 03 task log" (columns Task id | Date | What now exists | Exact verification commands | Result |
   Evidence path | Unverified items).
4. COMMANDS.md section 7 with the final runs; handover; structured output (complete if all checks pass).
