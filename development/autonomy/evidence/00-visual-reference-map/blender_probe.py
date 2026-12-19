"""00-visual-reference-map: Blender capability probe (evidence only, not game code, not an asset).

docs/ART_ASSET_PLAN.md plans every model, rig, animation and baked texture with the installed Blender, started
without a window by tools/dev/blender (--background --factory-startup). This probe checks the facts that plan
relies on:

  - which import and export operators are registered without any download (glTF, FBX);
  - which render engines can be selected;
  - a small skinned and animated mesh can be built by script and exported to a .glb file;
  - Cycles can bake ambient occlusion into an image in background mode;
  - a still image can be rendered in background mode (Cycles on the CPU, then the real-time engine);
  - numpy and the standard wave module are available in the bundled Python.

Usage (repository root):
  tools/dev/blender --python development/autonomy/evidence/00-visual-reference-map/blender_probe.py
      writes blender_probe.json and blender_probe_mesh.glb next to this script.

blender_probe_mesh.glb is a temporary probe file. glb_probe.gd (same folder) loads it with the engine and then
deletes it, so that no binary file stays in the repository.

Privacy: the script reads nothing outside the repository. It records no absolute path, no user or machine name,
no unique id and no environment variable. Every file it writes is next to this script.
"""

import json
import os
import re
import struct
import sys

import bpy
from mathutils import Vector

TASK_ID = "00-visual-reference-map"
HERE = os.path.dirname(os.path.abspath(__file__))
OUT_JSON = os.path.join(HERE, "blender_probe.json")
GLB_NAME = "blender_probe_mesh.glb"
GLB_PATH = os.path.join(HERE, GLB_NAME)
PNG_NAME = "blender_probe_render_tmp.png"
PNG_PATH = os.path.join(HERE, PNG_NAME)

ABSOLUTE_PATH = re.compile(r"[A-Za-z]:[\\/][^\s'\"]*")

results = {"task": TASK_ID, "checks": {}}


def clean(text):
    """Remove absolute paths from a message before it is stored or printed."""
    return ABSOLUTE_PATH.sub("<path>", str(text))


def save():
    with open(OUT_JSON, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(results, handle, indent=2, sort_keys=True)
        handle.write("\n")


def step(name, func):
    """Run one check, store its record at once (a later crash keeps the earlier records) and print it."""
    record = {}
    try:
        record.update(func() or {})
        record.setdefault("ok", True)
    except Exception as exc:  # the probe records a failure instead of stopping
        record["ok"] = False
        record["error"] = "%s: %s" % (type(exc).__name__, clean(exc))
    results["checks"][name] = record
    save()
    print("BLENDER_PROBE %s %s" % (name, json.dumps(record, sort_keys=True)))
    return record


def remove_all_objects():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)


def channel_stats(pixels):
    """Mean, minimum and maximum of the red channel of a flat RGBA pixel list."""
    red = pixels[0::4]
    return {
        "mean": round(sum(red) / max(1, len(red)), 4),
        "min": round(min(red), 4),
        "max": round(max(red), 4),
    }


def check_versions():
    return {
        "blender": bpy.app.version_string,
        "python": sys.version.split()[0],
        "background": bool(bpy.app.background),
        "factory_startup": bool(bpy.app.factory_startup),
    }


def check_python_modules():
    info = {}
    try:
        import numpy
        info["numpy"] = numpy.__version__
    except Exception:
        info["numpy"] = None
    try:
        import wave  # noqa: F401  (standard library; writes PCM .wav files)
        info["wave"] = True
    except Exception:
        info["wave"] = False
    return info


def check_operators():
    export_scene = sorted(dir(bpy.ops.export_scene))
    import_scene = sorted(dir(bpy.ops.import_scene))
    wm_io = sorted(name for name in dir(bpy.ops.wm) if name.endswith("_export") or name.endswith("_import"))
    gltf_registered = hasattr(bpy.types, "EXPORT_SCENE_OT_gltf")
    return {
        "export_scene": export_scene,
        "import_scene": import_scene,
        "wm_import_export": wm_io,
        "gltf_export_operator_registered": gltf_registered,
        "fbx_export_operator_registered": hasattr(bpy.types, "EXPORT_SCENE_OT_fbx"),
        "ok": gltf_registered,
    }


def check_render_engines():
    scene = bpy.context.scene
    original = scene.render.engine
    accepted = []
    for name in ("CYCLES", "BLENDER_EEVEE", "BLENDER_EEVEE_NEXT", "BLENDER_WORKBENCH"):
        try:
            scene.render.engine = name
            accepted.append(name)
        except Exception:
            pass
    scene.render.engine = original
    return {"default": original, "selectable": accepted, "ok": "CYCLES" in accepted}


