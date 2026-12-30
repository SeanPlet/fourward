class_name RouteNetwork
extends RefCounted
## The routes of a course as the movement needs them (docs/TECHNICAL_PLAN.md TD-057): the lane count
## of every route and the connectors between them (`RouteConnector`), converted once at set-up. The
## integrator asks it in every tick which connector a racer crosses; nothing writes to it
## afterwards. Route ids are the places in the list of lane counts: 0 is the main route.

## The index that names no connector.
const NONE: int = -1

var _lane_counts: PackedInt32Array = PackedInt32Array()
var _kinds: PackedInt32Array = PackedInt32Array()
var _to_routes: PackedInt32Array = PackedInt32Array()
var _from_s: PackedFloat64Array = PackedFloat64Array()
var _to_s: PackedFloat64Array = PackedFloat64Array()
## The first and the last lane of its route that a connector takes.
var _first_lanes: PackedInt32Array = PackedInt32Array()
var _last_lanes: PackedInt32Array = PackedInt32Array()
## What the connector adds to a lane number, and to the lateral position, of a racer it moves.
var _lane_offsets: PackedInt32Array = PackedInt32Array()
var _shifts: PackedFloat64Array = PackedFloat64Array()
var _drop_heights: PackedFloat64Array = PackedFloat64Array()
## Per route: the indices of the connectors that leave it.
var _leaving: Array[PackedInt32Array] = []
## Per route: where its surface ends, the point of the merge or drop that leaves it; INF for a
## route that no merge or drop leaves.
var _ends: PackedFloat64Array = PackedFloat64Array()


## `drop_heights[i]` is how far the end of the route of connector i lies above the place where it
## joins its target: positive for a drop, 0 for a fork and a merge. The connectors are the ones
## that the checks of the course accepted; one without lanes takes no racer.
func _init(lane_counts: PackedInt32Array, lane_width: float, connectors: Array[RouteConnector],
		drop_heights: PackedFloat64Array) -> void:
	_lane_counts = lane_counts.duplicate()
	for _route: int in lane_counts.size():
		_leaving.append(PackedInt32Array())
		_ends.append(INF)
	for index: int in connectors.size():
		var connector: RouteConnector = connectors[index]
		var lanes: int = connector.from_lanes.size()
		var first: int = connector.from_lanes[0] if lanes > 0 else 0
		var target: int = connector.to_lanes[0] if connector.to_lanes.size() > 0 else first
		_kinds.append(connector.kind)
		_to_routes.append(connector.to_route)
		_from_s.append(connector.from_s)
		_to_s.append(connector.to_s)
		_first_lanes.append(first)
		_last_lanes.append(first + lanes - 1)
		_lane_offsets.append(target - first)
		_shifts.append(lane_center(target, lane_count(connector.to_route), lane_width)
				- lane_center(first, lane_count(connector.from_route), lane_width))
		_drop_heights.append(drop_heights[index] if index < drop_heights.size() else 0.0)
		if connector.from_route >= 0 and connector.from_route < _leaving.size():
			_leaving[connector.from_route].append(index)
			if connector.kind != RouteConnector.Kind.FORK:
				_ends[connector.from_route] = minf(_ends[connector.from_route], connector.from_s)


## Metres from the centreline of a route of `lanes` lanes to the centre of `lane`; positive is to
## the right. The arithmetic of `MovementParams.lane_center`.
static func lane_center(lane: int, lanes: int, lane_width: float) -> float:
	return (float(lane) - 0.5 * float(lanes - 1)) * lane_width


func route_count() -> int:
	return _lane_counts.size()


## The lanes of a route; 0 for a route that the network does not have.
func lane_count(route_id: int) -> int:
	return _lane_counts[route_id] if route_id >= 0 and route_id < _lane_counts.size() else 0


func connector_count() -> int:
	return _kinds.size()


## Where the surface of a route ends: beyond it the route has no ground (a racer that comes there
## below the surface, and so did not take the merge or drop, falls). INF for a route without an
## end and for a route that the network does not have.
func end_s(route_id: int) -> float:
	return _ends[route_id] if route_id >= 0 and route_id < _ends.size() else INF


## The connector of route `route_id` that a racer crosses when it moves from `s0` to `s1` in `lane`:
## its point lies after `s0` and at or before `s1`, and it takes that lane. `NONE` if there is none.
func crossed(route_id: int, s0: float, s1: float, lane: int) -> int:
	if route_id < 0 or route_id >= _leaving.size():
		return NONE
	for index: int in _leaving[route_id]:
		var point: float = _from_s[index]
		if (s0 < point and s1 >= point and lane >= _first_lanes[index]
				and lane <= _last_lanes[index]):
			return index
	return NONE


func kind_at(index: int) -> RouteConnector.Kind:
	return _kinds[index] as RouteConnector.Kind


func to_route_at(index: int) -> int:
	return _to_routes[index]


func from_s_at(index: int) -> float:
	return _from_s[index]


func to_s_at(index: int) -> float:
	return _to_s[index]


func lane_offset_at(index: int) -> int:
	return _lane_offsets[index]


func lateral_shift_at(index: int) -> float:
	return _shifts[index]


func drop_height_at(index: int) -> float:
	return _drop_heights[index]
