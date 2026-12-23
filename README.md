# Fourward

Fourward is a 4-player sports-racing runner set in a professional racing league, built with Godot 4.8
(Forward+, Jolt, D3D12). The approved scope is a single map, Metro Madness.

- **Specification** (binding, read-only): `Fourward_Development_Pack_V5_3/`. Start at `MASTER_PROMPT.md`.
- **Current status:** `docs/DEVELOPMENT_STATUS.md`.
- **Autonomous development:**
  - How to control it: `development/autonomy/PREFLIGHT.md`.
  - The supervisor: `tools/fourward_autonomy/`.
- **Command wrappers** for Godot, Blender and ffmpeg: `tools/dev/`.

## State on 2026-12-23

Phase 00 (repository audit) has written its deliverables and waits for its independent gate review.
**No game exists yet.** The repository holds the preserved original Godot project, a test harness with its
tests, a main scene that is an engineering boot placeholder, and a benchmark harness on a greybox corridor.
What is verified, with the exact commands and their output, is in
[`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md). What is blocked, unverified or open, and what
depends on the owner, on other hardware or on other people, is in [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md).

## Import, run, test and benchmark

Run every command from the repository root. The wrappers in `tools/dev/` change to the repository root and
start the pinned engine, Godot `4.8.stable.steam.6b1d9928d`; `tools/dev/README.md` lists them. Arguments after
`--` are read by the project's own scripts. A rendered run opens a window and needs an unlocked desktop. On a
fresh checkout, import first: the tests and the tools find their classes through the class cache that the
import writes.

| Purpose | Command | What a good run prints |
|---|---|---|
| **Import** the project | `tools/dev/import` | Exit code 0 and no `ERROR:`, `Parse Error:` or `SCRIPT ERROR:` line |
| **Test**: all automated tests | `tools/dev/run_tests` | Exit code 0 and the last line `TESTS_SUMMARY suites=<n> tests=<n> failed=0` |
| Test: one folder, one suite or one test | `tools/dev/run_tests -- --filter=tests/project` | The same, for the selected tests |
| **Run** the main scene headless for 120 frames | `tools/dev/godot --headless -- --smoke-frames=120` | Exit code 0 and one line that starts with `BOOT_OK` |
| Run the main scene in a 1920x1080 window for 120 frames | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | Exit code 0 and `BOOT_OK ... root=1920x1080` |
| Run the main scene and save a capture | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/<task-id>/<name>.png` | Exit code 0, `BOOT_OK ... capture_size=1920x1080` and the PNG file |
| **Benchmark**: one run on Forward+ and D3D12, the project configuration (5 s warm-up, 20 s measured) | `tools/dev/capture res://scenes/benchmark/benchmark.tscn --resolution 1920x1080 --disable-vsync -- --preset=representative --quality=high --run-kind=warm --label=<text> --out=res://development/autonomy/evidence/<task-id>/bench/<file>.json` | Exit code 0 and one line `BENCH_RESULT valid=true ...`; in the JSON result file `valid_render_measurement` is true |
| Benchmark: one result against a budget file | `tools/dev/godot --headless -s res://scripts/benchmark/tools/compare_results.gd -- --result=res://development/autonomy/evidence/<task-id>/bench/<file>.json --budget=res://resources/benchmark/budget_phase00_greybox_scene.json` | `BENCH_BUDGET_OK limits=17 breaches=0` and exit code 0; on a breach `BENCH_BUDGET_BREACH` and exit code 1 |

- **The main scene is an engineering placeholder:** not production UI, not the splash screen, no gameplay.
  Started without `--smoke-frames` it stays open ([`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md) section 7).
- **The benchmark is a measuring instrument on a greybox corridor.** A number from it is a number of that
  corridor on the machine that ran it. It says nothing about a game that does not exist yet. Uncapped runs
  with VSync off are for comparison only. One run is no reported configuration: the procedure, with the
  conditions, cold and warm runs, the other renderer candidates, the index tool and exported builds, is
  [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md).
- The last recorded results of these commands are the table "Final verification of Phase 00" in
  [`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md).

## Documents

The living documents of `MASTER_PROMPT.md` section 16 that exist (9 of 16, this file included):

| Document | What it holds |
|---|---|
| [`docs/DEVELOPMENT_STATUS.md`](docs/DEVELOPMENT_STATUS.md) | The current status, the verified commands with their results, the gate-readiness matrix, the task log |
| [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md) | Blocked, unverified and open items, and the external dependencies |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Directory layout, layers, systems and proposed interfaces (design only) |
| [`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) | Phases 00 to 10 with the deliverables and gates of the specification |
| [`docs/TESTING_GUIDE.md`](docs/TESTING_GUIDE.md) | The test harness, how to add a suite, the boot scene |
| [`docs/PERFORMANCE_BUDGETS.md`](docs/PERFORMANCE_BUDGETS.md) | The frame-time targets of the specification and the provisional scene budgets |
| [`docs/PERFORMANCE_REPORT.md`](docs/PERFORMANCE_REPORT.md) | Measurements. Entry 1 is the Phase 00 baseline of the greybox corridor |
| [`docs/ASSET_LICENSES.md`](docs/ASSET_LICENSES.md) | The licence register |

The seven other living documents are owned by later phases and do not exist yet.
[`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) section 3 names the owning phase of each.

Further documents of Phase 00:

| Document | What it holds |
|---|---|
| [`docs/plans/PHASE_00.md`](docs/plans/PHASE_00.md) | The plan of Phase 00 and its gate criteria |
| [`docs/REPOSITORY_AUDIT.md`](docs/REPOSITORY_AUDIT.md) | The audit of the engine, the tools, the original project and the repository |
| [`docs/TECHNICAL_PLAN.md`](docs/TECHNICAL_PLAN.md) | Assumptions, decisions, test strategy and risks |
| [`docs/RENDERER_DECISION.md`](docs/RENDERER_DECISION.md) | The renderer decision of Phase 00: Forward+ on D3D12 stays, and the comparison is repeated in Phase 01 |
| [`docs/BENCHMARKING.md`](docs/BENCHMARKING.md) | The benchmark harness and the repeatable benchmarking procedure |
| [`docs/VISUAL_REFERENCE_MAP.md`](docs/VISUAL_REFERENCE_MAP.md) | The approved references, screen by screen |
| [`docs/ART_ASSET_PLAN.md`](docs/ART_ASSET_PLAN.md) | The asset categories with their production approach and owning phase |
| [`development/autonomy/DECISIONS.md`](development/autonomy/DECISIONS.md) | The owner's decisions and the decisions the owner delegated |
