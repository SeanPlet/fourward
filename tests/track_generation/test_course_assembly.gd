extends "res://tests/harness/suite.gd"
## The assembler (task `03-segment-templates`; 03 "Segment data and assembly";
## docs/TRACK_SEGMENT_GUIDE.md section 6; docs/TECHNICAL_PLAN.md TD-060): an ordered list of segment
## ids becomes the course of a race. The Phase 03 course is assembled without a problem, a repeat
## gives equal bytes and the pinned fingerprint, every id of the course comes from the position of
## its segment and its local id, a list that cannot be joined is refused with a named reason (a
## neighbour whose entrance does not match the exit before it: lane count, lane indices, route,
## height), the branch previews hold rule I4 of the plan at the speed cap, and each template
## alone is wrapped by a generated lead-in and a generated finish.

const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Table := Segments.Table

## The fingerprint of the assembled Phase 03 course, as tests/track_generation/write_segments.gd
## prints it (`SEGMENTS_COURSE ... fingerprint=`). It changes with every value of the templates, of
## the layout and of what the assembler makes of them: a new value goes into
## development/autonomy/evidence/<task>/ with the old one and the reason.
## 03-traversal-validation: 619fb0472b439a79 -> 30639968b1b5ace7 (the second blocker of the F01
## shortcut moved from 29 m to 31 m, a finding of the reachability checker).
const COURSE_FINGERPRINT: String = "30639968b1b5ace7"
## The segments of the course in order, and where each starts on the main route.
const ORDER: Array[StringName] = [&"S01", &"U05", &"U06", &"R02", &"R03", &"R04", &"F01", &"F02"]
const STARTS: PackedFloat64Array = [0.0, 60.0, 150.0, 230.0, 320.0, 410.0, 510.0, 630.0]
## The stage of the course at the entrance of each segment.
const FIRST_STAGES: PackedInt32Array = [0, 0, 1, 1, 1, 2, 2, 3]
## The routes of the course that the tracks of each segment are pieces of.
const ROUTES: Array[Array] = [[0], [0], [0, 1], [0, 1], [0, 1], [0, 1], [0, 2], [0]]
## The tunables of the rule I4: the speed cap and the time of a lane change (01).
const CAP_MPS: float = 18.0
const LANE_CHANGE_SECONDS: float = 0.16
const TOLERANCE: float = 0.000000001


func fresh() -> CourseAssembly:
	return TrackAssembler.assemble(Segments.layout(), Segments.registry())


## The Phase 03 course with `changed` in the place of the template of its id: refused.
func refusal_with(changed: TrackSegmentDefinition) -> PackedStringArray:
	check_eq(changed.problems(Table.LANE_WIDTH_M), PackedStringArray(),
			"the changed '%s' has no problem of its own" % changed.id)
	return refusal_of(Segments.layout(), Segments.registry_with(changed))


func refusal_of(layout: SegmentCourseLayout, registry: SegmentRegistry) -> PackedStringArray:
	var assembly: CourseAssembly = TrackAssembler.assemble(layout, registry)
	check(assembly.course == null and not assembly.is_valid(),
			"the list is refused, without a course: %s" % assembly.problems)
	return assembly.problems


## The layout of the Phase 03 course with another list of segments.
func layout_of(ids: Array[StringName]) -> SegmentCourseLayout:
	var layout: SegmentCourseLayout = Segments.layout().duplicate() as SegmentCourseLayout
	layout.segment_ids = ids
	return layout


## Every opportunity id of a course: the skill opportunities, the tricks and the landings of the
## launches, the rails, the rail transfers and the route transitions. Sorted.
func ids_of(course: RaceCourse) -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array()
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		ids.append(opportunity.id)
	for launch: LaunchOpportunity in course.opportunity_set.launches:
		ids.append(launch.trick_id())
		ids.append(launch.landing_id)
	for rail: GrindRail in course.rails:
		ids.append(rail.id)
	for transfer: RailTransfer in course.rail_transfers:
		ids.append(transfer.id)
	for connector: RouteConnector in course.connectors:
		if connector.technical:
			ids.append(connector.transition_id)
	ids.sort()
	return ids


## The ids that the placements of an assembly give the local ids of their templates. Sorted.
func expected_ids(assembly: CourseAssembly, registry: SegmentRegistry) -> PackedInt32Array:
	var ids: PackedInt32Array = PackedInt32Array()
	for placement: SegmentPlacement in assembly.placements:
		if placement.generated:
			continue
		for local_id: int in registry.find(placement.segment_id).local_ids():
			ids.append((placement.position + 1) * 1000 + local_id)
	ids.sort()
	return ids


