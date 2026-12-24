# Commands of task `01-placeholder-racer-rig`

State of this file: session 1 (2026-12-24), task **not finished**. Session 1 read the plan and the code,
made one probe run of Blender and wrote the design into the handover. No asset, no game code and no test
exists yet. Every command that was run is below with its real output.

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
