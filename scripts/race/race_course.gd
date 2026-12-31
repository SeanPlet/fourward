class_name RaceCourse
extends Resource
## A hand-authored course (docs/plans/PHASE_01.md section 4.4; docs/TECHNICAL_PLAN.md TD-005
## and TD-033): one straight route with lanes, hazards placed in rows, checkpoint gates that
## cut the route into stages, a finish gate, recovery anchors, and the two durations that
## frame a race on it. Data: resources/maps/. Phase 03 adds curves and branches, Phase 04
## replaces the hand-authored rows by a generated manifest.
##
## Hazards are written as rows: `row_s[i]` is the position of row i along the route and
## `row_cells[i]` one character per lane, from the left. `.` is a free lane; any other
## character is a key of `shape_keys` and places the shape with the same index of `shapes`
## (resources/obstacles/) in that lane, with the id `proxy_id(row, lane)`.
##
## Track-local coordinates become world coordinates in `centerline_transform` and nowhere
## else: it alone reads the knots of the centrelines (`centerline_s`, and those of each branch).
## The simulation never calls it (R4).
##
## Routes (TD-057; docs/plans/PHASE_03.md section 4.5): the fields above describe route 0, the
## main route. `routes` adds branches (route i + 1 is `routes[i]`) and `connectors` the forks,
## merges and drops between them (`RouteGraph` checks them and maps their progress). A course
## without branches is the course of Phase 01 and 02, unchanged in every function.

## The cell of a lane without a hazard.
const FREE_CELL: String = "."
## Two gates are at least this far apart, so that no tick crosses two of them.
const MIN_GATE_SPACING_M: float = 1.0
## No proxy reaches nearer than this to a recovery anchor along the route, in its lane.
const ANCHOR_CLEARANCE_M: float = 1.0
## The proxies of a row have the ids `(row + 1) * ROW_ID_STEP + lane`.
const ROW_ID_STEP: int = 10
## The proxies of a row of a branch have the ids `route * ROUTE_ID_STEP + proxy_id(row, lane)`.
const ROUTE_ID_STEP: int = 100000
## A solid proxy whose height range meets the required clearance of a rail keeps this distance
## from the rail along the route, in the lane of the rail (TD-058).
const RAIL_CLEARANCE_M: float = 1.0

@export var course_id: StringName = &""
## Lanes of the route (MASTER 6) and their width (01 "Baseline movement"). A race needs them
## equal to the tunables of the movement.
@export var lane_count: int = 5
@export var lane_width_m: float = 2.2
## Length of the surface, and the position of the finish gate on it, in metres.
@export var route_length_m: float = 0.0
@export var finish_s: float = 0.0
## Positions of the checkpoint gates along the route, in order. Stage i ends at gate i; the
## last stage ends at the finish gate.
@export var checkpoints: PackedFloat64Array = PackedFloat64Array()
## The lane in which the racer of each slot starts.
@export var start_lanes: PackedInt32Array = PackedInt32Array()
## Length of the countdown before the first racing tick (TD-033).
@export var countdown_seconds: float = 3.0
## Hard limit of the race time, counted from the first racing tick (04).
@export var time_limit_seconds: float = 110.0
## The characters of `row_cells`, and the shape that each of them places.
@export var shape_keys: PackedStringArray = PackedStringArray()
@export var shapes: Array[CollisionProxy] = []
@export var row_s: PackedFloat64Array = PackedFloat64Array()
@export var row_cells: PackedStringArray = PackedStringArray()
@export var anchors: Array[RecoveryAnchor] = []
## The skill opportunities of the hazards (docs/FLOW_SYSTEM.md section 14; TD-048): data under
## resources/maps/. Null: a course without opportunities, on which no perfect action exists.
@export var opportunity_set: SkillOpportunitySet = null
## The branches: route i + 1 is entry i (TD-057). Empty: a course of one route.
@export var routes: Array[CourseRoute] = []
## The forks, merges and drops between the routes.
@export var connectors: Array[RouteConnector] = []
## The elevation profile of route 0 (`CourseRoute.elevation_s`). Empty: level at 0 m.
@export var elevation_s: PackedFloat64Array = PackedFloat64Array()
@export var elevation_m: PackedFloat64Array = PackedFloat64Array()
## The rails of the course and the marked transfers between them (TD-058; docs/FLOW_SYSTEM.md
## section 20). Empty: a course without a rail.
@export var rails: Array[GrindRail] = []
@export var rail_transfers: Array[RailTransfer] = []
## Knots of the heading of route 0 seen from above, in degrees to the right of the direction of
## the start: linear between the knots, constant beyond them (`CourseRoute.plan_at`). Empty: a
## straight route. Presentation data that `centerline_transform` alone reads (ARCHITECTURE R4):
## no step of the simulation and no problem of the course depends on it.
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()


