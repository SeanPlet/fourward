# 00-repo-audit: commands and outcomes

Task `00-repo-audit`, sessions 1 to 3, 2026-12-18. Repository HEAD `324716bb2ca6ed1ff8e81e2d3da701077bce6a1a` on
`dev/fourward-autonomy` in all three sessions. Every command was run from the repository root, one per Bash call.
Sections 1 to 6 and 8 were written by session 1. Section 7 was written by session 3 from commands that session 3
ran itself. The Bash tool reports a non-zero exit status when there is one. Session 1 recorded that it reported
none, and it reported none in session 3, so **every command below exited 0**.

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

## 7. Sessions 2 and 3: licence inventory, cross-checks and final checks

Session 2 wrote `docs/ASSET_LICENSES.md` and `docs/KNOWN_ISSUES.md` and updated `docs/DEVELOPMENT_STATUS.md`. It
was stopped by a usage limit before it could log its commands; its handover lists them without their outputs.
Session 3 ran each of those commands again. **Every output in this section is a session-3 output.**

### 7.1 State at the start of session 3

`git status --short --untracked-files=all`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/.gdignore
?? development/autonomy/evidence/00-repo-audit/COMMANDS.md
?? development/autonomy/evidence/00-repo-audit/engine_audit.gd
?? development/autonomy/evidence/00-repo-audit/engine_audit.json
?? development/autonomy/evidence/00-repo-audit/render_probe_d3d12_forward_plus.json
?? development/autonomy/evidence/00-repo-audit/render_probe_d3d12_mobile.json
?? development/autonomy/evidence/00-repo-audit/render_probe_opengl3_compatibility.json
?? development/autonomy/evidence/00-repo-audit/render_probe_vulkan_forward_plus.json
?? development/autonomy/handovers/00-repo-audit.md
?? docs/.gdignore
?? docs/ASSET_LICENSES.md
?? docs/KNOWN_ISSUES.md
?? docs/REPOSITORY_AUDIT.md
```

No `*.import` or `*.uid` path. The first three modified files are the supervisor's own ledger files.

`ls -g -o --time-style=full-iso development/autonomy/evidence/00-repo-audit/engine_audit.gd development/autonomy/evidence/00-repo-audit/engine_audit.json`
(`-g -o` leave out the owner and group columns)

```
-rw-r--r-- 1 24824 2026-12-18 17:05:54.790748500 +0200 development/autonomy/evidence/00-repo-audit/engine_audit.gd
-rw-r--r-- 1 52443 2026-12-18 17:05:58.753283000 +0200 development/autonomy/evidence/00-repo-audit/engine_audit.json
```

The stored result was written four seconds after the last change of the script, and its time is the
`audit.generated_utc` value `2026-12-18T15:05:58` (UTC). The stored `engine_audit.json` is therefore the output of
the stored `engine_audit.gd`. Neither file was changed in session 2 or 3, and the script was not run again.

`ls -s development/.gdignore docs/.gdignore Fourward_Development_Pack_V5_3/.gdignore`

```
0 Fourward_Development_Pack_V5_3/.gdignore
0 development/.gdignore
0 docs/.gdignore
```

All three marker files are empty.

### 7.2 Asset and licence inventory

`git ls-files -- "*.png" "*.jpg" "*.jpeg" "*.webp" "*.svg" "*.pdf" "*.ttf" "*.otf" "*.woff" "*.woff2" "*.wav" "*.ogg" "*.mp3" "*.flac" "*.glb" "*.gltf" "*.bin" "*.fbx" "*.blend" "*.tscn" "*.scn" "*.tres" "*.res" "*.gdshader" "*.mp4" "*.ogv" "*.zip" "*.exe" "*.dll" "*.pck" "*.ico" "*.exr" "*.hdr"`
(33 file-name patterns)

```
Fourward_Development_Pack_V5_3/references/01_player_perspective.png
Fourward_Development_Pack_V5_3/references/02_approved_visual_style_legacy.png
Fourward_Development_Pack_V5_3/references/03_daylight_railway.png
Fourward_Development_Pack_V5_3/references/04_neon_environment_legacy.png
Fourward_Development_Pack_V5_3/references/05_athlete_style_comparison.png
Fourward_Development_Pack_V5_3/references/06_athlete_style_comparison_alt.png
Fourward_Development_Pack_V5_3/references/07_athlete_style_comparison_alt.png
Fourward_Development_Pack_V5_3/references/approved_pitch/13_streetwear_game_flow.png
Fourward_Development_Pack_V5_3/references/approved_pitch/14_paddock.png
Fourward_Development_Pack_V5_3/references/approved_pitch/15_athlete_selection.png
Fourward_Development_Pack_V5_3/references/approved_pitch/16_start_grid.png
Fourward_Development_Pack_V5_3/references/approved_pitch/17_live_race.png
Fourward_Development_Pack_V5_3/references/approved_pitch/Fourward_Visual_Sales_Pitch.pdf
Fourward_Development_Pack_V5_3/references/approved_pitch/page-01.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-02.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-03.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-04.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-05.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-06.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-07.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-08.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-09.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-10.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-11.png
Fourward_Development_Pack_V5_3/references/approved_pitch/page-12.png
development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.png
development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_mobile_windowed.png
development/autonomy/evidence/PLAN-00/probe_rendered_opengl3_compatibility_windowed.png
development/autonomy/evidence/PLAN-00/probe_rendered_vulkan_forward_plus_windowed.png
development/autonomy/evidence/PLAN-00/probe_scene.tscn
development/autonomy/evidence/PLAN-00/probe_scene_1080p.png
icon.svg
```

32 files: 24 PNG and the PDF in the design pack, five PNG and one scene of the planning task, and `icon.svg`.
There is no font, audio file, model, shader, archive or executable.

`git ls-files -- "*LICENSE*" "*LICENCE*" "*COPYING*" "*NOTICE*" "*COPYRIGHT*" "*license*" "*licence*" "*copying*" "*notice*" "*copyright*"`

```
```

**No output** (the tool reported "completed with no output"), exit 0: no licence or notice file is tracked.

File counts. `4b825dc642cb6eb9a060e54bf8d69288fbee4904` is Git's empty tree, so each command counts the files
tracked at HEAD under the given path.

`git diff --shortstat 4b825dc642cb6eb9a060e54bf8d69288fbee4904 HEAD`

```
 128 files changed, 14026 insertions(+)
