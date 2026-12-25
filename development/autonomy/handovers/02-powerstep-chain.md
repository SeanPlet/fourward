# Handover: 02-powerstep-chain (end of session 1; returned `partial`; NO code changed yet)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM, ARCH 4/5, TD-049, task log row), tests at 60 and 120.

## State
- Reading done (plan 3/4.1/4.3/4.4, 01, 06, FLOW_SYSTEM, TD-028/044-048, ARCH 4.22/4.23/5, all of
  scripts/flow, race_simulation, racer_state, race_setup, race_events, race_course, movement_integrator,
  motion_state, movement_params/config, input_frame, race_input_sampler, flow_kit, perfect_kit, race_kit,
  test_perfect_rules, test_flow_defaults, default_table, opportunity_author). Do not re-read them all; open
  only what you edit.
- Evidence: `development/autonomy/evidence/02-powerstep-chain/COMMANDS.md` section 1 (import exit 0 clean;
  run_tests exit 0, 96 suites, 766 tests, 0 failed, **run_msec before = 58687**).
- No source, test or doc file changed.

## Test-time budget (must be solved first; KI-066)
Only ~1.3 s left under 60 s. Slowest: test_recorded_scripts 8141 (28 full races; second runs already behind
`--long`), test_no_tunnelling 5836, test_recovery 4346, test_race_determinism 3422, test_race_simulation 2508.
Plan: (1) make `RaceSimulation.step` cheaper (it allocates `pending` = 16 new arrays EVERY tick: keep one
member list of 16 arrays, clear only non-empty ones; check `RaceProgressTracker.rank` line 98 allocates an
Array per tick) and keep the new Powerstep path an early exit when nothing happens; measure suite msec before
and after. (2) New suites cheap: fixture courses (perfect_kit style, short races, restores), reuse the runs of
test_flow_crash (add chain+charge+mini-turbo to its restore) and the random sequences of test_flow_speed (add
mini-turbo states) instead of new full races; greybox "same hazards" check only at 8 starts per case.

## Design decided (write TD-049 with these)
1. Tunables in `FlowConfig` (new group "Pack values (01 Powerstep)"; plan group renamed "Plan values (TD-044,
   TD-049), not pack values"; `test_flow_defaults.gd` rows + pack count 20 -> 20+N; data file writes all).
2. `PowerstepState` in `FlowComponent` after `boost` (economy crash/finish/active_multipliers see it);
   SNAPSHOT_VERSION 4; re-pin race pins (TESTING_GUIDE 9.3), MotionState pins unchanged.
3. Skid = lane change that starts on the ground (GROUNDED/SLIDING) with POWERSTEP held in the tick of
   LANE_CHANGE_STARTED (queued shift: the tick it starts). Airborne/protected: no skid (logged reason).
4. Speed commitment = factor (~0.97) on the target for C ticks AFTER the skid's lane change completes (the
   lane change itself sweeps identically -> "avoids the same hazards"); renew, never stack; crash/finish clear.
   Multiplier = scale x strongest x commitment (a cost, never a bonus; cap still holds).
5. Challenge window = seconds_to_ticks(W) ticks up to and incl. the last safe initiation (W ~0.40 s >= 0.20;
   verify reachable inside APPROACH_M 12 m at 18 m/s, WINDOWS.md shows dodge last safe ~32 ticks after the
   approach tick at 18 m/s/60 tps); validator horizon uses max(perfect, challenge) windows.
6. Powerstep attempt = the first matched dodge action (SkillState gains per-entry E-held flag, +1 byte). At
   clearance: in challenge window -> qualified. Shared group: higher base first (dodge 15, then Powerstep 10
   -> 0 `shared`), one combo step, one charge. Key action code 3 (Powerstep), 4 (flow_only cashout,
   opportunity = last qualified id of the chain).
7. Chain count capped 3 (4th pays FLOW, renews gap, tier stays). Gap G = seconds_to_ticks(1.8) between
   qualification ticks; expiry at start of tick last+G+1 (reason `gap`); crash (minor/major/fall; the fall is
   the respawn) and finish discard; Phase 03 route reset will call the same discard.
8. Release = (was_held and (pressed or not held)) or (pressed and not held); `modifier_held` in state.
   Judged before the movement; ALWAYS consumes the charge; empty -> `empty_chain`; mini-turbo running ->
   `mini_turbo_active`; lockout -> `lockout` (charge lost: TD decision, 01 "consume charge immediately").
9. Mini-turbo x1.08/0.8 s, x1.15/1.2 s, x1.25/1.8 s in the strongest-multiplier list; crash ends it; lockout
   seconds_to_ticks(1.5) starts after any end (like the boost cooldown).
10. flow_only: cashout pays FLOW by tier as a PASSIVE grant (unmultiplied) + lockout from the cashout;
   amounts = plan values (boost-rate equivalence 40 FLOW ~ 0.2x1.5 s gives 8.5/24/60; round down, decide and
   justify in TD-049). Default mini_turbo_and_flow, provisional in FLOW_SYSTEM until 02-skilled-vs-safe A/B.
11. Events appended (RaceEvents.ORDER, FlowChange.Kind): skid started, transition qualified (tier), cashout
   (tier, mult, duration), chain expired (reason), mini-turbo ended.

## Next action
1. Optimise `RaceSimulation.step` allocations (item 1 of the budget), run `tools/dev/import` and
   `tools/dev/run_tests`, record the saving in COMMANDS.md section 2.
2. Implement design 1-11 (new `scripts/flow/powerstep_state.gd`, a small rules class, e.g.
   `scripts/flow/powerstep_rules.gd`, validator hooks), then suites, re-pin, docs, final runs.
