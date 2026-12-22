# Engine API checks of task 00-technical-plan

Every engine class, method, property, signal, project setting, annotation and command-line flag that is named in
`docs/TECHNICAL_PLAN.md` (**P**), `docs/ARCHITECTURE.md` (**A**) or `docs/DEVELOPMENT_ROADMAP.md` (**R**) is
listed here with the place where it was found. Checked on 2026-12-22 against the pinned engine
`4.8.stable.steam.6b1d9928d`. The list was checked again in the closing session of the same day, after the last
edit of the three documents: the names probe was run again (`COMMANDS.md` section 8.2) and every line number
below was confirmed by a fresh search of the reference files (`COMMANDS.md` section 10).

## How the list was made

1. **Which names the documents use.** The evidence script `api_names_probe.gd` read the three documents,
   collected all 840 tokens written between backticks and sorted them. Its complete output is
   `api_names_probe_output.txt` in this folder (command and exit status: `COMMANDS.md` section 8). Its lists
   `FLAG_LIKE`, `SETTINGS_KNOWN_TO_ENGINE`, `ENGINE_CLASS_NAMES`, `ANNOTATIONS`, `OTHER_CAPITALISED` and
   `LOWER_CASE` are the source of the "Used in" columns below. `SETTING_LIKE_UNKNOWN` is empty and
   `missing_members` is 0: no setting-like token and no `Class.member` token of the documents is unknown to the
   engine.
2. **Names inside the code blocks of `docs/ARCHITECTURE.md` section 4** stand without backticks. They were
   collected by reading the twelve blocks. `interface_probe.gd` compiled these blocks on the pinned engine
   (`COMMANDS.md` section 8), so every type and annotation in them resolves.
3. **Where each name was found.** "Reference" is the engine API reference dumped by `tools/dev/godot_docs`.
   `doc/...` and `modules/...` are paths below `.godot/engine_docs/`. The number after the colon is the line of
   the `<class>`, `<method>`, `<member>`, `<signal>`, `<constant>` or `<annotation>` element, found with the Grep
   tool. "File" without a line means that the class file exists (found with the Glob tool).
   "ClassDB" means that `api_names_probe.gd` asked the running engine (`ClassDB.class_exists`,
   `class_has_method`, `class_has_signal`, `class_get_property_list`) and got the kind shown.
4. The reference holds signatures and default values only, no descriptions (KI-025). The **meaning** of a name
   is taken from an experiment where the documents rely on it; the experiment is named in the last column.

## 1. Classes

