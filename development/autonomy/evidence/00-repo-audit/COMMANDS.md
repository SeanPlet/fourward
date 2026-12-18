# 00-repo-audit: commands and outcomes

Task `00-repo-audit`, session 1, 2026-12-18. Repository HEAD `324716bb2ca6ed1ff8e81e2d3da701077bce6a1a` on
`dev/fourward-autonomy`. Every command was run from the repository root, one per Bash call. The Bash tool reports a
non-zero exit status when there is one; it reported none in this session, so **every command below exited 0**.

How to read this file:

- Outputs are copied from the tool results. Terminal colour codes were removed; nothing else was changed.
- "Excerpt" means that only the quoted lines are reproduced; the rest of the output is described in words.
- Three outputs are deliberately not reproduced in full because the remote repository is public:
  `ls -la` (its owner column prints the local account name), the `Usage:` line of `tools/dev/godot --help` (it
  prints the install path of the engine binary) and the author line of `git show` (name and e-mail address).
- `<audit>` = `res://development/autonomy/evidence/00-repo-audit/engine_audit.gd` (a SceneTree script; evidence
  only, not game code).

## 1. Import exclusion (`.gdignore`) and import

First action of the session: the Write tool created two empty files, `development/.gdignore` and
`docs/.gdignore`.

### `tools/dev/import`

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

Exit 0. No `Parse Error:` and no `SCRIPT ERROR:` text.

### `git status --short --untracked-files=all` (directly after the import)

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
?? development/.gdignore
?? docs/.gdignore
```

No `*.import` and no `*.uid` path under `development/` or `docs/`. The three modified files are the supervisor's
own ledger files; this task did not write them.

## 2. Engine API reference checks

`.godot/engine_docs/` already existed (`ls .godot/engine_docs` printed `doc`, `modules`, `platform`), so
`tools/dev/godot_docs` was not run again. Every engine API used by `engine_audit.gd` was found with the Grep tool:

| API | File under `.godot/engine_docs/` |
|---|---|
| `Engine.get_version_info`, `get_architecture_name`, `get_license_info`, `get_license_text`, `get_copyright_info`, `has_singleton`, `get_singleton`, `get_singleton_list`, `get_script_language_count`, `get_script_language`, `is_editor_hint` | `doc/classes/Engine.xml` |
| `OS.is_debug_build`, `get_name`, `get_version`, `get_version_alias`, `get_distribution_name`, `has_feature`, `get_cmdline_user_args`, `get_video_adapter_driver_info` | `doc/classes/OS.xml` |
| `ClassDB.class_exists`, `can_instantiate`, `is_class_enabled`, `get_parent_class`, `get_class_list`, `get_inheriters_from_class` | `doc/classes/ClassDB.xml` |
| `InputMap.get_actions`, `action_get_events`, `action_get_deadzone`; `InputEvent.as_text` | `doc/classes/InputMap.xml`, `InputEvent.xml` |
| `ProjectSettings.get_setting`, `has_setting`; the setting names used | `doc/classes/ProjectSettings.xml` |
| `Object.get_property_list`, `get_class` | `doc/classes/Object.xml` |
| `ConfigFile.load`, `get_sections`, `get_section_keys`, `get_value` | `doc/classes/ConfigFile.xml` |
| `FileAccess.open`, `store_string`, `close`, `file_exists`, `get_size`, `get_sha256`, `get_open_error` | `doc/classes/FileAccess.xml` |
| `DirAccess.dir_exists_absolute` | `doc/classes/DirAccess.xml` |
| `JSON.stringify` | `doc/classes/JSON.xml` |
| `ResourceLoader.get_recognized_extensions_for_type` | `doc/classes/ResourceLoader.xml` |
| `GDExtensionManager.get_loaded_extensions` | `doc/classes/GDExtensionManager.xml` |
| `MultiplayerAPI.get_default_interface`; `SceneTree.get_multiplayer`, `quit`, `root` | `doc/classes/MultiplayerAPI.xml`, `SceneTree.xml` |
| `MainLoop._initialize`, `_process` | `doc/classes/MainLoop.xml` |
| `Viewport.world_3d`; `World3D.direct_space_state` | `doc/classes/Viewport.xml`, `World3D.xml` |
| `RenderingServer.get_current_rendering_driver_name`, `get_current_rendering_method`, `get_video_adapter_name`, `_vendor`, `_api_version`, `_type` | `doc/classes/RenderingServer.xml` |
| `DisplayServer.get_name`, `window_get_size`, `window_can_draw`; `Window.size` | `doc/classes/DisplayServer.xml`, `Window.xml` |
| `Time.get_datetime_string_from_system`; `String.sha256_text`, `begins_with`, `contains`, `containsn`, `split`, `trim_prefix`; `type_string`, `typeof`, `var_to_str`, `str`, `print`, `printerr` | `doc/classes/Time.xml`, `String.xml`, `@GlobalScope.xml` |

`ScriptLanguage.xml` lists no methods, so script languages are recorded only by count and by the `Script`
subclasses. `ls .godot/engine_docs/modules` printed the modules that have their own class reference:

```
csg
enet
fbx
gdscript
gltf
gridmap
interactive_music
mobile_vr
mp3
multiplayer
noise
ogg
openxr
text_server_adv
theora
tilemap
upnp
visual_shader
vorbis
webrtc
websocket
webxr
zip
```

There is no `mono` folder (consistent with `CSharpScript` being absent in the audit result).
`ls .godot/engine_docs/platform` printed `android`, `ios`, `linuxbsd`, `macos`, `visionos`, `web`, `windows`.

## 3. Engine audit

### `tools/dev/godot --headless -s res://development/autonomy/evidence/00-repo-audit/engine_audit.gd`

