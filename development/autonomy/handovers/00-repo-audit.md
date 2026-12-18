# Handover: 00-repo-audit

_Session 1, 2026-12-18. Repository HEAD `324716bb2ca6ed1ff8e81e2d3da701077bce6a1a` on `dev/fourward-autonomy`.
Checkpoint written at the supervisor's 66 % context message._

## Goal

Phase 00 audit: `docs/REPOSITORY_AUDIT.md`, `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md`, updated
`docs/DEVELOPMENT_STATUS.md`, `.gdignore` hygiene, evidence in `development/autonomy/evidence/00-repo-audit/`
(`COMMANDS.md`, `engine_audit.gd`, `engine_audit.json`).

## State of the files

| File | State |
|---|---|
| `development/.gdignore`, `docs/.gdignore` | DONE (empty) |
| `evidence/00-repo-audit/engine_audit.gd` | DONE (final; do not edit without re-running it) |
| `evidence/00-repo-audit/engine_audit.json` | DONE (produced by the final script, `generated_utc` 2026-12-18T15:05:58) |
| `evidence/00-repo-audit/render_probe_{d3d12_forward_plus,d3d12_mobile,vulkan_forward_plus,opengl3_compatibility}.json` | DONE (extra evidence, same script with `--render-probe=<label>`) |
| `evidence/00-repo-audit/COMMANDS.md` | WRITTEN (sections 1 to 6 and 8). Section 7 "Final checks" is a placeholder: the final outputs must still be appended at the end of the file |
| `docs/REPOSITORY_AUDIT.md` | WRITTEN (complete, 11 sections). It cites KI-001 to KI-005 of `docs/KNOWN_ISSUES.md` and a Grep of `.gitattributes` for `lfs` that must still be run and logged |
| `docs/ASSET_LICENSES.md`, `docs/KNOWN_ISSUES.md` | **NOT WRITTEN YET** (next action) |
| `docs/DEVELOPMENT_STATUS.md` | **NOT UPDATED YET** (still the setup-session text) |

Known-issue ids already cited by the audit (keep them): KI-001 export templates, KI-002 running an exported build,
KI-003 lower-spec hardware, KI-004 agreement of a representative midrange PC, KI-005 Steam binding and real Steam
tests. Still to number: platform profilers, human playtests and the further items.

## Commands run in this session and their real outcomes

All from the repository root, one per Bash call, all exit 0.

1. `tools/dev/import`: engine banner, `first_scan_filesystem` and `loading_editor_layout` steps, both `[ DONE ]`; no
   `Parse Error:` or `SCRIPT ERROR:` text.
2. `git status --short --untracked-files=all` (after the import): ` M development/autonomy/HANDOVER.md`,
   ` M development/autonomy/RUN_LOG.jsonl`, ` M development/autonomy/tasks.json`, `?? development/.gdignore`,
   `?? docs/.gdignore`. No `*.import` or `*.uid` path.
3. `git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"`:
   **twelve** files (the plan expected eleven; `docs/plans/PHASE_00.md` was committed afterwards in `324716b`). Blob
   ids: `.editorconfig` f28239ba, `.gitattributes` 779a5a1f, `.gitignore` 2ea85996, `CLAUDE.md` ccc2dc23,
   `README.md` 3608e3e6, `docs/DEVELOPMENT_STATUS.md` a37563b4, `docs/plans/PHASE_00.md` fb4d1175, `icon.svg`
   c6bbb7d8, `icon.svg.import` fea0d53e, `new_script.gd` fae2c760, `new_script.gd.uid` bfc59b52, `project.godot`
   e0ce2068 (full 40-character ids: re-run the command, it is cheap).
4. `git log --oneline`: 324716b, 6d8731e, d064221, 2d47242, 4cb7009, d8ccdcf ("first commit").
5. `git show --stat --format="commit %H%nsubject: %s%ncommitter date: %cI" d8ccdcf`: commit
   `d8ccdcfaa642578f8cc2f638449565b7107e82b1`, 2026-12-18T11:44:08+02:00, eight files, 105 insertions
   (`.editorconfig` 4, `.gitattributes` 2, `.gitignore` 3, `icon.svg` 1, `icon.svg.import` 46, `new_script.gd` 11,
   `new_script.gd.uid` 1, `project.godot` 37). The `--format` is deliberate: the plain form prints the author's
   name and e-mail address, which may not be written to the public repository.
6. `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`:
   **no output** (preservation baseline intact).
