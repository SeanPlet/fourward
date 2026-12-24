# Commands of task `01-placeholder-racer-rig`

State of this file: end of session 3 (2026-12-24), task **not finished**. Session 1 read the plan and the
code and made one probe run of Blender. Session 2 left no record (section 2). Session 3 ran the generator
twice, the editor import twice with probes, and filtered test runs (section 3). The full test run, the
captures and the rendered runs are still to come. Every command that was run is below with its real output.

Rule for this file: absolute paths that Blender prints are replaced by `<repo>` (the remote is public,
D-003). Nothing else in an output is changed.

## 1. Session 1

### 1.1 Probe of the Blender API that the generator will rely on

Script: `development/autonomy/evidence/01-placeholder-racer-rig/blender_api_probe.py` (it writes no file).

Command:

```
tools/dev/blender --python development/autonomy/evidence/01-placeholder-racer-rig/blender_api_probe.py
```

Exit code 0. Output (one absolute path replaced by `<repo>`):

```
00:05.266  bpy.rna          | WARNING current value '0' matches no enum in 'EnumProperty', 'export_format', 'default'
<repo>\development\autonomy\evidence\01-placeholder-racer-rig\blender_api_probe.py:96: DeprecationWarning: 'Material.use_nodes' is expected to be removed in Blender 6.0
  material.node_tree is not None, hasattr(material, "use_nodes"),
Blender 5.3.0 (hash 02f0899d78e3 built 2026-11-10 01:33:43)
PROBE version=5.3.0 background=True factory=True
PROBE gltf_option_count=116
PROBE option export_format: type=ENUM default='' items=
PROBE option export_animation_mode: type=ENUM default='ACTIONS' items=ACTIONS,ACTIVE_ACTIONS,BROADCAST,NLA_TRACKS,SCENE
PROBE option export_animations: type=BOOLEAN default=True
PROBE option export_force_sampling: type=BOOLEAN default=True
PROBE option export_frame_range: type=BOOLEAN default=False
PROBE option export_nla_strips: type=BOOLEAN default=True
PROBE option export_anim_single_armature: type=BOOLEAN default=True
PROBE option export_yup: type=BOOLEAN default=True
PROBE option export_apply: type=BOOLEAN default=False
PROBE option export_skins: type=BOOLEAN default=True
PROBE option export_def_bones: type=BOOLEAN default=False
PROBE option export_rest_position_armature: type=BOOLEAN default=True
PROBE option export_optimize_animation_size: type=BOOLEAN default=True
PROBE option export_optimize_animation_keep_anim_armature: type=BOOLEAN default=True
PROBE option export_materials: type=ENUM default='EXPORT' items=EXPORT,PLACEHOLDER,VIEWPORT,NONE
PROBE option export_tangents: type=BOOLEAN default=False
PROBE option export_normals: type=BOOLEAN default=True
PROBE option export_texcoords: type=BOOLEAN default=True
PROBE option export_vertex_color: type=ENUM default='MATERIAL' items=MATERIAL,ACTIVE,NAME,NONE
PROBE option export_all_vertex_colors: type=BOOLEAN default=True
PROBE option export_extras: type=BOOLEAN default=False
PROBE option export_cameras: type=BOOLEAN default=False
PROBE option export_lights: type=BOOLEAN default=False
PROBE option export_copyright: type=STRING default=''
PROBE option use_selection: type=BOOLEAN default=False
PROBE option export_bake_animation: type=BOOLEAN default=False
PROBE option export_anim_slide_to_zero: type=BOOLEAN default=False
PROBE option export_negative_frame: type=ENUM default='SLIDE' items=SLIDE,CROP
PROBE option export_reset_pose_bones: type=BOOLEAN default=True
PROBE option export_current_frame: type=BOOLEAN default=False
PROBE option export_morph: type=BOOLEAN default=True
PROBE option export_influence_nb: type=INT default=4
PROBE option export_all_influences: type=BOOLEAN default=False
PROBE option export_merge_animation: type=ENUM default='ACTION' items=NLA_TRACK,ACTION,NONE
PROBE option export_action_filter: type=BOOLEAN default=False
PROBE option export_pointer_animation: type=BOOLEAN default=False
PROBE option export_shared_accessors: type=BOOLEAN default=False
PROBE option export_try_sparse_sk: type=BOOLEAN default=True
PROBE option export_leaf_bone: type=BOOLEAN default=False
PROBE option export_hierarchy_flatten_bones: type=BOOLEAN default=False
PROBE option export_armature_object_remove: type=BOOLEAN default=False
PROBE option export_attributes: type=BOOLEAN default=False
PROBE anim_options=export_anim_scene_split_object,export_anim_single_armature,export_anim_slide_to_zero,export_animation_mode,export_animations,export_bake_animation,export_convert_animation_pointer,export_extra_animations,export_merge_animation,export_morph_animation,export_nla_strips,export_nla_strips_merged_animation_name,export_optimize_animation_keep_anim_armature,export_optimize_animation_keep_anim_object,export_optimize_animation_size,export_pointer_animation
PROBE action_has slots=True layers=True fcurves=False id_root=False
PROBE animdata_has action_slot=True action_suitable_slots=True
PROBE keyframe_insert=True action_after=first frame_range=(1.0, 1.0)
PROBE slots=[('ProbeRig', 'OBJECT')]
PROBE action_slot=ProbeRig
PROBE layer=Layer strip_type=KEYFRAME fcurves=7
PROBE nla_strip=first action=first has_slot=True
PROBE nla_strip_slot=ProbeRig
PROBE cleared_action=None tracks=1
PROBE material node_tree=True has_use_nodes=True diffuse=(0.8, 0.8, 0.8, 1.0)
PROBE material_nodes=['ShaderNodeBsdfPrincipled', 'ShaderNodeOutputMaterial']
PROBE_DONE
```

