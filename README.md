# Fourward

Fourward is a 4-player sports-racing runner set in a professional racing league, built with Godot 4.8
(Forward+, Jolt, D3D12). The approved scope is a single map, Metro Madness.

- **Specification** (binding, read-only): `Fourward_Development_Pack_V5_3/`. Start at `MASTER_PROMPT.md`.
- **Current status:** `docs/DEVELOPMENT_STATUS.md`.
- **Autonomous development:**
  - How to control it: `development/autonomy/PREFLIGHT.md`.
  - The supervisor: `tools/fourward_autonomy/`.
- **Command wrappers** for Godot, Blender and ffmpeg: `tools/dev/`.

## State on 2026-12-25

Phase 00 (repository audit) is accepted. Phase 01 (runner fundamentals) has written all its deliverables and waits for
its independent gate review. **A greybox race can be played and there is no finished game yet.** One racer runs a
720 m greybox course in five lanes with lane change, jump and slide, five kinds of hazard, three recoveries, a
countdown, checkpoints and a finish, under a follow camera, with a temporary rigged racer and a pitch-style HUD shell.
The simulation is the project's own deterministic, tick-based code (60 ticks per second); a headless command runs ten
different recorded scripts to ten clean finishes. A stress corridor with fake skyline and crowd tiers and a performance
baseline on an exported release build exist for the reference PC. The design as built is
[`docs/GAME_DESIGN.md`](docs/GAME_DESIGN.md); what is verified, with the exact commands, is in
[`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md).

The limits are as important. There is no FLOW, boost, AI, rival (except recorded scripts), network, menu, audio, athlete
or Metro Madness; the racer, the course and the corridor are temporary or prototype assets, and the HUD uses the engine
font. No number says that the game meets a performance target of the specification: the numbers are of a prototype
corridor on one machine (the reference PC), and lower-spec or midrange hardware, device and display latency, how the
game feels, physical controllers, Steam and licensed fonts are external, blocked or unverified. What is blocked,
unverified or open is in [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).

## Import, run, test, capture and benchmark

Run every command from the repository root. The wrappers in `tools/dev/` start the pinned engine, Godot
`4.8.stable.steam.6b1d9928d`; `tools/dev/README.md` lists them. Arguments after `--` are read by the project's own
scripts. A command marked **desktop** opens a window and needs an unlocked desktop. On a fresh checkout, import first:
the tests and the tools find their classes through the class cache that the import writes. Each command below was run
once by task `01-status-docs` on 2026-12-25; the outputs are in
`development/autonomy/evidence/01-status-docs/COMMANDS.md` (section 6 and 7).

| Purpose | Command | What a good run prints |
|---|---|---|
| **Import** | `tools/dev/import` | Exit code 0 and no `ERROR:`, `Parse Error:` or `SCRIPT ERROR:` line |
| **Test**: everything (86 suites, 703 tests, about 57 s) | `tools/dev/run_tests` | Exit code 0 and the last line `TESTS_SUMMARY suites=<n> tests=<n> failed=0`. Three `ERROR:` blocks are probes that tests provoke on purpose |
| Test: one folder, suite or test | `tools/dev/run_tests -- --filter=tests/project` | The same for the selected tests (`suites=2 tests=10 failed=0`) |
| **Play** the greybox race (**desktop**) | `tools/dev/godot` | A window with the race: countdown of 3 s, then run. Keys: A/D or left/right arrows change lane, W or up arrow or Space jumps, S or down arrow slides. Prints `SHELL_READY screen=race mode=local ...`. It has no end by itself: close the window |
| Start the race and let the engine end it after 300 frames (**desktop**) | `tools/dev/godot --resolution 1920x1080 --quit-after 300` | Exit code 0 and `SHELL_READY screen=race mode=local debug_tools=loaded tick_rate=60 course=greybox_01`. No key was pressed: a race played by a person was not done by the task |
| One scripted race through the shell, headless (about 65 s) | `tools/dev/godot --headless -- --run=race --script-runs=1 --out=res://<folder>/race.jsonl` | `RACE_RUN {...}` with `"clean":true` and `RACE_RUNS_SUMMARY races=1 clean=1` |
| **Ten clean finishes**, headless | `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://<folder>/finish_runs.jsonl` | Ten `FINISH_RUN` lines, then `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0`; exit code 0 only if all ten are clean |
| Ten clean finishes, rendered in the race screen (**desktop**, about 11 minutes, nothing else beside it) | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://<folder>/rendered_finish_runs.jsonl` | Ten `RACE_RUN` lines and `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0`; read the output file if the summary is not shown |
| Boot scene, headless, 120 frames | `tools/dev/godot --headless -- --smoke-frames=120` | Exit code 0 and one `BOOT_OK` line |
| Boot scene in a window, 120 frames (**desktop**) | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | `BOOT_OK ... drawn=119 ... root=1920x1080` |
| **Capture** twelve shots of the greybox race (**desktop**) | `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution 1920x1080 -- --out-dir=res://<folder>/captures` | Twelve `RACE_CAPTURE_SHOT` lines, then `RACE_CAPTURE_RESULT shots=12 saved=12 failed_checks=0`. Each image is labelled as temporary asset |
| **Benchmark**: the stress corridor, one run (**desktop**; 5 s warm-up and 20 s measured) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=stress_representative --run-kind=warm --label=<text> --out=res://<folder>/stress.json` | Exit code 0 and one `BENCH_RESULT valid=true ...` line. On the editor binary this is a smoke run, not a reported configuration |
| Benchmark: the greybox corridor of Phase 00, one run (**desktop**) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=<text> --out=res://<folder>/greybox.json` | `BENCH_RESULT valid=true ...` with composition hash `d95c160cd165` |
| Benchmark: a result against a budget file | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://<folder>/stress.json --budget=res://resources/benchmark/budget_phase01_stress_corridor.json` | `BENCH_BUDGET_OK limits=17 breaches=0` and exit code 0; on a breach `BENCH_BUDGET_BREACH` and exit code 1 (the Phase 00 file is `budget_phase00_greybox_scene.json`) |

- `<folder>` is a folder inside the project, for example `development/autonomy/evidence/<task-id>`.
- **The benchmark is a measuring instrument.** A number from it is a number of that corridor, that build and the
  machine that ran it. Uncapped runs with VSync off are for comparison only. The gate numbers are taken on an exported
  release build: the procedure, the conditions, cold and warm runs, the index tool, the latency instrument and exported
  builds are in [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md).
- `tools/dev/export` has not been run by a worker (its call was denied; `docs/KNOWN_ISSUES.md` KI-030). The engine
  export command and `tools/dev/run_build` are described in `docs/BENCHMARKING.md` section 12.
- The last recorded results of these commands are the table "Final verification of Phase 01" in
  [`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md). Test details: [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md).

## Documents

The living documents of `MASTER_PROMPT.md` section 16 that exist (10 of 16, this file included):

| Document | What it holds |
|---|---|
| [`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md) | The current status, the verified commands with their results, the gate-readiness matrix, the task logs |
| [`docs/GAME_DESIGN.md`](docs/GAME_DESIGN.md) | The systems as built, with the pack clause, the tunables and the deliberate deviations of each |
| [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md) | Blocked, unverified and open items, and the external dependencies |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Directory layout, layers, systems and interfaces, with the state of each module |
| [`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) | Phases 00 to 10 with the deliverables and gates of the specification and their state |
| [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md) | The test harness, the suites, the race tools, captures |
| [`docs/PERFORMANCE_BUDGETS.md`](docs/PERFORMANCE_BUDGETS.md) | The frame-time targets of the specification and the scene budgets |
| [`docs/PERFORMANCE_REPORT.md`](docs/PERFORMANCE_REPORT.md) | Measurements. Entry 1 is the Phase 00 baseline, entry 2 the Phase 01 baseline of the stress corridor |
| [`docs/ASSET_LICENSES.md`](docs/ASSET_LICENSES.md) | The licence register |

The six other living documents are owned by later phases and do not exist yet.
[`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) section 3 names the owning phase of each.

Further documents:

| Document | What it holds |
|---|---|
| [`docs/plans/PHASE_00.md`](docs/plans/PHASE_00.md), [`docs/plans/PHASE_01.md`](docs/plans/PHASE_01.md) | The plans of Phases 00 and 01 and their gate criteria |
| [`docs/REPOSITORY_AUDIT.md`](docs/REPOSITORY_AUDIT.md) | The audit of the engine, the tools, the original project and the repository |
| [`docs/TECHNICAL_PLAN.md`](docs/TECHNICAL_PLAN.md) | Assumptions, decisions, test strategy and risks |
| [`docs/RENDERER_DECISION.md`](docs/RENDERER_DECISION.md) | The renderer decision: Forward+ on D3D12 stays (Phase 00, repeated in Phase 01) |
| [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md) | The benchmark harness, the stress corridor, the latency instrument and the procedure |
| [`docs/VISUAL_REFERENCE_MAP.md`](docs/VISUAL_REFERENCE_MAP.md) | The approved references, screen by screen |
| [`docs/ART_ASSET_PLAN.md`](docs/ART_ASSET_PLAN.md) | The asset categories with their production approach and owning phase |
| [`development/autonomy/DECISIONS.md`](development/autonomy/DECISIONS.md) | The owner's decisions and the decisions the owner delegated |
