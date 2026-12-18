# Handover: PLAN-00 (Plan phase 00: Repository audit)

## Goal
Write `docs/plans/PHASE_00.md` and return `proposed_tasks` (3–12) that together satisfy GATE-00.

## State (session 3, 2026-12-18, supervisor checkpoint) — plan and task definitions DONE; checks and output remain
- DONE: `docs/plans/PHASE_00.md` is final (session 2 refinements plus the session 3 edits: header, 4.5
  `--gpu-profile`, 4.8 and the G5 row and R16 naming `PLAN-00`, 7.2 consequences, 7.4 cold-run rule, 7.7 evidence rules).
- DONE: `evidence/PLAN-00/TASK_DEFINITIONS.md` is final (first line `FINAL (session 3)`): the exact fields of the
  8 tasks. Copy it verbatim into `proposed_tasks`, expanding `P/` to `Fourward_Development_Pack_V5_3/`, `EV/` to
  `development/autonomy/evidence/00-<id_suffix>/`, and **[RULES]** to the quoted paragraph at the top of that file
  with the task id filled in.
- DONE: `evidence/PLAN-00/COMMANDS.md` (sessions 1–3; session 3 outputs verbatim).
- DONE (session 3 checks): `tools/dev/import` exit 0, no `Parse Error:`/`SCRIPT ERROR:`; `tools/dev/run_tests`
  printed `tests/run_all.gd not present`, exit 0; `git status --short --untracked-files=all` shows only
  `docs/plans/PHASE_00.md`, this handover and `evidence/PLAN-00/**` from this task (plus the supervisor's own ledger
  files); privacy grep of the plan, handover and evidence folder: no matches.
- LAST STEP: the structured output (status complete, 8 `proposed_tasks`). If a later session finds this task still
  open, nothing needs to be redone: return the structured output from `TASK_DEFINITIONS.md`.

Final order (linear prereq chain): repo-audit -> visual-reference-map -> technical-plan ->
executable-baseline -> benchmark-harness -> renderer-selection -> performance-baseline -> status-docs.
Major (independently reviewed): technical-plan, executable-baseline, benchmark-harness,
renderer-selection, performance-baseline. Non-major: repo-audit, visual-reference-map, status-docs.

### Session 3 decisions (after re-reading supervisor.py apply_plan, prompts.py, config.json, 05, 09, MASTER, 08 §3/4/7, 13 §2/3, 11 §C/D/F)
1. Keep 5 major / 3 non-major. A literal reading of G5 ("all phase tasks PASSED with independent review") cannot be
   met by any plan, because `PLAN-00` itself is a phase task that never gets a review (only `build` tasks that are
   major or O/S class do: supervisor.py `needs_review`). So status-docs must list EVERY phase task including
   `PLAN-00` with its verdict file or the rule that applies (D-008, D-012, 13 §2, 11 §F).
2. Cold runs only for headline configurations (task 6: each candidate x condition; task 7: each quality profile on
   the representative preset). Sweep points (layers, density, resolution) need >= 3 warm runs only. Plan 7.4 edited.
3. Task 5 also logs one short `--gpu-profile` run (profiling setup, G4).
4. `new_script.gd` (must stay byte-identical) has an unused `delta` parameter: no GDScript warning that it triggers
   may be raised to error level project-wide. Stated in tasks 3 and 4.
5. `project.godot` hand edits: insert new keys where the editor would write them (e.g. `run/main_scene` directly
   after `config/name`) so an editor save does not reorder; verify with `tools/dev/import` + `git diff`.
6. Workers must not use engine scripts to read or list anything outside the repository (privacy; the denied `ls`
   of the Godot data folder is not worked around). Export-template presence is answered only by the real export
   command in task 7.
7. Evidence lists use literal paths only for files a worker can always produce; capture sets use a `*` glob.
8. apply_plan facts: id = `00-<id_suffix>`; scope may not start with `development/autonomy` or `tools/` nor match
   protected paths; `project.godot` scope needs F class; spec_refs may not contain `10_FUTURE_BACKLOG`;
   every new task gets check `godot_tests`; first task's prereq defaults to `PLAN-00`.

## Remaining steps (exact next action first)
1. NEXT (only step left): return the structured output (task_id `PLAN-00`, status complete) with the 8
   `proposed_tasks` from `TASK_DEFINITIONS.md`. Commit header: `docs(plan): plan phase 00 repository audit`.

