# Handover: 02-skilled-vs-safe (session 2 checkpoint at 65 % context, status partial)

## Goal
G2 of docs/plans/PHASE_02.md 4.2: safe + skilled recorded scripts written by a logged pilot tool,
comparison tool tests/flow/skill_comparison.gd (JSONL, exit 0/1/2), default-run test with pinned
finish ticks, 06 experiments 1-3 as logged tool commands, docs/BALANCE_NOTES.md, TD entry for the
cashout variant, docs (FLOW_SYSTEM, TESTING_GUIDE 9.7 rows, DEVELOPMENT_STATUS task-log row,
KNOWN_ISSUES KI-007 unverified feel). Plan section 4.2 must stay unchanged.

## Done
- Session 1 (evidence COMMANDS.md sections 1-2): baseline run_msec **59145 (before)**; recorded
  scripts can hold E (race_input_script.gd hold_from/until/bits, input_script_player.gd held_at;
  ARCHITECTURE blocks; test in tests/race/test_recorded_scripts.gd). After: 107 suites / 818 tests,
  run_msec 59214. Still owed: bite run (MUTATION: e.g. inclusive hold end in the player) in COMMANDS.
- Session 2: `tools/dev/import` exit 0 at start (no file changed since session 1). Only reading and
  design so far; NO new file written yet. Not yet recorded in COMMANDS.md.

## Facts (verified by reading code; do not re-read)
- Course greybox_01: finish 720, countdown 3 s, checkpoints 190/370/550, start lane slot0 = 2,
  lane width 2.2, 5 lanes. Proxy id = (row index+1)*10 + lane. Rows (s: cells lanes 0..4):
  40 ..L.. | 60 .O.O. | 80 B...B | 100 ..O.. | 120 LL.LL | 140 .B.B. | 160 O.L.O | 180 ..B.. |
  200 L...L | 220 .OOO. | 240 BB... | 260 ...BB | 280 .L.L. | 300 ..G.. | 320 O...O | 340 .B.B. |
  360 L.O.L | 400 L...L | 420 .O.O. | 424 ..T.. | 460 B.B.B | 480 .L.L. | 500 OO.OO | 520 ..B.. |
  540 L...L | 560 .B.B. | 580 O.L.O | 600 ..O.. | 620 BB.BB | 640 .LLL. | 680 O.B.O | 700 .L.L.
- Shapes: L s+-0.2 h0-0.6 (jump); O s+-0.2 h1.0-3.0 (slide, sliding height 0.7); B s+-0.5
  (lane change only); G s+-2.5 lateral+-1.1 (jump, air 0.6 s); T = B with schedule start 0.5 s,
  2 s each way, delta -24 m, returns (reach 399.5-424.5, period 4 s). Racer 0.6 x 0.6.
- Opportunities: slides = every O (22); dodges (19): 30(0->1) 34(4->3) 61(1->0/2) 63(3->2/4)
  82(2->1/3) 111(1->2) 123(3->2) 161 163 202(2->1/3) 210(0->1) 212(2->1/3) 214(4->3) 242 261 263
  291(1->2) 293(3->2) 312(2->1/3). Approach = reach start - 12 m, clearance = reach end.
  Only chain of 2 within 1.8 s: 111 then 123 (hold E through lane change 2->3 between).
- Launch: ramp lane 0 642-648 (lip 0.8 m, 10 m/s up), landing 648-672 all lanes, group 1000,
  trick offset 0.05 s, trick window 0.30 s, landing window 0.15 s before contact
  (LaunchKit.windows / contact_tick). Lane 0: B 290 at 620, O 310 at 680 (slide opportunity).
- Movement: lane change 0.16 s (10/19 ticks), allowed in any mode except recovery (also air,
  sliding); slide only from GROUNDED (buffer); LEFT+RIGHT in one tick cancel; 1 queued shift.
  Speed ease: change = max(|gap|*ease_fraction, min_speed_step) toward 12*multiplier (cap 18).
  One boost (x1.2 1.5 s) gains ~3.6 m (~0.3 s); Overdrive (x1.25 1.8 s, spends 100) ~5.4 m.
- Economy: BOOST judged before movement: refused while boost/Overdrive/cooldown(0.5 s)/recovering;
  >=100 -> Overdrive (resets combo), >=40 -> boost. E release judged in before_movement (held
  false after modifier_held, or pressed again); release with chain -> mini-turbo (strongest
  multiplier, no stacking), lockout 1.5 s after it ends; FLOW_ONLY: 8/24/60 FLOW, lockout from
  cashout. Skid = lane change with E held: commitment x0.97 for 0.3 s after the change completes.
  E must be held from before the dodge press until its qualification (clearance + change done).
  Perfect dodge + Powerstep share the group (pays 15 once, one combo step, one charge).
