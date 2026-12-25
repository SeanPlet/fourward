# Handover: 02-skill-gate-suites (end of session 4, status partial)

## Session 4 end state (read first)
- DONE and PASSING (filtered runs): E1 weave, E2 spam, E5 boost (`test_skill_guard_boost.gd`),
  E3 repeat (`guard_repeat_kit.gd` + `test_skill_guard_repeat.gd`, 1305 ms), E4 sample
  (`guard_fuzz_kit.gd` + `test_skill_guard_fuzz.gd`, 488 ms). Hygiene exit 0. COMMANDS.md 9-12.
- Kit speed-up (race_kit `master_of`, flow_kit, movement_fixture): full run 56260 ms before E3/E4.
- FIRST ACTION NEXT SESSION: `tools/dev/import`, then full `tools/dev/run_tests`; record
  run_msec as COMMANDS.md 13 (expected ~58.1 s). If > 58.5 s, move to LONG_TESTS (comment naming
  the guard suite): test_powerstep_chain `test_the_same_hazard_after_a_respawn_or_a_recovery_...`
  + `test_a_restore_and_a_replay_qualify_and_pay_nothing_twice` (E3), test_perfect_rules
  `test_a_restore_and_a_replay_pay_nothing_twice` (E3), test_flow_boost
  `test_boost_at_39_flow_changes_nothing` (E5), test_trick_landing
  `test_jump_and_jump_context_spam_on_flat_track_for_10_s_pays_nothing`,
  `test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing`,
  `test_jump_never_tricks_or_lands` (E2). Keep trick_landing's restore test (broken launches).
- THEN: G3 suite `tests/flow/test_recovery_with_flow.gd` (fixture: real fall at gap 700 with
  FLOW/combo/chain/boost (and Overdrive variant) active -> deductions; respawn at 590 re-opens no
  paid launch; checkpoints_passed unchanged; finish validated; both rates), skill_pilot +
  record_skill_recovery -> resources/maps/greybox_scripts/recovery_skill.tres + test_recorded_
  scripts changes (handover "Facts"), tool `tests/flow/skill_guards.gd` (uses Guard, BoostKit,
  RepeatKit.run_course, FuzzKit.run_clear_sequence x2000/rate aggregated per course/rate/speed,
  FuzzKit.run_course whole course from_s 0, ~90 s limit, both variants) -> evidence
  skill_guards.jsonl + injected failure exit 1; docs (TESTING_GUIDE incl. setup_cost_probe,
  FLOW_SYSTEM 17, DEVELOPMENT_STATUS row); final import + run_tests + --long.

## Session 4 progress
- DONE E5: `tests/flow/test_skill_guard_boost.gd` PASS (860 ms filtered). Kit fixes: end hash with
  E up (`modifier_held` normalised), after-weave pair >= 16*lane_change+1 ticks. COMMANDS.md 9.
- TIME: default run was 60036 ms with E5 (over!). Found set-up cost: `load()` re-parses data
  files (2.7 ms per make_setup). FIX: `Kit.master_of(path)` in race_kit (course, movement,
  simulation), FlowKit.config, movement_fixture `_master_of`: copies from a kept copy. Full run
  56260 ms, 814 pass (COMMANDS.md 10). Probe tool tests/race/setup_cost_probe.gd (keep; mention
  in TESTING_GUIDE). Consolidation moves to LONG are now optional (only if needed).
- DONE E3: test_skill_guard_repeat.gd PASS (1305 ms filtered; COMMANDS.md 11). E1/E2/E5 pass
  with the new gap. Default run estimate now ~57.6 s: E4/G3/recovery_skill must be lean; the
  planned LONG moves (trick_landing spam/launch-spam/jump-never/restore? NO: restore test also
  checks broken launches -> keep; powerstep_chain respawn+restore, perfect_rules restore,
  flow_boost at 39, powerstep_rules empty weave) are justified now by E1/E3/E5.
- NEXT ACTION: E4 kit (guard_fuzz_kit.gd) + test_skill_guard_fuzz.gd (small sample), then G3.
- (was) WRITTEN, NEVER RUN: `tests/flow/guard_repeat_kit.gd` (E3; `run_course(course, rate, speed,
  seed) -> [REPLAY run, REPEAT run]`; Pass class; _pass/_play/_replay/_crash/approach_of).
  CHANGED `tests/flow/fixtures/guard_course.gd`: row 700 "..G.." (GAP_ID 42), anchor 590 lane 2,
  consts BLOCKER_ID 12, SIGN_ID 22, SCHEDULED_ID 32. Must re-run E1/E2/E5 suites after this.