| Name | Used in | Found in | Note |
|---|---|---|---|
| `RefCounted` | P, A | File `doc/classes/RefCounted.xml`; ClassDB class | Base class of the proposed interfaces; compiled by `interface_probe.gd` |
| `Resource` | P, A | File `doc/classes/Resource.xml`; ClassDB class | |
| `Node` | A | File `doc/classes/Node.xml`; ClassDB class | |
| `SceneTree` | P | File `doc/classes/SceneTree.xml`; ClassDB class | Base class of the test entry point and of evidence scripts (both probes of this task extend it) |
| `Input` | P, A | File `doc/classes/Input.xml`; ClassDB class | Named as forbidden in the simulation layer |
| `CharacterBody3D` | P | File `doc/classes/CharacterBody3D.xml`; ClassDB class | Named as a rejected alternative |
| `RandomNumberGenerator` | P, A | File `doc/classes/RandomNumberGenerator.xml`; ClassDB class | Behaviour: PROBE line `RNG` |
| `ENetMultiplayerPeer` | P, A | `modules/enet/doc_classes/ENetMultiplayerPeer.xml:2` (`inherits="MultiplayerPeer"`); ClassDB class | Presence only; no connection was made (A-007) |
| `MultiplayerPeer` | P, A | File `doc/classes/MultiplayerPeer.xml`; ClassDB class | |
| `PacketPeer` | P, A | File `doc/classes/PacketPeer.xml`; ClassDB class | |
| `Theme` | P, A | File `doc/classes/Theme.xml`; ClassDB class | |
| `Control` | P, A | File `doc/classes/Control.xml`; ClassDB class | |
| `StyleBoxFlat` | P | File `doc/classes/StyleBoxFlat.xml`; ClassDB class | |
| `MultiMesh` | P | File `doc/classes/MultiMesh.xml`; ClassDB class | |
| `GeometryInstance3D` | P | File `doc/classes/GeometryInstance3D.xml`; ClassDB class | |
| `ConfigFile` | P, A | File `doc/classes/ConfigFile.xml`; ClassDB class | |
| `ProjectSettings` | P, A | File `doc/classes/ProjectSettings.xml`; ClassDB class | |
| `OS`, `Time`, `Engine` | A (`OS` also P through its methods) | Files `doc/classes/OS.xml`, `Time.xml`, `Engine.xml`; ClassDB classes | Named as forbidden in the simulation layer |
| `RenderingServer`, `PhysicsServer3D`, `AudioServer`, `DisplayServer` | A (`RenderingServer` also P through its signal) | Files `doc/classes/RenderingServer.xml`, `PhysicsServer3D.xml`, `AudioServer.xml`, `DisplayServer.xml`; ClassDB classes | Named as forbidden in the simulation layer |
| `FileAccess`, `Image`, `ResourceLoader`, `Window` | P (`ResourceLoader` also A), only as the owner of a member of section 2 | Files `doc/classes/FileAccess.xml`, `Image.xml`, `ResourceLoader.xml`, `Window.xml`; ClassDB classes (the names probe lists a `Class.member` token under `ENGINE_CLASS_NAMES` only if the class exists) | |
| `Vector3` | P, A | File `doc/classes/Vector3.xml` | A value type, so it is not in ClassDB. 32-bit components: PROBE line `NUMBERS` |
| `Variant` | P | File `doc/classes/Variant.xml` | |
| `float`, `int` | P, A | Files `doc/classes/float.xml`, `doc/classes/int.xml` | 64-bit: PROBE line `NUMBERS` |
| `bool` | A (code blocks) | File `doc/classes/bool.xml` | |
| `StringName` | A (code blocks) | File `doc/classes/StringName.xml` | Compiled by `interface_probe.gd` |
| `Array` (typed, for example `Array[RacerState]`) | A (code blocks) | File `doc/classes/Array.xml` | Compiled by `interface_probe.gd` |
| `PackedByteArray`, `PackedInt32Array` | A (code blocks) | Files `doc/classes/PackedByteArray.xml`, `doc/classes/PackedInt32Array.xml` | Compiled by `interface_probe.gd` |
| `Error` (return type) | A (code blocks) | `doc/classes/@GlobalScope.xml:1479` (`<constant name="OK" value="0" enum="Error">`) | Compiled by `interface_probe.gd` |

## 2. Methods, properties and signals

