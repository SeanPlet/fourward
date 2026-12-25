# Handover: 02-powerstep-chain (end of session 5; NOT yet green; stopped on SUPERVISOR wrap-up)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM 15, ARCH 4.24, TD-049, task log row), tests at 60 and 120,
run_msec under 60 s.

## State (all on disk; COMMANDS.md section 5 has the outputs)
- Code of scripts/flow + scripts/race complete (sessions 3-4). Session 5: restore fix in
  `race_simulation.gd` (`_powerstep_belongs` once per racer, was inside the attempts loop).
- Full run on the session 4 code: run_msec **57613**, 3 failures, all fixed since (filtered runs green):
  ARCH blocks + NEW section 4.24 (PowerstepState block, tick order, change table) + section 5 row DONE;
  TD-049 in docs/TECHNICAL_PLAN.md DONE (rows cited by tests/data; decisions 1-10, alternatives).
- NEW `tests/flow/powerstep_kit.gd` (helper; passes the hygiene suite, COMMANDS 5.5; not yet used by a
  suite, so its code has not run): `chain_course()` (rows 60/76/92/108,
  ids 12,23,32,43, zigzag targets 3,2,3,2), `setup(course, rate, speed, flow_config)` -> dict (simulation,
  placed, params, config, flow, economy, s0; racer 14 m before blocker 12 at FIRST_TICK), `lead_of`,
  `run(approach, leads, release_after, release_delay, after_release, limit, hold, extra)` -> events,
  qualified ticks, release tick, presses; `play(sim, count, presses, held_until)`, `powerstep_records`,
  `reasons`, `powerstep`, `set_powerstep(sim, chain, last_tick, last_id, tier, turbo_ticks, held, meter)`.
  The fixture course of PerfectKit (blocker 12 at 60 m, clear after) suits single-transition tests.

## Design facts for the tests (from the code)
- Skid: start_skid sets skid_ticks_left = L + C (queued: 1 + L + C); commitment x0.97 applies in ticks
  T+L .. T+L+C-1; in a back-to-back weave it applies 1 tick per lane change (so weave+E is strictly but
  slightly slower than straight); E-held lane change is identical to a normal one until it completes.
- Qualification at the clearance tick after the lane change completed (dodge record first, then Powerstep:
  perfect -> dodge 15 + Powerstep `shared` 0; outside perfect but in challenge -> Powerstep `granted` 10).
- Gap: chain from tick Q expires in before_movement of Q+G+1 (`gap`); release at Q+G cashes out.
- Release R: turbo drives ticks R..R+D-1, `mini_turbo_ended` in R+D-1; lockout K; release refused in
  R+D..R+D+K-1 (`lockout`, consumes chain), free at R+D+K. FLOW_ONLY: passive grant 8/24/60 keyed code 4,
  lockout starts at the cashout.
- At 18 m/s steady (scale 1.5) a turbo cannot raise speed (cap 18): speed checks at 12 m/s only.

## Next action (in order)
1. Write `tests/flow/test_powerstep_chain.gd` (tiers 1/2/3 by releasing after 1/2/3 qualified events at
   12 m/s, Gold Step also at 18, 4th no raise; gap G vs G+1 by release timing after one real qualification on
   the PerfectKit fixture course and by `set_powerstep` last_tick = C-G / C-G-1 with C from a dry run; release
   consumes on its tick; lockout refusal via chain course 12 release then 23 within lockout; mini_turbo_active
   via set_powerstep chain+turbo; shared group 15/10 and challenge boundary (lead = challenge-1 vs challenge)
   using exact placement like PerfectKit.approach with entry challenge+2; respawn/recovery duplicate;
   restore+replay hashes) and `tests/flow/test_powerstep_rules.gd` (E1 empty weave E held 10 s at 12/18 m/s
   both rates on the far-opportunity course of test_perfect_rules (rows 460/520/580) reusing its `_weave_press`
   pattern; s_weave <= s_straight; releases give `empty_chain`; same ticks/lateral as a normal lane change and
   same hit/clear at last/last+1; E held without lane change and Shift alone start nothing; flow_only variant
   tests). Keep both cheap (run_msec 57.6 s before them).
2. Extend `tests/flow/test_flow_crash.gd` (`_restore_with_flow` boosting case: also chain 2 + turbo tier 1
   via PowerstepState fields, last_qualified_id = first greybox opportunity id, last tick harm_tick-1; expected
   events then [harm, combo_changed, boost_ended, flow_lost, chain_expired, mini_turbo_ended]) and
   `tests/flow/test_flow_speed.gd` (`_randomise` random turbo tier/ticks, count MINI_TURBO_ENDED > 0; eased
   test: turbo 3 + boost, turbo 1 + Overdrive ending first; fast path == rule for turbo tiers and skid).
3. Docs: docs/FLOW_SYSTEM.md section 15 (+ touch-ups in sections 0, 1, 6, 7 "Not yet here", 8, 9, 10, 12,
   13; default variant provisional until 02-skilled-vs-safe), DEVELOPMENT_STATUS task log row.
4. `tools/dev/import`, full `tools/dev/run_tests` (must stay under 60 s; if over, find savings that change no
   proof), write COMMANDS.md section 6+, step_cost if useful.
