class_name TrackAssembler
extends RefCounted
## Turns an ordered list of segment templates into the course of a race (03 "Segment data and
## assembly"; docs/plans/PHASE_03.md task 5; docs/TRACK_SEGMENT_GUIDE.md section 6;
## docs/TECHNICAL_PLAN.md TD-060): a `RaceCourse` with the route graph of TD-057, in a
## `CourseAssembly`. No node, no clock, no random source: equal lists give equal courses. Phase 04
## hands it the list of a seeded manifest instead of the fixed one.
##
## The pieces of the main route follow each other on route 0. A branch track that starts at a fork
## of its segment opens a new route of the course; the tracks of the same branch in the segments
## after it go on on that route until one of them ends at a merge or a drop. Two segments are
## neighbours only if every route that leaves the first enters the second with the same lanes at
## the same height (`neighbour_problems`).
##
## Ids. A local id of the segment at position p of the list becomes `course_id_of(p, id)`, for the
## skill opportunities, the tricks and landings of the launches, the rails, the rail transfers,
## the route transitions and every reward group: the id depends on the position of the segment
## and its local id alone. Proxy ids are those of the course, `RaceCourse.proxy_id_on`, by the row
## of the route.

## Ids per segment position: the local ids are 1 to `ID_STEP - 1`.
const ID_STEP: int = TrackSegmentDefinition.LOCAL_ID_LIMIT
## The ids of the two segments that `assemble_alone` generates, and the prefix of its course ids.
const LEAD_IN_ID: StringName = &"LEAD_IN"
const FINISH_ID: StringName = &"FINISH"
const ALONE_PREFIX: String = "alone_"
## The generated lead-in: its length, the start lanes of its four slots, the fork into the first
## branch that the template is entered by, and the marker of that fork (plan values, TD-060).
const LEAD_IN_M: float = 80.0
const LEAD_START_LANES: PackedInt32Array = [2, 1, 3, 0]
const LEAD_FORK_S: float = 40.0
const LEAD_MARKER_S: float = 8.0
## The generated finish: its length, its finish gate, and the merge of the first open branch.
const FINISH_M: float = 60.0
const FINISH_GATE_S: float = 45.0
const FINISH_MERGE_S: float = 40.0
## Each further branch of a generated segment forks or merges this much earlier.
const WRAP_SPACING_M: float = 12.0
## A generated branch piece lies in lanes of the main route where it forks or merges and beside
## the main route where its height differs (`RouteClearance`): it swings between the two over two
## arcs of `WRAP_SWING_HALF_M` each, on the level of the main route, and climbs or descends over
## `WRAP_RAMP_M`, `WRAP_LEVEL_M` away from the swing, where it lies beside the main route. It has
## an anchor `WRAP_ANCHOR_S` from its start.
const WRAP_SWING_HALF_M: float = 13.0
const WRAP_RAMP_M: float = 12.0
const WRAP_LEVEL_M: float = 2.0
const WRAP_ANCHOR_S: float = 3.0

var _course: RaceCourse = null
var _set: SkillOpportunitySet = null
var _assembly: CourseAssembly = null
## One draft per route of the course, route 0 first: its length so far, its lanes, gates,
## elevation knots and hazard rows.
var _drafts: Array[CourseRoute] = []
## The gates of route 0, in order: the checkpoints, then the finish gate.
var _main_gates: PackedFloat64Array = PackedFloat64Array()
## The branches that are open at the exit of the last placed segment, with their routes.
var _open: Dictionary[StringName, int] = {}
## Per branch route: the heading in which the route that it leaves runs at its fork, in degrees to
## the right of the start of the course.
var _fork_headings: Dictionary[int, float] = {}


## The id in a course of the local id `local_id` of the segment at `position` of its list.
static func course_id_of(position: int, local_id: int) -> int:
	return (position + 1) * ID_STEP + local_id