| Name | Kind | Used in | Found in | Note |
|---|---|---|---|---|
| `RandomNumberGenerator.seed` | property | P, A | `doc/classes/RandomNumberGenerator.xml:54` | PROBE line `RNG` |
| `RandomNumberGenerator.state` | property | P | `doc/classes/RandomNumberGenerator.xml:56` | PROBE line `RNG ... state_after=` |
| `RandomNumberGenerator.randi` | method | P (A-021) | `doc/classes/RandomNumberGenerator.xml:35` | PROBE line `RNG ... first_randi=` |
| `randi`, `randf`, `randomize` (global functions) | method | P, A | `doc/classes/@GlobalScope.xml:528`, `:509`, `:540` | Named as forbidden in simulation code |
| `randi_range`, `randf_range`, `rand_from_seed`, `seed` (global functions) | method | A | `doc/classes/@GlobalScope.xml:533`, `:514`, `:503`, `:592` | Named as forbidden in simulation code |
| `maxi`, `roundi` (global functions) | method | A (code block `SimulationConfig`) | `doc/classes/@GlobalScope.xml:391`, `:586` | Compiled by `interface_probe.gd` |
| `assert` | method | P | `modules/gdscript/doc_classes/@GDScript.xml:19` | Named as not to be used for test failures |
| `MultiplayerPeer.poll` (written `poll`) | method | P, A | `doc/classes/MultiplayerPeer.xml:57` | Not called yet (A-007) |
| `SceneTree.change_scene_to_file` | method | P, A | `doc/classes/SceneTree.xml:25`; ClassDB method | Named as not to be used |
| `Node.get_tree` (written `get_tree`) | method | A | `doc/classes/Node.xml:275` | Named as forbidden in the simulation layer |
| `ResourceLoader.load_threaded_request` | method | P, A | `doc/classes/ResourceLoader.xml:87`; ClassDB method | |
| `OS.is_debug_build` | method | P, A | `doc/classes/OS.xml:318`; ClassDB method | True in this editor build (audit section 2). Its value in an exported release build is not verified (A-034) |
| `OS.get_cmdline_user_args` | method | P | `doc/classes/OS.xml:94`; ClassDB method | Arguments after `--` arrive there (plan section 2.4; `--help` line below) |
| `Image.save_png` | method | P | `doc/classes/Image.xml:431`; ClassDB method | |
| `RenderingServer.frame_post_draw` | signal | P | `doc/classes/RenderingServer.xml:3891`; ClassDB signal | |
| `FileAccess.get_sha256` | method | P | `doc/classes/FileAccess.xml:199`; ClassDB method | |
| `ProjectSettings.save_custom` | method | P | `doc/classes/ProjectSettings.xml:95`; ClassDB method | Used by `plan_probe.gd`: PROBE line `SAVE_CUSTOM error=0` |
| `Window.content_scale_size` | property | P | `doc/classes/Window.xml:533`; ClassDB property | Named as a rejected alternative |
| `StyleBoxFlat.skew` (written `skew`) | property | P | `doc/classes/StyleBoxFlat.xml:118` | |
| `MultiMesh.visible_instance_count` | property | P | `doc/classes/MultiMesh.xml:111` | |
| `GeometryInstance3D.visibility_range_begin`, `visibility_range_end` | property | P | `doc/classes/GeometryInstance3D.xml:47`, `:51` | |

## 3. Annotations and language keywords

| Name | Used in | Found in | Note |
|---|---|---|---|
| `@export` | P, A (code block) | `modules/gdscript/doc_classes/@GDScript.xml:125` | Compiled by `interface_probe.gd` |
| `@warning_ignore` | P | `modules/gdscript/doc_classes/@GDScript.xml:313` | |
| `@abstract` | A | `modules/gdscript/doc_classes/@GDScript.xml:120` | On a class and on a function without a body: compiled by `interface_probe.gd` (`COMPILE ... =true`) |
| `class_name`, `extends`, `enum`, `const`, `signal`, `var`, `func`, `return`, `void`, `null` | P (`class_name`), A | Language keywords; they have no entry in the reference | The twelve blocks that use them compiled (`interface_probe.gd`). Whether a `class_name` of a game folder resolves in a `-s` run is not verified (A-033) |

## 4. Project settings

All in `doc/classes/ProjectSettings.xml`; the probe also found each full key in
`ProjectSettings.get_property_list()` (`SETTINGS_KNOWN_TO_ENGINE`), except the two marked "file line only".

