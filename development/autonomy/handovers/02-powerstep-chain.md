# Handover: 02-powerstep-chain (end of session 2; one code change, all checks green)

## Session 2 result (verified)
- `scripts/race/race_simulation.gd`: the 16 per-type event lists are the member `_pending`, built in `setup`
  and emptied at the end of each step (no state/byte/event change). Step cost one racer 29.90 -> 25.77 us
  (60 tps), 28.74 -> 25.54 (120); `tools/dev/import` exit 0 clean; `tools/dev/run_tests` exit 0, 96 suites,
  766 tests, 0 failed, **run_msec 57561** (was 58687). All in COMMANDS.md section 2 (2.1 to 2.4).
- Still 2.4 s headroom only: before adding Powerstep suites, cut `tests/movement/test_no_tunnelling.gd`
  (5723 ms) / `test_recovery.gd` (4297 ms) / `tests/race/test_recorded_scripts.gd` (7553 ms) work without
  weakening proofs (e.g. move repeated sweeps behind `--long`, as task 02-test-time-budget did), and consider
  a no-allocation `RaceProgressTracker.rank` (allocates an Array + PackedInt32Array per tick).

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM, ARCH 4/5, TD-049, task log row), tests at 60 and 120.

## State (verify with `git status`: only ledger files + this handover + evidence COMMANDS.md changed)
- Evidence `development/autonomy/evidence/02-powerstep-chain/COMMANDS.md` section 1: import exit 0 clean;
  run_tests exit 0, 96 suites, 766 tests, **run_msec before = 58687** (1.3 s headroom; KI-066).
- Session 2 measured the step cost (not yet in COMMANDS.md; add as section 2.1):
  `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --runs=3` exit 0: solo_scripted 60 tps
  29.90 us/step, four_scripted 96.40, four_no_input 87.42; at 120: 28.74 / 97.63 / 85.38; wrong_replays=0.
- Everything needed is read (do NOT re-read): 01, 06 exp 2, PHASE_02, FLOW_SYSTEM (sections 0-14), TD-028,
  TD-044..048, ARCH 4.22/4.23/5, all scripts/flow, race_simulation, racer_state, race_events, race_course,
  movement_integrator (_advance, _press_lane, _move_lateral, _stumble), hazard_field, race_progress_tracker,
  flow_kit, perfect_kit, race_kit, opportunity_author, step_cost, hygiene + interface-document suites.
- Facts: blocker 1 m long x 2 m wide; clearance = row_s + 0.5; lane change 10 ticks (60) / 19 (120); at 18 m/s
  dodge last safe = 32 ticks after the approach tick (60 tps), so a 0.40 s (24 tick) challenge window fits.
  `tests/architecture/test_interface_document.gd` compares EVERY public declaration with ARCH section 4 blocks
  and has an `IMPLEMENTED` list (add `PowerstepState` there + a block in a new ARCH 4.24). Hygiene: tabs,
  100 columns (tab = 4). No line-count limit.

## Design (final; write TD-049 with it)
1. FlowConfig pack group "Pack values (01 Powerstep)": `powerstep_flow` 10, `powerstep_chain_gap_seconds` 1.8,
   `powerstep_max_transitions` 3, `powerstep_tier_multipliers` [1.08,1.15,1.25], `powerstep_tier_seconds`
   [0.8,1.2,1.8], `powerstep_lockout_seconds` 1.5. Plan group "Plan values (TD-044, TD-049)":
   `powerstep_challenge_window_seconds` 0.40 (>= perfect window, checked in problems()),
   `powerstep_commitment_factor` 0.97, `powerstep_commitment_seconds` 0.30, `powerstep_cashout_variant`
   (0 mini_turbo_and_flow default, 1 flow_only), `powerstep_flow_only_cashout_flow` [8,24,60] (boost-rate
   equivalence: 40 FLOW buys 0.2 x 1.5 s = 0.3 speed-s; tiers 0.064/0.18/0.45 speed-s -> 8.53/24/60, floor).
2. `scripts/flow/powerstep_state.gd` in FlowComponent after `boost`: modifier_held, chain_count (uncapped),
   charge (0..max), last_qualified_tick (-1), last_qualified_id (-1), turbo_tier (0 none), turbo_ticks_left,
   lockout_ticks_left, skid_ticks_left, commitment_ticks_left. read_from refuses unreachable states.
   SNAPSHOT_VERSION 4; restore refuses charge > max / tier > count. Re-pin race pins; MotionState pins unchanged.
