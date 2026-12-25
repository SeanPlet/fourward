# Handover: 02-powerstep-chain (end of session 6; stopped on SUPERVISOR wrap-up; NOT yet complete)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM 15, ARCH 4.24, TD-049, task log row), tests at 60 and 120,
run_msec under 60 s.

## State (all on disk; COMMANDS.md sections 6.1-6.4 have the outputs)
- Code of scripts/flow + scripts/race complete. ARCH 4.24 + section 5 row and TD-049 written.
- Session 6 start: import exit 0; full run exit 0, 767 tests, 0 failed, **run_msec 57250** (COMMANDS 6.2).
- `tests/flow/powerstep_kit.gd`: `run` (one reused InputFrame; returns `first`, `speeds`, `snapshots`; param
  `snapshot_delay`), `set_powerstep` keeps lockout and skid, `granted_lead`, `eased`, `off_eased`.
- `tests/flow/perfect_kit.gd`: `approach(..., meter = 0, lead = -1)`.
- NEW `tests/flow/test_powerstep_chain.gd` (9 tests) and `tests/flow/test_powerstep_rules.gd` (3 tests):
  **both pass** (`--filter=test_powerstep_`: 12 tests, 0 failed; 693 ms + 454 ms). They cover acceptance
  bullets 2 (E1 weave, distance), 3 (tiers), 4 (gap, hit, release consumes, lockout + edge, mini_turbo_active),
  5 (shared group 15/10, challenge edges, duplicates after respawn/recovery, replay), 6 (input rules),
  8 (flow_only tiers 1/2/3, its lockout from the cashout: refused R+1..R+K, free R+K+1, replay).

## Next action (in order)
1. Extend `tests/flow/test_flow_crash.gd` `_restore_with_flow(boosting=true)`: also chain 2 (charge 2,
   last_qualified_tick harm_tick-1, last_qualified_id = race_setup.course.opportunity_set.opportunities[0].id)
   and turbo tier 1 (30 ticks), modifier_held false; expected types then [harm, combo_changed, boost_ended,
   flow_lost, chain_expired, mini_turbo_ended], all tagged [cause]; after: chain 0, charge 0, turbo 0, lockout
   = seconds_to_ticks(1.5), skid 0; in the recovery window press POWERSTEP (pressed bit, not held) at index 1 ->
   one `empty_chain` cashout record, no POWERSTEP_CASHOUT event.
2. Extend `tests/flow/test_flow_speed.gd`: fast path == `strongest_multiplier(active_multipliers) *
   commitment_factor` for kinds x tiers 0-3 x skid {0, 1, C, C+1}; `_randomise` adds turbo tier 0-3 with ticks
   1..turbo_ticks(tier), skid 0..L+C, lockout only without turbo; count MINI_TURBO_ENDED > 0; new eased test at
   scales 1.0 and 1.4, both rates: turbo 3 (ticks turbo_ticks(3)/2) + boost (boost_ticks) -> x1.25 then x1.2
   then x1; turbo 1 (turbo_ticks(1)) + Overdrive (20 ticks) -> x1.25 then x1.08 then x1; check end events.
3. Docs: docs/FLOW_SYSTEM.md section 15 (rules as built, tick timings above, both variants, default
   provisional until 02-skilled-vs-safe; touch-ups in sections 0, 1, 6, 7, 8, 9, 10, 12, 13; tests list);
   DEVELOPMENT_STATUS Phase 02 task log row; TD-049 item 1: reword "still gains about 0.7 m" as an estimate
   from the eased acceleration (not measured).
4. `tools/dev/import`, full `tools/dev/run_tests` (must stay < 60 s; the new suites add ~1.15 s on 57.25 s),
   COMMANDS.md section 7 with both outputs and run_msec after; then return complete.

## Design facts (from the code)
- L = 10 / 19, C = 18 / 36, G = 108 / 216, K = 90 / 180, D = 48/72/108 (60) and 96/144/216 (120).
- Skid pressed at T: commitment x0.97 in T+L .. T+L+C-1; the clearance tick may come one tick later with E held.
- Gap: chain from Q expires at Q+G+1. Release R: turbo R..R+D-1; lockout refused R+D..R+D+K-1.
