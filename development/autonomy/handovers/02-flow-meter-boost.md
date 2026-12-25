# Handover: 02-flow-meter-boost (end of session 3)

## State
- Evidence: COMMANDS.md sections 1 (run_msec BEFORE **47489**), 2 (session 2 + race re-pin record), 3.1-3.7
  (session 3). **Append 3.8+ next.** Last full run (3.4, before the new suites): run_msec 51709, 712 tests,
  1 failed = test_interface_document (expected until the ARCH blocks are written).
- **Code done (imported):** scripts/flow (9 classes), resources/flow/flow_config.tres, race changes
  (racer_state `flow`, race_setup `flow` + `speed_scales`, race_events 15 types, race_simulation v2).
- **Tests done and passing:** tests/flow/* (33 tests, 3.5); speed LONG test (3.6); tests/architecture
  scan + R12 (`Scan.order_findings`, fixtures/flow_layer, project R12 test, flow scripts in
  KNOWN_SIMULATION_SCRIPTS) (3.7).
- **Written, NOT yet run:** tests/data/test_flow_defaults.gd. Its row skill_log_capacity cites PLAN TD-044 with
  the fragment "| `skill_log_capacity` | 512 |": write that table row into TD-044 or the citation test fails.

## Next actions (in order)
1. docs/TECHNICAL_PLAN.md: append TD-044..TD-047 after TD-043 (format of TD-042/043: italic "Appended by task
   `02-flow-meter-boost` on 2026-12-25" line, Context / Decision / Alternatives / Consequences / Status / Links).
   TD-044 has a table with the row `| \`skill_log_capacity\` | 512 |`. Content: see "Decisions" below.
2. docs/ARCHITECTURE.md: update blocks to match the scripts exactly (test compares declarations, @export
   lines included, multi-line statements joined): 4.4 RacerState (+ `var flow: FlowComponent =
   FlowComponent.new()`; bytes 221 -> 270 = +49 empty FLOW), line ~659 snapshot 282 -> 331 (1 racer) and
   969 -> 1165 (4 racers) [add a size check to test_flow_state to measure them], 4.6 RaceSetup (`flow`,
   `speed_scales` replace `speed_multipliers`), RaceSimulation (SNAPSHOT_VERSION 2, get_flow_config,
   get_skill_log, get_skill_log_dropped, submit_skill_event), 4.16 RaceEvents (8 consts, ORDER, FLOW_TYPES);
   new section 4.22 with blocks of FlowConfig, BoostState, RewardGroup, FlowComponent, SkillEvent,
   SkillLogEntry, SkillLog, FlowChange, FlowEconomy (copy public declarations from scripts/flow, each block
   "Implemented by task `02-flow-meter-boost`"); section 1.3 resources/flow; section 5 FLOW row. Then add the
   9 classes to IMPLEMENTED in tests/architecture/test_interface_document.gd.
3. docs/FLOW_SYSTEM.md (new): sections 1 tick order, 2 combo, 3 groups/caps, 4 ledger, 5 boost/Overdrive,
   6 speed sources, 7 crash/finish/restart, 8 bytes/snapshot v2, 9 events, 10 skill log, 11 test entry point;
   each rule with its 01 clause, tunable and test file. Section numbers are cited by the test headers.
4. TESTING_GUIDE 9.3 (race pins re-pinned, table of COMMANDS.md 2.3) and 9.6 if it lists suites;
   DEVELOPMENT_STATUS Phase 02 task log row; KNOWN_ISSUES: app race screen sets no RaceSetup.flow (defaults).
5. `tools/dev/import`; `tools/dev/run_tests -- --filter=tests/data/`, `--filter=tests/architecture/`; then the full
   `tools/dev/run_tests` (exit 0, run_msec after < 60 s; expected ~56 s) into COMMANDS.md; return complete.

## Decisions taken in code (write into TD entries)
- TD-044: FlowConfig plan value skill_log_capacity 512; ledger bound 4096 (FlowComponent.MAX_LEDGER_ENTRIES);
  order of a FLOW tick (grace, cooldown, press, movement x strongest multiplier, crash, grants in submission
  order, boost countdown, finish); a key accepted at a full meter is consumed; group credit counts what a full
  meter cut off.
- TD-045: multiplier changes the target speed; Phase 01 easing unchanged up/down (test_flow_speed per tick);
  cap on target and result; `RaceSetup.speed_scales` replaces `speed_multipliers` (no FLOW source; old users in
  tests/race renamed); BOOST refused during a recovery (`recovering`).
- TD-046: crash keeps floor(meter * (100 - 50) / 100) once per recovery, in the hit/fall tick (a fall's respawn
  is part of that recovery: no second deduction); combo 0, boost ends, cooldown starts; finish resets combo,
  grace, boost, cooldown, meter kept; restart/rematch = new RaceSimulation.setup (all FLOW 0).
- TD-047: FLOW in RacerState bytes, SNAPSHOT_VERSION 2, version 1 refused (ERR_INVALID_DATA, no conversion:
  snapshots never outlive a build); 8 event types appended in fixed order; skill log in no hash, restore
  discards its undone ticks.

## Notes
- Bash: `sed` denied; backticks inside a grep pattern are denied too (use the Grep tool). Long outputs are
  cut: use `--filter=<area>`.
- R2: S scripts may name only RefCounted/Resource/RandomNumberGenerator engine classes.
- Typed; tabs; <=100 columns (tab = 4); `@warning_ignore("integer_division")` before int division; no
  multi-line lambdas in dictionary literals.
