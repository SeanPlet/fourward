class_name SceneryTiers
extends RefCounted
## The check of rule R11 of docs/ARCHITECTURE.md for the scenery of a corridor (09, "Three
## environment tiers"): near scenery (tier B) and distant scenery (tier C) have no collider, no
## script, no AI and no replication. A node belongs to the tier of its own mark or of its nearest
## marked parent (`SceneryKit.TIER_META`). A script is the only way a node could think or
## replicate, so "no script" covers AI and replication.
##
## And the chunk rule of 09 ("MultiMesh ... spatially chunked"): a MultiMesh chunk of a layer lies
## inside the segment that it was built for.

const DECORATIVE_TIERS: PackedStringArray = ["B", "C"]
## A chunk may touch the edge of its segment by this much (32-bit positions).
const EDGE_TOLERANCE_M: float = 0.001


## Every node of tier B or C below `root` (and `root` itself) that is a collision object, a
## physics body, a collision shape or carries a script: one line per node, with its path from
## `root`, its tier and what is wrong. Empty when the rule holds.
static func violations(root: Node) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	_scan(root, root, found)
	return found


## How many nodes below `root` (and `root`) belong to `tier`.
static func count(root: Node, tier: String) -> int:
	var total: int = 1 if SceneryKit.tier_of(root) == tier else 0
	for child: Node in root.get_children():
		total += count(child, tier)
	return total


## Every chunk of `layer` in `chunks` (records of `SceneryKit.chunks`) whose extent along `s`
## leaves its segment of `segment_length` metres: one line per chunk. Empty when the rule holds.
static func chunk_violations(chunks: Array[Dictionary], layer: String,
		segment_length: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for chunk: Dictionary in chunks:
		if chunk["layer"] != layer:
			continue
		var s0: float = float(chunk["segment"]) * segment_length
		var s_min: float = chunk["s_min"]
		var s_max: float = chunk["s_max"]
		if s_min < s0 - EDGE_TOLERANCE_M or s_max > s0 + segment_length + EDGE_TOLERANCE_M:
			found.append(("%s chunk %s of segment %d reaches from s %.3f to %.3f, outside"
					+ " [%.3f, %.3f]") % [layer, chunk["kind"], chunk["segment"], s_min, s_max,
					s0, s0 + segment_length])
	return found


static func _scan(node: Node, root: Node, found: PackedStringArray) -> void:
	var tier: String = SceneryKit.tier_of(node)
	if DECORATIVE_TIERS.has(tier):
		var problems: PackedStringArray = PackedStringArray()
		if node is CollisionObject3D:
			problems.append("collision object")
		if node is PhysicsBody3D:
			problems.append("physics body")
		if node is CollisionShape3D or node is CollisionPolygon3D:
			problems.append("collision shape")
		if node.get_script() != null:
			problems.append("script")
		if not problems.is_empty():
			found.append("%s (tier %s): %s" % [root.get_path_to(node), tier, ", ".join(problems)])
	for child: Node in node.get_children():
		_scan(child, root, found)
