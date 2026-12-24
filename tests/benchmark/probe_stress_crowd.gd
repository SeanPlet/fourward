extends SceneTree
## Tool (not a suite): builds the crowd layer of the stress corridor in a rendered window and
## prints, for the crowd chunks of the first segments, the engine's box of each MultiMesh, the
## first instance and the visibility range, so that a chunk that is not drawn can be explained.
## Run: tools/dev/godot -s res://tests/benchmark/probe_stress_crowd.gd

var _corridor: BenchStressCorridor = null
var _frames: int = 0


func _initialize() -> void:
	var preset: BenchPreset = load("res://resources/benchmark/preset_stress_representative.tres")
	_corridor = BenchStressCorridor.new()
	_corridor.simulation_enabled = false
	_corridor.hud_enabled = false
	root.add_child(_corridor)
	_corridor.build(preset, PackedStringArray(["crowd"]), 1.0, 20261222)


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 5:
		return false
	for chunk: Dictionary in _corridor.scenery.chunks():
		if int(chunk["segment"]) > 1:
			continue
		var node: MultiMeshInstance3D = chunk["node"]
		var multimesh: MultiMesh = node.multimesh
		var first: Transform3D = multimesh.get_instance_transform(0) if (
				multimesh.instance_count > 0) else Transform3D.IDENTITY
		print(("PROBE seg=%d kind=%s tier=%s n=%d s=[%.2f,%.2f] mm_aabb=%s node_aabb=%s"
				+ " first=%s vis_end=%.1f vis_begin=%.1f visible=%s in_tree=%s") % [
				chunk["segment"], chunk["kind"], chunk["tier"], multimesh.instance_count,
				chunk["s_min"], chunk["s_max"], multimesh.get_aabb(), node.get_aabb(),
				first.origin, node.visibility_range_end, node.visibility_range_begin,
				node.is_visible_in_tree(), node.is_inside_tree()])
	quit(0)
	return true
