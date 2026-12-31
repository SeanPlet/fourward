class_name TrackSegmentDefinition
extends Resource
## One segment template of Metro Madness (03 "Segment data and assembly"; docs/plans/PHASE_03.md
## section 4.6; docs/TRACK_SEGMENT_GUIDE.md; docs/TECHNICAL_PLAN.md TD-060). Data under
## resources/maps/segments/; `SegmentRegistry` holds the templates and `TrackAssembler` turns an
## ordered list of their ids into a `RaceCourse`. No node, no clock, no random source.
##
## Everything in a definition is local. Positions are metres along a track of the definition
## (`route_id` of an anchor, a rail, a connector or an opportunity is the index of its track),
## heights are metres above the entrance of the main track, and ids are local ids from 1 to
## `LOCAL_ID_LIMIT - 1` in one name space per definition: the assembler turns them into the ids of
## the course (`TrackAssembler.course_id_of`). The proxies of an opportunity are named by
## `RaceCourse.proxy_id` with the rows of track 0 of the definition.
##
## The transforms, the centreline and the bounds are presentation data (ARCHITECTURE R4): no step
## reads them. The local frame is that of `RaceCourse.centerline_transform`: x to the right, y up,
## travel along the negative z axis. The centreline is the heading of the main track, in degrees
## to the right of the entrance, linear between its knots.

## Local ids are 1 to 999: `TrackAssembler.ID_STEP` ids per segment position.
const LOCAL_ID_LIMIT: int = 1000
const MIN_DIFFICULTY: int = 1
const MAX_DIFFICULTY: int = 5
## The space above the highest surface that the bounds must hold: the tallest proxy shape.
const BOUNDS_HEADROOM_M: float = 3.0
## The bounds are derived from the centreline at steps of this length.
const BOUNDS_STEP_M: float = 2.0
## Positions of the presentation data that differ by less than this are equal, in metres.
const SHAPE_TOLERANCE_M: float = 0.001
## A stretch whose heading changes by less than this, in radians, is integrated as a straight.
const STRAIGHT_TOLERANCE_RAD: float = 0.000000001

## The id of the template in 03 (`&"S01"`), unique in a registry.
@export var id: StringName = &""
## The name of the template in 03 ("Start platform").
@export var title: String = ""
@export var district: StringName = &""
## The scene of the segment (03 "scene"), as a path that the presentation alone loads. Empty in
## Phase 03: the greybox is drawn from the data.
@export var scene_path: String = ""
## The frame of the entrance in the local space of the segment, and of the exit of the main track.
@export var entrance_transform: Transform3D = Transform3D.IDENTITY
@export var exit_transform: Transform3D = Transform3D.IDENTITY
## Knots of the heading of the main track: positions along it in order, and degrees to the right.
@export var centerline_s: PackedFloat64Array = PackedFloat64Array()
@export var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()
## The length of the main track, in metres.
@export var length_m: float = 0.0
## The logical stages that the segment spans, counted from its entrance: (0, gates inside it).
@export var stage_range: Vector2i = Vector2i.ZERO
## True if the last gate of the segment is the finish gate: the segment ends a course.
@export var finish_gate: bool = false
## The start lane of each slot; a segment that holds them starts a course.
@export var start_lanes: PackedInt32Array = PackedInt32Array()
## The pieces of the routes; track 0 is the main route.
@export var tracks: Array[SegmentTrack] = []
## Forks, merges and drops between the tracks: `from_route` and `to_route` are track indices.
@export var connectors: Array[RouteConnector] = []
## One preview per fork.
@export var previews: Array[BranchPreview] = []
## A box in the local space that holds every track with its headroom.
@export var collision_bounds: AABB = AABB()
## The ids of the templates that may follow this one.
@export var allowed_next: Array[StringName] = []
@export var difficulty: int = 1
## The time on the main track at the base speed, in seconds.
@export var traversal_seconds: float = 0.0
@export var anchors: Array[RecoveryAnchor] = []
## The perfect dodges and slides, on track 0 (KI-073).
@export var opportunities: Array[SkillOpportunity] = []
## The marked launches and drops with their landing surfaces, on track 0 (KI-073).
@export var launches: Array[LaunchOpportunity] = []
@export var rails: Array[GrindRail] = []
@export var rail_transfers: Array[RailTransfer] = []
@export var max_supported_speed_mps: float = 18.0
## Validation metadata: the version of the rules that the template was checked with, and the
## speeds and tick rates of that check.
@export var validation_version: int = 0
@export var validated_speeds_mps: PackedFloat64Array = PackedFloat64Array()
@export var validated_tick_rates: PackedInt32Array = PackedInt32Array()


