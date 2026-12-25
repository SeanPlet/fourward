# REV-02-skill-gate-suites: review log

Reviewer session 1, 2026-12-25. Reviewed snapshot 46de5498dc418a064af42f25a8958672c1692244 (working tree
on HEAD a42fd72, branch dev/fourward-autonomy). All commands from the repository root.

## Commands and outcomes

| # | Command | Outcome |
|---|---|---|
| 1 | `git status`; `git diff HEAD --stat` | 14 tracked files modified (docs, test helpers, 3 suites with `LONG_TESTS`), new kits/suites/tools/fixture under `tests/flow`, `tests/race/setup_cost_probe.gd`, `resources/maps/greybox_scripts/recovery_skill.tres`, evidence folder. Nothing under `scripts/` |
| 2 | `git diff HEAD -- tests/race/race_kit.gd tests/movement/movement_fixture.gd tests/flow/flow_kit.gd tests/race/test_recorded_scripts.gd` | Master copies of data files (copies handed out, master never handed out); folder test 14 -> 15 scripts; `all_scripts()` used only by the folder test |
| 3 | `git diff HEAD -- tests/flow/test_perfect_rules.gd tests/flow/test_powerstep_chain.gd tests/flow/test_trick_landing.gd` | Only `LONG_TESTS` constants with comments naming the guard suite; test bodies unchanged |
| 4 | `tools/dev/import` | exit 0; editor progress lines only; no `SCRIPT ERROR:` / `Parse Error:` |
| 5 | `tools/dev/run_tests` | exit 0; `TESTS_LONG held_back=12 included=0`; `TESTS_DURATION run_msec=58644`; `TESTS_INFO passed=817`; `TESTS_SUMMARY suites=107 tests=817 failed=0`; only the 3 deliberate probe `ERROR:` lines. Guard suites: weave 3/3 500 ms, spam 2/2 858, repeat 1/1 1322, fuzz 2/2 417, boost 1/1 667, recovery_with_flow 3/3 817; test_recovery.gd 14/14; test_recorded_scripts.gd 9/9; test_flow_crash.gd 4/4; hygiene 7/7 |
| 6 | `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/REV-02-skill-gate-suites/skill_guards_rev.jsonl` | exit 0; `SKILL_GUARDS_SUMMARY` lines=304 passed=304 failed=0, `e4_clear_sequences_per_rate {"120":2000,"60":2000}`, `e4_course_runs 96`, msec=89264, verdict pass |
| 7 | `diff development/autonomy/evidence/02-skill-gate-suites/skill_guards.jsonl development/autonomy/evidence/REV-02-skill-gate-suites/skill_guards_rev.jsonl` | Only line 305 (summary) differs, in `msec` (89904 vs 89264): lines 1-304 byte-identical, so the builder's log is genuine output of this tree |
| 8 | `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/REV-02-skill-gate-suites/skill_guards_injected_rev.jsonl --inject=paid_weave` | exit 1; one `SKILL_GUARDS_FAIL` `e1_weave_paid_injected` (flow_granted=15, grants=1, combo_steps=1, meter=15, combo=1, ledger=1); summary lines=305 failed=1 verdict fail |
| 9 | `diff .../02-skill-gate-suites/skill_guards_injected.jsonl .../REV-02-skill-gate-suites/skill_guards_injected_rev.jsonl` | Only the summary `msec` differs (89239 vs 88777) |
| 10 | `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --inject=paid_weave` | exit 2; `SKILL_GUARDS_ERROR --out is required; --inject takes paid_weave; usage: ...` |
| 11 | `tools/dev/run_tests -- --long` | exit 0; `TESTS_LONG held_back=0 included=12`; `run_msec=95402`; `TESTS_SUMMARY suites=107 tests=829 failed=0`; moved tests pass (test_perfect_rules 7/7, test_powerstep_chain 9/9, test_trick_landing 17/17, test_recovery_with_flow 4/4); same 3 probe `ERROR:` lines only |
| 12 | `git diff HEAD --stat -- tests/movement/test_recovery.gd tests/flow/test_flow_crash.gd scripts resources/movement resources/flow` | empty: no game code, tunable or Phase 01 recovery suite changed |

## Findings from reading the code and logs

- E1 (`guard_kit.gd` `weave_press`): rounds R,R,L,L,L,L,R,R from lane 2 of 5 (all 4 neighbouring pairs both ways),
  back to back; odd rounds press each change in two consecutive ticks (queued shift). Log: 60 presses -> 60 lane
  changes at 60 ticks/s on the fixture (queued shifts executed); with E held 60 `powerstep/no_opportunity` records
  (validator ran) and 7 `empty_chain` releases; FLOW/combo/charge/grants/attempts 0 everywhere.
- E2: every-tick and seeded spam of JUMP, JUMP_CONTEXT, SLIDE, BOOST, E; per-press records checked (BOOST 36
  `not_enough_flow` for 36 presses; E every tick 600 records, 512 kept by the bounded log + dropped counted).
  Launch: from the ground 0 tricks/landings; from take-off exactly 1+1 and 25 FLOW, later presses `duplicate`.
- E3: first passes 15+15+25 = 55; replays from 3 marks per source with equal hashes every tick; real minor,
  major hit and fall: 55 -> 27 -> 13 -> 6 (floor), one crash record each; second passes `duplicate` for every
  outcome, no grant; the fixture fall respawns before the ramp and the launch flown again pays nothing.
- E4: bound = 40 x distinct groups reached (+60 x dodges reached under FLOW_ONLY); 96 runs all within; only 7
  paid (15 each) - the bound is far from reached (documented limitation, not a failed criterion).
- E5: test/control pairs from the same bytes; speed equal every tick, no meter change, refusals in order
  (`mini_turbo_active` x2, `lockout` x2 after a real first cashout).
- G3: deductions with 81 FLOW, combo 4, chain 2, boost+mini-turbo or Overdrive injected one tick before a real
  hit/fall; 41 lost/40 kept, events in catalogue order with tags, cooldown and lockout start; protection holds
  "until safe" (movement_integrator keeps protection while overlapping a proxy) so the pass-through is real;
  respawn keeps checkpoints and paid keys; recovery_skill fall 20 -> 10 with combo 3 and boost running.

## Observations (non-blocking)

- KI-066: default run margin about 1.2-1.4 s below 60 s (58.6 s here); OPEN and documented.
- Carried item I2 of REV-02-trick-landing (a hit in the landing tick itself) was not added; it is not an
  acceptance criterion of this task and is CLOSED_BY_PASSING_REVIEW in QUALITY_ISSUES.json.