## Metres from the centreline to the centre of the lane; positive is to the right.
func lane_center(lane: int) -> float:
	return (float(lane) - 0.5 * float(lane_count - 1)) * lane_width_m


## The number of routes: route 0 and the branches.
func route_count() -> int:
	return routes.size() + 1


## True if the course has branches, connectors or an elevation profile: `RouteGraph` checks it.
func has_route_graph() -> bool:
	return (not routes.is_empty() or not connectors.is_empty() or not elevation_s.is_empty()
			or not elevation_m.is_empty())


## The lanes of a route; 0 for a route that the course does not have.
func lane_count_on(route_id: int) -> int:
	if route_id == 0:
		return lane_count
	if route_id < 0 or route_id > routes.size() or routes[route_id - 1] == null:
		return 0
	return routes[route_id - 1].lane_count


## Metres from the centreline of a route to the centre of one of its lanes.
func lane_center_on(route_id: int, lane: int) -> float:
	return (float(lane) - 0.5 * float(lane_count_on(route_id) - 1)) * lane_width_m


## The id of the proxy that a row of a route places in a lane: on route 0 `proxy_id`.
func proxy_id_on(route_id: int, row: int, lane: int) -> int:
	return route_id * ROUTE_ID_STEP + proxy_id(row, lane)


## The network of routes that the movement reads, or null for a course of one route: then the
## movement is the one of a single route (`MovementIntegrator`). For a course without problems.
func build_route_network() -> RouteNetwork:
	if routes.is_empty():
		return null
	return RouteGraph.new(self).build_network()


## The rails and the rail transfers that the movement reads (TD-058), or null for a course without
## a rail: then no racer grinds. For a course without problems.
func build_rail_field() -> RailField:
	if rails.is_empty():
		return null
	var lane_counts: PackedInt32Array = PackedInt32Array()
	for route_id: int in route_count():
		lane_counts.append(lane_count_on(route_id))
	return RailField.new(rails, rail_transfers, lane_counts, lane_width_m)


## The rail with this id, or null.
func rail_of(rail_id: int) -> GrindRail:
	for rail: GrindRail in rails:
		if rail != null and rail.id == rail_id:
			return rail
	return null


## The number of stages: one more than there are checkpoints.
func stage_count() -> int:
	return checkpoints.size() + 1


## The position of the gate that ends a stage: a checkpoint, or the finish gate.
func gate_s(stage: int) -> float:
	return checkpoints[stage] if stage < checkpoints.size() else finish_s


## The id of the proxy that a row places in a lane.
func proxy_id(row: int, lane: int) -> int:
	return (row + 1) * ROW_ID_STEP + lane


## The proxies of the course: a placed copy of its shape for every cell that holds a key, in
## the order of the rows and, inside a row, of the lanes; route 0 first, then each branch in turn.
func build_proxies() -> Array[CollisionProxy]:
	var proxies: Array[CollisionProxy] = []
	_place_rows(proxies, 0, row_s, row_cells)
	for index: int in routes.size():
		if routes[index] != null:
			_place_rows(proxies, index + 1, routes[index].row_s, routes[index].row_cells)
	return proxies