## The track of the main route, or null for a definition without tracks.
func main_track() -> SegmentTrack:
	return tracks[0] if not tracks.is_empty() else null


## The number of gates inside the segment.
func gate_count() -> int:
	return stage_range.y - stage_range.x


## True if the segment starts a course.
func is_start() -> bool:
	return not start_lanes.is_empty()


## The index of the track of a branch, or -1.
func track_of(branch: StringName) -> int:
	for index: int in tracks.size():
		if tracks[index] != null and tracks[index].branch == branch:
			return index
	return -1


## The routes at the entrance of the segment, in the order of the tracks.
func entrance_ports() -> Array[SegmentPort]:
	var ports: Array[SegmentPort] = []
	var main: SegmentTrack = main_track()
	if main == null:
		return ports
	for track: SegmentTrack in tracks:
		if track != null and track.enters:
			ports.append(SegmentPort.create(track.branch, track.lane_count, track.lane_offset,
					track.height_at(0.0) - main.height_at(0.0)))
	return ports


## The routes at the exit of the segment, in the order of the tracks.
func exit_ports() -> Array[SegmentPort]:
	var ports: Array[SegmentPort] = []
	var main: SegmentTrack = main_track()
	if main == null:
		return ports
	for track: SegmentTrack in tracks:
		if track != null and track.leaves:
			ports.append(SegmentPort.create(track.branch, track.lane_count, track.lane_offset,
					track.height_at(track.length_m) - main.height_at(main.length_m)))
	return ports


## Every local id of the definition, in the order of its lists: the opportunities, the trick and
## the landing of each launch, the rails, the rail transfers and the route transitions.
func local_ids() -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array()
	for entry: Vector2i in _id_entries():
		ids.append(entry.x)
	return ids


## The frame of the centreline of the main track after `s` metres, in the local space.
func centerline_transform(s: float) -> Transform3D:
	var main: SegmentTrack = main_track()
	var frame: Transform3D = _flat_centerline(s)
	frame.origin.y = main.height_at(s) if main != null else 0.0
	return entrance_transform * frame


## The box in the local space that holds every track with its headroom, for lanes of
## `lane_width_m`: the lane grid along the centreline of the main track, from the lowest surface
## to `BOUNDS_HEADROOM_M` above the highest.
func derived_bounds(lane_width_m: float) -> AABB:
	var main: SegmentTrack = main_track()
	if main == null:
		return AABB()
	var first_lane: int = 0
	var end_lane: int = main.lane_count
	var low: float = 0.0
	var high: float = 0.0
	for track: SegmentTrack in tracks:
		if track == null:
			continue
		first_lane = mini(first_lane, track.lane_offset)
		end_lane = maxi(end_lane, track.lane_offset + track.lane_count)
		for height: float in track.elevation_m:
			low = minf(low, height)
			high = maxf(high, height)
	var half: float = 0.5 * float(main.lane_count) * lane_width_m
	var left: float = float(first_lane) * lane_width_m - half
	var right: float = float(end_lane) * lane_width_m - half
	var bounds: AABB = AABB(Vector3(0.0, low, 0.0), Vector3.ZERO)
	var steps: int = ceili(main.length_m / BOUNDS_STEP_M)
	for step: int in steps + 1:
		var frame: Transform3D = _flat_centerline(minf(float(step) * BOUNDS_STEP_M, main.length_m))
		for lateral: float in [left, right]:
			var point: Vector3 = frame.origin + frame.basis.x * lateral
			bounds = bounds.expand(Vector3(point.x, low, point.z))
			bounds = bounds.expand(Vector3(point.x, high + BOUNDS_HEADROOM_M, point.z))
	return entrance_transform * bounds