func test_the_phase03_course_is_assembled_without_a_problem() -> void:
	var assembly: CourseAssembly = fresh()
	check_eq(assembly.problems, PackedStringArray(), "problems of the assembly")
	if not check(assembly.is_valid() and assembly.course != null, "the course is assembled"):
		return
	var course: RaceCourse = assembly.course
	check_eq(course.problems(), PackedStringArray(), "the course validation reports no problem")
	check_eq(course.course_id, Table.COURSE_ID, "the id of the course")
	check_eq([course.lane_count, course.lane_width_m], [5, 2.2], "lanes of the main route")
	check_eq(course.start_lanes, PackedInt32Array([2, 1, 3, 0]), "the start grid of S01")
	check_eq([course.route_length_m, course.finish_s], [700.0, 680.0],
			"the main route and its finish gate")
	check_eq(course.checkpoints, PackedFloat64Array([138.0, 365.0, 580.0]),
			"the checkpoints: the gates of U05, R03 and F01")
	check_eq(course.route_count(), 3, "routes: the main route, the elevated branch, the shortcut")
	check_eq(course.shape_keys, Table.SHAPE_KEYS, "the shape keys of the layout")
	check_eq(course.opportunity_set.course_id, course.course_id, "the course of its opportunities")
	# A race can be set up on it at both rates.
	for rate: int in Segments.Kit.RATES:
		check_eq(Segments.setup_on(course, rate).problems(), PackedStringArray(),
				"problems of a race set-up on the course at %d ticks per second" % rate)
	# One placement per segment, in the order of the list.
	if not check_eq(assembly.placements.size(), ORDER.size(), "placements"):
		return
	var length: float = 0.0
	for position: int in ORDER.size():
		var placement: SegmentPlacement = assembly.placements[position]
		var definition: TrackSegmentDefinition = Segments.registry().find(ORDER[position])
		check_eq([placement.position, placement.segment_id], [position, ORDER[position]],
				"the segment at position %d" % position)
		check(not placement.generated, "%s is a template, not generated" % ORDER[position])
		check_eq(placement.route_ids, PackedInt32Array(ROUTES[position]),
				"the routes of %s" % ORDER[position])
		check_eq(placement.start_s[0], STARTS[position], "where %s starts" % ORDER[position])
		check_eq(placement.start_s[0], length, "%s starts where the one before it ends"
				% ORDER[position])
		check_eq(placement.first_stage, FIRST_STAGES[position], "the stage at the entrance of %s"
				% ORDER[position])
		check_eq(placement.base_height_m, 0.0, "the main route enters %s at 0 m" % ORDER[position])
		check(assembly.placement_of(ORDER[position]) == placement, "found by its id")
		length += definition.length_m
	check_eq(length, course.route_length_m, "the lengths of the segments are the main route")
	check_null(assembly.placement_of(&"X99"), "no placement of a segment that is not in the list")
	# The pieces of the elevated branch follow each other on route 1. The branch runs straight on
	# where the main route swings away from it (U06) and back on to it (R04): its first and its
	# last piece are shorter than the main route beside them by what a swing loses forward.
	var forward: float = Table.swing_forward_m()
	check_near(forward, 24.847, 0.001, "the 26 m of a swing travel this far forward")
	var first: float = 14.0 + forward
	check_eq([assembly.placements[2].start_s[1], assembly.placements[3].start_s[1],
			assembly.placements[4].start_s[1], assembly.placements[5].start_s[1]],
			[0.0, first, first + 90.0, first + 90.0 + 90.0],
			"the pieces of the elevated branch on route 1")
	check_near(course.routes[0].length_m, 14.0 + 90.0 + 90.0 + 18.0 + 2.0 * forward, TOLERANCE,
			"the elevated branch: 14 m and 18 m beside the straight stretches, two swings")
	check(course.routes[0].length_m < course.connectors[1].to_s - course.connectors[0].from_s,
			"it is shorter than the %s m of the main route beside it: %s m"
			% [course.connectors[1].to_s - course.connectors[0].from_s, course.routes[0].length_m])
	check_eq(course.routes[1].length_m, 64.0, "the length of the shortcut")
	# The rows of a segment follow the rows of the segments before it on the same route.
	check_eq([assembly.placements[1].first_rows[0], assembly.placements[3].first_rows[1],
			assembly.placements[4].first_rows[1]], [2, 0, 2],
			"the first rows of U05 on route 0 and of R02 and R03 on route 1")
	check_eq(assembly.placements[4].proxy_id(1, 0, 2), course.proxy_id_on(1, 2, 2),
			"the proxy of row 0, lane 2 of the elevated track of R03")
	check_eq(assembly.placements[4].course_s(1, 45.0), first + 90.0 + 45.0,
			"the gate of R03 on route 1")
	# The course holds the knots of its centrelines: one world mapping (`centerline_transform`).
	check(course.centerline_s.size() >= 10 and course.centerline_s.size()
			== course.centerline_heading_deg.size(), "knots of the centreline of route 0: %d"
			% course.centerline_s.size())
	for route: CourseRoute in course.routes:
		check_eq([route.centerline_s.size(), route.centerline_heading_deg.size()], [0, 0],
				"the branches of the course run straight on from their forks: no knots")


func test_a_repeat_gives_equal_bytes_and_the_pinned_fingerprint() -> void:
	var first: CourseAssembly = fresh()
	var second: CourseAssembly = fresh()
	check(first != second and first.course != second.course, "two assemblies, two courses")
	var bytes: PackedByteArray = first.to_bytes()
	check(bytes.size() > 4000, "the bytes hold the course: %d bytes" % bytes.size())
	check(bytes == second.to_bytes(), "a repeat gives equal bytes")
	var fingerprint: int = first.fingerprint()
	check_eq(second.fingerprint(), fingerprint, "and an equal fingerprint")
	check_eq(SimHash.to_hex(fingerprint), COURSE_FINGERPRINT,
			"the fingerprint of the Phase 03 course")
	check_eq(fingerprint, SimHash.hash_bytes(bytes), "the fingerprint is the hash of the bytes")
	check_eq(Segments.differences(first.course, second.course, "course"), PackedStringArray(),
			"the two courses hold the same data")
	# Each template alone, too.
	for id: StringName in ORDER:
		var alone: PackedByteArray = TrackAssembler.assemble_alone(id, Segments.layout(),
				Segments.registry()).to_bytes()
		check(alone == Segments.alone(id).to_bytes(), "a repeat of %s alone gives equal bytes" % id)
		check(alone != bytes, "%s alone is another course" % id)
	# The bytes follow the data: a value of the layout, a row of a template.
	var slower: SegmentCourseLayout = Segments.layout().duplicate() as SegmentCourseLayout
	slower.countdown_seconds = 2.0
	check_ne(TrackAssembler.assemble(slower, Segments.registry()).fingerprint(), fingerprint,
			"another countdown gives another fingerprint")
	var moved: TrackSegmentDefinition = Segments.copy_with_track(
			Segments.registry().find(&"S01"), 0)
	moved.tracks[0].row_s = PackedFloat64Array([28.0, 46.5])
	var changed: CourseAssembly = TrackAssembler.assemble(Segments.layout(),
			Segments.registry_with(moved))
	check(changed.course != null, "a course with a row moved by half a metre is assembled")
	check_ne(changed.fingerprint(), fingerprint, "and has another fingerprint")
	# An assembly without a course has bytes too: its reasons.
	var refused: PackedByteArray = TrackAssembler.assemble(layout_of([&"S01", &"X99"]),
			Segments.registry()).to_bytes()
	check(refused.size() > 0 and refused != bytes, "a refused list has its own bytes")