## The id of the course that `assemble_alone` builds for a template.
static func alone_course_id(segment_id: StringName) -> StringName:
	return StringName(ALONE_PREFIX + String(segment_id).to_lower())


## The course of the segments `layout.segment_ids` of `registry`, in that order. The first must
## hold the start lanes and the last the finish gate. `CourseAssembly.problems` names every reason
## why no race can run on it; without a course if the segments could not be joined at all. A
## registry with a problem of its own (`SegmentRegistry.entry_problems`: an empty entry, an id
## twice, an unknown neighbour) yields no course, whichever templates the list names.
static func assemble(layout: SegmentCourseLayout, registry: SegmentRegistry) -> CourseAssembly:
	if layout == null or registry == null:
		return _refused(PackedStringArray(["an assembly needs a layout and a registry"]))
	var found: PackedStringArray = layout.problems()
	found.append_array(_registry_problems(registry))
	var definitions: Array[TrackSegmentDefinition] = []
	for id: StringName in layout.segment_ids:
		var definition: TrackSegmentDefinition = registry.find(id)
		if definition == null:
			found.append("unknown segment: the registry does not hold '%s'" % id)
		else:
			definitions.append(definition)
	if not found.is_empty():
		return _refused(found)
	var assembler: TrackAssembler = TrackAssembler.new()
	return assembler._build(layout.course_id, layout, definitions, -1)


## The course of one template alone (03 "Every template independently playable"): the template
## between a generated lead-in (`lead_in_for`), unless it holds the start lanes itself, and a
## generated finish (`finish_for`), unless it holds the finish gate itself. The list of segment
## ids of the layout is not read; `allowed_next` is not asked for the generated segments.
static func assemble_alone(segment_id: StringName, layout: SegmentCourseLayout,
		registry: SegmentRegistry) -> CourseAssembly:
	if layout == null or registry == null:
		return _refused(PackedStringArray(["an assembly needs a layout and a registry"]))
	var found: PackedStringArray = _registry_problems(registry)
	var definition: TrackSegmentDefinition = registry.find(segment_id)
	if definition == null:
		found.append("unknown segment: the registry does not hold '%s'" % segment_id)
		return _refused(found)
	for problem: String in definition.problems(layout.lane_width_m):
		found.append("segment '%s': %s" % [segment_id, problem])
	if not found.is_empty():
		return _refused(found)
	var definitions: Array[TrackSegmentDefinition] = []
	if not definition.is_start():
		definitions.append(lead_in_for(definition, layout.lane_width_m))
	var template_position: int = definitions.size()
	definitions.append(definition)
	if not definition.finish_gate:
		definitions.append(finish_for(definition, layout.lane_width_m))
	var assembler: TrackAssembler = TrackAssembler.new()
	return assembler._build(alone_course_id(segment_id), layout, definitions, template_position)


## Why `after` cannot follow `before` in a course, each reason with its name: the neighbour is not
## allowed (asked only with `check_allowed`), a route mismatch (a route leaves the one and does
## not enter the other), and for a route of both a lane count mismatch, a lane index mismatch or
## a height mismatch (`SegmentPort.mismatches`). Empty when it can.
static func neighbour_problems(before: TrackSegmentDefinition, after: TrackSegmentDefinition,
		check_allowed: bool = true) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var what: String = "'%s' cannot follow '%s': " % [after.id, before.id]
	if check_allowed and not before.allowed_next.has(after.id):
		found.append(what + "neighbour not allowed: allowed_next of '%s' does not hold it"
				% before.id)
	if after.is_start():
		found.append(what + "a segment with start lanes starts a course")
	if before.finish_gate:
		found.append(what + "a segment with the finish gate ends a course")
	var entrances: Dictionary[StringName, SegmentPort] = {}
	for port: SegmentPort in after.entrance_ports():
		entrances[port.branch] = port
	for port: SegmentPort in before.exit_ports():
		if not entrances.has(port.branch):
			found.append(what + "route mismatch: the route '%s' leaves '%s' and does not enter '%s'"
					% [port.branch, before.id, after.id])
			continue
		for reason: String in port.mismatches(entrances[port.branch]):
			found.append(what + reason)
		entrances.erase(port.branch)
	for branch: StringName in entrances:
		found.append(what + "route mismatch: the route '%s' enters '%s' and does not leave '%s'"
				% [branch, after.id, before.id])
	return found