The script was run twice. The first run used a first version of the script and printed:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

ENGINE_AUDIT_OK file=res://development/autonomy/evidence/00-repo-audit/engine_audit.json version=4.8-stable (steam) debug_build=true jolt_built_in=true steam_binding_present=false input_actions=94 project_input_actions=0 explicit_settings=10 license_components=104
```

Its result showed that the direct space state of the root 3D world reports the class
`JoltPhysicsDirectSpaceState3D`. The script then gained one derived field, `physics.jolt_active_at_runtime`, and a
corrected explanation text, and was run again. **The second run produced the `engine_audit.json` that is stored**
(`audit.generated_utc` = `2026-12-18T15:05:58`):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

ENGINE_AUDIT_OK file=res://development/autonomy/evidence/00-repo-audit/engine_audit.json version=4.8-stable (steam) debug_build=true jolt_built_in=true jolt_active=true steam_binding_present=false input_actions=94 project_input_actions=0 explicit_settings=10 license_components=104
```

Exit 0 both times; no `ERROR:`, `WARNING:` or `SCRIPT ERROR:` line. The first run's JSON was read completely with
the Read tool; all other values were identical in kind (the file is overwritten by each run).

### Rendered probes (same script, `-- --render-probe=<label>`; each writes `render_probe_<label>.json`)

These re-check, in this session, that each renderer and driver combination starts on this PC. They need an
unlocked desktop; each opened a 1152x648 window for three frames.

`tools/dev/capture <audit> -- --render-probe=d3d12_forward_plus`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

RENDER_PROBE_OK file=res://development/autonomy/evidence/00-repo-audit/render_probe_d3d12_forward_plus.json display=Windows driver=d3d12 method=forward_plus adapter=NVIDIA GeForce RTX 3080 Ti api=12_0
```

`tools/dev/capture <audit> --rendering-method mobile -- --render-probe=d3d12_mobile`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward Mobile - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

RENDER_PROBE_OK file=res://development/autonomy/evidence/00-repo-audit/render_probe_d3d12_mobile.json display=Windows driver=d3d12 method=mobile adapter=NVIDIA GeForce RTX 3080 Ti api=12_0
```

`tools/dev/godot --rendering-driver vulkan -s <audit> -- --render-probe=vulkan_forward_plus`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

RENDER_PROBE_OK file=res://development/autonomy/evidence/00-repo-audit/render_probe_vulkan_forward_plus.json display=Windows driver=vulkan method=forward_plus adapter=NVIDIA GeForce RTX 3080 Ti api=1.4.357
```

`tools/dev/godot --rendering-driver opengl3 --rendering-method gl_compatibility -s <audit> -- --render-probe=opengl3_compatibility`

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
OpenGL API 3.3.0 NVIDIA 621.47 - Compatibility - Using Device: NVIDIA - NVIDIA GeForce RTX 3080 Ti

RENDER_PROBE_OK file=res://development/autonomy/evidence/00-repo-audit/render_probe_opengl3_compatibility.json display=Windows driver=opengl3 method=gl_compatibility adapter=NVIDIA GeForce RTX 3080 Ti api=3.3.0 NVIDIA 621.47
```

