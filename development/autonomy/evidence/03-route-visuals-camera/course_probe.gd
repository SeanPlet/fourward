extends SceneTree
## Measuring probe of task 03-route-visuals-camera (evidence only, not a test): assembles the Phase 03
## course from the data files and prints its routes, knots, connectors (with the world positions of
## both sides), rails, transfers, previews, placements, gates, launches and proxies.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/course_probe.gd

const LAYOUT_PATH: String = "res://resources/maps/phase03_course.tres"
const REGISTRY_PATH: String = "res://resources/maps/segments/registry.tres"


func _initialize() -> void:
	var assembly: CourseAssembly = TrackAssembler.assemble(load(LAYOUT_PATH) as SegmentCourseLayout,
			load(REGISTRY_PATH) as SegmentRegistry)
	var course: RaceCourse = assembly.course
	print("PROBE valid=%s problems=%s" % [assembly.is_valid(), assembly.problems])
	var graph: RouteGraph = RouteGraph.new(course)
	print("PROBE course lanes=%d width=%s length=%s finish=%s checkpoints=%s" % [course.lane_count,
			course.lane_width_m, course.route_length_m, course.finish_s, course.checkpoints])
	print("PROBE main knots s=%s deg=%s" % [course.centerline_s, course.centerline_heading_deg])
	print("PROBE main elevation s=%s m=%s" % [course.elevation_s, course.elevation_m])
	for index: int in course.routes.size():
		var route: CourseRoute = course.routes[index]
		print("PROBE route %d lanes=%d length=%s gates=%s stages=%s" % [index + 1, route.lane_count,
				route.length_m, route.gate_s, route.gate_stages])
		print("PROBE route %d knots s=%s deg=%s" % [index + 1, route.centerline_s,
				route.centerline_heading_deg])
		print("PROBE route %d elevation s=%s m=%s" % [index + 1, route.elevation_s, route.elevation_m])
	for route_id: int in course.route_count():
		print("PROBE graph route %d length=%s gates=%s" % [route_id, graph.length(route_id),
				graph.gates_of(route_id)])
	for index: int in course.connectors.size():
		var connector: RouteConnector = course.connectors[index]
		var worst: float = 0.0
		for lane: int in connector.from_lanes.size():
			var a: Vector3 = course.to_world(connector.from_route, connector.from_s,
					course.lane_center_on(connector.from_route, connector.from_lanes[lane]), 0.0)
			var b: Vector3 = course.to_world(connector.to_route, connector.to_s,
					course.lane_center_on(connector.to_route, connector.to_lanes[lane]), 0.0)
			worst = maxf(worst, a.distance_to(b))
		var heading_a: Basis = course.centerline_transform(connector.from_route, connector.from_s).basis
		var heading_b: Basis = course.centerline_transform(connector.to_route, connector.to_s).basis
		print("PROBE connector %d kind=%d %d@%s -> %d@%s lanes %s -> %s technical=%s worst_m=%s"
				% [index, connector.kind, connector.from_route, connector.from_s, connector.to_route,
				connector.to_s, connector.from_lanes, connector.to_lanes, connector.technical, worst]
				+ " angle_deg=%s" % rad_to_deg(heading_a.get_rotation_quaternion().angle_to(
				heading_b.get_rotation_quaternion())))
	for rail: GrindRail in course.rails:
		print("PROBE rail %d route=%d lane=%d s=%s..%s heights s=%s m=%s entry=%s" % [rail.id,
				rail.route_id, rail.lane, rail.start_s, rail.end_s, rail.height_s, rail.height_m,
				rail.entry_s])
	for transfer: RailTransfer in course.rail_transfers:
		print("PROBE transfer %s" % var_to_str(transfer).replace("\n", " "))
	for preview: BranchPreview in assembly.previews:
		print("PROBE preview connector=%d marker_s=%s reaction=%s" % [preview.connector,
				preview.marker_s, preview.min_reaction_seconds])
	for placement: SegmentPlacement in assembly.placements:
		print("PROBE placement %d %s routes=%s start_s=%s base=%s" % [placement.position,
				placement.segment_id, placement.route_ids, placement.start_s, placement.base_height_m])
	if course.opportunity_set != null:
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			print("PROBE launch ramp route=%d lanes=%s s=%s..%s lip=%s landing=%s..%s lanes=%s" % [
					launch.ramp.route_id, launch.ramp.lanes, launch.ramp.start_s, launch.ramp.lip_s,
					launch.ramp.lip_height_m, launch.landing_start_s, launch.landing_end_s,
					launch.landing_lanes])
	var counts: Dictionary = {}
	for proxy: CollisionProxy in course.build_proxies():
		var key: String = "route %d %s" % [proxy.route_id, CourseVisuals.kind_of(proxy)]
		counts[key] = int(counts.get(key, 0)) + 1
		if proxy.route_id != 0 or proxy.kind_tag() == CollisionProxy.TAG_BLOCKS:
			print("PROBE proxy %d route=%d kind=%s s=%s..%s lateral=%s..%s height=%s..%s" % [proxy.id,
					proxy.route_id, CourseVisuals.kind_of(proxy), proxy.s_min, proxy.s_max,
					proxy.lateral_min, proxy.lateral_max, proxy.height_min, proxy.height_max])
	print("PROBE proxy counts %s" % counts)
	for route_id: int in course.route_count():
		var length: float = graph.length(route_id)
		var last: float = 0.0
		var line: PackedStringArray = PackedStringArray()
		var s: float = 0.0
		while s <= length:
			var plan: PackedFloat64Array = course.plan_at(route_id, s)
			var degrees: float = rad_to_deg(plan[2])
			if absf(degrees - last) > 0.5 or s == 0.0:
				line.append("%s:%.1f" % [s, degrees])
				last = degrees
			s += 2.0
		print("PROBE heading route %d %s" % [route_id, " ".join(line)])
	quit(0)
