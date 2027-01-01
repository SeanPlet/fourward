extends "res://tests/harness/suite.gd"
## The greybox drawing of a course with routes (scripts/environment/route_pieces.gd and
## scripts/environment/course_visuals.gd; task 03-route-visuals-camera; docs/TECHNICAL_PLAN.md
## TD-063) on the Phase 03 course and, for the drop, on a small course of data (`_drop_course`).
## Every piece is checked against the data of its route (surfaces, lane lines, edges and walls,
## gates, supports, dividers, rails and transfer cues, and the ramps and landing markings of the
## marked launches against the surface that the movement follows), every mesh against its pieces
## with corners that this suite computes itself through `RaceCourse.to_world`, every proxy mesh
## against its box on every route, the arrows of the branch previews against their marker, and the
## two sides of every fork, merge and drop against each other in the world. A headless run draws
## nothing: what the pieces look like is judged on the captures of the task.

const Segments := preload("res://tests/track_generation/segment_kit.gd")

## The two sides of a connector coincide in the world within this distance: positions are
## `Vector3` of 32-bit floats some hundred metres from the origin (about 0.06 mm of resolution).
const COINCIDE_M: float = 0.001
## A vertex of a mesh lies on a corner of its piece within this distance.
const VERTEX_M: float = 0.0001
const NUMBER: float = 0.000001

var _visuals: CourseVisuals = null


func tear_down() -> void:
	if _visuals != null:
		_visuals.free()
		_visuals = null


func test_every_route_is_covered_by_pieces_that_follow_its_data() -> void:
	var assembly: CourseAssembly = Segments.course()
	var course: RaceCourse = assembly.course
	check(RoutePieces.applies_to(course), "the Phase 03 course is drawn from pieces")
	var holes: Array[CollisionProxy] = _holes(course)
	var pieces: RoutePieces = RoutePieces.new()
	pieces.build(course, holes, assembly.previews)
	var thickness: float = CourseVisuals.SURFACE_THICKNESS_M
	for route_id: int in course.route_count():
		var note: String = "route %d" % route_id
		var half: float = RoutePieces.half_width(course, route_id)
		var start: float = -CourseVisuals.RUN_IN_M if route_id == 0 else 0.0
		var length: float = RoutePieces.route_length(course, route_id)
		var surface: Array = _of_route(pieces.pieces_of(CourseVisuals.BATCH_SURFACE), route_id)
		var groups: Dictionary[float, Array] = {}
		for piece: PackedFloat64Array in surface:
			if not groups.has(piece[RoutePieces.S0]):
				groups[piece[RoutePieces.S0]] = []
			groups[piece[RoutePieces.S0]].append(piece)
			check(_flat(piece, -thickness, 0.0), "%s: a surface piece from -%s to 0 m" % [note,
					thickness])
			var deck: bool = (RoutePieces.surface_y(course, route_id, piece[RoutePieces.S0]) >= 0.5
					or RoutePieces.surface_y(course, route_id, piece[RoutePieces.S1]) >= 0.5)
			check_eq(piece[RoutePieces.SOLID] > 0.5, deck, "%s: the surface at %s m is solid"
					% [note, piece[RoutePieces.S0]] + " where it is an elevated deck")
		var starts: Array = groups.keys()
		starts.sort()
		if not check(not starts.is_empty(), "%s has a surface" % note):
			continue
		check(absf(float(starts[0]) - start) < NUMBER, "%s: the surface starts at %s m" % [note,
				start])
		var reached: float = start
		var covered: bool = true
		var expected_lines: int = 0
		for s0: float in starts:
			var group: Array = groups[s0]
			covered = covered and absf(s0 - reached) < NUMBER
			var width: float = 0.0
			var s1: float = group[0][RoutePieces.S1]
			for piece: PackedFloat64Array in group:
				width += piece[RoutePieces.LATERAL1] - piece[RoutePieces.LATERAL0]
				covered = covered and absf(piece[RoutePieces.S1] - s1) < NUMBER
			var turns: bool = course.plan_at(route_id, s0)[2] != course.plan_at(route_id, s1)[2]
			check(s1 - s0 <= (RoutePieces.CURVE_PIECE_M if turns else RoutePieces.LEVEL_PIECE_M)
					+ NUMBER, "%s: the piece at %s m is short enough for its curve" % [note, s0])
			var s_mid: float = 0.5 * (s0 + s1)
			check(absf(width - 2.0 * half) < NUMBER or _in_hole(holes, route_id, s_mid, NAN),
					"%s: the surface at %s m spans every lane" % [note, s0])
			for line: int in range(1, course.lane_count_on(route_id)):
				if not _in_hole(holes, route_id, s_mid, -half + float(line) * course.lane_width_m):
					expected_lines += 1
			reached = s1
		check(covered, "%s: the surface pieces follow each other without a gap" % note)
		check(absf(reached - length) < NUMBER, "%s: the surface ends at %s m, got %s" % [note,
				length, reached])
		var lines: Array = _of_route(pieces.pieces_of(CourseVisuals.BATCH_LINES), route_id)
		check_eq(lines.size(), expected_lines, "%s: a lane line per lane boundary and piece, not"
				% note + " in a gap")
		var narrow: bool = RoutePieces.is_narrow(course, route_id)
		var sides: Array = _of_route(pieces.pieces_of(RoutePieces.BATCH_WALLS if narrow
				else CourseVisuals.BATCH_EDGES), route_id)
		check_eq(sides.size(), 2 * starts.size(), "%s: an %s on each side of each piece" % [note,
				"wall" if narrow else "edge"])
		for piece: PackedFloat64Array in sides:
			var outside: bool = (piece[RoutePieces.LATERAL1] <= -half + NUMBER
					or piece[RoutePieces.LATERAL0] >= half - NUMBER)
			check(outside and _flat(piece, -thickness, RoutePieces.WALL_HEIGHT_M if narrow
					else CourseVisuals.EDGE_HEIGHT_M), "%s: the sides lie outside the lanes" % note)
		_check_gates(course, pieces, route_id)
		_check_supports(course, pieces, route_id)
	check(RoutePieces.is_narrow(course, 2) and not RoutePieces.is_narrow(course, 1),
			"the shortcut (2 lanes) has walls, the elevated branch (3 lanes) edges")
	_check_rails(course, pieces)
	_check_launches(course, pieces)
	_check_dividers(course, pieces)
	_check_arrows(course, assembly, pieces)