What it shows, and what it does not:

- Blender 5.3.0 runs the script in background mode with factory settings.
- The glTF exporter offers the animation modes `ACTIONS`, `ACTIVE_ACTIONS`, `BROADCAST`, `NLA_TRACKS` and
  `SCENE`; every option that the generator plans to set exists under the name tried.
- Actions are slotted in this release: an `Action` has `slots` and `layers` and no `fcurves`. A key set
  with `keyframe_insert` on a pose bone makes a slot named after the object and assigns it; an NLA strip
  made from that action takes the slot by itself.
- A new material has a node tree with a Principled BSDF at once. Reading `Material.use_nodes` prints a
  deprecation warning that holds an absolute path: the generator must not touch that property.
- The first line is a warning of the property system about the default of `export_format`, caused by the
  probe reading the properties of the operator; no export was made.
- **Not shown by this probe:** an export of several actions in one file, materials in the exported file,
  a humanoid rig, whether two exports give the same bytes, and anything about the editor import in Godot.

### 1.2 What was not run in session 1

`tools/dev/import`, `tools/dev/run_tests`, any generator run, any rendered run. Session 1 changed nothing
that the engine reads: it added the empty file `asset_sources/.gdignore` and files under `development/`,
which has its own `.gdignore`.

## 2. Session 2 (no record)

Session 2 was stopped by the usage limit of its account after 14 minutes (supervisor log
`development/autonomy/RUN_LOG.jsonl`, event `session_end` of run `20261224T153428Z-01-placeholder-racer-rig-s2`,
outcome `quota`). It left the generator script, a `.glb`, the report file and the licence rows in
`docs/ASSET_LICENSES.md` on disk, but no output in this file and no handover. Nothing it may have run is
taken as evidence: session 3 ran every step again (section 3).

## 3. Session 3

### 3.1 Generator, run 1

Command (the wrapper adds `--background --factory-startup`):

```
tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py
```