## The lead-in that `assemble_alone` puts before a template: a plain stretch of the main route
## with the start lanes, and for every branch that the template is entered by a plain fork with
## its preview, on to a piece that swings on the level to the lanes of the entrance, climbs there
## to its height and holds an anchor.
static func lead_in_for(definition: TrackSegmentDefinition,
		lane_width_m: float) -> TrackSegmentDefinition:
	var lead: TrackSegmentDefinition = _plain_segment(LEAD_IN_ID, "Lead-in", definition,
			LEAD_IN_M)
	lead.start_lanes = LEAD_START_LANES.duplicate()
	lead.allowed_next = [definition.id]
	lead.anchors.append(RecoveryAnchor.create(0, WRAP_ANCHOR_S, lead.tracks[0].lane_count / 2))
	var fork_s: float = LEAD_FORK_S
	for port: SegmentPort in definition.entrance_ports():
		if port.branch == SegmentTrack.MAIN:
			continue
		var index: int = lead.tracks.size()
		var from_offset: int = _main_offset(port, lead.tracks[0].lane_count)
		var track: SegmentTrack = _branch_piece(port, from_offset, port.lane_offset - from_offset)
		var swing_m: float = _add_swing(track, 0.0, lane_width_m)
		track.length_m = LEAD_IN_M - fork_s + swing_m - _swing_forward(track, lane_width_m)
		track.elevation_s = PackedFloat64Array([swing_m + WRAP_LEVEL_M,
				swing_m + WRAP_LEVEL_M + WRAP_RAMP_M])
		track.elevation_m = PackedFloat64Array([0.0, port.height_m])
		track.enters = false
		lead.tracks.append(track)
		lead.previews.append(BranchPreview.create(lead.connectors.size(), LEAD_MARKER_S))
		lead.connectors.append(RouteConnector.create(RouteConnector.Kind.FORK, 0, fork_s, index,
				0.0, track.lane_indices(), _first_lanes(track.lane_count)))
		lead.anchors.append(RecoveryAnchor.create(index, WRAP_ANCHOR_S, 0))
		fork_s -= WRAP_SPACING_M
	return _shaped(lead, lane_width_m)


## The finish that `assemble_alone` puts behind a template: a plain stretch of the main route with
## the finish gate, and for every branch that leaves the template a piece that descends beside the
## main route to its level, swings on to its lanes, holds an anchor and merges before the gate.
static func finish_for(definition: TrackSegmentDefinition,
		lane_width_m: float) -> TrackSegmentDefinition:
	var finish: TrackSegmentDefinition = _plain_segment(FINISH_ID, "Finish", definition,
			FINISH_M)
	finish.stage_range = Vector2i(0, 1)
	finish.finish_gate = true
	finish.tracks[0].gate_s = PackedFloat64Array([FINISH_GATE_S])
	var merge_s: float = FINISH_MERGE_S
	for port: SegmentPort in definition.exit_ports():
		if port.branch == SegmentTrack.MAIN:
			continue
		var index: int = finish.tracks.size()
		var to_offset: int = _main_offset(port, finish.tracks[0].lane_count)
		var track: SegmentTrack = _branch_piece(port, port.lane_offset,
				to_offset - port.lane_offset)
		var swing_m: float = 2.0 * WRAP_SWING_HALF_M if track.lane_shift != 0 else 0.0
		track.length_m = merge_s + swing_m - _swing_forward(track, lane_width_m)
		_add_swing(track, track.length_m - swing_m, lane_width_m)
		track.elevation_s = PackedFloat64Array([WRAP_LEVEL_M, WRAP_LEVEL_M + WRAP_RAMP_M])
		track.elevation_m = PackedFloat64Array([port.height_m, 0.0])
		track.leaves = false
		track.gate_s = PackedFloat64Array([SegmentTrack.NO_GATE])
		finish.tracks.append(track)
		var lanes: PackedInt32Array = PackedInt32Array()
		for lane: int in track.lane_count:
			lanes.append(to_offset + lane)
		finish.connectors.append(RouteConnector.create(RouteConnector.Kind.MERGE, index,
				track.length_m, 0, merge_s, _first_lanes(track.lane_count), lanes))
		finish.anchors.append(RecoveryAnchor.create(index, WRAP_ANCHOR_S, 0))
		merge_s -= WRAP_SPACING_M
	return _shaped(finish, lane_width_m)