func test_every_mesh_collider_arrow_and_proxy_is_drawn_from_its_data() -> void:
	var assembly: CourseAssembly = Segments.course()
	var course: RaceCourse = assembly.course
	var config: SimulationConfig = SimulationConfig.new()
	_visuals = CourseVisuals.new()
	_visuals.build(course, config, assembly.previews)
	var pieces: RoutePieces = _visuals.route_pieces()
	if not check_not_null(pieces, "the visuals of the Phase 03 course have pieces"):
		return
	var solid: Array[PackedVector3Array] = []
	for batch: StringName in pieces.batches():
		var node: MeshInstance3D = _visuals.piece_node(batch)
		if not check_not_null(node, "the batch %s has a node" % batch):
			continue
		var vertices: PackedVector3Array = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var list: Array = pieces.pieces_of(batch)
		if not check_eq(vertices.size(), 36 * list.size(), "vertices of %s" % batch):
			continue
		var wrong: int = 0
		for index: int in list.size():
			var corners: PackedVector3Array = _corners(course, list[index])
			var used: Dictionary[int, bool] = {}
			for vertex: int in 36:
				var corner: int = _nearest(corners, vertices[36 * index + vertex])
				if corner < 0:
					wrong += 1
				else:
					used[corner] = true
			wrong += 0 if used.size() == 8 else 1
			if (list[index] as PackedFloat64Array)[RoutePieces.SOLID] > 0.5:
				solid.append(corners)
		check_eq(wrong, 0, "vertices of %s that are not the corners of their piece" % batch)
	var body: StaticBody3D = _visuals.collider_body()
	check_eq(body.collision_layer, CourseVisuals.COLLIDER_LAYERS, "layer of the colliders")
	check_eq(body.collision_mask, 0, "the colliders look for nothing")
	var points: Array[PackedVector3Array] = _visuals.collider_points()
	if check_eq(points.size(), solid.size(), "one convex collider per solid piece"):
		var off: int = 0
		for index: int in points.size():
			for corner: int in 8:
				var gap: float = points[index][corner].distance_to(solid[index][corner])
				off += 0 if gap <= VERTEX_M else 1
		check_eq(off, 0, "corners of colliders that are not those of their piece")
	check_eq(body.get_child_count(), solid.size(), "collision shapes of the body")
	check(solid.size() > 0, "the gates, walls, supports and decks are solid: %d" % solid.size())
	_check_arrow_nodes(course, pieces)
	_check_proxy_nodes(course)
	# The launches are pieces (their meshes are checked above with every batch): no wedge or
	# marking of their own, which would stand on the level frame of the middle of the ramp.
	check_not_null(_visuals.piece_node(RoutePieces.BATCH_RAMPS), "the wedges of the ramps")
	check_not_null(_visuals.piece_node(RoutePieces.BATCH_LANDINGS), "the landing markings")
	check_eq(_visuals.launch_node_count(), 0, "wedges and markings outside the pieces")
	for launch: LaunchOpportunity in course.opportunity_set.launches:
		for lane: int in launch.ramp.lanes:
			check(_visuals.ramp_node(launch.ramp.id, lane) == null,
					"no wedge node for ramp %d in lane %d" % [launch.ramp.id, lane])
	var ramp_material: StandardMaterial3D = _visuals.piece_node(
			RoutePieces.BATCH_RAMPS).mesh.surface_get_material(0)
	var mark_material: StandardMaterial3D = _visuals.piece_node(
			RoutePieces.BATCH_LANDINGS).mesh.surface_get_material(0)
	check(ramp_material.albedo_color == CourseVisuals.COLORS[CourseVisuals.KIND_RAMP]
			and mark_material.albedo_color == CourseVisuals.COLORS[CourseVisuals.KIND_LANDING],
			"the ramps and the landing markings have the colours of those of a level course")
	check_eq(_visuals.piece_node(RoutePieces.BATCH_LANDINGS).cast_shadow,
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "the landing markings cast no shadow")


