class_name RouteLines
extends RefCounted
## The route display of the collision display (MASTER 15 "route/obstacle collision display"; task
## 03-route-visuals-camera): the routes, connectors, rails and gates of a course as line segments in
## the world, computed from the course data and from nothing that is drawn (`RaceCourse.to_world`),
## so a piece of the greybox that does not match its route shows beside the lines.
##
## Per kind, a list of segment end points (two per segment):
## - `KIND_ROUTE`: the centreline of every route, from 0 to its length in steps of at most
##   `STEP_M` (`samples`), `LIFT_M` above its surface; route by route in the order of their ids.
## - `KIND_EDGE`: the outer edges of the lanes of every route (both sides), at the same places.
## - `KIND_CONNECTOR`: per connector, in the order of `RaceCourse.connectors`, a line across the
##   lanes that it joins on the route it leaves (at `from_s`) and one across the lanes on the route
##   it enters (at `to_s`), each with a post of `POST_M` at its middle: four segments. For a fork
##   and a merge the two lines lie on each other; for a drop the second lies below the first.
## - `KIND_RAIL`: per rail, in the order of `RaceCourse.rails`, its line along the centre of its
##   lane at the height of its profile (`GrindRail.height_at`), in steps of at most `STEP_M` with
##   every knot of the profile.
## - `KIND_GATE`: per gate of every route (route 0: each checkpoint, then the finish; a branch:
##   `CourseRoute.gate_s`), a frame: the line across its lanes on the surface, the two posts at
##   the inner faces of the gate posts of the greybox, and the beam at the clearance of the gates.

const KIND_ROUTE: StringName = &"route"
const KIND_EDGE: StringName = &"edge"
const KIND_CONNECTOR: StringName = &"connector"
const KIND_RAIL: StringName = &"rail"
const KIND_GATE: StringName = &"gate"
const KINDS: Array[StringName] = [KIND_ROUTE, KIND_EDGE, KIND_CONNECTOR, KIND_RAIL, KIND_GATE]
const COLORS: Dictionary[StringName, Color] = {
	KIND_ROUTE: Color(0.95, 0.95, 0.95),
	KIND_EDGE: Color(0.55, 0.6, 0.7),
	KIND_CONNECTOR: Color(1.0, 0.6, 0.05),
	KIND_RAIL: Color(0.3, 0.9, 1.0),
	KIND_GATE: Color(0.3, 1.0, 0.45),
}
## The longest step along a route or a rail, the height of the lines above the surface, and the
## height of the post of a connector line.
const STEP_M: float = 2.0
const LIFT_M: float = 0.05
const POST_M: float = 2.0
const SEGMENTS_PER_CONNECTOR: int = 4
const SEGMENTS_PER_GATE: int = 4
const EPSILON_M: float = 0.000001

var _course: RaceCourse = null
## Per kind its end points as `Vector3` values (a plain array is shared, a packed one copied).
var _lines: Dictionary[StringName, Array] = {}


## Computes the lines of `course`.
func build(course: RaceCourse) -> void:
	_course = course
	_lines.clear()
	for kind: StringName in KINDS:
		_lines[kind] = []
	for route_id: int in course.route_count():
		if course.lane_count_on(route_id) > 0:
			_add_route(route_id)
	for connector: RouteConnector in course.connectors:
		if connector != null and not connector.from_lanes.is_empty():
			_add_connector(connector)
	for rail: GrindRail in course.rails:
		if rail != null:
			_add_rail(rail)
	for route_id: int in course.route_count():
		if course.lane_count_on(route_id) > 0:
			for gate_s: float in gates_of(course, route_id):
				_add_gate(route_id, gate_s)


## The segment end points of one kind; empty for a kind that is not there.
func lines_of(kind: StringName) -> PackedVector3Array:
	return PackedVector3Array(_lines.get(kind, []))


## The places along a route at which its centreline and its edges are sampled: 0, its length, and
## equal steps of at most `STEP_M` between them.
static func samples(course: RaceCourse, route_id: int) -> PackedFloat64Array:
	return steps(0.0, RoutePieces.route_length(course, route_id), PackedFloat64Array())


