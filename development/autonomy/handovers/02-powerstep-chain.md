# Handover: 02-powerstep-chain (end of session 8; COMPLETE, returned status complete)

## Goal
Powerstep (task prompt is binding): skid on E-held lane changes, qualified transitions on dodge opportunities,
chain/tiers/cashout/lockout, shared reward group, mini-turbo speed source, both cashout variants as data,
events + skill-log reasons, docs (FLOW_SYSTEM 15, ARCH 4.24, TD-049, task log row), tests at 60 and 120,
run_msec under 60 s.

## State (all on disk; COMMANDS.md sections 1-8 hold every command and output)
- Code (scripts/flow, scripts/race) and tests complete since session 7; no code/test change in session 8.
- Session 8 (docs only): ARCH 4.10 two stale rows fixed (Powerstep state decided by TD-049; 21 event types);
  docs/DEVELOPMENT_STATUS.md Phase 02 task log row `02-powerstep-chain` appended; docs/KNOWN_ISSUES.md: KI-066
  row extended (after this task: 58687 before, 58388 / 58925 after; next saving named: `02-trick-landing`),
  section H row, "_Updated by_" note (count unchanged: 66 entries); COMMANDS.md section 8.
- **Final verification (session 8, COMMANDS 8.1, 8.2):** `tools/dev/import` exit 0, no SCRIPT ERROR / Parse Error;
  `tools/dev/run_tests` exit 0, 98 suites, 780 tests, failed=0, run_msec 58925 (before the task 58687).
  Only DEVELOPMENT_STATUS.md and KNOWN_ISSUES.md changed after that run; no test reads either file.

## Open problems (owned elsewhere)
- KI-066: default run 1.1-1.6 s under 60 s; the harness does not fail a run above 60 s. Saving due in or before
  task `02-trick-landing`.
- Unverified: step cost only on the headless editor binary; no person has played it; HUD/audio later tasks;
  default cashout variant provisional until `02-skilled-vs-safe`; not reviewed.

## Next action
None for this task (complete). If the supervisor or a review asks for a fix, start from COMMANDS.md and TD-049.

## Design facts (from the code)
- L = 10 / 19, C = 18 / 36, G = 108 / 216, K = 90 / 180, D = 48/72/108 (60) and 96/144/216 (120).
- Skid pressed at T: commitment x0.97 in T+L .. T+L+C-1; the clearance tick may come one tick later with E held.
- Gap: chain from Q expires at Q+G+1. Release R: turbo R..R+D-1; lockout refused R+D..R+D+K-1, free R+D+K.
- flow_only: lockout from the cashout: refused R+1..R+K, free R+K+1. Keys: Powerstep action code 3, flow_only
  cashout action code 4 (keyed by the last qualified opportunity).
- Step order per racer: before_movement, speed, movement, crash, validator, queued grants, after_movement, finish.
