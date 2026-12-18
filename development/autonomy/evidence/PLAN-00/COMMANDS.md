# PLAN-00: commands and outcomes

Planning task `PLAN-00`, repository HEAD `6d8731e0f7e4b85aa9ce2c2bcc816de29d06909f` on `dev/fourward-autonomy`,
2026-12-18. Three sessions. All commands were run from the repository root, one per Bash call.

How to read this file:

- **Sessions 1 and 2** recorded each outcome in the handover (`development/autonomy/handovers/PLAN-00.md`) at the
  time. Their raw console output was not kept, except for the result files they produced, which are listed. The
  outcome column below is that record, not a re-run.
- **Session 3** outputs are copied from the tool results of that session.

`<probe>` = `res://development/autonomy/evidence/PLAN-00/probe_engine.gd` (a SceneTree script; evidence only).
`<scene>` = `res://development/autonomy/evidence/PLAN-00/probe_scene.tscn` (script `probe_scene.gd`; evidence only).

## Session 1 (facts for the plan)

| Command | Outcome | Result file |
|---|---|---|
| `tools/dev/godot --version` | `4.8.stable.steam.6b1d9928d` | |
| `tools/dev/import` | exit 0, no error lines; working tree not dirtied (run twice) | |
| `tools/dev/run_tests` | `tests/run_all.gd not present`, exit 0 | |
| `tools/dev/godot_docs` | API reference dumped to `.godot/engine_docs/doc/classes/` (signatures; descriptions empty) | git-ignored |
| `tools/dev/godot --help` | flags present: `--resolution`, `--disable-vsync`, `--max-fps`, `--fixed-fps`, `--rendering-method`, `--rendering-driver`, `--clear-shader-cache`, `--quit-after`, `--export-release`, `--export-debug`, `--export-pack`, `--check-only`, `--log-file`, `--scene`, `--gpu-profile` | |
| `tools/dev/godot --headless -s <probe> -- --label=headless` | exit 0. CPU `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, 12 logical cores, RAM 34289475584 bytes, Windows 10.0.19045; editor build (`is_debug_build` true); headless main loop about 6.9 ms per iteration; no adapter, render metrics zero | `probe_headless.json` |
| `tools/dev/capture <probe> --resolution 1920x1080 --disable-vsync -- --label=...` | exit 0. Banner `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`; driver `32.0.16.2147` (NVIDIA 621.47); 2 screens, current 2560x1440 at 165.08 Hz; window and capture 1920x1080; VSync mode 0; non-zero render CPU and GPU times | `probe_rendered_d3d12_forward_plus_windowed.json`, `.png` |
| the same with `--rendering-method mobile` | exit 0. Banner `D3D12 12_0 - Forward Mobile`; non-zero render times | `probe_rendered_d3d12_mobile_windowed.json`, `.png` |
| `tools/dev/godot --rendering-driver vulkan -s <probe> --resolution 1920x1080 --disable-vsync -- --label=...` | exit 0. Banner `Vulkan 1.4.357 - Forward+`; that run reported `window_focused=false`; non-zero render times | `probe_rendered_vulkan_forward_plus_windowed.json`, `.png` |
| `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s <probe> --resolution 1920x1080 --disable-vsync -- --label=...` | exit 0. Banner `OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility`; colours differ from the three RenderingDevice captures; non-zero render times | `probe_rendered_opengl3_compatibility_windowed.json`, `.png` |
| write `.gdignore` into this folder, then `tools/dev/import`, then the headless probe again | no `.uid` or `.import` sidecars generated in the folder; the script still ran from it and wrote its JSON | `.gdignore`, `probe_headless_gdignored.json` |
| `tools/dev/blender --version` | `Blender 5.3.0 (hash 02f0899d78e3)` | |
| `tools/dev/ffmpeg -version` | `ffmpeg version 9.0-full_build-www.gyan.dev` | |
| `git show --stat d8ccdcf` | the original project: `.editorconfig`, `.gitattributes`, `.gitignore`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `project.godot` | |
| `ls` of the Godot data folder outside the repository (export templates) | **DENIED** by the session's directory policy. Not worked around. Export-template presence is unverified | |

The exact probe arguments of the four rendered runs are stored in each JSON file's own argument record. The probes
measure a one-box scene: they prove the instrumentation path and are not benchmark results.

## Session 2 (command forms used in acceptance criteria)

| Command | Outcome | Result file |
|---|---|---|
| `tools/dev/godot --headless <scene> -- --smoke-frames=120` | exit 0. Output: the engine banner and `PROBE_SCENE_OK frames=120 display=headless driver=d3d12 method=forward_plus root=64x64 visible_rect=1152x1152 capture=not_requested`. No `ERROR:` or `WARNING:` line | |
| `tools/dev/capture <scene> --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/PLAN-00/probe_scene_1080p.png` | exit 0. Banner `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`; `PROBE_SCENE_OK ... display=Windows root=1920x1080 visible_rect=1152x648 capture=saved_1920x1080`; the PNG was opened and is a correct 1920x1080 image | `probe_scene_1080p.png` |
| `git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"` | 11 tracked files: `.editorconfig`, `.gitattributes`, `.gitignore`, `CLAUDE.md`, `README.md`, `docs/DEVELOPMENT_STATUS.md`, `icon.svg`, `icon.svg.import`, `new_script.gd`, `new_script.gd.uid`, `project.godot` | |
| Grep of `.godot/engine_docs/doc/classes/*.xml` | found: `Viewport.scaling_3d_scale`, `msaa_3d`, `screen_space_aa`, `use_taa`; `FileAccess.get_sha256` (static); `Engine.get_license_info`, `get_copyright_info`, `get_license_text`, `has_singleton`; `InputMap.get_actions`; `ClassDB.class_exists`; `OS.get_static_memory_usage`, `OS.get_cmdline_user_args` | |
| Read of `tools/fourward_autonomy/fwa/*.py`, `development/autonomy/config.json`, `DECISIONS.md` | constraints listed in `docs/plans/PHASE_00.md` section 3 | |