func _place_rows(proxies: Array[CollisionProxy], route_id: int, positions: PackedFloat64Array,
		cells_of_rows: PackedStringArray) -> void:
	var lanes: int = lane_count_on(route_id)
	var rows: int = mini(positions.size(), cells_of_rows.size())
	for row: int in rows:
		var cells: String = cells_of_rows[row]
		for lane: int in mini(cells.length(), lanes):
			var shape_index: int = shape_keys.find(cells[lane])
			if shape_index < 0 or shape_index >= shapes.size() or shapes[shape_index] == null:
				continue
			var proxy: CollisionProxy = shapes[shape_index].placed(
					proxy_id_on(route_id, row, lane), positions[row],
					lane_center_on(route_id, lane))
			if route_id != 0:
				proxy.route_id = route_id
			proxies.append(proxy)


## Where the centreline of a route is in the world after `s` metres, and how it is turned:
## the basis points to the right (x), up (y) and against the direction of travel (z). The one
## place where track-local coordinates become world coordinates. Route 0 starts at the origin
## along the negative z axis and follows the knots of its heading (`centerline_s`; straight
## without them), at the height of its elevation profile. A branch starts at the point of its
## fork in the direction of the route that it leaves there, placed so that every lane of the fork
## goes on where it was, and follows its own knots (`CourseRoute.centerline_s`; straight on
## without them).
func centerline_transform(route_id: int, s: float) -> Transform3D:
	# A straight route 0 (every course without knots) costs no list: the camera, the visuals and
	# the stand-ins ask for it every frame. The same values as the general path below.
	if ((route_id <= 0 or route_id > routes.size())
			and (centerline_s.is_empty() or centerline_heading_deg.is_empty())):
		return Transform3D(Basis.IDENTITY,
				Vector3(0.0, CourseRoute.profile_at(elevation_s, elevation_m, s), -s))
	var plan: PackedFloat64Array = plan_at(route_id, s)
	var height: float = CourseRoute.profile_at(elevation_s, elevation_m, s)
	if route_id > 0 and route_id <= routes.size():
		var route: CourseRoute = routes[route_id - 1]
		height = (CourseRoute.profile_at(route.elevation_s, route.elevation_m, s)
				if route != null else 0.0)
	var basis: Basis = Basis.IDENTITY if plan[2] == 0.0 else Basis(Vector3.UP, -plan[2])
	return Transform3D(basis, Vector3(plan[0], height, -plan[1]))


## The centreline of `centerline_transform` seen from above, in full precision: where the
## centreline of a route is after `s` metres, as the metres to the right of the start of route 0,
## the metres along the direction of that start, and the heading in radians to the right of it.
## Presentation data, like `centerline_transform` (R4).
func plan_at(route_id: int, s: float) -> PackedFloat64Array:
	return _plan_at(route_id, s, 0)


## `plan_at`. A branch starts at its fork, moved across by the shift of the lane map. `depth`
## stops a chain of forks that does not end (a course with problems).
func _plan_at(route_id: int, s: float, depth: int) -> PackedFloat64Array:
	if route_id <= 0 or route_id > routes.size():
		return CourseRoute.plan_at(centerline_s, centerline_heading_deg, s)
	var route: CourseRoute = routes[route_id - 1]
	var own: PackedFloat64Array = PackedFloat64Array([0.0, s, 0.0])
	if route != null:
		own = CourseRoute.plan_at(route.centerline_s, route.centerline_heading_deg, s)
	for connector: RouteConnector in connectors:
		if (connector == null or connector.kind != RouteConnector.Kind.FORK
				or connector.to_route != route_id or connector.from_lanes.is_empty()
				or connector.to_lanes.is_empty() or depth > routes.size()):
			continue
		var fork: PackedFloat64Array = _plan_at(connector.from_route, connector.from_s, depth + 1)
		var right: float = (lane_center_on(connector.from_route, connector.from_lanes[0])
				- lane_center_on(route_id, connector.to_lanes[0]) + own[0])
		return PackedFloat64Array([
			fork[0] + right * cos(fork[2]) + own[1] * sin(fork[2]),
			fork[1] - right * sin(fork[2]) + own[1] * cos(fork[2]),
			fork[2] + own[2],
		])
	return own


## The world position of a track-local position (TD-005), for the presentation only.
func to_world(route_id: int, s: float, lateral: float, height: float) -> Vector3:
	var frame: Transform3D = centerline_transform(route_id, s)
	return frame.origin + frame.basis.x * lateral + frame.basis.y * height