Exit code 0. Whole output (no path of the user in it; the two `INFO` paths are Blender's install folder):

```
RACER_GEN blender=5.3.0 fps=30
RACER_GEN rest parts=24 vertices=400 faces=416 x=[-0.295,0.295] y=[-0.115,0.200] z=[0.000,1.800]
RACER_GEN clip name=idle frames=60 seconds=2.0000 loop=1 ground=frame x=[-0.394,0.394] y=[-0.104,0.247] z=[-0.000,1.793] blender_difference_m=4.81e-07
RACER_GEN clip name=run frames=12 seconds=0.4000 loop=1 ground=cycle x=[-0.334,0.334] y=[-0.630,0.608] z=[0.000,1.869] blender_difference_m=5.09e-07
RACER_GEN clip name=jump frames=9 seconds=0.3000 loop=0 ground=cycle x=[-0.411,0.451] y=[-0.468,0.795] z=[0.000,1.834] blender_difference_m=5.36e-07
RACER_GEN clip name=fall frames=12 seconds=0.4000 loop=1 ground=cycle x=[-0.839,0.839] y=[-0.137,0.304] z=[-0.000,1.851] blender_difference_m=3.38e-07
RACER_GEN clip name=land frames=6 seconds=0.2000 loop=0 ground=frame x=[-0.709,0.709] y=[-0.630,0.533] z=[-0.000,1.769] blender_difference_m=3.82e-07
RACER_GEN clip name=slide frames=15 seconds=0.5000 loop=1 ground=frame x=[-0.656,0.607] y=[-0.805,0.954] z=[-0.000,0.691] blender_difference_m=4.66e-07
RACER_GEN clip name=stumble frames=10 seconds=0.3333 loop=0 ground=frame x=[-0.571,0.618] y=[-0.765,0.764] z=[-0.000,1.756] blender_difference_m=5.33e-07
RACER_GEN clip name=crash frames=18 seconds=0.6000 loop=0 ground=frame x=[-0.816,0.816] y=[-1.120,0.642] z=[-0.000,1.782] blender_difference_m=5.36e-07
RACER_GEN clip name=recover frames=15 seconds=0.5000 loop=0 ground=frame x=[-0.421,0.422] y=[-1.120,0.613] z=[-0.000,1.744] blender_difference_m=4.48e-07
INFO Draco is available, use library at C:\Program Files\Blender Foundation\Blender 5.3\blender.shared\bf_intern_draco_bridge.dll
INFO MeshOptimizer is available, use library at C:\Program Files\Blender Foundation\Blender 5.3\blender.shared\bf_intern_meshopt_bridge.dll
18:14:32 | INFO: Starting glTF 2.0 export
18:14:32 | INFO: Extracting primitive: BodyMesh
18:14:32 | INFO: Primitives created: 4
18:14:33 | INFO: Finished glTF 2.0 export in 0.6732666492462158 s
Blender 5.3.0 (hash 02f0899d78e3 built 2026-11-10 01:33:43)

RACER_GEN file=assets/characters/placeholder_racer.glb bytes=159480 sha256=6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9
RACER_GEN counts meshes=1 surfaces=4 triangles=704 vertices=656 materials=4 skins=1 bones=15 clips=9 nodes=17 textures=0 images=0 external_uris=0
RACER_GEN materials=accent,dark,skin,boot
RACER_GEN bones=root,hips,spine,chest,head,upper_arm_l,lower_arm_l,upper_arm_r,lower_arm_r,upper_leg_l,lower_leg_l,foot_l,upper_leg_r,lower_leg_r,foot_r
RACER_GEN nodes=head,lower_arm_l,upper_arm_l,lower_arm_r,upper_arm_r,chest,spine,foot_l,lower_leg_l,upper_leg_l,foot_r,lower_leg_r,upper_leg_r,hips,root,Body,Rig
RACER_GEN generator_string=Khronos glTF Blender I/O v5.3.43
RACER_GEN glb_clip name=crash seconds=0.600000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=fall seconds=0.400000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=idle seconds=2.000000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=jump seconds=0.300000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=land seconds=0.200000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=recover seconds=0.500000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=run seconds=0.400000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=slide seconds=0.500000 channels=45 rotation=15 translation=15 scale=15
RACER_GEN glb_clip name=stumble seconds=0.333333 channels=45 rotation=15 translation=15 scale=15
RACER_GEN report=asset_sources/characters/placeholder_racer/placeholder_racer_report.json
RACER_GEN_OK
```

What it shows:

- The generator builds 24 parts (400 vertices, 416 faces) of exactly 1.80 m height on the ground and
  0.59 m width, keys nine clips and checks each one against Blender's own deformation of the mesh (largest
  difference 5.4e-07 m), so the poses in the file are the poses the script computed.
- `slide` stays at 0.691 m, under the sliding volume of 0.70 m; no clip goes below the ground (the `-0.000`
  values are rounding of numbers below 1e-6 in size).
- The written file, read back by the script: **159 480 bytes** (0.15 MB, far under 25 MB), one mesh with
  **4 surfaces**, **704 triangles**, 656 vertices, **4 materials** (`accent`, `dark`, `skin`, `boot`), one skin
  of **15 bones**, **9 clips** with the exact names and lengths 0.2 s to 2.0 s, no texture, no image, no external
  URI (self-contained). Each clip has 45 channels (rotation, translation and scale of the 15 bones: the
  exporter keeps every channel of an animated armature, option `export_optimize_animation_keep_anim_armature`).
- The exporter writes one glTF animation per NLA track (`export_animation_mode="ACTIONS"` with the actions
  stashed on tracks of their names): several clips in one file work in Blender 5.3. This settles the open
  question of session 1.

### 3.2 Generator, run 2, and the comparison of the two runs

The same command again (it overwrites the asset and the report):

```
tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py
```

Exit code 0. The output is the same as in 3.1, line for line, except the clock times of the exporter's `INFO`
lines (`18:14:42` to `18:14:43`, `Finished glTF 2.0 export in 0.7061765193939209 s`). The result line:

```
RACER_GEN file=assets/characters/placeholder_racer.glb bytes=159480 sha256=6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9
```

Run 1: `6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9`, 159 480 bytes.
Run 2: `6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9`, 159 480 bytes.
**Equal: the generator is deterministic.** (The report file that session 2 left held the same SHA-256 and
size, so a third, earlier run gave the same bytes too; that run has no recorded output.) The clock times
appear only in the console output, not in the file.

### 3.3 First editor import, with the default settings

```
tools/dev/import
```

