# Handover: 02-flow-meter-boost (session 1)

## State
- Session 1 read the plan and code only. **No file of the game, tests or docs is changed yet.**
- `run_msec` BEFORE is recorded: **47489** (86 suites, 707 tests, 0 failed), import exit 0; quoted in
  `development/autonomy/evidence/02-flow-meter-boost/COMMANDS.md` section 1. Append later runs as
  sections 2, 3, ... (re-pin old/new values, bite runs, final import + run_tests with run_msec after).

## Facts gathered (do not re-read)
- `scripts/race/race_simulation.gd`: `SNAPSHOT_VERSION = 1` (line 15); `_multipliers` from
  `race_setup.speed_multipliers` (lines 63-76); per racer: `step_on_course(motion, input, multiplier,
  racing_tick, _hazards, anchors, _report)` (line 143), harm bits `_HARM` = HIT_MINOR|HIT_MAJOR|FELL;
  events collected in `pending[]` per `RaceEvents.ORDER` index, ids given at end of tick; finished racer
  gets multiplier 0 and no input. `restore` checks version, ids, countdown, slots, stages, ranking.
- `scripts/race/racer_state.gd`: fields slot, motion, stage_index, stage_progress, stage_entry_tick,
  checkpoints_passed, finished, finish_tick, finish_fraction, did_not_finish; write_to/read_from/copy_from.
  ARCH 4.4 says 221 bytes per racer; snapshot 282 (1 racer) / 969 (4) — grep tests for 221/282/969.
- `scripts/race/race_events.gd`: 7 types + ORDER + tags; "append, never rename".
- `scripts/race/race_setup.gd`: `speed_multipliers` (+ problems() lines 54-58). Users:
  tests/race/test_race_progress.gd:274,354; tests/race/test_race_simulation.gd:304,454,627,648,664,875-879;
  tests/race/test_recorded_scripts.gd:473. Docs: ARCH 4.6/4.17, TECHNICAL_PLAN TD-033 item 3 (line 1360),
  docs/GAME_DESIGN.md:162 (not in scope; leave).
- `MovementIntegrator._move_forward`: target = min(base*mult, cap); ease 1-exp(-4*dt), min 3 m/s^2 step,
  both directions, never past target (TD-028 item 8). Multiplier <=0/NaN counts 0.
- `SkillActionId` (core): create(race, slot, opportunity, action), key() 62 bits, INVALID_KEY -1.
- `SimulationConfig.seconds_to_ticks` = max(1, round(s*rate)).
- `InputFrame.BOOST = 1<<6`, `POWERSTEP = 1<<5`.
- tests: harness `extends "res://tests/harness/suite.gd"`, check/check_eq/check_near/fail; `LONG_TESTS`
  constant for long tests; data suites use `tests/data/default_table.gd` (rows: property, value, file,
  clause, fragment, group; export groups "Pack values" / "not pack values"; data file writes every value).
  `tests/race/race_kit.gd`: RATES [60,120], make_setup, make_race, read_state, write_state(restore),
  step_idle, skip_countdown, events_of, play(recording, rate).
- tests/architecture: `LAYERS` already has "flow": "S" (test_layer_rules.gd); R1/R2 scan
  (`simulation_findings`) covers scripts/flow automatically once it exists; add flow scripts to
  `KNOWN_SIMULATION_SCRIPTS`. **R12 is not scanned anywhere yet**: add `order_findings` (S folder order
  core < movement < flow < race; a script may name classes declared in its own or earlier folders only)
  to `architecture_scan.gd` + fixture tree `tests/architecture/fixtures/r12_flow/` (flow script naming a
  race class -> finding; movement script naming a flow class -> finding; flow naming movement/core ->
  none) + R1/R2 flow fixture + R5 (networking script may name a flow class: no finding; naming P: finding)
  in `test_architecture_scan.gd`. Fixtures folder has `.gdignore`.
- `test_interface_document.gd` compares ARCH section 4 gdscript blocks with scripts (every public decl);
  new classes go into its `IMPLEMENTED` list with an "Implemented by task" block.
- TECHNICAL_PLAN: last entry TD-043 (line 2334). Append TD-044.. (decided format: Context, Decision,
  Alternatives, Consequences, Status, Links; italic "_Appended by task ..._" line).
- TESTING_GUIDE 9.3 re-pin procedure: fail run prints old/new, second run same, record old/new/reason.

