# Handover: PLAN-00 (Plan phase 00: Repository audit)

## Goal
Write `docs/plans/PHASE_00.md` and return `proposed_tasks` (3–12) that together satisfy GATE-00.

## State (session 2, 2026-12-18) — IN PROGRESS: refining plan, then final checks and structured output
Session 1 wrote the plan (8 tasks) and `evidence/PLAN-00/TASK_DEFINITIONS.md`. Session 2 re-verified the
facts the task descriptions depend on and found refinements (list below). Authoritative definitions:
`docs/plans/PHASE_00.md` (sections 4 and 7) and `evidence/PLAN-00/TASK_DEFINITIONS.md`.

Final order (linear prereq chain): repo-audit -> visual-reference-map -> technical-plan ->
executable-baseline -> benchmark-harness -> renderer-selection -> performance-baseline -> status-docs.
Major (independently reviewed): technical-plan, executable-baseline, benchmark-harness,
renderer-selection, performance-baseline. Non-major: repo-audit, visual-reference-map, status-docs.

### Session 2 verified facts (exact commands, real outcomes)
| Command / file | Outcome |
|---|---|
| `tools/dev/godot --headless res://development/autonomy/evidence/PLAN-00/probe_scene.tscn -- --smoke-frames=120` | exit 0; output is only the engine banner and `PROBE_SCENE_OK frames=120 display=headless driver=d3d12 method=forward_plus root=64x64 visible_rect=1152x1152 capture=not_requested`. No ERROR/WARNING lines. Headless still reports driver `d3d12` / method `forward_plus`, so headless must be detected with `DisplayServer.get_name() == "headless"` |
| `tools/dev/capture res://development/autonomy/evidence/PLAN-00/probe_scene.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/PLAN-00/probe_scene_1080p.png` | exit 0; banner `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`; `PROBE_SCENE_OK ... display=Windows root=1920x1080 visible_rect=1152x648 capture=saved_1920x1080`. PNG opened: correct 1920x1080 image. Scene targets (not only `-s` scripts) work through both wrappers; a scene and its script load from a `.gdignore`d folder |
| `git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"` | 11 tracked files: `.editorconfig .gitattributes .gitignore CLAUDE.md README.md docs/DEVELOPMENT_STATUS.md icon.svg icon.svg.import new_script.gd new_script.gd.uid project.godot`. Root `README.md` EXISTS (setup session) |
| `project.godot` (read) | ten settings: `application/config/name="Fourward"`, `config/features=PackedStringArray("4.8", "Forward Plus")`, `config/icon="res://icon.svg"`, `display/window/stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `gui/common/auto_focus_strategy=1`, `input_devices/joypads/ignore_joypad_on_unfocused_application=true`, `physics/3d/physics_engine="Jolt Physics"`, `rendering/rendering_device/driver.windows="d3d12"`, `rendering/lights_and_shadows/multi_bounce_occlusion/enabled=true`. No window size settings (canvas base is the engine default 1152x648) |
| `.godot/engine_docs/doc/classes/*.xml` (grep) | present: `Viewport.scaling_3d_scale`, `msaa_3d`, `screen_space_aa`, `use_taa`; `FileAccess.get_sha256` (static); `Engine.get_license_info/get_copyright_info/get_license_text/has_singleton`; `InputMap.get_actions`; `ClassDB.class_exists`; `OS.get_static_memory_usage`, `OS.get_cmdline_user_args` |
| supervisor code (read) | evidence entries containing `*` are not existence-checked; literal ones must exist. Checks run import then tests, with no user args, stdout+stderr scanned for `Parse Error:` / `SCRIPT ERROR:`. Worker Bash allow-list: tools/dev wrappers (incl. `ffprobe`), `git status/diff/log/show/ls-files/ls-tree/rev-parse/cat-file`, `ls`. `git remote` is denied |
| `development/autonomy/DECISIONS.md` | D-003: the GitHub remote is PUBLIC by owner decision (so evidence must hold no personal data, user names, user-profile paths, machine ids); D-008/D-012: only major (and O/S) builds get their own review; D-017 `.gitattributes` forces LF (`* text=auto eol=lf`) |
| pack counts (read) | 08 section 4 table = 13 screens; 13 section 3 matrix = 5 areas; 24 reference PNGs (7 legacy + 12 pages + 5 scene files) + the PDF; 01: base speed 12 m/s, cap 18 m/s, lane width 2.2 m |

### Session 2 refinements to apply (plan + task definitions)
1. Harness interface (task 5): add `--quality=`, `--render-scale=`, `--run-kind=cold|warm`; compact stdout line; composition
   record (materials, lights, particles, colliders); start-up record; aggregation tool that writes `INDEX.md`.
2. Renderer task (6): materiality rule fixed in the plan before measuring (judged against the 8.33 ms budget, not
   relative % of sub-millisecond numbers); add a render-scale 2.0 proxy condition; a candidate that cannot start is recorded.
3. Baseline task (7): budget derivation method stated; `project.godot` in scope only so the worker can undo an engine
   rewrite (criterion: `git diff HEAD -- project.godot` empty); `docs/TECHNICAL_PLAN.md` in scope for register appends.
4. Technical plan (3): add decisions for reference-hardware selection, base UI resolution (1152x648 default vs 08's
   1920x1080 base), simulation tick rate.
5. Status docs (8): gate matrix lists each task's review verdict file, or cites D-008/D-012 for non-major tasks (G5).
6. Privacy rule for all evidence (public remote).

## Remaining steps (exact)
1. Apply refinements 1–6 to `docs/plans/PHASE_00.md` and rewrite `evidence/PLAN-00/TASK_DEFINITIONS.md` to match.
2. Write `development/autonomy/evidence/PLAN-00/COMMANDS.md` (session 1 table from git history of this file is
   reproduced in the plan section 2; add the session 2 table above).
3. Run `tools/dev/import`, then `tools/dev/run_tests`, then `git status --short --untracked-files=all`
   (expected new files only under docs/plans/, development/autonomy/handovers/, development/autonomy/evidence/PLAN-00/).
4. Return the structured output (task_id `PLAN-00`, status complete) with the 8 `proposed_tasks`. Evidence paths per
   task must be exact `development/autonomy/evidence/00-<suffix>/...` files that the description tells the worker to create.

## Session 1 verified facts (kept)
| Command | Outcome |
|---|---|
| `tools/dev/godot --version` | `4.8.stable.steam.6b1d9928d` |
| `tools/dev/import` | exit 0, no errors; tree not dirtied (run twice) |
| `tools/dev/run_tests` | `tests/run_all.gd not present`, exit 0 |
| `tools/dev/godot_docs` | API XML dumped to `.godot/engine_docs/` (signatures only, descriptions empty) |
| `tools/dev/godot --help` | CLI flags confirmed: `--resolution`, `--disable-vsync`, `--max-fps`, `--fixed-fps`, `--rendering-method`, `--rendering-driver`, `--clear-shader-cache`, `--quit-after`, `--export-release/-debug/-pack`, `--check-only`, `--log-file`, `--scene`, `--gpu-profile` |
| `tools/dev/godot --headless -s <probe> -- --label=headless` | OK. CPU `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, 12 logical cores, RAM 34289475584 B, Windows 10.0.19045. Headless main loop is throttled to ~6.9 ms/iteration (~145/s). Editor build: `is_debug_build=true`, features editor+debug |
| `tools/dev/capture <probe> --resolution 1920x1080 --disable-vsync -- --label=...` | OK from a worker session. `D3D12 12_0 - Forward+ - NVIDIA GeForce RTX 3080 Ti`, driver `32.0.16.2147` (NVIDIA 621.47), 2 screens, current 2560x1440 @ 165.08 Hz, window and capture exactly 1920x1080, vsync mode 0 |
| same with `--rendering-method mobile` | OK (`D3D12 12_0 - Forward Mobile`) |
| `tools/dev/godot --rendering-driver vulkan -s <probe> ...` | OK (`Vulkan 1.4.357 - Forward+`); that run reported `window_focused=false` |
| `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s <probe> ...` | OK (`OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility`); output colours differ from the RD renderers |
| `.gdignore` in a folder, then `tools/dev/import` | no `.uid` / `.import` sidecars generated there; `-s` scripts still run from it and FileAccess writes work |
| `tools/dev/blender --version` | `Blender 5.3.0 (hash 02f0899d78e3)` |
| `tools/dev/ffmpeg -version` | `ffmpeg version 9.0-full_build-www.gyan.dev` |
| `git show --stat d8ccdcf` | original project = `.editorconfig .gitattributes .gitignore icon.svg icon.svg.import new_script.gd new_script.gd.uid project.godot` |
| `ls` of `%APPDATA%/Godot/export_templates` | **DENIED** (outside working directory). Export-template presence is UNVERIFIED; do not work around |

All four renderer probes returned non-zero render CPU and GPU times. `Performance.TIME_PROCESS` is a per-second
maximum, so frame-time distributions must come from per-frame `Time.get_ticks_usec()` deltas.

## Open problems
- Export templates unverified (listing denied). Plan treats exported-build benchmarking as attempt-and-record.
- Reference PC GPU (RTX 3080 Ti) is far above midrange; no lower-spec machine. Budgets must stay provisional and
  the lower-spec measurement stays an external, unverified criterion.