## `from_s`, `to_s`, every value of `extra` between them and equal steps of at most `STEP_M`
## between each two of those.
static func steps(from_s: float, to_s: float, extra: PackedFloat64Array) -> PackedFloat64Array:
	var knots: PackedFloat64Array = PackedFloat64Array([from_s, to_s])
	for s: float in extra:
		if s > from_s + EPSILON_M and s < to_s - EPSILON_M:
			knots.append(s)
	knots.sort()
	var found: PackedFloat64Array = PackedFloat64Array()
	for index: int in knots.size() - 1:
		var a: float = knots[index]
		var b: float = knots[index + 1]
		if b - a < EPSILON_M:
			continue
		var count: int = maxi(1, ceili((b - a) / STEP_M))
		for step: int in count:
			found.append(a + (b - a) * float(step) / float(count))
	found.append(to_s)
	return found


## The gates of a route in their order: of route 0 its checkpoints and its finish, of a branch
## its `gate_s`.
static func gates_of(course: RaceCourse, route_id: int) -> PackedFloat64Array:
	if route_id == 0:
		var gates: PackedFloat64Array = course.checkpoints.duplicate()
		gates.append(course.finish_s)
		return gates
	return course.routes[route_id - 1].gate_s.duplicate()


## The two ends across the lanes `first` to `last` of a route at `s`, at `height` above its surface.
static func across(course: RaceCourse, route_id: int, s: float, first: int, last: int,
		height: float) -> PackedVector3Array:
	var half: float = 0.5 * course.lane_width_m
	return PackedVector3Array([
		course.to_world(route_id, s, course.lane_center_on(route_id, first) - half, height),
		course.to_world(route_id, s, course.lane_center_on(route_id, last) + half, height),
	])


func _add_route(route_id: int) -> void:
	var half: float = RoutePieces.half_width(_course, route_id)
	var places: PackedFloat64Array = samples(_course, route_id)
	for index: int in places.size() - 1:
		for lateral: float in [0.0, -half, half]:
			var kind: StringName = KIND_ROUTE if lateral == 0.0 else KIND_EDGE
			_segment(kind, _course.to_world(route_id, places[index], lateral, LIFT_M),
					_course.to_world(route_id, places[index + 1], lateral, LIFT_M))


func _add_connector(connector: RouteConnector) -> void:
	var sides: Array[PackedVector3Array] = [
		across(_course, connector.from_route, connector.from_s, connector.from_lanes[0],
				connector.from_lanes[connector.from_lanes.size() - 1], LIFT_M),
		across(_course, connector.to_route, connector.to_s, connector.to_lanes[0],
				connector.to_lanes[connector.to_lanes.size() - 1], LIFT_M),
	]
	for ends: PackedVector3Array in sides:
		_segment(KIND_CONNECTOR, ends[0], ends[1])
		var middle: Vector3 = 0.5 * (ends[0] + ends[1])
		_segment(KIND_CONNECTOR, middle, middle + Vector3.UP * POST_M)


func _add_rail(rail: GrindRail) -> void:
	var lateral: float = _course.lane_center_on(rail.route_id, rail.lane)
	var places: PackedFloat64Array = steps(rail.start_s, rail.end_s, rail.height_s)
	for index: int in places.size() - 1:
		_segment(KIND_RAIL, _course.to_world(rail.route_id, places[index], lateral,
				rail.height_at(places[index])), _course.to_world(rail.route_id, places[index + 1],
				lateral, rail.height_at(places[index + 1])))


func _add_gate(route_id: int, gate_s: float) -> void:
	var half: float = RoutePieces.half_width(_course, route_id)
	var inner: float = half + CourseVisuals.EDGE_WIDTH_M + CourseVisuals.GATE_SIDE_GAP_M
	var top: float = CourseVisuals.GATE_CLEARANCE_M
	var left_foot: Vector3 = _course.to_world(route_id, gate_s, -inner, 0.0)
	var right_foot: Vector3 = _course.to_world(route_id, gate_s, inner, 0.0)
	var left_top: Vector3 = _course.to_world(route_id, gate_s, -inner, top)
	var right_top: Vector3 = _course.to_world(route_id, gate_s, inner, top)
	_segment(KIND_GATE, _course.to_world(route_id, gate_s, -half, LIFT_M),
			_course.to_world(route_id, gate_s, half, LIFT_M))
	_segment(KIND_GATE, left_foot, left_top)
	_segment(KIND_GATE, right_foot, right_top)
	_segment(KIND_GATE, left_top, right_top)


func _segment(kind: StringName, from: Vector3, to: Vector3) -> void:
	_lines[kind].append(from)
	_lines[kind].append(to)