7. `git diff --stat d8ccdcf HEAD -- .gitignore .gitattributes`: `.gitattributes | 25 +`, `.gitignore | 12 +`,
   2 files changed, 37 insertions. `git diff d8ccdcf HEAD -- .gitignore .gitattributes` shows additions only.
8. `git rev-parse HEAD`: `324716bb2ca6ed1ff8e81e2d3da701077bce6a1a`. `git rev-parse --abbrev-ref HEAD`:
   `dev/fourward-autonomy`.
9. `git log --oneline --decorate -6`: `324716b (HEAD -> dev/fourward-autonomy, origin/dev/fourward-autonomy)`,
   `d8ccdcf (origin/main, main)`. These are local refs; the remote was not queried.
10. `git ls-files -- .gitattributes "*/.gitattributes" .lfsconfig .gitmodules "*.import" "*.uid" "*.gdignore" ".gdignore"`:
    `.gitattributes`, `Fourward_Development_Pack_V5_3/.gdignore`, `development/autonomy/evidence/PLAN-00/.gdignore`,
    `icon.svg.import`, `new_script.gd.uid`. So: one attributes file, no `.lfsconfig`, no `.gitmodules`.
    `.gitattributes` has no `filter=lfs` line, so Git LFS is configured for no path.
11. `git ls-tree -r -l HEAD`: 128 entries (counted by hand: 12 + 44 pack + 35 development + 37 tools). Largest file: the pitch PDF, 8,070,139 bytes; largest PNG 2,897,777 bytes.
    Nothing is near the 25 MB cap (`config.json` `git.max_file_mb`). Pack: 24 PNG files and one PDF under
    `references/`.
12. `ls .git/hooks`: a `pre-push` file exists beside the `*.sample` files (the guard of decision D-004; its content
    was not read).
13. `tools/dev/godot --headless -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd` (final run):
    `ENGINE_AUDIT_OK file=res://development/autonomy/evidence/00-repo-audit/engine_audit.json version=4.8-stable (steam) debug_build=true jolt_built_in=true jolt_active=true steam_binding_present=false input_actions=94 project_input_actions=0 explicit_settings=10 license_components=104`.
    An earlier run of a first script version gave the same facts; the script then gained `jolt_active_at_runtime`
    and was re-run. Both runs must be mentioned in `COMMANDS.md`.
14. Rendered probes (all printed `RENDER_PROBE_OK`, window 1152x648, adapter NVIDIA GeForce RTX 3080 Ti, driver
    32.0.16.2147):
    - `tools/dev/capture res://development/autonomy/evidence/00-repo-audit/engine_audit.gd -- --render-probe=d3d12_forward_plus`
      banner `D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti`
    - `tools/dev/capture res://development/autonomy/evidence/00-repo-audit/engine_audit.gd --rendering-method mobile -- --render-probe=d3d12_mobile`
      banner `D3D12 12_0 - Forward Mobile - ...`
    - `tools/dev/godot --rendering-driver vulkan -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd -- --render-probe=vulkan_forward_plus`
      banner `Vulkan 1.4.357 - Forward+ - ...`
    - `tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd -- --render-probe=opengl3_compatibility`
      banner `OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti`
15. `tools/dev/godot --version`: `4.8.stable.steam.6b1d9928d`.
16. `tools/dev/blender --version`: `Blender 5.3.0 (hash 02f0899d78e3 built 2026-11-10 01:33:43)`, branch
    `blender-v5.3-release`, platform Windows, build type Release.
17. `tools/dev/ffmpeg -version` and `tools/dev/ffprobe -version`: `9.0-full_build-www.gyan.dev`, built with gcc
    16.1.0, configuration contains `--enable-gpl --enable-version3`. `tools/dev/ffmpeg -L`: GNU General Public
    License, "either version 3 of the License, or (at your option) any later version".
18. `tools/dev/godot --help`: "Option legend (this build = editor)";
    `--display-driver ... ["windows" ("vulkan", "d3d12", "opengl3", "opengl3_angle", "dummy"), "headless" ("dummy")]`;
    `--audio-driver ["WASAPI", "Dummy"]`; flags `--export-release`, `--export-debug`, `--export-pack` are editor-only.
    **Never copy the "Usage:" line: it prints the install path of the binary.**

## Facts in `engine_audit.json` (the documents must match these)

- Version: major 4, minor 8, patch 0, status `stable`, build `steam`, hash
  `6b1d9928daae3867beddb1110a99468b4b09cf34`, string `4.8-stable (steam)`; architecture `x86_64`.