| Setting | Default in the reference | Used in | Line | Note |
|---|---|---|---|---|
| `debug/gdscript/warnings/untyped_declaration` | 0 | P, A | 375 | Levels 0 Ignore, 1 Warn, 2 Error; level 2 makes an untyped declaration a parse error: PROBE lines `HINT`, `CONTROL` |
| `debug/gdscript/warnings/unused_parameter` | 1 | P | 379 | The only warning that `new_script.gd` triggers: PROBE line `NEW_SCRIPT` |
| `debug/gdscript/warnings/inferred_declaration` | 0 | P | 317 | |
| `debug/gdscript/warnings/unsafe_property_access` | 0 | P (short name) | 371 | |
| `debug/gdscript/warnings/unsafe_method_access` | 0 | P (short name) | 369 | |
| `debug/gdscript/warnings/unsafe_cast` | 0 | P (short name) | 367 | |
| `debug/gdscript/warnings/unsafe_call_argument` | 0 | P (short name) | 365 | |
| `debug/gdscript/warnings/directory_rules` | `{ "res://addons": 0 }` | P | 303 | 0 Exclude, 1 Include: PROBE lines `HINT`, `DIRECTORY_RULES` |
| `display/window/size/viewport_width` | 1152 | P | 617 | Position in the file: PROBE block `SETTINGS_ORDER` |
| `display/window/size/viewport_height` | 648 | P | 615 | As above |
| `display/window/size/window_width_override` | 0 | P | 621 | Named as not set |
| `display/window/size/window_height_override` | 0 | P (short name) | 619 | Named as not set |
| `display/window/stretch/mode` | `"disabled"` | P (as the file line `window/stretch/mode="canvas_items"`) | 625 | File line only. Project value `canvas_items`: audit section 5 |
| `display/window/stretch/aspect` | `"keep"` | P (as "aspect `expand`") | 623 | File line only. Project value `expand`: audit section 5 |
| `physics/common/physics_ticks_per_second` | 60 | P | 1547 | PROBE line `ENGINE physics_ticks_per_second=60` |
| `physics/3d/physics_engine` | `"DEFAULT"` | P | 1517 | Project value `"Jolt Physics"`; value list in audit section 3.2 |
| `gui/theme/custom` | `""` | P | 719 | Proposed for Phase 01, not set |
| `gui/common/auto_focus_strategy` | 0 | P | 701 | Project value 1; meaning unverified (A-032) |
| `rendering/lights_and_shadows/multi_bounce_occlusion/enabled` | false | P | 1789 | Project value true; cost unverified (A-032) |
| `filesystem/import/blender/enabled` | true | P | 689 | |
| `application/run/main_scene` | `""` | A | 221 | |

Renderer and driver names used in prose (P, TD-016 and TD-017: Forward+, Mobile, Compatibility; D3D12, Vulkan,
OpenGL): the methods `forward_plus`, `mobile`, `gl_compatibility` are the values of
`rendering/renderer/rendering_method` (`ProjectSettings.xml:1861`, default `"forward_plus"`; value list in audit
section 3.1); the drivers are listed by the `--display-driver` line of the help output below; the project's
driver setting is `rendering/rendering_device/driver.windows` (`ProjectSettings.xml:1885`). The four command
forms are those of plan section 2.4.

## 5. Command-line flags

Command: `tools/dev/godot --help` (exit status 0; excerpt in `COMMANDS.md` section 7). Lines quoted from its
output, with colour codes and column padding removed. The letter after the flag is the availability class that
the help prints (R: all builds; X: editor builds and templates with path overrides; E: editor builds only).

| Flag | Used in | Line of the help output |
|---|---|---|
| `--headless` | P | `--headless  R  Enable headless mode (--display-driver headless --audio-driver Dummy). Useful for servers and with --script.` |
| `-s` | P | `-s, --script <script>  X  Run a script.` |
| `--` | P | ``--, ++  R  Separator for user-provided arguments. Following arguments are not used by the engine, but can be read from `OS.get_cmdline_user_args()`.`` |
| `--resolution` | P | `--resolution <W>x<H>  R  Request window resolution.` |
| `--rendering-driver` | P | `--rendering-driver <driver>  R  Rendering driver (depends on display driver).` |
| `--clear-shader-cache` | P | `--clear-shader-cache  R  Clear the shader_cache directory at launch, so it's re-generated.` |
| (drivers named in prose) | P | `--display-driver <driver>  R  Display driver (and rendering driver) ["windows" ("vulkan", "d3d12", "opengl3", "opengl3_angle", "dummy"), "headless" ("dummy")].` |
| `--gpu-profile` (the flag itself is not written in the documents; R section 4 speaks of "the engine's own GPU profile output") | R (prose) | `--gpu-profile  R  Show a GPU profile of the tasks that took the most time during frame rendering.` |

