# Handover: 02-flow-meter-boost (end of session 2)

## State
- `run_msec` BEFORE: **47489** (COMMANDS.md section 1). Section 2 of COMMANDS.md holds the session-2 import,
  the filtered runs and the full **race re-pin record** (old/new/reason/both runs). Append section 3 next.
- **Code done (imported, exit 0):**
  - `scripts/flow/`: flow_config.gd, boost_state.gd, reward_group.gd, flow_component.gd, skill_event.gd,
    skill_log_entry.gd, skill_log.gd, flow_change.gd, flow_economy.gd. `resources/flow/flow_config.tres`.
  - race: racer_state.gd (`flow` appended), race_setup.gd (`flow: FlowConfig` null = defaults,
    `speed_scales` replaces `speed_multipliers`), race_events.gd (8 types + FLOW_TYPES), race_simulation.gd
    (SNAPSHOT_VERSION 2, per-racer FLOW order, `submit_skill_event`, `get_skill_log`,
    `get_skill_log_dropped`, `get_flow_config`, restore checks + log discard). Perf: changes() returns the
    internal list; queue early returns; speed_multiplier without allocation.
- **Tests done:** speed_scales users renamed (tests/race x3); test_race_events catalogue test extended to 15
  types (not yet run after the edit); race pins re-pinned in test_race_determinism.gd,
  test_recorded_scripts.gd, tests/app/test_scripted_race_runs.gd (finish ticks unchanged, 3794 at 60).
  `tests/flow/flow_kit.gd` + `tests/flow/test_flow_combo.gd`: `--filter=tests/flow/` -> 5/5 pass, 186 ms.
- **Known failing until docs are written:** tests/architecture/test_interface_document.gd (ARCH blocks of
  RacerState, RaceSetup, RaceSimulation, RaceEvents; new classes need blocks + IMPLEMENTED list).
- Last full run (before re-pin): run_msec 52756 — FLOW bytes in every hash cost ~5 s; keep new suites lean
  (budget < 60 s). Movement, benchmark, camera, capture, core, data, debug, harness, hygiene all passed.

## Next actions (in order)
1. Run `tools/dev/run_tests -- --filter=tests/race/` and `--filter=tests/app/` to confirm the re-pin is green.
2. More tests/flow suites (both rates, lean):
   - test_flow_caps_ledger.gd: hazard group shared (10 then 15 -> 10+5; 15 then 10 -> 15+0), one combo step;
     group cap 40 after multiplier (combo 12, base 15 -> 40); launch 10+15=25, third -> 0 capped, base <= 25;
     meter never > 100, full -> paid 0 `meter_full`, combo +1; duplicate -> refused `duplicate` logged;
     wrong_racer, invalid, ledger_full (fill ledger_keys to 4096).
   - test_flow_boost.gd (race level, FlowKit.open_race/set_flow/step_pressed): 39 nothing (`not_enough_flow`);
     40 and 99 -> -40, BOOST for seconds_to_ticks(1.5) ticks, combo kept, events start/end ticks; 100 ->
     Overdrive -100, seconds_to_ticks(1.8), combo 0; presses during boost/overdrive/cooldown refused with
     reason, no extension; accept at p+B+C.
   - test_flow_speed.gd: FlowEconomy.strongest_multiplier unit cases (remove strongest -> next); boost target
     min(12*scale*mult, 18); easing unchanged both ways (TD-045); 200 seeded sequences per rate (RandomStreams or
     seeded RandomNumberGenerator in tests) of grants + BOOST, speed <= 18 every tick (reuse one RaceState for
     copy_state_to; if > ~1.5 s put the long version in LONG_TESTS and keep 200 short ones).
   - test_flow_crash.gd: play Kit recovery scripts (recovery_minor proxy 12, recovery_major 202, recovery_fall
     142) with InputScriptPlayer.write_frame; at the tick before the hit set meter 81, combo 4, boost active
     (BoostState kind BOOST, ticks_left 50) via restore; after: combo 0, meter 40 (floor), boost NONE +
     cooldown, events flow_lost 41 / combo_changed 0 / boost_ended; no further deduction through respawn and
     recovery end; one hit only (protection); BOOST press in recovery -> `recovering`.
   - test_flow_state.gd: FlowComponent/BoostState/RewardGroup round trip, RacerState with all FLOW fields,
     snapshot v2 round trip, restore + replay 30 ticks equal hashes, no key paid twice (re-submit after
     restore -> duplicate), v1 snapshot -> ERR_INVALID_DATA, read_from refusals; event order + increasing ids;
     skill log bounded (capacity 4 -> dropped), part of no hash (hash equal with/without log records).
   - tests/data/test_flow_defaults.gd (like test_movement_defaults.gd; fragments from 01 lines 70/72/75:
     "One race-local meter, 0–100", "x1 for 0–2 prior events, x2 at 3–5, x3 at 6–8, x4 at 9–11, x5 at 12+",
     "cap at x5", "Combo grace initially 5 s", "Per-hazard total FLOW after multiplier capped at 40",
     "cap shared launch/landing group base gain at 25", "Normal boost: 40–99 FLOW, spend 40, +20% speed for
     1.5 s", "Full 100: activate Overdrive, spend all 100, +25% for 1.8 s", "post-boost cooldown 0.5 s",
     "removes 50% current FLOW", "Tokens grant +2 FLOW each"; skill_log_capacity cites TD-044 table row).
   - tests/architecture: flow scripts into KNOWN_SIMULATION_SCRIPTS; `order_findings` (R12) in
     architecture_scan.gd + fixture tree `fixtures/flow_layer/` + test; project-wide R12 test.
3. Docs: docs/FLOW_SYSTEM.md; ARCH blocks (4.4 RacerState, 4.6 RaceSetup/RaceSimulation, 4.16 RaceEvents, new
   section for the 9 flow classes, byte counts 221/282/969 updated, section 1.3 resources/flow, section 5
   FLOW row), test_interface_document IMPLEMENTED list; TD-044..047 in TECHNICAL_PLAN (check TD-043 last);
   TESTING_GUIDE 9.3 rows/9.6; DEVELOPMENT_STATUS Phase 02 task log row; KNOWN_ISSUES: app race screen sets
   no RaceSetup.flow (defaults apply, scripts/app out of scope).
4. Final `tools/dev/import` + `tools/dev/run_tests` (exit 0, run_msec after < 60 s) into COMMANDS.md.

## Notes
- Bash: `sed` denied; use Edit. Tool output truncates long runs: use `--filter=<area>`.
- R2: S scripts may name only RefCounted/Resource/RandomNumberGenerator engine classes.
- Typed everything; tabs; <=100 columns; `@warning_ignore("integer_division")` before int division.
