extends "res://tests/harness/suite.gd"
## The imported placeholder racer (task 01-placeholder-racer-rig; TD-019): the resource that the
## editor import made of assets/characters/placeholder_racer.glb holds what the game needs, and
## what the generator measured on the file it wrote (its report beside the generator script).
## The asset is TEMPORARY (08 section 7; MASTER 1A).

const ASSET_PATH: String = "res://assets/characters/placeholder_racer.glb"
const REPORT_PATH: String = ("res://asset_sources/characters/placeholder_racer/"
		+ "placeholder_racer_report.json")
## The supervisor refuses files above 25 MB (KI-020).
const MAX_FILE_BYTES: int = 25 * 1024 * 1024
const EXPECTED_BONES: PackedStringArray = [
	"root", "hips", "spine", "chest", "head", "upper_arm_l", "lower_arm_l", "upper_arm_r",
	"lower_arm_r", "upper_leg_l", "lower_leg_l", "foot_l", "upper_leg_r", "lower_leg_r", "foot_r",
]
## Each bone with its parent, as the generator builds the armature.
const EXPECTED_PARENTS: Dictionary[String, String] = {
	"hips": "root", "spine": "hips", "chest": "spine", "head": "chest",
	"upper_arm_l": "chest", "lower_arm_l": "upper_arm_l", "upper_arm_r": "chest",
	"lower_arm_r": "upper_arm_r", "upper_leg_l": "hips", "lower_leg_l": "upper_leg_l",
	"foot_l": "lower_leg_l", "upper_leg_r": "hips", "lower_leg_r": "upper_leg_r",
	"foot_r": "lower_leg_r",
}
const EXPECTED_MATERIALS: PackedStringArray = ["accent", "dark", "skin", "boot"]
const STANDING_HEIGHT_M: float = 1.8
const RACER_WIDTH_M: float = 0.6

var _root: Node = null
var _report: Dictionary = {}


func set_up() -> void:
	var scene: PackedScene = load(ASSET_PATH) as PackedScene
	_root = scene.instantiate() if scene != null else null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(REPORT_PATH))
	_report = parsed if parsed is Dictionary else {}


func tear_down() -> void:
	if _root != null:
		_root.free()
		_root = null


func test_the_file_is_the_generators_output_and_small() -> void:
	check(_report.size() > 0, "the report of the generator is readable: %s" % REPORT_PATH)
	var size: int = FileAccess.get_file_as_bytes(ASSET_PATH).size()
	check(size > 0 and size < MAX_FILE_BYTES, "size %d bytes, under 25 MB" % size)
	check_eq(size, int(_report.get("bytes", -1)), "size equals the report of the generator")
	check_eq(FileAccess.get_sha256(ASSET_PATH), str(_report.get("sha256", "")),
			"the SHA-256 equals the report: the file is the generator's output")
	check_eq(_report.get("temporary", false), true, "the report marks the asset temporary")
	check_not_null(_root, "the imported resource is a scene that instantiates")


func test_one_skeleton_with_the_expected_bones() -> void:
	var skeletons: Array[Node] = _nodes_of_class("Skeleton3D")
	if not check_eq(skeletons.size(), 1, "skeletons"):
		return
	var skeleton: Skeleton3D = skeletons[0] as Skeleton3D
	var names: PackedStringArray = PackedStringArray()
	for bone: int in skeleton.get_bone_count():
		names.append(skeleton.get_bone_name(bone))
	check_eq(names, EXPECTED_BONES, "bone names in order")
	for bone_name: String in EXPECTED_PARENTS:
		var parent: int = skeleton.get_bone_parent(skeleton.find_bone(bone_name))
		check_eq(skeleton.get_bone_name(parent) if parent >= 0 else "", EXPECTED_PARENTS[bone_name],
				"parent of %s" % bone_name)
	check_eq(skeleton.get_bone_parent(skeleton.find_bone("root")), -1, "root has no parent")
	var summary: Dictionary = _report.get("summary", {})
	check_eq(PackedStringArray(summary.get("bones", [])), EXPECTED_BONES,
			"the bones of the report")