All four exited 0. The four JSON files were read: each has `window_can_draw` true, `root_size` [1152, 648] and
`adapter_driver_info` ["NVIDIA", "32.0.16.2147"]. The probes record which configuration starts; they measure
nothing and are not benchmark results.

## 4. Tool versions

### `tools/dev/godot --version`

```
4.8.stable.steam.6b1d9928d
```

### `tools/dev/godot --help` (excerpt)

The first lines are the engine banner and a copyright line; the `Usage:` line is not reproduced (install path).

```
Option legend (this build = editor):
  R  Available in editor builds, debug export templates and release export templates.
  D  Available in editor builds and debug export templates only.
  X  Only available in editor builds, and export templates compiled with `disable_path_overrides=false`.
  E  Only available in editor builds.
```

```
  --audio-driver <driver>            R  Audio driver ["WASAPI", "Dummy"].
  --display-driver <driver>          R  Display driver (and rendering driver) ["windows" ("vulkan", "d3d12", "opengl3", "opengl3_angle", "dummy"), "headless" ("dummy")].
  --rendering-method <renderer>      R  Renderer name. Requires driver support.
  --rendering-driver <driver>        R  Rendering driver (depends on display driver).
  --headless                         R  Enable headless mode (--display-driver headless --audio-driver Dummy). Useful for servers and with --script.
```

```
  -s, --script <script>              X  Run a script.
  --import                           E  Starts the editor, waits for any resources to be imported, and then quits.
  --export-release <preset> <path>   E  Export the project in release mode using the given preset and output path. The preset name should match one defined in "export_presets.cfg".
  --export-debug <preset> <path>     E  Export the project in debug mode using the given preset and output path. See --export-release description for other considerations.
  --export-pack <preset> <path>      E  Export the project data only using the given preset and output path. The <path> extension determines whether it will be in PCK or ZIP format.
  --doctool [path]                   E  Dump the engine API reference to the given <path> (defaults to current directory) in XML format, merging if existing files are found.
```

The output also lists `--resolution`, `--disable-vsync`, `--max-fps`, `--fixed-fps`, `--quit-after`, `--scene`,
`--log-file`, `--check-only`, `--gpu-profile` and `--clear-shader-cache`.

### `tools/dev/blender --version` (excerpt: the first eleven lines; the remaining lines are compiler flags)

```
Blender 5.3.0 (hash 02f0899d78e3 built 2026-11-10 01:33:43)
Blender 5.3.0
	build date: 2026-11-10
	build time: 01:33:43
	build commit date: 2026-11-09
	build commit time: 22:11
	build hash: 02f0899d78e3
	build branch: blender-v5.3-release
	build platform: Windows
	build type: Release
```

### `tools/dev/ffmpeg -version` (excerpt)

```
ffmpeg version 9.0-full_build-www.gyan.dev Copyright (c) 2000-2026 the FFmpeg developers
built with gcc 16.1.0 (Rev2, Built by MSYS2 project)
configuration: --enable-gpl --enable-version3 --enable-shared --disable-w32threads --disable-autodetect ...
libavutil      61.  1.100 / 61.  1.100
libavcodec     63.  1.100 / 63.  1.100
libavformat    63.  1.100 / 63.  1.100
libavdevice    63.  1.100 / 63.  1.100
libavfilter    12.  1.100 / 12.  1.100
libswscale     10.  1.100 / 10.  1.100
libswresample   7.  1.100 /  7.  1.100

Exiting with exit code 0
```

The `configuration:` line is shortened here (`...` replaces the long list of enabled libraries).
`tools/dev/ffprobe -version` printed `ffprobe version 9.0-full_build-www.gyan.dev` with the same configuration and
library versions.

### `tools/dev/ffmpeg -L`

```
ffmpeg is free software; you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation; either version 3 of the License, or
(at your option) any later version.

ffmpeg is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with ffmpeg.  If not, see <http://www.gnu.org/licenses/>.
```

## 5. Git inventory (read-only)

### `git rev-parse HEAD` and `git rev-parse --abbrev-ref HEAD`

```
324716bb2ca6ed1ff8e81e2d3da701077bce6a1a
```

```
dev/fourward-autonomy
```

### `git ls-files -s -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"`