func test_ids_come_from_the_segment_position_and_the_local_id() -> void:
	check_eq([TrackAssembler.course_id_of(0, 1), TrackAssembler.course_id_of(0, 999),
			TrackAssembler.course_id_of(1, 1), TrackAssembler.course_id_of(5, 900)],
			[1001, 1999, 2001, 6900], "the id of a position and a local id")
	check_eq(TrackAssembler.ID_STEP, TrackSegmentDefinition.LOCAL_ID_LIMIT,
			"the local ids of a segment fill the ids of its position")
	var assembly: CourseAssembly = Segments.course()
	var course: RaceCourse = assembly.course
	var registry: SegmentRegistry = Segments.registry()
	var ids: PackedInt32Array = ids_of(course)
	check_eq(ids.size(), 40, "opportunity ids of the course: 33 hazard opportunities, the trick"
			+ " and the landing of the drop, three rails, one transfer, one route transition")
	check_eq(ids, expected_ids(assembly, registry),
			"every id of the course is (position + 1) * 1000 + the local id of its template")
	for index: int in range(1, ids.size()):
		check(ids[index] != ids[index - 1], "the id %d stands once in the course" % ids[index])
	# The ids that the documents and the later tasks name.
	var fork: RouteConnector = course.connectors[0]
	check_eq([fork.transition_id, fork.transition_group_id], [3871, 3871],
			"the route transition of the fork of U06, position 2")
	var rails: PackedInt32Array = PackedInt32Array()
	for rail: GrindRail in course.rails:
		rails.append(rail.id)
		check_eq(rail.group_id, rail.id, "the reward group of the rail %d" % rail.id)
	check_eq(rails, PackedInt32Array([4801, 5801, 5802]), "the rails of R02 and R03")
	var transfer: RailTransfer = course.rail_transfers[0]
	check_eq([transfer.id, transfer.group_id, transfer.from_rail_id, transfer.to_rail_id],
			[5851, 5851, 5801, 5802], "the transfer of R03 and the rails that it joins")
	var drop: LaunchOpportunity = course.opportunity_set.launches[0]
	check_eq([drop.group_id, drop.trick_id(), drop.landing_id], [6900, 6901, 6902],
			"the marked drop of R04, position 5: group, trick, landing")
	# A hazard opportunity: its local id is the local proxy id of its hazard; the proxy in the
	# course is named by the row of the route.
	var slide: SkillOpportunity = opportunity_of(course, 1021)
	if check_not_null(slide, "the slide of S01, row 1, lane 1"):
		check_eq([slide.group_id, slide.proxy_ids], [1021, PackedInt32Array([21])],
				"its group and its proxy")
		check_eq(slide.action, SkillOpportunity.Action.SLIDE, "its action")
		check_eq([slide.approach_s < 46.0, slide.clearance_s > 46.0], [true, true],
				"it spans its row at 46 m")
	var dodge: SkillOpportunity = opportunity_of(course, 2010)
	if check_not_null(dodge, "the dodge of U05, row 0, lane 0"):
		check_eq([dodge.group_id, dodge.proxy_ids], [2010, PackedInt32Array([30])],
				"its group, and its proxy in row 2 of route 0")
		check_eq(dodge.target_lanes, PackedInt32Array([1]), "its direction")
		check_eq([dodge.approach_s < 84.0, dodge.clearance_s > 84.0], [true, true],
				"it spans its row at 60 + 24 m")
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		check_eq(opportunity.route_id, 0, "the opportunity %d lies on route 0" % opportunity.id)
	# The id follows the position alone. U05 stands at position 1 in the course and alone, behind
	# the lead-in: the same ids, although its rows are other rows of the route.
	var curve: CourseAssembly = Segments.alone(&"U05")
	var alone_dodge: SkillOpportunity = opportunity_of(curve.course, 2010)
	if check_not_null(alone_dodge, "the same dodge of U05 alone"):
		check_eq(alone_dodge.proxy_ids, PackedInt32Array([10]), "its proxy in row 0 of route 0")
	check_eq(ids_of(curve.course), expected_ids(curve, registry), "the ids of U05 alone")
	# R02 stands at position 3 in the course and at position 1 alone: other ids.
	var entry: CourseAssembly = Segments.alone(&"R02")
	check_eq([entry.placement_of(&"R02").position, entry.course.rails[0].id], [1, 2801],
			"the rail of R02 alone")
	check_eq(ids_of(entry.course), expected_ids(entry, registry), "the ids of R02 alone")
	# S01 stands at position 0 in both.
	var start: CourseAssembly = Segments.alone(&"S01")
	check_not_null(opportunity_of(start.course, 1021), "the slide of S01 alone has the id 1021")
	check_eq(ids_of(start.course), expected_ids(start, registry), "the ids of S01 alone")


func opportunity_of(course: RaceCourse, id: int) -> SkillOpportunity:
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		if opportunity.id == id:
			return opportunity
	return null