## A generated segment with a level main track of the lanes of `like`, and nothing else.
static func _plain_segment(id: StringName, title: String, like: TrackSegmentDefinition,
		length: float) -> TrackSegmentDefinition:
	var segment: TrackSegmentDefinition = TrackSegmentDefinition.new()
	segment.id = id
	segment.title = title
	segment.district = like.district
	segment.length_m = length
	segment.traversal_seconds = like.traversal_seconds * length / like.length_m
	segment.max_supported_speed_mps = like.max_supported_speed_mps
	var main: SegmentTrack = SegmentTrack.new()
	main.lane_count = like.main_track().lane_count
	main.length_m = length
	segment.tracks = [main]
	return segment


## A generated piece of the branch of `port` that starts in lane `lane_offset` of the lane grid and
## moves `lane_shift` lanes across it; its length, its swing and its heights are set by the caller.
static func _branch_piece(port: SegmentPort, lane_offset: int, lane_shift: int) -> SegmentTrack:
	var track: SegmentTrack = SegmentTrack.new()
	track.branch = port.branch
	track.lane_count = port.lane_count
	track.lane_offset = lane_offset
	track.lane_shift = lane_shift
	return track


## The lane of the main route of `main_lanes` lanes in which lane 0 of the branch of `port` lies
## where a generated segment forks it off or merges it: its own lane of the lane grid, or the
## nearest one that keeps the whole branch on the main route.
static func _main_offset(port: SegmentPort, main_lanes: int) -> int:
	return clampi(port.lane_offset, 0, maxi(main_lanes - port.lane_count, 0))


## Gives a generated branch piece the knots of the swing that moves it `lane_shift` lanes across,
## from `from_s` on. Returns the length of the swing along the piece: 0 for a piece that stays in
## its lanes.
static func _add_swing(track: SegmentTrack, from_s: float, lane_width_m: float) -> float:
	if track.lane_shift == 0:
		return 0.0
	var peak: float = SegmentTrack.swing_heading_rad(float(track.lane_shift) * lane_width_m,
			WRAP_SWING_HALF_M)
	track.centerline_s = PackedFloat64Array([from_s, from_s + WRAP_SWING_HALF_M,
			from_s + 2.0 * WRAP_SWING_HALF_M])
	track.centerline_heading_deg = PackedFloat64Array([0.0, rad_to_deg(peak), 0.0])
	return 2.0 * WRAP_SWING_HALF_M


## The metres that the swing of a generated branch piece travels forward: less than its length.
static func _swing_forward(track: SegmentTrack, lane_width_m: float) -> float:
	if track.lane_shift == 0:
		return 0.0
	return SegmentTrack.swing_forward_m(SegmentTrack.swing_heading_rad(
			float(track.lane_shift) * lane_width_m, WRAP_SWING_HALF_M), WRAP_SWING_HALF_M)


## The lanes 0 to `count - 1`.
static func _first_lanes(count: int) -> PackedInt32Array:
	var lanes: PackedInt32Array = PackedInt32Array()
	for lane: int in count:
		lanes.append(lane)
	return lanes