- NEXT ACTION: write tests/flow/test_skill_guard_repeat.gd (for rate/course/speed: runs =
  RepeatKit.run_course(...); check_eq(run.verdict, Guard.PASS, str(run.line())) for both;
  timeout 60000), run `tools/dev/run_tests -- --filter=test_skill_guard`, fix, record in
  COMMANDS.md section 11, measure time. Then E4, G3, tool (steps 3-6 of "Remaining work").
- E3 design (as built): per (course, rate, speed) use Guard.clear_race_of race; E held in
  EVERY tick (own stepping, not LaunchKit.step_to_take_off which sends no input); first pass =
  dodge B (fixture 12 / greybox 82) pressed at `last` (perfect + Powerstep qualified, shared),
  slide O (22 / 42) at `last`, launch (10 m before ramp; JUMP_CONTEXT at trick_first and at
  landing_last from LaunchKit.windows). Then crashes: minor (fixture: hit O 22 or B; greybox: L
  proxy 12 at 40), major (T 32 / 202), fall (fixture: NEW gap 700 + anchor 590 -> respawn
  re-approaches the launch naturally; greybox gap 142 at 300 -> anchor 290, press a lane change
  once recovery ends). Wait until recovery_ticks_left==0 and protection_ticks_left==0, then
  re-approach B, O, launch by PerfectKit.place (keeps FLOW/ledger/skills) -> expect `duplicate`
  records, no FLOW_GRANTED/POWERSTEP_QUALIFIED/PERFECT_ACTION/combo step, meter+ledger unchanged.
  Restore part: snapshots at segment start, after press, after clearance (and inside launch
  after trick, after landing); replay to segment end: equal hashes per tick, equal meter/ledger,
  one granted record per source. Validator refuses rewards while protected (REASON_PROTECTED):
  so re-approach only after protection.

## Session 3 result
- NEW `tests/flow/guard_boost_kit.gd` (E5): scenarios e5_boost_at_0, e5_boost_at_39,
  e5_empty_chain, e5_empty_chain_after_weave, e5_second_cashout (releases at offsets 0, D-2, D-1,
  D+K-2 after a REAL first cashout on opp 12 fixture / 82 greybox -> mini_turbo_active x2,
  lockout x2), e5_second_cashout_flow_only (offsets 0, K-1 -> lockout x2). `run_scenario(scenario,
  course, rate, speed, seconds, seed) -> Guard.Run` plays a pair (test vs control) via
  `play_side` and judges with `judge_pair` (equal speed per tick, equal meter-changing events,
  no grant/boost/cashout, expected refusal reasons in order, hash equal unless second cashout).
  Inner class is `PairSide` (NOT `Side`: global engine enum -> parse error). Loads cleanly
  (hygiene exit 0) but NEVER RUN: first run may expose logic bugs (e.g. `first_cashout`
  placement, `stretch_of`, release counting in `releases_of`).
- CHANGED `tests/flow/guard_kit.gd`: `const FlowKit`, `Run.facts` (in `line()`),
  `clear_race_of(course, rate, speed, flow_only := false)` (cache key has the flag).
- COMMANDS.md sections 7 (session 3 baseline run_msec=59318) and 8 (E5 kit load) written.
- NEXT ACTION: write tests/flow/test_skill_guard_boost.gd: for rate in Guard.RATES, course in
  Guard.COURSES, speed in Guard.SPEEDS, scenario in BoostKit.SCENARIOS: run =
  BoostKit.run_scenario(scenario, course, rate, speed, 1.0, SEED + rate); check_eq(run.verdict,
  Guard.PASS, str(run.line())); also check run.presses >= 1. Timeout 30000. Then
  `tools/dev/run_tests -- --filter=test_skill_guard_boost`, fix, record in COMMANDS.md, measure
  suite time (target <= 400 ms; else shorten seconds or drop FLOW_ONLY races from default run).

## Goal
G1 (E1..E5 of docs/plans/PHASE_02.md 4.1) and G3 (4.3) suites in tests/flow, the guard tool
tests/flow/skill_guards.gd (JSONL per scenario + summary; exit 0/1/2), a new recovery script with
skill actions under resources/maps/greybox_scripts, docs (TESTING_GUIDE, FLOW_SYSTEM section 17,
task log row in DEVELOPMENT_STATUS), evidence COMMANDS.md + skill_guards.jsonl.