## Where the reach of a proxy along the route starts and ends: its box, widened by its schedule.
static func reach_start(proxy: CollisionProxy) -> float:
	var delta: float = proxy.schedule.delta_s if proxy.schedule != null else 0.0
	return proxy.s_min + minf(delta, 0.0)


static func reach_end(proxy: CollisionProxy) -> float:
	var delta: float = proxy.schedule.delta_s if proxy.schedule != null else 0.0
	return proxy.s_max + maxf(delta, 0.0)


## Reasons why a race cannot run on this course. Empty when it can. A value that is not a
## finite number is reported alone.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"lane_width_m": lane_width_m,
		"route_length_m": route_length_m,
		"finish_s": finish_s,
		"countdown_seconds": countdown_seconds,
		"time_limit_seconds": time_limit_seconds,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	for value: float in checkpoints:
		if not is_finite(value):
			found.append("every checkpoint must be a finite number")
	for value: float in row_s:
		if not is_finite(value):
			found.append("every row position must be a finite number")
	if not found.is_empty():
		return found
	if lane_count < 1:
		found.append("lane_count must be at least 1")
		return found
	if lane_width_m <= 0.0:
		found.append("lane_width_m must be positive")
	if countdown_seconds <= 0.0:
		found.append("countdown_seconds must be positive")
	if time_limit_seconds <= 0.0:
		found.append("time_limit_seconds must be positive")
	if finish_s < MIN_GATE_SPACING_M:
		found.append("finish_s must be at least %s m" % MIN_GATE_SPACING_M)
	if route_length_m < finish_s:
		found.append("route_length_m must not be below finish_s")
	var previous_gate: float = 0.0
	for stage: int in stage_count():
		if gate_s(stage) - previous_gate < MIN_GATE_SPACING_M:
			found.append("gate %d must lie at least %s m beyond the gate before it"
					% [stage, MIN_GATE_SPACING_M])
		previous_gate = gate_s(stage)
	if start_lanes.is_empty():
		found.append("start_lanes must name a lane for at least one slot")
	for lane: int in start_lanes:
		if lane < 0 or lane >= lane_count:
			found.append("the start lane %d does not exist" % lane)
	found.append_array(_row_problems())
	if not found.is_empty():
		return found
	var graph: RouteGraph = null
	if has_route_graph():
		graph = RouteGraph.new(self)
		found.append_array(graph.problems())
		# A graph with a problem may hold a missing route or connector: nothing more is read.
		if not found.is_empty():
			return found
		for route_id: int in range(1, route_count()):
			found.append_array(_rows_of_route_problems(route_id, routes[route_id - 1].row_s,
					routes[route_id - 1].row_cells))
		if not found.is_empty():
			return found
	var proxies: Array[CollisionProxy] = build_proxies()
	for proxy: CollisionProxy in proxies:
		for problem: String in proxy.problems():
			found.append("proxy %d: %s" % [proxy.id, problem])
		if proxy.route_id == 0:
			if reach_start(proxy) <= 0.0 or reach_end(proxy) >= finish_s:
				found.append("proxy %d must lie between the start and the finish gate" % proxy.id)
		elif (reach_start(proxy) <= 0.0 or reach_end(proxy) >= graph.length(proxy.route_id)
				or graph.mapped_progress(proxy.route_id, reach_end(proxy)) >= finish_s):
			found.append("proxy %d must lie on route %d, before the finish gate"
					% [proxy.id, proxy.route_id])
		if graph != null:
			found.append_array(graph.clearance_problems(proxy.route_id, reach_start(proxy),
					reach_end(proxy), "proxy %d" % proxy.id))
	found.append_array(_anchor_problems(proxies, graph))
	found.append_array(_opportunity_problems(proxies))
	if graph != null and opportunity_set != null:
		found.append_array(_skill_route_problems(graph))
	found.append_array(_rail_problems(proxies, graph))
	return found