**Not engine flags.** The following words also start with dashes in the documents. They are user arguments of
project scenes, read after the `--` separator, and are defined by plan section 7.4 and by the task definitions,
not by the engine: `--preset`, `--quality`, `--render-scale`, `--warmup`, `--duration`, `--seed`, `--capture`,
`--smoke-frames`. None of them is implemented yet. `-a` (A) belongs to the shell command `ls -a`.

## 6. Other engine behaviour that the documents rely on

| Statement | Used in | Evidence |
|---|---|---|
| The engine writes a new section `[debug]` with `gdscript/warnings/untyped_declaration=2` between `[application]` and `[display]`, and the two viewport keys before `window/stretch/mode` | P (TD-010, TD-012, A-018) | PROBE block `SETTINGS_ORDER`; file `settings_order_probe.godot`. Verified for `ProjectSettings.save_custom` only |
| A warning at level 2 prints `SCRIPT ERROR: Parse Error: ... (Warning treated as error.)` | P (A-014) | PROBE lines between `CONTROL_ERROR_TEXT_BEGIN` and `CONTROL_ERROR_TEXT_END` |
| A folder with `.gdignore` is skipped by the importer, and scripts in it still run with `-s` | P, A | Audit section 9; plan section 2.4; both probes of this task ran from such a folder |
| The engine version string `4.8.stable.steam.6b1d9928d` | P | First line of every command output in `COMMANDS.md` (`Godot Engine v4.8.stable.steam.6b1d9928d`) |
| The 3D physics server has no method with which a script advances the physics simulation by one step | P (TD-004, context and Links) | Search of the reference, `COMMANDS.md` section 10: among the files `PhysicsServer*.xml` the pattern `method name="[a-z_]*step[a-z_]*"` matches only `PhysicsServer2DExtension.xml:936` and `PhysicsServer3DExtension.xml:1328`, the method `_step` with `qualifiers="virtual required"` (a method that an implementation of a physics server provides, not one that a game script calls). In `PhysicsServer3D.xml`, `PhysicsServer2D.xml`, `SceneTree.xml`, `Engine.xml` and `PhysicsDirectSpaceState3D.xml` the wider pattern `method name="[a-z_]*(step\|simulat\|advance\|flush\|iterat\|sync)[a-z_]*"` matches only `body_set_state_sync_callback` and the two `soft_body_*_simulation_precision` methods. The reference has no descriptions (KI-025), so this is a statement about method names |
| `export_presets.cfg` is the file in which the engine looks up an export preset | A (section 1.1, as a file name) | Help line `--export-release <preset> <path>  E  Export the project in release mode using the given preset and output path. The preset name should match one defined in "export_presets.cfg".` (`COMMANDS.md` section 7). No export was made by this task |

## 7. Steam

No Steam class, method, signal or setting is named in the three documents. `SteamService` is the name of a
project module taken from MASTER section 15; the names probe lists it under `OTHER_CAPITALISED`, which means
that the running engine has no class of that name. The documents state only what `docs/REPOSITORY_AUDIT.md`
section 3.5 found: no binding is installed.

## 8. Names that are not engine API

For completeness: the remaining tokens of the lists `OTHER_CAPITALISED` and `LOWER_CASE` are project names
proposed by the documents (`InputFrame`, `RacerState`, `RaceState`, `RaceEvent`, `RaceSetup`, `RaceSimulation`,
`SimulationConfig`, `NetTransport`, `LoopbackTransport`, `EnetTransport`, `MovementConfig`, `FlowConfig` and the
other names of 01, 03 and 07), field names of those proposals, folder names, setting values (`canvas_items`,
`expand`), commit ids, file names (`CLAUDE.md`, `COMMANDS.md`, `README.md`) and labels of probe output
(`CONTROL`, `HINT`, `RNG`). None of them exists as code.

The two assumptions that the review of session 3 added to the plan use only names that are listed above: A-033
(`class_name`, `-s`) and A-034 (`OS.is_debug_build`). Both are marked unverified in the plan.
