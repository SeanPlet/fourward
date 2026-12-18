# Handover: PLAN-00 (Plan phase 00: Repository audit)

## Goal
Write `docs/plans/PHASE_00.md` and return `proposed_tasks` (3–12) that together satisfy GATE-00.

## State (session 1, 2026-12-18, periodic checkpoint after writing the plan)
All reading and probing is DONE. `docs/plans/PHASE_00.md` is WRITTEN (11 sections, 8 tasks).
Remaining: `evidence/PLAN-00/COMMANDS.md`, final import/test run, structured output with 8 proposed_tasks.
Do not re-read the specs or re-run the probes; the facts below are verified.

NOTE: the plan was finalised with 8 tasks, not the 9 listed further down. `test-harness` and `baseline-scene`
were merged into `executable-baseline`; `renderer-selection` stays separate from `performance-baseline`.
Final order: repo-audit -> visual-reference-map -> technical-plan -> executable-baseline -> benchmark-harness
-> renderer-selection -> performance-baseline -> status-docs (linear prereq chain). The authoritative task
definitions are in `docs/plans/PHASE_00.md` section 4 and section 7 (fixed paths and metric definitions).

### Done
- Read: MASTER_PROMPT, 01, 04, 05, 08, 09, 11, 12, 13, pack README/KICKOFF, CLAUDE.md, docs/DEVELOPMENT_STATUS.md,
  development/autonomy/{DECISIONS,PREFLIGHT,README}.md, config.json, tasks.json, tools/dev wrappers, and the
  supervisor's `apply_plan` / `complete_builder` / scope enforcement (tools/fourward_autonomy/fwa/supervisor.py).
- Evidence written to `development/autonomy/evidence/PLAN-00/`: `probe_engine.gd` (the probe), `probe_*.json`
  (5 results), `probe_*.png` (4 real 1920x1080 captures), `.gdignore`.
- NOT yet written: `docs/plans/PHASE_00.md`, `evidence/PLAN-00/COMMANDS.md` (command log), structured output.

