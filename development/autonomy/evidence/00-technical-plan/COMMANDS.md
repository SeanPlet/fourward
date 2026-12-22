# Commands of task 00-technical-plan

Every command was run from the repository root. Output is copied from the tool result. Session 1 ran on
2026-12-19 at HEAD `3ab7e8a9708f0e154a359770ad7eee8b422461d3`; sessions 2, 3 and 4 ran on 2026-12-22 at HEAD
`f5c0906b9483c9d7ad4ee0129a183f7afa1579a7`.

Where each session is logged: sections 1 to 5 are session 1; sections 6 and 7 are session 2; section 8 shows the
last run of the two document probes (session 4, after the last edit of the documents); section 9 holds the
closing checks of session 4; section 10 the searches of the engine reference; section 11 the notes of sessions 3
and 4.

Checks of the engine API reference were made with the Grep and Glob tools on `.godot/engine_docs/` (they are not
shell commands); their results are listed in `api_checks.md`, and the searches of the closing session are
reproduced in section 10.

## 1. Engine API reference present

Command: `ls .godot/engine_docs`

```
doc
modules
platform
```

Exit status: 0. The folder existed, so `tools/dev/godot_docs` was not run.

## 2. Working tree at the start of the session

Command: `git status --short --untracked-files=all`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
```

Exit status: 0. The three modified files are the supervisor's own ledgers.

## 3. Commit

Command: `git rev-parse HEAD`

```
3ab7e8a9708f0e154a359770ad7eee8b422461d3
```

Exit status: 0.

## 4. Evidence probe (PROBE)

Script: `development/autonomy/evidence/00-technical-plan/plan_probe.gd` with the fixture `untyped_fixture.gd`.
It changes project settings in memory only and never calls `ProjectSettings.save()`. Part (e) writes
`settings_order_probe.godot` into this folder with `ProjectSettings.save_custom`; `project.godot` is not touched.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/plan_probe.gd`

Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

