# REV-02-skilled-vs-safe: reviewer commands and outcomes

Reviewed snapshot 0eade4b48762f05d78fe7b3f7e8e638a98822e0e (working tree on HEAD aba8860, dev/fourward-autonomy).
All commands from the repository root; outputs observed in this session (2026-12-26).

| # | Command | Outcome |
|---|---|---|
| 1 | `git diff HEAD -- docs/plans/PHASE_02.md` | no output (plan section 4.2 unchanged) |
| 2 | `git status --short resources/flow resources/movement scripts/flow scripts/movement tests/data` | no output (no tunable, no FLOW rule and no defaults table changed) |
| 3 | `tools/dev/import` | exit 0; `[ DONE ] first_scan_filesystem`, `[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` / `Parse Error:` |
| 4 | `tools/dev/run_tests` | exit 0; `TESTS_SUMMARY suites=108 tests=823 failed=0`; `TESTS_DURATION run_msec=56403`; `test_skilled_vs_safe.gd tests=5 failed=0` (1063 ms); only the 3 deliberate `ERROR:` probes (test_scripted_race_runs x2, test_racer_visual x1) |
| 5 | `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/REV-02-skilled-vs-safe/skill_comparison.jsonl` | exit 0; verdict pass; 9.731716703021288 % (60) / 9.727692075103645 % (120), in band; skilled 3442+0.780780945548513 / 6885+0.8440775067232819 < safe 3794+0.537312303970785 / 7589+0.0652886996249287; max effective speed 14.400000000000546 m/s; all clean, repeats equal |
| 6 | `diff` of builder `skill_comparison.jsonl` vs mine | only line 10 (summary: `arguments` path, `msec`) differs |
| 7 | `... skill_comparison.gd -- --experiment=1 --out=.../REV-02-skilled-vs-safe/experiments/e1.jsonl` | exit 0, 1/1 met; diff vs builder e1: summary args/msec only |
| 8 | `... --experiment=2 --out=.../experiments/e2.jsonl` | exit 0, 7/7 met (msec 32779); diff vs builder e2: summary args/msec only |
| 9 | `... --experiment=3 --out=.../experiments/e3.jsonl` | exit 0, 14/14 met (msec 75121); diff vs builder e3: summary args/msec only |
| 10 | `tools/dev/godot --headless -s res://tests/flow/balance_tables.gd -- --doc=<REV>/tables_from_builder_logs.md --in=<builder e1,e2,e3>` and the same with `--doc=<REV>/tables_from_reviewer_logs.md --in=<my e1,e2,e3>` | both exit 0 (`BALANCE_TABLES ... logs=3`); the two outputs are identical; `diff docs/BALANCE_NOTES.md <REV>/tables_from_builder_logs.md` shows only deletions `1,45d0` and `108,206d62` (the prose outside the markers): the table block of BALANCE_NOTES.md (lines 46-107) is exactly the tool output |
| 11 | `tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe --long` | exit 0; `tests=7 failed=0`, `TESTS_LONG included=2` (second runs under `judge`; pilot re-presses the committed scripts) |
| 12 | `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-skilled-vs-safe/review_checks.gd` | exit 0 (first attempt had a GDScript `%g` format error in my own script, fixed). Safe script: 10 validator records per rate, all `outside_window`; smallest offset (last safe tick - start tick) 21 ticks at 60 (window 12), 42 at 120 (window 24); skill log dropped 0. Skilled: 23 perfect actions (11 dodge + 10 slide inside the window at offset 5-6 / 12, trick and perfect landing granted) at both rates. Tick map pilot-in-memory vs committed .tres: safe 0 differences; skilled at 60 Hz 37 half-tick times and 1 difference: `press[29] bits=16 (SLIDE, opp 172) memory=27.691666666666666 (x60 = 1661.5 -> tick 1662) disk=27.691666666666663 (x60 = 1661.4999999999998 -> tick 1661)`; at 120 Hz 0 differences |

Explains why the e2 `chain` candidate (`same_as_committed: true`) has other 60 Hz hashes
(`4d0fc53dbd1d6dc9` / `7c5718732f9838f8`) than the committed baseline (`066966f02f83f9b3` / `79a1c8f4388fe996`) with the
same finish 3442 + 0.780780945548513; at 120 both are `4e1006288edd1ca3` / `77cb7067bcdd0ca4`.