func test_the_two_sides_of_every_fork_merge_and_drop_coincide_in_the_world() -> void:
	var courses: Array[RaceCourse] = [Segments.course().course, _drop_course()]
	var drops: int = 0
	for course: RaceCourse in courses:
		for index: int in course.connectors.size():
			var connector: RouteConnector = course.connectors[index]
			var note: String = "%s connector %d" % [course.course_id, index]
			var worst: float = 0.0
			for place: int in connector.from_lanes.size():
				for edge: float in [-0.5, 0.0, 0.5]:
					var shift: float = edge * course.lane_width_m
					var from_point: Vector3 = course.to_world(connector.from_route,
							connector.from_s,
							course.lane_center_on(connector.from_route, connector.from_lanes[place])
							+ shift, 0.0)
					var to_point: Vector3 = course.to_world(connector.to_route, connector.to_s,
							course.lane_center_on(connector.to_route, connector.to_lanes[place])
							+ shift, 0.0)
					var offset: Vector3 = to_point - from_point
					if connector.kind == RouteConnector.Kind.DROP:
						check(offset.y < -1.0, "%s: the route that drops ends above the other"
								% note)
						offset.y = 0.0
					worst = maxf(worst, offset.length())
			check(worst <= COINCIDE_M, "%s: both sides lie within %s m, worst %s m" % [note,
					COINCIDE_M, worst])
			var from_frame: Transform3D = course.centerline_transform(connector.from_route,
					connector.from_s)
			var to_frame: Transform3D = course.centerline_transform(connector.to_route,
					connector.to_s)
			check(from_frame.basis.z.dot(to_frame.basis.z) >= 1.0 - NUMBER,
					"%s: both sides have one heading" % note)
			drops += 1 if connector.kind == RouteConnector.Kind.DROP else 0
	check(drops > 0, "a drop is among the connectors that are compared")


## A course of data alone (no race is run on it) with a drop whose two sides meet in the world: the
## Phase 03 course has no drop (docs/KNOWN_ISSUES.md KI-077 item 6), and the branches of the fixture
## course of tests/race/route_kit.gd have no shape in the world (KI-074). A straight branch of two
## lanes forks off lanes 0 and 1 of route 0 at 50 m, climbs to 2.5 m and drops back on to the same
## lanes 40 m later.
func _drop_course() -> RaceCourse:
	var course: RaceCourse = RaceCourse.new()
	course.course_id = &"drop_fixture"
	course.route_length_m = 200.0
	course.finish_s = 190.0
	course.routes = [CourseRoute.create(40.0, 2, PackedInt32Array(), PackedFloat64Array(),
			PackedFloat64Array([0.0, 10.0, 30.0]), PackedFloat64Array([0.0, 2.5, 2.5]))]
	var lanes: PackedInt32Array = PackedInt32Array([0, 1])
	course.connectors = [
		RouteConnector.create(RouteConnector.Kind.FORK, 0, 50.0, 1, 0.0, lanes, lanes),
		RouteConnector.create(RouteConnector.Kind.DROP, 1, 40.0, 0, 90.0, lanes, lanes),
	]
	return course