PLAN_PROBE engine=4.8-stable (steam)
HINT debug/gdscript/warnings/enable type=1 hint=0 hint_string= value=true
HINT debug/gdscript/warnings/directory_rules type=27 hint=23 hint_string=4/14:;2/2:Exclude,Include value={ "res://addons": 0 }
HINT debug/gdscript/warnings/unused_parameter type=2 hint=2 hint_string=Ignore,Warn,Error value=1
HINT debug/gdscript/warnings/untyped_declaration type=2 hint=2 hint_string=Ignore,Warn,Error value=0
WARNING_LEVEL_SETTINGS count=50
CONTROL_ERROR_TEXT_BEGIN
SCRIPT ERROR: Parse Error: Variable "x" has no static type. (Warning treated as error.)
   at: GDScript::reload (gdscript://-9223372009692461583.gd:2)
   GDScript backtrace (most recent call first):
       [0] _compiles (res://development/autonomy/evidence/00-technical-plan/plan_probe.gd:19)
       [1] _run (res://development/autonomy/evidence/00-technical-plan/plan_probe.gd:59)
       [2] _set_and_wait (res://development/autonomy/evidence/00-technical-plan/plan_probe.gd:30)
CONTROL_ERROR_TEXT_END
CONTROL untyped_source compiles_at_level_0=true level_1=true level_2=false
NEW_SCRIPT compiles_with_project_levels=true fails_when_this_warning_is_an_error=["unused_parameter"]
OLD_SCRIPT PLAN-00/probe_engine.gd compiles_at_default=true compiles_with_untyped_error=true
OLD_SCRIPT PLAN-00/probe_scene.gd compiles_at_default=true compiles_with_untyped_error=true
OLD_SCRIPT 00-repo-audit/engine_audit.gd compiles_at_default=true compiles_with_untyped_error=true
OLD_SCRIPT 00-visual-reference-map/reference_probe.gd compiles_at_default=true compiles_with_untyped_error=true
OLD_SCRIPT 00-visual-reference-map/glb_probe.gd compiles_at_default=true compiles_with_untyped_error=true
OLD_SCRIPT 00-visual-reference-map/font_probe.gd compiles_at_default=true compiles_with_untyped_error=true
DIRECTORY_RULES fixture_valid_at_project_levels=true with_untyped_error=false with_untyped_error_and_rule_development_0=true
SAVE_CUSTOM error=0
SETTINGS_ORDER_BEGIN
; Engine configuration file.
; It's best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.
;
; Format:
;   [section] ; section goes between []
;   param=value ; assign values to parameters

config_version=5

[application]

config/name="Fourward"
config/features=PackedStringArray("4.8", "Forward Plus")
config/icon="res://icon.svg"

[debug]

gdscript/warnings/untyped_declaration=2

[display]

window/size/viewport_width=1920
window/size/viewport_height=1080
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[gui]

common/auto_focus_strategy=1

[input_devices]

joypads/ignore_joypad_on_unfocused_application=true

[physics]

3d/physics_engine="Jolt Physics"

[rendering]

rendering_device/driver.windows="d3d12"
lights_and_shadows/multi_bounce_occlusion/enabled=true

SETTINGS_ORDER_END
NUMBERS scalar_float_keeps_16777217=true vector3_component_keeps_16777217=false int_2pow53_plus_1=9007199254740993
RNG seed=20261219 first_randi=[3284266460, 1371474074, 905945173, 1969867918] two_generators_equal=true state_after=1517357229686383613
ENGINE physics_ticks_per_second=60 max_physics_steps_per_frame=8 physics_jitter_fix=0.5
MICROBENCH toy_steps=200000 total_usec=215037 usec_per_step=1.075185 hits=0
PLAN_PROBE_OK
```

Exit status: 0.

How to read it:

- The `SCRIPT ERROR:` block between `CONTROL_ERROR_TEXT_BEGIN` and `CONTROL_ERROR_TEXT_END` is intended. It is the
  control case of part (b): a source with an untyped variable compiled while
  `debug/gdscript/warnings/untyped_declaration` was 2 in memory. It shows the text that such a failure prints.
  `gdscript://-9223372009692461583.gd` is the engine's name for a script object without a file.
- `HINT` lines: the property hint of each setting. `Ignore,Warn,Error` are the values 0, 1, 2 of a warning level;
  `Exclude,Include` are the values 0, 1 of a directory rule.
- `NEW_SCRIPT`: the source text of `new_script.gd` was compiled 50 times, each time with one warning-level
  setting raised to 2. It failed only for `unused_parameter`.
- `OLD_SCRIPT`: each earlier evidence script was compiled from its source text at the project levels and with
  `untyped_declaration` at 2.
- `DIRECTORY_RULES`: `untyped_fixture.gd` was loaded from its path three times: at the project levels, with
  `untyped_declaration` at 2, and with the additional rule `"res://development": 0`.
- `SETTINGS_ORDER`: the text that the engine wrote with `ProjectSettings.save_custom` after the three keys of
  TD-010 and TD-012 were set in memory. It shows where the engine places them.
- `MICROBENCH` is a toy loop in a headless editor build. It is not a measurement of the game simulation.

## 5. Working tree after writing `docs/TECHNICAL_PLAN.md` (end of session 1)

Command: `git status --short --untracked-files=all`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/tasks.json
?? development/autonomy/evidence/00-technical-plan/plan_probe.gd
?? development/autonomy/evidence/00-technical-plan/settings_order_probe.godot
?? development/autonomy/evidence/00-technical-plan/untyped_fixture.gd
?? development/autonomy/handovers/00-technical-plan.md
?? docs/TECHNICAL_PLAN.md
```

Exit status: 0. This file (`COMMANDS.md`) did not exist yet when the command ran, so it is not in the list. Only
files of this task's scope, its handover and its evidence folder are new; the three modified files are the
supervisor's ledgers.

## 6. Session 2 (2026-12-22): state at the start

Command: `git status --short`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/reports/FINAL_REPORT.md
 M development/autonomy/tasks.json
?? development/autonomy/evidence/00-technical-plan/
?? development/autonomy/handovers/00-technical-plan.md
?? development/autonomy/reports/DAILY-2026-12-20.md
?? development/autonomy/reports/DAILY-2026-12-21.md
?? development/autonomy/reports/DAILY-2026-12-22.md
?? docs/TECHNICAL_PLAN.md
```

Exit status: 0. The modified files and the `reports/DAILY-*.md` files are the supervisor's own ledgers and
reports. The rest is this task's evidence folder, its handover and its first document.

Command: `git show --stat f5c0906` (the commit made between the two sessions). Excerpt: the author line and the
trailer line are left out, because they hold a name and addresses.

```
commit f5c0906b9483c9d7ad4ee0129a183f7afa1579a7
Date:   Tue Dec 22 09:48:04 2026 +0200

    docs(autonomy): record owner-reported usage reset and wait release (D-026)

 development/autonomy/DECISIONS.md | 1 +
 1 file changed, 1 insertion(+)
```

Exit status: 0. The commit changes no file of this task and no fact that the documents cite.

Command: `ls -a` (repository root)

```
.
..
.editorconfig
.git
.gitattributes
.gitignore
.godot
CLAUDE.md
Fourward_Development_Pack_V5_3
README.md
development
docs
icon.svg
icon.svg.import
new_script.gd
new_script.gd.uid
project.godot
tools
```

Exit status: 0. There is no `scripts`, `scenes`, `resources`, `assets`, `tests`, `addons`, `asset_sources` or
`builds` folder and no `export_presets.cfg`: the statement of `docs/ARCHITECTURE.md` that no game code exists.

## 7. Engine command-line help

Command: `tools/dev/godot --help`

Exit status: 0. Excerpt: the header and the lines of the flags that the documents name. Colour codes are
removed. The `Usage:` line is left out, because it prints the location of the engine binary inside a user
profile.

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
Free and open source software under the terms of the MIT license.
(c) 2014-present Godot Engine contributors. (c) 2007-present Juan Linietsky, Ariel Manzur.

Option legend (this build = editor):
  R  Available in editor builds, debug export templates and release export templates.
  D  Available in editor builds and debug export templates only.
  X  Only available in editor builds, and export templates compiled with `disable_path_overrides=false`.
  E  Only available in editor builds.

Run options:
  --, ++                             R  Separator for user-provided arguments. Following arguments are not used by the engine, but can be read from `OS.get_cmdline_user_args()`.
  --path <directory>                 X  Path to a project (<directory> must contain a "project.godot" file).
  --display-driver <driver>          R  Display driver (and rendering driver) ["windows" ("vulkan", "d3d12", "opengl3", "opengl3_angle", "dummy"), "headless" ("dummy")].
  --rendering-method <renderer>      R  Renderer name. Requires driver support.
  --rendering-driver <driver>        R  Rendering driver (depends on display driver).
  --headless                         R  Enable headless mode (--display-driver headless --audio-driver Dummy). Useful for servers and with --script.

Display options:
  --resolution <W>x<H>               R  Request window resolution.

Debug options:
  --gpu-profile                      R  Show a GPU profile of the tasks that took the most time during frame rendering.
  --clear-shader-cache               R  Clear the shader_cache directory at launch, so it's re-generated.
  --disable-vsync                    R  Forces disabling of vertical synchronization, even if enabled in the project settings. Does not override driver-level V-Sync enforcement.

Standalone tools:
  -s, --script <script>              X  Run a script.
  --import                           E  Starts the editor, waits for any resources to be imported, and then quits.
  --export-release <preset> <path>   E  Export the project in release mode using the given preset and output path. The preset name should match one defined in "export_presets.cfg".
```

## 8. Evidence probes of the documents (written in session 2; last run in session 4)

The two document probes (8.1 and 8.2) were written and first run in session 2. Session 4 ran them again at its
start (after the fixes of session 3) and after each of its own edits of the documents (section 11). The output
shown is that of the last run, which was made after the last edit of the three documents. Every run ended with
exit status 0. The probe of section 8.3 was written and run in session 4.

### 8.1 Syntax check of the proposed interfaces

Script: `interface_probe.gd`. It reads `docs/ARCHITECTURE.md`, turns every fenced `gdscript` block into an inner
class of one generated script, marks each function without a body with `@abstract`, and compiles the result in
memory. The generated script is stored as `interface_probe_generated.txt`. Settings are changed in memory only.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/interface_probe.gd`

Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

INTERFACE_PROBE engine=4.8-stable (steam) document=res://docs/ARCHITECTURE.md
BLOCKS found=12
CLASS name=SimulationConfig extends=Resource lines=15 signatures_without_body=0
CLASS name=InputFrame extends=RefCounted lines=24 signatures_without_body=0
CLASS name=RacerState extends=RefCounted lines=30 signatures_without_body=0
CLASS name=RaceState extends=RefCounted lines=10 signatures_without_body=0
CLASS name=RaceEvent extends=RefCounted lines=24 signatures_without_body=0
CLASS name=RaceSetup extends=RefCounted lines=11 signatures_without_body=0
CLASS name=RaceSimulation extends=RefCounted lines=23 signatures_without_body=7
CLASS name=SimulationDriver extends=Node lines=14 signatures_without_body=3
CLASS name=RaceEventBus extends=RefCounted lines=9 signatures_without_body=1
CLASS name=MatchRequest extends=RefCounted lines=12 signatures_without_body=0
CLASS name=SkillActionId extends=RefCounted lines=12 signatures_without_body=1
CLASS name=NetTransport extends=RefCounted lines=30 signatures_without_body=7
GENERATED written=true file=res://development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt lines=234
COMPILE project_untyped_level=0 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
CONTROL untyped_member_added compiles_with_untyped_declaration_2=false
INTERFACE_PROBE_OK
```

Exit status: 0. The control (the same script plus one untyped member) was compiled with error printing switched
off, so its parse error is not in the output; `false` is the expected result. The check proves syntax and type
resolution only. All four runs (one in session 2, three in session 4) printed the same lines: between them no
`gdscript` block changed except one comment line of the `InputFrame` block (section 11), which leaves the line
count at 24.

### 8.2 Names used by the three documents

Script: `api_names_probe.gd`. It collects every token between backticks in `docs/TECHNICAL_PLAN.md`,
`docs/ARCHITECTURE.md` and `docs/DEVELOPMENT_ROADMAP.md` and sorts the tokens (flags, settings known to the
engine, engine classes and members, annotations, other names). It stores its own complete output as
`api_names_probe_output.txt` in this folder.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd`

First and last line of the output (the lines between them are in `api_names_probe_output.txt`):

```
API_NAMES_PROBE engine=4.8-stable (steam) backticked_tokens=840 documents=P:TECHNICAL_PLAN,A:ARCHITECTURE,R:DEVELOPMENT_ROADMAP
API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0
```

Exit status: 0. Counts printed: `FLAG_LIKE count=15`, `SETTINGS_KNOWN_TO_ENGINE count=14`,
`SETTING_LIKE_UNKNOWN count=0`, `ENGINE_CLASS_NAMES count=33`, `ANNOTATIONS count=3`,
`OTHER_CAPITALISED count=42`, `LOWER_CASE count=79`. `api_checks.md` is built from these lists.

Earlier runs, for comparison: session 2 printed `backticked_tokens=807` and `OTHER_CAPITALISED count=40`. The
three runs of session 4 printed `backticked_tokens=832` (at its start), `836` (after its first edits) and `840`
(the last run, shown above), each with the same seven counts. Every run ended with
`API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0`. The probe overwrites `api_names_probe_output.txt`
on each run, so that file holds the last run.

### 8.3 This task's own evidence scripts under the typing level of TD-012

Script: `own_scripts_probe.gd` (written in session 4). It compiles the source text of the four probe scripts of
this task, itself included, at the project's warning levels and with
`debug/gdscript/warnings/untyped_declaration` at level 2, which is the level that TD-012 decides. Settings are
changed in memory only. `untyped_fixture.gd` is left out on purpose: it is the untyped control of `plan_probe.gd`.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd`

Complete output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

OWN_SCRIPTS_PROBE engine=4.8-stable (steam)
SCRIPT name=plan_probe.gd source_chars=8121 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
SCRIPT name=interface_probe.gd source_chars=5624 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
SCRIPT name=api_names_probe.gd source_chars=5935 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
SCRIPT name=own_scripts_probe.gd source_chars=3058 compiles_at_project_levels=true compiles_with_untyped_declaration_2=true
CONTROL untyped_source compiles_with_untyped_declaration_2=false
OWN_SCRIPTS_PROBE_OK project_untyped_level=0
```

Exit status: 0. The control (a source with one untyped variable) was compiled with error printing switched off;
`false` is the expected result and shows that level 2 was in force while the four scripts were compiled. This is
the evidence of the second half of assumption A-016.

## 9. Closing checks (session 4, 2026-12-22)

The commands of this section were run twice in session 4. The outputs shown are those of the second run, which
was made after the last edit of the four files under `docs/` and after the last evidence script was added. The
first run had printed the same lines, except that the file list of section 9.3 did not yet contain
`own_scripts_probe.gd`. After the second run only this log and the task's handover were written.

### 9.1 Import

Command: `tools/dev/import`

Complete output (colour codes removed):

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

Exit status: 0. The output has no `Parse Error:` and no `SCRIPT ERROR:` line.

### 9.2 Tests

Command: `tools/dev/run_tests`

```
tests/run_all.gd not present
```

Exit status: 0. No test exists yet. This task writes documents only; the test harness is built by task
`00-executable-baseline`.

### 9.3 Working tree

Command: `git status --short`

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/reports/FINAL_REPORT.md
 M development/autonomy/tasks.json
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/evidence/00-technical-plan/
?? development/autonomy/handovers/00-technical-plan.md
?? development/autonomy/reports/DAILY-2026-12-20.md
?? development/autonomy/reports/DAILY-2026-12-21.md
?? development/autonomy/reports/DAILY-2026-12-22.md
?? docs/ARCHITECTURE.md
?? docs/DEVELOPMENT_ROADMAP.md
?? docs/TECHNICAL_PLAN.md
```

Exit status: 0. The first five modified files and the three `reports/DAILY-*.md` files are the supervisor's own
ledgers and reports; this task did not write them. The other six lines are this task: its status row in
`docs/DEVELOPMENT_STATUS.md`, its evidence folder, its handover and its three documents.

Command: `git status --short --untracked-files=all -- docs development/autonomy/evidence/00-technical-plan development/autonomy/handovers project.godot new_script.gd new_script.gd.uid icon.svg icon.svg.import .editorconfig`

```
 M docs/DEVELOPMENT_STATUS.md
?? development/autonomy/evidence/00-technical-plan/COMMANDS.md
?? development/autonomy/evidence/00-technical-plan/api_checks.md
?? development/autonomy/evidence/00-technical-plan/api_names_probe.gd
?? development/autonomy/evidence/00-technical-plan/api_names_probe_output.txt
?? development/autonomy/evidence/00-technical-plan/interface_probe.gd
?? development/autonomy/evidence/00-technical-plan/interface_probe_generated.txt
?? development/autonomy/evidence/00-technical-plan/own_scripts_probe.gd
?? development/autonomy/evidence/00-technical-plan/plan_probe.gd
?? development/autonomy/evidence/00-technical-plan/settings_order_probe.godot
?? development/autonomy/evidence/00-technical-plan/untyped_fixture.gd
?? development/autonomy/handovers/00-technical-plan.md
?? docs/ARCHITECTURE.md
?? docs/DEVELOPMENT_ROADMAP.md
?? docs/TECHNICAL_PLAN.md
```

Exit status: 0. Every file of the evidence folder is listed; the import of section 9.1 created no `*.import` and
no `*.uid` file there or under `docs/`. `project.godot` and the five preserved files of the original project are
not in the list: they are unchanged.

Command: `git diff --stat -- docs/DEVELOPMENT_STATUS.md project.godot new_script.gd`

```
 docs/DEVELOPMENT_STATUS.md | 8 ++++++--
 1 file changed, 6 insertions(+), 2 deletions(-)
```

Exit status: 0. The change of `docs/DEVELOPMENT_STATUS.md` is: the "Last updated" line, the Phase 00 cell of the
summary table, the new row of the task log and one new entry under "Where to look".

Command: `ls -a` (repository root)

```
.
..
.editorconfig
.git
.gitattributes
.gitignore
.godot
CLAUDE.md
Fourward_Development_Pack_V5_3
README.md
development
docs
icon.svg
icon.svg.import
new_script.gd
new_script.gd.uid
project.godot
tools
```

Exit status: 0. The same list as in section 6: there is still no `scripts`, `scenes`, `resources`, `assets`,
`tests`, `addons`, `asset_sources` or `builds` folder and no `export_presets.cfg`.

Command: `git rev-parse HEAD`

```
f5c0906b9483c9d7ad4ee0129a183f7afa1579a7
```

Exit status: 0.

## 10. Searches of the engine reference (session 4, 2026-12-22)

These searches were made with the Grep and Glob tools, not with shell commands. Paths are below
`.godot/engine_docs/`. They confirm every line number of `api_checks.md`.

### 10.1 Project settings

File `doc/classes/ProjectSettings.xml`. Pattern:

```
(untyped_declaration|unused_parameter|inferred_declaration|unsafe_property_access|unsafe_method_access|unsafe_cast"|unsafe_call_argument|directory_rules|viewport_width"|viewport_height"|window_width_override|window_height_override|stretch/mode"|stretch/aspect"|physics_ticks_per_second|3d/physics_engine|gui/theme/custom"|auto_focus_strategy|multi_bounce_occlusion/enabled|import/blender/enabled|run/main_scene"|renderer/rendering_method"|rendering_device/driver.windows)
```

Matched lines: line number, then the `name` and the `default` attribute of the `<member>` element on that line
(the file writes a quotation mark inside an attribute as `&quot;`; it is shown as `"` here).

```
221   application/run/main_scene                                    ""
303   debug/gdscript/warnings/directory_rules                       { "res://addons": 0 }
317   debug/gdscript/warnings/inferred_declaration                  0
365   debug/gdscript/warnings/unsafe_call_argument                  0
367   debug/gdscript/warnings/unsafe_cast                           0
369   debug/gdscript/warnings/unsafe_method_access                  0
371   debug/gdscript/warnings/unsafe_property_access                0
375   debug/gdscript/warnings/untyped_declaration                   0
379   debug/gdscript/warnings/unused_parameter                      1
615   display/window/size/viewport_height                           648
617   display/window/size/viewport_width                            1152
619   display/window/size/window_height_override                    0
621   display/window/size/window_width_override                     0
623   display/window/stretch/aspect                                 "keep"
625   display/window/stretch/mode                                   "disabled"
689   filesystem/import/blender/enabled                             true
691   filesystem/import/blender/enabled.android                     false
693   filesystem/import/blender/enabled.web                         false
701   gui/common/auto_focus_strategy                                0
719   gui/theme/custom                                              ""
1517  physics/3d/physics_engine                                     "DEFAULT"
1547  physics/common/physics_ticks_per_second                       60
1789  rendering/lights_and_shadows/multi_bounce_occlusion/enabled   false
1861  rendering/renderer/rendering_method                           "forward_plus"
1885  rendering/rendering_device/driver.windows                     "vulkan"
```

### 10.2 Methods, properties and signals of classes

Folder `doc/classes`, limited to the files `RandomNumberGenerator.xml`, `MultiplayerPeer.xml`, `SceneTree.xml`,
`Node.xml`, `ResourceLoader.xml`, `OS.xml`, `Image.xml`, `RenderingServer.xml`, `FileAccess.xml`,
`ProjectSettings.xml`, `Window.xml`, `StyleBoxFlat.xml`, `MultiMesh.xml` and `GeometryInstance3D.xml`. Pattern:

```
name="(seed|state|randi|poll|change_scene_to_file|get_tree|load_threaded_request|is_debug_build|get_cmdline_user_args|save_png|frame_post_draw|get_sha256|save_custom|content_scale_size|skew|visible_instance_count|visibility_range_begin|visibility_range_end)"
```

Matched lines: file and line number, then the element.

```
FileAccess.xml:199             <method name="get_sha256" qualifiers="static">
GeometryInstance3D.xml:47      <member name="visibility_range_begin" type="float" ... default="0.0">
GeometryInstance3D.xml:51      <member name="visibility_range_end" type="float" ... default="0.0">
Image.xml:431                  <method name="save_png" qualifiers="const">
MultiMesh.xml:111              <member name="visible_instance_count" type="int" ... default="-1">
MultiplayerPeer.xml:57         <method name="poll">
Node.xml:275                   <method name="get_tree" qualifiers="const">
OS.xml:94                      <method name="get_cmdline_user_args">
OS.xml:318                     <method name="is_debug_build" qualifiers="const">
ProjectSettings.xml:95         <method name="save_custom">
RandomNumberGenerator.xml:35   <method name="randi">
RandomNumberGenerator.xml:54   <member name="seed" type="int" ... default="0">
RandomNumberGenerator.xml:56   <member name="state" type="int" ... default="0">
RenderingServer.xml:3891       <signal name="frame_post_draw">
ResourceLoader.xml:87          <method name="load_threaded_request">
SceneTree.xml:25               <method name="change_scene_to_file">
StyleBoxFlat.xml:118           <member name="skew" type="Vector2" ... default="Vector2(0, 0)">
Window.xml:477                 <param index="0" name="state" type="int" enum="DisplayServer.ProgressState" />
Window.xml:533                 <member name="content_scale_size" type="Vector2i" ... default="Vector2i(0, 0)">
```

`...` stands for the `setter` and `getter` attributes, which are left out here. `Window.xml:477` is a parameter
that happens to be called `state`; the documents do not use it.

### 10.3 Global functions and the `Error` type

File `doc/classes/@GlobalScope.xml`. Pattern:

```
(method name="(randi|randf|randomize|randi_range|randf_range|rand_from_seed|seed|maxi|roundi)"|constant name="OK")
```

```
391    <method name="maxi">
503    <method name="rand_from_seed">
509    <method name="randf">
514    <method name="randf_range">
528    <method name="randi">
533    <method name="randi_range">
540    <method name="randomize">
586    <method name="roundi">
592    <method name="seed">
1479   <constant name="OK" value="0" enum="Error">
```

### 10.4 GDScript function and annotations

File `modules/gdscript/doc_classes/@GDScript.xml`. Pattern:

```
(method name="assert"|annotation name="@(export|warning_ignore|abstract)")
```

```
19    <method name="assert">
120   <annotation name="@abstract">
125   <annotation name="@export">
313   <annotation name="@warning_ignore" qualifiers="vararg">
```

### 10.5 ENet

File `modules/enet/doc_classes/ENetMultiplayerPeer.xml`. Pattern `<class name=`. One match, in line 2: the
element begins `<class name="ENetMultiplayerPeer" inherits="MultiplayerPeer" api_type="core"`.

### 10.6 Class files

Glob pattern `doc/classes/{FileAccess,Image,ResourceLoader,Window,PhysicsServer3D,PhysicsServer2D,PhysicsServer3DExtension,PhysicsServer2DExtension}.xml`:
all eight files exist.

### 10.7 No step method on the physics server (TD-004)

Folder `doc/classes`, files `PhysicsServer*.xml`. Pattern `method name="[a-z_]*step[a-z_]*"`. All matches:

```
PhysicsServer2DExtension.xml:936    <method name="_step" qualifiers="virtual required">
PhysicsServer3DExtension.xml:1328   <method name="_step" qualifiers="virtual required">
```

Folder `doc/classes`, files `PhysicsServer3D.xml`, `PhysicsServer2D.xml`, `SceneTree.xml`, `Engine.xml` and
`PhysicsDirectSpaceState3D.xml`. Pattern `method name="[a-z_]*(step|simulat|advance|flush|iterat|sync)[a-z_]*"`.
All matches:

```
PhysicsServer2D.xml:569    <method name="body_set_state_sync_callback">
PhysicsServer3D.xml:562    <method name="body_set_state_sync_callback">
PhysicsServer3D.xml:1005   <method name="soft_body_get_simulation_precision" qualifiers="const">
PhysicsServer3D.xml:1129   <method name="soft_body_set_simulation_precision">
```

None of these advances the physics simulation. `_step` is a virtual method that an implementation of a physics
server provides. The reference has no descriptions, so this is a statement about method names only.

## 11. Notes of sessions 3 and 4

### 11.1 Session 3 (2026-12-22)

One command: `git status --short` at the start. Its output was the list of section 6 with two more untracked
entries, `docs/ARCHITECTURE.md` and `docs/DEVELOPMENT_ROADMAP.md`; exit status 0. The rest of the session was
reading: the three documents were compared with their sources (the pack, the audit, `docs/KNOWN_ISSUES.md`,
`development/autonomy/DECISIONS.md`, the plan and the task definitions), and the corrections that the comparison
produced were written into the documents. Two searches were made with the Grep tool: the first search of
section 10.7, with the same two matches, and a search for personal data (section 11.3).

### 11.2 Session 4 (2026-12-22)

Commands at the start: `git status --short` printed the list of section 9.3 without the line
` M docs/DEVELOPMENT_STATUS.md` (exit status 0). `ls -la docs development/autonomy/evidence/00-technical-plan
development/autonomy/handovers` exited with status 0; its listing is not copied, because the owner column of
every line holds a user name. It showed the files that this log names.

Then, in this order:

1. Both document probes were run (section 8).
2. The three documents were read once more in full and compared with `05_IMPLEMENTATION_PHASES.md` (the eleven
   deliverables and gates), with sections 15 to 17 of `MASTER_PROMPT.md` (the 21 system names, the folders of the
   recommended layout, the 16 living documents), with sections 2, 4.3 to 4.8 and 7 of `docs/plans/PHASE_00.md`,
   with the durations of `01_FLOW_AND_MOVEMENT.md` (TD-002 item 5) and with D-022 and D-025. No disagreement was
   found.
3. Two stored result files of the planning task were read for the assumptions A-009, A-010 and A-011:
   `development/autonomy/evidence/PLAN-00/probe_headless.json` (`cpu_name`
   `Intel(R) Core(TM) i7-8700K CPU @ 3.70GHz`, `cpu_logical_cores` 12, `memory_info.physical` 34289475584,
   `frame_time.count` 300 with `mean_ms` 6.89998666666666 and `mean_fps` 144.927816285635, `display_server`
   `headless`) and
   `development/autonomy/evidence/PLAN-00/probe_rendered_d3d12_forward_plus_windowed.json` (`screen_size` 2560 and
   1440, `screen_refresh_rate` 165.080001831055, `window_size` 1920 and 1080, `window_can_draw` true).
4. The documents were edited: in `docs/TECHNICAL_PLAN.md` the status legend of the assumptions register now has
   two values, and the status and evidence cells of A-009, A-010, A-011, A-012 and A-030 say on what each one
   rests; the effect cell of TR-02 says "Client replay after a correction". In `docs/ARCHITECTURE.md` one comment
   line of the `InputFrame` block says "client replay". No decision and no number changed.
5. Both document probes were run again, `api_checks.md` was brought up to date with the searches of section 10,
   the row of this task was added to `docs/DEVELOPMENT_STATUS.md`, and the closing checks of section 9 were run
   for the first time.
6. `own_scripts_probe.gd` was written and run (section 8.3), because TD-012 raises a warning level for the whole
   project and nothing had yet shown that this task's own probe scripts compile under it. Assumption A-016 and
   one sentence of TD-012 item 3 in `docs/TECHNICAL_PLAN.md` were extended to name this evidence, and the row of
   this task in `docs/DEVELOPMENT_STATUS.md` gained the fourth probe.
7. The names probe and the interface probe were run a last time (section 8 shows these runs), and the closing
   checks of section 9 were run a second time.

### 11.3 Search for personal data

Tool: Grep, without regard to case, over `docs/TECHNICAL_PLAN.md`, `docs/ARCHITECTURE.md`,
`docs/DEVELOPMENT_ROADMAP.md`, `docs/DEVELOPMENT_STATUS.md`, this evidence folder and the task's handover. The
pattern looks for the owner's names and account name, fragments of user-profile paths, the names of profile
folders, e-mail-like text, machine-name forms, paths that begin with a drive letter, environment-variable forms
and long hexadecimal ids with dashes. The pattern itself is not written here, because it contains the names.

Result of session 4, after the last edit of the files under `docs/`: in the four documents the only matches are
two format placeholders of a git command in the row of task `00-repo-audit` (`docs/DEVELOPMENT_STATUS.md`); in
the evidence folder and in the handover the only matches are the file names `@GlobalScope.xml` and
`@GDScript.xml`. No personal data was found. The search was repeated over this file after it was finished, with
the same result.