## Files of this task (all new unless marked)
- `tests/flow/fixtures/guard_course.gd`: open course, rows 400/460/520 "..B..","..O..","..T.."
  (opp ids 12 blocker=minor, 22 overhead slide, 32 scheduled=major) + launch (ramp 901 lane 2
  600..606, landing 902 to 660, group 900); `OPEN_UNTIL_M` 300; finish 760; no anchor, no gap.
- `tests/flow/guard_kit.gd`: RATES, SPEEDS, COURSES, CLEAR_SECONDS 10, SPAM_ACTIONS, SPAM_RECORDS,
  LAUNCH_PATTERNS (4), FLIGHT_SECONDS 1.5, LAUNCH_CAP 25; `class Run` (+line()), `class
  PlacedRace` + caches `course_of`, `clear_race_of`, `launch_race_of`; `clear_stretches`,
  `clear_inputs`, `spam_scenarios`, `weave_press`, `clear_race`, `run_clear`, `count_events`,
  `read_flow`, `read_log`, `spam_log_problems`, `launch_spam`, `judge_zero`, `judge_launch`.
- `tests/flow/test_skill_guard_weave.gd` (E1, 3 tests, PASS ~540 ms).
- `tests/flow/test_skill_guard_spam.gd` (E2, 2 tests, PASS ~1000 ms; SPAM_SECONDS 2.0).
- CHANGED `tests/flow/test_perfect_rules.gd`: `LONG_TESTS` = weave/spam test (comment names E1/E2).
- Evidence COMMANDS.md sections 1-6 (+ step_cost_before.log).

## State of checks
- Session 3 start (no code change yet in session 3): `tools/dev/import` exit 0 (no SCRIPT ERROR /
  Parse Error); `tools/dev/run_tests` exit 0, run_msec=59318, suites=103 tests=813, held_back=8.
  NOT yet written into COMMANDS.md (add as section 7 "Session 3 baseline").

## Facts found (do not re-read)
- Greybox: rows (index->s) 0:40 "..L.." (proxy 12 low = minor, recovery_minor), 3:100 "..O.."
  (opp 42 slide lane 2), 7:180 "..B.." (opp 82 dodge lane 2, targets 1,3), 13:300 "..G.." (gap 142,
  anchor 290), 19:424 "..T.." (proxy/opp 202 scheduled = major, recovery_major; schedule start
  0.5 s, travel 2 s, delta_s -24, returns). Anchors 195/290/375/555 (lane 2); checkpoints
  190/370/550; finish 720. Launch 1001: ramp lane 0 642..648, landing 648..672, group 1000.
  Row 620 "BB.BB", 640 ".LLL.", 680 "O.B.O". Shapes: B blocks (minor), T blocks+major, L low, O
  overhead, G gap. Proxy id = (row+1)*10 + lane.
- `RaceCourse._anchor_problems`: no proxy between a gap and its serving anchor (reach_end >
  anchor.s - 1 and reach_start < reach_end(gap)); a ramp is no proxy. Plan for the real respawn
  of E3/G3: add to guard_course an anchor at 590 (lane 2) and a gap row at 700 "..G.." (anchor
  usable by stage 2: s <= finish 760) -> landing at ~630 in lane 2 runs into the gap, respawns at
  590 before the ramp 600 -> launch re-approached. Re-check E1/E2 after that change.
- Re-approach of a hazard: real hit/fall of a kind (place before proxy B/L=minor, T=major,
  G=fall), step until recovery and protection are over (`motion.is_protected()` false), then
  `PerfectKit.place(...)` (keeps ledger/skills/FLOW) before the opportunity and repeat the
  action: records reason `duplicate` (dodge + powerstep), no FLOW_GRANTED, no POWERSTEP_QUALIFIED
  (pattern: test_powerstep_chain `_again_held`/`_check_duplicate`).
- test_flow_crash.gd already proves G3 deductions (minor/major/fall, both rates, 81 FLOW, combo
  4, boost, chain 2 + mini-turbo tier 1; no repeated hit, no second deduction, respawn). G3 suite
  adds: Overdrive variant, respawn re-opens no paid opportunity (launch fixture with real fall),
  skips no checkpoint, recovery_skill script facts (real FLOW at the hit).