## The gap proxies that stand still, as `CourseVisuals` cuts them out of the surface.
func _holes(course: RaceCourse) -> Array[CollisionProxy]:
	var holes: Array[CollisionProxy] = []
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.is_gap() and proxy.schedule == null:
			holes.append(proxy)
	return holes


## True if one of the gaps `holes` (`_holes`, built once per course) lies on the route at `s` (and,
## unless `lateral` is NAN, at that lateral place).
func _in_hole(holes: Array[CollisionProxy], route_id: int, s: float, lateral: float) -> bool:
	for hole: CollisionProxy in holes:
		if (hole.route_id == route_id and hole.s_min < s and s < hole.s_max
				and (is_nan(lateral)
				or (hole.lateral_min < lateral and lateral < hole.lateral_max))):
			return true
	return false


func _of_route(list: Array, route_id: int) -> Array:
	var found: Array = []
	for piece: PackedFloat64Array in list:
		if int(piece[RoutePieces.ROUTE]) == route_id:
			found.append(piece)
	return found


## True if the piece has this bottom and this top at both ends.
func _flat(piece: PackedFloat64Array, bottom: float, top: float) -> bool:
	return (absf(piece[RoutePieces.BOTTOM0] - bottom) < NUMBER
			and absf(piece[RoutePieces.BOTTOM1] - bottom) < NUMBER
			and absf(piece[RoutePieces.TOP0] - top) < NUMBER
			and absf(piece[RoutePieces.TOP1] - top) < NUMBER)


## The eight corners of a piece, computed here from its values (bit 0 the far end, bit 1 the right
## side, bit 2 the top).
func _corners(course: RaceCourse, piece: PackedFloat64Array) -> PackedVector3Array:
	var found: PackedVector3Array = PackedVector3Array()
	for corner: int in 8:
		var far: bool = (corner & 1) != 0
		var top: bool = (corner & 4) != 0
		var height: float = piece[RoutePieces.TOP1 if far else RoutePieces.TOP0] if top else piece[
				RoutePieces.BOTTOM1 if far else RoutePieces.BOTTOM0]
		found.append(course.to_world(int(piece[RoutePieces.ROUTE]),
				piece[RoutePieces.S1 if far else RoutePieces.S0],
				piece[RoutePieces.LATERAL1 if (corner & 2) != 0 else RoutePieces.LATERAL0], height))
	return found


func _nearest(corners: PackedVector3Array, point: Vector3) -> int:
	for index: int in corners.size():
		if corners[index].distance_to(point) <= VERTEX_M:
			return index
	return -1


## Route 0: a gate at every checkpoint and at the finish; a branch: one at each of its gates.
func _check_gates(course: RaceCourse, pieces: RoutePieces, route_id: int) -> void:
	var gates: PackedFloat64Array = PackedFloat64Array()
	if route_id == 0:
		gates.append_array(course.checkpoints)
		gates.append(course.finish_s)
	else:
		gates = course.routes[route_id - 1].gate_s
	var posts: Array = _of_route(pieces.pieces_of(CourseVisuals.BATCH_CHECKPOINTS), route_id)
	posts.append_array(_of_route(pieces.pieces_of(CourseVisuals.BATCH_FINISH), route_id))
	for gate_s: float in gates:
		var solid: int = 0
		for piece: PackedFloat64Array in posts:
			var middle: float = 0.5 * (piece[RoutePieces.S0] + piece[RoutePieces.S1])
			if absf(middle - gate_s) < NUMBER and piece[RoutePieces.SOLID] > 0.5:
				solid += 1
		check_eq(solid, 3, "route %d: the gate at %s m has two posts and a beam" % [route_id,
				gate_s])


