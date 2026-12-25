# Handover: REV-02-powerstep-chain (independent review of 02-powerstep-chain), session 1

Reviewed snapshot: e63e3625a3b8268b24b35f9a038c503b8c1feea7 (working tree over HEAD f08ff9a). Read-only review;
writes only in development/autonomy/evidence/REV-02-powerstep-chain/ and this handover (supervisor request).

## Done (with real outputs)
- Read: 01, 06, 13, PHASE_02.md (sections 3, 4), the binding task prompt and ACs (tasks.json ~12885), builder
  handover, COMMANDS.md sections 1-8, TD-049, FLOW_SYSTEM.md section 15, the code diff (powerstep_state,
  flow_economy, skill_action_validator, race_simulation, racer_state, flow_component, flow_config, skill_state,
  events/log) and the test diffs/suites (test_powerstep_rules, test_powerstep_chain, test_flow_speed,
  test_flow_crash, test_flow_state, test_flow_defaults, re-pinned race suites).
- `tools/dev/import`: exit 0, both blocks [ DONE ], no SCRIPT ERROR / Parse Error.
- `tools/dev/run_tests`: exit 0, TESTS_SUMMARY suites=98 tests=780 failed=0, run_msec=58698, engine_warnings=0;
  only the three deliberate ERROR probe blocks.
- Probe `probe_release_timing.gd` (log `probe_release_timing.log` in the evidence folder), exit 0.

## Findings so far
- AC1-AC8 and AC10 look satisfied by code + passing suites (FLOW_SYSTEM marks the default provisional: lines 25,
  535, 830, 833).
- ISSUE 1 (rule deviation from 01 "Perfect actions" Powerstep row "Complete qualified transition while modifier
  held"): a lane change with E down only in its press tick (E up before the lane change completes) still
  qualifies: +10 FLOW, chain 1, charge 1 (probe case B, both rates). Fix: require E held through the
  completion (decide lane-change completion vs. clearance in TD-049), reject with a reason, test at 60/120.
- ISSUE 2 (AC9 evidence): COMMANDS.md 4.6 lists old/new values for only 6 race pins; the 28 recorded-script
  pins are given as "the values of HEAD" -> "the 28 values of PINNED" (no values), while the code comment in
  tests/race/test_recorded_scripts.gd says the old and new values are in COMMANDS.md. TESTING_GUIDE 9.3 step 4
  requires the evidence to record them (02-perfect-dodge-slide COMMANDS 3.6 did list all 28).

## Next action
Finish the last checks (ARCH sections 4.24 and 5 Phase 02 row, DEVELOPMENT_STATUS task-log row), then return the
structured verdict: NEEDS_FIX with ISSUE 1 and ISSUE 2 (task_id REV-02-powerstep-chain, reviewed_task_id
02-powerstep-chain, reviewed_sha e63e3625a3b8268b24b35f9a038c503b8c1feea7).