func test_a_neighbour_whose_entrance_does_not_match_the_exit_is_refused_by_name() -> void:
	var source: TrackSegmentDefinition = Segments.registry().find(&"R02")
	# The lane count: the elevated piece of R02 with two lanes instead of three.
	var narrow: TrackSegmentDefinition = Segments.copy_with_track(source, 1)
	narrow.tracks[1].lane_count = 2
	check_eq(refusal_with(narrow), PackedStringArray([
		"position 3: 'R02' cannot follow 'U06': lane count mismatch on the route 'elevated': 3"
				+ " lanes leave, 2 lanes enter",
		"position 4: 'R03' cannot follow 'R02': lane count mismatch on the route 'elevated': 2"
				+ " lanes leave, 3 lanes enter",
	]), "a branch piece with another lane count")
	# The lane indices: the same three lanes, one lane further to the left in the lane grid.
	var shifted: TrackSegmentDefinition = Segments.copy_with_track(source, 1)
	shifted.tracks[1].lane_offset = 4
	check_eq(refusal_with(shifted), PackedStringArray([
		"position 3: 'R02' cannot follow 'U06': lane index mismatch on the route 'elevated': it"
				+ " leaves from lane 5 of the lane grid and enters at lane 4",
		"position 4: 'R03' cannot follow 'R02': lane index mismatch on the route 'elevated': it"
				+ " leaves from lane 4 of the lane grid and enters at lane 5",
	]), "a branch piece in other lanes of the lane grid")
	# The height: the deck of R02 0.2 m below the deck of its neighbours.
	var lower: TrackSegmentDefinition = Segments.copy_with_track(source, 1)
	lower.tracks[1].elevation_m = PackedFloat64Array([3.0])
	check_eq(refusal_with(lower), PackedStringArray([
		"position 3: 'R02' cannot follow 'U06': height mismatch on the route 'elevated': it"
				+ " leaves at 3.2 m and enters at 3.0 m",
		"position 4: 'R03' cannot follow 'R02': height mismatch on the route 'elevated': it"
				+ " leaves at 3.0 m and enters at 3.2 m",
	]), "a branch piece at another height")
	# All three at once: each reason stands.
	var wrong: TrackSegmentDefinition = Segments.copy_with_track(source, 1)
	wrong.tracks[1].lane_count = 2
	wrong.tracks[1].lane_offset = 3
	wrong.tracks[1].elevation_m = PackedFloat64Array([1.0])
	var reasons: String = "\n".join(refusal_with(wrong))
	for reason: String in ["lane count mismatch", "lane index mismatch", "height mismatch"]:
		check_contains(reasons, reason, "three mismatches at once")
	# The route: without R04 the elevated branch leaves R03 and F01 does not take it; and a
	# template names the templates that may follow it.
	check_eq(refusal_of(layout_of([&"S01", &"U05", &"U06", &"R02", &"R03", &"F01", &"F02"]),
			Segments.registry()), PackedStringArray([
		"position 5: 'F01' cannot follow 'R03': neighbour not allowed: allowed_next of 'R03' does"
				+ " not hold it",
		"position 5: 'F01' cannot follow 'R03': route mismatch: the route 'elevated' leaves 'R03'"
				+ " and does not enter 'F01'",
	]), "a list without R04")
	check_eq(refusal_of(layout_of([&"S01", &"U05", &"R02", &"R03", &"R04", &"F01", &"F02"]),
			Segments.registry()), PackedStringArray([
		"position 2: 'R02' cannot follow 'U05': neighbour not allowed: allowed_next of 'U05' does"
				+ " not hold it",
		"position 2: 'R02' cannot follow 'U05': route mismatch: the route 'elevated' enters 'R02'"
				+ " and does not leave 'U05'",
	]), "a list without U06")


func test_neighbour_problems_names_every_reason_for_a_pair_of_templates() -> void:
	var registry: SegmentRegistry = Segments.registry()
	# Every pair of the Phase 03 course fits.
	for index: int in range(1, ORDER.size()):
		check_eq(TrackAssembler.neighbour_problems(registry.find(ORDER[index - 1]),
				registry.find(ORDER[index])), PackedStringArray(),
				"%s follows %s" % [ORDER[index], ORDER[index - 1]])
	# The exits and the entrances that the check compares.
	var split: TrackSegmentDefinition = registry.find(&"U06")
	check_eq(split.entrance_ports().size(), 1, "the main route alone enters U06")
	var exits: Array[SegmentPort] = split.exit_ports()
	if check_eq(exits.size(), 2, "the main route and the elevated branch leave U06"):
		check_eq([exits[0].branch, exits[0].lane_count, exits[0].lane_offset, exits[0].height_m],
				[&"main", 5, 0, 0.0], "the exit of the main route")
		check_eq([exits[1].branch, exits[1].lane_count, exits[1].lane_offset, exits[1].height_m],
				[&"elevated", 3, 5, 3.2],
				"the exit of the branch: the lanes 5 to 7 of the lane grid, beside the main route,"
				+ " 3.2 m up")
		check_eq([split.tracks[1].lane_offset, split.tracks[1].lane_shift], [2, 3],
				"it forks from the lanes 2 to 4 and lies three lanes further to the right at the"
				+ " exit")
	var entrances: Array[SegmentPort] = registry.find(&"R02").entrance_ports()
	if check_eq(entrances.size(), 2, "both enter R02"):
		check_eq(exits[1].mismatches(entrances[1]), PackedStringArray(), "the branch ports fit")
		check_eq(exits[0].mismatches(entrances[1]).size(), 3, "the port of the main route does not")
	check_eq(registry.find(&"R04").exit_ports().size(), 1, "the main route alone leaves R04")
	# A pair in the wrong order: not allowed, and the route of the branch does not go on.
	check_eq(TrackAssembler.neighbour_problems(registry.find(&"R02"), split), PackedStringArray([
		"'U06' cannot follow 'R02': neighbour not allowed: allowed_next of 'R02' does not hold it",
		"'U06' cannot follow 'R02': route mismatch: the route 'elevated' leaves 'R02' and does not"
				+ " enter 'U06'",
	]), "U06 behind R02")
	check_eq(TrackAssembler.neighbour_problems(registry.find(&"R02"), split, false).size(), 1,
			"without the question for allowed_next, the route mismatch alone")
	# Nothing follows the finish gate, and the start grid follows nothing.
	var after_finish: PackedStringArray = TrackAssembler.neighbour_problems(registry.find(&"F02"),
			registry.find(&"S01"), false)
	check_eq(after_finish, PackedStringArray([
		"'S01' cannot follow 'F02': a segment with start lanes starts a course",
		"'S01' cannot follow 'F02': a segment with the finish gate ends a course",
	]), "S01 behind F02")


