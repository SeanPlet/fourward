extends "res://tests/harness/suite.gd"
## Rule R11 of docs/ARCHITECTURE.md on the stress corridor (task 01-stress-corridor; 09, "Three
## environment tiers"): no node of tier B or C of the corridor, and no node of a segment scene, is
## a collision object, a physics body, a collision shape or has a script; every collider is solid
## scenery (tier A) for the camera alone; every MultiMesh crowd chunk lies inside one segment. The
## checker is proven by a negative fixture (tests/environment/fixtures/tier_violation.tscn).
##
## The corridor is built once (all seven layers, race on, HUD off) and kept for every case of the
## suite, so that the suite stays short (docs/TESTING_GUIDE.md: the default run stays under 60 s).

const FIXTURE_PATH: String = "res://tests/environment/fixtures/tier_violation.tscn"
const SEGMENT_SCENE_FOLDER: String = "res://scenes/track_segments"
const PRESET_NAME: String = "stress_representative"
const SEED: int = 20261222
## The physics layer of the colliders that the follow camera avoids (layer 2).
const CAMERA_LAYER: int = 2
## The cases that use the shared corridor; after the last of them it is freed.
const CORRIDOR_USERS: int = 3

static var _corridor: BenchStressCorridor = null
static var _requests: int = 0


func tear_down() -> void:
	if _requests >= CORRIDOR_USERS and _corridor != null:
		if is_instance_valid(_corridor):
			_corridor.free()
		_corridor = null


func test_no_node_of_tier_b_or_c_has_a_collider_a_body_or_a_script() -> void:
	var corridor: BenchStressCorridor = _built()
	if not check_not_null(corridor, "the stress corridor is built"):
		return
	var near: int = SceneryTiers.count(corridor, "B")
	var distant: int = SceneryTiers.count(corridor, "C")
	check(near > 0, "the corridor has near scenery (tier B): %d nodes" % near)
	check(distant > 0, "the corridor has distant scenery (tier C): %d nodes" % distant)
	var found: PackedStringArray = SceneryTiers.violations(corridor)
	check(found.is_empty(), "tier B or C nodes with a collider, body or script: %s" % str(found))


func test_every_collider_is_solid_scenery_for_the_camera_alone() -> void:
	var corridor: BenchStressCorridor = _built()
	if not check_not_null(corridor, "the stress corridor is built"):
		return
	var colliders: Array[CollisionObject3D] = []
	_collect_colliders(corridor, colliders)
	check(colliders.size() >= 4, "the gates and gantries have colliders: %d" % colliders.size())
	for collider: CollisionObject3D in colliders:
		var path: String = str(corridor.get_path_to(collider))
		check_eq(SceneryKit.tier_of(collider), "A", "%s is solid scenery" % path)
		check_eq(collider.collision_layer, CAMERA_LAYER, "%s lies on the camera layer" % path)
		check_eq(collider.collision_mask, 0, "%s looks for nothing itself" % path)


func test_every_crowd_chunk_lies_inside_one_segment() -> void:
	var corridor: BenchStressCorridor = _built()
	if not check_not_null(corridor, "the stress corridor is built"):
		return
	var chunks: Array[Dictionary] = corridor.scenery.chunks()
	var crowd: int = 0
	for chunk: Dictionary in chunks:
		if chunk["layer"] == "crowd":
			crowd += 1
			check(chunk["node"] is MultiMeshInstance3D, "a crowd chunk is one MultiMesh")
	var segments: int = corridor.last_segment - corridor.first_segment + 1
	# Per segment and group: the figures (tier B) and the card of the far crowd (tier C); and the
	# stands of the segment.
	check_eq(crowd, segments * (2 * 2 + 1), "crowd chunks of %d segments" % segments)
	var found: PackedStringArray = SceneryTiers.chunk_violations(chunks, "crowd",
			corridor.block_length)
	check(found.is_empty(), "crowd chunks that leave their segment: %s" % str(found))


func test_the_checker_reports_every_violation_of_the_negative_fixture() -> void:
	var scene: PackedScene = load(FIXTURE_PATH) as PackedScene
	if not check_not_null(scene, "the fixture loads"):
		return
	var root: Node = scene.instantiate()
	var found: PackedStringArray = SceneryTiers.violations(root)
	var expected: PackedStringArray = [
		"NearScenery/FacadeWithBody (tier B): collision object, physics body",
		"NearScenery/FacadeWithBody/Shape (tier B): collision shape",
		"DistantScenery/ScriptedCard (tier C): script",
		"DistantScenery/CrowdArea (tier C): collision object",
	]
	check_eq(found, expected, "violations of the fixture")
	check_eq(SceneryTiers.count(root, "A"), 2, "the solid scenery and its collider are tier A")
	root.free()
	# A chunk that crosses the end of its segment, and one that touches it.
	var crossing: Array[Dictionary] = [
		{"layer": "crowd", "kind": "spectator", "segment": 1, "s_min": 150.0, "s_max": 161.0},
		{"layer": "crowd", "kind": "spectator", "segment": 1, "s_min": 160.0, "s_max": 320.0},
		{"layer": "facades", "kind": "facade_shell", "segment": 1, "s_min": 100.0, "s_max": 400.0},
	]
	check_eq(SceneryTiers.chunk_violations(crossing, "crowd", 160.0).size(), 1,
			"one crowd chunk crosses its segment")


func test_the_segment_scenes_have_no_decorative_collider_or_script() -> void:
	var files: PackedStringArray = DirAccess.get_files_at(SEGMENT_SCENE_FOLDER)
	var scenes: int = 0
	for file: String in files:
		if not file.ends_with(".tscn"):
			continue
		scenes += 1
		var root: Node = (load(SEGMENT_SCENE_FOLDER.path_join(file)) as PackedScene).instantiate()
		check_ne(SceneryKit.tier_of(root), "", "%s is marked with its tier" % file)
		check(SceneryTiers.violations(root).is_empty(), "%s: %s" % [file,
				str(SceneryTiers.violations(root))])
		root.free()
	check(scenes >= 1, "the folder holds the segment scenes")


## The corridor of the suite, built on first use and freed after its last user.
func _built() -> BenchStressCorridor:
	_requests += 1
	if _corridor != null and is_instance_valid(_corridor):
		return _corridor
	var preset: BenchPreset = BenchPreset.load_named(PRESET_NAME)
	if preset == null:
		return null
	_corridor = BenchStressCorridor.new()
	_corridor.name = "tier_suite_corridor"
	_corridor.hud_enabled = false
	scene_tree().root.add_child(_corridor)
	_corridor.build(preset, BenchArgs.LAYERS, 1.0, SEED)
	return _corridor


func _collect_colliders(node: Node, into: Array[CollisionObject3D]) -> void:
	if node is CollisionObject3D:
		into.append(node as CollisionObject3D)
	for child: Node in node.get_children():
		_collect_colliders(child, into)