## Two supports every `SUPPORT_SPACING_M` where the surface lies `SUPPORT_MIN_M` high or more, from
## the level of the ground surface to the bottom of the surface.
func _check_supports(course: RaceCourse, pieces: RoutePieces, route_id: int) -> void:
	var supports: Array = _of_route(pieces.pieces_of(RoutePieces.BATCH_SUPPORTS), route_id)
	var expected: int = 0
	var s: float = 0.5 * RoutePieces.SUPPORT_SPACING_M
	while s < RoutePieces.route_length(course, route_id):
		if RoutePieces.surface_y(course, route_id, s) >= RoutePieces.SUPPORT_MIN_M:
			expected += 2
		s += RoutePieces.SUPPORT_SPACING_M
	check_eq(supports.size(), expected, "route %d: supports" % route_id)
	var thickness: float = CourseVisuals.SURFACE_THICKNESS_M
	for piece: PackedFloat64Array in supports:
		var corners: PackedVector3Array = _corners(course, piece)
		var ground: bool = true
		for corner: int in 4:
			ground = ground and absf(corners[corner].y + thickness) <= VERTEX_M
		check(ground and absf(piece[RoutePieces.TOP0] + thickness) < NUMBER,
				"route %d: the support at %s m stands on the ground level and meets the deck" % [
				route_id, piece[RoutePieces.S0]])
	if route_id == 1:
		check(expected > 0, "the elevated branch stands on supports")


## The bar of each rail follows the centre of its lane at the height of its profile from its start
## to its end; a transfer has two ties and a marking over its window between the two lanes.
func _check_rails(course: RaceCourse, pieces: RoutePieces) -> void:
	var bars: Array = pieces.pieces_of(RoutePieces.BATCH_RAILS)
	for rail: GrindRail in course.rails:
		var lateral: float = course.lane_center_on(rail.route_id, rail.lane)
		var reached: float = rail.start_s
		var follows: bool = true
		for piece: PackedFloat64Array in bars:
			var middle: float = 0.5 * (piece[RoutePieces.LATERAL0] + piece[RoutePieces.LATERAL1])
			if (int(piece[RoutePieces.ROUTE]) != rail.route_id
					or piece[RoutePieces.S0] < rail.start_s - NUMBER
					or piece[RoutePieces.S1] > rail.end_s + NUMBER
					or absf(middle - lateral) > NUMBER):
				continue
			follows = follows and absf(piece[RoutePieces.S0] - reached) < NUMBER
			var top0: float = rail.height_at(piece[RoutePieces.S0])
			var top1: float = rail.height_at(piece[RoutePieces.S1])
			follows = (follows and absf(piece[RoutePieces.TOP0] - top0) < NUMBER
					and absf(piece[RoutePieces.TOP1] - top1) < NUMBER)
			reached = piece[RoutePieces.S1]
		check(follows and absf(reached - rail.end_s) < NUMBER, ("the bar of rail %d runs from %s"
				+ " to %s m on lane %d at its height, reached %s") % [rail.id, rail.start_s,
				rail.end_s,
				rail.lane, reached])
	var cues: Array = pieces.pieces_of(RoutePieces.BATCH_TRANSFERS)
	check_eq(cues.size(), 3 * course.rail_transfers.size(), "two ties and a marking per transfer")
	for transfer: RailTransfer in course.rail_transfers:
		var from: GrindRail = course.rail_of(transfer.from_rail_id)
		var to: GrindRail = course.rail_of(transfer.to_rail_id)
		var window_end: float = transfer.at_s + transfer.window_length(from.speed_cap_mps)
		var low: float = minf(course.lane_center_on(from.route_id, from.lane),
				course.lane_center_on(to.route_id, to.lane))
		var marked: bool = false
		for piece: PackedFloat64Array in cues:
			marked = marked or (absf(piece[RoutePieces.S0] - transfer.at_s) < NUMBER
					and absf(piece[RoutePieces.S1] - window_end) < NUMBER
					and absf(piece[RoutePieces.LATERAL0] - low) < NUMBER)
		check(marked, "the window of transfer %d is marked from %s to %s m" % [transfer.id,
				transfer.at_s, window_end])


