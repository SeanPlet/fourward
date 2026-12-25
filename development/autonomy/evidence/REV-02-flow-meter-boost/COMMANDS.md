# REV-02-flow-meter-boost: commands and outcomes (independent reviewer, session 1, 2026-12-25)

Reviewed snapshot ddb069ce28b64ca83492a5629df9c9354def75aa (working tree on HEAD afd5ddb, uncommitted diff of
task 02-flow-meter-boost). All commands from the repository root, one per Bash call.

| # | Command | Outcome |
|---|---|---|
| 1 | `git status`, `git rev-parse HEAD`, `git diff HEAD --stat` | HEAD afd5ddbf...; 22 modified files, untracked scripts/flow, resources/flow, tests/flow, tests/data/test_flow_defaults.gd, fixture flow_layer, docs/FLOW_SYSTEM.md, evidence and handover |
| 2 | `git diff HEAD -- scripts/race/...` (4 scripts), tests/race, tests/app, tests/architecture diffs | Read in full; PINNED old/new values equal COMMANDS.md 2.3 of the builder, value for value (14 scripts x 2 rates, determinism 4 values, HEADLESS_FINAL_HASH 2 values) |
| 3 | `git grep -n speed_multipliers HEAD -- scripts tests` | Former users: only tests/race (test_race_simulation, test_race_progress, test_recorded_scripts); all now set `speed_scales` with the same values; no production user |
| 4 | `tools/dev/import` | Exit 0; first_scan_filesystem and loading_editor_layout [ DONE ]; no `SCRIPT ERROR:` / `Parse Error:` |
| 5 | `tools/dev/run_tests` | Exit 0; `TESTS_SUMMARY suites=93 tests=752 failed=0`; `TESTS_DURATION run_msec=54896`; `TESTS_LONG held_back=6`; only the three intended probe ERROR blocks (test_scripted_race_runs.gd:192, :200; test_racer_visual.gd:141); no `SCRIPT ERROR:` / `Parse Error:` |
| 6 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-flow-meter-boost/probe_review.gd` | Exit 1 with `PROBE_SUMMARY failures=6`; all 6 are the probe's own over-strict expectation "skill log empty" for the 3 recovery scripts x 2 rates: each writes the one documented `crash` record with 0 FLOW lost (docs/FLOW_SYSTEM.md section 7: "0 loses nothing (no flow_lost, but the crash is still logged)"); `flow_events=0` everywhere. Every other check passed (below) |
| 7 | `tools/dev/run_tests -- --long --filter=tests/flow/` | Exit 0; `suites=6 tests=35 failed=0`; `TESTS_LONG held_back=0 included=1`; test_flow_speed.gd 22656 ms; run_msec=28404 |

## Probe results (command 6)

P1 (AC9). For all 14 scripts of resources/maps/greybox_scripts at 60 and 120 ticks/s the final state, written in
the version-1 layout of Phase 01 (no FLOW), hashes to exactly the OLD pin of HEAD (28 of 28), and the v2 hash
equals the NEW pin (28 of 28). So every non-FLOW field at the finish (finish tick, fraction, motion, progress,
next event id) is bit-identical to Phase 01. Finish ticks/fractions: clean_01..10 3794 / 0.537312303970785 (60)
and 7589 / 0.065288699624929 (120), equal to evidence/01-race-simulation/finish_runs.jsonl and
finish_runs_120.jsonl; clean_18 2594 / 0.693280935563991 and 5189 / 0.377899251119194; recovery_minor 3801 /
7603, recovery_major 3881 / 7762, recovery_fall 3942 / 7884. No FLOW event in any of the 28 races; meter 0,
ledger empty.

P2 (AC5, Overdrive). 100 FLOW, combo 3; BOOST pressed every tick for D + C + 5 ticks versus pressed once:
`speed_differences=0 same_hash=true highest=15.000000` at 60 (142 refused presses) and at 120 (280).

P3 (AC4, AC6, AC8). 100 seeded sequences per rate of 1 s with random hazard/launch grants (repeating keys,
shared groups, base 0..30) and BOOST presses from a random meter/combo, each run twice: zero violations of
speed <= 18 m/s, meter in 0..100, combo>0 iff grace>0, group credit <= 40, launch credit <= 25 x multiplier,
no key twice in the ledger, boost state consistency, and equal final hashes on the repeat.