func _row_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if shape_keys.size() != shapes.size():
		found.append("shape_keys and shapes must have the same number of entries")
		return found
	for index: int in shape_keys.size():
		var key: String = shape_keys[index]
		if key.length() != 1 or key == FREE_CELL or shape_keys.find(key) != index:
			found.append("the shape key '%s' must be one character, not '%s', and stand once"
					% [key, FREE_CELL])
		if shapes[index] == null:
			found.append("the shape of the key '%s' is missing" % key)
	found.append_array(_rows_of_route_problems(0, row_s, row_cells))
	return found


## The rows of a route: one position per row, in order, one known cell per lane of the route. The
## reasons of a branch name its route.
func _rows_of_route_problems(route_id: int, positions: PackedFloat64Array,
		cells_of_rows: PackedStringArray) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var prefix: String = "" if route_id == 0 else "route %d: " % route_id
	var lanes: int = lane_count_on(route_id)
	if positions.size() != cells_of_rows.size():
		found.append("%srow_s and row_cells must have the same number of entries" % prefix)
		return found
	if positions.size() >= ROUTE_ID_STEP / ROW_ID_STEP - 1:
		found.append("%sa route must have fewer than %d rows"
				% [prefix, ROUTE_ID_STEP / ROW_ID_STEP - 1])
	for row: int in positions.size():
		if not is_finite(positions[row]):
			found.append("%severy row position must be a finite number" % prefix)
			continue
		if row > 0 and positions[row] <= positions[row - 1]:
			found.append("%srow %d must lie beyond the row before it" % [prefix, row])
		var cells: String = cells_of_rows[row]
		if cells.length() != lanes:
			found.append("%srow %d must have one cell for each of the %d lanes"
					% [prefix, row, lanes])
			continue
		for lane: int in lanes:
			if cells[lane] != FREE_CELL and not shape_keys.has(cells[lane]):
				found.append("%srow %d names the unknown shape '%s'" % [prefix, row, cells[lane]])
	return found


## The anchors must exist, lie on a route of the course and be clear of every proxy of it; every
## gap needs an anchor at or behind it on its route, and no other proxy may lie between the two
## (KI-042: a racer that is hit there would meet the gap again). With branches (`graph`), every
## branch has an anchor, no anchor lies at or beyond the finish gate by its mapped progress (an
## anchor beyond a gate: no stage could use it) and none lies near the end of a connector.
func _anchor_problems(proxies: Array[CollisionProxy], graph: RouteGraph) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var anchored: Dictionary[int, bool] = {}
	for index: int in anchors.size():
		var anchor: RecoveryAnchor = anchors[index]
		if anchor == null:
			found.append("anchor %d is missing" % index)
			continue
		var route_id: int = anchor.route_id
		var lanes: int = lane_count_on(route_id)
		if lanes == 0:
			found.append("anchor %d names route %d, which the course does not have"
					% [index, route_id])
			continue
		anchored[route_id] = true
		for problem: String in anchor.problems(lanes):
			found.append("anchor %d: %s" % [index, problem])
		if route_id == 0:
			if anchor.s < 0.0 or anchor.s >= finish_s:
				found.append("anchor %d must lie between the start and the finish gate" % index)
		elif anchor.s < 0.0 or anchor.s >= graph.length(route_id):
			found.append("anchor %d must lie on route %d" % [index, route_id])
		elif graph.mapped_progress(route_id, anchor.s) >= finish_s:
			found.append(("anchor %d lies at or beyond the finish gate of route %d: an anchor"
					+ " beyond a gate, which no stage can use") % [index, route_id])
		if graph != null:
			found.append_array(graph.clearance_problems(route_id, anchor.s, anchor.s,
					"anchor %d" % index))
		if anchor.lane < 0 or anchor.lane >= lanes:
			continue
		var center: float = lane_center_on(route_id, anchor.lane)
		for proxy: CollisionProxy in proxies:
			if (proxy.route_id == route_id
					and reach_end(proxy) > anchor.s - ANCHOR_CLEARANCE_M
					and reach_start(proxy) < anchor.s + ANCHOR_CLEARANCE_M
					and _lateral_reach_end(proxy) > center - 0.5 * lane_width_m
					and _lateral_reach_start(proxy) < center + 0.5 * lane_width_m):
				found.append("anchor %d is not clear of proxy %d" % [index, proxy.id])
	for route_id: int in range(1, route_count()):
		if not anchored.has(route_id):
			found.append("route %d has no recovery anchor" % route_id)
	for gap: CollisionProxy in proxies:
		if not gap.is_gap():
			continue
		var serving: RecoveryAnchor = null
		for anchor: RecoveryAnchor in anchors:
			if (anchor != null and anchor.route_id == gap.route_id
					and anchor.s <= reach_start(gap)
					and (serving == null or anchor.s > serving.s)):
				serving = anchor
		if serving == null:
			found.append("the gap %d has no recovery anchor at or behind it" % gap.id)
			continue
		for proxy: CollisionProxy in proxies:
			if (proxy.id != gap.id and proxy.route_id == gap.route_id
					and reach_end(proxy) > serving.s - ANCHOR_CLEARANCE_M
					and reach_start(proxy) < reach_end(gap)):
				found.append("proxy %d lies between the gap %d and its recovery anchor"
						% [proxy.id, gap.id])
	return found