## The marked launches: in each lane of a ramp, pieces from its start to its lip without a gap, one
## lane wide, from the bottom of the route surface up to the surface of the ramp that the movement
## follows (`LaunchRamp.surface_height`, above the route surface), ended at every knot of the
## route and not solid; over each lane of a landing surface a flat marking along it. The ramp of
## R04 lies on the surface that falls by its lip height (docs/TRACK_SEGMENT_GUIDE.md), so its top
## is a level deck in the world: the top at its start and at its lip lie at one height.
func _check_launches(course: RaceCourse, pieces: RoutePieces) -> void:
	var launches: Array[LaunchOpportunity] = course.opportunity_set.launches
	if not check_eq(launches.size(), 1, "marked launches of the Phase 03 course"):
		return
	var bottom: float = -CourseVisuals.SURFACE_THICKNESS_M
	var wedges: Array = pieces.pieces_of(RoutePieces.BATCH_RAMPS)
	var marks: Array = pieces.pieces_of(RoutePieces.BATCH_LANDINGS)
	var wedges_found: int = 0
	var marks_found: int = 0
	for launch: LaunchOpportunity in launches:
		var ramp: LaunchRamp = launch.ramp
		var knots: PackedFloat64Array = _knots_of(course, ramp.route_id)
		for lane: int in ramp.lanes:
			var note: String = "ramp %d, lane %d" % [ramp.id, lane]
			var own: Array = _lane_pieces(course, wedges, ramp.route_id, lane, ramp.start_s,
					ramp.lip_s)
			wedges_found += own.size()
			var reached: float = ramp.start_s
			var follows: bool = not own.is_empty()
			var ends: Dictionary[float, bool] = {}
			for piece: PackedFloat64Array in own:
				var top0: float = ramp.surface_height(piece[RoutePieces.S0])
				var top1: float = ramp.surface_height(piece[RoutePieces.S1])
				follows = (follows and absf(piece[RoutePieces.S0] - reached) < NUMBER
						and absf(piece[RoutePieces.BOTTOM0] - bottom) < NUMBER
						and absf(piece[RoutePieces.BOTTOM1] - bottom) < NUMBER
						and absf(piece[RoutePieces.TOP0] - top0) < NUMBER
						and absf(piece[RoutePieces.TOP1] - top1) < NUMBER
						and piece[RoutePieces.SOLID] < 0.5)
				ends[piece[RoutePieces.S1]] = true
				reached = piece[RoutePieces.S1]
			check(follows and absf(reached - ramp.lip_s) < NUMBER, ("%s: from the bottom of the"
					+ " surface up to the surface of the ramp, %s to %s m without a gap, not solid;"
					+ " reached %s") % [note, ramp.start_s, ramp.lip_s, reached])
			var missed: int = 0
			for knot: float in knots:
				var inside: bool = knot > ramp.start_s + NUMBER and knot < ramp.lip_s - NUMBER
				if inside and not ends.has(knot):
					missed += 1
			check_eq(missed, 0, "%s: knots of the route inside the ramp that end no piece" % note)
			if not own.is_empty():
				var first: PackedVector3Array = _corners(course, own[0])
				var last: PackedVector3Array = _corners(course, own[own.size() - 1])
				# Corner 4: the near left top; corner 5: the far left top (`RoutePieces.corners`).
				check(absf(first[4].y - last[5].y) <= VERTEX_M, ("%s: a level deck in the world,"
						+ " top %.4f m at the start and %.4f m at the lip") % [note, first[4].y,
						last[5].y])
				var below_lip: float = RoutePieces.surface_y(course, ramp.route_id, ramp.lip_s)
				check(absf(last[5].y - below_lip - ramp.lip_height_m) <= VERTEX_M,
						"%s: the drop at the lip is the lip height, %.4f m" % [note,
						last[5].y - below_lip])
		for lane: int in launch.landing_lanes:
			var own: Array = _lane_pieces(course, marks, ramp.route_id, lane,
					launch.landing_start_s, launch.landing_end_s)
			marks_found += own.size()
			var reached: float = launch.landing_start_s
			var flat: bool = not own.is_empty()
			var mark: float = CourseVisuals.LANDING_MARK_HEIGHT_M
			for piece: PackedFloat64Array in own:
				flat = (flat and absf(piece[RoutePieces.S0] - reached) < NUMBER
						and absf(piece[RoutePieces.BOTTOM0]) < NUMBER
						and absf(piece[RoutePieces.BOTTOM1]) < NUMBER
						and absf(piece[RoutePieces.TOP0] - mark) < NUMBER
						and absf(piece[RoutePieces.TOP1] - mark) < NUMBER
						and piece[RoutePieces.SOLID] < 0.5)
				reached = piece[RoutePieces.S1]
			check(flat and absf(reached - launch.landing_end_s) < NUMBER, ("landing surface %d,"
					+ " lane %d: a flat marking from %s to %s m, reached %s") % [launch.landing_id,
					lane, launch.landing_start_s, launch.landing_end_s, reached])
	check_eq(wedges_found, wedges.size(), "pieces of the ramps that lie in a lane of a ramp")
	check_eq(marks_found, marks.size(), "pieces of the landing markings that lie in a lane of one")