- Build type: `is_debug_build` true; features `editor` true, `debug` true, `release` false, `template` false,
  `single` true (`double` false), `threads` true, `windows` true.
- OS: Windows, version `10.0.19045`, alias `10 (build 19045)`.
- Classes present: `ENetMultiplayerPeer`, `ENetConnection`, `SceneMultiplayer`, `MultiplayerSpawner`,
  `MultiplayerSynchronizer`, `WebSocketMultiplayerPeer`, `WebRTCMultiplayerPeer`, `GDExtension`. Absent:
  `CSharpScript`, `Steam`, `SteamMultiplayerPeer`. `Engine.has_singleton("Steam")` false; no class or singleton
  name contains "steam"; no `addons/`; zero loaded GDExtensions. Version build label `steam` is not a Steam API.
- MultiplayerPeer subclasses: ENet, WebRTC, WebSocket, Offline, `MultiplayerPeerExtension`. Default multiplayer
  interface `SceneMultiplayer`.
- Scripting: one script language; Script subclasses `GDScript`, `ScriptExtension`; extensions `gd`, `gdc`, `res`,
  `tres`.
- Physics: setting `Jolt Physics`; hint `DEFAULT,Jolt Physics,GodotPhysics3D,Dummy`; 32 settings under
  `physics/jolt_physics_3d/`; class `JoltPhysicsServer3D` exists; root world direct space state class
  `JoltPhysicsDirectSpaceState3D` (`jolt_active_at_runtime` true); 60 physics ticks per second.
- Renderer hints: method `forward_plus,mobile,gl_compatibility`; `driver.windows` `vulkan,d3d12`;
  `gl_compatibility/driver.windows` `opengl3,opengl3_angle`.
- Input map: 94 actions, all built-in `ui_*`; zero project-defined; no `[input]` section.
- `project.godot`: sections application, display, gui, input_devices, physics, rendering; ten explicit settings;
  `config_version` 5; main scene empty and not set; zero autoloads; viewport defaults 1152x648; VSync mode 1;
  max_fps 0.
- Directories `addons`, `assets`, `resources`, `scenes`, `scripts`, `tests`: all absent.
- SHA-256 of the six original files is recorded under `repository.original_files`.
- Licences: 104 components, 19 licence texts; `Godot Engine` = `Expat`; `Godot Engine logo` = `CC-BY-4.0`;
  `Jolt Physics` = `Expat`; `ENet` = `Expat`.

## Session 1 ended here (supervisor wrap-up at 80 % context): status partial

Not run in session 1: `tools/dev/run_tests`; the final `tools/dev/import`; the final `git status`; the privacy
Grep; the Grep of `.gitattributes` for `lfs`. `tools/dev/import` passed at the start of the session, before the
documents existed.

## Facts already gathered for the remaining documents (cite them, do not re-derive)

`docs/ASSET_LICENSES.md`:

- `icon.svg` (995 bytes, blob `c6bbb7d8`): created in `d8ccdcf` by the editor's new-project template; it draws the
  engine logo. The engine's own licence data lists the component `Godot Engine logo` as `CC-BY-4.0`. That the file
  is byte-identical to the engine's default icon is unverified offline. It is the project icon today, so it would
  ship; replace it with an original icon or attribute it, by a recorded decision (Phase 09 or 10).
- Reference images: 24 PNG files and the pitch PDF (blob ids and sizes in `COMMANDS.md` section 5). Supplied by the
  owner in the design pack. `REFERENCES.md` calls them concepts ("not in-engine screenshots") and says the crops
  "preserve the original generated scene pixels". The generating tool and its licence terms are not documented in
  the pack: licence UNVERIFIED. They do not ship (MASTER 1B: the concept art is a visual target, not a texture);
  the pack's `.gdignore` keeps them out of the import pipeline; they are publicly visible (D-003).
- Engine: component `Godot Engine` = `Expat` (the MIT licence; `engine_license_text_has_mit_grant` true); 104
  components and 19 licence texts in `engine_audit.json` `licenses` (list every component with its licence
  expression from that file). The runtime ships with the game through an export template; which components a
  template contains is unverified. Shipping the engine licence and third-party notices is a Phase 10 duty; the
  texts are available at run time from `Engine.get_license_text()`, `get_copyright_info()`, `get_license_info()`.
- Blender 5.3.0: development tool, never shipped. `--version` prints no licence, so its licence (GNU GPL according
  to its publisher) is unverified offline.
