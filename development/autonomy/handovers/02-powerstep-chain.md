# Handover: 02-powerstep-chain (end of session 7; stopped on SUPERVISOR wrap-up at 75 % context; NOT yet complete)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM 15, ARCH 4.24, TD-049, task log row), tests at 60 and 120,
run_msec under 60 s.

## State (all on disk; COMMANDS.md sections 1-7 hold every command and output)
- Code (scripts/flow, scripts/race) complete; ARCH 4.24 + section 5 row; TD-049 (item 1 reworded in session 7:
  0.1 m / 0.7 m marked as estimates; the 10 s weave distance comparison named).
- Tests complete: `test_powerstep_chain.gd` (9), `test_powerstep_rules.gd` (3), extended `test_flow_crash.gd`
  (chain + mini-turbo discarded at hit/fall, lockout, empty_chain tap) and `test_flow_speed.gd` (turbo/skid fast
  path, random starts with turbo, new two-source eased test). Line-length fixes done.
- docs/FLOW_SYSTEM.md DONE: header note, State, sections 0, 1, 3, 6, 7, 8, 9, 10, 12, 13 touch-ups and the NEW
  section 15 (15.1-15.8; default variant marked provisional until 02-skilled-vs-safe in State, 12, 15.6).
- **Final tree verified (COMMANDS 7.5, 7.6):** `tools/dev/import` exit 0, no SCRIPT ERROR / Parse Error;
  `tools/dev/run_tests` exit 0, 98 suites, 780 tests, failed=0, **run_msec 58388** (before the task 58687);
  `--long --filter=tests/flow/` exit 0 (63 tests, included=2); `--long --filter=tests/race/` exit 0 (72, included=3).

## Next action (docs only; no code or test change is pending)
1. docs/DEVELOPMENT_STATUS.md: append ONE row to the Phase 02 task log table (after the `02-perfect-dodge-slide`
   row, line ~332; same 7 columns: Task id | Date | What now exists | Exact verification commands | Result |
   Evidence path | Unverified items). Facts: run_msec before 58687 / after 58388; 98 suites, 780 tests, 0 failed;
   TESTS_LONG held_back=7; long runs of COMMANDS 7.6; re-pins of COMMANDS 4.6 (determinism 60 final
   1953cd22b9107822->13040578ed74065b etc.); MotionState pins unchanged; 14 scripts keep finish ticks/fractions;
   snapshot version 4 (racer 339 bytes, snapshot 400 / 1,441). Unverified: step cost after the task measured only
   in COMMANDS 4.4 (headless editor binary), no person has played the Powerstep, no HUD/audio yet, A/B pending
   (02-skilled-vs-safe), tests/movement not run with --long (no movement file changed), not reviewed.
2. docs/KNOWN_ISSUES.md: update the KI-066 row (line 215): after task 02-powerstep-chain run_msec 58388 (58983 in
   the first full run of session 7 with one hygiene failure), 1.6 s left; this task saved ~1.1 s (step event lists,
   COMMANDS 2) and ~0.85 s (checker, COMMANDS 4.5) and spent them on 2 new suites + extensions; still OPEN,
   remedy unchanged. Add a section H row for 02-powerstep-chain; update the "_Updated by_" note at line ~125.
3. Then return status complete (all checks were green on the final tree; re-run `tools/dev/run_tests` only if a
   file under tests/ or scripts/ changes).

## Design facts (from the code)
- L = 10 / 19, C = 18 / 36, G = 108 / 216, K = 90 / 180, D = 48/72/108 (60) and 96/144/216 (120).
- Skid pressed at T: commitment x0.97 in T+L .. T+L+C-1; the clearance tick may come one tick later with E held.
- Gap: chain from Q expires at Q+G+1. Release R: turbo R..R+D-1; lockout refused R+D..R+D+K-1, free R+D+K.
- flow_only: lockout from the cashout: refused R+1..R+K, free R+K+1. Keys: Powerstep action code 3, flow_only
  cashout action code 4 (keyed by the last qualified opportunity).
- Step order per racer: before_movement, speed, movement, crash, validator, queued grants, after_movement, finish.
