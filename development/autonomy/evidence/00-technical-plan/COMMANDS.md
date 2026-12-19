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

## 9. Closing checks

Not run yet (session 1 stopped at the supervisor's context limit). Still to run and to log here:
`tools/dev/godot --help` (for the command-line flags named in the documents), `tools/dev/import`,
`tools/dev/run_tests`, `git status --short`.