- ffmpeg and ffprobe 9.0: development tools, never shipped and never to be bundled. GNU GPL version 3 or later:
  verified by `tools/dev/ffmpeg -L` and by `--enable-gpl --enable-version3` in the configuration line.
- Also list: the supervisor (Python standard library only, D-001; not shipped) and the design-pack documents
  (owner's specification; not shipped). No add-on, font, audio file, model or texture exists in the repository.
- Rule for future assets: original or licensed only; provenance and licence recorded in `docs/ASSET_LICENSES.md`
  before use; the licence must allow redistribution in a public repository (D-003); workers download and buy
  nothing; nothing extracted from commercial games (MASTER sections 5, 13 and 15).

`docs/KNOWN_ISSUES.md` (each with impact, status BLOCKED / UNVERIFIED / OPEN, what unblocks it, owning phase):
KI-001 to KI-005 as above; KI-006 platform GPU/CPU profilers and the interactive Godot profiler (not usable
unattended; `--gpu-profile` console output is the only per-pass breakdown); KI-007 human playtests (external).
Further candidates from the audit's risk list: no approved way to start an exported build (owner item O-5); UI
base size 1152x648 against the 1920x1080 base of 08 section 3 (OPEN, task `00-technical-plan`); default icon
(OPEN); empty input map (OPEN, Phase 01); engine auto-update state (UNVERIFIED, owner item O-6); Git, Python and
Claude Code versions inherited (UNVERIFIED); large-file strategy without LFS (OPEN, owner item O-3); two
non-default settings without offline description (OPEN); network function checked by class presence only
(UNVERIFIED, Phase 05); Jolt determinism (UNVERIFIED); licensed fonts, voices and music cannot be obtained by
workers (BLOCKED, phases 09 and 10); licence of the reference images (UNVERIFIED).

`docs/DEVELOPMENT_STATUS.md`, stale statements to correct with evidence:

- "Last updated ... written by the setup session" (new date and task).
- "**Not armed.** Waiting for the owner's preflight and approval": the mission is armed and running (`DECISIONS.md`
  D-019; commit `6d8731e`; `development/autonomy/HANDOVER.md` says "mission: RUNNING"; this task was started by
  the supervisor).
- "Phases 00–10 (game): Not started": Phase 00 is in progress (`PLAN-00` finished, commit `324716b`,
  `docs/plans/PHASE_00.md`; this task); phases 01 to 10 are not started.
- "Export templates are not installed": reported by the setup session, not re-verified.
- "Steam auto-update is on; the owner preflight changes this": inherited; its present state is unverified.
- Tools: Blender 5.3.0 and ffmpeg 9.0 verified in this task; Git, Python and Claude Code inherited, not re-verified.
- Reference PC: OS version and GPU verified in this task; CPU from the planning probe; the Windows edition is
  inherited.
- "Visual capture needs an unlocked desktop": still true; four rendered probes worked in session 1.
- Add the "Phase 00 task log" table (columns: task id, date, what now exists, exact verification commands, result,
  evidence path, unverified items) with the row of `00-repo-audit`.

## Privacy rules for whoever continues

- `ls -la` prints the local account name in the owner column: never copy that output. Use plain `ls`.
- Do not write the remote URL, tool install paths or profile-relative paths into documents; refer to the keys of
  `development/autonomy/config.json` instead.
- The commit trailer in `config.json` contains an e-mail address: do not quote it.
- Do not quote copyright lines of the engine help or licence texts (they contain personal names).

## Open problems

None. No tool call was denied.

## Exact next action

1. Write `docs/ASSET_LICENSES.md` (icon, 24 reference PNGs and the PDF, the engine and its 104 third-party
   components from `engine_audit.json` `licenses`, Blender and ffmpeg as development tools; origin, licence, ships
   or not, verification status; the rule for future assets), then `docs/KNOWN_ISSUES.md` (ids above).
2. Update `docs/DEVELOPMENT_STATUS.md` (remove "Not armed" and "Phases 00–10: Not started", cite evidence: D-019,
   `development/autonomy/HANDOVER.md` "mission: RUNNING", commit `324716b`; add the "Phase 00 task log" table with
   this task's row).
3. Final checks: Grep `.gitattributes` for `lfs`; `tools/dev/import`; `tools/dev/run_tests`;
   `git status --short --untracked-files=all`; `git status --short`; a privacy Grep of the files written. Append
   those outputs at the end of `COMMANDS.md` (section 7 points there).
4. Update this handover and return the structured result.