## Session 3 (final checks)

Files read to confirm the plan's references: `tools/fourward_autonomy/fwa/supervisor.py` (`apply_plan`, review
scheduling, gate context), `prompts.py`, `development/autonomy/config.json`, `DECISIONS.md` (D-011 to D-019),
`tasks.json` (`PLAN-00`, `GATE-00`), the pack's `MASTER_PROMPT.md`, `05`, `09`, `08` sections 3, 4, 5 and 7, `13`
sections 2 to 5, `11` sections C to F, `.gitignore`, `project.godot`, `new_script.gd`, `README.md`,
`docs/DEVELOPMENT_STATUS.md`, `tools/dev/capture`, `tools/dev/godot`, `tools/dev/run_tests`.

### `tools/dev/import`

Exit status 0. Output (terminal colour codes removed, nothing else changed):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
[   0% ] first_scan_filesystem | Scanning file structure...
[  16% ] first_scan_filesystem | Loading global class names...
[  33% ] first_scan_filesystem | Verifying GDExtensions...
[  50% ] first_scan_filesystem | Creating autoload scripts...
[  66% ] first_scan_filesystem | Initializing plugins...
[  83% ] first_scan_filesystem | Starting file scan...
[ DONE ] first_scan_filesystem

[   0% ] loading_editor_layout | Started Loading editor (5 steps)
[   0% ] loading_editor_layout | Loading editor layout...
[  16% ] loading_editor_layout | Loading docks...
[  33% ] loading_editor_layout | Reopening scenes...
[  50% ] loading_editor_layout | Loading central editor layout...
[  66% ] loading_editor_layout | Loading plugin window layout...
[  83% ] loading_editor_layout | Editor layout ready.
[ DONE ] loading_editor_layout
```

No `Parse Error:` or `SCRIPT ERROR:` text.

### `tools/dev/run_tests`

Exit status 0. Output:

```
tests/run_all.gd not present
```

### `git rev-parse HEAD`

```
6d8731e0f7e4b85aa9ce2c2bcc816de29d06909f
```

### `git status --short --untracked-files=all` (after the import)

```
 M development/autonomy/tasks.json
?? development/autonomy/HANDOVER.md
?? development/autonomy/RUN_LOG.jsonl
?? development/autonomy/evidence/PLAN-00/.gdignore
?? development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md
?? development/autonomy/evidence/PLAN-00/probe_engine.gd
?? development/autonomy/evidence/PLAN-00/probe_headless.json
?? development/autonomy/evidence/PLAN-00/probe_headless_gdignored.json
?? development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.json
?? development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.png
?? development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_mobile_windowed.json
?? development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_mobile_windowed.png
?? development/autonomy/evidence/PLAN-00/probe_rendered_opengl3_compatibility_windowed.json
?? development/autonomy/evidence/PLAN-00/probe_rendered_opengl3_compatibility_windowed.png
?? development/autonomy/evidence/PLAN-00/probe_rendered_vulkan_forward_plus_windowed.json
?? development/autonomy/evidence/PLAN-00/probe_rendered_vulkan_forward_plus_windowed.png
?? development/autonomy/evidence/PLAN-00/probe_scene.gd
?? development/autonomy/evidence/PLAN-00/probe_scene.tscn
?? development/autonomy/evidence/PLAN-00/probe_scene_1080p.png
?? development/autonomy/handovers/PLAN-00.md
?? development/autonomy/reports/DAILY-2026-12-18.md
?? docs/plans/PHASE_00.md
```

This listing was taken before `COMMANDS.md` itself was written. The planning task wrote only
`docs/plans/PHASE_00.md`, its handover and this evidence folder. `tasks.json`, `HANDOVER.md`, `RUN_LOG.jsonl` and
`reports/` are the supervisor's own ledger files. The import generated no `.import` or `.uid` file and changed no
project file.

### Privacy check of this planning task's files

Grep (case-insensitive) for user names, user-profile and application-data paths, e-mail domains, machine-name
patterns and library paths in `development/autonomy/evidence/PLAN-00/`, `docs/plans/PHASE_00.md` and the handover:
no matches.

## Not verified by this planning task

- Export-template presence (the listing was denied) and running an exported build.
- Git, Python and Claude Code versions and all remote facts: recorded by the Phase 00-A setup session; workers
  cannot run those commands.
- The probe result files were not re-generated in session 3.
