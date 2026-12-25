# Handover: 02-skilled-vs-safe (end of session 3, status partial)

## Goal
G2 of docs/plans/PHASE_02.md 4.2: safe + skilled recorded scripts written by a logged pilot tool,
comparison tool tests/flow/skill_comparison.gd (JSONL, exit 0/1/2), default-run test with pinned
finish ticks, 06 experiments 1-3 as logged tool commands, docs/BALANCE_NOTES.md, TD entry for the
cashout variant, docs (FLOW_SYSTEM section 18, TESTING_GUIDE 9.8 rows, DEVELOPMENT_STATUS task-log
row, KNOWN_ISSUES KI-007 unverified feel). Plan section 4.2 must stay unchanged.

## State on disk (all verified this session; evidence COMMANDS.md sections 1-4)
- Holds of E in scripts (session 1). Bite run of that change still owed (MUTATION in the player,
  e.g. inclusive hold end; see the suite fail; revert; log).
- tests/flow/skill_run_pilot.gd: Kind SAFE/SKILLED/SAFE_E; PowerstepUse CHAIN/SINGLE/OFF/HOLD;
  `boost_at_flow`. tests/flow/skill_comparison_kit.gd (record/play/line_of/judge).
- tests/flow/record_skill_runs.gd -> resources/maps/greybox_scripts/skill_safe.tres (20 entries)
  and skill_skilled.tres (59 entries, 10 holds). Exit 0, logged.
- tests/flow/skill_comparison.gd: G2 command logged, exit 0, skill_comparison.jsonl in evidence.
  Improvement 9.7317 % (60) / 9.7277 % (120): in the 5-12 % band. Static helpers
  `parse_argument`, `flow_of`, `use_of`, `same_presses`, `no_gain_problems`; `EXPERIMENTS`
  1/2/3 defined but NOT YET RUN.
- tests/flow/test_skilled_vs_safe.gd: 5 default tests + 2 LONG, all pass with --long.
- race_kit `SKILL_RUN_SCRIPTS`; test_recorded_scripts lists 17 scripts (passes).
- Hygiene passes after fixing two long lines. Last full run: run_msec=60554 (OVER 60 s).
- evidence/profile_race_tick.gd: checker = ~25 % of a checked race (60 Hz: steps 111 ms, +copy
  123, +checker 149; 120 Hz 218/241/287).

## Next action (in order)
1. TIME BUDGET FIRST: get the default run back under 60 s with margin (now 60.55 s; new suite
   1.27 s). Candidates without weakening proofs: make `CleanFinishChecker.observe` cheaper
   (scripts/race; e.g. avoid `copy_racer_to` full motion copy, cheaper overlap/hash path) or
   share races; verify all pins unchanged; record run_msec before/after in COMMANDS.md.
2. Full `tools/dev/import` + `tools/dev/run_tests` (exit 0, no SCRIPT ERROR/Parse Error).
3. Experiments: `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --experiment=N --out=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/eN.jsonl`
   for N = 1, 2, 3; log commands, summaries, exit codes.
4. Tables tool tests/flow/balance_tables.gd (reads experiments/*.jsonl configuration lines,
   writes the block between markers in docs/BALANCE_NOTES.md); write BALANCE_NOTES (method,
   tables, findings: boost uptime ~52 %, proposals, unverified human feel KI-007).
5. TD entry in docs/TECHNICAL_PLAN.md confirming/changing the cashout variant with the A/B
   numbers of experiment 2; any tunable change needs a TD entry + rerun of all suites, the guard
   tool (tests/flow/skill_guards.gd, ~90 s) and both tools.
6. Docs: FLOW_SYSTEM section 18, TESTING_GUIDE (both tools, 9.8), DEVELOPMENT_STATUS task-log
   row, KNOWN_ISSUES KI-007; `git diff docs/plans/PHASE_02.md` must be empty.
