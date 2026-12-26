# REV-02-phase02-performance, session 2 (re-review after repairs fix1-1 and fix1-2)

reviewed_sha ebbf65c945ea261926bb84b869d82241feec85af (commit "chore(wip): checkpoint mission snapshot"), HEAD
03bc28aa10e0f529f6db56ccdad520eb70d3f15f. Tracked files under docs/ scripts/ tests/ resources/ assets/ and the project
files equal the snapshot (`git diff <snapshot> --stat -- docs scripts tests resources assets project.godot
export_presets.cfg` lists only untracked files, shown as deletions because they are not in the index).

## Commands run (repo root) and outcomes
- `git rev-parse HEAD` -> 03bc28aa10e0f529f6db56ccdad520eb70d3f15f
- `git cat-file -t ebbf65c9...` -> commit; `git log -1` -> 2026-12-26 22:40:43 +0200, parent 488fb87f
- `git diff HEAD --stat` -> 35 tracked files, 7487 insertions, 173 deletions
- `git hash-object ...` -> DENIED (approval required; not retried)
- `tools/dev/import` -> exit 0, no SCRIPT ERROR / Parse Error line
- `tools/dev/run_tests` -> exit 0, TESTS_SUMMARY suites=118 tests=868 failed=0, TESTS_DURATION run_msec=59767
  since_engine_start_msec=59962, held_back=16; only the deliberate probe ERROR blocks
- `tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-phase02-performance/regen_tables3.gd`
  -> exit 0, CHECK_RUNS_OK, DOCUMENT_CHECK tables_rows=571 found_in_entry_3=571 document_rows=642
  budgets_section_lines=236 rows_not_in_tables=0, RUN_INTEGRITY files=144 problems=0 same_machine_record=144/144,
  R22 all four close points inside (median of nine 3.920/3.955/4.015/4.091; block-1 medians 3.920/3.970/4.015/4.091
  also inside), R7 budget_density=4, BUDGET_V2 audio.voices_max=5 (20 s 4, races 5), R9_5 60/7, R19 d4_p01 18/0,
  density_4_scale1 30/1 breach_stands, R20 gate=blocked, PHASE02_FILE_CHECK 23/23
- `cmp fix1-2/tables3.md REV/tables3_regen.md` -> identical (no output)
- `regen_tables2.gd` (fix1-1 check_runs, campaign 2 = entry 3 body) -> exit 1 as expected now: its document region
  "# Entry 3".."# Entry 4" includes the addendum, and the Phase 02 file changed 36 -> 24 materials after campaign 2.
  `diff fix1-1/tables2.md REV/tables2_regen.md` -> only lines 427-431 differ (the five Phase 02 file rows: campaign-2
  runs have 36 materials, the current file allows 24); every other row of tables2 regenerates identically;
  found_in_entry_3=468/473 (the 5 = those rows).
- compare_results.gd: entry 2 baseline_warm2 vs bench3 baseline_warm2 -> BENCH_COMPARE_OK exit 0 (p99 2.562 ->
  2.974; both hash 9ce9234277b4); bench3 density_4_scale1_warm3 vs Phase 01 file -> 10 BREACH incl.
  draw_calls.max 285 vs 311, exit 1; bench3 races_d4_warm1 vs Phase 02 file -> BENCH_BUDGET_OK 23/0, exit 0
- `git diff HEAD --numstat` docs: BUDGETS 236/0, REPORT 2541/1, BENCHMARKING 134/0, TESTING_GUIDE 47/0,
  DEVELOPMENT_STATUS 4/0, KNOWN_ISSUES 72/12; project.godot, export_presets.cfg not listed
- `git diff HEAD -U0 --output=report_and_budgets_diff.txt -- REPORT BUDGETS KNOWN_ISSUES STATUS`: REPORT hunks
  @@ -9 +9,2 (preamble) and @@ -1458,0 +1460,2539 (appended); BUDGETS @@ -425,0 +426,236 (appended)
- Phase 00 probe: `tools/dev/godot --headless res://scenes/benchmark/benchmark.tscn -- --warmup=0.5 --duration=1
  --label=probe_rev2 --out=res://<REV>/probe/probe_rev2.json` -> hash=d95c160cd165 (json line 326
  d95c160cd165c54f...), simulation/hud/flow_fx/audio not_built (valid=false: headless, expected)
- Images viewed: fix1-2 captures_before/frame_2350.png, captures_after3/frame_2350.png (identical to the eye)

## Verdict basis
AC1-AC9 PASS; G6 gate DEFERRED (D-030: R19 item 3, 287 vs 285, KI-071 OPEN). Minor issue: KNOWN_ISSUES KI-070 row
says section 9 holds the second campaign's runs (it holds campaign 3 now); KI-069 impact column still says the gate
review judges entry 3's "no breach" resting on R15 (superseded since fix1-1).