- `check_recovery_script` (test_recorded_scripts) checks largest step <= base speed per tick:
  a script with BOOST needs speed_cap per tick instead. Folder test compares the folder with
  `all_scripts()` and asserts RECOVERY_SCRIPTS.size()==3: keep Kit.RECOVERY_SCRIPTS (used by
  tests/racers, out of scope) and add `Kit.SKILL_RECOVERY_SCRIPT = "recovery_skill"`; rename the
  folder test ("fourteen" -> fifteen) and add the script to all_scripts(); PINNED/FINISHES rows
  for it; repeat of the 4 recovery scripts (equal hashes) = new LONG test + tool lines.
- Script authoring: tests/race/recording_pilot.gd (Pilot: home_lane, ignored ids, decide(motion))
  + record_scripts.gd pattern (record at 120, times in seconds). Plan: tests/flow/skill_pilot.gd
  wraps Pilot (ignored = perfect proxies + crash proxy), presses the perfect action in the middle
  of the 0.2 s window (formula of PerfectKit: lateral_clear_ticks, entry), BOOST once meter>=40
  shortly before the hit, JUMP_CONTEXT in the middle of trick window and of landing window
  (LaunchKit.contact_tick); writer tool tests/flow/record_skill_recovery.gd (NOT record_scripts).
  The script format holds presses only (held=0): no Powerstep in it.
- Cashout rules: release in a mini-turbo -> `mini_turbo_active`; in lockout (K ticks after the
  mini-turbo ends; FLOW_ONLY: after the cashout) -> `lockout`; a refused release with a chain
  consumes it (chain_expired tagged with the reason). E5 second cashout: first cashout real
  (approach dodge opp with E held at PowerstepKit.granted_lead, release 1 tick after qualified),
  second chain injected by restore (pattern `_check_lockout_edge`) during the mini-turbo and in
  the lockout, compared per tick (speed, meter) with a control that injects but does not release.
- E4 bound: 40 x distinct reward groups reached (hazard opp if max s >= approach_s; launch if max
  s >= ramp.start_s) + FLOW_ONLY: 60 x distinct dodge opportunities reached.
- APIs: InputFrame.create(tick, pressed, held); FlowKit.racer/records/types/set_flow;
  PowerstepKit.set_powerstep/play/granted_lead/lead_of; PerfectKit.place/approach/press_of/
  last_safe/lateral_clear_ticks/proxy_of/opportunity_of; LaunchKit.race_before_ramp/fly/
  contact_tick/windows/records_of. No race event for the end of protection (poll motion).
- Simulation speed-up rejected: step/integrator/hazard field already optimised.

## TIME BUDGET (critical: 59.3 s of 60 s used)
- New default-run suites (E5, E3, E4 sample, G3, recovery_skill finish) estimated +2 to 3 s.
- Savings planned (consolidation; each with a LONG_TESTS comment naming where the default run
  shows it, listed in COMMANDS.md and TESTING_GUIDE 5): test_trick_landing flat spam 10 s (E2 +
  E4 random bits), test_powerstep_rules empty weave (after adding "distance with E < without E"
  to E1), test_flow_boost boost at 39 (E5), test_powerstep_chain respawn/recovery + restore
  tests and test_perfect_rules restore test (E3), test_trick_landing launch spam + restore (E2,
  E3); E2 SPAM_SECONDS 2.0 -> 1.0 if needed; the recovery-script repeats LONG.

## Remaining work (in order)
1. E5 suite test_skill_guard_boost.gd (+ kit), measure.
2. E3 suite test_skill_guard_repeat.gd (+ kit; guard_course anchor 590 + gap 700).
3. E4 suite test_skill_guard_fuzz.gd (small sample) + bound.
4. skill_pilot.gd + record_skill_recovery.gd -> resources/maps/greybox_scripts/recovery_skill.tres;
   test_recorded_scripts changes; G3 suite test_recovery_with_flow.gd.
5. Tool tests/flow/skill_guards.gd -> evidence skill_guards.jsonl; injected failure (exit 1).
6. LONG moves, bite runs, docs (TESTING_GUIDE, FLOW_SYSTEM 17, DEVELOPMENT_STATUS row, TD/KI for
   any defect), final import, run_tests, --long; COMMANDS.md (add session 3 baseline first).

## Next action
guard_boost_kit.gd exists (see "Session 3 result"); write tests/flow/test_skill_guard_boost.gd
(E5), run `tools/dev/run_tests -- --filter=test_skill_guard_boost`, fix, then continue with step 2.