```

`git diff --shortstat 4b825dc642cb6eb9a060e54bf8d69288fbee4904 HEAD -- tools`

```
 37 files changed, 6730 insertions(+)
```

`git diff --shortstat 4b825dc642cb6eb9a060e54bf8d69288fbee4904 HEAD -- development`

```
 35 files changed, 5512 insertions(+)
```

`git diff --shortstat 4b825dc642cb6eb9a060e54bf8d69288fbee4904 HEAD -- Fourward_Development_Pack_V5_3`

```
 44 files changed, 1060 insertions(+)
```

`git diff --shortstat 4b825dc642cb6eb9a060e54bf8d69288fbee4904 HEAD -- . ":(exclude)Fourward_Development_Pack_V5_3" ":(exclude)tools" ":(exclude)development"`

```
 12 files changed, 724 insertions(+)
```

128 = 37 + 35 + 44 + 12. This confirms the counts that section 5 made by hand.

`ls Fourward_Development_Pack_V5_3`

```
01_FLOW_AND_MOVEMENT.md
02_UPGRADE_CATALOG.md
03_METRO_MADNESS.md
04_MULTIPLAYER_AND_MATCH_FLOW.md
05_IMPLEMENTATION_PHASES.md
06_BALANCE_AND_PLAYTEST.md
07_SPORTS_WORLD_AND_BROADCAST.md
08_APPROVED_ART_AND_UI.md
09_PERFORMANCE_AND_ENVIRONMENT.md
10_FUTURE_BACKLOG.md
11_AUTONOMOUS_DEVELOPMENT.md
12_GIT_BACKUP_AND_COMMITS.md
13_AUTONOMOUS_QUALITY_AND_VISUAL_REVIEW.md
CHANGELOG.md
CLAUDE_KICKOFF.md
MASTER_PROMPT.md
README.md
REFERENCES.md
references
```

18 documents; with the `.gdignore` marker, the 24 PNG and the PDF that makes the 44 tracked files of the pack.

`git ls-tree -r -l HEAD -- development/autonomy/evidence/PLAN-00 icon.svg`

```
100644 blob e69de29bb2d1d6434b8b29ae775ad8c2e48c5391       0	development/autonomy/evidence/PLAN-00/.gdignore
100644 blob 18a015e3a793f9d21c50436c6982cc09c295c025   10058	development/autonomy/evidence/PLAN-00/COMMANDS.md
100644 blob 96c54c6b733f39baea387053889e567bcf4e2f0d   73935	development/autonomy/evidence/PLAN-00/TASK_DEFINITIONS.md
100644 blob 99fdd11d2e320c6116f70a8a2d8b9344fa38e87a   10101	development/autonomy/evidence/PLAN-00/probe_engine.gd
100644 blob 0b9b86286b176c4d6e910a2f02ce9bc9489dbd3b    2629	development/autonomy/evidence/PLAN-00/probe_headless.json
100644 blob 1cd3926fc73ccfa60974b92dcba42d81099c5334    2648	development/autonomy/evidence/PLAN-00/probe_headless_gdignored.json
100644 blob e9fcf6db3df82eabf8a304c577d4064e28efb51f    3485	development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.json
100644 blob ad41aa409550d9ce9c97b76639419229d7670e57   43209	development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.png
100644 blob 19438ac0c6bf2ba9da9bf917c266ee22bfbc6820    3457	development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_mobile_windowed.json
100644 blob e47f6acfc07e80d54e118fccd2c34e76900a92f6   67032	development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_mobile_windowed.png
100644 blob 46cb9354ddb875a3366c9ad3f328966495a216e4    3506	development/autonomy/evidence/PLAN-00/probe_rendered_opengl3_compatibility_windowed.json
100644 blob fbc8645f0c484dbcc62263b4bef7d00c519a74df   23316	development/autonomy/evidence/PLAN-00/probe_rendered_opengl3_compatibility_windowed.png
100644 blob dc782b0b2ab9105ab214121bc8cddfb5cc634a02    3479	development/autonomy/evidence/PLAN-00/probe_rendered_vulkan_forward_plus_windowed.json
100644 blob d23c7dbca953f5ad468b8d4171cddc1dea9fb267   43201	development/autonomy/evidence/PLAN-00/probe_rendered_vulkan_forward_plus_windowed.png
100644 blob 7a3228782cde21f7b88e8accaf06c778adfe32d8    2174	development/autonomy/evidence/PLAN-00/probe_scene.gd
100644 blob 26868ec4b5ac51df82ca647958251ba20dcd5274     941	development/autonomy/evidence/PLAN-00/probe_scene.tscn
100644 blob 5f9618828db0f7d0b2c352e96ee335295ab956c2   41385	development/autonomy/evidence/PLAN-00/probe_scene_1080p.png
100644 blob c6bbb7d820dd72528b71ac28bab9f45ec7613e6d     995	icon.svg
```

`git log --oneline --diff-filter=A -- Fourward_Development_Pack_V5_3/references`

```
4cb7009 chore(autonomy): add supervisor, task ledger and design pack
```

`git log --oneline --diff-filter=A -- icon.svg development/autonomy/evidence/PLAN-00`

```
324716b docs(plan): plan phase 00 repository audit
d8ccdcf first commit
```

Grep tool: file `.gitattributes`, pattern `lfs`, case-insensitive.

```
No matches found
```

No path is routed through Git LFS.

Read tool: the five PNG files of `development/autonomy/evidence/PLAN-00/` were opened in session 3 (session 2 had
opened them too). The four `probe_rendered_*_windowed.png` files show the same scene: a red box on a pale plane
under a flat blue sky. `probe_scene_1080p.png` shows one line of white text on a dark background,
"PLAN-00 PROBE SCENE (evidence only)". None shows third-party artwork, a desktop or any personal data.

### 7.3 The earlier status text and the mission state

`git show HEAD:docs/DEVELOPMENT_STATUS.md` (the file as the setup session committed it, blob `a37563b4`; this is
the text that `docs/DEVELOPMENT_STATUS.md` now corrects)

```
# Fourward development status

