class_name GrindRail
extends Resource
## One authored rail of a course (01 "Rail grinding and parkour"; docs/plans/PHASE_03.md section
## 4.4; docs/TECHNICAL_PLAN.md TD-058): a line above one lane of one route that a racer grinds
## along. Course data under resources/maps/ (`RaceCourse.rails`); the race checks it
## (`RaceCourse.problems`) and the movement reads it through `RailField`.
##
## The lateral line of a rail is the centre of `lane`, so a racer that leaves the rail is in a lane
## of its route. Its height above the route surface is a profile: linear between its knots and
## level beyond them. A racer snaps on to the rail only inside its entry volume, the stretch
## `entry_s` plus and minus `entry_s_tolerance_m`, within the lateral and the height tolerance, and
## with at least `min_entry_speed_mps` (`RailField.entry`). The target exit is the designated end:
## at `end_s` the racer leaves the rail in the lane of the rail.

## The action code of the rail grind in a `SkillActionId` (1 to 6 are taken by Phase 02).
const ACTION_CODE: int = 7

## The opportunity id of the rail grind of this rail: it names the rail in the state of a racer,
## in the skill log and in race events. One name space with the skill opportunities, the tricks,
## the landings, the rail transfers and the route transitions of the course.
@export var id: int = 0
## The reward group of the rail grind (docs/FLOW_SYSTEM.md section 4).
@export var group_id: int = 0
@export var route_id: int = 0
## The stretch of the rail along its route, in metres; `end_s` is the designated end.
@export var start_s: float = 0.0
@export var end_s: float = 0.0
## The lane above whose centre the rail runs.
@export var lane: int = 0
## The knots of the height profile: positions along the route in order, and metres above the
## route surface. Empty: the rail lies on the surface.
@export var height_s: PackedFloat64Array = PackedFloat64Array()
@export var height_m: PackedFloat64Array = PackedFloat64Array()
## The centre of the entry volume along the route.
@export var entry_s: float = 0.0

@export_group("Plan values (TD-058), not pack values")
## Half the length of the entry volume along the route.
@export var entry_s_tolerance_m: float = 2.0
## The most that the racer may be beside the line of the rail.
@export var entry_lateral_tolerance_m: float = 0.55
## The most that the racer may be above or below the rail.
@export var entry_height_tolerance_m: float = 0.3
## The least forward speed with which a racer snaps on to the rail.
@export var min_entry_speed_mps: float = 9.0
## The most forward speed of a racer on the rail.
@export var speed_cap_mps: float = 18.0
## The space above the rail that no solid proxy reaches into: the height of a standing racer.
@export var required_clearance_m: float = 1.8


## A new rail with the given values and the plan values of the tolerances.
static func create(new_id: int, new_group_id: int, new_route_id: int, new_lane: int,
		new_start_s: float, new_end_s: float, new_entry_s: float,
		level_height_m: float) -> GrindRail:
	var rail: GrindRail = GrindRail.new()
	rail.id = new_id
	rail.group_id = new_group_id
	rail.route_id = new_route_id
	rail.lane = new_lane
	rail.start_s = new_start_s
	rail.end_s = new_end_s
	rail.entry_s = new_entry_s
	rail.height_s = PackedFloat64Array([new_start_s])
	rail.height_m = PackedFloat64Array([level_height_m])
	return rail


## The value of a profile at `s`: linear between its knots, level before the first and beyond the
## last; 0 without a knot.
static func profile_at(knots_s: PackedFloat64Array, knots_m: PackedFloat64Array,
		s: float) -> float:
	var count: int = mini(knots_s.size(), knots_m.size())
	if count == 0:
		return 0.0
	if s <= knots_s[0]:
		return knots_m[0]
	for index: int in range(1, count):
		if s < knots_s[index]:
			var span: float = knots_s[index] - knots_s[index - 1]
			var share: float = (s - knots_s[index - 1]) / span
			return knots_m[index - 1] + (knots_m[index] - knots_m[index - 1]) * share
	return knots_m[count - 1]


## Metres of the rail above the route surface at `s`.
func height_at(s: float) -> float:
	return profile_at(height_s, height_m, s)


## The lowest (x) and the highest (y) height of the rail between `from_s` and `to_s`.
func height_range(from_s: float, to_s: float) -> Vector2:
	var low: float = minf(height_at(from_s), height_at(to_s))
	var high: float = maxf(height_at(from_s), height_at(to_s))
	for index: int in mini(height_s.size(), height_m.size()):
		if height_s[index] > from_s and height_s[index] < to_s:
			low = minf(low, height_m[index])
			high = maxf(high, height_m[index])
	return Vector2(low, high)


## Reasons why a race cannot use this rail on a route of `lane_count` lanes and `route_length`
## metres. Empty when it can. A value that is not a finite number is reported alone.
func problems(lane_count: int, route_length: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"start_s": start_s,
		"end_s": end_s,
		"entry_s": entry_s,
		"entry_s_tolerance_m": entry_s_tolerance_m,
		"entry_lateral_tolerance_m": entry_lateral_tolerance_m,
		"entry_height_tolerance_m": entry_height_tolerance_m,
		"min_entry_speed_mps": min_entry_speed_mps,
		"speed_cap_mps": speed_cap_mps,
		"required_clearance_m": required_clearance_m,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	if height_s.size() != height_m.size():
		found.append("the height profile needs one height per knot")
	for index: int in mini(height_s.size(), height_m.size()):
		if not is_finite(height_s[index]) or not is_finite(height_m[index]):
			found.append("the height profile must hold finite numbers")
			break
	if not found.is_empty():
		return found
	if id <= 0:
		found.append("the id must be positive")
	if lane < 0 or lane >= lane_count:
		found.append("lane %d does not exist on route %d" % [lane, route_id])
	if start_s <= 0.0 or end_s > route_length or start_s >= end_s:
		found.append("the rail must run forward inside route %d" % route_id)
	for index: int in height_s.size():
		if index > 0 and height_s[index] <= height_s[index - 1]:
			found.append("the knots of the height profile must be in order")
			break
	for height: float in height_m:
		if height < 0.0:
			found.append("the rail must not run below the route surface")
			break
	for value_name: String in ["entry_s_tolerance_m", "entry_lateral_tolerance_m",
			"entry_height_tolerance_m", "min_entry_speed_mps", "speed_cap_mps",
			"required_clearance_m"]:
		if numbers[value_name] <= 0.0:
			found.append("%s must be positive" % value_name)
	if min_entry_speed_mps > speed_cap_mps:
		found.append("min_entry_speed_mps must not be above speed_cap_mps")
	if entry_s - entry_s_tolerance_m < start_s or entry_s + entry_s_tolerance_m > end_s:
		found.append("the entry volume must lie on the rail")
	return found