func test_a_list_that_is_no_course_is_refused_by_name() -> void:
	var registry: SegmentRegistry = Segments.registry()
	check_eq(refusal_of(layout_of([&"S01", &"U05", &"X99"]), registry), PackedStringArray([
		"unknown segment: the registry does not hold 'X99'"]), "an id that is no template")
	check_eq(refusal_of(layout_of([]), registry), PackedStringArray([
		"the layout names no segment"]), "an empty list")
	check_eq(refusal_of(layout_of([&"F02"]), registry), PackedStringArray([
		"the first segment 'F02' holds no start lanes"]), "a list without the start grid")
	check_eq(refusal_of(layout_of([&"S01", &"U05"]), registry), PackedStringArray([
		"the last segment 'U05' holds no finish gate"]), "a list without the finish gate")
	check_eq(refusal_of(layout_of([&"S01", &"U05", &"U06"]), registry), PackedStringArray([
		"the last segment 'U06' holds no finish gate",
		"a branch is still open behind the last segment 'U06'",
	]), "a list that ends with an open branch")
	check_eq(refusal_of(null, registry), PackedStringArray([
		"an assembly needs a layout and a registry"]), "no layout")
	check_eq(refusal_of(Segments.layout(), null), PackedStringArray([
		"an assembly needs a layout and a registry"]), "no registry")
	var nameless: SegmentCourseLayout = layout_of([&"S01", &"U05"])
	nameless.course_id = &""
	nameless.lane_width_m = 0.0
	check_eq(refusal_of(nameless, registry), PackedStringArray([
		"the layout needs a course id", "lane_width_m must be a positive, finite number"]),
		"a layout without a course id and a lane width")
	# A template with a problem of its own is named before any neighbour is asked.
	var blind: TrackSegmentDefinition = registry.find(&"U06").duplicate() as TrackSegmentDefinition
	var no_previews: Array[BranchPreview] = []
	blind.previews = no_previews
	check_eq(refusal_of(Segments.layout(), Segments.registry_with(blind)), PackedStringArray([
		"segment 'U06' at position 2: the fork 0 has no branch preview"]),
		"a fork without a preview in the list")
	# The same for one template alone.
	var alone: CourseAssembly = TrackAssembler.assemble_alone(&"U06", Segments.layout(),
			Segments.registry_with(blind))
	check(alone.course == null, "the template alone is refused too")
	check_eq(alone.problems, PackedStringArray(["segment 'U06': the fork 0 has no branch preview"]),
			"its reason")
	check_eq(TrackAssembler.assemble_alone(&"X99", Segments.layout(), registry).problems,
			PackedStringArray(["unknown segment: the registry does not hold 'X99'"]),
			"an id that is no template, alone")
	# What the course itself refuses is named with the word "course": a hazard on the fork of U06.
	var blocked: TrackSegmentDefinition = Segments.copy_with_track(registry.find(&"U06"), 0)
	blocked.tracks[0].row_s = PackedFloat64Array([24.0, 40.0])
	var with_blocker: CourseAssembly = TrackAssembler.assemble(Segments.layout(),
			Segments.registry_with(blocked))
	check(with_blocker.course != null and not with_blocker.is_valid(),
			"a course with a problem is handed out, and is not valid")
	check_contains("\n".join(with_blocker.problems), "course: proxy 70 lies less than 1.0 m from"
			+ " connector 0", "the reason of the course validation")
	# And so is what `RouteClearance` finds on a course that can be raced: the same row 10 m behind
	# the fork puts its blocker of lane 4 on the level ground that the branch still shares there.
	blocked.tracks[0].row_s = PackedFloat64Array([24.0, 50.0])
	var on_apron: CourseAssembly = TrackAssembler.assemble(Segments.layout(),
			Segments.registry_with(blocked))
	check(on_apron.course != null and on_apron.course.problems().is_empty(),
			"the course validation has no reason against a hazard 10 m behind the fork")
	check_eq(on_apron.problems, PackedStringArray(["course: proxy clearance: proxy 74 of route 0"
			+ " stands on ground of route 1, at 10.5 m of it, inside its room: from its surface to"
			+ " 3.6 m above it"]), "the reason of the clearance check")