## The pieces of a batch on one lane of a route (one lane wide around its centre) between two
## places, in the order of the batch.
func _lane_pieces(course: RaceCourse, batch: Array, route_id: int, lane: int, from_s: float,
		to_s: float) -> Array:
	var centre: float = course.lane_center_on(route_id, lane)
	var half_lane: float = 0.5 * course.lane_width_m
	var found: Array = []
	for piece: PackedFloat64Array in batch:
		if (int(piece[RoutePieces.ROUTE]) == route_id
				and absf(piece[RoutePieces.LATERAL0] - (centre - half_lane)) < NUMBER
				and absf(piece[RoutePieces.LATERAL1] - (centre + half_lane)) < NUMBER
				and piece[RoutePieces.S0] >= from_s - NUMBER
				and piece[RoutePieces.S1] <= to_s + NUMBER):
			found.append(piece)
	return found


## The knots of the heading and of the elevation of a route.
func _knots_of(course: RaceCourse, route_id: int) -> PackedFloat64Array:
	var knots: PackedFloat64Array = PackedFloat64Array()
	if route_id == 0:
		knots.append_array(course.centerline_s)
		knots.append_array(course.elevation_s)
	else:
		knots.append_array(course.routes[route_id - 1].centerline_s)
		knots.append_array(course.routes[route_id - 1].elevation_s)
	return knots


## A divider runs along the edge of the branch of each fork and merge on the side where the lanes of
## the parent go on, on every branch that has no walls.
func _check_dividers(course: RaceCourse, pieces: RoutePieces) -> void:
	var dividers: Array = pieces.pieces_of(RoutePieces.BATCH_DIVIDERS)
	for connector: RouteConnector in course.connectors:
		var fork: bool = connector.kind == RouteConnector.Kind.FORK
		var branch: int = connector.to_route if fork else connector.from_route
		var parent: int = connector.from_route if fork else connector.to_route
		var lanes: PackedInt32Array = connector.from_lanes if fork else connector.to_lanes
		if connector.kind == RouteConnector.Kind.DROP or RoutePieces.is_narrow(course, branch):
			continue
		var at: float = connector.to_s if fork else connector.from_s
		var half: float = RoutePieces.half_width(course, branch)
		for side: float in [-1.0, 1.0]:
			var wanted: bool = lanes[0] > 0 if side < 0.0 else (lanes[lanes.size() - 1]
					< course.lane_count_on(parent) - 1)
			var found: bool = false
			for piece: PackedFloat64Array in dividers:
				var edge: float = (piece[RoutePieces.LATERAL1] if side < 0.0
						else piece[RoutePieces.LATERAL0])
				found = found or (int(piece[RoutePieces.ROUTE]) == branch
						and absf(edge - side * half) < NUMBER and (absf(piece[RoutePieces.S0] - at)
						< NUMBER or absf(piece[RoutePieces.S1] - at) < NUMBER))
			check_eq(found, wanted, "route %d at %s m: a divider on the %s side" % [branch, at,
					"left" if side < 0.0 else "right"])