```
100644 f28239ba52858394ae47b28ba1602bbd54baa833 0	.editorconfig
100644 779a5a1f9b3680138e5f27076aed765e390cafa4 0	.gitattributes
100644 2ea8599624b90aaf9caec9f26153e854a636b7c5 0	.gitignore
100644 ccc2dc23adcb06629c25c391c4755c4e3332bb41 0	CLAUDE.md
100644 3608e3e65bcd3021659f0d1b318b16871d5ea897 0	README.md
100644 a37563b4cb9390d3305e89502793e4303e5aaee0 0	docs/DEVELOPMENT_STATUS.md
100644 fb4d1175481f8181eec244dda2a13c6d3f5581d6 0	docs/plans/PHASE_00.md
100644 c6bbb7d820dd72528b71ac28bab9f45ec7613e6d 0	icon.svg
100644 fea0d53ee200877cd865d1e6346f9e21bd924be0 0	icon.svg.import
100644 fae2c760346b296c01abea02515f40fa0bcb4b82 0	new_script.gd
100644 bfc59b5237a7efe5657b70ad253001e0895d9a30 0	new_script.gd.uid
100644 e0ce20684c8b4aa30f7c1f015b502bf752079396 0	project.godot
```

Twelve files. The task description expected eleven: `docs/plans/PHASE_00.md` was committed afterwards, in
`324716b`.

### `git log --oneline`

```
324716b docs(plan): plan phase 00 repository audit
6d8731e docs(autonomy): record owner approval of scope, billing and end date
d064221 docs(autonomy): record phase 00-A supervisor and backup evidence
2d47242 fix(autonomy): harden worker prompts and editor check after real smoke
4cb7009 chore(autonomy): add supervisor, task ledger and design pack
d8ccdcf first commit
```

### `git log --oneline --decorate -6`

```
324716b (HEAD -> dev/fourward-autonomy, origin/dev/fourward-autonomy) docs(plan): plan phase 00 repository audit
6d8731e docs(autonomy): record owner approval of scope, billing and end date
d064221 docs(autonomy): record phase 00-A supervisor and backup evidence
2d47242 fix(autonomy): harden worker prompts and editor check after real smoke
4cb7009 chore(autonomy): add supervisor, task ledger and design pack
d8ccdcf (origin/main, main) first commit
```

The ref names are local refs, including local copies of remote refs. The remote itself was not queried.

### `git show --stat --format="commit %H%nsubject: %s%ncommitter date: %cI" d8ccdcf`

The task names `git show --stat d8ccdcf`. The `--format` argument was added so that the author's name and e-mail
address are not printed; the file statistics are the same.

```
commit d8ccdcfaa642578f8cc2f638449565b7107e82b1
subject: first commit
committer date: 2026-12-18T11:44:08+02:00

 .editorconfig     |  4 ++++
 .gitattributes    |  2 ++
 .gitignore        |  3 +++
 icon.svg          |  1 +
 icon.svg.import   | 46 ++++++++++++++++++++++++++++++++++++++++++++++
 new_script.gd     | 11 +++++++++++
 new_script.gd.uid |  1 +
 project.godot     | 37 +++++++++++++++++++++++++++++++++++++
 8 files changed, 105 insertions(+)
```

### `git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`

```
```

**No output** (the tool reported "completed with no output"), exit 0: the six files in the working tree are
identical to commit `d8ccdcf`.

### `git diff --stat d8ccdcf HEAD -- .gitignore .gitattributes`

```
 .gitattributes | 25 +++++++++++++++++++++++++
 .gitignore     | 12 ++++++++++++
 2 files changed, 37 insertions(+)
```

### `git diff d8ccdcf HEAD -- .gitignore .gitattributes`