func test_a_registry_with_a_problem_of_its_own_yields_no_course() -> void:
	var data: SegmentRegistry = Segments.registry()
	check_eq(data.entry_problems(), PackedStringArray(), "the registry of the data has none")
	# One id twice: `find` would hand out the first of the two without a word.
	var twice: SegmentRegistry = SegmentRegistry.new()
	var doubled: Array[TrackSegmentDefinition] = data.definitions.duplicate()
	doubled.append(data.find(&"U05").duplicate() as TrackSegmentDefinition)
	twice.definitions = doubled
	var duplicate: String = "registry: duplicate id: the segment 'U05' stands twice in the registry"
	check_eq(refusal_of(Segments.layout(), twice), PackedStringArray([duplicate]),
			"a registry that holds one id twice")
	var alone: CourseAssembly = TrackAssembler.assemble_alone(&"S01", Segments.layout(), twice)
	check(alone.course == null, "no template of that registry is assembled alone either")
	check_eq(alone.problems, PackedStringArray([duplicate]), "its reason")
	# An empty entry, and a neighbour that the registry does not hold.
	var holed: SegmentRegistry = SegmentRegistry.new()
	var with_hole: Array[TrackSegmentDefinition] = data.definitions.duplicate()
	with_hole.append(null)
	holed.definitions = with_hole
	check_eq(refusal_of(Segments.layout(), holed), PackedStringArray([
		"registry: entry 8 of the registry is empty"]), "a registry with an empty entry")
	var lost: TrackSegmentDefinition = data.find(&"F02").duplicate() as TrackSegmentDefinition
	var unknown: Array[StringName] = [&"X99"]
	lost.allowed_next = unknown
	check_eq(lost.problems(Table.LANE_WIDTH_M), PackedStringArray(),
			"the template itself has no problem")
	check_eq(refusal_of(Segments.layout(), Segments.registry_with(lost)), PackedStringArray([
		"registry: unknown neighbour: the segment 'F02' allows 'X99', which the registry does not"
				+ " hold"]), "a registry whose template names an unknown neighbour")
	# The problems of a template stand once, with the template, and not again with the registry.
	var blind: TrackSegmentDefinition = data.find(&"U06").duplicate() as TrackSegmentDefinition
	var no_previews: Array[BranchPreview] = []
	blind.previews = no_previews
	var broken: SegmentRegistry = Segments.registry_with(blind)
	check_eq(broken.entry_problems(), PackedStringArray(), "a broken template is no entry problem")
	check_eq(broken.problems(Table.LANE_WIDTH_M), PackedStringArray([
		"segment 'U06': the fork 0 has no branch preview"]), "the registry names it once")
	check_eq(refusal_of(Segments.layout(), broken), PackedStringArray([
		"segment 'U06' at position 2: the fork 0 has no branch preview"]),
		"and so does the assembly")


func test_the_branch_previews_hold_rule_i4_at_the_speed_cap() -> void:
	var movement: MovementConfig = Segments.Kit.load_movement()
	check_eq([movement.speed_cap_mps, movement.lane_change_seconds], [CAP_MPS, LANE_CHANGE_SECONDS],
			"the speed cap and the lane change of the tunables")
	check(BranchPreview.new().min_reaction_seconds >= BranchPreview.REACTION_FLOOR_SECONDS,
			"the plan value of min_reaction_seconds is at least the floor of rule I4")
	check_eq([BranchPreview.new().min_reaction_seconds, BranchPreview.REACTION_FLOOR_SECONDS],
			[1.0, 0.5], "the plan value (TD-060) and the floor (plan section 4.3, I4)")
	var assembly: CourseAssembly = Segments.course()
	var course: RaceCourse = assembly.course
	if not check_eq(assembly.previews.size(), 2, "previews of the course: one per fork"):
		return
	var forks: int = 0
	for connector: RouteConnector in course.connectors:
		forks += 1 if connector.kind == RouteConnector.Kind.FORK else 0
	check_eq(forks, 2, "forks of the course")
	# Connector, marker, lanes of the route that the fork leaves, lane changes, seconds given.
	var expected: Array[Array] = [[0, 158.0, 5, 3, 29.12 / 18.0], [2, 512.0, 5, 3, 29.12 / 18.0]]
	for index: int in expected.size():
		var preview: BranchPreview = assembly.previews[index]
		var fork: RouteConnector = course.connectors[preview.connector]
		var note: String = "preview %d" % index
		check_eq([preview.connector, preview.marker_s], [expected[index][0], expected[index][1]],
				"%s: its fork and its marker on the main route" % note)
		check_eq(fork.kind, RouteConnector.Kind.FORK, "%s names a fork" % note)
		check_eq(preview.min_reaction_seconds, 1.0, "%s: the reaction time" % note)
		check_eq(BranchPreview.lane_changes_needed(fork, expected[index][2]), expected[index][3],
				"%s: the most lane changes that a racer needs for a route of the fork" % note)
		check_near(BranchPreview.commit_s(fork, CAP_MPS, LANE_CHANGE_SECONDS),
				fork.from_s - 2.88, TOLERANCE, "%s: the commit point, one lane change back" % note)
		var given: float = preview.preview_seconds(fork, CAP_MPS, LANE_CHANGE_SECONDS)
		check_near(given, expected[index][4], TOLERANCE, "%s: marker to commit point" % note)
		check(given >= 1.0 + 3.0 * LANE_CHANGE_SECONDS, "%s: %s s of the 1.48 s needed"
				% [note, given])
		check_eq(preview.problems(fork, 5, CAP_MPS, LANE_CHANGE_SECONDS), PackedStringArray(),
				"%s holds the rule" % note)
	check_eq(assembly.preview_problems(CAP_MPS, LANE_CHANGE_SECONDS), PackedStringArray(),
			"the previews of the course at the speed cap")
	check_eq(assembly.preview_problems(movement.base_speed_mps, LANE_CHANGE_SECONDS),
			PackedStringArray(), "and at the base speed")
	for id: StringName in ORDER:
		check_eq(Segments.alone(id).preview_problems(CAP_MPS, LANE_CHANGE_SECONDS),
				PackedStringArray(), "the previews of %s alone, with the fork of its lead-in" % id)
		check_eq(Segments.registry().find(id).preview_problems(CAP_MPS, LANE_CHANGE_SECONDS),
				PackedStringArray(), "the previews of the template %s" % id)
	# The lanes that a fork takes decide the lane changes: of five lanes, the lanes 2 to 4.
	var fork: RouteConnector = course.connectors[0]
	check_eq(fork.from_lanes, PackedInt32Array([2, 3, 4]), "the fork of U06 takes the lanes 2 to 4")
	check_eq(BranchPreview.lane_changes_needed(fork, 5), 3,
			"lane 4 to lane 1 to stay on the main route: three lane changes")
	var one_lane: RouteConnector = RouteConnector.create(RouteConnector.Kind.FORK, 0, 50.0, 1, 0.0,
			PackedInt32Array([4]), PackedInt32Array([0]))
	check_eq(BranchPreview.lane_changes_needed(one_lane, 5), 4, "lane 0 to lane 4: four changes")
	# A preview that is too short is named: the marker of U06 22 m later.
	var late: TrackSegmentDefinition = (Segments.registry().find(&"U06").duplicate()
			as TrackSegmentDefinition)
	var late_previews: Array[BranchPreview] = [BranchPreview.create(0, 30.0)]
	late.previews = late_previews
	check_eq(late.problems(Table.LANE_WIDTH_M), PackedStringArray(), "the template is well formed")
	var found: PackedStringArray = late.preview_problems(CAP_MPS, LANE_CHANGE_SECONDS)
	if check_eq(found.size(), 1, "a marker at 30 m before the fork at 40 m: %s" % found):
		check_contains(found[0], "preview 0: the preview is too short", "its reason")
		check_contains(found[0], "1.48 s needed (reaction and 3 lane changes)", "what it needs")
	var short_course: CourseAssembly = TrackAssembler.assemble(Segments.layout(),
			Segments.registry_with(late))
	check(short_course.is_valid(), "the course is assembled: the rule is asked with a speed")
	found = short_course.preview_problems(CAP_MPS, LANE_CHANGE_SECONDS)
	if check_eq(found.size(), 1, "the same preview in the course: %s" % found):
		check_contains(found[0], "preview 0 of connector 0: the preview is too short", "its reason")
	check_eq(short_course.preview_problems(4.0, LANE_CHANGE_SECONDS), PackedStringArray(),
			"at 4 m/s the same marker leaves time enough")
	# The reaction time is data, with a floor.
	var hasty: BranchPreview = BranchPreview.create(0, 158.0)
	hasty.min_reaction_seconds = 0.4
	check_eq(hasty.problems(fork, 5, CAP_MPS, LANE_CHANGE_SECONDS), PackedStringArray([
		"min_reaction_seconds must be at least 0.5 s"]), "a reaction time below the floor")
	hasty.min_reaction_seconds = 2.0
	check_contains("".join(hasty.problems(fork, 5, CAP_MPS, LANE_CHANGE_SECONDS)),
			"the preview is too short", "a reaction time of 2 s needs a marker further back")
	check_eq(BranchPreview.create(0, 158.0).problems(course.connectors[1], 3, CAP_MPS,
			LANE_CHANGE_SECONDS), PackedStringArray(["it must name a fork"]), "a merge has none")


