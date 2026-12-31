class_name SegmentTrack
extends Resource
## The piece of one route inside a segment template (03 "Segment data and assembly": "branch IDs",
## "entrance/exit ... lane indices", "checkpoint gates"; docs/TRACK_SEGMENT_GUIDE.md section 3;
## docs/TECHNICAL_PLAN.md TD-060). Data of a `TrackSegmentDefinition` under
## resources/maps/segments/. Everything is local to the piece: positions are metres from its start.
##
## Track 0 of a definition is the piece of the main route. Every other track is the piece of a
## branch: it either comes in from the segment before (`enters`) or starts at a fork of its own
## segment, and it either goes on into the segment after (`leaves`) or ends at a merge or a drop of
## its own segment. `TrackAssembler` joins the pieces of one branch in consecutive segments into one
## `CourseRoute`.

## The branch id of the main route.
const MAIN: StringName = &"main"
## The value of `gate_s` for a gate of the segment at which this track is not active.
const NO_GATE: float = -1.0
## The steepest peak heading of a swing, in radians.
const SWING_LIMIT_RAD: float = 1.5

## The branch that this piece belongs to: `MAIN`, or the id of a branch (`&"elevated"`).
@export var branch: StringName = MAIN
@export var lane_count: int = 5
## The lane of the lane grid of the main route that lane 0 of this track lies in where the track
## starts: with `lane_count` it gives the lane indices of the entrance of the track.
@export var lane_offset: int = 0
## The lanes that the track moves across the lane grid between its start and its end (positive: to
## the right): its exit lies at `lane_offset + lane_shift`. The knots of its centreline must make
## that move (`TrackSegmentDefinition.problems`). 0 for the main route.
@export var lane_shift: int = 0
## Knots of the heading of a branch track seen from above, in degrees to the right of the entrance
## of the segment: linear between the knots, constant beyond them (`CourseRoute.plan_at`). Empty:
## the track runs straight in the direction of the entrance. The main track leaves them empty:
## its knots are those of the definition. Presentation data (ARCHITECTURE R4).
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()
@export var length_m: float = 0.0
## True if the piece starts at the entrance of the segment; false if it starts at a fork inside.
@export var enters: bool = true
## True if the piece ends at the exit of the segment; false if it ends at a merge or drop inside.
@export var leaves: bool = true
## Knots of the height of the surface, in metres above the entrance of the main track of the
## segment: linear between the knots, level beyond them (`CourseRoute.profile_at`). Empty: level
## at 0 m.
@export var elevation_s: PackedFloat64Array = PackedFloat64Array()
@export var elevation_m: PackedFloat64Array = PackedFloat64Array()
## The hazard rows: one cell per lane, a shape key of the course layout or `RaceCourse.FREE_CELL`.
@export var row_s: PackedFloat64Array = PackedFloat64Array()
@export var row_cells: PackedStringArray = PackedStringArray()
## One entry per gate of the segment: its position on this track, or `NO_GATE`.
@export var gate_s: PackedFloat64Array = PackedFloat64Array()


func is_main() -> bool:
	return branch == MAIN


## The height of the surface at `s`, in metres above the entrance of the main track.
func height_at(s: float) -> float:
	return CourseRoute.profile_at(elevation_s, elevation_m, s)


## The lanes of the main lane grid that the track lies in where it starts, in order.
func lane_indices() -> PackedInt32Array:
	var indices: PackedInt32Array = PackedInt32Array()
	for lane: int in maxi(lane_count, 0):
		indices.append(lane_offset + lane)
	return indices


## The peak heading, in radians, of a swing: two arcs of `half_length_m` metres each, the first
## turning out to the peak and the second back, which together move a track `across_m` metres
## sideways (2 l (1 - cos t) / t = across, by bisection). Positive to the right. A swing needs
## `half_length_m` of at least 0.81 times the move.
static func swing_heading_rad(across_m: float, half_length_m: float) -> float:
	if across_m == 0.0 or half_length_m <= 0.0:
		return 0.0
	var low: float = 0.0
	var high: float = SWING_LIMIT_RAD
	for step: int in 80:
		var middle: float = 0.5 * (low + high)
		if 2.0 * half_length_m * (1.0 - cos(middle)) / middle < absf(across_m):
			low = middle
		else:
			high = middle
	return signf(across_m) * 0.5 * (low + high)


## The metres that a swing with the peak heading `heading_rad` travels forward: 2 l sin t / t.
static func swing_forward_m(heading_rad: float, half_length_m: float) -> float:
	if heading_rad == 0.0:
		return 2.0 * half_length_m
	return 2.0 * half_length_m * sin(heading_rad) / heading_rad


## Reasons why no course can be assembled from this piece. Empty when one can. What a course
## checks itself (the cells of the rows, the clearances) is left to `RaceCourse.problems`.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if branch == &"":
		found.append("it needs a branch id")
	if not is_finite(length_m) or length_m < 2.0 * RouteGraph.CONNECTOR_CLEARANCE_M:
		found.append("it must be at least %s m long" % (2.0 * RouteGraph.CONNECTOR_CLEARANCE_M))
		return found
	if lane_count < RouteGraph.MIN_BRANCH_LANES or lane_count > RouteGraph.MAX_BRANCH_LANES:
		found.append("it must have %d to %d lanes"
				% [RouteGraph.MIN_BRANCH_LANES, RouteGraph.MAX_BRANCH_LANES])
	if elevation_s.size() != elevation_m.size():
		found.append("its elevation profile needs one height per knot")
	if row_s.size() != row_cells.size():
		found.append("row_s and row_cells must have the same number of entries")
	for value: float in row_s:
		if not is_finite(value) or value <= 0.0 or value >= length_m:
			found.append("the row at %s m does not lie inside the track" % value)
	for value: float in elevation_s:
		if not is_finite(value) or value < 0.0 or value > length_m:
			found.append("the elevation knot at %s m does not lie on the track" % value)
	if centerline_s.size() != centerline_heading_deg.size():
		found.append("its centreline needs one heading per knot")
	else:
		for index: int in centerline_s.size():
			var knot: float = centerline_s[index]
			if (not is_finite(knot) or not is_finite(centerline_heading_deg[index]) or knot < 0.0
					or knot > length_m or (index > 0 and knot <= centerline_s[index - 1])):
				found.append("the knots of its centreline must lie on the track, each beyond the"
						+ " one before it")
				break
	var previous: float = 0.0
	for value: float in gate_s:
		if value == NO_GATE:
			continue
		if not is_finite(value) or value <= previous or value >= length_m:
			found.append("the gate at %s m must lie inside the track, beyond the gate before it"
					% value)
		else:
			previous = value
	return found