## The opportunity set must be authored for this course and name its proxies and lanes; every
## opportunity lies on the course, before the finish gate.
func _opportunity_problems(proxies: Array[CollisionProxy]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if opportunity_set == null:
		return found
	if opportunity_set.course_id != course_id:
		found.append("the opportunity set is for the course '%s', not '%s'"
				% [opportunity_set.course_id, course_id])
	var ids: PackedInt64Array = PackedInt64Array()
	var routes: Dictionary[int, int] = {}
	for proxy: CollisionProxy in proxies:
		ids.append(proxy.id)
		routes[proxy.id] = proxy.route_id
	for problem: String in opportunity_set.problems(ids, lane_count):
		found.append("opportunity set: %s" % problem)
	for opportunity: SkillOpportunity in opportunity_set.opportunities:
		if opportunity == null:
			continue
		if (is_finite(opportunity.approach_s) and is_finite(opportunity.clearance_s)
				and (opportunity.approach_s < 0.0 or opportunity.clearance_s >= finish_s)):
			found.append("opportunity %d must lie between the start and the finish gate"
					% opportunity.id)
		for proxy_id: int in opportunity.proxy_ids:
			if routes.has(proxy_id) and routes[proxy_id] != opportunity.route_id:
				found.append("opportunity %d and its proxy %d lie on different routes"
						% [opportunity.id, proxy_id])
	found.append_array(_launch_problems(proxies))
	return found


## The marked launches lie on the course (TD-050): the ramp beyond the start and the eligible
## landing surface before the finish gate, no proxy reaches onto the ramp in its lanes or into the
## landing surface, and no recovery anchor lies on the ramp. A launch with problems of its own is
## reported by the opportunity set alone.
func _launch_problems(proxies: Array[CollisionProxy]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for launch: LaunchOpportunity in opportunity_set.launches:
		if launch == null or not launch.problems(lane_count).is_empty():
			continue
		var ramp: LaunchRamp = launch.ramp
		if ramp.start_s <= 0.0 or launch.landing_end_s >= finish_s:
			found.append("launch %d must lie between the start and the finish gate" % ramp.id)
		for proxy: CollisionProxy in proxies:
			if proxy.route_id != ramp.route_id:
				continue
			if _reaches(proxy, ramp.start_s, ramp.lip_s, ramp.lanes):
				found.append("proxy %d reaches onto the ramp of launch %d" % [proxy.id, ramp.id])
			if _reaches(proxy, launch.landing_start_s, launch.landing_end_s, launch.landing_lanes):
				found.append("proxy %d reaches into the landing surface of launch %d"
						% [proxy.id, ramp.id])
		for index: int in anchors.size():
			var anchor: RecoveryAnchor = anchors[index]
			if (anchor != null and anchor.route_id == ramp.route_id and ramp.lanes.has(anchor.lane)
					and anchor.s >= ramp.start_s and anchor.s <= ramp.lip_s):
				found.append("anchor %d lies on the ramp of launch %d" % [index, ramp.id])
	return found


## On a course with branches the skill opportunities and the marked launches stay on route 0 and
## away from the ends of its connectors (TD-057): the validator judges them on route 0 alone.
func _skill_route_problems(graph: RouteGraph) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for opportunity: SkillOpportunity in opportunity_set.opportunities:
		if opportunity == null:
			continue
		if opportunity.route_id != 0:
			found.append("opportunity %d must lie on route 0" % opportunity.id)
			continue
		found.append_array(graph.clearance_problems(0, opportunity.approach_s,
				opportunity.clearance_s, "opportunity %d" % opportunity.id))
	for launch: LaunchOpportunity in opportunity_set.launches:
		if launch == null or launch.ramp == null:
			continue
		if launch.ramp.route_id != 0:
			found.append("launch %d must lie on route 0" % launch.ramp.id)
			continue
		found.append_array(graph.clearance_problems(0, launch.ramp.start_s,
				launch.landing_end_s, "launch %d" % launch.ramp.id))
	return found


## The rails, the rail transfers and the technical connectors (TD-058; docs/FLOW_SYSTEM.md section
## 20). A rail lies on a route of the course, before the finish gate and away from the ends of
## its connectors, and has no problem of its own (`GrindRail.problems`); two rails of one lane do
## not overlap; no solid proxy reaches into the required clearance of a rail (a rail never forces a
## hit), and no rail crosses the ramp of a launch. A transfer joins two rails in adjacent lanes of
## one route, with its window on both. The ids of the rails, the transfers and the transitions of
## the technical connectors are one name space with the ids of the opportunity set, and none of
## their reward groups is the group of a launch (a group has one kind).
func _rail_problems(proxies: Array[CollisionProxy], graph: RouteGraph) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var seen: Dictionary[int, bool] = {}
	var launch_groups: Dictionary[int, bool] = {}
	var ramps: Array[LaunchRamp] = []
	if opportunity_set != null:
		for opportunity: SkillOpportunity in opportunity_set.opportunities:
			if opportunity != null:
				seen[opportunity.id] = true
		for launch: LaunchOpportunity in opportunity_set.launches:
			if launch == null or launch.ramp == null:
				continue
			seen[launch.trick_id()] = true
			seen[launch.landing_id] = true
			launch_groups[launch.group_id] = true
			ramps.append(launch.ramp)
	var checked: Dictionary[int, GrindRail] = {}
	for index: int in rails.size():
		var rail: GrindRail = rails[index]
		if rail == null:
			found.append("rail entry %d is empty" % index)
			continue
		var lanes: int = lane_count_on(rail.route_id)
		if lanes == 0:
			found.append("rail %d names route %d, which the course does not have"
					% [rail.id, rail.route_id])
			continue
		var length: float = route_length_m if rail.route_id == 0 else graph.length(rail.route_id)
		var own: PackedStringArray = rail.problems(lanes, length)
		for problem: String in own:
			found.append("rail %d: %s" % [rail.id, problem])
		found.append_array(_reward_id_problems(rail.id, rail.group_id, seen, launch_groups,
				"rail %d" % rail.id))
		if not own.is_empty():
			continue
		var end_progress: float = (rail.end_s if graph == null
				else graph.mapped_progress(rail.route_id, rail.end_s))
		if end_progress >= finish_s:
			found.append("rail %d must end before the finish gate" % rail.id)
		if graph != null:
			found.append_array(graph.clearance_problems(rail.route_id, rail.start_s, rail.end_s,
					"rail %d" % rail.id))
		for other_id: int in checked:
			var other: GrindRail = checked[other_id]
			if (other.route_id == rail.route_id and other.lane == rail.lane
					and rail.start_s < other.end_s and other.start_s < rail.end_s):
				found.append("the rails %d and %d overlap in lane %d of route %d"
						% [other.id, rail.id, rail.lane, rail.route_id])
		found.append_array(_rail_clearance_problems(rail, proxies))
		for ramp: LaunchRamp in ramps:
			if (ramp.route_id == rail.route_id and ramp.lanes.has(rail.lane)
					and rail.start_s < ramp.lip_s and ramp.start_s < rail.end_s):
				found.append("rail %d crosses the ramp of launch %d" % [rail.id, ramp.id])
		checked[rail.id] = rail
	for index: int in rail_transfers.size():
		var transfer: RailTransfer = rail_transfers[index]
		if transfer == null:
			found.append("rail transfer entry %d is empty" % index)
			continue
		var from: GrindRail = checked.get(transfer.from_rail_id)
		var to: GrindRail = checked.get(transfer.to_rail_id)
		for problem: String in transfer.problems(from, to):
			found.append("rail transfer %d: %s" % [transfer.id, problem])
		found.append_array(_reward_id_problems(transfer.id, transfer.group_id, seen,
				launch_groups, "rail transfer %d" % transfer.id))
	for index: int in connectors.size():
		var connector: RouteConnector = connectors[index]
		if connector == null or not connector.technical:
			continue
		for problem: String in connector.transition_problems():
			found.append("connector %d: %s" % [index, problem])
		found.append_array(_reward_id_problems(connector.transition_id,
				connector.transition_group_id, seen, launch_groups, "connector %d" % index))
	return found


## An opportunity id of a rail, a transfer or a technical connector must be new in the name space
## of the opportunity ids (`seen`, which it joins), and its reward group no group of a launch.
func _reward_id_problems(id: int, group_id: int, seen: Dictionary[int, bool],
		launch_groups: Dictionary[int, bool], what: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if seen.has(id):
		found.append("the opportunity id %d stands twice" % id)
	seen[id] = true
	if launch_groups.has(group_id):
		found.append("%s: its reward group %d is that of a launch" % [what, group_id])
	return found


## The required clearance of a rail (01 "required clearance"; plan I5: "a rail never forces a
## hit"): no solid proxy of its route whose reach comes nearer than `RAIL_CLEARANCE_M` to the rail
## along the route, in the lane of the rail, has a height range that meets the space from the rail
## up to `required_clearance_m` above it. A gap is no solid proxy: a rail may cross one.
func _rail_clearance_problems(rail: GrindRail,
		proxies: Array[CollisionProxy]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var center: float = lane_center_on(rail.route_id, rail.lane)
	for proxy: CollisionProxy in proxies:
		if proxy.route_id != rail.route_id or proxy.is_gap():
			continue
		var from_s: float = maxf(rail.start_s, reach_start(proxy) - RAIL_CLEARANCE_M)
		var to_s: float = minf(rail.end_s, reach_end(proxy) + RAIL_CLEARANCE_M)
		if (from_s > to_s or _lateral_reach_end(proxy) <= center - 0.5 * lane_width_m
				or _lateral_reach_start(proxy) >= center + 0.5 * lane_width_m):
			continue
		var heights: Vector2 = rail.height_range(from_s, to_s)
		var rise: float = proxy.schedule.delta_height if proxy.schedule != null else 0.0
		if (proxy.height_max + maxf(rise, 0.0) > heights.x
				and proxy.height_min + minf(rise, 0.0) < heights.y + rail.required_clearance_m):
			found.append("proxy %d reaches into the required clearance of rail %d"
					% [proxy.id, rail.id])
	return found


## True if the reach of the proxy meets the stretch from `from_s` to `to_s` in one of the lanes.
func _reaches(proxy: CollisionProxy, from_s: float, to_s: float,
		lanes: PackedInt32Array) -> bool:
	if reach_end(proxy) <= from_s or reach_start(proxy) >= to_s:
		return false
	for lane: int in lanes:
		var center: float = lane_center(lane)
		if (_lateral_reach_end(proxy) > center - 0.5 * lane_width_m
				and _lateral_reach_start(proxy) < center + 0.5 * lane_width_m):
			return true
	return false


func _lateral_reach_start(proxy: CollisionProxy) -> float:
	var delta: float = proxy.schedule.delta_lateral if proxy.schedule != null else 0.0
	return proxy.lateral_min + minf(delta, 0.0)


func _lateral_reach_end(proxy: CollisionProxy) -> float:
	var delta: float = proxy.schedule.delta_lateral if proxy.schedule != null else 0.0
	return proxy.lateral_max + maxf(delta, 0.0)
