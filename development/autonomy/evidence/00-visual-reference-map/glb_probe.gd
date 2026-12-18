extends SceneTree
## 00-visual-reference-map: glTF load probe (evidence only, not game code).
##
## Second half of the asset-pipeline check for docs/ART_ASSET_PLAN.md. blender_probe.py (same folder) exports a
## small skinned and animated mesh to blender_probe_mesh.glb. This script loads that file with the engine's own
## glTF module at run time, records what the engine built from it (skeleton, bones, mesh, skin, animation) and
## then deletes the temporary .glb, so that no binary file stays in the repository.
##
## It does not exercise the editor import pipeline (import settings, mesh LOD generation, material mapping):
## the evidence folder is excluded from import by development/.gdignore.
##
## Usage (repository root), after blender_probe.py:
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/glb_probe.gd
##       writes glb_probe.json next to this script.
##
## Privacy: the script reads only files inside the repository (res://). It records no path outside the
## repository, no user or machine name, no unique id and no environment variable.

const TASK_ID: String = "00-visual-reference-map"
const DIR_PATH: String = "res://development/autonomy/evidence/00-visual-reference-map"
const GLB_FILE: String = "blender_probe_mesh.glb"
const GLB_PATH: String = DIR_PATH + "/" + GLB_FILE
const OUT_PATH: String = DIR_PATH + "/glb_probe.json"

var _done: bool = false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var ok: bool = _run()
	quit(0 if ok else 1)
	return true


func _run() -> bool:
	var data: Dictionary = {
		"task": TASK_ID,
		"engine_version": str(Engine.get_version_info().get("string", "")),
		"source": GLB_FILE,
		"loader": "GLTFDocument.append_from_buffer and GLTFDocument.generate_scene (run time, not the editor importer)",
	}
	var ok: bool = false
	if not FileAccess.file_exists(GLB_PATH):
		data["error"] = "%s is missing: run blender_probe.py first" % GLB_FILE
	else:
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(GLB_PATH)
		data["bytes"] = bytes.size()
		var document: GLTFDocument = GLTFDocument.new()
		var state: GLTFState = GLTFState.new()
		var err: Error = document.append_from_buffer(bytes, "", state)
		data["append_error_code"] = int(err)
		if err == OK:
			data["gltf_counts"] = {
				"nodes": state.get_nodes().size(),
				"meshes": state.get_meshes().size(),
				"skins": state.get_skins().size(),
				"skeletons": state.get_skeletons().size(),
				"animations": state.get_animations().size(),
				"materials": state.get_materials().size(),
			}
			var root: Node = document.generate_scene(state)
			if root == null:
				data["error"] = "generate_scene returned null"
			else:
				var summary: Dictionary = {
					"classes": {},
					"skeletons": [],
					"mesh_instances": [],
					"animation_players": [],
				}
				_walk(root, summary)
				data["scene"] = summary
				ok = _has_rig(summary)
				root.free()
		else:
			data["error"] = "append_from_buffer failed"
		var remove_err: Error = DirAccess.remove_absolute(GLB_PATH)
		data["temporary_glb_removed"] = remove_err == OK and not FileAccess.file_exists(GLB_PATH)
	data["ok"] = ok

	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		printerr("GLB_PROBE_FAILED cannot open %s for writing (error %d)" % [OUT_PATH, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(data, "  ") + "\n")
	file.close()

	print("GLB_PROBE counts=%s" % JSON.stringify(data.get("gltf_counts", {})))
	print("GLB_PROBE scene=%s" % JSON.stringify(data.get("scene", {})))
	print("GLB_PROBE temporary_glb_removed=%s" % str(data.get("temporary_glb_removed", "not applicable")))
	print("%s file=%s" % ["GLB_PROBE_OK" if ok else "GLB_PROBE_FAILED", OUT_PATH])
	return ok


## True when the generated scene has a skeleton with at least two bones, a skinned mesh and an animation.
func _has_rig(summary: Dictionary) -> bool:
	var skeleton_ok: bool = false
	var skeletons: Array = summary["skeletons"]
	for record: Dictionary in skeletons:
		var bones: Array = record["bones"]
		if bones.size() >= 2:
			skeleton_ok = true
	var skin_ok: bool = false
	var instances: Array = summary["mesh_instances"]
	for record: Dictionary in instances:
		if bool(record.get("has_skin", false)):
			skin_ok = true
	var animation_ok: bool = false
	var players: Array = summary["animation_players"]
	for record: Dictionary in players:
		var animations: Array = record["animations"]
		if animations.size() >= 1:
			animation_ok = true
	return skeleton_ok and skin_ok and animation_ok


func _walk(node: Node, summary: Dictionary) -> void:
	var cls: String = node.get_class()
	var classes: Dictionary = summary["classes"]
	classes[cls] = int(classes.get(cls, 0)) + 1
	if node is Skeleton3D:
		var skeleton: Skeleton3D = node
		var bones: Array[String] = []
		for i: int in range(skeleton.get_bone_count()):
			bones.append(skeleton.get_bone_name(i))
		var skeletons: Array = summary["skeletons"]
		skeletons.append({"name": str(skeleton.name), "bones": bones})
	elif node is MeshInstance3D:
		var instance: MeshInstance3D = node
		var record: Dictionary = {"name": str(instance.name), "class": cls, "has_skin": instance.skin != null}
		if instance.mesh != null:
			record["surfaces"] = instance.mesh.get_surface_count()
			record["triangles"] = int(float(instance.mesh.get_faces().size()) / 3.0)
		var instances: Array = summary["mesh_instances"]
		instances.append(record)
	elif node is ImporterMeshInstance3D:
		var importer_instance: ImporterMeshInstance3D = node
		var importer_record: Dictionary = {
			"name": str(importer_instance.name),
			"class": cls,
			"has_skin": importer_instance.skin != null,
		}
		if importer_instance.mesh != null:
			importer_record["surfaces"] = importer_instance.mesh.get_surface_count()
			var array_mesh: ArrayMesh = importer_instance.mesh.get_mesh()
			if array_mesh != null:
				importer_record["triangles"] = int(float(array_mesh.get_faces().size()) / 3.0)
		var importer_instances: Array = summary["mesh_instances"]
		importer_instances.append(importer_record)
	elif node is AnimationPlayer:
		var player: AnimationPlayer = node
		var animations: Array[Dictionary] = []
		for animation_name: String in player.get_animation_list():
			var animation: Animation = player.get_animation(animation_name)
			animations.append({
				"name": animation_name,
				"length_seconds": snappedf(animation.length, 0.001),
				"tracks": animation.get_track_count(),
			})
		var players: Array = summary["animation_players"]
		players.append({"name": str(player.name), "animations": animations})
	for child: Node in node.get_children():
		_walk(child, summary)
