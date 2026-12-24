"""01-placeholder-racer-rig: probe of the Blender API that the generator relies on (evidence only).

Usage (repository root):
  tools/dev/blender --python development/autonomy/evidence/01-placeholder-racer-rig/blender_api_probe.py

It prints facts and writes nothing: the version, the options of the glTF exporter that the generator
sets, and how an action is assigned and stashed in this release. No absolute path is printed.
"""

import sys

import bpy

WANTED = (
    "export_format", "export_animation_mode", "export_animations", "export_force_sampling",
    "export_frame_range", "export_nla_strips", "export_anim_single_armature", "export_yup",
    "export_apply", "export_skins", "export_def_bones", "export_rest_position_armature",
    "export_optimize_animation_size", "export_optimize_animation_keep_anim_armature",
    "export_materials", "export_tangents", "export_normals", "export_texcoords",
    "export_vertex_color", "export_all_vertex_colors", "export_extras", "export_cameras",
    "export_lights", "export_copyright", "use_selection", "export_bake_animation",
    "export_anim_slide_to_zero", "export_negative_frame", "export_reset_pose_bones",
    "export_current_frame", "export_morph", "export_influence_nb", "export_all_influences",
    "export_merge_animation", "export_action_filter", "export_pointer_animation",
    "export_shared_accessors", "export_try_sparse_sk", "export_leaf_bone",
    "export_hierarchy_flatten_bones", "export_armature_object_remove", "export_attributes",
)


def main():
    print("PROBE version=%s background=%s factory=%s" % (
        bpy.app.version_string, bpy.app.background, bpy.app.factory_startup))
    properties = bpy.ops.export_scene.gltf.get_rna_type().properties
    names = sorted(prop.identifier for prop in properties)
    print("PROBE gltf_option_count=%d" % len(names))
    for name in WANTED:
        if name not in properties:
            print("PROBE option %s: MISSING" % name)
            continue
        prop = properties[name]
        text = "PROBE option %s: type=%s default=%r" % (name, prop.type, getattr(prop, "default", None))
        if prop.type == "ENUM":
            text += " items=%s" % ",".join(item.identifier for item in prop.enum_items)
        print(text)
    print("PROBE anim_options=%s" % ",".join(n for n in names if "anim" in n or "nla" in n))

    armature = bpy.data.armatures.new("ProbeArmature")
    rig = bpy.data.objects.new("ProbeRig", armature)
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    bone = armature.edit_bones.new("a")
    bone.head = (0.0, 0.0, 0.0)
    bone.tail = (0.0, 0.0, 1.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.animation_data_create()
    action = bpy.data.actions.new("first")
    print("PROBE action_has slots=%s layers=%s fcurves=%s id_root=%s" % (
        hasattr(action, "slots"), hasattr(action, "layers"), hasattr(action, "fcurves"),
        hasattr(action, "id_root")))
    rig.animation_data.action = action
    print("PROBE animdata_has action_slot=%s action_suitable_slots=%s" % (
        hasattr(rig.animation_data, "action_slot"),
        hasattr(rig.animation_data, "action_suitable_slots")))
    pose_bone = rig.pose.bones["a"]
    pose_bone.rotation_mode = "QUATERNION"
    pose_bone.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
    done = pose_bone.keyframe_insert("rotation_quaternion", frame=1)
    pose_bone.location = (0.0, 0.1, 0.0)
    pose_bone.keyframe_insert("location", frame=1)
    print("PROBE keyframe_insert=%s action_after=%s frame_range=%s" % (
        done, rig.animation_data.action.name, tuple(rig.animation_data.action.frame_range)))
    if hasattr(action, "slots"):
        print("PROBE slots=%s" % [(slot.name_display, slot.target_id_type) for slot in action.slots])
        slot = rig.animation_data.action_slot
        print("PROBE action_slot=%s" % (slot.name_display if slot else None))
    if hasattr(action, "layers"):
        for layer in action.layers:
            for strip in layer.strips:
                bags = getattr(strip, "channelbags", None)
                count = sum(len(bag.fcurves) for bag in bags) if bags is not None else -1
                print("PROBE layer=%s strip_type=%s fcurves=%d" % (layer.name, strip.type, count))
    if hasattr(action, "fcurves"):
        print("PROBE legacy_fcurves=%d" % len(action.fcurves))
    track = rig.animation_data.nla_tracks.new()
    track.name = "first"
    strip = track.strips.new("first", 1, action)
    print("PROBE nla_strip=%s action=%s has_slot=%s" % (
        strip.name, strip.action.name, hasattr(strip, "action_slot")))
    if hasattr(strip, "action_slot"):
        print("PROBE nla_strip_slot=%s" % (strip.action_slot.name_display if strip.action_slot else None))
    rig.animation_data.action = None
    print("PROBE cleared_action=%s tracks=%d" % (rig.animation_data.action, len(rig.animation_data.nla_tracks)))
    material = bpy.data.materials.new("ProbeMaterial")
    print("PROBE material node_tree=%s has_use_nodes=%s diffuse=%s" % (
        material.node_tree is not None, hasattr(material, "use_nodes"),
        tuple(round(v, 3) for v in material.diffuse_color)))
    if material.node_tree is not None:
        print("PROBE material_nodes=%s" % sorted(node.bl_idname for node in material.node_tree.nodes))
    print("PROBE_DONE")
    return 0


if __name__ == "__main__":
    sys.exit(main())
