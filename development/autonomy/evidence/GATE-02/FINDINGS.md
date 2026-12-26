# GATE-02 findings (session 1), snapshot 32666ca543ac0acdac34ec181fdd2cee790a55f0

Commands 1-20 are in COMMANDS.md. Further commands:

| # | Command | Outcome |
|---|---|---|
| 21 | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-phase02-performance-fix1-2/bench3/density_4_scale1_warm3.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json` | exit 1 (expected), `build=release ... density=4 quality=high render_scale=1`; `render_counts.draw_calls.max max 285 value 311 BREACH`; `frame_time_ms.p99 max 4.165 value 3.058 ok`; `BENCH_BUDGET_BREACH limits=17 breaches=10` |
| 22 | Grep `bench3/density_4_scale1_warm3.json` | line 897 `"engine_build_type": "release"`, line 899 `"is_editor_build": false` |
| 23 | Grep `02-phase02-performance-fix1-2/tables3.md` | line 449: R19 item 3 `density_4_scale1_warm3` draw_calls.max 285 / 311 / +2 +19 +0 +3 = +24 / 287 / **no**; warm1, warm2: 307 -> 283 yes |
| 24 | `git diff --stat a0948a0bbce4 32666ca543ac -- tests/movement/test_recovery.gd tests/movement/test_lane_change_hits.gd tests/movement/test_sweep_cases.gd tests/movement/test_no_tunnelling.gd tests/race/test_recorded_scripts.gd` | only test_recorded_scripts.gd changed (documented re-pins with unchanged finish ticks, second run moved to the long run); the four Phase 01 recovery suites are unchanged |
| 25 | `tools/dev/run_tests -- --long --filter=tests/flow` | exit 0; `TESTS_LONG held_back=0 included=9`; `TESTS_SUMMARY suites=19 tests=101 failed=0`; `TESTS_INFO passed=101 skipped=0 engine_warnings=0`; run_msec=50488 (test_skilled_vs_safe 7 tests incl. repeat hashes and pilot re-press; test_recovery_with_flow 4 incl. second run of all four recovery scripts) |
| 26 | `git ls-tree --name-only ebbf65c945ea <fix1-2 files>`; `git log -1 ebbf65c945ea` | fix1-2 tables3.md, COMMANDS.md and handover are in the snapshot that REV-02-phase02-performance-2 reviewed (commit 2026-12-26 22:40:43 +0200 = 20:40:43Z; fix1-2 "checks passed" 20:39:29Z; review PASS 20:51:28Z) |

## Issue 1 (AC7, major): status-doc-misstates-fix1-2-lineage-review

- docs/DEVELOPMENT_STATUS.md line 25 (Summary): "... `-fix1-2` awaits the lineage re-review."
- docs/DEVELOPMENT_STATUS.md line 117 (G4 row): "`-fix1-2` (commit `10729bc`) **awaits the lineage re-review; no review
  record after it exists**" and, in the Open cell, "Open: the lineage re-review of `02-phase02-performance-fix1-2`".
- docs/DEVELOPMENT_ROADMAP.md line 42: "its last repair `02-phase02-performance-fix1-2` passed the checks and awaits the
  lineage re-review".
- Fact: development/autonomy/reviews/REV-02-phase02-performance-2.json, verdict PASS, recorded 2026-12-26T20:51:28Z,
  reviewed_sha ebbf65c (snapshot 20:40:43Z, holds the fix1-2 evidence: bench3, tables3.md, COMMANDS.md); tasks.json:
  fix1-2 "checks passed; awaiting lineage re-review" at 20:39:29Z, REV-02-phase02-performance "review PASS" at 20:51:28Z.
  The review record existed at HEAD 10729bc, where 02-status-docs wrote the statement. The G4 row of the gate matrix
  therefore reports an open independent review that does not exist.

## Issue 2 (minor): readme-draw-call-breach-misattributed-to-proxy

- README.md lines 33-34: "one peak of draw calls of the FLOW effects at density 4 under the render-scale 2.0 proxy: 287
  against the Phase 01 limit of 285".
- Fact: the row is `density_4_scale1_warm3`, render scale 1.0 (command 21 prints `render_scale=1`;
  docs/PERFORMANCE_BUDGETS.md 9.6 "density 4 and render scale 1.0"; KI-071). Under the proxy the corridor stays
  inside up to density 4 (R9 item 3 holds).

## Deferred (D-030), not an issue

AC6/G6: R19 item 3 - draw_calls.max 311 on density_4_scale1_warm3 (exported release build perf_phase02_fix3), minus the
Phase 02 additions measured at density 4 (+24) = 287 against the unchanged Phase 01 limit 285 (gap 2 draw calls; the
other two warm runs leave 283). Recorded as OPEN/not passed in PERFORMANCE_REPORT entry 3 addendum, PERFORMANCE_BUDGETS
9.6/9.7, KI-071, DEFERRED.md; budget files and sections 1-8 unchanged (git diff: additions only).

## Observation (no issue)

Default test run 59.805 s on the gate snapshot (under the 60 s rule of TESTING_GUIDE section 1 / plan G5); one of four
02-status-docs runs on the same code read 60.209 s (KI-066 OPEN). The margin is about 0.2 s.
