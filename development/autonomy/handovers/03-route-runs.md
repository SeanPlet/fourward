# Handover: 03-route-runs (session 3 ended at the 75 % wrap-up)

## STATE (verified this session; evidence COMMANDS.md sections 1-4, route_comparison.jsonl)
- DONE AND RUN: `tests/track_generation/route_run_pilot.gd` (quiet spans narrowed: no BOOST within
  `_quiet_length()` before the technical fork and each jump-rail entry), `route_run_kit.gd` (+`grants`,
  `spends`), `record_route_runs.gd`, `route_race_kit.gd` (four-racer race), `route_comparison.gd`,
  `test_route_runs.gd` (4 default tests + 2 LONG_TESTS, PINS of all 4 scripts x 2 rates).
- Committed scripts written: resources/maps/phase03_scripts/{route_safe, route_safe_cap, route_technical,
  route_recovery}.tres (record tool exit 0, verdict pass).
- Comparison tool exit 0, verdict pass, 35 lines -> evidence route_comparison.jsonl (already written).
- `tools/dev/import` exit 0. Whole `tools/dev/run_tests`: run_msec=59624, failed=1 = 100-column rule on
  test_route_runs.gd lines 6/8 -> FIXED (header rewrapped) but the whole run NOT re-run since.
- Suite cost ~1 s (8 races side by side; probe shows engine contention, no cheaper batching). Margin is
  thin: 59.6 s of 60 s. hygiene `test_every_script_loads_without_an_error` took 5202 ms in a cold
  filtered run (limit 5000; it passed in the whole run) -> watch it.
- `development/autonomy/evidence/03-route-runs/time_probe.gd` is a probe (keep as evidence).

## NEXT ACTION (session 4)
1. `tools/dev/run_tests -- --filter=hygiene` then whole `tools/dev/run_tests`; record run_msec in COMMANDS.md
   section 4. If over 60 s: look for cost in my suite only (no other suite changes).
2. Docs (not written yet):
   - docs/BALANCE_NOTES.md: section "Are routes meaningful? (Phase 03, no cards)": table of COMMANDS.md
     section 3 + FLOW by source + 03 illustrative (main 30 s, technical 24 s, high-risk 21 s / 30+ crash).
     Findings + proposals: (1) shortcut dominant: minor crash costs ~0.12 s, crash run still 0.88 s ahead
     over F01 (03 "collision penalty can erase gain" not met) -> propose standing major blockers on the
     shortcut or a larger minor-hit cost (Phase 06 tuning, not this gate); (2) elevated branch 0.19 s faster
     even run plainly (2.31 m shorter by the swings) -> dominant by geometry; skilled main route through
     U06-R04 not measured -> propose lengthening the branch by >= 2.31 m or a row on it; (3) shortcut has
     no FLOW opportunity (KI-073); (4) powerstep pays 0 FLOW (shared group, mini-turbo variant).
   - docs/KNOWN_ISSUES.md: new KI (next free number: read the end of the file) OPEN: CleanFinishChecker
     counts fork ticks as stalled; owner scripts/race; workaround in route_run_kit.gd.
   - docs/TRACK_SEGMENT_GUIDE.md section 13 bullet "No recorded script runs the course..." -> now done.
   - docs/TECHNICAL_PLAN.md: optional TD-062 (route runs: pilot, scripts, comparison tool) - next free TD-062.
   - docs/DEVELOPMENT_STATUS.md: one row in "Phase 03 task log" (line ~527 table; columns Task id | Date |
     What now exists | Exact verification commands | Result | Evidence path | Unverified items), with
     run_msec before 57830 / after.
3. Return structured output (complete if all checks pass).