_Last updated: 2026-12-18 (Phase 00-A, written by the setup session)._

## Summary

| Area | Status |
|---|---|
| Phase 00-A: autonomy supervisor and backup | Built and tested:<br>- mock suite 81/81;<br>- real F/O/S/H smoke COMPLETE;<br>- real GitHub push and restore PASS.<br>Evidence: `development/autonomy/evidence/00A-supervisor/`. **Not armed.** Waiting for the owner's preflight and approval. |
| Phases 00–10 (game) | Not started. |
| Game content in the repository | The original Godot 4.8 project only: `project.godot` (Forward+, Jolt Physics, D3D12), `icon.svg`, `new_script.gd`. No gameplay yet. |

## Verified environment (2026-12-18)

- **Engine:** Godot `4.8.stable.steam.6b1d9928d` (Steam).
  - Export templates are **not installed**.
  - Steam auto-update is **on**; the owner preflight changes this.
- **Tools:**
  - Blender 5.3
  - ffmpeg 9.0
  - Git 2.49 with LFS
  - Python 3.11 (uv)
  - Claude Code 2.1.352
- **Reference PC:** Windows 10 Home 19045, i7-8700K, RTX 3080 Ti.
- **Not available here:** lower-spec hardware, Steam multiplayer with real accounts, human playtesters. These are
  external criteria. They are reported as unverified and never claimed as done.