3. Skid = lane change starting on the ground (GROUNDED/SLIDING), E held in the tick of LANE_CHANGE_STARTED
   (queued: that tick), not in a harm tick; detected by the validator (move its `_opportunities.is_empty()`
   return after the skid part); `skid_started` event; airborne -> record `airborne`, unmatched -> `no_opportunity`.
4. Commitment: skid_ticks_left = lct (pressed) / lct+1 (queued); economy after_movement counts down; at 0
   commitment_ticks_left = C; the factor applies to movements K+1..K+C (never to the lane change itself);
   renew, never stack; crash/finish clear. speed_multiplier = strongest(boost|overdrive, mini-turbo) x factor.
5. Attempt: SkillState gains per-entry `powerstep` byte (E held at start). Challenge verdict derived at
   resolution: last_safe != -1 and last_safe - start < challenge ticks. Horizon = max(perfect, challenge) +
   lct + slide + 1. An E-held attempt resolves when cleared AND tick >= start + lct - 1 (completion).
   Qualified -> economy.qualify_powerstep: grants in the tick: dodge 15 first, then Powerstep 10 (key action
   code 3) -> `shared` 0; one combo step; chain +1, charge = min(charge+1, max); last tick/id set.
   Rejections logged (outcome `powerstep`): outside_window, hit, not_cleared, duplicate, no_opportunity,
   airborne, protected.
6. before_movement: lockout countdown; chain expiry at start of tick last+G+1 (`gap`); BOOST press; release =
   (W and (not H or P)) or (P and not H); modifier_held = H. Release: charge 0 -> `empty_chain`; turbo
   running -> `mini_turbo_active`; locked -> `lockout`; refusals with a chain CONSUME it; accepted -> mini-turbo
   tier (drives this tick) or flow_only passive grant (key opp = last_qualified_id, action code 4) + lockout L.
   Mini-turbo ends in after_movement of R+D-1 (`mini_turbo_ended` expired) -> lockout L. Crash: discard chain
   (`chain_expired` minor/major/fall), end turbo (lockout starts), clear skid/commitment. Finish: discard,
   end turbo (`finished`), lockout 0. E only matters with a lane change; Shift never touches Powerstep.
7. Events appended (RaceEvents.ORDER/FLOW_TYPES, FlowChange.Kind): skid_started, powerstep_qualified (mag =
   charge/tier), powerstep_cashout (mag tier; tags), chain_expired (reason), mini_turbo_ended.

## Facts for item 1 (read in session 2; no need to re-read)
- `tests/data/test_flow_defaults.gd`: `ROWS` dicts {property, value, file (PACK_01 or PLAN), clause,
  fragment (must stand word for word in the file), group}; group matched by `contains`: "Pack values" for
  pack rows, "not pack values" for plan rows (so the plan export group name must keep "not pack values").
  `test_the_table_is_well_formed` checks `ROWS.size() == 21` (raise by the new rows);
  `test_the_pack_values_are_the_twenty_of_01` checks 20 pack rows (rename + new count) and that plan rows cite
  PLAN; `test_values_that_cannot_run_a_race_are_reported` has a `cases` dict + `match` (add the new checks);
  `test_the_economy_converts_the_durations_once_for_each_rate` (add Powerstep tick getters).
  `DefaultTable.explicit_value_problems` requires the data file to WRITE every row's value.
- Plan rows cite TD-049 with fragments like "| `powerstep_challenge_window_seconds` | 0.4 |" (write the TD
  table so those fragments exist). Pack fragments to cite from 01: "Chain qualified transitions within 1.8 s of
  each other", "| Powerstep / blue sparks | 1 | +8% for 0.8 s |", "| Hyperstep / purple sparks | 2 | +15% for
  1.2 s |", "| Overdrive-tier Powerstep / gold sparks | 3 | +25% for 1.8 s |", "Initial charge gain: +10 FLOW
  per unique qualifying transition", "Limit cashout to once per 1.5 s after prior mini-turbo ends", "Max three
  qualified transitions, no further mini-turbo increase."

## Next action
1. Implement design item 1 first (FlowConfig tunables + `resources/flow/flow_config.tres` + rows of
   `tests/data/test_flow_defaults.gd` + the FlowConfig block of ARCH 4.22): no byte change, testable alone.
2. Then items 2-7 in one session (PowerstepState changes the bytes: SNAPSHOT_VERSION 4 and the race re-pin of
   TESTING_GUIDE 9.3 must land together, or the pins fail), then tests (perfect_kit fixture with blockers
   spaced < 21.6 m; both rates; cheap), docs (FLOW_SYSTEM new section 15, ARCH 4.24 + section 5 row, TD-049,
   DEVELOPMENT_STATUS task-log row), final import + run_tests (under 60 s), COMMANDS.md section 3+.