### Verified facts (exact commands, real outcomes)
| Command | Outcome |
|---|---|
| `tools/dev/godot --version` | `4.8.stable.steam.6b1d9928d` |
| `tools/dev/import` | exit 0, no errors; tree not dirtied (run twice) |
| `tools/dev/run_tests` | `tests/run_all.gd not present`, exit 0 |
| `tools/dev/godot_docs` | API XML dumped to `.godot/engine_docs/` (signatures only, descriptions empty) |
| `tools/dev/godot --help` | CLI flags confirmed: `--resolution`, `--disable-vsync`, `--max-fps`, `--fixed-fps`, `--rendering-method`, `--rendering-driver`, `--clear-shader-cache`, `--quit-after`, `--export-release/-debug/-pack`, `--check-only`, `--log-file`, `--scene` |
| `tools/dev/godot --headless -s <probe> -- --label=headless` | OK. CPU `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, 12 logical cores, RAM 34289475584 B, Windows 10.0.19045. Headless main loop is throttled to ~6.9 ms/iteration (~145/s). Editor build: `is_debug_build=true`, features editor+debug |
| `tools/dev/capture <probe> --resolution 1920x1080 --disable-vsync -- --label=...` | OK from a worker session. `D3D12 12_0 - Forward+ - NVIDIA GeForce RTX 3080 Ti`, driver `32.0.16.2147` (NVIDIA 621.47), 2 screens, current 2560x1440 @ 165.08 Hz, window and capture exactly 1920x1080, vsync mode 0 |
| same with `--rendering-method mobile` | OK (`D3D12 12_0 - Forward Mobile`) |
| `tools/dev/godot --rendering-driver vulkan -s <probe> ...` | OK (`Vulkan 1.4.357 - Forward+`) |
| `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s <probe> ...` | OK (`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility`); output colours differ from the RD renderers |
| `.gdignore` in a folder, then `tools/dev/import` | no `.uid` / `.import` sidecars generated there; `-s` scripts still run from it and FileAccess writes work |
| `tools/dev/blender --version` | `Blender 5.3.0 (hash 02f0899d78e3)` |
| `tools/dev/ffmpeg -version` | `ffmpeg version 9.0-full_build-www.gyan.dev` |
| `git show --stat d8ccdcf` | original project = `.editorconfig .gitattributes .gitignore icon.svg icon.svg.import new_script.gd new_script.gd.uid project.godot` |
| `ls` of `%APPDATA%/Godot/export_templates` | **DENIED** (outside working directory). Export-template presence is UNVERIFIED; do not work around |

API verified present in 4.8 (from the docs dump and the probe returning data): `Performance` monitors
(TIME_FPS/PROCESS/PHYSICS_PROCESS, MEMORY_STATIC, OBJECT_NODE_COUNT, RENDER_TOTAL_{OBJECTS,PRIMITIVES,DRAW_CALLS}_IN_FRAME,
RENDER_{VIDEO,TEXTURE,BUFFER}_MEM_USED, PHYSICS_3D_*, PIPELINE_COMPILATIONS_*),
`RenderingServer.viewport_set_measure_render_time`, `viewport_get_measured_render_time_cpu/gpu`,
`get_frame_setup_time_cpu`, video adapter getters, `OS.get_video_adapter_driver_info`, `OS.get_memory_info`.
`Performance.TIME_PROCESS` is a per-second maximum (probe showed a startup value), so frame-time distributions must
come from per-frame `Time.get_ticks_usec()` deltas.

### Supervisor rules that shape the plan (from code)
- Task id = `00-<slug(id_suffix)>`; evidence paths listed in a task MUST exist or the task fails `missing-evidence`.
- Scope globs may not start with `development/autonomy` or `tools/`, nor match protected paths.
- Scopes matching `project.godot`, `**/core/**`, `**/sim/**`, `**/net/**`, `**/*.gdshader`, `**/shaders/**` need F-class.
- Every plan task gets checks godot_import + godot_tests; output containing `Parse Error:` or `SCRIPT ERROR:` fails.
  godot_tests timeout is 1800 s.
- `major: true` or class O/S => independent Fable review. Changes outside scope are quarantined => failure.
- Workers can only run tools/dev wrappers, so an exported `.exe` cannot be launched by a worker (exported-build
  benchmark must be recorded as blocked, never faked, never worked around via OS.execute/create_process).

### Planned decomposition (9 tasks, dependency order)
1. `repo-audit` (F0) docs/REPOSITORY_AUDIT.md + docs/ASSET_LICENSES.md; preservation baseline `d8ccdcf`.
2. `technical-plan` (F0, major) docs/TECHNICAL_PLAN.md, ARCHITECTURE.md, DEVELOPMENT_ROADMAP.md.
3. `test-harness` (F0, major) tests/run_all.gd + harness + self-tests; docs/TESTING_GUIDE.md.
4. `baseline-scene` (F0, major) minimal main scene, `project.godot` main_scene, `.gdignore` hygiene, headless + rendered runs.
5. `visual-reference-map` (F2) docs/VISUAL_REFERENCE_MAP.md + docs/ART_ASSET_PLAN.md (08 section 7 Phase 00 duty).
6. `benchmark-harness` (F2, major) metrics library + runner + layered greybox stress corridor + tests.
7. `renderer-selection` (F2, major) measured renderer comparison, docs/RENDERER_DECISION.md.
8. `performance-baseline` (F2, major) docs/PERFORMANCE_BUDGETS.md + first docs/PERFORMANCE_REPORT.md entry; export attempt.
9. `status-docs` (F0) docs/DEVELOPMENT_STATUS.md, KNOWN_ISSUES.md, README.md gate-readiness update.

## SESSION 1 ENDED AT THE SUPERVISOR'S CONTEXT WRAP-UP (83%) — status returned: partial
Everything needed to finish is on disk. A fresh session needs only these three files (do NOT re-read the pack,
the supervisor code or re-run probes):
1. `development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md` — exact fields for all 8 proposed tasks
   (class, major, prereqs, scope, spec refs, acceptance, evidence). Copy them into `proposed_tasks`.
2. `docs/plans/PHASE_00.md` — the finished plan (sections 2 and 7 supply facts/conventions for task descriptions).
3. This handover.

## Next action (exact)
1. DONE: `docs/plans/PHASE_00.md`. DONE: `evidence/PLAN-00/TASK_DEFINITIONS.md`.
2. Write `development/autonomy/evidence/PLAN-00/COMMANDS.md` (copy the "Verified facts" table of this handover).
3. Run `tools/dev/import`, then `tools/dev/run_tests`; then `git status --short --untracked-files=all`
   (expected new files: only under docs/plans/, development/autonomy/handovers/, development/autonomy/evidence/PLAN-00/).
4. Return the structured output (task_id `PLAN-00`, status complete) with the 8 `proposed_tasks`
   (id_suffixes: repo-audit, visual-reference-map, technical-plan, executable-baseline, benchmark-harness,
   renderer-selection, performance-baseline, status-docs). Evidence paths in each task must be exact
   `development/autonomy/evidence/00-<suffix>/...` files that the description tells the worker to create.

## Open problems
- Export templates unverified (listing denied). Plan treats exported-build benchmarking as attempt-and-record.
- Reference PC GPU (RTX 3080 Ti) is far above midrange; no lower-spec machine. Budgets must stay provisional and
  the lower-spec measurement stays an external, unverified criterion.
