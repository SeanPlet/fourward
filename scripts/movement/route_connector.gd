class_name RouteConnector
extends Resource
## A connector of the route graph (docs/plans/PHASE_03.md section 4.5; docs/TECHNICAL_PLAN.md
## TD-057): it moves a racer from one route of a course to another inside a tick. A `FORK` takes
## the racers in a lane range of `from_route` at `from_s` on to the start of `to_route`; a
## `MERGE` takes every racer that reaches the end of `from_route` on to `to_route` at `to_s`; a
## `DROP` does the same from a route that ends above `to_route`, and the racer is then in the air.
## Course data under resources/maps/; the race checks it (`RaceCourse.problems`) and the movement
## reads it through `RouteNetwork`.
##
## The lane map takes `from_lanes[i]` to `to_lanes[i]`: consecutive lanes to consecutive lanes,
## so that every lane moves by the same lateral shift and a racer keeps its place in the world.

## Appended to, never renumbered: a course file holds the value.
enum Kind { FORK, MERGE, DROP }

@export var kind: Kind = Kind.FORK
@export var from_route: int = 0
## Metres along `from_route` at which the connector takes a racer: the fork point, or the end of
## the route of a merge or a drop.
@export var from_s: float = 0.0
@export var to_route: int = 1
## Metres along `to_route` at which the racer goes on: 0 for a fork, the joining point otherwise.
@export var to_s: float = 0.0
@export var from_lanes: PackedInt32Array = PackedInt32Array()
@export var to_lanes: PackedInt32Array = PackedInt32Array()
## A technical connector (01 "Perfect actions": "authored technical connector with
## timing/clearance condition"; docs/FLOW_SYSTEM.md section 20; TD-058): a racer that crosses its
## point in the air, from a jump or a grind hop that began inside the window before the crossing,
## and then lands unharmed has made a perfect route transition. The connector moves every racer,
## with or without that.
@export var technical: bool = false
## The opportunity id of the perfect route transition of a technical connector (one name space
## with the other opportunity ids of the course, `GrindRail.id`), and its reward group.
@export var transition_id: int = 0
@export var transition_group_id: int = 0

@export_group("Plan values (TD-058), not pack values")
## The window of a technical connector: the race time up to and including the tick of the
## crossing in which the take-off must lie.
@export var transition_window_seconds: float = 0.3


## A new connector with the given values.
static func create(new_kind: Kind, new_from_route: int, new_from_s: float, new_to_route: int,
		new_to_s: float, new_from_lanes: PackedInt32Array,
		new_to_lanes: PackedInt32Array) -> RouteConnector:
	var connector: RouteConnector = RouteConnector.new()
	connector.kind = new_kind
	connector.from_route = new_from_route
	connector.from_s = new_from_s
	connector.to_route = new_to_route
	connector.to_s = new_to_s
	connector.from_lanes = new_from_lanes.duplicate()
	connector.to_lanes = new_to_lanes.duplicate()
	return connector


## Reasons why the lane map cannot join a route of `from_lane_count` lanes to one of
## `to_lane_count` lanes. Empty when it can. A merge and a drop take every lane of their route.
func lane_map_problems(from_lane_count: int, to_lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if from_lanes.is_empty() or from_lanes.size() != to_lanes.size():
		found.append("the lane map must take at least one lane, one target lane per lane")
		return found
	for index: int in from_lanes.size():
		if from_lanes[index] < 0 or from_lanes[index] >= from_lane_count:
			found.append("the lane map is out of range: lane %d of route %d does not exist"
					% [from_lanes[index], from_route])
		if to_lanes[index] < 0 or to_lanes[index] >= to_lane_count:
			found.append("the lane map is out of range: lane %d of route %d does not exist"
					% [to_lanes[index], to_route])
		if index > 0 and (from_lanes[index] != from_lanes[index - 1] + 1
				or to_lanes[index] != to_lanes[index - 1] + 1):
			found.append("the lane map must take consecutive lanes to consecutive lanes")
	if kind != Kind.FORK and from_lanes.size() != from_lane_count:
		found.append("a merge or a drop must map every lane of route %d" % from_route)
	return found


## Reasons why the route transition of a technical connector cannot be judged. Empty when it can,
## and for a connector that is not technical.
func transition_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not technical:
		return found
	if transition_id <= 0:
		found.append("a technical connector needs a positive transition id")
	if not is_finite(transition_window_seconds) or transition_window_seconds <= 0.0:
		found.append("transition_window_seconds must be a positive, finite number")
	return found
