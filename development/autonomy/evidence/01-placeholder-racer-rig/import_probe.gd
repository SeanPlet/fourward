extends SceneTree
## Probe of task 01-placeholder-racer-rig: what the editor import made of the generated .glb.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/01-placeholder-racer-rig/import_probe.gd
## It writes no file. It prints the node tree of the imported scene, the skeleton, the mesh and the
## animations with their lengths, loop modes and track paths.

const ASSET_PATH: String = "res://assets/characters/placeholder_racer.glb"


func _initialize() -> void:
	var packed: PackedScene = load(ASSET_PATH) as PackedScene
	if packed == null:
		print("PROBE_ERROR the asset did not load as a PackedScene")
		quit(1)
		return
	var root: Node = packed.instantiate()
	print("PROBE resource_class=%s" % packed.get_class())
	var import_text: String = FileAccess.get_file_as_string(ASSET_PATH + ".import")
	print("PROBE files glb_bytes=%d glb_sha256=%s import_bytes=%d import_lines=%d" % [
			FileAccess.get_file_as_bytes(ASSET_PATH).size(), FileAccess.get_sha256(ASSET_PATH),
			FileAccess.get_file_as_bytes(ASSET_PATH + ".import").size(),
			import_text.count("\n")])
	_print_tree(root, 0)
	for node: Node in _all_nodes(root):
		if node is Skeleton3D:
			var skeleton: Skeleton3D = node as Skeleton3D
			var names: PackedStringArray = []
			for bone: int in skeleton.get_bone_count():
				var parent: int = skeleton.get_bone_parent(bone)
				names.append("%s<%s" % [skeleton.get_bone_name(bone),
						skeleton.get_bone_name(parent) if parent >= 0 else "-"])
			print("PROBE skeleton path=%s bones=%d %s" % [root.get_path_to(skeleton),
					skeleton.get_bone_count(), ",".join(names)])
		if node is MeshInstance3D:
			var instance: MeshInstance3D = node as MeshInstance3D
			var mesh: Mesh = instance.mesh
			var materials: PackedStringArray = []
			var triangles: int = 0
			for surface: int in mesh.get_surface_count():
				var material: Material = mesh.surface_get_material(surface)
				materials.append("%s:%s" % [material.resource_name if material != null else "null",
						material.get_class() if material != null else "-"])
				var arrays: Array = mesh.surface_get_arrays(surface)
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				triangles += indices.size() / 3
			print("PROBE mesh path=%s class=%s surfaces=%d triangles=%d skin=%s skeleton=%s materials=%s"
					% [root.get_path_to(instance), mesh.get_class(), mesh.get_surface_count(),
					triangles, instance.skin != null, instance.skeleton, ",".join(materials)])
			if instance.skin != null:
				print("PROBE skin binds=%d" % instance.skin.get_bind_count())
		if node is AnimationPlayer:
			var player: AnimationPlayer = node as AnimationPlayer
			print("PROBE player path=%s root_node=%s libraries=%s" % [root.get_path_to(player),
					player.root_node, player.get_animation_library_list()])
			for clip: StringName in player.get_animation_list():
				var animation: Animation = player.get_animation(clip)
				var paths: PackedStringArray = []
				var types: Dictionary = {}
				for track: int in animation.get_track_count():
					var type_name: String = str(animation.track_get_type(track))
					types[type_name] = int(types.get(type_name, 0)) + 1
					if paths.size() < 3:
						paths.append(str(animation.track_get_path(track)))
				print("PROBE clip name=%s length=%.6f loop_mode=%d tracks=%d types=%s first_paths=%s"
						% [clip, animation.length, animation.loop_mode, animation.get_track_count(),
						types, ",".join(paths)])
	root.free()
	print("PROBE_DONE")
	quit(0)


func _print_tree(node: Node, depth: int) -> void:
	print("PROBE node %s%s (%s)" % ["  ".repeat(depth), node.name, node.get_class()])
	for child: Node in node.get_children():
		_print_tree(child, depth + 1)


func _all_nodes(node: Node) -> Array[Node]:
	var found: Array[Node] = [node]
	for child: Node in node.get_children():
		found.append_array(_all_nodes(child))
	return found
