extends SceneTree
## Measuring probe of task 03-route-visuals-camera (evidence only, not a test): the cost of the
## pieces of the Phase 03 course seam, in microseconds, each measured twice in one process, and
## the parts of the pieces path of `CourseVisuals` (corners and triangles, convex colliders).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/cost_probe.gd


func _initialize() -> void:
	for round_index: int in 2:
		var usec: int = Time.get_ticks_usec()
		var layout: SegmentCourseLayout = load(GameManager.PHASE03_LAYOUT_PATH) as SegmentCourseLayout
		var registry: SegmentRegistry = load(GameManager.SEGMENT_REGISTRY_PATH) as SegmentRegistry
		var loaded: int = Time.get_ticks_usec() - usec
		usec = Time.get_ticks_usec()
		var assembly: CourseAssembly = TrackAssembler.assemble(layout, registry)
		var assembled: int = Time.get_ticks_usec() - usec
		usec = Time.get_ticks_usec()
		var proxies: Array[CollisionProxy] = assembly.course.build_proxies()
		var holes: Array[CollisionProxy] = []
		for proxy: CollisionProxy in proxies:
			if proxy.is_gap() and proxy.schedule == null:
				holes.append(proxy)
		var pieces: RoutePieces = RoutePieces.new()
		pieces.build(assembly.course, holes, assembly.previews)
		var pieced: int = Time.get_ticks_usec() - usec
		# The parts of `_commit_pieces`.
		var count: int = 0
		var solid: int = 0
		var all_corners: Array[PackedVector3Array] = []
		usec = Time.get_ticks_usec()
		for batch: StringName in pieces.batches():
			var vertices: PackedVector3Array = PackedVector3Array()
			var normals: PackedVector3Array = PackedVector3Array()
			for piece: PackedFloat64Array in pieces.pieces_of(batch):
				var corners: PackedVector3Array = RoutePieces.corners(assembly.course, piece)
				CourseVisuals.append_piece_triangles(corners, vertices, normals)
				count += 1
				if piece[RoutePieces.SOLID] > 0.5:
					all_corners.append(corners)
		var meshed: int = Time.get_ticks_usec() - usec
		var body: StaticBody3D = StaticBody3D.new()
		root.add_child(body)
		usec = Time.get_ticks_usec()
		for corners: PackedVector3Array in all_corners:
			var shape: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
			shape.points = corners
			var collider: CollisionShape3D = CollisionShape3D.new()
			collider.shape = shape
			body.add_child(collider)
			solid += 1
		var collided: int = Time.get_ticks_usec() - usec
		body.free()
		usec = Time.get_ticks_usec()
		var visuals: CourseVisuals = CourseVisuals.new()
		root.add_child(visuals)
		visuals.build(assembly.course, load(GameManager.SIMULATION_CONFIG_PATH) as SimulationConfig,
				assembly.previews)
		var built: int = Time.get_ticks_usec() - usec
		usec = Time.get_ticks_usec()
		visuals.free()
		var freed: int = Time.get_ticks_usec() - usec
		print("COST_PROBE round=%d load_usec=%d assemble_usec=%d pieces_usec=%d visuals_usec=%d"
				% [round_index, loaded, assembled, pieced, built]
				+ " free_usec=%d valid=%s pieces=%d solid=%d mesh_usec=%d colliders_usec=%d"
				% [freed, assembly.is_valid(), count, solid, meshed, collided]
				+ " proxies=%d" % proxies.size())
	quit(0)