- APIs: SkillActionValidator.last_safe_offset(id, racing_tick, s, speed, lane, target, horizon);
  PerfectKit.last_safe(proxy, params, config, action, s, step, racing_tick), opportunity_of,
  proxy_of, press_of; skill_pilot.gd shows the mid-window rule (press when last <= window/2);
  record_skill_recovery.gd shows the recording loop (copy_state_to, InputFrame.create(tick, bits,
  held)); guard_recovery_kit.play_script pattern for facts; skill_guards.gd for arg parsing/exit
  codes (0 pass, 1 fail, 2 usage) and JSONL; Kit.setup_for/play/run_race; CleanFinishChecker.
- test_recorded_scripts.gd: `all_scripts()` + test `test_the_folder_holds_fifteen_scripts...`
  must get the two new names (rename to seventeen); check_clean_scripts asserts Phase-01-only
  event types, so do NOT put the new scripts there. Safe finish expected = 3794/0.537312303970785
  (60), 7589/0.0652886996249287 (120) if the safe run never takes the ramp.

## Design decided (implement next)
- tests/flow/skill_run_pilot.gd (no RNG at all):
  SAFE: home lane 2; per proxy ahead in its lane: B/T -> lane change to nearest free lane (tie:
  toward lane 2, then lower) when contact ~0.67 s ahead (outside 0.2 s and 0.4 s windows); O ->
  slide at 0.40 s before its centre (last safe ~0.36 s ahead, outside window by >0.15 s); L, G ->
  jump at 0.30 s before centre; never E/Shift; never enter lane 0 from 630 to 675 m (ramp).
  SKILLED: route = DP over opportunity rows ordered by approach_s (one opportunity per row, fewest
  lane changes, ties: lower id), expected: slide21 dodge30 slide42 dodge61(->0) slide70 dodge82(->1)
  slide101 dodge111+123(E chain) slide150 dodge161(->2) slide172 dodge202(->1) slide191 dodge212
  (->1) [lane0] slide230 dodge242(->1) dodge261(->0) slide270 slide282 dodge291 [2->1->0] launch
  (trick mid window, landing mid window) slide310. Transit: one lane step toward next planned lane
  when that lane is free (1 m behind to 0.9 s ahead) and not changing lanes; fallback safe answer
  for unplanned hazards. Press planned action mid-window (last <= half window). E held from
  ~0.05 s before each dodge press, released 0.05 s after qualification (keep holding across
  111->123). BOOST >= 0.05 s after it becomes legal (FLOW >= threshold, no boost, cooldown over).
  Record at 120 Hz closed loop; play at 60/120.
- tests/flow/record_skill_runs.gd (SceneTree): writes skill_safe.tres, skill_skilled.tres (seed
  20261216, slot 0, 12 m/s) into resources/maps/greybox_scripts; plays each at 60/120 twice.
- tests/flow/skill_comparison_kit.gd + skill_comparison.gd (`-- --out=` plus `--combo-cap=
  --grace= --boost-threshold= --group-cap= --variant= --scenario=`), experiments re-run the
  pilot with that FlowConfig (closed loop) then play at 60/120 x2.
- tests/flow/test_skilled_vs_safe.gd: one race per script and rate (verdict + safe-window check
  from the same race), finish ticks pinned; repeat-hash check in LONG_TESTS. Must find >= 1.5 s of
  savings elsewhere first or run_msec goes over 60 s.

## Session 2 progress (ended at the supervisor's 78 % context stop; status partial)
- WRITTEN, compiles, NOT YET RUN: tests/flow/skill_run_pilot.gd. API:
  `Pilot.new(Kind.SAFE|SKILLED, course, params, sim_config, flow_config_or_null, PowerstepUse)`,
  `decide(race_tick, racing_tick, racer: RacerState) -> int` (pressed bits), then `held_bits()`
  (E or 0), `plan()` (route steps: type/id/lane/target/reach/clearance/e/chain), `route()`.
  Untested logic to watch: `_track_e` (release margin after chain_count rises; chain flag read from
  the current step), `_is_done`, `_transit` (waits until the target lane is free up to the step's
  reach), the launch presses (LaunchKit.contact_tick from the motion after take-off),
  `_answer_ahead` fallback for unplanned proxies, `_boost` (not during a mini-turbo).
- Evidence COMMANDS.md section 3: import exit 0; run_tests exit 0, 107 suites / 818 tests,
  run_msec 58662 (slowest: test_recorded_scripts 6.3 s, test_no_tunnelling 5.1 s,
  test_race_determinism 3.3 s, test_recovery 2.9 s, hygiene 2.6 s); after the pilot: import exit 0,
  `run_tests -- --filter=tests/hygiene` exit 0 (7 tests).
- Time budget: the default run is ~58.7-59.2 s; the new test (2 scripts x 2 rates, ~1 s) needs a
  saving first, or must be cheaper (e.g. only the 60 Hz races in the default run is NOT allowed:
  both rates stay).

## Next action
Write tests/flow/record_skill_runs.gd (SceneTree; recording loop: pressed |= E in the first tick of
a hold; holds [from, until)), run it, check both scripts clean at 60/120 and that the skilled plan
was paid; then comparison kit/tool, test, experiments, docs. Log every command in evidence
COMMANDS.md section 3 onward.
