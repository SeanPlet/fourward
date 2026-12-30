class_name CourseRoute
extends Resource
## A branch of a course (docs/plans/PHASE_03.md section 4.5; docs/TECHNICAL_PLAN.md TD-057): entry
## i of `RaceCourse.routes` is route i + 1; route 0, the main route, is the course itself. A branch
## starts at 0 m, where the one fork into it ends, and ends at `length_m`, where the one merge or
## drop out of it starts (`RaceCourse.connectors`). Data: resources/maps/.
##
## The gates of the branch are the gates of the course that it is active at, the ones whose mapped
## progress lies between its two ends: `gate_stages[j]` is the stage that gate j ends (a checkpoint,
## or `RaceCourse.checkpoints.size()` for the finish gate) and `gate_s[j]` its position on this
## route. The elevation profile is simulation data, read by the drops; the shape of the centreline
## is presentation data that the world mapping of the course alone reads. The hazard rows use the
## shape keys of the course; their proxies have the ids `RaceCourse.proxy_id_on`.

@export var length_m: float = 0.0
## Lanes of the branch, 2 to 5, with the lane width of the course.
@export var lane_count: int = 3
@export var gate_stages: PackedInt32Array = PackedInt32Array()
@export var gate_s: PackedFloat64Array = PackedFloat64Array()
## Knots of the height of the surface, in metres above the start of the main route: at
## `elevation_s[i]` metres along the branch the surface lies `elevation_m[i]` metres high, linear in
## between and level beyond the first and the last knot. Empty: level at 0 m.
@export var elevation_s: PackedFloat64Array = PackedFloat64Array()
@export var elevation_m: PackedFloat64Array = PackedFloat64Array()
@export var row_s: PackedFloat64Array = PackedFloat64Array()
@export var row_cells: PackedStringArray = PackedStringArray()


## A new branch with the given values and no hazard rows.
static func create(new_length_m: float, new_lane_count: int, new_gate_stages: PackedInt32Array,
		new_gate_s: PackedFloat64Array, new_elevation_s: PackedFloat64Array = PackedFloat64Array(),
		new_elevation_m: PackedFloat64Array = PackedFloat64Array()) -> CourseRoute:
	var route: CourseRoute = CourseRoute.new()
	route.length_m = new_length_m
	route.lane_count = new_lane_count
	route.gate_stages = new_gate_stages.duplicate()
	route.gate_s = new_gate_s.duplicate()
	route.elevation_s = new_elevation_s.duplicate()
	route.elevation_m = new_elevation_m.duplicate()
	return route


## The value of a piecewise linear profile of knots at `s` metres (an elevation profile, or the
## mapped progress of a route): linear between two knots, exact at a knot, level beyond the ends,
## 0.0 for a profile without knots. Of knots at the same position, the last one counts beyond it.
static func profile_at(knots_s: PackedFloat64Array, knots_v: PackedFloat64Array,
		s: float) -> float:
	var count: int = mini(knots_s.size(), knots_v.size())
	if count == 0:
		return 0.0
	if s <= knots_s[0]:
		return knots_v[0]
	for index: int in range(1, count):
		if s < knots_s[index]:
			var from: float = knots_s[index - 1]
			var share: float = (s - from) / (knots_s[index] - from)
			return knots_v[index - 1] + (knots_v[index] - knots_v[index - 1]) * share
	return knots_v[count - 1]