```
diff --git a/.gitattributes b/.gitattributes
index 8ad74f7..779a5a1 100644
--- a/.gitattributes
+++ b/.gitattributes
@@ -1,2 +1,27 @@
 # Normalize EOL for all files that Git considers text files.
 * text=auto eol=lf
+
+# Windows scripts need CRLF. Binary assets must never be EOL-converted. Git's NUL-byte heuristic
+# misdetects some PDFs as text, which would corrupt them.
+*.cmd   text eol=crlf
+*.bat   text eol=crlf
+*.pdf   binary
+*.png   binary
+*.jpg   binary
+*.jpeg  binary
+*.webp  binary
+*.exr   binary
+*.hdr   binary
+*.ktx2  binary
+*.glb   binary
+*.blend binary
+*.wav   binary
+*.ogg   binary
+*.mp3   binary
+*.ttf   binary
+*.otf   binary
+*.zip   binary
+*.res   binary
+*.scn   binary
+*.mp4   binary
+*.ogv   binary
diff --git a/.gitignore b/.gitignore
index 0af181c..2ea8599 100644
--- a/.gitignore
+++ b/.gitignore
@@ -1,3 +1,15 @@
 # Godot 4+ specific ignores
 .godot/
 /android/
+
+# Fourward autonomy supervisor (runtime state, logs, locks, quarantine; never committed)
+development/autonomy/runtime/
+development/autonomy/state.json
+development/autonomy/*.bak
+__pycache__/
+*.pyc
+
+# Exported builds and local captures that are too large for the repository
+/exports/
+/builds/
+*.tmp
```

Additions only: no original line of either file was changed or removed.

### `git ls-files -- .gitattributes "*/.gitattributes" .lfsconfig .gitmodules "*.import" "*.uid" "*.gdignore" ".gdignore"`

```
.gitattributes
Fourward_Development_Pack_V5_3/.gdignore
development/autonomy/evidence/PLAN-00/.gdignore
icon.svg.import
new_script.gd.uid
```

One attributes file, no `.lfsconfig`, no `.gitmodules`. A Grep of `.gitattributes` for `lfs` (section 7) finds
nothing, so no path is routed through Git LFS.

### `git ls-tree -r -l HEAD` (excerpt)

The listing has 128 entries (counted by hand: 12 outside the pack, `tools/` and `development/`; 44 in the design
pack; 35 in `development/`; 37 in `tools/`). The 25 reference assets of the design pack, with blob id and size in
bytes:

```
100644 blob 5f614c2295ced2739e8aad77e0a8c240169a9814 2897777	Fourward_Development_Pack_V5_3/references/01_player_perspective.png
100644 blob 7fed38e16be24a077f8d9b63fdd5d60f05c5dc4f 2811255	Fourward_Development_Pack_V5_3/references/02_approved_visual_style_legacy.png
100644 blob 99cb23356aba88c4834eab17114d65ab50afe8dc 2260990	Fourward_Development_Pack_V5_3/references/03_daylight_railway.png
100644 blob b15a709420172d3d819ad3166b6ea6e456a1ab67 2358304	Fourward_Development_Pack_V5_3/references/04_neon_environment_legacy.png
100644 blob 892f0342c8c5f1ac9e290ac805335099b8585e57 2771432	Fourward_Development_Pack_V5_3/references/05_athlete_style_comparison.png
100644 blob 7635d7baee02d9244fba819d72927e3ebe01e05e 2563171	Fourward_Development_Pack_V5_3/references/06_athlete_style_comparison_alt.png
100644 blob 2a4e3e9993e0ee1711316cf046336e16a54ff869 2587424	Fourward_Development_Pack_V5_3/references/07_athlete_style_comparison_alt.png
100644 blob eeb8ff3ac5d82258c274b8a8443a066eee0b598c 2802513	Fourward_Development_Pack_V5_3/references/approved_pitch/13_streetwear_game_flow.png
100644 blob 23293b94f4c4b07766c36eb8e7578ef272da800c  679173	Fourward_Development_Pack_V5_3/references/approved_pitch/14_paddock.png
100644 blob c75e1534d25048bab0c452824e08c3656f3150e0  572263	Fourward_Development_Pack_V5_3/references/approved_pitch/15_athlete_selection.png
100644 blob 85c25539c289f0a0502c9d857cff9cbc50fbc056  729788	Fourward_Development_Pack_V5_3/references/approved_pitch/16_start_grid.png
100644 blob 3c31988e59d9fc4945a622444a7b10df455832c6  708363	Fourward_Development_Pack_V5_3/references/approved_pitch/17_live_race.png
100644 blob b3c06cc57063ce64945a218d232beb5945437038 8070139	Fourward_Development_Pack_V5_3/references/approved_pitch/Fourward_Visual_Sales_Pitch.pdf
100644 blob bdf94e9d654a4e068b6fcdca9d585462f17a441e  968697	Fourward_Development_Pack_V5_3/references/approved_pitch/page-01.png
100644 blob fe01ed0d1f05f1d2509dd5e4a96447f05ec81915  625087	Fourward_Development_Pack_V5_3/references/approved_pitch/page-02.png
100644 blob 1109c2c159fe579eadc03ebda8443ffd3fce149e  676006	Fourward_Development_Pack_V5_3/references/approved_pitch/page-03.png
100644 blob 8428b0ca353a8ee48576980124552868441c9c2f  567820	Fourward_Development_Pack_V5_3/references/approved_pitch/page-04.png
100644 blob acd10ca797fc21c236af811b578226979368bd55  730841	Fourward_Development_Pack_V5_3/references/approved_pitch/page-05.png
100644 blob 783fc789abbdefc5ab0909ae4012212bad0e8472  706392	Fourward_Development_Pack_V5_3/references/approved_pitch/page-06.png
100644 blob 363a0f0dc912dbe90ecf4e7a703d44724b212ad7  314248	Fourward_Development_Pack_V5_3/references/approved_pitch/page-07.png
100644 blob 3a87307cc0076bf025786b27b22bb30ddccc8e78  363454	Fourward_Development_Pack_V5_3/references/approved_pitch/page-08.png
100644 blob 8630bb6d4b5e1ea7a27db7b4366735a6e6a876ae  269834	Fourward_Development_Pack_V5_3/references/approved_pitch/page-09.png
100644 blob 51d5a1f583274c6fb66d1170c3b19e38c0a66fa3   95770	Fourward_Development_Pack_V5_3/references/approved_pitch/page-10.png
100644 blob 112c8eb84922cb08fc2213c372ea97aaafc4d7dc  272682	Fourward_Development_Pack_V5_3/references/approved_pitch/page-11.png
100644 blob 9d066832997b34ad6168903890f9ea092e9596f5  276648	Fourward_Development_Pack_V5_3/references/approved_pitch/page-12.png
```