func test_a_skinned_mesh_with_the_measured_counts() -> void:
	var meshes: Array[Node] = _nodes_of_class("MeshInstance3D")
	if not check_eq(meshes.size(), 1, "mesh instances"):
		return
	var instance: MeshInstance3D = meshes[0] as MeshInstance3D
	var skeleton: Skeleton3D = instance.get_node_or_null(instance.skeleton) as Skeleton3D
	check_not_null(skeleton, "the mesh is bound to the skeleton (%s)" % instance.skeleton)
	if not check_not_null(instance.skin, "the mesh has a skin"):
		return
	check_eq(instance.skin.get_bind_count(), EXPECTED_BONES.size(), "binds of the skin")
	var mesh: Mesh = instance.mesh
	var summary: Dictionary = _report.get("summary", {})
	check_eq(mesh.get_surface_count(), int(summary.get("surfaces", -1)), "surfaces as reported")
	var triangles: int = 0
	var materials: PackedStringArray = PackedStringArray()
	for surface: int in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(surface)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		triangles += indices.size() / 3
		check((arrays[Mesh.ARRAY_BONES] as PackedInt32Array).size() > 0,
				"surface %d has bone indices" % surface)
		check((arrays[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).size() > 0,
				"surface %d has bone weights" % surface)
		var material: Material = mesh.surface_get_material(surface)
		materials.append(material.resource_name if material != null else "")
	check_eq(triangles, int(summary.get("triangles", -1)), "triangles as reported")
	check_eq(materials, EXPECTED_MATERIALS, "materials of the surfaces")
	# The rest pose stands on the ground, as high as the racer volume and not wider.
	var bounds: AABB = mesh.get_aabb()
	check_near(bounds.position.y, 0.0, 0.001, "lowest point of the rest pose")
	check_near(bounds.size.y, STANDING_HEIGHT_M, 0.001, "height of the rest pose")
	check(bounds.size.x <= RACER_WIDTH_M + 0.001, "width of the rest pose: %s" % bounds.size.x)


func test_the_nine_clips_animate_the_skeleton() -> void:
	var players: Array[Node] = _nodes_of_class("AnimationPlayer")
	if not check_eq(players.size(), 1, "animation players"):
		return
	var player: AnimationPlayer = players[0] as AnimationPlayer
	var skeleton: Skeleton3D = _nodes_of_class("Skeleton3D")[0] as Skeleton3D
	var player_root: Node = player.get_node(player.root_node)
	var names: Array[StringName] = []
	for clip: StringName in player.get_animation_list():
		names.append(clip)
	names.sort()
	var expected: Array[StringName] = RacerClipSelector.CLIP_NAMES.duplicate()
	expected.sort()
	check_eq(names, expected, "the nine clips, by name")
	var reported: Dictionary = {}
	for entry: Variant in (_report.get("summary", {}) as Dictionary).get("clips", []):
		reported[str(entry["name"])] = float(entry["seconds"])
	for clip: StringName in RacerClipSelector.CLIP_NAMES:
		if not check(player.has_animation(clip), "clip %s exists" % clip):
			continue
		var animation: Animation = player.get_animation(clip)
		check(animation.length > 0.0, "clip %s has a length above zero" % clip)
		check_near(animation.length, float(reported.get(String(clip), -1.0)), 0.0001,
				"length of %s as reported" % clip)
		var loops: bool = RacerClipSelector.LOOPED_CLIPS.has(clip)
		check_eq(animation.loop_mode, Animation.LOOP_LINEAR if loops else Animation.LOOP_NONE,
				"loop mode of %s (import setting)" % clip)
		check(animation.get_track_count() > 0, "clip %s has tracks" % clip)
		for track: int in animation.get_track_count():
			var path: NodePath = animation.track_get_path(track)
			var node_path: NodePath = NodePath(path.get_concatenated_names())
			var target: Node = player_root.get_node_or_null(node_path)
			check(target == skeleton,
					"track %d of %s drives the skeleton: %s" % [track, clip, path])
			check(skeleton.find_bone(path.get_concatenated_subnames()) >= 0,
					"track %d of %s names a bone: %s" % [track, clip, path])


func _nodes_of_class(type_name: String) -> Array[Node]:
	var found: Array[Node] = []
	if _root == null:
		return found
	var pending: Array[Node] = [_root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if node.is_class(type_name):
			found.append(node)
		pending.append_array(node.get_children())
	return found