## Known risks

- **Subscription usage limits** set the pace of development. The mission ends at **2027-01-03 23:59 SAST**
  whether or not all phases are done.
- **Visual capture** needs an unlocked desktop session.

See `development/autonomy/DECISIONS.md` and `development/autonomy/PREFLIGHT.md`.
```

`git log -6 --format="%h %cI %s"`

```
324716b 2026-12-18T16:57:09+02:00 docs(plan): plan phase 00 repository audit
6d8731e 2026-12-18T14:49:15+02:00 docs(autonomy): record owner approval of scope, billing and end date
d064221 2026-12-18T14:18:35+02:00 docs(autonomy): record phase 00-A supervisor and backup evidence
2d47242 2026-12-18T14:17:05+02:00 fix(autonomy): harden worker prompts and editor check after real smoke
4cb7009 2026-12-18T13:46:29+02:00 chore(autonomy): add supervisor, task ledger and design pack
d8ccdcf 2026-12-18T11:44:08+02:00 first commit
```

Mission state, read from the supervisor's files (read-only for workers) with the Grep and Read tools:

- `development/autonomy/RUN_LOG.jsonl`, line 1: `"at": "2026-12-18T12:56:19Z", "event": "supervisor_start"` with
  `"expiry": "2027-01-03T21:59:00Z"`. The line also holds a run identifier, which is not reproduced here. 12:56 UTC
  is 14:56 SAST, seven minutes after commit `6d8731e` recorded the owner's approval.
- The same file, lines 25 and 26:

```
{"at": "2026-12-18T14:57:09Z", "event": "plan_applied", "plan": "PLAN-00", "tasks": ["00-repo-audit", "00-visual-reference-map", "00-technical-plan", "00-executable-baseline", "00-benchmark-harness", "00-renderer-selection", "00-performance-baseline", "00-status-docs"]}
{"at": "2026-12-18T14:57:09Z", "event": "green_commit", "task": "PLAN-00", "sha": "324716bb2ca6ed1ff8e81e2d3da701077bce6a1a", "files": 24, "message": "docs(plan): plan phase 00 repository audit"}
```

- The same file has two `usage_wait` events (13:33:32Z for `PLAN-00`, 15:30:11Z for this task), each followed by a
  `wait` event with the reason "usage reset".
- `development/autonomy/tasks.json`, pattern `^      "status": "[A-Z_]+"`: 31 matching lines. Line 36 is `PASSED`
  (`PLAN-00`, with `"commit": "324716bb2ca6ed1ff8e81e2d3da701077bce6a1a"`), line 1315 is `RUNNING` (`00-repo-audit`,
  `"sessions": 3`), 28 lines are `PENDING` (the other seven Phase 00 tasks and the plan and gate tasks of the
  phases), and line 1997 is `OPEN` (the entry of phase `00`, `"started_at": "2026-12-18T12:56:21Z"`).
- `development/autonomy/tasks.json`, pattern `"external_criteria": \[$`: five tasks list external criteria. Lines
  182, 297 and 1015: lower-spec reference hardware. Line 702: real Steam accounts. Line 1228: Steam status, human
  playtest and lower-spec hardware.
- `development/autonomy/HANDOVER.md`, line 3, as it read in session 3 (the supervisor rewrites this file):

```
Updated: 2026-12-18 17:30:14 SAST  |  mission: WAITING_USAGE  (usage limit; 00-repo-audit resumes 2026-12-18 21:35:00 SAST)
```

### 7.4 Reference and specification checks

Grep tool: file `.godot/engine_docs/doc/classes/ProjectSettings.xml`, one pattern with the 19 setting names used in
`docs/REPOSITORY_AUDIT.md` section 5. 18 names matched; `application/config/features` is not in the reference. In
every case the next line is `</member>`: the reference has no description text. The matching lines, with their line
numbers:

```
179:		<member name="application/config/icon" type="String" setter="" getter="" default="&quot;&quot;">
183:		<member name="application/config/name" type="String" setter="" getter="" default="&quot;&quot;">
195:		<member name="application/config/version" type="String" setter="" getter="" default="&quot;&quot;">
221:		<member name="application/run/main_scene" type="String" setter="" getter="" default="&quot;&quot;">
223:		<member name="application/run/max_fps" type="int" setter="" getter="" default="0">
615:		<member name="display/window/size/viewport_height" type="int" setter="" getter="" default="648">
617:		<member name="display/window/size/viewport_width" type="int" setter="" getter="" default="1152">
623:		<member name="display/window/stretch/aspect" type="String" setter="" getter="" default="&quot;keep&quot;">
625:		<member name="display/window/stretch/mode" type="String" setter="" getter="" default="&quot;disabled&quot;">
633:		<member name="display/window/vsync/vsync_mode" type="int" setter="" getter="" default="1">
701:		<member name="gui/common/auto_focus_strategy" type="int" setter="" getter="" default="0">
941:		<member name="input_devices/joypads/ignore_joypad_on_unfocused_application" type="bool" setter="" getter="" default="false">
1517:		<member name="physics/3d/physics_engine" type="String" setter="" getter="" default="&quot;DEFAULT&quot;">
1547:		<member name="physics/common/physics_ticks_per_second" type="int" setter="" getter="" default="60">
1629:		<member name="rendering/anti_aliasing/quality/msaa_3d" type="int" setter="" getter="" default="0">
1789:		<member name="rendering/lights_and_shadows/multi_bounce_occlusion/enabled" type="bool" setter="" getter="" default="false">
1861:		<member name="rendering/renderer/rendering_method" type="String" setter="" getter="" default="&quot;forward_plus&quot;">
1885:		<member name="rendering/rendering_device/driver.windows" type="String" setter="" getter="" default="&quot;vulkan&quot;">
```

Grep tool on `engine_audit.json` (session 3 spot checks; session 2 had compared every engine fact of the documents
with the file): `generated_utc` `2026-12-18T15:05:58`; `is_debug_build` true; version `4.8-stable (steam)`, hash
`6b1d9928daae3867beddb1110a99468b4b09cf34`; `os.version` `10.0.19045`; `action_count` 94,
`project_defined_action_count` 0, `project_file_has_input_section` false; `jolt_built_in` true,
`jolt_active_at_runtime` true, 32 Jolt settings; `default_multiplayer_interface` `SceneMultiplayer`;
`csharp_class_exists` false, `loaded_gdextensions` empty; `steam.binding_present` false, `class_exists_Steam`
false, `class_exists_SteamMultiplayerPeer` false, `has_singleton_Steam` false; the first entries of
`licenses.copyright_components` are `Godot Engine`, `Bullet Continuous Collision Detection and Physics Library`,
`Linux AppStream Metadata File`, `Godot Engine logo`.

Read tool: lines 1067 to 1851 of `engine_audit.json` (the whole `licenses` object) were read in session 3 and
compared row by row with `docs/ASSET_LICENSES.md` section 3.2. All 104 entry names and licence expressions match,
in the same order. `component_count` is 104; the entries with `part_count` above 1 are 2 (3 parts), 8 (2 parts) and
52 (2 parts); `license_expression_part_counts` has 24 keys; `license_info_keys` has the 19 keys listed in section
3.3; `engine_license_text_length` is 1149 and `engine_license_text_has_mit_grant` is true. The sizes of the 25
reference files in section 2.2 were added up again: 37,680,071 bytes.

Grep tool: `development/autonomy/evidence/PLAN-00/probe_headless.json` has `"cpu_logical_cores": 12`, a `cpu_name`
that names an Intel Core i7-8700K, and `"physical": 34289475584` (bytes of memory).

Specification and ledger passages cited by the documents, each read in session 3 (Read or Grep tool):

| Cited as | Where | Passage confirmed |
|---|---|---|
| MASTER section 1A | `MASTER_PROMPT.md` line 25 | "No live external voice generation." |
| MASTER section 1B | line 31 | "The concept art is a visual target, not a texture to paste over gameplay." |
| MASTER section 2 | line 43 | "If a project already exists, map its current state to the phased gates before changing it." |
| MASTER section 3 | line 73 | "development local networking independent of Steam" |
| MASTER section 16 | line 184 | "If Steam testing remains blocked, label the slice local-playtest-ready, not Steam-verified." |
| 05, phases 00 to 10 | `05_IMPLEMENTATION_PHASES.md` lines 7 to 17 | The eleven deliverables and gates that `docs/REPOSITORY_AUDIT.md` section 8 abbreviates |
| 06 | `06_BALANCE_AND_PLAYTEST.md` line 20 | "Test with beginners, experienced players and groups of friends." |
| 08 section 3 | `08_APPROVED_ART_AND_UI.md` line 17 | "Implement base 1920×1080 layout with Godot anchors/containers", with tests at 1280×720, 1920×1080 and ultrawide |
| 09, frame-time goals | `09_PERFORMANCE_AND_ENVIRONMENT.md` line 30 | "agree a representative midrange PC and a lower-spec target with the user when available" |
| 09, gate process steps 1 and 2 | lines 33 and 34 | "Benchmark actual exported builds, not solely the editor."; "Use actual Godot profiler and platform GPU/CPU tools where available" |
| 12 | `12_GIT_BACKUP_AND_COMMITS.md` lines 8 and 9 | The private remote, the two suggested refs, "import metadata", and "Store large indispensable assets using the approved existing strategy" |
| `REFERENCES.md` | lines 3 to 21 (read completely) | "Concepts are not in-engine screenshots."; the page table (pages 1 and 2 share one entry); "Crops preserve the original generated scene pixels, not new designs."; the historical references with their limits |
| D-003, D-013, D-017, D-018, D-019 | `development/autonomy/DECISIONS.md` | Public remote by owner decision; pinned engine with automatic update on at kickoff; attribute rules and the PDF that Git took for text; the `.gdignore` of the pack; the owner's approval of 2026-12-18 |
| `PREFLIGHT.md` steps 3, 4 and 6 | `development/autonomy/PREFLIGHT.md` lines 29, 33 and 39 | "Godot pin", "Export templates", "Power and session" |
| Plan risk R9; plan sections 7.2 and 9 | `docs/plans/PHASE_00.md` lines 459, 334 and 469 | The API reference rule; "Preservation baseline"; "External, blocked and unverified items" |
| `config.json` keys | `development/autonomy/config.json` | `remote_url`, `forbidden`, `max_file_mb`, `min_version` (`2.1.348`) and the two checks `godot_import` and `godot_tests`; `godot_tests` has `"required_if_exists": "tests/run_all.gd"` |
| 00-A evidence, section 3 | `development/autonomy/evidence/00A-supervisor/README.md` line 55 | "Real backup and restore" |

### 7.5 Final checks

Run by session 3 after the last edit of the four documents, in this order.

`tools/dev/import`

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

Exit 0. No `Parse Error:` and no `SCRIPT ERROR:` text. (Terminal colour codes removed, as in section 1.)

`tools/dev/run_tests`

```
tests/run_all.gd not present
```

Exit 0. There is no test entry point yet; task `00-executable-baseline` adds it.

`git diff d8ccdcf -- project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig`

```
```

**No output** (the tool reported "completed with no output"), exit 0: the six original files are still identical
to the preservation baseline `d8ccdcf`.

`git status --short --untracked-files=all` (after the import)

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/.gdignore
?? development/autonomy/evidence/00-repo-audit/COMMANDS.md
?? development/autonomy/evidence/00-repo-audit/engine_audit.gd
?? development/autonomy/evidence/00-repo-audit/engine_audit.json
?? development/autonomy/evidence/00-repo-audit/render_probe_d3d12_forward_plus.json
?? development/autonomy/evidence/00-repo-audit/render_probe_d3d12_mobile.json
?? development/autonomy/evidence/00-repo-audit/render_probe_opengl3_compatibility.json
?? development/autonomy/evidence/00-repo-audit/render_probe_vulkan_forward_plus.json
?? development/autonomy/handovers/00-repo-audit.md
?? docs/.gdignore
?? docs/ASSET_LICENSES.md
?? docs/KNOWN_ISSUES.md
?? docs/REPOSITORY_AUDIT.md
```

No `*.import` and no `*.uid` path anywhere, so none under `development/` or `docs/`.

`git status --short`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/.gdignore
?? development/autonomy/evidence/00-repo-audit/
?? development/autonomy/handovers/00-repo-audit.md
?? docs/.gdignore
?? docs/ASSET_LICENSES.md
?? docs/KNOWN_ISSUES.md
?? docs/REPOSITORY_AUDIT.md
```

Every path written by this task is inside its permitted scope: the four documents, the two `.gdignore` files, the
handover and the evidence folder. The first three modified files are the supervisor's ledger files. The supervisor
writes them while it runs; they are protected, and this task did not write them (they were already listed as
modified in the first status listing of section 1).

`git status --short -- Fourward_Development_Pack_V5_3 tools project.godot icon.svg icon.svg.import new_script.gd new_script.gd.uid .editorconfig .gitignore .gitattributes CLAUDE.md README.md docs/plans`

```
```

**No output**, exit 0: the design pack, `tools/`, the original project files, the ignore and attribute files,
`CLAUDE.md`, `README.md` and the plan are unmodified.

`git rev-parse HEAD`

```
324716bb2ca6ed1ff8e81e2d3da701077bce6a1a
```

**Privacy search** (Grep tool) over the twelve files this task wrote: the four documents under `docs/`, the
handover, and the seven files of this evidence folder. A line count with the same file selection confirmed that all
twelve files were searched.

| Searched for | Result |
|---|---|
| The local account name, the owner's family name and the Git user name (case-insensitive; the literals are not written here), the run identifier of the supervisor's log, the host name of the remote, and the usual prefixes of generated machine names | No matches found |
| E-mail addresses (text, an at sign, a domain) | No matches found |
| Drive paths, user-profile folders, application-data and program folders, home-directory paths and `user:` engine paths | No matches found |
| Environment variables: the percent-sign and dollar-sign forms, the names of the common profile and machine variables, and the engine calls that read the environment, a unique id, the executable path, a data, cache, configuration or system folder, or the full command line | Two lines matched, both false positives: the `git show --stat --format=...` command (line 341 of this file and the task-log row of `docs/DEVELOPMENT_STATUS.md`), whose Git placeholders have percent signs on both sides. No environment variable, and none of those engine calls in `engine_audit.gd` |
| Web addresses | Three, all part of real tool output: the engine's site in its start-up banner, the build name in the ffmpeg version string, and the licence address printed by `tools/dev/ffmpeg -L`. The address of the remote repository does not appear |

Stale-statement check (Grep tool, `docs/DEVELOPMENT_STATUS.md`): the earlier wording about the arming state and
the single status for phases 00 to 10 no longer appears. The words "not started" appear three times, each in a
statement that is true at audit time (tasks 2 to 8 and the gate review; phases 01 to 10, twice).

## 8. Not run, not verified

- `git remote`, `git config`, `git branch`, `git lfs` and any command that contacts the remote: not available to a
  worker. Remote URL, visibility, credentials, hooks' content, `push.default` and the Git, Git LFS, Python and
  Claude Code versions are inherited from Phase 00-A and were not re-verified.
- Export templates: not probed (the engine data folder is outside the repository). No export command was run.
- No exported build, no lower-spec machine, no Steam client or account, no platform profiler, no human playtest.
- `tools/dev/godot_docs` was not re-run: the reference dump of the planning sessions was reused.