## One arrow per lane of the route that a fork leaves, at its marker: on a lane that the fork takes
## turned to the side where the branch lies 20 m after the fork.
func _check_arrows(course: RaceCourse, assembly: CourseAssembly, pieces: RoutePieces) -> void:
	var arrows: Array[Dictionary] = pieces.arrows()
	var expected: int = 0
	for preview: BranchPreview in assembly.previews:
		expected += course.lane_count_on(course.connectors[preview.connector].from_route)
	check_eq(arrows.size(), expected, "one arrow per lane of each preview")
	check(assembly.previews.size() >= 2, "the course has its previews: %d"
			% assembly.previews.size())
	for arrow: Dictionary in arrows:
		var preview: BranchPreview = assembly.previews[int(arrow["preview"])]
		var fork: RouteConnector = course.connectors[preview.connector]
		var lane: int = arrow["lane"]
		check_eq(bool(arrow["branch"]), fork.from_lanes.has(lane),
				"the kind of the arrow of lane %d"
				% lane)
		check_eq(float(arrow["s"]), preview.marker_s, "the arrow stands at the marker")
		if not bool(arrow["branch"]):
			check_eq(int(arrow["turn"]), 0, "an arrow of a lane that stays points along the route")
			continue
		var frame: Transform3D = course.centerline_transform(fork.from_route, fork.from_s + 20.0)
		var last: int = fork.from_lanes.size() - 1
		var to_middle: float = 0.5 * (course.lane_center_on(fork.to_route, fork.to_lanes[0])
				+ course.lane_center_on(fork.to_route, fork.to_lanes[last]))
		var from_middle: float = 0.5 * (course.lane_center_on(fork.from_route, fork.from_lanes[0])
				+ course.lane_center_on(fork.from_route, fork.from_lanes[last]))
		var across: float = (course.to_world(fork.to_route, fork.to_s + 20.0, to_middle, 0.0)
				- course.to_world(fork.from_route, fork.from_s + 20.0, from_middle, 0.0)).dot(
				frame.basis.x)
		var side: int = 0 if absf(across) < RoutePieces.SIDE_MIN_M else (1 if across > 0.0 else -1)
		check_eq(int(arrow["turn"]), side, "the branch arrow of lane %d turns to the branch" % lane)


func _check_arrow_nodes(course: RaceCourse, pieces: RoutePieces) -> void:
	check_eq(_visuals.arrow_count(), pieces.arrows().size(), "arrow nodes")
	var stay: int = CourseVisuals.arrow_outline(false).size()
	var branch: int = CourseVisuals.arrow_outline(true).size()
	check(stay != branch, "the two arrows differ in shape: %d and %d outline points" % [stay,
			branch])
	for arrow: Dictionary in pieces.arrows():
		var lane: int = arrow["lane"]
		var node: MeshInstance3D = _visuals.arrow_node(int(arrow["preview"]), lane)
		if not check_not_null(node, "the arrow of lane %d" % lane):
			continue
		var route_id: int = arrow["route"]
		var s: float = arrow["s"]
		check(node.transform.origin.distance_to(course.to_world(route_id, s,
				course.lane_center_on(route_id, lane), CourseVisuals.ARROW_LIFT_M)) <= VERTEX_M,
				"the arrow of lane %d lies on its lane at the marker" % lane)
		var vertices: PackedVector3Array = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		check_eq(vertices.size(), branch if bool(arrow["branch"]) else stay,
				"vertices of the arrow")
		var forward: Vector3 = -node.transform.basis.z
		var along: Vector3 = -course.centerline_transform(route_id, s).basis.z
		var turn: float = rad_to_deg(along.signed_angle_to(forward, Vector3.DOWN))
		check(absf(turn - float(int(arrow["turn"])) * CourseVisuals.ARROW_TURN_DEG) < 0.001,
				"the arrow of lane %d turns %s degrees to the right, got %s" % [lane,
				float(int(arrow["turn"])) * CourseVisuals.ARROW_TURN_DEG, turn])


## Every proxy that stands still has a visual whose mesh is its box, on every route.
func _check_proxy_nodes(course: RaceCourse) -> void:
	var routes: Dictionary[int, int] = {}
	for proxy: CollisionProxy in course.build_proxies():
		var node: MeshInstance3D = _visuals.proxy_node(proxy.id)
		if not check_not_null(node, "the visual of proxy %d" % proxy.id) or proxy.schedule != null:
			continue
		routes[proxy.route_id] = int(routes.get(proxy.route_id, 0)) + 1
		var size: Vector3 = Vector3(proxy.lateral_max - proxy.lateral_min,
				proxy.height_max - proxy.height_min, proxy.s_max - proxy.s_min)
		var lift: float = 0.5 * size.y
		if proxy.is_gap():
			size.y = CourseVisuals.PIT_DEPTH_M
			lift = -0.5 * CourseVisuals.PIT_DEPTH_M
		check(node.mesh.get_aabb().size.distance_to(size) <= VERTEX_M,
				"the mesh of proxy %d is its box" % proxy.id)
		var s_mid: float = 0.5 * (proxy.s_min + proxy.s_max)
		check(node.transform.origin.distance_to(course.to_world(proxy.route_id, s_mid,
				0.5 * (proxy.lateral_min + proxy.lateral_max), proxy.height_min + lift))
				<= VERTEX_M,
				"proxy %d stands where its route has it" % proxy.id)
	check(routes.size() > 1, "proxies that stand still on more than one route: %s" % routes)
