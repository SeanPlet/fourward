# Handover: 02-skilled-vs-safe (end of session 1, status partial)

## Goal
G2 of docs/plans/PHASE_02.md 4.2: safe + skilled recorded scripts written by a logged pilot tool,
comparison tool tests/flow/skill_comparison.gd (JSONL, exit 0/1/2), default-run test with pinned
finish ticks, 06 experiments 1-3 as logged tool commands, docs/BALANCE_NOTES.md, TD entry for the
cashout variant, docs (FLOW_SYSTEM, TESTING_GUIDE 9.7 rows, DEVELOPMENT_STATUS task-log row,
KNOWN_ISSUES KI-007 unverified feel). Plan section 4.2 must stay unchanged.

## Done (session 1; evidence/02-skilled-vs-safe/COMMANDS.md sections 1-2)
- Baseline: import exit 0; run_tests exit 0, 107 suites / 817 tests, **run_msec 59145 (before)**.
- Recorded scripts can hold E: scripts/race/race_input_script.gd (`hold_from_seconds`,
  `hold_until_seconds`, `hold_bits`, `hold_count()`, `_hold_problems`), input_script_player.gd
  (`_held`, `held_at()`, `frame_at` writes held; first tick of a hold also pressed; hold inside one
  tick = tap). docs/ARCHITECTURE.md blocks updated. tests/race/test_recorded_scripts.gd: 6 hold faults
  + new test `test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end`.
  After: import exit 0; run_tests exit 0, 107 / 818, run_msec 59214.
- Still owed for it: bite run (MUTATION, e.g. inclusive hold end) recorded in COMMANDS.md.

## Time budget risk (must solve)
Default run is at ~59.2 s of 60 s. The new default-run test plays 2 scripts x 2 rates (~0.25 s per
whole-course race, ~1 s). Find a saving that keeps every proof (TESTING_GUIDE rule 5: move a proof
behind `--long` only if it stays proven elsewhere), or make the new test reuse one race per script
and rate (verdict + safe-window check from the same race; repeat-hash check behind LONG_TESTS, as
test_recorded_scripts does). Record run_msec after; must stay < 60 s.

## Facts found (no need to re-read)
- Course: finish 720 m, countdown 3 s, rows every 20 m (40..700 + 420/424), proxy id = (row index+1)
  *10 + lane. Clean run without multipliers = 3794 / 0.537312303970785 (60), 7589 /
  0.0652886996249287 (120) -> safe baseline (same for every clean path).
- 41 opportunities (22 slides, 19 dodges); approach 12 m before reach, clearance at reach end. Only
  Powerstep chain of 2 within 1.8 s: 111 (240 m, lane 1->2) then 123 (260 m, lane 3->2). Train 202
  lane 2 moves 424->400 and back (start 0.5 s, 2 s each way). Launch: ramp lane 0 642-648 m,
  landing 648-672 all lanes (safe run must avoid it: landing penalty x0.85).
- Formulas to reuse: PerfectKit.last_safe/press_of/opportunity_of/proxy_of (press mid-window as
  tests/flow/skill_pilot.gd does), LaunchKit.windows/contact_tick, Kit.setup_for/play/run_race,
  GuardRecoveryKit.play_script pattern for facts, CleanFinishChecker.verdict for clean.
- Economy: boost x1.2 1.5 s, cooldown 0.5 s; Overdrive at 100 resets combo (avoid pressing BOOST at
  100 unless intended); mini-turbo does not stack with boost (strongest wins) -> release E in the
  boost cooldown; commitment x0.97 0.3 s after each skid; speed ease rate 4/s.
- Robustness for the 60 Hz replay of a 120 Hz recording: presses mid-window; BOOST >= 0.05 s after
  it becomes legal (FLOW >= 40, no boost, cooldown over); E release >= 0.05 s after qualification.
- Experiments with other tunables cannot replay the default script open-loop: the tool re-runs the
  pilot (closed loop, recording rate 120) with that FlowConfig, then plays the result at 60/120 x2.

## Plan (files to create, all in scope)
1. tests/flow/skill_run_pilot.gd: deterministic safe and skilled rules, no RNG; documented.
   Safe: home lane 2, early lane change around blockers (before the 0.2 s window by a margin),
   early slide, jump barricades/gap; never E or Shift; avoid lane 0 at 630-675 m.
   Skilled: per row pick the opportunity reachable with fewest lane changes (tie: toward lane 2),
   mid-window press, E held on dodges (chain 111+123), release in boost cooldown, BOOST rule, trick
   + perfect landing at the launch (be in lane 0 before 642 m).
2. tests/flow/skill_comparison_kit.gd: record(config, kind) -> RaceInputScript with holds; play with
   metrics (finish tick+fraction, race s, hashes, hits, FLOW granted/spent, boosts, Overdrives,
   mini-turbos, share of ticks with multiplier > 1, longest interval, max effective speed); verdict.
3. tests/flow/record_skill_runs.gd (SceneTree): writes resources/maps/greybox_scripts/skill_safe.tres
   and skill_skilled.tres (seed 20261216, slot 0, 12 m/s); then add both names to `all_scripts()` of
   tests/race/test_recorded_scripts.gd and rename its folder test to seventeen (+ race_kit consts).
4. tests/flow/skill_comparison.gd: `-- --out=<file>` + `--combo-cap= --grace= --boost-threshold=
   --group-cap= --variant=` (+ experiment 2 scenarios); exit 0 only if 4.2 holds, 1 otherwise,
   2 for wrong arguments.
5. tests/flow/test_skilled_vs_safe.gd (default run) + docs + experiments + BALANCE_NOTES + TD entry.

## Next action
Write tests/flow/skill_run_pilot.gd (safe rules first), the recording tool, record, check both
scripts clean at 60/120 with Kit.play, then the comparison kit and tool.