## The generated segment with the exit transform and the bounds of its tracks.
static func _shaped(segment: TrackSegmentDefinition,
		lane_width_m: float) -> TrackSegmentDefinition:
	segment.exit_transform = segment.centerline_transform(segment.length_m)
	segment.collision_bounds = segment.derived_bounds(lane_width_m)
	return segment


static func _refused(found: PackedStringArray) -> CourseAssembly:
	var assembly: CourseAssembly = CourseAssembly.new()
	assembly.problems = found
	return assembly


## The problems of the registry itself, each named as one of the registry. The problems of its
## templates are not among them: `_list_problems` names those of the templates of the list.
static func _registry_problems(registry: SegmentRegistry) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for problem: String in registry.entry_problems():
		found.append("registry: %s" % problem)
	return found


## Reasons why the list cannot be joined at all. `template_position` is the place of the template
## of `assemble_alone`, whose generated neighbours are not asked for `allowed_next`; -1 otherwise.
static func _list_problems(layout: SegmentCourseLayout,
		definitions: Array[TrackSegmentDefinition], template_position: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for position: int in definitions.size():
		for problem: String in definitions[position].problems(layout.lane_width_m):
			found.append("segment '%s' at position %d: %s"
					% [definitions[position].id, position, problem])
	if not found.is_empty():
		return found
	var first: TrackSegmentDefinition = definitions[0]
	var last: TrackSegmentDefinition = definitions[definitions.size() - 1]
	if not first.is_start():
		found.append("the first segment '%s' holds no start lanes" % first.id)
	if first.entrance_ports().size() != 1:
		found.append("the first segment '%s' must be entered by the main route alone" % first.id)
	if not last.finish_gate:
		found.append("the last segment '%s' holds no finish gate" % last.id)
	if last.exit_ports().size() != 1:
		found.append("a branch is still open behind the last segment '%s'" % last.id)
	for position: int in range(1, definitions.size()):
		for problem: String in neighbour_problems(definitions[position - 1],
				definitions[position], template_position < 0):
			found.append("position %d: %s" % [position, problem])
	return found


func _build(course_id: StringName, layout: SegmentCourseLayout,
		definitions: Array[TrackSegmentDefinition], template_position: int) -> CourseAssembly:
	var found: PackedStringArray = _list_problems(layout, definitions, template_position)
	if not found.is_empty():
		return _refused(found)
	_assembly = CourseAssembly.new()
	_course = RaceCourse.new()
	_course.course_id = course_id
	_course.lane_count = definitions[0].main_track().lane_count
	_course.lane_width_m = layout.lane_width_m
	_course.countdown_seconds = layout.countdown_seconds
	_course.time_limit_seconds = layout.time_limit_seconds
	_course.shape_keys = layout.shape_keys.duplicate()
	_course.shapes = layout.shapes.duplicate()
	_course.start_lanes = definitions[0].start_lanes.duplicate()
	_set = SkillOpportunitySet.new()
	_set.course_id = course_id
	_add_route(_course.lane_count)
	var entrance: Transform3D = Transform3D.IDENTITY
	var base_height: float = 0.0
	var base_heading: float = 0.0
	var stage: int = 0
	for position: int in definitions.size():
		var definition: TrackSegmentDefinition = definitions[position]
		var main: SegmentTrack = definition.main_track()
		var placement: SegmentPlacement = _place(position, definition, stage, entrance,
				base_height)
		placement.generated = template_position >= 0 and position != template_position
		_place_centerlines(definition, placement, base_heading)
		_place_connectors(definition, placement)
		_place_skills(definition, placement)
		_place_rails(definition, placement)
		for index: int in definition.tracks.size():
			var track: SegmentTrack = definition.tracks[index]
			_drafts[placement.route_ids[index]].length_m += track.length_m
			if index > 0 and track.leaves:
				_open[track.branch] = placement.route_ids[index]
			elif index > 0:
				_open.erase(track.branch)
		_assembly.placements.append(placement)
		stage += definition.gate_count()
		base_height += main.height_at(main.length_m)
		base_heading += CourseRoute.profile_at(definition.centerline_s,
				definition.centerline_heading_deg, main.length_m)
		entrance = entrance * (definition.entrance_transform.affine_inverse()
				* definition.exit_transform)
	_finish_course()
	var of_course: PackedStringArray = _course.problems()
	# The world mapping of a course that can be raced: its routes keep their room from each other.
	if of_course.is_empty():
		of_course = RouteClearance.problems(_course, layout.headroom_m)
	for problem: String in of_course:
		_assembly.problems.append("course: %s" % problem)
	_assembly.course = _course
	return _assembly


## A new route of the course with this many lanes; returns its id.
func _add_route(lane_count: int) -> int:
	var draft: CourseRoute = CourseRoute.new()
	draft.lane_count = lane_count
	_drafts.append(draft)
	return _drafts.size() - 1


## The placement of a segment, and the rows, the elevation and the gates of its tracks on the
## routes of the course. The lengths of the routes grow after the whole segment is placed.
func _place(position: int, definition: TrackSegmentDefinition, stage: int, entrance: Transform3D,
		base_height: float) -> SegmentPlacement:
	var placement: SegmentPlacement = SegmentPlacement.new()
	placement.position = position
	placement.segment_id = definition.id
	placement.entrance = entrance
	placement.base_height_m = base_height
	placement.first_stage = stage
	placement.first_connector = _course.connectors.size()
	for index: int in definition.tracks.size():
		var track: SegmentTrack = definition.tracks[index]
		var route: int = 0
		if index > 0:
			route = _open[track.branch] if track.enters else _add_route(track.lane_count)
		placement.route_ids.append(route)
		placement.start_s.append(_drafts[route].length_m)
		placement.first_rows.append(_drafts[route].row_s.size())
	for index: int in definition.tracks.size():
		var track: SegmentTrack = definition.tracks[index]
		var route: int = placement.route_ids[index]
		var draft: CourseRoute = _drafts[route]
		var offset: float = placement.start_s[index]
		for row: int in track.row_s.size():
			draft.row_s.append(offset + track.row_s[row])
			draft.row_cells.append(track.row_cells[row])
		_add_knot(draft, offset, base_height + track.height_at(0.0))
		for knot: int in track.elevation_s.size():
			_add_knot(draft, offset + track.elevation_s[knot],
					base_height + track.elevation_m[knot])
		_add_knot(draft, offset + track.length_m, base_height + track.height_at(track.length_m))
		for gate: int in track.gate_s.size():
			if track.gate_s[gate] == SegmentTrack.NO_GATE:
				continue
			if route == 0:
				_main_gates.append(offset + track.gate_s[gate])
			else:
				draft.gate_stages.append(stage + gate)
				draft.gate_s.append(offset + track.gate_s[gate])
	return placement


## One knot of the elevation of a route; a knot equal to the one before it is left out.
func _add_knot(draft: CourseRoute, s: float, height: float) -> void:
	var count: int = draft.elevation_s.size()
	if (count > 0 and draft.elevation_s[count - 1] == s
			and absf(draft.elevation_m[count - 1] - height) <= SegmentPort.HEIGHT_TOLERANCE_M):
		return
	draft.elevation_s.append(s)
	draft.elevation_m.append(height)


## The knots of the centrelines of the tracks of a segment on their routes. `base_heading` is the
## heading at the entrance of the segment, in degrees to the right of the start of the course:
## the knots of route 0 are counted from that start, the knots of a branch from the direction in
## which the route that it leaves runs at its fork (`CourseRoute.centerline_s`).
func _place_centerlines(definition: TrackSegmentDefinition, placement: SegmentPlacement,
		base_heading: float) -> void:
	for index: int in definition.tracks.size():
		var track: SegmentTrack = definition.tracks[index]
		var route: int = placement.route_ids[index]
		var knots_s: PackedFloat64Array = definition.centerline_s
		var knots_deg: PackedFloat64Array = definition.centerline_heading_deg
		var turned: float = base_heading
		if index > 0:
			knots_s = track.centerline_s
			knots_deg = track.centerline_heading_deg
			if not track.enters:
				_fork_headings[route] = base_heading + _fork_heading(definition, index)
			turned -= _fork_headings.get(route, 0.0)
		var positions: PackedFloat64Array = PackedFloat64Array([0.0])
		positions.append_array(knots_s)
		positions.append(track.length_m)
		var draft: CourseRoute = _drafts[route]
		for position: float in positions:
			var count: int = draft.centerline_s.size()
			# One knot per position: the pieces of a route meet in one direction.
			if count > 0 and draft.centerline_s[count - 1] >= placement.start_s[index] + position:
				continue
			draft.centerline_s.append(placement.start_s[index] + position)
			draft.centerline_heading_deg.append(turned
					+ CourseRoute.profile_at(knots_s, knots_deg, position))


## The heading, in degrees to the right of the entrance of the segment, in which the track that
## track `index` leaves at its fork runs there.
func _fork_heading(definition: TrackSegmentDefinition, index: int) -> float:
	for connector: RouteConnector in definition.connectors:
		if connector.kind == RouteConnector.Kind.FORK and connector.to_route == index:
			if connector.from_route == 0:
				return CourseRoute.profile_at(definition.centerline_s,
						definition.centerline_heading_deg, connector.from_s)
			var parent: SegmentTrack = definition.tracks[connector.from_route]
			return CourseRoute.profile_at(parent.centerline_s, parent.centerline_heading_deg,
					connector.from_s)
	return 0.0


func _place_connectors(definition: TrackSegmentDefinition, placement: SegmentPlacement) -> void:
	for source: RouteConnector in definition.connectors:
		var connector: RouteConnector = source.duplicate() as RouteConnector
		connector.from_route = placement.route_ids[source.from_route]
		connector.from_s = placement.course_s(source.from_route, source.from_s)
		connector.to_route = placement.route_ids[source.to_route]
		connector.to_s = placement.course_s(source.to_route, source.to_s)
		connector.from_lanes = source.from_lanes.duplicate()
		connector.to_lanes = source.to_lanes.duplicate()
		if source.technical:
			connector.transition_id = course_id_of(placement.position, source.transition_id)
			connector.transition_group_id = course_id_of(placement.position,
					source.transition_group_id)
		_course.connectors.append(connector)
	for source: BranchPreview in definition.previews:
		var preview: BranchPreview = source.duplicate() as BranchPreview
		preview.connector = placement.first_connector + source.connector
		preview.marker_s = placement.course_s(definition.connectors[source.connector].from_route,
				source.marker_s)
		_assembly.previews.append(preview)
	for source: RecoveryAnchor in definition.anchors:
		_course.anchors.append(RecoveryAnchor.create(placement.route_ids[source.route_id],
				placement.course_s(source.route_id, source.s), source.lane))


## The skill opportunities and the launches of a segment, which lie on route 0 (KI-073).
func _place_skills(definition: TrackSegmentDefinition, placement: SegmentPlacement) -> void:
	var position: int = placement.position
	var offset: float = placement.start_s[0]
	for source: SkillOpportunity in definition.opportunities:
		var opportunity: SkillOpportunity = source.duplicate() as SkillOpportunity
		opportunity.id = course_id_of(position, source.id)
		opportunity.group_id = course_id_of(position, source.group_id)
		opportunity.route_id = 0
		opportunity.approach_s = offset + source.approach_s
		opportunity.clearance_s = offset + source.clearance_s
		opportunity.lanes = source.lanes.duplicate()
		opportunity.target_lanes = source.target_lanes.duplicate()
		opportunity.surfaces = source.surfaces.duplicate()
		var proxy_ids: PackedInt32Array = PackedInt32Array()
		for local: int in source.proxy_ids:
			proxy_ids.append(placement.proxy_id(0, local / RaceCourse.ROW_ID_STEP - 1,
					local % RaceCourse.ROW_ID_STEP))
		opportunity.proxy_ids = proxy_ids
		_set.opportunities.append(opportunity)
	for source: LaunchOpportunity in definition.launches:
		var launch: LaunchOpportunity = source.duplicate() as LaunchOpportunity
		var ramp: LaunchRamp = source.ramp.duplicate() as LaunchRamp
		ramp.id = course_id_of(position, source.ramp.id)
		ramp.route_id = 0
		ramp.lanes = source.ramp.lanes.duplicate()
		ramp.start_s = offset + source.ramp.start_s
		ramp.lip_s = offset + source.ramp.lip_s
		launch.ramp = ramp
		launch.landing_id = course_id_of(position, source.landing_id)
		launch.landing_lanes = source.landing_lanes.duplicate()
		launch.landing_start_s = offset + source.landing_start_s
		launch.landing_end_s = offset + source.landing_end_s
		launch.group_id = course_id_of(position, source.group_id)
		_set.launches.append(launch)


func _place_rails(definition: TrackSegmentDefinition, placement: SegmentPlacement) -> void:
	var position: int = placement.position
	var tracks_of_rails: Dictionary[int, int] = {}
	for source: GrindRail in definition.rails:
		var rail: GrindRail = source.duplicate() as GrindRail
		var offset: float = placement.start_s[source.route_id]
		tracks_of_rails[source.id] = source.route_id
		rail.id = course_id_of(position, source.id)
		rail.group_id = course_id_of(position, source.group_id)
		rail.route_id = placement.route_ids[source.route_id]
		rail.start_s = offset + source.start_s
		rail.end_s = offset + source.end_s
		rail.entry_s = offset + source.entry_s
		var height_s: PackedFloat64Array = PackedFloat64Array()
		for knot: float in source.height_s:
			height_s.append(offset + knot)
		rail.height_s = height_s
		rail.height_m = source.height_m.duplicate()
		_course.rails.append(rail)
	for source: RailTransfer in definition.rail_transfers:
		var transfer: RailTransfer = source.duplicate() as RailTransfer
		transfer.id = course_id_of(position, source.id)
		transfer.group_id = course_id_of(position, source.group_id)
		transfer.from_rail_id = course_id_of(position, source.from_rail_id)
		transfer.to_rail_id = course_id_of(position, source.to_rail_id)
		transfer.at_s = placement.course_s(tracks_of_rails.get(source.from_rail_id, 0),
				source.at_s)
		_course.rail_transfers.append(transfer)


## The drafts become the routes of the course: route 0 its own fields, the others its branches.
## A level route keeps no elevation knots and a straight one no knots of its centreline.
func _finish_course() -> void:
	for draft: CourseRoute in _drafts:
		var level: bool = true
		for height: float in draft.elevation_m:
			level = level and absf(height) <= SegmentPort.HEIGHT_TOLERANCE_M
		if level:
			draft.elevation_s = PackedFloat64Array()
			draft.elevation_m = PackedFloat64Array()
		var straight: bool = true
		for heading: float in draft.centerline_heading_deg:
			straight = straight and heading == 0.0
		if straight:
			draft.centerline_s = PackedFloat64Array()
			draft.centerline_heading_deg = PackedFloat64Array()
	var main: CourseRoute = _drafts[0]
	_course.route_length_m = main.length_m
	_course.finish_s = _main_gates[_main_gates.size() - 1]
	_course.checkpoints = _main_gates.slice(0, _main_gates.size() - 1)
	_course.row_s = main.row_s
	_course.row_cells = main.row_cells
	_course.elevation_s = main.elevation_s
	_course.elevation_m = main.elevation_m
	_course.centerline_s = main.centerline_s
	_course.centerline_heading_deg = main.centerline_heading_deg
	for route: int in range(1, _drafts.size()):
		_course.routes.append(_drafts[route])
	_course.opportunity_set = _set