## Verified facts (sessions 1–3; exact commands, real outcomes)
| Command / file | Outcome |
|---|---|
| `tools/dev/godot --version` | `4.8.stable.steam.6b1d9928d` |
| `tools/dev/import` | exit 0, no errors; tree not dirtied (run twice in session 1) |
| `tools/dev/run_tests` | `tests/run_all.gd not present`, exit 0 |
| `tools/dev/godot_docs` | API XML dumped to `.godot/engine_docs/doc/classes/` (signatures only, descriptions empty) |
| `tools/dev/godot --help` | flags exist: `--resolution`, `--disable-vsync`, `--max-fps`, `--fixed-fps`, `--rendering-method`, `--rendering-driver`, `--clear-shader-cache`, `--quit-after`, `--export-release/-debug/-pack`, `--check-only`, `--log-file`, `--scene`, `--gpu-profile` |
| `tools/dev/godot --headless -s <probe> -- --label=headless` | OK. CPU `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, 12 logical cores, RAM 34289475584 B, Windows 10.0.19045. Headless loop ~6.9 ms/iteration (~145/s). Editor build: `is_debug_build=true` |
| `tools/dev/capture <probe> --resolution 1920x1080 --disable-vsync -- --label=...` | OK from a worker session. `D3D12 12_0 - Forward+ - NVIDIA GeForce RTX 3080 Ti`, driver `32.0.16.2147` (NVIDIA 621.47), 2 screens, current 2560x1440 @ 165.08 Hz, window and capture exactly 1920x1080, vsync mode 0 |
| same with `--rendering-method mobile` | OK (`D3D12 12_0 - Forward Mobile`) |
| `tools/dev/godot --rendering-driver vulkan -s <probe> ...` | OK (`Vulkan 1.4.357 - Forward+`); that run reported `window_focused=false` |
| `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s <probe> ...` | OK (`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility`); colours differ from the RD renderers |
| `tools/dev/godot --headless res://development/autonomy/evidence/PLAN-00/probe_scene.tscn -- --smoke-frames=120` | exit 0; only the banner and `PROBE_SCENE_OK frames=120 display=headless driver=d3d12 method=forward_plus root=64x64 visible_rect=1152x1152 capture=not_requested`; no ERROR/WARNING lines. Detect headless with `DisplayServer.get_name() == "headless"` |
| `tools/dev/capture res://development/autonomy/evidence/PLAN-00/probe_scene.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/PLAN-00/probe_scene_1080p.png` | exit 0; `PROBE_SCENE_OK ... display=Windows root=1920x1080 visible_rect=1152x648 capture=saved_1920x1080`; PNG opened and correct |
| `.gdignore` in a folder, then `tools/dev/import` | no `.uid` / `.import` sidecars there; scripts and scenes inside still run; FileAccess writes work |
| `git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"` | 11 tracked files: `.editorconfig .gitattributes .gitignore CLAUDE.md README.md docs/DEVELOPMENT_STATUS.md icon.svg icon.svg.import new_script.gd new_script.gd.uid project.godot` |
| `git show --stat d8ccdcf` | original project = `.editorconfig .gitattributes .gitignore icon.svg icon.svg.import new_script.gd new_script.gd.uid project.godot` |
| `project.godot` (read, session 3) | ten settings in sections application (config/name, config/features, config/icon), display (window/stretch/mode, window/stretch/aspect), gui, input_devices, physics, rendering (2). No main scene, input map, autoloads or window size |
| `.gitignore` (read, session 3) | ignores `.godot/`, `/android/`, autonomy runtime/state, `/exports/`, `/builds/`, `*.tmp`. `export_presets.cfg` is NOT ignored |
| `.godot/engine_docs/doc/classes/*.xml` (grep, session 2) | present: `Viewport.scaling_3d_scale`, `msaa_3d`, `screen_space_aa`, `use_taa`; `FileAccess.get_sha256` (static); `Engine.get_license_info/get_copyright_info/get_license_text/has_singleton`; `InputMap.get_actions`; `ClassDB.class_exists`; `OS.get_static_memory_usage`, `OS.get_cmdline_user_args` |
| pack counts (read, sessions 2–3) | 08 §4 table = 13 screens; 13 §3 matrix = 5 areas; 24 reference PNGs (7 in `references/`, 12 pages + 5 scene files in `references/approved_pitch/`) + the PDF; 01: base 12 m/s, cap 18 m/s, lane width 2.2 m |
| `tools/dev/blender --version`, `tools/dev/ffmpeg -version` | `Blender 5.3.0 (hash 02f0899d78e3)`; `ffmpeg version 9.0-full_build-www.gyan.dev` |
| `ls` of the Godot data folder outside the repository | **DENIED**. Export-template presence is UNVERIFIED; not worked around |

`Performance.TIME_PROCESS` is a per-second maximum, so frame-time distributions must come from per-frame
`Time.get_ticks_usec()` deltas. All four renderer probes returned non-zero render CPU and GPU times.

## Open problems
- Export templates unverified (listing denied). Exported-build benchmarking is attempt-and-record in task 7.
- Reference PC GPU (RTX 3080 Ti) is far above midrange; no lower-spec machine. Budgets stay provisional and the
  lower-spec measurement stays an external, unverified criterion (EXT1).
