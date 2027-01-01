# Handover: 03-route-runs (session 4 ended at the 75 % wrap-up; status partial)

## STATE (verified in session 4; evidence COMMANDS.md sections 1-5, route_comparison.jsonl, RACE_TABLE.md)
- Code DONE, no code change needed: `tests/track_generation/{route_run_pilot, route_run_kit,
  record_route_runs, route_race_kit, route_comparison, test_route_runs}.gd`; committed scripts
  resources/maps/phase03_scripts/{route_safe, route_safe_cap, route_technical, route_recovery}.tres.
- Session 4: test_route_runs.gd header line 8 (101 columns) rewrapped, comment only.
- Checks on the final code: `tools/dev/import` exit 0; whole `tools/dev/run_tests` exit 0,
  run_msec=59811, suites=146 tests=1049 failed=0 (test_route_runs 1003 ms, hygiene suite 4979 ms).
  run_msec before the task 57830; with it 59624, 59249, 59811 -> 0.19 to 0.75 s under 60 s (THIN).
- Comparison tool re-run in session 4 -> exit 0, verdict pass, 35 lines (COMMANDS.md section 5).
- RACE_TABLE.md (evidence) = the four-racer table (criterion 4) with its reading: draft only slot 1
  behind slot 3 on route 0 after the R04 merge (12 points, then 0: same encounter); cross-route ticks
  117/120/60 (60 Hz) and 233/239/120 (120 Hz) paid nothing; no merge swapped any pair; the two fork swaps
  (U06: slot 3 passes 1 and 2; F01: slot 2 passes 1) equal the progress of that tick's movement.
- Known limit found: `tools/dev/run_tests -- --filter=hygiene` FAILS by time in a cold filtered run
  (load test 5140 / 5174 ms > 5000; the runner loads every suite file even when filtered); the whole
  run passes. tests/hygiene is outside scope -> document as KI-080 (not written yet).
- Probes in the evidence folder: load_probe.gd, pool_probe.gd, step_probe.gd, time_probe.gd,
  race_table.gd (all run; numbers in COMMANDS.md section 5).

## NEXT ACTION (session 5) - only documents are left, then the final checks
1. docs/BALANCE_NOTES.md: append "## 6. Are routes meaningful? (Phase 03, no cards)". 06 row: "Measure
   safe, roof/rail, risk, power route times ... Every route has a use; ... no dominant universal route."
   03 line 45: "Risky: ... shorter time if executed correctly; collision penalty can erase gain";
   03 line 48 "Example branch timings" (main 30 s, technical 24 s with clean execution, high-risk 21 s
   perfect but 30+ with crash; read the line to quote it exactly). Numbers from the routes_table line of
   route_comparison.jsonl (60 Hz; 120 within 2 ms): total / 190-454 (U06 fork to R04 merge) / 544-620
   (F01 fork to merge): safe 56.909/22.000/6.333; cap 18 m/s 38.023/14.667/4.222; elevated_plain
   56.717/21.808/6.333; risky 55.909/22.000/5.335; risky crash 56.026/22.000/5.452 (1 minor hit);
   technical 53.439/20.608/5.335 (FLOW 275: dodge 90 slide 60 transition 40 rail 40 transfer 20
   landing 15 trick 10 powerstep 0; spent 240, 6 boosts, 3 mini-turbos); recovery 54.082/21.251/5.334
   (235: rail 20, no transfer; 1 minor hit on the branch). Technical minus safe -3.4696 s (60),
   -3.4708 s (120). Findings + proposals: (1) F01 shortcut DOMINANT: a minor hit costs 0.117 s
   (Phase 01 recovery_minor: 7 ticks), gain 0.998 s, so the crash run is still 0.883 s ahead; propose
   major hazards on the shortcut (Phase 01 recovery_major costs 87 ticks = 1.45 s > 1.0 s gain) or a
   longer shortcut (data of F01; a later task, fingerprint and traversal pins change); (2) elevated branch
   0.19 s faster even plainly (2.31 m shorter) -> propose lengthening it by >= 2.31 m; skilled main route
   through U06-R04 not measured; (3) no FLOW source on the shortcut (KI-073); (4) powerstep 0 (reward
   group shared with the dodge, Phase 02 rule). Every route is used; none useless except that the main
   route through F01 is never faster (same as finding 1).
2. docs/KNOWN_ISSUES.md (next free KI-079): section C rows KI-079 (CleanFinishChecker counts the fork
   ticks as stalled, 2 per technical run; owner a task with scripts/race in scope; workaround in
   route_run_kit.gd / route_race_kit.gd: accepted only when every counted tick is a fork tick with
   positive way) and KI-080 (hygiene load test near its 5 s limit: filtered cold run 5140/5174 ms fails,
   whole-run suite 4979 ms; this task's six scripts cost 262 ms of compile; owner a task with
   tests/hygiene or tests/harness in scope); one row in section J for 03-route-runs (opened KI-079,
   KI-080; changed KI-077 item (2) done, KI-066 with the run_msec above, KI-050 unchanged: no script
   makes a major hit).
3. docs/TRACK_SEGMENT_GUIDE.md section 13: the bullet "No recorded script runs the course..." -> done
   by this task. docs/TECHNICAL_PLAN.md: TD-062 (route runs: pilot, scripts, comparison tool, the
   fork-tick workaround). docs/DEVELOPMENT_STATUS.md: one row in "Phase 03 task log" (columns Task id |
   Date | What now exists | Exact verification commands | Result | Evidence path | Unverified items).
4. If no test reads the edited docs (check `res://docs/` in tests/architecture only for ARCHITECTURE.md),
   run `tools/dev/import` and `tools/dev/run_tests` once more, add the result to COMMANDS.md section 6,
   update this file, return the structured output (complete if every check passes).
