class_name SegmentCourseLayout
extends Resource
## What a course needs beside its segments (docs/TRACK_SEGMENT_GUIDE.md section 6;
## docs/TECHNICAL_PLAN.md TD-060): the ordered list of segment ids, the id of the course, the lane
## width, the times of the race and the proxy shapes that the hazard rows of the templates name.
## Data: resources/maps/phase03_course.tres is the fixed course of Phase 03. Phase 04 replaces the
## fixed list by the list of a seeded manifest (03 "Manifest includes ordered segment IDs"); the
## rest of the layout stays what it is.

@export var course_id: StringName = &""
## The ids of the templates of a `SegmentRegistry`, in the order of the course. The first holds
## the start lanes, the last the finish gate.
@export var segment_ids: Array[StringName] = []
@export var lane_width_m: float = 2.2
@export var countdown_seconds: float = 3.0
## The hard limit of the race time (04 "State machine").
@export var time_limit_seconds: float = 110.0
## The keys of the cells of the hazard rows, one character each, and the shape of each key
## (`RaceCourse.shape_keys`, `RaceCourse.shapes`).
@export var shape_keys: PackedStringArray = PackedStringArray()
@export var shapes: Array[CollisionProxy] = []
## The room that a route needs above its surface where another route crosses over it, in metres
## (`RouteClearance`): the apex of a jump, the standing height of a racer and a slab (plan value,
## TD-060; tests/track_generation compares it with the movement tunables).
@export var headroom_m: float = 3.6


## Reasons why no course can be assembled with this layout. Empty when one can. The shapes and
## the times are checked by `RaceCourse.problems` of the assembled course.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if course_id == &"":
		found.append("the layout needs a course id")
	if segment_ids.is_empty():
		found.append("the layout names no segment")
	if not is_finite(lane_width_m) or lane_width_m <= 0.0:
		found.append("lane_width_m must be a positive, finite number")
	if shape_keys.size() != shapes.size():
		found.append("shape_keys and shapes must have the same number of entries")
	if not is_finite(headroom_m) or headroom_m <= 0.0:
		found.append("headroom_m must be a positive, finite number")
	return found