Exit code 0. Whole output (the terminal colour codes are shown as the tool printed them):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] [90m[1mfirst_scan_filesystem[22m | Started Project initialization (5 steps)[39m[0m
[   0% ] [90m[1mfirst_scan_filesystem[22m | Scanning file structure...[39m[0m
[  16% ] [90m[1mfirst_scan_filesystem[22m | Loading global class names...[39m[0m
[  33% ] [90m[1mfirst_scan_filesystem[22m | Verifying GDExtensions...[39m[0m
[  50% ] [90m[1mfirst_scan_filesystem[22m | Creating autoload scripts...[39m[0m
[  66% ] [90m[1mfirst_scan_filesystem[22m | Initializing plugins...[39m[0m
[  83% ] [90m[1mfirst_scan_filesystem[22m | Starting file scan...[39m[0m
[92m[ DONE ][39m [1mfirst_scan_filesystem[22m
[0m
[   0% ] [90m[1mreimport[22m | Started (Re)Importing Assets (1 steps)[39m[0m
[   0% ] [90m[1mreimport[22m | Preparing files to reimport...[39m[0m
[   0% ] [90m[1mreimport[22m | Executing pre-reimport operations...[39m[0m
[   0% ] [90m[1mreimport[22m | placeholder_racer.glb[39m[0m
[   0% ] [90m[1mimport[22m | Started Import Scene (104 steps)[39m[0m
[   0% ] [90m[1mimport[22m | Importing Scene...[39m[0m
[   1% ] [90m[1mimport[22m | Running Custom Script...[39m[0m
[  99% ] [90m[1mimport[22m | Saving...[39m[0m
[92m[ DONE ][39m [1mimport[22m
[0m
[  50% ] [90m[1mreimport[22m | Finalizing Asset Import...[39m[0m
[92m[ DONE ][39m [1mreimport[22m
[0m
[   0% ] [90m[1mreimport[22m | Started (Re)Importing Assets (1 steps)[39m[0m
[   0% ] [90m[1mreimport[22m | Executing post-reimport operations...[39m[0m
[92m[ DONE ][39m [1mreimport[22m
[0m
[   0% ] [90m[1mloading_editor_layout[22m | Started Loading editor (5 steps)[39m[0m
[   0% ] [90m[1mloading_editor_layout[22m | Loading editor layout...[39m[0m
[  16% ] [90m[1mloading_editor_layout[22m | Loading docks...[39m[0m
[  33% ] [90m[1mloading_editor_layout[22m | Reopening scenes...[39m[0m
[  50% ] [90m[1mloading_editor_layout[22m | Loading central editor layout...[39m[0m
[  66% ] [90m[1mloading_editor_layout[22m | Loading plugin window layout...[39m[0m
[  83% ] [90m[1mloading_editor_layout[22m | Editor layout ready.[39m[0m
[92m[ DONE ][39m [1mloading_editor_layout[22m
[0m
```

No `ERROR`, `WARNING`, `SCRIPT ERROR:` or `Parse Error:` line. The editor imported the one new file
(`placeholder_racer.glb`, "Import Scene") and wrote `assets/characters/placeholder_racer.glb.import`
(47 lines; `importer="scene"`, `type="PackedScene"`, `uid="uid://kkci3f4p2m2n"`, the defaults of the scene
importer, among them `meshes/generate_lods=true`, `animation/fps=30`, `animation/remove_immutable_tracks=true`,
`_subresources={}`).

```
git status --short --untracked-files=all
```

Output:

```
 M development/autonomy/HANDOVER.md
 M development/autonomy/RECOVERY_MANIFEST.json
 M development/autonomy/RUN_LOG.jsonl
 M development/autonomy/reports/FINAL_REPORT.md
 M development/autonomy/tasks.json
 M docs/ASSET_LICENSES.md
?? asset_sources/.gdignore
?? asset_sources/characters/placeholder_racer/generate_placeholder_racer.py
?? asset_sources/characters/placeholder_racer/placeholder_racer_report.json
?? assets/characters/placeholder_racer.glb
?? assets/characters/placeholder_racer.glb.import
?? development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md
?? development/autonomy/evidence/01-placeholder-racer-rig/blender_api_probe.py
?? development/autonomy/handovers/01-placeholder-racer-rig.md
```

Only expected files: the five supervisor files (modified by the supervisor, not by this task), the licence
register of session 2, the generator, its report, the asset and its import file, and this task's evidence
and handover. The import wrote nothing else into the tree (its products are under the ignored `.godot/`).

### 3.4 What the editor import made of the file (probe 1)

Probe script `development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd` (writes no file):

```
tools/dev/godot --headless -s res://development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd
```

Exit code 0. Whole output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

PROBE resource_class=PackedScene
PROBE node placeholder_racer (Node3D)
PROBE node   Rig (Node3D)
PROBE node     Skeleton3D (Skeleton3D)
PROBE node       Body (MeshInstance3D)
PROBE node   AnimationPlayer (AnimationPlayer)
PROBE skeleton path=Rig/Skeleton3D bones=15 root<-,hips<root,spine<hips,chest<spine,head<chest,upper_arm_l<chest,lower_arm_l<upper_arm_l,upper_arm_r<chest,lower_arm_r<upper_arm_r,upper_leg_l<hips,lower_leg_l<upper_leg_l,foot_l<lower_leg_l,upper_leg_r<hips,lower_leg_r<upper_leg_r,foot_r<lower_leg_r
PROBE mesh path=Rig/Skeleton3D/Body class=ArrayMesh surfaces=4 triangles=704 skin=true skeleton=.. materials=accent:StandardMaterial3D,dark:StandardMaterial3D,skin:StandardMaterial3D,boot:StandardMaterial3D
PROBE skin binds=15
PROBE player path=AnimationPlayer root_node=.. libraries=[&""]
PROBE clip name=crash length=0.600000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=fall length=0.400000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=idle length=2.000000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=jump length=0.300000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=land length=0.200000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=recover length=0.500000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=run length=0.400000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=slide length=0.500000 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=stumble length=0.333333 loop_mode=0 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE_DONE
```

What it shows: **the editor import gives a usable skeleton and usable animations** (KI-014, A-027):

- The imported scene is `placeholder_racer (Node3D)` with `Rig (Node3D)` > `Skeleton3D` > `Body
  (MeshInstance3D)`, and an `AnimationPlayer` beside `Rig`.
- One `Skeleton3D` with the 15 bones of the generator and their parents as built.
- `Body` is an `ArrayMesh` of 4 surfaces and 704 triangles with a `Skin` of 15 binds; its four materials are
  `StandardMaterial3D` resources named `accent`, `dark`, `skin`, `boot`.
- The `AnimationPlayer` has one library (the default `""`) with the nine clips; each length equals the
  generator's (0.2 s to 2.0 s). Each clip has 15 tracks: one position track (type 1) of `hips` and 14 rotation
  tracks (type 2), on the paths `Rig/Skeleton3D:<bone>`. The 45 channels of the file became 15 tracks because
  `animation/remove_immutable_tracks=true` drops the channels that never change (all scales, the translations
  of every bone but `hips`, the rotation of `root`).
- With the defaults, every clip has `loop_mode` 0 (none): glTF has no loop flag.

### 3.5 Import settings chosen, second import, probe 2 and 3

Two settings were changed by editing `assets/characters/placeholder_racer.glb.import` (the editor's own
format; no interactive editor exists here):

- `meshes/generate_lods=false`: a 704-triangle temporary figure needs no LOD; LODs of characters are a matter
  of the measured budgets of later phases.
- `_subresources={"animations": {"fall"|"idle"|"run"|"slide": {"settings/loop_mode": 1}}}`: the four clips that
  are loops get `Animation.LOOP_LINEAR`; the five one-shots stay at 0.

Every other setting stays at its default (listed in 3.3), notably `animation/fps=30` (equal to the
generator's 30 frames per second), `animation/remove_immutable_tracks=true`, `materials/extract=0` (the four
materials stay inside the imported scene; the colour variants are made at run time) and `nodes/root_type=""`.

```
tools/dev/import
```

Exit code 0. Whole output:

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] [90m[1mfirst_scan_filesystem[22m | Started Project initialization (5 steps)[39m[0m
[   0% ] [90m[1mfirst_scan_filesystem[22m | Scanning file structure...[39m[0m
[  16% ] [90m[1mfirst_scan_filesystem[22m | Loading global class names...[39m[0m
[  33% ] [90m[1mfirst_scan_filesystem[22m | Verifying GDExtensions...[39m[0m
[  50% ] [90m[1mfirst_scan_filesystem[22m | Creating autoload scripts...[39m[0m
[  66% ] [90m[1mfirst_scan_filesystem[22m | Initializing plugins...[39m[0m
[  83% ] [90m[1mfirst_scan_filesystem[22m | Starting file scan...[39m[0m
[92m[ DONE ][39m [1mfirst_scan_filesystem[22m
[0m
[   0% ] [90m[1mreimport[22m | Started (Re)Importing Assets (1 steps)[39m[0m
[   0% ] [90m[1mreimport[22m | Preparing files to reimport...[39m[0m
[   0% ] [90m[1mreimport[22m | Executing pre-reimport operations...[39m[0m
[   0% ] [90m[1mpreload_reimporting_scene[22m | Started Preparing scenes for reload (1 steps)[39m[0m
[   0% ] [90m[1mpreload_reimporting_scene[22m | Analyzing scene [empty][39m[0m
[  50% ] [90m[1mpreload_reimporting_scene[22m | Preparation done.[39m[0m
[92m[ DONE ][39m [1mpreload_reimporting_scene[22m
[0m
[   0% ] [90m[1mreimport[22m | placeholder_racer.glb[39m[0m
[   0% ] [90m[1mimport[22m | Started Import Scene (104 steps)[39m[0m
[   0% ] [90m[1mimport[22m | Importing Scene...[39m[0m
[   1% ] [90m[1mimport[22m | Running Custom Script...[39m[0m
[  99% ] [90m[1mimport[22m | Saving...[39m[0m
[92m[ DONE ][39m [1mimport[22m
[0m
[  50% ] [90m[1mreimport[22m | Finalizing Asset Import...[39m[0m
[92m[ DONE ][39m [1mreimport[22m
[0m
[   0% ] [90m[1mreimport[22m | Started (Re)Importing Assets (1 steps)[39m[0m
[   0% ] [90m[1mreimport[22m | Executing post-reimport operations...[39m[0m
[92m[ DONE ][39m [1mreimport[22m
[0m
[   0% ] [90m[1mloading_editor_layout[22m | Started Loading editor (5 steps)[39m[0m
[   0% ] [90m[1mloading_editor_layout[22m | Loading editor layout...[39m[0m
[  16% ] [90m[1mloading_editor_layout[22m | Loading docks...[39m[0m
[  33% ] [90m[1mloading_editor_layout[22m | Reopening scenes...[39m[0m
[  50% ] [90m[1mloading_editor_layout[22m | Loading central editor layout...[39m[0m
[  66% ] [90m[1mloading_editor_layout[22m | Loading plugin window layout...[39m[0m
[  83% ] [90m[1mloading_editor_layout[22m | Editor layout ready.[39m[0m
[92m[ DONE ][39m [1mloading_editor_layout[22m
[0m
```

**An edited `.import` file triggers a re-import** (the line `reimport | placeholder_racer.glb`; the source
file itself had not changed): this open question of session 1 is answered by the experiment.

Probe 2 (the same probe command as 3.4), exit code 0: the same output as probe 1 except four lines:

```
PROBE clip name=fall length=0.400000 loop_mode=1 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=idle length=2.000000 loop_mode=1 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=run length=0.400000 loop_mode=1 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
PROBE clip name=slide length=0.500000 loop_mode=1 tracks=15 types={ "1": 1, "2": 14 } first_paths=Rig/Skeleton3D:hips,Rig/Skeleton3D:hips,Rig/Skeleton3D:spine
```

The loop modes arrived. The re-import also **rewrote the `.import` file**: the editor writes every option
of each animation subresource with its default, including 256 slices of 8 keys each (`slice_1/end_frame` to
`slice_256/start_frame`). The probe was extended by one line that prints the sizes (probe 3, the same
command, exit code 0; the other lines unchanged):

```
PROBE files glb_bytes=159480 glb_sha256=6d55a5f76e2ade5a9c7763e2367a298fff5bf1fcd113883da68dee11ee67acc9 import_bytes=279118 import_lines=8273
```

So the import file grew from 47 lines to **8 273 lines and 279 118 bytes** for four looped clips. It is text,
far under 25 MB, and the same settings give the same text, so it is kept; to be recorded as
`docs/KNOWN_ISSUES.md` KI-053. The `.glb` is unchanged by the import (same SHA-256 as the generator printed).

### 3.6 Filtered test runs of session 3 (the full run was not made in session 3)

After the race screen took `RacerVisual`, `tools/dev/import` (exit 0; it registered the classes
`RaceScreen`, `RacerClipSelector`, `RacerVisual`; no error line), then:

```
tools/dev/run_tests -- --filter=race_screen
```

```
TEST_SUITE res://tests/app/test_game_manager.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/app/test_race_screen.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_boot_scene.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/camera/test_camera_avoidance.gd tests=1 failed=0 skipped=0
TESTS_DURATION run_msec=3523 since_engine_start_msec=3707
TESTS_INFO passed=14 skipped=0 engine_warnings=0 filter=race_screen
TESTS_SUMMARY suites=4 tests=14 failed=0
```

```
tools/dev/run_tests -- --filter=architecture
```

```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=10 failed=0 skipped=0
TESTS_DURATION run_msec=3664 since_engine_start_msec=3856
TESTS_INFO passed=29 skipped=0 engine_warnings=0 filter=architecture
TESTS_SUMMARY suites=3 tests=29 failed=0
```

`tools/dev/run_tests -- --filter=racers/`, first run: exit code 1, the new visual suite did not parse
(`Parse Error: Cannot find member "distance_to" in base "Color".` at `tests/racers/test_racer_visual.gd:118`);
the other three suites passed. After the fix, second run, exit code 0:

```
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
ERROR: RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the stand-in box is drawn instead
   at: push_error (core/variant/variant_utility.cpp:1024)
   GDScript backtrace (most recent call first):
       [0] configure (res://scripts/racers/racer_visual.gd:58)
       [1] test_without_a_model_the_box_is_drawn_and_the_reason_logged (res://tests/racers/test_racer_visual.gd:140)
       [2] _drive_case (res://tests/harness/runner.gd:199)
       [3] _run_case (res://tests/harness/runner.gd:168)
       [4] _run_suite (res://tests/harness/runner.gd:101)
       [5] run (res://tests/harness/runner.gd:59)
       [6] _run_suite (res://tests/harness/runner.gd:116)
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TESTS_DURATION run_msec=3466 since_engine_start_msec=3651
TESTS_INFO passed=23 skipped=0 engine_warnings=0 filter=racers/
TESTS_SUMMARY suites=4 tests=23 failed=0
```

The `ERROR:` line is the intended one of the fallback test (a model path that does not exist); the test
takes it with `take_engine_errors` and checks its text. **Not run in session 3:** the full default
`tools/dev/run_tests` (so the 60 s budget is unverified), every rendered run, every capture.

## 4. Session 4

### 4.1 First import of the session

```
tools/dev/import
```

Exit code 0. Output (colour codes as printed):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

[   0% ] [90m[1mfirst_scan_filesystem[22m | Started Project initialization (5 steps)[39m[0m
[   0% ] [90m[1mfirst_scan_filesystem[22m | Scanning file structure...[39m[0m
[  16% ] [90m[1mfirst_scan_filesystem[22m | Loading global class names...[39m[0m
[  33% ] [90m[1mfirst_scan_filesystem[22m | Verifying GDExtensions...[39m[0m
[  50% ] [90m[1mfirst_scan_filesystem[22m | Creating autoload scripts...[39m[0m
[  66% ] [90m[1mfirst_scan_filesystem[22m | Initializing plugins...[39m[0m
[  83% ] [90m[1mfirst_scan_filesystem[22m | Starting file scan...[39m[0m
[92m[ DONE ][39m [1mfirst_scan_filesystem[22m
[0m
[   0% ] [90m[1mupdate_scripts_classes[22m | Started Registering global classes... (7 steps)[39m[0m
[   0% ] [90m[1mupdate_scripts_classes[22m | RacerClipSelector[39m[0m
[  12% ] [90m[1mupdate_scripts_classes[22m | [39m[0m
[  25% ] [90m[1mupdate_scripts_classes[22m | [39m[0m
[  37% ] [90m[1mupdate_scripts_classes[22m | [39m[0m
[  50% ] [90m[1mupdate_scripts_classes[22m | [39m[0m
[  62% ] [90m[1mupdate_scripts_classes[22m | [39m[0m
[  75% ] [90m[1mupdate_scripts_classes[22m | [39m[0m
[92m[ DONE ][39m [1mupdate_scripts_classes[22m
[0m
[   0% ] [90m[1mloading_editor_layout[22m | Started Loading editor (5 steps)[39m[0m
[   0% ] [90m[1mloading_editor_layout[22m | Loading editor layout...[39m[0m
[  16% ] [90m[1mloading_editor_layout[22m | Loading docks...[39m[0m
[  33% ] [90m[1mloading_editor_layout[22m | Reopening scenes...[39m[0m
[  50% ] [90m[1mloading_editor_layout[22m | Loading central editor layout...[39m[0m
[  66% ] [90m[1mloading_editor_layout[22m | Loading plugin window layout...[39m[0m
[  83% ] [90m[1mloading_editor_layout[22m | Editor layout ready.[39m[0m
[92m[ DONE ][39m [1mloading_editor_layout[22m
[0m
```

No error line. Nothing was re-imported (the asset and its `.import` file had not changed since 3.5).

### 4.2 First full test run: one failure (line lengths)

```
tools/dev/run_tests
```

**Exit code 1.** 73 suites, 637 tests, 1 failed. The lines that matter, verbatim; every other `TEST_SUITE`
line of the output ended `failed=0 skipped=0`:

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://scripts/racers/racer_clip_selector.gd:101 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/architecture/architecture_scan.gd:429 has 102 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/racers/test_placeholder_racer_asset.gd:140 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/racers/test_racer_clip_selector.gd:41 has 101 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/racers/test_racer_visual.gd:97 has 105 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/racers/test_racer_visual.gd:170 has 103 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <6> (int)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
TEST_SUITE res://tests/racers/test_placeholder_racer_asset.gd tests=4 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_clip_selector.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_stand_in.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/racers/test_racer_visual.gd tests=6 failed=0 skipped=0
TESTS_DURATION run_msec=53174 since_engine_start_msec=53362
TESTS_INFO passed=636 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=73 tests=637 failed=1
```

The output also held three intended `ERROR:` blocks, each consumed by its test: `probe error of the error
log test` and `probe error after the log was removed` (`tests/app/test_scripted_race_runs.gd`, older than
this task) and `RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist; the
stand-in box is drawn instead` (the fallback test of 3.6). No `SCRIPT ERROR:` and no `Parse Error:` line.
The whole default run took **53.2 s** (budget 60 s).

The six lines were split with the Edit tool (no behaviour changed). Then:

```
tools/dev/run_tests -- --filter=hygiene
```

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=3831 since_engine_start_msec=4025
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 4.3 Capture fixture: import and headless test

New: `scripts/capture/racer_capture.gd`, `scenes/capture/racer_capture.tscn`,
`tests/capture/test_racer_capture.gd`. `tools/dev/import`: exit code 0, the same lines as 4.1 except that
the step `update_scripts_classes` printed `RacerClipSelector` on its 12 % line instead of its 0 % line; no
error line.

```
tools/dev/run_tests -- --filter=capture/
```

First run, **exit code 1**:

```
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_FAIL res://tests/capture/test_racer_capture.gd::test_the_fixture_poses_every_shot_and_plays_the_race_to_the_rear_view -- exit code of: RACER_CAPTURE_RESULT shots=14 saved=0 failed_checks=2 size=64x64 display=headless driver=d3d12 method=forward_plus out_dir=res://tests/capture/never_written.tmp: expected <0> (int) but got <1> (int)
TEST_FAIL_MORE res://tests/capture/test_racer_capture.gd::test_the_fixture_poses_every_shot_and_plays_the_race_to_the_rear_view -- report line: RACER_CAPTURE_RESULT shots=14 saved=0 failed_checks=2 size=64x64 display=headless driver=d3d12 method=forward_plus out_dir=res://tests/capture/never_written.tmp
TEST_FAIL_MORE res://tests/capture/test_racer_capture.gd::test_the_fixture_poses_every_shot_and_plays_the_race_to_the_rear_view -- the checks of r06 held: view=three-quarter clip=jump time=0.3000 length=0.3000 colors=#EF4444 shared=true camera=perspective:fov32.0,from:3.830/1.600/-3.214,to:0.000/0.850/0.000
TEST_FAIL_MORE res://tests/capture/test_racer_capture.gd::test_the_fixture_poses_every_shot_and_plays_the_race_to_the_rear_view -- the checks of r11 held: view=three-quarter clip=crash time=0.6000 length=0.6000 colors=#EF4444 shared=true camera=perspective:fov32.0,from:3.830/1.600/-3.214,to:0.000/0.850/0.000
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=1 skipped=0
TESTS_DURATION run_msec=5092 since_engine_start_msec=5277
TESTS_INFO passed=5 skipped=0 engine_warnings=0 filter=capture/
TESTS_SUMMARY suites=3 tests=6 failed=1
```

**What the failure showed (engine behaviour, now relied on):** the two shots that pose a clip that does not
loop at its very end (`jump` at 0.300 s, `crash` at 0.600 s) failed the first check of the fixture, which
read the player's `current_animation`. A clip that does not loop, sought to its end, **finishes**: the player
then reports no current animation, while the skeleton keeps the end pose. The check was replaced by a
stronger one: the skeleton holds the clip sampled at the time, track by track (`_pose_matches`: rotation dot
product at least 0.99999, position within 0.1 mm). `RacerVisual.pose` is not affected: it calls `play` and
`seek` every frame, so a finished clip is started and sought again. Second run, exit code 0:

```
TEST_SUITE res://tests/capture/test_camera_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_race_capture.gd tests=2 failed=0 skipped=0
TEST_SUITE res://tests/capture/test_racer_capture.gd tests=2 failed=0 skipped=0
TESTS_DURATION run_msec=5109 since_engine_start_msec=5295
TESTS_INFO passed=6 skipped=0 engine_warnings=0 filter=capture/
TESTS_SUMMARY suites=3 tests=6 failed=0
```

The headless test pins the counts that the studio reads from the imported resources (surfaces 4, triangles
704, materials 4, bones 15, skin binds 15, clips 9) and the tick of the race shot at 60 Hz (240).

### 4.4 Rendered captures at both sizes

```
tools/dev/capture res://scenes/capture/racer_capture.tscn --resolution 1920x1080 -- --out-dir=res://development/autonomy/evidence/01-placeholder-racer-rig/captures --log=res://development/autonomy/evidence/01-placeholder-racer-rig/racer_capture_1920x1080.log
```

Exit code 0. The first lines of the console and the last one (the 15 lines between them are in the log
file `racer_capture_1920x1080.log`, written by the fixture with the same text as the console):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
D3D12 12_0 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 3080 Ti

RACER_CAPTURE_MODEL scene=res://scenes/characters/placeholder_racer.tscn surfaces=4 triangles=704 materials=4(accent,dark,skin,boot) bones=15 skin_binds=15 clips=9(crash,fall,idle,jump,land,recover,run,slide,stumble)
...
RACER_CAPTURE_RESULT shots=14 saved=14 failed_checks=0 size=1920x1080 display=Windows driver=d3d12 method=forward_plus out_dir=res://development/autonomy/evidence/01-placeholder-racer-rig/captures
```

```
tools/dev/capture res://scenes/capture/racer_capture.tscn --resolution 1280x720 -- --out-dir=res://development/autonomy/evidence/01-placeholder-racer-rig/captures --log=res://development/autonomy/evidence/01-placeholder-racer-rig/racer_capture_1280x720.log
```

Exit code 0; the same lines with `_1280x720.png` and `size=1280x720`:

```
RACER_CAPTURE_RESULT shots=14 saved=14 failed_checks=0 size=1280x720 display=Windows driver=d3d12 method=forward_plus out_dir=res://development/autonomy/evidence/01-placeholder-racer-rig/captures
```

The race shot in both: `tick=240 race_seconds=1.000 s=9.093 lateral=0.000 speed=12.000 clip=run
time=0.3577 slot=0 colors=#EF4444 camera=behind:7.2,above:4.5,fov:62.0,pitch:15.5 check=ok`. Every file was
opened and is described in CAPTURES.md.

### 4.5 Commit of the captures

```
git rev-parse HEAD
```

```
9ca7e9ce8f4967e8c8841f1b219ed124b7819e86
```