## Design decided in session 1 (build this)
1. `scripts/flow/flow_config.gd` FlowConfig (Resource), data `resources/flow/flow_config.tres`.
   Group "Pack values (01 FLOW economy; Boost and Overdrive)": meter_max_flow 100 (int; meter 0..100),
   combo_tier_starts PackedInt32Array [0,3,6,9,12] (x1..x5), combo_multiplier_cap 5, combo_grace_seconds
   5.0, hazard_group_cap_flow 40, launch_group_base_cap_flow 25, boost_threshold_flow 40,
   boost_spend_flow 40, boost_multiplier 1.20, boost_seconds 1.5, overdrive_threshold_flow 100,
   overdrive_spend_flow 100, overdrive_multiplier 1.25, overdrive_seconds 1.8, boost_cooldown_seconds 0.5,
   crash_deduction_percent 50, token_flow 2. Group "Plan values (TD-044), not pack values":
   skill_log_capacity (e.g. 512), max_ledger_keys (read_from bound, e.g. 1024). problems().
   tests/data/test_flow_defaults.gd with cited fragments of 01 (check exact 01 text lines 70-77).
2. FLOW is an int. Crash: kept = floor(meter*(100-50)/100) (deduction rounds up); TD records it.
3. `scripts/flow/boost_state.gd` BoostState: enum Kind {NONE, BOOST, OVERDRIVE}; kind, ticks_left,
   cooldown_ticks_left; copy/write/read. Press in tick p: active ticks p..p+B-1, ended event in p+B-1,
   cooldown ticks p+B..p+B+C-1 reject, p+B+C accepts.
4. `scripts/flow/skill_event.gd` SkillEvent: key, group, group_kind (HAZARD: highest base pays; LAUNCH:
   bases summed, capped 25), base_flow, kind (SKILL qualifying / PASSIVE token).
5. `scripts/flow/flow_component.gd` FlowComponent: meter, combo_count, grace_ticks_left, ledger
   (PackedInt64Array keys + key groups), group table (group id, best/summed base, flow paid), boost.
   Grant: duplicate key -> 0, reason duplicate; tier m from prior combo; amount after group caps; clip to
   room (full -> combo only); new group -> combo+1, grace=G; passive never touches combo.
   Grace: decrement first each tick; expiry at g+G (a grant at g+G finds the combo expired).
6. Speed: `scripts/movement/speed_sources.gd` (strongest active multiplier; cap by integrator);
   RaceSetup.speed_multipliers -> `speed_scales` (per-slot scale, not a FLOW source; target =
   base*scale*strongest). Eased acceleration unchanged both ways (TD entry + test).
7. Step order per racer: BOOST press -> multiplier -> movement -> crash (harm bits once per recovery;
   fall respawn same tick, RECOVERY_ENDED deducts nothing; ends boost, starts cooldown, combo 0) ->
   queued SkillEvents (test entry `RaceSimulation.submit_skill_event(slot, event)`, applied in step) ->
   timers. Finish: boost ends, combo 0 (TD); restart = new setup.
8. Events appended to RaceEvents.ORDER after race_ended, in this order: flow_granted, combo_changed,
   combo_expired, boost_started, boost_ended, overdrive_started, overdrive_ended, flow_lost.
9. `scripts/flow/skill_log.gd` SkillLog bounded ring of plain records (tick, slot, key, outcome, reason,
   base, multiplier, paid, meter, combo); owned by RaceSimulation, in no hash, `get_skill_log()`.
10. RacerState appends `flow: FlowComponent` after did_not_finish; SNAPSHOT_VERSION 2; v1 snapshot ->
    ERR_INVALID_DATA (documented + test). Race pins re-pinned (old/new in COMMANDS.md); MotionState pins
    and the 14 script finish ticks/fractions (3794 at 60 tps) must stay.
11. Docs: docs/FLOW_SYSTEM.md (new), ARCH 1.3/4/5 (FLOW row), TD-044.. , TESTING_GUIDE 9.x rows,
    DEVELOPMENT_STATUS Phase 02 task log row.

## Next action
Write scripts/flow/* (flow_config, boost_state, skill_event, flow_component, skill_log) and
resources/flow/flow_config.tres, scripts/movement/speed_sources.gd, then wire RacerState/RaceSetup/
RaceSimulation/RaceEvents, then tests/flow + tests/data/test_flow_defaults.gd, then import + run_tests,
re-pin race pins (old/new into COMMANDS.md), then docs.