The largest tracked file is the pitch PDF (8,070,139 bytes); the largest PNG is 2,897,777 bytes; the largest file
outside the pack is `development/autonomy/tasks.json` (147,866 bytes). All `tools/dev/*` wrappers except
`README.md` and `paths.sh` have mode `100755`; every other tracked file has mode `100644`.

### `ls .git/hooks`

```
applypatch-msg.sample
commit-msg.sample
fsmonitor-watchman.sample
post-update.sample
pre-applypatch.sample
pre-commit.sample
pre-merge-commit.sample
pre-push
pre-push.sample
pre-rebase.sample
pre-receive.sample
prepare-commit-msg.sample
push-to-checkout.sample
sendemail-validate.sample
update.sample
```

A `pre-push` hook is installed (decision D-004 describes it). Its content was not read.

## 6. Files read for the version-control and tooling facts

Read tool: `.gitignore`, `.gitattributes`, `.editorconfig`, `project.godot`, `icon.svg`, `icon.svg.import`,
`new_script.gd`, `new_script.gd.uid`, `README.md`, `docs/DEVELOPMENT_STATUS.md`, `docs/plans/PHASE_00.md`,
`development/autonomy/DECISIONS.md`, `PREFLIGHT.md`, `config.json`, `README.md`, `BLOCKERS.md`, `HANDOVER.md`,
`evidence/00A-supervisor/README.md`, `evidence/PLAN-00/COMMANDS.md`, `evidence/PLAN-00/TASK_DEFINITIONS.md`,
`evidence/PLAN-00/probe_engine.gd`, the `tools/dev/*` wrappers and `paths.sh`,
`tools/fourward_autonomy/fwa/checks.py`, part of `util.py`, and from the pack `MASTER_PROMPT.md`, `05`, `09`, `11`,
`12` and `REFERENCES.md`. `ls -la` of the repository root was also run for orientation (output not reproduced, see
the top of this file); it showed the same top-level entries as the listings above plus `.git` and `.godot`.

## 7. Final checks

See the end of this file (appended after the documents were written).

## 8. Not run, not verified

- `git remote`, `git config`, `git branch`, `git lfs` and any command that contacts the remote: not available to a
  worker. Remote URL, visibility, credentials, hooks' content, `push.default` and the Git, Git LFS, Python and
  Claude Code versions are inherited from Phase 00-A and were not re-verified.
- Export templates: not probed (the engine data folder is outside the repository). No export command was run.
- No exported build, no lower-spec machine, no Steam client or account, no platform profiler, no human playtest.
- `tools/dev/godot_docs` was not re-run: the reference dump of the planning sessions was reused.