func test_each_template_alone_is_wrapped_by_a_lead_in_and_a_finish() -> void:
	var registry: SegmentRegistry = Segments.registry()
	# Id: the segments of the course of the template alone, and its routes.
	var expected: Dictionary[StringName, Array] = {
		&"S01": [[&"S01", &"FINISH"], 1],
		&"U05": [[&"LEAD_IN", &"U05", &"FINISH"], 1],
		&"U06": [[&"LEAD_IN", &"U06", &"FINISH"], 2],
		&"R02": [[&"LEAD_IN", &"R02", &"FINISH"], 2],
		&"R03": [[&"LEAD_IN", &"R03", &"FINISH"], 2],
		&"R04": [[&"LEAD_IN", &"R04", &"FINISH"], 2],
		&"F01": [[&"LEAD_IN", &"F01", &"FINISH"], 2],
		&"F02": [[&"LEAD_IN", &"F02"], 1],
	}
	check_eq([TrackAssembler.LEAD_IN_ID, TrackAssembler.FINISH_ID], [&"LEAD_IN", &"FINISH"],
			"the ids of the generated segments")
	for id: StringName in ORDER:
		var assembly: CourseAssembly = Segments.alone(id)
		if not check(assembly.is_valid(), "%s alone is assembled: %s" % [id, assembly.problems]):
			continue
		var course: RaceCourse = assembly.course
		var definition: TrackSegmentDefinition = registry.find(id)
		check_eq(course.course_id, TrackAssembler.alone_course_id(id),
				"the course id of %s alone" % id)
		check_eq(String(course.course_id), "alone_" + String(id).to_lower(), "its text")
		check_eq(course.problems(), PackedStringArray(), "the validation of %s alone" % id)
		var ids: Array[StringName] = []
		var generated: Array[bool] = []
		for placement: SegmentPlacement in assembly.placements:
			ids.append(placement.segment_id)
			generated.append(placement.generated)
			check_eq(placement.generated, placement.segment_id != id,
					"%s in the course of %s alone: generated or not" % [placement.segment_id, id])
		check_eq(ids, expected[id][0], "the segments of %s alone" % id)
		check_eq(course.route_count(), expected[id][1], "the routes of %s alone" % id)
		check_eq(course.start_lanes, PackedInt32Array([2, 1, 3, 0]), "the grid of %s alone" % id)
		check_eq(course.lane_count, 5, "the lanes of %s alone" % id)
		# The gates of the template, then the finish gate of the generated finish (or its own).
		var gates: int = definition.gate_count() + (0 if definition.finish_gate else 1)
		check_eq(course.stage_count(), gates, "the stages of %s alone" % id)
		var own: SegmentPlacement = assembly.placement_of(id)
		check_eq(own.position, 0 if definition.is_start() else 1, "the position of %s alone" % id)
		check_eq(own.start_s[0], 0.0 if definition.is_start() else TrackAssembler.LEAD_IN_M,
				"where %s starts behind the lead-in" % id)
		var end: float = own.start_s[0] + definition.length_m
		if definition.finish_gate:
			check_eq(course.finish_s, own.start_s[0] + definition.main_track().gate_s[0],
					"the finish gate of %s itself" % id)
			check_eq(course.route_length_m, end, "nothing follows %s" % id)
		else:
			check_eq(course.finish_s, end + TrackAssembler.FINISH_GATE_S,
					"the finish gate of the generated finish behind %s" % id)
			check_eq(course.route_length_m, end + TrackAssembler.FINISH_M,
					"the finish behind %s" % id)
		# A branch that enters the template forks off in the lead-in, with a preview; a branch
		# that leaves it merges in the finish. Each generated branch piece has an anchor.
		var entering: int = definition.entrance_ports().size() - 1
		var leaving: int = definition.exit_ports().size() - 1
		var first: RouteConnector = course.connectors[0] if entering > 0 else null
		if entering > 0:
			check(first.kind == RouteConnector.Kind.FORK and not first.technical
					and first.from_s == TrackAssembler.LEAD_FORK_S,
					"the lead-in of %s forks on to the branch at 40 m, by a plain fork" % id)
			check_eq(first.from_lanes, PackedInt32Array([2, 3, 4]), "from the lanes of the branch")
			check_eq(assembly.previews[0].marker_s, TrackAssembler.LEAD_MARKER_S,
					"the marker of that fork")
			check_eq(assembly.placements[0].route_ids, PackedInt32Array([0, 1]),
					"the lead-in of %s holds the first piece of the branch" % id)
		if leaving > 0:
			var last: RouteConnector = course.connectors[course.connectors.size() - 1]
			var finish: SegmentPlacement = assembly.placements[assembly.placements.size() - 1]
			check(last.kind == RouteConnector.Kind.MERGE and last.to_route == 0
					and last.to_s == finish.start_s[0] + TrackAssembler.FINISH_MERGE_S,
					"the finish of %s merges the branch 40 m into it, before its gate" % id)
			check_eq(last.to_lanes, PackedInt32Array([2, 3, 4]), "on to the lanes of the branch")
		var anchored: Dictionary[int, bool] = {}
		for anchor: RecoveryAnchor in course.anchors:
			anchored[anchor.route_id] = true
		check_eq(anchored.size(), course.route_count(), "an anchor on every route of %s alone" % id)
	# The generated segments are plain: no hazard, no opportunity, no rail.
	var lead: TrackSegmentDefinition = TrackAssembler.lead_in_for(registry.find(&"R03"),
			Table.LANE_WIDTH_M)
	var finish: TrackSegmentDefinition = TrackAssembler.finish_for(registry.find(&"R03"),
			Table.LANE_WIDTH_M)
	for plain: TrackSegmentDefinition in [lead, finish]:
		check_eq(plain.problems(Table.LANE_WIDTH_M), PackedStringArray(),
				"problems of %s" % plain.id)
		check_eq(plain.local_ids(), PackedInt32Array(), "%s holds no opportunity id" % plain.id)
		for track: SegmentTrack in plain.tracks:
			check_eq(track.row_s.size(), 0, "%s holds no hazard row" % plain.id)
	check(lead.is_start() and not lead.finish_gate and lead.length_m == 80.0, "the lead-in: 80 m")
	check(finish.finish_gate and not finish.is_start() and finish.length_m == 60.0,
			"the finish: 60 m")
	# The generated branch pieces keep the room of `RouteClearance`: the piece of the lead-in
	# leaves the lanes 2 to 4 of the main route, swings on the level to the lanes of the entrance
	# beside it (26 m) and climbs there; the piece of the finish descends beside the main route
	# and swings on to its lanes 2 to 4 on the level (its last 26 m).
	var up: SegmentTrack = lead.tracks[1]
	var down: SegmentTrack = finish.tracks[1]
	var forward: float = Table.swing_forward_m()
	check_eq([up.lane_offset, up.lane_shift, down.lane_offset, down.lane_shift], [2, 3, 5, -3],
			"the lanes of the two generated branch pieces, and how far they move across")
	check_eq([up.height_at(0.0), up.height_at(28.0), up.height_at(40.0)], [0.0, 0.0, 3.2],
			"the branch piece of the lead-in climbs to the deck of R03 behind its swing")
	check_eq([down.height_at(0.0), down.height_at(2.0), down.height_at(14.0)], [3.2, 3.2, 0.0],
			"the branch piece of the finish descends from it before its swing")
	check_eq(up.centerline_s, PackedFloat64Array([0.0, 13.0, 26.0]), "the swing of the lead-in")
	check_near(up.centerline_heading_deg[1], Table.swing_heading_deg(), TOLERANCE,
			"it turns to the right, by the peak heading of three lanes")
	check_near(down.centerline_heading_deg[1], -Table.swing_heading_deg(), TOLERANCE,
			"the swing of the finish turns to the left")
	check_near(up.length_m, 40.0 + 26.0 - forward, TOLERANCE, "the piece of the lead-in: 40 m"
			+ " forward from its fork at 40 m, and what its swing loses")
	check_near(down.length_m, 40.0 + 26.0 - forward, TOLERANCE, "the piece of the finish: 40 m"
			+ " forward to its merge at 40 m, and what its swing loses")
	check_near(down.centerline_s[0], down.length_m - 26.0, TOLERANCE, "its swing ends at the merge")
	check(down.centerline_s[0] > 14.0, "and starts behind the descent, at %s m"
			% down.centerline_s[0])
	check_eq(TrackAssembler.neighbour_problems(lead, registry.find(&"R03"), false),
			PackedStringArray(), "R03 follows its lead-in")
	check_eq(TrackAssembler.neighbour_problems(registry.find(&"R03"), finish, false),
			PackedStringArray(), "its finish follows R03")