def read_glb_summary(path):
    with open(path, "rb") as handle:
        data = handle.read()
    magic, container_version, _total = struct.unpack_from("<4sII", data, 0)
    chunk_length, chunk_type = struct.unpack_from("<I4s", data, 12)
    document = json.loads(data[20:20 + chunk_length].decode("utf-8"))
    asset = document.get("asset", {})
    skins = document.get("skins", [])
    return {
        "bytes": len(data),
        "magic": magic.decode("ascii"),
        "container_version": container_version,
        "first_chunk": chunk_type.decode("ascii").strip(),
        "generator": clean(asset.get("generator", "")),
        "gltf_version": asset.get("version", ""),
        "nodes": len(document.get("nodes", [])),
        "meshes": len(document.get("meshes", [])),
        "skins": len(skins),
        "joints": sum(len(skin.get("joints", [])) for skin in skins),
        "animations": [animation.get("name", "") for animation in document.get("animations", [])],
        "materials": len(document.get("materials", [])),
    }


def build_rig_and_export():
    """A box of two stacked segments (12 vertices, 10 quads) skinned to two bones, with one bend animation."""
    scene = bpy.context.scene
    remove_all_objects()

    half = 0.25
    verts = []
    for z in (0.0, 1.0, 2.0):
        verts += [(-half, -half, z), (half, -half, z), (half, half, z), (-half, half, z)]
    faces = [(3, 2, 1, 0), (8, 9, 10, 11)]
    for ring in (0, 1):
        base = ring * 4
        for i in range(4):
            a = base + i
            b = base + (i + 1) % 4
            faces.append((a, b, b + 4, a + 4))
    mesh = bpy.data.meshes.new("ProbeMesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    body = bpy.data.objects.new("ProbeBody", mesh)
    scene.collection.objects.link(body)

    armature = bpy.data.armatures.new("ProbeArmature")
    rig = bpy.data.objects.new("ProbeRig", armature)
    scene.collection.objects.link(rig)
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    lower = armature.edit_bones.new("lower")
    lower.head = (0.0, 0.0, 0.0)
    lower.tail = (0.0, 0.0, 1.0)
    upper = armature.edit_bones.new("upper")
    upper.head = (0.0, 0.0, 1.0)
    upper.tail = (0.0, 0.0, 2.0)
    upper.parent = lower
    upper.use_connect = True
    bpy.ops.object.mode_set(mode="OBJECT")

    group_lower = body.vertex_groups.new(name="lower")
    group_upper = body.vertex_groups.new(name="upper")
    group_lower.add([0, 1, 2, 3], 1.0, "REPLACE")
    group_lower.add([4, 5, 6, 7], 0.5, "REPLACE")
    group_upper.add([4, 5, 6, 7], 0.5, "REPLACE")
    group_upper.add([8, 9, 10, 11], 1.0, "REPLACE")
    modifier = body.modifiers.new("Armature", "ARMATURE")
    modifier.object = rig
    body.parent = rig

    bone = rig.pose.bones["upper"]
    bone.rotation_mode = "QUATERNION"
    bone.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
    bone.keyframe_insert("rotation_quaternion", frame=1)
    bone.rotation_quaternion = (0.9238795, 0.3826834, 0.0, 0.0)
    bone.keyframe_insert("rotation_quaternion", frame=13)
    rig.animation_data.action.name = "probe_bend"
    scene.frame_start = 1
    scene.frame_end = 13

    if os.path.exists(GLB_PATH):
        os.remove(GLB_PATH)
    outcome = bpy.ops.export_scene.gltf(filepath=GLB_PATH, export_format="GLB")
    info = {
        "operator_result": sorted(outcome),
        "source_vertices": len(verts),
        "source_quads": len(faces),
        "source_bones": 2,
        "file": GLB_NAME,
        "file_written": os.path.exists(GLB_PATH),
    }
    if info["file_written"]:
        info["glb"] = read_glb_summary(GLB_PATH)
        glb = info["glb"]
        info["ok"] = (glb["magic"] == "glTF" and glb["meshes"] >= 1 and glb["skins"] >= 1
                      and glb["joints"] >= 2 and len(glb["animations"]) >= 1)
    else:
        info["ok"] = False
    return info


def bake_ambient_occlusion():
    """A floor quad and a wall quad that meet at a right angle: the bake must be darker toward the corner."""
    scene = bpy.context.scene
    remove_all_objects()
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 16

    verts = [
        (0.0, 0.0, 0.0), (1.0, 0.0, 0.0), (1.0, 1.0, 0.0), (0.0, 1.0, 0.0),
        (0.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 1.0, 1.0), (0.0, 0.0, 1.0),
    ]
    faces = [(0, 1, 2, 3), (4, 5, 6, 7)]
    mesh = bpy.data.meshes.new("ProbeCornerMesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    uv_layer = mesh.uv_layers.new(name="UVMap")
    uvs = [(0.0, 0.0), (0.5, 0.0), (0.5, 1.0), (0.0, 1.0), (0.5, 0.0), (1.0, 0.0), (1.0, 1.0), (0.5, 1.0)]
    for index, uv in enumerate(uvs):
        uv_layer.data[index].uv = uv
    corner = bpy.data.objects.new("ProbeCorner", mesh)
    scene.collection.objects.link(corner)

    image = bpy.data.images.new("ProbeBake", width=32, height=32, alpha=False)
    before = channel_stats(image.pixels[:])
    material = bpy.data.materials.new("ProbeBakeMaterial")
    if material.node_tree is None:
        # Older releases create the node tree only on request; this release creates it with the material.
        material.use_nodes = True
    if material.node_tree is None:
        raise RuntimeError("the new material has no node tree")
    node = material.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = image
    material.node_tree.nodes.active = node
    mesh.materials.append(material)

    # Every other object was removed above, so the corner is the only object in the view layer.
    bpy.context.view_layer.update()
    corner.select_set(True)
    bpy.context.view_layer.objects.active = corner
    outcome = bpy.ops.object.bake(type="AO")
    after = channel_stats(image.pixels[:])
    return {
        "operator_result": sorted(outcome),
        "image_size": [image.size[0], image.size[1]],
        "red_channel_before": before,
        "red_channel_after": after,
        "ok": after["max"] > before["max"] and after["min"] < after["max"],
    }


def prepare_render_scene():
    scene = bpy.context.scene
    remove_all_objects()
    mesh = bpy.data.meshes.new("ProbeRenderMesh")
    mesh.from_pydata(
        [(-1.0, -1.0, 0.0), (1.0, -1.0, 0.0), (1.0, 1.0, 0.0), (-1.0, 1.0, 0.0),
         (-0.4, -0.4, 0.0), (0.4, -0.4, 0.0), (0.4, 0.4, 0.0), (-0.4, 0.4, 0.0),
         (-0.4, -0.4, 0.8), (0.4, -0.4, 0.8), (0.4, 0.4, 0.8), (-0.4, 0.4, 0.8)],
        [],
        [(0, 1, 2, 3), (8, 9, 10, 11), (4, 5, 9, 8), (5, 6, 10, 9), (6, 7, 11, 10), (7, 4, 8, 11)],
    )
    mesh.update()
    scene.collection.objects.link(bpy.data.objects.new("ProbeRenderObject", mesh))

    sun = bpy.data.objects.new("ProbeSun", bpy.data.lights.new("ProbeSun", "SUN"))
    sun.rotation_euler = (0.6, 0.2, 0.4)
    scene.collection.objects.link(sun)

    camera = bpy.data.objects.new("ProbeCamera", bpy.data.cameras.new("ProbeCamera"))
    camera.location = (3.0, -3.0, 2.5)
    direction = Vector((0.0, 0.0, 0.3)) - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(camera)
    scene.camera = camera

    scene.render.resolution_x = 64
    scene.render.resolution_y = 64
    scene.render.resolution_percentage = 100
    for name in dir(scene.render):
        if name.startswith("use_stamp"):
            try:
                setattr(scene.render, name, False)
            except Exception:
                pass
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = PNG_PATH


def render_still(engine):
    def run():
        scene = bpy.context.scene
        prepare_render_scene()
        scene.render.engine = engine
        if engine == "CYCLES":
            scene.cycles.device = "CPU"
            scene.cycles.samples = 4
        if os.path.exists(PNG_PATH):
            os.remove(PNG_PATH)
        outcome = bpy.ops.render.render(write_still=True)
        info = {"engine": engine, "operator_result": sorted(outcome), "file_written": os.path.exists(PNG_PATH)}
        if info["file_written"]:
            info["bytes"] = os.path.getsize(PNG_PATH)
            loaded = bpy.data.images.load(PNG_PATH)
            info["size"] = [loaded.size[0], loaded.size[1]]
            info["red_channel"] = channel_stats(loaded.pixels[:])
            bpy.data.images.remove(loaded)
            os.remove(PNG_PATH)
            info["temporary_file_removed"] = not os.path.exists(PNG_PATH)
            info["ok"] = info["red_channel"]["min"] < info["red_channel"]["max"]
        else:
            info["ok"] = False
        return info
    return run


def main():
    step("versions", check_versions)
    step("python_modules", check_python_modules)
    operators = step("operators", check_operators)
    engines = step("render_engines", check_render_engines)
    export = step("skinned_animated_glb_export", build_rig_and_export)
    bake = step("cycles_ambient_occlusion_bake", bake_ambient_occlusion)
    cycles = step("cycles_still_render", render_still("CYCLES"))
    realtime_ok = None
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        if name in engines.get("selectable", []):
            # Last on purpose: it needs a graphics context, which a background session may not provide.
            results["checks"]["realtime_still_render"] = {"ok": False, "engine": name, "error": "started, not finished"}
            save()
            realtime_ok = bool(step("realtime_still_render", render_still(name)).get("ok"))
            break
    essential = bool(operators.get("ok")) and bool(export.get("ok")) and bool(bake.get("ok")) and bool(cycles.get("ok"))
    results["essential_checks_ok"] = essential
    results["realtime_render_ok"] = realtime_ok
    save()
    print("%s essential=%s realtime_render=%s json=blender_probe.json glb=%s"
          % ("BLENDER_PROBE_OK" if essential else "BLENDER_PROBE_FAILED", essential, realtime_ok, GLB_NAME))
    return essential


if __name__ == "__main__":
    sys.exit(0 if main() else 1)
