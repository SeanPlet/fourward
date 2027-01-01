class_name BenchCensus
extends RefCounted
## Counts what a built node tree contains: the measured part of the composition record
## (docs/BENCHMARKING.md section 4). It reads nodes only and changes nothing.


## Counts below and including `root`.
static func count(root: Node) -> Dictionary:
	return count_all([root])


## Counts below and including each of `roots` (task 02-phase02-performance: the parts that Phase
## 02 adds); a material or mesh shared by two roots is counted once. Null roots are skipped, and so
## is every node of `skipped` with everything below it (task 03-phase03-performance: what a tree
## holds without the parts that Phase 03 adds).
static func count_all(roots: Array[Node], skipped: Array[Node] = []) -> Dictionary:
	var skip: Dictionary[int, bool] = {}
	for node: Node in skipped:
		if node != null:
			skip[node.get_instance_id()] = true
	var nodes: int = 0
	var mesh_instances: int = 0
	var multimeshes: int = 0
	var multimesh_instances: int = 0
	var mesh_surfaces: int = 0
	var lights: int = 0
	var shadow_casting_lights: int = 0
	var particle_emitters: int = 0
	var particle_count: int = 0
	var collision_shapes: int = 0
	var physics_bodies: int = 0
	var materials: Dictionary[int, bool] = {}
	var meshes: Dictionary[int, bool] = {}
	var pending: Array[Node] = []
	for root: Node in roots:
		if root != null:
			pending.append(root)
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		if not skip.is_empty() and skip.has(node.get_instance_id()):
			continue
		pending.append_array(node.get_children())
		nodes += 1
		if node is MeshInstance3D:
			var mesh_instance: MeshInstance3D = node
			mesh_instances += 1
			mesh_surfaces += _note_mesh(mesh_instance.mesh, mesh_instance, meshes, materials)
		elif node is MultiMeshInstance3D:
			var multimesh_instance: MultiMeshInstance3D = node
			var multimesh: MultiMesh = multimesh_instance.multimesh
			multimeshes += 1
			if multimesh != null:
				multimesh_instances += multimesh.instance_count
				mesh_surfaces += _note_mesh(multimesh.mesh, multimesh_instance, meshes, materials)
		elif node is GPUParticles3D:
			var emitter: GPUParticles3D = node
			particle_emitters += 1
			particle_count += emitter.amount
			mesh_surfaces += _note_mesh(emitter.draw_pass_1, emitter, meshes, materials)
			if emitter.process_material != null:
				materials[emitter.process_material.get_instance_id()] = true
		elif node is Light3D:
			var light: Light3D = node
			lights += 1
			if light.shadow_enabled:
				shadow_casting_lights += 1
		elif node is CollisionShape3D:
			collision_shapes += 1
		elif node is CollisionObject3D:
			physics_bodies += 1
	return {
		"nodes": nodes,
		"mesh_instances": mesh_instances,
		"multimeshes": multimeshes,
		"multimesh_instances": multimesh_instances,
		"mesh_surfaces": mesh_surfaces,
		"distinct_meshes": meshes.size(),
		"distinct_materials": materials.size(),
		"lights": lights,
		"shadow_casting_lights": shadow_casting_lights,
		"particle_emitters": particle_emitters,
		"particle_count": particle_count,
		"collision_shapes": collision_shapes,
		"physics_bodies": physics_bodies,
	}


## Records the mesh and the materials it is drawn with. Returns its number of surfaces.
static func _note_mesh(
		mesh: Mesh, drawn_by: GeometryInstance3D, meshes: Dictionary[int, bool],
		materials: Dictionary[int, bool]
) -> int:
	if mesh == null:
		return 0
	meshes[mesh.get_instance_id()] = true
	var surfaces: int = mesh.get_surface_count()
	if drawn_by.material_override != null:
		materials[drawn_by.material_override.get_instance_id()] = true
		return surfaces
	for surface: int in surfaces:
		var surface_material: Material = mesh.surface_get_material(surface)
		if surface_material != null:
			materials[surface_material.get_instance_id()] = true
	return surfaces