## Reasons why no course can be assembled from this template, for lanes of `lane_width_m`. Empty
## when one can. What a course checks itself (rows, clearances, the rules of rails and launches)
## is left to `RaceCourse.problems` of the assembled course.
func problems(lane_width_m: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if id == &"":
		found.append("it needs an id")
	if district == &"":
		found.append("it needs a district")
	if tracks.is_empty() or tracks[0] == null:
		found.append("it needs the track of the main route as its first track")
		return found
	found.append_array(_track_problems())
	if not found.is_empty():
		return found
	found.append_array(_connector_problems())
	if not found.is_empty():
		return found
	found.append_array(_content_problems())
	found.append_array(_id_problems())
	found.append_array(_shape_problems(lane_width_m))
	found.append_array(_metadata_problems())
	return found


## Reasons why a preview of the definition breaks rule I4 at `speed_mps` with lane changes of
## `lane_change_seconds`. Empty when every preview holds. For a definition without `problems`.
func preview_problems(speed_mps: float, lane_change_seconds: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in previews.size():
		var preview: BranchPreview = previews[index]
		var fork: RouteConnector = connectors[preview.connector]
		for problem: String in preview.problems(fork, tracks[fork.from_route].lane_count,
				speed_mps, lane_change_seconds):
			found.append("preview %d: %s" % [index, problem])
	return found


func _track_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var gates: int = gate_count()
	if stage_range.x != 0 or gates < 0:
		found.append("stage_range must start at 0 and count the gates of the segment")
		return found
	var seen: Dictionary[StringName, bool] = {}
	for index: int in tracks.size():
		var track: SegmentTrack = tracks[index]
		if track == null:
			found.append("track %d is missing" % index)
			continue
		for problem: String in track.problems():
			found.append("track %d: %s" % [index, problem])
		if seen.has(track.branch):
			found.append("the branch '%s' has two tracks" % track.branch)
		seen[track.branch] = true
		if (index == 0) != track.is_main():
			found.append("track 0, and only track 0, is the track of the main route")
		if track.gate_s.size() != gates:
			found.append("track %d needs one entry for each of the %d gates of the segment"
					% [index, gates])
	if not found.is_empty():
		return found
	var main: SegmentTrack = tracks[0]
	if not main.enters or not main.leaves:
		found.append("the main route must enter and leave the segment")
	if main.lane_offset != 0:
		found.append("the main route is the lane grid: its lane_offset must be 0")
	if absf(main.height_at(0.0)) > SegmentPort.HEIGHT_TOLERANCE_M:
		found.append("the main route must enter at 0 m: heights are metres above its entrance")
	if main.gate_s.has(SegmentTrack.NO_GATE):
		found.append("the main route needs a position for every gate of the segment")
	if absf(length_m - main.length_m) > SegmentPort.HEIGHT_TOLERANCE_M:
		found.append("length_m must be the length of the main track")
	if finish_gate and gates < 1:
		found.append("a segment with the finish gate needs a gate")
	for lane: int in start_lanes:
		if lane < 0 or lane >= main.lane_count:
			found.append("the start lane %d does not exist" % lane)
	return found


func _connector_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var forks_into: Dictionary[int, int] = {}
	var exits_from: Dictionary[int, int] = {}
	for index: int in connectors.size():
		var connector: RouteConnector = connectors[index]
		if connector == null:
			found.append("connector %d is missing" % index)
			continue
		var from: int = connector.from_route
		var to: int = connector.to_route
		if from < 0 or from >= tracks.size() or to < 0 or to >= tracks.size() or from == to:
			found.append("connector %d must join two tracks of the segment" % index)
			continue
		var problems_of_map: PackedStringArray = connector.lane_map_problems(
				tracks[from].lane_count, tracks[to].lane_count)
		for problem: String in problems_of_map:
			found.append("connector %d: %s" % [index, problem])
		if problems_of_map.is_empty() and (tracks[from].lane_offset + connector.from_lanes[0]
				!= tracks[to].lane_offset + connector.to_lanes[0]):
			found.append("connector %d: its lane map moves the lanes sideways in the lane grid"
					% index)
		if connector.kind == RouteConnector.Kind.FORK:
			forks_into[to] = forks_into.get(to, 0) + 1
			if to < from:
				found.append("connector %d must fork to a track listed after its own" % index)
		else:
			exits_from[from] = exits_from.get(from, 0) + 1
			if to > from:
				found.append("connector %d must join a track listed before its own" % index)
	for index: int in tracks.size():
		var track: SegmentTrack = tracks[index]
		if forks_into.get(index, 0) != (0 if track.enters else 1):
			found.append(("track %d must have exactly one fork into it if it starts inside the"
					+ " segment, and none if it enters the segment") % index)
		if exits_from.get(index, 0) != (0 if track.leaves else 1):
			found.append(("track %d must have exactly one merge or drop out of it if it ends"
					+ " inside the segment, and none if it leaves the segment") % index)
	var previewed: Dictionary[int, bool] = {}
	for index: int in previews.size():
		var preview: BranchPreview = previews[index]
		if (preview == null or preview.connector < 0 or preview.connector >= connectors.size()
				or connectors[preview.connector] == null
				or connectors[preview.connector].kind != RouteConnector.Kind.FORK):
			found.append("preview %d must name a fork of the segment" % index)
			continue
		if previewed.has(preview.connector):
			found.append("the fork %d has two previews" % preview.connector)
		previewed[preview.connector] = true
	for index: int in connectors.size():
		if (connectors[index] != null and connectors[index].kind == RouteConnector.Kind.FORK
				and not previewed.has(index)):
			found.append("the fork %d has no branch preview" % index)
	return found


## The content lists name tracks of the segment; skill opportunities and launches lie on track 0.
func _content_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in anchors.size():
		var anchor: RecoveryAnchor = anchors[index]
		if anchor == null or anchor.route_id < 0 or anchor.route_id >= tracks.size():
			found.append("anchor %d must lie on a track of the segment" % index)
	for index: int in opportunities.size():
		if opportunities[index] == null or opportunities[index].route_id != 0:
			found.append("opportunity entry %d must lie on track 0, the main route" % index)
	for index: int in launches.size():
		var launch: LaunchOpportunity = launches[index]
		if launch == null or launch.ramp == null or launch.ramp.route_id != 0:
			found.append("launch entry %d must have a ramp on track 0, the main route" % index)
	for index: int in rails.size():
		var rail: GrindRail = rails[index]
		if rail == null or rail.route_id < 0 or rail.route_id >= tracks.size():
			found.append("rail entry %d must lie on a track of the segment" % index)
	for index: int in rail_transfers.size():
		if rail_transfers[index] == null:
			found.append("rail transfer entry %d is empty" % index)
	return found


## The local ids and their reward groups: x the id, y the group, in the order of `local_ids`.
func _id_entries() -> Array[Vector2i]:
	var entries: Array[Vector2i] = []
	for opportunity: SkillOpportunity in opportunities:
		if opportunity != null:
			entries.append(Vector2i(opportunity.id, opportunity.group_id))
	for launch: LaunchOpportunity in launches:
		if launch != null and launch.ramp != null:
			entries.append(Vector2i(launch.ramp.id, launch.group_id))
			entries.append(Vector2i(launch.landing_id, launch.group_id))
	for rail: GrindRail in rails:
		if rail != null:
			entries.append(Vector2i(rail.id, rail.group_id))
	for transfer: RailTransfer in rail_transfers:
		if transfer != null:
			entries.append(Vector2i(transfer.id, transfer.group_id))
	for connector: RouteConnector in connectors:
		if connector != null and connector.technical:
			entries.append(Vector2i(connector.transition_id, connector.transition_group_id))
	return entries


func _id_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var seen: Dictionary[int, bool] = {}
	for entry: Vector2i in _id_entries():
		if entry.x < 1 or entry.x >= LOCAL_ID_LIMIT:
			found.append("the local id %d must lie from 1 to %d" % [entry.x, LOCAL_ID_LIMIT - 1])
		elif seen.has(entry.x):
			found.append("the local id %d stands twice" % entry.x)
		seen[entry.x] = true
		if entry.y < 1 or entry.y >= LOCAL_ID_LIMIT:
			found.append("the reward group %d of the local id %d must lie from 1 to %d"
					% [entry.y, entry.x, LOCAL_ID_LIMIT - 1])
	return found


## The presentation data: the knots of the centreline, the exit transform and the bounds.
func _shape_problems(lane_width_m: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if centerline_s.size() != centerline_heading_deg.size():
		found.append("the centreline needs one heading per knot")
		return found
	for index: int in centerline_s.size():
		var knot: float = centerline_s[index]
		if (not is_finite(knot) or not is_finite(centerline_heading_deg[index]) or knot < 0.0
				or knot > length_m or (index > 0 and knot <= centerline_s[index - 1])):
			found.append("the knots of the centreline must lie on the main track, each beyond"
					+ " the one before it")
			return found
	var expected: Transform3D = centerline_transform(length_m)
	if (expected.origin.distance_to(exit_transform.origin) > SHAPE_TOLERANCE_M
			or expected.basis.x.distance_to(exit_transform.basis.x) > SHAPE_TOLERANCE_M
			or expected.basis.y.distance_to(exit_transform.basis.y) > SHAPE_TOLERANCE_M
			or expected.basis.z.distance_to(exit_transform.basis.z) > SHAPE_TOLERANCE_M):
		found.append("exit_transform is not the end of the centreline of the main track, %s"
				% expected)
	if not collision_bounds.grow(SHAPE_TOLERANCE_M).encloses(derived_bounds(lane_width_m)):
		found.append("collision_bounds does not hold every track: it must enclose %s"
				% derived_bounds(lane_width_m))
	return found


func _metadata_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if difficulty < MIN_DIFFICULTY or difficulty > MAX_DIFFICULTY:
		found.append("difficulty must lie from %d to %d" % [MIN_DIFFICULTY, MAX_DIFFICULTY])
	if not is_finite(traversal_seconds) or traversal_seconds <= 0.0:
		found.append("traversal_seconds must be a positive, finite number")
	if not is_finite(max_supported_speed_mps) or max_supported_speed_mps <= 0.0:
		found.append("max_supported_speed_mps must be a positive, finite number")
	for speed: float in validated_speeds_mps:
		if not is_finite(speed) or speed <= 0.0 or speed > max_supported_speed_mps:
			found.append("the validated speed %s must lie above 0 and not above the supported one"
					% speed)
	for rate: int in validated_tick_rates:
		if rate < 1:
			found.append("the validated tick rate %d must be positive" % rate)
	for index: int in allowed_next.size():
		if allowed_next.find(allowed_next[index]) != index:
			found.append("the neighbour '%s' stands twice in allowed_next" % allowed_next[index])
	return found


## The frame of the centreline after `s` metres, from an entrance at the origin and without the
## height of the track: the integral of the heading, piece by piece between the knots.
func _flat_centerline(s: float) -> Transform3D:
	var across: float = 0.0
	var along: float = 0.0
	var from_s: float = 0.0
	var from_heading: float = _heading_at(0.0)
	var stops: PackedFloat64Array = PackedFloat64Array()
	for knot: float in centerline_s:
		if knot > 0.0 and knot < s:
			stops.append(knot)
	stops.append(s)
	for stop: float in stops:
		var to_heading: float = _heading_at(stop)
		var length: float = stop - from_s
		var turn: float = to_heading - from_heading
		if absf(turn) < STRAIGHT_TOLERANCE_RAD or length <= 0.0:
			across += length * sin(from_heading)
			along += length * cos(from_heading)
		else:
			across += (cos(from_heading) - cos(to_heading)) * length / turn
			along += (sin(to_heading) - sin(from_heading)) * length / turn
		from_s = stop
		from_heading = to_heading
	return Transform3D(Basis(Vector3.UP, -from_heading), Vector3(across, 0.0, -along))


## The heading of the main track at `s`, in radians to the right of the entrance.
func _heading_at(s: float) -> float:
	return deg_to_rad(CourseRoute.profile_at(centerline_s, centerline_heading_deg, s))
