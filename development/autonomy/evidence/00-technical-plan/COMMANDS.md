# Commands of task 00-technical-plan

Every command was run from the repository root. Output is copied from the tool result. Session 1 ran on
2026-12-19 at HEAD `3ab7e8a9708f0e154a359770ad7eee8b422461d3`. **This log is not complete yet**: the closing
checks (section 9) are still to be run by the session that finishes the task.

Checks of the engine API reference were made with the Grep and Glob tools on `.godot/engine_docs/` (they are not
shell commands); their results are listed in `api_checks.md`.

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

## 8. Evidence probes of session 2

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
resolution only. It ran before the paragraph "Syntax check, and its limit" was added to the document; that
paragraph contains no `gdscript` block.

### 8.2 Names used by the three documents

Script: `api_names_probe.gd`. It collects every token between backticks in `docs/TECHNICAL_PLAN.md`,
`docs/ARCHITECTURE.md` and `docs/DEVELOPMENT_ROADMAP.md` and sorts the tokens (flags, settings known to the
engine, engine classes and members, annotations, other names). It stores its own complete output as
`api_names_probe_output.txt` in this folder.

Command: `tools/dev/godot --headless -s res://development/autonomy/evidence/00-technical-plan/api_names_probe.gd`

First and last line of the output (the lines between them are in `api_names_probe_output.txt`):

```
API_NAMES_PROBE engine=4.8-stable (steam) backticked_tokens=807 documents=P:TECHNICAL_PLAN,A:ARCHITECTURE,R:DEVELOPMENT_ROADMAP
API_NAMES_PROBE_OK missing_members=0 setting_like_unknown=0
```

Exit status: 0. Counts printed: `FLAG_LIKE count=15`, `SETTINGS_KNOWN_TO_ENGINE count=14`,
`SETTING_LIKE_UNKNOWN count=0`, `ENGINE_CLASS_NAMES count=33`, `ANNOTATIONS count=3`,
`OTHER_CAPITALISED count=40`, `LOWER_CASE count=79`. `api_checks.md` is built from these lists.

## 9. Closing checks

**Not run yet.** Session 2 stopped at the supervisor's context limit before them. Still to run and to log here:
`tools/dev/import`, `tools/dev/run_tests`, `git status --short`. If one of the three documents is edited again,
`api_names_probe.gd` is run again and section 8.2 is updated.
