# Handover: 02-powerstep-chain (end of session 3; core code written, NOT yet green)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM 15, ARCH 4.24 + changed blocks + section 5 row, TD-049, task
log row), tests at 60 and 120, run_msec under 60 s.

## Verified earlier (COMMANDS.md sections 1-2)
- run_msec before 58687; session 2 step-cost change in race_simulation.gd (`_pending`): run_msec 57561.

## Session 3: written (only `tools/dev/import` run: exit 0, clean; it does NOT compile every script)
- First test run (`tools/dev/run_tests -- --filter=test_flow_`) found a parse error (`_add` with 4 args in
  `_start_slide`), now FIXED. That run went to the background (task id bubx0hskz) and looked stuck in
  test_flow_crash; it is stopped after 30 min. Its output is not evidence. Re-run everything first.
- `scripts/flow/flow_config.gd`: enum `CashoutVariant {MINI_TURBO_AND_FLOW, FLOW_ONLY}`,
  `CASHOUT_VARIANT_COUNT`; pack group "Pack values (01 Powerstep; the Powerstep row of Perfect actions)":
  powerstep_flow 10, powerstep_chain_gap_seconds 1.8, powerstep_max_transitions 3,
  powerstep_tier_multipliers [1.08,1.15,1.25], powerstep_tier_seconds [0.8,1.2,1.8], powerstep_lockout_seconds
  1.5; plan group "Plan values (TD-044, TD-049), not pack values": skill_log_capacity, +
  powerstep_challenge_window_seconds 0.4, powerstep_commitment_factor 0.97, powerstep_commitment_seconds 0.3,
  powerstep_cashout_variant 0, powerstep_flow_only_cashout_flow [8,24,60]; `_powerstep_problems()`.
  `resources/flow/flow_config.tres` writes all. `tests/data/test_flow_defaults.gd` updated (32 rows, 26 pack).
  TD-049 MUST contain word for word: "| `powerstep_challenge_window_seconds` | 0.4 |",
  "| `powerstep_commitment_factor` | 0.97 |", "| `powerstep_commitment_seconds` | 0.3 |",
  "| `powerstep_cashout_variant` | 0 (`MINI_TURBO_AND_FLOW`) |", "| `powerstep_flow_only_cashout_flow` | 8, 24, 60 |".
- NEW `scripts/flow/powerstep_state.gd` (65 bytes): modifier_held, chain_count, charge, last_qualified_tick,
  last_qualified_id (NONE -1), turbo_tier, turbo_ticks_left, lockout_ticks_left, skid_ticks_left; MAX_CHAIN
  4096; has_chain/copy_from/write_to/read_from. In `FlowComponent.powerstep` after `boost`.
- `flow_change.gd`: kinds SKID_STARTED, POWERSTEP_QUALIFIED, POWERSTEP_CASHOUT, CHAIN_EXPIRED,
  MINI_TURBO_ENDED; `detail` + `create(..., change_detail = &"")`. `race_events.gd`: 5 types appended to
  ORDER and FLOW_TYPES, catalogue doc. `skill_log.gd`: OUTCOME_CASHOUT, OUTCOME_CHAIN_EXPIRED, REASON_
  MINI_TURBO/FLOW_ONLY/EMPTY_CHAIN/MINI_TURBO_ACTIVE/LOCKOUT/GAP. `skill_log_entry.gd`: tier,
  turbo_multiplier, turbo_ticks. `skill_opportunity.gd`: POWERSTEP_ACTION_CODE 3, CASHOUT_ACTION_CODE 4.
  `skill_state.gd`: `powerstep` byte per entry (ENTRY_BYTES 27), `add(..., with_powerstep = false)`,
  `is_powerstep()`.
