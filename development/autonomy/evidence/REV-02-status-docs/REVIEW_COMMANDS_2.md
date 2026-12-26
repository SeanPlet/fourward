# REV-02-status-docs: reviewer command log, part 2 (continues REVIEW_COMMANDS.md)

| # | Command | Outcome |
|---|---|---|
| 20 | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/02-status-docs/stress.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json` | Exit 1; `BENCH_BUDGET_BREACH limits=17 breaches=2` (memory.video_bytes.max 394297344 vs 394166272; nodes.count.max 507 vs 482); p99 2.803 -- matches COMMANDS 8.7 |
| 21 | same with `stress_flow.json` | Exit 1; `BENCH_BUDGET_BREACH limits=17 breaches=8` (draw calls mean 279 / max 304, objects 404, materials 79, surfaces 304, texture 311001088, video 403079168, nodes 556); p99 3.207 -- matches COMMANDS 8.8 |
| 22 | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` (desktop) | Exit 0; `D3D12 12_0 - Forward+ ... RTX 3080 Ti`; `BOOT_OK frames=120 drawn=119 display=Windows ... root=1920x1080 canvas=1920x1080 canvas_scale=1.0000` -- matches COMMANDS 8.3 |
| 23 | Read `Fourward_Development_Pack_V5_3/01_FLOW_AND_MOVEMENT.md`, MASTER_PROMPT 6 and 16 | GAME_DESIGN tunable values and most quotes match 01; the section 11 quote "Timing is evaluated relative to the last safe initiation ..." is not verbatim (01: "Calculate timing relative to ..."); MASTER 6 does not mention shake |
| 24 | Grep `TD-0(28|33|38|44-56)` headings in docs/TECHNICAL_PLAN.md | All cited TD entries exist; TD-046 (crash = every hit, boost ends on crash, floor rounding; a plan rule) exists |
| 25 | Grep `TD-046` in docs/GAME_DESIGN.md | 0 matches: the crash plan rule is described in section 10 but not listed as a deviation with its entry |
| 26 | Glob of matrix evidence paths (EV/02-skill-gate-suites/COMMANDS.md, skill_guards.jsonl, EV/REV-02-skill-gate-suites/, EV/02-skilled-vs-safe/COMMANDS.md, EV/02-phase02-performance-fix1-2/tables3.md, EV/02-flow-audio-cues/CUES.md) | All exist |
| 27 | Grep consistency_check.md for `29`, `642`, `0.06 m`, `17 and 23`, `edge flash`, `ten segments`, `three at once`, `62 degrees`, `began no cue`, `threshold of 80`, `2.5 s`, `x4`, `F5`, `five callouts`, `720 m`, `14 Phase 01` | No row for any of these statements of the changed documents (only unrelated matches) |
| 28 | Read docs/KNOWN_ISSUES.md lines 312-317 and 440-462 | Section C rows KI-064 and KI-066 keep owning phases of past Phase 02 tasks; section I gives Phase 03; KI-066 row has no runs of 02-status-docs |

Verdict: NEEDS_FIX (AC3 fails; AC6 fails on one missing deviation; minor issues listed in the verdict).
