# Handover: 02-flow-meter-boost (end of session 4; stopped by supervisor at 76 % context)

## State
- Evidence: COMMANDS.md sections 1 (run_msec BEFORE **47489**), 2 (session 2 + race re-pin record), 3.1-3.7
  (session 3), 4.1-4.4 (session 4: import exit 0; tests/data 47/47; tests/architecture 31/31 incl. the
  interface-document test; tests/flow 34/34 incl. the new size test). **Append 4.5+ next.**
- **Code done (imported):** scripts/flow (9 classes), resources/flow/flow_config.tres, race changes
  (racer_state `flow`, race_setup `flow` + `speed_scales`, race_events 15 types, race_simulation v2).
- **Tests done and passing:** tests/flow/* (34, incl. `test_an_empty_flow_state_and_a_snapshot_have_their_
  documented_sizes`: 49 / 270 / 163 / 331 / 1165 bytes), speed LONG test, tests/architecture (IMPLEMENTED has
  the 9 flow classes), tests/data/test_flow_defaults.gd.
- **Docs done:** TECHNICAL_PLAN: TD-033 note + TD-044..TD-047 (TD-044 "Consequences" cites **KI-064**, which
  does not exist yet: write it). ARCHITECTURE: header + Status paragraph, 1.1 rows (scripts/resources/tests +
  flow), 1.3 resources/movement + new resources/flow row, section 4 intro, 4.4 RacerState block + notes,
  4.6 RaceSetup + RaceSimulation blocks + paragraph + "How a race runs", 4.10 three rows, 4.16 RaceEvents
  block + 8 table rows + intro, new 4.22 (9 blocks + change table), section 5 FLOW row (built, gate pending).

## Next actions (in order)
1. ARCHITECTURE: section 5 intro paragraph "State on 2026-12-25 (tasks ...)" (~line 2860): add
   `02-flow-meter-boost` and one sentence "Phase 02 is running: its second task built the FLOW economy (row
   "FLOW and skills")". Nothing else is left there.
2. docs/FLOW_SYSTEM.md (new; MASTER 16 living document; cite 01 clauses verbatim where quoted). Sections
   (tests cite these numbers in their headers): 1 tick order (TD-044 item 2), 2 combo (tiers before the
   increment, cap x5 with x3/x2 fallbacks by data, grace = seconds_to_ticks(5.0): expiry in tick T+G, passive
   never changes combo; test_flow_combo.gd), 3 reward groups and caps (hazard highest base once; launch sum
   <= 25 base; group <= 40 after multiplier; meter clip at 100, full meter still steps combo; reasons paid/
   shared/capped/meter_full; test_flow_caps_ledger.gd), 4 ledger (key consumed when decided, also at full
   meter; duplicate; ledger_full 4096; refusal reasons), 5 boost/Overdrive (TD-045 item 5 timeline: press
   tick is the first boost tick, D ticks, end in after_movement of last tick, cooldown C ticks refuse; reasons;
   no extension; test_flow_boost.gd), 6 speed sources (strongest multiplier, cap 18 m/s, eased target,
   speed_scales; test_flow_speed.gd 200 seq/rate default, 1000 behind --long), 7 crash/finish/restart
   (TD-046; floor rounding 81->40; test_flow_crash.gd), 8 bytes/snapshot v2 (TD-047 sizes; v1 refused), 9
   events (8 types, tags, order; test_flow_state.gd), 10 skill log (record fields, capacity 512, dropped
   counter, no hash, restore discards), 11 test entry point submit_skill_event. Add a table "tunable | value
   | 01 clause | used in | test".
3. docs/TESTING_GUIDE.md 9.3: note that the race pins were re-pinned by this task (old/new in COMMANDS.md 2.3;
   reason TD-047) and MotionState pins unchanged; list tests/flow if 9.x lists suites.
4. docs/DEVELOPMENT_STATUS.md: row of this task in the "Phase 02 task log" table (task 1 created it).
5. docs/KNOWN_ISSUES.md: KI-064 in section C (the race screen `scripts/app/race_screen.gd` and
   `ScriptedRaceRuns.setup_for` set no `RaceSetup.flow`: the playable race uses `FlowConfig.new()` defaults,
   equal to the data file today (tests/data), but an edit of resources/flow/flow_config.tres does not reach
   the app; scripts/app outside scope; owner: task 02-flow-hud-feedback); KI-065 in section D
   (docs/GAME_DESIGN.md line 162 still names `RaceSetup.speed_multipliers`; superseded by TD-045; outside
   scope; owner 02-status-docs); one row in register H for this task (opened KI-064, KI-065).
6. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/architecture/`; full `tools/dev/run_tests`
   (exit 0, run_msec after < 60 s; expected ~53-56 s) -> COMMANDS.md 4.5+ with run_msec before 47489 and
   after; then return complete.

## Notes
- Bash: `sed` denied; backticks inside a grep pattern are denied (use Grep tool). Long outputs are cut: use
  `--filter=<area>`.
- Interface test compares block declarations with scripts after normalisation; do not edit the blocks.
- 01 section names: "Perfect actions", "FLOW economy", "Boost and Overdrive", "Implementation contracts".
  Quote for reward timing: "Rewards are granted only after successful clearance/landing, not at button press."