- `flow_economy.gd`: `before_movement(flow, input: InputFrame, recovering)`; getters chain_gap_ticks,
  lockout_ticks, commitment_ticks, turbo_ticks(tier), turbo_multiplier(tier), static tier_tag(tier),
  TIER_TAGS, CAUSE_PRESSED/QUEUED; `speed_multiplier` = strongest(boost|overdrive, turbo) x
  `commitment_factor(flow)`; crash/finish -> `_end_powerstep`; after_movement counts skid and turbo;
  `start_skid(flow, lane_change_ticks_left, target_lane, queued)`; `add_qualified_transition(flow, id)`;
  `_release` (refusals with a chain consume it + CHAIN_EXPIRED; flow_only = passive grant key (race, slot,
  last_qualified_id, 4) + lockout at once; mini_turbo record carries multiplier and ticks).
- `skill_action_validator.gd`: OUTCOME_POWERSTEP, REASON_SHARED/NO_OPPORTUNITY/AIRBORNE/PROTECTED,
  `challenge_ticks()`, horizon max(window, challenge)+lct+slide+1, skid detection in `after_movement`,
  `_start_dodge(..., skid)`, `_resolve` (E-held entry waits after clearance until tick >= start+lct-1),
  `_resolve_powerstep`, `_qualify`, `_powerstep_key`, `_record_powerstep`, `_reject_powerstep`.
- `race_simulation.gd`: SNAPSHOT_VERSION 4, new before_movement call, `_powerstep_belongs` in restore,
  event detail tag.
- `tests/flow/test_flow_state.gd` updated (sizes 400/1441, empty FLOW 114, version 4, layouts 1-3 refused,
  Powerstep FIELDS/UNREACHABLE, `_without_chain` for restores on the open course).
- `tests/architecture/test_interface_document.gd`: "PowerstepState" added to IMPLEMENTED (fails until ARCH).

## Next action (in order)
1. `tools/dev/import`, then `tools/dev/run_tests` (full). Fix errors. Re-pin from the failing-check output:
   `tests/race/test_race_determinism.gd` PINNED (60 final 1953cd22b9107822 samples 555b4913676235a7; 120 final
   48055af67df86fc6 samples 5dff3716694844e6), `tests/race/test_recorded_scripts.gd` PINNED (14 x 2),
   `tests/app/test_scripted_race_runs.gd` HEADLESS_FINAL_HASH (60 0f51264bfd356718, 120 2e31baba63749bca);
   record old and new values and reason (TD-049 layout) in COMMANDS.md; finish ticks must not change.
2. ARCH: new section 4.24 with the PowerstepState block (mark "Implemented by task `02-powerstep-chain`") and
   update the blocks of FlowConfig, FlowComponent, FlowChange, FlowEconomy, SkillLog, SkillLogEntry,
   SkillOpportunity, SkillState, SkillActionValidator, RaceEvents, RaceSimulation (every public declaration
   must match; test_interface_document compares them); section 5 row.
3. New suites (both rates, cheap): `tests/flow/test_powerstep_rules.gd` / `test_powerstep_chain.gd`, fixture:
   `PerfectKit` open course with rows at 60, 76, 92, 108 m, cells "..B..", "...B.", "..B..", "...B." (ids 12,
   23, 32, 43), racer placed at s 40 lane 2 at 12/18 m/s; press lane change at `PerfectKit.last_safe(...) -
   lead` (lead 20 ticks at 60 / 40 at 120 = outside perfect, inside challenge; 4/8 = perfect) with E held;
   release E to cash out. Cover every acceptance bullet (E1 weave + distance vs straight; tiers 1-4; gap +1
   tick; hit; fall; lockout; one turbo; shared 15 vs 10; restore/replay; E-held lane change = same ticks and
   hits; Shift / E without lane change start nothing; seeded speed cap 18 and strongest-remaining; flow_only
   variant). Keep run_msec under 60 s (57.5 s before; move long sweeps behind `--long` if needed).
4. Docs: FLOW_SYSTEM section 15 (default variant provisional until 02-skilled-vs-safe), TD-049 (decisions in
   the design above, plan-value justifications: 0.40 s window fits 32 ticks to the last safe at 18 m/s; 0.97 x
   0.3 s commitment; flow_only amounts by boost-rate equivalence 40 FLOW = 0.3 speed-s -> 8/24/60), task log
   row in DEVELOPMENT_STATUS; COMMANDS.md section 3+ with every command and real output.
