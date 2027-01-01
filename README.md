# Fourward

Fourward is a 4-player sports-racing runner set in a professional racing league, built with Godot 4.8
(Forward+, Jolt, D3D12). The approved scope is a single map, Metro Madness.

- **Specification** (binding, read-only): `Fourward_Development_Pack_V5_3/`. Start at `MASTER_PROMPT.md`.
- **Current status:** `docs/DEVELOPMENT_STATUS.md`.
- **Autonomous development:**
  - How to control it: `development/autonomy/PREFLIGHT.md`.
  - The supervisor: `tools/fourward_autonomy/`.
- **Command wrappers** for Godot, Blender and ffmpeg: `tools/dev/`.

## State on 2026-12-26

Phase 00 (repository audit) and Phase 01 (runner fundamentals) are accepted. Phase 02 (skill and FLOW) has written all
its deliverables and waits for its independent gate review; **its performance gate is not passed** (see below).
**A greybox race with a skill loop can be played and there is no finished game yet.** One racer runs a 720 m greybox
course in five lanes with lane change, jump and slide, five kinds of hazard, one marked ramp, three recoveries, a
countdown, checkpoints and a finish, under a follow camera, with a temporary rigged racer and a pitch-style HUD. A
perfect dodge or slide, a Powerstep (E held on a lane change) and the one trick and landing earn FLOW; a combo
multiplies it; Shift spends it on a boost or, at 100 FLOW, an Overdrive. The FLOW panel, callouts, effects, camera
feedback and synthesised sound cues show it. The simulation is the project's own deterministic, tick-based code (60
ticks per second); a headless command runs ten different recorded scripts to ten clean finishes, a guard tool checks
that weaving and action spam earn no FLOW, and a comparison tool checks that a skilled run beats a safe run. A stress
corridor with fake skyline and crowd tiers and performance entries 2 (Phase 01) and 3 (Phase 02, with FLOW) on an
exported release build exist for the reference PC. The design as built is [`docs/GAME_DESIGN.md`](docs/GAME_DESIGN.md);
the FLOW rules are [`docs/FLOW_SYSTEM.md`](docs/FLOW_SYSTEM.md); what is verified, with the exact commands, is in
[`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md).

The limits are as important. There is no AI, rival (except recorded scripts), network, menu, music, voice, athlete,
rail, card or Metro Madness; the racer, the course, the corridor, the HUD shapes and the effects are temporary or
prototype assets, the HUD uses the engine font, and the cues are synthesised by project code. **The performance gate of
Phase 02 is recorded as not passed** (one peak of draw calls at density 4 and render scale 1.0, in the warm run `density_4_scale1_warm3`: 311
less the 24 of the Phase 02 additions is 287, against the Phase 01 limit of 285; KI-071, deferred by decision D-030), and no number says that the game
meets a performance target of the specification: the numbers are of a prototype corridor on one machine (the reference
PC). Lower-spec or midrange hardware, device and display latency, **how the skill loop, the Powerstep, the timing
windows, the feedback and the sounds feel**, physical controllers, Steam and licensed fonts are external, blocked or
unverified. What is blocked, unverified or open is in [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).

## Import, run, test, capture and benchmark

Run every command from the repository root. The wrappers in `tools/dev/` start the pinned engine, Godot
`4.8.stable.steam.6b1d9928d`; `tools/dev/README.md` lists them. Arguments after `--` are read by the project's own
scripts. A command marked **desktop** opens a window and needs an unlocked desktop. On a fresh checkout, import first:
the tests and the tools find their classes through the class cache that the import writes. Each command below was run
once by task `02-status-docs` on 2026-12-26; the outputs are in
`development/autonomy/evidence/02-status-docs/COMMANDS.md`.

| Purpose | Command | What a good run prints |
|---|---|---|
| **Import** | `tools/dev/import` | Exit code 0 and no `ERROR:`, `Parse Error:` or `SCRIPT ERROR:` line |
| **Test**: everything (118 suites, 868 tests, about 60 s: 59.754 s, 60.209 s, 59.766 s and 59.868 s in four runs of task `02-status-docs` (the fourth, 59.868 s, is the run after its last edit), on the limit of 60 s, KI-066) | `tools/dev/run_tests` | Exit code 0 and the last line `TESTS_SUMMARY suites=<n> tests=<n> failed=0`. Three `ERROR:` blocks are probes that tests provoke on purpose |
| Test: one folder, suite or test | `tools/dev/run_tests -- --filter=tests/project` | The same for the selected tests (`suites=2 tests=10 failed=0`) |
| **Play** the greybox race (**desktop**) | `tools/dev/godot` | A window with the race: countdown of 3 s, then run. Keys: A/D or left/right arrows change lane, W or up arrow jumps, **Space** is the contextual jump (a jump on the ground; over the marked ramp at 642 to 648 m in lane 0 it is the trick in the air and the clean landing just before the ground), S or down arrow slides, **E held while you change lane** is a Powerstep skid, releasing E cashes a charged chain out, **Shift** spends 40 FLOW or more on a boost (at 100 FLOW an Overdrive). FLOW comes from a lane change or slide started in the last 0.20 s before the last safe moment to dodge a hazard. In a debug build F3 shows the collision display, F4 the state read-out and F5 the skill read-out. Prints `SHELL_READY screen=race mode=local ...`. It has no end by itself: close the window. How it feels is unverified (KI-007) |
| Start the race and let the engine end it after 300 frames (**desktop**) | `tools/dev/godot --resolution 1920x1080 --quit-after 300` | Exit code 0 and `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=greybox_01`. No key was pressed: a race played by a person was not done by the task |
| One scripted race through the shell, headless (about 65 s) | `tools/dev/godot --headless -- --run=race --script-runs=1 --out=res://<folder>/race.jsonl` | `RACE_RUN {...}` with `"clean":true` and `RACE_RUNS_SUMMARY races=1 clean=1` |
| **Ten clean finishes**, headless | `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://<folder>/finish_runs.jsonl` | Ten `FINISH_RUN` lines, then `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0`; exit code 0 only if all ten are clean |
| Ten clean finishes, rendered in the race screen (**desktop**, about 11 minutes, nothing else beside it) | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://<folder>/rendered_finish_runs.jsonl` | Ten `RACE_RUN` lines and `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0`; read the output file if the summary is not shown |
| Play the **Phase 03 course** of Metro Madness, drawn as temporary greybox (**desktop**; task `03-route-visuals-camera`, TD-063) | `tools/dev/godot --resolution 1920x1080 -- --run=race --course=phase03` | `SHELL_READY screen=race mode=local ... course=metro_phase03`. Without `--course` (or with `--course=greybox`) the greybox course is played, as before; F3 shows the proxies and the route display |
| The two G1 route runs of the Phase 03 course, rendered in the race screen (**desktop**, about 2 minutes) | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --course=phase03 --script-runs=2 --out=res://<folder>/phase03_runs.jsonl` | Two `RACE_RUN` lines, `route_safe` (finish tick 3594, hash `2065c226dd4e67a6`) and `route_technical` (3386, `7b220ce95c8d8d35`), as the headless runs, and `RACE_RUNS_SUMMARY races=2 clean=2` |
| Captures of the Phase 03 course (**desktop**; 1920x1080, 1280x720 or 2560x1080) | `tools/dev/capture res://scenes/capture/route_capture.tscn --resolution 1920x1080 -- --out-dir=res://<folder>/captures --cmp-dir=res://<folder>/comparisons --commit=<commit>` | Twelve `ROUTE_CAPTURE_SHOT` lines (among them the U05 S-curve, the F01 swing and the first branch preview) and `ROUTE_CAPTURE_RESULT shots=12 comparisons=2 saved=14 of=14 failed_checks=0 ...`; every picture is labelled in-engine as temporary greybox |
| **Skill guards** (zero FLOW from weaving and action spam; about 80 s) | `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://<folder>/skill_guards.jsonl` | One `SKILL_GUARDS_SUMMARY` line with `"verdict":"pass"` and `"failed":0` (304 lines on the final tree); exit code 0 only on a pass. `-- --inject=paid_weave` is a control that must fail |
| **Skilled run against safe run** (gate G2) | `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://<folder>/skill_comparison.jsonl` | One `SKILL_COMPARISON_SUMMARY` line with `"verdict":"pass"`; the skilled run finishes earlier at 60 and 120 ticks per second (about 9.7 % at both on the final tree); exit code 0 only on a pass |
| Boot scene, headless, 120 frames | `tools/dev/godot --headless -- --smoke-frames=120` | Exit code 0 and one `BOOT_OK` line |
| Boot scene in a window, 120 frames (**desktop**) | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | `BOOT_OK ... drawn=119 ... root=1920x1080` |
| **Capture** twelve shots of the greybox race (**desktop**) | `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1920x1080 -- --out-dir=res://<folder>/captures` | Twelve `RACE_CAPTURE_SHOT` lines, then `RACE_CAPTURE_RESULT shots=12 saved=12 failed_checks=0`. Each image is labelled as temporary asset |
| **Capture** the FLOW feedback: 15 shots and 6 comparison sheets (**desktop**) | `tools/dev/capture res://scenes/capture/flow_capture.tscn --resolution 1920x1080 -- --out-dir=res://<folder>/flow_captures --cmp-dir=res://<folder>/flow_comparisons --commit=<text> --log=res://<folder>/flow_capture.log` | `FLOW_CAPTURE_SHOT` lines and one `FLOW_CAPTURE_RESULT` line (see COMMANDS.md of task `02-status-docs` for the result). Temporary assets and shapes |
| **Benchmark**: the stress corridor, one run (**desktop**; 5 s warm-up and 20 s measured) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_representative --run-kind=warm --label=<text> --out=res://<folder>/stress.json` | Exit code 0 and one `BENCH_RESULT valid=true ...` line. On the editor binary this is a smoke run, not a reported configuration |
| Benchmark: the stress corridor with FLOW, the FLOW effects and the cues, one run (**desktop**) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_flow --run-kind=warm --label=<text> --out=res://<folder>/stress_flow.json` | One `BENCH_RESULT` line. On the editor binary a smoke run, not a reported configuration. The reported numbers are entry 3 of `docs/PERFORMANCE_REPORT.md`, whose gate is **not passed** (KI-071) |
| Benchmark: the greybox corridor of Phase 00, one run (**desktop**) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=<text> --out=res://<folder>/greybox.json` | `BENCH_RESULT valid=true ...` with composition hash `d95c160cd165` |
| Benchmark: a result against a budget file | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://<folder>/stress.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json` | `BENCH_BUDGET_OK limits=17 breaches=0` and exit code 0 when every limit holds; otherwise `BENCH_BUDGET_BREACH` and exit code 1 (the Phase 00 file is `budget_phase00_greybox_scene.json`). **Since Phase 02 the Phase 01 file has no room for the items of Phase 02** (KI-069): in the run of task `02-status-docs` the `stress_representative` result read `BENCH_BUDGET_BREACH limits=17 breaches=2` (`memory.video_bytes.max` by 131,072 bytes and `nodes.count.max` 507 against 482) and the `stress_flow` result `breaches=8`; the editor binary is a smoke run and no limit was changed |

- `<folder>` is a folder inside the project, for example `development/autonomy/evidence/<task-id>`.
- **The benchmark is a measuring instrument.** A number from it is a number of that corridor, that build and the
  machine that ran it. Uncapped runs with VSync off are for comparison only. The gate numbers are taken on an exported
  release build: the procedure, the conditions, cold and warm runs, the index tool, the latency instrument and exported
  builds are in [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md).
- `tools/dev/export` has not been run by a worker (its call was denied; `docs/KNOWN_ISSUES.md` KI-030). The engine
  export command and `tools/dev/run_build` are described in `docs/BENCHMARKING.md` section 12.
- The last recorded results of these commands are the table "Final verification of Phase 02" in
  [`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md). Test details: [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md).

## Documents

The living documents of `MASTER_PROMPT.md` section 16 that exist (12 of 16, this file included):

| Document | What it holds |
|---|---|
| [`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md) | The current status, the verified commands with their results, the gate-readiness matrix, the task logs |
| [`docs/GAME_DESIGN.md`](docs/GAME_DESIGN.md) | The systems as built, with the pack clause, the tunables and the deliberate deviations of each |
| [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md) | Blocked, unverified and open items, and the external dependencies |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Directory layout, layers, systems and interfaces, with the state of each module |
| [`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) | Phases 00 to 10 with the deliverables and gates of the specification and their state |
| [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md) | The test harness, the suites, the race tools, captures |
| [`docs/PERFORMANCE_BUDGETS.md`](docs/PERFORMANCE_BUDGETS.md) | The frame-time targets of the specification and the scene budgets |
| [`docs/PERFORMANCE_REPORT.md`](docs/PERFORMANCE_REPORT.md) | Measurements. Entry 1 is the Phase 00 baseline, entry 2 the Phase 01 baseline of the stress corridor, entry 3 the Phase 02 measurement with FLOW (its gate is not passed, KI-071) |
| [`docs/FLOW_SYSTEM.md`](docs/FLOW_SYSTEM.md) | The FLOW economy, the skill rules and the feedback as built, with tunables, clauses and tests |
| [`docs/BALANCE_NOTES.md`](docs/BALANCE_NOTES.md) | The measured comparison of a safe and a skilled run, and the FLOW experiments of 06 |
| [`docs/ASSET_LICENSES.md`](docs/ASSET_LICENSES.md) | The licence register |

The four other living documents are owned by later phases and do not exist yet.
[`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) section 3 names the owning phase of each.

Further documents:

| Document | What it holds |
|---|---|
| [`docs/plans/PHASE_00.md`](docs/plans/PHASE_00.md), [`docs/plans/PHASE_01.md`](docs/plans/PHASE_01.md), [`docs/plans/PHASE_02.md`](docs/plans/PHASE_02.md) | The plans of Phases 00 to 02 and their gate criteria |
| [`docs/REPOSITORY_AUDIT.md`](docs/REPOSITORY_AUDIT.md) | The audit of the engine, the tools, the original project and the repository |
| [`docs/TECHNICAL_PLAN.md`](docs/TECHNICAL_PLAN.md) | Assumptions, decisions, test strategy and risks |
| [`docs/RENDERER_DECISION.md`](docs/RENDERER_DECISION.md) | The renderer decision: Forward+ on D3D12 stays (Phase 00, repeated in Phase 01) |
| [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md) | The benchmark harness, the stress corridor, the latency instrument and the procedure |
| [`docs/VISUAL_REFERENCE_MAP.md`](docs/VISUAL_REFERENCE_MAP.md) | The approved references, screen by screen |
| [`docs/ART_ASSET_PLAN.md`](docs/ART_ASSET_PLAN.md) | The asset categories with their production approach and owning phase |
| [`development/autonomy/DECISIONS.md`](development/autonomy/DECISIONS.md) | The owner's decisions and the decisions the owner delegated |
